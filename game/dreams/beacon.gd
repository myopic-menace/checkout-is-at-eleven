class_name Beacon
extends Dream
## Room 9. Otis is on nights. He's on nights at a lighthouse, over a lot of cloud, and there are some people still out in it.

var _t := 0.0
var _ray: Node3D
var _out_there: Array = []
var _found := {} # which of them the light's been on
var _look := 0.0
var _on := 0
var _hold := 0.0
var _dawn := 0.0
const LAMP := Vector3(62.0, 0, 34.0)
const R := 24.0
var _moth: Node3D
var _dark := false # the light's out
var _told := false
const BUSES := [205.0, 278.0, 338.0] # which way out they are, from the lamp
## Who else is out there, if the light goes that way: [which way, what, how it's made, how big, how high, which way it's facing, what's said]. None of them's in the book.
const OUT := [[242.0, "d_whaletail", {}, 0.8, 1.0, 30.0, "There's a whale asleep in the cloud, head down. \"Do you MIND?\" says the tail."],
	[308.0, "d_moon", {}, 2.0, -5.0, 20.0, "It's the Moon, in the middle of getting changed. You both say sorry."],
	[176.0, "d_rowboat", {}, 2.0, 1.0, 60.0, "There's a boat out there, with nobody in it. \"Any luck?\" you shout. There's a wait. \"THURSDAY,\" shouts the boat. \"I threw it in again.\""],
	[18.0, "d_quilthill", {}, 1.0, 0.0, 0.0, "The cloud's got a hill in it. The light goes over it, and the hill turns over, and pulls some more cloud up."]]
const LATE := ["The Punchline", "Tuesday's Sleep", "The Right Thing To Say"]


func _init() -> void:
	key = "beacon"
	room = 9
	guest = "Otis"
	called = "The Cloud Lighthouse"


