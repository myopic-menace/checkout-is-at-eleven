class_name RealSets6
## The last of them (see real_sets.gd): a counter that leans, a door with something behind it, a big dark, a sleepy sea, some jelly, a bench, an egg and a sofa.


# ---------------------------------------------------------------- pies, going (pies.gd)

const LEANING := 0.0085

static func leaning(m: Pies, r: Rect2) -> void:
	var real := Real.of(m, 7.0, LEANING, _leaning_diner)
	var tilt := m.lean * 0.13
	var it: Node3D = real.parts.it
	it.rotation.z = -tilt
	for i in 3: real.parts["lamp%d" % i].rotation.z = m.lean * 0.5
	var w := Pies.WIDE * LEANING
	real.parts.mae.position.x = m.mae * w
	real.parts.mae.rotation.z = sin(m.t * 1.6) * 0.015
	for i in m.pies.size():
		var q: Array = m.pies[i]
		var p: Node3D = real.parts["pie%d" % i]
		if q[2] == 0.0:
			p.visible = true
			p.position = it.transform * Vector3(q[0] * w, 10.0 * LEANING, 0.12)
			p.rotation.z = -tilt
			continue
		var at := Vector2(signf(q[0]) * (Pies.WIDE + 24 + q[2] * 60.0), -10 + q[2] * q[2] * 300.0) # and over they go
		p.visible = q[2] <= 0.9
		p.position = real.on_wall(at, 0.4)
		p.rotation.z = -signf(q[0]) * q[2] * 3.0
	var you: Person = real.parts.you
	you.position = Vector3(m.me * w, -1.72, 1.02)
	var step := sin(m.walk) * 0.35 * float(m.walk > 0.0)
	for i in 2: you._leg[i].rotation.x = step * (1.0 if i else -1.0)
	real.put(r, r.position + Vector2(438, 262))


static func _leaning_diner(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-42, 30, 0)
	real.sun.light_energy = 0.75
	real.parts.env.ambient_light_color = Color("a8a0b0")
	real.parts.env.ambient_light_energy = 0.7
	var k := Kit.Mesher.new().box(Vector3(0, 0.5, -1.9), Vector3(12, 7, 0.05), Color("3a7a76"), 9)
	for i in 3: # it's still night out there
		var x := -2.5 + i * 2.5
		k.box(Vector3(x, 1.0, -1.85), Vector3(1.75, 1.25, 0.05), Color("f0e4d0")).box(Vector3(x, 1.0, -1.83), Vector3(1.58, 1.08, 0.05), Color("1c2450"), 0, 0.5).box(Vector3(x, 1.0, -1.79), Vector3(0.05, 1.1, 0.03), Color("f0e4d0"))
		for j in 6: k.ball(Vector3(x - 0.65 + j * 0.25, 0.8 + fmod((i * 6 + j) * 0.37, 0.65), -1.79), Vector3.ONE * 0.012, Color("fff4d0"), 0, 1.0, 4, 5)
	k.box(Vector3(0, 0.12, -1.8), Vector3(12, 0.06, 0.1), Color("e8e0d0")).box(Vector3(0, -1.4, -1.84), Vector3(12, 3.0, 0.05), Color("9a3a40"), 1)
	k.box(Vector3(0, -1.8, 0.4), Vector3(14, 0.1, 4.6), Color("e8dcc8"))
	for i in 20: for j in 6: if (i + j) % 2: k.box(Vector3(-5.7 + i * 0.6, -1.745, -1.6 + j * 0.6), Vector3(0.6, 0.01, 0.6), Color("a84850"))
	real.add(k)
	for i in 3:
		var l := Kit.Mesher.new().bar(Vector3.ZERO, Vector3(0, -0.72, 0), 0.014, Color("241c30"), 0, 0, 5).cyl(Vector3(0, -0.92, 0), 0.23, 0.07, 0.2, Color("d8483a"), 0, 0.15, 14).ball(Vector3(0, -0.92, 0), Vector3.ONE * 0.085, Color("fff0c0"), 0, 1.2, 7, 10)
		var n := real.add(l, "lamp%d" % i)
		n.position = real.on_wall(Vector2(-280 + i * 280, -262), -0.3)
		n.add_child(Kit.lamp(Vector3(0, -1.1, 0.3), Color("ffd090"), 0.7, 2.6))
	var it := Node3D.new()
	real.root.add_child(it)
	real.parts["it"] = it
	var w := Pies.WIDE * LEANING
	var c := Kit.Mesher.new().box(Vector3(0, 0.0, 0), Vector3(w * 2 + 0.44, 0.13, 1.0), Color("f8f0e0")).box(Vector3(0, -0.02, 0.51), Vector3(w * 2 + 0.46, 0.08, 0.04), Color("c0c8d4")).box(Vector3(0, -0.95, 0), Vector3(w * 2 + 0.1, 1.8, 0.8), Color("b84a40"))
	for i in 13: c.box(Vector3(-w + i * w / 6.0, -0.95, 0.41), Vector3(0.05, 1.7, 0.03), Color("d8d0c8"))
	for q: float in [-1.0, 1.0]: c.cyl(Vector3(q * (w - 0.25), 0.06, -0.3), 0.05, 0.05, 0.2, [Color("c83a3a"), Color("e8b840")][int(q > 0)], 0, 0, 10)
	it.add_child(Kit.show(c.done()))
	var mae := Node3D.new() # asleep on her arms
	it.add_child(mae)
	real.parts["mae"] = mae
	var p := real.who("Mae", Vector3.ZERO, 0, "stand")
	p.reparent(mae, false)
	p.position = Vector3(0, -0.93, -0.72)
	p.rotation.x = 0.2
	for e: Node3D in p._eyes: e.visible = false
	var skin := Color(str(Cast.look("Mae").get("skin", "8a5a40")))
	var a := Kit.Mesher.new().bar(Vector3(-0.4, 0.13, -0.24), Vector3(0.36, 0.13, -0.16), 0.075, skin, 0, 0, 9).bar(Vector3(0.4, 0.16, -0.28), Vector3(-0.3, 0.18, -0.1), 0.075, skin, 0, 0, 9)
	mae.add_child(Kit.show(a.done()))
	for i in 5:
		var ink: Color = [Color("d8384a"), Color("7a5ac8"), Color("f0d050"), Color("8ac05a"), Color("f08a40")][i]
		var pie := Kit.Mesher.new().cyl(Vector3.ZERO, 0.22, 0.31, 0.14, Color("c8d0d8"), 0, 0, 18).cyl(Vector3(0, 0.12, 0), 0.33, 0.33, 0.04, Color("e0a458"), 0, 0, 18).ball(Vector3(0, 0.15, 0), Vector3(0.28, 0.13, 0.28), ink, 0, 0.1, 7, 16)
		for j in 3: # latticed, by somebody with the time
			pie.bar(Vector3(-0.29, 0.19 + 0.09 * float(j == 1), -0.14 + j * 0.14), Vector3(0.29, 0.19 + 0.09 * float(j == 1), -0.14 + j * 0.14), 0.026, Color("ecb468"), 0, 0, 5)
			pie.bar(Vector3(-0.14 + j * 0.14, 0.2 + 0.09 * float(j == 1), -0.29), Vector3(-0.14 + j * 0.14, 0.2 + 0.09 * float(j == 1), 0.29), 0.026, Color("ecb468"), 0, 0, 5)
		for j in 14: pie.ball(Vector3(cos(j * TAU / 14) * 0.31, 0.15, sin(j * TAU / 14) * 0.31), Vector3(0.05, 0.04, 0.05), Color("ecb468"), 0, 0, 5, 7)
		real.add(pie, "pie%d" % i)
	var you := real.who("You", Vector3.ZERO, 180, "aloft")
	you.reparent(it, false)
	real.parts["you"] = you


# ---------------------------------------------------------------- a towel, and somebody on the other end (tugs.gd)

const DOORSTEP := 0.0056

static func towel(m: Tugs, r: Rect2) -> void:
	var real := Real.of(m, 34.0, DOORSTEP, _doorstep)
	var far := 108.0 + m.pull * 46.0
	var to: Vector3 = real.at(Vector2(0, far), 0.03)
	var t: Node3D = real.parts.towel
	t.scale = Vector3(1.0 - absf(m.pull) * 0.1, 1, to.z + 0.25)
	t.position = Vector3(0, 0.03, -0.25)
	var w := 0.4 * t.scale.x
	for i in 2:
		var q := 1.0 if i else -1.0
		var hand := to + Vector3(q * (w - 0.05), 0.04, 0.0)
		real.parts["fist%d" % i].position = hand
		RealSets2.between(real.parts["arm%d" % i], hand + Vector3(q * 0.05, 0.02, 0.2), real.at(Vector2(q * 150, 260), 0.35))
	real.parts.gap.light_energy = 0.35 + sin(m.t * 1.3) * 0.12
	real.put(r, r.position + Vector2(438, 212))


