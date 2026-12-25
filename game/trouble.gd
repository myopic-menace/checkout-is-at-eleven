class_name Trouble
extends RefCounted
## Small things that go wrong in town, and somebody who'd be glad of a hand. Nobody has to: it'll have blown over by the morning.
## How often is up to how unlucky the town is (see sandbox.gd). What's wrong is in G.flags.trouble: {k, who, seed, day, done}.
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
	"lights": ["Walt", "All the lights have gone out.", "Something's had the plugs out. ALL the plugs. It's dark as a boot. There's three of them, up and down the street. You couldn't push them back in?", "There she goes. Don't ask me what's on that circuit. I think it's the sky."],
	"washing": ["Doris", "The laundry's made a run for it.", "I only turned my back, dear. I'd hung them all out, and they looked at each other, and they WENT. Would you?", "That's all of them. I'll use the good clothespins."],
	"gnomes": ["Gil", "Gil's gnomes are playing hide and seek.", "They've got out. The gnomes. They're hiding. They think it's FUNNY. You can hear them giggling when you're close. It goes right through me.", "All present. That one's not mine, but he can stay."],
	"cases": ["Nell", "There's a coach in, and nobody's carried anything.", "Three suitcases at the bus stop, and somebody's been clever with the labels. They're not numbers. They're SUMS. Could you see them to the right doors?", "All in the right rooms. I've had a word with whoever does the labels. He's five."],
	"plates": ["Bev", "Bev's short of a pair of hands.", "Hon! I've eleven plates for the pool, and Mae's only got the two arms. Can you walk and hold still at the same time?", "Look at that. I'd have you on the floor any day. I mean serving."],
	"quiz": ["June", "June's testing the staff.", "I'm marking the staff for general knowledge. It's for the review. Three questions. Don't look at the postcard rack, it doesn't know either.", "I shall put \"well informed\". I've never put that before. I've had to look up how to spell it."],
	"stray": ["Lou", "There's something big in the road.", "It's just standing there. I've asked it nicely. It wants a push, down to the bus stop. There's one along at noon.", "It's in the line. It let a lady go first."],
	"card": ["Pim", "It's somebody's birthday.", "It's %s's birthday and nobody's signed the CARD! I'd do it, but they can read my writing, so they'd know! Can you get three people?", "That's the best card there's ever been. I drew the goose."],
	"pairs": ["Doris", "The socks have been shuffled.", "They were in twos, dear, and then somebody opened a window. You've got young eyes.", "Every one of them's got somebody. I'll just be a minute. It's the steam."],
	"race": ["Leon", "Leon's looking for somebody to beat.", "Around the flags! You and me! There's five of them! I've been stretching since SIX!", ""],
	"jars": ["Gil", "Gil's shelf has come down.", "The air's all over the floor! I mean the JARS are. The air's all right. Could you stack them? I shake.", "Seven high! I'll put a rope around it and charge."],
	"chop": ["Mae", "There's soup for forty, and one Mae.", "There's a coach party wants soup. If you do the chopping, I'll do the worrying. It goes better to a tune.", "That's soup. That's about the most soup there's ever been."],
	"pears": ["Kit", "It's raining fruit on the gift shop.", "There's fruit coming off the ROOF. I don't sell fruit. We haven't got a tree. Here's a basket. I'm not going out there.", "I'll put a sign up. FRUIT, it'll say. MIND."],
	"tune": ["Mavis", "Mavis is one voice short.", "We've a choir, dear, and nobody to be the other bit. You only have to sing back what they sing. I'd do it, but I'm all the first bit.", "Oh, that was LOVELY. I'd have cried, but it'd get in my ears."]}
const STRAYS := [["cow", "a cow", 1.0], ["dinosaur", "a dinosaur", 0.6], ["d_piano", "a grand piano", 0.8], ["tractor", "a tractor nobody's driving", 0.8], ["d_bigtom", "a tomato", 0.5], ["statue", "a statue of somebody", 0.8], ["d_teapot", "a teapot", 0.0]]
const CASES := [["Half of a dozen, and then the one after that.", 7], ["As many as a spider's got legs.", 8], ["Two, and two more, and a bit of a think, and take away one.", 3], ["All your fingers. Not the thumbs. And then the thumbs.", 10], ["A cat's lives.", 9], ["A dozen. I got bored.", 12], ["A handful.", 5], ["Wheels on a car. One car.", 4], ["Sides on a snowflake.", 6], ["Moons you can see from here.", 1], ["Socks, if you're lucky.", 2]]
const SIGNED := ["I put \"Many happy returns\". Then I thought about it, and I put \"but not of the toaster\".", "I've done a drawing. It's a horse. It's a chair now.", "I put my name. Then I put it again, in case they didn't believe me.", "\"To whoever it is.\" There. That's from the heart.", "I wrote the inside of a joke. The outside of it's on last year's.", "I've signed it from my cat. I haven't got one. It'll give them something to ask about.", "I put \"You don't look it\". I didn't say what.", "I pressed too hard. It's on the next eleven cards as well."]


