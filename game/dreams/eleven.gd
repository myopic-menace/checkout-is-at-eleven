class_name Eleven
extends Dream
## Room 11. What it's been dreaming, the whole time: a town that nobody has ever left.
## It's only ever the end of the story, so the rounds don't come here.

var _t := 0.0
var _wake := false
var _here := false # the other one
var _in := false # and in bed
const CORNERS := [Vector2(66, 26), Vector2(72, 50), Vector2(28, 54), Vector2(12, 36)]
const FOLK := [["The Lamplighter", 44.0, 45.0, 30], ["Mr. Tuttle", 58.0, 38.6, 20], ["The Misses Pell", 26.0, 44.0, 40]]


func _init() -> void:
	key = "eleven"
	room = 11
	guest = "Room 11"
	called = "Room 11"


func steps() -> Array:
	return [
		{"id": "ada", "goal": "Go up to the front desk", "sub": "There's a light on. There's somebody behind it.", "hour": 22.985, "at": "@Ada", "do": _ada},
		{"id": "folk", "goal": "Ask them if they mind", "sub": "They've been here a while. They've all got their coats on.", "at": FOLK.map(func(q: Array) -> String: return "@" + str(q[0])), "do": _folk},
		{"id": "wake", "goal": "Wake it up", "sub": "Gently. You know what to say. You worked it out.", "at": "@Room 11", "do": _wakes},
		{"id": "form", "goal": "Fill in the form", "sub": "Ada's got it. She's had it in the drawer since the first night.", "at": "form", "verb": "Fill it in", "do": _form},
		{"id": "corners", "goal": "Get hold of the blanket", "sub": "All four corners. It's going to have to scoot over.", "at": ["corner0", "corner1", "corner2", "corner3"], "verb": "Pull", "do": _corner},
		{"id": "other", "goal": "Say hello", "sub": "It's eleven.", "at": "@The Other One", "do": _other},
		{"id": "bed", "goal": "Tuck them in", "sub": "Both of them, and everybody.", "at": "bed", "verb": "Tuck in", "do": _bed}]


