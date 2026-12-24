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


func _draw() -> void:
	frame("", "%s when the right answer's up. First to three." % Controls.key("use"))
	text(area.position + Vector2(26, 52), "Fingers on buzzers", 44, UI.PINK, Kit.neon)
	var c := area.get_center()
	para(Kit.bold, Vector2(area.position.x + 60, area.position.y + 112), "\"%s\"" % q[0], HORIZONTAL_ALIGNMENT_CENTER, 760, 30, -1, UI.TEXT)
	# the board, that flips over
	var r := Rect2(c.x - 280, c.y - 86, 560, 128)
	var k := clampf(shown / 0.14, 0.0, 1.0) if at >= 0 and hold <= 0.0 else 1.0
	draw_rect(r.grow(8), Color("3a2030"))
	draw_rect(r, Color("120a18"))
	draw_rect(r, UI.AMBER if out <= 0.0 else UI.DIM, false, 3)
	for i in 18: draw_circle(Vector2(r.position.x + 8 + i * 32, r.position.y - 4), 4, Color("ffe08a") if (i + int(t * 4.0)) % 3 else Color("6a4a2a"))
	if at >= 0:
		var s: String = up[at] if said == "" or not good or up[at] == q[1] else q[1]
		if said != "": s = q[1]
		var px := 42
		while Kit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 530 and px > 20: px -= 2
		middle(Vector2(c.x, r.get_center().y + 14), s, px, Color(1.0, 0.94, 0.8, k), Kit.bold)
	else: middle(Vector2(c.x, r.get_center().y + 14), "...", 42, UI.DIM, Kit.bold)
	# and the two of you, with a button each
	for i in 2:
		var x := c.x + (-330.0 if i == 0 else 330.0)
		var y := c.y + 118.0
		var on: float = flash[i]
		draw_circle(Vector2(x, y + 8), 42, Color("2a1a24"))
		draw_circle(Vector2(x, y + 6.0 * on), 34, (UI.TEAL if i == 0 else UI.PINK).lerp(Color.WHITE, on * 0.7) if i == 1 or out <= 0.0 else Color("50485c"))
		middle(Vector2(x, y + 78), "You" if i == 0 else o.get("rival", "Them"), 23, UI.TEXT, Kit.bold)
		for n in NEED: draw_circle(Vector2(x + (n - 1) * 26, y - 62), 8, UI.AMBER if n < (mine if i == 0 else theirs) else Color(1, 1, 1, 0.16))
	if said != "": para(Kit.ui, Vector2(c.x - 250, c.y + 104), said, HORIZONTAL_ALIGNMENT_CENTER, 500, 25, -1, UI.TEAL if good else UI.PINK)
	elif out > 0.0: middle(Vector2(c.x, c.y + 116), "Too quick. That isn't it.", 25, UI.PINK)
