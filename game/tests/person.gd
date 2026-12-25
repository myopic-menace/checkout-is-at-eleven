extends Node
## Plays the way a person does: with a pretend controller's stick and buttons and nothing else, at the speed people walk and run,
## reading as it goes, and following the arrow. It's got none of the robot's shortcuts, so it finds what the robot steps over.
## Small games are handed over once they've opened, since tests/hands.gd plays those.
## godot --headless --fixed-fps 30 --path game res://tests/person.tscn -- [--from=step] [--until=step] [--each] [--gait=run|walk|mixed|nosy] [--seed=1] [--rounds=days] [--cabins=key,key] [--sandbox=0] [--again=1] [--nights=key,key] [--loud]

const GIVE_UP := 210.0 # seconds of getting nowhere
var g: Game
var until := "rest"
var from := ""
var each := false # carries on from the step after, when it can't do one
var gait := "run"
var loud := false
var rounds := 0
var stays := []
var sandbox := -1
var nights := [] # the chapters after the end
var again := 0 # the second time round, and which mix
var n := 0
var held := {} # button: when to let go
var step := ""
var began := 0.0 # when this step was
var knew := ""
var still := 0.0 # since anything last changed
var path := PackedVector3Array()
var for_ := Vector3.INF
var bad := []
var slow := []
var presses := 0
var moved := 0.0 # since it last got anywhere
var was := Vector3.ZERO
var dodge := 0
var side := 1.0
var ready_ := false
var there := 0.0 # how long it's stood where the arrow is, with nothing happening
var away := 0.0
var poked := {}
var off := Vector2.ZERO
var keys := false
var mouse := false
var fiddle := false # changes its mind about the settings, and the shape of the window, while it plays
var clicked := 0 # when it last did
var let_go := -1
var spot := Vector2.ZERO
var down := {} # which keys are


func _ready() -> void:
	seed(7)
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--from="): from = v
		if a.begins_with("--until="): until = v
		if a.begins_with("--gait="): gait = v
		if a.begins_with("--seed="): seed(int(v))
		if a.begins_with("--rounds="): rounds = int(v)
		if a.begins_with("--sandbox="): sandbox = int(v)
		if a.begins_with("--cabins="): stays = Array(v.split(","))
		if a.begins_with("--nights="): nights = Array(v.split(","))
		if a.begins_with("--again="): again = int(v)
		if a.begins_with("--up="): Doorstep.only = v
		if a.begins_with("--jobs="): More.only = Array(v.split(","))
		if a == "--each": each = true
		if a == "--loud": loud = true
		if a == "--keys": keys = true
		if a == "--fiddle": fiddle = true
		if a == "--mouse":
			mouse = true
			keys = true
	Game.tame = true
	G.path = "user://person.json"
	Record.path = "user://person-record.json"
	Record.all = {"v": 1}
	g = load("res://main.tscn").instantiate()
	add_child(g)
	var eyes: Node = load("res://tests/eyes.gd").new()
	eyes.g = g
	add_child(eyes)
	for i in 30: await get_tree().process_frame
	for c in g.ui.over.get_children(): c.free()
	g.busy = 0
	if from == "" and stays.is_empty() and nights.is_empty() and sandbox < 0 and again == 0:
		g.begin(false)
	else: _land(from if from != "" else "rest" if again == 0 else g.story.steps[0].id)
	ready_ = true


## At a step, with everything there would be by then.
func _land(id: String) -> void:
	for c in g.ui.over.get_children(): c.free()
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	G.step_id = id
	for i in g.story.index[id]:
		var st: Dictionary = g.story.steps[i]
		if st.has("day"): G.day = st.day
		if st.has("hour"): G.hour = st.hour
	var k: int = g.story.index[id]
	for q: Array in [["cart", "vacuum"], ["breakfast_sunny", "iron"], ["dog_hello", "duster"], ["two", "spray"]]:
		if g.story.index[q[0]] < k: G.done("tool_" + q[1])
	for q: Array in Story.MORE: if g.story.index[q[1]] < k: G.flags[q[0]] = true
	if sandbox >= 0:
		G.flags["sandbox"] = Sandbox.start(sandbox)
		G.flags["sand_hello"] = 1
	if not stays.is_empty():
		G.flags["fixed"] = {}
		for f: String in Fixup.JOBS: G.flags.fixed[f] = true
	if again > 0: G.flags["again"] = again
	for a in OS.get_cmdline_user_args(): # --left=keep, back or loose: what was done with everything that was on a pillow
		if a.begins_with("--left="):
			G.flags["choices"] = {}
			for key: String in Strays.ALL: G.flags.choices[key] = [a.get_slice("=", 1), 1]
	if not nights.is_empty():
		G.done("fifteen")
		G.flags["nights"] = Nights.ORDER.find(nights[0])
	G.save()
	if again > 0:
		g.story.rounds.hand(g)
		g.story.rounds.again.weave()
	g.begin(true)


