class_name RealSets2
## More of the places the small games happen in, like real_sets.gd: a sky to hang stars in, a switchboard, a stage, a quarry, and the counter at breakfast.


## Stretches something that's a meter long, along x, from one place to another.
static func between(n: Node3D, a: Vector3, b: Vector3) -> void:
	var way := b - a
	n.visible = way.length() > 0.005
	if not n.visible: return
	var x := way.normalized()
	var side := x.cross(Vector3.BACK).normalized()
	n.transform = Transform3D(Basis(way, side, x.cross(side)), a)


static func _rope(real: Real, r: float, c: Color, glow := 0.0) -> MeshInstance3D:
	return real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, r, c, 0, glow, 5))


## From one color to another, down the back of a picture `s` dots big.
static func _backdrop(real: Real, s: Vector2, top: Color, low: Color, out: float, bright := 0.8) -> void:
	var m := Kit.Mesher.new()
	var tall := (s.y + 40.0) / 18.0
	for i in 18: m.box(real.on_wall(Vector2(0, -s.y / 2 - 20 + (i + 0.5) * tall), out), Vector3(s.x * real.unit * 1.1, tall * real.unit / real.cs + 0.01, 0.05), top.lerp(low, i / 17.0), 0, bright)
	real.add(m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# ---------------------------------------------------------------- stars, on a line (small.gd, Stars)

static func star(m: Kit.Mesher, r: float, thick: float, c: Color, glow: float) -> void:
	var rim: Array[Vector3] = []
	for k in 10: rim.append(Vector3.UP.rotated(Vector3.BACK, k * TAU / 10.0) * (r if k % 2 == 0 else r * 0.52))
	for k in 10:
		var a := rim[k]
		var b := rim[(k + 1) % 10]
		for q: float in [1.0, -1.0]:
			var mid := Vector3(0, 0, thick * q)
			var out := (b - a).cross(mid - a).normalized()
			if out.z * q < 0.0: out = -out
			m.tri(a, b, mid, out, out, out, c, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))


static func stars(m: Small.Stars, r: Rect2) -> void:
	var many: int = m.o.stars.size()
	var real := Real.of(m, 8.0, 0.0055, _night.bind(r.size, many))
	var mid := r.get_center()
	for i in 5: real.parts["sheet%d" % i].rotation = Vector3(-m.blow * (0.7 + sin(m.t * 13.0 + i) * 0.2) - 0.05, 0, m.blow * 0.25 + sin(m.t * 2.0 + i) * 0.05)
	for i in many:
		var at := real.on_wall(m.sway(i) - mid, 0.0)
		var lit: bool = i < m.n
		var s: Node3D = real.parts["star%d" % i]
		s.position = at
		s.rotation = Vector3(0, sin(m.t * 1.7 + i * 2.0) * 0.25, sin(m.t * 1.1 + i) * 0.08 - m.blow * 0.3)
		s.scale = Vector3.ONE * (1.0 + sin(m.t * 3.0 + i) * 0.08)
		s.get_child(0).visible = not lit
		s.get_child(1).visible = lit
		var tag: Node3D = real.parts["tag%d" % i]
		tag.visible = not lit
		tag.position = real.on_wall(m.sway(i) + Vector2(31, 12) - mid, 0.03)
		tag.rotation = Vector3(0, m.blow * PI if m.gust > 0.0 or m.blow < 1.0 else PI, -m.blow * (0.35 + sin(m.t * 17.0 + i) * 0.2))
		if i > 0:
			var line: Node3D = real.parts["line%d" % i]
			line.visible = i < m.n
			if line.visible: between(line, real.on_wall(m.sway(i - 1) - mid, -0.05), real.on_wall(m.sway(i) - mid, -0.05))
	var next: Node3D = real.parts.next
	next.visible = m.n > 0 and not m.ended
	if next.visible: between(next, real.on_wall(m.sway(m.n - 1) - mid, -0.05), real.on_wall(m.sway(m.at) - mid, -0.05))
	real.put(r, mid)


