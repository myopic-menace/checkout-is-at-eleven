class_name UI
extends Control
## Panels, words and buttons over the world, in the colours of the motel after dark.

signal advanced
signal picked(i: int)

const BACK := Color(0.085, 0.055, 0.12, 0.92)
const LINE := Color(0.62, 0.45, 0.52, 0.7)
const TEXT := Color("f4ead6")
const DIM := Color("b09cab")
const TEAL := Color("7be8d8")
const PINK := Color("ff7fa8")
const AMBER := Color("ffc864")

var figures := Figures.new()
var talk: PanelContainer
var talk_name: Label
var talk_text: Label
var talk_more: Label
var choices: VBoxContainer
var goal_box: PanelContainer
var goal_label: Label
var goal_sub: Label
var prompt: PanelContainer
var prompt_label: Label
var prompt_keys: Array[Label] = [] # the buttons on it, in their own color, or it's "A  A blanket"
var prompt_tool: Label
var tool_box: PanelContainer # what's in hand, from the cart
var tool_label: Label
var toasts: VBoxContainer
var black: ColorRect
var card: VBoxContainer
var card_big: Label
var card_small: Label
var view: TextureRect # something to look at on the way
var view_dim: TextureRect
var hints: Label
var clock: Label
var saved := 0.0 # it's just been written down: how much longer to say so
var _saved: Label
var leave: Label # the way out of a small game
var over: Control # minigames and full screens live here
var barks: Array = []
var _shown := 0.0
var _full := true
var _choice := 0
var _held := 0.0 # how long the button's been down while somebody talks
var _asking := false
var _arrow: Control
var speed := 46.0
var _breath := 0.0 # a stop at the end of a sentence
var _asked := 9.0 # seconds since the question was put
var _options: Array = []
var extra: Array = [] # and for a side job, where that is
var target: Variant = null # where the goal is, on screen
var next: Variant = null # and where to go first, in a dream with more than one floor
var stage: Stage
var today_box: PanelContainer
var _today := 0.0 # how much longer it's up


static func box(c := BACK, line := LINE, pad := 12, edge := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = line
	s.set_border_width_all(edge)
	s.set_content_margin_all(pad)
	s.shadow_color = Color(0, 0, 0, 0.4)
	s.shadow_size = 6
	s.set_corner_radius_all(9)
	s.corner_detail = 3
	return s


static func words(t: String, px := 22, c := TEXT, f: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f if f else Kit.ui)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func panel(c := BACK, line := LINE, pad := 12) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c, line, pad))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE # a click goes on through to the ground behind
	return p


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _place(c: Control, a: Array, o: Array) -> void:
	add_child(c)
	c.anchor_left = a[0]; c.anchor_top = a[1]; c.anchor_right = a[2]; c.anchor_bottom = a[3]
	c.offset_left = o[0]; c.offset_top = o[1]; c.offset_right = o[2]; c.offset_bottom = o[3]


