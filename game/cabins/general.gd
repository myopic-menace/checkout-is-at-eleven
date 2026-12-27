class_name StayGeneral
extends Cabin
## Cabin B. He's bronze, he's on a plinth, and he's been pointing at something for a very long time.

const HIGH := 2.6
const PLINTH := Vector2(26, 26)
var _beat := 0
const PIGEONS := {"The Major": [36.0, 32.0], "The Corporal": [20.0, 40.0], "The Private": [44.0, 18.0]}


func _init() -> void:
	key = "general"
	guest = "The General"
	titles = ["The Square", "Third from the Left", "Next, Please", "The Square, again"]
	stand = [61.2, 55.8, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Salute The General", "sub": "Or don't. He can't salute back.", "at": "@The General", "do": _hello},
		{"id": "birds", "goal": "Ask the pigeons", "sub": "They've been on his staff for years. They've been on his hat.", "at": ["@The Major", "@The Corporal", "@The Private"], "do": _birds},
		{"id": "plaque", "goal": "Clean the plaque", "sub": "It's got a hundred years of weather on it.", "at": "plaque", "tool": "spray", "do": _plaque},
		{"id": "tell", "goal": "Read it to him", "at": "@The General", "do": _tell}], [
		{"id": "hello1", "goal": "See The General", "at": "@The General", "do": _hello1},
		{"id": "shop", "goal": "Go where he's pointing", "sub": "Straight on. Mind the fountain.", "at": "@The Baker", "do": _shop},
		{"id": "bun", "goal": "Find the one he meant", "sub": "He's pointing at the third from the left.", "start": _wrong_ones, "at": ["bun_0", "bun_1", "bun_2", "bun_3", "bun_4"], "one": true, "verb": "This one", "do": _pick},
		{"id": "queue", "goal": "Get to the front", "sub": "There's a line. It's been there some time.", "at": "@The Next Man", "do": _queue},
		{"id": "take", "goal": "Take it to The General", "at": "@The General", "do": _take}], [
		{"id": "hello2", "goal": "See The General", "sub": "He's had an idea.", "at": "@The General", "do": _hello2},
		{"id": "walk", "goal": "Take him across the square", "sub": "He doesn't have a leg to stand on. He's got two. They're stiff.", "start": _march, "live": _marching, "bot": func() -> Vector3: return DOOR if _near_him() else you(), "arrow": func() -> Vector3: return DOOR + Vector3(0, 2.4, 0), "do": _there}], []][ch]


const DOOR := Vector3(55.0, 0, 38.6)


func build() -> void:
	dreamland(80, 64, "8a7a8a", 13, "8a80b0", 0.48, {"bg": Color("241a38"), "sun": Color("ffb878"), "se": 0.85, "rot": Vector3(-28, 55, 0), "sat": 1.1}, "opera" if ch < 2 else "roller", 17.0)
	p.spots = {"in": Vector3(40, 0, 54)}
	p.ground(10, 12, 60, 44, Color("a894a0"), 13)
	p.ground(24, 24, 34, 4, Color("c0aab0"), 13)
	for i in 7: add("m_hutch", 8.0 + i * 11.0, 7.4, 0, {"n": i}, {"solid": true, "s": 1.6})
	for i in 4: add("m_hutch", 5.4, 18.0 + i * 11.0, 90, {"n": i + 3}, {"solid": true, "s": 1.6})
	add("m_plinth", PLINTH.x, PLINTH.y, 0, {"h": HIGH - 0.2, "t": "" if ch == 0 else "STILL STANDING"}, {"solid": true})
	add("d_stain", PLINTH.x, PLINTH.y + 2.1, 0, {"n": 1}, {"id": "plaque", "name": "The plaque", "fix": true, "free": true, "s": 0.6, "look": "It says HERE STOOD THE GENERAL, WHO, and then it's all moss."})
	p.things["plaque"].reach = 2.4
	node("plaque").visible = ch == 0
	_him()
	add("m_fountain", 42.0, 42.0, 0, {}, {"id": "fountain", "name": "The fountain", "solid": true, "look": "It's full of pennies. Every one's a wish. They're mostly about parking."})
	p.block(Vector3(42, 0, 42), Vector3(6.4, 3, 6.4))
	add("m_bakery", 60.0, 32.0, 0, {}, {"id": "bakery", "name": "The bun shop", "solid": true, "look": "BUNS, it says. It's not a shop that leaves you guessing."})
	add("crate", 57.0, 36.6, 0, {}, {"solid": true, "s": 1.2}); add("bar", 58.6, 36.8, 0, {}, {"solid": true}); add("bar", 60.0, 36.8, 0, {}, {"solid": true})
	for q: String in PIGEONS: me(q, PIGEONS[q][0], PIGEONS[q][1], 40, 1.5, {"n": PIGEONS.keys().find(q), "medal": 1 if q == "The Major" else 0})
	me("The Baker", 62.4, 37.6, 20, 1.6, {"n": 1})
	for i in 14: add("m_pigeon", 14.0 + fmod(i * 17.3, 52.0), 14.0 + fmod(i * 9.1, 38.0), i * 70, {"n": i}, {"s": 0.8})
	for i in 3: add("m_general", 20.6 - i * 2.6, 26.4 + i * 0.4, 90, {"bird": 0 if i else 1}, {"id": "@The Next Man" if i == 0 else "queue%d" % i, "name": "The Next Man" if i == 0 else "Another one", "solid": true, "look": "He's holding a newspaper. It's bronze. It says SUMMER OF 1911 in it somewhere."})
	p.things["@The Next Man"].reach = 2.4
	for i in 6: add("lamppost", [16, 34, 50, 70, 70, 22][i], [16, 16, 16, 20, 50, 50][i], 0, {}, {"solid": true})
	for i in 2: add("d_bench", 32.0 + i * 20.0, 48.6, 180, {}, {"solid": true})
	bed(70.0, 44.0, 0, "5a8a78")
	lines = {"@The General": [[["The General", "Carry on."], ["The General", "I would. I can't."]]], "@The Major": [[["The Major", "Coo."], ["The Major", "I'm sorry. Coo, sir."]]], "@The Baker": [[["The Baker", "NEXT!"], "Nobody moves. You can see how that would wear on a person."]], "@The Next Man": [[["The Next Man", "I'm not one to complain."], ["The Next Man", "But."]]]}
	fixes = {"@The General": {"duster": [["The General", "Ha! Hoo! Stop that! ...As you were."]], "spray": [["The General", "Lemon. Haven't been lemon since the unveiling."]]}}


