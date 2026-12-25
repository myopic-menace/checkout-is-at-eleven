class_name Unlike
extends RefCounted
## No two days alike. Every day off the story there's something about town that wasn't there yesterday and won't be tomorrow, to look at
## and to do something with. It never has to be done. Which one it is comes out of a bag, so none comes round again till they all have.

## What's said about it first thing, what it says in the notes, and what's said when it's done.
const ALL := {
	"tune": ["Somebody's been at the road in the night. It's got notes on it.", "The road's got a tune in it, if you walk on it right", "That's the one. The whole street's humming it. The street sweeper's going to be late."],
	"balls": ["There are three balls out there the size of armchairs. Whatever's throwing them wants them back.", "Three very big balls want knocking into the pool", "That's all three. Somewhere a long way off, something wags."],
	"snow": ["It's snowed. Only here. You can see where it stops.", "There's snow enough for a snowman. Roll three balls till they're big", "He's got a hat. Nobody gave him a hat. He'll be gone by the morning, and he's all right about it."],
	"doors": ["There are four doors in town that weren't there yesterday. They don't go in anywhere. They go to each other.", "Four doors have turned up. Go through both pairs", "That's both of them. You've been to the far end of town twice, and you've only walked home."],
	"dominoes": ["There's a line of dominoes down the middle of the street. Nobody's going near it. Everybody's looking at you.", "The street's full of dominoes. Knock the first one", "All down. Four people clap, and a fifth says it was the wind."],
	"bubbles": ["Somebody's left the bath running. There are bubbles all over town, and there's something in every one.", "Eleven bubbles are loose in town, each with something in it", "That's the last. The air's clean behind the ears."],
	"calls": ["There's a telephone ringing in the street. There isn't a telephone in the street.", "There's a phone ringing somewhere in the street", "It's stopped. The booth's gone, and there's a dry patch where it was."],
	"moon": ["The moon's in the parking lot. It's got its eyes open. It says it can't settle.", "The moon's in the parking lot, and it can't settle", "Up it goes. It'll be early tonight."],
	"pancake": ["There's a pancake in the road. It's thirty feet round, and it's got a lot of give.", "There's a very big pancake in the road. Bounce on it, higher and higher", "Four in a row. You could see your room. You could see the moon's bald patch."],
	"sheep": ["There's a line of sheep in the lot. They say they can't get to sleep till somebody's counted them.", "Some sheep in the parking lot want counting", "They write it down, and lie down, and that's them."]}
const PAY := 4.0
const NOTES := [1.0, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888, 2.0]
const TUNE := [0, 2, 4, 2, 5, 4, 2, 1, 3, 2, 0]
const POOL := Rect2(23.3, 20.3, 11.4, 8.3)
const MAN := Vector3(30.0, 0, 19.0) # where the snowman goes
const CAKE := Vector3(27.5, 0, 40.8)
const DOORS := [[Vector3(20.0, 0, 18.4), "e85a7a"], [Vector3(84.0, 0, 39.6), "e85a7a"], [Vector3(57.4, 0, 39.0), "3aa0c8"], [Vector3(20.0, 0, 48.0), "3aa0c8"]]
const POPS := ["It had a yawn in it. You've caught it.", "Somebody's whistling, in this one. Now it's you.", "A smell of toast. Yours, if you want it.", "It said \"finally\".", "There was a very small room in there, with the bed made.", "The end of a joke. It was a good one, too.",
	"\"...and THAT'S where I left them.\"", "It had last Tuesday in it.", "Somebody's good idea. It's gone up over the diner.", "Nothing. It was a decoy.", "A whole second of quiet."]