static func _doorstep(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-58, 24, 0)
	real.sun.light_energy = 0.6
	real.parts.env.ambient_light_color = Color("b09890")
	real.parts.env.ambient_light_energy = 0.7
	var wide := 270.0 * DOORSTEP
	var k := Kit.Mesher.new()
	for q: float in [-1.0, 1.0]: k.box(Vector3(q * (wide + 1.6), 1.5, -0.05), Vector3(3.0, 3, 0.1), Color("d8a448"))
	for i in 12: for q: float in [-1.0, 1.0]: k.box(Vector3(q * (wide + 0.3 + i * 0.24), 1.5, 0.01), Vector3(0.12, 3, 0.01), Color("e8bc62"))
	for q: float in [-1.0, 1.0]: k.box(Vector3(q * (wide + 0.09), 1.5, 0.02), Vector3(0.18, 3, 0.2), Color("7a4228")).box(Vector3(q * (wide + 1.7), 0.1, 0.03), Vector3(3.0, 0.2, 0.05), Color("7a4228"))
	k.box(Vector3(0, 1.58, -0.06), Vector3(wide * 2, 3, 0.08), Color("b83830")).box(Vector3(0, 1.45, 0.0), Vector3(wide * 1.5, 1.9, 0.04), Color("cc4c40")).box(Vector3(0, 1.45, 0.02), Vector3(wide * 1.35, 1.75, 0.03), Color("b83830"))
	k.box(Vector3(0, 0.16, 0.0), Vector3(wide * 1.9, 0.14, 0.03), Color("d8a850"))
	k.box(Vector3(0, 0.04, -0.5), Vector3(wide * 2, 0.02, 0.7), Color("ffd890"), 0, 1.0) # and a light on, under it
	k.box(Vector3(0, -0.05, 1.4), Vector3(9, 0.1, 3.0), Color("8a3444"), 4)
	for i in 9: for j in 4: # somebody chose this carpet
		var at := Vector3(-3.2 + i * 0.8 + (j % 2) * 0.4, 0.004, 0.35 + j * 0.5)
		RealSets5.flat(k, at + Vector3(-0.2, 0, 0), at + Vector3(0, 0, 0.16), at + Vector3(0, 0, -0.16), Vector3.UP, Color("b8565a"))
		RealSets5.flat(k, at + Vector3(0.2, 0, 0), at + Vector3(0, 0, 0.16), at + Vector3(0, 0, -0.16), Vector3.UP, Color("a84a52"))
	k.soft(Vector3(1.9, 0.12, 0.35), Vector3(0.2, 0.2, 0.42), 0.08, Color("6a4a3a")).soft(Vector3(2.2, 0.12, 0.38), Vector3(0.2, 0.2, 0.42), 0.08, Color("6a4a3a")) # his shoes, put out
	k.cyl(Vector3(-2.1, 0, 0.4), 0.22, 0.24, 0.02, Color("d8dce4"), 0, 0, 18).cyl(Vector3(-2.1, 0.02, 0.4), 0.06, 0.09, 0.16, Color("f4ead8"), 0, 0, 14)
	real.add(k)
	var l := Kit.lamp(Vector3(0, 0.5, 0.7), Color("ffc070"), 0.4, 2.2)
	real.root.add_child(l)
	real.parts["gap"] = l
	var t := Kit.Mesher.new().soft(Vector3(0, 0, 0.5), Vector3(0.8, 0.05, 1.0), 0.02, Color("e8dcc4"), 15)
	for z: float in [0.66, 0.78]: t.box(Vector3(0, 0.005, z), Vector3(0.805, 0.05, 0.05), Color("4a98a8"))
	for x: float in [-0.22, 0.02, 0.2]: t.bar(Vector3(x, 0.022, 0.05), Vector3(x * 1.2, 0.022, 0.96), 0.012, Color("e4d8c4"), 0, 0, 5)
	real.add(t, "towel")
	for i in 2:
		var f := Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.15, 0.12, 0.15), Small3.own("skin"), 0, 0, 8, 12)
		for j in 4: f.bar(Vector3(-0.08 + j * 0.052, 0.03, -0.04), Vector3(-0.08 + j * 0.052, -0.01, -0.14), 0.027, Small3.own("skin").lightened(0.04), 0, 0, 7)
		real.add(f, "fist%d" % i)
		real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 0.11, Small3.own("top"), 15, 0, 12), "arm%d" % i)


# ---------------------------------------------------------------- a big dark (faraway.gd)

const DESERT := 0.011

static func dark(m: Faraway, r: Rect2) -> void:
	var real := Real.of(m, 17.0, DESERT, _desert)
	var eye := m.at.x * Faraway.WIDE * DESERT
	real.parts.land.position.x = -eye
	real.parts.back.position.x = -eye * 0.55
	real.parts.sky.position.x = -eye * 0.15
	var here: Vector3 = real.at(Vector2(0, m.at.y * 436.0 - 218.0))
	real.parts.beam.position = here + Vector3(0, 1.3, 2.0)
	var wave := m.over_there
	var h: Node3D = real.parts.somebody
	h.visible = wave > 0.0
	if h.visible:
		var up := smoothstep(0.4, 1.6, wave) * (1.0 - smoothstep(3.6, 4.5, wave))
		h.position.y = h.get_meta("y") - 2.2 * (1.0 - up)
		h.rotation.z = sin(wave * 5.0) * 0.28 * up
	for q: Array in Faraway.OUT:
		var n: Node3D = real.parts[q[2]]
		var found: bool = m.seen.has(q[2])
		var up := m.t - float(m.seen.get(q[2], m.t))
		real.parts[q[2] + "_light"].visible = found
		for i in n.get_child_count() - 1: n.get_child(i + 1).visible = (i == 0) == (found and (q[2] != "cow" or fmod(m.t, 3.0) < 2.8)) if q[2] == "cow" else true
		if q[2] == "rabbit": n.position.y = absf(sin(minf(up, 0.5) * TAU)) * 0.35
		if q[2] == "kansas": n.get_child(1).rotation.z = sin(m.t * 6.0) * 0.3 if found else -0.8
	real.put(r, r.get_center())


