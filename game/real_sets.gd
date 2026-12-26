class_name RealSets
## The places the small games happen in, one after another. What a game needs moved is kept in Real.parts.

# ---------------------------------------------------------------- plates, a long way out (small3.gd, Carry)

const WALK := 0.0103 # meters to a dot

## You with a tray, `way` dots along. Gives back where your feet are on the page.
static func carry(m: Mini, r: Rect2, way: float, v: float, slop: float, ouch: float, n: int, every: float) -> Vector2:
	var real := Real.of(m, 22.0, WALK, _sea.bind(n, every))
	var from := r.get_center() + Vector2(0, 112)
	var along := way * WALK
	real.parts.plates.position.x = -along
	real.parts.hills.position.x = -fposmod(along * 0.12, 3.8)
	for i in 3: real.parts["glint%d" % i].position.x = -fposmod(along * (0.35 + i * 0.2), 6.0)
	real.parts.reeds.position.x = -fposmod(along * 1.35, 5.0)
	var you: Person = real.parts.you
	you.speed = v * 3.4
	var tray: Node3D = real.parts.tray
	tray.rotation.z = -slop * 0.16 + sin(ouch * 30.0) * 0.05 * ouch
	tray.position.y = 0.96 + absf(sin(m.get("walk"))) * 0.03
	for i in tray.get_child_count(): if i > 0: tray.get_child(i).rotation.z = -slop * 0.08 + sin(m.t * 19.0 + i) * 0.05 * absf(slop) + sin(ouch * 30.0 + i) * 0.3 * ouch
	real.put(r, from)
	return from + Vector2(you.position.x / WALK, 0.2 * real.cs / WALK)


