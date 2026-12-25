extends Favor
## There's a parcel for whoever's in charge. Nobody is.

const CONE := Vector3(74.4, 0, 39.4)
const LINE := {"Burt": [58.0, 14.7, 180], "Leon": [59.1, 15.0, 190], "Imani": [60.2, 15.4, 200]}


func _init() -> void:
	done_ = "Found somebody to be in charge"
	steps = [
		{"goal": "See what's been delivered to the gift shop", "at": "@Kit", "do": _parcel},
		{"goal": "Ask Maureen if she's in charge", "at": "@Maureen", "do": _maureen},
		{"goal": "Ask Bev if she's in charge", "at": "@Bev", "do": _bev},
		{"goal": "Ask Lou if she's in charge", "at": "@Lou", "do": _lou},
		{"goal": "Ask Dr. Lindqvist if she's in charge", "at": "@Dr. Lindqvist", "do": _doctor},
		{"goal": "Take the parcel back to the gift shop", "at": "@Kit", "do": _open},
		{"at": ["@Gil", "@Walt", "@Mae"], "later": true, "wait": "You're in charge, apparently. It'll have gotten around by tomorrow", "goals": {"@Gil": "Settle something for Gil", "@Walt": "Settle something for Walt", "@Mae": "Settle something for Mae"}, "do": _ruling},
		{"goal": "See what the line's for, in the lobby", "at": "@Nell", "later": true, "wait": "Everybody's heard that you decide things now. Enjoy the evening", "do": _line},
		{"goal": "Leave the hat with somebody responsible", "at": "f_cone", "do": _hand_over},
		{"goal": "See how the new boss is doing", "at": "f_cone", "later": true, "wait": "Somebody else is in charge now. Give them a day to settle in", "do": _report}]


func opens() -> bool: return G.day > 4


func guests(extra: Dictionary) -> void:
	if n() == 7 and not waiting(): bring(extra, LINE)
	if n() == 9 and not waiting(): bring(extra, {"Kit": [75.8, 38.4, 260], "Walt": [73.0, 38.5, 100], "June": [75.4, 40.6, 215]})


func dress() -> void:
	if n() >= 8: add("j_cone", CONE, 20, {"n": 1 if n() == 8 else 0 if over() and all.today() % 4 == 3 else 1, "hat": n() > 8}, "f_cone", "A traffic cone" if n() == 8 else "The boss")
	if n() == 9 and not waiting():
		for i in 5: add("j_cone", CONE + Vector3(-1.0 - i * 1.15, 0, 0.9 + (i % 2) * 0.7), i * 50, {})


func _parcel(id: String) -> void:
	await g.talk([["Kit", "This came. It isn't for me. I read the label twice, and then I hid behind the counter."], "It's a square parcel, done up with a lot of string. The label says: TO WHOEVER'S IN CHARGE.", ["You", "Of the shop?"], ["Kit", "It doesn't say. That's what's scary about it."]])
	var i := await g.ask("Kit", "Somebody's got to sign for it. I can't. I'm barely in charge of my hair.", ["Who is in charge?", "I'll find them.", "Isn't it Maureen?"])
	await g.talk([["Kit", ["I always thought there was a guy.", "Cool. Take it with you. It's been looking at me.", "She's got the keys. That's not the same thing. I've got keys. They're to a bike I don't have."][i]], ["Kit", "Try Maureen. She owns some of it."]])
	got(id)


func _maureen(id: String) -> void:
	await g.talk([["Maureen", "In charge? No, love. I own the place. That's a different thing. That's just bills."], ["You", "Then who tells everybody what to do?"], ["Maureen", "Bev. Last week she told me to sit down, and I hadn't even come in yet."]])
	got(id)


func _bev(id: String) -> void:
	await g.talk([["Bev", "Me? I'm in charge of eggs, hon. If it isn't an egg, I'm only giving my opinion."], ["You", "You told Maureen to sit down."], ["Bev", "She looked like she needed telling. Go and see Lou. She's got a badge. You don't get a badge for nothing."]])
	got(id)