static func _desert(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-30, 40, 0)
	real.sun.light_color = Color("8090ff")
	real.sun.light_energy = 0.12
	real.parts.env.ambient_light_color = Color("5060a8")
	real.parts.env.ambient_light_energy = 0.34
	var u := DESERT
	RealSets2._backdrop(real, Vector2(876, 436), Color("060a20"), Color("1c2250"), -15.0, 0.4)
	var sky := Kit.Mesher.new()
	for i in 190: sky.ball(real.on_wall(Vector2(fposmod(sin(i * 12.99) * 4375.0, 1500.0) - 750, fposmod(sin(i * 78.2) * 4375.0, 230.0) - 218), -14.8), Vector3.ONE * (0.014 + 0.009 * (i % 3)), [Color("fff4e0"), Color("c8d4ff")][i % 2], 0, 0.7, 4, 6)
	real.add(sky, "sky").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var y := real.on_wall(Vector2(0, 40), -11.0).y
	var back := Kit.Mesher.new()
	for i in 26: # tables, and nobody sitting at them
		var x := -15.0 + i * 1.25 + sin(i * 3.1) * 0.4
		var tall := 0.9 + fposmod(sin(i * 5.7) * 43.0, 1.0) * 1.3
		back.cyl(Vector3(x, y - 0.6, -11.0 - (i % 3) * 0.5), 1.0, 0.72, tall + 0.6, Color("28305e").lightened(0.03 * (i % 3)), 0, 0.12, 9)
	real.add(back, "back").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var land := Node3D.new()
	real.root.add_child(land)
	real.parts["land"] = land
	var near := real.at(Vector2(0, 240)).z
	var far := real.at(Vector2(0, 34)).z
	var k := Kit.Mesher.new()
	k.box(Vector3(0, -0.05, (near + far) / 2), Vector3(44, 0.1, near - far), Color("b88a5a"), 6)
	for i in 34: k.ball(Vector3(-20.0 + i * 1.22, -0.1, far), Vector3(1.2, 0.3 + 0.16 * sin(i * 2.3), 0.5), Color("a87a54"), 0, 0, 6, 12) # where it stops, as far as anybody's said
	for i in 230: # scrub and stones
		var at := Vector3(fposmod(sin(i * 12.99) * 4375.0, 40.0) - 20.0, 0, lerpf(far + 0.6, near, fposmod(sin(i * 78.2) * 4375.0, 1.0)))
		var clear := true
		for q: Array in Faraway.OUT: if absf(at.x - q[0] * Faraway.WIDE * u) < 1.1 and at.z > real.at(Vector2(0, q[1] * 436 - 218)).z - 1.2 and at.z < real.at(Vector2(0, q[1] * 436 - 218)).z + 3.6: clear = false
		if not clear: continue
		match i % 5:
			0, 1: for q: float in [-0.08, 0.0, 0.08]: k.bar(at, at + Vector3(q * 1.5, 0.22, 0), 0.02, Color("8a9a5a"), 0, 0, 4, 0.004)
			2: k.ball(at, Vector3(0.13, 0.09, 0.11), Color("a8886a"), 0, 0, 5, 7)
			3:
				var c := Color("5a8a5c")
				k.cyl(at, 0.09, 0.08, 0.62, c, 0, 0, 8).ball(at + Vector3(0, 0.62, 0), Vector3.ONE * 0.08, c, 0, 0, 5, 8).bar(at + Vector3(0, 0.28, 0), at + Vector3(0.2, 0.28, 0), 0.05, c, 0, 0, 6).bar(at + Vector3(0.2, 0.26, 0), at + Vector3(0.2, 0.5, 0), 0.05, c, 0, 0, 6)
			4: k.bar(at + Vector3(-0.16, 0.03, 0), at + Vector3(0.16, 0.03, 0.05), 0.03, Color("9a8068"), 0, 0, 5)
	land.add_child(Kit.show(k.done()))
	var beam := Kit.lamp(Vector3.ZERO, Color("ffe0a0"), 5.0, 3.3)
	real.root.add_child(beam)
	real.parts["beam"] = beam
	for q: Array in Faraway.OUT:
		var n := Node3D.new()
		land.add_child(n)
		n.position = Vector3(q[0] * Faraway.WIDE * u, 0, real.at(Vector2(0, q[1] * 436 - 218 + 16)).z)
		real.parts[q[2]] = n
		for one: Mesh in _far_thing(q[2]): n.add_child(Kit.show(one))
		if q[2] == "kansas": n.get_child(1).position = Vector3(0.52, 0.42, 0.1)
		var l := Kit.lamp(n.position + Vector3(0, 0.9, 0.7), Color("ffd8a0"), 1.3, 2.0)
		land.add_child(l)
		real.parts[q[2] + "_light"] = l
	var g := Kit.Mesher.new() # somebody, a long way past where the map stops
	var skin := Color("7a8ac0")
	g.bar(Vector3(0, -2.5, 0), Vector3.ZERO, 0.2, skin, 0, 0.16, 12).ball(Vector3(0, 0.1, 0), Vector3(0.36, 0.34, 0.16), skin, 0, 0.16, 8, 14).bar(Vector3(-0.24, 0, 0), Vector3(-0.52, 0.22, 0), 0.075, skin, 0, 0.16, 8)
	for i in 4: g.bar(Vector3(-0.22 + i * 0.145, 0.28, 0), Vector3(-0.31 + i * 0.21, 0.66 + (i % 3) * 0.07, 0), 0.075, skin, 0, 0.16, 8)
	var some := Kit.show(g.done())
	land.add_child(some)
	some.position = Vector3((Faraway.WIDE - 40) * u, real.on_wall(Vector2(0, -73), -2.5).y, -2.5)
	some.set_meta("y", some.position.y)
	real.parts["somebody"] = some


## What there is to be found, and after that, whatever moves on it.
static func _far_thing(what: String) -> Array:
	var k := Kit.Mesher.new()
	var ink := Color("181018")
	match what:
		"rabbit":
			var fur := Color("c0a078")
			k.ball(Vector3(0, 0.17, 0), Vector3(0.2, 0.17, 0.14), fur, 0, 0, 8, 12).ball(Vector3(0.17, 0.35, 0), Vector3(0.12, 0.11, 0.1), fur, 0, 0, 7, 10).ball(Vector3(-0.19, 0.18, 0), Vector3.ONE * 0.075, Color("fff4e4")).ball(Vector3(0.21, 0.38, 0.085), Vector3.ONE * 0.022, ink)
			for z: float in [-0.05, 0.05]: k.bar(Vector3(0.14, 0.43, z), Vector3(0.08, 0.74, z), 0.04, fur, 0, 0, 7, 0.022)
			k.ball(Vector3(0.08, 0.04, 0.1), Vector3(0.12, 0.04, 0.05), fur)
			return [k.done()]
		"kansas":
			var wall := Color("c06a50")
			k.box(Vector3(-0.22, 0.32, 0), Vector3(0.72, 0.64, 0.6), wall, 9).gable(Vector3(-0.22, 0.64, 0), Vector3(0.9, 0.36, 0.76), Color("6a4a5a"), 3, wall).box(Vector3(-0.38, 0.38, 0.31), Vector3(0.2, 0.2, 0.02), Color("ffe0a0"), 0, 0.9).box(Vector3(-0.05, 0.2, 0.31), Vector3(0.18, 0.4, 0.02), Color("7a4a34"))
			k.cyl(Vector3(0.42, 0, 0.1), 0.11, 0.09, 0.44, Color("5a88c8"), 0, 0, 10).ball(Vector3(0.42, 0.55, 0.1), Vector3.ONE * 0.11, Color("e8b898")).cyl(Vector3(0.42, 0.61, 0.1), 0.17, 0.17, 0.02, Color("e0c070"), 0, 0, 12).cyl(Vector3(0.42, 0.62, 0.1), 0.09, 0.08, 0.08, Color("e0c070"), 0, 0, 10)
			return [k.done(), Kit.Mesher.new().bar(Vector3.ZERO, Vector3(0.09, 0.24, 0), 0.035, Color("e8b898"), 0, 0, 7).done()]
		"cow":
			var white := Color("fbf4e8")
			k.soft(Vector3(0, 0.5, 0), Vector3(0.78, 0.4, 0.36), 0.14, white).ball(Vector3(-0.16, 0.56, 0.14), Vector3(0.14, 0.12, 0.06), Color("4a3a3a")).ball(Vector3(0.16, 0.46, 0.15), Vector3(0.1, 0.09, 0.05), Color("4a3a3a"))
			for x: float in [-0.28, 0.28]: for z: float in [-0.1, 0.1]: k.bar(Vector3(x, 0, z), Vector3(x, 0.36, z), 0.045, white, 0, 0, 7)
			k.soft(Vector3(0.48, 0.72, 0.02), Vector3(0.28, 0.26, 0.22), 0.08, white).soft(Vector3(0.62, 0.67, 0.02), Vector3(0.14, 0.16, 0.2), 0.05, Color("f0a8a8"))
			for z: float in [-0.13, 0.16]: k.ball(Vector3(0.42, 0.83, z), Vector3(0.05, 0.03, 0.08), Color("4a3a3a"))
			k.bar(Vector3(-0.38, 0.62, 0), Vector3(-0.46, 0.3, 0), 0.02, white)
			return [k.done(), Kit.Mesher.new().ball(Vector3(0.5, 0.75, 0.13), Vector3.ONE * 0.032, ink).done(), Kit.Mesher.new().bar(Vector3(0.45, 0.74, 0.135), Vector3(0.54, 0.74, 0.135), 0.012, ink).done()]
		"lake":
			k.cyl(Vector3(0, 0.0, 0), 0.92, 0.92, 0.02, Color("d8b078"), 0, 0, 28).cyl(Vector3(0, 0.01, 0), 0.84, 0.84, 0.02, Color("6ab8e8"), 0, 0.06, 28)
			for i in 6: k.box(Vector3(sin(i * 2.4) * 0.45, 0.035, cos(i * 1.7) * 0.55), Vector3(0.3, 0.008, 0.03), Color("e8f8ff"), 0, 0.1)
			for i in 5: k.bar(Vector3(-0.8 + i * 0.05, 0, -0.35 + i * 0.03), Vector3(-0.82 + i * 0.06, 0.42 + (i % 2) * 0.1, -0.35 + i * 0.03), 0.014, Color("7a9a5a"), 0, 0, 5).ball(Vector3(-0.82 + i * 0.06, 0.42 + (i % 2) * 0.1, -0.35 + i * 0.03), Vector3(0.025, 0.07, 0.025), Color("8a5a3a"), 0, 0, 5, 6)
			return [k.done()]
	for x: float in [-0.36, 0.36]: k.box(Vector3(x, 0.3, 0), Vector3(0.06, 0.6, 0.06), Color("a8a8b4"))
	k.box(Vector3(0, 0.72, 0.02), Vector3(1.24, 0.46, 0.05), Color("f4ead8")).box(Vector3(0, 0.72, 0.03), Vector3(1.17, 0.39, 0.05), Color("2f9a64"))
	for i in 2: k.box(Vector3(-0.0 - i * 0.08, 0.8 - i * 0.15, 0.058), Vector3(0.84 - i * 0.2, 0.05, 0.01), Color("f4ead8"))
	return [k.done()]


