extends Node
## Plays with a pretend controller: the title, making a housekeeper, walking, talking, the bag, settings, the small games,
## the cart's tools, saving and loading.
## godot --headless --fixed-fps 60 --path game res://tests/hands.tscn [-- --film=folder, for pictures of every page]

var g: Game
var bad := 0
var film := ""


func check(ok: bool, what: String) -> void:
	print(("ok    " if ok else "WRONG ") + what)
	if not ok: bad += 1


func frames(n: int) -> void:
	for i in n: await get_tree().process_frame


func snap(what: String) -> void:
	if film == "": return
	await frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [film, what], 0.9)


func press(b: JoyButton) -> void:
	if b in [JOY_BUTTON_A, JOY_BUTTON_B] and g and g.ui and g.ui._asking and page() == null: # a question wants a moment before it's answered
		while g.ui._asking and g.ui._asked < 0.4: await frames(1)
	for held: bool in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.pressed = held
		Input.parse_input_event(e)
		await frames(2)


func down(b: JoyButton, held: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = held
	Input.parse_input_event(e)


## Goes down a menu to the row that says that, and picks it.
func pick(label: String, then := JOY_BUTTON_A) -> void:
	var m := page() as Mini.Menu
	for i in m.rows.size():
		var s: String = m.rows[m.at_][0].call() if m.rows[m.at_][0] is Callable else m.rows[m.at_][0]
		if s.begins_with(label):
			await press(then)
			return
		await press(JOY_BUTTON_DPAD_DOWN)
	check(false, "there's a row called " + label)


func stick(v: Vector2) -> void:
	for a in 2:
		var e := InputEventJoypadMotion.new()
		e.axis = [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y][a]
		e.axis_value = v[a]
		Input.parse_input_event(e)


func page() -> Mini:
	return g.ui.over.get_child(-1) if g.ui.over.get_child_count() else null


## Reads on through whatever is being said, until you can walk again or a page opens.
func read_on(limit := 60) -> void:
	for i in limit * 6:
		if g.ui.over.get_child_count() > 0: return
		if g.busy == 0 and g.playing:
			await frames(3)
			if g.busy == 0: return
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		else: await frames(10)


func jump(id: String, with := {}) -> void:
	for c in g.ui.over.get_children(): c.free()
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.step_id = id
	G.flags.merge(with, true)
	G.save()
	g.begin(true)
	await frames(60)
	await read_on()


## Stands you right in front of something.
func beside(id: String) -> void:
	var q: Dictionary = g.place.things[id]
	g.put_you(q.at + Vector3(0.7, 0, 0.7), 225.0)
	await frames(6)


func _ready() -> void:
	Howto.told = true
	process_mode = PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--film="): film = a.get_slice("=", 1)
		if a.begins_with("--up="): Doorstep.only = a.get_slice("=", 1)
	G.path = "user://hands.json"
	_forget()
	Record.path = "user://hands-record.json"
	Record.all = {"v": 1}
	g = load("res://main.tscn").instantiate()
	add_child(g)
	await frames(150)
	check(page() is Game.TitlePage and page().rows.size() == 4, "the title is showing, with nothing to go back to")
	await snap("title")
	var only := "" # one part of it, by name
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): only = a.get_slice("=", 1)
	# harder, doorsteps and errands are long, and are only done when they're asked for: the checks ask for them by themselves
	var some := only.split(",")
	var parts: Array[Callable] = [ # one to a line, so two people can each add one
		making,
		pages,
		sticks,
		pushing,
		finds,
		games,
		howto,
		seats,
		odd,
		little,
		dusk,
		night_window,
		twists,
		others,
		cart,
		riding,
		nudging,
		quick,
		left,
		facts,
		endings,
		saving,
		oneday,
		again,
		motel,
		jobs,
		cabinet,
		unlike,
		street,
		days,
		mapped,
		resting,
		clicking,
		strolling,
		calling,
		borrowed,
		harder,
		doorsteps,
		errands,
		valley,
		hem,
	]
	if only != "" and not some[0] in ["making", "pages"]: await jump("maureen")
	for part in parts:
		if only == "" and not part in [harder, doorsteps, errands] or part.get_method() in some or only == "pages" and part == making: await part.call()
	_forget()
	print("HANDS PASSED" if bad == 0 else "HANDS FAILED: %d" % bad)
	get_tree().quit(bad)


func _forget() -> void:
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("hands") and ".json" in f: DirAccess.remove_absolute("user://" + f)
	G.wipe()


func making() -> void:
	await press(JOY_BUTTON_A)
	await frames(40)
	check(page() is Maker, "a new housekeeper gets made")
	check((page() as Maker).rows[(page() as Maker).at][0] == "done", "somebody who'd rather just begin can")
	await press(JOY_BUTTON_DPAD_DOWN) # round from the bottom to the top
	await press(JOY_BUTTON_A)
	await frames(4)
	check(page() is Slots.Naming, "A on the name opens the letters")
	var spell := page() as Slots.Naming
	spell.name_ = Array("Megan     ".split(""))
	await press(JOY_BUTTON_A)
	await frames(4)
	check(page() is Maker and (page() as Maker).called == "Megan", "and any name at all can be spelled")
	await press(JOY_BUTTON_B)
	await frames(10)
	check(page() is Game.TitlePage and g.busy == 0, "B goes back to the title")
	await press(JOY_BUTTON_A)
	await frames(40)
	var m := page() as Maker
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_DPAD_DOWN)
	var was: int = m.pick.skin
	await press(JOY_BUTTON_DPAD_RIGHT)
	check(m.pick.skin == was + 1, "right changes a thing")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(m.pick.skin == was, "left changes it back")
	await press(JOY_BUTTON_X)
	check(m.at == m.rows.size() - 2, "X is a surprise")
	await frames(20)
	await snap("maker")
	for k: String in m.pick: # nothing in the lists can break the person
		for i in m.list(k).size():
			m.pick[k] = i
			m.dress()
	check(true, "every choice can be worn")
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_A)
	await frames(60)
	check(G.called != "" and not G.looks.is_empty() and g.playing, "and starts work, called " + G.called)
	await read_on()
	check(g.busy == 0 and g.story.now.id == "maureen", "the first morning begins")
	await snap("first")


func pages() -> void:
	var from := g.you.position
	stick(Vector2(0.7, 0.7))
	await frames(30)
	stick(Vector2.ZERO)
	await frames(4)
	check(g.you.position.distance_to(from) > 0.6, "the stick walks you")
	check("A" == Controls.key("use"), "hints name the controller's buttons")
	await press(JOY_BUTTON_Y)
	check(page() is Bag, "Y opens the bag")
	await snap("bag-empty")
	for id: String in Keeps.ALL: if not G.has(id): G.keeps.append(id)
	await snap("bag-full")
	await press(JOY_BUTTON_DPAD_RIGHT)
	check((page() as Bag).at == 1, "and you can look through it")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await press(JOY_BUTTON_A)
	check((page() as Bag).tab == 1 and (page() as Bag).big, "a postcard gets looked at")
	await press(JOY_BUTTON_B)
	await snap("bag-cards")
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	await snap("bag-notes")
	await press(JOY_BUTTON_B)
	await frames(4)
	check(page() == null and g.busy == 0, "B shuts it")
	G.keeps = []
	await press(JOY_BUTTON_START)
	check(page() is Mini.Menu, "start pauses")
	await snap("pause")
	await pick("What was said")
	check(page() is Said and not Said.lines.is_empty(), "what was said can be read again")
	await snap("said")
	await press(JOY_BUTTON_B)
	await frames(4)
	await pick("Settings")
	check(page().head == "Settings", "settings open")
	await snap("settings")
	await buttons()
	await pick("Arrow", JOY_BUTTON_DPAD_RIGHT)
	check(not Settings.arrow, "right changes a setting")
	Settings.arrow = true
	var hard := Settings.level
	for q: Array in [[0, 0.75, 1.5], [1, 1.0, 1.0], [2, 1.155, 0.816], [3, 1.333, 0.667]]:
		Settings.level = q[0]
		check(absf(Settings.by(0.75, 1.0) - q[1]) < 0.01 and absf(Settings.by(1.5, 1.0) - q[2]) < 0.01, "challenge: " + Settings.LEVELS[q[0]][0])
	Settings.level = hard
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_B)
	await frames(4)
	check(page() == null and g.busy == 0 and not get_tree().paused, "and B goes all the way back")
	# the map, and going by it
	await jump("room5")
	await press(JOY_BUTTON_BACK)
	check(page() is Bag and (page() as Bag).tab == 3, "View opens the map")
	await snap("map")
	var stood := g.you.position
	await press(JOY_BUTTON_A)
	check(page() is Bag, "and nothing on it takes you anywhere")
	await press(JOY_BUTTON_BACK)
	await frames(60)
	check(page() == null and g.busy == 0 and g.you.position.distance_to(stood) < 0.1, "View shuts it, and you're where you were")
	# the wire comes out, and goes back in
	Input.joy_connection_changed.emit(0, false)
	await frames(4)
	check(get_tree().paused and page() is Mini.Menu and "controller" in page().sub, "a controller that's gone stops everything, and says why")
	Input.joy_connection_changed.emit(0, true)
	await frames(4)
	await press(JOY_BUTTON_A)
	await frames(4)
	check(page() == null and not get_tree().paused, "and it carries on when it's back")
	await settings()
	await jump("maureen")
	g.put_you(g.place.things["@Maureen"].at * Vector3(1, 0, 1) + Vector3(0, 0, 2.1), 180.0) # your own side of the desk
	await frames(60)
	check(g.near == "@Maureen", "and there's somebody to talk to (%s)" % g.near)
	# stopping in the middle of something
	await press(JOY_BUTTON_A)
	await frames(10)
	var words: String = g.ui.talk_text.text
	await press(JOY_BUTTON_START)
	check(get_tree().paused and page() is Mini.Menu and g.ui.talk.visible, "start pauses in the middle of a sentence")
	await press(JOY_BUTTON_B)
	await frames(4)
	check(not get_tree().paused and g.ui.talk_text.text == words, "and it's picked up again")
	await read_on()


## Every row on the settings page does something you'd notice, and it's still so the next time.
## A real stick: never quite straight, and never quite still.
func shove(v: Vector2, long: int) -> void:
	for i in long:
		stick(v + Vector2(sin(i * 1.7), cos(i * 2.3)) * 0.06)
		await frames(1)
	stick(Vector2.ZERO)
	await frames(3)


func sticks() -> void:
	await press(JOY_BUTTON_START)
	await pick("Settings")
	await frames(3)
	var m := page() as Mini.Menu
	m.at_ = 0
	await shove(Vector2(0.3, 0.9), 14)
	check(m.at_ == 1, "a crooked push of a real stick is one row down, and nothing sideways")
	await shove(Vector2(0.0, 0.95), 70)
	check(m.at_ > 4, "holding it runs on")
	await shove(Vector2(0.0, 0.95), 260)
	check(m.at_ == m.rows.size() - 1, "and stops at the end")
	await shove(Vector2(0.0, 0.95), 14)
	check(m.at_ == 0, "and another push goes round")
	m.at_ = 1
	var was := Settings.music
	Settings.music = 0.0
	down(JOY_BUTTON_DPAD_RIGHT, true)
	await frames(80)
	down(JOY_BUTTON_DPAD_RIGHT, false)
	await frames(3)
	check(Settings.music > 0.35, "the music goes on getting louder while you hold it")
	Settings.music = was
	await press(JOY_BUTTON_B)
	await press(JOY_BUTTON_B)
	check(page() == null and not get_tree().paused, "and out")
	var bed := Small.Bed.new()
	g.play(bed)
	await frames(60)
	check(g.way_out() and g.ui.leave.text != "", "a small game says there's a way out")
	await press(JOY_BUTTON_B)
	await frames(3)
	check(get_tree().paused and page() is Mini.Menu, "B's the way out of it")
	await press(JOY_BUTTON_B)
	await frames(3)
	check(not get_tree().paused and is_instance_valid(bed) and not bed.ended, "B again, and it's still there")
	await press(JOY_BUTTON_B)
	await pick("Skip this bit")
	for i in 600:
		if not g.way_out() and page() == null: break
		await frames(1)
	check(page() == null, "and it can be skipped")
	g.play(Tucked.new()) # the one that's won by not pressing anything
	await frames(60)
	await press(JOY_BUTTON_B)
	await frames(3)
	check(get_tree().paused, "even the one where you don't press anything")
	await pick("Skip this bit")
	for i in 600:
		if not g.way_out() and page() == null: break
		await frames(1)
	check(page() == null, "and that's skipped too")


## Something that wants pushing somewhere: the arrow's on it till you've got to it, and then on where it goes.
func pushing() -> void:
	await jump("room5")
	var home := Vector3(60, 0, 20)
	var was: Dictionary = g.story.now
	var it := Node3D.new()
	g.place.add_child(it)
	g.story.now = {"id": "x", "live": true, "arrow": func() -> Vector3: return home}
	for far: float in [14.0, 5.0]:
		it.position = g.you.position + Vector3(far, 0, 0)
		g.story.herd(it, home, 0.01)
		g.story._arrow()
		check((g.ui.target as Vector3).distance_to(home if far < 6.0 else it.position) < 3.0, "the arrow's on the right one of them, from %d away" % far)
	it.free()
	g.story.now = was
	await jump("bag_ride") # a corner cut, the whole way down
	var d := g.story.dream()
	var arrow_ok := true
	for i in range(0, 60):
		if g.story.now.id != "bag_ride" or d._done >= d._track.size(): break
		var next: int = mini(d._done + (2 if d._done % 5 == 3 else 0), d._track.size() - 1)
		arrow_ok = arrow_ok and d._ahead().distance_to(d._track[d._done][0]) < 0.1
		g.put_you(d._track[next][0])
		await frames(3)
	check(d._done >= d._track.size() and arrow_ok, "a zipper does itself up past a corner that's been cut (%d of %d)" % [d._done, d._track.size()])
	await read_on()


## Something found, whose it is, and which of it all the arrow goes after.
func finds() -> void:
	await jump("room5")
	G.day = 6 # they aren't all lost on the first day
	g.story.town._lost()
	G.day = 1
	await beside("lost_camera")
	await press(JOY_BUTTON_A)
	await read_on()
	await frames(4)
	check(G.has("camera") and g.ui.extra.size() == 1, "a camera, and a pink arrow to whoever's missing it")
	var story := g.ui.target as Vector3
	var goal: String = g.ui.goal_label.text
	await press(JOY_BUTTON_Y)
	(page() as Bag).turn_to(2)
	var b := page() as Bag
	check(b.notes.any(func(q: Array) -> bool: return "Sol" in q[0] and "camera" in q[0]), "the notes say whose it is")
	await snap("notes")
	check(b.at == 1 and b.heading(0), "it's sorted, and the heading isn't what's picked")
	for i in 12: if not (b.at > 1 and b.can_follow(b.at)): await press(JOY_BUTTON_DPAD_DOWN)
	await snap("notes-follow")
	await press(JOY_BUTTON_A)
	check(b.followed(b.at), "and it can be picked for the arrow")
	for i in 40:
		await press(JOY_BUTTON_DPAD_UP if i > 20 else JOY_BUTTON_DPAD_DOWN)
		if b.heading(b.at): check(false, "a heading can't be stood on")
	await press(JOY_BUTTON_B)
	await frames(6)
	check(g.ui.target != story and "Sol" in g.ui.goal_label.text and g.ui.extra.is_empty(), "so the yellow arrow goes there, and the corner says so")
	G.save()
	g.begin(true)
	await frames(60)
	await read_on()
	check("Sol" in g.ui.goal_label.text, "it's still picked after coming back")
	await beside("@Sol")
	await press(JOY_BUTTON_A)
	await read_on()
	await frames(6)
	check(G.did("back_camera") and g.ui.goal_label.text == goal and not G.flags.has("follow"), "and once it's given back it's the story again")


func settings() -> void:
	var was := {}
	for k: String in Settings.USUAL: was[k] = Settings.get(k)
	for q: Array in [["Music", "music", func() -> Variant: return Sound._db(Settings.music)], ["Sounds", "sound", func() -> Variant: return Sound._db(Settings.sound)], ["People talk", "reading", func() -> Variant: g.ui.say("You", "Hm."); g.ui.hush(); return g.ui.speed],
			["Bigger words", "big", func() -> Variant: return get_window().content_scale_factor], ["Dots", "pixels", null], ["Outlines", "outlines", func() -> Variant: return g.stage._edge.visible],
			["Challenge", "level", func() -> Variant: return Settings.by(1.5, 1.0)], ["Arrow", "arrow", func() -> Variant: return UI.arrowed()], ["Run", "run_on", null], ["Repeat beds", "quick_bed", null], ["Rumble", "rumble", null], ["Smoothness", "speed", null], ["Full screen", "full", null], ["Wobbles", "wobble", null]]:
		await press(JOY_BUTTON_START)
		await pick("Settings")
		await frames(3)
		var inside: String = {"pixels": "Picture", "outlines": "Picture", "speed": "Picture", "full": "Picture", "wobble": "Picture", "run_on": "Walking", "quick_bed": "Walking", "rumble": "Walking"}.get(q[1], "")
		if inside != "": await pick(inside)
		await frames(3)
		var before: Variant = q[2].call() if q[2] else null
		var had: Variant = Settings.get(q[1])
		await pick(q[0], JOY_BUTTON_DPAD_LEFT)
		await frames(3)
		check(Settings.get(q[1]) != had and (q[2] == null or q[2].call() != before), "%s changes, and so does the game" % q[0])
		var f := ConfigFile.new()
		check(f.load(Settings.PATH) == OK and f.get_value("game", q[1]) == Settings.get(q[1]), "and it's kept")
		if inside != "": await press(JOY_BUTTON_B)
		await press(JOY_BUTTON_B)
		await press(JOY_BUTTON_B)
		await frames(3)
	for k: String in was: Settings.set(k, was[k])
	Settings.save()


## The controls page, from the top of Settings: what's on it, moving things about, and putting them back.
func buttons() -> void:
	await pick("Controls")
	await frames(3)
	check(page() is ButtonsPage, "the controls are in the settings")
	await snap("buttons")
	var p: ButtonsPage = page()
	for a: String in Controls.KEYS:
		check(a in ButtonsPage.WALK or ButtonsPage.LIST.any(func(l: Array) -> bool: return l[0] == a), "the controls page has " + a)
	while ButtonsPage.LIST[p.row][0] != "tool": await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	check(p.asking, "A asks for the new button")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(p.asking, "the d-pad can't be had")
	await press(JOY_BUTTON_Y)
	check(not p.asking and Controls.button("tool", 1) == JOY_BUTTON_Y and Controls.button("bag", 1) == JOY_BUTTON_X, "the tool moves to Y, and what was there gets X")
	check(Controls.key("tool") == "Y" and Controls.words("{bag}") == "X", "and the words on screen follow")
	await snap("buttons-moved")
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_Y
	e.pressed = true
	check(e.is_action_pressed("g_tool") and not e.is_action_pressed("g_bag"), "Y does it")
	Controls.put("use", 1, JOY_BUTTON_X)
	Controls.put("run", 1, JOY_BUTTON_LEFT_SHOULDER)
	Controls.put("tool", 0, KEY_SPACE)
	var on := {}
	for a: String in Controls.KEYS:
		if Controls.button(a, 1) >= 0 and a not in Controls.PAGES:
			check(not on.has(Controls.button(a, 1)), a + " has a button to itself")
			on[Controls.button(a, 1)] = a
	var k := InputEventKey.new()
	k.physical_keycode = KEY_SPACE
	k.pressed = true
	check(k.is_action_pressed("g_tool") and not k.is_action_pressed("g_use"), "a spare key goes to whoever asks for it")
	k.physical_keycode = KEY_ENTER
	check(k.is_action_pressed("g_use"), "Enter always works")
	Settings._ready()
	Controls.set_up()
	check(Controls.button("tool", 1) == JOY_BUTTON_Y, "it's kept for next time")
	while p.row != ButtonsPage.LIST.size(): await press(JOY_BUTTON_DPAD_DOWN)
	for i in 2: await press(JOY_BUTTON_X)
	check(Controls.button("tool", 1) == JOY_BUTTON_X and Controls.button("use", 1) == JOY_BUTTON_A and Settings.buttons.is_empty(), "and it can all be put back")
	await press(JOY_BUTTON_B)
	await frames(4)


