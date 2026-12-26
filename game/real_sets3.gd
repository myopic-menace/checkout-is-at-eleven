class_name RealSets3
## And more of the places the small games happen in (see real_sets.gd): a laundry basket, an orchard, a kitchen, a long way with a lot of plates, a hill, and a wheel.


# ---------------------------------------------------------------- socks, face down (small2.gd, Pairs)

const CLOTH := 0.004

static func pairs(m: Small2.Pairs, r: Rect2) -> void:
	var real := Real.of(m, 64.0, CLOTH, _tub.bind(m))
	var mid := m.area.get_center() + Vector2(0, 10)
	for i in m.cards.size():
		var n: Node3D = real.parts["card%d" % i]
		var c: Array = m.cards[i]
		var at := m._spot(i).get_center()
		var up := 0.0
		var off: bool = m.sly > 0.0 and i in m.swap
		if off: # round each other, on tiptoe
			var from := m._spot(m.swap[1] if i == m.swap[0] else m.swap[0]).get_center()
			var k := smoothstep(0.0, 1.0, 1.0 - m.sly)
			at = from.lerp(at, k) + Vector2(0, sin(k * PI) * (26.0 if i == m.swap[0] else -26.0))
			up = absf(sin(k * 18.0)) * 0.05 + 0.05
		n.position = real.at(at - mid, 0.02) + Vector3(0, up + sin(c[1] * PI) * 0.2, 0)
		n.rotation.z = c[1] * PI + (sin(m.t * 30.0) * 0.06 if off else 0.0)
		(n.get_child(1) as MeshInstance3D).mesh = real.parts.socks[c[0]]
		n.get_child(1).visible = c[1] > 0.05
		n.get_child(2).visible = off
		n.get_child(2).position.x = 0.012 if off and i == m.swap[0] else -0.012
	real.put(r, mid)


static func _tub(real: Real, m: Small2.Pairs) -> void:
	real.sun.rotation_degrees = Vector3(-55, 40, 0)
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("a898b8")
	real.parts.env.ambient_light_energy = 0.7
	var half := real.at(Vector2(424, 206))
	var k := Kit.Mesher.new().box(Vector3(0, -0.08, 0), Vector3(4.2, 0.1, 3.0), Color("4a3448"), 4)
	for i in 14: k.at(Vector3(sin(i * 4.1) * 1.4, -0.03, sin(i * 2.7) * 0.75), Vector3(0, i * 37, 0)).soft(Vector3.ZERO, Vector3(0.5, 0.03, 0.4), 0.012, Color("543c54").lightened(0.03 * (i % 3)))
	k.at()
	for row in 3: # woven, all the way round
		var y := 0.0 + row * 0.07
		var far := row * 0.03
		for q: float in [-1.0, 1.0]:
			for i in 34:
				var lift := 0.012 if (i + row) % 2 else -0.012
				k.soft(Vector3(-2.0 + i * 0.122, y, q * (half.z + 0.05 + far) + lift), Vector3(0.128, 0.075, 0.07), 0.03, Color("c4935a") if (i + row) % 2 else Color("96683a"), 0, 0, 4, 6)
			for i in 20: k.soft(Vector3(q * (half.x + 0.05 + far) + (0.012 if (i + row) % 2 else -0.012), y, -1.15 + i * 0.122), Vector3(0.07, 0.075, 0.128), 0.03, Color("c4935a") if (i + row) % 2 else Color("96683a"), 0, 0, 4, 6)
	for q: float in [-1.0, 1.0]: k.bar(Vector3(-2.1, 0.22, q * (half.z + 0.13)), Vector3(2.1, 0.22, q * (half.z + 0.13)), 0.05, Color("d8a468"), 0, 0, 8).bar(Vector3(q * (half.x + 0.13), 0.22, -1.3), Vector3(q * (half.x + 0.13), 0.22, 1.3), 0.05, Color("d8a468"), 0, 0, 8)
	real.add(k)
	var s := m._spot(0).size * CLOTH
	s.y /= real.sn
	var back := Kit.Mesher.new().soft(Vector3.ZERO, Vector3(s.x, 0.032, s.y), 0.014, Color("7a58a0"), 0, 0, 4, 12) # a square of quilt each, and the other side's plain
	for i in 3: back.box(Vector3(0, 0.0165, (i - 1) * s.y * 0.3), Vector3(s.x * 0.86, 0.006, 0.035), Color("a07cc4"))
	for q: float in [-1.0, 1.0]: back.box(Vector3(q * s.x * 0.26, 0.017, 0), Vector3(0.012, 0.007, s.y * 0.84), Color("5a3e80"))
	back.soft(Vector3(0, -0.012, 0), Vector3(s.x * 0.97, 0.018, s.y * 0.97), 0.006, Color("f4e8d0"), 0, 0.1, 4, 12)
	var mesh := back.done()
	var eyes := Kit.Mesher.new()
	for x: float in [-0.055, 0.055]: eyes.ball(Vector3(x, 0.03, -0.05), Vector3(0.04, 0.03, 0.045), Color.WHITE, 0, 0.3).ball(Vector3(x, 0.052, -0.04), Vector3(0.018, 0.014, 0.02), Color("1a1220"))
	var look := eyes.done()
	var kinds := []
	for i in m.cards.size() / 2: kinds.append(sock(i))
	real.parts["socks"] = kinds
	for i in m.cards.size():
		var n := Node3D.new()
		real.root.add_child(n)
		for one: Mesh in [mesh, kinds[0], look]: n.add_child(Kit.show(one))
		real.parts["card%d" % i] = n


## Lying on the under side, so it's right way up once it's been turned over.
static func sock(n: int) -> Mesh:
	var a := Color.from_hsv(fposmod(n * 0.29 + 0.02, 1.0), 0.62, 0.86)
	var b := Color.from_hsv(fposmod(n * 0.29 + 0.45, 1.0), 0.3, 0.98)
	var m := Kit.Mesher.new()
	m.at(Vector3(0, -0.03, 0), Vector3(0, 0, 180), Vector3(1, 0.55, 1.1))
	var top := Vector3(-0.022, 0, -0.18)
	var heel := Vector3(-0.022, 0, 0.09)
	var toe := Vector3(0.085, 0, 0.15)
	m.bar(top, heel, 0.066, a, 0, 0.12, 12).ball(heel, Vector3.ONE * 0.068, b, 0, 0.12, 7, 12).bar(heel, toe, 0.06, a, 0, 0.12, 12).ball(toe, Vector3.ONE * 0.06, b, 0, 0.12, 7, 12)
	m.bar(top - Vector3(0, 0, 0.03), top + Vector3(0, 0, 0.012), 0.074, b, 0, 0.12, 12)
	for j in 3:
		var z := -0.12 + j * 0.06
		if n % 3 == 0: m.bar(Vector3(-0.022, 0, z), Vector3(-0.022, 0, z + 0.028), 0.0685, b, 0, 0.12, 12)
		elif n % 3 == 1: m.ball(Vector3(-0.045 + (j % 2) * 0.048, 0.058, z + 0.01), Vector3(0.02, 0.016, 0.02), b, 0, 0.12, 5, 8)
		else: m.bar(Vector3(-0.056 + j * 0.034, 0.05 + (0.012 if j == 1 else 0.0), -0.15), Vector3(-0.056 + j * 0.034, 0.05 + (0.012 if j == 1 else 0.0), 0.06), 0.009, b, 0, 0.12, 5)
	return m.done()


