extends Node
## Is anything stuck on, cut off, or missing? It plays things for real, into nowhere, so it takes as long as they do (15 seconds):
## godot --headless --path game res://tests/ears.tscn

var bad := 0


func check(ok: bool, what: String) -> void:
	if ok: return
	bad += 1
	print("EARS: not so: " + what)


func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func on(n: String) -> Array: return Sound._shots.filter(func(p: AudioStreamPlayer) -> bool: return p.playing and p.stream.resource_path.get_file() == n + ".ogg")


func _ready() -> void:
	Sound.quiet = false
	Settings.sound = 0.8
	Settings.music = 0.6
	_names()
	_town()
	# a radio's been tuned, and then something crackles once
	Sound.static_noise(1.0)
	await wait(0.2)
	Sound.static_noise(0.0)
	await wait(0.2)
	Sound.play("static")
	Sound.play("win", 0.0)
	for i in 40: # a long one isn't cut off by short ones
		Sound.play("tick", -10.0, 1.0 + i * 0.01)
		if i == 12: check(on("win").size() == 1, "a lot of ticks don't stop a tune in the middle")
		await wait(0.03)
	await wait(3.0)
	check(on("static").is_empty(), "a crackle stops by itself, after the radio's been on")
	Sound.play("slam")
	Sound.play("slam")
	check(on("slam").size() == 1, "twice at once is once")
	Sound.play("ding", 0.0, 1.0)
	Sound.play("ding", 0.0, 1.5)
	check(on("ding").size() == 2, "a chord is a chord")
	# something near you, till you're gone
	for i in 20:
		Sound.layer("x", "wash", -10.0)
		await get_tree().process_frame
	check(Sound._layers.x.p.playing, "a washer's heard")
	await wait(1.8)
	check(not Sound._layers.x.p.playing, "and it stops when you've gone")
	# tunes
	Sound.music("motel")
	await wait(1.6)
	var first := Sound._file
	var full: float = Sound._tune.volume_db
	Sound.aside(1.0, 0.8)
	await wait(0.7)
	check(Sound._tune.volume_db < full - 12.0, "it makes way for the jukebox")
	await wait(2.0)
	check(absf(Sound._tune.volume_db - full) < 1.0, "and comes back")
	Sound.music("hallway")
	await wait(0.3)
	Sound.music("motel")
	check(Sound._file == first and Sound._tune.get_playback_position() > 1.0, "you were only away for a moment, so it carries on")
	Sound.music("dog")
	Sound._clock += Sound.AWAY + 1.0
	Sound.music("motel")
	check(Sound._file != first, "you've been away, so it's another one")
	first = Sound._file
	Sound._stay = 0.0
	await wait(0.3)
	check(Sound._rest <= 0.0, "it doesn't leave off in the middle")
	Sound._tune.seek(Sound._tune.stream.get_length() - 3.0)
	await wait(0.4)
	check(Sound._rest > 0.0, "it has a rest at the end")
	Sound._rest = 0.01
	await wait(0.3)
	check(Sound._file != first and Sound._tune.playing, "and then it's the next one")
	Sound.late = true
	await wait(0.2)
	check(Sound._file in Sound.TURNS.late and Sound._tune.playing, "the evening's got its own")
	Sound.music("")
	Sound.late = false
	await wait(0.2)
	check(not Sound._tune.playing, "when it's been stopped, the morning doesn't start it again")
	for k: String in Sound.TURNS:
		for n: String in Sound.TURNS[k]: check(ResourceLoader.exists("res://music/%s.ogg" % n), "there's a tune called " + n)
	print("EARS PASSED" if bad == 0 else "EARS FAILED")
	get_tree().quit(0 if bad == 0 else 1)


