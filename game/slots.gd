class_name Slots
extends Mini
## Saved games, eight of them side by side. The first is save.json, which is the only one there used to be, and it's just
## as it was. The others are save2.json and on. Whichever was played last is the one that's carried on with.
## This is the page they're on, too.

const MANY := 8
static var base := "" # the first one's file

var game: Game
var at := 0
var all: Array = [] # what's in each, or nothing


static func file(i: int) -> String: return base if i == 0 else base.trim_suffix(".json") + "%d.json" % (i + 1)


## What's in one, if anything is.
static func read(i: int) -> Dictionary:
	var was := G.path
	G.path = file(i)
	var d := G.saved()
	G.path = was
	return d


static func when(i: int, d: Dictionary) -> int: # one from before they were stamped goes by its file
	return int(d.get("when", 0)) if d.has("when") else int(FileAccess.get_modified_time(file(i)))


static func empty() -> int:
	for i in MANY: if read(i).is_empty(): return i
	return -1


## Points at whichever was played last. Anything that was put to one side in the old way gets a place of its own, once.
static func open() -> void:
	if base == "": base = G.path
	var aside := base + ".old"
	if FileAccess.file_exists(aside):
		var j := JSON.new()
		var to := empty()
		if j.parse(FileAccess.get_file_as_string(aside)) != OK or not j.data is Dictionary or not j.data.has("step_id"): DirAccess.rename_absolute(aside, aside + ".gone")
		elif to >= 0:
			j.data["when"] = 1 if not read(0).is_empty() else int(Time.get_unix_time_from_system())
			if write(to, j.data): DirAccess.rename_absolute(aside, aside + ".kept")
	for i in MANY: _motel(i)
	var best := 0
	var last := -1
	for i in MANY:
		var d := read(i)
		if not d.is_empty() and not d.get("flags", {}).has("sandbox") and when(i, d) > last:
			last = when(i, d)
			best = i
	G.path = file(best)


## There was a way of playing without the story once, "Just the motel". A game of that can't be carried on with any more, so it gives
## its place back. Nothing's deleted: it's still there, under a name of its own.
static func _motel(i: int) -> void:
	var d := read(i)
	if not d.get("flags", {}).has("sandbox"): return
	Record.look(d)
	var n := 1
	while [".bak", ".new", ""].any(func(end: String) -> bool: return FileAccess.file_exists(_kept(n) + end)): n += 1
	for end: String in [".bak", ".new", ""]: # the real one last, or an older one would turn up in its place
		if FileAccess.file_exists(file(i) + end): DirAccess.rename_absolute(file(i) + end, _kept(n) + end)


static func _kept(n: int) -> String: return base.trim_suffix(".json") + "-just-the-motel-%d.json" % n


static func write(i: int, d: Dictionary) -> bool: return Disk.put(file(i), d)


## It isn't wiped off the disk, only put where the game won't look: file.gone.
static func away(i: int) -> bool:
	var d := read(i)
	return d.is_empty() or Disk.away(file(i), d)


## When there's no room left, or it isn't allowed. Nothing's lost by it.
static func sorry(g: Game, what: String) -> void:
	Sound.play("bad")
	g.ui.over.add_child(Mini.Menu.new({"head": "That didn't work", "sub": what + " The disk may be full. Nothing's been lost.", "rows": [["All right", g.close_top]], "back": g.close_top, "shade": 0.8}))


static func label(d: Dictionary) -> String:
	return d.label if String(d.get("label", "")) != "" else String(d.get("called", "You"))


static func ago(t_: int) -> String:
	var zone := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var n := (int(Time.get_unix_time_from_system()) + zone) / 86400 - (t_ + zone) / 86400
	return "today" if n <= 0 else "yesterday" if n == 1 else "%d days ago" % n if n < 400 else "a long time ago"


# ---------------------------------------------------------------- the page

func begin() -> void:
	game = o.game
	look()
	for i in MANY: if file(i) == G.path: at = i


func look() -> void:
	all = []
	for i in MANY: all.append(read(i))


func box() -> Rect2: return Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))
func cell(i: int) -> Rect2: return Rect2(box().position + Vector2(24 + (i % 2) * 540, 84 + i / 2 * 122), Vector2(532, 114))


func carries(_way: String) -> bool: return true


func _input(e: InputEvent) -> void:
	if ended or get_index() != get_parent().get_child_count() - 1: return
	var was := at
	var v := get_viewport()
	if e.is_action_pressed("g_back") or e.is_action_pressed("g_pause"):
		Sound.play("pick", -10.0)
		ended = true
		_out()
	elif (e.is_action_pressed("g_right") or e.is_action_pressed("g_left")) and not Nudge.again: at = at ^ 1
	elif e.is_action_pressed("g_down"): at = Nudge.along(at / 2, 1, MANY / 2) * 2 + at % 2
	elif e.is_action_pressed("g_up"): at = Nudge.along(at / 2, -1, MANY / 2) * 2 + at % 2
	elif e is InputEventMouseMotion:
		for i in MANY: if cell(i).has_point(e.position): at = i
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if cell(at).has_point(e.position): choose()
	elif e.is_action_pressed("g_use"): choose()
	else: return
	if at != was: Sound.play("tick", -14.0)
	v.set_input_as_handled()


