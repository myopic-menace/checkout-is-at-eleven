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
const SIGHS := ["It sighs.", "It's come out the other side.", "\"Mmf,\" it says. Or you do.", "It's got a knee in there from somewhere.", "It was IN. It was nearly in.", "It's breathing in. Wait for it."]
const NODS := ["\"I shall now fall asleep. For science.\"", "\"I'm awake. I was awake. That was a...\"", "She isn't even trying to stop."]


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
	frame({"water": "It's the water", "pillow": "It's the pillows", "chair": "It goes around"}[which], {"water": "Hold %s to pour. Let go at the line." % k, "pillow": "Keep pressing %s till it's all in." % k, "chair": "Hold %s to keep your eyes open, whenever hers shut." % k}[which])
	var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	match which:
		"water": _draw_water(r)
		"pillow": _draw_pillow(r)
		"chair": _draw_chair(r)
	if said != "": middle(Vector2(r.get_center().x, r.end.y - 22), said, 27, UI.AMBER)


func _draw_water(r: Rect2) -> void:
	Small3.sky(self, r, Color("2f6a64"), Color("1c3a40"))
	for i in 12: draw_line(r.position + Vector2(i * 76 + 20, 0), r.position + Vector2(i * 76 + 20, 330), Color(1, 1, 1, 0.04), 3)
	draw_rect(Rect2(r.position + Vector2(0, 330), Vector2(876, 106)), Color("c8c0b8")) # the counter
	draw_rect(Rect2(r.position + Vector2(0, 330), Vector2(876, 9)), Color("f0ead8"))
	var c := r.position + Vector2(438, 330)
	# the faucet
	draw_rect(Rect2(c + Vector2(-170, -290), Vector2(22, 290)), Color("9aa4b4"))
	draw_rect(Rect2(c + Vector2(-170, -290), Vector2(182, 22)), Color("b8c2d0"))
	draw_rect(Rect2(c + Vector2(-10, -290), Vector2(22, 42)), Color("b8c2d0"))
	draw_circle(c + Vector2(-159, -300), 17, Color("c83a3a"))
	if pour > 0.05: draw_rect(Rect2(c + Vector2(1 - 7 * pour, -248), Vector2(14 * pour, 244 - 200 * clampf(level, 0, 1))), Color(0.72, 0.92, 1.0, 0.75))
	# the glass, wider at the top
	var tall := 205.0
	var at := func(y: float) -> float: return lerpf(62.0, 82.0, y) # half as wide as it is there
	var breath := sin(t * TAU / 3.4) * (0.016 + 0.03 * clampf(rest, 0.0, 1.0)) if level > 0.1 else 0.0
	var full := clampf(level + breath, 0.0, 1.0)
	if full > 0.01:
		var w: float = at.call(full)
		var lean := sin(t * TAU / 3.4 + 0.8) * 5.0 * clampf(rest, 0.0, 1.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-62, -5), c + Vector2(-w, -5 - full * tall + lean), c + Vector2(w, -5 - full * tall - lean), c + Vector2(62, -5)]), Color(0.45, 0.78, 0.92, 0.8))
		draw_line(c + Vector2(-w, -5 - full * tall + lean), c + Vector2(w, -5 - full * tall - lean), Color("d8f4ff"), 4)
		for i in 5:
			var up := fmod(t * 0.22 + i * 0.2, 1.0)
			draw_circle(c + Vector2(sin(i * 2.6 + t) * 40.0, -10 - up * full * (tall - 14)), 3.0, Color(1, 1, 1, 0.45))
	draw_polyline(PackedVector2Array([c + Vector2(-86, -tall - 14), c + Vector2(-64, 0), c + Vector2(64, 0), c + Vector2(86, -tall - 14)]), Color(1, 1, 1, 0.75), 5, true)
	draw_line(c + Vector2(-54, -170), c + Vector2(-48, -40), Color(1, 1, 1, 0.3), 6)
	var y := -5.0 - LINE * tall
	draw_dashed_line(c + Vector2(-112, y), c + Vector2(112, y), UI.PINK, 3, 9)
	text(c + Vector2(122, y + 8), "Bev's line", 22, UI.PINK)
	if spilled > 0.0:
		for i in 9: draw_circle(c + Vector2(-190 + i * 47, 14 + (i % 3) * 13), 15 + (i % 4) * 5, Color(0.55, 0.85, 0.95, 0.6 * minf(1.0, spilled)))
	# a slice of pie, looking on
	var pie := c + Vector2(260, -4)
	draw_circle(pie + Vector2(0, 4), 58, Color("f4f0e8"))
	draw_colored_polygon(PackedVector2Array([pie + Vector2(-48, -4), pie + Vector2(40, -34), pie + Vector2(46, -2)]), Color("d8964a"))
	draw_colored_polygon(PackedVector2Array([pie + Vector2(-48, -4), pie + Vector2(46, -2), pie + Vector2(44, 14), pie + Vector2(-46, 6)]), Color("a02a3a"))
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))


