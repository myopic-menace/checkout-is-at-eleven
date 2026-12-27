class_name StayFog
extends Cabin
## Cabin B, on alternate stays. Mrs. Fog. She only comes in for the lights.

const RIDERS := {0: ["d_mitten", {"face": 1}, 0.55], 1: ["d_clerk", {}, 0.45], 3: ["d_littlemoon", {}, 0.5]} # by boat. The other one's just out
const BOATS := [Vector2(20, 24), Vector2(38, 12), Vector2(62, 18), Vector2(74, 34)]
const HORNS := [Vector2(14, 34), Vector2(48, 22), Vector2(72, 24)]
const HOUSES := [Vector2(20, 52), Vector2(38, 54), Vector2(66, 52)]
var _t := 0.0
var _toot := 0.0
var _puffs: Array = []


func _init() -> void:
	key = "fog"
	guest = "Mrs. Fog"
	titles = ["The Harbor", "Getting the Horn", "A Good Likeness", "The Harbor, again"]
	stand = [72.0, 56.4, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find Mrs. Fog", "sub": "She's everywhere. The top bit's by the lamp.", "at": "@Mrs. Fog", "do": _hello},
		{"id": "boats", "goal": "Find four boats", "sub": "You can't see them. They'll toot. Follow the toot.", "at": ["boat0", "boat1", "boat2", "boat3"], "hide": true, "arrow": _tooting, "verb": "Turn it around", "do": _boat},
		{"id": "ask", "goal": "Tell Mrs. Fog they're found", "at": "@Mrs. Fog", "do": _ask}], [
		{"id": "hello1", "goal": "See how Mrs. Fog is", "at": "@Mrs. Fog", "do": _hello1},
		{"id": "horns", "goal": "Have a word with the horns", "sub": "Three of them. They're not being very nice.", "at": ["horn0", "horn1", "horn2"], "do": _horn},
		{"id": "tune", "goal": "Teach the horns something better", "at": "horn1", "verb": "From the top", "do": _tune},
		{"id": "in", "goal": "Tell Mrs. Fog she can come in", "at": "@Mrs. Fog", "do": _come_in}], [
		{"id": "hello2", "goal": "See how Mrs. Fog is", "sub": "She's looking for something in her purse.", "at": "@Mrs. Fog", "do": _hello2},
		{"id": "give", "goal": "Take back what she's been minding", "sub": "One to each door along the front.", "at": ["house0", "house1", "house2"], "verb": "Knock", "do": _give},
		{"id": "paint", "goal": "Ask The Painter", "sub": "She's a gull. She's got a beret. She's a very good gull.", "at": "@The Painter", "do": _paint},
		{"id": "show", "goal": "Show Mrs. Fog", "at": "@Mrs. Fog", "do": _show}], []][ch]


