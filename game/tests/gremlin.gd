extends "res://tests/person.gd"
## A player who does everything wrong. It gets on with the story the way person.gd does, and in between it changes its mind: leaves, mashes,
## pulls the controller out, swaps saved games, kills the game and carries on.
## godot --headless --fixed-fps 30 --path game res://tests/gremlin.tscn -- --seed=3 --mins=20 [--from=STEP] [--carry] [--naughty=1.0] [--loud]
var mins := 20.0
var secs := 0.0
var wrong := {}
var trail: Array = []
var mode := ""
var mode_n := 0
var wait_ := 0
var naughty := 1.0
var hands_off := true
var rel := {}
var before := {} # what a saved game was when it was left: {file: snapshot}
var file_was := {} # what's in the ones that aren't being played
var look_at := "" # to be compared once it's opened
var step_secs := 0.0
var step_was := ""
var stats := {}
var mini_id := 0
var mini_mode := ""
var mini_n := 0
var steps_seen := {}
var held_secs := 0.0
var had_hour := [0, 0.0, ""]
var wall := 0.0
var no_kill := false
var page_was := 0
var page_n := 0

class Ears extends Logger:
	var who: Node
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _e: bool, _k: int, b: Array[ScriptBacktrace]) -> void:
		if file.contains("texture_storage") or file.contains("mesh_storage") or (code + why).contains("Parameter \"t\""): return
		var at := ""
		for q in b: at += q.format().left(500).replace("\n", " / ")
		who.heard.call_deferred("%s:%d %s %s" % [file, line, code, why], at)

func heard(t: String, at: String) -> void: fail("SAID " + t.left(170), at)

func fail(k: String, what := "") -> void:
	wrong[k] = int(wrong.get(k, 0)) + 1
	if wrong[k] <= 3: print("WRONG ", k, " | ", what, " | step ", G.step_id, " place ", G.place, " t ", int(secs), " busy ", g.busy if g else -1, " trail ", trail.slice(-7))

func note(s: String) -> void:
	trail.append(s)
	if trail.size() > 40: trail.pop_front()
	if loud: print("%7.1f %s/%s %s" % [secs, G.step_id, G.place, s])

func _ready() -> void:
	var s := 1
	var carry := false
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--from="): from = v
		if a.begins_with("--mins="): mins = float(v)
		if a.begins_with("--naughty="): naughty = float(v)
		if a.begins_with("--seed="): s = int(v)
		if a.begins_with("--sandbox="): sandbox = int(v)
		if a.begins_with("--cabins="): stays = Array(v.split(","))
		if a.begins_with("--nights="): nights = Array(v.split(","))
		if a.begins_with("--again="): again = int(v)
		if a.begins_with("--up="): Doorstep.only = v
		if a == "--carry": carry = true
		if a == "--loud": loud = true
		if a == "--no-kill": no_kill = true
	seed(s)
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 1000
	gait = ["mixed", "nosy", "run"].pick_random()
	until = "nothing"
	rounds = 9999
	var ears := Ears.new()
	ears.who = self
	OS.add_logger(ears)
	Controls.pad = true
	g = load("res://main.tscn").instantiate()
	g.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(g)
	var eyes: Node = load("res://tests/eyes.gd").new()
	eyes.g = g
	add_child(eyes)
	for i in 30: await get_tree().process_frame
	if carry:
		var d := Disk.whole("user://gremlin.json")
		before = d.get("before", {})
		file_was = d.get("files", {})
	elif from == "" and stays.is_empty() and nights.is_empty() and sandbox < 0 and again == 0:
		for c in g.ui.over.get_children(): c.free()
		g.begin(false)
	else:
		if from == "": from = "rest" if again == 0 else g.story.steps[0].id
		_land(from)
	hands_off = false

# ------------------------------------------------ what's kept, and whether it still is

func snap(d: Dictionary) -> Dictionary:
	var out := {}
	for k: String in ["step_id", "keeps", "tips", "day", "called", "looks", "label", "place"]: out[k] = d.get(k)
	var f: Dictionary = d.get("flags", {}).duplicate(true)
	for k: String in ["where", "ways", "follow"]: f.erase(k)
	out["flags"] = f
	return JSON.parse_string(JSON.stringify(out))

func compare(was: Dictionary, now: Dictionary, when: String) -> void:
	for k: String in was:
		if k == "flags":
			for q: String in was.flags:
				if not now.flags.has(q): fail("flag lost " + when, "%s = %s" % [q, str(was.flags[q]).left(100)])
		elif str(was[k]) != str(now[k]): fail("%s changed %s" % [k, when], "%s -> %s" % [str(was[k]).left(160), str(now[k]).left(160)])

