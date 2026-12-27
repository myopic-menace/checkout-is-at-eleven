class_name Letters
extends Mini
## A box of what's left over from other signs, and a board. Say what you like, as long as there's the letters for it.
## What it says when it's done is in `words`.

const BOX := "AACCDDEEEIILMNNORSTVYW" # two rows of eleven
const LONG := 16
var words := ""
var used: Array[int] = [] # which letters, in what order: -1's a gap
var at := 0
var said := ""
var shown := 0.0


func teach() -> Array: return ["Choose a letter, or one of the three buttons, with {move}, and {use} puts it up. It can say whatever you like."]


func begin() -> void:
	var given: String = o.get("words", "")
	for ch: String in given:
		if ch == " ":
			used.append(-1)
			continue
		for i in BOX.length():
			if BOX[i] == ch and not i in used:
				used.append(i)
				break
	_spell()
	if words != "": at = 24 # it only wants a yes


func _spell() -> void:
	words = ""
	for i: int in used: words += " " if i < 0 else BOX[i]


func auto() -> void:
	if words.strip_edges() == "":
		used = [2, 14] # it's all a robot can think of
		_spell()
	end(1.0)


func _box(i: int) -> Rect2:
	var c := area.get_center().x
	if i < 22: return Rect2(c - 11 * 36 + (i % 11) * 72 + 4, area.position.y + 268 + (i / 11) * 78, 64, 70)
	return Rect2(c - 390 + (i - 22) * 264, area.position.y + 436, 252, 48)


func _go(i: int) -> void:
	at = i
	if i < 22:
		if i in used or used.size() >= LONG:
			Sound.play("bonk", -12.0)
			_say("That one's up there already." if i in used else "That's as long as the board is.")
			return
		used.append(i)
		Sound.play("clunk", -10.0, 1.2 + (used.size() % 5) * 0.06)
	elif i == 22:
		if used.is_empty() or used[-1] < 0 or used.size() >= LONG: return
		used.append(-1)
		Sound.play("tick", -8.0)
	elif i == 23:
		if used.is_empty(): return
		used.pop_back()
		Sound.play("tick", -8.0, 0.7)
	else:
		if words.strip_edges() == "":
			Sound.play("bonk", -12.0)
			_say("It doesn't say anything yet. They'd only worry.")
			return
		words = words.strip_edges()
		Sound.play("win", -8.0)
		end(1.0, 0.7)
		return
	_spell()


func _say(what: String) -> void:
	said = what
	shown = 2.0


func carries(_way: String) -> bool: return true
func step(dt: float) -> void: shown = maxf(0.0, shown - dt)


func _input(e: InputEvent) -> void:
	if ended: return
	var row := at / 11
	if e.is_action_pressed("g_right"): at = row * 11 + (at % 11 + 1) % 11 if at < 22 else 22 + (at - 22 + 1) % 3
	elif e.is_action_pressed("g_left"): at = row * 11 + (at % 11 + 10) % 11 if at < 22 else 22 + (at - 22 + 2) % 3
	elif e.is_action_pressed("g_down"): at = at + 11 if at < 11 else 22 + mini(2, (at % 11) / 4) if at < 22 else (at - 22) * 4 + 1
	elif e.is_action_pressed("g_up"): at = at - 11 if at >= 11 and at < 22 else 22 + mini(2, at / 4) if at < 11 else 11 + (at - 22) * 4 + 1
	elif e.is_action_pressed("g_use"):
		get_viewport().set_input_as_handled()
		_go(at)
		return
	elif e is InputEventMouseMotion:
		for i in 25: if _box(i).has_point(e.position): at = i
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in 25:
			if _box(i).has_point(e.position):
				get_viewport().set_input_as_handled()
				_go(i)
				return
		return
	else: return
	Sound.play("tick", -16.0)


func _draw() -> void:
	frame(o.get("head", "What it says out front"), "")
	var c := area.get_center().x
	var r := Rect2(c - 400, area.position.y + 92, 800, 118)
	draw_rect(r.grow(10), Color("4a4458"))
	draw_rect(r, Color("120c20"))
	for i in 27:
		for y: float in [r.position.y - 5, r.end.y + 5]: draw_circle(Vector2(r.position.x + 10 + i * 30, y), 4, Color("ffe08a") if int(t * 3.0 + i) % 3 != 0 else Color("8a6a3a"))
	if used.is_empty(): middle(Vector2(c, r.get_center().y + 9), "(nothing at all)", 26, Color("5a4a78"))
	for i in used.size():
		if used[i] < 0: continue
		var at_ := Vector2(c + (i - (used.size() - 1) / 2.0) * 47, r.get_center().y + 22)
		middle(at_, BOX[used[i]], 60, Color("8affd8"), Kit.bold)
	if not ended and used.size() < LONG and fmod(t, 1.0) < 0.5: draw_rect(Rect2(c + (used.size() / 2.0) * 47 + (0 if used.size() > 0 else 130) - 8, r.get_center().y - 22, 5, 46), Color("8affd8", 0.6))
	middle(Vector2(c, r.end.y + 38), said if shown > 0.0 else "It's a box marked BITS OF OTHER SIGNS.", 21, UI.AMBER if shown > 0.0 else UI.DIM)
	for i in 25:
		var b := _box(i)
		var gone := i < 22 and i in used
		draw_rect(b, Color("241a30") if gone else Color("e8dcc4") if i < 22 else Color("30243e"))
		if i == at: draw_rect(b.grow(3), UI.TEAL, false, 4.0)
		if i < 22 and not gone: middle(Vector2(b.get_center().x, b.end.y - 17), BOX[i], 48, Color(["c8303a", "2a6a9a", "3a3040"][i % 3]), Kit.bold)
		elif i >= 22: middle(Vector2(b.get_center().x, b.end.y - 16), ["Leave a gap", "Take one off", "That'll do"][i - 22], 23, UI.TEXT if i == at else UI.DIM)
	middle(Vector2(c, area.end.y - 16), "It can say anything you like. Choose: %s   Put it up: %s" % [Controls.key("move"), Controls.key("use")], 21, UI.TEXT.lerp(UI.DIM, clampf(t - 6.0, 0.0, 1.0)))
