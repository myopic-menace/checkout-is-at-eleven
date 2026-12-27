class_name Laundry
extends Dream
## Room 2. Professor Abara put the night sky through at sixty, and it said forty on the label.

var _t := 0.0
var _stars: Array = [] # [node, tired]
var _got := 0
var _flood := 0.0 # how far in the tide is
const HOPS := [Vector2(29.6, 34.0), Vector2(32.4, 32.6), Vector2(35.4, 31.6), Vector2(38.4, 31.2), Vector2(41.4, 30.6), Vector2(44.4, 30.0), Vector2(47.4, 29.2), Vector2(50.2, 28.0), Vector2(53.0, 27.0), Vector2(55.8, 26.4), Vector2(58.4, 25.6), Vector2(61.0, 24.8)]
const LINE := Vector2(33, 26)


func _init() -> void:
	key = "laundry"
	room = 2
	guest = "Professor Abara"
	called = "Laundry Night"


func steps() -> Array:
	return [
		{"id": "abara", "goal": "Find the Professor", "sub": "She's among the machines.", "at": "@Professor Abara", "do": _abara},
		{"id": "stars", "goal": "Catch seven loose stars", "sub": "They'll run, but they're only little.", "start": _loose, "live": _catch, "bot": _nearest, "arrow": func() -> Vector3: return _nearest() + Vector3(0, 1.6, 0), "do": _caught},
		{"id": "peg", "goal": "Hang them out in the right order", "sub": "There's a list. Of course there's a list.", "at": "line", "verb": "Hang them out", "do": _peg},
		{"id": "stains", "goal": "Get the stains out of the night", "sub": "Something pink's been in with the darks.", "at": ["stain0", "stain1", "stain2"], "tool": "spray", "do": _stain, "no": {"vacuum": "It's soaked in. It wants something lemony.", "iron": "You'd set it. Never iron a stain.", "duster": "You're just moving it about."}},
		{"id": "moon", "goal": "See to The Moon", "sub": "It shrank. It needs ironing out.", "at": "@The Moon", "tool": "iron", "do": _moon, "no": {"spray": "It's damp enough, it says.", "vacuum": "Not up the hose. Put it down.", "duster": "It giggles, but it stays small."}},
		{"id": "sock", "goal": "Look behind the last machine", "sub": "Something's humming in there. Small, and woolly.", "at": "@The Sock", "do": _sock},
		{"id": "pair", "goal": "Bring The Sock to the Professor", "sub": "It says not to say anything. It says you'll see.", "at": "@Professor Abara", "do": _pair},
		{"id": "bed", "goal": "Make the bed", "sub": "It's out on the edge, under everything.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(70, 56, "56749a", 5, "8c8cc0", 0.52, {"bg": Color("080a22"), "sun": Color("a0a8ff"), "se": 0.45, "sat": 1.08}, "laundry", 18.0)
	p.beyond = false
	p.low = -3.0
	p.cliff = Color("2a3a6a")
	p.cliff_p = 14
	for q: Array in [[0, 44, 16, 12], [60, 0, 10, 14], [44, 50, 26, 6], [62, 40, 8, 16], [0, 0, 6, 8]]: p.hole(q[0], q[1], q[2], q[3])
	p.ground(20, 40, 14, 12, Color("6a4a7a"), 16)
	p.spots = {"in": Vector3(57, 0, 45)}
	var cs := ["e86a4a", "e8c07a", "4a9ae8", "8a6ae8", "4ac8a0", "e85a9a"]
	for i in 6: add("d_washer", 13 + i * 8.6, 6, 0, {"c": cs[i], "n": i, "w": ["f0e0d0", "d8e8f0", "f0d0dc"][i % 3]}, {"id": "drum%d" % i, "name": ["Mars", "Jupiter", "Neptune", "Somewhere nobody's named", "Uranus. She's heard them all", "Venus"][i], "s": 2.2})
	for i in 4: add("d_washer", 5, 13 + i * 8.0, 90, {"c": cs[(i + 2) % 6], "n": i + 3, "w": ["d8f0e0", "f0e0d0", "d8e8f0"][i % 3]}, {"s": 2.0, "solid": true})
	for i in 6: p.things["drum%d" % i].reach = 5.0
	add("d_line", LINE.x, LINE.y, 0, {"bare": 1}, {"id": "line", "name": "The clothesline", "s": 1.5}); p.things["line"].reach = 6.0
	for i in 7: add("d_star", LINE.x - 8.2 + i * 2.7, LINE.y + 0.2, 20, {"c": "ffe08a", "s": 1.8}, {"id": "pegged%d" % i, "name": "A star", "y": 4.0 + absf(i - 3) * 0.2}).visible = false
	who("Professor Abara", 48, 36, 45)
	being("The Moon", 27, 36, 45, 1.2)
	p.things["@The Moon"].fix = true
	add("d_washer", 60.4, 21, 0, {"c": "8a8ab0", "n": 1, "w": "c8c8e0"}, {"s": 1.6, "solid": true})
	being("The Sock", 64.6, 22.6, 45, 1.3)
	for i in 3: add("d_stain", [18, 40, 52][i], [20, 17, 28][i], i * 70, {"n": i}, {"id": "stain%d" % i, "name": "A stain", "fix": true, "free": true, "s": 1.8, "look": ["It's a nebula. It's also a stain. It's a matter of who's looking.", "It's about nine light years across. It's gravy.", "It's got a little ring around it, where somebody dabbed at it, and gave up, in about the Ice Age."][i]}); p.things["stain%d" % i].reach = 3.4
	for i in 7: add("d_basket", [22, 46, 26, 54, 36, 14, 42][i], [32, 22, 14, 14, 40, 38, 44][i], 0, {"n": i}, {"s": 1.5, "solid": true})
	for i in 9: add("d_suds", [16, 32, 40, 14, 49, 31, 56, 22, 36][i], [13, 12, 12, 26, 11, 32, 34, 27, 46][i], i * 50, {}, {"s": 1.4})
	for i in 60: add("d_star", fmod(i * 17.7, 74.0) - 6.0, fmod(i * 11.3, 60.0) - 8.0, i * 40, {"c": ["ffe08a", "8af0ff", "ffa0e0"][i % 3], "s": 0.8}, {"y": 5.0 + (i % 6) * 1.5 if i % 3 else -3.0})
	add("d_whale", 60, 6, 200, {"c": "4a5ab8", "g": 0.4}, {"y": 5.0, "s": 1.8})
	add("d_bigmoon", 27, 30, 0, {}, {"id": "bigmoon", "name": "The Moon", "y": 13.0, "free": true})
	node("bigmoon").visible = false
	for i in HOPS.size(): add("d_stain", HOPS[i].x, HOPS[i].y, 20 + i * 4, {"n": 0}, {"id": "hop%d" % i, "free": true, "s": 0.3}).visible = false
	add("d_stain", 54.2, 41.6, 20, {"n": 0}, {"id": "print", "name": "A very small stain", "free": true, "s": 0.3, "look": "It's a footprint, and it's pink. It's a left. You have a look around for the right. There isn't one."})
	bed(26, 47, 0, "3a4a9a", true)
	soap("soap_cloud", 10.6, 40.6)
	lines = {"@The Moon": [[["The Moon", "Do I look small to you? Be honest. No. Don't."]]], "@The Sock": [[["The Sock", "I'm not odd. I'm just early."]]], "@Professor Abara": [[["Professor Abara", "Mind the comet. It's drip-dry."]]],
		"line": [["You could row to an island in one of those clothespins. You'd only go around in circles."]], "drum0": ["Red. It says WASH SEPARATELY. It's why nobody goes."], "drum1": ["It's been on spin for four billion years."], "drum2": ["There are fish in the porthole. They've got the window seats."], "drum3": ["Something in there waves. You wave back."], "drum4": ["It rolls along on its side. You'd have to be very sure of yourself."], "drum5": ["Hot wash. Very hot wash."]}
	fixes = {"@The Sock": {"iron": [["The Sock", "Ooh. Ooh. Do my heel."]], "vacuum": [["The Sock", "NO! That's how it happened last time!"]]}, "@Professor Abara": {"duster": [["Professor Abara", "I'm retired, dear, not antique."]]}}
	_stars = []
	_got = 0


func after(id: String) -> void:
	match id:
		"laundry_peg":
			for i in 7: node("pegged%d" % i).visible = true
		"laundry_moon":
			node("bigmoon").visible = true
			if p.things.has("@The Moon"): p.remove("@The Moon")
			p.glow = 0.72
			if g.place == p: g.stage.relight()
			for i in HOPS.size(): node("hop%d" % i).visible = true
		"laundry_sock":
			if p.things.has("@The Sock"): p.remove("@The Sock")
		"laundry_pair": node("bed").visible = true
	if id.begins_with("laundry_stains:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	var n := node("bigmoon")
	if _flood > 0.0: # everything that isn't nailed down
		for i in 6: node("drum%d" % i).position.y = _flood * (0.9 + sin(_t * 1.8 + i * 1.4) * 0.6)
	if n and n.visible: n.position.y = 13.0 + sin(_t * 0.5) * 0.4
	if p.things.has("@The Moon"): node("@The Moon").position.y = 0.15 + absf(sin(_t * 1.6)) * 0.25


func _abara(_id: String) -> void:
	g.cam(Vector3(30, 4, 14), 36.0)
	await g.talk(["Room 2 has a kettle, a chair and a view of the parking lot. It doesn't usually have Jupiter."])
	g.cam_back()
	await g.talk([["Professor Abara", "Oh, wonderful. You'll know about this. Is it cold for darks?"], ["You", "What's in there?"], ["Professor Abara", "The sky."], ["Professor Abara", "It was looking so grubby, and I'm retired, so I have the time. I took it down, I put it all in together, and I'm afraid I didn't read the label."],
		["Professor Abara", "The stars have come out of the dryer in no order at all. Something pink has run. And the Moon... well. The Moon was wool."], ["Professor Abara", "Forty years I kept those in order. I could have told you any one of them by its first name."], ["You", "We'll start with the stars."], "Behind you, the dryer goes ping. Seven small bright things look at you, look at each other, and make a run for it."])


func _loose() -> void:
	if not _stars.is_empty(): return
	_got = 0
	for i in 7:
		var n := add("d_star", [44, 36, 26, 20, 50, 42, 30][i], [40, 34, 22, 34, 20, 28, 40][i], 45, {"c": ["ffe08a", "8af0ff", "ffa0e0"][i % 3], "s": 1.7, "lit": 1}, {"y": 0.9})
		_stars.append([n, 0.0])


func _nearest() -> Vector3:
	var best := INF
	var at_ := you()
	for q: Array in _stars:
		var d: float = q[0].position.distance_to(you())
		if d < best:
			best = d
			at_ = q[0].position
	return at_ * Vector3(1, 0, 1)


func _catch(dt: float) -> bool:
	for q: Array in _stars.duplicate():
		var n: Node3D = q[0]
		var d := (n.position - you()) * Vector3(1, 0, 1)
		n.rotation.z += dt * 2.0
		if d.length() < 1.15:
			_stars.erase(q)
			_got += 1
			Sound.play("chime", -4.0, 0.8 + _got * 0.09)
			g.ui.goal("Catch seven loose stars", ("%d of 7. It's warm, and it's fizzing in your pocket." if _got == 1 else "%d of 7. They're warm, and your pocket's fizzing.") % _got)
			g.bark(["Got you. What's your name, then?", "It's giggling.", "Pocket. In. Now.", "That one bit me. Gently.", "It says it wasn't running, it was twinkling.", "Nearly. One behind the basket.", "That's everybody."][_got - 1])
			grow(n, 0.0, 0.25)
			continue
		if d.length() < 5.0 and q[1] < 4.0: # off it goes, till it's puffed
			q[1] += dt
			var to := n.position + d.normalized().rotated(Vector3.UP, sin(_t * 3.0) * 0.7) * dt * 4.2
			if p.floor_at(to) == 0.0 and not p.hits(to * Vector3(1, 0, 1), 0.4): n.position = Vector3(to.x, 0.9 + absf(sin(_t * 8.0)) * 0.5, to.z)
		elif d.length() > 7.0: q[1] = maxf(0.0, q[1] - dt)
	return _got >= 7


func _caught(_id: String) -> void:
	await g.talk([["Professor Abara", "(calling) There's a list on the clothespins, dear! I numbered them! I always number them!"]])


func _peg(_id: String) -> void:
	await g.play(Small.Stars.new({"head": "On the line", "name": "The Great Sock", "stars": [Vector2(0.34, 0.04), Vector2(0.36, 0.42), Vector2(0.3, 0.72), Vector2(0.5, 0.94), Vector2(0.78, 0.86), Vector2(0.6, 0.6), Vector2(0.56, 0.06)],
		"art": [[Vector2(0.34, 0.04), Vector2(0.36, 0.42), Vector2(0.3, 0.72), Vector2(0.5, 0.94), Vector2(0.78, 0.86), Vector2(0.6, 0.6), Vector2(0.56, 0.06), Vector2(0.34, 0.04)]]}))
	await g.talk([["Professor Abara", "The Great Sock! I found that one. 1974. They let me name it, and I'd had a long night."]])


func _stain(id: String) -> void:
	Sound.play("splash")
	gone(id)
	await g.wait(0.4)
	g.bark(["It fades to a nice clean dark. It's a funny shape, for a stain. It had a heel.", "Out it comes. The night's lemon scented now. That one had toes.", "Gone. That's three stains, and they were all of them a left foot."][clampi(so_many("laundry_stains"), 0, 2)])
	if so_many("laundry_stains") == 0: _from_the_board()


## It's got nothing to do up there but watch.
func _from_the_board() -> void:
	if g.robot: return
	await g.wait(5.0)
	if g.place == p and g.busy == 0 and G.step_id == "laundry_stains": g.bark("\"You've missed a bit!\" calls The Moon.")


func _moon(_id: String) -> void:
	await g.talk([["The Moon", "I was two thousand miles across."], ["The Moon", "I did tides."], ["You", "Hold still. Low heat."], ["The Moon", "Is it meant to tickle? Is it... oh. Oh, that's my sea. I can feel my seas."]])
	Sound.play("win", -4.0)
	grow(node("@The Moon"), 5.0, 1.2)
	await g.wait(1.3)
	g.cam(Vector3(27, 11, 30), 38.0)
	node("bigmoon").visible = true
	grow(node("bigmoon"), 1.0, 0.8)
	node("@The Moon").visible = false
	await g.wait(1.6)
	await g.talk(["It lifts off the ironing board, and goes on lifting, and the whole laundry turns silver.", ["The Moon", "That's better. Sorry about the laundry. I'll be lighting you now."], ["The Moon", "Oh, that's sweet. You can see it from up here. Somebody's tucked the whole valley in."], ["The Moon", "Right. Stand back. I'm going to see if I've still got it."], ["You", "Got what?"], ["The Moon", "TIDES."]])
	await _tide()
	g.cam_back()
	await g.talk([["Professor Abara", "Everything's up. Everything's in order. And I still feel I've left something in the machine."]])


## Every sud in the place comes in, and goes out again.
func _tide() -> void:
	var foam: Array[Node3D] = []
	if g.robot == null:
		for i in 80:
			var x := 7.0 + (i % 10) * 6.4 + sin(i * 2.4) * 2.0
			var z := 11.0 + int(i / 10) * 5.2 + cos(i * 1.7) * 1.6
			if Vector2(x, z).distance_to(Vector2(you().x, you().z)) < 3.5 or p.floor_at(Vector3(x, 0, z)) < -1.0: continue
			var n := add("d_suds", x, z, i * 50, {}, {"s": 3.2})
			n.position.y = -4.6
			foam.append(n)
	g.cam(Vector3(32, 2, 27), 46.0)
	Sound.play("splash", 0.0, 0.5)
	Sound.play("whoosh", 0.0, 0.5)
	g.stage.shake = 0.6
	var t := g.create_tween().set_parallel()
	t.tween_property(self, "_flood", 1.0, 0.1 if g.robot else 2.4).set_trans(Tween.TRANS_SINE)
	for n in foam: t.tween_property(n, "position:y", 0.2, 2.4).set_trans(Tween.TRANS_SINE).set_delay((60.0 - n.position.x) * 0.012)
	await t.finished
	await g.talk(["It comes in from the edges. It's suds, it's every sud in the universe, and it's up to your elbows.", "Jupiter floats by. So does somebody's cardigan. The Professor's standing on a basket, conducting."])
	if g.robot == null: await _adrift()
	Sound.play("whoosh", 0.0, 0.4)
	t = g.create_tween().set_parallel()
	t.tween_property(self, "_flood", 0.0, 0.1 if g.robot else 2.0).set_trans(Tween.TRANS_SINE)
	for n in foam: t.tween_property(n, "position:y", -4.8, 2.0).set_trans(Tween.TRANS_SINE).set_delay(n.position.x * 0.01)
	await t.finished
	for n in foam: n.queue_free()
	Sound.play("cheer", -8.0)
	for i in HOPS.size(): node("hop%d" % i).visible = true
	g.cam(Vector3(48, 1, 32), 28.0)
	await g.talk(["And out again, with the noise of somebody getting to the end of a milkshake.", ["The Moon", "STILL GOT IT!"], "It's left the whole floor clean. There's only one thing it couldn't shift. It's a row of little pink footprints.", "They're all the same foot. Something pink didn't just run. Something pink hopped."])


## What else is in the wash: [what, how it's made, how big, what's said when you bump into it].
const ADRIFT := [["d_pants", {"n": 1}, 1.7, "\"Excuse me,\" say the pants. There's nobody in them. They've got lovely manners."],
	["d_boot", {}, 0.28, "Bonk. A boot, going the other way. It's got its own wake."],
	["d_whale", {"c": "4a5ab8", "g": 0.4}, 0.5, "It's a whale. It says it was in with the delicates."],
	["d_star", {"c": "ffe08a", "s": 1.6}, 1.4, "That's an eighth star. \"Shh,\" it says. \"She only counted seven.\""],
	["d_paperboat", {}, 1.8, "Somebody's shopping list, folded into a boat. It says STARCH."],
	["d_teacup", {}, 1.8, "Tink. There's a storm in this one. It's only small."]]


## You're in a basket. It's half a minute of bumping into things, and there's nothing to win.
func _adrift() -> void:
	var tub := add("d_basket", you().x, you().z, 0, {"n": 3}, {"s": 1.7})
	var home := you()
	var all: Array = []
	for i in ADRIFT.size():
		var a := i * TAU / ADRIFT.size() + 0.5
		var q := home + Vector3(cos(a), 0, sin(a)) * (6.0 + (i % 3) * 2.5)
		var n := add(ADRIFT[i][0], clampf(q.x, 10.0, 56.0), clampf(q.z, 12.0, 42.0), i * 70, ADRIFT[i][1], {"s": ADRIFT[i][2]})
		all.append([n, Vector3(-sin(a), 0, cos(a)) * 0.8, false])
	g.you.pose = "sit"
	g.cam(tub, 17.0)
	var ride := Tub.new({"tick": _paddle.bind(tub, all)})
	_v = Vector3.ZERO
	_left = 30.0
	_kick = 0.0
	_met = 0
	g.ui.goal("")
	await g.play(ride)
	g.put_you(tub.position * Vector3(1, 0, 1), rad_to_deg(g.you.rotation.y))
	for q: Array in all: grow(q[0], 0.0, 1.4)
	grow(tub, 0.0, 0.4)
	g.cam(Vector3(32, 2, 27), 46.0)


## Half a minute of paddling about, that anybody can stop.
class Tub extends Mini:
	func teach() -> Array: return ["{move} to paddle, {use} to kick. Bump into things. That's all there is to it."]

	func step(dt: float) -> void:
		if not ended and o.tick.call(dt): end(1.0)

	func auto() -> void: end(1.0)

	func _draw() -> void:
		var r := Rect2(size.x / 2 - 250, size.y - 110, 500, 62)
		draw_rect(r, Color("1a1022"))
		draw_rect(r, UI.LINE, false, 2.0)
		middle(Vector2(size.x / 2, r.position.y + 26), "You're in a basket", 24, UI.TEAL)
		middle(Vector2(size.x / 2, r.end.y - 10), "Paddle: %s.  Kick: %s.  Bump into things." % [Controls.key("move"), Controls.key("use")], 20, UI.TEXT)


var _v := Vector3.ZERO
var _left := 0.0
var _kick := 0.0
var _met := 0


## Whether that's long enough.
func _paddle(dt: float, tub: Node3D, all: Array) -> bool:
	_left -= dt
	_kick -= dt
	var s := Controls.stick()
	var way := Vector3(s.x + s.y, 0, s.y - s.x) * 0.707
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): way = ((g.stage.to_ground(g.get_viewport().get_mouse_position(), 0.0) - tub.position) * Vector3(1, 0, 1)).limit_length(1.0)
	_v += way * dt * 13.0
	if Input.is_action_just_pressed("g_use") and _kick <= 0.0:
		_kick = 0.6
		_v += (way.normalized() if way.length() > 0.1 else Vector3(sin(tub.rotation.y), 0, cos(tub.rotation.y))) * 5.0
		Sound.play("splash", -8.0, 1.3)
	_v = (_v * exp(-dt * 0.9)).limit_length(9.0)
	var to_ := tub.position + _v * dt
	if to_.x < 9.0 or to_.x > 57.0 or p.hits(Vector3(to_.x, 0, tub.position.z), 0.9):
		if absf(_v.x) > 1.0: Sound.play("thud", -14.0, 1.4)
		_v.x = -_v.x * 0.8
	if to_.z < 10.0 or to_.z > 43.0 or p.hits(Vector3(tub.position.x, 0, to_.z), 0.9):
		if absf(_v.z) > 1.0: Sound.play("thud", -14.0, 1.4)
		_v.z = -_v.z * 0.8
	tub.position += _v * dt
	Sound.layer("tub", "lapping", -5.0 + minf(4.0, _v.length() * 0.6), 0.9 + _v.length() * 0.04)
	tub.position.y = _flood * 0.7 + sin(_t * 2.2) * 0.12
	tub.rotation.y += _v.length() * dt * 0.25
	tub.rotation.z = sin(_t * 1.9) * 0.08
	g.you.position = tub.position + Vector3(0, 1.55, 0)
	if _v.length() > 0.5: g.you.turn(atan2(_v.x, _v.z))
	for q: Array in all:
		var n: Node3D = q[0]
		var to := (n.position - tub.position) * Vector3(1, 0, 1)
		if q[2] == false: q[1] += -to.normalized() * dt * 0.35 # they've nowhere else to be
		q[1] = q[1] * exp(-dt * 0.35)
		if n.position.x < 9.0 or n.position.x > 57.0: q[1].x = absf(q[1].x) * (1.0 if n.position.x < 9.0 else -1.0)
		if n.position.z < 10.0 or n.position.z > 43.0: q[1].z = absf(q[1].z) * (1.0 if n.position.z < 10.0 else -1.0)
		n.position += q[1] * dt
		n.position.y = _flood * 0.8 + sin(_t * 1.7 + n.position.x) * 0.15
		n.rotation.y += q[1].length() * dt * 0.4
		if to.length() > 2.1 or (_v - q[1]).dot(to) <= 0.0: continue
		var push := to.normalized() * maxf(2.0, (_v - q[1]).length())
		q[1] += push
		_v -= push * 0.6
		Sound.play("bonk", -6.0, 0.9 + _met * 0.08)
		if q[2]: continue
		q[2] = true
		_met += 1
		g.bark(ADRIFT[all.find(q)][3], n, 2.6)
		if _met == all.size(): _left = minf(_left, 5.0) # that's everybody
	return _left <= 0.0


func _sock(_id: String) -> void:
	await g.talk([["The Sock", "Shh. I'm in hiding. I've been in hiding since 1974."], ["You", "Are those your footprints?"], ["The Sock", "...I used to be redder."], ["You", "Whose are you?"], ["The Sock", "Hers."], ["You", "Then what are you doing back here?"], ["The Sock", "Waiting till she's got a cold foot."],
		["You", "Till she's got a what?"], ["The Sock", "The tide's been in. She's been standing about. It'll be any minute now. Take me over. And don't say anything."]])
	var i := await g.ask("The Sock", "Have I still got my elastic?", ["\"You've got some.\"", "\"You look lovely.\"", "(Ping it.)"])
	G.flags["said_laundry"] = i
	if i == 2: Sound.play("boing", -8.0, 1.6)
	await g.talk([[["The Sock", "Some?"]], [["The Sock", "I didn't ask about lovely."]], ["Ping.", ["The Sock", "Ow. ...Good. Ow."]]][i])


func _pair(_id: String) -> void:
	var her := at("@Professor Abara")
	var n := being("The Sock", you().x + 1.4, you().z + 0.6, 45, 0.7) # it's hopped along behind you
	var step := (her - n.position) * Vector3(1, 0, 1)
	g.cam((her + n.position) / 2.0, 10.0)
	await g.talk([["Professor Abara", "Would you hold this, dear? I've got such a cold foot. It's only the left one. It's gone right through the..."], "She stops. She puts down the comet. She takes off her shoe, and looks at her foot as if it's somebody she used to know.",
		["Professor Abara", "I've had this before. I've had this very foot."], "You don't say anything. You've been told.", ["Professor Abara", "There was a roof. It was the observatory roof. I'd seen it on the plate, and I'd run up to be sure, and I'd only the one sock on. I meant to look for a minute."],
		["Professor Abara", "It was light when I came down. Nine hours. I never felt the cold at all. When on earth was that?"], ["The Sock", "February."]])
	if g.robot == null:
		slide(n, n.position + step * maxf(0.0, 1.0 - 1.3 / maxf(step.length(), 1.4)), 0.8)
		Sound.play("pop", -8.0, 1.2)
		await g.wait(0.9)
	await g.talk([["Professor Abara", "...Oh."], ["Professor Abara", "I looked everywhere for you."], ["The Sock", "You looked in the drawer."],
		["Professor Abara", "I kept the notes, and the coordinates, and the medal. I've been so careful to keep it all in order. I don't believe I've looked at it since."]])
	gone("@The Sock")
	await g.talk(["It goes on as if it had never been off. She sits down on the edge of everything, wiggles her toes, and looks up.", ["Professor Abara", "Would you mind doing the bed? I'll be a minute. I may be nine hours."]])
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
