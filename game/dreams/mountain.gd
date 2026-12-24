class_name Mountain
extends Dream
## Room 7 again. Flo's climbing Bedsheet Mountain. Every time she gets to the top, there's more top.

var _t := 0.0
var _cars: Array = []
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
		{"id": "sit", "goal": "Sit down for a minute", "sub": "There's a bench. It's never been used.", "at": "seat", "verb": "Sit down", "do": _sit},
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
		add("d_fold", q[2] + 2.5, q[0] + 6.4, 0, {"w": 5.4}, {"id": "fold%d" % i, "name": "A crease", "fix": true, "solid": true, "look": "A crease as tall as a house. You can't climb it. You could press it."})
		p.things["fold%d" % i].reach = 7.0
	who("Flo", 70.0, 76.0, 45)
	being("The Left Mitten", 22.0, 30.6, 45, 1.5)
	# the lift: poles all the way up, and a mitten for every seat
	for i in 5:
		var k := i / 4.0
		var q := FROM.lerp(TO, k)
		add("d_liftpole", q.x + (5.0 if i == 0 else 2.0), q.z, 0, {}, {"solid": i != 4})
	_cars = []
	for i in 9: _cars.append(add("d_mitten", 0, 0, 0, {}, {"s": 2.0}))
	for q: Array in [[4, 5, 16, 17, 0], [14, 2, 14, 12, 0], [2, 20, 12, 9, 90], [30, 2, 14, 11, 0], [44, 3, 15, 8, 0], [2, 40, 14, 9, 90], [2, 56, 14, 7, 90], [60, 5, 16, 7, 0]]: add("d_drape", q[0], q[1], q[4], {"w": float(q[2]), "h": float(q[3])}, {})
	add("d_lodge", 12.6, 4.8, 0, {}, {"id": "lodge", "name": "The lodge", "solid": true, "look": "SUMMIT LODGE. OPEN WHEN SOMEBODY GETS HERE. It's got cobwebs on the register."})
	p.things["lodge"].reach = 5.0
	add("d_bench", 16.6, 17.6, 45, {}, {"id": "seat", "name": "A bench", "solid": true}); p.things["seat"].reach = 2.0
	add("d_tray", 13.0, 21.4, 40, {}, {"id": "tray", "name": "A tea tray"}); p.things["tray"].reach = 2.0
	for i in 34:
		var x := 4.0 + fmod(i * 17.3, 82.0)
		var z := 4.0 + fmod(i * 23.9, 86.0)
		var ok := Vector2(x, z).distance_to(Vector2(76, 82)) > 8.0 and maxf(x, z - 4) > 24.0
		for q: Array in TERRACES:
			if absf(maxf(x, z - 4) - q[0]) < 3.0 or absf(x - q[2] - 2.5) < 5.0 and z > q[0] and z < q[0] + 18: ok = false
		if ok: add("pine", x, z, i * 40, {"n": i % 3}, {"solid": true, "s": 1.0 + (i % 4) * 0.2})
	for i in 5: add("d_hugepillow", [84, 90, 72, -8, -6][i], [30, 52, 8, 78, 96][i], i * 40, {}, {"y": 0.0, "s": 0.8 + (i % 2) * 0.4})
	bed(64.0, 85.0, 90, "c8303a", true)
	sock(7.0, 29.6)
	lines = {"@Flo": [[["Flo", "Boots. Socks. Other socks. Up."]]], "@The Left Mitten": [[["The Left Mitten", "Thumb inside the vehicle at all times."]]], "fold0": ["It's got a hem. It's about a mile long."]}
	fixes = {"@Flo": {"iron": [["Flo", "Careful! These are WICKING!"]]}, "@The Left Mitten": {"vacuum": [["The Left Mitten", "I'm not fluff! I'm KNITWEAR!"]], "spray": [["The Left Mitten", "Now I'm going to smell like a wet dog. Thanks."]]}}


func after(id: String) -> void:
	match id:
		"mountain_mitten": _flo_to(14.4, 13.4, 200)
		"mountain_sled":
			node("bed").visible = true
			_flo_to(66.8, 82.4, 60)
			if p.things.has("@The Left Mitten"):
				p.remove("@The Left Mitten")
				being("The Left Mitten", 60.6, 82.0, 45, 1.5)
				add("d_mitten", 59.0, 83.4, 60, {"face": 1}, {"s": 1.5})
	if id.begins_with("mountain_folds:"): gone(id.get_slice(":", 1))


