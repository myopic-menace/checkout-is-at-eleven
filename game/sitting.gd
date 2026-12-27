class_name Sitting
extends RefCounted
## Anything in town that looks as if you could sit on it, you can: benches, stools, booths, lawn chairs, the couch. You're down till you walk off.
## A new one of these needs nothing doing to it. If it's got something of its own to say, it's a thing already, and that's left alone.

## What's a seat -> [what it's called, where you'd be on it, and which way around, how far up]
const KINDS := {
	"stool": ["A stool", [[0.0, 0.0, 180.0]], 0.24], "booth": ["A booth", [[0.1, -0.78, 0.0], [0.1, 0.78, 180.0]], 0.0],
	"lawnchair": ["A lawn chair", [[0.0, 0.05, 0.0]], -0.08], "bench": ["A bench", [[-0.42, 0.06, 0.0], [0.42, 0.06, 0.0]], 0.0], "d_bench": ["A bench", [[-0.42, 0.06, 0.0], [0.42, 0.06, 0.0]], 0.0],
	"couch": ["The couch", [[-0.42, 0.12, 0.0], [0.42, 0.12, 0.0]], 0.08], "armchair": ["An armchair", [[0.0, 0.1, 0.0]], 0.08], "chair": ["A chair", [[0.0, 0.02, 0.0]], 0.0], "slide": ["The slide", [[0.0, -0.6, 0.0]], 0.0], "swing": ["The swings", [[-0.6, 0.06, 0.0], [0.6, 0.06, 0.0]], 0.1]}
const END := Vector2(60.0, 29.6) # nobody's ever seen anyone sit on that one

## What there is to be said for it, the first few times: whatever's nearest to where it is.
const SAY := {
	"stool": ["It turns. I'm not going to turn it.", "All right. Once.", "The ketchup's at exactly the right distance. Somebody measured."],
	"booth": ["The seat breathes out. I know how it feels.", "Somebody's carved a very small bed in the table.", "I could have soup. I could just have the table."],
	"lawnchair": ["Five minutes, I say. That's how it starts.", "It's got a squeak. It's the same squeak as the cart.", "Four minutes."],
	"bench": ["You can see who's coming from here, and who's only going by.", "A car goes by. It takes a good look.", "I'd forgotten my feet were there."],
	"d_bench": ["The Gap's right behind me. I can feel it looking.", "It's quiet. Somewhere out there, somebody turns over."],
	"couch": ["It's eaten better people than me.", "There's a pen down the back. And a dime. And another pen.", "If anybody asks, I'm testing it."],
	"armchair": ["It's a very good view of somebody else's work.", "It doesn't want me to get up. It's said so with its arms."],
	"chair": ["It's the doctor's. I've got an urge to tell myself something.", "All the needles have had a look at me."],
	"swing": ["The other one's going, too. There's nobody on it.", "It's a bit low for me. I'm not getting off.", "I'd forgotten that you just lean back."],
	"slide": ["Wheee.", "It's a very short slide. It's long enough.", "Again."]}

var s: Story
var on := "" # what you're on
var up := 0.0
var _from := Vector3.ZERO
var _at := Vector3.ZERO


func _init(story: Story) -> void: s = story


## Anything that's turned up since the last time.
func settle(p: Place) -> void:
	if p == null or not is_instance_valid(p): return
	var known := {}
	for id: String in p.things.keys():
		if seat(id) and not is_instance_valid(p.things[id].node): p.things.erase(id) # it's been taken away
		else: known[p.things[id].node] = true
	for q: Array in p.stood:
		if not KINDS.has(q[0]) or not is_instance_valid(q[4]) or known.has(q[4]): continue
		var id := "sit_%d_%d" % [roundi(q[4].position.x * 10.0), roundi(q[4].position.z * 10.0)]
		p.add_thing(id, q[4], KINDS[q[0]][0], "", {"slide": 1.6, "couch": 1.5, "swing": 1.7}.get(q[0], 1.0)) # there's more of a couch to walk up to
		p.things[id].use = true
		p.things[id].verb = "Sit down" if q[0] != "slide" else "Go down it"
		if q[0] == "stool" and Vector2(q[4].position.x, q[4].position.z).distance_to(END) < 0.3:
			p.things[id].look = "Nobody sits on the end one. There isn't a sign. You just don't."
			p.things[id].verb = "The end stool"


