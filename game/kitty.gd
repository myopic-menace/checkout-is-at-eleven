class_name Kitty
extends Node3D
## A cat, built from parts and moved by sums, like Person is. There are five, and they're real: see cats.gd.

const COATS := {
	"Ash": {"fur": "74869c", "eyes": "8fd06a", "collar": "e8d8b0"},
	"Margot": {"fur": "24222c", "white": "f6f2ea", "eyes": "e8c040", "collar": "d8485a"},
	"Magnus": {"fur": "ecdcc0", "points": "4a342a", "eyes": "5aa8f0", "collar": "3a8a80"},
	"Chip": {"fur": "837769", "stripes": "54483e", "spots": "cbb090", "eyes": "b8c850", "collar": "e8903a"},
	"Alice": {"fur": "18161e", "eyes": "f0b030", "collar": "9a6ae0"},
}

var who := ""
var pose := "sit" # sit stand loaf roll reach
var speed := 0.0 # metres a second, for the legs
var bold := false # mouth open
var tilt := 0.0 # how far over it's rolled, for whoever does

static var _shapes := {} # each cat's parts, once made: "Ash3" -> Mesh
var _nth := 0
var _t := randf() * 10.0
var _step := 0.0
var _body: Node3D
var _head: Node3D
var _jaw: Node3D
var _lids: Node3D
var _tail: Array[Node3D] = []
var _leg: Array[Node3D] = [] # front left, front right, back left, back right
var _face := 0.0
var _y := 0.25 # how high up the middle is meant to be


static func make(name_: String) -> Kitty:
	var c := Kitty.new()
	c.who = name_
	c.name = "Cat" + name_
	c._build()
	c.scale = Vector3.ONE * 1.3 # they'd say it wasn't enough
	return c


## As the game closes.
static func let_go() -> void: _shapes.clear()


func _part(parent: Node3D, at: Vector3, f: Callable) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	var k := who + str(_nth)
	_nth += 1
	if not _shapes.has(k):
		var m := Kit.Mesher.new()
		f.call(m)
		_shapes[k] = m.done()
	var mesh := Kit.show(_shapes[k])
	mesh.set_instance_shader_parameter("dry", 0.94)
	n.add_child(mesh)
	return n