# ---------------------------------------------------------------- pears, coming down (small2.gd, Basket)

const ORCHARD := 0.009

static func orchard(m: Small2.Basket, r: Rect2) -> void:
	var real := Real.of(m, 12.0, ORCHARD, _orchard)
	var mid := m.area.get_center()
	var have: Array = real.parts.pears
	var n := 0
	for q: Array in m.down: n = _pear(real, have, n, Vector2(q[0], 178), q[1] + PI / 2, q[3], minf(1.0, q[2] * 3.0), 0.55)
	for q: Array in m.falling: n = _pear(real, have, n, Vector2(q[0], q[1]), q[4], q[3], 1.0, 0.0)
	for i in range(n, have.size()): have[i].visible = false
	var b: Node3D = real.parts.basket
	b.position = real.on_wall(Vector2(m.x, 214.0 + m.bump * 6.0), 0.1)
	b.rotation.z = sin(m.bump * 9.0) * 0.05 * m.bump
	for i in 9: b.get_child(i).visible = i < m.got
	real.parts.top.rotation.z = sin(m.t * 1.3) * 0.004
	real.put(r, mid)


static func _pear(real: Real, have: Array, n: int, at: Vector2, turn: float, bad: bool, big: float, out: float) -> int:
	if n >= have.size():
		var one := Node3D.new()
		real.root.add_child(one)
		one.add_child(Kit.show(real.parts.good))
		var tag := Kit.show(real.parts.bad)
		tag.add_child(Kit.label(Transform3D(Basis(), Vector3(0.05, -0.005, 0.032)), "$9", 0.27, Color("a82a2a")))
		one.add_child(tag)
		have.append(one)
	var p: Node3D = have[n]
	p.visible = true
	p.get_child(0).visible = not bad
	p.get_child(1).visible = bad
	p.position = real.on_wall(at, out)
	p.rotation = Vector3(0, 0 if bad else turn * 0.5, -sin(turn) * 0.4)
	p.scale = Vector3.ONE * maxf(big, 0.01)
	return n + 1


static func _orchard(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-62, 24, 0)
	real.sun.light_color = Color("ffe0b8")
	real.sun.light_energy = 1.1
	real.parts.env.ambient_light_color = Color("98a0c0")
	real.parts.env.ambient_light_energy = 0.7
	RealSets2._backdrop(real, Vector2(880, 540), Color("26406e"), Color("f0b090"), -14.0, 0.75)
	var floor_ := real.on_wall(Vector2(0, 214), 0.1).y - 0.02
	var far := Kit.Mesher.new()
	for i in 11: far.ball(Vector3(-6.0 + i * 1.2, floor_ - 0.1, -12.0 + (i % 2) * 0.8), Vector3(1.3, 2.7 + (i * 37 % 60) * 0.018, 0.6), Color("6a5a80").lightened(0.06 * (i % 3)), 0, 0.05, 10, 18)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new().box(Vector3(0, floor_ - 0.1, -4.0), Vector3(14, 0.2, 14), Color("4c7a3c"), 6)
	for row in 2: # the rest of the orchard, a good way back
		for i in 14:
			var at := Vector3(-6.0 + i * 0.95 + row * 0.45, floor_, -9.2 + row * 1.7 + sin(i * 3.3) * 0.2)
			k.at(at, Vector3.ZERO, Vector3.ONE * (0.5 + row * 0.08))
			at = Vector3.ZERO
			k.cyl(at, 0.1, 0.07, 0.7, Color("5a4030"), 0, 0, 8)
			for j in 5: k.ball(at + Vector3(sin(j * 2.4) * 0.34, 1.0 + (j % 3) * 0.26, cos(j * 2.4) * 0.25), Vector3.ONE * (0.42 - 0.03 * (j % 3)), [Color("3a6048"), Color("446c4c"), Color("345644")][j % 3].lerp(Color("6a6a88"), 0.35 - row * 0.2), 0, 0, 6, 10)
	for i in 40: k.at(Vector3(fmod(i * 1.37, 9.0) - 4.5, floor_, -2.0 + fmod(i * 0.77, 3.4)), Vector3(0, i * 50, 0)); Props.build("tuft", k, {})
	k.at()
	real.add(k)
	var t := Kit.Mesher.new() # and the one it's all coming off
	var y := real.on_wall(Vector2(0, -196), 0.0).y
	t.bar(Vector3(-4.6, y - 0.04, -0.2), Vector3(4.6, y + 0.1, -0.2), 0.12, Color("5a4030"), 0, 0, 8)
	for i in 70: t.ball(Vector3(-4.3 + (i % 35) * 0.253, y - 0.04 + 0.16 * sin(i * 2.9), 0.25 - (i / 35) * 0.7), Vector3(0.27, 0.22, 0.24) * (1.0 - 0.12 * (i % 3)), [Color("2e5a32"), Color("3e6f36"), Color("4a8040"), Color("5c9446")][(i * 7) % 4], 0, 0, 6, 9)
	for i in 9: t.ball(Vector3(-4.0 + i * 1.0, y - 0.26 + 0.05 * sin(i * 2.0), 0.3), Vector3(0.12, 0.15, 0.12), Color("c0cc4a"), 0, 0.1, 6, 9)
	real.add(t, "top")
	var p := Kit.Mesher.new()
	pear(p, 1.0)
	real.parts["good"] = p.done()
	real.parts["bad"] = Kit.Mesher.new().box(Vector3.ZERO, Vector3(0.48, 0.36, 0.05), Color("ffd84a"), 0, 0.15).ball(Vector3(-0.17, 0, 0.026), Vector3(0.04, 0.04, 0.01), Color("2a1c30")).bar(Vector3(-0.17, 0, 0.03), Vector3(-0.3, 0.26, 0.0), 0.012, Color("f4ead6")).done()
	real.parts["pears"] = []
	var b := Node3D.new()
	real.root.add_child(b)
	real.parts["basket"] = b
	for i in 9: # what's in it
		var one := Kit.show(real.parts.good)
		b.add_child(one)
		one.position = Vector3(-0.42 + (i % 5) * 0.21, 0.56 + (i / 5) * 0.12, 0.05 - (i % 2) * 0.12)
		one.rotation.z = sin(i * 2.1) * 0.8
		one.scale = Vector3.ONE * 0.72
	var w := Kit.Mesher.new()
	for row in 4:
		for i in 26:
			var u := i * TAU / 26.0
			var far_ := 0.52 + row * 0.055 + (0.012 if (i + row) % 2 else -0.012)
			w.at(Vector3(cos(u) * far_, 0.07 + row * 0.13, sin(u) * far_ * 0.62), Vector3(0, -rad_to_deg(u) + 90, 0)).soft(Vector3.ZERO, Vector3(0.18, 0.14, 0.06), 0.03, Color("d0a062") if (i + row) % 2 else Color("986a3c"), 0, 0, 4, 6)
	w.at()
	for i in 26:
		var u := i * TAU / 26.0
		var v := (i + 1) * TAU / 26.0
		w.bar(Vector3(cos(u) * 0.76, 0.56, sin(u) * 0.47), Vector3(cos(v) * 0.76, 0.56, sin(v) * 0.47), 0.05, Color("e0b070"), 0, 0, 6)
	w.at(Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.6)).cyl(Vector3.ZERO, 0.46, 0.6, 0.44, Color("6a4628"), 0, 0, 16)
	b.add_child(Kit.show(w.done()))


