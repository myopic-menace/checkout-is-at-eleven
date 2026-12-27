class_name RealSets8
## The rest that go with a favor, and two that don't (see real_sets.gd): some soup, a trombone, photographs, postcards, a corner, a very small town, a way off, a light and a handshake.


## For a page that's as big as the screen, and drawn bigger and smaller with it.
static func full(m: Mini, tilt: float, dot: float, build: Callable, k := 0.0) -> Real:
	var real := Real.of(m, tilt, dot, build)
	real.unit = dot / (k if k > 0.0 else m.size.y / 800.0)
	return real


static func scatter(i: int, by: float) -> float: return fposmod(sin(i * by) * 4375.0, 1.0)


# ---------------------------------------------------------------- a few words, in noodles (favors/soup.gd, Spell)

const SOUP := 0.006
const BOWL := 262.0 * SOUP

static func soup(m: Mini, c: Vector2, r: float) -> void:
	var real := full(m, 68.0, SOUP, _soup)
	c -= m.size / 2
	real.parts.bowl.position = real.at(c, -0.1)
	for i in 16: # peas, and whatever that is
		var q := Vector2.from_angle(i * 2.4 + m.spin * 0.4) * r * (0.1 + 0.33 * fposmod(i * 0.618, 1.0))
		real.parts["pea%d" % i].position = real.at(c + q, 0.02 + 0.012 * sin(m.t * 1.3 + i))
	var spoon: Node3D = real.parts.spoon
	spoon.position = real.at(c + Vector2(0, r * 0.76)) + Vector3(0, -0.05 * m.dip / 0.34, 0)
	spoon.rotation.x = 0.05 * m.dip / 0.34
	var here: int = m._at_spoon()
	for i in m.MANY:
		var a: float = PI / 2 - m._ang(i)
		var one: MeshInstance3D = real.parts["noodle%d" % i]
		var on: bool = i == here
		one.position = real.at(c + Vector2.from_angle(a) * r * 0.76 + Vector2(0, sin(m.t * 1.7 + i) * 4 * m.size.y / 800.0), 0.13)
		one.rotation = Vector3(-real.cam.rotation.x - PI / 2 + deg_to_rad(-46), 0, sin(m.t * 0.9 + i * 2.0) * 0.06)
		one.scale = Vector3.ONE * (1.25 if on else 1.0)
		var s: String = m.ring[i]
		if one.mesh.text != s: one.mesh.text = s
		one.material_override = real.parts["dough%d" % int(s == m._next())]
	real.fill(m.size / 2)


static func _soup(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-58, 40, 0)
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("c0a8a0")
	var k := Kit.Mesher.new()
	var w := 0.46
	k.box(Vector3(0, -0.61, 0), Vector3(13.8, 0.02, 7), Color("e8d4c0"), 15)
	for i in 28: for j in 14: if (i + j) % 2: k.box(Vector3((i - 13.5) * w, -0.6, (j - 6.5) * w), Vector3(w, 0.02, w), Color("a8393a"), 15)
	var salt := Vector3(-3.0, -0.6, -1.1)
	k.cyl(salt, 0.26, 0.2, 0.55, Color("e8f0f4"), 0, 0.1, 14).cyl(salt + Vector3(0, 0.55, 0), 0.22, 0.17, 0.14, Color("b8c0c8"), 0, 0, 14)
	for i in 5: k.ball(salt + Vector3(cos(i * TAU / 5) * 0.08, 0.69, sin(i * TAU / 5) * 0.08), Vector3.ONE * 0.02, Color("2a2430"), 0, 0, 4, 6)
	k.at(Vector3(2.9, -0.57, 0.9), Vector3(0, -14, 0)).soft(Vector3.ZERO, Vector3(1.1, 0.05, 1.5), 0.02, Color("fff6ec"), 15).box(Vector3(0, 0.03, 0.55), Vector3(1.1, 0.01, 0.06), Color("3a7a90"), 15).box(Vector3(0, 0.03, 0.42), Vector3(1.1, 0.01, 0.03), Color("3a7a90"), 15).at() # hers said what it had to
	k.at(Vector3(2.75, -0.5, -1.4), Vector3(0, 20, 0)).soft(Vector3.ZERO, Vector3(0.7, 0.14, 0.7), 0.06, Color("e8c88a")).soft(Vector3(0.1, 0.12, 0.08), Vector3(0.68, 0.13, 0.68), 0.06, Color("f0d49a")).at() # crackers
	real.add(k)
	var b := Kit.Mesher.new().cyl(Vector3(0, -0.57, 0), BOWL * 0.9, BOWL * 1.16, 0.62, Color("f4ead8"), 0, 0.05, 48).cyl(Vector3(0, 0.05, 0), BOWL * 1.16, BOWL * 1.16, 0.05, Color("fbf4e6"), 0, 0.06, 48)
	for i in 56: # the rim of it stands up, and it's got a line round
		var p := func(a: float, out: float, up: float) -> Vector3: return Vector3(cos(a * TAU / 56) * out, up, sin(a * TAU / 56) * out)
		b.bar(p.call(i, BOWL * 1.13, 0.1), p.call(i + 1, BOWL * 1.13, 0.1), 0.055, Color("fbf4e6"), 0, 0.05, 7)
		b.bar(p.call(i, BOWL * 1.075, 0.115), p.call(i + 1, BOWL * 1.075, 0.115), 0.032, Color("3a7a90"), 0, 0, 6)
		b.bar(p.call(i, BOWL * 1.01, 0.1), p.call(i + 1, BOWL * 1.01, 0.1), 0.06, Color("efe2ca"), 0, 0, 7)
	b.cyl(Vector3(0, 0.055, 0), BOWL, BOWL, 0.05, Color("d8762e"), 0, 0.3, 48)
	var bowl := real.add(b, "bowl")
	bowl.scale.z = 1.0 / real.sn
	for i in 16:
		var p := Kit.Mesher.new()
		match i % 3:
			0: p.ball(Vector3.ZERO, Vector3.ONE * 0.05, Color("86b84e"), 0, 0.15, 6, 10)
			1: p.cyl(Vector3(0, -0.02, 0), 0.075, 0.075, 0.05, Color("f59a34"), 0, 0.2, 12).cyl(Vector3(0, 0.03, 0), 0.035, 0.035, 0.006, Color("ffc060"), 0, 0.2, 8)
			2: p.soft(Vector3.ZERO, Vector3(0.14, 0.08, 0.12), 0.03, Color("c0522a"), 0, 0.12)
		real.add(p, "pea%d" % i).rotation.y = i * 2.1
	var steel := Color("c4ccd6")
	var s := Kit.Mesher.new()
	for i in 24: s.bar(Vector3(cos(i * TAU / 24) * 0.32, 0.05, sin(i * TAU / 24) * 0.38), Vector3(cos((i + 1) * TAU / 24) * 0.32, 0.05, sin((i + 1) * TAU / 24) * 0.38), 0.03, steel, 0, 0.1, 6)
	s.ball(Vector3(0, 0.0, 0), Vector3(0.31, 0.03, 0.37), Color("eea050"), 0, 0.35, 6, 24).bar(Vector3(0.03, 0.06, 0.38), Vector3(0.12, 0.32, 1.1), 0.06, steel, 0, 0.1, 8).bar(Vector3(0.12, 0.32, 1.1), Vector3(0.24, 0.36, 2.6), 0.06, steel, 0, 0.1, 8, 0.1)
	real.add(s, "spoon")
	for i in 2:
		var d := StandardMaterial3D.new()
		d.albedo_color = [Color("ecd094"), Color("fffbe8")][i]
		d.emission_enabled = true
		d.emission = [Color("6a4a20"), Color("a89a68")][i]
		d.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		real.parts["dough%d" % i] = d
	for i in 9:
		var t := TextMesh.new()
		t.font = Kit.title
		t.font_size = 58
		t.pixel_size = SOUP
		t.depth = 0.07
		t.text = "A"
		var n := MeshInstance3D.new()
		n.mesh = t
		real.root.add_child(n)
		real.parts["noodle%d" % i] = n


# ---------------------------------------------------------------- the end of the moose (favors/moose.gd, Slide)

const BONE := 0.0046

