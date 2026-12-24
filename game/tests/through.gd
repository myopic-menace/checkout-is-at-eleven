extends Node
## Lists what can be walked straight through and looks as if it couldn't, in every place there is. Some of it's meant (steam, suds, reeds), so it's only to be read.
## godot --headless --path game res://tests/through.tscn


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	var all := ["town"]
	for d: String in g.story.dreams: all.append("dream_" + d)
	for d: String in Nights.ORDER: all.append("dream_" + d)
	for which: String in all:
		var p: Place = g.story.make(which)
		add_child(p)
		var had := {}
		for n: Node in p._still.get_children():
			if not n is Node3D or n is Person or not n.visible or not n.has_meta("kind"): continue
			var box := AABB()
			var first := true
			for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
				if not m is MeshInstance3D or m.mesh == null: continue
				var b: AABB = m.global_transform * m.get_aabb()
				box = b if first else box.merge(b)
				first = false
			if first: continue
			var c := box.get_center()
			var f := p.floor_at(c)
			if f < -5.0 or box.position.y > f + 0.5 or box.end.y < f + 0.6 or minf(box.size.x, box.size.z) < 0.9: continue
			if p.hits(Vector3(c.x, 0, c.z), 0.3): continue
			var key: String = n.get_meta("kind")
			var way := p.path(p.spots["in"], Vector3(c.x, 0, c.z))
			if way.is_empty() or (way[-1] * Vector3(1, 0, 1)).distance_to(Vector3(c.x, 0, c.z)) > 0.7: continue
			var id := ""
			for k: String in p.things: if p.things[k].node == n: id = k
			if id.begins_with("@") or id == "bed": continue
			key += ":" + id.rstrip("0123456789")
			if had.has(key): had[key][0] += 1
			else: had[key] = [1, c.snappedf(0.1), box.size.snappedf(0.1)]
		for k: String in had: print("THRU ", which, " ", k, " ", had[k])
		p.free()
	get_tree().quit()
