extends Favor
## A bag of chips that's changed its mind.

const AT := Vector3(65.75, 0, 12.0) # by the wall in the laundry
const FRONT := Vector3(67.3, 0, 11.9)
const CROWD := {"Burt": [67.2, 10.6, 300], "Walt": [68.3, 10.9, 280], "Leon": [68.5, 13.3, 240], "Kit": [67.5, 13.7, 230]}


func _init() -> void:
	done_ = "Got the chips out"
	steps = [
		{"goal": "See what Burt's staring at", "at": "@Burt", "do": _stuck},
		{"at": ["@Walt", "@Leon", "@Kit"], "goals": {"@Walt": "Ask Walt how you rock a vending machine", "@Leon": "Ask Leon how you rock a vending machine", "@Kit": "Ask Kit how you rock a vending machine"}, "do": _knack},
		{"goal": "Get the chips out", "at": "f_machine", "do": _out}]


func opens() -> bool: return G.day > 3


func guests(extra: Dictionary) -> void:
	if n() == 2 and not waiting(): bring(extra, CROWD)


func early() -> bool: return opens()
func dress() -> void:
	stand("vending", AT, 90, {}, "f_machine", "The snack machine")
	s.town.p.things["f_machine"].merge({"use": true, "look": "It takes quarters. It gives them some thought."}, true)
	_hang() # and there's always another one


func _hang() -> void: add("j_chips", AT + Vector3(0.48, 1.16, 0.18), 90)


func _stuck(id: String) -> void:
	await g.talk([["Burt", "A7. In the snack machine, in the laundry. I can't be in the same room as it."], ["You", "What did it do?"], ["Burt", "There's a bag in the window. It's hanging by one corner. It's been hanging there all week, LOOKING at people."],
		["Burt", "I paid for that. Thursday. It came forward, it got as far as the glass, and it changed its mind."], ["Burt", "I've written to the company. The company's a mailbox in Delaware. So I've written to DELAWARE."]])
	var i := await g.ask("Burt", "And don't say \"push it.\" It weighs what I weigh, and it's got a better grip.", ["I'll push it.", "Buy another one.", "Ask it nicely."])
	await g.talk([["Burt", ["There's a knack to it. Three people in this town know it. None of them will tell ME.", "I did. It's right behind the first one. They're holding on to each other.", "I've been asking it nicely since THURSDAY. That isn't a snack. That's a government department."][i]],
		["Burt", "Walt knows a bit. Leon knows a bit. That kid in the gift shop knows a bit. YOU ask them. They like you. I've seen it happen."]])
	got(id)


func _knack(id: String) -> void:
	match id:
		"@Walt": await g.talk([["Walt", "You don't HIT it. People hit it. You lean on it, as if it's had bad news."], ["Walt", "Give it a push when it's going away from you. When it's coming back, leave it be. That's machines, and it's most people."],
			["You", "Thanks, Walt."], ["Walt", "It's my bag, mind. I put a quarter in on Wednesday."]])
		"@Leon": await g.talk([["Leon", "It's... all rhythm. In. Out. In."], ["Leon", "You go... when IT goes. Little pushes. Never a big one."], ["You", "Have you done it before?"], ["Leon", "Every night... in my head. That's my bag. Tuesday. It's... for the carbs."]])
		_: await g.talk([["Kit", "Everybody gets it nearly out, and then they WANT it. It can tell. It goes right back in."], ["You", "So what do you do?"], ["Kit", "Right at the end? Nothing. Look at something else. Act like you don't even like chips."],
			["You", "Does that work?"], ["Kit", "It's how I got this job. Anyway, it's mine. I've been not wanting it since Monday."]])
	if got(id): g.bark("(Monday, Tuesday, Wednesday, Thursday. That's four people, and one bag.)")


