class_name Small3
## Small games that each want something different: walking softly, feeding a fire, easing a stiff arm, finding the right tone, waiting for the room, and long ones and short ones.


## Something soft underneath, so it's standing on the ground.
static func shade(m: CanvasItem, at: Vector2, w: float, h: float) -> void:
	m.draw_set_transform(at, 0.0, Vector2(1.0, h / w))
	m.draw_circle(Vector2.ZERO, w, Color(0.05, 0.03, 0.12, 0.2))
	m.draw_circle(Vector2.ZERO, w * 0.7, Color(0.05, 0.03, 0.12, 0.2))
	m.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## From one color at the top to another at the bottom.
static func sky(m: CanvasItem, r: Rect2, top: Color, low: Color) -> void:
	m.draw_polygon(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]), PackedColorArray([top, top, low, low]))


## Your own skin, hair or top, however you've been made.
static func own(what: String) -> Color:
	var c: Variant = Cast.look("You").get(what, "")
	return Color(c) if c is String and c != "" or c is Color else Color({"skin": "ecc0a4", "hair": "5a4030"}.get(what, "2f8a80"))


## You, side on, going right. `foot` is where you're standing, `walk` how far through a step you are, and `hands` how far up they're held.
static func you(m: CanvasItem, foot: Vector2, walk: float, tilt := 0.0, hands := Vector2(40, -92)) -> void:
	var l := Cast.look("You")
	var skin := Color(str(l.get("skin", "ecc0a4")))
	var hair := Color(str(l.get("hair", "5a4030")))
	var top := Color(str(l.get("top", "2f8a80")))
	shade(m, foot + Vector2(0, 2), 40, 9)
	var hip := foot + Vector2(0, -56 - absf(sin(walk)) * 3.0)
	for k: float in [-1.0, 1.0]:
		var a := sin(walk) * k * 0.5
		var knee := hip + Vector2(sin(a) * 28.0 + 4.0, 28)
		var toe := Vector2(hip.x + sin(a) * 46.0, foot.y - 5.0 - maxf(0.0, cos(walk) * k) * 9.0)
		var c := Color("2c3448") if k > 0.0 else Color("20263a")
		m.draw_polyline(PackedVector2Array([hip, knee, toe]), c, 17, true)
		m.draw_circle(knee, 8, c)
		m.draw_line(toe + Vector2(-7, 1), toe + Vector2(13, 1), Color("14141e"), 11)
	var neck := hip + Vector2(tilt * 12.0 + 3.0, -52)
	m.draw_line(hip, neck, top.darkened(0.25), 38, true)
	m.draw_line(hip + Vector2(2, 0), neck + Vector2(3, 0), top, 30, true)
	m.draw_circle(neck, 17, top)
	m.draw_line(hip + Vector2(-16, 0), hip + Vector2(19, 0), top.darkened(0.4), 6)
	var head := neck + Vector2(5 + tilt * 6.0, -32)
	m.draw_line(neck, head, skin.darkened(0.15), 13)
	m.draw_circle(head + Vector2(-5, -5), 25, hair)
	m.draw_circle(head + Vector2(3, 2), 20, skin)
	m.draw_circle(head + Vector2(23, 4), 5, skin)
	m.draw_circle(head + Vector2(-5, 4), 5, skin.darkened(0.14))
	m.draw_colored_polygon(PackedVector2Array([head + Vector2(-20, -4), head + Vector2(-10, -26), head + Vector2(12, -25), head + Vector2(22, -9), head + Vector2(4, -10), head + Vector2(-6, -2)]), hair)
	m.draw_circle(head + Vector2(13, 1), 2.6, Color("241828"))
	m.draw_line(head + Vector2(11, 11), head + Vector2(17, 10), Color("8a4a48"), 2.5)
	if hands != Vector2.ZERO:
		m.draw_polyline(PackedVector2Array([neck + Vector2(2, 8), neck + Vector2(16, 30), foot + hands]), top.darkened(0.12), 12, true)
		m.draw_circle(foot + hands, 7, skin)


