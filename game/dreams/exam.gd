class_name Exam
extends Dream
## Room 4. Dr. Lindqvist's sitting an exam in what she knows about sleep. It's in a field. She's got no shoes on.

var _t := 0.0
var _look := 0.0 # where the Proctor's got to, in going to and fro
var _saw := 0.0
var _line := 0.0 # how far the pencil's got
var _dots := 0
var _arm: Node3D
var _spot: Node3D
var _was := Vector3.ZERO
const DESK := Vector3(70, 0, 48)
const FRONT := Vector3(24, 0, 30)
const ASIDE := Vector3(62, 0.1, 47) # where the pencil stands when it's done: it's twenty yards tall, and it mustn't be in front of anybody
## What the pencil's writing: one very large question mark.
const MARK := [Vector2(34, 26), Vector2(36, 19), Vector2(43, 14), Vector2(52, 14), Vector2(59, 19), Vector2(60, 27), Vector2(55, 33), Vector2(49, 37), Vector2(47, 44), Vector2(47, 49)]
const ASK := [["Question one. How much does a yawn weigh?", ["Eleven", "It depends who's carrying it", "I had it a minute ago"], ["\"Eleven what?\" It writes that down. It gives you a check mark for having a number in it.", "It nods. It writes, \"Shows feeling.\"", "It looks under its own desk, in case."]],
	["Question two. Where do people go when they're asleep?", ["Out", "In", "Room 11"], ["\"Did they take a coat?\" You get a check mark, for the coat.", "\"IN,\" it says. \"Hm. I hadn't thought of in.\"", "It stops ticking for a whole second. \"...Next question,\" it says."]],
	["Question three. If a dream leaves Yawning Gap at eleven, traveling west, what is it wearing?", ["Slippers", "Somebody else's hat", "It isn't traveling, it's stopped for a look"], ["Correct. Obviously.", "Correct. It wants the hat back.", "It takes off its glasses, and wipes them. It says that's the best answer it's had since the war. It doesn't say which."]]]


func _init() -> void:
	key = "exam"
	room = 4
	guest = "Dr. Lindqvist"
	called = "The Field Exam"


