class_name RealSets9
## The last two with a needle in them (mini.gd, Timing; see real_sets.gd), and a hand that gets where it's going.

const NEAR := 0.005


## Somebody's arm, out to `to`. Which way the elbow goes is `bend`.
static func reach(p: Person, i: int, to: Vector3, bend := Vector3.DOWN) -> void:
	var arm: Node3D = p._arm[i]
	var fore: Node3D = p._fore[i]
	var big := p.global_basis.get_scale().x
	var from := arm.global_position
	var way := to - from
	var a := 0.27 * big
	var b := 0.25 * big
	var far := clampf(way.length(), 0.08 * big, (a + b) * 0.995)
	way = way.normalized()
	var along := (a * a - b * b + far * far) / (2.0 * far)
	var side := (bend - way * bend.dot(way)).normalized()
	var elbow := from + way * along + side * sqrt(maxf(0.0, a * a - along * along))
	for q: Array in [[arm, elbow - from], [fore, from + way * far - elbow]]:
		var down: Vector3 = -(q[1] as Vector3).normalized()
		var x := down.cross(p.global_basis.z.normalized()).normalized()
		if x.length_squared() < 0.5: x = p.global_basis.x.normalized()
		(q[0] as Node3D).global_basis = Basis(x, down, x.cross(down)).scaled(Vector3.ONE * big)


## Which of them it is. `x` is where the needle is and `good` is where it's wanted, in dots from the middle, and `wide` is how wide that is.
static func needle(m: Mini, r: Rect2, x: float, good: float, wide: float) -> void:
	if m.o.set == "pan": _flips(m, r, x, good, wide)
	else: _types(m, r, x, good, wide)


# ---------------------------------------------------------------- pancakes, with people looking

const RAIL := 78.0 # how far under the middle the griddle is

static func _flips(m: Mini, r: Rect2, x: float, good: float, wide: float) -> void:
	var real := Real.of(m, 16.0, NEAR, _diner)
	var mid := r.get_center()
	real.parts.hot.position = real.on_wall(Vector2(good, RAIL), 0.62) + Vector3(0, 0.012, 0)
	real.parts.hot.scale.x = wide * NEAR
	var pan := real.on_wall(Vector2(x, RAIL), 0.62) + Vector3(0, 0.05, 0)
	real.parts.pan.position = pan
	var cake: Node3D = real.parts.cake
	var lamp := real.on_wall(Vector2(232, -84), 0.3)
	var gone := 1.0 - clampf(m.pause / (1.1 if m.good else 1.0), 0.0, 1.0) if m.said != "" else 0.0
	cake.position = pan + Vector3(0, 0.05, 0)
	cake.rotation = Vector3.ZERO
	if m.said != "" and m.good:
		var k := clampf(gone * 1.5, 0.0, 1.0) # up, over twice, and back in
		cake.position.y += 4.0 * k * (1.0 - k) * 1.0
		cake.rotation.x = -k * TAU * 1.5
	elif m.said != "":
		var k := clampf(gone * 2.2, 0.0, 1.0)
		cake.position = cake.position.lerp(lamp, k) + Vector3(0, 4.0 * k * (1.0 - k) * 0.5, 0)
		cake.rotation = Vector3(-k * TAU, 0, -0.3 * k)
	var him: Person = real.parts.him
	him.pose = "cheer" if m.ended or m.said != "" and m.good and gone > 0.6 else "stand"
	if him.pose == "stand":
		var to := clampf(x * NEAR * 0.45, -0.34, 0.34)
		him.position.x = to
		RealSets9.reach(him, 1, real.root.global_position + Vector3(to + 0.26, 0.24, 0.42))
		RealSets9.reach(him, 0, real.root.global_position + Vector3(to - 0.26, 0.24, 0.42))
	him._head.rotation = Vector3(-0.5 * sin(gone * PI) if m.said != "" else 0.22, clampf(x / 340.0, -1.0, 1.0) * 0.7, 0)
	RealSets5.hop(real, m)
	real.put(r, mid)