## The ones where it isn't a needle.
func others() -> void:
	var score := [-1.0]
	var run := func(m: Mini) -> void:
		score[0] = -1.0
		score[0] = await g.play(m)
	var kept := G.flags.duplicate(true)
	var odd := []
	for k: String in Beds.OWN: # each dream's bed is its own, never the same way twice running, and quick once it's been done
		G.flags["last_bed"] = ""
		G.flags.erase("dream_" + k)
		var first := Beds.make("Walt", k)
		var second := Beds.make("Walt", k)
		G.flags["dream_" + k] = true
		var third := Beds.make("Walt", k)
		Settings.quick_bed = false
		var slow := Beds.make("Walt", k)
		Settings.quick_bed = true
		if first.o.way != Beds.OWN[k][0] or not second.o.way in Beds.WAYS or second.o.way == first.o.way and k != "bag" or not third is Beds.Quick or slow is Beds.Quick: odd.append(k)
		for m: Mini in [first, second, third, slow]: m.free()
	G.flags = kept
	check(odd.is_empty() and Beds.OWN.size() >= 38, "every bed's made its own way, and quickly the next time %s" % [odd])
	run.call(Small3.Carry.new({"n": 11}))
	await frames(60)
	var tea := page() as Small3.Carry
	var secs := 0
	for i in 7200:
		if tea.ended: break
		stick(Vector2(0.5 if tea.to_edge() < 0.035 else 0.85, 0))
		await frames(1)
		secs = i / 60
	stick(Vector2.ZERO)
	await frames(90)
	check(score[0] == 1.0, "eleven cups can be carried softly, in %d seconds" % secs)
	run.call(Small3.Carry.new({"n": 11}))
	await frames(60)
	tea = page() as Small3.Carry
	stick(Vector2.RIGHT)
	var spilled := 0
	for i in 3600:
		if tea.ended: break
		await frames(1)
		spilled = tea.drops
	stick(Vector2.ZERO)
	await frames(90)
	check(spilled > 0 and score[0] > 0.0, "and at a run some of it's spilled, %d times, and you still get there" % spilled)
	run.call(Small3.Stoke.new({}))
	await frames(60)
	var fire := page() as Small3.Stoke
	var fed := 0
	for i in 7200:
		if fire.ended: break
		fed = fire.n
		if fire.room() and fire.toss <= 0.0: await press(JOY_BUTTON_A)
		await frames(1)
		secs = i / 60
	await frames(90)
	check(score[0] == 1.0, "a fire can be fed, in %d seconds, with %d things" % [secs, fed])
	run.call(Small3.Ease.new({"rounds": [["One", 0.88], ["Two", 0.74], ["Three", 0.62]]}))
	await frames(60)
	var arm := page() as Small3.Ease
	var on := false
	for i in 7200:
		if arm.ended: break
		var want := arm.strain < arm.most() - (0.06 if on else 0.2)
		if want != on or arm.held != on: down(JOY_BUTTON_A, want)
		on = want
		await frames(1)
		secs = i / 60
	down(JOY_BUTTON_A, false)
	await frames(100)
	check(score[0] == 1.0, "an elbow can be eased, in %d seconds" % secs)
	run.call(Small3.Ease.new({"rounds": [["One", 0.88], ["Two", 0.74]]}))
	await frames(60)
	arm = page() as Small3.Ease
	down(JOY_BUTTON_A, true)
	for i in 600:
		await frames(1)
		if arm.slips == 1 and arm.hurt <= 0.0: break
	await frames(30)
	check(arm.held and arm.strain > 0.1, "and somebody who never lets go isn't left with nothing happening")
	down(JOY_BUTTON_A, false)
	arm.end(1.0)
	await frames(20)
	run.call(Small3.Tone.new({"rounds": [["One", "e8483a"], ["Two", "f0b030"], ["Three", "4ac878"]]}))
	await frames(60)
	var lamp := page() as Small3.Tone
	for i in 7200:
		if lamp.ended: break
		if lamp.show <= 0.0 and lamp.pause <= 0.0:
			var off: float = lamp.want[lamp.n] - lamp.k
			stick(Vector2(clampf(off * 6.0, -1.0, 1.0) if absf(off) > 0.05 else 0.0, 0))
			if absf(off) <= 0.06: await press(JOY_BUTTON_A)
		await frames(1)
		secs = i / 60
	stick(Vector2.ZERO)
	await frames(60)
	check(score[0] == 1.0, "a tone can be found again, in %d seconds" % secs)
	run.call(Small3.Hush.new({"rounds": ["One.", "Two.", "Three."]}))
	await frames(60)
	var room := page() as Small3.Hush
	await frames(30)
	await press(JOY_BUTTON_A)
	check(room.pause > 0.0 and not room.good and "soon" in room.said, "too soon is too soon")
	while room.pause > 0.0: await frames(1)
	room.clock = room.last() + 0.12 + room.wide() + 0.05
	room._go()
	check(not room.good and "late" in room.said and room.went == [false], "too late isn't too soon, and a round that's lost shows it")
	room.n = 0
	room.hits = 0
	room.went = []
	room.again = false
	room.pause = 0.0
	room._deal()
	for i in 7200:
		if room.ended: break
		if room.pause <= 0.0 and room.lean.min() >= 1.0 and room.ready_(): await press(JOY_BUTTON_A)
		await frames(1)
		secs = i / 60
	await frames(60)
	check(score[0] == 1.0, "a pause can be held till everybody's leaning in, in %d seconds" % secs)
	run.call(Small3.Horn.new({"rounds": [2, 3, 4, 5]}))
	await frames(60)
	var horn := page() as Small3.Horn
	for i in 7200:
		if horn.ended: break
		if not horn.listening() and horn.bye <= 0.0:
			var long_: bool = horn.tune[horn.mine.size()] == 1
			down(JOY_BUTTON_A, true)
			await frames(36 if long_ else 8)
			down(JOY_BUTTON_A, false)
			await frames(8)
		await frames(1)
		secs = i / 60
	await frames(90)
	check(score[0] == 1.0, "long ones and short ones can be said back, in %d seconds" % secs)
	run.call(Small.Choir.new({"rounds": [3, 4, 5], "grow": true}))
	await frames(10)
	var choir := page() as Small.Choir
	var tunes := {}
	var slips := 0
	for i in 5000:
		if choir.ended: break
		tunes[choir.line.size()] = choir.line.duplicate()
		slips = choir.slips
		if choir.showing >= choir.line.size(): await press([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][choir.line[choir.got]])
		await frames(1)
	await frames(120)
	check(slips == 0 and score[0] == 1.0 and tunes[5].slice(0, 3) == tunes[3] and tunes[5].slice(0, 4) == tunes[4], "a tune can grow, and it's the same one")


## Kit's odd shelf: one thing at a time, a new one every few days, and yours for good if you take it home.
## Small things that went wrong once, one after the other.
func little() -> void:
	await jump("needle")
	# somebody else's settings stay theirs, whatever's been turned on the title page
	var kept := {}
	for k: String in Settings.THEIRS: kept[k] = Settings.get(k)
	Settings.level = 2
	Settings.note_theirs(true)
	g.playing = false
	var loud: float = Settings.music
	Settings.music = 0.3
	Settings.save()
	G.flags["ways"] = {"level": 0, "reading": 2}
	Settings.take_theirs()
	check(Settings.level == 0 and Settings.reading == 2, "turning the music down on the title doesn't touch how hard somebody else's game is")
	Settings.reading = 3
	Settings.save()
	G.flags["ways"] = {"level": 1, "reading": 1}
	Settings.take_theirs()
	check(Settings.level == 1 and Settings.reading == 3, "and what was changed there does go along")
	Settings.music = loud
	for k: String in kept: Settings.set(k, kept[k])
	g.playing = true
	Settings.save()
	# out of the page of buttons with the button that means out
	var b := ButtonsPage.new({"back": func() -> void: pass})
	g.ui.over.add_child(b)
	await frames(10)
	b.hand = 1
	b.row = ButtonsPage.LIST.find_custom(func(q: Array) -> bool: return q[0] == "use")
	b.choose()
	await press(JOY_BUTTON_B)
	check(not b.asking and Controls.button("use", 1) == JOY_BUTTON_A and Controls.button("back", 1) == JOY_BUTTON_B, "B gets you out of picking a button, and nothing's moved")
	b.free()
	# a name with a W and an S in it, on the keys
	var m := Maker.new({"called": ""})
	g.ui.over.add_child(m)
	await frames(4)
	m.at = 0
	for c in "WES":
		var e := InputEventKey.new()
		e.keycode = OS.find_keycode_from_string(c)
		e.physical_keycode = e.keycode
		e.unicode = c.unicode_at(0)
		e.pressed = true
		m._input(e)
	check(m.called == "WES" and m.at == 0, "somebody can be called Wes (%s)" % m.called)
	m.free()
	# down with a mouse, as well as up
	var ways := []
	var menu := Mini.Menu.new({"rows": [[func() -> String: return "Music", func(way: int) -> void: ways.append(way), 1]], "back": func() -> void: pass})
	g.ui.over.add_child(menu)
	await frames(4)
	for x: float in [-48.0, -26.0, -200.0]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		e.position = Vector2(menu.row_rect(0).end.x + x, menu.row_rect(0).get_center().y)
		menu._input(e)
	check(ways == [-1, 1, 1], "the < turns it down, and the rest of the row turns it up (%s)" % [ways])
	menu.free()
	# the bed doesn't make itself, and Biscuit's has a ball under it
	for i in 8:
		var bed := Beds.of("lumps", {"who": "", "key": "tide"})
		g.ui.over.add_child(bed)
		await frames(20)
		if bed.lumps.size() < 5 or bed.lumps.any(func(l: Array) -> bool: return l[1] < 1.0): check(false, "the lumps are flattening themselves")
		bed.free()
	check(Beds.OWN.keys().all(func(k: String) -> bool: return g.story.dreams.has(k) or ResourceLoader.exists("res://cabins/%s.gd" % k) or ResourceLoader.exists("res://nights/%s.gd" % k)) and Beds.UNDER.keys().all(func(k: String) -> bool: return Beds.OWN.has(k)), "every way of making a bed is some dream's")
	# what's plugged in goes quiet when the lights are out
	check(not Earshot._off(60.0), "and the street's humming")
	# the stories people tell after the ending wait for you, and the title lets you start again from anywhere after it
	var was := [G.day, G.flags.duplicate(true)]
	G.day = Days.DONE
	G.flags["rested"] = 9
	G.flags.erase("told_tales")
	G.flags["tales"] = 3 # that's how many have been told by the fire, and it's nothing to do with this
	var tale: Array = After2.TALE["Walt"]
	check(After.lines("Walt") == tale.slice(0, 2), "nine days after, Walt's story's still at the beginning")
	var as_was: Variant = G.flags.get("favors", {}).duplicate(true)
	G.flags.erase("favors")
	check(After._as_it_went("Walt") == After.TALK["Walt"] and not After._as_it_went("Sol").any(func(l: String) -> bool: return "camera" in l), "nobody's sold what they're still looking for")
	G.flags["favors"] = {"chair": {"n": 8}, "sol": {"n": 4}}
	check(not After._as_it_went("Walt").any(func(l: String) -> bool: return "making a chair" in l) and After._as_it_went("Sol").any(func(l: String) -> bool: return "camera" in l), "and once a chair's made it's been made")
	G.flags["favors"] = as_was
	G.flags["night"] = "you"
	G.flags["fixed"] = {"cabin1": true, "cabin2": true}
	G.flags.erase("stayed")
	check(g.story.cabins.doors().is_empty(), "there's no work on the day off")
	G.flags.erase("night")
	check(not g.story.cabins.doors().is_empty(), "and there is again after it")
	After2.heard("Walt", tale[0])
	check(After.lines("Walt") == tale.slice(0, 2), "and what he says today doesn't change under you")
	G.flags["rested"] = 12
	check(After.lines("Walt") == tale.slice(1, 3), "it goes on from the part you heard")
	for n in tale.size():
		G.flags["rested"] = 13 + n
		for l: Variant in After.lines("Walt"): After2.heard("Walt", l)
	check(int(G.flags.told_tales.Walt[0]) == tale.size() and int(G.flags.tales) == 3 and After.lines("Walt")[0] in After.TALK["Walt"], "and when it's over, it's over")
	check(Again.can({"step_id": "x_sea_haul", "flags": {"fifteen": true}}) and not Again.can({"step_id": "room5", "flags": {}}), "it can all be done again from the middle of a late chapter, and not before the end")
	G.day = was[0]
	G.flags = was[1]
	# a card on a door's there when its room is, and going in and out of a building doesn't bring it back
	var cards: Array = g.story.town._cards
	var right := func() -> bool: return cards.all(func(c: Array) -> bool: return c[2].visible == (Doors.at(g.story, c[0])[0] == c[1]))
	check(cards.size() == 8 and right.call(), "there's a card on the doors that say there is")
	for id: String in g.place.houses:
		g.place._open_house(id, true)
		g.place._open_house(id, false)
	check(right.call(), "and only on those")
	# what tips are for: paint that's yours stays yours, and postcards aren't gone by the end of the week
	was = [G.day, G.flags.duplicate(true), G.keeps.duplicate(), G.tips]
	G.keeps = []
	G.flags["cart"] = {"gold": true}
	G.flags.erase("paints")
	G.tips = 6.0
	check(g.story.week.owned() == ["gold"] and g.story.week.can_buy(), "there's something at Kit's for six dollars")
	G.flags["cart"] = {"pink": true}
	G.flags["paints"] = ["gold", "pink"]
	G.tips = 0.0
	check(not "gold" in g.story.week.new_() and not g.story.week.can_buy() and not g.story.week.sold_out(), "and gold's been paid for")
	G.flags.erase("fixed")
	for q: Array in [[1, 2], [4, 4], [15, 7], [40, 7]]:
		G.day = q[0]
		for i in 12: g.postcard()
		check(G.keeps.size() == q[1], "day %d: %d postcards at the most (%d)" % [q[0], q[1], G.keeps.size()])
	g.postcard(true)
	check(G.keeps.size() == 8, "and there's one left for each that was promised")
	check(g.new_card, "the next look in the bag's at the postcards")
	g.bag()
	await frames(4)
	check(not g.new_card, "and after that it isn't")
	for c in g.ui.over.get_children(): if c is Bag: c.end(1.0)
	await frames(10)
	G.flags["fixed"] = {"doors": true}
	check(g.story.fixup.again("doors") and not g.story.fixup.can("doors") and not g.story.fixup.again("sign"), "the doors can be done over, and only the doors")
	G.day = was[0]
	G.flags = was[1]
	G.keeps = was[2]
	G.tips = was[3]
	# after the four nights, what was put up and left behind is still there
	was = [G.flags.duplicate(true)]
	G.flags["nights"] = 4
	G.flags["night_last"] = int(G.flags.get("rested", 0))
	check("nail" in Signs.at("keys"), "there's a nail on the key board")
	g.story.nights.dress()
	check(g.place.things.has("snowman") and g.place.things.has("rabbit"), "the snowman's stayed, and so's the rabbit")
	G.flags = was[0]
	# somebody's own story and the ones by the fire are kept apart, whichever came first
	G.flags["rested"] = 9
	After2.heard("Walt", After2.TALE["Walt"][0])
	check(int(G.flags.get("tales", 0)) == 0 and After.lines("Walt").size() > 0, "you can still sit down by the fire after that")
	G.flags = was[0].duplicate(true)
	g.story.nights.dress()
	check(not g.place.things.has("snowman"), "and neither of them's there before it's happened")
	# nothing a side story puts out is on top of something else that's for pressing, or only one of the two can ever be used
	await jump("rest", {"nine": true, "twelve": true, "fifteen": true})
	G.day = Days.DONE + 4
	G.flags["fifteen"] = true
	G.flags["rooms"] = []
	was = [G.flags.duplicate(true)]
	var on_top := []
	for key: String in Favors.ALL:
		var f: Favor = g.story.favors.of(key)
		for i in range(1, f.steps.size() + 1):
			for hour: float in [12.0, 21.0]:
				G.hour = hour
				G.flags["favors"] = {key: {"n": i, "day": 1}}
				g.story.favors.dress()
				for id: String in g.place.things:
					if not id.begins_with("f_"): continue
					for other: String in g.place.things:
						if other == id or other.begins_with("@") or other == "yourbed" or not g.place.things[other].get("use", false): continue
						if ((g.place.things[id].at - g.place.things[other].at) * Vector3(1, 0, 1)).length() < 0.4 and not "%s on %s" % [id, other] in on_top: on_top.append("%s on %s" % [id, other])
	check(on_top.is_empty(), "everything a side story puts out can be got at %s" % [on_top])
	G.hour = 21.0
	for q: Array in [["pim", 6, "f_mint"], ["corners", 3, "f_corners"]]:
		G.flags["favors"] = {q[0]: {"n": q[1], "day": 1}}
		g.story.favors.dress()
		check(g.place.things.has(q[2]) and g.story.wants("yourbed"), "%s is on the bed, and every room's done" % q[2])
		g.story.use("yourbed") # the way the button goes
		for i in 400:
			if g.story.favors.of(q[0]).n() > q[1]: break
			await read_on()
		check(g.story.favors.of(q[0]).n() > q[1], "and it's what's on the bed that comes first (%s)" % q[2])
		while g.busy > 0: await read_on()
	G.flags = was[0]
	g.story.favors.dress()
	G.hour = 11.0
	# once it's over there's no day to wait for: every postcard but the promised ones can still turn up
	var cards_were := G.keeps.duplicate()
	G.day = Days.DONE
	for i in 40: g.postcard()
	check(Keeps.CARDS.filter(func(k: String) -> bool: return G.has(k)).size() == Keeps.CARDS.size() - g.promised(), "after the ending they keep coming, up to the ones that are promised")
	for q: String in Keeps.SOAPS: if not G.has(q): G.keeps.append(q)
	for i in 5: g.postcard()
	check(Keeps.CARDS.filter(func(k: String) -> bool: return G.has(k)).size() == Keeps.CARDS.size() - g.promised(), "and one more when a promise has been paid")
	G.keeps = cards_were
	g.ui.over.get_children().map(func(c: Node) -> void: c.free())
	# a card's signed by who's in town now, not by who was there when you were first asked
	var were: Variant = G.flags.get("trouble")
	G.flags["trouble"] = {"k": "card", "seed": 3, "day": g.story.rounds.season.rested(), "folk": ["Bev", "Nobody", "Walt", "Lou"]}
	if g.story.rounds.trouble.waiting():
		g.story.rounds.trouble.chat(g.story.rounds.trouble.who())
		await frames(30)
		check(not "Nobody" in G.flags.trouble.get("folk", []), "whoever's gone home isn't asked to sign %s" % [G.flags.trouble])
		for i in 60:
			if g.busy == 0: break
			await press(JOY_BUTTON_B if g.ui.over.get_child_count() > 0 else JOY_BUTTON_A)
	else: check(false, "there's a card to be signed")
	if were == null: G.flags.erase("trouble")
	else: G.flags["trouble"] = were
	G.flags["rooms"] = []
	g.story.rounds.to_bed()
	for i in 60:
		await frames(4)
		if g.ui._asking: break
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
	g.ui._pick(2)
	for i in 60:
		if G.hour == 20.0 and not g.ui.talk.visible and i > 40: break
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		await frames(4)
	check(G.hour == 20.0 and g.story.town.part() == "eve" and int(G.flags.get("rested", 0)) == int(was[0].get("rested", 0)), "you can put your feet up till it's dark, and it's still the same day")
	await jump("maureen")
	check(g.story.today.rows().is_empty() and g.story.town.notes().all(func(q: Array) -> bool: return not "diner" in q[0]), "nobody's told you about any rooms before you've got the job")


func odd()  -> void:
	await jump("needle")
	G.day = 4
	G.tips = 30.0
	g.story.town.chat("Kit") # not much of a chat, and then what you came for
	for i in 400:
		if g.ui._asking: break
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		else: await frames(5)
	check(g.ui._asking, "Kit gets to the cart the first time you ask")
	await jump("needle")
	var o: Odds = g.story.odds
	var p: Place = g.place
	G.tips = 30.0
	G.day = 4
	g.story.town.settle()
	check(o.out() == "fog" and p.things.has("odd_fog") and not p.things.has("oddbench"), "there's a jar on the odd shelf on day four")
	check(o.notes()[0][0].contains("something new"), "and it's in your notes")
	g.put_you(p.nearest_free(Odds.SHELF + Vector3(-1.1, 0, 0)))
	g.you.turn(PI / 2, true)
	await frames(6)
	check(g.near == "oddshelf", "you can get to it (%s)" % g.near)
	await press(JOY_BUTTON_A)
	for i in 100:
		if g.ui._asking: break
		await frames(5)
	await press(JOY_BUTTON_A)
	await read_on()
	check(G.tips == 24.0 and o.got() == ["fog"] and not p.things.has("odd_fog") and p.things.has("mine_fog"), "it's paid for, it's off the shelf, and it's in your room")
	g.put_you(p.nearest_free(p.things["mine_fog"].node.position * Vector3(1, 0, 1) + Vector3(-0.8, 0, 0)))
	g.you.turn(PI / 2, true)
	await frames(6)
	check(g.near == "mine_fog", "where you can try it (%s)" % g.near)
	await press(JOY_BUTTON_A)
	await read_on()
	check(o.out() == "", "the shelf's empty for the rest of those days")
	var seen := []
	for d in range(7, 40, 3):
		G.day = d
		g.story.town.settle()
		if o.out() == "": continue
		if not o.out() in seen: seen.append(o.out())
		o.settle()
		check(p.things.has("odd_" + o.out()), "day %d: %s" % [d, o.out()])
	check(seen.size() == Odds.ALL.size() - 1, "all the others turn up, and what you've got doesn't (%s)" % [seen])
	G.tips = 0.0
	g.story.odds.use("oddshelf")
	for i in 100:
		if g.ui._asking: break
		await frames(5)
	await press(JOY_BUTTON_A)
	await read_on()
	check(o.got().size() == 1 and G.tips == 0.0, "nothing's yours till it's paid for")
	for k: String in Odds.ALL: if not k in o.got(): o.got().append(k)
	G.day = 60
	g.story.town.settle()
	check(o.out() == "" and Odds.ALL.keys().all(func(k: String) -> bool: return p.things.has("mine_" + k)), "and there's room for all of them")