const CALLS := [[["The Phone", "Is that you?"], ["You", "Yes."], ["The Phone", "Oh, good. It's me. I'm only calling to say I got there."], "It hangs up. It sounds pleased."],
	[["The Phone", "Hello, is that the motel? What time's checkout?"], ["You", "Eleven."], ["The Phone", "I KNEW it. I've had a bet on. Thank you."]],
	[["The Phone", "Have you got a room with a view?"], ["You", "Which view?"], ["The Phone", "Any. I've been in a telephone."]],
	[["The Phone", "This is a recording. If you'd like to speak to a person, so would I."], "You stay on for a bit. It doesn't say anything else. It doesn't hang up, either."],
	[["The Phone", "Don't look around."], ["You", "Why not?"], ["The Phone", "There's nothing there. I didn't want you to be let down."]],
	[["The Phone", "Wrong number."], ["You", "You called me."], ["The Phone", "I know. I'm telling you what you're going to say when I ask for Gerald."]]]

const SOLID := ["d_bigdoor", "d_tallphone", "u_moon", "d_snowman"]

var g: Game
var s: Story
var _shown := ""
var _put: Array = [] # everything that's been put out
var _t := 0.0
var _on := -1 # the slab that's being stood on
var _balls: Array = [] # [what it looks like, which way it's going, how it's turned, how big]
var _row: Array = [] # the dominoes: [what it looks like, which way it faces, how far over it is, when it's to go, which way]
var _down := 0.0
var _rising := false # they get themselves up again
var _spring: Spring
var _cake := 0.0
var _t_cake := -1 # the day it was last explained
var _flock: Array = []


# ---------------------------------------------------------------- which one it is

func _rested() -> int: return int(G.flags.get("rested", 0))


## Today's, dealt the first time anybody asks.
func today() -> Dictionary:
	var q: Dictionary = G.flags.get("unlike", {})
	if q.is_empty() or int(q.day) != _rested():
		q = {"day": _rested(), "k": which(_rested(), G.called), "got": [], "done": false}
		G.flags["unlike"] = q
	return q


static func which(day: int, name_: String) -> String:
	var bag := func(i: int) -> Array:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("unlike%d%s" % [i, name_])
		var l := ALL.keys()
		for j in range(l.size() - 1, 0, -1):
			var w := rng.randi() % (j + 1)
			var was: String = l[j]
			l[j] = l[w]
			l[w] = was
		return l
	var n := ALL.size()
	var l: Array = bag.call(day / n)
	if day >= n and l[0] == bag.call(day / n - 1)[-1]: l.insert(1, l.pop_front()) # not the same one two days running
	return l[day % n]


## Whether there is one just now. Not while somebody's story's going on, or a race against the clock.
func on() -> bool:
	return s.now.get("id", "").left(2) in ["re", "o_"] and (s.now.id == "rest" or s.now.id.begins_with("o_")) and G.place == "town" and not s.nights.on() and not s.rounds.day.on() and not s.rounds.bell.on


func k() -> String: return today().k if on() else ""
func done() -> bool: return today().done
func got(i: int) -> bool: return today().got.any(func(q: Variant) -> bool: return int(q) == i)


func notes() -> Array: return [[ALL[k()][1], done(), "unlike"]] if on() else []


## What the arrow would point at.
func errand() -> Array:
	if not on() or done(): return []
	var p := s.town.p
	var l: Array = p.things.keys().filter(func(id: String) -> bool: return id.begins_with("u_"))
	l.sort_custom(func(a: String, b: String) -> bool: return p.things[a].at.distance_to(g.you.position) < p.things[b].at.distance_to(g.you.position))
	return l.slice(0, 1)


## Said first thing, on a day when nobody's got anything else to say.
func morning() -> void:
	if not on() or s.rounds.trouble.waiting() or s.rounds.season.dow() == 0 or not s.rounds.season.special().is_empty(): return
	await g.talk([ALL[k()][0]])


# ---------------------------------------------------------------- putting it out

func _add(kind: String, at: Vector3, turn: float, o := {}, size := 1.0, id := "", name_ := "") -> Node3D:
	var n := s.town.add(kind, at.x, at.z, turn, o, {"free": true, "s": size} if id == "" else {"id": id, "name": name_, "free": true, "s": size})
	n.set_meta("always", true)
	_put.append([id, n])
	if kind in SOLID: s.town.p.block(n.position, n.get_meta("size") * size, turn, n) # and not walked through
	return n


