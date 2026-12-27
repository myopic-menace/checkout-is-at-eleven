class_name Mini
extends Control
## The base of every small game and full screen page. `over` says it is finished, with how well it went.

signal over(score: float)
var t := 0.0
var o := {}
var ended := false
var area := Rect2()
var robot := false
var page_only := false # something to read, rather than something to win: it opens at once, and there is no skipping it
var fuss: Fuss # the bits that fly about. Nothing, for a page or for the robot
var framed := false # whether it's in a frame, with a line along the bottom
var _soon := 0.0 # till it starts
var _fits := 1.0


func _init(opts := {}) -> void:
	o = opts
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	begin()


func begin() -> void:
	pass


func end(score := 1.0, wait := 0.0) -> void:
	if ended:
		return
	ended = true
	if fuss and not robot and party()[0] != "" and score >= 0.6: fuss.done(score, party()[0], party()[1], framed and party().size() < 3)
	if wait > 0.0:
		await get_tree().create_timer(wait, false).timeout
	over.emit(score)


## A moment to see what's what. Nothing moves yet, and the press that ended the last sentence doesn't count.
func hold_on(secs: float) -> void:
	_soon = secs
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _enter_tree() -> void:
	if _soon > 0.0: set_process_input.call_deferred(false)


func _process(dt: float) -> void:
	area = Rect2(size / 2 - Vector2(440, 270), Vector2(880, 540))
	if _soon > 0.0:
		_soon -= dt
		if _soon <= 0.0:
			set_process_input(true)
			mouse_filter = Control.MOUSE_FILTER_STOP
		queue_redraw()
		return
	t += dt
	if robot and t > 0.4 and not ended:
		auto()
	step(dt)
	if not ended and o.has("need") and best_yet() < float(o.need): end(best_yet(), 1.0) # there's no winning that one, so nobody has to sit through the rest
	queue_redraw()


## Whether holding that way goes on down the list (see nudge.gd). Not in a game: there it means something else.
func carries(_way: String) -> bool: return false


func auto() -> void:
	end(1.0)


## What flies about at the end if it's gone well, and what color: ["feather", Color.WHITE]. See Fuss.pop() for what there is. With anything
## after that, nothing's said about it, for one that's got its own last word. None at all if it isn't that sort of a game.
func party() -> Array: return [""]


## How it's played, a line at a time, with {use} and {move} for the buttons. It's in the pause menu. If it takes more than one line to say, it's
## also shown before the first go anybody has at it (see howto.gd).
func teach() -> Array: return []


## Worse than this, and they're asked if they'd like another go. Only for one whose score says how well it went.
func poor() -> float: return 0.0


## Bits flying out of somewhere, and a word or two going up from it.
func puff(at: Vector2, c: Color, n := 10, what := "dot", fast := 260.0) -> void:
	if fuss and not robot: fuss.pop(at * _fits + size / 2 * (1.0 - _fits), c, n, what, fast)


func cry(at: Vector2, words: String, c := UI.TEAL) -> void:
	if fuss and not robot: fuss.up(at * _fits + size / 2 * (1.0 - _fits), words, c)


## The best it could still end up as, the way it's gone so far. The machine in the diner stops a go that's lost.
func best_yet() -> float: return 1.0


## Whether it's got its own way of being left, and says so. For the rest there's the back button, which stops and offers to skip it.
func own_way() -> bool: return page_only
func way_words() -> String: return "stop or skip" if not o.has("cabinet") else "that'll do"


func step(_dt: float) -> void:
	pass


func frame(title: String, hint: String) -> void:
	framed = true
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.62))
	draw_rect(area.grow(4), Color(0, 0, 0, 0.5))
	draw_rect(area, Color("1a1022"))
	draw_rect(area, UI.LINE, false, 2.0)
	if noted != null: noted.append(["", area, self, Engine.get_process_frames()])
	text(area.position + Vector2(24, 44), title, 38, UI.PINK, Kit.neon)
	middle(Vector2(area.get_center().x, area.end.y - 18), hint, 21, UI.TEXT.lerp(UI.DIM, clampf(t - 5.0, 0.0, 1.0))) # brighter while it's news


