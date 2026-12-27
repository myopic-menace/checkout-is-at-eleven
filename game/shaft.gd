class_name Shaft
extends Mini
## Room 3's elevator, with you at the handle. Up and down, and let go in time to stop level with the floor.
## It's stood out in the dream itself, a floor on top of a floor, and this only draws the dial and the notes in front of it.
## `fares` is who's in it: {"name", "says", "to" (a floor), "wrong" (what they say of each other floor), "yes" (lines), "pic" (what they look like)}.

const GAP := 8.0
const FOOT := Vector3(50, 44, 45)
const FAST := 9.5
const FLOORS := [["The lobby", "8a3a40", 4], ["The seaside", "e8cc90", 12], ["The desert", "d08050", 12], ["The snow", "e8f0fa", 11], ["The woods", "3e6a3c", 6], ["The top", "f0e4c8", 14]]
const ON_IT := [ # what's stood about on each: [what, across, back, turned, how big, anything else]
	[["couch", -6.6, -6.0, 45, 1.0, {}], ["plant", -7.6, -2.8, 0, 1.0, {}], ["d_operator", -2.6, -7.2, 30, 1.0, {}]],
	[["d_umbrella", -6.0, -4.6, 0, 1.2, {"c": "e84a5a"}], ["lawnchair", -4.4, -6.6, 40, 1.0, {}], ["rowboat", -8.0, -6.4, 20, 0.9, {}]],
	[["d_cactus", -8.4, -4.6, 0, 0.9, {}], ["d_cactus", -5.4, -9.0, 60, 0.7, {}], ["rock", -6.4, -7.0, 0, 1.4, {}]],
	[["d_snowman", -6.6, -4.2, 45, 1.0, {}], ["pine", -5.8, -8.8, 0, 0.9, {}], ["pine", -8.4, -6.2, 0, 0.8, {"n": 1}]],
	[["tree", -7.8, -5.0, 0, 0.9, {}], ["pine", -5.8, -9.0, 0, 1.0, {}], ["mushroom", -5.4, -4.0, 0, 1.0, {}], ["bush", -6.4, -7.4, 0, 1.0, {}]],
	[["d_tallphone", -5.6, -6.6, 30, 1.0, {}], ["bench", -7.6, -4.0, 60, 1.0, {}]]]
const SPOTS := [Vector3(-0.95, 0, 0.35), Vector3(0.2, 0, -1.05), Vector3(-0.75, 0, -0.75), Vector3(0.95, 0, -0.45)]
const BETWEEN := ["That's between floors. Somebody's looking at your knees.", "There's nothing here but a spider. She'd like you to shut the gate.", "Between floors. It's quiet. There's a very old sandwich."]

var g: Game
var floors := 5
var fares: Array = []
var waiting: Array = [] # not got in yet
var car: Node3D
var tower: Node3D
var me: Person
var y := 0.0
var speed := 0.0
var still := 0.0
var landed := -1 # the floor it's stood at, with its gate open
var last := 0
var level_ := 0 # how many times it's stopped dead right
var lands := 0
var said: Array = [] # what's still to be said: [who, what]
var shown := 0.0
var _told := {}
var _sway := 0.0
var _heat := 0.0
var _off := 0.0
var _auto := 0.0
var _between := 0
var _tick := 0


func teach() -> Array: return ["You're driving the elevator. Everybody who gets in says which floor they want.", "Up and down with {move}. It keeps going for a bit after you let go.", "So let go early, and stop level with the floor."]