# ---------------------------------------------------------------- something that can't sleep (nights/lull.gd)

const SHORE := 0.0115

static func shore(m: Lull, a: Rect2) -> void:
	var real := Real.of(m, 48.0, SHORE, _shore.bind(m))
	var off := (1.0 - cos(m.phase)) / 2.0 # 0 is all the way in
	var y := lerpf(330.0, 170.0, off) - 205.0
	var z: float = real.at(Vector2(0, y)).z
	var sea: Node3D = real.parts.sea
	sea.position.z = z
	real.parts.wet.position.z = maxf(real.parts.wet.position.z - 0.004, z + 0.25)
	for i in 34: real.parts["foam%d" % i].position.z = sin((i + 0.5) * 0.7 + m.t * 0.8) * 0.12
	var late := float(m.n) / m.all
	real.sun.light_energy = lerpf(0.95, 0.3, late)
	real.parts.env.ambient_light_energy = lerpf(0.78, 0.6, late)
	real.parts.env.ambient_light_color = Color("a8b0c0").lerp(Color("6070b8"), late)
	var lid := clampf(late + 0.12 * sin(m.t), 0.0, 1.0)
	for i in 2:
		real.parts["lid%d" % i].rotation.x = lerpf(-1.75, 0.25, lid)
		real.parts["eye%d" % i].position.y = 0.1 + sin(m.t * 0.9 + i) * 0.03
	real.parts.mouth.scale = Vector3.ONE * (0.6 + clampf(1.0 - m.turn_off() / 0.9, 0.0, 1.0) * 0.7)
	real.put(a, a.get_center())


static func _shore(real: Real, m: Lull) -> void:
	real.sun.rotation_degrees = Vector3(-44, 40, 0)
	var sand := Color(m.o.get("sand", "d8b878"))
	var blue := Color(m.o.get("sea", "2f8fa8"))
	var k := Kit.Mesher.new().box(Vector3(0, -0.15, 0), Vector3(13, 0.1, 12), sand, 6)
	for i in 26: # shells, and a bit of string
		var at := Vector3(fposmod(sin(i * 12.99) * 437.0, 9.0) - 4.5, -0.09, 1.9 + fposmod(sin(i * 78.2) * 437.0, 1.4))
		if i % 3: k.ball(at, Vector3(0.05, 0.03, 0.05), [Color("fff0e0"), Color("f0b8b0"), Color("c8a8c8")][i % 3], 0, 0.05, 5, 7)
		else: k.ball(at, Vector3(0.09, 0.04, 0.07), sand.darkened(0.25), 0, 0, 5, 7)
	k.at(Vector3(3.6, -0.1, 2.5), Vector3(0, 24, 0)).cyl(Vector3.ZERO, 0.2, 0.26, 0.34, Color("e85a5a"), 0, 0, 14).bar(Vector3(0.32, 0.0, 0.2), Vector3(0.75, 0.05, 0.3), 0.03, Color("f0c050")).ball(Vector3(0.8, 0.03, 0.31), Vector3(0.14, 0.03, 0.09), Color("f0c050")).at()
	real.add(k)
	real.add(Kit.Mesher.new().box(Vector3(0, -0.095, -3.0), Vector3(13, 0.01, 6.0), sand.darkened(0.22)), "wet")
	var s := Kit.Mesher.new().box(Vector3(0, -0.06, -4.0), Vector3(13, 0.12, 8.0), blue, 0, 0.05)
	for i in 44: s.box(Vector3(fposmod(sin(i * 12.99) * 437.0, 10.0) - 5.0, 0.004, -0.5 - fposmod(sin(i * 78.2) * 437.0, 5.0)), Vector3(0.3 + (i % 4) * 0.12, 0.01, 0.04), blue.lightened(0.35), 0, 0.12)
	var sea := real.add(s, "sea")
	for i in 34:
		var f := Kit.show(Kit.Mesher.new().ball(Vector3(-5.0 + i * 0.3, -0.02, 0), Vector3(0.22, 0.09 + 0.03 * (i % 3), 0.17), Color("f8fdff"), 0, 0.12, 6, 10).done())
		sea.add_child(f)
		real.parts["foam%d" % i] = f
	for i in 2: # it can hardly keep them open
		var x := 0.72 if i else -0.72
		var e := Node3D.new()
		sea.add_child(e)
		e.position = Vector3(x, 0.1, -1.35)
		real.parts["eye%d" % i] = e
		e.add_child(Kit.show(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.42, Color("fdfdf8"), 0, 0.12, 12, 20).ball(Vector3(0, 0.23, 0.3), Vector3.ONE * 0.17, Color("241828"), 0, 0, 9, 14).ball(Vector3(0.06, 0.36, 0.37), Vector3.ONE * 0.045, Color.WHITE, 0, 0.8, 5, 8).done()))
		var l := Kit.Mesher.new()
		for j in 8: # half a ball, that comes down over it
			for q in 16:
				var p := func(v: int, h: int) -> Vector3: return Vector3(cos(h * TAU / 16), 0, sin(h * TAU / 16)) * cos(v * PI / 16) * 0.47 + Vector3(0, sin(v * PI / 16) * 0.47, 0)
				l.quad(p.call(j, q), p.call(j + 1, q), p.call(j + 1, q + 1), p.call(j, q + 1), blue.lightened(0.12))
		for q in 16: l.bar(Vector3(cos(q * TAU / 16), 0, sin(q * TAU / 16)) * 0.47, Vector3(cos((q + 1) * TAU / 16), 0, sin((q + 1) * TAU / 16)) * 0.47, 0.03, blue.darkened(0.3), 0, 0, 5)
		var lid := Kit.show(l.done())
		e.add_child(lid)
		real.parts["lid%d" % i] = lid
	var o := Kit.show(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.22, 0.03, 0.2), blue.darkened(0.55), 0, 0, 5, 16).done())
	sea.add_child(o)
	o.position = Vector3(0, 0.01, -0.31)
	real.parts["mouth"] = o


# ---------------------------------------------------------------- jelly (dreams/jelly.gd, Wobbly)

const SET := 0.0088

static func jelly(m: Small2.Balance, r: Rect2) -> void:
	var real := Real.of(m, 9.0, SET, _jelly)
	for i in 7:
		var shake_ := sin(m.t * (13.0 + i) + i) * (4.0 + 8.0 * absf(m.lean)) * (1.0 - m.gone * 0.7)
		var q := Vector2(m.lean * i * i * 5.4 + shake_, -23 - i * 46)
		if m.ouch > 0.0: q = Vector2((i - 3) * 104, -22 - absf(sin(m.ouch * 7.0 + i)) * 50.0 * m.ouch)
		var n: Node3D = real.parts["slab%d" % i]
		n.position = real.on_wall(q, 0.0 if m.ouch <= 0.0 else 0.3 * (i % 2))
		n.rotation.z = -m.lean * i * 0.05
		n.scale = Vector3(1.0 + shake_ * 0.006, 1.0 - shake_ * 0.009, 1.0 - shake_ * 0.006)
	for i in 2: real.parts["mood%d" % i].visible = (i == 1) == (m.ouch > 0.0 or absf(m.lean) > 0.6)
	real.put(r, m.area.position + Vector2(440, 446))


