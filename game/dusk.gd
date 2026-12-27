class_name Dusk
extends RefCounted
## What's going on after dark, that's got nothing to do with you. Most evenings there's one light on somewhere in town that isn't on in the
## daytime. You'd see it from down the street, and it doesn't matter to anything. And some nights there's something by the lobby door.
## State: G.flags.dusk = {n: {what: how many evenings you've stopped at it}, day: {what: the last of them}, told: the last day it caught your eye}

var g: Game
var s: Story
var _next := 0.0

const STEP := Vector3(55.8, 0, 19.0)

## What it is: [the prop, where, which way around, its name, what there is to do about it, and what comes of that, an evening each]
const ALL := {
	"fire": ["k_fire", Vector3(24.5, 0, 49.0), 30.0, "A campfire", "Warm your hands", ["Three suitcases are sitting around it. \"And the handle,\" one of them's saying, \"was still in his hand.\"",
		"They've saved you a spot. Somebody passes you a marshmallow, on a luggage tag.", "They're singing one about Cleveland. They've all been to Cleveland. None of them meant to go."]],
	"lamp": ["k_lamp", Vector3(85.6, 0, 21.0), 40.0, "A reading lamp", "Read a bit", ["\"Chapter nine,\" it says. \"You come outside for some air, and somebody's left a lamp on.\"",
		"It's at the part where it rains. You put your hand out, to check. It's only in the book.", "Somebody's been here ahead of you, and folded down the corner of a page. You leave it the way it was."]],
	"film": ["k_film", Vector3(29.6, 0, 53.4), 30.0, "A movie, for moths", "Stand at the back", ["It's a picture of a porch light. It's been on for an hour. Nobody's gone out for popcorn.",
		"It's the one where the window's shut. You can hear somebody sniffling, in the third row.", "The bulb goes out at the end. You hadn't read the book. You could have used some warning."]],
	"tent": ["k_tent", Vector3(63.0, 0, 21.4), 30.0, "A tent with a light on", "Say good night", ["There's a shadow in there, brushing its teeth. It waves the toothbrush.",
		"There's a shadow in there, reading to a smaller shadow. It's doing all the voices. You can't hear any of them.", "\"Night,\" says the tent. You look in, to be polite. There's a sleeping bag, and a toothbrush, and nobody."]]}

const BY_THE_DOOR := {
	"slippers": ["A pair of slippers", "They've been put side by side, with the toes to the door. Somebody thought you'd been on your feet."],
	"lantern": ["A lantern", "It's turned down low. There's a tag on it. FOR THE LAST ONE IN."],
	"list": ["A list", "Maureen's left it for you. \"1. BED.\" That's all of it."],
	"mint": ["A mint, on a saucer", "There's a note with it. FOR LATER. It's later."],
	"jar": ["A jar, with the lid off", "There's a firefly in it. It isn't stuck. It comes out here for the quiet."],
	"swan": ["A swan, out of a towel", "It's looking out over the lot. It'll take it from here."]}


func st() -> Dictionary: return G.flags.get_or_add("dusk", {"n": {}, "day": {}, "told": 0})
func today() -> int: return G.day + int(G.flags.get("rested", 0))
func times(k: String) -> int: return mini(3, int(G.flags.get("dusk", {}).get("n", {}).get(k, 0)))
func seen() -> int: return ALL.keys().reduce(func(a: int, k: String) -> int: return a + times(k), 0)
func many() -> int: return ALL.size() * 3


## Which it is tonight, if it's any of them. Every night while there's a story, bar the last two, and every other night after that.
func out() -> String:
	var d := today()
	if d < 2 or s.town.part() != "eve" or s.nights.on() or s.rounds.day.on() or s.rounds.bell.on or G.day in [14, 15]: return ""
	if G.day < 14: return ALL.keys()[(d - 2) % ALL.size()]
	return ALL.keys()[(d / 2) % ALL.size()] if d % 2 == 0 else ""


## And what's by the door, once there's nothing left to do but go to bed.
func step() -> String:
	var home: bool = G.step_id.begins_with("sleep") and G.day < 15 or G.step_id == "rest" and s.town.part() == "eve" and not s.nights.on() and s.rounds.doors() == ["yourbed"]
	return BY_THE_DOOR.keys()[(today() / 2) % BY_THE_DOOR.size()] if home and today() % 2 == 0 else ""


## Told whenever people change places.
func settle() -> void:
	var p := s.town.p
	var want := {}
	if out() != "": want["dusk_" + out()] = true
	if step() != "": want["step_" + step()] = true
	var changed := false
	for id: String in p.things.keys().filter(func(q: String) -> bool: return q.begins_with("dusk_") or q.begins_with("step_")):
		if want.has(id): continue
		p.remove(id)
		changed = true
	for id: String in want:
		if p.things.has(id): continue
		var k := id.get_slice("_", 1)
		if id.begins_with("dusk_"):
			s.town.add(ALL[k][0], ALL[k][1].x, ALL[k][1].z, ALL[k][2], {}, {"id": id, "name": ALL[k][3], "solid": true})
			p.things[id].merge({"use": true, "verb": ALL[k][4], "reach": 2.3}, true)
		else:
			s.town.add("k_step", STEP.x, STEP.z, 10, {"k": k}, {"id": id, "name": BY_THE_DOOR[k][0], "look": BY_THE_DOOR[k][1], "solid": true})
		changed = true
	if changed: p._mark_paths()


## It catches your eye, once an evening, from about as far as the end of a street.
func tick(dt: float) -> void:
	_next -= dt
	if _next > 0.0 or g.busy > 0 or g.robot: return
	_next = 0.5
	var k := out()
	if k == "" or s.now.has("live") or int(st().told) == today() or not s.town.p.things.has("dusk_" + k): return
	var at: Vector3 = ALL[k][1]
	var far := at.distance_to(g.you.position)
	if far > 21.0 or far < 6.0 or g.place.room_of(g.you.position) >= 0: return
	st().told = today()
	g.bark("There's a light on, off to the %s." % s.town.way_to(at).get_slice(" steps ", 1) if seen() == 0 else ["There's somebody up, over there.", "That's a light, isn't it?", "There's something on, down there."][today() % 3])


func use(id: String) -> bool:
	if not id.begins_with("dusk_") or not ALL.has(id.get_slice("_", 1)): return false
	var k := id.get_slice("_", 1)
	var o := st()
	if int(o.day.get(k, 0)) != today():
		o.n[k] = int(o.n.get(k, 0)) + 1
		o.day[k] = today()
	Sound.play({"fire": "crackle", "lamp": "paper", "film": "projector"}.get(k, "rustle"), -10.0)
	await g.talk([ALL[k][5][(int(o.n[k]) - 1) % 3]])
	return true


func notes() -> Array:
	if seen() == 0: return []
	return [["Lights on after dark: %d of %d%s" % [seen(), many(), ". There's one out somewhere most evenings" if seen() < many() else ""], seen() >= many()]]
