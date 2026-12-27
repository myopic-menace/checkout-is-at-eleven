extends Node
## What you catch on when you only push the stick: door frames, posts, the corners of things. From all over every place, a second and a
## half each way, and it counts where you stand still though there's room to go by, an arm's length to the side.
## godot --headless --fixed-fps 60 --path game res://tests/snag.tscn -- --window [--only=town,dream_tide] [--list]
## With --ride it's on the cart. With --pick it walks up to everything there is to use, and looks at what the button offers.
## With --press it's the button, a step too soon. With --talk it goes up to everybody in town, from four sides, and looks at the picture.

const DT := 1.0 / 60.0
const SIDE := 0.4
var g: Game
var rng := RandomNumberGenerator.new()


func arg(k: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.get_slice("=", 1)
	return ""


func has(k: String) -> bool: return "--" + k in OS.get_cmdline_user_args()


func _ready() -> void:
	Howto.told = true
	seed(5)
	rng.seed = 5
	G.path = "user://snag.json"
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	for k: String in Fixup.JOBS: G.flags.get_or_add("fixed", {})[k] = true
	G.flags["fifteen"] = true
	for d: Dream in g.story.dreams.values(): d.g = g
	g.playing = true
	g.story.n = g.story.index["rest"]
	g.story.now = g.story.steps[g.story.n]
	G.step_id = "rest"
	G.day = 16
	G.hour = 14.0
	g.busy = 0
	if has("ride"): await ride()
	elif has("pick"): await pick()
	elif has("press"): await press()
	elif has("talk"): await talk()
	else: await feet()


func places() -> Array:
	var all := ["town"]
	for d: String in g.story.dreams: all.append("dream_" + d)
	return all if arg("only") == "" else Array(arg("only").split(","))


func done(ok: bool, what: String) -> void:
	print(("ok    " if ok else "WRONG ") + what)
	print("SNAG PASSED" if ok else "SNAG FAILED")
	Game.leave(0 if ok else 1)


func to(which: String) -> Place:
	g.robot = Quick.new()
	await g.go(which, "in", 20.0)
	g.robot = null
	g.busy = 0
	g.story.running = true
	g.set_process(false)
	return g.place


class Quick extends Node:
	var pace := 5.8
	func heard(_a: String, _b: String) -> void: pass


func clear_spot(p: Place) -> Vector3:
	for i in 60:
		var at := Vector3(rng.randf() * p.w, 0, rng.randf() * p.d)
		if not p.hits(at, 0.24) and not p.grid.is_point_solid(p.cell(at)) and p.floor_at(at) > -8.0: return at
	return Vector3.INF


## Where you'd go by, if you were that far over.
func room(p: Place, at: Vector3, way: Vector3) -> bool:
	var side := way.cross(Vector3.UP)
	for s: float in [-1.0, 1.0]:
		var q := at
		for i in 8:
			var on := q + side * s * SIDE / 8.0
			if p.hits(on, 0.24) or p.steep(q, on): break
			q = on
			var ok := true
			for f in 8: ok = ok and not p.hits(q + way * (f + 1) * 0.125, 0.24) and not p.steep(q + way * f * 0.125, q + way * (f + 1) * 0.125)
			if ok: return true
	return false


func feet() -> void:
	var ways := 0
	var caught := 0
	for key: String in places():
		var p := await to(key)
		var n := 0
		var c := 0
		var seen := {}
		for i in (900 if key == "town" else 130):
			var at := clear_spot(p)
			if at == Vector3.INF: continue
			for a in 8:
				var way := Vector3(0, 0, 1).rotated(Vector3.UP, a * TAU / 8.0)
				n += 1
				var pos := at
				var stood := 0
				for t in 90:
					var was := pos
					pos = p.round_off(pos, way * 3.5 * DT) if p.has_method("round_off") else p.slide(pos, way * 3.5 * DT)
					stood = stood + 1 if (pos - was).dot(way) < 0.1 * 3.5 * DT else 0
					if stood > 15: break
				if stood > 15 and room(p, pos, way):
					c += 1
					var k := Vector2i(roundi(pos.x), roundi(pos.z))
					seen[k] = int(seen.get(k, 0)) + 1
		ways += n
		caught += c
		print("SNAG %-16s %5d ways, %4d caught (%.1f%%), in %d spots" % [key, n, c, 100.0 * c / maxi(1, n), seen.size()])
		if has("list"):
			var l := seen.keys()
			l.sort_custom(func(x: Vector2i, y: Vector2i) -> bool: return seen[x] > seen[y])
			for k: Vector2i in l.slice(0, 15): print("   ", k, " ", seen[k])
	print("SNAGS: %d of %d ways, %.2f%%" % [caught, ways, 100.0 * caught / maxi(1, ways)])
	done(caught * 200 < ways, "you hardly ever catch on anything")


func push(way: Vector3) -> void:
	var s := Vector2(way.x - way.z, way.x + way.z).normalized()
	for q: Array in [["g_right", s.x], ["g_left", -s.x], ["g_down", s.y], ["g_up", -s.y]]:
		if q[1] > 0.01: Input.action_press(q[0], q[1])
		else: Input.action_release(q[0])


## On the cart, three seconds each way: how often it stops dead at something it could have gone by, and how long it's got its nose in a wall.
func ride() -> void:
	var rides := 0
	var bumps := 0
	var could := 0
	var nose := 0
	var frames := 0
	Input.action_press("g_run")
	for key: String in places():
		var p := await to(key)
		if not g.ride.may(): continue
		var here := [0, 0]
		for i in (400 if key == "town" else 40):
			var at := clear_spot(p)
			var way := Vector3(0, 0, 1).rotated(Vector3.UP, rng.randi() % 8 * TAU / 8.0)
			if at == Vector3.INF or p.room_of(at) >= 0 and p.sky or p.hits(at + way, 0.3): continue
			g.put_you(at, rad_to_deg(atan2(way.x, way.z)))
			g.ride.off()
			g.cart.visible = true
			g.ride._hop_on()
			g._going = way * 6.0
			g.near = ""
			push(way)
			rides += 1
			for t in 180:
				var a := g.you.position
				g.ride._whee = 9.0
				g._move(DT)
				g.you._process(DT)
				g._carry(DT)
				g.ride.settle(DT)
				if not g.ride.on:
					bumps += 1
					here[0] += 1
					var side := way.cross(Vector3.UP)
					for s: float in [-0.7, -0.5, -0.3, 0.3, 0.5, 0.7]:
						var ok := true
						for f in 6: ok = ok and not p.hits(a + side * s * (f + 1) / 6.0, 0.2) and not p.steep(a + side * s * f / 6.0, a + side * s * (f + 1) / 6.0)
						for f in 12: ok = ok and not p.hits(a + side * s + way * f * 0.25, 0.3) and not p.steep(a + side * s + way * f * 0.25, a + side * s + way * (f + 1) * 0.25)
						if ok:
							could += 1
							here[1] += 1
							if has("list"): print("   %s could have gone by at %.1f, %.1f, going %s, %.2f slow, by %.1f" % [key, a.x, a.z, way.snappedf(0.1), g.ride._slow, s])
							break
					break
				frames += 1
				if g.ride._got >= 1.0 and p.hits(g.cart.position, 0.05): nose += 1
		print("RIDE %-16s %d stops, %d of them needn't have been" % [key, here[0], here[1]])
	print("RIDES: %d, %d stops, %d of them needn't have been. In a wall %.1f%% of the time" % [rides, bumps, could, 100.0 * nose / maxi(1, frames)])
	done(could * 40 < rides and nose * 25 < frames, "the cart goes by what it can go by, and stays out of the walls")


## Everything there is to use: walked up to from every side there's room, facing it, and it should be the one that's offered.
func pick() -> void:
	var bad := 0
	var all := 0
	var flips := 0
	for key: String in places():
		var p := await to(key)
		await get_tree().process_frame
		for id: String in p.things.keys():
			if not p.things.has(id) or not g.story.usable(id): continue
			var q: Dictionary = p.things[id]
			var tried := 0
			var got := 0
			var by := {}
			for a in 16:
				for far: float in [0.5, 0.8, 1.1]:
					var at: Vector3 = q.at * Vector3(1, 0, 1) + Vector3(far, 0, 0).rotated(Vector3.UP, a * TAU / 16.0)
					if p.hits(at, 0.24): continue
					g.you.position = at
					g._y = p.floor_at(at)
					g.you.turn(atan2(q.at.x - at.x, q.at.z - at.z), true)
					if g._in_reach(id) > 90.0: continue
					tried += 1
					g.busy = 0
					g.near = ""
					g._reach()
					if g.near == id: got += 1
					else: by[g.near] = int(by.get(g.near, 0)) + 1
			if tried == 0: continue
			all += 1
			if got * 3 < tried:
				bad += 1
				print("PICK %s/%s (%s): %d of %d, instead %s" % [key, id, q.name, got, tried, by])
		for i in (300 if key == "town" else 40): # and going by, it shouldn't keep changing its mind
			var at := clear_spot(p)
			if at == Vector3.INF: continue
			var way := Vector3(0, 0, 1).rotated(Vector3.UP, rng.randf() * TAU)
			var l := []
			g.near = ""
			for t in 60:
				g.you.position = p.slide(at, way * 3.5 * DT)
				at = g.you.position
				g._y = p.floor_at(at)
				g.you.turn(atan2(way.x, way.z), true)
				g._reach()
				if g.near != "" and (l.is_empty() or l[-1] != g.near): l.append(g.near)
			for t in range(2, l.size()): flips += int(l[t] == l[t - 2])
	print("PICKS: %d of %d things are hard to pick, and it went back on itself %d times" % [bad, all, flips])
	done(all > 200 and bad < 12, "what you walk up to is what you get")


## The button a step too soon: it's kept for a moment, and then forgotten.
func press() -> void:
	var p := await to("town")
	var ok := true
	for late: bool in [true, false]:
		g.busy = 0
		for i in 400: # somewhere there's nothing to use
			g.you.position = clear_spot(p)
			g._reach()
			if g.near == "": break
		g.you.speed = 2.0
		var e := InputEventAction.new()
		e.action = "g_use"
		e.pressed = true
		g._unhandled_input(e)
		ok = ok and g._pressed > 0.1
		for i in (20 if late else 4): g._reach(DT)
		g.you.position = p.nearest_free(p.things["news"].at + Vector3(0, 0, 0.9))
		g._reach(DT)
		ok = ok and (g.busy > 0) != late
	done(ok, "a press that's a step too soon counts, and one that's long gone doesn't")


func talk() -> void:
	var p := await to("town")
	g.set_process(true)
	g.ride.fetched = true # it's come along
	var across := g.stage.cam.global_basis.x
	var toward := Vector3(1, 0, 1).normalized()
	var n := 0
	var far := 0
	var stuck := 0
	var hid := 0
	var cart := 0
	for hour: float in [9.0, 14.0, 20.0]:
		G.hour = hour
		g.story.town.settle()
		for who: String in p.folk.keys():
			for side: Vector3 in [toward, -toward, across * Vector3(1, 0, 1), -across * Vector3(1, 0, 1)]:
				var q: Person = p.folk.get(who)
				if q == null or not q.is_visible_in_tree(): continue
				var from := q.position + side.normalized() * 1.3
				if p.hits(from, 0.26) or not p.clear(from, q.position + side.normalized() * 0.5): continue
				g.busy = 0
				g.put_you(from, rad_to_deg(atan2(-side.x, -side.z)))
				for i in 40: await get_tree().process_frame
				g.talk([[who, "Beds first."]]) # a word needn't bring the camera in, but the cart moves all the same
				g.cart.position = q.position + toward * 0.9
				for i in 60: await get_tree().process_frame
				if g.cart.visible and absf((g.cart.position - q.position).dot(across)) < 0.7 and (g.cart.position - q.position).dot(toward) > 0.0 and (g.cart.position - q.position).dot(toward) < 2.2:
					cart += 1
					if has("list"): print("  CART, one line, ", who, " at ", int(hour))
				for i in 4:
					g.ui.advanced.emit()
					await get_tree().process_frame
				g.talk([[who, "Beds first. Everything else is only what happens between beds."], ["You", "Right."]])
				for i in 90: await get_tree().process_frame
				n += 1
				var d := (g.you.position - q.position) * Vector3(1, 0, 1)
				var c := (g.cart.position - q.position) * Vector3(1, 0, 1)
				var where := "%s at %d, from %s" % [who, int(hour), Vector2(side.x, side.z).snapped(Vector2.ONE * 0.1)]
				var on: Vector2 = g.stage.cam.unproject_position(q.global_position + Vector3(0, 0.9, 0)) / Vector2(g.stage.cam.get_viewport().get_visible_rect().size)
				if g._came <= 0.0 or g._how_close >= 0.98 or not Rect2(0.1, 0.05, 0.8, 0.72).has_point(on):
					far += 1
					if has("list"): print("  FAR ", where, " ", on, " ", g._how_close)
				if p.hits(g.you.position, 0.2):
					stuck += 1
					if has("list"): print("  IN A WALL ", where)
				if absf(d.dot(across)) < 0.4 and d.dot(toward) > 0.0:
					hid += 1
					if has("list"): print("  YOU ", where)
				if g.cart.visible and absf(c.dot(across)) < 0.7 and c.dot(toward) > 0.0 and c.dot(toward) < 2.2:
					cart += 1
					if has("list"): print("  CART ", where)
				for i in 12:
					g.ui.advanced.emit()
					await get_tree().process_frame
	var spots := 0 # and what you've come for, with the cart parked on it
	for id: String in p.things.keys():
		if id.begins_with("@") or not p.things.has(id) or not is_instance_valid(p.things[id].node) or not (p.things[id].node as Node3D).is_visible_in_tree(): continue
		var at: Vector3 = p.things[id].at * Vector3(1, 0, 1)
		var from := p.nearest_free(at + toward * 1.0)
		if from.distance_to(at) > 2.4: continue
		g.busy = 0
		g.put_you(from, 225.0)
		g.story.now = {"id": "ninth", "goal": "", "at": id}
		g.cart.position = at + toward * 0.3
		g._trail = []
		for i in 60: await get_tree().process_frame
		var c := (g.cart.position - at) * Vector3(1, 0, 1)
		spots += 1
		if g.cart.visible and absf(c.dot(across)) < 0.7 and c.dot(toward) > -0.4 and c.dot(toward) < 2.2:
			cart += 1
			if has("list"): print("  CART on ", id)
	print("SPOTS ", spots)
	print("TALKS %d: %d not in the picture, %d with you in something, %d with you in the way, %d with the cart in the way" % [n, far, stuck, hid, cart])
	done(n > 40 and far == 0 and stuck == 0 and hid * 12 <= n and cart * 12 <= n, "you can see who you're talking to")
