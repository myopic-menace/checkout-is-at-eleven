class_name Mountain
extends Dream
## Room 7 again. Flo's climbing Bedsheet Mountain. Every time she gets to the top, there's more top.
## It thinks she didn't like it. She never stops to look, so it does her a bit more.

var _t := 0.0
var _cars: Array = []
var _more: Node3D # the bit behind the bit she'd got to
const MORE := 10.0
const FROM := Vector3(74, 10.2, 82)
const TO := Vector3(11, 22.2, 14)
## Each terrace: everything nearer the corner than this, and how high. The way up is at `gate`, on the side that faces us.
const TERRACES := [[64, 3.0, 50.0], [48, 6.0, 14.0], [33, 9.0, 24.0], [20, 12.0, 0.0]]


func _init() -> void:
	key = "mountain"
	room = 7
	guest = "Flo"
	called = "Bedsheet Mountain"


func steps() -> Array:
	return [
		{"id": "flo", "goal": "Find Flo", "sub": "Bottom of the mountain. She's doing her laces.", "at": "@Flo", "do": _flo},
		{"id": "folds", "goal": "Iron a way up", "sub": "It's a very big sheet, and nobody's pressed it.", "at": ["fold0", "fold1", "fold2"], "tool": "iron", "do": _press, "no": {"vacuum": "You've got a corner of a mountain up the hose. Let go. LET GO.", "spray": "Damp. That's half the job. It's the half before ironing.", "duster": "It's a cliff. It's a clean cliff."}},
		{"id": "mitten", "goal": "Ask about the lift", "sub": "The operator's on the third shelf up. They're knitted.", "at": "@The Left Mitten", "do": _mitten},
		{"id": "top", "goal": "Go and stand at the top", "sub": "Flo's got there first. She doesn't look pleased.", "at": "@Flo", "do": _top},
		{"id": "right", "goal": "Find out who's waving", "sub": "Somebody's holding the lift door, by the lodge.", "at": "@The Right Mitten", "do": _right},
		{"id": "sit", "goal": "Get Flo to sit down", "sub": "Whoever's on the bench can hold the door with one foot.", "at": "seat", "verb": "Sit down", "do": _sit},
		{"id": "sled", "goal": "Go down the quick way", "sub": "It's a tea tray. It's been waiting its whole life.", "at": "tray", "verb": "Get on", "do": _sled},
		{"id": "bed", "goal": "Make the bed", "sub": "You've just slid down it.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(88, 92, "d8dcf0", 15, "8088c8", 0.52, {"bg": Color("142a48"), "sun": Color("ffc090"), "se": 0.85, "rot": Vector3(-28, 64, 0), "sat": 1.1}, "mountain", 18.0)
	p.beyond = false
	p.low = -3.0
	p.cliff = Color("c4c4e0")
	p.cliff_p = 15
	p.spots = {"in": Vector3(78, 0, 84)}
	for i in 4:
		var q: Array = TERRACES[i]
		p.raise(0, 0, q[0], q[0] + 4, q[1], Color(["e4e4f4", "ecebf6", "f2f0f8", "f8f6fa"][i]), 15)
	for i in 3: # pleats, to walk up
		var q: Array = TERRACES[i]
		for j in 8: p.raise(int(q[2]), int(q[0]) + 4 + j, 5, 1, q[1] - 0.36 - j * 0.38 + (0.0 if j < 7 else 0.1), Color("ccd0ea"), 15)
		add("d_fold", q[2] + 2.5, q[0] + 6.4, 0, {"w": 5.4}, {"id": "fold%d" % i, "name": "A crease", "fix": true, "solid": true, "look": "It's a crease. You could keep a horse in there. You can't climb it. You could press it."})
		p.things["fold%d" % i].reach = 7.0
	who("Flo", 70.0, 76.0, 45)
	being("The Left Mitten", 22.0, 30.6, 45, 1.5)
	being("The Right Mitten", 18.0, 9.6, 60, 1.5)
	_more = add("d_drape", 9, -2.0, 0, {"w": 17.0, "h": 15.0})
	_more.position.y = -9.0
	# the lift: poles all the way up, and a mitten for every seat
	for i in 5:
		var k := i / 4.0
		var q := FROM.lerp(TO, k)
		add("d_liftpole", q.x + (5.0 if i == 0 else 2.0), q.z, 0, {}, {"solid": i != 4})
	_cars = []
	for i in 9: _cars.append(add("d_mitten", 0, 0, 0, {}, {"s": 2.0}))
	for q: Array in [[2, -1, 16, 17, 0], [15, -1.6, 14, 12, 0], [2, 20, 12, 9, 90], [30, 2, 14, 11, 0], [44, 3, 15, 8, 0], [2, 40, 14, 9, 90], [2, 56, 14, 7, 90], [60, 5, 16, 7, 0]]: add("d_drape", q[0], q[1], q[4], {"w": float(q[2]), "h": float(q[3])}, {})
	add("d_lodge", 12.6, 5.6, 0, {}, {"id": "lodge", "name": "The lodge", "solid": true, "look": "SUMMIT LODGE. OPEN WHEN SOMEBODY GETS HERE. It's got cobwebs on the register. There's one name in it, in pencil. \"C. Just doing the towels.\""})
	p.things["lodge"].reach = 5.0
	add("d_bench", 17.8, 14.6, 45, {}, {"id": "seat", "name": "A bench", "solid": true}); p.things["seat"].reach = 2.0
	add("d_tray", 13.0, 21.4, 40, {}, {"id": "tray", "name": "A tea tray"}); p.things["tray"].reach = 2.0
	for i in 34:
		var x := 4.0 + fmod(i * 17.3, 82.0)
		var z := 4.0 + fmod(i * 23.9, 86.0)
		var ok := Vector2(x, z).distance_to(Vector2(76, 82)) > 8.0 and maxf(x, z - 4) > 24.0
		for q: Array in TERRACES:
			if absf(maxf(x, z - 4) - q[0]) < 3.0 or absf(x - q[2] - 2.5) < 5.0 and z > q[0] and z < q[0] + 18: ok = false
		if ok and Vector2(x, z).distance_to(Vector2(72, 8)) > 8.0: add("pine", x, z, i * 40, {"n": i % 3}, {"solid": true, "s": 1.0 + (i % 4) * 0.2})
	for i in 5: add("d_hugepillow", [84, 90, 72, -8, -6][i], [30, 52, 8, 78, 96][i], i * 40, {}, {"y": 0.0, "s": 0.8 + (i % 2) * 0.4})
	bed(64.0, 85.0, 90, "c8303a", true)
	sock(7.0, 29.6)
	lines = {"@Flo": [[["Flo", "Boots. Socks. Other socks. Up."]]], "@The Left Mitten": [[["The Left Mitten", "Thumb inside the vehicle at all times."]]], "@The Right Mitten": [[["The Right Mitten", "Mind the door. I can't let go of it."]]], "fold0": ["It's got a hem. It's about a mile long."]}
	fixes = {"@Flo": {"iron": [["Flo", "Careful! These are WICKING!"]]}, "@The Left Mitten": {"vacuum": [["The Left Mitten", "I'm not fluff! I'm KNITWEAR!"]], "spray": [["The Left Mitten", "Now I'm going to smell like a wet dog. Thanks."]]}}


func after(id: String) -> void:
	match id:
		"mountain_flo": _flo_off()
		"mountain_mitten": _flo_to(16.0, 10.8, 200)
		"mountain_top": _more.position.y = MORE
		"mountain_sit":
			_more.position.y = -9.0
			_flo_sits()
		"mountain_sled":
			node("bed").visible = true
			_flo_to(66.8, 82.4, 60)
			if p.things.has("@The Left Mitten"):
				p.remove("@The Left Mitten")
				being("The Left Mitten", 60.6, 82.0, 45, 1.5)
				being("The Right Mitten", 58.8, 83.6, 60, 1.5)
				if g.place != p: _fold(0.0)
	if id.begins_with("mountain_folds:"): gone(id.get_slice(":", 1))


## Up it again, with the whistle. She's not here till she's there.
func _flo_off() -> void:
	var f: Person = p.folk["Flo"]
	p.things["@Flo"].use = false
	p.things["@Flo"].reach = 0.0
	if g.place == p and g.robot == null:
		Sound.play("whistle", -10.0, 1.6)
		await g.walk(f, Vector3(50.0, 0, 73.0), 6.5)
		if not is_instance_valid(f) or s.past("mountain_mitten"): return
	f.visible = false


func _flo_to(x: float, z: float, turn: float) -> void:
	var f: Person = p.folk["Flo"]
	f.visible = true
	p.things["@Flo"].reach = 1.4
	f.position = Vector3(x, p.floor_at(Vector3(x, 0, z)), z)
	f.turn(deg_to_rad(turn), true)
	f.pose = "stand"
	p.things["@Flo"].at = f.position


func _flo_sits() -> void:
	_flo_to(17.35, 15.15, 45)
	p.folk["Flo"].pose = "sit"


func tick(dt: float) -> void:
	_t += dt
	for i in _cars.size():
		var k := fposmod(_t * 0.022 + i / float(_cars.size()), 1.0)
		var q := FROM.lerp(TO, k)
		var up := p.floor_at(Vector3(q.x, 0, q.z))
		_cars[i].position = Vector3(q.x, maxf(up, -9.0) + 6.4 - sin(fposmod(k * 4.0, 1.0) * PI) * 1.2, q.z - 2.0)
		_cars[i].rotation = Vector3(sin(_t + i) * 0.08, 0.8, sin(_t * 1.3 + i) * 0.07)


func _flo(_id: String) -> void:
	g.cam(Vector3(26, 10, 28), 56.0)
	await g.talk(["Room 7's bed has been slept in. It's been slept in by a mountain.", "It goes up in shelves, all of it cotton, and there's a hem along the top with the sunset caught in it."])
	g.cam_back()
	await g.talk([["Flo", "An IRON! Is that an IRON? I've got crampons, I've got rope, I've got a whistle. I don't have an iron."], ["You", "How far up is the top?"], ["Flo", "That's what's funny! I've been up it four times tonight. I get there, I've got my hand on it, and there's another bit. There wasn't before. I'd have NOTICED."],
		["Flo", "So I come down and start again. Properly. You've got to earn it."], ["You", "What do you do when you get there?"], ["Flo", "...How do you mean?"], "She's off. You can hear the whistle."])


func _press(id: String) -> void:
	Sound.play("fizz")
	g.stage.shake = 0.3
	g.bark({"fold0": "Hot iron, long hem. There's a staircase under it.", "fold1": "It went flat with a sigh. An actual sigh.", "fold2": "Hospital corners at four thousand feet."}[id])
	await g.wait(0.7)
	if so_many("mountain_folds") == 2 and not s.rounds.on(key): await g.talk(["You've ironed some bacon, an ocean, a tablecloth and a canyon. It's the first actual SHEET you've done all week."])


func _mitten(_id: String) -> void:
	await g.talk([["The Left Mitten", "Lift's open. Lift's always open. Nobody ever takes it. They've all got to EARN it."], ["You", "Are you all right?"], ["The Left Mitten", "I'm a mitten. There's two of us. She went up to do the summit end, the day we opened, and I do this end."], ["The Left Mitten", "We wave. Well. I wave. I've never been sure that isn't just the wind, up there."],
		["You", "Why don't you go up?"], ["The Left Mitten", "Who'd work the LEVER?"], ["You", "I'll take one to the top, please."], ["The Left Mitten", "A passenger? A PASSENGER! Stand on the line! Thumb inside!"], ["The Left Mitten", "And when you're up there, could you look and see if there's anybody? ...Only don't tell me, if there isn't."]])
	Sound.play("clunk")
	after("mountain_mitten")
	g.stage.want_zoom = 34.0
	await g.leap(Vector3(13.9, 0, 10.6), 9.0, 4.2)
	g.stage.want_zoom = g.home_zoom()


func _top(_id: String) -> void:
	await g.talk([["Flo", "This is it! This is the top! Hand on it! Done! Right then, I'll just go down and..."]])
	Sound.play("whoosh", 0.0, 0.6)
	g.stage.shake = 0.6
	g.cam(Vector3(10, 14, 6), 32.0)
	slide(_more, Vector3(_more.position.x, MORE, _more.position.z), 1.6)
	await g.wait(1.8)
	await g.talk(["There's a noise like somebody shaking out a sheet. Behind the lodge, there's suddenly a bit more.", ["Flo", "It's done it AGAIN! I was AT it! It must be able to see me coming!"]])
	g.cam_back()
	await g.talk([["You", "Flo. How long did you stop here for?"], ["Flo", "I touched it."], ["You", "And did you look?"], ["Flo", "At what?"], "The mountain's gone very still. It's the way somebody goes still when they've cooked, and you've put your coat on.", ["You", "I think it thinks you didn't like it."], ["Flo", "...What, so it does me a bit EXTRA?"]])


func _right(_id: String) -> void:
	await g.talk([["The Right Mitten", "Can't stop. Door. If I let go, the whole lift goes to sleep."], ["You", "There's somebody at the bottom who waves at you."], ["The Right Mitten", "...There IS?"],
		["The Right Mitten", "Eleven o'clock, every day, I do a wave. I've never been sure about the other end. I thought it might be a flag."], ["You", "Why don't you go and look?"], ["The Right Mitten", "Who'd hold the DOOR?"]])
	var i := await g.ask("You", "(Flo's doing up her boots again. She's got one foot on the next bit.)", ["\"Flo. Can you hold a door?\"", "\"Flo's very strong.\"", "\"You'd have to sit still for ages. Nobody could.\""])
	await g.talk([[["Flo", "I can hold a door! I've held a TENT! For how long?"]], [["Flo", "I AM very strong! What are we lifting?"]], [["Flo", "WHO couldn't? I could sit still! I could sit still for the COUNTY!"]]][i] + [["You", "Till they've said hello properly. You do it with your foot. From the bench."], ["Flo", "From the... That's sitting. That's sitting DOWN."], ["The Right Mitten", "It's a seated position, yes."]])


## She's said it herself. If she says "right then", stand on her foot.
class Foot extends Mini:
	const SAID := [["Ooh. That's a nice cloud.", 0], ["Right then!", 1], ["Is that a BIRD?", 0], ["Well!", 1], ["Right you are, bird.", 0], ["I'll just...", 1], ["It goes on a bit, doesn't it? The view.", 0], ["Right... hand side. Look. A goat.", 0], ["Shall we?", 1], ["You can see all the way down.", 0], ["Ri...", 1], ["...", 0], ["...Oh.", 0]]
	var n := 0
	var clock := 0.0
	var good := 0
	var ups := 0
	var tread := 0.0 # your shoe
	var hop := 0.0 # what hers makes of it
	var said := ""
	var shown := 0.0
	var off := false # she's got away with it

	func long() -> float: return Settings.by(2.3, 1.75) if SAID[n][1] == 1 else 2.0 + (1.2 if n >= SAID.size() - 2 else 0.0)
	func up() -> float: return clampf((clock - 0.35) / (long() - 0.35), 0.0, 1.0) if SAID[n][1] == 1 else 0.0

	func auto() -> void: if SAID[n][1] == 1 and up() > 0.2: _tread()

	func _input(e: InputEvent) -> void:
		var mouse: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed
		if not mouse and not e.is_action_pressed("g_use"): return
		get_viewport().set_input_as_handled()
		_tread()

	func _tread() -> void:
		if ended or tread > 0.35: return
		tread = 0.6
		if SAID[n][1] == 1 and clock > 0.12:
			good += 1
			ups += 1
			_tell(["Down she goes.", "\"Ow. Thank you.\"", "She sat. She actually sat.", "\"Yes. All right. YES.\"", "\"I only LEANED!\""][ups % 5], "land")
			_next()
		else:
			hop = 0.7
			_tell("\"OW! I was only LOOKING!\"", "squeak")

	func _tell(words: String, noise: String) -> void:
		said = words
		shown = 1.3
		Sound.play(noise, -5.0)

	func _next() -> void:
		clock = 0.0
		n += 1
		if n >= SAID.size():
			n = SAID.size() - 1
			end(maxf(0.2, float(good) / 5.0), 0.9 if not robot else 0.0)

	func step(dt: float) -> void:
		tread = maxf(0.0, tread - dt)
		hop = maxf(0.0, hop - dt)
		shown = maxf(0.0, shown - dt)
		if ended: return
		clock += dt * (1.0 if not robot else 10.0)
		if clock < long(): return
		if SAID[n][1] == 1:
			ups += 1
			_tell("She got four yards. You had to go and fetch her.", "boot")
		_next()

	func _draw() -> void:
		frame("Sitting down", "%s to stand on her foot, if she's getting up." % Controls.key("use"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		var late := (n + 1.0) / SAID.size()
		Small3.sky(self, r, Color("3a4a8a").lerp(Color("5a3a7a"), late), Color("f0a070").lerp(Color("ffd0a0"), late))
		draw_circle(r.position + Vector2(690, 150 + late * 150.0), 46, Color("fff0c0"))
		for k in 3: # shelves of it, going away
			var pts := PackedVector2Array([Vector2(r.position.x, r.end.y)])
			for i in 30: pts.append(Vector2(r.position.x + i * 876.0 / 29.0, r.position.y + 250 + k * 50 + sin(i * (0.4 + k * 0.17) + k * 2.0) * 20.0))
			pts.append(r.end)
			draw_colored_polygon(pts, Color("b8bce0").lerp(Color("f0f0fa"), k * 0.4))
		var b := r.position + Vector2(300, 350)
		draw_rect(Rect2(b + Vector2(-190, 0), Vector2(380, 18)), Color("7a4a30"))
		draw_rect(Rect2(b + Vector2(-190, -74), Vector2(380, 14)), Color("7a4a30"))
		for x: float in [-170.0, 154.0]: draw_rect(Rect2(b + Vector2(x, -74), Vector2(16, 146)), Color("5a3422"))
		var k := smoothstep(0.0, 1.0, up())
		var pic := Figures.pic("Flo", hop > 0.0 or k > 0.3)
		var f := Rect2(b + Vector2(-70, -190 - k * 74.0 - absf(sin(hop * 16.0)) * 18.0 * minf(1.0, hop * 3.0)), Vector2(148, 148))
		draw_line(b + Vector2(-18, -40 - k * 70.0), b + Vector2(40 - k * 34.0, 8), Color("3a4a5a"), 30) # her legs
		draw_line(b + Vector2(40 - k * 34.0, 8), b + Vector2(66, 62), Color("3a4a5a"), 26)
		if pic: draw_texture_rect(pic, f, false)
		else: draw_circle(f.get_center(), 60, UI.PINK)
		var foot := b + Vector2(84, 66)
		draw_rect(Rect2(foot + Vector2(-34, -18), Vector2(70, 26)), Color("b84a3a"))
		draw_rect(Rect2(foot + Vector2(-36, 6), Vector2(76, 7)), Color("2a1c1c"))
		var y := -86.0 if tread < 0.2 else -30.0
		draw_line(foot + Vector2(64, y - 90), foot + Vector2(36, y), Color("2a6a5a"), 24)
		draw_rect(Rect2(foot + Vector2(-8, y), Vector2(66, 20)), Color("f4f0f0"))
		draw_rect(Rect2(foot + Vector2(-8, y + 16), Vector2(66, 6)), Color("c8c0d0"))
		var box := Rect2(r.position + Vector2(400, 66), Vector2(430, 84))
		draw_rect(box, Color(0.06, 0.03, 0.1, 0.8))
		draw_colored_polygon(PackedVector2Array([box.position + Vector2(0, 40), box.position + Vector2(0, 66), box.position + Vector2(-24, 62)]), Color(0.06, 0.03, 0.1, 0.8))
		para(Kit.ui, box.position + Vector2(16, 52 if SAID[n][0].length() < 32 else 36), SAID[n][0], HORIZONTAL_ALIGNMENT_CENTER, 398, 28, 2, UI.TEXT)
		bar(area.position + Vector2(620, 26), 220, late if not ended else 1.0, UI.TEAL)
		if shown > 0.0: middle(Vector2(r.position.x + 615, r.position.y + 200), said, 27, UI.TEAL if hop <= 0.0 else UI.PINK, Kit.bold)


func _sit(_id: String) -> void:
	sit_on("seat")
	_flo_sits()
	await g.talk([["Flo", "Right. I'm sitting. I've got the door. If I say \"right then\", stand on my foot."]])
	g.cam(Vector3(24, 6, 26), 62.0)
	Sound.music("")
	await g.play(Foot.new({}))
	await g.wait(1.2)
	await g.talk(["It's very quiet. You can see all of it. The shelves, the pines, the little red mittens coming up in a line.", ["Flo", "Who put THAT there?"]])
	Sound.play("sleep", -6.0, 0.8)
	slide(_more, Vector3(_more.position.x, -9.0, _more.position.z), 3.2)
	await g.wait(1.6)
	await g.talk(["The hem comes down soft all around, and stays down. There isn't any more of it.", ["Flo", "It's stopped. What did I DO?"], ["You", "Nothing. I think that was it."]])
	Sound.music("mountain")
	g.stage.shake = 0.3
	await g.talk(["Then, a long way underneath, the whole mountain moves. Just a bit. The way a knee does.", ["Flo", "Did you feel that?"], ["You", "Somebody getting comfy."]])
	g.cam_back()
	stand_up()
	await g.talk([["Flo", "You take her down. I've got the door."], "She has, too. She's got her boots off."])


func _sled(_id: String) -> void:
	await g.talk([["The Right Mitten", "Going DOWN? I've only ever done UP. What if it's a flag?"], "She's got a suitcase. It's a glove box."])
	if p.things.has("@The Right Mitten"): p.remove("@The Right Mitten")
	await g.play(Small.Sled.new({"head": "All the way down", "what": "Mittens"}))
	Sound.play("land")
	await g.ui.fade(1.0, 0.3, Color.WHITE)
	after("mountain_sled")
	g.put_you(Vector3(69.0, 0, 83.6), 60)
	await g.ui.fade(0.0, 0.5, Color.WHITE)
	await g.talk([["The Left Mitten", "...It WAS you waving."], ["The Right Mitten", "Every day, you silly thing. Eleven o'clock."]])
	_fold(0.9)
	await g.wait(1.0)
	await g.talk(["They don't shake hands. They sort of fold up together, the way you'd put them in a drawer.", ["Flo", "I came down on the lift. I sat the whole WAY."]])


## They look the same as ever, only pleased.
func _smile(n: Node3D, who_: String) -> void:
	if not n is MeshInstance3D: return
	var glad := Kit.prop("d_mitten", {"face": 2, "c": "d8404a" if who_.contains("Right") else "c8303a"})
	(n as MeshInstance3D).mesh = (glad as MeshInstance3D).mesh
	glad.free()


## Palm to palm.
func _fold(secs: float) -> void:
	for q: Array in [["@The Left Mitten", 0.3, 45.0], ["@The Right Mitten", -0.3, 225.0]]:
		var n := node(q[0])
		if n == null: continue
		_smile(n, q[0])
		var to := Vector3(59.7 + q[1], 0, 82.8 + q[1])
		to.y = p.floor_at(to)
		if secs <= 0.0 or g.robot:
			n.position = to
			n.rotation.y = deg_to_rad(q[2])
			continue
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "position", to, secs).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "rotation:y", deg_to_rad(q[2]), secs).set_trans(Tween.TRANS_SINE)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