func build() -> void:
	dreamland(86, 64, "a8b0b8", 13, "90a8c0", 0.56, {"bg": Color("5a7088"), "sun": Color("e8f0ff"), "se": 0.35, "rot": Vector3(-50, 30, 0), "sat": 0.96}, "tide", 16.0)
	p.spots = {"in": Vector3(44, 0, 56)}
	# the sea's dry, or it's asleep: you can walk on it
	p.ground(0, 0, 86, 42, Color("5a8aa0"), 19)
	p.ground(0, 42, 86, 3, Color("8a7058"), 1)
	for i in 3: add("m_jetty", [12.0, 46.0, 76.0][i], 38.6, 90, {"w": 7.0})
	add("m_ferry", 54.0, 32.0, 20, {}, {"id": "ferry", "name": "The ferry", "solid": true, "look": "It's got its eyes shut. It says it isn't lost. It says it's having a think."})
	for i in 4:
		if ch == 0: add("d_paperboat", BOATS[i].x, BOATS[i].y, [30, 60, 45, 35][i], {}, {"id": "boat%d" % i, "name": "A small boat", "free": true, "s": 1.7})
		if ch == 0 and RIDERS.has(i): _aboard(node("boat%d" % i), RIDERS[i])
		else: add("d_paperboat", [24.0, 30.0, 64.0, 69.0][i], 39.0, i * 80, {}, {"s": 1.5})
	for i in 3:
		add("m_horn", HORNS[i].x, HORNS[i].y, [40, 0, -40][i], {"c": ["e8a03a", "d8584e", "50b0a0"][i]}, {"id": "horn%d" % i, "name": "A foghorn", "solid": true, "s": 1.4, "look": "It's pointed right at her."})
		p.things["horn%d" % i].reach = 3.0
	for i in 7:
		var n := [1, 3, 5].find(i)
		var x: float = HOUSES[n].x if n >= 0 else [6.0, 0.0, 29.0, 0.0, 52.0, 0.0, 79.0][i]
		add("m_hutch", x, 57.0, 0, {"n": i * 2}, {"id": "house%d" % n if n >= 0 else "home%d" % i, "name": "A house on the front", "solid": true, "s": 1.5, "look": "The curtains are shut. There's a gap in them, and somebody's in the gap."})
		p.things["house%d" % n if n >= 0 else "home%d" % i].reach = 3.4
	for i in 5: add("m_postlamp", 14.0 + i * 15.0, 47.0, 0, {"n": 1}, {"solid": true})
	me("Mrs. Fog", 40.0, 47.4, 30, 1.5, {})
	if ch == 2:
		me("The Painter", 60.0, 48.4, 300, 1.6, {"n": 1})
		add("m_easel", 62.0, 49.4, 300, {}, {"id": "easel", "name": "The easel", "solid": true, "look": "It's blank. It's got \"VIEW, ALLEGEDLY\" written on the back."})
	_puffs = []
	for i in 34: _puffs.append(add("d_steam", 4.0 + fmod(i * 19.7, 78.0), 4.0 + fmod(i * 11.9, 36.0), i * 40, {}, {"s": 1.6, "y": 0.0}))
	bed(74.0, 49.0, 0, "c05a7a")
	lines = {"@Mrs. Fog": [[["Mrs. Fog", "I'm sorry, dear, am I in your way? I'm in everybody's way. I'm in most of Tuesday."]]], "@The Painter": [[["The Painter", "Hold still. No, not you. The sea."]]]}
	fixes = {"@Mrs. Fog": {"vacuum": [["Mrs. Fog", "Ooh! That's my elbow. That's my other elbow."], "You put her back. Most of her."], "iron": [["Mrs. Fog", "You are kind. I do crease, around the headlands."]]}}


func put_right(id: String) -> void:
	if id.begins_with("boats:"):
		var i := int(id.right(1))
		if p.things.has("boat%d" % i):
			var n := node("boat%d" % i)
			p.things.erase("boat%d" % i)
			n.visible = true
			slide(n, Vector3([24.0, 30.0, 64.0, 69.0][i], 0, 39.0), 2.2)
	if id == "show": me("Mrs. Fog", 48.0, 49.0, 30, 1.7, {})


func tick(dt: float) -> void:
	_t += dt
	for i in _puffs.size():
		if is_instance_valid(_puffs[i]): _puffs[i].position.x += sin(_t * 0.3 + i) * dt * 0.5
	if ch != 0: return
	var near := INF
	for i in 4:
		var n := node("boat%d" % i)
		if n == null: continue
		var far := flat(n.position).distance_to(flat(you()))
		n.visible = far < 7.0
		near = minf(near, far)
	if G.step_id != "v_fog_boats" or g.busy > 0: return
	_toot -= dt
	if _toot <= 0.0:
		_toot = 4.2
		Sound.play("honk", clampf(-4.0 - near * 0.4, -24.0, -4.0), 1.3)


## Where it came from, while it's still in the air.
func _tooting() -> Variant:
	if _toot < 2.4 and g.robot == null: return null
	var best := INF
	var to: Variant = null
	for i in 4:
		var n := node("boat%d" % i)
		if n and flat(n.position).distance_to(you()) < best:
			best = flat(n.position).distance_to(you())
			to = flat(n.position) + Vector3(0, 2.0, 0)
	return to


func _hello(_id: String) -> void:
	await g.talk(["It's a harbor. You think. There's a lamp, and a bit of rail, and after that it's all very soft."])
	await g.talk([["Mrs. Fog", "Is that somebody? Don't get up. Oh, you're up. I'll go around you."], ["You", "Are you... all of this?"], ["Mrs. Fog", "I'm afraid so. I do spread. It's Mrs. Fog. I only popped in."], ["Mrs. Fog", "They don't like it when I come. They shut the curtains. They go \"oh, she's rolled in\"."],
		["You", "Why do you come, then?"], ["Mrs. Fog", "..."], ["Mrs. Fog", "Would you find the little boats for me, dear? There's four. I've got them somewhere. I'd never forgive myself."]])