# ---------------------------------------------------------------- its hands

## The same as a button on the controller, but on whatever key that's on.
const SAME := {JOY_BUTTON_A: "use", JOY_BUTTON_B: "back", JOY_BUTTON_X: "tool", JOY_BUTTON_RIGHT_SHOULDER: "next", JOY_BUTTON_DPAD_DOWN: "down"}
func _key(what: String, on: bool) -> void:
	if down.get(what, false) == on: return
	down[what] = on
	var e := InputEventKey.new()
	e.physical_keycode = Controls.button(what, 0) as Key
	e.keycode = e.physical_keycode
	e.pressed = on
	Input.parse_input_event(e)


func click(at: Vector2, b := MOUSE_BUTTON_LEFT, long := 3) -> void:
	if let_go > 0: return
	_aim(at)
	_button(b, true)
	let_go = n + long
	clicked = n


func at_edge(at: Vector2) -> Vector2:
	var seen := get_viewport().get_visible_rect().grow(-70.0)
	return at.clamp(seen.position, seen.end)


func _aim(at: Vector2) -> void:
	spot = get_viewport().get_final_transform() * at
	var m := InputEventMouseMotion.new()
	m.position = spot
	m.global_position = spot
	Input.parse_input_event(m)


func _button(b: MouseButton, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	e.position = spot
	e.global_position = spot
	Input.parse_input_event(e)


const SHAPES: Array[Vector2i] = [Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(1024, 768), Vector2i(2560, 1080)]
func _fiddle() -> void:
	if randf() < 0.3: get_window().size = SHAPES.pick_random()
	var k: String = ["big", "huge", "pixels", "outlines", "run_on", "quick_bed", "hop", "level", "reading", "near"].pick_random()
	match k:
		"huge":
			Settings.huge = not Settings.huge
			Settings.big = Settings.big or Settings.huge
		"level", "reading", "pixels": Settings.set(k, randi() % 3)
		"near": Settings.near = randf_range(0.7, 1.5)
		_: Settings.set(k, not Settings.get(k))
	Settings.save()
	Settings.apply()
	if loud: print("FIDDLE ", k, " ", get_window().size, " big ", Settings.big, " huge ", Settings.huge)


## Where it'd point to use something.
func _on_it() -> Vector2:
	var top: Node = g.ui.over.get_child(-1) if g.ui.over.get_child_count() > 0 else null
	if top is Mini.Menu and not top.rows.is_empty(): return top.get_global_transform() * top.row_rect(randi() % top.rows.size()).get_center()
	if top == null and g.ui.choices.get_child_count() > 0:
		var l := g.ui.choices.get_children().filter(func(c: Node) -> bool: return c is Control and c.visible)
		var lit := g.ui._options.find_custom(func(o: Variant) -> bool: return "lit up" in str(o))
		if not l.is_empty(): return (l[lit if lit >= 0 and lit < l.size() else randi() % l.size()] as Control).get_global_rect().get_center()
	if top == null and not g.ui.talk.visible and g.busy <= 0 and g.near != "" and g.place and g.place.things.has(g.near): return g.stage.to_screen(g.place.things[g.near].at + Vector3(0, 0.7, 0))
	return get_viewport().get_visible_rect().get_center()


func stick(v: Vector2) -> void:
	if mouse: return
	if keys:
		for q: Array in [["left", -v.x], ["right", v.x], ["up", -v.y], ["down", v.y]]: _key(q[0], q[1] > v.length() * 0.39 and v != Vector2.ZERO)
		return
	for a in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y][a]
		e.axis_value = v[a]
		Input.parse_input_event(e)


func trigger(on: bool) -> void:
	if keys: return _key("run", on)
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_TRIGGER_RIGHT
	e.axis_value = 1.0 if on else 0.0
	Input.parse_input_event(e)


func press(b: JoyButton) -> void:
	if held.has(b): return
	if mouse and b in [JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X]: return click(_on_it(), MOUSE_BUTTON_LEFT if b == JOY_BUTTON_A else MOUSE_BUTTON_RIGHT)
	if mouse and b == JOY_BUTTON_DPAD_DOWN: return
	held[b] = n + 3
	_event(b, true)


