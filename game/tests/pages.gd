extends Node
## Pictures of the pages that belong to the ways of playing again, and of a dream of the day by date.
## godot --rendering-driver vulkan --path game res://tests/pages.tscn -- --window --out=/tmp/x calendar title day:2027-01-07 done:2027-01-07

var g: Game


func _ready() -> void:
	Record.path = "user://pages-record.json"
	Record.all = {"v": 1, "met": {}}
	G.path = "user://pages.json"
	G.looks = Maker.usual()
	G.called = "Robin"
	G.step_id = "rest"
	G.flags["nine"] = true
	G.save()
	g = load("res://main.tscn").instantiate()
	add_child(g)
	Controls.pad = true
	for k: String in g.story.dreams: Record.all.met[k] = 1
	for i in 16:
		var date := OneDay.date_of(OneDay.number(OneDay.today()) - i * 2 + i % 3)
		g.story.rounds.hand(g)
		var q := g.story.rounds.day.deal(date).duplicate()
		q.merge({"best": 540 + i * 23, "towels": 1 + i % 3, "goes": 1}, true)
		Record.box("days")[date] = q
	var out := "/tmp/pages"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
		if a.begins_with("--"): continue
		for c in g.ui.over.get_children(): c.free()
		await _open(a.get_slice(":", 0), a.get_slice(":", 1) if ":" in a else "")
		g.ui.black.color.a = 0.0
		for k in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s-%s.jpg" % [out, a.replace(":", "-")], 0.9)
		print("SHOT ", a)
	get_tree().quit()


func _open(what: String, more: String) -> void:
	var day := g.story.rounds.day
	match what:
		"title": g.title()
		"calendar": day.calendar(more)
		"day":
			day.begin(more)
			await get_tree().create_timer(3.0).timeout
			while g.busy > 0: await get_tree().process_frame
			day.going = true
			day.points = 230
			await get_tree().create_timer(3.0).timeout
		"done":
			await _open("day", more)
			day.left = 131.0
			day.points = 455
			day.extra = 55
			day.over()
			await get_tree().create_timer(2.5).timeout
