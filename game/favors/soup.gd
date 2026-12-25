extends Favor
## The soup's got something to say, and it keeps saying it to the wrong people.

const WRONG_SIDE := Vector3(65.25, 1.06, 28.25) # of the counter: the one with no stools
const DOWN := {"Walt": "Soup says sit, I sit. I don't argue with a lunch.", "Doris": "I'm only down here till somebody tells me it wasn't me, dear.", "Lou": "I've been told to sit down by a soup. I've put it in the log. I didn't know what to put it under.",
	"June": "I'm told it's compulsory. The curb is firm. Three stars.", "Pim": "I'm sitting undercover.", "Leon": "I'm not very good at it on land.", "Flo": "I've been down here ten minutes! Is this what people do?", "Dotty": "I only sat down to be polite, dear. Now I can't think how it undoes.",
	"Reggie": "One doesn't sit on a curb. One perches.", "Burt": "I'd like it put down that I sat first.", "Aldo": "It's lovely and cool! I can feel it right through my pants!", "Vera": "If it's a trap, it's a very comfortable one."}
const REPLIES := [["YOU FIRST", "...I've got a pan on."], ["HELLO MAE", "...Hello."], ["MORE SALT", "There's plenty of salt."]]


func _init() -> void:
	done_ = "Found out who the soup was talking to"
	steps = [
		{"goal": "Bev's got some soup that needs looking at", "at": "@Bev", "do": _asked},
		{"at": ["@Burt", "@Gil", "@Vera"], "chain": true, "goals": {"@Burt": "Ask Burt what his soup said", "@Gil": "Ask Gil what his soup said", "@Vera": "Ask Vera what her soup said"}, "do": _said},
		{"goal": "Tell Bev what the soup said", "at": "@Bev", "do": _order},
		{"goal": "Ask Mae who the soup's for", "at": "@Mae", "do": _mae},
		{"goal": "Tell Bev whose soup it was", "at": "@Bev", "dark": true, "wait": "Tell Bev about the soup when they're closing up, after dark. She'll want to sit down for it. She won't", "do": _tell},
		{"goal": "There's a bowl on the wrong side of Bev's counter", "at": "f_bowl", "later": true, "wait": "It's soup again at Bev's tomorrow", "do": _yours}]


func opens() -> bool: return G.day > 5


## The whole town's sitting down, wherever it was. Nobody's taking any chances.
func guests(extra: Dictionary) -> void:
	if n() == 3 and not extra.has("Leon"): extra["Leon"] = [64.5, 30.5, 180]
	if n() != 3 and not (n() == 4 and not all.dark()): return
	var l: Dictionary = s.rounds.sandbox.spots(Town.SPOTS)
	for who: String in DOWN:
		if extra.has(who) or not l.has(who) or not l[who].has(s.town.part()): continue
		var q: Array = l[who][s.town.part()]
		if q.size() < 4: extra[who] = [q[0], q[1], q[2], "ground"]


func dress() -> void:
	if n() == 5 and not waiting(): add("f_bowl", WRONG_SIDE, 0, {"t": "YOU TOO"}, "f_bowl", "A bowl of soup", 1.45)
	if over() and int(st().get("day", 0)) != all.today(): add("f_bowl", WRONG_SIDE, 0, {"t": ["PEAS", "NEW PAN", "SALT"][all.today() % 3]}, "f_bowl", "A bowl of soup", 1.45)


func _asked(id: String) -> void:
	await g.talk([["Bev", "Hon, can you read?"], ["You", "Mostly."], ["Bev", "It's the soup. It's got letters in. It does a word, now and then. It always has. You don't think about it. Only this week it's got bossy."], ["You", "What does it say?"], ["Bev", "I don't read other people's soup, hon."],
		["Bev", "Burt had one. He wants to see a manager, and I don't know if he means mine or the soup's. Gil had one, and Vera. Go and ask what it wants, would you?"]])
	got(id)


