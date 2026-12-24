class_name Weather
extends Dream
## Room 12 again. Aldo's gone shopping for a cloud. The shop's got all the weather there is, and it's in jars.

var _t := 0.0
var _loose: Chase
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
		{"id": "pay", "goal": "Take them to the register", "at": "@The Cashier", "do": _pay},
		{"id": "storm", "goal": "Catch the thunder", "sub": "It's not dangerous. It's only little. It's VERY cross.", "start": _spill, "live": func(dt: float) -> bool: return _loose != null and _loose.tick(dt), "bot": func() -> Vector3: return _loose.nearest() if _loose else you(), "arrow": func() -> Vector3: return (_loose.nearest() if _loose else you()) + Vector3(0, 1.8, 0), "do": _caught},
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
	add("d_till", 62.0, 47.4, 0, {}, {"id": "tillbox", "name": "The till", "solid": true, "look": "Everything costs eleven cents. It adds up to eleven cents."})
	being("The Cashier", 62.6, 45.4, 10, 1.15); p.things["@The Cashier"].reach = 4.0
	who("Aldo", 74.0, 53.0, 20)
	for i in 4: add("d_jar", JARS[i].x, JARS[i].y, 0, {"n": i}, {"id": "jar%d" % i, "name": ["A sunny spell", "A soft rain", "A snow day", "A bit of thunder"][i], "free": true, "s": 1.5})
	for i in 5: add("d_cloud", [12.0, 30.0, 62.0, 84.0, 74.0][i], [30.0, 34.0, 33.0, 33.0, 19.0][i], 0, {"c": ["8a98b8", "8a98b8", "f0f2fa", "f0f2fa", "6a5a90"][i], "face": 0}, {"y": 0.0, "s": 1.7}).position.y = 7.0
	for i in 9: add("d_umbrella", [16.0, 27.0, 36.0, 20.0, 8.0, 49.0, 47.0, 51.0, 80.0][i], [32.0, 30.0, 34.4, 35.0, 34.0, 20.0, 36.0, 52.0, 55.0][i], i * 40, {"c": ["d84a5a", "f0b040", "3a8ab0", "8a5ac0", "e87a9a"][i % 5]}, {"s": 1.2})
	for i in 7: p.mound(57.0 + i * 5.4, 31.0 + (i % 3) * 1.8, 1.8, 0.16, Color("f8faff"), 15)
	for i in 6: add("lamppost", [48, 48, 48, 88, 34, 52][i], [12, 33, 57, 48, 56, 23][i], 0, {}, {"solid": true})
	for i in 4: add("d_jar", 80.0 + i * 1.3, 57.6, 0, {"n": i}, {"s": 0.8, "solid": true})
	add("waitbench", 57.0, 53.6, 0, {}, {"solid": true}); add("icebox", 40.0, 53.4, 0, {}, {"solid": true}); add("icebox", 36.0, 53.4, 0, {}, {"solid": true})
	being("The Little Cloud", 44.0, 45.0, 40, 1.0); node("@The Little Cloud").visible = false
	bed(28.0, 56.0, 0, "6aa8d8", true)
	sock(91.0, 40.6)
	lines = {"@The Little Cloud": [[["The Little Cloud", "I'm working. I'm WORKING. Look at the shade on that."]]], "@Aldo": [[["Aldo", "I'm browsing. Don't let them sell me a heatwave. I've GOT one."]]], "@The Cashier": [[["The Cashier", "Unexpected drizzle in the bagging area."]]]}
	fixes = {"@The Cashier": {"vacuum": [["The Cashier", "Excuse me! That's my BACK!"], "You give it back its back."], "iron": [["The Cashier", "Oh, that's lovely, actually. I've gone all cirrus."]]}, "@Aldo": {"spray": [["Aldo", "AHHH. AHHHHH. ...Lemon?"]], "iron": [["Aldo", "Don't come near me with that. I'm ALREADY DONE."]]}}


