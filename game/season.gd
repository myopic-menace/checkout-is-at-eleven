class_name Season
extends RefCounted
## The motel goes on. A week at a time, and every week's got something the matter with it: things that turn up in all the
## dreams, one day that's odd and one that's full, and a page on Sunday to say how it went. rounds.gd deals the rooms.

var g: Game
var s: Story
var r: Rounds

const WANT := 20 # to find in a week, for something to keep
const ROOMS := [3, 3, 4, 3, 4, 5, 4]
## [the week, what turns up, one of them, the prop, how it's made, its size, what's said the first morning, what's said about one, what's said for all of them]
const WEEKS := [
	["Mitten Week", "mittens", "A mitten", "d_mitten", {"c": "ff7ab0", "face": 1}, 0.8, ["The mittens have come back. All of them, all at once, and none in pairs.", "Walt's put a box out. Bring him any you find in the dreams."], ["Another left.", "It waved.", "It's warm. Who's been in it?"], "Walt's counted them twice. They're all lefts. He says it's the finest thing he's ever seen."],
	["The Egg Convention", "eggs", "An egg", "d_egg", {}, 1.0, ["The Egg Convention's in town. Eleven rooms, all booked under \"Sunny\".", "Some of the delegates have wandered off into the dreams. Bev would like them back."], ["Sunny side up.", "There's a lanyard on it.", "It says it was networking."], "Bev's got the full dozen, and then some. They've voted to come back next year. They voted by rolling."],
	["Whale Watching Week", "small whales", "A small whale", "d_whale", {}, 0.3, ["It's the season for small whales. They come through on their way to the bath.", "The ranger's counting them. You're allowed to pick them up. They like it."], ["It's never been picked up before. It'd like to go again.", "It sang one note. It was a good one.", "It's about the size of a loaf."], "Lou's written them all in the book, by name. They're all called Brian."],
	["Star Fall", "stars", "A fallen star", "d_star", {"c": "ffe08a", "s": 1.6}, 1.0, ["There was a noise on the roof all night. Bits of the ceiling have come down in everybody's dreams.", "Dr. Lindqvist would like them. She's got a jar."], ["Fizzy.", "Still warm.", "It made a wish. That's not how it works."], "The jar's full. She's put it on the windowsill at the clinic, and nobody's needed a night light since."],
	["The Paper Regatta", "paper boats", "A paper boat", "d_paperboat", {}, 1.0, ["It's the Paper Regatta. The whole street's folding.", "Most of the fleet's sailed into the dreams by mistake. Pim's taking entries, if you find any."], ["Dry as a bone.", "It's made out of a map of here.", "Ahoy, it says, on the side. Very small."], "Pim ran the race in the pool. They all won. The pool came second."],
	["Umbrella Week", "umbrellas", "An umbrella", "d_umbrella", {"c": "f0b040"}, 0.9, ["There's no rain. There's no rain forecast. Everybody's lost an umbrella.", "Kit's got a stand. If they turn up in the dreams, bring them along."], ["It's furious.", "It opened indoors. On purpose.", "It's got somebody else's name in it. It's got everybody else's name in it."], "Every one of them back in the stand. It rained at once. It was only polite."],
	["The Pillow Fair", "wild cushions", "A wild cushion", "d_pillowblock", {"n": 1, "w": 1.2}, 0.6, ["It's the Pillow Fair. The prize cushions got out in the night.", "Gil's in a state. They're worth more unruffled."], ["It bit me. It was like being bitten by a cloud.", "It's playing dead. It's a cushion. It's very good at it.", "Fluffed."], "Best in show went to one you found behind a dream. It's asleep. So is the judge."],
	["Snow Globe Week", "snow globes", "A snow globe", "d_globe", {"n": 0}, 1.6, ["Somebody's shaken Kit's shop. The globes have gone all over.", "They'll be in the dreams, Kit says. They usually are. Mind the people in them."], ["Somebody in there's waving.", "It's snowing. It's snowing up.", "There's one inside it. There's one inside that."], "They're all back on the shelf, and it's stopped snowing in all of them but one. That one's on vacation."]]


