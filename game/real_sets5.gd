class_name RealSets5
## And more (see real_sets.gd): a kitchen after dark, a pair of doors, a back parlor, three people who all know why, and a quiz.


## A flat piece with three corners, to be seen from either side.
static func flat(k: Kit.Mesher, a: Vector3, b: Vector3, c: Vector3, up: Vector3, col: Color, glow := 0.0) -> Kit.Mesher:
	for q: Array in [[a, b], [b, a]]: k.tri(q[0], q[1], c, up, up, up, col, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))
	return k


## A row of whoever's come to see, along the front. `foot` is where their middles go, in dots from the middle of the picture.
static func crowd(real: Real, kind: String, n: int, foot: Vector2, wide: float, out: float, big: float) -> void:
	real.parts["crowd"] = n
	for i in n:
		var c := Kit.Mesher.new()
		match kind:
			"cactus":
				var green := Color("3a7458").lightened(0.07 * (i % 3))
				c.cyl(Vector3(0, -1.2, 0), 0.24, 0.24, 1.5, green, 0, 0, 10).ball(Vector3(0, 0.3, 0), Vector3(0.24, 0.24, 0.24), green, 0, 0, 7, 10)
				for q: float in [-1.0, 1.0]: c.bar(Vector3(0, -0.2 + q * 0.08, 0), Vector3(q * 0.42, -0.2 + q * 0.08, 0), 0.1, green, 0, 0, 7).bar(Vector3(q * 0.42, -0.22 + q * 0.08, 0), Vector3(q * 0.44, 0.1 + q * 0.08, 0), 0.1, green, 0, 0, 7).ball(Vector3(q * 0.44, 0.1 + q * 0.08, 0), Vector3.ONE * 0.1, green, 0, 0, 5, 8)
				for k in 5: c.bar(Vector3(-0.12 + k * 0.06, -0.9, 0.235), Vector3(-0.12 + k * 0.06, 0.24, 0.2), 0.012, Color("a8d8b8"), 0, 0, 4)
				if i % 4 == 1: c.ball(Vector3(0.06, 0.55, 0.02), Vector3(0.12, 0.08, 0.12), Color("ff8ab0"), 0, 0.2, 5, 8)
			"lamps":
				c.bar(Vector3(0, -1.2, 0), Vector3(0, 0.2, 0), 0.05, Color("6a4a3a")).cyl(Vector3(0, 0.05, 0), 0.4, 0.22, 0.46, [Color("ffe0a0"), Color("ffc890"), Color("ffe8c8")][i % 3], 0, 0.75, 14)
			_:
				var hair := Color(["c0bab4", "4a3438", "6a4632", "c87838", "3a2a36", "e0d4c4", "8a5a46"][(i * 3) % 7])
				var top := Color(["7a5a90", "4a7a90", "905a6a", "6a7a50"][i % 4])
				c.ball(Vector3(0, -0.52, 0), Vector3(0.44, 0.38, 0.28), top, 0, 0, 7, 12).box(Vector3(0, -1.0, 0), Vector3(0.8, 0.9, 0.44), top).ball(Vector3.ZERO, Vector3(0.24, 0.26, 0.25), hair, 0, 0, 8, 12)
				match i % 4:
					0: c.ball(Vector3(0, 0.28, 0), Vector3.ONE * 0.13, hair, 0, 0, 6, 10)
					1: for q: float in [-1.0, 1.0]: c.ball(Vector3(q * 0.24, 0, 0), Vector3.ONE * 0.11, hair, 0, 0, 6, 8)
					2: c.cyl(Vector3(0, 0.12, 0), 0.38, 0.38, 0.04, hair.darkened(0.5), 0, 0, 14).cyl(Vector3(0, 0.14, 0), 0.22, 0.2, 0.26, hair.darkened(0.5), 0, 0, 12)
		var node := real.add(c, "seat%d" % i)
		node.scale = Vector3.ONE * big
		node.position = real.on_wall(foot + Vector2((i + 0.5) * wide / n - wide / 2 + sin(i * 5.1) * 5.0, 8.0 * sin(i * 2.3)), out + 0.12 * (i % 2))
		node.set_meta("y", node.position.y)


static func hop(real: Real, m: Mini) -> void:
	var glad: float = minf(1.0, m.fuss.joy) if m.fuss else 0.0
	var oh: float = m.fuss.gasp if m.fuss else 0.0
	for i in int(real.parts.crowd):
		var n: Node3D = real.parts["seat%d" % i]
		n.position.y = n.get_meta("y") + (absf(sin(m.t * 11.0 + i * 1.7)) * 15.0 * glad - oh * 12.0) * real.unit
		n.rotation.z = sin(m.t * 1.1 + i) * 0.04


# ---------------------------------------------------------------- something hot, late (works2.gd, Cocoa)

const MUG := 0.0046

static func cocoa(m: Works2.Cocoa, r: Rect2) -> void:
	var real := Real.of(m, 7.0, MUG, _late_kitchen)
	var who: String = Works2.Cocoa.WHO[m.turn % Works2.Cocoa.WHO.size()]
	for q: String in Works2.Cocoa.WHO:
		if q != who and not real.parts.has(q): continue
		if not real.parts.has(q):
			var one := real.who(q, Vector3.ZERO, 12)
			if one: one.position = real.on_wall(Vector2(-330, -118), -0.5) - Vector3(0, 1.45 * one.tall, 0)
			real.parts[q] = one
		if real.parts[q]:
			real.parts[q].visible = q == who
			real.parts[q].talking = 1.0 if m.part == 2 and m.said.length() > 6 else 0.0
			real.parts[q].pose = "hold" if m.part == 2 else "stand"
	var h := minf(m.full, 1.0) * 300.0
	real.parts.full.scale.y = maxf(0.001, h * MUG)
	real.parts.full.visible = h > 2.0
	var top: Vector3 = real.on_wall(Vector2(-90, 140.0 - h))
	real.parts.froth.visible = h > 6.0
	real.parts.froth.position = top
	real.parts.froth.rotation.y = m.t * 0.5
	var from := real.on_wall(Vector2(-91, -200), 0.0)
	RealSets2.between(real.parts.stream, from, top if m.pour else from)
	real.parts.pot.rotation.z = 0.42 if m.pour else 0.05
	for i in 4: real.parts["top%d" % i].rotation.y = m.t * 0.5 + i if m.part == 1 else i * 1.0
	real.put(r, r.get_center())


