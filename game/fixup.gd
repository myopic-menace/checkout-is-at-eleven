class_name Fixup
extends RefCounted
## Mending the motel, one job at a time, out of tips. What's done is in G.flags.fixed.

var g: Game
var s: Story
var yarn := Yarn.new()

## id: [what it's called, how much, what has to be done first, what Walt's written, what he's written since, where to stand and look at it]
const JOBS := {
	"sign": ["The sign", 8, "", "It doesn't say if there's any room. There's always some. I'd like it to say so.", "SOME VACANCY. It winks. I didn't wire it to wink.", Vector3(39.5, 0, 35.6)],
	"garden": ["The flowerbeds", 9, "", "Nothing's grown there since the bees. Needs digging, and an apology.", "They came up overnight. They've been asking after you.", Vector3(56, 0, 21)],
	"doors": ["Paint the doors", 12, "", "Eleven doors, one can. You pick the color. Mind the snail, he's a resident.", "Lovely. The snail's come around to it. Same can's there if you go off it.", Vector3(24, 0, 18)],
	"cabin1": ["Cabin A", 14, "", "Over the road, boarded up since '74. People still write asking for one. Funny sort of people.", "Open. Clean sheets. There's somebody in there already and I never saw them arrive.", Vector3(56, 0, 54.6)],
	"fire": ["A fire pit", 15, "cabin1", "For the evenings. You get a fire, you get folks. You get folks, you get stories.", "One story a night. That's not a rule. It's just how long the wood lasts.", Vector3(65.6, 0, 55.6)],
	"diner": ["The diner's other half", 18, "", "Bev's only ever run half of it. There's a pie case under a sheet. I looked. The pies looked back.", "Three new things on the menu. I had the spaghetti. They had to let me out lengthways.", Vector3(66, 0, 31.4)],
	"pool": ["The pool", 22, "", "Needs scrubbing, and lamps in. It's got a tide mark and I don't want to know whose.", "You can see the bottom. The bottom waved.", Vector3(35.4, 0, 24.6)],
	"lights": ["Lights over the lot", 16, "sign", "Strings of them, wall to wall. So folks can find their own feet.", "Four hundred bulbs. One's always out. It's never the same one.", Vector3(30, 0, 19)],
	"cabin2": ["Cabin B", 24, "cabin1", "Same again. The roof's got a tree through it. The tree's been paying.", "We came to an arrangement with the tree.", Vector3(63, 0, 54.6)],
	"counter": ["The breakfast counter", 26, "diner", "Six more stools and Bev needs hands. Not mine. I've seen what I do to toast.", "It gets busy first thing. Bev says come and hand out plates, once a day, for tips.", Vector3(64.6, 0, 31.2)],
	"slide": ["A diving board", 32, "pool", "It's not a deep pool. It says that itself. But it's feeling brave.", "Three judges. I told June nobody'd asked. She'd already made the cards.", Vector3(21.4, 0, 26.4)],
	"cabin3": ["Cabin C", 34, "cabin2", "There's a hum in this one. It's a nice hum. I'd sooner not disturb it, but the roof's off.", "It's still humming. There's a harmony in it now.", Vector3(70, 0, 54.6)],
	"cabin4": ["Cabin D", 45, "cabin3", "The last one. The door's painted on. It's painted on very well.", "I put a real door in. It opens on the same room as the painted one.", Vector3(77, 0, 54.6)]}

const COLOURS := [["Teal, as it was", "2a7a72"], ["Tomato red", "c8402f"], ["Egg yolk", "e0a020"], ["Bubble gum", "e06a98"], ["Midnight", "35407a"], ["Plum", "7a3a7a"]]
const CABIN_WALLS := [["Mint", "9ad0b0"], ["Peach", "f0b490"], ["Sky", "9ac0e0"], ["Butter", "f0dc90"], ["Rose", "e8a0ac"], ["Lilac", "c0a8dc"]]
const CABINS := [53, 60, 67, 74] # how far along each one starts
const TOP := 47


