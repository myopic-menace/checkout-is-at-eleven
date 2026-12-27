class_name RealSets7
## The ones that go with a favor (see real_sets.gd): a desk to be in charge at, some grass with a can under it, three holes, a lot of wires, a road and a machine.


## Whatever's needed only now and then, made the first time it is.
static func part(real: Real, name_: String, make: Callable) -> Node3D:
	if not real.parts.has(name_):
		var n: Node3D = make.call()
		if n and not n.get_parent(): real.root.add_child(n)
		real.parts[name_] = n
	return real.parts[name_]


static func scatter(i: int, by: float) -> float: return fposmod(sin(i * by) * 4375.0, 1.0)


## Something that's been drawn round by hand: a flat patch, with a wobble to it.
static func patch(k: Kit.Mesher, at: Vector3, wide: float, deep: float, lean: float, c: Color, glow := 0.0) -> void:
	var rim: Array[Vector3] = []
	for i in 18:
		var a := i * TAU / 18.0
		rim.append(at + Vector3(cos(a) * wide, 0, sin(a) * deep) * (1.0 + sin(a * 3.0 + lean * 5.0) * 0.12 + sin(a * 5.0 + lean * 9.0) * 0.07))
	for i in 18: k.tri(at, rim[i], rim[(i + 1) % 18], Vector3.UP, Vector3.UP, Vector3.UP, c, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))


# ---------------------------------------------------------------- in charge (favors/boss.gd, Stamp)

const DESK := 0.0085

static func desk(m: Mini, r: Rect2, paper: Vector2) -> void:
	var real := Real.of(m, 20.0, DESK, _desk)
	var mid := r.position + Vector2(438, 218)
	real.parts.paper.position = real.on_wall(paper - mid, 4.15)
	var pink: bool = m.mine()
	real.parts.band0.visible = not pink
	real.parts.band1.visible = pink
	for i in 2:
		var hit: float = clampf(m.down / 0.3, 0.0, 1.0) if (i == 1) == m.yes else 0.0
		real.parts["stamp%d" % i].position.y = 0.42 * (1.0 - hit * hit)
	var n: int = m.n
	for i in range(1, m.ALL.size()): # they shuffle up
		var place := i - n - 1
		var name_ := "one%d" % i
		if place < 0 or place > 6:
			if real.parts.get(name_): real.parts[name_].visible = false
			continue
		var p: Person = part(real, name_, func() -> Person: return real.who(m.ALL[i][0], Vector3(9, 0, 0), -10))
		if not p: continue
		var to: Vector3 = real.on_wall(Vector2(376 - place * 122, 0), -1.0 - (place % 2) * 0.35)
		to.y = -1.0
		p.visible = true
		p.position = to if p.position.x > 8.5 else p.position.move_toward(to, 0.03)
		p.speed = 1.2 if p.position.distance_to(to) > 0.05 else 0.0
	real.put(r, mid)


static func _desk(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-48, 32, 0)
	real.sun.light_energy = 0.8
	real.parts.env.ambient_light_color = Color("a8a4b0")
	var k := Kit.Mesher.new().box(Vector3(0, 1.2, -2.6), Vector3(10, 6, 0.1), Color("3a7a72"), 9).box(Vector3(0, -0.25, -2.53), Vector3(10, 1.5, 0.05), Color("7a4a2c"), 1).box(Vector3(0, 0.52, -2.5), Vector3(10, 0.07, 0.1), Color("9a6440"))
	k.box(Vector3(0, -1.05, -0.8), Vector3(10, 0.1, 4.0), Color("a87a5a"), 1).box(Vector3(0, -0.99, -1.1), Vector3(9, 0.02, 0.9), Color("a83a44"), 15)
	for x: float in [-2.6, 2.6]: # it was the council's
		k.box(Vector3(x, 2.0, -2.52), Vector3(1.3, 1.5, 0.05), Color("f0e4d0")).box(Vector3(x, 2.0, -2.49), Vector3(1.12, 1.32, 0.03), Color("a8d8ec"), 0, 0.7).box(Vector3(x, 2.0, -2.46), Vector3(0.05, 1.32, 0.03), Color("f0e4d0"))
	k.box(Vector3(0, -0.09, 3.0), Vector3(9.4, 0.18, 5.2), Color("8a5634"), 1).box(Vector3(0, -0.02, 0.42), Vector3(9.5, 0.12, 0.1), Color("a87048"))
	k.box(Vector3(0, 0.005, 2.9), Vector3(3.7, 0.015, 2.6), Color("2f6a4a"), 15).box(Vector3(0, 0.003, 2.9), Vector3(3.9, 0.012, 2.8), Color("c89a50")) # a blotter
	for q: Array in [[-3.35, Color("c83a3a")], [3.35, Color("2a9a5a")]]: # and ink, one of each
		var at := real.at(Vector2(-326 if q[0] < 0 else 326, 122))
		k.soft(at + Vector3(0, 0.03, 0), Vector3(1.25, 0.07, 1.0), 0.03, Color("2a2430")).box(at + Vector3(0, 0.07, 0), Vector3(1.05, 0.02, 0.8), (q[1] as Color).darkened(0.15), 15)
	var pen := real.at(Vector2(262, 196))
	k.cyl(pen, 0.16, 0.18, 0.34, Color("4a6a9a"), 0, 0, 14)
	for i in 3: k.bar(pen + Vector3(-0.05 + i * 0.05, 0.1, 0), pen + Vector3(-0.16 + i * 0.16, 0.62, -0.05), 0.025, [Color("f0c040"), Color("d84a3a"), Color("e8e0d0")][i], 0, 0, 6)
	var in_ := real.at(Vector2(-262, 200))
	for i in 4: k.at(in_ + Vector3(0, 0.03 + i * 0.03, 0), Vector3(0, i * 9 - 14, 0)).box(Vector3.ZERO, Vector3(0.62, 0.02, 0.8), Color("fff4dc").darkened(0.05 * (i % 2))).at()
	real.add(k)
	var s := Vector2(440, 250) * DESK * Vector2(1.0, 1.0 / real.cs)
	var paper := real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3(s.x, s.y, 0.04), Color("fff8e4"), 0, 0.22).box(Vector3(0, -s.y / 2 - 0.05, -0.06), Vector3(s.x * 0.8, 0.12, 0.4), Color("6a4228"), 1), "paper")
	for i in 2:
		var b := Kit.show(Kit.Mesher.new().box(Vector3(0, s.y / 2 - 20 * DESK / real.cs, 0.03), Vector3(s.x, 40 * DESK / real.cs, 0.01), [Color("d8c8a0"), Color("f0b8c8")][i], 0, 0.2).done())
		paper.add_child(b)
		real.parts["band%d" % i] = b
	for i in 2:
		var c: Color = [Color("c83a3a"), Color("2a9a5a")][i]
		var st := real.add(Kit.Mesher.new().soft(Vector3(0, 0.13, 0), Vector3(0.95, 0.24, 0.62), 0.05, c).cyl(Vector3(0, 0.24, 0), 0.13, 0.09, 0.42, Color("c89a60"), 1, 0, 14).ball(Vector3(0, 0.78, 0), Vector3(0.23, 0.2, 0.23), Color("e0b27a"), 0, 0.08, 9, 16), "stamp%d" % i)
		st.position = real.at(Vector2(-326 if i == 0 else 326, 122))