func after(id: String) -> void:
	match id:
		"weather_storm": node("@The Little Cloud").visible = true
		"weather_brian":
			node("bed").visible = true
			var c := node("@The Little Cloud")
			c.visible = true
			c.position = Vector3(73.0, 1.4, 52.0)
			p.things["@The Little Cloud"].at = Vector3(72.2, 0, 53.4)
	if id.begins_with("weather_jars:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	g.push = Vector3.ZERO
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
	await g.talk(["Room 12's got a sliding door now. It goes \"shhhk\".", "It's a shop. It's the length of a town, and there's no roof on it, and every shelf has got weather in it, in jars, with the lids on tight."])
	g.cam_back()
	await g.talk([["Aldo", "Oh, thank goodness. Staff. I'm after a cloud."], ["You", "What sort?"], ["Aldo", "Small. To go over one man. I'm not greedy. I've been out in that sun nine days, and I only came on vacation to stop my wife worrying about me."], ["You", "Is she here?"],
		["Aldo", "She's at home. She's having a lovely time. She's got the fan."], ["Aldo", "They say you can't just buy a cloud. You've got to have the ingredients. I went down one aisle, and I came out in a scarf."]])


func _till(_id: String) -> void:
	await g.talk([["The Cashier", "Number eleven! ...Number eleven? ...It's you, sir, madam, there's only you."], ["You", "We'd like a cloud, please. A small one."], ["The Cashier", "Ooh. We don't stock them loose. You need one sunny spell, one soft rain, one snow day, and a bit of thunder for body."],
		["The Cashier", "Sun and rain on the left. Snow and thunder on the right. Do hold on to your hat in Thunder. We've lost several. Hats. And customers. They come back."]])


func _jar(id: String) -> void:
	Sound.play("ding", -6.0, 1.2)
	g.bark({"jar0": "A sunny spell. Best before Thursday.", "jar1": "Soft rain. It says to shake it, and then it says sorry.", "jar2": "One snow day. There's a very small school in there, and it's shut.", "jar3": "A bit of thunder. It's grumbling. It says CONTENTS MAY HAVE OPINIONS."}[id])
	await g.wait(0.4)


func _pay(_id: String) -> void:
	await g.talk(["Beep. Beep. Beep.", ["The Cashier", "And the thunder. Oh, the lid's a bit..."]])
	Sound.play("boom", 0.0, 1.3)
	g.stage.shake = 1.2
	await g.talk(["The lid comes off. It's a very small storm, and then it's five even smaller ones, and they go under the shelves with their collars up.", ["The Cashier", "CLEAN-UP IN ALL AISLES!"]])


func _spill() -> void:
	if _loose and not _loose.left.is_empty() and is_instance_valid(_loose.left[0][0]): return
	_loose = Chase.on(g, "Catch the thunder", [Vector3(48, 0, 44), Vector3(46, 0, 31), Vector3(50, 0, 22), Vector3(30, 0, 45), Vector3(58, 0, 40)],
		func(i: int, at_: Vector3) -> Node3D: return add("d_cloud", at_.x, at_.z, i * 70, {"c": "5a4a88"}, {"s": 0.6}),
		["Grr. It fits in a pocket. It's trying to be bigger.", "You've been rained on, but only up to the knee.", "It said \"rumble\". It just SAID it.", "One more. It's hiding behind a roll of receipts.", "All in. The jar's going \"hmph\"."], 4.6)
	_loose.fly = 0.7


func _caught(_id: String) -> void:
	Sound.play("lock")
	await g.talk([["The Cashier", "All in? Lid on? I'll put it all through together, then."], "It goes along the belt. It goes through a little curtain. There's a noise like somebody sitting on an accordion.", ["The Cashier", "...That's odd. It's out of stock. It says there's one. It says it's been out the back since before I started."], "Something sniffs. It's under Homewares."])


func _brian(_id: String) -> void:
	g.cam(node("@The Little Cloud"), 12.0)
	await g.talk(["It's a cloud. It's about as big as an armchair. There's a sticker on it, and the sticker's got another sticker on it, and that one says REDUCED.", ["The Little Cloud", "..."], ["You", "Hello."], ["The Little Cloud", "I'm not really for sale. I'm only on the system."], ["The Little Cloud", "I'm meant to be for picnics. For RUINING them. I can't do it. They look so sad about the sandwiches."],
		["You", "There's a man over there who's been in the sun for nine days."], ["The Little Cloud", "On PURPOSE?"], ["You", "He'd like somebody over him."]])
	var i := await g.ask("The Little Cloud", "What if I'm not the right size?", ["\"You're one man wide.\"", "\"He's not fussy. Look at his shorts.\"", "\"He's been asking for you by name. He just doesn't know it.\""])
	await g.talk([["The Little Cloud", ["I AM one man wide. I've measured. I never knew what it was FOR.", "...Those are very big shorts for somebody who's not fussy.", "What's my name?"][i]]])
	g.cam_back()
	after("weather_brian")
	Sound.play("chime")
	await g.talk([["Aldo", "Oh. OH. Is that... is it going to stop there?"], ["The Little Cloud", "If that's all right."], "It rains on him. Just on him. It goes \"tsss\".", ["Aldo", "..."], ["Aldo", "She always holds the umbrella over me, you know. My wife. She holds it over ME, and she gets wet."], ["Aldo", "I never said. I should call her up and say."], ["Aldo", "I'm going to call you Brian."], ["The Little Cloud", "(thunder, very small, and extremely happy)"]])
	Sound.play("boom", -14.0, 1.8)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