## Somewhere for the arrow to point. There's nothing to press.
func _here(id: String) -> void: s.town.p.things[id].use = false


func clean() -> void:
	var p := s.town.p
	if p and is_instance_valid(p):
		for q: Array in _put:
			if not is_instance_valid(q[1]) or not p.is_ancestor_of(q[1]): continue
			if p.blocks.values().any(func(l: Array) -> bool: return l.any(func(b: Array) -> bool: return b[1] == q[1])): p.unblock(q[1])
			if q[0] != "" and p.things.has(q[0]): p.remove(q[0])
			else: q[1].queue_free()
		if s.nights._dressed != "" and not s.nights.on(): s.nights._snow(p, false)
		if not _put.is_empty(): p._mark_paths()
	_put = []
	_balls = []
	_row = []
	_flock = []
	_on = -1
	if _spring and _spring.up > 0.0: _spring.stop()
	_spring = null


func dress() -> void:
	var p := s.town.p
	var is_ := "" if not on() else "%s %d %d %s" % [k(), _rested(), p.get_instance_id(), G.called]
	if is_ == _shown: return
	clean()
	_shown = is_
	if is_ == "": return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(_rested()) + 9
	var over := done()
	s._way_t = 0.0
	match k():
		"tune":
			for i in 8: _add("u_tile", Vector3(30.0 + i * 2.5, 0, 40.9), 0, {"c": Color.from_hsv(i / 8.0, 0.4, 0.95).to_html(false)})
			if not over:
				_add("u_marker", _slab(TUNE[0]), 0, {}, 1.0, "u_next", "The next note")
				_here("u_next")
		"balls":
			for i in 3:
				var at: Vector3 = p.nearest_free([Vector3(37.4, 0, 18.8), Vector3(18.4, 0, 22.4), Vector3(25.4, 0, 35.4)][i])
				if got(i): at = Vector3(26.0 + i * 3.0, 0, 23.0 + i % 2 * 2.0)
				_ball("d_ball", at, 0.85, {"r": 0.85}, i, "A big ball")
		"snow":
			s.nights._snow(p, true)
			if over: _add("d_snowman", MAN, 45, {}, 1.5)
			else:
				for i in 3:
					if got(i): _stacked(i)
					else: _ball("u_snowball", p.nearest_free([Vector3(20.0, 0, 34.8), Vector3(44.5, 0, 24.0), Vector3(29.0, 0, 33.0)][i]), 0.42, {}, i, "A snowball")
		"doors":
			for i in 4:
				var id := "u_door%d" % i
				_add("d_bigdoor", DOORS[i][0], 45, {"w": 1.5, "h": 2.1, "c": DOORS[i][1]}, 1.0, id, "A door to somewhere else")
				p.things[id].use = true
				p.things[id].verb = "Go through"
				p.things[id].reach = 1.8
		"dominoes": _line_up()
		"bubbles":
			var taken := []
			for i in POPS.size():
				var at: Vector3 = s.rounds.loose._spot(rng, i % Loose.AREAS.size(), taken, 4.0)
				if got(i): continue
				var id := "u_bubble%d" % i
				_add("u_bubble", at, 0, {"c": Color.from_hsv(rng.randf(), 0.4, 1.0).to_html(false)}, rng.randf_range(0.8, 1.15), id, "A bubble")
				_here(id)
		"calls": if not over: _ring()
		"moon": if not over: _use("u_moon", Vector3(25.0, 0, 34.8), 45, {}, 1.0, "u_moon", "The moon", "See what's up", 2.6)
		"pancake":
			_add("u_pancake", CAKE, 0, {}, 1.0, "u_cake", "A pancake")
			_here("u_cake")
			_spring = Spring.new(g, 5.0, 2.0)
			_cake = 0.0
		"sheep":
			_add("u_hurdle", Vector3(26.5, 0, 34.8), 0)
			for i in 9: _flock.append(_add("d_sheep", Vector3.ZERO, 90, {"n": i + 1, "hat": i % 4}, 0.9))
			_gather()
			if not over: _use("u_hurdle", Vector3.ZERO, 0, {}, 0.01, "u_sheep", "Some sheep", "Count them", 3.2, Vector3(26.5, 0, 35.8))
	p._mark_paths()