# ---------------------------------------------------------------- under the grass (favors/holes.gd, Dig)

const LAWN := 0.0095

static func lawn(m: Mini, r: Rect2) -> void:
	var real := Real.of(m, 58.0, LAWN, _lawn.bind(m))
	var mid := r.position + Vector2(438, 218)
	for c: Vector2i in m.dug: # each as it comes
		var at: Vector2 = m._cell(c).get_center() + Vector2(-4, 4) - mid
		var here := real.at(at)
		part(real, "hole%s" % c, func() -> Node3D: return _hole(real, here, sin(c.x * 3.1 + c.y * 1.7), m.dug[c]))
		if m.worms.has(c): _wriggle(part(real, "worm%s" % c, func() -> Node3D: return _worm()), here + Vector3(-0.05, 0.1, -0.12), m.t)
		if m.dug[c] == 0:
			var can := part(real, "can", func() -> Node3D: return real.add(Kit.Mesher.new().cyl(Vector3(0, -0.2, 0), 0.15, 0.15, 0.38, Color("c83a3a"), 0, 0.12, 16).cyl(Vector3(0, -0.06, 0), 0.153, 0.153, 0.1, Color("fff4e0"), 0, 0.1, 16).cyl(Vector3(0, 0.17, 0), 0.14, 0.14, 0.02, Color("d8d8e0"), 0, 0, 16)))
			can.position = here + Vector3(0, 0.04 + minf(m.found, 1.0) * 0.36, 0.02)
			can.rotation = Vector3(0.25, m.found * 1.5, 0.12)
	_wriggle(real.parts.worm, real.at(Vector2(fposmod(m.t * 7.0 + 240.0, 836.0) + 20.0, 398) - Vector2(438, 218), 0.04), m.t) # on its way somewhere
	var hand: Vector2 = m._cell(m.at).get_center() + Vector2(6, 6) - mid
	var spade: Node3D = real.parts.spade
	spade.position = real.at(hand) + Vector3(0, 0.34 + sin(m.t * 3.0) * 0.02 - m.swing * 1.9, 0)
	spade.rotation = Vector3(-0.3 + m.swing * 1.6, 0, -0.42)
	real.put(r, mid)


static func _lawn(real: Real, m: Mini) -> void:
	real.sun.rotation_degrees = Vector3(-46, 36, 0)
	real.sun.light_energy = 1.0
	real.parts.env.ambient_light_color = Color("a8b0a0")
	var k := Kit.Mesher.new().box(Vector3(0, -0.05, 0), Vector3(9.4, 0.1, 6.4), Color("7a9440"), 6)
	var green := Color("5c7030")
	for i in m.lawn.size():
		var q: Array = m.lawn[i]
		var big: float = q[2]
		var lean: float = q[3]
		var px: Vector2 = q[1]
		if q[0] in ["dark", "light", "bare"]: px = px.clamp(Vector2(108, 94), Vector2(768, 388))
		var p := real.at(px - Vector2(438, 218))
		match q[0]:
			"dark": patch(k, p + Vector3(0, 0.004, 0), 0.68 * big, 0.38 * big, lean, Color("6a7f36"))
			"light": patch(k, p + Vector3(0, 0.007, 0), 0.52 * big, 0.3 * big, lean, Color("8ca24a"))
			"bare":
				patch(k, p + Vector3(0, 0.01, 0), 0.38 * big, 0.2 * big, lean, Color("9a7c48"))
				for j in 5: k.ball(p + Vector3(sin(j * 2.4 + lean) * 0.23, 0.015, cos(j * 1.9) * 0.1) * big, Vector3(0.03, 0.02, 0.03), Color("6a4a2a"), 0, 0, 4, 6)
			"stone": k.ball(p + Vector3(0, 0.02, 0), Vector3(0.07, 0.05, 0.06) * big, Color("b0aa9c"), 0, 0, 5, 8)
			"tuft": for j in 4: k.bar(p + Vector3(j * 0.03 - 0.05, 0, 0), p + Vector3(j * 0.055 - 0.08 + lean * 0.05, (0.13 + (j * 5) % 7 * 0.012) * big, 0.02), 0.015, green if j % 2 == 0 else Color("a2b856"), 0, 0, 4, 0.003)
			"daisy":
				var top := p + Vector3(lean * 0.03, 0.14, 0)
				k.bar(p, top, 0.01, green, 0, 0, 4)
				for j in 6: k.ball(top + Vector3(cos(j * TAU / 6) * 0.045, 0, sin(j * TAU / 6) * 0.045), Vector3(0.03, 0.012, 0.03), Color("fbf6ea"), 0, 0.15, 4, 6)
				k.ball(top + Vector3(0, 0.012, 0), Vector3(0.028, 0.02, 0.028), Color("ffc83a"), 0, 0.2, 4, 6)
			_: k.at(p + Vector3(0, 0.02, 0), Vector3(12, lean * 180, 8)).ball(Vector3.ZERO, Vector3(0.09, 0.012, 0.05) * big, Color("c8803a"), 0, 0, 4, 8).at()
	real.add(k)
	var wood := Color("b07c42")
	real.add(Kit.Mesher.new().bar(Vector3(0, 0.36, 0), Vector3(0, 1.15, 0), 0.035, wood, 0, 0, 8).bar(Vector3(-0.15, 1.16, 0), Vector3(0.15, 1.16, 0), 0.036, Color("8a5a2c"), 0, 0, 8).soft(Vector3(0, 0.2, 0), Vector3(0.3, 0.4, 0.05), 0.024, Color("c4ccd8")).ball(Vector3(0, 0.02, 0), Vector3(0.14, 0.1, 0.024), Color("c4ccd8"), 0, 0, 6, 12), "spade")
	var w := _worm()
	real.root.add_child(w)
	real.parts["worm"] = w