func _flo_to(x: float, z: float, turn: float) -> void:
	var f: Person = p.folk["Flo"]
	f.position = Vector3(x, p.floor_at(Vector3(x, 0, z)), z)
	f.turn(deg_to_rad(turn), true)
	p.things["@Flo"].at = f.position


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
	await g.talk([["Flo", "There you are! I need somebody with an iron. I've got crampons, I've got rope, I've got a whistle. I haven't got an IRON."], ["You", "How far up is the top?"], ["Flo", "That's what's funny! I've been up it four times tonight. I get there, I've got my hand on it, and there's another bit."],
		["Flo", "So I come down and start again. Properly. You've got to earn it."], ["You", "What do you do when you get there?"], ["Flo", "...How do you mean?"], "She's off. You can hear the whistle."])


func _press(id: String) -> void:
	Sound.play("fizz")
	g.stage.shake = 0.3
	g.bark({"fold0": "Hot iron, long hem. There's a staircase under it.", "fold1": "It went flat with a sigh. An actual sigh.", "fold2": "Hospital corners at four thousand feet."}[id])
	await g.wait(0.7)


func _mitten(_id: String) -> void:
	await g.talk([["The Left Mitten", "Lift's open. Lift's always open. Nobody ever takes it. They've all got to EARN it."], ["You", "Are you all right?"], ["The Left Mitten", "I'm a mitten. There's two of us. She went up to do the summit end, the day we opened, and I do this end."], ["The Left Mitten", "We wave. Well. She waves. I've never been sure it isn't just the wind."],
		["You", "Why don't you go up?"], ["The Left Mitten", "Who'd work the LEVER?"], ["You", "I'll take one to the top, please."], ["The Left Mitten", "A passenger? A PASSENGER! Stand on the line! Thumb inside! Oh, she's going to be so..."]])
	Sound.play("clunk")
	after("mountain_mitten")
	g.stage.want_zoom = 34.0
	await g.leap(Vector3(12.0, 0, 11.6), 9.0, 4.2)
	g.stage.want_zoom = g.home_zoom()


func _top(_id: String) -> void:
	await g.talk([["Flo", "It's done it AGAIN. Look. I was at the top. I was AT it. And there's a lodge on it now, and there's a bit behind the lodge."], ["You", "Flo. How long have you been here?"], ["Flo", "Ooh, a minute? I was just about to go down and..."], ["You", "Have you looked?"], ["Flo", "At what?"], ["You", "Behind you."],
		["Flo", "I don't look BEHIND me, that's all the stuff I've done."], "There's a bench. It says IN MEMORY OF THE NEXT BIT."])


func _sit(_id: String) -> void:
	g.you.pose = "sit"
	g.cam(Vector3(36, 0, 38), 62.0)
	Sound.music("")
	await g.wait(1.6)
	await g.talk(["It's very quiet. You can see all of it. The shelves, the pines, the little red mittens coming up in a line.", ["Flo", "Oh."], ["Flo", "Oh, it's... has that been there the whole time?"], ["You", "I think it's what the top's for."]])
	Sound.music("mountain")
	g.cam_back()
	await g.talk([["Flo", "My mom used to say it. \"You've got there, Florence. Sit DOWN.\" I'd be on to the next one with my mouth full."], ["Flo", "..."], ["Flo", "There isn't any more of it, is there? It's stopped."], "It has. The hem's come down soft all round, like when somebody's finished shaking out a sheet.", "Then, a long way underneath, the whole mountain moves. Just a bit. The way a knee does.",
		["Flo", "Did you feel that?"], ["You", "Somebody getting comfy."]])
	g.you.pose = "stand"
	await g.talk([["Flo", "Race you down. No! No, not race. What's the other one? When you go together?"]])


func _sled(_id: String) -> void:
	await g.talk([["The Right Mitten", "Going DOWN? Is there room for one more? I've only ever done UP."], "She's got a suitcase. It's a glove box."])
	await g.play(Small.Sled.new({"head": "All the way down", "what": "Mittens"}))
	Sound.play("land")
	await g.ui.fade(1.0, 0.3, Color.WHITE)
	after("mountain_sled")
	g.put_you(Vector3(69.0, 0, 83.6), 60)
	await g.ui.fade(0.0, 0.5, Color.WHITE)
	await g.talk([["The Left Mitten", "...It WAS you waving."], ["The Right Mitten", "Every day, you silly thing. Eleven o'clock."], "They don't shake hands. They sort of fold up together, the way you'd put them in a drawer.", ["Flo", "I'm going to have a sit. Don't let me get up. If I say \"right then\", stand on my foot."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
