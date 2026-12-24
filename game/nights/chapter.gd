class_name Chapter
extends Cabin
## A chapter of The Night Off. steps() is the whole day, in order: what's before the dream, the dream, and what's after.

var number := "The Night Off"
var picture := "" # on the way into it
var note := "" # under your door
var asks: Array = [] # what Maureen says about it
var so_far := "" # for the notes in your bag, afterwards
var cast: Array = [] # who's only in town because of it
var paper: Array = []
var since := {} # what everybody's got to say, once it's over


func day() -> Array: return []
func evening() -> Array: return []
func guests(_step: String) -> Dictionary: return {}
func dress(_step: String) -> void: pass
func snowing(_step: String) -> bool: return false
func says(_step: String, _who: String) -> Variant: return null
func town_tick(_step: String, _dt: float) -> void: pass
func used(_step: String, _id: String) -> bool: return false


func steps() -> Array:
	var in_: Array = visit()
	in_.append({"id": "bed", "goal": "Make the bed", "at": "bed", "verb": "Make it", "do": _tuck})
	for st: Dictionary in in_: st.place = "dream_" + key
	return day() + in_ + evening()


func after(id: String) -> void:
	var k := id.trim_prefix("x_%s_" % key)
	if k != id: put_right(k)


## Into the dream, by whichever door.
func enter(_id: String) -> void:
	Sound.play("key")
	await g.go("dream_" + key, "in", 225.0, key, ["Room %d" % room if room > 0 else "Room 0", dream_name()])


func dream_name() -> String: return ""
func out() -> String: return "door%d" % room if room > 0 else "bed"


func _tuck(_id: String) -> void: await tuck(func() -> void: await g.go("town", out(), 20.0))


## Your own bed, at the end of it.
func sleep(_id: String) -> void:
	await g.talk(found())
	await s.rounds.lie_down()


## What's on your bed when you get to it.
func found() -> Array: return []


## How many of a step's have been seen to already, for the last one to know that it's the last.
func so_many(id: String) -> int:
	var st: Dictionary = s.steps[s.index["x_%s_%s" % [key, id]]]
	return st.at.filter(func(q: String) -> bool: return G.did(st.id + ":" + q)).size()


func last_of(id: String) -> bool: return so_many(id) == s.steps[s.index["x_%s_%s" % [key, id]]].at.size() - 1


func put(kind: String, x: float, z: float, turn := 0.0, o := {}, use := {}) -> Node3D: return s.nights.put(kind, x, z, turn, o, use)