static func trombone(m: Mini, a: Vector2, out: float, puff: float, heads: Array) -> void:
	var real := full(m, 6.0, BONE, _lot)
	var u := m.size.y / 800.0
	var mid := m.size / 2
	var z := 0.35
	real.parts.bone.position = real.on_wall(a - mid, z)
	real.parts.bell.position = real.parts.bone.position + Vector3(66, 90, 0) * BONE
	real.parts.bell.scale = Vector3(1, puff, puff)
	var end := Vector2(out, a.y)
	for i in 2: RealSets2.between(real.parts["tube%d" % i], real.on_wall(a + Vector2(-70, -26 if i else 26) * u - mid, z), real.on_wall(end + Vector2(0, -26 if i else 26) * u - mid, z))
	real.parts.bend.position = real.on_wall(end - mid, z)
	var hand := end + Vector2(24 * u, 0)
	real.parts.fist.position = real.on_wall(hand - mid, z + 0.08)
	RealSets2.between(real.parts.sleeve, real.on_wall(hand + Vector2(10, 14) * u - mid, z + 0.1), real.on_wall(hand + Vector2(440, 570) * u - mid, z + 0.6))
	var her: Person = real.parts.her
	var h := a + Vector2(-206, 14) * u
	her.position = real.on_wall(h - mid, 0.0) - Vector3(0.05, 1.52 * her.tall, 0)
	for e in her._eyes: e.scale.y = 1.0 if m.n >= m.NOTES.size() else 0.12
	for i in 2: # and she's got hold of it
		her._arm[i].rotation = Vector3(-1.35, 0, -0.1 + i * 0.2)
		her._fore[i].rotation = Vector3(-0.75, 0, 0)
	her._head.rotation = Vector3(-0.05 - 0.08 * m.loud * sin(m.t * 6.0), 0, 0)
	for i in heads.size():
		var p: Person = real.parts["ear%d" % i]
		var gone := clampf(m.shut - i, 0.0, 1.0)
		p.position = real.on_wall(heads[i] - mid, 1.4) - Vector3(0, 1.5 * p.tall * p.scale.y, 0)
		p._head.rotation = Vector3(gone * 0.35, 0, gone * (0.42 if i % 2 else -0.42))
		for e in p._eyes: e.scale.y = lerpf(1.0, 0.1, gone) if gone > 0.0 else 0.6 if m.shut > i - 1.0 else 1.0
	real.parts.fire.light_energy = (1.5 + 0.2 * sin(m.t * 7.0) + 0.1 * sin(m.t * 13.0)) * (1.0 - 0.45 * float(m.n) / m.NOTES.size())
	real.fill(mid)


static func _lot(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-34, 40, 0)
	real.sun.light_color = Color("a8b4ff")
	real.sun.light_energy = 0.4
	real.parts.env.ambient_light_color = Color("8a84b8")
	real.parts.env.ambient_light_energy = 0.6
	RealSets2._backdrop(real, Vector2(2200, 860), Color("0c0a24"), Color("332a5a"), -6.0, 0.6)
	var k := Kit.Mesher.new()
	for i in 130: k.ball(real.on_wall(Vector2(scatter(i, 12.99) * 2100 - 1050, scatter(i, 78.2) * 460 - 400), -5.8), Vector3.ONE * (0.008 + 0.004 * (i % 3)), Color("fff4d8"), 0, 0.8, 4, 6)
	for i in 22: k.ball(real.on_wall(Vector2(-1100 + i * 105, 170), -5.0 + (i % 3) * 0.3), Vector3(0.8, 0.45 + 0.35 * absf(sin(i * 2.3)), 0.4), Color("28224a").lightened(0.03 * (i % 3)), 0, 0.08, 7, 14)
	for i in 9: # the motel, a long way off
		var at := real.on_wall(Vector2(-760 + i * 46, 108), -4.0)
		k.box(at, Vector3(0.22, 0.17, 0.1), Color("6a4a5a")).box(at + Vector3(0, 0.11, 0), Vector3(0.24, 0.05, 0.16), Color("a83a44")).box(at + Vector3(0, -0.01, 0.055), Vector3(0.07, 0.07, 0.01), Color("ffd890"), 0, 0.9 if i % 3 else 0.1)
	k.box(real.on_wall(Vector2(0, 420), -2.0), Vector3(12, 1.6, 2.4), Color("4a3e3a"), 6)
	real.add(k)
	var near := Kit.Mesher.new() # what they're all sat behind
	for i in 9: near.bar(real.on_wall(Vector2(-1180 + i * 270, 372 + 5 * sin(i * 2.1)), 2.4), real.on_wall(Vector2(-890 + i * 270, 372 + 5 * sin(i * 3.7)), 2.4), 0.24, Color("6a4a38").darkened(0.06 * (i % 3)), 1, 0, 12)
	real.add(near)
	var fire := Kit.lamp(real.on_wall(Vector2(0, 330), 2.4), Color("ffa050"), 1.5, 6.0)
	real.root.add_child(fire)
	real.parts["fire"] = fire
	var brass := Color("f0b840")
	var u := BONE
	var b := Kit.Mesher.new()
	for q: Array in [[-150, 26, 60, 26], [-130, -26, 60, -26], [-150, 90, 70, 90]]: b.bar(Vector3(q[0], q[1], 0) * u, Vector3(q[2], q[3], 0) * u, 8.5 * u, brass, 0, 0.2, 10)
	b.bar(Vector3(-20, 26, 0) * u, Vector3(-20, -26, 0) * u, 5 * u, brass, 0, 0.2, 8)
	for i in 10:
		var p := func(q: int) -> Vector3: return Vector3(-150 - 32 * sin(q * PI / 10), 58 - 32 * cos(q * PI / 10), 0) * u
		b.bar(p.call(i), p.call(i + 1), 8.5 * u, brass, 0, 0.2, 10)
	b.bar(Vector3(-126, -26, 0) * u, Vector3(-152, -26, 0) * u, 6 * u, Color("c8ccd8"), 0, 0.1, 8, 13 * u)
	real.add(b, "bone")
	var bell := Kit.Mesher.new()
	var wide := [9.0, 13.0, 20.0, 34.0, 66.0]
	var far := [0.0, 40.0, 84.0, 112.0, 126.0]
	for i in 4: bell.bar(Vector3(far[i], 0, 0) * u, Vector3(far[i + 1], 0, 0) * u, wide[i] * u, brass, 0, 0.2, 22, wide[i + 1] * u)
	for i in 24: bell.bar(Vector3(127 * u, cos(i * TAU / 24) * 66 * u, sin(i * TAU / 24) * 66 * u), Vector3(127 * u, cos((i + 1) * TAU / 24) * 66 * u, sin((i + 1) * TAU / 24) * 66 * u), 4 * u, Color("ffe0a0"), 0, 0.3, 6)
	real.add(bell, "bell").rotation.y = -0.25
	for i in 2: real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 5.5 * u, Color("fce4a8"), 0, 0.25, 10), "tube%d" % i)
	var bend := Kit.Mesher.new()
	for i in 10:
		var p := func(q: int) -> Vector3: return Vector3(26 * sin(q * PI / 10), 26 * cos(q * PI / 10), 0) * u
		bend.bar(p.call(i), p.call(i + 1), 7.5 * u, brass, 0, 0.2, 9)
	real.add(bend, "bend")
	var skin := Small3.own("skin")
	var f := Kit.Mesher.new().ball(Vector3.ZERO, Vector3(23, 23, 16) * u, skin, 0, 0, 8, 14)
	for i in 4: f.bar(Vector3(-16, 14 - i * 9, 12) * u, Vector3(8, 15 - i * 9, 17) * u, 5 * u, skin.darkened(0.06), 0, 0, 7)
	real.add(f, "fist")
	real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 21 * u, Small3.own("top"), 15, 0, 14), "sleeve")
	real.parts["her"] = real.who("Dr. Lindqvist", Vector3.ZERO, 62, "hold")
	for i in 7:
		var p := real.who(["Pim", "Lou", "Doris", "Otis", "Mavis", "Walt", "Mae"][i], Vector3.ZERO, (3 - i) * 5.0)
		p.scale *= 0.7
		real.parts["ear%d" % i] = p


# ---------------------------------------------------------------- six nights of the same thing (favors/sol.gd, Roll)

const KITCHEN := 0.006
const PLACES := 6

## Where they've been put down. `cards` is where there's one, in dots of the page, and how high.
static func table(m: Mini, cards: Array) -> void:
	var real := full(m, 66.0, KITCHEN, _table)
	for i in 12:
		var n: Node3D = real.parts["card%d" % i]
		n.visible = i < cards.size()
		if not n.visible: continue
		var q: Rect2 = cards[i][0]
		n.position = real.at(q.get_center() - m.size / 2, 0.02 + cards[i][1])
		n.scale = Vector3(q.size.x * real.unit, 1, q.size.y * real.unit / real.sn)
	real.fill(m.size / 2)


static func _table(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-56, 40, 0)
	real.sun.light_energy = 0.7
	real.parts.env.ambient_light_color = Color("a89a98")
	var k := Kit.Mesher.new()
	for j in 12: k.box(Vector3(0, -0.05, -3.3 + j * 0.6), Vector3(14, 0.1, 0.59), Color("7a5238").darkened(0.05 * (j * 5 % 3)), 1)
	# what he does it with, and what he does it in
	k.at(Vector3(-3.5, 0.16, 1.3), Vector3(0, 24, 0))
	for x: float in [-0.2, 0.2]: k.at(Vector3(-3.5, 0.18, 1.3) + Vector3(x, 0, 0).rotated(Vector3.UP, deg_to_rad(24)), Vector3(90, 24, 0)).cyl(Vector3(0, -0.4, 0), 0.13, 0.18, 0.8, Color("22222c"), 0, 0, 16).cyl(Vector3(0, 0.4, 0), 0.15, 0.15, 0.01, Color("6a8ac0"), 0, 0.3, 16).cyl(Vector3(0, 0.3, 0), 0.2, 0.2, 0.1, Color("3a3a46"), 0, 0, 16)
	k.at().bar(Vector3(-3.6, 0.2, 1.3), Vector3(-3.4, 0.2, 1.22), 0.07, Color("22222c"))
	var hat := Vector3(3.7, 0, -1.2)
	k.cyl(hat, 0.95, 0.95, 0.05, Color("e0c070"), 15, 0, 28).cyl(hat + Vector3(0, 0.05, 0), 0.5, 0.42, 0.4, Color("e8cc80"), 15, 0, 22).cyl(hat + Vector3(0, 0.05, 0), 0.52, 0.51, 0.12, Color("a8503a"), 15, 0, 22)
	k.cyl(Vector3(-3.6, 0, -1.4), 0.26, 0.3, 0.44, Color("4a8a9a"), 0, 0, 18).cyl(Vector3(-3.6, 0.43, -1.4), 0.26, 0.26, 0.02, Color("4a2c1c"), 0, 0.1, 18)
	real.add(k)
	var l := Kit.lamp(Vector3(0, 2.6, -0.4), Color("ffcf90"), 0.6, 6.0)
	real.root.add_child(l)
	for i in 12: real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3(1, 0.02, 1), Color("fffaf0"), 0, 0.2), "card%d" % i)