func did(id: String) -> bool: return G.flags.get("fixed", {}).get(id, false)
func open(id: String) -> bool: return JOBS[id][2] == "" or did(JOBS[id][2])
func can(id: String) -> bool: return not did(id) and open(id) and G.tips >= JOBS[id][1] and ready()
## The doors can be done over whenever you've gone off the color. It's the same can.
func again(id: String) -> bool: return id == "doors" and did(id)
## One a day, or a few if he's owed you some from days you didn't ask. The first tips would do half the list in a morning otherwise, and then there'd be nothing to look forward to.
func ready() -> bool: return done_today() == 0 or done_today() < 3 and many() < int(today()) - 2
func done_today() -> int:
	var q: Array = G.flags.get("mends", ["", 0])
	return int(q[1]) if str(q[0]) == today() else 0
func many() -> int: return JOBS.keys().filter(did).size()
## One for being there, and up to five.
func stars() -> float: return snappedf(1.0 + 4.0 * many() / JOBS.size(), 0.5) if many() < JOBS.size() else 5.0
func today() -> String: return str(G.day + int(G.flags.get("rested", 0)))


# ---------------------------------------------------------------- what's there

func door_colour() -> String: return G.flags.get("door_c", "2a7a72")


## Called once the town's been laid out, and before it's made solid.
func build(p: Place) -> void:
	var t := s.town
	t.add("m_list", 63.5, 17.6, 0, {}, {"id": "works", "name": "Walt's list", "look": "."})
	p.things["works"].use = true
	p.things["works"].verb = "Read Walt's list"
	t.add("m_guests", 50.1, 12.4, 90, {}, {"id": "guests", "name": "The guest board", "look": "."})
	p.things["guests"].use = true
	p.things["guests"].reach = 1.6
	# the cabins, over the road
	for i in 4: _cabin(p, i)
	p.ground(52, 53, 29, 1, Color("b8a890"), 12)
	if did("sign"):
		t.add("m_some", 34.0, 34.4, 14, {}, {})
		p.things["sign"].look = "VIVID DREAMS. SOME VACANCY. It winks at you. You're nearly sure that's the wiring."
	if did("garden"):
		for q: Array in [[51.6, 18.7, 3.0], [57.4, 18.7, 4.4], [21.0, 13.9, 2.2], [36.0, 13.9, 2.2], [71.4, 17.7, 3.0], [82.6, 17.7, 3.2]]: t.add("m_bed_tall", q[0], q[1], 0, {"w": q[2]}, {})
	if did("pool"):
		t.add("m_poolside", 29.0, 24.0, 0, {}, {})
		for i in 2: t.add("m_parasol", 26.6 + i * 4.4, 29.2, 0, {"c": ["e8604a", "3a90b0"][i]}, {"solid": true})
		p.things["pool"].look = "It's as clear as anything. It goes up a bit, and down a bit. Now you can see it's enjoying it."
	if did("slide"):
		t.add("m_board", 23.4, 25.6, 90, {}, {"id": "board", "name": "The diving board", "look": "."})
		p.things["board"].use = true
		p.things["board"].reach = 1.7
	if did("diner"):
		p.put("m_pies", 69.6, 25.7, 0, {}, {"id": "pies", "name": "The pie case", "look": "Six pies, all different. The one at the back's been there longest, and it's in charge."})
		p.put("booth", 69.6, 33.4, 0, {"c": "2f8a80"}, {"solid": true})
	if did("counter"):
		t.add("d_bellsmall", 63.0, 28.4, 0, {}, {"id": "rush", "name": "The breakfast bell", "y": 1.08, "free": true})
		p.things["rush"].use = true
		p.things["rush"].reach = 2.0
	if did("lights"):
		for q: Array in [[25.0, 18.8, 18.0], [25.5, 23.6, 18.0], [27.8, 30.6, 15.0]]: t.add("stringlights", q[0], q[1], 0, {"w": q[2]}, {})
	if did("fire"):
		t.add("m_fire", 66.6, 57.0, 0, {"n": 1}, {"id": "fire", "name": "The fire", "solid": true})
		p.things["fire"].use = true
		p.things["fire"].verb = "Sit down"
		p.things["fire"].reach = 2.6
		for q: Array in [[64.2, 57.0, 90], [66.6, 58.9, 0], [69.0, 57.0, 90]]: t.add("m_log", q[0], q[1], q[2], {}, {"solid": true})
	s.regulars.leavings(p)