static func pear(p: Kit.Mesher, k: float) -> void:
	var c := Color("d4dc58")
	p.ball(Vector3(0, -0.09, 0) * k, Vector3(0.24, 0.23, 0.22) * k, c, 0, 0.16, 9, 14).ball(Vector3(0, 0.12, 0) * k, Vector3(0.15, 0.19, 0.145) * k, c, 0, 0.16, 8, 12).ball(Vector3(0.12, -0.1, 0.12) * k, Vector3(0.12, 0.13, 0.11) * k, Color("d8a050"), 0, 0.05, 6, 10)
	p.bar(Vector3(0, 0.28, 0) * k, Vector3(0.04, 0.4, 0) * k, 0.02 * k, Color("5a4030")).at(Vector3(0.13, 0.36, 0) * k, Vector3(0, 0, 14)).ball(Vector3.ZERO, Vector3(0.12, 0.025, 0.06) * k, Color("4a8a3a"), 0, 0, 5, 8).at()


# ---------------------------------------------------------------- in time (small2.gd, Chop)

const KITCHEN := 0.0036

static func kitchen(m: Small2.Chop, r: Rect2) -> void:
	var real := Real.of(m, 26.0, KITCHEN, _kitchen.bind(m.notes.size()))
	var from := m.area.position + Vector2(440, 328) # the middle of the board
	for i in m.notes.size():
		var q: Array = m.notes[i]
		var x: float = -180.0 + (q[0] - m.clock) * 330.0
		var n: Node3D = real.parts["veg%d" % i]
		n.visible = absf(x) < 402.0
		if not n.visible: continue
		n.position = real.at(Vector2(x, 0), 0.0)
		var cut: bool = q[2] == 1
		n.get_child(0).visible = not cut
		n.get_child(1).visible = cut
		n.get_child(0).rotation.z = sin(m.clock * 9.0 + i) * 0.12 - (0.35 if q[2] == -1 else 0.0)
		n.get_child(0).position.y = absf(sin(m.clock * 9.0 + i)) * 0.012 if q[2] == 0 else 0.0
	var z := real.at(Vector2.ZERO).z
	real.parts.knife.position = Vector3(-180.0 * KITCHEN, real.on_wall(Vector2(0, 12.0 - 96.0 + m.knife * 96.0), z).y, z)
	real.parts.knife.rotation = Vector3(0, deg_to_rad(62), 0.0)
	real.parts.knife.rotation_degrees.x = 0.0
	for i in 40: real.parts["bit%d" % i].visible = i < m.good
	real.put(r, from)


static func vegetable(m: Kit.Mesher, i: int, c: Color) -> void:
	var leaf := Color("4a8a3a")
	match i:
		0: # carrot, stood on its shoulder
			m.at(Vector3(-0.02, 0.085, 0), Vector3(0, 0, 0)).bar(Vector3(-0.13, 0, 0), Vector3(0.09, 0, 0), 0.03, c, 0, 0, 12, 0.082).ball(Vector3(0.09, 0, 0), Vector3(0.05, 0.082, 0.082), c, 0, 0, 7, 12).ball(Vector3(-0.13, 0, 0), Vector3.ONE * 0.03, c)
			for k in 3: m.bar(Vector3(0.13, 0.0, 0), Vector3(0.2, 0.05 * (k - 1) + 0.03, 0.03 * (k - 1)), 0.014, leaf, 0, 0, 5, 0.022)
			m.at()
		1: # a green one, with a lid
			for k in 4: m.ball(Vector3(cos(k * PI / 2 + 0.6) * 0.045, 0.1, sin(k * PI / 2 + 0.6) * 0.045), Vector3(0.075, 0.1, 0.075), c, 0, 0, 8, 12)
			m.bar(Vector3(0, 0.18, 0), Vector3(0.02, 0.24, 0), 0.016, leaf)
		2: # tomato
			m.ball(Vector3(0, 0.095, 0), Vector3(0.12, 0.1, 0.115), c, 0, 0.05, 9, 16)
			for k in 5: m.at(Vector3(0, 0.19, 0), Vector3(0, k * 72, -14)).ball(Vector3(0.04, 0, 0), Vector3(0.045, 0.01, 0.016), leaf, 0, 0, 4, 6)
			m.at().bar(Vector3(0, 0.19, 0), Vector3(0.01, 0.23, 0), 0.01, leaf)
		3: # beet
			m.ball(Vector3(0, 0.1, 0), Vector3(0.115, 0.105, 0.11), c, 0, 0.05, 9, 14)
			for k in 3: m.bar(Vector3(0, 0.19, 0), Vector3((k - 1) * 0.06, 0.29, 0), 0.014, Color("a83a6a"), 0, 0, 5).ball(Vector3((k - 1) * 0.065, 0.3, 0), Vector3(0.035, 0.05, 0.014), leaf, 0, 0, 5, 8)
		_: # onion
			m.ball(Vector3(0, 0.095, 0), Vector3(0.12, 0.1, 0.115), c, 0, 0.05, 9, 14).cyl(Vector3(0, 0.17, 0), 0.04, 0.012, 0.08, c.darkened(0.1), 0, 0, 8)
			for k in 6: m.ball(Vector3(cos(k * PI / 3) * 0.085, 0.09, sin(k * PI / 3) * 0.08), Vector3(0.038, 0.09, 0.038), c.darkened(0.06))
	for x: float in [-0.036, 0.036]: m.ball(Vector3(x, 0.125 if i else 0.105, 0.1 if i else 0.076), Vector3(0.026, 0.03, 0.018), Color.WHITE, 0, 0.2, 6, 10).ball(Vector3(x, 0.122 if i else 0.102, 0.116 if i else 0.092), Vector3(0.012, 0.015, 0.01), Color("1a1220"), 0, 0, 5, 8)