static func _late_kitchen(real: Real) -> void:
	real.sun.light_color = Color("ffd8a8")
	real.sun.light_energy = 0.8
	real.parts.env.ambient_light_color = Color("a08cb0")
	real.parts.env.ambient_light_energy = 0.7
	var k := Kit.Mesher.new().box(Vector3(0, 0, -1.6), Vector3(5, 3, 0.05), Color("3a5a6a"), 9)
	for i in 16: for j in 3: k.soft(Vector3(-2.2 + i * 0.29, -0.55 + j * 0.29, -1.56), Vector3(0.27, 0.27, 0.04), 0.02, Color("6a94a0").darkened(0.1 * ((i + j) % 2)))
	k.box(Vector3(0.75, 0.55, -1.55), Vector3(0.92, 0.8, 0.05), Color("e8dcc8")).box(Vector3(0.75, 0.55, -1.53), Vector3(0.8, 0.68, 0.05), Color("1a2450"), 0, 0.5).box(Vector3(0.75, 0.55, -1.5), Vector3(0.04, 0.7, 0.03), Color("e8dcc8")).ball(Vector3(0.98, 0.7, -1.5), Vector3(0.09, 0.09, 0.02), Color("fff4d0"), 0, 1.0, 8, 12)
	for i in 9: k.ball(Vector3(0.42 + i * 0.083, 0.3 + fmod(i * 0.37, 0.5), -1.5), Vector3.ONE * 0.008, Color("fff4d0"), 0, 1.0, 4, 5)
	k.box(Vector3(-0.55, 0.42, -1.4), Vector3(1.0, 0.04, 0.3), Color("9a6a48"), 1) # a shelf, with the others on it
	for i in 5: k.cyl(Vector3(-0.92 + i * 0.19, 0.44, -1.38), 0.06, 0.065, 0.13, [Color("e8a0a8"), Color("f0d080"), Color("90c8b8"), Color("c8a8e0"), Color("f0e8d8")][i], 0, 0, 12)
	var low := real.on_wall(Vector2(0, 152), 0.0).y
	k.box(Vector3(0, low - 0.3, 0.05), Vector3(5, 0.6, 2.2), Color("a8704a"), 1).box(Vector3(0, low - 0.04, 1.17), Vector3(5, 0.09, 0.05), Color("d89a68"))
	real.add(k)
	real.root.add_child(Kit.lamp(Vector3(-1.4, 1.0, 0.4), Color("ffc880"), 0.9, 3.0))
	var mug := Kit.Mesher.new() # it's been cut away at the front, so you can see how you're doing
	var x := -90.0 * MUG
	var y0 := real.on_wall(Vector2(0, 140), 0.0).y
	var tall := 312.0 * MUG
	var cream := Color("f0e4d0")
	for i in 14:
		var a := PI + i * PI / 14.0
		var b := a + PI / 14.0
		for q: Array in [[0.415, 1.0, Color("6a5450")], [0.47, -1.0, cream]]:
			var pa := Vector3(x + cos(a) * q[0], y0, sin(a) * q[0])
			var pb := Vector3(x + cos(b) * q[0], y0, sin(b) * q[0])
			var up := Vector3(0, tall, 0)
			if q[1] > 0.0: mug.quad(pa, pa + up, pb + up, pb, q[2])
			else: mug.quad(pb, pb + up, pa + up, pa, q[2])
		mug.bar(Vector3(x + cos(a) * 0.443, y0 + tall, sin(a) * 0.443), Vector3(x + cos(b) * 0.443, y0 + tall, sin(b) * 0.443), 0.036, cream.lightened(0.3), 0, 0.05, 8)
	for q: float in [-1.0, 1.0]: mug.bar(Vector3(x + q * 0.443, y0 - 0.02, 0), Vector3(x + q * 0.443, y0 + tall, 0), 0.034, cream.lightened(0.2), 0, 0.05, 10)
	mug.cyl(Vector3(x, y0 - 0.07, 0), 0.44, 0.48, 0.07, cream, 0, 0, 26)
	for i in 10:
		var a := -PI / 2 + i * PI / 10.0
		var b := a + PI / 10.0
		mug.bar(Vector3(x + 0.47 + cos(a) * 0.3, y0 + 0.68 + sin(a) * 0.34, 0), Vector3(x + 0.47 + cos(b) * 0.3, y0 + 0.68 + sin(b) * 0.34, 0), 0.055, cream, 0, 0, 10)
	real.add(mug)
	real.add(Kit.Mesher.new().cyl(Vector3.ZERO, 0.405, 0.405, 1.0, Color("8a5236"), 0, 0.1, 26), "full").position = Vector3(x, y0, 0)
	var f := Kit.Mesher.new().cyl(Vector3(0, -0.02, 0), 0.405, 0.405, 0.03, Color("b8805c"), 0, 0.12, 26)
	for i in 14: f.ball(Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * sqrt(i / 14.0) * 0.36 + Vector3(0, 0.012, 0), Vector3(0.045, 0.02, 0.045), Color("d8a880"), 0, 0.15, 5, 8)
	real.add(f, "froth")
	real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 0.045, Color("8a5236"), 0, 0.12, 10), "stream")
	var p := Kit.Mesher.new().cyl(Vector3(0.38, -0.22, 0), 0.24, 0.2, 0.42, Color("d8485a"), 0, 0, 18).cyl(Vector3(0.38, 0.2, 0), 0.215, 0.2, 0.03, Color("ff8a90"), 0, 0, 18).bar(Vector3(0.24, -0.02, 0), Vector3(0.02, 0.1, 0), 0.075, Color("d8485a"), 0, 0, 9, 0.045).ball(Vector3(0.38, 0.26, 0), Vector3.ONE * 0.04, Color("2a1c22"))
	for i in 6: p.bar(Vector3(0.6 + sin(i * PI / 6) * 0.15, 0.13 - i * 0.05, 0), Vector3(0.6 + sin((i + 1) * PI / 6) * 0.15, 0.08 - i * 0.05, 0), 0.03, Color("2a1c22"))
	real.add(p, "pot").position = real.on_wall(Vector2(-93, -202), 0.0)
	var c := Kit.Mesher.new() # what everybody measures by, down the side
	var at := func(px: float, up: float) -> Vector3: return real.on_wall(Vector2(px, 140.0 - 300.0 * up), 0.44)
	var d: Vector3 = at.call(-152, 0.86) - Vector3(0, 0.09, 0)
	c.ball(d, Vector3(0.065, 0.05, 0.03), Color("ffd23a"), 0, 0.2, 7, 10).ball(d + Vector3(0.04, 0.06, 0.01), Vector3.ONE * 0.036, Color("ffd23a"), 0, 0.2, 7, 10).box(d + Vector3(0.09, 0.055, 0.01), Vector3(0.04, 0.018, 0.02), Color("f0803a"), 0, 0.2).ball(d + Vector3(0.05, 0.068, 0.045), Vector3.ONE * 0.007, Color("2a1c22"), 0, 0, 4, 6)
	for q: float in [-0.02, 0.025]: c.bar(d + Vector3(q, 0.05, 0), d + Vector3(q, 0.09, 0), 0.012, Color("ffd23a"), 0, 0.2, 5)
	d = at.call(-32, 0.7) - Vector3(0, 0.06, 0)
	for i in 7: c.ball(d + Vector3(cos(i * TAU / 7), sin(i * TAU / 7), 0) * 0.045, Vector3(0.025, 0.025, 0.012), Color.WHITE, 0, 0.25, 5, 8)
	c.ball(d, Vector3(0.027, 0.027, 0.02), Color("ffd23a"), 0, 0.25, 6, 8)
	d = at.call(-150, 0.54) + Vector3(0, 0.06, 0)
	c.ball(d, Vector3(0.062, 0.055, 0.03), Color("b8a8d8"), 0, 0.15, 7, 10)
	for q: float in [-1.0, 1.0]: flat(c, d + Vector3(q * 0.055 - 0.022, 0.03, 0.01), d + Vector3(q * 0.055 + 0.022, 0.03, 0.01), d + Vector3(q * 0.055, 0.09, 0.01), Vector3.BACK, Color("b8a8d8")).ball(d + Vector3(q * 0.022, 0.008, 0.028), Vector3.ONE * 0.009, Color("2a1c22"), 0, 0, 4, 6)
	d = at.call(-2, 0.4)
	for i in 4: c.bar(d - Vector3(i * 0.055, 0.03 * (i % 2), 0), d - Vector3((i + 1) * 0.055, 0.03 * ((i + 1) % 2), 0), 0.01, Color("4a3438"), 0, 0, 4)
	real.add(c)
	for i in 4: # what goes on it
		var q := Kit.Mesher.new()
		match i:
			0: for j in 5: q.soft(Vector3(cos(j * 2.4) * 0.07 * float(j > 0), 0.02 + 0.05 * (j % 2), sin(j * 2.4) * 0.07 * float(j > 0)), Vector3(0.09, 0.08, 0.09), 0.025, Color("fff4f0"), 0, 0.15)
			1:
				q.cyl(Vector3(0, -0.08, 0), 0.06, 0.06, 0.15, Color("d8783a"), 0, 0.1, 12).cyl(Vector3(0, 0.07, 0), 0.062, 0.05, 0.04, Color("d8dce4"), 0, 0.1, 12)
				for j in 3: q.bar(Vector3(0.1 + j * 0.02, -0.08, -0.03 + j * 0.03), Vector3(0.12 + j * 0.02, 0.1, -0.03 + j * 0.03), 0.014, Color("a85a2a"), 0, 0, 7)
			2:
				for j in 10:
					var a := j * TAU / 10.0
					flat(q, Vector3(0, 0.1, 0), Vector3(cos(a), 0, sin(a)) * 0.15, Vector3(cos(a + TAU / 10), 0, sin(a + TAU / 10)) * 0.15, Vector3.UP, [Color("f07ab0"), Color("ffd8e8")][j % 2], 0.2)
				q.bar(Vector3(0, -0.12, 0), Vector3(0, 0.12, 0), 0.008, Color("d8b080"), 0, 0, 5)
			_: q.cyl(Vector3(0, -0.02, 0), 0.13, 0.13, 0.02, Color("f0e4d0"), 0, 0.05, 18).cyl(Vector3(0, 0, 0), 0.05, 0.05, 0.008, Color("d8c8b0"), 0, 0, 14)
		var n := real.add(q, "top%d" % i)
		n.position = real.on_wall(Vector2(266, 10) + Small.WAYS[i][1] * Vector2(108, 100), 0.3)
		n.rotation.x = 0.3