func _aboard(boat: Node3D, q: Array) -> void:
	var n := Kit.prop(q[0], q[1])
	n.scale = Vector3.ONE * q[2]
	n.position = Vector3(-0.6, 0.25 if q[0] != "d_littlemoon" else 0.5, 0.1)
	n.rotation.y = PI / 4 - boat.rotation.y
	for l: Light3D in n.find_children("*", "Light3D", true, false): l.light_energy *= 0.25 # it's white paper
	boat.add_child(n)


func _boat(id: String) -> void:
	Sound.play("splash", -8.0)
	var boat := node(id)
	var in_the_way := _puffs.filter(func(q: Variant) -> bool: return is_instance_valid(q) and flat(q.position - boat.position).length() < 12.0)
	for q: Node3D in in_the_way: grow(q, 0.05, 0.6) # it thins, for as long as it takes to see who's in there
	slide(boat, boat.position + Vector3(1.5, 0, -1.1), 0.8) # out from behind you
	await g.wait(0.6)
	await g.talk({"boat0": [["The Left Mitten", "Is that land? It's very woolly."], "You point it at the lamps, and give it a push."], "boat1": [["The Clerk", "I have been going around this buoy since Monday. I've filled in a form about it. I gave it to the buoy."]], "boat2": ["There's nobody in this one. It's just having a lovely time.", "You turn it around anyway. It sulks, and goes."],
		"boat3": [["The Moon", "I only came down to see where everybody'd gone."], ["You", "There's fog."], ["The Moon", "Oh, is that who that is? She's lovely. She tucks me in."]]}[id])
	put_right("boats:" + id)
	for q: Node3D in in_the_way: if is_instance_valid(q): grow(q, 1.6, 2.0)


func _ask(_id: String) -> void:
	await g.talk([["You", "Four boats, all in. One of them was the moon."], ["Mrs. Fog", "Oh, that's a weight off. I haven't any. But it is."], ["You", "You didn't say why you come."], ["Mrs. Fog", "It's silly."], ["Mrs. Fog", "It's the lights, dear. I'm out there on the water, and it's all just gray, and it's all just me. And there's a row of little yellow windows."],
		["Mrs. Fog", "I only want to be near them. And then I get there, and I've put them all out."], ["You", "They're not out. They just look softer."], ["Mrs. Fog", "Do they?"], "You both have a look. They do. They look like something you'd remember."])


func _hello1(_id: String) -> void:
	await g.talk([["Mrs. Fog", "I'm not stopping. They've put horns up."], ["You", "What do they say?"], ["Mrs. Fog", "They say..."]])
	Sound.play("honk", -2.0, 0.5)
	await g.talk(["\"GEEEEET OUUUUUT OF IIIIIIT.\"", ["Mrs. Fog", "That."], ["Mrs. Fog", "It isn't the words. It's that they've all practiced."]])


func _horn(id: String) -> void:
	Sound.play("honk", -2.0, 0.6 + int(id.right(1)) * 0.2)
	await g.talk({"horn0": [["The Foghorn", "GEEEEET OUUUUUT!"], ["You", "Do you mean it?"], ["The Foghorn", "...I'm a horn. I've got the one word, and it's a noise."]], "horn1": [["The Foghorn", "OUUUUUT OF IIIIT!"], ["You", "She only comes for the lights."], ["The Foghorn", "Oh. Oh. Does she? We thought she was casing the place."]],
		"horn2": [["The Foghorn", "IIIIIT!"], ["The Foghorn", "I don't even know what my bit's about. I come in on three."], ["You", "Would you all like to learn something else?"], ["The Foghorn", "PLEEEEEASE."]]}[id])


func _tune(_id: String) -> void:
	await g.play(Small3.Horn.new({"head": "Something better", "who": ["The big one", "The brass one", "The shy one", "The ferry"], "rounds": [2, 3, 4, 5]}))
	Sound.play("honk", -4.0, 0.75)
	await g.talk(["It starts right down in the boards of the jetty. It goes out over the water, low and warm and very slightly flat.", "\"GOOOOOOD EEEEEEVENING.\""])


