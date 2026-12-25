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


## Whoever's got a few lines to say should be there to be seen, and not behind the words.
var _long := 0.0
func _faces(dt: float) -> void:
	var n := g.heed
	if g.ui.talk_name.text not in [g.heeding, Cast.called(g.heeding)]: return
	if n == null or not is_instance_valid(n) or not g.ui.talk.visible:
		_long = 0.0
		return
	var at := g.stage.to_screen(g._face_of(n)) / g.stage.size
	var k := "%s talks from off the picture" % g.ui.talk_name.text
	if at.x > 0.02 and at.x < 0.98 and at.y > 0.02 and at.y < 0.7: _long = 0.0
	if _long == 0.0 and at.x > 0.02 and at.x < 0.98 and at.y > 0.02 and at.y < 0.7 or said.has(G.step_id + k) or g.shouting(g.heeding): return
	_long += dt # and stays that way, while the camera's had time to move
	if _long < 1.5: return
	said[G.step_id + k] = true
	print("LOOK ", G.step_id, " ", G.place, ": ", k, " at ", at.snappedf(0.01), ", ", snappedf(g._face_of(n).distance_to(g.stage.focus), 0.1), " m off")


## Nobody's left in the dark, whether they're being talked to or not.
var _dark := 0.0
func _lights(dt: float) -> void:
	if not g.playing or g.ui.black.color.a < 0.9 or g.ui.view.texture != null or not (g.ui.talk.visible or g.busy == 0): _dark = 0.0
	else: _dark += dt
	if _dark < 3.0 or said.has(G.step_id + "dark"): return
	said[G.step_id + "dark"] = true
	print("LOOK ", G.step_id, " ", G.place, ": it's pitch dark, saying \"", g.ui.talk_text.text.left(60) if g.ui.talk.visible else "", "\"")


## The picture goes with whoever's walking.
var _lost := 0.0
func _follows(dt: float) -> void:
	if not g.playing or g.busy > 0 or g.you == null or g.you.speed < 0.5 or g.stage.watch == null or not is_instance_valid(g.stage.watch) or g.stage.watch == g.you:
		_lost = 0.0
		return
	_lost += dt
	var k := "%s left behind" % G.step_id
	if _lost < 1.0 or said.has(k): return
	said[k] = true
	_lost = 0.0
	var at := g.stage.to_screen(g.you.position) / g.stage.size
	print("LOOK ", G.step_id, " ", G.place, ": the picture stayed behind, on ", g.stage.watch.name, ", and you're at ", at.snappedf(0.01), " of it")


func _process(dt: float) -> void:
	_lights(dt)
	_follows(dt)
	var l: Array = Mini.noted if Mini.noted != null else []
	Mini.noted = []
	var now := {}
	if g.ui.over.get_child_count() > 0:
		var p: Mini = g.ui.over.get_child(-1) as Mini
		if p and not p.is_queued_for_deletion():
			for q: Array in Reader.page(l, p): now["%s: %s" % [p.get_script().resource_path.get_file() if p.get_script().resource_path != "" else str(p.o.get("head", p.o.get("title", "a page"))), q[0]]] = q[1]
	elif g.playing and g.ui.black.color.a < 0.1:
		for q: Array in Reader.about(g.ui): now[q[0]] = q[1]
		_faces(dt)
	for k: String in now:
		since[k] = since.get(k, 0) + 1
		if since[k] == 10 and not said.has(k):
			said[k] = true
			print("LOOK ", G.step_id, " ", G.place, ": ", k, " ", now[k], " of ", g.ui.size, " saying \"", g.ui.talk_text.text.left(60) if g.ui.talk.visible else "", "\" hint \"", g.ui.hints.text, "\"")
	for k: String in since.keys(): if not now.has(k): since.erase(k)