func _ready() -> void:
	add_child(figures)
	_arrow = Control.new()
	_arrow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.draw.connect(_draw_arrow)
	add_child(_arrow)
	# goal, top left
	goal_box = panel(Color(0.085, 0.055, 0.12, 0.78))
	_place(goal_box, [0, 0, 0, 0], [20, 18, 400, 0])
	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 0)
	goal_box.add_child(gv)
	goal_label = words("", 22, TEXT, Kit.bold)
	goal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal_label.custom_minimum_size.x = 356
	goal_sub = words("", 19, Color("d0c0c8"))
	goal_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gv.add_child(goal_label)
	gv.add_child(goal_sub)
	goal_box.visible = false
	# the clock, top right
	clock = words("", 28, AMBER, Kit.pc)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.1, 0.92))
	clock.add_theme_constant_override("outline_size", 9)
	_place(clock, [1, 0, 1, 0], [-300, 14, -22, 46])
	_saved = words("Saved", 19, DIM)
	_saved.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_saved.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.1, 0.92))
	_saved.add_theme_constant_override("outline_size", 7)
	_saved.modulate.a = 0.0
	_place(_saved, [1, 0, 1, 0], [-300, 46, -24, 74])
	today_box = panel(Color(0.085, 0.055, 0.12, 0.78))
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	today_box.add_child(tv)
	today_box.modulate.a = 0.0
	today_box.visible = false
	add_child(today_box)
	hints = words("", 20, AMBER)
	hints.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hints.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9)) # it's often over a sunny pavement
	hints.add_theme_constant_override("outline_size", 9)
	_place(hints, [0, 1, 1, 1], [0, -112, 0, -78])
	prompt = panel(Color(0.06, 0.035, 0.09, 0.9), Color(0.48, 0.91, 0.85, 0.35), 4)
	(prompt.get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(1)
	for side: Side in [SIDE_LEFT, SIDE_RIGHT]: prompt.get_theme_stylebox("panel").set_content_margin(side, 9)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	prompt.add_child(row)
	prompt_keys = [words("", 17), words("", 17)]
	for l in prompt_keys: l.add_theme_color_override("font_color", AMBER)
	prompt_label = words("", 17)
	prompt_tool = words("", 17)
	for l: Label in [prompt_keys[0], prompt_label, prompt_keys[1], prompt_tool]: row.add_child(l)
	add_child(prompt)
	prompt.visible = false
	tool_box = panel(Color(0.085, 0.055, 0.12, 0.82), LINE, 5)
	(tool_box.get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(1)
	for side: Side in [SIDE_LEFT, SIDE_RIGHT]: tool_box.get_theme_stylebox("panel").set_content_margin(side, 11)
	_place(tool_box, [1, 1, 1, 1], [-20, -54, -20, -20])
	tool_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tool_label = words("", 18)
	tool_box.add_child(tool_label)
	tool_box.visible = false
	toasts = VBoxContainer.new()
	toasts.alignment = BoxContainer.ALIGNMENT_END
	toasts.add_theme_constant_override("separation", 6)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(toasts, [0, 1, 0, 1], [20, -420, 440, -60])
	toasts.grow_vertical = Control.GROW_DIRECTION_BEGIN
	over = Control.new()
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(over)
	leave = words("", 19, TEXT) # on top of a small game, down in the corner
	leave.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	leave.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.1, 0.92))
	leave.add_theme_constant_override("outline_size", 7)
	_place(leave, [1, 1, 1, 1], [-300, -38, -22, -10])
	black = ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	view = TextureRect.new()
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.modulate.a = 0.0
	add_child(view)
	view_dim = TextureRect.new() # so the words can be read
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.42, 0.72, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0.72), Color(0, 0, 0, 0.88)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 4
	gt.height = 256
	gt.fill_to = Vector2(0, 1)
	view_dim.texture = gt
	view_dim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	view_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(view_dim)
	_make_talk()
	card = VBoxContainer.new()
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_small = words("", 26, AMBER, Kit.bold)
	card_small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_big = words("", 74, PINK, Kit.neon)
	card_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_big.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(card_small)
	card.add_child(card_big)
	card.modulate.a = 0
	add_child(card)
	for c: Control in find_children("*", "Control", true, false): c.mouse_filter = Control.MOUSE_FILTER_IGNORE # the answers mind their own, later on
	_sizes()
	Settings.changed.connect(_sizes)


## The things said and wanted, at whatever size they've picked. The rest of "bigger words" is the whole picture's.
func _sizes() -> void:
	for q: Array in [[goal_label, 22], [goal_sub, 19], [hints, 20], [prompt_label, 17], [prompt_tool, 17], [prompt_keys[0], 17], [prompt_keys[1], 17], [tool_label, 18], [talk_name, 24], [talk_text, 27], [talk_more, 19]]:
		q[0].add_theme_font_size_override("font_size", px(q[1]))
	goal_label.custom_minimum_size.x = 356 if not Settings.huge else 410
	goal(goal_label.text, _goal_words)


static func px(of: int) -> int: return of if not Settings.huge else roundi(of * 1.2)


func _make_talk() -> void:
	talk = panel(Color(0.085, 0.055, 0.12, 0.94), LINE, 0)
	_place(talk, [0.5, 1, 0.5, 1], [-450, -206, 450, -44])
	talk.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var m := MarginContainer.new()
	for k: String in ["margin_left", "margin_right"]:
		m.add_theme_constant_override(k, 22)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 12)
	talk.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	talk_name = words("", 24, TEAL, Kit.bold)
	v.add_child(talk_name)
	talk_text = words("", 27)
	talk_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	talk_text.custom_minimum_size.x = 852
	talk_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(talk_text)
	choices = VBoxContainer.new()
	choices.add_theme_constant_override("separation", 3)
	v.add_child(choices)
	talk_more = words("", 19, DIM)
	talk_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	talk_more.draw.connect(_draw_more)
	v.add_child(talk_more)
	talk.visible = false


