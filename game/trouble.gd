class_name Trouble
extends RefCounted
## Small things that go wrong in town, and somebody who'd be glad of a hand. Nobody has to: it'll have blown over by the morning.
## It's every other day or so. What's wrong is in G.flags.trouble: {k, who, seed, day, done}.
## Seeing to it is a list of steps in town, called "o_..." like the ones for putting a dream back (see loose.gd).

var g: Game
var s: Story
var r: Rounds
var _nodes: Array = []
var _t := 0.0
var _load: Node3D # the big thing that's being pushed
var _hid: Array = [] # [node, where]
var _next := 0.0
var _race := {}

## [whose trouble it is, what the morning says, what they say, what they say afterwards]
const ALL := {
	"lights": ["Walt", "All the lights have gone out.", "Something's had the plugs out. All the plugs. It's dark as a boot. There's three of them, up and down the street. You couldn't push them back in?", "There she goes. Don't ask me what's on that circuit. I think it's the sky."],
	"washing": ["Doris", "The laundry's made a run for it.", "I only turned my back, dear. I'd hung them all out, and they looked at each other, and they went. Would you?", "That's all of them. I'll use the good clothespins."],
	"gnomes": ["Gil", "Gil's gnomes are playing hide and seek.", "They've got out. The gnomes. They're hiding. They think it's funny. You can hear them giggling when you're close. It goes right through me.", "All present. That one's not mine, but he can stay."],
	"cases": ["Nell", "There's a tour bus in, and nobody's carried anything.", "Three suitcases at the bus stop, and somebody's been clever with the labels. They're not numbers. They're sums. Could you see them to the right doors?", "All in the right rooms. I've had a word with whoever does the labels. He's five."],
	"plates": ["Bev", "Bev's short of a pair of hands.", "Hon! I've got eleven plates for the pool, and Mae's only got the two arms. Can you walk and hold still at the same time?", "Look at that. I'd have you on the floor any day. I mean serving."],
	"quiz": ["June", "June's testing the staff.", "I'm grading the staff for general knowledge. It's for the review. Three questions. Don't look at the postcard rack, it doesn't know either.", "I shall put \"well informed\". I've never put that before. I've had to look up how to spell it."],
	"stray": ["Lou", "There's something big in the road.", "It's just standing there. I've asked it nicely. It wants a push, down to the bus stop. There's one along at noon.", "It's in the line. It let a lady go first."],
	"card": ["Pim", "It's somebody's birthday.", "It's %s's birthday and nobody's signed the CARD! I'd do it, but they can read my writing, so they'd know! Can you get three people?", "That's the best card there's ever been. I drew the goose."],
	"pairs": ["Doris", "The socks have been shuffled.", "They were in twos, dear, and then somebody opened a window. You've got young eyes.", "Every one of them's got somebody. I'll just be a minute. It's the steam."],
	"race": ["Leon", "Leon's looking for somebody to beat.", "Around the flags! You and me! There's five of them! I've been stretching since six!", ""],
	"jars": ["Gil", "Gil's shelf has come down.", "The air's all over the floor! I mean the jars are. The air's all right. Could you stack them? I shake.", "Seven high! I'll put a rope around it and charge."],
	"chop": ["Mae", "There's soup for forty, and one Mae.", "There's a tour bus wants soup. If you do the chopping, I'll do the worrying. It goes better to a tune.", "That's soup. That's about the most soup there's ever been."],
	"pears": ["Kit", "It's raining fruit on the gift shop.", "There's fruit coming off the roof. I don't sell fruit. We don't have a tree. Here's a basket. I'm not going out there.", "I'll put a sign up. FRUIT, it'll say. MIND."],
	"tune": ["Mavis", "Mavis is one voice short.", "We have a choir, dear, and nobody to be the other bit. You only have to sing back what they sing. I'd do it, but I'm all the first bit.", "Oh, that was lovely. I'd have cried, but it'd get in my ears."]}
## And when it's happened to them before: [what they say, what they say afterwards]. After that they take turns with the first lot.
const AGAIN := {
	"lights": ["They're out again. I followed the cord this time. It goes into the ground, and then there's a tug. Same three plugs. Let it let go first.", "There. I've put a note on the socket. PLEASE ASK."],
	"washing": ["It's the same sheets, dear. They had such a nice time. They've told the pillowcases.", "I've hung a few up nearer the road. So they can see it."],
	"gnomes": ["They want a rematch. They sent me a note. It says I'm not allowed to play, because I worry.", "All present. The one that isn't mine's brought a friend."],
	"cases": ["Another bus, sugar. Same boy on the labels. He's had a birthday since. They've gotten harder.", "All in the right rooms. He's gone very quiet. I think that's respect."],
	"plates": ["That table's back, hon. It wasn't the food. It was the walk. They want to see the walk again.", "They clapped. Nobody claps when I do it."],
	"quiz": ["I've revised the test. I found that I knew the answers, and that can't be right.", "\"Well informed, again.\" I've underlined \"again\"."],
	"stray": ["There's another one. I think they talk. I think somebody told it the bus stop was nice.", "That's two I've put on that bus. You'd think one of them would write."],
	"card": ["It's %s's birthday! I know there was one before! People have them ALL THE TIME! I've got a list now!", "That's even better than the last one. I drew the goose. He's older."],
	"pairs": ["I think they've had a dance, dear. Don't laugh. There was music coming out of the drawer.", "All back with their own. One or two of them looked over their shoulder."],
	"race": ["The flags! Again! I've been learning to go slow! I'm really good at it! I want to see if I can still go fast!", ""],
	"jars": ["It wasn't the shelf this time. It was me. I opened one, to check. It was a Sunday in there, and I sat down on the shelf.", "Seven high. I've moved the rope back a bit. For me."],
	"chop": ["That tour bus is back for the soup. They drove around the block first, so it'd be a surprise. Grab a knife.", "They asked what's in it. I said, company."],
	"pears": ["It's doing it again. I put up a sign that said MIND, and it minded. It waited till I'd gone in.", "I've put a bowl on the roof. If it's going to drop in, it can drop in there."],
	"tune": ["We've left your place empty, dear. We tried it without. It sounds like a house with a door open.", "There. That's the door shut. It's warmer already."]}
