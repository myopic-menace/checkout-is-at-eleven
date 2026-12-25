extends Favor
## Righty's day out.

const STOP := Vector3(9.6, 0, 44.4)


func _init() -> void:
	done_ = "Took Righty to see the sights"
	steps = [
		{"goal": "Hear about the other slipper", "at": "@Dotty", "do": _asked},
		{"at": ["look", "busstop", "globes"], "goals": {"look": "Has Lefty been at the binoculars?", "busstop": "Has Lefty been on a bus?", "globes": "Has Lefty been in the gift shop?"}, "do": _seen},
		{"goal": "If it was posted, it's in the mailbox", "at": "post", "do": _mail},
		{"goal": "Find Lefty. Think like a slipper", "at": "f_slipper", "do": _found},
		{"goal": "Take them both home to Dotty", "at": "@Dotty", "do": _home}]


func opens() -> bool: return G.did("back_slipper")


func dress() -> void:
	if n() == 3: add("f_slipper", STOP, 20, {"n": 1}, "f_slipper", "One pink slipper, waiting", 1.4)
	if over(): add("f_slipper", Vector3(19.4, 0, 14.3), 10, {"n": 0}, "f_slipper", "Two pink slippers", 1.1)


func _asked(id: String) -> void:
	await g.talk([["Dotty", "Lefty's gone out again, dear. She does it in every town. I wake up, and there's a wet slipper on the mat, looking innocent."], ["Dotty", "And now RIGHTY'S stopped speaking to me. I think she knows something."],
		"She puts a pink slipper in your hands. It's stiff with not saying anything.", ["You", "Where does Lefty go?"], ["Dotty", "I couldn't tell you. I've slept through forty-one towns. You take Righty round, and see if she looks guilty."]])
	got(id)


func _seen(id: String) -> void:
	await g.talk({"look": ["The binoculars are tipped down as far as they'll go. They're set for somebody about six inches tall. There's a bit of pink fluff on the button.", "You hold Righty up to them. She looks at the mesas for a whole ten cents. She'd no idea."],
		"busstop": ["The bus stops, and the driver leans out. \"That's not her,\" he says. \"That's the other one.\"", ["You", "You know her?"], "\"Every night. Up to the corner and back. She always buys two tickets.\" He looks at Righty. \"I did wonder who the other one was for.\""],
		"globes": [["Kit", "The slipper? She was in last night. She stood by the postcards till I got the hint."], ["You", "She bought a POSTCARD?"], ["Kit", "She buys one everywhere, by the look of her. She paid in lint. I've framed it."]]}[id])
	if got(id): g.bark("(Righty's gone very quiet. She was quiet before. This is on purpose.)")


func _mail(id: String) -> void:
	Sound.play("paper", -6.0)
	await g.talk(["There's a bundle in there, tied up with a pom-pom. Forty-two cards. They've been following somebody from town to town.", "They're all to the same address. \"RIGHTY. THE END OF DOTTY'S OTHER LEG.\"", "Dotty kicks one slipper off in her sleep. She always has. She's never once kicked off the right one.",
		["You", "You've been in bed for forty-two towns."], "You read them to her, right there on the sidewalk. It doesn't take long. They all say the same thing.", "\"WISH YOU WERE HERE.\""])
	got(id)
	g.bark("(It isn't lint, on Righty's toe. It's a bit damp.)")


func _found(id: String) -> void:
	await g.talk(["Lefty's at the bus stop. She's right on the edge of the curb, watching the road.", "She's got two tickets. You put Righty down next to her. Nobody says anything. They're slippers.", "But they'd been pointing different ways, and when you look again, they aren't."])
	got(id)


func _home(id: String) -> void:
	await g.talk([["Dotty", "Both of them! And look at the state of you two. You've been HAVING FUN."], ["Dotty", "Two tickets? In every town? And me fast asleep on top of the only person she wanted to go with."]])
	var i := await g.ask("Dotty", "What's it like, out there? This one?", ["Quiet. Then it isn't. Then it is.", "Everybody's up to something kind.", "You'd like it. You should stay up."])
	await g.talk([["Dotty", ["Oh, that's my favorite sort. That's like a good soup.", "Are they? And there was I, dreaming about duchesses. They never do a thing for anybody.", "Past NINE? The very idea. ...How far past?"][i]], ["Dotty", "I'll kick them BOTH off, from now on. And I'll leave the door open a bit."],
		"She falls asleep in the middle of \"bit\". On the mat, two slippers turn round, very slowly, till they're facing out."])
	g.tip(4.0)
	g.postcard()
	got(id, {"like": i})


func pressed(id: String) -> bool:
	if id != "f_slipper" or not over(): return false
	await g.talk([["They're both damp. Dotty hasn't moved.", "They've been out. There's a new card on the mat, and it's to Dotty.", "They're pointing at the diner. They've heard about the pie."][all.today() % 3]])
	return true
