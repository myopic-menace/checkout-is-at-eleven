class_name Favors
extends RefCounted
## What the people in town have got going on: small stories in a few steps each, beside the main one and after it. None of them has to
## be done. There's a new one most days, and they all wait for as long as it takes.
## The words and the steps are in favors/, one file each.

## In the order they're offered in: never two that go the same way one after the other, if it can be helped. Half of them send you off to
## ask three people something, so there's one that doesn't in between.
const ALL := {"chair": "res://favors/chair.gd", "mats": "res://favors/mats.gd", "halt": "res://favors/halt.gd", "gnome": "res://favors/gnome.gd", "cross": "res://favors/cross.gd", "pim": "res://favors/pim.gd", "june": "res://favors/june.gd", "tour": "res://favors/tour.gd", "chips": "res://favors/chips.gd", "wire": "res://favors/wire.gd", "globe": "res://favors/globe.gd", "boss": "res://favors/boss.gd", "reggie": "res://favors/reggie.gd", "mavis": "res://favors/mavis.gd", "soup": "res://favors/soup.gd", "dotty": "res://favors/dotty.gd", "holes": "res://favors/holes.gd", "corners": "res://favors/corners.gd", "sol": "res://favors/sol.gd", "moose": "res://favors/moose.gd", "flo": "res://favors/flo.gd", "walt": "res://favors/walt.gd", "box": "res://favors/box.gd"}

var g: Game:
	set(to):
		g = to
		for f: Favor in _all.values(): f.g = to
var s: Story:
	set(to):
		s = to
		for f: Favor in _all.values(): f.s = to
var _all := {}


func _init() -> void:
	for k: String in ALL:
		_all[k] = load(ALL[k]).new()
		_all[k].key = k
		_all[k].all = self


func of(k: String) -> Favor: return _all[k]
## Whether there's anything of it to see. Nothing's put out for one that nobody's told you about, apart from the gnome. He lives here.
func _about(f: Favor) -> bool: return f.n() > 0 or f.early() and (offered(f.key) or f.key == "gnome")
func offered(k: String) -> bool: return G.flags.get("fav_off", {}).has(k)


## Whether there's time for any of it: nothing's running, nobody's asleep in it, and it's the town as it is in the story.
func on() -> bool:
	return s != null and G.place == "town" and s.town.p != null and s.fixup.quiet() and not s.rounds.day.on() and not s.nights.on()


const LATER := "Somebody in town has got something to show you. It'll keep till tomorrow. You look like a person who's had a day"


## The ones there's something to do in, and whatever's been offered.
func going() -> Array:
	if not on(): return []
	var out: Array = _all.values().filter(func(f: Favor) -> bool: return f.n() > 0 and not f.over())
	for f: Favor in _all.values():
		if f.n() == 0 and f.opens() and (f.early() or f.left().any(func(id: String) -> bool: return s.town.p.things.has(id))) and (f.brief or _its_turn(f, out)): out.append(f) # and whoever it is has to be in town
	return out


const MANY := 4 # and that's plenty to have on your mind

## One new one a day, after the first room, and none on the day Walt's list turns up. If you're in the middle of a couple it waits. It
## doesn't wait for ever, though: anything that's been left alone since the day before yesterday doesn't hold up the rest.
func _its_turn(f: Favor, out: Array) -> bool:
	var had: Dictionary = G.flags.get("fav_off", {}) # what's been offered, and when
	if had.has(f.key): return true
	if G.day == 4 or G.hour < 9.5 and not (G.step_id == "rest" and G.flags.get("rooms", []).any(func(q: Dictionary) -> bool: return q.done)): return false
	if had.values().any(func(q: Variant) -> bool: return int(q) == today()): return false
	var open_ := out.filter(func(q: Favor) -> bool: return not q.brief and (not q.waiting() or q.full()))
	if open_.size() >= MANY or open_.filter(func(q: Favor) -> bool: return _since(int(q.st().get("day", had.get(q.key, 0)))) < 2).size() > 1: return false
	G.flags.get_or_add("fav_off", {})[f.key] = today()
	return true