## The same, when it's their day off or they're out of town. Then it's Maureen's to see to: [what's said about it, what's said when it's done]
const MINDING := {
	"lights": ["Walt's away, love, and it's black as a hat out there. It's only plugs. There's three. I'd go, but somebody ought to stand here and say \"oh dear\".", "Look at that. I'd forgotten we had a street."],
	"washing": ["It's Doris's day off, love, and the sheets know it. They're halfway to the road.", "I'll fold them. I can't do it like Doris. I'll do it with the light off."],
	"gnomes": ["Gil's away, and they've got wind of it, love. They're all over the street, giggling. I've been shushed by a wheelbarrow.", "All in. I won't say a word to Gil. They will."],
	"cases": ["Nell's off, so it's me on suitcases, love. The labels are SUMS. I did one on my fingers, and I ran out of fingers.", "You're a marvel. I'd have just put them all in Room 1, and had a cry."],
	"plates": ["Bev's away, love, and I said I could carry eleven plates. I can say it. I can't do it.", "Eleven! And not one on the floor! I'll tell Bev it was me. No, I won't. I'll tell everybody."],
	"quiz": ["June's left us a test, love. For while June's gone. There's three. It says I'm not to help, and I'm not to make that face.", "I'll slide it under June's door. I've drawn a little star on it. It said not to."],
	"stray": ["Lou's off, love, and there's something standing in the road. I've waved a towel at it. It took the towel. It wants to be down by the bus stop.", "It's in the line. It's still got my towel. It can keep it."],
	"card": ["It's %s's birthday, and Pim's not here to boss us, so nobody's signed the card! Can you get three people, love? Don't say who for. I always say who for.", "That's a lovely card. I've signed it twice. One's for Pim."],
	"pairs": ["Doris is away, and I've dropped the socks, love. I've tried. I've married a stripe to a spot. I don't think it'll last.", "Every one! I'll put them away before I touch them."],
	"race": ["There's somebody out there in goggles, love, by the flags, looking for a race. I said I had a phone call. Would you?", ""],
	"jars": ["Gil's shelf's come down, love, and Gil's not here. I said I'd watch it. I did watch it. It was very quick.", "Seven high. Nobody breathe. Well. That's rather the point of them."],
	"chop": ["Mae's away, there's a tour bus, and I've told them there's soup, love. There's a carrot. There's a knife. There's you.", "That's soup! I've never been in charge of soup! It went to my head! It's in my hair!"],
	"pears": ["Kit's away, and it's raining fruit on the shop, love. I looked up to see where from, and got a pear. Take the basket. Take a hat.", "I'll do a crumble. I'll do nine crumbles."],
	"tune": ["The choir's here, love, and Mavis isn't. They need somebody to sing it back. I tried. They were very nice about it. They asked if I'd like to hold the coats.", "Oh, love. I held the coats so tight."]}
const STRAYS := [["cow", "a cow", 1.0], ["dinosaur", "a dinosaur", 0.6], ["d_piano", "a grand piano", 0.8], ["tractor", "a tractor nobody's driving", 0.8], ["d_bigtom", "a tomato", 0.5], ["statue", "a statue of somebody", 0.8], ["d_teapot", "a teapot", 0.0]]
const CASES := [["Half of a dozen, and then the one after that.", 7], ["As many as a spider's got legs.", 8], ["Two, and two more, and a bit of thinking, and take away one.", 3], ["All your fingers. Not the thumbs. And then the thumbs.", 10], ["A cat's lives.", 9], ["A dozen. I got bored.", 12], ["A handful.", 5], ["Wheels on a car. One car.", 4], ["Sides on a snowflake.", 6], ["Moons you can see from here.", 1], ["Socks, if you're lucky.", 2]]
const SIGNING := ["Whose is it? Ooh. Give it here.", "Is it that time already? Do you have a pen? Not that pen.", "Don't look. It's bad luck to watch somebody be thoughtful.", "How old? No. I'll put \"again\".", "Where's everybody else signed? I'll go in the corner. I like a corner.", "How do you spell \"happy\"? I know how. I only want to see if you do."]
const SIGNED := ["I put \"Many happy returns\". Then I thought about it, and I put \"but not of the toaster\".", "I've done a drawing. It's a horse. It's a chair now.", "I put my name. Then I put it again, in case they didn't believe me.", "\"To whoever it is.\" There. That's from the heart.", "I wrote the inside of a joke. The outside of it's on last year's.", "I've signed it from my cat. I don't have one. It'll give them something to ask about.", "I put \"You don't look it\". I didn't say what.", "I pressed too hard. It's on the next six cards as well."]


