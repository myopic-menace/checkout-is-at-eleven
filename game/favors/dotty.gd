extends Favor
## Righty's day out.

const STOP := Vector3(9.6, 0, 44.4)


func _init() -> void:
	done_ = "Took Righty to see the sights"
	steps = [
		{"goal": "Hear about the other slipper", "at": "@Dotty", "do": _asked},
		{"at": ["look", "busstop", "globes"], "goals": {"look": "Has Lefty been at the binoculars?", "busstop": "Has Lefty been on a bus?", "globes": "Has Lefty been in the gift shop?"}, "do": _seen},
		{"goal": "If it was mailed, it's in the mailbox", "at": "post", "do": _mail},
		{"goal": "Find Lefty. Think like a slipper", "at": "f_slipper", "do": _found},
		{"goal": "Take them both home to Dotty", "at": "@Dotty", "do": _home}]


func opens() -> bool: return G.did("back_slipper") and G.day > 4 # she's only just got it back


func dress() -> void:
	if n() == 3: add("f_slipper", STOP, 20, {"n": 1}, "f_slipper", "One pink slipper, waiting", 1.4)
	if over(): add("f_slipper", Vector3(19.4, 0, 14.3), 10, {"n": 0}, "f_slipper", "Two pink slippers", 1.1)


func _asked(id: String) -> void:
	await g.talk([["Dotty", "Lefty's gone out again, dear. She does it in every town. I wake up, and there's a wet slipper on the mat, looking innocent."], ["Dotty", "And now Righty's stopped speaking to me. I think she knows something."],
		"She puts a pink slipper in your hands. It's stiff with not saying anything.", ["You", "Where does Lefty go?"], ["Dotty", "I couldn't tell you. I've slept through twenty-nine towns. You take Righty around, and see if she looks guilty."]])
	got(id)


func _seen(id: String) -> void:
	await g.talk({"look": ["The binoculars are tipped down as far as they'll go. They're set for somebody about six inches tall. There's a bit of pink fluff on the button.", "You hold Righty up to them. She looks at the mesas for a whole ten cents. She'd no idea."],
		"busstop": ["The bus stops, and the driver leans out. \"That's not her,\" he says. \"That's the other one.\"", ["You", "You know her?"], "\"Every night. Up to the corner and back. She always buys two tickets.\" He looks at Righty. \"I did wonder who the other one was for.\""],
		"globes": [["Kit", "The slipper? She was in last night. She stood by the postcards till I got the hint."], ["You", "She bought a postcard?"], ["Kit", "She buys one everywhere, by the look of her. She paid in lint. I've framed it."]]}[id])
	if got(id): g.bark("(Righty's gone very quiet. She was quiet before. This is on purpose.)")


func _mail(id: String) -> void:
	Sound.play("paper", -6.0)
	await g.talk(["There's a bundle in there, tied up with a pom-pom. Thirty cards. They've been following somebody from town to town.", "They're all to the same address. You sit Righty up against the mail, so that she can see."])
	await g.play(Cards.new({}))
	await g.talk(["Dotty kicks one slipper off in her sleep. She always has. She's never once kicked off the right one.", ["You", "You've been in bed for thirty towns."]])
	got(id)
	g.bark("(It isn't lint, on Righty's toe. It's a bit damp.)")


func _found(id: String) -> void:
	await g.talk(["Lefty's at the bus stop. She's right on the edge of the curb, watching the road.", "She's got two tickets. You put Righty down next to her. Nobody says anything. They're slippers.", "But they'd been pointing different ways, and when you look again, they aren't."])
	got(id)


func _home(id: String) -> void:
	await g.talk([["Dotty", "Both of them! And look at the state of you two. You've been having fun."], ["Dotty", "Two tickets? In every town? And me fast asleep on top of the only person she wanted to go with."]])
	var i := await g.ask("Dotty", "What's it like, out there? This one?", ["Quiet. Then it isn't. Then it is.", "Everybody's up to something kind.", "You'd like it. You should stay up."])
	await g.talk([["Dotty", ["Oh, that's my favorite sort. That's like a good soup.", "Are they? And there was I, dreaming about duchesses. They never do a thing for anybody.", "Past nine? The very idea. ...How far past?"][i]], ["Dotty", "I'll kick them both off, from now on. And I'll leave the door open a bit."],
		"She falls asleep in the middle of \"bit\". On the mat, two slippers turn around, very slowly, till they're facing out."])
	g.tip(9.0)
	g.postcard()
	got(id, {"like": i})


func pressed(id: String) -> bool:
	if id != "f_slipper" or not over(): return false
	await g.talk([["They're both damp. Dotty hasn't moved.", "They've been out. There's a new card on the mat, and it's to Dotty.", "They're pointing at the diner. They've heard about the pie."][all.today() % 3]])
	return true


