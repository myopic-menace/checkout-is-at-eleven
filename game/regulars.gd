class_name Regulars
extends RefCounted
## Guests who come back. Twelve of them have something going on, and every time one of them stays there's a bit more of it:
## a different hello, a job that's only theirs, and a card pinned to the board in the lobby. After five, they leave something behind for good.
## What they say is in stories.gd. The rounds do the rest: see weave() and bye().
## The ones who only come because of what sort of motel it is are in visitors.gd, and go just the same way, three times each.

var g: Game
var s: Story
var _with: Node3D # whoever's following
var _way := {} # what they say on the way, and where they stop to say it
var _near := {} # what's being listened for
var _trail: Array[Vector3] = []


func stays(key: String) -> int: return int(G.flags.get("regulars", {}).get(key, 0))
func done(key: String) -> bool: return stays(key) >= Stories.ALL[key].ch.size()


## Somebody who's due for a stay, for deal(). Whoever's been least, more or less.
func due(last: Array, rng: RandomNumberGenerator) -> String:
	var l: Array = Stories.ALL.keys().filter(func(k: String) -> bool: return s.dreams.has(k) and not done(k) and not k in last)
	if l.is_empty(): return ""
	var least: int = l.map(stays).min()
	l = l.filter(func(k: String) -> bool: return stays(k) <= least + 1)
	return l[rng.randi() % l.size()]


## Whoever's coming tomorrow. It's settled a day ahead, so the board can say so, and they do turn up. "" if nobody is.
func next() -> String:
	if G.flags.get("rooms", []).is_empty() or (s.rounds.season.dow() + 1) % 7 == 3: return "" # two dreams to a room, and none of them anybody's own
	var k: String = G.flags.get("due_back", "")
	if can_come(k): return k
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("due%d%s" % [s.rounds.season.rested(), G.called])
	k = due(G.flags.rooms.map(func(q: Dictionary) -> String: return q.key) + s.rounds.loose.all().map(func(q: Dictionary) -> String: return q.key), rng)
	G.flags["due_back"] = k
	return k


func can_come(k: String) -> bool:
	return Stories.ALL.has(k) and s.dreams.has(k) and not done(k) and not s.rounds.loose.has(k) and not G.flags.get("rooms", []).any(func(q: Dictionary) -> bool: return q.key == k)


const NTH := ["first", "second", "third", "fourth", "fifth", "sixth"]

func expecting() -> String:
	var k := next()
	if k == "": return ""
	return "Somebody new is due tomorrow" if stays(k) == 0 else "Due back tomorrow: %s, for the %s time" % [Stories.ALL[k].who, NTH[mini(stays(k), 5)]]


## Who's in today, and in which room, out of the ones on the board.
func here() -> Dictionary:
	var out := {}
	for q: Dictionary in G.flags.get("rooms", []):
		if not q.done and on(q): out[tale(q).who] = "Room %d" % int(q.room)
	for id: String in s.cabins.doors():
		var d := s.cabins.here(id)
		if s.cabins.visits(d.key) < 3: out[d.guest] = "Cabin " + "ABCD"[int(id.right(1)) - 1]
	return out


## Whether this round's one of their stays.
func on(r: Dictionary) -> bool:
	if r.has("as"): return been(r) < tale(r).ch.size()
	return Stories.ALL.has(r.key) and not done(r.key) and r.get("plain", true)


## Whoever's staying: all there is to say about them, and how many times they've been.
func tale(r: Dictionary) -> Dictionary: return Visitors.ALL[r["as"]] if r.has("as") else Stories.ALL[r.key]
func been(r: Dictionary) -> int: return s.manner.stays(r["as"]) if r.has("as") else stays(r.key)