func text(at: Vector2, s: String, px: int, c: Color, f: Font = null) -> void:
	draw_string(f if f else Kit.ui, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
	if noted != null: jot(s, at, (f if f else Kit.ui).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, px)


func middle(at: Vector2, s: String, px: int, c: Color, f: Font = null) -> void:
	var ff := f if f else Kit.ui
	draw_string(ff, at - Vector2(ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)
	if noted != null: jot(s, at - Vector2(ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, 0), ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x, px)


## The same, with a dark edge to it, for words that are over a picture.
func stand_out(at: Vector2, s: String, px: int, c: Color, f: Font = null) -> void:
	var ff := f if f else Kit.ui
	draw_string_outline(ff, at - Vector2(ff.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, maxi(6, px / 5), Color(0.06, 0.03, 0.09, 0.85))
	middle(at, s, px, c, ff)


## And on a dark strip of its own, for somewhere too pale or too busy even for that.
func strip(at: Vector2, s: String, px: int, c: Color, f: Font = null) -> void:
	var w := (f if f else Kit.ui).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + 36
	draw_rect(Rect2(at.x - w / 2, at.y - px * 1.13, w, px * 1.58), Color(0.06, 0.03, 0.12, 0.8))
	middle(at, s, px, c, f)


## As many lines as it takes, `w` wide.
func para(f: Font, at: Vector2, s: String, how: HorizontalAlignment, w: float, px: int, most: int, c: Color) -> void:
	draw_multiline_string(f, at, s, how, w, px, most, c)
	if noted != null:
		var tall := f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, px).y
		if most > 0: tall = minf(tall, f.get_height(px) * most)
		jot(s, at, w if how != HORIZONTAL_ALIGNMENT_LEFT else f.get_multiline_string_size(s, how, w, px).x, px, tall - f.get_height(px))


## What's been written, and where on the screen, for tests/looks.gd to go over: [words, Rect2, page, when], and with no words, a box they're to stay in. Nobody else keeps it.
static var noted: Variant = null


func jot(s: String, at: Vector2, w: float, px: int, more := 0.0) -> void:
	if s.strip_edges() == "": return
	noted.append([s, Rect2(at.x * _fits + size.x / 2 * (1.0 - _fits), (at.y - px * 0.72) * _fits + size.y / 2 * (1.0 - _fits), w * _fits, (px * 0.78 + more) * _fits), self, Engine.get_process_frames()])


## Draws what comes next smaller, round the middle, if a page this big wouldn't fit. Bigger words leave less room.
func fit(want: Vector2) -> void:
	_fits = minf(1.0, minf(size.x / want.x, size.y / want.y))
	draw_set_transform(size / 2 * (1.0 - _fits), 0.0, Vector2(_fits, _fits))


## As big as that ends up on a page that didn't have to fit, for words to be read. Bigger words are bigger on those as well, then.
func legible(px: int) -> int: return roundi(px / _fits)


## Where the mouse is, on a page that had to fit.
func under(at: Vector2) -> Vector2: return (at - size / 2) / _fits + size / 2


func bar(at: Vector2, w: float, k: float, c: Color) -> void:
	draw_rect(Rect2(at, Vector2(w, 16)), Color(0, 0, 0, 0.8))
	draw_rect(Rect2(at + Vector2(2, 2), Vector2((w - 4) * clampf(k, 0, 1), 12)), c)
	draw_rect(Rect2(at, Vector2(w, 16)), UI.LINE, false, 1.0)


static func pressed(e: InputEvent) -> bool:
	return e.is_action_pressed("g_use") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)


## Leaning left or right: the stick or the keys, or holding the mouse button on that side of `from`, further out for more.
func leaning(from: float, wide := 120.0) -> float:
	var x := Controls.stick().x
	if absf(x) < 0.1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): x = clampf((get_local_mouse_position().x - from) / wide, -1.0, 1.0)
	return x