## A light on somewhere, most evenings, and something by the lobby door on the way to bed. None of it's there in the day.
func dusk() -> void:
	await jump("sleep4")
	var o: Dusk = g.story.dusk
	var p: Place = g.place
	var tried := 0
	for d in range(2, 14):
		G.day = d
		G.hour = 20.5
		g.story.town.settle()
		var id := "dusk_" + o.out()
		check(p.things.has(id), "day %d: %s" % [d, id])
		if d % 2 == 0: check(p.things.has("step_" + o.step()), "and by the door, %s" % o.step())
		var found := false
		for k in 8:
			var at := p.nearest_free(p.things[id].at + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8) * 2.1)
			g.put_you(at)
			g.you.turn(atan2(p.things[id].at.x - at.x, p.things[id].at.z - at.z), true)
			await frames(4)
			if g.near == id:
				found = true
				break
		check(found and not p.path(g.you.position, Vector3(54.0, 0, 20.0)).is_empty(), "you can walk up to it")
		await press(JOY_BUTTON_A)
		await read_on()
		tried += 1
		check(o.seen() == tried, "that's %d" % tried)
	check(o.seen() == o.many() and o.notes()[0][1], "and that's all of them")
	G.hour = 10.0
	g.story.town.settle()
	check(not p.things.keys().any(func(q: String) -> bool: return q.begins_with("dusk_") or q.begins_with("step_")), "there's nothing out in the daytime")


## The lost and found that's only open after dark: it says so in the day, and it's in your notes, and there's one thing a night.
func night_window() -> void:
	await jump("needle")
	var o: NightWindow = g.story.window
	var p: Place = g.place
	var go := func() -> void:
		g.story.town.settle()
		g.put_you(p.nearest_free(NightWindow.AT + Vector3(0.4, 0, 1.3)))
		g.you.turn(PI, true)
		await frames(8)
		check(g.near == "nightwindow", "you can get to it (%s)" % g.near)
		await press(JOY_BUTTON_A)
		await read_on()
	G.day = 9
	G.hour = 13.0
	check(o.notes().is_empty(), "nobody's told you about it")
	await go.call()
	check(o.got() == 0 and o.notes()[0][0].contains("after dark"), "it's shut in the day, and it's in your notes when it isn't")
	for i in 3:
		G.day = 9 + i
		G.hour = 20.0
		await go.call()
		check(o.got() == i + 1 and p.things.has("kept_night%d" % i), "night %d: there's something for you, and it's on your wall" % (i + 1))
		await go.call()
		check(o.got() == i + 1, "and only the one")
	check(o.notes()[0][1], "and that's all of them")


## Anything that looks as if you could sit on it.
func seats() -> void:
	if G.place != "town": await jump("maureen")
	var p: Place = g.place
	var l: Array = p.things.keys().filter(Sitting.seat)
	check(l.size() >= 20, "there are seats all over town (%d)" % l.size())
	var stuck := []
	for id: String in l:
		if not p.things.has(id) or not p.things[id].node.is_visible_in_tree(): continue
		var n: Node3D = p.things[id].node
		var kind: String = n.get_meta("kind")
		var found := false
		for k in 8:
			var at := p.nearest_free(n.position + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 8) * 0.9)
			g.put_you(at)
			g.you.turn(atan2(n.position.x - at.x, n.position.z - at.z), true)
			await frames(6)
			if g.near == id:
				found = true
				break
		if not found and p.folk.values().any(func(f: Person) -> bool: return f.position.distance_to(n.position) < 2.5): continue # whoever's beside it comes first
		if not found:
			stuck.append([kind, id, n.position])
			continue
		var before := g.you.position
		await press(JOY_BUTTON_A)
		await frames(200 if kind == "slide" else 40)
		if p.things[id].look != "":
			await read_on()
			continue
		if kind != "slide" and (g.you.pose != "sit" or g.story.sitting.on != id or g.busy != 0): stuck.append(["didn't sit", kind, id])
		stick(Vector2(1, 0))
		await frames(30)
		stick(Vector2.ZERO)
		await frames(4)
		if g.you.pose == "sit" or g.story.sitting.on != "" or g.you.position.distance_to(before) > 4.5 or p.hits(g.you.position, 0.2): stuck.append(["didn't get up", kind, id, before, g.you.position])
	check(stuck.is_empty(), "you can sit on every one of them, and get up again %s" % [stuck])


## How a game's played: on a card before the first go, if it takes more than a line, and in the pause menu after that.
func howto() -> void:
	var over := [0]
	var run := func(m: Mini) -> void:
		await g.play(m)
		over[0] += 1
	var kept := G.flags.duplicate(true)
	Howto.told = false
	for k: String in G.flags.keys(): if k.begins_with("how_"): G.flags.erase(k)
	run.call(Small3.Carry.new({}))
	await frames(50)
	check(page() is Howto and g.game_on == null and page().o.lines.size() > 1 and not "{" in "".join(page().o.lines), "a game that needs it says how it's played, before anything moves")
	await press(JOY_BUTTON_A)
	await frames(10)
	var first := page()
	check(first is Small3.Carry and first.gone == 0.0, "and then there's the game")
	await press(JOY_BUTTON_START)
	await pick("How to play")
	await frames(5)
	check(page() is Howto and get_tree().paused, "it's in the pause menu as well")
	await press(JOY_BUTTON_B)
	await frames(5)
	check(page() is Mini.Menu and get_tree().paused, "and that goes back to the menu")
	await pick("Skip this bit")
	await frames(300)
	check(over[0] == 1, "and the game goes on from there")
	run.call(Small3.Carry.new({}))
	await frames(10)
	check(page() is Small3.Carry, "nobody's told twice")
	page().end(1.0)
	await frames(30)
	run.call(Small.Bed.new({}))
	await frames(10)
	check(page() is Small.Bed, "and if one line does it, that's all there is")
	page().end(1.0)
	await frames(30)
	Howto.told = true
	G.flags = kept


func games() -> void:
	var score := [-1.0]
	var run := func(m: Mini) -> void:
		score[0] = -1.0
		score[0] = await g.play(m)
	run.call(Small.Spot.new({"lines": ["One.", "Two.", "Three."]}))
	await frames(60)
	await press(JOY_BUTTON_START)
	await pick("Skip this bit")
	await frames(300)
	check(score[0] >= 0.0 and page() == null, "a small game can be skipped")
	run.call(Small.Bed.new({}))
	await frames(70)
	await snap("bed")
	var bed := page() as Small.Bed
	while not bed.ended: await press([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][bed.todo[bed.n]])
	await frames(90)
	check(score[0] == 1.0, "a bed can be made")
	run.call(Tucked.new({}))
	await frames(70)
	var tucked := page() as Tucked
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_A)
	check(tucked.n == 0 and tucked.tries == 2, "a bed that's being made for you takes no help")
	for x: float in [0.4, 0.8, 1.0, 0.9, 0.0]: # pushed the once, and let go
		var push := InputEventJoypadMotion.new()
		push.axis = JOY_AXIS_LEFT_X
		push.axis_value = x
		Input.parse_input_event(push)
		await frames(3)
	check(tucked.tries == 3, "not from the stick, either, and they say so (%d)" % tucked.tries)
	for i in 1200:
		if tucked.ended: break
		await frames(1)
	await frames(120)
	check(score[0] == 1.0, "and it gets made by itself")
	run.call(Lull.new({"n": 4}))
	await frames(70)
	var lull := page() as Lull
	for i in 3000:
		if lull.ended: break
		if lull.turn_off() < 0.15: await press(JOY_BUTTON_A)
		else: await frames(1)
	await frames(180)
	check(score[0] == 1.0, "somebody big can be got off to sleep")
	for way: String in ["lumps", "shake", "chase", "pair", "all", "sweep", "roll"]: # and all the other ways
		run.call(Beds.of(way, {"who": "Walt"}))
		await frames(70)
		var tuck := page() as Beds.Tuck
		var took := 0
		for i in 3600:
			if tuck.ended: break
			match way:
				"lumps", "chase": stick(((tuck.lumps[0][0] - tuck.hand) / 40.0).limit_length(1.0) if not tuck.lumps.is_empty() else Vector2.ZERO)
				"pair": stick(Vector2(0, clampf((tuck.hers - tuck.mine) * 6.0, -1.0, 1.0)))
				"sweep":
					var left := tuck.bits.filter(func(b: Array) -> bool: return b[4] == 0.0)
					if not left.is_empty(): # round behind it, and out it goes
						var b: Vector2 = left[0][0]
						var side := (1.0 if b.x > 0.0 else -1.0) if i < 480 else 1.0 if i / 240 % 2 else -1.0 # one near the middle can be knocked to and fro, so the other way for a bit
						var behind := b - Vector2(side * 45.0, 0)
						stick((Vector2(side, (b.y - tuck.hand.y) / 30.0) if absf(tuck.hand.y - b.y) < 22.0 and (tuck.hand.x - b.x) * side < 0.0 else (behind - tuck.hand) / 40.0).limit_length(1.0))
				"roll": stick(Vector2(0, 1.0 if tuck.out + tuck.pace * 0.67 < 0.93 else 0.0))
				"shake": if tuck._low() and i % 12 == 0: await press(JOY_BUTTON_A)
				"all": await press([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][tuck.ROUND[mini(tuck.n, 7)][1]])
			await frames(1)
			took = i / 60
		stick(Vector2.ZERO)
		await frames(130)
		check(score[0] == 1.0, "a bed can be made, the way that's called %s, in %d seconds" % [way, took])
	run.call(Beds.Quick.new({}))
	await frames(60)
	await press(JOY_BUTTON_A)
	await frames(90)
	check(score[0] == 1.0, "a bed you've made before takes one press")
	run.call(Small.Spot.new({"lines": ["One.", "Two.", "Three."]}))
	await frames(4)
	var spot := page() as Small.Spot
	var secs := 0
	for i in 3600:
		if spot.ended: break
		stick(((spot.him - spot.light) / 60.0).limit_length(1.0))
		await frames(1)
		if i == 200: await snap("spot")
		secs = i / 60
	stick(Vector2.ZERO)
	await frames(120)
	check(score[0] == 1.0, "an actor can be kept lit, in %d seconds" % secs)
	for how: String in ["riders", "calls", "top"]: # up and down in Room 3
		G.place = "dream_lift"
		run.call(Lift.shaft(g, how))
		await frames(50)
		var lift := page() as Shaft
		var secs_ := 0
		var stops := 0
		var level_ := 0
		for i in 9000:
			if lift.ended: break
			var to: float = (lift.fares[0].to if not lift.fares.is_empty() else 5 if how == "top" else lift.last) * Shaft.GAP
			var off := to - lift.y
			stick(Vector2(0, -signf(off)) if absf(off) > 0.5 + lift.speed * lift.speed / 30.0 and lift.landed != roundi(to / Shaft.GAP) else Vector2.ZERO)
			await frames(1)
			secs_ = i / 60
			stops = lift.lands
			level_ = lift.level_
		stick(Vector2.ZERO)
		await frames(90)
		check(score[0] == 1.0, "the elevator can be driven (%s), in %d seconds, with %d stops, %d of them level" % [how, secs_, stops, level_])
	g.cam_back()
	await jump("jelly_words")
	g.put_you(Vector3(52, 0, 22), 45.0)
	var jelly := g.story.dreams["jelly"] as Jelly
	var most := 0
	var took_ := 0
	for i in 2400: # bounce, and steer for whatever's next, and press as you land
		if g.story.now.id != "jelly_words" or jelly._bits.is_empty(): break
		var d := jelly._next_bit() - g.you.position
		stick(Vector2(d.x - d.z, d.x + d.z).limit_length(1.0) if (d * Vector3(1, 0, 1)).length() > 0.5 else Vector2.ZERO)
		if jelly.spring.vy < 0.0 and jelly.spring.up < 0.5 and jelly.spring.pressed > 0.4: await press(JOY_BUTTON_A)
		else: await frames(1)
		most = maxi(most, jelly.spring.go)
		took_ = i / 60
	stick(Vector2.ZERO)
	await frames(60)
	check(jelly._bits.is_empty() and most >= 3, "a joke can be caught by bouncing, in %d seconds, %d good ones in a row" % [took_, most])
	await frames(30)
	run.call(Small.Sled.new({}))
	await frames(4)
	var sled := page() as Small.Sled
	for i in 3600:
		if sled.ended: break
		var next: Array = sled.things.filter(func(q: Array) -> bool: return q[2] == 0 and not q[3] and q[0] > sled.gone) # it used to swing about and hope, and one time in fifty it got none
		stick(Vector2(clampf((next[0][1] - sled.x) * 4.0, -1.0, 1.0) if not next.is_empty() else 0.0, 0))
		await frames(1)
	stick(Vector2.ZERO)
	check(sled.ended and sled.got > 5, "a tray can be ridden to the bottom, with %d mittens" % sled.got)
	await frames(200)
	run.call(Small.Wheel.new({"prizes": ["One.", "Two.", "Three."]}))
	await frames(110)
	var wheel := page() as Small.Wheel
	await press(JOY_BUTTON_A)
	for i in 600:
		if wheel.ended: break
		await frames(1)
	check(wheel.ended, "The Wheel can be stopped")
	await frames(200)
	run.call(Small.Choir.new({"rounds": [3, 4]}))
	await frames(10)
	var choir := page() as Small.Choir
	for i in 3000:
		if choir.ended: break
		if choir.showing >= choir.line.size(): await press([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][choir.line[choir.got]])
		await frames(1)
	check(choir.ended and choir.slips == 0, "a choir can be led with the d-pad")
	await frames(120)
	run.call(Small.Stack.new({"head": "Best white", "n": 4}))
	await frames(20)
	var stack := page() as Small.Stack
	for i in 6000:
		if stack.ended: break
		if stack.fall < 0.0 and absf(stack.x - (stack.pile[-1] if stack.pile.size() else 0.0)) < 30.0: await press(JOY_BUTTON_A)
		await frames(1)
	check(stack.ended, "pillows can be stacked")
	await frames(200)
	var shown := [0.0, 0.0]
	run.call(Small.Swing.new({"head": "The first", "show": func(k: float, turn: float) -> void: shown[0] = k; shown[1] = turn}))
	await frames(80)
	var swing := page() as Small.Swing
	stick(Vector2(1, -1).limit_length(1.0))
	await frames(40)
	stick(Vector2.ZERO)
	await frames(2)
	check(shown[0] > 0.5 and shown[1] > 0.2 and swing.k == shown[0], "you choose how hard, and which way, and you're shown")
	await press(JOY_BUTTON_A)
	check(swing.ended, "a golf ball can be hit")
	await frames(120)
	var ways := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT]
	run.call(Works2.Cocoa.new({}))
	await frames(60)
	var cocoa := page() as Works2.Cocoa
	for i in 3000:
		if cocoa.cups >= 2: break
		if cocoa.part == 0:
			if not cocoa.pour: down(JOY_BUTTON_A, true)
			elif cocoa.full >= Works2.Cocoa.HOW[cocoa.want][1] - 0.02: down(JOY_BUTTON_A, false)
		elif cocoa.part == 1: await press(ways[cocoa.top])
		await frames(1)
	check(cocoa.cups >= 2 and cocoa.spilt == 0, "cocoa can be poured, to the line")
	await press(JOY_BUTTON_B)
	await frames(20)
	check(score[0] >= 2.0 and page() == null, "and left, with what's been done")
	run.call(Works2.Arrivals.new({}))
	await frames(60)
	var names := page() as Works2.Arrivals
	await press(JOY_BUTTON_A)
	for i in 3000:
		if names.many >= 2: break
		if names.part >= 0 and names.wait <= 0.0: await press(ways[names.pick.find(names.name_[names.part])])
		await frames(1)
	check(names.many >= 2 and names.slips == 0, "long names can be said, a bit at a time")
	await press(JOY_BUTTON_B)
	await frames(200)
	run.call(Works2.Moved.new({}))
	await frames(60)
	var moved := page() as Works2.Moved
	for i in 3000:
		if moved.found >= 2: break
		if moved.part == 2:
			if moved.at == moved.odd: await press(JOY_BUTTON_A)
			else: await press(ways[1] if moved.at < moved.odd else ways[3])
		await frames(1)
	check(moved.found >= 2 and moved.slips == 0, "what's moved can be found")
	var alike := 0
	for i in 600:
		moved._swap()
		var a: int = moved.was[moved.odd][1]
		var b: int = moved.things[moved.odd][1]
		if a != b and a + b == 4 and a * b == 0: alike += 1
	check(alike == 0, "orange never goes yellow, which nobody could see")
	var board := Works.Dive.new({})
	board.beat = PI * 0.5 / 3.4 + TAU / 3.4 # it's as far down as it goes
	board._press()
	var dipped := board.high
	board.part = 0
	board.beat = PI * 1.5 / 3.4 + TAU / 3.4
	board._press()
	check(dipped > 0.95 and board.high < 0.5, "the lower the board, the higher you go")
	board.free()
	await press(JOY_BUTTON_B)
	await frames(200)
	G.tips = 15.0
	run.call(Works2.Catalogue.new({"m": g.story.manner}))
	await frames(10)
	await press(JOY_BUTTON_DPAD_RIGHT)
	await press(JOY_BUTTON_A)
	check(score[0] < 0.0 and page() != null, "what costs too much stays in the catalogue")
	await press(JOY_BUTTON_DPAD_LEFT)
	await press(JOY_BUTTON_A)
	await frames(10)
	check(score[0] == 0.0, "and what doesn't can be had")
	run.call(Small2.Pairs.new({"n": 4}))
	await frames(60)
	var pairs := page() as Small2.Pairs
	var paired := [false] # it's gone soon after it's finished
	pairs.tree_exiting.connect(func() -> void: paired[0] = pairs.ended)
	for i in 60: # looking where every one of them is would be cheating, so this is
		if not is_instance_valid(pairs) or pairs.ended: break
		var to := pairs.cards.find_custom(func(q: Array) -> bool: return not q[2]) if pairs.up.is_empty() else -1
		for k in pairs.cards.size(): if to < 0 and k != pairs.up[0] and pairs.cards[k][0] == pairs.cards[pairs.up[0]][0]: to = k
		while pairs.at != to: await press(JOY_BUTTON_DPAD_RIGHT if pairs.at % pairs.across != to % pairs.across and pairs.at + 1 < pairs.cards.size() else JOY_BUTTON_DPAD_DOWN if pairs.at / pairs.across != to / pairs.across else JOY_BUTTON_DPAD_LEFT)
		await press(JOY_BUTTON_A)
		await frames(80)
	check((paired[0] or is_instance_valid(pairs) and pairs.ended) and score[0] != 0.0, "socks can be paired up with the d-pad")
	await frames(120)
	run.call(Small2.Basket.new({"n": 4}))
	await frames(4)
	var basket := page() as Small2.Basket
	for i in 5400:
		if basket.ended: break
		var low: Array = []
		for q: Array in basket.falling: if not q[3] and (low.is_empty() or q[1] > low[1]) and q[1] < 200.0: low = q
		stick(Vector2(clampf((low[0] - basket.x) / 30.0, -1, 1) if not low.is_empty() else 0.0, 0))
		await frames(1)
	stick(Vector2.ZERO)
	check(basket.ended, "pears can be caught")
	await frames(120)
	run.call(Small2.Chop.new({"tune": ["x-x-", "x-xx"]}))
	await frames(4)
	var chop := page() as Small2.Chop
	for i in 1800:
		if chop.ended: break
		var due := chop.notes.filter(func(q: Array) -> bool: return q[2] == 0)
		if not due.is_empty() and absf(chop.clock - due[0][0]) < 0.06: await press(JOY_BUTTON_A)
		await frames(1)
	check(chop.ended and chop.good >= 4, "a carrot can be chopped in time (%d of %d)" % [chop.good, chop.notes.size()])
	await frames(160)
	run.call(Small2.Balance.new({"n": 9}))
	await frames(4)
	var arm := page() as Small2.Balance
	for i in 3600:
		if arm.ended: break
		stick(Vector2(clampf(-(arm.lean * 3.0 + arm.pace * 1.6), -1, 1), 0))
		await frames(1)
	stick(Vector2.ZERO)
	check(arm.ended and arm.drops < 3, "nine plates can be carried, dropping them %d times" % arm.drops)
	await frames(120)
	# the real star and switchboard games, as they are in the dreams
	await jump("laundry_peg")
	await _use_target()
	await _until_page()
	check(page() is Small.Stars, "pegging out starts")
	await snap("stars")
	var st := page() as Small.Stars
	for i in st.o.stars.size():
		for tries in 30: # by the d-pad alone, the short way there
			if st.at == i: break
			await press(_towards(st, i))
		check(st.at == i, "star %d can be got to" % (i + 1))
		st.at = i
		await press(JOY_BUTTON_A)
	check(st.ended, "and they all get pegged")
	await frames(60)
	await snap("stars-done")
	await frames(120)
	await read_on()
	await jump("phones_board")
	await _use_target()
	await _until_page()
	check(page() is Small.Board, "the switchboard opens")
	await snap("board")
	var b := page() as Small.Board
	for i in 60:
		if b.ended: break
		if b.hold > 0.0: await press(JOY_BUTTON_A)
		elif b.at == int(b.o.calls[b.n][1]): await press(JOY_BUTTON_A)
		else: await press(JOY_BUTTON_DPAD_DOWN)
	check(b.ended, "and everybody's put through")
	await frames(30)
	await read_on()