# ---------------------------------------------------------------- talking

const PACE := [30.0, 46.0, 80.0, 100000.0] # letters a second, by Settings.reading


func say(who: String, text: String, alias := "") -> void:
	speed = PACE[Settings.reading]
	_breath = 0.0
	talk.visible = true
	var aloud := alias != "*" # or it's only been noticed
	talk_name.text = "" if not aloud else alias if alias != "" else Cast.called(who)
	talk_name.visible = aloud
	talk_text.add_theme_color_override("font_color", TEXT if aloud else Color("e6cfae"))
	talk_name.add_theme_color_override("font_color", Cast.ink(who))
	talk_text.text = text
	Said.note(talk_name.text, text, Cast.ink(who))
	talk_text.visible_characters = 0
	_shown = 0.0
	_full = false
	for c in choices.get_children():
		c.queue_free()
	talk_more.text = ""
	talk_more.visible = true
	talk_more.queue_redraw()


func finish_line() -> void:
	_full = true
	talk_text.visible_characters = -1
	if not _asking:
		talk_more.text = _next_words()
		talk_more.queue_redraw()


func _next_words() -> String:
	if _asking: return ""
	var so_far := Said.lines.size() # which button's soon learned, and after that there's only a small mark
	if so_far > 12 and so_far < 60 and not G.did("told_hurry"): return "Hold %s to hurry" % Controls.key("use")
	return "%s  next" % Controls.key("use") if so_far <= 6 else ""


## They've finished, and there's more.
func _draw_more() -> void:
	if _asking or not _full or talk_more.text != "": return
	var at := Vector2(talk_more.size.x - 10, talk_more.size.y - 12)
	talk_more.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -5), at + Vector2(7, -5), at + Vector2(0, 5)]), DIM)


func line_done() -> bool:
	return _full


var _out := -1 # what B says, if it says anything


func ask(options: Array, out := -1, first := 0) -> void:
	_asking = true
	_out = out
	_asked = 0.0
	_options = options
	talk.visible = true
	finish_line()
	talk_more.visible = false
	_choice = first
	for c in choices.get_children():
		c.queue_free()
	for i in options.size():
		var b := Button.new()
		b.text = str(options[i])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", px(24))
		b.mouse_entered.connect(func() -> void: _choice = i; _mark())
		b.pressed.connect(func() -> void: if not _too_soon(): _pick(i))
		choices.add_child(b)
	_mark.call_deferred()


func _mark() -> void:
	var i := 0
	for b in choices.get_children():
		if b.is_queued_for_deletion() or not b is Button:
			continue
		var on := i == _choice
		var s := box(Color(0.48, 0.91, 0.85, 0.16) if on else Color(1, 1, 1, 0.04), TEAL if on else Color(1, 1, 1, 0.08), 6)
		s.content_margin_left = 14
		s.shadow_size = 0
		for k: String in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(k, s)
		b.add_theme_color_override("font_color", TEXT if on else DIM)
		b.add_theme_color_override("font_hover_color", TEXT)
		i += 1


## Still pressing through what they said. That's not an answer, however many times it's done.
func _too_soon() -> bool:
	if _asked >= 0.35: return false
	_asked = 0.0 # and still at it, so it starts waiting again
	return true


func _pick(i: int) -> void:
	if not _asking:
		return
	if i >= 0 and i < _options.size(): Said.note("", "> " + str(_options[i]), DIM)
	_asking = false
	Sound.play("pick", -8.0)
	for c in choices.get_children():
		c.queue_free()
	picked.emit(i)


## Everything's stopped for a page. It goes in front of the dark between two places, and nobody talks over it. See _process for the way back.
func stand_back() -> void:
	over.z_index = 10
	talk.modulate.a = 0.0


func hush() -> void:
	talk.visible = false
	_asking = false