static func _worm() -> Node3D:
	var n := Node3D.new()
	var bit := Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.034, 0.03, 0.03), Color("e8a09a"), 0, 0.08, 5, 8).done()
	for i in 9: n.add_child(Kit.show(bit))
	return n


static func _wriggle(n: Node3D, at: Vector3, t: float) -> void:
	n.position = at
	for i in 9: n.get_child(i).position = Vector3((i - 4) * 0.036 * (1.0 + sin(t * 2.2) * 0.12), 0.008 * sin(i * 1.4 - t * 3.0) + 0.01, sin(i * 0.9 - t * 3.0) * 0.032)


## The hole, what came out of it, and how warm it was at the bottom.
static func _hole(real: Real, at: Vector3, lean: float, warm: int) -> Node3D:
	var k := Kit.Mesher.new()
	var dirt := Color("7c5230")
	patch(k, Vector3(0, 0.014, 0), 0.31, 0.27, lean, Color("6a4426"))
	patch(k, Vector3(0, 0.018, 0.015), 0.26, 0.22, lean, Color("38220f"))
	patch(k, Vector3(0, 0.022, 0.035), 0.21, 0.16, lean, Color("241408"))
	for i in 15:
		var a := i * TAU / 15.0
		k.ball(Vector3(cos(a) * 0.3, 0.02, sin(a) * 0.26), Vector3(0.07, 0.05 + 0.02 * (i % 3), 0.06), dirt.darkened(0.08 * (i % 3)), 0, 0, 5, 7)
	k.ball(Vector3(0.27, 0.05, -0.23), Vector3(0.19, 0.13, 0.14), dirt).ball(Vector3(0.2, 0.09, -0.27), Vector3(0.1, 0.1, 0.09), dirt.lightened(0.08), 0, 0, 5, 8)
	if warm > 0: k.ball(Vector3(0, 0.05, 0.04), Vector3(0.115, 0.075, 0.115), [Color.WHITE, Color("ff6a2a"), Color("ffc04a"), Color("7ac8e8"), Color("4a78d8")][warm], 0, 0.75, 8, 14)
	var n := real.add(k)
	n.position = at
	return n


# ---------------------------------------------------------------- three holes, all over town (favors/holes.gd, Putt)

const GREEN := 0.0095

static func green(m: Mini, r: Rect2) -> void:
	var real := Real.of(m, 58.0, GREEN, _green)
	var mid := r.position + Vector2(438, 218)
	var from := Vector2(8, 50) - Vector2(438, 218)
	var n: int = m.n
	part(real, "hole%d" % n, func() -> Node3D: return _course(real, m.HOLES[n], from))
	for i in 3: if real.parts.has("hole%d" % i): real.parts["hole%d" % i].visible = i == n
	var who: Node3D = real.parts["goes%d" % n]
	var up := sin(m.t * TAU / float(m.HOLES[n].goes[2])) < 0.0
	who.position = real.at(from + m._mover())
	who.rotation.y = lerp_angle(who.rotation.y, PI if up else 0.0, 0.12)
	who.rotation.z = sin(m.t * [3.0, 14.0, 6.0][n]) * 0.05
	real.parts["flag%d" % n].rotation.y = sin(m.t * 4.0) * 0.18
	var b: Vector2 = from + m.ball
	real.parts.ball.position = real.at(b, 0.08 if not m.sunk else -0.02)
	var club: Node3D = real.parts.club
	club.visible = m.v == Vector2.ZERO and m.wait <= 0.0 and not m.ended
	if club.visible:
		var back: float = 16.0 + (m.k * 26.0 if m.holding else 0.0)
		club.position = real.at(b - Vector2.from_angle(m.way) * back)
		var d := real.at(Vector2.from_angle(m.way))
		club.rotation.y = -atan2(d.z, d.x)
	real.put(r, mid)


static func _green(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-46, 36, 0)
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("a8b0a8")
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.08, Color("ffffff"), 0, 0.3, 8, 14), "ball")
	real.add(Kit.Mesher.new().soft(Vector3(-0.02, 0.07, 0), Vector3(0.06, 0.12, 0.26), 0.025, Color("d0d4e0")).bar(Vector3(-0.03, 0.12, -0.08), Vector3(-0.5, 0.95, -0.1), 0.02, Color("c0c4d0"), 0, 0, 7).bar(Vector3(-0.38, 0.74, -0.095), Vector3(-0.5, 0.95, -0.1), 0.032, Color("3a2a2a"), 0, 0, 7), "club")