func _event(b: JoyButton, on: bool) -> void:
	if keys: return _key(SAME[b], on)
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = on
	Input.parse_input_event(e)


# ---------------------------------------------------------------- its head

func _process(dt: float) -> void:
	n += 1
	if n == let_go:
		for b in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: if Input.is_mouse_button_pressed(b): _button(b, false)
		let_go = -1
	for b: JoyButton in held.keys():
		if n >= held[b]:
			_event(b, false)
			held.erase(b)
	if not ready_ or g == null or g.ui == null: return
	if fiddle and n % 900 == 450: _fiddle()
	if g.busy < 0: _wrong("it's been finished twice")
	var id: String = g.story.now.get("id", "")
	if id != step and id != "":
		if step != "":
			if G.seconds - began > 150.0: slow.append("%s %d s" % [step, G.seconds - began])
			if loud: print("PERSON ", step, " took ", int(G.seconds - began), " s")
		step = id
		began = G.seconds
		if id == until and until != "rest" or id == "rest" and _finished(): return done()
	var know := "%s %s %d %d %d" % [id, G.place, G.flags.size(), G.tips, g.ui.over.get_child_count()] + str(g.story.now.get("at", "")).left(60)
	if g.place: know += str(g.place.things.size())
	if g.ui.talk.visible: know += g.ui.talk_text.text
	if know != knew:
		knew = know
		still = 0.0
		presses = 0
	still += dt
	if still > GIVE_UP or G.seconds - began > 700.0 and id != "night" and id != "rest":
		_wrong("it's stuck")
		return _on_with_it()
	_act(dt)


func _act(dt: float) -> void:
	if g.ui.over.get_child_count() > 0:
		stick(Vector2.ZERO)
		var top := g.ui.over.get_child(-1)
		if top is Cabinet.Page: # one more go, or it'd be there all day
			if n % 24 == 0: press(JOY_BUTTON_A if randf() < 0.4 else JOY_BUTTON_B)
		elif top is Mini.Menu or top is Mini and top.page_only and not top is Maker and still < 20.0:
			if n % 24 == 0: press(JOY_BUTTON_A if still < 12.0 or randf() < 0.5 else JOY_BUTTON_B)
		elif top is Small.Swing: # this one's got to be hit as hard as it needs to be
			if top.t > 1.0 and not top.ended: 
				if mouse: top.turn = _turn()
				top.end(_swing())
		elif top is Mini and top.t > 1.5: top.robot = true
		return
	if g.ui.talk.visible or g.ui.choices.get_child_count() > 0:
		stick(Vector2.ZERO)
		if g.ui.choices.get_child_count() > 0:
			var lit := g.ui._options.find_custom(func(o: Variant) -> bool: return "lit up" in str(o))
			if n % 34 == 0: press(JOY_BUTTON_DPAD_DOWN if (lit != g.ui._choice if lit >= 0 else randf() < 0.45) else JOY_BUTTON_A)
		elif n % 14 == 0: press(JOY_BUTTON_A)
		return
	if g.busy > 0 or g.you == null or g.place == null or not g.playing or not g.story.running or g.story.now.is_empty():
		stick(Vector2.ZERO)
		if n % 30 == 0: press(JOY_BUTTON_A) # a title card can be hurried along
		return
	var st: Dictionary = g.story.now
	var want := _wanted(st)
	if _hush(st): # somebody's looking
		if mouse and let_go > n: let_go = n + 1
		stick(Vector2.ZERO)
		trigger(false)
		return
	if want == "ball" and G.place == "dream_golf": # you stand behind it
		var ball: Vector3 = g.place.things.ball.at
		var stand: Vector3 = ball + ((ball - g.story.dream()._aim(g.story.dream()._hole())) * Vector3(1, 0, 1)).normalized() * (2.8 if mouse else 1.3) # a click nearer than that picks up the ball
		if g.you.position.distance_to(stand) > (0.9 if mouse else 0.35) and still < 100.0: return _walk(stand, dt)
	if gait == "nosy" and g.near != "" and g.near != want and g.near != "yourbed" and not poked.has(G.step_id + g.near): # and what's this?
		stick(Vector2.ZERO)
		if n % 20 == 0:
			poked[G.step_id + g.near] = true
			press(JOY_BUTTON_A if randf() < 0.75 else JOY_BUTTON_X)
		return
	if gait == "nosy" and n % 420 > 360: # over here a minute
		if n % 420 == 361: off = Vector2.from_angle(randf() * TAU)
		path = PackedVector3Array()
		return stick(off)
	if want != "" and g.near == want:
		stick(Vector2.ZERO)
		trigger(false)
		path = PackedVector3Array()
		if n % 16 == 0:
			var with: String = st.get("tool", "") if g.story.wants(want) else ""
			if with != "" and g.tool_id() != with: press(JOY_BUTTON_RIGHT_SHOULDER)
			else:
				press(JOY_BUTTON_X if with != "" else JOY_BUTTON_A)
				presses += 1
				if presses == 25: tell("PRESSING does nothing")
		return
	var to: Variant = null
	if st.id == "night": # it's the table, and then the door
		var it: Variant = g.story.rounds.bell.pick()
		want = it if it is String else ""
		to = it if it is Vector3 else g.place.things[it].at if it is String else null
	elif st.has("bot"):
		to = st.bot.call()
		if g.story.dream() and g.story.dream().p == g.place: to = g.story.dream().via(to)
	elif want != "" and (st.get("hide", false) or st.get("one", false) or id_of_rest(st)): to = g.place.things[want].at
	elif g.ui.target != null: to = g.ui.next if g.ui.next != null else g.ui.target # it can see there's a lift
	elif want != "" and g.place.things.has(want): to = g.place.things[want].at
	elif G.place == "hall": to = g.you.position + Vector3(0, 0, -8)
	if to == null:
		stick(Vector2.ZERO)
		return
	_walk(to, dt)