func handle(e: InputEvent) -> bool:
	if not talk.visible:
		if card.modulate.a > 0.4 and (e.is_action_pressed("g_use") or (e is InputEventMouseButton and e.pressed)): # they've read it
			for t: Tween in _showing: if t.is_valid(): t.set_speed_scale(7.0)
			return true
		return false
	if _asking:
		var n := 0
		for b in choices.get_children():
			if not b.is_queued_for_deletion():
				n += 1
		if n == 0:
			return true
		if e.is_action_pressed("g_down"):
			_choice = Nudge.along(_choice, 1, n)
			Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_up"):
			_choice = Nudge.along(_choice, -1, n)
			Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_use"):
			if not _too_soon(): _pick(_choice)
			return true
		elif e.is_action_pressed("g_back") and _out != -1:
			if not _too_soon(): _pick(_out)
			return true
		elif e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode < KEY_1 + n:
			if not _too_soon(): _pick(e.keycode - KEY_1)
			return true
		_mark()
		return true
	if e.is_action_pressed("g_use") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		if not _full:
			finish_line()
		else:
			advanced.emit()
	return true


## The button held down, and everybody gets on with it, as far as the next question.
func _hurry(dt: float) -> void:
	_held = _held + dt if talk.visible and not _asking and Input.is_action_pressed("g_use") else 0.0
	if _held < 0.7: return
	_held -= 0.1
	Game.me.knows("hurry")
	if not _full: finish_line()
	else: advanced.emit()


# ---------------------------------------------------------------- the small things

## What's to be done goes out of the way while you're walking, and it's back as soon as you stop, or it changes.
func out_of_the_way(walking: bool, dt: float) -> void:
	_goal_new = maxf(0.0, _goal_new - dt)
	_strode = _strode + dt if walking else 0.0
	var want := 1.0 if _strode > 0.5 and _goal_new == 0.0 else 0.0
	if _faded == want: return
	_faded = move_toward(_faded, want, dt * (2.0 if want > 0.0 else 4.5))
	goal_box.modulate.a = 1.0 - _faded


var _faded := 0.0
var _strode := 0.0
var _goal_new := 0.0 # how long it's still to be left up, so that it can be read


func goal(text: String, sub := "") -> void:
	if text != goal_label.text or sub != _goal_words: _goal_new = 4.0
	goal_box.visible = text != ""
	goal_label.text = text
	_goal_words = sub
	goal_sub.text = Controls.words(sub)
	goal_sub.visible = sub != ""
	goal_box.size = Vector2.ZERO
	goal_box.set_deferred("size", Vector2.ZERO)


var _goal_words := "" # with the buttons still to be filled in
var _was_on := 0


## He's put the keyboard down, or picked it up.
func _buttons() -> void:
	var now := Controls.now()
	if _was_on == now: return
	_was_on = now
	goal_sub.text = Controls.words(_goal_words)
	if talk_more.text != "": talk_more.text = _next_words()


var _settle := 0.0
var _later: Array = [] # news there's no room for yet


## The day's card, under the clock: `rows` is [what it says, whether it's done]. It's only up for a bit, and it waits while somebody's talking.
func show_today(head: String, rows: Array) -> void:
	if rows.is_empty(): return
	var v: VBoxContainer = today_box.get_child(0)
	for c in v.get_children(): c.free()
	v.add_child(words(head, px(22), AMBER, Kit.bold))
	for q: Array in rows:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var dot := Control.new()
		dot.custom_minimum_size = Vector2(16, 24)
		dot.draw.connect(func() -> void: dot.draw_circle(Vector2(8, 14), 6.0, TEAL if q[1] else PINK))
		h.add_child(dot)
		var l := words(q[0], px(20), DIM if q[1] else TEXT)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = px(230)
		h.add_child(l)
		v.add_child(h)
	_today = 7.0
	today_box.size = Vector2.ZERO


func _tick_today(dt: float) -> void:
	var clear_ := not talk.visible and over.get_child_count() == 0 and black.color.a < 0.3 and card.modulate.a < 0.1 and view.modulate.a < 0.1
	if clear_: _today = maxf(0.0, _today - dt)
	today_box.modulate.a = move_toward(today_box.modulate.a, 1.0 if clear_ and _today > 0.0 else 0.0, dt * 4.0)
	today_box.visible = today_box.modulate.a > 0.0
	if today_box.size.y > today_box.get_combined_minimum_size().y: today_box.size.y = 0
	today_box.position = Vector2(size.x - 22 - today_box.size.x, 80)


