class_name Manner
extends RefCounted
## What sort of a motel it is: cozy, fancy or very strange. There are six places to furnish, out of a catalogue in the lobby, and three ways to do each.
## It changes who checks in (visitors.gd), what the dreams are like, what gets left on the pillow, and what goes on of an evening.
## G.flags.manner has what's been bought and what's out: {"own": ["lot_cozy"...], "out": {"lot": "cozy"...}}

var g: Game
var s: Story

const KINDS := ["cozy", "fancy", "odd"]
const NAMES := {"cozy": "Cozy", "fancy": "Fancy", "odd": "Very strange"}
const INK := {"cozy": "ffb070", "fancy": "ffe08a", "odd": "b8a0ff"}
## [where it goes, and for each kind: what it's called, how much, what the catalogue says]
const SPOTS := {
	"doors": ["By the doors", ["Slippers and mats", 12, "A mat for every door, and a pair of slippers on it. They're all your size. They're all everybody's size."], ["Clipped little trees", 16, "In tubs. Each one's been trimmed into the shape of a smaller tree."], ["Mushrooms, with eyes", 14, "They don't do anything. They just like to see who's in."]],
	"lot": ["In the lot", ["A long table", 20, "With a cloth on it, and a lantern, and not one chair that matches. There's always somebody at it."], ["A fountain", 28, "Three tiers. There's a small stone man on top, spouting, but nobly."], ["A moon, on a rope", 24, "It's not the moon. It's had a bit of a leak, and it wanted somewhere to sit."]],
	"lobby": ["In the lobby", ["Quilts, strung up", 14, "Eleven of them, hung across the ceiling. It's like being in somebody's bed, with your shoes on."], ["Crystal, a lot of it", 22, "It tinkles when anybody has a thought."], ["A very small sky", 20, "It's got its own clouds. There's a chance of drizzle by the desk."]],
	"pool": ["In the pool", ["A family of ducks", 12, "Rubber. They've been told that they're rubber. They took it well."], ["Swans", 18, "Two. They're not speaking. It's how you know they're swans."], ["Somebody's tail", 26, "It goes up, and it goes down. Leon's asked it how long it can hold its breath. It's still holding it."]],
	"street": ["Along the street", ["Lanterns", 14, "Paper ones, on sticks. They come on when you're nearly home."], ["Urns", 18, "Three. With ferns in them. There's nobody in them. We asked."], ["Ears", 16, "Big ones, on stalks. The street's a very good listener."]],
	"roof": ["On the roof", ["Chimneys, and a cat", 18, "The chimneys aren't attached to anything. The smoke comes from the cat."], ["Flags and gold balls", 22, "You can see them from the interstate. You can very nearly hear them."], ["A cloud, asleep", 20, "It was only passing. It's put its feet up. It's got feet."]]}
const PEOPLE := {"cozy": ["pearl", "tull", "nurse", "kettle"], "fancy": ["duchess", "plume", "small", "chandelier"], "odd": ["nobody", "door", "number", "shadow"]}
## The dreams that can be lent. The rest wouldn't be the same with somebody else in them.
const LENDS := ["breakfast", "laundry", "tide", "train", "jelly", "gameshow", "library", "choir", "weather", "socks", "exam", "garden"]


func book() -> Dictionary:
	if not G.flags.has("manner"): G.flags["manner"] = {"own": [], "out": {}}
	return G.flags.manner


func out(spot: String) -> String: return G.flags.get("manner", {}).get("out", {}).get(spot, "")
func owns(spot: String, kind: String) -> bool: return spot + "_" + kind in G.flags.get("manner", {}).get("own", [])
func cost(spot: String, kind: String) -> int: return SPOTS[spot][1 + KINDS.find(kind)][1]


## How many of the six there are of one sort.
func level(kind: String) -> int: return G.flags.get("manner", {}).get("out", {}).values().count(kind)


## What it's got to be, once there's enough of it to tell. Nothing, till then.
func kind() -> String:
	var best := ""
	for k: String in KINDS: if level(k) >= 2 and (best == "" or level(k) > level(best)): best = k
	return best


func called() -> String:
	var k := kind()
	if k == "": return "A motel"
	var n := level(k)
	if KINDS.filter(func(q: String) -> bool: return level(q) == n).size() > 1: return "A bit of everything"
	return {"cozy": ["Getting cozy", "Cozy", "As cozy as it goes"], "fancy": ["Getting ideas", "Fancy", "As fancy as it goes"], "odd": ["A bit strange", "Strange", "As strange as it goes"]}[k][clampi((n - 2) / 2, 0, 2)]