func _out() -> void:
	for c in game.ui.over.get_children(): c.queue_free()
	game.title()


func choose() -> void:
	Sound.play("pick", -8.0)
	var i := at
	if all[i].is_empty():
		G.path = file(i)
		game._from_title(false)
		return
	var rows := [["Play it", func() -> void: G.path = file(i); game._from_title(true)],
		["Name it", func() -> void: game.close_top(); game.ui.over.add_child(Naming.new({"slot": i, "page": self}))],
		["Make a copy", _copy.bind(i), 0, "It goes in the next empty place." if empty() >= 0 else "There's no room for one."],
		["Delete it", _delete.bind(i)], ["Never mind", game.close_top]]
	game.ui.over.add_child(Mini.Menu.new({"head": label(all[i]), "sub": Game._how_far(all[i]), "rows": rows, "back": game.close_top, "shade": 0.8}))


func _copy(i: int) -> void:
	var to := empty()
	if to < 0:
		Sound.play("bad")
		return
	var d: Dictionary = all[i].duplicate(true)
	d["label"] = (label(d).left(8) + " 2").left(10)
	d["when"] = when(i, all[i]) - 1
	var ok := write(to, d)
	game.close_top()
	look()
	if ok: at = to
	else: sorry(game, "It couldn't be copied.")


