class_name Loose
extends RefCounted
## Dreams that get out. A room that's left too long comes out under its own door and settles somewhere in town, with whoever's
## having it asleep in the middle. It's nice, in its way: people come to look, and they tip. But it grows every night, and two
## of them out at once will find each other. Whenever you like, it can be walked back to bed.
##
## Everything about it is in G.flags.loose: {key, seed, area, nights, got (caught so far), with (whose it's mixed with), at (where they've
## been walked to)}. Putting one back is a list of steps like any other (see story.gd). They're called "o_...", and they happen in town.

var g: Game
var s: Story
var r: Rounds
var _nodes: Array = []
var _run: Array = [] # what's hopping about in it: [node, where it lives, which dream]
var _sig := ""
var _in := "" # whose dream you're standing in
var _t := 0.0
var _walk := {} # who's being walked home, and how it's going
var _herd: Node3D
var _was := Vector3.ZERO

## Where they settle: [what it's called, the middle of it, how far across, where that's written on the map]
const AREAS := [["the parking lot", Vector3(32, 0, 31), 8.0], ["the diner", Vector3(65, 0, 41), 7.0], ["the lobby steps", Vector3(52.5, 0, 23), 5.5], ["the bus stop", Vector3(16, 0, 49), 8.0], ["the big pillow", Vector3(42, 0, 51), 7.0], ["the ranger's hut", Vector3(80, 0, 46), 8.0], ["the cabins", Vector3(65, 0, 55.4), 6.0], ["the laundry", Vector3(72, 0, 21.5), 5.0]]
const MOST := 4 # any more, and there'd be no town

## For each dream: what it does to you while you're standing in it, what The Yawner makes of it, and what people say.
const OUT := {
	"breakfast": ["small", "BREAKFAST GETS OUT. TOWN ASKED TO BRING A PLATE.", ["There's a pancake on my car. It's not on my car. It's parked.", "I had a slice of the street. It wanted salt."]],
	"dog": ["quick", "EVERYTHING SMELLS AMAZING, SAYS EVERYBODY, SUDDENLY.", ["I chased a van. I don't know what I'd have done if I'd caught it.", "Somebody told me I was good. I've been thinking about it all day."]],
	"laundry": ["float", "NIGHT SKY FOUND ON LAWN, STILL DAMP.", ["I've got the Big Dipper on my clothesline.", "I'm a bit lighter over there. I weighed myself. I weighed the scales as well."]],
	"luggage": ["drift", "ALL TOWN NOW BOARDING.", ["I stood still for a minute, and I'd gone to the diner.", "My name's been called. It said it was the final call. It was only lunch."]],
	"phones": ["", "IT'S FOR YOU, SAYS TREE.", ["I picked up a mushroom, and it was my dentist.", "It rings once, and then it thinks better of it. I know how it feels."]],
	"opera": ["", "MAN BUYS STAMP TO STANDING OVATION.", ["I dropped a spoon and got three curtain calls.", "I went to say good morning, and there was an orchestra under it."]],
	"tide": ["float", "TIDE COMES IN, SIXTY MILES FROM SEA.", ["I waved at a man. He was a jellyfish. He waved back. He had a lot to do it with.", "High water's at ten past four. I've got it on my hand."]],
	"train": ["", "SHEEP REFUSE TO SAY WHERE THEY'RE GOING.", ["One of them showed me its ticket. It's a return.", "Mind the doors, somebody said. I minded them. Lovely doors."]],
	"jelly": ["hop", "STREET SETS NICELY.", ["I tripped, and it was the best part of my week.", "The curb told me a joke. I've been laughing since Tuesday. It's still Tuesday."]],
	"mountain": ["wind", "SUMMIT REACHED, NEXT TO DINER.", ["I've planted a flag on the curb. Somebody has to be first.", "It's a bit of a climb to the mailbox. The view's worth it."]],
	"gameshow": ["", "LOCAL WOMAN WINS CAR, WAS HER CAR.", ["I got asked the capital of Peru. I only wanted to cross the road.", "I've won a year's supply of something. It wouldn't say what. It winked."]],
	"roller": ["ice", "NOBODY IN TOWN CAN STOP.", ["I went for a sit-down, and I'm still going for it.", "I've been around the block nine times. I live over there."]],
	"library": ["", "SILENCE FALLS, IS SHELVED UNDER S.", ["I got shushed. In my own yard. By a cliff.", "I've borrowed a cloud. It's due back on the fourth."]],
	"choir": ["", "MESA FLAT, HUM NEIGHBORS.", ["I had a sneeze coming, and it came out in B minor.", "They're doing the one that goes hm hm hmmm. I did the low bit."]],
	"quarry": ["small", "EVERYBODY WHISPERING. NOBODY KNOWS WHY.", ["(whispering) I don't know why I'm whispering.", "(whispering) There's a cushion watching the shop. It hasn't blinked."]],
	"weather": ["wind", "SCATTERED SHOWERS, NOW HALF PRICE.", ["I bought a breeze. It's got away from me. Typical.", "I had a sunny spell delivered. They left it with the neighbors."]],
	"cake": ["big", "WEDDING BLOCKS ROAD. EVERYBODY INVITED.", ["I caught the bouquet. I wasn't trying. I was carrying a lamp.", "I've been to a wedding today. I went for a stamp."]],
	"golf": ["big", "FORE, SAYS MAN. SIX, SAYS OTHER MAN.", ["A ball went by. I thought it was the moon, and I waved.", "There's a flag in the flower bed. I got it in two."]],
	"socks": ["small", "HALF OF EVERYTHING TURNS UP.", ["I found the other glove. I found the other glove. I threw the first one out on Monday.", "A sock asked me if I was seeing anybody."]],
	"clock": ["slow", "IT'S STILL TEN TO, SAYS EVERYTHING.", ["I walked across there at noon, and I got to the other side at noon.", "I'm not late. I've checked. Nobody is. It's horrible."]],
	"pears": ["", "PRICE OF FRUIT FALLS, BOUNCES.", ["One landed on my hat. It's an improvement.", "I shook hands with a pear. It's got a very good grip."]],
	"exam": ["small", "TOWN SITS DOWN, TURNS OVER ITS PAPER.", ["I haven't studied. I'm sixty-one, I run a parking lot, and I haven't studied.", "It only asked how I was. I put \"see back\"."]],
	"garden": ["small", "CARROT STANDS FOR COUNCIL.", ["I've been canvassed by a turnip. It made some good points.", "They've put a bench up. It's four inches long. It's a lovely gesture."]],
	"orbit": ["float", "DINER LEAVES GROUND, STILL DOING LUNCH.", ["My coffee went past me. I had to order it back down.", "I jumped off the step an hour ago. I'll let you know."]],
	"balloon": ["float", "HEADLINE DRIFTS OVER TOWN. DETAILS TO FOLLOW, SLOWLY.", ["I read the news today. I had to jump for it.", "There was a jam on Main Street. It was all balloons. They were very polite about it."]],
	"lift": ["hop", "SMALL TOWN NOW HAS FOUR FLOORS, NO STAIRS.", ["I leaned on a tree, and it said \"going up\".", "I held out my hand to a fella, and the doors shut on him. There weren't any doors."]],
	"museum": ["small", "TOWN DECLARED MUSEUM. NOTHING CHANGED.", ["There's a card by my car. It says \"Car\". It says when.", "I stood still too long, and somebody read about me."]],
	"beacon": ["slow", "FOG LIFTS, LOOKS AROUND, SITS BACK DOWN.", ["A light went over me. I felt very seen. Then it went over a mailbox.", "I gave a moth directions. It didn't want directions. It wanted the porch."]],
	"china": ["slow", "WHOLE TOWN ON TIPTOE.", ["I walked across there with my elbows in. I've never broken anything, and I'm not starting with a street.", "I stepped on a saucer. I said sorry. To a saucer."]],
	"bag": ["slow", "LAWN UNZIPPED. WARM INSIDE.", ["I only sat down on it for a minute. It did itself up.", "The road's gone all quilted. I've never parked so gently."]]}