static func _night(real: Real, s: Vector2, many: int) -> void:
	real.sun.light_color = Color("b0b8ff")
	real.sun.light_energy = 0.5
	real.parts.env.ambient_light_color = Color("9a94b8")
	_backdrop(real, s, Color("0c0e2c"), Color("4c3e6e"), -5.0, 0.6)
	var far := Kit.Mesher.new()
	for i in 90:
		var big := 0.007 + 0.005 * (i % 3)
		far.ball(real.on_wall(Vector2(fmod(i * 173.3, s.x) - s.x / 2, fmod(i * 97.7, s.y * 0.8) - s.y / 2), -4.8), Vector3.ONE * big, [Color("fff4d8"), Color("c8d4ff"), Color("ffd8e8")][i % 3], 0, 0.35 + 0.3 * (i % 3), 4, 6)
	for g in 3: for i in 16: # clouds, a long way down
		far.ball(real.on_wall(Vector2(-s.x / 2 - 20 + i * 62 + g * 23, s.y / 2 + 14 - (2 - g) * 17 + sin(i * 2.7 + g) * 8.0), -4.0 + g * 0.9), Vector3(0.36, 0.17 + 0.05 * sin(i * 1.9), 0.3), Color("6a5a9a").lerp(Color("a890c0"), g * 0.4), 0, 0.12, 6, 12)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var y := 392.0 - s.y / 2
	var m := Kit.Mesher.new().bar(real.on_wall(Vector2(-s.x / 2 - 10, y), -0.9), real.on_wall(Vector2(s.x / 2 + 10, y), -0.9), 0.008, Color("e8dcf0"), 0, 0.2)
	for i in 6: m.bar(real.on_wall(Vector2(-s.x / 2 - 26 + i * 180, y - 12), -0.95), real.on_wall(Vector2(-s.x / 2 - 26 + i * 180, y + 90), -0.95), 0.02, Color("8a6a4a"))
	real.add(m)
	for i in 5: # what's already out
		var c: Color = [Color("b8a0c8"), Color("d8a0a0"), Color("90b8b0")][i % 3]
		var q := Kit.Mesher.new().box(Vector3(0, -0.12, 0), Vector3(0.38, 0.24, 0.02), c).box(Vector3(0, -0.21, 0), Vector3(0.385, 0.03, 0.024), c.lightened(0.35))
		for x: float in [-0.15, 0.15]: q.box(Vector3(x, 0, 0), Vector3(0.025, 0.07, 0.04), Color("e0c8a0"))
		real.add(q, "sheet%d" % i).position = real.on_wall(Vector2(64 + i * 180 - s.x / 2, y), -0.9)
	var plain := Kit.Mesher.new()
	var lit := Kit.Mesher.new()
	star(plain, 0.14, 0.05, Color("a8b8f0"), 0.55)
	star(lit, 0.155, 0.055, Color("ffd870"), 0.95)
	for x: float in [-0.027, 0.027]: # open, and shut
		plain.ball(Vector3(x, 0.01, 0.043), Vector3(0.013, 0.017, 0.012), Color("20204a"), 0, 0, 5, 8)
		for k in 3: lit.box(Vector3(x + (k - 1) * 0.012, 0.004 - absf(k - 1) * 0.007, 0.052), Vector3(0.013, 0.008, 0.008), Color("6a4a20"))
	for q: Kit.Mesher in [plain, lit]: q.box(Vector3(0, 0.13, 0), Vector3(0.022, 0.08, 0.04), Color("e0c8a0")) # a peg each
	var both := [plain.done(), lit.done()]
	var tag := Kit.Mesher.new().box(Vector3(0, -0.07, 0), Vector3(0.19, 0.145, 0.012), Color("f4ead6"), 0, 0.25).box(Vector3(0, 0.0, 0.002), Vector3(0.03, 0.012, 0.016), Color("a83a4a")).done()
	for i in many:
		var n := Node3D.new()
		real.root.add_child(n)
		for k in 2: n.add_child(Kit.show(both[k]))
		real.parts["star%d" % i] = n
		var t := Kit.show(tag)
		real.root.add_child(t)
		real.parts["tag%d" % i] = t
		if i > 0: real.parts["line%d" % i] = _rope(real, 0.011, Color("ffe08a"), 0.6)
	real.parts["next"] = _rope(real, 0.006, Color("8a90c0"), 0.2)


# ---------------------------------------------------------------- putting them through (small.gd, Board)

static func board(m: Small.Board, r: Rect2) -> void:
	var real := Real.of(m, 14.0, 0.004, _switchboard.bind(m, r))
	var mid := r.get_center()
	var talk := 1.0 if m.hold <= 0.0 else 0.0
	real.parts.ear.position = real.parts.ear.get_meta("home") + Vector3(sin(m.t * 23.0) * 0.006, cos(m.t * 19.0) * 0.01 + 0.014, 0) * talk
	real.parts.ear.rotation.z = sin(m.t * 17.0) * 0.05 * talk
	for i in m.o.to.size(): real.parts["lamp%d" % i].visible = i in m.joined
	var now := [m.joined.size(), m.hold <= 0.0, m.at]
	if real.parts.get("now") != now: # the cords only change when somebody does something
		real.parts["now"] = now
		var k := Kit.Mesher.new()
		var from := m.area.position
		for j in m.joined.size():
			if j < m.joined.size() - 1 or m.hold <= 0.0: _cord(real, k, from + Vector2(300 + j * 26, 402) - mid, m.slot(m.joined[j]).position + Vector2(24, 24) - mid, [Color("4a8a9a"), Color("d8a03a"), Color("7a6ab0"), Color("5a9a5a"), Color("c86a8a")][j % 5], 0.011)
		_cord(real, k, from + Vector2(166, 392) - mid, m.slot(m.at).position + Vector2(24, 24) + (Vector2(-26, 0) if m.hold <= 0.0 else Vector2.ZERO) - mid, Color("e8404e"), 0.018)
		real.parts.cords.mesh = k.done()
	real.put(r, mid)


static func _cord(real: Real, k: Kit.Mesher, from: Vector2, to: Vector2, c: Color, r: float) -> void:
	var was := Vector3.ZERO
	for i in 17:
		var q := i / 16.0
		var at := real.on_wall(from.lerp(to, q) + Vector2(0, sin(q * PI) * 46.0), lerpf(0.42, 0.07, q) + sin(q * PI) * 0.12)
		if i > 0: k.bar(was, at, r, c, 0, 0.0, 6).ball(at, Vector3.ONE * r, c, 0, 0, 4, 6)
		was = at
	k.bar(was - Vector3(0.03, 0, -0.02), was + Vector3(0.012, 0, -0.01), r * 1.7, Color("e8d8b0"), 0, 0, 8)


