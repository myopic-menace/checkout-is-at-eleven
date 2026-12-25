class_name Tide
extends Dream
## Room 4. Leon laid a table for everybody he's ever swum past. Then the sea went out.

var _t := 0.0
var _in := 0.0 # how far the sea's come back
const FAR := 118.0


func _init() -> void:
	key = "tide"
	room = 4
	guest = "Leon"
	far_off = ["Leon"] # you're racing back to him
	called = "Low Tide"


func steps() -> Array:
	return [
		{"id": "leon", "goal": "Find Leon", "sub": "He'll be by the water. There isn't any water.", "at": "@Leon", "do": _leon},
		{"id": "boats", "goal": "Open the paper boats", "sub": "The tide left them behind. They're folded out of letters.", "at": ["boat0", "boat1", "boat2"], "verb": "Unfold it", "do": _boat},
		{"id": "cloth", "goal": "Iron the waves out of the tablecloth", "sub": "Company's coming.", "at": ["wave0", "wave1", "wave2"], "tool": "iron", "do": _press, "no": {"vacuum": "It took a fork. It's given it back.", "spray": "It's a sea already. That's the trouble with it.", "duster": "Now it's a wave with a tickle in it."}},
		{"id": "whale", "goal": "Ask The Whale where the sea went", "sub": "She's the tail at the far end.", "at": "@The Whale", "do": _whale},
		{"id": "damp", "goal": "Get The Whale moving", "sub": "She's dried out. She'd never have mentioned it.", "at": "@The Whale", "tool": "spray", "do": _damp, "no": {"vacuum": "She's a whale. You're an optimist.", "iron": "She says that's lovely on her back, but it's made her drier.", "duster": "She laughed so low that only your teeth heard it."}},
		{"id": "race", "goal": "Beat the tide back to Leon", "sub": "Along the table! Run!", "start": _coming, "live": _race, "bot": func() -> Vector3: return at("@Leon"), "arrow": func() -> Vector3: return at("@Leon") + Vector3(0, 2.4, 0), "do": _home},
		{"id": "bed", "goal": "Make the bed", "sub": "It's floated.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(108, 60, "a88a68", 12, "6a7ab0", 0.5, {"bg": Color("123048"), "sun": Color("ffa860"), "se": 1.0, "rot": Vector3(-22, 66, 0), "sat": 1.1}, "tide", 18.0)
	p.beyond = false
	p.low = -3.0
	p.cliff = Color("6a5648")
	p.spots = {"in": Vector3(99, 0, 46)}
	for q: Array in [[6, 45, 7, 5], [43, 9, 10, 4], [66, 49, 9, 5], [76, 8, 10, 4], [38, 41, 6, 3], [92, 17, 6, 4], [36, 55, 12, 4], [96, 57, 8, 3], [60, 16, 5, 2.4], [52, 45, 4, 2.4]]: pond(q[0], q[1], q[2], q[3], "3a78a0")
	for i in 26: add(["d_coral", "d_coral", "reeds", "d_bubbles"][i % 4], 3.0 + fmod(i * 37.3, 101.0), [5.0, 35.0, 44.0, 52.0, 17.0, 57.0][i % 6] + fmod(i * 1.7, 3.0), i * 40, {"c": ["ff7a8a", "ffb05a", "c87ae0"][i % 3]}, {"s": 0.8 + (i % 4) * 0.3})
	for i in 9:
		add("d_feast", 24 + i * 8.0, 26, 0, {"n": i}, {"solid": true})
		for k in 4:
			for z: float in [-1.0, 1.0]: add("d_dinerchair", 21 + i * 8.0 + k * 2.0, 26 + z * 1.95, 0 if z < 0 else 180, {}, {})
	add("d_bigchair", 13.0, 26, 90, {}, {"id": "bigchair", "name": "A bigger chair", "solid": true}); p.things["bigchair"].reach = 6.0
	being("The Whale", 13, 9, 45, 1.0)
	p.block(Vector3(13, 0, 9), Vector3(6, 4, 6))
	p.things["@The Whale"].reach = 8.5
	p.things["@The Whale"].fix = true
	who("Leon", 92, 32, 60)
	for i in 3:
		add("d_paperboat", [80, 52, 34][i], [38, 36, 17][i], [20, 70, 40][i], {}, {"id": "boat%d" % i, "name": "A paper boat", "s": 1.9, "solid": true}); p.things["boat%d" % i].reach = 3.4
		add("d_fold", [76, 52, 28][i], 26, 0, {"w": 4.0}, {"id": "wave%d" % i, "name": "The tablecloth", "y": 0.95, "s": 0.62, "fix": true, "free": true, "look": ["It's still got a wave in it. You can hear it.", "This one's got a spoon in it. It's surfing.", "This one's only a ripple. It'd like to be left. It can't be left."][i]}); p.things["wave%d" % i].reach = 3.4
	add("d_plughole", 26, 46, 0); add("d_plug", 5.4, 18.4, 30, {}, {"id": "plug", "name": "A plug", "s": 1.2, "free": true}); p.things["plug"].reach = 3.6
	for i in 16: add("d_weedrock", [6, 18, 40, 47, 58, 82, 90, 102, 104, 70, 96, 62, 44, 30, 4, 78][i], [34, 36, 42, 15, 41, 52, 9, 38, 24, 16, 55, 54, 49, 9, 52, 13][i], i * 50, {"n": i}, {"s": 1.0 + (i % 3) * 0.35, "solid": true})
	for i in 5: add("d_lampwave", [98, 88, 64, 40, 100][i], [36, 44, 34, 34, 18][i], 0, {"c": "ffce80"}, {"s": 1.5, "solid": true})
	add("d_boat", 82, 45, 200, {"c": "6a4a34"}, {"id": "bed", "name": "The bed", "s": 1.3, "free": true}); p.things["bed"].reach = 3.4
	node("bed").visible = false
	add("d_sea", 0, 0, 0, {"w": 130.0, "d": 76.0}, {"id": "sea", "name": "The sea", "free": true})
	node("sea").position = Vector3(-6, -0.3, -8)
	for i in 14: add("d_paperboat", 12 + i * 7.0, [18, 33, 14, 38, 20][i % 5], i * 47, {}, {"id": "guest%d" % i, "name": "Company", "s": 1.1, "free": true}).visible = false
	add("d_whale", 48, -3, 20, {"c": "4a6a98"}, {"y": 6.0, "s": 1.4}); add("d_card", 66, 8, 10, {"c": "ff9a6a", "g": 0.5, "y": 5.0, "s": 2.0}); add("d_card", 90, 3, 10, {"c": "ffd06a", "g": 0.5, "y": 6.0, "s": 2.4})
	sock(104.0, 55.4)
	lines = {"@Leon": [[["Leon", "I keep hearing it. Then it's just me, breathing out."]]], "@The Whale": [[["The Whale", "Good. Evening."], "It takes her a minute and a half."]],
		"bigchair": [["The place card says 11. You'd want a ladder, and a packed lunch, to sit in the chair. It's been dusted.", ["You", "Who's this one for, Leon?"], ["Leon", "I don't know. I counted the chairs twice. I never laid that one."]], ["Whoever it is, they're late. The napkin's been folded into a small, worried swan."]],
		"plug": ["It's a bath plug. You'd get a picnic on it. The chain goes up, and up, and it's around somebody's tail."]}
	fixes = {"@Leon": {"duster": [["Leon", "Is there sand on me? There's sand on me. Thank you."]], "spray": [["Leon", "Ahh. That's the wettest I've been all night."]]}}
	_in = 0.0


func after(id: String) -> void:
	match id:
		"tide_damp":
			node("plug").position = Vector3(26, -0.6, 46)
			p.things["plug"].at = Vector3(26, 0, 46)
		"tide_race":
			_in = FAR
			node("bed").visible = true
			for i in 14: node("guest%d" % i).visible = true
	if id.begins_with("tide_boats:"): gone(id.get_slice(":", 1))
	if id.begins_with("tide_cloth:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	var n := node("sea")
	if n: n.position = Vector3(_in - 6.0, lerpf(-0.3, 0.32, clampf(_in / 20.0, 0, 1)) + sin(_t * 0.9) * 0.05, -8)
	if _in > 10.0:
		for i in 14:
			var b := node("guest%d" % i)
			if b and b.visible: b.position.y = 0.36 + sin(_t * 1.3 + i) * 0.1
		if node("bed"): node("bed").position.y = 0.2 + sin(_t) * 0.08


func _leon(_id: String) -> void:
	g.cam(Vector3(40, 3, 24), 44.0)
	await g.talk(["Room 4 has a bath mat and no bath. Tonight it's got a coast.", "There's a table. It starts at your feet, and it goes to where the sun is."])
	g.cam_back()
	await g.talk([["Leon", "Mind the wet sand. No. That's the thing. It isn't."], ["Leon", "I did forty laps of the sea, and I touched the far side, and when I turned around it had GONE."], ["You", "Who's the table for?"],
		["Leon", "Everybody I ever swam past. There's a lot. I thought I'd have them all to supper and say sorry for the splashing."], ["Leon", "It's laid for two hundred and eighty-eight. Nobody's come."], ["You", "Did they write back?"], ["Leon", "I don't know. I was doing laps."], "There are three paper boats on the sand. They're made of letters. Nobody's unfolded them."])


func _boat(id: String) -> void:
	Sound.play("paper")
	await g.talk({"boat0": ["\"Dear Leon. Lane 4 here. You passed me every Tuesday for six years. I'd LOVE to come. What does your face look like?\""],
		"boat1": ["\"Mr. Leon, sir. We are the Minnows, ages six to eight. You said 'well done' to us once, without stopping. We have been telling people. YES PLEASE. Is there dessert?\""],
		"boat2": ["\"Leon. You won't remember me. We were both holding the wall. You nearly said something. So did I. I'll be there. I'll come by sea.\""]}[id])
	if ["boat0", "boat1", "boat2"].filter(func(q: String) -> bool: return G.did("tide_boats:" + q)).size() == 2:
		await g.talk([["Leon", "(a long way off) WHAT DO THEY SAY?"], ["You", "They all say YES!"], ["Leon", "..."], ["Leon", "ALL of them?"], ["Leon", "Oh no. The state of that tablecloth."]])


func _press(id: String) -> void:
	Sound.play("fizz")
	g.bark(["It broke, very politely, on the butter dish.", "That was a small one. It's gone to be a napkin.", "Flat calm."][clampi(so_many("tide_cloth"), 0, 2)])
	await g.wait(0.5)
	if so_many("tide_cloth") == 0 and not s.rounds.on(key): await g.talk(["Iggy's was a sheet that thought it was a sea. This is a sea that thinks it's a sheet. It all comes out the same on Medium."])


## Up goes the tail, down it comes, and the plug goes the long way over.
func _flick() -> void:
	var plug := node("plug")
	var to := Vector3(26, -0.6, 46)
	if g.robot:
		plug.position = to
		return
	var tail := node("@The Whale")
	var y := tail.position.y
	plug.set_meta("always", true)
	var t := tail.create_tween()
	t.tween_property(tail, "position:y", y - 1.2, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(tail, "position:y", y + 3.4, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(tail, "position:y", y, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await g.wait(0.6)
	Sound.play("whoosh", 0.0, 0.6)
	g.cam(plug, 34.0)
	var from := plug.position
	var turn := plug.rotation
	var f := plug.create_tween()
	f.tween_method(func(k: float) -> void:
		plug.position = from.lerp(to, k) + Vector3(0, sin(k * PI) * 13.0, 0)
		plug.rotation = turn + Vector3(k * TAU * 2.0, 0, 0), 0.0, 1.0, 2.1)
	await f.finished
	plug.rotation = turn


func _whale(_id: String) -> void:
	Sound.play("whale")
	g.cam(Vector3(16, 8, 11), 34.0)
	await g.talk([["The Whale", "Hello."], ["The Whale", "I came. For supper."], ["The Whale", "I was. Early."], ["You", "There's a chain around your tail."], ["The Whale", "Yes. I came. In a hurry. I caught it. On the way past."], ["You", "That's the PLUG. You pulled out the SEA."],
		["The Whale", "I did. Wonder."], ["The Whale", "And then. I was the only one here. And everybody. Was looking. At where I'd sat."], ["The Whale", "So I have been. Holding very still."], ["You", "How long?"], ["The Whale", "Since Thursday."]])
	var i := await g.ask("You", "(She's going pink. There's a great deal of her to go pink.)", ["\"Everybody's done it.\"", "\"Did anybody say anything?\"", "\"Did you bring a dish?\""])
	G.flags["said_tide"] = i
	await g.talk([[["The Whale", "Everybody. Has pulled out. The sea?"], ["You", "...A bath. Once."], ["The Whale", "Oh. That does. Help."]], [["The Whale", "No. They had. Binoculars."]], [["The Whale", "I brought. A salad."], ["The Whale", "It was. In the sea."]]][i])
	g.cam_back()
	await g.talk(["She's dry as a sofa. You couldn't shift her with a tractor."])


func _damp(_id: String) -> void:
	Sound.play("splash")
	await g.talk(["You give her a squirt. It's one squirt, and she's a whale, but it's the thought."])
	g.stage.shake = 1.0
	Sound.play("whale", 0.0, 1.2)
	g.cam(Vector3(16, 9, 12), 38.0)
	await g.talk([["The Whale", "Oh. That's nice. Oh. That's. OH."], "The tail goes up, and the chain goes with it."])
	await _flick()
	Sound.play("boom")
	g.stage.shake = 0.7
	await g.wait(0.7)
	await g.talk(["Glug.", "That was four tons of bath plug. It's gone in exactly where a plug goes."])
	g.cam_back()
	await g.talk([ "A long way off, all along the edge of everything, something goes shhhhhhhh.", ["The Whale", "I would. Run."]])


func _coming() -> void:
	_in = maxf(_in, 0.1)
	Sound.play("whoosh")


func _race(dt: float) -> bool:
	var quick := Settings.by(6.4, 7.5)
	_in = minf(FAR, _in + dt * (quick if g.robot == null else 30.0))
	var wet := _in - 7.0 > you().x
	g.boost = 0.8 if wet else 1.35
	if wet and not _soaked:
		_soaked = true
		Sound.play("splash")
		g.bark("It's got my socks!")
	if _in < FAR and randf() < dt * 0.4: Sound.play("splash", -14.0, 0.6)
	return you().distance_to(at("@Leon")) < 3.2

var _soaked := false


func _home(_id: String) -> void:
	s.town.fed(true)
	Sound.play("whoosh")
	var dry := not _soaked
	_in = maxf(_in, 60.0)
	var t := g.create_tween()
	t.tween_property(self, "_in", FAR, 1.6 if g.robot == null else 0.01)
	g.cam(Vector3(58, 2, 26), 50.0)
	node("bed").visible = true
	for i in 14:
		node("guest%d" % i).visible = true
		node("guest%d" % i).scale = Vector3.ONE * 0.01
		grow(node("guest%d" % i), 1.1, 0.6 + i * 0.12)
	await g.talk(["You're %s. Behind you the sea comes in like somebody pulling up a sheet." % ("bone dry, by about a shoe" if dry else "soaked to the knee, and so is he"), "And on it, all the way back to the sunset, there are little paper boats with a candle in each.", ["Leon", "That's lane 4! Look! LOOK AT HIS FACE! He's got such a nice FACE!"]])
	g.cam_back()
	await g.talk([["Leon", "I thought if I stopped, I'd sink."], ["You", "And?"], ["Leon", "It's up to my shins. It's warm. There's a child asking me about dessert."], ["The Whale", "Is this seat. Taken?"], "It is now. It's all of them.", ["Leon", "I'm going to stay at the wall a while. I'm going to say hello to everybody. In order."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
