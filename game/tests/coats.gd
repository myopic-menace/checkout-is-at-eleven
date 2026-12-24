extends Node
## Whoever wears a coat, from every side, standing, walking, running and sneaking: nothing he has on under it may come
## through, and an apron, a tie, straps or a print has to lie on whoever wears it. godot --headless --path game res://tests/coats.tscn
## Pictures instead: xvfb-run -a godot --path game --rendering-driver opengl3 res://tests/coats.tscn -- --window --out=/tmp/coats [--who=Norb]

const WAYS := {"standing": [0.0, false], "walking": [1.6, false], "running": [4.2, false], "sneaking": [1.2, true]}
const UNDER := {"top": "ff0000", "dress": "ff0000", "legs": "00ff00"}
const NAMES := {"ff0000": "shirt", "00ff00": "pants"}


## Everybody with a look of their own, and the housekeeper in everything they can put on.
static func looks() -> Dictionary:
	var all := {}
	for who: String in Cast.LOOKS: all[who] = Cast.look(who)
	var usual := {"skin": 2, "hair": 1, "style": 0, "beard": 0, "glasses": 0, "hat": 0, "cut": 0, "cloth": 0, "pat": 0, "apron": 0, "build": 1, "tall": 2, "shoes": 0}
	for cut in Maker.CUT.size():
		for build in Maker.BUILD.size():
			var q := usual.duplicate()
			q.cut = cut
			q.build = build
			all["You, %s, %s" % [Maker.CUT[cut][0], Maker.BUILD[build][1]]] = Maker.look_of(q)
	return all


func _ready() -> void:
	G.path = "user://coats.json"
	await get_tree().process_frame
	if "--window" in OS.get_cmdline_user_args():
		await _pictures()
		return
	var bad := 0
	var n := 0
	var all := looks()
	var done := {} # the same shape twice is the same answer
	for who: String in all:
		var l: Dictionary = all[who].duplicate()
		var gone := sunk(l)
		if gone != "":
			bad += 1
			print("SUNK IN: ", who, ", ", gone)
		if not l.has("coat"): continue
		n += 1
		var shape := [l.get("belly", 0.0), l.has("dress"), l.get("shorts", false), l.has("apron"), l.get("alien", false), l.get("wide", 1.0)]
		if done.has(shape): continue
		done[shape] = true
		l.merge(UNDER if l.has("dress") else {"top": UNDER.top, "legs": UNDER.legs}, true)
		if l.get("alien", false): l.skin = UNDER.top
		l.coat = "0000ff"
		l.erase("tie"); l.erase("print")
		for way: String in WAYS:
			var seen := through(l, WAYS[way][0], WAYS[way][1])
			if not seen.is_empty():
				bad += 1
				print("THROUGH THE COAT: ", who, ", ", way, ": ", seen)
	for hat: Array in Maker.HATS:
		if hat[0] in Person.BARE or hat[0] == "crown": continue # you can see into a crown
		for style: Array in Maker.STYLES:
			if style[0] == "curlers" and hat[0] in ["scarf", "hairnet"]: continue
			var up := poking(hat[0], style[0])
			if up > 0:
				bad += 1
				print("THROUGH THE HAT: %s, %s: %d" % [hat[1], style[1], up])
	print("COATS FAILED: %d" % bad if bad or n < 8 else "COATS PASSED: %d people" % n)
	get_tree().quit(1 if bad else 0)


## What shows through, and how many looks out of all of them it shows in: {"shirt": 12}
func through(l: Dictionary, speed: float, sneak: bool) -> Dictionary:
	var p := Person.make("coat", l)
	add_child(p)
	p.set_process(false)
	p.speed = speed
	p.sneaking = sneak
	for i in 40: p._process(0.05)
	var out := {}
	for step in (4 if speed > 0.0 else 1):
		for i in 6: p._process(0.05)
		var parts: Array = []
		for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
			var a := m.mesh.surface_get_arrays(0) if m.mesh is ArrayMesh and m.mesh.get_surface_count() else []
			if not a.is_empty() and m.get_parent() != p._head and (m.get_parent() == p._torso or not p.alien): parts.append([m.mesh.generate_triangle_mesh(), m.global_transform.affine_inverse(), a[Mesh.ARRAY_COLOR]])
		var mid: Vector3 = p._torso.global_position
		for turn in range(3, 360, 30): # a little off, so no look runs along a seam
			for tilt: float in [0.0, 32.0]: # level, and the way the game looks at him
				var to := Vector3(0, 0, -1).rotated(Vector3.RIGHT, -deg_to_rad(tilt)).rotated(Vector3.UP, deg_to_rad(turn))
				var side := to.cross(Vector3.UP).normalized()
				var up := side.cross(to)
				for x in range(-7, 8):
					for y in range(-9, 9):
						var from := mid + side * (x * 0.05 + 0.011) + up * (y * 0.04 + 0.007) - to * 3.0
						var near := INF
						var c := Color.BLACK
						for q: Array in parts:
							var a: Vector3 = q[1] * from
							var d: Vector3 = (q[1].basis * to).normalized()
							var hit: Dictionary = q[0].intersect_ray(a, d)
							if hit.is_empty(): continue
							var far: float = (q[1].affine_inverse() * (hit.position as Vector3) - from).length()
							if far < near:
								near = far
								c = q[2][int(hit.face_index) * 3]
						var name_: String = NAMES.get(c.to_html(false), "")
						if name_ == "": continue
						var at: Vector3 = p._torso.global_transform.affine_inverse() * (from + to * near)
						if at.z > 0.03 and not p.alien: continue # it's open in front
						if at.y < (-0.08 if p.alien else -0.45): continue # and it stops at his knees
						if p.alien and at.y > 0.78: continue # that's his neck
						out[name_] = out.get(name_, 0) + 1
	p.free()
	return out