var _well := 0.0 # something over, for doing it well. It's paid with the rest
func now() -> Dictionary: return G.flags.get("trouble", {})
func waiting() -> bool: return not now().is_empty() and not now().get("done", false) and int(now().day) == r.season.rested() and s.now.get("id", "") == "rest" and not r.day.on()
func on() -> bool: return G.flags.get("fixing", false) and not now().is_empty()


## What's gone wrong today, if anything has.
func deal() -> void:
	G.flags.erase("trouble")
	var n := r.season.rested()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("trouble%d%s0" % [n, G.called])
	var odds := 0.5 if n >= 3 else 0.0
	var asked: String = G.flags.get("box_pick", "") # somebody's put it in the box
	G.flags.erase("box_pick")
	if rng.randf() >= odds and asked == "": return
	var had: Array = G.flags.get("troubles", [])
	var l := ALL.keys().filter(func(k: String) -> bool: return not k in had)
	var k: String = l[rng.randi() % l.size()] if not ALL.has(asked) else asked
	had.append(k)
	while had.size() > 9: had.pop_front() # not the same one again for a good while
	G.flags["troubles"] = had
	G.flags["trouble"] = {"k": k, "seed": rng.randi() % 1000000, "day": n, "done": false, "mine": asked != ""}


func who() -> String:
	if on() and now().has("by"): return now().by # whoever you said yes to, also before there's a town to find them in
	var w: String = ALL[now().k][0]
	if s.town.p and s.town.p.folk.has(w) and r.loose._of(w).is_empty(): return w
	return "Maureen"


func morning() -> void:
	if not waiting(): return
	if now().get("mine", false):
		await g.talk([["Maureen", "You'll never guess, love. %s" % ALL[now().k][1]], ["You", "No!"], ["Maureen", "I couldn't believe it. I said so. I said it twice, in case. %s is the one to see." % who()]] if who() != "Maureen" else [["Maureen", "You'll never guess, love. %s I couldn't believe it. I said so. I said it twice, in case." % ALL[now().k][1]]])
		return
	await g.talk([["Maureen", ["%s", "You'll want to know. %s", "I don't want to worry you. %s", "It's started. %s"][int(now().seed) % 4] % ALL[now().k][1]], ["Maureen", "%s is the one to see. If you have a minute. It'll have blown over by tomorrow." % who() if who() != "Maureen" else "I'm the one to see. If you have a minute."]])


func errand() -> Array: return ["@" + who()] if waiting() else []
func notes() -> Array: return [["%s See %s" % [ALL[now().k][1], who()], false, "trouble"]] if waiting() else []


func chat(w: String) -> bool:
	if on() and s.now.get("id", "").begins_with("o_"): return false
	if not waiting() or w != who(): return false
	var q: Array = ALL[now().k]
	var said: String = _theirs()[0] if w == q[0] else MINDING[now().k][0]
	if now().k == "card":
		if now().get("folk", []).any(func(f: String) -> bool: return not s.town.p.folk.has(f) or not s.town.p.folk[f].visible): now().erase("folk") # you've been asked before, and one of them's gone home since
		said = said % _whose()
	var card: Array = now().get("folk", [])
	await g.talk([[w, said]])
	if await g.ask("You", "It'd only take a few minutes.", ["Leave it with me.", "Not just now."], 1) == 1: return true
	now()["by"] = w
	G.flags["fixing"] = true
	G.flags.erase("stood")
	for them: String in card + [w]: r.loose.hold(them)
	for f: String in G.flags.keys(): if f.begins_with("o_"): G.flags.erase(f)
	add_steps()
	s.n = s.index["o_0"]
	await s.begin_step()
	return true


func _again() -> bool: return int(G.flags.get("trouble_n", {}).get(now().k, 0)) % 2 == 1
func _theirs() -> Array: return AGAIN[now().k] if _again() else ALL[now().k].slice(2)


## Whether it's dark because of it.
func dark() -> bool: return not now().is_empty() and now().k == "lights" and not now().get("done", false) and int(now().day) == r.season.rested() and s.now.get("id", "").left(2) in ["re", "o_"]


## What the light goes by.
func hour() -> float: return 21.0 if G.place == "town" and dark() else G.hour


## How much of a lamp's on. Each plug's a third of the street.
func dim(x: float) -> float:
	if G.place != "town" or not dark(): return 1.0
	var plug := "o_plug%d" % (0 if x < 44.0 else 1 if x < 77.0 else 2)
	return 1.0 if s.now.id != "rest" and not s.town.p.things.has(plug) else 0.08


func _rng(k := 0) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(now().seed) + k
	return rng


## Spots all over town, one to an area.
func _all_over(n: int, k := 0) -> Array:
	var rng := _rng(k)
	var taken := []
	var l := range(Loose.AREAS.size())
	var out := []
	for i in n: out.append(r.loose._spot(rng, l.pop_at(rng.randi() % l.size()) if not l.is_empty() else rng.randi() % Loose.AREAS.size(), taken, 5.0))
	return out


# ---------------------------------------------------------------- seeing to it