## Which way to press to get nearer to star i, found by trying them all from here.
func _towards(st: Small.Stars, i: int) -> JoyButton:
	var seen := {st.at: []}
	var todo := [st.at]
	while not todo.is_empty():
		var a: int = todo.pop_front()
		if a == i: break
		for w in 4:
			var to := st.next(a, Small.WAYS[w][1])
			if not seen.has(to):
				seen[to] = seen[a] + [w]
				todo.append(to)
	var way: Array = seen.get(i, [])
	return [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][way[0] if not way.is_empty() else 0]


func _until_page() -> void:
	for i in 200:
		if page(): return
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		else: await frames(5)


func _use_target() -> void:
	var id: String = g.story.targets(g.story.now)[0]
	await beside(id)
	check(g.near == id, "%s is in reach (%s, busy %d, over %s, aloft %s, talk %s, at %s)" % [id, g.near, g.busy, g.ui.over.get_children(), g.aloft, g._talking, g.you.position])
	await press(JOY_BUTTON_X if g.story.now.has("tool") else JOY_BUTTON_A)


## What's been left on pillows: one kept, one given back, one let go, and a box of the rest.
func facts() -> void:
	await jump("maureen")
	await frames(60)
	await read_on()
	G.flags["facts"] = {}
	await press(JOY_BUTTON_X)
	check(Facts.told() == 1, "the tool button says something you happen to know")
	var who: Person = g.place.folk["Bev"] # straight through where somebody's stood
	var least := 9.0
	for i in 60:
		g.put_you(who.position + Vector3(-1.5 + i * 0.05, 0, 0.05), 90.0)
		await frames(1)
		least = minf(least, ((who._hips.global_position - g.you.position) * Vector3(1, 0, 1)).length())
	check(least > 0.4, "people step out of your way, by %.2f" % least)
	await frames(30)
	check(((who._hips.global_position - who.position) * Vector3(1, 0, 1)).length() < 0.1, "and back again")
	var twice := []
	var lists := Facts.BY.merged(Facts.HERE).merged(Facts.WITH).merged({"any": Facts.ANY})
	var n := 0
	for k: String in lists:
		var said := {}
		G.flags["facts"] = {}
		for i in lists[k].size(): said[Facts._next(lists[k], k)] = true
		if said.size() != lists[k].size(): twice.append(k)
		n += said.size()
	check(twice.is_empty(), "nothing's said twice till it's all been said, all %d of them %s" % [n, twice])
	var odd := []
	for k: String in g.story.dreams: if not Facts.HERE.has(k): odd.append(k)
	check(odd.is_empty(), "there's something to say in every dream %s" % [odd])


func endings() -> void:
	await jump("maureen")
	var keys := Strays.ALL.keys()
	check(keys.size() == g.story.dreams.keys().filter(func(k: String) -> bool: return k != "eleven").size(), "there's something to choose about in every dream, all %d" % keys.size())
	for way: String in ["keep", "back", "loose", "all"]:
		G.flags["choices"] = {}
		for i in keys.size(): G.flags.choices[keys[i]] = [["keep", "back", "loose"][i % 3] if way == "all" or i % 5 == 0 else way, 1]
		check(g.story.finale.way() == way, "it can end the way that's called " + way)
		G.flags["ending"] = way
		var l: Array = Finale.ENDS[way].slice(1).map(g.story.finale._named)
		check(l.all(func(q: Variant) -> bool: return not q is String or not "{" in q), "and it's got your own things in it")
		var day := G.day
		G.day = Days.DONE
		g.place.remove("left")
		g.story.strays.dress()
		check(g.place.things.has("left") and g.place.things["left"].name == Strays.MORNING[way][1], "and there's something in your room the morning after: " + Strays.MORNING[way][1])
		G.day = day
		print(l.filter(func(q: Variant) -> bool: return q is String)[0])


## What a small game does back, on every level: a corner that pings off, wind, socks that swap places, somebody sat on the plates, and another go.
func twists() -> void:
	var score := [-1.0]
	var run := func(m: Mini) -> void:
		score[0] = -1.0
		score[0] = await g.play(m)
	var was := Settings.level
	var ways := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT]
	for level in 4:
		Settings.level = level
		run.call(Small.Bed.new({}))
		await frames(70)
		var bed := page() as Small.Bed
		var pressed := 0
		while not bed.ended and pressed < 60:
			await press(ways[bed.todo[bed.n]])
			pressed += 1
		await frames(100)
		check(score[0] == 1.0 and page() == null, "level %d: a bed can be made, in %d corners" % [level, pressed])
		run.call(Small.Stars.new({"head": "Pegging out", "name": "The Sock", "stars": [Vector2(0.1, 0.1), Vector2(0.5, 0.1), Vector2(0.9, 0.1), Vector2(0.9, 0.9), Vector2(0.5, 0.9)]}))
		await frames(70)
		var st := page() as Small.Stars
		st.n = 2
		st.next_gust = 0.0
		await frames(20)
		check(st.gust > 0.0, "level %d: the wind gets up" % level)
		for i in 400:
			if st.gust <= 0.0: break
			await frames(1)
		check(st.gust <= 0.0, "level %d: and drops" % level)
		for i in range(2, 5):
			st.at = i
			await press(JOY_BUTTON_A)
		check(st.ended, "level %d: and it can all be pegged" % level)
		await frames(260)
		run.call(Small2.Pairs.new({"n": 6}))
		await frames(70)
		var pairs := page() as Small2.Pairs
		var moved := 0
		for i in 80:
			if not is_instance_valid(pairs) or pairs.ended: break
			var to := pairs.cards.find_custom(func(q: Array) -> bool: return not q[2]) if pairs.up.is_empty() else -1
			for k in pairs.cards.size(): if to < 0 and k != pairs.up[0] and pairs.cards[k][0] == pairs.cards[pairs.up[0]][0]: to = k
			pairs.at = to
			await press(JOY_BUTTON_A)
			await frames(85)
			if is_instance_valid(pairs): moved = pairs._slid
		await frames(160)
		check(score[0] > 0.0 and moved == [0, 1, 1, 2][level], "level %d: socks can be paired, with %d swaps" % [level, moved])
		run.call(Small2.Balance.new({"n": 9}))
		await frames(70)
		var arm := page() as Small2.Balance
		var sat := 0.0
		for i in 3600:
			if arm.ended: break
			stick(Vector2(clampf(-(arm.lean * 3.0 + arm.pace * 1.6), -1, 1), 0))
			await frames(1)
			sat = arm.perch
		stick(Vector2.ZERO)
		check(arm.ended and sat >= 1.0 and arm.drops < 3, "level %d: plates can be carried with somebody on them, dropping them %d times" % [level, arm.drops])
		await frames(160)
		check(page() == null, "level %d: and that's that" % level)
	Settings.level = was
	for yes: bool in [true, false]: # a poor one's offered again, once, and the better one counts
		run.call(Small2.Balance.new({"n": 9}))
		await frames(70)
		var arm := page() as Small2.Balance
		check(arm.fuss != null, "bits can fly")
		arm.end(0.2)
		await frames(60)
		check(page() is Mini.Menu and score[0] < 0.0, "a poor go can be had again")
		if yes: await press(JOY_BUTTON_DPAD_UP) # it starts on the other one, for anybody still pressing
		await press(JOY_BUTTON_A)
		await frames(70)
		if yes:
			check(page() is Small2.Balance and page() != arm and not page().ended, "and it starts from the beginning")
			(page() as Mini).end(0.1)
			await frames(30)
		check(score[0] == 0.2 and page() == null, "and the better one counts, and it isn't asked twice" if yes else "and it needn't be")
	run.call(Small2.Balance.new({"n": 9, "once": true}))
	await frames(70)
	(page() as Mini).end(0.2)
	await frames(30)
	check(score[0] == 0.2 and page() == null, "some are only done once")


## What a quick thumb does: out of a page before it's finished arriving, and out of a night before it's over.
func quick() -> void:
	await jump("room7")
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	await pick("New housekeeper")
	await press(JOY_BUTTON_B)
	await frames(60)
	check(page() is Game.TitlePage and g.busy == 0, "changing your mind straight away gets you back to the title")
	await jump("rest")
	G.flags["week"] = {"n": 0, "got": 2, "rooms": 3, "bells": 4, "from": 0.0}
	g.story.rounds.season.sum_up()
	await frames(4)
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.busy == 0 and page() == null, "and a week can be got past as quickly")
	g.story.rounds.bell.start()
	await frames(120)
	var night := g.story.rounds.bell
	check(night.on, "the night bell's ringing")
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	check(not night.on and page() is Game.TitlePage, "it stops if you go")
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.playing and g.busy == 0 and not night.on, "and you can come back")


func left() -> void:
	await jump("vera")
	G.flags["choices"] = {"breakfast": ["back", 1], "dog": ["loose", 1], "laundry": ["keep", 1]}
	G.save()
	g.begin(true)
	await frames(60)
	await read_on()
	var t := g.place.things
	check(t.has("stray_dog"), "what's been set loose is out in the street")
	await beside("stray_dog")
	await press(JOY_BUTTON_A)
	await frames(6)
	check(int(G.flags.get("seen_stray_dog", 0)) == 1, "and it can be played with")
	await read_on()
	await beside("post")
	check(t.post.name == "You've got mail", "a letter comes")
	await press(JOY_BUTTON_A)
	await frames(6)
	await read_on()
	check(G.did("post_breakfast") and g.story.strays.letters().is_empty(), "and it's been read")
	var many := g.story.strays.undecided().size()
	check(t.has("leftbox") and many == 10, "Otis has a box of the rest, %d of them" % many)
	await beside("leftbox")
	await press(JOY_BUTTON_A)
	await frames(6)
	await read_on(400)
	check(g.story.strays.undecided().is_empty() and not t.has("leftbox"), "and every one of them can be settled")
	check(not g.story.strays.remark("Pim").is_empty() and g.story.strays.shelf().size() == 11, "somebody mentions it, and the shelf's got the ones that were kept")


func cart() -> void:
	await jump("breakfast_harlan")
	var was := G.tool
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	check(G.tool != was, "RB swaps what's in your hand")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	check(G.tool == was, "LB swaps it back")
	await _use_target()
	await frames(20)
	check(g.ui.talk.visible, "A talks")
	await frames(120)
	await snap("talk")
	await read_on()
	check(g.story.now.id != "breakfast_harlan" and g.busy == 0, "and the story goes on")
	await jump("maureen")
	await _use_target()
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_A
	e.pressed = true
	Input.parse_input_event(e)
	await frames(330)
	check(g.busy == 0 and g.story.now.id == "cart", "holding A hurries everybody along")
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await frames(3)


func nudging() -> void:
	g.settings()
	await frames(4)
	var m: Mini.Menu = page()
	m.at_ = 1
	for v: float in [0.4, 0.6, 0.7, 0.66, 0.8, 1.0, 0.9]:
		await stick(Vector2(0.45 * v, v))
		await frames(1)
	check(m.at_ == 2, "a push of the stick is one step down, however it wobbles (%d)" % m.at_)
	await stick(Vector2.ZERO)
	await frames(3)
	await stick(Vector2(0, 1))
	await frames(90)
	await stick(Vector2.ZERO)
	await frames(3)
	var far := m.at_
	check(far > 7, "holding it goes on down (%d)" % far)
	await frames(40)
	check(m.at_ == far, "and stops when it's let go")
	down(JOY_BUTTON_DPAD_UP, true)
	await frames(70)
	down(JOY_BUTTON_DPAD_UP, false)
	check(m.at_ < far - 3, "so do the arrows")
	await frames(10)
	Settings.outlines = true
	await pick("Picture")
	await frames(4)
	m = page()
	for i in m.rows.size(): if m.rows[i][0] is Callable and "Outlines" in m.rows[i][0].call(): m.at_ = i
	down(JOY_BUTTON_DPAD_RIGHT, true)
	await frames(90)
	down(JOY_BUTTON_DPAD_RIGHT, false)
	check(not Settings.outlines, "but a switch only switches once (%s)" % [m.rows[m.at_][0].call()])
	Settings.outlines = true
	g.close_top()
	g.close_top()
	await frames(4)
	await jump("rest") # B gets you out of a question that needn't be answered, and nothing's been spent
	G.tips = 90.0
	g.story.town.breakfast()
	for i in 400:
		await frames(1)
		if g.ui._asking: break
	await frames(40)
	check(g.ui._asking and g.ui._out != -1, "Bev asks (%s, %s, busy %d, %s)" % [g.ui.talk_text.text.left(40), g.ui.talk_more.text, g.busy, g._talking])
	await press(JOY_BUTTON_B)
	await frames(10)
	check(g.busy == 0 and not G.flags.has("ate"), "and B leaves it")
	g.story.fixup.mend("doors")
	for i in 400:
		await frames(1)
		if g.ui._asking: break
	await frames(40)
	await press(JOY_BUTTON_B)
	await frames(10)
	check(g.busy == 0 and G.tips == 90.0 and not g.story.fixup.did("doors"), "and so with paint")
	g.story.rounds.day.calendar() # nobody walks off from behind a page
	await frames(5)
	var at := g.you.position
	await stick(Vector2(1, 0))
	await frames(40)
	await stick(Vector2.ZERO)
	check(at.distance_to(g.you.position) < 0.1, "you stay put behind the noticeboard")
	g.close_top()
	await frames(4)
	g.story.rounds.bell.start() # and nobody starts something else with the bell going
	await frames(10)
	var l := g.place.things.keys().filter(func(id: String) -> bool: return g.story.usable(id) and not id.begins_with("n_") and not id.begins_with("door"))
	check(g.story.rounds.bell.on and l.is_empty() and not g.story.fixup.quiet(), "the bell's all there is, while it's on %s" % [l])
	var jar := G.tips
	g.story.rounds.bell.score = 900
	g.story.rounds.bell.leaving()
	g.story.rounds.bell.leaving()
	check(is_equal_approx(G.tips - jar, 9.0) or is_equal_approx(G.tips - jar, 18.0), "somebody who goes home halfway through still gets what they've made, once ($%.2f)" % (G.tips - jar))
	await press(JOY_BUTTON_START)
	await frames(3)
	await pick("That's enough bells")
	for i in 300:
		await frames(1)
		if page() or g.ui.talk.visible: break
	check(not g.story.rounds.bell.on, "and it can be stopped")
	for i in 200: # and all of it read, for whoever's next
		if g.busy == 0 and page() == null: break
		await press(JOY_BUTTON_A)
		await frames(12)
	check(g.busy == 0 and page() == null, "and got past")


## Run far enough and you're on the cart. Let go and you're off it, near enough where you let go.
func riding() -> void:
	await jump("rest")
	for go in ["does", "never"]:
		Settings.hop = go == "does"
		await frames(5)
		g.put_you(g.place.nearest_free(Vector3(20, 0, 43)), 90.0)
		Input.action_press("g_run")
		stick(Vector2(0.707, 0.707)) # along the road
		await frames(30)
		check(not g.ride.on, "you don't hop on straight away")
		await frames(50)
		check(g.ride.on == (go == "does"), "a bit of a run %s get you onto the cart" % go)
		if go == "never": break
		check(g.you.speed > 7.0 and g.cart.visible, "it's quicker than running (%.1f)" % g.you.speed)
		await snap("ride")
		var was := g.you.position
		stick(Vector2.ZERO)
		await frames(60)
		check(not g.ride.on and g.you.speed == 0.0 and g.you.pose == "stand" and was.distance_to(g.you.position) < 3.0, "it stops when you do (%.1f m)" % was.distance_to(g.you.position))
		stick(Vector2(0.707, 0.707))
		await frames(70)
		check(g.ride.on, "and you can get back on")
		await press(JOY_BUTTON_START)
		await frames(3)
		check(get_tree().paused, "you can stop for a break on it")
		await press(JOY_BUTTON_B)
		await frames(5)
		g.busy += 1
		await frames(3)
		check(not g.ride.on and g.you.pose == "stand", "you get off to talk")
		g.busy -= 1
	stick(Vector2.ZERO)
	Input.action_release("g_run")
	Settings.hop = true
	await frames(10)


func saving() -> void:
	await jump("room7")
	G.tips = 12.5
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	check(not g.playing and page() is Game.TitlePage and page().rows.size() == 6, "back at the title, with a game to go back to")
	G.wipe()
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.playing and g.story.now.id == "room7" and G.tips == 12.5 and G.called == "Robin", "going back picks up where you were")
	Settings.level = 0 # how they like it goes with their game
	Settings.save()
	G.save()
	Settings.level = 2 # and somebody else has had a go since
	Settings.take_theirs()
	check(Settings.level == 0, "and it's as hard as they'd set it, whoever's played since")
	Settings.level = 1
	Settings.save()
	# somebody who put one to one side, the way it used to be
	var f := FileAccess.open("user://hands.json.old", FileAccess.WRITE)
	f.store_string(JSON.stringify({"step_id": "two", "called": "Before", "flags": {}, "day": 2}))
	f.close()
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	check(G.path == "user://hands.json" and Slots.read(1).get("called", "") == "Before" and not FileAccess.file_exists("user://hands.json.old"), "the one before has a place of its own")
	await pick("New housekeeper")
	await frames(40)
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_A)
	await frames(60)
	await read_on()
	check(g.story.now.id == "maureen" and G.path == "user://hands3.json" and Slots.read(0).step_id == "room7", "starting again takes an empty place, and leaves the rest")
	OS.delay_msec(1100) # they're told apart by the second
	G.save()
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	check(G.path == "user://hands3.json", "the last one played is the one that carries on")
	await pick("Saved games")
	await frames(5)
	var p: Slots = page()
	check(p.at == 2 and p.all.filter(func(d: Dictionary) -> bool: return not d.is_empty()).size() == 3, "all three of them are on the page")
	await snap("saved")
	await press(JOY_BUTTON_A)
	await pick("Name it")
	await frames(3)
	check(page() is Slots.Naming, "one can be named")
	page().at = 0
	for i in 14:
		if page().name_[0] == "Z": break
		page().name_[0] = "Y"
		await press(JOY_BUTTON_DPAD_UP)
	await snap("naming")
	await press(JOY_BUTTON_A)
	await frames(3)
	check(page() == p and Slots.label(p.all[2]).begins_with("Z"), "with nothing but a controller")
	await press(JOY_BUTTON_A)
	await pick("Make a copy")
	await frames(3)
	check(page() == p and p.at == 3 and p.all[3].get("step_id", "") == "maureen", "and copied")
	await press(JOY_BUTTON_A)
	await pick("Delete it")
	await frames(3)
	check(page() is Mini.Menu and page().at_ == 1, "deleting asks first")
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_A)
	await frames(3)
	check(page() == p and p.all[3].is_empty() and FileAccess.file_exists("user://hands4.json.gone") and not p.all[2].is_empty(), "and only that one goes")
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_DPAD_LEFT)
	await press(JOY_BUTTON_A)
	await pick("Play it")
	await frames(90)
	await read_on()
	check(g.story.now.id == "room7" and G.tips == 12.5 and G.path == "user://hands.json", "and any of them can be gone back to")
	# the next one along looks different, and nothing's been said to them yet
	G.path = "user://hands5.json"
	G.called = "Taller"
	G.looks = G.looks.duplicate(true)
	G.looks["tall"] = 1.2
	G.save()
	G.path = "user://hands.json"
	G.restore()
	g.story._seen_lines["tide_x0"] = 1
	OS.delay_msec(1100)
	G.save()
	for who: String in ["Taller", "Robin", "Taller"]:
		await press(JOY_BUTTON_START)
		await pick("To the title")
		await frames(30)
		await pick("Saved games")
		await frames(5)
		page().at = page().all.find_custom(func(d: Dictionary) -> bool: return d.get("called", "") == who)
		await press(JOY_BUTTON_A)
		await pick("Play it")
		await frames(90)
		await read_on()
		check(G.called == who and g.you.look == G.looks and g.story._seen_lines.is_empty(), "%s comes back as themselves" % who)