static func _jelly(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-40, 36, 0)
	real.sun.light_energy = 0.8
	real.parts.env.ambient_light_color = Color("d0a0c0")
	real.parts.env.ambient_light_energy = 0.75
	var b := Kit.Mesher.new()
	for i in 14: b.box(Vector3(0, -0.6 + i * 0.4, -9.0), Vector3(12, 0.42, 0.05), Color("ffb890").lerp(Color("5a4aa0"), i / 13.0), 0, 0.6)
	b.ball(Vector3(2.7, 2.9, -8.9), Vector3(0.45, 0.45, 0.05), Color("fff0d0"), 0, 0.9, 10, 20)
	real.add(b).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new()
	for i in 7: # the rest of it. That's jelly as well
		var x := -4.6 + i * 1.5
		var tall := 1.3 + fmod(i * 0.77, 1.0)
		for j in 3: k.cyl(Vector3(x, -0.9 + j * tall * 0.42, -6.0 - (i % 2) * 1.2), 1.05 - j * 0.16, 0.95 - j * 0.16, tall * 0.42, [Color("e8608a"), Color("f0985a"), Color("c868b8")][(i + j) % 3].lerp(Color("ffb0a0"), 0.2), 0, 0.12, 16)
	k.cyl(Vector3(0, -0.12, 0), 2.4, 2.75, 0.12, Color("f8f4ff"), 0, 0.05, 40).cyl(Vector3(0, -0.015, 0), 2.6, 2.6, 0.02, Color("e8a0c0"), 0, 0.05, 40).cyl(Vector3(0, -0.01, 0), 2.45, 2.45, 0.02, Color("f8f4ff"), 0, 0.05, 40)
	k.box(Vector3(0, -0.4, 0.4), Vector3(14, 0.5, 7.0), Color("c87858"), 1)
	k.bar(Vector3(2.9, -0.12, 0.9), Vector3(3.6, -0.12, 0.2), 0.035, Color("d8dce8")).ball(Vector3(2.75, -0.1, 1.05), Vector3(0.24, 0.05, 0.17), Color("d8dce8"), 0, 0, 7, 12)
	real.add(k)
	var cols := ["ff5a8a", "ffa060", "ff7ab0", "e07ae0", "ff6a7a", "ffb45a", "ff8ac0"]
	for i in 7:
		var w := (168.0 - i * 17.0) * SET
		var c := Color(cols[i])
		var s := Kit.Mesher.new().cyl(Vector3(0, -0.2, 0), w, w * 0.92, 0.33, c, 0, 0.28, 34).cyl(Vector3(0, 0.13, 0), w * 0.92, w * 0.82, 0.07, c.lightened(0.1), 0, 0.3, 34).cyl(Vector3(0, 0.2, 0), w * 0.82, w * 0.82, 0.004, c.lightened(0.2), 0, 0.3, 34)
		for j in 18: s.bar(Vector3(cos(j * TAU / 18) * w * 0.99, -0.19, sin(j * TAU / 18) * w * 0.99), Vector3(cos(j * TAU / 18) * w * 0.92, 0.12, sin(j * TAU / 18) * w * 0.92), 0.035, c.lightened(0.12), 0, 0.3, 6)
		s.bar(Vector3(-w * 0.55, 0.12, w * 0.76), Vector3(-w * 0.2, 0.12, w * 0.92), 0.03, Color.WHITE, 0, 0.6, 6)
		var n := real.add(s, "slab%d" % i)
		if i == 5: # it's got a face, and it's holding it
			for g in 2:
				var f := Kit.Mesher.new()
				for x: float in [-0.3, 0.3]: f.ball(Vector3(x, 0.02, w * 0.93), Vector3(0.075, 0.08 + 0.03 * g, 0.05), Color("2a1420"), 0, 0, 7, 10).ball(Vector3(x + 0.025, 0.05, w * 0.93 + 0.045), Vector3.ONE * 0.026, Color.WHITE, 0, 0.8, 5, 7)
				if g: f.ball(Vector3(0, -0.09, w * 0.97), Vector3(0.07, 0.06, 0.03), Color("6a1430"), 0, 0, 7, 10)
				else: f.bar(Vector3(-0.11, -0.1, w * 0.98), Vector3(0.11, -0.1, w * 0.98), 0.018, Color("2a1420"))
				var face := Kit.show(f.done())
				n.add_child(face)
				real.parts["mood%d" % g] = face


# ---------------------------------------------------------------- somebody who's only getting up (dreams/mountain.gd, Foot)

const BENCH := 0.0069

static func bench(m: Mini, r: Rect2, k: float, late: float, hop: float, tread: float) -> void:
	var real := Real.of(m, 9.0, BENCH, _bench)
	var y: float = real.parts.low
	real.parts.sun_.position = real.on_wall(Vector2(252, -68 + late * 150.0), -11.0)
	real.sun.light_color = Color("ffe8c8").lerp(Color("ffb880"), late)
	var flo: Person = real.parts.flo
	flo.pose = "sit" if k < 0.45 else "stand"
	flo.position.y = y + 0.05 + k * 0.05 + absf(sin(hop * 16.0)) * 0.1 * minf(1.0, hop * 3.0)
	flo.talking = 1.0 if hop > 0.0 else 0.0
	flo.rotation.z = -k * 0.06
	var you: Person = real.parts.you
	var up := 1.0 if tread < 0.2 else 0.0
	you._leg[0].rotation.x = -0.75 * up - 0.25 # one foot, ready
	you._shin[0].rotation.x = 0.9 * up + 0.05
	real.put(r, r.get_center())


static func _bench(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-32, 44, 0)
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("a0a8d8")
	real.parts.env.ambient_light_energy = 0.75
	RealSets2._backdrop(real, Vector2(876, 436), Color("40508e"), Color("ffb890"), -12.0, 0.75)
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.29, 0.29, 0.05), Color("fff4d0"), 0, 1.1, 10, 20), "sun_").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var low := real.on_wall(Vector2(0, 202), 0.3).y
	real.parts["low"] = low
	var f := Kit.Mesher.new()
	for i in 12: # the view
		var x := -3.6 + i * 0.66
		var tall := 0.9 + fposmod(sin(i * 3.7) * 43.0, 1.0) * 0.9
		var far := -8.0 - (i % 3)
		f.cyl(Vector3(x, low + 0.1, far), 0.75, 0.05, tall + 0.5, Color("8088c0").lightened(0.06 * (i % 3)), 0, 0.12, 8).cyl(Vector3(x, low + 0.1 + (tall + 0.5) * 0.66, far), 0.3, 0.05, (tall + 0.5) * 0.35, Color("f4f4ff"), 0, 0.15, 8)
	real.add(f).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new().box(Vector3(0, low - 0.1, -1.2), Vector3(9, 0.2, 5.0), Color("eef0fc"))
	for i in 10: k.ball(Vector3(-3.2 + i * 0.72, low - 0.04, -3.5 + (i % 3) * 0.2), Vector3(0.7, 0.34 + 0.1 * (i % 2), 0.5), Color("e4e8fa"), 0, 0, 7, 12)
	for i in 5:
		var at := Vector3([-2.4, -1.95, 1.7, 2.2, 2.6][i], low, -2.3 + (i % 2) * 0.7)
		k.cyl(at, 0.06, 0.05, 0.3, Color("5a3a2c"), 0, 0, 7)
		for j in 3: k.cyl(at + Vector3(0, 0.22 + j * 0.27, 0), 0.38 - j * 0.09, 0.04, 0.42, Color("3a6a5c"), 0, 0, 9).cyl(at + Vector3(0, 0.4 + j * 0.27, 0), 0.23 - j * 0.06, 0.04, 0.24, Color("f0f4ff"), 0, 0, 9)
	var b := Vector3(-138 * BENCH, low, 0.0)
	for i in 3: k.box(b + Vector3(0, 0.45, -0.18 + i * 0.16), Vector3(2.3, 0.06, 0.14), Color("a0643e"), 1)
	for i in 2: k.box(b + Vector3(0, 0.72 + i * 0.18, -0.3), Vector3(2.3, 0.13, 0.05), Color("a0643e"), 1)
	for x: float in [-1.0, 1.0]: k.box(b + Vector3(x, 0.22, 0.0), Vector3(0.09, 0.44, 0.42), Color("6a4030")).box(b + Vector3(x, 0.55, -0.31), Vector3(0.08, 0.9, 0.06), Color("6a4030")).box(b + Vector3(x, 0.98, -0.3), Vector3(0.12, 0.05, 0.1), Color("f4f6ff"))
	k.soft(b + Vector3(-0.8, 0.52, -0.05), Vector3(0.44, 0.09, 0.4), 0.04, Color("f4f6ff"))
	real.add(k)
	var flo := real.who("Flo", b + Vector3(0.2, 0.05, 0.02), 62, "sit")
	real.parts["flo"] = flo
	real.parts["you"] = real.who("You", Vector3(b.x + 1.62, low, 0.22), -78, "stand")


# ---------------------------------------------------------------- table two (dreams/orbit.gd, Sling)

const SPACE := 0.01