# ---------------------------------------------------------------- a pair of doors, and somebody behind them (works2.gd, Arrivals)

const DOORS := 0.0112

static func doors(m: Works2.Arrivals, r: Rect2) -> void:
	var real := Real.of(m, 6.0, DOORS, _hall)
	if real.parts.get("odd", -1) != m.odd: # it's somebody else
		real.parts["odd"] = m.odd
		if real.parts.has("who"): real.parts.who.queue_free()
		var l := {"skin": "4a2c44", "hair": "382038", "top": "3a2036", "legs": "3a2036", "shoes": "301a2c", "hair_style": ["bun", "afro", "long", "spike", "curlers", "short"][m.odd % 6]}
		if m.odd / 5 % 3 == 2: l["belly"] = 1.0
		var p := Person.make("Somebody", l)
		real.root.add_child(p)
		p.turn(0.0, true)
		p.scale = Vector3.ONE * (0.84 + m.odd % 5 * 0.03)
		p.position = real.on_wall(Vector2(302, 160), -0.9)
		real.parts["who"] = p
	real.parts.dog.visible = "and dog" in m.name_ or m.odd % 7 == 0
	real.parts.dog.get_child(0).rotation.z = sin(m.t * 14.0) * 0.4
	for i in 2: real.parts["door%d" % i].rotation.y = (1.0 if i else -1.0) * -m.open * 1.9
	hop(real, m)
	real.put(r, r.get_center())


static func _hall(real: Real) -> void:
	real.sun.light_energy = 0.55
	real.parts.env.ambient_light_color = Color("a880a8")
	real.parts.env.ambient_light_energy = 0.66
	var low := real.on_wall(Vector2(0, 160), 0.0).y
	var x := 302.0 * DOORS
	var k := Kit.Mesher.new()
	k.box(Vector3((x - 1.0 - 6.0) / 2, 0, 0), Vector3(x - 1.0 + 6.0, 6, 0.1), Color("6a3a62"), 9).box(Vector3(x + 1.0 + 1.0, 0, 0), Vector3(2.0, 6, 0.1), Color("6a3a62"), 9).box(Vector3(x, low + 1.96 + 1.5, 0), Vector3(2.02, 3.0, 0.1), Color("6a3a62"), 9)
	for i in 9: # gilt, and a lot of it
		var at := -5.2 + i * 1.05
		if absf(at - x) < 1.1: continue
		k.box(Vector3(at, 0, 0.07), Vector3(0.07, 6, 0.04), Color("d8a850"))
		if i > 0 and i % 2 == 0 and at < 1.8: k.bar(Vector3(at + 0.5, low + 1.35, 0.06), Vector3(at + 0.5, low + 1.35, 0.2), 0.025, Color("d8a850")).cyl(Vector3(at + 0.5, low + 1.35, 0.2), 0.05, 0.09, 0.2, Color("ffe8b0"), 0, 1.1, 10)
	k.box(Vector3(0, low + 0.3, 0.08), Vector3(20, 0.05, 0.06), Color("d8a850"))
	k.box(Vector3(0, low - 0.1, 0.8), Vector3(20, 0.2, 2.4), Color("8a3048"), 4)
	for q: float in [-1.0, 1.0]: k.box(Vector3(x + q * 1.06, low + 0.98, 0.06), Vector3(0.12, 1.98, 0.16), Color("d8a850"))
	k.box(Vector3(x, low + 1.99, 0.06), Vector3(2.3, 0.14, 0.2), Color("d8a850")).ball(Vector3(x, low + 2.12, 0.1), Vector3(0.3, 0.12, 0.1), Color("ffd878"), 0, 0, 7, 12)
	k.box(Vector3(x, low + 1.35, -1.7), Vector3(3.4, 2.7, 0.05), Color("ffdc98"), 0, 0.95).box(Vector3(x, low - 0.02, -0.9), Vector3(3.4, 0.1, 1.7), Color("c89060"), 4)
	real.add(k)
	real.root.add_child(Kit.lamp(Vector3(x, low + 1.2, 0.8), Color("ffd890"), 0.9, 3.0))
	for i in 2:
		var d := Kit.Mesher.new() # hung at the side
		var q := 1.0 if i == 0 else -1.0
		var wood := Color("8a4438")
		for y: float in [0.14, 1.86]: d.box(Vector3(q * 0.5, y, 0), Vector3(1.0, 0.26, 0.07), wood)
		for j: float in [0.06, 0.94]: d.box(Vector3(q * j, 1.0, 0), Vector3(0.12, 1.94, 0.07), wood)
		d.box(Vector3(q * 0.5, 0.62, 0), Vector3(0.9, 0.7, 0.05), wood.darkened(0.15)).box(Vector3(q * 0.5, 1.0, 0), Vector3(0.9, 0.08, 0.07), wood).ball(Vector3(q * 0.92, 0.95, 0.07), Vector3.ONE * 0.05, Color("ffe08a"), 0, 0.2, 6, 10)
		real.add(d, "door%d" % i).position = Vector3(x - q * 1.0, low, 0.0)
	var dog := Kit.Mesher.new().ball(Vector3(0, 0.22, 0), Vector3(0.2, 0.13, 0.12), Color("3a2036"), 0, 0, 7, 12).ball(Vector3(-0.2, 0.38, 0.02), Vector3(0.11, 0.11, 0.1), Color("3a2036"), 0, 0, 7, 12).ball(Vector3(-0.29, 0.35, 0.03), Vector3(0.07, 0.05, 0.05), Color("3a2036"))
	for q: float in [-0.12, 0.12]: for z: float in [-0.06, 0.06]: dog.bar(Vector3(q, 0, z), Vector3(q, 0.2, z), 0.03, Color("3a2036"))
	var it := real.add(dog, "dog")
	it.position = Vector3(x - 0.62, low, -0.8)
	var tail := Kit.show(Kit.Mesher.new().bar(Vector3.ZERO, Vector3(0.16, 0.14, 0), 0.025, Color("3a2036")).done())
	it.add_child(tail)
	tail.position = Vector3(0.18, 0.26, 0)
	crowd(real, "guests", 15, Vector2(0, 188), 860, 2.4, 0.78)


# ---------------------------------------------------------------- a back parlor (works2.gd, Moved)

const PARLOR := 0.006

