extends Node
## Reads every page the way an eye does: nothing off the edge, nothing on top of anything else, nothing sticking out of its box.
## Every page, every tab and row it can be turned to, at a Steam Deck's shape and a few computers', with ordinary words and bigger ones.
## godot --headless --fixed-fps 60 --path game res://tests/looks.tscn -- [--only=page] [--shape=0]

const SHAPES := [Vector2(1280, 800), Vector2(1422, 800), Vector2(1280, 960), Vector2(1911, 800)] # Deck, most monitors, an old square one, a very wide one
const Reader := preload("res://tests/reader.gd")
var g: Game
var look: Node
var bad := {}
var seen := 0
var pages := {} # how much was read off each


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	G.path = "user://looks.json"
	Record.path = "user://looks-record.json"
	Record.all = {"v": 1, "met": {}}
	look = load("res://tests/look.gd").new() # it knows how to open things
	add_child(look)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	g = load("res://main.tscn").instantiate()
	add_child(g)
	await _frames(20)
	_dress()
	G.save()
	g._from_title(true)
	for i in 200:
		await _frames(1)
		if g.ui.talk.visible: g.ui.advanced.emit()
	var only := ""
	var shapes := SHAPES
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): only = a.get_slice("=", 1)
		if a.begins_with("--shape="): shapes = [SHAPES[int(a.get_slice("=", 1))]]
	for shape: Vector2 in shapes:
		for big in [false, true]:
			Settings.big = big
			Settings.huge = big
			g.ui._sizes()
			var to := (shape / (1.12 if big else 1.0)).floor()
			g.ui.hush()
			g.ui.set_anchors_preset(Control.PRESET_TOP_LEFT)
			g.ui.size = to
			for what: String in LIST:
				if only != "" and what != only: continue
				await _page(what, "%dx%d%s" % [shape.x, shape.y, " bigger words" if big else ""])
			if only == "" or only == "goals": await _goals("%dx%d%s" % [shape.x, shape.y, " bigger words" if big else ""])
	for k: String in LIST: if (only == "" or only == k) and pages.get(k, 0) == 0: _wrong(k, "nothing was read off it", "")
	for f in DirAccess.get_files_at("user://"): if f.begins_with("looks"): DirAccess.remove_absolute("user://" + f)
	print("LOOKS PASSED, %d words read" % seen if bad.is_empty() else "LOOKS FAILED: %d" % bad.size())
	get_tree().quit(mini(bad.size(), 1))


const LIST := ["dime_far", "dime_all", "title", "title2", "saved", "naming", "pause", "settings", "buttons", "credits", "maker", "said", "remind", "bag0", "bag1", "bag2", "bag3", "card", "board", "motel", "field", "calendar",
	"bed", "bed_lumps", "bed_shake", "bed_chase", "bed_pair", "bed_all", "bed_quick", "bed_sweep", "bed_roll", "carry", "pies", "tugs", "beam", "letters", "stoke", "theory_water", "theory_pillow", "theory_chair", "ease", "ease_face", "tone", "hush", "hush_guests", "horn", "tucked", "lull", "shaft", "shaft_calls", "shaft_top", "buzz", "wobbly", "choir", "stack", "swing", "pairs", "basket", "chop", "balance", "balance_town", "stars", "calls", "another", "sled", "wheel", "spot", "list", "paint", "dive", "rush", "guests", "other", "strings", "catalogue", "cabinet", "far", "show", "globe", "globe2", "tweezers", "tweezers2", "tweezers3", "slide", "slide2", "shake", "shake2", "shake3", "spell", "spell2", "cards", "cards2", "cards3", "roll", "roll2", "cocoa", "cocoa2", "arrivals", "moved", "stop", "stop2", "stop3", "rock", "rock2", "rock3", "stamp", "stamp2", "tangle", "tangle2", "dig", "dig2", "putt", "putt2", "putt3"]


## Somebody who's been at it for months: long names, full shelves, everything open.
func _dress() -> void:
	G.looks = Maker.usual()
	G.called = "Wilhelmina Mmm" # as long as it lets you
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.flags.merge({"nine": true, "twelve": true, "fifteen": true, "fixed": {}, "regulars": {}, "visitors": {}, "cats": {}, "choices": {}, "rested": 88, "sandbox": Sandbox.start(1), "sand_hello": 1}, true)
	for k: String in Fixup.JOBS: G.flags.fixed[k] = true
	for k: String in Stories.ALL: G.flags.regulars[k] = Stories.ALL[k].ch.size()
	for k: String in Visitors.ALL: G.flags.visitors[k] = 3
	for k: String in Cats.ALL: G.flags.cats[k] = 2
	for k: String in Strays.ALL: G.flags.choices[k] = ["keep", 1]
	G.tips = 1234.75
	G.step_id = "rest"
	G.day = 104
	G.seconds = 360000.0
	G.keeps = Keeps.ALL.keys()
	for k: String in g.story.dreams: Record.all.met[k] = 1
	g.story.rounds.hand(g)
	for i in 16:
		var q := g.story.rounds.day.deal(OneDay.date_of(OneDay.number(OneDay.today()) - i)).duplicate()
		q.merge({"best": 1540 + i * 23, "towels": 1 + i % 3, "goes": 12}, true)
		Record.box("days")[OneDay.date_of(OneDay.number(OneDay.today()) - i)] = q


