extends Favor
## There's a trombone in the lost and found, and somebody's been polishing it.

const BOX := Vector3(61.5, 0, 14.9)
const HER := Vector3(65.2, 0, 53.9)
const SIGN := Vector3(62.6, 0, 54.2)
const ASK := ["@Pim", "@Doris", "@Lou"]
## Who turns up, where, and what's under them.
const EARS := [["Pim", 66.6, 59.4], ["Lou", 69.0, 57.6], ["Doris", 64.2, 57.6], ["Otis", 68.3, 59.2], ["Mavis", 64.9, 59.2], ["Walt", 69.0, 56.2], ["Mae", 64.2, 56.2]]


func _init() -> void:
	done_ = "Heard the end of the moose"
	steps = [
		{"goal": "See what Otis has got that nobody wants", "at": "@Otis", "do": _asked},
		{"at": ASK, "goals": {"@Pim": "Ask Pim what goes on, on a Wednesday", "@Doris": "Ask Doris what comes in, on a Wednesday", "@Lou": "Ask Lou who's about, on a Wednesday"}, "do": _what},
		{"goal": "Tell Otis who it is. Gently", "at": "@Otis", "do": _who},
		{"goal": "Ask the doctor about the moose", "at": "@Dr. Lindqvist", "do": _doctor},
		{"goal": "Meet the doctor across from the diner. Bring your arms", "at": "@Dr. Lindqvist", "dark": true, "wait": "Meet Dr. Lindqvist in the empty lot, after dark. Bring your arms", "do": _night}]


func opens() -> bool: return G.day > 9
func early() -> bool: return opens()


func dress() -> void:
	if n() == 4 and not waiting():
		add("f_moose", SIGN, 8)
		if not s.fixup.did("fire"): add("h_lantern", Vector3(66.6, 0, 57.2), 0) # there's a fire here, once Walt's built it
	else: add("f_bone", BOX, 14, {"n": 1 if over() else 0}, "f_bone", "A trombone")


func guests(extra: Dictionary) -> void: if n() == 4 and not waiting() and not extra.has("Dr. Lindqvist"): extra["Dr. Lindqvist"] = [HER.x, HER.z, 10]


func _asked(id: String) -> void:
	await g.talk([["Otis", "That's the lost and found. There's a glove in it, and there's a trombone."], ["Otis", "I've got a theory about the glove."], ["You", "Go on."], ["Otis", "...I think it's a glove."]])
	await g.talk([["Otis", "But look at the other one. It was here when I came. Nobody's ever been in for it."], ["You", "It's very shiny."], ["Otis", "THANK you."], "You can both see your faces in it. They're about a yard long.",
		["Otis", "I don't polish. And every Wednesday I turn around, and there it is. You could shave in it."], ["You", "So who polishes a trombone, and won't say it's theirs?"], ["Otis", "It's been keeping me up. I was up ANYWAY."]])
	await g.talk(["There's a tag on it. HANDED IN BY, it says. And then there's a sort of wiggle.", ["Otis", "It's a name, or it's somebody seeing if the pen worked."]])
	got(id)


func _what(id: String) -> void:
	match id:
		"@Pim":
			await g.talk([["Pim", "Wednesday? That's MOOSE night!"], ["You", "There's a moose?"], ["Pim", "Up on the hill. I've run it eleven times. MOOSE HEARD. MOOSE HEARD AGAIN. Nobody's ever SEEN it."]])
			for q: float in [0.891, 1.059, 0.944]:
				Sound.play("mwap", -8.0, q * 1.3)
				await g.wait(0.42)
			await g.talk([["Pim", "Mwap, mwap, mwaaap! Like that! And then it STOPS. Right before the end. Every time. It's the rudest moose I've ever covered."],
				["Pim", "And every Thursday, I get a letter. \"Dear Editor. There is no moose. Please do not look for the moose. Yours, nobody at all.\""], ["Pim", "It's from the MOOSE. It's got to be."]])
		"@Doris": await g.talk([["Doris", "I get a sock in on a Wednesday, dear. Just the one. It's in the basket when I open up."], "She holds it up. There's a ring pressed into it, about as big around as a soup plate.", ["You", "Whose foot's that?"], ["Doris", "Nobody's. I've done every foot in this town. That's been pushed down something, to keep it quiet."],
			"She turns it inside out and gives it a shake. A bit of graph paper falls out. There's a wavy line on it.", ["Doris", "And it's somebody who writes on squares."]])
		_: await g.talk([["Lou", "I've got tracks. Over in the empty lot, across from the diner. The paper says it's a moose."], ["Lou", "Now, a moose has two toes. This one's got a small bow."], ["You", "It could've dressed up."], ["Lou", "It had brought a folding chair."],
			["Lou", "I left it a ticket, for the noise. It was paid by the morning. Exact change. And a pamphlet, on getting enough sleep."]])
	if got(id): g.bark("Graph paper. A small bow. And a pamphlet. ...Oh.")