static func space(m: Orbit.Sling, r: Rect2) -> void:
	var real := Real.of(m, 0.0, SPACE, _space)
	var mid := r.get_center()
	var c := m._mid() - mid
	real.parts.egg.position = real.on_wall(c, 0.0)
	real.parts.egg.rotation.y = sin(m.t * 0.3) * 0.12
	for i in 8:
		var p: Node3D = real.parts["splat%d" % i]
		p.visible = i < mini(8, m._splats.size())
		if not p.visible: continue
		var q: Vector2 = m._splats[m._splats.size() - 1 - i]
		p.position = real.on_wall(c + q * 0.9, 0.3)
		p.rotation = Vector3(0, 0, -q.angle())
	var s := m._seat() - mid
	real.parts.table.position = real.on_wall(s, 0.4)
	real.parts.table.rotation.z = sin(m.t * 0.8) * 0.06
	for i in 2: real.parts["for%d" % i].visible = m.landed > i
	var a := m._pan() - mid
	real.parts.pan.position = real.on_wall(a, 0.4)
	real.parts.pan.rotation = Vector3(0.35, 0, -0.25 if m.fly == null else 0.35)
	var flap: Node3D = real.parts.cake
	flap.visible = m.landed < 2
	flap.position = real.on_wall((a + Vector2(0, -7)) if m.fly == null else (m.fly as Vector2) - mid, 0.42)
	flap.rotation = Vector3(0.35, 0, -0.25) if m.fly == null else Vector3(0.6 + m._air * 5.0, 0, -m._air * 7.0)
	real.parts.stars.rotation.z = m.t * 0.004
	real.put(r, mid)


static func _cake(k: Kit.Mesher, r: float) -> Kit.Mesher:
	return k.cyl(Vector3(0, -r * 0.16, 0), r * 0.96, r, r * 0.18, Color("b8703a"), 0, 0.05, 18).cyl(Vector3(0, r * 0.02, 0), r, r * 0.92, r * 0.12, Color("f0b866"), 0, 0.08, 18).soft(Vector3(0.0, r * 0.2, 0), Vector3(r * 0.5, r * 0.2, r * 0.5), r * 0.07, Color("fff0a0"), 0, 0.15)


static func _space(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-30, 46, 0)
	real.sun.light_energy = 1.1
	real.sun.light_color = Color("fff0dc")
	real.parts.env.ambient_light_color = Color("6a70b8")
	real.parts.env.ambient_light_energy = 0.65
	real.parts.env.background_color = Color("0c0c24")
	RealSets2._backdrop(real, Vector2(876, 436), Color("0a0c26"), Color("2c1c4e"), -14.0, 0.55)
	var s := Kit.Mesher.new()
	for i in 150: s.ball(Vector3(fposmod(sin(i * 12.99) * 4375.0, 10.0) - 5.0, fposmod(sin(i * 78.2) * 4375.0, 8.0) - 4.0, -13.0), Vector3.ONE * (0.012 + 0.009 * (i % 3)), [Color("fff4e0"), Color("c8d4ff"), Color("ffd8e8")][i % 3], 0, 0.8, 4, 6)
	real.add(s, "stars").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var e := Kit.Mesher.new() # breakfast, and it's got weather
	for i in 24:
		var a := i * TAU / 24.0
		e.ball(Vector3(cos(a) * 0.6, sin(a) * 0.6, -0.05), Vector3(0.26 + 0.03 * sin(i * 2.3), 0.26 + 0.03 * sin(i * 2.3), 0.15), Color("fff8ec"), 0, 0.12, 8, 12)
	e.ball(Vector3.ZERO, Vector3(0.74, 0.74, 0.24), Color("fffaf0"), 0, 0.12, 12, 28).ball(Vector3(0.06, -0.03, 0.12), Vector3(0.38, 0.38, 0.32), Color("ffb42c"), 0, 0.22, 12, 22).ball(Vector3(-0.08, 0.12, 0.38), Vector3(0.09, 0.07, 0.04), Color("fff0b8"), 0, 0.7, 6, 10)
	for i in 14: e.ball(Vector3(cos(i * 2.4) * (0.45 + 0.02 * i), sin(i * 2.4) * (0.45 + 0.02 * i), 0.18 - i * 0.008), Vector3.ONE * 0.014, Color("3a2a2a"), 0, 0, 4, 5)
	real.add(e, "egg")
	var o := Kit.Mesher.new()
	for i in 3: for j in 44: if j % 2: o.bar(Vector3(cos(j * TAU / 44), sin(j * TAU / 44), 0) * (1.3 + i * 0.44), Vector3(cos((j + 1) * TAU / 44), sin((j + 1) * TAU / 44), 0) * (1.3 + i * 0.44), 0.008, Color("7a80c0"), 0, 0.25, 4)
	real.add(o).position = Vector3(0.12, -0.0, -0.5)
	var t := Kit.Mesher.new() # and who's at it. They've been there a while
	t.cyl(Vector3(-0.04, -0.09, 0), 0.32, 0.32, 0.045, Color("f0e8d8"), 0, 0.05, 20).bar(Vector3(-0.04, -0.09, 0), Vector3(-0.04, -0.34, 0), 0.03, Color("a8a8b8")).cyl(Vector3(-0.04, -0.36, 0), 0.15, 0.1, 0.03, Color("a8a8b8"), 0, 0, 14)
	t.soft(Vector3(-0.3, 0.08, -0.05), Vector3(0.44, 0.5, 0.36), 0.17, Color("7268a8"), 0, 0.05, 8, 14).ball(Vector3(-0.17, 0.16, 0.05), Vector3(0.18, 0.16, 0.16), Color("9288c8"), 0, 0.05, 8, 14)
	for q: float in [-0.06, 0.06]: t.bar(Vector3(-0.15 + q - 0.028, 0.17, 0.205), Vector3(-0.15 + q + 0.028, 0.165, 0.205), 0.01, Color("1a1022"), 0, 0, 5)
	for q: float in [-0.1, 0.06]: t.bar(Vector3(-0.2 + q, 0.28, 0), Vector3(-0.24 + q * 1.4, 0.42, 0), 0.018, Color("9288c8"), 0, 0.05, 6).ball(Vector3(-0.24 + q * 1.4, 0.43, 0), Vector3.ONE * 0.036, Color("ffd0f0"), 0, 0.6, 6, 8)
	t.cyl(Vector3(0.34, -0.12, 0), 0.1, 0.1, 0.04, Color("c84a4a"), 0, 0, 14).bar(Vector3(0.34, -0.12, 0), Vector3(0.34, -0.34, 0), 0.02, Color("a8a8b8")).soft(Vector3(0.34, -0.02, 0), Vector3(0.24, 0.16, 0.2), 0.06, Color("a8683c")).ball(Vector3(0.34, 0.08, 0), Vector3(0.09, 0.05, 0.08), Color("a8683c")) # a coat, on a stool
	var table := real.add(t, "table")
	for i in 2:
		var p := Kit.show(_cake(Kit.Mesher.new(), 0.13).done())
		table.add_child(p)
		p.position = Vector3(-0.08 + i * 0.19, -0.02, 0.14)
		real.parts["for%d" % i] = p
	for i in 8: # where the others got to
		var n := real.add(_cake(Kit.Mesher.new().at(Vector3.ZERO, Vector3(0, 0, -90)), 0.17), "splat%d" % i)
		n.scale = Vector3.ONE
	real.add(Kit.Mesher.new().cyl(Vector3(0, -0.03, 0), 0.3, 0.36, 0.09, Color("4a4454"), 0, 0.05, 24).cyl(Vector3(0, 0.055, 0), 0.32, 0.32, 0.008, Color("2c2834"), 0, 0, 24).bar(Vector3(-0.3, 0.02, 0), Vector3(-0.66, -0.06, 0), 0.045, Color("7a4a34"), 0, 0, 9), "pan")
	real.add(_cake(Kit.Mesher.new(), 0.22), "cake")


# ---------------------------------------------------------------- over they go (dreams/train.gd, Nod)

const OVER := 0.0095

static func sheep(m: Mini, k: float, n: int, x: float, y: float) -> void:
	var real := Real.of(m, 12.0, OVER, _over)
	var s: Node3D = real.parts.sheep
	s.position = real.on_wall(Vector2(x, y) * 1.7, 0.0)
	s.rotation.z = -(k - 0.5) * 0.9
	for i in 4: s.get_child(i + 2).rotation.z = sin(k * 14.0 + i * 1.6) * 0.5
	s.get_child(1).visible = n == 1 # very smart
	real.fill(m.size / 2)


