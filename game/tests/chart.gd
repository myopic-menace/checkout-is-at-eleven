extends "res://tests/robot.gd"
## When everything turns up, in about the minutes it'd be for a person: walking at a person's pace, reading what's said, and a while for
## every small game. It does the story and whatever the pink arrows are on, mends what there's money for, looks in on one cabin a day, and hands back what it finds.
## godot --headless --path game --fixed-fps 30 -- --robot --chart [--plain] [--rounds=days after the story] [--from=step]
## --plain is somebody who only follows the yellow arrow. tools/chart.py reads what it writes.

const RUN := 5.0 # a second, and the most anybody covers
const READ := 17.0 # letters a second
const GAME := 30.0 # seconds at a small game
const PAGE := 8.0 # and at a page that only wants looking at

var plain := false
var keen := 1.0 # how much of what's going it stops for: --keen=0.5 leaves half of it till another day
var secs := 0.0
var _at := Vector3.INF
var _in := ""
var _known := {}
var _goes := {} # job: how many times it's been tried
var _cabin := "" # the last day it stayed in one


func _ready() -> void:
	plain = "--plain" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--keen="): keen = float(a.get_slice("=", 1))
	super()
	g.ui.over.child_entered_tree.connect(func(m: Node) -> void:
		if not m is Mini: return
		secs += PAGE if m.page_only else GAME
		var of: String = m.get_script().resource_path.get_file().get_basename()
		var name_: String = str(m.o.get("head", "")) if m.get("o") is Dictionary else ""
		mark("page" if m.page_only else "game", "%s: %s" % [of, name_]))


func mark(kind: String, what: String) -> void: print("EV|%.2f|%d|%.1f|%s|%s|%s|%s" % [secs / 60.0, G.day + int(G.flags.get("rested", 0)), G.hour, G.step_id, G.place, kind, what.replace("\n", " ")])


func heard(who: String, text: String) -> void:
	secs += 0.7 + text.length() / READ
	await super(who, text)


func choose(options: Array) -> int:
	secs += 3.0
	for i in options.size(): if String(options[i]).left(8) in ["Not just", "Not now.", "Not yet.", "In a min"]: return 0 # it's up for anything
	return super(options)


## Anything that wasn't so a moment ago.
func _new(kind: String, what: String) -> void:
	if _known.has(kind + what): return
	_known[kind + what] = true
	mark(kind, what)


func _watch() -> void:
	if g.you and g.playing:
		if _in == G.place and _at != Vector3.INF and _at.distance_to(g.you.position) < 1.5: secs += _at.distance_to(g.you.position) / RUN
		_at = g.you.position
		_in = G.place
	if not g.story.running: return
	_new("step", G.step_id + ("" if G.step_id.left(2) not in ["r_", "o_", "v_"] else str(G.flags.get("rested", 0)) + G.place))
	if Engine.get_process_frames() % 10 != 0: return
	var fl := G.flags
	for k: String in fl.get("favors", {}): _new("side", "%s %d of %d" % [k, int(fl.favors[k].n), g.story.favors.of(k).steps.size()])
	for k: String in fl.get("fixed", {}): _new("mended", k)
	for k: String in fl.get("cabins", {}): _new("cabin", "%s %d" % [k, int(fl.cabins[k])])
	for k: String in fl.get("regulars", {}): _new("regular", "%s %d" % [k, int(fl.regulars[k])])
	for k: String in fl.get("visitors", {}): _new("visitor", "%s %d" % [k, int(fl.visitors[k])])
	if fl.get("night", "") != "": _new("chapter", fl.night)
	if fl.has("trouble"): _new("trouble", "%s %s" % [fl.trouble.k, "done" if fl.trouble.done else "up"])
	if fl.has("tales"): _new("tale", str(int(fl.tales)))
	for k: String in fl.keys(): if k.begins_with("back_") or k.begins_with("said_") and G.day < 16: _new("done", k)
	if G.place == "town" and g.busy == 0:
		for q: Dictionary in g.story.town.jobs(): _new("offer", "%s: %s" % [q.id, q.goal])
		for q: Array in g.story.favors.notes(): _new("wait", str(q[0]))


func _process(dt: float) -> void:
	_watch()
	super(dt)


## Before the story's next thing: whatever there's an arrow on. Never the same thing for ever.
func _extra() -> bool:
	for id: String in g.place.things.keys():
		if (id.begins_with("lost_") or id.begins_with("soap_") or id.begins_with("sock_") or id.begins_with("w_")) and g.place.things[id].at.distance_to(g.you.position) < 12.0 and _may(id, 60) and _gets_to(id): return _go(id)
	if plain or G.place != "town" or not g.story.fixup.quiet() or G.step_id.left(2) in ["o_", "x_"]: return false
	var day := str(G.day + int(G.flags.get("rested", 0)))
	var hid := []
	for q: Favor in g.story.favors.going(): if q.hidden() and not q.waiting(): hid += q.left() # it has to be worked out, and it is
	for id: String in g.story.town.errands() + g.story.between.errands() + hid:
		if (hash(day + id) % 100) < keen * 100.0 and g.place.things.has(id) and g.story.usable(id) and _may("%s %s %s %s" % [id, day, G.step_id, G.flags.get("favors", {}).hash()], 100) and _gets_to(id): return _go(id)
	var f := g.story.fixup
	if G.day >= 4 and not G.did("walts_list") and g.place.things.has("@Walt") and _may("list" + day, 100): return _go("@Walt")
	if G.did("walts_list") and f.next() != "":
		secs += 12.0
		_mend(f.next())
		return true
	if f.did("cabin1") and _cabin != day and G.hour < 18.5:
		for id: String in g.story.cabins.doors():
			if g.story.cabins.visits(g.story.cabins.here(id).key) < 3 and _gets_to(id):
				if g._in_reach(id) < 90.0: _cabin = day
				return _go(id)
	if f.did("fire") and g.story.favors.dark() and not f._once("fire") and g.place.things.has("fire") and _may("fire" + day, 100): return _go("fire")
	return false


func _go(id: String) -> bool:
	if g._in_reach(id) < 90.0: secs += 1.0
	_use(id, "", true)
	return true


func _may(key: String, most: int) -> bool:
	_goes[key] = _goes.get(key, 0) + 1
	if _goes[key] == 100: mark("again", key.left(60)) # it's asked for, and it doesn't come to anything
	return _goes[key] <= most * 5


func _gets_to(id: String) -> bool:
	if aim == id: return true
	var way := g.place.path(g.you.position, g.place.things[id].at)
	return not way.is_empty() and way[-1].distance_to(g.place.things[id].at * Vector3(1, 0, 1)) <= g.place.things[id].reach + 0.3


func _mend(id: String) -> void:
	set_process(false)
	await g.story.fixup.mend(id)
	set_process(true)
