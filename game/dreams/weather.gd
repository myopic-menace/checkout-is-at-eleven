class_name Weather
extends Dream
## Room 12 again. Aldo's gone shopping for a cloud. The shop's got all the weather there is, and it's in jars.
## Somebody keeps leaving umbrellas out for him, and he keeps walking round them.

var _t := 0.0
var _loose: Chase
var _over: Array = [] # what's got out of the jars, a bit, and is going about over your head
## The aisles: how far down, and what's in them.
const ROWS := [14.0, 26.0, 38.0, 50.0]
const JARS := [Vector2(10, 17.4), Vector2(10, 29.4), Vector2(86, 29.4), Vector2(86, 17.4)] # sun, rain, snow and thunder


func _init() -> void:
	key = "weather"
	room = 12
	guest = "Aldo"
	called = "The Weather Market"


func steps() -> Array:
	return [
		{"id": "aldo", "goal": "Find Aldo", "sub": "He's by the carts. He's glowing. It's the sunburn.", "at": "@Aldo", "do": _aldo},
		{"id": "till", "goal": "Ask at the register", "sub": "Take a number. It's eleven.", "at": "@The Cashier", "do": _till},
		{"id": "jars", "goal": "Get the things on the list", "sub": "One of each. Every aisle's got its own weather.", "at": ["jar0", "jar1", "jar2", "jar3"], "verb": "Take it", "do": _jar},
		{"id": "pay", "goal": "Take them to the register", "sub": "Number eleven. That's still you.", "at": "@The Cashier", "do": _pay},
		{"id": "storm", "goal": "Catch the thunder", "sub": "It's not dangerous. It's only little. It's VERY mad.", "start": _spill, "live": func(dt: float) -> bool: return _loose != null and _loose.tick(dt), "bot": func() -> Vector3: return _loose.nearest() if _loose else you(), "arrow": func() -> Vector3: return (_loose.nearest() if _loose else you()) + Vector3(0, 1.8, 0), "do": _caught},
		{"id": "under", "goal": "Look under the umbrellas", "sub": "They've come out of the shelves with the noise. One of them's dripping.", "at": ["brolly0", "brolly1", "brolly2"], "verb": "Look under it", "do": _under},
		{"id": "brian", "goal": "See what's under the shelf", "sub": "Something's sniffing.", "at": "@The Little Cloud", "do": _brian},
		{"id": "bed", "goal": "Make the bed", "sub": "It's in Homewares. It's under Drizzle.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(96, 64, "4a5a70", 14, "7a80b0", 0.46, {"bg": Color("101f3a"), "sun": Color("ffb480"), "se": 0.8, "rot": Vector3(-26, 62, 0), "sat": 1.14}, "weather", 17.0)
	p.trees = [["pine", {"n": 1}], ["pine", {"n": 0}], ["bush", {}]]
	p.spots = {"in": Vector3(66, 0, 58)}
	p.raise(2, 16, 40, 9, 0.0, Color("c8a060"), 14); p.raise(2, 28, 40, 9, 0.0, Color("3a6a94"), 19); p.raise(54, 28, 40, 9, 0.0, Color("e8ecf8"), 15); p.raise(54, 16, 40, 9, 0.0, Color("4a4068"), 14)
	for i in 4:
		for side in 2:
			var x := 22.0 if side == 0 else 74.0
			var kind: int = [[0, 3], [1, 2], [1, 2], [0, 3]][i][side]
			if i == 3 and side == 1: continue # that's where the doors are
			add("d_aisle", x, ROWS[i], 0, {"w": 38.0, "n": kind}, {"solid": true})
			p.block(Vector3(x, 0, ROWS[i]), Vector3(38, 3, 1.6))
	add("d_till", 62.0, 47.4, 0, {}, {"id": "tillbox", "name": "The register", "solid": true, "look": "Everything costs eleven cents. It adds up to eleven cents."})
	being("The Cashier", 62.6, 45.4, 10, 1.15); p.things["@The Cashier"].reach = 4.0
	who("Aldo", 74.0, 53.0, 20)
	for i in 4: add("d_jar", JARS[i].x, JARS[i].y, 0, {"n": i}, {"id": "jar%d" % i, "name": ["A sunny spell", "A soft rain", "A snow day", "A bit of thunder"][i], "free": true, "s": 1.5})
	for i in 5: add("d_cloud", [12.0, 30.0, 62.0, 84.0, 74.0][i], [30.0, 34.0, 33.0, 33.0, 19.0][i], 0, {"c": ["8a98b8", "8a98b8", "f0f2fa", "f0f2fa", "6a5a90"][i], "face": 0}, {"y": 0.0, "s": 1.7}).position.y = 7.0
	for i in 9: add("d_umbrella", [16.0, 27.0, 36.0, 20.0, 8.0, 49.0, 47.0, 51.0, 80.0][i], [32.0, 30.0, 34.4, 35.0, 34.0, 20.0, 36.0, 52.0, 55.0][i], i * 40, {"c": ["d84a5a", "f0b040", "3a8ab0", "8a5ac0", "e87a9a"][i % 5]}, {"s": 1.2})
	for i in 7: p.mound(57.0 + i * 5.4, 31.0 + (i % 3) * 1.8, 1.8, 0.16, Color("f8faff"), 15)
	for i in 6: add("lamppost", [48, 48, 48, 88, 34, 52][i], [12, 33, 57, 48, 56, 23][i], 0, {}, {"solid": true})
	for i in 4: add("d_jar", 80.0 + i * 1.3, 57.6, 0, {"n": i}, {"s": 0.8, "solid": true})
	add("waitbench", 57.0, 53.6, 0, {}, {"solid": true}); add("icebox", 40.0, 53.4, 0, {}, {"solid": true}); add("icebox", 36.0, 53.4, 0, {}, {"solid": true})
	for i in 3: add("d_umbrella", [52.0, 45.6, 38.0][i], [44.4, 32.4, 44.0][i], i * 50, {"c": ["d84a5a", "f0b040", "8a5ac0"][i]}, {"id": "brolly%d" % i, "name": "An umbrella", "s": 1.5, "free": true})
	for i in 3: node("brolly%d" % i).visible = false
	_out = []
	_put_out(2)
	being("The Little Cloud", 44.0, 45.0, 40, 1.0); node("@The Little Cloud").visible = false
	bed(28.0, 56.0, 0, "6aa8d8", true)
	sock(91.0, 40.6)
	lines = {"@The Little Cloud": [[["The Little Cloud", "I'm working. I'm WORKING. Look at the shade on that."]]], "@Aldo": [[["Aldo", "I'm browsing. Don't let them sell me a heatwave. I've GOT one."]], [["Aldo", "Excuse me. Sorry. ...It's another umbrella."]]], "@The Cashier": [[["The Cashier", "Unexpected drizzle in the bagging area."]], [["The Cashier", "You're not the usual one. We offered the usual one a chair, once. You'd have thought it was on FIRE."]]]}
	fixes = {"@The Cashier": {"vacuum": [["The Cashier", "Excuse me! That's my BACK!"], "You give it back its back."], "iron": [["The Cashier", "Oh, that's lovely, actually. I've gone all cirrus."]]}, "@Aldo": {"spray": [["Aldo", "AHHH. AHHHHH. ...Lemon?"]], "iron": [["Aldo", "Don't come near me with that. I'm ALREADY DONE."]]}}


func after(id: String) -> void:
	match id:
		"weather_till": _put_out(4)
		"weather_jars": _put_out(8)
		"weather_storm": for i in 3: node("brolly%d" % i).visible = true
		"weather_under":
			_put_out(11)
			node("@The Little Cloud").visible = true
		"weather_brian":
			node("bed").visible = true
			var c := node("@The Little Cloud")
			c.visible = true
			c.position = Vector3(73.0, 1.4, 52.0)
			p.things["@The Little Cloud"].at = Vector3(72.2, 0, 53.4)
	if id.begins_with("weather_jars:") and not s.past("weather_pay"):
		var q: Array = [["d_sun", {}, 0.13], ["d_cloud", {"c": "8ab0d0", "face": 0}, 0.36], ["d_cloud", {"c": "f4f8ff", "face": 0}, 0.36], ["d_cloud", {"c": "5a4a88"}, 0.36]][int(id.right(1))]
		var w := add(q[0], you().x if g.you else 0.0, you().z if g.you else 0.0, 45, q[1], {"s": q[2], "free": true})
		w.set_meta("always", true)
		_over.append(w)
	if id == "weather_pay":
		for w: Node3D in _over: w.queue_free()
		_over = []
	if id.begins_with("weather_jars:") or id.begins_with("weather_under:"): gone(id.get_slice(":", 1))


var _out: Array = [] # the umbrellas somebody's left out for him

## There's more of them every time you look. He hasn't looked.
func _put_out(n: int) -> void:
	while _out.size() < n:
		var i := _out.size()
		var a := PI * (0.78 + fmod(i * 0.618, 1.0) * 0.95) # behind him, or nobody would ever see him again
		_out.append(add("d_umbrella", 74.0 + cos(a) * (2.4 + i * 0.42), 53.0 + sin(a) * (2.4 + i * 0.3), i * 70, {"c": ["3a8ab0", "e87a9a", "d84a5a", "f0b040", "8a5ac0"][i % 5]}, {"s": 1.25}))


func tick(dt: float) -> void:
	_t += dt
	g.push = Vector3.ZERO
	for i in _over.size():
		var a := _t * 0.9 + i * TAU / _over.size()
		_over[i].position = you() + Vector3(cos(a) * 0.9, 1.9 + sin(_t * 2.0 + i) * 0.1, sin(a) * 0.9) * (1.0 if _over.size() > 1 else 0.0) + (Vector3(0, 2.0, 0) if _over.size() == 1 else Vector3.ZERO)
	if g.busy > 0 or g.robot: return
	var x := you().x
	var z := you().z
	if z < 15.0 or z > 37.5 or absf(x - 48.0) < 6.0: return
	var side := 0 if x < 48.0 else 1
	if z < 25.5:
		if side == 0: g.boost = 1.25 # it's a nice day for it
		else: # gusts, and they're all going the other way
			var gust := maxf(0.0, sin(_t * 1.4)) * (2.6 if Settings.easy else 3.4)
			g.push = Vector3(-gust, 0, 0)
			if gust > 1.0 and randf() < dt * 1.5: Sound.play("whoosh", -14.0, 0.8)
	elif side == 1: g.boost = 0.72 # snow
	elif randf() < dt * 1.2: Sound.play("splash", -24.0, 1.4)


func _aldo(_id: String) -> void:
	g.cam(Vector3(40, 4, 26), 56.0)
	await g.talk(["Room 12's got a sliding door now. It goes \"shhhk\".", "There's a jar with a drizzle in it. There's one next to it with a breeze. The shelves go on for the length of a town, with no roof, and every lid's on tight."])
	g.cam_back()
	await g.talk([["Aldo", "Do you work here? I'm after a cloud."], ["You", "What sort?"], ["Aldo", "Small. To go over one man. I'm not greedy. I've been out in that sun nine days, and I only came on vacation to stop my wife worrying about me."], ["You", "Is she here?"],
		["Aldo", "She's at home. She's having a lovely time. She's got the fan."], ["Aldo", "They say you can't just buy a cloud. You've got to have the ingredients. I went down one aisle, and I came out in a scarf."], ["Aldo", "And mind the umbrellas. Somebody keeps leaving them open, right where I'm standing. I've had to walk around every one."]])


func _till(_id: String) -> void:
	await g.talk([["The Cashier", "Number eleven! ...Number eleven? ...It's you, sir, madam, there's only you."], ["You", "We'd like a cloud, please. A small one."], ["The Cashier", "Ooh. We don't stock them loose. You need one sunny spell, one soft rain, one snow day, and a bit of thunder for body."],
		["The Cashier", "Sun and rain on the left. Snow and thunder on the right. Do hold on to your hat in Thunder. We've lost several. Hats. And customers."]])
	await _excuse_me()
	await g.talk([["The Cashier", "And if you see who's doing THAT, tell me. Somebody takes one off the shelf, opens it, and leaves it in the way. There's never anybody under it."], ["You", "Do they pay?"], ["The Cashier", "Exact change. It's always wet."]])


## Pop. And he's as polite to it as he'd be to anybody.
func _excuse_me() -> void:
	if g.robot: return
	var f: Person = p.folk["Aldo"]
	_put_out(_out.size() + 1)
	var n: Node3D = _out[-1]
	n.scale = Vector3.ONE * 0.01
	g.cam(f.position + Vector3(-0.6, 0.2, 0), 9.0)
	await g.wait(0.9)
	Sound.play("flutter")
	Sound.play("pop", -6.0, 0.8)
	grow(n, 1.25, 0.3)
	await g.wait(0.7)
	f.face_to(n.position)
	g.bark("\"Excuse me,\" says Aldo, to an umbrella.", f)
	await g.wait(2.2)
	g.ui.quiet()
	g.cam_back()


func _jar(id: String) -> void:
	Sound.play("ding", -6.0, 1.2)
	g.bark({"jar0": "A sunny spell. The lid's not quite on. You've gone warm all down one side.", "jar1": "Soft rain. Somebody's put an umbrella out next to it. There's nobody under that, either. It's got a drip.", "jar2": "One snow day. There's a very small school in there, and it's shut.", "jar3": "A bit of thunder. It's grumbling. It says CONTENTS MAY HAVE OPINIONS."}[id])
	await g.wait(0.4)
	if id == "jar3": await _opinions()


## What you told the thunder, and what it makes of it. It says it back, later on, a word at a time.
const NEAR := [["\"Here. I could carry you.\"", ["In your ARMS?", "...I'm a pound and a half. I say I'm more."], ["\"HERE!\" says the first one. You've got wet knees.", "\"I!\" says another.", "\"COULD!\"", "\"CARRY!\" It said it to a shelf. It's practicing.", "\"...you,\" says the last one, and gets in your pocket."]],
	["\"Stay close. I like company.\"", ["CLOSE? Nobody's ever said CLOSE.", "They say \"it's passing\". They say it to the DOG."], ["\"STAY!\" says the first one. You've got wet knees.", "\"CLOSE!\" says another. It is.", "\"I!\"", "\"LIKE!\" It's got a taste for it now.", "\"...company?\" says the last one, and looks to see if you've gone."]],
	["\"Far enough to wave at.\"", ["WAVE? With a HAND?", "...Which hand?"], ["\"FAR!\" says the first one. You've got wet knees.", "\"ENOUGH!\" says another.", "\"TO!\" It's only got the one word. It's giving it everything.", "\"WAVE!\"", "\"...at,\" says the last one. It waves."]]]
func _opinions() -> void:
	await g.talk(["It won't come off the shelf. It's got hold of the shelf.", ["The Thunder", "NO. I know what you're all like. You COUNT."], ["You", "Count?"],
		["The Thunder", "One Mississippi. Two Mississippi. I say ONE word, and the whole house starts counting. To see how far AWAY I am."], ["The Thunder", "And they're PLEASED, when it's a lot."]])
	var i := await g.ask("The Thunder", "So go on. How far away would YOU like me?", NEAR.map(func(q: Array) -> String: return q[0]))
	G.flags["said_weather"] = i
	await g.talk([["The Thunder", NEAR[i][1][0]], ["The Thunder", NEAR[i][1][1]], "It lets go of the shelf. All the way to the cart, you can hear it going over that, very low."])


func _pay(_id: String) -> void:
	await g.talk(["Beep. Beep. Beep.", ["The Cashier", "And the thunder. Oh, the lid's a bit..."]])
	if g.robot == null:
		for w: Node3D in _over: w.create_tween().tween_property(w, "scale", Vector3.ONE * 0.02, 0.3)
	Sound.play("boom", 0.0, 1.3)
	g.stage.shake = 1.2
	await g.talk(["The lid comes off. It's a very small storm, and then it's five even smaller ones, and they go under the shelves with their collars up.", ["The Cashier", "CLEAN-UP IN ALL AISLES!"]])


func _spill() -> void:
	if _loose and not _loose.left.is_empty() and is_instance_valid(_loose.left[0][0]): return
	_loose = Chase.on(g, "Catch the thunder", [Vector3(48, 0, 44), Vector3(46, 0, 31), Vector3(50, 0, 22), Vector3(30, 0, 45), Vector3(58, 0, 40)],
		func(i: int, at_: Vector3) -> Node3D: return add("d_cloud", at_.x, at_.z, i * 70, {"c": "5a4a88"}, {"s": 0.6}),
		NEAR[int(G.flags.said_weather)][2] if G.flags.has("said_weather") else ["Grr. It fits in a pocket. It's trying to be bigger.", "You've been rained on, but only up to the knee.", "It said \"rumble\". It just SAID it.", "One more. It's hiding behind a roll of receipts.", "All in. The jar's going \"hmph\"."], 4.6)
	_loose.fly = 0.7


func _caught(_id: String) -> void:
	Sound.play("lock")
	if not s.rounds.on(key): await g.talk(["That's a squirrel, seven stars, some pants, a joke, and now a storm. Nobody's ever said anything about a net."])
	await g.talk([["The Cashier", "All in? Lid on? I'll put it all through together, then."]])
	if G.flags.has("said_weather"): await g.talk([["The Thunder", "(all together, to itself) " + ["Here. I could carry you.", "Stay close. I like company.", "Far enough to wave at."][int(G.flags.said_weather)]]])
	await _accordion()
	await g.talk(["That was a noise like somebody sitting on an accordion.", ["The Cashier", "...That's odd. It's out of stock. It says there's one. It says it's been out back since before I started."], "Something sniffs. It isn't the Cashier. You could swear it was an umbrella."])


## Four jars go in at one end. What comes out at the other thinks better of it.
func _accordion() -> void:
	if g.robot: return
	var till := node("tillbox")
	var top := till.position + Vector3(0, 1.25, 0.1)
	g.cam(till.position + Vector3(0.4, 0.8, 0), 7.5)
	await g.wait(0.7)
	for i in 4:
		var n := add("d_jar", top.x - 1.1, top.z, 0, {"n": i}, {"s": 0.6, "free": true})
		n.position = top + Vector3(-1.1, 0, 0)
		var t := n.create_tween()
		t.tween_property(n, "position", top + Vector3(1.1, 0, 0), 0.75)
		t.tween_property(n, "scale", Vector3.ONE * 0.02, 0.12)
		t.tween_callback(n.queue_free)
		Sound.play("ding", -10.0, 0.9 + i * 0.12)
		await g.wait(0.4)
	await g.wait(0.5)
	for i in 3:
		Sound.play("honk", -9.0, 0.5 + i * 0.12)
		var t := till.create_tween()
		t.tween_property(till, "scale", Vector3(1.12, 0.72, 1.1), 0.16)
		t.tween_property(till, "scale", Vector3(0.94, 1.18, 0.96), 0.16)
		t.tween_property(till, "scale", Vector3.ONE, 0.12)
		await t.finished
	var puff := add("d_cloud", top.x + 1.1, top.z, 45, {"c": "f0f4ff", "face": 0}, {"s": 0.1, "free": true})
	puff.position = top + Vector3(1.1, 0.4, 0)
	grow(puff, 0.7, 0.5)
	await g.wait(0.8)
	grow(puff, 0.0, 0.3)
	Sound.play("pop")
	await g.wait(0.6)
	g.cam_back()


## What Thunder's had off people, and then what's been doing the sniffing.
func _under(id: String) -> void:
	var k := so_many("weather_under")
	Sound.play("rustle")
	grow(node(id), 1.9, 0.3)
	await g.wait(0.3)
	await g.talk([["A hat. There's a label in it: \"LOST IN THUNDER. SORRY.\""], ["A customer. He went into Thunder in March. He's fine. He'd like to know what he came in for."],
		["Nobody. But the floor's wet, and there's a small pile of change.", "Something about the size of an armchair says \"oh no\", and goes and stands in Homewares, being a lamp."]][clampi(k, 0, 2)])


func _brian(_id: String) -> void:
	g.cam(node("@The Little Cloud"), 12.0)
	await g.talk(["It's a cloud. It's about as big as an armchair. There's a sticker on it, and the sticker's got another sticker on it, and that one says REDUCED.", ["The Little Cloud", "..."], ["You", "Hello."], ["The Little Cloud", "I'm not really for sale. I'm only on the system."], ["The Little Cloud", "I'm meant to be for picnics. For RUINING them. I can't do it. They look so sad about the sandwiches."],
		["The Little Cloud", "So I put them out an umbrella first. Then I wait till they're under it. Then I could do it, and nobody'd MIND."], ["You", "The umbrellas are YOU?"], ["The Little Cloud", "I've put out eleven for that man. He's walked around every one. He says \"excuse me\" to them."],
		["You", "He's been in the sun for nine days. I think he'd LIKE to be rained on."], ["The Little Cloud", "On PURPOSE?"]])
	var i := await g.ask("The Little Cloud", "What if I'm not the right size?", ["\"You're one man wide.\"", "\"He's not fussy. Look at his shorts.\"", "\"He's been asking for you by name. He just doesn't know it.\""])
	await g.talk([["The Little Cloud", ["I AM one man wide. I've measured. I never knew what it was FOR.", "...Those are very big shorts for somebody who's not fussy.", "What's my name?"][i]]])
	g.cam_back()
	after("weather_brian")
	g.put_you(Vector3(70.8, 0, 54.6), 60.0) # you've brought it over
	Sound.play("chime")
	await g.talk([["Aldo", "Oh. OH. Is that... is it going to stop there?"], ["The Little Cloud", "If that's all right. I did try to do it properly."], "It rains on him. Just on him. It goes \"tsss\".", ["Aldo", "It was YOU? With the umbrellas? All day?"]])
	_lift_off()
	g.cam(Vector3(71, 4, 50), 30.0)
	await g.wait(1.6)
	await g.talk(["Every umbrella in the shop goes up at once. There's a surprising number. They're all around him. They've been all around him for hours.", ["Aldo", "..."], ["Aldo", "She does that. My wife. She holds it over ME, and she gets wet."], ["Aldo", "I don't think I'd ever noticed it was UP."]])
	g.cam_back()
	await g.talk([["Aldo", "I'm going to call you Brian."], ["The Little Cloud", "(thunder, very small, and extremely happy)"]])
	Sound.play("boom", -14.0, 1.8)


## What he's been walking round, from where he can see it.
func _lift_off() -> void:
	if g.robot != null: return
	Sound.play("flutter")
	for i in range(_out.size(), 34): _out.append(add("d_umbrella", 58.0 + (i * 7 % 30), 40.8 + (i * 5 % 21) * 1.0, i * 40, {"c": ["d84a5a", "f0b040", "3a8ab0", "8a5ac0", "e87a9a"][i % 5]}, {"s": 1.25}))
	for i in _out.size():
		var n: Node3D = _out[i]
		var a := i * 2.4
		var wide := 2.4 + sqrt(float(i)) * 1.9
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "position", Vector3(73.0 + cos(a) * wide, 4.4 + (i * 3 % 7) * 0.55 + i * 0.05, 51.0 + sin(a) * wide), 1.6 + (i % 5) * 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(i * 0.03)
		t.tween_property(n, "rotation:y", n.rotation.y + 5.0, 9.0)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