func add_steps() -> void:
	r.loose.drop_steps()
	var out := []
	var w := who()
	match String(now().k):
		"lights": out = [{"goal": "Push the plugs back in", "sub": "Follow the fizzing.", "at": ["o_plug0", "o_plug1", "o_plug2"], "verb": "Push it in", "start": _put.bind("o_plug", 3, "d_plug", {}, 0.5, "A plug"), "do": _plug}]
		"washing": out = [{"goal": "Catch the laundry", "sub": "It's got a head start, and legs.", "start": _wash, "live": func(dt: float) -> bool: return r.chase != null and r.chase.tick(dt), "bot": func() -> Vector3: return r.chase.nearest() if r.chase else g.you.position, "arrow": func() -> Vector3: return (r.chase.nearest() if r.chase else g.you.position) + Vector3(0, 1.8, 0)}]
		"gnomes": out = [{"goal": "Find the gnomes", "sub": "Listen for the giggling.", "start": _hide, "live": _seek, "bot": _nearest_gnome}]
		"cases":
			var rng := _rng()
			var l := range(CASES.size())
			for i in 3:
				var q: Array = CASES[l.pop_at(rng.randi() % l.size())]
				out.append({"goal": "Fetch a suitcase", "sub": "By the bus stop.", "at": "o_case%d" % i, "verb": "Pick it up", "start": _cases.bind(i), "do": _lift})
				out.append({"goal": "\"%s\"" % q[0], "sub": "Which room's that, then?", "at": range(1, 13).filter(func(n: int) -> bool: return n != 11).map(func(n: int) -> String: return "door%d" % n), "one": true, "right": "door%d" % int(q[1]), "hide": true, "verb": "Knock", "do": _deliver.bind(int(q[1]))})
		"plates": out = [{"goal": "Take the plates off Bev", "at": "@" + w, "do": _play.bind("plates")}]
		"quiz": out = [{"goal": "Answer %s's questions" % w, "auto": true, "do": _quiz}]
		"stray": out = [{"goal": "Push %s to the bus stop" % STRAYS[_stray()][1], "sub": "Get behind it, and lean.", "start": _put_stray, "live": func(dt: float) -> bool: return r.loose.herding(_load, BUS, dt), "bot": func() -> Vector3: return s.behind(_load, BUS, 2.4), "arrow": func() -> Vector3: return (_load.position if is_instance_valid(_load) else g.you.position) + Vector3(0, 3.0, 0)}]
		"card": out = [{"goal": "Get the card signed", "sub": "Don't tell %s." % _whose(), "at": _signers().map(func(q: String) -> String: return "@" + q), "do": _sign}, {"goal": "Give %s the card" % _whose(), "at": "@" + _whose(), "do": _give}]
		"race": out = [{"goal": "Beat %s around the flags" % _rival(), "sub": "Five of them, in order. GO!", "start": _line_up, "live": _racing, "bot": func() -> Vector3: return _flag(), "arrow": func() -> Vector3: return _flag() + Vector3(0, 3.0, 0), "do": _raced}]
		_: out = [{"goal": "Give %s a hand" % w, "auto": true, "do": _play.bind(now().k)}]
	if not now().k in ["race", "quiz", "card", "plates", "pairs", "jars", "chop", "pears", "tune"]: out.append({"goal": "Tell %s it's done" % w, "at": "@" + w, "do": _done})
	else: out[-1]["do"] = _and_done.bind(out[-1]["do"])
	r.put_out(out)


func _and_done(id: String, first: Callable) -> void:
	await first.call(id)
	await _done(id)


func _done(_id: String) -> void:
	var w := who()
	var said: String = _theirs()[1] if w == ALL[now().k][0] else MINDING[now().k][1]
	var again := _again() # there's only so many times you can find out who was behind it
	var times: Dictionary = G.flags.get_or_add("trouble_n", {})
	times[now().k] = int(times.get(now().k, 0)) + 1
	now()["done"] = true
	G.flags.erase("fixing")
	G.flags["troubles_done"] = int(G.flags.get("troubles_done", 0)) + 1
	clean()
	g.stage.relight()
	if said != "": await g.talk([[w, said]])
	if not again and w == ALL[now().k][0] and has_method("_after_" + String(now().k)): await call("_after_" + String(now().k), w)
	var more: Array = [[w, ["That was one of yours, wasn't it? I could tell. It was so tidy.", "Who'd think of a thing like that? ...I put \"ooh\" on the back.", "I acted surprised. Did you see? I did it with my eyebrows."][int(now().seed) % 3]]] if now().get("mine", false) else s.favors.of("box").hint(int(G.flags.troubles_done), w)
	if not more.is_empty(): await g.talk(more)
	g.tip(4.0 + int(now().seed) % 7 * 0.5 + _well)
	_well = 0.0
	if int(G.flags.troubles_done) % 5 == 0: g.postcard()
	var by_hand: bool = s.now.has("at") # those don't go on to the next one by themselves, once this one's gone
	r.loose.drop_steps()
	s.now = {}
	s.n = s.index["rest"] - 1
	if by_hand:
		s.n += 1
		await s.begin_step()


# ---------------------------------------------------------------- what was behind it. It's never what it looked like

