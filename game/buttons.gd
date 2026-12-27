class_name ButtonsPage
extends Mini
## What every button does, on a keyboard and on a controller, and a way to change it.

const LIST := [["move", "Walk"], ["use", "Use, talk, next"], ["back", "Back, close"], ["run", "Run"], ["tool", "Use what's in your hand"], ["next", "Swap it, or the next page"], ["prev", "Swap it, or the page before"],
	["bag", "What you've got"], ["map", "The map of the town"], ["near", "Look closer"], ["farther", "Look from farther off"], ["pause", "Pause"]]
const WALK := ["up", "left", "down", "right"]
const TALL := 38.0
const AT := [330.0, 500.0] # the two columns
const WIDE := 155.0
var row := 0
var hand := 1 # 0 the keyboard, 1 the controller
var asking := false # waiting for the new button
var way := 0 # which of the four, when it's walking
var left := 0.0
var said := ""
var sure := false
var back := Callable()
var box := Rect2()


func begin() -> void:
	back = o.back
	hand = 1 if Controls.pad or not Input.get_connected_joypads().is_empty() else 0


func auto() -> void:
	pass


func step(dt: float) -> void:
	box = Rect2(size / 2 - Vector2(555, 330), Vector2(1110, 660))
	if asking:
		left -= dt
		if left <= 0.0: _never_mind()


func cell(i: int, h: int) -> Rect2:
	return Rect2(box.position + Vector2(AT[h], 92 + i * TALL), Vector2(WIDE, TALL - 4))


func reset_at() -> Rect2:
	return Rect2(box.position + Vector2(30, 92 + LIST.size() * TALL + 8), Vector2(625, TALL - 2))


## The sticks and the d-pad stay what they are. Only which stick is which can change.
func fixed(i: int, h: int) -> bool:
	return h == 1 and LIST[i][0] in ["near", "farther"]


func carries(way: String) -> bool: return not asking and way in ["up", "down"]


func _input(e: InputEvent) -> void:
	if ended or get_index() != get_parent().get_child_count() - 1: return
	if asking:
		_answer(e)
		return
	if e.is_action_pressed("g_back") or e.is_action_pressed("g_pause"):
		get_viewport().set_input_as_handled()
		Sound.play("pick", -10.0)
		ended = true
		back.call()
	elif e.is_action_pressed("g_down") or e.is_action_pressed("g_up"):
		row = Nudge.along(row, 1 if e.is_action_pressed("g_down") else -1, LIST.size() + 1)
		_moved()
	elif (e.is_action_pressed("g_left") or e.is_action_pressed("g_right")) and not Nudge.again:
		hand = 1 - hand
		_moved()
	elif e.is_action_pressed("g_use"):
		get_viewport().set_input_as_handled()
		choose()
	elif e is InputEventMouse:
		var hit := reset_at().has_point(e.position)
		if hit and row != LIST.size():
			row = LIST.size()
			_moved()
		for i in LIST.size():
			for h in 2:
				if cell(i, h).has_point(e.position):
					hit = true
					if row != i or hand != h:
						row = i
						hand = h
						_moved()
		if hit and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			choose()


func _moved() -> void:
	sure = false
	said = ""
	Sound.play("tick", -14.0)


func choose() -> void:
	Sound.play("pick", -8.0)
	if row == LIST.size():
		said = "They're all back where they came from." if sure else "All of them? Once more, to be sure."
		if sure: Controls.reset()
		sure = not sure
	elif fixed(row, hand):
		said = "That's a stick. To swap the two sticks, change Walk."
	elif hand == 1 and row == 0:
		Controls.picked["stick"] = 1 - int(Controls.picked.get("stick", 0))
		Controls.keep()
		said = "You walk with the %s now." % Controls.called("move", 1).to_lower()
	else:
		asking = true
		way = 0
		left = 8.0
		said = ""


func _never_mind() -> void:
	asking = false
	said = "Left as it was."
	Sound.play("tick", -10.0)


## Whether the button that always gets you out gets you out of this. Not if it's the one being changed.
func _out() -> bool: return LIST[row][0] != "back"


