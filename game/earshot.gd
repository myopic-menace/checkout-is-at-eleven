class_name Earshot
extends RefCounted
## What there is to hear near you in town, and not everywhere: a row of washers, the neon, the pool. Quiet, and quieter with every step
## away from it. Sound.layer() plays them, one of each at most, and stops them by itself.

## [the thing it comes from, which sound, how far it carries, how loud right beside it, pitch, only from the same room, only at night]
const FROM := [
	["washer0", "wash", 9.0, -8.0, 1.0, true, false],
	["vending", "mains", 6.0, -15.0, 1.3, false, false],
	["sign", "mains", 9.0, -15.0, 1.0, false, true],
	["cabinet", "bleeps", 7.0, -12.0, 1.0, true, false],
	["needles", "needles", 6.0, -9.0, 1.0, true, false],
	["pool", "lapping", 10.0, -8.0, 1.0, false, false],
	["look", "gap", 13.0, -7.0, 1.0, false, false],
]
const JUKE := ["jukebox", 9.0, -5.0]

static var _place: Place = null
static var _here: Array = [] # what there is of it in this place


## Every frame, and while you're talking as well: a washer doesn't stop to listen.
static func listen(g: Game) -> void:
	if Sound.quiet: return
	hear(g.place, g.you.position, Sound.late, func(id: String, n: String, db: float, pitch: float) -> void: Sound.layer(id, n, db, pitch))
	var k := juke(g.place, g.you.position)
	if k <= 0.0 or Sound._playing == "": return # when the music's stopped, it's stopped for a reason
	Sound.aside(minf(1.0, k * 1.6))
	Sound.layer("juke", "juke_b" if G.day >= 13 else "juke", JUKE[2] + fades(k) - (4.0 if Sound.hushed else 0.0))


static func juke(p: Place, me: Vector3) -> float:
	if not p.things.has(JUKE[0]) or p.room_of(p.things[JUKE[0]].at) != p.inside: return 0.0
	return near(me, p.things[JUKE[0]].at, JUKE[1])


## `say` is called with everything you can hear from there.
static func hear(p: Place, me: Vector3, night: bool, say: Callable) -> void:
	if p != _place:
		_place = p
		_here = FROM.filter(func(q: Array) -> bool: return p.things.has(q[0]))
	var best := {} # the nearest one, of each sound
	for q: Array in _here:
		if not p.things.has(q[0]) or q[6] and not night: continue
		if q[5] and p.room_of(p.things[q[0]].at) != p.inside: continue
		var k := near(me, p.things[q[0]].at, q[2])
		if k > 0.0 and k > float(best.get(q[1], [0.0])[0]): best[q[1]] = [k, q]
	for n: String in best: say.call("near_" + n, n, float(best[n][1][3]) + fades(best[n][0]) - (9.0 if p.inside >= 0 and not best[n][1][5] else 0.0), float(best[n][1][4]))


static func near(me: Vector3, at: Vector3, carries: float) -> float: return clampf(1.0 - Vector2(me.x - at.x, me.z - at.z).length() / carries, 0.0, 1.0)
static func fades(k: float) -> float: return maxf(-40.0, linear_to_db(maxf(k, 0.0001)) * 1.6)