func _build() -> void:
	var c: Dictionary = COATS[who]
	var fur := Color(c.fur)
	var tip := Color(c.get("points", c.fur)) # ears, paws and tail
	var paw := Color(c.get("white", c.get("points", c.fur)))
	var v := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	_body = _part(self, Vector3(0, 0.25, 0), func(m: Kit.Mesher) -> void:
		m.ball(v.call(0, 0, 0.09), v.call(0.095, 0.1, 0.15), fur, 15)
		m.ball(v.call(0, 0.0, -0.1), v.call(0.108, 0.108, 0.15), fur, 15)
		m.ball(v.call(0, 0.004, 0.0), v.call(0.094, 0.098, 0.17), fur, 15)
		m.ball(v.call(0, 0.05, 0.2), v.call(0.07, 0.085, 0.08), fur, 15)
		if c.has("white"): # the shirt front, and she'd like you to notice it
			m.ball(v.call(0, 0.02, 0.225), v.call(0.062, 0.088, 0.07), Color(c.white), 15)
			m.ball(v.call(0, -0.035, 0.04), v.call(0.075, 0.075, 0.2), Color(c.white), 15)
		if c.has("stripes"):
			for z: float in [-0.19, -0.13, -0.07, 0.0, 0.07, 0.13]: m.ball(v.call(0, 0.014, z), v.call(0.1 if z > -0.02 else 0.108 - absf(z + 0.1) * 0.25, 0.1 if z > -0.02 else 0.108 - absf(z + 0.1) * 0.25, 0.012), Color(c.stripes), 15)
			for q: Array in [[0.062, 0.03, -0.1], [-0.064, 0.036, -0.035], [0.056, 0.042, 0.035], [-0.056, 0.03, 0.1], [-0.058, 0.036, -0.165], [0.03, 0.068, -0.035]]: m.ball(v.call(q[0], q[1], q[2]), Vector3.ONE * 0.05, Color(c.spots), 15)
		m.at(v.call(0, 0.105, 0.225), v.call(-32, 0, 0)).cyl(v.call(0, -0.012, 0), 0.071, 0.071, 0.026, Color(c.collar), 0, 0.15).at()
		m.ball(v.call(0, 0.065, 0.287), Vector3.ONE * 0.018, Color("ffd860"), 0, 0.4))
	_head = _part(_body, Vector3(0, 0.13, 0.26), func(m: Kit.Mesher) -> void:
		m.ball(v.call(0, 0.04, 0.02), v.call(0.1, 0.09, 0.088), fur, 15)
		var muzzle := Color(c.get("white", c.get("points", c.fur)))
		if not c.has("white") and not c.has("points"): muzzle = fur.lightened(0.1)
		m.ball(v.call(0, 0.01, 0.085), v.call(0.048, 0.034, 0.034), muzzle, 15)
		if c.has("points"): m.ball(v.call(0, 0.032, 0.05), v.call(0.066, 0.056, 0.062), tip, 15) # the mask
		m.ball(v.call(0, 0.03, 0.117), v.call(0.012, 0.009, 0.008), Color("e88a98") if who != "Alice" and who != "Magnus" else Color("2a2028"))
		for x: float in [-1.0, 1.0]:
			m.bar(v.call(x * 0.064, 0.09, 0.005), v.call(x * 0.082, 0.175, 0.0), 0.04, tip, 15, 0, 6, 0.004)
			m.bar(v.call(x * 0.063, 0.095, 0.022), v.call(x * 0.078, 0.15, 0.012), 0.022, Color("d8909a"), 0, 0, 5, 0.003)
			m.ball(v.call(x * 0.042, 0.055, 0.092), v.call(0.022, 0.024, 0.014), Color(c.eyes), 0, 0.7)
			m.ball(v.call(x * 0.042, 0.055, 0.105), v.call(0.006, 0.019, 0.004), Color("14101a"))
			for k: float in [-1.0, 1.0]: m.bar(v.call(x * 0.035, 0.012, 0.105), v.call(x * 0.14, 0.012 + k * 0.022, 0.09), 0.0022, Color("f4f0ea"), 0, 0.2, 3)
		if c.has("stripes"):
			for x: float in [-0.03, 0.0, 0.03]: m.bar(v.call(x, 0.1, 0.082), v.call(x * 1.3, 0.128, 0.03), 0.009, Color(c.stripes), 15, 0, 4)
			for x: float in [-1.0, 1.0]: m.bar(v.call(x * 0.078, 0.04, 0.07), v.call(x * 0.1, 0.03, 0.03), 0.008, Color(c.stripes), 15, 0, 4))
	_jaw = _part(_head, Vector3(0, -0.012, 0.096), func(m: Kit.Mesher) -> void:
		m.ball(Vector3.ZERO, v.call(0.024, 0.026, 0.016), Color("7a2838")).ball(v.call(0, -0.01, 0.008), v.call(0.013, 0.01, 0.01), Color("f08a98")))
	_lids = _part(_head, Vector3(0, 0.055, 0.094), func(m: Kit.Mesher) -> void:
		for x: float in [-1.0, 1.0]: m.ball(v.call(x * 0.042, 0, 0), v.call(0.026, 0.027, 0.018), tip, 15))
	for i in 4:
		var x := -0.055 if i % 2 == 0 else 0.055
		_leg.append(_part(_body, Vector3(x, -0.03, 0.14 if i < 2 else -0.15), func(m: Kit.Mesher) -> void:
			if i > 1: m.ball(v.call(0, -0.01, 0), v.call(0.048, 0.075, 0.07), fur, 15)
			m.bar(Vector3.ZERO, v.call(0, -0.19, 0.0), 0.034, fur, 15, 0, 7, 0.026)
			if c.has("points") or c.has("white"): m.bar(v.call(0, -0.115, 0), v.call(0, -0.195, 0), 0.031, paw, 15, 0, 7, 0.028)
			if c.has("stripes"): for y: float in [-0.08, -0.13]: m.ball(v.call(0, y, 0), v.call(0.034, 0.008, 0.034), Color(c.stripes), 15)
			m.ball(v.call(0, -0.2, 0.014), v.call(0.032, 0.022, 0.042), paw, 15)))
	var from: Node3D = _body
	for i in 5:
		from = _part(from, Vector3(0, 0.045, -0.225) if i == 0 else Vector3(0, 0, -0.085), func(m: Kit.Mesher) -> void:
			var fc := tip if not c.has("stripes") or i % 2 == 0 else Color(c.stripes)
			if c.has("stripes") and i == 4: fc = Color(c.stripes)
			m.bar(Vector3.ZERO, v.call(0, 0, -0.088), 0.028 - i * 0.002, fc, 15, 0, 7, 0.026 - i * 0.002).ball(v.call(0, 0, -0.088), Vector3.ONE * (0.026 - i * 0.002), fc, 15))
		_tail.append(from)
	_jaw.visible = false


func face_to(at: Vector3) -> void:
	var d := at - position
	if Vector2(d.x, d.z).length() > 0.05: _face = atan2(d.x, d.z)


func turn(a: float, now := false) -> void:
	_face = a
	if now: rotation.y = a


## Where the head's looking, on top of which way the rest of it is.
var look_at_ := Vector3.INF


