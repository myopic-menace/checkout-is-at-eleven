class_name Breeze
extends Node3D
## What moves in town when nobody's doing it: moths around the street lamps after dark, and a tumbleweed now and then.

const EACH := 5 # moths to a lamp
const NEAR := 3 # lamps that have got them, out of those close by

var g: Game
var p: Place
var _t := 0.0
var _lamps: Array[Vector3] = []
var _moths: Array[Node3D] = []
var _weed: Node3D
var _next := 25.0
var _way := 1.0
var _spin := 0.0


func _init(game: Game, place: Place) -> void:
	g = game
	p = place


func _ready() -> void:
	for n: Node in p.find_children("*", "Node3D", true, false):
		if n.get_meta("kind", "") == "lamppost": _lamps.append(n.global_transform * Vector3(0, 3.95, 1.0))
	for i in EACH * NEAR:
		_moths.append(Kit.prop("st_moth"))
		_moths[i].visible = false
		(_moths[i] as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_moths[i])
	_weed = Kit.prop("st_weed")
	_weed.visible = false
	add_child(_weed)


func _process(dt: float) -> void:
	if g == null or g.place != p or g.you == null: return
	_t += dt
	_flutter()
	_roll(dt)


func _flutter() -> void:
	var on := g.stage.night > 0.6 and p.inside_house == ""
	var at := g.you.position
	if on: _lamps.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(at) < b.distance_squared_to(at))
	for i in _moths.size():
		var m := _moths[i]
		var l := _lamps[i / EACH] if i / EACH < _lamps.size() else Vector3.INF
		m.visible = on and l != Vector3.INF and l.distance_to(at) < 22.0 and (not g.stage.dim.is_valid() or float(g.stage.dim.call(l.x)) > 0.5)
		if not m.visible: continue
		var k := i % EACH
		var w := _t * (1.1 + k * 0.23) + i * 1.7
		m.position = l + Vector3(cos(w * 1.3) * (0.35 + k * 0.09), -0.2 + sin(w * 1.9 + k) * 0.28, sin(w * 1.1 + k) * (0.4 + k * 0.05))
		m.rotation.y = w * 2.0
		m.scale.x = 0.55 + 0.45 * absf(sin(_t * 19.0 + i))


## Along the road, with the wind behind it. It goes around you.
func _roll(dt: float) -> void:
	if not _weed.visible:
		if g.busy == 0 and p.inside_house == "": _next -= dt
		if _next > 0.0: return
		_next = randf_range(80.0, 190.0)
		_way = 1.0 if randf() < 0.75 else -1.0
		var x := g.you.position.x - _way * 22.0
		if x < 1.0 or x > 91.0 or absf(g.you.position.z - 41.0) > 20.0: return # nobody'd see it
		_weed.position = Vector3(x, 0.42, randf_range(39.6, 42.6))
		_weed.visible = true
		return
	var q := _weed.position
	q.x += _way * dt * (3.0 + sin(_t * 0.9))
	q.y = 0.42 + absf(sin(q.x * 1.05)) * 0.38
	q.z += sin(_t * 1.1) * 0.3 * dt
	var off := q.z - g.you.position.z
	if absf(q.x - g.you.position.x) < 2.2 and absf(off) < 1.1: q.z += (1.0 if off >= 0.0 else -1.0) * dt * 2.4
	q.z = clampf(q.z, 38.6, 43.4)
	_spin -= (q.x - _weed.position.x) / 0.42
	_weed.position = q
	_weed.rotation = Vector3(0.2, 0, _spin)
	if q.x < 0.5 or q.x > 91.5 or absf(q.x - g.you.position.x) > 26.0: _weed.visible = false
