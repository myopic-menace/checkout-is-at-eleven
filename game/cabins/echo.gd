class_name StayEcho
extends Cabin
## Cabin D. It's an echo. It's only ever had the last word, and it was always somebody else's.

const ROCKS := [Vector2(24, 26), Vector2(46, 18), Vector2(68, 28)]
const WORDS := [["HELLO", Vector2(16, 34)], ["MIND THE STEP", Vector2(58, 14)], ["SAME TO YOU", Vector2(76, 42)]]
var _still := 0.0
var _was := Vector3.ZERO


func _init() -> void:
	key = "echo"
	guest = "The Echo"
	titles = ["The Long Valley", "Other People's Words", "You First", "The Long Valley, again"]
	stand = [84.4, 53.4, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find who's in here", "sub": "Somebody said \"here\".", "at": "@The Echo", "do": _hello},
		{"id": "shout", "goal": "Shout from the three rocks", "sub": "It'll only say the end of it. Pick a good end.", "at": ["rock0", "rock1", "rock2"], "verb": "Shout", "do": _shout},
		{"id": "talk", "goal": "Have a talk with The Echo", "at": "@The Echo", "do": _chat}], [
		{"id": "hello1", "goal": "See how The Echo is", "at": "@The Echo", "do": _hello1},
		{"id": "words", "goal": "Find the words it's kept", "sub": "Three of them. They're up on the slopes.", "at": ["word0", "word1", "word2"], "verb": "Listen", "do": _word},
		{"id": "sing", "goal": "Sing with The Echo", "at": "@The Echo", "verb": "From the top", "do": _sing}], [
		{"id": "hello2", "goal": "See how The Echo is", "at": "@The Echo", "do": _hello2},
		{"id": "wait", "goal": "Wait", "sub": "Don't say anything. Don't move. It's working up to something.", "live": _waiting, "bot": func() -> Vector3: return you(), "do": _first},
		{"id": "back", "goal": "Say it back", "at": "@The Echo", "do": _back}], []][ch]


func build() -> void:
	dreamland(92, 56, "c08a6a", 12, "a080a8", 0.48, {"bg": Color("2a1636"), "sun": Color("ff9a6a"), "se": 0.95, "rot": Vector3(-22, 60, 0), "sat": 1.14}, "mountain", 18.0)
	p.spots = {"in": Vector3(46, 0, 50)}
	for i in 12: p.mound(4.0 + i * 8.0, 6.0 + (i % 3) * 2.0, 6.5, 2.6 + (i % 2) * 1.2, Color(["b0705a", "c8886a", "a86450"][i % 3]), 12)
	for i in 5: p.mound(6.0 + i * 20.0, 38.0 + (i % 2) * 5.0, 5.0, 0.9, Color("d09a78"), 12)
	for i in 7: add("d_mesa", [2.0, 16.0, 30.0, 47.0, 62.0, 78.0, 92.0][i], -5.0 - (i % 2) * 4.0, i * 40, {}, {"s": 1.3 + (i % 3) * 0.3})
	for i in 3:
		add("rock", ROCKS[i].x, ROCKS[i].y, i * 60, {}, {"id": "rock%d" % i, "name": "A good rock", "solid": true, "s": 1.5, "look": "It's a good rock for shouting off."})
		p.things["rock%d" % i].reach = 2.6
	for i in 4: add("m_horn", [12.0, 36.0, 60.0, 82.0][i], [20.0, 30.0, 38.0, 16.0][i], [40, 10, -20, -40][i], {"c": ["c8a0e0", "e0a0b0", "a0c0e0", "e0c890"][i]}, {"solid": true, "s": 1.2})
	for i in 12: add("d_cactus", 8.0 + fmod(i * 29.0, 76.0), 16.0 + fmod(i * 11.0, 34.0), i * 30, {}, {"solid": true}) if Vector2(8.0 + fmod(i * 29.0, 76.0), 16.0 + fmod(i * 11.0, 34.0)).distance_to(Vector2(46, 48)) > 9.0 else null
	if ch == 1:
		for i in 3:
			add("m_word", WORDS[i][1].x, WORDS[i][1].y, 45, {"t": WORDS[i][0], "c": ["ffe08a", "8ae0ff", "ffa0d0"][i]}, {"id": "word%d" % i, "name": "A word", "free": true, "s": 1.4})
			p.things["word%d" % i].reach = 2.2
	me("The Echo", 50.0, 38.0, 30, 1.3, {})
	bed(36.0, 44.0, 0, "c8a0e0")
	_was = Vector3.ZERO
	_still = 0.0
	lines = {"@The Echo": [[["You", "Are you all right?"], ["The Echo", "All right."]], [["You", "Is that a yes?"], ["The Echo", "A yes."]], [["You", "I'll leave you to it, then."], ["The Echo", "To it, then."]]]}