func _after_lights(w: String) -> void:
	await g.talk([[w, "Look at these plugs, though. Somebody's been chewing. Very small. One tooth."], "There's a note stuck to the last one. It's stuck on with something shiny. It goes on for a yard and a half, and it only says six words.", "\"THERE'S A STAR BEHIND YOUR LIGHTS.\""])
	var i := await g.ask(w, "...That's the snail's writing. What do I do about that?", ["Put them all off again.", "Leave one off.", "Blame the toaster."])
	await g.talk([[[w, "Just for a minute, then."], [w, "Mine. I'll leave mine off."], [w, "The toaster's got two slots. It'd be two teeth. ...I'll leave mine off."]][i],
		["One minute, the whole street, dark as a pocket. Nobody complains. They're all looking up.", "Walt takes the bulb out of his own porch, and puts it in his hat.", "Walt takes the bulb out of his own porch, and puts it in his hat."][i], "On the wall by the laundry, somebody very small has stopped halfway up. It'll be there all night. It's the best seat in the house."])


func _after_washing(w: String) -> void:
	await g.talk([["You", "They were all going the same way. West."], [w, "Well, of course, dear. It's sheets. They see a bit of wind, and they think they're sails."], "She hangs them all up again, except one. She takes that one around the end of the building, where there's nothing in front of it but the sky.", [w, "That one led. I know its sort. It only wants to have a look."], "It fills up, all the way to the corners. It doesn't go anywhere. It leans."])


func _after_gnomes(w: String) -> void:
	if s.favors.of("gnome").over():
		await g.talk([["You", "Who were they hiding from?"], [w, "Him. Green hat. He says he's counting for everybody now."], "\"Four thousand and nineteen,\" says somebody, into the side of the stand.", [w, "They'll never be found at all, at this rate. They're thrilled."]])
		return
	await g.talk(["You count them. You found five. There's six.", ["You", "Who's that?"], [w, "Never seen him before in my life."], "The sixth one's got a little suitcase, and bus dust on his boots. He's very pink.",
		["You", "Did you want to be found, too?"], "He nods so hard that his hat goes over his nose. You go around the corner, and count to ten, and come back. He's behind his suitcase.", ["You", "Found you."], "He has to sit down."])


func _after_cases(w: String) -> void:
	await g.talk([[w, "He's done one more. It's for his grandma's case. He says nobody'll ever get it."], "It's a label, in crayon. \"HOW MANY SLEEPS TILL WE HAVE TO GO HOME.\""])
	var i := await g.ask(w, "It isn't a room. So the case can't go up, and they can't unpack, and then they can't pack. He's thought it all through.", ["\"One more than yesterday.\"", "\"I can't do that one.\"", "\"What does he want it to be?\""])
	await g.talk([[w, ["That goes up. That goes up every day. Oh, he's going to love you.", "That's what I said. He shook my hand. Five years old. He said, \"Nobody can.\"", "A hundred. I asked. That's the biggest one he's got."][i]], "She writes it on the label. She puts the case behind the desk, where nobody'll think to look for it till Sunday."])


func _after_plates(w: String) -> void:
	await g.talk([["You", "There were eleven plates. There's ten people at the pool."], [w, "Is there?"], ["You", "I counted them. I had to walk around them."], [w, "Then I guess there's one over."], "She pulls out a stool with her foot. There's a fork by it already. There was a fork by it when you came in.", [w, "I've seen you eat, hon. Standing up, out of a napkin, looking at a door. Sit."]])


func _after_quiz(w: String) -> void:
	await g.talk([[w, "There's a fourth question. It isn't marked."], "She turns to the back of the notebook, and doesn't look up."])
	var i := await g.ask(w, "In your experience. Does anybody read them? The reviews.", ["I read all of them.", "Maureen can do them by heart.", "Otis reads them to the ice machine."])
	await g.talk([[w, ["I see. All of them.", "By... which one? The one with the towels? I was rather pleased with the towels.", "And what does it say?"][i]], ["She writes that down. She underlines it, and then goes over the underline.", "She doesn't write that down. She just holds the pencil for a while.", "\"More,\" you say. She writes that down. She gives it a page to itself."][i], [w, "Correct."]])


func _after_stray(w: String) -> void:
	var k := int(G.flags.get("sent_on", 0))
	G.flags["sent_on"] = k + 1
	if k % 2 == 1:
		await g.talk([[w, "There's a card come. No stamp. It's from the last one."], "It's a picture of a field. There's nothing in it but grass, and a whole lot of sky, and a few things standing about that you'd know anywhere.", "On the back it says, \"THERE'S STILL ROOM.\"", [w, "I keep going to throw it out. I've got it on the wall."]])
		return
	await g.talk([[w, "That's the fourth this month. They all take the same bus. So I asked the driver where they get off."], ["You", "Where?"], [w, "Field. Middle of nowhere. He says there's nothing there. He says that's what they like about it."], [w, "You spend your life in somebody's way. And then there's a whole field, and you're not."], "The bus comes. It kneels right down, till the step's on the road. It isn't in any hurry."])


func _after_card(w: String) -> void:
	await g.talk([["You", "%s says it isn't anybody's birthday." % _whose()], [w, "..."], [w, "I look in the mailboxes. For the press. And if somebody hasn't had any mail for a really long time, it's their birthday."], ["You", "Who decides that?"], [w, "Me. I'm the editor."]])
	var i := await g.ask("You", "There's something you'd like to know.", ["\"When's yours, Pim?\"", "\"Who does you?\""])
	await g.talk([[w, ["It was Tuesday. It's fine. I put it in the paper. Page nine.", "Nobody. I'd know my own writing."][i]], "You don't have a card. You've got a clean towel. You fold it over, and over again, and stand it up, and put a mint on top.", [w, "Is that a cake?"], "Pim holds it in both hands the whole way home, like something that might go out."])


