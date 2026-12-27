class_name RealSets4
## And more of them (see real_sets.gd): a furnace, a statue, a traffic light, a full house, a foggy harbor, four singers and a pool.


# ---------------------------------------------------------------- keeping it in (small3.gd, Stoke)

const BOILER := 0.0108

static func furnace(m: Small3.Stoke, r: Rect2) -> void:
	var real := Real.of(m, 8.0, BOILER, _furnace)
	var mid := r.get_center()
	var c := Vector2(-58, 0) # the middle of the door, from the middle of the picture
	var low := 118.0
	for k in 3:
		for i in 7:
			var f: Node3D = real.parts["flame%d_%d" % [k, i]]
			var part: float = [1.0, 0.72, 0.42][k]
			var tall := (70.0 + 150.0 * m.blaze) * part * (1.0 - absf(i - 3) * 0.17) * (0.86 + 0.18 * sin(m.t * (9.0 + i) + i * 2.0)) * minf(1.0, m.blaze * 4.0)
			f.visible = tall > 6.0
			f.position = real.on_wall(c + Vector2((i - 3) * 30.0, low), -0.42 + k * 0.08)
			f.scale = Vector3(1, tall * BOILER, 1)
			f.rotation.z = -sin(m.t * 7.0 + i) * 0.09
	for i in 46:
		var q: Node3D = real.parts["down%d" % i]
		q.visible = i < int(m.fuel * 46.0)
	var l: OmniLight3D = real.parts.light
	l.light_energy = 0.4 + m.blaze * 2.6 * (1.0 + sin(m.t * 17.0) * 0.06 + sin(m.t * 29.0) * 0.05)
	for i in 40:
		var p: Node3D = real.parts["puff%d" % i]
		p.visible = i < m.smoke.size()
		if not p.visible: continue
		var s: Array = m.smoke[i]
		p.position = real.on_wall(c + s[0], 0.25 + (i % 5) * 0.05)
		p.scale = Vector3.ONE * (1.3 - s[2] * 0.5) * (1.0 if s[3] else 0.35)
		p.get_child(0).visible = s[3]
		p.get_child(1).visible = not s[3]
	# you, with the shovel
	var swing := sin(m.toss * PI)
	var you: Person = real.parts.you
	you.rotation.x = 0.0
	you.rotation.z = -swing * 0.16
	var hold := Vector2(-346 + 48 + swing * 32.0, 186 - 78 - swing * 18.0)
	real.parts.shovel.position = real.on_wall(hold, 0.75)
	real.parts.shovel.rotation.z = 0.06 + swing * 0.35
	var ready := m.toss <= 0.0 and m.choke <= 0.0 and not m.ended
	for i in 3:
		var thing: Node3D = real.parts["load%d" % i]
		var fly := m.toss > 0.25 # the one that's on its way in
		thing.visible = (ready or fly) and i == _which(m.feed(m.n if ready else m.n - 1)[0])
		if not thing.visible: continue
		var k := 0.0 if ready else clampf((1.0 - m.toss) / 0.75, 0.0, 1.0)
		var from := hold + Vector2(80, -12)
		thing.position = real.on_wall(from.lerp(c + Vector2(0, 40), k) + Vector2(0, -sin(k * PI) * 70.0), lerpf(0.75, -0.3, k))
		thing.rotation.z = -k * 2.0
	real.parts.needle.rotation.z = lerpf(2.2, -2.2, m.winks / 40.0)
	real.put(r, mid)


static func _which(what: String) -> int: return 1 if "comforter" in what.to_lower() else 2 if "pillow" in what else 0


static func _feather(k: Kit.Mesher, at: Vector3, turn: Vector3, c: Color, glow := 0.0) -> void:
	k.at(at, turn).ball(Vector3.ZERO, Vector3(0.17, 0.02, 0.06), c, 0, glow, 5, 8).bar(Vector3(-0.22, 0, 0), Vector3(0.12, 0.01, 0), 0.01, c.darkened(0.25), 0, glow, 4).at()


static func _furnace(real: Real) -> void:
	real.sun.light_energy = 0.3
	real.sun.light_color = Color("a0a0d0")
	real.parts.env.ambient_light_color = Color("806a80")
	real.parts.env.ambient_light_energy = 0.7
	var c := real.on_wall(Vector2(-58, 0), 0.0)
	var floor_ := real.on_wall(Vector2(0, 186), 0.75).y
	var k := Kit.Mesher.new()
	k.box(Vector3(0, floor_ - 0.1, 0.4), Vector3(12, 0.2, 4.4), Color("4a3e48")).box(Vector3(0, 0, -1.4), Vector3(12, 7, 0.1), Color("6a4048"), 10)
	for i in 14: k.box(Vector3(-5.2 + i * 0.8, floor_ + 0.004, 1.2), Vector3(0.02, 0.01, 2.4), Color("352c36"))
	var iron := Color("5a4a50")
	for i in 40: # the front of it, with a round hole in
		var a := i * TAU / 40.0
		var b := (i + 1) * TAU / 40.0
		for q: Array in [[1.72, 2.9, -0.25]]: k.quad(c + Vector3(cos(a) * q[0], sin(a) * q[0], q[2]), c + Vector3(cos(a) * q[1], sin(a) * q[1], q[2]), c + Vector3(cos(b) * q[1], sin(b) * q[1], q[2]), c + Vector3(cos(b) * q[0], sin(b) * q[0], q[2]), iron, 17)
		k.quad(c + Vector3(cos(b) * 1.6, sin(b) * 1.6, -0.9), c + Vector3(cos(b) * 1.6, sin(b) * 1.6, 0.0), c + Vector3(cos(a) * 1.6, sin(a) * 1.6, 0.0), c + Vector3(cos(a) * 1.6, sin(a) * 1.6, -0.9), Color("3a2420"))
		k.bar(c + Vector3(cos(a), sin(a), 0) * 1.7, c + Vector3(cos(b), sin(b), 0) * 1.7, 0.13, Color("a8784a"), 0, 0, 8)
		k.bar(c + Vector3(cos(a) * 2.88, sin(a) * 2.88, -0.25), c + Vector3(cos(b) * 2.88, sin(b) * 2.88, -0.25), 0.07, Color("3e343c"), 0, 0, 6)
		if i % 2: k.ball(c + Vector3(cos(a), sin(a), 0) * 1.7 + Vector3(0, 0, 0.12), Vector3.ONE * 0.055, Color("e0b080"), 0, 0, 5, 8)
		if i % 3 == 0: k.ball(c + Vector3(cos(a) * 2.6, sin(a) * 2.6, -0.24), Vector3.ONE * 0.05, Color("8a7a80"), 0, 0, 5, 8)
	k.at(c + Vector3(0, 0, -0.92), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 1.7, 1.7, 0.03, Color("1c0e10"), 0, 0, 30).at()
	k.box(c + Vector3(1.86, 0, 0), Vector3(0.2, 0.5, 0.2), Color("8a6040")).box(c + Vector3(-1.86, 0.1, 0.1), Vector3(0.3, 0.16, 0.16), Color("c89a68"))
	for x: float in [2.9, 3.25, -4.2]: # pipes, going wherever they go
		k.bar(Vector3(x, -3.5, -1.1), Vector3(x, 3.5, -1.1), 0.13, Color("7a6468"), 0, 0, 10)
		for y in 3: k.cyl(Vector3(x, -1.2 + y * 1.3, -1.1), 0.17, 0.17, 0.12, Color("a87a4a"), 0, 0, 10)
	k.at(Vector3(-2.95, 1.35, -0.1), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.34, 0.34, 0.1, Color("c89a68"), 0, 0, 20).cyl(Vector3(0, 0.1, 0), 0.28, 0.28, 0.01, Color("fff4dc"), 0, 0.15, 20).at()
	for i in 7: k.ball(Vector3(-2.95, 1.35, 0.015) + Vector3(sin(-2.2 + i * 0.733), cos(-2.2 + i * 0.733), 0) * 0.23, Vector3.ONE * 0.018, Color("3a2430"), 0, 0, 4, 5)
	for i in 6: # what's waiting its turn
		k.at(Vector3(-4.35 + (i % 3) * 0.42, floor_ + 0.12 + (i / 3) * 0.2, 0.1 + (i % 2) * 0.15), Vector3(i * 7, i * 50, i * 11)).soft(Vector3.ZERO, Vector3(0.7, 0.22, 0.5), 0.1, [Color("fbf6ea"), Color("e0dcf0"), Color("f4e0d0")][i % 3])
	k.at()
	for i in 18: _feather(k, Vector3(-2.9 + fmod(i * 1.37, 3.4), floor_ + 0.02, 0.6 + fmod(i * 0.61, 1.1)), Vector3(0, i * 70, 0), Color("e8e0dc"))
	real.add(k)
	real.add(Kit.Mesher.new().bar(Vector3.ZERO, Vector3(0, 0.22, 0), 0.02, Color("c83a3a"), 0, 0.2, 5, 0.005), "needle").position = Vector3(-2.95, 1.35, 0.03)
	for j in 3:
		var one := Kit.Mesher.new()
		var w: float = [0.31, 0.23, 0.13][j]
		var ink: Color = [Color("d8402a"), Color("ff8a2a"), Color("ffe08a")][j]
		one.cyl(Vector3.ZERO, w * 0.8, w, 0.3, ink, 0, 0.8 + j * 0.35, 10).cyl(Vector3(0, 0.3, 0), w, w * 0.55, 0.35, ink, 0, 0.8 + j * 0.35, 10).cyl(Vector3(0, 0.65, 0), w * 0.55, 0.01, 0.35, ink, 0, 0.8 + j * 0.35, 10)
		var mesh := one.done()
		for i in 7:
			var f := Kit.show(mesh)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			real.root.add_child(f)
			real.parts["flame%d_%d" % [j, i]] = f
	var shapes := []
	for q: Array in [["f4ece0", 0.1], ["ffc890", 0.3], ["ff9a4a", 0.6]]:
		var f := Kit.Mesher.new()
		_feather(f, Vector3.ZERO, Vector3.ZERO, Color(q[0]), q[1])
		shapes.append(f.done())
	for i in 46: # it fills from the bottom
		var up := i * 3.8
		var y := 118.0 - 6.0 - up
		var w := sqrt(maxf(0.0, 140.0 * 140.0 - y * y)) * 0.86
		var d := Kit.show(shapes[[0, 1, 0, 2, 0][i % 5]])
		real.root.add_child(d)
		d.position = real.on_wall(Vector2(-58 + sin(i * 2.39) * w, y), -0.12 - (i % 4) * 0.05)
		d.rotation = Vector3(0.7, 0, i * 1.7)
		d.scale = Vector3.ONE * 1.25
		real.parts["down%d" % i] = d
	var both := [Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.16, Color("8a8088"), 0, 0.05, 6, 10).done(), Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.13, Color("ffc060"), 0, 1.4, 5, 8).done()]
	for i in 40:
		var p := Node3D.new()
		real.root.add_child(p)
		for q: Mesh in both: p.add_child(Kit.show(q))
		real.parts["puff%d" % i] = p
	var l := Kit.lamp(c + Vector3(0, -0.5, 0.9), Color("ff9a4a"), 2.0, 7.0)
	real.root.add_child(l)
	real.parts["light"] = l
	real.parts["you"] = real.who("You", real.at(Vector2.ZERO) * 0.0 + Vector3(-346 * BOILER, floor_, 0.6), 68, "hold")
	real.add(Kit.Mesher.new().bar(Vector3(-0.42, 0.16, 0), Vector3(0.62, -0.1, 0), 0.035, Color("9a6a3e"), 0, 0, 7).box(Vector3(-0.44, 0.165, 0), Vector3(0.05, 0.05, 0.22), Color("9a6a3e")).at(Vector3(0.88, -0.14, 0), Vector3(0, 0, -6)).soft(Vector3.ZERO, Vector3(0.6, 0.05, 0.44), 0.02, Color("a8b2c4")).box(Vector3(-0.27, 0.05, 0), Vector3(0.05, 0.1, 0.42), Color("8a94a8")).at(), "shovel")
	var heap := Kit.Mesher.new()
	for i in 9: _feather(heap, Vector3(sin(i * 2.4) * 0.16, i * 0.035, cos(i * 2.4) * 0.1), Vector3(0, i * 75, sin(i * 1.3) * 25), Color("f4f0e8").darkened((i % 3) * 0.06), 0.15)
	real.add(heap, "load0")
	var quilt := Kit.Mesher.new()
	for i in 3: quilt.soft(Vector3(0, 0.02 + i * 0.13, 0), Vector3(0.72, 0.14, 0.46), 0.06, Color("c8505a").lightened(i * 0.12), 0, 0.05).box(Vector3(0, 0.02 + i * 0.13, 0.225), Vector3(0.68, 0.02, 0.02), Color("f4d8c0"))
	real.add(quilt, "load1")
	real.add(Kit.Mesher.new().soft(Vector3(0, 0.1, 0), Vector3(0.68, 0.26, 0.46), 0.12, Color("fbf6ea"), 0, 0.08, 7, 14).bar(Vector3(-0.24, 0.1, 0.225), Vector3(0.24, 0.1, 0.225), 0.015, Color("c8a878")), "load2")


