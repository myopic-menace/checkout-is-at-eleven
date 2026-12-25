class_name Garden
extends Dream
## Room 6. Mae's in the vegetable garden. They've built a town on it, and they've called a meeting.

var _t := 0.0
var _spoon: Node3D
var _was := 0.0
var _round := 0.0
var _up: Array = [] # beans that have been watered
const POT := Vector3(30, 0, 24)
const HOUSES := [[76, 28, 0, "The Pumpkins"], [58, 14, 1, "The Cabbages"], [46, 52, 2, "The Beetroots"], [22, 50, 3, "The Onions"], [84, 12, 4, "The Cauliflowers"]]
var _file: Array = [] # whoever's come out to walk behind you
var _way: Array = [] # and where you've been


func _init() -> void:
	key = "garden"
	room = 6
	guest = "Mae"
	called = "The Vegetable Garden"


func steps() -> Array:
	return [
		{"id": "mae", "goal": "Find Mae", "sub": "She's by the big pot. She's looking at it the way you'd look at a diving board.", "at": "@Mae", "do": _mae},
		{"id": "mayor", "goal": "See what The Mayor wants", "sub": "Big. Green. Wears a chain.", "at": "@The Mayor", "do": _mayor},
		{"id": "beans", "goal": "Water the beans", "sub": "They ring the bell. They can't reach the bell.", "at": ["bean0", "bean1", "bean2"], "tool": "spray", "do": _bean, "no": {"vacuum": "\"I'm a SEED,\" it says. \"I'm not a CRUMB.\"", "iron": "It's a runner bean. It ran.", "duster": "\"Tee hee,\" says the bean. It doesn't grow, though."}},
		{"id": "doors", "goal": "Knock on the doors", "sub": "Everybody's to come. Bring a chair.", "at": ["door0", "door1", "door2", "door3", "door4"], "verb": "Knock", "do": _door},
		{"id": "chop", "goal": "Help Mae with the chopping", "sub": "They've brought their trimmings. It's a haircut, really.", "at": "board", "verb": "Pick up the knife", "do": _chop},
		{"id": "stir", "goal": "Stir the pot", "sub": "Take hold of the spoon, and walk around it. Four times. It's a big pot.", "live": _stirring, "bot": _stir_bot, "arrow": func() -> Vector3: return POT + Vector3(0, 5.4, 0), "do": _stirred},
		{"id": "say", "goal": "Go and stand by Mae", "sub": "It's gone quiet. They're all looking at her.", "at": "@Mae", "do": _say},
		{"id": "bed", "goal": "Make the bed", "sub": "It's a flower bed. It's got sheets on.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 66, "5a7a3e", 6, "8a80a8", 0.44, {"bg": Color("12304a"), "sun": Color("ffa460"), "se": 1.0, "rot": Vector3(-26, 64, 0), "sat": 1.16}, "garden", 17.0)
	p.trees = [["pine", {"n": 0}], ["bush", {}], ["pine", {"n": 2}]]
	p.spots = {"in": Vector3(86, 0, 56)}
	for i in 40: # the high street
		var k := i / 39.0
		p.mound(lerpf(88, 26, k), 54.0 - sin(k * 3.0) * 16.0, 2.4, 0.0, Color("b89468"), 12)
	for i in 20: p.mound(lerpf(66, 80, i / 19.0), lerpf(40, 18, i / 19.0), 1.8, 0.0, Color("b89468"), 12)
	p.mound(POT.x, POT.z, 9.0, 0.0, Color("b89468"), 12)
	for i in 6: p.raise(38 + i * 3, 30, 2, 6, 0.0, Color("5a3a28"), 12) # an allotment, in the allotment
	for i in HOUSES.size():
		var q: Array = HOUSES[i]
		add("d_veghouse", q[0], q[1], [20, 10, 30, 30, 10][i], {"n": q[2]}, {"id": "door%d" % i, "name": q[3], "solid": true, "s": 1.5, "look": ["There's a doormat. It says WIPE YOUR ROOTS.", "The curtains twitch. That'll be a runner bean.", "Somebody in there's practicing the piano. It's all the one note. It's a bean.", "There's a very small light on in the hall, in case.", "There's a milk bottle out. There's a note in it. NOT TODAY, WE'RE SOUP."][i]})
		p.block(Vector3(q[0], 0, q[1]), Vector3(6, 4, 6) if q[2] != 0 else Vector3(8, 4, 8)); p.things["door%d" % i].reach = 5.4
	for i in 5: add("d_veghouse", [10, 8, 40, 68, 90][i], [12, 34, 8, 56, 36][i], 20, {"n": i + 1}, {"solid": true, "s": 1.1})
	add("d_pot", POT.x, POT.z, 0, {}, {"id": "pot", "name": "The pot", "look": "It's the town's pot. Everybody's had their feet in it."}); p.block(POT, Vector3(5.6, 4, 5.6))
	_spoon = add("d_bigspoon", POT.x, POT.z, 0, {}, {"s": 0.8}); _spoon.position.y = 3.0
	add("d_board0", 42.0, 21.0, 0, {}, {"id": "board", "name": "The chopping board", "look": "It's got knife marks on, and initials."}); p.things["board"].reach = 4.4
	being("The Mayor", 37.6, 14.6, 30, 1.7); p.things["@The Mayor"].reach = 2.6
	who("Mae", 50.0, 26.4, 40)
	for i in 3: add("d_sprout", [70.0, 54.0, 36.0][i], [44.0, 40.0, 40.0][i], 40, {"n": 0}, {"id": "bean%d" % i, "name": "A bean", "fix": true, "free": true, "s": 0.6, "look": "\"I'm going to be TALL,\" it says. \"When's that?\""}); p.things["bean%d" % i].reach = 2.4
	for i in 6: add("d_bigtom", [62, 65, 82, 14, 18, 33][i], [35, 38, 44, 58, 26, 58][i], i * 50, {}, {"solid": true, "s": 1.2})
	for i in 7: add("lamppost", [82, 72, 60, 50, 38, 22, 90][i], [50, 36, 50, 45, 46, 36, 24][i], 0, {}, {"solid": true})
	for i in 9: add("d_sprout", 10.0 + fmod(i * 19.7, 74.0), 40.0 + fmod(i * 7.3, 20.0), i * 70, {"n": i % 6}, {"s": 0.8, "solid": true})
	bed(54.0, 34.0, 0, "5a8a40", true)
	soap("soap_rose", 5.6, 60.0)
	sock(64.0, 5.4)
	_up = []
	_round = 0.0
	lines = {"@Mae": [[["Mae", "..."], "She shuffles up, so you can sit down."]], "@The Mayor": [[["The Mayor", "Order! Order! No, not THAT kind of order."]]], "pot": ["It says \"MAE'S\" on the side. Somebody's painted it on. It's a bit wobbly. It's a radish's writing."]}
	fixes = {"@The Mayor": {"spray": [["The Mayor", "Ahh. That's a vote winner, that is."]], "iron": [["The Mayor", "I've got a LUMP. It's DISTINGUISHED."]]}, "@Mae": {"duster": [["Mae", "(she's laughing. She hasn't made any noise)"]]}}


func nooks() -> Array: return [[80, 52, 7], [60, 44, 7], [36, 46, 7], [44, 26, 5]]


func after(id: String) -> void:
	match id:
		"garden_doors": _crowd()
		"garden_say": node("bed").visible = true
	if id == "garden_doors":
		for n: Node3D in _file: n.queue_free()
		_file = []
	if id.begins_with("garden_doors:") and not s.past("garden_doors"):
		var from := at(id.get_slice(":", 1)) + Vector3(3.0, 0, 3.0)
		var who_ := add("d_sprout", from.x, from.z, 45, {"n": [2, 0, 4, 3, 1][int(id.right(1))]}, {"free": true})
		who_.set_meta("always", true)
		_file.append(who_)
	if id.begins_with("garden_beans:"):
		var i := int(id.get_slice("bean", 2))
		var q := at("bean%d" % i)
		gone("bean%d" % i)
		var n := add("d_beanpole", q.x, q.z, i * 50, {"h": 9.0 + i * 2.0})
		n.scale = Vector3(1, 0.05, 1)
		n.create_tween().tween_property(n, "scale", Vector3.ONE, 1.6 if g.robot == null else 0.01).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		n.set_meta("always", true)


func _crowd() -> void:
	if p.things.has("crowd0"): return
	for i in 16:
		var a := deg_to_rad(20.0 + i * 11.0)
		var r := 11.0 + (i % 3) * 1.6
		var q := POT + Vector3(cos(a) * r, 0, sin(a) * r)
		if q.distance_to(Vector3(42, 0, 21)) < 5.0: continue
		add("d_sprout", q.x, q.z, rad_to_deg(atan2(POT.x - q.x, POT.z - q.z)), {"n": i}, {"id": "crowd%d" % i if i else "crowd0", "name": "Somebody in the crowd", "free": true, "look": ["\"I've come straight from the bath,\" it says. \"I'm a salad.\"", "\"Is it soup? I LOVE soup. I've BEEN soup.\"", "\"Shh! She's going to SAY something!\"", "\"I got here at DAWN,\" it says. \"I get everywhere at dawn. I'm a mushroom.\"", "\"Down in front!\" It's a leek. It's been asked to sit down twice.", "\"I was nearly a pickle,\" it says. It doesn't want to talk about it.",
			"It's brought a cushion, and a flask, and a small sprout who needs the bathroom.", "\"She did my cousin with NUTMEG,\" it says. It has to stop for a second."][i % 8]})


func tick(dt: float) -> void:
	_t += dt
	for i in 16:
		var n := node("crowd%d" % i)
		if n: n.position.y = absf(sin(_t * 2.4 + i * 1.3)) * 0.1
	if node("@The Mayor"): node("@The Mayor").rotation.z = sin(_t * 1.1) * 0.03
	if not _file.is_empty(): _march(dt)
	if G.step_id != "garden_stir": _spoon.rotation.y = _t * 0.2


## One behind another, a step apart, all the way to the pot.
func _march(dt: float) -> void:
	if _way.is_empty() or _way[0].distance_to(you()) > 0.3: _way.push_front(you())
	if _way.size() > 70: _way.resize(70)
	for i in _file.size():
		var n: Node3D = _file[i]
		var to: Vector3 = _way[mini(8 + i * 5, _way.size() - 1)]
		var d := (to - n.position) * Vector3(1, 0, 1)
		if d.length() > 0.15:
			n.position += d.normalized() * minf(d.length(), dt * maxf(3.0, d.length() * 2.6))
			n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 8.0))
			n.position.y = p.floor_at(n.position) + absf(sin(_t * 9.0 + i * 1.4)) * 0.3
		else: n.position.y = p.floor_at(n.position)