## How much hair shows higher up than the hat's own edge, looking from every side.
func poking(hat: String, style: String) -> int:
	var l := {"skin": "00ff00", "hair": "ff0000", "hair_style": style}
	l.hat = hat
	var p := Person.make("hat", l)
	add_child(p)
	var shape: TriangleMesh
	var paint: PackedColorArray
	for m in p._head.get_children():
		if m is MeshInstance3D and shape == null:
			shape = m.mesh.generate_triangle_mesh()
			paint = m.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var base: float = {"beehive": 0.17, "tower": 0.46, "swan": 0.6}.get(style, 0.0) + 0.3
	var n := 0
	for turn in range(3, 360, 24):
		var to := Vector3(0, 0, -1).rotated(Vector3.RIGHT, -deg_to_rad(32)).rotated(Vector3.UP, deg_to_rad(turn))
		var side := to.cross(Vector3.UP).normalized()
		var up := side.cross(to)
		for x in range(-8, 9):
			for y in range(-6, 30):
				var hit := shape.intersect_ray(Vector3(0, 0.3, 0) + side * (x * 0.025 + 0.006) + up * (y * 0.03 + 0.004) - to * 3.0, to)
				if hit.is_empty() or hit.position.y < base: continue
				var c := paint[int(hit.face_index) * 3]
				if c.g < 0.35 and c.b < 0.35 and c.r > 0.9 and not (style == "swan" and hat != "" and hit.position.y < 0.82): n += 1
	p.free()
	return n


## What he has on his front has to be on it, and not half inside him. The names of what isn't.
func sunk(l: Dictionary) -> String:
	if l.has("coat"): return ""
	var a: bool = l.get("alien", false)
	var gone: PackedStringArray = []
	for q: Array in [["apron", 0.0, 0.26 if a else 0.2, 0.15], ["tie", 0.0, 0.42 if a else 0.33, 0.13], ["straps", 0.12, 0.3, 0.17], ["print", 0.07, 0.31, 0.05]]:
		if not l.has(q[0]) or a and q[0] in ["straps", "print"]: continue
		var one := l.duplicate()
		for k: String in ["apron", "tie", "straps", "print", "badge", "lanyard", "sash", "belt", "beard"]: one.erase(k)
		one[q[0]] = "ffff00"
		var p := Person.make("front", one)
		add_child(p)
		var shape: TriangleMesh
		var paint: PackedColorArray
		for m in p._torso.get_children():
			if m is MeshInstance3D:
				shape = m.mesh.generate_triangle_mesh()
				paint = m.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		for i in 9:
			var hit := shape.intersect_ray(Vector3(q[1] + 0.003, q[2] + q[3] * (i - 4) / 4.0 + 0.002, 3), Vector3(0, 0, -1))
			if hit.is_empty() or paint[int(hit.face_index) * 3].to_html(false) != "ffff00":
				gone.append(q[0])
				break
		p.free()
	return ", ".join(gone)


## Pictures, sixteen people to a page and four ways round: --window --out=/tmp/x [--pose=sit] [--speed=4] [--hats] [--who=a;b] [--from=back]
func _pictures() -> void:
	var out := "/tmp/coats"
	var pose := "stand"
	var speed := 0.0
	var all := looks()
	var who: Array = all.keys()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
		if a.begins_with("--pose="): pose = a.get_slice("=", 1)
		if a.begins_with("--speed="): speed = a.get_slice("=", 1).to_float()
		if a.begins_with("--who="): who = Array(a.get_slice("=", 1).split(";"))
		if a == "--hats": # every hat on every head of hair
			all = {}
			for hat in Maker.HATS.size():
				for style in Maker.STYLES.size():
					var q := {"skin": 2, "hair": 6, "style": style, "beard": 0, "glasses": 0, "hat": hat, "cut": 0, "cloth": 4, "pat": 0, "apron": 0, "build": 1, "tall": 2, "shoes": 0}
					if hat > 0: all["%s on %s" % [Maker.HATS[hat][0], Maker.STYLES[style][0]]] = Maker.look_of(q)
			who = all.keys()
	DirAccess.make_dir_recursive_absolute(out)
	var st := Stage.new()
	add_child(st)
	st.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := Place.new()
	p.size_up("nowhere", 4, 4, Color.GRAY, 0)
	p.finish()
	st.show_place(p)
	p.visible = false
	var mid := Vector3(0, 600, 0) # above 500 everything's lit and in sight
	var side := Vector3(1, 0, -1).normalized()
	for page in range(0, who.size(), 16):
		var crowd: Array[Person] = []
		for i in mini(16, who.size() - page):
			for k in 4:
				var one := Person.make("n", all[who[page + i]])
				st.world.add_child(one)
				one.position = mid + side * ((i % 4) * 4 + k - 7.5) * 0.95 + Vector3(0, (1.5 - i / 4) * 2.4, 0)
				one.turn([45, 135, 225, 315][k] * PI / 180.0 + 0.35, true)
				one.set_process(false)
				one.pose = pose
				one.speed = speed
				one._step = k * 0.9
				for j in 40: one._process(0.05)
				crowd.append(one)
		st.light(13.0)
		st.env.background_color = Color("8a9a8a")
		st.env.ambient_light_energy = 1.6
		st.want_zoom = 9.6; st.zoom = 9.6; st.focus = mid + Vector3(0, 0.8, 0)
		for k in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/all%02d.png" % [out, page / 16])
		print("all%02d: " % (page / 16), ", ".join(who.slice(page, page + 16)))
		for one in crowd: one.free()
	get_tree().quit()
