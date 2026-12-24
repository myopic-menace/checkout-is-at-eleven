class_name Jelly
extends Dream
## Room 5 again. Imani's canyon has been told most of a joke.

var _t := 0.0
var _wob: Array = []
## The islands, from one end to the other: middle, how far across, how high.
const TOPS := [[88.0, 58.0, 11.0, 0.0], [66.0, 46.0, 8.0, 1.4], [44.0, 54.0, 7.0, 0.8], [30.0, 34.0, 8.0, 2.4], [52.0, 24.0, 7.5, 1.8], [26.0, 11.5, 9.0, 3.2]]


func _init() -> void:
	key = "jelly"
	room = 5
	guest = "Imani"
	called = "Jelly Canyon"


func steps() -> Array:
	return [
		{"id": "imani", "goal": "Find Imani", "sub": "You can hear her from here. You could hear her from Ohio.", "at": "@Imani", "do": _imani},
		{"id": "fruit", "goal": "Get the joke off the fruit", "sub": "They've got a bit each. Step on the yellow pads to bounce.", "at": ["@The Cherries", "@The Grapes", "@The Pineapple"], "do": _fruit},
		{"id": "steady", "goal": "Steady the canyon", "sub": "It's wobbling fit to come down. Warm it at the edges.", "at": ["edge0", "edge1"], "tool": "iron", "do": _steady, "no": {"vacuum": "SHLOOOP. No. NO. Reverse.", "spray": "It's lemon now. It's no steadier.", "duster": "DON'T TICKLE IT."}},
		{"id": "tell", "goal": "Tell it the joke", "sub": "All of it, this time.", "at": "@The Canyon", "do": _tell},
		{"id": "bed", "goal": "Make the bed", "sub": "It's a waterbed. It's more of a jellybed.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(104, 72, "c84a78", 11, "8a6aa8", 0.55, {"bg": Color("1a2a4a"), "sun": Color("ffb080"), "se": 0.95, "rot": Vector3(-26, 62, 0), "sat": 1.14}, "jelly", 17.0)
	p.beyond = false
	p.low = -9.0
	p.cliff = Color("d8487a")
	p.cliff_p = 11
	p.hole(0, 0, 104, 72)
	var cs := ["b86a4a", "ff7aa0", "ffa060", "ff6a9a", "e07ae0", "ff5a8a"]
	for i in TOPS.size(): p.mound(TOPS[i][0], TOPS[i][1], TOPS[i][2], TOPS[i][3], Color(cs[i]), 12 if i == 0 else 11)
	p.spots = {"in": Vector3(93, 0, 63)}
	for i in 5: # there, and back again
		_pad(i, i + 1, "pad%d" % i)
		_pad(i + 1, i, "back%d" % i)
	who("Imani", 85.0, 55.6, 60)
	being("The Cherries", 65.4, 43.0, 45, 1.2); being("The Grapes", 42.6, 53.0, 60, 1.2); being("The Pineapple", 28.4, 32.6, 45, 1.2)
	being("The Canyon", 24.0, 9.6, 45, 1.5)
	p.block(Vector3(24, 0, 9.6), Vector3(4, 3, 4))
	p.things["@The Canyon"].reach = 4.4
	p.things["@The Canyon"].fix = true
	for i in 2: add("d_suds", [55.0, 50.6][i], [22.0, 28.6][i], i * 90, {"c": "ff9ac0"}, {"id": "edge%d" % i, "name": "A loose edge", "fix": true, "free": true, "s": 1.3, "look": "It's shivering. It's trying so hard not to."}); p.things["edge%d" % i].reach = 2.6
	_wob = []
	for q: Array in [[6, 34, 9, 13, "ff5a8a"], [48, 2, 10, 15, "ff7ab0"], [80, 14, 11, 12, "ff6a7a"], [4, 62, 8, 7, "e86ae0"], [98, 34, 6, 8, "ff9a60"], [66, 68, 6, 3, "ff7ab0"]]:
		var n := add("d_jellymesa", q[0], q[1], q[0] * 9, {"r": float(q[2]), "h": float(q[3]), "c": q[4], "g": 0.22}, {"y": 0.0})
		n.position.y = -8.0
		_wob.append(n)
	add("d_bigspoon", 88, 40, 45, {}, {"id": "spoon", "name": "A spoon", "y": 0.0}); node("spoon").position.y = -4.0
	for i in 6: add("rock", 78.6 + fmod(i * 7.3, 19.0), 50.4 + fmod(i * 5.9, 17.0), i * 60, {}, {"solid": true})
	for i in 5: add("pine", [80, 97, 96, 84, 90][i], [62, 57, 50, 67, 49][i], i * 40, {"n": i % 3}, {"solid": true, "s": 1.2})
	add("d_fruit", 71.0, 47.6, 20, {"n": 0}, {"s": 0.5}); add("d_fruit", 48.4, 56.0, 60, {"n": 1}, {"s": 0.5}); add("d_berry", 34.0, 37.0, 0, {}, {"s": 1.0})
	for i in 24: add("d_bubbles", fmod(i * 17.3, 100.0), fmod(i * 11.9, 70.0), i * 30, {}, {"y": 0.0}).position.y = -6.0
	bed(30.0, 14.6, 0, "ff8ab0", true)
	sock(47.8, 20.4)
	lines = {"@Imani": [[["Imani", "Don't look at it! If you LOOK at it I'll go AGAIN!"]]], "@The Canyon": [[["The Canyon", "Mmmf."], "It's biting its lip. It's about forty feet of lip."]],
		"@The Cherries": [[["The Cherries", "We're BOTH in it. We're a double act."]]], "@The Grapes": [[["The Grapes", "We had to vote on whether to say hello. Hello."]]], "@The Pineapple": [[["The Pineapple", "I'm from a tin. I've seen things. Mostly syrup."]]],
		"spoon": ["DO NOT USE EXCEPT IN CASE OF PUDDING."]}
	fixes = {"@The Canyon": {"duster": [["The Canyon", "MMMMF! Mm! Mm-mm! (please don't)"]], "spray": [["The Canyon", "Mm. (refreshing)"]]}, "@Imani": {"duster": [["Imani", "HA! No! Stop! HA HA! I'll fall in the CUSTARD!"]]}}


func _pad(from: int, to: int, id: String) -> void:
	var a := Vector2(TOPS[from][0], TOPS[from][1])
	var b := Vector2(TOPS[to][0], TOPS[to][1])
	var side := (b - a).normalized().orthogonal() * (2.0 if id.begins_with("back") else -2.0) # there on one side, back on the other
	var q := a + (b - a).normalized() * (float(TOPS[from][2]) - 2.6) + side
	add("d_boing", q.x, q.y, rad_to_deg(atan2(-(b - a).x, -(b - a).y)), {}, {"id": id, "name": "A pad", "free": true})
	p.things[id].to = b - (b - a).normalized() * (float(TOPS[to][2]) - 5.2)


func _isle(at_: Vector3) -> int:
	var best := 0
	var far := INF
	for i in TOPS.size():
		var d := Vector2(at_.x - TOPS[i][0], at_.z - TOPS[i][1]).length() - float(TOPS[i][2])
		if d < far:
			far = d
			best = i
	return best


func nooks() -> Array: return TOPS.map(func(q: Array) -> Array: return [q[0], q[1], float(q[2]) * 0.45])


func via(to: Vector3) -> Vector3:
	var a := _isle(you())
	var b := _isle(to)
	if a == b: return to
	return at("pad%d" % a if b > a else "back%d" % (a - 1))


func after(id: String) -> void:
	match id:
		"jelly_tell": node("bed").visible = true
	if id.begins_with("jelly_steady:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	var held := 1.0 if s.past("jelly_steady") else 1.8
	for i in _wob.size():
		var k := sin(_t * (2.2 + i * 0.3)) * 0.025 * held
		_wob[i].scale = Vector3(1.0 + k, 1.0 - k * 1.4, 1.0 + k)
	if p.things.has("@The Canyon"): node("@The Canyon").scale = Vector3(1.5 + sin(_t * 9.0) * 0.03 * held, 1.5 - sin(_t * 9.0) * 0.05 * held, 1.5)
	if g.busy > 0: return
	for i in 5:
		for id: String in ["pad%d" % i, "back%d" % i]:
			if (at(id) * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 1.15:
				var to: Vector2 = p.things[id].to
				node(id).scale = Vector3(1.2, 0.4, 1.2)
				grow(node(id), 1.0, 0.5)
				g.leap(Vector3(to.x, 0, to.y), 6.5, 1.15)
				return


func _imani(_id: String) -> void:
	g.cam(Vector3(44, 0, 30), 50.0)
	await g.talk(["Room 5's had the carpet cleaned. It didn't help. Now it's a canyon, and the canyon's strawberry."])
	g.cam_back()
	await g.talk([["Imani", "HA HA HA! Oh! Oh, help. Oh, it HURTS. It did the NOISE again!"], ["You", "What noise?"], ["Imani", "It goes..."], "She can't. She has to hold on to a rock.", ["Imani", "It's trying to tell me something. It keeps starting, and then it goes, and then I go, and then I wake up and I never KNOW."],
		["Imani", "Somebody told it a joke. A long, long time ago. And they never told it the END."], ["You", "It's been holding it in?"], ["Imani", "The whole CANYON has! Look at it! If it goes before it's heard the last bit, it'll come DOWN!"], ["Imani", "The fruit might know. They were in there at the time."], "The yellow pads look bouncy. You're wearing sensible shoes. You'll manage."])


func _fruit(id: String) -> void:
	Sound.play("squeak", -4.0, 1.2)
	await g.talk({"@The Cherries": [["The Cherries", "The joke? We've got the START of it!"], ["The Cherries", "\"A very big fellow walks into a motel...\""], ["You", "And?"], ["The Cherries", "And that's when we got set. We've been dining out on it for years. We've been dined ON, some of us."]],
		"@The Grapes": [["The Grapes", "We have the middle. We had a show of hands. We haven't got hands."], ["The Grapes", "\"...and he says, 'I'd like a wake-up call.' And the girl on the desk says, 'What time?'\""], ["You", "What does he say?"], ["The Grapes", "Oh, we argue about that. It's split the bunch."]],
		"@The Pineapple": [["The Pineapple", "I've got the bit just before the end. It's the worst bit to have."], ["The Pineapple", "\"...and he lies down, and he thinks about it, and he says...\""], ["The Pineapple", "And then somebody put the lid on."], ["You", "So nobody knows how it finishes."], ["The Pineapple", "Kid, I've been in a tin with that since 1911."]]}[id])


func _steady(id: String) -> void:
	Sound.play("fizz")
	g.bark({"edge0": "Shh. Shh. It's setting.", "edge1": "There. It took a very deep breath."}[id])
	await g.wait(0.5)


func _tell(_id: String) -> void:
	g.cam(node("@The Canyon"), 14.0)
	var i := await g.ask("You", "A very big fellow walks into a motel and asks for a wake-up call. \"What time?\" says the girl on the desk. He lies down. He thinks about it. And he says...", ["\"Surprise me.\"", "\"When it's set.\"", "\"What time have you GOT?\"", "\"Zzzzzzzzz.\""])
	Sound.music("")
	await g.talk([["The Canyon", "..."], ["The Canyon", "..."], ["The Canyon", ["Surprise... him...", "When it's... SET...", "What time have you... got...", "He's... he's ASLEEP..."][i]], ["The Canyon", "Mm."], ["The Canyon", "Mm hm."], ["The Canyon", "MmmmmmmHAHAHAHAHAHAHA!"]])
	Sound.play("cheer")
	Sound.play("boom", -2.0)
	g.stage.shake = 1.6
	g.cam(Vector3(40, 4, 24), 54.0)
	for n: Node3D in _wob:
		var t := n.create_tween()
		for k in 5: t.tween_property(n, "position:y", -8.0 + [3.0, 0.0, 2.0, 0.0, 0.0][k], 0.28 if g.robot == null else 0.01)
	await g.wait(1.6)
	Sound.music("jelly")
	await g.talk(["It goes off like a brass band falling into a swimming pool. Every mesa in the canyon goes up, and comes down, and goes up again.", ["The Cherries", "(a long way off) SO THAT'S IT!"], ["The Grapes", "WE SAID SO! SIX OF US SAID SO!"]])
	g.cam_back()
	g.stage.shake = 0.4
	await g.talk([["The Canyon", "Oh. Oh, that's better. Oh, I've needed that."], ["Imani", "(from the rock) WHAT DID IT SAY?"], ["You", "I'll tell you at checkout!"], ["The Canyon", "Do you know, I never felt like I could? Everybody's so careful round here. Everybody whispers."], ["You", "Who told it to you? The joke?"], ["The Canyon", "Him. The big fellow. He said it wasn't finished yet."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