func steps() -> Array:
	return [
		{"id": "linda", "goal": "Find Dr. Lindqvist", "sub": "There are eighty desks. She's under one.", "at": "@Dr. Lindqvist", "do": _linda},
		{"id": "sit", "goal": "Sit at your desk", "sub": "There's one with your name on it. There always is.", "at": "desk", "verb": "Sit down", "do": _sit},
		{"id": "creep", "goal": "Creep up to the front", "sub": "She needs the paper off its desk. When it looks your way, don't move.", "live": _creep, "bot": _creep_bot, "arrow": func() -> Vector3: return FRONT + Vector3(0, 2.4, 0), "do": _crept},
		{"id": "read", "goal": "Show Dr. Lindqvist", "sub": "She's followed you. So has her desk.", "at": "@Dr. Lindqvist", "do": _read},
		{"id": "pencil", "goal": "Keep up with the pencil", "sub": "It's writing something. Stay in the light, by its point.", "live": _write, "bot": func() -> Vector3: return _tip(), "arrow": func() -> Vector3: return _tip() + Vector3(0, 2.0, 0), "do": _written},
		{"id": "hand", "goal": "Hand it in", "sub": "You know the answer. So does she.", "at": "@The Proctor", "verb": "Hand it in", "do": _hand},
		{"id": "bed", "goal": "Make the bed", "sub": "Row C, seat eleven. It's got a lid.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 68, "6a7a48", 6, "7a80b0", 0.42, {"bg": Color("10284a"), "sun": Color("ffa050"), "se": 1.1, "rot": Vector3(-20, 66, 0), "sat": 1.12}, "exam", 17.0)
	p.trees = [["tree", {"n": 0}], ["pine", {"n": 1}], ["pine", {"n": 2}]]
	p.spots = {"in": Vector3(84, 0, 58)}
	add("d_pencil", 34.0, 26.0, 0, {}, {"id": "pencil", "name": "The pencil", "free": true}); node("pencil").position.y = 0.1; node("pencil").set_meta("always", true); p.things["pencil"].use = false
	node("pencil").rotation = Vector3(-0.12, 0.6, -0.2)
	_spot = add("d_spot0", 47, 30, 0); _spot.visible = false; _spot.set_meta("always", true)
	being("The Proctor", FRONT.x - 3.0, FRONT.z - 3.0, 45, 1.5); p.things["@The Proctor"].reach = 4.0; p.block(FRONT + Vector3(-3, 0, -3), Vector3(3, 4, 3))
	_arm = add("d_tick", FRONT.x - 2.0, FRONT.z - 2.0, 45, {}); _arm.position.y = 1.6
	add("desk", FRONT.x + 1.6, FRONT.z - 1.0, 45, {}, {"id": "top", "name": "The top desk", "solid": true, "look": "A bell. A jug of water. A sign that says NO SMILING, and it's drawn a small smile on it, in pencil, and rubbed it out."})
	var k := 0
	for z in range(12, 64, 6): # rows and rows and rows
		for x in range(34, 90, 7):
			k += 1
			var q := Vector3(x + (z / 6 % 2) * 2.0, 0, z)
			if q.distance_to(DESK) < 4.5 or q.distance_to(Vector3(84, 0, 58)) < 5.0 or q.distance_to(Vector3(78, 0, 36)) < 4.0: continue
			var on_line := false
			for i in MARK.size() - 1:
				if Geometry2D.get_closest_point_to_segment(Vector2(q.x, q.z), MARK[i], MARK[i + 1]).distance_to(Vector2(q.x, q.z)) < 3.4: on_line = true
			if on_line or q.distance_to(Vector3(47, 0, 55)) < 4.0: continue
			add("d_desk", q.x, q.z, 270 + (k * 7) % 9, {}, {"solid": true})
	add("d_desk", DESK.x, DESK.z, 270, {}, {"id": "desk", "name": "Your desk", "solid": true}); p.things["desk"].reach = 2.2
	who("Dr. Lindqvist", 78.0, 38.0, 60, "ground")
	add("d_desk", 77.95, 37.95, 315, {}, {"id": "hide", "name": "A desk", "free": true, "s": 1.25, "look": "It's a perfectly ordinary desk. It's breathing."})
	add("d_rubber", 58.0, 8.6, 20, {}, {"id": "rubber", "name": "The eraser", "s": 1.6, "solid": true, "look": "It says OOPS. It's been worn right down on one side."})
	for i in 5: add("d_paperstack", [28, 14, 88, 12, 66][i], [22, 40, 24, 58, 62][i], i * 40, {}, {"solid": true, "s": 1.3})
	for i in 5: add("d_qmark", [10, 91, 14, 30, 6][i], [16, 49.6, 64, 62, 40][i], 0, {}, {"solid": true, "s": 1.2})
	for i in 7: add("lamppost", [90, 74, 64, 30, 18, 36, 8][i], [55, 56, 4, 40, 50, 6, 28][i], 0, {}, {"solid": true})
	bed(16.0, 42.0, 0, "e0a030", true)
	soap("soap_mint", 90.4, 9.0)
	sock(66.4, 6.0)
	_line = 0.0
	_dots = 0
	lines = {"@Dr. Lindqvist": [[["Dr. Lindqvist", "Shh. I am a chair."]]], "@The Proctor": [[["The Proctor", "Tk. Eyes. Tk. On. Tk. Your own. Tk. Paper."]]], "desk": ["Somebody's carved a heart in the lid. \"SLEEP + ME\". And under it, \"STILL WAITING\"."]}
	fixes = {"@The Proctor": {"duster": [["The Proctor", "Tk. Tk-tk. Tktktktktk. Stop that."]], "vacuum": [["The Proctor", "Is that. Tk. A calculator?"]]}, "@Dr. Lindqvist": {"spray": [["Dr. Lindqvist", "Thank you. I was too warm. I am still going to fail."]]}}


func nooks() -> Array: return [[72, 52, 8], [80, 42, 6], [30, 46, 6]]


func after(id: String) -> void:
	match id:
		"exam_creep": _desk_to(Vector3(29.6, 0, 34.4), -0.55) # and she's come out from under it
		"exam_pencil":
			while _dots < 80: _ink(_dots / 80.0)
			if _dots < 81: _ink(1.2)
			_spot.visible = false
			node("pencil").position = ASIDE
			node("pencil").rotation = Vector3(0, 0.6, 0)
		"exam_hand":
			node("bed").visible = true
			_come_out()


## Out from under it, and on her feet.
func _come_out() -> void:
	var f: Person = p.folk["Dr. Lindqvist"]
	f.pose = "stand"
	node("hide").position = f.position + Vector3(1.9, 0, -1.5)
	p.things["hide"].at = node("hide").position


## She doesn't come out. She brings it with her.
func _desk_to(to: Vector3, out := -0.05) -> void:
	var f: Person = p.folk["Dr. Lindqvist"]
	f.position = to
	p.things["@Dr. Lindqvist"].at = to
	node("hide").position = to + Vector3(out, 0, out)
	p.things["hide"].at = node("hide").position


func tick(dt: float) -> void:
	_t += dt
	if s.past("exam_hand"): _arm.rotation.z = sin(_t * 1.2) * 0.5
	elif G.step_id != "exam_creep": _arm.rotation.z = sin(_t * 2.8) * 0.5
	if G.step_id != "exam_pencil" and node("pencil"): node("pencil").rotation.x = -0.12 + sin(_t * 0.7) * 0.02


func _linda(_id: String) -> void:
	g.cam(Vector3(47, 5, 30), 52.0)
	await g.talk(["There's a sign on Room 4. It says SILENCE, and under that, YOU MAY TURN OVER YOUR PILLOWS NOW.", "It's a field. There's a desk in it. There's another desk. There's a pencil. There's a small cloud, about halfway up it."])
	g.cam_back()
	await g.talk([["Dr. Lindqvist", "(whispering) You are standing. In an exam."], ["You", "What is this?"], ["Dr. Lindqvist", "It is the exam. In sleep. It is three hours, and it is worth all of the marks there are, and I have not studied."], ["You", "You've been doing it for thirty years."], ["Dr. Lindqvist", "I have been doing needles for thirty years! It will ask me why!"],
		["Dr. Lindqvist", "Also I am not wearing any shoes."], "She isn't. She's got nice feet. They look worried.", ["You", "I'll sit it with you."], ["Dr. Lindqvist", "...You would do that? You have not even got a pen."]])


func _sit(_id: String) -> void:
	sit_on("desk", 0.95, PI)
	g.cam(node("@The Proctor"), 26.0)
	await g.talk([["The Proctor", "Tk. You are. Tk. Late."], ["The Proctor", "Tk. You may. Tk. Begin."]])
	for q: Array in ASK:
		var i := await g.ask("The Proctor", q[0], q[1])
		Sound.play("pick", -8.0)
		await g.talk([q[2][i]])
	g.cam_back()
	stand_up()
	await g.talk([["Dr. Lindqvist", "(from under a desk) What did you put?"], ["You", "Slippers, mostly."], ["Dr. Lindqvist", "(from under a desk) There is a fourth question. Nobody has seen it. It is on the front desk, face down. If I could only read it, I could prepare. For perhaps another thirty years."], ["Dr. Lindqvist", "(from under a desk) It goes to and fro. When it is looking to, you are fro."]])


## Its eyes go across the field and back. This is whether they're on you.
func _watching() -> bool: return sin(_look) > 0.25


func _creep(dt: float) -> bool:
	var was := _watching()
	_look += dt * 1.25 * Settings.by(0.8, 1.0)
	_arm.rotation.z = -sin(_look) * 0.6
	node("@The Proctor").rotation.y = deg_to_rad(45.0 + (sin(_look) - 1.0) * 70.0)
	if _watching() and not was:
		Sound.play("tick", 0.0, 0.6)
		_saw = 0.0
	elif was and not _watching(): Sound.play("tick", -6.0, 1.3)
	var me := you() * Vector3(1, 0, 1)
	var moved := me.distance_to(_was) / maxf(dt, 0.001)
	_was = me
	if _watching() and moved > 0.4:
		_saw += dt
		if _saw > 0.3 and me.distance_to(DESK) > 6.0 and g.robot == null:
			_saw = 0.0
			Sound.play("buzzer", -8.0)
			g.bark(Fresh.of(["\"Tk. Sit. Down.\"", "\"Tk. I can see you.\"", "\"Tk. That is. Not. Your desk.\"", "\"Tk. A chair. Tk. Does not. Run.\""]), node("@The Proctor"), 5.0)
			_back()
	return me.distance_to(FRONT + Vector3(2.4, 0, 0.6)) < 2.2


func _back() -> void: # a couple of rows, not all of them
	g.busy += 1
	await g.ui.fade(1.0, 0.25)
	var me := you()
	g.put_you(p.nearest_free(Vector3(minf(me.x + 14.0, DESK.x), 0, lerpf(me.z, DESK.z, 0.4))), 270)
	await g.ui.fade(0.0, 0.25)
	g.busy -= 1


func _creep_bot() -> Vector3: return FRONT + Vector3(2.6, 0, 0.8)


func _crept(_id: String) -> void:
	node("@The Proctor").rotation.y = deg_to_rad(45)
	Sound.play("paper")
	await g.talk(["You've got it. It's one sheet, folded over. You don't look.", "You look."])
	await g.talk(["\"QUESTION FOUR,\" it says. \"WHY DO WE SLEEP?\"", "Under that, somebody's erased the answer so many times that you can see through the paper."])
	if g.robot == null:
		g.cam(Vector3(33, 0, 37.5), 10.0)
		var t := g.create_tween()
		t.tween_method(func(k: float) -> void:
			_desk_to(Vector3(43.0, 0, 41.0).lerp(Vector3(29.6, 0, 34.4), k))
			node("hide").position.y = absf(sin(k * 25.0)) * 0.22, 0.0, 1.0, 2.6)
		for i in 8: g.create_tween().tween_callback(Sound.play.bind("tick", -8.0, 0.8 + (i % 2) * 0.2)).set_delay(i * 0.32)
		await t.finished
	after("exam_creep")
	await g.talk(["A desk has crept up behind you. It's done it very well. It's got bare feet."])
	g.cam_back()


func _read(_id: String) -> void:
	await g.talk([["Dr. Lindqvist", "I could not wait. I have crept. It is only shuffling, with fear. Read it to me. No. Do not read it to me. Read it to me."], ["You", "\"Why do we sleep?\""], ["Dr. Lindqvist", "..."], ["Dr. Lindqvist", "That is the only question I ever had."], ["Dr. Lindqvist", "I was six. I asked my teacher. She said, \"Ask me tomorrow.\" And she yawned. And then the whole class yawned. I went home, and I got a needle."],
		["Dr. Lindqvist", "I have eleven thousand nights on paper. I have forty pages of whether it is in color. And every person I have ever met, I have asked them, \"And how did you sleep?\" And I have written down the number."], "Behind you, something creaks. It's the pencil. It's picked itself up.",
		["Dr. Lindqvist", "Oh no. It is starting without us."]])
	Sound.play("creak", 0.0, 0.5)


func _along(k: float) -> Vector3:
	var all := 0.0
	for i in MARK.size() - 1: all += MARK[i].distance_to(MARK[i + 1])
	var left := clampf(k, 0, 1) * all
	for i in MARK.size() - 1:
		var d: float = MARK[i].distance_to(MARK[i + 1])
		if left <= d or i == MARK.size() - 2:
			var q: Vector2 = MARK[i].lerp(MARK[i + 1], clampf(left / d, 0, 1))
			return Vector3(q.x, 0, q.y)
		left -= d
	return Vector3.ZERO


func _tip() -> Vector3: return _along(_line)


func _ink(k: float) -> void:
	var q := _along(k) if k <= 1.0 else Vector3(47, 0, 56)
	add("d_inkdot", q.x, q.z, 0, {}, {"s": 1.0 if k <= 1.0 else 2.0})
	_dots += 1


func _write(dt: float) -> bool:
	var q := _tip()
	_spot.visible = true
	_spot.position = q
	var n := node("pencil")
	n.position = Vector3(q.x, 0.1 + absf(sin(_t * 6.0)) * 0.12, q.z)
	n.rotation = Vector3(-0.2 + sin(_t * 5.0) * 0.04, 0.6, -0.3)
	var near_ := you().distance_to(q) < 3.6
	if near_:
		_line += dt * 0.036 * Settings.by(0.8, 1.0) * (1.0 if g.robot == null else 2.5)
		while _dots < int(_line * 80.0): _ink(_dots / 80.0)
		if randf() < dt * 3.0: Sound.play("pick", -16.0, randf_range(0.6, 0.8))
	elif randf() < dt * 0.3: g.bark(pick("wait", ["It's stopped. It's waiting for you. It's tapping.", "It draws a small clock in the margin, and looks at you.", "It's got its hand up. It's a pencil. It's all hand.", "It writes \"HELLO?\", and rubs it out.", "It's balancing on its point. It's showing off till you get back."]))
	return _line >= 1.0


## The last of it: up, along a bit, a good look, and down once.
func _dot() -> void:
	if g.robot: return
	var n := node("pencil")
	var to := Vector3(47, 0.1, 56)
	g.busy += 1
	_spot.visible = false
	g.cam(Vector3(47, 3.0, 54), 30.0)
	await g.wait(0.6)
	Sound.play("whoosh", -8.0, 0.6)
	var t := n.create_tween()
	t.tween_property(n, "position", Vector3(47, 6.0, 51), 0.9).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(n, "rotation", Vector3(0, 0.6, 0), 0.9)
	t.tween_property(n, "position", to + Vector3(0, 6.0, 0), 0.8).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.7)
	t.tween_property(n, "position", to, 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_callback(func() -> void: g.cam(to, 14.0))
	await t.finished
	_ink(1.2)
	Sound.play("thud", 0.0, 0.6)
	g.stage.shake = 0.5
	await g.wait(0.5)
	t = n.create_tween()
	t.tween_property(n, "position", to + Vector3(0.9, 2.2, -0.9), 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position", ASIDE, 0.9).set_trans(Tween.TRANS_SINE)
	await t.finished
	await g.wait(0.7)
	g.busy -= 1


func _written(_id: String) -> void:
	await _dot()
	after("exam_pencil")
	g.cam(Vector3(48, 0, 34), 58.0)
	await g.wait(2.2)
	await g.talk(["It put that down very carefully, like somebody putting down a cup.", ["Dr. Lindqvist", "What does it say? I am too close to it. What does it say?"], "You can see it from up here. It goes right across the field.", ["Dr. Lindqvist", "...It does not know either."]])
	g.cam_back()


func _hand(_id: String) -> void:
	await g.talk([["The Proctor", "Tk. Name."], ["You", "Housekeeping. And Dr. Lindqvist. She's behind me. She's got no shoes on."], ["The Proctor", "Tk. Question four."], func() -> void:
		_come_out()
		g.cam(Vector3(29.4, 1.0, 34.6), 15.0), "She comes out. She stands up straight. She's got grass on her knees.", ["Dr. Lindqvist", "I do not know."]])
	Sound.music("")
	await g.talk(["The metronome stops.", ["The Proctor", "...Say that again?"], ["Dr. Lindqvist", "Why do we sleep. I do not know. I have studied it for all of my life, and it is the most beautiful thing, and I have no idea. I do not know. I do not know!"],
		"She says it louder each time. She looks better every time she says it.", ["The Proctor", "A hundred and eleven years I've been giving this exam. They write me pages."], ["The Proctor", "I only ever wanted to know if anybody else was wondering."]])
	Sound.music("exam")
	Sound.play("cheer", -4.0)
	await _check()
	await g.talk(["It gives her a check mark. It isn't on the paper. It's in the air, and it's the size of a tree.", ["The Proctor", "Full credit. Class dismissed. I'm going to go and take a nap, and see if I can find out."], ["Dr. Lindqvist", "May I come and watch? ...No. No needles. I should only like to see if you smile."]])
	after("exam_hand")


## A short stroke down, and a long one up, facing whoever got it right.
func _check() -> void:
	if g.robot: return
	g.cam(Vector3(48, 7, 34), 34.0)
	await g.wait(0.6)
	for i in 26:
		var q := Vector2(-4.0, 9.0).lerp(Vector2(-1.4, 5.0), i / 8.0) if i < 8 else Vector2(-1.4, 5.0).lerp(Vector2(6.0, 15.0), (i - 8) / 17.0)
		var n := add("d_star", 46.0 + q.x * 0.707, 32.0 - q.x * 0.707, 45, {"c": "8af0a0"}, {"s": 1.1, "y": q.y})
		n.scale = Vector3.ONE * 0.01
		grow(n, 1.5, 0.3)
		if i % 3 == 0: Sound.play("chime", -12.0, 0.8 + i * 0.03)
		await g.wait(0.035)
	await g.wait(0.7)
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
