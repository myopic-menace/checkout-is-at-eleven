class_name GoodBoy
extends Dream
## Room 7. Biscuit is a dog. He has one question, and he's been too polite to ask it.

var on := false # Biscuit's back
var _t := 0.0
var _hop := 0
const RUN := [Vector2(46, 22), Vector2(66, 30), Vector2(58, 52), Vector2(34, 50), Vector2(22, 34)]
const LETTERS := [Vector2(30, 14), Vector2(66, 14)]


func _init() -> void:
	key = "dog"
	room = 7
	guest = "Biscuit"
	called = "The Good Boy"


func steps() -> Array:
	return [
		{"id": "hello", "goal": "Meet the guest", "sub": "He's bigger in here.", "at": "@Biscuit", "do": _hello},
		{"id": "balls", "goal": "Find the three best balls", "sub": "Biscuit knows them when he smells them.", "at": ["ball_first", "ball_good", "ball_couch"], "verb": "Sniff it", "do": _ball},
		{"id": "chase", "goal": "Catch The Squirrel", "sub": "Run at it!", "start": _off, "live": _chase, "bot": func() -> Vector3: return at("@The Squirrel"), "arrow": func() -> Vector3: return at("@The Squirrel") + Vector3(0, 6.4, 0), "do": _caught},
		{"id": "boots", "goal": "Go and ask The Boots", "sub": "They're the biggest thing in the garden. They've got their back to him.", "at": "@The Boots", "do": _boots},
		{"id": "tickle", "goal": "Get The Boots to say it", "sub": "There must be something on the cart for a person who won't unbend.", "at": "@The Boots", "tool": "duster", "do": _tickle, "no": {"vacuum": "The laces went up, and came back down. Not a word.", "iron": "They have a lovely crease in them now. They still won't bend."}},
		{"id": "bed", "goal": "Make the bed", "sub": "His basket. It's the size of a bandstand.", "at": "bed", "verb": "Make it", "do": _bed}]


const TREES := [[4, 40], [46, 60], [84, 40], [38, 5], [4, 5]] # the big ones


