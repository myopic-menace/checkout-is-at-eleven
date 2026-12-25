extends Node
## Lets go of a pretend controller, keyboard and mouse in the middle of the game, and sees whether anything breaks.
## It lands on one step of the story after another, does whatever it likes for a while, and then has to be able to walk about.
## godot --headless --fixed-fps 30 --path game res://tests/monkey.tscn -- --seed=1 --goes=10 --long=900 [--from=step] [--sandbox] [--cabins | --cabins=key]

const PADS := [JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_START, JOY_BUTTON_BACK,
	JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]
var g: Game
var rng := RandomNumberGenerator.new()
var bad := 0
var stays := [] # the cabins, any visit, any step
var motel := false # just the motel, set up any old way, with dreams all over it


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var goes := 10
	var long := 900
	var from := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="): rng.seed = int(a.get_slice("=", 1))
		if a.begins_with("--goes="): goes = int(a.get_slice("=", 1))
		if a.begins_with("--long="): long = int(a.get_slice("=", 1))
		if a.begins_with("--from="): from = a.get_slice("=", 1)
		if a.begins_with("--cabins"): stays = Array(a.get_slice("=", 1).split(",")) if "=" in a else ["any"]
	motel = "--sandbox" in OS.get_cmdline_user_args()
	if motel: from = "rest"
	seed(rng.seed)
	Game.tame = true
	G.path = "user://monkey.json"
	Record.path = "user://monkey-record.json"
	Record.all = {"v": 1}
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for i in 60: await get_tree().process_frame
	for i in goes:
		var ids := g.story.steps.filter(func(st: Dictionary) -> bool: return not st.has("woven") and not st.id.begins_with("r_")).map(func(st: Dictionary) -> String: return st.id)
		var id: String = from if from != "" else ids[rng.randi() % ids.size()]
		print("GO ", i, " ", id, " ", Time.get_ticks_msec() / 1000)
		await _land(id)
		await _fiddle(long)
		await _settle(id)
	print("MONKEY PASSED" if bad == 0 else "MONKEY FAILED: %d" % bad)
	get_tree().quit(bad)


var _was := 0


var _busy_for := 0.0
var _used := ""
func _process(dt: float) -> void: # somebody's finished something twice
	if g and g.busy > 0 and _busy_for == 0.0: _used = "%s, near %s, asked %s" % [G.place, g.near, g.ui.talk_text.text.left(60)] # what it was doing, if it never comes back
	_busy_for = _busy_for + dt if g and g.busy > 0 else 0.0
	if g and g.busy < 0 and _was >= 0:
		bad += 1
		print("BELOW NOTHING at ", g.story.now.get("id", "nothing"), " in ", G.place)
	if g: _was = g.busy


func _land(id: String) -> void:
	get_tree().paused = false
	if g.playing: # the way anybody would
		var n := 0
		while g.busy > 0 and n < 6000:
			n += 1
			if g.ui._asking: for k in 14: await get_tree().process_frame
			if g.game_on is Cabinet.Page: await _pad(JOY_BUTTON_B)
			elif g.ui.talk.visible or g.ui.over.get_child_count() > 0: await _pad(JOY_BUTTON_A)
			if g.game_on: g.game_on.robot = true
			await get_tree().process_frame
		g._leave_place()
		g.title()
	for c in g.ui.over.get_children(): c.free()
	G.path = Slots.file(0)
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Monkey"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.step_id = id
	G.tips = rng.randi() % 80
	if id == "rest": for q: Array in Story.MORE: G.flags[q[0]] = true
	if motel: _open_up()
	if not stays.is_empty(): _stay()
	G.save()
	g.begin(true)
	for i in 20: await get_tree().process_frame


func _stay() -> void:
	var c := Cabins.new()
	var d: Cabin = c.dreams[c.dreams.keys()[rng.randi() % c.dreams.size()] if stays == ["any"] else stays[rng.randi() % stays.size()]]
	d.ch = rng.randi() % 3
	var l := d.visit()
	G.day = Days.DONE
	G.step_id = "v_%s_%s" % [d.key, l[rng.randi() % l.size()].id]
	for k: String in Fixup.JOBS: G.flags.get_or_add("fixed", {})[k] = true
	G.flags["cabins"] = {d.key: d.ch}
	G.flags["stay"] = {"key": d.key, "ch": d.ch, "back": "rest", "hour": 9.0, "door": "door21", "seed": rng.randi() % 9999}
	print("   ", G.step_id, " visit ", d.ch + 1)


func _open_up() -> void:
	G.day = Days.DONE
	G.flags["sandbox"] = Sandbox.start(rng.randi() % Sandbox.STARTS.size())
	G.flags["rested"] = rng.randi() % 20
	G.flags["sand_hello"] = 1
	G.tips = rng.randi() % 400
	G.flags["field"] = Field.ALL.keys().slice(0, rng.randi() % 9)
	G.flags["loose"] = []
	var keys: Array = Rounds.GUESTS.keys()
	for i in rng.randi() % 4:
		G.flags.loose.append({"key": keys.pop_at(rng.randi() % keys.size()), "with": keys.pop_at(rng.randi() % keys.size()) if rng.randf() < 0.3 else "", "seed": rng.randi() % 9999, "area": rng.randi() % Loose.AREAS.size(), "nights": rng.randi() % 3, "got": 0, "at": []})