static func _kitchen(real: Real, many: int) -> void:
	real.sun.rotation_degrees = Vector3(-54, 32, 0)
	real.sun.light_energy = 0.9
	real.parts.env.ambient_light_color = Color("a8b0b8")
	real.parts.env.ambient_light_energy = 0.65
	real.root.add_child(Kit.lamp(Vector3(-1.2, 1.1, 0.5), Color("ffd098"), 0.7, 3.0))
	var back := real.at(Vector2(0, -92), 0.0).z
	var k := Kit.Mesher.new().box(Vector3(0, -0.09, back + 1.0), Vector3(4, 0.1, 2.0), Color("7a5442"), 1).box(Vector3(0, -0.05, back + 0.03), Vector3(4, 0.06, 0.06), Color("b0845e"))
	k.box(Vector3(0, 0.6, back - 0.08), Vector3(4, 1.6, 0.1), Color("29454e"))
	for i in 8: for j in 17: k.box(Vector3(-1.72 + j * 0.215, 0.07 + i * 0.13, back - 0.03), Vector3(0.205, 0.12, 0.03), Color("4a7a84").lightened(0.05 * ((i * 5 + j * 3) % 4)))
	k.box(Vector3(0.62, 0.5, back + 0.08), Vector3(1.5, 0.03, 0.2), Color("9a6a42"), 1) # a shelf, and what's kept on it
	for i in 6:
		var at := Vector3(0.02 + i * 0.24, 0.515, back + 0.08)
		var c: Color = [Color("e0a040"), Color("8ab858"), Color("c84a3a"), Color("f0e8d0"), Color("7a5a9a"), Color("4a8a9a")][i]
		k.cyl(at, 0.062, 0.062, 0.13, c, 0, 0, 12).cyl(at + Vector3(0, 0.13, 0), 0.066, 0.066, 0.025, Color("e8e0d0"), 0, 0, 12).box(at + Vector3(0, 0.065, 0.062), Vector3(0.06, 0.05, 0.004), Color("fff6e2"))
	k.bar(Vector3(-1.55, 0.72, back + 0.06), Vector3(-0.25, 0.72, back + 0.06), 0.014, Color("b8c0c8"))
	for i in 4: # and what's hanging up
		var at := Vector3(-1.42 + i * 0.36, 0.71, back + 0.09)
		k.bar(at, at - Vector3(0, 0.17, 0), 0.013, Color("3a3440"))
		if i % 2: k.at(at - Vector3(0, 0.23, 0), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.1, 0.09, 0.03, Color("c87a4a"), 0, 0, 16).at()
		else: k.ball(at - Vector3(0, 0.21, 0), Vector3(0.05, 0.055, 0.02), Color("b8c0c8"))
	k.soft(Vector3(0, -0.02, 0.0), Vector3(3.02, 0.045, 0.62), 0.02, Color("d8a468"), 1).soft(Vector3(0, -0.05, 0.0), Vector3(3.0, 0.04, 0.6), 0.02, Color("a87444"))
	real.add(k)
	var steel := Color("c4ced8")
	var f := Kit.Mesher.new().box(Vector3(0, 0.15, 0), Vector3(0.012, 0.3, 0.38), steel, 0, 0.1).box(Vector3(0, 0.012, 0), Vector3(0.006, 0.03, 0.38), Color.WHITE, 0, 0.3).box(Vector3(-0.004, 0.17, 0), Vector3(0.016, 0.03, 0.38), steel.darkened(0.15))
	f.bar(Vector3(0, 0.25, 0.18), Vector3(0, 0.28, 0.5), 0.032, Color("3a2a30"), 0, 0, 8)
	for i in 3: f.ball(Vector3(0, 0.29 + i * 0.008, 0.26 + i * 0.085), Vector3(0.012, 0.012, 0.012), Color("e0c8a0"))
	real.add(f, "knife").scale = Vector3(1, 1, 0.85)
	var whole := []
	var bits := []
	for i in 5:
		var c := Color(Small2.Chop.WHAT[i])
		var one := Kit.Mesher.new()
		vegetable(one, i, c)
		whole.append(one.done())
		var cut := Kit.Mesher.new()
		for j in 4: cut.at(Vector3((j - 1.5) * 0.085, 0.045, sin(j * 2.0) * 0.02), Vector3(0, 0, 62 + j * 7)).cyl(Vector3.ZERO, 0.062, 0.062, 0.02, c, 0, 0.05, 14).cyl(Vector3(0, -0.002, 0), 0.044, 0.044, 0.024, c.lightened(0.35), 0, 0.05, 12)
		bits.append(cut.done())
	for i in many:
		var n := Node3D.new()
		real.root.add_child(n)
		n.add_child(Kit.show(whole[i % 5]))
		n.add_child(Kit.show(bits[i % 5]))
		n.get_child(0).scale = Vector3.ONE * 1.12
		real.parts["veg%d" % i] = n
	var at := real.at(Vector2(290, 150), -0.04)
	real.add(Kit.Mesher.new().cyl(Vector3.ZERO, 0.17, 0.33, 0.2, Color("3a8a8a"), 0, 0, 22).cyl(Vector3(0, 0.19, 0), 0.345, 0.345, 0.025, Color("7ac0b8"), 0, 0, 22).cyl(Vector3(0, 0.2, 0), 0.3, 0.3, 0.018, Color("1e4a4c"), 0, 0, 20)).position = at
	for i in 40:
		var one := Kit.show(Kit.Mesher.new().cyl(Vector3.ZERO, 0.045, 0.045, 0.018, Color(Small2.Chop.WHAT[i % 5]), 0, 0.05, 10).done() if i < 5 else (real.parts["bit%d" % (i % 5)] as MeshInstance3D).mesh)
		real.root.add_child(one)
		one.position = at + Vector3(sin(i * 2.4) * (0.06 + 0.17 * fmod(i * 0.37, 1.0)), 0.225 + i * 0.0042, cos(i * 2.4) * (0.06 + 0.17 * fmod(i * 0.37, 1.0)))
		one.rotation = Vector3(sin(i * 1.7) * 0.6, i, cos(i * 2.9) * 0.6)
		real.parts["bit%d" % i] = one


# ---------------------------------------------------------------- too many plates (small2.gd, Balance)

const HALL := 0.0108

static func plates(m: Small2.Balance, r: Rect2) -> void:
	var town: bool = m.o.get("where", "") == "town"
	var n: int = m.o.get("n", 9)
	var real := Real.of(m, 10.0, HALL, (_long_diner if town else _long_way_up).bind(m, n))
	var from := m.area.position + Vector2(440, 440)
	var by := 1500.0 * m.gone * HALL
	if town: real.parts.near.position.x = -fposmod(by, 440.0 * HALL)
	else:
		real.parts.near.position.x = -fposmod(by, 320.0 * HALL)
		real.parts.far.position.x = -fposmod(by * 0.45, 9.0)
		real.parts.planet.position.x = lerpf(3.4, 2.1, m.gone)
	var you: Person = real.parts.you
	you.speed = 1.5 if m.ouch <= 0.0 and not m.ended else 0.0
	you.pose = "aloft" if m.ouch <= 0.0 else "cower"
	you.rotation.z = m.lean * 0.12
	var top := Vector2.ZERO
	for i in n: # the higher it is, the further it's gone
		var q := Vector2(m.lean * i * i * 2.6, -159.0 - i * minf(23.0, 178.0 / (n - 1)))
		if m.ouch > 0.0: q = Vector2((i - n / 2.0) * 70, -6 - absf(sin(m.ouch * 9.0 + i)) * 40.0 * m.ouch)
		var p: Node3D = real.parts["plate%d" % i]
		p.position = real.on_wall(q, 0.0 if m.ouch <= 0.0 else 0.5)
		p.rotation.z = -m.lean * i * 0.05 + (sin(m.ouch * 14.0 + i) * 0.3 if m.ouch > 0.0 else 0.0)
		if i == n - 1:
			p.get_child(1).visible = not (m.perch >= 1.0 and m.ouch <= 0.0) or m.o.has("tea") # it's had what was on there
			top = Vector2(m.lean * i * i * 2.6, -159.0 - i * minf(23.0, 178.0 / (n - 1)) - 9)
	var b: Node3D = real.parts.guest
	b.visible = m.perch > 0.0
	if b.visible:
		var busy := m.perch < 1.0 or m.ouch > 0.0
		if m.ouch > 0.0: top += Vector2(0, -34 - absf(sin(m.ouch * 7.0)) * 14.0) # it's had to get up again
		b.position = real.on_wall(top.lerp(top + Vector2(-330, -40), pow(1.0 - m.perch, 2.0)), 0.05)
		if town: for i in 2: b.get_child(i + 1).rotation.x = (1.0 if i else -1.0) * (sin(m.clock * 16.0) * 0.8 if busy else 1.2)
		else: b.rotation.z = sin(m.clock * 5.0) * 0.2 if busy else 0.0
	real.put(r, from)