func _cabin(p: Place, i: int) -> void:
	var x: int = CABINS[i]
	var ok := did("cabin%d" % (i + 1))
	var c: String = G.flags.get("cabin_c", {}).get(str(i), "9ad0b0") if ok else ["9a8e7c", "8e8878", "948a80", "8a8a82"][i]
	p.house("cabin%d" % i, x, TOP, 5, 5, {"c": c, "p": 9, "rc": ["a84a3e", "3e6a6a", "7a4a6a", "4a5a8a"][i] if ok else "5a5450", "lit": ok})
	p.room("cabin%d" % i, "Cabin " + "ABCD"[i], x, TOP, 5, 5, Color("8a6a5a"), 1, Color("c8b0a0"), 8)
	p.window(x + 1, TOP + 5, 0, 1)
	p.window(x + 5, TOP + 2, 1, 2)
	if ok:
		p.door(x + 3, TOP + 5, 0, {"c": door_colour(), "lock": "shut", "id": "door%d" % (21 + i), "name": "Cabin " + "ABCD"[i], "look": "."})
		p.things["door%d" % (21 + i)].use = true
		s.town.add("m_porch", x + 3.5, TOP + 5.02, 0, {"n": i, "c": c}, {})
		s.town.add("m_winbox", x + 1.4, TOP + 5.02, 0, {"c": "b0553a"}, {"s": 0.8})
		p.put("lawnchair", x + 0.9, TOP + 6.2, 160, {}, {"solid": true})
		p.spots["door%d" % (21 + i)] = Vector3(x + 3.5, 0, TOP + 7.0)
	else:
		p.door(x + 3, TOP + 5, 0, {"c": "6a5a4a", "lock": "shut"})
		s.town.add("m_boards", x + 3.5, TOP + 5.02, 0, {}, {"id": "cabin%d" % (i + 1), "name": "Cabin " + "ABCD"[i], "look": ["Boarded up. There's a card in the window. BACK IN 1974.", "Boarded up. There's a tree growing out of it. The tree looks settled.", "Boarded up. It hums, if you lean on it.", "Boarded up. The door's only painted on. The handle's painted warm."][i]})
		for k in 3: s.town.add("m_weeds", x + 0.4 + k * 1.9, TOP + 5.6 + (k % 2) * 0.4, k * 60 + i * 30, {}, {})
		if i == 1: s.town.add("tree", x + 2.0, TOP + 2.2, 40, {}, {"s": 0.9, "y": 1.6})


## The town's kept once it's built, so it has to be built again to look any different.
var crew: Array = [] # who's stood back to look at it with you


func rebuild(spot: Vector3) -> void:
	g.towns.erase("town")
	await g.go("town", spot, 20.0)
	s.town.settle()
	if s.now.has("start"): await s.now.start.call() # anything this step had put out


## Somebody else's game: nothing they've built should be standing here.
func fresh() -> void:
	var p: Variant = g.towns.get("town")
	g.towns.erase("town")
	if p != null and is_instance_valid(p) and p != g.place and not p.is_inside_tree(): p.free()


# ---------------------------------------------------------------- Walt, and his list

## Whether there's time for it. Not in the middle of a chase.
func quiet() -> bool: return G.place == "town" and s.dream() == null and not s.now.has("live") and not s.now.get("auto", false) and not s.rounds.bell.on


## The first tip there ever is, and it happens to be enough for the sign. He doesn't bring the rest of it up till day four.
func first() -> bool: return G.day < 4 and G.did("dream_breakfast") and not did("sign") and G.tips >= JOBS.sign[1]


## Whatever could be done with what's in the jar: the least of it first. "" if there's nothing.
func next() -> String:
	if G.day < 4: return ""
	var l := JOBS.keys().filter(can)
	l.sort_custom(func(a: String, b: String) -> bool: return JOBS[a][1] < JOBS[b][1])
	return "" if l.is_empty() else l[0]