func _delete(i: int) -> void:
	game.close_top()
	game.ui.over.add_child(Mini.Menu.new({"head": "Delete %s?" % label(all[i]), "sub": "The other saved games stay as they are.", "rows": [["Delete it", func() -> void:
		var ok := away(i)
		game.close_top()
		look()
		if ok: Sound.play("paper")
		else: sorry(game, "It couldn't be deleted.")], ["Keep it", game.close_top]], "back": game.close_top, "at": 1, "shade": 0.8}))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.72))
	var a := box()
	draw_rect(a, Color("1a1022"))
	draw_rect(a, UI.LINE, false, 2)
	text(a.position + Vector2(28, 54), "Saved games", 38, UI.PINK, Kit.neon)
	var last := -1
	var newest := -1
	for i in MANY:
		if not all[i].is_empty() and when(i, all[i]) > last:
			last = when(i, all[i])
			newest = i
	for i in MANY:
		var c := cell(i)
		var d: Dictionary = all[i]
		draw_rect(c, Color(1.0, 0.3, 0.42, 0.35) if i == at else Color(1, 1, 1, 0.05 if not d.is_empty() else 0.02))
		if i == at: draw_rect(c, UI.PINK, false, 2)
		text(c.position + Vector2(18, 40), str(i + 1), 26, UI.DIM, Kit.bold)
		if d.is_empty():
			text(c.position + Vector2(58, 65), "Empty" if i != at else "Start a new one here", 24, Color(UI.DIM, 0.6) if i != at else UI.TEXT)
			continue
		text(c.position + Vector2(58, 40), label(d), 28, UI.AMBER if i == newest else UI.TEXT, Kit.bold)
		var far := Game._how_far(d)
		var px := 21
		while px > 16 and Kit.ui.get_string_size(far, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > c.size.x - 70: px -= 1
		text(c.position + Vector2(58, 70), far, px, UI.TEXT)
		text(c.position + Vector2(58, 97), "Played %s" % ago(when(i, d)) + (", and carries on" if i == newest else ""), 20, UI.DIM)


## A name of ten letters, with nothing but a controller. Or typed.
class Naming extends Mini:
	const LETTERS := " ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'!?.-&"
	const LONG := 10
	var name_: Array = []
	var at := 0

	var _no := 0.0 # how much longer it's to be said that there's nothing there
	var _held := 0.0 # how long a letter's been being flicked through

	## A saved game's name; or anybody's, with "was" and "then", which is given it.
	func begin() -> void:
		var was: String = (o.was if o.has("was") else Slots.label(o.page.all[o.slot])).left(LONG)
		for i in LONG: name_.append(was[i] if i < was.length() else " ")
		at = 0 if o.has("fresh") else mini(was.length(), LONG - 1)
		if o.has("fresh"): name_.fill(" ")

	func words() -> String: return "".join(name_).strip_edges()

	## Held up or down, the letters run on.
	func step(dt: float) -> void:
		_no = maxf(0.0, _no - dt)
		var way := int(Input.is_action_pressed("g_up")) - int(Input.is_action_pressed("g_down"))
		_held = _held + dt if way != 0 else 0.0
		if _held > 0.4:
			_held -= 0.075
			turn(way)

	func cell(i: int) -> Rect2: return Rect2(size.x / 2 - 325 + i * 65, size.y / 2 - 40, 58, 74)

	func _input(e: InputEvent) -> void:
		if ended: return
		var v := get_viewport() # it may be gone by the end of this
		if e is InputEventKey and e.pressed:
			if e.keycode == KEY_BACKSPACE:
				rub()
			elif e.unicode > 32 and LETTERS.contains(char(e.unicode)) or e.keycode == KEY_SPACE:
				name_[at] = char(e.unicode) if e.keycode != KEY_SPACE else " "
				at = mini(at + 1, LONG - 1)
			elif e.keycode == KEY_LEFT: at = maxi(at - 1, 0)
			elif e.keycode == KEY_RIGHT: at = mini(at + 1, LONG - 1)
			elif e.keycode == KEY_UP: turn(1)
			elif e.keycode == KEY_DOWN: turn(-1)
			elif e.keycode in [KEY_ENTER, KEY_KP_ENTER]: done()
			elif e.keycode == KEY_ESCAPE: out()
			else: return
		elif e is InputEventMouseButton and e.pressed:
			for i in LONG: if cell(i).has_point(e.position): at = i
			if e.button_index == MOUSE_BUTTON_WHEEL_UP: turn(1)
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: turn(-1)
			elif e.button_index == MOUSE_BUTTON_LEFT and done_at().has_point(e.position): done()
		elif e is InputEventKey: return
		elif e.is_action_pressed("g_up"): turn(1)
		elif e.is_action_pressed("g_down"): turn(-1)
		elif e.is_action_pressed("g_right"): at = mini(at + 1, LONG - 1)
		elif e.is_action_pressed("g_left"): at = maxi(at - 1, 0)
		elif e.is_action_pressed("g_use") or e.is_action_pressed("g_pause"): done()
		elif e.is_action_pressed("g_tool"): rub()
		elif e.is_action_pressed("g_back"): out()
		else: return
		v.set_input_as_handled()

	func turn(by: int) -> void:
		var k := LETTERS.find(name_[at])
		if k <= 0 and at > 0 and name_[at - 1] != " ": k = 0 if by < 0 else LETTERS.find("a") - 1 # small ones come first after another letter
		name_[at] = LETTERS[posmod(k + by, LETTERS.length())]
		Sound.play("tick", -14.0)

	func done_at() -> Rect2: return Rect2(size.x / 2 - 130, size.y / 2 + 90, 260, 50)

	func rub() -> void:
		if name_[at] == " " and at > 0: at -= 1
		name_[at] = " "
		Sound.play("tick", -14.0, 0.7)

	func done() -> void:
		if words() == "":
			if o.has("then"): # nothing spelled: they keep the name they had
				out()
				return
			_no = 1.6
			Sound.play("bonk", -10.0)
			return
		if o.has("then"):
			if o.then.is_valid(): o.then.call(words()) # whoever asked may have gone
			Sound.play("item")
			out()
			return
		var d: Dictionary = o.page.all[o.slot].duplicate(true)
		d["label"] = words()
		if not d.has("when"): d["when"] = Slots.when(o.slot, d)
		var ok := Slots.write(o.slot, d)
		o.page.look()
		var g: Game = o.page.game
		out()
		if ok: Sound.play("item")
		else: Slots.sorry(g, "The name wouldn't stick.")

	func out() -> void:
		ended = true
		if o.has("then"): queue_free()
		else: o.page.game.close_top()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.95))
		middle(Vector2(size.x / 2, size.y / 2 - 110), o.get("head", "What's it called?"), 46, UI.PINK, Kit.neon)
		for i in LONG:
			var c := cell(i)
			c.position.x += sin(t * 50.0) * 6.0 * maxf(0.0, _no - 1.2)
			draw_rect(c, Color(1.0, 0.3, 0.42, 0.45) if i == at else Color(1, 1, 1, 0.07))
			middle(c.get_center() + Vector2(0, 14), name_[i], 42, UI.TEXT, Kit.bold)
			if i == at:
				middle(c.get_center() + Vector2(0, -46), "+", 24, UI.DIM)
				middle(c.get_center() + Vector2(0, 60), "-", 24, UI.DIM)
		draw_rect(done_at(), Color(1.0, 0.3, 0.42, 0.85))
		middle(done_at().get_center() + Vector2(0, 9), "%s   That's it" % ("Enter" if not Controls.pad else Controls.key("use")), 25, Color.WHITE, Kit.bold)
		var how := "Type it. Enter: done     Esc: leave it" if not Controls.pad else "%s: up and down for the letter, across for the next.    %s rubs one out    %s leaves it as it was" % [Controls.key("move"), Controls.key("tool"), Controls.key("back")]
		if _no > 0.0: how = "It wants a letter in it. Any will do."
		middle(Vector2(size.x / 2, size.y / 2 + 190), how, 21, UI.DIM if _no <= 0.0 else UI.AMBER)