func _draw_pillow(r: Rect2) -> void:
	Small3.sky(self, r, Color("e8a868"), Color("c87a5a"))
	draw_circle(r.position + Vector2(730, 90), 40, Color("fff0c0"))
	draw_rect(Rect2(r.position + Vector2(0, 336), Vector2(876, 100)), Color("8a5a38"))
	for i in 4: draw_line(r.position + Vector2(0, 350 + i * 22), r.position + Vector2(876, 350 + i * 22), Color("6a4028"), 3)
	var c := r.position + Vector2(400, 218)
	var squash := 1.0 - shove * 0.14
	var in_ := clampf(level, 0.0, 1.0)
	# the case, with its mouth open to the right
	var puff := in_ * 26.0 + sin(t * 1.8) * 3.0
	var bag := PackedVector2Array()
	for i in 17:
		var a := PI * 0.5 + PI * i / 16.0
		bag.append(c + Vector2(-60 + cos(a) * 170.0, sin(a) * (72.0 + puff)))
	bag.append(c + Vector2(110, -64 - puff * 0.7))
	bag.append(c + Vector2(110, 64 + puff * 0.7))
	draw_colored_polygon(bag, Color("5aa0b8"))
	for i in 5: draw_line(c + Vector2(-190 + i * 62, -48 - puff * 0.6), c + Vector2(-190 + i * 62, 48 + puff * 0.6), Color("8ac8d8"), 7)
	# what isn't in yet. It's a good deal bigger than what it's going in.
	var out := 1.0 - in_
	if out > 0.03:
		var big := Vector2(60 + 160 * out, (74 + 62 * out) * squash)
		var mid := c + Vector2(106 + big.x * 0.8 - shove * 16.0, 0)
		var pts := PackedVector2Array()
		for i in 28:
			var v := Vector2.from_angle(i * TAU / 28.0)
			pts.append(mid + Vector2(signf(v.x) * pow(absf(v.x), 0.55) * big.x, signf(v.y) * pow(absf(v.y), 0.55) * big.y + sin(t * 2.2 + v.x * 2.0) * 4.0))
		draw_colored_polygon(pts, Color("fbf6ea"))
		pts.append(pts[0])
		draw_polyline(pts, Color("d8c8a8"), 4, true)
		for i in 3: draw_line(mid + Vector2(-big.x * 0.5 + i * big.x * 0.45, -big.y * 0.5), mid + Vector2(-big.x * 0.4 + i * big.x * 0.45, big.y * 0.4), Color("e8dcc4"), 4)
		if out > 0.2: # it's got a sort of a face, if you look at it for long enough
			var shut := shove > 0.3
			for x: float in [-26.0, 26.0]:
				if shut: draw_line(mid + Vector2(x - 9, -8), mid + Vector2(x + 9, -4), Color("8a7a68"), 4)
				else: draw_circle(mid + Vector2(x, -6), 5, Color("8a7a68"))
			draw_arc(mid + Vector2(0, 18 + shove * 6.0), 9, PI * 1.1 if shut else 0.1 * PI, PI * 1.9 if shut else 0.9 * PI, 12, Color("8a7a68"), 4)
	draw_line(c + Vector2(110, -68 - puff * 0.7), c + Vector2(110, 68 + puff * 0.7), Color("3a7a90"), 8)
	for i in 5: # and the air that gets out
		if shove > 0.0: draw_arc(c + Vector2(130 + i * 14 + (1.0 - shove) * 70.0, -120 + i * 58), 12 + i * 2, 0, PI * 1.3, 10, Color(1, 1, 1, shove * 0.7), 4)
	bar(r.position + Vector2(318, 26), 240, in_, UI.TEAL)
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))


