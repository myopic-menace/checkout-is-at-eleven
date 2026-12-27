class_name Clock
extends Dream
## Room 10. Walt can mend anything. This is a lake, and it's stopped at ten to eleven.

var rowing := false
var _t := 0.0
var _hand := 300.0 # the big one, in degrees from the top. Ten to
var _red := 0.0
var _lake: Array = []
var _hurt := 0.0
var _slips := 0 # how often the last minute of the party has got away
var _min: Node3D
var _hour: Node3D
var _sec: Node3D
const MID := Vector3(46, 0, 34)
const R := 25.0
const DOCK := Vector3(62.6, 0, 52.7) # clear of the five, so it can be seen


func _init() -> void:
	key = "clock"
	room = 10
	guest = "Walt"
	called = "Lake Clock"


func steps() -> Array:
	return [
		{"id": "walt", "goal": "Find Walt", "sub": "He's got the back off something.", "at": "@Walt", "do": _walt},
		{"id": "boat", "goal": "Get in the boat", "sub": "It's called \"Presently\".", "at": "boat", "verb": "Climb in", "do": _board},
		{"id": "hours", "goal": "Haul in the lost minutes", "sub": "Five went over the side. They float, but they're sulking.", "at": ["min0", "min1", "min2", "min3", "min4"], "verb": "Haul it in", "do": _haul},
		{"id": "hub", "goal": "See to the middle of the clock", "sub": "Row up to it. Something for a squeak, Walt says.", "at": "@The Clock", "tool": "spray", "do": _hub, "no": {"vacuum": "It vacuums up a second. It has to give it back.", "duster": "It sneezes. It's five past, for a second, and then it isn't.", "iron": "It's a clock. You're not pressing a clock."}},
		{"id": "land", "goal": "Row back to Walt", "sub": "He's on the bank, by the five.", "live": func(_dt: float) -> bool: return you().distance_to(_on(150.0, R - 3.0)) < 3.4, "bot": func() -> Vector3: return _on(150.0, R - 3.0), "arrow": func() -> Vector3: return _on(150.0, R - 1.0) + Vector3(0, 1.6, 0), "do": _land},
		{"id": "push", "goal": "Push the big hand around to eleven", "sub": "Get behind it and walk. When the red one comes around, stand by a number.", "live": _pushing, "bot": _bot, "arrow": func() -> Vector3: return _on(_hand) + Vector3(0, 2.4, 0), "do": _struck},
		{"id": "watch", "goal": "Go and see Walt", "sub": "He's not got his tools out. You've never seen that.", "at": "@Walt", "do": _watch},
		{"id": "bed", "goal": "Make the bed", "sub": "It's come up from the bottom. It's bone dry.", "at": "bed", "verb": "Make it", "do": _bed}]


## A place on the rim. Twelve's at the far side, and it goes the way that clocks do.
func _on(a: float, r := R) -> Vector3:
	return MID + Vector3(sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a))) * r