func _first() -> void:
	if not G.did("walt_first"):
		G.done("walt_first")
		await g.talk([["Walt", "You jingle. That'll be a tip."], ["Walt", "See the big sign, by the road?"]])
		g.show_off(Vector3(34.0, 1.5, 34.4), 10.0)
		await g.wait(1.8)
		g.cam_back()
		await g.talk([["Walt", "It says when to leave. It doesn't say you can come in. We've always got room. I'd like it to say there's a bit."]])
	if await g.ask("Walt", "Eight dollars, and I'll do the ladder.", ["Go on, then. ($8)", "Not just now."], 1) != 0: return
	await mend("sign")
	await g.talk([["Walt", "That's what a tip's for. There's plenty more needs doing. I'm writing you a list."]])


func walt() -> bool:
	if first() and quiet():
		await _first()
		return true
	if G.day < 4 or not quiet(): return false
	if not G.did("walts_list"):
		G.done("walts_list")
		await g.talk([["Walt", "You've been getting tips. I've seen you. You jingle." if not did("sign") else "That sign's brought two people in. One was lost, but still."], ["Walt", "I've got a list. Everything that's wrong with this place. Maureen says it's a motel, it's allowed to be a bit wrong. I say it could be five stars."], ["You", "How many is it now?"], ["Walt", "June gave it one. She said that was for being there."],
			["Walt", "You put in what you can spare, I'll do the ladders, you do the painting. It's by the laundry. It's on a bit of door."]])
		await list()
		return true
	if many() == JOBS.size():
		if s._seen_lines.has("walt_done" + today()): return false
		s._seen_lines["walt_done" + today()] = 1
		await g.talk([["Walt", ["Nothing on the list. I've read it twice. I turned it over.", "I tightened a screw this morning. It was already tight. I just wanted to be near it.", "Five stars. I go out and count them. Then I count the ones on the wall."][int(today()) % 3]]])
		return true
	if not s.town.heard("Walt"): return false # what he's got to say today comes first
	await list()
	return true


func list() -> void:
	var at := 0
	while true:
		var ids: Array = JOBS.keys()
		var i := int(await g.play(Works.List.new({"f": self, "at": at})))
		if i < 0: return
		await mend(ids[i])
		return


func mend(id: String) -> void:
	if not can(id) and not again(id): return
	var c := ""
	var coat := ""
	if id == "doors" or id.begins_with("cabin"):
		var l: Array = COLOURS if id == "doors" else CABIN_WALLS
		var from := 0
		while true: # six won't fit, so it's three and then the rest
			var some := l.slice(from, from + 3)
			var k := await g.ask("Walt", "What color?", some.map(func(q: Array) -> String: return q[0]) + ["What else is there?"], -2)
			if k == -2: return # nothing's been paid
			if k < 3:
				c = some[k][1]
				coat = some[k][0]
				break
			from = 3 - from
	if did(id):
		await g.play(Works.Paint.new({"c": c, "head": JOBS[id][0]}))
		G.flags["door_c"] = c
		await rebuild(JOBS[id][5])
		await g.talk([["Walt", "%s. I'll tell the snail." % coat]])
		g.cam_back()
		G.save()
		return
	G.tips -= JOBS[id][1]
	G.flags["mends"] = [today(), done_today() + 1]
	if c != "":
		var how := await g.play(Works.Paint.new({"c": c, "head": JOBS[id][0] if id == "doors" else "%s, in %s" % [JOBS[id][0], coat.to_lower()]}))
		if how >= 1.0:
			g.tip(1.0)
			await g.talk([["The Snail", "(It nods, very slowly. It'll have finished by Thursday.)"]])
	if id == "doors": G.flags["door_c"] = c
	elif c != "":
		var all: Dictionary = G.flags.get("cabin_c", {})
		all[str(int(id.right(1)) - 1)] = c
		G.flags["cabin_c"] = all
	var f: Dictionary = G.flags.get("fixed", {})
	var was := stars()
	f[id] = true
	G.flags["fixed"] = f
	for q in 3:
		Sound.play("thud", -4.0, 0.9 + q * 0.15)
		await g.wait(0.28)
	Sound.play("whir", -8.0)
	crew = {"pool": ["Walt", "Leon"], "slide": ["Walt", "June", "Leon"]}.get(id, ["Walt"])
	await rebuild(JOBS[id][5])
	crew = []
	Sound.play("win")
	if many() == 1 and id == "sign": # a good look at what it bought
		g.show_off(Vector3(34.0, 2.0, 34.4), 9.0)
		await g.wait(2.2)
	await g.talk(SAID[id])
	g.cam_back()
	if stars() > was and stars() == floorf(stars()): await _june(int(stars()))
	await behind_it()
	s.town.company.home()
	G.save()


