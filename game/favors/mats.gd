extends Favor
## Every doormat on Hem Street has gotten up in the night and laid down at somebody else's door.
## What's where is kept with the rest of it: "at" is whose mat is at each door, in the order of Hem.MATS, or -1, and "hand" is whose you've got.

const START := [2, 5, 4, 1, 0, 3] # whose is at whose
const EMPTY := 3 # No. 4's own. It doesn't say anything
const WORDS := ["COME IN", "OH,|IT'S YOU", "I WAS|HOPING"]


func _init() -> void:
	done_ = "Got No. 4 a doormat of its own"
	steps = [
		{"goal": "See what Doris has got against her own front door", "at": "@Doris", "do": _doris},
		{"at": Hem.MATS.map(func(q: Array) -> String: return q[0]), "goals": {}, "goal": "Put the right doormat at every door on Hem Street", "do": _mat},
		{"goal": "See why Doris's mat is at No. 4", "at": "hem4", "later": true, "wait": "The mats on Hem Street are all home. We'll see if they stay there", "do": _knock},
		{"goal": "Take the empty doormat to Kit, for some words", "at": "@Kit", "do": _kit},
		{"goal": "Put the doormat down at No. 4", "at": "hem4", "dark": true, "wait": "The paint on No. 4's doormat has to dry. It'd like to be put down after dark", "do": _down}]


func opens() -> bool: return G.day > 1


func goal(id: String) -> String:
	if n() != 1 or hand() < 0: return super.goal(id)
	return "Find the right door for %s" % ("the empty mat" if hand() == EMPTY else "the mat that says " + Hem.says(hand()))


func hand() -> int: return int(st().get("hand", -1))


## Whose mat is where, just now. All of them where they belong, unless there's been something going on.
func at() -> Array:
	var own := range(START.size())
	if n() == 0 and not (on_now() and opens()): return own
	if n() < 2: return st().get("at", START).map(func(x: Variant) -> int: return int(x))
	if n() == 2 and not waiting():
		own[1] = EMPTY
		own[EMPTY] = 1
	elif n() in [3, 4]: own[EMPTY] = -1
	return own


func on_now() -> bool: return all.on() and all.offered(key)
func words() -> String: return WORDS[int(st().get("said", 0))] if over() else ""


func _keep(what: String, to: Variant) -> void:
	G.flags.get_or_add("favors", {}).get_or_add(key, {})[what] = to
	G.save()


func _doris(id: String) -> void:
	await g.talk([["Doris", "It's my doormat, dear. SHOES OFF. SOCKS WELCOME. It's said that for thirty years."], ["You", "And now it doesn't?"], ["Doris", "I got home last night, and it said NOBODY HOME."],
		["Doris", "So I stood there. I thought, well, it'd know."], ["You", "How long for?"], ["Doris", "I let myself in about ten. I was ever so quiet."],
		["Doris", "They've all been moved, all along Hem Street. It's over the road, dear, down past the cabins. You'd soon see whose is whose. A mat's generally a lot like the person."]])
	got(id)
	s.hem.settle()


func _mat(id: String) -> void:
	var i := s.hem.which(id)
	var l := at()
	if g.robot != null: l = range(START.size())
	else:
		var here: int = l[i]
		var with := hand()
		var it := "" if here < 0 else "There's nothing written on it at all. It's very clean." if here == EMPTY else "\"%s\"" % Hem.says(here)
		if with < 0:
			if await g.ask("You", it, ["Pick it up.", "Leave it there."], 1) != 0: return
			with = here
			here = -1
			Sound.play("rustle", -8.0)
		else:
			var mine := "the empty one" if with == EMPTY else "\"%s\"" % Hem.says(with)
			if await g.ask("You", "There's a clean patch, where a mat goes." if here < 0 else it, ["Put down %s." % mine if here < 0 else "Swap it for %s." % mine, "Leave it."], 1) != 0: return
			var had := here
			here = with
			with = had
			Sound.play("clunk", -14.0, 0.7)
			g.bark(Fresh.of(["(It lies down flat. It knows this step.)", "(It fits the clean patch, to the inch.)", "(It gives a small puff of dust, and it's home.)"] if here == i else ["(One corner won't lie down.)", "(It lies there like a guest.)", "(It's the wrong size for the clean patch.)"]))
		l[i] = here
		_keep("hand", with)
	_keep("at", l)
	s.hem.settle()
	if l != range(START.size()): return
	for k: Array in Hem.MATS: got(k[0])
	s.hem.settle()
	await g.talk(["That's all six, and they're all lying flat.", "No. 4's is the one with nothing on it. There never has been. Nobody lives at No. 4."])