## On his plinth. He's a good deal higher than anybody who wants to talk to him.
func _him() -> void:
	var n := me("The General", PLINTH.x, PLINTH.y, 78, 1.7, {})
	n.position.y = HIGH
	p.things["@The General"].at = Vector3(PLINTH.x, 0, PLINTH.y + 2.6)
	p.things["@The General"].reach = 2.4


func put_right(id: String) -> void:
	match id:
		"plaque": gone("plaque")
		"bun": for i in 5: gone("bun_%d" % i)
		"walk":
			me("The General", 57.4, 39.4, 20, 1.5, {"n": 1})


func _hello(_id: String) -> void:
	g.cam(Vector3(34, 4, 26), 34.0)
	await g.talk(["A town square, late in the afternoon. There's a general in the middle of it, on a block. He's pointing. He's got a pigeon on his hat."])
	g.cam_back()
	await g.talk([["The General", "HALT!"], "You weren't moving.", ["The General", "Quite right. Neither am I. Bronze. One gets used to it. One hasn't a choice."], ["You", "What did you do, to get a statue?"], ["The General", "I..."], ["The General", "Do you know, it's been so long. I expect it was brave. It's on the plaque. I can't see the plaque. I'm standing on it."],
		["You", "What are you pointing at?"], ["The General", "THE ENEMY! ...Or possibly the future. My arm knows. It won't say."]])


func _birds(id: String) -> void:
	match id:
		"@The Major": await g.talk([["The Major", "Third Battalion, Hat. Nineteen years on that hat."], ["The Major", "He won a battle, they say. Up there, on the ridge. Coo. I never saw it. I only ever see the hat."]])
		"@The Corporal": await g.talk([["The Corporal", "Sir! He's pointing at the hills, sir! Where the cavalry came from! Or was going! Coo, sir!"], ["The Corporal", "I've sat on that finger. It's lovely and level. There's a draft comes along it, and it smells of cinnamon."]])
		_: await g.talk([["The Private", "I'm new."], ["The Private", "Is he all right? He goes \"mm\" at about four o'clock. Nobody else hears it. He looks straight ahead, and he goes \"mm\"."]])


func _plaque(_id: String) -> void:
	Sound.play("fizz")
	put_right("plaque")
	await g.wait(0.6)
	await g.talk(["The moss comes off all at once, like a sock.", "\"HERE STOOD THE GENERAL, WHO WAS ASKED TO WAIT.\"", "That's all. There isn't any more. You look around the back."])