static func _course(real: Real, h: Dictionary, from: Vector2) -> Node3D:
	var all := Node3D.new()
	var k := Kit.Mesher.new()
	var low: float = h.get("gap", 380.0)
	var a := real.at(from)
	var b := real.at(from + Vector2(860, low))
	var edge := real.at(Vector2(0, 260 if low >= 380.0 else 0)).z if low >= 380.0 else b.z
	var top := real.at(Vector2(0, -260)).z
	k.box(Vector3(0, -0.4, (top + edge) / 2), Vector3(9.6, 0.76, edge - top), Color("56682e"), 6)
	for i in 9: k.box(Vector3(lerpf(a.x, b.x, (i + 0.5) / 9.0), -0.02, (a.z + b.z) / 2), Vector3((b.x - a.x) / 9.0, 0.04, b.z - a.z), Color("7a9a44") if i % 2 else Color("8cae52"), 6)
	for i in 70: # nobody's mowed the rest
		var px := Vector2(scatter(i, 12.99) * 876 - 438, [-192.0, 224.0][i % 2] + scatter(i, 78.2) * 14.0)
		if low < 380.0 and px.y > 0.0: continue
		var p := real.at(px)
		for j in 3: k.bar(p + Vector3(j * 0.03, 0, 0), p + Vector3(j * 0.06 - 0.03, 0.14 + 0.04 * (j % 2), 0), 0.016, Color("7a8e40"), 0, 0, 4, 0.003)
	if low < 380.0: # that's the edge of town, that is
		RealSets2._backdrop(real, Vector2(900, 500), Color("1c1430"), Color("3a2a5a"), -3.0, 0.6)
		k.box(Vector3(0, -0.75, b.z - 0.3), Vector3(9.6, 0.7, 0.6), Color("b85c3a"), 13)
		for i in 22: k.ball(Vector3(-4.6 + i * 0.44, -0.12, b.z), Vector3(0.28, 0.12 + 0.06 * (i % 3), 0.09), Color("c8643a").darkened(0.06 * (i % 3)), 0, 0, 5, 8)
		for i in 40: k.ball(real.at(Vector2(scatter(i, 12.99) * 860 - 430, 120 + scatter(i, 78.2) * 96), -1.8), Vector3.ONE * (0.012 + 0.008 * (i % 3)), Color("fff0d8"), 0, 0.8, 4, 6)
	for q: Array in h.in:
		var w: Rect2 = q[0]
		var c0 := real.at(from + w.position)
		var c1 := real.at(from + w.end)
		var c := (c0 + c1) / 2
		var s := c1 - c0
		if q[1] == "2f5a34": # a hedge
			k.soft(c + Vector3(0, 0.17, 0), Vector3(s.x, 0.36, s.z), 0.12, Color("3a7040"), 7)
			for i in int(s.z / 0.2): for x: float in [-1.0, 1.0]: k.ball(c0 + Vector3(s.x / 2 + x * s.x * 0.27, 0.27 + 0.03 * ((i + int(x)) % 2), 0.12 + i * 0.2), Vector3(0.14, 0.13, 0.14), Color("447c46").lightened(0.06 * ((i * 2 + int(x > 0)) % 3)), 7, 0, 6, 8)
		else:
			var ink := Color(q[1])
			k.box(c + Vector3(0, 0.15, 0), Vector3(s.x, 0.3, s.z), ink, 9).box(c + Vector3(0, 0.32, 0), Vector3(s.x + 0.06, 0.06, s.z + 0.06), ink.lightened(0.18))
			for i in int(s.z / 0.34): k.box(c0 + Vector3(s.x / 2, 0.354, 0.28 + i * 0.34), Vector3(s.x, 0.006, 0.025), ink.darkened(0.15))
	var cup := real.at(from + h.cup)
	k.cyl(cup + Vector3(0, 0.004, 0), 0.155, 0.155, 0.006, Color("eef4dc"), 0, 0.2, 20).cyl(cup + Vector3(0, 0.006, 0), 0.13, 0.13, 0.008, Color("141c0c"), 0, 0, 20).bar(cup, cup + Vector3(0, 0.95, 0), 0.018, Color("ffffff"), 0, 0.15, 7)
	all.add_child(Kit.show(k.done()))
	var f := Kit.show(RealSets5.flat(Kit.Mesher.new(), Vector3(0, 0.12, 0), Vector3(0, -0.16, 0), Vector3(0.42, -0.02, 0), Vector3.BACK, Color("e83a3a"), 0.25).done())
	f.position = cup + Vector3(0, 0.8, 0)
	all.add_child(f)
	var i := {"tortoise": 0, "beetle": 1, "goose": 2}[h.goes[3]] as int
	var who := Node3D.new()
	match i:
		0: who.add_child(_big(Kit.prop("j_tortoise"), 0.5))
		1:
			var g := Kit.Mesher.new().ball(Vector3(0, 0.12, 0), Vector3(0.17, 0.12, 0.22), Color("2a7a9a"), 0, 0.15, 8, 14).box(Vector3(0, 0.235, 0), Vector3(0.02, 0.02, 0.3), Color("14141c")).ball(Vector3(0, 0.1, 0.22), Vector3(0.1, 0.08, 0.08), Color("1a1a24"))
			for x: float in [-1.0, 1.0]:
				for j in 3: g.bar(Vector3(x * 0.12, 0.08, -0.12 + j * 0.12), Vector3(x * 0.29, 0.0, -0.17 + j * 0.16), 0.016, Color("1a1a24"), 0, 0, 5)
				g.bar(Vector3(x * 0.04, 0.14, 0.28), Vector3(x * 0.12, 0.22, 0.4), 0.01, Color("1a1a24"), 0, 0, 4).ball(Vector3(x * 0.05, 0.14, 0.28), Vector3.ONE * 0.022, Color.WHITE, 0, 0.4, 5, 6)
			who.add_child(Kit.show(g.done()))
		_: who.add_child(_big(Kit.prop("hw_goose"), 0.6))
	all.add_child(who)
	var it := Vector3.ZERO
	who.position = it
	real.root.add_child(all)
	real.parts["goes%d" % i] = who
	real.parts["flag%d" % i] = f
	return all


static func _big(n: Node3D, k: float) -> Node3D:
	n.scale = Vector3.ONE * k
	return n


# ---------------------------------------------------------------- which one's hers (favors/wire.gd, Tangle)

const GRASS := 0.009

