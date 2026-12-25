extends Favor
## Where the teeth go.

const BITES := {"f_bite0": [Vector3(56.8, 0, 21.0), "A flower, bitten off at the stalk"], "f_bite1": [Vector3(31.6, 0, 30.4), "A lemon"], "f_bite2": [Vector3(15.4, 0, 25.6), "A toothbrush"]}
const STEP := Vector3(13.2, 0, 31.4)
const TABLE := Vector3(24.4, 0, 30.6)

## He's got no teeth in, and she's got the hearing aid. So it all goes by way of you: [what he says, what she says, what you tell her it was, what comes of that]
const SAYS := [
	["Thith ith a delightful thoup.", "What did he thay, dear?", ["\"It's a delightful soup.\"", "\"There's a light on the stoop.\"", "\"He's had to regroup.\""], [
		[["Mavis", "Ith the leekth."], "She has some more, and looks at him over the spoon. He sits up. He was already sitting up."],
		["Mavis turns around and looks for it.", ["Mavis", "Tho there ith! Ithn't he OBTHERVANT?"], "Reggie turns around as well. He's glad of the light."],
		[["Mavis", "At hith age? Good for him."], "She pats his hand. Reggie looks at the soup with a new respect."]]],
	["One findth your thinging thublime.", "Did you catch that, dear?", ["\"He finds your singing sublime.\"", "\"He's found your ceiling needs lime.\"", "\"He says you're sinking, and is it time?\""], [
		["Mavis goes pink, all the way up to the hearing aid.", ["Mavis", "I didn't get that. You'd better thay it again."], "You say it again. You've got a feeling that she got it."],
		[["Mavis", "It doeth! I've been telling Walt thinth MARCH!"], ["Reggie", "...One wath thinking more of the high noteth."], ["Mavis", "It'th got thothe, too. When it rainth."]],
		[["Mavis", "Not before dethert."], "Reggie nods slowly. He's never heard it put better."]]],
	["I alwayth thet out two thpoonth.", "Wath that about the thpoonth?", ["\"He always sets out two spoons.\"", "\"He's always sat on two spoons.\"", "\"He's always up by noon.\""], [
		[["Mavis", "Who for?"], ["Reggie", "It wath for the thymmetry."], "She looks at the paper band. She folds it up small, and puts it in her purse."],
		[["Mavis", "Tho THAT'TH how he thitth up tho thtraight."], "She moves her own spoon, in case it's catching. Reggie moves his the same way. It's the closest they've been all evening."],
		[["Mavis", "Tho am I! Motht dayth!"], "They beam at each other. It's as good a thing to have in common as any."]]]]


func _init() -> void:
	done_ = "Found out where Reggie's teeth go"
	steps = [
		{"goal": "See what Reggie's lost. Again", "at": "@Reggie", "do": _asked},
		{"goal": "Follow Reggie's teeth", "at": BITES.keys(), "do": _bite},
		{"goal": "See where the teeth go", "at": "f_teeth", "dark": true, "wait": "The trail goes to Room 1. See who's on the step, after dark", "do": _step},
		{"goal": "Tell Reggie where they've been", "at": "@Reggie", "do": _told},
		{"goal": "Ask Mavis about the soup", "at": "@Mavis", "do": _soup},
		{"goal": "Help with a supper for two", "at": "@Reggie", "dark": true, "wait": "Reggie and Mavis are having soup by the pool, after dark. They'll want somebody to carry it", "do": _supper}]


func opens() -> bool: return G.did("back_denture") and not s.now.get("id", "") in ["seven", "room2b", "vera", "room1"]


func dress() -> void:
	if n() == 1: for k: String in left(): add("f_bite", BITES[k][0], 30, {"n": int(k.right(1))}, k, BITES[k][1], 1.3)
	if n() == 2 and not waiting(): add("f_teeth", STEP, 60, {"n": 0}, "f_teeth", "Something on Mavis's step", 1.2)
	if over(): add("f_teeth", STEP, 60, {"n": 1}, "f_teeth", "One glass", 1.2)


func guests(extra: Dictionary) -> void:
	if n() == 5 and not waiting() and not extra.has("Reggie") and not extra.has("Mavis"):
		extra["Reggie"] = [TABLE.x - 1.0, TABLE.z + 0.2, 80]
		extra["Mavis"] = [TABLE.x + 1.1, TABLE.z + 0.2, 280]


func _asked(id: String) -> void:
	await g.talk(["Reggie's polishing a soup spoon. There's another one beside it that's been done already.", ["You", "Two spoons?"], ["Reggie", "It's for the symmetry."], ["Reggie", "But never mind spoons. They've gone again. My traveling pair."], ["Reggie", "One winds them up in the evening, as one would a clock. And by the morning they've let themselves out."], ["You", "Do they know the way?"], ["Reggie", "They leave a trail. One keeps finding things BITTEN."],
		["Reggie", "I can only suppose they're hungry. I live on soup, you know. It can't be much of a life, for teeth."]])
	got(id)


func _bite(id: String) -> void:
	Sound.play("munch", -10.0)
	await g.talk({"f_bite0": ["A flower, bitten off at the stalk, very neatly. They've had a good look at all the others first.", "It's been put down here, and picked up, and put down. You'd do that, if you were nervous."],
		"f_bite1": ["It's one of Reggie's lemons. There's a bite out of it, but only a small one. It's more of a rehearsal.", "Your hands smell lovely. So would your breath, if you were teeth."],
		"f_bite2": ["A toothbrush, still wet. There's a dab of mint on the end of it.", "There's a comb, too. You think about that for a bit. There's nothing on teeth to comb.", "Nobody does all that for a sandwich."]}[id])
	if got(id): g.bark("There are drips, all the way to Room 1. I'll come back after dark.")