func _tell(_id: String) -> void:
	await g.talk([["The General", "Well? Out with it, soldier. Was it the ridge?"]])
	var i := await g.ask("The General", "What does it say I did?", ["\"You waited.\"", "\"You stood your ground.\"", "\"It says you were very patient.\""])
	await g.talk([["The General", ["Waited? For whom? They must have been frightfully important.", "I did! I did! I'm doing it now! I can't seem to stop!", "Patient? My wife will be astonished."][i]], ["The General", "I remember... I remember a bell. A little one. It went \"ting\". And somebody said \"just a moment, sir\"."], ["The General", "And I've been here ever since."], ["The General", "Come back, won't you? I feel I'm on the edge of something. It's the plinth."]])
	if G.day > 7 and G.day < Days.DONE: await g.talk([["The General", "And look in on the other one, would you? Across the road. There's somebody over there who's waiting, too."], ["The General", "One can always tell. They never once ask what time it is."]])


func _hello1(_id: String) -> void:
	await g.talk([["The General", "You! Housekeeping! I've been thinking. Nothing else moves. I have thought it all the way down to my boots."], ["The General", "One doesn't point at an enemy like this. Look at the wrist. It's a gentle wrist. That's how a man points when he wants something and doesn't like to make a fuss."], ["You", "Should I go see what's at the other end?"], ["The General", "Straight on. Report back. That's an order. It's a request."]])


func _shop(_id: String) -> void:
	await g.talk([["The Baker", "NEXT!"], ["You", "Hello. I think somebody was in here. A general. A while ago."], ["The Baker", "Big hat? Very polite? He said, \"I'll have one of those, please,\" and I said \"one of which, sir\", and he pointed."], ["The Baker", "And I said \"just a moment, sir\". And I turned around to get a bag."], ["You", "And then?"],
		["The Baker", "And then somebody'd cast him in bronze. It was that sort of a summer."], ["The Baker", "It'll be on the shelf still, the one he wanted. They're good, my buns. They last."]])


func _wrong_ones() -> void:
	s.rounds._odd = 2
	for i in 5:
		if p.things.has("bun_%d" % i) or G.did("v_general_bun:bun_%d" % i): continue
		add("m_bun", 54.0 + i * 2.0, 40.0, 0, {"n": [1, 3, 0, 4, 2][i]}, {"id": "bun_%d" % i, "name": ["The pink one", "The one with bits on", "The one with the cherry", "The brown one", "The one with a cross on"][i], "free": true, "s": 1.5, "look": "."})


func _pick(id: String) -> void:
	if id != "bun_2":
		Sound.play("bad")
		await g.talk([["The Baker", ["That's a lovely one. That's not where he's pointing.", "Count again, dear. From the left. His left's the same as yours. He's facing the same way.", "Ooh, no. That's one for a Thursday."][int(id.right(1)) % 3]]])
		G.flags.erase("v_general_bun:" + id)
		return
	Sound.play("win", -4.0)
	await g.talk(["Third from the left, with the cherry. It's still warm. It's been still warm since 1911."])
	put_right("bun")
	G.done("odd_right")


func _queue(_id: String) -> void:
	await g.talk([["The Next Man", "Excuse me. There's a line."], ["You", "It's for him. In front."], ["The Next Man", "...Is he being served?"], "You can hear it go back down the line. \"He's being served.\" \"Who's being served?\" \"HIM.\"", ["The Next Man", "I only came in for a loaf. I have a cab waiting. I expect it's waiting. I expect it's very well bred by now."]])


func _take(_id: String) -> void:
	await g.talk([["The General", "Report!"], "You hold it up. It takes him a moment. You see it get there.", ["The General", "...Mm."], ["The General", "That's what it was. It wasn't the ridge. It wasn't anybody. I'd been for a walk, and I'd seen it in the window."], ["You", "You can have it. It's yours."], ["The General", "My dear fellow. I can't. It's the arm. It's stuck at \"please\"."],
		"You put it on the plinth, by his boot, where he can nearly see it. The pigeons salute it. None of them touch it.", ["The General", "It's quite all right. It's a great thing, you know. To find out you're not angry. You're only hungry."]])


func _hello2(_id: String) -> void:
	await g.talk([["The General", "I have been working on the elbow. Every night. When there's nobody about. I've got it to creak."], ["The General", "If somebody had some oil. And if somebody were to shout encouraging things."]])
	await g.play(Small3.Ease.new({"head": "The General's elbow", "yes": "CREEEAK.", "no": "Clonk.", "rounds": [["The shoulder, first", 0.88], ["Now the elbow. Gently", 0.74], ["And the finger. Mind the pigeon", 0.62]]}))
	Sound.play("creak", 0.0, 0.7)
	Sound.play("boom", -6.0, 1.2)
	g.stage.shake = 0.6
	me("The General", PLINTH.x, PLINTH.y, 78, 1.7, {"n": 2}).position.y = HIGH
	await g.talk(["It comes down. It comes down an inch at a time, with a noise like a gate remembering something, and there's a hundred years of dust in the elbow, and it goes up like a flock.", ["The General", "It's DOWN!"], ["The General", "I can see my own hand! Hello! It's been pointing at me with the other three!"], ["The General", "Right. By the left. I shall want a hand off this thing. I haven't taken a step since 1911."]])
	_march()


