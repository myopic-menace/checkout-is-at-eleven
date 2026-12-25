extends Favor
## Something's crossing the road. It takes three days, and it isn't a chicken.

const X := 20.0 # which bit of road
const FROM := 37.2
const TO := 45.2
const AT := [37.7, 40.2, 42.6] # how far it's gotten: the first morning, the first night, and the second
const HOME := Vector3(X, 0, FROM)
const WEED := Vector3(X + 0.4, 0, 45.4)
const LINE_UP := Vector3(11.0, 0, 44.7)
const BUS := Vector3(12.6, 0, 41.6)
const WHY := ["For the dandelion.", "For the exercise.", "To get to the other side."]
const BACK := {"The Driver": [X + 3.2, 38.4], "Gil": [X - 0.2, 41.2], "Burt": [X - 1.0, 40.0], "June": [X - 2.5, 40.3]} # and where they are for the end of it
const SEATS := {"Gil": [X + 3.0, 45.6, 250], "June": [X - 2.6, 45.4, 120, "sit"], "Burt": [X + 2.2, 37.0, 300]}


func _init() -> void:
	done_ = "Found out why it crossed the road"
	steps = [
		{"goal": "See why the bus has stopped", "at": "@The Driver", "do": _held_up},
		{"at": ["@June", "@Burt", "@Gil"], "later": true, "wait": "Somebody's halfway across the road, and has gone in for the night", "goals": {"@June": "Ask June how it's coming along", "@Burt": "Ask Burt why it's crossing", "@Gil": "See what Gil's taking money for"}, "do": _seats},
		{"goal": "Be there for the finish", "at": "f_slow", "later": true, "wait": "It'll be all the way across tomorrow. Everybody's bringing a sandwich", "do": _finish}]


func opens() -> bool: return G.day > 3
func early() -> bool: return opens() and not over()


func guests(extra: Dictionary) -> void:
	if over(): return
	if not extra.has("The Driver"): extra["The Driver"] = [17.0, 43.3, 40]
	if n() > 0 and not waiting():
		bring(extra, SEATS)


func dress() -> void:
	if over():
		match all.today() % 3: # it's a regular
			0: add("j_tortoise", Vector3(X, 0, 39.0), 0, {}, "f_slow", "Somebody on their way")
			1: add("j_tortoise", Vector3(X, 0, 43.4), 0, {}, "f_slow", "Somebody on their way")
			_: add("j_tortoise", LINE_UP, 260, {}, "f_slow", "Somebody waiting for a bus")
		return
	stand("bus", BUS, 90, {}, "f_bus", "The bus")
	add("j_dandelion", WEED, 0)
	var z: float = AT[n() if n() < 1 or not waiting() else n()]
	add("j_tortoise", Vector3(X, 0, z), 0, {"n": 1 if waiting() and n() > 0 else 0}, "f_slow", "What's holding up the bus")
	for i in n(): add("j_chalk", Vector3(X, 0, AT[i + 1]), 0, {"t": ["MON", "TUE"][i]})
	if n() > 0: p_chairs()


func p_chairs() -> void:
	stand("lawnchair", Vector3(X - 2.6, 0, 45.4), 120, {}, "f_seat0", "A good seat")
	stand("lawnchair", Vector3(X + 4.4, 0, 45.8), 250, {}, "f_seat1", "A good seat")


func _held_up(id: String) -> void:
	await g.talk([["The Driver", "I'd go around. It's a double line."], ["You", "Around what?"], "There's a tortoise in the road. It's going across. You have to look at it for a while to be sure.",
		["The Driver", "I honked. It stopped, to listen."], ["The Driver", "It's come nine feet since breakfast. I've got two people aboard for Tulsa. One of them's knitting the other one a scarf."]])
	var i := await g.ask("The Driver", "You've got an apron. That's a uniform. You wouldn't stop the traffic?", ["What traffic?", "Why's it crossing?", "Do I get a sign?"])
	await g.talk([[["The Driver", "There's always traffic, once you're standing in it."], ["The Driver", "Why does anything cross a... Huh."], ["The Driver", "I've got a paddle. It says STOP on the one side. It says STOP on the other side, too. They sent me two fronts."]][i]])
	park(Vector3(16.2, 0, 45.4), 90)
	g.cam(Vector3(X, 0, 40.4), 8.5)
	await g.play(Stop.new({}))
	clean()
	dress_night(1)
	Sound.play("clunk", -14.0, 1.3)
	await g.talk(["It gets as far as the line in the middle. It looks at the line. Then the head goes in, and the feet go in, one, two, three, four.", ["You", "That's it? For the whole day?"], ["The Driver", "It's had a big day."],
		"The Driver turns the engine off, and draws around it in chalk, and writes MON.", ["You", "It isn't Monday."], ["The Driver", "It might be, by the time it moves."]])
	g.cam_back()
	got(id)


