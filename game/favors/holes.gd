extends Favor
## Somebody's left a spade out, with a label on it. You know how it is with labels.

const AT := [Vector3(24.6, 0, 50.4), Vector3(86.8, 0, 22.8), Vector3(56.6, 0, 55.4)]
const TEE := Vector3(28.4, 0, 51.6)


func _init() -> void:
	done_ = "Dug some holes for somebody who couldn't"
	steps = [
		{"goal": "See who's left a spade out", "at": "f_dig0", "do": _dig},
		{"goal": "Dig where the map says, on the lawn by the clinic", "at": "f_dig1", "do": _dig},
		{"goal": "Dig where the second map says, behind the boarded-up cabins", "at": "f_dig2", "do": _dig},
		{"goal": "See Lou about the holes", "at": "@Lou", "do": _ticket},
		{"goal": "Meet Lou by the first hole", "at": "@Lou", "later": true, "wait": "Lou's making the holes safe. It'll take her all night, she says. She was smiling", "do": _round}]


func opens() -> bool: return s.past("lou")
func early() -> bool: return opens()


func guests(extra: Dictionary) -> void:
	if n() == 4 and not waiting(): bring(extra, {"Lou": [TEE.x + 1.2, TEE.z - 0.6, 250]})


func dress() -> void:
	for i in 3:
		if n() > i: add("d_golfhole" if n() > 4 or n() == 4 and not waiting() else "j_hole", AT[i], 25, {"n": i + 1}, "", "", 0.32 if n() > 4 or n() == 4 and not waiting() else 1.0)
		elif n() == i: add("j_spade" if i == 0 else "j_x", AT[i], 25, {}, "f_dig%d" % i, "A spade" if i == 0 else "An X, in chalk", 1.5 if i == 0 else 1.0)
	if n() > 4 or n() == 4 and not waiting(): add("j_tee", TEE, 30, {}, "f_tee", "The first tee")


func _dig(id: String) -> void:
	var i := int(id.right(1))
	await g.talk([["There's a spade, standing up in the grass, all by itself. There's a label tied to the handle.", "\"TRY IT.\"", ["You", "..."], "You look around. There's nobody. There's nobody in the way that there's nobody when there's somebody."],
		["There's an X, in chalk, on the grass. Under it, in very small letters: \"NOT HERE EXACTLY. ABOUT.\""],
		["Another X. \"LAST ONE. WATCH OUT FOR THE ROOTS. YOU'RE DOING VERY WELL.\"", ["You", "Who's SAYING that?"]]][i])
	await g.play(Dig.new({"n": i}))
	Sound.play("clunk", -8.0)
	await g.talk([["It's a coffee can. It comes out as if it was glad to. It leaves a very round, very neat hole.", "There's a map in it, drawn on the back of a parking ticket. There's an X on the lawn by the clinic. \"BRING THE SPADE.\""],
		["A coffee can, the same size. There's another parking ticket in it, with another map. This one goes behind the boarded-up cabins.", "\"NICE EDGES,\" it says. \"THE FIRST ONE WAS A BIT SHALLOW.\"", ["You", "It's been CHECKED?"]],
		["The can's empty, except for a pencil. It's a very short pencil. You've only ever seen them that short in one kind of place, and you can't think what kind.", "There's a parking ticket under it. It's not a map. It's a parking ticket. It's for you.", "\"THREE HOLES, ON PROTECTED GRASS. SEE THE RANGER. (SORRY.)\""]][i])
	got(id)


func _ticket(id: String) -> void:
	await g.talk([["Lou", "Three holes. In a protected lawn. I'm going to have to write that up."], "She gets her pad out. It's the same pad. She's got a very short pencil behind one ear.", ["Lou", "Did you act alone?"]])
	var i := await g.ask("You", "What do you say to that?", ["\"There were maps.\"", "\"That's your handwriting.\"", "\"How deep's a golf hole?\""])
	await g.talk([["Lou", ["Maps. Huh. Were they good maps? Clear? Was the little tree all right?", "Lots of people have got handwriting.", "Four inches. ...I've heard. Four and a quarter across. I've heard."][i]], ["You", "Lou."], ["Lou", "..."],
		["Lou", "I keep having that dream. With the course. And I look at all that grass, and nobody's DOING anything with it."], ["You", "So why didn't you dig them?"], ["Lou", "I'm the RANGER. It's a park. I'd have to arrest me. I've thought it through. I'd come quietly, but I'd never trust me again."],
		["Lou", "But if a member of the PUBLIC went and dug three holes. By themselves. Then somebody's got to make them safe. You'd want something in them. So folks could see. Something tall."], ["You", "Like a flag."], ["Lou", "I hadn't thought of a flag. That's a good idea. That's YOUR idea. I'll put that in the report."]])
	got(id)