static func wires(m: Mini, r: Rect2, lines: Array, inks: Array, from: Vector2) -> void:
	var real := Real.of(m, 60.0, GRASS, _yard)
	var mid := r.position + Vector2(438, 218)
	if real.parts.get("now") != [m.n, m.area]: # it's all been dealt again
		real.parts["now"] = [m.n, m.area]
		var k := Kit.Mesher.new()
		for w in lines.size():
			var was := Vector3.ZERO
			for i in lines[w].size():
				var at: Vector3 = real.at(lines[w][i] - mid, 0.05 + w * 0.012)
				if i > 0: k.bar(was, at, 0.034, inks[w], 0, 0.22, 7)
				was = at
		for i in lines.size(): # and where each of them goes in
			var at: Vector3 = real.at(m._spot(i) - mid)
			k.cyl(at + Vector3(0, -0.02, 0), 0.3, 0.26, 0.14, Color("7a5a3a"), 0, 0, 18).cyl(at + Vector3(0, 0.12, 0), 0.24, 0.24, 0.02, Color("2a2030"), 0, 0, 18)
			for j in 9: k.ball(at + Vector3(cos(j * TAU / 9) * 0.31, 0.02, sin(j * TAU / 9) * 0.31), Vector3(0.1, 0.07, 0.09), Color("8a6a44").darkened(0.07 * (j % 3)), 0, 0, 5, 7)
		if real.parts.has("wires"): real.parts.wires.mesh = k.done()
		else: real.add(k, "wires")
	real.parts.chart.position = real.at(from + Vector2(-56, 0) - mid)
	real.parts.plug.position = real.at(from - mid, 0.05)
	var shown: bool = m.wait > 0.0
	var what: String = "" if not shown else "hers" if m.right else m.WHAT[m.ends[m.at] % m.WHAT.size()][0]
	for q: String in real.parts.keys(): if q.begins_with("it_"): real.parts[q].visible = q == "it_" + what
	if shown:
		var it := part(real, "it_" + what, func() -> Node3D: return real.add(_end(what)))
		it.visible = true
		it.position = real.at(m._spot(m.at) - mid, 0.13)
		var up := clampf(((1.5 if m.right else 1.1) - m.wait) * 6.0, 0.05, 1.0)
		it.scale = Vector3.ONE * up * (1.0 + sin(up * PI) * 0.3) * 1.15
		it.rotation = Vector3(0, sin(m.t * 2.0) * 0.3, sin(m.t * 9.0) * 0.05)
	real.put(r, mid)


static func _yard(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-46, 36, 0)
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("a4ac9c")
	var k := Kit.Mesher.new().box(Vector3(0, -0.05, 0), Vector3(9, 0.1, 6), Color("5e7234"), 6)
	for i in 90:
		var p := real.at(Vector2(scatter(i, 12.99) * 876 - 438, scatter(i, 78.2) * 436 - 218))
		if i % 6 == 0: k.ball(p, Vector3(0.06, 0.035, 0.05), Color("a8a294"), 0, 0, 4, 7)
		else: for j in 3: k.bar(p + Vector3(j * 0.03, 0, 0), p + Vector3(j * 0.05 - 0.02, 0.09, 0), 0.013, Color("7e9448"), 0, 0, 4, 0.003)
	real.add(k)
	# the clinic's end
	real.add(Kit.Mesher.new().soft(Vector3(0, 0.12, 0), Vector3(0.74, 0.24, 0.66), 0.05, Color("e8e4dc")).box(Vector3(0, 0.24, 0), Vector3(0.64, 0.02, 0.5), Color("fdf8f0"), 0, 0.4).ball(Vector3(0.28, 0.24, 0.27), Vector3.ONE * 0.03, Color("e84a5a"), 0, 0.6, 5, 8).bar(Vector3(0.36, 0.08, 0), Vector3(0.56, 0.05, 0), 0.034, Color("e8e0d0"), 0, 0.22, 7), "chart")
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.12, 0.09, 0.12), UI.PINK, 0, 0.4, 8, 14), "plug")


## What's on the end of it.
static func _end(what: String) -> Kit.Mesher:
	var k := Kit.Mesher.new()
	match what:
		"hers": # a loaf, and it's asleep
			k.soft(Vector3(0, 0.14, 0), Vector3(0.44, 0.26, 0.32), 0.11, Color("d89850"), 0, 0.15).box(Vector3(0, 0.02, 0), Vector3(0.5, 0.04, 0.38), Color("f4f0ff"), 15, 0.2)
			for i in 3: k.bar(Vector3(-0.12 + i * 0.12, 0.262, -0.09), Vector3(-0.09 + i * 0.12, 0.262, 0.09), 0.018, Color("f4d8a0"), 0, 0.2, 5)
		"a lamp": k.cyl(Vector3.ZERO, 0.11, 0.08, 0.05, Color("8a5a3a")).bar(Vector3.ZERO, Vector3(0, 0.24, 0), 0.025, Color("8a5a3a")).cyl(Vector3(0, 0.2, 0), 0.22, 0.11, 0.24, Color("ffe27a"), 0, 0.9, 16)
		"the telephone": k.soft(Vector3(0, 0.08, 0), Vector3(0.34, 0.16, 0.28), 0.05, Color("4a4a5a")).cyl(Vector3(0, 0.16, 0.03), 0.09, 0.08, 0.03, Color("e8e4dc"), 0, 0.1, 14).bar(Vector3(-0.19, 0.24, -0.07), Vector3(0.19, 0.24, -0.07), 0.035, Color("5a5a6c")).ball(Vector3(-0.2, 0.22, -0.07), Vector3.ONE * 0.065, Color("5a5a6c")).ball(Vector3(0.2, 0.22, -0.07), Vector3.ONE * 0.065, Color("5a5a6c"))
		"a doorbell": k.soft(Vector3(0, 0.06, 0), Vector3(0.24, 0.12, 0.38), 0.05, Color("d8a040"), 0, 0.1).ball(Vector3(0, 0.12, 0), Vector3(0.08, 0.05, 0.08), Color("fff4e0"), 0, 0.5)
		"a kite":
			for q: Array in [[Vector3(-0.24, 0.3, 0), Color("ff7a9a")], [Vector3(0.24, 0.3, 0), Color("ffc060")]]: k = RealSets5.flat(RealSets5.flat(k, Vector3(0, 0.6, 0), q[0], Vector3(0, 0.3, 0), Vector3(0, 0.6, 0.8), q[1], 0.25), Vector3(0, 0.02, 0), q[0], Vector3(0, 0.3, 0), Vector3(0, 0.6, 0.8), (q[1] as Color).darkened(0.12), 0.25)
		"a toaster":
			k.soft(Vector3(0, 0.13, 0), Vector3(0.38, 0.26, 0.24), 0.06, Color("c8d0d8"))
			for z: float in [-0.05, 0.05]: k.box(Vector3(0, 0.29, z), Vector3(0.24, 0.12, 0.035), Color("d89850"))
		_: # it's got hold of it in its teeth
			var white := Color("fbf4e6")
			k.soft(Vector3(0, 0.24, 0), Vector3(0.4, 0.22, 0.2), 0.08, white, 0, 0.15).soft(Vector3(0.24, 0.42, 0), Vector3(0.22, 0.17, 0.15), 0.05, white, 0, 0.15)
			for x: float in [-0.13, 0.13]: for z: float in [-0.06, 0.06]: k.bar(Vector3(x, 0, z), Vector3(x, 0.2, z), 0.025, Color("d0c0a8"))
			for z: float in [-0.04, 0.04]: k.bar(Vector3(0.2, 0.48, z), Vector3(0.1, 0.62, z), 0.022, Color("9a8870"), 0, 0, 6, 0.006).ball(Vector3(0.27, 0.45, z * 1.9), Vector3.ONE * 0.02, Color("181018"), 0, 0, 5, 6)
	return k


