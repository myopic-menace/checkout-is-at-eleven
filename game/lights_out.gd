class_name LightsOut
## What goes on after you've put your light out. One small thing a night, that nobody in it knows was seen. Then there's the hallway.

var s: Story
var g: Game
var p: Place
var _made: Array[Node3D] = []


func _init(story: Story) -> void:
	s = story
	g = s.g


## The nights there's something to see. The first one's only a wall.
const ALL := {1: "_row", 2: "_bus", 3: "_cord", 4: "_line", 5: "_tuck", 6: "_marks", 7: "_ice", 8: "_far", 9: "_lean", 10: "_cross", 11: "_toe", 12: "_loose", 13: "_fern", 14: "_cocoa"}


## With the picture dark already, and it's left dark after. It stays late: the clock never goes back.
func play() -> void:
	if not ALL.has(G.day) or G.place != "town" or s.rounds.sandbox.on(): return
	p = g.place
	G.hour = 23.0
	g.stage.relight()
	g.ui.goal_box.modulate.a = 0.0
	var l: Array = await call(ALL[G.day])
	await g.wait(0.5)
	await g.ui.fade(0.0, 0.7)
	await g.wait(0.5)
	g.ui.unseen = true
	await g.talk(l)
	g.ui.unseen = false
	await g.wait(0.3)
	await g.ui.fade(1.0, 0.7)
	for n in _made: if is_instance_valid(n): n.queue_free()
	_made.clear()
	g.ui.goal_box.modulate.a = 1.0
	g.cam_back()
	s.town._part = "" # and everybody's put back where they were


func _put(k: String, x: float, z: float, turn := 0.0, o := {}, use := {}) -> Node3D:
	var n := s.town.add(k, x, z, turn, o, use)
	_made.append(n)
	return n


## Only whoever's in it, for as far as can be seen.
func _alone(at: Vector3, r: float, but := []) -> void:
	for w: String in p.folk.keys(): if not w in but and p.folk[w].position.distance_to(at) < r: p.drop(w)
	s.cats.shoo(at, r)


func _who(w: String, x: float, z: float, turn: float, pose := "stand") -> Person:
	var f := p.folk.get(w) as Person
	if f == null: f = p.person(w, x, z, turn)
	f.position = Vector3(x, p.floor_at(Vector3(x, 0, z)), z)
	f.turn(deg_to_rad(turn), true)
	f.pose = pose
	return f


## A bit below it, so that it's in the top half: the words go along the bottom.
func _look(x: float, z: float, zoom: float) -> void: g.show_off(Vector3(x + zoom * 0.13, 0.6, z + zoom * 0.13), zoom)


func _sound(name_: String, db := -6.0, pitch := 1.0) -> Callable: return func() -> void: Sound.play(name_, db, pitch)


func _glide(n: Node3D, to: Vector3, secs: float) -> void:
	var t := n.create_tween()
	t.tween_property(n, "position", to, secs).set_trans(Tween.TRANS_SINE)
	await t.finished


# ---------------------------------------------------------------- one a night

func _row() -> Array:
	_alone(Vector3(37, 0, 14), 12.0, ["Cal"])
	var odd := _put("d_leak", 40.9, 13.1, 0, {"c": "fff0c8"})
	_look(37.5, 14.4, 11.0)
	var out := func(n: Variant) -> Callable: return func() -> void:
		Sound.play("tick", -4.0, 0.8)
		if n is Node3D: (n as Node3D).hide()
		elif is_instance_valid(s.town._under.get(n)): s.town._under[n].hide()
	return ["One after another, all along the walk, the lights go out under the doors.", out.call(9), "Room 9.", "Room 10's never had one on.", out.call(12), "Room 12.", g.wait.bind(0.8), out.call(odd), "And the one in between.", "You're asleep by then, or you'd have said something."]


func _bus() -> Array:
	_alone(Vector3(70, 0, 38.6), 9.0)
	_who("Odette", 70.0, 37.5, 0, "sit")
	var bus := _put("d_latebus", 88.0, 41.2, 270)
	_look(70.0, 38.8, 9.5)
	return ["There's somebody on the bench by the diner. She doesn't have a suitcase.", func() -> void:
		Sound.play("whoosh", -10.0, 0.6)
		await _glide(bus, Vector3(74.0, bus.position.y, 41.2), 2.0), "The last bus stops. It opens its doors. It waits.", func() -> void: _who("Odette", 70.0, 37.5, 0, "sit").pose = "sit", "Odette looks at it the way you'd look at a duck.",
		func() -> void: await _glide(bus, Vector3(52.0, bus.position.y, 41.2), 2.2), "It goes all the way around the block, and comes past again, slower. It's never been turned down before."]