## One of the photographs. They're of somewhere real as well, and each has been taken once.
static func photo(m: Mini, q: Rect2, i: int) -> void:
	var real := Real.of(m, 3.0, 0.01, _nights, "photos")
	real.render_target_update_mode = SubViewport.UPDATE_DISABLED
	real.parts["age"] = int(real.parts.get("age", 0)) + 1
	for j in PLACES if real.parts.age < 80 else 0: # he never wakes up for it
		for e in real.parts["sol%d" % j]._eyes: e.scale.y = 0.12
		real.parts["sol%d" % j]._mouth.scale = Vector3(1.0, 4.0, 1.0)
		real.parts["sol%d" % j]._head.rotation = Vector3(0.1, 0.05 * j, 0.12)
	if real.parts.age > 80: for j in PLACES: real.parts["shot%d" % j].render_target_update_mode = SubViewport.UPDATE_DISABLED
	m.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	m.draw_texture_rect(real.parts["shot%d" % i].get_texture(), q, false)


static func _nights(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-38, 26, 0)
	real.sun.light_color = Color("fff0d0") # that'll be the flash
	real.sun.light_energy = 0.85
	real.parts.env.ambient_light_color = Color("7a84b8")
	real.parts.env.ambient_light_energy = 0.5
	for i in PLACES:
		var at := Vector3(0, i * 14.0, 0)
		var big: float = [0.055, 0.08, 0.115, 0.165, 0.23, 0.31][i] * 2.22 / 0.25
		var k := Kit.Mesher.new()
		for j in 8: k.box(at + Vector3(0, 2.0 - j * 0.3, -4.0), Vector3(5, 0.31, 0.05), Color("101634").lerp(Color("3c4878"), j / 7.0), 0, 0.6)
		k.box(at + Vector3(0, 0.0, -0.6), Vector3(5, 0.1, 4.6), Color("3a5a3a"), 6)
		for j in 20: k.ball(at + Vector3(scatter(j, 12.99) * 2.6 - 1.3, 0.6 + scatter(j, 78.2) * 1.0, -3.9), Vector3.ONE * (0.008 + 0.006 * (j % 2)), Color("fffbe0"), 0, 0.9, 4, 6)
		var moon := at + Vector3(-0.85, 1.3, -3.9)
		k.at(moon, Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.16, 0.16, 0.01, Color("fff0c0"), 0, 1.0, 24)
		if i < 5: k.at(moon + Vector3(-0.066 - i * 0.058, 0, 0.05), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.17, 0.17, 0.01, Color("101634").lerp(Color("3c4878"), 0.32), 0, 0.6, 24) # a bit more of it every night
		k.at()
		for j in 9: k.box(at + Vector3(-1.6 + j * 0.4, 0.25, -3.0), Vector3(0.04, 0.4, 0.04), Color("7a6a60")) # a fence
		k.box(at + Vector3(0, 0.36, -3.0), Vector3(4, 0.04, 0.03), Color("7a6a60"))
		var head := 0.68 if i == 1 else minf(0.95, 1.72 - big * 0.49)
		match i:
			0: # a lawn chair
				for j in 5: k.box(at + Vector3(0.13 - 0.2 + j * 0.1, 0.3, -0.2), Vector3(0.1, 0.42, 0.03), Color("f4f0e0") if j % 2 else Color("4aa0a0"))
				for x: float in [-0.14, 0.42]: k.bar(at + Vector3(x, 0.04, 0.1), at + Vector3(x, 0.52, -0.2), 0.018, Color("c8d0d8")).bar(at + Vector3(x, 0.26, -0.15), at + Vector3(x, 0.26, 0.24), 0.022, Color("c8d0d8"))
			1: for j in 9: k.ball(at + Vector3(-0.5 + j * 0.16, 0.24 + 0.05 * sin(j * 2.0), 0.35 + 0.05 * (j % 2)), Vector3(0.2, 0.22, 0.14), Color("3a6a44").lightened(0.07 * (j % 3)), 7, 0, 7, 10)
			2: # a tree, and he's leaning on it
				k.bar(at + Vector3(0.62, 0, -0.2), at + Vector3(0.56, 2.0, -0.2), 0.13, Color("6a4a38"), 1, 0, 10)
				for j in 8: k.ball(at + Vector3(0.05 + (j % 4) * 0.32, 1.7 + (j / 4) * 0.17, 0.15), Vector3(0.24, 0.17, 0.2), Color("356044").lightened(0.06 * (j % 3)), 7, 0, 7, 10)
			3: # the wall by the ice machine
				k.box(at + Vector3(0.95, 0.9, -0.5), Vector3(0.8, 1.8, 0.6), Color("b0d0e4")).box(at + Vector3(0.95, 1.45, -0.19), Vector3(0.66, 0.24, 0.03), Color("3a70a8"), 0, 0.4).box(at + Vector3(0.95, 0.8, -0.19), Vector3(0.62, 0.6, 0.03), Color("88a8bc"))
		for j in 26: # from about eight inches up
			var x := -1.35 + j * 0.108
			k.bar(at + Vector3(x, 0.0, 3.0), at + Vector3(x + sin(j * 2.1) * 0.07, 0.16 + 0.16 * scatter(j, 5.3), 3.0), 0.02, Color("1c3424"), 0, 0, 5, 0.004)
		var glass := Kit.Mesher.new()
		for x: float in [-0.055, 0.055]: glass.cyl(Vector3(x, -0.13, 0), 0.06, 0.042, 0.22, Color("20202a"), 0, 0, 12).cyl(Vector3(x, 0.09, 0), 0.035, 0.035, 0.03, Color("3a3a46"), 0, 0, 10).bar(Vector3(x * 1.4, 0.04, -0.02), Vector3(x * 2.6, 0.3, -0.12), 0.012, Color("5a3a2a"), 0, 0, 5)
		glass.box(Vector3(0, -0.02, 0), Vector3(0.1, 0.05, 0.04), Color("20202a"))
		real.add(k)
		var p := real.who("Sol", at + Vector3(0.13, head - 1.52 * big, 0 if i else -0.1), -8, "asleep" if i == 0 else "stand")
		p.scale *= big
		p._zz = Label3D.new() # not in a photograph
		p._zz.modulate.a = 0.0
		p.add_child(p._zz)
		if i == 0: p.position.y = 0.05
		var g := Kit.show(glass.done()) # they've slid
		g.scale = Vector3.ONE * big
		g.position = p.position + Vector3(0, (1.18 if i else 0.5) * big, 0.34 * big)
		real.root.add_child(g)
		real.parts["sol%d" % i] = p
		var v := SubViewport.new()
		v.size = Vector2i(490, 360)
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		real.add_child(v)
		real.parts["shot%d" % i] = v
		var c := Camera3D.new()
		c.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.size = 1.75
		c.near = 0.1
		c.far = 60.0
		c.position = Real.FAR + at + Vector3(0, 0.87, 25)
		v.add_child(c)
		if Settings.outlines:
			var edge: MeshInstance3D = Game.me.stage._edge.duplicate()
			edge.visible = true
			c.add_child(edge)


# ---------------------------------------------------------------- from the other one (favors/dotty.gd, Cards)

## A pile of them on the boards, one of them on its way over, and who they're about.
static func cards(m: Mini, c: Vector2, size: Vector2, pile: int, turn: float, flying: float) -> void:
	var real := full(m, 66.0, KITCHEN, _porch)
	c -= m.size / 2
	var s := Vector3(size.x * real.unit, 1, size.y * real.unit / real.sn)
	for i in 6:
		var n: Node3D = real.parts["pile%d" % i]
		n.visible = i < pile
		n.position = real.at(c + Vector2(i * 5, i * 5), 0.07 - i * 0.006)
		n.scale = s
	var one: Node3D = real.parts.one
	one.visible = turn < 1.0
	one.position = real.at(c, 0.09 + sin(turn * PI) * 0.3)
	one.scale = s
	one.rotation.z = (1.0 - turn) * PI / 2.0
	for i in 3:
		var n: Node3D = real.parts["fly%d" % i]
		n.visible = flying > 0.0 and flying < 2.5
		if not n.visible: continue
		var k := fposmod(flying * 3.6 + i / 3.0, 1.0)
		n.position = real.at(c - Vector2(0, size.y / 2), 0.1)
		n.scale = s
		n.rotation.x = -k * PI
	for i in 2:
		var x := (size.x / 2 + 118 * m.size.y / 800.0) * (1.0 if i else -1.0)
		real.parts["foot%d" % i].position = real.at(c + Vector2(x, 40 * m.size.y / 800.0), 0.02 * absf(sin(m.t * 2.0 + i)))
		real.parts["foot%d" % i].rotation.y = (-0.9 if i else 0.9) + sin(m.t * 0.7 + i) * 0.1
	real.fill(m.size / 2)