func begin() -> void:
	g = o.g
	floors = o.get("floors", 5)
	last = o.get("from", 0)
	y = last * GAP
	landed = last
	waiting = o.fares.duplicate()
	tower = Node3D.new()
	tower.position = FOOT
	g.place.add_child(tower)
	for i in floors:
		var f := Kit.prop("d_landing", {"c": FLOORS[i][1], "pat": FLOORS[i][2]})
		tower.add_child(f)
		f.position = Vector3(0, i * GAP, 0)
		for q: Array in ON_IT[i]:
			var n := Kit.prop(q[0], q[5])
			f.add_child(n)
			n.position = Vector3(q[1], 0, q[2])
			n.rotation.y = deg_to_rad(q[3])
			n.scale = Vector3.ONE * float(q[4])
	var rail := Kit.prop("d_shaftrail", {"h": floors * GAP})
	tower.add_child(rail)
	for i in floors * 3: # something to go past
		var c := Kit.prop("d_cloudbank", {})
		tower.add_child(c)
		var side := -1.0 if i % 2 else 1.0
		c.position = Vector3(side * (9.0 + fmod(i * 5.3, 6.0)), i * GAP / 3.0 - 6.0, -side * (9.0 + fmod(i * 5.3, 6.0))) - Vector3(1, 0, 1) * fmod(i * 7.7, 12.0)
		c.scale = Vector3.ONE * (0.28 + fmod(i * 0.13, 0.3))
		c.rotation.y = i * 1.3
	for q: Array in o.get("about", []): _stand(Kit.prop(q[0], q[1]), q[2], q[3])
	if o.get("nell", false):
		var nell := Person.make("Nell", Cast.look("Nell"))
		_stand(nell, 0, 1)
	car = Node3D.new()
	tower.add_child(car)
	car.add_child(Kit.prop("d_liftcage", {}))
	me = Person.make("You", Cast.look("You"))
	car.add_child(me)
	me.position = Vector3(0.25, 0, 1.05)
	me.turn(deg_to_rad(20), true)
	car.position.y = y
	if o.has("with"):
		var w := Person.make(o.with, Cast.look(o.with))
		car.add_child(w)
		w.position = Vector3(-0.7, 0, 0.3)
		w.turn(deg_to_rad(60), true)
	_board()
	g.cam(car, 17.0)
	g.stage.zoom = 26.0


func _exit_tree() -> void:
	if is_instance_valid(tower): tower.queue_free()


## Somebody, or something, a floor's got stood on it.
func _stand(n: Node3D, floor_: int, k: int) -> void:
	tower.add_child(n)
	n.position = Vector3([-2.8, -5.6, -7.6, -4.2][k % 4], floor_ * GAP, [-6.8, -1.9, -2.4, -4.0][k % 4])
	n.rotation.y = 0.8


## Whoever's next gets in. There's only room for so many.
func _board() -> void:
	while fares.size() < int(o.get("room", 4)) and not waiting.is_empty():
		var f: Dictionary = waiting.pop_front()
		fares.append(f)
		if f.has("pic"):
			f.node = Kit.prop(f.pic[0], f.pic[1])
			car.add_child(f.node)
			f.spot = SPOTS[(o.fares.find(f)) % 4]
			f.node.position = f.spot
			f.node.rotation.y = 0.8
		if o.get("calls", false):
			Sound.play("ring", -12.0, 1.0 + fares.size() * 0.12)


func auto() -> void:
	_auto += 1
	if _auto > 6 and fares.is_empty() and waiting.is_empty(): _finish()
	elif int(_auto) % 4 == 0 and not fares.is_empty():
		y = fares[0].to * GAP
		speed = 0.0
		landed = -1
		_land()
	elif fares.is_empty() and o.fares.is_empty():
		y = (floors - 1) * GAP
		_finish()


## Which way it's being asked to go.
func want() -> float:
	if robot: return 0.0
	var v := -Controls.stick().y
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and v == 0.0:
		var d := size.y * 0.5 - get_local_mouse_position().y
		v = clampf(d / 160.0, -1.0, 1.0) if absf(d) > 24.0 else 0.0
	return v if absf(v) > 0.15 else 0.0