static func _over(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-40, 34, 0)
	real.sun.light_color = Color("c0c8ff")
	real.sun.light_energy = 0.7
	real.parts.env.ambient_light_color = Color("8088c8")
	real.parts.env.ambient_light_energy = 0.66
	real.parts.env.background_color = Color("141838")
	var low := real.on_wall(Vector2(0, 89) * 1.7, 0.4).y
	RealSets2._backdrop(real, Vector2(2400, 1400), Color("121638"), Color("5a4a88"), -22.0, 0.55)
	var f := Kit.Mesher.new()
	for i in 120: f.ball(Vector3(fposmod(sin(i * 12.99) * 4375.0, 22.0) - 11.0, real.on_wall(Vector2(0, -20 - fposmod(sin(i * 78.2) * 4375.0, 520.0)), -21.0).y, -21.0), Vector3.ONE * (0.02 + 0.012 * (i % 3)), Color("fff4e0"), 0, 0.8, 4, 6)
	f.ball(real.on_wall(Vector2(-380, -230), -20.8), Vector3(0.6, 0.6, 0.06), Color("fff4d0"), 0, 1.0, 12, 24)
	for i in 12: f.ball(Vector3(-11.0 + i * 2.0, low - 0.2, -8.4 + (i % 2) * 0.6), Vector3(1.9, 1.3 + 0.5 * sin(i * 2.7), 0.8), Color("3a4a78").lightened(0.04 * (i % 3)), 0, 0.08, 8, 16)
	real.add(f).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new().box(Vector3(0, low - 0.1, 3.2), Vector3(34, 0.2, 22), Color("3a6a5c"), 6)
	for i in 60: k.at(Vector3(fposmod(sin(i * 12.99) * 437.0, 20.0) - 10.0, low, 3.5 - fposmod(sin(i * 78.2) * 437.0, 12.0)), Vector3(0, i * 40, 0)); Props.build("tuft", k, {})
	k.at()
	for i in 24: if absi(i - 12) > 1: k.box(Vector3(-10.0 + i * 0.85, low + 0.42, 0.0), Vector3(0.09, 0.84, 0.09), Color("d8d0e0")) # the rest of it's an ordinary one
	for q: float in [-1.0, 1.0]: for y: float in [0.34, 0.66]: k.box(Vector3(q * 6.45, low + y, 0.0), Vector3(9.8, 0.09, 0.05), Color("e8e0f0"))
	var red := Color("d85450") # it's a fence. Don't tell it that it's a sofa
	var dn := 0.0
	k.soft(Vector3(0, low + 0.55, -0.25), Vector3(2.7, 0.95, 0.34), 0.14, red).soft(Vector3(0, low + 0.3, 0.15), Vector3(2.7, 0.34, 0.8), 0.1, red.darkened(0.12))
	for q: float in [-1.0, 1.0]: k.soft(Vector3(q * 0.62, low + 0.5, 0.2), Vector3(1.2, 0.2, 0.74), 0.09, red.lightened(0.08)).soft(Vector3(q * 1.42, low + 0.44, 0.1), Vector3(0.36, 0.74, 0.92), 0.16, red.darkened(0.06)).cyl(Vector3(q * 1.35, low, 0.4), 0.04, 0.05, 0.12, Color("6a4028"), 0, 0, 8)
	real.add(k)
	var s := Node3D.new()
	real.root.add_child(s)
	real.parts["sheep"] = s
	var w := Kit.Mesher.new()
	var u := 1.7 * OVER
	for i in 26: w.ball(Vector3(cos(i * 2.4) * 34 * u * sqrt((i + 1) / 26.0), sin(i * 2.4) * 15 * u * sqrt((i + 1) / 26.0), sin(i * 1.3) * 0.14), Vector3.ONE * 19 * u, Color("f8f4ea").darkened(0.03 * (i % 3)), 0, 0.08, 7, 11)
	var ink := Color("3a3444")
	w.soft(Vector3(52 * u, 10 * u, 0), Vector3(34, 32, 26) * u, 10 * u, ink).ball(Vector3(40 * u, 24 * u, 0), Vector3(12, 9, 12) * u, Color("fffaf0"), 0, 0.08, 6, 9)
	for z: float in [-1.0, 1.0]: w.ball(Vector3(40 * u, 13 * u, z * 17 * u), Vector3(9, 4, 6) * u, ink).ball(Vector3(58 * u, 15 * u, z * 11 * u), Vector3.ONE * 4.5 * u, Color.WHITE, 0, 0.5, 7, 10).ball(Vector3(60 * u, 15 * u, z * 14 * u), Vector3.ONE * 2.4 * u, Color("1c1424"), 0, 0, 5, 7)
	s.add_child(Kit.show(w.done()))
	s.add_child(Kit.show(Kit.Mesher.new().cyl(Vector3(50 * u, 28 * u, 0), 19 * u, 19 * u, 2.5 * u, Color("e8b050"), 0, 0.1, 18).cyl(Vector3(50 * u, 30 * u, 0), 11 * u, 10 * u, 20 * u, Color("e8b050"), 0, 0.1, 16).cyl(Vector3(50 * u, 31 * u, 0), 11.4 * u, 11.4 * u, 5 * u, Color("c04848"), 0, 0.1, 16).done()))
	for i in 4:
		var l := Kit.show(Kit.Mesher.new().bar(Vector3.ZERO, Vector3(0, -26 * u, 0), 4 * u, ink, 0, 0, 8).done())
		s.add_child(l)
		l.position = Vector3((-22 + (i / 2) * 42) * u, -22 * u, (0.12 if i % 2 else -0.12))


# ---------------------------------------------------------------- two hills (dime.gd)

const FAR_OFF := 0.01 # to a dot of the valley, whatever it's looked at through

static func valley(m: Dime, r: Rect2) -> void:
	var z := 0.75 if m.o.has("far") else 0.44 if m.o.has("all") else 1.6
	var eye := Vector2(810, 540) if m.o.has("far") else Vector2(1070, 580) if m.o.has("all") else m.at
	var real := Real.of(m, 0.0, FAR_OFF / z, _valley_.bind(m))
	var u := FAR_OFF
	var step := Dime.CELL / 4.0
	var know: float = clampf((m.t - 0.8) / 2.8, 0.0, 1.0) if m.o.has("all") else 0.0 # it goes across like somebody pulling a cover straight
	var y0 := m.top(0.0)
	for i in 136: # it's all of it breathing, so it's all of it moving
		var y1 := m.top((i + 1) * step)
		var s: MeshInstance3D = real.parts["strip%d" % i]
		s.transform = Transform3D(Basis(Vector3(1, (y0 - y1) / step, 0), Vector3.UP, Vector3.BACK), Vector3(i * step * u, -y0 * u, 0))
		if know > 0.0: s.mesh = real.parts["%s%d" % ["cloth" if i / 4 < know * 35.0 else "rock", i]]
		y0 = y1
	var lean := m.breath() * (0.3 if m.o.has("all") else 0.07)
	for q: Array in real.parts.pines:
		q[0].position = Vector3(q[1] * u, -(m.top(q[1]) + q[2]) * u, q[2] / 62.0 * 0.25 + 0.16)
		q[0].rotation.z = -lean
	for q: Array in real.parts.homes: q[0].position = Vector3(q[1] * u, -(m.top(q[1]) + q[2]) * u, 0.3 + q[2] * 0.012)
	for i in 16:
		var k := fposmod(i / 16.0 + m.t * 0.045, 1.0)
		var p: Node3D = real.parts["puff%d" % i]
		p.position = Vector3((1905 + sin(i * 2.4) * (30 + k * 90)) * u, -(720 - k * 330) * u, -0.6 - i * 0.05)
		p.scale = Vector3.ONE * (0.26 + k * 0.44) * smoothstep(1.0, 0.72, k)
	var goat: Node3D = real.parts.goat
	goat.visible = not m.o.has("far") and (m.o.has("all") or m.seen.size() >= 2)
	if goat.visible: # it's only just wandered up
		var trot := 0.0 if m.o.has("all") or m.seen.has("goat") else maxf(0.0, 1.0 - (m.t - float(m.seen.values().max())) / 2.6)
		goat.position = Vector3((812 - trot * 60.0) * u, -m.top(812 - trot * 60.0) * u, 0.1)
		goat.rotation.z = sin(m.t * 14.0) * 0.06 * float(trot > 0.0)
	real.put(r, r.get_center() - eye * z)


static var _strips := {} # they take a moment to make, and it's looked at three times