static func _switchboard(real: Real, m: Small.Board, r: Rect2) -> void:
	real.sun.rotation_degrees = Vector3(-42, -30, 0)
	real.sun.light_energy = 0.55
	real.parts.env.ambient_light_color = Color("b090a8")
	real.root.add_child(Kit.lamp(Vector3(-0.9, 0.75, 0.9), Color("ffcf90"), 1.1, 3.2))
	var mid := r.get_center()
	var a := m.area.position - mid
	var top := real.on_wall(a + Vector2(0, 412), 0.45).y
	var w := Kit.Mesher.new()
	w.box(Vector3(0, 0, -0.06), Vector3(4.2, 2.6, 0.1), Color("6a3a50"), 9).box(Vector3(0, top + 0.02, -0.005), Vector3(4.2, 0.62, 0.03), Color("5a3428"), 1).box(Vector3(0, top + 0.34, 0.0), Vector3(4.2, 0.035, 0.05), Color("a87a48"))
	w.box(Vector3(0, top - 0.03, 0.46), Vector3(4.2, 0.06, 0.94), Color("96663a"), 1).box(Vector3(0, top - 0.4, 0.86), Vector3(4.2, 0.7, 0.06), Color("6e4628"), 1).box(Vector3(0, top - 0.015, 0.935), Vector3(4.2, 0.05, 0.02), Color("c08a50"))
	real.add(w)
	# the board, with a card, a hole and a light to each of them
	var b := Kit.Mesher.new()
	var from := real.on_wall(a + Vector2(488, 380), 0.0)
	var to := real.on_wall(a + Vector2(862, 74), 0.0)
	b.box((from + to) / 2, Vector3(to.x - from.x, to.y - from.y, 0.06), Color("8a6234"), 1)
	for x: float in [from.x, to.x]: b.box(Vector3(x, (from.y + to.y) / 2, 0.02), Vector3(0.035, to.y - from.y + 0.035, 0.07), Color("d8a850"))
	for y: float in [from.y, to.y]: b.box(Vector3((from.x + to.x) / 2, y, 0.02), Vector3(to.x - from.x, 0.035, 0.07), Color("d8a850"))
	for i in m.o.to.size():
		var s := m.slot(i)
		var c := real.on_wall(s.get_center() - mid, 0.04)
		b.box(c, Vector3(s.size.x * 0.004, s.size.y * 0.004 - 0.01, 0.03), Color("2a1a26"))
		var hole := real.on_wall(s.position + Vector2(24, 24) - mid, 0.056)
		b.bar(hole, hole + Vector3(0, 0, 0.022), 0.055, Color("e0b058"), 0, 0, 14).bar(hole + Vector3(0, 0, 0.01), hole + Vector3(0, 0, 0.026), 0.032, Color("0a0608"), 0, 0, 12)
		var lamp := real.on_wall(s.position + Vector2(322, 24) - mid, 0.056)
		b.bar(lamp, lamp + Vector3(0, 0, 0.012), 0.045, Color("a87a3a"), 0, 0, 12).ball(lamp + Vector3(0, 0, 0.012), Vector3(0.032, 0.032, 0.022), Color("5a4048"), 0, 0, 6, 10)
		real.add(Kit.Mesher.new().ball(lamp + Vector3(0, 0, 0.014), Vector3(0.036, 0.036, 0.028), Color("ffe08a"), 0, 1.8, 6, 10), "lamp%d" % i)
	real.add(b)
	# the telephone it's all coming out of
	var at := Vector3(real.on_wall(a + Vector2(118, 0), 0).x, top, 0.45)
	var red := Color("d0444e")
	var p := Kit.Mesher.new()
	p.at(at, Vector3.ZERO, Vector3(1, 1, 0.72)).cyl(Vector3.ZERO, 0.24, 0.23, 0.035, red.darkened(0.25), 0, 0, 18).cyl(Vector3(0, 0.035, 0), 0.225, 0.115, 0.16, red, 0, 0, 18)
	p.at(at + Vector3(0, 0.1, 0.125), Vector3(-58, 0, 0)).cyl(Vector3.ZERO, 0.082, 0.078, 0.022, Color("f4e4cc"), 0, 0, 18).cyl(Vector3(0, 0.022, 0), 0.028, 0.026, 0.006, red, 0, 0, 12)
	for i in 9: p.ball(Vector3(cos(i * 0.6) * 0.056, 0.022, -sin(i * 0.6) * 0.056), Vector3(0.011, 0.005, 0.011), Color("5a3a3a"), 0, 0, 4, 6)
	p.at(at)
	for x: float in [-0.08, 0.08]: p.bar(Vector3(x, 0.17, 0), Vector3(x * 1.15, 0.225, 0), 0.02, red.darkened(0.2))
	p.at()
	real.add(p)
	var e := Kit.Mesher.new()
	for i in 8:
		var u := i / 8.0 * 2.0 - 1.0
		var v := (i + 1) / 8.0 * 2.0 - 1.0
		e.bar(Vector3(u * 0.17, 0.05 - u * u * 0.05, 0), Vector3(v * 0.17, 0.05 - v * v * 0.05, 0), 0.03, red.lightened(0.08), 0, 0, 8).ball(Vector3(v * 0.17, 0.05 - v * v * 0.05, 0), Vector3.ONE * 0.03, red.lightened(0.08), 0, 0, 5, 8)
	for x: float in [-0.19, 0.19]: e.ball(Vector3(x, -0.02, 0), Vector3(0.058, 0.042, 0.058), red.lightened(0.08), 0, 0, 7, 12).cyl(Vector3(x, -0.065, 0), 0.05, 0.056, 0.03, red.darkened(0.3), 0, 0, 12)
	var ear := real.add(e, "ear")
	ear.position = at + Vector3(0, 0.26, 0)
	ear.set_meta("home", ear.position)
	# and what's been left on the desk
	var d := Kit.Mesher.new()
	var cup := Vector3(real.on_wall(a + Vector2(352, 0), 0).x, top, 0.62)
	d.cyl(cup, 0.13, 0.15, 0.012, Color("d8e4e8"), 0, 0, 16).cyl(cup + Vector3(0, 0.012, 0), 0.062, 0.085, 0.13, Color("f0f4f4"), 0, 0, 14).cyl(cup + Vector3(0, 0.06, 0), 0.077, 0.082, 0.028, Color("4a8a9a"), 0, 0, 14).cyl(cup + Vector3(0, 0.143, 0), 0.074, 0.074, 0.004, Color("7a4a2a"), 0, 0, 14)
	for i in 5: d.bar(cup + Vector3(0.08, 0.08, 0) + Vector3(sin(i * PI / 5), cos(i * PI / 5), 0) * 0.04, cup + Vector3(0.08, 0.08, 0) + Vector3(sin((i + 1) * PI / 5), cos((i + 1) * PI / 5), 0) * 0.04, 0.012, Color("f0f4f4"))
	var wool := Vector3(real.on_wall(a + Vector2(744, 0), 0).x, top, 0.6)
	var pink := Color("d8708f")
	d.ball(wool + Vector3(0, 0.1, 0), Vector3.ONE * 0.105, pink, 0, 0, 8, 14)
	for i in 5: # wound round it
		for j in 10:
			var one := Basis.from_euler(Vector3(i * 0.7, i * 1.3, 0.4)) * Vector3(cos(j * 0.32), sin(j * 0.32), 0) * 0.107
			var two := Basis.from_euler(Vector3(i * 0.7, i * 1.3, 0.4)) * Vector3(cos(j * 0.32 + 0.32), sin(j * 0.32 + 0.32), 0) * 0.107
			d.bar(wool + Vector3(0, 0.1, 0) + one, wool + Vector3(0, 0.1, 0) + two, 0.007, pink.lightened(0.3), 0, 0, 4)
	for i in 7: d.box(wool + Vector3(-0.58 + i * 0.058, 0.012, 0), Vector3(0.054, 0.024, 0.34), pink if i % 2 else pink.lightened(0.28), 9)
	d.bar(wool + Vector3(-0.17, 0.035, -0.22), wool + Vector3(-0.15, 0.04, 0.3), 0.009, Color("e8d8b0")).bar(wool + Vector3(-0.21, 0.05, 0.28), wool + Vector3(0.0, 0.05, -0.16), 0.009, Color("e8d8b0")).bar(wool + Vector3(-0.15, 0.02, 0.1), wool + Vector3(-0.03, 0.02, 0.06), 0.007, pink)
	d.box(Vector3(real.on_wall(a + Vector2(560, 0), 0).x, top + 0.012, 0.66), Vector3(0.3, 0.024, 0.22), Color("f4ead6")).bar(Vector3(real.on_wall(a + Vector2(530, 0), 0).x, top + 0.035, 0.6), Vector3(real.on_wall(a + Vector2(590, 0), 0).x, top + 0.035, 0.72), 0.01, Color("4a8a9a"))
	real.add(d)
	var cords := MeshInstance3D.new()
	cords.material_override = Kit.solid
	real.root.add_child(cords)
	real.parts["cords"] = cords


