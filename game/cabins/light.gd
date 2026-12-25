class_name StayLight
extends Cabin
## Cabin A. It's a lighthouse. It's afraid of the dark, on account of never having seen any.

const LAMPS := [Vector2(48, 36), Vector2(34, 42), Vector2(24, 28), Vector2(42, 18)]
var _lamp: Node3D
var _t := 0.0


func _init() -> void:
	key = "light"
	guest = "The Lighthouse"
	titles = ["The Long Dark", "Ships in the Wheat", "Lights Out", "The Long Dark, again"]
	stand = [52.6, 55.4, 30.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find The Lighthouse", "sub": "It's the only thing you can see.", "at": "@The Lighthouse", "do": _hello},
		{"id": "lamps", "goal": "Light the lamps", "sub": "Four of them, out in the wheat.", "at": ["lamp0", "lamp1", "lamp2", "lamp3"], "verb": "Light it", "do": _light},
		{"id": "house", "goal": "Knock at the dark house", "sub": "Everybody else has got a light on.", "at": "house", "verb": "Knock", "do": _house},
		{"id": "turn", "goal": "Tell The Lighthouse what's back there", "at": "@The Lighthouse", "do": _turn}], [
		{"id": "ships", "goal": "See what The Lighthouse wants", "at": "@The Lighthouse", "do": _ships},
		{"id": "last", "goal": "Go to the ship that won't come in", "sub": "It's stopped, over in the long wheat.", "at": "boat", "verb": "Knock on the side", "do": _last},
		{"id": "wave", "goal": "Tell The Lighthouse", "at": "@The Lighthouse", "do": _wave}], [
		{"id": "off", "goal": "Go to The Lighthouse", "sub": "It's got its coat on.", "at": "@The Lighthouse", "do": _off},
		{"id": "lamps2", "goal": "Put the lamps out", "sub": "All of them. Say goodnight to each one.", "at": ["lamp0", "lamp1", "lamp2", "lamp3"], "verb": "Goodnight, lamp", "do": _out},
		{"id": "switch", "goal": "Turn off the Lighthouse", "sub": "It's around the back. It's never been used.", "at": "@The Lighthouse", "verb": "Click", "do": _click}], []][ch]


func build() -> void:
	dreamland(70, 60, "4a4a72", 6, "4a4a98", 0.34 if ch != 2 else 0.42, {"bg": Color("05051a"), "sun": Color("7078d8"), "se": 0.3, "rot": Vector3(-40, 30, 0), "sat": 1.1}, "tide", 16.0)
	p.spots = {"in": Vector3(60, 0, 50)}
	var homes := [Vector2(12, 12), Vector2(20, 6.6), Vector2(34, 8), Vector2(56, 10), Vector2(62, 22), Vector2(8, 44), Vector2(58, 34)] # and the bed
	for i in 46: # wheat, but not through anybody's front room
		var x := 4.0 + fmod(i * 23.9, 62.0)
		var z := 4.0 + fmod(i * 14.3, 52.0)
		if homes.any(func(q: Vector2) -> bool: return q.distance_to(Vector2(x, z)) < 4.4) or LAMPS.any(func(q: Vector2) -> bool: return q.distance_to(Vector2(x, z)) < 3.0): continue
		if Vector2(x, z).distance_to(Vector2(60, 50)) > 5.0 and Vector2(x, z).distance_to(Vector2(52, 44)) > 4.0: add("m_wheat", x, z, i * 37, {"w": 5.0})
	for i in 6: add("m_hutch", [12.0, 20.0, 34.0, 56.0, 62.0, 8.0][i], [12.0, 6.6, 8.0, 10.0, 22.0, 44.0][i], [30, 10, 0, -10, -40, 60][i], {"n": i * 2 + 1 if i == 2 else i * 2, "dark": i == 2}, {"solid": true, "id": "house" if i == 2 else "hutch%d" % i, "name": "The dark house" if i == 2 else "A house with its light on", "look": "Somebody's in. Somebody's doing a crossword."})
	p.things["house"].at = Vector3(34.0, p.floor_at(Vector3(34, 0, 9.9)), 9.9) # the front step
	for i in 4: add("m_postlamp", LAMPS[i].x, LAMPS[i].y, 0, {"n": 1 if ch else 0}, {"id": "lamp%d" % i, "name": "A lamp", "solid": true})
	me("The Lighthouse", 52, 44, 60, 1.6, {"lit": 1})
	add("d_moon", 10, 26, 30, {}, {"y": 0.0, "s": 0.8}).position.y = 9.0
	if ch == 1:
		for i in 5: add("d_paperboat", 14.0 + i * 5.0, 50.0 + (i % 2) * 3.0, i * 60, {"c": "ffb04a"}, {"s": 1.4})
		add("d_paperboat", 18.0, 34.0, 40, {"c": "ffb04a"}, {"id": "boat", "name": "A small ship", "solid": true, "s": 1.8})
	bed(58.0, 34.0, 0, "d83a3a")
	_lamp = add("bulb", 60, 50, 0, {"lc": "ffd8a0", "e": 1.4, "r": 7.0}, {"y": 2.4})
	lines = {"@The Lighthouse": [[["The Lighthouse", "It's round. I go around. That's why it's called rounds. Is that why it's called rounds?"]]], "bed": ["A bed, in a field, with a night light. With four."]}