func build() -> void:
	dreamland(88, 66, "4f9448", 6, "7a86b8", 0.58, {"bg": Color("1c3a52"), "sun": Color("ffb070"), "se": 1.15, "rot": Vector3(-26, 62, 0), "sat": 1.12}, "dog", 21.0)
	p.trees = [["tree", {"n": 0}], ["tree", {"n": 1}], ["bush", {}]]
	p.spots = {"in": Vector3(76, 0, 56)}
	being("Biscuit", 71.0, 51.5, 60, 3.4)
	p.things["@Biscuit"].reach = 4.2
	node("@Biscuit").set_meta("id", "@Biscuit")
	being("The Squirrel", RUN[0].x, RUN[0].y, 40, 1.35)
	p.things["@The Squirrel"].reach = 3.4
	add("d_boot", 17.0, 12.0, 35, {}, {"s": 2.0, "solid": true})
	being("The Boots", 10.6, 19.6, 40, 2.0)
	p.block(Vector3(10.6, 0, 19.6), Vector3(4.4, 4, 6))
	p.things["@The Boots"].reach = 6.4
	p.things["@The Boots"].fix = true
	# the furniture. It's a garden, but he's never been clear about where indoors stops
	add("couch", 76, 22, 270, {"c": "a86a8a"}, {"s": 6.0, "solid": true})
	add("lamp", 82, 10, 0, {}, {"s": 5.0, "solid": true})
	add("d_hydrant", 40, 30, 40, {}, {"id": "hydrant", "name": "The hydrant", "s": 2.2}); p.things["hydrant"].reach = 4.4
	add("d_hydrant", 69, 6.4, 40, {}, {"s": 1.4, "solid": true}); add("d_hydrant", 14, 56, 40, {}, {"s": 1.6, "solid": true})
	add("mailbox", 30, 40, 40, {}, {"id": "mail", "name": "The mailbox", "s": 3.4}); p.things["mail"].reach = 3.6
	add("doghouse", 30, 60, 200, {}, {"s": 3.0, "solid": true})
	add("d_ball", 60, 40, 30, {"r": 1.6}, {"id": "ball_first", "name": "The first ball"})
	add("d_ball", 25, 24, 30, {"r": 1.6}, {"id": "ball_good", "name": "The good ball"})
	add("d_ball", 70.4, 23, 80, {"r": 1.4}, {"id": "ball_couch", "name": "The one that went under the couch"})
	for b: String in ["ball_first", "ball_good", "ball_couch"]: p.things[b].reach = 3.6
	var big := [[17.0, 12.0, 4.0], [76.0, 22.0, 8.0], [82.0, 10.0, 2.6], [40.0, 30.0, 2.2], [69.0, 6.4, 1.8], [14.0, 56.0, 1.8], [30.0, 40.0, 1.6], [30.0, 60.0, 3.6], [60.0, 40.0, 1.8], [25.0, 24.0, 1.8], [18.6, 27.6, 2.6], [RUN[0].x, RUN[0].y, 1.6]] + TREES.map(func(q: Array) -> Array: return [q[0], q[1], 1.2])
	var bones: Array = [] # nothing's lying in anything else
	for i in 14:
		var at_ := Vector2(6.0 + fmod(i * 19.1, 76.0), 5.0 + fmod(i * 11.3, 56.0))
		var s_ := 1.0 + (i % 3)
		if big.any(func(q: Array) -> bool: return at_.distance_to(Vector2(q[0], q[1])) < q[2] + s_ * 0.6): continue
		add("d_bone", at_.x, at_.y, i * 50, {}, {"s": s_})
		bones.append([at_.x, at_.y, s_ * 0.6])
	for i in 90:
		var x := 3.0 + fmod(i * 17.9, 82.0)
		var z := 3.0 + fmod(i * 9.7, 60.0)
		if Vector2(x, z).distance_to(Vector2(72, 53)) > 5.0 and Vector2(x, z).distance_to(Vector2(11, 20)) > 7.0 and (big + bones).all(func(q: Array) -> bool: return Vector2(x - q[0], z - q[1]).length() > q[2] + 0.5): add("d_ball", x, z, i * 40, {"r": 0.24 + (i % 5) * 0.09})
	for q: Array in TREES: add("tree", q[0], q[1], q[0] * 7, {"n": int(q[0]) % 3}, {"s": 2.6, "solid": true})
	for i in 7: # what he'd like to be told
		var w: String = "GOODBOY"[i]
		var n := add("d_letter", 24 + i * 5.4 + (3.0 if i > 3 else 0.0), 7.5, 0, {"t": w, "n": i}, {"id": "letter%d" % i, "name": w})
		n.position.y = -9.0
	bed(18.6, 27.6, 0, "c86a3a", true)
	add("d_dogbed", 18.6, 27.6, 0, {}, {"id": "basket", "name": "His basket"})
	node("basket").visible = false
	soap("soap_duck", 80.6, 60.0)
	lines = {"@Biscuit": [[["Biscuit", "HELLO. HELLO. HELLO."]]], "@The Squirrel": [[["The Squirrel", "You can look."]], [["The Squirrel", "You'll never catch me. It's nothing personal, it's in the contract."]]],
		"@The Boots": [["They go up, and up, and somewhere above the clouds there's a cough."], ["The Boots look at their watch. It's a cloud with hands."]],
		"hydrant": [["Biscuit", "THIS ONE. THIS IS THE ONE. EVERYBODY'S BEEN HERE."], "It's been read more than the paper."],
		"mail": ["It's full of letters to the mailman. They all say I AM SORRY, I GET EXCITED."]}
	lines["hydrant"][0] = [["Biscuit", "THIS ONE. THIS IS THE ONE. EVERYBODY'S BEEN HERE."]]
	on = false
	_hop = 0