func _use(kind: String, at: Vector3, turn: float, o: Dictionary, size: float, id: String, name_: String, verb: String, reach: float, where := Vector3.INF) -> void:
	_add(kind, at if where == Vector3.INF else where, turn, o, size, id, name_)
	var q: Dictionary = s.town.p.things[id]
	q.use = true
	q.verb = verb
	q.reach = reach


# ---------------------------------------------------------------- all the time

func tick(dt: float) -> void:
	if g.place == null or s.town.p == null or not is_instance_valid(s.town.p): return
	if G.place != "town":
		_shown = "" if _shown == "" else _shown
		return
	dress()
	if _shown == "": return
	_t += dt
	match k():
		"tune": _tune()
		"balls", "snow": _roll(dt)
		"dominoes": _topple(dt)
		"bubbles": _pop()
		"calls": _ringing(dt)
		"moon": if s.town.p.things.has("u_moon"): s.town.p.things.u_moon.node.position.y = 0.08 + sin(_t * 1.3) * 0.08
		"pancake": _bounce(dt)


func use(id: String) -> bool:
	if not id.begins_with("u_"): return false
	if id.begins_with("u_door"): await _through(int(id.right(1)))
	elif id == "u_phone": await _answer()
	elif id == "u_moon": await _settle_moon()
	elif id == "u_sheep": await _count()
	return true


func _tick_off(i: int) -> void:
	if not got(i): today().got.append(i)


## It didn't have to be, and it is.
func finish() -> void:
	if done(): return
	today().done = true
	G.flags["unlike_done"] = int(G.flags.get("unlike_done", 0)) + 1
	Sound.play("win", -4.0)
	g.ui.toast("Not something you do every day", ALL[k()][2], UI.AMBER)
	g.tip(PAY)
	if int(G.flags.unlike_done) % 5 == 0: g.postcard()
	if g.busy == 0: G.save()


# ---------------------------------------------------------------- one at a time

func _slab(i: int) -> Vector3: return Vector3(30.0 + i * 2.5, 0, 40.9)


func _tune() -> void:
	var me := g.you.position
	var i := roundi((me.x - 30.0) / 2.5)
	if i < 0 or i > 7 or absf(me.z - 40.9) > 1.15 or absf(me.x - _slab(i).x) > 1.1: i = -1
	if i == _on: return
	_on = i
	if i < 0: return
	Sound.play("aah", -3.0, 0.75 * NOTES[i])
	g.dust(0.4)
	if done(): return
	var n: int = today().got.size()
	if TUNE[n] != i: return
	today().got.append(n)
	Sound.play("chime", -10.0, NOTES[i])
	if n + 1 >= TUNE.size():
		s.town.p.remove("u_next")
		finish()
		return
	var q: Dictionary = s.town.p.things["u_next"]
	q.at = _slab(TUNE[n + 1])
	q.node.create_tween().tween_property(q.node, "position", q.at, 0.2).set_trans(Tween.TRANS_SINE)


# ---- things that roll

func _ball(kind: String, at: Vector3, r: float, o: Dictionary, i: int, name_: String) -> void:
	var id := "u_ball%d" % i
	var n := _add(kind, at, 0, o, 1.0 if kind == "d_ball" else r * 2.0, id, name_)
	_here(id)
	_balls.append({"n": n, "i": i, "at": at * Vector3(1, 0, 1), "v": Vector3.ZERO, "turn": Basis.IDENTITY, "r": r, "snow": kind != "d_ball", "in": got(i)})
	if got(i): s.town.p.things.erase(id)


