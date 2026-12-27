class_name RealBed
## The room the bed's in, for beds.gd and small.gd. Everything's where the page says it is: the blanket goes from 250 dots left of the
## middle to 250 right, and from 56 above to 194 below.

const DOT := 0.0049
const NX := 44
const NY := 26
const FLOOR := -0.66 # the top of the mattress is nought
const WALLS := ["c8a0a0", "a0b0c8", "b8b890", "c0a8cc", "9ab8ac"]
const RUGS := [["3a6a68", "d8a860"], ["7a2f3a", "e0b888"], ["3a4a7a", "e8c8a0"], ["6a4a72", "e0c070"]]


## `lift` is how far any part of the blanket's been moved, in dots, and `mess` from 1 to 0 is how rumpled it is. `out` is how much of it's there.
static func paint(m: Mini, c: Vector2, mess: float, lift: Callable, out := 1.0) -> Real:
	var r := Real.of(m, 49.0, DOT, _build.bind(m))
	_blanket(r, m, mess, lift, out)
	if m.ended and r.parts.has("me"): r.parts.me.pose = "cheer"
	r.fill(c)
	Real.shade(m, true, 210.0)
	Real.shade(m, false, 200.0, 0.92)
	return r


static func _build(r: Real, m: Mini) -> void:
	var n := absi(hash(m.o.get("key", ""))) if m.o.get("key", "") != "" else 0
	var way: String = m.o.get("way", "corners")
	var k := Kit.Mesher.new()
	var y := FLOOR
	var back := -1.95
	k.box(Vector3(0, y - 0.05, 2), Vector3(16, 0.1, 8.2), Color("8a6a5a"), 1)
	k.box(Vector3(0, y + 1.5, back - 0.05), Vector3(16, 3.0, 0.1), Color(WALLS[n % WALLS.size()]), 8).box(Vector3(0, y + 0.1, back + 0.02), Vector3(16, 0.2, 0.05), Color("5a3a2c"), 1)
	var rug: Array = RUGS[n % RUGS.size()]
	k.box(Vector3(0, y + 0.012, 0.6), Vector3(5.2, 0.02, 3.4), Color(rug[0]), 4).box(Vector3(0, y + 0.018, 0.6), Vector3(4.9, 0.02, 3.1), Color(rug[1]), 4).box(Vector3(0, y + 0.024, 0.6), Vector3(4.7, 0.02, 2.9), Color(rug[0]).darkened(0.12), 4)
	for i in 16: k.at(Vector3(-2.2 + (i % 8) * 0.63, y + 0.036, 1.9 if i < 8 else -0.7), Vector3(0, 45, 0)).box(Vector3.ZERO, Vector3(0.24, 0.02, 0.24), Color(rug[1]), 4).at()
	# the bed
	var z0 := r.at(Vector2(0, -190)).z
	var z1 := r.at(Vector2(0, 186)).z
	var mid := (z0 + z1) / 2
	k.box(Vector3(0, -0.36, mid), Vector3(2.42, 0.22, z1 - z0 + 0.06), Color("5a3a2c"), 1)
	for x: float in [-1.12, 1.12]: k.box(Vector3(x, (y - 0.36) / 2, z1 - 0.08), Vector3(0.12, -y - 0.36, 0.12), Color("4a2e22"), 1)
	k.soft(Vector3(0, 0.0, z0 - 0.09), Vector3(2.62, 1.1, 0.14), 0.07, Color("6a4430"), 1)
	for x: float in [-0.82, 0.0, 0.82]: k.soft(Vector3(x, 0.12, z0 - 0.01), Vector3(0.7, 0.66, 0.06), 0.03, Color("7e5238"), 1)
	k.soft(Vector3(0, -0.14, mid), Vector3(2.32, 0.28, z1 - z0), 0.09, Color("efe6d4"), 15)
	# what's on either side of it, and on the wall
	for x: float in [-1.68, 1.68]:
		k.soft(Vector3(x, y + 0.3, back + 0.4), Vector3(0.56, 0.6, 0.5), 0.03, Color("6a4430"), 1).box(Vector3(x, y + 0.36, back + 0.66), Vector3(0.44, 0.2, 0.02), Color("7e5238"), 1).ball(Vector3(x, y + 0.36, back + 0.69), Vector3(0.03, 0.03, 0.03), Color("e0b050"))
	k.cyl(Vector3(1.68, y + 0.6, back + 0.4), 0.1, 0.06, 0.2, Color("4a90a0")).cyl(Vector3(1.68, y + 0.78, back + 0.4), 0.22, 0.13, 0.22, Color("ffdf9e"), 0, 0.5)
	k.box(Vector3(-1.72, y + 0.67, back + 0.38), Vector3(0.3, 0.13, 0.2), Color("c83a3a")).box(Vector3(-1.72, y + 0.675, back + 0.485), Vector3(0.22, 0.07, 0.01), Color("ffb050"), 0, 0.8)
	for x: float in [-0.14, 0.12]: k.soft(Vector3(1.95 + x, y + 0.07, 1.75), Vector3(0.14, 0.1, 0.32), 0.05, Color("ff9ab8"), 15)
	k.soft(Vector3(3.2, y + 0.24, 0.6), Vector3(0.5, 0.46, 0.75), 0.06, Color("8a4a3a"), 15).bar(Vector3(3.2, y + 0.52, 0.5), Vector3(3.2, y + 0.52, 0.7), 0.03, Color("2a2024"))
	r.add(k)
	for q: Array in [[-2.7, 0.7, 0.5, "9ac4d0", 0], [2.7, 0.5, 0.62, "e8dcc0", 2]]: r.prop("in_frame", Vector3(q[0], y + 0.1, back + 0.02), 0, {"w": q[1], "h": q[2], "c": q[3], "n": q[4]})
	r.prop("plant", Vector3(-3.3, y, back + 0.5), 0, {}, 1.2)
	r.root.add_child(Kit.lamp(Vector3(1.6, y + 1.35, back + 0.8), Color("ffc078"), 1.7, 3.8))
	var p := Kit.Mesher.new()
	for q: float in [-1.0, 1.0]: p.at(r.at(Vector2(q * 118, -132 + sin(q * 3.0) * 13.0), 0.08), Vector3(10, q * 5, 0)).soft(Vector3.ZERO, Vector3(0.88, 0.22, 0.52), 0.11, Color("fffaf0"), 15).at()
	r.add(p)
	_cloth(r, m)
	# and who's here
	var side := r.at(Vector2(-372, 150), 0.0)
	side.y = y
	match way:
		"pair":
			r.who("You", Vector3(-side.x, y, side.z - 0.35), -90, "hold")
			var who: String = m.o.get("who", "")
			var there := Vector3(side.x, y, side.z - 0.35)
			if r.who(who, there, 90, "hold") == null and Cast.THINGS.has(who): # the sort that isn't a person
				var f: Array = Cast.THINGS[who]
				r.prop(f[0], there, 45, f[3] if f.size() > 3 else {}, minf(1.0, 1.7 / float(f[2])))
		"lumps", "chase", "sweep": r.parts["hand"] = _hand(r)
		"all": pass
		_:
			if m is Tucked: _in_it(r)
			else: r.parts["me"] = r.who("You", side, 112, "push")