func now() -> Dictionary: return G.flags.get("trouble", {})
func waiting() -> bool: return not now().is_empty() and not now().get("done", false) and int(now().day) == r.season.rested() and s.now.get("id", "") == "rest" and not r.day.on()
func on() -> bool: return G.flags.get("fixing", false) and not now().is_empty()


## What's gone wrong today, if anything has.
func deal() -> void:
	G.flags.erase("trouble")
	var n := r.season.rested()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("trouble%d%s%d" % [n, G.called, int(r.sandbox.set_().get("seed", 0))])
	var odds: float = [0.0, 0.15, 0.5, 0.8, 1.0][r.sandbox.dial("unlucky")]
	if not r.sandbox.on() and n < 3 or n == 0 and r.sandbox.dial("unlucky") < 3: odds = 0.0
	if rng.randf() >= odds: return
	var had: Array = G.flags.get("troubles", [])
	var l := ALL.keys().filter(func(k: String) -> bool: return not k in had)
	var k: String = l[rng.randi() % l.size()]
	had.append(k)
	while had.size() > 9: had.pop_front() # not the same one again for a good while
	G.flags["troubles"] = had
	G.flags["trouble"] = {"k": k, "seed": rng.randi() % 1000000, "day": n, "done": false}


func who() -> String:
	var w: String = ALL[now().k][0]
	if s.town.p and s.town.p.folk.has(w) and r.loose._of(w).is_empty(): return w
	return "Maureen"


func morning() -> void:
	if not waiting(): return
	await g.talk([["Maureen", ["%s", "You'll want to know. %s", "I don't want to worry you. %s", "It's started. %s"][int(now().seed) % 4] % ALL[now().k][1]], ["Maureen", "%s is the one to see. If you've a minute. It'll have blown over by tomorrow." % who() if who() != "Maureen" else "I'm the one to see. If you've a minute."]])


func errand() -> Array: return ["@" + who()] if waiting() else []
func notes() -> Array: return [["%s See %s" % [ALL[now().k][1], who()], false, "trouble"]] if waiting() else []


func chat(w: String) -> bool:
	if on() and s.now.get("id", "").begins_with("o_"): return false
	if not waiting() or w != who(): return false
	var q: Array = ALL[now().k]
	var said: String = q[2]
	if now().k == "card": said = said % _whose()
	var card: Array = now().get("folk", [])
	await g.talk([[w, said]])
	if await g.ask("You", "It'd only take a few minutes.", ["Leave it with me.", "Not just now."], 1) == 1: return true
	G.flags["fixing"] = true
	G.flags.erase("stood")
	for them: String in card + [w]: r.loose.hold(them)
	for f: String in G.flags.keys(): if f.begins_with("o_"): G.flags.erase(f)
	add_steps()
	s.n = s.index["o_0"]
	await s.begin_step()
	return true


## Whether it's dark because of it.
func dark() -> bool: return not now().is_empty() and now().k == "lights" and not now().get("done", false) and int(now().day) == r.season.rested() and s.now.get("id", "").left(2) in ["re", "o_"]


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
		"race": out = [{"goal": "Beat Leon around the flags", "sub": "Five of them, in order. GO!", "start": _line_up, "live": _racing, "bot": func() -> Vector3: return _flag(), "arrow": func() -> Vector3: return _flag() + Vector3(0, 3.0, 0), "do": _raced}]
		_: out = [{"goal": "Give %s a hand" % w, "auto": true, "do": _play.bind(now().k)}]
	if not now().k in ["race", "quiz", "card", "plates", "pairs", "jars", "chop", "pears", "tune"]: out.append({"goal": "Tell %s it's done" % w, "at": "@" + w, "do": _done})
	else: out[-1]["do"] = _and_done.bind(out[-1]["do"])
	r.put_out(out)


func _and_done(id: String, first: Callable) -> void:
	await first.call(id)
	await _done(id)


