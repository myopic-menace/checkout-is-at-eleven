class_name China
extends Dream
## Room 12. Maureen's got the best china out. It goes on for miles, and nobody's ever been allowed to use it.

var _t := 0.0
var _broken := 0
const CRACKED := [1, 2, 3, 5]
const CUPS := [[80, 58], [76, 62], [84, 62], [56, 57], [51, 53], [32, 58], [37, 58.6], [17, 40], [20, 47], [38, 32], [44, 36]]


func _init() -> void:
	key = "china"
	room = 12
	guest = "Maureen"
	called = "The China Marsh"


func steps() -> Array:
	return [
		{"id": "maureen", "goal": "Find Maureen", "sub": "Tiptoe. There's a sign.", "at": "@Maureen", "do": _maureen},
		{"id": "cracks", "goal": "Mend the cracked plates", "sub": "There's gold in the spray bottle. Step on the flowers to get across.", "at": ["crack1", "crack2", "crack3", "crack5"], "tool": "spray", "do": _crack, "no": {"iron": "It goes \"tink\". You put the iron down very, very slowly.", "vacuum": "It rattles. All of it rattles. For miles.", "duster": "It tickles. The last thing you want is a plate that's laughing."}},
		{"id": "pour", "goal": "Carry the tea to the heron", "sub": "Eleven cups. It isn't allowed to touch the saucers.", "at": "pot", "verb": "Pour it out", "do": _pour},
		{"id": "heron", "goal": "Give the heron its tea", "sub": "It's been standing there since before the motel.", "at": "@The Heron", "do": _heron},
		{"id": "cup", "goal": "Go back to Maureen", "sub": "She's still got hold of that cup.", "at": "@Maureen", "do": _cup},
		{"id": "smash", "goal": "Break the rest", "sub": "Eleven of them. Just walk into it.", "live": _smashing, "bot": _next, "arrow": func() -> Vector3: return _next() + Vector3(0, 1.4, 0), "do": _smashed},
		{"id": "bed", "goal": "Make the bed", "sub": "It's got crumbs in. She says to leave them.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(96, 72, "2a5a7a", 19, "7a90c0", 0.46, {"bg": Color("0e2a48"), "sun": Color("ffa868"), "se": 0.95, "rot": Vector3(-24, 62, 0), "sat": 1.14}, "china", 17.0)
	p.beyond_y = -0.7 # it's sea all the way
	p.spots = {"in": Vector3(84, 0, 55)}
	p.raise(0, 0, p.w, p.d, -0.7, Color("24557a"), 19)
	p.walk(0, 0, p.w, p.d, Place.NONE)
	isles = [[80.0, 58.0, 9.0], [54.0, 56.0, 6.2], [34.0, 56.0, 6.2], [18.0, 44.0, 6.2], [40.0, 34.0, 6.6], [62.0, 32.0, 8.6]]
	for i in 6:
		var q: Array = isles[i]
		for z in range(int(q[1] - q[2]) - 1, int(q[1] + q[2]) + 1):
			for x in range(int(q[0] - q[2]) - 1, int(q[0] + q[2]) + 1):
				if Vector2(x + 0.5 - q[0], z + 0.5 - q[1]).length() < q[2] - 0.3:
					if i == 0: p.raise(x, z, 1, 1, 0.0, Color("4a6a44"), 6)
					else: p.walk(x, z, 1, 1, 0.0)
		if i > 0: add("d_platepad", q[0], q[1], 0, {"r": q[2] + 0.1, "n": 1 if i in CRACKED else 0}).set_meta("always", true)
	link([[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [1, 5]], "d_lotus", {}, 1.5)
	for i: int in CRACKED:
		add("d_shards", isles[i][0] + 1.0, isles[i][1] + 1.0, i * 40, {}, {"id": "crack%d" % i, "name": "A crack", "fix": true, "free": true, "s": 1.3, "look": "It goes right across. Somebody's put a doily over it, and hoped."}); p.things["crack%d" % i].reach = 2.4
	_wader = add("d_heron", 70.0, 22.6, 24, {}, {"free": true})
	_wader.set_meta("always", true)
	p.add_thing("@The Heron", _heron_node(), "The Heron", "", 4.4)
	p.things["@The Heron"].at = Vector3(64.6, 0, 27.4)
	add("d_bigteapot", 35.6, 52.2, 0, {}, {"id": "pot", "name": "The pot", "solid": true, "s": 0.8, "look": "It's Sunday best. It's never seen a Sunday."}); p.things["pot"].reach = 3.8
	who("Maureen", 78.0, 55.0, 40)
	add("sign", 83.4, 51.4, 20, {"t": "DO NOT\nTOUCH", "w": 1.9, "h": 1.0}, {"id": "sign", "name": "A sign", "look": "DO NOT TOUCH. DO NOT TOUCH. DO NOT TOUCH. (It's been underlined by four different people.)"})
	for i in 11: add("d_teacup", CUPS[i][0], CUPS[i][1], i * 40, {}, {"id": "tea%d" % i, "name": "A cup", "free": true, "s": 1.2, "look": ["It's so thin that you can see your fingers through it. You put your fingers away.", "There's a cobweb in it. The spider's wiped her feet.", "It's got a rose in the bottom, where nobody's ever got to.", "You look at it. It feels as if it's looking at you, and hoping.", "It's got a gold rim. It's never met a lip.", "The handle's for one finger, and the finger's got to have been to college."][i % 6]})
	for i in 26:
		var q := Vector3(4.0 + fmod(i * 37.3, 88.0), 0, 6.0 + fmod(i * 23.9, 62.0))
		if isles.all(func(l: Array) -> bool: return Vector2(q.x - l[0], q.z - l[1]).length() > float(l[2]) + 2.6):
			add(["reeds", "d_platepad", "d_lotus", "reeds"][i % 4], q.x, q.z, i * 50, {"r": 1.2 + (i % 3) * 0.6}, {"s": 1.6 if i % 4 != 1 else 1.0}).position.y = -0.5
	add("lamppost", 87.0, 60.0, 0, {}, {"solid": true}); add("lamppost", 73.6, 62.0, 0, {}, {"solid": true}); add("bush", 80.4, 63.4, 0, {}, {"solid": true})
	for i in 5: add(["reeds", "flowerbed"][i % 2], [73.4, 76.4, 87.4, 81.8, 72.6][i], [54.4, 63.6, 55.6, 65.2, 59.6][i], 0 if i % 2 else i * 40, {}, {})
	bed(58.0, 33.0, 0, "c88a28", true)
	sock(15.4, 47.0)
	_broken = 0
	lines = {"@Maureen": [[["Maureen", "Shh. Mind. Mind. Oh, I can't look."]]], "@The Heron": [[["The Heron", "...(it's trying not to breathe on anything)..."]]]}
	fixes = {"@Maureen": {"duster": [["Maureen", "Not now. I'm holding something."]]}, "@The Heron": {"duster": [["The Heron", "Oh! Oh, don't, if I laugh I'll... it's my legs, they're only china."]]}}


var _wader: Node3D
func _heron_node() -> Node3D: # something as high up as its face, for talking to
	var n := Node3D.new()
	n.position = Vector3(71.4, 10.0, 25.0)
	p.add_child(n)
	return n


func nooks() -> Array: return isles.map(func(q: Array) -> Array: return [q[0], q[1], float(q[2]) * 0.4])
func via(to: Vector3) -> Vector3: return isle_via(to)


func again() -> void:
	for i in 11: if p.things.has("tea%d" % i): gone("tea%d" % i)


func after(id: String) -> void:
	match id:
		"china_smash":
			for i in 11: if p.things.has("tea%d" % i): gone("tea%d" % i)
			node("bed").visible = true
	if id.begins_with("china_cracks:"):
		var i := int(id.right(1))
		gone("crack%d" % i)
		add("d_goldcrack", isles[i][0], isles[i][1], 0, {"r": isles[i][2] + 0.1})


func tick(dt: float) -> void:
	_t += dt
	hop(5.0, 1.2)


func _maureen(_id: String) -> void:
	g.cam(Vector3(58, 6, 34), 54.0)
	await g.talk(["Room 12's right next to where 11 would be. There's a mat out, and it's been vacuumed in a stripe. It isn't one of your stripes.", "There's a plate on the water. There's another one past it. They go off into the evening, like lily pads. The bird's a vase. It could look in at an upstairs window. It's looking at its feet."])
	g.cam_back()
	await g.talk([["Maureen", "Don't move."], "You don't move.", ["Maureen", "It's the best set. It's my great-grandmother's. It's never been used."], ["You", "Never?"], ["Maureen", "It might get broken."], "She's got a cup in her hands. She's got both hands around it. You don't think she's put it down for some time.",
		["Maureen", "She gave it to my grandma, and she held it, and she gave it to my mother. Four of us. You don't put it down. You don't run. You keep your voice down. That's how it's been kept so nice."], ["Maureen", "Only I turned around, and there's a crack in it. And then there was another one. And I hadn't even breathed."]])
	g.give_tool("spray", "It's got something else in it today. It's heavy. It's the color of toast.")


func _crack(id: String) -> void:
	Sound.play("chime", -6.0, 1.0 + int(id.right(1)) * 0.06)
	g.bark({"crack1": "The gold runs along it like it knows the way. It's nicer than it was. You don't say so.", "crack2": "Ting. It's got a river on it now.", "crack3": "It looks like lightning. It looks as if it meant to.", "crack5": "The heron bends down to see. It bends down for about a minute. \"Oh,\" it says. \"Is that allowed?\""}[id])
	await g.wait(0.7)


func _pour(_id: String) -> void:
	await g.talk(["You put your arms around the handle. It comes out like a bath. It's hot. It's been hot since 1911.", ["Maureen", "(a long way off, in a whisper that you can hear in Kansas) MIND THE SAUCERS."]])
	var k := await g.play(Small3.Carry.new({"head": "Don't chink", "n": 11, "to": "the heron", "oops": "It's all right. They bounce. Nobody tell Maureen."}))
	await g.talk(["You got there. Nobody breathed. Not even the reeds." if k > 0.9 else "One of them went over. It didn't break. It bounced. You look at it. It looks at you. Neither of you is going to say."])


func _heron(_id: String) -> void:
	g.cam(Vector3(69, 9, 24), 30.0)
	await g.talk([["The Heron", "(it's hardly a voice at all. It's what you hear when you run a wet finger around a glass) ...is it all right to talk?"], ["You", "Of course it is."], ["The Heron", "...only, everybody always whispers. so I thought I'd better not..."], ["You", "Do you want your tea?"], ["The Heron", "...may I? I've been looking at it. I've only ever been shown tea."],
		"It drinks it. You watch it go down. It takes a while. It goes pink, all the way.", ["The Heron", "...oh. it's warm. you didn't say it was warm..."], ["The Heron", "...my foot's been asleep for a hundred years. I didn't like to put it down. she looked so worried..."], ["The Heron", "...would she mind, do you think? if I were to splash?"], ["You", "I'll ask."]])
	Sound.play("chime")
	g.cam_back()


func _cup(_id: String) -> void:
	await g.talk([["You", "It wants to splash."], ["Maureen", "It can't. It'll chip."], ["You", "What's it for, Maureen?"], ["Maureen", "What's what for?"], ["You", "All this. If you had to say."], ["Maureen", "It's for best."], ["You", "When's best?"], "She opens her mouth. There's nothing in it. She looks at the cup.",
		["Maureen", "...I don't know. I kept thinking somebody'd say."], ["Maureen", "My mother had it in her hands at my wedding. She never got a dance. My grandma had it in the bath. I've never thrown a ball. I've never once run for a bus. I've had this... and it's a cup, it's only a..."], "Her hands are shaking. They've been shaking for years. She's just let you see.",
		["Maureen", "If I let go of it, it'll break."], ["You", "Yes."], ["Maureen", "And then what?"]])
	var i := await g.ask("You", "She wants to know. And then what?", ["\"Then I'll get the brush.\"", "\"Then you'll have your hands back.\"", "\"Let's see.\""])
	await g.talk([[["Maureen", "...You would, too."]], [["Maureen", "..."], "She turns one of them over, while it's still around the cup. She looks at the back of it as if she knew it once."], [["Maureen", "Ha."], "It's a very small one. It's got out by itself."]][i])
	Sound.music("")
	await _fall()
	Sound.play("chime", 2.0, 1.6)
	Sound.play("ding", 0.0, 1.9)
	g.stage.shake = 0.3
	add("d_shards", 79.0, 56.4, 20, {}, {"s": 1.4})
	await _rings()
	await g.talk(["It rings. It isn't a crash. It's a note. It goes out over the water, and every plate it gets to joins in, right out to the mesas.", "Nothing else happens. The sky stays up.", ["Maureen", "..."], ["Maureen", "It's got such a lovely sound."], ["Maureen", "A hundred and eleven years. And nobody ever heard it."], ["Maureen", "...Are there any more?"]])
	Sound.music("china")


func _next() -> Vector3:
	var best := Vector3.ZERO
	var far := INF
	for i in 11:
		if not p.things.has("tea%d" % i): continue
		var q := at("tea%d" % i)
		var d := q.distance_to(you()) + (0.0 if isle_at(q) == isle_at(you()) else 200.0)
		if d < far:
			far = d
			best = q
	return best if far < INF else you()


func _smashing(_dt: float) -> bool:
	if g.busy > 0: return false
	for i in 11:
		var id := "tea%d" % i
		if not p.things.has(id) or at(id).distance_to(you()) > 0.95: continue
		var q := at(id)
		gone(id)
		add("d_shards", q.x, q.z, i * 50, {}, {})
		_broken += 1
		Sound.play("chime", 0.0, 0.8 + _broken * 0.09)
		g.stage.shake = 0.15
		if _broken % 2: g.bark(["\"Ooh!\" says Maureen. \"Do the one with the roses!\"", "TING. The heron's stamping. It's only little stamps.", "\"That was the one for bishops!\" She's holding on to the sign, she's laughing so much.", "TING. The heron splashes. It gets everybody.", "\"Harder!\" It's Maureen. You didn't know she could be that loud. Nor did she.", "The last one. It's got a chip in it already. Somebody's used it. Somebody's used it a lot."][_broken / 2])
		else: g.bark("TING.")
	return range(11).all(func(i: int) -> bool: return not p.things.has("tea%d" % i))


## A hundred and eleven years, and about four feet.
func _fall() -> void:
	if g.robot:
		await g.talk(["She opens her hands.", "It takes a very long time to fall."])
		return
	var m: Person = p.folk["Maureen"]
	g.cam(m.position + Vector3(0.6, 0.7, 0.6), 6.0)
	var n := add("d_teacup", m.position.x + 0.5, m.position.z + 0.5, 20, {}, {"s": 0.55})
	n.set_meta("always", true)
	n.position.y = 1.35
	await g.talk(["She opens her hands."])
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "position:y", 0.1, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(n, "rotation", Vector3(1.9, 2.6, 0.7), 3.4)
	await t.finished
	n.queue_free()


## And everything it's a set with says so.
func _rings() -> void:
	if g.robot: return
	await g.wait(0.7)
	g.cam(Vector3(52, 0, 46), 58.0)
	var here := Vector2(79.0, 56.4)
	for i in 6:
		var q := Vector2(isles[i][0], isles[i][1])
		var late := q.distance_to(here) * 0.035
		for k in 3:
			var n := add("d_ringing", q.x, q.y, 0, {"c": ["f4f6ff", "9cc8ff", "ffe0a0"][k]})
			n.set_meta("always", true)
			n.position.y = 0.35
			n.scale = Vector3.ONE * 0.01
			var t := n.create_tween()
			t.tween_interval(late + k * 0.45)
			if k == 0: t.tween_callback(Sound.play.bind("chime", -4.0 - late * 2.0, 1.6 - i * 0.12))
			t.tween_property(n, "scale", Vector3.ONE * (isles[i][2] * 0.95), 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			t.tween_callback(n.queue_free)
	await g.wait(3.8)
	g.cam_back()


## It's got the legs for it. It's always had the legs for it.
func _paddle() -> void:
	if g.robot or _wader == null: return
	g.cam(Vector3(58, 3, 26), 40.0)
	var spots := [Vector3(62, 0, 19), Vector3(53, 0, 23), Vector3(44, 0, 18), Vector3(48, 0, 24), Vector3(57, 0, 19), Vector3(64, 0, 24), Vector3(70, 0, 22.6)]
	var y := _wader.position.y
	for i in spots.size():
		var from := _wader.position
		var to: Vector3 = spots[i] + Vector3(0, y, 0)
		var t := _wader.create_tween()
		var turn := lerp_angle(_wader.rotation.y, atan2(to.x - from.x, to.z - from.z) if i < 6 else deg_to_rad(24), 1.0)
		t.tween_method(func(k: float) -> void:
			_wader.position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 2.2
			_wader.rotation.y = lerpf(_wader.rotation.y, turn, 0.2)
			_wader.rotation.z = sin(k * TAU) * 0.1, 0.0, 1.0, 0.62)
		await t.finished
		Sound.play("splash", -5.0, 0.6 + (i % 2) * 0.12)
		Sound.play("ding", -8.0, [1.0, 1.25, 1.5, 1.25, 1.5, 1.9, 1.5][i])
		g.stage.shake = 0.25


func _smashed(_id: String) -> void:
	Sound.play("splash", 0.0, 0.6)
	g.ui.quiet()
	g.cam(at("@The Heron") + Vector3(0, 1.5, 0), 15.0)
	var m: Person = p.folk["Maureen"]
	if m.position.distance_to(you()) > 6.0: # she's come over while you were looking at that
		m.position = p.nearest_free(you() + Vector3(1.9, 0, 0.4))
		p.things["@Maureen"].at = m.position
		m.face_to(you())
	await g.talk(["The heron puts its foot down. It puts the other one down."] + (["It goes right through the marsh, end to end, with its knees up."] if g.robot else []))
	await _paddle()
	await g.talk(["It's singing. It doesn't chip."])
	g.cam_back()
	await g.talk([["Maureen", "Look at it. Look at it go."], ["Maureen", "I kept it so still. I thought that's what looking after something was."],
		["Maureen", "Is there any of that tea?"], "There isn't a cup left. You have it out of the lid. She goes first, and it goes down her cardigan, and she doesn't even look."])
	after("china_smash")


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