## You, in it. The blanket comes up as far as your chin.
static func _in_it(r: Real) -> void:
	r.parts["you"] = r.who("You", Vector3(0, 0.02, 0.28), 0, "lie")
	var k := Kit.Mesher.new()
	k.at(r.at(Vector2(0, -126), 0.1), Vector3(12, 0, 0)).soft(Vector3.ZERO, Vector3(0.86, 0.2, 0.5), 0.1, Color("fffaf0"), 15)
	r.add(k)
	r.who("Maureen", Vector3(-1.75, FLOOR, 0.5), 100, "push")
	r.who("Walt", Vector3(1.75, FLOOR, 0.5), -100, "push")


static func _hand(r: Real) -> MeshInstance3D:
	var skin := Color(str(G.looks.get("skin", "e0ac88")))
	var k := Kit.Mesher.new()
	k.soft(Vector3(0, 0, 0), Vector3(0.21, 0.08, 0.2), 0.035, skin)
	for i in 4: k.bar(Vector3(-0.075 + i * 0.05, 0, -0.08), Vector3(-0.095 + i * 0.063, -0.01, -0.21 + absf(i - 1.5) * 0.02), 0.024, skin.darkened(0.04 + (i % 2) * 0.05))
	k.bar(Vector3(0.08, 0, 0.03), Vector3(0.17, 0, -0.06), 0.026, skin.darkened(0.06))
	k.bar(Vector3(0, 0.01, 0.08), Vector3(0.05, 0.1, 0.26), 0.05, skin).bar(Vector3(0.04, 0.09, 0.22), Vector3(1.64, 2.14, 4.62), 0.075, Color(str(G.looks.get("top", "2f8a80"))), 15, 0, 8, 0.11) # and off the page
	return r.add(k, "hand")