static func _carrying(real: Real, m: Small2.Balance, n: int) -> void:
	var you := real.who("You", Vector3.ZERO, 62, "aloft")
	you.scale = Vector3.ONE * 0.9
	real.parts["you"] = you
	var big := 0.62 if not m.o.has("tea") else 0.42
	var white := Color("fff8ec")
	var plate := Kit.Mesher.new().cyl(Vector3(0, -0.05, 0), big * 0.55, big, 0.07, white, 0, 0.06, 22).cyl(Vector3(0, 0.018, 0), big * 0.96, big * 0.96, 0.012, Color("d85a6a") if not m.o.has("tea") else Color("3a62b8"), 0, 0, 22).cyl(Vector3(0, 0.022, 0), big * 0.88, big * 0.88, 0.012, white, 0, 0.06, 22).done()
	var on := []
	if m.o.has("tea"):
		var c := Kit.Mesher.new().cyl(Vector3(0, 0.03, 0), 0.12, 0.2, 0.16, Color("e4ecf8"), 0, 0, 14).cyl(Vector3(0, 0.1, 0), 0.172, 0.184, 0.03, Color("3a62b8"), 0, 0, 14).cyl(Vector3(0, 0.187, 0), 0.175, 0.175, 0.008, Color("a8683a"), 0, 0, 14)
		for i in 4: c.bar(Vector3(0.18, 0.11, 0) + Vector3(sin(i * PI / 4), cos(i * PI / 4), 0) * 0.06, Vector3(0.18, 0.11, 0) + Vector3(sin((i + 1) * PI / 4), cos((i + 1) * PI / 4), 0) * 0.06, 0.02, Color("e4ecf8"))
		on = [c.done()]
	else:
		var a := Kit.Mesher.new() # eggs, pancakes, and something with a leaf on it
		for x: float in [-0.2, 0.16]: a.cyl(Vector3(x, 0.03, 0.05), 0.19, 0.17, 0.025, Color.WHITE, 0, 0.1, 12).ball(Vector3(x, 0.07, 0.07), Vector3(0.08, 0.06, 0.08), Color("ffb428"), 0, 0.15)
		var b := Kit.Mesher.new()
		for i in 3: b.cyl(Vector3(0.02 * i, 0.03 + i * 0.045, 0), 0.26, 0.26, 0.04, Color("d89850"), 0, 0, 16)
		b.box(Vector3(0.03, 0.18, 0.02), Vector3(0.1, 0.05, 0.1), Color("fff08a"))
		var c := Kit.Mesher.new().ball(Vector3(-0.14, 0.09, 0.03), Vector3(0.16, 0.1, 0.13), Color("c86a3a")).ball(Vector3(0.16, 0.08, 0.05), Vector3(0.12, 0.08, 0.11), Color("e87a5a"))
		for i in 4: c.ball(Vector3(0.02 + i * 0.05, 0.06, 0.18), Vector3.ONE * 0.04, Color("6aa84a"))
		on = [a.done(), b.done(), c.done()]
	for i in n:
		var p := Node3D.new()
		real.root.add_child(p)
		p.add_child(Kit.show(plate))
		p.add_child(Kit.show(on[i % on.size()]))
		real.parts["plate%d" % i] = p


static func _long_diner(real: Real, m: Small2.Balance, n: int) -> void:
	real.sun.rotation_degrees = Vector3(-46, 34, 0)
	real.sun.light_energy = 0.9
	real.parts.env.ambient_light_color = Color("b0a8a8")
	real.parts.env.ambient_light_energy = 0.7
	var u := 220.0 * HALL # it's the same again after two windows
	var k := Kit.Mesher.new()
	for i in 42: for j in 10: k.box(Vector3(-8.0 + i * u / 5.0 + u / 10.0, -0.05, -2.6 + j * 0.6), Vector3(u / 5.0, 0.1, 0.6), Color("ece2d0") if (i + j) % 2 else Color("9a4048"))
	k.box(Vector3(0, 2.4, -3.0), Vector3(24, 5.2, 0.1), Color("3a7a70"), 9).box(Vector3(0, 0.5, -2.93), Vector3(24, 1.0, 0.06), Color("c8505a"), 1).box(Vector3(0, 1.03, -2.9), Vector3(24, 0.07, 0.1), Color("e8e0d0"))
	for i in 9:
		var x := -9.0 + i * u
		k.box(Vector3(x, 2.35, -2.93), Vector3(1.5, 1.4, 0.06), Color("f0e8d8")).box(Vector3(x, 2.35, -2.91), Vector3(1.3, 1.2, 0.06), Color("ffd498"), 0, 0.75).box(Vector3(x, 2.35, -2.87), Vector3(0.06, 1.2, 0.05), Color("f0e8d8"))
		k.at(Vector3(x, 0, -1.8))
		Props.build("booth", k, {})
		k.at(Vector3(x + u / 2, 0, -2.2))
		Props.build("stool" if i % 2 else "plant", k, {})
		k.at()
	k.lights = []
	real.add(k, "near")
	_carrying(real, m, n)
	real.parts["guest"] = pigeon(real)