func build() -> void:
	dreamland(92, 70, "4a6a48", 6, "6a80b8", 0.4, {"bg": Color("0e2244"), "sun": Color("ff9a58"), "se": 0.95, "rot": Vector3(-22, 66, 0), "sat": 1.14}, "clock", 17.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 1}], ["pine", {"n": 2}]]
	p.spots = {"in": Vector3(80, 0, 60)}
	_lake = []
	for j in p.d:
		for i in p.w:
			var d := Vector2(i + 0.5 - MID.x, j + 0.5 - MID.z).length()
			if d < R - 1.8:
				river(i, j, 1, 1, "1e4a78" if d > 12.0 else "2a5a88", 0.35)
				_lake.append(Vector2i(i, j))
			elif d < R + 1.8: p.raise(i, j, 1, 1, 0.12, Color("c89a48"), 13)
			elif d < R + 2.8: p.raise(i, j, 1, 1, 0.0, Color("8a8070"), 12)
	for i in 12:
		var q := _on(i * 30.0, R + 3.4)
		var n := 12 if i == 0 else i
		add("d_numeral", q.x, q.z, 0, {"n": n}, {"id": "num%d" % n, "name": str(n), "s": 1.1, "solid": true, "look": ["It's a five. It's never been asked to be anything else.", "Good solid number. You can lean on it.", "It ticks, if you put your ear on it. It's shy about it."][i % 3]})
	_min = add("d_hand", MID.x, MID.z, -_hand, {"w": 22.0}); _min.position.y = 0.55
	_hour = add("d_hand", MID.x, MID.z, -(300.0 + 25.0), {"w": 12.0}); _hour.position.y = 0.95
	_sec = add("d_second", MID.x, MID.z, 0); _sec.position.y = 1.1; _sec.visible = false
	for n: Node3D in [_min, _hour, _sec]: n.set_meta("always", true)
	being("The Clock", MID.x, MID.z, 30, 1.1)
	node("@The Clock").position.y = -0.35 # up on the water, not down on the bottom
	p.block(MID, Vector3(4, 4, 4)); p.things["@The Clock"].at = MID; p.things["@The Clock"].reach = 5.6; p.things["@The Clock"].fix = true
	who("Walt", 63.0, 59.0, 200)
	add("d_rowboat", DOCK.x, DOCK.z, 200, {}, {"id": "boat", "name": "Presently", "free": true}); p.things["boat"].reach = 2.4
	node("boat").position.y = 0.1
	node("boat").set_meta("id", "boat"); node("boat").set_meta("always", true)
	add("toolbox", 65.0, 58.0, 30, {}, {"id": "tools", "name": "Walt's tools", "look": "Forty years of wrenches. There's a label on each one. The labels are all \"WRENCH\"."})
	for i in 5:
		var a := 20.0 + i * 71.0
		var q := _on(a, 9.0 + (i * 5) % 11)
		add("d_minute", q.x, q.z, 45, {}, {"id": "min%d" % i, "name": "A lost minute", "free": true, "s": 1.3}); p.things["min%d" % i].reach = 2.6; p.things["min%d" % i].at = Vector3(q.x, -0.35, q.z); node("min%d" % i).position.y = -0.3
	for i in 8: add("lamppost", [86, 74, 88, 79, 6, 14, 84, 30][i], [66, 62, 48, 30, 60, 8, 10, 64][i], 0, {}, {"solid": true})
	for i in 16:
		var a := i * 22.5 + 9.0
		var q := _on(a, 32.0 + (i % 3) * 3.0)
		if q.x > 3 and q.z > 3 and q.x < 89 and q.z < 67 and q.distance_to(Vector3(63, 0, 59)) > 5.0: add("rock" if i % 3 else "bush", q.x, q.z, i * 50, {}, {"solid": true, "s": 1.0 + (i % 3) * 0.4})
	bed(74.0, 40.0, 0, "2a5a88", true)
	sock(8.0, 64.0)
	rowing = false
	_slips = 0
	_hand = 300.0
	lines = {"@Walt": [[["Walt", "Hold this. No, the other way up. No, that's a fish."]]], "@The Clock": [[["The Clock", "I'm fine. I'm just having a sit down."]], [["The Clock", "Don't look at me like that. You sit down."]]]}
	fixes = {}


func nooks() -> Array: return [[78, 58, 7], [70, 60, 6], [80, 40, 6]]


func again() -> void:
	_hand = 0.0


func after(id: String) -> void:
	match id:
		"clock_boat": rowing = true
		"clock_land": _ashore()
		"clock_push":
			_hand = 0.0
			_lamps()
			node("bed").visible = true
	if id.begins_with("clock_hours:"): gone(id.get_slice(":", 1))


## In the boat it's the water you can go on, and on land it's everything else.
func _wet(yes: bool) -> void:
	for q: Vector2i in _lake: p.walk(q.x, q.y, 1, 1, -0.35 if yes else Place.NONE)
	for j in p.d:
		for i in p.w:
			var d := Vector2(i + 0.5 - MID.x, j + 0.5 - MID.z).length()
			if d >= R - 1.8 and d < R + 1.8: p.walk(i, j, 1, 1, Place.NONE if yes else 0.12)
	paths()