func _mae(_id: String) -> void:
	g.cam(Vector3(50, 2, 28), 52.0)
	await g.talk(["Somebody's left a pair of rain boots outside Room 6. There's a small carrot in one of them. It's waiting for a bus.", "There's a whole town in there. It's got streetlights, and a pumpkin with a porch."])
	g.cam_back()
	await g.talk([["Mae", "..."], ["You", "Morning, Mae."], ["Mae", "They want me to say a few words."], ["You", "What about?"], ["Mae", "Soup."], "She looks at her hands. They're good hands. They've got a knife scar on each finger, and a ring.", ["Mae", "I don't do words. Bev does words. I've never needed any. I put it all in the pot."],
		["Mae", "They've built a stage."]])


func _mayor(_id: String) -> void:
	await g.talk([["The Mayor", "Ah! The delegation! Is she coming? Is she nervous? She's a LEGEND, you know. My uncle was in one of hers."], ["You", "In one of her... you don't mind?"], ["The Mayor", "MIND? What do you think we're FOR? You sit in the ground all spring, you get rained on, you think, what's it all ABOUT? And then somebody comes along with a bit of butter."],
		["The Mayor", "It's not as if there's anything DOWN there. The carrots go the deepest. They say it's warm, and it goes up and down, and you're not to use your elbows."], ["The Mayor", "I'm not saying I want to be a CHUTNEY. There's limits."], ["The Mayor", "But nobody makes it like she does. We've had the results. People have two bowls, and then they call their mothers. We want to know what she puts IN."],
		["The Mayor", "I've called the whole town. Well, I've tried to. The beans do the bell, and look at them. They haven't had a drop since Sunday."]])
	g.give_tool("spray", "Rain, with a bit of lemon in it.")