func _round(id: String) -> void:
	await g.talk([["Lou", "Morning. I've made them safe."], "There's a flag in it. There are flags in all of them. There's a small sign, two clubs, and a bucket of balls.", ["Lou", "I've got to check they're safe with a ball. I can't go first. I'm on duty till one of us has been."]])
	var m := Putt.new({})
	await g.play(m)
	_note(m)
	var k: int = m.total
	await g.talk([["Lou", "%s. That's the course record." % ("%d" % k if k > 0 else "Well")], ["You", "Nobody else has played it."], ["Lou", "That's how you get one."], "She puts a ball down. She takes her hat off, and gives it to you to hold. She looks at the flag for a long time. She swings.", "It's the best noise you've ever heard."])
	Sound.play("whoosh", -4.0)
	await g.talk(["You both watch it go. It goes over the road. It goes over the motel. It gets very small, and it doesn't come down.", ["You", "..."], ["You", "FORE?"], ["Lou", "Five or six, I'd say."], "She writes out a ticket, and tears it off, and tucks it in her own hatband.", ["You", "What's that for?"], ["Lou", "Littering."], ["Lou", "I'll fight it. I know the ranger."]])
	g.tip(8.0)
	g.postcard()
	got(id)


## Kept, if it's the best yet.
func _note(m: Putt) -> void:
	if m.total <= 0: return
	var was := int(st().get("best", 0))
	if was == 0 or m.total < was:
		G.flags.get_or_add("favors", {}).get_or_add(key, {})["best"] = m.total
		G.save()


func pressed(id: String) -> bool:
	if id == "f_dig0" and opens() and n() == 0:
		await g.talk(["There's a spade, standing up in the grass. The label says \"TRY IT\". You've got enough on, just now. It'll wait. It's a spade."])
		return true
	if id != "f_tee" or not over(): return false
	var was := int(st().get("best", 0))
	var i := await g.ask("You", "Three holes, all over town. %s" % ("The record's %d, and it's yours." % was if was > 0 else "Nobody's got the record."), ["Play a round.", "Not now."])
	if i != 0: return true
	var m := Putt.new({})
	await g.play(m)
	if m.total <= 0: return true
	_note(m)
	await g.talk(["%d. %s" % [m.total, "That's a new record. There's a cheer from the ranger's corner. It's quite a small one, and it's trying to sound official." if was == 0 or m.total < was else "The record's still %d. The flag flaps at you. It isn't being rude. It's a flag." % was]])
	return true


func news() -> Array:
	if not over() or all._since(int(st().get("day", 0))) != 1: return []
	return ["THE YAWNER. Hats off, please, the ranger's putting.", "BALL FROM NOWHERE LANDS IN KANSAS. Man there says thank you, he'd been one short.", "FOUND: one golf course. Nobody's sure how it got there. The ranger's looking into it, with a club."]