## The rounds' newer jobs, and what happens when they're done wrong.
func jobs() -> void:
	await jump("rest")
	var m := g.story.rounds.more
	for a in 3000: # there's only ever one way to do as you're told
		var l := More.four(a).map(func(q: Array) -> String: return q[0])
		if l.any(func(w: String) -> bool: return l.count(w) > 1) or "{" in More.clue_of(a): return check(false, "four different things, and all of them named")
	G.flags["rooms"] = [{"key": "library", "room": g.story.dreams.library.room, "seed": 8, "twist": "gold", "done": false}]
	G.flags["round"] = G.flags.rooms[0].duplicate()
	var new_ := [0, 0]
	for i in 80: # one that was begun before there were these has to have the same steps as it did
		G.flags.round["seed"] = i
		for j in 2:
			G.flags.round["more"] = j == 1
			g.story.rounds.add_steps()
			new_[j] += int(g.story.steps.any(func(q: Dictionary) -> bool: return q.id.begins_with("r_") and More.KINDS.any(func(k: String) -> bool: return k in q.id)))
	check(new_[0] == 0 and new_[1] > 30, "they turn up in new rounds, and not in the middle of an old one: %s" % [new_])
	More.only = ["order", "bet", "steady"]
	g.story.rounds.use("door%d" % g.story.dreams.library.room)
	await frames(90)
	await read_on()
	var on: int = g.story.steps.find_custom(func(st: Dictionary) -> bool: return st.id.ends_with("order_p0"))
	check(on > 0, "there's something to be put in order")
	g.story.n = on
	await g.story.begin_step()
	await frames(10)
	var st: Dictionary = g.story.now
	var was: String = st.id
	await beside(st.at[2])
	await press(JOY_BUTTON_A)
	await frames(10)
	await read_on()
	check(g.story.now.id == was and g.place.things.has(st.at[2]), "the wrong one goes back in line")
	await beside(st.at[0])
	await press(JOY_BUTTON_A)
	await frames(30)
	await read_on()
	check(g.story.now.id != was and not g.place.things.has(st.at[0]), "and the right one's fetched")
	on = g.story.steps.find_custom(func(q: Dictionary) -> bool: return q.id.ends_with("steady_b"))
	g.story.n = on
	await g.story.begin_step()
	await frames(5)
	check(is_instance_valid(m._mug) and m._hot > 0.9, "a mug to be carried")
	g.you.speed = Game.WALK * 3.0
	var full := m._hot
	m._steady(0.5, g.story.dreams.library.guest)
	check(m._hot < full - 0.05, "running spills it")
	m._steady(9.0, g.story.dreams.library.guest)
	check(m._hot > 0.9, "and it's never empty for good")
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(is_instance_valid(m._mug), "it's still in your hands tomorrow")
	m.let_go()
	More.only = []


## The dream of the day: a game of its own, that leaves the real one just as it was.
func oneday() -> void:
	await jump("room7")
	G.tips = 7.25
	G.done("dream_breakfast")
	G.done("dream_dog")
	OS.delay_msec(1100) # saves are stamped to the second, and the one before this was somebody else's
	G.save()
	var home := G.path
	var was := JSON.stringify(G.saved())
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	was = JSON.stringify(G.saved())
	var row := -1
	for i in page().rows.size(): if page().rows[i][0] is String and page().rows[i][0] == "Dream of the day": row = i
	check(row > 0, "there's a dream of the day, once there have been dreams")
	await pick("Dream of the day")
	await frames(5)
	check(page() is OneDay.Calendar, "and a calendar for them")
	var n: int = page().n
	await press(JOY_BUTTON_DPAD_RIGHT)
	check(page().n == n, "tomorrow's isn't out yet")
	await press(JOY_BUTTON_DPAD_LEFT)
	check(page().n == n - 1, "yesterday's still there")
	await snap("calendar")
	await press(JOY_BUTTON_DPAD_RIGHT)
	var date := OneDay.date_of(n)
	await press(JOY_BUTTON_A)
	await frames(90)
	check(g.playing and G.flags.get("oneday", "") == date and G.place.begins_with("dream_") and G.path != home, "it starts, somewhere else")
	var d := g.story.rounds.day
	d.tipped(2.0)
	check(d.points == 40 and G.tips == 0.0, "a tip's worth points")
	d.left = 100.0
	d.points = 500
	d.over()
	await frames(60)
	check(page() is OneDay.Done and int(Record.box("days")[date].best) >= 550, "how it went is written down")
	await press(JOY_BUTTON_DPAD_RIGHT)
	await press(JOY_BUTTON_DPAD_RIGHT)
	await press(JOY_BUTTON_A)
	await frames(10)
	var now := JSON.stringify(G.saved())
	check(page() is Game.TitlePage and G.path == home, "and it's back at the front, with the real game")
	var from := 0
	while from < mini(now.length(), was.length()) and now[from] == was[from]: from += 1
	G.save()
	check(JSON.stringify(G.saved()) == was, "and nothing left over from the dream can be saved on top of it")
	check(now == was, "and the real game's as it was%s" % ("" if now == was else ": %s, and it was %s" % [now.substr(maxi(from - 60, 0), 120), was.substr(maxi(from - 60, 0), 120)]))
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.story.now.id == "room7" and not d.on() and G.tips >= 9.25, "with something in the tip jar for it")


## Doing it all again: a new game beside the old one, with the cart, the tips and the cards brought along.
func again() -> void:
	await jump("rest")
	G.step_id = "rest" # a new hand's sent back for the days they've missed
	G.flags["nine"] = true
	G.flags["cart"] = {"bell": 1}
	G.tips = 40.0
	G.keeps = [Keeps.CARDS[0], Keeps.SOAPS[0], Keeps.LOST.keys()[0]]
	G.save()
	var home := G.path
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	var was := JSON.stringify(Slots.read(0)) if home == Slots.file(0) else ""
	await pick("Do it all again")
	await frames(60)
	await read_on()
	check(g.playing and g.story.now.id == "maureen" and G.path != home, "it starts from the first morning, in a place of its own")
	check(g.story.rounds.again.on() and G.tips == 40.0 and G.flags.cart.has("bell") and G.keeps.size() == 2, "with what's worth keeping")
	check(was == "" or JSON.stringify(Slots.read(0)) == was, "and the old one's as it was")
	check(g.story.steps.any(func(st: Dictionary) -> bool: return st.has("woven")), "there's more to do in the dreams")
	for k: String in ["light", "balloons"]: # a cabin's the same whichever time it is
		await g.go("dream_" + k, "in", 225.0)
		check(G.place == "dream_" + k and g.story.rounds.chase == null and not g.place.things.has("w_note"), "and the cabins are how they were")
	await g.go("town", "in", 45.0)
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	await pick("New housekeeper")
	await frames(40)
	await press(JOY_BUTTON_START)
	await press(JOY_BUTTON_A)
	await frames(60)
	await read_on()
	check(not g.story.steps.any(func(st: Dictionary) -> bool: return st.has("woven")), "and none of it for somebody new")


## After the story, a dream that's out in the street, and stopping in the middle of putting it back. And what becomes of a game of
## "Just the motel", which there used to be.
func motel() -> void:
	await jump("maureen")
	var gaps := {}
	for a: String in Tempers.ALL: # everybody, about everybody else, with all the names filled in
		for b: String in Tempers.ALL:
			if a == b: continue
			for w: String in Tempers.ALL[a]:
				if not Tempers.ALL[a][w] is Array: continue
				for l: String in Tempers.ALL[a][w] + Tempers.ANYBODY.get(w, []):
					var said := g.story.between.fill(l.to_upper() if a == "dog" else l, b, b, 1)
					if "{" in said or a == "dog" and said != said.to_upper(): gaps[said] = true
	check(gaps.is_empty(), "everybody's name is in what's said about them %s" % [gaps.keys().slice(0, 3)])
	Slots.write(7, {"step_id": "rest", "called": "Quinn", "day": 16, "flags": {"rested": 4, "sandbox": {"start": 0}}, "when": int(Time.get_unix_time_from_system()) + 60})
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	check(Slots.read(7).is_empty() and Disk.whole(Slots._kept(1)).get("called", "") == "Quinn" and G.path != Slots.file(7), "a game with no story in it gives its place back, and it's still on the disk")
	check(not page().o.rows.any(func(q: Array) -> bool: return str(q[0]).contains("motel")), "and there's no starting another")
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.story.now.id == "maureen", "and the story carries on where it was")
	var told := {"rested": 1, "rooms": []}
	for q: Array in Story.MORE: told[q[0]] = true
	await jump("rest", told)
	if G.flags.rooms.is_empty(): g.story.rounds.morning()
	var l := g.story.rounds.loose
	for q: Dictionary in G.flags.rooms: q["wait"] = -1
	G.flags.rooms[0].merge({"key": "tide", "wait": 0, "seed": 4}, true)
	l.tick_over()
	await frames(20)
	await read_on()
	check(l.all().size() == 1 and l.all()[0].key == "tide" and s_("@Leon") != null, "a room that's left comes out under the door")
	var one: Array = G.flags.loose
	G.flags["loose"] = one.duplicate()
	for i in 3: G.flags.loose.append({"key": ["opera", "clock", "beacon"][i], "with": "", "seed": i, "area": i + 1, "nights": 0, "got": 0, "at": []})
	g.bag(3)
	await frames(6)
	var map := page() as Bag
	check(map.tab == 3 and g.story.town.names().size() == Town.PLACES.size() + 4, "with four of them out, they're all on the map")
	await press(JOY_BUTTON_B)
	G.flags["loose"] = one
	await frames(40)
	var was: int = l._run.size()
	g.put_you(l._run[0][0].position * Vector3(1, 0, 1), 0.0) # where it is, not the middle of where it goes round
	await frames(20)
	check(l._run.size() < was and int(l.all()[0].got) > 0, "things in it can be caught by walking into them")
	var at: Vector3 = g.place.things["@Leon"].at
	g.put_you(g.place.nearest_free(at + Vector3(0.9, 0, 0.9)), 225.0)
	await frames(6)
	await press(JOY_BUTTON_A)
	for i in 200:
		if g.story.now.get("id", "").begins_with("o_") and g.busy == 0: break
		await press(JOY_BUTTON_A)
		await frames(6)
	check(g.story.now.id == "o_0", "whoever's asleep in it can be asked to come home")
	for i in 9: # as far as the walk
		if g.story.now.has("goal") and g.story.now.goal.begins_with("Walk"): break
		g.story.n += 1
		await g.story.begin_step()
	G.save()
	var step: String = g.story.now.id
	await press(JOY_BUTTON_START)
	await pick("To the title")
	await frames(30)
	await press(JOY_BUTTON_A)
	await frames(90)
	await read_on()
	check(g.story.now.id == step and l.all().size() == 1, "stopping halfway home carries on from there")
	g.put_you(g.place.spots.bed, 270.0)
	await frames(6)
	await press(JOY_BUTTON_A)
	for i in 60:
		if g.story.now.get("id", "") == "rest": break
		if g.ui.choices.get_child_count() > 0:
			await press(JOY_BUTTON_DPAD_DOWN)
			await frames(30) # any sooner, and it's not taken for an answer
		await press(JOY_BUTTON_A)
		await frames(8)
	check(g.story.now.id == "rest" and l.all().size() == 1 and l.putting().is_empty(), "it can be left for another day")
	G.flags["trouble"] = {"k": "gnomes", "seed": 3, "day": g.story.rounds.season.rested(), "done": false}
	G.flags["fixing"] = true
	g.story.rounds.trouble.add_steps()
	g.story.n = g.story.index["o_0"]
	await g.story.begin_step()
	await frames(20)
	await press(JOY_BUTTON_START)
	await pick("Leave this job")
	await frames(40)
	check(g.story.now.id == "rest" and page() == null and g.busy == 0 and not g.story.rounds.trouble.on(), "and so can any errand, from the pause menu")
	G.flags["trouble"] = {"k": "plates", "seed": 3, "day": g.story.rounds.season.rested(), "done": false, "by": "Bev"}
	G.flags["fixing"] = true
	var folk: Variant = g.story.town.p # as it is when a saved game's opened: the errand's there before the town is
	g.story.town.p = null
	g.story.rounds.trouble.add_steps()
	g.story.town.p = folk
	check(g.story.steps[g.story.index["o_0"]].at == "@Bev", "an errand's still for whoever asked, when you come back to it")
	g.story.rounds.loose.drop_steps()
	G.flags.erase("trouble")
	G.flags.erase("fixing")


func s_(id: String) -> Variant: return g.place.things.get(id)


## The card of a morning, the first tip, what comes of the first thing left on a pillow, and who's due back.
func days() -> void:
	await jump("room5")
	await frames(20)
	check(g.ui.today_box.visible and g.story.today.rows().map(func(q: Array) -> bool: return q[1]) == [false, false, false], "a card says there are two rooms, and something for after")
	await snap("today")
	await frames(560)
	check(not g.ui.today_box.visible, "and it goes away again")
	G.done("dream_breakfast")
	g.story.strays.choices()["breakfast"] = ["loose", 1]
	g.story.strays._put("breakfast")
	G.tips = 8.5
	g.story.n = g.story.index["room7"]
	g.story.begin_step()
	await frames(110)
	check(G.did("glanced") and g.stage.watch != null, "you see where it went")
	await snap("glance")
	await frames(200)
	check(g.busy == 0 and g.stage.watch == null, "and then it's you again")
	check(g.story.today.rows()[0][1] and not g.story.today.rows()[1][1], "the first room's ticked")
	check("@Walt" in g.story.town.errands(), "the first tip's got somebody pointing at what it could do")
	await beside("@Walt")
	await press(JOY_BUTTON_A)
	for i in 60:
		if g.ui._asking: break
		await press(JOY_BUTTON_A) if g.ui.talk.visible else await frames(4)
	await frames(40)
	check(g.ui._asking, "he asks")
	await press(JOY_BUTTON_A)
	for i in 300: if not g.story.fixup.did("sign") or g.stage.watch == null: await frames(1)
	await frames(80)
	await snap("sign")
	await read_on()
	check(g.story.fixup.did("sign") and is_equal_approx(G.tips, 0.5) and not "@Walt" in g.story.town.errands() and g.story.now.id == "room7", "and the sign's done, for eight dollars, with the story where it was (%s %s %s)" % [G.tips, G.step_id, g.story.town.errands()])
	G.day = 2
	g.story.strays.choices()["dog"] = ["back", 1]
	check(g.story.strays.letters() == ["dog"] and "post" in g.story.town.errands(), "the first letter comes the next morning, with an arrow to it")
	G.done("post_dog")
	g.story.strays.choices()["laundry"] = ["back", 1]
	check(g.story.strays.letters().is_empty(), "and the others take their time")
	for st: Dictionary in g.story.steps: # every day has a card, and it isn't just what the arrow says
		if st.get("spot", "") is String and st.get("spot", "") == "bed" and st.id != "rest":
			g.story.n = g.story.index[st.id]
			g.story.now = st
			G.day = st.day
			if g.story.today.rows().size() != 3 or not Today.AFTER.has(G.day) or g.story.today._after() < 0: check(false, "%s has a card: %s" % [st.id, g.story.today.rows()])
	await jump("room5")
	for k: String in ["nine", "twelve", "fifteen"]: G.done(k)
	G.day = Days.DONE
	g.story.n = g.story.index["rest"]
	g.story.begin_step()
	await frames(60)
	await read_on()
	check(g.story.today.rows().size() >= G.flags.rooms.size(), "there's a card for an ordinary day")
	await snap("today-rounds")
	G.flags["regulars"] = {"dog": 1, "breakfast": 2, "laundry": 1, "luggage": 1, "phones": 1, "opera": 1, "tide": 1, "train": 1, "jelly": 1, "mountain": 1, "gameshow": 1, "roller": 1}
	for i in 12:
		var who := g.story.regulars.next()
		var said := g.story.regulars.expecting()
		if (i + 1) % 7 == 3: # everything's two dreams at once
			if who != "": check(false, "nobody gets their own room on a day like that")
			G.flags["rested"] = i + 1
			g.story.rounds.deal()
			continue
		if who == "" or not said.begins_with("Due back tomorrow"): check(false, "somebody's due: " + said)
		G.flags["rested"] = i + 1
		g.story.rounds.deal()
		if not G.flags.rooms.any(func(q: Dictionary) -> bool: return q.key == who and q.get("with", "") == "" and not q.has("as")): check(false, "%s was due, and there's no sign of them: %s %s" % [who, G.flags.rooms, G.flags.last_rooms])
	check(true, "whoever the board says is coming comes")
	g.story.fixup.use("guests")
	await frames(10)
	check(page() is Works.Guests, "it's on the board")
	await snap("board")
	await frames(30)
	await press(JOY_BUTTON_B)
	await frames(10)
	for k: String in ["laundry", "dog", "tide"]: g.story.strays.choices()[k] = ["keep", 1]
	g.story.strays._show_shelf()
	check(g.story.strays._kept.size() == 3, "what's been kept is there on the shelf")
	g.put_you(Vector3(53.4, 0, 8.0), 90.0)
	await frames(60)
	await snap("shelf")
	g.bag(2)
	await frames(10)
	await snap("notes-late")
	await press(JOY_BUTTON_B)
	await frames(30)
	check(g.busy == 0 and page() == null, "and it shuts again")


## With no arrow to follow, the map and the notes say where everything is.
func mapped() -> void:
	var s := g.story
	await jump("room5")
	var lost := []
	for i in s.steps.size():
		var st: Dictionary = s.steps[i]
		if st.get("place", "town") != "town" or st.get("auto", false) or st.get("hide", false) or st.has("live") or st.id.left(2) in ["r_", "o_", "x_", "v_"]: continue
		s.n = i
		s.now = st
		G.step_id = st.id
		G.day = st.get("day", G.day)
		G.hour = st.get("hour", G.hour)
		s.town.settle()
		var l: Array = s.town.marks().filter(func(q: Dictionary) -> bool: return q.on)
		if l.is_empty() and not st.has("start"): lost.append(st.id) # what a step puts out itself isn't there yet
		for q: Dictionary in l: if q.goal == "" or not s.town.address(q.at).left(3) in ["In ", "By ", "Out", "On ", "At "] or not " " in s.town.way_to(q.at): lost.append(st.id)
	check(lost.is_empty(), "wherever you're wanted, the map's got it, and says where it is %s" % [lost])
	await jump("room5")
	G.keeps.append("camera")
	await press(JOY_BUTTON_BACK)
	var b := page() as Bag
	check(b.marks[0].on and b.marks[0].name == "Room 5" and b.on < 0, "the map opens on where you're wanted")
	for r: Vector2 in [Vector2(13, 14), Vector2(88, 45), Vector2(3, 50)]: check(b.ground(b.spot(r)).distance_to(r) < 0.01, "and it's the same there and back")
	for i in 20: if b.on < 0 or not "camera" in b.marks[b.on].goal: await press(JOY_BUTTON_DPAD_RIGHT)
	await snap("map-other")
	await press(JOY_BUTTON_A)
	check(page() == b and b.marks[b.on].on and G.flags.get("follow", "") == "camera", "something else can be looked at there, and followed")
	var was_on := b.on
	await press(JOY_BUTTON_DPAD_DOWN)
	check(b.on != was_on and b.on >= 0, "up and down go through them as well")
	await press(JOY_BUTTON_LEFT_SHOULDER)
	for i in 12: if not "camera" in b.notes[b.at][0]: await press(JOY_BUTTON_DPAD_DOWN)
	check(b._near[b.notes[b.at][2]] != "", "the notes say where it is")
	await press(JOY_BUTTON_BACK)
	check(b.tab == 3 and "camera" in b.marks[b.on].goal, "and show it on the map")
	await press(JOY_BUTTON_B)
	G.flags.erase("follow")
	G.keeps.append_array(["teeth", "slipper", "mitten"])
	await frames(40)
	check(page() == null and g.busy == 0, "and it shuts")
	check(s.town.errands().size() > 1 and g.ui.extra.size() == 1, "however much there is to do, there's one pink arrow")
	for who: String in s.town.errands():
		if not g.place.things.has(who): continue
		g.put_you(g.place.things[who].at + Vector3(0.6, 0, 0.6))
		await frames(3)
		var beside_it: bool = g.ui.target != null and Vector2(g.ui.target.x - g.place.things[who].at.x, g.ui.target.z - g.place.things[who].at.z).length() < 3.0
		check(beside_it != (s._pinned == who), "it's on the nearest, unless the yellow one's there (%s, %s)" % [who, s._pinned])
	for k: String in ["camera", "teeth", "slipper", "mitten"]: G.keeps.erase(k)