func _after_pairs(w: String) -> void:
	await g.talk([["You", "There's one left."], [w, "There's always one left, dear. That's Gordon."], ["You", "Where's the other one?"], [w, "Oh, there isn't another one. He came like that. He's never lost anybody. He just comes to the sorting because he likes the company."], "She puts Gordon back on top of the machine, where he can see."])


func _after_race(w: String) -> void:
	await g.talk([[w, "I time it, you know. Every day. I'm a second slower than I was in March."], ["You", "Who's got the watch?"], [w, "Ron! He's on the phone! He's got flags at his end. We both say GO."], "He's had the receiver in his hand the whole way around. It isn't plugged in to anything. He holds it to his ear.",
		[w, "He says he won. He always says he won."], [w, "He's got a bad hip, has Ron. You can hear it. I've never said."]])


func _after_jars(w: String) -> void:
	await g.talk([[w, "Hold on. This one's empty."], ["You", "They're all empty, Gil."], [w, "No. They've got air in. This one's empty. The lid's come off."], "He turns it around to read the label, and then he turns it around again, so that you can't. You've seen it. It says, \"THE DAY THE HOUSEKEEPER CAME. NOT FOR SALE.\""])
	var i := await g.ask(w, "It'll be all over the lot by now.", ["Breathe in.", "Wave the jar about, quick.", "What did it smell of?"])
	await g.talk([["You both breathe in, as far as it goes.", "He waves it about. He gets a good lot of Tuesday, and a fly.", "\"Lemon,\" he says. \"And somebody about to turn around and get back on the bus.\""][i], [w, "...Yeah. That's it. That's the one."], "He puts the lid back on, tight, and doesn't say what he thinks he's got."])


func _after_chop(w: String) -> void:
	await g.talk([["You", "Where are the forty people?"], [w, "There's just the driver. The rest are asleep on the bus. They drove all night, so they could come and sleep here, and they couldn't wait."], "He's carrying the bowls out, two at a time, and putting them down by the seats, and not waking anybody.", [w, "Forty bowls of soup, and nobody to say if it's any good."], [w, "...You can hear them smiling, though. If you stand by the wheel."]])


func _after_pears(w: String) -> void:
	await g.talk([[w, "I've been up the ladder. There's a squirrel up there. With a table. There's a cloth on it."], ["You", "A table?"], [w, "It's a shop. It's got a little sign. Everything's cheaper than mine."], [w, "I bought a pear. It gave me the right change."]])


func _after_tune(w: String) -> void:
	await g.talk([[w, "How many of us did you make it, dear?"], ["You", "Four. And me. Five."], [w, "I made it six."], "You both listen. It's coming up through the vent. It's about an octave below anything you've ever met.", [w, "Fast asleep, and dead on the note. I wouldn't tell it. It'd only get shy."]])


func clean() -> void:
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_nodes = []
	_hid = []
	_race = {}
	if s.town.p and is_instance_valid(s.town.p): for id: String in s.town.p.things.keys(): if id.begins_with("o_"): s.town.p.remove(id)


func _add(k: String, at: Vector3, turn: float, o: Dictionary, size: float, id := "", name_ := "") -> Node3D:
	var n := s.town.add(k, at.x, at.z, turn, o, {"free": true, "s": size} if id == "" else {"id": id, "name": name_, "free": true, "s": size})
	n.set_meta("always", true)
	_nodes.append(n)
	if id != "": s.town.p.things[id].reach = 2.4
	return n


func _put(id: String, n: int, k: String, o: Dictionary, size: float, name_: String) -> void:
	var l := _all_over(n)
	for i in n: if not G.did(s.now.id + ":" + id + str(i)) and not s.town.p.things.has(id + str(i)): _add(k, l[i], 45, o, size, id + str(i), name_)
	g.stage.relight()


var _fizz := 0.0
## What there is to follow, in the dark.
func tick(dt: float) -> void:
	if g.busy > 0 or not on() or now().k != "lights" or G.place != "town" or s.town.p == null: return
	_fizz -= dt
	if _fizz > 0.0: return
	var far := 99.0
	for i in 3: if s.town.p.things.has("o_plug%d" % i): far = minf(far, ((s.town.p.things["o_plug%d" % i].at - g.you.position) * Vector3(1, 0, 1)).length())
	_fizz = clampf(far * 0.12, 0.8, 3.0)
	if far < 26.0: Sound.play("fizz", clampf(-10.0 - far * 0.6, -26.0, -10.0), randf_range(1.2, 1.5))


func _plug(id: String) -> void:
	Sound.play("fizz")
	g.stage.shake = 0.3
	g.bark(["A third of the street comes on. It looks surprised.", "That was the diner. The jukebox carries on from the middle of a word.", "Something hums. It was humming before. Now it's in tune."][int(id.right(1))])
	s.town.p.remove(id)
	g.stage.relight()
	await g.wait(0.4)