## Dark enough for somebody up to something. Once the day's rooms are done it can be, any time you like.
func dark() -> bool: return G.hour >= 18.5 or resting()


## Is it what one of them's waiting for you to press?
func wants(id: String) -> bool: return id.begins_with("f_") and going().any(func(f: Favor) -> bool: return not f.waiting() and id in f.left())


## Two of them end on your own bed, and that comes before going to sleep in it.
func on_bed() -> bool:
	for id: String in ["f_corners", "f_mint"]: if s.town.p.things.has(id) and await use(id): return true
	return false


func resting() -> bool: return G.step_id == "rest" and s.rounds.doors() == ["yourbed"]
## How many have come to an end since this morning, and how many there's room for.
const MOST := 2
func ended() -> int: return int(G.flags.get("fav_ends", [0, 0])[1]) if int(G.flags.get("fav_ends", [0, 0])[0]) == today() else 0
func today() -> int: return G.day * 1000 + int(G.flags.get("rested", 0))


## [{id, at, goal}], for the pink arrows and for the notes
func jobs() -> Array:
	var out := []
	for f: Favor in going():
		if f.waiting() or f.hidden(): continue
		for id: String in f.left():
			if s.town.p.things.has(id): out.append({"id": "fav_%s_%s" % [f.key, id], "at": id, "goal": f.goal(id)})
	return out


## What can't be done just now, and why not.
func notes() -> Array:
	var out := []
	for f: Favor in going(): out += [[f.now().wait if f.not_yet() else LATER, false]] if f.waiting() else f.notes() + _away(f)
	while out.count([LATER, false]) > 1: out.erase([LATER, false])
	return out


## Somebody who's wanted, and is asleep in a room or off on the bus. It mustn't look as if it's all been forgotten.
func _away(f: Favor) -> Array:
	if f.n() == 0 or f.hidden(): return []
	return f.left().filter(func(id: String) -> bool: return id.begins_with("@") and not s.town.p.things.has(id)).map(func(id: String) -> Array: return ["%s (%s's not around just now)" % [f.goal(id), id.trim_prefix("@")], false])


func past() -> Array: return _all.values().filter(func(f: Favor) -> bool: return f.over()).map(func(f: Favor) -> Array: return [f.done_, true])


func chat(who: String) -> bool: return await use("@" + who)


## Something in passing, about whatever's going on, from anybody who's already said today's piece. It doesn't stop you.
func aside(who: String) -> bool:
	if not on() or not s.town.heard(who): return false
	var said: Dictionary = G.flags.get("asides", {})
	for i in Aside.ALL.size():
		var q: Array = Aside.ALL[i]
		var f := of(q[0])
		if q[3] != who or f.n() < int(q[1]) or f.n() > int(q[2]) or f.over() or said.has(str(i)): continue
		G.flags.get_or_add("asides", {})[str(i)] = true
		g.bark(q[4], g.body(who))
		return true
	for i in Aside.SINCE.size(): # what's come of the ones that are over
		var q: Array = Aside.SINCE[i]
		if q[2] != who or said.has("s%d" % i) or not of(q[0]).over() or _since(int(of(q[0]).st().get("day", 0))) < int(q[1]): continue
		G.flags.get_or_add("asides", {})["s%d" % i] = true
		g.bark(q[3], g.body(who))
		return true
	return _hobby(who)


## And if there's nothing going on, there's whatever they've got on themselves. See hobby.gd.
func _hobby(who: String) -> bool:
	var all_: Dictionary = G.flags.get_or_add("hobbies", {})
	var l: Array = Hobby.ALL.get(who, [])
	var i := int(all_.get(who, 0))
	var when := "%d %s" % [today(), s.town.part()]
	if G.day < Hobby.FROM.get(who, 2) or i >= l.size() or all_.get(who + " when", "") == when: return false
	var last := str(all_.get(who + " when", "0")).to_int()
	var many := int(all_.get(who + " many", 0)) if last == today() else 0
	if many >= 2 or i == l.size() / 2 and _since(last) < 2: return false
	all_[who] = i + 1
	all_[who + " when"] = when
	all_[who + " many"] = many + 1
	g.bark(l[i], g.body(who))
	return true