# ---------------------------------------------------------------- the blanket

## What doesn't change about it: how it's colored, and which bit's next to which.
static func _cloth(r: Real, m: Mini) -> void:
	var b := MeshInstance3D.new()
	b.material_override = Kit.solid
	b.mesh = ArrayMesh.new()
	r.root.add_child(b)
	r.parts["blanket"] = b
	_dye(r, m, Color(str(m.o.get("c", "d8506a"))))


static func _dye(r: Real, m: Mini, top: Color) -> void:
	var light := top.lightened(0.34) if top.get_luminance() < 0.62 else top.darkened(0.22)
	var cols := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	for j in NY + 1:
		for i in NX + 2:
			var a := clampf((i - 0.5) / NX, 0.0, 0.999)
			var v := minf((j + 0.5) / NY, 0.999)
			var i2 := int(a * 24.0)
			var j2 := int(v * 6.0)
			var col := top
			match int(m.o.get("motif", 0)):
				0:
					if j % 5 > 2: col = light if j / 5 % 2 else top.lerp(light, 0.5) # stripes, across
				1: if (i2 / 3 + j2) % 2 == 0: col = top.lerp(light, 0.45) # checks
				2: if i2 % 6 < 2: col = top.lerp(light, 0.6) # stripes, up and down
				3: if j < NY and (i + (j / 5 % 2) * 3) % 6 < 2 and j % 5 in [1, 2]: col = light # spots
				4: col = top.lerp([light, Color("f4e8d0"), top.darkened(0.2), Color("7ab0b8")][(i2 / 4 * 7 + j2 / 2 * 3) % 4], 0.45) # odds and ends
			if j < 2: col = light
			var at := Vector2(a * 2.45, v * 1.6)
			for q in 4:
				cols.append(col)
				uv.append(at + Vector2([0, 0.056, 0.056, 0][q], [0.06, 0.06, 0, 0][q]))
				uv2.append(Vector2(15, 0))
	r.parts["dye"] = [cols, uv, uv2]
	r.parts["dyed"] = top
	var ids := PackedInt32Array()
	for i in cols.size() / 4: for q: int in [0, 2, 1, 0, 3, 2]: ids.append(i * 4 + q)
	r.parts["ids"] = ids


static func _blanket(r: Real, m: Mini, mess: float, lift: Callable, out: float) -> void:
	var top := Color(str(m.o.get("c", "d8506a")))
	if r.parts.dyed != top: _dye(r, m, top)
	var body := m is Tucked
	var pts := PackedVector3Array() # the edges are gone round twice: once on the bed, and once hanging down
	for j in NY + 2:
		var v := minf(float(mini(j, NY)) / NY, out)
		for i in NX + 3:
			var u := clampf((i - 1.0) / NX, 0.0, 1.0)
			var by: Vector2 = lift.call(u, v)
			var stout := 0.43 * exp(-pow((u - 0.5) * 4.0, 4.0)) * (1.0 - v * 0.2) if body else 0.0 # whoever's in it
			var px := Vector2(lerpf(-240 - v * 22, 240 + v * 22, u) + by.x, lerpf(-56 + (sin(u * 9.0 + 1.0) * 17.0 + sin(u * 21.6) * 9.0) * mess + stout * r.cs / DOT, 194 + sin(u * 13.0) * 13 * mess, v))
			var p := r.at(px)
			p.y = 0.05 + mess * 0.07 + mess * (0.06 * sin(u * 13.0 + v * 5.0) + 0.05 * sin(v * 17.0 - u * 9.0) + 0.04 * sin(u * 27.0 + v * 11.0)) - by.y * DOT / r.cs
			p.y = maxf(p.y, 0.03) + stout
			var hang := minf(0.36, p.y - FLOOR - 0.06)
			if i == 0 or i == NX + 2: p += Vector3(-0.05 if i == 0 else 0.05, -hang, 0)
			elif j == NY + 1 and out >= 1.0: p += Vector3(0, -hang, 0.05)
			pts.append(p)
	var wide := NX + 3
	var norms := PackedVector3Array()
	norms.resize(pts.size())
	for j in NY + 2:
		for i in wide:
			var a := pts[j * wide + mini(i + 1, wide - 1)] - pts[j * wide + maxi(i - 1, 0)]
			var b := pts[mini(j + 1, NY + 1) * wide + i] - pts[maxi(j - 1, 0) * wide + i]
			norms[j * wide + i] = b.cross(a).normalized() if b.length_squared() > 0.000001 else Vector3.UP
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	for j in NY + 1:
		for i in NX + 2:
			var k := j * wide + i
			for q: int in [k + wide, k + wide + 1, k + 1, k]:
				vs.append(pts[q])
				ns.append(norms[q])
	var l := []
	l.resize(Mesh.ARRAY_MAX)
	l[Mesh.ARRAY_VERTEX] = vs
	l[Mesh.ARRAY_NORMAL] = ns
	l[Mesh.ARRAY_COLOR] = r.parts.dye[0]
	l[Mesh.ARRAY_TEX_UV] = r.parts.dye[1]
	l[Mesh.ARRAY_TEX_UV2] = r.parts.dye[2]
	l[Mesh.ARRAY_INDEX] = r.parts.ids
	var mesh: ArrayMesh = r.parts.blanket.mesh
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l)