func _step(id: String) -> void:
	g.cam(STEP + Vector3(0.6, 0.2, 0.7), 3.0)
	await g.talk(["Outside Room 1 there's a glass of water, with some teeth in it. They're Mavis's. She puts them out to air.", "Next to the glass there's Reggie's pair. They've brought the flower."])
	Sound.play("tick", -6.0, 0.8)
	await g.talk(["\"Clack,\" say Reggie's. They say it very low."])
	Sound.play("tick", -6.0, 1.3)
	await g.talk(["Nothing happens for a while. Then the ones in the glass say, \"Clack clack.\"", "You've never felt so strongly that you ought to be somewhere else."])
	g.cam_back()
	got(id)


func _told(id: String) -> void:
	await g.talk([["Reggie", "Well? Was it food?"]])
	var i := await g.ask("Reggie", "One can take it. Was it a pie?", ["It was company.", "They've met somebody.", "They took a flower."])
	await g.talk([["Reggie", ["Company. ...Yes, I see. One forgets that that's a thing you can go out and get.", "At THEIR age? They're from 1962!", "A FLOWER. The nerve of them. ...What sort of flower?"][i]], ["You", "They're Mavis's. On the step of Room 1."], "Reggie does up a button that was done up already.",
		["Reggie", "Thirty years I've dressed for dinner. I've never been late for it. I've never had anybody there to be late FOR."], "He's still got the two spoons. He looks at the second one as if it had said something.", ["Reggie", "Would you ask her whether she'd care for some soup? Tell her it needn't mean anything. Tell her it's leek."]])
	got(id, {"told": i})


func _soup(id: String) -> void:
	await g.talk([["Mavis", "Soup? With the one in yellow? I'd love to, dear. Only I can't tonight. My teeth have gone out."], ["You", "So have his."], ["Mavis", "...Well, then!"], ["Mavis", "Nobody'll have to be polite about the bread."]])
	got(id)


func _supper(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(TABLE, 5.0, ["Reggie", "Mavis"])
	clean()
	var way := s.town.p
	add("table", TABLE, 0, {"w": 1.1, "d": 0.8, "c": "f0ead8"})
	add("f_teeth", TABLE + Vector3(1.6, 0, 1.9), 20, {"n": 2})
	for q: Array in [["Reggie", -1.0, 90], ["Mavis", 1.0, 270]]:
		add("chair", TABLE + Vector3(q[1], 0, 0), q[2], {"c": "8a5a3a"})
		var who: Person = way.folk.get(q[0])
		if who:
			who.position = TABLE + Vector3(q[1], 0, 0)
			who.turn(deg_to_rad(q[2]), true)
			who.pose = "sit"
	g.put_you(TABLE + Vector3(-0.4, 0, 2.4), 180.0)
	g.cam(TABLE + Vector3(0.6, 0, 1.6), 5.4)
	await g.ui.fade(0.0, 0.4)
	await g.play(Small3.Carry.new({"head": "Two soups", "n": 2, "to": "the table", "oops": "Leek on the shoe. It suits you."}))
	add("d_cup", Vector3(TABLE.x - 0.25, 0.78, TABLE.z), 0, {}, "", "", 0.075)
	add("d_cup", Vector3(TABLE.x + 0.25, 0.78, TABLE.z), 0, {}, "", "", 0.075)
	await g.talk(["Neither of them's got a tooth in. Neither of them's going to be the one to mention it.", "Mavis picks up the other spoon. It's got a paper band around it, from the shop. She has to tear it.", ["Mavis", "Ith thith one new?"], ["Reggie", "Yeth. For thirty yearth."], "He watches it go into the soup. He forgets to start his own."])
	for q: Array in SAYS:
		await g.talk([["Reggie", q[0]], ["Mavis", q[1]]])
		var i := await g.ask("You", "(They're both looking at you.)", q[2])
		await g.talk(q[3][i])
	await g.talk(["Reggie talks for an hour about lemons. You do what you can. She says afterward that she got about half, and it was the right half.", "Then he puts his spoon down very straight, and says something to the pepper. It's so quiet that the pepper has to lean in.", ["You", "He said..."], ["Mavis", "I heard him, dear."]])
	await g.talk([["Mavis", "Thunday would be lovely."], "At the next table two sets of teeth are sitting side by side. They're not saying anything. They've let the other two do the talking."])
	await g.ui.fade(1.0, 0.8)
	g.cam_back()
	g.tip(8.0)
	g.postcard()
	got(id)
	await g.ui.fade(0.0, 0.8)
	g.ui.toast("Nobody said it was a date", "It was leek.", UI.PINK)


func pressed(id: String) -> bool:
	if not over(): return false
	if id == "f_teeth":
		await g.talk([["There's the one glass now. It's a bit of a squeeze. Nobody's complaining.", "Clack. ...Clack clack.", "Somebody's put a very small umbrella in it.", "There's a comb beside it. You still don't know. You've decided not to ask."][all.today() % 4]])
		return true
	const AFTER := {"Reggie": "We've come to an arrangement. Sundays. The teeth chaperone. I've moved the spoons nearer together. It's for the symmetry.", "Mavis": "He's a lovely talker, dear. I turn it down a bit, and it's like the sea."}
	var who := id.trim_prefix("@")
	if not AFTER.has(who) or who in st().get("said", []) or int(st().day) == all.today(): return false
	G.flags.favors[key].get_or_add("said", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true
