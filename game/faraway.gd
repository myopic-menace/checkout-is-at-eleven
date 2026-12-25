class_name Faraway
extends Mini
## There's a moon on the fence, and you can point it. There's a great deal of dark out there, and there are people in it.

## Where along it, how far up, how big, what it is, and what there is to be said about it.
const OUT := [[-0.62, 0.74, "rabbit", "A jackrabbit. It was in the middle of something."], [-0.25, 0.60, "kansas", "A man in Kansas. He'd like to know if it does weddings."], [0.12, 0.78, "cow", "A cow, asleep standing up. No. Not now, she isn't."],
	[0.46, 0.63, "lake", "A lake. That's not on the map. It wasn't there last week, either."], [0.80, 0.72, "sign", "WELCOME TO NEBRASKA. And on the back, THAT WAS NEBRASKA."]]
const WIDE := 1400.0 # how far there is to look, either side
var at := Vector2(-0.95, 0.5)
var seen := {}
var on := "" # what it's on now
var dwell := 0.0
var said := "It's a big dark. Have a look around it."
var over_there := 0.0 # how long since somebody waved
var _where := Vector2.ZERO


func auto() -> void: end(1.0)


func step(dt: float) -> void:
	var push := Controls.stick()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): push = ((get_local_mouse_position() - _where) / 90.0).limit_length(1.0)
	if over_there > 0.0:
		over_there += dt
		at = at.lerp(Vector2(1.0, 0.44), clampf(dt * 2.5, 0.0, 1.0))
		if over_there > 4.6 and not ended: end(1.0)
		return
	if ended: return
	at += push * dt * Vector2(0.62, 0.75)
	at = Vector2(clampf(at.x, -1.0, 1.0), clampf(at.y, 0.25, 0.86))
	var now := ""
	for q: Array in OUT:
		if absf(at.x - q[0]) * WIDE < 105.0 and absf(at.y - q[1]) * 436.0 < 85.0: now = q[2]
	if now == "" and seen.size() == OUT.size() and at.x > 0.88 and at.y < 0.62: now = "them"
	if now != on:
		on = now
		dwell = 0.0
	if on == "" or seen.has(on): return
	dwell += dt
	if dwell < 0.35: return
	if on == "them":
		over_there = 0.01
		said = ""
		Sound.play("whale", -8.0, 0.7)
		return
	seen[on] = t
	Sound.play({"cow": "clunk", "rabbit": "tick", "lake": "splash"}.get(on, "pick"), -8.0)
	for q: Array in OUT: if q[2] == on: said = q[3]


func _hills(r: Rect2, off: float, y: float, tall: float, step_: float, c: Color) -> void:
	var l := PackedVector2Array([Vector2(r.position.x, r.end.y)])
	for i in 45:
		var x := r.position.x + i * 20.0
		var k := (x + off) / step_
		var h := clampf(sin(k) * 1.9 + sin(k * 0.47 + 1.3) * 0.9, -0.8, 1.0) # flat on the top, being mesas
		l.append(Vector2(minf(x, r.end.x), y - h * tall))
	l.append(r.end)
	draw_colored_polygon(l, c)


