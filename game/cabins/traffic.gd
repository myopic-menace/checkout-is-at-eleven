class_name StayTraffic
extends Cabin
## Cabin C. It's a traffic light. It's never been across.

const NEAR := 41.0 # the kerb on this side
const FAR := 21.0
var _t := 0.0
var _was := Vector3.ZERO
var _light := 0 # 0 red, 1 amber, 2 green
var _hold := false # everybody, all at once
var _ducks: Array = []
var _trail: Array[Vector3] = []


func _init() -> void:
	key = "traffic"
	guest = "The Traffic Light"
	titles = ["The Big Crossing", "Seven Ducks", "The Other Side", "The Big Crossing, again"]
	stand = [54.4, 45.4, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find The Traffic Light", "at": "@The Traffic Light", "do": _hello},
		{"id": "cross", "goal": "Cross the road", "sub": "Go on green. Stop on red. It means it.", "live": _crossed_far, "bot": _safe.bind(Vector3(46, 0, 17)), "arrow": func() -> Vector3: return Vector3(46, 2.0, 17), "do": _over},
		{"id": "button", "goal": "Press the button", "sub": "Nobody's ever got this far.", "at": "button", "verb": "Press it", "do": _button},
		{"id": "tell", "goal": "Go back and tell The Traffic Light", "at": "@The Traffic Light", "do": _tell}], [
		{"id": "hello1", "goal": "See what The Traffic Light wants", "at": "@The Traffic Light", "do": _hello1},
		{"id": "ducks", "goal": "Take seven ducks across", "sub": "They'll follow you. They stop when you stop. Go on green.", "start": _line_up, "live": _ducking, "bot": _safe.bind(Vector3(46, 0, 12)), "arrow": func() -> Vector3: return Vector3(46, 2.0, 12), "do": _ducked}], [
		{"id": "hello2", "goal": "See what The Traffic Light wants", "sub": "It's on yellow. It's been on yellow all night.", "at": "@The Traffic Light", "do": _hello2},
		{"id": "other", "goal": "Go across with it", "sub": "It's holding your sleeve.", "live": _with_it, "bot": func() -> Vector3: return Vector3(46, 0, 16), "arrow": func() -> Vector3: return Vector3(46, 2.0, 16), "start": _bring, "do": _there}], []][ch]


func build() -> void:
	dreamland(92, 60, "6a7a6a", 6, "8a88b8", 0.44, {"bg": Color("141228"), "sun": Color("ffb890"), "se": 0.55, "rot": Vector3(-34, 40, 0), "sat": 1.14}, "train", 17.0)
	p.spots = {"in": Vector3(46, 0, 53)}
	p.ground(0, 21, 92, 20, Color("3c3a46"), 7)
	p.ground(0, 19, 92, 2, Color("a8a0a8"), 13); p.ground(0, 41, 92, 2, Color("a8a0a8"), 13)
	for i in 10: p.ground(42, 21 + i * 2, 8, 1, Color("f0ece0"), 7)
	for i in 12:
		if i != 5 and i != 6: p.ground(i * 8 + 1, 31, 4, 1, Color("e8c85a"), 7)
	me("The Traffic Light", 52.4, 43.6, 20, 1.7, {"n": 0})
	add("m_traffic", 39.0, 18.4, 0, {"n": 0}, {"id": "button", "name": "The button", "solid": true, "s": 1.2, "look": "PRESS, it says. WAIT, it says, underneath. It's been a long time since it said it to anybody."})
	p.things["button"].reach = 2.2
	var who_ := [["m_sofa", {"c": "d8584e"}], ["m_sofa", {"c": "50a090"}], ["piano", {}], ["fridge", {}], ["cow", {}], ["d_sheep", {"n": 2, "hat": 2}], ["m_sofa", {"c": "e0a83a"}], ["bed", {"c": "8a6ac0"}]]
	for i in 8: # it isn't cars that wait here
		var near := i % 2 == 0 or ch > 0
		add(who_[i][0], [26.0, 30.0, 34.0, 60.0, 64.0, 69.0, 22.0, 75.0][i], 45.6 if near else 17.4, 180 if near else 0, who_[i][1], {"id": "wait%d" % i, "name": "Somebody waiting", "solid": true, "look": ["\"I've been here since it opened.\"", "It's a sofa. It's looking both ways. It doesn't have a neck, so it's doing it with its whole self.", "It hums a bit. In B flat. It's trying to be patient.", "The little light's on inside. It's reading."][i % 4]})
	for i in 6: add("lamppost", 8.0 + i * 15.0 + (12.0 if i == 3 else -4.0 if i == 2 else 0.0), 44.6 if i % 2 else 17.8, 0, {}, {"solid": true})
	for i in 5: add("stop", [6.0, 14.0, 80.0, 88.0, 86.0][i], [46.0, 16.0, 46.0, 15.0, 52.0][i], 0, {}, {"solid": true})
	for i in 9: if i != 4: add("tree", 6.0 + i * 10.0, 6.0 + (i % 3) * 2.0, i * 40, {}, {"solid": true})
	pond(46, 7, 6, 3.4, "4a90b0")
	if ch == 2: # where they were all going
		for i in 7: add("m_duck", 43.0 + i * 0.95, 7.6, 90, {"n": 1 if i == 6 else 0}).position.y = -0.14
		add("d_bench", 52.2, 12.4, 30, {}, {"solid": true})
		add("m_sofa", 52.2, 12.4, 30, {"c": "d8584e"}, {"s": 0.8}).position.y = 0.5
	_ducks = []
	_hold = false
	_was = Vector3.ZERO
	bed(34.0, 52.0, 0, "e8c83a")
	lines = {"@The Traffic Light": [[["The Traffic Light", "Red. Sorry. Yellow. Sorry. Green. Go on. ...Sorry."]]]}
	fixes = {"@The Traffic Light": {"duster": [["The Traffic Light", "Hee! That's my amber!"]]}}