## Told whenever it changes. Somebody else likes to have it as a plain list of three.
func _count() -> void: G.flags["kind"] = {"cozy": level("cozy"), "fancy": level("fancy"), "odd": level("odd")}


# ---------------------------------------------------------------- what's there

func open() -> bool: return G.day >= 4


## Told as the town's laid out, before it's made solid. What the visitors leave is put out with everybody else's, in regulars.gd.
func build(p: Place) -> void:
	var t := s.town
	t.add("h_book", 58.7, 12.5, 0, {}, {"id": "catalogue", "name": "The catalog", "y": 0.95, "look": "."})
	p.things["catalogue"].use = true
	p.things["catalogue"].verb = "Look in the catalog"
	t.add("h_strings", 51.0, 10.1, 0, {}, {"id": "strings", "name": "Otis's string", "look": "."})
	p.things["strings"].use = true
	p.things["strings"].reach = 1.9
	t.add("h_tonight", 56.0, 20.9, 20, {}, {"id": "tonight", "name": "The board outside", "look": ".", "solid": true})
	p.things["tonight"].use = true
	_dress(p)


func _dress(p: Place) -> void:
	var t := s.town
	match out("doors"):
		"cozy": for i in 7: t.add("h_slippers", 13.5 + i * 5, 13.75, 0, {"n": i}, {})
		"fancy": for i in 7: t.add("h_topiary", 14.75 + i * 5, 13.4, 0, {"n": i}, {})
		"odd": for i in 7: t.add("h_eyeshroom", 14.8 + i * 5, 13.4, 0, {"n": i}, {})
	match out("lot"):
		"cozy": t.add("h_longtable", 37.0, 23.2, 90, {}, _say("lot_out", "The long table", ["There's half a cake on it, and a pack of cards, and a sweater nobody's claimed.", "Somebody's laid a place for you. There's a daisy on the plate."]))
		"fancy": t.add("h_fountain", 37.0, 23.2, 0, {}, _say("lot_out", "The fountain", ["You throw a penny in. The small stone man looks better for a moment.", "There's four dollars in it, and a button."]))
		"odd": t.add("h_moonrope", 37.0, 23.2, 0, {}, _say("lot_out", "The moon on a rope", ["You give it a pat. It's cold, and it's a bit chalky, and it hums.", "It's had a flat. It's been mended with a bandage."]))
	match out("lobby"):
		"cozy": t.add("h_quilts", 56.0, 14.4, 0, {}, {"y": 2.5})
		"fancy": for q: Array in [[54.4, 14.6], [58.8, 14.6]]: t.add("h_crystal", q[0], q[1], 0, {}, {"y": 2.1})
		"odd": t.add("h_sky", 56.4, 14.4, 0, {}, {"y": 2.3})
	match out("pool"):
		"cozy": t.add("h_ducks", 26.7, 23.6, 0, {}, {"y": 0.1})
		"fancy": t.add("h_swans", 26.9, 23.6, 0, {}, {"y": 0.1})
		"odd": t.add("d_whaletail", 27.0, 23.6, 30, {}, {"s": 0.13, "y": -0.1})
	match out("street"):
		"cozy": for x: float in [51.0, 62.0, 68.9, 78.2, 87.0]: t.add("h_paperlamp", x, 37.7, 0, {}, {"solid": true})
		"fancy": for x: float in [51.0, 62.0, 78.2, 87.0]: t.add("h_fernurn", x, 37.7, 0, {}, {"solid": true})
		"odd": for x: float in [51.0, 62.0, 78.2, 87.0]: t.add("h_ear", x, 37.7, 0 if x < 70 else 20, {}, {"solid": true})
	match out("roof"):
		"cozy": for i in 3: t.add("h_chimney", 16.5 + i * 12.0, 9.6, 0, {"n": i}, {"y": 2.9}).set_meta("roof", true)
		"fancy": for i in 6: t.add("h_flag", 13.6 + i * 6.3, 12.6, 0, {"n": i}, {"y": 2.9}).set_meta("roof", true)
		"odd": t.add("h_napcloud", 28.5, 9.8, 0, {}, {"y": 3.0}).set_meta("roof", true)


func _say(id: String, name_: String, l: Array) -> Dictionary:
	s.town.lines[id] = l
	return {"id": id, "name": name_, "solid": true}


# ---------------------------------------------------------------- the catalogue