func _march() -> void:
	if ch != 2 or p.things["@The General"].node.position.y < 1.0: return
	var n := me("The General", PLINTH.x + 2.0, PLINTH.y + 3.4, 60, 1.5, {"n": 2, "bird": 1})
	n.set_meta("walk", true)


func _near_him() -> bool: return node("@The General").position.distance_to(you()) < 6.0


func _marching(dt: float) -> bool:
	var n := node("@The General")
	var d := flat(you() - n.position)
	if d.length() > 2.0:
		var to: Vector3 = flat(n.position) + d.normalized() * dt * (2.7 if not g.robot else 7.0)
		if p.hits(to, 0.4): to = p.slide(flat(n.position), d.normalized() * dt * 3.0, 0.4)
		var beat := Time.get_ticks_msec() / 260
		if beat != _beat:
			_beat = beat
			Sound.play("clunk", -14.0, 0.8 + (beat % 2) * 0.15)
		n.position = to + Vector3(0, absf(sin(Time.get_ticks_msec() / 260.0 * PI)) * 0.14, 0)
		n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 5.0))
		n.rotation.z = sin(Time.get_ticks_msec() / 260.0 * PI) * 0.06
	p.things["@The General"].at = flat(n.position)
	return flat(n.position).distance_to(DOOR) < 3.2


func _there(_id: String) -> void:
	put_right("walk")
	g.cam(Vector3(59, 1, 37), 14.0)
	await g.talk([["The Baker", "Ne... Oh. It's you."], ["The General", "Good afternoon, madam. I'll have one of those, please."], ["The Baker", "One of which, sir?"], "He looks at his hand. He looks at it for quite a time.", ["The General", "The one with the cherry."], ["The Baker", "That'll be four cents."]])
	var i := await g.ask("The General", "I'm bronze. I don't have any pockets.", ["Pay the four cents", "\"He's paid. He's been standing there a hundred years.\"", "\"Try the hat.\""])
	await g.talk([["The Baker", ["Ooh, that's old money. That's lovely.", "He has, hasn't he. On the house, sir. On the whole street.", "There's four pennies in it! And an egg."][i]]])
	Sound.play("munch")
	await g.talk(["He eats it. He gets icing on his medals. Nobody says a word.", ["The General", "Mm."], ["The Baker", "NEXT!"]])
	Sound.play("cheer")
	await g.talk(["And all the way across the square, very stiffly, with a noise like a scrapyard, the line moves up by one."])
	g.cam_back()


func bye() -> Array:
	return [[["The General", "Slept like a statue. Ha! ...One has one joke."]], [["The General", "I've kept the bun. It's on the windowsill. I salute it."]], [["The General", "I've had two breakfasts and a scone. I went up and asked for them. With my mouth."], ["The General", "The hat's still occupied. We've come to terms."]], [["The General", "All present and correct. I've counted the buns."]]][ch]


func dressed(v: int) -> Dictionary: return {"n": 1} if v >= 3 else {}


func chats(v: int) -> Array:
	var l := ["Splendid motel. I haven't a clue what I'm pointing at. I believe it's Doris.", "One of the pigeons has asked to be transferred to the sign. I've signed the form with my foot."]
	if v == 2: l = ["It wasn't the enemy! It was a bun! I've told everybody. I'd tell them more quietly if I had the hinges."]
	if v > 2: l = ["I've been into the diner. I said \"I'll have one of those\". Then I had one of those. I may do it again.", "Take it from me. If you want a thing, say so. Don't stand about pointing at it for a century.", ("I saw a fellow on the north road at dawn. Good height. He'd stopped to let a beetle cross. I like the cut of him." if G.day < Days.DONE else "I met a fellow on the north road, before he got here. Good height. He'd stopped to let a beetle cross. I liked the cut of him. So did the beetle.")]
	return l


func again_lines() -> Array: return ["The line's down to four. The man with the loaf's gone home! His cab waited!", "They've put somebody else on the plinth. It's a bun.", "Maneuvers! The pigeons are the enemy. They're winning. They've got the hat."]
