class_name Earshot
extends RefCounted
## What there is to hear near you in town, and not everywhere: a row of washers, the neon, the pool. Quiet, and quieter with every step
## away from it. Sound.layer() plays them, one of each at most, and stops them by itself.

## [the thing it comes from, which sound, how far it carries, how loud right beside it, pitch, only from the same room, only at night]
const FROM := [
	["washer0", "wash", 9.0, -8.0, 1.0, true, false],
	["vending", "mains", 6.0, -15.0, 1.3, false, false],
	["sign", "mains", 9.0, -15.0, 1.0, false, true],
	["needles", "needles", 6.0, -9.0, 1.0, true, false],
	["pool", "lapping", 10.0, -8.0, 1.0, false, false],
	["look", "gap", 13.0, -7.0, 1.0, false, false],
]
## And what makes a noise wherever it's put, in a dream as well, without anybody saying so: [which sound, how far it carries, how loud, pitch].
## Nothing goes in here that you'd go looking for because you heard it.
const KINDS := {
	"fridge": ["mains", 5.0, -13.0, 1.3], "x_fridge": ["mains", 5.0, -13.0, 1.3], "icebox": ["mains", 6.0, -12.0, 1.1], "m_traffic": ["mains", 6.0, -14.0, 1.6], "d_liftcage": ["mains", 5.0, -15.0, 0.8],
	"arcade": ["bleeps", 7.0, -10.0, 1.0], "clock": ["tock", 6.0, -8.0, 1.0], "d_giantclock": ["tock", 12.0, -6.0, 0.6], "in_hood": ["sizzle", 10.0, -10.0, 0.95], "in_coffee": ["bubbles", 4.0, -12.0, 0.8], "fishtank": ["bubbles", 6.0, -10.0, 1.1],
	"campfire": ["hearth", 8.0, -8.0, 1.0], "m_fire": ["hearth", 8.0, -9.0, 1.05], "h_fountain": ["trickle", 11.0, -10.0, 1.15], "d_washer": ["wash", 8.0, -12.0, 0.8], "d_loco": ["boiler", 12.0, -8.0, 0.8], "d_carousel": ["boiler", 8.0, -11.0, 1.5], "projector": ["projector", 8.0, -8.0, 1.0],
	"m_fountain": ["trickle", 13.0, -9.0, 1.0], "d_plughole": ["trickle", 8.0, -10.0, 0.65], "swing": ["sway", 8.0, -10.0, 1.0], "d_sails": ["sway", 14.0, -8.0, 0.6],
}
const JUKE := ["jukebox", 9.0, 0.0] # it's music, so it goes by how loud you like your music

static var _place: Place = null
static var _here: Array = [] # what there is of it in this place
static var _hums: Array = [] # and what hums by itself: [its line of KINDS, the thing, which room it's in]
static var _many := -1 # how many there were, when that was made out


## Every frame, and while you're talking as well: a washer doesn't stop to listen. A small game that's set somewhere else hasn't got a washer in it.
static func listen(g: Game) -> void:
	if Sound.quiet: return
	if not Ambience.elsewhere(g): hear(g.place, g.you.position, Sound.late, func(id: String, n: String, db: float, pitch: float) -> void: Sound.layer(id, n, db, pitch))
	var k := juke(g.place, g.you.position)
	if k <= 0.0 or Sound._playing == "": return # when the music's stopped, it's stopped for a reason
	Sound.aside(minf(1.0, k * k * 1.5)) # as the one goes down the other comes up, and it's never quieter in between
	Sound.layer("juke", "juke_b" if G.day >= 13 else "juke", JUKE[2] + fades(k) * 0.6 - (4.0 if Sound.hushed else 0.0), 1.0, Settings.music)


static func juke(p: Place, me: Vector3) -> float:
	if not p.sky or not p.things.has(JUKE[0]) or _off(p.things[JUKE[0]].at.x) or p.room_of(p.things[JUKE[0]].at) != p.inside: return 0.0
	return near(me, p.things[JUKE[0]].at, JUKE[1])


## `say` is called with everything you can hear from there.
static func hear(p: Place, me: Vector3, night: bool, say: Callable) -> void:
	if p != _place:
		_place = p
		_many = -1
		_here = FROM.filter(func(q: Array) -> bool: return p.things.has(q[0])) if p.sky else [] # a dream's got its own idea of what a pool is
	if p.hums.size() != _many: # somebody's put another one down
		_many = p.hums.size()
		_hums = []
		for n in p.hums:
			if is_instance_valid(n): _hums.append([KINDS[n.get_meta("kind")], n, p.room_of(n.position + n.basis.z.normalized() * 0.3)]) # what's on a wall is in the room it looks out at
	var best := {} # the nearest one, of each sound
	for q: Array in _here:
		if not p.things.has(q[0]) or q[6] and not night or q[1] in PLUGS and _off(p.things[q[0]].at.x): continue
		if q[5] and p.room_of(p.things[q[0]].at) != p.inside: continue
		var k := near(me, p.things[q[0]].at, q[2])
		if k > 0.0 and k > float(best.get(q[1], [0.0])[0]): best[q[1]] = [k, q[3] - (9.0 if p.inside >= 0 and not q[5] else 0.0), q[4]]
	for q: Array in _hums:
		if q[2] != p.inside or not is_instance_valid(q[1]): continue
		var n: Node3D = q[1]
		if not n.visible or n.is_queued_for_deletion() or q[0][0] == "sizzle" and not p.things.has("@Bev") or q[0][0] in PLUGS and _off(n.position.x): continue # nobody leaves a pan on
		var k := near(me, n.position, q[0][1])
		if k > 0.0 and k > float(best.get(q[0][0], [0.0])[0]): best[q[0][0]] = [k, q[0][2], q[0][3]]
	for n: String in best: say.call("near_" + n, n, float(best[n][1]) + fades(best[n][0]), float(best[n][2]))


## When the lights are out along the street, whatever's plugged in along there has stopped as well.
const PLUGS := ["mains", "wash", "bleeps"]
static func _off(x: float) -> bool: return Game.me != null and Game.me.story != null and Game.me.story.rounds.trouble.dim(x) < 0.5


static func near(me: Vector3, at: Vector3, carries: float) -> float: return clampf(1.0 - Vector2(me.x - at.x, me.z - at.z).length() / carries, 0.0, 1.0)
static func fades(k: float) -> float: return maxf(-40.0, linear_to_db(maxf(k, 0.0001)) * 1.6)