func use(id: String) -> bool:
	match id:
		"catalogue": await _catalogue()
		"strings":
			if not s.between.on(): await g.talk(["Red string, and thumbtacks, and nobody on it. \"I'm keeping an eye out,\" says a note. \"O.\""])
			else:
				if not G.did("saw_strings"):
					G.done("saw_strings")
					await g.talk([["Otis", "That's who's getting on, and who isn't. I'm up all night. It was this or a jigsaw."], ["Otis", "You can have a word with them, if you see them about. Everybody's got a way they like to be told. I write it down."]])
				await g.play(Works2.Strings.new(s.between.board()))
		"tonight": await tonight()
		_: return false
	return true


func _catalogue() -> void:
	if not open():
		await g.talk(["FURNISHINGS FOR THE SMALLER ESTABLISHMENT. It's in shrink wrap. \"Not till things have settled down,\" says a sticky note. \"M.\""])
		return
	if not s.fixup.quiet():
		await g.talk(["Not now. You've got your hands full."])
		return
	if not G.did("saw_catalogue"):
		G.done("saw_catalogue")
		await g.talk([["Nell", "That's been under the desk since my first day. It's got everything. It's got three of everything."], ["Nell", "People ask what sort of motel it is, and I say, \"It's got doors.\" You could make it a sort. Then a sort of person'd come."]])
	var at := [0, 0]
	var before := called()
	var changed := false
	while true:
		var i := int(await g.play(Works2.Catalogue.new({"m": self, "at": at})))
		if i < 0: break
		at = [i / 3, i % 3]
		changed = _choose(SPOTS.keys()[i / 3], KINDS[i % 3]) or changed
	if not changed: return
	await g.ui.fade(1.0, 0.4)
	for k in 3:
		Sound.play("thud", -6.0, 0.9 + k * 0.15)
		await g.wait(0.22)
	await s.fixup.rebuild(Vector3(54.5, 0, 19.6))
	Sound.play("win")
	if called() != before: await _told()
	G.save()


## Pays for it, if it's not been had before, and puts it out. Picking what's out already puts it away.
func _choose(spot: String, k: String) -> bool:
	var b := book()
	if not owns(spot, k):
		if G.tips < cost(spot, k): return false
		G.tips -= cost(spot, k)
		b.own.append(spot + "_" + k)
	if b.out.get(spot, "") == k: b.out.erase(spot)
	else: b.out[spot] = k
	Sound.play("pop" if b.out.has(spot) else "whoosh", -4.0)
	_count()
	return true


func _told() -> void:
	var k := kind()
	g.ui.toast(called(), "That's what sort of motel it is, for now.", Color(INK.get(k, "7be8d8")))
	if k == "": return
	for i in range(mini(2, level(k) / 2), level(k) / 2 + 1): # the second's what's on in the evenings, so that's not to be missed if somebody buys the lot
		if G.did("told_%s%d" % [k, i]): continue
		G.done("told_%s%d" % [k, i])
		await _word(k, i)


func _word(k: String, i: int) -> void:
	var said: Array = {"cozy": [[["Maureen", "It's gone all soft around the edges. I came in for a pen, and I sat down for an hour."], ["Maureen", "There'll be people who've been looking for somewhere like that. You'll see."]], [["Otis", "Somebody called to ask if we were \"that nice one\". I looked around. I said, \"I think we are.\""], ["Otis", "There's cocoa in the evenings, now. It's on the board outside."]], [["Maureen", "My mother had a chair like that. No, love, I'm all right. It's only that I'd forgotten the smell of it."]]],
		"fancy": [[["Reggie", "One noticed. One said nothing. One went and changed one's socks."], ["Nell", "I've started saying \"good evening\" on the phone. At nine in the morning."]], [["Gil", "I've put the word \"bespoke\" on the jars. I don't know what it means. They're nineteen dollars now."], ["Nell", "People keep arriving, and wanting to be announced. It's on the board outside, every evening. You've got the lungs for it."]], [["June", "I came out for a glass of water, and I was handed it. On a cushion. I have run out of numbers."]]],
		"odd": [[["Walt", "I'm not saying anything. I walked past it. It said good morning. I said good morning."], ["Walt", "There'll be all sorts, now. There's sorts we haven't had."]], [["Pim", "I wrote \"STRANGE\" and my typewriter said \"GO ON\"."], ["Walt", "Things have started shifting around at night. It's on the board. Come and see if you can tell what's moved. I can't."]], [["Dr. Lindqvist", "I have come to observe. I was asked by a lamp if I had a reservation. I said, \"Many.\""]]]}[k][clampi(i - 1, 0, 2)]
	await s.town.company.come(said[0][0])
	await g.talk(said)