func _frames(n: int) -> void:
	for i in n: await get_tree().process_frame


func _page(what: String, how: String) -> void:
	for c in g.ui.over.get_children(): c.free()
	g.busy = 0
	g.playing = true
	get_tree().paused = false
	match what:
		"title", "title2":
			for i in 8: DirAccess.remove_absolute(Slots.file(i))
			if what == "title2": _slots()
			g.title()
		"saved", "naming":
			_slots()
			g._over(Slots.new({"game": g}))
			if what == "naming":
				await _frames(2)
				g.ui.over.add_child(Slots.Naming.new({"slot": 1, "page": g.ui.over.get_child(-1)}))
		"calendar": g.story.rounds.day.calendar()
		_: await look._open(g, what)
	await _frames(3)
	if g.ui.over.get_child_count() == 0: return _wrong(what, "it never opened", how)
	var p: Mini = g.ui.over.get_child(-1)
	p.robot = false
	if p is Mini.Credits: # whichever line it picks
		for q: String in Facts.ANY: if q.length() > p.line.length(): p.line = q
	for i in 26: # everywhere it can be turned to, without choosing anything
		if not is_instance_valid(p) or p.ended or g.ui.over.get_child_count() == 0 or g.ui.over.get_child(-1) != p: break
		p.t = maxf(p.t, 3.0)
		p._soon = 0.0
		Mini.noted = []
		p.queue_redraw()
		await _frames(1) # just the one drawing of it
		var l: Array = Mini.noted
		Mini.noted = null
		_read(what, l, p, how)
		_press("g_down" if i % 9 != 8 else "g_right" if not (p is Mini.Menu) else "g_down", p)
		if what.begins_with("bag") and i % 3 == 2: _press("g_right", p)
	if is_instance_valid(p) and not p.ended and (p.page_only or p is Mini.Menu and p.on_back.is_valid()): # and there's a way out
		for i in 2: # a postcard's put down first
			if is_instance_valid(p) and not p.ended: _press("g_back", p)
			await _frames(1)
		if is_instance_valid(p) and not p.is_queued_for_deletion() and not p.ended and p.get_parent() == g.ui.over: _wrong(what, "there's no way back from it", how)
	for c in g.ui.over.get_children(): c.free()


func _slots() -> void:
	for i in 8: Slots.write(i, {"step_id": "rest", "called": G.called, "label": "Mmmmmmmmmm", "day": 104, "seconds": 360000.0, "flags": {"rested": 88, "sandbox": {}} if i % 2 else {}, "when": int(Time.get_unix_time_from_system()) - i * 90000})


func _press(what: String, p: Mini) -> void:
	var e := InputEventAction.new()
	e.action = what
	e.pressed = true
	if is_instance_valid(p) and p.has_method("_input"): p._input(e)


func _read(what: String, l: Array, p: Mini, how: String) -> void:
	seen += l.size()
	pages[what] = pages.get(what, 0) + l.size()
	for q: Array in Reader.page(l, p): _wrong(what, q[0], how, q[1])
	if p is Works.Guests: # everybody's got to fit on the board
		for i in p.all().size(): if not Rect2(p.size / 2 - Vector2(575, 230), Vector2(1150, 510)).encloses(p.cell(i)): _wrong(what, "card %d is off the board" % (i + 1), how, p.cell(i))


## What's to be done, top left, for every step there is, and it mustn't reach the clock or run into what's said.
func _goals(how: String) -> void:
	for c in g.ui.over.get_children(): c.free()
	var all := g.story.steps.duplicate()
	for d: Chapter in g.story.nights.dreams.values(): all.append_array(d.steps())
	for st: Dictionary in all:
		if not st.has("goal"): continue
		g.ui.goal(st.goal, st.get("sub", ""))
		await _frames(1)
		seen += 1
		if g.ui.goal_box.get_combined_minimum_size().y > (210.0 if not Settings.huge else 250.0): _wrong("goals", "\"%s\" takes up half the screen" % st.goal, how)
		if g.ui.goal_box.get_combined_minimum_size().x > (384.0 if not Settings.huge else 440.0): _wrong("goals", "\"%s\" is wider than its box" % st.goal, how)


func _wrong(what: String, why: String, how: String, r := Rect2()) -> void:
	var k := what + why.left(90)
	if bad.has(k): return
	bad[k] = true
	print("WRONG %s: %s (%s) %s" % [what, why, how, r])
