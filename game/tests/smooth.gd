extends Node
## How smoothly it runs: how long every frame's work takes for somebody who's walking about town, going into dreams and carrying on with
## the story, which ones are long enough to be felt, and whether anything's left behind by the end of it.
## godot --headless --fixed-fps 60 --path game res://tests/smooth.tscn -- [--only=walk,days,dreams,long,save] [--worst=8] [--limit=60]
## --at=STEP walks at another step of the story than the usual one, --hour=21 at another time of day, --ride does the running on the cart and
## goes the long way round by Hem Street. --only=draw (which needs a window, so no --headless) stands about in town at three times of day
## and tells how much there is to draw.
## With --limit it fails if any frame with something to see in it takes longer than that, in thousandths of a second.
var g: Game
var last := 0
var took: Array = [] # [thousandths of a second, what was going on]
var what := ""
var worst := 8
var limit := 0.0
var bad := 0
var from := "room9"
var hour := -1.0
var ride := false
var made := 0 # ways of drawing made up on the spot


func _ready() -> void:
	var only: Array = ["walk", "days", "dreams", "long", "save"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): only = Array(a.get_slice("=", 1).split(","))
		if a.begins_with("--worst="): worst = int(a.get_slice("=", 1))
		if a.begins_with("--limit="): limit = float(a.get_slice("=", 1))
		if a.begins_with("--at="): from = a.get_slice("=", 1)
		if a.begins_with("--hour="): hour = float(a.get_slice("=", 1))
		if a == "--ride": ride = true
	process_priority = -100000
	seed(5)
	Game.tame = true
	G.path = "user://smooth.json"
	Record.path = "user://smooth-record.json"
	Record.all = {"v": 1}
	print("SMOOTH scripts read after %d ms" % Time.get_ticks_msec())
	var t := Time.get_ticks_usec()
	g = load("res://main.tscn").instantiate()
	add_child(g)
	print("SMOOTH title %.0f ms" % _since(t))
	if only == ["draw"]: RenderingServer.render_loop_enabled = false # it's slow without a graphics card, so only what's looked at is drawn
	what = "on the title"
	for i in 240: await get_tree().process_frame
	tell("title")
	what = ""
	for c in g.ui.over.get_children(): c.free()
	land(from)
	t = Time.get_ticks_usec()
	g.begin(true)
	while not g.playing or g.busy > 0 or g.ui.black.color.a > 0.0: await get_tree().process_frame
	what = ""
	if hour >= 0.0: G.hour = hour
	print("SMOOTH into town the first time, darkness and all, %.0f ms of work" % _since(t))
	if "save" in only:
		var most := 0.0
		for i in 8:
			t = Time.get_ticks_usec()
			G.save()
			most = maxf(most, _since(t))
		print("SMOOTH a save %.1f ms, %d KB" % [most, FileAccess.get_file_as_bytes(G.path).size() / 1024])
	if "walk" in only:
		if ride: Settings.hop = true
		for run: bool in [false, true]:
			if ride and not run: continue
			for q: Vector3 in LONG_WAY if ride else [Vector3(14, 0, 30), Vector3(31, 0, 15), Vector3(56, 0, 15), Vector3(69, 0, 16), Vector3(82, 0, 15), Vector3(88, 0, 33), Vector3(80, 0, 31), Vector3(64, 0, 31), Vector3(50, 0, 44), Vector3(9, 0, 43), Vector3(30, 0, 30)]: await to(q, run, "running" if run else "walking")
		what = ""
		tell("town")
	if "draw" in only: await drawing()
	if "days" in only: await days()
	if "dreams" in only: await dreams()
	if "long" in only: await long()
	print("SMOOTH memory %d MB, most %d MB, %d nodes, %d shapes kept" % [OS.get_static_memory_usage() / 1048576, OS.get_static_memory_peak_usage() / 1048576, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Kit.meshes.size()])
	print("SMOOTH FAILED: %d things" % bad if bad > 0 else "SMOOTH PASSED")
	get_tree().quit(bad)