func _bean(id: String) -> void:
	Sound.play("fizz")
	Sound.play("slam" if id == "bean2" else "boing", -8.0, 1.6)
	g.bark({"bean0": "\"Ooh. Ooh! I can see my HOUSE!\"", "bean1": "\"I'm TALL! Is this what it's LIKE? There's a DRAFT!\"", "bean2": "It goes up past the bell, and comes back down for it. BONG."}[id])
	await g.wait(0.8)


func _door(id: String) -> void:
	Sound.play("thud", -6.0, 1.4)
	await g.talk({"door0": ["The door's opened by a pumpkin in a bathrobe.", "\"Is it Halloween?\" it says. It's shaking. \"Is it HALLOWEEN?\"", ["You", "It's soup."], "\"Oh, thank GOODNESS.\""], "door1": ["The cabbage takes off one coat. Then another coat. Then another.", "\"I'll be with you in a minute,\" it says. \"I'm in here somewhere.\""], "door2": ["\"I'm not embarrassed,\" says the beet. \"This is just my FACE.\""],
		"door3": ["You knock. The onion opens the door. You burst into tears.", "\"Everybody does that,\" it says. \"I used to take it personally.\" It gives you a hanky. It's got a drawer full of hankies."], "door4": ["\"MAE?\" says the cauliflower. \"Mae that did the CHEESE?\"", "It's got its hat on already. It's brought a spare, in case you're both cold."]}[id])
	if so_many("garden_doors") >= 4: g.bark("There are five of them behind you. Somebody's started a song about gravy.")
	elif so_many("garden_doors") == 1: g.bark("They've got into line. You didn't ask them to. It just seems to be how they walk.")