## One that's seen to itself, and costs nothing.
func given(id: String) -> void:
	var was := stars()
	G.flags.get_or_add("fixed", {})[id] = true
	await rebuild(JOBS[id][5])
	if stars() > was and stars() == floorf(stars()): await _june(int(stars()))


const SAID := {
	"sign": [["Walt", "There. SOME VACANCY. First time in a hundred and eleven years we've said so."], ["Walt", "Seems only polite. You never know who's looking for a place."]],
	"garden": [["Walt", "I put the seeds in and I turned around to get the can."], "When he turned back they were up to his elbow, and one of them had hold of his hat.", ["Walt", "It's the ground. It's very well rested."]],
	"doors": [["Walt", "That's a door you could come home to."], ["Walt", "Same color on all of them. Except the one we don't have."]],
	"cabin1": [["Walt", "Boards are off. There was a kettle on in there. Still warm."], ["Walt", "I had a letter this morning. \"Dear Sir. Is it true you have cabins. I am rather tall. Yours, a Lighthouse.\""], ["You", "A lighthouse?"], ["Walt", "It's enclosed a deposit. In herring."], "There's somebody in Cabin A. You can go in whenever you like, and there's a dream in there to do."],
	"cabin2": [["Walt", "The tree's moved to the back. It asked for a room with a view, and I said, \"You are the view.\""], ["Walt", "Fellow's checked in already. Bronze. He's very well turned out, but he will keep pointing at me."]],
	"cabin3": [["Walt", "Third one's done. I had to stop at the end of the path. The guest was on red."], ["You", "The guest was what?"], ["Walt", "You'll see. Don't cross on yellow. It gets upset."]],
	"cabin4": [["Walt", "That's everything. That's all four. I'd gotten so used to the boards, I went to knock on where they were."], ["Walt", "There's somebody in D. I said, \"Anybody there?\" and it said, \"There.\" So that's settled."]],
	"fire": [["Walt", "Logs, stones, matches. Wants an evening, a fire does. It's shy in the daylight."], ["Walt", "Sit down by it when your rooms are done. Somebody'll start talking. Somebody always does."]],
	"diner": [["Bev", "Would you look at it. I'd forgotten there was a window at that end. I'd forgotten there was an end."], ["Bev", "That case has been shut since my mother. I've put three new things on the menu, hon. I wouldn't drive after them."]],
	"counter": [["Bev", "Stools! Now I've got twice the customers and the same two hands."], ["Bev", "Ring that bell on the counter if you want to help with the rush. Once a day. Pies up, coffee right, eggs down, toast left. Don't think. If you think, you're lost."]],
	"pool": [["Leon", "It's clean! I can see my feet! I'd forgotten which was which!"], ["Walt", "There's lamps in. I couldn't find where the bottom was to screw them down. They've stopped where they are, so I've left them."]],
	"slide": [["Walt", "There's your board. It's bouncy. I went to test it and I came down Wednesday."], ["June", "I shall be judging. Nobody has to ask me. Nobody did."], ["Leon", "Bend your knees! And let go of the duck!"]],
	"lights": [["Walt", "Hold on. Hold on. It's the last plug."], "Every one of them comes on at once. All along the wing, people come out in their bathrobes and don't say anything, for quite a while.", ["Walt", "...That's what I meant. When I wrote it down. That's what I meant."]]}