# ---------------------------------------------------------------- a stiff arm (small3.gd, Ease)

const BRONZE := 0.01

static func statue(m: Small3.Ease, r: Rect2, shake_: Vector2, all: float) -> void:
	var real := Real.of(m, 8.0, BRONZE, _square)
	var mid := r.get_center()
	var b := Vector2(210 - 438, 436 - 218)
	var parts := [0.0, 0.0, 0.0] # the shoulder first, then the elbow, then the finger
	for i in 3: parts[i] = clampf(all * 3.0 - i, 0.0, 1.0)
	var s := b + Vector2(70, -168)
	var a1 := lerpf(-0.8, 0.2, parts[0])
	var a2: float = a1 + lerpf(0.05, 0.7, parts[1])
	var a3: float = a2 + lerpf(0.0, 1.0, parts[2])
	var elbow := s + Vector2.from_angle(a1) * 116.0 + shake_ * 0.4
	var hand := elbow + Vector2.from_angle(a2) * 92.0 + shake_ * 0.7
	var tip := hand + Vector2.from_angle(a3) * 48.0
	for q: Array in [["upper", s, a1], ["fore", elbow, a2], ["finger", hand, a3]]:
		real.parts[q[0]].position = real.on_wall(q[1], 0.25)
		real.parts[q[0]].rotation.z = -q[2]
	real.parts.head.position = real.on_wall(b + Vector2(4, -246) + shake_ * 0.3, 0.05)
	real.parts.head.rotation.y = 0.35
	real.parts.eyes.scale = Vector3.ONE * (1.0 if m.strain < m.most() * 0.75 else 1.4)
	var pig: Node3D = real.parts.pigeon # and it isn't getting off
	pig.position = real.on_wall(tip + Vector2(0, -6) - Vector2(0, m.hurt * 46.0), 0.25)
	for i in 2: pig.get_child(i + 1).rotation.x = (1.0 if i else -1.0) * (sin(m.t * 30.0) * 0.8 if m.hurt > 0.0 else 1.2)
	real.put(r, mid)


