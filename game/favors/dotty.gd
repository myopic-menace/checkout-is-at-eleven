extends Favor
## Righty's day out.

const STOP := Vector3(9.6, 0, 44.4)


func _init() -> void:
	done_ = "Took Righty to see the sights"
	steps = [
		{"goal": "Hear about the other slipper", "at": "@Dotty", "do": _asked},
		{"at": ["look", "busstop", "globes"], "goals": {"look": "Show Righty the view", "busstop": "Show Righty a bus", "globes": "Take Righty to the gift shop"}, "do": _sight},
		{"goal": "Take Righty home to Dotty", "at": "@Dotty", "do": _gone},
		{"goal": "Find Lefty. Think like a slipper", "at": "f_slipper", "do": _found},
		{"goal": "Take them both home to Dotty", "at": "@Dotty", "do": _home}]


func opens() -> bool: return G.did("back_slipper")


func dress() -> void:
	if n() == 3: add("f_slipper", STOP, 20, {"n": 1}, "f_slipper", "One pink slipper, waiting", 1.4)
	if over(): add("f_slipper", Vector3(19.4, 0, 14.3), 10, {"n": 0}, "f_slipper", "Two pink slippers", 1.1)


func _asked(id: String) -> void:
	await g.talk([["Dotty", "Lefty's told us all about it, dear. The pool, and the big sign, and a goose. And now RIGHTY won't speak to either of us."], ["Dotty", "She's never been anywhere, you see. I always say, \"Next town.\" It's been forty-one towns."],
		"She puts a pink slipper in your hands. It's stiff with not saying anything.", ["Dotty", "Take her out? Three sights. Any sort. She isn't fussy."], ["Dotty", "(whispering) She's VERY fussy."]])
	got(id)


func _sight(id: String) -> void:
	await g.talk({"look": ["You put ten cents in, and hold Righty up to the binoculars. She looks at the mesas for the whole ten cents.", "She isn't saying she's impressed. But her pom-pom's gone up."],
		"busstop": ["You and Righty sit at the stop. A bus comes. It opens its door, and waits, and looks at the slipper.", "You all think about it. Then Righty lets it go. It's nice to have been asked."],
		"globes": ["There's a globe with a very small motel in it, and a very small window, and a very small slipper on the sill, looking out.", "Righty stares at that one until Kit asks if she's all right."]}[id])
	if got(id): g.bark("(Righty's humming. It's coming out of the toe.)")


func _gone(id: String) -> void:
	await g.talk([["You", "She had a lovely time. She let a bus go."], ["Dotty", "Oh, GOOD. Only now it's Lefty, dear. She woke up, and there was nobody next to her. She was out of that door like a shot."], ["You", "Where would she go?"], ["Dotty", "She's never been LEFT before. She's only ever been the left."],
		"If you were a slipper, and somebody you knew was out seeing the world, where would you go to wait for them?"])
	got(id)


func _found(id: String) -> void:
	await g.talk(["Lefty's at the bus stop. She's right on the edge of the curb, watching the road.", "You put Righty down next to her. Nobody says anything. They're slippers.", "But they'd been pointing different ways, and when you look again, they aren't."])
	got(id)


func _home(id: String) -> void:
	await g.talk([["Dotty", "Both of them! And look at the state of you two. You've been HAVING FUN."], ["Dotty", "Forty-one towns, dear, and I slept through every one. They go out and look at it all. I've never once thought to ask."]])
	var i := await g.ask("Dotty", "What's it like, out there? This one?", ["Quiet. Then it isn't. Then it is.", "Everybody's up to something kind.", "You'd like it. You should stay up."])
	await g.talk([["Dotty", ["Oh, that's my favorite sort. That's like a good soup.", "Are they? And there was I, dreaming about duchesses. They never do a thing for anybody.", "Past NINE? The very idea. ...How far past?"][i]], ["Dotty", "Next time I'll leave the door open a bit. In case one of us wants to go."],
		"She falls asleep in the middle of \"go\". On the mat, two slippers turn round, very slowly, till they're facing out."])
	g.tip(4.0)
	g.postcard()
	got(id, {"like": i})


func pressed(id: String) -> bool:
	if id != "f_slipper" or not over(): return false
	await g.talk([["They're both damp. Dotty hasn't moved.", "There's a bus ticket in Lefty. It's a return. There are two of them.", "They're pointing at the diner. They've heard about the pie."][all.today() % 3]])
	return true
