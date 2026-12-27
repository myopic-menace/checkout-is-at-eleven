class_name Howto
extends Mini
## How a small game's played, on a card. It comes up once, before the first go anybody ever has at a game that needs more than its one line,
## and it's in the pause menu for all of them. The words are the game's own: see Mini.teach().

const WIDE := 760.0
const PX := 27
static var told := false # for the tests: as if they'd seen every one of them


func _init(lines: Array, opts := {}) -> void:
	super(opts)
	o["lines"] = lines.map(func(s: String) -> String: return Controls.words(s))
	page_only = true


## What the save remembers it by, so nobody's told twice.
static func key(lines: Array) -> String: return "how_%d" % hash(lines)


static func needed(m: Mini) -> bool:
	var l := m.teach()
	return not told and l.size() > 1 and not G.flags.has(key(l))


func auto() -> void: end(1.0)


func _input(e: InputEvent) -> void:
	if ended or not (pressed(e) or e.is_action_pressed("g_back") or e.is_action_pressed("g_pause")): return
	get_viewport().set_input_as_handled()
	Sound.play("pick", -10.0)
	end(1.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	var talls: Array = o.lines.map(func(s: String) -> float: return Kit.ui.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, WIDE - 124, PX).y)
	var tall: float = talls.reduce(func(a: float, b: float) -> float: return a + b, 0.0) + 22.0 * (talls.size() - 1) + 196.0
	fit(Vector2(WIDE + 40, tall + 40))
	var r := Rect2(size / 2 - Vector2(WIDE, tall) / 2, Vector2(WIDE, tall))
	draw_rect(r, Color("1a1022"))
	draw_rect(r, UI.LINE, false, 2.0)
	if noted != null: noted.append(["", r, self, Engine.get_process_frames()])
	middle(Vector2(size.x / 2, r.position.y + 66), "How to play", 46, UI.PINK, Kit.neon)
	var y := r.position.y + 128.0
	for i in talls.size():
		if talls.size() > 1: text(Vector2(r.position.x + 40, y), str(i + 1), PX, UI.AMBER, Kit.bold)
		para(Kit.ui, Vector2(r.position.x + (76 if talls.size() > 1 else 58), y), o.lines[i], HORIZONTAL_ALIGNMENT_LEFT, WIDE - 124, PX, -1, UI.TEXT)
		y += talls[i] + 22.0
	middle(Vector2(size.x / 2, r.end.y - 26), "%s  got it" % Controls.key("use"), 22, UI.DIM)