static func _porch(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-52, 42, 0)
	real.sun.light_energy = 0.85
	var k := Kit.Mesher.new()
	for i in 24: k.box(Vector3(-6.6 + i * 0.58, -0.05, 0), Vector3(0.565, 0.1, 8), Color("9a8a7c").darkened(0.05 * (i * 5 % 3)), 1)
	k.soft(Vector3(0, 0.0, 0.1), Vector3(6.6, 0.05, 4.4), 0.02, Color("a8704a"), 15).box(Vector3(0, 0.022, 0.1), Vector3(6.2, 0.012, 4.0), Color("8a4a4a"), 15).box(Vector3(0, 0.026, 0.1), Vector3(5.9, 0.012, 3.7), Color("b88458"), 15)
	for i in 8: k.at(Vector3(scatter(i, 12.99) * 10.0 - 5.0, 0.02, scatter(i, 78.2) * 5.0 - 2.5), Vector3(8, i * 50, 6)).ball(Vector3.ZERO, Vector3(0.14, 0.01, 0.07), [Color("c8803a"), Color("d8a848")][i % 2], 0, 0, 4, 8).at()
	real.add(k)
	var card := Kit.Mesher.new().box(Vector3.ZERO, Vector3(1, 0.012, 1), Color("fff6e4"), 0, 0.2).done()
	for i in 6: real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3(1, 0.012, 1), Color("f0e4cc").darkened(0.05 * (i % 2)), 0, 0.15), "pile%d" % i)
	for i in 4:
		var n := Kit.show(card) if i == 3 else Node3D.new()
		if i < 3: # hinged along the top
			var q := Kit.show(card)
			q.position.z = 0.5
			n.add_child(q)
		real.root.add_child(n)
		real.parts["one" if i == 3 else "fly%d" % i] = n
	for i in 2: real.parts["foot%d" % i] = real.prop("f_slipper", Vector3.ZERO, 0, {"n": i + 1}, 1.5)


# ---------------------------------------------------------------- one corner, very slowly (favors/corners.gd, Show)

const CORNER := 0.0055

## `beds` is where each of the corners is, how wide, how far along, and whether they're late. Yours is the last.
static func corners(m: Mini, heads: Array, beds: Array) -> void:
	var real := full(m, 14.0, CORNER, _carpark.bind(m))
	var mid := m.size / 2
	for i in 5:
		var late: bool = beds[i][3]
		var p: Person = real.parts["them%d" % i]
		p.position = real.on_wall(heads[i] - mid, 0.0) - Vector3(0, 1.5 * p.tall, 0)
		p.turn(deg_to_rad((2 - i) * 9.0))
		p._head.rotation = Vector3(0.42 if late else 0.12, 0, 0.1 * sin(m.t * 1.3 + i) if late else 0.0)
	for i in 6:
		var at: Vector2 = beds[i][0] - mid
		var w: float = beds[i][1]
		_corner(real, "bed%d" % i, at, w, beds[i][2], m.t, 3.4 if i == 5 else 0.62 + 0.02 * i, Color("fffdf6") if not beds[i][3] else Color("e4dcf0"))
	real.fill(mid)


## A corner of a bed, k folds along: a loose flap that comes in, and up, and under.
static func _corner(real: Real, name_: String, c: Vector2, w: float, k: float, t: float, out_: float, col: Color) -> void:
	var u := real.unit
	var f := clampf(k / 5.0, 0.0, 1.0)
	var a := real.on_wall(c + Vector2(-w, w * 0.1), out_)
	var b := real.on_wall(c + Vector2(w * 0.55, w * 0.1), out_)
	var deep := w * 0.52 * u / real.sn
	var side := w * 0.34 * u / real.cs
	if not real.parts.has(name_):
		var n := Kit.Mesher.new().soft(Vector3(0.5, -0.5, -0.5), Vector3(1, 1, 1), 0.06, Color("d0c0a8"), 15)
		for i in 6: n.box(Vector3(0.09 + i * 0.164, -0.55, 0.004), Vector3(0.05, 0.8, 0.01), Color("b89a90"), 15)
		n.box(Vector3(0.5, 0.012, -0.5), Vector3(1.01, 0.03, 1.01), Color("fffaf2"), 15, 0.12)
		real.add(n, name_)
		real.add(Kit.Mesher.new().box(Vector3.ZERO, Vector3.ONE * 0.001, col), name_ + "hem")
	var bed: Node3D = real.parts[name_]
	bed.position = a
	bed.scale = Vector3(b.x - a.x, side, deep)
	var drop := w * lerpf(0.62, 0.2, f) * u / real.cs
	var out := w * lerpf(0.5, 0.0, smoothstep(0.0, 0.8, f)) * u
	var wave := (1.0 - f) * w * 0.09 * u
	var q := Kit.Mesher.new()
	var top: Array[Vector3] = []
	var low: Array[Vector3] = []
	for i in 13:
		var g := i / 12.0
		top.append(a.lerp(b, g) + Vector3(0, 0.03 * side, 0.02))
		low.append(a.lerp(b, g) + Vector3(out * g, -drop - sin(i * 1.4 + t * 1.6) * wave, 0.05 + 0.5 * wave * (1.0 + sin(i * 1.9 + t)) + 0.12 * (1.0 - f)))
	for i in 12:
		var mid0 := top[i].lerp(low[i], 0.72)
		var mid1 := top[i + 1].lerp(low[i + 1], 0.72)
		q.quad(mid0, mid1, top[i + 1], top[i], Color("3f8a5a"), 15, 0.05).quad(low[i], low[i + 1], mid1, mid0, col, 15, 0.1)
	if k > 0.5: # the fold in it
		var to := top[12] + Vector3(out * 0.6 - w * 0.34 * minf(1.0, k - 0.5) * u, -drop * 0.94, 0.1)
		q.quad(low[12] + Vector3(0, 0, 0.03), top[12] + Vector3(0.01, 0, 0.03), top[12] + Vector3(0, 0, 0.05), to, Color("fffdf6"), 15, 0.12).bar(top[12] + Vector3(0, 0, 0.05), to, w * 0.012 * u, Color("b8a8c8"), 0, 0, 5)
	real.parts[name_ + "hem"].mesh = q.done()


static func _carpark(real: Real, m: Mini) -> void:
	real.sun.rotation_degrees = Vector3(-46, 34, 0)
	real.sun.light_color = Color("d8d0ff")
	real.sun.light_energy = 0.55
	real.parts.env.ambient_light_color = Color("8a80b0")
	real.parts.env.ambient_light_energy = 0.62
	RealSets2._backdrop(real, Vector2(2200, 860), Color("0c0a22"), Color("3a2c5a"), -8.0, 0.55)
	var k := Kit.Mesher.new()
	for i in 90: k.ball(real.on_wall(Vector2(scatter(i, 12.99) * 2100 - 1050, scatter(i, 78.2) * 260 - 400), -7.8), Vector3.ONE * (0.009 + 0.004 * (i % 3)), Color("fff4d8"), 0, 0.8, 4, 6)
	var y := real.on_wall(Vector2(0, -72), 0.0).y - 1.5
	k.box(Vector3(0, y - 0.05, 1.0), Vector3(14, 0.1, 9), Color("4a4454"))
	for i in 9: k.box(Vector3(-6.0 + i * 1.5, y + 0.005, -1.7), Vector3(0.09, 0.01, 1.8), Color("d8d0c8"))
	k.box(Vector3(0, y + 1.1, -3.4), Vector3(14, 2.2, 0.3), Color("8a5a62"), 9).box(Vector3(0, y + 2.25, -3.1), Vector3(14, 0.16, 1.2), Color("a83a44"))
	for i in 5: # doors, and who's up
		var x := -4.8 + i * 2.4
		k.box(Vector3(x, y + 0.85, -3.22), Vector3(0.75, 1.7, 0.05), Color("3a8a80")).box(Vector3(x + 1.05, y + 1.1, -3.22), Vector3(0.9, 0.75, 0.05), Color("f0e4d0")).box(Vector3(x + 1.05, y + 1.1, -3.19), Vector3(0.78, 0.63, 0.03), Color("ffd48a") if i % 2 == 0 else Color("3a3460"), 0, 0.9 if i % 2 == 0 else 0.2)
	real.add(k)
	real.root.add_child(Kit.lamp(Vector3(0.4, y + 3.4, 2.2), Color("ffd8a0"), 1.1, 5.0))
	for i in 5: real.parts["them%d" % i] = real.who(m.WHO[i][0], Vector3.ZERO, 0, "hold")


# ---------------------------------------------------------------- the shop's in the globe (favors/globe.gd, In)

const GLOBE := 264.0 # how big it is to begin with, in dots