## Somebody to come down for a sit.
static func pigeon(real: Real, big := 1.0) -> Node3D:
	var b := Node3D.new()
	real.root.add_child(b)
	b.scale = Vector3.ONE * big
	var gray := Color("8a96b8")
	b.add_child(Kit.show(Kit.Mesher.new().at(Vector3(0, 0.16, 0), Vector3(0, 0, 12)).ball(Vector3.ZERO, Vector3(0.2, 0.13, 0.12), gray, 0, 0, 8, 12).ball(Vector3(-0.22, -0.03, 0), Vector3(0.12, 0.03, 0.07), gray.darkened(0.25)).at().ball(Vector3(0.15, 0.31, 0), Vector3(0.09, 0.09, 0.08), gray.lightened(0.05)).ball(Vector3(0.11, 0.22, 0), Vector3(0.09, 0.05, 0.085), Color("5a9a8a")).bar(Vector3(0.22, 0.3, 0), Vector3(0.3, 0.28, 0), 0.025, Color("ffb440"), 0, 0, 6, 0.005).ball(Vector3(0.18, 0.33, 0.07), Vector3.ONE * 0.018, Color("1a1220")).bar(Vector3(0.02, 0.06, 0.04), Vector3(0.03, 0, 0.04), 0.012, Color("e07a5a")).bar(Vector3(0.02, 0.06, -0.04), Vector3(0.03, 0, -0.04), 0.012, Color("e07a5a")).done()))
	for q: float in [-1.0, 1.0]:
		var w := Kit.show(Kit.Mesher.new().ball(Vector3(-0.04, 0, q * 0.13), Vector3(0.14, 0.02, 0.15), gray.darkened(0.2)).done())
		b.add_child(w)
		w.position = Vector3(0, 0.22, q * 0.06)
	return b


static func _long_way_up(real: Real, m: Small2.Balance, n: int) -> void:
	real.sun.rotation_degrees = Vector3(-30, 60, 0)
	real.sun.light_color = Color("ffe0c8")
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("8088c8")
	real.parts.env.ambient_light_energy = 0.7
	RealSets2._backdrop(real, Vector2(880, 940), Color("0a0c26"), Color("38245a"), -14.0, 0.6)
	var s := Kit.Mesher.new()
	for i in 130: s.ball(Vector3(-5.5 + fposmod(sin(i / 2 * 12.99) * 437.5, 9.0) + (i % 2) * 9.0, -1.8 + fposmod(sin(i / 2 * 78.23) * 437.5, 6.4), -13.5), Vector3.ONE * (0.014 + 0.01 * (i / 2 % 3)), [Color("fff4d8"), Color("c8d4ff"), Color("ffd8e8")][i / 2 % 3], 0, 0.8, 4, 6)
	real.add(s, "far").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := Kit.Mesher.new() # somewhere with a good view
	for i in 8: p.cyl(Vector3(0, -0.84 + i * 0.21, 0), 0.84 * sin(acos(clampf(-1.0 + i * 0.25, -1, 1))) + 0.01, 0.84 * sin(acos(clampf(-0.75 + i * 0.25, -1, 1))) + 0.01, 0.21, [Color("d88a5a"), Color("a8584a"), Color("f0b880"), Color("c87850")][i % 4], 0, 0.12, 26)
	for i in 40:
		var a := i * TAU / 40.0
		var b := (i + 1) * TAU / 40.0
		for q: Array in [[1.2, "f0d8b0"], [1.36, "b89080"]]: p.bar(Vector3(cos(a) * q[0], sin(a) * q[0] * 0.18, sin(a) * q[0]), Vector3(cos(b) * q[0], sin(b) * q[0] * 0.18, sin(b) * q[0]), 0.035, Color(q[1]), 0, 0.2, 5)
	var planet := real.add(p, "planet")
	planet.position = Vector3(3.2, 1.75, -9.0)
	planet.rotation_degrees = Vector3(8, 0, -14)
	var u := 80.0 * HALL
	var k := Kit.Mesher.new()
	for i in 26:
		var x := -9.0 + i * u
		k.box(Vector3(x, -0.07, 0), Vector3(u - 0.03, 0.14, 2.6), Color("6a7694") if i % 4 else Color("7a86a6")).box(Vector3(x, -0.09, 1.31), Vector3(u, 0.2, 0.05), Color("a8b4cc"))
		for z: float in [-1.1, 0.0, 1.1]: k.ball(Vector3(x - u / 2 + 0.08, 0.0, z), Vector3(0.035, 0.02, 0.035), Color("b8c4dc"), 0, 0, 4, 8)
		if i % 4 == 0: k.bar(Vector3(x, 0, -1.2), Vector3(x, 0.95, -1.2), 0.035, Color("b8c4dc")).ball(Vector3(x, 1.0, -1.2), Vector3.ONE * 0.09, Color("8af0e0"), 0, 1.1)
	k.box(Vector3(0, -0.6, 0.2), Vector3(26, 0.9, 1.8), Color("3a4258"), 0)
	for y: float in [0.5, 0.88]: k.bar(Vector3(-12, y, -1.2), Vector3(14, y, -1.2), 0.02, Color("98a4c0"))
	real.add(k, "near")
	_carrying(real, m, n)
	var g := Node3D.new() # a star, with its eyes shut
	real.root.add_child(g)
	real.parts["guest"] = g
	var q := Kit.Mesher.new().at(Vector3(0, 0.22, 0))
	RealSets2.star(q, 0.28, 0.1, Color("ffd870"), 0.95)
	for x: float in [-0.055, 0.055]: for i in 3: q.box(Vector3(x + (i - 1) * 0.024, 0.0 + absf(i - 1) * 0.012, 0.1), Vector3(0.026, 0.016, 0.016), Color("6a4a20"))
	g.add_child(Kit.show(q.done()))


# ---------------------------------------------------------------- down the hill (small.gd, Sled)

const SNOW := 0.0125

static func hill(m: Small.Sled, r: Rect2) -> void:
	var real := Real.of(m, 58.0, SNOW, _hill)
	var mid := r.get_center()
	real.parts.ground.position.z = real.at(Vector2(0, -fposmod(m.gone * 40.0, 720.0))).z
	var have: Dictionary = real.parts.things
	for i in m.things.size():
		var q: Array = m.things[i]
		var at := Vector2(q[1] * 330.0, m._down(q[0]) - mid.y)
		var show: bool = absf(at.y) < 380.0 and not (q[3] and q[2] == 0)
		if not have.has(i):
			if not show: continue
			have[i] = Kit.show(real.parts.kinds[q[2]])
			real.root.add_child(have[i])
			have[i].rotation.y = sin(i * 2.7) * 0.25
		have[i].visible = show
		if not show: continue
		have[i].position = real.at(at)
		if q[2] == 0:
			have[i].position.y = 0.12 + sin(m.t * 5.0 + q[0]) * 0.05
			have[i].rotation = Vector3(-0.5, sin(m.t * 2.0 + i) * 0.25, 0)
			have[i].scale = Vector3.ONE * 1.25
		elif q[2] == 3: have[i].position.x += sin(m.t * 50.0 + q[0]) * 0.02
	for i in 60: # where you've been
		var g: Node3D = real.parts["track%d" % i]
		g.visible = i > 0 and i < m._been.size()
		if not g.visible: continue
		var a := real.at(Vector2(m._been[i - 1].x * 330.0, m._down(m._been[i - 1].y) - mid.y), 0.012)
		var b := real.at(Vector2(m._been[i].x * 330.0, m._down(m._been[i].y) - mid.y), 0.012)
		g.position = a
		g.rotation.y = atan2(b.x - a.x, b.z - a.z)
		g.scale.z = a.distance_to(b) + 0.02
	var s: Node3D = real.parts.sled
	s.position = real.at(Vector2(m.x * 330.0, m._down(m.gone) - mid.y), 0.05) + (Vector3(sin(m.t * 61.0), 0, cos(m.t * 53.0)) * 0.07 if m.hurt > 0.45 else Vector3.ZERO)
	s.rotation = Vector3(0.0, m.lean * 0.5 + (sin(m.t * 30.0) * 0.25 if m.hurt > 0.0 else 0.0), -m.lean * 0.22)
	for i in 5: real.parts["scarf%d" % i].position = Vector3(0.05 + m.lean * i * -0.05 + sin(m.t * 14.0 - i) * i * 0.016, 0.72 + sin(m.t * 11.0 - i) * 0.02, -0.12 - i * 0.12)
	real.put(r, mid)