func put_right(id: String) -> void:
	if id.begins_with("lamps:"): swap(id.get_slice(":", 1), "m_postlamp", {"n": 1})
	if id.begins_with("lamps2:"): swap(id.get_slice(":", 1), "m_postlamp", {"n": 0})
	if id == "switch":
		me("The Lighthouse", 52, 44, 60, 1.6, {"lit": 0})
		_stars()


func tick(dt: float) -> void:
	_t += dt
	if is_instance_valid(_lamp): _lamp.position = you() + Vector3(0, 2.4, 0)
	var n := node("@The Lighthouse")
	if n and ch < 2 and g.busy == 0: n.rotation.y = deg_to_rad(60 + sin(_t * 0.5) * 50.0)


func _stars() -> void:
	for i in 60: add("d_star", fmod(i * 17.7, 70.0), fmod(i * 11.3, 60.0), i * 40, {"c": ["ffe08a", "c0d8ff", "ffd0f0"][i % 3], "s": 0.7}, {}).position.y = 5.0 + fmod(i * 3.7, 7.0)


func _hello(_id: String) -> void:
	g.cam(Vector3(44, 3, 36), 30.0)
	await g.talk(["It's a field, at night. It goes on for as long as you like, and then a bit longer."])
	g.cam_back()
	await g.talk([["The Lighthouse", "Who's there! Stand in the light! ...Oh. Hello. You've got towels."], ["You", "Housekeeping. Is everything all right?"], ["The Lighthouse", "No. There's something behind me."], ["You", "What is it?"], ["The Lighthouse", "I don't KNOW. I turn around, and it's gone. And then it's behind me again. I've been at this for a hundred and ten years."],
		["The Lighthouse", "People tell me about it. They say \"thank goodness for you, it's so dark out\". What's DARK? Is it big? Does it bite?"], ["You", "I'll go and have a look for you."], ["The Lighthouse", "You'd go IN it?"]])


func _light(id: String) -> void:
	Sound.play("chime", -6.0, 0.9 + int(id.right(1)) * 0.1)
	g.bark(["Click. Oh, there's a lot of wheat.", "This one says thank you.", "Somebody's left a sandwich here. For the lamp, by the look of it.", "And that's you lit. You look nice."][int(id.right(1))])
	put_right("lamps:" + id)
	await g.wait(0.4)


func _house(_id: String) -> void:
	Sound.play("thump", -4.0)
	await g.talk(["Knock knock.", ["The Eleventh Sheep", "We're in bed."], ["You", "Sorry. Is everything all right? Your light's off."], ["The Eleventh Sheep", "Well, YES. It's night. That's what it's for."], ["The Eleventh Sheep", "Are you with the tall one? With the hat? It keeps sweeping in through the curtains. Very bright. Very worried."],
		["The Eleventh Sheep", "Tell it there's nothing the matter back here. It's only everybody."]])