## `at` is where the globe is, `r` how big, `q` how big the next one in is, and `d` where. There's always one more outside.
static func shop(m: Mini, at: Vector2, r: float, q: float, d: Vector2, up: float) -> void:
	var real := Real.of(m, 3.0, 2.0 / GLOBE, _shops.bind(q, d))
	real.unit = 2.0 / (GLOBE * m.size.y / 800.0)
	var out: float = r / q
	var it: Node3D = real.parts.level0
	it.scale = Vector3(1, 1, 0.12) * out * real.unit
	it.position = real.on_wall(at - d * out - m.size / 2)
	for p: Person in real.parts.folk:
		p._head.rotation = Vector3(-0.5 * up, p._head.rotation.y * (1.0 - up), 0.05 * sin(m.t + p.scale.x * 9.0))
		for e in p._eyes: e.scale = Vector3.ONE * (1.0 + 0.7 * up)
	for i in 4: for j in 7:
		var n: Node3D = real.parts["flake%d_%d" % [i, j]]
		var p := Vector2(fposmod(j * 0.37 + sin(m.t * 0.7 + j) * 0.03, 1.5) - 0.75, fposmod(j * 0.61 + m.t * (0.05 + j % 3 * 0.02), 1.3) - 0.8)
		n.position = Vector3(p.x, -p.y, 0.9)
		n.visible = p.length() < 0.9
	real.fill(m.size / 2)


static func _shops(real: Real, q: float, d: Vector2) -> void:
	real.sun.rotation_degrees = Vector3(-40, 28, 0)
	real.sun.light_energy = 0.8
	real.sun.shadow_enabled = false # they're flat, the way in goes on so long
	real.parts.env.ambient_light_color = Color("b0a4a8")
	real.parts["folk"] = []
	var parent := real.root
	for i in 5: # one that's all round you, and four in there
		var n := Node3D.new()
		parent.add_child(n)
		real.parts["level%d" % i] = n
		n.add_child(Kit.show(_globe(q, d).done()))
		if i > 0:
			n.position = Vector3(d.x, -d.y, 0.7)
			n.scale = Vector3.ONE * q
			for j in 7:
				var f := Kit.show(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.012, Color.WHITE, 0, 0.8, 4, 6).done())
				n.add_child(f)
				real.parts["flake%d_%d" % [i - 1, j]] = f
		for j in 2 if i < 4 else 0:
			var p := Person.make(["You", "Kit"][j], Cast.look(["You", "Kit"][j]))
			n.add_child(p)
			p.scale *= 0.255
			p.position = Vector3([-0.09, 0.53][j], -0.545, 0.35)
			p.turn(deg_to_rad([58, -58][j]), true)
			real.parts.folk.append(p)
		parent = n


## Everything there is in one of them, if it's one across to the side.
static func _globe(q: float, d: Vector2) -> Kit.Mesher:
	var k := Kit.Mesher.new()
	var cap := func(z: float, r: float, c: Color, glow: float, from: float, to: float) -> void: # as much of a round as that
		for i in 40:
			var a := lerpf(from, to, i / 40.0)
			var b := lerpf(from, to, (i + 1) / 40.0)
			k.tri(Vector3(0, sin(from) * r if from > -PI else 0.0, z), Vector3(cos(a) * r, sin(a) * r, z), Vector3(cos(b) * r, sin(b) * r, z), Vector3.BACK, Vector3.BACK, Vector3.BACK, c, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))
	k.box(Vector3(0, -1.0, -0.2), Vector3(1.4, 0.46, 0.8), Color("7a3a34"), 1).box(Vector3(0, -0.86, 0.1), Vector3(1.2, 0.07, 0.9), Color("a85a4a")).box(Vector3(0, -1.2, 0), Vector3(1.66, 0.1, 1.1), Color("8a463c"))
	cap.call(-0.3, 1.0, Color("6a8cd4"), 0.5, -PI, PI)
	cap.call(-0.2, 0.996, Color("d0a47e"), 0.2, -PI + 0.42, -0.42)
	for i in 40: # the glass, where it turns
		var a := i * TAU / 40.0
		var b := (i + 1) * TAU / 40.0
		k.bar(Vector3(cos(a), sin(a), 0), Vector3(cos(b), sin(b), 0), 0.016, Color("e4f0ff"), 0, 0.45, 5)
	for i in 7:
		var a := 1.98 + i * 0.1
		k.bar(Vector3(cos(a), sin(a), 0) * 0.86 + Vector3(0, 0, 1), Vector3(cos(a + 0.1), sin(a + 0.1), 0) * 0.86 + Vector3(0, 0, 1), 0.022, Color.WHITE, 0, 0.8, 5)
	for p: Array in [[-0.62, 0.3], [-0.34, 0.22]]: k.bar(Vector3(p[0], -0.42, -0.1), Vector3(p[0], -0.12, -0.1), p[1], Color("b8684e"), 13, 0.1, 9, p[1] * 0.6)
	k.box(Vector3(-0.58, -0.4, 0.05), Vector3(0.52, 0.2, 0.2), Color("f0e0c8"), 0, 0.1).box(Vector3(-0.58, -0.29, 0.08), Vector3(0.58, 0.06, 0.3), Color("d84a5a"), 0, 0.1) # the motel
	for i in 4: k.box(Vector3(-0.76 + i * 0.12, -0.44, 0.16), Vector3(0.055, 0.12, 0.01), Color("3a9a8a"))
	k.box(Vector3(0.23, -0.14, 0.0), Vector3(0.94, 0.8, 0.2), Color("4a9088"), 9).box(Vector3(0.23, 0.3, 0.12), Vector3(1.06, 0.12, 0.5), Color("6a4a44"), 3) # the shop, with the front off
	k.box(Vector3(0.23, -0.14, 0.11), Vector3(0.82, 0.68, 0.02), Color("f0cc88"), 9, 0.3).box(Vector3(0.23, -0.5, 0.2), Vector3(0.82, 0.1, 0.3), Color("a87850"), 1, 0.1)
	for y: float in [0.0, -0.17]:
		k.box(Vector3(0.23, y - 0.012, 0.18), Vector3(0.74, 0.022, 0.12), Color("8a5a3a"))
		for i in 7: # nothing over five dollars
			var c := Color.from_hsv(fmod(i * 0.17 + absf(y) * 2.0, 1.0), 0.5, 0.88)
			var at := Vector3(-0.09 + i * 0.107, y, 0.2)
			match (i + int(y < 0.0)) % 4:
				0: k.box(at + Vector3(0, 0.045, 0), Vector3(0.07, 0.09, 0.05), c, 0, 0.1)
				1: k.cyl(at, 0.032, 0.026, 0.075, c, 0, 0.1, 10)
				2: k.ball(at + Vector3(0, 0.035, 0), Vector3.ONE * 0.036, c, 0, 0.1, 6, 10).cyl(at, 0.03, 0.02, 0.02, Color("6a4a3a"), 0, 0, 8)
				3: k.box(at + Vector3(0, 0.035, 0), Vector3(0.075, 0.05, 0.05), c, 0, 0.1).ball(at + Vector3(0, 0.075, 0), Vector3.ONE * 0.02, c.lightened(0.3), 0, 0.1, 5, 8)
	k.box(Vector3(d.x, -d.y - q * 1.24 - 0.05, 0.6), Vector3(0.36, 0.1, 0.4), Color("7a4a34"), 1).box(Vector3(d.x, -d.y - q * 1.24 - 0.005, 0.62), Vector3(0.4, 0.02, 0.44), Color("9a6444"))
	return k


# ---------------------------------------------------------------- a very small town (favors/globe.gd, Tweezers)

const TINY := 0.01

static func _tiny(real: Real, p: Vector2, out := 0.0) -> Vector3: return Vector3(p.x * TINY, (out * real.sn - p.y * TINY) / real.cs, out)


static func tiny(m: Mini) -> void:
	var real := full(m, 9.0, TINY, _tiny_town.bind(m), m.u())
	for i in 3:
		var at: Vector2 = m.where[i]
		if i == 0 and m.n > 0: at = m.JOBS[0][3]
		real.parts["it%d" % i].position = _tiny(real, at, 0.75 if i == 2 else 0.95) # in front of the pillow, or that's where it goes when it's dropped
	real.parts.gil.position = _tiny(real, Vector2(-86, 200), 0.0) + Vector3(0, m.hop() * TINY, 0.3)
	real.parts.gil.pose = "cheer" if m.n == 0 else "stand"
	for i in 3:
		var w: Node3D = real.parts["wash%d" % i]
		w.rotation.x = sin(m.t * 3.0 + i) * 0.35 if m.n > 2 else 0.0
	var open := lerpf(17.0, 4.0, maxf(m.pinch, 1.0 if m.held else 0.0))
	var top := Vector2(m.tip.x * 0.55 + 60, -560)
	for i in 2: # and these
		var side := -1.0 if i == 0 else 1.0
		var knee: Vector2 = m.tip.lerp(top, 0.42) + Vector2(side * (open + 13), 0)
		RealSets2.between(real.parts["arm%d" % i], _tiny(real, knee, 1.5), _tiny(real, top + Vector2(side * 9, 0), 1.9))
		RealSets2.between(real.parts["leg%d" % i], _tiny(real, m.tip + Vector2(side * open, -2), 1.0), _tiny(real, knee, 1.5))
		real.parts["knee%d" % i].position = _tiny(real, knee, 1.5)
	real.fill(m.mid())