func _who(id: String) -> void:
	await g.talk([["You", "It writes on squares. It's got bows on its shoes. And it thinks we should all get more sleep."], ["Otis", "..."], ["Otis", "No. She's a doctor of SLEEP. That'd be like a fireman, with a... That'd be like if a lifeguard..."],
		"He looks at the trombone. He doesn't get to the end of that, either.", ["Otis", "It's the loudest thing in the building. And I've got an ICE machine."], ["Otis", "Go easy on her. She'll say that it's for science."]])
	got(id)


func _doctor(id: String) -> void:
	await g.talk([["Dr. Lindqvist", "There is no moose."], ["You", "I didn't say anything."], ["Dr. Lindqvist", "Good. Because there is not one."], ["You", "Lou found your pamphlet."], ["Dr. Lindqvist", "..."], ["Dr. Lindqvist", "The moose may have PICKED IT UP."]])
	await g.talk(["She looks up the street, and down it. She's got a very small smear of brass polish on her chin.", ["Dr. Lindqvist", "I am a doctor of sleep. I say to people, no coffee, no lamps, no noise. And under my own bed, I had THAT."],
		["Dr. Lindqvist", "So I handed it in. Somebody would claim it, and I would be cured. Each Wednesday, I go to see if it has been claimed."], ["You", "And has it?"], ["Dr. Lindqvist", "No. So I take it for a walk."]])
	await g.talk([["You", "Why does it stop, just before the end?"], "She puts one arm out, as far as it'll go. Then she points at a bit of air, about a hand further on.", ["Dr. Lindqvist", "Because the end is THERE. On a trombone, the low ones are a long way off."],
		["Dr. Lindqvist", "My father played it, in the kitchen, when I could not sleep. HE had arms."], ["You", "So how does it go? The end?"], ["Dr. Lindqvist", "I do not know."], ["Dr. Lindqvist", "I was always asleep by then."]])
	await g.talk([["Dr. Lindqvist", "My mother, also. And the dog. I have written to the whole street. There is not one person who was ever awake for it."]])
	var i := await g.ask("You", "It wants a longer arm.", ["I've got arms.", "What if somebody held the other end?", "We could ask the moose."])
	await g.talk([["She gets out a tape measure. She measures you twice, and writes it down.", ["Dr. Lindqvist", "You have been using these for TOWELS?"]],
		[["Dr. Lindqvist", "The other END? It is an instrument. It is not a sofa."], ["Dr. Lindqvist", "...Which end would you like?"]],
		[["Dr. Lindqvist", "There is no m..."], ["Dr. Lindqvist", "...The moose would be very grateful."]]][i] + [["Dr. Lindqvist", "The empty lot, then, when it is dark. Nobody will be there. I shall put up a sign."]])
	got(id)