func build() -> void:
	dreamland(100, 70, "5a4a78", 15, "8a7ac0", 0.5, {"bg": Color("140e2c"), "sun": Color("ffc890"), "se": 0.8, "rot": Vector3(-28, 58, 0), "sat": 1.14}, "eleven", 19.0)
	p.beyond = false
	p.spots = {"in": Vector3(86, 0, 56)}
	var patch := ["6a4a7a", "4a5a8a", "7a4a5a", "4a6a6a", "7a6a4a", "5a4a78"]
	for z in range(0, 70, 7): # it's the quilt. It's all been the quilt
		for x in range(0, 100, 7): p.ground(x, z, mini(7, 100 - x), mini(7, 70 - z), Color(patch[(x / 7 * 5 + z / 7 * 3) % 6]).darkened(0.12), [15, 16, 8, 18][(x / 7 + z / 7 * 2) % 4])
	for i in 32: # and a road on it, going up
		var k := i / 31.0
		p.mound(lerpf(90, 36, k), 56.0 - k * 26.0 + sin(k * 6.0) * 3.0, 2.2, 0.0, Color("c8a878"), 12)
	var hill := add("d_sleeper", 30.0, 15.0, 22, {"n": 0}, {"id": "asleep", "name": "", "free": true})
	hill.set_meta("always", true)
	p.things["asleep"].use = false
	p.block(Vector3(28, 0, 12), Vector3(30, 9, 20))
	# the town, the way it was that night, and every night after
	for i in 7: add("d_tenement", [92, 80, 68, 90, 8, 12, 56][i], [38, 34, 14, 14, 58, 16, 12][i], [0, 0, 0, 0, 30, 0, 0][i], {"h": [5.0, 6.4, 5.4, 7.0, 5.0, 6.0, 4.6][i], "w": 7.0, "c": ["c8a888", "a8b8b0", "d0b0a0", "b8a0b8", "c0b890", "a8a8c0", "d8c0a0"][i], "n": i}, {"solid": true})
	add("desk", 56.0, 46.4, 20, {}, {"id": "desk", "name": "The front desk", "solid": true, "look": "There's a bell on it. It's the same bell. It doesn't have the dent yet."})
	add("d_register", 55.0, 46.4, 20, {}, {"y": 0.8})
	add("d_giantclock", 74.0, 24.0, 0, {}, {"id": "clock", "name": "The clock", "solid": true, "look": "A minute to eleven. It's holding its breath."})
	who("Ada", 56.6, 44.6, 20)
	for q: Array in FOLK: who(q[0], q[1], q[2], q[3])
	for i in 12:
		add(["waitbench", "suitcase", "suitcase"][i % 3], [48, 50, 51.4, 66, 68, 69, 20, 22, 23.4, 38, 40, 41.2][i], [50, 51.4, 50.6, 44, 45.6, 44.6, 50, 51.2, 50.4, 38, 39.4, 38.6][i], i * 20, {}, {"solid": true})
	for i in 11: add("lamppost", [88, 80, 70, 67, 50, 40, 32, 22, 14, 76, 60][i], [52, 58, 40, 52, 40, 48, 60, 40, 46, 30, 30][i], 0, {}, {"solid": true})
	for i in 30: add("d_star", fmod(i * 17.7, 100.0), fmod(i * 11.3, 30.0), i * 30, {}, {"s": 0.4 + (i % 3) * 0.2}).position.y = 14.0 + (i % 5) * 2.0
	p.add_thing("@Room 11", _face(), "Room 11", "", 6.0)
	p.things["@Room 11"].at = Vector3(38.0, 0, 27.0)
	lines = {"@Room 11": ["It's breathing. Your hair goes one way, and then it goes the other."], "@The Other One": ["It looks down at you. It lifts one finger, about as high as a house. That's a wave."], "@Ada": [[["Ada", "Go on, dear. It won't bite. It never even snored at me."]]], "@The Lamplighter": [[["The Lamplighter", "It's nearly light. It's been nearly light forever so long."]]], "@Mr. Tuttle": [[["Mr. Tuttle", "Brushes?"]]], "@The Misses Pell": [[["The Misses Pell", "We'd have had the soup, if we'd known."]]]}
	fixes = {"@Mr. Tuttle": {"duster": [["Mr. Tuttle", "Now, that's a brush. Whose is that? That's beautiful."]]}, "@Ada": {"spray": [["Ada", "Lemon. Oh, we never had lemon."]]}}


const FACE := Vector3(32.0, 6.0, 20.0)


func _face() -> Node3D:
	var n := Node3D.new()
	n.position = FACE
	p.add_child(n)
	return n


func after(id: String) -> void:
	match id:
		"eleven_wake": _open(true)
		"eleven_folk":
			if not p.things.has("form"): add("d_form", 53.4, 50.4, 30, {}, {"id": "form", "name": "The form", "solid": true})
			p.things["form"].reach = 1.7
			p.things["form"].at = Vector3(55.8, 0, 51.4) # around the front of it
		"eleven_form":
			if p.things.has("form"): gone("form") # it's been stamped
			for i in 4:
				if G.did("eleven_corners:corner%d" % i): continue
				add("d_quiltcorner", CORNERS[i].x, CORNERS[i].y, i * 90, {"n": i}, {"id": "corner%d" % i, "name": "A corner", "free": true}); p.things["corner%d" % i].reach = 2.6
		"eleven_corners":
			for q: String in ["asleep", "awake"]: if node(q): node(q).position.x = OVER
			_come(true)
		"eleven_other":
			if not p.things.has("bed"):
				add("d_quiltcorner", 54.0, 30.0, 0, {}, {"id": "bed", "name": "The covers", "free": true, "s": 1.3}); p.things["bed"].reach = 3.0
	if id.begins_with("eleven_corners:") and p.things.has(id.get_slice(":", 1)): gone(id.get_slice(":", 1))


func _open(yes: bool) -> void:
	if _wake == yes and p.things.has("awake"): return
	_wake = yes
	node("asleep").visible = not yes
	if not p.things.has("awake"):
		add("d_sleeper", 30.0, 15.0, 22, {"n": 1}, {"id": "awake", "name": "", "free": true}).set_meta("always", true)
		p.things["awake"].use = false
	node("awake").visible = yes


