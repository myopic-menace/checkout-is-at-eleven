class_name Cabin
extends Dream
## A dream that belongs to one of the cabins. There are three visits to each, in order, and after that there's always something.

var ch := 0 # which visit
var titles := ["", "", "", ""]
var stand := [60.0, 56.0, 0.0] # where they like to be, in town


## The steps of a visit, without the bed.
func visit() -> Array: return []
## How things are changed by a step, by its short name.
func put_right(_id: String) -> void: pass
## What they've got on, after so many visits.
func dressed(_v: int) -> Dictionary: return {}
func bye() -> Array: return []
func chats(_v: int) -> Array: return []
## And when they've had all three: what they say, on the way in.
func again_lines() -> Array: return []


func stay(seed_: int) -> Array:
	var out := visit()
	if ch >= 3:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_
		var l := again_lines()
		out = [{"id": "hello", "goal": "See how %s is" % guest, "at": "@" + guest, "do": tell([[guest, l[rng.randi() % l.size()]]])}]
		var kinds := ["chase", "clean", "lost", "odd", "race", "stars", "sled"]
		for i in 3: out += s.rounds._job(kinds.pop_at(rng.randi() % kinds.size()), i, rng)
	out.append({"id": "bed", "goal": "Make the bed", "at": "bed", "verb": "Make it", "do": _tuck})
	return out


func _tuck(_id: String) -> void: await tuck(func() -> void: await s.cabins.finish(self))


func make() -> Place:
	s.rounds.chase = null
	s.rounds._things = {}
	return super.make()


func after(id: String) -> void:
	var k := id.trim_prefix("v_%s_" % key)
	if k != id: put_right(k)


## A step that's only talking.
func tell(lines_: Array) -> Callable: return func(_id: String) -> void: await g.talk(lines_)


## Somebody made of something, dressed for the occasion.
func me(name_: String, x: float, z: float, turn: float, size: float, o: Dictionary) -> Node3D:
	var f: Array = Cast.THINGS[name_]
	p.remove("@" + name_)
	var n := p.put(f[0], x, z, turn, (f[3] if f.size() > 3 else {}).merged(o, true), {"id": "@" + name_, "name": name_, "s": size, "free": true})
	p.things["@" + name_].reach = 1.5 * size
	return n


## Swaps a prop for the same one, but different.
func swap(id: String, kind: String, o: Dictionary) -> void:
	if not p.things.has(id): return
	var q: Dictionary = p.things[id]
	var was: Node3D = q.node
	var n := Kit.prop(kind, o)
	was.get_parent().add_child(n)
	n.transform = was.transform
	was.queue_free()
	q.node = n


func flat(at_: Vector3) -> Vector3: return at_ * Vector3(1, 0, 1)
