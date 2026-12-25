class_name Lull
extends Mini
## Something very big, going in and out, and being got to do it slower. Press at the turn, when it's as far in or as far out as it goes.

var phase := 0.6 # it's all the way in at 0, and all the way out at PI
var pace := 2.1
var n := 0
var all := 7
var said := ""
var good := 0.0
var bad := 0.0
var _had := -9.0 # the turn that's been counted already


func begin() -> void: all = o.get("n", 7)


func auto() -> void:
	if turn_off() < 0.2: _press()


## How far off the turn it is.
func turn_off() -> float: return absf(phase - roundf(phase / PI) * PI)


func step(dt: float) -> void:
	good = maxf(0.0, good - dt)
	bad = maxf(0.0, bad - dt)
	if ended: pace = lerpf(pace, 0.5, dt)
	phase += pace * dt * (1.0 if not robot else 6.0)


func _press() -> void:
	if ended or bad > 0.35: return
	var which := roundf(phase / PI)
	if which == _had: return
	if turn_off() < Settings.by(0.62, 0.46):
		_had = which
		n += 1
		good = 0.8
		pace = lerpf(2.1, 0.95, float(n) / all)
		var l: Array = o.get("said", ["There."])
		said = l[mini(n - 1, l.size() - 1)]
		Sound.play("sleep", -10.0, 1.3 - n * 0.06)
		if n >= all:
			Sound.play("chime", -4.0)
			end(1.0, 2.2 if not robot else 0.0)
	else:
		bad = 0.6
		said = "Not yet. Wait for it to stop, and turn around."
		Sound.play("bonk", -16.0, 0.7)


func _input(e: InputEvent) -> void:
	if not pressed(e): return
	get_viewport().set_input_as_handled()
	_press()


func _draw() -> void:
	frame(o.get("head", "Slower"), "%s when it turns" % Controls.key("use") if not ended else "Shh.")
	var a := Rect2(area.position + Vector2(30, 70), Vector2(820, 410))
	draw_rect(a, Color(o.get("sand", "d8b878")).darkened(0.45 * float(n) / all))
	var out := (1.0 - cos(phase)) / 2.0 # 0 is all the way in
	var y := a.position.y + lerpf(330.0, 170.0, out)
	var pts := PackedVector2Array([a.position, a.position + Vector2(a.size.x, 0)])
	for i in 33: pts.append(Vector2(a.end.x - i * a.size.x / 32.0, y + sin(i * 0.7 + t * 0.8) * 9.0))
	var sea := Color(o.get("sea", "2f8fa8")).darkened(0.4 * float(n) / all)
	for k in 3: # what's left wet
		draw_line(Vector2(a.position.x, a.position.y + 330 + k * 9), Vector2(a.end.x, a.position.y + 330 + k * 9), Color(sea, 0.16 - k * 0.04), 8)
	draw_colored_polygon(pts, sea)
	for i in 32:
		var x := a.end.x - (i + 0.5) * a.size.x / 32.0
		draw_circle(Vector2(x, y + sin((i + 0.5) * 0.7 + t * 0.8) * 9.0), 8.0 + (i % 3) * 2.0, Color("f4fbff"))
	var c := Vector2(a.get_center().x, y - 78)
	var lid := clampf(float(n) / all + 0.12 * sin(t), 0.0, 1.0)
	for x: float in [-1.0, 1.0]: # it can hardly keep them open
		var e := c + Vector2(x * 56, 0)
		if lid < 0.93:
			draw_circle(e, 26, Color.WHITE)
			draw_circle(e + Vector2(0, 6), 13, Color("241828"))
			draw_rect(Rect2(e - Vector2(28, 28), Vector2(56, 54 * lid)), sea)
		draw_arc(e, 26, 0.15 * PI, 0.85 * PI, 14, Color("16303c"), 4)
	var near := clampf(1.0 - turn_off() / 0.9, 0.0, 1.0) # it swells as it comes up to the turn
	draw_arc(c + Vector2(0, 58), 14 + near * 12, 0, TAU, 28, UI.AMBER if near > 0.4 else Color(1, 1, 1, 0.35), 3 + near * 4)
	for i in all: draw_circle(area.position + Vector2(area.size.x - 40 - (all - 1 - i) * 30, 40), 9, UI.AMBER if i < n else Color(1, 1, 1, 0.18))
	if said != "": middle(Vector2(a.get_center().x, a.end.y - 22), said, 24, UI.PINK if bad > 0.0 else UI.TEXT)