const LONG_WAY := [Vector3(14, 0, 30), Vector3(31, 0, 15), Vector3(47, 0, 25), Vector3(56, 0, 20), Vector3(88, 0, 20), Vector3(88, 0, 40), Vector3(50, 0, 40), Vector3(49, 0, 60), Vector3(49, 0, 71), Vector3(5, 0, 72), Vector3(88, 0, 72), Vector3(81, 0, 60), Vector3(80, 0, 41), Vector3(5, 0, 41), Vector3(30, 0, 30)]


func _since(t: int) -> float: return (Time.get_ticks_usec() - t) / 1000.0


func land(id: String) -> void:
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	G.step_id = id
	for i in g.story.index[id]:
		var st: Dictionary = g.story.steps[i]
		if st.has("day"): G.day = st.day
		if st.has("hour"): G.hour = st.hour
	for q: Array in Game.TOOLS: G.done("tool_" + q[0])
	for q: Array in Story.MORE: if g.story.index[q[1]] < g.story.index[id]: G.flags[q[0]] = true
	G.save()


## Every step of the story that starts in town with everything lit: people come and go at those, with you stood there.
func days() -> void:
	for i in g.story.steps.size():
		var st: Dictionary = g.story.steps[i]
		if st.get("place", "town") != "town" or st.id.left(2) in ["r_", "o_", "x_"]: continue
		G.step_id = st.id
		if st.has("day"): G.day = st.day
		if st.has("hour"): G.hour = st.hour
		g.story.n = i
		g.story.now = st
		g.busy = 1 # nobody's to start talking
		what = "everybody finds their place for " + st.id
		g.story.town.settle(true)
		for k in 40: await get_tree().process_frame
	what = ""
	g.busy = 0
	tell("days")


## In and out of every dream. What it takes in the dark is a wait, and what it takes after that is a stutter.
func dreams() -> void:
	var waits: Array = []
	for k: String in g.story.dreams:
		var i := g.story.steps.find_custom(func(st: Dictionary) -> bool: return st.get("place", "") == "dream_" + k)
		if i < 0: continue
		what = ""
		g.story.n = i
		g.story.now = g.story.steps[i]
		G.step_id = g.story.now.id
		var t := Time.get_ticks_usec()
		g.stage.show_place(g.place)
		var p := g.story.make("dream_" + k)
		waits.append([_since(t), k])
		p.free()
		await get_tree().process_frame
		await g.go("dream_" + k, "in")
		g.ui.fade(0.0, 0.0)
		what = "in the dream " + k
		for j in 90: await get_tree().process_frame
		what = ""
	waits.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	print("SMOOTH dreams take %.0f ms to make, one with another. The longest: %s" % [waits.reduce(func(n: float, q: Array) -> float: return n + q[0], 0.0) / waits.size(), waits.slice(0, 8).map(func(q: Array) -> String: return "%s %.0f" % [q[1], q[0]])])
	tell("dreams")
	await g.go("town", "lobby" if g.towns.has("town") and g.towns.town.spots.has("lobby") else Vector3(31, 0, 16))


## The same few places over and over, the way an evening goes. Nothing's to be left behind.
func long() -> void:
	var was: Array = []
	for i in 12:
		for k: String in ["breakfast", "tide", "library"]:
			var n := g.story.steps.find_custom(func(st: Dictionary) -> bool: return st.get("place", "") == "dream_" + k)
			g.story.n = n
			g.story.now = g.story.steps[n]
			G.step_id = g.story.now.id
			await g.go("dream_" + k, "in")
			await g.go("town", Vector3(31, 0, 16))
		for j in 5: await get_tree().process_frame
		was.append([OS.get_static_memory_usage() / 1048576.0, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))])
	print("SMOOTH after 6, 18 and 36 dreams, memory in MB, nodes, nodes nobody has, things, files: ", was[1], " ", was[5], " ", was[11])
	if was[11][0] - was[5][0] > 6.0 or was[11][1] - was[5][1] > 200:
		bad += 1
		print("SMOOTH it's piling up")