func _out(id: String) -> void:
	room_for(FRONT, 1.0, CROWD.keys())
	g.put_you(FRONT, 270.0)
	park(Vector3(69.6, 0, 15.4), 90)
	g.cam(FRONT + Vector3(0.1, 0, 0.5), 7.0)
	await g.talk([["Burt", "What are THEY doing here?"], ["Kit", "Nothing. I don't even like chips."], ["Walt", "I'm only here for the machine."], ["Leon", "I'm... running. On the spot."]])
	await g.play(Rock.new({}))
	_put[-1][1].visible = false # it's in the tray
	Sound.play("thud", -8.0, 1.5)
	await g.wait(0.4)
	await g.talk(["It lands in the tray. It makes a very small noise, for something that's taken a week.", "Nobody says whose it is. Everybody's just breathing in a certain way.", ["You", "..."], ["You", "There's five of us."], "You open it. It's mostly air. There are six chips in it."])
	Sound.play("munch", -6.0)
	await g.talk(["Everybody has one. Nobody talks. They're a bit stale. They're the best chips anybody's ever had.", ["Burt", "...Well, I'm still writing to Delaware."]])
	var i := await g.ask("You", "That leaves one.", ["Burt can have it.", "The machine's earned it.", "Break it in five."])
	match i:
		0: await g.talk([["Burt", "ME?"], "Burt holds it up to the light, and wraps it in a napkin, and puts it in a top pocket, and pats the pocket.", ["Burt", "That's evidence."]])
		1: await g.talk(["You post it back in through the slot. There's a hum. It's a different hum from the usual one.", ["Walt", "Nobody's ever given it anything BACK."]])
		_: await g.talk(["You break it in five. It breaks in four.", "You say you weren't hungry. Nobody meets your eye."])
	Sound.play("whir", -8.0)
	await g.wait(0.7)
	Sound.play("clunk", -10.0, 1.3)
	_put[-1][1].visible = true
	await g.talk(["Behind the glass, something turns. The next bag comes forward. It gets as far as the window, and stops, and hangs there by one corner.", ["Leon", "Whose... is that?"], "Nobody says anything. Four people start feeling in their pockets for a quarter."])
	g.tip(3.0)
	g.postcard()
	got(id, {"last": i})
	g.cam_back()


func pressed(id: String) -> bool:
	if id != "f_machine": return false
	await g.talk(["There's a bag of chips in A7, hanging by one corner." if n() < 2 or over() else "It's hanging by one corner. It's not going to be easy.", "You've got a quarter. You put it away again. That's how it starts." if over() else "There's a dent in the side about as high as Burt."])
	return true


