class_name Buzz
extends Mini
## Fingers on buzzers. The answers come up one at a time: press when it's the right one, and before anybody else does. First to three.
## `asked` is a list of [question, right answer, [wrong ones]], and `rival` is who you're up against.

const NEED := 3
var left: Array = []
var q: Array = []
var up: Array = [] # the answers, in the order they'll come round
var at := 0
var shown := 0.0
var mine := 0
var theirs := 0
var out := 0.0 # you've been too quick, and you're sat out
var said := ""
var good := true
var hold := 0.0
var flash := [0.0, 0.0]
var jumped := false # and so has somebody else
var _n := 0


func begin() -> void:
	left = o.asked.duplicate()
	left.shuffle()
	_ask()


func _ask() -> void:
	q = left.pop_back()
	up = q[2].duplicate()
	up.shuffle()
	up.insert(randi_range(1, up.size()), q[1])
	at = -1
	shown = 0.0
	out = 0.0
	said = ""
	_n += 1
	hold = 1.1 + q[0].length() * 0.035 # time to hear the question


func long() -> float: return Settings.by(2.5, 1.55)
func quick() -> float: return long() * 0.8 # how long the other one takes to find the button


func auto() -> void:
	if said == "" and at >= 0 and up[at] == q[1]: _buzz()


func step(dt: float) -> void:
	for i in 2: flash[i] = maxf(0.0, flash[i] - dt * 1.6)
	if ended: return
	if robot: dt *= 9.0
	if hold > 0.0:
		hold -= dt
		if hold > 0.0: return
		if said != "": # that one's been won
			if mine >= NEED or theirs >= NEED or left.is_empty():
				end(1.0 if mine > theirs else 0.4)
				return
			_ask()
		else: _turn()
		return
	out = maxf(0.0, out - dt)
	shown += dt
	if up[at] == q[1]:
		if shown > quick(): _theirs()
	elif shown > quick() and not jumped and _n == 2 and at == 0:
		jumped = true # everybody does it once
		flash[1] = 1.0
		Sound.play("buzzer", -8.0)
		said = o.get("jump", "That's MY question. I've buzzed at my own QUESTION.")
		good = true
		mine += 1
		hold = 1.4 + said.length() * 0.04
	if shown > long(): _turn()


func _turn() -> void:
	at = (at + 1) % up.size()
	shown = 0.0
	Sound.play("tick", -10.0, 1.0 + at * 0.05)


func _theirs() -> void:
	theirs += 1
	flash[1] = 1.0
	Sound.play("buzzer", -8.0, 0.8)
	said = o.quips[(_n - 1) % o.quips.size()]
	good = false
	hold = 1.4 + said.length() * 0.04


func _buzz() -> void:
	if ended or hold > 0.0 or out > 0.0 or at < 0: return
	flash[0] = 1.0
	if up[at] == q[1]:
		mine += 1
		puff(area.get_center() + Vector2(0, -68), Color("ffe08a"), 14, "paper", 320.0)
		Sound.play("ding", -3.0, 1.0 + mine * 0.12)
		Sound.play("cheer", -10.0)
		said = o.cheers[(_n - 1) % o.cheers.size()]
		good = true
		hold = 1.2 + said.length() * 0.035
	else:
		Sound.play("bonk", -6.0)
		out = long() * 1.2


func _input(e: InputEvent) -> void:
	if ended or not pressed(e): return
	get_viewport().set_input_as_handled()
	if hold > 0.0 and said != "": hold = minf(hold, 0.02)
	else: _buzz()


func party() -> Array: return ["paper", Color("ffe08a")]


