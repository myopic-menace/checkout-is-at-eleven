class_name Luggage
extends Dream
## Room 9. Odette has been to sixty-one countries with one suitcase, and it has some things of hers it's been meaning to give back.

var _t := 0.0
var _still := 0.0
## x, z, w, d, and which way they go. Between them it's a long way down.
const BELTS := [[60, 50, 18, 3, Vector3(-1, 0, 0)], [49, 28, 3, 14, Vector3(0, 0, -1)], [60, 16, 18, 3, Vector3(1, 0, 0)], [86, 28, 3, 16, Vector3(0, 0, 1)], [28, 50, 14, 3, Vector3(-1, 0, 0)]]
const HUB := Vector2(15.5, 49)
const PICNIC := Vector2(16, 14)
const CASES := [["c0", "3a7a8a", "A blue one", "It's full of hotel shampoo. All of it. Every hotel."], ["c1", "c8963a", "A yellow one", "It's got another, smaller case in it, and that one says STOP FOLLOWING ME."], ["hers", "b02a2a", "A red one, with a dent", "."],
	["c3", "6a4a9a", "A purple one", "\"Occupied!\" says the case."], ["c4", "4a8a5a", "A green one", "It's somebody's lawn. Folded."], ["c5", "c8483a", "A red one, no dent", "Red, but it isn't humming. It's reading."], ["c6", "8a6a4a", "A brown one", "It's been going around since 1961. It likes it."]]


func _init() -> void:
	key = "luggage"
	room = 9
	guest = "Odette"
	far_off = ["The Case"] # you're inside it, for some of what it says
	called = "Lost Luggage"


func steps() -> Array:
	return [
		{"id": "odette", "goal": "Find the guest in Room 9", "sub": "Look for somebody checking her watch against her other watch.", "at": "@Odette", "do": _odette},
		{"id": "form", "goal": "Get the claim form stamped", "sub": "Windows A, B and C. The belts go around.", "at": ["desk0", "desk1", "desk2"], "arrow": _window, "do": _stamp},
		{"id": "case", "goal": "Pick out Odette's suitcase", "sub": "Red. A dent in one corner. It hums when it's nervous.", "at": "hers", "hide": true, "arrow": func() -> Variant: return Vector3(HUB.x, 3, HUB.y) if you().distance_to(Vector3(HUB.x, 0, HUB.y)) > 13.0 else null, "verb": "Take this one", "do": _case},
		{"id": "sit", "goal": "Find Odette somewhere to sit", "sub": "There's a blanket under the tree.", "at": "picnic", "verb": "Sit her down", "do": _sit},
		{"id": "nothing", "goal": "Do nothing", "sub": "Just for a bit. Don't touch anything. Stand there.", "start": func() -> void: _still = 0.0, "live": _nothing, "do": _done},
		{"id": "bed", "goal": "Make the bed", "sub": "It's on the lawn. Of course it is.", "at": "bed", "verb": "Make it", "do": _bed}]


func isle(x: int, z: int, w: int, d: int, c: String, pat: int) -> void:
	p.raise(x, z, w, d, 0.0, Color(c), pat)