func _chop(_id: String) -> void:
	after("garden_doors")
	await g.talk([["Mae", "They've brought me their tops. They've all had a trim. Look. It's in bags."], ["Mae", "Don't think about it. Don't look at your hands. Just go where the noise goes."]])
	var k := await g.play(Small2.Chop.new({"head": "Mae's got the tune"}))
	await g.talk([["Mae", "Mm." if k < 0.6 else "MM."], ["Mae", "You can always tell a cook. They're the one that's not talking."]])


func _angle() -> float:
	var d := you() - POT
	return atan2(d.x, d.z)


func _stirring(dt: float) -> bool:
	var r := ((you() - POT) * Vector3(1, 0, 1)).length()
	var a := _angle()
	if r < 7.4:
		var by := clampf(wrapf(a - _was, -PI, PI), -0.6, 0.6)
		_round += absf(by) if absf(by) < 0.5 else 0.0
		_spoon.rotation.y = lerp_angle(_spoon.rotation.y, a, minf(1.0, dt * 9.0))
		_spoon.position.y = 3.0 + sin(_round * 2.0) * 0.2
		if absf(by) > 0.001 and randf() < dt * 1.4: Sound.play("splash", -20.0, 0.7)
		var n := int(_round / TAU)
		if absf(by) > 0.001 and n != int((_round - absf(by)) / TAU) and n in [1, 2, 3]: g.bark(["That's once. It's stopped being vegetables. It's thinking about it.", "Twice. It smells like the time you were sick, and somebody came.", "Three times. The crowd's gone \"oooh\". Even the turnip."][n - 1])
	_was = a
	return _round > TAU * 4.0


