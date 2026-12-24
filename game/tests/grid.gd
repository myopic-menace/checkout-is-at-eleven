extends Node
func _ready() -> void:
	G.path = "user://grid.json"; Record.path = "user://gr.json"; Record.all = {"v": 1, "met": {}}
	var g: Game = load("res://main.tscn").instantiate(); add_child(g)
	for i in 30: await get_tree().process_frame
	G.wipe(); G.looks = Maker.usual(); G.called = "Robin"; G.step_id = "rest"; G.day = Days.DONE; G.flags["rested"] = 3
	for j: String in Fixup.JOBS: G.flags.get_or_add("fixed", {})
	g.story._hand_out()
	await g.go("town", "lot")
	var p := g.place
	for z in 60:
		var l := ""
		for x in 100: l += "#" if p.hits(Vector3(x + .5, 0, z + .5), 0.4) else "."
		print("%02d %s" % [z, l])
	get_tree().quit()