const SHELF := [[50.45, 7.2], [50.45, 7.75], [50.45, 8.3], [50.45, 8.8], [53.2, 9.45], [53.95, 9.45], [54.7, 9.45], [51.0, 9.55]] # along the wall in Room 0


func rested() -> int: return int(G.flags.get("rested", 0))
func dow() -> int: return rested() % 7
func theme() -> Array: return WEEKS[int(week().n) % WEEKS.size()]


## This week's page of the book.
func week() -> Dictionary:
	var n := rested() / 7
	var w: Dictionary = G.flags.get("week", {})
	if w.is_empty() or int(w.n) != n:
		w = {"n": n, "got": 0, "rooms": 0, "bells": 0, "from": G.tips}
		G.flags["week"] = w
	return w


## What's come in this week, whatever's gone out again. Told before it's in the jar.
func earned(dollars: float) -> void:
	if not G.flags.has("week"): return
	var w := week()
	w["made"] = float(w.get("made", maxf(0.0, G.tips - float(w.get("from", G.tips))))) + dollars


func rooms() -> int: return ROOMS[dow()]


## What sort of a day it is: [what the morning's called, what's said about it]
func special() -> Array:
	match dow():
		3: return ["Two to a room", "Every room's got two dreams in it today. The walls have given up."]
		5: return ["A bus tour", "There's a tour bus in. Five rooms, and they're all light sleepers. They won't take long."]
		6: return ["The big night", "Everybody's in tonight. If you're minding the bell, it's double tips."]
	return []


## Told as the rooms are dealt.
func deal(out: Array, rng: RandomNumberGenerator) -> void:
	if dow() == 3:
		for q: Dictionary in out:
			if q.get("with", "") == "": q["with"] = r.mash.partner(q.key, rng, out.map(func(w: Dictionary) -> String: return w.key))
			if q["with"] != "": q["plain"] = false
	if dow() == 5:
		for q: Dictionary in out: q["jobs"] = 2


func morning_name(n: int) -> Array:
	var usual: Array = ["Fresh towels", "The usual, please", "Clean sheets", "Mostly beds", "Somebody's been dreaming", "Turn down the corner"]
	return ["Day %d of %s" % [dow() + 1, theme()[0]], special()[0] if not special().is_empty() else usual[n % 6]]


## What's said when you're up. Once a day at most, and mostly nothing.
func say() -> void:
	var k := "said_%d" % rested()
	if G.did(k): return
	G.flags.erase("said_%d" % (rested() - 1))
	G.done(k)
	if dow() == 0: await g.talk([["Maureen", theme()[6][0]], ["Maureen", theme()[6][1]]])
	elif not special().is_empty(): await g.talk([["Maureen", special()[1]]])


# ---------------------------------------------------------------- what turns up

func strew() -> void:
	if r.day.on(): return
	var q := theme()
	var many := 2 + int(s.manner.level("odd") >= 2) # it's where things like to turn up
	var l := r._spots(many, int(G.flags.round.seed) + 60, 9.0)
	for i in many:
		var id := "w_%d" % i
		if G.did("r_" + id) or g.place.things.has(id): continue
		var o: Dictionary = q[4].duplicate()
		if q[3] == "d_globe": o["n"] = (int(G.flags.round.seed) + i) % 6
		s.dream().add(q[3], l[i].x, l[i].z, i * 80 + 20, o, {"id": id, "name": q[2], "free": true, "s": q[5], "look": "."})
		g.place.things[id].verb = "Pick it up"