func put_right(id: String) -> void:
	match id:
		"button": _everybody()
		"ducks": for q: Node3D in _ducks: if is_instance_valid(q): q.position = Vector3(44.0 + _ducks.find(q) * 0.9, 0, 11.0)
		"other": me("The Traffic Light", 47.6, 17.0, 180, 1.7, {"n": 2})


## Round it goes. Green's longest, because it isn't unkind.
func _now() -> int:
	if _hold: return 2
	var k := fmod(_t, Settings.by(8.6, 7.4))
	return 2 if k < (Settings.by(5.6, 4.2)) else 1 if k < (Settings.by(6.8, 5.2)) else 0


func _in_road(z: float) -> bool: return z > FAR + 0.3 and z < NEAR - 0.3


func tick(dt: float) -> void:
	_t += dt
	if ch == 2:
		_was = you()
		return
	var l := _now()
	if l != _light:
		_light = l
		var n := node("@The Traffic Light")
		if n and ch < 3: swap("@The Traffic Light", "m_traffic", {"n": l})
		swap("button", "m_traffic", {"n": l})
		Sound.play("beep" if l == 2 else "tick", -12.0, 1.3 if l == 2 else 0.9)
	var moved := _was != Vector3.ZERO and flat(you() - _was).length() > dt * 1.2
	var id := G.step_id
	if l == 0 and moved and g.busy == 0 and _in_road(you().z) and id in ["v_traffic_cross", "v_traffic_ducks"]: _caught(id)
	_was = you()


func _caught(id: String) -> void:
	Sound.play("whistle", -2.0)
	_t = 0.0
	g.route = PackedVector3Array()
	g.bark(["That was red!", "It's only for your own good!", "Back you go. Everybody saw.", "You moved! I saw your knee!"][randi() % 4], node("@The Traffic Light"), 4.4)
	g.put_you(Vector3(46, 0, 43.4), 180.0)
	_was = Vector3.ZERO
	if id == "v_traffic_ducks":
		_trail = []
		for i in _ducks.size(): _ducks[i].position = Vector3(46, 0, 44.4 + i * 0.9)


## Where a robot ought to be: going, or stood very still.
func _safe(to: Vector3) -> Vector3:
	return to if _now() == 2 or not _in_road(you().z) and you().z < 30.0 else you() if _in_road(you().z) else Vector3(46, 0, 42.4)


func _crossed_far(_dt: float) -> bool: return you().z < FAR - 1.0