func _come_in(_id: String) -> void:
	await g.talk([["Mrs. Fog", "Was that... who was that to?"], ["You", "You. It's what they say now."], ["Mrs. Fog", "..."]])
	Sound.play("honk", -10.0, 0.75)
	await g.talk(["\"GOOOOOD EEEEEVENING.\"", ["Mrs. Fog", "Good evening! Good evening, dears! What a lovely tone you've got!"]])
	slide(node("@Mrs. Fog"), Vector3(34.6, 0, 51.0), 3.0)
	await g.talk(["She comes right in, over the wall and up the steps. And all along the front, one after another, somebody opens their curtains, to see who's being spoken to so nicely."])


func _hello2(_id: String) -> void:
	await g.talk([["Mrs. Fog", "I do pick things up, dear. Going over. I don't mean to. They're out on the line, or they're out on the sea, and I come through, and they come with me."], ["Mrs. Fog", "I've got them all in here. I've been meaning to take them around. Only I can't knock. I just go in under the door, and people scream."],
		"She gives you a kite, a hat with a ribbon, and something wrapped up in paper that's warm.", ["Mrs. Fog", "Would you?"]])


func _give(id: String) -> void:
	Sound.play("thump", -6.0)
	await g.talk({"house0": [["The Right Mitten", "My kite! That's my kite from when I was a glove!"], ["The Right Mitten", "I thought she'd eaten it. I've been rude about her for years."]], "house1": [["The Operator", "My good hat. It blew off on my honeymoon."], ["The Operator", "She's kept it dry. How has she kept it dry? She's water."]],
		"house2": [["The Bell", "What's this? It's warm. It's..."], "It's an afternoon. It's got the sun on it. There's somebody laughing in it, a bit further along the beach.", ["The Bell", "I thought I'd lost that. I thought that was just gone."]]}[id])


func _paint(_id: String) -> void:
	await g.talk([["The Painter", "I am painting the view. There isn't one. She's in it."], ["You", "What if she is it?"], ["The Painter", "..."], ["The Painter", "One has painted this harbor four hundred times, and one has always waited for her to go."], ["The Painter", "Take the big brush. I'll do the shouting."]])
	await g.play(Works.Paint.new({"c": "d4dfe8", "head": "Mrs. Fog, with harbor"}))
	await g.talk([["The Painter", "It's white."], ["You", "It's quite a lot like her."], ["The Painter", "It's the best thing I've ever done. Look at that bit. That's a lamp. You'd never know. But you do."]])


func _show(_id: String) -> void:
	await g.talk([["Mrs. Fog", "What's that, dear? Is it a towel?"], ["You", "It's you."], ["Mrs. Fog", "..."], ["Mrs. Fog", "They usually do me as a gap."], "It rains, a very little, just where she is.", ["Mrs. Fog", "That's my good side. I didn't know I had sides."]])
	put_right("show")
	Sound.play("honk", -8.0, 0.75)
	await g.talk(["\"GOOOOOD EEEEEVENING,\" say the horns. And somebody comes out on their step, and puts out a chair, and then looks at it, and goes in and gets a wider one."])


func bye() -> Array:
	return [[["Mrs. Fog", "I kept all in the one room, dear. I hope I haven't made the towels limp."]], [["Mrs. Fog", "They said it again when I left. They said \"MIND HOW YOU GO\"."], ["Mrs. Fog", "Nobody's ever minded how I go. They've minded that I do."]], [["Mrs. Fog", "It's going in the town hall! Over the fireplace! They've had to take the clock down!"], ["Mrs. Fog", "I shall drift by and look at it. When it's quiet."]], [["Mrs. Fog", "I only popped in."]]][ch]


func chats(v: int) -> Array:
	var l := ["Don't mind me, dear. I'm only passing over.", "Is it my fault the bus is late? It usually is. I do say sorry to it."]
	if v > 1: l.append("I came in past the edge this morning, and that nice ranger said \"good evening\". It was ten to seven. I didn't correct her.")
	if v > 2: l.append(("I went around somebody on the way here. It took me nearly all night. I thought it was a hill. It said \"oh, that's nice and cool, thank you\". So polite. Going your way, I think." if G.day < Days.DONE else "I went around somebody on the way here. It took me nearly all night. I thought it was a hill. It said \"oh, that's nice and cool, thank you\". So polite. It's lying down now. I still go around."))
	return l


func again_lines() -> Array: return ["They've lit an extra lamp. It says it's for the boats. It's got my name on it.", "I've brought the sea a bit nearer. It was asking.", "The horns have learned a second verse. It's mostly \"HOOOOOW ARE YOOOOOU\"."]