## Whose eyes are open. "both", "one" (it's only checking you're still there), or "none".
func eyes(how: String) -> void:
	_open(how != "none")
	if how == "one" and not p.things.has("peek"):
		add("d_sleeper", node("awake").position.x, 15.0, 22, {"n": 2}, {"id": "peek", "name": "", "free": true}).set_meta("always", true)
		p.things["peek"].use = false
	if p.things.has("peek"):
		node("peek").visible = how == "one"
		if how == "one": node("awake").visible = false
	if how != "both" and node("friend") and not p.things.has("friend2"):
		var f := node("friend")
		add("d_friend", f.position.x, f.position.z, 22 if _in else 18, {"n": 3 if _in else 1}, {"id": "friend2", "name": "", "free": true}).set_meta("always", true)
		p.things["friend2"].use = false
		node("friend2").position.y = f.position.y
		f.visible = false


## It scoots over. It does it on one elbow.
func _budge() -> void:
	for id: String in ["asleep", "awake"]:
		var n := node(id)
		if n == null: continue
		var tw := n.create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_property(n, "position", Vector3(29.0, 2.4, 15.0), 0.9)
		tw.parallel().tween_property(n, "rotation:z", 0.16, 0.9)
		tw.tween_property(n, "position", Vector3(OVER, 1.6, 15.0), 0.9)
		tw.parallel().tween_property(n, "rotation:z", -0.1, 0.9)
		tw.tween_property(n, "position", Vector3(OVER, 0.0, 15.0), 0.5)
		tw.parallel().tween_property(n, "rotation:z", 0.0, 0.5)


## Boots off, and in. It's the other side of the same bed.
func _gets_in() -> void:
	if _in or node("friend") == null: return
	_in = true
	node("friend").free()
	p.things.erase("friend")
	add("d_friend", 40.6, 9.0, 22, {"n": 2}, {"id": "friend", "name": "", "free": true}).set_meta("always", true)
	p.things["friend"].use = false
	node("friend").position.y = -1.6
	for id: String in ["@Room 11", "@The Other One"]: if p.things.has(id): node(id).position = Vector3(33.0, 13.0, 12.0) # so the picture's of the both of them, whoever's talking


## Up to the chin.
func _covers() -> void:
	if p.things.has("double"): return
	add("hw_double", 34.6, 18.4, 22, {}, {"id": "double", "name": "", "free": true}).set_meta("always", true)
	p.things["double"].use = false


const OVER := 25.0 # where it's scooted over to


func _come(now := false) -> void:
	if _here: return
	_here = true
	var n := add("d_friend", 78.0 if now else 112.0, 12.0 if now else 6.0, 18, {}, {"id": "friend", "name": "", "free": true})
	n.set_meta("always", true)
	p.things["friend"].use = false
	var f := Node3D.new()
	f.position = Vector3(76.0, 7.0, 17.0)
	p.add_child(f)
	p.add_thing("@The Other One", f, "The Other One", "", 5.0)
	p.things["@The Other One"].at = Vector3(70.0, 0, 21.0)
	p.block(Vector3(78, 0, 10), Vector3(14, 9, 14))
	paths()


func tick(dt: float) -> void:
	_t += dt
	for id: String in ["asleep", "awake", "peek"]:
		if node(id): node(id).scale = Vector3(1.0, 1.0 + sin(_t * 0.7) * 0.02, 1.0)
	if node("friend2"): node("friend2").rotation.z = sin(_t * 0.8) * 0.012
	if node("friend"): node("friend").rotation.z = sin(_t * 0.9) * 0.012