## The machine in the diner: what you've met is on it, it gets harder, three misses is the end of it, and it can be left at any time.
func cabinet() -> void:
	var s := g.story
	await jump("maureen")
	check(Cabinet.ALL.keys().all(func(k: String) -> bool: return not Cabinet.met(s, k)), "the cabinet's got nothing on it to begin with")
	for k: String in Cabinet.ALL:
		for id: String in Cabinet.ALL[k][2]: if not id.begins_with("cabin:"): check(s.index.has(id), "%s is a step" % id)
	await jump("rest")
	G.day = Days.DONE
	check(Cabinet.ALL.keys().all(func(k: String) -> bool: return Cabinet.met(s, k) or Cabinet.ALL[k][2][0].begins_with("cabin:")), "and all of it, by the end")
	G.flags.erase("cabinet")
	var usual := Settings.by(0.7, 1.0)
	var on := [true]
	var go := func(k: String) -> void:
		on[0] = true
		await Cabinet.run(g, k)
		on[0] = false
	for k: String in Cabinet.ALL: # any round of any of them can be dealt
		for n: int in [0, 5, 30]:
			var m := Cabinet.deal(k, n)
			g.ui.over.add_child(m)
			await frames(3)
			check(is_instance_valid(m) and Cabinet.mark(k, n) <= 1.0, "%s, round %d" % [k, n + 1])
			m.free()
	go.call("choir")
	await frames(5)
	for n in 3:
		check(is_equal_approx(Settings.by(0.7, 1.0), usual * pow(usual / 0.7, n * 0.22)) or Settings.level != 1, "round %d is harder" % (n + 1))
		(page() as Mini).end(1.0)
		await frames(50)
	check(Cabinet.best("choir") == 3, "three rounds, and it's written down")
	for n in 3:
		(page() as Mini).end(0.0)
		await frames(50)
	await read_on()
	check(not on[0] and page() == null and g.busy == 0 and Cabinet.best("choir") == 3, "and three misses is the end of it")
	check(Settings.by(0.7, 1.0) == usual, "nothing else has got any harder")
	for q: Array in [["horn", "slips"], ["stoke", "smothered"], ["carry", "drops"], ["balance", "drops"], ["ease", "slips"], ["stack", "lost"], ["basket", "bad"]]:
		go.call(q[0])
		await frames(60)
		var m := page() as Mini
		var said_so := [false]
		m.over.connect(func(_s: float) -> void: said_so[0] = true)
		m.set(q[1], 5)
		await frames(90)
		check(said_so[0], "%s stops when there's no winning it" % q[0])
		for n in 2:
			await frames(60)
			(page() as Mini).end(0.0)
			await frames(20)
		await frames(50)
		await read_on()
	go.call("pairs")
	await frames(60)
	await press(JOY_BUTTON_B)
	await pick("That'll do")
	await frames(20)
	await read_on()
	check(not on[0] and page() == null and g.busy == 0 and Cabinet.best("pairs") == 0, "it can be left, and that isn't a round won")
	check(Cabinet.best("choir") == 3, "and the best is still the best")
	Cabinet.use(g)
	await frames(10)
	check(page() is Cabinet.Page, "it's got a front to it")
	await press(JOY_BUTTON_DPAD_DOWN)
	check((page() as Cabinet.Page).at == 2, "down goes down")
	await press(JOY_BUTTON_B)
	await frames(10)
	check(page() == null and g.busy == 0, "and B walks away")


## Every kind of day there is: it's put out, it can be done, it pays the once, and it's gone in the morning.
## Not everybody's in bed when the door opens: every one of them, at a door that faces each way.
## Stops without saving, the way somebody does who's just switched it off, and carries on from what was written down.
func off_and_on() -> void:
	g._leave_place()
	g.begin(true)
	await frames(60)
	await read_on()


## Stopping in awkward places, and nothing being lost or left behind by it.
## The three reasons everybody dreams here, whose goes in the paper, who's come for tomorrow, and the telephone in the lot.
func calling() -> void:
	await jump("why")
	for q: Array in [["@Bev", "water"], ["@Gil", "pillow"], ["@Dr. Lindqvist", "chair"]]:
		if not g.place.things.has(q[0]): g.story.town.settle()
		await beside(q[0])
		await press(JOY_BUTTON_A)
		for i in 120:
			if page() is Theory: break
			await press(JOY_BUTTON_A) if g.ui.talk.visible else await frames(4)
		var th := page() as Theory
		check(th != null and th.which == q[1], "%s has got something for you to do" % q[0])
		if th == null: return
		await frames(70)
		if q[1] == "water": # too much, and then just right
			down(JOY_BUTTON_A, true)
			for i in 400: if th.n == 0: await frames(1)
			down(JOY_BUTTON_A, false)
			check(th.n == 1 and not th.ended, "a glass that's been spilled can be filled again")
			await frames(140)
			down(JOY_BUTTON_A, true)
			for i in 400: if th.level < Theory.LINE: await frames(1)
			down(JOY_BUTTON_A, false)
		for i in 900:
			if not is_instance_valid(th) or th.ended: break
			match q[1]:
				"pillow": await press(JOY_BUTTON_A)
				"chair": down(JOY_BUTTON_A, th.wait <= 0.0)
			await frames(6)
		down(JOY_BUTTON_A, false)
		check(not is_instance_valid(th) or th.ended, "and it can be done (%s)" % q[1])
		await frames(150)
		await read_on()
	check(G.step_id == "theory", "then Pim wants to know")
	await beside("@Pim")
	await press(JOY_BUTTON_A)
	for i in 90:
		if g.ui._asking: break
		await press(JOY_BUTTON_A) if g.ui.talk.visible else await frames(4)
	await frames(30)
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await read_on()
	check(G.step_id == "otis" and int(G.flags.get("theory", -1)) == 1, "and it's gone in the paper (%s %s)" % [G.step_id, G.flags.get("theory")])
	check(g.place.folk.has("Odette") and g.place.folk.has("Professor Abara"), "tomorrow's guests are waiting for their keys")
	G.day = 2
	check(Days.FRONT[1] in g.story.days.news() and g.story.days.lines("Gil")[0] == Days.NEXT.Gil[1], "and the next day everybody's read it")
	check(g.story.calls.waiting() == 0, "nobody calls on day two")
	await jump("yawns")
	G.day = 3
	g.story.town.settle()
	var had: Dictionary = G.flags.get("favors", {}).duplicate(true)
	var kept: Dictionary = G.flags.duplicate(true)
	for k: String in Favors.ALL: # every step's got words for the mark that comes up once it's begun
		var f: Favor = g.story.favors.of(k)
		for i in f.steps.size():
			G.flags["favors"] = {k: {"n": i, "day": 0}}
			for id: String in f.left(): check(f.goal(id) != "", "%s knows what to do at step %d, with %s" % [k, i, id])
	G.flags = kept
	for q: Array in Aside.SINCE:
		if not Cast.LOOKS.has(q[2]) or not Favors.ALL.has(q[0]): check(false, "nobody can ever say \"%s\"" % q[3])
	for q: Array in Aside.ALL: # what's said in passing is said by somebody, about something that's going on
		if not Cast.LOOKS.has(q[3]) or q[1] < 1 or q[2] >= g.story.favors.of(q[0]).steps.size() or q[1] > q[2]: check(false, "nobody can ever say \"%s\"" % q[4])
	G.flags["favors"] = {"pim": {"n": 1}}
	g.story.town.settle()
	G.flags["box_pick"] = "jars" # what goes in the box comes out of it
	g.story.rounds.trouble.deal()
	check(G.flags.trouble.k == "jars" and G.flags.trouble.mine and not G.flags.has("box_pick"), "what's put in the box is what goes wrong")
	G.flags.erase("trouble")
	G.flags.erase("troubles")
	for k_: String in Trouble.ALL: if not load("res://favors/box.gd").OWN.has(k_): check(false, "nobody owns up to the %s" % k_)
	for k_: String in Hobby.ALL: if not Cast.LOOKS.has(k_) or not Hobby.ADS.has(k_): check(false, "%s isn't anybody" % k_)
	if g.place.folk.has("Walt"):
		check(not g.story.favors.aside("Walt"), "nothing's said in passing till they've said today's piece")
		var k_ := "Walt%d all" % (G.day + g.story.rounds.season.rested())
		g.story.town._seen[k_] = true
		check(g.story.favors.aside("Walt") and int(G.flags.get("hobbies", {}).get("Walt", 0)) == 0, "and then it's about what's going on")
		check(g.story.favors.aside("Walt") and int(G.flags.hobbies.Walt) == 1 and not g.story.favors.aside("Walt"), "and then it's about a ladder, and that's all for this morning")
		G.flags.hobbies["Walt"] = 99
		check(g.story.favors.small_ads().is_empty(), "nothing's in the paper the same day")
		G.flags["rested"] = 1
		check(g.story.favors.small_ads() == [Hobby.ADS.Walt] and g.story.favors.small_ads() == [Hobby.ADS.Walt], "the next day it is, all day")
		G.flags["rested"] = 2
		check(g.story.favors.small_ads().is_empty(), "and then it's old news")
		G.flags.erase("rested")
		g.story.town._seen.erase(k_)
	else: check(false, "Walt's about, to say something in passing")
	G.flags["favors"] = {"mavis": {"n": 4}}
	G.flags["fav_off"] = {"mavis": g.story.favors.today()} # and that's today's
	G.hour = 21.0
	var both: Array = g.story.favors.jobs().map(func(q: Dictionary) -> String: return q.at)
	G.flags["fav_ends"] = [g.story.favors.today(), 2]
	check("@Mavis" in both and g.story.favors.jobs().is_empty() and g.story.favors.notes().count([Favors.LATER, false]) == 1, "two side stories may end in a day, and the others keep till tomorrow (%s %s)" % [both, g.story.favors.jobs()])
	G.day = 4
	check(g.story.favors.ended() == 0, "and tomorrow there's room again")
	G.day = 3
	G.hour = 15.0
	G.flags.erase("fav_ends")
	for q: Array in [["tour", 3], ["gnome", 7]]: # somebody's lost, and it's yours to work out where
		var f: Favor = g.story.favors.of(q[0])
		var mine := func(row: Array) -> bool: return row[0] == f.steps[q[1]].clue
		G.flags["favors"] = {q[0]: {"n": q[1], "day": g.story.favors.today()}}
		check(g.story.favors.jobs().is_empty() and g.story.favors.notes().any(mine), "no arrow to %s yet, but there's a note of what you know" % f.now().at)
		G.flags["favors"] = {q[0]: {"n": q[1], "day": g.story.favors.today() - 1000}}
		check(not f.hidden() and not g.story.favors.notes().any(mine), "and by tomorrow there's an arrow")
	G.flags["favors"] = had
	check(g.story.calls.waiting() == 3 and "payphone" in g.story.town.errands(), "on day three the telephone rings, and it's in the notes (%s at %s in %s, %s %s %s)" % [G.day, G.hour, G.place, g.story.now.get("id"), g.story.rounds.on(), g.story.rounds.day.on()])
	await beside("payphone")
	await snap("payphone")
	await press(JOY_BUTTON_A)
	for i in 90:
		if g.ui._asking: break
		await press(JOY_BUTTON_A) if g.ui.talk.visible else await frames(4)
	await frames(30)
	check(g.ui._asking, "somebody asks you something")
	await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	await read_on()
	check(int(G.flags.get("said_3", -1)) == 1 and is_equal_approx(G.tips, 0.1) and g.story.calls.waiting() == 0 and G.step_id == "yawns", "you tell him, and that's a dime, and the story's where it was")
	check(g.story.calls._heard(Calls.SAID[9][0], 9).has(Calls.SINCE[9][2][0]) and g.story.calls._heard("BISCUIT", 12) == Calls.SINCE[12][4], "what you said is remembered, and so is a call that was missed")
	await beside("payphone")
	await press(JOY_BUTTON_A)
	await read_on()
	check(g.busy == 0 and is_equal_approx(G.tips, 0.1), "after that it's only a telephone")
	for q: Array in [["biscuit", 1, 11.0, 5, "SINCE", "breakfast"], ["after", 4, 7.5, 5, "SINCE", "breakfast"], ["sleep4", 4, 21.0, 5, "BEFORE", "jelly"], ["imani", 5, 9.5, 5, "SINCE", "jelly"], ["imani", 5, 9.5, 7, "BEFORE", "mountain"], ["after", 4, 7.5, 8, "BEFORE", "gameshow"]]:
		g.story.n = g.story.index[q[0]]
		G.day = q[1]
		G.hour = q[2]
		check(Doors.at(g.story, q[3]) == [Doors[q[4]][q[5]], q[4] == "BEFORE"], "Room %d on day %d: %s" % [q[3], q[1], Doors.at(g.story, q[3])[0]])
	G.day = 4
	G.hour = 20.0
	g.story.calls.chat("Imani")
	await read_on()
	check(g.story._seen_lines.get("coming4Imani", 0) == 1 and g.busy == 0, "the evening before, there's something in it about tomorrow")
	for k: int in Calls.EVE: for w: String in Calls.EVE[k]: check(Cast.LOOKS.has(w) and Calls.EVE[k][w].size() == 2 and (Town.SPOTS[w].has("eve") or w == "Nell"), "%s is about on the evening of day %d" % [w, k])
	for k: int in Calls.DAYS: check(Calls.SAID.has(k) and Calls.SAID[k][2].size() == Calls.SAID[k][3].size() and (not Calls.SINCE.has(k) or Calls.SINCE[k].size() == 5 and Calls.DAYS.has(Calls.SINCE[k][0])), "day %d's call has an answer to everything" % k)


## With a mouse: a click on the ground walks you there, a click on somebody talks to them, and one on the notes goes through to the ground.
## Whoever you can see walks to where they've got to be next, and stops for you on the way.
func strolling() -> void:
	await jump("maureen")
	var t := g.story.town
	var f: Person = g.place.folk.Maureen
	var at_: Variant = g.story.now.at
	var there := t.strolls.before()
	f.position = g.place.nearest_free(f.position + Vector3(4, 0, 3))
	t.strolls.after(there)
	check(t.strolls.on.is_empty(), "whoever the goal's about is there already")
	f.position = there.Maureen[1]
	g.story.now["at"] = "" # and now it's not about them
	g.put_you(g.place.nearest_free(f.position + Vector3(1.6, 0, 1.6)), 200)
	await frames(60)
	var was := t.strolls.before()
	var to := g.place.nearest_free(f.position + Vector3(4, 0, 3))
	f.position = to
	t.strolls.after(was)
	var most := 0.0
	var last: Vector3 = was.Maureen[1]
	for i in 30:
		await frames(1)
		most = maxf(most, f.position.distance_to(last))
		last = f.position
	check(most < 0.5 and f.position.distance_to(to) > 0.5, "somebody you can see walks, and isn't just somewhere else (%.2f at a time)" % most)
	g.busy += 1
	await frames(3)
	last = f.position
	await frames(20)
	check(f.position.distance_to(last) < 0.05, "they stop while there's something going on")
	g.busy -= 1
	await frames(240)
	check(f.position.distance_to(to) < 0.1 and t.strolls.on.is_empty(), "and then they get there")
	was = t.strolls.before() # and back again, with you right in the middle of the way
	var back: Vector3 = was.Maureen[1]
	f.position = g.place.nearest_free(to + Vector3(-4, 0, -3))
	var way := g.place.path(back, f.position)
	g.put_you(way[way.size() / 2], 0)
	var by := 9.0
	t.strolls.after(was)
	for i in 240:
		await frames(1)
		by = minf(by, ((f._hips.global_position - g.you.position) * Vector3(1, 0, 1)).length())
	check(by > 0.4 and t.strolls.on.is_empty(), "they go round you, and not through you (%.2f off)" % by)
	was = t.strolls.before()
	f.position = was.Maureen[1] + Vector3(-4, 0, -3)
	f.pose = "asleep"
	t.strolls.after(was)
	check(t.strolls.on.is_empty() and f.pose == "asleep", "nobody walks there asleep")
	f.position = was.Maureen[1]
	f.pose = "stand"
	t.strolls.leave("Maureen")
	check(is_instance_valid(f) and not g.place.folk.has("Maureen"), "and whoever's done for the day walks off")
	await frames(900)
	check(not is_instance_valid(f), "till they're out of sight")
	g.story.now["at"] = at_


func clicking() -> void:
	await jump("maureen")
	await frames(30)
	while g.busy > 0: await read_on()
	var click := func(at: Vector2) -> void:
		for on: bool in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = on
			e.position = get_viewport().get_final_transform() * at
			e.global_position = e.position
			Input.parse_input_event(e)
			await frames(3)
	var from := g.you.position
	await click.call(g.ui.goal_box.get_global_rect().get_center())
	check(not g.route.is_empty(), "a click on the notes goes through to the ground")
	await frames(20)
	check(g.you.position.distance_to(from) > 0.3, "a click walks you there")
	g.route = PackedVector3Array()
	g.put_you(g.place.nearest_free(g.place.things["@Maureen"].at + Vector3(0, 0, 3.5)), 0)
	await frames(90)
	await click.call(g.stage.to_screen(g.place.things["@Maureen"].at + Vector3(0, 0.7, 0)))
	for i in 200:
		if g.ui.talk.visible: break
		await frames(1)
	check(g.ui.talk.visible, "a click on somebody goes over and talks to them")
	await click.call(g.stage.size / 2.0)
	var said: String = g.ui.talk_text.text
	await frames(40)
	await click.call(g.stage.size / 2.0)
	await frames(6)
	check(g.ui.talk_text.text != said or not g.ui.talk.visible, "and a click hears the next bit")
	await read_on()
	for c: Mini in [Small.Sled.new({}), Small2.Balance.new({})]: # steered by holding the button on one side, and then the other
		g.play(c)
		for i in 200:
			if c.t > 0.0: break
			await frames(1)
		var went: Array[float] = []
		for side: float in [-300.0, 300.0]:
			for on: bool in [true, false]:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = on
				e.position = get_viewport().get_final_transform() * (c.get_global_transform() * (c.area.get_center() + Vector2(side, 0)))
				e.global_position = e.position
				var m := InputEventMouseMotion.new()
				m.position = e.position
				m.global_position = e.position
				Input.parse_input_event(m)
				Input.parse_input_event(e)
				await frames(30 if on else 2)
				if on: went.append(c.lean if c is Small.Sled else c.pace)
		check(went[0] < -0.2 and went[1] > went[0] + 0.2, "%s goes where the mouse is held (%.2f, %.2f)" % ["the sled" if c is Small.Sled else "a stack of plates", went[0], went[1]])
		c.end(1.0, 0.0)
		await frames(10)
		await read_on()