static func parlor(m: Works2.Moved, r: Rect2) -> void:
	var real := Real.of(m, 7.0, PARLOR, _back_parlor)
	var mid := r.get_center()
	for i in 15:
		var on := i < m.things.size()
		var s: Node3D = real.parts["shelf%d" % i]
		var n: MeshInstance3D = real.parts["thing%d" % i]
		s.visible = on
		n.visible = on
		if not on: continue
		var c := m.cell(i) - mid
		s.position = real.on_wall(c + Vector2(0, 44), 0.0)
		var th: Array = m.was[i] if m.part == 3 and i == m.odd and m.wait < 0.6 and m.at == m.odd else m.things[i]
		var key := "of%d_%d" % [th[0], th[1]]
		if not real.parts.has(key): real.parts[key] = _thing(th[0], Color(Works2.Moved.INKS[th[1]]))
		n.mesh = real.parts[key]
		n.position = real.on_wall(c, 0.12)
		n.rotation.z = PI if th[2] else 0.0
	real.parts.peep.visible = m.part == 2 and fmod(m.t, 4.0) > 0.2
	real.put(r, mid)


## Somebody's thing. It goes from 44 dots over its middle to 44 dots under, whichever way up it is.
static func _thing(what: int, c: Color) -> Mesh:
	var k := Kit.Mesher.new()
	var d := Color("2a1c30")
	var low := -44.0 * PARLOR
	match what:
		0: # a lamp
			k.cyl(Vector3(0, low, 0), 0.12, 0.1, 0.05, Color("c8a878"), 0, 0, 14).bar(Vector3(0, low, 0), Vector3(0, 0.02, 0), 0.022, Color("c8a878")).cyl(Vector3(0, 0, 0), 0.2, 0.12, 0.26, c, 0, 0.4, 16)
		1: # a clock
			k.at(Vector3(0, 0.012, 0), Vector3(90, 0, 0)).cyl(Vector3(0, -0.06, 0), 0.24, 0.24, 0.12, c, 0, 0, 24).cyl(Vector3(0, 0.06, 0), 0.19, 0.19, 0.006, Color("fff8e8"), 0, 0.1, 24).at()
			k.bar(Vector3(0, 0.012, 0.075), Vector3(0, 0.155, 0.075), 0.012, d).bar(Vector3(0, 0.012, 0.075), Vector3(-0.08, 0.07, 0.075), 0.014, d)
			for q: float in [-1.0, 1.0]: k.bar(Vector3(q * 0.13, -0.17, 0), Vector3(q * 0.18, low + 0.02, 0), 0.02, c).ball(Vector3(q * 0.13, 0.23, 0), Vector3(0.07, 0.05, 0.06), c, 0, 0, 6, 10)
		2: # a cat, sort of
			k.ball(Vector3(0, -0.11, 0), Vector3(0.16, 0.16, 0.12), c, 0, 0, 9, 14).ball(Vector3(0, 0.1, 0.02), Vector3(0.12, 0.11, 0.1), c, 0, 0, 9, 14)
			for q: float in [-1.0, 1.0]: k.cyl(Vector3(q * 0.07, 0.16, 0.02), 0.045, 0.004, 0.11, c, 0, 0, 7).ball(Vector3(q * 0.045, 0.12, 0.115), Vector3(0.018, 0.022, 0.012), d, 0, 0, 5, 7).ball(Vector3(q * 0.07, low + 0.03, 0.09), Vector3(0.05, 0.03, 0.06), c)
			k.ball(Vector3(0, 0.085, 0.125), Vector3(0.012, 0.01, 0.01), Color("ff8a9a"), 0, 0.2, 4, 6)
		3: # a plant
			k.cyl(Vector3(0, low, 0), 0.1, 0.15, 0.2, c, 0, 0, 14).cyl(Vector3(0, low + 0.17, 0), 0.165, 0.165, 0.04, c.lightened(0.15), 0, 0, 14)
			for i in 7: k.bar(Vector3(0, -0.06, 0), Vector3(-0.2 + i * 0.067, 0.24 - absf(i - 3) * 0.05, 0.05 * sin(i * 2.0)), 0.034, Color("5aa060").lightened(0.06 * (i % 2)), 0, 0, 6, 0.008)
		4: # a picture, of two hills
			k.box(Vector3(0, 0.006, 0), Vector3(0.5, 0.47, 0.05), c).box(Vector3(0, 0.006, 0.02), Vector3(0.4, 0.36, 0.02), Color("4a70a8"), 0, 0.1).ball(Vector3(0.1, 0.1, 0.03), Vector3(0.04, 0.04, 0.006), Color("fff0c0"), 0, 0.4)
			for q: Array in [[-0.09, 0.06], [0.08, 0.02]]: flat(k, Vector3(q[0] - 0.11, -0.174, 0.034), Vector3(q[0] + 0.11, -0.174, 0.034), Vector3(q[0], q[1], 0.034), Vector3.BACK, Color("b8604a"))
		5: # a kettle
			k.ball(Vector3(-0.01, -0.09, 0), Vector3(0.18, 0.17, 0.15), c, 0, 0, 9, 16).bar(Vector3(0.12, -0.07, 0), Vector3(0.27, 0.1, 0), 0.045, c, 0, 0, 8, 0.028).ball(Vector3(-0.01, 0.09, 0), Vector3.ONE * 0.03, d.lightened(0.3))
			for i in 8: k.bar(Vector3(-0.01 + cos(i * PI / 8) * 0.15, 0.02 + sin(i * PI / 8) * 0.2, 0), Vector3(-0.01 + cos((i + 1) * PI / 8) * 0.15, 0.02 + sin((i + 1) * PI / 8) * 0.2, 0), 0.02, d.lightened(0.3), 0, 0, 6)
		6: # a hat
			k.cyl(Vector3(0, low, 0), 0.25, 0.25, 0.05, c, 0, 0, 20).cyl(Vector3(0, low + 0.04, 0), 0.145, 0.155, 0.42, c, 0, 0, 20).cyl(Vector3(0, low + 0.05, 0), 0.152, 0.152, 0.08, d, 0, 0, 20)
		7: # a boot
			k.cyl(Vector3(-0.04, -0.12, 0), 0.1, 0.11, 0.37, c, 0, 0, 14).cyl(Vector3(-0.04, 0.22, 0), 0.12, 0.12, 0.05, c.lightened(0.2), 0, 0, 14).ball(Vector3(-0.03, -0.15, 0), Vector3(0.11, 0.1, 0.1), c).ball(Vector3(0.1, -0.17, 0), Vector3(0.14, 0.08, 0.09), c, 0, 0, 7, 12).box(Vector3(0.05, low + 0.02, 0), Vector3(0.38, 0.05, 0.18), d)
		8: # a fish, in a bowl
			for q: Array in [[low + 0.03, 0.14], [0.0, 0.24], [0.2, 0.16]]: for i in 20: k.bar(Vector3(cos(i * TAU / 20) * q[1], q[0], sin(i * TAU / 20) * q[1]), Vector3(cos((i + 1) * TAU / 20) * q[1], q[0], sin((i + 1) * TAU / 20) * q[1]), 0.012, Color("c8ecff"), 0, 0.3, 5)
			for i in 10: for q: float in [-1.0, 1.0]: k.bar(Vector3(q * sin(0.55 + i * 0.19) * 0.25, 0.0 - cos(0.55 + i * 0.19) * 0.25, 0), Vector3(q * sin(0.74 + i * 0.19) * 0.25, 0.0 - cos(0.74 + i * 0.19) * 0.25, 0), 0.012, Color("c8ecff"), 0, 0.3, 5)
			k.cyl(Vector3(0, low, 0), 0.13, 0.17, 0.05, Color("e8d0a0"), 0, 0, 14).ball(Vector3(-0.02, -0.03, 0), Vector3(0.09, 0.07, 0.04), c, 0, 0.2, 7, 10)
			flat(k, Vector3(0.05, -0.03, 0.01), Vector3(0.15, -0.1, 0.01), Vector3(0.15, 0.04, 0.01), Vector3.BACK, c).ball(Vector3(-0.07, -0.015, 0.035), Vector3.ONE * 0.014, d, 0, 0, 4, 6)
		9: # some books
			for i in 3: k.at(Vector3(-0.01 + i * 0.015, low + 0.07 + i * 0.135, 0), Vector3(0, [4, -9, 12][i], 0)).box(Vector3.ZERO, Vector3(0.44 - i * 0.05, 0.13, 0.28), [c, Color("fff0d8"), c.darkened(0.3)][i]).box(Vector3(0.012, 0, 0.012), Vector3(0.44 - i * 0.05, 0.09, 0.272), Color("fffaf0"))
			k.at()
		10: # a chair
			for x: float in [-0.13, 0.13]: for z: float in [-0.12, 0.12]: k.box(Vector3(x, low + 0.12, z), Vector3(0.045, 0.24, 0.045), c)
			k.box(Vector3(0, -0.02, 0), Vector3(0.33, 0.06, 0.31), c.lightened(0.1))
			for x: float in [-0.13, 0.13]: k.box(Vector3(x, 0.12, -0.13), Vector3(0.045, 0.28, 0.045), c)
			for i in 2: k.box(Vector3(0, 0.1 + i * 0.12, -0.13), Vector3(0.3, 0.07, 0.03), c.darkened(0.15))
		_: # a duck
			k.ball(Vector3(-0.03, -0.12, 0), Vector3(0.19, 0.145, 0.13), c, 0, 0, 9, 14).ball(Vector3(0.1, 0.09, 0), Vector3(0.11, 0.105, 0.1), c, 0, 0, 9, 14).ball(Vector3(0.22, 0.07, 0), Vector3(0.08, 0.025, 0.05), Color("f0803a"), 0, 0, 5, 8).ball(Vector3(0.13, 0.12, 0.09), Vector3.ONE * 0.017, d, 0, 0, 5, 7).bar(Vector3(-0.17, -0.1, 0), Vector3(-0.27, 0.02, 0), 0.06, c, 0, 0, 7, 0.01).ball(Vector3(-0.05, -0.1, 0.11), Vector3(0.1, 0.06, 0.03), c.darkened(0.12))
	return k.done()