func _stir_bot() -> Vector3:
	var a := _angle() + 0.7
	return POT + Vector3(sin(a), 0, cos(a)) * 5.6


func _stirred(_id: String) -> void:
	Sound.play("chime")
	await g.talk(["It's done. You don't know how you know. The spoon stops, and leans on you.", ["The Mayor", "LADIES, GENTLEMEN AND SQUASHES! She's going to SAY something!"], "The Mayor has the first spoonful. He holds it in his cheeks for some time.", ["The Mayor", "It's... it's very HOT."], ["The Mayor", "(whispering) It doesn't taste of anything. Is it meant to not taste of anything?"], ["Mae", "...It's never done that before."], "It's gone quiet. Every single vegetable in Yawning Gap turns around."])


func _say(_id: String) -> void:
	g.cam(Vector3(36, 1, 24), 30.0)
	await g.talk([["Mae", "..."], "Somewhere at the back, a pea coughs.", ["Mae", "I can't. I don't know what to... what do they want?"]])
	var i := await g.ask("You", "What do you tell her?", ["Just say what's in it.", "Tell it to me. They can listen.", "(hold her hand)"])
	await g.talk([["She takes a breath. \"All right,\" she says. \"What's IN it.\""], ["She turns her back on the lot of them. She tells it to you."], ["She holds on. She's got a grip like a jar lid."]][i])
	await g.talk([["Mae", "An onion. You start with an onion. You don't rush it."], ["Mae", "Then I have a look through the hatch. I see who's come in."], ["Mae", "...There isn't a hatch."], "She's been looking at her hands all night. She looks up.", "They've made a line. They've each brought a bowl."])
	await _short_of(0, "That one's got its coat on. All of its coats. Why's that?", ["It's cold", "It's getting ready to leave", "It's a cabbage"],
		[["Mae", "Barley, then."], ["Mae", "Then it wants something that takes a while. Barley."], ["Mae", "It's a cabbage that's COLD. Barley."]], "A handful goes in. The front row undoes a button.")
	await _short_of(4, "That one's gone very red.", ["It says that's just its face", "Everybody's looking at it", "It came on its own"],
		[["Mae", "They all say that. Two spoons in the bowl. Somebody'll have to go and sit with it."], ["Mae", "Then we'll put two spoons in the bowl, and give them something else to look at."], ["Mae", "Two spoons in the bowl, then. It won't be on its own for long."]], "In goes the butter. The beet moves up, to make room.")
	await _short_of(3, "And that one? With the hankies?", ["It makes everybody cry", "It says that it doesn't mind", "It minds"],
		[["Mae", "And who asks after the onion?"], ["Mae", "Mm. You'd say that, too."], ["Mae", "Mm. I thought so."]], "She doesn't put anything in for that one. \"You leave it a bit plain,\" she says. \"So there's room.\"")
	g.cam(Vector3(36, 1, 24), 30.0)
	Sound.play("chime", 0.0, 0.8)
	_warm()
	await g.talk(["The pot's changed color. The smell gets to the back row. Somebody at the back sits down, quite suddenly.", ["The Mayor", "(with his mouth full) I want to call my MOTHER."], ["You", "Mae. THAT'S what you put in."], ["Mae", "What is?"], ["Mae", "I only put in whatever they're short of."],
		["Mae", "...Is that a recipe? I've never said it before. I thought they knew."], ["Mae", "And if they look like nobody's asked them anything all day, I do a bit more pepper. So they'll have to ask for the water, and then Bev'll come and talk to them."],
		"Nobody says anything."])
	await _all_go()
	await g.talk(["You've never seen a cauliflower cry.", ["The Mayor", "(blowing his nose on his chain) That's the best speech I ever HEARD."], ["Mae", "I haven't done it yet."], ["You", "Mae. That was it. That was a few words."], ["Mae", "...Was it?"]])
	Sound.play("cheer", -4.0)
	await _carried()
	await g.talk(["They've got a bowl. It takes six carrots to carry it. They've all put something in.", "There's too much pepper in it. She has to ask somebody for some water."])
	await _company()
	await g.talk(["The turnip brings it. The turnip pulls up a chair, and asks how her day was.", ["Mae", "...Oh, you CLEVER little so-and-sos."], "She has two bowls.", ["Mae", "...I ought to call my mom."]])
	after("garden_say")
	g.cam_back()