## News, bottom left. A few at a time: the rest wait for theirs.
func toast(text: String, small := "", c := TEAL) -> void:
	_later.append([text, small, c])
	Said.note("News", text + (("" if text[-1] in ".!?" else ".") + " " + small if small != "" else ""), c)
	if over.get_child_count() == 0: _next_news()


## Somebody else's game: nobody's to hear in one what they've got in the other.
func no_news() -> void:
	_later.clear()
	for c in toasts.get_children(): c.free()


func _next_news() -> void:
	if toasts.get_child_count() == 0: _most = 3
	while not _later.is_empty() and toasts.get_child_count() < mini(_most, 2 if talk.visible else 3):
		_show_news.callv(_later.pop_front())


var _most := 3 # how many there's been room for
## When it's all being held up by something, there may not be room for the lot under what's to be done. The newest goes back to wait.
func _cram(top: float) -> void:
	if toasts.get_child_count() < 2 or not goal_box.visible or top > goal_box.get_rect().end.y + 8.0: return
	var c: Control = toasts.get_child(-1)
	_later.push_front(c.get_meta("news"))
	toasts.remove_child(c)
	c.queue_free()
	_most = toasts.get_child_count()


func _show_news(text: String, small: String, c: Color) -> void:
	var p := panel(Color(0.085, 0.055, 0.12, 0.88), c, 9)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	v.add_child(words(text, px(22), c, Kit.bold))
	if small != "":
		var s := words(small, px(19), TEXT)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.custom_minimum_size.x = 380
		v.add_child(s)
	p.set_meta("news", [text, small, c])
	toasts.add_child(p)
	p.modulate.a = 0
	var t := p.create_tween()
	t.tween_property(p, "modulate:a", 1.0, 0.2)
	t.tween_interval((2.6 + small.length() * 0.045) * linger())
	t.tween_property(p, "modulate:a", 0.0, 0.5)
	t.tween_callback(p.queue_free)


