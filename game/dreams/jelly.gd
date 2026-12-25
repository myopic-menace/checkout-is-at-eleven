class_name Jelly
extends Dream
## Room 5 again. Imani's canyon has been told most of a joke.
## It got all of it, only he fell asleep doing the actions, and that was the end. Now it knows, and it daren't laugh: he's still asleep.

var _t := 0.0
var _wob: Array = []
var _going := 0.0 # how long they'll be at it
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
		{"id": "words", "goal": "Catch the joke", "sub": "", "start": _loosen, "live": _bouncing, "bot": _next_bit, "arrow": func() -> Vector3: return _next_bit() + Vector3(0, 2.2, 0), "do": _caught},
		{"id": "steady", "goal": "Steady the canyon", "sub": "It's wobbling fit to come down. Warm it at the edges.", "at": ["edge0", "edge1"], "tool": "iron", "do": _steady, "no": {"vacuum": "SHLOOOP. No. NO. Reverse.", "spray": "It's lemon now. It's no steadier.", "duster": "DON'T TICKLE IT."}},
		{"id": "tell", "goal": "Tell it the joke", "sub": "And work out how it ends. He did all the actions, they said.", "at": "@The Canyon", "do": _tell},
		{"id": "loud", "goal": "Get somebody to go first", "sub": "The canyon won't. Imani's got both hands over her mouth.", "at": "@Imani", "do": _loud},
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
	for i in 2: add("d_suds", [55.0, 53.6][i], [22.0, 29.2][i], i * 90, {"c": "ff9ac0"}, {"id": "edge%d" % i, "name": "A loose edge", "fix": true, "free": true, "s": 1.3, "look": "It's shivering. It's trying so hard not to."}); p.things["edge%d" % i].reach = 2.6
	spring = Spring.new(g)
	_wob = []
	for q: Array in [[6, 34, 9, 13, "ff5a8a"], [48, 2, 10, 15, "ff7ab0"], [80, 14, 11, 12, "ff6a7a"], [4, 62, 8, 7, "e86ae0"], [98, 34, 6, 8, "ff9a60"], [66, 68, 6, 3, "ff7ab0"]]:
		var n := add("d_jellymesa", q[0], q[1], q[0] * 9, {"r": float(q[2]), "h": float(q[3]), "c": q[4], "g": 0.22}, {"y": 0.0})
		n.position.y = -8.0
		_wob.append(n)
	add("d_bigspoon", 88, 40, 45, {}, {"id": "spoon", "name": "A spoon", "y": 0.0}); node("spoon").position.y = -4.0
	for i in 6: if not i in [0, 3]: add("rock", 78.6 + fmod(i * 7.3, 19.0), 50.4 + fmod(i * 5.9, 17.0), i * 60, {}, {"solid": true})
	for i in 5: add("pine", [80, 97, 95, 84, 90][i], [62, 57, 53, 67, 49.4][i], i * 40, {"n": i % 3}, {"solid": true, "s": 1.2})
	add("d_fruit", 68.6, 50.6, 20, {"n": 0}, {"s": 0.5}); add("d_fruit", 48.4, 56.0, 60, {"n": 1}, {"s": 0.5}); add("d_berry", 33.0, 35.6, 0, {}, {"s": 1.0})
	for i in 24: add("d_bubbles", fmod(i * 17.3, 100.0), fmod(i * 11.9, 70.0), i * 30, {}, {"y": 0.0}).position.y = -6.0
	bed(30.0, 14.6, 0, "ff8ab0", true)
	sock(47.0, 24.2)
	lines = {"@Imani": [[["Imani", "Don't look at it! If you LOOK at it I'll go AGAIN!"]]], "@The Canyon": [[["The Canyon", "Mmmf."], "It's biting its lip. It's about forty feet of lip."]],
		"@The Cherries": [[["The Cherries", "We're BOTH in it. We're a double act."]]], "@The Grapes": [[["The Grapes", "We had to vote on whether to say hello. Hello."]]], "@The Pineapple": [[["The Pineapple", "I'm from a can. I've seen things. Mostly syrup."]]],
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
		"jelly_tell": _land(Vector3(28.4, 0, 9.4))
		"jelly_loud": node("bed").visible = true
	if id.begins_with("jelly_steady:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	var held := 1.0 if s.past("jelly_steady") else 1.8
	for i in _wob.size():
		var k := sin(_t * (2.2 + i * 0.3)) * 0.025 * held
		_wob[i].scale = Vector3(1.0 + k, 1.0 - k * 1.4, 1.0 + k)
	if p.things.has("@The Canyon"): node("@The Canyon").scale = Vector3(1.5 + sin(_t * 9.0) * 0.03 * held, 1.5 - sin(_t * 9.0) * 0.05 * held, 1.5)
	for i in _bits.size():
		var n: Node3D = _bits[i][0]
		if is_instance_valid(n): n.position.y = p.floor_at(n.position) + _bits[i][1] + sin(_t * 1.8 + i * 2.0) * 0.12
	if _going > 0.0: # everything that isn't tied down
		_going -= dt
		for f: String in ["@The Cherries", "@The Grapes", "@The Pineapple", "@" + guest]:
			var n := node(f)
			if n: n.position.y = p.floor_at(n.position) + absf(sin(_t * 7.0 + n.position.x)) * 1.6 * clampf(_going, 0.0, 1.0)
	if g.busy > 0: return
	if G.step_id == "jelly_words": _bounce(dt)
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
	await g.talk([["Imani", "HA HA HA! Oh! Sorry! SORRY. I'm being quiet! I've been asked to leave two libraries and a TRAIN."], ["Imani", "It did the NOISE again!"], ["You", "What noise?"], ["Imani", "It goes..."], "She can't. She has to hold on to a rock.", ["Imani", "It's trying to tell me something. It keeps starting, and then it goes, and then I go, and then I wake up and I never KNOW."],
		["Imani", "Somebody told it a joke. A long, long time ago. And they never told it the END."], ["You", "It's been holding it in?"], ["Imani", "The whole CANYON has! Look at it! If it goes before it's heard the last bit, it'll come DOWN!"], ["Imani", "The fruit might know. They were there when he TOLD it. Shh! Everybody around here says shh."], "The yellow pads look bouncy. You're wearing sensible shoes. You'll manage."])


func _fruit(id: String) -> void:
	Sound.play("squeak", -4.0, 1.2)
	await g.talk({"@The Cherries": [["The Cherries", "The joke? We've got the START of it!"], ["The Cherries", "\"A very big fellow walks into a motel...\""], ["You", "And?"], ["The Cherries", "He did the VOICES. He did the actions! He did the walking IN! And then we got set."], ["The Cherries", "We've been dining out on it for years. We've been dined ON, some of us."]],
		"@The Grapes": [["The Grapes", "We have the middle. We had a show of hands. We don't have hands."], ["The Grapes", "\"...and he says, 'I'd like a wake-up call.' And the girl on the desk says, 'What time?'\""], ["You", "What does he say?"], ["The Grapes", "He'd slowed down by then. He was yawning. We thought that was part of it. It's split the bunch."]],
		"@The Pineapple": [["The Pineapple", "I've got the bit just before the end. It's the worst bit to have."], ["The Pineapple", "\"...and he lies down, and he thinks about it, and he says...\""], ["The Pineapple", "He got right down on the floor to do that bit. And then it went quiet, and somebody said \"shh\", and somebody put the lid on."], ["You", "So nobody knows how it finishes."], ["The Pineapple", "Kid, I've been in a can with that since 1911."]]}[id])


## The bits have come off the fruit, and gone up. It's bouncier than it looks, up here: press as you land, and you go higher.
const BITS := [["walks into a motel...", 55.4, 27.2, 2.6], ["\"What time?\"", 53.0, 20.0, 4.2], ["and he says...", 47.6, 24.8, 5.8]]
var _bits: Array = [] # [what's floating, how high]
var spring: Spring
var _long := 0.0


func _loosen() -> void:
	if not _bits.is_empty(): return
	_long = 0.0
	for q: Array in BITS:
		var n := add("d_jokebit", q[1], q[2], 45, {"words": q[0]}, {"free": true})
		_bits.append([n, q[3]])
	g.ui.goal("Catch the joke", "It's come loose. {use} as you land, and you'll bounce higher.".replace("{use}", Controls.key("use")))


func _next_bit() -> Vector3: return (_bits[0][0].position if not _bits.is_empty() and is_instance_valid(_bits[0][0]) else Vector3(52, 0, 24)) * Vector3(1, 0, 1)


func _springy() -> bool: return _isle(you()) == 4 and Vector2(you().x - TOPS[4][0], you().z - TOPS[4][1]).length() < TOPS[4][2] + 0.6


func _bounce(dt: float) -> void:
	spring.tick(dt, _springy())
	if spring.up <= 0.0: return
	_long += dt
	for q: Array in _bits: # it's sorry for you, and comes down a bit
		if _long > 14.0: q[1] = maxf(1.0, q[1] - dt * 0.35)
	for q: Array in _bits.duplicate():
		var n: Node3D = q[0]
		if ((n.position - you()) * Vector3(1, 0, 1)).length() < 2.0 and spring.up > float(q[1]) - 0.9:
			_bits.erase(q)
			grow(n, 0.0, 0.3)
			_long = minf(_long, 6.0)
			Sound.play("chime", -3.0, 0.9 + (3 - _bits.size()) * 0.12)
			g.bark(["That's all of it. All but the end.", "Got it! It tickles.", "One bit. It's sticky. It's a very old joke."][clampi(_bits.size(), 0, 2)])


func _bouncing(_dt: float) -> bool:
	if g.robot and not _bits.is_empty() and _next_bit().distance_to(you() * Vector3(1, 0, 1)) < 2.0:
		_bits[0][0].queue_free()
		_bits.remove_at(0)
	return _bits.is_empty()


func _caught(_id: String) -> void: await spring.settle()


## The whole canyon, in a stack, trying not to.
class Wobbly extends Small2.Balance:
	func sits() -> bool: return false

	func _draw() -> void:
		frame(o.get("head", ""), "Lean the other way: %s" % Controls.key("move"))
		var foot := Vector2(area.get_center().x, area.position.y + 446)
		draw_line(area.position + Vector2(20, 450), area.position + Vector2(860, 450), Color("b86a4a"), 10)
		var cols := ["ff5a8a", "ffa060", "ff7ab0", "e07ae0", "ff6a7a", "ffb45a", "ff8ac0"]
		for i in 7:
			var shake_ := sin(t * (13.0 + i) + i) * (4.0 + 8.0 * absf(lean)) * (1.0 - gone * 0.7)
			var q := foot + Vector2(lean * i * i * 5.4 + shake_, -26 - i * 46)
			if ouch > 0.0: q = foot + Vector2((i - 3) * 104, -22 - absf(sin(ouch * 7.0 + i)) * 50.0 * ouch)
			var w := 168.0 - i * 17.0
			draw_set_transform(q, lean * i * 0.05, Vector2(1.0 + shake_ * 0.004, 1.0 - shake_ * 0.006))
			var c := Color(cols[i])
			draw_colored_polygon(PackedVector2Array([Vector2(-w, 24), Vector2(w, 24), Vector2(w * 0.9, -16), Vector2(w * 0.8, -23), Vector2(-w * 0.8, -23), Vector2(-w * 0.9, -16)]), Color(c, 0.92))
			draw_line(Vector2(-w * 0.72, -15), Vector2(w * 0.3, -15), c.lightened(0.5), 5)
			if i == 5: # it's got a face, and it's holding it
				for x: float in [-34.0, 34.0]:
					draw_circle(Vector2(x, -2), 8, Color("2a1420"))
					draw_circle(Vector2(x + 3, -5), 3, Color.WHITE)
				draw_line(Vector2(-14, 13), Vector2(14, 13), Color("2a1420"), 4)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		bar(area.position + Vector2(560, 26), 280, gone, UI.TEAL)
		if ouch > 0.0: middle(area.get_center() - Vector2(0, 120), "It's only jelly. It gets back up.", 26, UI.PINK, Kit.bold)


func _steady(id: String) -> void:
	Sound.play("fizz")
	g.bark({"edge0": "Shh. Shh. It's setting.", "edge1": "There. It took a very deep breath."}[id])
	await g.wait(0.5)
	if so_many("jelly_steady") == 1: # that's both, and now it's got to hold still
		await g.play(Wobbly.new({"head": "Hold it steady", "pace": 0.085}))


const ENDS := [["\"Surprise me.\"", ["The Canyon", "That's good. That's not it. I'd know. I'd be on the floor. I AM the floor."]], ["\"When it's set.\"", ["The Canyon", "...Is that about ME?"]], ["\"What time have you GOT?\"", ["The Canyon", "I thought of that one in 1950. It got me through the fifties."]]]
const NAP := "(Lie down. Don't say anything.)"


func _tell(_id: String) -> void:
	g.cam(Vector3(26.4, 2.0, 12.0), 15.0) # down a bit, so there's something to be seen lying on
	await g.walk(g.you, Vector3(27.0, 0, 12.0), 4.0, 45.0)
	g._trail.clear() # the cart waits at the back. It'd be in the way of the best bit
	g.cart.position = Vector3(28.0, p.floor_at(Vector3(28.0, 0, 5.0)), 5.0)
	await g.talk([["You", "A very big fellow walks into a motel and asks for a wake-up call. \"What time?\" says the girl on the desk."], ["The Canyon", "Mm! Mm!"]])
	var left := ENDS.duplicate()
	while true: # as many goes as it takes. It's waited this long
		var i := await g.ask("You", "And he lies down, and he thinks about it, and he says...", left.map(func(q: Array) -> String: return q[0]) + [NAP])
		if i >= left.size(): break
		await g.talk([left[i][1]])
		left.remove_at(i)
	Sound.music("")
	g.you.turn(deg_to_rad(-45), true) # sideways on, so it can see
	g.you.pose = "lie"
	await g.talk(["You lie down on the strawberry, and shut your eyes. You don't say anything at all.", ["The Canyon", "..."], ["The Canyon", "...What's he doing?"], ["You", "Zzz."], ["The Canyon", "He's ASLEEP?"], ["The Canyon", "He lay down to do the ACTIONS, and he... That wasn't a PAUSE?"]])
	g.you.pose = "stand"
	g.stage.shake = 0.5
	await g.talk([["The Canyon", "I thought it was his TIMING! I've waited a hundred years for the end, and that WAS the end!"], ["The Canyon", "Mm. Mmmmf. MMMMMF. No. No! I can't!"],
		["You", "Why not?"], ["The Canyon", "He's still DOWN there. They all said shh, he's only just dropped off. If I go, I'll WAKE him!"], ["Imani", "(a long way off) Is it FUNNY? Can I COME?"]])
	Sound.music("jelly")
	for k in 3:
		Sound.play("boing", -14.0 + k * 5.0, 0.9 + k * 0.1)
		await g.wait(0.35)
	_land(Vector3(28.4, 0, 9.4))
	if g.robot == null:
		var im: Node3D = node("@" + guest)
		var there := im.position
		var from := there + Vector3(30, 14, 22)
		var t := im.create_tween()
		t.tween_method(func(k: float) -> void: im.position = from.lerp(there, k) + Vector3(0, sin(k * PI) * 5.0, 0), 0.0, 1.0, 1.0)
		await t.finished
	Sound.play("squeak", 0.0, 0.8)
	g.stage.shake = 0.3
	await g.talk(["She comes down flat on the strawberry, with both hands over her mouth."])
	g.cam_back()


func _land(to: Vector3) -> void:
	var im := node("@" + guest)
	if im == null: return
	im.position = Vector3(to.x, p.floor_at(to), to.z)
	p.things["@" + guest].at = im.position
	if p.folk.has(guest) and not s.past("jelly_loud"): # both hands over the mouth, and shaking
		p.folk[guest].pose = "cower"
		p.folk[guest].turn(deg_to_rad(40), true)


## Two of them, each being good for the other's sake.
func _loud(_id: String) -> void:
	g.cam(Vector3(26.8, 2.0, 11.4), 15.0)
	await g.talk([["Imani", "Mmf."], ["The Canyon", "Mmf."], ["Imani", "I'm being GOOD. I've had this one in since the grapes. They always say it's a bit much."], ["The Canyon", "They say that to me. I'm a canyon. I'm SUPPOSED to be a bit much."]])
	var i := await g.ask("You", "They're both looking at you. They've both gone purple.", ["\"You're allowed.\"", "\"He's slept through a hundred years.\"", "\"Shh.\""])
	Sound.music("")
	await g.talk([[["Imani", "..."], ["Imani", "Nobody's ever SAID that."]], [["The Canyon", "...He HAS, hasn't he?"]], ["It's the \"shh\" that does it."]][i] + [["Imani", "Pff."], ["The Canyon", "Pfff."], ["Imani", "PfffffffHAHAHAHAHAHAHAHA!"]])
	if p.folk.has(guest): p.folk[guest].pose = "cheer"
	Sound.play("cheer")
	Sound.play("boom", -2.0)
	g.stage.shake = 1.6
	g.cam(Vector3(40, 4, 24), 54.0)
	_going = 6.0
	for n: Node3D in _wob:
		var t := n.create_tween()
		for k in 7: t.tween_property(n, "position:y", -8.0 + [4.0, -0.5, 3.0, 0.0, 2.0, 0.0, 0.0][k], 0.28 if g.robot == null else 0.01)
	for k in 3:
		Sound.play("boing", -6.0, 0.7 + k * 0.15)
		await g.leap(g.you.position, 9.0 - k * 2.5, 1.2 - k * 0.2)
	await g.talk(["It goes off like a brass band falling into a swimming pool. Every mesa in the canyon goes up, and comes down, and goes up again.", ["The Cherries", "(a long way off) SO THAT'S IT!"], ["The Grapes", "WE SAID SO! SIX OF US SAID SO!"]])
	g.stage.shake = 0.0
	await g.wait(1.2)
	await g.talk(["And then it's quiet. Everybody looks at the floor."])
	Sound.play("sleep", -2.0, 0.55)
	g.stage.shake = 0.5
	await g.wait(1.2)
	await g.talk(["A very long way down, somebody turns over. And without waking up at all, they go: \"Huh.\"", ["The Canyon", "...He LIKED it."], ["Imani", "He laughs in his SLEEP! So do I! That's what I'm DOING!"]])
	_going = 0.0
	if p.folk.has(guest): p.folk[guest].pose = "stand"
	for f: String in ["@The Cherries", "@The Grapes", "@The Pineapple", "@" + guest]: # and down again
		if node(f): node(f).position.y = p.floor_at(node(f).position)
	Sound.music("jelly")
	g.cam_back()
	await g.talk([["The Canyon", "Do that again. The big one. I'll do the low bits."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