func _turn(_id: String) -> void:
	await g.talk([["The Lighthouse", "You came BACK. What is it? Is it awful?"]])
	var i := await g.ask("The Lighthouse", "What's in the dark?", ["\"Wheat, mostly.\"", "\"Everybody. They're asleep.\"", "\"Same as in the light, with its shoes off.\""])
	await g.talk([["The Lighthouse", ["WHEAT? I've been frightened of BREAD?", "All of them? All that time? And nobody said?", "...Its shoes off. Oh. Oh, that's not frightening at all, is it."][i]], ["You", "Do you want to see? You'd have to stop going around."], "It stops. You can hear it stop. It's like a fridge going off.", "It turns to face the other way, very slowly, with its eyes shut. And then it opens one."])
	g.cam(Vector3(36, 3, 24), 44.0)
	Sound.play("chime")
	await g.talk([["The Lighthouse", "..."], ["The Lighthouse", "There's little ones. There's little ones of ME."], ["You", "Those are lamps."], ["The Lighthouse", "They're doing a beautiful job."]])
	g.cam_back()


func _ships(_id: String) -> void:
	await g.talk([["The Lighthouse", "It's you! I haven't been frightened once. Well, once. It was a moth."], ["The Lighthouse", "There's a lot of ships tonight. They come in across the wheat. I can only look one way at a time, and I will keep looking at the lamps. Would you steer?"]])
	await g.play(Beam.new({}))
	g.tip(2.0)
	await g.talk([["The Lighthouse", "That's five. That's all home but one. There's a small one out there that's just... stopped."], ["The Lighthouse", "It's not on the rocks. It's not on anything. It's looking at me."]])


func _last(_id: String) -> void:
	Sound.play("thud", -6.0)
	await g.talk([["The Case", "Who is it?"], ["You", "Housekeeping. Are you lost?"], "There's a very small suitcase at the wheel. It's got a captain's hat on.", ["The Case", "No. I know exactly where I am. I'm here."], ["You", "The Lighthouse is worried about you."], ["The Case", "It is? About ME?"],
		["The Case", "I've been past eleven times. I'm not going anywhere. I just come out to look at it. It's the only thing out here that's always where you left it."], ["The Case", "I didn't think it could see me. I'm only small."], ["You", "It saw you first."]])


func _wave(_id: String) -> void:
	await g.talk([["The Lighthouse", "Is it hurt? Is it stuck? Did I do it wrong?"], ["You", "It isn't lost. It came to look at you."], ["The Lighthouse", "At me? But I'm what you look at to see something ELSE."], ["You", "Not that one."]])
	g.cam(node("boat"), 14.0)
	Sound.play("honk", -8.0, 1.5)
	await g.talk(["Out in the wheat, something very small goes \"toot\"."])
	g.cam_back()
	await g.talk([["The Lighthouse", "..."], ["The Lighthouse", "Could you tell it I'm on every night? Till late? I don't want to seem keen."]])


func _off(_id: String) -> void:
	await g.talk([["The Lighthouse", "I've had a thought. I've had it for a week. I haven't told anybody."], ["The Lighthouse", "I'd like a night off."], ["You", "Who'll look after the ships?"], ["The Lighthouse", "That's it. That's the thought. There weren't any lighthouses, once. And there were ships."], ["The Lighthouse", "So what were they looking AT?"],
		["You", "...We'll have to put everything out, to see."], ["The Lighthouse", "Everything. Yes. I thought you'd say that. Hold my hand? I don't have one. Hold my rail."]])


func _out(id: String) -> void:
	Sound.play("tick", -2.0, 0.8)
	g.bark(["Goodnight, lamp.", "Goodnight, lamp. Mind the moths.", "Goodnight, lamp. I'll leave the sandwich.", "Goodnight. It's got very big out here."][int(id.right(1))])
	put_right("lamps2:" + id)
	await g.wait(0.4)