# ---------------------------------------------------------------- what goes on it

static func hand(r: Real, px: Vector2, up: float) -> void: r.parts.hand.position = r.at(px, 0.13 + up)


## Crumbs, leaves, and the rest: [where, which way, color, how big, how far it's fallen].
static func bits(r: Real, l: Array) -> void:
	if not r.parts.has("bits"):
		var many := []
		for i in 13:
			var k := Kit.Mesher.new()
			k.at(Vector3.ZERO, Vector3(20, i * 50, 15)).soft(Vector3.ZERO, Vector3(1.9, 0.9, 1.5), 0.4, l[i % l.size()][2], 0, 0, 4, 7).at()
			var n := r.add(k)
			many.append(n)
			l[i % l.size()].append(n)
		r.parts["bits"] = many
	for n: Node3D in r.parts.bits: n.visible = false
	for b: Array in l:
		if b.size() < 6: continue
		b[5].visible = true
		b[5].position = r.at(b[0], 0.09) - Vector3(0, b[4] * 0.3, 0)
		b[5].scale = Vector3.ONE * float(b[3]) * DOT * (1.0 - b[4] * 0.6)
		b[5].rotation.z = b[0].x * 0.02


## What's left on the roll, `k` of the way down, and the line it's to stop on.
static func roll(r: Real, k: float, col: Color, stop: float, gone: bool) -> void:
	if not r.parts.has("line"):
		var l := Kit.Mesher.new()
		for y: float in [-17.0, 17.0]: l.box(r.at(Vector2(0, -56 + stop * 250.0 + 13 + y), 0.09), Vector3(524 * DOT, 0.015, 0.03), UI.TEAL, 0, 0.9)
		r.add(l, "line")
	r.parts.line.visible = not gone
	var name_ := "roll" + col.to_html()
	if not r.parts.has(name_):
		var q := Kit.Mesher.new()
		q.at(Vector3(0.5, 0, 0), Vector3(0, 0, 90)).cyl(Vector3.ZERO, 1.0, 1.0, 1.0, col, 15, 0, 20).at()
		for x: float in [-0.5, 0.5]:
			for i in 9: q.box(Vector3(x, cos(i * 0.7) * (0.85 - i * 0.08), sin(i * 0.7) * (0.85 - i * 0.08)), Vector3(0.012, 0.16, 0.16), col.darkened(0.35))
		r.add(q, name_)
	for id: String in r.parts: if id.begins_with("roll"): r.parts[id].visible = id == name_ and not gone
	var fat := lerpf(34.0, 13.0, k) * DOT
	var n: Node3D = r.parts[name_]
	n.position = r.at(Vector2(0, -56 + k * 250.0), fat + 0.05)
	n.scale = Vector3((480 + k * 44) * DOT, fat, fat)
	n.rotation.x = k * 14.0