## Puts their part of it into a round, in place of the hello and one of the jobs.
func weave(out: Array, r: Dictionary, d: Dream) -> Array:
	if not on(r): return out
	var c: Dictionary = tale(r).ch[been(r)]
	var hello: Array = c.h if not r.has("as") else c.h.map(func(l: Variant) -> Variant: return [l[0], String(l[1]).replace("{b}", d.own)] if l is Array else String(l).replace("{b}", d.own))
	var since := _since(r)
	if not since.is_empty(): hello = hello + since if String(since[0][1]).begins_with("And ") else since + hello
	var mine := []
	var put := false
	for st: Dictionary in out:
		if st.id == "r_hello": st.do = _say.bind(hello)
		if st.id.begins_with("r_1"):
			if not put: mine += _job(c.j, d, int(r.seed))
			put = true
			continue
		if put and c.j[0] == "lead": st.start = _still_there.bind(d.guest, c.j, st.get("start", Callable()))
		mine.append(st)
	return mine


func _say(_id: String, lines: Array) -> void: await g.talk(lines)


func _job(j: Array, d: Dream, a: int) -> Array:
	var me := "@" + d.guest
	match j[0]:
		"find": return [{"id": "r_c", "goal": j[1], "sub": j[2], "at": "r_c", "verb": "Pick it up", "start": _put.bind("r_c", j, a), "do": _got.bind(j[7])}.merged({"hide": true, "arrow": _hear.bind(j[9])} if j.size() > 9 else {}),
			{"id": "r_cb", "goal": "Take it to %s" % d.guest, "at": me, "do": _say.bind(j[8])}]
		"who": return [{"id": "r_c", "goal": j[2], "sub": j[3], "at": "@" + String(j[1]), "start": _visit.bind(j[1], a), "do": _say.bind(j[4])}]
		"lead": return [{"id": "r_c", "goal": j[1], "sub": j[2], "start": _lead.bind(d.guest, j, a), "live": _leading, "bot": _next, "arrow": func() -> Vector3: return _next() + Vector3(0, 2.6, 0), "do": _there.bind(j[6])}]
		"three":
			var ids := ["r_c_0", "r_c_1", "r_c_2"]
			return [{"id": "r_c", "goal": j[1], "sub": j[2], "at": ids, "verb": j[7], "start": _put_three.bind(ids, j, a), "do": _one.bind(j[8])},
				{"id": "r_cb", "goal": "Go back to %s" % d.guest, "at": me, "do": _say.bind(j[9]) if j.size() < 11 else _picked.bind(j)}]
		"ask": return [{"id": "r_c", "goal": j[1], "at": me, "do": _ask.bind(d.guest, j)}]
	return [{"id": "r_c", "goal": j[1], "sub": j[2], "at": me, "do": _play.bind(j)}]


func _put(id: String, j: Array, a: int) -> void:
	if g.place.things.has(id): return
	var at: Vector3 = s.rounds._spots(4, a + 41, 12.0)[3]
	s.dream().add(j[3], at.x, at.z, 45, j[4], {"id": id, "name": j[6], "s": j[5], "free": true})
	g.place.things[id].reach = 1.8


## The ones you can hear before you see. It goes quicker the nearer you are, and there's no arrow, unless it's taking all night.
func _hear(q: Dictionary) -> Variant:
	if not g.place.things.has("r_c"): return null
	var at: Vector3 = g.place.things["r_c"].at
	var far := (at - g.you.position).length()
	if _near.get("it") != g.place.things["r_c"].node: _near = {"it": g.place.things["r_c"].node, "since": G.seconds, "next": G.seconds + 1.2, "said": -1}
	if G.seconds > _near.next:
		_near.next = G.seconds + clampf(far * 0.12, 0.7, 3.4)
		Sound.play(q.sound, clampf(-4.0 - far * 0.7, -22.0, -4.0), q.get("pitch", 1.0) * (1.12 if far < 5.0 else 1.0))
		var how := 2 if far < 5.0 else 1 if far < 11.0 else 0
		if how != _near.said: g.bark(q.say[how])
		_near.said = how
	return at + Vector3(0, 2.0, 0) if G.seconds - _near.since > 45.0 else null