## Somebody in the crowd, and what you know about them from being at their door.
func _short_of(i: int, asks: String, says: Array, then: Array, last: String) -> void:
	var n := node("crowd%d" % i)
	var home := n.position if n else Vector3.ZERO
	g.cam(Vector3(49.0, -0.8, 27.8), 9.0)
	if n and g.robot == null: # up it comes, with its bowl
		n.rotation.y = deg_to_rad(70)
		var t := n.create_tween()
		t.tween_property(n, "position", Vector3(47.8, 0, 27.4), 1.1).set_trans(Tween.TRANS_SINE)
		for j in 3: n.create_tween().tween_callback(Sound.play.bind("boing", -16.0, 1.3 + j * 0.1)).set_delay(j * 0.35)
		await t.finished
	var k := await g.ask("Mae", asks, says)
	Sound.play("splash", -12.0, 0.8 + i * 0.1)
	await g.talk([then[k], last])
	if n: n.create_tween().tween_property(n, "position", home, 1.2)


## You can see it from the back.
func _warm() -> void:
	if g.robot: return
	for i in 30:
		var n := add("d_star", POT.x + randf_range(-2.4, 2.4), POT.z + randf_range(-2.4, 2.4), randf() * 90.0, {"c": ["ffc060", "ffe8a0", "ff9a5a"][i % 3]}, {"s": randf_range(0.3, 0.8), "y": 3.4})
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "position", n.position + Vector3(randf_range(-9, 9), randf_range(6, 14), randf_range(-9, 9)), 5.0).set_delay(i * 0.12)
		t.tween_property(n, "scale", Vector3.ONE * 0.01, 5.0).set_delay(i * 0.12)
		t.chain().tween_callback(n.queue_free)


## The onion first.
func _all_go() -> void:
	if g.robot:
		await g.talk(["Then the onion goes. Then EVERYBODY goes."])
		return
	var onion := node("crowd3")
	if onion == null: return
	onion.rotation.y = PI / 4.0
	g.cam(onion.position + Vector3(0, 0.6, 0), 7.0)
	await g.wait(1.1)
	Sound.play("honk", -8.0, 1.7)
	_weep(onion, 9)
	await g.wait(1.4)
	g.cam(Vector3(33, 0.5, 27), 25.0)
	await g.wait(0.7)
	for i in 16:
		var n := node("crowd%d" % i)
		if n == null: continue
		_weep(n, 6)
		if i % 3 == 0: Sound.play("honk", -14.0, 0.8 + (i % 5) * 0.2)
		await g.wait(0.09)
	_weep(node("@The Mayor"), 10)
	await g.wait(1.3)


func _weep(n: Node3D, many: int) -> void:
	if n == null: return
	var w := n.create_tween()
	for k in 6: w.tween_property(n, "rotation:z", 0.14 if k % 2 else -0.14, 0.14)
	w.tween_property(n, "rotation:z", 0.0, 0.14)
	for k in many:
		var q := n.position + Vector3(0, 1.3 * n.scale.y, 0)
		var d := add("d_tear", q.x, q.z, 0, {}, {"s": 1.5, "free": true})
		d.set_meta("always", true)
		d.visible = false
		var a := k * 2.4
		var t := d.create_tween()
		t.tween_interval(k * 0.13)
		t.tween_callback(func() -> void: d.visible = true)
		t.tween_method(func(u: float) -> void: d.position = q + Vector3(cos(a) * u * 1.5, sin(u * PI) * 1.3 - u * u * q.y, sin(a) * u * 1.5), 0.0, 1.0, 0.75)
		t.tween_callback(d.queue_free)


