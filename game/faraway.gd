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


func teach() -> Array: return ["Point the light with {move}. If you find something, hold it there a moment."]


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
	RealSets6.dark(self, r)
	# the light, and what's in it
	for q: Array in OUT: # there's a glint, now and then, off whoever's still out there
		var p := Vector2(q[0] * WIDE - eye + mid, r.position.y + q[1] * 436.0)
		if seen.has(q[2]) or not r.grow(-8).has_point(p): continue
		for k: float in [-6.0, 6.0]: draw_circle(p + Vector2(k, -20), 2.6, Color(1.0, 0.95, 0.7, 0.9 if fmod(t + q[0] * 3.0, 2.6) < 2.2 else 0.0))
	for i in 8: draw_circle(_where, 118.0 - i * 13, Color(1.0, 0.9, 0.62, 0.016))
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022"))
	if said != "":
		draw_rect(Rect2(r.position.x, r.position.y + 12, 876, 42), Color(0.05, 0.04, 0.12, 0.8))
		middle(Vector2(mid, r.position.y + 41), said, 24, UI.TEXT)
	for i in OUT.size(): draw_circle(area.position + Vector2(760 + i * 22, 36), 7, UI.AMBER if i < seen.size() else Color("3a3050"))
	var mind := "" if over_there > 0.0 else "See what's out there. Point the light: %s" % Controls.key("move") if seen.size() < OUT.size() else "Is that something? Right over on the end. Past where the map stops."
	middle(Vector2(mid, area.end.y - 16), mind, 22, UI.TEXT if seen.size() == OUT.size() else UI.TEXT.lerp(UI.DIM, clampf(t - 5.0, 0.0, 1.0)))