## One slice of the two hills, as they are or with the cover on.
static func _strip(m: Dime, kind: String, i: int) -> Mesh:
	var id := "%s%d%s" % [kind, i, "far" if m.o.has("far") else ""]
	if _strips.has(id): return _strips[id]
	var u := FAR_OFF
	var step := Dime.CELL / 4.0
	var x := i * step
	var tip := clampf((m.top(x + step) - m.top(x)) / step, -2.0, 2.0) * 0.42
	var k := Kit.Mesher.new()
	for j in 13:
		var c := Color(Dime.ROCK[j % Dime.ROCK.size()])
		var col := i / 4
		if kind == "cloth": c = Color(Dime.PATCH[(col * 4 + j * 2 + (col / 3 + j) * (j / 2) % 3) % Dime.PATCH.size()]).darkened(0.08)
		var round_ := 0.16 if j == 0 else 0.0 # over the top, and away
		var n0 := Vector3(tip, 0.9 if j == 0 else 0.42, 1.0).normalized()
		var n1 := Vector3(tip, 0.42, 1.0).normalized()
		var y := -j * 62.0 * u
		var y2 := -(j + 1) * 62.0 * u - 0.01
		var w := step * u + 0.004
		var z := j * 0.25 - round_
		var z2 := (j + 1) * 0.25
		var pat := Vector2(15 if kind == "cloth" else 13, 0.05)
		k.tri(Vector3(0, y, z), Vector3(w, y, z), Vector3(w, y2, z2), n0, n0, n1, c, Vector2(x * u, y), Vector2(x * u + w, y), Vector2(x * u + w, y2), pat)
		k.tri(Vector3(0, y, z), Vector3(w, y2, z2), Vector3(0, y2, z2), n0, n1, n1, c, Vector2(x * u, y), Vector2(x * u + w, y2), Vector2(x * u, y2), pat)
		if kind == "cloth": # the stitches
			if j > 0: k.bar(Vector3(w * 0.15, y, z + 0.02), Vector3(w * 0.75, y, z + 0.02), 0.014, Color("fff4dc"), 0, 0.25, 4)
			if i % 4 == 0: for q in 4: k.bar(Vector3(0, lerpf(y, y2, 0.08 + q * 0.25), lerpf(z, z2, 0.08 + q * 0.25) + 0.02), Vector3(0, lerpf(y, y2, 0.22 + q * 0.25), lerpf(z, z2, 0.22 + q * 0.25) + 0.02), 0.012, Color("fff4dc"), 0, 0.25, 4)
	if not m.o.has("far") and x >= 520.0 and x < 696.0: # the crease, which is a fold in the top of something
		var at := func(q: float) -> float: return -(26.0 + sin((q - 525.0) / 15.5 * 0.9) * 5.0) * u
		k.bar(Vector3(0, at.call(x), 0.13), Vector3(step * u, at.call(x + step), 0.13), 0.035, Color("6a2c34"), 0, 0, 5).bar(Vector3(0, at.call(x) - 0.06, 0.16), Vector3(step * u, at.call(x + step) - 0.06, 0.16), 0.022, Color("ffd0a0"), 0, 0.15, 5)
	_strips[id] = k.done()
	return _strips[id]


## While somebody's still talking, a few at a time, so that it's there when you look.
static func valley_soon(o: Dictionary) -> void:
	var m := Dime.new(o)
	for i in 136:
		for kind: String in ["rock", "cloth"] if o.has("all") else ["rock"]: _strip(m, kind, i)
		if i % 4 == 3: await Engine.get_main_loop().process_frame
	m.free()


static func _valley_(real: Real, m: Dime) -> void:
	var u := FAR_OFF
	var day: bool = m.o.has("far") and G.hour < 18.0 # the other two are only ever at sundown
	real.sun.rotation_degrees = Vector3(-34, -46, 0)
	real.sun.light_color = Color("fff0d8") if day else Color("ffb888")
	real.sun.light_energy = 1.0
	real.parts.env.ambient_light_color = Color("a8b4d0") if day else Color("a080b0")
	real.parts.env.ambient_light_energy = 0.72
	var b := Kit.Mesher.new()
	for i in 30: b.box(Vector3(11.0, -(i * 26 - 60) * u, -12.0), Vector3(40, 0.27, 0.05), Color("5a9ad0" if day else "3a3070").lerp(Color("f4e4c0" if day else "f49a68"), clampf(i / 25.0, 0.0, 1.0)), 0, 0.75)
	b.box(Vector3(11.0, -11.0, -12.0), Vector3(40, 7.0, 0.05), Color("f4e4c0" if day else "f49a68"), 0, 0.75)
	if not day: for i in 60: b.ball(Vector3(fposmod(sin(i * 12.99) * 4375.0, 23.0), 0.6 - fposmod(sin(i * 78.2) * 4375.0, 3.6), -11.8), Vector3.ONE * (0.016 + 0.008 * (i % 3)), Color("fff2d8"), 0, 0.9, 4, 6)
	b.ball(Vector3(16.6, -3.3, -11.7), Vector3(0.36, 0.36, 0.05), Color("fff4d8"), 0, 1.2, 10, 20)
	for i in 16: b.ball(Vector3(i * 1.6 - 1.0, -6.9, -11.0 + (i % 2)), Vector3(1.5, 0.9 + 0.5 * absf(sin(i * 2.7)), 0.5), Color("9ab0c0" if day else "a05a70").lightened(0.05 * (i % 3)), 0, 0.2, 7, 14)
	b.box(Vector3(19.31, -9.9, -0.4), Vector3(1.24, 7.0, 0.2), Color("1c1430")).box(Vector3(21.9, -9.75, 0.2), Vector3(4.0, 7.0, 0.6), Color("6a3a54"))
	real.add(b).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var step := Dime.CELL / 4.0
	for i in 136:
		for kind: String in ["rock", "cloth"] if m.o.has("all") else ["rock"]: real.parts["%s%d" % [kind, i]] = _strip(m, kind, i)
		var s := Kit.show(real.parts["rock%d" % i])
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.root.add_child(s)
		real.parts["strip%d" % i] = s
	var tree := Kit.Mesher.new().cyl(Vector3(0, -0.06, 0), 0.025, 0.025, 0.12, Color("5a3a30"), 0, 0, 5)
	for i in 3: tree.cyl(Vector3(0, i * 0.1, 0), 0.115 - i * 0.026, 0.01, 0.17, Color("356050").lightened(0.05 * i), 0, 0, 8)
	var pine := tree.done()
	var pines := []
	for i in 46: # pines
		var x := 20.0 + i * 41.0
		if absf(x - 610) > 130 and absf(x - 1010) > 260: pines.append([null, x, 130 + fmod(i * 53.0, 190.0), 0.9])
	if not m.o.has("far"): # and in rows. The hem's the row that turns a corner
		for i in 13: pines.append([null, 890 + i * 18.5, 200.0, 1.0])
		for i in 9: pines.append([null, 1112.0, 200.0 + i * 24, 1.0])
	for q: Array in pines:
		q[0] = Kit.show(pine)
		q[0].scale = Vector3.ONE * q[3]
		real.root.add_child(q[0])
	real.parts["pines"] = pines
	var homes := []
	if not m.o.has("far"): # everybody. From the fence, they're behind you
		for i in 15:
			var wall := Color(["8a5a6a", "6a7088", "8a7a68"][i % 3])
			var h := Kit.show(Kit.Mesher.new().box(Vector3(0, 0.07, 0), Vector3(0.22, 0.18, 0.18), wall).gable(Vector3(0, 0.15, 0), Vector3(0.29, 0.11, 0.24), Color("b04040"), 0, wall).box(Vector3(-0.01, 0.07, 0.092), Vector3(0.09, 0.075, 0.01), Color("ffe08a"), 0, 1.0).done())
			real.root.add_child(h)
			homes.append([h, 1270.0 + i * 31.0, 6.0 + (i % 3) * 13])
	real.parts["homes"] = homes
	var puff := Kit.Mesher.new().ball(Vector3.ZERO, Vector3(1, 1, 0.5), Color("f4dcea"), 0, 0.3, 8, 14).done()
	for i in 16: # what it breathes out
		var p := Kit.show(puff)
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.root.add_child(p)
		real.parts["puff%d" % i] = p
	var white := Color("fbf4e6")
	var g := Kit.Mesher.new().soft(Vector3(0, 0.16, 0), Vector3(0.29, 0.15, 0.13), 0.05, white, 0, 0.3).soft(Vector3(0.17, 0.28, 0), Vector3(0.16, 0.12, 0.1), 0.035, white, 0, 0.3).bar(Vector3(-0.13, 0.2, 0), Vector3(-0.19, 0.27, 0), 0.018, white).bar(Vector3(0.21, 0.24, 0), Vector3(0.2, 0.15, 0), 0.016, white, 0, 0, 6, 0.004).ball(Vector3(0.19, 0.295, 0.052), Vector3.ONE * 0.014, Color("181018"), 0, 0, 5, 6)
	for x: float in [-0.1, 0.09]: for z: float in [-0.035, 0.035]: g.bar(Vector3(x, -0.01, z), Vector3(x, 0.12, z), 0.018, Color("d0c0a8"), 0, 0, 6)
	for z: float in [-0.025, 0.025]: g.bar(Vector3(0.15, 0.33, z), Vector3(0.08, 0.43, z), 0.016, Color("9a8870"), 0, 0, 6, 0.005)
	real.add(g, "goat")