func keep_files() -> void: # on the way out of one
	file_was = {}
	for i in Slots.MANY:
		var d := Slots.read(i)
		if not d.is_empty(): file_was[Slots.file(i)] = snap(d)

func write_notes() -> void: Disk.put("user://gremlin.json", {"before": before, "files": file_was})

func cut(how: String) -> void:
	note("CUT " + how)
	print("CUT ", how, " busy ", g.busy, " step ", G.step_id, " place ", G.place, " t ", int(secs), " on disk ", G.saved().get("step_id", "nothing"))
	before[G.path] = snap(G.saved()) if not G.saved().is_empty() else {}
	write_notes()
	finish("")
	OS.kill(OS.get_process_id())

func finish(s: String) -> void:
	print("STATS ", stats, " steps ", steps_seen.keys())
	print("WRONGS ", wrong)
	if s != "": print(s)

# ------------------------------------------------ hands

func tap(b: JoyButton, long := 2) -> void:
	if rel.has(b): return
	_event(b, true)
	rel[b] = n + long

func top() -> Node:
	for i in range(g.ui.over.get_child_count() - 1, -1, -1):
		if not g.ui.over.get_child(i).is_queued_for_deletion(): return g.ui.over.get_child(i)
	return null

const ALL := [JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_BACK, JOY_BUTTON_START, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]

func _process(dt: float) -> void:
	n += 1
	secs += dt
	for b: JoyButton in rel.keys():
		if n >= rel[b]:
			_event(b, false)
			rel.erase(b)
	for b: JoyButton in held.keys():
		if n >= held[b]:
			_event(b, false)
			held.erase(b)
	if hands_off or g == null or g.ui == null: return
	if secs > mins * 60.0:
		hands_off = true
		finish("GREMLIN DONE")
		get_tree().quit()
		return
	check(dt)
	if int(secs / 60.0) != int((secs - dt) / 60.0): print("AT %d min, wall %d, step %s, %s, busy %d, minis %s, over %s" % [int(secs / 60.0), Time.get_ticks_msec() / 1000, G.step_id, G.place, g.busy, stats.get("minis", 0), g.ui.over.get_children()])
	if wait_ > 0:
		wait_ -= 1
		return
	var m := top()
	if not m is ButtonsPage and not Controls.picked.is_empty(): Controls.reset() # or none of its own buttons work
	if m is Mini.Menu:
		menu(m)
		return
	if m != null:
		if n % 3 == 0: small(m)
		return
	if not g.playing: # between two things
		if n % 40 == 0: tap(JOY_BUTTON_A)
		return
	if get_tree().paused:
		if n % 10 == 0: tap(JOY_BUTTON_B)
		return
	if mode != "" and n < mode_n:
		misbehave()
		return
	if mode != "":
		mode = ""
		stick(Vector2.ZERO)
		trigger(false)
	if randf() < 0.007 * naughty: # about every five seconds
		begin_bad()
		return
	if not g.story.now.is_empty(): _act(dt)

func begin_bad() -> void:
	var x := randf()
	if x < 0.2:
		mode = "mash"
		mode_n = n + randi_range(15, 150)
	elif x < 0.32:
		mode = "wander"
		off = Vector2.from_angle(randf() * TAU)
		mode_n = n + randi_range(30, 260)
	elif x < 0.5:
		mode = "poke"
		mode_n = n + randi_range(20, 60)
		_beside()
	elif x < 0.68: tap(JOY_BUTTON_START)
	elif x < 0.74:
		note("cable out")
		Controls.pad = true
		Input.joy_connection_changed.emit(0, false)
	elif x < 0.77:
		note("another window")
		g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	elif x < 0.83:
		var k: String = ["big", "huge", "pixels", "run_on", "quick_bed", "hop", "level", "reading", "near"].pick_random()
		note("setting " + k)
		match k:
			"level": Settings.level = randi() % 4
			"reading": Settings.reading = randi() % 4
			"pixels": Settings.pixels = randi_range(1, 3)
			"near": Settings.near = randf_range(0.6, 1.7)
			_: Settings.set(k, not Settings.get(k))
		Settings.save()
	elif x < 0.89: tap([JOY_BUTTON_Y, JOY_BUTTON_BACK].pick_random())
	elif x < 0.93 and not no_kill: cut("power")
	elif x < 0.97: # two things in the same moment
		note("both")
		tap(JOY_BUTTON_A)
		tap([JOY_BUTTON_START, JOY_BUTTON_Y, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_BACK].pick_random())
	else:
		mode = "idle"
		mode_n = n + randi_range(60, 900)
	if mode != "": note(mode)
	stats[mode] = stats.get(mode, 0) + 1