static func _diner(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-46, 34, 0)
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("b0a4b0")
	real.parts.env.ambient_light_energy = 0.7
	var y := real.on_wall(Vector2(0, RAIL), 0.62).y # the top of the griddle
	var k := Kit.Mesher.new()
	k.box(Vector3(0, 0.6, -1.9), Vector3(8, 5, 0.1), Color("3a7a70"), 9).box(Vector3(0, y - 0.1, -1.83), Vector3(8, 0.9, 0.05), Color("e8dcc8"), 9).box(Vector3(0, y + 0.37, -1.8), Vector3(8, 0.06, 0.1), Color("c8505a"))
	k.box(Vector3(-1.45, 1.1, -1.82), Vector3(1.5, 1.0, 0.06), Color("f0e8d8")).box(Vector3(-1.45, 1.1, -1.79), Vector3(1.34, 0.84, 0.06), Color("2c2c58"), 0, 0.4).box(Vector3(-1.45, 1.1, -1.75), Vector3(0.05, 0.84, 0.05), Color("f0e8d8"))
	k.box(Vector3(1.5, 0.98, -1.68), Vector3(1.5, 0.06, 0.34), Color("8a5a38"), 1)
	for i in 7: k.cyl(Vector3(0.9 + i * 0.2, 1.01, -1.66), 0.07, 0.07, 0.16 + 0.05 * (i % 3), [Color("e8c060"), Color("c84848"), Color("e8e0d0")][i % 3], 0, 0, 10)
	# a long griddle, and what's under it
	k.box(Vector3(0, y - 0.05, 0.62), Vector3(3.9, 0.1, 0.62), Color("343840")).box(Vector3(0, y - 0.02, 0.94), Vector3(3.96, 0.1, 0.05), Color("c0c8d0"))
	k.box(Vector3(0, y - 0.7, 0.72), Vector3(4.6, 1.2, 0.36), Color("a8b0b8"))
	for i in 7: k.at(Vector3(-1.5 + i * 0.5, y - 0.24, 0.92), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.06, 0.05, 0.07, Color("a83844"), 0, 0, 10).at()
	for q: float in [-1.0, 1.0]: # a stack each end, from before anybody was looking
		k.cyl(Vector3(q * 2.12, y, 0.62), 0.2, 0.26, 0.03, Color("f8f2e8"), 0, 0, 18)
		for i in 4 + int(q): k.cyl(Vector3(q * 2.12 + sin(i * 2.0) * 0.015, y + 0.03 + i * 0.045, 0.62), 0.19, 0.19, 0.04, Color("d89a4a").lightened(i * 0.04), 0, 0.05, 16)
	real.add(k)
	var hot := Kit.Mesher.new().box(Vector3.ZERO, Vector3(1, 0.02, 0.58), Color("3ad890"), 0, 1.0)
	real.add(hot, "hot").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pan := Kit.Mesher.new().cyl(Vector3(0, -0.03, 0), 0.2, 0.25, 0.07, Color("22242c"), 0, 0, 20).cyl(Vector3(0, 0.035, 0), 0.21, 0.21, 0.01, Color("4a4e58"), 0, 0, 20)
	pan.bar(Vector3(0, 0.03, 0.22), Vector3(0, 0.1, 0.56), 0.035, Color("ffb84a"), 0, 0.45, 8)
	real.add(pan, "pan")
	var cake := Kit.Mesher.new().cyl(Vector3(0, -0.022, 0), 0.18, 0.18, 0.044, Color("e0a050"), 0, 0.12, 18).cyl(Vector3(0, 0.022, 0), 0.15, 0.15, 0.006, Color("b87434"), 0, 0.08, 16)
	real.add(cake, "cake")
	var at := real.on_wall(Vector2(232, -84), 0.3) # the lamp
	var l := Kit.Mesher.new().bar(at + Vector3(0, 0, 0), at + Vector3(0, 2.0, 0), 0.015, Color("2a2430")).cyl(at + Vector3(0, -0.24, 0), 0.26, 0.09, 0.22, Color("c8404a"), 0, 0.1, 16).ball(at + Vector3(0, -0.24, 0), Vector3(0.09, 0.09, 0.09), Color("fff0c0"), 0, 1.4, 8, 10)
	real.add(l)
	real.root.add_child(Kit.lamp(at + Vector3(0, -0.5, 0.3), Color("ffd090"), 0.9, 3.0))
	var him := real.who("Harlan", Vector3(0, y - 0.98, -0.12), 0)
	real.parts["him"] = him
	RealSets5.crowd(real, "", 5, Vector2(0, 208), 760, 1.9, 0.72)


# ---------------------------------------------------------------- the last line

static func _types(m: Mini, r: Rect2, x: float, good: float, wide: float) -> void:
	var real := Real.of(m, 28.0, NEAR, _machine)
	var mid := r.get_center()
	real.parts.hot.position = real.on_wall(Vector2(good, 40), 1.0) + Vector3(0, 0, 0.035)
	real.parts.hot.scale.x = wide * NEAR
	real.parts.carriage.position.x = x * NEAR
	var hit := clampf((m.pause - 0.8) / 0.3, 0.0, 1.0) if m.said != "" else 0.0
	for i in 3: real.parts["key%d" % i].position.y = -0.05 * hit if i == m.n % 3 else 0.0
	for i in m.o.rounds.size(): real.parts["line%d" % i].visible = i < m.n or i == m.n and m.said != ""
	real.parts.cross.visible = m.said != "" and not m.good
	real.parts.cross.position.y = real.parts["line%d" % m.n].position.y
	real.parts.cross.position.z = real.parts["line%d" % m.n].position.z + 0.012
	real.put(r, mid)


