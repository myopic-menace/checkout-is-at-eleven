class_name Game
extends Control
## Runs everything: walking, using things, talking, and going from place to place.

const VERSION := "0.3.0"
## What's on the cart: [id, name, what it's doing, its sound]
const TOOLS := [["vacuum", "Vacuum", "Vacuum", "vacuum"], ["iron", "Iron", "Iron", "fizz"], ["spray", "Spray bottle", "Spray", "splash"], ["duster", "Feather duster", "Dust", "flutter"]]

static var me: Game

var stage: Stage
var ui: UI
var story: Story
var place: Place
var you: Person
var cart: Node3D
var busy := 0 # above nothing, the player can't walk
var near := "" # what'd be used
var riding: Node3D # who's carrying you
var ride_y := 0.0
var route := PackedVector3Array()
var route_use := ""
var robot: Node
var playing := false # past the title
var towns := {} # places that are kept once they're made
var push := Vector3.ZERO # what the floor is doing about it
var boost := 1.0 # breakfast
var steer := 1.0 # less than nothing, and left is right
var jump := 0.0 # how far off the ground, in the middle of a leap
var _trail: Array[Vector3] = []
var _glow_on: Node3D
var _stuck := 0.0
var _hop := 0.0
var _y := 0.0
var _said_tool := 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and playing and busy == 0 and robot == null and not OS.get_cmdline_user_args().has("--window"):
		pause()


func _ready() -> void:
	me = self
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Controls.set_up()
	stage = Stage.new()
	add_child(stage)
	ui = UI.new()
	ui.stage = stage
	add_child(ui)
	story = Story.new()
	story.g = self
	for a in OS.get_cmdline_user_args():
		if a == "--robot" or a.begins_with("--robot="):
			robot = load("res://tests/robot.gd").new()
			add_child(robot)
			return
	title()


## The places that aren't on screen aren't in the tree, so nothing else would tidy them away.
func _exit_tree() -> void:
	for p: Variant in towns.values():
		if is_instance_valid(p) and not p.is_inside_tree(): p.free()
	towns = {}
	Art.let_go()


# ---------------------------------------------------------------- the title, and pages

func title() -> void:
	playing = false
	Record.back()
	Record.look(G.saved())
	Record.look(G.old())
	Sound.music("title")
	var rows := []
	if not G.saved().is_empty():
		rows.append(["Back to work", func() -> void: _from_title(true)])
	rows.append(["New housekeeper", _new])
	if not G.old().is_empty() and not G.saved().is_empty():
		rows.append(["The one before", func() -> void: G.swap_old(); _from_title(true)])
	if not Record.box("met").is_empty(): rows.append(["Dream of the day", func() -> void: story.rounds.day.calendar()])
	rows.append(["Settings", settings])
	rows.append(["Leave", func() -> void: leave()])
	ui.over.add_child(TitlePage.new({"rows": rows, "left": true, "shade": 0.0}))


func _new() -> void:
	if G.saved().is_empty():
		_from_title(false)
		return
	var m := Mini.Menu.new({"head": "Start over?", "sub": "The one you've got is put to one side, as \"The one before\".", "rows": [["Start over", func() -> void: G.put_by(); close_top(); _from_title(false)], ["Never mind", close_top]], "back": close_top, "at": 1})
	ui.over.add_child(m)


func _from_title(old_one: bool) -> void:
	for c in ui.over.get_children(): c.queue_free()
	begin(old_one)


## Starts playing: a new game, or the one that's saved.
func begin(old_one: bool) -> void:
	busy += 1
	ui.black.color = Color.BLACK
	if not (old_one and G.restore()):
		G.wipe()
		var m := Maker.new()
		Sound.music("motel")
		ui.over.add_child(m)
		await ui.fade(0.0, 0.4)
		if robot: m.robot = true
		var made: float = await m.over
		m.queue_free()
		if made < 0.0: # changed their mind about the job
			busy -= 1
			title()
			return
		ui.black.color = Color.BLACK
	playing = true
	busy -= 1
	await story.start()


static func leave(code := 0) -> void:
	(Engine.get_main_loop() as SceneTree).quit(code)