static func _tiny_town(real: Real, m: Mini) -> void:
	real.sun.rotation_degrees = Vector3(-46, 32, 0)
	real.sun.light_energy = 0.9
	real.parts.env.ambient_light_color = Color("b0a8b8")
	var at := func(x: float, y: float, z := 0.0) -> Vector3: return _tiny(real, Vector2(x, 200), 0.0) + Vector3(0, (200.0 - y) * TINY, z)
	var b := Kit.Mesher.new() # the gift shop
	b.box(Vector3(0, 1.0, -5.0), Vector3(20, 9, 0.1), Color("5a3a56"), 9, 0.05)
	for y: float in [2.7, 0.7, -1.3]:
		b.box(Vector3(0, y, -4.6), Vector3(18, 0.12, 0.7), Color("6a4434"), 1)
		for i in 24:
			var c := Color.from_hsv(fmod(i * 0.29 + y * 0.2, 1.0), 0.4, 0.5)
			var p := Vector3(-8.6 + i * 0.75, y + 0.06, -4.6)
			match i % 4:
				0: b.box(p + Vector3(0, 0.3, 0), Vector3(0.42, 0.6, 0.3), c)
				1: b.cyl(p, 0.2, 0.16, 0.45, c)
				2: b.cyl(p, 0.2, 0.15, 0.12, Color("6a3a34")).ball(p + Vector3(0, 0.3, 0), Vector3.ONE * 0.22, c.lightened(0.2), 0, 0.1)
				3: b.soft(p + Vector3(0, 0.22, 0), Vector3(0.4, 0.44, 0.3), 0.14, c, 15)
	var y0 := _tiny(real, Vector2(0, 318), 0.0).y
	b.box(Vector3(0, y0 - 0.2, 0.5), Vector3(20, 0.4, 5.0), Color("8a5438"), 1)
	real.add(b)
	var k := Kit.Mesher.new()
	var c0 := _tiny(real, Vector2(0, -10), 0.0)
	var sky := func(z: float, r: float, c: Color, glow: float) -> void: for i in 56: k.tri(c0 + Vector3(0, 0, z), c0 + Vector3(cos(i * TAU / 56) * r, sin(i * TAU / 56) * r, z), c0 + Vector3(cos((i + 1) * TAU / 56) * r, sin((i + 1) * TAU / 56) * r, z), Vector3.BACK, Vector3.BACK, Vector3.BACK, c, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2(0, glow))
	sky.call(-2.4, 3.4, Color("7ab4e8"), 0.55)
	k.cyl(at.call(0, 200, 0) + Vector3(0, -0.5, 0), 2.45, 2.74, 0.5, Color("e0ae84"), 6, 0.05, 40)
	for q: Array in [[-176, 130], [-104, 80], [134, 110], [212, 66]]: k.cyl(at.call(q[0], 205, -1.6), q[1] * 0.6 * TINY, q[1] * 0.4 * TINY, q[1] * TINY, Color("d08a72"), 13, 0.12, 10) # a long way off
	k.box(at.call(-210, 168, -0.35), Vector3(1.04, 0.62, 0.7), Color("f4e6cc"), 9).box(at.call(-211, 136, -0.25), Vector3(1.22, 0.14, 1.0), Color("e0607a")) # the motel, and its sign
	for i in 3: k.box(at.call(-241 + i * 32, 180, 0.01), Vector3(0.17, 0.4, 0.02), Color("3a9a8a"))
	k.bar(at.call(-150, 200, 0.1), at.call(-150, 32, 0.1), 0.035, Color("5a4a5a")).box(at.call(-150, 48, 0.1), Vector3(0.56, 0.32, 0.08), Color("e0607a")).box(at.call(-150, 48, 0.15), Vector3(0.44, 0.2, 0.02), Color("ffe9b0"), 0, 0.7)
	k.soft(at.call(-14, 186, 0.55), Vector3(0.9, 0.3, 0.6), 0.14, Color("fbf4ff"), 15, 0.12) # her
	for q: float in [-1.0, 1.0]: k.box(at.call(-14 + q * 10, 187, 0.86), Vector3(0.09, 0.025, 0.02), Color("6a5a7a"))
	k.cyl(at.call(84, 200, 1.15), 0.62, 0.62, 0.03, Color("f4ece0"), 0, 0, 26).cyl(at.call(84, 198, 1.15), 0.53, 0.53, 0.02, Color("48c8d8"), 0, 0.25, 26)
	for x: float in [220.0, 270.0]: k.bar(at.call(x, 200, -0.1), at.call(x, 122, -0.1), 0.028, Color("8a6a4a")) # the laundry
	k.bar(at.call(218, 126, -0.1), at.call(272, 126, -0.1), 0.012, Color("f4ece0"))
	k.cyl(Vector3(0, c0.y - 3.2, 0), 2.5, 2.25, 0.5, Color("7a3a34"), 1, 0, 36).cyl(Vector3(0, y0, 0), 2.8, 2.6, 0.2, Color("8a463c"), 1, 0, 36).cyl(Vector3(0, c0.y - 2.8, 0), 2.35, 2.35, 0.1, Color("b8685a"), 0, 0.05, 36)
	var glass := Kit.Mesher.new()
	for i in 60: # the glass, with the top off
		var a := lerpf(-PI * 1.5 + 0.62, PI * 0.5 - 0.62, i / 60.0)
		var e := lerpf(-PI * 1.5 + 0.62, PI * 0.5 - 0.62, (i + 1) / 60.0)
		glass.bar(c0 + Vector3(cos(a), sin(a), 0) * 3.4, c0 + Vector3(cos(e), sin(e), 0) * 3.4, 0.045, Color("e8f4ff"), 0, 0.45, 6)
	for i in 6: glass.bar(c0 + Vector3(cos(2.5 + i * 0.1), sin(2.5 + i * 0.1), 0) * 3.08 + Vector3(0, 0, 1.0), c0 + Vector3(cos(2.6 + i * 0.1), sin(2.6 + i * 0.1), 0) * 3.08 + Vector3(0, 0, 1.0), 0.06, Color.WHITE, 0, 0.8, 6)
	real.add(glass, "glass").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	real.add(k)
	for i in 3:
		var w := real.add(Kit.Mesher.new().box(Vector3(0, -0.15, 0), Vector3(0.15, 0.3, 0.02), Color(["f4f0ff", "ffd0dc", "d0f0e8"][i]), 15, 0.1), "wash%d" % i)
		w.position = at.call(230 + i * 16, 126, -0.1)
	var l := Cast.look("Gil").duplicate() # it's up on the sign, is his
	l.erase("hat")
	var gil := Person.make("Gil", l)
	real.root.add_child(gil)
	gil.scale *= 0.36
	real.parts["gil"] = gil
	l = Cast.look("Leon").duplicate()
	l.erase("glasses")
	var leon := Person.make("Leon", l)
	real.root.add_child(leon)
	leon.scale *= 0.33
	leon.position = at.call(172, 200, 0.3)
	real.add(Kit.Mesher.new().cyl(Vector3(0, -0.03, 0), 0.13, 0.13, 0.06, Color("4ac0a8"), 0, 0.2, 14).soft(Vector3(0.0, -0.02, 0.13), Vector3(0.24, 0.03, 0.2), 0.014, Color("7be8d8"), 0, 0.3), "it0")
	var g := Kit.Mesher.new().bar(Vector3(-0.13, 0, -0.03), Vector3(0.13, 0, -0.03), 0.018, Color("3a2a2a"))
	for x: float in [-0.06, 0.06]: g.at(Vector3(x, 0, 0), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.065, 0.06, 0.05, Color("ff7a4a"), 0, 0.2, 14).cyl(Vector3(0, 0.05, 0), 0.036, 0.036, 0.01, Color("c8f0ff"), 0, 0.5, 12).at()
	real.add(g, "it1")
	var f := Kit.Mesher.new()
	for q: Array in [[-24, 4, 17], [-4, -6, 23], [20, 2, 18], [2, 8, 18], [-14, 8, 15]]: f.ball(Vector3(q[0], -q[1], (int(q[2]) % 3) * 4) * TINY, Vector3.ONE * float(q[2]) * TINY, Color("f8f8ff"), 0, 0.3, 8, 14)
	real.add(f, "it2")
	var steel := Color("a4b0c8")
	for i in 2:
		real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 0.1, steel, 0, 0.1, 9), "arm%d" % i).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3.RIGHT, 0.055, steel, 0, 0.1, 9, 0.1), "leg%d" % i).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.105, steel, 0, 0.12, 7, 10), "knee%d" % i)


# ---------------------------------------------------------------- what's on the outside (favors/globe.gd, Up)

const ROOFS := 0.0088

static func above(m: Mini) -> void:
	var real := full(m, 6.0, ROOFS, _above)
	var y: float = m.size.y * 0.86
	for i in 2:
		var p: Person = real.parts["who%d" % i]
		p.position = real.on_wall(Vector2(m.size.x * (0.465 + i * 0.07), y - m.size.y * 0.015) - m.size / 2, 0.6) - Vector3(0, 1.5 * p.tall, 0)
		p._head.rotation = Vector3(-0.42, 0.1 * (0.5 - i), 0.04 * sin(m.t * 0.8 + i))
	for i in 5: real.parts["star%d" % i].visible = sin(m.t * 1.4 + i * 1.3) > -0.4
	real.fill(m.size / 2)