func _fiddle(long: int) -> void:
	var way := Vector2.ZERO
	for i in long:
		if rng.randf() < 0.03: way = Vector2.from_angle(rng.randf() * TAU) if rng.randf() < 0.75 else Vector2.ZERO
		if i % 15 == 0: _stick(way)
		var r := rng.randf()
		if r < 0.16: await _pad(PADS[rng.randi() % PADS.size()])
		elif r < 0.19: await _click(Vector2(rng.randf() * 1280, rng.randf() * 800))
		elif r < 0.20: Settings.level = rng.randi() % 4
		elif r < 0.204 and g.playing and g.busy == 0 and g.story.running: # straight to where it's wanted, or it'd only ever meet hedges
			var l := g.story.targets(g.story.now)
			if not l.is_empty() and g.place and g.place.things.has(l[0]): g.put_you(g.place.nearest_free(g.place.things[l[0]].at * Vector3(1, 0, 1)), 225.0)
		elif r < 0.21 and motel and g.playing and g.busy == 0 and G.place == "town": # and everything that's only in this one
			var l := g.place.things.keys().filter(func(k: String) -> bool: return k.begins_with("field_") or k.begins_with("sand_") or k.begins_with("@"))
			if not l.is_empty(): g.put_you(g.place.nearest_free(g.place.things[l[rng.randi() % l.size()]].at * Vector3(1, 0, 1)), 225.0)
		else: await get_tree().process_frame
	_stick(Vector2.ZERO)
	Controls.reset() # it's bound to have moved them


## Everything shut, everybody finished talking: can you still walk?
func _settle(id: String, again := true) -> void:
	for i in 1500:
		Controls.reset() # it might have been in the middle of moving one
		if not g.playing: # it's gone to the title, and that's allowed
			if g.busy > 0: # half way through making somebody new
				await _pad(JOY_BUTTON_B)
				continue
			if g.ui.over.get_child_count() == 0: break
			return
		if get_tree().paused or g.ui.over.get_child_count() > 0 and not g.game_on: await _pad(JOY_BUTTON_B)
		elif g.game_on is Cabinet.Page: await _pad(JOY_BUTTON_B) # A would only have another go, and there's no end to those
		elif g.ui.over.get_child_count() > 0: g.game_on.robot = true
		elif g.busy == 0: break
		if g.ui._asking: for k in 14: await get_tree().process_frame # an answer that's pressed too soon after the last press isn't one
		if g.ui._asking and rng.randf() < 0.6: await _pad(JOY_BUTTON_DPAD_DOWN) # some of them only take the right answer
		var page: bool = g.ui.over.get_child_count() > 0 and g.game_on == null # A picks a postcard up again as fast as B puts it down
		if (g.ui.talk.visible or g.busy > 0) and not get_tree().paused and (not page or rng.randf() < 0.4): await _pad(JOY_BUTTON_A)
		for k in 4: await get_tree().process_frame
	for i in 60: await get_tree().process_frame # and the lights to come up
	if g.busy > 0 and again: # it was only between two things
		await _settle(id, false)
		return
	var why := ""
	if not g.playing: why = "an empty title"
	elif g.busy != 0: why = "still busy"
	elif get_tree().paused: why = "still paused"
	elif g.ui.black.color.a > 0.05: why = "in the dark"
	elif not g.you.is_visible_in_tree(): why = "nobody there"
	elif G.place == "town" and g.place.path(g.you.position, Vector3(34, 0, 36)).is_empty(): why = "walled in"
	if why != "":
		bad += 1
		print("STUCK at ", id, " now ", g.story.now.get("id", "nothing"), " in ", G.place, ": ", why, ", busy ", g.busy, ", pages ", g.ui.over.get_children().map(func(c: Node) -> String: return "%s%s %s" % [c.get_script().get_global_name() if c.get_script().get_global_name() else c.get_script().resource_path + str(c.get("o")).left(60), " ended" if c.ended else "", c.is_queued_for_deletion()]), " paused " if get_tree().paused else "", " game ", g.game_on, " talk ", g.ui.talk.visible, " ", g.ui.talk_name.text, ": ", g.ui.talk_text.text.left(80), " asking ", g.ui._asking, " aloft ", g.aloft, " since ", snappedf(_busy_for, 0.1), " s, from ", _used)


func _stick(v: Vector2) -> void:
	for a in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y][a]
		e.axis_value = v[a]
		Input.parse_input_event(e)


func _pad(b: JoyButton) -> void:
	for down: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame


func _click(at: Vector2) -> void:
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	Input.parse_input_event(mv)
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