static func _back_parlor(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-40, 28, 0)
	real.sun.light_energy = 0.75
	real.parts.env.ambient_light_color = Color("98a8b0")
	real.parts.env.ambient_light_energy = 0.75
	var k := Kit.Mesher.new().box(Vector3(0, 0, -0.2), Vector3(7, 4, 0.05), Color("3e6068"))
	for i in 16: k.box(Vector3(-2.7 + i * 0.36, 0, -0.17), Vector3(0.18, 4, 0.01), Color("466a72"))
	for i in 15: for j in 7: k.ball(Vector3(-2.52 + i * 0.36, -1.1 + j * 0.36 + (i % 2) * 0.18, -0.165), Vector3(0.028, 0.04, 0.006), Color("8ac0b0"), 0, 0, 5, 8)
	k.box(Vector3(0, -1.28, 0), Vector3(7, 0.16, 0.4), Color("8a5a3c"), 1)
	for q: float in [-1.0, 1.0]: for i in 4: k.cyl(Vector3(q * (2.6 - i * 0.075), -1.4, 0.14 + (i % 2) * 0.05), 0.06, 0.06, 2.9, Color("9a4658") if i % 2 else Color("843a4c"), 0, 0, 9)
	real.add(k)
	var shelf := Kit.Mesher.new().box(Vector3(0, -0.027, 0.1), Vector3(0.79, 0.054, 0.44), Color("b08058"), 1)
	for q: float in [-0.3, 0.3]: shelf.bar(Vector3(q, -0.05, 0.22), Vector3(q, -0.2, -0.16), 0.016, Color("d8a850"), 0, 0, 5)
	var mesh := shelf.done()
	for i in 15:
		var s := Kit.show(mesh)
		real.root.add_child(s)
		real.parts["shelf%d" % i] = s
		var n := MeshInstance3D.new()
		n.material_override = Kit.solid
		real.root.add_child(n)
		real.parts["thing%d" % i] = n
	var e := Kit.Mesher.new() # there is
	for q: float in [-0.036, 0.036]: e.ball(Vector3(q, 0, 0), Vector3(0.024, 0.026, 0.01), Color("ffe8a0"), 0, 1.2, 5, 8)
	real.add(e, "peep").position = real.on_wall(Vector2(417, -158), 0.3)


# ---------------------------------------------------------------- why everybody dreams here (theory.gd)

const COUNTER := 0.0042

static func glass(m: Theory, r: Rect2) -> void:
	var real := Real.of(m, 9.0, COUNTER, _counter)
	var c := Vector2(0, 112)
	var breath := sin(m.t * TAU / 3.4) * (0.016 + 0.03 * clampf(m.rest, 0.0, 1.0)) if m.level > 0.1 else 0.0
	var step := int(clampf(m.level + breath, 0.0, 1.0) * 60.0)
	if not real.parts.has("water%d" % step) and step > 0:
		var u := step / 60.0
		var w := Kit.Mesher.new().cyl(Vector3.ZERO, 0.25, lerpf(0.25, 0.334, u), u * 0.86, Color("5ab8d8"), 0, 0.2, 26).cyl(Vector3(0, u * 0.86, 0), lerpf(0.25, 0.334, u), lerpf(0.25, 0.334, u), 0.012, Color("c8f0ff"), 0, 0.3, 26)
		real.parts["water%d" % step] = w.done()
	real.parts.water.visible = step > 0
	if step > 0: real.parts.water.mesh = real.parts["water%d" % step]
	real.parts.water.rotation.z = sin(m.t * TAU / 3.4 + 0.8) * 0.03 * clampf(m.rest, 0.0, 1.0)
	real.parts.stream.visible = m.pour > 0.05
	var top := real.on_wall(c + Vector2(0, -246), 0.0)
	var low := real.on_wall(c + Vector2(0, -5.0 - 205.0 * step / 60.0), 0.0)
	real.parts.stream.position = low
	real.parts.stream.scale = Vector3(m.pour, top.y - low.y, m.pour)
	for i in 9:
		real.parts["spill%d" % i].visible = m.spilled > 0.0
		real.parts["spill%d" % i].scale = Vector3(1, 1, 0.8) * (0.5 + 0.5 * minf(1.0, m.spilled * 2.0))
	real.parts.pie.scale.y = 1.0 + (0.05 * sin(m.t * TAU / 3.4) if m.rest > 0.0 else 0.0)
	real.put(r, r.get_center())