func _cord() -> Array:
	_alone(Vector3(17, 0, 21), 11.0)
	_who("Theo", 14.4, 20.2, 90, "ground")
	_put("hw_phone", 13.7, 21.6, 90)
	_look(15.4, 21.0, 8.0)
	return ["\"No,\" somebody's saying. \"No. YOU hang up.\"", "Room 3's door is open about as wide as a cord.", "There's a long pause.", "\"You're still THERE,\" says Theo.", "It's the dentist."]


func _line() -> Array:
	_alone(Vector3(69, 0, 20), 10.0, ["Doris"])
	_put("d_line", 69.0, 20.4, 0, {"bare": 1}, {"s": 0.5})
	var l: Array[Node3D] = []
	for i in 8:
		var m := _put("d_mitten", 66.9 + i * 0.6, 20.5, 0, {"face": 1, "c": ["c8303a", "3a7ab0", "e0a030"][i % 3]}, {"s": 0.42})
		m.position.y = 1.15 + pow((i - 3.5) / 5.4, 2.0) * 0.3
		l.append(m)
	_who("Doris", 70.9, 21.8, 235)
	_look(69.0, 20.8, 8.0)
	return ["Eight mittens, on the line, holding hands.", "\"Goodnight, dears,\" says Doris.", "All eight of them wave.", func() -> void:
		var t := g.create_tween().set_parallel()
		for i in l.size(): t.tween_property(l[i], "position:y", 0.06, 0.34).set_delay(i * 0.09).set_ease(Tween.EASE_IN)
		await t.finished
		Sound.play("thud", -12.0, 1.5), "You need your hands, for a line."]


func _tuck() -> Array:
	_alone(Vector3(37, 0, 48), 12.0, ["Gil"])
	var gil := _who("Gil", 40.6, 45.6, 200, "hold")
	_look(38.4, 47.0, 10.0)
	return ["Gil's out by the road, with a blanket. He looks left. He looks right.", func() -> void: await g.walk(gil, Vector3(38.8, 0, 45.9), 1.6, 200.0), "He takes the price tag off it.", _sound("snip"), "He tucks her in, all the way along. It takes him some time. She's the World's Largest.",
		"He puts the tag in his pocket. He gets it out again, and has a look at it. He puts it back."]


func _marks() -> Array:
	_alone(Vector3(40, 0, 17), 9.0, ["Cal"])
	_who("June", 43.6, 17.2, 200)
	_who("Burt", 45.0, 17.4, 200, "arms")
	_look(43.6, 16.8, 8.0)
	return ["June's giving the moon a mark. She's got as far as \"punctual\".", "\"It was bigger yesterday,\" says Burt.", "She writes that down.", "He leans over, to see how he did."]


func _ice() -> Array:
	_alone(Vector3(43, 0, 15), 10.0, ["Cal"])
	_who("Mavis", 43.2, 15.5, 200)
	_look(42.6, 15.2, 7.5)
	return [_sound("hum", -6.0, 0.7), "Hmm, hm, hmm. Hmm, hm, hmm.", "The song's still going. Everybody's gone in. It's only that nobody's told the ice machine.", "Mavis has come out in her slippers. She's got both ears in.", "It gets to the end, and it doesn't know how to stop. So she does the last note for it, and pats it on the side.",
		_sound("clunk", -8.0, 0.8), "\"Lovely,\" she says. It's the first time she's heard what she was saying it about."]


func _far() -> Array:
	_alone(Vector3(90, 0, 38), 10.0, ["Lou"])
	_who("Lou", 89.6, 39.8, 60)
	_look(90.2, 38.6, 9.0)
	return ["There's one light on, at the edge of town. It's only small.", g.wait.bind(0.6), "A very long way out, where there isn't anything, something stops walking.", g.wait.bind(1.2), "Then it starts again. It's going a bit quicker.",
		"Lou tips her hat to it. She doesn't know why. It just seemed like somebody ought to."]


func _lean() -> Array:
	_alone(Vector3(91, 0, 30), 10.0, ["Lou"])
	_who("Lou", 91.9, 30.0, 90)
	_look(92.2, 30.6, 7.0)
	return ["Lou took the railing down this afternoon. She's stopped by to see how it's getting on.", func() -> void:
		var f := _who("Lou", 91.9, 30.0, 90, "arms")
		var t := f.create_tween()
		t.tween_property(f, "rotation:x", 0.3, 0.9).set_trans(Tween.TRANS_SINE)
		await t.finished
		Sound.play("creak", -8.0, 0.8), "She's leaning on where it was.", "It holds."]