# ---------------------------------------------------------------- the light on him (small.gd, Spot)

const BOARDS := 0.0135

static func spot(m: Small.Spot, r: Rect2) -> void:
	var real := Real.of(m, 11.0, BOARDS, _stage)
	var from := m.area.position + Vector2(440, 414) # the middle of the boards
	var feet := m.him + Vector2(0, 62) + m.area.position - from
	var he: Person = real.parts.he
	var to := real.at(feet)
	var went := (to.x - he.position.x) / maxf(0.001, m.get_process_delta_time())
	var still := smoothstep(0.84, 0.92, m.won)
	he.speed = clampf(absf(went), 0.0, 4.0) if still < 0.9 else 0.0
	he.turn(clampf(went * 0.7, -1.2, 1.2) if still < 0.9 else 0.0)
	he.talking = 1.0
	he.position = to + Vector3(0, absf(sin(m.t * 9.0)) * 0.1 * (1.0 - still), 0)
	var aim := real.on_wall(m.light + m.area.position - from, to.z)
	var l: SpotLight3D = real.parts.light
	l.position = aim + real.cam.basis.z * 9.0 + Vector3(0, 1.6, 0)
	l.look_at_from_position(l.position + Real.FAR, aim + Real.FAR, Vector3.UP)
	var glad: float = minf(1.0, m.fuss.joy) if m.fuss else 0.0
	var oh: float = m.fuss.gasp if m.fuss else 0.0
	var on := clampf(0.2 + m.won * 0.8 + glad * 0.3 - oh * 0.5, 0.1, 1.0)
	for i in 26:
		var q: MeshInstance3D = real.parts["lamp%d" % i]
		q.position.y = q.get_meta("y") + (absf(sin(m.t * 11.0 + i * 1.7)) * 0.16 * glad - oh * 0.14)
		q.rotation.z = sin(m.t * 1.1 + i) * 0.05
		q.mesh = real.parts.shades[clampi(int(on * 4.0), 0, 3)]
	var w: Node3D = real.parts.whale
	w.visible = m.whale > 0.0 and m.whale < 1.0
	w.position = Vector3((lerpf(1060.0, -180.0, m.whale) - 440.0) * BOARDS, 0, -0.95)
	w.rotation.z = sin(m.whale * 40.0) * 0.04
	real.put(r, from)