func close_top() -> void:
	var n := ui.over.get_child_count()
	for i in range(n - 1, -1, -1):
		var c := ui.over.get_child(i)
		if not c.is_queued_for_deletion():
			c.queue_free()
			ui.over.remove_child(c)
			return


func pause() -> void:
	if not playing or ui.over.get_child_count() > 0: return
	busy += 1
	var out := func() -> void: close_top(); busy -= 1
	var rows := [["Back to it", out], ["What you've got", func() -> void: out.call(); bag()], ["Settings", settings],
		["To the title", func() -> void:
			out.call()
			G.save()
			_leave_place()
			title()]]
	ui.over.add_child(Mini.Menu.new({"head": "On your break", "sub": "It'll wait for you.", "rows": rows, "back": out}))


func _leave_place() -> void:
	playing = false
	story.stop()
	ui.hush()
	ui.quiet()
	ui.goal("")
	ui.target = null
	ui.extra = []


func settings() -> void:
	var pct := func(k: float) -> String: return "%d%%" % roundi(k * 100)
	var turn := func(k: String, step: float) -> Callable: return func(way: int) -> void:
		Settings.set(k, clampf(snappedf(Settings.get(k) + step * way, 0.1), 0.0, 1.0))
		Settings.save()
	var flip := func(k: String) -> Callable: return func(_way: int) -> void:
		Settings.set(k, not Settings.get(k))
		Settings.save()
	var on := func(k: bool) -> String: return "on" if k else "off"
	var rows := [
		[func() -> String: return "Music: " + pct.call(Settings.music), turn.call("music", 0.1), true],
		[func() -> String: return "Sounds: " + pct.call(Settings.sound), turn.call("sound", 0.1), true],
		[func() -> String: return "Picture: " + ["", "sharp", "chunky", "chunkier"][Settings.pixels], func(way: int) -> void: Settings.pixels = wrapi(Settings.pixels + way, 1, 4); Settings.save(), true],
		[func() -> String: return "Outlines: " + on.call(Settings.outlines), flip.call("outlines"), true],
		[func() -> String: return "Challenge: " + Settings.LEVELS[Settings.level][0], func(way: int) -> void: Settings.level = wrapi(Settings.level + way, 0, Settings.LEVELS.size()); Settings.save(), 1, func() -> String: return Settings.LEVELS[Settings.level][1]],
		[func() -> String: return "Full screen: " + on.call(Settings.full), flip.call("full"), true],
		[func() -> String: return "Pictures a second: " + (str(Settings.speed) if Settings.speed else "as many as it can"), func(way: int) -> void:
			var l := [0, 30, 40, 60]
			Settings.speed = l[wrapi(l.find(Settings.speed) + way, 0, 4)]
			Settings.save(), true],
		["Done", close_top]]
	ui.over.add_child(Mini.Menu.new({"head": "Settings", "rows": rows, "back": close_top, "shade": 0.8}))


func bag(tab := 0) -> void:
	if not playing or ui.over.get_child_count() > 0: return
	busy += 1
	var b := Bag.new({"tab": tab})
	b.over.connect(func(_s: float) -> void: b.queue_free(); busy -= 1)
	ui.over.add_child(b)


# ---------------------------------------------------------------- going places

## Takes you somewhere, with a painting on the way when there is one.
func go(which: String, spot: Variant, turn := 45.0, view := "", words := ["", ""]) -> void:
	busy += 1
	route = PackedVector3Array()
	route_use = ""
	push = Vector3.ZERO
	steer = 1.0
	Sound.play("steps", -8.0)
	await ui.fade(1.0, 0.35)
	ui.quiet()
	var dreaming := which.begins_with("dream_")
	var p: Place = towns.get(which)
	if p == null:
		p = story.make(which)
		if dreaming or which == "hall": pass
		else: towns[which] = p
	var was := place
	place = p
	stage.show_place(p)
	if was and was != p and not towns.values().has(was): was.queue_free()
	if you == null or not is_instance_valid(you): _make_you()
	if you.get_parent() != p:
		if you.get_parent(): you.get_parent().remove_child(you)
		p.add_child(you)
		if cart.get_parent(): cart.get_parent().remove_child(cart)
		p.add_child(cart)
	riding = null
	var at: Vector3 = spot if spot is Vector3 else p.spots.get(spot, Vector3(p.w / 2.0, 0, p.d / 2.0))
	put_you(at, turn)
	G.place = which
	if which == "town": story.town.p = p
	p.enter(you.position)
	story.town.fed(dreaming)
	if dreaming and story.rounds.on(): story.rounds.after_go()
	stage.relight()
	stage.watch = null
	stage.zoom = home_zoom() * 1.12
	stage.want_zoom = home_zoom()
	Sound.music(p.tune)
	var pic := Art.pic("view-" + view) if view != "" else null
	if pic or words[1] != "":
		await ui.title(words[0], words[1], 0.05 if robot else 2.4, pic)
	busy -= 1
	await ui.fade(0.0, 0.45)