func _said(id: String) -> void:
	match id:
		"@Burt": await g.talk([["Burt", "I have been spoken to by a soup."], ["You", "What did it say?"], ["Burt", "\"YOU.\""], ["You", "Is that all?"], ["Burt", "It was the way it said it."], ["Burt", "And I hadn't even ordered it. She put it down, and said, \"Somebody's left this, hon.\" Well, who? You don't walk out on a bowl of soup. Not one that's called you \"you\"."], ["Burt", "And I wasn't the only one. Gil had one. He stood up."]])
		"@Gil": await g.talk([["Gil", "Sit. That's what mine said. In noodles!"], ["You", "What did you do?"], ["Gil", "I sat! I'd never been so sold on anything! I was already sitting, so I had to get up first."], ["Gil", "I'd love to know who it was for. It was on the wrong side of the counter. There isn't a stool on that side. Who has their lunch where there isn't a stool?"], ["Gil", "Vera's got one, too. She won't say what it said. She's got it on a card."]])
		_: await g.talk([["Vera", "DOWN."], "She's got it written on a card. She's underlined it.", ["Vera", "It's a threat, or it's a crossword. I was up all night, hoping."], ["You", "Was there anything else?"], ["Vera", "A napkin. It had been folded, with a crease down it. You could have cut yourself."],
			["Vera", "And I thought, that's not a threat, then. Nobody folds a napkin for somebody they don't like."]])
	if got(id): g.bark("You. Sit. Down. It's all one soup.")


func _order(id: String) -> void:
	await g.talk([["You", "Burt got you. Gil got sit. Vera got down."], ["Bev", "Well, put them in order, hon. What's it say?"]])
	var i := await g.ask("You", "It says...", ["\"SIT DOWN, YOU.\"", "\"YOU SIT DOWN.\"", "\"DOWN, YOU. SIT.\""])
	await g.talk([["Bev", ["That's got a tone.", "That's my mother. That's her to the life.", "That's a soup for a dog. We had one in on Monday, but he had the stew."][i]], ["Bev", "So there's somebody around here who ought to be sitting down, and they're not."], "She looks up the street, and down it. It's full of them.", ["Bev", "Hold these, hon."]])
	await g.ui.fade(1.0, 0.4)
	Sound.play("door")
	got(id, {"order": i})
	var down := s.town.p.folk.values().filter(func(q: Person) -> bool: return q.pose == "ground").map(func(q: Person) -> Vector3: return q.position)
	var most := func(at: Vector3) -> int: return down.filter(func(q: Vector3) -> bool: return q.distance_to(at) < 9.0).size()
	if not down.is_empty(): # you go out and have a look, and Bev goes around with the pot
		var at: Vector3 = down.reduce(func(a: Vector3, b: Vector3) -> Vector3: return b if most.call(b) > most.call(a) else a)
		var by := s.town.p.nearest_free(at + Vector3(-1.7, 0, 1.5))
		g.put_you(by, rad_to_deg(atan2(at.x - by.x, at.z - by.z)))
		park(s.town.p.nearest_free(by + Vector3(-2.2, 0, 0.6)), 90)
		var b := _in("Bev", 0, 0, 0)
		b.position = s.town.p.nearest_free(at + Vector3(1.5, 0, 1.2))
		b.face_to(at)
		b.pose = "hold"
		g.cam(at + Vector3(1.0, 0, 1.2), 8.0)
		await g.wait(0.3)
	await g.ui.fade(0.0, 0.5)
	await g.talk([["Bev", "(to the whole street) EVERYBODY SIT DOWN! IT'S IN THE SOUP!"], "They sit. They do it right where they are. Nobody around here's going to argue with a lunch.", "You've never seen so many people sitting down. Bev goes around with the coffee."])
	all.again()
	g.cam_back()


func _bowl(at: Vector3, t: String) -> Node3D: return add("f_bowl", at, 0, {"t": t}, "", "", 1.45)


## Behind the counter, wherever they've been all day.
func _in(who: String, x: float, z: float, turn: float) -> Person:
	var b := s.town.p.folk.get(who) as Person
	if b == null: b = s.town.p.person(who, x, z, turn)
	b.position = Vector3(x, 0, z)
	b.turn(deg_to_rad(turn), true)
	b.pose = "stand"
	return b


