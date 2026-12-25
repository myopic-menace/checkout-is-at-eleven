extends Favor
## The one thing that isn't on Walt's list. It's what's left when everything's mended.

const HEADS := ["THINGS THAT ARE RIGHT WITH IT", "THURSDAY: THE DRIP", "WILL DO FOR NOW. W."]


func _init() -> void:
	done_ = "Mended everything. Nearly"
	steps = [
		{"goal": "See Walt. The list's done, and he isn't", "at": "@Walt", "do": _washer},
		{"goal": "See if the drip bothers Maureen", "at": "@Maureen", "do": _drip},
		{"goal": "Tell Walt what Maureen said", "at": "@Walt", "do": _thursday}]


func opens() -> bool: return G.day > 3 and s.fixup.many() == Fixup.JOBS.size()


func dress() -> void: if over(): add("f_list", Vector3(67.0, 0, 17.4), 0, {"t": HEADS[int(st().get("head", 0))]}, "f_list", "The other side of the list")


func _washer(id: String) -> void:
	if int(G.flags.get("pencil", 0)) < Fixup.PENCIL.size():
		await s.fixup._pocket(int(G.flags.get("pencil", 0)), Fixup.PENCIL.size())
		await g.talk(["You read them all, one after another. It takes a while to see it. She wasn't mending things. She was loosening them, so he'd have to come back.", ["Walt", "And he knew. Wrong screws. The man was a genius."]])
	await g.talk([["Walt", "There's one more. It isn't on the list. I never put it on the list."], "He opens his hand. There's a small rubber ring in it. It's gone shiny, from being in a pocket.",
		["Walt", "I only came here to fix a faucet. The one in the lobby washroom. It's one washer. It's a ten-minute job."], ["You", "How long have you had it?"], ["Walt", "I bought it on the way."], ["Walt", "It's just that if I mend that, I've mended everything. And then I'm a man with a toolbox in somebody else's motel."],
		["Walt", "You couldn't ask Maureen, could you? Don't ask her. Only see if the drip bothers her."]])
	if int(G.flags.get("pencil", 0)) < Fixup.PENCIL.size(): G.flags["pencil"] = Fixup.PENCIL.size()
	got(id)


func _drip(id: String) -> void:
	await g.talk([["You", "Does that faucet bother you? The one that drips?"], ["Maureen", "What faucet? ...Oh. You mean Walt's faucet."]])
	var i := await g.ask("Maureen", "Why? What's he said?", ["He's had the washer all along.", "He thinks he'd have to leave.", "Did you ever loosen it?"])
	await g.talk([["Maureen", ["Of course he has. It's in his left pocket. He pats it when he's nervous.", "Leave? And who'd be standing on a ladder just where I want to walk?", "...I don't know what you mean, love."][i]], "She looks at the office door. She looks at you. Then she opens the drawer under the bell.", "There's a wrench in it. It's a very small one, and the handle's worn to the shape of her hand.",
		["Maureen", "Every March. A quarter turn. He will keep tightening it."], ["Maureen", "You tell him it's a disgrace. Tell him it kept me up all night. Tell him I'll expect him Thursday."]])
	got(id)


func _thursday(id: String) -> void:
	await g.talk([["You", "She says it's a disgrace. It kept her up all night. She's expecting you Thursday."], ["Walt", "...Thursday."], "He says it the way other people say \"Paris\".", ["Walt", "She'll want it looked at properly, then. I'd better not rush it. That could be a two-Thursday job."],
		"He turns the list over. It's a door, so there's a whole other side to it."])
	var i := await g.ask("Walt", "What'll I put at the top?", ["Things that are right with it.", "Thursday: the drip.", "\"Will do for now.\""])
	Sound.play("thud", -8.0)
	await g.talk([["He writes it up. He does the letters twice. Under it he puts, \"1. The drip.\"", "He writes it up, and underlines Thursday. He's never underlined anything. He's got nothing on the other side that's underlined.", "He writes it up in flat pencil, and he signs it with a W, about as big as the A."][i], "Then he hangs the washer on a nail beside it, where anybody could find it. If there was ever any hurry.",
		"You go by the lobby on your way back. Drip, it says. You get as far as eleven before it says it again."])
	g.tip(11.0)
	g.postcard()
	got(id, {"head": i})


func pressed(id: String) -> bool:
	if id != "f_list" or not over(): return false
	await g.talk([["\"%s.\" There's only the one thing under it. \"1. The drip.\"" % HEADS[int(st().get("head", 0))].trim_suffix("."), "Somebody's added a line, very small, in ink. \"2. The gate. It's stopped squeaking. See to it. M.\"", "The washer's still on its nail. There's a bit of ribbon on it now. Nobody knows anything about any ribbon."][all.today() % 3]])
	return true