func home_zoom() -> float:
	return place.zoom if place and place.zoom > 0.0 else 13.0


func _make_you() -> void:
	you = Person.make("You", Cast.look("You"))
	you.stepped.connect(func() -> void: Sound.play("step", -20.0, randf_range(0.9, 1.1)))
	cart = Node3D.new()
	dress_cart()


## The cart, with whatever Kit's done to it.
func dress_cart() -> void:
	for c in cart.get_children(): c.queue_free()
	var o := {}
	for k: String in G.flags.get("cart", {}): o[k] = 1
	cart.add_child(Kit.prop("d_cart", o))


func put_you(at: Vector3, turn := 45.0) -> void:
	at = place.nearest_free(at)
	at.y = place.floor_at(at)
	you.position = at
	you.speed = 0.0
	you.pose = "stand"
	you.turn(deg_to_rad(turn), true)
	_y = at.y
	_trail = []
	cart.position = at - you.facing() * 1.1
	cart.position.y = at.y
	stage.focus = at + Vector3(0, 0.8, 0)


## Dressed again, after the mirror.
func dress() -> void:
	if you: you.wear(Cast.look("You"))


# ---------------------------------------------------------------- telling

func wait(s: float) -> void:
	if robot: await get_tree().process_frame
	else: await get_tree().create_timer(s, false).timeout


func say(who: String, text: String, alias := "") -> void:
	ui.say(who, text, alias)
	var p: Person = place.folk.get(who) if place else null
	if who == "You": p = you
	if p: p.talking = 0.6 + text.length() * 0.03
	if robot:
		await robot.heard(who, text)
		return
	await ui.advanced


## Several lines: [who, what] each. A plain string is somebody noticing something: nobody says it.
func talk(lines: Array) -> void:
	busy += 1
	for l: Variant in lines:
		if l is Callable: await l.call()
		elif l is String: await say("You", l)
		else: await say(l[0], l[1], l[2] if l.size() > 2 else "")
	ui.hush()
	busy -= 1


func ask(who: String, text: String, options: Array) -> int:
	busy += 1
	ui.say(who, text)
	if not robot:
		while not ui.line_done(): await get_tree().process_frame
	ui.ask(options)
	var i: int = 0
	if robot:
		await get_tree().process_frame
		i = robot.choose(options)
		ui._pick(i)
	else: i = await ui.picked
	ui.hush()
	busy -= 1
	return i


func bark(text: String, who: Node3D = null, lift := 2.05) -> void:
	ui.bark(who if who else you, text, UI.TEXT, lift)


func play(m: Mini) -> float:
	busy += 1
	m.robot = robot != null
	ui.over.add_child(m)
	var s: float = await m.over
	m.queue_free()
	busy -= 1
	return s


func give(id: String) -> void:
	if G.has(id): return
	G.keeps.append(id)
	Sound.play("item")
	var soap: bool = id in Keeps.SOAPS
	ui.toast(Keeps.called(id), Keeps.ALL[id][2] if not soap else "%d of %d soaps. %s" % [G.keeps.filter(func(k: String) -> bool: return k in Keeps.SOAPS).size(), Keeps.SOAPS.size(), Keeps.ALL[id][2]], UI.AMBER)


func take(id: String) -> void:
	G.keeps.erase(id)


## The next postcard, for doing something worth writing home about.
func postcard() -> void:
	for id: String in Keeps.CARDS:
		if not G.has(id):
			G.keeps.append(id)
			Sound.play("paper")
			ui.toast("A postcard: " + Keeps.called(id), "%s to look at it." % Controls.key("bag"), UI.PINK)
			return