## Left, right, left, right, and nobody's to sneeze.
var _bowl: Node3D
func _carried() -> void:
	if g.robot: return
	var mae := at("@Mae") * Vector3(1, 0, 1)
	var from := POT + Vector3(6.0, 0, 5.0)
	var to := mae + Vector3(-2.3, 0, 1.2)
	var way := (to - from).normalized()
	var side := Vector3(way.z, 0, -way.x)
	_bowl = add("d_soupbowl", from.x, from.z, 0, {}, {"s": 1.25})
	_bowl.set_meta("always", true)
	var six: Array = []
	for i in 6:
		var n := add("d_sprout", from.x, from.z, rad_to_deg(atan2(way.x, way.z)), {"n": 2}, {"s": 0.62})
		n.set_meta("always", true)
		six.append(n)
	g.cam(mae + Vector3(-1.4, 0.6, 1.0), 12.0)
	var step := func(k: float) -> void:
		var here := from.lerp(to, k)
		_bowl.position = here + Vector3.UP * (1.5 + sin(k * 40.0) * 0.06)
		_bowl.rotation.z = sin(k * 20.0) * 0.07
		for i in 6: six[i].position = here + way * (i / 2 - 1) * 0.85 + side * ((i % 2) - 0.5) * 1.3 + Vector3.UP * absf(sin(k * 40.0 + (i % 2) * PI * 0.5)) * 0.16
	var t := _bowl.create_tween()
	t.tween_method(step, 0.0, 1.0, 4.2)
	for i in 7: g.create_tween().tween_callback(Sound.play.bind("boing", -18.0, 1.2 + (i % 2) * 0.2)).set_delay(0.3 + i * 0.55)
	await t.finished
	var down := _bowl.create_tween().set_parallel() # one, two, three, and out from under
	down.tween_property(_bowl, "position:y", 0.05, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	down.tween_property(_bowl, "rotation:z", 0.0, 0.3)
	for i in 6:
		var a := deg_to_rad(105 + i * 33)
		var q: Vector3 = to + Vector3(cos(a), 0, sin(a)) * 2.1
		down.tween_property(six[i], "position", q, 0.45)
		down.tween_property(six[i], "rotation:y", atan2(to.x - q.x, to.z - q.z), 0.45)
	await down.finished
	Sound.play("clunk", -6.0, 0.8)
	g.cam(mae + Vector3(-0.8, 0.5, 1.3), 8.5)
	(p.folk["Mae"] as Person).face_to(to)


## It's got a glass of water in one hand and a chair in the other, and no hands.
func _both() -> void:
	await _carried()
	await _company()


func _company() -> void:
	if g.robot or _bowl == null: return
	var mae := at("@Mae") * Vector3(1, 0, 1)
	var seat := mae + Vector3(0.2, 0, 2.6)
	var from := seat + Vector3(-3.0, 0, 7.0)
	var n := add("d_sprout", from.x, from.z, 160, {"n": 3}, {"s": 0.8})
	var c := add("chair", from.x, from.z, 160, {"c": "6a9a48"}, {"s": 1.1})
	for q: Node3D in [n, c]: q.set_meta("always", true)
	var way := (seat - from).normalized()
	var t := n.create_tween()
	t.tween_method(func(k: float) -> void:
		var here := from.lerp(seat, k)
		n.position = here + Vector3.UP * absf(sin(k * 16.0)) * 0.25
		c.position = here - way * 1.1 * (1.0 - smoothstep(0.85, 1.0, k)), 0.0, 1.0, 2.2)
	Sound.play("creak", -12.0, 1.4)
	await t.finished
	var look := atan2(mae.x - seat.x, mae.z - seat.z)
	c.rotation.y = look
	var up := n.create_tween().set_parallel()
	up.tween_property(n, "position", seat + Vector3(0, 0.72, 0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_property(n, "rotation:y", look, 0.3)
	await up.finished
	Sound.play("boing", -10.0, 0.9)
	(p.folk["Mae"] as Person).face_to(seat)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