## You push it when it's going, and leave it alone when it's coming. And then comes the hard part, which is nothing.
class Rock extends Mini:
	const W := 3.4 # how fast it goes over and back
	const SLIPS := ["It's slipped! It's holding on lower down.", "It's slipped again. It's thinking about its choices.", "It's hanging by one crumb. NOW LEAVE IT ALONE."]
	const CALM := ["Whistle something.", "What an interesting wall.", "You don't even LIKE chips.", "Is that a bird?"]
	var a := 0.0 # how far over
	var v := 0.0
	var slips := 0
	var said := ""
	var push := 0.0
	var pushed := false # this time over
	var good := 0.0
	var ignoring := 0.0 # how long you've not been wanting it
	var fell := 0.0

	func auto() -> void: end(1.0)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or fell > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		push = 0.25
		if slips >= 3:
			ignoring = 0.0
			v += 0.25 * W
			said = "It saw you! It's gotten a better grip. Look at something else."
			Sound.play("squeak", -14.0, 0.7)
			return
		var far := sqrt(a * a + v * v / W / W)
		var with := v > -0.05 or far < 0.06 # the first one's always right
		if with and pushed: return # once a swing. It isn't a doorbell
		good = 0.3 if with else 0.0
		if not with:
			a *= 0.6
			v *= 0.6
		elif far < 0.06: v = 0.3 * W
		else:
			var k := (far + 0.3 * Settings.by(1.3, 1.12)) / far
			a *= k
			v *= k
		pushed = with
		if with: said = ["There it goes.", "That's it.", "Over she goes."][int(t * 3.0) % 3]
		else: said = "It was coming BACK. You've stopped it."
		Sound.play("thud" if with else "bonk", -14.0, 0.8 if with else 1.2)

	func step(dt: float) -> void:
		push = maxf(0.0, push - dt)
		good = maxf(0.0, good - dt)
		if fell > 0.0:
			fell += dt
			if fell > 1.2: end(1.0)
			return
		if v < 0.0: pushed = false
		v += (-W * W * a - (0.14 if slips < 3 else 0.9) * v) * dt
		a += v * dt
		var far := sqrt(a * a + v * v / W / W)
		if slips < 3 and far > 1.0 and v < 0.0:
			slips += 1
			a *= 0.35
			v *= 0.35
			said = SLIPS[slips - 1]
			Sound.play("clunk", -8.0, 0.9 + slips * 0.1)
		elif slips >= 3:
			var was := ignoring
			ignoring += dt
			if int(ignoring) != int(was) and int(ignoring) in [1, 2, 3]: said = CALM[(int(ignoring) - 1 + int(t)) % CALM.size()]
			if ignoring > 3.9:
				fell = 0.01
				said = "..."
				Sound.play("rustle", -4.0)

	func _draw() -> void:
		frame("A7", "%s: push, when it's leaning away from you." % Controls.key("use") if slips < 3 else "Don't want it.")
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(r, Color("e8c890"))
		for i in 7: draw_line(r.position + Vector2(0, 50 + i * 52), r.position + Vector2(876, 50 + i * 52), Color("d8b478"), 3)
		draw_rect(Rect2(r.position + Vector2(0, 366), Vector2(876, 70)), Color("b8a8a0"))
		var foot := Vector2(r.position.x + 540, r.position.y + 376)
		Small3.shade(self, foot + Vector2(0, 8), 150, 12)
		# it leans on whichever corner's down
		var over := clampf(a, -1.2, 1.2) * 0.17
		var pivot := foot + Vector2(100 if over > 0.0 else -100, 0)
		draw_set_transform(pivot, over)
		var o_ := foot - pivot
		var box := Rect2(o_ + Vector2(-100, -310), Vector2(200, 310))
		draw_rect(box, Color("a8342e"))
		draw_rect(box, Color("7a201c"), false, 4)
		draw_rect(Rect2(box.position + Vector2(12, 14), Vector2(176, 30)), Color("ffe0a0"))
		draw_string(Kit.bold, box.position + Vector2(12, 38), "SNACKS", HORIZONTAL_ALIGNMENT_CENTER, 176, 24, Color("a8342e"))
		var glass := Rect2(box.position + Vector2(14, 54), Vector2(134, 190))
		draw_rect(glass, Color("24384a"))
		for i in 9:
			if i == 6: continue
			draw_rect(Rect2(glass.position + Vector2(12 + (i % 3) * 41, 14 + (i / 3) * 60), Vector2(28, 36)), Color.from_hsv(fmod(i * 0.29, 1.0), 0.45, 0.5))
		draw_rect(Rect2(box.position + Vector2(158, 84), Vector2(30, 62)), Color("2a2a30"))
		draw_rect(Rect2(box.position + Vector2(24, 258), Vector2(124, 32)), Color("1a1416"))
		var hang := glass.position + Vector2(36, 104 + slips * 9)
		var swing := 0.5 - over * 2.6 + sin(t * 5.0) * 0.04 + slips * 0.2
		if fell > 0.0:
			var k := minf(1.0, fell * 2.4)
			hang = hang.lerp(box.position + Vector2(76, 262), k * k)
			swing = lerpf(swing, 1.57, k)
		for q: Array in [[Rect2(-4, 0, 44, 58), "f0c030"], [Rect2(-4, 0, 44, 9), "d84a3a"], [Rect2(-4, 49, 44, 9), "d84a3a"], [Rect2(8, 20, 20, 16), "fff0b0"]]:
			var c := PackedVector2Array()
			for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: c.append(hang + (q[0].position + q[0].size * k).rotated(swing))
			draw_colored_polygon(c, Color(q[1]))
		draw_rect(glass, Color(0.8, 0.95, 1.0, 0.10))
		draw_set_transform(Vector2.ZERO)
		# you
		var at := Vector2(foot.x - 176, foot.y + 22)
		if slips < 3 or push > 0.0:
			Small3.you(self, at, 0.0, 0.05 + push * 0.5, Vector2(52 + push * 60, -104))
		else: Small3.you(self, at, 0.0, -0.04, Vector2(26, -60 + sin(t * 3.0) * 3.0))
		# everybody who isn't waiting for it
		for i in 4:
			var h := Vector2(r.position.x + 56 + i * 62, r.end.y - 76 - [0, 8, 3, 10][i] - (absf(sin(t * 6.0)) * 8.0 if i == 2 else 0.0))
			draw_circle(h + Vector2(0, 40), 30, [Color("6a7a5a"), Color("4a6a9a"), Color("e8604a"), Color("7a4a9a")][i])
			draw_circle(h, 21, [Color("e4b494"), Color("c89070"), Color("8a5a3e"), Color("d8a884")][i])
			draw_arc(h, 20, PI, TAU, 12, [Color("d8d4cc"), Color("8a8480"), Color("241a18"), Color("3a8a7a")][i], 9)
		draw_rect(Rect2(r.position, Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.position.y + 31), said if said != "" else "A gentle push gets it going.", 23, UI.TEXT)
		# which way it's going
		if slips < 3:
			var c := Vector2(foot.x + 190, foot.y - 190)
			draw_circle(c, 46, Color(0, 0, 0, 0.55))
			var way := v > 0.05
			draw_circle(c, 40, Color("3aa87a") if way or absf(v) < 0.06 else Color("6a3a40"))
			var d := 1.0 if way or absf(v) < 0.06 else -1.0
			draw_colored_polygon(PackedVector2Array([c + Vector2(24 * d, 0), c + Vector2(-10 * d, -20), c + Vector2(-10 * d, 20)]), Color.WHITE)
			for i in 3: draw_circle(c + Vector2(-28 + i * 28, 70), 9, UI.AMBER if i < slips else Color(0, 0, 0, 0.4))