## It's in, and there's chalk by it.
func dress_night(k: int) -> void:
	stand("bus", BUS, 90, {}, "f_bus", "The bus")
	add("j_dandelion", WEED, 0)
	add("j_tortoise", Vector3(X, 0, AT[k]), 0, {"n": 1}, "f_slow", "What's holding up the bus")
	for i in k: add("j_chalk", Vector3(X, 0, AT[i + 1]), 0, {"t": ["MON", "TUE"][i]})


func _seats(id: String) -> void:
	match id:
		"@June": await g.talk([["June", "It opened slowly."], ["You", "Are you reviewing the tortoise?"], ["June", "I'm reviewing the first act. There's one character. Its motives are unclear. I have never been so tense."],
			["June", "Halfway through, it blinked. A man behind me screamed."]])
		"@Burt": await g.talk([["Burt", "Why's it crossing? I asked it. I said, \"State your business.\""], ["You", "What did it say?"], ["Burt", "Nothing. For an hour. Then it looked at me, and it put one foot down. I've had whole letters back from the county with less in them."],
			["Burt", "It's got right of way. I looked it up. Something that slow, it's practically a building."]])
		_:
			await g.talk([["Gil", "Place your bets! WHY'S IT CROSSING THE ROAD? Dandelion's two to one! Exercise is nine to one! And there's one more, but nobody's taking it."], ["You", "What is it?"], ["Gil", "\"To get to the other side.\" It's a hundred to one! It's not even a reason!"]])
			var i := await g.ask("Gil", "One dollar! What'll it be?", WHY)
			await g.talk([["Gil", ["The smart money! There's a big yellow one, right in line with its nose!", "It does have the legs for it! It's got four!", "Ha! It's your dollar! I'll put you down as \"Joke\"!"][i]]])
			G.flags.favors[key]["bet"] = i
	if got(id): g.bark("(It's moved. Nobody saw it. Everybody was looking straight at it.)")