## Somewhere near something, whatever it is.
func _beside() -> void:
	if g.busy > 0 or g.place == null: return
	var l: Array = g.place.things.keys().filter(func(k: String) -> bool: return g.story.usable(k))
	if l.is_empty(): return
	var id: String = l.pick_random()
	var p := g.place.nearest_free(g.place.things[id].at + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8)))
	var w := g.place.path(g.you.position, p)
	if w.is_empty(): return
	note("beside " + id)
	g.put_you(w[-1], randf() * 360.0)
	stats["poked"] = stats.get("poked", 0) + 1

func misbehave() -> void:
	match mode:
		"mash":
			if n % 2 == 0: tap(ALL.pick_random(), randi_range(1, 6))
			if n % 20 == 0: stick(Vector2.from_angle(randf() * TAU) if randf() < 0.8 else Vector2.ZERO)
		"wander":
			trigger(true)
			if n % 5 == 0: stick(off)
			if n % 40 == 0: tap(JOY_BUTTON_A)
		"poke":
			stick(Vector2.ZERO)
			if n % 9 == 0: tap([JOY_BUTTON_A, JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER].pick_random())
		"idle": stick(Vector2.ZERO)

func row_name(q: Array) -> String: return str(q[0].call() if q[0] is Callable else q[0])

func menu(m: Mini.Menu) -> void:
	stick(Vector2.ZERO)
	wait_ = randi_range(5, 14)
	if m.ended or m.rows.is_empty(): return
	if m.get_instance_id() != page_was:
		page_was = m.get_instance_id()
		page_n = n
	var l: Array = range(m.rows.size()).filter(func(i: int) -> bool:
		var q := row_name(m.rows[i])
		return not q.begins_with("Full screen") and not q.begins_with("Delete it"))
	if m is Game.TitlePage: # one it isn't playing mustn't have changed
		at_title()
		if randf() < 0.75:
			for i: int in l: if row_name(m.rows[i]).begins_with("Back to work"):
				look_at = G.path
				note("back to work")
				m.go(i, 1)
				wait_ = 20
				return
	var i: int = l.pick_random()
	var q := row_name(m.rows[i])
	if q in ["To the title", "Stop for today"]:
		if randf() < 0.4: return
		if q == "Stop for today" and no_kill: return
		stats[q] = stats.get(q, 0) + 1
		_leaving(q)
	if q == "Leave" and no_kill: return
	if q == "Leave":
		write_notes()
		print("CUT leave")
	note("menu %s: %s" % [m.head.left(14), q.left(30)])
	if n - page_n > 900 or randf() < 0.15: tap(JOY_BUTTON_B)
	else: m.go(i, 1 if randf() < 0.6 else -1)

func _leaving(q: String) -> void:
	var midway: bool = g.busy > 0
	print("LEAVING ", q, " midway ", midway, " step ", G.step_id, " place ", G.place, " t ", int(secs))
	if midway: before[G.path] = snap(G.saved())
	else:
		var d := {}
		for k: String in G.KEPT: d[k] = G.get(k)
		before[G.path] = snap(d)
	write_notes()

func at_title() -> void:
	for f: String in before:
		var d := Disk.best(f, G.fits)
		if not d.is_empty() and not before[f].is_empty(): compare(before[f], snap(d), "on the disk")
	before = {}
	for f: String in file_was:
		if f == G.path: continue
		var d := Disk.best(f, G.fits)
		if d.is_empty(): fail("a saved game's gone", f)
		else:
			var was: Dictionary = file_was[f]
			var now := snap(d)
			was.erase("label")
			now.erase("label")
			if str(was) != str(now): fail("another saved game changed", f)
	keep_files()
	write_notes()

func small(m: Node) -> void:
	stick(Vector2.ZERO)
	if m.get("ended") == true: return
	if m.get_instance_id() != mini_id:
		mini_id = m.get_instance_id()
		mini_n = n
		var page: bool = m != g.game_on or m.get("page_only") == true or m is Cabinet.Page
		mini_mode = ["play", "play", "win", "win", "win", "leave", "pause", "cut"].pick_random() if not page else ["look", "look", "leave", "press"].pick_random()
		if mini_mode == "cut" and randf() < 0.6 or no_kill and mini_mode == "cut": mini_mode = "pause"
		stats["minis"] = stats.get("minis", 0) + 1
		note("%s: %s" % [m.get_script().resource_path.get_file() + ":" + str(m.o.get("title", "")), mini_mode])
	var long := n - mini_n
	match mini_mode:
		"win":
			if long > 45: m.robot = true
		"play":
			tap(ALL.slice(0, 6).pick_random() if randf() < 0.6 else ALL.slice(10).pick_random(), randi_range(1, 14))
			if randf() < 0.1: stick(Vector2.from_angle(randf() * TAU))
			if long > 30 * 30: m.robot = true
		"cut":
			if long > randi_range(30, 300): cut("in a small game")
		"pause":
			if long > 20 and long % 30 < 3: tap(JOY_BUTTON_START if randf() < 0.5 else JOY_BUTTON_B)
			if long > 500: m.robot = true
		"leave", "look", "press":
			if mini_mode != "leave" and n % 4 < 3: tap([JOY_BUTTON_A, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_X].pick_random())
			if mini_mode == "leave" or long > 200:
				if n % 5 == 0: tap(JOY_BUTTON_B if randf() < 0.8 else JOY_BUTTON_A)
			if long > 30 * 60 and "robot" in m: m.robot = true
			if long > 30 * 150 and long % 900 < 3: fail("a page that won't shut", m.get_script().resource_path + " " + str(m.o).left(200))
	if long > 30 * 240 and long % 900 < 3: fail("a small game that never ends", "%s %s %s" % [m.get_script().resource_path, str(m.o).left(100), mini_mode])
	wait_ = randi_range(0, 5)

