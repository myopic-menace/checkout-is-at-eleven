class_name Opera
extends Dream
## Room 12. Two hundred lamps have come to see Iggy be marvellous in a play he hasn't read.
## He always wakes up at the same place, so nobody's ever seen the second half. They've come back every night to find out.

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
		{"id": "wear", "goal": "Find him something to wear", "sub": "A hat, a sword and a mustache.", "at": ["hat", "sword", "tache"], "verb": "Take it", "do": _wear},
		{"id": "sea", "goal": "Get the creases out of the sea", "sub": "It's painted, but it's rough.", "at": "sea", "tool": "iron", "do": _sea, "no": {"vacuum": "The sea looks hurt.", "spray": "Now it's a wet sea. That's most seas.", "duster": "The waves giggle. They don't lie down."}},
		{"id": "whale", "goal": "See to the whale", "sub": "It's forgotten how to come on.", "at": "whale", "tool": "duster", "do": _whale, "no": {"iron": "It's a whale. It's meant to be that shape.", "vacuum": "It vacuumed you back.", "spray": "It's a whale. It's used to it."}},
		{"id": "lines", "goal": "Tell Iggy it's time", "sub": "The house lights are down.", "at": "@Iggy", "do": _lines},
		{"id": "pants", "goal": "Catch the pants", "sub": "He'll wake up without them, and then nobody'll ever know.", "start": _run_off, "live": _after_them, "bot": func() -> Vector3: return _pants.nearest() if _pants else you(), "arrow": func() -> Vector3: return (_pants.nearest() if _pants else you()) + Vector3(0, 2.0, 0)},
		{"id": "second", "goal": "Start the second half", "sub": "He's behind the sea. Nobody's ever got this far.", "at": "@Iggy", "do": _second},
		{"id": "yawn", "goal": "", "auto": true, "do": _yawn},
		{"id": "bed", "goal": "Make the bed", "sub": "Center stage. It was in the last act all along.", "at": "bed", "verb": "Make it", "do": _bed}]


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
	add("d_prop", 64, 18.6, 30, {"n": 0}, {"id": "hat", "name": "A hat", "s": 1.6}); add("d_prop", 22, 28.6, 30, {"n": 1}, {"id": "sword", "name": "A sword", "s": 1.6}); add("d_prop", 52.0, 43.4, 30, {"n": 2}, {"id": "tache", "name": "A mustache", "s": 1.6, "y": 0.1})
	for q: Array in [[24, 19], [38, 17], [50, 14]]: add("bulb", q[0], q[1], 0, {"lc": "ffe0a8", "e": 2.6, "r": 14.0}, {"y": 6.0})
	add("d_chandelier", 34, 44, 0, {}, {"y": 15.0, "s": 1.6})
	bed(40, 17.6, 0, "a81a3a", true)
	soap("soap_rose", 6.0, 61.4)
	lines = {"@Iggy": [[["Iggy", "Do I look like a duke? Do I look like a MAN?"]]], "@The Prompter": [[["The Prompter", "Line?"]], [["The Prompter", "Sorry. Habit."]]], "piano": ["It plays one note. It's F. It's always been F.", "F."]}
	fixes = {"@Iggy": {"spray": [["Iggy", "My MAKE-UP. ...Do it again."]], "iron": [["Iggy", "Do the collar. Leave the dignity."]]}, "@The Prompter": {"duster": [["The Prompter", "Those are attached."]]}}


func after(id: String) -> void:
	match id:
		"opera_wear": _dress(true)
		"opera_sea":
			for r in 4:
				var n := node("wave%d" % r)
				if n: n.scale = Vector3(1.25, 0.05, 1.25)
			if p.things.has("sea"): p.remove("sea")
		"opera_whale":
			node("whale").position = Vector3(26, 5.4, 9.0)
			p.things["whale"].fix = false
		"opera_lines":
			p.folk[guest if p.folk.has(guest) else "Iggy"].position = Vector3(36, 0.6, 20.5)
			p.things["@" + (guest if p.things.has("@" + guest) else "Iggy")].at = Vector3(36, 0.6, 20.5)
			var n := node("wave0") # the sea's a professional
			n.position = Vector3(36, 0.6, 21.5)
			n.scale = Vector3(0.13, 1.9, 1.0)
		"opera_second":
			_dress(false)
			if p.things.has("wave0"): p.remove("wave0")
		"opera_yawn": node("bed").visible = true
	if id == "opera_wear:hat" or id == "opera_wear:sword" or id == "opera_wear:tache":
		if p.things.has(id.get_slice(":", 1)): p.remove(id.get_slice(":", 1))