static func _machine(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-50, 40, 0)
	real.sun.light_color = Color("ffd8a8")
	real.sun.light_energy = 0.6
	real.parts.env.ambient_light_color = Color("9088b0")
	real.parts.env.ambient_light_energy = 0.7
	var rail := real.on_wall(Vector2(0, 40), 1.0) # what the needle goes along
	var low := rail.y - 0.42
	var k := Kit.Mesher.new()
	k.box(Vector3(0, 1.6, -1.6), Vector3(9, 5, 0.1), Color("4a3a6a"), 8).box(Vector3(0, low - 0.06, 1.2), Vector3(9, 0.12, 5.4), Color("8a5634"), 1)
	k.box(Vector3(0, low + 1.5, -1.52), Vector3(1.9, 1.5, 0.06), Color("e8dcc8")).box(Vector3(0, low + 1.5, -1.48), Vector3(1.7, 1.3, 0.06), Color("20244e"), 0, 0.5).box(Vector3(0, low + 1.5, -1.44), Vector3(0.05, 1.3, 0.05), Color("e8dcc8"))
	for i in 9: k.ball(Vector3(-0.75 + fposmod(i * 0.61, 1.5), low + 1.1 + fposmod(i * 0.37, 1.0), -1.44), Vector3.ONE * 0.014, Color("fff4d0"), 0, 1.2, 4, 6)
	# the machine
	var green := Color("3f8a80")
	k.soft(Vector3(0, low + 0.16, 1.02), Vector3(3.7, 0.36, 0.62), 0.08, green).soft(Vector3(0, low + 0.08, 1.62), Vector3(2.5, 0.2, 0.9), 0.07, green.darkened(0.12))
	k.box(rail + Vector3(0, 0, 0), Vector3(3.56, 0.13, 0.05), Color("1c1e28"))
	for i in 35: k.box(rail + Vector3(-1.7 + i * 0.1, 0.03 if i % 5 else 0.015, 0.03), Vector3(0.012, 0.05 if i % 5 else 0.08, 0.01), Color("c8ccd8"), 0, 0.2)
	real.add(k)
	real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3(1, 0.115, 0.012), Color("3ad890"), 0, 1.0), "hot").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q in 3: # which finger it is this time
		var t := Kit.Mesher.new()
		for i in 27: if i % 3 == q:
			var row := i / 9
			t.cyl(Vector3(-0.92 + (i % 9) * 0.22 + row * 0.04, low + 0.2 - row * 0.02, 1.4 + row * 0.2), 0.08, 0.075, 0.06, Color("f0e6d4"), 0, 0.05, 12)
		real.add(t, "key%d" % q)
	var c := Kit.Mesher.new() # what goes along
	var top := rail.y + 0.2
	c.at(Vector3(-0.85, top, 0.72), Vector3(0, 0, -90)).cyl(Vector3.ZERO, 0.11, 0.11, 1.7, Color("22242c"), 0, 0, 16).at()
	for q: float in [-1.0, 1.0]: c.at(Vector3(q * 0.86 - 0.06, top, 0.72), Vector3(0, 0, -90)).cyl(Vector3.ZERO, 0.14, 0.14, 0.12, Color("c0c8d0"), 0, 0, 14).at()
	c.bar(Vector3(-0.92, top + 0.02, 0.74), Vector3(-1.14, top + 0.2, 0.92), 0.025, Color("c0c8d0"), 0, 0, 7)
	c.box(Vector3(0, top + 0.5, 0.6), Vector3(1.36, 1.05, 0.015), Color("fff8e6"), 0, 0.25)
	c.bar(Vector3(0, top - 0.06, 1.06), Vector3(0, rail.y - 0.1, 1.09), 0.035, Color("ffb84a"), 0, 0.7, 8, 0.012).box(Vector3(0, top - 0.06, 0.95), Vector3(0.14, 0.05, 0.28), Color("c8963a"))
	var n := real.add(c, "carriage")
	for i in 3:
		var line := Kit.Mesher.new()
		var at := -0.56
		for w in 6:
			var wide := 0.1 + 0.09 * fposmod(sin(w * 7.1 + i * 3.3) * 43.0, 1.0)
			line.box(Vector3(at + wide / 2, 0, 0), Vector3(wide, 0.045, 0.006), Color("3a3448"))
			at += wide + 0.045
		var l := Kit.show(line.done())
		n.add_child(l)
		l.position = Vector3(0, top + 0.6 - i * 0.17, 0.612)
		real.parts["line%d" % i] = l
	var x := Kit.show(Kit.Mesher.new().box(Vector3.ZERO, Vector3(1.24, 0.02, 0.006), Color("e0484a"), 0, 0.4).done())
	n.add_child(x)
	real.parts["cross"] = x
	# and what's kept her going
	var d := Kit.Mesher.new()
	d.cyl(Vector3(1.75, low, 1.85), 0.15, 0.17, 0.3, Color("c84a5a"), 0, 0, 16).cyl(Vector3(1.75, low + 0.301, 1.85), 0.145, 0.145, 0.006, Color("4a2c1c"), 0, 0, 14)
	for i in 6: d.at(Vector3(-1.78, low + 0.02 + i * 0.022, 1.75), Vector3(0, i * 7 - 16, 0)).box(Vector3.ZERO, Vector3(0.62, 0.018, 0.78), Color("fff4dc").darkened(0.05 * (i % 2))).at()
	real.add(d)
	real.root.add_child(Kit.lamp(Vector3(-1.5, low + 1.5, 1.6), Color("ffc078"), 0.9, 4.0))