func after(id: String) -> void:
	match id:
		"dog_hello": on = true
		"dog_chase":
			_hop = RUN.size()
			_place("@The Squirrel", Vector3(40, 0, 36))
		"dog_tickle":
			on = false
			for i in 7: node("letter%d" % i).position.y = 0.0
			node("bed").visible = true
			node("basket").visible = true
			if g.riding:
				g.riding = null
				g.ride_y = 0.0
				g.put_you(Vector3(23.5, 0, 28.5), 225)
			_place("@Biscuit", Vector3(16.4, 0, 25.4))
			node("@Biscuit").rotation.y = PI / 4.0 # half in it
	if id.begins_with("dog_balls:"): gone(id.get_slice(":", 1))


func _place(id: String, to: Vector3) -> void:
	node(id).position = to
	p.things[id].at = to


func tick(dt: float) -> void:
	_t += dt
	if on and g.riding == null:
		g.riding = node("@Biscuit")
		g.ride_y = 1.9
		_place("@Biscuit", you())
	if p.things.has("@The Squirrel") and _hop < RUN.size(): node("@The Squirrel").position.y = absf(sin(_t * 5.0)) * 0.3


func _hello(_id: String) -> void:
	g.cam(node("@Biscuit"), 30.0)
	await g.talk(["In Room 7 there was a bed and a small brown dog. In here there's a garden, and he's rather more dog."])
	g.cam_back()
	await g.talk([["Biscuit", "HELLO. I AM BISCUIT. ARE YOU THE BALL?"], ["You", "I'm the housekeeping."], ["Biscuit", "IS THAT A KIND OF BALL?"], ["You", "What's the matter, Biscuit?"], ["Biscuit", "NOTHING! IT IS ALL GREAT! THERE IS GRASS!"], ["Biscuit", "...I have a question for The Boots. But I should bring them something. You can't just ASK."], ["Biscuit", "I will bring the three best balls and also The Squirrel. GET ON. GET ON. GET ON."], "There isn't a housekeeping rule about this. There's going to be."])
	g.give_tool("duster", "It's ticklish. Ask anybody.")
	Sound.play("cheer")


func _ball(id: String) -> void:
	Sound.play("squeak")
	await g.talk({"ball_first": [["Biscuit", "THE FIRST BALL! I was SMALL. It was BIGGER THAN ME. I bit it and it was STILL A BALL."]], "ball_good": [["Biscuit", "This is the good ball. I don't know why. It KNOWS why."], ["Biscuit", "I buried it ONCE. I dug and I dug and then the ground said OW."], ["You", "The ground did?"], ["Biscuit", "It was a NICE ow. It was ASLEEP. I put it all back."]],
		"ball_couch": [["Biscuit", "It went under the couch. For a YEAR. I could SEE it. I told EVERYBODY."], ["You", "How long were you lying there?"], ["Biscuit", "A YEAR."]]}[id])


func _off() -> void:
	if _hop > 0: return
	g.cam(node("@The Squirrel"), 22.0)
	await g.talk([["The Squirrel", "Oh look, it's you. Tuesday, is it?"], ["Biscuit", "!!!!!!!!!!!!"], ["The Squirrel", "Shall we?"]])
	g.cam_back()


