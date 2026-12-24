class_name Train
extends Dream
## Room 6. The Night Train. Dotty's never once been awake for her stop.

var _t := 0.0
var _pace := 9.0 # how fast the hills go by
var _hills: Array = []
const LONG := 132.0
const Z := 20.0


func _init() -> void:
	key = "train"
	room = 6
	guest = "Dotty"
	called = "The Night Train"


func steps() -> Array:
	return [
		{"id": "dotty", "goal": "Find Dotty", "sub": "Back carriage. Mind the gap.", "at": "@Dotty", "do": _dotty},
		{"id": "sheep", "goal": "Check the tickets", "sub": "They're sheep. They're supposed to be counted, and nobody's stayed up.", "at": ["sheep1", "sheep2", "sheep3", "sheep4", "sheep5"], "verb": "Tickets, please", "do": _ticket},
		{"id": "lamps", "goal": "Dust the lamps", "sub": "There's a tunnel coming. It's the kind with something in it.", "at": ["lamp0", "lamp1", "lamp2"], "tool": "duster", "start": _dark, "do": _lamp, "no": {"vacuum": "The dark went up the hose. More dark came.", "spray": "It hissed. Lamps don't like that.", "iron": "A warm lamp. Still not a light one."}},
		{"id": "fire", "goal": "See to the engine", "sub": "It runs on feathers, and it's running low.", "at": "firebox", "verb": "Shovel", "do": _fire},
		{"id": "driver", "goal": "Talk to The Driver", "sub": "Somebody very small is driving this.", "at": "@The Eleventh Sheep", "do": _driver},
		{"id": "count", "goal": "Take The Driver to Dotty", "sub": "All the way back down the train.", "at": "@Dotty", "do": _count},
		{"id": "bed", "goal": "Make the bed", "sub": "Bottom bunk, by the window.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(116, 40, "3a2a3a", 0, "7a78b0", 0.5, {"bg": Color("10243a"), "sun": Color("ffb070"), "se": 0.9, "rot": Vector3(-24, 60, 0), "sat": 1.12}, "train", 15.0)
	p.beyond = false
	p.spots = {"in": Vector3(8, 0, 21)}
	p.hole(0, 0, 116, 40)
	var reds := ["a8323a", "2a6a62", "b8782a", "3a4a8a", "8a3a5a"]
	for i in 5:
		p.raise(4 + i * 20, 17, 18, 6, 0.0, Color("7a4030"), 4)
		add("d_carriage", 13 + i * 20.0, Z, 0, {"c": reds[i], "w": 18.0})
		p.block(Vector3(13 + i * 20.0, 0, 16.7), Vector3(18, 4, 0.4))
		if i < 4: p.raise(22 + i * 20, 19, 2, 2, 0.0, Color("8a8a98"), 14)
	p.raise(102, 17, 4, 6, 0.0, Color("4a4450"), 14)
	add("d_loco", 114, 20.0, 0, {}, {"s": 0.95, "y": -1.2, "free": true, "id": "loco", "name": "The engine"})
	node("loco").position.y = -1.2; p.things["loco"].at = Vector3(105.4, 0, 20.4)
	# the back carriage is hers
	for i in 3: add("d_berth", 14.6 + i * 2.8, 18.0, 0, {"c": ["b84a5a", "4a7a9a", "c89a4a"][i]}, {"solid": true})
	who("Dotty", 11.6, 20.6, 60)
	bed(18.6, 21.0, 90, "a890e0", true)
	add("suitcase", 6.0, 18.4, 0, {}, {"id": "trunk", "name": "A trunk", "s": 1.4, "solid": true})
	# a dining car, a lounge, and one that's mostly plants
	for i in 3:
		add("table", 27.4 + i * 5.4, 18.4, 0, {}, {"solid": true}); add("d_dinerchair", 25.9 + i * 5.4, 18.4, 90); add("d_dinerchair", 28.9 + i * 5.4, 18.4, 270)
		add("couch", 48.0 + i * 5.6, 18.0, 0, {"c": ["a83a4a", "c8a04a", "3a7a72"][i]}, {"solid": true})
		add("plant", 66.0 + i * 5.6, 18.0, i * 40, {}, {"s": 1.7, "solid": true})
	add("piano", 56.6, 21.9, 180, {}, {"id": "piano", "name": "A piano", "solid": true})
	for i in 4: add("d_basket", 86.0 + i * 3.8, 18.2, i * 30, {"n": i + 1}, {"solid": true})
	var spot := [[30.2, 20.8, 1, 30], [38.6, 21.6, 2, 60], [51.0, 20.6, 3, 45], [70.0, 21.0, 0, 20], [78.8, 20.4, 2, 70]]
	for i in 5: add("d_sheep", spot[i][0], spot[i][1], spot[i][3], {"n": i + 1, "hat": spot[i][2]}, {"id": "sheep%d" % (i + 1), "name": "Sheep %d" % (i + 1), "free": true, "s": 1.2, "look": "Sheep %d nods. It's been counted." % (i + 1)})
	for i in 3: add("d_glimlamp", [33.6, 60.8, 90.8][i], [22.0, 18.0, 21.8][i], 0, {}, {"id": "lamp%d" % i, "name": "A dusty lamp", "fix": true, "free": true, "s": 1.3, "look": "It's got a hundred years of dream on it."})
	for i in 3: add("d_glimlamp", [33.6, 60.8, 90.8][i], [22.0, 18.0, 21.8][i], 0, {"lit": 1}, {"id": "lit%d" % i, "name": "A lamp", "free": true, "s": 1.3}).visible = false
	add("stove", 102.7, 17.9, 0, {}, {"id": "firebox", "name": "The firebox", "s": 1.3, "solid": true}); p.things["firebox"].reach = 2.4
	being("The Eleventh Sheep", 103.0, 21.2, 45, 1.0)
	sock(99.6, 22.2)
	# and the country it goes through, which is mostly bedding
	_hills = []
	for i in 11: _hills.append([add("d_quilthill", 0, [-7.0, -14.0][i % 2], 0, {"n": i, "w": [22.0, 30.0][i % 2], "h": [11.0, 19.0][i % 2]}, {"y": 9.0 - 14.0}), i * LONG / 11.0, [1.0, 0.7][i % 2]])
	for i in 5: _hills.append([add("d_hugepillow", 0, -21.0, i * 7 - 14, {"roll": i * 5.0 - 10.0}, {"y": 9.0 + 2.0, "s": 1.5}), i * LONG / 5.0, 0.45])
	for i in 14: _hills.append([add("d_quilthill", 0, 39.0 + (i % 3) * 2, 0, {"n": i + 2, "w": 15.0, "h": 6.0}, {"y": 9.0 - 9.0}), i * LONG / 14.0, 1.35])
	for i in 16: _hills.append([add("pine", 0, 5.0 + (i % 3) * 2.4, 0, {"n": i % 3}, {"y": 9.0 - 6.6, "s": 1.6}), i * LONG / 16.0, 1.15])
	for q: Array in _hills: q[0].set_meta("keep", true)
	lines = {"@Dotty": [[["Dotty", "Is it my stop? It's never my stop."]]], "@The Eleventh Sheep": [[["The Eleventh Sheep", "Shh. I'm driving. I think."]]], "loco": ["She's got a brass plate. THE FORTY WINKS."],
		"trunk": ["It's got labels from every town on the line. They've all been stuck on by somebody else, while she was asleep."], "piano": ["It plays the first half of a lullaby. It's never been asked for the second."]}
	fixes = {"@Dotty": {"duster": [["Dotty", "Ooh! Do the back of the mask!"]]}, "@The Eleventh Sheep": {"iron": [["The Eleventh Sheep", "You can't iron wool that's ON somebody!"]]}}
	_pace = 9.0


func after(id: String) -> void:
	match id:
		"train_lamps":
			p.glow = 0.5
			if g.place == p: g.stage.relight()
		"train_driver":
			if p.things.has("@The Eleventh Sheep"): p.remove("@The Eleventh Sheep")
		"train_count":
			_pace = 0.0
			being("The Eleventh Sheep", 13.4, 22.0, 20, 1.0)
			node("bed").visible = true
	if id.begins_with("train_lamps:"):
		var k := id.right(1)
		if p.things.has("lamp" + k):
			p.remove("lamp" + k)
			node("lit" + k).visible = true


func tick(dt: float) -> void:
	_t += dt
	for q: Array in _hills:
		q[1] = fposmod(q[1] - dt * _pace * q[2], LONG)
		var n: Node3D = q[0]
		n.position.x = q[1] - 8.0
	if _pace > 1.0:
		g.stage.shake = maxf(g.stage.shake, 0.015)
		if fmod(_t, 1.36) < dt: Sound.play("tick", -20.0, 0.5)


func _dotty(_id: String) -> void:
	Sound.play("whistle", -4.0)
	g.cam(Vector3(30, 6, 6), 38.0)
	await g.talk(["Room 6's window usually has a parking lot in it. Now it's got hills going by, and somebody's quilted them."])
	g.cam_back()
	await g.talk([["Dotty", "Is that the conductor? I can't see you, dear, I've got my mask on. I've always got my mask on."], ["You", "Where are you going?"], ["Dotty", "HOME, I think. I've had the ticket fifty years. But I'm such a good sleeper, you see. I get in, I put my feet up, and I wake at the end of the line."],
		["Dotty", "Every time. Schools. Jobs. A very nice man in Delaware. \"Dotty, you slept right through it!\""], ["Dotty", "So I thought, this time I'll sit UP. And then the sheep got on."], ["You", "Sheep?"], ["Dotty", "They want counting. They will NOT settle until they're counted. And if I count them, dear, I'll go straight OFF."], ["You", "I'll do the tickets."]])


func _ticket(id: String) -> void:
	Sound.play("baa", -4.0, 0.8 + int(id.right(1)) * 0.09)
	await g.talk({"sheep1": ["Its ticket says ONE.", "It's framed. It'd like you to know it's always first."],
		"sheep2": ["Its ticket says TWO. It's in a straw hat. It's going to a wedding.", ["Sheep 2", "It's ONE'S wedding. It's always about One."]],
		"sheep3": ["This one has jumped the sofa eleven times since you came in.", ["Sheep 3", "It's a fence. Don't tell me it's a sofa. I've trained."]],
		"sheep4": ["It hasn't got a ticket. It's got a note from Three."],
		"sheep5": ["Its ticket says FIVE, and then, in small letters, AND THAT'S USUALLY IT.", ["Sheep 5", "They drop off about here, mostly. I've never met Six. I've heard of Six."], ["You", "How many of you are there?"], ["Sheep 5", "There's a story about an ELEVEN."], ["Sheep 5", "But that's just what you tell lambs."]]}[id])


func _dark() -> void:
	if p.glow < 0.2: return
	p.glow = 0.14
	g.stage.relight()
	Sound.play("whistle", -6.0, 0.8)
	Sound.play("whoosh")
	if g.robot == null: g.bark("Who turned the hills off?")


func _lamp(id: String) -> void:
	Sound.play("flutter")
	g.bark(["It sneezes, and lights.", "There's a moth asleep in it. It's got a ticket.", "On. And there was something in the tunnel. It was a tablecloth."][clampi(so_many("train_lamps"), 0, 2)])
	after("train_lamps:" + id)
	await g.wait(0.5)


func _fire(_id: String) -> void:
	await g.talk(["The boiler's full of goose down. It says 0 WINKS and there's a needle, and the needle's lying down."])
	await g.play(Mini.Timing.new({"title": "Forty winks", "yes": "WHOOMPH.", "no": "Pff.", "rounds": [["Shovel in ten winks", 0.26, 1.1], ["And a duvet", 0.2, 1.35], ["Now the good pillow", 0.16, 1.6]]}))
	Sound.play("whistle")
	_pace = 13.0
	g.stage.shake = 0.6
	await g.talk(["Feathers come out of the chimney and turn into geese. That's how it's meant to work, probably.", "Somebody up front says thank you. It's a very small voice. \"I couldn't reach the shovel!\""])


func _driver(_id: String) -> void:
	await g.talk([["The Eleventh Sheep", "Are you a passenger? Passengers aren't allowed up here. I don't know. Nobody's ever come."], "It's got a hat on that says DRIVER. The hat's upside down. The ticket round its neck says ELEVEN.", ["You", "You're Eleven."],
		["The Eleventh Sheep", "You've HEARD of me?"], ["The Eleventh Sheep", "I wait, you know. Every night. I get up on the fence and I do my stretches. One, two, three, and by six or seven they're always snoring."], ["The Eleventh Sheep", "I've never jumped. Not once. So I came and drove the train. It's the last job before you get to the end."],
		["You", "Do you know which stop is Dotty's?"], ["The Eleventh Sheep", "Oh yes. It's the one just after me."], ["You", "...Come on. Bring your hat."]])


func _count(_id: String) -> void:
	Sound.play("baa", -2.0, 1.4)
	await g.talk([["Dotty", "Who's this? This one's got a hat on. I can feel a hat."], ["You", "Dotty, take your mask off, and count."], ["Dotty", "I'll go straight off, dear."], ["You", "Go on. I'll sit here."], "She pushes the mask up. She's got very blue eyes. The sheep line up along the hallway, and nobody pushes.",
		["Dotty", "One. Two. In the hat, very smart. Three. Oh, well JUMPED."], ["Dotty", "Four... five... mmm... sixsev..."], ["The Eleventh Sheep", "(very quietly) It's fine. It's fine, I'm used to it."], ["Dotty", "...No. NO. Eight! NINE! TEN!"], ["Dotty", "And who are YOU, you beautiful creature?"], ["The Eleventh Sheep", "ELEVEN!!!"]])
	Sound.play("win")
	_pace = 5.0
	await g.wait(0.5)
	Sound.play("whistle", -4.0, 0.9)
	var t := g.create_tween()
	t.tween_property(self, "_pace", 0.0, 1.4 if g.robot == null else 0.01)
	g.stage.shake = 0.6
	await g.talk(["It jumps. It jumps like somebody who's been practicing since the beginning of time.", "And the train slows down, and sighs, and stops.", ["Dotty", "Which stop is it? Don't tell me. I'm going to LOOK."], "There's a platform, a bench and a lamp. The sign says HERE.", ["Dotty", "Well, I've been asleep right through it. For FIFTY YEARS."], ["Dotty", "Would you make up the bunk, dear? I won't be needing it. But that lamb's been on since the dawn of time."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
