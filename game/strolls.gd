class_name Strolls
extends RefCounted
## When the story moves on, everybody's somewhere else. Whoever you can see walks there, instead of being there all at once:
## the ones who've moved, the ones who weren't about till now, and the ones who aren't about anymore.

const PACE := 2.9

var t: Town
var g: Game:
	get: return t.g
var on := {} # who: {f, way, to, turn, pose, last}
var off: Array = [] # [who, node, way], on their way out


func _init(town: Town) -> void:
	t = town


## Whether you'd see it, if somebody turned up there.
func _shown(at: Vector3) -> bool:
	if g.place != t.p or not t.p.seen(at): return false
	return Rect2(Vector2.ZERO, g.stage.size).grow(40.0).has_point(g.stage.to_screen(at + Vector3(0, 0.8, 0)))


func _about() -> bool: return g.robot == null and g.playing and g.place == t.p and g.ui.black.color.a < 0.3 and not t.p.folk.is_empty()


## Where everybody is, just before they're put somewhere else.
func before() -> Dictionary:
	var out := {}
	stop()
	if not _about(): return out
	for who: String in t.p.folk:
		var f: Person = t.p.folk[who]
		if is_instance_valid(f) and not f.has_meta("going"): out[who] = [f, f.position, f.rotation.y, _shown(f.position)]
	return out


## Nobody's on their way anywhere anymore.
func stop() -> void: for who: String in on.keys(): _done(who)


func _done(who: String) -> void:
	if is_instance_valid(on[who].f): on[who].f.remove_meta("stroll")
	on.erase(who)


## And now they walk it.
func after(was: Dictionary) -> void:
	if was.is_empty(): return
	var wanted: Variant = t.s.now.get("at", "")
	for who: String in t.p.folk:
		var f: Person = t.p.folk[who]
		if f.has_meta("going") or f.pose == "asleep": continue # nobody walks anywhere asleep, only in the hallway
		if wanted is String and wanted == "@" + who or wanted is Array and "@" + who in wanted: continue # what they've got to say goes with where they'll be, and not with halfway there
		var from: Vector3 = was[who][1] if was.has(who) else _outside(f.position)
		if from == Vector3.INF or was.has(who) and (was[who][0] != f or not was[who][3] and not _shown(f.position)) or from.distance_to(f.position) < 1.5: continue
		var way := t.p.path(from, f.position)
		if way.is_empty(): continue
		on[who] = {"f": f, "way": way, "to": f.position, "turn": f.rotation.y, "pose": f.pose, "last": from}
		f.position = from
		f.pose = "stand"
		f.set_meta("stroll", true)
		if was.has(who): f.turn(was[who][2], true)


## Somebody who isn't about anymore. If you're looking, they walk off, and nobody else can talk to them.
func leave(who: String) -> void:
	var f: Person = t.p.folk.get(who)
	if f == null or f.pose == "asleep" or not _about() or not _shown(f.position):
		t.p.drop(who)
		return
	t.p.folk.erase(who)
	t.p.things.erase("@" + who)
	f.pose = "stand"
	off.append([who, f, t.p.path(f.position, t.p.nearest_free(t.p.things["truck"].at + Vector3(1.6, 0, 0)) if who == "Harlan" and t.p.things.has("truck") else t.p.spots["in"])])


## Home again, on foot. False if there's no way, or nobody would see it.
func back(who: String, to: Vector3, turn: float, pose: String) -> bool:
	var f: Person = t.p.folk[who]
	var way := t.p.path(f.position, to)
	if not _about() or way.is_empty(): return false
	on[who] = {"f": f, "way": way, "to": to, "turn": turn, "pose": pose, "last": f.position}
	f.pose = "stand"
	f.set_meta("stroll", true)
	return true


## The last bit of the way in from the bus stop, starting from where you couldn't see them.
func _outside(to: Vector3) -> Vector3:
	if not _shown(to): return Vector3.INF
	var way := t.p.path(t.p.spots["in"], to)
	for i in range(way.size() - 1, -1, -1): if not _shown(way[i]): return way[i]
	return Vector3.INF


func tick(dt: float) -> void:
	for who: String in on.keys():
		var q: Dictionary = on[who]
		if not is_instance_valid(q.f) or t.p.folk.get(who) != q.f or q.f.position.distance_to(q.last) > 0.6: # gone, or there's a scene that wants them somewhere else
			_done(who)
			continue
		var f: Person = q.f
		if _wanted(who, f):
			f.speed = 0.0
			continue
		if not _shown(f.position) and not _shown(q.to) or _step(f, q.way, dt):
			f.speed = 0.0
			f.position = q.to
			f.turn(q.turn)
			f.pose = q.pose
			_done(who)
		q.last = f.position
	for q: Array in off.duplicate():
		if is_instance_valid(q[1]) and not t.p.folk.has(q[0]) and _shown(q[1].position) and not _step(q[1], q[2], dt): continue
		if is_instance_valid(q[1]): q[1].queue_free()
		off.erase(q)


## They stop for you: while there's something going on right here, when you're on your way over to them, and when you'd be in each other.
func _wanted(who: String, f: Person) -> bool:
	var near := f.position.distance_to(g.you.position)
	return near < 6.0 and (g.busy > 0 or g.route_use == "@" + who) or near < 0.8 and g.you.speed > 0.1


## One step along, and whether that was the last.
func _step(f: Person, way: PackedVector3Array, dt: float) -> bool:
	var left := PACE * dt
	while not way.is_empty():
		var d := (way[0] - f.position) * Vector3(1, 0, 1)
		if d.length() > left:
			f.position += d.normalized() * left
			f.position.y = maxf(t.p.floor_at(f.position), -9.0)
			f.speed = PACE
			f.turn(atan2(d.x, d.z))
			return false
		left -= d.length()
		f.position = Vector3(way[0].x, f.position.y, way[0].z)
		way.remove_at(0)
	return true