func _chase(dt: float) -> bool:
	var q := at("@The Squirrel")
	var d := (q - you()) * Vector3(1, 0, 1)
	if _hop < RUN.size() - 1:
		if d.length() < 5.0 or _hop > 0 and _run_to != Vector3.ZERO:
			if _run_to == Vector3.ZERO:
				_hop += 1
				_run_to = Vector3(RUN[_hop].x, 0, RUN[_hop].y)
				Sound.play("chitter")
				g.bark(["", "Too slow!", "Left! No! Other left!", "Oh, you brought a friend!", "I'm... I'm just... catching my breath..."][_hop], node("@The Squirrel"), 6.2)
		if _run_to != Vector3.ZERO:
			var go := (_run_to - q) * Vector3(1, 0, 1)
			var n := q + go.limit_length(dt * 14.0)
			_place("@The Squirrel", Vector3(n.x, 0, n.z))
			node("@The Squirrel").rotation.y = atan2(go.x, go.z) if go.length() > 0.2 else node("@The Squirrel").rotation.y
			if go.length() < 0.3: _run_to = Vector3.ZERO
		return false
	if _run_to != Vector3.ZERO:
		var go := (_run_to - q) * Vector3(1, 0, 1)
		var n := q + go.limit_length(dt * 7.0)
		_place("@The Squirrel", Vector3(n.x, 0, n.z))
		if go.length() < 0.3: _run_to = Vector3.ZERO
	return d.length() < 4.0 and (_run_to == Vector3.ZERO or not _under_tree(q) and not _under_tree(you())) # and not where nobody'd see it


## Whether one of the big trees comes between that spot and the camera.
func _under_tree(q: Vector3) -> bool:
	for t: Array in TREES:
		var d := Vector2(t[0] - q.x, t[1] - q.z)
		var near := (d.x + d.y) * 0.7071 # how much nearer the camera it is
		if absf(d.x - d.y) * 0.7071 < 6.0 and near > -3.0 and near < 20.0: return true
	return false


var _run_to := Vector3.ZERO


func _caught(_id: String) -> void:
	Sound.play("caught")
	var here := PI / 4 # where it's looked at from. They turn to each other, but not so far that there's only a tail to see
	var over := at("@The Squirrel") - you()
	var turn := atan2(over.x, over.z)
	node("@The Squirrel").rotation.y = here + clampf(angle_difference(here, turn + PI), -0.9, 0.9)
	g.you.turn(here + clampf(angle_difference(here, turn), -0.9, 0.9))
	await g.talk([["The Squirrel", "..."], ["Biscuit", "..."], ["The Squirrel", "You caught me."], ["Biscuit", "I CAUGHT YOU."], ["The Squirrel", "Nobody's ever caught me. I don't... what happens now?"], ["Biscuit", "I DON'T KNOW. I NEVER GOT THIS FAR."], ["The Squirrel", "...Do you want to just sit here a bit?"], ["Biscuit", "YES PLEASE."],
		"They sit there a bit. It's a lovely evening.", ["The Squirrel", "What was it all for, then? The balls, and me?"], ["Biscuit", "I need to ask The Boots something."], ["The Squirrel", "Oh, pal. After all these years. Just ask them."]])


func _boots(_id: String) -> void:
	g.cam(at("@The Boots") + Vector3(0, 6, 0), 32.0)
	await g.talk([["Biscuit", "Um."], ["Biscuit", "I brought the balls. And I caught The Squirrel. He's nice."]])
	await g.talk([["The Boots", "(a long way up, somebody sighs, and looks for their keys)"], ["Biscuit", "Every day you go out. And I think, was it something I did? And then you come back! So I think, was it something I did?"],
		["Biscuit", "So I wondered. Was it. AM I."], ["The Boots", "(keys)"], ["Biscuit", "It's all right. They're busy. They've got a lot of up to look after."], ["You", "Hang on, Biscuit."]])
	g.cam_back()


func _tickle(_id: String) -> void:
	Sound.play("flutter")
	await g.talk(["You find the place, just above the sock."])
	g.stage.shake = 1.0
	Sound.play("boom", -6.0, 0.7)
	await g.talk([["The Boots", "Hoo."], ["The Boots", "Hoo hoo. Ha! Oh! Stop! Oh, there's a... who's that down there?"], "The sky bends down. It's got a cardigan on.", ["The Boots", "Is that you? Oh, look at you! Have you been here this whole time?"], ["The Boots", "WHO'S A GOOD BOY?"], ["Biscuit", "...WHO?"]])
	await g.ask("Biscuit", "WHO IS IT? DO YOU KNOW? WHO?", ["It's you.", "It's you, Biscuit.", "It has always been you."])
	Sound.play("win")
	g.cam(Vector3(42, 2, 12), 40.0)
	for i in 7:
		var n := node("letter%d" % i)
		slide(n, Vector3(n.position.x, 0, n.position.z), 0.5 + i * 0.22)
	await g.wait(2.6)
	await g.talk([["Biscuit", "IT'S ME!!!"], ["Biscuit", "IT'S ME! IT WAS ME! THE WHOLE TIME! EVERYBODY! IT'S ME!"], ["The Squirrel", "(from a long way off) Knew it!"]])
	await _laps()
	g.cam_back()


