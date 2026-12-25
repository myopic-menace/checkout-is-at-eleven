class_name Pies
extends Mini
## The whole diner's leaning one way, and then the other, and there are pies on the counter. Get in front of whichever's going, and stop it.

const LONG := 24.0 # seconds till it settles down
const WIDE := 330.0 # half the counter
var pies: Array = [] # [where it is from -1 to 1, how fast, how long since it went over (0 and it hasn't), what sort]
var me := 0.0
var lean := 0.0
var mae := 0.1
var gone := 0
var walk := 0.0
var going := 0.0
var said := ""
var shown := 0.0
var _drag := false


func begin() -> void:
	for i in 5: pies.append([-0.64 + i * 0.32, 0.0, 0.0, i])


func auto() -> void: going = LONG
func best_yet() -> float: return 1.0 - gone * 0.15


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: _drag = e.pressed


func step(dt: float) -> void:
	shown = maxf(0.0, shown - dt)
	for q: Array in pies: if q[2] > 0.0: q[2] += dt
	if ended: return
	going += dt
	var k := clampf(going / LONG, 0.0, 1.0)
	lean = sin(going * (0.75 + k * 0.45)) * (0.35 + k * 0.65) * Settings.by_more(0.75, 1.0) * clampf((LONG - going) * 0.8, 0.0, 1.0)
	var push := Controls.stick().x
	if _drag: push = clampf((get_local_mouse_position().x - area.get_center().x - me * WIDE) / 40.0, -1.0, 1.0)
	me = clampf(me + push * dt * 2.0, -1.02, 1.02)
	walk += absf(push) * dt * 10.0
	mae = clampf(mae + lean * dt * 0.35, -0.8, 0.8)
	for q: Array in pies:
		if q[2] > 0.0: continue
		q[1] = clampf(q[1] + lean * dt * 0.75, -0.7, 0.7) * (1.0 - dt * 0.9)
		q[0] += q[1] * dt
	_crowd()
	for q: Array in pies:
		if q[2] > 0.0: continue
		if absf(q[0]) > 1.05:
			q[2] = 0.01
			gone += 1
			said = ["That was the cherry.", "Leave it, hon. It's happier there.", "Two-second rule.", "The dog's had it.", "There's a floor pie, now."][q[3]]
			shown = 2.2
			Sound.play("splash", -8.0, 0.8)
	if going >= LONG:
		Sound.play("win" if gone < 3 else "good", -6.0)
		end(1.0 - gone * 0.15, 1.1 if not robot else 0.0)


## Whoever's in front of one is in front of all the ones behind it. The ones that have got past you are past you.
func _crowd() -> void:
	var side := -1.0 if lean > 0.0 else 1.0 # where they're coming from
	var those := pies.filter(func(q: Array) -> bool: return q[2] == 0.0 and (q[0] - me) * side >= 0.0)
	those.sort_custom(func(a: Array, b: Array) -> bool: return a[0] * side < b[0] * side)
	var edge := me
	var gap := 0.15
	for q: Array in those:
		if absf(q[0] - edge) < gap:
			if q[1] * side < -0.12: Sound.play("clunk", -18.0, 1.5)
			q[0] = edge + side * gap
			q[1] = side * maxf(0.0, side * q[1])
		edge = q[0]
		gap = 0.2