func _ada(_id: String) -> void:
	g.cam(Vector3(48, 3, 32), 60.0)
	await g.talk(["You go through the door. You'd thought it would be dark.", "It's a street. It's the street. It's got gas lamps, and there's nothing on it that you know, apart from all of it.", "It's patchwork, underfoot. There's a hill at the end, and it's got a nightcap on."])
	g.cam_back()
	await g.talk([["Ada", "Good evening, dear. One night, is it?"], "She's got a bun, and a pencil in it, and a big ring of keys. She's got Maureen's way of standing, as if there might be a spill.", ["You", "You're Maureen's great-grandmother."], ["Ada", "Am I? How nice. Is she tidy?"],
		["Ada", "I'm only what it remembers. We all are. It dropped off, you see, with all of us still up."], ["Ada", "And it thought, I must keep that nice. So here we are. Nobody's checked out. It's never been eleven."], ["You", "Never?"], ["Ada", "It can't look at the clock, poor love. It thinks it's overslept."],
		"There's a noise from the hill. It isn't snoring. It's what you'd do if you were awake, and pretending not to be.", ["Ada", "It thinks everybody's been standing in the road with their hats on, waiting for it to get up. For a hundred and eleven years. It thinks we're all cross."], ["You", "Are you?"], ["Ada", "You go and ask them, dear. I'll find the form."]])


func _folk(id: String) -> void:
	await g.talk({"@The Lamplighter": [["The Lamplighter", "Cross? I've got forty lamps, and it's always just dusk. D'you know what I'd have given for that? I'd get one lit, and I'd turn around, and it'd be morning."], ["The Lamplighter", "It let me see them all on at once. You tell it that. You tell it, all forty."]],
		"@Mr. Tuttle": [["Mr. Tuttle", "Tuttle. Brushes. Room 10."], ["You", "Do you mind waiting?"], ["Mr. Tuttle", "Young person, I was on the road for forty-four years. A different bed every night. I'd lie there with my shoes on. And then I put up here, and the fellow next door was so quiet."], ["Mr. Tuttle", "It's the only place that ever asked me to stop."], "He gives you a brush. It's a very good one. It's for you to keep."],
		"@The Misses Pell": [["The Misses Pell", "We were only going to stay the one night."], ["The Misses Pell", "We were going to Mother's. We'd have been in the back bedroom. For good."], ["The Misses Pell", "And it's been one long evening, and we've had the window seat."], "They look at each other. They've each got one glove on, off the same pair.",
			["The Misses Pell", "You might say thank you to it, from us. If it's awake. Which it is."]]}[id])


func _wakes(_id: String) -> void:
	node("@Room 11").position = Vector3(33.0, 14.0, 12.0) # up by its nightcap, so that's in the picture too
	g.cam(Vector3(33, 7.5, 12), 44.0)
	await g.talk(["You go right up. The road stops at its chin.", ["You", "Housekeeping."], ["Room 11", "...zzz..."], ["You", "You're awake."], ["Room 11", "...no i'm not..."]])
	g.you.pose = "ground"
	await g.talk(["You sit down on the edge of the quilt. You don't say anything for a bit. It's what you'd do for anybody.",
		["Room 11", "...is everybody very cross?..."], ["You", "I've been and asked them."], "You tell it. You tell it about the forty lamps. You tell it about the fellow with the brushes. You tell it about the window seat."])
	var w := int(G.flags.get("words", 0))
	await g.talk(["And then you say it. You've been saying it to yourself since the diner.", ["You", Finale.WORDS[w][0]], "It's quiet."])
	after("eleven_wake")
	Sound.play("whale", -2.0, 0.7)
	g.stage.shake = 0.5
	await g.wait(1.4)
	g.you.pose = "stand"
	await g.talk(["It opens its eyes.", "They're brown. You don't know why you'd thought they'd be anything else. They're as big as swimming pools, and there's a very small housekeeper in each of them.", ["Room 11", "..."], ["Room 11", "...you're little..."], ["You", "You're not."], ["Room 11", "...i know. i'm sorry. i do try and lie flat..."],
		["Room 11", "...is it eleven?..."], ["You", "It's nearly eleven."], ["Room 11", "...then i've got to get up. they said eleven. i've got to get up, and there's a town on me. there's a school. i can feel the little chairs..."], "There's a tear. It's about a pond. A duck comes down on it.", ["Room 11", "...i can't get up without tipping them all off. and i can't not..."],
		["You", "You asked for five more minutes."], ["Room 11", "...i did, didn't i. that was a lot to ask..."], ["You", "I'm housekeeping. Hold on. There's a form."]])
	g.cam_back()
	node("@Room 11").position = FACE