func put_right(id: String) -> void:
	if id.begins_with("words:"): gone(id.get_slice(":", 1))


func _hello(_id: String) -> void:
	g.cam(Vector3(46, 4, 26), 40.0)
	await g.talk([["You", "Housekeeping! Anybody here?"], ["The Echo", "Here."]])
	g.cam_back()
	await g.talk([["You", "Oh, good. I didn't know if there was anybody."], ["The Echo", "Anybody."], ["You", "...What's your name?"], ["The Echo", "Your name."], ["You", "No, what's yours?"], ["The Echo", "Yours."], "It's a sort of a shape in the air, where somebody's just said something. It looks very sorry about it.", ["You", "You can only say the end of things."], ["The Echo", "The end of things."],
		"It points, up the valley. There are three good rocks. It mouths something. It looks like \"please\"."])


func _shout(id: String) -> void:
	var q: Array = {"rock0": ["There's a sheep asleep in the road. There's a line behind it.", ["\"Would you mind if you moved?\"", "\"Wake up, it's nearly morning!\"", "\"Excuse me, I do love ewe!\""], ["If you moved.", "Nearly morning!", "I do love ewe!"], ["The sheep says it would, if you did. You do. It does.", "The sheep looks at its wrist. It doesn't have one. It goes anyway.", "The sheep goes pink, and lets everybody by."]],
		"rock1": ["There's somebody on the other side, shouting. They want to know if it's this way to the motel.", ["\"I'm not sure, but I think so, yes!\"", "\"It's down there, and it's on the left!\"", "\"You can't miss it, you'll be all right!\""], ["I think so, yes!", "On the left!", "You'll be all right!"], ["\"THANK YOU!\" says somebody, a long way off. They sound big.", "\"MUCH OBLIGED!\" says somebody, from a very long way off.", "There's a pause. \"...THAT'S VERY KIND,\" says somebody. \"I'D BEEN WONDERING.\""]],
		"rock2": ["The Smallest Mountain's crying. It's the smallest.", ["\"Don't cry! You're a mountain!\"", "\"Somebody's got to be the one that's near!\"", "\"I bet you've got a lovely view!\""], ["You're a mountain!", "The one that's near!", "A lovely view!"], ["It looks down at itself. So it is.", "It stops. It shuffles in, a bit nearer.", "It has a look. It's got you in it, it says."]]}[id]
	var i := await g.ask("You", q[0], q[1])
	Sound.play("aah", -6.0, 0.8)
	await g.talk([["You", String(q[1][i]).trim_prefix("\"").trim_suffix("\"").to_upper()]])
	Sound.play("aah", -14.0, 0.8)
	await g.talk([["The Echo", q[2][i]], q[3][i]])


func _chat(_id: String) -> void:
	await g.talk([["You", "You were good at that. It was you that did it. I only gave you the start."], ["The Echo", "The start."], ["You", "Haven't you ever had one of your own?"], ["The Echo", "One of your own."], "It thinks about it. It shakes its head, three times, each one a bit smaller than the last.", ["You", "Would you like one?"], ["The Echo", "..."], ["The Echo", "...like one."]])


func _hello1(_id: String) -> void:
	await g.talk([["You", "Hello again."], ["The Echo", "Hello again."], ["You", "Did you mean that? Or was that just me?"], ["The Echo", "Just me."], ["You", "..."], ["You", "That was clever."], ["The Echo", "Clever."],
		"It takes hold of your sleeve, or it does what you did last time you took hold of a sleeve. There are words up on the slopes. They've been there a while. It's kept them."])


func _word(id: String) -> void:
	Sound.play("chime", -8.0)
	put_right("words:" + id)
	await g.talk({"word0": ["\"Hello!\" It's a little girl. She's seen how deep the valley is, and she's telling it.", "\"Hello!\" it says back, and she laughs so hard she sits down. It's about eighty years old. It's still warm."], "word1": ["\"Mind the step.\" It's two people coming down in the dark, with one flashlight.", "He says it at every step. All the way down. By the bottom it doesn't mean that at all."],
		"word2": ["\"Same to you!\" Somebody's shouting it from a train.", "It's all there is. You can't hear what they were called. But they're laughing, and somebody shouted first."]}[id])