func _answer(e: InputEvent) -> void:
	if e is InputEventMouseMotion or e is InputEventJoypadMotion and absf(e.axis_value) < 0.6: return
	get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE or hand == 0 and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B or hand == 1 and _out() and e is InputEventJoypadButton and e.pressed and e.button_index == Controls.button("back", 1):
		_never_mind()
		return
	var b := Controls.button_in(e, hand)
	if b < 0: return
	if Controls.taken(b, hand):
		said = "%s always does what it does. Pick another." % ("The d-pad" if hand == 1 else Controls.name_of(b, 0))
		Sound.play("bonk", -10.0)
		return
	var what: String = WALK[way] if row == 0 else LIST[row][0]
	var moved := Controls.put(what, hand, b)
	Sound.play("lock", -6.0)
	left = 8.0
	if row == 0 and way < 3:
		way += 1
		return
	asking = false
	said = "Done."
	for l: Array in LIST:
		if l[0] == moved: said = "Done. \"%s\" was there, so it's on %s now." % [l[1], Controls.called(moved, hand)]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.62))
	draw_rect(box.grow(4), Color(0, 0, 0, 0.5))
	draw_rect(box, Color("1a1022"))
	draw_rect(box, UI.LINE, false, 2.0)
	text(box.position + Vector2(28, 50), "Controls", 38, UI.PINK, Kit.neon)
	for h in 2: middle(box.position + Vector2(AT[h] + WIDE / 2, 78), ["Keyboard", "Controller"][h], 21, UI.TEXT if h == hand else UI.DIM, Kit.bold)
	for i in LIST.size():
		var on := i == row
		if on: draw_rect(Rect2(cell(i, 0).position - Vector2(310, 2), Vector2(645, TALL)), Color(1.0, 0.5, 0.66, 0.07))
		text(Vector2(box.position.x + 36, cell(i, 0).position.y + 25), LIST[i][1], 21, UI.TEXT if on else UI.DIM.lightened(0.15))
		for h in 2: _button(cell(i, h), Controls.called(LIST[i][0], h), on and h == hand, fixed(i, h))
	var r := reset_at()
	draw_rect(r, Color(1.0, 0.5, 0.66, 0.16) if row == LIST.size() else Color(1, 1, 1, 0.04))
	draw_rect(r, UI.PINK if row == LIST.size() else Color(1, 1, 1, 0.12), false, 1.0)
	middle(r.get_center() + Vector2(0, 8), "Put them all back how they were", 21, UI.TEXT if row == LIST.size() else UI.DIM.lightened(0.15))
	var hint := "%s: change it" % Controls.key("use")
	if asking: hint = "The new %s for \"%s\"%s?  %s: keep it" % [["key", "button"][hand], LIST[row][1], " (%s)" % WALK[way] if row == 0 else "", "Esc, or wait" if hand == 0 else "%s, or wait" % Controls.called("back", 1) if _out() else "Wait"]
	elif said != "": hint = said
	middle(Vector2(r.get_center().x, box.end.y - 17), hint, 21, UI.AMBER if asking or said != "" else UI.TEXT)
	_controller(box.position + Vector2(884, 250))
	var x := box.position.x + 690
	text(Vector2(x, box.position.y + 494), "Mouse", 21, UI.TEXT, Kit.bold)
	for l: Array in [[0, "Click where you'd like to go"], [1, "Hold it down to keep walking"], [2, "Click a thing or a person to use it"], [3, "Right click: use your tool, or go back"], [4, "Wheel: closer and farther off"]]:
		text(Vector2(x, box.position.y + 522 + l[0] * 26), l[1], 21, UI.DIM.lightened(0.15))


func _button(r: Rect2, words: String, on: bool, dim: bool) -> void:
	var wait := on and asking
	draw_rect(r, Color(1.0, 0.76, 0.3, 0.2 + 0.1 * sin(t * 6.0)) if wait else Color("3a2038") if not dim else Color(1, 1, 1, 0.03))
	draw_rect(r, UI.AMBER if wait else UI.PINK if on else Color(1, 1, 1, 0.14), false, 2.0 if on else 1.0)
	middle(r.get_center() + Vector2(0, 7), "..." if wait else words, 20, UI.DIM if dim else UI.TEXT, Kit.bold)