func _hush(st: Dictionary) -> bool:
	var d := g.story.dream()
	return st.id == "exam_creep" and d._watching() or st.id == "library_hush" and d._said == "look"


func _swing() -> float:
	var d := g.story.dream()
	return clampf(((d._aim(d._hole()) - d.node("ball").position).length() * 1.2 - 3.0) / 19.0, 0.0, 1.0)


## With the mouse it isn't stood quite behind the ball, so it turns to face the way it's going.
func _turn() -> float:
	var d := g.story.dream()
	var ball: Vector3 = d.node("ball").position
	return clampf(-((ball - g.you.position) * Vector3(1, 0, 1)).signed_angle_to((d._aim(d._hole()) - ball) * Vector3(1, 0, 1), Vector3.UP), -0.6, 0.6)


func id_of_rest(st: Dictionary) -> bool: return st.id == "rest"


## What it's after, if it's something to press a button at.
func _wanted(st: Dictionary) -> String:
	if st.id == "rest":
		if not stays.is_empty():
			for door: String in Cabins.DOORS:
				for k: String in Cabins.DOORS[door]:
					if k in stays and g.story.cabins.visits(k) < 3 and g.place.things.has(door):
						G.flags["stayed"] = {}
						var c := g.story.cabins
						if c.here(door).key != k: G.flags.get_or_add("cabins", {})[c.here(door).key] = c.visits(k) + 1
						return door
			return ""
		if not nights.is_empty():
			if g.story.nights.waiting(): return "@Maureen"
			G.flags["rested"] = int(G.flags.get("rested", 0)) + 1 # a day off in between
			return ""
		var l: Array = g.story.rounds.doors()
		for q: String in l: if g.place.things.has(q): return q
		return "yourbed" if g.place.things.has("yourbed") else ""
	if st.id == "night":
		var it: Variant = g.story.rounds.bell.pick()
		return it if it is String else ""
	if st.has("right"): return st.right if g.place.things.has(st.right) else ""
	if st.get("one", false):
		for q: String in g.story.targets(st): if q.ends_with("_%d" % g.story.rounds._odd) and g.place.things.has(q): return q
	var best := ""
	var far := INF
	for q: String in g.story.targets(st):
		if not g.story.wants(q) or not g.place.things.has(q): continue
		var d: float = g.place.things[q].at.distance_to(g.you.position)
		if q == g.near: return q
		if d < far:
			far = d
			best = q
	return best