func _cross() -> Array:
	_alone(Vector3(47, 0, 33), 13.0)
	var l: Array[Node3D] = []
	for i in 2: l.append(_put("hw_shoe", 49.3 + i * 0.36, 35.8, 200, {"n": i}, {"s": 1.35}))
	_look(47.0, 35.2, 8.5)
	var turn := func(a: float) -> Callable: return func() -> void:
		Sound.play("squeak", -12.0, 1.3)
		var t := g.create_tween().set_parallel()
		for n in l: t.tween_property(n, "rotation:y", deg_to_rad(200.0 + a), 0.25)
		await t.finished
	return ["There's nobody about. There's a pair of shoes, at the side of the road.", turn.call(70.0), "They look left.", turn.call(-70.0), "They look right.", turn.call(70.0), "They look left again.", turn.call(0.0), func() -> void:
		for k in 8:
			var n := l[k % 2]
			var t := n.create_tween()
			t.tween_property(n, "position", n.position + Vector3(-0.45, 0.25, -0.5), 0.14)
			t.tween_property(n, "position", n.position + Vector3(-0.9, 0, -1.0), 0.14)
			await t.finished
			Sound.play("stepsoft", -8.0), "Somebody brought those shoes up very nicely."]


func _toe() -> Array:
	_alone(Vector3(64, 0, 40), 13.0)
	s.staff._toe_out()
	_look(64.0, 40.4, 11.0)
	var toe: Node3D = p.things["toe"].node if p.things.has("toe") and p.things["toe"].get("node") is Node3D else null
	return ["Everybody's gone in. There's only the toe.", "It has a look around. It's never been out.", func() -> void:
		if toe == null: return
		var t := toe.create_tween()
		t.tween_property(toe, "rotation:z", 0.14, 0.3)
		t.tween_property(toe, "rotation:z", -0.14, 0.4)
		t.tween_property(toe, "rotation:z", 0.0, 0.3)
		t.tween_property(toe, "position:y", toe.position.y - 3.4, 2.6).set_trans(Tween.TRANS_SINE)
		Sound.play("creak", -8.0, 0.6)
		await t.finished
		Sound.play("pop", -4.0, 0.6), "It goes back down, very slowly, so as not to spill the diner.", "It's taken Bev's doormat with it. You would, too."]


func _loose() -> Array:
	_alone(Vector3(64, 0, 38), 10.0, ["Walt"])
	_who("Walt", 67.0, 37.6, 200, "type").pose = "hold"
	_look(65.6, 37.6, 8.5)
	return [_sound("creak", -8.0, 1.4), "Eek.", "Walt's out with his wrench, going around the bolts.", "He gives this one a good hard turn to the right. He stands there.", g.wait.bind(0.6), _sound("creak", -8.0, 0.9), "He gives it a turn to the left.", _sound("aah", -10.0, 0.8), "\"Ahh,\" says the diner."]


func _fern() -> Array:
	_alone(Vector3(56, 0, 20), 9.0, ["Otis"])
	_who("Otis", 57.6, 21.2, 90)
	_put("plant", 59.0, 21.2)
	_look(58.2, 21.0, 7.0)
	return ["Otis has brought the fern out, for some air.", "\"Morning,\" says Otis.", "\"No. MORNING.\"", "\"There's no rush,\" he says. He gives it a minute, so that there isn't.", "The fern doesn't say anything. But it's a good listener, and you can tell that it feels better."]


func _cocoa() -> Array:
	_alone(Vector3(90, 0, 29), 12.0)
	var l := [["Burt", 90.2, 28.2], ["Dotty", 88.8, 27.0], ["Aldo", 88.6, 29.8], ["Mavis", 87.4, 28.4]]
	for q: Array in l: _who(q[0], q[1], q[2], 90, "hold" if q[0] == "Burt" else "stand")
	for i in 3: _put("laundry", 91.3, 29.8 + i * 1.1, 20.0 + i * 50, {}, {"s": 1.5})
	var cup := _put("d_teacup", 91.4, 28.3, 30, {}, {"s": 0.6})
	_look(90.2, 28.8, 8.5)
	return ["They've brought it some blankets. It's all the blankets there are. It might do for one of its thumbs.", "Burt's brought it a cocoa.", "\"It's only small,\" he says, to all that dark. \"I don't know how you take it.\"", func() -> void:
		var hand := _put("hw_hand", 96.0, 28.6, 90, {}, {"s": 0.3})
		hand.position.y = 9.0
		await _glide(hand, Vector3(92.5, 1.6, 28.4), 1.6)
		cup.hide()
		Sound.play("ding", -10.0, 1.2)
		await _glide(hand, Vector3(97.0, 10.0, 28.6), 1.8), "It holds the cup by the handle, between two of its fingernails.", "In the morning it's back on the edge. It's been washed."]