func _got(id: String, words: String) -> void:
	Sound.play("item")
	g.bark(words)
	s.dream().gone(id)
	await g.wait(0.3)


func _put_three(ids: Array, j: Array, a: int) -> void:
	var l: Array = s.rounds._spots(3, a + 43, 9.0)
	for i in 3:
		if G.did("r_c:" + ids[i]) or g.place.things.has(ids[i]): continue
		s.dream().add(j[3], l[i].x, l[i].z, i * 60 + 20, j[4].merged({"n": i}), {"id": ids[i], "name": j[6], "s": j[5], "free": true})
		g.place.things[ids[i]].reach = 1.8


func _one(id: String, barks: Array) -> void:
	Sound.play("chime", -8.0)
	var i := int(id.right(1))
	s.dream().gone(id)
	await g.talk([barks[i]])


## Some of them want to know what you make of what you've found. They'll have thought about it, by the time they're back.
func _picked(_id: String, j: Array) -> void:
	await g.talk(j[9])
	var i := await g.ask(j[10].q[0], j[10].q[1], j[10].o)
	await g.talk(j[10].re[i])
	var r := s.rounds.now()
	G.flags.get_or_add("picked", {})[r.get("as", r.key)] = [been(r), i]


## What came of it: the first thing they say next time, or the last if it starts with "And".
func _since(r: Dictionary) -> Array:
	var w: Array = G.flags.get("picked", {}).get(r.get("as", r.key), [])
	if w.is_empty() or int(w[0]) != been(r) - 1: return []
	var j: Array = tale(r).ch[int(w[0])].j
	return j[10].then[int(w[1])] if j.size() > 10 else []


func _visit(who: String, a: int) -> void:
	if g.place.things.has("@" + who): return
	var at: Vector3 = s.rounds._spots(2, a + 47, 9.0)[1]
	for i in 6: # two can turn up in one night, and it's the same spot they'd both choose
		if not g.place.things.keys().any(func(id: String) -> bool: return id.begins_with("@") and (g.place.things[id].node.position * Vector3(1, 0, 1)).distance_to(at) < 2.0): break # some floors are off the ground
		at = s.rounds._spots(2, a + 48 + i, 9.0)[1]
	if Cast.THINGS.has(who): s.dream().being(who, at.x, at.z, 45, 1.2)
	else: s.dream().who(who, at.x, at.z, 45)
	g.place.things["@" + who].reach = 2.4


func _ask(_id: String, who: String, j: Array) -> void:
	var i := await g.ask(who, j[2], j[3])
	await g.talk(j[4][i])
	if j.size() > 5: await g.talk(j[5])
	for book: Dictionary in [Stories.ALL, Visitors.ALL]: # it'll be on their card
		for k: String in book: if book[k].who == who and Stories.PS.has(k): G.flags.get_or_add("told_them", {})[k] = i


func _play(_id: String, j: Array) -> void:
	await g.talk(j[4])
	var m: Mini
	match j[3]:
		"ease": m = Small3.Ease.new(j[5])
		"hush": m = Small3.Hush.new(j[5])
		"timing": m = Mini.Timing.new(j[5])
		"stars": m = Small.Stars.new(j[5])
		"stack": m = Small.Stack.new(j[5])
		"choir": m = Small.Choir.new(j[5])
		"paint": m = Works.Paint.new(j[5])
		_: m = Small.Sled.new(j[5])
	var well := await g.play(m)
	await g.talk(j[6] if well > 0.0 or j.size() < 8 else j[7])


# ---------------------------------------------------------------- somebody coming along behind

func _where() -> Vector3: return g.place.things["r_place"].at * Vector3(1, 0, 1) if g.place.things.has("r_place") else g.you.position


## Them first, if they've been left behind, and then where they're going.
func _next() -> Vector3:
	if is_instance_valid(_with) and _trail.is_empty() and g.you.position.distance_to(_with.position) > 2.9: return _with.position * Vector3(1, 0, 1)
	return _where()