func _knock(id: String) -> void:
	await g.talk(["It's Doris's mat again. It's been put down very straight. Somebody's brushed it.", "Nobody's lived at No. 4 for years. The windows have been washed, all the same.", func() -> void: Sound.play("thump", -8.0, 1.4), "You knock. The porch light comes on.", ["You", "...Was it you? With all the mats?"], "The porch light goes off."])
	var i := await g.ask("You", "It's a house. It's hard to know where to look.", ["\"Nobody's cross.\"", "\"It was very neatly done.\"", "\"Which one did you like best?\""])
	await g.talk([["It comes back on. About halfway.", "It comes back on. It's a bit pinker than it was.", "It comes back on, and it shines on SHOES OFF. SOCKS WELCOME. Then it shines on you, to see if that was all right."][i],
		"You go and get its own mat, from outside Doris's. You turn it over, in case. There's nothing on that side either.", ["You", "You wanted to know what the other ones said."], "Somewhere inside, a floorboard says a very small yes.", ["You", "I know somebody who does lettering."]])
	got(id)
	s.hem.settle()


func _kit(id: String) -> void:
	await g.talk([["Kit", "A doormat with nothing on it. That's not a doormat. That's a shy rug."], ["You", "It's for No. 4."], ["Kit", "Nobody lives at No. 4."], ["You", "I think that's what it's upset about."], ["Kit", "..."], ["Kit", "There's room for a couple of words. What's it want to say?"]])
	var i := await g.ask("You", "What does it want to say?", ["\"COME IN.\"", "\"OH, IT'S YOU.\"", "\"I WAS HOPING.\""])
	await g.talk([["Kit", ["Plain. You can't go wrong with plain. I'll give the C a bit of a curl.", "That's the nicest one I've ever done. I've done FIVE DOLLARS OR BEST OFFER.", "Hoping what? ...No. No, I've got it. That's all of it, isn't it?"][i]],
		"Kit gets the good brush out from under the register. It takes a while. A customer comes in, and gets shushed.", ["Kit", "There. Let it dry. Don't put it down till dark, it'll want its light on."], ["You", "What do I owe you?"], ["Kit", "I've got a price for everything in this shop, and I can't find one for that."]])
	got(id, {"said": i})


func _down(id: String) -> void:
	await g.talk(["You put it down. You get it straight. You stand back, so the house can see.", "The porch light comes on. Then there's one in the hall."])
	Sound.play("key", -4.0)
	g.postcard() # before it's saved, or stopping halfway in would lose it
	got(id)
	s.hem.settle()
	await g.talk(["The lock turns over. It takes it a couple of tries. It's been a long time, and it's nervous.", "The door's open.", ["You", "Is it all right if I...?"], "You look down. The mat's already answered that."])


func news() -> Array:
	if not over() or all._since(int(st().get("day", 0))) != 1: return []
	return ["THE YAWNER. No. 4 Hem Street is open. Nobody lives there. They say it's a lovely host.", "DOORMATS BACK. \"I knew it wasn't me,\" says owner of doormat.", "WANTED: one more coat hook. Apply to No. 4. Just knock."]