static func seat(id: String) -> bool: return id.begins_with("sit_")


func _kind(id: String) -> String: return str((s.g.place.things[id].node as Node3D).get_meta("kind", ""))


## Where there's room on it, the nearest first: [where, which way around]. Nothing, if somebody's got it.
func _room(id: String) -> Array:
	var n: Node3D = s.g.place.things[id].node
	var best := []
	var far := INF
	for q: Array in KINDS[_kind(id)][1]:
		var at := n.global_transform * Vector3(q[0], 0, q[1])
		if s.g.place.folk.values().any(func(f: Person) -> bool: return is_instance_valid(f) and (f.position - at).length() < 0.75): continue
		if at.distance_to(s.g.you.position) < far:
			far = at.distance_to(s.g.you.position)
			best = [at, n.rotation.y + deg_to_rad(q[2])]
	return best


## Whether to offer it. You've got to be looking at it, or every chair you went past would be asking.
func offered(id: String) -> bool:
	if on != "" or s.now.has("live") or s.g.riding != null: return false
	var d: Vector3 = (s.g.place.things[id].at - s.g.you.position) * Vector3(1, 0, 1)
	return s.g.you.facing().dot(d.normalized()) > 0.4 and not _room(id).is_empty()


func down(id: String) -> void:
	var g := s.g
	if g.place.things[id].look != "":
		await g.talk([g.place.things[id].look])
		return
	var to := _room(id)
	if to.is_empty(): return
	var kind := _kind(id)
	g.busy += 1
	g.ride.off()
	_from = g.you.position
	var top: Vector3 = to[0]
	if kind == "slide": await _slide(g, g.place.things[id].node, top, to[1])
	else:
		g.you.turn(to[1])
		await _go(g, top, KINDS[kind][2], 0.32)
		g.you.pose = "sit"
		var soft: bool = KINDS[kind][2] > 0.0 and kind != "stool" or kind == "booth"
		Sound.play("rustle" if soft else "creak", -12.0, 1.2)
		on = id
		_at = g.you.position
	var k := int(G.flags.get("sat_" + kind, 0))
	if k < SAY[kind].size():
		G.flags["sat_" + kind] = k + 1
		g.bark(SAY[kind][k])
	g.busy -= 1


func _go(g: Game, to: Vector3, high: float, secs: float) -> void:
	if g.robot != null:
		g.you.position = Vector3(to.x, g.you.position.y, to.z)
		up = high
		return
	var from := g.you.position
	var was := up
	var t := g.create_tween()
	t.tween_method(func(k: float) -> void:
		g.you.position.x = lerpf(from.x, to.x, k)
		g.you.position.z = lerpf(from.z, to.z, k)
		up = lerpf(was, high, k), 0.0, 1.0, secs)
	await t.finished


## Up the steps, and down the front. It's over before you've decided what to do with your arms.
func _slide(g: Game, n: Node3D, top: Vector3, turn: float) -> void:
	g.you.turn(turn)
	await _go(g, n.global_transform * Vector3(0, 0, -1.2), 0.0, 0.3)
	await _go(g, top, 1.25, 0.6)
	g.you.pose = "sit"
	await g.wait(0.3)
	Sound.play("whoosh", -8.0, 1.2)
	await _go(g, n.global_transform * Vector3(0, 0, 1.15), 0.0, 0.55)
	g.you.pose = "stand"
	_from = g.place.nearest_free(n.global_transform * Vector3(0, 0, 1.9))
	await _go(g, _from, 0.0, 0.2)


## You've leaned on the stick, so you're off.
func off() -> void:
	if on == "": return
	on = ""
	var g := s.g
	g.busy += 1
	g.you.pose = "stand"
	await _go(g, _from, 0.0, 0.2)
	g.busy -= 1


## If something else has picked you up and put you down somewhere, you aren't sitting anymore.
func tick() -> void:
	if on == "": return
	var y := s.g.you
	if y.pose == "sit" and (y.position - _at).length() < 0.5 + absf(y.position.y - _at.y) and s.g.place.things.has(on): return
	on = ""
	up = 0.0
	if y.pose == "sit": y.pose = "stand"