func _roll(dt: float) -> void:
	var p := s.town.p
	s._way_t -= dt
	for q: Dictionary in _balls.duplicate():
		if not is_instance_valid(q.n): continue
		if q["in"]:
			q.hop = minf(1.0, q.get("hop", 1.0) + dt * 1.8)
			q.n.position = q.get("from", q.at).lerp(q.at, q.hop) + Vector3(0, -q.r * 0.7 * q.hop + sin(q.hop * PI) * 2.2 + sin(_t * 1.4 + q.i * 2.0) * 0.07, 0)
			if q.hop >= 1.0 and q.erase("from"):
				Sound.play("splash", -2.0)
				g.stage.shake = 0.15
			continue
		var r: float = q.r
		var off: Vector3 = q.at - g.you.position * Vector3(1, 0, 1)
		if off.length() < r + 0.32 and g.busy == 0 and off.length() > 0.01:
			var way := off.normalized()
			if not q.snow: # they'd sooner go in than not
				var home: Vector3 = (Vector3(29, 0, 24) - q.at).normalized() if q.at.distance_to(Vector3(29, 0, 24)) < 17.0 else s._homeward(q.at, Vector3(29, 0, 19.0)) # round the truck, not through it
				if way.dot(home) > 0.0: way = way.lerp(home, 0.45).normalized()
			var fast := maxf(g.you.speed * (1.5 if not q.snow else 1.05), 2.0)
			if q.v.dot(way) < fast:
				if q.v.length() < 1.0: Sound.play("bonk" if not q.snow else "stepsoft", -14.0 if not q.snow else -6.0, 0.8)
				q.v = way * fast
		if q.v.length() < 0.05: continue
		var step: Vector3 = q.v * dt
		for axis: Vector3 in [Vector3(1, 0, 0), Vector3(0, 0, 1)]:
			var to: Vector3 = q.at + step * axis
			if not q.snow and POOL.has_point(Vector2(to.x, to.z)):
				_splash(q)
				break
			if p.hits(to, r * 0.8) and not p.hits(q.at, r * 0.8) or p.room_of(to) >= 0 or to.x < 3.0 or to.x > 88.0 or to.z < 14.0 or to.z > 56.0:
				q.v -= axis * q.v.dot(axis) * 1.7 # and back off it, so it's never left in a corner
				if q.v.length() < 1.6: q.v = (q.v + (g.you.position * Vector3(1, 0, 1) - q.at) * 0.4).limit_length(2.0)
			else: q.at = to
		if q["in"]: continue
		q.v *= exp(-dt * (0.8 if not q.snow else 2.6))
		var axle := Vector3.UP.cross(step)
		if axle.length() > 0.0001: q.turn = Basis(axle.normalized(), step.length() / r) * q.turn
		if q.snow:
			q.r = minf(1.0, r + step.length() * 0.036)
			r = q.r
		var big: float = 1.0 if not q.snow else r * 2.0
		q.n.basis = (q.turn as Basis).scaled(Vector3.ONE * big)
		q.n.position = q.at + Vector3(0, r, 0) - q.turn * Vector3(0, r, 0)
		p.things["u_ball%d" % q.i].at = q.at
		if q.snow and r >= 1.0: _pile_up(q)


func _splash(q: Dictionary) -> void:
	q["in"] = true
	_tick_off(q.i)
	s.town.p.things.erase("u_ball%d" % q.i)
	Sound.play("boing", -8.0)
	q["from"] = q.at # up, over the deck chairs, and in
	q["hop"] = 0.0
	q.at = Vector3(26.0 + q.i * 3.0, 0, 23.0 + q.i % 2 * 2.0)
	if today().got.size() >= 3: finish()
	else: g.bark("%s to go." % ["Two", "One"][today().got.size() - 1])


## Where each lot of snow goes in the end: [how high up, how big]
const STACK := [[0.0, 1.0], [1.55, 0.72], [2.65, 0.5]]