## A drawing of a controller, with whatever's picked in the list lit up.
func _controller(c: Vector2) -> void:
	var a: String = LIST[row][0] if row < LIST.size() else ""
	var hot := Controls.button(a, 1) if Controls.KEYS.has(a) else -1
	var stick := Controls.called(a, 1) if a in ["move", "near", "farther"] else ""
	var shell := Color("3a2a48")
	var rim := Color("6a5478")
	for k: Array in [[Color("0a0c0d"), 4.0], [rim, 2.0], [shell, 0.0]]:
		var g: float = k[1]
		for s: float in [-1.0, 1.0]:
			draw_colored_polygon([c + Vector2(s * (70 - g), 20 - g), c + Vector2(s * (178 + g), -20), c + Vector2(s * (196 + g), 118), c + Vector2(s * (150 - g), 130 + g)], k[0])
			draw_circle(c + Vector2(s * 172, 120), 25 + g, k[0])
			draw_circle(c + Vector2(s * 118, -22), 64 + g, k[0])
		draw_rect(Rect2(c + Vector2(-118, -86 - g), Vector2(236, 142 + g * 2)), k[0])
	for s: float in [-1.0, 1.0]: # triggers, and the buttons in front of them
		_key(Rect2(c + Vector2(s * 128 - 36, -140), Vector2(72, 26)), 104 if s < 0 else 105, hot)
		_key(Rect2(c + Vector2(s * 128 - 46, -109), Vector2(92, 22)), JOY_BUTTON_LEFT_SHOULDER if s < 0 else JOY_BUTTON_RIGHT_SHOULDER, hot)
	for q: Array in [[JOY_BUTTON_A, Vector2(0, 30)], [JOY_BUTTON_B, Vector2(30, 0)], [JOY_BUTTON_X, Vector2(-30, 0)], [JOY_BUTTON_Y, Vector2(0, -30)]]:
		var p: Vector2 = c + Vector2(122, -30) + q[1]
		var lit: bool = hot == q[0]
		draw_circle(p, 16, UI.AMBER if lit else Color("121416"))
		var n := Controls.name_of(q[0], 1)
		if n.length() == 1: middle(p + Vector2(0, 7), n, 20, Color("121416") if lit else UI.TEXT, Kit.bold)
		else: _shape(p, q[0], Color("121416") if lit else UI.TEXT)
	for q: Array in [["Left stick", Vector2(-122, -30), JOY_BUTTON_LEFT_STICK], ["Right stick", Vector2(58, 40), JOY_BUTTON_RIGHT_STICK]]:
		var lit: bool = stick.begins_with(q[0]) or hot == q[2]
		draw_circle(c + q[1], 30, Color("121416"))
		draw_circle(c + q[1] + (Vector2(sin(t * 3.0), cos(t * 3.0)) * 5.0 if a == "move" and lit else Vector2(0, -6 if stick.ends_with("up") else 6) if lit and stick.ends_with("n") or lit and stick.ends_with("up") else Vector2.ZERO), 21, UI.AMBER if lit else rim)
	var d := c + Vector2(-58, 40)
	for z: Vector2 in [Vector2(15, 46), Vector2(46, 15)]: draw_rect(Rect2(d - z / 2, z), Color("a88a48") if a == "move" else Color("121416"))
	for s: float in [-1.0, 1.0]:
		var b := JOY_BUTTON_BACK if s < 0 else JOY_BUTTON_START
		draw_rect(Rect2(c + Vector2(s * 34 - 11, -44), Vector2(22, 12)), UI.AMBER if hot == b else Color("121416"))
	var words := "%s: %s" % [Controls.called(a, 1), LIST[row][1]] if a != "" else ""
	if a == "move": words = "%s or the d-pad: Walk" % Controls.called("move", 1)
	middle(c + Vector2(0, 186), words, 21, UI.AMBER)


func _key(r: Rect2, b: int, hot: int) -> void:
	draw_rect(r, UI.AMBER if hot == b else Color("4a3858"))
	middle(r.get_center() + Vector2(0, 7), Controls.name_of(b, 1), 18, Color("121416") if hot == b else UI.TEXT, Kit.bold)


func _shape(p: Vector2, b: int, k: Color) -> void:
	match b:
		JOY_BUTTON_A:
			draw_line(p - Vector2(6, 6), p + Vector2(6, 6), k, 2.5)
			draw_line(p + Vector2(-6, 6), p + Vector2(6, -6), k, 2.5)
		JOY_BUTTON_B: draw_arc(p, 7, 0, TAU, 20, k, 2.5)
		JOY_BUTTON_X: draw_rect(Rect2(p - Vector2(6, 6), Vector2(12, 12)), k, false, 2.5)
		JOY_BUTTON_Y: draw_polyline([p + Vector2(0, -8), p + Vector2(8, 6), p + Vector2(-8, 6), p + Vector2(0, -8)], k, 2.5)