func _hello(_id: String) -> void:
	g.cam(Vector3(46, 2, 32), 40.0)
	await g.talk(["It's a road. It's as wide as a field. There isn't a car on it. There isn't a car anywhere.", "There's a sofa, waiting to cross. There's a piano behind it."])
	g.cam_back()
	await g.talk([["The Traffic Light", "STOP! ...No, you're fine, you're on the sidewalk. Sorry. It just comes out."], ["The Traffic Light", "They've all been here for hours. I keep going green, and nobody goes. They don't believe me."], ["You", "Why not?"], ["The Traffic Light", "Because then I go red. They say I'm not consistent."],
		["The Traffic Light", "If one person went. All the way. They'd see. There's a button on the other side. If you press it, I'm allowed to hold it green for as long as I like."], ["The Traffic Light", "Only you have to stop when I'm red. You have to stand really still. I'm so sorry. It's the only thing I've got."]])


func _over(_id: String) -> void: await g.talk(["You're over. Behind you, somebody on a sofa says \"well, I never\"."])


func _button(_id: String) -> void:
	Sound.play("lock")
	await g.talk(["It lights up. WAIT, it says. And then, a bit later, as if it's just thought of it: THANK YOU."])
	Sound.play("beep", -4.0, 1.4)
	g.cam(Vector3(46, 1, 32), 42.0)
	_everybody()
	await g.wait(2.6)
	await g.talk(["Green. It stays green. And they come. The sofas, the piano, the fridge with its little light on, all at once and rather shy, like people going up for seconds."])
	g.cam_back()


func _everybody() -> void:
	_hold = true
	for i in 8:
		var n := node("wait%d" % i)
		if n == null: continue
		p.unblock(n)
		var over := n.position.z > 30.0
		slide(n, Vector3(n.position.x, 0, 17.0 if over else 45.6), 5.0 + (i % 3))
		p.things["wait%d" % i].at = Vector3(n.position.x, 0, 17.0 if over else 45.6)


func _tell(_id: String) -> void:
	await g.talk([["The Traffic Light", "They went! All of them! Did you see the piano? It did a little run!"], ["You", "They trusted you."], ["The Traffic Light", "I had it on green for four minutes. I've never held anything that long. My arm's gone numb. I can't... it's this one, look."], ["The Traffic Light", "What's it like?"], ["You", "What's what like?"], ["The Traffic Light", "Over there."]])


func _hello1(_id: String) -> void:
	await g.talk([["The Traffic Light", "Oh, good, it's you. I've got ducks."], ["The Traffic Light", "Seven. They've come to go to the pond. They'll go behind anybody, in a line. They'd go behind a trash can. They have gone behind a trash can."], ["The Traffic Light", "I can hold it for four seconds. After that there's rules. Would you be the trash can?"]])


func _line_up() -> void:
	if not _ducks.is_empty() and is_instance_valid(_ducks[0]): return
	_ducks = []
	_trail = []
	for i in 7:
		var n := add("m_duck", 46, 45, 180, {"n": 1 if i == 6 else 0})
		n.position = Vector3(46, 0, 45.4 + i * 0.9)
		_ducks.append(n)


func _ducking(dt: float) -> bool:
	var at_ := flat(you())
	if _trail.is_empty() or _trail[-1].distance_to(at_) > 0.25: _trail.append(at_)
	var over := 0
	for i in _ducks.size():
		var n: Node3D = _ducks[i]
		var k := _trail.size() - 1 - (i + 1) * 3
		if k >= 0:
			var d := _trail[k] - flat(n.position)
			if d.length() > 0.1:
				n.position += d.limit_length(dt * 7.0)
				n.position.y = absf(sin(_t * 11.0 + i)) * 0.12
				n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 10.0))
		if n.position.z < FAR - 0.5: over += 1
	if g.busy == 0 and over > 0: g.ui.goal("Take seven ducks across", "%d of 7 over." % over)
	return over == 7


func _ducked(_id: String) -> void:
	Sound.play("cheer", -6.0)
	await g.talk(["Seven over. The last one's got a little hat on. It turns around on the curb, and it looks back at The Traffic Light, and it nods.", ["The Traffic Light", "(from a long way off) DID THEY GO? ARE THEY ALL RIGHT?"], ["You", "ALL SEVEN!"], ["The Traffic Light", "(from a long way off) IS IT A NICE POND?"],
		"There's a bit in its voice, when it says that. You've got half a sofa's worth of road between you, and you can still hear it."])