func step(dt: float) -> void:
	if car == null: return
	var w := want() if not ended else 0.0
	var was := speed
	if w != 0.0 and not ended:
		if landed >= 0:
			landed = -1
			Sound.play("creak", -14.0, 1.2)
		speed = move_toward(speed, w * FAST, dt * (17.0 if signf(w) != signf(speed) else 10.0))
		still = 0.0
	else:
		var near_ := absf(y - roundf(y / GAP) * GAP)
		speed = move_toward(speed, 0.0, dt * (13.0 if near_ > 0.7 else 13.0 + absf(speed) * Settings.by_more(5.0, 2.0))) # it wants to stop where there's somewhere to
	y += speed * dt
	if y < 0.0 or y > (floors - 1) * GAP:
		if absf(speed) > 3.0:
			g.stage.shake = 0.3
			Sound.play("bonk", -6.0, 0.7)
			_say("", "That's the bottom. It's always been there." if y < 0.0 else "That's as far up as it goes.")
		y = clampf(y, 0.0, (floors - 1) * GAP)
		speed = 0.0
	if landed < 0 and absf(speed) < 0.05 and w == 0.0:
		still += dt
		if still > 0.16: _land()
	if landed >= 0: y = lerpf(y, landed * GAP, 1.0 - exp(-dt * 9.0))
	car.position.y = y
	# everybody feels it
	_sway = lerpf(_sway, (speed - was) / maxf(dt, 0.001) * 0.006, minf(1.0, dt * 8.0))
	_heat = minf(1.0, _heat + dt / 70.0)
	for f: Dictionary in fares:
		if not f.has("node"): continue
		f.node.scale = f.get("size", Vector3.ONE) * Vector3(1.0 + _sway, 1.0 - _sway * 1.6, 1.0 + _sway)
		f.node.rotation.z = sin(t * 1.7 + f.to) * 0.04
		if f.name == "The Penguin": f.node.scale *= Vector3(1.0 + _heat * 0.18, 1.0 - _heat * 0.28, 1.0 + _heat * 0.18) # it's warm in here
	var k := int(y / 1.6)
	if k != _tick:
		_tick = k
		if absf(speed) > 0.5: Sound.play("tick", -20.0, 0.6 + absf(speed) * 0.05)
	if shown > 0.0:
		shown -= dt * (1.0 if not robot else 40.0)
		if shown <= 0.0:
			said.pop_front()
			_next()
	elif fares.is_empty() and waiting.is_empty() and not ended and (not o.fares.is_empty() or landed == floors - 1): _finish()


func _finish() -> void:
	if ended: return
	end(1.0, 0.7 if not robot else 0.0)


## It's stopped. Perhaps it's even stopped somewhere.
func _land() -> void:
	var f := roundi(y / GAP)
	_off = absf(y - f * GAP)
	if _off > Settings.by_more(1.5, 1.0):
		if _between >= 0 and shown <= 0.0:
			_say("", BETWEEN[_between % BETWEEN.size()])
			_between += 1
		still = -4.0
		return
	landed = f
	if f == last and lands > 0: return
	last = f
	lands += 1
	if _off < Settings.by_more(0.4, 0.22):
		level_ += 1
		Sound.play("ding", -4.0, 1.0 + f * 0.09)
	else:
		Sound.play("ding", -8.0, 0.8)
		Sound.play("thump", -8.0)
		g.stage.shake = 0.18
	var off := fares.filter(func(q: Dictionary) -> bool: return q.to == f)
	for q: Dictionary in off:
		fares.erase(q)
		if q.has("node"): _out(q, f)
		for l: Variant in q.yes: _say(l[0] if l is Array else "", l[1] if l is Array else l)
		Sound.play("chime", -6.0, 0.9 + f * 0.06)
	if off.is_empty():
		for q: Dictionary in fares: # one of them's got something to say about it
			if q.wrong.get(f, "") == "" or _told.has(q.name + str(f)): continue
			_told[q.name + str(f)] = true
			_say(q.name if not o.get("calls", false) else "", q.wrong[f])
			break
	elif not waiting.is_empty(): _board()


## Off they get.
func _out(q: Dictionary, f: int) -> void:
	var n: Node3D = q.node
	n.reparent(tower)
	var tw := n.create_tween()
	var to := Vector3(-2.8, f * GAP, -6.8)
	for i in 4:
		var a := n.position.lerp(to, (i + 0.5) / 4.0)
		tw.tween_property(n, "position", Vector3(a.x, f * GAP + 0.45, a.z), 0.13)
		var b := n.position.lerp(to, (i + 1.0) / 4.0)
		tw.tween_property(n, "position", Vector3(b.x, f * GAP, b.z), 0.13)
	tw.parallel().tween_property(n, "scale", Vector3.ONE, 0.2)


func _say(who: String, what: String) -> void:
	if said.size() > 6: return
	said.append([who, what])
	if said.size() == 1: _next()