func _done(_id: String) -> void:
	var said: String = ALL[now().k][3]
	var w := who()
	now()["done"] = true
	G.flags.erase("fixing")
	G.flags["troubles_done"] = int(G.flags.get("troubles_done", 0)) + 1
	clean()
	g.stage.relight()
	if said != "": await g.talk([[w, said]])
	g.tip(4.0 + int(now().seed) % 7 * 0.5)
	if int(G.flags.troubles_done) % 5 == 0: g.postcard()
	r.sandbox.count("trouble")
	var by_hand: bool = s.now.has("at") # those don't go on to the next one by themselves, once this one's gone
	r.loose.drop_steps()
	s.now = {}
	s.n = s.index["rest"] - 1
	if by_hand:
		s.n += 1
		await s.begin_step()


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
	r.chase = Chase.on(g, "Catch the laundry", _all_over(n, 3), func(i: int, at: Vector3) -> Node3D: return _add(kinds[i % 4][0], at, i * 50, kinds[i % 4][1], kinds[i % 4][2]), ["Still damp.", "In the basket.", "That's a vest. I think it's a vest.", "It was nearly at the bus stop.", "Come here. You're a TOWEL.", "It says it wanted to see the sea."], 3.8)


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
			g.bark(["Found you. \"AW.\"", "It wasn't hiding. It was STANDING.", "It says that one didn't count. It had its eyes shut.", "That's cheating. That's a hedge.", "It's holding a very small fishing rod, very innocently."][_hid.size() % 5])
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
	await g.talk([[id.substr(1), "Whose is it? Ooh. Give it here." if i % 2 else "Is it that time already? Have you got a pen? Not THAT pen."], [id.substr(1), SIGNED[i % SIGNED.size()]]])


func _give(_id: String) -> void:
	Sound.play("cheer")
	await g.talk([[_whose(), ["It's not my birthday. It's the nicest thing that's ever happened to me.", "You all REMEMBERED. I'd forgotten.", "Is that a goose? That's a GOOSE. I'm going to need a minute."][int(now().seed) % 3]]])


# ---------------------------------------------------------------- questions, and things to do with your hands

func _quiz(_id: String) -> void:
	var rng := _rng(4)
	var l := Patter.FACTS.duplicate()
	var got := 0
	var w := who()
	for i in 3:
		var q: Array = l.pop_at(rng.randi() % l.size())
		var a := await g.ask(w, q[0], q[1])
		if g.robot: a = q[2]
		got += int(a == q[2])
		Sound.play("good" if a == q[2] else "bad", -6.0)
		await g.talk([[w, ("Correct. " if a == q[2] else "No. ") + q[3]]])
	if got == 3: g.tip(3.0)


func _play(_id: String, k: String) -> void:
	var m: Mini
	match k:
		"plates": m = Small2.Balance.new({"head": "Eleven plates"})
		"pairs": m = Small2.Pairs.new({"head": "Who goes with whom"})
		"jars": m = Small.Stack.new({"head": "Seven jars of air", "n": 7})
		"chop": m = Small2.Chop.new({"head": "Soup for forty"})
		"pears": m = Small2.Basket.new({"head": "Mind your head", "n": 11})
		"tune": m = Small.Choir.new({"head": "You're the other bit", "who": ["Doris", "Leon", "Burt", "Mavis"], "rounds": [3, 4, 5]})
	var how := await g.play(m)
	if how > 0.7: g.tip(2.0)


# ---------------------------------------------------------------- a race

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
	var f: Node3D = _add("d_squirrel", pts[0], 0, {}, 0.5) if r.sandbox.rule("boss") or not s.town.p.folk.has("Leon") else s.town.p.folk["Leon"]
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
	g.ui.goal("Beat Leon around the flags", "%d of 5.  Leon's %s" % [int(_race.at), "nearly done!" if to > float(_race.long) * 0.85 else "on number %d" % (1 + int(5.0 * to / float(_race.long)))])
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
		g.tip(3.0)
		await g.talk([["Leon", ["You WON! That's all right. I was only doing it for the wind in my mustache.", "I'd have had you, if it wasn't for the running part.", "Again tomorrow? I'll bring different legs."][int(now().seed) % 3]]])
	else: await g.talk([["Leon", ["I WON! I've never WON! What do I do? Do I SIT DOWN?", "First! I'm going to need a bigger mantelpiece. I'm going to need A mantelpiece.", "Good race! You nearly had me at the flag! One of the flags!"][int(now().seed) % 3]]])
	s.town._part = ""
	s.town.settle()
