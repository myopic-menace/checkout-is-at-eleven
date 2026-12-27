class_name Quarry
extends Dream
## Room 3 again. Sol's found where pillows come from.

var _t := 0.0
var _swing := 0.0
var _her: Node3D
const CRANE := Vector3(40, 0, 17)


func _init() -> void:
	key = "quarry"
	room = 3
	guest = "Sol"
	called = "The Quiet Quarry"


func steps() -> Array:
	return [
		{"id": "sol", "goal": "Find Sol", "sub": "He's dressed as a bush. He's the one with boots on.", "at": "@Sol", "do": _sol},
		{"id": "oil", "goal": "See to the squeaks", "sub": "It's a quiet quarry. It's meant to be. Try the spray.", "at": ["wheel0", "wheel1", "wheel2"], "tool": "spray", "do": _oil, "no": {"vacuum": "Now there's a squeak, and a vacuum. The whole quarry says \"shh\".", "duster": "It's a very clean squeak.", "iron": "It's flat. It's still a squeak. It's B flat."}},
		{"id": "boss", "goal": "Talk to The Foreman", "sub": "Hard hat. Soft everything else.", "at": "@The Foreman", "do": _boss},
		{"id": "stack", "goal": "Work the crane", "sub": "Seven of the best white pillows. One on top of the other. Quietly.", "at": "levers", "verb": "Take the levers", "do": _stack},
		{"id": "hide", "goal": "Sit in the blind with Sol", "sub": "Don't rustle.", "at": "hide", "verb": "Sit very still", "do": _hide},
		{"id": "bed", "goal": "Make the bed", "sub": "Fresh out of the ground.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 68, "dcd0c4", 15, "9088b0", 0.45, {"bg": Color("142a46"), "sun": Color("ffb888"), "se": 0.9, "rot": Vector3(-28, 62, 0), "sat": 1.08}, "quarry", 17.0)
	p.beyond = false
	p.low = -2.0
	p.cliff = Color("c8bcb4")
	p.cliff_p = 15
	p.spots = {"in": Vector3(84, 0, 60)}
	# cut away in shelves, round the back
	p.raise(0, 0, 94, 8, 8.0, Color("eee4d8"), 15); p.raise(0, 0, 10, 50, 8.0, Color("eee4d8"), 15)
	p.raise(10, 8, 84, 4, 4.0, Color("e6dace"), 15); p.raise(10, 12, 5, 38, 4.0, Color("e6dace"), 15)
	for i in 5: add("d_quarrywall", 20.0 + i * 17.0, 13.0, 0, {"w": 17.0, "h": 5.0, "n": i}, {"solid": true})
	for i in 5: add("d_quarrywall", 9.0 + i * 19.0, 6.6, 0, {"w": 19.0, "h": 11.0, "n": i + 2}, {})
	for q: Array in [[30, 44, 9], [66, 34, 7], [50, 58, 8], [20, 28, 6]]:
		for j in 3: p.mound(q[0], q[1], q[2] - j * 1.6, 0.35 + j * 0.35, Color(["d4c6ba", "e4d8ca", "f2e8dc"][j]), 15)
	p.mound(56, 20, 9.0, -0.3, Color("6aa8c0"), 19)
	add("d_crane", CRANE.x, CRANE.z, 0, {}, {"id": "crane", "name": "The crane", "solid": true})
	add("d_load", CRANE.x + 15.5, CRANE.z, 0, {}, {"id": "load", "name": "The load", "free": true}); node("load").position.y = 8.0
	add("desk", 45.0, 21.6, 0, {}, {"id": "levers", "name": "The levers", "solid": true}); p.things["levers"].reach = 2.4
	_leaves(who("Sol", 78.0, 56.0, 30))
	being("The Foreman", 50.6, 27.4, 40, 1.2)
	for i in 3: add("d_squeak", [70.0, 26.0, 40.0][i], [30.0, 36.0, 52.0][i], [30, 50, 30][i], {}, {"id": "wheel%d" % i, "name": "A squeaky wheel", "fix": true, "solid": true, "look": ["Eek. Eek. Eek. It's not even connected to anything.", "Eek. It's doing it as quietly as it can. That's what's so awful.", "Eek... eek... It's holding the next one in. ...eek."][i]}); p.things["wheel%d" % i].reach = 2.6
	for i in 3: add("d_squeak", [70.0, 26.0, 40.0][i], [30.0, 36.0, 52.0][i], [30, 50, 30][i], {"loud": 0}, {"id": "hushed%d" % i, "name": "A wheel", "free": true, "look": "Nothing. Not a peep. It's glowing with it."}).visible = false
	var lamps := [Vector2(88, 48), Vector2(74, 44), Vector2(62, 48), Vector2(48, 40), Vector2(34, 30), Vector2(20, 46), Vector2(18, 62), Vector2(58, 28), Vector2(88, 22)]
	for q: Vector2 in lamps: add("lamppost", q.x, q.y, 0, {}, {"solid": true})
	for i in 26:
		var x := 17.0 + fmod(i * 23.7, 72.0)
		var z := 20.0 + fmod(i * 13.1, 44.0)
		if lamps.any(func(q: Vector2) -> bool: return q.distance_to(Vector2(x, z)) < 2.6): continue
		if i != 2 and Vector2(x, z).distance_to(Vector2(84, 60)) > 7.0 and Vector2(x, z).distance_to(Vector2(48, 25)) > 9.0 and Vector2(x, z).distance_to(Vector2(64, 58)) > 9.0: add("d_pillowblock", x, z, i * 37, {"n": i, "w": 1.8 + (i % 4) * 0.7}, {"solid": true})
	for i in 3: add("bush", 80.6 + i * 1.6, 53.0 - i * 0.4, i * 90, {}, {"solid": true})
	add("d_bench", 66.6, 57.0, 200, {}, {"id": "hide", "name": "The blind", "solid": true}); p.things["hide"].reach = 2.2
	add("hedge", 66.6, 59.0, 0, {}, {"solid": true}); add("bush", 64.0, 58.4, 0, {}, {"solid": true}); add("bush", 69.2, 58.4, 0, {}, {"solid": true})
	_her = add("d_bolster", -20, 48, 0, {}, {"s": 0.9})
	_her.visible = false
	bed(64.0, 39.0, 0, "8a7048", true)
	sock(18.6, 57.0)
	lines = {"@Sol": [[["Sol", "(whispering) I'm a bush."]]], "@The Foreman": [[["The Foreman", "(whispering) Safety first. Then a nap."]]], "crane": ["It could lift a house. It's never been asked to put one down hard."], "load": ["It'd sleep sixty, if they were friends. It's humming slightly. It might be the rope."]}
	fixes = {"@The Foreman": {"iron": [["The Foreman", "(whispering) Ooh. Left a bit."]], "vacuum": [["The Foreman", "(whispering) Noise! Noise on site!"]]}, "@Sol": {"duster": [["Sol", "(whispering) Not now. I'm foliage."]]}}


func after(id: String) -> void:
	match id:
		"quarry_boss": _sol_to(68.0, 55.4)
		"quarry_stack": _pile()
		"quarry_hide":
			node("bed").visible = true
			if _pillows.is_empty(): _pile()
	if id.begins_with("quarry_oil:"):
		var i := id.get_slice("wheel", 1)
		gone("wheel" + i)
		node("hushed" + i).visible = true


## He's dressed as a bush. You can still see his boots.
func _leaves(f: Person) -> void:
	for q: Array in [[Vector3(0, 0.32, 0), 1.05], [Vector3(0.04, 0.72, -0.03), 0.95], [Vector3(0, 1.62, -0.06), 0.55]]:
		var b := Kit.prop("bush", {})
		b.position = q[0]
		b.scale = Vector3.ONE * q[1]
		f.add_child(b)


func _sol_to(x: float, z: float) -> void:
	var f: Person = p.folk["Sol"]
	f.position = Vector3(x, 0, z)
	p.things["@Sol"].at = f.position


var _eek := 0.0
var _turn := 0


func tick(dt: float) -> void:
	_t += dt
	var a := sin(_t * 0.4) * 0.05
	if node("load"):
		node("load").position = Vector3(CRANE.x + 15.5 + sin(_t * 0.5) * 0.7, 8.0 + sin(_t * 0.3) * 0.4, CRANE.z)
		node("load").rotation.z = a
	_eek -= dt
	if _eek > 0.0 or g.busy > 0: return
	_eek = 0.55
	_turn = (_turn + 1) % 3 # they take it in turns, whichever of them's still at it
	if not p.things.has("wheel%d" % _turn): return
	var far: float = ((node("wheel%d" % _turn).position - g.you.position) * Vector3(1, 0, 1)).length()
	if far < 30.0: Sound.play("squeak", clampf(-9.0 - far * 0.6, -27.0, -9.0), [1.0, 1.25, 0.85][_turn])


func _sol(_id: String) -> void:
	g.cam(Vector3(48, 5, 20), 48.0)
	await g.talk(["Room 3's phone has been taken off the hook, and there's a towel over it.", "Past that there's a quarry, cut in steps, as white as milk. A crane's got something on the hook. It's a pillow. You could park on it."])
	g.cam_back()
	await g.talk([["Sol", "(whispering) Get down. You're wearing shoes."], ["You", "(whispering) What is this place?"], ["Sol", "(whispering) It's where they come from. All of them. Everybody thinks it's geese."], ["Sol", "(whispering) They cut them out of the ground, once a year, when she comes through. The big one. The mother of them. Nobody's ever seen her."],
		["Sol", "(whispering) She only comes if it's quiet. Really quiet. And there's three wheels in there going like a bag of mice."], "Eek, says the quarry. Eek. Eek.", ["Sol", "(whispering) Forty years. And it'll be a wheel."]])


func _oil(id: String) -> void:
	Sound.play("fizz", -8.0)
	g.bark(["Pssst. It stops, in the middle of an \"ee\".", "Lemon-fresh, and silent as a cheese. There's a tag on the axle. \"OILED. C.\" It must have been a while ago.", "That's everything. Listen. No. Listen."][clampi(so_many("quarry_oil"), 0, 2)])
	await g.wait(0.6)


func _boss(_id: String) -> void:
	await g.talk([["The Foreman", "(whispering) That's better. That's much better. I've had a headache since 1911."], ["You", "(whispering) When does she come?"], ["The Foreman", "(whispering) When it's ready. There's got to be a stack put out. Seven, best white, one on another. It's manners."], ["The Foreman", "(whispering) I'd do it, only I haven't been filled since Thursday, and I've gone all..."], "He goes all. He has to be helped up.",
		["The Foreman", "(whispering) You take the levers. If you drop one, don't worry, it's a pillow. If you drop it loudly, worry."]])
	after("quarry_boss")


const PILE := Vector3(64.6, 0, 46.4)
var _pillows: Array = []


## Seven of the best white, one on top of the other, where she'll find them.
func _pile() -> void:
	if not _pillows.is_empty(): return
	for i in 7:
		var n := add("d_pillowblock", PILE.x + sin(i * 2.1) * 0.14, PILE.z + cos(i * 1.7) * 0.14, 8.0 + sin(i * 1.3) * 7.0, {"n": 1, "w": 2.6}, {"solid": i == 0})
		n.scale = Vector3(1.0, 0.42, 1.0)
		n.position.y = i * 0.62
		n.set_meta("always", true)
		_pillows.append(n)
	paths()


## She does it with her nose, and doesn't spill one.
func _cold_side() -> void:
	if g.robot or _pillows.is_empty(): return
	var top: Node3D = _pillows[6]
	g.cam(PILE + Vector3(-3.0, 2.4, 0.6), 15.0)
	var bow := _her.create_tween()
	bow.tween_property(_her, "rotation:z", 0.09, 0.9).set_trans(Tween.TRANS_SINE)
	bow.tween_property(_her, "rotation:z", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
	await g.wait(0.7)
	Sound.play("flutter", -8.0, 0.6)
	var y := top.position.y
	var t := top.create_tween()
	t.tween_method(func(k: float) -> void:
		top.position.y = y + sin(k * PI) * 2.6 + 0.5 * k
		top.rotation.z = k * PI, 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await t.finished
	Sound.play("sleep", -10.0, 1.3)
	await g.wait(0.7)


## All along the quarry.
func _lies_down() -> void:
	if g.robot: return
	g.cam(Vector3(50, 2, 48), 32.0)
	var t := _her.create_tween().set_parallel()
	t.tween_property(_her, "scale:y", _her.scale.y * 0.62, 2.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_her, "scale:z", _her.scale.z * 1.15, 2.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.play("sleep", -2.0, 0.6)
	g.stage.shake = 0.4
	await t.finished


func _stack(_id: String) -> void:
	var k := await g.play(Small.Stack.new({"head": "Seven of the best white", "n": 7}))
	Sound.play("sleep", -6.0)
	await g.talk([["The Foreman", "(whispering) Look at that. Straight as an arrow." if k > 0.7 else "(whispering) It leans. It's got character. She likes character."]])
	after("quarry_stack")
	await g.talk([["The Foreman", "(whispering) Everybody down. Lamps low. Bush: be a bush."]])


func _hide(_id: String) -> void:
	sit_on("hide")
	var along := node("hide").basis.x.normalized() * 0.55
	g.you.position += along
	_sol_to(node("hide").position.x - along.x, node("hide").position.z - along.z)
	p.folk["Sol"].turn(node("hide").rotation.y, true)
	p.folk["Sol"].pose = "sit"
	Sound.music("")
	g.cam(Vector3(68.0, 0, 58.6), 13.0)
	await g.wait(1.2)
	await g.talk(["You sit. You don't rustle.", "It's so quiet you can hear the lamps.", "And your nose starts to itch."])
	var i := await g.ask("You", "Of all the times.", ["(Pinch it.)", "(Think about towels.)", "(Let it out. Very small.)"])
	G.flags["said_quarry"] = i
	if i == 2: Sound.play("pop", -10.0, 1.6)
	await g.talk([["You pinch it shut. It looks around for another way out, and Sol hiccups."], ["You think about towels. One on another on another. It goes off. So, nearly, do you."], ["Pff.", "\"Bless you,\" says the bush. It's reminded that it's a bush."]][i] + [["Sol", "(not even whispering, just the shape of it) There."]])
	g.cam(Vector3(52, 2, 48), 34.0)
	_her.visible = true
	_her.position = Vector3(-16, 0.0, 47)
	slide(_her, Vector3(48, 0.0, 48), 7.0)
	Sound.play("rustle", -4.0, 0.4)
	await g.wait(4.0)
	await g.talk(["She comes over the edge of the quarry like a hill deciding to. She goes on for a long time.", "She's as long as a street. She's got a button, down near the end, and it's been sewn back on by somebody who loved her."])
	await _cold_side()
	await g.talk(["To the cold side.", ["Sol", "..."], ["You", "(whispering) Your camera."], ["Sol", "(whispering) No."], ["Sol", "(whispering) I've had it pointing at things all my life. I've never seen one of them. I've seen photographs of them."]])
	Sound.play("whale", -6.0, 0.7)
	await g.talk(["She looks at the blind. She looks right at the bush."])
	await _lies_down()
	p.folk["Sol"].pose = "stand"
	_sol_to(68.0, 55.4)
	await g.talk(["There's a dip in the middle of her. It's exactly the size of a man.", ["Sol", "(out loud) Oh."], ["Sol", "(out loud) Is that for me?"]])
	Sound.music("quarry")
	g.cam_back()
	stand_up()
	await g.talk([["The Foreman", "(whispering) She does that for one. Every hundred years or so. There was one before you. Big fellow. She was a bit flatter after."], ["You", "Did he say when he'd be done?"], ["The Foreman", "(whispering) He said he'd only need the corner."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