## Somewhere under the grass there's a can. You dig, and the ground tells you how you're getting on.
class Dig extends Mini:
	const W := 9
	const H := 4
	const SAYS := [["That's it. That's a CAN."], ["Boiling. The spade's humming.", "You can smell coffee."], ["Warm. A worm nods.", "Warm. It's a good sort of dirt."], ["Cool. There's a button. It isn't yours.", "Cool. You've found some more dirt.", "Cool. A bottle top. It says TRY AGAIN."], ["Cold. A worm looks at you.", "Cold. You've found a very old sandwich. You put it back.", "Cold. There's a root, and it was here first."]]
	var at := Vector2i(4, 2)
	var can := Vector2i.ZERO
	var dug := {}
	var said := ""
	var found := 0.0
	var swing := 0.0
	var worms := {} # which ones had somebody in
	var lawn: Array[Array] = [] # what's growing: [what, where, how big, which way it leans]

	func begin() -> void:
		_grow()
		while can == Vector2i.ZERO or (can - at).length() < 2.5: can = Vector2i(randi() % W, randi() % H)

	## Nobody's mowed it. It's a different bit of ground each time, and none of it's a clue.
	func _grow() -> void:
		var by := RandomNumberGenerator.new()
		by.seed = 40 + int(o.get("n", 0))
		for q: Array in [["dark", 11], ["light", 10], ["bare", 7], ["stone", 13], ["tuft", 120], ["daisy", 12], ["leaf", 7]]:
			for i in int(q[1]): lawn.append([q[0], Vector2(by.randf_range(12, 864), by.randf_range(62, 424)), by.randf_range(0.7, 1.4), by.randf_range(-1.0, 1.0)])

	func auto() -> void: end(1.0)
	func best_yet() -> float: return maxf(0.4, 1.0 - maxi(0, dug.size() - 5) * 0.06)
	func _far(c: Vector2i) -> int:
		var d := maxi(absi(c.x - can.x), absi(c.y - can.y))
		return [0, 1, 2, 3, 3, 4, 4, 4, 4, 4][d]

	func _cell(c: Vector2i) -> Rect2: return Rect2(area.position + Vector2(56 + c.x * 86, 128 + c.y * 82), Vector2(82, 78))

	func _spade() -> void:
		if found > 0.0 or dug.has(at): return
		var k := _far(at)
		dug[at] = k
		swing = 0.25
		said = SAYS[k][dug.size() % SAYS[k].size()]
		if "worm" in said: worms[at] = true
		Sound.play("rustle" if k > 0 else "clunk", -8.0, 0.8 + (4 - k) * 0.12)
		if k == 0: found = 0.01

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or found > 0.0: return
		for i in 4:
			if e.is_action_pressed("g_" + Small.WAYS[i][0]):
				get_viewport().set_input_as_handled()
				var d: Vector2 = Small.WAYS[i][1]
				at = Vector2i(clampi(at.x + int(d.x), 0, W - 1), clampi(at.y + int(d.y), 0, H - 1))
				Sound.play("tick", -16.0)
				return
		if e is InputEventMouse:
			for x in W: for y in H: if _cell(Vector2i(x, y)).has_point(e.position): at = Vector2i(x, y)
			if not (e is InputEventMouseButton): return
		if pressed(e):
			get_viewport().set_input_as_handled()
			_spade()

	func step(dt: float) -> void:
		swing = maxf(0.0, swing - dt)
		if found <= 0.0: return
		found += dt
		if found > 1.3: end(best_yet())

	func _draw() -> void:
		frame("Dig", "%s: where.  %s: dig" % [Controls.key("move"), Controls.key("use")])
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(r, Color("7a8a3c"))
		for q: Array in lawn: _growing(q[0], r.position + q[1], q[2], q[3])
		_worm(r.position + Vector2(fposmod(t * 7.0 + 240.0, 836.0) + 20.0, 398), 1.0) # on its way somewhere
		for c: Vector2i in dug: _hole(c)
		var on := _cell(at)
		draw_rect(on.grow(-3), Color(1, 1, 1, 0.14))
		draw_rect(on.grow(-3), UI.TEAL, false, 4)
		var hand := on.get_center() + Vector2(14, -18 + swing * 60.0 + sin(t * 3.0) * 2.0)
		draw_line(hand, hand + Vector2(30, -58), Color("a8743c"), 8)
		draw_line(hand + Vector2(19, -62), hand + Vector2(41, -52), Color("8a5a2c"), 8)
		draw_colored_polygon(PackedVector2Array([hand + Vector2(-9, -8), hand + Vector2(12, 3), hand + Vector2(-2, 27), hand + Vector2(-17, 20)]), Color("b8c0cc"))
		draw_rect(Rect2(r.position, Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.position.y + 31), said if said != "" else ["Well, it did say to try it.", "It's here somewhere. About.", "Last one. Mind the roots."][int(o.get("n", 0))], 23, UI.TEXT)

	func _blob(at_: Vector2, wide: float, tall: float, lean: float, c: Color) -> void:
		var l := PackedVector2Array()
		for i in 18:
			var a := i * TAU / 18.0
			l.append(at_ + Vector2(cos(a) * wide, sin(a) * tall) * (1.0 + sin(a * 3.0 + lean * 5.0) * 0.12 + sin(a * 5.0 + lean * 9.0) * 0.07))
		draw_colored_polygon(l, c)

	func _growing(what: String, p: Vector2, big: float, lean: float) -> void:
		match what:
			"dark": _blob(p.clamp(area.position + Vector2(110, 156), area.position + Vector2(770, 450)), 96 * big * 0.75, 44 * big * 0.75, lean, Color("6e7f35"))
			"light": _blob(p.clamp(area.position + Vector2(110, 156), area.position + Vector2(770, 450)), 74 * big * 0.75, 34 * big * 0.75, lean, Color("879647"))
			"bare":
				p = p.clamp(area.position + Vector2(70, 145), area.position + Vector2(810, 465))
				_blob(p, 40 * big, 19 * big, lean, Color("8a7440"))
				_blob(p + Vector2(2, 2), 30 * big, 13 * big, lean, Color("8c6a42"))
				for i in 5: draw_circle(p + Vector2(sin(i * 2.4 + lean) * 24, cos(i * 1.9) * 8) * big, 2.2, Color("6a4a2a"))
			"stone":
				draw_circle(p + Vector2(1, 3), 6 * big, Color(0.1, 0.12, 0.02, 0.3))
				_blob(p, 7 * big, 5 * big, lean, Color("a8a294"))
			"tuft":
				for i in 4: draw_line(p + Vector2(i * 4 - 6, 0), p + Vector2(i * 6 - 9 + lean * 5 + sin(t * 1.3 + p.x * 0.02) * 1.6, -(9 + (i * 5) % 7) * big), Color("5c7030") if i % 2 == 0 else Color("a2b056"), 2.5)
			"daisy":
				draw_line(p, p + Vector2(lean * 3, -11), Color("5c7030"), 2)
				for i in 6: draw_circle(p + Vector2(lean * 3, -12) + Vector2.from_angle(i * TAU / 6.0) * 4.2, 2.6, Color("fbf6ea"))
				draw_circle(p + Vector2(lean * 3, -12), 2.6, Color("ffc83a"))
			_: _blob(p, 8 * big, 4 * big, lean, Color("c8803a"))

	func _worm(p: Vector2, s: float) -> void:
		var l := PackedVector2Array()
		for i in 9: l.append(p + Vector2((i - 4) * 3.4 * (1.0 + sin(t * 2.2) * 0.12), sin(i * 0.9 - t * 3.0) * 3.0) * s)
		draw_polyline(l, Color("8a4a4a"), 8 * s)
		draw_polyline(l, Color("e8a09a"), 5.5 * s)
		draw_circle(l[8], 3.4 * s, Color("e8a09a"))
		draw_circle(l[8] + Vector2(1, -1) * s, 1.1 * s, Color("241828"))

	## The hole, what came out of it, and how warm it was at the bottom.
	func _hole(c: Vector2i) -> void:
		var m := _cell(c).get_center() + Vector2(-4, 4)
		var lean := sin(c.x * 3.1 + c.y * 1.7)
		_blob(m + Vector2(21, -19), 22, 15, lean, Color("5e3c20"))
		_blob(m + Vector2(20, -22), 17, 10, lean + 1.0, Color("7c5230"))
		for i in 7: draw_circle(m + Vector2(cos(i * 0.9 + lean) * (33 + i % 3 * 3), sin(i * 0.9 + lean) * 28), 2.0 + i % 3, Color("7c5230"))
		_blob(m, 31, 25, lean, Color("6a4426"))
		_blob(m + Vector2(0, 3), 26, 20, lean, Color("38220f"))
		_blob(m + Vector2(0, 7), 21, 14, lean, Color("29180a"))
		for i in 5: draw_line(m + Vector2(-24 + i * 11, -20 + absf(i - 2) * 3), m + Vector2(-25 + i * 11 + lean * 3, -29 + absf(i - 2) * 3), Color("a2b056"), 2.5) # the grass along the top of it
		if dug[c] == 0:
			var q := m + Vector2(-15, -14 - found * 14)
			draw_rect(Rect2(q, Vector2(30, 32)), Color("c83a3a"))
			draw_rect(Rect2(q + Vector2(0, 14), Vector2(30, 8)), Color("fff4e0"))
			draw_rect(Rect2(q, Vector2(30, 7)), Color("d8d8e0"))
			_blob(m + Vector2(0, 20), 25, 8, lean, Color("5e3c20"))
			return
		draw_circle(m + Vector2(0, 5), 11, [Color.WHITE, Color("ff7a3a"), Color("ffc04a"), Color("7ab8d8"), Color("4a78c8")][dug[c]])
		if worms.has(c): _worm(m + Vector2(-2, -15), 1.0)