func _form(_id: String) -> void:
	await g.talk([["Ada", "Here. I had it ready the first night. I could see it was tired. And then it never called, and I didn't like to push it under the door."], "It's quite an ordinary form. It's in triplicate. At the top it says LATE CHECKOUT."])
	await g.ask("Ada", "\"Name of guest.\"", ["Room 11", "A friend", "It's never said"])
	var why := await g.ask("Ada", "\"Reason for late checkout.\"", ["Comfy", "There's a town on the blanket", "Nobody minds"])
	await g.talk([[["Ada", "That's the best one there is. I'll put it in capitals."], ["Ada", "\"Guest is unable to rise without upsetting school.\" That's quite in order."], ["Ada", "No. They don't, do they? I'll put that. I'll underline it. There've been enough other things underlined."]][why]])
	var till := await g.ask("Ada", "\"Until.\"", ["Five more minutes", "Whenever they like", "Eleven"])
	G.flags["until"] = till
	await g.talk([[["Ada", "Five more minutes."], "She licks the pencil. She looks at the hill, and she does a sum on her fingers.", ["Ada", "At that size, that's five hundred and fifty-five years."]], [["Ada", "\"Whenever they like.\" There isn't a box for that. I'll draw one."]], [["Ada", "Eleven. Eleven what, dear?"], ["You", "It doesn't say."], ["Ada", "...No. It never did, did it?"]]][till])
	Sound.play("stamp")
	node("@Room 11").position = Vector3(33.0, 14.0, 12.0)
	g.cam(Vector3(44, 5, 26), 46.0)
	await g.talk(["She stamps it. It's a big stamp. It's brass, and it's never been used, and it says GRANTED.", ["Room 11", "...is that... am i allowed?..."], ["Ada", "It's been stamped, love."], ["Room 11", "...oh..."], ["Room 11", "...oh, but what about... they're on their way. they've walked all that... there's only the one of me in here, and it's..."],
		["You", "Scoot over."], ["Room 11", "...what?..."], ["You", "It zips. There's another half. There's another pillow. You've been on the one side of it for a hundred and eleven years. Who did you think that was for?"], ["Room 11", "..."], ["Room 11", "...i just always sleep on this side..."]])
	g.cam_back()
	node("@Room 11").position = FACE
	Sound.play("chime")


## Who's behind you, corner by corner, and which way there's room to pull.
const CREW := [["Mr. Tuttle"], ["Mr. Tuttle", "The Misses Pell", "The Lamplighter"], ["Mr. Tuttle", "The Misses Pell", "Harlan", "Doris", "Theo", "Odette", "Dotty", "Iggy"],
	["Maureen", "Otis", "Bev", "Walt", "Pim", "Nell", "Gil", "Lou", "Flo", "Mae"]]
const WAY := [Vector3(-0.35, 0, 0.94), Vector3(0.9, 0, 0.43), Vector3(-0.35, 0, 0.94), Vector3(-0.35, 0, 0.94)]
var crew: Array[Person] = []


func _gather(n: int, corner: int) -> void:
	for w: String in CREW[n]:
		if p.folk.has(w): p.folk[w].visible = false # there's only one of them
		var f := Person.make(w, Cast.look(w))
		p.add_child(f)
		f.set_meta("always", true)
		crew.append(f)
	for i in crew.size():
		var at: Vector3 = node("corner%d" % corner).position + WAY[corner] * (3.1 + i * 1.05) + WAY[corner].cross(Vector3.UP) * (-0.34 if i % 2 == 0 else 0.34)
		crew[i].position = Vector3(at.x, p.floor_at(at), at.z)
		crew[i].turn(atan2(-WAY[corner].x, -WAY[corner].z))
		crew[i].pose = "hold"


func _let_go() -> void:
	for f: Person in crew: if is_instance_valid(f): f.queue_free()
	crew = []
	for w: String in CREW[1]: if p.folk.has(w): p.folk[w].visible = true