func _lead(who: String, j: Array, a: int) -> void:
	_trail = []
	_with = g.place.things["@" + who].node
	_way = {"say": j[7] if j.size() > 7 else [], "n": 0, "far": 0.0, "stop": 0.0}
	if g.place.things.has("r_place"): return
	var l: Array = s.rounds._spots(6, a + 53, 9.0)
	var best: Vector3 = l[0]
	for q: Vector3 in l: # a fair walk, and not a hike
		if absf(q.distance_to(_with.position) - 24.0) < absf(best.distance_to(_with.position) - 24.0): best = q
	s.dream().add(j[4], best.x, best.z, 45, j[5], {"id": "r_place", "name": j[3], "free": true})


func _there(id: String, lines: Array) -> void:
	var at := _where()
	s.rounds.now()["walked"] = [at.x, at.z, _with.position.x, _with.position.z]
	await _say(id, lines)


## They stay where they were walked to, even if you've been away since.
func _still_there(who: String, j: Array, then: Callable) -> void:
	var w: Array = s.rounds.now().get("walked", [])
	if w.size() == 4 and not g.place.things.has("r_place") and g.place.things.has("@" + who):
		s.dream().add(j[4], w[0], w[1], 45, j[5], {"id": "r_place", "name": j[3], "free": true})
		var n: Node3D = g.place.things["@" + who].node
		n.position = Vector3(w[2], g.place.floor_at(Vector3(w[2], 0, w[3])), w[3])
		g.place.things["@" + who].at = n.position
	if then.is_valid(): await then.call()


## Three things on the way there. For the middle one they stop, and so should you.
func _remark(dt: float, left: float) -> void:
	if _way.is_empty() or _way.say.is_empty(): return
	if _way.far == 0.0: _way.far = left
	_way.stop = maxf(0.0, _way.stop - dt)
	if _way.n < 3 and left < _way.far * [0.88, 0.58, 0.32][_way.n]:
		g.bark(_way.say[_way.n], _with)
		if _way.n == 1: _way.stop = 2.6
		_way.n += 1


## Where to go next, following somebody. If they've doubled back and come right past you, you don't go all the way around after them.
static func short_cut(trail: Array, from: Vector3) -> Array:
	for i in range(trail.size() - 1, 0, -1): if trail[i].distance_to(from) < 1.1: return trail.slice(i)
	return trail


func _leading(dt: float) -> bool:
	if not is_instance_valid(_with) or not g.place.things.has("r_place"): return false
	var at := g.you.position * Vector3(1, 0, 1)
	var from := _with.position * Vector3(1, 0, 1)
	if _trail.is_empty() and at.distance_to(from) < 3.0 or not _trail.is_empty() and _trail[-1].distance_to(at) > 0.3: _trail.append(at)
	_trail.assign(short_cut(_trail, from))
	var p := _with as Person
	var going := false
	_remark(dt, from.distance_to(_where()))
	if _way.get("stop", 0.0) > 0.0:
		if p: p.turn(atan2(at.x - from.x, at.z - from.z))
	elif not _trail.is_empty() and from.distance_to(at) > 1.7:
		var d := _trail[0] - from
		if d.length() < 0.35: _trail.pop_front()
		else:
			going = true
			var to := from + d.limit_length(dt * (5.2 if from.distance_to(at) > 5.0 else 3.9))
			_with.position = Vector3(to.x, g.place.floor_at(to), to.z)
			if p: p.turn(atan2(d.x, d.z))
			else:
				_with.rotation.y = lerp_angle(_with.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8.0))
				_with.position.y += absf(sin(Time.get_ticks_msec() * 0.011)) * 0.12
	if p: p.speed = 3.0 if going else 0.0
	for id: String in g.place.things:
		if g.place.things[id].node == _with: g.place.things[id].at = _with.position
	if _trail.is_empty() and Engine.get_process_frames() % 240 == 0 and g.robot == null: g.bark("They're waiting for you to come and get them.")
	var there := from.distance_to(_where()) < 4.2 and at.distance_to(_where()) < 3.4
	if there and p: p.speed = 0.0
	return there