## Behind a stand, with a button on it.
func _stand(i: int, at: Vector2) -> void:
	var who: String = "You" if i == 0 else o.get("rival", "Them")
	var on: float = flash[i]
	var glad := said != "" and good == (i == 0)
	var hop := absf(sin(t * 10.0)) * 9.0 if glad and hold > 0.0 else 0.0
	var pic := Figures.pic(who, glad)
	if pic: draw_texture_rect(pic, Rect2(at + Vector2(-74, -146 - hop), Vector2(148, 148)), false)
	else: # it's a machine
		draw_rect(Rect2(at + Vector2(-50, -130 - hop), Vector2(100, 134)), Color("3a5a6a"))
		draw_rect(Rect2(at + Vector2(-38, -116 - hop), Vector2(76, 58)), Color("0e1a1c"))
		for x: float in [-16.0, 16.0]: draw_rect(Rect2(at + Vector2(x - 5, -100 - hop), Vector2(10, 14 if fmod(t, 3.0) > 0.15 else 3)), UI.TEAL)
		draw_line(at + Vector2(-13, -72 - hop), at + Vector2(13, -72 - hop - (4 if glad else 0)), UI.TEAL, 4)
		for k in 3: draw_circle(at + Vector2(-20 + k * 20, -42 - hop), 6, [UI.PINK, UI.AMBER, UI.TEAL][k])
	draw_colored_polygon(PackedVector2Array([at + Vector2(-72, 0), at + Vector2(72, 0), at + Vector2(60, 98), at + Vector2(-60, 98)]), (UI.TEAL if i == 0 else UI.PINK).darkened(0.55))
	draw_rect(Rect2(at + Vector2(-80, -8), Vector2(160, 14)), Color("e8d0a0"))
	draw_circle(at + Vector2(0, -8), 17, Color("2a1a24"))
	draw_circle(at + Vector2(0, -13 + 5.0 * on), 14, (Color("ff5a4a")).lerp(Color.WHITE, on * 0.7) if i == 1 or out <= 0.0 else Color("50485c"))
	middle(at + Vector2(0, 42), "You" if i == 0 else who, 22, UI.TEXT, Kit.bold)
	for n in NEED:
		draw_circle(at + Vector2((n - 1) * 32, 68), 10, Color("1a1022"))
		draw_circle(at + Vector2((n - 1) * 32, 68), 7, Color("ffe08a") if n < (mine if i == 0 else theirs) else Color(1, 1, 1, 0.14))


func _draw() -> void:
	frame("Fingers on buzzers", "%s when the right answer's up. First to three." % Controls.key("use"))
	var c := area.get_center()
	var stage := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	Small3.sky(self, stage, Color("3a1a5a"), Color("a0346a"))
	for i in 9: draw_colored_polygon(PackedVector2Array([Vector2(c.x + (i - 4) * 60.0, stage.position.y), Vector2(c.x + (i - 4) * 60.0 + 26, stage.position.y), Vector2(c.x + (i - 4) * 92.0 + 46, stage.end.y - 70), Vector2(c.x + (i - 4) * 92.0 - 20, stage.end.y - 70)]), Color(1, 1, 1, 0.045))
	draw_rect(Rect2(stage.position.x, stage.end.y - 70, 876, 70), Color("4a1c3a"))
	draw_rect(Rect2(stage.position.x, stage.end.y - 70, 876, 5), Color("ffb0c0", 0.5))
	draw_rect(Rect2(c.x - 390, area.position.y + 74, 780, 50), Color(0.08, 0.03, 0.12, 0.7))
	para(Kit.bold, Vector2(area.position.x + 60, area.position.y + 109), "\"%s\"" % q[0], HORIZONTAL_ALIGNMENT_CENTER, 760, 29, -1, UI.TEXT)
	# the board, that flips over
	var r := Rect2(c.x - 236, c.y - 122, 472, 108)
	var k := clampf(shown / 0.14, 0.0, 1.0) if at >= 0 and hold <= 0.0 else 1.0
	draw_rect(r.grow(12), Color("3a1430"))
	for i in 17: for y: float in [r.position.y - 6, r.end.y + 6]: draw_circle(Vector2(r.position.x + 4 + i * 29, y), 4.5, Color("ffe08a") if (i + int(t * (4.0 if said == "" else 11.0))) % 3 else Color("7a4a2a"))
	var face := Rect2(r.position + Vector2(0, r.size.y / 2 * (1.0 - k)), Vector2(r.size.x, r.size.y * k))
	draw_rect(face, Color("120a18"))
	draw_rect(face, UI.AMBER if out <= 0.0 else UI.DIM, false, 3)
	if at >= 0:
		var s: String = up[at] if said == "" else q[1]
		var px := 40
		while Kit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 440 and px > 20: px -= 2
		if k > 0.5: middle(Vector2(c.x, r.get_center().y + 14), s, px, Color(1.0, 0.94, 0.8), Kit.bold)
	else: middle(Vector2(c.x, r.get_center().y + 14), "...", 42, UI.DIM, Kit.bold)
	for i in 2: _stand(i, Vector2(c.x + (-334.0 if i == 0 else 334.0), stage.end.y - 128))
	Fuss.crowd(self, Rect2(Vector2(c.x - 240, stage.end.y - 92), Vector2(480, 92)), o.get("crowd", "cactus"), 9)
	if said != "":
		draw_rect(Rect2(c.x - 236, c.y + 14, 472, 74), Color(0.08, 0.03, 0.12, 0.8))
		para(Kit.ui, Vector2(c.x - 226, c.y + 44), said, HORIZONTAL_ALIGNMENT_CENTER, 452, 24, 2, UI.TEAL if good else Color("ffa0b8"))
	elif out > 0.0: middle(Vector2(c.x, c.y + 50), "Too quick. That isn't it.", 25, Color("ffa0b8"))
