class_name MountainChoir
extends Dream
## Room 1. Mavis thinks she's in a band. She's in front of one, and every one of them's a mountain.

var _t := 0.0
var _rows: Array = []
var _sing := 0.0
const AT := [[14.0, 9.0, 17.0], [33.0, 7.0, 21.0], [55.0, 8.0, 19.0], [76.0, 10.0, 16.0]]


func _init() -> void:
	key = "choir"
	room = 1
	guest = "Mavis"
	called = "The Mountain Choir"


func steps() -> Array:
	return [
		{"id": "mavis", "goal": "Find Mavis", "sub": "She's waving. She may be conducting. It's hard to say.", "at": "@Mavis", "do": _mavis},
		{"id": "webs", "goal": "Get the snow out of their ears", "sub": "They've been standing here since the ice. They can't hear the note.", "at": ["web0", "web1", "web2"], "tool": "duster", "do": _web, "no": {"vacuum": "The vacuum's cold, and it's full, and it's gone \"brrr\".", "spray": "Lemon snow. No. Nobody wants that.", "iron": "TSSSS. Now it's an icicle. Now it's an icicle with a grudge."}},
		{"id": "sing", "goal": "Take them through it", "sub": "The music's on the stand.", "at": "stand", "verb": "Tap the stand", "do": _first},
		{"id": "peak", "goal": "See who isn't singing", "sub": "Right at the end. The little one.", "at": "@The Smallest Mountain", "do": _peak},
		{"id": "solo", "goal": "From the top, everybody", "at": "stand", "verb": "Tap the stand", "do": _second},
		{"id": "bed", "goal": "Make the bed", "sub": "Front row. Best seat in the house.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(92, 62, "8a7a78", 12, "8088b8", 0.45, {"bg": Color("122844"), "sun": Color("ffb488"), "se": 0.85, "rot": Vector3(-26, 60, 0), "sat": 1.1}, "choir", 18.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 2}], ["pine", {"n": 1}]]
	p.spots = {"in": Vector3(80, 0, 54)}
	for i in 3: p.mound(46, 40, 13.0 - i * 2.0, 0.3 + i * 0.3, Color(["9a8a84", "7a5a44", "a87850"][i]), [13, 13, 1][i])
	for i in 40: # snow, where it's stopped
		var x := fmod(i * 29.3, 90.0)
		var z := 16.0 + fmod(i * 17.9, 42.0)
		if Vector2(x, z).distance_to(Vector2(46, 40)) > 16.0: p.mound(x, z, 1.6 + (i % 4) * 0.8, 0.12, Color("f0ecf6"), 15)
	_rows = []
	for i in 4:
		_rows.append(add("d_singer", AT[i][0], AT[i][1], [24, 10, -4, -16][i], {"h": AT[i][2], "n": i}, {"id": "singer%d" % i, "name": ["The bass", "The other bass", "The tenor", "The alto"][i], "solid": true}))
		p.things["singer%d" % i].at = Vector3(AT[i][0], 0, AT[i][1] + 7.0)
	for q: Array in [[4, 20, 9, 1], [90, 22, 10, 2], [2, 38, 7, 3]]: add("d_singer", q[0], q[1], 30 if q[0] < 40 else -10, {"h": float(q[2]), "n": q[3], "open": 0.7}, {"solid": true})
	being("The Smallest Mountain", 82.0, 34.0, 20, 1.0); p.block(Vector3(82, 0, 34), Vector3(3, 3, 2)); p.things["@The Smallest Mountain"].reach = 3.0
	for i in 3: add("d_cobweb", [15.4, 35.0, 57.0][i], [17.4, 17.6, 17.6][i], 0, {}, {"id": "web%d" % i, "name": "An earful of snow", "fix": true, "free": true, "s": 1.3, "look": "It's packed in. There's a small bird in it, and it's got a season ticket."}); p.things["web%d" % i].reach = 2.8
	add("d_musicstand", 46, 40.0, 180, {}, {"id": "stand", "name": "The music", "solid": true, "s": 1.2}); p.things["stand"].reach = 2.4
	who("Mavis", 50.4, 43.0, 30)
	for i in 9: add("d_notes", 6.0 + i * 10.0, 22.0 + (i * 7 % 5) * 1.2, 0, {"n": i}, {"s": 1.3})
	for i in 8: add("lamppost", [64, 28, 72, 18, 46, 88, 8, 34][i], [50, 50, 24, 36, 56, 46, 54, 24][i], 0, {}, {"solid": true})
	for i in 10: add("rock", 6.0 + fmod(i * 19.3, 80.0), 47.0 + fmod(i * 5.7, 12.0), i * 40, {}, {"solid": true, "s": 1.4})
	for i in 6: add("waitbench", [36, 41, 46, 51, 56, 61][i], 52.0, 180, {}, {"solid": true})
	bed(40.0, 45.6, 40, "a84a58", true)
	sock(88.4, 56.4)
	lines = {"@Mavis": [[["Mavis", "I'm not sure what I've agreed to, but I've bought the gloves."]]], "@The Smallest Mountain": [[["The Smallest Mountain", "(mouthing the words)"]]], "singer0": ["It's got a voice you feel in your shoes first."], "singer1": ["It says it isn't competing with the other one. It is."], "singer2": ["Its eyes are shut. That's how you know it's good."], "singer3": ["There's a goat on its chin. The goat's moved by it."]}
	fixes = {"@The Smallest Mountain": {"duster": [["The Smallest Mountain", "Hee! Sorry. Sorry, everyone."]]}, "@Mavis": {"vacuum": [["Mavis", "Lovely. What key's it in?"]]}}


func after(id: String) -> void:
	if id == "choir_solo": node("bed").visible = true
	if id.begins_with("choir_webs:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	_sing = move_toward(_sing, 0.0, dt * 0.15)
	for i in _rows.size():
		var k := sin(_t * (0.9 + i * 0.13) + i)
		_rows[i].scale = Vector3(1.0 - k * 0.006, 1.0 + k * (0.012 + _sing * 0.03), 1.0)
	if p.things.has("@The Smallest Mountain"): node("@The Smallest Mountain").scale = Vector3.ONE * (1.0 + sin(_t * 1.6) * 0.02 + _sing * 0.4)


func _mavis(_id: String) -> void:
	g.cam(Vector3(46, 7, 18), 54.0)
	await g.talk(["Room 1 is where the singing's coming from. You'd thought it was the pipes.", "It's mountains. It's a row of them, as big as mountains are, with their eyes shut and their mouths open, holding a note."])
	g.cam_back()
	await g.talk([["Mavis", "Hello, dear! They asked if I'd do it, and I hadn't got my ears in, so I said \"lovely\"."], ["You", "Do what?"], ["Mavis", "Well, I thought it was a raffle."], "The mountains are looking at her. As much as you can with your eyes shut.", ["Mavis", "They've been holding that one note since I got here. I think they're waiting to be told the next one."],
		["Mavis", "Only they can't hear me! I said, \"One, two, three,\" ever so nicely. It's snow. They've got it packed in both sides. My brother was the same, but with him it was chips."]])


func _web(id: String) -> void:
	Sound.play("rustle")
	g.stage.shake = 0.2
	g.bark({"web0": "Out it comes. \"Pardon?\" says the mountain.", "web1": "There was a whole avalanche in there. It's very relieved.", "web2": "\"OH,\" says the tenor. \"There's a TUNE?\""}[id])
	await g.wait(0.6)


func _first(_id: String) -> void:
	await g.talk([["Mavis", "You do it, dear, you've got a stick. I'll hum."], "It's a feather duster. They're all looking at it."])
	await g.play(Small.Choir.new({"head": "Take it from the top", "who": ["The alto", "The tenor", "The bass", "The other bass"], "rounds": [3, 4, 4]}))
	_sing = 1.0
	Sound.play("cheer", -6.0)
	await g.talk(["Something rolls down the valley. It might be thunder. It might be a man clearing his throat with intent.", ["Mavis", "Oh, that's got the hairs up. That's got everybody's hairs up. It's got the MOSS up."], ["Mavis", "There's somebody not singing, though. I had five in the choir at St. Aidan's, and four of them were loud, and I always knew."]])


func _peak(_id: String) -> void:
	await g.talk([["The Smallest Mountain", "I was! I was singing!"], ["You", "Were you?"], ["The Smallest Mountain", "...I was doing the mouth."], ["The Smallest Mountain", "I'm not really a mountain. I'm four hundred feet. I'm a hill with a good coat. They'll HEAR."]])
	var i := await g.ask("You", "(It's got snow on its boots. It's trying to look taller.)", ["\"I've only been doing this a week.\"", "\"They can't hear you. That's why they stopped.\"", "\"Mavis thought it was a raffle.\""])
	await g.talk([["The Smallest Mountain", ["A week? And they let you wave the STICK?", "They stopped... for ME?", "...Did she win?"][i]], ["The Smallest Mountain", "There's a note in the middle nobody does. I hear it every time. I thought everybody could hear it, and they were being polite."], ["You", "I think that one's yours."], ["The Smallest Mountain", "..."], ["The Smallest Mountain", "Will you look at me when it's nearly my turn? Not a big look."]])


func _second(_id: String) -> void:
	await g.play(Small.Choir.new({"head": "Everybody", "who": ["The smallest", "The tenor", "The bass", "The alto"], "rounds": [4, 5, 6], "grow": true}))
	Sound.music("")
	_sing = 1.0
	g.cam(node("@The Smallest Mountain"), 16.0)
	await g.talk(["Then there's the bar where nobody does anything.", "You look at it. Not a big look.", "It sings.", "It's one note, and it's about as wide as a door, and all the others come up underneath it like a floor."])
	Sound.play("win")
	Sound.music("choir")
	_sing = 1.0
	g.stage.shake = 0.9
	g.cam(Vector3(46, 7, 18), 56.0)
	await g.talk(["The snow comes off the pines. The river stops to listen. Somewhere a long way below the river, something very large hums the next line, a bit flat, and doesn't wake up.", ["Mavis", "Who's THAT on the bottom?"], ["You", "I think that's Room 11."], ["Mavis", "Well, he can come again."]])
	g.cam_back()
	await g.talk([["The Smallest Mountain", "Did you HEAR that? That was me! I was the... I did the MIDDLE!"], "The bass doesn't open its eyes. \"Good coat,\" it says.", ["Mavis", "I'm so glad I said lovely. I nearly said no thank you, I've got one."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
