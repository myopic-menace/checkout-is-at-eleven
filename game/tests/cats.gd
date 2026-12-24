extends Node
## The cats, in every pose and all the way through a roll: none of one may go through the floor, or hang over it.
## godot --headless --path game res://tests/cats.tscn. Pictures instead: -- --window --out=/tmp/x

const POSES := ["stand", "walk", "sit", "loaf", "reach", "roll"]


func _ready() -> void:
	if "--window" in OS.get_cmdline_user_args():
		await _pictures()
		return
	var bad := 0
	for who: String in Kitty.COATS:
		var c := Kitty.make(who)
		add_child(c)
		c.set_process(false)
		for pose: String in POSES:
			_put(c, pose, 0.0)
			var lo := INF
			var hi := -INF
			for i in 40:
				if pose == "roll": c.tilt = -i / 40.0 * TAU
				for k in (8 if pose == "roll" else 1): c._process(0.05)
				var y := lowest(c)
				lo = minf(lo, y)
				hi = maxf(hi, y)
			if "--loud" in OS.get_cmdline_user_args(): print("%s %s %.3f to %.3f" % [who, pose, lo, hi])
			if lo < -0.05 or hi > 0.05:
				bad += 1
				print("OFF THE FLOOR: %s, %s: %.2f to %.2f" % [who, pose, lo, hi])
		c.free()
	print("CATS FAILED: %d" % bad if bad else "CATS PASSED")
	get_tree().quit(1 if bad else 0)


func _put(c: Kitty, pose: String, tilt: float) -> void:
	c.pose = "stand" if pose == "walk" else pose
	c.speed = 1.2 if pose == "walk" else 0.0
	c.tilt = tilt
	for k in 60: c._process(0.05)


func lowest(c: Kitty) -> float:
	var y := INF
	for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or m.mesh.get_surface_count() == 0: continue
		var to := m.global_transform
		for v: Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: y = minf(y, (to * v).y)
	return y


func _pictures() -> void:
	var out := "/tmp/cats"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
	var st := Stage.new()
	add_child(st)
	st.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := Place.new()
	p.size_up("nowhere", 4, 4, Color.GRAY, 0)
	p.finish()
	st.show_place(p)
	p.visible = false
	var mid := Vector3(0, 600, 0)
	var side := Vector3(1, 0, -1).normalized()
	var r := 0
	for who: String in Kitty.COATS:
		for i in 12:
			var floor_ := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(0.75, 0.02, 0.75)
			floor_.mesh = b
			floor_.material_override = StandardMaterial3D.new()
			st.world.add_child(floor_)
			var c := Kitty.make(who)
			st.world.add_child(c)
			c.position = mid + side * (i - 5.5) * 0.78 + Vector3(0, (2 - r) * 1.05, 0)
			floor_.position = c.position - Vector3(0, 0.01, 0)
			c.turn(deg_to_rad(45 + (0 if i < 6 else 60)), true)
			c.set_process(false)
			_put(c, POSES[i] if i < 5 else "roll", -(i - 5) / 7.0 * TAU)
		r += 1
	st.light(13.0)
	st.env.background_color = Color("8a9a8a")
	st.env.ambient_light_energy = 1.6
	st.want_zoom = 5.9; st.zoom = 5.9; st.focus = mid + Vector3(0, 0.2, 0)
	for k in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(out)
	get_viewport().get_texture().get_image().save_png(out + "/cats.png")
	get_tree().quit()