## Everything in town that hums can be heard from beside it, and not from the other end of the street.
func _town() -> void:
	Sound.quiet = true
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	var p: Place = g.story.make("town")
	add_child(p)
	var heard := {}
	var say := func(id: String, n: String, db: float, pitch: float) -> void:
		check(db < 0.0 and pitch > 0.4 and pitch < 2.0, "%s is all right: %.1f, %.2f" % [id, db, pitch])
		heard[n] = true
	for q: Array in Earshot.FROM + [["jukebox", "juke", 0.0, 0.0, 0.0, true, true]]:
		check(p.things.has(q[0]), "town's got a thing called " + q[0])
		if not p.things.has(q[0]): continue
		var at: Vector3 = p.things[q[0]].at
		p.inside = p.room_of(at)
		if q[5]: check(p.inside >= 0, "%s is indoors" % q[0])
		if q[0] == "jukebox":
			check(Earshot.juke(p, at) > 0.9 and Earshot.juke(p, at + Vector3(0, 0, 14)) == 0.0, "the jukebox is only heard in the diner")
			continue
		heard.clear()
		Earshot.hear(p, at + Vector3(1, 0, 0), true, say)
		check(heard.has(q[1]), "you can hear " + q[0])
		heard.clear()
		Earshot.hear(p, at + Vector3(300, 0, 300), true, say)
		check(heard.is_empty(), "you can't hear %s from the other end of town" % q[0])
	p.things["@Bev"] = {"at": Vector3(63.6, 0, 27.0)}
	for n in p.hums:
		var at := n.position + n.basis.z.normalized() * 0.3
		p.inside = p.room_of(at)
		heard.clear()
		Earshot.hear(p, at, true, say)
		check(heard.has(Earshot.KINDS[n.get_meta("kind")][0]), "you can hear the %s at %s" % [n.get_meta("kind"), at])
	for k: String in ["clock", "in_hood", "fridge", "icebox", "swing", "arcade"]: check(p.hums.any(func(n: Node3D) -> bool: return n.get_meta("kind") == k), "town's got a %s that can be heard" % k)
	for r: Dictionary in p.rooms: check(Ambience.room(r) != "airroom", "somebody's said what %s (%s) sounds like" % [r.name, r.house])
	for q: Array in [["look", "airdesert", "airwind"], ["news", "airstreet", "airstreetnight"], ["pool", "airday", "airnight"], ["hem5", "airhem", "airnight"], ["cabin2", "airpines", "airnight"]]:
		var i := Ambience.part_of(p.things[q[0]].at)
		check(Ambience.outdoors(i, 12.0) == q[1] and Ambience.outdoors(i, 23.0) == q[2], "it sounds right by %s: %s" % [q[0], Ambience.outdoors(i, 12.0)])
	check(Ambience.outdoors(1, 21.0, true) == "airnight", "there's no sign to hear when the street's unplugged")
	Earshot._place = null
	for k: String in g.story.dreams.keys() + g.story.cabins.dreams.keys() + g.story.nights.dreams.keys(): check(Ambience.DREAMS.has(k), "somebody's said what %s sounds like" % k)
	var d: Place = g.story.make("dream_general")
	add_child(d)
	var water: Array = d.hums.filter(func(n: Node3D) -> bool: return n.get_meta("kind") == "m_fountain")
	check(water.size() == 1, "there's a fountain in the General's square")
	d.inside = -1
	heard.clear()
	if water.size() == 1: Earshot.hear(d, water[0].position, false, say)
	check(heard.has("trickle"), "and you can hear it")
	Earshot._place = null
	d.queue_free()
	p.queue_free()
	g.queue_free()
	Sound.quiet = false


## Every sound and every tune that's asked for by name is there.
func _names() -> void:
	var ask := RegEx.create_from_string("Sound\\.(play|music|air)\\(\"([a-z_0-9]+)\"(?:\\)|,)")
	var near := RegEx.create_from_string("Sound\\.layer\\(\"[a-z_]+\", \"([a-z_0-9]+)\"")
	for dir: String in ["res://", "res://dreams/", "res://cabins/", "res://nights/", "res://favors/"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"): continue
			var text := FileAccess.get_file_as_string(dir + f)
			for m in ask.search_all(text): _there(f, "music" if m.get_string(1) == "music" else "sounds", m.get_string(2))
			for m in near.search_all(text): _there(f, "sounds", m.get_string(1))
	for q: Array in Earshot.FROM: _there("earshot.gd", "sounds", q[1])
	for k: String in Earshot.KINDS: _there("earshot.gd", "sounds", Earshot.KINDS[k][0])
	for k: String in Ambience.DREAMS:
		_there("ambience.gd", "sounds", Ambience.DREAMS[k])
		var key := "good_boy" if k == "dog" else k
		check(["dreams", "cabins", "nights"].any(func(d: String) -> bool: return ResourceLoader.exists("res://%s/%s.gd" % [d, key])), "there's a dream called " + key)
	for k: String in Ambience.HOUSES: _there("ambience.gd", "sounds", Ambience.HOUSES[k])
	for k: String in Ambience.ROOMS: _there("ambience.gd", "sounds", Ambience.ROOMS[k])
	for i in range(-1, Ambience.PARTS.size()):
		for h: float in [12.0, 23.0]: _there("ambience.gd", "sounds", Ambience.outdoors(i, h))
	for air: String in Ambience.GAMES:
		if air != "": _there("ambience.gd", "sounds", air)
		for id: String in (Ambience.GAMES[air] as String).split(" "): check(Ambience.script_of(id) != null, "there's a small game called " + id)


func _there(f: String, folder: String, n: String) -> void: check(ResourceLoader.exists("res://%s/%s.ogg" % [folder, n]), "%s wants %s" % [f, n])
