extends "res://tests/old.gd"
## Nothing from one saved game may turn up in another. Each of the old ones is opened after two different others, and it has to be the
## same both times: who's there, what's there, what they've got on, the picture, the news, and everything the game keeps in its head.
## godot --headless --fixed-fps 60 --path game res://tests/leaks.tscn -- [--part=0/4]

## What's told apart by a number that's new every time, or put together again as soon as it's looked at: they're allowed to be different.
const OWN := ["story._pinned", "story.starts", "story.goes", "nights._first", "nights._dressed", "rounds._things", "rounds.chase", "loose._sig", "sandbox._for", "unlike._shown", "loose._mine", "cats._dream", "cats._day"]
const TOWN := ["town", "strays", "between", "loose", "sandbox", "unlike", "cats"] # what's in town stays as it was while you're in a dream, and nobody sees it
const SOME := 16 # frames to stand still for, before looking
var first := {}


func _ready() -> void:
	var part := [0, 1]
	for a in OS.get_cmdline_user_args(): if a.begins_with("--part="): part = [int(a.get_slice("=", 1).get_slice("/", 0)), int(a.get_slice("/", 1))]
	Record.path = "user://leaks-record.json"
	G.path = "user://leaks.json"
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for i in 20: await get_tree().process_frame
	var l := Array(DirAccess.get_files_at("res://tests/old")).filter(func(f: String) -> bool: return f.ends_with(".json"))
	l = l.filter(func(f: String) -> bool: return l.find(f) % int(part[1]) == int(part[0]))
	for f: String in l: first[f] = await _look(f)
	l.reverse()
	l.push_back(l.pop_front()) # or the last one would come after itself
	for f: String in l: _same(f, first[f], await _look(f))
	for f in DirAccess.get_files_at("user://"): if f.begins_with("leaks"): DirAccess.remove_absolute("user://" + f)
	print("LEAKS PASSED, %d of them" % l.size() if bad == 0 and not l.is_empty() else "LEAKS FAILED: %d" % bad)
	get_tree().quit(1 if bad > 0 or l.is_empty() else 0)


func _look(f: String) -> Dictionary:
	seed(7)
	var d := {}
	G.wipe()
	Record.all = {"v": 1}
	keep = func() -> void:
		for i in SOME: await get_tree().process_frame
		d.merge(_all())
	await _open("res://tests/old/" + f, f)
	return d


func _all() -> Dictionary:
	var d := {"place": G.place, "hour": snappedf(G.hour, 0.1), "goal": g.ui.goal_label.text, "you": _on(g.you), "zoom": roundi(g.stage.want_zoom), "watch": g.stage.watch == g.you or g.stage.watch == null,
		"tune": Sound._playing, "tips": G.tips, "flags": G.flags.keys(), "ride": g.riding != null, "push": g.push, "jump": g.jump, "steer": g.steer, "boost": g.boost, "aloft": g.aloft}
	for t: Node in g.ui.toasts.get_children(): d["news " + str(t.get_child(0).get_child(0).text if t.get_child(0).get_child_count() else "")] = true
	for q: Array in g.ui._later: d["news later " + q[0]] = true
	for id: String in g.place.things: d["thing " + id] = true
	for w: String in g.place.folk: if is_instance_valid(g.place.folk[w]): d["who " + w] = _on(g.place.folk[w])
	for c: Node in g.cart.get_children(): d["cart %s" % c.get_meta("kind", c.name if not "@" in c.name else "-")] = true
	for c: Node in g.place.get_children(): if c.has_meta("kind"): d["put %s" % c.get_meta("kind")] = d.get("put %s" % c.get_meta("kind"), 0) + 1
	var heads: Array = [g, g.story]
	for n: String in ["town", "days", "week", "later", "staff", "finale", "strays", "today", "fixup", "cabins", "nights", "regulars", "between", "manner", "cats", "nods", "rounds"]: heads.append(g.story.get(n))
	for q in g.story.rounds.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and g.story.rounds.get(q.name) is RefCounted: heads.append(g.story.rounds.get(q.name))
	if g.story.dream(): heads.append(g.story.dream())
	for o: Object in heads:
		if o == null or o.get_script() == null: continue
		var called: String = o.get_script().resource_path.get_file().get_basename()
		if called in TOWN and G.place != "town" or called == "chase": continue
		for q in o.get_property_list():
			if not q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: continue
			var v: Variant = o.get(q.name)
			var k := "%s.%s" % [called, q.name]
			if k in OWN: continue
			if v is bool or v is int or v is String: d[k] = v
			elif v is Array or v is Dictionary: d[k] = "holds %d" % v.size()
			elif v == null or v is Node and not is_instance_valid(v): d[k] = "nothing"
			elif v is Node: d[k] = "something"
	return d


func _on(p: Person) -> String:
	return "%s %s" % [p.pose, hash(str(p.look))]


func _same(f: String, a: Dictionary, b: Dictionary) -> void:
	var l := []
	for k: String in a: if str(a[k]) != str(b.get(k, "not there")): l.append("%s: %s, and then %s" % [k, a[k], b.get(k, "not there")])
	for k: String in b: if not a.has(k): l.append("%s: only then, %s" % [k, b[k]])
	if not l.is_empty(): bad += 1
	print("%s %s%s" % ["ok   " if l.is_empty() else "WRONG", f, "" if l.is_empty() else "\n      " + "\n      ".join(l)])