static func _sea(real: Real, n: int, every: float) -> void:
	real.sun.rotation_degrees = Vector3(-16, 62, 0)
	real.sun.light_color = Color("ffb080")
	real.sun.light_energy = 1.15
	real.parts.env.ambient_light_color = Color("8a80b8")
	real.parts.env.ambient_light_energy = 0.75
	var s := Kit.Mesher.new()
	for i in 16: s.box(Vector3(0, -4.4 + i * 0.42, -16), Vector3(40, 0.44, 0.1), Color("e89a78").lerp(Color("2a3470"), i / 15.0), 0, 0.85)
	s.ball(Vector3(1.2, -3.3, -15.6), Vector3(0.55, 0.55, 0.1), Color("ffe0a0"), 0, 1.3, 8, 20)
	for i in 13: s.box(Vector3(0, -0.6, 5.0 - i * 1.0), Vector3(40, 0.1, 1.0), Color("35508e").lerp(Color("d08a88"), pow(i / 12.0, 1.4)), 0, 0.12)
	for i in 9: s.box(Vector3(1.2 + sin(i * 2.0) * 0.25, -0.535, -6.8 + i * 0.75), Vector3(0.75 - i * 0.05, 0.012, 0.10), Color("ffe6b0"), 0, 0.8)
	real.add(s).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h := Kit.Mesher.new()
	for i in 12: h.ball(Vector3(-9.5 + i * 1.9 + (i % 2) * 0.3, -4.6, -14.6 - (i % 2) * 0.5), Vector3(1.5, 0.75 + (i % 2) * 0.5, 0.4), Color("6a5a8a").lightened((i % 2) * 0.10), 0, 0, 8, 16) # they go by in twos, so it's the same again after 3.8
	real.add(h, "hills").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for g in 3:
		var k := Kit.Mesher.new()
		for i in 60: k.box(Vector3(fmod(i * 3.77, 6.0) + (i % 3) * 6.0 - 7.0, -0.54, [-4.5, -0.5, 3.0][g] + fmod(i / 3 * 1.93, 3.0) - 1.5), Vector3(0.2 + (i / 3 % 4) * 0.12, 0.012, 0.04), Color("ffd8c4"), 0, 0.25)
		real.add(k, "glint%d" % g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := Kit.Mesher.new()
	var wide := every * WALK
	var big := wide / 2.0 - 0.02
	var first := -1.52
	var blue := Color("3a62b8")
	for i in 8: # a plate each, with a rim to get over
		var x := first + (i + 0.5) * wide - wide * 0.0
		p.cyl(Vector3(x, -0.44, 0), big * 0.7, big, 0.16, Color("e8ecf4"), 0, 0, 30).cyl(Vector3(x, -0.28, 0), big, big, 0.05, blue, 0, 0, 30).cyl(Vector3(x, -0.265, 0), big - 0.09, big - 0.13, 0.05, Color("f8f6ee"), 0, 0, 30).cyl(Vector3(x, -0.215, 0), big * 0.68, big * 0.68, 0.012, Color("e4e6ee"), 0, 0, 26)
		for k in 16: p.ball(Vector3(x + cos(k * TAU / 16) * big * 0.82, -0.21, sin(k * TAU / 16) * big * 0.82), Vector3(0.09, 0.02, 0.09), blue, 0, 0, 4, 8)
	real.add(p, "plates")
	var w := Kit.Mesher.new()
	for i in 16: # reeds, nearer than you are. The same again after 5
		var x := -7.0 + i * 1.25
		for k in 3: w.bar(Vector3(x + k * 0.13, -0.7, 3.6 + (i % 2) * 0.4), Vector3(x - 0.1 + k * 0.2, 0.2 + k * 0.18 + (i % 4) * 0.1, 3.6), 0.035, Color("2c4a4a"), 0, 0, 4, 0.012)
		if i % 2: w.bar(Vector3(x + 0.25, 0.35, 3.6), Vector3(x + 0.26, 0.62, 3.6), 0.06, Color("6a4430"))
		if i % 4 == 0: w.cyl(Vector3(x + 0.7, -0.52, 3.0), 0.45, 0.45, 0.03, Color("4a8a6a"), 0, 0, 12).ball(Vector3(x + 0.8, -0.42, 3.0), Vector3(0.14, 0.1, 0.14), Color("ffb0c8"))
	real.add(w, "reeds")
	real.parts["you"] = real.who("You", Vector3(first, -0.2, 0), 78, "hold")
	var t := Node3D.new()
	t.position = Vector3(first + 0.95, 0.96, 0.12)
	real.root.add_child(t)
	real.parts["tray"] = t
	t.add_child(Kit.show(Kit.Mesher.new().soft(Vector3.ZERO, Vector3(1.5, 0.05, 0.62), 0.025, Color("d8dee8")).done()))
	var cup := Kit.Mesher.new().cyl(Vector3.ZERO, 0.09, 0.12, 0.02, Color("dfe6f4"), 0, 0, 12).cyl(Vector3(0, 0.02, 0), 0.05, 0.085, 0.13, Color("fbfaf4"), 0, 0, 12).cyl(Vector3(0, 0.08, 0), 0.078, 0.082, 0.022, blue, 0, 0, 12).cyl(Vector3(0, 0.148, 0), 0.072, 0.072, 0.006, Color("a8683a"), 0, 0, 12).done()
	for i in n: # as many as go along, and the rest on top
		var row := 0 if i < 6 else 1
		var many := mini(6, n) if row == 0 else n - 6
		var q := Kit.show(cup)
		t.add_child(q)
		q.position = Vector3(((i if row == 0 else i - 6) - (many - 1) / 2.0) * 0.23, 0.03 + row * 0.19, (0.12 if i % 2 else -0.08) if row == 0 else 0.03)


# ---------------------------------------------------------------- the front of the motel (works.gd, Paint)

const BRUSH := 0.00725

static func wall(m: Mini, w: Rect2, c: Color) -> void:
	var p := m as Works.Paint
	var real := Real.of(m, 11.0, BRUSH, _front.bind(w.size, c))
	var mid := w.size / 2
	real.parts.roller.position = real.on_wall(p.at - mid, 0.11)
	real.parts.snail.position = real.on_wall(p.snail + Vector2(0, 16) - mid, 0.12)
	real.parts.snail.rotation_degrees.y = 90.0 * p.way
	if real.parts.get("done", -1) != p.done:
		real.parts["done"] = p.done
		var k := Kit.Mesher.new()
		var one := real.on_wall(Vector2(20, -20)) * Vector3(1, 1, 0)
		for j in Works.Paint.H:
			for i in Works.Paint.W:
				if not p.wet[j * Works.Paint.W + i]: continue
				var a := real.on_wall(Vector2(i * 20, j * 20 + 20) - mid, 0.006)
				k.quad(a, a + Vector3(one.x, 0, 0), a + one, a + Vector3(0, one.y, 0), c, 9, 0.0, Vector2(a.x, a.y))
		real.parts.paint.mesh = k.done()
	real.put(w, w.get_center())


static func _front(real: Real, s: Vector2, c: Color) -> void:
	real.sun.rotation_degrees = Vector3(-38, 34, 0)
	real.sun.light_color = Color("ffe8c8")
	real.sun.light_energy = 1.35
	real.parts.env.ambient_light_color = Color("a8b0c8")
	real.parts.env.ambient_light_energy = 0.7
	var low := real.on_wall(Vector2(0, s.y / 2)).y # the ground's just at the bottom of the picture
	var k := Kit.Mesher.new()
	k.box(Vector3(0, 0, -0.1), Vector3(9, 4.4, 0.2), Color("b0a08c"), 9).box(Vector3(0, low - 0.05, 3), Vector3(12, 0.1, 6.2), Color("8a7a4a"), 6)
	for x: float in [-2.86, 2.86]: k.box(Vector3(x, 0, 0.03), Vector3(0.12, 4.4, 0.1), Color("8a6a50"), 1)
	for i in 34: k.box(Vector3(fmod(i * 1.37, 5.4) - 2.7, low + 0.2 + fmod(i * 0.83, 2.5), 0.002), Vector3(0.12 + (i % 3) * 0.1, 0.07, 0.01), Color("8f806e"))
	real.add(k)
	var g := Kit.Mesher.new()
	for i in 26:
		g.at(Vector3(-2.9 + i * 0.235, low, 0.2 + (i % 3) * 0.12), Vector3(0, i * 40, 0))
		Props.build("tuft", g, {})
	g.at()
	var pot := Vector3(2.35, low, 0.6)
	g.cyl(pot, 0.19, 0.2, 0.32, Color("c4ccd0"), 0, 0, 16).cyl(pot + Vector3(0, 0.3, 0), 0.18, 0.18, 0.025, c, 0, 0, 16).bar(pot + Vector3(-0.2, 0.3, 0), pot + Vector3(0, 0.5, 0), 0.012, Color("5a5a60")).bar(pot + Vector3(0, 0.5, 0), pot + Vector3(0.2, 0.3, 0), 0.012, Color("5a5a60"))
	real.add(g)
	var paint := MeshInstance3D.new()
	paint.material_override = Kit.solid
	real.root.add_child(paint)
	real.parts["paint"] = paint
	real.parts["snail"] = real.prop("m_snail", Vector3.ZERO, 90, {}, 0.42)
	var q := Kit.Mesher.new()
	var tin := Color("b8c0c4")
	q.bar(Vector3(-0.36, 0, 0), Vector3(0.36, 0, 0), 0.1, c.lightened(0.12), 15, 0, 12).bar(Vector3(0.36, 0, 0), Vector3(0.45, 0, 0.03), 0.015, tin).bar(Vector3(0.45, 0, 0.03), Vector3(0.45, -0.18, 0.11), 0.015, tin).bar(Vector3(0.45, -0.18, 0.11), Vector3(0.0, -0.2, 0.13), 0.015, tin).bar(Vector3(0.0, -0.18, 0.13), Vector3(0.05, -0.62, 0.31), 0.035, Color("d8903a"))
	real.add(q, "roller")