func _draw() -> void:
	frame(o.get("head", "It's turning over"), "")
	var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	draw_rect(r, Color("2f6a68"))
	for i in 11: draw_rect(Rect2(r.position + Vector2(i * 80, 0), Vector2(40, 180)), Color("2a5f60"))
	var mid := Vector2(r.get_center().x, r.position.y + 262)
	draw_rect(Rect2(r.position + Vector2(0, 230), Vector2(876, 206)), Color("7a2424")) # and what the counter leaves, when it leans
	var tilt := lean * 0.13
	for i in 3: # the lamps know which way is down
		var top := Vector2(mid.x - 280 + i * 280, r.position.y)
		var end_ := top + Vector2(sin(-lean * 0.5), cos(lean * 0.5)) * 84.0
		draw_line(top, end_, Color("1c1a2a"), 4)
		draw_circle(end_ + Vector2(0, 16), 34, Color(1.0, 0.86, 0.55, 0.16))
		draw_colored_polygon(PackedVector2Array([end_ + Vector2(-9, 0), end_ + Vector2(9, 0), end_ + Vector2(25, 22), end_ + Vector2(-25, 22)]), Color("c83a2a"))
		draw_circle(end_ + Vector2(0, 23), 9, Color("ffe8b0"))
	draw_set_transform(mid, tilt, Vector2.ONE)
	draw_rect(Rect2(-428, 0, 856, 176), Color("a83a32")) # the counter
	for i in 14: draw_rect(Rect2(-428 + i * 62, 22, 4, 150), Color("8a2a28"))
	draw_rect(Rect2(-WIDE - 26, -10, WIDE * 2 + 52, 18), Color("f4ead8"))
	draw_rect(Rect2(-WIDE - 26, 6, WIDE * 2 + 52, 5), Color("c8b8a0"))
	# Mae, asleep on her arms
	var m := Vector2(mae * WIDE, -10)
	draw_circle(m + Vector2(0, -34), 34, Color("d8584e"))
	draw_circle(m + Vector2(0, -64), 24, Color("8a5a40"))
	draw_circle(m + Vector2(0, -74), 24, Color("d8584e"))
	draw_rect(Rect2(m + Vector2(-24, -70), Vector2(48, 8)), Color("d8584e"))
	for q: float in [-1.0, 1.0]: draw_arc(m + Vector2(q * 9, -56), 5, 0.3, PI - 0.3, 8, Color("221816"), 3)
	draw_line(m + Vector2(-44, -10), m + Vector2(44, -10), Color("8a5a40"), 17, true)
	for i in 3: draw_string(Kit.bold, m + Vector2(26 + i * 15, -92 - i * 15 - sin(t * 2.0 + i) * 4.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 18 + i * 6, Color(1, 1, 1, 0.8))
	for q: Array in pies: if q[2] == 0.0: _pie(Vector2(q[0] * WIDE, -10), q[3])
	# you, in front of it
	var y := Vector2(me * WIDE, 0)
	var bob := absf(sin(walk)) * 5.0
	draw_rect(Rect2(y + Vector2(-25, 40 - bob), Vector2(50, 140)), Small3.own("top"))
	draw_rect(Rect2(y + Vector2(-19, 66 - bob), Vector2(38, 114)), Color("f4ead8"))
	draw_circle(y + Vector2(0, 14 - bob), 27, Small3.own("hair"))
	for q: float in [-1.0, 1.0]:
		draw_line(y + Vector2(q * 22, 56 - bob), y + Vector2(q * 42, 20), Small3.own("top"), 17, true)
		draw_line(y + Vector2(q * 42, 20), y + Vector2(q * 40, -16), Small3.own("skin"), 14, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for q: Array in pies: # and over they go
		if q[2] <= 0.0 or q[2] > 0.9: continue
		var at := mid + Vector2(signf(q[0]) * (WIDE + 24 + q[2] * 60.0), -10 + q[2] * q[2] * 300.0)
		if at.y < r.end.y - 16: _pie(at, q[3])
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022")) # the counter goes on down, but not over the words
	middle(Vector2(area.get_center().x, area.end.y - 18), "Get in front of the pies: %s" % Controls.key("move"), 21, UI.TEXT.lerp(UI.DIM, clampf(t - 5.0, 0.0, 1.0)))
	bar(area.position + Vector2(480, 26), 280, clampf(going / LONG, 0.0, 1.0), UI.TEAL)
	text(area.position + Vector2(780, 42), "%d of 5" % (5 - gone), 20, UI.DIM)
	if shown > 0.0:
		var wide := Kit.bold.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 36
		draw_rect(Rect2(r.get_center().x - wide / 2, r.end.y - 54, wide, 40), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.end.y - 26), said, 26, UI.AMBER, Kit.bold)


func _pie(at: Vector2, n: int) -> void:
	draw_colored_polygon(PackedVector2Array([at + Vector2(-34, -20), at + Vector2(34, -20), at + Vector2(25, 0), at + Vector2(-25, 0)]), Color("c8d0d8"))
	draw_colored_polygon(PackedVector2Array([at + Vector2(-38, -20), at + Vector2(-26, -32), at + Vector2(0, -38), at + Vector2(26, -32), at + Vector2(38, -20)]), Color("d89a50"))
	var c: Color = [Color("c8303a"), Color("6a4ab0"), Color("e8c84a"), Color("7aa84a"), Color("e87a3a")][n]
	for i in 3: draw_line(at + Vector2(-13 + i * 13, -26), at + Vector2(-9 + i * 9, -33), c, 5, true)