## How far down it goes, all but the tail. Everything's near enough an egg: [middle, how big].
const EGGS := [[Vector3(0, 0, -0.1), Vector3(0.108, 0.108, 0.15)], [Vector3(0, 0, 0.09), Vector3(0.095, 0.1, 0.15)], [Vector3(0, 0.05, 0.2), Vector3(0.07, 0.085, 0.08)]]
const HEAD := [[Vector3(0, 0.04, 0.02), Vector3(0.1, 0.09, 0.088)], [Vector3(0.082, 0.172, 0), Vector3(0.006, 0.006, 0.006)], [Vector3(-0.082, 0.172, 0), Vector3(0.006, 0.006, 0.006)]]
const FOOT := [Vector3(0, -0.2, 0.014), Vector3(0.032, 0.022, 0.042)]


func _lowest() -> float:
	var y := INF
	for e: Array in EGGS: y = minf(y, _down(_body.transform, e))
	var h := _body.transform * _head.transform
	for e: Array in HEAD: y = minf(y, _down(h, e))
	for l in _leg: y = minf(y, _down(_body.transform * l.transform, FOOT))
	return y


static func _down(t: Transform3D, e: Array) -> float:
	var r: Vector3 = e[1]
	return (t * (e[0] as Vector3)).y - Vector3(t.basis.x.y * r.x, t.basis.y.y * r.y, t.basis.z.y * r.z).length()


func _process(dt: float) -> void:
	_t += dt
	var k := 1.0 - exp(-dt * 9.0)
	rotation.y = lerp_angle(rotation.y, _face, k)
	var y := 0.25
	var pitch := 0.0
	var legs := [0.0, 0.0, 0.0, 0.0]
	var tall := [1.0, 1.0, 1.0, 1.0]
	var nod := 0.0
	var tail := [0.9, 0.35, 0.2, 0.1, 0.1] # up behind, like a question
	var wag := 0.12
	var side := 0.0
	var going := pose
	if speed > 0.05: going = "stand"
	match going:
		"stand":
			_step += dt * speed * 7.0
			if speed > 0.05:
				for i in 4: legs[i] = sin(_step + [0.0, PI, PI, 0.0][i]) * clampf(speed * 0.4, 0.25, 0.8)
				y += absf(sin(_step)) * 0.012
			tail = [1.15, 0.2, 0.1, -0.1, -0.3]
		"sit":
			y = 0.21
			pitch = -0.72
			legs = [0.72, 0.72, -0.5, -0.5]
			tall = [1.12, 1.12, 0.35, 0.35]
			nod = 0.6
			tail = [0.56, 0.05, 0.02, 0.0, 0.0] # out along the floor
			side = 0.42
		"loaf":
			y = 0.115 + sin(_t * 1.6) * 0.004
			legs = [-1.2, -1.2, 1.0, 1.0]
			tall = [0.4, 0.4, 0.3, 0.3]
			nod = 0.15
			tail = [-0.2, 0.0, 0.0, 0.0, 0.0]
			side = 0.55
			wag = 0.02
		"reach": # one paw out. It's got an idea
			y = 0.23
			pitch = -0.25
			legs = [0.25, -1.1 + sin(_t * 7.0) * 0.4, 0.2, 0.2]
			tail = [0.5, 0.4, 0.3, 0.2, 0.2]
			wag = 0.3
		"roll":
			for i in 4: legs[i] = sin(_t * 3.0 + i * 1.9) * 0.6
			for i in 5: tail[i] = 0.1 * cos(tilt)
			wag = 0.4 * absf(cos(tilt)) # the way that isn't into the floor
			nod = -0.2
	_y = lerpf(_y, y, k)
	_body.rotation.x = lerp_angle(_body.rotation.x, pitch, k)
	_body.rotation.z = tilt if going == "roll" else lerp_angle(_body.rotation.z, 0.0, k)
	for i in 4:
		_leg[i].rotation.x = lerp_angle(_leg[i].rotation.x, legs[i], minf(1.0, k * 2.0))
		_leg[i].scale.y = lerpf(_leg[i].scale.y, tall[i], k)
	var to := 0.0
	if look_at_ != Vector3.INF:
		var d := look_at_ - global_position
		to = clampf(wrapf(atan2(d.x, d.z) - rotation.y, -PI, PI), -1.1, 1.1)
	_head.rotation = Vector3(lerp_angle(_head.rotation.x, nod - (0.35 if bold else 0.0), k), lerp_angle(_head.rotation.y, to, k * 0.6), 0)
	_body.position.y = _y
	var low := _lowest()
	if going == "roll" or low < 0.0: _body.position.y -= low # whichever bit of it's underneath is on the floor, and not in it
	for i in _tail.size():
		_tail[i].rotation.x = lerp_angle(_tail[i].rotation.x, tail[i], k)
		_tail[i].rotation.y = lerp_angle(_tail[i].rotation.y, side + sin(_t * 1.9 - i * 0.7) * wag, k)
	_jaw.visible = bold
	_lids.visible = pose == "loaf" and speed < 0.05 or fmod(_t, 4.7) < 0.13