func to(at: Vector3, run: bool, doing: String) -> void:
	var p := g.place
	what = ""
	var route := p.path(g.you.position, p.nearest_free(at))
	await get_tree().process_frame
	var n := 0
	while not route.is_empty() and n < 60 * 40:
		n += 1
		if g.busy > 0 or g.ui.talk.visible or g.ui.over.get_child_count() > 0:
			event("g_use", n % 10 < 2)
			stick(Vector2.ZERO)
			await get_tree().process_frame
			continue
		var me := g.you.position
		while not route.is_empty() and Vector2(route[0].x - me.x, route[0].z - me.z).length() < 0.4: route.remove_at(0)
		if route.is_empty(): break
		var d := route[0] - me
		stick(Vector2((d.x - d.z) / 2.0, (d.x + d.z) / 2.0).normalized())
		if run != Input.is_action_pressed("g_run"): event("g_run", run)
		what = "%s, at %d %d" % ["on the cart" if g.ride.on else doing, me.x, me.z]
		if n % 240 == 0 and g.you.speed < 0.1: g.you.position = p.nearest_free(route[0]) # caught on something
		await get_tree().process_frame
	stick(Vector2.ZERO)
	event("g_run", false)


func _process(_dt: float) -> void:
	var t := Time.get_ticks_usec()
	if last > 0 and what != "":
		took.append([(t - last) / 1000.0, what])
	last = t


const LOOKS := [Vector3(31, 0, 18), Vector3(16, 0, 28), Vector3(56, 0, 20), Vector3(54, 0, 14), Vector3(64, 0, 39), Vector3(80, 0, 40), Vector3(88, 0, 33), Vector3(66, 0, 48), Vector3(49, 0, 60), Vector3(30, 0, 71), Vector3(66, 0, 72)]


func drawing() -> void:
	var rs := RenderingServer
	var v := g.stage.view.get_viewport_rid()
	rs.viewport_set_measure_render_time(v, true)
	for h: float in [13.0, 18.6, 21.5] if hour < 0.0 else [hour]:
		G.hour = h
		for at: Vector3 in LOOKS:
			g.put_you(at)
			for i in 12: await get_tree().process_frame
			rs.render_loop_enabled = true
			for i in 4: await get_tree().process_frame
			var n := 0
			for k: int in [Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]: n += int(Performance.get_monitor(k))
			var info := func(k: int) -> int: return rs.viewport_get_render_info(v, rs.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, k)
			var dark := func(k: int) -> int: return rs.viewport_get_render_info(v, rs.VIEWPORT_RENDER_INFO_TYPE_SHADOW, k)
			print("SMOOTH at %4.1f, %d %d: set up in %.1f ms, drawn in %.1f; %d things, %d again for shadows; %d and %d thousand triangles; %d ways of drawing made up" % [h, at.x, at.z, rs.viewport_get_measured_render_time_cpu(v), rs.viewport_get_measured_render_time_gpu(v), info.call(rs.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), dark.call(rs.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), info.call(rs.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000, dark.call(rs.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000, n - made])
			made = n
			rs.render_loop_enabled = false
	rs.render_loop_enabled = true


func tell(which: String) -> void:
	var l: Array = took.duplicate()
	took.clear()
	if l.is_empty(): return
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var sum := 0.0
	for q: Array in l: sum += q[0]
	print("SMOOTH %s: %d frames, %.2f ms each, one in 20 over %.1f, one in 100 over %.1f, the longest %.1f; %d over 8 ms, %d over 16" % [which, l.size(), sum / l.size(), l[l.size() / 20][0], l[l.size() / 100][0], l[0][0], l.filter(func(q: Array) -> bool: return q[0] > 8.0).size(), l.filter(func(q: Array) -> bool: return q[0] > 16.0).size()])
	for q: Array in l.slice(0, worst): print("    %.1f ms  %s" % q)
	if limit > 0.0: bad += l.filter(func(q: Array) -> bool: return q[0] > limit).size()


func stick(v: Vector2) -> void:
	for q: Array in [["g_left", -v.x], ["g_right", v.x], ["g_up", -v.y], ["g_down", v.y]]:
		if q[1] > 0.02: Input.action_press(q[0], q[1])
		else: Input.action_release(q[0])


func event(a: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = down
	Input.parse_input_event(e)