## The Duke's hat, and the Duke's bread.
func _dress(on: bool) -> void:
	var w := guest if p.folk.has(guest) else "Iggy"
	p.folk[w].wear(Cast.look(w).merged({"hat": "ship", "held": "baguette"} if on else {}, true))


func tick(dt: float) -> void:
	_t += dt
	var w := node("whale")
	if w: w.rotation.z = sin(_t * 0.8) * 0.06
	if _hop > 0.0: # they'd stand up, if they'd anything to stand on
		_hop = maxf(0.0, _hop - dt)
		for i in lamps.size():
			if not is_instance_valid(lamps[i]): continue
			if not lamps[i].has_meta("y"): lamps[i].set_meta("y", lamps[i].position.y)
			lamps[i].position.y = lamps[i].get_meta("y") + absf(sin(_t * 9.0 + i * 1.7)) * 0.55 * minf(1.0, _hop)
	for i in range(int(_t * 60) % 7, lamps.size(), 7): # they lean in, and they nod off
		if is_instance_valid(lamps[i]): lamps[i].rotation.x = sin(_t * 1.4 + i) * 0.05 + _nod * 0.5


func _iggy(_id: String) -> void:
	g.cam(Vector3(34, 5, 24), 46.0)
	await g.talk(["The lamps turn around to look at you. They're all in evening shades."])
	g.cam_back()
	await g.talk([["Iggy", "You're the understudy. Tell me you're the understudy."], ["You", "I'm the housekeeper."], ["Iggy", "We've ALL been the housekeeper, darling, it's a lovely part. Listen. There are two hundred people out there."], ["You", "They're lamps."], ["Iggy", "They're CRITICS. The curtain's up, the sea's on, and I don't know the play. I've never known the play. I've had this dream every night for thirty-one years."],
		["You", "What usually happens?"], ["Iggy", "I open my mouth, and I look down, and I'm not wearing any pants. And then I wake up. EVERY time."], ["You", "You're wearing them now."], ["Iggy", "...So I am. Oh, that's NEW. Go and ask the Prompter what we're in. Quick, before they wear off."]])


func _swan(_id: String) -> void:
	await g.talk([["The Prompter", "Shh! They can hear you in the gods."], ["You", "What's the play?"], ["The Prompter", "\"The Duke of Under-the-Sea\". In nine acts. It was in six, but it's been a long night."], ["You", "What are his lines?"], ["The Prompter", "I don't know. I ate the script. It was mostly bread."],
		["The Prompter", "It doesn't matter what he says, dear. It's the same two hundred every night. The same seats. They bring sandwiches. You'd think they'd have seen it by now."], ["The Prompter", "Get him a hat, a sword and a mustache. Get that sea flat, it's a tripping hazard. And for heaven's sake cheer up the whale."]])


func _wear(id: String) -> void:
	Sound.play("rustle")
	await g.talk({"hat": ["A hat with a ship on it. The ship's got a hat on."], "sword": ["It's a baguette. It's very stale. It'd take your arm off."], "tache": ["It was on one of the audience. The lamp's embarrassed to be seen without it.", ["You", "It's for the theater."], "The lamp dims, nobly. \"Is there a second half?\" it whispers. \"Only there never has been.\""]}[id])
	p.remove(id)


func _sea(_id: String) -> void:
	Sound.play("fizz")
	for r in 4:
		var n := node("wave%d" % r)
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3(1.25, 0.05, 1.25), 0.5 if g.robot == null else 0.01).set_delay(r * 0.25 if g.robot == null else 0.0)
	await g.wait(1.6)
	await g.talk(["You run the iron along the horizon. The sea goes down like a sheet, and says it's worked with worse.", "One of the lamps says \"ooh\"."])


