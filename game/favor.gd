class_name Favor
extends RefCounted
## One small story about somebody in town. What's happened so far is kept in G.flags.favors: how many steps are done ("n"), which of
## a step's people have been seen ("got"), the day it last got anywhere ("day"), and whatever was chosen on the way.
## A step is {goal, at: one or several, do, and: goals (a goal for each), dark (only after dark), later (not on the same day), wait (what the notes say till then), hide (how many
## wrong guesses before there are arrows), clue (what the notes say of it till then. If it has one of those, the arrow's out by tomorrow anyway), chain (one of them at a time: each sends you to the next)}.

var g: Game
var s: Story
var all: Favors
var key := ""
var done_ := "" # what the notes say of it for ever after
var steps: Array = []
var brief := false # only the way in to something else: it can be offered at any time, and it isn't an ending
var _put: Array = []


func opens() -> bool: return false
func st() -> Dictionary: return G.flags.get("favors", {}).get(key, {})
func n() -> int: return int(st().get("n", 0))
func over() -> bool: return n() >= steps.size()
func now() -> Dictionary: return steps[mini(n(), steps.size() - 1)]
func notes() -> Array: return [[now().clue, false]] if now().has("clue") and hidden() else []
func goal(id: String) -> String: return now().get("goals", {}).get(id, now().get("goal", ""))


## Whoever's still to be seen in this step.
func left() -> Array:
	var l := _all_left()
	return l.slice(0, 1) if now().get("chain", false) else l


func _all_left() -> Array:
	var l: Array = now().at if now().at is Array else [now().at]
	return l.filter(func(id: String) -> bool: return not id in st().get("got", []))


func waiting() -> bool: return full() or not_yet()
func not_yet() -> bool:
	return now().get("dark", false) and not all.dark() or now().get("later", false) and int(st().get("day", 0)) == all.today()


## The end of one is worth an evening. While the story's still going there's room for two of them in a day, and the others keep till tomorrow.
func full() -> bool: return not brief and G.day < 16 and n() == steps.size() - 1 and all.ended() >= Favors.MOST


## It's yours to work out where. After that many wrong guesses the arrows come out.
func hidden() -> bool: return int(st().get("tries", 0)) < int(now().get("hide", 0)) and not (now().has("clue") and int(st().get("day", 0)) != all.today())


## Written down once, when all that's going to be said has been. True if that was the last of them.
func got(id: String, more := {}) -> bool:
	var q := st().duplicate(true)
	q.merge(more, true)
	var l: Array = q.get("got", [])
	l.append(id)
	q["got"] = l
	var last: bool = _all_left().all(func(k: String) -> bool: return k in l)
	if last:
		q["n"] = n() + 1
		q["got"] = []
		q["day"] = all.today()
		if int(q.n) == steps.size() and not brief: G.flags["fav_ends"] = [all.today(), all.ended() + 1]
	G.flags.get_or_add("favors", {})[key] = q
	G.save()
	if last: all.again()
	if last and not brief and g.robot == null: _marked()
	return last


## A small mark at each end of it: that something's begun, and what to call it now it's over.
func _marked() -> void:
	if over():
		Sound.play("chime", -8.0)
		g.ui.toast(done_ + ("" if done_[-1] in ".!?" else "."), "That's one for the notes.", UI.AMBER)
	elif n() == 1 and not hidden(): g.ui.toast("Something's going on.", str(now().wait) if not_yet() and now().has("wait") else goal(left()[0]), UI.PINK)


func add(kind: String, at: Vector3, turn: float, o := {}, id := "", name_ := "", size := 1.0) -> Node3D:
	var q := {"free": true, "s": size, "y": at.y}
	if id != "": q.merge({"id": id, "name": name_})
	var node := s.town.add(kind, at.x, at.z, turn, o, q)
	node.set_meta("always", true)
	if id != "":
		s.town.p.things[id].use = true
		if at.y > 0.3: s.town.p.things[id].merge({"at": at * Vector3(1, 0, 1), "reach": 2.0}, true) # from the floor
	_put.append([id, node])
	return node


func clean() -> void:
	var p := s.town.p
	for q: Array in _put:
		if not is_instance_valid(q[1]) or p == null or not is_instance_valid(p) or not p.is_ancestor_of(q[1]): continue
		if q[0] != "" and p.things.has(q[0]): p.remove(q[0])
		else: q[1].queue_free()
	_put = []


## The same, for something big enough to walk into. Nobody's ever left standing in the middle of it.
func stand(kind: String, at: Vector3, turn: float, o: Dictionary, id: String, name_: String) -> Node3D:
	var p := s.town.p
	var node := p.put(kind, at.x, at.z, turn, o, {"id": id, "name": name_})
	node.set_meta("always", true)
	_put.append([id, node])
	if g.place == p and is_instance_valid(g.you) and p.hits(g.you.position, 0.24): g.you.position = p.nearest_free(g.you.position)
	return node


## The cart waits over there till you've gone a few steps, and doesn't stand in front of anybody.
func park(at: Vector3, turn := 0.0) -> void:
	g._trail.assign([g.you.position])
	g.cart.position = Vector3(at.x, s.town.p.floor_at(at), at.z)
	g.cart.rotation.y = deg_to_rad(turn)


## Nobody in the way of it. They're all back where they were when it's over.
func room_for(at: Vector3, r: float, but := []) -> void:
	var p := s.town.p
	for w: String in p.folk.keys(): if not w in but and p.folk[w].position.distance_to(at) < r: p.drop(w)
	s.cats.shoo(at, r)


func guests(_extra: Dictionary) -> void: pass


## Whoever this needs, where it needs them, whatever else they'd have been doing. Anybody who's away or asleep stays that way.
func bring(extra: Dictionary, l: Dictionary) -> void:
	for who: String in l: if not extra.has(who) or not extra[who].is_empty() and (extra[who].size() < 4 or str(extra[who][3]) != "asleep"): extra[who] = l[who]

func dress() -> void: pass
func tick(_dt: float) -> void: pass # every frame there's a town to be in
func early() -> bool: return false # something of its own that's there before it's begun
func news() -> Array: return []

## Anything else of its own that's been tried, or anybody with something left to say about it.
func pressed(_id: String) -> bool: return false