## There's only one thing to do with news like that.
func _laps() -> void:
	if g.robot:
		await g.talk(["He goes around the garden eleven times. Then he goes around his basket three times, and lies down."])
		return
	after("dog_tickle")
	g.put_you(Vector3(26.4, 0, 30.4), 250)
	g.cart.position = Vector3(28.6, 0, 32.0)
	var n := node("@Biscuit")
	var nut := node("@The Squirrel")
	var home := n.position
	var turn := nut.rotation.y
	g.cam(Vector3(42, 0, 33), 46.0)
	var been := [0]
	var run := func(a: float, mid: Vector3, r: Vector2, high: float) -> void:
		n.position = mid + Vector3(cos(a) * r.x, absf(sin(a * 7.0)) * high, sin(a) * r.y)
		n.rotation.y = atan2(-sin(a) * r.x, cos(a) * r.y)
	var garden := func(a: float) -> void:
		run.call(a, Vector3(43, 0, 34), Vector2(24, 15), 1.5)
		nut.rotation.y = atan2(n.position.x - nut.position.x, n.position.z - nut.position.z)
		var k := int(a / TAU)
		if k > been[0]:
			been[0] = k
			Sound.play("boing", -10.0, 0.8 + k * 0.08)
			g.bark(["", "\"One,\" says The Squirrel.", "\"Two.\"", "\"Three.\"", "\"Four...\"", "\"Five?\"", "\"Six, seven...\"", "\"...seven...\"", "\"EIGHT!\"", "\"Nine!\"", "\"TEN!\"", "\"ELEVEN!\""][k], nut, 5.0)
	await _to(n, Vector3(67, 0, 34), 1.0)
	var t := n.create_tween()
	t.tween_method(garden, 0.0, TAU * 11.0 + 0.01, 9.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	await g.talk([["Biscuit", "AND THE BASKET!"]])
	var bed_ := at("basket") * Vector3(1, 0, 1)
	g.cam(bed_ + Vector3(1.5, 0.5, 0.5), 17.0)
	await _to(n, bed_ + Vector3(5.0, 0, 0), 0.9)
	t = n.create_tween()
	t.tween_method(run.bind(bed_, Vector2(5.0, 5.0), 0.5), 0.0, TAU * 3.0 + 1.9, 3.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await t.finished
	await _to(n, home, 0.4)
	n.rotation.y = PI / 4.0
	nut.rotation.y = turn
	var s_ := n.scale
	t = n.create_tween() # and flop
	t.tween_property(n, "scale", Vector3(s_.x * 1.12, s_.y * 0.6, s_.z * 1.12), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.play("land", -4.0, 0.7)
	g.stage.shake = 0.5
	await t.finished
	Sound.play("sleep", -6.0, 1.1)
	await g.wait(1.0)
	await g.talk([["The Squirrel", "(out of breath) Eleven. And I was only watching."]])


func _to(n: Node3D, to: Vector3, secs: float) -> void:
	var from := n.position
	n.rotation.y = atan2(to.x - from.x, to.z - from.z)
	var t := n.create_tween()
	t.tween_method(func(k: float) -> void: n.position = from.lerp(to, k) + Vector3.UP * absf(sin(k * PI * 4.0)) * 0.9, 0.0, 1.0, secs)
	await t.finished


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