func _whale(_id: String) -> void:
	Sound.play("flutter")
	await g.talk([["The Whale", "I can't. I can't go on. I'm too big for it."], ["You", "Hold still."], ["The Whale", "What are you... no. No! Not under the fin..."]])
	Sound.play("splash", 2.0)
	g.stage.shake = 0.6
	slide(node("whale"), Vector3(26, 5.4, 9.0), 1.4)
	g.cam(Vector3(26, 5, 9), 30.0)
	await g.wait(1.5)
	await g.talk([["The Whale", "HOOOO! Hoo! Oh, that's better. Oh, I can float. I'd forgotten I could float."], "Front row's soaked. They love it."])
	g.cam_back()


const SCENE := [["The sea! I look upon the sea! And I say to it...", ["\"You've been ironed.\"", "\"Mother?\"", "\"Room service.\""], ["The house gasps. A lamp in row C switches itself off with emotion.", "A sob, from the balcony. The balcony's painted on.", "They roar. The sea takes a bow."]],
	["And lo, a whale! O whale, what news of my brother?", ["\"He's fine. He's got a dog.\"", "\"He is the whale.\"", "\"Which brother?\""], ["\"What kind of dog?\" shouts somebody. It brings the scene to life.", "Uproar. Nobody saw it coming, least of all the whale.", "There's a long, terrible, beautiful pause."]]]
const LAST := ["Then there's one thing left to say to you all, and it is...", ["\"Thank you for coming.\"", "\"Checkout is at eleven.\"", "\"These are my pants.\""], ["He says it so quietly that two hundred lamps lean in to get it.", "It's the best line in the play. A draft goes along the front row, and nobody can say why.", "They're on their feet. They don't have feet. They're on them."]]


func _lines(_id: String) -> void:
	_dress(true)
	await g.talk([["Iggy", "Hat. Sword. Mustache. I feel... I feel like a duke who's been washed ashore in a bakery."], ["Iggy", "But I still don't know a single WORD."], ["You", "I'll be in the wings. If you dry, look at me."], ["Iggy", "And you'll know what to say?"], ["You", "No."], ["Iggy", "...That's the kindest thing anybody's ever said to me."]])
	var ig: Person = p.folk["Iggy"]
	await g.walk(ig, Vector3(36, 0, 20.5), 5.0, 0)
	g.put_you(Vector3(52, 0, 19), 270)
	g.cam(ig, 15.0)
	Sound.play("cheer", -8.0)
	for q: Array in SCENE: await _say_it(q, ig)
	ig.pose = "stand"
	await g.talk([["Iggy", "And NOW! The Duke shall..."], "He looks down.", "The pants have worn off. They're not on the floor. They're going up the aisle.", ["Iggy", "Ah. That's me, then. This is where I wake up. It was lovely to have..."]])
	p.glow = 0.24
	g.stage.relight()
	Sound.play("sleep", -4.0, 1.4)
	await g.talk(["Everything goes thin at the edges. You can see the back wall through the whale."])
	_hop = 3.0
	g.cam(Vector3(34, 1, 36), 26.0)
	Sound.play("bonk")
	g.stage.shake = 0.4
	await g.talk(["\"NO!\" shouts a lamp in row C. \"Not again!\"", "\"Eleven thousand times we've seen the pants! We've got babysitters! What happens?\"", ["Iggy", "...You want to know what HAPPENS?"], "Two hundred lamps go on, all at once. It seems to be a yes."])
	p.glow = 0.5
	g.stage.relight()
	g.cam(ig, 13.0)
	after("opera_lines")
	Sound.play("splash", -4.0)
	await g.talk(["The sea, which is a professional, gets up and stands in front of him.", ["The Prompter", "Housekeeping! The pants! I'll keep him under as long as I can!"]])
	g.cam_back()


## Whatever you tell him, he says it, and they've never heard anything like it.
func _say_it(q: Array, ig: Person) -> void:
	var i := await g.ask("Iggy", q[0] + " (He's looking at you.)", q[1])
	ig.pose = "cheer"
	Sound.play("cheer", -10.0, 1.1)
	_hop = 1.6
	await g.talk([["Iggy", (q[1][i] as String).trim_prefix("\"").trim_suffix("\"").to_upper()], q[2][i]])