func _lou(id: String) -> void:
	await g.talk([["Lou", "It's a badge for trees. I can tell a tree what to do. They're good about it. They mostly do what they were doing."], ["Lou", "And one lake. I've got it written down here. I've never found the lake."], ["You", "So who's in charge of the people?"],
		["Lou", "The doctor's got a clipboard. I'd do anything somebody with a clipboard said."]])
	got(id)


func _doctor(id: String) -> void:
	await g.talk([["Dr. Lindqvist", "I do not decide things. I watch other people decide things, and I write down how long it took."], ["You", "How long have I been taking?"], ["Dr. Lindqvist", "Four people and one parcel. It is above average."],
		["Dr. Lindqvist", "Have you asked the young person in the gift shop? They have a cash register. In my experience, that is where it stops."], "You look at the parcel. You've carried it all the way around town, and now you're carrying it back."])
	got(id)


func _open(id: String) -> void:
	await g.talk([["You", "It's you. You're in charge."], ["Kit", "I'm not. Who said?"], ["You", "The doctor. And Lou said the doctor, and Bev said Lou, and Maureen said Bev."], ["Kit", "And I said Maureen."], "You both look at the parcel.", ["Kit", "...Who's been going around telling everybody where to go?"], ["You", "Me."],
		["Kit", "Who did they all do it for?"], ["You", "Oh, no."], ["Kit", "Sign here."]])
	Sound.play("rustle", -6.0)
	await g.talk(["There's a hat in it. It's a very good hat. There's gold braid around it, and more gold braid on that. There's a note: \"SORRY THIS IS LATE. WE DIDN'T KNOW WHO TO SEND IT TO.\"", "You put it on, to see.", ["Kit", "Whoa."], ["Kit", "Do I... go on break now? Or do I not?"], ["You", "Do you want to?"], ["Kit", "I want to be told."], ["You", "Go on break."], "It's horrible, how nice it feels."])
	got(id)
	g.bark("(You put the hat on the cart. The cart looks very important.)")


func _ruling(id: String) -> void:
	var i := 0
	match id:
		"@Gil":
			await g.talk([["Gil", "Boss! You're just who I need! Reggie says a hot dog's a sandwich! I say it's a hot dog! There's eight dollars on it!"]])
			i = await g.ask("Gil", "What's the ruling?", ["It's a sandwich.", "It's a hot dog.", "It's a very small boat."])
			await g.talk([["Gil", ["A sandwich! Then what's a sandwich? I've got a sign that says SANDWICHES! It's got to be twice as big now!", "HA! It's what it says it is! That's the kind of leadership I voted for! I didn't vote!", "...It is. It's got a little captain in it. I can't eat it now!"][i]]])
		"@Walt":
			await g.talk([["Walt", "Two of us aren't speaking. It's about paper. In the little rooms. Whether it hangs down the front of the roll, or down the back."]])
			i = await g.ask("Walt", "Thirty years I've been changing it over. Then somebody changes it back.", ["Down the front.", "Down the back.", "Who changes it back?"])
			await g.talk([["Walt", ["The front. Good. I'll tell him.", "The back. Right. ...I'll tell him.", "That's just it. I do. I do it one way on a Monday, and by Thursday I think, who did that?"][i]], ["You", "Who's the other one?"], ["Walt", "Me. In the evenings."]])
		_:
			await g.talk([["Mae", "Is soup a drink? Bev's put it under Drinks. I've put it under Food. We've been crossing each other out since Tuesday."]])
			i = await g.ask("Mae", "You say. I'll do the menu in pen.", ["It's a drink.", "It's food.", "It depends on the spoon."])
			await g.talk([["Mae", ["Then I've been drinking on the job for nineteen years.", "Then I'd like to know why it spills.", "I thought it might be the spoon. I've been watching it."][i]], "She writes it on the menu, in pen, and has you sign it. She draws a very small gold hat next to your name."])
	if got(id, {id.substr(1): i}): g.bark("(That's three things settled. It was easy. It's a bit worrying how easy it was.)")