## Whatever's mended, there's something in pencil behind it. They come in this order, whichever way round the jobs are done: [what it says, what comes of it]
const PENCIL := [
	["THIS WILL DO FOR NOW. A.", [["Walt", "Now, hang on. That's what I was going to write."]]],
	["IF YOU'RE READING THIS, IT DIDN'T.", [["Walt", "I don't know who A is. I'd have liked working with A."]]],
	["TEN NAILS, AND ONE THING I HAD ON ME.", ["Walt pulls the nails out, and counts them. The eleventh one's a hairpin."]],
	["DON'T TELL T. HE THINKS HE FIXED IT.", [["Walt", "So there was a handyman. And there was somebody going around after the handyman."]]],
	["HE HANGS A DOOR THE WAY OTHER PEOPLE HANG A HAT.", [["Walt", "She's right. Look at that hinge. That's a hinge that was put on by a man looking at something else."]]],
	["HE CAME BACK ABOUT THE DRIP. HE STAYED FOR SOUP.", ["Walt reads it. He reads it again. He puts his hand in his pocket, and doesn't say what he's got in there."]],
	["TUESDAY. LOOSENED THIS ONE. HE'S DUE THURSDAY.", [["You", "LOOSENED?"], "Walt sits down on his toolbox.", ["Walt", "She wasn't mending them. All these years I've been following the worst handyman in the county, and it wasn't him. She was undoing them."], ["Walt", "Everything on my list. Every squeak. Somebody did that on purpose, so he'd have to come back."]]],
	["I KNOW. T.", ["That one's in a different hand. It's in a big, flat carpenter's pencil.", ["Walt", "He KNEW!"]]],
	["WHY D'YOU THINK I KEEP BRINGING THE WRONG SCREWS? T.", [["Walt", "I had him down as a fool. He was a genius. I've been insulting that man's hinges for years."]]],
	["NOTHING WRONG WITH THIS ONE. I JUST LIKE WHERE YOU STAND TO HOLD THE LAMP. T.", [["Walt", "Hold the lamp a minute, would you? ...No. That's just a lamp. You did it fine. It's not that."]]],
	["THAT'S ELEVEN. WE'LL RUN OUT OF THINGS. T.", ["And under it, in the other hand: \"THERE'S A WHOLE MOTEL, THOMAS.\""]],
	["MARRIED SUNDAY. LEFT THE GATE SQUEAKING, FOR OLD TIMES' SAKE. A.", [["Walt", "I oiled that gate."], ["Walt", "...I'm going to go and put that back how it was."]]],
	["YOU CAN MEND IT ALL NOW. WE'RE NOT GOING ANYWHERE.", ["It's in both hands. They've done a word each.", "Walt doesn't say anything. He gets his handkerchief out, and polishes a hinge with it."]]]


## One for each job. Anybody who'd mended a few before there was anything behind them gets those out of Walt's pocket first.
func behind_it() -> void:
	var k := many()
	var had := int(G.flags.get("pencil", 0))
	if k <= had or k > PENCIL.size(): return
	Sound.play("paper", -8.0)
	if had < k - 1: await _pocket(had, k - 1)
	await g.talk([["There's something behind it. It's in pencil, on the bare wood. \"%s\"", "There's pencil behind this one, too. \"%s\"", "Walt looks behind it before he does anything else, now. \"%s\""][clampi(k - 1, 0, 2)] % PENCIL[k - 1][0]] + PENCIL[k - 1][1])
	G.flags["pencil"] = k


func _pocket(from: int, to: int) -> void:
	await g.talk([["Walt", "Hang on. You'll want to see these. They've been turning up behind things. I've been keeping them for somebody to show."]])
	for i in range(from, to, 2): await g.talk(["\"%s\"" % PENCIL[i][0] + ("" if i + 1 >= to else "  \"%s\"" % PENCIL[i + 1][0])])


