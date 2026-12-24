class_name Puffs
extends Node3D
## Dust off the floor, in whatever color the floor is: a bit behind you when you run, and a ring of it when you land.

const MOST := 22
var _all: Array = [] # [the ball, how old it is, how long it lasts, which way it's going, how big]
var _next := 0
static var _ball: ArrayMesh


func _ready() -> void:
	top_level = true
	if _ball == null:
		var m := Kit.Mesher.new()
		m.ball(Vector3.ZERO, Vector3.ONE, Color.WHITE, 0, 0.0, 6, 9)
		_ball = m.done()
	for i in MOST:
		var n := MeshInstance3D.new()
		n.mesh = _ball
		n.material_override = Kit.solid
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		_all.append([n, 9.0, 0.4, Vector3.ZERO, 0.1])


func puff(at: Vector3, way: Vector3, big: float, c: Color) -> void:
	var q: Array = _all[_next]
	_next = (_next + 1) % MOST
	var n: MeshInstance3D = q[0]
	n.global_position = at
	n.set_instance_shader_parameter("flash", Color(c.lightened(0.28), 0.9))
	n.visible = true
	n.scale = Vector3.ONE * 0.01
	q[1] = 0.0
	q[2] = randf_range(0.32, 0.5)
	q[3] = way
	q[4] = big


func ring(at: Vector3, big: float, c: Color) -> void:
	for i in 8:
		var a := i * TAU / 8 + randf() * 0.4
		puff(at + Vector3(cos(a), 0.12, sin(a)) * Vector3(0.25, 1, 0.25), Vector3(cos(a), 0.25, sin(a)) * 1.7 * big, 0.17 * big, c)


func _process(dt: float) -> void:
	for q: Array in _all:
		if not q[0].visible: continue
		q[1] += dt
		var k: float = q[1] / q[2]
		if k >= 1.0:
			q[0].visible = false
			continue
		q[0].position += q[3] * dt * (1.0 - k)
		q[0].scale = Vector3.ONE * maxf(0.01, q[4] * sin(sqrt(k) * PI))