func _draw_chair(r: Rect2) -> void:
	Small3.sky(self, r, Color("b0c8d0"), Color("7a98a8"))
	draw_rect(Rect2(r.position + Vector2(0, 350), Vector2(876, 86)), Color("5a7a88"))
	for i in 4: # her needles, on the wall
		var y := r.position.y + 46 + i * 20
		var pts := PackedVector2Array()
		for x in 40: pts.append(Vector2(r.position.x + 330 + x * 5.6, y + sin(x * 0.32 - t * 1.6 + i * 0.4) * 7.0))
		draw_polyline(pts, Color("c83a4a"), 2)
	draw_rect(Rect2(r.position + Vector2(318, 28), Vector2(244, 98)), Color("f4f0e8", 0.5), false, 4)
	var hers := 0.0
	if wait <= 0.0 and not ended: hers = sin(clampf(-wait / (2.4 + n * 0.3), 0.0, 1.0) * PI)
	elif ended: hers = 0.5 + 0.5 * sin(t)
	_head(r.position + Vector2(200, 236), Color("f0c8ac"), Color("d8d0c0"), hers, true)
	var l := Cast.look("You")
	var mine := clampf(caught, 0.0, 1.0)
	_head(r.position + Vector2(676, 236), Color(str(l.get("skin", "ecc0a4"))), Color(str(l.get("hair", "5a4030"))), mine, false, holding() and mine <= 0.0 and not ended)
	if hers > 0.1: # you can very nearly see it, going round
		for i in 4:
			var k := fmod(t * 0.4 + i * 0.25, 1.0)
			text(r.position + Vector2(290 + k * 270.0, 220 - sin(k * PI) * 70.0), "z", 26 + int(k * 26.0), Color(1, 1, 1, sin(k * PI) * hers))
	text(r.position + Vector2(604, 34), "How far gone you are", 21, Color("22303a"))
	bar(r.position + Vector2(604, 44), 230, level, UI.PINK if level > 0.6 else UI.TEAL)
	draw_rect(Rect2(r.position + Vector2(0, 392), Vector2(876, 44)), Color("1a1022", 0.8))


## Somebody, from the front. `gone` is how far they've dropped off, and `wide` is somebody who's keeping their eyes open on purpose.
func _head(at: Vector2, skin: Color, hair: Color, gone: float, long: bool, wide := false) -> void:
	draw_rect(Rect2(at + Vector2(-92, 116), Vector2(184, 84)), Color("f4f0e8") if long else Color(str(Cast.look("You").get("top", "2f8a80"))))
	draw_rect(Rect2(at + Vector2(-22, 70), Vector2(44, 58)), skin.darkened(0.12))
	at += Vector2(sin(t * 47.0) * 2.0 if wide else gone * 14.0, gone * 30.0 + sin(t * 1.6) * 3.0 * gone)
	draw_circle(at + Vector2(0, -14), 100, hair)
	if long: draw_rect(Rect2(at + Vector2(-100, -14), Vector2(200, 128)), hair)
	if long: draw_rect(Rect2(at + Vector2(-22, 66), Vector2(44, 48)), skin.darkened(0.12))
	draw_circle(at, 82, skin)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-84, -16), at + Vector2(-62, -76), at + Vector2(0, -98), at + Vector2(62, -76), at + Vector2(84, -16), at + Vector2(34, -48), at + Vector2(-30, -44)]), hair)
	for x: float in [-32.0, 32.0]:
		var e := at + Vector2(x, 0)
		if wide:
			draw_circle(e, 21, Color.WHITE)
			draw_arc(e, 21, 0, TAU, 24, Color("2a1c22"), 3, true)
			draw_circle(e, 8, Color("2a1c22"))
		elif gone > 0.45: draw_arc(e + Vector2(0, -6), 13, 0.12 * PI, 0.88 * PI, 10, Color("2a1c22"), 5)
		else:
			draw_circle(e + Vector2(0, -4), 8, Color("2a1c22"))
			if gone > 0.1: draw_rect(Rect2(e + Vector2(-12, -16), Vector2(24, 6 + gone * 26.0)), skin.darkened(0.08))
			else: draw_circle(e + Vector2(3, -7), 2.5, Color.WHITE)
		draw_line(at + Vector2(x - 14, -30 - (18.0 if wide else 0.0)), at + Vector2(x + 14, -30 - (18.0 if wide else 0.0)), hair.darkened(0.3), 5)
	var m := at + Vector2(0, 42)
	if gone > 0.45: draw_circle(m, 7 + sin(t * 2.0) * 3.0, Color("5a1c28"))
	elif wide: draw_line(m + Vector2(-20, 0), m + Vector2(20, 0), Color("8a3a3a"), 5)
	else: draw_arc(m + Vector2(0, -8), 16, 0.2 * PI, 0.8 * PI, 10, Color("8a3a3a"), 5)