func _mae(id: String) -> void:
	await g.talk([["You", "Mae? Who's the soup talking to?"], "She holds up a finger. It means \"wait\". With Mae it can also mean \"onions\"."])
	await g.ui.fade(1.0, 0.4)
	room_for(Vector3(64, 0, 29), 6.5, ["Bev", "Mae", "Leon"])
	var bev := _in("Bev", 66.0, 27.1, 0)
	_in("Mae", 63.4, 27.0, 20)
	_in("Leon", 64.5, 30.4, 180)
	g.put_you(Vector3(63.0, 0, 30.6), 170.0)
	park(Vector3(68.6, 0, 31.4), 90)
	g.cam(Vector3(65.2, 0, 29.6), 5.2)
	await g.ui.fade(0.0, 0.4)
	await g.talk(["She fills a bowl. She does something to it with the handle of a spoon, and folds a napkin, and puts it up on the counter. It's the wrong side of the counter."])
	var b := _bowl(WRONG_SIDE, "NOT HIM")
	Sound.play("ding")
	bev.face_to(WRONG_SIDE)
	await g.talk(["Bev's got four plates on one arm, and a pencil in her teeth. She sees the bowl. She doesn't look in the bowl.", ["Bev", "Somebody's left this. You look hungry, hon."]])
	var t := b.create_tween()
	t.tween_property(b, "position", Vector3(64.5, 1.06, 28.6), 0.6)
	await t.finished
	await g.talk(["It goes right past you. You can read it. \"NOT HIM,\" it says.", ["Leon", "...Which him?"], "Mae shuts her eyes.", ["You", "It's for Bev."], ["Mae", "Mm."], ["You", "It's always been for Bev. How long's she been giving it away?"], "Mae holds up three fingers. Then she makes a zero.", ["You", "Thirty days?"], ["Mae", "..."],
		["You", "Thirty years?"], ["Mae", "Mm."], ["You", "Couldn't you just tell her?"], ["Mae", "I start to. And then somebody wants ketchup."]])
	got(id)
	all.again()
	g.cam_back()