func _night(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(Vector3(66.6, 0, 57.0), 7.0)
	var p := s.town.p
	for q: Array in EARS: p.drop(q[0])
	p.drop("Dr. Lindqvist")
	var her := p.person("Dr. Lindqvist", HER.x, HER.z, 60, "hold")
	add("f_bone", HER + Vector3(0.95, 1.28, 0.25), 0, {"n": 2})
	g.put_you(HER + Vector3(2.75, 0, 0.3), 270.0)
	g.you.pose = "hold"
	park(Vector3(71.8, 0, 54.6), 270)
	g.cam(Vector3(67.7, 0.2, 59.1), 7.4)
	await g.ui.fade(0.0, 0.4)
	await g.talk([["Dr. Lindqvist", "So. We are alone. There is you, and there is me. You take hold of the far end, and when I look at you, you..."], ["Dr. Lindqvist", "...What is THAT?"]])
	await g.ui.fade(1.0, 0.25)
	for q: Array in EARS:
		add("d_pillowblock", Vector3(q[1], 0.02, q[2] + 0.1), 0, {"n": int(q[1]) % 3, "w": 0.8}, "", "", 0.5)
		p.person(q[0], q[1], q[2], rad_to_deg(atan2(HER.x + 1.0 - q[1], HER.z - q[2])), "sit")
	await g.ui.fade(0.0, 0.25)
	await g.talk([["Mavis", "We heard that there wasn't a moose, dear. We've come to not see it."], ["Dr. Lindqvist", "You should all be in BED."], ["Doris", "We've brought it with us."], "They have. They've each got a pillow. Pim's got a pillow, a pencil and a net.",
		["Dr. Lindqvist", "(to you) If they boo, YOU are the moose."], "She breathes in. There's a great deal of it. You take hold of the other end."])
	g.cam(Vector3(67.6, 0.3, 58.8), 7.4)
	await g.play(Slide.new({}))
	for q: Array in EARS: if p.folk.has(q[0]): p.folk[q[0]].pose = "asleep"
	await g.talk(["It goes down, and it sits there. And then there isn't any more of it. That's how it goes.", "Nobody claps."])
	await g.talk([["Dr. Lindqvist", "They hated it."], ["You", "Doctor."]])
	if her: her.turn(0.0)
	await g.talk(["Doris has got her mouth open. Lou's sitting bolt upright, on duty, snoring. Pim's pencil is still going, all down the page and onto the grass.", ["Dr. Lindqvist", "...ALL of them?"], ["You", "Every one."], "She gets out her clipboard, to put down the number. She doesn't put down the number."])
	await g.talk([["Dr. Lindqvist", "He went right to the end. Each night. And I never once told him that it was good."], ["You", "You were asleep."], ["Dr. Lindqvist", "Yes."], ["Dr. Lindqvist", "..."], ["Dr. Lindqvist", "So he KNEW."]])
	await g.wait(0.9)
	Sound.play("mwap", -17.0, 0.707)
	await g.wait(1.0)
	if her: her.turn(PI)
	g.you.turn(PI)
	await g.talk(["Up on the hill, a long way off in the dark, something goes \"mwaaap\". It's only the last note. It's got it exactly right.", ["You", "Was that..."], ["Dr. Lindqvist", "There is no moose."]])
	await g.ui.fade(1.0, 0.8)
	g.you.pose = "stand"
	g.cam_back()
	g.tip(6.0)
	g.postcard()
	got(id)
	await g.ui.fade(0.0, 0.8)
	g.ui.toast("Moose heard", "Audience asleep.", UI.AMBER)


func news() -> Array:
	if not over() or int(st().get("told", 0)) != 0 and int(st().told) != all.today() or int(st().day) == all.today(): return []
	G.flags.favors[key]["told"] = all.today()
	return ["THE YAWNER. MOOSE HEARD: IT'S GOT AN ENDING. Our reporter was there, and can tell you all about the first half."]


func pressed(id: String) -> bool:
	if id == "f_bone":
		if not over(): await g.talk(["There's a trombone in the lost and found. It's extremely shiny, for something nobody wants."])
		else: await g.talk([["The tag's been filled in. HANDED IN BY: THE MOOSE. CLAIMED BY: THE MOOSE.", "Where's the glove? You look in the box. You look behind it. It's on the trombone. It's holding the far end.", "There's a pamphlet tucked in the bell. TROUBLE SLEEPING? it says. WEDNESDAYS. BRING A PILLOW."][all.today() % 3]])
		return true
	const AFTER := {"Pim": "I was there for the whole thing! I've got nine pages of notes! Eight of them are a line!", "Otis": "I've sat up for nineteen years. I've had coffee you could stand on. And I got as far as the second VERSE.", "Lou": "I've torn up the ticket. You can't fine a moose for that. I slept till the TOURISTS came.", "Dr. Lindqvist": "I now give two prescriptions. The pamphlet, and the moose. Nobody has asked for the pamphlet.", "Doris": "The sock's come in with a note on it, dear. \"Not needed.\""}
	var who := id.trim_prefix("@")
	if not over() or not AFTER.has(who) or who in st().get("said", []) or int(st().day) == all.today(): return false
	G.flags.favors[key].get_or_add("said", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true


## She does the blowing, and you're the arm. Every note's a place, and the last one's further than there's any room for.
class Slide extends Mini:
	const NOTES := [[2, 1.0], [3, 1.26], [1, 1.0], [2, 1.0], [4, 1.0], [1, 1.0], [3, 1.26], [1, 1.0], [2, 1.0], [4, 1.0], [6, 1.0]] # how far out, and which way she's got her lips
	const FAR := 1.34 # where the last one really is
	const COATS := ["ffd84a", "7a9a5a", "b8a0d8", "a8b8c8", "e8a0b0", "6a5648", "e87a6a"]
	var n := 0
	var k := 0.0 # how far out it is, and 1 is as far as an arm goes
	var on := 0.0 # how long it's been sat on
	var shut := 0.0 # how many of them have gone
	var loud := 0.0
	var idle := 0.0
	var _horn: AudioStreamPlayer

	func own_way() -> bool: return false
	func last() -> bool: return n >= NOTES.size() - 1
	func want() -> float: return NOTES[mini(n, NOTES.size() - 1)][0] * FAR / 6.0
	func most() -> float: return FAR if last() else 1.0
	func near() -> bool: return absf(k - want()) < Settings.by(0.085, 0.055)

	func begin() -> void:
		if Sound.quiet: return
		_horn = AudioStreamPlayer.new()
		_horn.stream = load("res://sounds/bone.ogg").duplicate()
		_horn.stream.loop = true
		_horn.volume_db = -60.0
		add_child(_horn)
		_horn.play()

	func auto() -> void: k = want()

	func _input(e: InputEvent) -> void:
		if not ended and _soon <= 0.0 and e is InputEventMouseMotion: k = clampf((e.position.x - from_().x) / arm(), 0.0, most())

	func step(dt: float) -> void:
		var fast := dt * (8.0 if robot else 1.0)
		if n < NOTES.size():
			var stick := Controls.stick()
			k = clampf(k + stick.x * dt * 0.75, 0.0, most())
			on = on + fast if near() else maxf(0.0, on - dt * 0.5)
			loud = move_toward(loud, 1.0 if near() else 0.55, dt * 3.0)
			if on > (0.62 if not last() else 2.2):
				n += 1
				on = 0.0
				if n < NOTES.size(): Sound.play("pop", -20.0, 0.7)
		else:
			loud = move_toward(loud, 0.0, dt * 0.8)
			idle += fast
			if idle > 3.0: end(1.0)
		shut = move_toward(shut, float(n) / NOTES.size() * COATS.size(), dt * 1.4)
		if _horn:
			_horn.pitch_scale = NOTES[mini(n, NOTES.size() - 1)][1] * pow(2.0, -k / FAR * 0.5)
			_horn.volume_db = linear_to_db(maxf(0.0001, loud * loud * 0.5 * Settings.sound * Settings.sound))

	func from_() -> Vector2: return Vector2(size.x * 0.3, size.y * 0.36)
	func arm() -> float: return size.x * 0.44

	func _head(c: Vector2, u: float, i: int) -> void:
		var gone := clampf(shut - i, 0.0, 1.0)
		var lean := gone * (0.42 if i % 2 else -0.42)
		var up := Vector2(sin(lean), -cos(lean))
		draw_circle(c + Vector2(0, 66) * u, 52 * u, Color(COATS[i]).darkened(0.3))
		draw_rect(Rect2(c + Vector2(-52, 66) * u, Vector2(104, 60) * u), Color(COATS[i]).darkened(0.3))
		var h := c + Vector2(0, 30) * u + up * 34 * u
		draw_line(h + Vector2(-46, 26) * u, h + Vector2(46, 26) * u, Color("e8e4f4").darkened(0.15), 30 * u, true)
		draw_circle(h, 35 * u, Color(["8a4a2a", "4a3a30", "d8d0d8", "2a1e18", "f0ece4", "6a5a4a", "c87838"][i]))
		draw_circle(h + Vector2(0, 7) * u, 29 * u, Color(["f0c8a0", "a87048", "e8c0a0", "b07a50", "f0d0b8", "e0b090", "d8a080"][i]).darkened(0.12))
		for side: float in [-1.0, 1.0]:
			var eye := h + Vector2(side * 11, 5) * u
			if gone > 0.6: draw_arc(eye, 6 * u, 0.2, PI - 0.2, 10, Color("241828"), 2.6 * u, true)
			else:
				draw_circle(eye, 6.5 * u, Color("fff8ec"))
				draw_circle(eye + Vector2(0, -2) * u, 3.4 * u, Color("241828"))
				if gone > 0.0 or shut > i - 1.0: draw_line(eye + Vector2(-7, -5 + gone * 5) * u, eye + Vector2(7, -5 + gone * 5) * u, Color("c89878"), 4 * u, true)
		if gone >= 1.0: draw_string(Kit.title, h + Vector2(26, -30 - fmod(t * 14.0 + i * 9.0, 26.0)) * u, "z", HORIZONTAL_ALIGNMENT_LEFT, -1, int(26 * u), Color(1, 1, 1, 0.6))

	func _draw() -> void:
		var u := size.y / 800.0
		draw_rect(Rect2(Vector2.ZERO, size), Color("120e28"))
		for i in 70: draw_circle(Vector2(fposmod(i * 271.3, size.x), fposmod(i * 97.7, size.y * 0.6)), 1.0 + i % 3 * 0.6, Color(1, 0.95, 0.85, 0.25 + 0.2 * sin(t + i)))
		draw_colored_polygon(PackedVector2Array([Vector2(0, size.y * 0.66), Vector2(size.x * 0.3, size.y * 0.58), Vector2(size.x * 0.62, size.y * 0.63), Vector2(size.x, size.y * 0.56), size, Vector2(0, size.y)]), Color("1e1a34"))
		for i in 5: draw_circle(Vector2(size.x / 2, size.y * 1.02), (520.0 - i * 90.0) * u, Color(1.0, 0.6, 0.25, 0.035 * (1.0 - 0.6 * float(n) / NOTES.size())))
		var a := from_()
		var brass := Color("e8b040")
		var out := a.x + 60 * u + k * arm()
		# the bell, and the pipe that goes round behind
		for y: float in [-26.0, 26.0]: draw_line(a + Vector2(-70, y) * u, Vector2(out, a.y + y * u), Color("f4d890"), 11 * u, true)
		draw_arc(Vector2(out, a.y), 26 * u, -PI / 2, PI / 2, 20, brass, 14 * u, true)
		draw_line(a + Vector2(-150, -26) * u, a + Vector2(60, -26) * u, brass, 17 * u, true)
		draw_line(a + Vector2(-130, 26) * u, a + Vector2(60, 26) * u, brass, 17 * u, true)
		draw_line(a + Vector2(-20, -26) * u, a + Vector2(-20, 26) * u, brass, 9 * u, true)
		draw_arc(a + Vector2(-150, -58) * u, 32 * u, PI / 2, PI * 1.5, 24, brass, 17 * u, true)
		draw_line(a + Vector2(-150, -90) * u, a + Vector2(70, -90) * u, brass, 17 * u, true)
		var puff := 1.0 + loud * 0.05 * sin(t * 30.0) if n < NOTES.size() else 1.0
		draw_colored_polygon(PackedVector2Array([a + Vector2(66, -99) * u, a + Vector2(150, -118) * u, a + Vector2(190, -90 - 66 * puff) * u, a + Vector2(190, -90 + 66 * puff) * u, a + Vector2(150, -62) * u, a + Vector2(66, -81) * u]), brass)
		draw_set_transform(a + Vector2(190, -90) * u, 0.0, Vector2(0.24, 1.0))
		draw_circle(Vector2.ZERO, 66 * u * puff, Color("8a5a1a"))
		draw_arc(Vector2.ZERO, 66 * u * puff, 0, TAU, 40, Color("ffe0a0"), 8 * u, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# her
		var h := a + Vector2(-206, 14) * u
		draw_colored_polygon(PackedVector2Array([h + Vector2(-86, 190) * u, h + Vector2(-58, 62) * u, h + Vector2(46, 62) * u, h + Vector2(84, 190) * u]), Color("e8e4dc"))
		draw_line(h + Vector2(-34, -14) * u, h + Vector2(-44, 78) * u, Color("d8d0c0").darkened(0.1), 44 * u, true)
		draw_circle(h + Vector2(-4, -8) * u, 58 * u, Color("d8d0c0"))
		draw_circle(h + Vector2(10, 4) * u, 46 * u, Color("f0c8ac"))
		draw_circle(h + Vector2(38, 14) * u, (12 + 8 * loud) * u, Color("f0b8a0")) # there's a lot of breath in there
		for q: float in [6.0, 34.0]:
			if n >= NOTES.size(): draw_circle(h + Vector2(q, -8) * u, 6 * u, Color("241828"))
			else: draw_arc(h + Vector2(q, -8) * u, 8 * u, 0.2, PI - 0.2, 10, Color("241828"), 3.4 * u, true)
		draw_line(h + Vector2(20, 96) * u, a + Vector2(-20, 6) * u, Color("e8e4dc").darkened(0.1), 28 * u, true)
		draw_circle(a + Vector2(-20, 4) * u, 17 * u, Color("f0c8ac"))
		draw_line(h + Vector2(56, 24) * u, a + Vector2(-126, 26) * u, Color("b8bcc8"), 13 * u, true)
		# where it wants to be
		if n < NOTES.size():
			var x := a.x + 60 * u + want() * arm()
			var c := Color("7be8d8") if near() else Color("ffd070")
			if x < size.x - 30 or not last():
				draw_line(Vector2(x + 26 * u, a.y - 66 * u), Vector2(x + 26 * u, a.y + 66 * u), Color(c, 0.75), 5 * u, true)
			draw_arc(Vector2(minf(x + 26 * u, size.x - 60), a.y + 96 * u), 17 * u, -PI / 2, -PI / 2 + TAU * clampf(on / (0.62 if not last() else 2.2), 0.0, 1.0), 28, c, 8 * u, true)
			draw_arc(Vector2(minf(x + 26 * u, size.x - 60), a.y + 96 * u), 17 * u, 0, TAU, 28, Color(c, 0.3), 3 * u, true)
		# you, on the other end of it
		var hand := Vector2(out + 24 * u, a.y)
		draw_line(hand, hand + Vector2(150, 190) * u, Color("3a9a8a"), 40 * u, true)
		draw_circle(hand, 23 * u, Color("e4b890"))
		for i in 4: draw_line(hand + Vector2(-16, -14 + i * 9) * u, hand + Vector2(6, -15 + i * 9) * u, Color("c89878"), 6 * u, true)
		for i in COATS.size(): _head(Vector2(size.x * (0.5 + (i - 3) * 0.135), size.y * (0.795 + 0.02 * (i % 2))), u, i)
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), "..." if n >= NOTES.size() else "%s: hold it at the line." % Controls.key("move") if n < 2 else "This is as far as she's ever been." if n == NOTES.size() - 2 else "The last one. It's further than that." if last() and k < 0.96 else "Further." if last() and k < 1.16 else "There's more arm than that." if last() and not near() else "There. Hold it there." if last() else "Somebody's yawned." if n < 5 else "Don't stop.", 27, UI.TEXT)