func build() -> void:
	dreamland(100, 64, "3a3450", 13, "7a6ac0", 0.6, {"bg": Color("120c2a"), "sun": Color("ffc890"), "se": 0.45, "sat": 1.12}, "luggage", 18.0)
	p.beyond = false
	p.low = -6.0
	p.cliff = Color("5a4a7a")
	p.cliff_p = 13
	p.hole(0, 0, 100, 64)
	isle(78, 44, 20, 18, "9a8aa0", 5); isle(42, 42, 18, 18, "7a98a0", 5); isle(42, 10, 18, 18, "b08a78", 5); isle(78, 8, 20, 20, "80a08a", 5); isle(3, 38, 25, 22, "a08a78", 5)
	for b: Array in BELTS: isle(b[0], b[1], b[2], b[3], "2a2a38", 0)
	for b: Array in BELTS:
		var along: bool = b[4].x != 0.0
		add("d_belt", b[0] + b[2] / 2.0, b[1] + b[3] / 2.0, 0 if along else 90, {"w": b[2] if along else b[3], "way": b[4].x if along else -b[4].z})
	p.spots = {"in": Vector3(93, 0, 57), "lawn": Vector3(PICNIC.x + 6, 0, PICNIC.y + 5)}
	if G.step_id in ["luggage_sit", "luggage_nothing", "luggage_done", "luggage_bed"]: p.spots["in"] = p.spots["lawn"] # there's no walking there
	var cs := ["b8483a", "3a7a8a", "c8963a", "6a4a9a", "4a8a5a", "c86a8a", "8a6a4a", "3a5aa0"]
	var i := 0
	for q: Array in [[70, 38, 5, 10], [66, 30, 4, 12], [74, 32, 4, 9], [38, 34, 5, 9], [32, 32, 4, 8], [56, 5, 5, 22], [66, 7, 5, 27], [72, 3, 4, 20], [92, 3, 6, 21], [82, 2, 4, 26], [36, 6, 4, 19], [38, 18, 4, 9], [44, 2, 5, 19], [66, 58, 4, 9], [36, 60, 4, 8], [22, 32, 4, 7], [2, 33, 4, 7], [96, 34, 4, 8], [70, 24, 4, 11], [60, 34, 4, 9], [62, 4, 4, 17], [74, 36, 4, 12]]: # they start a long way down
		add("d_case", q[0], q[1], (i % 3 - 1) * 6, {"c": cs[i % 8], "w": q[2], "h": q[3], "d": q[2] * 0.7, "n": i * 2 + 1, "p": 16 if i % 3 == 1 else 15}, {"y": 1.0})
		i += 1
	who("Odette", 86, 50, 45)
	for q: Array in [[46.5, 45.0, 0], [47.5, 12.6, 1], [92.0, 11.0, 2]]:
		add("d_clerk", q[0], q[1], 20, {"n": q[2], "desk": 1}, {"id": "desk%d" % q[2], "name": "Window " + "ABC"[q[2]], "s": 1.5}); p.things["desk%d" % q[2]].reach = 3.4
	add("d_gate", 41.4, 51.5, 90, {}, {"id": "gate", "name": "A gate", "s": 1.2, "look": "NO FORM, NO LUGGAGE. NO LUGGAGE, NO GATE. NO GATE, SEE WINDOW C."}); p.things["gate"].reach = 2.6
	for q: Array in [[80, 46], [96, 47], [58, 44], [44, 58], [58, 12], [44, 26], [80, 26], [96, 26], [26, 40], [5, 40]]: p.put("lamppost", q[0], q[1], 0, {}, {"solid": true})
	add("d_tag", 88, 46, 12, {"t": "LOST"}, {"s": 1.8}); add("d_tag", 54, 24, 8, {"t": "LOSTER"}, {"s": 1.8}); add("d_tag", 22, 42, 8, {"t": "FOUND?"}, {"s": 1.8})
	for q: Array in [[82, 58], [56, 57], [56, 14], [80, 12]]: add("waitbench", q[0], q[1], 30, {}, {"solid": true})
	add("d_board", 85, 9.4, 0, {}, {"id": "board", "name": "Departures", "s": 1.6}); p.things["board"].reach = 3.6
	being("The Case", 53, 48, 60, 1.4)
	add("suitcase", 95, 53, 20, {}, {"solid": true}); add("suitcase", 80, 60, 70, {}, {"solid": true})
	add("d_carousel", HUB.x, HUB.y, 0)
	p.block(Vector3(HUB.x, 0, HUB.y), Vector3(10, 1, 3.4))
	for k in CASES.size():
		var c: Array = CASES[k]
		add("d_case", HUB.x, HUB.y, 0, {"c": c[1], "w": 1.7, "h": 1.4, "d": 1.0, "n": k * 2 + 1, "dent": c[0] == "hers"}, {"id": c[0], "name": c[2], "look": c[3], "y": 0.2, "free": true})
		p.things[c[0]].reach = 2.3
	# a Sunday, some time ago
	isle(3, 3, 26, 22, "7ac05a", 6)
	add("tree", PICNIC.x - 4, PICNIC.y - 4, 0, {"n": 1}, {"s": 2.6, "solid": true}); add("d_picnic", PICNIC.x, PICNIC.y, 20, {}, {"id": "picnic", "name": "A blanket", "free": true}); p.things["picnic"].reach = 2.6
	for k in 25: add("picket", 4.0 + k, 4.0, 0, {}, {})
	for k in 12: add("flowerbed", 4.8 + k * 2.1, 4.8, 0, {}, {}) # all along the fence
	add("swing", 24, 8, 30, {}, {"solid": true}); add("birdbath", 9, 20, 0, {}, {"solid": true}); add("d_cat", 20.2, 15.4, 30, {}, {"id": "cat", "name": "A cat"})
	add("d_sun", 6, 5, 45, {}, {"y": 9.0}); add("bulb", 16, 14, 0, {"lc": "ffe8a0", "e": 3.0, "r": 20.0}, {"y": 7.0})
	bed(24, 19, 0, "ffe08a", true)
	soap("soap_shell", 93.0, 24.0)
	lines = {"@Odette": [[["Odette", "I've got a connection in ten minutes. I've always got a connection in ten minutes."]]], "@The Case": [[["The Case", "Not me. I'm carry-on."]], [["The Case", "I've been waiting for my person since the summer. I expect there's a line."]]],
		"board": ["LISBON: BOARDING. LISBON: BOARDED. LISBON: BORED. YAWNING GAP: ON TIME."], "cat": ["It's asleep. It's been asleep since 1989."], "picnic": ["Lemonade, two plates, one crossword, four across missing."]}
	_still = 0.0