# ---------------------------------------------------------------- when they've gone

## What they say on the step, if this was one of theirs.
func bye(r: Dictionary) -> bool:
	if not on(r): return false
	var q := tale(r)
	var k := been(r)
	var book := "visitors" if r.has("as") else "regulars"
	var key: String = r["as"] if r.has("as") else r.key
	var all: Dictionary = G.flags.get(book, {})
	all[key] = k + 1
	G.flags[book] = all
	await g.talk(q.ch[k].b)
	if not G.did("board_told"):
		G.done("board_told")
		await g.talk([["Maureen", "That one's been before, you know. Some of them do. I've put a board up, by the door in the lobby. They send cards."]])
	if k + 1 >= q.ch.size():
		if s.town.p: _leave(key, s.town.p, q.gift, true)
		Sound.play("win")
		g.postcard()
		g.ui.toast("%s left something behind" % q.who, q.gift.told, UI.AMBER)
	else: g.ui.toast("A new card on the guest board", "From %s, in the lobby." % q.who, UI.PINK)
	return true


func _leave(key: String, p: Place, q: Dictionary, now := false) -> void:
	var id := "gift_" + key
	if p.things.has(id): return
	p.put(q.prop, q.at[0], q.at[1], q.at[2], q.get("o", {}), {"id": id, "name": q.name, "free": not q.get("solid", true)})
	p.things[id].use = true
	p.things[id].reach = q.get("reach", 1.9)
	if now: p._mark_paths()


func leavings(p: Place) -> void:
	for k: String in Stories.ALL:
		if done(k): _leave(k, p, Stories.ALL[k].gift)
	for k: String in Visitors.ALL:
		if s.manner.stays(k) >= Visitors.ALL[k].ch.size(): _leave(k, p, Visitors.ALL[k].gift)


## What there is to hear, when it starts like that.
const HEARD := {"You knock.": ["thump", -8.0, 1.4], "It's ringing.": ["ring", -8.0, 1.0], "You get up on it.": ["cheer", -26.0, 0.9], "It tinkles": ["chime", -14.0, 1.6]}
func use(id: String) -> bool:
	if not id.begins_with("gift_"): return false
	var who := id.trim_prefix("gift_")
	var l: Array = (Visitors.ALL[who] if Visitors.ALL.has(who) else Stories.ALL[who]).gift.says
	var k: int = G.flags.get("used_" + id, 0)
	G.flags["used_" + id] = k + 1
	var line: Variant = l[k % l.size()]
	for first: String in HEARD: if line is String and line.begins_with(first): Sound.play(HEARD[first][0], HEARD[first][1], HEARD[first][2])
	await g.talk(line if line is Array else [line])
	return true


## For the page: everybody there is, and the guests from the cabins after them.
func board() -> Array:
	var out := []
	for k: String in Stories.ALL:
		var q: Dictionary = Stories.ALL[k]
		var n := stays(k)
		out.append({"name": q.who, "letter": String(q.who).left(1), "met": n > 0, "got": n, "all": q.ch.size(), "about": q.about if n > 0 else "There's a pin here, and nothing on it yet.", "note": Stories.card(k, q, n - 1 - int(n == q.ch.size() and G.flags.has("sandbox"))) if n > 0 else ""}) # the last one's about somebody who isn't in a sandbox
	for d: Cabin in s.cabins.dreams.values():
		var n: int = mini(s.cabins.visits(d.key), 3)
		out.append({"name": d.guest, "letter": d.guest.trim_prefix("The ").trim_prefix("Mrs. ").left(1), "met": n > 0, "got": n, "all": 3, "about": "Stays in the cabins. %s." % ["", "Been once", "Been twice", "Practically lives here"][n] if n > 0 else "There's a pin here, and it's humming.", "note": ""})
	return out