static func _above(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-34, 40, 0)
	real.sun.light_color = Color("a8b0ff")
	real.sun.light_energy = 0.4
	real.parts.env.ambient_light_color = Color("6a68a8")
	real.parts.env.ambient_light_energy = 0.6
	RealSets2._backdrop(real, Vector2(2200, 860), Color("0c1030"), Color("4a3468"), -8.0, 0.65)
	for j in 5:
		var k := Kit.Mesher.new()
		for i in 34: k.ball(real.on_wall(Vector2(scatter(i + j * 40, 12.99) * 2100 - 1050, scatter(i + j * 40, 78.2) * 660 - 400), -7.8), Vector3.ONE * (0.012 + 0.008 * (i % 3)), [Color("fff4d8"), Color("c8d4ff")][i % 2], 0, 0.8, 4, 6)
		real.add(k, "star%d" % j)
	var k := Kit.Mesher.new()
	for i in 12: k.ball(real.on_wall(Vector2(-1100 + i * 200, 290), -6.0), Vector3(1.6, 0.6 + 0.4 * absf(sin(i * 2.3)), 0.4), Color("2a2450"), 0, 0.12, 7, 14)
	for q: Array in [[-880, 330, 70, "6a4a62"], [-540, 300, 96, "4a5078"], [-235, 230, 50, "5a4668"], [250, 250, 60, "4a4a70"], [520, 330, 104, "6a4658"], [860, 280, 74, "48507a"]]: # roofs, with everybody under them
		var w: float = q[1] * ROOFS
		var low := real.on_wall(Vector2(q[0], 420), -0.8)
		var tall: float = (420.0 - 288.0 + q[2]) * ROOFS
		var c := Color(q[3])
		k.box(low + Vector3(0, tall / 2, 0), Vector3(w, tall, 1.2), c, 9).gable(low + Vector3(0, tall, 0), Vector3(w * 1.1, 0.42, 1.6), Color("8a3a4c"), 3, c)
		for i in 3: k.box(low + Vector3((i - 1) * w * 0.3, tall - 0.42, 0.62), Vector3(0.3, 0.34, 0.03), Color("ffd488") if (i + int(q[2])) % 3 else Color("2a2c50"), 0, 0.9 if (i + int(q[2])) % 3 else 0.1)
		k.box(low + Vector3(w * 0.3, tall + 0.4, -0.1), Vector3(0.2, 0.5, 0.2), Color("7a4a4a"), 9)
	k.box(real.on_wall(Vector2(0, 470), 0.4), Vector3(22, 0.2, 5), Color("3a3454"))
	real.add(k)
	for i in 2: real.parts["who%d" % i] = real.who(["You", "Kit"][i], Vector3.ZERO, 180 + (i * 2 - 1) * 8)


# ---------------------------------------------------------------- ten cents' worth (favors/flo.gd, Far)

## `r` is how big each of the two of them is, that you're looking through.
static func way_off(m: Mini, c: Vector2, r: float, rise: float) -> void:
	var real := Real.of(m, 0.0, 0.01, _way_off)
	real.unit = 2.0 / r
	var flo: Person = real.parts.flo
	var on: bool = m.hers > 0.0
	for i in 2: # both arms, and there's a flag on each
		var side := -1.0 if i == 0 else 1.0
		flo._arm[i].rotation = Vector3(0, 0, side * (2.55 + sin(m.t * 11.0) * 0.35 if on else 0.35))
		flo._fore[i].rotation = Vector3.ZERO
	for j in 2:
		var h: Node3D = real.parts["hand%d" % j]
		h.visible = m.other > 0.0 and (j == 0 or m.o.get("late", false))
		h.position = real.on_wall(Vector2(r * 0.78 + j * r * 0.42, r * 0.52 + r * 0.05 * j + (1.0 - rise) * r * 0.9), -2.5)
		h.rotation.z = -sin(m.t * 2.2 + j) * 0.24 * rise
	var w := Vector2(r * 3.4, r * 2.1)
	real.put(Rect2(c - w / 2, w), c)


static func _way_off(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-30, 40, 0)
	real.sun.light_color = Color("b0b8ff")
	real.sun.light_energy = 0.5
	real.parts.env.ambient_light_color = Color("6a74b8")
	real.parts.env.ambient_light_energy = 0.62
	var k := Kit.Mesher.new()
	for i in 16: k.box(Vector3(0, 2.1 - i * 0.27, -5), Vector3(8, 0.28, 0.05), Color("141a44").lerp(Color("4a4080"), i / 15.0), 0, 0.6)
	for i in 80: k.ball(Vector3(scatter(i, 12.99) * 7.0 - 3.5, 2.0 - scatter(i, 78.2) * 2.6, -4.9), Vector3.ONE * (0.008 + 0.007 * (i % 3)), Color("fff4d8"), 0, 0.9, 4, 6)
	for i in 14: k.ball(Vector3(-3.6 + i * 0.56, -1.05, -1.5 - (i % 2) * 0.4), Vector3(0.62, 0.3 + 0.14 * absf(sin(i * 2.1)), 0.3), Color("2c3268").lightened(0.04 * (i % 3)), 0, 0.05, 7, 14)
	k.cyl(Vector3(-1.24, -1.6, 0), 1.25, 1.02, 1.29, Color("7a4a62"), 13, 0.05, 14).cyl(Vector3(-1.24, -0.33, 0), 1.05, 1.03, 0.02, Color("a86a6a"), 6, 0.05, 14) # as far up as she could get
	k.cyl(Vector3(-2.4, -1.9, -0.6), 0.9, 0.7, 1.2, Color("5a3c5a"), 13, 0.04, 12)
	for i in 12: k.ball(Vector3(-3.4 + i * 0.62, -1.75, 0.8), Vector3(0.6, 0.42 + 0.1 * sin(i * 1.7), 0.4), Color("343058").lightened(0.03 * (i % 3)), 0, 0.03, 7, 14)
	for i in 3: k.cyl(Vector3(-1.95 + i * 0.66 + (0.2 if i > 1 else 0.0), -0.31, 0.2), 0.03, 0.028, 0.16 + 0.05 * i, Color("4a7a5c"), 0, 0, 7)
	k.box(Vector3(-0.86, -0.28, 0.1), Vector3(0.16, 0.07, 0.1), Color("d8a860")) # she's brought sandwiches
	real.add(k)
	var flo := real.who("Flo", Vector3(-1.24, -0.31, 0.3), 0)
	flo.scale *= 0.3
	real.parts["flo"] = flo
	for i in 2:
		var g := Kit.show(Kit.Mesher.new().bar(Vector3(0, -0.2, 0.02), Vector3(0, -0.62, 0.02), 0.025, Color("f0e0c0")).box(Vector3(0.0, -0.56, 0.02), Vector3(0.34, 0.3, 0.03), Color("ff4a4a"), 0, 0.7).done())
		flo._fore[i].add_child(g)
	real.root.add_child(Kit.lamp(Vector3(-1.1, 0.3, 1.0), Color("ffc080"), 0.9, 1.5))
	for j in 2: # that isn't either of you
		var skin := Color("363c78")
		var h := Kit.Mesher.new().bar(Vector3(0, -3, 0), Vector3(0, 1.2, 0), 0.17, skin, 0, 0.12, 12).ball(Vector3(0, 1.32, 0), Vector3(0.3, 0.3, 0.13), skin, 0, 0.12, 8, 14).bar(Vector3(-0.2, 1.24, 0), Vector3(-0.46, 1.46, 0), 0.07, skin, 0, 0.12, 8)
		for i in 4: h.bar(Vector3(-0.19 + i * 0.125, 1.5, 0), Vector3(-0.28 + i * 0.19, 1.84 + 0.05 * (i % 3), 0), 0.065, skin, 0, 0.12, 8)
		real.add(h, "hand%d" % j)


# ---------------------------------------------------------------- bringing them in (cabins/light.gd, Beam)

const WHEAT := 0.011

static func beam(m: Mini, r: Rect2, wide: float) -> void:
	var real := Real.of(m, 50.0, WHEAT, _wheat)
	var mid := r.get_center()
	var f: Vector2 = m.foot() - mid
	real.parts.house.position = real.at(f + Vector2(0, 40))
	var to: Vector3 = real.at(Vector2.from_angle(m.way) * 300.0) - real.at(Vector2.ZERO)
	real.parts.lens.rotation.y = -atan2(to.z, to.x)
	for i in m.ships.size():
		var q: Dictionary = m.ships[i]
		var s: Node3D = real.parts["ship%d" % i]
		s.visible = not q.home and q.far <= 1.0
		if not s.visible: continue
		var on: bool = absf(m.way - q.a) < wide
		s.position = real.at(m.at(q) - mid, 0.05 + 0.04 * sin(m.t * 3.0 + q.a * 5.0))
		s.rotation = Vector3(0, 0.3 * sin(q.a * 7.0) + 0.1 * sin(m.t), 0.07 * sin(m.t * 2.0 + q.a * 3.0))
		s.get_child(0).visible = not on
		s.get_child(1).visible = on
	for i in 6: real.parts["home%d" % i].visible = i < m.home
	real.put(r, mid)