func after(id: String) -> void:
	match id:
		"luggage_form": gone("gate")
		"luggage_case":
			p.folk["Odette"].position = Vector3(PICNIC.x + 4.6, 0, PICNIC.y + 2.0)
			p.light = {"bg": Color("8ab8d8"), "sun": Color("fff0c0"), "se": 1.1, "sat": 1.18}
			p.tune = "title"
			if g.place == p: g.stage.relight()
		"luggage_sit":
			p.folk["Odette"].position = Vector3(PICNIC.x + 0.3, 0, PICNIC.y + 0.2)
			p.folk["Odette"].pose = "ground"
		"luggage_nothing": node("bed").visible = true


## She's back in the terminal, and so's the bed. She likes to watch other people run.
func again() -> void:
	p.folk["Odette"].position = Vector3(86, 0, 50)
	p.folk["Odette"].pose = "stand"
	node("bed").position = Vector3(91.0, 0, 48.0)
	p.things["bed"].at = Vector3(91.0, 0, 48.0)


func tick(dt: float) -> void:
	if g.busy == 0 or you().distance_to(Vector3(HUB.x, 0, HUB.y)) > 13.0: _t += dt # it waits while you've got a hand on one
	for k in CASES.size():
		if not p.things.has(CASES[k][0]): continue
		var a := k * TAU / CASES.size() + _t * 0.16
		var n := node(CASES[k][0])
		n.position = Vector3(HUB.x + cos(a) * 8.75, 0.2, HUB.y + sin(a) * 4.65)
		n.rotation.y = sin(a * 3.0) * 0.4
		p.things[CASES[k][0]].at = n.position * Vector3(1, 0, 1)
	g.push = Vector3.ZERO
	if g.busy == 0:
		for b: Array in BELTS:
			if Rect2(b[0], b[1], b[2], b[3]).has_point(Vector2(you().x, you().z)): g.push = b[4] * 2.0


func _odette(_id: String) -> void:
	g.cam(Vector3(66, 2, 32), 44.0)
	await g.talk(["Room 9 has a line. The line has a gift shop."])
	g.cam_back()
	await g.talk([["Odette", "Are you staff? Finally. They've lost my case."], ["You", "What's in it?"], ["Odette", "Everything. Sixty-one countries. I've got a flight to Lisbon, and then one to somewhere after Lisbon, and I can't go without it. I never go without it."], ["You", "What was the best one?"], ["Odette", "The best what?"], ["You", "Country."],
		["Odette", "...I'd have to look at the photographs. I was mostly taking the photographs."], ["Odette", "It's red. It's got a dent in the corner. It hums when it's nervous. They've given me this form, and it's got three empty boxes on it."]])


## A, then B, then C: it's the way the belts go. Backward's twice the walk.
func _window() -> Vector3:
	for i in 3: if not G.did("luggage_form:desk%d" % i): return at("desk%d" % i) + Vector3(0, 4.2, 0)
	return at("desk2")