## She keeps the count.
func _june(n: int) -> void:
	await s.town.company.come("June")
	if n == 5:
		await s.town.company.come("Walt")
		await s.town.company.come("Maureen")
	await g.talk({2: [["June", "I've been around with my notebook. It's two. The second one's for effort. I don't usually give effort."]],
		3: [["June", "Three. I sat in the lot for an hour and nothing disappointed me. I found it very unsettling."], "She tears the page out and gives it to you."],
		4: [["June", "Four stars. I've had to buy a new pencil. I've never got as far as four, and I'd let it go blunt."], "She tears the page out and gives it to you."],
		5: [["June", "Well."], ["June", "I've written \"five\" and I've looked at it, and it isn't enough. There ought to be another one. I've drawn one in. It's a bit wonky."], ["Walt", "..."], ["Walt", "I'm all right. It's the paint. It's got in my eyes."], ["Maureen", "Four generations. My mother always said it'd be nice when it was finished."], ["Maureen", "It is nice."]]}[n])
	if n > 2: g.postcard(true)
	if n == 5: g.tip(25.0)


# ---------------------------------------------------------------- using what's been mended

func use(id: String) -> bool:
	match id:
		"works":
			if G.day < 4: await g.talk(["A list, on a bit of door. EVERYTHING THAT'S WRONG WITH IT, by Walt. There's a second page. There's a second door."])
			elif s.nights.day_off(): await g.talk(["Walt's turned it around. On the back it says NOT TODAY."])
			elif not quiet(): await g.talk(["Not now. You've got your hands full."])
			elif not G.did("walts_list"): await walt()
			else: await list()
		"guests": await g.play(Works.Guests.new({"here": s.regulars.here(), "next": s.regulars.expecting(), "due": Stories.ALL[s.regulars.next()].who if s.regulars.next() != "" else "", "who": s.regulars.board(), "more": s.manner.board() if G.flags.has("visitors") or s.manner.kind() != "" else []}))
		"board": await _dive()
		"rush": await _rush()
		"fire": await _fire()
		_: return false
	return true


func _once(k: String) -> bool: return G.flags.get("last_" + k, "") == today()


func _dive() -> void:
	if not quiet() or _once("dive"):
		if quiet(): await s.town.company.come("June")
		await g.talk([["June", "One a day. I've put my cards away. They're laminated."]] if _once("dive") else ["You look at it. It looks at you. Later."])
		return
	var m := Works.Dive.new({})
	var how: float = await g.play(m)
	G.flags["last_dive"] = today()
	await s.town.company.come("Leon")
	var best: float = G.flags.get("best_dive", 0.0)
	g.tip(snappedf(1.0 + how * 5.0, 0.25))
	if how > best + 0.001:
		G.flags["best_dive"] = how
		if best > 0.0: await g.talk([["Leon", "That's your best! That's your best one! I've written it on my hand!"]])
	else: await g.talk([["Leon", ["The water's still going up and down. That might not be you, though.", "I felt that in lane one! I was in lane one!", "It's all in the turns. There aren't any turns. I don't know what it's all in."][randi() % 3]]])
	G.save()


func _rush() -> void:
	if s.nights.day_off():
		await g.talk([["Bev", "Hands off that bell, hon. Guests get fed. They don't do the feeding."]])
		return
	if not quiet() or _once("rush"):
		await g.talk([["Bev", "Rush is over, hon. You did it. You can tell by the crumbs."]] if _once("rush") else ["You've got somewhere to be."])
		return
	Sound.play("ding")
	await g.talk([["Bev", ["Here they come. Don't make eye contact with the big table.", "Hands washed? Doesn't matter. ORDER UP!", "It's a full house. There's a man brought his own stool."][randi() % 3]]])
	var fed := int(await g.play(Works.Rush.new({})))
	if fed > 0: G.flags["last_rush"] = today() # nobody's held to one they walked straight out of
	var best := int(G.flags.get("best_rush", 0))
	if fed > 0: g.tip(fed * 0.75)
	G.flags["best_rush"] = maxi(best, fed)
	await g.talk([["Bev", "Nobody? Not one? Well. They'll be hungry for lunch." if fed == 0 else "%d fed. %s" % [fed, "That's your best yet. I'd offer you a job, but you've got one, and it's got a cart." if fed > best and best > 0 else ["And only the one spillage, and it was attractive.", "Go and sit down before somebody asks you for ketchup.", "My mother did forty. She had three arms' worth of go in her. You're coming on."][fed % 3]]]])
	G.save()


