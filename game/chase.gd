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


## `make` puts one of them at a spot. It's told which one it is, and says what it made.
static func on(game: Game, goal: String, spots: Array, make: Callable, said: Array, pace := 4.2) -> Chase:
	var c := Chase.new()
	c.g = game
	c.words = goal
	c.barks = said
	c.quick = pace
	c.all = spots.size()
	for i in spots.size(): c.left.append([make.call(i, spots[i]), 0.0])
	return c


func nearest() -> Vector3:
	var best := INF
	var at := g.you.position
	for q: Array in left:
		var d: float = q[0].position.distance_to(g.you.position)
		if d < best:
			best = d
			at = q[0].position
	return at * Vector3(1, 0, 1)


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
			var to := n.position + d.normalized().rotated(Vector3.UP, sin(_t * 3.0 + n.get_instance_id() % 7) * 0.7) * dt * quick * (0.75 if Settings.easy else 1.0)
			var there := g.place.floor_at(to)
			if absf(there - y) < 0.5 and there > Place.NONE + 1.0 and not g.place.hits(to * Vector3(1, 0, 1), 0.35): n.position = Vector3(to.x, there + absf(sin(_t * 9.0)) * fly, to.z)
			n.rotation.y = atan2(d.x, d.z)
		elif d.length() > 7.0: q[1] = maxf(0.0, q[1] - dt)
	return left.is_empty()