static func _snowy(k: Kit.Mesher, at: Vector3, big: float, i: int) -> void:
	k.at(at, Vector3(0, i * 40, 0), Vector3.ONE * big)
	k.cyl(Vector3.ZERO, 0.09, 0.07, 0.3, Color("6a4630"), 0, 0, 7)
	for j in 4: k.cyl(Vector3(0, 0.22 + j * 0.28, 0), 0.52 - j * 0.11, 0.08 - j * 0.02, 0.42, Color("2a5a48").lightened(0.05 * j), 0, 0, 9).cyl(Vector3(0.02, 0.37 + j * 0.28, 0), 0.4 - j * 0.085, 0.03, 0.3, Color("f0f4ff"), 0, 0.08, 9)
	k.at()


static func _hill(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-38, 52, 0)
	real.sun.light_color = Color("fff0dc")
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("a0acec")
	real.parts.env.ambient_light_energy = 0.72
	var every := real.at(Vector2(0, 720)).z # it's the same again after this
	var k := Kit.Mesher.new().box(Vector3(0, -0.1, 0), Vector3(14, 0.2, every * 3.2), Color("e4eaf8"))
	for lap in 3:
		for i in 30: # folds in the linen
			var z := (i / 30.0 + lap - 1.0) * every
			k.at(Vector3(sin(i * 2.7) * 4.0, -0.07, z), Vector3(0, sin(i * 1.9) * 16.0, 0)).ball(Vector3.ZERO, Vector3(2.2 + sin(i * 3.1), 0.16, 0.24), Color("f2f5fd"), 0, 0, 6, 18).at()
		for i in 7: k.bar(Vector3(-5.6 + i * 1.87, 0.004, (lap - 1.0) * every), Vector3(-5.6 + i * 1.87, 0.004, lap * every), 0.012, Color("c8d0ec"), 0, 0, 4) # and a seam
		for i in 7:
			for q: float in [-1.0, 1.0]: _snowy(k, Vector3(q * (5.0 - 0.1 * (i % 2)), 0, ((i + (0.45 if q > 0.0 else 0.0)) / 7.0 + lap - 1.0) * every), 0.82, i)
	real.add(k, "ground")
	var mitten := Kit.Mesher.new()
	var red := Color("e0404a")
	mitten.soft(Vector3(0, 0.3, 0), Vector3(0.44, 0.5, 0.24), 0.19, red, 0, 0.2, 7, 14).at(Vector3(0.25, 0.27, 0), Vector3(0, 0, -34)).ball(Vector3.ZERO, Vector3(0.1, 0.19, 0.1), red, 0, 0.2).at().soft(Vector3(0, 0.03, 0), Vector3(0.48, 0.17, 0.29), 0.06, Color("fff4e4"), 0, 0.15).box(Vector3(-0.08, 0.36, 0.115), Vector3(0.05, 0.26, 0.02), Color("ff9098"), 0, 0.2)
	var tree := Kit.Mesher.new()
	_snowy(tree, Vector3.ZERO, 1.0, 2)
	var pillow := Kit.Mesher.new().soft(Vector3(0, 0.16, 0), Vector3(0.94, 0.32, 0.58), 0.16, Color("f4e2c8"), 0, 0, 8, 18) # minding its own business
	for q: float in [-1.0, 1.0]: pillow.bar(Vector3(q * 0.1, 0.24, 0.255), Vector3(q * 0.22, 0.24, 0.25), 0.014, Color("6a5a70")).ball(Vector3(q * 0.44, 0.16, 0.24), Vector3.ONE * 0.05, Color("c8a878")).ball(Vector3(q * 0.44, 0.16, -0.24), Vector3.ONE * 0.05, Color("c8a878"))
	var clock := Kit.Mesher.new()
	var brass := Color("e0a84a")
	clock.bar(Vector3(0, 0.36, -0.09), Vector3(0, 0.36, 0.09), 0.3, brass, 0, 0, 20).bar(Vector3(0, 0.36, 0.09), Vector3(0, 0.36, 0.1), 0.24, Color("fff4dc"), 0, 0.2, 20).bar(Vector3(0, 0.36, 0.105), Vector3(0, 0.53, 0.105), 0.016, Color("1a1220")).bar(Vector3(0, 0.36, 0.105), Vector3(0.11, 0.45, 0.105), 0.016, Color("1a1220"))
	for q: float in [-1.0, 1.0]: clock.ball(Vector3(q * 0.2, 0.69, 0), Vector3(0.13, 0.1, 0.1), brass).bar(Vector3(q * 0.14, 0.12, 0), Vector3(q * 0.23, 0.0, 0), 0.03, Color("7a5420"))
	real.parts["kinds"] = [mitten.done(), tree.done(), pillow.done(), clock.done()]
	real.parts["things"] = {}
	var groove := Kit.Mesher.new()
	for q: float in [-0.14, 0.14]: groove.box(Vector3(q, 0, 0.5), Vector3(0.07, 0.01, 1.0), Color("b4bee4"))
	var gm := groove.done()
	for i in 60:
		var g := Kit.show(gm)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.root.add_child(g)
		real.parts["track%d" % i] = g
	var s := Node3D.new() # you, on a tea tray, going away from yourself
	real.root.add_child(s)
	real.parts["sled"] = s
	s.add_child(Kit.show(Kit.Mesher.new().soft(Vector3(0, 0.0, 0.08), Vector3(0.72, 0.05, 1.06), 0.025, Color("8a3040")).soft(Vector3(0, 0.03, 0.08), Vector3(0.76, 0.05, 1.1), 0.025, Color("d8505a")).soft(Vector3(0, 0.05, 0.08), Vector3(0.64, 0.03, 0.98), 0.012, Color("a83a4a")).done()))
	var you := real.who("You", Vector3.ZERO, 0, "ground")
	you.reparent(s, false)
	you.position = Vector3(0, 0.04, -0.12)
	for i in 5:
		var f := Kit.show(Kit.Mesher.new().soft(Vector3.ZERO, Vector3(0.12, 0.05, 0.16), 0.02, Color("f0b848")).done())
		s.add_child(f)
		real.parts["scarf%d" % i] = f
	s.add_child(Kit.show(Kit.Mesher.new().cyl(Vector3(0, 0.66, -0.08), 0.12, 0.11, 0.08, Color("f0b848"), 0, 0, 12).done()))