## Words over somebody's head, the way it is done when nobody else is listening.
func bark(who: Node3D, text: String, c := TEXT, lift := 2.05) -> void:
	for b: Array in barks:
		if b[0] == who:
			b[1].queue_free()
	barks = barks.filter(func(b: Array) -> bool: return b[0] != who)
	var l := words(text, px(23), c)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	l.add_theme_constant_override("outline_size", 7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(420.0, 40.0 + text.length() * 11.0)
	add_child(l)
	move_child(l, 1)
	barks.append([who, l, (1.6 + text.length() * 0.062) * linger(), lift])


## How long what nobody presses a button for stays up. Unhurried is for all of it, not only for talks.
static func linger() -> float: return 1.6 if Settings.reading == 0 else 1.0


func quiet() -> void:
	_today = 0.0
	for b: Array in barks:
		b[1].queue_free()
	barks.clear()


func fade(to: float, secs := 0.5, c := Color.BLACK) -> void:
	black.color = Color(c, black.color.a)
	var t := create_tween()
	t.tween_property(black, "color:a", to, secs)
	await t.finished


var _showing: Array[Tween] = [] # what a press hurries along


## A few words on black, or under a painting.
func title(small: String, big: String, secs := 2.6, over_ : Texture2D = null) -> void:
	_showing = []
	card_small.text = small
	card_big.text = big
	card.alignment = BoxContainer.ALIGNMENT_END if over_ else BoxContainer.ALIGNMENT_CENTER
	card.offset_bottom = -70.0 if over_ else 0.0
	if over_:
		look_at_view(over_, secs + 1.0)
	var t := create_tween()
	_showing.append(t)
	t.tween_property(card, "modulate:a", 1.0, 0.5)
	t.tween_interval(secs)
	t.tween_property(card, "modulate:a", 0.0, 0.5)
	await t.finished


## Shows a painting for a moment, drifting a little, on top of the black.
func look_at_view(pic: Texture2D, secs: float) -> void:
	view.texture = pic
	view.pivot_offset = size / 2
	view.scale = Vector2.ONE * 1.06
	var drift := create_tween() # by itself, or everything after it waits for it
	_showing.append(drift)
	drift.tween_property(view, "scale", Vector2.ONE, secs)
	var t := create_tween()
	_showing.append(t)
	t.tween_property(view, "modulate:a", 1.0, 0.35)
	t.tween_interval(maxf(0.0, secs - 0.35 - 0.4))
	t.tween_property(view, "modulate:a", 0.0, 0.4)
	await t.finished
	view.texture = null


## A painting that stays up while something's told over it, on nights when there's nothing else to look at. Nothing takes it down again.
func behind(pic: Texture2D) -> void:
	if pic:
		view.texture = pic
		view.scale = Vector2.ONE
	var t := create_tween()
	t.tween_property(view, "modulate:a", 1.0 if pic else 0.0, 0.5)
	await t.finished
	if pic == null: view.texture = null


func _process(dt: float) -> void:
	if over.z_index > 0 and not get_tree().paused:
		over.z_index = 0
		talk.modulate.a = 1.0
	_buttons()
	_asked += dt
	saved = maxf(0.0, saved - dt)
	_saved.modulate.a = minf(1.0, saved * 2.0)
	leave.text = "%s  %s" % [Controls.key("back"), Game.me.game_on.way_words()] if Game.me and Game.me.way_out() else ""
	if leave.text != "": # there to begin with, and again if it's all taking a while
		var on := Game.me.game_on.t
		leave.modulate.a = clampf(7.0 - on, 0.0, 1.0) if on < 40.0 else clampf(on - 40.0, 0.0, 1.0)
	_hurry(dt)
	if talk.visible and not _full:
		_breath -= dt
		if _breath <= 0.0:
			var was := int(_shown)
			_shown += dt * speed
			var s := talk_text.text
			for i in range(was, mini(int(_shown), s.length() - 1)): # people breathe
				if s[i] in ".!?,:" and s[i + 1] == " " and Settings.reading < 3:
					_shown = i + 1.0
					_breath = (0.09 if s[i] in ",:" else 0.2) * 46.0 / speed
					break
			talk_text.visible_characters = int(_shown)
		if _shown >= talk_text.text.length():
			finish_line()
	for b: Array in barks.duplicate():
		b[2] -= dt
		var l: Label = b[1]
		if b[2] <= 0.0 or not is_instance_valid(b[0]):
			l.queue_free()
			barks.erase(b)
			continue
		l.visible = (b[0] as Node3D).is_visible_in_tree()
		l.modulate.a = clampf(b[2] * 3.0, 0.0, 1.0)
		var p := stage.to_screen((b[0] as Node3D).global_position + Vector3(0, b[3], 0))
		l.reset_size()
		l.position = Vector2(clampf(p.x - l.size.x / 2, 8, size.x - l.size.x - 8), clampf(p.y - l.size.y, 8, size.y - l.size.y - 8)).round()
		clear_of(l, barks.slice(0, barks.find(b)))
	var under := over.get_child_count() > 0 # news waits till it can be seen
	toasts.process_mode = Node.PROCESS_MODE_DISABLED if under else Node.PROCESS_MODE_INHERIT
	if not _later.is_empty() and not under: _next_news()
	if goal_box.visible and goal_box.size.y > goal_box.get_combined_minimum_size().y:
		goal_box.size.y = 0
	var low := -60.0
	if talk.visible: low = minf(low, talk.global_position.y - size.y - 14.0)
	elif hints.text != "" and hints.is_visible_in_tree() and size.x / 2 - Kit.ui.get_string_size(hints.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x / 2 < 450.0: low = hints.offset_top - 8.0 # there's something being said along there
	var news := Vector2.ZERO # how big it all is
	for c: Control in toasts.get_children(): news = Vector2(maxf(news.x, c.size.x), news.y + c.size.y + 6.0)
	var over_it := false # and it keeps off whatever there is to press, down in that corner
	if prompt.visible and news.y > 0.0:
		var b := prompt.get_rect().grow(6.0)
		over_it = b.intersects(Rect2(toasts.position.x, size.y + toasts.offset_bottom - news.y, news.x, news.y))
		if b.intersects(Rect2(toasts.position.x, size.y + low - news.y, news.x, news.y)): low = b.position.y - size.y
	_cram(size.y + low - news.y)
	_settle = _settle + dt if low > toasts.offset_bottom else 0.0 # up at once, but not down again in the gap between one line and the next
	if _settle == 0.0 or _settle > 0.4 or over_it: toasts.offset_bottom = move_toward(toasts.offset_bottom, low, dt * 2600.0)
	toasts.offset_top = toasts.offset_bottom - 360.0
	_tick_today(dt)
	_arrow.queue_redraw()


## Out from under what's to be done, the clock and what's in hand, wherever somebody's standing. What's said keeps off the button too.
## Two people talking at once go one over the other: `before` is who was there first.
func clear_of(c: Control, before := []) -> void:
	var l: Array[Rect2] = []
	for b: Array in before: if b[1].visible: l.append(b[1].get_rect())
	if goal_box.visible: l.append(goal_box.get_rect())
	if today_box.visible: l.append(today_box.get_rect())
	if clock.text != "":
		var w := clock.get_theme_font("font").get_string_size(clock.text, HORIZONTAL_ALIGNMENT_LEFT, -1, clock.get_theme_font_size("font_size")).x
		l.append(Rect2(clock.get_rect().end.x - w, clock.position.y, w, clock.size.y))
	if tool_box.visible: l.append(tool_box.get_rect())
	if hints.text != "" and hints.is_visible_in_tree():
		var w := hints.get_theme_font("font").get_string_size(hints.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hints.get_theme_font_size("font_size")).x
		l.append(Rect2(size.x / 2 - w / 2, hints.position.y, w, hints.size.y))
	if c != prompt and prompt.visible: l.append(prompt.get_rect())
	var way := 0.0 # once it's gone up or down it keeps going, or it'd be sent back and forth between two of them
	for i in 8:
		var hit := false
		for q in l:
			if not Rect2(c.position, c.size).intersects(q.grow(2.0)): continue
			hit = true
			if way == 0.0: way = 1.0 if q.position.y - c.size.y - 4.0 < 8.0 else -1.0
			c.position.y = roundf(q.end.y + 4.0) if way > 0.0 else roundf(q.position.y - c.size.y - 4.0)
		if way < 0.0 and c.position.y < 8.0: # it's run out of screen going up, so it goes under all of it
			way = 1.0
			hit = true
			c.position.y = 8.0
		if not hit: return


func _draw_arrow() -> void:
	if talk.visible or over.get_child_count() > 0 or size.x < 200.0 or size.y < 200.0:
		return
	if not arrowed(): return
	for at: Vector3 in extra: _point(at, PINK)
	if target != null and goal_box.visible: _point(target, AMBER)


## Whether there's an arrow. Some would sooner go by the map, and where there's no map there's an arrow whatever they said.
static func arrowed() -> bool: return Settings.arrow or G.place != "town"


## Straight at it, from where you are, whatever's in between.
func _point(at: Vector3, col: Color) -> void:
	var p := stage.to_screen(at)
	var r := Rect2(Vector2(70, 90), size - Vector2(140, 170))
	var t := Time.get_ticks_msec() / 1000.0
	if r.has_point(p) and not (goal_box.visible and goal_box.get_rect().grow(16.0).has_point(p - Vector2(0, 14))):
		var y := p.y - 14 + sin(t * 4.0) * 5.0
		var tri := PackedVector2Array([Vector2(p.x - 11, y - 14), Vector2(p.x + 11, y - 14), Vector2(p.x, y)])
		_arrow.draw_colored_polygon(tri, col)
		_arrow.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(0, 0, 0, 0.8), 2.0)
	else:
		var c := stage.to_screen(Game.me.you.position + Vector3(0, 0.7, 0)).clamp(r.position + Vector2(20, 20), r.end - Vector2(20, 20))
		var d := (p - c).normalized()
		var k := minf((r.end.x - c.x if d.x > 0.0 else c.x - r.position.x) / maxf(absf(d.x), 0.001), (r.end.y - c.y if d.y > 0.0 else c.y - r.position.y) / maxf(absf(d.y), 0.001))
		var q := c + d * k + d * sin(t * 4.0) * 4.0
		for c_: Control in [today_box, goal_box]: if c_.visible and c_.get_rect().grow(22.0).has_point(q): q.y = c_.get_rect().end.y + 26.0
		var s := d.orthogonal() * 15
		var tri := PackedVector2Array([q - d * 13 + s, q - d * 13 - s, q + d * 13])
		_arrow.draw_colored_polygon(tri, col)
		_arrow.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(0, 0, 0, 0.8), 2.0)
