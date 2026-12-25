extends "res://tests/hands.gd"
## Does everything that offers the button do something with it? At every step of the story, whatever can be used there is used three times
## over, and whatever gave no sign of it is printed. godot --headless --fixed-fps 60 --path game res://tests/silent.tscn -- [--part=0/4] [--only=step]

class Ears extends Node:
	var heard_ := 0
	var pace := 11.0
	var aim := ""
	var bound := Vector3.ZERO
	func heard(_who: String, _text: String) -> void:
		heard_ += 1
		await get_tree().process_frame
	func choose(o: Array) -> int:
		heard_ += 1
		return o.size() - 1
	func day_over(_a: Variant, _b: Variant, _c: Variant, _d: Variant) -> void: heard_ += 1
	func pair_up(out: Variant) -> void: out.call() if out is Callable else null
	func fail(why: String) -> void: print("STUCK: ", why)

var ears := Ears.new()
var tried := {}


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var part := [0, 1]
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="): part = [int(a.get_slice("=", 1).get_slice("/", 0)), int(a.get_slice("/", 1))]
		if a.begins_with("--only="): only = a.get_slice("=", 1)
	G.path = "user://hands.json"
	_forget()
	Record.path = "user://hands-record.json"
	Record.all = {"v": 1}
	g = load("res://main.tscn").instantiate()
	add_child(g)
	add_child(ears)
	await frames(20)
	g.robot = ears
	var ids: Array = g.story.steps.map(func(s: Dictionary) -> String: return s.id)
	for i in ids.size():
		if only != "" and ids[i] != only or only == "" and i % int(part[1]) != int(part[0]): continue
		if await _at(ids[i]): await _all(ids[i])
	_forget()
	print("USED %d things" % tried.size())
	print("SILENT PASSED" if bad == 0 else "SILENT FAILED: %d" % bad)
	get_tree().quit(bad)


func _quiet() -> bool:
	for i in 900:
		if page(): page().auto()
		if g.playing and g.busy == 0 and page() == null and not g.ui.talk.visible and i > 2: return true
		await get_tree().process_frame
	return false


func _at(id: String) -> bool:
	if g.playing: g._leave_place()
	for c in g.ui.over.get_children(): c.free()
	g.busy = 0
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.step_id = id
	var st: Dictionary = g.story.steps[g.story.index[id]]
	if st.has("day"): G.day = st.day
	G.save()
	g.begin(true)
	await frames(10)
	return await _quiet() and G.step_id == id


func _sign() -> Array: return [ears.heard_, g.busy > 0, page() != null, G.said.size(), g.ui._later.size() + g.ui.toasts.get_child_count(), g.place, g.place.things.size(), G.step_id, G.keeps.size(), G.tips]


func _all(step: String) -> void:
	for id: String in g.place.things.keys():
		if step.left(2) != "re" and tried.has(G.place + id) and not g.story.wants(id): continue # once in each place will do
		tried[G.place + id] = true
		for n in 3:
			if g.place == null or not g.place.things.has(id) or not g.story.usable(id) or g.story.wants(id) and n == 0: break
			var was := _sign()
			g.use(id)
			await get_tree().process_frame
			var now := _sign()
			if not await _quiet():
				bad += 1
				print("WRONG %s: %s never ends" % [step, id])
				await _at(step)
				break
			for i in 3: await get_tree().process_frame
			if was == now and was == _sign():
				bad += 1
				print("WRONG %s: %s (%s) says nothing, time %d" % [step, id, g.place.things[id].name if g.place.things.has(id) else "", n + 1])
				break
			if G.step_id != step: 
				if not await _at(step): return