static func _stage(real: Real) -> void:
	real.sun.light_energy = 0.22
	real.parts.env.ambient_light_color = Color("8a6a90")
	real.parts.env.ambient_light_energy = 0.55
	var k := Kit.Mesher.new()
	k.box(Vector3(0, -0.15, -0.2), Vector3(13, 0.3, 3.6), Color("9a6438"), 1).box(Vector3(0, -0.06, 1.62), Vector3(13, 0.12, 0.08), Color("d8a04a")).box(Vector3(0, -1.0, 1.56), Vector3(13, 1.7, 0.1), Color("5a2a30"), 1)
	for i in 15: k.box(Vector3(-5.88 + i * 0.84, -0.42, 1.63), Vector3(0.6, 0.46, 0.04), Color("6e343a")).box(Vector3(-5.88 + i * 0.84, -0.42, 1.655), Vector3(0.44, 0.3, 0.03), Color("5a2a30"))
	for i in 12: k.ball(Vector3(-5.5 + i, 0.0, 1.5), Vector3(0.12, 0.13, 0.1), Color("ffe0a0"), 0, 1.0, 6, 10).box(Vector3(-5.5 + i, 0.06, 1.6), Vector3(0.3, 0.16, 0.03), Color("c08a3a"))
	real.add(k)
	var red := Color("a02440")
	var c := Kit.Mesher.new()
	for i in 40: # in folds
		var x := -6.2 + i * 0.318
		c.cyl(Vector3(x, 0.02, -1.95 + (i % 2) * 0.1), 0.2, 0.17, 6.4, red.darkened(0.12 * (i % 2) + 0.05 * (i % 3)), 0, 0, 10)
	real.add(c)
	var f := Kit.Mesher.new()
	var y := real.on_wall(Vector2(0, -414), 0.6).y
	for i in 13: # the frill along the top, with gold on
		var x := -6.6 + i * 1.1
		f.at(Vector3(x, y + 0.05, 0.6)).ball(Vector3.ZERO, Vector3(0.6, 0.42, 0.18), Color("8a1c38"), 0, 0, 8, 16)
		for j in 8:
			var u := PI + PI * j / 8.0
			f.bar(Vector3(cos(u) * 0.58, sin(u) * 0.4, 0.14), Vector3(cos(u + PI / 8) * 0.58, sin(u + PI / 8) * 0.4, 0.14), 0.035, Color("e8b050"))
		f.at(Vector3(x + 0.55, y - 0.05, 0.75)).bar(Vector3(0, 0.1, 0), Vector3(0, -0.28, 0), 0.03, Color("e8b050"), 0, 0, 6, 0.07)
	real.add(f).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := SpotLight3D.new()
	l.light_color = Color("fff0c8")
	l.light_energy = 1.7
	l.light_specular = 0.0
	l.spot_range = 24.0
	l.spot_angle = 8.0
	l.spot_angle_attenuation = 0.25
	l.spot_attenuation = 0.0
	l.shadow_enabled = true
	real.root.add_child(l)
	real.parts["light"] = l
	real.parts["he"] = real.who("Iggy", Vector3.ZERO, 0)
	var shades := []
	for i in 4: # who's come to see it, with their lights down, and up
		var s := Color("6a4a3a").lerp(Color("ffdca0"), i / 3.0)
		shades.append(Kit.Mesher.new().cyl(Vector3(0, -1.2, 0), 0.03, 0.03, 1.2, Color("3a2430"), 0, 0, 6).cyl(Vector3(0, 0, 0), 0.27, 0.16, 0.36, s, 0, 0.1 + i * 0.28, 14).cyl(Vector3(0, -0.012, 0), 0.28, 0.28, 0.03, s.darkened(0.35), 0, 0.05 + i * 0.1, 14).done())
	real.parts["shades"] = shades
	for i in 26:
		var row := i % 2
		var n := Kit.show(shades[0])
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.root.add_child(n)
		n.position = Vector3(-6.0 + i / 2 * 1.0 + row * 0.5 + sin(i * 5.1) * 0.08, real.on_wall(Vector2(0, 50 + row * 22 + sin(i * 2.3) * 4.0), 2.6 + row * 0.9).y, 2.6 + row * 0.9)
		n.set_meta("y", n.position.y)
		real.parts["lamp%d" % i] = n
	var w := Kit.Mesher.new() # painted on a board, on wheels
	var blue := Color("4a7a9a")
	w.ball(Vector3(-0.1, 1.0, 0), Vector3(1.6, 0.72, 0.1), blue, 0, 0, 10, 24).ball(Vector3(-0.35, 0.74, 0.03), Vector3(1.25, 0.4, 0.1), Color("d8e8ec"), 0, 0, 10, 20)
	w.at(Vector3(1.6, 1.25, 0), Vector3(0, 0, 38)).ball(Vector3.ZERO, Vector3(0.5, 0.2, 0.08), blue).at(Vector3(1.95, 1.7, 0), Vector3(0, 0, 100)).ball(Vector3.ZERO, Vector3(0.42, 0.17, 0.08), blue).at(Vector3(2.1, 1.45, 0), Vector3(0, 0, 10)).ball(Vector3.ZERO, Vector3(0.42, 0.15, 0.08), blue).at()
	w.ball(Vector3(-1.1, 1.1, 0.07), Vector3(0.11, 0.12, 0.06), Color.WHITE).ball(Vector3(-1.13, 1.09, 0.12), Vector3(0.05, 0.06, 0.03), Color("1a1220"))
	for i in 3: w.bar(Vector3(-0.3, 1.68, 0), Vector3(-0.3 + (i - 1) * 0.35, 2.15 - absf(i - 1) * 0.15, 0), 0.04, Color("c8f0f8"), 0, 0.2)
	w.box(Vector3(0, 0.22, 0), Vector3(2.2, 0.12, 0.5), Color("8a5e3c"), 1)
	for x: float in [-0.8, 0.8]: w.bar(Vector3(x, 0.15, 0.26), Vector3(x, 0.15, 0.34), 0.15, Color("2a1a14"), 0, 0, 14).bar(Vector3(x, 0.15, 0.33), Vector3(x, 0.15, 0.36), 0.05, Color("c89a5a"), 0, 0, 8)
	real.add(w, "whale").visible = false