func _stacked(i: int) -> void: # by the order they were made, whichever they were
	var n: int = today().got.find(i)
	for j in today().got.size(): if int(today().got[j]) == i: n = j
	var node := _add("u_snowball", MAN, 30.0 * i, {}, STACK[n][1] * 2.0)
	node.position.y = STACK[n][0]


func _pile_up(q: Dictionary) -> void:
	_balls.erase(q)
	var n: int = today().got.size()
	_tick_off(q.i)
	s.town.p.things.erase("u_ball%d" % q.i)
	var node: Node3D = q.n
	Sound.play("whoosh", -6.0)
	var from := node.position
	var to := MAN + Vector3(0, STACK[n][0], 0)
	var t := node.create_tween()
	t.tween_method(func(w: float) -> void: node.position = from.lerp(to, w) + Vector3(0, sin(w * PI) * 5.0, 0), 0.0, 1.0, 0.9)
	t.parallel().tween_property(node, "scale", Vector3.ONE * STACK[n][1] * 2.0, 0.9)
	t.parallel().tween_property(node, "rotation", Vector3.ZERO, 0.9)
	t.tween_callback(func() -> void: Sound.play("land", -4.0))
	if n < 2:
		g.bark(["That's the bottom of him.", "That's his middle. He's coming on."][n])
		return
	t.tween_interval(0.3)
	t.tween_callback(func() -> void:
		if k() != "snow": return
		for w: Array in _put.duplicate():
			if is_instance_valid(w[1]) and w[1].position.distance_to(MAN) < 4.0:
				w[1].queue_free()
				_put.erase(w)
		_add("d_snowman", MAN, 45, {}, 1.5)
		Sound.play("pop")
		finish())


# ---- doors

func _through(i: int) -> void:
	var to: int = [1, 0, 3, 2][i]
	Sound.play("door")
	await g.wait(0.15)
	await g.whisk(s.town.p.nearest_free(DOORS[to][0] + Vector3(1.5, 0, 1.5)))
	Sound.play("door", -6.0, 0.8)
	_tick_off(i / 2)
	if done(): return
	if today().got.size() >= 2: finish()
	else: g.bark("That's the other end of town. It's still warm on this side.")


# ---- dominoes

func _line_up() -> void:
	_row = []
	var at := Vector3(28.0, 0, 41.0)
	for i in 34:
		var turn := sin(i * 0.38) * 0.55
		var way := Vector3(cos(turn), 0, sin(turn))
		var id := "u_domino" if i == 0 else ""
		var n := _add("u_domino", at, 0, {"n": (i * 11 + 3) % 49, "c": "d8483a" if i == 0 else "2a2444"}, 1.0, id, "The first domino")
		if i == 0: _here(id)
		_row.append({"n": n, "way": way, "a": 0.0, "due": -1.0, "side": 1.0, "at": at})
		_lean(_row[-1])
		at += way * 0.92
	_down = 0.0
	_rising = false


func _lean(q: Dictionary) -> void:
	if not is_instance_valid(q.n): return
	var up := Basis(Vector3.UP, atan2(q.way.x, q.way.z))
	q.n.basis = Basis(Vector3.UP.cross(q.way).normalized(), q.a * q.side) * up


func _topple(dt: float) -> void:
	var me := g.you.position * Vector3(1, 0, 1)
	if _rising:
		for q: Dictionary in _row:
			q.a = maxf(0.0, q.a - dt * 1.4)
			_lean(q)
		if _row.all(func(q: Dictionary) -> bool: return q.a == 0.0):
			for q: Dictionary in _row: q.due = -1.0
			_down = 0.0
			_rising = false
			Sound.play("stamp", -12.0)
		return
	var all := true
	for i in _row.size():
		var q: Dictionary = _row[i]
		if q.due < 0.0 and _down <= 0.0 and me.distance_to(q.at) < 0.6: # whoever walks into one's started it, both ways
			for j in _row.size():
				if _row[j].due >= 0.0: continue
				_row[j].due = _t + absi(j - i) * 0.09
				_row[j].side = (1.0 if j >= i else -1.0) if i > 0 else 1.0
			g.bark("Oh.")
		if q.due < 0.0 or _t < q.due:
			all = false
			continue
		if q.a == 0.0: Sound.play("clunk", -9.0, 1.0 + 0.8 * i / _row.size())
		var last: bool = i == (_row.size() - 1 if q.side > 0.0 else 0)
		var to := PI * (0.5 if last else 0.4)
		if q.a < to:
			q.a = minf(to, q.a + dt * (3.0 + q.a * 9.0))
			_lean(q)
			all = false
	if all and _down <= 0.0:
		_down = _t
		Sound.play("ding", -2.0)
		finish()
	elif _down > 0.0 and _t > _down + 9.0 and _row.all(func(q: Dictionary) -> bool: return me.distance_to(q.at) > 1.6): _rising = true # nobody's looking