func _draw() -> void:
	frame("Leave a light on", "")
	var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	var eye := at.x * WIDE # the middle of what can be seen
	var mid := r.get_center().x
	_where = Vector2(mid, r.position.y + at.y * 436.0)
	draw_rect(r, Color("070a1c"))
	for i in 60:
		var p := Vector2(fposmod(i * 211.0 - eye * 0.15, 876.0), fmod(i * 73.0, 190.0))
		draw_circle(r.position + p, 1.0 + (i % 3) * 0.5, Color(0.8, 0.85, 1.0, 0.5 + sin(t * 2.0 + i) * 0.25))
	_hills(r, eye * 0.35, r.position.y + 214, 42, 150, Color("0d1230"))
	_hills(r, eye * 0.7, r.position.y + 262, 38, 210, Color("10162f"))
	_hills(r, eye, r.position.y + 318, 26, 260, Color("141a30"))
	# somebody, a long way past where the map stops
	if over_there > 0.0:
		var up := smoothstep(0.4, 1.6, over_there) * (1.0 - smoothstep(3.6, 4.5, over_there))
		var h := Vector2(1.0 * WIDE - eye + mid - 40, r.position.y + 250 - up * 105.0)
		var a := sin(over_there * 5.0) * 0.28 * up
		draw_set_transform(h, a, Vector2.ONE)
		draw_line(Vector2(0, 130), Vector2.ZERO, Color("5a6a8a"), 34, true)
		draw_circle(Vector2(0, -8), 30, Color("6a7a9a"))
		for i in 4: draw_line(Vector2(-20 + i * 13, -24), Vector2(-28 + i * 19, -58 - (i % 3) * 6), Color("6a7a9a"), 12, true)
		draw_line(Vector2(-24, 0), Vector2(-46, -18), Color("6a7a9a"), 12, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_hills(r, eye * 0.7, r.position.y + 262, 38, 210, Color("10162f"))
		_hills(r, eye, r.position.y + 318, 26, 260, Color("141a30"))
	# the light, and what's in it
	for q: Array in OUT: # there's a glint, now and then, off whoever's still out there
		var p := Vector2(q[0] * WIDE - eye + mid, r.position.y + q[1] * 436.0)
		if seen.has(q[2]) or not r.grow(-8).has_point(p): continue
		for k: float in [-6.0, 6.0]: draw_circle(p + Vector2(k, -20), 2.6, Color(1.0, 0.95, 0.7, 0.9 if fmod(t + q[0] * 3.0, 2.6) < 2.2 else 0.0))
	_ground(r, eye, mid)
	for q: Array in OUT:
		var p := Vector2(q[0] * WIDE - eye + mid, r.position.y + q[1] * 436.0)
		if absf(p.x - mid) > 520.0: continue
		var k := clampf(1.4 - p.distance_to(_where) / 105.0, 0.0, 1.0)
		if seen.has(q[2]): k = maxf(k, 0.42)
		if k > 0.02: _thing(q[2], p, k)
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022"))
	if said != "":
		draw_rect(Rect2(r.position.x, r.position.y + 12, 876, 42), Color(0.05, 0.04, 0.12, 0.8))
		middle(Vector2(mid, r.position.y + 41), said, 24, UI.TEXT)
	for i in OUT.size(): draw_circle(area.position + Vector2(760 + i * 22, 36), 7, UI.AMBER if i < seen.size() else Color("3a3050"))
	var mind := "" if over_there > 0.0 else "Point it: %s" % Controls.key("move") if seen.size() < OUT.size() else "Is that something? Right over on the end. Past where the map stops."
	middle(Vector2(mid, area.end.y - 16), mind, 22, UI.TEXT if seen.size() == OUT.size() else UI.TEXT.lerp(UI.DIM, clampf(t - 5.0, 0.0, 1.0)))


## What the light falls on: scrub and stones, and the dust in it.
func _ground(r: Rect2, eye: float, mid: float) -> void:
	for i in 12: draw_circle(_where, 126.0 - i * 9, Color(1.0, 0.9, 0.62, 0.032))
	for i in 150:
		var p := Vector2(-WIDE - 420.0 + i * 24.3 - eye + mid, r.position.y + 300.0 + fmod(i * 61.0, 128.0))
		var k := clampf(1.25 - p.distance_to(_where) / 118.0, 0.0, 1.0)
		if not r.grow(-14).has_point(p) or p.distance_to(_where) > 420.0: continue
		var c := Color("1b2140").lerp(Color("c8a868"), k)
		match i % 5:
			0, 1: for q: float in [-5.0, 0.0, 5.0]: draw_line(p, p + Vector2(q, -11), c, 2, true)
			2: draw_circle(p, 5, c)
			3: # one with its arms up
				draw_line(p, p + Vector2(0, -30), c, 7, true)
				draw_line(p + Vector2(0, -14), p + Vector2(11, -14), c, 5, true)
				draw_line(p + Vector2(11, -14), p + Vector2(11, -25), c, 5, true)
			4: draw_line(p + Vector2(-9, 0), p + Vector2(9, 0), c, 3, true)


func _thing(what: String, p: Vector2, k: float) -> void:
	var c := func(q: String) -> Color: return Color("141a30").lerp(Color(q), k)
	var up := t - float(seen.get(what, t)) # since it was found
	match what:
		"rabbit":
			p.y -= absf(sin(minf(up, 0.5) * TAU)) * 22.0
			draw_circle(p, 15, c.call("a08868")); draw_circle(p + Vector2(15, -14), 10, c.call("a08868"))
			for q: float in [0.0, 7.0]: draw_line(p + Vector2(12 + q, -20), p + Vector2(8 + q, -46), c.call("a08868"), 6, true)
			draw_circle(p + Vector2(18, -16), 2.5, c.call("181018")); draw_circle(p + Vector2(-15, 2), 6, c.call("f4ead8"))
		"kansas":
			draw_rect(Rect2(p + Vector2(-50, -34), Vector2(62, 52)), c.call("8a5a4a"))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-58, -32), p + Vector2(-19, -62), p + Vector2(20, -32)]), c.call("5a3a4a"))
			draw_rect(Rect2(p + Vector2(-40, -20), Vector2(18, 16)), c.call("ffe0a0"))
			draw_rect(Rect2(p + Vector2(28, -12), Vector2(16, 30)), c.call("4a70a0")); draw_circle(p + Vector2(36, -20), 9, c.call("e4b494"))
			draw_line(p + Vector2(42, -8), p + Vector2(54, -26 - absf(sin(t * 6.0)) * 6.0 * float(up > 0.0)), c.call("e4b494"), 5, true)
		"cow":
			draw_rect(Rect2(p + Vector2(-30, -24), Vector2(58, 30)), c.call("f4ead8")); draw_circle(p + Vector2(-12, -12), 10, c.call("4a3a3a")); draw_circle(p + Vector2(14, -4), 7, c.call("4a3a3a"))
			for q: float in [-26.0, -14.0, 12.0, 22.0]: draw_rect(Rect2(p + Vector2(q, 4), Vector2(6, 18)), c.call("d8ccb8"))
			draw_rect(Rect2(p + Vector2(24, -36), Vector2(24, 20)), c.call("f4ead8")); draw_rect(Rect2(p + Vector2(40, -28), Vector2(12, 12)), c.call("e8a0a0"))
			if up <= 0.0 or fmod(t, 3.0) > 2.8: draw_line(p + Vector2(30, -29), p + Vector2(37, -29), c.call("181018"), 2.5)
			else: draw_circle(p + Vector2(34, -29), 4, c.call("181018"))
		"lake":
			draw_set_transform(p, 0.0, Vector2(1.0, 0.26)); draw_circle(Vector2.ZERO, 74, c.call("7ab8e0")); draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for i in 3: draw_line(p + Vector2(-34 + i * 22 + sin(t + i) * 5.0, -5 + i * 5), p + Vector2(-8 + i * 22 + sin(t + i) * 5.0, -5 + i * 5), c.call("fff4d0"), 2.5, true)
		"sign":
			for q: float in [-30.0, 30.0]: draw_rect(Rect2(p + Vector2(q - 3, -20), Vector2(6, 44)), c.call("8a8a98"))
			draw_rect(Rect2(p + Vector2(-48, -46), Vector2(96, 34)), c.call("2a8a5a")); draw_rect(Rect2(p + Vector2(-44, -42), Vector2(88, 26)), c.call("f4ead8"), false, 2.0)
			for i in 2: draw_line(p + Vector2(-32, -34 + i * 10), p + Vector2(32 - i * 14, -34 + i * 10), c.call("f4ead8"), 4)