# ---------------------------------------------------------------- pillows, in the quarry (small.gd, Stack)

const CHALK := 0.011

static func stack(m: Small.Stack, r: Rect2) -> void:
	var real := Real.of(m, 9.0, CHALK, _quarry.bind(Vector2(880, 540)))
	var mid := r.get_center()
	var c := r.get_center().x
	var all: Array = [] # where they all are, and how they're tipped
	for i in m.pile.size(): all.append([Vector2(c + m.pile[i], r.end.y - 96.0 - i * Small.Stack.H), 0.0])
	for q: Array in m.tumble: if q[0].y < r.end.y - 66.0: all.append([Vector2(c + q[0].x, q[0].y), q[2], 1.3])
	var hook: Node3D = real.parts.hook
	hook.visible = not m.ended and m.fall < 0.0
	real.parts.trolley.position.x = m.x * CHALK
	if not m.ended:
		var up := r.position.y + 122.0
		var at := Vector2(c + m.x, up if m.fall < 0.0 else lerpf(up, m._top(), clampf(m.fall, 0.0, 1.0)))
		all.append([at, 0.0])
		hook.position = real.on_wall(at - mid, 0.0)
	var have: Array = real.parts.pillows
	while have.size() < all.size():
		have.append(Kit.show(real.parts.one))
		real.root.add_child(have[-1])
	for i in have.size():
		have[i].visible = i < all.size()
		if i < all.size():
			have[i].position = real.on_wall(all[i][0] - mid, all[i][2] if all[i].size() > 2 else 0.0) # the ones that missed go down in front
			have[i].rotation.z = -all[i][1]
	real.put(r, mid)


static func _quarry(real: Real, s: Vector2) -> void:
	real.sun.rotation_degrees = Vector3(-34, -48, 0)
	real.sun.light_color = Color("ffd8b0")
	real.sun.light_energy = 1.0
	real.parts.env.ambient_light_color = Color("8a88c0")
	real.parts.env.ambient_light_energy = 0.75
	_backdrop(real, s, Color("1c2a5a"), Color("d8988c"), -9.0, 0.7)
	var far := Kit.Mesher.new()
	for i in 40: far.ball(real.on_wall(Vector2(fmod(i * 197.0, 860.0) - 430, fmod(i * 71.0, 180.0) - 200), -8.8), Vector3.ONE * (0.02 + 0.012 * (i % 2)), Color("fff4e0"), 0, 1.0, 4, 6)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var floor_ := real.on_wall(Vector2(0, s.y / 2 - 48), 0.0).y
	var k := Kit.Mesher.new()
	k.box(Vector3(0, floor_ - 0.2, 0), Vector3(12, 0.4, 13), Color("c8b8b8"), 9)
	for i in 4: # the way down into it, cut in steps
		for q: float in [-1.0, 1.0]:
			var wide := (300.0 - i * 62.0) * CHALK + 0.6
			var z := -6.5 + i * 1.5
			var top := real.on_wall(Vector2(0, -s.y / 2 + 250.0 + i * 58.0), z + 0.7).y
			var x := q * (s.x / 2 * CHALK + 0.6 - wide / 2)
			k.box(Vector3(x, (floor_ + top) / 2, z), Vector3(wide, top - floor_, 1.7), Color("9a8aa4").lerp(Color("e4d0c4"), i / 3.0), 9)
			k.box(Vector3(x, top + 0.02, z), Vector3(wide + 0.06, 0.07, 1.76), Color("f8f0e4"))
			for j in 5: k.box(Vector3(x + (j - 2) * wide / 5.2, (floor_ + top) / 2 + sin(j * 2.3 + i) * 0.2, z + 0.86), Vector3(0.05, 0.5, 0.03), Color("9a8a94"))
	for i in 14: k.at(Vector3((i % 7 - 3) * 1.55 + sin(i * 3.1) * 0.4, floor_, -1.6 + (i / 7) * 3.2 + sin(i * 1.7) * 0.4), Vector3(i * 20, i * 47, 0)).soft(Vector3(0, 0.08, 0), Vector3(0.4, 0.3, 0.34) * (0.6 + 0.4 * sin(i * 5.0)), 0.08, Color("e8dcd4"), 0, 0, 4, 6)
	k.at()
	var y := real.on_wall(Vector2(0, s.y / 2 - 74), 0.65).y # a good big pallet
	for i in 5: k.box(Vector3(0, y - 0.05, -0.56 + i * 0.28), Vector3(7.4, 0.08, 0.22), Color("d09a60"), 1)
	for i in 3: k.box(Vector3(0, y - 0.16, -0.52 + i * 0.52), Vector3(7.2, 0.14, 0.12), Color("8a5e3c"), 1)
	for q: float in [-1.0, 1.0]: # and what it's coming off
		k.box(Vector3(q * 4.6, 0.5, -0.1), Vector3(0.18, 7.0, 0.18), Color("c89a48"))
	var beam := real.on_wall(Vector2(0, -s.y / 2 + 68), 0.0).y
	k.box(Vector3(0, beam, 0), Vector3(11, 0.14, 0.2), Color("d8a848")).box(Vector3(0, beam + 0.1, 0), Vector3(11, 0.04, 0.32), Color("b0803a")).box(Vector3(0, beam - 0.08, 0), Vector3(11, 0.04, 0.32), Color("b0803a"))
	real.add(k)
	var t := Kit.Mesher.new().soft(Vector3(0, beam - 0.02, 0.1), Vector3(0.62, 0.3, 0.5), 0.05, Color("b0583a"))
	for x: float in [-0.2, 0.2]: t.bar(Vector3(x, beam + 0.1, 0.18), Vector3(x, beam + 0.1, 0.3), 0.1, Color("3a3040"), 0, 0, 10)
	real.add(t, "trolley")
	var h := Kit.Mesher.new().bar(Vector3(0, 0.42, 0), Vector3(0, 0.62, 0), 0.02, Color("3a3040")).ball(Vector3(0, 0.42, 0), Vector3.ONE * 0.05, Color("b8c0c8"))
	for q: float in [-1.0, 1.0]: h.bar(Vector3(0, 0.42, 0), Vector3(q * 0.72, 0.17, 0), 0.022, Color("a87a4a")).box(Vector3(q * 0.72, 0.1, 0), Vector3(0.07, 0.22, 0.2), Color("a87a4a"))
	real.add(h, "hook")
	var w := Small.Stack.W * CHALK
	var p := Kit.Mesher.new().soft(Vector3.ZERO, Vector3(w, Small.Stack.H * CHALK - 0.02, 1.15), 0.24, Color("fbf6ea"), 0, 0, 8, 20)
	for q: float in [-1.0, 1.0]:
		p.bar(Vector3(-w / 2 + 0.2, 0, q * 0.575), Vector3(w / 2 - 0.2, 0, q * 0.575), 0.02, Color("d0a878")).bar(Vector3(q * (w / 2), 0, -0.36), Vector3(q * (w / 2), 0, 0.36), 0.02, Color("d0a878"))
		p.bar(Vector3(q * 0.62, 0.07, 0.56), Vector3(q * 0.36, 0.0, 0.58), 0.012, Color("dccab0")).bar(Vector3(q * 0.7, -0.09, 0.55), Vector3(q * 0.5, -0.07, 0.575), 0.012, Color("dccab0"))
	real.parts["one"] = p.done()
	real.parts["pillows"] = []


