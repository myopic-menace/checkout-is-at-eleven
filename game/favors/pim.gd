extends Favor
## One of everything.

const VICTIMS := ["@Bev", "@Walt", "@Dr. Lindqvist"]
const BAIT := [["muffin", "Two muffins."], ["rubber duck", "Two rubber ducks."], ["candle", "Two candles."]]
const WALL := Vector3(39.95, 0, 13.62) # as near as you can get to being between 10 and 12
const POST := Vector3(44.6, 0, 15.2)
const AFTER := {"Bev": "Nobody's sent the salt back, hon. Where I come from, that's a review.", "Walt": "My hands are cold. It's a good sort of cold. It's the sort where you know where your gloves are.",
	"Dr. Lindqvist": "I have six needles here. This morning there were eight lines on the paper. I have not told anybody. I am telling you because you are staff."}


func _init() -> void:
	done_ = "Found out who took one of everything"
	steps = [
		{"goal": "Hear about Pim's case", "at": "@Pim", "do": _hired},
		{"at": VICTIMS, "goals": {"@Bev": "Ask Bev what's missing", "@Walt": "Ask Walt what's missing", "@Dr. Lindqvist": "Ask Dr. Lindqvist what's missing"}, "do": _asked},
		{"goal": "Tell Pim what they said", "at": "@Pim", "do": _suspects},
		{"goal": "Catch a thief with Pim", "at": "@Pim", "dark": true, "wait": "Meet Pim by the vending machine, after dark. Bring a face that's awake", "do": _stakeout},
		{"at": VICTIMS, "later": true, "wait": "Sleep on it. Then own up to Bev, Walt and Dr. Lindqvist", "goals": {"@Bev": "Own up to Bev", "@Walt": "Own up to Walt", "@Dr. Lindqvist": "Own up to Dr. Lindqvist"}, "do": _own_up},
		{"goal": "Put the others down beside them", "at": "f_place", "dark": true, "wait": "Take the other ones to the wall between Rooms 10 and 12, after dark", "do": _second},
		{"goal": "See what's on your pillow", "at": "f_mint", "later": true, "wait": "Go to bed. That's all. That's the next thing", "do": _mint}]


func opens() -> bool: return s.past("two")
func bait() -> int: return int(st().get("bait", 0))
func thing() -> String: return BAIT[bait()][0]


func _hired(id: String) -> void:
	await g.talk([["Pim", "Psst. Are you any good at mysteries? I've got one. It's small, but it's all mine."], ["Pim", "Somebody in this town is taking one of everything."], ["You", "One of everything?"],
		["Pim", "Bev's still got her salt. She doesn't have her pepper. Walt's got one work glove. Who'd steal one glove?"], ["You", "A pirate?"], "Pim writes down PIRATE, and underlines it.", ["Pim", "See, this is why I need an assistant. My last one was a stapler. It jammed."]])
	var i := await g.ask("Pim", "What are you good at?", ["Noticing things.", "Carrying things.", "Standing very still."])
	await g.talk([["Pim", ["What color are my shoes? ...You looked. That's cheating. You're hired.", "Carry this. It's a pencil with no lead in it. It's for pointing.", "That's called a stakeout. That's the hardest part. Grown-ups train for years."][i]],
		["Pim", "Go and see Bev, Walt and Dr. Lindqvist. Find out what went, and what got left behind. I'd ask them myself, but I'm told I ask like a flashlight."]])
	got(id)


