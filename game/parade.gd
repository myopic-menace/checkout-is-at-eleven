class_name Parade
extends Node3D
## People who've smelled a pie. One walks next to it, and the rest get in line behind, with a fork.

const LINE := ["Pim", "Dotty", "Leon", "Mavis", "Burt", "Flo", "Doris", "Lou"]
const EVERY := 5.0 # how far it goes before there's another
var g: Game
var what: Node3D
var beside: Person
var line: Array[Person] = []
var trail: Array[Vector3] = [] # where it's been, newest first
var gone := 0.0
var _seats := {} # once it's got there: who, and where they'd like to stand


static func behind(g_: Game, thing: Node3D, next_to: Vector3) -> Parade:
	var c := Parade.new()
	c.g = g_
	c.what = thing
	g_.place.add_child(c)
	c.trail = [thing.position * Vector3(1, 0, 1)]
	c.beside = c._person("Mae", next_to)
	return c


func _person(who: String, at: Vector3) -> Person:
	var f := Person.make(who, Cast.look(who))
	add_child(f)
	f.position = Vector3(at.x, g.place.floor_at(at), at.z)
	if who == "Mae": return f
	var fork := Kit.prop("hw_fork")
	f.add_child(fork)
	fork.position = Vector3(0.3, 0.72, 0.26)
	return f


func _process(dt: float) -> void:
	if not _seats.is_empty():
		for f: Person in _seats: _walk(f, _seats[f], dt, 2.4, g.place.global_position + POOL)
		return
	if not is_instance_valid(what): return
	var now := what.position * Vector3(1, 0, 1)
	var moved := now.distance_to(trail[0])
	if moved > 0.4:
		gone += moved
		trail.push_front(now)
		if trail.size() > 120: trail.resize(120)
		if line.size() < LINE.size() and gone > EVERY * (line.size() + 1): _join()
	var side := (now - trail[mini(4, trail.size() - 1)]).normalized().cross(Vector3.UP)
	if side.length() < 0.5: side = Vector3(0, 0, -1)
	if beside: _walk(beside, _clear(now + side * -2.9), dt, 3.4, now)
	for i in line.size(): _walk(line[i], _clear(_back(7.0 + i * 1.5)), dt, 3.6, _back(5.0 + i * 1.5))


const POOL := Vector3(29.0, 0, 24.0)


func _join() -> void:
	var who: String = LINE[line.size()]
	var at := _back(9.0 + line.size() * 1.5) + Vector3(0, 0, -3.5 if line.size() % 2 == 0 else 3.5)
	line.append(_person(who, g.place.nearest_free(at)))
	if line.size() == 3: g.bark("There's a small line behind you. It's got forks.", what, 3.0)
	if line.size() == LINE.size(): g.bark("It isn't a small line any more.", what, 3.0)


## A spot on the way it came, this far back.
func _back(far: float) -> Vector3:
	var at := trail[0]
	for i in range(1, trail.size()):
		var d := at.distance_to(trail[i])
		if d >= far: return at.move_toward(trail[i], far)
		far -= d
		at = trail[i]
	return at + (Vector3(1, 0, 0) * minf(far, 6.0))


## Nobody stands on your feet.
func _clear(at: Vector3) -> Vector3:
	var d := (at - g.you.position) * Vector3(1, 0, 1)
	return at if d.length() > 1.3 else g.you.position * Vector3(1, 0, 1) + (d.normalized() if d.length() > 0.05 else Vector3(0, 0, 1)) * 1.3


func _walk(f: Person, to: Vector3, dt: float, fast: float, face: Vector3) -> void:
	var d := (to - f.position) * Vector3(1, 0, 1)
	var pace := clampf(d.length() * 1.6, 0.0, fast) if d.length() > 0.25 else 0.0
	f.speed = lerpf(f.speed, pace, minf(1.0, dt * 8.0))
	if pace <= 0.0: f.face_to(face)
	else:
		var next := f.position + d.normalized() * minf(d.length(), pace * dt)
		f.position = Vector3(next.x, g.place.floor_at(next), next.z)
		f.turn(atan2(d.x, d.z))


## Along the edge of the pool, to watch.
func gather() -> void:
	var all: Array[Person] = [beside]
	all.append_array(line)
	for i in all.size():
		var to := Vector3(35.2, 0, 22.0 + i * 1.2) if i < 4 else Vector3(33.6 - (i - 4) * 1.3, 0, 27.9)
		_seats[all[i]] = to
		if all[i].position.distance_to(to) > 9.0: all[i].position = to + (all[i].position - to).normalized() * 5.0 # they've cut the corner