## One story a night. It has to be dark.
func _fire() -> void:
	if not quiet():
		await g.talk(["Not now. You've got your hands full."])
		return
	var resting: bool = G.step_id == "rest"
	if _once("fire"):
		await g.talk(["It's down to the red bits. They're the best bits, but they don't talk."])
		return
	if not resting and G.hour < 18.0:
		await g.talk(["It's only a few warm stones, by day. Come back when it's dark."])
		return
	if resting and s.rounds.doors() != ["yourbed"]:
		await g.talk(["There's still rooms to do. It'll be here when you've done. It's the one thing that will."])
		return
	if resting and G.hour < 18.0:
		await g.ui.fade(1.0, 0.8)
		G.hour = 21.0
		g.stage.relight()
		s.town.settle()
		await g.ui.fade(0.0, 0.8)
	var k := int(G.flags.get("tales", 0)) # how many have been told. Whose own story you've heard how much of is flags.told_tales
	var l := range(Tales.ALL.size())
	var which: int = l[k % l.size()]
	var tale: Array = Tales.AFTER[which] if G.day >= Days.DONE and Tales.AFTER.has(which) else Tales.ALL[which]
	yarn.g = g
	yarn.s = s
	var more := yarn.after()
	await g.ui.fade(1.0, 0.4)
	yarn.gather(tale + more)
	g.cam(Vector3(66.6, 0, 57), 9.0)
	await g.ui.fade(0.0, 0.5)
	Sound.play("rustle", -8.0, 0.7)
	await g.talk(tale)
	if not more.is_empty(): await g.talk(more)
	G.flags["last_fire"] = today()
	G.flags["tales"] = k + 1
	if k < Tales.ALL.size() and k % 4 == 3: g.postcard()
	G.save()
	await g.ui.fade(1.0, 0.4)
	g.cam_back()
	yarn.home()
	await g.ui.fade(0.0, 0.5)


# ---------------------------------------------------------------- the other half of the menu

const EXTRAS := [["Glow-worm stew", "stew", "It's delicious. You can see your own bones, a bit. They look happy."], ["The long spaghetti", "long", "It's one piece. You eat it from one end, and you can feel yourself getting... it's one piece, and so are you."], ["Eggs, any way they like", "eggs", "They like it out of the shell. There's three of them. They think you're their mother."]]
var _brood: Array = []
var _glow: Node3D


## What the new breakfasts do, once you're in somebody's dream.
func served(a: String) -> void:
	for n: Variant in _brood + [_glow]:
		if is_instance_valid(n): n.queue_free()
	_brood = []
	_glow = null
	match a:
		"long": g.you.scale = Vector3(0.74, 1.75, 0.74) * g.you.tall
		"stew":
			_glow = Kit.prop("bulb", {"lc": "a0ff90", "e": 2.6, "r": 9.0})
			g.place.add_child(_glow)
			_glow.position = g.you.position + Vector3(0, 2.2, 0)
		"eggs":
			for i in 3:
				var n := Kit.prop("m_duck", {})
				n.scale = Vector3.ONE * (0.75 + i * 0.1)
				g.place.add_child(n)
				n.position = g.you.position
				_brood.append(n)


func tick(dt: float) -> void:
	if is_instance_valid(_glow) and _glow.is_inside_tree(): _glow.position = g.you.position + Vector3(0, 2.2, 0)
	var to := g.you.position
	for i in _brood.size():
		var n: Variant = _brood[i]
		if not is_instance_valid(n) or not n.is_inside_tree(): return
		var d: Vector3 = to - n.position
		d.y = 0.0
		if d.length() > 14.0: n.position = to
		elif d.length() > 0.8:
			n.position += d.normalized() * minf(d.length() * 2.4, 7.0) * dt
			n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 9.0))
		n.position.y = g.place.floor_at(n.position) + (absf(sin(Time.get_ticks_msec() * 0.012 + i)) * 0.14 if d.length() > 0.8 else 0.0)
		to = n.position