func _asked(id: String) -> void:
	match id:
		"@Bev": await g.talk([["Bev", "My pepper, hon. It was there when I locked up. Come morning there's only the salt, all by itself, like a widow."], ["You", "Did they leave anything?"], ["Bev", "They left a mint. On a napkin. And I'll say this: that napkin was folded by somebody who was brought up right."],
			"She's kept it. It's a neat white square with all four corners tucked in. They're good corners. You catch yourself nodding at them."])
		"@Walt": await g.talk([["Walt", "One glove. The left. I've been doing half of everything since."], ["You", "Did you hear anybody?"], ["Walt", "Ten past two. Something went by my window. Eek. Eek. Eek. Like a mouse with a job."], ["Walt", "And it left a mint on my wrench. I don't care for that. You can't stay mad at a burglar with manners. I've tried. It's exhausting."]])
		_: await g.talk([["Dr. Lindqvist", "I had eight needles. Now I have seven, and a gap, where there is science going past and nobody is writing it down."], ["You", "Did you see who it was?"], ["Dr. Lindqvist", "No. But the machine was on. It has drawn the whole crime. Look. Three little hills."], ["You", "What's three little hills?"],
			["Dr. Lindqvist", "It knocked. And then it spoke. The machine does not understand words, but it counts the letters. One word. Twelve letters."], ["Dr. Lindqvist", "Then it took a needle, and it left me a mint. I have run tests on the mint. It is a mint."]])
	if got(id): g.bark("That's all three. Pim'll want this.")


func _suspects(id: String) -> void:
	await g.talk([["Pim", "Report!"], ["You", "Nobody saw it. It squeaks. It knocks first. It says one word with twelve letters in it. It leaves a mint."], "Pim counts on both hands, and then on one of yours.", ["Pim", "\"Pirate\" is only six. So is \"robber\". I've run out of criminals."]])
	var i := await g.ask("Pim", "Who do you think it is?", ["Otis. He's up all night.", "Gil. He'd sell you half of anything.", "Cal. Nobody's that asleep."])
	await g.talk([["Pim", ["I asked him. He says he was at the desk the whole time, and he's got a witness. It's a bell.", "I searched his stand. Everything on it comes in twos, and costs the same as three.", "I drew around Cal in chalk, back in June. Cal's still inside the lines. That's the best alibi I've ever seen."][i]],
		["Pim", "So there's only one thing for it. We put out two of something, and we hide, and we see who can't count."]])
	var b := await g.ask("Pim", "It's got to be something a thief couldn't walk past. What've we got?", BAIT.map(func(q: Array) -> String: return q[1]))
	await g.talk([["Pim", ["Good. I'll sit on my hands. If there's one muffin in the morning, it might still be me.", "Good. They can look out for each other.", "Ooh. It'll think it's a restaurant."][b]], ["Pim", "After dark, by the vending machine. Bring a face that's awake."]])
	got(id, {"bait": b, "who": i})


func guests(extra: Dictionary) -> void:
	if over() or waiting() or n() not in [3, 5] or extra.has("Pim"): return
	extra["Pim"] = [POST.x, POST.z, 20, "ground"] if n() == 3 else [43.4, 15.6, 250]


func dress() -> void:
	if n() == 3 and not waiting(): add("f_bait", Vector3(43.6, 0, 16.3), 20, {"n": bait()})
	if n() == 5 and not waiting(): add("f_place", WALL, 0, {"n": bait()}, "f_place", "A room for one", 1.0)
	if n() == 6 and not waiting(): add("f_mint", Vector3(51.5, 0.62, 5.0), 0, {}, "f_mint", "Something on your pillow")
	if over(): add("f_place", WALL, 0, {"n": bait(), "two": true, "card": st().get("card", "FOR: 2")}, "f_place", "A room for two")