## A tray of cups, and a long way to go with it. Go gently: it's setting off, stopping, and going over an edge that slops it. `n` is how many cups.
class Carry extends Mini:
	var gone := 0.0
	var v := 0.0 # how fast, from 0 to 1
	var slop := 0.0 # which way it's leaning in the cups, and at 1 it's over
	var pace := 0.0
	var ouch := 0.0
	var drops := 0
	var walk := 0.0
	var push := 0.0
	var wet: Array = [] # [where, which way, how much of it's left]
	const EDGES := 6
	const LONG := 3000.0

	func party() -> Array: return ["suds", Color("e8d0a8")]
	func poor() -> float: return 0.45
	func auto() -> void: gone = 1.0
	func best_yet() -> float: return 1.0 / (1.0 + drops * 0.5)

	func _input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: push = 1.0 if e.pressed else 0.0

	## How far to the next edge there is to step over.
	func to_edge() -> float:
		for i in EDGES: if (i + 1.0) / (EDGES + 1.0) > gone: return (i + 1.0) / (EDGES + 1.0) - gone
		return 1.0

	func step(dt: float) -> void:
		for q: Array in wet:
			q[1].y += dt * 700.0
			q[0] += q[1] * dt
			q[2] -= dt * 1.6
		wet = wet.filter(func(q: Array) -> bool: return q[2] > 0.0)
		ouch = maxf(0.0, ouch - dt)
		if ended or ouch > 0.0: return
		var hard := Settings.by_more(0.7, 1.0)
		var was := v
		v = move_toward(v, maxf(push, clampf(Controls.stick().x, 0.0, 1.0)), dt * 2.2)
		pace += (-20.0 * slop - 1.3 * pace) * dt - (v - was) * 3.4 * hard
		var before := gone
		gone += v * dt * 0.095 * float(o.get("quick", 1.0))
		walk += v * dt * 9.0
		for i in EDGES:
			var at := (i + 1.0) / (EDGES + 1.0)
			if before < at and gone >= at: # over the edge: the faster it's taken, the more of a jolt it is
				pace -= 3.7 * v * v * hard
				Sound.play("chime" if v < 0.55 else "clunk", -16.0 + v * 8.0, 1.5)
		slop += pace * dt
		if absf(slop) > 1.0:
			drops += 1
			ouch = 1.2
			for i in 16: wet.append([Vector2(randf_range(-90, 90), -150), Vector2(signf(slop) * randf_range(40, 220), randf_range(-260, -80)), 1.0])
			slop = 0.0
			pace = 0.0
			v = 0.0
			Sound.play("clunk", 0.0, 1.4)
		if gone >= 1.0:
			gone = 1.0
			Sound.play("win", -6.0)
			end(1.0 / (1.0 + drops * 0.5), 1.0 if not robot else 0.0)

	func _cup(at: Vector2, tilt: float, big: float) -> void:
		draw_set_transform(at, tilt, Vector2(big, big))
		draw_colored_polygon(PackedVector2Array([Vector2(-21, 1), Vector2(21, 1), Vector2(13, 7), Vector2(-13, 7)]), Color("cfd8ea"))
		draw_arc(Vector2(16, -9), 7, -1.6, 1.8, 8, Color("e4ecf8"), 3.5)
		draw_colored_polygon(PackedVector2Array([Vector2(-15, -19), Vector2(15, -19), Vector2(12, -5), Vector2(6, 1), Vector2(-6, 1), Vector2(-12, -5)]), Color("fbfaf4"))
		draw_line(Vector2(-13, -12), Vector2(13, -12), Color("3a62b8"), 3)
		draw_line(Vector2(-14, -19), Vector2(14, -19), Color("a8683a"), 3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		frame(o.get("head", "Softly"), "Walk: %s.  Slow down for the edges." % Controls.key("move"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("26366e"), Color("d8907a"))
		var way := gone * LONG
		for i in 9: # a long way off, and slower
			var x := r.position.x + fposmod(i * 131.0 - way * 0.12, 1140.0) - 130.0
			var w: float = 110.0 + (i % 3) * 34.0
			for k in 24: # in slices, so it can go off the side
				var a := maxf(x + k * w / 12.0, r.position.x)
				var b := minf(x + (k + 1) * w / 12.0, r.end.x)
				if b - a < 0.5: continue
				var low := r.position.y + 268
				var tall := 44.0 + (i % 4) * 17
				draw_colored_polygon(PackedVector2Array([Vector2(a, low), Vector2(a, low - 1 - sin((a - x) / w * PI / 2.0) * tall), Vector2(b, low - 1 - sin((b - x) / w * PI / 2.0) * tall), Vector2(b, low)]), Color("6a5a8a"))
		var water := r.position.y + 262.0
		Small3.sky(self, Rect2(r.position.x, water, r.size.x, r.end.y - water), Color("b87a86"), Color("2c4478"))
		for i in 26:
			var x := fposmod(i * 83.0 - way * (0.3 + (i % 5) * 0.12), 840.0) + 14.0
			draw_line(Vector2(r.position.x + x, water + 12 + (i * 37) % 150), Vector2(r.position.x + x + 20, water + 12 + (i * 37) % 150), Color(1, 0.9, 0.85, 0.26), 2.5)
		var me := Vector2(r.position.x + 290.0, r.position.y + 352.0)
		var step_ := LONG / (EDGES + 1.0)
		for i in EDGES + 1: # a plate each, with a rim to get over
			var x0 := me.x + i * step_ - way
			var x1 := x0 + step_
			var a := maxf(x0 + 5, r.position.x)
			var b := minf(x1 - 5, r.end.x)
			if b - a < 3.0: continue
			draw_rect(Rect2(a, me.y + 24, b - a, 15), Color(0.08, 0.1, 0.26, 0.4))
			draw_rect(Rect2(a, me.y, b - a, 25), Color("a9b6d4"))
			draw_rect(Rect2(a, me.y, b - a, 15), Color("f6f4ee"))
			draw_rect(Rect2(a, me.y + 6, b - a, 4), Color("3a62b8"))
			for q: float in [x0 + 5, x1 - 5]: if q > r.position.x + 12 and q < r.end.x - 12:
				draw_circle(Vector2(q, me.y + 6), 11, Color("a9b6d4"))
				draw_circle(Vector2(q, me.y + 4), 10, Color("fffdf6"))
				draw_circle(Vector2(q, me.y + 4), 4, Color("e0b04a"))
		for i in 12: # reeds, nearer than you are
			var x := r.position.x + fposmod(i * 151.0 - way * 1.35, 1010.0) - 60.0
			if x < r.position.x + 22 or x > r.end.x - 22: continue
			for k in 3: draw_line(Vector2(x + k * 9, r.end.y), Vector2(x + k * 13 - 8 + sin(t + i) * 4.0, r.end.y - 38 - k * 11), Color("20304a"), 5)
		var near := to_edge() * LONG
		if near < 230.0 and not ended: # here's one coming
			draw_arc(Vector2(me.x + near, me.y + 4), 22 + sin(t * 7.0) * 3.0, 0, TAU, 24, UI.PINK if v > 0.6 else UI.TEAL, 4)
		var lift := absf(sin(walk)) * 3.0
		var tilt := slop * 0.16
		Small3.you(self, me, walk, 0.0, Vector2(46, -84 - lift))
		var tray := me + Vector2(134, -90 - lift)
		var n: int = o.get("n", 11)
		var side := Vector2.from_angle(tilt)
		draw_line(tray - side * 118.0 + Vector2(0, 5), tray + side * 118.0 + Vector2(0, 5), Color("6a7488"), 7, true)
		draw_line(tray - side * 118.0, tray + side * 118.0, Color("e0e6f2"), 6, true)
		for i in n: # as many as go along, and the rest on top
			var row := 0 if i < 6 else 1
			var many := mini(6, n) if row == 0 else n - 6
			var k: float = (i if row == 0 else i - 6) - (many - 1) / 2.0
			_cup(tray + side * k * 38.0 + side.orthogonal() * (9.0 + row * 25.0) + Vector2(0, sin(ouch * 30.0 + i) * 9.0 * ouch), tilt * 1.5 + sin(t * 19.0 + i) * 0.05 * absf(slop), 0.92)
		for q: Array in wet: draw_circle(tray + Vector2(0, 150) + q[0], 5.0 * q[2] + 1.0, Color("b8743e"))
		# what it's doing in the cup, close to
		var c := r.position + Vector2(772, 100)
		draw_circle(c, 80, Color(0.08, 0.04, 0.14, 0.75))
		draw_arc(c, 80, 0, TAU, 48, UI.PINK if absf(slop) > 0.7 or ouch > 0.0 else UI.TEAL if absf(slop) < 0.4 else UI.AMBER, 5, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-50, -32), c + Vector2(50, -32), c + Vector2(43, 14), c + Vector2(22, 40), c + Vector2(-22, 40), c + Vector2(-43, 14)]), Color("fbfaf4"))
		var up := slop * 16.0
		draw_colored_polygon(PackedVector2Array([c + Vector2(-44, -6 + up), c + Vector2(44, -6 - up), c + Vector2(38, 12), c + Vector2(19, 34), c + Vector2(-19, 34), c + Vector2(-38, 12)]), Color("b8743e"))
		draw_line(c + Vector2(-44, -6 + up), c + Vector2(44, -6 - up), Color("e0a868"), 4, true)
		draw_line(c + Vector2(-50, -32), c + Vector2(50, -32), Color("3a62b8"), 4)
		bar(area.position + Vector2(400, 26), 280, gone, UI.TEAL)
		text(area.position + Vector2(700, 42), "nearly there" if gone > 0.7 else o.get("to", "the far side"), 20, UI.DIM)
		if ouch > 0.0: middle(Vector2(area.get_center().x - 60, r.position.y + 60), o.get("oops", "It's all right. They bounce."), 26, Color("fff0dc"), Kit.bold)