## The jobs that take you farther from the motel: their small games, played well, badly and not at all, and a tour that's got to keep up.
func errands() -> void:
	var was := Settings.level
	for level in 4:
		Settings.level = level
		for how: String in ["well", "badly", "asleep"]:
			var c: Mini = load("res://favors/cross.gd").Stop.new({})
			add_child(c)
			c.set_process(false)
			var secs := 0.0
			var think := 0.0
			while not c.ended and secs < 200.0:
				think -= 1.0 / 60
				if think < 0.0 and how != "asleep":
					think = 0.35 if how == "well" else 0.8
					var worst := 0 if c.cars[0].calm + c.cars[0].far < c.cars[1].calm + c.cars[1].far else 1
					if how == "badly" and randf() < 0.4: worst = 1 - worst
					c.side = [-1, 1][worst]
				c.step(1.0 / 60)
				secs += 1.0 / 60
			print("stop, level %d, %s: %.0f seconds, into its shell %d times" % [level, how, secs, c.hides])
			check(c.ended and (secs < 50.0 if how != "asleep" else true) and (how != "well" or c.hides <= [1, 2, 4, 6][level]), "it gets across, on %d, played %s" % [level, how])
			c.queue_free()
			if how == "asleep": continue
			c = load("res://favors/chips.gd").Rock.new({})
			add_child(c)
			c.set_process(false)
			secs = 0.0
			think = 0.0
			var push := InputEventAction.new()
			push.action = "g_use"
			push.pressed = true
			while not c.ended and secs < 200.0:
				think -= 1.0 / 60
				if think < 0.0 and c.slips < 3 and (c.v > 0.1 or absf(c.a) < 0.05 and absf(c.v) < 0.1 or how == "badly" and randf() < 0.012):
					think = 0.9 if how == "well" else 0.5
					c._input(push)
				if how == "badly" and c.slips == 3 and c.fell == 0.0 and randf() < 0.003: c._input(push)
				c.step(1.0 / 60)
				secs += 1.0 / 60
			print("rock, level %d, %s: %.0f seconds" % [level, how, secs])
			check(c.ended and secs < (30.0 if how == "well" else 90.0), "the bag comes down, on %d, played %s" % [level, how])
			c.queue_free()
		for q in 12: # and the ones farther out: nobody gets stuck in any of them
			var c: Mini = load("res://favors/wire.gd").Tangle.new({})
			add_child(c)
			c.set_process(false)
			while not c.ended:
				var l: Array = c.ends.duplicate()
				l.sort()
				if l != range(c.many()) or c.rows.size() != 4 + c.n: check(false, "every wire comes out somewhere")
				if c.wait <= 0.0: c._pick(c.ends.find(c.ours) if randf() < 0.7 else randi() % c.many())
				c.step(0.1)
			c.queue_free()
			c = load("res://favors/holes.gd").Dig.new({"n": q % 3})
			add_child(c)
			c.set_process(false)
			while c.found == 0.0: # it goes by what it's been told, and by nothing else
				var fits: Array = []
				for x in c.W: for y in c.H:
					var cell := Vector2i(x, y)
					if c.dug.has(cell): continue
					var can: Vector2i = c.can
					c.can = cell
					if c.dug.keys().all(func(d: Vector2i) -> bool: return c._far(d) == c.dug[d]): fits.append(cell)
					c.can = can
				c.at = fits.pick_random()
				c._spade()
			check(c.dug.size() <= 14, "the can's found in %d" % c.dug.size())
			c.queue_free()
		for how: String in ["patiently", "in a temper"]:
			var c: Mini = load("res://favors/holes.gd").Putt.new({})
			add_child(c)
			c.set_process(false)
			var secs := 0.0
			while not c.ended and secs < 400.0:
				if c.wait <= 0.0 and c.v == Vector2.ZERO:
					c.k = randf_range(0.35, 0.7) if how == "patiently" else 1.0
					c.way = (Vector2(c.HOLES[c.n].cup) - c.ball).angle() + randf_range(-0.5, 0.5)
					c._hit()
				c.step(1.0 / 60)
				c.t += 1.0 / 60
				secs += 1.0 / 60
				var out: bool = not Rect2(Vector2.ZERO, c._field().size).has_point(c.ball) or c.HOLES[c.n].in.any(func(w: Array) -> bool: return w[0].has_point(c.ball))
				if out: check(false, "the ball's out of bounds, at %s on hole %d" % [c.ball, c.n + 1])
			check(c.ended and c.total >= 3 and c.total <= 24, "three holes, played %s, in %d" % [how, c.total])
			c.queue_free()
		var st: Mini = load("res://favors/boss.gd").Stamp.new({})
		add_child(st)
		st.set_process(false)
		var long := 0.0
		while not st.ended and long < 300.0:
			if st.mine() and st.next <= 0.0: st._stamp(st.own >= 2) # the rest see to themselves
			st.step(0.1)
			long += 0.1
		check(st.ended and st.own == 2, "everything's settled in the end, whoever does it (%.0f seconds)" % long)
		st.queue_free()
		var tw: Mini = load("res://favors/globe.gd").Tweezers.new({})
		add_child(tw)
		tw.set_process(false)
		long = 0.0
		while not tw.ended and long < 120.0: # steadily, and the first of them's dropped on the way
			var drop: bool = tw.n == 0 and tw.oops == 0 and tw.held
			tw.goal = tw.goal.move_toward(Vector2(20, 60) if drop else tw.to() if tw.held else tw.where[tw.n], 330.0 / 60) if tw.n < 3 else tw.goal
			if tw.n < 3 and tw.tip.distance_to(Vector2(20, 60) if drop else tw.to() if tw.held else tw.where[tw.n]) < 14.0: tw._press()
			tw.t += 1.0 / 60
			tw.step(1.0 / 60)
			long += 1.0 / 60
		check(tw.ended and tw.oops == 1, "all three are put back, one of them twice (%.0f seconds)" % long)
		tw.queue_free()
		var sp: Mini = load("res://favors/soup.gd").Spell.new({"say": "YOU FIRST"})
		add_child(sp)
		sp.set_process(false)
		long = 0.0
		while not sp.ended and long < 200.0:
			if sp._at_spoon() >= 0 and sp.ring[sp._at_spoon()] == sp._next() and randf() < 0.1: sp._take() # a tenth of a second or two late
			sp.step(1.0 / 60)
			long += 1.0 / 60
		check(sp.ended and long < 90.0, "it's spelled out by somebody who's a bit slow (%.0f seconds)" % long)
		sp.queue_free()
	Settings.level = was
	await jump("rest")
	G.flags["favors"] = {"tour": {"n": 2, "day": 0}}
	g.story.town._part = ""
	g.story.town.settle()
	g.put_you(Vector3(10, 0, 43), 90)
	await frames(30)
	var p := g.place
	check(p.folk.has("Bernice") and p.folk.has("Wendell") and p.folk.has("Hal"), "the tour's all there")
	for to: Vector3 in [Vector3(56, 0, 40), Vector3(64.5, 0, 33), Vector3(79, 0, 49), Vector3(68.5, 0, 14), Vector3(89, 0, 34)]:
		var bad_ := 0
		var far := 0.0
		var way := p.path(g.you.position, p.nearest_free(to))
		check(way.size() > 1, "there's a way to %s" % to)
		for q in way:
			while (q - g.you.position).slide(Vector3.UP).length() > 0.1:
				g.you.position += ((q - g.you.position) * Vector3(1, 0, 1)).limit_length(4.6 / 60)
				await frames(1)
				for who: String in ["Bernice", "Wendell", "Hal"]:
					far = maxf(far, p.folk[who].position.distance_to(g.you.position))
					if p.hits(p.folk[who].position, 0.02): bad_ += 1
		await frames(120)
		var near: bool = ["Bernice", "Wendell", "Hal"].all(func(who: String) -> bool: return p.folk[who].position.distance_to(g.you.position) < 5.6)
		check(near and far < 14.0 and bad_ < 20, "they keep up as far as %s (%.1f behind at most, %d times in a wall)" % [to, far, bad_])
	g.put_you(Vector3(12, 0, 42), 0) # and off you go on the map
	await frames(30)
	check(p.folk.Hal.position.distance_to(g.you.position) < 5.0, "and they catch up")
	g.story.town._part = ""
	g.story.town.settle()
	await frames(10)
	check(p.folk.Hal.position.distance_to(g.you.position) < 5.0, "and stay there, when the time of day moves on")


func resting() -> void:
	for id: String in ["hello", "otis", "rest"]: # everybody's in town before the lights come up
		for c in g.ui.over.get_children(): c.free()
		G.wipe()
		G.looks = Maker.usual()
		G.called = "Robin"
		G.step_id = id
		G.save()
		var dark := false
		g.begin(true)
		for i in 900:
			await frames(1)
			dark = dark or g.ui.black.color.a > 0.99 and G.place == "town" and g.place != null
			if dark and g.ui.black.color.a < 0.95: break
		check(dark and g.place.folk.size() > 8, "%d people are in town before the lights come up, at %s" % [g.place.folk.size(), id])
		await frames(200)
		await read_on(200)
	await jump("rest")
	G.day = Days.DONE
	for id: String in ["nine", "twelve", "fifteen"]: G.flags[id] = true
	var ds := g.story.rounds.doorstep
	for k: String in ["floater", "trail"]: # halfway through a job at a door
		ds.clean()
		g.story.rounds.clear_steps()
		G.flags["rooms"] = [{"key": "quarry", "room": 9, "seed": 1277, "twist": "gold", "done": false, "up": k}]
		G.flags["fixed"] = {"sign": true, "cabin1": true}
		G.flags["stayed"] = {}
		g.story.n = g.story.index["rest"]
		await g.story.begin_step()
		await read_on()
		var knock := func() -> void: await g.use("door9")
		knock.call()
		for i in 900:
			await frames(4)
			if g.busy == 0 and G.step_id == "o_0": break
			if g.ui.talk.visible and i % 6 == 5: await press(JOY_BUTTON_A)
		var first := "o_heavy1" if k == "floater" else "o_note0"
		var use := func(id: String) -> void: await g.use(id)
		await beside(first)
		use.call(first)
		await frames(20)
		await read_on()
		var step := G.step_id
		check(step == ("o_0" if k == "floater" else "o_1"), "%s: one of them's seen to" % k)
		for way: String in ["rest", "cabin"]:
			if way == "rest": await off_and_on()
			else: # a stay in a cabin, in the middle of it
				use.call("door21")
				for i in 200:
					await frames(4)
					if g.story.cabins.on() and G.place.begins_with("dream_") and g.busy == 0: break
					if g.ui.talk.visible: await press(JOY_BUTTON_A)
				check(g.story.cabins.on(), "%s: in at the cabin (%s %s busy %d, %s)" % [k, G.step_id, G.place, g.busy, g.ui.talk_text.text])
				var c: Cabin = g.story.cabins.dreams[G.flags.stay.key]
				var done := func() -> void: await g.story.cabins.finish(c)
				done.call()
				for i in 600:
					await frames(4)
					if g.ui.talk.visible and i % 4 == 3: await press(JOY_BUTTON_A)
					if G.place == "town" and g.busy == 0 and ds._k == k: break
				await read_on()
			var l: Array = g.place.things.keys().filter(func(id: String) -> bool: return id.begins_with("o_"))
			check(G.place == "town" and G.step_id == step and ds._k == k, "%s, %s: still at it (%s %s %s)" % [k, way, G.place, G.step_id, ds._k])
			check(l.size() == (2 if k == "floater" else 1) and not first in l, "%s, %s: what's left is out, and no more than that (%s)" % [k, way, l])
			check(g.place.folk.has("Burt") or g.place.folk.has(ds.who()), "%s, %s: and so are they" % [k, way])
			check(g.story.targets(g.story.now).all(func(id: String) -> bool: return G.did(G.step_id + ":" + id) or g.place.things.has(id)), "%s, %s: there's nothing wanted that isn't there" % [k, way])
		for i in 6000:
			if G.step_id == "rest" and g.busy == 0: break
			await frames(1)
			if g.ui.talk.visible and i % 20 == 0: await press(JOY_BUTTON_A)
			if g.busy > 0 or G.step_id == "rest": continue
			var l: Array = g.story.targets(g.story.now).filter(func(id: String) -> bool: return g.story.wants(id) and g.place.things.has(id))
			if l.is_empty(): continue
			await beside(l[0])
			use.call(l[0])
			await frames(4)
		check(G.step_id == "rest" and G.flags.rooms[0].get("upped", false) and not G.flags.has("upon"), "%s: and it can be finished (%s %s %s busy %d)" % [k, G.step_id, G.flags.rooms, G.flags.get("upon"), g.busy])
	# a dream that's been caught, and not yet put back
	var loose := g.story.rounds.loose
	G.flags["loose"] = [{"key": "clock", "with": "", "seed": 77, "area": 1, "nights": 0, "got": 0, "at": []}]
	loose.begin(0)
	var was := g.story.steps.filter(func(st: Dictionary) -> bool: return st.id.begins_with("o_")).map(func(st: Dictionary) -> String: return st.id + st.goal)
	loose.putting()["got"] = 6
	G.step_id = "o_1"
	loose.add_steps()
	check(was == g.story.steps.filter(func(st: Dictionary) -> bool: return st.id.begins_with("o_")).map(func(st: Dictionary) -> String: return st.id + st.goal), "what's still to do is the same after a rest: %s" % [was])
	await g.story.rounds.leave_off()
	G.flags.erase("loose")
	# a note from somebody who isn't one of this week's
	var bt := g.story.between
	bt.wake()
	G.flags.between.ties = []
	G.flags["note"] = {"from": "quarry", "to": "bag", "n": 4, "kind": "pals"}
	var got := [false]
	var give := func() -> void: got[0] = await bt.chat(bt.named("bag"))
	give.call()
	await frames(20)
	await read_on()
	check(got[0] and not G.flags.has("note"), "a note from last week can still be handed over")
	# the last night of a week, stopped halfway through the morning
	G.flags["rested"] = 6
	G.flags["said_6"] = true
	G.save()
	var night_ := int(G.saved().flags.rested)
	var sleep := func() -> void: await g.story.rounds.lie_down()
	sleep.call()
	var midway := false
	for i in 900:
		await frames(2)
		if int(G.flags.rested) == 7 and g.ui.talk.visible:
			midway = true
			check(int(G.saved().flags.rested) == night_, "nothing's written down till the morning's been told")
			break
		if page(): (page() as Mini).end()
	check(midway, "there's something said of a Monday")
	await read_on()
	await frames(30)
	check(int(G.saved().flags.rested) == 7, "and then it is")
	# the last of several things done, and switched off before whatever's next
	for st: Dictionary in g.story.steps:
		if not st.get("at") is Array or st.at.size() < 2 or st.get("one", false) or st.get("stay", false) or not st.get("place", "").begins_with("dream_") or not g.story.dreams.has(st.place.trim_prefix("dream_")): continue
		var next: String = g.story.steps[g.story.index[st.id] + 1].id
		await jump(st.id)
		for id: String in st.at: G.done(st.id + ":" + id)
		G.save()
		await off_and_on()
		check(G.step_id == next, "%s was all done, so it's %s (%s)" % [st.id, next, G.step_id])
		break


## What The Basement Files taught us: stopping while somebody's talking, a controller that dies with a button held, two people talking at once,
## news behind a page, settings that got spoiled, and something that forgets to let go of you.
func borrowed() -> void:
	g._leave_place() # the last part stops in the middle of a dream
	await jump("room5")
	# stopping in the middle of a sentence
	g.talk([["Maureen", "This is a sentence that somebody's in the middle of."]])
	await frames(20)
	check(g.ui.talk.visible, "somebody's talking")
	await press(JOY_BUTTON_START)
	await frames(4)
	check(page() is Mini.Menu and g.ui.talk.modulate.a == 0.0 and g.ui.over.z_index > 0, "stopping puts what's being said out of the way")
	await press(JOY_BUTTON_B)
	await frames(4)
	check(page() == null and g.ui.talk.visible and g.ui.talk.modulate.a == 1.0 and g.ui.over.z_index == 0, "and it's back afterward")
	await read_on()
	# the controller goes with everything held down
	down(JOY_BUTTON_X, true)
	stick(Vector2(0, 1))
	await frames(12)
	Input.joy_connection_changed.emit(0, false)
	await frames(10)
	check(InputMap.get_actions().filter(func(a: StringName) -> bool: return Input.is_action_pressed(a)).is_empty(), "nothing's held once the controller's gone")
	get_tree().paused = false
	while page(): g.close_top(); await frames(2)
	var was := g.you.position
	await frames(60)
	check(g.you.position.distance_to(was) < 0.1, "and you don't walk off by yourself")
	stick(Vector2.ZERO)
	down(JOY_BUTTON_X, false)
	await frames(4)
	# two at once
	var said := G.said.size()
	var p := Person.make("Maureen", Cast.look("Maureen"))
	g.place.add_child(p)
	p.position = g.you.position + Vector3(0.8, 0, 0.6)
	g.ui.quiet()
	g.bark("This is something quite long about the ice machine.")
	g.bark("And this is somebody next to you, with just as much to say.", p)
	await frames(8)
	check(g.ui.barks.size() == 2 and not g.ui.barks[0][1].get_rect().intersects(g.ui.barks[1][1].get_rect()), "two people talking at once can both be read")
	check(G.said.size() == said + 2, "and both are in what was said")
	p.queue_free()
	g.ui.quiet()
	var speed: int = Settings.reading
	Settings.reading = 0
	check(UI.linger() > 1.3, "unhurried goes for what's said in passing too")
	Settings.reading = speed
	# news behind a page
	for c in g.ui.toasts.get_children(): c.free()
	g.settings()
	await frames(4)
	g.ui.toast("Something happened", "It really did.")
	await frames(60)
	check(g.ui.toasts.get_child_count() == 0, "news waits while there's a page up")
	# putting the settings back
	var loud: Variant = Settings.wobble
	Settings.wobble = not loud
	var m := page() as Mini.Menu
	for i in m.rows.size(): if m.rows[i][0] is String and m.rows[i][0].begins_with("Put them back"): m.at_ = i
	await press(JOY_BUTTON_A)
	await frames(4)
	check(page() != m and Settings.wobble != loud, "putting the settings back asks first")
	await press(JOY_BUTTON_A)
	await frames(4)
	check(page() == m and Settings.wobble != loud, "and it's on the one that leaves them alone")
	Settings.wobble = loud
	while page(): g.close_top(); await frames(2)
	await frames(10)
	check(g.ui.toasts.get_child_count() == 1, "and then the news can be seen")
	# settings that only got half written
	Settings.save()
	Settings.save()
	var f := FileAccess.open(Settings.PATH, FileAccess.WRITE)
	f.store_string("[game]\n\nwob")
	f.close()
	Settings.wobble = not loud
	Settings._ready()
	check(Settings.wobble == loud, "half-written settings come back from the ones before")
	Settings.save()
	# the arrow, for those who'd sooner have the map
	G.place = "town"
	Settings.arrow = false
	check(not UI.arrowed(), "the arrow can be turned off")
	G.place = "dream_breakfast"
	check(UI.arrowed(), "and it's still there where there's no map")
	G.place = "town"
	Settings.arrow = true
	check(UI.arrowed(), "and turned on again")
	# something that never lets go of you
	g.busy = 1
	await frames(60 * 42)
	check(g.busy == 0, "nobody's stuck for good")
	g.busy -= 1
	check(g.busy == 0, "and letting go twice doesn't matter")


func doorsteps() -> void:
	await jump("rest")
	G.day = Days.DONE
	for id: String in ["nine", "twelve", "fifteen"]: G.flags[id] = true
	var ds := g.story.rounds.doorstep
	var turn := 0
	for k: String in Doorstep.ALL:
		if Doorstep.only != "" and not k in Doorstep.only.split(","): continue
		for key: String in ["quarry", "museum"] if turn % 2 == 0 else ["bag", "golf"]:
			turn += 1
			if G.place != "town": await g.go("town", "lot")
			ds.clean()
			G.flags.erase("round")
			g.story.rounds.clear_steps()
			var room: int = [3, 7, 12, 10][turn % 4]
			var q := {"key": key, "room": room, "seed": 1200 + turn * 77, "twist": "gold", "done": false, "up": k}
			G.flags["rooms"] = [q]
			g.story.n = g.story.index["rest"]
			g.story.town._part = ""
			await g.story.begin_step()
			await read_on()
			var door := "door%d" % room
			await beside(door)
			var tips := G.tips
			var named := "%s, room %d" % [k, room]
			var use := func(id: String) -> void: await g.use(id)
			check(g.busy == 0 and page() == null and G.step_id == "rest", "%s: ready (%d %s %s)" % [named, g.busy, page(), G.step_id])
			use.call(door)
			for i in 900:
				await frames(4)
				if i % 9 == 0 and not k in Doorstep.AWAY: await snap("%s%d-%02d" % [k, room, i / 9])
				if G.place != "town" or g.busy == 0 and G.step_id == "o_0": break
				if g.ui.talk.visible and i % 6 == 5: await press(JOY_BUTTON_A)
			if not k in Doorstep.AWAY:
				check(ds._off.is_empty(), "%s: the lampposts are back" % named)
				check(G.place != "town" and q.get("upped", false) and G.tips > tips, "%s: seen to on the step, and in you go" % named)
				await read_on()
				continue
			check(G.step_id == "o_0" and G.place == "town", "%s: off you go" % named)
			if k == "twins": check(g.story.cats._town.all(func(c: Dictionary) -> bool: return c.high or c.n.position.distance_to(ds._at()) > 4.0), "%s: and no cat's sitting on anybody's feet" % named)
			await frames(60)
			await snap("%s%d-out" % [k, room])
			var who: String = g.story.dreams[key].own
			if turn % 2 == 0: # some other time
				await g.story.rounds.leave_off()
				await frames(5)
				check(G.step_id == "rest" and not q.get("upped", false) and ds._k == "" and not g.place.things.keys().any(func(id: String) -> bool: return id.begins_with("o_")), "%s: it can be left, and nothing's left behind" % named)
				await beside(door)
				use.call(door)
				for i in 900:
					await frames(4)
					if g.busy == 0 and G.step_id == "o_0": break
					if g.ui.talk.visible and i % 6 == 5: await press(JOY_BUTTON_A)
			for i in 9000:
				if q.get("upped", false) and G.step_id == "rest": break
				await frames(1)
				if g.busy > 0:
					if g.ui.talk.visible and i % 20 == 0: await press(JOY_BUTTON_A)
					continue
				var st: Dictionary = g.story.now
				if st.has("bot"):
					var to: Vector3 = st.bot.call()
					var d := (to - g.you.position) * Vector3(1, 0, 1)
					g.you.position += d.limit_length(0.09)
					if d.length() > 0.02: g.you.turn(atan2(d.x, d.z))
					if i % 250 == 249: await snap("%s%d-half%d" % [k, room, i / 250])
				else:
					var l: Array = g.story.targets(st).filter(func(id: String) -> bool: return g.story.wants(id) and g.place.things.has(id))
					if l.is_empty(): continue
					if k != "twins": check(g.place.behind(g.place.things[l[0]].at) == "" and not g.place.hits(g.place.nearest_free(g.place.things[l[0]].at), 0.1), "%s: %s can be seen, and got to (%s %s)" % [named, l[0], g.place.things[l[0]].at, g.place.behind(g.place.things[l[0]].at)])
					await beside(l[0])
					await snap("%s%d-%s" % [k, room, l[0].trim_prefix("@")])
					use.call(l[0])
			check(q.get("upped", false) and G.step_id == "rest" and G.tips > tips and ds._k == "", "%s: all done, and the room's still to do" % named)
			check(g.story.targets(g.story.now) == [door] and not g.place.things.keys().any(func(id: String) -> bool: return id.begins_with("o_")), "%s: and nothing's left behind" % named)
			if g.place.folk.has(who): check(g.place.folk[who].scale.x > 0.9 and g.place.folk[who].position.y < 1.0, "%s: %s is the right size, and on the ground" % [named, who])
	if G.place != "town": await g.go("town", "lot")
	for room: int in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12]: # there's room for it at every door, and nobody's put the other side of a wall
		G.flags["rooms"] = [{"key": "museum", "room": room, "seed": 7, "twist": "gold", "done": false}]
		ds._room = room
		for far: float in [1.9, 3.4]: check(ds._by_door(ds._yours(far)) and ds._yours(far) != ds._at(), "room %d: you've somewhere to stand (%s)" % [room, ds._yours(far)])
		var by: Vector3 = ds._yours(1.9) - ds._at() - ds._out() * 0.5
		check(by.x + by.z < 1.6 and absf(by.x - by.z) > 1.4, "room %d: and it's not in front of whoever's talking (%s)" % [room, by])
		check(ds._along().dot(ds._yours(1.9, true) - ds._at()) * ds._side() < 0.5, "room %d: and nothing marches through you" % room)
		check(ds._row().all(ds._by_door), "room %d: so have three of them (%s)" % [room, ds._row()])
		check(ds._by_door(g.place.nearest_free(ds._up())), "room %d: and somebody coming down (%s)" % [room, ds._up()])
		var off := ds._far()
		check(g.place.trek(off, ds._at()) < 45.0 and g.place.trek(off, ds._at()) > 12.0, "room %d: it's a fair walk home (%d)" % [room, int(g.place.trek(off, ds._at()))])
	ds._room = 0
	G.flags["rooms"] = []
	Doorstep.only = ""
	var ups := []
	for i in 27: # and dealt out fairly
		var out := [{"key": "museum", "room": 7, "seed": 1, "twist": "gold", "done": false}]
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		while not out[0].has("up"): ds.deal(out, rng, "")
		ups.append(out[0].up)
	check(range(3).all(func(n: int) -> bool: return Doorstep.ALL.keys().all(func(k: String) -> bool: return k in ups.slice(n * 9, n * 9 + 9))), "none comes round again till they all have")


