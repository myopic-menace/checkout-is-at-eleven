extends Node
## Every row of the title, each picked in a game that's only just been opened, before anybody's played. Nothing on that page may need
## something that's only there once you have. And the line that asks for a new button has to fit its page.
## godot --headless --fixed-fps 60 --path game res://tests/fresh.tscn

const SAVE := "res://tests/old/0.9.5-r-rest.json" # it's been to the end, so there's a row for everything
var bad := 0
var said := []


class Ears extends Logger:
	var who: Node
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _e: bool, kind: int, _b: Array[ScriptBacktrace]) -> void:
		if kind == ERROR_TYPE_SCRIPT: who.said.append("%s:%d %s %s" % [file, line, code, why])


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "WRONG ") + what)
	if not ok: bad += 1


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var ears := Ears.new()
	ears.who = self
	OS.add_logger(ears)
	var rows := await _names()
	check(rows.size() == 9 and "Dream of the day" in rows and "Do it all again" in rows, "every row there can be is on the title: %s" % [rows])
	for r: String in rows: if r != "Leave": await _pick(r)
	await _asking()
	OS.remove_logger(ears)
	_forget()
	print("FRESH PASSED" if bad == 0 else "FRESH FAILED: %d" % bad)
	get_tree().quit(bad)


func _forget() -> void: for f in DirAccess.get_files_at("user://"): if f.begins_with("fresh"): DirAccess.remove_absolute("user://" + f)


## The game, the way it is a moment after it's been started.
func _open() -> Game:
	_forget()
	G.wipe()
	Slots.base = ""
	G.path = "user://fresh.json"
	Disk.put(G.path, JSON.parse_string(FileAccess.get_file_as_string(SAVE)))
	Record.path = "user://fresh-record.json"
	Record.all = {"v": 1, "met": {"dream_breakfast": 1, "dream_dog": 1}}
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	while _page(g) is not Game.TitlePage: await get_tree().process_frame
	return g


func _page(g: Game) -> Node:
	var l := g.ui.over.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion()) if g.ui else []
	return l[-1] if not l.is_empty() else null


func _shut(g: Game) -> void:
	get_tree().paused = false
	g.queue_free()
	for i in 3: await get_tree().process_frame


func _names() -> Array:
	var g := await _open()
	var l: Array = _page(g).rows.map(func(q: Array) -> String: return str(q[0]))
	await _shut(g)
	return l


func _pick(row: String) -> void:
	var g := await _open()
	var m := _page(g) as Mini.Menu
	said.clear()
	for i in m.rows.size(): if str(m.rows[i][0]) == row: m.go(i, 1)
	for i in 90: await get_tree().process_frame
	check((g.playing or _page(g) != null and _page(g) is not Game.TitlePage) and said.is_empty(), "\"%s\" does something, first thing%s" % [row, "" if said.is_empty() else ": " + str(said[0])])
	await _shut(g)


func _asking() -> void:
	var g := await _open()
	var p := ButtonsPage.new({"back": g.close_top})
	g.ui.over.add_child(p)
	for i in 5: await get_tree().process_frame
	for h in 2:
		p.hand = h
		var long: Array = [] # whichever don't fit
		var asked := 0
		for i in p.LIST.size():
			p.row = i
			p.asking = false
			p.choose()
			Mini.noted = []
			for k in 3: await get_tree().process_frame
			if not p.asking: continue
			for q: Array in Mini.noted.filter(func(n: Array) -> bool: return n[0].contains("\"%s\"" % p.LIST[i][1])).slice(0, 1):
				asked += 1
				if q[1].size.x > 660.0: long.append(q[0])
			p._never_mind()
		check(asked > 5 and long.is_empty(), "there's room to ask for every new %s%s" % [["key", "button"][h], "" if long.is_empty() else ", but not for " + str(long)])
	Mini.noted = null
	g.close_top()
	g.story.rounds.sandbox.page(true)
	for i in 3: await get_tree().process_frame
	var m := _page(g) as Mini.Menu
	var room := m.row_rect(1).size.x - 18 - 54 - 6 # what's left between the edge and the arrows
	var wide := []
	for k: String in Sandbox.RULES: for w: String in Sandbox.SAID:
		var s := "%s: %s" % [w, Sandbox.RULES[k][0].to_lower()]
		if Kit.ui.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > room: wide.append(s)
	check(wide.is_empty(), "every odd rule fits its row%s" % ["" if wide.is_empty() else ", but not " + str(wide)])
	await _shut(g)
