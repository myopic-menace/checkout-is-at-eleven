extends Node
## Looks for faces that lie in exactly the same plane in different colors: they show through each other in ragged dashes.
## A tool, not a check. godot --path game --headless res://tests/flicker.tscn -- [--only=town,dream_tide] [--least=0.01]

var least := 0.01 # square meters
var done := {}


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	for i in 5: await get_tree().process_frame
	G.path = "user://flicker.json"
	G.looks = Maker.usual()
	g.story._hand_out()
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): only = a.get_slice("=", 1).split(",")
		if a.begins_with("--least="): least = float(a.get_slice("=", 1))
	var worst := 0
	for key: String in ["town", "hall"] + (g.story.dreams.keys() + g.story.nights.dreams.keys()).map(func(k: String) -> String: return "dream_" + k):
		if not only.is_empty() and key not in only: continue
		G.place = key
		var p := g.story.make(key)
		add_child(p)
		await get_tree().process_frame
		for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
			if m.mesh is not ArrayMesh or done.has(m.mesh.get_rid()): continue
			done[m.mesh.get_rid()] = true
			worst += int(look(m.mesh, "%s %s %s" % [key, m.get_meta("kind", "(built)"), m.global_position.snappedf(0.1)]))
		p.queue_free()
	print("FLICKER DONE: %d" % worst)
	get_tree().quit()


func look(mesh: ArrayMesh, what: String) -> bool:
	var planes := {} # [normal, how far out]: [[three corners, color]]
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		if a[Mesh.ARRAY_COLOR] == null or a[Mesh.ARRAY_NORMAL] == null: continue
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		for i in range(0, v.size() - 2, 3):
			var n := (v[i + 2] - v[i]).cross(v[i + 1] - v[i])
			if n.length() < 0.0002: continue
			n = n.normalized()
			if (a[Mesh.ARRAY_NORMAL][i] as Vector3).dot(n) < 0.0: n = -n
			if n.y < -0.3: continue # nobody looks from below
			var key := [n.snappedf(0.01), snappedf(n.dot(v[i]), 0.002)]
			if not planes.has(key): planes[key] = []
			planes[key].append([PackedVector3Array([v[i], v[i + 1], v[i + 2]]), c[i]])
	var worst := 0.0
	var where := ""
	for key: Array in planes:
		var l: Array = planes[key]
		if l.size() > 400: continue
		var n: Vector3 = key[0].normalized()
		var x := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		var y := n.cross(x)
		var flat := l.map(func(q: Array) -> PackedVector2Array: return PackedVector2Array([Vector2(x.dot(q[0][0]), y.dot(q[0][0])), Vector2(x.dot(q[0][1]), y.dot(q[0][1])), Vector2(x.dot(q[0][2]), y.dot(q[0][2]))]))
		var area := 0.0
		for i in l.size():
			for j in i:
				var d: Color = l[i][1] - l[j][1]
				if absf(d.r) + absf(d.g) + absf(d.b) < 0.08: continue
				for poly: PackedVector2Array in Geometry2D.intersect_polygons(flat[i], flat[j]):
					var sum := 0.0
					for k in poly.size(): sum += poly[k].cross(poly[(k + 1) % poly.size()])
					area += absf(sum) / 2.0
		if area > worst:
			worst = area
			where = "facing %s at %s" % [key[0], (l[0][0] as PackedVector3Array)[0].snappedf(0.01)]
	if worst >= least: print("FLICKER %.3f %s, %s" % [worst, what, where])
	return worst >= least