# ---------------------------------------------------------------- why it's crossing (favors/cross.gd, Stop)

const ROAD := 0.0125

static func crossing(m: Mini, r: Rect2, y: float) -> void:
	var real := Real.of(m, 44.0, ROAD, _road)
	var mid := r.position + Vector2(438, 218)
	for i in 2:
		var way := 1.0 if i == 0 else -1.0
		var q: Dictionary = m.cars[i]
		var car: Node3D = real.parts["car%d" % i]
		car.position = real.at(Vector2(-way * (128.0 + clampf(q.far, 0.0, 1.0) * 212.0), 96 + (216 if i == 0 else 100) - 218))
		car.position.y = 0.012 * absf(sin(m.t * 17.0 + i)) if q.calm <= 0.0 else 0.0
		var now: int = int(q.n) % m.DOING.size()
		for j in 5: real.parts["out%d%d" % [i, j]].visible = q.calm > 0.0 and j == now
		var it: Node3D = real.parts["out%d%d" % [i, now]]
		it.position.y = 1.08 + 0.04 * sin(m.t * (7.0 if now == 3 else 2.0)) + (fmod(m.t, 1.6) * 0.18 if now == 2 else 0.0)
		it.rotation.z = sin(m.t * (7.0 if now == 3 else 1.5)) * 0.12
	var in_: bool = m.hid > 0.0
	var at := real.at(Vector2(0, y + 14) - Vector2(0, mid.y))
	for i in 2:
		var it: Node3D = real.parts["it%d" % i]
		it.visible = in_ == (i == 1)
		it.position = at
		it.rotation = Vector3(0, sin(m.t * 1.5) * 0.06, sin(m.t * 3.0) * 0.05 * float(not in_))
	var side: float = m.side
	real.parts["swing"] = lerpf(real.parts.get("swing", side), side, 0.25)
	var s: float = real.parts.swing
	var you: Person = real.parts.you
	you._arm[0].rotation = Vector3(0, 0, -0.15 - 1.75 * clampf(s, 0.0, 1.0)) # from behind, so that's the other one
	you._arm[1].rotation = Vector3(0, 0, 0.15 + 1.75 * clampf(-s, 0.0, 1.0))
	for i in 2: you._fore[i].rotation = Vector3.ZERO
	you._head.rotation.y = -s * 0.8
	var sign_: Node3D = real.parts.sign
	sign_.position = you.position + Vector3(s * 0.74, 1.4 + 0.2 * (1.0 - absf(s)), 0.12)
	sign_.rotation.z = -s * 0.12
	real.put(r, mid)


static func _road(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-50, 36, 0)
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("b0a8a8")
	var z := func(y: float) -> float: return real.at(Vector2(0, y - 218)).z
	var k := Kit.Mesher.new().box(Vector3(0, -0.07, 0), Vector3(12, 0.1, 10), Color("c0a052"), 6)
	k.box(Vector3(0, -0.05, (z.call(96.0) + z.call(358.0)) / 2), Vector3(12, 0.1, z.call(358.0) - z.call(96.0)), Color("4c4a56"))
	for y: float in [101.0, 353.0]: k.box(Vector3(0, 0.003, z.call(y)), Vector3(12, 0.01, 0.07), Color("e8e4dc"))
	for i in 12: k.box(Vector3(-5.1 + i * 0.95, 0.004, z.call(226.0)), Vector3(0.52, 0.01, 0.1), Color("e8c860"), 0, 0.1)
	for i in 6: k.box(Vector3(0, 0.005, z.call(118.0 + i * 20.0)), Vector3(0.8, 0.01, 0.12), Color("fff8ec"), 0, 0.1) # somebody's put stripes down, for it
	for i in 80:
		var y := scatter(i, 78.2) * 150.0
		var p := Vector3(scatter(i, 12.99) * 11.0 - 5.5, 0, z.call(y if y < 78.0 else 292.0 + y))
		if i % 7 == 3: k.cyl(p, 0.09, 0.08, 0.5, Color("5a8a5c"), 0, 0, 8).ball(p + Vector3(0, 0.5, 0), Vector3.ONE * 0.08, Color("5a8a5c"), 0, 0, 5, 8).bar(p + Vector3(0, 0.24, 0), p + Vector3(0.18, 0.24, 0), 0.045, Color("5a8a5c")).bar(p + Vector3(0.18, 0.22, 0), p + Vector3(0.18, 0.4, 0), 0.045, Color("5a8a5c"))
		elif i % 2: k.ball(p, Vector3(0.09, 0.06, 0.08), Color("a8926a"), 0, 0, 5, 7)
		else: for q: float in [-0.06, 0.0, 0.06]: k.bar(p, p + Vector3(q * 1.5, 0.17, 0), 0.016, Color("9a9a4a"), 0, 0, 4, 0.003)
	real.add(k)
	for i in 2:
		var car := Node3D.new()
		real.root.add_child(car)
		var c := Kit.prop("car", {"c": ["d8604a", "4a8ab0"][i]})
		c.scale = Vector3.ONE * 0.5
		c.rotation_degrees.y = 90 if i == 0 else -90
		car.add_child(c)
		real.parts["car%d" % i] = car
		for j in 5:
			var it := Kit.show(_pastime(j, i).done())
			car.add_child(it)
			it.scale = Vector3.ONE * 1.25
			real.parts["out%d%d" % [i, j]] = it
	for i in 2: real.parts["it%d" % i] = real.prop("j_tortoise", Vector3.ZERO, 0, {"n": i}, 0.72)
	real.parts["you"] = real.who("You", real.at(Vector2(84, 200)), 180)
	real.parts.you.scale *= 0.86
	var s := Kit.Mesher.new().bar(Vector3(0, -0.3, -0.03), Vector3(0, 0.2, -0.03), 0.025, Color("c89a60"), 0, 0, 7)
	var n := Kit.show(s.done())
	var eight := Kit.show(Kit.Mesher.new().at(Vector3.ZERO, Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.4, 0.4, 0.03, Color("ffffff"), 0, 0.3, 8).cyl(Vector3(0, 0.02, 0), 0.355, 0.355, 0.025, Color("d83a3a"), 0, 0.35, 8).done())
	eight.position.y = 0.42
	eight.rotation.z = PI / 8
	n.add_child(eight)
	n.add_child(Kit.label(Transform3D(Basis(), Vector3(0, 0.42, 0.06)), "STOP", 0.27, Color.WHITE))
	real.root.add_child(n)
	real.parts["sign"] = n


