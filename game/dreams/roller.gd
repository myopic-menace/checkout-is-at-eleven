class_name Roller
extends Dream
## Room 9 again. Roller Valley. June's been marking everything out of ten since 1974, and nobody's ever marked June.

var _t := 0.0
var _v := Vector3.ZERO # what the skates are doing about it
var _was := Vector3.ZERO
var _next := 0 # which hoop
var _along := 0.0 # how far round June is
var _near := 0.0
const MID := Vector2(44, 40)
const R := 27.0
const CUP := Vector2(64.2, 52.0)
const HOOPS := [Vector2(56, 54), Vector2(64, 40), Vector2(56, 26), Vector2(43, 38), Vector2(31, 53), Vector2(23, 40), Vector2(37, 24), Vector2(48, 45)]


func _init() -> void:
	key = "roller"
	room = 9
	guest = "June"
	called = "Roller Valley"


func steps() -> Array:
	return [
		{"id": "june", "goal": "Find June", "sub": "By the rail, with a notebook.", "at": "@June", "do": _june},
		{"id": "glitter", "goal": "Clear the rink", "sub": "The mirror ball's been molting.", "at": ["glitter0", "glitter1", "glitter2"], "tool": "vacuum", "do": _glitter, "no": {"duster": "Now it's on the duster. Now it's on you. It's on everything. It's for life.", "spray": "Wet glitter. You've made it angry.", "iron": "It's bonded. You're going to have to say that was on purpose."}},
		{"id": "hoops", "goal": "Skate through eight hoops", "sub": "In order: the arrow has the next one. Push off, and let it carry you.", "start": _on, "live": _hoops, "bot": _hoop, "arrow": func() -> Vector3: return _hoop() + Vector3(0, 4.2, 0), "do": _hooped},
		{"id": "slow", "goal": "Get June to skate", "sub": "She knows an awful lot about it, for somebody holding the rail.", "at": "@June", "do": _ask},
		{"id": "pair", "goal": "Stay with June", "sub": "It's a couples' skate. Keep close.", "start": _on, "live": _pair, "bot": func() -> Vector3: return at("@June"), "arrow": func() -> Vector3: return at("@June") + Vector3(0, 2.6, 0), "do": _paired},
		{"id": "marks", "goal": "See what the judges say", "sub": "She says she doesn't mind. She's said it three times.", "at": "@The Judges", "do": _marks},
		{"id": "bed", "goal": "Make the bed", "sub": "Middle of the rink. It's on wheels.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(92, 78, "4a7a44", 6, "6a70a8", 0.46, {"bg": Color("10223c"), "sun": Color("ffa878"), "se": 0.8, "rot": Vector3(-24, 62, 0), "sat": 1.12}, "roller", 17.0)
	p.trees = [["tree", {"n": 0}], ["pine", {"n": 1}], ["bush", {}]]
	p.spots = {"in": Vector3(80, 0, 68)}
	for j in 78:
		for i in 92:
			var far := Vector2(i + 0.5, j + 0.5).distance_to(MID)
			if far <= R: p.ground(i, j, 1, 1, Color("5a6a86") if absf(far - 14.0) > 0.7 and absf(far - 25.0) > 0.7 else Color("8a94aa"), 14)
			elif far <= R + 2.0: p.ground(i, j, 1, 1, Color("b8a890"), 13)
	for i in 36:
		var a := i * TAU / 36
		var gate := absf(wrapf(a - 0.785, -PI, PI)) < 0.22
		var lamp := MID + Vector2.from_angle(a) * (R + 2.6)
		if i % 3 == 0 and not gate and lamp.distance_to(Vector2(52, 10.6)) > 7.0: add("lamppost", lamp.x, lamp.y, 0, {}, {"solid": true})
	for i in 88: # all the way round, but for the way in, and where the skate's come through it
		var a := i * TAU / 88
		var at_ := MID + Vector2.from_angle(a) * (R + 0.9)
		if absf(wrapf(a - 0.785, -PI, PI)) > 0.17 and at_.distance_to(Vector2(52, 10.6)) > 6.4: add("rail", at_.x, at_.y, 90 - rad_to_deg(a), {}, {"solid": true})
	add("d_skate", 34, 32, 60, {}, {"id": "skate", "name": "A skate", "s": 1.6, "solid": true, "look": "It's a roller skate. There's room in the toe for a waltz. Size eleven, it says inside. Then it says THOUSAND."}); p.things["skate"].reach = 7.0
	add("d_skate", 52, 10.6, 110, {}, {"s": 1.6, "solid": true})
	add("mirrorball", 44, 40, 0, {}, {"id": "ball", "name": "The mirror ball", "s": 8.0, "free": true}); node("ball").position.y = 1.0
	for i in 8: add("d_hoop", HOOPS[i].x, HOOPS[i].y, [45, 0, 315, 45, 315, 0, 45, 90][i], {"c": ["ff7ab0", "ffe08a", "7ae8ff"][i % 3], "lit": 1}, {"id": "hoop%d" % i, "name": "A hoop"}).visible = false
	for i in 3: add("d_glitter", [58, 40, 28][i], [44, 56, 36][i], i * 60, {}, {"id": "glitter%d" % i, "name": "Glitter", "s": 1.5, "fix": true, "free": true, "look": "Some of it's from other people's parties."}); p.things["glitter%d" % i].reach = 2.8
	who("June", 69.0, 62.4, 200)
	for i in 3: add("d_judge", 74.0 + i * 2.2, 50.0 - i * 2.6, 250, {"n": i}, {"id": "judge%d" % i, "name": "A judge", "s": 1.3, "solid": true})
	add("d_judge", 74.0, 47.0, 0, {}, {"id": "@The Judges", "name": "The Judges"}).visible = false
	p.things["@The Judges"].at = Vector3(74.4, 0, 47.0); p.things["@The Judges"].reach = 4.4
	add("jukebox", 78.0, 60.0, 250, {}, {"id": "juke", "name": "The jukebox", "s": 1.4, "solid": true, "look": "ALL SKATE. LADIES' CHOICE. GENTS' CHOICE. JUNE'S CHOICE. The last one's never been pressed."})
	add("speaker", 12, 24, 60, {}, {"s": 2.4, "solid": true}); add("speaker", 24, 12, 30, {}, {"s": 2.4, "solid": true})
	for q: Array in [[84, 40], [6, 60], [80, 16], [10, 8], [30, 72]]: add("tree", q[0], q[1], q[0] * 9, {"n": int(q[0]) % 3}, {"s": 1.7, "solid": true})
	bed(44, 41, 45, "5a5a3a", true)
	sock(7.4, 71.0)
	lines = {"@June": [[["June", "Somebody has waxed this. By hand. ...It's not a compliment. It's a finding."]]], "@The Judges": [["Three lamps with clipboards. They're looking at your shoes."], ["There's a card under the desk with dust on it. It's got a 6 on. You don't think that it's ever been held up."]], "ball": ["It's very slowly looking at everybody. It's done you twice."]}
	fixes = {"@June": {"duster": [["June", "Four out of ten. No follow-through."]], "spray": [["June", "Lemon. How brave."]]}}
	_next = 0
	_along = 0.0
	_near = 0.0


func after(id: String) -> void:
	match id:
		"roller_hoops":
			_next = 8
			for i in 8: gone("hoop%d" % i)
		"roller_pair": _june_to(Vector3(70.2, 0, 48.4), 60)
		"roller_marks":
			node("bed").visible = true
			_card("6.0")
			_cup()
	if id.begins_with("roller_glitter:"): gone(id.get_slice(":", 1))


func _june_to(to: Vector3, turn := -999.0) -> void:
	var f: Person = p.folk["June"]
	if turn > -900.0: f.turn(deg_to_rad(turn), true)
	else: f.turn(atan2(to.x - f.position.x, to.z - f.position.z))
	f.position = to
	p.things["@June"].at = to


func tick(dt: float) -> void:
	_t += dt
	if node("ball"): node("ball").rotation.y = _t * 0.3
	var rink := Vector2(you().x, you().z).distance_to(MID) < R
	if not rink or g.robot or s.past("roller_marks"):
		_v = Vector3.ZERO
		g.push = Vector3.ZERO
		s.town.fed(true)
		return
	# on wheels: a push goes a long way
	g.boost = 0.35
	if g.busy > 0:
		_v *= exp(-dt * 3.0)
		return
	var k := g.leaning()
	var want := (Vector3(1, 0, -1) * k.x + Vector3(1, 0, 1) * k.y).normalized() * minf(1.0, k.length())
	_v += want * dt * Settings.by(11.0, 9.0)
	_v *= exp(-dt * maxf(0.5, Settings.by(1.5, 0.75)))
	_v = _v.limit_length(9.5)
	var real := (you() - _was) * Vector3(1, 0, 1) / maxf(dt, 0.001)
	if _v.length() > 2.0 and real.length() < _v.length() * 0.35: # the rail
		if _v.length() > 4.0: Sound.play("bonk", -8.0)
		_v *= -0.3
	_was = you()
	g.push = _v
	if _v.length() > 1.5: g.you.turn(atan2(_v.x, _v.z))
	if _v.length() > 4.5 and s.past("roller_glitter") and fmod(_t, 0.12) < dt: # there's always some left
		var n := add("d_star", you().x + randf_range(-0.4, 0.4), you().z + randf_range(-0.4, 0.4), randf() * 90.0, {"c": ["ffe08a", "8af0ff", "ffa0e0"].pick_random()}, {"s": randf_range(0.25, 0.5), "y": randf_range(0.2, 1.4)})
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.8)
		t.tween_property(n, "rotation:y", n.rotation.y + 5.0, 0.8)
		t.chain().tween_callback(n.queue_free)
	if _v.length() > 2.0 and fmod(_t, 0.5) < dt: Sound.play("roll", -22.0, 0.8 + _v.length() * 0.05)


func _on() -> void:
	_was = you()
	if _next < 8 and not s.past("roller_hoops"):
		for i in 8: node("hoop%d" % i).visible = i >= _next


func _june(_id: String) -> void:
	g.cam(Vector3(44, 5, 34), 42.0)
	await g.talk(["Room 9 has a carpet, a lamp and a pants press. June gave it two stars.", "Tonight it's got a roller rink in it as big as a lake, and somebody's left their skates out. You could rent out the insides."])
	g.cam_back()
	await g.talk([["June", "You're late. Six out of ten. The entrance had promise."], ["You", "Are you going to skate?"], ["June", "I'm reviewing it."], ["June", "The lighting is pleasant. The music has a tune. There is a rail, which I have leaned on, and it's a perfectly good rail."],
		["You", "But have you been on it?"], ["June", "I don't go on things. If you go on things you can't see them properly."], ["June", "The floor, I'll tell you now, is a disgrace. It's covered in glitter. One star."], ["You", "If I clear it up?"], ["June", "Then I'd be forced to look at it again."]])


func _glitter(id: String) -> void:
	Sound.play("vacuum", -6.0)
	g.bark(["Up it goes. The vacuum's got a disco in it now.", "Some of that was sequins. One was a tooth.", "Done. It's very slippery underneath. Oh. It's very slippery."][clampi(so_many("roller_glitter"), 0, 2)])
	await g.wait(0.6)


func _hoop() -> Vector3:
	var q: Vector2 = HOOPS[mini(_next, 7)]
	return Vector3(q.x, 0, q.y)


func _hoops(_dt: float) -> bool:
	if _next >= 8: return true
	if (you() * Vector3(1, 0, 1)).distance_to(_hoop()) < 1.7:
		grow(node("hoop%d" % _next), 0.0, 0.3)
		_next += 1
		Sound.play("chime", -4.0, 0.8 + _next * 0.08)
		g.ui.goal("Skate through eight hoops", "%d of 8. The arrow has the next one." % _next)
		if _next in [2, 4, 6]: g.bark({2: "I've got wheels on. When did I get wheels on?", 4: "Wheee. I mean, housekeeping.", 6: "There's a lamp clapping. There's a lamp clapping."}[_next])
	return _next >= 8


func _hooped(_id: String) -> void:
	Sound.play("cheer")
	await g.talk([["June", "(from the rail) Seven!"], ["June", "And a half."], "She's written it down. She's looking at it as if somebody else had.", "One of the lamps has put a card up, too. 4.5. That seems a bit mean. It's clapping so hard that its shade's come loose, though."])


func _ask(_id: String) -> void:
	await g.talk([["June", "Your turns are lazy, you wave at people, and at one point I believe you said \"whee\"."], ["You", "Come on, then."], ["June", "I beg your pardon?"], ["You", "Show me how it's done."], ["June", "I told you, I don't..."], ["June", "...I was very good, you know. I was nine. There was a competition, in the church hall. I went around, and I didn't fall, and I looked up at the judges."],
		["June", "Five point five. All three of them."], ["June", "And I thought, I'd rather be holding the card."], "The jukebox clicks. The last button's lit. JUNE'S CHOICE.", ["June", "...If I fall, it's going in the review."]])


func _pair(dt: float) -> bool:
	_along += dt * 0.13
	var a := 0.785 + _along * 2.2
	var r := 19.0 + sin(_along * 7.0) * 3.0
	_june_to(Vector3(MID.x + cos(a) * r, 0, MID.y + sin(a) * r))
	if p.hits(at("@June"), 0.5): _along += dt * 0.2 # round the back of the skate
	var near_ := you().distance_to(at("@June")) < Settings.by(6.5, 5.0)
	if near_: _near += dt * (1.0 if g.robot == null else 8.0)
	var was := int(_near / 4.0)
	g.ui.goal("Stay with June", ["She's holding on to nothing, with both hands.", "She's let go of the notebook.", "She's humming.", "She's gone backwards.", "She's stopped looking at the judges."][mini(int(_near / 3.2), 4)] if near_ else ["Catch up! She's off!", "She's looking around for you.", "She's doing a slow bit. It's so you can catch up.", "She's left a gap. It's you-shaped."][int(_near / 3.2) % 4])
	if int(_near / 4.0) != was: Sound.play("chime", -8.0)
	return _near >= 16.0


func _paired(_id: String) -> void:
	Sound.play("cheer")
	await g.talk(["She does a thing at the end. It's half a spin, and half a sneeze, and she lands it.", ["June", "Ha!"], ["June", "...Did you see that? Did anybody see that?"], "Three lamps have put down their pencils."])


## What all three of them are holding up.
func _card(what: String, gap := 0.0) -> void:
	for i in 3:
		var at_ := node("judge%d" % i).position
		p.remove("judge%d" % i)
		add("d_judge", at_.x, at_.z, 250, {"n": i, "t": what}, {"id": "judge%d" % i, "name": "A judge", "s": 1.3, "solid": true})
		if gap <= 0.0: continue
		Sound.play("paper", 0.0, 0.9 + i * 0.1)
		await g.wait(gap)


## It's been under the desk for fifty years.
func _cup() -> void:
	if node("cup") == null: add("d_firstcup", CUP.x, CUP.y, 45, {}, {"id": "cup", "name": "The cup", "s": 1.6, "look": "JUNE, it says. Then it says FIRST. There's a spider in it, who's been looking after it."})


func _marks(_id: String) -> void:
	await _card("5.5", 0.5)
	await g.talk(["Five point five. Five point five. Five point five.", ["June", "..."], ["You", "June. How was it?"], ["June", "The left foot was slow. The arms were frankly agricultural."], ["You", "No. How was it?"], ["June", "..."], ["June", "It was the best four minutes I've had since I was nine years old."]])
	Sound.play("paper")
	await g.talk(["There's a small cough. One of the lamps is holding its card closer to the light. There's small print along the bottom. It's the rules.", ["You", "June. When you were nine. What did you think it was out of?"], ["June", "Ten. Everything's out of ten."], ["You", "It's out of six."], ["June", "...It's out of what?"]])
	Sound.play("whoosh", -4.0, 0.7)
	_cup()
	var c := node("cup")
	c.scale = Vector3.ONE * 0.05
	grow(c, 1.6, 1.6)
	g.cam(Vector3(CUP.x + 3.0, 2, CUP.y + 2.0), 20.0)
	await g.wait(1.7)
	g.stage.shake = 0.4
	Sound.play("boom", -4.0, 1.4)
	await g.talk(["The lamps have got something out from under the desk. It took all three of them. It's gray with dust, and it's got a name on it.", ["June", "That's my name."], g.cam_back, ["June", "I didn't wait for the end. I saw the cards, and I went home on the bus. I had my skates on. I told everybody it was hills."],
		["June", "Fifty years. I've given the whole world five and a half, and I thought I was being hard on it."]])
	g.cam_back()
	var i := await g.ask("June", "I seem to have a card here. I seem to have written on it. What does it say?", ["Eleven.", "\"Whee.\"", "Just the star. Just one big star."])
	Sound.play("win")
	await g.talk([["June", ["ELEVEN! Out of six! It isn't even allowed!", "\"Whee.\" With a period. I'll stand by that.", "One star. It's this big. I've drawn around the plate."][i]], "The lamps look at each other. There's one card they've never had out. They blow the dust off it."])
	await _card("6.0", 0.3)
	Sound.play("cheer", -2.0)
	_glitz()
	await g.talk([["June", "...Well, that's just silly. The left foot was slow."], "She doesn't tell them to take it down.", ["June", "Would you see to the bed? I've got it booked till closing."]])


## It was all still up there, in the ball.
func _glitz() -> void:
	if g.robot: return
	for i in 60:
		var n := add("d_star", 70.0 + randf_range(-9, 9), 50.0 + randf_range(-9, 9), randf() * 90.0, {"c": ["ffe08a", "8af0ff", "ffa0e0"].pick_random()}, {"s": randf_range(0.5, 1.1), "y": randf_range(9.0, 20.0)})
		var t := n.create_tween().set_parallel()
		t.tween_property(n, "position:y", 0.1, n.position.y * randf_range(0.25, 0.4))
		t.tween_property(n, "rotation:y", randf_range(-9, 9), 7.0)
		t.chain().tween_callback(n.queue_free)


func _bed(_id: String) -> void:
	g.push = Vector3.ZERO
	await tuck(func() -> void: await s.days.out_of(key))
