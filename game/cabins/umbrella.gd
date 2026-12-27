class_name StayUmbrella
extends Cabin
## Cabin C, on alternate stays. It's an umbrella, and it's never been wet. It's raining. It's raining up.

const PUDDLES := [Vector2(20, 18), Vector2(33, 26), Vector2(46, 17), Vector2(58, 29), Vector2(27, 38), Vector2(42, 40), Vector2(63, 43), Vector2(16, 32), Vector2(52, 48)]
const TOWELS := [Vector2(14, 22), Vector2(48, 10), Vector2(68, 34)]
var _t := 0.0
var _drops: Array = []
var _falls: Chase
var _wet := 0.0


func _init() -> void:
	key = "umbrella"
	guest = "The Umbrella"
	titles = ["It's Raining Up", "Lost and found", "Open", "It's Raining Up, again"]
	stand = [77.0, 56.0, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find The Umbrella", "sub": "It's under a table. The table's under an awning.", "at": "@The Umbrella", "do": _hello},
		{"id": "towels", "goal": "Fetch three dry towels", "sub": "Mind the puddles. They go off.", "at": ["towel0", "towel1", "towel2"], "verb": "Take it", "do": _towel},
		{"id": "wrap", "goal": "Take them to The Umbrella", "at": "@The Umbrella", "do": _wrap}], [
		{"id": "hello1", "goal": "See how The Umbrella is", "at": "@The Umbrella", "do": _hello1},
		{"id": "owners", "goal": "See who's come for it", "sub": "Three of them. Every one says it's theirs.", "at": ["@The Sofa", "@The Clerk", "@A Drop"], "do": _owner},
		{"id": "say", "goal": "Tell The Umbrella", "at": "@The Umbrella", "do": _say}], [
		{"id": "hello2", "goal": "See how The Umbrella is", "at": "@The Umbrella", "do": _hello2},
		{"id": "drops", "goal": "Catch six drops", "sub": "They're not falling. They've been putting it off.", "start": _loose, "live": func(dt: float) -> bool: return _falls != null and _falls.tick(dt), "bot": func() -> Vector3: return _falls.nearest() if _falls else you(), "arrow": func() -> Vector3: return (_falls.nearest() if _falls else you()) + Vector3(0, 2.0, 0), "do": _caught},
		{"id": "open", "goal": "Stand under The Umbrella", "sub": "It says it's ready. It says it with its eyes shut.", "at": "@The Umbrella", "verb": "Hold the handle", "do": _open}], []][ch]


func build() -> void:
	dreamland(78, 58, "4a4a68", 14, "7a80b8", 0.42, {"bg": Color("10142e"), "sun": Color("a0b0ff"), "se": 0.45, "rot": Vector3(-44, 20, 0), "sat": 1.1}, "weather", 16.0)
	p.spots = {"in": Vector3(38, 0, 52)}
	for q: Vector2 in PUDDLES:
		add("m_puddle", q.x, q.y, q.x * 20, {}, {"s": 1.25})
	for i in 8: add("m_hutch", 6.0 + i * 9.6, 5.6, 0, {"n": i}, {"solid": true, "s": 1.4})
	for i in 7: add("d_umbrella", [10.0, 24.0, 38.0, 56.0, 70.0, 72.0, 8.0][i], [44.0, 11.0, 32.0, 12.0, 20.0, 52.0, 14.0][i], i * 50, {"c": ["f0b040", "3a8ab0", "8a5ac0"][i % 3]}, {"solid": true})
	for i in 7: add("lamppost", [12, 30, 48, 66, 68, 10, 38][i], [28, 14, 24, 16, 48, 50, 45][i], 0, {}, {"solid": true})
	add("table", 26.0, 48.0, 0, {}, {"solid": true}); add("m_parasol", 26.0, 48.0, 0, {"c": "3a7a8a"}, {"solid": true, "s": 1.3})
	me("The Umbrella", 27.0, 49.2, 45, 1.3, {"n": 0})
	if ch == 0:
		for i in 3: add("d_basket", TOWELS[i].x, TOWELS[i].y, i * 40, {}, {"id": "towel%d" % i, "name": "A dry towel", "free": true, "s": 0.8})
	if ch == 1:
		me("The Sofa", 40.0, 22.0, 30, 1.3, {"c": "8a5ac0"})
		me("The Clerk", 56.0, 38.0, 20, 1.2, {})
		me("A Drop", 16.0, 26.0, 45, 1.4, {"c": "8ae0ff", "face": 1})
	_drops = []
	for i in 46: _drops.append(add("m_drop", 3.0 + fmod(i * 21.7, 72.0), 3.0 + fmod(i * 13.3, 52.0), 0, {"c": "9ad8ff"}, {"s": 0.6}))
	bed(62.0, 24.0, 0, "c03a5a")
	_wet = 0.0
	lines = {"@The Umbrella": [[["The Umbrella", "Is it still doing it? Don't tell me. Tell me."]]], "@A Drop": [[["A Drop", "I'm not crying. I'm just this shape."]]]}
	fixes = {"@The Umbrella": {"iron": [["The Umbrella", "Oh, that's nice. Do the pleat."]], "spray": [["The Umbrella", "Aaaah! ...Was that it? Was that the whole of it?"]]}}