# ---------------------------------------------------------------- who comes

func stays(who: String) -> int: return int(G.flags.get("visitors", {}).get(who, 0))
static var often := 1.0 # a robot that's only here for the visitors turns it up


## Puts somebody new in one of the day's rooms, if it's got to be their sort of place.
func deal(out_: Array, rng: RandomNumberGenerator, keep: String) -> void:
	var k := kind()
	if k == "": return
	var n := level(k)
	if rng.randf() > (0.3 + n * 0.1) * often: return
	var l := out_.filter(func(q: Dictionary) -> bool: return q.key in LENDS and q.key != keep and s.between.tie(q.key).is_empty())
	if l.is_empty(): l = out_.filter(func(q: Dictionary) -> bool: return q.key in LENDS and q.key != keep)
	if l.is_empty(): return
	var who: Array = PEOPLE[k].duplicate()
	for q: String in KINDS: if q != k and level(q) >= 2: who += PEOPLE[q]
	var last: String = G.flags.get("last_visitor", "")
	if who.size() > 1: who.erase(last)
	var least: int = who.map(stays).min()
	who = who.filter(func(q: String) -> bool: return stays(q) <= least + 1)
	var r: Dictionary = l[rng.randi() % l.size()]
	r["as"] = who[rng.randi() % who.size()]
	r["with"] = ""
	r.erase("plain")
	r["twist"] = {"cozy": ["night", "sheep", "stars"], "fancy": ["gold", "gold", "stars"], "odd": ["bubbles", "big", "small"]}[Visitors.ALL[r["as"]].kind][rng.randi() % 3]
	G.flags["last_visitor"] = r["as"]


## Whoever's asleep in there: them, or whoever's lent it to them.
func sleeper(r: Dictionary, d: Dream) -> String: return Visitors.ALL[r["as"]].who if r.has("as") else d.own


## In the bed's owner's place. The dream goes on calling them by their own name, and doesn't know the difference.
func stand_in(d: Dream) -> void:
	if d.guest == d.own or not d.p.folk.has(d.own): return
	var f: Person = d.p.folk[d.own]
	var q: Dictionary = d.p.things["@" + d.own]
	var it: Node3D
	if Cast.THINGS.has(d.guest):
		var n := Kit.prop(Cast.THINGS[d.guest][0], Cast.THINGS[d.guest][3] if Cast.THINGS[d.guest].size() > 3 else {})
		n.scale = Vector3.ONE * 1.2
		for c in f.get_children(): if c is Node3D: c.visible = false
		f.add_child(n)
		it = f
	else:
		f.wear(Cast.look(d.guest))
		f.who = d.guest
		it = f
		d.p.folk[d.guest] = f
	d.p.things.erase("@" + d.own)
	q.name = d.guest
	q.node = it
	d.p.things["@" + d.guest] = q
	if d.lines.has("@" + d.own): d.lines.erase("@" + d.own)


## What's a bit different about the pay.
func tips() -> void:
	if level("fancy") >= 2: g.tip(level("fancy") * 0.5)


# ---------------------------------------------------------------- of an evening

func today() -> String: return s.fixup.today()