## A fire that eats feathers. Give it another when there's room for it: too much at once, and it goes out in a sulk. `feed` is a list of [words, how big].
class Stoke extends Mini:
	var fuel := 0.3
	var winks := 0.0
	var choke := 0.0
	var smothered := 0
	var n := 0 # how many have gone in
	var toss := 0.0
	var smoke: Array = []
	var blaze := 0.4

	func party() -> Array: return ["feather", Color("ffd0a0"), true]
	func feed(i: int) -> Array:
		var l: Array = o.get("feed", [["Ten winks", 0.2], ["A comforter", 0.42], ["Ten winks", 0.2], ["A good pillow", 0.3]])
		return l[i % l.size()]

	## Whether the next one would go in.
	func room() -> bool: return fuel + feed(n)[1] <= 1.0

	func auto() -> void:
		if room(): _throw()

	func best_yet() -> float: return 1.0 / (1.0 + smothered * 0.4)

	func _input(e: InputEvent) -> void:
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_throw()

	func _throw() -> void:
		if ended or choke > 0.0 or toss > 0.0: return
		var fits := room()
		fuel += feed(n)[1]
		n += 1
		toss = 1.0
		if fits: Sound.play("whoosh", -8.0, 1.2)
		else:
			fuel = 1.0
			choke = 2.0
			smothered += 1
			Sound.play("bonk", -6.0, 0.7)

	func step(dt: float) -> void:
		if robot: dt *= 8.0
		toss = maxf(0.0, toss - dt * 3.0)
		for q: Array in smoke:
			q[0] += q[1] * dt
			q[2] -= dt * 0.8
		smoke = smoke.filter(func(q: Array) -> bool: return q[2] > 0.0)
		if smoke.size() < 40 and randf() < dt * (30.0 if choke > 0.0 else 9.0 * blaze):
			smoke.append([Vector2(randf_range(-90, 90), randf_range(-30, 20)), Vector2(randf_range(-20, 20), randf_range(-150, -80)), 1.0, choke > 0.0])
		if ended: return
		if choke > 0.0:
			choke -= dt
			blaze = move_toward(blaze, 0.05, dt * 3.0)
			fuel = move_toward(fuel, 0.55, dt * 0.24)
			return
		fuel = maxf(0.0, fuel - dt * Settings.by(0.115, 0.15))
		blaze = move_toward(blaze, 0.0 if fuel < 0.02 else 0.3 + fuel * 0.7, dt * 1.5)
		var was := winks
		winks = minf(40.0, winks + dt * 3.4 * blaze * float(o.get("quick", 1.0)) if fuel > 0.02 else winks)
		if int(was / 10.0) != int(winks / 10.0): Sound.play("good", -8.0, 0.8 + winks * 0.01)
		if winks >= 40.0:
			Sound.play("win", -4.0)
			end(1.0 / (1.0 + smothered * 0.4), 1.2 if not robot else 0.0)

	func _feather(at: Vector2, turn: float, c: Color) -> void:
		draw_set_transform(at, turn, Vector2.ONE)
		draw_colored_polygon(PackedVector2Array([Vector2(-15, 0), Vector2(-5, -6), Vector2(9, -5), Vector2(16, 0), Vector2(8, 5), Vector2(-6, 5)]), c)
		draw_line(Vector2(-19, 0), Vector2(12, 0), c.darkened(0.25), 2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	## What's next to go in: down in a heap, or a quilt, or a pillow.
	func _next(at: Vector2, what: String, k: float) -> void:
		if "comforter" in what.to_lower(): # it's a fat one, folded
			for i in 3: draw_rect(Rect2(at + Vector2(-58, 6 - i * 17) * k, Vector2(116, 18) * k), Color("c8505a").lightened(i * 0.12))
			for i in 3: draw_line(at + Vector2(-54, 14 - i * 17) * k, at + Vector2(54, 14 - i * 17) * k, Color("f4d8c0"), 2)
		elif "pillow" in what:
			var pts := PackedVector2Array()
			for i in 25:
				var v := Vector2.from_angle(i * TAU / 24.0)
				pts.append(at + Vector2(signf(v.x) * pow(absf(v.x), 0.45) * 46.0, signf(v.y) * pow(absf(v.y), 0.5) * 24.0 - 4.0) * k)
			draw_colored_polygon(pts.slice(0, 24), Color("fbf6ea"))
			draw_polyline(pts, Color("c8a878"), 3, true)
		else: for i in 9: _feather(at + Vector2(sin(i * 2.4) * 30.0, 12 - i * 4.0) * k, i * 1.3, Color("f4f0e8").darkened((i % 3) * 0.07))

	func _draw() -> void:
		frame(o.get("head", "Keep it in"), "%s throws the next one in, when there's room." % Controls.key("use"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("2a1c30"), Color("4a2c30"))
		for i in 8: for j in 12: # boiler plate
			draw_circle(r.position + Vector2(24 + j * 76, 22 + i * 58), 3.5, Color(1, 0.8, 0.6, 0.12))
		var c := r.position + Vector2(380, 218)
		var flick := 1.0 + sin(t * 17.0) * 0.03 + sin(t * 29.0) * 0.02
		for i in 4: draw_circle(c, (176 + i * 9) * flick, Color(1.0, 0.5, 0.2, 0.07 * blaze))
		draw_circle(c, 176, Color("20181e"))
		draw_circle(c, 166, Color("7a5a44"))
		draw_circle(c, 150, Color("140a0e"))
		for i in 16: draw_circle(c + Vector2.from_angle(i * TAU / 16.0) * 158.0, 5, Color("c89a68"))
		var floor_ := c.y + 118.0
		for q: Array in [[1.0, Color("d8402a")], [0.72, Color("ff8a2a")], [0.42, Color("ffe08a")]]: # it leans about
			for i in 7:
				var x := (i - 3) * 30.0
				var tall: float = (70.0 + 150.0 * blaze) * q[0] * (1.0 - absf(i - 3) * 0.17) * (0.86 + 0.18 * sin(t * (9.0 + i) + i * 2.0)) * minf(1.0, blaze * 4.0)
				var w: float = 27.0 * q[0]
				if tall > 6.0: draw_colored_polygon(PackedVector2Array([Vector2(c.x + x - w, floor_), Vector2(c.x + x - w * 0.7, floor_ - tall * 0.5), Vector2(c.x + x + sin(t * 7.0 + i) * 9.0, floor_ - tall), Vector2(c.x + x + w * 0.7, floor_ - tall * 0.5), Vector2(c.x + x + w, floor_)]), q[1])
		for i in int(fuel * 46.0):
			var y := floor_ - 6.0 - i * 3.8
			var w := sqrt(maxf(0.0, 140.0 * 140.0 - pow(y - c.y, 2.0))) * 0.9
			_feather(Vector2(c.x + sin(i * 2.39) * w, y), i * 1.7, Color("f4ece0").lerp(Color("ff9a4a"), 0.4 * blaze * absf(sin(t * 3.0 + i))))
		var brim := floor_ - 178.0
		draw_dashed_line(Vector2(c.x - 124, brim), Vector2(c.x + 124, brim), UI.PINK, 3, 11)
		if choke <= 0.0 and not ended: # where it'd come to, with the next one on
			var y := floor_ - 178.0 * minf(1.12, fuel + feed(n)[1])
			var w := sqrt(maxf(0.0, 146.0 * 146.0 - pow(y - c.y, 2.0)))
			draw_line(Vector2(c.x - w, y), Vector2(c.x + w, y), UI.TEAL if room() else UI.PINK, 5)
		for q: Array in smoke: draw_circle(c + q[0], (13.0 if q[3] else 4.0) * (1.3 - q[2] * 0.5), Color(Color("8a8088") if q[3] else Color("ffc060"), q[2] * 0.6))
		draw_arc(c, 150, 0, TAU, 48, Color("3a2a2a"), 8, true)
		# you, with the shovel
		var foot := r.position + Vector2(92, 404)
		var swing := sin(toss * PI) * 46.0
		Small3.you(self, foot, 0.4, 0.3 + toss * 0.4, Vector2(48 + swing * 0.7, -78 - swing * 0.4))
		var hold := foot + Vector2(48 + swing * 0.7, -78 - swing * 0.4)
		draw_line(hold - Vector2(34, -14), hold + Vector2(56, -10), Color("8a5a34"), 7, true)
		draw_colored_polygon(PackedVector2Array([hold + Vector2(50, -22), hold + Vector2(98, -22), hold + Vector2(106, -8), hold + Vector2(96, 4), hold + Vector2(50, 2)]), Color("9aa4b4"))
		if toss <= 0.0 and choke <= 0.0 and not ended: _next(hold + Vector2(76, -32), feed(n)[0], 0.52)
		# what's to come, and how many winks that makes
		var side := r.position + Vector2(716, 40)
		text(side + Vector2(-88, 0), "Next", 21, UI.DIM)
		for i in 3:
			var at := side + Vector2(-28, 52 + i * 76)
			draw_rect(Rect2(at - Vector2(60, 36), Vector2(208, 68)), Color(0, 0, 0, 0.34 if i else 0.55))
			if i == 0: draw_rect(Rect2(at - Vector2(60, 36), Vector2(208, 68)), UI.TEAL if room() else UI.PINK, false, 3)
			_next(at + Vector2(-20, 2), feed(n + i)[0], 0.6)
			text(at + Vector2(22, 7), feed(n + i)[0], 20, UI.TEXT if i == 0 else UI.DIM)
		middle(side + Vector2(16, 312), "%d" % int(winks), 62, UI.AMBER, Kit.bold)
		middle(side + Vector2(16, 340), "winks, of forty", 21, UI.TEXT)
		bar(side + Vector2(-90, 354), 212, winks / 40.0, UI.AMBER)
		var said := ""
		if ended: said = o.get("yes", "WHOOMPH.")
		elif choke > 0.0: said = "Too much. It's sulking."
		elif fuel < 0.06: said = "It's hungry."
		if said != "": middle(Vector2(c.x, r.position.y + 34), said, 34, UI.PINK if choke > 0.0 else UI.AMBER, Kit.title)


## Something stuck, or something that's got to be held in. Hold, and ease off before it goes too far. `rounds` is a list of [words, how much it'll stand], and `what` is "arm" or "face".
class Ease extends Mini:
	var strain := 0.0
	var n := 0
	var done := 0.0
	var held := false
	var hurt := 0.0
	var down := false # the button, whatever's made of it
	var slips := 0
	var said := ""
	var shown := 0.0
	var _late := false
	const LOW := 0.3 # less than this and nothing's happening

	func party() -> Array: return ["star", Color("ffe08a"), true]
	func poor() -> float: return 0.4
	func most() -> float: return minf(0.96, float(o.rounds[n][1]) * Settings.by(1.12, 1.0))

	func auto() -> void: held = strain < most() - 0.12

	func _input(e: InputEvent) -> void:
		var mouse: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
		if not mouse and not e.is_action("g_use"): return
		get_viewport().set_input_as_handled()
		down = e.is_pressed()

	func best_yet() -> float: return 1.0 / (1.0 + slips * 0.4)

	func hold_on(secs: float) -> void:
		super(secs)
		_late = true

	func step(dt: float) -> void:
		if _late: # held since before it began
			_late = false
			down = Input.is_action_pressed("g_use") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if not robot: held = down
		hurt = maxf(0.0, hurt - dt)
		shown = maxf(0.0, shown - dt)
		if ended: return
		if hurt > 0.0:
			held = false
			strain = move_toward(strain, 0.0, dt * 2.0)
			return
		strain = clampf(strain + (Settings.by(0.55, 0.72) if held else -0.62) * dt, 0.0, 1.0)
		if strain > most():
			hurt = 0.9
			slips += 1
			done = maxf(0.0, done - 0.25)
			said = o.get("no", "Clonk.")
			shown = 0.9
			Sound.play(o.get("bad", "clunk"), -4.0, 0.9)
			return
		if strain > LOW:
			var was := done
			done += dt * (0.12 + 0.3 * strain) * (1.0 if not robot else 6.0)
			if int(was * 9.0) != int(done * 9.0): Sound.play(o.get("noise", "creak"), -14.0, 0.8 + done * 0.3)
		if done >= 1.0:
			said = o.get("yes", "CREEEAK.")
			shown = 1.1
			Sound.play("good", -4.0)
			if n == o.rounds.size() - 1:
				done = 1.0
				end(1.0 / (1.0 + slips * 0.4), 1.3 if not robot else 0.0)
			else:
				n += 1
				done = 0.0
				strain = 0.0

	func _draw() -> void:
		frame(o.get("head", "Gently"), "Hold %s, and ease off before it goes." % Controls.key("use"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		var all: float = (n + done) / o.rounds.size()
		var shake_ := Vector2(sin(t * 47.0), cos(t * 53.0)) * (maxf(0.0, strain / most() - 0.5) * 7.0 + hurt * 5.0)
		if o.get("what", "arm") == "face": _face(r, shake_, all)
		else: _arm(r, shake_, all)
		draw_rect(Rect2(r.position + Vector2(0, 8), Vector2(876, 44)), Color(0.06, 0.03, 0.1, 0.6))
		middle(Vector2(r.get_center().x, r.position.y + 39), o.rounds[n][0], 27, UI.TEXT)
		# how it feels: round it goes, and the pink bit's too far
		var c := r.position + Vector2(756, 236)
		draw_circle(c, 82, Color(0.06, 0.03, 0.1, 0.72))
		var from := PI * 0.75
		var turn := PI * 1.5
		draw_arc(c, 62, from, from + turn, 48, Color(1, 1, 1, 0.14), 16, true)
		draw_arc(c, 62, from + turn * most(), from + turn, 24, Color(UI.PINK, 0.6), 16, true)
		draw_arc(c, 62, from + turn * LOW - 0.02, from + turn * LOW + 0.02, 4, UI.TEXT, 18)
		if strain > 0.01: draw_arc(c, 62, from, from + turn * strain, 40, UI.PINK if hurt > 0.0 else UI.TEAL if strain < most() - 0.14 else UI.AMBER, 16, true)
		var key := Controls.key("use")
		draw_circle(c, 34.0 - (4.0 if held else 0.0), UI.TEAL if held else Color("3a3048"))
		middle(c + Vector2(0, 9), key if key.length() < 6 else "!", 25, UI.BACK if held else UI.TEXT, Kit.bold)
		for i in o.rounds.size():
			var at := Vector2(r.position.x + 656 + i * 70, r.position.y + 372)
			bar(at, 60, 1.0 if i < n else done if i == n else 0.0, UI.TEAL)
		if shown > 0.0: middle(Vector2(r.position.x + 330, r.end.y - 22), said, 40, UI.PINK if hurt > 0.0 else UI.AMBER, Kit.title)

	## Bronze, gone green, and it's been up there a long time. It comes down as it goes.
	func _arm(r: Rect2, shake_: Vector2, all: float) -> void:
		Small3.sky(self, r, Color("3a4a7a"), Color("d8a080"))
		for i in 6: draw_rect(Rect2(r.position + Vector2(20 + i * 150, 250 - (i * 47) % 90), Vector2(110, 186 + (i * 47) % 90)), Color("5a4a6a"))
		for i in 18: if (i * 7) % 5 < 3: draw_rect(Rect2(r.position + Vector2(38 + (i % 6) * 150, 300 + (i / 6) * 44 - ((i % 6) * 47) % 90 + 20), Vector2(20, 24)), Color("f0c070", 0.75))
		var col := Color("4a8a74")
		var dark := Color("2a5a50")
		var light := Color("86c0a4")
		var b := r.position + Vector2(210, 436)
		draw_colored_polygon(PackedVector2Array([b + Vector2(-104, 0), b + Vector2(-84, -170), b + Vector2(-40, -206), b + Vector2(44, -206), b + Vector2(88, -166), b + Vector2(102, 0)]), dark)
		draw_colored_polygon(PackedVector2Array([b + Vector2(-92, 0), b + Vector2(-74, -164), b + Vector2(-36, -196), b + Vector2(34, -196), b + Vector2(62, -160), b + Vector2(66, 0)]), col)
		for i in 4: draw_circle(b + Vector2(4, -160 + i * 42), 7, light)
		draw_line(b + Vector2(-70, -166), b + Vector2(64, -30), light, 12)
		for q: float in [-1.0, 1.0]:
			draw_rect(Rect2(b + Vector2(q * 66 - 26, -200), Vector2(52, 15)), light)
			for i in 5: draw_line(b + Vector2(q * 66 - 20 + i * 10, -186), b + Vector2(q * 66 - 20 + i * 10, -168), light.darkened(0.2), 5)
		var h := b + Vector2(4, -246) + shake_ * 0.3
		draw_rect(Rect2(h + Vector2(-18, 20), Vector2(36, 34)), dark)
		draw_circle(h, 42, dark)
		draw_circle(h + Vector2(-3, -2), 39, col)
		draw_colored_polygon(PackedVector2Array([h + Vector2(-60, -14), h + Vector2(-44, -48), h + Vector2(0, -70), h + Vector2(44, -48), h + Vector2(60, -14), h + Vector2(0, -28)]), dark)
		draw_colored_polygon(PackedVector2Array([h + Vector2(-52, -20), h + Vector2(-38, -46), h + Vector2(0, -62), h + Vector2(24, -52), h + Vector2(0, -32)]), light)
		var wide := 7.0 if strain < most() * 0.75 else 10.0
		for q: float in [-1.0, 1.0]:
			draw_circle(h + Vector2(14 + q * 13, -4), wide, Color("f0f4e8"))
			draw_circle(h + Vector2(14 + q * 13 + 2, -2), 3.5, Color("16302c"))
		draw_polyline(PackedVector2Array([h + Vector2(-10, 14), h + Vector2(4, 9), h + Vector2(16, 13), h + Vector2(28, 9), h + Vector2(42, 15)]), light, 8, true)
		draw_line(h + Vector2(8, 24), h + Vector2(26, 24 - all * 5.0), Color("16302c"), 4)
		# the shoulder first, then the elbow, then the finger
		var parts := [0.0, 0.0, 0.0]
		for i in 3: parts[i] = clampf(all * 3.0 - i, 0.0, 1.0)
		var s := b + Vector2(70, -168)
		var a1 := lerpf(-0.8, 0.2, parts[0])
		var a2: float = a1 + lerpf(0.05, 0.7, parts[1])
		var elbow := s + Vector2.from_angle(a1) * 116.0 + shake_ * 0.4
		var hand := elbow + Vector2.from_angle(a2) * 92.0 + shake_ * 0.7
		for q: Array in [[dark, 46.0, Vector2(0, 4)], [col, 36.0, Vector2.ZERO], [light, 7.0, Vector2(0, -11)]]:
			draw_line(s + q[2], elbow + q[2], q[0], q[1], true)
			draw_line(elbow + q[2], hand + q[2], q[0], q[1] * 0.82, true)
			if q[1] > 10.0: for at: Vector2 in [s, elbow]: draw_circle(at + q[2], q[1] * 0.5, q[0])
		draw_circle(elbow, 9, dark)
		draw_line(hand - Vector2.from_angle(a2) * 12.0, hand, light, 36)
		draw_circle(hand, 21, dark)
		draw_circle(hand + Vector2(-1, -2), 18, col)
		var tip := hand + Vector2.from_angle(a2 + lerpf(0.0, 1.0, parts[2])) * 48.0
		draw_line(hand, tip, dark, 15, true)
		draw_line(hand, tip, col, 10, true)
		for i in 3: draw_circle(hand + Vector2.from_angle(a2 + 0.7 + i * 0.45) * 17.0, 9, col.darkened(0.12))
		if hurt <= 0.0 and strain > LOW: for i in 5: # a hundred years of dust
			var k := fposmod(t * 0.9 + i * 0.2, 1.0)
			draw_circle((s if n == 0 else elbow if n == 1 else hand) + Vector2((i - 2) * 13.0, 18 + k * 74.0), 6.0 * (1.0 - k) + 1.0, Color("d8ccb0", 0.7 * (1.0 - k)))
		var pig := tip + Vector2(0, -16) - Vector2(0, hurt * 46.0) # and it isn't getting off
		draw_circle(pig, 16, Color("8a90a8"))
		draw_colored_polygon(PackedVector2Array([pig + Vector2(-10, -6), pig + Vector2(-38, 4), pig + Vector2(-8, 10)]), Color("6a708a"))
		draw_circle(pig + Vector2(12, -15), 10, Color("5a9a8a"))
		draw_colored_polygon(PackedVector2Array([pig + Vector2(20, -18), pig + Vector2(32, -13), pig + Vector2(20, -10)]), UI.AMBER)
		draw_circle(pig + Vector2(15, -17), 3, UI.BACK)

	## A straight face, only just.
	func _face(r: Rect2, shake_: Vector2, _all: float) -> void:
		Small3.sky(self, r, Color("4a2a5a"), Color("c85a80"))
		var c := r.position + Vector2(330, 236)
		for i in 14: # it's coming up from somewhere
			var k := fposmod(t * (0.4 + strain) + i / 14.0, 1.0)
			var at := c + Vector2.from_angle(i * 2.4) * (130.0 + k * 190.0)
			if r.grow(-30).has_point(at) and at.y > r.position.y + 90: text(at, "ha" if i % 3 else "HA", int(15 + strain * 24.0), Color(1.0, 0.9, 0.7, (1.0 - k) * (0.15 + strain * 0.75)), Kit.bold)
		var who: String = o.get("who", "")
		var face := Figures.pic(who, hurt > 0.0 or strain > most() - 0.1)
		var big := 150.0 * (1.0 + strain * 0.07)
		var at := Vector2(c.x + shake_.x, r.end.y - big + 4.0 + absf(shake_.y)) # up from the bottom of the picture
		if face: draw_texture_rect(face, Rect2(at - Vector2(big, big), Vector2(big, big) * 2), false)
		# a serious mouth, on a card, held up in front of the other one. It slips
		var slip := clampf(strain / most(), 0.0, 1.0)
		var card := at + Vector2(0, 40 + slip * 26.0 + hurt * 150.0)
		draw_set_transform(card, -0.04 + shake_.x * 0.012 + hurt * 0.5, Vector2.ONE)
		draw_rect(Rect2(-76, -32, 160, 76), Color(0, 0, 0, 0.3))
		draw_rect(Rect2(-80, -38, 160, 76), Color("fff6e2"))
		draw_rect(Rect2(-80, -38, 160, 76), Color("c8a878"), false, 3)
		draw_line(Vector2(-34, 0), Vector2(34, 0), Color("5a2030"), 7, true)
		for q: float in [-1.0, 1.0]:
			draw_line(Vector2(q * 34, 0), Vector2(q * 40, 5), Color("5a2030"), 6, true)
			for i in 3: draw_line(Vector2(q * 84, 8 + i * 11), Vector2(q * 66, 6 + i * 11), Color("8a5638"), 10, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Getting the tone right. You're shown it, and then you find it again: how bright, how big and how it looks. `rounds` is a list of [words, color].
class Tone extends Mini:
	var n := 0
	var want: Array = []
	var k := 0.0
	var show := 1.9 # how long's left of being shown it
	var said := ""
	var pause := 0.0
	var good := false
	var again := false
	var hits := 0
	var push := false

	func party() -> Array: return ["star", Color("ffe08a")]
	func poor() -> float: return 0.4
	func begin() -> void:
		for i in o.rounds.size(): want.append([randf_range(0.55, 0.88), randf_range(0.3, 0.5), randf_range(0.6, 0.92)][i % 3])

	func near() -> float: return Settings.by(0.17, 0.115)

	func auto() -> void:
		show = 0.0
		if pause <= 0.0:
			k = want[n]
			_say()

	func _input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			if show <= 0.0 and pause <= 0.0: k = clampf((area.end.y - 90.0 - e.position.y) / 330.0, 0.0, 1.0)
			return
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_say()

	func _say() -> void:
		if ended or show > 0.0 or pause > 0.0: return
		good = absf(k - want[n]) < near()
		pause = 1.2
		Sound.play("win" if good else "bonk", -4.0)
		if good:
			hits += 1
			said = o.get("yes", "Oh, that's GOOD.")
		else: said = "A bit much. Again?" if k > want[n] and not again else "A bit more than that. Again?" if not again else o.get("no", "Close enough. It's got FEELING.")

	func step(dt: float) -> void:
		if robot: dt *= 8.0
		if ended: return
		if show > 0.0:
			show -= dt
			if show <= 0.0: k = 0.0 if want[n] > 0.5 else 1.0
			return
		if pause > 0.0:
			pause -= dt
			if pause > 0.0: return
			if not good and not again: again = true # you're shown it again, and have another go
			else:
				again = false
				if n == o.rounds.size() - 1:
					end(float(hits) / o.rounds.size(), 0.3 if not robot else 0.0)
					return
				n += 1
			show = 1.7
			return
		var s := Controls.stick()
		k = clampf(k + (s.x if absf(s.x) > absf(s.y) else -s.y) * dt * 0.62, 0.0, 1.0)

	## One lamp, and how it feels about things: from hardly on and a bit sorry, to all the way up and rather cross.
	func _lamp(at: Vector2, c: Color, on: float) -> void:
		draw_circle(at, 58, Color("14101c"))
		if on >= 0.0:
			for i in 4: draw_circle(at, 48.0 + on * (18.0 + i * 15.0), Color(c, 0.05 + on * 0.07))
			draw_circle(at, 48, c.darkened(0.55 * (1.0 - on)))
			draw_circle(at + Vector2(-14, -16), 13, Color(1, 1, 1, 0.12 + on * 0.25))
			for q: float in [-1.0, 1.0]:
				draw_circle(at + Vector2(q * 16, -4), 6.5, Color("241828"))
				draw_line(at + Vector2(q * 27, -17 - on * 5.0), at + Vector2(q * 9, -23 + on * 11.0), Color("241828"), 4.5)
			var mouth := PackedVector2Array()
			for i in 9: mouth.append(at + Vector2((i - 4) * 5.0, 20 + (1.0 - pow((i - 4) / 4.0, 2.0)) * lerpf(9.0, -9.0, on)))
			draw_polyline(mouth, Color("241828"), 4.5, true)
		else: draw_circle(at, 48, c.darkened(0.78))
		draw_arc(at, 53, PI * 1.05, PI * 1.95, 24, Color("3a3444"), 11, true)

	func _draw() -> void:
		var mine := show <= 0.0 and not ended
		frame(o.get("head", "The right tone"), "Watch how it's done." if show > 0.0 else "Brighter or softer: %s.  Then %s" % [Controls.key("move"), Controls.key("use")])
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("1c2450"), Color("6a4a7a"))
		for i in 24: draw_circle(r.position + Vector2(fmod(i * 197.0, 860.0) + 8, fmod(i * 71.0, 210.0) + 60), 1.5 + i % 2, Color(1, 1, 1, 0.45))
		draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("2a2838"))
		for i in 8: draw_rect(Rect2(r.position + Vector2(20 + i * 112, 410), Vector2(62, 8)), Color("e8dcb0", 0.7))
		var c := r.position + Vector2(300, 0)
		draw_rect(Rect2(c + Vector2(-9, 380), Vector2(18, 26)), Color("14101c"))
		draw_rect(Rect2(c + Vector2(-74, 50), Vector2(148, 340)), Color("2c2834"))
		draw_rect(Rect2(c + Vector2(-74, 50), Vector2(148, 340)), Color("c8a03a"), false, 5)
		for i in 3:
			var on := -1.0
			if i == n % 3 and not (show > 0.0 and show < 0.35): on = want[n] if show > 0.0 else k
			_lamp(c + Vector2(0, 108 + i * 112), Color(o.rounds[i][1] if i < o.rounds.size() else "808080"), on)
		var words: String = o.rounds[n][0]
		para(Kit.ui, r.position + Vector2(470, 110), words, HORIZONTAL_ALIGNMENT_LEFT, 360, 28, 3, UI.TEXT)
		middle(r.position + Vector2(620, 236), "Like this" if show > 0.0 else "Now you" if pause <= 0.0 and not ended else said, 34, UI.AMBER if show > 0.0 else UI.TEAL if pause <= 0.0 or good else UI.PINK, Kit.title)
		var b := r.position + Vector2(480, 290) # how far up it's turned
		draw_line(b, b + Vector2(290, 0), Color(1, 1, 1, 0.2), 8)
		if mine:
			draw_line(b, b + Vector2(290 * k, 0), Color(o.rounds[n][1]), 8)
			if pause > 0.0: draw_arc(b + Vector2(290 * want[n], 0), 19, 0, TAU, 24, UI.TEXT, 3)
			draw_circle(b + Vector2(290 * k, 0), 13, UI.TEXT)
		text(b + Vector2(-2, 42), "softer", 20, UI.DIM)
		text(b + Vector2(228, 42), "brighter", 20, UI.DIM)
		for i in o.rounds.size(): draw_circle(r.position + Vector2(620 + (i - (o.rounds.size() - 1) / 2.0) * 34, 386), 10, UI.TEAL if i < n or i == n and pause > 0.0 and good else Color(1, 1, 1, 0.18))


## Knowing when. They lean in one at a time, and once everybody has, that's the moment. There's no needle: you watch the room. `rounds` is a list of words, `who` is "balloon" or "guest".
class Hush extends Mini:
	const N := 7
	var n := 0
	var lean: Array = [] # how far in each of them is
	var due: Array = [] # and when they'll do it
	var clock := 0.0
	var said := ""
	var pause := 0.0
	var good := false
	var again := false
	var hits := 0
	var laugh := 0.0

	func party() -> Array: return ["paper", Color("ffb0c8")]
	func poor() -> float: return 0.4
	func begin() -> void:
		for i in N:
			lean.append(0.0)
			due.append(0.0)
		_deal()

	func line() -> String: return str(o.rounds[n])
	func _told() -> float: return line().length() * 0.045 + 0.5

	func _deal() -> void:
		var order := range(N)
		order.shuffle()
		var at := _told() * 0.6
		for i: int in order:
			at += randf_range(0.18, 0.62)
			due[i] = at
		due[order[-1]] += randf_range(0.2, 0.7) # there's always one
		clock = 0.0

	func last() -> float: return due.max()
	func wide() -> float: return Settings.by(1.7, 1.15)
	func ready_() -> bool: return clock > last() + 0.12 and clock < last() + 0.12 + wide()

	func auto() -> void:
		if pause > 0.0: return
		clock = last() + 0.3
		_go()

	func _input(e: InputEvent) -> void:
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_go()

	func _go() -> void:
		if ended or pause > 0.0 or clock < 0.4: return
		good = ready_()
		pause = 1.4
		if good:
			hits += 1
			laugh = 1.4
			said = o.get("yes", "Perfect.")
			Sound.play("cheer" if n == o.rounds.size() - 1 else "win", -6.0)
		else:
			said = o.get("no", "Too soon.")
			Sound.play("bonk", -4.0)

	func step(dt: float) -> void:
		if robot: dt *= 8.0
		laugh = maxf(0.0, laugh - dt)
		for i in N: lean[i] = move_toward(lean[i], 1.0 if clock > due[i] and (pause <= 0.0 or good) else 0.0, dt * 5.0)
		if ended: return
		if pause > 0.0:
			pause -= dt
			if pause > 0.0: return
			if not good and not again: again = true
			else:
				again = false
				if n == o.rounds.size() - 1:
					end(float(hits) / o.rounds.size(), 0.2 if not robot else 0.0)
					return
				n += 1
			_deal()
			return
		clock += dt
		if clock > last() + 0.12 + wide() + 0.35: # it went by. They settle back, and it comes round again
			_deal()
			clock = _told() * 0.6

	func _draw() -> void:
		frame(o.get("head", "Wait for it"), "%s, once every one of them's leaning in." % Controls.key("use"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("2a1c44"), Color("8a4a5a"))
		var c := Vector2(r.get_center().x, r.position.y)
		for i in 5: draw_circle(c + Vector2(0, 218), 212.0 - i * 36.0, Color(1.0, 0.85, 0.6, 0.035))
		for x in 12: # curtains, or something like them
			draw_rect(Rect2(r.position + Vector2(x * 73, 0), Vector2(73, 26 + 9 * absf(sin(x * 1.1)))), Color("a83a4a").darkened(0.2 * (x % 2)))
		var words := line()
		var seen := words if pause > 0.0 or clock > _told() * 0.6 else words.left(int(clock / 0.045))
		draw_rect(Rect2(r.position + Vector2(90, 52), Vector2(696, 92)), Color(0.06, 0.03, 0.1, 0.78))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 143), c + Vector2(16, 143), c + Vector2(0, 163)]), Color(0.06, 0.03, 0.1, 0.78))
		para(Kit.ui, r.position + Vector2(110, 90), seen, HORIZONTAL_ALIGNMENT_CENTER, 656, 27, 2, UI.TEXT)
		draw_rect(Rect2(r.position + Vector2(0, 384), Vector2(876, 52)), Color("4a2a34"))
		draw_rect(Rect2(r.position + Vector2(0, 384), Vector2(876, 6)), Color("8a5a50"))
		for i in N:
			var k: float = smoothstep(0.0, 1.0, lean[i])
			var hop := absf(sin(t * 13.0 + i)) * 16.0 * minf(1.0, laugh)
			var from := c + Vector2((i - 3) * 116.0, 318.0 + 12.0 * (i % 2))
			var at := from + Vector2((3 - i) * 15.0 * k, -34.0 * k - hop + sin(t * 1.7 + i) * 3.0)
			var col := Color.from_hsv(fposmod(0.02 + i * 0.143, 1.0), 0.5, 0.86)
			_one(at, from, col, k, i)
		for i in o.rounds.size(): draw_circle(area.position + Vector2(850 - (o.rounds.size() - 1 - i) * 30, 34), 9, UI.TEAL if i < n or i == n and pause > 0.0 and good else Color(1, 1, 1, 0.18))
		if pause > 0.0: middle(c + Vector2(0, 212), said, 40, UI.TEAL if good else Color("ff9a8a"), Kit.title)

	func _one(at: Vector2, from: Vector2, col: Color, k: float, i: int) -> void:
		var r := 38.0 + k * 7.0
		if o.get("who", "guest") == "balloon":
			draw_polyline(PackedVector2Array([at + Vector2(0, r), at + Vector2(6, r + 22), from + Vector2(-3, 78)]), Color("f0e8e0", 0.8), 2.5, true)
			draw_set_transform(at, (3 - i) * 0.05 * k, Vector2(1.0, 1.16))
			draw_circle(Vector2.ZERO, r + 3, col.darkened(0.35))
			draw_circle(Vector2.ZERO, r, col)
			draw_circle(Vector2(-r * 0.36, -r * 0.42), r * 0.22, Color(1, 1, 1, 0.55))
			draw_colored_polygon(PackedVector2Array([Vector2(0, r - 3), Vector2(-7, r + 8), Vector2(7, r + 8)]), col.darkened(0.2))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else: # somebody on a chair, with a cup
			draw_rect(Rect2(from + Vector2(-40, 26), Vector2(80, 60)), Color("6a4234"))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-34, r + 34), at + Vector2(-26, r + 2), at + Vector2(26, r + 2), at + Vector2(34, r + 34), from + Vector2(38, 82), from + Vector2(-38, 82)]), col.darkened(0.12))
			var skin := Color(["ecc0a4", "b87850", "8a5638", "f4d0b8", "d8a078", "704a34", "e4b490"][i])
			var hair := Color(["c0bab4", "2a1c1c", "20161a", "c87838", "5a3a28", "38302e", "e8dcc8"][i])
			draw_circle(at + Vector2(0, -7), r + 2, hair)
			if i % 3 == 0: draw_circle(at + Vector2(0, -r - 8), 14, hair)
			draw_circle(at + Vector2(0, 3), r - 4, skin)
			draw_arc(at + Vector2(0, -3), r - 7, PI * 1.12, PI * 1.88, 20, hair, 13, true)
		var look := (Vector2(area.get_center().x, area.position.y + 150) - at).normalized() * 4.0
		for q: float in [-1.0, 1.0]:
			var eye := at + Vector2(q * 14, -2)
			if laugh > 0.0: draw_arc(eye + Vector2(0, 4), 7, PI * 1.1, PI * 1.9, 8, Color("241828"), 3.5, true)
			else:
				draw_circle(eye, 5.0 + k * 4.0, Color.WHITE)
				draw_circle(eye + look * k, 3.0 + k * 1.2, Color("241828"))
		if laugh > 0.0: draw_colored_polygon(PackedVector2Array([at + Vector2(-13, 13), at + Vector2(13, 13), at + Vector2(8, 24), at + Vector2(-8, 24)]), Color("6a1c30"))
		elif k > 0.5: draw_circle(at + Vector2(0, 18), 5.0, Color("5a2030"))
		else: draw_line(at + Vector2(-7, 17), at + Vector2(7, 17), Color("5a2030"), 3)