func _afloat() -> void:
	_wet(true)
	var q := _on(150.0, R - 4.0)
	if g.story._back and G.at.size() == 3: # out in the middle of it already, last time
		var was := Vector3(G.at[0], 0, G.at[2])
		if was.distance_to(MID) < R - 3.0: q = was
	g.riding = node("boat")
	g.ride_y = 0.35
	g.put_you(q, 200)
	g.you.pose = "sit"


func _ashore() -> void:
	rowing = false
	if g.riding:
		g.riding = null
		g.ride_y = 0.0
		_wet(false)
		g.put_you(Vector3(60.5, 0, 59.5), 20)
		g.you.pose = "stand"
	node("boat").position = Vector3(DOCK.x, 0.1, DOCK.z)
	p.things["boat"].at = Vector3(DOCK.x, 0, DOCK.z)


func tick(dt: float) -> void:
	_t += dt
	if rowing and g.riding == null: _afloat()
	if g.riding: g.you.pose = "sit"
	for i in 5:
		var n := node("min%d" % i)
		if n: n.position.y = -0.3 + sin(_t * 1.6 + i) * 0.14; n.rotation.z = sin(_t * 1.1 + i * 2.0) * 0.16
	if rowing and _slips < 2 and not g.busy: _slip()
	if p.things.has("@The Clock"): node("@The Clock").rotation.z = sin(_t * 0.7) * 0.04
	_min.rotation.y = deg_to_rad(-_hand)
	_hour.rotation.y = deg_to_rad(-(330.0 - (360.0 - _hand if _hand > 1.0 else 0.0) / 12.0))
	_sec.rotation.y = deg_to_rad(-_red)


