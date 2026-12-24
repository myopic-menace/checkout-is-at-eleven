class_name Said
extends Mini
## Two pages for the pause menu: what's been said lately, and what all the buttons do.

static var lines: Array = [] # [who, words, their colour], oldest first


static func note(who: String, words: String, c: Color) -> void:
	lines.append([who, words, c])
	if lines.size() > 80: lines.pop_front()


var up := 0.0 # how far back it's been scrolled
var tall := 0.0
var back := Callable()


func _init(opts := {}) -> void:
	super(opts)
	page_only = true


func begin() -> void:
	back = o.back


func auto() -> void:
	pass


func _input(e: InputEvent) -> void:
	if ended or get_index() != get_parent().get_child_count() - 1:
		return
	if e.is_action_pressed("g_back") or e.is_action_pressed("g_pause") or e.is_action_pressed("g_use"):
		get_viewport().set_input_as_handled()
		Sound.play("pick", -10.0)
		ended = true
		back.call()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		up += 60.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -60.0


func step(dt: float) -> void:
	up -= (Controls.stick().y + Input.get_axis("g_near", "g_farther")) * dt * 620.0
	up = clampf(up, 0.0, maxf(0.0, tall - 400.0))


func _draw() -> void:
	frame("What was said", "%s: back up and down     %s: close" % [Controls.key("move"), Controls.key("back")])
	var r := Rect2(area.position + Vector2(24, 64), Vector2(832, 410))
	if lines.is_empty():
		middle(r.get_center(), "Nothing yet. Enjoy it while it lasts.", 23, UI.DIM)
		return
	var y := r.end.y + up
	tall = 0.0
	for i in range(lines.size() - 1, -1, -1):
		var l: Array = lines[i]
		var h := Kit.ui.get_multiline_string_size(l[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 190, 22).y
		y -= h + 10
		tall += h + 10
		if y >= r.position.y - 2 and y + h <= r.end.y + 2: # whole lines only
			if not (i > 0 and lines[i - 1][0] == l[0] and y - 40 > r.position.y): # said twice running, named once
				draw_string(Kit.bold, Vector2(r.position.x, y + 20), l[0], HORIZONTAL_ALIGNMENT_LEFT, 172, 20, l[2])
			draw_multiline_string(Kit.ui, Vector2(r.position.x + 180, y + 20), l[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 190, 22, -1, UI.TEXT)
	if tall > r.size.y: # where you are in it
		var k := r.size.y / tall
		draw_rect(Rect2(r.end.x + 2, r.position.y, 4, r.size.y), Color(1, 1, 1, 0.06))
		draw_rect(Rect2(r.end.x + 2, r.position.y + (r.size.y - r.size.y * k) * (1.0 - up / (tall - 400.0)), 4, r.size.y * k), UI.TEAL)


class Buttons extends Said:
	const LIST := [["move", "Walk"], ["run", "Run"], ["use", "Use, talk, next"], ["back", "Back, close"], ["tool", "Use what's off the cart"], ["prev", "Swap it, or the page before"], ["next", "Swap it, or the next page"],
		["bag", "What you've got"], ["map", "The map of the town"], ["zoom", "Closer and farther"], ["pause", "Pause"]]

	func step(_dt: float) -> void:
		pass

	func _draw() -> void:
		frame("Buttons", "%s: close" % Controls.key("back"))
		for i in LIST.size():
			var at := area.position + Vector2(40 + (i / 6) * 420, 104 + (i % 6) * 58)
			var k := Controls.key(LIST[i][0])
			var w := maxf(44.0, Kit.bold.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 20)
			draw_rect(Rect2(at + Vector2(0, -24), Vector2(w, 34)), Color("3a2038"))
			draw_rect(Rect2(at + Vector2(0, -24), Vector2(w, 34)), UI.PINK, false, 1.0)
			middle(at + Vector2(w / 2, 0), k, 20, UI.TEXT, Kit.bold)
			text(at + Vector2(136, 0), LIST[i][1], 22, UI.TEXT)
		if not Controls.pad:
			middle(Vector2(area.get_center().x, area.end.y - 56), "Or click where you'd like to go, and hold it down to keep walking.", 21, UI.DIM)