func tip(dollars: float) -> void:
	if story.rounds.day.on():
		story.rounds.day.tipped(dollars)
		return
	G.tips += dollars
	Sound.play("ding", -4.0)
	ui.toast("Tip: $%.2f" % dollars, "", UI.TEAL)


## Looks at something else for a moment.
func cam(what: Variant, zoom := 0.0) -> void:
	if what is Vector3:
		var n := Node3D.new()
		place.add_child(n)
		n.position = what
		what = n
	stage.watch = what
	if zoom > 0.0: stage.want_zoom = zoom


## Up, over and down again, to somewhere that couldn't be walked to.
func leap(to: Vector3, high := 5.0, secs := 1.1) -> void:
	busy += 1
	var from := you.position * Vector3(1, 0, 1)
	var y0 := _y
	to *= Vector3(1, 0, 1)
	var y1 := place.floor_at(to)
	you.face_to(to)
	Sound.play("boing", -3.0, randf_range(0.9, 1.1))
	var fly := func(k: float) -> void:
		you.position = Vector3(lerpf(from.x, to.x, k), you.position.y, lerpf(from.z, to.z, k))
		_y = lerpf(y0, y1, k)
		jump = maxf(0.001, sin(k * PI) * high)
	var t := create_tween()
	t.tween_method(fly, 0.0, 1.0, secs if robot == null else 0.05)
	await t.finished
	jump = 0.0
	_hop = 0.0
	_trail = []
	cart.position = Vector3(you.position.x, _y, you.position.z) - you.facing() * 1.1
	Sound.play("land", -8.0)
	route = PackedVector3Array()
	busy -= 1


func cam_back() -> void:
	stage.watch = null
	stage.want_zoom = home_zoom()


func walk(p: Person, to: Vector3, speed := 2.4, face := -999.0) -> void:
	var way := place.path(p.position, to)
	for q in way:
		while is_instance_valid(p):
			var d := (q - p.position) * Vector3(1, 0, 1)
			var dt := get_process_delta_time()
			if d.length() < 0.08: break
			p.speed = speed
			p.position += d.limit_length((speed if not robot else 30.0) * dt)
			p.position.y = maxf(place.floor_at(p.position), -9.0)
			p.turn(atan2(d.x, d.z))
			await get_tree().process_frame
	if not is_instance_valid(p): return
	p.speed = 0.0
	if face > -900: p.turn(deg_to_rad(face))


# ---------------------------------------------------------------- the cart

func tools() -> Array:
	return range(TOOLS.size()).filter(func(i: int) -> bool: return G.did("tool_" + TOOLS[i][0]))


func give_tool(id: String, about: String) -> void:
	G.done("tool_" + id)
	for i in TOOLS.size():
		if TOOLS[i][0] == id: G.tool = i
	Sound.play("item")
	ui.toast(TOOLS[G.tool][1], about, UI.AMBER)


func tool_id() -> String:
	return TOOLS[G.tool][0] if G.tool in tools() else ""


func turn_tool(way: int) -> void:
	var l := tools()
	if l.size() < 2: return
	G.tool = l[wrapi(l.find(G.tool) + way, 0, l.size())]
	Sound.play("tick", -8.0)
	_said_tool = 1.6


func use_tool(id: String) -> void:
	if tool_id() == "" or not place.things.has(id): return
	busy += 1
	_face(id)
	Sound.play(TOOLS[G.tool][3], -6.0)
	you.pose = "hold"
	await wait(0.5)
	you.pose = "stand"
	await story.tool(id, tool_id())
	busy -= 1


# ---------------------------------------------------------------- every frame

