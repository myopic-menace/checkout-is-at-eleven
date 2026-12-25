class_name Said
extends Mini
## A page for the pause menu: what's been said lately.

static var lines: Array: # [who, words, their colour], oldest first. The saved game keeps them
	get: return G.said


static func note(who: String, words: String, c: Color) -> void:
	G.said.append([who, words, c.to_html(false)])
	if G.said.size() > 140: G.said.pop_front()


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
				draw_string(Kit.bold, Vector2(r.position.x, y + 20), l[0], HORIZONTAL_ALIGNMENT_LEFT, 172, 20, Color(str(l[2])))
			para(Kit.ui, Vector2(r.position.x + 180, y + 20), l[1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 190, 22, -1, UI.TEXT)
	if tall > r.size.y: # where you are in it
		var k := r.size.y / tall
		draw_rect(Rect2(r.end.x + 2, r.position.y, 4, r.size.y), Color(1, 1, 1, 0.06))
		draw_rect(Rect2(r.end.x + 2, r.position.y + (r.size.y - r.size.y * k) * (1.0 - up / (tall - 400.0)), 4, r.size.y * k), UI.TEAL)
