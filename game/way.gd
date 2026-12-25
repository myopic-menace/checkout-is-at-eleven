class_name Way
## The arrow at the edge of the screen shows the way you'd walk, not the way a bird would: round the end of the motel, and not into the wall.

const LOOK := 0.2 # seconds from one look at the way to the next
const FAR := 24.0 # metres of it that matter just now

static var _in: Place
static var _at := {} # what it leads to: [when it was looked at, where to head for now, which way it's turned on the screen]

static var _busy := -1 # the last frame it looked in


## Which way to point on the screen, for something at `at`. `straight` is where it'd point if there was nothing in between.
static func toward(st: Stage, at: Vector3, straight: Vector2) -> Vector2:
	var g := Game.me
	if g == null or g.place == null or g.you == null or not g.playing: return straight.normalized()
	if not is_same(_in, g.place):
		_in = g.place
		_at = {}
	var now := G.seconds
	var k := Vector2i(roundi(at.x), roundi(at.z))
	var q: Array = _at.get(k, [])
	if (q.is_empty() or absf(now - float(q[0])) > LOOK) and _busy != Engine.get_process_frames(): # one of them a frame: there can be nine of them about
		_busy = Engine.get_process_frames()
		if _at.size() > 40: _at.clear() # somebody who walks about leaves one behind at every step
		q = [now, corner(g.place, g.you.position, at), q[2] if not q.is_empty() and absf(now - float(q[0])) < 1.0 else null]
		_at[k] = q
	if q.is_empty(): return straight.normalized()
	var d := straight.normalized()
	if q[1] != null:
		var me := g.you.position
		var on := st.to_screen(Vector3(q[1].x, me.y, q[1].z)) - st.to_screen(me)
		if on.length() > 1.0: d = on.normalized()
	if q[2] != null: d = Vector2.from_angle(lerp_angle((q[2] as Vector2).angle(), d.angle(), 0.2)) # it swings round, it doesn't jump
	q[2] = d
	return d


## The farthest bit of the way that can be walked to in a straight line from here. Nothing if there's no way, or no corner to go round.
static func corner(p: Place, me: Vector3, at: Vector3) -> Variant:
	at.y = 0.0
	me.y = 0.0
	if open(p, me, me.move_toward(at, minf(FAR, maxf(0.0, me.distance_to(at) - 1.5)))): return null
	var way := p.path(me, at)
	if way.size() < 2 or way[-1].distance_to(at) > 4.0: return null
	var gone := 0.0
	var best: Variant = null
	for i in range(1, way.size()):
		gone += way[i - 1].distance_to(way[i])
		if gone > FAR: break
		if gone > 3.0 and i % (4 if gone > 8.0 else 2) and i < way.size() - 1: continue # every other one will do, that far off
		if open(p, me, way[i]): best = way[i]
		elif best != null and gone > 3.0 and (best as Vector3).distance_to(way[i]) > 5.0: break # round the corner by now
	if best == null: best = way[0] if me.distance_to(way[0]) > 0.12 else way[1]
	return best


## Whether there's room for somebody all the way along, and nothing to climb.
static func open(p: Place, a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / 0.25)
	var was := a
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		if p.hits(q, 0.32 if i > 1 and i < n else 0.24) or p.steep(was, q) or p.floor_at(q) < -8.0: return false
		was = q
	return true