static func _counter(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-46, 40, 0)
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("98a8b8")
	real.parts.env.ambient_light_energy = 0.75
	var y := real.on_wall(Vector2(0, 112), 0.0).y
	var k := Kit.Mesher.new().box(Vector3(0, y + 1.5, -1.3), Vector3(5, 4, 0.05), Color("d8d4c4"))
	for i in 20: for j in 9: k.soft(Vector3(-2.0 + i * 0.21, y - 0.02 + j * 0.21, -1.27), Vector3(0.2, 0.2, 0.03), 0.015, [Color("4a9088"), Color("58a098"), Color("448680")][(i * 3 + j * 5) % 3])
	k.box(Vector3(0, y - 0.05, 0.1), Vector3(5, 0.1, 2.7), Color("e8e0d0")).box(Vector3(0, y - 0.06, 1.46), Vector3(5, 0.12, 0.05), Color("b8c2d0")).box(Vector3(0, y - 0.6, 1.4), Vector3(5, 1.0, 0.1), Color("b04848"))
	var steel := Color("b8c2d0") # the faucet
	var x := -158.0 * COUNTER
	k.cyl(Vector3(x, y, -0.3), 0.13, 0.1, 0.05, steel, 0, 0, 16).bar(Vector3(x, y, -0.3), Vector3(x, y + 1.18, -0.3), 0.045, steel, 0, 0, 12).bar(Vector3(x, y + 1.18, -0.3), Vector3(0, y + 1.2, 0), 0.045, steel.lightened(0.2), 0, 0, 12).ball(Vector3(x, y + 1.18, -0.3), Vector3.ONE * 0.055, steel).ball(Vector3(0, y + 1.2, 0), Vector3.ONE * 0.05, steel).cyl(Vector3(0, y + 1.04, 0), 0.052, 0.045, 0.16, steel.lightened(0.2), 0, 0, 12)
	k.cyl(Vector3(x, y + 1.22, -0.3), 0.03, 0.03, 0.06, steel, 0, 0, 8)
	for i in 5: k.ball(Vector3(x + cos(i * TAU / 5) * 0.075, y + 1.3, -0.3 + sin(i * TAU / 5) * 0.075), Vector3(0.045, 0.03, 0.045), Color("c83a3a"), 0, 0, 6, 9)
	for i in 3: k.cyl(Vector3(-1.45 + i * 0.2, y, -0.7), 0.085, 0.09, 0.3 - i * 0.05, [Color("e8b050"), Color("c85048"), Color("6a9a70")][i], 0, 0, 14).cyl(Vector3(-1.45 + i * 0.2, y + 0.3 - i * 0.05, -0.7), 0.095, 0.095, 0.03, Color("e8e0d0"), 0, 0, 14)
	k.box(Vector3(1.35, y + 0.2, -0.85), Vector3(0.36, 0.4, 0.26), steel).box(Vector3(1.35, y + 0.2, -0.715), Vector3(0.28, 0.24, 0.02), Color("f8f4ec")).cyl(Vector3(1.0, y, -0.85), 0.05, 0.05, 0.26, Color("d8dce4"), 0, 0, 10)
	real.add(k)
	var g := Kit.Mesher.new() # there's a glass there. You can tell by the edges
	for q: Array in [[0.0, 0.262, 0.02], [0.93, 0.352, 0.012]]: for i in 28: g.bar(Vector3(cos(i * TAU / 28) * q[1], y + q[0], sin(i * TAU / 28) * q[1]), Vector3(cos((i + 1) * TAU / 28) * q[1], y + q[0], sin((i + 1) * TAU / 28) * q[1]), q[2], Color("e8f8ff"), 0, 0.35, 6)
	for q: float in [-1.0, 1.0]: g.bar(Vector3(q * 0.264, y, 0), Vector3(q * 0.352, y + 0.93, 0), 0.012, Color("e8f8ff"), 0, 0.35, 6)
	g.bar(Vector3(-0.2, y + 0.16, 0.24), Vector3(-0.235, y + 0.72, 0.27), 0.01, Color.WHITE, 0, 0.7, 5)
	real.add(g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var w := MeshInstance3D.new()
	w.material_override = Kit.solid
	real.root.add_child(w)
	w.position = Vector3(0, y + 0.015, 0)
	real.parts["water"] = w
	real.add(Kit.Mesher.new().cyl(Vector3.ZERO, 0.035, 0.03, 1.0, Color("b8ecff"), 0, 0.35, 10), "stream")
	for i in 9: real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.12 + (i % 4) * 0.03, 0.015, 0.12 + (i % 3) * 0.03), Color("9ad8ec"), 0, 0.25, 5, 14), "spill%d" % i).position = Vector3(-0.78 + i * 0.2, y + 0.005, 0.35 + (i % 3) * 0.22)
	var p := Kit.Mesher.new().cyl(Vector3.ZERO, 0.19, 0.27, 0.03, Color("f8f4ec"), 0, 0.05, 22) # a slice of pie, looking on
	var tip := Vector3(-0.2, 0, 0.06)
	for q: Array in [[0.03, 0.13, Color("a8283c")], [0.13, 0.17, Color("dc9a50")]]:
		var a := tip + Vector3(0, q[0], 0)
		var b := Vector3(0.18, q[0], 0.15)
		var c := Vector3(0.14, q[0], -0.12)
		var up := Vector3(0, q[1] - q[0], 0)
		p.quad(b, b + up, a + up, a, q[2]).quad(c, c + up, b + up, b, Color("dc9a50"))
		flat(p, a + up, c + up, b + up, Vector3.UP, q[2])
	p.bar(Vector3(0.19, 0.17, 0.16), Vector3(0.14, 0.17, -0.13), 0.035, Color("e8b068"), 0, 0, 8)
	for q: float in [0.0, 0.1]: p.ball(Vector3(-0.02 + q, 0.085, 0.122 + q * 0.23), Vector3.ONE * 0.02, Color.WHITE, 0, 0.3, 6, 8).ball(Vector3(-0.03 + q, 0.087, 0.14 + q * 0.23), Vector3.ONE * 0.01, Color("2a1c22"), 0, 0, 5, 6)
	real.add(p, "pie").position = Vector3(260 * COUNTER, y, 0.15)


const CASE := 0.0045

static func pillow(m: Theory, r: Rect2) -> void:
	var real := Real.of(m, 8.0, CASE, _bedroom)
	var c := Vector2(-94, 0)
	var in_ := clampf(m.level, 0.0, 1.0)
	var fat := in_ * 26.0 + sin(m.t * 1.8) * 3.0
	real.parts.case.scale = Vector3(1, (72.0 + fat) / 72.0, 1.0 + in_ * 0.5)
	var out := 1.0 - in_
	var big := Vector2(60 + 160 * out, (74 + 62 * out) * (1.0 - m.shove * 0.14))
	var it: Node3D = real.parts.pillow
	var on := out > 0.03
	it.visible = on
	var at := real.on_wall(c + Vector2(106 + big.x * 0.8 - m.shove * 16.0, sin(m.t * 2.2) * 2.0), 0.0)
	it.position = at
	it.scale = Vector3(big.x / 100.0, big.y / 100.0, 0.55 + 0.45 * out)
	var shut := m.shove > 0.3
	for i in 2:
		var f: Node3D = real.parts["face%d" % i]
		f.visible = on and out > 0.2 and (i == 1) == shut
		f.position = at + Vector3(0.0, 0.0, 0.22 * it.scale.z + 0.03)
	var you: Person = real.parts.you
	you.position = real.on_wall(c + Vector2(106 + big.x * 1.8 - m.shove * 22.0 + 62.0, 176), -0.12)
	real.put(r, r.get_center())


