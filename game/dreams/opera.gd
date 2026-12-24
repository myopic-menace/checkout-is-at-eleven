class_name Opera
extends Dream
## Room 12. Two hundred lamps have come to see Iggy be marvellous in a play he hasn't read.

var _t := 0.0
var lamps: Array = []
var _nod := 0.0


func _init() -> void:
	key = "opera"
	room = 12
	guest = "Iggy"
	called = "Opening Night"


func steps() -> Array:
	return [
		{"id": "iggy", "goal": "Find Iggy", "sub": "He'll be up on the stage, being ill.", "at": "@Iggy", "do": _iggy},
		{"id": "swan", "goal": "Ask The Prompter what the play is", "sub": "In the little box at the front.", "at": "@The Prompter", "do": _swan},
		{"id": "wear", "goal": "Find him something to wear", "sub": "A hat, a sword and a moustache.", "at": ["hat", "sword", "tache"], "verb": "Take it", "do": _wear},
		{"id": "sea", "goal": "Get the creases out of the sea", "sub": "It's painted, but it's rough.", "at": "sea", "tool": "iron", "do": _sea, "no": {"vacuum": "The sea looks hurt.", "spray": "Now it's a wet sea. That's most seas.", "duster": "The waves giggle. They don't lie down."}},
		{"id": "whale", "goal": "See to the whale", "sub": "It's forgotten how to come on.", "at": "whale", "tool": "duster", "do": _whale, "no": {"iron": "It's a whale. It's meant to be that shape.", "vacuum": "It vacuumed you back.", "spray": "It's a whale. It's used to it."}},
		{"id": "lines", "goal": "Tell Iggy it's time", "sub": "The house lights are down.", "at": "@Iggy", "do": _lines},
		{"id": "yawn", "goal": "", "auto": true, "do": _yawn},
		{"id": "bed", "goal": "Make the bed", "sub": "Centre stage. It was in the last act all along.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(80, 66, "5a1a34", 4, "8a5a90", 0.5, {"bg": Color("180818"), "sun": Color("ffd0a0"), "se": 0.4, "sat": 1.12}, "opera", 18.0)
	p.beyond = false
	p.low = -3.0
	p.cliff = Color("6a4a2a")
	p.cliff_p = 17
	p.raise(10, 4, 48, 20, 0.6, Color("9a6a3a"), 1)
	for r in 7: p.raise(4, 38 + r * 4, 72, 4, 0.0 + r * 0.35, Color("5a1a34") if r % 2 else Color("6a2040"), 4)
	p.ground(46, 24, 5, 42, Color("a8842a"), 15)
	p.spots = {"in": Vector3(48.5, 0, 63)}
	add("d_theatre", 34, 4.6, 0, {"w": 52.0, "h": 20.0})
	p.block(Vector3(34, 0, 4.4), Vector3(52, 9, 1.2))
	for r in 9: # the house is full
		for i in 25:
			var x := 7.0 + i * 2.7 + (r % 2) * 0.6
			var z := 31.0 + r * 4.0 + (0.9 if r > 1 else 0.0)
			if x > 44.6 and x < 52.6 or z > 65: continue
			lamps.append(add("d_seatlamp", x, z, 0, {"n": (i + r * 3) % 8 * 3 + 1 if (i + r * 2) % 9 else 3 * (i % 5)}, {"s": 1.35, "solid": true}))
	for z: int in [27, 37, 47, 57]: add("d_box", 3.4, z, 90, {}, {"s": 1.6})
	who("Iggy", 50, 18, 45, "stand")
	being("The Prompter", 40, 25.6, 180, 1.3)
	node("@The Prompter").rotation.y = deg_to_rad(20)
	p.things["@The Prompter"].reach = 2.8
	# the scenery
	for r in 4: add("d_wave", 30, 11.0 + r * 1.3, 0, {"w": 30.0, "c": ["2a5ab0", "2a7ac0", "3a9ad0", "5ac0e0"][r], "g": 0.15}, {"id": "wave%d" % r, "name": "", "s": 1.25})
	for r in 4: p.things["wave%d" % r].reach = 0.0
	add("d_buoy", 30, 15.6, 0, {}, {"id": "sea", "name": "The sea", "fix": true, "look": "Four rows of painted waves, all in a temper."}); p.things["sea"].reach = 5.0
	p.block(Vector3(30, 0, 12.6), Vector3(39, 3, 4.6), 0, node("sea"))
	add("d_whale", 26, 8.0, -18, {"c": "7a6ad8", "g": 0.25}, {"id": "whale", "name": "The whale", "y": 2.2, "s": 2.0, "fix": true, "free": true, "look": "It's a real whale. It's got stage fright. It's got it all the way down."}); p.things["whale"].reach = 5.4
	add("d_moon", 14, 6.4, 20, {}, {"s": 1.5}); add("d_house", 46, 7.6, 0, {}, {"s": 1.2, "solid": true})
	add("d_piano", 16, 27, 200, {}, {"id": "piano", "name": "The piano", "s": 1.6}); add("coatrack", 62, 12, 0, {}, {"s": 1.6, "solid": true}); add("d_boat", 14.6, 19.6, 60, {}, {"s": 1.2, "solid": true})
	add("mannequin", 64.6, 15, 40, {}, {"s": 1.3, "solid": true}); add("dresser", 67, 10.4, 0, {}, {"s": 1.6, "solid": true})
	add("d_prop", 64, 18.6, 30, {"n": 0}, {"id": "hat", "name": "A hat", "s": 1.6}); add("d_prop", 22, 28.6, 30, {"n": 1}, {"id": "sword", "name": "A sword", "s": 1.6}); add("d_prop", 53.4, 43.4, 30, {"n": 2}, {"id": "tache", "name": "A moustache", "s": 1.6, "y": 0.1})
	for q: Array in [[24, 19], [38, 17], [50, 14]]: add("bulb", q[0], q[1], 0, {"lc": "ffe0a8", "e": 2.6, "r": 14.0}, {"y": 6.0})
	add("d_chandelier", 34, 44, 0, {}, {"y": 15.0, "s": 1.6})
	bed(40, 17.6, 0, "a81a3a", true)
	soap("soap_rose", 6.0, 61.4)
	lines = {"@Iggy": [[["Iggy", "Do I look like a duke? Do I look like a MAN?"]]], "@The Prompter": [[["The Prompter", "Line?"]], [["The Prompter", "Sorry. Habit."]]], "piano": ["It plays one note. It's F. It's always been F.", "F."]}
	fixes = {"@Iggy": {"spray": [["Iggy", "My MAKE-UP. ...Do it again."]], "iron": [["Iggy", "Do the collar. Leave the dignity."]]}, "@The Prompter": {"duster": [["The Prompter", "Those are ATTACHED."]]}}


func after(id: String) -> void:
	match id:
		"opera_sea":
			for r in 4:
				var n := node("wave%d" % r)
				if n: n.scale = Vector3(1.25, 0.05, 1.25)
			if p.things.has("sea"): p.remove("sea")
		"opera_whale":
			node("whale").position = Vector3(26, 5.4, 9.0)
			p.things["whale"].fix = false
		"opera_yawn": node("bed").visible = true
	if id == "opera_wear:hat" or id == "opera_wear:sword" or id == "opera_wear:tache":
		if p.things.has(id.get_slice(":", 1)): p.remove(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	var w := node("whale")
	if w: w.rotation.z = sin(_t * 0.8) * 0.06
	for i in range(int(_t * 60) % 7, lamps.size(), 7): # they lean in, and they nod off
		if is_instance_valid(lamps[i]): lamps[i].rotation.x = sin(_t * 1.4 + i) * 0.05 + _nod * 0.5


func _iggy(_id: String) -> void:
	g.cam(Vector3(34, 5, 24), 46.0)
	await g.talk(["The lamps turn round to look at you. They're all in evening shades."])
	g.cam_back()
	await g.talk([["Iggy", "You're the understudy. Tell me you're the understudy."], ["You", "I'm the housekeeper."], ["Iggy", "We've ALL been the housekeeper, darling, it's a lovely part. Listen. There are two hundred people out there."], ["You", "They're lamps."], ["Iggy", "They're CRITICS. The curtain's up, the sea's on, and I don't know the play. I've never known the play. I've had this dream every night for thirty-one years."],
		["You", "What usually happens?"], ["Iggy", "I open my mouth, and I look down, and I'm not wearing any trousers."], ["You", "You're wearing them now."], ["Iggy", "...So I am. Oh, that's NEW. Go and ask the Prompter what we're in. Quick, before they wear off."]])


func _swan(_id: String) -> void:
	await g.talk([["The Prompter", "Shh! They can hear you in the gods."], ["You", "What's the play?"], ["The Prompter", "\"The Duke of Under-the-Sea\". In nine acts. It was in six, but it's been a long night."], ["You", "What are his lines?"], ["The Prompter", "I don't know. I ate the script. It was mostly bread."],
		["The Prompter", "It doesn't matter what he SAYS, dear. I've been in this box for thirty-one years. They've never once been listening to the words. They've been leaning IN."], ["The Prompter", "Get him a hat, a sword and a moustache. Get that sea flat, it's a tripping hazard. And for heaven's sake cheer up the whale."]])


func _wear(id: String) -> void:
	Sound.play("rustle")
	await g.talk({"hat": ["A hat with a ship on it. The ship's got a hat on."], "sword": ["It's a baguette. It's very stale. It'd take your arm off."], "tache": ["It was on one of the audience. The lamp's embarrassed to be seen without it.", ["You", "It's for the theatre."], "The lamp dims, nobly."]}[id])
	p.remove(id)


func _sea(_id: String) -> void:
	Sound.play("fizz")
	for r in 4:
		var n := node("wave%d" % r)
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3(1.25, 0.05, 1.25), 0.5 if g.robot == null else 0.01).set_delay(r * 0.25 if g.robot == null else 0.0)
	await g.wait(1.6)
	await g.talk(["You run the iron along the horizon. The sea goes down like a sheet. You could eat your dinner off it.", "One of the lamps says \"ooh\"."])


func _whale(_id: String) -> void:
	Sound.play("flutter")
	await g.talk([["The Whale", "I can't. I can't go on. I'm too BIG for it."], ["You", "Hold still."], ["The Whale", "What are you... no. No! Not under the FIN..."]])
	Sound.play("splash", 2.0)
	g.stage.shake = 0.6
	slide(node("whale"), Vector3(26, 5.4, 9.0), 1.4)
	g.cam(Vector3(26, 5, 9), 30.0)
	await g.wait(1.5)
	await g.talk([["The Whale", "HOOOO! Hoo! Oh, that's better. Oh, I can FLOAT. I'd forgotten I could FLOAT."], "Front row's soaked. They love it."])
	g.cam_back()


const SCENE := [["The sea! I look upon the sea! And I say to it...", ["\"You've been ironed.\"", "\"Mother?\"", "\"Room service.\""], ["The house gasps. A lamp in row C switches itself off with emotion.", "A sob, from the balcony. The balcony's painted on.", "They ROAR. The sea takes a bow."]],
	["And lo, a whale! O whale, what news of my brother?", ["\"He's fine. He's got a dog.\"", "\"He IS the whale.\"", "\"Which brother?\""], ["\"What kind of dog?\" shouts somebody. It brings the scene to life.", "Uproar. Nobody saw it coming, least of all the whale.", "There's a long, terrible, beautiful pause."]],
	["Then I have but one thing left to say to you all, and it is...", ["\"Thank you for coming.\"", "\"Checkout is at eleven.\"", "\"These ARE my trousers.\""], ["He says it so quietly that two hundred lamps lean in.", "It's the best line in the play. It's the ONLY line in the play.", "They're on their feet. They haven't got feet. They're on them."]]]


func _lines(_id: String) -> void:
	await g.talk([["Iggy", "Hat. Sword. Moustache. I feel... I feel like a duke who's been washed ashore in a bakery."], ["Iggy", "But I still don't know a single WORD."], ["You", "I'll be in the wings. If you dry, look at me."], ["Iggy", "And you'll know what to say?"], ["You", "No."], ["Iggy", "...That's the kindest thing anybody's ever said to me."]])
	var ig: Person = p.folk["Iggy"]
	await g.walk(ig, Vector3(36, 0, 20.5), 5.0, 0)
	g.put_you(Vector3(52, 0, 19), 270)
	g.cam(ig, 15.0)
	Sound.play("cheer", -8.0)
	for q: Array in SCENE:
		var i := await g.ask("Iggy", q[0] + " (He's looking at you.)", q[1])
		ig.pose = "cheer"
		await g.talk([["Iggy", (q[1][i] as String).trim_prefix("\"").trim_suffix("\"").to_upper()], q[2][i]])
	await g.talk([["The Prompter", "He's off the script! He's off the SCRIPT! There ISN'T a script! Get a light on him!"]])
	await g.play(Small.Spot.new({"lines": ["\"To sleep! Perchance to... ooh, it's warm in here, isn't it.\"", "He's doing the walk.", "He's fighting the whale. The whale's letting him win.", "He's explaining the trousers.", "He's singing. He can't sing. It's WONDERFUL.", "He's stopped. He's just standing there, and they're all leaning in."]}))
	await g.talk([["Iggy", "..."], ["Iggy", "They're listening."], ["Iggy", "They were always just LISTENING."]])


func _yawn(_id: String) -> void:
	await g.wait(1.0)
	Sound.music("")
	g.cam(Vector3(36, 0, 30), 40.0)
	p.glow = 0.34
	g.stage.relight()
	Sound.play("sleep", 2.0, 0.5)
	g.stage.shake = 0.9
	await g.talk(["And in the hush, from underneath the stage, somebody yawns.", "It goes on for a very long time. The curtains lean towards it, and then away.", "It's a kind yawn. It's just the size of it."])
	_nod = 1.0
	await g.talk(["Row by row, all the way to the back, two hundred lamps go dim, and nod, and lean on each other.", ["Iggy", "Well. I've never had THAT notice before."], ["Iggy", "...(he yawns)... Is there a... oh, look. There's a bed in the last act."]])
	p.glow = 0.5
	g.stage.relight()
	Sound.music(p.tune)
	g.cam_back()


func _bed(_id: String) -> void:
	p.drop("Iggy")
	await tuck(func() -> void: await s.days.out_of(key))