func _wash() -> void:
	if r.chase and not r.chase.left.is_empty() and is_instance_valid(r.chase.left[0][0]): return
	var n := 6 + int(now().seed) % 3
	var kinds := [["d_oddsock", {"n": 0}, 1.3], ["d_mitten", {"c": "ff7ab0"}, 0.7], ["clothes", {}, 0.8], ["d_oddsock", {"n": 3}, 1.3]]
	r.chase = Chase.on(g, "Catch the laundry", _all_over(n, 3), func(i: int, at: Vector3) -> Node3D: return _add(kinds[i % 4][0], at, i * 50, kinds[i % 4][1], kinds[i % 4][2]), ["Still damp.", "In the basket.", "That's a vest. I think it's a vest.", "It was nearly at the bus stop.", "Come here. You're a towel.", "It says it wanted to see the sea."], 3.8)


# ---------------------------------------------------------------- hide and seek

func _hide() -> void:
	if not _hid.is_empty() and is_instance_valid(_hid[0][0]): return
	_hid = []
	var l := _all_over(5, 9)
	for i in 5: _hid.append([_add("gnome", l[i], i * 77, {"n": i}, 0.8), l[i]])
	_next = 0.0


func _nearest_gnome() -> Vector3:
	var best := g.you.position
	var far := INF
	for q: Array in _hid:
		if q[1].distance_to(g.you.position) < far:
			far = q[1].distance_to(g.you.position)
			best = q[1]
	return best


func _seek(dt: float) -> bool:
	if _hid.is_empty(): return true
	var at := _nearest_gnome()
	var far := (at - g.you.position * Vector3(1, 0, 1)).length()
	_next -= dt
	if _next <= 0.0 and far < 26.0:
		_next = clampf(far * 0.16, 0.5, 3.2)
		Sound.play("chitter", clampf(-4.0 - far * 0.7, -22.0, -4.0), 1.5)
	g.ui.goal("Find the gnomes", "%d of 5.  %s" % [5 - _hid.size(), "It's RIGHT THERE." if far < 3.0 else "Boiling." if far < 6.0 else "Warm." if far < 12.0 else "Chilly." if far < 22.0 else "Freezing."])
	for q: Array in _hid.duplicate():
		if (q[1] - g.you.position * Vector3(1, 0, 1)).length() < 1.5:
			_hid.erase(q)
			Sound.play("chime", -4.0, 1.0 + 0.1 * (5 - _hid.size()))
			g.bark(["Found you. \"AW.\"", "It wasn't hiding. It was standing.", "It says that one didn't count. It had its eyes shut.", "That's cheating. That's a hedge.", "It's holding a very small fishing rod, very innocently."][_hid.size() % 5])
			r.loose_go(q[0])
	return _hid.is_empty()


# ---------------------------------------------------------------- suitcases

const BUS := Vector3(11.5, 0, 42.0)


func _cases(i: int) -> void:
	for j in range(i, 3): if not s.town.p.things.has("o_case%d" % j): _add("suitcase", s.town.p.nearest_free(BUS + Vector3(-1.0 + j * 1.4, 0, 1.0)), 20 + j * 50, {"c": ["c86a4a", "4a8a9a", "c8a04a"][j]}, 1.2, "o_case%d" % j, "A suitcase")


func _lift(id: String) -> void:
	Sound.play("item")
	s.town.p.remove(id)
	g.bark("It's heavier than it looks. It's looking heavier.")
	await g.wait(0.3)


func _deliver(id: String, right: int) -> void:
	var n := int(id.trim_prefix("door"))
	if n != right:
		Sound.play("bad")
		await g.talk([["\"Not mine!\" says the door.", "Somebody opens it an inch, looks at the case, looks at you, and shakes their head. So does somebody behind them.", "\"I've only got the one,\" says somebody, \"and it's got me in it.\""][randi() % 3]])
		return
	G.done("odd_right")
	Sound.play("good", -4.0)
	g.tip(1.0)
	await g.talk(["Room %d. An arm comes out, takes it, and gives you a mint." % n])


# ---------------------------------------------------------------- something big

func _stray() -> int: return int(now().seed) % (STRAYS.size() - 1)


func _put_stray() -> void:
	if is_instance_valid(_load): return
	var q: Array = STRAYS[_stray()]
	var at := r.loose.roomy(Vector3(58 + int(now().seed) % 16, 0, 40.5), BUS)
	_load = _add(q[0], at, 45, {}, float(q[2]))


# ---------------------------------------------------------------- the card

func _whose() -> String:
	_signers()
	return now().folk[-1]


func _signers() -> Array:
	if not now().has("folk"):
		var l: Array = r.loose.people(4, int(now().seed), ["Pim", "Maureen"])
		for w: String in ["Bev", "Kit", "Gil", "Lou", "Walt", "Mae"]: # there's always somebody behind a counter
			if l.size() < 4 and not w in l and s.town.p.folk.has(w) and r.loose._of(w).is_empty():
				l.push_front(w)
				r.loose.hold(w)
		now()["folk"] = l
	return now().folk.slice(0, now().folk.size() - 1)


func _sign(id: String) -> void:
	var i := int(now().seed) / 7 + _signers().find(id.substr(1)) * 3
	Sound.play("paper")
	await g.talk([[id.substr(1), Fresh.of(SIGNING)], [id.substr(1), SIGNED[i % SIGNED.size()]]])


func _give(_id: String) -> void:
	Sound.play("cheer")
	await g.talk([[_whose(), ["It's not my birthday. It's the nicest thing that's ever happened to me.", "You all remembered. I'd forgotten.", "Is that a goose? That's a goose. I'm going to need a minute."][int(now().seed) % 3]]])