func _process(dt: float) -> void:
	if place == null or you == null: return
	dt = minf(dt, 0.1)
	if playing: G.seconds += dt
	if busy == 0: _move(dt)
	elif you.speed > 0.0 and riding == null: you.speed = 0.0
	story.tick(dt)
	_carry(dt)
	place.tick(dt, you.position)
	_push_cart(dt)
	_reach()
	stage.light(G.hour)
	var eye := stage.watch if stage.watch and is_instance_valid(stage.watch) else null
	var to := (eye.global_position if eye else you.global_position) + Vector3(0, 0.8, 0)
	stage.focus = stage.focus.lerp(to, 1.0 - exp(-dt * (9.0 if eye == null else 3.0)))
	if busy == 0 and Input.is_action_pressed("g_near"): stage.want_zoom = maxf(home_zoom() * 0.6, stage.want_zoom - dt * 9.0)
	if busy == 0 and Input.is_action_pressed("g_farther"): stage.want_zoom = minf(home_zoom() * 1.7, stage.want_zoom + dt * 9.0)
	var rs := RenderingServer
	rs.global_shader_parameter_set("player_at", you.global_position)
	rs.global_shader_parameter_set("peek", 1.0 if place.inside < 0 else 0.0)
	_show_tool(dt)
	ui.clock.text = story.clock() if playing else ""
	ui.hints.text = ""


func _show_tool(dt: float) -> void:
	_said_tool = maxf(0.0, _said_tool - dt)
	var on := playing and tool_id() != "" and place.bright and ui.over.get_child_count() == 0 and not ui.talk.visible
	ui.tool_box.visible = on
	if on:
		var l := tools()
		ui.tool_label.text = ("%s  %s  %s" % [Controls.key("prev"), TOOLS[G.tool][1], Controls.key("next")]) if l.size() > 1 else TOOLS[G.tool][1]
		ui.tool_label.modulate = UI.AMBER if _said_tool > 0.0 else Color.WHITE


func _carry(dt: float) -> void:
	var f := place.floor_at(you.position)
	if absf(f - _y) > 0.2 and _hop <= 0.0:
		_hop = 1.0
		if f > _y: Sound.play("boot", -16.0, 1.3)
	_hop = maxf(0.0, _hop - dt * 4.0)
	if jump <= 0.0 or busy == 0: _y = move_toward(_y, f, dt * maxf(4.0, absf(f - _y) * 9.0))
	you.position.y = _y + jump + sin(_hop * PI) * 0.22 + (ride_y if riding else 0.0)
	if riding:
		riding.position = Vector3(you.position.x, _y + absf(sin(Time.get_ticks_msec() * 0.012)) * 0.25 * clampf(you.speed / 6.0, 0, 1), you.position.z)
		riding.rotation.y = lerp_angle(riding.rotation.y, you.rotation.y, minf(1.0, dt * 10.0))
		if place.things.has(riding.get_meta("id", "")): place.things[riding.get_meta("id")].at = riding.position
		you.pose = "sit"


func _move(dt: float) -> void:
	var s := Controls.stick() * steer
	var run := Input.is_action_pressed("g_run")
	var pace := (5.0 if run else 3.1) * boost
	if riding: pace = 10.5
	if robot: pace = robot.pace
	var step := Vector3.ZERO
	if s.length() > 0.1:
		route = PackedVector3Array()
		route_use = ""
		step = (Vector3(1, 0, -1) * s.x + Vector3(1, 0, 1) * s.y).normalized() * pace * minf(1.0, s.length()) * dt
	elif not route.is_empty():
		var d := (route[0] - you.position) * Vector3(1, 0, 1)
		if d.length() < 0.14:
			route.remove_at(0)
			_stuck = 0.0
		else:
			step = d.limit_length(minf(d.length(), pace * dt))
			_stuck += dt
			if _stuck > 1.2: route = PackedVector3Array()
	elif route_use != "":
		var id := route_use
		route_use = ""
		if place.things.has(id) and _in_reach(id) < 90.0:
			use(id)
			return
	var before := you.position
	if step.length() > 0.0001:
		you.position = place.slide(you.position, step)
		you.turn(atan2(step.x, step.z))
		if you.pose in ["sit", "lie", "ground"] and riding == null: you.pose = "stand"
	you.speed = ((you.position - before) * Vector3(1, 0, 1)).length() / maxf(dt, 0.0001) if step.length() > 0.0001 else 0.0
	if push.length() > 0.01: you.position = place.slide(you.position, push * dt)