## The last minute of a very good party doesn't want to go home. It gets away twice.
func _slip() -> void:
	var n := node("min4")
	if n == null or not p.things.has("min4") or you().distance_to(p.things["min4"].at) > 4.2: return
	_slips += 1
	var to := _on([80.0, 236.0][_slips - 1], 15.0)
	p.things["min4"].at = Vector3(to.x, -0.35, to.z)
	Sound.play("splash", -6.0, 1.6)
	g.bark(["\"Oh, is it late? I'm just getting my coat.\" It's gone under.", "\"I haven't said goodbye to EVERYBODY yet!\" Under it goes."][_slips - 1])
	if g.robot: n.position = Vector3(to.x, n.position.y, to.z)
	else:
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3.ONE * 0.05, 0.25)
		t.tween_callback(func() -> void: n.position = Vector3(to.x, n.position.y, to.z); Sound.play("pop", -8.0))
		t.tween_property(n, "scale", Vector3.ONE * 1.3, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _walt(_id: String) -> void:
	g.cam(MID, 56.0)
	await g.talk(["Room 10's got a waiting list. It's always had one. Nobody's ever said what for.", "Your feet are wet. There's a 7 sticking up out of a lake. There's an 8 next to it. The whole lake's got a gold rim, and it isn't going."])
	g.cam_back()
	await g.talk([["Walt", "Ten to eleven. It's been ten to eleven since I got here, and I've been here all night."], ["You", "What's wrong with it?"], ["Walt", "Don't know. I can hear it. It's not a clunk. I can do a clunk. It's not a grind."], ["Walt", "It's more of a sigh."],
		["Walt", "It's shed some minutes, look. There's five of them bobbing about out there. You get those in, I'll look at the drawings."], "He's got the drawings upside down. He's got them upside down on purpose. He doesn't want you to see that he's worried."])


func _board(_id: String) -> void:
	Sound.play("splash", -8.0)
	await g.talk(["You row it the way you push the cart. It comes to the same thing."])
	after("clock_boat")


func _haul(id: String) -> void:
	Sound.play("splash", -4.0, 1.3)
	await g.talk({"min0": ["It's the minute you had to yourself on Tuesday. It's still warm."], "min1": ["It's the one before the bus came."], "min2": ["This one's wet through. It's somebody's \"I'll be with you in a minute\". It's been waiting years."], "min3": ["\"Just a minute,\" it says. It's quite offended. \"Just a minute?\"", "It's got writing on the back, in pencil. \"BACK IN ONE OF THESE. C.\""], "min4": ["Got it. It's the last one of a very good party. It's gone off with somebody else's coat.", "It gets in the boat. It asks the other minutes if anybody's going on somewhere."]}[id])


func _hub(_id: String) -> void:
	Sound.play("fizz")
	g.cam(node("@The Clock"), 17.0)
	await g.talk([["The Clock", "Ooh. That's cold. What's that for?"], ["You", "You've stopped."], ["The Clock", "I haven't stopped. I'm having a sit down."], ["You", "Are you broken?"], ["The Clock", "Why does it always have to be broken? You sit down, don't you? Nobody comes and looks at you with a flashlight."],
		["Walt", "(a long way off) HIT IT WITH SOMETHING!"], ["The Clock", "Who's that?"], ["You", "That's Walt. He's got the drawings."], ["The Clock", "I can see the drawings. They're for a toaster."],
		["You", "It's been ten to eleven all night."], ["The Clock", "I'm waiting. I was told to. He said, \"Don't you go to eleven till she's in.\""], ["You", "Who said?"], ["The Clock", "Small. Cold feet. He had me on his knee, and he wound me up with both hands."], ["The Clock", "And then he went away. And nobody's ever said I could stop."]])
	var i := await g.ask("You", "It's holding on to the ten with both hands.", ["\"It must be hard.\"", "\"Couldn't you go around it?\"", "\"Can I get you a glass of water?\""])
	await g.talk([["The Clock", ["Hard? Have you ever needed to go to eleven, and you can't?", "I tried that. It was half past nine for a week. People missed their trains.", "Water? Have you seen where I'm sitting?"][i]], ["The Clock", "I've had my legs crossed since before the interstate."], ["You", "Till who's in?"], ["The Clock", "He didn't say. I assumed there'd be more information."], "It looks at the edge of the lake. It's been looking at the edge of the lake for some time.",
		["You", "What did she say? The one who's coming?"], ["The Clock", "She said she'd be home at eleven."], ["You", "And you're not letting it be eleven."], ["The Clock", "..."], "It thinks about this. You can hear it. It goes tk, tk, tk.", ["The Clock", "...Oh, that poor woman."],
		["The Clock", "You'll have to give me a push. I've gone stiff. And mind the red one. She hasn't sat down since 1911, and she's furious."]])
	g.cam_back()
	_sec.visible = true


func _land(_id: String) -> void:
	_ashore()
	await g.talk([["Walt", "Well? Mainspring? Escapement? Is it the escapement? I've got a part for that. I've been carrying it for years. I've never had the pleasure."], ["You", "It's waiting for somebody."], ["Walt", "That's not in the drawings."], ["You", "It says they're for a toaster."], ["Walt", "...It's a very complicated toaster."], ["You", "A boy told it to. He had cold feet."], ["Walt", "..."], ["Walt", "There's no boy. I'd have seen a boy."], "He looks at his boots. He looks at them quite hard.", ["Walt", "Well. There's not a wrench for that."], ["You", "It wants a push."], ["Walt", "A push. I can do a push. You do the push, I'll do the... I'll stand here."]])


func _angle() -> float:
	var d := you() - MID
	return fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0)


func _safe() -> bool:
	for i in 24: # by a number, or by the lamp in between
		if you().distance_to(_on(i * 15.0, R + 0.6)) < 2.3: return true
	return false


func _lamps() -> void:
	if p.things.has("lampgap"): return
	add("lamppost", _on(315, R + 2.6).x, _on(315, R + 2.6).z, 0, {}, {"id": "lampgap", "name": "A lamp", "solid": true, "look": "Good place to stand."})
	add("lamppost", _on(345, R + 2.6).x, _on(345, R + 2.6).z, 0, {}, {"solid": true})