func _next() -> void:
	shown = 1.3 + said[0][1].length() * 0.042 if not said.is_empty() else 0.0


func _input(e: InputEvent) -> void:
	if ended: return
	if e.is_action_pressed("g_use"):
		get_viewport().set_input_as_handled()
		if shown > 0.0: shown = 0.001


func _draw() -> void:
	fit(Vector2(1140, 700))
	var top := 58.0
	var left := size.x / 2 - minf(size.x / _fits, 1280.0) / 2 + 22.0
	var right := size.x / 2 + minf(size.x / _fits, 1280.0) / 2 - 22.0
	# the dial: every floor there is, and where you are
	var tall := floors * 50.0
	var y0 := size.y / 2 - tall / 2 - 40.0
	var box := Rect2(left, y0 - 14, 196, tall + 28)
	draw_rect(box, Color(0.06, 0.03, 0.09, 0.86))
	draw_rect(box, UI.LINE, false, 2)
	for i in floors:
		var at := Vector2(left + 34, y0 + tall - 25 - i * 50)
		if i < floors - 1: draw_line(at, at - Vector2(0, 50), UI.LINE, 3)
		draw_circle(at, 9, Color("ffe08a") if landed == i else Color("50405c"))
		text(at + Vector2(24, 8), FLOORS[i][0], 22, UI.TEXT if landed == i else UI.TEXT.lerp(UI.DIM, 0.5))
	var here := Vector2(left + 34, y0 + tall - 25 - y / GAP * 50)
	draw_arc(here, 14, 0, TAU, 24, UI.PINK, 4)
	# who's in, and what they've told you
	var all := fares.size()
	if all > 0:
		var w := 312.0
		var h := 46.0
		var tl: Array = []
		for f: Dictionary in fares:
			var hh := Kit.ui.get_multiline_string_size(f.says, HORIZONTAL_ALIGNMENT_LEFT, w - 32, 19).y
			tl.append(hh)
			h += hh + (30.0 if f.name != "" else 12.0)
		var r := Rect2(right - w, top, w, h)
		draw_rect(r, Color(0.06, 0.03, 0.09, 0.86))
		draw_rect(r, UI.LINE, false, 2)
		text(r.position + Vector2(16, 30), "On the line" if o.get("calls", false) else "Going up", 22, UI.PINK, Kit.bold)
		var yy := r.position.y + 56
		for i in all:
			var f: Dictionary = fares[i]
			if f.name != "":
				text(Vector2(r.position.x + 16, yy), Cast.called(f.name), 19, UI.AMBER, Kit.bold)
				yy += 22
			para(Kit.ui, Vector2(r.position.x + 16, yy), f.says, HORIZONTAL_ALIGNMENT_LEFT, w - 32, 19, -1, UI.TEXT)
			yy += tl[i] + (8.0 if f.name != "" else 12.0)
	if not said.is_empty() and shown > 0.0:
		var words: String = said[0][1]
		var ww := 720.0
		var hh := Kit.ui.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, ww - 48, 25).y
		var named: bool = said[0][0] != ""
		var b := Rect2(size.x / 2 - ww / 2, size.y / 2 + minf(size.y / _fits, 800.0) / 2 - 76 - hh - (30 if named else 0), ww, hh + 28 + (30 if named else 0))
		draw_rect(b, Color(0.06, 0.03, 0.09, 0.92))
		draw_rect(b, UI.LINE, false, 2)
		if named: text(b.position + Vector2(24, 34), Cast.called(said[0][0]), 23, UI.AMBER, Kit.bold)
		para(Kit.ui, b.position + Vector2(24, 36 + (30 if named else 0)), words, HORIZONTAL_ALIGNMENT_LEFT, ww - 48, 25, -1, UI.TEXT)
	draw_rect(Rect2(size.x / 2 - 260, size.y / 2 + minf(size.y / _fits, 800.0) / 2 - 48, 520, 36), Color(0.06, 0.03, 0.09, 0.8))
	middle(Vector2(size.x / 2, size.y / 2 + minf(size.y / _fits, 800.0) / 2 - 24), "%s. Let go in time to stop level." % Controls.key("move"), 21, UI.TEXT)
