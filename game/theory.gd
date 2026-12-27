class_name Theory
extends Mini
## Why everybody dreams here: three people who all know, and what they've got you doing to prove it. `which` is "water", "pillow" or "chair".
## There's no losing any of them. It only takes a bit longer.

var which := "water"
var level := 0.0 # how full, how far in, or how nearly asleep
var pour := 0.0
var rest := 0.0
var spilled := 0.0
var shove := 0.0
var n := 0
var wait := 0.0
var said := ""
var caught := 0.0
var _down := false
var _bot := false

const LINE := 0.72
const SIGHS := ["It sighs.", "It's come out the other side.", "\"Mmf,\" it says. Or you do.", "It's got a knee in there from somewhere.", "It was in. It was nearly in.", "It's breathing in. Wait for it."]
const NODS := ["\"I shall now fall asleep. For science.\"", "\"I'm awake. I was awake. That was a...\"", "She isn't even trying to stop."]


func teach() -> Array: return {"water": ["Hold {use} to pour, and let go at Bev's line. It'll do the rest."], "pillow": ["Keep pressing {use}. It creeps back out if you stop."], "chair": ["Hold {use} to keep your own eyes open while hers are shut. Let go when hers open, and give them a rest."]}[o.get("which", "water")]


func begin() -> void:
	which = o.get("which", "water")
	if which == "chair": wait = 1.4


func auto() -> void:
	match which:
		"water": _bot = level < LINE - 0.02
		"pillow":
			_bot = not _bot
			if _bot: _shove()
		"chair": _bot = wait <= 0.0


func holding() -> bool: return _bot if robot else Input.is_action_pressed("g_use") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func _input(e: InputEvent) -> void:
	if ended or not pressed(e): return
	get_viewport().set_input_as_handled()
	if which == "pillow": _shove()


func _shove() -> void:
	if ended or shove > 0.55: return
	shove = 1.0
	level += 0.17
	n += 1
	said = SIGHS[(n - 1) % SIGHS.size()]
	Sound.play("rustle", -6.0, 0.8 + level * 0.4)


func step(dt: float) -> void:
	shove = maxf(0.0, shove - dt * 5.0)
	spilled = maxf(0.0, spilled - dt)
	caught = maxf(0.0, caught - dt)
	if ended: return
	var held := holding()
	match which:
		"water": _water(dt, held)
		"pillow":
			level = maxf(0.0, level - dt * Settings.by(0.05, 0.08))
			if level >= 1.0:
				level = 1.0
				said = "FWUMP."
				Sound.play("land")
				end(1.0, 1.6 if not robot else 0.0)
		"chair": _chair(dt, held)
	_down = held


func _water(dt: float, held: bool) -> void:
	if spilled > 0.0:
		level = move_toward(level, 0.0, dt * 0.8) # that one goes in the sink
		pour = 0.0
		return
	pour = move_toward(pour, 1.0 if held else 0.0, dt * 6.0)
	level += pour * dt * 0.34 * (4.0 if robot else 1.0)
	if held and not _down: Sound.play("splash", -16.0, 1.6)
	if level > 1.03:
		spilled = 1.5
		n += 1
		rest = 0.0
		said = ["It's on the counter. It's quite pleased with itself.", "It's on the pie. The pie doesn't mind.", "It wanted to. You could tell."][(n - 1) % 3]
		Sound.play("splash", -4.0)
	elif not held and pour <= 0.0 and level > LINE - 0.07:
		rest += dt * (8.0 if robot else 1.0)
		said = "Now watch it. You're not touching it."
		if rest > 3.2:
			Sound.play("chime", -6.0)
			said = "It's going up and down. By itself."
			end(1.0, 1.8 if not robot else 0.0)
	else:
		rest = 0.0
		if n == 0 or level > 0.2: said = ""