static func _square(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-28, 44, 0)
	real.sun.light_color = Color("ffc898")
	real.sun.light_energy = 1.1
	real.parts.env.ambient_light_color = Color("8088b8")
	real.parts.env.ambient_light_energy = 0.75
	RealSets2._backdrop(real, Vector2(876, 436), Color("34457a"), Color("f0b088"), -9.0, 0.75)
	var far := Kit.Mesher.new()
	for i in 9: # the town, with its supper on
		var tall := 1.7 + (i * 47 % 90) * 0.012
		var x := -4.6 + i * 1.15
		var y := real.on_wall(Vector2(0, 218), -7.0).y
		var ink := [Color("6a5470"), Color("5c4c6c"), Color("745a70")][i % 3] as Color
		far.box(Vector3(x, y + tall / 2, -7.0 - (i % 2) * 0.6), Vector3(1.08, tall, 0.8), ink, 9)
		if i % 3 == 1: far.gable(Vector3(x, y + tall, -7.0 - (i % 2) * 0.6), Vector3(1.2, 0.45, 0.9), Color("8a4a50"), 3, ink)
		else: far.box(Vector3(x, y + tall + 0.04, -7.0 - (i % 2) * 0.6), Vector3(1.16, 0.1, 0.9), ink.lightened(0.15))
		for j in 6: if (i * 7 + j * 3) % 5 < 3: far.box(Vector3(x - 0.3 + (j % 3) * 0.3, y + 0.75 + (j / 3) * 0.55, -6.59 - (i % 2) * 0.6), Vector3(0.16, 0.24, 0.02), Color("ffc870"), 0, 0.9)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bronze := Color("58987e")
	var dark := Color("34685a")
	var light := Color("98d0b0")
	var b := real.on_wall(Vector2(210 - 438, 218), 0.0)
	var k := Kit.Mesher.new().at(b)
	k.cyl(Vector3(0, -0.3, 0), 1.0, 0.72, 1.85, bronze, 0, 0, 22).ball(Vector3(0, 1.5, 0), Vector3(0.88, 0.5, 0.48), bronze, 0, 0, 10, 20)
	k.box(Vector3(0.04, 0.7, 0.72), Vector3(0.05, 1.7, 0.1), dark)
	for i in 4: for x: float in [-0.12, 0.2]: k.ball(Vector3(x, 1.55 - i * 0.42, 0.62 + i * 0.09), Vector3.ONE * 0.065, light, 0, 0, 6, 10)
	for i in 9: # a sash, and he earned some of it
		var u := i / 9.0
		var v := (i + 1) / 9.0
		k.bar(Vector3(lerpf(-0.62, 0.7, u), lerpf(1.66, 0.3, u), 0.42 + 0.3 * sin(u * PI * 0.6)), Vector3(lerpf(-0.62, 0.7, v), lerpf(1.66, 0.3, v), 0.42 + 0.3 * sin(v * PI * 0.6)), 0.15, light, 0, 0, 8)
	for i in 3: k.at(b + Vector3(0.42 + i * 0.13, 1.22, 0.62), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.055, 0.055, 0.03, Color("d8b868"), 0, 0, 10)
	k.at(b)
	for q: float in [-1.0, 1.0]:
		k.soft(Vector3(q * 0.7, 1.86, 0), Vector3(0.56, 0.12, 0.5), 0.05, light)
		for i in 6: k.bar(Vector3(q * 0.7 - 0.22 + i * 0.09, 1.82, 0.22), Vector3(q * 0.7 - 0.22 + i * 0.09, 1.64, 0.26), 0.025, light.darkened(0.2), 0, 0, 5)
	k.bar(Vector3(-0.74, 1.62, 0.05), Vector3(-1.0, 0.8, 0.15), 0.22, bronze, 0, 0, 12).bar(Vector3(-1.0, 0.8, 0.15), Vector3(-0.72, 0.1, 0.45), 0.19, bronze.darkened(0.1), 0, 0, 12)
	for i in 5: k.bar(Vector3(-0.8 + i * 0.3, -0.2 + (i % 2) * 0.1, 0.86), Vector3(-0.82 + i * 0.31, 0.16, 0.84), 0.02, light.darkened(0.1), 0, 0, 4) # where it's run in the rain
	k.at()
	real.add(k)
	var h := Kit.Mesher.new()
	h.cyl(Vector3(0, -0.6, 0), 0.2, 0.18, 0.4, dark, 0, 0, 12).ball(Vector3.ZERO, Vector3(0.4, 0.43, 0.4), bronze, 0, 0, 11, 18).ball(Vector3(0, -0.02, 0.4), Vector3(0.075, 0.09, 0.1), bronze.lightened(0.1))
	for q: float in [-1.0, 1.0]:
		h.bar(Vector3(0.02 * q, -0.13, 0.41), Vector3(0.2 * q, -0.1, 0.36), 0.045, light, 0, 0, 7).bar(Vector3(0.2 * q, -0.1, 0.36), Vector3(0.32 * q, -0.17, 0.26), 0.04, light, 0, 0, 7, 0.01).ball(Vector3(q * 0.4, 0, 0), Vector3(0.05, 0.09, 0.07), bronze)
		h.bar(Vector3(0.06 * q, 0.17, 0.37), Vector3(0.24 * q, 0.2, 0.31), 0.03, dark, 0, 0, 6)
	h.box(Vector3(0, -0.25, 0.34), Vector3(0.16, 0.03, 0.04), Color("16302c"))
	for i in 3: # three corners to it
		var a := deg_to_rad(90 + i * 120)
		h.at(Vector3(0, 0.3, 0), Vector3(0, 90 - rad_to_deg(a), 0)).ball(Vector3(0, 0.05, 0.3), Vector3(0.52, 0.17, 0.13), dark, 0, 0, 8, 14).bar(Vector3(-0.48, 0.1, 0.33), Vector3(0.48, 0.1, 0.33), 0.025, light, 0, 0, 5)
	h.at().ball(Vector3(0, 0.34, 0), Vector3(0.36, 0.28, 0.36), dark, 0, 0, 8, 14)
	real.add(h, "head")
	var e := Kit.Mesher.new()
	for q: float in [-1.0, 1.0]: e.ball(Vector3(q * 0.13, 0, 0), Vector3(0.07, 0.075, 0.05), Color("f4f8ec"), 0, 0.3, 7, 10).ball(Vector3(q * 0.13 + 0.015, -0.01, 0.04), Vector3(0.034, 0.038, 0.02), Color("16302c"), 0, 0, 6, 8)
	var eyes := Kit.show(e.done())
	real.parts.head.add_child(eyes)
	eyes.position = Vector3(0, 0.06, 0.36)
	real.parts["eyes"] = eyes
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.27, bronze, 0, 0, 9, 14).bar(Vector3.ZERO, Vector3(1.16, 0, 0), 0.225, bronze, 0, 0, 14, 0.19).bar(Vector3(0.1, 0.17, 0.1), Vector3(1.0, 0.15, 0.1), 0.025, light, 0, 0, 5), "upper")
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.225, bronze, 0, 0, 9, 14).bar(Vector3.ZERO, Vector3(0.86, 0, 0), 0.19, bronze, 0, 0, 14, 0.15).bar(Vector3(0.68, 0, 0), Vector3(0.86, 0, 0), 0.21, light, 0, 0, 14).ball(Vector3(0, 0, 0.2), Vector3(0.07, 0.07, 0.04), dark), "fore")
	real.add(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.21, 0.19, 0.18), bronze, 0, 0, 9, 14).bar(Vector3.ZERO, Vector3(0.44, 0, 0), 0.065, bronze, 0, 0, 9, 0.05).ball(Vector3(0.44, 0, 0), Vector3.ONE * 0.052, light).ball(Vector3(0.08, -0.12, 0.1), Vector3(0.1, 0.075, 0.08), bronze.darkened(0.12)).ball(Vector3(0.06, -0.12, 0.0), Vector3(0.1, 0.075, 0.08), bronze.darkened(0.12)).ball(Vector3(0.02, 0.08, 0.15), Vector3(0.09, 0.05, 0.05), light), "finger")
	real.parts["pigeon"] = RealSets3.pigeon(real, 0.95)


## Holding it in, behind a card with a straight mouth on. Nothing, if it's somebody who can't be stood there.
static func straight(m: Small3.Ease, r: Rect2, shake_: Vector2) -> bool:
	var who: String = m.o.get("who", "")
	if not Figures._body(who): return false
	var real := Real.of(m, 3.0, 0.0024, _parlor.bind(who))
	var mid := r.get_center()
	var big := 1.0 + m.strain * 0.07
	var p: Person = real.parts.who
	var tall: float = 1.42 * p.tall
	p.scale = Vector3.ONE * big
	p.talking = 1.0 if m.hurt > 0.0 or m.strain > m.most() - 0.1 else 0.0
	p.position = real.on_wall(Vector2(330 - 438 + shake_.x, 64 - absf(shake_.y)), 0.0) - Vector3(0, tall * big, 0)
	var slip := clampf(m.strain / m.most(), 0.0, 1.0)
	real.parts.card.position = real.on_wall(Vector2(330 - 438 + shake_.x, 98 + slip * 26.0 + m.hurt * 150.0), 0.36)
	real.parts.card.rotation.z = 0.04 - shake_.x * 0.012 - m.hurt * 0.5
	real.put(r, mid)
	return true


static func _parlor(real: Real, who: String) -> void:
	real.sun.rotation_degrees = Vector3(-24, 34, 0)
	real.sun.light_energy = 0.75
	real.parts.env.ambient_light_color = Color("c098b0")
	real.parts.env.ambient_light_energy = 0.7
	var k := Kit.Mesher.new().box(Vector3(0, 0, -0.6), Vector3(3, 1.6, 0.05), Color("8a4066"))
	for i in 15: k.box(Vector3(-1.05 + i * 0.15, 0, -0.57), Vector3(0.075, 1.6, 0.01), Color("9c4c72"))
	for i in 40: k.ball(Vector3(-1.05 + (i % 8) * 0.3 + (i / 8 % 2) * 0.15, -0.5 + (i / 8) * 0.24, -0.56), Vector3(0.022, 0.03, 0.006), Color("e898a8"), 0, 0.1, 5, 8)
	k.box(Vector3(0, -0.36, -0.55), Vector3(3, 0.4, 0.04), Color("5a3040"), 1).box(Vector3(0, -0.15, -0.53), Vector3(3, 0.03, 0.06), Color("c08a60"))
	k.box(Vector3(-0.78, 0.18, -0.55), Vector3(0.3, 0.36, 0.03), Color("d8a850")).box(Vector3(-0.78, 0.18, -0.533), Vector3(0.25, 0.31, 0.01), Color("7a90a8")).ball(Vector3(-0.78, 0.1, -0.53), Vector3(0.12, 0.07, 0.01), Color("5a8a5a"))
	k.bar(Vector3(0.36, 0.2, -0.52), Vector3(0.36, 0.2, -0.44), 0.014, Color("d8a850")).cyl(Vector3(0.36, 0.2, -0.44), 0.07, 0.045, 0.09, Color("ffe0a0"), 0, 1.0, 14)
	real.add(k)
	real.root.add_child(Kit.lamp(Vector3(0.36, 0.26, -0.3), Color("ffcf90"), 0.6, 1.4))
	var p := real.who(who, Vector3.ZERO, 0)
	real.parts["who"] = p
	var hand := Color(str(Cast.look(who).get("skin", "ecc0a4")))
	var c := Kit.Mesher.new().box(Vector3.ZERO, Vector3(0.38, 0.18, 0.012), Color("fff6e2"), 0, 0.1).box(Vector3(0, 0, -0.002), Vector3(0.392, 0.192, 0.01), Color("c8a878"))
	c.bar(Vector3(-0.082, 0, 0.008), Vector3(0.082, 0, 0.008), 0.009, Color("5a2030"), 0, 0, 6)
	for q: float in [-1.0, 1.0]:
		c.bar(Vector3(q * 0.082, 0, 0.008), Vector3(q * 0.098, -0.012, 0.008), 0.008, Color("5a2030"), 0, 0, 5)
		for i in 3: c.ball(Vector3(q * 0.182, -0.015 - i * 0.027, 0.014), Vector3(0.03, 0.013, 0.013), hand, 0, 0, 6, 9)
	real.add(c, "card")


## The smallest of the mountains, coming up out of its collar.
static func shy(m: Small3.Ease, r: Rect2, shake_: Vector2, all: float, pink: float) -> void:
	var real := Real.of(m, 7.0, BRONZE, _valley)
	var mid := r.get_center()
	var b: Node3D = real.parts.it
	b.position = real.on_wall(Vector2(330 - 438, 218 + 150 - all * 130.0) + shake_, 0.0)
	b.get_child(0).mesh = real.parts.coats[clampi(int(pink * 4.99), 0, 4)]
	var on := m.strain > Small3.Ease.LOW
	real.parts.look.position = Vector3(0.08, 0, 0) if on else Vector3(-0.09, -0.05, 0)
	real.parts.mouth.scale = Vector3.ONE * (0.06 + all * 0.2)
	real.put(r, mid)