func _hello2(_id: String) -> void:
	await g.talk([["The Traffic Light", "I've never been."], ["You", "Never been where?"], ["The Traffic Light", "Across."], ["The Traffic Light", "I've sent everybody. I've sent a grand piano. I'd like to see the pond. But somebody's got to do the lights."], ["You", "I could do the lights."], ["The Traffic Light", "It isn't just the colors. It's the tone."], ["You", "Show me."]])
	var how := await g.play(Small3.Tone.new({"head": "Being a traffic light", "yes": "Oh, that's good.", "no": "That was a sort of mauve.", "rounds": [["Red. Firm, but not mad", "e8483a"], ["Yellow. As if you've just thought of something", "f0b030"], ["Green. Like opening a window", "4ac878"]]}))
	await g.talk([["The Traffic Light", "You're a natural! You've got a lovely yellow!" if how > 0.6 else "It's a bit... no, it's fine. It's got feeling."], ["The Traffic Light", "Right, then. I'm going to go. I'm going. Is it safe?"], ["You", "It's green."], ["The Traffic Light", "How do you know?"], ["You", "You are."]])
	_bring()


func _bring() -> void:
	swap("@The Traffic Light", "m_traffic", {"n": 2})
	node("@The Traffic Light").scale = Vector3.ONE * 1.7


func _with_it(dt: float) -> bool:
	var n := node("@The Traffic Light")
	var d := flat(you() - n.position)
	if d.length() > 2.0:
		n.position = flat(n.position) + d.normalized() * dt * minf(d.length() * 1.4, 6.0) + Vector3(0, absf(sin(_t * 7.0)) * 0.2, 0)
		n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 5.0))
	p.things["@The Traffic Light"].at = flat(n.position)
	return n.position.z < FAR - 1.0


func _there(_id: String) -> void:
	put_right("other")
	g.cam(Vector3(48, 0.5, 12.5), 17.0)
	await g.talk([["The Traffic Light", "I'm across. I'm across! It's... it's got a curb. It's got a curb, look, it's the same but it's the other one!"], "There's a pond. There are seven ducks on it, in a line. There's a bench, and there's a sofa sitting on it.", ["The Traffic Light", "..."], ["The Traffic Light", "You can see where I stand, from here."], ["You", "Yes."],
		["The Traffic Light", "I look so small. I look like somebody you'd wave to."], ["The Traffic Light", "Is that what everybody saw? The whole time? Somebody waving them over?"]])
	Sound.play("beep", -6.0, 1.4)
	await g.talk(["Behind you, on the other side, with nobody doing it, it goes green all by itself."])
	g.cam_back()


func bye() -> Array:
	return [[["The Traffic Light", "I went to sleep on yellow! You're not supposed to! Nothing happened!"]], [["The Traffic Light", "They've sent me a duck. A small one. It's in the shower. It's very well behaved. It waits."]], [["The Traffic Light", "I've been over Main Street four times this morning. Nobody told me to. I looked both ways, and I went."]], [["The Traffic Light", "Green. Green, green, green. Sorry. It's just a nice day."]]][ch]


func dressed(v: int) -> Dictionary: return {"n": 2 if v >= 3 else 0}


func chats(v: int) -> Array:
	var l := ["Stop! ...Go on. Sorry. Stop! ...No, go on.", "There's not much traffic. There was a tumbleweed at nine. I let it go first."]
	if v > 1: l.append("Reggie crossed on my green. He raised his hat to me. I went all three.")
	if v > 2: l.append(("There was somebody standing at the crossing up on the north road. Very tall. No cars, nothing for miles. He'd been waiting there since Sunday for the man to go green. There isn't a man! It's a cattle guard! I went up and did it for him." if G.day < Days.DONE else "There was somebody standing at the crossing up on the north road, before. Very tall. No cars, nothing for miles. He was waiting for the man to go green. There isn't a man! It's a cattle guard! I went up and did it for him. And he got here! I'm counting that as one of mine."))
	return l


func again_lines() -> Array: return ["There's a one-way system now. It's the other way.", "The piano's got its own lane. It's in the key of it.", "It's rush hour! It's three sofas and a goose!"]