func _pushing(dt: float) -> bool:
	_sec.visible = true
	_lamps()
	var was := _red
	_red = fposmod(_red - dt * 60.0 * Settings.by(0.75, 1.0), 360.0) # the wrong way. She's making a point
	var a := _angle()
	var r := ((you() - MID) * Vector3(1, 0, 1)).length()
	var rim := absf(r - R) < 3.4
	_hurt = maxf(0.0, _hurt - dt)
	g.push = Vector3.ZERO
	if rim and _hurt <= 0.0 and wrapf(was - a, -180, 180) >= 0.0 and wrapf(_red - a, -180, 180) < 0.0 and absf(wrapf(was - a, -180, 180)) < 20.0:
		if _safe(): g.bark(pick("tick", ["Whoosh. She doesn't even look at you.", "Over the top of your hat. \"TICK,\" she says, like it's your fault.", "You breathe in. She goes by. You breathe out.", "She's singing under her breath. It's all the one note."]))
		else:
			_hurt = 0.7
			Sound.play("bonk")
			g.stage.shake = 0.4
			g.bark(pick("tock", ["\"TOCK!\" says the red one.", "She sweeps you back a bit. She's very thorough.", "You've been ticked off.", "\"I don't have all day!\" She has. That's all she's got.", "You're a second behind. She's taken it personally.", "That's going to be a bruise at about quarter past."]))
	if _hurt > 0.0: g.push = (_on(a - 6.0) - _on(a)).normalized() * 7.0
	elif rim and wrapf(a - _hand, -180, 180) > -5.0 and wrapf(a - _hand, -180, 180) < 9.0: # behind it, or just about under it: it goes where you go
		var to := minf(_hand + dt * 30.0 * (1.0 if g.robot == null else 4.0), _hand + maxf(0.0, wrapf(a + 5.0 - _hand, -180, 180)))
		if to > _hand:
			if int(to / 6.0) != int(_hand / 6.0): Sound.play("tick", -2.0)
			_hand = to
	if _hand >= 359.0:
		_hand = 0.0
		g.push = Vector3.ZERO
		return true
	return false


func _bot() -> Vector3: # as anybody would: behind the hand first, and then along with it
	var a := _angle()
	if absf(((you() - MID) * Vector3(1, 0, 1)).length() - R) > 3.0: return _on(_hand - 4.0)
	var gap := wrapf(_hand - 4.0 - a, -180, 180)
	return _on(a + clampf(gap, -12.0, 12.0) if absf(gap) > 5.0 else _hand + 3.0)


func _struck(_id: String) -> void:
	g.push = Vector3.ZERO
	g.cam(MID, 40.0)
	_sec.visible = false
	Sound.music("")
	await g.talk([["The Clock", "Oh. Oh, here it comes. I always get nervous. How do I look?"], ["You", "About eleven."], ["The Clock", "Oh, you're kind."]])
	for i in 3:
		Sound.play("ding", 0.0, 0.4)
		g.stage.shake = 0.3
		await g.wait(0.9)
	await g.talk(["It goes on till eleven. The whole lake hums, the way a bridge does."])
	await _in_she_comes()
	await g.talk(["That was a door. It's a long way off. It's a screen door, and there's a step on the porch, and somebody's put down a bag.", ["The Clock", "...Is that somebody coming in?"], ["You", "Eleven o'clock. There's always one."]])
	Sound.music("clock")
	after("clock_push")
	g.cam_back()