## Once a day, and it's a different game for each sort of place.
func tonight() -> void:
	var k := kind()
	if s.nights.on():
		await g.talk(["The chalk's been wiped off. There's something on this evening, all right. It just isn't up here."])
		return
	if k == "" or level(k) < 4:
		await g.talk([["It's a board, for what's on this evening. NOTHING, it says. Somebody's drawn a daisy.", "\"IF IT WAS MORE OF A PLACE,\" it says, very small, \"THERE'D BE MORE ON.\""][int(k != "")]])
		return
	if not s.fixup.quiet():
		await g.talk(["You've got somewhere to be."])
		return
	if G.flags.get("last_tonight", "") == today():
		await g.talk([{"cozy": "ALL GONE. The pan's in soak. There's a skin on it with somebody's face.", "fancy": "EVERYBODY HAS ARRIVED. You can hear them in there, being it.", "odd": "IT'S ALL STOPPED MOVING. It's holding its breath till you've gone."}[k]])
		return
	var names := {"cozy": "Cocoa, for anybody", "fancy": "The arrivals", "odd": "What's moved?"}
	if await g.ask("You", {"cozy": "COCOA TONIGHT, FOR ANYBODY, it says.", "fancy": "TONIGHT: ARRIVALS. A person is required to say who they are.", "odd": "TONIGHT, it says, SOMETHING WILL HAVE MOVED."}[k], ["Go on, then.", "Another time."]) == 1: return
	if G.hour < 18.0 and G.step_id == "rest" and s.rounds.doors() == ["yourbed"]:
		await g.ui.fade(1.0, 0.6)
		G.hour = 20.5
		g.stage.relight()
		s.town.settle()
		await g.ui.fade(0.0, 0.6)
	var best: Dictionary = G.flags.get("tonights", {})
	var was := int(best.get(k, 0))
	var n: int
	match k:
		"cozy": n = int(await g.play(Works2.Cocoa.new({"head": names[k]})))
		"fancy": n = int(await g.play(Works2.Arrivals.new({"head": names[k]})))
		_: n = int(await g.play(Works2.Moved.new({"head": names[k]})))
	if n > 0: G.flags["last_tonight"] = today() # nobody's held to one they walked straight out of
	best[k] = maxi(was, n)
	G.flags["tonights"] = best
	if n > 0: g.tip(n * 0.75)
	await g.talk({"cozy": [["Nell", "Nobody got any. They all went to bed with a cookie, and hope."] if n == 0 else ["Nell", ["%d cups. You could hear the whole wing go \"ahh\".", "%d. There's a man in Room 8 with a mustache he doesn't have.", "%d of them. I found one asleep on the ice machine, with the mug still upright."][n % 3] % n]],
		"fancy": [["Reggie", "They've had to come in without names. One of them's crying behind the plant."] if n == 0 else ["Reggie", ["%d, and every syllable. One of them's asked if you do weddings.", "%d. One of them had never heard it said right. She's gone to telephone her mother.", "%d arrivals. One stood on a chair for the last of them."][n % 3] % n]],
		"odd": [["Walt", "It moved behind you. I wasn't going to say."] if n == 0 else ["Walt", ["%d! I got one, and it was my own hat.", "%d. You can hear them all sulking.", "%d. That lamp's never been spotted before. It's gone pink."][n % 3] % n]]}[k])
	if n > was and was > 0: g.ui.toast("Your best yet", "%s: %d" % [names[k], n], UI.AMBER)
	for q: Dictionary in s.between.all(): # it does them good, getting out
		if int(q.warm) < 0 and int(q.warm) > -4 and n >= 5:
			s.between.nudge(q, 1, s.between.fill("{a} and {b} got put next to each other one evening. They passed the sugar.", q.a, q.b))
			break
	G.save()


# ---------------------------------------------------------------- what's said about it

func headline() -> String:
	var k := kind()
	if k == "": return "WHAT SORT OF MOTEL IS IT? Readers write: \"It's got doors.\""
	var l: Array = {"cozy": ["MAN SITS DOWN IN LOBBY. Family concerned, then join him.", "MOTEL SO COMFORTABLE, BUS LEAVES EMPTY. Driver also in.", "SLIPPER SHORTAGE. \"They're all being worn,\" says shop."], "fancy": ["GUEST ANNOUNCED TO EMPTY ROOM. \"I felt marvelous,\" says guest.", "FORK FOUND THAT NOBODY CAN IDENTIFY. It's got nine prongs.", "DOG GETS TITLE. He's an earl. He's been told."], "odd": ["LAMP CHECKS IN. Lamp checks out. Different lamp.", "STAIRS SEEN IN LOT. Didn't go anywhere. Neither did witness.", "MAN SAYS GOOD NIGHT TO WALL. Wall says it back, but only to be nice."]}[k]
	return l[int(G.flags.get("rested", 0)) % l.size()]


func notes() -> Array:
	return [["What sort of motel it is: %s" % called().left(1).to_lower() + called().substr(1), kind() != "" and level(kind()) == 6]] if G.flags.has("manner") else []


## For the guest board: everybody who's come because of it.
func board() -> Array:
	var l := []
	for k: String in Visitors.ALL:
		var q: Dictionary = Visitors.ALL[k]
		var n := mini(stays(k), q.ch.size())
		l.append({"name": q.who, "letter": String(q.who).trim_prefix("The ").left(1), "met": n > 0, "got": n, "all": q.ch.size(), "about": q.about if n > 0 else "Waiting for a %s sort of place." % {"cozy": "cozy", "fancy": "fancy", "odd": "strange"}[q.kind], "note": Stories.card(k, q, n - 1) if n > 0 else ""})
	return l