func steps() -> Array:
	return [
		{"id": "otis", "goal": "Find Otis", "sub": "There's a light on. There's always a light on.", "at": "@Otis", "do": _otis},
		{"id": "panes", "goal": "Clean the spare glass", "sub": "The old ones are black. It's a hundred years of moths having a look.", "at": ["pane0", "pane1", "pane2"], "tool": "spray", "do": _pane, "no": {"vacuum": "You get a moth. You say sorry, and put it back.", "duster": "It just moves the dark about.", "iron": "It's glass. It's thinking about it. Don't."}},
		{"id": "lamp", "goal": "Get the light going around", "sub": "Otis has got the crank. He's only got the one speed.", "at": "crank", "verb": "Turn it", "do": _crank},
		{"id": "buses", "goal": "Bring the buses in", "sub": "The light looks where you walk. Stand so that it's on them, and hold it there. There's more than buses out there.", "live": _guiding, "bot": func() -> Vector3: return _spot(_on), "arrow": func() -> Vector3: return _spot(_on) + Vector3(0, 1.6, 0), "do": _in},
		{"id": "late", "goal": "Check in the late arrivals", "sub": "They've been out there for ages. They're all very sorry.", "at": LATE.map(func(q: String) -> String: return "@" + q), "verb": "Check in", "do": _late},
		{"id": "switch", "goal": "Talk to Otis about the switch", "sub": "Everybody's in. There's one more thing to do, on nights.", "at": "switch", "verb": "Have a look at it", "do": _switch},
		{"id": "bed", "goal": "Make the bed", "sub": "It's by the window. It's never been slept in.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(98, 72, "4a4e58", 12, "7a80b8", 0.4, {"bg": Color("141c40"), "sun": Color("ff9058"), "se": 0.8, "rot": Vector3(-20, 66, 0), "sat": 1.14}, "beacon", 18.0)
	p.beyond = false
	p.low = -5.0
	p.hole(0, 0, p.w, p.d)
	p.spots = {"in": Vector3(80, 0, 46)}
	for z in p.d:
		for x in p.w:
			var d := Vector2(x + 0.5 - LAMP.x, z + 0.5 - LAMP.z)
			var edge := R + sin(d.angle() * 5.0) * 1.2 + sin(d.angle() * 11.0) * 0.6
			if d.length() < edge: p.raise(x, z, 1, 1, 0.0, Color("5a6a4c") if d.length() < edge - 3.0 else Color("6a6460"), 6 if d.length() < edge - 3.0 else 12)
	for i in 30:
		var a := i * TAU / 30
		p.mound(LAMP.x + cos(a) * 14.0, LAMP.z + sin(a) * 14.0, 1.7, 0.0, Color("a08a68"), 12)
	add("d_lighthouse", LAMP.x, LAMP.z, 45, {}, {"id": "house", "name": "The lighthouse", "solid": true, "look": "There are two hundred and eleven stairs. There's a chair on every one. He gets tired."})
	_ray = _beam()
	_ray.position = LAMP + Vector3(0, 16.9, 0)
	_ray.visible = false
	p.add_child(_ray)
	for i in 3:
		var q := _out(i, 44.0)
		var n := add("d_latebus", q.x, q.z, 40 + i * 30, {}, {"id": "bus%d" % i, "name": "A late bus", "free": true})
		n.position.y = -1.0
		n.set_meta("always", true)
		p.things["bus%d" % i].use = false
	for i in 34:
		var a := i * 2.4
		var r := R + 9.0 + (i % 6) * 8.0
		var q := LAMP + Vector3(cos(a) * r, 0, sin(a) * r)
		var n := add("d_cloudbank", q.x, q.z, i * 50, {}, {"s": 0.9 + (i % 4) * 0.25})
		n.position.y = -4.6 - (i % 3) * 0.8
		n.set_meta("always", true)
	who("Otis", 73.0, 42.0, 30)
	add("desk", 70.6, 43.6, 30, {}, {"id": "desk", "name": "The night desk", "solid": true, "look": "There's a bell, a book, and a coffee. It's the same coffee."})
	for i in 3:
		add("d_pane", [64.0, 57.0, 50.0][i], [49.0, 51.0, 47.6][i], [0, 0, 20][i], {"n": 0}, {"id": "pane%d" % i, "name": "A spare pane", "fix": true, "look": ["You rub a bit with your sleeve. There's an eye. It's yours.", "You rub a bit. There's Otis, upside down, very small, writing something in a book.", "You rub a bit. It's somebody else's eye. It's only a gull. You both apologize."][i]}); p.things["pane%d" % i].reach = 1.8
	add("d_crank", 66.8, 39.4, 0, {}, {"id": "crank", "name": "The crank", "s": 1.6}); p.things["crank"].reach = 2.0
	add("d_switch", 67.0, 41.8, 30, {}, {"id": "switch", "name": "The switch", "look": "It says NIGHT. There's a bit of tape over the other side. There's writing on the tape. It says DON'T."}); p.things["switch"].reach = 1.8
	add("busstop", 80.0, 38.0, 90, {}, {"solid": true})
	for i in 7: add("lamppost", [82, 73, 58, 45, 44, 54, 76][i], [41, 51, 54, 43, 28, 15, 21][i], 0, {}, {"solid": true})
	for i in 10: add(["rock", "pine", "bush"][i % 3], [82, 47.6, 43, 45, 66, 72, 80, 56, 69, 52][i], [30, 45.2, 36, 20, 13, 16, 26, 18, 54, 42][i], i * 40, {"n": i % 3}, {"solid": true})
	bed(75.0, 34.0, 0, "7a2030", true)
	sock(44.0, 40.6)
	_on = 0
	_dawn = 0.0
	for i in OUT.size():
		var o: Array = OUT[i]
		var a := deg_to_rad(o[0])
		var n := add(o[1], LAMP.x + cos(a) * 37.0, LAMP.z + sin(a) * 37.0, o[5], o[2], {"s": o[3], "free": true})
		n.position.y = -16.0
		n.set_meta("always", true)
		_out_there.append(n)
	_moth = add("d_moth", 57.0, 52.4, 0, {}, {"s": 0.32, "free": true})
	_moth.set_meta("always", true)
	_moth.position.y = 1.4
	_moth.visible = false
	lines = {"@Otis": [[["Otis", "Evening. Is it? Yes. Evening."]]], "@The Punchline": [[["The Punchline", "Wait for it."]]], "@Tuesday's Sleep": [[["Tuesday's Sleep", "Mmf. I'm early for NEXT Tuesday."]]], "@The Right Thing To Say": [[["The Right Thing To Say", "Oh, you look WELL. See? I'm good at this."]]]}
	fixes = {"@Otis": {"duster": [["Otis", "Ha! You'll wake the... there's nobody asleep. Carry on."]], "iron": [["Otis", "Nobody's ever seen this shirt from the front, you know. The desk's in the way."]]}}


func _out(i: int, r: float) -> Vector3:
	var a := deg_to_rad(BUSES[i] + (sin(_t * 0.5 + i) * Settings.by(3.0, 7.0) if G.step_id == "beacon_buses" else 0.0))
	return LAMP + Vector3(cos(a), 0, sin(a)) * r


func _spot(i: int) -> Vector3: return _out(mini(i, 2), 14.0)
## What comes out of the lamp: brightest down the middle, and nothing at all by the time it gets to its edges.
func _beam() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var far := 46.0
	for i in 12:
		var a := i / 12.0
		var b := (i + 1) / 12.0
		for q: Array in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]:
			var k: float = q[0] - 0.5
			st.set_color(Color("ffe9a0") * Color(1, 1, 1, (0.62 if q[1] == 0 else 0.3) * pow(cos(k * PI), 1.5)))
			st.add_vertex(Vector3(k * 1.0, 0, 0) if q[1] == 0 else Vector3(k * 9.0, -15.6, -far))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = 110 # over the outlines
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


func nooks() -> Array: return [[76, 46, 6], [60, 50, 6], [48, 40, 5], [66, 20, 5]]


func after(id: String) -> void:
	match id:
		"beacon_lamp": _ray.visible = true
		"beacon_buses":
			for i in 3: _park(i, true)
			_folk()
		"beacon_switch":
			_ray.visible = false
			_dawn = 1.0
			node("bed").visible = true
	if id.begins_with("beacon_panes:"):
		var k := id.get_slice(":", 1)
		var q := at(k)
		var turn := node(k).rotation_degrees.y
		node(k).visible = false
		add("d_pane", q.x, q.z, turn, {"n": 1})


func _park(i: int, now := false) -> void:
	var n := node("bus%d" % i)
	var a := deg_to_rad([20.0, 350.0, 325.0][i])
	var to := LAMP + Vector3(cos(a), 0, sin(a)) * (R + 5.0)
	n.rotation.y = -a
	if now: n.position = to + Vector3(0, -1.0, 0)
	else: slide(n, to + Vector3(0, -1.0, 0), 5.0)


func _folk() -> void:
	for i in 3:
		if p.things.has("@" + LATE[i]): continue
		being(LATE[i], [82.0, 78.6, 74.6][i], [34.6, 30.4, 26.0][i], 40, 1.2)
		p.things["@" + LATE[i]].reach = 1.9


func tick(dt: float) -> void:
	_t += dt
	_flit(dt)
	if _ray.visible:
		var d := you() - LAMP if not s.past("beacon_buses") else Vector3(-1.0, 0, sin(_t * 0.2) * 0.4)
		_ray.rotation.y = lerp_angle(_ray.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 5.0)) if g.robot == null else atan2(-d.x, -d.z)
	if not s.past("beacon_buses"):
		for i in range(_on, 3):
			var q := _out(i, 44.0)
			node("bus%d" % i).position = Vector3(q.x, -1.0 + sin(_t * 0.8 + i) * 0.4, q.z)
	if _dawn > 0.0:
		_dawn = minf(1.0, _dawn + dt * 0.12)
		if g.stage.sun: g.stage.sun.light_energy = lerpf(0.8, 1.7, _dawn)