## On the far side of everything: a porch light, somebody with a bag, and bang goes the door.
const PORCH := Vector3(12.0, 0, 11.0)
func _in_she_comes() -> void:
	if g.robot: return
	var all: Array[Node3D] = []
	var door := add("d_ajar", PORCH.x, PORCH.z, 45, {"c": "ffc878"}, {"s": 1.3, "free": true})
	door.scale = Vector3(0.24, 1.3, 1.3) # it's only open a crack
	var mom := Person.make("Somebody", {"skin": "ecbca0", "hair": "7a5a40", "hair_style": "bun", "top": "34507a", "legs": "2a3450", "shoes": "2a2020", "hat": "cap", "hat_color": "34507a"})
	p.add_child(mom)
	mom.set_meta("always", true)
	var from := PORCH + Vector3(6.4, 0, -1.2)
	var to := PORCH + Vector3(0.9, 0, 0.9)
	mom.position = Vector3(from.x, p.floor_at(from), from.z)
	mom.face_to(to)
	var bag := add("suitcase", from.x, from.z, 30, {}, {"s": 0.6, "free": true})
	bag.visible = false
	all.append_array([door, mom, bag])
	g.cam(PORCH + Vector3(2.6, 0, 1.6), 11.5)
	await g.wait(1.0)
	var t := mom.create_tween()
	t.tween_method(func(k: float) -> void:
		var q := from.lerp(to, k)
		mom.position = Vector3(q.x, p.floor_at(q), q.z)
		mom.speed = 1.6, 0.0, 1.0, 3.6)
	await t.finished
	mom.speed = 0.0
	bag.position = to + Vector3(0.9, p.floor_at(to), 0.3)
	bag.visible = true
	Sound.play("thud", -10.0, 1.3)
	await g.wait(0.5)
	Sound.play("creak", -6.0, 1.3)
	door.create_tween().tween_property(door, "scale:x", 1.3, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	mom.face_to(PORCH)
	await g.wait(1.1)
	mom.visible = false
	bag.visible = false
	door.create_tween().tween_property(door, "scale:x", 0.05, 0.12)
	Sound.play("clunk", 2.0, 0.8)
	g.stage.shake = 0.15
	await g.wait(1.0)
	g.cam(MID, 40.0)
	for n in all: n.queue_free()


func _watch(_id: String) -> void:
	await g.talk([["Walt", "That was a screen door."], ["You", "I heard it."], ["Walt", "That was our screen door. That's the one that sticks."], ["Walt", "My mom drove the night bus. She said, I'll be home at eleven. And I'd sit on the stairs with the kitchen clock on my knee, and wind it, to help. I used to have a word with it."], ["You", "What did you say?"], ["Walt", "...I said, don't you go to eleven till she's in."],
		["You", "Was she ever late?"], ["Walt", "Not once. Eleven o'clock, every night, for nine years. Bang goes the door. \"Is that boy still up?\""], ["Walt", "That's not the bit that's hard. The bit that's hard is, there was a last time I sat on the stairs. And nobody said. I was twelve, I expect I was tired. I just went to bed. I never told the clock."],
		"He's got a watch on. He's always got a watch on. You've never seen him look at it. He undoes the strap.", "He goes to the edge of the water. He clears his throat.", ["Walt", "She's in. All right? She's in. Thanks for holding on."], "A long way out, something that's been wound up for a very long time goes \"tk\", and lets go."])
	await _catch_up()
	await g.talk(["It's been holding on to all of that. You'd never have known, from the outside.", "The red one gets to the twelve, and sits down. She takes her shoes off. She says \"FINALLY.\""])
	g.cam_back()
	await g.talk([["Walt", "...Well, I'll be. It was only being polite."], "He puts the watch on the grass. It ticks. He lets it.", ["Walt", "It'll manage."]])


## Every night it's been waiting, one after another, as fast as they'll go.
func _catch_up() -> void:
	if g.robot: return
	g.cam(MID, 60.0)
	_sec.visible = true
	await g.wait(0.9)
	Sound.play("whir", -2.0, 0.8)
	var sun: DirectionalLight3D = g.stage.sun
	var was := sun.light_energy if sun else 1.0
	var tone := sun.light_color if sun else Color.WHITE
	var last := [0]
	var t := _min.create_tween()
	t.tween_method(func(k: float) -> void:
		_hand = 360.0 + k * 4320.0 * 2.0
		_red = fposmod(-k * 9000.0, 360.0)
		if int(k * 48.0) != last[0]:
			last[0] = int(k * 48.0)
			Sound.play("tick", -6.0, 0.8 + k * 0.8)
		if sun: # day, night, day, night
			var day := 0.5 - 0.5 * cos(k * TAU * 9.0)
			sun.light_energy = lerpf(was * 0.35, was * 2.1, day)
			sun.light_color = tone.lerp(Color("ffb070") if fmod(k * 9.0, 1.0) < 0.5 else Color("a8c8ff"), 0.6), 0.0, 1.0, 4.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	_hand = 0.0
	if sun:
		sun.light_energy = was
		sun.light_color = tone
	Sound.play("ding", 0.0, 0.5)
	g.stage.shake = 0.4
	_red = 0.0
	await g.wait(1.0)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