static func _valley(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-34, 40, 0)
	real.sun.light_color = Color("fff0dc")
	real.parts.env.ambient_light_color = Color("98a0d0")
	real.parts.env.ambient_light_energy = 0.75
	real.sun.light_energy = 0.9
	RealSets2._backdrop(real, Vector2(876, 436), Color("1c3050"), Color("a89cc0"), -12.0, 0.7)
	var low := real.on_wall(Vector2(0, 218), 0.0).y
	var k := Kit.Mesher.new()
	for i in 9: # the rest of the row, a long way behind
		var x := -4.8 + i * 1.25
		k.cyl(Vector3(x, low - 0.6, -8.0 - (i % 2)), 1.3, 0.1, 2.6 + (i * 37 % 50) * 0.02, Color("5a5272").lightened(0.06 * (i % 3)), 0, 0.05, 9).cyl(Vector3(x, low + 1.35 + (i * 37 % 50) * 0.0155, -8.0 - (i % 2)), 0.36, 0.09, 0.56, Color("e8e4f4"), 0, 0.1, 9)
	real.add(k).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var f := Kit.Mesher.new()
	for i in 16:
		var at := Vector3(-4.7 + i * 0.64, low - 0.45 + sin(i * 2.1) * 0.12, 1.5 + (i % 2) * 0.4)
		for j in 3: f.cyl(at + Vector3(0, 0.15 + j * 0.25, 0), 0.34 - j * 0.08, 0.04, 0.4, Color("2a4a48").lightened(0.04 * j), 0, 0, 8)
	real.add(f)
	var it := Node3D.new()
	real.root.add_child(it)
	real.parts["it"] = it
	var coats := []
	for i in 5:
		var c := Color("c4a898").lerp(Color("f0909a"), i / 4.0 * 0.8)
		var q := Kit.Mesher.new()
		for j in 9: # in layers, the way they come
			var u := j / 9.0
			var v := (j + 1) / 9.0
			q.cyl(Vector3(0, -0.4 + u * 3.5, 0), 2.3 * sqrt(1.0 - pow(u, 2.2)), 2.3 * sqrt(maxf(0.02, 1.0 - pow(v, 2.2))), 3.5 / 9.0 + 0.01, c.darkened(0.07 * (j % 2)), 0, 0.05, 22)
		for x: float in [-1.0, 1.0]: q.ball(Vector3(x * 1.12, 1.46, 1.38), Vector3(0.27, 0.22, 0.14), c.lerp(Color("ff6070"), 0.25 + i * 0.13), 0, 0.1, 8, 12)
		coats.append(q.done())
	real.parts["coats"] = coats
	it.add_child(Kit.show(coats[0]))
	var h := Kit.Mesher.new()
	for i in 13: h.ball(Vector3(cos(i * 0.483) * 0.95, 2.86 + 0.12 * sin(i * 2.3), sin(i * 0.483) * 0.95), Vector3(0.42, 0.3, 0.42), Color("f4f0f8"), 0, 0.1, 7, 12)
	h.ball(Vector3(0, 3.0, 0), Vector3(1.1, 0.5, 1.1), Color("fbf8ff"), 0, 0.1, 9, 16)
	for x: float in [-1.0, 1.0]: h.ball(Vector3(x * 0.62, 1.98, 1.52), Vector3(0.3, 0.3, 0.16), Color.WHITE, 0, 0.35, 10, 16)
	it.add_child(Kit.show(h.done()))
	var e := Kit.Mesher.new()
	for x: float in [-1.0, 1.0]: e.ball(Vector3(x * 0.62, 1.98, 1.66), Vector3(0.14, 0.14, 0.07), Color("1a1220"), 0, 0, 8, 12).ball(Vector3(x * 0.62 + 0.04, 2.03, 1.72), Vector3(0.04, 0.04, 0.03), Color.WHITE, 0, 0.8, 5, 8)
	var look := Kit.show(e.done())
	it.add_child(look)
	real.parts["look"] = look
	var mouth := Kit.show(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(1, 1, 0.5), Color("4a2028"), 0, 0, 8, 14).done())
	it.add_child(mouth)
	mouth.position = Vector3(0, 1.2, 1.78)
	real.parts["mouth"] = mouth


# ---------------------------------------------------------------- being a traffic light (small3.gd, Tone)

const CORNER := 0.008

static func signal_(m: Small3.Tone, r: Rect2) -> void:
	var real := Real.of(m, 9.0, CORNER, _corner)
	var glow := 0.0
	for i in 3:
		var on := -1.0
		if i == m.n % 3 and not (m.show > 0.0 and m.show < 0.35): on = m.want[m.n] if m.show > 0.0 else m.k
		var ink := Color(m.o.rounds[i][1] if i < m.o.rounds.size() else "808080")
		var step := -1 if on < 0.0 else int(on * 15.99)
		var key := "face%d_%d" % [i, step]
		if not real.parts.has(key): real.parts[key] = _mood(ink, step / 15.0 if step >= 0 else -1.0)
		real.parts["lens%d" % i].mesh = real.parts[key]
		var l: OmniLight3D = real.parts["light%d" % i]
		l.light_color = ink
		l.light_energy = maxf(0.0, on) * 2.4
		glow = maxf(glow, on)
	real.put(r, r.get_center())


## How it feels about things: from hardly on and a bit sorry, to all the way up and rather cross.
static func _mood(c: Color, on: float) -> Mesh:
	var k := Kit.Mesher.new()
	var ink := Color("241828")
	k.ball(Vector3.ZERO, Vector3(0.39, 0.39, 0.16), c.darkened(0.78) if on < 0.0 else c.darkened(0.55 * (1.0 - on)), 0, 0.0 if on < 0.0 else 0.12 + on * 0.75, 12, 24)
	if on < 0.0: return k.done()
	for q: float in [-1.0, 1.0]:
		k.ball(Vector3(q * 0.13, 0.03, 0.15), Vector3(0.05, 0.055, 0.03), ink, 0, 0, 7, 10).bar(Vector3(q * 0.21, 0.135 + on * 0.04, 0.14), Vector3(q * 0.07, 0.185 - on * 0.09, 0.16), 0.019, ink, 0, 0, 6)
	var was := Vector3.ZERO
	for i in 9:
		var at := Vector3((i - 4) * 0.04, -0.16 - (1.0 - pow((i - 4) / 4.0, 2.0)) * lerpf(0.072, -0.072, on), 0.155)
		if i > 0: k.bar(was, at, 0.018, ink, 0, 0, 6)
		was = at
	return k.done()