## Whatever they've gotten out, held up through the roof.
static func _pastime(what: int, i: int) -> Kit.Mesher:
	var skin: Color = [Color("e4b494"), Color("7a4e36")][i]
	var k := Kit.Mesher.new()
	match what:
		0:
			k.at(Vector3(-0.12, 0, 0), Vector3(0, 14, 0)).box(Vector3.ZERO, Vector3(0.26, 0.34, 0.015), Color("f6f0e0"), 0, 0.2).at(Vector3(0.12, 0, 0), Vector3(0, -14, 0)).box(Vector3.ZERO, Vector3(0.26, 0.34, 0.015), Color("e8e2d0"), 0, 0.2).at()
			for x: float in [-0.12, 0.12]: for j in 3: k.box(Vector3(x, 0.09 - j * 0.07, 0.045), Vector3(0.17, 0.025, 0.01), Color("5a5660"))
		1: k.box(Vector3(0, 0.0, 0), Vector3(0.34, 0.06, 0.24), Color("f0cc88"), 0, 0.12).box(Vector3(0, 0.05, 0), Vector3(0.36, 0.04, 0.26), Color("6aa04a"), 0, 0.12).box(Vector3(0, 0.085, 0), Vector3(0.35, 0.03, 0.25), Color("d84a3a"), 0, 0.12).box(Vector3(0, 0.13, 0), Vector3(0.34, 0.06, 0.24), Color("f0cc88"), 0, 0.12)
		2: for q: Array in [[0.0, 0.0, 0.2], [0.2, 0.2, 0.14]]: k.box(Vector3(q[0], q[1] + q[2] / 2, 0), Vector3(q[2], 0.035, 0.03), Color("fff6e0"), 0, 0.7).bar(Vector3(q[0] + q[2] / 2, q[1] + q[2] / 2, 0), Vector3(q[0] - q[2] / 2, q[1] - q[2] / 2, 0), 0.018, Color("fff6e0"), 0, 0.7, 5).box(Vector3(q[0], q[1] - q[2] / 2, 0), Vector3(q[2], 0.035, 0.03), Color("fff6e0"), 0, 0.7)
		3:
			k.soft(Vector3(0, -0.06, 0), Vector3(0.24, 0.26, 0.03), 0.014, Color("e87aa8"), 15, 0.15).ball(Vector3(0.24, -0.1, 0), Vector3.ONE * 0.09, Color("e87aa8"), 15, 0.15)
			for q: float in [-1.0, 1.0]: k.bar(Vector3(q * 0.16, 0.2, 0.02), Vector3(-q * 0.06, 0.02, 0.02), 0.012, Color("e8ecf4"), 0, 0.2, 5)
		_:
			k.box(Vector3.ZERO, Vector3(0.32, 0.32, 0.02), Color("fdfaf0"), 0, 0.2)
			for j in 16: if (j * 7) % 5 < 2: k.box(Vector3(-0.12 + (j % 4) * 0.08, 0.12 - (j / 4) * 0.08, 0.012), Vector3(0.075, 0.075, 0.01), Color("2a2838"))
			k.bar(Vector3(0.1, -0.1, 0.03), Vector3(0.22, 0.12, 0.05), 0.014, Color("f0c040"), 0, 0, 6)
	if what != 2: for x: float in [-0.15, 0.15]: k.ball(Vector3(x, -0.15, 0.02), Vector3.ONE * 0.05, skin, 0, 0, 6, 8)
	return k


# ---------------------------------------------------------------- A7 (favors/chips.gd, Rock)

const HALLWAY := 0.0085

static func machine(m: Mini, r: Rect2, over: float, foot: Vector2) -> void:
	var real := Real.of(m, 7.0, HALLWAY, _hallway)
	var mid := r.position + Vector2(438, 218)
	var u := HALLWAY
	var at: Vector3 = real.at(foot - mid)
	var it: Node3D = real.parts.it
	it.position = at + Vector3((100 if over > 0.0 else -100) * u, 0, 0) # it leans on whichever corner's down
	it.rotation.z = -over
	real.parts.body.position.x = (-100 if over > 0.0 else 100) * u
	var slips: int = m.slips
	var hang := Vector2(-50, 152 - slips * 9) # from the middle of the bottom of it, upward
	var swing: float = 0.5 - over * 2.6 + sin(m.t * 5.0) * 0.04 + slips * 0.2
	if m.fell > 0.0:
		var k := minf(1.0, m.fell * 2.4)
		hang = hang.lerp(Vector2(-24, 48), k * k)
		swing = lerpf(swing, 1.57, k)
	real.parts.bag.position = Vector3(hang.x * u, hang.y * u, 0.36)
	real.parts.bag.rotation.z = -swing
	var you: Person = real.parts.you
	var pushing: bool = slips < 3 or m.push > 0.0
	you.pose = "push" if pushing else "hips"
	you.position = at + Vector3((-196 + m.push * 60.0) * u, 0, 0.1)
	you.turn(deg_to_rad(90 if pushing else -20 + sin(m.t * 0.9) * 30.0))
	real.parts.kid.position.y = absf(sin(m.t * 6.0)) * 0.08
	real.put(r, mid)