func _sing(_id: String) -> void:
	await g.talk([["You", "Those are the ones you liked."], ["The Echo", "The ones you liked."], ["You", "You didn't have to keep them. You could've just let them go."], ["The Echo", "Let them go?"], "That's the first time it's ever put its own ending on.", ["You", "All right. You start, and I'll do the end."]])
	await g.play(Small.Choir.new({"head": "Say it back", "who": ["Hello", "The step", "The train", "The Echo"], "rounds": [3, 4, 5, 6]}))
	await g.talk(["It goes up the valley and comes back, and it isn't clear anymore whose it was."])


func _hello2(_id: String) -> void:
	await g.talk(["It's waiting for you. It's right on the edge of itself.", ["You", "What is it?"], ["The Echo", "..."], "It doesn't say \"is it\". It holds up a finger. Or it's the memory of somebody holding up a finger.", "It wants you not to say anything."])


func _waiting(dt: float) -> bool:
	var moved := _was != Vector3.ZERO and flat(you() - _was).length() > 0.02
	_was = you()
	if moved: _still = 0.0
	else: _still += dt
	g.ui.goal("Wait", ["Don't say anything. Don't move. It's working up to something.", "It's breathing in.", "It's thought better of it. It's thinking again.", "It's going to. It is. It's going to."][clampi(int(_still / 2.2), 0, 3)])
	return _still > 8.0


func _first(_id: String) -> void:
	g.cam(node("@The Echo"), 9.0)
	await g.talk([["The Echo", "..."], ["The Echo", "H"], ["The Echo", "Hell"]])
	Sound.play("chime", -2.0, 0.8)
	await g.talk([["The Echo", "HELLO!"], "It goes up the valley. It goes off all the rocks. \"Hello,\" says the valley. \"Hello.\" \"Hello.\"", ["The Echo", "That was me! That was me, I said that! Nobody said it first!"]])
	g.cam_back()


func _back(_id: String) -> void:
	var i := await g.ask("The Echo", "Go on! Go on, it's your turn! You do the end!", ["\"...ello!\"", "\"...LLO!\"", "\"...o!\""])
	await g.talk([["You", ["Ello!", "Llo!", "O!"][i]], ["The Echo", "Ha! Is that what it's like?"], ["The Echo", "I've got more! I've got loads! I like the evenings! I don't care for the word \"moist\"! There's a goat up there called Alan! I'VE BEEN SAVING THEM UP!"], ["You", "Saving them up."], ["The Echo", "You're good at this!"], ["You", "Good at this."],
		["The Echo", "...Thank you for waiting."], "You were going to say it was nothing. But you only say the end of it.", ["You", "Thank you."]])


func bye() -> Array:
	return [[["You", "Did you sleep all right?"], ["The Echo", "All right."]], [["You", "I'll see you tomorrow."], ["The Echo", "See you tomorrow."], "That's the wrong end. It knows it is. It's delighted."], [["The Echo", "GOOD MORNING! I said it first! I've said it to everybody! I've said it to the icebox!"]], [["The Echo", "I had a whole conversation with the wardrobe. It didn't say much. I know how that is. I was very kind."]]][ch]


func chats(v: int) -> Array:
	var l: Array = [[["You", "Lovely day."], ["The Echo", "Lovely day."]], [["You", "Have you got everything you need?"], ["The Echo", "Everything you need."], "You check your pockets. So you have."]]
	if v > 2: l = ["You first! No! Me first! Hello!", "Maureen said \"who's that?\" and I said \"it's ME\", and she said \"me who?\" and I said \"I DON'T KNOW YET!\"", ("Somebody called across the Gap last night. Right from the far side. \"IS IT MUCH FURTHER?\" they said. And I could have said \"much further\". But I said \"NO! NOT FAR! KEEP GOING!\" Was that right?" if G.day < Days.DONE else "Somebody called across the Gap, before. Right from the far side. \"IS IT MUCH FURTHER?\" they said. And I could have said \"much further\". But I said \"NO! NOT FAR! KEEP GOING!\" And he kept going! And it wasn't!")]
	return l


func again_lines() -> Array: return ["Guess what I'm going to say! ...That was it! You'll never get it!", "There's a new echo in the next valley. It's very little. I say things to it slowly.", "I've written a speech. There's a beginning and an end."]