static func _bedroom(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-38, 46, 0)
	real.sun.light_color = Color("ffe0b0")
	real.sun.light_energy = 0.9
	real.parts.env.ambient_light_color = Color("c0a090")
	real.parts.env.ambient_light_energy = 0.72
	var y := real.on_wall(Vector2(0, 112), 0.0).y
	var k := Kit.Mesher.new().box(Vector3(0, 0.6, -1.3), Vector3(6, 4, 0.05), Color("e0a878"))
	for i in 14: k.box(Vector3(-2.4 + i * 0.36, 0.6, -1.27), Vector3(0.18, 4, 0.01), Color("e8b688"))
	k.box(Vector3(1.0, 0.72, -1.25), Vector3(1.0, 0.8, 0.05), Color("fff4e0")).box(Vector3(1.0, 0.72, -1.22), Vector3(0.88, 0.68, 0.04), Color("a8d8f0"), 0, 0.7).ball(Vector3(1.22, 0.86, -1.19), Vector3(0.1, 0.1, 0.02), Color("fff8d0"), 0, 1.2, 8, 14).box(Vector3(1.0, 0.72, -1.19), Vector3(0.04, 0.7, 0.03), Color("fff4e0"))
	for q: float in [-1.0, 1.0]: for i in 3: k.cyl(Vector3(1.0 + q * (0.62 - i * 0.07), 0.2, -1.15), 0.05, 0.05, 1.0, Color("d86a5a") if i % 2 else Color("c85a50"), 0, 0, 8)
	k.box(Vector3(-1.3, 0.7, -1.25), Vector3(0.36, 0.46, 0.04), Color("8a5a38")).box(Vector3(-1.3, 0.7, -1.235), Vector3(0.28, 0.38, 0.04), Color("8ab090")).ball(Vector3(-1.3, 0.72, -1.21), Vector3(0.09, 0.12, 0.01), Color("f0d8b0"))
	k.soft(Vector3(-0.4, y - 0.12, 0.15), Vector3(2.8, 0.24, 1.5), 0.1, Color("f4ece0")).box(Vector3(-0.4, y - 0.5, 0.15), Vector3(2.7, 0.56, 1.4), Color("5a88a8"), 4) # his table's got a cloth on. It's a bed
	k.box(Vector3(0, y - 1.0, 0), Vector3(7, 0.1, 4), Color("8a5a40"), 1)
	for i in 4: k.soft(Vector3(-1.62 + (i % 2) * 0.04, y + 0.06 + i * 0.13, 0.0), Vector3(0.42, 0.15, 0.4), 0.06, [Color("f8f0e0"), Color("e8c0b0"), Color("c0d8d0"), Color("f0e0b0")][i])
	real.add(k)
	var c := Kit.Mesher.new() # the case, with its mouth open to the right
	var blue := Color("5aa0b8")
	c.soft(Vector3(-0.27, 0, 0), Vector3(1.52, 0.64, 0.42), 0.19, blue, 0, 0, 8, 18)
	for i in 6: c.soft(Vector3(-0.86 + i * 0.24, 0, 0), Vector3(0.07, 0.65, 0.43), 0.03, Color("9ad0e0"))
	for i in 24:
		var a := i * TAU / 24.0
		var b := (i + 1) * TAU / 24.0
		c.bar(Vector3(0.495, sin(a) * 0.33, cos(a) * 0.25), Vector3(0.495, sin(b) * 0.33, cos(b) * 0.25), 0.045, Color("3a7a90"), 0, 0, 8)
	real.add(c, "case").position = real.on_wall(Vector2(-94, 0), 0.0)
	var p := Kit.Mesher.new().soft(Vector3.ZERO, Vector3(0.9, 0.9, 0.44), 0.2, Color("fbf6ea"), 0, 0.05, 9, 18)
	for i in 3: p.bar(Vector3(-0.26 + i * 0.24, 0.26, 0.205), Vector3(-0.2 + i * 0.24, -0.2, 0.215), 0.008, Color("d8ccb4"), 0, 0, 4)
	real.add(p, "pillow")
	for i in 2:
		var f := Kit.Mesher.new()
		var ink := Color("7a6a58")
		for x: float in [-1.0, 1.0]:
			if i: f.bar(Vector3(x * 0.117 - 0.04, 0.05 * 0.7, 0), Vector3(x * 0.117 + 0.04, 0.02, 0), 0.01, ink)
			else: f.ball(Vector3(x * 0.117, 0.03, 0), Vector3(0.026, 0.03, 0.015), ink, 0, 0, 6, 9)
		for j in 6:
			var a := PI * (0.1 + j * 0.8 / 6)
			var b := PI * (0.1 + (j + 1) * 0.8 / 6)
			var up := 1.0 if i else -1.0
			f.bar(Vector3(cos(a) * 0.045, -0.09 + up * sin(a) * 0.035, 0), Vector3(cos(b) * 0.045, -0.09 + up * sin(b) * 0.035, 0), 0.01, ink, 0, 0, 5)
		real.add(f, "face%d" % i)
	real.parts["you"] = real.who("You", Vector3.ZERO, -82, "push")


const CLINIC := 0.0027

static func clinic(m: Theory, r: Rect2, hers: float, mine: float, wide: bool) -> void:
	var real := Real.of(m, 4.0, CLINIC, _clinic)
	for i in 2:
		var p: Person = real.parts["who%d" % i]
		var gone: float = [hers, mine][i]
		var big := i == 1 and wide
		p.position = real.on_wall(Vector2([-238, 238][i] + (sin(m.t * 47.0) * 2.0 if big else 0.0), 62.0 + gone * 26.0 + sin(m.t * 1.6) * 3.0 * gone), 0.0) - Vector3(0, 1.42 * p.tall, 0)
		p.rotation.x = gone * 0.16
		p.rotation.z = (0.12 if i else -0.12) * gone
		for e: Node3D in p._eyes:
			if big: e.scale = Vector3.ONE * 2.0
			elif gone > 0.08: e.scale.y = maxf(0.08, 1.0 - gone * 1.6)
			else: e.scale = Vector3(1, e.scale.y if e.scale.y < 0.9 else 1.0, 1)
		p._mouth.scale = Vector3(1.0 - gone * 0.4, 1.0 + (3.0 + sin(m.t * 2.0)) * clampf((gone - 0.45) * 3.0, 0.0, 1.0), 1)
	real.put(r, r.get_center())


static func _clinic(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-34, 30, 0)
	real.sun.light_energy = 0.8
	real.parts.env.ambient_light_color = Color("a8c0cc")
	real.parts.env.ambient_light_energy = 0.75
	var k := Kit.Mesher.new().box(Vector3(0, 0, -0.7), Vector3(3.4, 2, 0.05), Color("a8c8d0"))
	for i in 12: for j in 5: k.box(Vector3(-1.2 + i * 0.22, -0.62 + j * 0.11, -0.67), Vector3(0.212, 0.102, 0.01), Color("d0e4e8").darkened(0.04 * ((i + j) % 2)))
	k.box(Vector3(0, -0.03, -0.66), Vector3(3.4, 0.025, 0.04), Color("5a90a0"))
	# her needles, on the wall, and a roll of paper going past them
	k.soft(Vector3(0.005, real.on_wall(Vector2(0, -141), -0.6).y, -0.62), Vector3(0.74, 0.34, 0.08), 0.03, Color("5a7480")).box(Vector3(0.005, real.on_wall(Vector2(0, -141), -0.57).y, -0.575), Vector3(0.645, 0.255, 0.01), Color("fbf6e8"), 0, 0.15)
	for i in 4: k.ball(Vector3(0.352, real.on_wall(Vector2(0, -172 + i * 20), -0.56).y, -0.575), Vector3.ONE * 0.012, [Color("ff6a5a"), Color("ffd060"), Color("6ae0c0"), Color("6ab0ff")][i], 0, 0.9, 5, 8)
	k.box(Vector3(0.0, -0.42, -0.45), Vector3(0.5, 0.05, 0.3), Color("e8ecec")).box(Vector3(0.0, -0.62, -0.45), Vector3(0.05, 0.4, 0.05), Color("98a8b0")) # a trolley, with a cup of something on it
	k.cyl(Vector3(-0.12, -0.395, -0.4), 0.032, 0.04, 0.075, Color("d86a5a"), 0, 0, 12).box(Vector3(0.1, -0.385, -0.42), Vector3(0.18, 0.03, 0.14), Color("5a7a9a")).box(Vector3(0.11, -0.36, -0.42), Vector3(0.16, 0.03, 0.13), Color("c89a50"))
	for q: float in [-1.0, 1.0]: k.soft(Vector3(q * 0.645, -0.2, -0.24), Vector3(0.62, 0.8, 0.14), 0.09, Color("6a8a5a") if q > 0.0 else Color("8a6a5a"), 0, 0, 7, 14).soft(Vector3(q * 0.645, 0.17, -0.2), Vector3(0.36, 0.16, 0.12), 0.05, Color("7a9a68") if q > 0.0 else Color("9a7a68"))
	real.add(k)
	for i in 2: real.parts["who%d" % i] = real.who(["Dr. Lindqvist", "You"][i], Vector3.ZERO, [16, -16][i])


# ---------------------------------------------------------------- fingers on buzzers (buzz.gd)

const STUDIO := 0.0066