var _pants: Chase
var _goes := 0
var _hop := 0.0 # how long the house is up for
const HIDE := [Vector3(48.5, 0, 31), Vector3(29, 0, 33), Vector3(56, 0, 42)]


func _run_off() -> void:
	_goes = 0
	_let_go()


func _let_go() -> void:
	_pants = Chase.on(g, "Catch the pants", [HIDE[_goes]], func(_i: int, at_: Vector3) -> Node3D: return add("d_pants", at_.x, at_.z, 0, {}, {"free": true, "s": 1.5}), [], 5.0)


## They get away twice. They know the building.
func _after_them(dt: float) -> bool:
	if _pants == null or not _pants.tick(dt): return false
	_goes += 1
	_hop = 2.0
	Sound.play("cheer", -6.0)
	g.bark(["You've got a leg. The rest of them hasn't noticed.", "They hid behind a lamp. The lamp told.", "Got them! The whole house goes up. Somebody in the balcony faints."][_goes - 1])
	if _goes >= HIDE.size(): return true
	_let_go()
	g.ui.goal("Catch the pants", ["They've still got one leg to run on.", "They're getting tired. So's the zipper."][_goes - 1])
	return false


func _second(_id: String) -> void:
	var ig: Person = p.folk["Iggy"]
	g.put_you(Vector3(42, 0, 19), 270)
	g.cam(ig, 13.0)
	Sound.play("splash", -6.0, 1.3)
	if not s.rounds.on(key): await g.talk(["That's a squirrel, seven stars and a pair of pants. You've only worked here three days."])
	await g.talk(["He gets dressed behind the sea. There's a good deal of splashing."])
	gone("wave0")
	await g.talk([["Iggy", "I've never been this far. What's out here?"], ["You", "Nobody knows. That's why they've still got their coats on."], ["Iggy", "The Duke only comes with the one half. I don't have a second half. There's only me."],
		"In row C, somebody unwraps a sandwich, very, very quietly.", ["The Prompter", "Then give them him, you great goose. And get a light on it!"]])
	_dress(false)
	await g.play(Small.Spot.new({"lines": ["He's taken the hat off.", "He's telling them about the bus he came on.", "He's telling them about his landlady's soup.", "He's doing all the voices. One of them's the soup.", "He's stopped doing voices.", "He's just standing there, and they're all leaning in."]}))
	await g.talk([["Iggy", "...All these years, I thought they came to watch me get it wrong."], ["You", "They came to see how it ends."], ["Iggy", "Well, so did I!"]])
	await _say_it(LAST, ig)


func _yawn(_id: String) -> void:
	await g.wait(1.0)
	Sound.music("")
	g.cam(Vector3(36, 0, 30), 40.0)
	p.glow = 0.34
	g.stage.relight()
	Sound.play("sleep", 2.0, 0.5)
	g.stage.shake = 0.9
	await g.talk(["And in the hush, from underneath the stage, somebody yawns.", "It goes on for a very long time. The curtains lean toward it, and then away.", "It's a kind yawn. It's just the size of it."])
	_nod = 1.0
	_dim()
	await g.talk(["Row by row, all the way to the back, two hundred lamps go dim, and nod, and lean on each other.", ["Iggy", "Well. I've never had THAT notice before."], func() -> void: node("bed").visible = true, ["Iggy", "...(he yawns)... So THAT'S how it ends. Oh, look. There's a bed in it."]])
	p.glow = 0.5
	g.stage.relight()
	Sound.music(p.tune)
	g.cam_back()


## From the front row to the back, and they stay that way: it's late.
func _dim() -> void:
	var rows := {}
	for l: Node3D in lamps: if is_instance_valid(l): rows.get_or_add(int((l.position.z - 30.0) / 4.0), []).append(l)
	var t := p.create_tween()
	for r: int in rows:
		t.tween_callback(func() -> void:
			for l: Node3D in rows[r]:
				if not is_instance_valid(l): continue
				if l is MeshInstance3D: l.set_instance_shader_parameter("flash", Color(0.12, 0.04, 0.16, 0.72))
				for b: Light3D in l.find_children("*", "Light3D", true, false): b.visible = false).set_delay(0.25)


func _bed(_id: String) -> void:
	p.drop("Iggy")
	await tuck(func() -> void: await s.days.out_of(key))