## Thirty postcards, and you turn over the first three yourself.
class Cards extends Mini:
	const TOWNS := [["DROWSY FORKS", "There's a fountain.\nI stood in it.\nYou'd have said something."], ["NODDING JUNCTION", "The train doesn't stop here.\nIt slows down, and has a look."], ["YAWNING GAP", "They've got a bench.\nIt's got room for two.\nI only took up the one end."]]
	const MANY := 30
	var n := 0 # which one
	var back := false
	var turn := 1.0 # 0 is edge on
	var rest := 0.0 # going through the others

	func own_way() -> bool: return false
	func auto() -> void: if turn >= 1.0 and rest <= 0.0: _over()

	func _over() -> void:
		if turn < 1.0 or rest > 0.0: return
		Sound.play("paper", -8.0, 1.0 + n * 0.08)
		if back and n == TOWNS.size() - 1:
			rest = 0.01
			return
		if back: n += 1
		back = not back
		turn = 0.0

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		_over()

	func step(dt: float) -> void:
		turn = minf(1.0, turn + dt * 4.0 * (9.0 if robot else 1.0))
		if rest > 0.0:
			var was := int(rest * 11.0)
			rest += dt * (6.0 if robot else 1.0)
			if int(rest * 11.0) != was and rest < 2.5: Sound.play("paper", -18.0, 1.3)
			if rest > 4.4: end(1.0)

	func _front(q: Rect2) -> void:
		var h := q.size.y
		draw_rect(q, Color("fff6e4"))
		var p := q.grow(-h * 0.04)
		var sky: Color = [Color("f0a868"), Color("88c0d8"), Color("6a5aa0")][n]
		for i in 6: draw_rect(Rect2(p.position + Vector2(0, p.size.y * i / 6.0), Vector2(p.size.x, p.size.y / 6.0 + 1)), sky.lerp(Color("ffe8b8"), i / 7.0))
		var low := p.end.y - h * 0.2
		draw_circle(Vector2(p.position.x + p.size.x * 0.86, p.position.y + h * 0.36), h * 0.075, Color("fff4c8"), true, -1.0, true)
		draw_rect(Rect2(p.position.x, low, p.size.x, p.end.y - low), [Color("b8705a"), Color("8aa85a"), Color("7a4a5a")][n])
		var c := Vector2(p.get_center().x, low)
		match n:
			0: # with somebody small in it
				for q2: Array in [[0.3, 0.06, 0.0], [0.17, 0.05, 0.14]]: draw_rect(Rect2(c.x - h * q2[0], c.y - h * (q2[1] + q2[2]), h * q2[0] * 2, h * q2[1]), Color("e8dcc8"))
				draw_rect(Rect2(c.x - h * 0.03, c.y - h * 0.2, h * 0.06, h * 0.16), Color("d0c0a8"))
				for i in 7: draw_arc(c + Vector2((i - 3) * h * 0.035, -h * 0.17), h * (0.04 + absf(i - 3) * 0.022), -PI if i < 3 else -PI * 0.7, -PI * 0.3 if i < 4 else 0.0, 12, Color("e8f8ff"), 3.0, true)
				_slip(c + Vector2(h * 0.2, -h * 0.07), h * 0.055)
			1:
				draw_line(Vector2(p.position.x, c.y), Vector2(p.end.x, c.y), Color("5a4a48"), 5.0)
				for i in 4:
					var at := c + Vector2((i - 1.9) * h * 0.29, -h * 0.13)
					draw_rect(Rect2(at - Vector2(h * 0.13, h * 0.07), Vector2(h * 0.26, h * 0.15)), Color("c84a3a") if i else Color("3a4a5a"))
					draw_rect(Rect2(at - Vector2(h * 0.08, h * 0.04), Vector2(h * 0.16, h * 0.05)), Color("ffe8a0"))
					for side: float in [-1.0, 1.0]: draw_circle(at + Vector2(side * h * 0.08, h * 0.1), h * 0.032, Color("2a2430"), true, -1.0, true)
				_slip(Vector2(p.end.x - h * 0.13, c.y + h * 0.1), h * 0.055)
			_:
				for m: Array in [[-0.42, 0.34, 0.26], [0.36, 0.44, 0.18]]: draw_colored_polygon(PackedVector2Array([c + Vector2(m[0] - m[1] / 2, 0) * h, c + Vector2(m[0] - m[1] * 0.4, -m[2]) * h, c + Vector2(m[0] + m[1] * 0.4, -m[2]) * h, c + Vector2(m[0] + m[1] / 2, 0) * h]), Color("a85a50"))
				var b := c + Vector2(-h * 0.02, h * 0.1)
				for y: float in [0.0, -0.05]: draw_line(b + Vector2(-h * 0.17, y * h), b + Vector2(h * 0.17, y * h), Color("e0b880"), 6.0)
				for side: float in [-1.0, 1.0]: draw_line(b + Vector2(side * h * 0.14, 0), b + Vector2(side * h * 0.14, h * 0.05), Color("8a5a3a"), 5.0)
				_slip(b + Vector2(-h * 0.13, -h * 0.02), h * 0.05)
		if turn < 1.0: return
		var px := int(h * 0.105)
		draw_string(Kit.title, Vector2(p.get_center().x - Kit.title.get_string_size(TOWNS[n][0], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2 + 3, p.position.y + h * 0.17 + 4), TOWNS[n][0], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color("8a3a4a"))
		middle(Vector2(p.get_center().x, p.position.y + h * 0.17), TOWNS[n][0], px, Color("fff8e0"), Kit.title)

	func _slip(at: Vector2, r: float) -> void:
		draw_set_transform(at, 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, r, Color("ff98b8"), true, -1.0, true)
		draw_circle(Vector2(-r * 0.35, 0), r * 0.5, Color("b84a70"), true, -1.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(at + Vector2(r * 0.4, -r * 0.3), r * 0.34, Color("ffffff"), true, -1.0, true)

	func _behind(q: Rect2, words: String) -> void:
		var h := q.size.y
		draw_rect(q, Color("fff6e4"))
		draw_line(Vector2(q.position.x + q.size.x * 0.61, q.position.y + h * 0.08), Vector2(q.position.x + q.size.x * 0.61, q.end.y - h * 0.08), Color("d8c8a8"), 2.0)
		var st := Rect2(q.end.x - h * 0.21, q.position.y + h * 0.06, h * 0.15, h * 0.19)
		draw_rect(st, Color("ff98b8"))
		draw_rect(st.grow(-h * 0.015), Color("c0e0d8"))
		_slip(st.get_center(), h * 0.05)
		for i in 5: draw_circle(q.position + Vector2(h * (0.05 + i * 0.013), h * (0.93 - (i % 3) * 0.014)), h * 0.014, Color("ff98b8", 0.8), true, -1.0, true) # that'll be lint
		if turn < 1.0: return
		var ink := Color("3a3450")
		var px := int(h * 0.062)
		if words != "":
			var l := words.split("\n")
			for i in l.size(): text(q.position + Vector2(h * 0.07, h * (0.17 + i * 0.105)), l[i], px, ink)
		text(q.position + Vector2(h * 0.07, h * 0.72), "WISH YOU WERE HERE.", int(h * 0.074), Color("c84a78"), Kit.bold)
		var to := ["RIGHTY", "THE END OF", "DOTTY'S OTHER LEG"]
		for i in 3: text(Vector2(q.position.x + q.size.x * 0.64, q.position.y + h * (0.5 + i * 0.1)), to[i], int(h * 0.052), ink, Kit.bold)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("8a8078"))
		for i in 7: draw_line(Vector2(size.x * (i / 6.0), 0), Vector2(size.x * (i / 6.0 - 0.12), size.y), Color("7a7068"), 4.0)
		var h := minf(size.y * 0.58, size.x * 0.4)
		var full := Vector2(h * 1.55, h)
		var c := Vector2(size.x / 2, size.y * 0.52)
		var gone := mini(int(rest * 11.0), MANY - TOWNS.size())
		for i in range(5, 0, -1): if i * 5 < MANY - n - gone + 4: draw_rect(Rect2(c - full / 2 + Vector2(i * 5, i * 5), full), Color("f0e4cc").darkened(0.06 * (i % 2 + 1)))
		if rest > 0.0:
			_behind(Rect2(c - full / 2, full), "")
			for i in 3: # on their way over
				var k := fposmod(rest * 3.6 + i / 3.0, 1.0)
				if rest < 2.5: draw_colored_polygon(PackedVector2Array([c + Vector2(-full.x / 2, -full.y / 2), c + Vector2(full.x / 2, -full.y / 2), c + Vector2(full.x * (0.5 + 0.1 * sin(k * PI)), full.y * (0.5 - k)), c + Vector2(-full.x * (0.5 + 0.1 * sin(k * PI)), full.y * (0.5 - k))]), Color("fff6e4").darkened(0.12 * k))
		else:
			var w := full.x * absf(cos((1.0 - turn) * PI / 2.0))
			var q := Rect2(c.x - w / 2, c.y - full.y / 2, w, full.y)
			if turn < 0.98: draw_rect(q, Color("fff6e4").darkened(0.1 * (1.0 - turn)))
			elif back: _behind(q, TOWNS[n][1])
			else: _front(q)
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 50), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 60), "And another twenty-seven." if rest > 0.0 else "%s to turn it over." % Controls.key("use") if not back else "%s for the next one." % Controls.key("use") if n < TOWNS.size() - 1 else "%s for the rest of them." % Controls.key("use"), 26, UI.TEXT)