class Timing extends Mini:
	## A needle swings. Press in the green. `rounds` is a list of [words, width of the green, speed].
	var n := 0
	var pos := 0.0
	var hits := 0
	var said := ""
	var pause := 0.6
	var good := false
	var places: Array = []
	var again := false # he's had his second go this round
	var more := false # ...and this is it coming

	func teach() -> Array: return ["Press {use} while the %s in the green." % {"pan": "pan's", "type": "pointer's"}.get(o.get("set", ""), "needle is")]

	func party() -> Array: return ["star", Color("ffe08a")]
	func poor() -> float: return 0.4

	## The green. It's wider the second time round.
	func wide() -> float:
		return minf(0.6, float(o.rounds[n][1]) * Settings.by(1.7, 1.3) * (1.3 if again else 1.0))

	func begin() -> void:
		for r in o.rounds:
			places.append(randf_range(0.25, 0.75) if not o.has("middle") else 0.5)

	func step(dt: float) -> void:
		if ended:
			return
		if pause > 0.0:
			pause -= dt
			if pause <= 0.0 and said != "":
				if more: more = false
				else:
					again = false
					n += 1
				said = ""
				pos = 0.0
				if n >= o.rounds.size():
					n = o.rounds.size() - 1
					end(float(hits) / o.rounds.size(), 0.2)
			return
		pos = fmod(pos + dt * float(o.rounds[n][2]) * Settings.by(0.6, 0.82), 2.0)

	func at() -> float:
		return pos if pos < 1.0 else 2.0 - pos

	func _input(e: InputEvent) -> void:
		if ended or pause > 0.0 or not pressed(e):
			return
		get_viewport().set_input_as_handled()
		good = absf(at() - places[n]) < wide() / 2
		hits += 1 if good else 0
		if not good and not again: # everybody gets one more go at it
			again = true
			said = o.get("no", "OW.")
			pause = 1.0
			more = true
			Sound.play("bonk")
			return
		said = o.get("yes", "PERFECT.") if good else o.get("no", "OW.")
		pause = 1.1
		Sound.play("win" if good else "bonk")
		if good: puff(area.get_center() + Vector2(-340 + at() * 680, 0), UI.TEAL, 12, "star")

	func _draw() -> void:
		frame(o.title, "%s when the %s in the green." % [Controls.key("use"), {"pan": "pan's", "type": "pointer's"}.get(o.get("set", ""), "needle is")])
		var c := area.get_center()
		if o.has("set"): # somewhere real
			RealSets9.needle(self, Rect2(area.position + Vector2(2, 62), area.size - Vector2(4, 108)), -340 + at() * 680, (places[n] - 0.5) * 680, wide() * 680)
			strip(Vector2(c.x, area.position.y + 96), o.rounds[n][0], 25, UI.TEXT)
			for i in o.rounds.size(): draw_circle(Vector2(area.end.x - 34 - (o.rounds.size() - 1 - i) * 34, area.position.y + 32), 10, UI.TEAL if i < hits else Color("2a2e30"))
			if said != "": stand_out(Vector2(c.x, c.y + 4), said, 46, UI.TEAL if good else Color("ff6a5a"), Kit.title)
			return
		middle(Vector2(c.x, area.position.y + 110), o.rounds[n][0], 28, UI.TEXT)
		var r := Rect2(c.x - 340, c.y - 26, 680, 64)
		draw_rect(r, Color("0a0c0d"))
		var w: float = wide()
		draw_rect(Rect2(r.position + Vector2((places[n] - w / 2) * 680, 0), Vector2(w * 680, 64)), Color(0.3, 0.8, 0.5, 0.75))
		draw_rect(r, UI.LINE, false, 2)
		draw_rect(Rect2(r.position + Vector2(at() * 680 - 4, -10), Vector2(8, 84)), UI.AMBER)
		for i in o.rounds.size():
			draw_circle(Vector2(c.x + (i - (o.rounds.size() - 1) / 2.0) * 34, c.y + 84), 10, UI.TEAL if i < hits else Color("2a2e30"))
		if said != "":
			middle(Vector2(c.x, c.y + 150), said, 38, UI.TEAL if good else Color("ff6a5a"), Kit.title)