func _finish(id: String) -> void:
	var p := s.town.p
	await g.ui.fade(1.0, 0.4)
	room_for(Vector3(X, 0, 44.4), 2.5, ["The Driver", "June", "Burt", "Gil"])
	g.put_you(Vector3(X + 1.9, 0, 44.4), 260.0)
	park(Vector3(X + 5.4, 0, 43.6), 180)
	var it: Node3D = p.things["f_slow"].node
	g.cam(Vector3(X - 0.6, 0, 44.2), 7.0)
	await g.ui.fade(0.0, 0.4)
	await _go(it, Vector3(X, 0, TO - 0.7), 2.6)
	await g.talk(["It's one foot from the dandelion. Nobody's chewing.", ["June", "I can't look. Describe it to me. Use short words."], ["Gil", "Go on! It's yellow! You love yellow!"], "It sniffs the dandelion. It takes as long as you'd take over a menu."])
	await _go(it, Vector3(X - 1.6, 0, TO), 1.6)
	await g.talk(["It walks around it.", ["Burt", "It WHAT?"]])
	g.cam(Vector3(X - 5.0, 0, 44.4), 9.0)
	await _go(it, LINE_UP, 3.0)
	await g.talk(["It goes along the grass, past the chairs, past the front of the bus, and it stops at the bus stop. It faces front.", "It's standing in line.", ["The Driver", "..."], ["The Driver", "I've been behind you for three days."]])
	Sound.play("door", -4.0)
	await g.talk(["The door opens. There's a click, inside the shell, and a coin rolls out. It's exact change.", ["The Driver", "Where to?"], "The Driver bends down and listens, and then straightens up again, very slowly.", ["The Driver", "It wants the other side of the road."]])
	it.visible = false
	var bus: Node3D = p.things["f_bus"].node
	Sound.play("whir", -6.0, 0.6)
	if g.robot == null:
		p.unblock(bus)
		var t := bus.create_tween()
		t.tween_property(bus, "position:x", X + 22.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	await g.ui.title("Twelve minutes later", "It had to go all the way to the turnaround.", 0.05 if g.robot else 1.6)
	bus.position = Vector3(X + 9.5, 0, 39.4)
	bus.rotation.y = deg_to_rad(270)
	it.position = Vector3(X, 0, FROM)
	it.rotation.y = deg_to_rad(180)
	it.visible = true
	for who: String in BACK: # everybody's come over to see
		var b := g.body(who) as Person
		if b == null: continue
		b.position = Vector3(BACK[who][0], 0, BACK[who][1])
		b.pose = "stand"
		b.face_to(it.position)
	g.put_you(Vector3(X + 2.3, 0, 40.0), 220.0)
	park(Vector3(X + 6.5, 0, 45.6), 90)
	add("j_odds", Vector3(BACK.Gil[0], 0, BACK.Gil[1]) + Vector3(-0.1, 0, 0.1), 45)
	g.cam(Vector3(X + 0.9, 0, 40.0), 8.0)
	await g.ui.fade(0.0, 0.5)
	var bet := int(st().get("bet", 0))
	await g.talk(["It gets off. It's about a yard from where it was on Monday.", ["June", "It's a CIRCLE."], ["Burt", "It crossed the road to get the bus that goes back across the road."], ["The Driver", "It bought a weekly pass."],
		["Gil", "So it wasn't the dandelion! And it wasn't the exercise! It was to get to the... to the..."], _sat, "Gil looks at the board. He looks at it from the other side."])
	if bet == 2:
		await g.talk([["Gil", "A hundred to one. I owe you a hundred dollars."], ["You", "It ended up on the same side."], ["Gil", "It did! It never got to the other side at all! You're a terrible gambler! Here's nine dollars, and don't tell anybody how it works!"]])
		g.tip(9.0)
	else:
		await g.talk([["You", "I had the %s." % ["dandelion", "exercise"][bet]], ["Gil", "Then I'm keeping it! ...No. I can't. I had fifty cents on the dandelion myself. Everybody gets their dollar back. I've never been so moved by an animal."]])
		g.tip(4.0)
	await _turn(it)
	await g.talk(["The tortoise looks at the grass on this side. It looks at the grass on the other side.", "It turns around. It puts one foot on the road.", ["The Driver", "Oh, NO."]])
	g.postcard()
	await g.ui.fade(1.0, 0.5)
	g.cam_back()
	got(id)
	await g.ui.fade(0.0, 0.5)


func _sat() -> void:
	var b := g.body("Gil") as Person
	if b: b.pose = "ground"


func _go(it: Node3D, to: Vector3, secs: float) -> void:
	if g.robot:
		it.position = to
		return
	var from := it.position
	var d := to - from
	var t := it.create_tween()
	t.tween_property(it, "rotation:y", it.rotation.y + angle_difference(it.rotation.y, atan2(d.x, d.z)), 0.4)
	t.tween_method(func(k: float) -> void:
		it.position = from.lerp(to, k)
		it.rotation.z = sin(k * secs * 9.0) * 0.05, 0.0, 1.0, secs)
	await t.finished


func _turn(it: Node3D) -> void:
	if g.robot: return
	var t := it.create_tween()
	t.tween_property(it, "rotation:y", deg_to_rad(0), 1.8)
	await t.finished


func pressed(id: String) -> bool:
	if id == "f_slow" and over():
		await g.talk([["It's off again. It's got its weekly in its mouth.", "It looks at you. It looks at the road. It waits, politely, for you to go first."][all.today() % 2]] if all.today() % 3 != 2 else ["It's at the front of the line. It's the whole line. It's looking the way the bus comes from."])
		return true
	if id == "f_slow":
		await g.talk(["It's a tortoise. It's going as fast as it can, or it isn't. There'd be no way to tell." if not waiting() or n() == 0 else "Everybody's in. There's a very small snore."])
		return true
	if id == "@The Driver" and not over():
		await g.talk([["The Driver", ["I've turned the engine off. It's nice. I'd never heard the birds. They're not good.", "The scarf's nine feet long. They're getting off in Tulsa together."][n() % 2]]])
		return true
	return false


func news() -> Array:
	if not over() or _since_end() != 1: return []
	return ["THE YAWNER. Still ten cents.", "WHY IT CROSSED THE ROAD. Full story on pages two through nine. \"To get the bus,\" says Driver, lying down.", "Weather: slow. Bus: slower. Tomorrow: the same, going the other way."]


func _since_end() -> int: return all._since(int(st().get("day", 0)))


## A paddle, two directions, and one of you. Whoever you're looking at stops. Hold them there long enough, and they'll get a sandwich out.
class Stop extends Mini:
	const DOING := ["is reading the paper", "is having a sandwich", "has nodded off", "has gotten the knitting out", "is doing the crossword"]
	const NEED := 1.5 # how long they've got to be looked at before they settle down
	const LONG := 26.0
	var side := -1
	var gone := 0.0 # how far it's got
	var hid := 0.0
	var hides := 0
	var cars := [{"far": 1.0, "held": 0.0, "calm": 0.0, "n": 0}, {"far": 1.35, "held": 0.0, "calm": 0.0, "n": 2}]
	var said := ""
	var _honk := 0.0

	func auto() -> void: end(1.0)
	func best_yet() -> float: return maxf(0.3, 1.0 - hides * 0.12)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0: return
		var to := side
		if e.is_action_pressed("g_left"): to = -1
		elif e.is_action_pressed("g_right"): to = 1
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: to = -1 if e.position.x < size.x / 2 else 1
		elif pressed(e): to = -side
		else: return
		get_viewport().set_input_as_handled()
		if to != side: Sound.play("whoosh", -16.0, 1.4)
		side = to

	func step(dt: float) -> void:
		if ended: return
		_honk = maxf(0.0, _honk - dt)
		hid = maxf(0.0, hid - dt)
		if hid <= 0.0: gone += dt / LONG
		for i in 2:
			var c: Dictionary = cars[i]
			var faced := (side < 0) == (i == 0)
			if c.calm > 0.0:
				c.calm -= dt
				if c.calm <= 0.0: said = "%s has finished. Look that way!" % ["The one on the left", "The one on the right"][i]
				continue
			if faced:
				c.held += dt
				if c.held > NEED:
					c.held = 0.0
					c.calm = lerpf(6.5, 3.6, gone) * Settings.by(1.5, 1.2)
					c.n += 1
					said = "%s %s." % [["The one on the left", "The one on the right"][i], DOING[c.n % DOING.size()]]
					Sound.play("pop", -12.0, 0.8)
				continue
			c.held = maxf(0.0, c.held - dt * 0.5)
			c.far -= dt * lerpf(0.17, 0.25, gone) * Settings.by(0.6, 0.85)
			if c.far <= 0.0: # near enough. It goes in, and they go back a bit and pretend they didn't
				c.far = 0.75
				hid = 2.2
				hides += 1
				said = "HONK. It's gone in. Give it a moment."
				if _honk <= 0.0: Sound.play("honk", -8.0)
				_honk = 1.0
		if gone >= 1.0: end(best_yet(), 0.8)

	func _car(at: Vector2, way: float, c: Color, i: int) -> void:
		Small3.shade(self, at + Vector2(0, 34), 82, 14)
		draw_rect(Rect2(at + Vector2(-78, -14), Vector2(156, 40)), c)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-48, -14), at + Vector2(-34, -46), at + Vector2(34, -46), at + Vector2(50, -14)]), c.lightened(0.12))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-38, -16), at + Vector2(-28, -40), at + Vector2(28, -40), at + Vector2(38, -16)]), Color("bfe4f0"))
		for x: float in [-46.0, 46.0]:
			draw_circle(at + Vector2(x, 26), 17, Color("1c1a24"))
			draw_circle(at + Vector2(x, 26), 7, Color("b8b8c4"))
		draw_circle(at + Vector2(74 * way, 2), 7, Color("fff0b0"))
		var q: Dictionary = cars[i]
		var head := at + Vector2(6 * way, -24)
		draw_circle(head, 11, [Color("e4b494"), Color("7a4e36")][i])
		if q.calm > 0.0: # whatever they've gotten out
			match int(q.n) % DOING.size():
				0: draw_rect(Rect2(head + Vector2(12 * way - 11, -12), Vector2(22, 24)), Color("f0ece0"))
				1: draw_colored_polygon(PackedVector2Array([head + Vector2(8 * way, 8), head + Vector2(28 * way, 8), head + Vector2(18 * way, -8)]), Color("e8c080"))
				2: draw_string(Kit.title, at + Vector2(4, -58 - fmod(t * 16.0, 22.0)), "z z", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("fff6e0"))
				3: draw_line(head + Vector2(8 * way, 10), head + Vector2(26 * way, -8), Color("d86a98"), 6)
				_: draw_rect(Rect2(head + Vector2(12 * way - 10, -8), Vector2(20, 20)), Color("d8e8d0"))

	func _draw() -> void:
		frame("Stop", "Left or right: %s.  Hold the sign at them till they've found something to do." % Controls.key("move"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(r, Color("b89a48"))
		for i in 40: draw_circle(r.position + Vector2(fposmod(i * 173.0, 870.0), fposmod(i * 61.0, 430.0)), 2.5, Color("8a7a34"))
		var road := Rect2(r.position + Vector2(0, 96), Vector2(876, 262))
		draw_rect(road, Color("46444e"))
		for i in 11: draw_rect(Rect2(road.position + Vector2(i * 80.0 + 16, 126), Vector2(44, 7)), Color("e8c860"))
		var mid := r.get_center().x
		var y := lerpf(r.position.y + 88, road.get_center().y + 4, clampf(gone, 0.0, 1.0))
		draw_dashed_line(Vector2(mid, r.position.y + 70), Vector2(mid, road.get_center().y), Color(1, 1, 1, 0.25), 3, 9)
		for i in 2:
			var way := 1.0 if i == 0 else -1.0
			var x := mid - way * (128.0 + clampf(cars[i].far, 0.0, 1.0) * 212.0)
			_car(Vector2(x, road.position.y + (190 if i == 0 else 74)), way, [Color("d8604a"), Color("4a8ab0")][i], i)
			if cars[i].calm <= 0.0 and cars[i].held > 0.0: bar(Vector2(x - 40, road.position.y + (112 if i == 0 else -2)), 80, cars[i].held / NEED, UI.TEAL)
		# it
		Small3.shade(self, Vector2(mid, y + 20), 34, 9)
		if hid <= 0.0:
			draw_circle(Vector2(mid + sin(t * 1.4) * 2.0, y + 27), 10, Color("a8b868"))
			for x: float in [-1.0, 1.0]:
				for k: float in [-1.0, 1.0]: draw_circle(Vector2(mid + x * 26, y + k * 14 + sin(t * 3.0 + x * k) * 3.0), 8, Color("a8b868"))
				draw_circle(Vector2(mid + x * 4, y + 31), 2, Color("241828"))
		draw_circle(Vector2(mid, y), 27, Color("8a6438"))
		for i in 6: draw_circle(Vector2(mid, y) + Vector2(cos(i * TAU / 6), sin(i * TAU / 6)) * 16, 6.5, Color("b88a50"))
		draw_circle(Vector2(mid, y), 7, Color("b88a50"))
		# you, and the sign
		var foot := Vector2(mid + 84, road.end.y + 60) # the bit of road nobody uses
		Small3.you(self, foot, 0.0, 0.0, Vector2.ZERO)
		var hand := foot + Vector2(56 * side, -112)
		draw_line(foot + Vector2(4, -100), hand + Vector2(0, 26), Small3.own("top").darkened(0.12), 12, true)
		draw_line(hand + Vector2(0, 40), hand, Color("c89a60"), 7)
		var oct := PackedVector2Array()
		for i in 8: oct.append(hand + Vector2(0, -26) + Vector2.from_angle(PI / 8 + i * PI / 4) * 38)
		draw_colored_polygon(oct, Color("d83a3a"))
		oct.append(oct[0])
		draw_polyline(oct, Color.WHITE, 4, true)
		middle(hand + Vector2(0, -19), "STOP", 23, Color.WHITE, Kit.bold)
		var words := said if said != "" else "Which way are they coming from? Both."
		draw_rect(Rect2(r.position + Vector2(0, 0), Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.8))
		middle(Vector2(mid, r.position.y + 31), words, 23, UI.TEXT)
		bar(Vector2(r.end.x - 214, r.end.y - 34), 190, gone, UI.AMBER)