func _corner(id: String) -> void:
	Sound.play("rustle", 0.0, 0.6)
	var n := ["corner0", "corner1", "corner2", "corner3"].filter(func(q: String) -> bool: return G.did("eleven_corners:" + q)).size()
	var c := int(id.right(1))
	g.stage.shake = 0.3
	_gather(n, c)
	if n == 0: crew[0].visible = false
	g.cam(node(id).position + WAY[c] * (2.5 + crew.size() * 0.4), 13.0 + crew.size() * 0.75)
	await g.talk([["You get both arms around it, and you lean. It's like pulling a field."],
		["\"HEAVE,\" say the Misses Pell. They've each got a boot up on a lamppost. They've been wanting to do that since 1911."],
		["There's more people now. There's a row of them. You know that one. That's Harlan. That's Doris, with a clothespin in her mouth.", ["Harlan", "Went to sleep in the truck. Got here, and somebody said pull."]],
		["The last one. It's the whole town on it. It's Maureen at the front, and she's not being careful.", ["Maureen", "On three, all of you! And if it rips, it rips!"]]][mini(n, 3)])
	await g.play(Heave.new({"crew": crew, "corner": node(id), "dir": WAY[c], "beats": [2.4, 2.4, 3.0, 3.6][mini(n, 3)], "late": 1 if n == 0 else 0}))
	for f: Person in crew: f.rotation.x = 0.0
	if n == 3: # it comes all at once
		for i in crew.size():
			crew[i].pose = "ground"
			crew[i].position += WAY[c] * 0.5
		g.you.pose = "ground"
		Sound.play("thud")
		g.stage.shake = 0.9
		await g.wait(1.1)
		g.cam(Vector3(33, 7.5, 12), 44.0)
		_budge()
	await g.talk([["It doesn't move. And then it does, and you look around, and Mr. Tuttle's got hold of it behind you, with his sleeves rolled up.", ["Mr. Tuttle", "Forty-four years carrying brushes up other people's steps. Which way are we going?"]],
		[["Room 11", "...sorry. sorry. is that my knee?..."]],
		["They're all here. They've all dropped off. Everybody whose bed you ever made has got hold of the blanket."] + ([] if not G.flags.has("crust") else ["Something's got hold of the hem, too, low down. It's a great many very small hands.", ["\"We had the crust,\" says somebody. \"It's only fair.\"", "\"They never ask for anything,\" says somebody. \"So we thought we'd ask them.\"", "\"All ten of us,\" says somebody. \"Twelve! Clive's come!\""][clampi(int(G.flags.crust) - 1, 0, 2)]]),
		["It comes. It comes all at once, with a noise like the sea turning over, and everybody sits down.", "And the hill goes up on one elbow, and shuffles, and says \"ooh, it's COLD that side\", and lies down again.", "And there's room.", "It isn't half a bed. You could put another whole person in there."]][mini(n, 3)])
	_let_go()
	g.you.pose = "stand"
	if n < 3: g.cam_back()
	if n < 3: return
	Sound.music("")
	await g.wait(0.8)
	Sound.play("ding", 2.0, 0.5)
	g.cam(Vector3(74, 5, 24), 20.0)
	G.hour = 23.0
	await g.talk(["The clock goes. It's been a minute to, ever since there's been a clock.", "BONG. It does all eleven. Nobody says anything. You count them.", "Tup.", "Tup."])
	_come()
	g.cam(Vector3(80, 5, 14), 40.0)
	g.stage.shake = 0.8
	Sound.play("boom", 0.0, 0.5)
	if node("friend").position.x > 90.0: slide(node("friend"), Vector3(78.0, 0, 12.0), 3.4)
	await g.wait(3.6)
	await g.talk(["Tup."])
	g.cam_back()