class Menu extends Mini:
	## `rows` is a list of [label, what to do, whether left and right change it, a few words about it]. The last two can be left out.
	## With a 2 there, holding left or right goes on changing it. That's for things there are a lot of, like loudness.
	## A label may be a Callable, for rows that show a value.
	var at_ := 0
	var rows: Array = []
	var head := ""
	var sub := ""
	var left := false
	var on_back := Callable()
	var shade := 0.62

	func begin() -> void:
		rows = o.rows
		head = o.get("head", "")
		sub = o.get("sub", "")
		left = o.get("left", false)
		on_back = o.get("back", Callable())
		shade = o.get("shade", 0.62)
		at_ = o.get("at", 0)

	func auto() -> void:
		if o.has("auto"): go(o.auto, 1)

	func carries(way: String) -> bool: return way in ["up", "down"] or turns(at_) and rows[at_][0] is Callable and "%" in String(rows[at_][0].call())

	func turns(i: int) -> bool:
		return rows[i].size() > 2 and int(rows[i][2]) == 1

	func row_rect(i: int) -> Rect2:
		var h := minf(46.0, (size.y - 210.0) / rows.size())
		var top := size.y / 2 - rows.size() * h / 2 + (35 if not left else 110)
		return Rect2(90 if left else size.x / 2 - 230, top + i * h, 460, h - 5)

	func _input(e: InputEvent) -> void:
		if ended or not is_visible_in_tree() or get_index() != get_parent().get_child_count() - 1:
			return
		if e.is_action_pressed("g_down"):
			at_ = Nudge.along(at_, 1, rows.size())
			Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_up"):
			at_ = Nudge.along(at_, -1, rows.size())
			Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_use"):
			get_viewport().set_input_as_handled()
			go(at_, 1)
		elif e.is_action_pressed("g_right") and turns(at_):
			go(at_, 1)
		elif e.is_action_pressed("g_left") and turns(at_):
			go(at_, -1)
		elif (e.is_action_pressed("g_back") or e.is_action_pressed("g_pause")) and on_back.is_valid():
			get_viewport().set_input_as_handled()
			Sound.play("pick", -10.0)
			on_back.call()
		elif e is InputEventMouseMotion:
			for i in rows.size():
				if row_rect(i).has_point(e.position):
					at_ = i
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in rows.size():
				if row_rect(i).has_point(e.position):
					get_viewport().set_input_as_handled()
					go(i, -1 if turns(i) and absf(e.position.x - row_rect(i).end.x + 48) < 14.0 else 1) # on the < it goes down
					break

	func go(i: int, way: int) -> void:
		Sound.play("pick", -8.0)
		if turns(i):
			rows[i][1].call(way)
		else:
			rows[i][1].call()

	func _draw() -> void:
		if shade > 0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, shade))
		if get_index() != get_parent().get_child_count() - 1: return # something's on top of it
		var top := row_rect(0).position
		if head != "" and not left: # something dark to stand on, or a neon sign behind it wins
			var wide := maxf(560.0, maxf(Kit.neon.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x, Kit.ui.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x) + 70)
			for r: Array in rows:
				if r.size() > 3 and r[3] is String: wide = maxf(wide, Kit.ui.get_string_size(r[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 60)
			var tall := row_rect(rows.size() - 1).end.y + (52 if rows.any(func(r: Array) -> bool: return r.size() > 3) else 26)
			var back := Rect2(size.x / 2 - wide / 2, maxf(4.0, top.y - 112), wide, 0)
			back.end.y = minf(size.y - 4, tall)
			draw_rect(back, Color("1a1022", 0.94))
			draw_rect(back, UI.LINE, false, 2)
		if head != "":
			if left:
				text(top + Vector2(0, -34), head, 30, UI.TEAL, Kit.bold)
			else:
				middle(Vector2(size.x / 2, top.y - 52), head, 52, UI.PINK, Kit.neon)
				middle(Vector2(size.x / 2, top.y - 18), sub, 22, UI.DIM)
		for i in rows.size():
			var r := row_rect(i)
			var on := i == at_
			draw_rect(r, Color(1.0, 0.5, 0.66, 0.22) if on else Color(0.085, 0.055, 0.12, 0.85))
			draw_rect(r, UI.TEAL if on else UI.LINE, false, 1.0)
			var s: String = rows[i][0].call() if rows[i][0] is Callable else rows[i][0]
			text(r.position + Vector2(18, r.size.y / 2 + 8), s, 24, UI.TEXT if on else UI.DIM)
			if turns(i):
				text(r.position + Vector2(r.size.x - 54, r.size.y / 2 + 8), "<  >", 24, UI.TEAL if on else UI.DIM)
		about(row_rect(rows.size() - 1).end.y + 33)

	## The words under the list, about whichever row it's on.
	func about(y: float) -> void:
		if rows[at_].size() > 3: middle(Vector2(size.x / 2, y), about_words(), 22, UI.AMBER)

	func about_words() -> String: return rows[at_][3].call() if rows[at_][3] is Callable else rows[at_][3]


## Who made it, and what with.
class Credits extends Mini:
	const LINES := [["Made by", "Myopic Menace, with Claude"], ["Paintings", "ChatGPT, who has never seen a motel either"], ["Lettering", "Yellowtail, Barlow, Bowlby One, Kalam and VT323"], ["Engine", "Godot, which is free, and so are its licenses: they're in licenses.txt"],
		["Thanks to", "Everybody who's ever left the towels in one heap"], ["Also thanks to", "You. That's a very well made bed."]]
	var line := ""

	func _init(opts := {}) -> void:
		super(opts)
		page_only = true

	func begin() -> void:
		var all: Array = Facts.ANY
		line = all[randi() % all.size()]

	func _input(e: InputEvent) -> void:
		if ended or get_index() != get_parent().get_child_count() - 1: return
		if not (pressed(e) or e.is_action_pressed("g_back") or e.is_action_pressed("g_pause")): return
		get_viewport().set_input_as_handled()
		Sound.play("pick", -10.0)
		ended = true
		o.back.call()

	func _draw() -> void:
		frame("Who made it", "")
		draw_rect(area.grow(-2), Color("1a1022"), false, 4)
		for i in LINES.size():
			var y := area.position.y + 112 + i * 52
			text(Vector2(area.position.x + 40, y), LINES[i][0], 22, UI.AMBER, Kit.bold)
			text(Vector2(area.position.x + 220, y), LINES[i][1], 22, UI.TEXT)
		para(Kit.ui, Vector2(area.get_center().x - 390, area.end.y - 84), line, HORIZONTAL_ALIGNMENT_CENTER, 780, 20, 2, UI.TEAL)
