extends Node
## You never walk by yourself: a stick that leans, a controller that dies, a key or mouse button nobody let go of. And you never stop for
## as long as you really are pushing. godot --headless --fixed-fps 20 --path game res://tests/adrift.tscn
var g: Game
const FPS := 20.0 # as it says up there
var bad := 0


func check(ok: bool, what: String) -> void:
	printerr(("ok    " if ok else "WRONG ") + what)
	if not ok: bad += 1


func stick(v: Vector2, pad := 0) -> void:
	for i in 2:
		var e := InputEventJoypadMotion.new()
		e.device = pad
		e.axis = (JOY_AXIS_LEFT_X if i == 0 else JOY_AXIS_LEFT_Y) as JoyAxis
		e.axis_value = v[i]
		Input.parse_input_event(e)


func key(k: Key, down: bool, echo := false) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	e.echo = echo
	Input.parse_input_event(e)


func mouse(down: bool, at := Vector2(900, 600)) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	e.global_position = at
	Input.parse_input_event(e)


func arrow(b: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = down
	Input.parse_input_event(e)


## In a corner of Room 0 till nobody can be there, and then out on the floor. How far you go from there by yourself.
func corner() -> float:
	await on(16.0, Callable(), false)
	g.you.position = ROOM
	return await on(1.5, Callable(), false)


## Goes on for so many seconds, back in the middle of the street whenever you've got anywhere. How far you walked in the last of them.
func on(secs: float, each := Callable(), back := true) -> float:
	var far := 0.0
	for i in int(secs * FPS):
		if each.is_valid(): each.call(i)
		var was := g.you.position
		await get_tree().process_frame
		if i >= int(secs * FPS) - int(FPS): far += was.distance_to(g.you.position)
		if back and g.you.position.distance_to(MID) > 5.0: g.you.position = MID
	return far

const MID := Vector3(48, 0, 42)
const ROOM := Vector3(53, 0, 7.6)


func fresh() -> void:
	for p in 2: stick(Vector2.ZERO, p)
	arrow(JOY_BUTTON_DPAD_DOWN, false)
	for k: Key in [KEY_S, KEY_D]: key(k, false)
	mouse(false)
	await on(0.6)
	g.you.position = MID


func _ready() -> void:
	Howto.told = true
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	Settings.speed = 0
	G.path = "user://adrift.json"
	G.wipe()
	G.looks = Maker.usual()
	G.called = "Robin"
	G.step_id = "needle"
	G.day = 9
	G.hour = 9.0
	G.save()
	g.towns = {}
	g.begin(true)
	for i in 60: await get_tree().process_frame
	while g.busy > 0: await get_tree().process_frame
	await fresh()

	stick(Vector2(0, 0.9))
	check(await on(2.0) > 1.0, "you walk when the stick's pushed")
	stick(Vector2.ZERO)
	check(await on(2.0) < 0.05, "and stops when it's let go")

	stick(Vector2(0.02, 0.36))
	check(await on(11.0) < 0.05, "a stick that leans doesn't walk you")
	stick(Vector2(0, 0.95))
	check(await on(2.0) > 1.0, "and it's listened to again when it's really pushed")
	stick(Vector2(0.02, 0.36))
	await on(10.0)
	key(KEY_D, true)
	check(await on(2.0) > 1.0, "the keys still work while it leans")
	await fresh()

	stick(Vector2(0, 1.0))
	await on(7.0)
	key(KEY_D, true)
	await on(1.0)
	key(KEY_D, false)
	check(await on(1.5) < 0.05, "you go over to the keys, and the stick's forgotten")
	await fresh()

	stick(Vector2(0, 1.0), 1)
	await on(1.0)
	Input.joy_connection_changed.emit(1, false)
	get_tree().paused = false
	while g.ui.over.get_child_count() > 0: await _shut()
	check(await on(1.5) < 0.05, "the controller comes out with the stick over")
	await fresh()

	key(KEY_S, true)
	await on(1.0)
	g.pause()
	get_tree().paused = false
	await _shut()
	check(await on(1.5) < 0.05, "stopping for a breather lets go of everything")
	await fresh()

	mouse(true)
	check(await on(2.0) > 0.5, "you follow the mouse")
	stick(Vector2(0, 0.9))
	await on(0.5)
	stick(Vector2.ZERO)
	check(await on(3.0) < 0.05, "but not once you've been walked with the stick, with the button still down")
	await fresh()
	mouse(true)
	await on(0.5)
	g.busy += 1
	await on(0.5)
	g.busy -= 1
	check(await on(3.0) < 0.05, "nor after somebody's talked to you")
	await fresh()
	# up against something, with nobody there
	g.put_you(ROOM)
	stick(Vector2(0, 1.0))
	check(await corner() < 0.05, "a controller that's died with the stick over: you stop at the first wall you can't get past")
	stick(Vector2.ZERO)
	await on(0.2, Callable(), false)
	stick(Vector2(0, 1.0))
	check(await on(1.0, Callable(), false) > 0.5, "and off you go when it's pushed again")
	await fresh()
	key(KEY_S, true)
	check(await corner() < 0.05, "and so for a key nobody heard let go")
	await fresh()

	# and nobody who's really pushing gets stopped, though there may not be a word from what they're pushing
	const TOWN := 20.0 # longer than anything that stops you
	stick(Vector2(0, 1.0))
	check(await on(TOWN) > 1.0, "you can hold the stick right over, all across town")
	await fresh()
	stick(Vector2(0.4, 0.3))
	check(await on(TOWN) > 0.2, "or half way")
	await fresh()
	check(await on(TOWN, func(i: int) -> void: if i % 3 == 0: stick(Vector2(sin(i * 2.1) * 0.02, 0.4 + sin(i * 0.9) * 0.02))) > 0.1, "or hardly at all")
	await fresh()
	arrow(JOY_BUTTON_DPAD_DOWN, true)
	check(await on(TOWN) > 1.0, "or the arrows on a controller")
	await fresh()
	key(KEY_S, true)
	check(await on(TOWN) > 1.0, "or a key, that doesn't say it over and over")
	await fresh()
	mouse(true)
	await on(TOWN)
	check(g._led, "or the mouse")
	await fresh()
	print("ADRIFT PASSED" if bad == 0 else "ADRIFT FAILED: %d" % bad)
	get_tree().quit(mini(bad, 1))



func _shut() -> void:
	g.close_top()
	await get_tree().process_frame