static func _corner(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-36, -40, 0)
	real.sun.light_color = Color("a8b4ff")
	real.sun.light_energy = 0.5
	real.parts.env.ambient_light_color = Color("7478b0")
	real.parts.env.ambient_light_energy = 0.7
	RealSets2._backdrop(real, Vector2(876, 436), Color("141a40"), Color("7a5080"), -12.0, 0.6)
	var low := real.on_wall(Vector2(0, 174), 0.0).y
	var far := Kit.Mesher.new()
	for i in 60: far.ball(real.on_wall(Vector2(fposmod(sin(i * 12.99) * 4375.0, 876) - 438, fposmod(sin(i * 78.2) * 4375.0, 270) - 214), -11.8), Vector3.ONE * (0.012 + 0.008 * (i % 3)), Color("fff4e0"), 0, 0.8, 4, 6)
	for i in 6: far.ball(Vector3(-4.4 + i * 1.8, low + 0.2, -11.0), Vector3(1.5, 0.9 + (i * 37 % 50) * 0.015, 0.4), Color("4a3a60").lightened(0.05 * (i % 2)), 0, 0.05, 8, 16)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new().box(Vector3(0, low - 0.1, -3.0), Vector3(12, 0.2, 16), Color("6a5a58"), 6).box(Vector3(0, low, 0.5), Vector3(12, 0.03, 2.6), Color("3c3a4c"), 7)
	for i in 9: k.box(Vector3(-3.9 + i * 1.0, low + 0.02, 0.6), Vector3(0.56, 0.012, 0.08), Color("f0dc9a"), 0, 0.1)
	for z: float in [-0.75, 1.75]: k.box(Vector3(0, low + 0.02, z), Vector3(12, 0.012, 0.05), Color("d8d4e0"))
	for i in 5: # houses, with somebody in
		var at := Vector3(-3.6 + i * 1.75, low, -5.0 - (i % 2) * 0.8)
		var ink: Color = [Color("8a5a5a"), Color("5a7080"), Color("8a7a5a"), Color("6a5a80"), Color("5a7a6a")][i]
		k.box(at + Vector3(0, 0.35, 0), Vector3(1.1, 0.7, 0.8), ink, 9).gable(at + Vector3(0, 0.7, 0), Vector3(1.3, 0.42, 1.0), Color("5a3a4a"), 3, ink)
		for x: float in [-0.28, 0.28]: k.box(at + Vector3(x, 0.38, 0.41), Vector3(0.22, 0.24, 0.02), Color("ffd080"), 0, 1.0 if (i + int(x > 0.0)) % 3 else 0.05)
	for i in 3: # and the wires, going off to the next one
		var x := -3.0 + i * 3.1
		k.bar(Vector3(x, low, -2.6), Vector3(x, low + 2.5, -2.6), 0.045, Color("4a3438"), 0, 0, 7).box(Vector3(x, low + 2.3, -2.6), Vector3(0.7, 0.06, 0.06), Color("4a3438"))
		for q: float in [-0.3, 0.3]:
			var was := Vector3(x + q, low + 2.34, -2.6)
			for j in 8:
				var u := (j + 1) / 8.0
				var to := Vector3(x + q + 3.1 * u, low + 2.34 - sin(u * PI) * 0.3, -2.6)
				k.bar(was, to, 0.01, Color("1c1828"), 0, 0, 4)
				was = to
	for i in 9: k.at(Vector3(-3.6 + i * 0.95, low, -1.6 - (i % 3) * 0.6), Vector3(0, i * 60, 0)); Props.build("tuft", k, {})
	k.at()
	var x := -138.0 * CORNER # and there it is
	k.cyl(Vector3(x, low, -0.35), 0.3, 0.24, 0.14, Color("5a5668"), 0, 0, 14).cyl(Vector3(x, low + 0.1, -0.35), 0.085, 0.085, 1.0, Color("4a4658"), 0, 0, 10)
	var top := real.on_wall(Vector2(0, -170), 0.0).y
	var bottom := real.on_wall(Vector2(0, 172), 0.0).y
	k.soft(Vector3(x, (top + bottom) / 2, -0.18), Vector3(1.22, top - bottom, 0.36), 0.12, Color("3a3646"), 0, 0, 6, 14).soft(Vector3(x, (top + bottom) / 2, -0.24), Vector3(1.32, top - bottom + 0.1, 0.24), 0.1, Color("e0b040"), 0, 0, 6, 14).ball(Vector3(x, top + 0.08, -0.2), Vector3(0.14, 0.12, 0.14), Color("e0b040"))
	for i in 3:
		var c := real.on_wall(Vector2(-138, 108 + i * 112 - 218), 0.0)
		k.at(c + Vector3(0, 0, 0.0), Vector3(90, 0, 0)).cyl(Vector3.ZERO, 0.47, 0.47, 0.03, Color("1c1826"), 0, 0, 26).at()
		for j in 12: # a hood over each of them
			var a := PI * (0.02 + 0.08 * j)
			var b := a + PI * 0.08
			k.quad(c + Vector3(cos(b) * 0.47, sin(b) * 0.47, 0), c + Vector3(cos(b) * 0.47, sin(b) * 0.47, 0.34), c + Vector3(cos(a) * 0.47, sin(a) * 0.47, 0.34), c + Vector3(cos(a) * 0.47, sin(a) * 0.47, 0), Color("2a2634")).quad(c + Vector3(cos(a) * 0.5, sin(a) * 0.5, 0), c + Vector3(cos(a) * 0.5, sin(a) * 0.5, 0.34), c + Vector3(cos(b) * 0.5, sin(b) * 0.5, 0.34), c + Vector3(cos(b) * 0.5, sin(b) * 0.5, 0), Color("4a4458"))
		var lens := MeshInstance3D.new()
		lens.material_override = Kit.solid
		real.root.add_child(lens)
		lens.position = c + Vector3(0, 0, 0.05)
		real.parts["lens%d" % i] = lens
		var l := Kit.lamp(c + Vector3(0, 0, 0.8), Color.WHITE, 0.0, 4.5)
		real.root.add_child(l)
		real.parts["light%d" % i] = l
	real.add(k)


# ---------------------------------------------------------------- a full house (small3.gd, Hush)

const SEATS := 0.0046
const BACK := 0.45 # how far off the table they sit, or their hands come out through the front of it

static func house(m: Small3.Hush, r: Rect2) -> void:
	var up: bool = m.o.get("who", "guest") == "balloon"
	var real := Real.of(m, 9.0, SEATS, _house.bind(up))
	var mid := r.get_center()
	for i in Small3.Hush.N:
		var k: float = smoothstep(0.0, 1.0, m.lean[i])
		var hop := absf(sin(m.t * 13.0 + i)) * 16.0 * minf(1.0, m.laugh)
		var from := Vector2((i - 3) * 116.0, 100.0 + 12.0 * (i % 2))
		var at := from + Vector2((3 - i) * 15.0 * k, -34.0 * k - hop + sin(m.t * 1.7 + i) * 3.0)
		var z := 0.0 if i % 2 == 0 else 0.35
		var n: Node3D = real.parts["one%d" % i]
		if up:
			n.position = real.on_wall(at, z + k * 0.25)
			n.scale = Vector3.ONE * (1.0 + k * 0.2)
			n.rotation.z = -(3 - i) * 0.05 * k
			for q in 3: n.get_child(q + 1).visible = q == (2 if m.laugh > 0.0 else 1 if k > 0.5 else 0)
			var knot := n.position + Vector3(0, -0.21 * n.scale.y, 0)
			RealSets2.between(real.parts["string%d" % i], knot, real.on_wall(from + Vector2(-3, 92), z))
			continue
		var p := n as Person
		p.position = real.on_wall(at, z + k * 0.3 - BACK) - Vector3(0, 1.1 * p.tall, 0)
		p.rotation.x = k * 0.24
		p.rotation.z = (i - 3) * 0.035 * k
		p.talking = 1.0 if m.laugh > 0.0 else 0.0
		for e: Node3D in p._eyes: e.scale = Vector3.ONE * (1.0 + k * 0.9) if m.laugh <= 0.0 else Vector3(1.3, 0.25, 1)
		if k > 0.5 and m.laugh <= 0.0: p._mouth.scale = Vector3(0.45, 2.6, 1)
		else: p._mouth.scale.x = 1.0
	real.put(r, mid)


static func _house(real: Real, up: bool) -> void:
	real.sun.rotation_degrees = Vector3(-40, 28, 0)
	real.sun.light_energy = 0.7
	real.parts.env.ambient_light_color = Color("b090a8")
	real.parts.env.ambient_light_energy = 0.68
	real.root.add_child(Kit.lamp(Vector3(0, 0.6, 1.2), Color("ffcf98"), 1.1, 3.4))
	var k := Kit.Mesher.new().box(Vector3(0, 0, -1.6), Vector3(6, 4, 0.05), Color("5a3458"), 9)
	for i in 11: k.box(Vector3(-2.1 + i * 0.42, 0.1, -1.56), Vector3(0.2, 3.0, 0.02), Color("6c4066"))
	for q: float in [-1.0, 1.0]: # a lamp on the wall, and a picture
		var at := Vector3(q * 1.62, 0.02, -1.5)
		k.bar(at, at + Vector3(0, 0, 0.12), 0.02, Color("d8a850")).cyl(at + Vector3(0, 0, 0.12), 0.12, 0.07, 0.16, Color("ffe0a0"), 0, 1.0, 14)
		real.root.add_child(Kit.lamp(at + Vector3(0, 0.1, 0.4), Color("ffc880"), 0.7, 1.6))
	for i in 16: # curtains, or something like them
		var x := -2.2 + i * 0.29
		k.cyl(Vector3(x, 0.70 - 0.07 * absf(sin(i * 0.9)), -1.2 + (i % 2) * 0.05), 0.17, 0.15, 0.8, Color("b8404e") if i % 2 else Color("9a3040"), 0, 0, 10)
	k.box(Vector3(0, -1.5, 0), Vector3(6, 0.1, 4), Color("6a3040"), 4)
	real.add(k)
	var f := Kit.Mesher.new() # along the front, with a cup each
	var top := real.on_wall(Vector2(0, 170), 0.75).y
	f.box(Vector3(0, top - 0.3, 0.75), Vector3(5, 0.6, 0.06), Color("6a3c3a"), 1).box(Vector3(0, top, 0.72), Vector3(5, 0.05, 0.22), Color("b0785a"))
	if not up: for i in 7:
		var x := (i - 3) * 116.0 * SEATS + 0.15
		f.cyl(Vector3(x, top + 0.025, 0.72), 0.06, 0.07, 0.008, Color("f4ece0"), 0, 0, 12).cyl(Vector3(x, top + 0.033, 0.72), 0.032, 0.045, 0.07, [Color("e8c8a0"), Color("a0c8d8"), Color("e8a0b0")][i % 3], 0, 0, 12)
	real.add(f)
	for i in Small3.Hush.N:
		var col := Color.from_hsv(fposmod(0.02 + i * 0.143, 1.0), 0.5, 0.86)
		if up:
			var n := Node3D.new()
			real.root.add_child(n)
			real.parts["one%d" % i] = n
			n.add_child(Kit.show(Kit.Mesher.new().ball(Vector3.ZERO, Vector3(0.18, 0.21, 0.18), col, 0, 0.12, 14, 22).ball(Vector3(-0.07, 0.1, 0.13), Vector3(0.035, 0.045, 0.02), Color.WHITE, 0, 0.5, 6, 8).cyl(Vector3(0, -0.24, 0), 0.03, 0.012, 0.04, col.darkened(0.25), 0, 0, 8).done()))
			for q in 3: # listening, leaning in, and laughing
				var g := Kit.Mesher.new()
				for x: float in [-0.065, 0.065]:
					if q == 2: for j in 4: g.bar(Vector3(x + cos(PI * (0.1 + 0.2 * j)) * 0.032, 0.01 + sin(PI * (0.1 + 0.2 * j)) * 0.032, 0.172), Vector3(x + cos(PI * (0.3 + 0.2 * j)) * 0.032, 0.01 + sin(PI * (0.3 + 0.2 * j)) * 0.032, 0.172), 0.008, Color("241828"), 0, 0, 5)
					else: g.ball(Vector3(x, 0.015, 0.155), Vector3(0.024, 0.026, 0.02) * (1.0 + q * 0.75), Color.WHITE, 0, 0.3, 7, 10).ball(Vector3(x * 0.95, 0.02 + q * 0.012, 0.176 + q * 0.012), Vector3(0.013, 0.014, 0.008) * (1.0 + q * 0.4), Color("241828"), 0, 0, 6, 8)
				if q == 0: g.box(Vector3(0, -0.075, 0.17), Vector3(0.06, 0.012, 0.01), Color("5a2030"))
				else: g.ball(Vector3(0, -0.085, 0.155), Vector3(0.024, 0.024, 0.02) if q == 1 else Vector3(0.055, 0.04, 0.025), Color("5a2030"), 0, 0, 7, 10)
				n.add_child(Kit.show(g.done()))
			real.parts["string%d" % i] = RealSets2._rope(real, 0.006, Color("f0e8e0"), 0.1)
			continue
		var l := {"skin": ["ecc0a4", "b87850", "8a5638", "f4d0b8", "d8a078", "704a34", "e4b490"][i], "hair": ["c0bab4", "2a1c1c", "20161a", "c87838", "5a3a28", "38302e", "e8dcc8"][i], "hair_style": ["bun", "short", "afro", "long", "short", "spike", "curlers"][i], "top": col.darkened(0.12).to_html(false), "legs": "4a4458", "shoes": "2a2030"}
		if i % 3 == 1: l["glasses"] = "2a2030"
		var p := Person.make("Somebody", l)
		real.root.add_child(p)
		p.turn(0.0, true)
		p.pose = "sit"
		real.parts["one%d" % i] = p
		real.prop("chair", Vector3((i - 3) * 116.0 * SEATS, real.on_wall(Vector2(0, 100.0 + 12.0 * (i % 2)), -BACK).y - 1.1, (0.35 if i % 2 else 0.0) - 0.05 - BACK), 0)