# ---------------------------------------------------------------- the wheel (small.gd, Wheel)

const STUDIO := 0.0085

static func wheel(m: Small.Wheel, r: Rect2) -> void:
	var n: int = m.o.prizes.size()
	var real := Real.of(m, 8.0, STUDIO, _studio.bind(n))
	var mid := m.area.get_center() + Vector2(0, -4)
	var w: Node3D = real.parts.wheel
	w.rotation.z = -m.turn
	for i in n:
		real.parts["part%d" % i].mesh = real.parts["on%d" % i] if i == m.at else real.parts["off%d" % i]
		real.parts["pin%d" % i].mesh = real.parts.lit if (i + int(m.t * 6.0)) % 2 or m.ended and int(m.t * 8.0) % 2 else real.parts.dark
	var flick := fposmod(-m.turn, TAU / n) / (TAU / n) # it catches on every pin
	real.parts.tip.rotation.z = -0.32 * (1.0 - flick) * minf(1.0, m.pace)
	for i in 14: real.parts["bulb%d" % i].mesh = real.parts.lit if (i + int(m.t * 3.0)) % 2 else real.parts.dark
	var glad := absf(sin(m.t * 8.0)) * 0.1 if m.braked and not m.ended else 0.0
	real.parts.host.position.y = real.parts.floor + glad
	real.parts.host.rotation.y = 0.35 + sin(m.t * 1.7) * 0.12
	var b: Person = real.parts.burt
	b.pose = "cheer" if m.ended else "panic" if m.braked else "stand"
	b.turn(-0.55 if not m.ended else 0.0)
	real.put(r, mid)


static func _wedge(k: Kit.Mesher, a: float, b: float, far: float, c: Color, glow: float) -> void:
	for i in 6:
		var u := lerpf(a, b, i / 6.0)
		var v := lerpf(a, b, (i + 1) / 6.0)
		k.tri(Vector3.ZERO, Vector3(cos(u), -sin(u), 0) * far, Vector3(cos(v), -sin(v), 0) * far, Vector3.BACK, Vector3.BACK, Vector3.BACK, c, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))


static func _studio(real: Real, n: int) -> void:
	real.sun.rotation_degrees = Vector3(-34, 26, 0)
	real.sun.light_energy = 0.8
	real.parts.env.ambient_light_color = Color("c088b8")
	real.parts.env.ambient_light_energy = 0.65
	var floor_ := real.on_wall(Vector2(0, 208), 0.6).y
	real.parts["floor"] = floor_
	var k := Kit.Mesher.new()
	for i in 24: # the curtain, and it sparkles
		var x := -4.4 + i * 0.38
		k.cyl(Vector3(x, floor_, -2.1 + (i % 2) * 0.08), 0.23, 0.21, 4.8, Color("8a2a6a") if i % 2 else Color("a83a78"), 0, 0.05, 10)
	for i in 46: k.ball(Vector3(-4.2 + fmod(i * 1.93, 8.4), floor_ + 0.5 + fmod(i * 1.17, 3.7), -1.84), Vector3.ONE * 0.022, Color("ffd8f0"), 0, 1.0, 4, 6)
	k.box(Vector3(0, floor_ - 0.1, 0), Vector3(10, 0.2, 5), Color("6a2a5a")).cyl(Vector3(0, floor_, -0.55), 2.3, 2.3, 0.12, Color("e0a040"), 0, 0, 36).cyl(Vector3(0, floor_ + 0.12, -0.55), 2.15, 2.15, 0.02, Color("5a2050"), 0, 0, 36)
	for i in 12: k.box(Vector3(-4.6 + i * 0.84, floor_ + 0.004, 0.9), Vector3(0.42, 0.012, 3.0), Color("8a3a74"))
	for q: float in [-1.0, 1.0]: k.bar(Vector3(q * 1.0, floor_ + 0.1, -0.5), Vector3(0, 0, -0.35), 0.09, Color("e0b058"), 0, 0, 8)
	real.add(k)
	var w := Node3D.new()
	real.root.add_child(w)
	w.scale = Vector3.ONE * 0.92
	real.parts["wheel"] = w
	var far := 190.0 * STUDIO
	var rim := Kit.Mesher.new().at(Vector3(0, 0, -0.14), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 1.77, 1.77, 0.12, Color("3a1430"), 0, 0, 44).at()
	for i in 44: rim.bar(Vector3(cos(i * TAU / 44), sin(i * TAU / 44), 0) * 1.72, Vector3(cos((i + 1) * TAU / 44), sin((i + 1) * TAU / 44), 0) * 1.72, 0.075, Color("e8b050"), 0, 0.05, 6)
	for i in n: rim.bar(Vector3(0, 0, 0.012), Vector3(sin(i * TAU / n), cos(i * TAU / n), 0) * far + Vector3(0, 0, 0.012), 0.016, Color("ffe0a0"), 0, 0.1, 4)
	rim.ball(Vector3(0, 0, 0.0), Vector3(0.29, 0.29, 0.16), Color("e0a040")).ball(Vector3(0, 0, 0.07), Vector3(0.18, 0.18, 0.14), Color("ffe0a0"), 0, 0.2)
	w.add_child(Kit.show(rim.done()))
	real.parts["lit"] = Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.065, Color("fff0a0"), 0, 1.6, 6, 10).done()
	real.parts["dark"] = Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.065, Color("b0762a"), 0, 0.1, 6, 10).done()
	for i in n:
		var a := -PI / 2 + i * TAU / n
		for q: Array in [["on", 0.95, 0.4], ["off", 0.6, 0.0]]:
			var s := Kit.Mesher.new()
			_wedge(s, a, a + TAU / n, far, Color.from_hsv(float(i) / n, 0.68, q[1]), q[2])
			real.parts["%s%d" % [q[0], i]] = s.done()
		var part := Kit.show(real.parts["off%d" % i])
		w.add_child(part)
		real.parts["part%d" % i] = part
		var pin := Kit.show(real.parts.dark)
		w.add_child(pin)
		pin.position = Vector3(cos(a), -sin(a), 0) * 1.72 + Vector3(0, 0, 0.08)
		real.parts["pin%d" % i] = pin
	var tip := real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.13, 0.13, 0.08), Color("2a1430")).bar(Vector3(0, 0, 0.04), Vector3(0, -0.38, 0.04), 0.1, Color.WHITE, 0, 0.3, 8, 0.015), "tip")
	tip.position = Vector3(0, 1.64, 0.16)
	for i in 14: # up both sides
		var b := Kit.show(real.parts.dark)
		real.root.add_child(b)
		b.scale = Vector3.ONE * 1.6
		b.position = Vector3((-1.0 if i < 7 else 1.0) * 3.45, floor_ + 0.5 + (i % 7) * 0.56, -1.4)
		real.parts["bulb%d" % i] = b
	real.parts["host"] = real.prop("d_host", Vector3((118 - 440) * STUDIO, floor_, 0.6), 20)
	real.parts["burt"] = real.who("Burt", Vector3((762 - 440) * STUDIO, floor_, 0.6), -30)