# ---------------------------------------------------------------- the counter, at breakfast (works.gd, Rush)

const DINER := 0.008

static func rush(m: Works.Rush, r: Rect2) -> void:
	var real := Real.of(m, 35.0, DINER, _counter)
	var from := m.area.position + Vector2(440, 300)
	var here := {}
	for i in 3:
		if m.seats[i] == null: continue
		var s: Dictionary = m.seats[i]
		var hot: bool = s.left < s.all * 0.3
		var p: Person = real.parts.people.get(s.who)
		if p == null:
			p = real.who(s.who, Vector3.ZERO, 0, "sit")
			if p == null: continue
			real.parts.people[s.who] = p
		here[s.who] = true
		p.visible = true
		var in_ := clampf((s.all - s.left) * 3.0, 0.0, 1.0) # hopping up onto the stool
		p.position = Vector3((m.seat(i).x - from.x) * DINER + (sin(m.t * 40.0) * 0.02 if hot else 0.0), -0.70 - (1.0 - in_) * 0.35, -0.42)
		p.turn(sin(m.t * 0.7 + i * 2.0) * 0.12)
		p.talking = 1.0 if hot else 0.0
	for k: String in real.parts.people: if not here.has(k): real.parts.people[k].visible = false
	for i in 4:
		var n: Node3D = real.parts["food%d" % i]
		n.position = real.at(m.tray(i) - from + Vector2(sin(m.miss * 40.0) * 9.0 * m.miss if i == m.last else 0.0, 0), -0.12)
	real.put(r, from)


static func dish(m: Kit.Mesher, i: int) -> void:
	var white := Color("f8f2e8")
	m.cyl(Vector3.ZERO, 0.2, 0.34, 0.035, white, 0, 0, 22).cyl(Vector3(0, 0.03, 0), 0.24, 0.24, 0.008, Color("e4dcd4"), 0, 0, 20)
	match i:
		0: # pie
			m.cyl(Vector3(0, 0.035, 0), 0.17, 0.23, 0.1, Color("d8904a"), 0, 0, 18).cyl(Vector3(0, 0.13, 0), 0.2, 0.2, 0.016, Color("d8405a"), 0, 0, 18)
			for k in 3:
				m.box(Vector3((k - 1) * 0.12, 0.15, 0), Vector3(0.045, 0.014, 0.4 - absf(k - 1) * 0.08), Color("f0b868")).box(Vector3(0, 0.156, (k - 1) * 0.12), Vector3(0.4 - absf(k - 1) * 0.08, 0.014, 0.045), Color("f0b868"))
			for k in 18: m.ball(Vector3(cos(k * TAU / 18) * 0.22, 0.14, sin(k * TAU / 18) * 0.22), Vector3(0.04, 0.03, 0.04), Color("e8a050"), 0, 0, 4, 7)
		1: # coffee
			m.cyl(Vector3(-0.02, 0.035, 0), 0.12, 0.16, 0.25, Color("4a8a9a"), 0, 0, 18).cyl(Vector3(-0.02, 0.286, 0), 0.142, 0.142, 0.006, Color("5a3420"), 0, 0, 16).cyl(Vector3(-0.02, 0.23, 0), 0.155, 0.162, 0.03, white, 0, 0, 18)
			for k in 5: m.bar(Vector3(0.12, 0.16, 0) + Vector3(sin(k * PI / 5), cos(k * PI / 5), 0) * 0.08, Vector3(0.12, 0.16, 0) + Vector3(sin((k + 1) * PI / 5), cos((k + 1) * PI / 5), 0) * 0.08, 0.022, Color("4a8a9a"))
		2: # eggs
			for q: Array in [[Vector3(-0.09, 0, 0.02), 0.15], [Vector3(0.1, 0, -0.03), 0.14]]:
				m.cyl(q[0] + Vector3(0, 0.038, 0), q[1], q[1] - 0.02, 0.022, Color.WHITE, 0, 0.1, 14).cyl(q[0] + Vector3(0.05, 0.036, 0.07), 0.09, 0.08, 0.02, Color.WHITE, 0, 0.1, 10).ball(q[0] + Vector3(0, 0.062, 0), Vector3(0.062, 0.042, 0.062), Color("ffb820"), 0, 0.15, 6, 12)
		3: # toast
			for k in 2:
				m.at(Vector3(-0.07 + k * 0.12, 0.05 + k * 0.045, 0.02 - k * 0.03), Vector3(0, 12 - k * 30, k * 8)).soft(Vector3.ZERO, Vector3(0.28, 0.05, 0.26), 0.02, Color("a86a38")).box(Vector3(0, 0.02, 0), Vector3(0.23, 0.02, 0.21), Color("ecb878"))
				if k: m.box(Vector3(0.01, 0.036, 0), Vector3(0.085, 0.022, 0.075), Color("fff08a"))
			m.at()