## How many days it's been. today() counts story days in thousands, and the ones after in ones.
func _since(then: int) -> int: return (today() - then) / 1000 + (today() - then) % 1000


func use(id: String) -> bool:
	if not on(): return false
	for f: Favor in going():
		if f.waiting() or not id in f.left(): continue
		await _aside(f, id)
		var eye := _come_in(f, id)
		await f.now().do.call(id)
		if eye and g.stage.watch == eye: g.cam_back()
		return true
	for f: Favor in _all.values():
		if await f.pressed(id): return true
	return false


## Half a step over, if you'd be standing right in front of them once the picture's come in.
func _aside(f: Favor, id: String) -> void:
	if f.n() != 0 and f.n() != f.steps.size() - 1 or g.robot or not id.begins_with("@") or not s.town.p.things.has(id): return
	var d: Vector3 = g.you.position - s.town.p.things[id].node.global_position
	if d.x < 0.25 or d.z < 0.25 or absf(d.x - d.z) > 0.9 or d.length() > 3.0: return
	for side in [Vector3(0.7, 0, -0.7), Vector3(-0.7, 0, 0.7)] if d.x > d.z else [Vector3(-0.7, 0, 0.7), Vector3(0.7, 0, -0.7)]:
		var to: Vector3 = g.you.position + side
		if s.town.p.nearest_free(to).distance_to(to) > 0.3: continue
		var t := g.create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(g.you, "position", to, 0.3)
		await t.finished
		g._face(id)
		return


## The picture comes in a bit for how one starts, and for how it ends. A step that's got its own way of looking at things takes over from here.
func _come_in(f: Favor, id: String) -> Node3D:
	if f.n() != 0 and f.n() != f.steps.size() - 1 or g.robot or g.stage.watch or not s.town.p.things.has(id): return null
	var a: Vector3 = g.you.position * Vector3(1, 0, 1)
	var b: Vector3 = s.town.p.things[id].node.global_position * Vector3(1, 0, 1)
	if a.distance_to(b) > 4.0: return null
	g.cam(a.lerp(b, 0.5) + Vector3(0.7, -0.3, 0.7), 7.5 * Settings.near) # the words are along the bottom
	return g.stage.watch


func guests(extra: Dictionary) -> void:
	if not on(): return
	going()
	for f: Favor in _all.values(): if _about(f): f.guests(extra)


func tick(dt: float) -> void:
	if not on(): return
	for f: Favor in _all.values(): if f.n() > 0: f.tick(dt)


func dress() -> void:
	for f: Favor in _all.values(): f.clean()
	if not on(): return
	going() # whatever's new today might have something to put out
	for f: Favor in _all.values(): if _about(f): f.dress()


func news() -> Array:
	for f: Favor in _all.values():
		var l := f.news()
		if not l.is_empty(): return l
	return []


## At the foot of the paper, the morning after somebody's got to the end of whatever they had on. One a day.
func small_ads() -> Array:
	var all_: Dictionary = G.flags.get("hobbies", {})
	for who: String in Hobby.ADS: if int(all_.get(who + " ad", 0)) == today(): return [Hobby.ADS[who]]
	for who: String in Hobby.ADS:
		if all_.has(who + " ad") or int(all_.get(who, 0)) < Hobby.ALL[who].size() or str(all_[who + " when"]).to_int() == today(): continue
		all_[who + " ad"] = today()
		return [Hobby.ADS[who]]
	return []


## Everybody back where they'd be, and whatever's been put out.
func again() -> void:
	s.town._part = ""
	s.town.settle()
