class_name Socks
extends Dream
## Room 5. Doris has found out where the other ones go.

var _ball: Node3D
var _t := 0.0
var _yarn := Vector3.ZERO
var _line: Array = [] # the odd ones, walking behind you
var _trail: Array = []
const HOME := Vector3(23.0, 0, 21.0)
const DRAWER := Vector3(74.0, 0, 22.0)
const LONERS := [Vector2(47, 57), Vector2(30, 47), Vector2(15, 33), Vector2(52, 27), Vector2(66, 42)]
const HOLES := [Vector2(41, 34), Vector2(33, 26), Vector2(57, 49)]


func _init() -> void:
	key = "socks"
	room = 5
	guest = "Doris"
	called = "The Sock Desert"


func steps() -> Array:
	return [
		{"id": "doris", "goal": "Find Doris", "sub": "Follow the clothesline.", "at": "@Doris", "do": _doris},
		{"id": "pairs", "goal": "Pair up what's in the basket", "sub": "Six pairs. They've been in there since spring.", "at": "basket", "verb": "Have a rummage", "do": _pairs},
		{"id": "holes", "goal": "See to the holes", "sub": "Somebody's been at the desert. A warm iron and a patch should do it.", "at": ["hole0", "hole1", "hole2"], "tool": "iron", "do": _hole, "no": {"vacuum": "It takes out another row. Stop. STOP.", "spray": "It's a damp hole.", "duster": "It's a very tidy hole."}},
		{"id": "moth", "goal": "Have a word with The Moth", "sub": "It's wearing a bow tie. It's got crumbs on it.", "at": "@The Moth", "do": _moth},
		{"id": "wool", "goal": "Roll the wool to the needles", "sub": "Get behind it and push. It's only wool. There's just such a lot of it.", "start": _come, "live": _rolling, "bot": func() -> Vector3: return behind(_ball, HOME, 5.0), "arrow": func() -> Vector3: return (_ball.position if _ball else you()) + Vector3(0, 5.4, 0), "do": _knitted},
		{"id": "odd", "goal": "Walk the odd ones to the drawer", "sub": "Five of them. They'll follow anybody who'll look at them.", "start": _loners, "live": _leading, "bot": _next, "arrow": func() -> Vector3: return _next() + Vector3(0, 2.4, 0), "do": _paired},
		{"id": "frank", "goal": "Go and see Doris", "sub": "There's one more. It's a left.", "at": "@Doris", "do": _frank},
		{"id": "bed", "goal": "Make the bed", "sub": "Knitted, all at once, with a pattern on.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 68, "dccbae", 15, "a08cb0", 0.42, {"bg": Color("142e48"), "sun": Color("ffb070"), "se": 1.05, "rot": Vector3(-24, 62, 0), "sat": 1.1}, "socks", 17.0)
	p.trees = [["pine", {"n": 1}], ["pine", {"n": 2}]]
	p.spots = {"in": Vector3(84, 0, 58)}
	for i in 15: # it goes in drifts
		var x := 8.0 + fmod(i * 23.7, 78.0)
		var z := 6.0 + fmod(i * 15.3, 54.0)
		var r := 5.0 + (i * 3) % 4
		for j in 3: p.mound(x, z, r - j * 1.5, 0.22 + j * 0.24, Color(["d6c4a4", "e2d2b6", "ecdec4"][j]), 15)
	p.mound(HOME.x, HOME.z, 6.0, 0.0, Color("c8a888"), 15)
	for q: Array in [[16, 52, 1.7, 20, "e8dcc4", "c84a4a"], [84, 34, 1.5, 200, "3a7a72", "e8dcc4"], [58, 11, 1.8, 0, "e8dcc4", "d8a040"], [38, 63, 1.2, 180, "6a5a9a", "e8c8d8"], [8, 14, 1.4, 70, "c85a4a", "f0e0c0"], [89, 12, 1.4, 250, "4a6a9a", "e8dcc4"]]:
		add("d_bigsock", q[0], q[1], q[3], {"c": q[4], "w": q[5]}, {"s": q[2], "solid": true})
	add("d_needles", 21.0, 14.0, 20, {}, {"id": "needles", "name": "The needles", "solid": true, "look": "Click. Click. Click. There isn't anybody on the end of them."})
	_ball = add("d_wool", 60.0, 36.0, 0, {}, {"s": 1.5}) # you can see it from anywhere, and it can see you
	_ball.position.y = 4.0
	_ball.set_meta("high", 4.0); _ball.set_meta("rolls", 4.0); _ball.set_meta("always", true)
	_yarn = Vector3(50, 0, 41)
	add("d_drawer", DRAWER.x, DRAWER.z - 3.0, 0, {}, {"id": "drawer", "name": "The odd drawer", "solid": true, "look": "Every house has got one. This is where they all come out."})
	who("Doris", 76.0, 52.0, 40)
	_pegged(0)
	add("crate", 73.0, 49.0, 20, {}, {"id": "basket", "name": "The basket", "solid": true, "s": 1.4})
	for i in 3:
		add("d_hole", HOLES[i].x, HOLES[i].y, i * 40, {}, {"id": "hole%d" % i, "name": "A hole in the desert", "fix": true, "free": true, "s": 1.3, "look": "You look down it. There's another desert under this one. It's got a hole in it."}); p.things["hole%d" % i].reach = 2.6
		add("rug", HOLES[i].x, HOLES[i].y, 20, {"c": ["c84a4a", "3a8a8a", "e0a040"][i]}, {"id": "duck%d" % i, "name": "A patch", "free": true, "look": ["A nice square patch. It's got a duck on it. All the good ones have.", "This duck's facing the other way. He's had words with the first one.", "This one's a duck, too. She's got the same expression as Doris."][i]}).visible = false
	being("The Moth", 45.0, 30.0, 40, 1.3); node("@The Moth").visible = false
	for i in 5: # somebody's hung a line right across
		add("lamppost", 88.0 - i * 9.0, [55.0, 63.0, 52.0, 57.0, 42.0][i], 0, {}, {"solid": true})
	for i in 6: add("d_oddsock", [70, 60, 36, 26, 12, 80][i], [58, 20, 40, 60, 42, 44][i], i * 60, {"n": i * 2}, {"s": 2.4})
	bed(66.0, 30.0, 0, "c84a4a", true)
	soap("soap_cloud", 90.6, 63.6)
	sock(9.0, 60.0)
	_line = []
	_trail = []
	lines = {"@Doris": [[["Doris", "Mind the dunes, dear. They're lambswool. You can't put them on a hot wash."]]], "@The Moth": [[["The Moth", "I was INVITED. It said so on the label. \"100% wool\"."]], [["The Moth", "The desert's a bit rich. I'd recommend the scarf."]]],
		"basket": ["They've all got their backs to you."]}
	fixes = {"@The Moth": {"vacuum": [["The Moth", "Madam! Sir! I have a RESERVATION!"]], "duster": [["The Moth", "Oh, how do you do. Are you here alone?"], "It thinks the duster's another moth. It's straightened its tie."]}}


func nooks() -> Array: return [[76, 50, 8], [50, 40, 9], [30, 40, 8], [62, 24, 6]]


func after(id: String) -> void:
	match id:
		"socks_holes":
			node("@The Moth").visible = true
			_pegged(1)
		"socks_wool":
			_table(1.0)
			if is_instance_valid(_ball):
				_ball.visible = false
			node("bed").visible = true
		"socks_odd":
			_pegged(2)
			for i in 5: add("d_loner", 70.6 + i * 1.7, 24.0 + (i % 2) * 0.6, 20 - i * 10, {"n": i}, {"free": true})
	if id.begins_with("socks_holes:"):
		var i := id.get_slice("hole", 2)
		gone("hole" + i)
		node("duck" + i).visible = true


## Somebody's been at that line whenever you've had your back turned.
func _pegged(how: int) -> void:
	if p.things.has("lefts"): p.remove("lefts")
	add("d_lefts", 75.0, 43.0, 45, {"how": how}, {"id": "lefts", "name": "A clothesline", "free": true, "look": ["Eleven brown socks. They're all lefts. Whoever hung them up has done it by the toe.", "Eleven brown lefts. They've been done again, by the heel. There's a pin on the ground, where somebody lost their temper.", "Eleven brown lefts, by the cuff, two pins each. They're dead straight."][how]})
	p.things["lefts"].reach = 3.0


func tick(dt: float) -> void:
	_t += dt
	var m := node("@The Moth")
	if m and m.visible:
		m.position.y = p.floor_at(m.position) + 0.5 + sin(_t * 2.0) * 0.25
		m.scale = Vector3(1.3 + absf(sin(_t * 7.0)) * -0.25, 1.3, 1.3)
	for i in _line.size(): # the odd ones, one behind another
		var n: Node3D = _line[i]
		var k := _trail.size() - 1 - (i + 1) * 4
		if k >= 0:
			var to: Vector3 = _trail[k]
			var go := (to - n.position) * Vector3(1, 0, 1)
			var at_ := n.position + go.limit_length(dt * 7.0 * (1.0 if g.robot == null else 3.0))
			n.position = Vector3(at_.x, p.floor_at(at_) + (absf(sin(_t * 9.0 + i)) * 0.3 if go.length() > 0.3 else 0.0), at_.z)
			if go.length() > 0.2: n.rotation.y = lerp_angle(n.rotation.y, atan2(go.x, go.z), dt * 8.0)


func _doris(_id: String) -> void:
	g.cam(Vector3(48, 3, 38), 50.0)
	await g.talk(["The door of Room 5 is warm. It smells of the inside of a drawer.", "You step in, and the ground's knitted. So are the hills. So's the horizon. Somebody cast on a desert, and never stopped."])
	g.cam_back()
	await g.talk([["Doris", "Oh, it's you, dear. Look at it."], ["You", "Is this where they go?"], ["Doris", "Forty-four years I've been putting them in, in twos, and getting them out in ones. I thought it was the filter."], ["Doris", "They come HERE. They're having a lovely time. There's one over there with a DRINK."],
		["Doris", "And that's not my pinning."], "There's a line behind her, with eleven brown socks on it. They've been hung up by the toe.", ["Doris", "Who pins a sock by the toe?"], ["You", "Do you want to go home?"], ["Doris", "I can't, dear. There's a basket needs pairing. You can't leave a basket."]])


func _pairs(_id: String) -> void:
	var k := await g.play(Small2.Pairs.new({"head": "Six pairs, in there somewhere", "n": 6 if g.robot == null else 4}))
	await g.talk([["Doris", "Not one left over! That's never HAPPENED!" if k > 0.6 else "There. That's a basket. You've got a good eye, once it's warmed up."], "She looks at the bottom of the basket. You can see the desert through it. There's a hole in it, and it goes all the way down.", ["Doris", "...Now, that wasn't there when I bought it."]])
	g.give_tool("iron", "A patch, and a bit of heat. Don't press down, just think about it.")


func _hole(id: String) -> void:
	Sound.play("fizz", -8.0, 0.7)
	g.bark({"hole0": "Hiss. There's a duck on it. It's an excellent patch.", "hole1": "Hiss. Something, underneath, says \"I was USING that.\"", "hole2": "Hiss. Good as new. Better. It's got a duck."}[id])
	await g.wait(0.6)
	if so_many("socks_holes") == 2 and g.robot == null: await _ducks(id)


## The other two come to see the new one. It's very nice of them. It isn't what they're for.
func _ducks(id: String) -> void:
	var new := int(id.right(1))
	var all: Array = [0, 1, 2].filter(func(i: int) -> bool: return i != new)
	node("duck%d" % new).visible = true
	node(id).visible = false
	var to := node("duck%d" % new).position
	g.cam(to + Vector3(0, 0, 0), 17.0)
	await g.wait(0.5)
	for i: int in all: _waddle(node("duck%d" % i), to + Vector3(-3.4, 0, 1.2).rotated(Vector3.UP, 0.0 if i == all[0] else 1.5), 1.6)
	Sound.play("flutter", -4.0, 1.2)
	await g.wait(1.7)
	g.bark("The other two patches have come to say hello. \"Quack,\" says the new one.")
	await g.wait(2.2)
	g.bark("\"And who's minding your HOLES?\" shouts Doris, from a long way off.")
	await g.wait(1.4)
	for i: int in all: _waddle(node("duck%d" % i), Vector3(HOLES[i].x, node("duck%d" % i).position.y, HOLES[i].y), 0.9)
	Sound.play("flutter", 0.0, 1.6)
	await g.wait(1.0)
	g.cam_back()


func _waddle(n: Node3D, to: Vector3, secs: float) -> void:
	var from := n.position
	var turn := n.rotation.y
	var t := n.create_tween()
	t.tween_method(func(k: float) -> void:
		n.position = from.lerp(to, k) + Vector3(0, absf(sin(k * PI * 7.0)) * 0.3, 0)
		n.rotation.y = turn + sin(k * PI * 7.0) * 0.22, 0.0, 1.0, secs)


func _moth(_id: String) -> void:
	Sound.play("flutter")
	await g.talk([["The Moth", "Good evening. I'd like to complain about the menu. It keeps being IRONED."], ["You", "You've been eating the desert."], ["The Moth", "Only the edges! One leaves the middle. One isn't an ANIMAL."],
		["The Moth", "Do you know how long it's been since anybody asked a moth to dinner? They see you at the wardrobe. They SCREAM. I'd brought WINE."], ["You", "What if you had something of your own? That wasn't anybody's?"], ["The Moth", "...Like what?"], "You both look at the ball of wool. It's hard not to. It's got its own weather.",
		["The Moth", "If that were to go past the needles, they'd do us a tablecloth. And curtains. And a bed, if you ask nicely."], ["The Moth", "I'll take the end off it. It'll be a START."]])


func _come() -> void:
	if not is_instance_valid(_ball): return
	_ball.visible = true
	if _ball.position.distance_to(HOME) < 4.0: _ball.position = Vector3(60, 4.0, 36)
	g.busy += 1
	g.cam(_ball, 26.0)
	await g.wait(1.6)
	g.cam_back()
	g.busy -= 1


func _rolling(dt: float) -> bool:
	var was := _ball.position
	var done := herd(_ball, HOME, dt, 7.4, 1.6, 4.0, 2.0)
	var at_ := _ball.position * Vector3(1, 0, 1)
	if at_.distance_to(_yarn) > 1.1: # it leaves a line behind it
		var m := (at_ + _yarn) / 2.0
		add("d_yarnbit", m.x, m.z, rad_to_deg(atan2(at_.x - _yarn.x, at_.z - _yarn.z)), {}, {}).position.y = p.floor_at(m) + 0.08
		_yarn = at_
	if was.distance_to(_ball.position) > 0.01 and randf() < dt * 1.5: Sound.play("thud", -16.0, 0.6)
	if randf() < dt * 0.06: g.bark(pick("wool", ["Rumble. It's very soft, for a rumble.", "It's unwinding. It's having a lovely time.", "A sock looks up, and gets out of the way.", "It's picked up a button on the way. It isn't saying whose.", "There's a mitten going around in there, waving every time it comes up.", "You've got fluff up to the elbows. You could knit yourself a second you.", "It goes over a small dune, and the dune's wearing a hat now."]))
	return done


func _knitted(_id: String) -> void:
	g.cam(Vector3(24, 3, 18), 30.0)
	Sound.play("snip", -4.0, 0.7)
	await g.talk(["The needles stop. They haven't stopped since anybody can remember. They have a feel of the wool.", "Clickclickclickclickclickclickclick."])
	await _laid()
	var moth := node("@The Moth")
	if not g.robot: moth.position = Vector3(23.6, p.floor_at(Vector3(23.6, 0, 21.4)), 21.4)
	g.cam(Vector3(25.6, -0.4, 19.6), 11.5)
	await g.talk(["A tablecloth. Curtains. A hat, for you. A very small hat, for somebody else. And then a bed comes off the end, with the corners already in.",
		["The Moth", "Oh, I say. OH, I say. And there's a place laid."], "There are two places laid.", ["The Moth", "Nobody's... I've never had anybody lay TWO."], ["Doris", "Well, scoot over, then. Did somebody say there was wine?"]])
	after("socks_wool")
	g.cam_back()


## Supper for two, by the needles.
const SUPPER := [["table", 26.4, 19.0, 0, {"c": "f4ead8", "w": 2.0, "d": 1.4}, 1.5], ["chair", 24.4, 19.0, 90, {"c": "d86a7a"}, 1.4], ["chair", 28.4, 19.0, 270, {"c": "6aa0b8"}, 1.4], ["d_teacup", 26.0, 19.0, 0, {}, 0.6], ["d_teacup", 27.0, 19.0, 180, {}, 0.6]]
var _things: Array = []
func _table(to: float) -> void:
	if not _things.is_empty(): return
	for q: Array in SUPPER:
		var n := add(q[0], q[1], q[2], q[3], q[4], {"s": q[5]})
		if q[0] == "d_teacup": n.position.y = 1.2
		n.scale = Vector3.ONE * maxf(0.01, q[5] * to)
		_things.append(n)


## Off the end of the needles they come, one after another, and the bed can't wait.
func _laid() -> void:
	if g.robot: return
	if is_instance_valid(_ball): # in it goes, all of it
		var w := _ball.create_tween().set_parallel()
		w.tween_property(_ball, "scale", Vector3.ONE * 0.02, 4.2).set_trans(Tween.TRANS_SINE)
		w.tween_property(_ball, "position", Vector3(24.0, 1.5, 15.5), 4.2)
		w.tween_property(_ball, "rotation:x", -14.0, 4.2)
	_table(0.0)
	for i in _things.size():
		grow(_things[i], SUPPER[i][5], 0.35)
		Sound.play("snip", -8.0, 1.0 + i * 0.1)
		Sound.play("pop", -8.0, 0.8 + i * 0.12)
		await g.wait(0.38)
	var b := add("bed", 30.0, 16.0, 0, {"c": "c84a4a"})
	b.set_meta("always", true)
	b.scale = Vector3.ONE * 0.01
	grow(b, 1.35, 0.5)
	await g.wait(0.9)
	for k in 7:
		var from := b.position
		var t := b.create_tween()
		t.tween_method(func(q: float) -> void: b.position = from + Vector3(2.4 * q, sin(q * PI) * 0.8, 1.5 * q), 0.0, 1.0, 0.26)
		if k == 0: Sound.play("boing", -6.0, 1.2)
		await t.finished
		Sound.play("clunk", -10.0, 1.0 + (k % 2) * 0.2)
	b.queue_free()


func _loners() -> void:
	_line = []
	_trail = []
	for i in 5:
		if p.things.has("loner%d" % i): continue
		add("d_loner", LONERS[i].x, LONERS[i].y, i * 70, {"n": i}, {"id": "loner%d" % i, "name": "An odd one", "free": true, "look": "It looks at its toe."})
	await g.talk(["You go by the clothesline. The brown ones have been done again, while nobody was looking. They're by the heel now. It's better. It's still wrong."])
	await g.talk(["That should be everybody. Only it isn't. There are some standing about on their own, a long way apart, being very interested in the ground.", ["Doris", "Those are the odd ones, dear. There's nobody coming for them. They know. They just like to stand where they'd be seen."], ["You", "What happens to them?"], ["Doris", "I've got a drawer."]])


func _next() -> Vector3:
	var best := INF
	var to := DRAWER
	for i in 5:
		if not p.things.has("loner%d" % i): continue
		var d := at("loner%d" % i).distance_to(you())
		if d < best:
			best = d
			to = at("loner%d" % i)
	return to


func _leading(_dt: float) -> bool:
	var me := you() * Vector3(1, 0, 1)
	if _trail.is_empty() or me.distance_to(_trail[-1]) > 0.4: _trail.append(me)
	for i in 5:
		var id := "loner%d" % i
		if p.things.has(id) and at(id).distance_to(me) < 2.2:
			_line.append(node(id))
			p.things.erase(id)
			Sound.play("pop", -4.0, 0.9 + _line.size() * 0.1)
			g.bark(["\"Oh! Me? Are you sure?\"", "\"I'll just walk near you. We don't have to talk.\"", "\"Is there a lot of us? There's a LOT of us.\"", "\"I had a stripy one. He went on a line, one day.\"", "\"I've never been in a line! It's great! Who are we behind?\""][_line.size() - 1], _line[-1], 2.2)
			g.ui.goal("Walk the odd ones to the drawer", "%d of 5." % _line.size())
	return _line.size() == 5 and me.distance_to(DRAWER) < 4.0


func _paired(_id: String) -> void:
	g.cam(DRAWER, 16.0)
	await g.talk(["It says ODD on the front. They stop, and they look at it."])
	var i := await g.ask("You", "(Five of them, all looking at the label. The glove's lip's going.)", ["\"Should I cross it out?\"", "\"What's it say on the back?\"", "\"So am I.\""])
	G.flags["said_socks"] = i
	await g.talk([["\"What would you PUT?\" says the stripy one. You think about it. You put the pen away."], ["You turn the label over. It says ODD on that side as well.", "\"They really MEANT it,\" says the one with the hole."], ["They look you up and down. They take in the apron.", "\"Yes,\" says the stripy one, kindly."]][i] + ["There are five of them. They look along the row. A spotty one. A stripy one. One with a hole. One that's really a glove.", "They look down at their toes. They look along the row again.", "\"Hang on,\" says the spotty one. \"There's FIVE of us.\""])
	Sound.play("cheer", -4.0)
	await g.talk(["\"We MATCH!\" says the glove. \"We're all ODD!\"", "It's very noisy in the drawer after that. Somebody's got a trombone."])
	for n: Node3D in _line: n.visible = false
	_line = []
	after("socks_odd")
	g.cam_back()


func _frank(_id: String) -> void:
	await g.talk([["Doris", "You're good at that. You don't rush them."], "She's got one in her hand. It's a man's. It's brown. It's been darned so often that it's mostly darn.", ["Doris", "That's Frank's. It's a left. He only ever lost the LEFT."], ["Doris", "Eleven rights, I've got at home. In the drawer. I said to him, where are they all going? He said, \"They've gone on ahead, Dor. To warm the place up.\""],
		["Doris", "Six years, it'll be, in the spring. I still put a load in, on a Thursday. There's only me. I put one of his rights in. It's silly. It's just so there's something to... so I'm not doing it for one."], "She turns it over. There's a bit of new wool on the heel. It's hers. It's her stitch. She doesn't remember doing it.",
		["Doris", "They're all here, aren't they? All eleven."]])
	g.cam(Vector3(76.4, 1.4, 44.4), 13.0)
	await g.talk(["They're on the line. You've walked past them all night. Eleven brown lefts. And somebody's had another try. They're by the cuff, two pins each, dead straight, the way she does it.", ["Doris", "He never could pin."], ["You", "He's been practicing."]])
	Sound.play("chime")
	g.cam_back()
	await g.talk([["Doris", "..."], ["Doris", "Well. They're dry. I'd better get them in."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