# ---------------------------------------------------------------- questions, and things to do with your hands

func _quiz(_id: String) -> void:
	var rng := _rng(4)
	var l := Quiz.FACTS.duplicate()
	var got := 0
	var w := who()
	for i in 3:
		var q: Array = l.pop_at(rng.randi() % l.size())
		var a := await g.ask(w, q[0], q[1])
		if g.robot: a = q[2]
		got += int(a == q[2])
		Sound.play("good" if a == q[2] else "bad", -6.0)
		await g.talk([[w, ("Correct. " if a == q[2] else "No. ") + q[3]]])
	if got == 3: _well = 3.0


func _play(_id: String, k: String) -> void:
	var m: Mini
	match k:
		"plates": m = Small2.Balance.new({"head": "Eleven plates", "n": 11, "where": "town"})
		"pairs": m = Small2.Pairs.new({"head": "Who goes with whom"})
		"jars": m = Small.Stack.new({"head": "Seven jars of air", "n": 7})
		"chop": m = Small2.Chop.new({"head": "Soup for forty"})
		"pears": m = Small2.Basket.new({"head": "Mind your head", "n": 11})
		"tune": m = Small.Choir.new({"head": "You're the other bit", "who": ["Doris", "Leon", "Burt", "Mavis"], "rounds": [3, 4, 5]})
	var how := await g.play(m)
	if how > 0.7: _well = 2.0


# ---------------------------------------------------------------- a race

func _rival() -> String: return "Leon" if who() == "Leon" else "The Squirrel"


func _line_up() -> void:
	if not _race.is_empty() and is_instance_valid(_race.node): return
	var l := _all_over(5, 31)
	var pts := [g.you.position * Vector3(1, 0, 1)]
	var order := [] # the nearest one next, so nobody runs the street four times
	while not l.is_empty():
		var from: Vector3 = pts[-1]
		l.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(from) < b.distance_to(from))
		pts.append(l[0])
		order.append(l.pop_front())
	var way := PackedVector3Array()
	var long := 0.0
	for i in range(1, pts.size()):
		way.append_array(s.town.p.path(pts[i - 1], pts[i]))
	for i in range(1, way.size()): long += way[i].distance_to(way[i - 1])
	var poles := order.map(func(at: Vector3) -> Node3D: return _add("d_flagpole", at, 45, {}, 1.0))
	var f: Node3D = _add("d_squirrel", pts[0], 0, {}, 0.5) if _rival() != "Leon" else s.town.p.folk["Leon"]
	_race = {"node": f, "way": way, "long": long, "gone": 0.0, "at": 0, "flags": order, "poles": poles}
	Sound.play("ding")


func _flag() -> Vector3: return _race.flags[mini(int(_race.at), 4)] if not _race.is_empty() else g.you.position


func _racing(dt: float) -> bool:
	if _race.is_empty(): _line_up()
	if g.you.position.distance_to(_flag()) < 2.0:
		Sound.play("chime", -4.0, 0.9 + 0.1 * int(_race.at))
		r.loose_go(_race.poles[int(_race.at)])
		_race.at = int(_race.at) + 1
		if int(_race.at) == 5: return true
	_race.gone = float(_race.gone) + dt * Settings.by(4.2, 4.95)
	var to := minf(_race.gone, _race.long)
	var way: PackedVector3Array = _race.way
	g.ui.goal("Beat %s around the flags" % _rival(), "%d of 5.  %s's %s" % [int(_race.at), _rival(), "nearly done!" if to > float(_race.long) * 0.85 else "on number %d" % (1 + int(5.0 * to / float(_race.long)))])
	var n: Node3D = _race.node
	if not is_instance_valid(n): return false
	for i in range(1, way.size()):
		var part := way[i].distance_to(way[i - 1])
		if to <= part:
			var at := way[i - 1].lerp(way[i], to / maxf(part, 0.001))
			n.position = Vector3(at.x, s.town.p.floor_at(at), at.z)
			if n is Person:
				(n as Person).pose = "stand"
				(n as Person).speed = 5.2
				(n as Person).turn(atan2(way[i].x - way[i - 1].x, way[i].z - way[i - 1].z))
			break
		to -= part
	return false


func _raced(_id: String) -> void:
	var won: bool = float(_race.gone) < float(_race.long)
	if _race.node is Person: (_race.node as Person).speed = 0.0
	if won:
		Sound.play("cheer")
		_well = 3.0
		if _rival() != "Leon": await g.talk([["The Squirrel", ["That was only my third fastest. I've got others. They're at home.", "It was the goggles. They're not for seeing through."][int(now().seed) % 2]]])
		else: await g.talk([["Leon", ["You won! That's all right. I was only doing it for the wind in my mustache.", "I'd have had you, if it wasn't for the running part.", "Again tomorrow? I'll bring different legs."][int(now().seed) % 3]]])
	elif _rival() != "Leon": await g.talk([["The Squirrel", ["I'd wait, but I've got a tree at half past.", "You run like somebody with a cart. Where is your cart?"][int(now().seed) % 2]]])
	else: await g.talk([["Leon", ["I won! I've never won! What do I do? Do I sit down?", "First! I'm going to need a bigger mantelpiece. I'm going to need A mantelpiece.", "Good race! You nearly had me at the flag! One of the flags!"][int(now().seed) % 3]]])
	s.town._part = ""
	s.town.settle()