## For any dream nobody's written about yet, and for when there's more than one.
const ANY := ["It's very nice, whatever it is. It's got its feet on my lawn.", "Somebody's dream is out. I'm not complaining. I've had my photo taken with it.", "You'll want to walk that back to bed. Or not. It's company.", "I went around it. Then I went back and went through it. You would, wouldn't you?"]
const BOTH := ["There's two of them now, and they've got on. That's never good.", "I can't tell where one stops. I asked. Neither can they.", "It was a dream about one thing. Now it's a dream about an argument between two things."]
const FEELS := {"small": "It's gotten bigger. No. You've gotten smaller.", "big": "Everything's come down to about your knees.", "quick": "You keep getting there before you've left.", "ice": "The road's been polished.", "wind": "There's a draft, outdoors.", "float": "Your feet aren't pressing very hard.", "hop": "The ground's got a spring in it.", "drift": "You're standing still. You're standing still over there, now.", "slow": "You feel as if there's plenty of time."}
const STUCK := [["It's in my hair. Is it in my hair? It feels as if it's in my hair.", "You pull. There's a pop. It wasn't even holding on."], ["It followed me home. I've given it a name. You'd better take it, before I give it a room.", "It goes quietly. It waves. They both wave."], ["I sat on it. Then it sat on me. We're on our third turn each.", "You call it a draw."], ["Don't laugh. It's on my back, isn't it? People have been so polite.", "It was on their back. It had a hat on."], ["It asked me for directions, and I gave it some, and here we both are.", "You tell it left, then left, then left again. It thanks you both."], ["I've been standing here since nine. I don't want to wake it.", "You lift it off, asleep. It snuffles."]]


# ---------------------------------------------------------------- what's out

func all() -> Array: return G.flags.get("loose", [])
## Only while there's nothing else going on. If the story picks up again, they keep till it's done.
func about() -> bool: return s.running and s.now.get("id", "").left(2) in ["re", "o_"] and not r.day.on()
func called(q: Dictionary) -> String: return Mash.called(q.key, q["with"]) if q.get("with", "") != "" else s.dreams[q.key].called
func whose(q: Dictionary) -> Array: return [q.key] + ([q["with"]] if q.get("with", "") != "" else [])
func has(k: String) -> bool: return all().any(func(q: Dictionary) -> bool: return k in whose(q))
func does(k: String) -> String: return OUT[k][0] if OUT.has(k) else ""
## Every place it's got to: it takes in one more each night.
func covers(q: Dictionary) -> Array: return range(mini(3, 1 + int(q.nights))).map(func(i: int) -> int: return (int(q.area) + i * 3) % AREAS.size())
func middle(q: Dictionary) -> Vector3: return AREAS[int(q.area) % AREAS.size()][1]


## How soon the rooms get out, told as they're dealt. -1 is a dream that's stopping in bed.
func fuses(out: Array, rng: RandomNumberGenerator) -> void:
	var strange: int = r.sandbox.dial("strange")
	var n: int = [0, 1, 1, 2, 4][strange]
	if not r.sandbox.on() and int(G.flags.get("rested", 0)) < 2: n = 0 # a day or two to get used to it
	var l := out.filter(func(q: Dictionary) -> bool: return not q.has("as") and Mash.has(q.key) and not has(q.key) and not has(q.get("with", "")))
	for q: Dictionary in out: q["wait"] = -1
	for i in mini(n, l.size() - (1 if strange < 4 else 0)):
		var q: Dictionary = l.pop_at(rng.randi() % l.size())
		q["wait"] = [2, 1 + rng.randi() % 2, 1 + rng.randi() % 2, 1, rng.randi() % 2][strange]


## A room's been done, and the rest have been waiting while it was.
func tick_over() -> void:
	for q: Dictionary in G.flags.get("rooms", []).duplicate():
		if q.done or int(q.get("wait", -1)) < 0: continue
		q["wait"] = int(q.wait) - 1
		if int(q.wait) < 0: await spill(q)


## The rooms that are nearly out: how close it is, by number.
func warm() -> Dictionary:
	var out := {}
	for q: Dictionary in G.flags.get("rooms", []):
		if not q.done and int(q.get("wait", -1)) >= 0: out[int(q.room)] = int(q.wait)
	return out


## What the box in the corner has to say about it.
func hint() -> String:
	var w := warm()
	for k: int in w: if w[k] == 0: return "Room %d's coming out under the door." % k
	for k: int in w: if w[k] == 1: return "Room %d won't wait long." % k
	return ""


## And when there's nothing left to do but them.
func still() -> String:
	if all().is_empty(): return ""
	var q: Dictionary = all()[0]
	return "%s's dream is still out, around %s." % [s.dreams[q.key].own, AREAS[int(q.area)][0]] if all().size() == 1 else "There are %d dreams still out. They're on the map." % all().size()


