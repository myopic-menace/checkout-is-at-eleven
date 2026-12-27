extends Node
## Makes every solid thing in the game out of simple shapes, once each, and hands out copies.

var solid: ShaderMaterial
var building: ShaderMaterial # the same, for one you're near: see Place._see_round()
var ghost: ShaderMaterial
var meshes := {}
var sizes := {}
var bold: Font = preload("res://fonts/bold.ttf")
var hand: Font = preload("res://fonts/hand.ttf")
var ui: Font = preload("res://fonts/ui.ttf")
var pc: Font = preload("res://fonts/pc.ttf")
var neon: Font = preload("res://fonts/neon.woff2")
var title: Font = preload("res://fonts/title.ttf")
var seen_a: ImageTexture
var seen_b: ImageTexture


func _enter_tree() -> void:
	var white := Image.create(4, 4, false, Image.FORMAT_R8)
	white.fill(Color.WHITE)
	seen_a = ImageTexture.create_from_image(white)
	seen_b = ImageTexture.create_from_image(white)
	var rs := RenderingServer
	rs.global_shader_parameter_add("vision_a", rs.GLOBAL_VAR_TYPE_SAMPLER2D, seen_a)
	rs.global_shader_parameter_add("vision_b", rs.GLOBAL_VAR_TYPE_SAMPLER2D, seen_b)
	rs.global_shader_parameter_add("vision_mix", rs.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	rs.global_shader_parameter_add("vision_rect", rs.GLOBAL_VAR_TYPE_VEC4, Vector4(-500, -500, 1000, 1000))
	rs.global_shader_parameter_add("player_at", rs.GLOBAL_VAR_TYPE_VEC3, Vector3.ZERO)
	rs.global_shader_parameter_add("open_sky", rs.GLOBAL_VAR_TYPE_FLOAT, 1.0)
	rs.global_shader_parameter_add("indoors", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	rs.global_shader_parameter_add("home_rect", rs.GLOBAL_VAR_TYPE_VEC4, Vector4.ZERO)
	rs.global_shader_parameter_add("see_round", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	rs.global_shader_parameter_add("night", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	rs.global_shader_parameter_add("plugs", rs.GLOBAL_VAR_TYPE_VEC3, Vector3.ONE)
	rs.global_shader_parameter_add("peek", rs.GLOBAL_VAR_TYPE_VEC2, Vector2(0.10, 0.46))
	rs.global_shader_parameter_add("snow", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	rs.global_shader_parameter_add("snow_mask", rs.GLOBAL_VAR_TYPE_SAMPLER2D, seen_a)
	rs.global_shader_parameter_add("far_off", rs.GLOBAL_VAR_TYPE_VEC4, Vector4.ZERO)
	solid = ShaderMaterial.new()
	solid.shader = load("res://shaders/world.gdshader")
	building = ShaderMaterial.new()
	building.shader = load("res://shaders/building.gdshader")
	ghost = ShaderMaterial.new()
	ghost.shader = load("res://shaders/ghost.gdshader")
	ghost.render_priority = 105 # after the outlines
	var line: ShaderMaterial = ghost.duplicate()
	line.render_priority = 106
	line.set_shader_parameter("grow", 0.035)
	line.set_shader_parameter("paint", Color(1.0, 0.62, 0.76, 0.9))
	ghost.next_pass = line


static func h(hex: String) -> Color:
	return Color(hex)


## Gathers triangles. Positions pass through `xf`, so a part can be built flat and then tipped over.
class Mesher:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var xf := Transform3D()
	var loose := false # what comes next only stands on the roof: it isn't there when the building's down (Place._see_round)
	var size := Vector3.ONE # footprint and height, for bumping into
	var texts: Array = []
	var lights: Array = []

	func at(p := Vector3.ZERO, turn := Vector3.ZERO, scale := Vector3.ONE) -> Mesher:
		xf = Transform3D(Basis.from_euler(turn * PI / 180.0).scaled_local(scale), p)
		return self

	func tri(a: Vector3, b: Vector3, d: Vector3, na: Vector3, nb: Vector3, nd: Vector3, col: Color, ua: Vector2, ub: Vector2, ud: Vector2, k: Vector2) -> void:
		a = xf * a; b = xf * b; d = xf * d
		var nx := xf.basis.inverse().transposed()
		na = (nx * na).normalized(); nb = (nx * nb).normalized(); nd = (nx * nd).normalized()
		if (b - a).cross(d - a).dot(na + nb + nd) > 0.0:
			var t := b; b = d; d = t
			t = nb; nb = nd; nd = t
			var u := ub; ub = ud; ud = u
		v.append_array([a, b, d])
		n.append_array([na, nb, nd])
		c.append_array([col, col, col])
		uv.append_array([ua, ub, ud])
		if loose: k.x += 0.25 # the shader reads the pattern as a whole number, and this as well
		uv2.append_array([k, k, k])

	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, pat := 0, glow := 0.0, off := Vector2.ZERO) -> Mesher:
		var nn := (b - a).cross(e - a).normalized()
		var w := (b - a).length()
		var hh := (e - a).length()
		var k := Vector2(pat, glow)
		var ua := off
		var ub := off + Vector2(w, 0)
		var ud := off + Vector2(w, hh)
		var ue := off + Vector2(0, hh)
		tri(a, b, d, nn, nn, nn, col, ua, ub, ud, k)
		tri(a, d, e, nn, nn, nn, col, ua, ud, ue, k)
		return self

	func box(p: Vector3, s: Vector3, col: Color, pat := 0, glow := 0.0) -> Mesher:
		var x := s.x / 2; var y := s.y / 2; var z := s.z / 2
		var off := Vector2(p.x * 1.7 + p.z, p.y - y)
		var q := func(a: Vector3, b: Vector3, d: Vector3, e: Vector3) -> void: quad(p + a, p + b, p + d, p + e, col, pat, glow, off)
		q.call(Vector3(-x, -y, z), Vector3(x, -y, z), Vector3(x, y, z), Vector3(-x, y, z))
		q.call(Vector3(x, -y, -z), Vector3(-x, -y, -z), Vector3(-x, y, -z), Vector3(x, y, -z))
		q.call(Vector3(x, -y, z), Vector3(x, -y, -z), Vector3(x, y, -z), Vector3(x, y, z))
		q.call(Vector3(-x, -y, -z), Vector3(-x, -y, z), Vector3(-x, y, z), Vector3(-x, y, -z))
		q.call(Vector3(-x, y, z), Vector3(x, y, z), Vector3(x, y, -z), Vector3(-x, y, -z))
		q.call(Vector3(-x, -y, -z), Vector3(x, -y, -z), Vector3(x, -y, z), Vector3(-x, -y, z))
		return self

	## A rounded box, or a ball when `inner` is nothing.
	func soft(p: Vector3, s: Vector3, r: float, col: Color, pat := 0, glow := 0.0, rings := 6, segs := 12) -> Mesher:
		var rr := Vector3(minf(r, s.x / 2), minf(r, s.y / 2), minf(r, s.z / 2))
		var inner := s / 2 - rr
		var pts := []
		for i in rings + 1:
			var row := []
			var a := PI * i / rings
			for j in segs + 1:
				var b := TAU * (j + 0.5) / segs
				var nn := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
				var sx := 1.0 if nn.x >= 0 else -1.0
				var sz := 1.0 if nn.z >= 0 else -1.0
				var sy := 1.0 if i * 2 < rings else (-1.0 if i * 2 > rings else 0.0)
				var q := p + Vector3(sx * inner.x, sy * inner.y, sz * inner.z) + nn * rr
				row.append([q, (nn / Vector3(maxf(rr.x, 0.001), maxf(rr.y, 0.001), maxf(rr.z, 0.001))).normalized(), Vector2(q.x + q.z * 0.6, q.y)])
			pts.append(row)
		var k := Vector2(pat, glow)
		for i in rings:
			for j in segs:
				var a: Array = pts[i][j]; var b: Array = pts[i][j + 1]
				var d: Array = pts[i + 1][j + 1]; var e: Array = pts[i + 1][j]
				tri(a[0], b[0], d[0], a[1], b[1], d[1], col, a[2], b[2], d[2], k)
				tri(a[0], d[0], e[0], a[1], d[1], e[1], col, a[2], d[2], e[2], k)
		# the flat lids of a rounded box
		if inner.x > 0.0 and inner.z > 0.0:
			for y: float in [1.0, -1.0]:
				var yy: float = p.y + y * s.y / 2
				quad(Vector3(p.x - inner.x, yy, p.z + inner.z * y), Vector3(p.x + inner.x, yy, p.z + inner.z * y), Vector3(p.x + inner.x, yy, p.z - inner.z * y), Vector3(p.x - inner.x, yy, p.z - inner.z * y), col, pat, glow)
		return self

	func ball(p: Vector3, r: Vector3, col: Color, pat := 0, glow := 0.0, rings := 7, segs := 12) -> Mesher:
		return soft(p, r * 2, 99.0, col, pat, glow, rings, segs)

	## Upright cylinder or cone. `p` is the middle of its base.
	func cyl(p: Vector3, r0: float, r1: float, tall: float, col: Color, pat := 0, glow := 0.0, segs := 12) -> Mesher:
		var k := Vector2(pat, glow)
		var slope := (r0 - r1) / maxf(tall, 0.001)
		for j in segs:
			var a := TAU * j / segs
			var b := TAU * (j + 1) / segs
			var na := Vector3(cos(a), slope, sin(a)).normalized()
			var nb := Vector3(cos(b), slope, sin(b)).normalized()
			var a0 := p + Vector3(cos(a) * r0, 0, sin(a) * r0); var b0 := p + Vector3(cos(b) * r0, 0, sin(b) * r0)
			var a1 := p + Vector3(cos(a) * r1, tall, sin(a) * r1); var b1 := p + Vector3(cos(b) * r1, tall, sin(b) * r1)
			var ua := a * r0; var ub := b * r0
			tri(a0, b0, b1, na, nb, nb, col, Vector2(ua, 0), Vector2(ub, 0), Vector2(ub, tall), k)
			tri(a0, b1, a1, na, nb, na, col, Vector2(ua, 0), Vector2(ub, tall), Vector2(ua, tall), k)
			var up := Vector3.UP
			if r1 > 0.001:
				var top := p + Vector3(0, tall, 0)
				tri(top, a1, b1, up, up, up, col, Vector2(top.x, top.z), Vector2(a1.x, a1.z), Vector2(b1.x, b1.z), k)
			if r0 > 0.001:
				tri(p, a0, b0, -up, -up, -up, col, Vector2(p.x, p.z), Vector2(a0.x, a0.z), Vector2(b0.x, b0.z), k)
		return self

	## A round bar from one point to another.
	func bar(a: Vector3, b: Vector3, r: float, col: Color, pat := 0, glow := 0.0, segs := 6, r2 := -1.0) -> Mesher:
		var keep := xf
		var dir := b - a
		var up := dir.normalized()
		var side := up.cross(Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD).normalized()
		xf = keep * Transform3D(Basis(side, up, side.cross(up)), a)
		cyl(Vector3.ZERO, r, r if r2 < 0 else r2, dir.length(), col, pat, glow, segs)
		xf = keep
		return self

	## A tent shape along x: the roof of a house.
	func gable(p: Vector3, s: Vector3, col: Color, pat := 3, ends := Color.WHITE, end_pat := 9) -> Mesher:
		var x := s.x / 2; var z := s.z / 2
		var a := p + Vector3(-x, 0, z); var b := p + Vector3(x, 0, z)
		var d := p + Vector3(x, s.y, 0); var e := p + Vector3(-x, s.y, 0)
		var f := p + Vector3(x, 0, -z); var g := p + Vector3(-x, 0, -z)
		quad(a, b, d, e, col, pat)
		quad(f, g, e, d, col, pat)
		var k := Vector2(end_pat, 0)
		tri(b - Vector3(0.3, 0, 0), f - Vector3(0.3, 0, 0), d - Vector3(0.3, 0, 0), Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT, ends, Vector2(0, 0), Vector2(s.z, 0), Vector2(s.z / 2, s.y), k)
		tri(a + Vector3(0.3, 0, 0), g + Vector3(0.3, 0, 0), e + Vector3(0.3, 0, 0), Vector3.LEFT, Vector3.LEFT, Vector3.LEFT, ends, Vector2(0, 0), Vector2(s.z, 0), Vector2(s.z / 2, s.y), k)
		# undersides, so the eaves are not hollow
		quad(b, a, e, d, col.darkened(0.5))
		quad(g, f, d, e, col.darkened(0.5))
		return self

	func say(p: Vector3, turn: Vector3, words: String, px: float, col: Color, font := "bold") -> Mesher:
		texts.append([xf * Transform3D(Basis.from_euler(turn * PI / 180.0), p), words, px, col, font])
		return self

	func light(p: Vector3, col: Color, energy: float, reach: float) -> Mesher:
		lights.append([xf * p, col, energy, reach])
		return self

	## The same, but it only shines straight down.
	func pool(p: Vector3, col: Color, energy: float, reach: float) -> Mesher:
		lights.append([xf * p, col, energy, reach, true])
		return self

	## Two faces in the same plane in different colors show through each other in ragged dashes. The one that was added
	## later is on top, so it comes out by a hair. tests/flicker.tscn finds what's left.
	func apart() -> void:
		if c.is_empty() or c.count(c[0]) == c.size(): return # all one color
		var planes := {} # {facing and how far out: [first corners of the triangles]}
		for i in range(0, v.size() - 2, 3):
			var f := (v[i + 2] - v[i]).cross(v[i + 1] - v[i])
			if f.length_squared() < 0.00000004: continue
			f = f.normalized()
			if n[i].dot(f) < 0.0: f = -f
			if f.y < -0.3: continue # nobody looks from below
			var key := Vector4(snappedf(f.x, 0.01), snappedf(f.y, 0.01), snappedf(f.z, 0.01), snappedf(f.dot(v[i]), 0.002))
			if planes.has(key): planes[key].append(i)
			else: planes[key] = [i]
		for key: Vector4 in planes:
			var l: Array = planes[key]
			if l.size() < 3 or l.size() > 200: continue
			var first := c[l[0]]
			if l.all(func(i: int) -> bool: return c[i] == first): continue
			var f := Vector3(key.x, key.y, key.z).normalized()
			var x := f.cross(Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).normalized()
			var y := f.cross(x)
			var flat: Array = l.map(func(i: int) -> PackedVector2Array: return PackedVector2Array([Vector2(x.dot(v[i]), y.dot(v[i])), Vector2(x.dot(v[i + 1]), y.dot(v[i + 1])), Vector2(x.dot(v[i + 2]), y.dot(v[i + 2]))]))
			var room: Array = flat.map(func(q: PackedVector2Array) -> Rect2: return Rect2(q[0], Vector2.ZERO).expand(q[1]).expand(q[2]))
			var up: Array[int] = [] # how many hairs out each one is
			for a in l.size():
				var most := 0
				var not_: Array[int] = []
				for b in a:
					if not room[a].intersects(room[b]) or c[l[a]].is_equal_approx(c[l[b]]): continue
					for poly: PackedVector2Array in Geometry2D.intersect_polygons(flat[a], flat[b]):
						var area := 0.0
						for k in poly.size(): area += poly[k].cross(poly[(k + 1) % poly.size()])
						if absf(area) > minf(room[a].get_area(), room[b].get_area()) * 0.1: most = maxi(most, up[b] + 1) # on it
						elif absf(area) > 0.0004: not_.append(up[b]) # only just touching: a row of stripes mustn't climb
				while most in not_: most += 1
				up.append(mini(most, 5))
				if a > 0 and l[a] == l[a - 1] + 3 and c[l[a]] == c[l[a - 1]]: # two halves of one face
					up[a] = maxi(up[a], up[a - 1])
					up[a - 1] = up[a]
			for a in l.size():
				for k in 3: v[l[a] + k] += f * 0.005 * up[a]

	func done() -> ArrayMesh:
		var m := ArrayMesh.new()
		if v.is_empty():
			return m
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = uv2
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


## A picture of a mesh in the world.
func show(mesh: Mesh) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = solid
	return m


## A copy of a named prop. The first of each kind is built, the rest share it.
func prop(kind: String, o := {}) -> Node3D:
	var key := kind + str(o)
	if not meshes.has(key):
		var m := Mesher.new()
		Props.build(kind, m, o)
		m.apart()
		meshes[key] = [m.done(), m.size, m.texts, m.lights]
	var made: Array = meshes[key]
	var node := show(made[0])
	node.set_meta("size", made[1])
	node.set_meta("kind", kind)
	for t: Array in made[2]:
		node.add_child(label(t[0], t[1], t[2], t[3], t[4]))
	for l: Array in made[3]:
		node.add_child(lamp(l[0], l[1], l[2], l[3]) if l.size() == 4 else pool(l[0], l[1], l[2], l[3]))
	return node


func label(xf: Transform3D, words: String, px: float, col: Color, font := "bold") -> Label3D:
	var l := Label3D.new()
	l.text = words
	l.font = {"bold": bold, "hand": hand, "title": title, "pc": pc, "neon": neon}.get(font, bold)
	l.font_size = 48
	l.pixel_size = px / 48.0
	l.modulate = col
	l.outline_size = 0
	l.transform = xf
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.line_spacing = -8
	l.shaded = true
	l.double_sided = false
	return l


func lamp(p: Vector3, col: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = col
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.3
	l.light_specular = 0.0
	l.light_cull_mask = 0xFFFFD
	l.distance_fade_enabled = true
	l.distance_fade_begin = 95.0
	l.distance_fade_length = 10.0
	l.set_meta("energy", energy)
	l.add_to_group("lamps")
	return l


func pool(p: Vector3, col: Color, energy: float, reach: float) -> SpotLight3D:
	var l := SpotLight3D.new()
	l.position = p
	l.rotation_degrees.x = -90
	l.spot_angle = 48.0
	l.spot_angle_attenuation = 0.8
	l.spot_range = reach
	l.spot_attenuation = 0.5
	l.light_color = col
	l.light_energy = energy
	l.light_specular = 0.0
	l.light_cull_mask = 0xFFFFD
	l.distance_fade_enabled = true
	l.distance_fade_begin = 95.0
	l.distance_fade_length = 10.0
	l.set_meta("energy", energy)
	l.add_to_group("lamps")
	return l