func _stakeout(id: String) -> void:
	var at := Vector3(42.4, 0, 14.8)
	var p := s.town.p
	await g.ui.fade(1.0, 0.5)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		s.town.settle()
	room_for(at, 7.0, ["Pim", "Cal"])
	g.put_you(POST + Vector3(-1.1, 0, 0.1), 20.0)
	g.you.pose = "ground"
	g.cam(at + Vector3(1.4, 0.4, 0.6), 7.0)
	await g.ui.fade(0.0, 0.5)
	await g.talk([["Pim", "Right. Rules of a stakeout. No talking, no sleeping, and no eating the snacks."], ["You", "What snacks?"], ["Pim", "...That's a different case."]])
	await g.play(Awake.new({}))
	g.ui.black.color = Color.BLACK
	for i in 3:
		Sound.play("squeak", -10.0, 0.9 + i * 0.05)
		await g.wait(0.9)
	await g.ui.title("Ten past two", "Eek. Eek. Eek.", 0.05 if g.robot else 1.8)
	# you, and what you've been up to
	clean()
	add("f_place", WALL, 0, {"n": bait()})
	add("f_bait", Vector3(43.6, 0, 16.3), 20, {"n": bait(), "left": 1})
	if p.folk.has("Pim"):
		var pim: Person = p.folk.Pim
		pim.pose = "stand"
		pim.position = Vector3(38.7, 0, 15.3)
		pim.face_to(WALL)
	g.put_you(Vector3(40.2, 0, 15.0), 180.0)
	park(Vector3(37.9, 0, 16.7), 150)
	g.you.pose = "sleepwalk"
	g.cam(WALL + Vector3(0.9, 0.2, 1.9), 5.4)
	await g.ui.fade(0.0, 1.0)
	await g.wait(1.4)
	await g.talk([["Pim", "...Hello?"]])
	g.you.pose = "stand"
	await g.talk([["You", "I'm awake. I was awake."], "You're standing up. You were sitting down. You've got a hand on the cart, and you've just put down a %s." % thing(), ["Pim", "Don't move. I'm drawing it."]])
	g.cam(WALL + Vector3(0.3, 0, 0.6), 2.8)
	await g.talk(["There's a towel laid out by the wall, with a fresh one folded on top. One pepper. One glove. One needle. One %s." % thing(), "And a card. It says FOR: 1. It's in your handwriting."])
	g.cam(WALL + Vector3(0.9, 0.2, 1.9), 5.0)
	g.you.face_to(g.body("Pim").position if g.body("Pim") else WALL)
	await g.talk([["You", "It's me."], ["Pim", "It's you! You went all around town with your eyes shut! You knocked on the ice machine! You said, \"Housekeeping!\""], "You count it on your fingers. It's twelve.",
		["Pim", "And then you made up a room, right here. There isn't a room right here."], "Behind you there's a 10, and there's a 12. The bit of wall in between is warm. Your feet seem to have known that for days."])
	if G.did("fifteen"): await g.talk([["Pim", "And there's two of them now! Your feet are behind."]])
	var i := await g.ask("Pim", "This is the biggest story I've ever had. ...Do I have to print it?", ["Print it. It's true.", "Could it be a small one?", "What do you want to do?"])
	await g.talk([["Pim", ["All right. Page three. Under the goose. I'll say you had very good posture.", "I'll use my littlest letters. Nobody can read those. I can't read those.", "I want to know who it's for. That's a better story. I'm going to wait for that one."][i]],
		["Pim", "Only, there's one thing I don't get. I watched you the whole time. You took the %s, and you went straight to the wall." % thing()], ["Pim", "You never left a mint."]])
	g.cam(Vector3(44.2, 0, 17.3), 3.0)
	Sound.play("chime", -14.0, 0.7)
	await g.talk(["On the box there's one %s left. Next to it, on a very clean napkin, there's a mint." % thing(), "Neither of you says anything. It's fresh."])
	await g.ui.fade(1.0, 0.6)
	g.cam_back()
	g.you.pose = "stand"
	got(id, {"print": i})
	await g.ui.fade(0.0, 0.6)
	g.ui.toast("Case closed. Nearly", "Tomorrow, own up to Bev, Walt and Dr. Lindqvist.", UI.PINK)


func _own_up(id: String) -> void:
	match id:
		"@Bev": await g.talk([["You", "It was me. I took your pepper. I was asleep."], ["Bev", "You did those corners asleep?"], ["You", "I was laying a place for somebody. The card said it was for one."], "Bev looks at the salt. The salt's been on its own for days.", ["Bev", "Well, take them this, too. Nobody should have to sit down to just pepper. Go on, hon. They come as a pair."]])
		"@Walt": await g.talk([["You", "The mouse with a job was me."], ["Walt", "That was your cart? I've been leaving it cheese."], ["You", "I'll get your glove back."], "Walt takes the other one off, and looks at it, and holds it out.", ["Walt", "What's anybody going to do with one? You'd only have one warm hand to be sorry with. Tell them it's my good pair. It's my only pair, but tell them it's my good one."]])
		_: await g.talk([["You", "It was me. I said, \"Housekeeping.\""], ["Dr. Lindqvist", "To a wall! And then? The machine shows a long, flat line. I thought that it had broken."], ["You", "I think I was waiting for an answer."], ["Dr. Lindqvist", "...For eleven minutes."], ["Dr. Lindqvist", "Here. Take another. One needle can only go up and down. With two, you have a conversation."]])
	if got(id): g.ui.toast("One of each. Again", "Put them down beside the others, after dark.", UI.PINK)