# ------------------------------------------------ is anything the matter?

func check(dt: float) -> void:
	if not g.playing or get_tree().paused or g.place == null or g.story.now.is_empty(): return
	var id: String = g.story.now.get("id", "")
	steps_seen[id] = true
	if look_at != "":
		if look_at == G.path and g.story.running and g.busy == 0: look_at = ""
	if id != step_was or id == "rest" and int(G.flags.get("rested", 0)) != int(stats.get("rested", 0)):
		stats["rested"] = int(G.flags.get("rested", 0))
		step_was = id
		step_secs = 0.0
	step = id
	step_secs += dt
	var gone := 1100.0 if id != "rest" and id != "night" else 2400.0
	if step_secs > gone and step_secs - dt <= gone:
		fail("getting nowhere at " + id)
		tell("NOWHERE")
	if step_secs > gone + 200.0 and g.busy == 0 and top() == null: _next()
	if g.busy < 0: fail("finished twice", str(g.busy))
	if G.tips < -0.001: fail("in the red", str(G.tips))
	for k in G.keeps: if G.keeps.count(k) > 1: fail("two of one thing", str(k))
	if g.you:
		var q := g.you.position
		if is_nan(q.x) or absf(q.x) > 2000.0: fail("off the map", str(q))
		if g.busy == 0 and g.riding == null and g.place.floor_at(q) < -8.0: fail("standing on nothing", "%s in %s" % [q, G.place])
		if g.busy == 0 and top() == null and not g.you.is_visible_in_tree(): fail("nobody there", id)
	var here := [G.day * 1000 + int(G.flags.get("rested", 0)), G.hour, G.path]
	if here[2] == had_hour[2] and G.flags.size() > 3 and (here[0] < had_hour[0] or here[0] == had_hour[0] and here[1] < had_hour[1] - 0.01) and mode != "x": fail("the clock went back", "%s -> %s" % [had_hour, here])
	had_hour = here
	held_secs = held_secs + dt if g.busy > 0 and not g.ui.talk.visible and top() == null and g.ui.card.modulate.a < 0.05 and g.ui.view.modulate.a < 0.05 and not _anybody() else 0.0
	if held_secs > 16.0 and held_secs - dt <= 16.0: # the longest there is on purpose is eleven, and a bit
		 fail("held, with nothing going on", id)
	if n % 60 == 0 and g.busy == 0 and top() == null and mode == "" and id not in ["rest", "night"]:
		var l: Array = g.story.targets(g.story.now)
		if G.place != "hall" and not l.is_empty() and not g.story.now.has("live") and l.all(func(q: String) -> bool: return not g.place.things.has(q)): fail("nothing it wants is here", "%s wants %s in %s" % [id, l, G.place])
	if n % 300 == 0 and g.busy == 0 and top() == null and G.place == "town" and g.place.path(g.you.position, Vector3(34, 0, 36)).is_empty(): fail("walled in", str(g.you.position))

func _anybody() -> bool:
	return g.you.speed > 0.0 or g.jump > 0.0 or g.place.folk.values().any(func(p: Variant) -> bool: return is_instance_valid(p) and p is Person and p.speed > 0.0)

func _next() -> void:
	var i: int = g.story.index.get(step, -1) + 1
	print("SKIPPED ", step)
	G.save()
	G.step_id = g.story.steps[mini(i, g.story.steps.size() - 1)].id
	step_secs = 0.0
	stats["skipped"] = stats.get("skipped", 0) + 1
	g._leave_place()
	g.busy = 0
	G.save()
	g.begin(true)

func _wrong(what: String) -> void: tell("PERSON SAYS " + what)
func done() -> void: pass