func _stamp(id: String) -> void:
	await g.talk({"desk0": [["The Clerk", "Window A. Is this about a lost item, or a lost idea?"], ["You", "A suitcase."], ["The Clerk", "Suitcases are Window A. This is Window A. I'll need to see the suitcase."], ["You", "It's lost."], ["The Clerk", "Then how do I know it's a suitcase?"], ["You", "...It hums."], ["The Clerk", "Oh, that one. Bless its heart."]],
		"desk1": [["The Clerk", "Window B. Good morning. We haven't met."], ["You", "You were just at another window. You've got a mustache on."], ["The Clerk", "I have always had this mustache."], "It's a pine needle. It's coming off on one side.", ["The Clerk", "Reason for travel?"], ["You", "I'm the housekeeper."], ["The Clerk", "\"Fleeing\". Lovely."]],
		"desk2": [["The Clerk", "Window C. Final checks. Has anyone given you anything to carry?"], ["You", "A small moon. It was on the cart when I got it."], ["The Clerk", "Did you pack your dreams yourself?"], ["You", "They're not mine. I do the beds."], ["The Clerk", "They all say that. Between us: when did she last unpack it?"], ["You", "I don't think she ever has."], ["The Clerk", "No. That's what it's humming about."]]}[id])
	Sound.play("stamp")
	g.bark("STAMP.", node(id), 3.4)


func _case(_id: String) -> void:
	await g.talk(["It stops humming. It's been waiting for somebody to put a hand on it.", ["The Case", "Is she mad?"], ["You", "She's in a hurry."], ["The Case", "She's always in a hurry. I've got something of hers. I've been trying to give it back since 1998. Would you... could you open me?"], "Click. Click.", "It's a good deal bigger inside. There's a smell of cut grass."])
	Sound.play("whoosh")
	await g.ui.fade(1.0, 0.6, Color("fffbe0"))
	after("luggage_case")
	Sound.music("title")
	g.put_you(p.spots["lawn"], 225)
	p.folk["Odette"].turn(deg_to_rad(200), true)
	await g.ui.fade(0.0, 0.8, Color("fffbe0"))
	await g.talk([["Odette", "What is this? This isn't Lisbon."], ["The Case", "It's an afternoon. A Sunday one. You folded it up very small and said you'd use it when you had the time."], ["Odette", "...That's my garden. That's... is that Marmalade?"], "A cat, asleep, doesn't look up.", ["Odette", "What do we do here?"]])


func _sit(_id: String) -> void:
	after("luggage_sit")
	await g.talk([["Odette", "I'll just perch. I've got a..."], ["Odette", "...There's no departures board."], ["You", "No."]])
	var i := await g.ask("Odette", "Then how do I know when it's over?", ["\"You sit there till it is.\"", "\"Somebody gets cold, usually.\"", "\"An ant comes.\""])
	G.flags["said_luggage"] = i
	await g.talk([[["Odette", "That's dreadful."]], [["Odette", "And then we leave?"], ["You", "Then somebody goes and gets a cardigan."], ["Odette", "And then we leave?"], ["You", "Then you've got a cardigan."]], [["Odette", "Is there a schedule?"], ["You", "There's an ant."], "She looks at her watch. She looks at the blanket.", ["Odette", "He's early."]]][i]
		+ [["Odette", "Will you do it as well? I don't want to be the only one."]])


func _nothing(dt: float) -> bool:
	if you().distance_to(Vector3(PICNIC.x, 0, PICNIC.y)) > 14.0: return false
	if g.you.speed > 0.05:
		if _still > 1.0: g.bark("You're doing something, dear.", p.folk["Odette"], 1.6)
		_still = 0.0
	var was := _still
	_still += dt * (1.0 if g.robot == null else 8.0)
	for q: Array in [[2.0, "A bee goes by. It isn't on its way anywhere."], [5.0, "The shade moves over a bit."], [8.0, "Somebody, a few gardens away, stops mowing."]]:
		if was < q[0] and _still >= q[0]: g.bark(q[1])
	return _still > 11.0


func _done(_id: String) -> void:
	await g.talk([["Odette", "Do you know, I can hear a radio. It's playing something awful."], ["Odette", "It's marvelous."], ["Odette", "Sixty-one countries, and I left the best bit in the lid."], ["The Case", "I kept it ironed."], ["Odette", "Four across is \"stay\"."]])


func _bed(_id: String) -> void:
	g.push = Vector3.ZERO
	await tuck(func() -> void: await s.days.out_of(key))