func _line(id: String) -> void:
	await g.ui.fade(1.0, 0.25)
	room_for(Vector3(56.6, 0, 14.4), 1.0, ["Nell", "Burt", "Leon", "Imani"])
	g.put_you(Vector3(56.8, 0, 14.6), 80.0)
	park(Vector3(54.4, 0, 16.6), 90)
	g.cam(Vector3(58.0, 0, 14.8), 7.0)
	await g.ui.fade(0.0, 0.25)
	await g.talk([["Nell", "There you are, sugar. There's a line. It goes out of the door, and around, and in at the other door."], ["You", "What do they all want?"], ["Nell", "Permission."], ["You", "What for?"], ["Nell", "Everything. Nobody's had breakfast. They didn't know if it was allowed."],
		["Leon", "Can I... stop running?"], ["Burt", "I was here first. I want to complain. Is that all right? I've never had to ask before."], "Nell gives you two rubber stamps, and a stool."])
	await g.play(Stamp.new({"soup": int(st().get("Mae", 0)), "roll": int(st().get("Walt", 0))}))
	await g.talk(["The last one's in your handwriting. You don't remember filling it in.", ["Nell", "Well, it's been approved, sugar. It's official."], ["You", "Then who's in charge?"], ["Nell", "Somebody who won't let it go to their head."], "You look out of the window. There's a traffic cone, across the way, by the road. It's standing very straight. Nobody's ever argued with it."])
	got(id)
	g.cam_back()


func _hand_over(id: String) -> void:
	g.cam(CONE + Vector3(0.2, 0, 0.3), 7.5 * Settings.near)
	await g.talk(["It's a traffic cone. It's been here as long as anybody can remember. It's never raised its voice.", ["You", "It's mostly standing around, and people asking you things. You'd be good at it."], "It doesn't say no."])
	clean()
	add("j_cone", CONE, 20, {"n": 1, "hat": true}, "f_cone", "The boss")
	Sound.play("ding", -8.0)
	await g.talk(["You put the hat on it. It fits. It fits a lot better than it fit you.", "A car comes along the road. It slows right down, and goes around, and the driver nods."])
	got(id)
	g.cam_back()


func _report(id: String) -> void:
	await g.ui.fade(1.0, 0.25)
	room_for(CONE, 1.3, ["Kit", "Walt", "June"])
	g.put_you(CONE + Vector3(-0.4, 0, 1.6), 170.0)
	park(CONE + Vector3(-4.6, 0, -1.2), 90)
	g.cam(CONE + Vector3(0.2, 0, 0.7), 7.5)
	await g.ui.fade(0.0, 0.25)
	await g.talk([["Walt", "Best boss we've had. Doesn't hang over you. I asked it about the roll, and it let me think."], ["June", "Firm. Fair. Orange. Five stars."], ["You", "What's it done?"], ["Kit", "It gave everybody the day off. I asked if I could have it, and it didn't say no. So we all asked."],
		["Kit", "Then it closed the road."], ["You", "Why?"], "Everybody turns around and looks at you.", ["Kit", "It's a CONE."], "There are five more of them today, all along the middle. Nobody put them there. They've got the look of people who've just been hired.",
		["June", "I've got a meeting with it after this."], ["Walt", "What about?"], ["June", "I didn't like to ask."]])
	g.tip(10.0)
	g.postcard()
	got(id)
	g.cam_back()


func pressed(id: String) -> bool:
	if id != "f_cone" or n() < 9: return false
	await g.talk([["You ask the boss if it's going well. It gives you time to find your own answer.", "It's in a meeting. You can tell by the way it isn't saying anything.", "There's a line. It's only one pigeon, but it's been there a while.", "The hat's on a bit of an angle today. It's Friday, somewhere."][all.today() % 4]])
	return true