## Long ones and short ones. A horn says it, and you say it back, for as long as it did. `who` is who's got each go, and `rounds` how many there are in it.
class Horn extends Mini:
	const LONG := 0.62
	const GHOST := Color("626a7c")
	const SHORT := 0.2
	const GAP := 0.24
	const PITCH := [0.55, 0.72, 0.92, 0.64]
	var n := 0
	var tune: Array = [] # 1 for a long one, 0 for a short one
	var mine: Array = []
	var at := -0.8 # how far through hearing it, in seconds
	var playing := -1 # which one's sounding
	var held := -1.0 # how long you've been holding on
	var wrong := 0.0
	var slips := 0
	var puffs: Array = [] # [where, how big, how much of it's left, whose]
	var bye := 0.0

	func party() -> Array: return ["suds", Color("ffffff")]
	func begin() -> void: _deal()
	func best_yet() -> float: return 1.0 / (1.0 + slips * 0.5)

	func _deal() -> void:
		tune = []
		for i in int(o.rounds[n]): tune.append(randi() % 2)
		if not 1 in tune: tune[randi() % tune.size()] = 1 # a bit of each, always
		elif not 0 in tune: tune[randi() % tune.size()] = 0
		_hear()

	func _hear() -> void:
		mine = []
		at = -0.8
		playing = -1
		held = -1.0

	func _all() -> float:
		var s := 0.0
		for q: int in tune: s += (LONG if q else SHORT) + GAP
		return s

	func listening() -> bool: return at < _all()

	## Where the line's drawn between a short one and a long one.
	func enough() -> float: return Settings.by(0.36, 0.38)

	func auto() -> void:
		if listening(): at = _all()
		elif bye <= 0.0: _blown(0.6 if tune[mine.size()] else 0.1)

	func _input(e: InputEvent) -> void:
		var mouse: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
		if not mouse and not e.is_action("g_use"): return
		get_viewport().set_input_as_handled()
		if ended or listening() or bye > 0.0: return
		if e.is_pressed() and not e.is_echo() and held < 0.0:
			held = 0.0
			Sound.play("honk", -9.0, PITCH[n % 4] * 1.5)
		elif not e.is_pressed() and held >= 0.0: _blown(held)

	func _blown(secs: float) -> void:
		held = -1.0
		var long_ := 1 if secs > enough() else 0
		if tune[mine.size()] != long_:
			slips += 1
			wrong = 1.3
			Sound.play("bonk", -8.0)
			_hear()
			at = -1.5
			return
		mine.append(long_)
		if mine.size() < tune.size(): return
		Sound.play("good", -6.0)
		bye = 0.9 if not robot else 0.01

	func step(dt: float) -> void:
		wrong = maxf(0.0, wrong - dt)
		for q: Array in puffs:
			q[0].y -= dt * 26.0
			q[1] += dt * 16.0
			q[2] -= dt * 0.7
		puffs = puffs.filter(func(q: Array) -> bool: return q[2] > 0.0)
		if ended: return
		if bye > 0.0:
			bye -= dt
			if bye > 0.0: return
			if n == o.rounds.size() - 1:
				Sound.play("win", -6.0)
				end(1.0 / (1.0 + slips * 0.5), 0.9 if not robot else 0.0)
				return
			n += 1
			_deal()
			return
		if held >= 0.0:
			held += dt
			_puff(1)
			return
		if not listening(): return
		at += dt * Settings.by(0.8, 1.0)
		var was := playing
		playing = -1
		var s := 0.0
		for i in tune.size():
			var l := LONG if tune[i] else SHORT
			if at >= s and at < s + l: playing = i
			s += l + GAP
		if playing >= 0:
			if playing != was: Sound.play("honk", -6.0 if tune[playing] else -9.0, PITCH[n % 4] * (1.0 if tune[playing] else 1.5))
			_puff(0)

	func _puff(whose: int) -> void:
		if puffs.size() < 50 and randf() < 0.5: puffs.append([Vector2(randf_range(-14, 14), randf_range(-10, 10)), randf_range(9, 16), 1.0, whose])

	func _horn(c: Vector2, col: Color, on: bool, k: float) -> void:
		draw_rect(Rect2(c + Vector2(-12, 30) * k, Vector2(24, 120) * k), Color("2c3448"))
		draw_rect(Rect2(c + Vector2(-34, 20) * k, Vector2(68, 14) * k), Color("3c465e"))
		var j := Vector2(sin(t * 61.0), cos(t * 57.0)) * (3.0 if on else 0.0)
		draw_colored_polygon(PackedVector2Array([c + j + Vector2(-52, -12) * k, c + j + Vector2(8, -18) * k, c + j + Vector2(52, -52) * k, c + j + Vector2(52, 34) * k, c + j + Vector2(8, 14) * k, c + j + Vector2(-52, 10) * k]), col)
		draw_colored_polygon(PackedVector2Array([c + j + Vector2(-52, -12) * k, c + j + Vector2(8, -18) * k, c + j + Vector2(52, -52) * k, c + j + Vector2(52, -38) * k, c + j + Vector2(8, -9) * k, c + j + Vector2(-52, -5) * k]), col.lightened(0.35))
		draw_set_transform(c + j + Vector2(52, -9) * k, 0.0, Vector2(0.34, 1.0))
		draw_circle(Vector2.ZERO, 44 * k, col.darkened(0.3))
		draw_circle(Vector2.ZERO, 36 * k, Color("1c1420") if not on else Color("ffe0a0"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	## A row of what's been said: a long mark for a long one, and a round one for a short one.
	func _marks(at_: Vector2, l: Array, many: int, lit: int, col: Color) -> void:
		var w := 0.0
		for i in many: w += (62.0 if tune[i] else 24.0) + 14.0
		var x := at_.x - w / 2 + 7.0
		for i in many:
			var wide := 62.0 if tune[i] else 24.0
			var on := i < l.size()
			if on or lit < 0: # till it's been said, all you're told is that there's one to come
				var q := (62.0 if l[i] else 24.0) if on else 24.0
				if not on and slips < 3: draw_circle(Vector2(x + wide / 2, at_.y), 5, Color(1, 1, 1, 0.3))
				elif not on: # it's written down for anybody who's had a few goes
					draw_line(Vector2(x + 12, at_.y), Vector2(x + wide - 11, at_.y), GHOST, 24)
					for e: float in [12.0, wide - 12.0]: draw_circle(Vector2(x + e, at_.y), 12, GHOST)
				else:
					draw_line(Vector2(x + 12, at_.y), Vector2(x + q - 11, at_.y), col, 24)
					for e: float in [12.0, q - 12.0]: draw_circle(Vector2(x + e, at_.y), 12, col)
			elif lit >= 0: draw_circle(Vector2(x + wide / 2, at_.y), 5, Color(1, 1, 1, 0.3))
			x += wide + 14.0

	func _draw() -> void:
		var hear := listening()
		frame(o.get("head", "Say it back"), "A tap for a short one, hold for a long one: %s" % Controls.key("use"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("3c5068"), Color("a8b8c4"))
		for i in 5: draw_circle(r.position + Vector2(438, 212), 206.0 - i * 36.0, Color(1.0, 0.95, 0.8, 0.03))
		Small3.sky(self, Rect2(r.position + Vector2(0, 318), Vector2(876, 118)), Color("5a7888"), Color("28404e"))
		for i in 18: draw_line(r.position + Vector2(fposmod(i * 113.0 + t * 9.0, 830.0) + 8, 334 + (i * 29) % 92), r.position + Vector2(fposmod(i * 113.0 + t * 9.0, 830.0) + 34, 334 + (i * 29) % 92), Color(1, 1, 1, 0.2), 2.5)
		draw_rect(Rect2(r.position + Vector2(0, 366), Vector2(330, 14)), Color("5a4438"))
		for i in 6: draw_rect(Rect2(r.position + Vector2(20 + i * 58, 380), Vector2(12, 40)), Color("42302a"))
		draw_rect(Rect2(r.position + Vector2(600, 366), Vector2(276, 14)), Color("5a4438"))
		for i in 5: draw_rect(Rect2(r.position + Vector2(620 + i * 54, 380), Vector2(12, 40)), Color("42302a"))
		var them := r.position + Vector2(180, 230)
		var me := r.position + Vector2(690, 232)
		_horn(them, Color(["b0503a", "d8a03a", "7a8ab0", "e8dcc8"][n % 4]), playing >= 0 or bye > 0.0 and int(t * 8.0) % 2 == 0, [1.2, 1.0, 0.72, 0.95][n % 4])
		_horn(me, UI.TEAL.darkened(0.15), held >= 0.0, 0.9)
		for i in 7: # and it's all a bit soft at the edges
			var x := fposmod(i * 171.0 + t * (7.0 + i), 1010.0) - 60.0
			for k in 3: if r.grow(-34).has_point(r.position + Vector2(x + k * 34, 300 + (i * 31) % 90)): draw_circle(r.position + Vector2(x + k * 34, 300 + (i * 31) % 90), 34, Color(0.92, 0.95, 0.98, 0.09))
		for q: Array in puffs: draw_circle((them + Vector2(76, -8) if q[3] == 0 else me + Vector2(66, -8)) + q[0], q[1], Color(1, 1, 1, 0.45 * q[2]))
		var name_: String = o.get("who", ["A horn"])[n % o.get("who", ["A horn"]).size()]
		middle(them + Vector2(0, -92), name_, 24, UI.TEXT if hear else Color("d0dae4"), Kit.bold)
		middle(me + Vector2(0, -92), "You", 24, UI.TEXT if not hear else Color("d0dae4"), Kit.bold)
		draw_rect(Rect2(r.position + Vector2(138, 24), Vector2(600, 84)), Color(0.06, 0.05, 0.12, 0.62))
		var c := r.position + Vector2(438, 78)
		var heard := tune.slice(0, 0 if at < 0.0 else tune.size())
		if hear and at >= 0.0:
			var s := 0.0
			var k := 0
			for q: int in tune:
				if at >= s: k += 1
				s += (LONG if q else SHORT) + GAP
			heard = tune.slice(0, k)
		_marks(c, heard if hear else mine, tune.size(), 0 if hear else -1, UI.AMBER if hear else UI.TEAL)
		middle(r.position + Vector2(438, 50), "Not quite. Listen again." if wrong > 0.0 else "Listen" if hear else "Now you" if bye <= 0.0 else "That's it.", 24, UI.PINK if wrong > 0.0 else UI.AMBER if hear else UI.TEAL, Kit.bold)
		if held >= 0.0: # how long that's been
			bar(me + Vector2(-60, 66), 120, held / LONG, UI.TEAL if held > enough() else UI.AMBER)
			middle(me + Vector2(0, 104), "long" if held > enough() else "short", 21, UI.TEXT)
		for i in o.rounds.size(): draw_circle(area.position + Vector2(850 - (o.rounds.size() - 1 - i) * 30, 34), 9, UI.TEAL if i < n or ended else Color(1, 1, 1, 0.18))