static func _wheat(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-40, 40, 0)
	real.sun.light_color = Color("98a4ff")
	real.sun.light_energy = 0.42
	real.parts.env.ambient_light_color = Color("7078b8")
	real.parts.env.ambient_light_energy = 0.62
	var k := Kit.Mesher.new().box(Vector3(0, -0.06, 0), Vector3(11, 0.1, 9), Color("94803c"), 6)
	for i in 520: # wheat, as far as there is
		var p := real.at(Vector2(scatter(i, 12.99) * 880 - 440, scatter(i, 78.2) * 540 - 270))
		if p.distance_to(real.at(Vector2(0, 226))) < 0.9: continue
		var tall := 0.17 + 0.09 * scatter(i, 5.3)
		k.bar(p, p + Vector3(0.05, tall, 0), 0.012, Color("a08a4a"), 0, 0, 3, 0.008).ball(p + Vector3(0.055, tall + 0.04, 0), Vector3(0.022, 0.055, 0.022), Color("d0b060"), 0, 0.08, 4, 5)
	real.add(k)
	for q: Array in [[Vector2(-395, 190), 20], [Vector2(392, 205), -25]]: real.prop("scarecrow", real.at(q[0]), q[1], {}, 0.62)
	var house := Node3D.new()
	real.root.add_child(house)
	real.parts["house"] = house
	var h := Kit.Mesher.new().cyl(Vector3.ZERO, 0.62, 0.62, 0.08, Color("8a8494"), 13, 0, 18)
	for i in 5: h.cyl(Vector3(0, 0.08 + i * 0.2, 0), 0.27 - i * 0.022, 0.248 - i * 0.022, 0.2, Color("d83a3a") if i % 2 else Color("f4ecdc"), 0, 0.12, 18)
	h.cyl(Vector3(0, 1.08, 0), 0.24, 0.24, 0.04, Color("4a4a5a"), 0, 0, 18).cyl(Vector3(0, 1.12, 0), 0.13, 0.13, 0.2, Color("ffe08a"), 0, 1.4, 14).cyl(Vector3(0, 1.32, 0), 0.2, 0.02, 0.17, Color("d83a3a"), 0, 0.1, 16).box(Vector3(0, 0.22, 0.26), Vector3(0.13, 0.26, 0.03), Color("5a3a34"))
	for i in 5: h.ball(Vector3(-0.5 + i * 0.24, 0.05, 0.4 + 0.1 * (i % 2)), Vector3(0.12, 0.09, 0.1), Color("7a7488"), 13, 0, 5, 7)
	house.add_child(Kit.show(h.done()))
	house.add_child(Kit.lamp(Vector3(0, 1.3, 0.4), Color("ffd890"), 1.2, 2.2))
	var lens := Node3D.new()
	house.add_child(lens)
	real.parts["lens"] = lens
	var s := SpotLight3D.new()
	s.position = Vector3(0, 1.2, 0)
	s.rotation_degrees = Vector3(-9, -90, 0)
	s.light_color = Color("ffe4a8")
	s.light_energy = 9.0
	s.spot_range = 9.0
	s.spot_angle = 13.0
	s.spot_attenuation = 0.6
	s.light_specular = 0.0
	lens.add_child(s)
	for i in 6:
		var n := Node3D.new()
		real.root.add_child(n)
		n.add_child(Kit.show(_ship(false).done()))
		n.add_child(Kit.show(_ship(true).done()))
		real.parts["ship%d" % i] = n
		real.add(Kit.Mesher.new().cyl(Vector3.ZERO, 0.07, 0.07, 0.03, Color("5a4a3a")).ball(Vector3(0, 0.09, 0), Vector3(0.07, 0.09, 0.07), UI.AMBER, 0, 1.2, 6, 10), "home%d" % i).position = real.at(Vector2(-120 + i * 48, 248))


static func _ship(on: bool) -> Kit.Mesher:
	var wood := Color("c8804a") if on else Color("5c5a88")
	var glow := 0.35 if on else 0.1
	var k := Kit.Mesher.new()
	for i in 6: # a hull, a plank at a time
		var g := i / 5.0
		k.soft(Vector3(0, 0.05 + g * 0.16, 0), Vector3(0.36 + g * 0.26, 0.05, 0.14 + g * 0.1), 0.024, wood.darkened(0.12 * (1.0 - g)), 0, glow, 4, 10)
	k.bar(Vector3(0.0, 0.1, 0), Vector3(0.0, 0.78, 0), 0.016, Color("e0c090") if on else Color("7a78a8"), 0, glow, 6)
	RealSets5.flat(k, Vector3(0.03, 0.74, 0), Vector3(0.03, 0.28, 0), Vector3(0.36, 0.28, 0), Vector3(0, 0.4, 1), Color("ff8a5a") if on else Color("6a5c88"), glow + 0.1)
	RealSets5.flat(k, Vector3(-0.03, 0.66, 0), Vector3(-0.03, 0.28, 0), Vector3(-0.24, 0.28, 0), Vector3(0, 0.4, 1), Color("fff4dc") if on else Color("7a78a4"), glow + 0.1)
	k.box(Vector3(-0.2, 0.27, 0.0), Vector3(0.12, 0.09, 0.12), Color("fff4dc") if on else Color("6a6898"), 0, glow).ball(Vector3(-0.29, 0.3, 0.06), Vector3.ONE * 0.025, Color("ffd070"), 0, 1.4, 5, 7)
	return k


# ---------------------------------------------------------------- eleven parts (occasions.gd, Shake)

const GRIP := 0.005

## `hands` is where each of the two of them is, and which way it's pointing.
static func grip(m: Mini, c: Vector2, hands: Array, looks: Array) -> void:
	var u := minf(m.size.x / 1280.0, m.size.y / 800.0)
	var real := full(m, 5.0, GRIP, _grip.bind(looks), u)
	real.parts.rays.position = real.on_wall(c - m.size / 2, -7.0)
	real.parts.rays.rotation.z = -m.t * 0.05
	for i in 2:
		var h: Node3D = real.parts["hand%d" % i]
		h.position = real.on_wall(hands[i][0] - m.size / 2, 0.05 * i)
		h.rotation = Vector3((0.35 if i else -0.35) + 0.08 * sin(m.t * 1.6 + i), 0, -hands[i][1])
	real.fill(m.size / 2)


static func _grip(real: Real, looks: Array) -> void:
	real.sun.rotation_degrees = Vector3(-42, 30, 0)
	real.sun.light_energy = 0.95
	real.parts.env.ambient_light_color = Color("a89ac0")
	real.add(Kit.Mesher.new().box(Vector3(0, 0, -7.3), Vector3(20, 12, 0.05), Color("1c1430"), 0, 0.5))
	var k := Kit.Mesher.new()
	for i in 18: # rays, for the occasion
		var a := i * TAU / 18.0
		RealSets5.flat(k, Vector3.ZERO, Vector3(cos(a), sin(a), 0) * 9.0, Vector3(cos(a + TAU / 36), sin(a + TAU / 36), 0) * 9.0, Vector3.BACK, Color("35225c"), 0.5)
	real.add(k, "rays").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2: real.add(_palm(looks[i][0], looks[i][1], 1.0 if i == 0 else -1.0), "hand%d" % i)


## A hand, with the fingers along x, as big as sixty two dots.
static func _palm(skin: Color, cuff: Color, thumb: float) -> Kit.Mesher:
	var r := 62.0 * GRIP
	var k := Kit.Mesher.new()
	k.bar(Vector3(-r * 16.0, 0, 0), Vector3(-r * 0.8, 0, 0), r * 0.92, cuff, 15, 0, 18, r * 0.76).bar(Vector3(-r * 1.25, 0, 0), Vector3(-r * 0.75, 0, 0), r * 0.86, cuff.lightened(0.25), 15, 0, 18)
	k.bar(Vector3(-r * 0.9, 0, 0), Vector3(-r * 0.2, 0, 0), r * 0.5, skin, 0, 0, 14).soft(Vector3(0, 0, 0), Vector3(r * 1.7, r * 1.85, r * 0.95), r * 0.46, skin)
	for i in 4:
		var y := (1.5 - i) * r * 0.46
		var far: float = [1.25, 1.5, 1.45, 1.15][i] * r
		k.bar(Vector3(r * 0.55, y, r * 0.05), Vector3(far, y, r * 0.02), r * 0.235, skin, 0, 0, 12, r * 0.21).ball(Vector3(far, y, r * 0.02), Vector3.ONE * r * 0.21, skin, 0, 0, 7, 12).ball(Vector3(r * 0.74, y, r * 0.22), Vector3(r * 0.15, r * 0.16, r * 0.1), skin.lightened(0.05), 0, 0, 5, 8)
		k.ball(Vector3(far + r * 0.03, y, r * 0.17), Vector3(r * 0.12, r * 0.11, r * 0.06), skin.lightened(0.28), 0, 0.05, 5, 8)
	k.bar(Vector3(-r * 0.1, thumb * r * 0.6, r * 0.15), Vector3(r * 0.45, thumb * r * 1.15, r * 0.25), r * 0.26, skin, 0, 0, 12, r * 0.22).ball(Vector3(r * 0.45, thumb * r * 1.15, r * 0.25), Vector3.ONE * r * 0.22, skin, 0, 0, 7, 12)
	return k