# ---------------------------------------------------------------- horns, in the fog (small3.gd, Horn)

const HARBOR := 0.01

static func harbor(m: Small3.Horn, r: Rect2) -> void:
	var real := Real.of(m, 14.0, HARBOR, _harbor)
	var mid := r.get_center()
	var loud := m.playing >= 0 or m.bye > 0.0 and int(m.t * 8.0) % 2 == 0
	var kind := m.n % 4
	for i in 4:
		var h: Node3D = real.parts["horn%d" % i]
		h.visible = i == kind
		if h.visible: _toot(h, loud, m.t)
	_toot(real.parts.mine, m.held >= 0.0, m.t)
	for i in 3: real.parts["shine%d" % i].position.x = sin(m.t * (0.3 + i * 0.1) + i * 2.0) * 0.5
	for i in 7: real.parts["fog%d" % i].position.x = fposmod(i * 1.71 + m.t * (0.07 + i * 0.01), 12.0) - 6.0
	real.parts.boat.position.y = real.parts.boat.get_meta("y") + sin(m.t * 1.1) * 0.04
	real.parts.boat.rotation.z = sin(m.t * 0.8) * 0.03
	real.put(r, mid)


static func _toot(h: Node3D, on: bool, t: float) -> void:
	h.rotation = Vector3(0, -0.35, 0) + (Vector3(sin(t * 61.0), cos(t * 57.0), sin(t * 49.0)) * 0.025 if on else Vector3.ZERO)
	h.get_child(1).visible = on


static func _horn(real: Real, name_: String, at: Vector2, k: float, c: Color) -> void:
	var foot := real.on_wall(Vector2(0, 366 - 218), 0.0).y
	var h := Node3D.new()
	real.root.add_child(h)
	real.parts[name_] = h
	h.position = real.on_wall(at + Vector2(0, -4), 0.0)
	var q := Kit.Mesher.new()
	q.bar(Vector3(-0.55, 0, 0) * k, Vector3(0.08, 0, 0) * k, 0.11 * k, c, 0, 0, 16, 0.15 * k).bar(Vector3(0.08, 0, 0) * k, Vector3(0.36, 0, 0) * k, 0.15 * k, c, 0, 0, 18, 0.27 * k).bar(Vector3(0.36, 0, 0) * k, Vector3(0.54, 0, 0) * k, 0.27 * k, c, 0, 0, 20, 0.46 * k)
	q.bar(Vector3(0.53, 0, 0) * k, Vector3(0.57, 0, 0) * k, 0.48 * k, c.lightened(0.35), 0, 0, 22).bar(Vector3(0.55, 0, 0) * k, Vector3(0.575, 0, 0) * k, 0.4 * k, Color("1c1420"), 0, 0, 22)
	q.bar(Vector3(-0.62, 0, 0) * k, Vector3(-0.53, 0, 0) * k, 0.15 * k, c.lightened(0.25), 0, 0, 14)
	for x: float in [-0.3, 0.08]: q.bar(Vector3(x, 0, 0) * k, Vector3(x + 0.05, 0, 0) * k, 0.175 * k, c.lightened(0.3), 0, 0, 16)
	h.add_child(Kit.show(q.done()))
	h.add_child(Kit.show(Kit.Mesher.new().bar(Vector3(0.57, 0, 0) * k, Vector3(0.585, 0, 0) * k, 0.39 * k, Color("ffe0a0"), 0, 1.0, 22).done()))
	var s := Kit.Mesher.new().box(Vector3(0, -0.24 * k, 0), Vector3(0.7 * k, 0.1, 0.4 * k), Color("4a566e")) # on something to stand it on
	h.add_child(Kit.show(s.box(Vector3(0, -0.12 * k, 0), Vector3(0.12, 0.2 * k, 0.2 * k), Color("5a6680")).done()))
	h.add_child(Kit.show(Kit.Mesher.new().box(Vector3(0, (foot - h.position.y - 0.24 * k) / 2, 0), Vector3(0.2, h.position.y - foot - 0.24 * k, 0.2), Color("4a566e")).done()))