# ---- bubbles

func _pop() -> void:
	var p := s.town.p
	for i in POPS.size():
		var id := "u_bubble%d" % i
		if not p.things.has(id): continue
		var q: Dictionary = p.things[id]
		q.node.position = q.at + Vector3(sin(_t * 0.7 + i) * 0.35, 1.05 + sin(_t * 1.1 + i * 2.0) * 0.22, cos(_t * 0.6 + i) * 0.35)
		if (q.node.position - g.you.position).length() > 1.35 or g.busy > 0 and g.robot == null: continue
		_tick_off(i)
		p.remove(id)
		Sound.play("pop", -2.0, 0.8 + today().got.size() * 0.07)
		g.bark(POPS[(i + _rested()) % POPS.size()])
		if today().got.size() >= POPS.size(): finish()


# ---- the telephone

func _ring() -> void:
	var rng := RandomNumberGenerator.new()
	var n: int = today().got.size()
	rng.seed = hash("ring%d" % (_rested() * 3 + n))
	var l := [2, 1, 5, 4, 3]
	s.town.p._mark_paths()
	_use("d_tallphone", s.rounds.loose._spot(rng, l[(_rested() + n * 2) % l.size()], [], 2.0), 45, {}, 0.85, "u_phone", "A telephone", "Answer it", 2.2)
	_t = 0.0


func _ringing(dt: float) -> void:
	if not s.town.p.things.has("u_phone") or g.busy > 0: return
	if fmod(_t, 2.6) < dt or fmod(_t + 2.25, 2.6) < dt:
		Sound.play("ring", clampf(-5.0 - s.town.p.things.u_phone.at.distance_to(g.you.position) * 0.5, -28.0, -5.0), 1.1)


func _answer() -> void:
	var n: int = today().got.size()
	await g.talk(CALLS[(_rested() * 3 + n) % CALLS.size()])
	_tick_off(n)
	s.town.p.remove("u_phone")
	Sound.play("pop", -6.0)
	if today().got.size() >= 3: finish()
	else:
		_ring()
		g.bark("It's gone. And it's ringing. It's ringing somewhere else.")


# ---- the moon

func _settle_moon() -> void:
	await g.talk([["The Moon", "I've been up all night. I'm ALWAYS up all night. I can't get the tide to go quiet."], ["You", "Which tide?"], ["The Moon", "All of it. It's my job. You couldn't slow it down for me?"]])
	if await g.ask("You", "It does look tired.", ["Go on, then.", "In a minute."], 1) == 1: return
	await g.play(Lull.new({"head": "In, and out", "n": 5, "said": ["That's the Atlantic.", "That's the other one.", "The little ones are coming along.", "It's shut one eye.", "Flat calm."]}))
	await g.talk([["The Moon", "Oh, that's it. That's lovely. I'll just... I'm meant to be up there, aren't I."]])
	var q: Dictionary = s.town.p.things["u_moon"]
	var n: Node3D = q.node
	s.town.p.things.erase("u_moon")
	Sound.play("whoosh", -8.0, 0.6)
	s.town.p.unblock(n)
	s.town.p._mark_paths()
	n.create_tween().tween_property(n, "position:y", 26.0, 4.0 if g.robot == null else 0.05).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	finish()