func _tell(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(Vector3(64, 0, 29), 6.5, ["Bev", "Mae"])
	var bev := _in("Bev", 65.6, 27.1, 0)
	var mae := _in("Mae", 63.0, 27.0, 180)
	g.put_you(Vector3(65.2, 0, 30.6), 180.0)
	park(Vector3(68.6, 0, 31.4), 90)
	g.cam(Vector3(64.7, 0, 28.7), 5.4)
	await g.ui.fade(0.0, 0.4)
	await g.talk([["You", "That bowl. The one that somebody's always left on the wrong side."], ["Bev", "Every day, hon, about two. I find it a home."], ["You", "Which is the wrong side?"], ["Bev", "The one with no stools! There's never anybody on that side, hon, there's only..."],
		"Bev puts down four plates. You've never seen her put down four plates.", ["Bev", "...They're letters."]])
	await g.talk([["Bev", "There was one that said MY FEET TOO. I gave it to a man from Tucson."], ["Bev", "There was one that said HAPPY BIRTHDAY. Walt had it. He had seconds."], ["Bev", "There was one that just said BEV. I took it all around the room, hon. I said, \"Who's Bev?\""]])
	await g.talk(["Over by the stove Mae's being very busy with a clean pan.", ["Bev", "I haven't stopped talking since I was nineteen. And I can't think what to say."]])
	var i := await g.ask("Bev", "What do I put?", REPLIES.map(func(q: Array) -> String: return "\"%s.\"" % q[0]))
	await g.play(Spell.new({"say": REPLIES[i][0]}))
	await g.walk(bev, Vector3(64.2, 0, 27.0), 2.0, 0.0)
	_bowl(Vector3(63.2, 1.06, 28.25), REPLIES[i][0])
	Sound.play("ding")
	mae.turn(0.0)
	bev.face_to(mae.position)
	await g.talk(["She carries it all the way around, and doesn't spill a letter. She puts it down in front of Mae.", ["Mae", "It's upside down."], ["Bev", "That's how it looks from my side, hon."],
		"Mae turns the bowl around. She reads it. It takes her longer than there are letters.", ["Mae", REPLIES[i][1]]])
	await g.talk([["Bev", "I can't sit, Mae. I've got tables."], "There's nobody at the tables. There's nobody in."])
	bev.turn(0.0)
	await g.wait(0.4)
	var t := bev.create_tween().set_parallel()
	t.tween_property(bev, "position:z", 27.55, 0.9)
	t.tween_property(bev, "rotation:x", 0.2, 0.9)
	await t.finished
	await g.talk(["Bev leans.", "It's only about four inches."])
	await g.ui.fade(1.0, 0.7)
	bev.rotation.x = 0.0
	g.cam_back()
	g.tip(9.0)
	g.postcard()
	got(id, {"reply": i})
	await g.ui.fade(0.0, 0.7)


func _yours(id: String) -> void:
	await g.ui.fade(1.0, 0.3)
	room_for(Vector3(64, 0, 28), 6.0, ["Mae"])
	_in("Mae", 62.6, 27.0, 180)
	g.put_you(Vector3(65.3, 0, 27.2), 0.0)
	park(Vector3(68.6, 0, 31.4), 90)
	g.cam(Vector3(64.9, 0, 28.8), 5.2)
	await g.ui.fade(0.0, 0.3)
	await g.talk(["There's nobody on that side. There's a napkin, with a crease down it.", "\"YOU TOO,\" says the soup.", ["You", "I can't. I've got rooms."], "Mae's got her back to you. She's waiting for something to boil. There isn't anything on."])
	var t := g.you.create_tween()
	t.tween_property(g.you, "rotation:x", 0.2, 0.8)
	t.parallel().tween_property(g.you, "position:z", 27.55, 0.8)
	await t.finished
	await g.talk(["You lean."])
	g.you.rotation.x = 0.0
	got(id)
	g.cam_back()


func pressed(id: String) -> bool:
	var who := id.trim_prefix("@")
	if DOWN.has(who) and (n() == 3 or n() == 4 and not all.dark()) and not who in st().get("sat", []) and s.town.p.folk.has(who) and s.town.p.folk[who].pose == "ground":
		G.flags.favors[key].get_or_add("sat", []).append(who)
		await g.talk([[who, DOWN[who]]])
		return true
	if not over() or int(st().get("day", 0)) == all.today(): return false
	if id == "f_bowl":
		await g.talk([["\"PEAS,\" it says. Bev's been looking at it since two. She thinks it might just be peas.", "\"NEW PAN,\" it says. There's a napkin next to it, in pencil. \"SAW IT, HON. LOVELY.\"", "\"SALT,\" it says. Somebody's moved three of the noodles. It says \"LAST\" now. It's a conversation."][all.today() % 3]])
		return true
	const AFTER := {"Bev": "I leaned again, hon. Twice. I don't want it getting around.", "Mae": "She writes back. ...There's a lot of it. I've had to get a bigger pot.", "Burt": "They've stopped my soup. I got one word out of it, and now I have to talk to people."}
	if not AFTER.has(who) or who in st().get("said", []): return false
	G.flags.favors[key].get_or_add("said", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true


## A few words, in noodles. They come around, and you take the next one as it gets to the spoon.
class Spell extends Mini:
	const MANY := 9
	const JUNK := "QZXJKQVB"
	var n := 0 # how many are out
	var want := "" # all of them, without the gaps
	var ring: Array = [] # what's going around
	var spin := 0.0
	var dip := 0.0
	var idle := 0.0
	var said := ""
	var _j := 0

	func begin() -> void:
		want = String(o.say).replace(" ", "")
		for i in MANY: ring.append(_other())
		_see_to_it()

	func own_way() -> bool: return false
	func auto() -> void: if _at_spoon() >= 0 and ring[_at_spoon()] == _next(): _take()
	func _next() -> String: return want[n] if n < want.length() else ""

	func _other() -> String:
		_j += 1
		return want[(_j * 5) % want.length()] if _j % 3 else JUNK[_j / 3 % JUNK.length()]

	func _ang(i: int) -> float: return wrapf(i * TAU / MANY + spin, -PI, PI) # nought's at the spoon

	## Whichever's in the spoon, or -1.
	func _at_spoon() -> int:
		for i in MANY: if absf(_ang(i)) < Settings.by(0.34, 0.27): return i
		return -1

	## The one that's wanted is always in there somewhere, and it's not far off.
	func _see_to_it() -> void:
		if n >= want.length() or range(MANY).any(func(i: int) -> bool: return ring[i] == _next() and _ang(i) < 0.3): return
		var best := 0
		for i in MANY: if absf(_ang(i) + 2.0) < absf(_ang(best) + 2.0): best = i
		ring[best] = _next()

	func _take() -> void:
		if dip > 0.0 or n >= want.length(): return
		dip = 0.34
		var i := _at_spoon()
		if i < 0:
			said = "That's just soup."
			Sound.play("splash", -20.0, 1.6)
		elif ring[i] == _next():
			n += 1
			said = "" if n < want.length() else "Nobody breathe on it."
			ring[i] = _other()
			Sound.play("pop", -10.0, 0.8 + n * 0.07)
			_see_to_it()
		else:
			said = "That's a Q. Nobody's ever after a Q." if ring[i] == "Q" else "That's %s. Not yet." % _an(ring[i]) if ring[i] in want.substr(n) else "That's %s. Put it back. It's got a family." % _an(ring[i])
			Sound.play("splash", -16.0, 1.3)

	func _an(c: String) -> String: return ("an " if c in "AEFHILMNORSX" else "a ") + c

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		_take()

	func step(dt: float) -> void:
		dip = maxf(0.0, dip - dt)
		if n >= want.length():
			idle += dt * (6.0 if robot else 1.0)
			if idle > 1.8: end(1.0)
		else: spin = wrapf(spin + dt * Settings.by(0.62, 0.85) * (4.0 if robot else 1.0), -PI, PI)
		if robot: dip = 0.0
		_see_to_it()

	## Not words, so nobody minds what they float past.
	func _noodle(at: Vector2, c: String, px: int, col: Color) -> void: draw_string(Kit.title, at - Vector2(Kit.title.get_string_size(c, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, 0), c, HORIZONTAL_ALIGNMENT_LEFT, -1, px, col)

	func _draw() -> void:
		var u := size.y / 800.0
		draw_rect(Rect2(Vector2.ZERO, size), Color("7a2a2a"))
		for i in 24: for j in 14: if (i + j) % 2: draw_rect(Rect2(Vector2(i, j) * size.x / 24.0, Vector2.ONE * size.x / 24.0), Color("8e3a36"))
		var c := Vector2(size.x / 2, size.y * 0.575)
		var r := 262.0 * u
		draw_circle(c + Vector2(0, 14) * u, r * 1.2, Color(0, 0, 0, 0.25), true, -1.0, true)
		draw_circle(c, r * 1.16, Color("f4ead8"), true, -1.0, true)
		draw_arc(c, r * 1.12, 0, TAU, 72, Color("3a7a90"), 7 * u, true)
		draw_circle(c, r, Color("e8dcc4"), true, -1.0, true)
		draw_circle(c, r * 0.96, Color("d8762e"), true, -1.0, true)
		draw_arc(c, r * 0.7, 2.6 + sin(t * 0.4) * 0.2, 4.4 + sin(t * 0.4) * 0.2, 30, Color(1, 0.8, 0.5, 0.25), 20 * u, true)
		for i in 16: # peas, and whatever that is
			var q := c + Vector2.from_angle(i * 2.4 + spin * 0.4) * r * (0.1 + 0.33 * fposmod(i * 0.618, 1.0))
			draw_circle(q, (8 + i % 3 * 3) * u, [Color("7aa84a"), Color("f0a040"), Color("c85a2a")][i % 3], true, -1.0, true)
		# the spoon comes in from your side
		var at := c + Vector2(0, r * 0.76)
		var low := Vector2(0, -7 * u * dip / 0.34)
		draw_line(at + Vector2(0, 40) * u + low, at + Vector2(30, 330) * u + low, Color("a8b0b8"), 20 * u, true)
		draw_set_transform(at + low, 0.0, Vector2(0.86, 1.0))
		draw_circle(Vector2.ZERO, 58 * u, Color("c8d0d8"), true, -1.0, true)
		draw_circle(Vector2.ZERO, 48 * u, Color("e08a40"), true, -1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var here := _at_spoon()
		for i in MANY:
			var a := PI / 2 - _ang(i)
			var q := c + Vector2.from_angle(a) * r * 0.76 + Vector2(0, sin(t * 1.7 + i) * 4 * u)
			var right: bool = ring[i] == _next()
			var px := int((66 if i == here else 54) * u)
			_noodle(q + Vector2(2, px * 0.36 + 3), ring[i], px, Color(0.35, 0.12, 0.05, 0.6))
			_noodle(q + Vector2(0, px * 0.36), ring[i], px, Color("fff6d0") if right else Color("f0d8a0").darkened(0.08))
		# what it says so far
		var words := String(o.say)
		var w := 46.0 * u
		var x := size.x / 2 - words.length() * w / 2
		draw_rect(Rect2(x - 24 * u, 92 * u, words.length() * w + 48 * u, 74 * u), Color(0.06, 0.03, 0.1, 0.86))
		var k := 0
		for ch in words:
			if ch != " ":
				if k < n: middle(Vector2(x + w / 2, 146 * u), ch, int(44 * u), Color("fff6d0"), Kit.title)
				elif k == n: middle(Vector2(x + w / 2, 146 * u), ch, int(44 * u), Color("ffb030"), Kit.title)
				else: middle(Vector2(x + w / 2, 146 * u), ch, int(44 * u), Color("8a7a98"), Kit.title)
				k += 1
			x += w
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 50), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 60), said if said != "" else "%s when the next letter's in the spoon." % Controls.key("use"), 26, UI.TEXT)