static func _harbor(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-42, 50, 0)
	real.sun.light_color = Color("f0f0e8")
	real.sun.light_energy = 0.7
	real.parts.env.ambient_light_color = Color("a0b0c8")
	real.parts.env.ambient_light_energy = 0.8
	RealSets2._backdrop(real, Vector2(876, 436), Color("4a6078"), Color("b8c4cc"), -12.0, 0.7)
	var deck := real.on_wall(Vector2(0, 148), 0.0).y
	var sea := deck - 0.55
	var w := Kit.Mesher.new()
	for i in 14: w.box(Vector3(0, sea - 0.05, 4.0 - i * 1.0), Vector3(14, 0.1, 1.0), Color("34586a").lerp(Color("a0b4bc"), pow(i / 13.0, 1.2)), 0, 0.1)
	real.add(w).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for g in 3:
		var s := Kit.Mesher.new()
		for i in 34: s.box(Vector3(fposmod(sin(i * 12.99 + g) * 437.0, 11.0) - 5.5, sea + 0.01, fposmod(sin(i * 78.2 + g) * 437.0, 11.0) - 8.0), Vector3(0.18 + (i % 4) * 0.1, 0.01, 0.035), Color("e0ecf0"), 0, 0.2)
		real.add(s, "shine%d" % g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var far := Kit.Mesher.new() # a headland, and a light on the end of it
	for i in 6: far.ball(Vector3(-5.2 + i * 0.75, sea, -9.0), Vector3(0.9, 0.75 - i * 0.09, 0.5), Color("8098a4"), 0, 0.1, 7, 12)
	far.cyl(Vector3(-1.2, sea, -8.8), 0.17, 0.12, 1.15, Color("dce4e8"), 0, 0.15, 12).cyl(Vector3(-1.21, sea + 0.4, -8.8), 0.158, 0.14, 0.25, Color("c87878"), 0, 0.1, 12).cyl(Vector3(-1.2, sea + 1.15, -8.8), 0.11, 0.11, 0.18, Color("fff0b0"), 0, 1.2, 10).cyl(Vector3(-1.2, sea + 1.33, -8.8), 0.16, 0.02, 0.14, Color("c87878"), 0, 0.1, 10)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new()
	for q: Array in [[-6.0, -1.08], [1.62, 6.0]]: # a jetty each
		var x0: float = q[0]
		var x1: float = q[1]
		for i in int((x1 - x0) / 0.3): k.box(Vector3(x0 + (i + 0.5) * 0.3, deck - 0.05, 0.1), Vector3(0.285, 0.1, 1.7), Color("8a6a50").darkened(0.08 * (i % 3)), 1)
		k.box(Vector3((x0 + x1) / 2, deck - 0.16, 0.9), Vector3(x1 - x0, 0.14, 0.08), Color("5a4236"))
		for i in 5:
			var x := (x1 - 0.12 - i * 1.0) if x0 < 0.0 else x0 + 0.12 + i * 1.0
			for z: float in [-0.66, 0.92]: k.cyl(Vector3(x, sea - 0.4, z), 0.085, 0.085, 1.1 if z > 0.0 else 1.35, Color("5e463a"), 0, 0, 9).cyl(Vector3(x, sea - 0.05, z), 0.092, 0.092, 0.14, Color("4a6a50"), 0, 0, 9)
	for i in 3: k.cyl(Vector3(-3.7 + i * 0.1, deck + i * 0.05, 0.4), 0.24 - i * 0.03, 0.24 - i * 0.03, 0.05, Color("d8c090"), 0, 0, 16)
	k.box(Vector3(3.75, deck + 0.17, 0.35), Vector3(0.5, 0.34, 0.4), Color("a87848"), 1).box(Vector3(3.8, deck + 0.42, 0.3), Vector3(0.36, 0.18, 0.3), Color("6a8a98"), 1)
	real.add(k)
	for i in 4: _horn(real, "horn%d" % i, Vector2(180 - 438, 230 - 218), [1.2, 1.0, 0.72, 0.95][i], Color(["b0503a", "d8a03a", "7a8ab0", "e8dcc8"][i]))
	_horn(real, "mine", Vector2(690 - 438, 232 - 218), 0.9, Color("4ab8a8"))
	var b := Kit.Mesher.new() # and somebody out there, who'd like to know where everything is
	b.soft(Vector3(0, 0.0, 0), Vector3(1.3, 0.34, 0.5), 0.14, Color("c85a4a")).box(Vector3(0, 0.13, 0), Vector3(1.24, 0.05, 0.46), Color("f4ecdc")).box(Vector3(-0.12, 0.32, 0), Vector3(0.5, 0.34, 0.34), Color("f4ecdc")).box(Vector3(-0.12, 0.36, 0.175), Vector3(0.34, 0.14, 0.01), Color("ffd890"), 0, 1.0).box(Vector3(-0.12, 0.51, 0), Vector3(0.58, 0.05, 0.42), Color("4a6a80")).cyl(Vector3(-0.22, 0.53, 0), 0.07, 0.07, 0.24, Color("c85a4a"), 0, 0, 10)
	var boat := real.add(b, "boat")
	boat.position = Vector3(0.45, sea + 0.08, -3.4)
	boat.set_meta("y", boat.position.y)
	for i in 7: # all a bit soft at the edges
		var f := Kit.Mesher.new()
		for j in 6: f.ball(Vector3((j - 2.5) * 0.36, sin(j * 2.0 + i) * 0.05, 0), Vector3(0.42, 0.15 + 0.05 * sin(j * 1.7), 0.2), Color("d4dee4"), 0, 0.12, 6, 12)
		var n := real.add(f, "fog%d" % i)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position = Vector3(0, sea + 0.05, -7.5 + i * 0.75)


# ---------------------------------------------------------------- whoever's singing (small.gd, Choir)

const BANDSTAND := 0.0098

static func singers(m: Small.Choir, c: Vector2, far: Vector2) -> void:
	var names: Array = m.o.get("who", ["", "", "", ""])
	var real := Real.of(m, 42.0, BANDSTAND, _bandstand.bind(names, far))
	for i in 4:
		var on := m.glow if m.lit == i else 0.0
		real.parts["light%d" % i].light_energy = 0.25 + on * 3.2
		real.parts["ring%d" % i].mesh = real.parts["hot%d_%d" % [i, 1 if on > 0.12 else 0]]
		var n: Node3D = real.parts["one%d" % i]
		var home: Vector3 = n.get_meta("home")
		n.position = home + Vector3(0, absf(sin(on * PI)) * 0.14, 0)
		if n is Person:
			n.talking = 1.0 if on > 0.2 else 0.0
			n.pose = "cheer" if on > 0.45 else "stand"
		else: n.scale = n.get_meta("big") * (1.0 + on * 0.1)
	real.fill(c)


static func _bandstand(real: Real, names: Array, far: Vector2) -> void:
	real.sun.rotation_degrees = Vector3(-46, 36, 0)
	real.sun.light_color = Color("c0c8ff")
	real.sun.light_energy = 0.55
	real.parts.env.ambient_light_color = Color("8088c0")
	real.parts.env.ambient_light_energy = 0.55
	real.parts.env.background_color = Color("10142a")
	var town := names.any(func(q: String) -> bool: return Figures._body(q))
	if not town:
		real.sun.light_color = Color("fff0d8")
		real.sun.light_energy = 0.75
	var k := Kit.Mesher.new().box(Vector3(0, -0.45, 0), Vector3(30, 0.2, 26), Color("2e4a48") if town else Color("4c6456"), 6)
	var rx := far.x * BANDSTAND
	var rz := far.y * BANDSTAND / real.sn
	if town: # a stand in the park, with the lamps lit
		k.at(Vector3.ZERO, Vector3.ZERO, Vector3((rx + 1.75) / 5.0, 1, (rz + 1.7) / 5.0)).cyl(Vector3(0, -0.36, 0), 5.0, 5.0, 0.34, Color("7a4a4a"), 0, 0, 8).cyl(Vector3(0, -0.03, 0), 5.06, 5.06, 0.05, Color("d8b080"), 0, 0, 8).cyl(Vector3(0, 0.0, 0), 4.85, 4.85, 0.03, Color("8a5c48"), 1, 0, 8).at()
		for i in 8:
			var a := (i + 0.5) * TAU / 8.0
			var at := Vector3(cos(a) * (rx + 1.45), 0, sin(a) * (rz + 1.4))
			k.cyl(at, 0.07, 0.06, 0.85, Color("d8b080"), 0, 0, 8).ball(at + Vector3(0, 0.98, 0), Vector3.ONE * 0.16, Color("ffe0a0"), 0, 1.2, 7, 12)
			var b := (i + 1.5) * TAU / 8.0
			if i != 1: k.bar(at + Vector3(0, 0.62, 0), Vector3(cos(b) * (rx + 1.45), 0.62, sin(b) * (rz + 1.4)), 0.035, Color("d8b080"), 0, 0, 6)
		for i in 26:
			var a := i * 2.399
			var out := 1.35 + fmod(i * 0.37, 0.8)
			var at := Vector3(cos(a) * (rx + 1.6) * out, -0.35, sin(a) * (rz + 1.6) * out)
			k.cyl(at, 0.1, 0.08, 0.6, Color("4a3428"), 0, 0, 7)
			for j in 3: k.ball(at + Vector3(sin(j * 2.1) * 0.3, 0.95 + j * 0.25, cos(j * 2.1) * 0.3), Vector3.ONE * (0.55 - j * 0.08), Color("2a5048").lightened(0.05 * j), 0, 0, 6, 10)
	else: # a valley, with a river in it and some pines
		for i in 22: k.box(Vector3(-8.8 + i * 0.8, -0.33, sin(i * 0.5) * 0.9), Vector3(0.95, 0.04, 0.7), Color("6a90c0"), 0, 0.15)
		for i in 70:
			var at := Vector3(fposmod(sin(i * 12.99) * 437.0, 18.0) - 9.0, -0.35, fposmod(sin(i * 78.2) * 437.0, 13.0) - 6.5)
			if absf(at.z - sin((at.x + 8.8) / 1.6) * 0.9) < 0.9 or absf(at.x) < 2.6 and absf(at.z) < 1.2: continue
			for j in 3: k.cyl(at + Vector3(0, 0.1 + j * 0.2, 0), 0.26 - j * 0.06, 0.03, 0.32, Color("2c4a4c").lightened(0.05 * j), 0, 0, 7)
	real.add(k)
	for i in 4:
		var spot := real.at(Small.WAYS[i][1] * far + Vector2(0, 58), 0.03)
		var hot := Color.from_hsv([0.12, 0.5, 0.75, 0.94][i], 0.45, 0.9)
		for q in 2: real.parts["hot%d_%d" % [i, q]] = Kit.Mesher.new().cyl(Vector3.ZERO, 0.92, 0.92, 0.03, hot.darkened(0.55 * (1 - q)), 0, 0.15 + q * 0.7, 28).cyl(Vector3(0, 0.015, 0), 0.8, 0.8, 0.02, Color("4a3448") if town else Color("4a4a70"), 0, q * 0.12, 28).done()
		var ring := Kit.show(real.parts["hot%d_0" % i])
		real.root.add_child(ring)
		ring.position = spot if town else spot - Vector3(0, 0.33, 0)
		real.parts["ring%d" % i] = ring
		var l := Kit.lamp(spot + Vector3(0, 1.5, 1.2), hot, 0.25, 3.4)
		real.root.add_child(l)
		real.parts["light%d" % i] = l
		var who: String = names[i]
		var n: Node3D = real.who(who, spot, 0)
		if n == null:
			var thing: Array = Cast.THINGS.get(who, ["d_singer", 1.0, 1.0, {"n": i}])
			n = real.prop(thing[0], spot, 0, thing[3] if thing.size() > 3 else {})
			var box: AABB = (n as MeshInstance3D).get_aabb()
			n.scale = Vector3.ONE * minf(1.75 / maxf(box.size.y, 0.1), 2.1 / maxf(box.size.x, 0.1))
			for q in n.get_children(): if q is Light3D: q.visible = false
			n.position = spot - Vector3(0, box.position.y * n.scale.y + (0.0 if town else 0.33), 0)
			n.set_meta("big", n.scale)
		n.set_meta("home", n.position)
		real.parts["one%d" % i] = n


# ---------------------------------------------------------------- off the board (works.gd, Dive)

const POOL := 0.0195

static func pool(m: Works.Dive, r: Rect2) -> void:
	var real := Real.of(m, 12.0, POOL, _pool)
	var mid := r.get_center()
	var y0 := 135.0 * (1.0 - exp(-m.y / 135.0)) if m.y > 0.0 else m.y # a big jump goes a long way up, and you've still got to see it
	var bend := sin(m.beat * 3.4) * 16.0 if m.part == 0 else sin(m.beat * 20.0) * 8.0 * maxf(0.0, 1.0 - y0 / 300.0) if m.part == 1 else 0.0
	real.parts.board.rotation.z = -atan2(bend, 240.0)
	var at := Vector2(286 + (0.0 if m.part == 0 else minf((330.0 + 270.0 * m.high - m.vy) * 0.28, 300.0)), 178 + (bend if m.part == 0 else -y0)) - Vector2(440, 270)
	var it: Node3D = real.parts.it
	it.visible = m.part < 2
	it.position = real.on_wall(at, 0.0)
	it.rotation.z = -m.spin
	var you: Person = real.parts.you
	you.pose = "cower" if m.tuck and m.part == 1 else "aloft"
	you.position = Vector3(0, -0.62 if m.tuck and m.part == 1 else -0.86, 0)
	for i in 26:
		var d: Node3D = real.parts["drop%d" % i]
		d.visible = m.part == 2 and m.wet < 2.0
		if not d.visible: continue
		var a := -PI * (0.1 + 0.8 * i / 25.0)
		var out := m.wet * (280.0 + i * 37 % 160)
		var p := Vector2(at.x, 130) + Vector2(cos(a), sin(a)) * out + Vector2(0, m.wet * m.wet * 330.0)
		d.position = real.on_wall(p, sin(i * 2.0) * 0.5)
		d.visible = p.y < 150.0
		d.scale = Vector3.ONE * maxf(0.2, 1.1 - m.wet * 0.5)
	var ring: Node3D = real.parts.ring
	ring.visible = m.part == 2
	ring.position = Vector3(at.x * POOL, real.parts.sea + 0.03, 0)
	ring.scale = Vector3(1, 1, 1) * (0.3 + m.wet * 1.8)
	for i in 3:
		real.parts["shine%d" % i].position.x = sin(m.t * (0.5 + i * 0.2) + i * 2.0) * 0.4
		var j: Person = real.parts["judge%d" % i]
		var up := m.part == 2 and m.wet >= 0.5 + i * 0.35
		j.pose = "hold" if up else "stand"
		j.talking = 1.0 if up and m.wet < 0.9 + i * 0.35 else 0.0
	real.put(r, mid)


static func _pool(real: Real) -> void:
	real.sun.rotation_degrees = Vector3(-34, 40, 0)
	real.sun.light_color = Color("ffd8b0")
	real.sun.light_energy = 1.05
	real.parts.env.ambient_light_color = Color("98a0c8")
	real.parts.env.ambient_light_energy = 0.75
	RealSets2._backdrop(real, Vector2(880, 540), Color("24427a"), Color("f0a080"), -34.0, 0.75)
	var sea := real.on_wall(Vector2(0, 130), 0.0).y
	real.parts["sea"] = sea
	var far := Kit.Mesher.new()
	var up := real.on_wall(Vector2(0, -16), -20.0).y - 0.3
	for i in 6: # tables, and nobody sitting at them
		var x: float = [-7.6, -5.0, 1.2, 3.8, 6.6, 9.0][i]
		var tall: float = [2.2, 1.5, 2.9, 3.6, 2.4, 3.0][i]
		far.cyl(Vector3(x, up, -20.0 - i * 0.2), 1.9, 1.3, tall, Color("9a5a5a").lightened(0.05 * (i % 2)), 0, 0.08, 9).cyl(Vector3(x, up + tall * 0.62, -20.0 - i * 0.2), 1.56, 1.46, tall * 0.13, Color("c08068"), 0, 0.08, 9)
	real.add(far).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var k := Kit.Mesher.new().box(Vector3(0, sea - 0.02, -10.0), Vector3(30, 0.1, 9.0), Color("b08a60"), 6)
	k.box(Vector3(0, sea + 0.06, -4.7), Vector3(30, 0.16, 3.4), Color("d8c8b0"), 9).box(Vector3(0, sea + 0.1, -2.98), Vector3(30, 0.12, 0.14), Color("5ab0b8"))
	k.box(Vector3(0, sea - 0.05, 7.0), Vector3(30, 0.1, 20.0), Color("38a8bc"), 0, 0.22)
	for i in 12: k.box(Vector3(0, sea + 0.004, -2.2 + i * 1.5), Vector3(30, 0.01, 0.07), Color("58c4d0"), 0, 0.25)
	for i in 16: k.bar(Vector3(-9.0 + i * 1.2, sea + 0.1, -7.2), Vector3(-9.0 + i * 1.2, sea + 1.0, -7.2), 0.04, Color("f0e8dc")) # a fence, and what's over it
	for y: float in [0.45, 0.95]: k.bar(Vector3(-9.6, sea + y, -7.2), Vector3(9.6, sea + y, -7.2), 0.03, Color("f0e8dc"))
	for i in 7: # cactus
		var at := Vector3(-8.6 + i * 2.8 + sin(i * 3.0) * 0.6, sea, -10.0 - (i % 3))
		var c := Color("4a8a64").darkened(0.06 * (i % 3))
		k.cyl(at, 0.2, 0.18, 1.7, c, 0, 0, 10).ball(at + Vector3(0, 1.7, 0), Vector3(0.18, 0.16, 0.18), c)
		for q: float in [-1.0, 1.0]: k.bar(at + Vector3(0, 0.7 + q * 0.12, 0), at + Vector3(q * 0.45, 0.75 + q * 0.12, 0), 0.1, c).bar(at + Vector3(q * 0.45, 0.72 + q * 0.12, 0), at + Vector3(q * 0.45, 1.3 + q * 0.12, 0), 0.11, c).ball(at + Vector3(q * 0.45, 1.3 + q * 0.12, 0), Vector3.ONE * 0.11, c)
	for i in 4: # umbrellas
		var at := Vector3(-3.2 + i * 3.5 - 0.6, sea + 0.14, -5.6)
		k.cyl(at, 0.04, 0.04, 1.9, Color("f0e8dc"), 0, 0, 7).cyl(at + Vector3(0, 1.75, 0), 0.95, 0.05, 0.42, [Color("e8606a"), Color("f0c050"), Color("5ab0b8"), Color("e88a5a")][i], 0, 0, 10).cyl(at + Vector3(0, 1.74, 0), 0.97, 0.97, 0.04, Color("fff4e4"), 0, 0, 10)
	var top := real.on_wall(Vector2(0, 218 - 270), 0.0).y # the tower
	var x := (73.0 - 440.0) * POOL
	for z: float in [-0.35, 0.35]: k.bar(Vector3(x - 0.45, sea - 0.3, z), Vector3(x - 0.45, top + 1.0, z), 0.055, Color("c8d0d8"), 0, 0, 8).bar(Vector3(x + 0.3, sea - 0.3, z), Vector3(x + 0.3, top - 0.1, z), 0.075, Color("c8d0d8"), 0, 0, 8).bar(Vector3(x - 0.45, top + 0.95, z), Vector3(x + 0.6, top + 0.95, z), 0.04, Color("c8d0d8"), 0, 0, 7).bar(Vector3(x + 0.6, top + 0.95, z), Vector3(x + 0.6, top, z), 0.04, Color("c8d0d8"), 0, 0, 7)
	for i in 9: k.bar(Vector3(x - 0.45, sea + 0.2 + i * 0.4, -0.35), Vector3(x - 0.45, sea + 0.2 + i * 0.4, 0.35), 0.035, Color("e8ecf0"), 0, 0, 6)
	k.box(Vector3(x - 0.1, top - 0.06, 0), Vector3(1.1, 0.1, 0.9), Color("e8e0d0"))
	real.add(k)
	for g in 3:
		var s := Kit.Mesher.new()
		for i in 50: s.box(Vector3(fposmod(sin(i * 12.99 + g) * 437.0, 19.0) - 9.5, sea + 0.012, fposmod(sin(i * 78.2 + g) * 437.0, 15.0) - 2.7), Vector3(0.3 + (i % 4) * 0.18, 0.012, 0.06), Color("d0f8ff"), 0, 0.5)
		real.add(s, "shine%d" % g).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	real.add(Kit.Mesher.new().soft(Vector3(2.35, 0, 0), Vector3(4.9, 0.12, 0.66), 0.04, Color("3aa8a0")).box(Vector3(4.4, 0.065, 0), Vector3(0.7, 0.01, 0.6), Color("f0ece0")), "board").position = Vector3((60.0 - 440.0) * POOL, top + 0.1, 0)
	var it := Node3D.new()
	real.root.add_child(it)
	real.parts["it"] = it
	var you := real.who("You", Vector3.ZERO, 70, "aloft")
	you.reparent(it, false)
	real.parts["you"] = you
	var ring := Kit.Mesher.new()
	for i in 30: ring.bar(Vector3(cos(i * TAU / 30), 0, sin(i * TAU / 30)), Vector3(cos((i + 1) * TAU / 30), 0, sin((i + 1) * TAU / 30)), 0.04, Color("e0fcff"), 0, 0.5, 5)
	real.add(ring, "ring")
	var drop := Kit.Mesher.new().ball(Vector3.ZERO, Vector3.ONE * 0.19, Color("c8f4ff"), 0, 0.5, 6, 9).done()
	for i in 26:
		var d := Kit.show(drop)
		real.root.add_child(d)
		real.parts["drop%d" % i] = d
	for i in 3: # and three people who know about it
		var spot := Vector3((170 + i * 270 - 440) * POOL, sea + 0.14, -4.6)
		real.parts["judge%d" % i] = real.who(Works.Dive.WHO[i], spot, 0)