func _second(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		s.town.settle()
	room_for(WALL, 6.0, ["Pim", "Cal"])
	g.put_you(Vector3(40.2, 0, 14.9), 180.0)
	if s.town.p.folk.has("Pim"):
		s.town.p.folk.Pim.position = Vector3(38.7, 0, 15.2)
		s.town.p.folk.Pim.face_to(WALL)
	g.cam(WALL + Vector3(0.7, 0.1, 1.5), 4.6)
	await g.ui.fade(0.0, 0.4)
	await g.talk(["You put them down. The salt by the pepper. The right by the left. Pim's brought the other %s, and has only %s." % [thing(), ["licked it once", "named it twice", "lit it for a second"][bait()]], ["Pim", "That's two of everything. So the card's wrong."]])
	var l := ["FOR: 2", "FOR: WHOEVER", "FOR: 1, AND COMPANY"]
	var i := await g.ask("Pim", "You've got the pencil. What should it say?", l)
	clean()
	add("f_place", WALL, 0, {"n": bait(), "two": true, "card": l[i]})
	Sound.play("paper", -8.0)
	await g.wait(0.5)
	await g.talk([["Pim", ["Two! Then nobody has to be the one.", "That's very open. It could be a goose.", "I don't know what that means, but I like how it sits."][i]], "You both stand there. The wall goes in, about as much as a chest does. After a while it comes out.", ["Pim", "...That's just the ice machine."], ["You", "Yes."],
		["Pim", "Here. I made you this. You can't lose it, I've only got one safety pin."], "It's a square of cardboard. It says PRESS, and under that, in smaller letters, (housekeeping)."])
	g.give("presscard")
	g.tip(0.11)
	got(id, {"card": l[i]})
	g.cam_back()
	g.ui.toast("Eleven cents", "It's all of Pim's budget.", UI.PINK)


func _mint(id: String) -> void:
	g.cam(Vector3(51.9, 0.5, 5.6), 3.0)
	await g.talk(["It's a mint. It's the size of a hubcap.", "It's on a napkin, and somebody's tried to tuck the corners in. Three of them have come undone. The fourth one's nearly right.", "You didn't teach anybody that. But then, somebody might have been watching."])
	g.give("bigmint")
	g.tip(8.0)
	g.postcard()
	got(id)
	g.cam_back()
	g.bark("Good corner, that.")


func news() -> Array:
	if n() < 4 or int(st().get("told", 0)) != 0 and int(st().told) != all.today(): return []
	if n() == 4 and int(st().day) == all.today(): return []
	if int(st().get("told", 0)) == 0: G.flags.favors[key]["told"] = all.today()
	return [["THE YAWNER. Still ten cents. Pim's investigations cost extra, and there aren't any.", ["ONE OF EVERYTHING: IT WAS THE HOUSEKEEPER. Page three. \"Very good posture,\" says witness.", "ONE OF EVERYTHING: SOLVED. Then there's a line so small that it looks like an ant. It's your name.", "ONE OF EVERYTHING: WE KNOW WHO. WE'RE NOT SAYING. WE'RE BEING NICE ABOUT IT."][int(st().get("print", 0))], "Weather: quiet. Lost: nothing. Found: a mint. Nobody's come forward."]][0]


## Everybody it happened to has one more thing to say about it, once.
func pressed(id: String) -> bool:
	if id == "f_place" and over():
		await g.talk([["Two of everything, and a card. The towel's been used. It's been folded up again, nearly right.", "The pepper's moved. It's closer to the salt.", "Nobody's touched the needles. You could swear they've been talking."][all.today() % 3]])
		return true
	var who := id.trim_prefix("@")
	if not over() or not AFTER.has(who) or who in st().get("said", []) or int(st().day) == all.today(): return false
	G.flags.favors[key].get_or_add("said", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true


## Keeping your eyes open. Up they go with a press, and down they come, and a press too soon only makes them sore. Nobody's ever got past ten past two.
class Awake extends Mini:
	const THOUGHTS := ["Nothing yet.", "A moth. It's got an alibi.", "10. 12. 10. 12.", "Pim's asleep. Pim says Pim isn't.", "The ice machine's looking at you.", "You could shut just the one. That's still half awake.", "What if you are the vending machine?", "You'd only be resting them.", "They're so heavy. Who keeps them up all day? You do. Who thanks you?"]
	const LONG := 27.0
	var open := 1.0
	var fell := 0.0
	var sore := 0.0
	var shut := 0.0

	func teach() -> Array: return ["{use} opens your eyes again. Wait till they're nearly shut: too soon only makes them sore."]

	func auto() -> void:
		if open < 0.4 and t <= LONG: _up()

	func own_way() -> bool: return false

	func _up() -> void:
		if open > 0.72:
			sore = 1.2
			Sound.play("squeak", -14.0, 0.7)
		fell = 0.0
		open = minf(1.0, open + (0.5 if sore <= 0.0 else 0.16) * (1.0 - 0.35 * t / LONG))
		Sound.play("pop", -16.0, 0.7 + open * 0.4)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if shut <= 0.0: _up()

	func step(dt: float) -> void:
		if ended: return
		if robot: t += dt * 5.0
		sore = maxf(0.0, sore - dt)
		fell += dt
		open = maxf(0.0, open - dt * (0.1 + 0.3 * t / LONG) * (0.6 + fell * 1.3) * Settings.by(0.7, 1.0))
		if t > LONG: open = maxf(0.0, open - dt * 1.4)
		if open <= 0.0 and shut <= 0.0: Sound.play("sleep", -8.0, 1.2)
		shut = shut + dt if open <= 0.0 else 0.0
		if shut > 0.9: end(minf(1.0, t / LONG))

	func clock() -> String:
		var m := int(minf(t / LONG, 1.0) * 310.0) # nine till ten past two
		var h := (21 + m / 60) % 24
		return "%d:%02d %s" % [(h + 11) % 12 + 1, m % 60, "PM" if h > 11 else "AM"]

	func _draw() -> void:
		var tall := size.y * 0.56
		var gap := tall * smoothstep(0.0, 1.0, open)
		var skin := Color("1c1020")
		for side: float in [-1.0, 1.0]: # one lid, and then the other
			var l := PackedVector2Array()
			var edge := PackedVector2Array()
			for i in 33:
				var x := size.x * i / 32.0
				var bow := sin(PI * i / 32.0)
				edge.append(Vector2(x, size.y * 0.5 + side * (gap * bow - (1.0 - bow) * 6.0) + side * 2.0))
			l.append_array(edge)
			l.append(Vector2(size.x, size.y * 0.5 + side * size.y))
			l.append(Vector2(0, size.y * 0.5 + side * size.y))
			draw_colored_polygon(l, skin)
			draw_polyline(edge, Color("5a3048") if sore <= 0.0 else UI.PINK, 7.0, true)
			for i in range(3, 30, 2): # lashes
				var q := edge[i]
				draw_line(q, q + Vector2((i - 16) * 1.3, -side * (15.0 + 9.0 * sin(PI * i / 32.0))), Color("5a3048"), 4.0, true)
		var c := size.x / 2
		draw_rect(Rect2(c - 390, 34, 780, 82), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(c, 70), "Stay awake", 32, UI.PINK, Kit.neon)
		middle(Vector2(c, 102), "%s when they're nearly shut. No sooner." % Controls.key("use") if sore <= 0.0 else "Don't rub them. That's what they want.", 21, UI.TEXT)
		draw_rect(Rect2(c - 390, size.y - 118, 780, 84), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(c, size.y - 82), clock(), 32, UI.AMBER, Kit.bold)
		middle(Vector2(c, size.y - 50), THOUGHTS[mini(int(t / LONG * THOUGHTS.size()), THOUGHTS.size() - 1)], 23, UI.TEXT)