static func studio(m: Buzz, r: Rect2) -> void:
	var real := Real.of(m, 8.0, STUDIO, _studio.bind(m))
	var on := m.t * (4.0 if m.said == "" else 11.0)
	for i in 3: real.parts["bulbs%d" % i].visible = (i + int(on)) % 3 != 0
	real.parts.face.scale.y = maxf(0.02, clampf(m.shown / 0.14, 0.0, 1.0) if m.at >= 0 and m.hold <= 0.0 else 1.0)
	for i in 2:
		var n: Node3D = real.parts["who%d" % i]
		var glad: bool = m.said != "" and m.good == (i == 0)
		n.position.y = n.get_meta("y") + (absf(sin(m.t * 10.0)) * 0.06 if glad and m.hold > 0.0 else 0.0)
		if n is Person:
			n.pose = "cheer" if glad else "bored" if m.said != "" else "hold"
			n.talking = 1.0 if glad and i == 1 else 0.0
		var b: Node3D = real.parts["button%d" % i]
		b.position.y = b.get_meta("y") - 0.035 * m.flash[i]
		b.mesh = real.parts["press%d" % (2 if i == 0 and m.out > 0.0 else 1 if m.flash[i] > 0.1 else 0)]
		for j in Buzz.NEED: real.parts["won%d_%d" % [i, j]].visible = j < (m.mine if i == 0 else m.theirs)
	hop(real, m)
	real.put(r, r.get_center())


static func _studio(real: Real, m: Buzz) -> void:
	real.sun.rotation_degrees = Vector3(-40, 20, 0)
	real.sun.light_energy = 0.7
	real.parts.env.ambient_light_color = Color("b088c8")
	real.parts.env.ambient_light_energy = 0.65
	var foot := real.on_wall(Vector2(0, 188), 0.4).y
	var k := Kit.Mesher.new()
	for i in 21: # a curtain, and it's a good one
		var c := [Color("8a2a6a"), Color("7a2460")][i % 2] as Color
		k.cyl(Vector3(-3.0 + i * 0.3, -3, -1.3 + (i % 2) * 0.06), 0.2, 0.2, 6, c, 0, 0.04, 10)
	for q: float in [-1.0, 1.0]: k.at(Vector3(q * 2.62, 0.62, -0.95)); RealSets2.star(k, 0.2, 0.05, Color("ffd870"), 0.7)
	k.at()
	k.box(Vector3(0, foot - 0.1, 0.4), Vector3(8, 0.2, 3.2), Color("6a2c58"))
	for i in 9: for j in 3: k.box(Vector3(-2.8 + i * 0.7 + (j % 2) * 0.35, foot + 0.003, -0.6 + j * 0.7), Vector3(0.35, 0.01, 0.7), Color("8a3c70"))
	k.box(Vector3(0, foot - 0.06, 2.02), Vector3(8, 0.2, 0.06), Color("ffb0c0"), 0, 0.35)
	var c0 := real.on_wall(Vector2(0, -78), 0.0) # the board, that flips over
	k.soft(c0 + Vector3(0, 0, -0.12), Vector3(3.36, 0.96, 0.16), 0.06, Color("5a2050")).box(c0 + Vector3(0, 0.75, -0.16), Vector3(0.08, 1.0, 0.05), Color("b8a0c0"))
	for x: float in [-1.2, 1.2]: k.bar(c0 + Vector3(x, 0.4, -0.16), c0 + Vector3(x, 2.0, -0.16), 0.025, Color("b8a0c0"))
	var bulb := [Kit.Mesher.new(), Kit.Mesher.new(), Kit.Mesher.new()]
	for i in 34:
		var at := c0 + Vector3(-1.6 + (i % 17) * 0.2, 0.42 if i < 17 else -0.42, -0.02)
		k.ball(at, Vector3.ONE * 0.034, Color("8a5a3a"), 0, 0, 5, 8)
		bulb[i % 3].ball(at, Vector3.ONE * 0.042, Color("ffe08a"), 0, 1.2, 5, 8)
	for i in 3: real.add(bulb[i], "bulbs%d" % i)
	real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3(3.12, 0.72, 0.04), Color("1c1026")), "face").position = c0
	real.root.add_child(Kit.lamp(c0 + Vector3(0, -0.2, 1.1), Color("ffd8a0"), 0.8, 3.4))
	for i in 3: real.parts["press%d" % i] = Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.1, 0.08, 0.1), [Color("ff5a4a"), Color("ffd0b0"), Color("50485c")][i], 0, [0.35, 1.3, 0.0][i], 7, 14).done()
	var who: Array = ["You", m.o.get("rival", "Them")]
	for i in 2:
		var x := (-334.0 if i == 0 else 334.0) * STUDIO
		var y := real.on_wall(Vector2(0, 90), 0.35).y
		var hue: Color = [Color("2f9a8c"), Color("d8568a")][i]
		k.at(Vector3(x, 0, 0.35)).box(Vector3(0, (y + foot) / 2, 0), Vector3(0.86, y - foot, 0.4), hue.darkened(0.45)).box(Vector3(0, y, 0), Vector3(1.06, 0.09, 0.56), Color("f0d8a8")).box(Vector3(0, foot + 0.04, 0), Vector3(1.0, 0.08, 0.5), Color("f0d8a8"))
		for q: float in [-0.45, 0.45]: k.box(Vector3(q, (y + foot) / 2, 0.02), Vector3(0.05, y - foot, 0.42), hue, 0, 0.3)
		k.cyl(Vector3(0, y + 0.04, 0.05), 0.13, 0.12, 0.04, Color("2a1a24"), 0, 0, 16).at()
		var b := MeshInstance3D.new()
		b.material_override = Kit.solid
		real.root.add_child(b)
		b.position = Vector3(x, y + 0.09, 0.4)
		b.set_meta("y", b.position.y)
		real.parts["button%d" % i] = b
		for j in Buzz.NEED:
			var at := real.on_wall(Vector2((-334.0 if i == 0 else 334.0) + (j - 1) * 32, 158), 0.56)
			k.ball(at, Vector3(0.065, 0.065, 0.02), Color("2a1a30"), 0, 0, 6, 12)
			real.add(Kit.Mesher.new().ball(at, Vector3(0.056, 0.056, 0.04), Color("ffe08a"), 0, 1.2, 6, 12), "won%d_%d" % [i, j])
		var p := real.who(who[i], Vector3(x, 0, -0.1), 14 if i == 0 else -14)
		var n: Node3D = p
		if p: p.position.y = real.on_wall(Vector2(0, -8), -0.1).y - 1.42 * p.tall
		else: # it's a machine
			var q := Kit.Mesher.new().soft(Vector3(0, 0.5, 0), Vector3(0.72, 1.0, 0.5), 0.07, Color("4a7a8a")).soft(Vector3(0, 0.66, 0.24), Vector3(0.54, 0.4, 0.06), 0.04, Color("0e1a1c"))
			for e: float in [-0.11, 0.11]: q.box(Vector3(e, 0.7, 0.275), Vector3(0.07, 0.1, 0.01), UI.TEAL, 0, 1.0)
			q.box(Vector3(0, 0.56, 0.275), Vector3(0.18, 0.025, 0.01), UI.TEAL, 0, 1.0).bar(Vector3(0, 1.0, 0), Vector3(0.1, 1.25, 0), 0.015, Color("b8c2d0")).ball(Vector3(0.1, 1.27, 0), Vector3.ONE * 0.05, Color("ff6a5a"), 0, 1.0)
			for j in 3: q.ball(Vector3(-0.14 + j * 0.14, 0.32, 0.25), Vector3.ONE * 0.04, [UI.PINK, UI.AMBER, UI.TEAL][j], 0, 0.7, 5, 8)
			n = real.add(q)
			n.position = Vector3(x, y - 0.12, -0.1)
		n.set_meta("y", n.position.y)
		real.parts["who%d" % i] = n
	real.add(k)
	crowd(real, m.o.get("crowd", "cactus"), 8, Vector2(0, 178), 440, 2.2, 0.5)