func pick(id: String) -> void:
	G.done("r_" + id)
	var w := week()
	w["got"] = int(w.got) + 1
	Sound.play("item")
	s.dream().gone(id)
	g.bark(theme()[7][int(w.got) % 3])
	g.ui.toast("%s: %d of %d" % [theme()[1].capitalize(), int(w.got), WANT] if int(w.got) <= WANT else "%s: %d" % [theme()[1].capitalize(), int(w.got)], "", UI.PINK)
	if int(w.got) == WANT:
		var l: Array = G.flags.get("shelf", [])
		var k := int(w.n) % WEEKS.size()
		var new: bool = not k in l.map(func(v: Variant) -> int: return int(v))
		if new: l.append(k)
		G.flags["shelf"] = l
		g.ui.toast("%s, all found" % theme()[1].capitalize(), "One's on the floor of your room, to keep." if new else "The one in your room will be so proud.", UI.AMBER)


func did_room() -> void:
	var w := week()
	w["rooms"] = int(w.rooms) + 1


func notes() -> Array:
	if not G.flags.has("week"): return []
	var w := week()
	return [["%s: %s found, %d of %d" % [theme()[0], theme()[1], int(w.got), WANT], int(w.got) >= WANT]]


## One of everything there's been a week of, along the wall in Room 0.
func shelf(p: Place) -> void:
	var l: Array = G.flags.get("shelf", [])
	for i in l.size():
		var q: Array = WEEKS[int(l[i]) % WEEKS.size()]
		var id := "kept_%d" % int(l[i])
		if p.things.has(id): continue
		p.put(q[3], SHELF[i % 8][0], SHELF[i % 8][1], 60, q[4], {"id": id, "name": q[2], "free": true, "s": float(q[5]) * (0.22 if q[3] in ["d_egg", "d_paperboat"] else 0.45), "look": "From %s. %s" % [q[0] if not q[0].begins_with("The ") else "the " + q[0].trim_prefix("The "), q[7][2]]})


# ---------------------------------------------------------------- Sunday

## Told before the new week's begun, with the old one still on the page.
func sum_up() -> void:
	var w: Dictionary = G.flags.get("week", {})
	if w.is_empty(): return
	var t: Array = WEEKS[int(w.n) % WEEKS.size()]
	var made: float = w.get("made", maxf(0.0, G.tips - float(w.get("from", G.tips))))
	var score := int(w.rooms) * 10 + int(w.got) * 5 + int(w.bells) * 3
	var b := Record.box("week")
	var was := int(b.get("best", 0))
	var which := "%s %s %d %.2f" % [G.path, G.called, int(w.n), float(w.get("from", 0.0))]
	b["best"] = maxi(was, score)
	if b.get("last", "") != which: b["done"] = int(b.get("done", 0)) + 1 # not twice, for whoever stopped halfway through the night
	b["last"] = which
	Record.save()
	var full: bool = int(w.got) >= WANT
	var page := OneDay.Done.new({"head": t[0], "name": "That's week %d, and $%.2f in tips" % [int(w.n) + 1, made], "key": ["overlook", "main-street", "lobby", "diner", "edge"][int(w.n) % 5], "score": score, "was": was,
		"towels": 1 + int(int(w.rooms) >= 20) + int(full),
		"lines": [["Rooms made up", str(int(w.rooms))], [t[1].capitalize() + " found", "%d of %d" % [int(w.got), WANT] if int(w.got) <= WANT else str(int(w.got))], ["Bells answered", str(int(w.bells))]]})
	page.o["rows"] = [["Another week", func() -> void: page.end()]]
	g.busy += 1
	g.ui.over.add_child(page)
	g.ui.fade(0.0, 0.4)
	if g.robot: await g.get_tree().process_frame
	else: await page.over
	await g.ui.fade(1.0, 0.3)
	page.queue_free()
	g.busy -= 1
	if not full and s.between.all().is_empty(): return
	await g.ui.behind(Art.pic("view-overlook")) # with the bus in, down there
	if full: await g.talk([t[8]])
	await s.between.sum_up()
	await g.ui.behind(null)