## The cart comes along by itself. Nobody's ever asked it to.
func _push_cart(dt: float) -> void:
	cart.visible = story.with_cart() and riding == null
	if not cart.visible: return
	if _trail.is_empty() or _trail[-1].distance_to(you.position) > 0.25: _trail.append(you.position)
	var long := 0.0
	for i in range(_trail.size() - 1, 0, -1):
		long += _trail[i].distance_to(_trail[i - 1])
		if long > 1.7:
			_trail = _trail.slice(i - 1)
			break
	if long < 1.6: return
	var to: Vector3 = _trail[0]
	to.y = place.floor_at(to)
	if to.y <= -9.0: return
	var d := (to - cart.position) * Vector3(1, 0, 1)
	cart.position = cart.position.lerp(to, minf(1.0, dt * 9.0))
	if d.length() > 0.05: cart.rotation.y = lerp_angle(cart.rotation.y, atan2(d.x, d.z) + PI / 2, minf(1.0, dt * 8.0))
	if you.speed > 0.5 and randf() < dt * 0.5: Sound.play("squeak", -22.0, randf_range(0.8, 1.2))


func _in_reach(id: String) -> float:
	if riding and riding.get_meta("id", "") == id: return 99.0
	var q: Dictionary = place.things[id]
	var d: Vector3 = (q.at - you.position) * Vector3(1, 0, 1)
	if d.length() > q.reach + 0.4 + (1.2 if riding else 0.0): return 99.0
	if absf(q.at.y - _y) > 2.2 and not q.has("tall"): return 99.0
	if q.has("door") and q.door.lock == "" and not story.wants(id): return 99.0
	var there: Vector3 = q.at + (you.position - q.at).limit_length(0.1)
	if not q.has("door") and not place.bright and not place.clear(you.position, there): return 99.0
	return d.length() - q.reach * 0.4 - (0.55 if you.facing().dot(d.normalized()) > 0.5 else 0.0) - (1.4 if story.wants(id) else 0.0) - (0.2 if id.begins_with("@") else 0.0)


func _reach() -> void:
	near = ""
	if busy == 0:
		var best := 90.0
		for id: String in place.things:
			var d := _in_reach(id)
			if d < 90.0 and story.wants(id): d -= 3.0 # what the arrow's pointing at comes first
			if d < best and story.usable(id):
				best = d
				near = id
	var n: Node3D = place.things[near].node if near != "" else null
	if n != _glow_on:
		if _glow_on and is_instance_valid(_glow_on): _tint(_glow_on, 0.0)
		_glow_on = n
		if n: _tint(n, 0.14)
	ui.prompt.visible = near != "" and ui.over.get_child_count() == 0
	if ui.prompt.visible:
		var q: Dictionary = place.things[near]
		var t := "%s  %s" % [Controls.key("use"), story.verb(near)]
		if place.bright and tool_id() != "" and q.get("fix", false): t += "     %s  %s" % [Controls.key("tool"), TOOLS[G.tool][2]]
		ui.prompt_label.text = t
		var p := stage.to_screen(q.at + Vector3(0, 2.1 if near.begins_with("@") else _top_of(q), 0))
		ui.prompt.reset_size()
		ui.prompt.position = Vector2(clampf(p.x - ui.prompt.size.x / 2, 12, size.x - ui.prompt.size.x - 12), clampf(p.y - ui.prompt.size.y, 70, size.y - ui.prompt.size.y - 60)).round()


func _top_of(q: Dictionary) -> float:
	if q.has("door"): return 2.2
	if not q.has("top"):
		var top := 0.0
		for m: Node in [q.node] + q.node.find_children("*", "MeshInstance3D", true, false):
			if m is MeshInstance3D:
				var b: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
				top = maxf(top, b.end.y - q.at.y)
		q.top = clampf(top + 0.15, 0.8, 3.2)
	return q.top


func _tint(n: Node3D, a: float) -> void:
	for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
		if m is MeshInstance3D: (m as MeshInstance3D).set_instance_shader_parameter("flash", Color(1.0, 0.9, 0.7, a))


func _face(id: String) -> void:
	var at: Vector3 = place.things[id].at
	if at.distance_to(you.position) > 0.2: you.face_to(at)


func use(id: String) -> void:
	if busy > 0 or not place.things.has(id): return
	busy += 1
	_face(id)
	if id.begins_with("@") and place.folk.has(id.substr(1)):
		var p: Person = place.folk[id.substr(1)]
		if p.pose not in ["sit", "lie", "asleep", "type"]: p.face_to(you.position)
	await story.use(id)
	busy -= 1


