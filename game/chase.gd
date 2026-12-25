class_name Chase
extends RefCounted
## Small things that won't be caught, till they're puffed. Laundry is where it started.

var g: Game
var left: Array = [] # [node, how puffed it is]
var all := 0
var words := ""
var quick := 4.2
var barks: Array = []
var fly := 0.35 # how high they hop
var _t := 0.0
var _aim: Node3D
var _think := 0.0 # when to look round for a nearer one


## `make` puts one of them at a spot. It's told which one it is, and says what it made.
static func on(game: Game, goal: String, spots: Array, make: Callable, said: Array, pace := 4.2) -> Chase:
	var c := Chase.new()
	c.g = game
	c.words = goal
	c.barks = said
	c.quick = pace
	c.all = spots.size()
	for i in spots.size(): c.left.append([make.call(i, spots[i] if c._free(spots[i]) else game.place.nearest_free(spots[i])), 0.0])
	return c


## The one that's least of a walk. It keeps to that till it's caught, or there's another right here, and thinks again now and then.
func nearest() -> Vector3:
	var me := g.you.position
	for q: Array in left:
		if q[0] != _aim and q[0].position.distance_to(me) < 3.0 and (not _still(_aim) or _aim.position.distance_to(me) > 6.0): _aim = q[0]
	if not _still(_aim) or _t > _think:
		_think = _t + 2.0
		var best := INF
		var next: Node3D = null
		for q: Array in left:
			var d := g.place.trek(me, q[0].position)
			if q[0] == _aim: d = d * 0.6 - 2.0
			if d < best:
				best = d
				next = q[0]
		_aim = next
	return (_aim.position if _aim else me) * Vector3(1, 0, 1)


func _still(n: Variant) -> bool: return is_instance_valid(n) and left.any(func(q: Array) -> bool: return q[0] == n)


## Whether that's all of them.
func tick(dt: float) -> bool:
	_t += dt
	for q: Array in left.duplicate():
		var n: Node3D = q[0]
		if not is_instance_valid(n): return false
		var d := (n.position - g.you.position) * Vector3(1, 0, 1)
		if d.length() < 1.2:
			left.erase(q)
			var got := all - left.size()
			Sound.play("chime", -4.0, 0.8 + got * 0.08)
			g.ui.goal(words, "%d of %d." % [got, all])
			if not barks.is_empty(): g.bark(barks[(got - 1) % barks.size()])
			var t := n.create_tween()
			t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			t.tween_callback(n.queue_free)
			continue
		var y := g.place.floor_at(n.position)
		if d.length() < 5.0 and q[1] < 3.4:
			q[1] += dt
			var to := n.position + d.normalized().rotated(Vector3.UP, sin(_t * 3.0 + n.get_instance_id() % 7) * 0.7) * dt * quick * Settings.by(0.75, 1.0)
			var there := g.place.floor_at(to)
			if absf(there - y) < 0.5 and there > Place.NONE + 1.0 and not g.place.hits(to * Vector3(1, 0, 1), 0.35) and _free(to) and (_home(to) or not _home(n.position)): n.position = Vector3(to.x, there + absf(sin(_t * 9.0)) * fly, to.z)
			n.rotation.y = atan2(d.x, d.z)
		elif d.length() > 7.0: q[1] = maxf(0.0, q[1] - dt)
	return left.is_empty()


## Never into a corner that nobody could follow it to.
func _free(at: Vector3) -> bool:
	if g.place._moved: g.place._mark_paths()
	var c := g.place.cell(at)
	return g.place.grid.is_in_boundsv(c) and not g.place.grid.is_point_solid(c)


## Where a dream's in pieces, it stays off the edges, which is where the ways across are.
func _home(at: Vector3) -> bool:
	var d := g.story.dream()
	var l := d.nooks() if d else []
	return l.is_empty() or l.any(func(q: Array) -> bool: return absf(at.x - q[0]) <= q[2] and absf(at.z - q[1]) <= q[2])
