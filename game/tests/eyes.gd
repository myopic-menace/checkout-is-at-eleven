extends Node
## Watches the screen while a robot or a person's playing, and says so when some of it's over the edge, or over the rest of it.
## It only counts if it's there long enough to see. --big for bigger words.

const Reader := preload("res://tests/reader.gd")
var g: Game
var said := {}
var since := {}


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 100
	if DisplayServer.get_name() == "headless": get_window().size = Vector2i(1280, 800) # a Steam Deck's
	if "--big" in OS.get_cmdline_user_args():
		Settings.big = true
		Settings.apply()


func _process(_dt: float) -> void:
	var l: Array = Mini.noted if Mini.noted != null else []
	Mini.noted = []
	var now := {}
	if g.ui.over.get_child_count() > 0:
		var p: Mini = g.ui.over.get_child(-1) as Mini
		if p and not p.is_queued_for_deletion():
			for q: Array in Reader.page(l, p): now["%s: %s" % [p.get_script().resource_path.get_file() if p.get_script().resource_path != "" else str(p.o.get("head", p.o.get("title", "a page"))), q[0]]] = q[1]
	elif g.playing and g.ui.black.color.a < 0.1:
		for q: Array in Reader.about(g.ui): now[q[0]] = q[1]
	for k: String in now:
		since[k] = since.get(k, 0) + 1
		if since[k] == 10 and not said.has(k):
			said[k] = true
			print("LOOK ", G.step_id, " ", G.place, ": ", k, " ", now[k], " of ", g.ui.size, " saying \"", g.ui.talk_text.text.left(60) if g.ui.talk.visible else "", "\" hint \"", g.ui.hints.text, "\"")
	for k: String in since.keys(): if not now.has(k): since.erase(k)
