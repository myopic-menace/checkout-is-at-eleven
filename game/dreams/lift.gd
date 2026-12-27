class_name Lift
extends Dream
## Room 3. Nell's put everybody through to everywhere. The lift goes there.

var _t := 0.0
var _went := false
var _bound := -1 # the floor the arrow's after
const FLOORS := ["The lobby", "The seaside", "The desert", "The snow", "The woods", "The top"]
const RIDERS := ["The Penguin", "The Cactus", "The Deckchair", "The Owl"]
const TO := [3, 2, 1, 4]


func _init() -> void:
	key = "lift"
	room = 3
	guest = "Nell"
	called = "The Sky Elevator"


func steps() -> Array:
	return [
		{"id": "nell", "goal": "Find Nell", "sub": "Going up?", "at": "@Nell", "do": _nell},
		{"id": "riders", "goal": "Get everybody into the elevator", "sub": "They'll tell you where they're off to. More or less.", "at": RIDERS.map(func(q: String) -> String: return "@" + q), "verb": "Going up?", "do": _rider},
		{"id": "drive", "goal": "Get everybody to the right floor", "sub": "It's got a brass handle. It goes up, and it goes down.", "at": "lift0", "verb": "Take the handle", "do": _drive},
		{"id": "calls", "goal": "Mind the switchboard", "sub": "All the floors are ringing. Nell's only got the two ears.", "at": "board", "verb": "Put them through", "do": _calls},
		{"id": "button", "goal": "Dust the top button", "sub": "It's at the back of the elevator, under the dust.", "at": "button", "tool": "duster", "do": _button, "no": {"vacuum": "It takes the number off. You put it back.", "spray": "It gets shinier. It's still stuck. There's a lot of old quiet in it.", "iron": "It's a button. It says \"OW\"."}},
		{"id": "top", "goal": "Go to the top", "sub": "Take the elevator. Nell's coming. She's got her coat on, so she must be.", "at": "phone", "verb": "Pick it up", "do": _top},
		{"id": "bed", "goal": "Make the bed", "sub": "It's got the best view in the building.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(96, 72, "24324a", 13, "8088b8", 0.44, {"bg": Color("142a48"), "sun": Color("ffb070"), "se": 1.0, "rot": Vector3(-30, 60, 0), "sat": 1.16}, "lift", 17.0)
	p.beyond = false
	p.spots = {"in": Vector3(78, 0, 62)}
	p.low = -1.6
	p.hole(0, 0, p.w, p.d)
	isles = [[80.0, 56.0, 9.0], [52.0, 60.0, 8.6], [24.0, 56.0, 8.6], [16.0, 28.0, 8.6], [44.0, 34.0, 8.6], [74.0, 24.0, 8.0]]
	var floor_ := [[Color("8a3a40"), 4], [Color("e8cc90"), 12], [Color("d08050"), 12], [Color("e8f0fa"), 11], [Color("3e6a3c"), 6], [Color("f0e4c8"), 14]]
	for i in 6:
		var q: Array = isles[i]
		for z in range(int(q[1] - q[2]), int(q[1] + q[2])):
			for x in range(int(q[0] - q[2]), int(q[0] + q[2])):
				if Vector2(x + 0.5 - q[0], z + 0.5 - q[1]).length() < q[2] - 0.2: p.raise(x, z, 1, 1, 0.0, floor_[i][0], floor_[i][1])
		add("d_arch", q[0], q[1] + 6.2, 0, {"w": 11.0}).position.y = -1.4
		add("d_liftcage", q[0], q[1] - 3.0, 0, {}, {"id": "lift%d" % i, "name": "The elevator", "free": true}).set_meta("always", true)
		p.things["lift%d" % i].merge({"use": true, "verb": "Pick a floor"}, true)
		for k in 2: add("lamppost", q[0] + [-6.4, 6.4][k], q[1] + 2.4, 0, {}, {"solid": true})
	# the lobby
	add("d_operator", 74.6, 57.4, 60, {}, {"id": "board", "name": "The switchboard", "solid": true, "look": "Nobody's plugged in the one at the top. The hole's got a cobweb in it. The cobweb's quite good."}); p.things["board"].reach = 2.6
	who("Nell", 77.0, 58.6, 30)
	add("couch", 87.4, 55.4, 270, {}, {"solid": true}); add("plant", 85.4, 50.6, 0, {}, {"solid": true})
	add("d_bellsmall", 82.4, 50.6, 0, {}, {"id": "button", "name": "The top button", "s": 1.6, "fix": true, "look": "It says TOP. It's got a doily on it."}); p.things["button"].reach = 2.0
	for i in 4: _stand(i, 0)
	# and all the rest of it
	for z in range(61, 68): for x in range(46, 59): if p.floor_at(Vector3(x + 0.5, 0, z + 0.5)) > -1.0 and z > 64: river(x, z, 1, 1, "3a8ab0", 0.3)
	add("d_umbrella", 56.6, 59.6, 0, {"c": "e84a5a"}, {"solid": true, "s": 1.3}); add("rowboat", 47.4, 62.4, 30, {}, {"solid": true}); add("lawnchair", 55.0, 62.4, 200, {}, {"solid": true})
	add("d_cactus", 19.0, 58.0, 0, {}, {"solid": true}); add("d_cactus", 29.4, 53.6, 60, {}, {"solid": true, "s": 0.8}); add("rock", 21.0, 61.0, 0, {}, {"solid": true, "s": 1.6}); add("d_mesa", 8.0, 44.0, 0, {}, {"s": 0.6}).position.y = -4.0
	add("d_snowman", 11.6, 30.4, 30, {}, {"id": "snowman", "name": "A snowman", "solid": true, "look": "He's holding the elevator for somebody. He's been holding it since the last thaw. He's got so much to tell them."}); add("pine", 20.8, 24.0, 0, {}, {"solid": true}); add("pine", 11.0, 24.4, 0, {"n": 1}, {"solid": true})
	for i in 5: add(["tree", "pine", "bush", "tree", "mushroom"][i], [38.6, 49.6, 38.0, 50.0, 46.8][i], [30.0, 30.6, 37.6, 37.8, 39.6][i], i * 60, {"n": i % 3}, {"solid": true})
	add("campfire", 40.6, 39.0, 0, {}, {"solid": true})
	add("d_tallphone", 74.0, 27.4, 20, {}, {"id": "phone", "name": "The phone at the top", "solid": true, "look": "It's clean. Somebody's been up and polished it. There's nobody up here."}); p.things["phone"].reach = 2.6
	add("bench", 69.0, 26.0, 60, {}, {"solid": true})
	for i in 14: add("d_cloudbank", fmod(i * 27.7, 96.0), fmod(i * 17.3, 72.0), i * 40, {}, {"s": 0.8 + (i % 3) * 0.2}).position.y = -13.0 - (i % 3) * 2.0
	bed(78.6, 27.6, 0, "1f6a66", true)
	sock(17.0, 32.8)
	lines = {"@Nell": [[["Nell", "One moment, caller. ...That's the elevator, sugar, not you."]]], "@The Penguin": [[["The Penguin", "It's perfect. Are these shorts all right?"]]], "@The Cactus": [[["The Cactus", "Dry as a bone. Oh, that's nice."]]], "@The Deckchair": [[["The Deckchair", "Sit down! Go on! Sit!"]]], "@The Owl": [[["The Owl", "I'm in a meeting. It's with a mouse."]]]}
	fixes = {"@Nell": {"duster": [["Nell", "Ha! Oh! You've disconnected Bolivia!"]]}, "@The Cactus": {"spray": [["The Cactus", "Not a drop more. I'll be up all night."]]}, "@The Deckchair": {"iron": [["The Deckchair", "Ooh, get the crease. Left a bit."]]}}


func _stand(i: int, on: int) -> void:
	var id: String = "@" + RIDERS[i]
	if p.things.has(id): p.remove(id)
	if on < 0: # in the elevator, and holding its breath
		being(RIDERS[i], isles[0][0] + [-1.0, 0.1, -0.8, 0.9][i], isles[0][1] - 3.0 + [0.3, -1.1, -0.8, -0.5][i], 40, 1.0)
		p.things[id].reach = 0.1
		p.things[id].use = false
		return
	var q: Array = isles[on]
	being(RIDERS[i], q[0] + ([1.2, 3.2, 5.4, 3.6][i] if on == 0 else 3.4), q[1] + ([4.6, 3.0, -0.6, 5.6][i] if on == 0 else 2.0), 40, 1.1)
	p.things[id].reach = 1.9


func nooks() -> Array: return isles.map(func(q: Array) -> Array: return [q[0], q[1] + 2.6, 3.0])


func via(to: Vector3) -> Vector3:
	_bound = isle_at(to)
	return to if isle_at(you()) == _bound else at("lift%d" % isle_at(you()))


func after(id: String) -> void:
	if id == "lift_top": node("bed").visible = true
	if id == "lift_button" or id == "lift_top":
		p.folk["Nell"].position = Vector3(71.6, 0, 27.0)
		p.things["@Nell"].at = p.folk["Nell"].position
	if id.begins_with("lift_riders:"): _stand(RIDERS.find(id.get_slice("@", 1)), -1)
	if id == "lift_drive": for i in 4: _stand(i, TO[i])


func tick(dt: float) -> void:
	_t += dt
	for i in 4: if node("@" + RIDERS[i]): node("@" + RIDERS[i]).rotation.z = sin(_t * 1.6 + i) * 0.04
	if g.busy > 0: return
	if g.ui.target == null: _bound = -1
	var near_ := (at("lift%d" % isle_at(you())) * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1))
	if near_ > 2.4: _went = false
	elif near_ < 1.2 and not _went and _bound >= 0 and _bound != isle_at(you()): # there's only one place you'd be off to
		_went = true
		_go(_bound)


## Changed your mind, and you're still standing in it.
func pressed(id: String) -> bool:
	if not id.begins_with("lift"): return false
	await _ride()
	return true


func _ride() -> void:
	_went = true
	var here := isle_at(you())
	var to := -1
	if g.robot: to = isle_at(g.robot.bound)
	else:
		var l: Array = range(6).filter(func(i: int) -> bool: return i != here and (i != 5 or s.past("lift_button")))
		var i := await g.ask("", "It's got brass buttons, and a small stool.", l.map(func(q: int) -> String: return FLOORS[q] + (" (it's lit up)" if q == _bound else "")) + ["Get out again"])
		to = l[i] if i < l.size() else -1
	if to < 0: return
	await _go(to)


func _go(to: int) -> void:
	if to == 5 and G.step_id == "lift_top" and not g.robot: # the first time, you go the whole way
		await g.play(shaft(g, "top", isle_at(you())))
		g.cam_back()
	Sound.play("ding", -6.0)
	var q: Array = isles[to]
	await g.whisk(Vector3(q[0], 0, q[1] + 0.4))
	_went = true
	Sound.play("ding", -6.0, 1.3)


func _nell(_id: String) -> void:
	g.cam(Vector3(50, 0, 40), 54.0)
	await g.talk([func() -> void: Sound.play("ding", -6.0), "Room 3 goes \"ding\". There's a gate across it. It's brass.", "It's a building with no building in it. It's only the floors. There's one with a beach on it. There's one that's snowing."])
	g.cam_back()
	await g.talk([["Nell", "Yawning Gap, hold the line. Yawning Gap, hold the line. Yawning G... oh, it's you, sugar. Which floor?"], ["You", "What have you got?"], ["Nell", "All of them. I've been putting people through to all of these for thirty-one years. I'd never seen them. Isn't the snow white?"], ["You", "Have you been up?"], ["Nell", "Me? I'm on the board."],
		["Nell", "You couldn't take these four? They've been standing there since the gate opened. They won't say where. They just keep giving me hints."]])


func _rider(id: String) -> void:
	var i := RIDERS.find(id.substr(1))
	await g.talk([["The Penguin", "Excuse me. I've come as I am. I was told there'd be ice."], ["The Penguin", "I don't mean in a drink."]] if i == 0 else [["The Cactus", "It's this weather. I can feel it in my roots. I want it hot, and I want it dull."], ["The Cactus", "It's all right. I've got a coat."]] if i == 1
		else [["The Deckchair", "Can you hear it? In my canvas? It goes in, and it goes out."], ["The Deckchair", "I've never been. I've only been in a shed."]] if i == 2 else [["The Owl", "I'm looking for somewhere tall, where one can be asked questions."], ["The Owl", "And no palm trees. One slides off."]])
	Sound.play("creak", -10.0, 1.3)
	after("lift_riders:" + id)


## What each of them says about the floors that aren't theirs.
const NO := {1: ["It's all edges. There's a man asleep. I'm not dressed.", "It's wet. It's wet all the way along.", "", "That's a palm tree. We spoke about this."],
	2: ["Is it always this... is it on fire?", "", "There's the sand. Where's the rest of it?", "There's nobody here to ask me anything. There's a lizard. It knows."],
	3: ["", "I can't feel my arm. I've only got two.", "It's lovely. I've gone stiff. I can't fold.", "Very white. One would show up."],
	4: ["Is that a bear? Is it a bush? I'm not going to wait and see.", "They're all so tall. They're all looking at my scarf.", "Somebody'll put me on a fire.", ""]}
const YES := [[["The Penguin", "Oh. Oh, look at it. It's all been put away so neatly."], "It lies down on its front, and goes."], [["The Cactus", "Now, that's nothing. That's nothing as far as you can see."], "It takes its hat off. It's got a flower under it."],
	[["The Deckchair", "It's in and out! It's in and out all the time!"], "It opens right out. You hadn't known it had been holding itself in."], [["The Owl", "Ah. Yes. \"Who,\" you'll ask. And I'll say, \"Precisely.\""], "Somebody in the trees asks it something. It shuts its eyes, it's so pleased."]]
const HINTS := ["\"I was told there'd be ice.\"", "\"I want it hot, and I want it dull.\"", "\"It goes in, and it goes out.\"", "\"Somewhere tall. No palm trees.\""]


## Out in the shaft: with the four of them, with the calls, or all the way to the top.
static func shaft(g_: Game, how: String, from := 0) -> Shaft:
	var l: Array = []
	var there: Array = [] # they've all got where they were going
	for i in 4:
		var no := {}
		for f: int in NO: no[f] = NO[f][i]
		var pic: Array = [Cast.THINGS[RIDERS[i]][0], Cast.THINGS[RIDERS[i]][3]]
		if how == "riders": l.append({"name": RIDERS[i], "says": HINTS[i], "to": TO[i], "wrong": no, "yes": YES[i], "pic": pic})
		else: there.append(pic + [TO[i], 0])
	if how == "calls": for q: Array in CALLS:
		var no := {}
		for f in 5: if f != q[1]: no[f] = WRONG[f]
		l.append({"name": "", "says": "\"%s\"" % q[0], "to": q[1], "wrong": no, "yes": [q[2]]})
	return Shaft.new({"g": g_, "fares": l, "about": there, "nell": how != "top", "calls": how == "calls", "room": 3 if how == "calls" else 4, "floors": 6 if how == "top" else 5, "from": from}.merged({"with": "Nell"} if how == "top" else {}))


func _drive(_id: String) -> void:
	await g.play(shaft(g, "riders"))
	after("lift_drive")
	g.cam_back()


const CALLS := [["I can hear it, but I can't see it. It's coming out of a shell.", 1, "\"Hello, seaside. ...He wants to know if you're in.\" \"Tell him, twice a day.\""], ["I've got a package for a Mr. Tumbleweed. He keeps leaving.", 2, "\"You've just missed him.\" They've always just missed him."], ["I've lost my carrot. It was in the middle of my face.", 3, "\"We'll send one up.\" \"Could it be a good one?\""],
	["It's about the tree. It fell over, and nobody heard. I'm calling to say.", 4, "\"What did it sound like?\" \"Oh, thank you for asking.\""], ["Is that the place with the couch? I've got a man here who only wants the couch.", 0, "\"Send him down.\" It creaks. You can hear it from here."]]
const WRONG := ["\"There's nobody on the couch, sugar.\" Not that one.", "\"It's the sea,\" says the sea. That isn't it.", "Nobody answers. You can hear a lizard not answering.", "\"B-b-b-b-b?\" No. Try another.", "\"Who?\" says somebody. \"Who?\" You could be here all night."]


func _calls(_id: String) -> void:
	await g.talk([["Nell", "They're all calling down, now. Hold the handle. Listen to what they want, not what they say. That's all it is, sugar. That's all it's ever been."]])
	await g.play(shaft(g, "calls"))
	g.cam_back()
	await g.talk([["Nell", "You've got the ear for it. You let them finish."], "There's one little lamp still on. It's at the very top of the board, on its own.", ["You", "Who's that?"], ["Nell", "That's nobody, sugar. That's an old line."], ["You", "It's lit up."], ["Nell", "It's always lit up. You get so you can't see it."]])


func _button(_id: String) -> void:
	Sound.play("flutter")
	await g.wait(0.5)
	Sound.play("ding", 0.0, 0.7)
	await g.talk(["You take off the doily. You get the feathers right around the edge. A lot of quiet comes out. It goes off across the carpet, and under the couch.", "The button comes up, with a click.", ["Nell", "Oh, you haven't... Oh, dear. Well, now it'll be wanting to go."], ["You", "Who's at the top, Nell?"], ["Nell", "...It's my sister's number."], ["Nell", "I've had a gentleman under a table over one of these, sugar. He had two hundred and fourteen. I've only got the one."]])
	after("lift_button")


func _top(_id: String) -> void:
	g.cam(Vector3(74, 1, 26), 20.0)
	await g.talk(["You can see everything from up here. There's the snow, and the sea, and four small people waving. There's one telephone.", ["Nell", "Peg. She's in Tulsa. She was in Tulsa. We had words about a hat."], ["You", "What words?"], g.cam_back, ["Nell", "I said it was a nice hat. It was how I said it."], ["Nell", "That's thirty-one years. And every night, last thing, I think, I'll put a call through. And I've got the plug in my hand. And I put through somebody else's."],
		["Nell", "I've done four hundred thousand calls. I've done a man in a submarine. I've never once..."], ["You", "What would you say to her, if she was somebody else's sister?"], "She thinks about it. She puts her headset straight.", ["Nell", "I'd say, \"Hold the line, caller. I'm connecting you now.\""]])
	Sound.play("ring", -4.0)
	await g.wait(1.0)
	await g.talk(["It rings once.", "It doesn't even ring once. It rings about a half.", "\"...Nell?\" says somebody. \"Is it about the hat?\"", ["Nell", "It was a lovely hat, Peg."], "\"It was a horrible hat. I only wore it because you'd gone quiet.\"", ["Nell", "..."], "\"I've been sitting by this phone since nineteen... are you crying? Are you on the clock?\""])
	Sound.play("chime")
	await g.talk([["Nell", "I'm on my break."], "You go and look at the view. It's a very good view. It takes about an hour."])
	after("lift_top")
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
