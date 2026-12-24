extends Node
## Pictures of two dreams at once, or any other round. Goes in, walks up to each thing there is to do, and does nothing about it.
## xvfb-run godot --rendering-driver vulkan --path game res://tests/mash.tscn -- --window --out=/tmp/x host+other+seed ...


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	var out := "/tmp/mash"
	G.path = "user://mash.json"
	G.looks = Maker.usual()
	G.called = "Robin"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	g.playing = true
	var s := g.story
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
		if a.begins_with("--"): continue
		var f := a.split("+")
		s.town.g = g; s.days.g = g; s.week.g = g; s.rounds.hand(g)
		for d: Dream in s.dreams.values(): d.g = g
		for k: String in G.flags.keys(): if k.begins_with("r_"): G.flags.erase(k)
		G.flags["round"] = {"key": f[0], "with": f[1], "seed": int(f[2]), "twist": "gold", "room": s.dreams[f[0]].room}
		s.rounds.add_steps()
		g.robot = Node.new()
		var i := 0
		for st: Dictionary in s.steps.filter(func(q: Dictionary) -> bool: return q.id.begins_with("r_")):
			s.n = s.index[st.id]
			s.now = st
			G.step_id = st.id
			if i == 0: await g.go("dream_" + f[0], "in", 225.0)
			g.robot = Node.new()
			if st.has("start"): await st.start.call()
			s.running = false
			var to := g.you.position
			if st.has("bot"): to = st.bot.call()
			elif not s.targets(st).is_empty() and g.place.things.has(s.targets(st)[0]): to = g.place.things[s.targets(st)[0]].at
			g.put_you(g.place.nearest_free(to + Vector3(1.6, 0, 1.6)), 225.0)
			g.busy = 0
			s.show_goal()
			g.ui.black.color.a = 0.0
			for k in 12: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s-%s-%d.jpg" % [out, a.replace("+", "-"), i], 0.88)
			i += 1
	get_tree().quit()