## It's out. `q` is one of today's rooms, and nobody has to clean that one any more.
func spill(q: Dictionary, quietly := false) -> void:
	if all().size() >= MOST or has(q.key): return
	q.done = true
	var used := []
	for w: Dictionary in all(): used += covers(w)
	var free := range(AREAS.size()).filter(func(i: int) -> bool: return not i in used)
	if free.is_empty(): free = range(AREAS.size())
	var e := {"key": q.key, "seed": int(q.seed), "area": free[int(q.seed) % free.size()], "nights": 0, "got": 0, "with": "", "at": []}
	if q.get("with", "") != "" and not has(q["with"]): e["with"] = q["with"]
	G.flags["loose"] = all() + [e]
	G.flags["got_out"] = int(G.flags.get("got_out", 0)) + 1
	r.sandbox.count("out")
	if quietly or G.place != "town": return
	g.busy += 1
	var door: Vector3 = s.town.p.spots.get("door%d" % int(q.room), middle(e))
	g.cam(door, g.home_zoom() * 0.8)
	Sound.play("boom", -6.0)
	g.stage.shake = 0.7
	await g.wait(0.9)
	Sound.play("whoosh")
	s.town._part = ""
	s.town.settle()
	g.cam(middle(e), g.home_zoom() * 1.25)
	await g.wait(1.5)
	await g.talk(["Room %d's door bulges, and says \"excuse me\", and %s comes out." % [int(q.room), _the(called(e))], "It's settled around %s. It looks comfortable." % AREAS[int(e.area)][0]] if not G.did("told_out") else ["%s is out. It's gone and sat down around %s." % [_up(_the(called(e))), AREAS[int(e.area)][0]]])
	if not G.did("told_out"):
		G.done("told_out")
		await g.talk([["Maureen", "That's what happens when a room's left, love. No harm done. People like a look at one, and they tip."], ["Maureen", "But they grow, and if there's two of them, they'll find each other. %s is in the middle of it, fast asleep. Have a word when you want it back in bed." % s.dreams[e.key].own]])
	g.cam_back()
	g.busy -= 1


static func _the(w: String) -> String: return "the " + w.trim_prefix("The ") if w.begins_with("The ") else w if w.begins_with("Breakfast") else "the " + w
static func _up(w: String) -> String: return w.left(1).to_upper() + w.substr(1)


## While you were asleep. Rooms nobody got to are out by the morning, the ones that were out have grown, and any two that touch have met.
func night() -> void:
	for q: Dictionary in all(): q["nights"] = int(q.nights) + 1
	var n: int = [0, 1, 1, 2, 3][r.sandbox.dial("strange")] if leaks() else 0
	for q: Dictionary in G.flags.get("rooms", []):
		if n > 0 and not q.done and not q.has("as") and Mash.has(q.key) and all().size() < MOST and not has(q.key):
			await spill(q, true)
			n -= 1
	var l := all().filter(func(q: Dictionary) -> bool: return q.get("with", "") == "")
	if l.size() < 2 or l[0].nights + l[1].nights < 1: return
	var a: Dictionary = l[0]
	var b: Dictionary = l[1]
	a["with"] = b.key
	a["got"] = 0
	a["new"] = true
	G.flags["loose"] = all().filter(func(q: Dictionary) -> bool: return q != b)
	r.sandbox.count("mixed")


## What there is to say about it over breakfast.
func morning() -> void:
	if all().is_empty() or not about(): return
	var some := 0.0
	for q: Dictionary in all():
		some += (1.5 + int(q.nights)) * (2.0 if q.get("with", "") != "" else 1.0)
		if q.get("new", false):
			q.erase("new")
			g.cam(middle(q), g.home_zoom() * 1.3)
			await g.wait(1.2)
			await g.talk(["%s and %s met in the night." % [_up(_the(s.dreams[q.key].called)), _the(s.dreams[q["with"]].called)], "It's %s now. It's around %s, and it's very pleased with itself." % [_the(called(q)), AREAS[int(q.area)][0]]])
			g.cam_back()
	some = minf(snappedf(some, 0.25), 14.0)
	g.tip(some)
	await g.talk([["Gil", Fresh.of(["There were nine people looking at that dream this morning. I sold them all a jar of it.", "Somebody drove two hours to stand in that. They left something for whoever let it out. That's you.", "I've put up a rope. Not to keep them out. To give them something to lean on.",
		"I put a guest book out by it. Somebody's written \"OH\". Somebody else has written \"SAME\".", "A lady asked me what it cost. I said it was free. We both looked behind us.", "I've run out of jars. I've started on the mugs.", "There's a kid who won't go home till it does it again. I've told him it might not. We're both still here.", "I had a sign all ready. WORLD'S LARGEST. And then I looked at it, and I couldn't think what to put."])]])


# ---------------------------------------------------------------- what it looks like, in town

## Puts what's out where it ought to be. Costs nothing if that's where it already is.
func dress() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p): return
	var l := all() if about() else []
	if _sign() == _sig: return
	_sig = _sign()
	for q: Array in _shy.duplicate(): if not is_instance_valid(q[0]) or q[0] in _nodes: _solid(q)
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_nodes = []
	_run = []
	for q: Dictionary in l: _dress(p, q)
	for k: int in warm() if about() else {}: _doorstep(p, k, warm()[k])
	var c := Color.WHITE
	for q: Dictionary in l:
		for k: String in whose(q): c = c.lerp(Cast.ink(s.dreams[k].own), 0.5)
	p.light["dream"] = Color(c, minf(0.42, 0.16 + 0.08 * l.size() + 0.03 * l.reduce(func(n: int, q: Dictionary) -> int: return n + int(q.nights), 0))) if not l.is_empty() else Color(0, 0, 0, 0)
	if g.place == p: g.stage.relight()


func _sign() -> String: return str((all() if about() else []).map(func(q: Dictionary) -> Array: return [q.key, q["with"], q.area, q.nights, q.got])) + str(warm() if about() else {}) + str(s.town.p.get_instance_id())


func _put(p: Place, kind: String, at: Vector3, turn: float, o: Dictionary, size: float, y := 0.0) -> Node3D:
	var n := p.put(kind, at.x, at.z, turn, o, {"free": true, "s": size, "y": y})
	n.set_meta("always", true)
	_nodes.append(n)
	shy(p, n)
	return n


## None of it's solid, so it gets out of the way, and shuffles back when you've gone by.
## Each is [what, its line in Place.stood, where it lives, how much room it wants, where it'd stand with everybody about]
var _shy: Array = []


func shy(p: Place, n: Node3D) -> void:
	if p.stood.is_empty() or p.stood[-1][1] != n.position: return # it's flat, or it's up a wall
	_shy.append([n, p.stood[-1], n.position, minf(1.6, maxf(p.stood[-1][3].x, p.stood[-1][3].y) * 0.5) + 0.35, n.position])