static func _counter(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-50, 34, 0)
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("b8a8b0")
	real.parts.env.ambient_light_energy = 0.7
	real.parts["people"] = {}
	var k := Kit.Mesher.new()
	for i in 16: for j in 9: k.box(Vector3(-4.0 + i * 0.52, -1.05, -4.0 + j * 0.52), Vector3(0.52, 0.1, 0.52), Color("e8dcc8") if (i + j) % 2 else Color("9a3f48"))
	k.box(Vector3(0, 0.6, -3.7), Vector3(9, 3.4, 0.1), Color("3a7a70"), 9).box(Vector3(0, -0.62, -3.62), Vector3(9, 0.8, 0.06), Color("c8505a"), 1).box(Vector3(0, -0.2, -3.6), Vector3(9, 0.06, 0.1), Color("e8e0d0"))
	for x: float in [-2.6, 0.0, 2.6]: k.box(Vector3(x, 0.55, -3.63), Vector3(1.7, 1.0, 0.06), Color("f0e8d8")).box(Vector3(x, 0.55, -3.61), Vector3(1.55, 0.86, 0.06), Color("ffd8a0"), 0, 0.8).box(Vector3(x, 0.55, -3.57), Vector3(0.05, 0.86, 0.05), Color("f0e8d8"))
	# the counter, your side of it, and the shelf for what's ready
	k.box(Vector3(0, -0.04, 0.24), Vector3(9, 0.08, 0.66), Color("f0e8dc")).box(Vector3(0, -0.04, 0.585), Vector3(9, 0.05, 0.03), Color("b8c0c8")).box(Vector3(0, -0.04, -0.105), Vector3(9, 0.05, 0.03), Color("b8c0c8")).box(Vector3(0, -0.55, -0.02), Vector3(9, 0.95, 0.1), Color("c8505a"), 1)
	k.box(Vector3(0, -0.17, 1.9), Vector3(9, 0.1, 2.7), Color("465062")).box(Vector3(0, -0.13, 0.6), Vector3(9, 0.18, 0.06), Color("a83844"))
	for i in 4: # a mat for each of them, and the till
		var q := real.at(Small.WAYS[i][1] * Vector2(150, 62) + Vector2(0, 120), -0.12)
		k.soft(q, Vector3(0.86, 0.02, 0.62), 0.01, Color("8a3040"))
	k.soft(Vector3(2.6, 0.1, 1.5), Vector3(0.9, 0.44, 0.66), 0.05, Color("4a8a80")).box(Vector3(2.6, 0.36, 1.24), Vector3(0.6, 0.24, 0.08), Color("2a3038")).box(Vector3(2.6, 0.36, 1.285), Vector3(0.5, 0.15, 0.01), Color("8af0b0"), 0, 0.8)
	for i in 12: k.box(Vector3(2.3 + (i % 4) * 0.2, 0.33, 1.45 + i / 4 * 0.13), Vector3(0.14, 0.03, 0.09), Color("f0e8dc"))
	real.add(k)
	for i in 3:
		real.prop("stool", Vector3((i - 1) * 2.24, -1.0, -0.42), 0)
		real.prop("booth", Vector3((i - 1) * 2.5, -1.0, -2.9), 0)
	var d := Kit.Mesher.new() # what's always on a counter
	for i in 2:
		var x := -1.12 + i * 2.24
		d.cyl(Vector3(x - 0.12, 0, 0.12), 0.055, 0.045, 0.2, Color("c83040"), 0, 0, 10).cyl(Vector3(x - 0.12, 0.2, 0.12), 0.03, 0.01, 0.08, Color("c83040"), 0, 0, 8).cyl(Vector3(x + 0.04, 0, 0.1), 0.055, 0.045, 0.2, Color("f0c040"), 0, 0, 10).cyl(Vector3(x + 0.04, 0.2, 0.1), 0.03, 0.01, 0.08, Color("f0c040"), 0, 0, 8)
		d.box(Vector3(x + 0.24, 0.09, 0.12), Vector3(0.18, 0.18, 0.12), Color("b8c0c8")).box(Vector3(x + 0.24, 0.19, 0.12), Vector3(0.14, 0.06, 0.05), Color.WHITE)
	real.add(d)
	for i in 4:
		var f := Kit.Mesher.new()
		dish(f, i)
		real.add(f, "food%d" % i).scale = Vector3.ONE * 0.92