func put_right(id: String) -> void:
	if id.begins_with("towels:"): gone(id.get_slice(":", 1))
	if id == "wrap": me("The Umbrella", 27.0, 49.2, 45, 1.3, {"n": 0, "wrap": 1})
	if id == "open": me("The Umbrella", 44.0, 30.0, 45, 1.5, {"n": 1})


func tick(dt: float) -> void:
	_t += dt
	for i in _drops.size(): # up it goes
		var n: Node3D = _drops[i]
		if is_instance_valid(n): n.position.y = fmod(_t * (2.4 + i % 3) + i * 0.83, 9.0)
	_wet = maxf(0.0, _wet - dt)
	if g.busy > 0 or g.robot or ch != 0: return
	for i in PUDDLES.size(): # and every so often, all at once
		var k := fmod(_t + i * 1.3, 3.6)
		var q: Vector2 = PUDDLES[i]
		var d := flat(you()) - Vector3(q.x, 0, q.y)
		if k < dt and d.length() < 16.0:
			Sound.play("splash", -16.0, 1.4)
			for j in 5:
				var n: Node3D = _drops[(i * 5 + j) % _drops.size()]
				if is_instance_valid(n): n.position = Vector3(q.x + sin(j * 1.3) * 1.2, 0, q.y + cos(j * 1.3) * 1.2)
		if k < 0.5 and d.length() < 2.4 and _wet <= 0.0:
			_wet = 1.4
			Sound.play("splash", 0.0, 0.9)
			g.bark(["Right up the pants leg.", "It's gone up my sleeve. It went past my sleeve.", "I'm wet from the knees up. That's never happened.", "It says sorry. It says it wasn't looking down."][randi() % 4])
			g.leap(you() + (d.normalized() if d.length() > 0.1 else Vector3(1, 0, 0)) * 3.4, 2.4, 0.6)
			return


func _hello(_id: String) -> void:
	g.cam(Vector3(42, 4, 26), 32.0)
	await g.talk(["It's raining. It's raining out of the puddles, and it's going up."])
	g.cam_back()
	await g.talk([["The Umbrella", "Shut the door! You're letting it out!"], ["You", "You're an umbrella."], ["The Umbrella", "I'm a new umbrella."], ["You", "How new?"], ["The Umbrella", "Forty-one years. I've still got my label."], ["The Umbrella", "I've been in a stand. By a door. It was lovely. And whenever it rained, they'd look at me, and they'd look at the sky, and they'd say \"ooh, no, that's a good one\"."],
		["The Umbrella", "And now I'm out in it. It could go off at any minute. Is there a towel?"]])