## It came off the second pane. It goes where the light goes, and the light goes where you go. When there isn't one, it knows who's always on.
func _flit(dt: float) -> void:
	_moth.visible = s.past("beacon_panes") or G.did("beacon_panes:pane1")
	if not _moth.visible: return
	var to := you() + Vector3(cos(_t * 1.7) * 1.3, 2.3 + sin(_t * 3.1) * 0.25, sin(_t * 1.7) * 1.3)
	if _dark or s.past("beacon_switch"): to = p.folk["Otis"].position + Vector3(0.5, 1.25, -0.2) if p.folk.has("Otis") else to
	_moth.position = _moth.position.lerp(to, 1.0 - exp(-dt * 3.0))
	_moth.rotation.y = -_t * 1.7 if not _dark else 0.5
	_moth.rotation.z = sin(_t * 26.0) * (0.22 if not _dark else 0.03)


func _guiding(dt: float) -> bool:
	if g.busy > 0: return false
	if not _told and _t > 1.0:
		_told = true
		g.bark("The moth can't believe its luck. The light's following YOU.")
	var d := (you() - LAMP) * Vector3(1, 0, 1)
	_look_out(d, dt)
	var b := (_out(_on, 44.0) - LAMP) * Vector3(1, 0, 1)
	if d.length() > 4.0 and d.angle_to(b) < Settings.by(0.16, 0.1): _hold += dt
	else: _hold = maxf(0.0, _hold - dt * 2.0)
	if _hold > (1.4 if g.robot == null else 0.05):
		_hold = 0.0
		Sound.play("honk", -4.0, 0.8 + _on * 0.1)
		g.bark(["Parp! It's seen you. It puts its indicator on. There's nobody behind it.", "Parp parp! There's somebody waving out of the top window. They've been waving since Thursday.", "PAAARP. That's the last one. The whole cloud goes \"ahh\"."][_on])
		_park(_on)
		_on += 1
	return _on >= 3