func _click(_id: String) -> void:
	await g.talk([["The Lighthouse", "Is it a big switch?"], ["You", "It's just a switch. It says ON. There's a bit of tape over the other end."], ["The Lighthouse", "I'm ready. I'm not. Go on."]])
	Sound.play("lock")
	g.cam(Vector3(44, 5, 34), 40.0)
	put_right("switch")
	await g.wait(1.8)
	await g.talk(["It's dark. It's as dark as it's ever been.", "And then, because there's nothing left to be brighter than them, they come out.", ["The Lighthouse", "Oh."], ["The Lighthouse", "Oh, there's THOUSANDS of us."], ["You", "That's what they steered by."], ["The Lighthouse", "They've been there the whole time? Behind ME?"]])
	await g.play(Small.Stars.new({"head": "Join them up", "name": "The Tall One", "stars": [Vector2(0.36, 0.98), Vector2(0.42, 0.42), Vector2(0.36, 0.3), Vector2(0.42, 0.14), Vector2(0.5, 0.02), Vector2(0.58, 0.14), Vector2(0.64, 0.3), Vector2(0.58, 0.42), Vector2(0.64, 0.98)], "art": [[Vector2(0.36, 0.98), Vector2(0.42, 0.42), Vector2(0.36, 0.3), Vector2(0.42, 0.14), Vector2(0.5, 0.02), Vector2(0.58, 0.14), Vector2(0.64, 0.3), Vector2(0.58, 0.42), Vector2(0.64, 0.98), Vector2(0.36, 0.98)]]}))
	g.cam_back()
	await g.talk([["The Lighthouse", "That one's got a hat like mine."], ["You", "I think that one's you."], ["The Lighthouse", "...Somebody must have looked at it, and thought, I'll build one of those."], "Away over the wheat there are six ships, going home. They aren't in any hurry. One of them goes \"toot\"."])


func bye() -> Array:
	return [[["The Lighthouse", "I slept right through. I faced the WALL. It was marvelous."], ["The Lighthouse", "I'll be out the front, if anybody wants to be found."]],
		[["The Lighthouse", "I've had a postcard. From a suitcase. There's a picture of me on it."], ["The Lighthouse", "It says \"wish I was there\". That's the wrong way around. I think it's meant."]],
		[["The Lighthouse", "I'm keeping the switch. I've peeled the tape off. I won't use it much."], ["The Lighthouse", "It's just nice to know I'm doing it on purpose."]],
		[["The Lighthouse", "All quiet. Everybody's home. I counted them twice, and then I counted me."]]][ch]


func dressed(_v: int) -> Dictionary: return {"lit": 1}


func chats(v: int) -> Array:
	var l := ["I do evenings out here now. Somebody stubbed their toe on the step last week, and I took it personally.", "Leon asked me to look at his stroke. I looked at it. I looked at it from every side."]
	if v > 1: l.append("There's a suitcase comes by, most nights. It doesn't stop. It slows down a bit. That's how you can tell.")
	if v > 2: l.append("There's something out past the road, some nights. A good way off. Taller than me. It put its hand up. I dipped my light. You do, don't you, to be polite.")
	return l


func again_lines() -> Array: return ["There's fog in the wheat. It's lovely. It's like being hugged by a rumor.", "I've been around eleven times tonight. I waved at everyone. Some of them were scarecrows.", "It's you! I saw you coming. That's what I'm FOR."]