# ---------------------------------------------------------------- buttons

func _input(e: InputEvent) -> void:
	Controls.note(e)


func _unhandled_input(e: InputEvent) -> void:
	if not playing or ui.over.get_child_count() > 0: return
	if ui.handle(e): return
	if e.is_action_pressed("g_pause"):
		if busy == 0: pause()
		return
	if busy > 0: return
	if e.is_action_pressed("g_use"):
		if near != "": use(near)
	elif e.is_action_pressed("g_tool"):
		if near != "" and place.bright: use_tool(near)
	elif e.is_action_pressed("g_next"): turn_tool(1)
	elif e.is_action_pressed("g_prev"): turn_tool(-1)
	elif e.is_action_pressed("g_bag"): bag()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _click(e.position)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		if near != "" and place.bright: use_tool(near)


func _click(at: Vector2) -> void:
	var best := 60.0
	var hit := ""
	for id: String in place.things:
		var q: Dictionary = place.things[id]
		if not story.usable(id) or not place.seen(q.at): continue
		var d := stage.to_screen(q.at + Vector3(0, 0.7, 0)).distance_to(at)
		if d < best:
			best = d
			hit = id
	var to := stage.to_ground(at, _y)
	if hit != "":
		if _in_reach(hit) < 90.0:
			use(hit)
			return
		to = place.things[hit].at
		route_use = hit
	route = place.path(you.position, to)
	if not route.is_empty(): route.remove_at(0)
	_stuck = 0.0


## The sign comes on, and hums.
class TitlePage extends Mini.Menu:
	var _pic: Texture2D
	const NAME := ["Checkout", "Is at Eleven"]

	func begin() -> void:
		super()
		_pic = Art.pic("title")

	func row_rect(i: int) -> Rect2:
		return Rect2(96, size.y * 0.52 + i * 50, 380, 45)

	func _draw() -> void:
		var k := maxf(size.x / _pic.get_width(), size.y / _pic.get_height()) * (1.03 + sin(t * 0.13) * 0.02)
		var s := Vector2(_pic.get_size()) * k
		draw_texture_rect(_pic, Rect2((size - s) / 2 + Vector2(sin(t * 0.09) * 8.0, 0), s), false)
		for i in 6: # darker towards the left
			var c0 := Color(0.02, 0.05, 0.09, 0.8 * pow(1.0 - i / 6.0, 1.6))
			var c1 := Color(0.02, 0.05, 0.09, 0.8 * pow(1.0 - (i + 1) / 6.0, 1.6))
			draw_polygon(PackedVector2Array([Vector2(i * 120, 0), Vector2(i * 120 + 120, 0), Vector2(i * 120 + 120, size.y), Vector2(i * 120, size.y)]), PackedColorArray([c0, c1, c1, c0]))
		var lit := 1.0 if t > 1.7 else (1.0 if fmod(t * 7.3, 1.0) > 0.55 - t * 0.2 else 0.12)
		if fmod(t, 13.0) > 12.8: lit = 0.35
		for i in 2:
			var at := Vector2(88 + i * 26, 168 + i * 112)
			var px := 132 if i == 0 else 118
			var second := lit if i == 0 or t > 2.6 or fmod(t * 5.1, 1.0) > 0.7 else 0.12
			for q: Array in [[44, 0.05], [30, 0.08], [18, 0.14], [9, 0.3]]:
				draw_string_outline(Kit.neon, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, q[0], Color(1.0, 0.22, 0.36, q[1] * second))
			draw_string(Kit.neon, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.4, 0.16, 0.2).lerp(Color("ffe9e4"), second))
		text(Vector2(100, 336), "Yawning Gap. Mind it.", 24, Color("ffe0b0"))
		for i in rows.size():
			var r := row_rect(i)
			var on := i == at_
			draw_rect(r, Color(1.0, 0.3, 0.42, 0.85) if on else Color(0.03, 0.09, 0.11, 0.72))
			text(r.position + Vector2(18, 30), rows[i][0], 25, Color.WHITE if on else UI.TEXT, Kit.bold)
		var v := "Version " + Game.VERSION
		text(Vector2(size.x - 130, size.y - 20), v, 18, Color(1, 1, 1, 0.6))