func _solid(q: Array) -> void:
	_shy.erase(q)
	s.town.p.stood.erase(q[1])


func _shuffle(dt: float) -> void:
	var folk: Array = s.town.p.folk.values().filter(func(f: Variant) -> bool: return is_instance_valid(f) and f.visible)
	for i in _shy.size():
		var q: Array = _shy[i]
		if not is_instance_valid(q[0]): continue
		if (Engine.get_process_frames() + i) % 24 == 0:
			q[4] = q[2]
			for k in 2: # out of one person's way can be into another's
				for f: Person in folk: q[4] = _clear_of(q[4], f._hips.global_position, q[3]) # where they are, when they've stepped aside
		var to := _clear_of(q[4], g.you.position, q[3])
		if q[0].position.distance_squared_to(to) < 0.0001: continue
		q[0].position = q[0].position.lerp(to, 1.0 - exp(-dt * 12.0))
		q[1][1] = q[0].position


static func _clear_of(at: Vector3, who: Vector3, room: float) -> Vector3:
	var d := (at - who) * Vector3(1, 0, 1)
	if d.length() >= room: return at
	return at + (d.normalized() if d.length() > 0.05 else Vector3.RIGHT) * (room - d.length())


## Where somebody usually stands, at one time of day or another.
func _somebodys(at: Vector3) -> bool:
	if not putting().is_empty() and s.town.p.folk.values().any(func(f: Variant) -> bool: return is_instance_valid(f) and f.visible and f.position.distance_to(at) < 1.3): return true # and there's a job on, so nobody's going anywhere
	return Town.SPOTS.values().any(func(q: Dictionary) -> bool: return q.values().any(func(l: Array) -> bool: return l.size() > 1 and Vector2(l[0] - at.x, l[1] - at.z).length() < 1.3))


## Somewhere to put a thing, in one of the places it's got to. Always the same ones, so a saved game looks as it did.
func _spot(rng: RandomNumberGenerator, area: int, taken: Array, apart := 2.4) -> Vector3:
	var p := s.town.p
	var a: Array = AREAS[area]
	for i in 80: # half the tries keep a good way off from walls and what's been bought for the field
		var at: Vector3 = a[1] + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * float(a[2])
		if p.room_of(at) >= 0 or p.hits(at, 1.6 if i < 40 else 0.6) or _somebodys(at) or taken.any(func(q: Vector3) -> bool: return q.distance_to(at) < apart * (1.0 - i / 100.0)): continue
		var way := p.path(p.spots.street, at)
		if way.is_empty() or way[-1].distance_to(at) > 0.6: continue
		if i < 60 and p.behind(at, 0.5) != "": continue # nothing's to be looked for behind the diner
		taken.append(at)
		return at
	return p.nearest_free(a[1])