## Turning a light, to bring in six ships. They only come on when they can see where they're going.
class Beam extends Mini:
	var way := -PI / 2
	var ships: Array = [] # {a, far, lost, home}
	var home := 0
	var said := ""
	var said_t := 0.0
	const ALL := 6

	func begin() -> void:
		for i in ALL: ships.append({"a": -PI * (0.12 + 0.76 * ((i * 3) % ALL) / (ALL - 1.0)), "far": 1.0 + (i / 2) * 0.28, "lost": 0.0, "home": false})

	func auto() -> void: end(1.0)

	func step(dt: float) -> void:
		if ended: return
		said_t -= dt
		var st := Controls.stick()
		if st.length() > 0.3 and st.y < 0.5:
			var to := clampf(st.angle() if st.y < 0.0 else (0.0 if st.x > 0 else -PI), -PI, 0.0)
			way = move_toward(way, to, dt * 2.6)
		for q: Dictionary in ships:
			if q.home: continue
			var on := absf(way - q.a) < (Settings.by(0.2, 0.145))
			if q.far > 1.0: q.far -= dt * 0.045 # still over the edge of everything
			elif on:
				q.far -= dt * 0.2
				q.lost = maxf(0.0, q.lost - dt * 2.0)
			else:
				q.lost += dt
				q.a = clampf(q.a + sin(t * 0.7 + q.a * 9.0) * dt * 0.05, -PI * 0.92, -PI * 0.08)
				if q.lost > (Settings.by(17.0, 12.0)) and q.far < 0.85:
					q.lost = 0.0
					q.far = minf(1.0, q.far + 0.22)
					said = ["\"Is it left at the scarecrow?\"", "\"We've come up in somebody's turnips.\"", "\"Backing out. Mind the cow.\""][randi() % 3]
					said_t = 2.4
					Sound.play("honk", -12.0, 0.8)
			if q.far <= 0.0:
				q.home = true
				home += 1
				said = ["Home.", "Home. Somebody's put the kettle on.", "That one had a goat on it.", "Home. They're all waving.", "Home, and backwards. Very stylish.", "And that's everybody."][home - 1]
				said_t = 2.4
				Sound.play("chime", -4.0, 0.8 + home * 0.08)
				if home == ALL: end(1.0, 1.6)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion:
			var d: Vector2 = e.position - foot()
			if d.y < 0.0: way = clampf(d.angle(), -PI, 0.0)

	func foot() -> Vector2: return Vector2(area.get_center().x, area.end.y - 70)
	func at(q: Dictionary) -> Vector2: return foot() + Vector2.from_angle(q.a) * Vector2(1.0, 0.92) * (64 + minf(q.far, 1.0) * 330)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.06, 0.88))
		draw_rect(area, Color("0c0c26"))
		var q0 := area.position
		for i in 90: # wheat
			var x := fmod(i * 97.3, 870.0) + 5
			var y := 60 + fmod(i * 53.9, 400.0)
			draw_line(q0 + Vector2(x, y), q0 + Vector2(x + 3 + sin(t + i) * 2, y - 13), Color("2a2a52"), 2)
		var f := foot()
		var wide := Settings.by(0.2, 0.145)
		for k in 3:
			var w := wide * (1.0 - k * 0.24)
			draw_colored_polygon(PackedVector2Array([f + Vector2(0, -46), f + Vector2.from_angle(way - w) * 440, f + Vector2.from_angle(way + w) * 440]), Color(1.0, 0.9, 0.6, 0.12))
		for q: Dictionary in ships:
			if q.home or q.far > 1.0: continue
			var p := at(q)
			var on := absf(way - q.a) < wide
			var c := Color("fff4dc") if on else Color("5a5a86")
			var bob := Vector2(0, sin(t * 3.0 + q.a * 5.0) * 3)
			draw_colored_polygon(PackedVector2Array([p + bob + Vector2(-24, -8), p + bob + Vector2(24, -8), p + bob + Vector2(13, 9), p + bob + Vector2(-13, 9)]), c)
			draw_colored_polygon(PackedVector2Array([p + bob + Vector2(0, -34), p + bob + Vector2(0, -10), p + bob + Vector2(18, -10)]), Color("ff8a5a") if on else c.darkened(0.2))
			if q.lost > 7.0 and not on: middle(p + Vector2(0, -42), "?", 26, UI.AMBER, Kit.title)
		for i in home: draw_circle(f + Vector2(-120 + i * 48, 48), 7, UI.AMBER)
		draw_colored_polygon(PackedVector2Array([f + Vector2(-20, 40), f + Vector2(-13, -34), f + Vector2(13, -34), f + Vector2(20, 40)]), Color("f4ecdc"))
		for i in 3: draw_rect(Rect2(f + Vector2(-17 + i * 1.5, 22 - i * 24), Vector2(34 - i * 3, 11)), Color("d83a3a"))
		draw_circle(f + Vector2(0, -46), 14, Color("ffe08a"))
		draw_rect(area, UI.LINE, false, 2)
		text(q0 + Vector2(24, 48), "Bring them in", 42, UI.PINK, Kit.neon)
		text(q0 + Vector2(720, 44), "%d of %d home" % [home, ALL], 24, UI.AMBER, Kit.bold)
		if said_t > 0.0: middle(Vector2(area.get_center().x, area.end.y + 34), said, 24, UI.TEXT)
		else: middle(Vector2(area.get_center().x, area.end.y + 34), "Point the light: %s. They come in while they can see it." % Controls.key("move"), 21, UI.DIM)