func _towel(id: String) -> void:
	Sound.play("rustle")
	g.bark({"towel0": "Bone dry. It's proud of it.", "towel1": "This one's been ironed. It knows.", "towel2": "Fluffy. It's never dried anything. They'll get on."}[id])
	put_right("towels:" + id)
	await g.wait(0.4)


func _wrap(_id: String) -> void:
	Sound.play("rustle")
	put_right("wrap")
	await g.talk(["You tuck them in all around. It looks like a very worried dessert.", ["The Umbrella", "That's better. That's much better. I could stay like this forever."], ["The Umbrella", "..."], ["The Umbrella", "What's it like?"], ["You", "What?"], ["The Umbrella", "Wet. Everybody goes on about it."]])
	var i := await g.ask("The Umbrella", "Is it awful?", ["\"It's just cold, and then it's funny.\"", "\"It's what you're for.\"", "\"I got it up my sleeve. I'm all right.\""])
	await g.talk([["The Umbrella", ["Funny? Nobody said it was funny.", "I know. I know it is. That's what's so frightening.", "It was up your sleeve? And you came back?"][i]], ["The Umbrella", "I'm not saying I will. I'm saying, one corner. One day. In a drizzle."]])


func _hello1(_id: String) -> void:
	await g.talk([["The Umbrella", "I put a corner out! On Thursday! It got spat on! I screamed the place down!"], ["You", "That's wonderful."], ["The Umbrella", "Only now there's people. They saw the corner. They say they've lost an umbrella, and it's me."], ["The Umbrella", "Forty-one years and nobody's lost me once, and now there's three of them. Would you find out? I can't go. They're all standing in it."]])


func _owner(id: String) -> void:
	match id:
		"@The Sofa": await g.talk([["The Sofa", "It's mine. I had it down the back. I've got six down there, and a man called Keith."], ["You", "Would you use it?"], ["The Sofa", "Use it? No, no. I'd have it."]])
		"@The Clerk": await g.talk([["The Clerk", "Umbrella, one, red, unopened. I have a form."], ["You", "What happens to it if it's yours?"], ["The Clerk", "It goes on a shelf. Between a glove and another glove. It'd be perfectly safe. Nothing's ever happened to anything on that shelf."]])
		_: await g.talk([["A Drop", "I don't own it. I've never owned anything. I'm a drop."], ["You", "Then why have you come?"], ["A Drop", "I was going to land on it. It was my turn. I was on my way down, and I saw it, all rolled up, and it was shaking."], ["A Drop", "So I turned around. And everybody else turned around behind me."],
			["You", "That's why it's raining up?"], ["A Drop", "It seemed rude not to."]])


func _say(_id: String) -> void:
	await g.talk([["The Umbrella", "Well? Whose am I?"]])
	var i := await g.ask("The Umbrella", "Who should I go with?", ["\"The Sofa would have you.\"", "\"The Clerk would keep you safe.\"", "\"There's a drop out there who turned back.\""])
	await g.talk([["The Umbrella", ["Have me. Like a cold.", "I've been safe. I've got forty-one years of it. It's in the label.", "...For me?"][i]]])
	if i < 2: await g.talk([["You", "There was one more. It was only a drop. It was going to land on you, and it saw you were scared, so it went back up."]])
	await g.talk([["The Umbrella", "They're all going the wrong way because of me?"], ["The Umbrella", "Where are they all going to go?"], "You both look up. It's getting quite crowded."])


func _hello2(_id: String) -> void:
	await g.talk([["The Umbrella", "There's a lake up there. I've been watching it. There's a boat on it."], ["The Umbrella", "They can't stay up there forever. They must be so tired. I've made up my mind. I've made it up four times."], ["The Umbrella", "Ask them if they'd like to come down. Not all of them. Some small ones."]])