func _dress(p: Place, q: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(q.seed) + 5
	var keys := whose(q)
	var taken := [_bed_at(q, 0), _bed_at(q, 1)]
	for area: int in covers(q):
		for i in 9:
			var leak: Array = Mash.MIND[keys[i % keys.size()]].leak
			var w: Array = leak[(i / keys.size() + area) % leak.size()]
			_put(p, w[0], _spot(rng, area, taken, 2.6), rng.randi() % 360, w[1], float(w[2]) * rng.randf_range(0.8, 1.15))
		for i in 3:
			var ink := Cast.ink(s.dreams[keys[i % keys.size()]].own).to_html(false)
			var at: Vector3 = AREAS[area][1] + Vector3(4.6, 0, 0).rotated(Vector3.UP, i * 2.1 + area)
			_put(p, "d_spill", at, i * 120, {"c": ink, "g": 0.5}, 1.5)
			if i == 0 or covers(q).size() == 1: _put(p, "bulb", at, 0, {"lc": ink, "e": 1.7, "r": 8.0}, 1.0, 2.2)
	for i in maxi(0, 6 - int(q.got)):
		var k: String = keys[i % keys.size()]
		var at := _spot(rng, covers(q)[i % covers(q).size()], taken, 2.0)
		_run.append([_creature(p, q, i, at), at, q, k])


## One of the things that lives in it. When there are two dreams in it, it's got a bit of the other one on its head.
func _creature(p: Place, q: Dictionary, i: int, at: Vector3) -> Node3D:
	var keys := whose(q)
	var w: Array = Mash.MIND[keys[i % keys.size()]].run
	var n := _put(p, w[1], at, i * 60, _made(w, i), float(w[3]))
	if not _shy.is_empty() and _shy[-1][0] == n: _solid(_shy[-1]) # it's never in one place
	if keys.size() > 1:
		var v: Array = Mash.MIND[keys[(i + 1) % 2]].run
		var hat := Kit.prop(v[1], _made(v, i))
		n.add_child(hat)
		hat.scale = Vector3.ONE * float(v[3]) * 0.7 / float(w[3])
		hat.position.y = 0.95 / float(w[3]) * (1.0 if w[1] != "d_sheep" else 1.25)
	return n


static func _made(w: Array, i: int) -> Dictionary: return {"n": i, "r": 0.4, "c": Dreamy.hue(i * 0.21).to_html(false), "s": 1.0, "lit": 1, "loud": 0, "w": 2.0, "hat": 1 + i % 3 if w[1] == "d_sheep" else 0}


## A room that won't keep has something on the step.
func _doorstep(p: Place, room: int, wait: int) -> void:
	for q: Dictionary in G.flags.rooms:
		if int(q.room) != room or q.done: continue
		var at: Vector3 = p.spots["door%d" % room]
		var side := Vector3(1.1, 0, -0.5) if room > 4 else Vector3(-0.5, 0, 1.1)
		var leak: Array = Mash.MIND[q.key].leak
		var ink := Cast.ink(s.dreams[q.key].own).to_html(false)
		_put(p, "d_spill", at + Vector3(0, 0, -0.9) if room > 4 else at + Vector3(-0.9, 0, 0), 0 if room > 4 else 90, {"c": ink, "g": 0.9}, 0.6 if wait > 0 else 1.0)
		for i in 1 if wait > 0 else 3: _put(p, leak[i][0], at + side * (1.0 if i != 1 else -1.0) + Vector3(0.0, 0, 0.7 if i == 2 else 0.0), i * 80, leak[i][1], float(leak[i][2]) * (0.35 if wait > 0 else 0.5))


## Where they're asleep: the middle, or as far as they've been walked.
func _bed_at(q: Dictionary, i: int) -> Vector3:
	var at: Array = q.get("at", [])
	var c: Vector3 = Vector3(at[0], 0, at[1]) if at.size() == 2 else middle(q)
	return s.town.p.nearest_free(c + Vector3(i * 1.6, 0, i * -0.8))


## Told as the town puts everybody where they belong.
func guests(here: Dictionary) -> void:
	if not about(): return
	if G.step_id.begins_with("o_"): here.merge(G.flags.get("stood", {}), true)
	for q: Dictionary in all():
		var l := whose(q)
		for i in l.size():
			var at := _bed_at(q, i)
			var who: String = s.dreams[l[i]].own
			here[who] = [at.x, at.z, 45, "asleep"] if not Cast.THINGS.has(who) else [at.x, at.z, 45]


func _of(who: String) -> Dictionary:
	if not about(): return {}
	for q: Dictionary in all():
		for k: String in whose(q): if s.dreams[k].own == who: return q
	return {}


## What somebody in the street makes of it. Once each, and then they've said it.
func remark(who: String) -> Array:
	if all().is_empty() or not about() or who == "Biscuit": return []
	var k := "%s%d%s" % [who, r.season.rested(), str(all().size())]
	if _said.has(k): return []
	_said[k] = true
	var a := hash(k)
	var q: Dictionary = all()[a % all().size()]
	var keys := whose(q)
	var l: Array = ANY.duplicate()
	if keys.size() > 1: l += BOTH + BOTH
	for w: String in keys: if OUT.has(w): l += OUT[w][2] + OUT[w][2]
	return [[who, l[(a / 7) % l.size()]]]


var _said := {}


func news() -> Array:
	var out := []
	for q: Dictionary in all():
		for k: String in whose(q): if OUT.has(k): out.append(OUT[k][1])
	if out.is_empty(): return []
	return ["THE YAWNER. Ten cents. Mind your step."] + out.slice(0, 3) + ["Weather: that."]


## Places on the map that can be gone straight to, in the same shape as Town.ways().
func ways() -> Array:
	if not about(): return []
	return all().map(func(q: Dictionary) -> Array: return [_up(_the(called(q))), s.town.p.nearest_free(middle(q) + Vector3(-3, 0, 3)), Vector2(middle(q).x, middle(q).z)])


func notes() -> Array:
	var out := all().map(func(q: Dictionary) -> Array: return ["%s is out, around %s" % [_up(_the(called(q))), AREAS[int(q.area)][0]], false])
	if int(G.flags.get("put_back", 0)) > 0: out.append(["Dreams walked back to bed: %d" % int(G.flags.put_back), true])
	return out


# ---------------------------------------------------------------- being in one

func tick(dt: float) -> void:
	_t += dt
	if G.place != "town" or g.place != s.town.p:
		_in = ""
		return
	_shuffle(dt)
	for q: Array in _run.duplicate():
		var i := _run.find(q)
		if not is_instance_valid(q[0]): continue
		var n: Node3D = q[0]
		var at: Vector3 = q[1] + Vector3(sin(_t * 0.7 + i * 2.0) * 1.1, 0, cos(_t * 0.55 + i) * 0.9)
		n.position = Vector3(at.x, absf(sin(_t * 5.0 + i)) * 0.3, at.z)
		n.rotation.y = _t * 0.7 + i
		if g.busy == 0 and s.now.get("id", "") == "rest" and at.distance_to(g.you.position * Vector3(1, 0, 1)) < 1.3: _caught(i)
	var k := ""
	var you := g.you.position * Vector3(1, 0, 1)
	for q: Dictionary in all() if about() else []:
		for a: int in covers(q):
			if you.distance_to(AREAS[a][1]) < float(AREAS[a][2]) + 1.0: k = q.key
	if k != _in: _cross(k)
	if k != "" and g.busy == 0: _feel(does(k), dt)


## One caught in passing is one fewer to catch later.
func _caught(i: int) -> void:
	var q: Dictionary = _run[i][2]
	var n: Node3D = _run[i][0]
	var w: Array = Mash.MIND[_run[i][3]].run
	_run.remove_at(i)
	_nodes.erase(n)
	q["got"] = int(q.got) + 1
	_sig = _sign() # it's gone, but nothing else has moved
	r.sandbox.count("caught")
	Sound.play("chime", -4.0, 0.8 + int(q.got) * 0.08)
	g.bark(w[2])
	r.loose_go(n)
	if int(q.got) == 6: g.ui.toast("That's all the %s" % w[0], "That'll help when it goes back to bed.", UI.TEAL)


## In at one side, and out at the other.
func _cross(k: String) -> void:
	_in = k
	s.town.fed(false)
	g.push = Vector3.ZERO
	g.jump = 0.0
	var big := r.sandbox.size()
	match does(k):
		"small": big *= 0.55
		"big": big *= 1.7
		"quick": g.boost = 1.5
		"slow": g.boost = 0.75
	if big != 1.0 or not g.you.scale.is_equal_approx(Vector3.ONE * g.you.tall): g.you.create_tween().tween_property(g.you, "scale", Vector3.ONE * g.you.tall * big, 0.3).set_trans(Tween.TRANS_BACK)
	Sound.music(k if k != "" and ResourceLoader.exists("res://music/%s.ogg" % k) else s.town.p.tune)
	if k != "" and FEELS.has(does(k)) and not G.did("felt_" + does(k)) and g.robot == null:
		G.done("felt_" + does(k))
		g.bark(FEELS[does(k)])


func _feel(what: String, dt: float) -> void:
	match what:
		"wind": g.push = Vector3(1, 0, 0).rotated(Vector3.UP, _t * 0.23) * Settings.by(0.6, 1.1) * (0.55 + 0.45 * sin(_t * 1.1))
		"drift": g.push = Vector3(1.1, 0, -0.4)
		"ice":
			var now := g._going
			_was = _was.move_toward(now, dt * 5.0)
			g.push = (_was - now) * 0.7
		"float": g.jump = 0.45 + sin(_t * 1.6) * 0.22
		"hop": g.jump = absf(sin(_t * 7.0)) * 0.55 * clampf(g.you.speed / 3.0, 0.0, 1.0)
	if g.robot: g.push = Vector3.ZERO


# ---------------------------------------------------------------- putting it back

## Whoever's asleep in the middle of it. Whether they'd anything to say.
func chat(who: String) -> bool:
	var q := _of(who)
	if q.is_empty(): return false
	if s.now.id != "rest":
		await g.talk([[who, "Zzz." if who != "Biscuit" else "ZZZ. BALL. ZZZ."]])
		return true
	var line: String = Mash.say(Mash.MIND[q.key].voice, {"stuff": "parking lot"}, who) if who == s.dreams[q.key].own else Mash.say(Mash.MIND[q["with"]].lost, {"place": "the street"}, who)
	if who != "Biscuit": line = Fresh.of([line] + Walls.SLEEP.get(who, []))
	await g.talk([[who, ("(asleep) " + line) if who != "Biscuit" else Fresh.of([line] + Walls.SLEEP.Biscuit)]])
	var i := await g.ask("You", "%s is having a lovely time out here." % _up(_the(called(q))), ["Come on. Let's get you both back to bed." if q["with"] != "" else "Come on. Back to bed.", "Let it be for now. It's doing no harm."], 1)
	if i == 1: return true
	begin(all().find(q))
	await s.begin_step()
	return true


func putting() -> Dictionary: return all()[int(G.flags.putting)] if G.flags.has("putting") and int(G.flags.putting) < all().size() else {}


func begin(i: int) -> void:
	G.flags["putting"] = i
	all()[i].erase("folk")
	G.flags.erase("stood")
	for f: String in G.flags.keys(): if f.begins_with("o_"): G.flags.erase(f)
	add_steps()
	s.n = s.index["o_1" if int(all()[i].got) >= 6 and all()[i]["with"] == "" else "o_0"]


## The steps, made from what's written down about it, so they're the same after a rest.
func add_steps() -> void:
	drop_steps()
	var q := putting()
	if q.is_empty(): return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(q.seed) + 3
	var out := []
	var kinds := ["seams", "stuck", "big"]
	var mixed: bool = q["with"] != ""
	out += _job("run", q, rng.randi()) # it's there when they've all been caught too, so that the rest are always called the same
	if int(q.got) >= 6 and not mixed and G.step_id == "o_0": G.step_id = "o_1" # and it's gone past
	if mixed: out += _job("whose", q, rng.randi())
	out += _job(kinds[rng.randi() % kinds.size()], q, rng.randi())
	out.append({"goal": "Walk %s back to Room %d" % ["them both" if mixed else Cast.called(s.dreams[q.key].own), _home(q)], "sub": "They're asleep. Don't get too far ahead.", "start": _wake, "live": _walking, "bot": _lead, "arrow": func() -> Vector3: return _lead() + Vector3(0, 2.4, 0), "do": _in_bed})
	r.put_out(out)


func drop_steps() -> void:
	if not s.steps.any(func(st: Dictionary) -> bool: return st.id.begins_with("o_")): return
	s.steps = s.steps.filter(func(st: Dictionary) -> bool: return not st.id.begins_with("o_"))
	s.index.clear()
	for i in s.steps.size(): s.index[s.steps[i].id] = i


func leaks() -> bool: return r.sandbox.dial("strange") > 0 and (r.sandbox.on() or r.season.rested() >= 2)


## Left where they are, for now.
func stop() -> void:
	_walk = {}
	_herd = null
	_mine = []
	_sig = ""


func _home(q: Dictionary) -> int: return s.dreams[q.key].room


func _job(k: String, q: Dictionary, a: int) -> Array:
	var keys := whose(q)
	var m: Dictionary = Mash.MIND[keys[a % keys.size()]]
	match k:
		"run":
			var n := 6 - int(q.got)
			var goal := "Catch the %s" % Mash.MIND[q.key].run[0] if keys.size() == 1 else "Catch what's come of it"
			return [{"goal": goal, "sub": "%d still loose. They like it out here." % n if keys.size() == 1 else "They're a bit of both. They're very proud of it.", "start": _start_run.bind(goal, q, n), "live": func(dt: float) -> bool: return r.chase != null and r.chase.tick(dt), "bot": func() -> Vector3: return r.chase.nearest() if r.chase else g.you.position, "arrow": func() -> Vector3: return (r.chase.nearest() if r.chase else g.you.position) + Vector3(0, 1.8, 0), "do": func(_id: String) -> void: q["got"] = 6}]
		"whose":
			var ids := range(4).map(func(i: int) -> String: return "o_whose_%d" % i)
			return [{"goal": "Find out whose is whose", "sub": "It won't come apart till that's settled.", "at": ids, "verb": "Pick it up", "start": _scatter.bind(ids, q, a), "do": _whose.bind(q)}]
		"seams":
			var ids := range(3).map(func(i: int) -> String: return "o_seam_%d" % i)
			return [{"goal": "Press the seams shut", "sub": "It's joined itself on to the street.", "at": ids, "verb": "Lean on it with the iron", "start": _seams.bind(ids, q, a), "do": _pressed}]
		"stuck":
			var l := _folk(q, a)
			if l.size() == 3: return [{"goal": "See who's got some of it on them", "sub": "It's %s. It gets everywhere." % m.stuff, "at": l.map(func(w: String) -> String: return "@" + w), "do": _unstuck.bind(a)}]
	var w: Array = m.leak[a % 2]
	return [{"goal": "Push the biggest bit back to Room %d" % _home(q), "sub": "Get behind it. It knows the way, more or less.", "start": _start_big.bind(w, q), "live": func(dt: float) -> bool: return herding(_herd, _step_of(q), dt), "bot": func() -> Vector3: return s.behind(_herd, _step_of(q), 2.4), "arrow": func() -> Vector3: return (_herd.position if is_instance_valid(_herd) else g.you.position) + Vector3(0, 3.0, 0), "do": _gone_in}]


func _step_of(q: Dictionary) -> Vector3: return s.town.p.spots["door%d" % _home(q)]
func _rng(a: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = a
	return rng


## Three people who are up and about, and can be got to. The same three for as long as the job lasts.
func _folk(q: Dictionary, a: int) -> Array:
	if not q.has("folk"): q["folk"] = people(3, a, whose(q).map(func(k: String) -> String: return s.dreams[k].own))
	return q.folk


## Asks somebody to stop where they are till it's all been seen to, whatever they'd planned.
func hold(who: String) -> void:
	var f: Person = s.town.p.folk.get(who)
	if f: G.flags.get_or_add("stood", {})[who] = [f.position.x, f.position.z, rad_to_deg(f.rotation.y), f.pose]


## Some people who are up and about, and can be got to, other than the ones that are no good for it.
func people(n: int, a: int, keys: Array) -> Array:
	var out := []
	var l: Array = s.town.p.folk.keys()
	for i in l.size():
		var who: String = l[(i * 5 + a) % l.size()]
		var f: Person = s.town.p.folk[who]
		if who in out or who in keys or not _of(who).is_empty() or f.pose == "asleep": continue
		var way := s.town.p.path(s.town.p.spots.street, f.position)
		if way.is_empty() or way[-1].distance_to(f.position) > 2.0: continue
		out.append(who)
		hold(who)
		if out.size() == n: break
	return out


func _start_run(goal: String, q: Dictionary, n: int) -> void:
	if r.chase and not r.chase.left.is_empty() and is_instance_valid(r.chase.left[0][0]): return
	for w: Array in _run.duplicate(): # the ones that were hopping about are the ones to catch
		if w[2] == q:
			if is_instance_valid(w[0]): w[0].queue_free()
			_run.erase(w)
	var rng := _rng(int(q.seed) + 21)
	var taken := []
	var spots := range(n).map(func(i: int) -> Vector3: return _spot(rng, covers(q)[i % covers(q).size()], taken, 3.0))
	var w: Array = Mash.MIND[q.key].run
	r.chase = Chase.on(g, goal, spots, func(i: int, at: Vector3) -> Node3D: return _creature(s.town.p, q, i, at), [w[2], "Got you.", "Back you go.", "Mind the traffic.", "It says it was only mailing a letter.", "That one waved."], 3.6)


func _scatter(ids: Array, q: Dictionary, a: int) -> void:
	var l := _sorted(q, a)
	var rng := _rng(a)
	var taken := [_bed_at(q, 0), _bed_at(q, 1)]
	for i in ids.size():
		var at := _spot(rng, int(q.area), taken, 3.0)
		if G.did(s.now.id + ":" + ids[i]) or s.town.p.things.has(ids[i]): continue
		_nodes.append(s.town.add(l[i][0], at.x, at.z, 45, l[i][1], {"id": ids[i], "name": l[i][3], "free": true, "s": l[i][2]}))
		s.town.p.things[ids[i]].reach = 2.2


func _sorted(q: Dictionary, a: int) -> Array:
	var rng := _rng(a + 1)
	var l: Array = Mash.MIND[q.key].things.map(func(w: Array) -> Array: return w + [0]) + Mash.MIND[q["with"]].things.map(func(w: Array) -> Array: return w + [1])
	var out := []
	while out.size() < 4: out.append(l.pop_at(rng.randi() % l.size()))
	_mine = out
	return out


var _mine: Array = []


func _whose(id: String, q: Dictionary) -> void:
	var w: Array = _mine[int(id.right(1))]
	var them := whose(q).map(func(k: String) -> String: return s.dreams[k].own)
	var i := await g.ask("You", "%s. Whose is this?" % w[3], ["%s's." % Cast.called(them[0]), "%s's." % Cast.called(them[1])])
	if g.robot: i = int(w[4])
	if i == int(w[4]):
		Sound.play("item")
		g.tip(1.0)
		g.bark("Back where it goes.")
	else:
		Sound.play("bad")
		await g.talk([[them[i], "(asleep) That's not mine. Mine had a name on it. It was my name." if them[i] != "Biscuit" else "(ASLEEP) NOT MINE. I COULD SLEEP ON IT AND SEE. I AM SLEEPING ON IT."], "It was %s's, then." % Cast.called(them[int(w[4])])])
	s.town.p.remove(id)


func _seams(ids: Array, q: Dictionary, a: int) -> void:
	var rng := _rng(a)
	var taken := [_bed_at(q, 0), _bed_at(q, 1)]
	for i in ids.size():
		var at := _spot(rng, covers(q)[i % covers(q).size()], taken, 3.4)
		if G.did(s.now.id + ":" + ids[i]) or s.town.p.things.has(ids[i]): continue
		_nodes.append(s.town.add("d_tear", at.x, at.z, 45, {"c": Cast.ink(s.dreams[q.key].own).to_html(false), "n": i}, {"id": ids[i], "name": "A seam", "free": true}))
		s.town.p.things[ids[i]].reach = 2.2


func _pressed(id: String) -> void:
	Sound.play("fizz")
	g.bark(["It's shut. Whoever was peeking through it has gone to peek somewhere else.", "That's street again. There's one square of sidewalk that still dreams a bit, if you stand on it.", "You press it flat. It goes \"mmmf\", like somebody who'd nearly finished a sentence."][int(id.right(1))])
	s.town.p.remove(id)
	await g.wait(0.4)


func _unstuck(id: String, a: int) -> void:
	var l: Array = putting().get("folk", [])
	var q: Array = STUCK[(a / 5 + l.find(id.substr(1))) % STUCK.size()]
	await g.talk([[id.substr(1), q[0]], q[1]])
	Sound.play("chime", -6.0)
	g.tip(1.0)


func _start_big(w: Array, q: Dictionary) -> void:
	if is_instance_valid(_herd): return
	var at := roomy(middle(q), _step_of(q))
	_herd = s.town.add(w[0], at.x, at.z, 45, w[1], {"free": true, "s": float(w[2]) * 1.7})
	_herd.set_meta("always", true)
	_nodes.append(_herd)


## Pushes it along. If it's been pushed into a corner there's no getting behind, it finds its own way out.
func herding(n: Node3D, home: Vector3, dt: float) -> bool:
	if not is_instance_valid(n): return false
	if n.position.x > 90.0 or n.position.x < 3.0 or n.position.z > 57.0 or n.position.z < 3.0:
		var at := roomy(n.position.clamp(Vector3(10, 0, 10), Vector3(82, 0, 50)) * Vector3(1, 0, 1), home)
		n.position = Vector3(at.x, n.position.y, at.z)
		g.bark("It had a look at the edge, and it's come back.")
	return s.herd(n, home, dt, 4.4, 1.9, 3.2, 0.9)


## Somewhere near there with space all round it, and a way out of it wide enough for something big.
func roomy(near_: Vector3, home: Vector3) -> Vector3:
	var p := s.town.p
	for i in 60:
		var at := p.nearest_free(near_ + Vector3(2.0 + i * 0.12, 0, 0).rotated(Vector3.UP, i * 2.4))
		if p.hits(at, 1.7) or p.room_of(at) >= 0 or at.distance_to(g.you.position * Vector3(1, 0, 1)) < 2.6: continue
		var way := p.path(at, home)
		if way.size() > 8 and not p.hits(way[4], 1.1) and not p.hits(way[7], 1.1): return at
	return p.nearest_free(near_)


func _gone_in(_id: String) -> void:
	Sound.play("whoosh")
	await g.talk([Fresh.of(["It goes in, a corner at a time. The door shuts behind it, and leans.", "The door opens. It breathes in. It goes through with a noise like a cork.", "It won't fit. You tell it that. It's so embarrassed that it does.",
		"It wipes its feet. It didn't have feet. It's grown some, for the mat.", "It goes in backward, so that it can wave.", "It's in. A bit of it's still out. You hold the door, and you both look the other way, and then it's in.", "The room goes \"oof\". Then it goes \"ahh\"."])])
	if is_instance_valid(_herd): _herd.queue_free()
	_herd = null


# ---------------------------------------------------------------- walking them home

func _wake() -> void:
	var q := putting()
	_walk = {"who": whose(q).map(func(k: String) -> String: return s.dreams[k].own), "gone": 0.0, "stop": [], "look": false, "way": PackedVector3Array(), "to": _step_of(q)}
	for i in roundi(Settings.by(1.0, 2.0)): _walk.stop.append(9.0 + i * 13.0)


func _node(i: int) -> Node3D:
	var id := "@" + String(_walk.who[i])
	return s.town.p.things[id].node if s.town.p.things.has(id) else null


## They've stopped, or been left behind, or it's on to the door.
func _lead() -> Vector3:
	if _walk.is_empty() or _node(0) == null: return g.you.position
	var n := _node(0)
	if _walk.look or n.position.distance_to(g.you.position) > 6.0: return n.position * Vector3(1, 0, 1)
	return _walk.to


func _walking(dt: float) -> bool:
	if _walk.is_empty(): _wake()
	if _node(0) == null: return true # there's nobody there, and nobody to be cross with about it
	var first := _node(0)
	var me := first.position * Vector3(1, 0, 1)
	var you := g.you.position * Vector3(1, 0, 1)
	var before := me
	if _walk.look:
		if you.distance_to(me) < 1.9:
			_walk.look = false
			g.bark("(asleep) Coming." if _walk.who[0] != "Biscuit" else "(ASLEEP) COMING.", first, 2.05)
	elif not _walk.stop.is_empty() and _walk.gone > float(_walk.stop[0]) and me.distance_to(_walk.to) > 6.0:
		_walk.stop.pop_front()
		_walk.look = true
		g.bark(["(asleep) Is that a bench? I'll just...", "(asleep) I've left the oven on. I don't have an oven.", "(asleep) Five more minutes.", "(asleep) I know you. You're a lighthouse."][int(_walk.gone + _t) % 4] if _walk.who[0] != "Biscuit" else "(ASLEEP) SMELL.", first, 2.05)
	elif me.distance_to(_walk.to) < 2.2: return true
	else:
		var near := you.distance_to(me)
		var to: Vector3 = _walk.to if near < 6.5 and you.distance_to(_walk.to) < 4.0 else you
		if near < 9.0 and (near > 1.6 or to != you): _follow(first, to, dt, "way")
	var now := first.position * Vector3(1, 0, 1)
	_walk.gone = float(_walk.gone) + now.distance_to(before)
	if _walk.who.size() > 1 and _node(1):
		if _node(1).position.distance_to(now) > 1.7: _follow(_node(1), now, dt, "way2")
		elif _node(1) is Person: (_node(1) as Person).speed = 0.0
	if first is Person and now == before: (first as Person).speed = 0.0
	putting()["at"] = [now.x, now.z]
	return false


func _follow(n: Node3D, to: Vector3, dt: float, k: String) -> void:
	var me := n.position * Vector3(1, 0, 1)
	var way: PackedVector3Array = _walk.get(k, PackedVector3Array())
	if way.is_empty() or way[-1].distance_to(to) > 1.2:
		way = g.place.path(me, to)
		if not way.is_empty(): way.remove_at(0)
	if not way.is_empty():
		var d := (way[0] - me) * Vector3(1, 0, 1)
		var pace := 3.6 if g.robot == null else 9.0
		me += d.limit_length(pace * dt)
		if d.length() < 0.15: way.remove_at(0)
		n.position = Vector3(me.x, maxf(g.place.floor_at(me), -9.0) + (0.0 if n is Person else absf(sin(_t * 9.0)) * 0.2), me.z)
		if n is Person:
			(n as Person).speed = pace
			n.turn(atan2(d.x, d.z))
		else: n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 9.0))
		for id: String in _walk.who: if _node(_walk.who.find(id)) == n: s.town.p.things["@" + id].at = me
	_walk[k] = way