static func _hallway(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-46, 34, 0)
	real.sun.light_energy = 0.75
	real.parts.env.ambient_light_color = Color("b4a8a4")
	var u := HALLWAY
	var floor_ := real.at(Vector2(0, 158)) # where they're all standing
	var k := Kit.Mesher.new().box(floor_ + Vector3(0, -0.05, 0.4), Vector3(10, 0.1, 5.0), Color("b8a8a0"), 0)
	for i in 14: for j in 6: if (i + j) % 2: k.box(floor_ + Vector3(-4.2 + i * 0.65, 0.002, -1.3 + j * 0.65), Vector3(0.65, 0.01, 0.65), Color("9a8a88"))
	var back := floor_ + Vector3(0, 0, -0.95)
	k.box(back + Vector3(0, 2.2, 0), Vector3(10, 4.6, 0.1), Color("ecd09c"), 9).box(back + Vector3(0, 0.5, 0.06), Vector3(10, 1.0, 0.04), Color("b87a50"), 1).box(back + Vector3(0, 1.02, 0.08), Vector3(10, 0.07, 0.08), Color("d8a070"))
	k.box(back + Vector3(-2.6, 1.75, 0.07), Vector3(1.0, 0.8, 0.05), Color("8a5a3a")).box(back + Vector3(-2.6, 1.75, 0.1), Vector3(0.84, 0.64, 0.03), Color("5aa0b8"), 0, 0.1).ball(back + Vector3(-2.75, 1.68, 0.115), Vector3(0.2, 0.12, 0.01), Color("e8d8a0")).ball(back + Vector3(-2.4, 1.9, 0.115), Vector3(0.09, 0.09, 0.01), Color("fff4c8"), 0, 0.3)
	k.box(back + Vector3(3.2, 1.05, 0.08), Vector3(1.1, 2.1, 0.06), Color("6a4a3a")).box(back + Vector3(3.2, 1.02, 0.11), Vector3(0.94, 2.0, 0.05), Color("3a8a80"), 1).ball(back + Vector3(2.86, 1.0, 0.16), Vector3.ONE * 0.05, Color("e8c060"), 0, 0.2)
	real.add(k)
	var it := Node3D.new()
	real.root.add_child(it)
	real.parts["it"] = it
	var body := Node3D.new()
	it.add_child(body)
	real.parts["body"] = body
	var red := Color("b83a32")
	var tall := 310 * u
	var g := Kit.Mesher.new() # the front of it's open, where the glass is
	g.box(Vector3(0, tall / 2, -0.12), Vector3(200 * u, tall, 0.7), red).box(Vector3(0, 283 * u, 0.3), Vector3(200 * u, 54 * u, 0.2), red).box(Vector3(0, 33 * u, 0.3), Vector3(200 * u, 66 * u, 0.2), red).box(Vector3(-93 * u, tall / 2, 0.3), Vector3(14 * u, tall, 0.2), red).box(Vector3(74 * u, tall / 2, 0.3), Vector3(52 * u, tall, 0.2), red)
	g.box(Vector3(0, 281 * u, 0.41), Vector3(176 * u, 30 * u, 0.03), Color("ffe0a0"), 0, 0.8)
	g.box(Vector3(-19 * u, 161 * u, 0.235), Vector3(134 * u, 190 * u, 0.01), Color("2c4258"), 0, 0.25)
	for i in 9:
		var at := Vector3((-60 + (i % 3) * 41) * u, (224 - (i / 3) * 60) * u, 0.3)
		for j in 3: g.bar(at + Vector3(0, 17 * u, -0.05 + j * 0.05), at + Vector3(0.06, 21 * u, -0.04 + j * 0.05), 0.01, Color("c8d0d8"), 0, 0.2, 4)
		if i != 6: g.soft(at + Vector3(0, -2 * u, 0), Vector3(28 * u, 36 * u, 0.1), 0.03, Color.from_hsv(fmod(i * 0.29, 1.0), 0.55, 0.75), 0, 0.25)
	for i in 3: g.box(Vector3(-19 * u, (200 - i * 60) * u, 0.3), Vector3(134 * u, 3 * u, 0.12), Color("8a98a8"))
	g.box(Vector3(73 * u, 195 * u, 0.41), Vector3(30 * u, 62 * u, 0.03), Color("2a2a30"))
	for i in 6: g.box(Vector3((66 + (i % 2) * 14) * u, (212 - (i / 2) * 16) * u, 0.43), Vector3(9 * u, 10 * u, 0.02), Color("e8e4dc"), 0, 0.2)
	g.box(Vector3(-14 * u, 36 * u, 0.41), Vector3(124 * u, 32 * u, 0.02), Color("1a1416"))
	for x: float in [-1.0, 1.0]: g.box(Vector3(x * 84 * u, 0.02, 0.1), Vector3(0.12, 0.06, 0.4), Color("3a2a2c"))
	body.add_child(Kit.show(g.done()))
	body.add_child(Kit.label(Transform3D(Basis(), Vector3(0, 281 * u, 0.43)), "SNACKS", 0.27, Color("a8342e")))
	body.add_child(Kit.lamp(Vector3(-0.1, 1.5, 0.75), Color("d8ecff"), 0.45, 2.0))
	var bag := Kit.show(Kit.Mesher.new().soft(Vector3(18 * u, -29 * u, 0), Vector3(44 * u, 58 * u, 0.12), 0.05, Color("f0c030"), 0, 0.35).box(Vector3(18 * u, -4 * u, 0), Vector3(44 * u, 9 * u, 0.04), Color("d84a3a"), 0, 0.3).box(Vector3(18 * u, -54 * u, 0), Vector3(44 * u, 9 * u, 0.04), Color("d84a3a"), 0, 0.3).ball(Vector3(18 * u, -28 * u, 0.055), Vector3(11 * u, 9 * u, 0.02), Color("fff0b0"), 0, 0.35).done())
	body.add_child(bag)
	real.parts["bag"] = bag
	real.parts["you"] = real.who("You", floor_, 90, "push")
	for i in 4: # everybody who isn't waiting for it
		var p := real.who(["Mr. Alvarez", "Walt", "Pim", "Burt"][i], floor_ + Vector3((-382 + i * 62) * u, 0, 0.55 - 0.18 * (i % 2)), 60 - i * 6, "stand" if i != 1 else "bored")
		if i == 2:
			var kid := Node3D.new()
			real.root.add_child(kid)
			p.reparent(kid)
			real.parts["kid"] = kid