func news() -> Array:
	if n() == 7 and waiting() == false: return ["THE YAWNER. By permission.", "NEW BOSS SETTLES IT: %s. Mae's done the menu in pen." % ["SOUP IS A DRINK", "SOUP IS FOOD", "IT'S THE SPOON"][int(st().get("Mae", 0))], "Readers are asked not to do anything until they've asked."]
	if over() and all._since(int(st().get("day", 0))) == 1: return ["THE YAWNER. Approved.", "BOSS SAYS NOTHING. \"It's how it says it,\" says Walt. The road's open again. Nobody saw it decide.", "JOBS: one cone, to start at once. Must be able to stand."]
	return []


## A line of people, a yes and a no. They don't stop coming till you've dealt with the last one.
class Stamp extends Mini:
	const ALL := [["Leon", "Can I stop running?", "He's sat down. He looks shorter.", "He's gone around again. He's thrilled."],
		["Burt", "I'd like to complain. Is that all right?", "He's got his list out. It unfolds.", "Now he's got two complaints."],
		["Doris", "May the odd socks marry?", "There's going to be cake, dear.", "They've eloped. They're behind the dryer."],
		["Pim", "Can I print something that isn't true?", "\"BOSS IS NINE FEET TALL.\" Out by noon.", "The paper's blank today. It's very honest."],
		["Bev", "Is it all right if I burn the toast?", "It was burned already, hon.", "She's holding it over your head till you change your mind."],
		["Imani", "Can I laugh at this?", "HA!", "She's trying not to. It's making her hum."],
		["Gil", "Can I sell the air? In jars?", "Two dollars! It's got that lobby smell!", "He's selling the jars. The air's free."],
		["Aldo", "The pool wants to know if it can go home.", "It's gone down a bit. It's packing.", "It's sulking. There's a wave."],
		["Dotty", "Can I be excused, dear?", "She's gone. She's left her slippers in line.", "She's staying. She's glad you said."],
		["Reggie", "Might one borrow one's own teeth?", "One's obliged.", "\"Ath you with,\" he says."],
		["Lou", "The trees are asking about leaves.", "Down they come.", "They're holding them. It's a strain."],
		["Nell", "Shall I let some more in, sugar?", "Oh, good. There's a bus.", "They're coming in at the window."]]
	var n := 0
	var left := 0.0
	var said := ""
	var down := 0.0 # the stamp
	var yes := true
	var next := 0.0
	var own := 0 # how many times you've turned yourself down

	func begin() -> void: left = _long()
	func auto() -> void: end(1.0)
	func _long() -> float: return lerpf(9.0, 4.2, float(n) / ALL.size()) * Settings.by(1.5, 1.15)
	func mine() -> bool: return n >= ALL.size()

	func _stamp(to: bool) -> void:
		if next > 0.0 or ended: return
		yes = to
		down = 0.3
		Sound.play("stamp", -4.0, 1.0 if to else 0.8)
		if mine():
			if to:
				said = "Approved. You feel lighter. About one hat lighter."
				next = 9.0
				end(1.0, 2.2)
				return
			own += 1
			said = ["You've turned yourself down. You take it badly.", "No again. You'd like to speak to whoever's in charge.", "No. You're being very unreasonable, both of you."][mini(own - 1, 2)]
			next = 1.8
			return
		said = ALL[n][2 if to else 3]
		next = lerpf(1.9, 1.35, float(n) / ALL.size())

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0: return
		var to := 0
		if e.is_action_pressed("g_left"): to = -1
		elif e.is_action_pressed("g_right"): to = 1
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: to = -1 if e.position.x < size.x / 2 else 1
		else: return
		get_viewport().set_input_as_handled()
		_stamp(to > 0)

	func step(dt: float) -> void:
		down = maxf(0.0, down - dt)
		if ended: return
		if next > 0.0:
			next -= dt
			if next <= 0.0 and not mine():
				n += 1
				left = _long()
				Sound.play("paper", -12.0, 1.1)
			return
		if mine(): return # take as long as you like
		left -= dt
		if left <= 0.0:
			said = "It's approved itself. That's how most laws happen."
			next = 1.5
			yes = true
			down = 0.0

	func _draw() -> void:
		frame("In charge", "%s: left for no, right for yes." % Controls.key("move"))
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(r, Color("2f6a64"))
		draw_rect(Rect2(r.position + Vector2(0, 236), Vector2(876, 200)), Color("7a4a2c"))
		for i in 5: draw_line(r.position + Vector2(0, 262 + i * 40), r.position + Vector2(876, 262 + i * 40), Color("6a3e24"), 3)
		# the ones still waiting
		var many := maxi(0, ALL.size() - n - 1)
		for i in many:
			var look := Cast.look(ALL[n + 1 + i][0])
			var h := Vector2(r.end.x - 60 - (i % 7) * 66, r.position.y + 156 - (i / 7) * 34 + sin(t * 2.0 + i) * 3.0)
			draw_circle(h + Vector2(0, 66), 38, Color(str(look.get("top", look.get("coat", "888888")))))
			draw_circle(h, 23, Color(str(look.get("skin", "e4b494"))))
			draw_arc(h, 21, PI, TAU, 12, Color(str(look.get("hair", "5a4030"))), 11)
		draw_rect(Rect2(r.position + Vector2(0, 224), Vector2(876, 14)), Color("8a5a38"))
		# what they want
		var paper := Rect2(r.position + Vector2(218, 126), Vector2(440, 250))
		var slide := clampf(1.0 - (_long() - left) * 5.0, 0.0, 1.0) if not mine() and next <= 0.0 else 0.0
		paper.position.y -= slide * 40
		draw_rect(Rect2(paper.position + Vector2(6, 8), paper.size), Color(0, 0, 0, 0.3))
		draw_rect(paper, Color("fff8e4"))
		draw_rect(Rect2(paper.position, Vector2(440, 40)), Color("d8c8a0") if not mine() else Color("f0b8c8"))
		middle(paper.position + Vector2(220, 29), "From: " + ("You" if mine() else str(ALL[n][0])), 24, Color("4a2c1c"), Kit.bold)
		para(Kit.ui, paper.position + Vector2(24, 92), "Can I stop now?" if mine() else str(ALL[n][1]), HORIZONTAL_ALIGNMENT_CENTER, 392, 30, 3, Color("2a1c14"))
		if next > 0.0 or ended:
			draw_set_transform(paper.position + Vector2(306, 196), -0.2, Vector2.ONE * (1.0 + down * 1.4))
			var c := Color("2a9a5a") if yes else Color("c83a3a")
			draw_rect(Rect2(-86, -30, 172, 56), c, false, 5)
			draw_string(Kit.bold, Vector2(-86, 12), "YES" if yes else "NO", HORIZONTAL_ALIGNMENT_CENTER, 172, 40, c)
			draw_set_transform(Vector2.ZERO)
		elif not mine(): bar(paper.position + Vector2(20, 222), 400, left / _long(), UI.AMBER)
		# the stamps
		for i in 2:
			var c := [Color("c83a3a"), Color("2a9a5a")][i] as Color
			var hit: float = down * 60.0 if (i == 1) == yes else 0.0
			var at := r.position + Vector2(112 if i == 0 else 764, 312 + hit)
			draw_rect(Rect2(at + Vector2(-46, 22), Vector2(92, 26)), c)
			draw_rect(Rect2(at + Vector2(-13, -30), Vector2(26, 54)), Color("c89a60"))
			draw_circle(at + Vector2(0, -36), 25, Color("d8aa70"))
			middle(at + Vector2(0, 84), ["NO", "YES"][i], 30, UI.TEXT, Kit.bold)
		draw_rect(Rect2(r.position, Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.position.y + 31), said if next > 0.0 or ended else "%d left. Nell says there might be more." % many if many > 0 else "Take your time with this one." if mine() else "That's the last of them. Is it?", 23, UI.TEXT)