func _other(_id: String) -> void:
	Sound.music("eleven")
	g.cam(Vector3(76, 6, 14), 36.0)
	await g.talk(["It's got a hat on, and boots. It's got mud on them from every state there is. It's got a suitcase, and it's out of breath.", "There's a farm on its shoulder. Someone in it's putting the laundry out.", ["The Other One", "Sorry. Sorry. Am I late? I got as far as the sea, and I turned around to say look, and you weren't there."],
		["The Other One", "So I came back. I'd have been quicker, only there's such a lot of fences. I owe Kansas a water tower."]] + _signed())
	node("@Room 11").position = Vector3(33.0, 14.0, 12.0)
	g.cam(Vector3(33, 7.5, 12), 44.0)
	await g.talk([["Room 11", "..."], ["Room 11", "...i only sat down for a minute..."], ["The Other One", "I know you did."], ["Room 11", "...i was going to get up. i was going to be all ready. i've been so... i thought you'd be..."], ["The Other One", "Is that my pillow?"], ["Room 11", "..."], ["Room 11", "...i plumped it..."]])
	g.cam(Vector3(76, 6, 14), 36.0)
	await g.talk(["It puts the suitcase down. Three counties away, a dog looks up."] + ([] if not G.flags.has("waved") else [["The Other One", ["You're the one who waved! I told a cow about you.", "You're the one with the towel! I thought, well, they've got clean towels.", "You're the one who said shh. I've been ever so good. I only broke the one thing."][int(G.flags.waved) - 1]]]) + [["The Other One", "I've walked to both the oceans. I've been up everything there is to go up. And d'you know what I thought? All the way? I thought, I bet it's nice and warm in there."], ["The Other One", "Is there room?"], "Everybody looks at the bed. Everybody looks at you.", ["You", "It's been made up."]])
	Sound.play("win")
	g.cam_back()
	node("@Room 11").position = FACE
	after("eleven_other")


## It read what you put up out front. It's read it very carefully.
func _signed() -> Array:
	if not G.flags.has("board"): return []
	var b := str(G.flags.board)
	return ["It gets something out of its pocket. It's a piece of paper about as big as a field. It's written down what it said on the sign, so as not to get it wrong."] + {"COME IN CLIVE": [["The Other One", "It said COME IN CLIVE. So I waited a bit, by the road. I didn't like to go in front of him."], "There's a cough, from somewhere about the height of your knee.", ["Clive", "Is that sign for me?"], "He's come out of a very small door. He's got a very small bag. He's been packed for years. Everybody stands back, and he goes in first."],
		"COME IN ITS DRY": [["The Other One", "It said COME IN, IT'S DRY. I wiped my feet. I'm afraid that was Oklahoma."]], "CANDY COME IN": [["The Other One", "It said CANDY. I thought, that's either very kind, or it's a trap. And I thought, well, I've come this far."]]}.get(b, [["The Other One", "It said \"%s.\"" % b], ["The Other One", "I thought about that all the way from Nebraska."]])


func _bed(_id: String) -> void:
	g.cam(Vector3(41, 2.5, 17), 46.0)
	if node("friend"):
		slide(node("friend"), Vector3(56.0, -1.0, 13.0), 2.6)
		await g.wait(2.8)
	await g.talk(["It takes its boots off. It does it sitting on the edge of the Rockies. It puts them side by side."])
	await g.ui.fade(1.0, 0.4)
	_gets_in()
	await g.ui.fade(0.0, 0.5)
	await g.talk(([] if not G.flags.has("cookie") else ["It feels about in its hatband. It's got half a cookie.", ["The Other One", "I saved you half."], ["Room 11", "...is it oatmeal?..."], "You could lose it under a fingernail. They both look at it as if it were a cake."]) + ["It gets in. There's a lot of \"sorry\", and \"is that your foot\", and \"your feet are freezing\". There's a bit of the river goes the other way."] + ([] if int(G.flags.get("toe", 0)) != 2 else ["Doris is there, with the other sock. She's had it by since 1988. It takes eleven of you, and nobody mentions the heel."]) + ["And you go all the way around, with everybody, and you do it properly. Hospital corners."])
	await g.play(Beds.of("all", {"who": "everybody", "c": "8a5a9a", "motif": 4}))
	_covers()
	Sound.play("stamp", 0.0, 0.5)
	await g.talk(["ZZZZZZZZZZZZZZZIP.", ["The Zipper", "(from a very long way down) I'm a whole zipper!"]])
	await s.finale.ending()