## Three holes, all over town. Which way, and how hard.
class Putt extends Mini:
	## tee, cup, what's in the way [Rect2, color, what it says], and something that goes back and forth [from, to, seconds, what]
	const HOLES := [
		{"name": "One: the west end", "tee": Vector2(80, 300), "cup": Vector2(780, 110), "in": [[Rect2(300, 150, 40, 230), "2f5a34"], [Rect2(560, 0, 40, 220), "2f5a34"]], "goes": [Vector2(450, 60), Vector2(450, 330), 9.0, "tortoise"]},
		{"name": "Two: along the edge", "tee": Vector2(80, 90), "cup": Vector2(770, 90), "in": [[Rect2(390, 0, 90, 170), "e8e8f0"]], "gap": 268.0, "goes": [Vector2(620, 40), Vector2(620, 240), 4.0, "beetle"]},
		{"name": "Three: behind the cabins", "tee": Vector2(80, 190), "cup": Vector2(790, 190), "in": [[Rect2(230, 0, 60, 150), "8a7a68"], [Rect2(230, 230, 60, 150), "8a7a68"], [Rect2(480, 90, 60, 200), "8a7a68"], [Rect2(690, 130, 26, 120), "6a4a30"]], "goes": [Vector2(390, 60), Vector2(390, 320), 3.4, "goose"]}]
	const MOST := 8
	var n := 0
	var ball := Vector2.ZERO
	var v := Vector2.ZERO
	var from := Vector2.ZERO # where it was hit from
	var way := 0.0
	var holding := false
	var k := 0.0
	var held := 0.0
	var hits := 0
	var card: Array = []
	var total := 0
	var said := ""
	var wait := 0.0
	var sunk := false

	func begin() -> void: _tee()
	func auto() -> void:
		total = 9
		end(1.0)
	func best_yet() -> float: return 1.0

	func _tee() -> void:
		ball = HOLES[n].tee
		from = ball
		v = Vector2.ZERO
		way = (Vector2(HOLES[n].cup) - ball).angle()
		hits = 0
		sunk = false

	func _field() -> Rect2: return Rect2(area.position + Vector2(10, 112), Vector2(860, 380))
	func _mover() -> Vector2:
		var q: Array = HOLES[n].goes
		return Vector2(q[0]).lerp(q[1], 0.5 - 0.5 * cos(t * TAU / float(q[2])))

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or wait > 0.0 or v != Vector2.ZERO: return
		if e is InputEventMouseMotion:
			if not holding: way = (e.position - _field().position - ball).angle()
			return
		if pressed(e) and not holding:
			holding = true
			held = 0.0
		elif holding and (e.is_action_released("g_use") or e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			holding = false
			_hit()
		else: return
		get_viewport().set_input_as_handled()

	func _hit() -> void:
		hits += 1
		from = ball
		v = Vector2.from_angle(way) * lerpf(90.0, 760.0, k)
		said = ""
		Sound.play("tick", -2.0, 0.7 + k * 0.4)

	func _done(words: String) -> void:
		card.append(hits)
		said = words
		wait = 1.7

	func step(dt: float) -> void:
		if ended: return
		if wait > 0.0:
			wait -= dt
			if wait > 0.0: return
			if n == HOLES.size() - 1:
				total = card.reduce(func(a: int, b: int) -> int: return a + b, 0)
				end(clampf(1.0 - (total - 6) * 0.05, 0.3, 1.0), 0.1)
				return
			n += 1
			said = ""
			_tee()
			return
		if v == Vector2.ZERO:
			var x := Controls.stick().x
			if absf(x) > 0.15: way += x * dt * (1.5 if not holding else 0.5)
			if holding:
				held += dt
				k = 0.5 - 0.5 * cos(held * 2.2 * Settings.by(0.7, 0.85))
			return
		for i in 4: _roll(dt / 4)

	func _roll(dt: float) -> void:
		if v == Vector2.ZERO: return
		var speed := v.length()
		var cup: Vector2 = HOLES[n].cup
		var off := cup - ball
		if off.length() < 34.0: v += off.normalized() * 260.0 * dt # it leans in a bit, near the hole
		if off.length() < 15.0 and speed < 360.0 * Settings.by(1.4, 1.15):
			sunk = true
			ball = cup
			v = Vector2.ZERO
			Sound.play("pop", -4.0, 0.7)
			_done(["", "A HOLE IN ONE. You look around for somebody to tell.", "Two. That's very tidy.", "Three. That'll do nicely.", "Four. The scenic route."][hits] if hits < 5 else "%d. You got to know the place." % hits)
			return
		ball += v * dt
		v = v.normalized() * maxf(0.0, speed - 250.0 * dt)
		if HOLES[n].has("gap") and ball.y > HOLES[n].gap: # over it goes
			ball = from
			v = Vector2.ZERO
			said = "Over the edge. ...And then it comes back up. Somebody's thrown it back."
			Sound.play("whistle", -12.0, 0.8)
			_last()
			return
		var f := _field().size
		if ball.x < 9.0 or ball.x > f.x - 9.0:
			v.x = -v.x * 0.7
			ball.x = clampf(ball.x, 9.0, f.x - 9.0)
			_tok()
		if ball.y < 9.0 or ball.y > f.y - 9.0:
			v.y = -v.y * 0.7
			ball.y = clampf(ball.y, 9.0, f.y - 9.0)
			_tok()
		for q: Array in HOLES[n].in:
			var w: Rect2 = q[0].grow(9.0)
			if not w.has_point(ball): continue
			var d := [ball.x - w.position.x, w.end.x - ball.x, ball.y - w.position.y, w.end.y - ball.y]
			var least: int = d.find(d.min())
			if least < 2:
				ball.x = w.position.x if least == 0 else w.end.x
				v.x = absf(v.x) * 0.7 * (-1.0 if least == 0 else 1.0)
			else:
				ball.y = w.position.y if least == 2 else w.end.y
				v.y = absf(v.y) * 0.7 * (-1.0 if least == 2 else 1.0)
			_tok()
		var m := ball - _mover()
		if m.length() < 33.0:
			var out := m.normalized() if m.length() > 0.1 else Vector2.LEFT
			ball = _mover() + out * 33.5
			v = v.bounce(out) * 0.8 if v.dot(out) < 0.0 else v
			if v.length() < 60.0: v = out * 60.0
			said = {"tortoise": "It's gone in. The tortoise, not the ball.", "beetle": "The beetle's seen it. The beetle's fine.", "goose": "HONK."}[HOLES[n].goes[3]]
			_tok()
		if v.length() < 6.0:
			v = Vector2.ZERO
			_last()

	func _tok() -> void: Sound.play("clunk", -18.0, 1.6)

	## You're only allowed so many. Then you pick it up, and nobody says anything.
	func _last() -> void: if hits >= MOST and not sunk: _done("%d. You pick it up, and put it in, and whistle." % MOST)

	func _draw() -> void:
		frame(HOLES[n].name, "%s: aim.  Hold %s, and let go to hit it" % [Controls.key("move"), Controls.key("use")])
		var top := area.position + Vector2(2, 62)
		var f := _field()
		draw_rect(Rect2(top, Vector2(876, 436)), Color("4a5a2c"))
		draw_rect(f, Color("7a9a44"))
		for i in 9: if i % 2 == 0: draw_rect(Rect2(f.position + Vector2(i * 95.6, 0), Vector2(95.6, f.size.y)), Color("84a54c"))
		if HOLES[n].has("gap"):
			var y: float = f.position.y + HOLES[n].gap
			draw_rect(Rect2(f.position.x, y, f.size.x, f.end.y - y), Color("1c1430"))
			draw_rect(Rect2(f.position.x, y, f.size.x, 16), Color("c8643a"))
			for i in 7: draw_circle(Vector2(f.position.x + 60 + i * 124, y + 72 + sin(t * 0.7 + i) * 8), 26, Color(0.8, 0.8, 1.0, 0.06))
		for q: Array in HOLES[n].in:
			var w := Rect2(f.position + q[0].position, q[0].size)
			draw_rect(Rect2(w.position + Vector2(5, 7), w.size), Color(0, 0, 0, 0.25))
			if q[1] == "2f5a34": # a hedge
				draw_rect(w, Color(q[1]))
				for i in int(w.size.y / 26): draw_circle(w.position + Vector2(w.size.x / 2, 13 + i * 26), w.size.x * 0.56, Color("3a6a3e") if i % 2 else Color("35633a"))
			else:
				draw_rect(w, Color(q[1]))
				draw_rect(w, Color(q[1]).darkened(0.3), false, 4)
				for i in int(w.size.y / 30): draw_line(w.position + Vector2(4, 24 + i * 30), w.position + Vector2(w.size.x - 4, 24 + i * 30), Color(q[1]).darkened(0.2), 2)
		var cup: Vector2 = f.position + HOLES[n].cup
		draw_circle(cup, 14, Color("16200e"))
		draw_arc(cup, 14, 0, TAU, 24, Color("dfe8c8"), 2)
		_who(f.position + _mover())
		var b := f.position + ball
		if v == Vector2.ZERO and wait <= 0.0 and not ended:
			var d := Vector2.from_angle(way)
			for i in 9: draw_circle(b + d * (26 + i * 17), 3.5, Color(1, 1, 1, 0.8 - i * 0.075))
			draw_line(b - d * (14 + k * 26 if holding else 14), b - d * (74 + k * 26 if holding else 74), Color("c0c4d0"), 5)
			if holding:
				bar(b + Vector2(-50, 28 if b.y < f.end.y - 60 else -44), 100, k, UI.AMBER.lerp(UI.PINK, k))
		draw_circle(b + Vector2(2, 4), 8, Color(0, 0, 0, 0.3))
		draw_circle(b, 8.5, Color.WHITE)
		draw_line(cup, cup + Vector2(0, -64), Color.WHITE, 4)
		draw_colored_polygon(PackedVector2Array([cup + Vector2(2, -64), cup + Vector2(40, -53 + sin(t * 4.0) * 3), cup + Vector2(2, -41)]), Color("e83a3a"))
		draw_rect(Rect2(top, Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(top.x + 438, top.y + 31), said if said != "" else ["A tortoise has right of way.", "Mind the drop.", "There's a goose. There's always a goose."][n], 23, UI.TEXT)
		text(Vector2(top.x + 20, top.y + 31), "Hits: %d" % hits, 22, UI.AMBER, Kit.bold)

	func _who(p: Vector2) -> void:
		var up := sin(t * TAU / float(HOLES[n].goes[2])) < 0.0
		var y := -1.0 if up else 1.0
		draw_circle(p + Vector2(3, 6), 25, Color(0, 0, 0, 0.22))
		match HOLES[n].goes[3]:
			"tortoise":
				for x: float in [-1.0, 1.0]: for z: float in [-1.0, 1.0]: draw_circle(p + Vector2(x * 20, z * 15 + sin(t * 3 + x * z) * 3), 7, Color("a8b868"))
				draw_circle(p + Vector2(0, 26 * y), 9, Color("a8b868"))
				draw_circle(p, 23, Color("8a6438"))
				for i in 6: draw_circle(p + Vector2.from_angle(i * TAU / 6) * 13, 5.5, Color("b88a50"))
			"beetle":
				for i in 3: draw_line(p + Vector2(-25, -12 + i * 12 + sin(t * 14 + i) * 3), p + Vector2(25, -12 + i * 12 - sin(t * 14 + i) * 3), Color("1a1a24"), 3)
				draw_circle(p + Vector2(0, 16 * y), 10, Color("1a1a24"))
				draw_circle(p, 18, Color("2a6a8a"))
				draw_line(p + Vector2(0, -17), p + Vector2(0, 17), Color("1a1a24"), 3)
			_:
				draw_circle(p, 22, Color("f0ece0"))
				draw_circle(p + Vector2(0, -14 * y), 13, Color("e0dccc"))
				draw_line(p + Vector2(0, 14 * y), p + Vector2(sin(t * 6) * 4, 32 * y), Color("f0ece0"), 11, true)
				draw_circle(p + Vector2(sin(t * 6) * 4, 34 * y), 8, Color("f0ece0"))
				draw_circle(p + Vector2(sin(t * 6) * 4, 43 * y), 5, Color("f09a3a"))
