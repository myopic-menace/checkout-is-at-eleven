extends Favor
## Somebody's leaving notes that say COLD. It isn't about the weather.

const HIM := Vector3(47.3, 0, 45.5)
const NOTES := [Vector3(22.0, 1.25, 36.85), Vector3(74.4, 1.25, 19.05), Vector3(50.0, 1.25, 24.25), Vector3(30.0, 1.25, 45.85)]
const SAY := ["COLD.", "COLD.", "WARMER.", "HONESTLY!"]


func _init() -> void:
	done_ = "Finished a very long game"
	steps = [
		{"goal": "Read the note on the lamppost", "at": "f_note", "do": _note},
		{"goal": "Read the other note", "at": "f_note", "do": _note, "later": true, "wait": "Somebody left a note that said COLD. That can't be all of it"},
		{"goal": "There's a third one", "at": "f_note", "do": _note, "later": true, "wait": "Two notes, and they both say COLD. It was quite a warm day"},
		{"goal": "Ask Pim who'd write that", "at": "@Pim", "do": _pim},
		{"goal": "Read the one with the exclamation mark", "at": "f_note", "do": _note, "later": true, "wait": "Pim says somebody's hiding. Nobody says anybody's looking"},
		{"goal": "Show Gil the notes. Show him slowly", "at": "@Gil", "do": _gil},
		{"at": ["busstop", "bigpillow", "vending"], "goals": {"busstop": "Look behind the bus stop", "bigpillow": "Look under the pillow", "vending": "Look behind the vending machine"}, "do": _look},
		{"goal": "Find whoever that was. He's Boiling", "at": "f_green", "hide": 3, "do": _found}]


func opens() -> bool: return G.day > 2 and (Favors.ALL.keys().any(func(k: String) -> bool: return k != "gnome" and not all.of(k).brief and all.of(k).over()) or G.day > 5)


func early() -> bool: return true


func dress() -> void:
	add("gnome", HIM, 270 if over() else -20, {"c": "3a8a5a"}, "f_green", "A gnome in a green hat", 1.25)
	if n() in [0, 1, 2, 4] and (n() > 0 or opens()) and not waiting():
		var i := mini(n(), 3)
		add("f_note", NOTES[i], 0, {"t": SAY[i], "n": i}, "f_note", "A very small note")


func _note(id: String) -> void:
	Sound.play("paper", -6.0)
	await g.talk({0: ["It's tied to the lamppost with green thread. The writing's so small you have to lean in. It says, \"COLD.\"", ["You", "It's seventy-five degrees."], "That's all there is. You turn it over. It says, \"COLD.\" on the back, in case you read the back."],
		1: ["Green thread again. \"COLD.\" It's been underlined this time.", "It's a small pencil. Somebody's pressed so hard that it's come through on the lamppost."],
		2: ["\"WARMER.\"", ["You", "Than WHAT?"], "Something giggles. When you turn around there's only a street, being as ordinary as it can."],
		4: ["\"HONESTLY!\"", "The thread's been tied in a bow, the way you'd do it if you'd had a great deal of time.", "It's right by Gil's. You can see him from here, dusting an empty jar."]}[n()])
	got(id)


func _pim(id: String) -> void:
	await g.talk([["Pim", "COLD, COLD, WARMER. That's not WEATHER. That's hide-and-seek! That's what you shout when they're looking in the wrong place!"], ["You", "Who's looking?"], ["Pim", "Nobody. I'd know. I'm press."], ["You", "Then who's hiding?"], ["Pim", "..."], ["Pim", "Somebody who's REALLY good at it."]])
	got(id)


func _gil(id: String) -> void:
	await g.talk([["Gil", "What's this? COLD. COLD. WARM..."], "He reads the last one, and sits down on a box of air.", ["Gil", "I was seven. We stopped here every August, on my dad's brush route. There was this fella about so high. Green hat. Said he was the best hider in the state."],
		["Gil", "So I put my face on that lamppost, and I counted. I got all the way to a hundred. I'd never BEEN to a hundred."], ["You", "And?"], ["Gil", "And my dad honked. We had to be in Tulsa."], ["You", "Gil. When was this?"], ["Gil", "...Thirty-six years ago."],
		["Gil", "You look. I can't. What do you SAY to a person?"]])
	got(id)


func _look(id: String) -> void:
	await g.talk({"busstop": ["There's nobody behind it. A long way off, a very small voice says, \"FREEZING.\"", "It sounds delighted."], "vending": ["Nobody. It's warm back here. \"Brrr,\" says the very small voice. It's had thirty-six years to think of that."],
		"bigpillow": ["You lift a corner. The pillow lets you.", "\"WARM,\" says somebody. \"WARM WARM WARM.\" And then a noise like somebody putting both hands over their own mouth."]}[id])
	if got(id): g.bark("(It came from the direction of Gil's.)")


func _found(id: String) -> void:
	await g.talk(["He's on the ground next to Gil's stand. He's been there every day. He's got a price tag on.", "\"$11. PRICED TO GO.\" It's faded nearly white. He's looking straight ahead, and his cheeks are puffed out, and he's shaking.", ["You", "Gil."]])
	var who := g.body("Gil")
	if who: who.turn(atan2(HIM.x - who.position.x, HIM.z - who.position.z))
	await g.talk([["Gil", "Him? He came with the stand. I've dusted him every morning for..."], ["Gil", "..."], ["Gil", "I put a PRICE on you."]])
	var i := await g.ask("Gil", "What do I say?", ["\"Found you.\"", "\"Sorry I'm late.\"", "\"Ready or not.\""])
	Sound.play("chime")
	await g.talk([["Gil", ["Found you.", "Sorry I'm late. We had to be in Tulsa.", "Ninety-nine. A hundred. Ready or not."][i]], "Nothing happens for a bit.", "\"AWWW,\" says the gnome. And then, very fast, as if it's been on the end of his tongue since he was young: \"That was a GOOD one. Your turn.\"",
		["Gil", "My... NOW? I've got a BUSINESS."], "The gnome turns around, and puts his face against the stand. \"One,\" he says.", "You've never seen a man that size move that fast."])
	g.tip(11.0)
	g.postcard()
	got(id, {"said": i})


func pressed(id: String) -> bool:
	if id != "f_green": return false
	if over(): await g.talk([["\"...two thousand and six,\" says the gnome, into the wood. He isn't peeking. He'd be hurt if you thought so.", "He's still counting. Gil's hidden twice today already. He had to come out for a customer, and it was ruled that it didn't count.", "The price tag's gone. There's a new one. It says, \"NOT FOR SALE. PLAYING.\""][all.today() % 3]])
	else: await g.talk([["A gnome in a green hat. $11. PRICED TO GO. He hasn't gone.", "He's got a very good poker face, for a gnome. It's nearly TOO good.", "There's a loose bit of green thread on his sleeve."][all.today() % 3]])
	return true
