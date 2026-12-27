class_name Company
extends RefCounted
## Whoever's got something to say is there to say it, and whoever sits down sits down.
## What's moved here stays that way till the story moves on, and then Town.settle() has everybody go back to what they were doing.

const NEAR := 7.0 # close enough to be talking to you
const HERS := [84.2, 13.0, 0, "sit"] # Dr. Lindqvist's own chair, in the clinic
var _was := {} # who's come over: [where from, which way they were facing, how], or nothing if they weren't about

var t: Town
var g: Game:
	get: return t.g


func _init(town: Town) -> void:
	t = town


## They come up to you, from wherever they'd be coming from, and look at you. If they're here already, they only look.
func come(who: String) -> void:
	if G.place != "town" or g.place != t.p: return
	var f: Person = t.p.folk.get(who)
	if f and f.is_visible_in_tree() and f.position.distance_to(g.you.position) < NEAR:
		if f.pose == "stand": f.face_to(g.you.position)
		return
	var to := _room(who)
	if to == Vector3.INF: return
	_was[who] = [f.position, f.rotation.y, f.pose] if f else []
	var from := _from(f.position if f else t.p.spots["in"], to)
	t.stand(who, [to.x, to.z, 0.0])
	f = t.p.folk.get(who)
	if f == null: return
	f.position = Vector3(to.x, t.p.floor_at(to), to.z)
	f.face_to(g.you.position)
	if from != Vector3.INF and g.robot == null and g.ui.black.color.a < 0.3:
		f.position = Vector3(from.x, t.p.floor_at(from), from.z)
		f.set_meta("going", true)
		await g.walk(f, to, maxf(3.4, from.distance_to(to) / 1.8))
		if not is_instance_valid(f): return
		f.remove_meta("going")
		f.face_to(g.you.position)
	if t.p.things.has("@" + who): t.p.things["@" + who].at = f.position


## The last of the way there, from where you couldn't have seen them.
func _from(at: Vector3, to: Vector3) -> Vector3:
	var way := t.p.path(at, to)
	if way.is_empty(): return Vector3.INF
	var last := to
	for i in range(way.size() - 1, -1, -1):
		var n := maxi(1, ceili(last.distance_to(way[i])))
		for k in n:
			var q := last.lerp(way[i], (k + 1.0) / n)
			if not t.strolls._shown(q): return q
		last = way[i]
	return last


## Somewhere to stand by you: next to you or behind you, not in front of you, and not on anybody.
func _room(who: String) -> Vector3:
	var across := g.stage.cam.global_basis.x
	var away := -Vector3(1, 0, 1).normalized()
	for far: float in [1.5, 2.1, 2.8]:
		for back: float in [0.35, 0.9, -0.3, 1.5]:
			for side: float in [1.0, -1.0]:
				var at: Vector3 = g.you.position + (across * side + away * back).normalized() * far
				if t.p.hits(at, 0.3) or not t.p.clear(g.you.position, at) or absf(t.p.floor_at(at) - t.p.floor_at(g.you.position)) > 0.1: continue
				if g.cart.visible and g.cart.position.distance_to(at) < 0.9: continue
				if t.p.folk.keys().all(func(q: String) -> bool: return q == who or t.p.folk[q].position.distance_to(at) > 0.9): return at
	return Vector3.INF


## Down they go. If there's nothing there to sit on, there's a chair now.
func sit(who: String, at := Vector3.INF, turn := -999.0, chair := true) -> void:
	var f: Person = t.p.folk.get(who) if G.place == "town" else null
	if f == null: return
	if at != Vector3.INF and f.position.distance_to(at) > 0.1:
		if g.robot == null: await g.walk(f, at, 2.6)
		if not is_instance_valid(f): return
		f.position = Vector3(at.x, t.p.floor_at(at), at.z)
	if turn > -900.0: f.turn(deg_to_rad(turn))
	if chair: _chair(f)
	f.pose = "sit"


func her_chair() -> void: await sit("Dr. Lindqvist", Vector3(HERS[0], 0, HERS[1]), HERS[2], false)


func _chair(f: Person) -> void:
	t.p.remove("co_seat")
	t.add("chair", f.position.x, f.position.z, rad_to_deg(f._turn_to if f._turning else f.rotation.y), {}, {"id": "co_seat", "name": "A chair", "free": true, "look": "It's got somebody on it."})
	t.p.things["co_seat"].use = false


## However somebody's got themselves arranged.
func pose(who: String, how: String) -> void:
	if G.place == "town" and t.p.folk.has(who): t.p.folk[who].pose = how


## Whoever's come over goes back to what they were doing.
func home() -> void:
	for who: String in _was:
		var f: Person = t.p.folk.get(who)
		if f == null or not is_instance_valid(f) or G.place != "town": continue
		var q: Array = _was[who]
		if q.is_empty(): t.strolls.leave(who)
		elif g.robot or not t.strolls.back(who, q[0], q[1], q[2]): t.stand(who, [q[0].x, q[0].z, rad_to_deg(q[1]), q[2]])
	_was.clear()


## The story's moved on: nobody's visiting, and the chair goes back to wherever it was.
func settle() -> void:
	_was.clear()
	t.p.remove("co_seat")