func _in_bed(_id: String) -> void:
	var q := putting()
	var keys := whose(q)
	var who: String = s.dreams[q.key].own
	Sound.play("door")
	await g.ui.fade(1.0, 0.5)
	await g.play(Beds.make(who, q.key))
	await g.ui.fade(1.0, 0.1)
	var pay := 6.0 + 2.0 * mini(3, int(q.nights)) + (7.0 if keys.size() > 1 else 0.0)
	var name_ := called(q)
	G.flags["loose"] = all().filter(func(w: Dictionary) -> bool: return w != q)
	G.flags["put_back"] = int(G.flags.get("put_back", 0)) + 1
	G.flags["made_up"] = int(G.flags.get("made_up", 0)) + 1
	G.flags.erase("putting")
	r.season.did_room()
	r.sandbox.count("back")
	_walk = {}
	drop_steps()
	s.n = s.index["rest"]
	s.now = s.steps[s.n]
	G.step_id = "rest"
	_cross("")
	s.town.settle()
	dress()
	Sound.play("lock", -6.0)
	await g.ui.fade(0.0, 0.5)
	await g.talk([Fresh.of(["The street gives a sort of shrug, and it's a street again.", "The street looks down at itself, and remembers. It's a street.", "It all goes back to being a street. One of the lampposts takes a bit longer.", "There's a small pop, and it's only Main. You'd gotten used to it the other way.", "The street has a stretch, and puts its curbs back on.", "It's a street again. It's still a bit warm, where the dream was."]) if all().is_empty() else Fresh.of(["That's one of them. The street gets a bit of itself back.", "One in. The lampposts at that end stand up straighter.", "That's another corner that's only a corner.", "One less. Somebody's found their front step again. They say hello to it.", "That one's home. The mailbox has stopped floating. It misses it."])])
	g.tip(pay)
	if keys.size() > 1:
		var met: Dictionary = G.flags.get("pairs", {})
		if Mash.has(keys[0]) and not met.has(Mash.pair(keys[0], keys[1])):
			met[Mash.pair(keys[0], keys[1])] = true
			G.flags["pairs"] = met
			g.ui.toast(_up(name_), "Two dreams that hadn't met. Now they have.", UI.PINK)
		g.postcard()
	s.now = {} # so that the step after this one's the rounds, and not whatever was after those
	s.n = s.index["rest"] - 1