func _walk(to: Vector3, dt: float) -> void:
	var me := g.you.position
	to.y = 0.0
	if to.distance_to(me * Vector3(1, 0, 1)) < 0.01: # it's to stay right where it is
		away = 0.0
		there = 0.0
		stick(Vector2.ZERO)
		return
	if path.is_empty() or n % 30 == 0 or for_.distance_to(to) > 0.8:
		path = g.place.path(me, to)
		for_ = to
	while not path.is_empty() and Vector2(path[0].x - me.x, path[0].z - me.z).length() < 0.3: path.remove_at(0)
	var d: Vector3 = (path[0] if not path.is_empty() else to) - me
	d.y = 0.0
	var far := me.distance_to(to * Vector3(1, 0, 1) + Vector3(0, me.y, 0))
	moved += dt
	if away > 0.0: # in and out of the elevator
		away -= dt
		d = -d.normalized() if d.length() > 0.1 else Vector3(1, 0, 0)
	elif far < 1.2:
		there += dt
		if there > 6.0:
			there = 0.0
			away = 1.2
			if loud: tell("STANDING ABOUT")
	else: there = 0.0
	if was.distance_to(me) > 0.5:
		was = me
		moved = 0.0
	elif moved > 2.5 and far > 1.2: # it's caught on something, so it tries going round, as you would
		moved = 0.0
		dodge = 14
		side = -side
	if dodge > 0:
		dodge -= 1
		d = d.normalized().rotated(Vector3.UP, 1.3 * side)
	trigger(gait == "run" or gait == "mixed" and (n / 200) % 2 == 0)
	if mouse: return _point(to)
	var v := Vector2(d.x - d.z, d.x + d.z).normalized() if d.length() > 0.12 else Vector2.ZERO
	stick(v * g.steer) # when it's all back to front, you soon learn


## Nothing else there that'd be used instead.
func _only_ground(at: Vector2, want: String) -> bool:
	for id: String in g.place.things:
		if id != want and g.story.usable(id) and g.stage.to_screen(g.place.things[id].at + Vector3(0, 0.7, 0)).distance_to(at) < 62.0: return false
	return true


## Clicks where it wants to go, or as near as it can see.
func _point(to: Vector3) -> void:
	var after: bool = g.story.now.has("bot")
	if not after and n - clicked < (25 if g.route.is_empty() else 70): return
	var seen := get_viewport().get_visible_rect().grow(-70.0)
	var want := _wanted(g.story.now)
	var up := Vector3(0, g.you.position.y, 0)
	var at := g.stage.to_screen(to + up)
	if want != "" and g.place.things.has(want) and g.place.things[want].at.distance_to(to) < 1.5: at = g.stage.to_screen(g.place.things[want].at + Vector3(0, 0.7, 0))
	if not seen.has_point(at):
		var me := g.you.position
		for q: Vector3 in [me + ((to - me) * Vector3(1, 0, 1)).limit_length(4.0)] + Array(path):
			var c := g.stage.to_screen(q * Vector3(1, 0, 1) + up)
			if seen.has_point(c) and (_only_ground(c, want) or not seen.has_point(at)): at = c
	if after: # somebody: it's held down, and they're followed
		if let_go > 0 and n % 5 == 0: _aim(at_edge(at))
		elif let_go < 0: click(at_edge(at), MOUSE_BUTTON_LEFT, 90)
		return
	click(at_edge(at), MOUSE_BUTTON_LEFT, 3 if randf() < 0.7 else 40) # now and then it's held down


# ---------------------------------------------------------------- what it makes of it

func _finished() -> bool:
	if not stays.is_empty(): return stays.all(func(k: String) -> bool: return g.story.cabins.visits(k) >= 3)
	if not nights.is_empty(): return g.story.nights.had(nights[-1])
	return int(G.flags.get("rested", 0)) >= rounds


func _wrong(what: String) -> void:
	bad.append("%s (%s)" % [step, what])
	tell("WRONG, " + what)
	g.busy = maxi(g.busy, 0)


## Whatever it couldn't do, the next thing's worth a look.
func _on_with_it() -> void:
	var i: int = g.story.index.get(step, -1) + 1
	if not each or i <= 0 or i >= g.story.steps.size() or not stays.is_empty(): return done()
	still = 0.0
	began = G.seconds
	for c in g.ui.over.get_children(): c.free()
	g.ui.hush()
	step = ""
	_land(g.story.steps[i].id)


func tell(what: String) -> void:
	var p := g.you.position.snappedf(0.1) if g.you else Vector3.ZERO
	print("%s: %s in %s at %s, wants '%s', near '%s', arrow %s, busy %d, over %s, talk %s, black %.1f, on foot %s, way %s" % [what, step, G.place, p, _wanted(g.story.now) if g.place and not g.story.now.is_empty() else "", g.near, g.ui.target, g.busy, g.ui.over.get_children(), g.ui.talk.visible, g.ui.black.color.a, g.riding == null, path.slice(0, 3)])
	if g.story.now.has("bot"): print("   bot ", g.story.now.bot.call(), " steer ", g.steer, " push ", g.push)


func done() -> void:
	ready_ = false
	print("PERSON %s at %s after %d s. %s%s" % ["PASSED" if bad.is_empty() else "FAILED", step, G.seconds, "WRONG: %s. " % [bad] if not bad.is_empty() else "", "SLOW: %s" % [slow] if not slow.is_empty() else ""])
	get_tree().quit(bad.size())