## The late small games, played by somebody who sees things a quarter of a second after they've happened and presses a bit
## unevenly: nobody's stuck, however hard they like it, and it does get harder.
func harder() -> void:
	var was: int = Settings.level
	var mean := {}
	for level in 4:
		Settings.level = level
		for kind: String in ["cups", "tray", "chop"]:
			var sum := 0.0
			for turn in 3:
				seed(turn * 7 + 3)
				var m: Mini = Small3.Carry.new({}) if kind == "cups" else Small.Sled.new({"what": "Mittens"}) if kind == "tray" else Small2.Chop.new({})
				var got := [-1.0]
				var run := func() -> void: got[0] = await g.play(m)
				run.call()
				await frames(60)
				var sees := []
				var due := {}
				for i in 60 * 120:
					if m.ended or got[0] >= 0.0: break
					match kind:
						"cups":
							var c := m as Small3.Carry
							sees.append(Vector2(0.45 if c.to_edge() * Small3.Carry.LONG < 260.0 or c.gone < 0.02 else 0.9, 0))
						"tray":
							var c := m as Small.Sled
							var to := 0.0
							var best := INF
							for q: Array in c.things: if not q[3] and q[2] == 0 and q[0] > c.gone and q[0] - c.gone < best:
								best = q[0] - c.gone
								to = q[1]
							sees.append(Vector2(clampf((to - c.x) * 4.0, -1.0, 1.0), 0))
						"chop":
							var c := m as Small2.Chop
							for q: Array in c.notes:
								if not due.has(q[0]): due[q[0]] = q[0] + randfn(0.0, 0.045)
								if q[2] == 0 and due[q[0]] > 0.0 and c.clock >= due[q[0]]:
									due[q[0]] = -1.0
									c._chop()
					if sees.size() > 15: sees.pop_front()
					if not sees.is_empty(): stick(sees[0])
					await frames(1)
				stick(Vector2.ZERO)
				for i in 300:
					if got[0] >= 0.0: break
					await frames(1)
				if got[0] < 0.0: check(false, "%s can be finished at level %d" % [kind, level])
				sum += got[0]
				await frames(20)
			mean["%s%d" % [kind, level]] = sum / 3.0
			print("HARDER %s level %d: %.2f" % [kind, level, sum / 3.0])
	Settings.level = was
	for kind: String in ["cups", "tray", "chop"]:
		check(mean[kind + "3"] >= 0.45, "%s can be done on Extra spicy (%.2f)" % [kind, mean[kind + "3"]])
		check(mean[kind + "3"] <= mean[kind + "1"] + 0.05, "and it's no easier than on Regular (%.2f)" % mean[kind + "1"])


func unlike() -> void:
	await jump("rest")
	G.day = Days.DONE
	G.flags["fifteen"] = true
	var u := g.story.rounds.unlike
	for who: String in ["Robin", "Megan"]:
		for i in 60: if Unlike.which(i, who) == Unlike.which(i + 1, who): check(false, "two days alike, %d" % i)
	for i in 3: check(range(i * 10, i * 10 + 10).map(func(d: int) -> String: return Unlike.which(d, "Robin")).all(func(k: String) -> bool: return range(i * 10, i * 10 + 10).any(func(d: int) -> bool: return Unlike.which(d, "Robin") == k)), "a bag's got one of each")
	g.story.n = g.story.index["rest"]
	g.story.now = g.story.steps[g.story.n]
	G.step_id = "rest"
	if G.place != "town": await g.go("town", "lot")
	for k: String in Unlike.ALL:
		G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
		G.flags["unlike"] = {"day": int(G.flags.rested), "k": k, "got": [], "done": false}
		g.put_you(g.place.nearest_free(Vector3(40, 0, 36)))
		await frames(20)
		var things := func() -> Array: return g.place.things.keys().filter(func(id: String) -> bool: return id.begins_with("u_"))
		check(not things.call().is_empty() and not u.errand().is_empty() and u.notes().size() == 1, "%s is out" % k)
		for id: String in things.call(): check(g.place.behind(g.place.things[id].at) == "", "%s can be seen" % id)
		g.story.nights._dressed = "" # as if you'd only just come in
		g.story.nights.dress()
		check(g.place.snow == (k == "snow"), "%s has snow on the ground if it's a snowy day, and only then" % k)
		check((Ambience.now(g, 9.0) == "airwinter") == (k == "snow"), "%s sounds like snow if there is some" % k)
		var tips := G.tips
		match k:
			"tune":
				for i: int in Unlike.TUNE:
					g.put_you(Vector3(45, 0, 36.5))
					await frames(3)
					g.put_you(u._slab(i))
					await frames(3)
			"balls", "snow":
				for turn in 6000:
					if u.done(): break
					if u._balls.is_empty() or u._balls.all(func(q: Dictionary) -> bool: return q["in"]):
						await frames(1)
						continue
					var q: Dictionary = u._balls.filter(func(w: Dictionary) -> bool: return not w["in"])[0]
					var home := Vector3(29, 0, 24) if k == "balls" else Vector3(30, 0, 41)
					var way: Vector3 = (home - q.at).normalized()
					way = way.rotated(Vector3.UP, sin(turn * 0.01) * 0.8)
					if k == "snow": way = way.rotated(Vector3.UP, turn * 0.002)
					g.you.position = q.at - way * (float(q.r) + 0.2)
					g.you.speed = 3.0
					await frames(1)
			"doors":
				for i in [0, 3]:
					await g.use("u_door%d" % i)
					await frames(5)
					check(g.you.position.distance_to(Unlike.DOORS[[1, 0, 3, 2][i]][0]) < 5.0, "door %d comes out at the other one" % i)
			"dominoes":
				g.put_you(u._row[0].at)
				for i in 700:
					if u.done(): break
					await frames(1)
				g.put_you(g.place.nearest_free(Vector3(40, 0, 36)))
				await frames(900)
				check(u._row.all(func(q: Dictionary) -> bool: return q.a == 0.0), "and they get up again")
			"bubbles":
				for i in Unlike.POPS.size():
					g.you.position = g.place.things["u_bubble%d" % i].at
					await frames(3)
			"calls":
				for i in 3:
					g.use("u_phone")
					await frames(3)
					await read_on()
					await frames(5)
			"moon", "sheep":
				for turn in 12: # till they've been counted right
					if u.done(): break

					if k == "moon":
						u._settle_moon()
						await read_on()
						await press(JOY_BUTTON_A)
						await frames(80)
						for i in 3000:
							if not page() is Lull or (page() as Lull).ended: break
							if (page() as Lull).turn_off() < 0.15: await press(JOY_BUTTON_A)
							else: await frames(1)
						await frames(200)
						await read_on()
					else:
						u._count()
						for i in 1200:
							if g.ui.choices.get_child_count() > 0: break
							await frames(1)
						await frames(40)
						await press(JOY_BUTTON_A)
						await frames(10)
						await read_on()
					await frames(10)
			"pancake":
				g.put_you(Unlike.CAKE)
				for i in 1500:
					if u.done(): break
					u._spring.pressed = 0.1
					await frames(1)
		await frames(120)
		check(u.done() and is_equal_approx(G.tips, tips + Unlike.PAY), "%s can be done, and pays once" % k)
		check(g.busy == 0 and page() == null, "%s leaves nothing open" % k)
		if u._spring: u._spring.stop()
	G.flags["rested"] = int(G.flags.rested) + 1
	G.flags["unlike"] = {"day": int(G.flags.rested), "k": "sheep", "got": [], "done": false}
	await frames(10)
	check(g.place.things.keys().filter(func(id: String) -> bool: return id.begins_with("u_")) == ["u_sheep"] and not g.place.snow, "and yesterday's has all gone")


## The hills through the machine at the edge of town, and the blanket, with everybody on it.
func valley() -> void:
	await jump("measure")
	await frames(60)
	await read_on()
	for round: Array in [["pool", 0], ["look", 2]]:
		g.play(Hark.new({"which": round[0], "heard": round[1]}))
		await frames(60)
		var hk := page() as Hark
		await press(JOY_BUTTON_A)
		check(hk.got < 0.0 and hk.said != "", "too soon, and it says so, and nothing's lost")
		while hk.count < 10.6 and hk.t < 20.0: await frames(1)
		check(hk.told() == (round[1] == 0), "it stops telling you the number once you know it")
		await press(JOY_BUTTON_A)
		check(hk.got > 9.7, "you say when it turns")
		await frames(330)
		check(page() == null and g.busy == 0 and g.story.town.swell < 0.0, "and it's a hill, and the pool's a pool again")
	await jump("tuckin")
	await frames(60)
	await read_on()
	await beside("look")
	await press(JOY_BUTTON_A)
	for i in 300:
		if page() is Acre: break
		await press(JOY_BUTTON_A) if g.ui.talk.visible else await frames(4)
	var ac := page() as Acre
	await frames(60)
	for i in 7: await press([JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT][ac.todo[i]])
	check(ac.n == 7, "seven pulls, and it's up")
	await frames(300)
	await read_on()
	check(page() == null and G.did("tuckin") or G.step_id != "tuckin", "and in it goes")
	await jump("ears")
	await frames(60)
	await read_on()
	for n in 3:
		g.play(Hark.Far.new({"box": n, "at": g.place.things["ear%d" % n].node}))
		await frames(60)
		var fa := page() as Hark.Far
		await press(JOY_BUTTON_A)
		check(fa.felt.is_empty() and fa.said != "", "that's only the breathing")
		for i in fa.wants():
			var due: float = Hark.Far.FIRST[n] + i * Hark.Far.APART + (Hark.Far.EVERY[n] if n == 1 else 0.0)
			while fa.t < due: await frames(1)
			await press(JOY_BUTTON_A)
		check(fa.felt.size() == fa.wants(), "and that's it, behind it")
		await frames(150)
		check(page() == null and g.busy == 0, "and you get up")
	await jump("ask")
	await frames(60)
	await read_on()
	g.play(Dime.new({}))
	await frames(60)
	var di := page() as Dime
	di.at = Vector2(812, di.top(812.0) - 12.0)
	await frames(60)
	check(di.seen.is_empty(), "there's no goat till you've seen the rest")
	check(di.hint() == "", "and nobody tells you where to look yet")
	di._since = 30.0
	check(di.hint() != "", "till you've been at it a while")
	for q: Array in [[610.0, 30.0], [1110.0, 190.0]]:
		di.at = Vector2(q[0], di.top(q[0]) + q[1])
		await frames(40)
	check(di.seen.size() == 2 and di.hint() == "", "a crease and a hem")
	var way := Vector2(812.0, di.top(812.0) - 12.0) - di.at
	while di.seen.size() < 3 and di.t < 60.0: # all the way there on the stick
		way = Vector2(812.0, di.top(812.0) - 12.0) - di.at
		stick((way / 60.0).limit_length(1.0))
		await frames(1)
	stick(Vector2.ZERO)
	check(di.seen.has("goat"), "and then there's a goat")
	await frames(330)
	check(page() == null and g.busy == 0, "and that's your ten cents")
	await jump("eleven_corners")
	await frames(90)
	await read_on()
	var d: Eleven = g.story.dreams.eleven
	await beside("corner0")
	await press(JOY_BUTTON_A)
	for i in 300:
		if page() is Heave: break
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		else: await frames(5)
	var h := page() as Heave
	check(h != null and d.crew.size() == 1 and not d.crew[0].visible, "you've got hold of a corner, on your own")
	if h == null: return
	await frames(240)
	check(h.k == 0.0, "it won't pull itself")
	while is_instance_valid(h) and not h.ended and h.t < 40.0:
		var was := h.k
		var on := not h.heaving()
		down(JOY_BUTTON_A, true)
		await frames(1)
		if on and is_instance_valid(h) and not h.heaving() and h.k > was: check(false, "pulling while they breathe does nothing")
	down(JOY_BUTTON_A, false)
	await frames(30)
	check(d.crew.is_empty() or d.crew[0].visible, "and there's somebody behind you")
	await read_on()
	await frames(20)
	check(G.did("eleven_corners:corner0") and d.crew.is_empty() and g.you.pose == "stand" and g.busy == 0, "one corner, and you're back on your feet")
	await beside("corner1")
	await press(JOY_BUTTON_A)
	for i in 300:
		if page() is Heave: break
		if g.ui.talk.visible: await press(JOY_BUTTON_A)
		else: await frames(5)
	check(d.crew.size() == 3, "three of them, on the next")
	await press(JOY_BUTTON_B) # and somebody who's had enough of pulling
	await frames(10)
	await pick("Skip")
	await frames(60)
	await read_on()
	await frames(20)
	check(G.did("eleven_corners:corner1") and g.busy == 0 and d.p.folk["Mr. Tuttle"].visible, "it can be skipped, and nobody's gone missing")


## What people say about a thing before it's happened and after, and what they say as you go by.
func street() -> void:
	var s := g.story
	for day: int in NotYet.TILL: for who: String in NotYet.TILL[day]:
		var q: Array = NotYet.TILL[day][who]
		var l: Array = []
		for t: Dictionary in [Days.TALK, Week.TALK, Later.TALK, Staff.TALK, Finale.TALK]: l += t.get(who, {}).get(day, [])
		var those := l.filter(func(w: Variant) -> bool: return w is String and w.begins_with(q[1]))
		check(s.index.has(q[0]) and those.size() == 1, "day %d, %s waits for \"%s\"" % [day, who, q[0]])
		if not s.index.has(q[0]) or those.is_empty(): continue
		G.day = day
		s.n = s.index[q[0]]
		var before := s.days.lines(who)
		s.n += 1
		check(not those[0] in before and before.size() > 0 and those[0] in s.days.lines(who), "and then says it")
	await jump("room5b")
	s = g.story
	G.day = 5
	s.town.settle()
	check(G.place == "town" and G.day == 5, "day five, in town (%s %d)" % [G.place, G.day])
	var far := []
	for m: Array in Neighbors.MEET: # somewhere in the day they've got to be near enough to each other
		var near := ["am", "pm", "eve"].any(func(part: String) -> bool:
			var a: Array = Town.SPOTS[m[0]].get(part, [])
			var b: Array = Town.SPOTS[m[1]].get(part, [])
			return not a.is_empty() and not b.is_empty() and Vector2(a[0], a[1]).distance_to(Vector2(b[0], b[1])) < Neighbors.APART)
		if not near and not (m[0] + "-" + m[1]) in far: far.append(m[0] + "-" + m[1])
	check(far.is_empty(), "everybody who talks to somebody can reach them %s" % [far])
	for what: String in Neighbors.SAW: check(Neighbors.SAW[what].has("") and Neighbors.SAW[what].keys().all(func(w: String) -> bool: return w == "" or Neighbors.PASS.has(w)), "anybody could have seen it: " + what)
	var nb := s.neighbors
	s.now = {"id": "rest", "goal": "", "at": "nowhere"}
	G.flags.erase("street")
	G.flags.erase("saw")
	g.put_you(g.place.folk["Bev"].position + Vector3(-1.0, 0, 3.4), 0.0)
	await frames(30) # whoever's out of sight isn't drawn
	nb.saw("bell")
	check(G.flags.get("saw", {}).has("bell"), "somebody saw that")
	check(nb.brought_up(G.flags.saw.bell[0]) == "", "and doesn't say so right away")
	nb._hush = 0.0
	g.ui.quiet()
	var heard := []
	for i in 1500:
		await frames(1)
		for b: Array in g.ui.barks: if not b[1].text in heard: heard.append(b[1].text)
	check(heard.size() >= 2 and heard.size() <= 12, "two people carry on talking, and then it's quiet (%s)" % [heard])
	await snap("street")
	G.flags.saw = {"bell": ["Bev", 4.0, "eve"]}
	nb._on = {}
	nb._hush = 0.0
	g.ui.quiet()
	g.put_you(g.place.folk["Bev"].position + Vector3(0, 0, 2.6), 180.0)
	await frames(8)
	check(g.ui.barks.size() == 1 and "last night" in g.ui.barks[0][1].text, "and it comes up the day after (%s)" % [g.ui.barks.map(func(b: Array) -> String: return b[1].text)])
	await snap("street2")
	check("bell" in G.flags.street, "and only the once")


# ---------------------------------------------------------------- Hem Street

## A question's up, and this is the answer to it.
func _say(first := true) -> void:
	for i in 200:
		if g.ui._asking: break
		await frames(1)
	if not first: await press(JOY_BUTTON_DPAD_DOWN)
	await press(JOY_BUTTON_A)
	for i in 400:
		if g.busy == 0: return
		if not g.ui._asking and i % 6 == 5: await press(JOY_BUTTON_A)
		await frames(1)


## The mats, put right by hand, and who's in when.
func hem() -> void:
	await jump("yawns")
	G.day = 3
	G.hour = 15.0
	var hem_: Hem = g.story.hem
	var f: Favor = g.story.favors.of("mats")
	var p: Place = g.place
	g.story.town.settle()
	check(p.things.hem1.door.lock == "" and p.things.hem2.door.lock != "" and p.things.hem4.door.lock != "", "Walt's is open, and Doris is at work")
	for i in 8: check(p.path(p.spots.street, p.spots["hem%d" % (i + 1)]).size() > 1, "you can walk to No. %d" % (i + 1))
	for id: String in ["barber", "firehouse", "hem3", "hem5", "hem6", "hem7", "hem8"]:
		var had: int = int(G.flags.get("knocks", {}).get(id, 0))
		await beside(id)
		g.use(id)
		for i in 300:
			if g.busy == 0: break
			if i % 6 == 5: await press(JOY_BUTTON_A)
			await frames(1)
		check(g.busy == 0 and int(G.flags.knocks.get(id, 0)) == had + 1, "you can knock at %s" % p.things[id].name)
	G.flags["favors"] = {"mats": {"n": 1, "day": g.story.favors.today() - 1000}}
	G.flags["fav_off"] = {"mats": g.story.favors.today() - 1000}
	g.story.town._part = ""
	g.story.town.settle()
	check(f.left().size() == 6 and f.at() != range(6), "six doormats, and they're all wrong")
	await beside("mat1")
	await snap("mats")
	var moves := 0
	var i := 0
	while f.n() == 1 and moves < 12: # whatever you've got goes where it belongs, and you go on with what was there
		moves += 1
		await beside("mat%d" % (i + 1))
		g.use("mat%d" % (i + 1))
		await _say()
		if f.n() == 1:
			if f.hand() >= 0: i = f.hand()
			else: i = range(6).filter(func(k: int) -> bool: return f.at()[k] != k)[0]
	check(f.n() == 2 and moves < 12, "and they're all home, in %d goes" % moves)
	check(f.waiting() and f.at() == range(6), "they stay there till tomorrow")
	G.day = 4
	check(not f.waiting() and f.at()[3] == 1, "and in the morning No. 4's got Doris's again")
	G.flags.favors["mats"] = {"n": 5, "day": g.story.favors.today(), "said": 1}
	hem_.settle()
	check(p.things.hem4.door.lock == "" and f.words() != "", "once it's got one of its own, it's open")
	G.hour = 20.0
	for who: String in Hem.HOME: g.story.town._seen["%s%d all" % [who, G.day + g.story.rounds.season.rested()]] = true
	g.story.town._part = ""
	g.story.town.settle()
	var in_ := Hem.HOME.keys().filter(func(who: String) -> bool: return hem_.home(who))
	check(in_.size() > 1, "in the evening there's somebody home (%s)" % ", ".join(in_))
	g.put_you(Vector3(12.6, 0, 69.6), 225.0)
	await snap("evening")
	check(hem_.home("Doris") == (p.things.hem2.door.lock == ""), "and Doris's door's open if she is")
	check(in_.is_empty() or await hem_.chat(in_[0]) and not await hem_.chat(in_[0]), "they've got one thing to say, and that's all for tonight")
	g.story.town._seen = {}