## The light's on somebody who'd thought nobody was looking.
func _look_out(d: Vector3, dt: float) -> void:
	var on := -1
	for i in OUT.size():
		var a := deg_to_rad(OUT[i][0])
		if not _found.has(i) and d.length() > 4.0 and d.angle_to(Vector3(cos(a), 0, sin(a))) < 0.14: on = i
	_look = _look + dt if on >= 0 else 0.0
	if _look < 0.5 or g.robot != null: return
	_look = 0.0
	_found[on] = true
	var n: Node3D = _out_there[on]
	var t := n.create_tween()
	t.tween_property(n, "position:y", float(OUT[on][4]), 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.play("pop", -4.0, 0.6)
	g.busy += 1
	g.cam(n.position * Vector3(1, 0, 1) + Vector3(0, 1.5, 0), 21.0)
	g.bark(OUT[on][6], n, 8.0)
	await g.wait(3.4)
	g.cam_back()
	g.busy -= 1
	if _found.size() < OUT.size(): return
	await g.wait(1.5)
	if is_instance_valid(n) and p.folk.has("Otis"): g.bark("\"That's four who aren't in the book,\" Otis shouts. \"I'll put them down as COMPANY.\"", p.folk["Otis"])


func _otis(_id: String) -> void:
	g.cam(Vector3(58, 6, 32), 58.0)
	await g.talk(["Room 9's got a mat outside. It says WELCOME, and under that, \"(ANY TIME)\".", "There's a light on, and it's looking at the door. It's on top of a lighthouse. The lighthouse is on top of a rock. The rock isn't on top of anything. There's only cloud, going off forever."])
	g.cam_back()
	await g.talk([["Otis", "Front desk, good evening. Oh. It's you. You're on days."], ["You", "What are you doing up here?"], ["Otis", "Nights. There's three still to come. It's in the book. \"LATE.\" I can't lock up till they're in."], ["You", "How late are they?"], "He turns the page back. He turns another one back.", ["Otis", "...Quite."],
		["Otis", "It's the glass. It's gone black. I'd do it, but I can't leave the desk. If you leave the desk, that's when the bell goes. That's not a rule. It's just true."]])
	g.give_tool("spray", "Lemon. For glass, brass and the ends of long nights.")


func _pane(id: String) -> void:
	Sound.play("splash", -8.0, 1.5)
	g.bark({"pane0": "It comes off like a curtain. You can see Nebraska.", "pane1": "There's a face on the other side. It's a moth. It says you missed a bit. You did. It's coming along, to see that you do the rest.", "pane2": "So clean that you walk into it."}[id])
	await g.wait(0.6)


func _crank(_id: String) -> void:
	Sound.play("creak")
	await g.talk(["Otis puts the clean glass in. It takes him four trips, and he runs all of them, in case of the bell.", "You lean on the crank. It goes \"nnnnnnn\", and then it goes \"oh, all RIGHT\"."])
	after("beacon_lamp")
	Sound.play("whir")
	await g.talk([["Otis", "She's a bit soft, that lamp. She looks at whoever's walking about. I've never been able to train it out of her."], ["Otis", "So you walk about. And I'll... I'll be here."]])


func _in(_id: String) -> void:
	after("beacon_buses")
	await _down()
	await g.talk(["They come up out of the cloud with their windows lit. The doors go \"tsss\". Three people get down. They're all holding a hat.", ["Otis", "It's them."], ["Otis", "It's really... I've kept their keys."]])
	g.cam_back()


## Down they come, and they hold on to their hats.
func _down() -> void:
	if g.robot: return
	var spots: Array = LATE.map(func(q: String) -> Vector3: return node("@" + q).position)
	for i in 3:
		var n := node("@" + LATE[i])
		n.visible = false
		n.set_meta("always", true)
	g.cam((spots[1] as Vector3) + Vector3(1.0, 0.4, 0), 15.0)
	await g.wait(0.9)
	for i in 3:
		var n := node("@" + LATE[i])
		var from: Vector3 = spots[i].lerp(at("bus2"), 0.9)
		Sound.play("fizz", -8.0, 0.6)
		n.visible = true
		var t := n.create_tween()
		t.tween_method(func(k: float) -> void: n.position = from.lerp(spots[i], k) + Vector3.UP * absf(sin(k * PI * 3.0)) * (1.0 - k * 0.5) * 1.3, 0.0, 1.0, 1.5)
		for j in 3: n.create_tween().tween_callback(Sound.play.bind("boing", -16.0, 1.1 + i * 0.15)).set_delay(j * 0.43)
		await g.wait(0.75)
	await g.wait(0.8)


func _late(id: String) -> void:
	Sound.play("ding", -4.0)
	await g.talk({"@The Punchline": [["The Punchline", "Is this the... am I too late? There was a man, and he walked into a bar."], ["Otis", "When was that?"], ["The Punchline", "1987. I got stuck behind a tractor."], ["The Punchline", "He's been standing there. They've all been STANDING there."], ["You", "Go on, then."], ["The Punchline", "\"OUCH.\""], "It goes very quiet. And then you hear it. It's a long way down, under all the cloud. It's about forty people, and they've waited such a long time.", ["Otis", "Room 4. Hot water's on the left."]],
		"@Tuesday's Sleep": [["Tuesday's Sleep", "Name of Sleep. I'm for Tuesday. I got the wrong bus."], ["Otis", "Which Tuesday?"], ["Tuesday's Sleep", "All of them. The four in the morning bit. When you lie there, and you think about a thing you said to a dentist."], ["Otis", "I had one of those last night."], ["Tuesday's Sleep", "I know, hon. I could see your light."]],
		"@The Right Thing To Say": [["The Right Thing To Say", "Oh, thank goodness. I ran. I always run. I get there, and they're on the stairs, with their coat on, and the door's just shut."], ["The Right Thing To Say", "I'm for Otis."], ["Otis", "..."], ["Otis", "It's all right. It's, um. It was a long time ago."], ["The Right Thing To Say", "I know it was. I've come all the way."]]}[id])


func _switch(_id: String) -> void:
	await g.talk([["Otis", "My dad did nights. Same desk. He'd come off as I was going out to school. We'd be in the door together, about as long as it takes to get through a door."], ["Otis", "He'd say, \"It's all yours.\" And I never knew what you said back. I'd say, \"Right.\" Eleven years. \"Right.\""], ["Otis", "And then he retired, and I got the desk. And there's nobody coming in the door."],
		["The Right Thing To Say", "(it's very quiet, for something so round) You say, \"See you in the morning.\""], ["Otis", "..."], ["Otis", "That's it? That's all it was?"], ["The Right Thing To Say", "It's a good one. It's got everything in it."], "He looks at the switch. There's tape on it. It's his dad's writing.",
		["Otis", "I've never turned it off. You think, there might be one more. There's ALWAYS one more. And if there isn't, then what am I... what's the night clerk FOR?"], ["You", "What happens if you turn it off?"], ["Otis", "I don't know. I'm always in bed by then."]])
	var i := await g.ask("You", "It's a big switch. It'll want two of you.", ["\"Together. On three.\"", "\"They're all in, Otis.\"", "\"See you in the morning.\""])
	await g.talk([[["Otis", "One. Two. ...Is it on three, or after thr"]], [["Otis", "They are, aren't they?"], ["Otis", "They're all IN."]], [["Otis", "..."], ["Otis", "See you in the morning."]]][i])
	Sound.play("clunk", 2.0, 0.7)
	after("beacon_switch")
	_dark = true
	_dawn = 0.0
	if g.robot == null:
		p.glow = 0.1
		p.light["se"] = 0.1
		g.stage.relight()
		g.cam(p.folk["Otis"], 9.0)
		await g.wait(1.4)
	await g.talk(["The light goes out. It's black, for as long as it takes to be sorry.", "Something soft goes past your ear. It's the moth. It goes around once, looking for the light. Then it sits down on Otis.", ["Otis", "...I'm not even ON."], "It doesn't seem to agree."])
	p.glow = 0.4
	p.light["se"] = 0.8
	g.stage.relight()
	_dawn = 0.01
	g.cam(Vector3(48, 2, 26), 50.0)
	await g.wait(1.4)
	Sound.play("chime")
	await g.talk(["And then it isn't. There's a line, right along the bottom. It goes pink. It goes a color that doesn't have a name, since everybody who's seen it was too busy looking.", "It was there the whole time. It was behind the lamp.", ["Otis", "Is it like that every day?"], ["You", "It's called morning."], ["Otis", "I've written that word in the book four thousand times."]])
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
