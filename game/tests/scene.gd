extends Node
## What a step looks like while it's being said: a picture for every line, with everybody where they've got to by then.
## xvfb-run -a godot --rendering-driver vulkan --path game --fixed-fps 30 res://tests/scene.tscn -- --window --out=/tmp/x six ninth why:@Bev mend=pool ...
## step, or step:who for one of several, or step@x,z to stand somewhere first. mend=job is Walt mending that. --flags={} for anything that's to be so.

var g: Game
var out := "/tmp/scene"
var n := 0
var name_ := ""
var said := ""
var still := 0
var on := false


func _ready() -> void:
	Howto.told = true
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	Settings.speed = 0
	RenderingServer.render_loop_enabled = false
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(out)
	for a in OS.get_cmdline_user_args(): if not a.begins_with("--"): await _scene(a)
	get_tree().quit()


func _scene(a: String) -> void:
	var at := a.get_slice("@", 1) if a.contains("@") and not a.contains(":") else ""
	var id := a.get_slice(":", 0).get_slice("@", 0)
	var who := a.get_slice(":", 1) if a.contains(":") else ""
	var job := id.get_slice("=", 1) if id.begins_with("mend=") else ""
	if job != "": id = "needle"
	name_ = a.replace(":", "-").replace("@", "-").replace("=", "-")
	n = 0
	G.path = "user://scene.json"
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.step_id = id
	for i in g.story.index[id] + 1:
		var st: Dictionary = g.story.steps[i]
		G.day = st.get("day", G.day)
		G.hour = st.get("hour", G.hour)
	for f in OS.get_cmdline_user_args(): if f.begins_with("--flags="): G.flags.merge(JSON.parse_string(f.trim_prefix("--flags=")), true)
	if job != "":
		G.tips = 200.0
		if Fixup.JOBS[job][2] != "": G.flags["fixed"] = {Fixup.JOBS[job][2]: true}
	G.save()
	g.towns = {}
	g.begin(true)
	on = true
	for i in 40: await get_tree().process_frame
	while g.busy > 0: await get_tree().process_frame
	for i in 20: await get_tree().process_frame
	if job != "": await g.story.fixup.mend(job)
	else:
		var to: String = who if who != "" else (g.story.targets(g.story.now) + [""])[0]
		if at != "": g.put_you(Vector3(at.get_slice(",", 0).to_float(), 0, at.get_slice(",", 1).to_float()))
		elif g.place.things.has(to): g.put_you(g.place.nearest_free(_front(to)))
		g._face(to)
		g.place.look_round(g.you.position)
		for i in 30: await get_tree().process_frame
		_snap("before")
		g.story._do(to)
		for i in 5: await get_tree().process_frame
		while g.busy > 0 and G.step_id == id: await get_tree().process_frame
	for i in 45: await get_tree().process_frame
	_snap("after")
	on = false


## On your own side of the counter, if there is one.
func _front(id: String) -> Vector3:
	var at: Vector3 = g.place.things[id].at
	var over := Town.across(at)
	return at + (over if over != Vector3.ZERO else Vector3(0.9, 0, 1.2))


func _process(_dt: float) -> void:
	if not on: return
	if is_instance_valid(g.game_on) and not g.game_on.ended:
		g.game_on.end(1.0)
		return
	if not g.ui.talk.visible:
		said = ""
		still = 0
		return
	var now := g.ui.talk_text.text
	if now != said:
		said = now
		still = 0
	still += 1
	if still == 45:
		_snap(now.left(24))
		if g.ui._asking: g.ui._pick(0)
		else:
			if not g.ui._full: g.ui.finish_line()
			g.ui.advanced.emit()
		still = 0


func _snap(what: String) -> void:
	RenderingServer.force_draw(false)
	var i := get_viewport().get_texture().get_image()
	i.save_jpg("%s/%s-%02d.jpg" % [out, name_, n], 0.85)
	print("PIC %s %02d %s | %s" % [name_, n, G.step_id, what.replace("\n", " ")])
	n += 1