# ---- the pancake

func _bounce(dt: float) -> void:
	if _spring == null: return
	var far := (g.you.position * Vector3(1, 0, 1)).distance_to(CAKE)
	var over := far < 3.1
	if g.busy > 0:
		if _spring.up > 0.0: _spring.stop()
		return
	if over and g.ride.on: g.ride.off()
	_spring.tick(dt, over)
	if over and _t_cake != _rested() and _spring.go == 0 and _spring.up > 0.2: # it bounces a bit by itself, and that looks like all there is
		_t_cake = _rested()
		g.bark("It's springy. %s as I land, and I'd go a LOT higher." % Controls.key("use"))
	_cake = move_toward(_cake, 0.5 if over else 0.0, dt * 4.0)
	if over or _cake > 0.0: g.jump = maxf(_spring.up, 0.0) + _cake
	if _spring.landed > 0.0:
		var n: Node3D = s.town.p.things["u_cake"].node
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3(1.04, 0.6, 1.04), 0.06)
		t.tween_property(n, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if _spring.go >= 4: finish()


# ---- sheep

func _gather() -> void:
	for i in _flock.size():
		_flock[i].position = Vector3(20.4 + (i % 5) * 0.95, 0, 34.4 + i / 5 * 1.0)
		_flock[i].rotation.y = PI / 2


func _count() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var many := rng.randi_range(5, 9)
	g.busy += 1
	_gather()
	g.cam(Vector3(26.5, 0, 34.8), g.stage.zoom)
	await g.wait(0.8)
	var last: Tween = null
	var gap := Settings.by(0.75, 0.55)
	var wait := 0.0
	var back := Settings.level > 0 and many < 9 and rng.randf() < 0.5 # one of them's changed its mind, which doesn't count
	for i in many + int(back):
		var n: Node3D = _flock[i]
		var turns: bool = back and i == many
		var from := n.position
		var t := n.create_tween()
		t.tween_interval(wait)
		if turns:
			t.tween_method(func(w: float) -> void: n.position = from.lerp(Vector3(25.6, 0, 34.8), w), 0.0, 1.0, 1.1)
			t.tween_callback(func() -> void:
				Sound.play("baa", -6.0, 0.8)
				n.rotation.y = -PI / 2)
			t.tween_method(func(w: float) -> void: n.position = Vector3(25.6, 0, 34.8).lerp(from, w), 0.0, 1.0, 1.0)
		else:
			var to := Vector3(28.8 + (i % 4) * 0.95, 0, 34.4 + i / 4 * 0.9)
			t.tween_method(func(w: float) -> void: n.position = from.lerp(Vector3(25.7, 0, 34.8), w), 0.0, 1.0, 0.9)
			t.tween_callback(func() -> void: Sound.play("boing", -14.0, 1.3))
			t.tween_method(func(w: float) -> void: n.position = Vector3(25.7, 0, 34.8).lerp(Vector3(27.5, 0, 34.8), w) + Vector3(0, sin(w * PI) * 1.25, 0), 0.0, 1.0, 0.45)
			t.tween_method(func(w: float) -> void: n.position = Vector3(27.5, 0, 34.8).lerp(to, w), 0.0, 1.0, 0.5)
		wait += gap * rng.randf_range(0.7, 1.25)
		last = t
	if g.robot == null: await g.wait(wait + 2.2)
	else:
		for n: Tween in [last]: if n: n.custom_step(20.0)
	g.busy -= 1
	var least := many - rng.randi() % 3
	var l := [least, least + 1, least + 2]
	var i := await g.ask("The Sheep", "How many was that? We'd like to know. We'd like to SLEEP.", l.map(func(q: int) -> String: return "%d." % q))
	g.cam_back()
	if l[i] != many:
		await g.talk([["The Sheep", "That's not what I got. I got %d. We'll go around again, if you like." % many if g.robot == null else "Once more."]])
		_gather()
		return
	s.town.p.remove("u_sheep")
	finish()