func _loose() -> void:
	if _falls and not _falls.left.is_empty() and is_instance_valid(_falls.left[0][0]): return
	_falls = Chase.on(g, "Catch six drops", [Vector3(38, 0, 36), Vector3(22, 0, 28), Vector3(54, 0, 22), Vector3(66, 0, 40), Vector3(34, 0, 12), Vector3(46, 0, 48)],
		func(i: int, at_: Vector3) -> Node3D: return add("m_drop", at_.x, at_.z, i * 50, {"c": ["8ae0ff", "a0c0ff", "90f0e0"][i % 3], "face": 1}, {"s": 1.2}),
		["Down you come. Gently.", "It says is she sure.", "It's holding your thumb.", "It wants to know if there are cookies after.", "This one's never landed before either.", "Six. They've all gone very quiet."], 3.8)
	_falls.fly = 0.8


func _caught(_id: String) -> void:
	await g.talk([["A Drop", "Is she ready? She doesn't have to. We can go around again."], ["A Drop", "We've been around four hundred million times. We don't mind."]])


func _open(_id: String) -> void:
	await g.talk([["The Umbrella", "Don't let go of the handle."], ["You", "I won't."], ["The Umbrella", "On three. One. Two."]])
	Sound.play("whoosh", 0.0, 1.2)
	Sound.play("pop", 0.0, 0.7)
	put_right("open")
	g.put_you(Vector3(44.6, 0, 30.8), 45.0)
	g.cam(Vector3(44, 1, 30), 13.0)
	await g.wait(0.8)
	await g.talk(["FWUMP.", "It's enormous. There's a pattern on the inside. Forty-one years, and nobody's ever seen it. It's stars.", ["The Umbrella", "Am I doing it? Is this it?"], ["You", "This is it."], "And the first drop lands."])
	Sound.play("tick", 0.0, 1.8)
	await g.talk([["The Umbrella", "..."], ["The Umbrella", "It TICKLES!"]])
	Sound.play("splash", -8.0, 1.6)
	await g.talk(["And then they all come, the whole lake of them, the right way up and singing. It sounds like the best kind of afternoon. It sounds like being indoors.", ["A Drop", "She caught me!"], ["The Umbrella", "I caught them! I caught all of them! You're dry! Look at you, you're bone dry!"], ["The Umbrella", "...Oh. That's what it's for."]])
	g.cam_back()


func bye() -> Array:
	return [[["The Umbrella", "I went past a faucet this morning. On my own. I said \"good morning\" to it."]], [["The Umbrella", "I've cut my label off. Well, Walt did. I had my eyes shut."]], [["The Umbrella", "Is there any chance of rain? There isn't? Not even a bit? I'll wait."], ["The Umbrella", "I'll stand out here with it open. It might see me."]], [["The Umbrella", "Soaked! Absolutely soaked! What a lovely room!"]]][ch]


func dressed(v: int) -> Dictionary: return {"n": 1 if v >= 3 else 0}


func chats(v: int) -> Array:
	var l := ["There's a sprinkler by the lobby. I can hear it. It's going around. It's coming around again.", "I like it here. It never rains. Do you think it's going to rain? That one looks like it means something."]
	if v > 1: l.append("Aldo came by with his cloud. We didn't speak. We both knew.")
	if v > 2: l = ["Stand under me! It's shady! I do shade! I never even knew I did shade!", "Dotty had her lunch under me. She said it was like eating in a cathedral.", ("It rained a bit on the north road. There was somebody sitting out in it. A big somebody. There was a whole family of rabbits keeping dry under his knee. He hadn't moved all night, so as not to wake them. I thought, oh, he's one of us." if G.day < Days.DONE else "It rained a bit on the north road, a while back. There was somebody sitting out in it. A big somebody. There was a whole family of rabbits keeping dry under his knee. He hadn't moved all night, so as not to wake them. He's in bed now, they tell me. I did offer.")]
	return l


func again_lines() -> Array: return ["It's raining sideways! I don't know which way to face! It's marvelous!", "There's a school of small umbrellas come. I've been asked to give a talk. It's called \"Open\".", "The drops are doing a formation. I'm the net."]
