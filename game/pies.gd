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


func teach() -> Array: return ["The counter tips, and the pies go with it. Get to whichever end they're sliding to: {move}."]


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
	var mid := Vector2(r.get_center().x, r.position.y + 262)
	RealSets6.leaning(self, r)
	draw_set_transform(mid, lean * 0.13, Vector2.ONE)
	for i in 3: draw_string(Kit.bold, Vector2(mae * WIDE + 26 + i * 15, -102 - i * 15 - sin(t * 2.0 + i) * 4.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 18 + i * 6, Color(1, 1, 1, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022")) # the counter goes on down, but not over the words
	middle(Vector2(area.get_center().x, area.end.y - 18), "Get in front of the pies: %s" % Controls.key("move"), 21, UI.TEXT.lerp(UI.DIM, clampf(t - 5.0, 0.0, 1.0)))
	bar(area.position + Vector2(480, 26), 280, clampf(going / LONG, 0.0, 1.0), UI.TEAL)
	text(area.position + Vector2(780, 42), "%d of 5" % (5 - gone), 20, UI.DIM)
	if shown > 0.0:
		var wide := Kit.bold.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 36
		draw_rect(Rect2(r.get_center().x - wide / 2, r.end.y - 54, wide, 40), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.end.y - 26), said, 26, UI.AMBER, Kit.bold)