func _chair(dt: float, held: bool) -> void:
	if robot: dt *= 6.0
	wait -= dt
	if wait > 0.0:
		level = move_toward(level, 0.0, dt * 0.8)
		return
	said = NODS[mini(n, 2)]
	if wait > -2.4 - n * 0.3: # hers
		if not held: level += dt * 0.95 * Settings.by(0.6, 1.0)
		if level >= 1.0 and caught <= 0.0:
			caught = 1.8
			Sound.play("sleep", -4.0, 1.3)
	else:
		n += 1
		wait = 1.2
		if n >= 3:
			caught = 2.4
			level = 1.0
			said = "Everybody's gone by the third. Nobody's ever seen the fourth."
			Sound.play("sleep", -2.0, 1.2)
			end(1.0, 2.2 if not robot else 0.0)


# ---------------------------------------------------------------- drawn

func _draw() -> void:
	var k := Controls.key("use")
	frame({"water": "It's the water", "pillow": "It's the pillows", "chair": "It goes around"}[which], {"water": "Hold %s to pour. Let go at the line." % k, "pillow": "Keep pressing %s till it's all in." % k, "chair": "Hold %s whenever her eyes shut." % k}[which])
	var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	match which:
		"water": _draw_water(r)
		"pillow": _draw_pillow(r)
		"chair": _draw_chair(r)
	if said != "": strip(Vector2(r.get_center().x, r.end.y - 22), said, 27, UI.AMBER)


func _draw_water(r: Rect2) -> void:
	RealSets5.glass(self, r)
	var c := r.position + Vector2(438, 330)
	var tall := 205.0
	var y := -5.0 - LINE * tall
	draw_line(c + Vector2(-112, y), c + Vector2(112, y), Color(0.2, 0.05, 0.12, 0.45), 7)
	draw_dashed_line(c + Vector2(-112, y), c + Vector2(112, y), Color("ff70b0"), 4, 9)
	stand_out(c + Vector2(166, y + 8), "Bev's line", 22, Color("ffb0d0"), Kit.bold)
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))


func _draw_pillow(r: Rect2) -> void:
	RealSets5.pillow(self, r)
	var c := r.position + Vector2(344, 218)
	var in_ := clampf(level, 0.0, 1.0)
	for i in 5: # and the air that gets out
		if shove > 0.0: draw_arc(c + Vector2(130 + i * 14 + (1.0 - shove) * 70.0, -120 + i * 58), 12 + i * 2, 0, PI * 1.3, 10, Color(1, 1, 1, shove * 0.7), 4)
	bar(r.position + Vector2(318, 26), 240, in_, UI.TEAL)
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))


func _draw_chair(r: Rect2) -> void:
	var hers := 0.0
	if wait <= 0.0 and not ended: hers = sin(clampf(-wait / (2.4 + n * 0.3), 0.0, 1.0) * PI)
	elif ended: hers = 0.5 + 0.5 * sin(t)
	var mine := clampf(caught, 0.0, 1.0)
	RealSets5.clinic(self, r, hers, mine, holding() and mine <= 0.0 and not ended)
	for i in 4: # her needles, on the wall
		var y := r.position.y + 46 + i * 20
		var pts := PackedVector2Array()
		for x in 40: pts.append(Vector2(r.position.x + 330 + x * 5.6, y + sin(x * 0.32 - t * 1.6 + i * 0.4) * 7.0))
		draw_polyline(pts, Color("c83a4a"), 2)
	if hers > 0.1: # you can very nearly see it, going round
		for i in 4:
			var k := fmod(t * 0.4 + i * 0.25, 1.0)
			text(r.position + Vector2(290 + k * 270.0, 220 - sin(k * PI) * 70.0), "z", 26 + int(k * 26.0), Color(1, 1, 1, sin(k * PI) * hers))
	draw_rect(Rect2(r.position + Vector2(592, 6), Vector2(256, 62)), Color(0.08, 0.06, 0.12, 0.72))
	text(r.position + Vector2(604, 34), "How far gone you are", 21, UI.TEXT)
	bar(r.position + Vector2(604, 44), 230, level, UI.PINK if level > 0.6 else UI.TEAL)
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))
