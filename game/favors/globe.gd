extends Favor
## There's one thing in the gift shop that isn't for sale, and everybody's in it.

const FROM := "(from the gift shop) "
const LABELS := ["PLEASE DON'T SHAKE", "MIND THE PEOPLE", "THIS WAY UP"]
const OUT := Vector3(75.4, 0, 39.4)
const SHELF := Vector3(82.2, 0, 30.0)


func _init() -> void:
	done_ = "Found out what's on the outside. A label"
	steps = [
		{"goal": "See what Kit won't sell", "at": "@Kit", "do": _asked},
		{"at": ["pool", "bigpillow"], "goals": {"pool": "Stand by the pool, so Kit can look for you", "bigpillow": "Stand by the big pillow. Kit's still looking"}, "do": _stand},
		{"goal": "Hear what Kit saw", "at": "@Kit", "do": _saw},
		{"goal": "Go and look up, with Kit", "at": "@Kit", "dark": true, "wait": "Go back to the gift shop after dark. Kit wants somebody to look up with", "do": _up}]


func opens() -> bool: return G.day > 4


func dress() -> void: if n() > 0: add("f_globe", SHELF, 0, {"t": LABELS[int(st().get("label", 0))] if n() > 2 else ""}, "f_globe" if over() else "", "Yawning Gap, not for sale")


func _asked(id: String) -> void:
	await g.talk([["Kit", "Everything in here's for sale. Except for that."], "It's a snow globe. It says YAWNING GAP on the bottom. It's got the pool in it, and the road, and a diner about as big as a button.",
		["Kit", "I can't get a price to stay on it. I've had it nine years. The sticker falls off, and then it snows."], ["You", "It's very good."], ["Kit", "Look in the gift shop."]])
	await g.play(In.new({}))
	await g.talk([["You", "That's us."], ["Kit", "That's us."], ["You", "We're looking at a snow globe."], "Neither of you turns around. Down in the globe, neither of you turns around.",
		["Kit", "Only I shake that. When it's quiet. And then I'll go outside, and somebody's hat's in the road, and I'll think, well, that was a wind."]])
	await g.talk([["Kit", "So, if that's us in there... who's got us?"], ["Kit", "And are they careful?"], "You both hold on to the counter.", ["Kit", "I'd want to be sure, before I upset anybody. Go and stand by some things. I'll watch."]])
	got(id)


func _stand(id: String) -> void:
	match id:
		"pool":
			await g.talk(["You stand by the pool. You've got a feeling that you're being looked at from slightly above.", ["Kit", FROM + "YOU'RE BY THE POOL!"], ["You", "I said I'd be by the pool!"], ["Kit", FROM + "THEN DO SOMETHING THAT I'D NEVER GUESS!"]])
			var i := await g.ask("You", "What would nobody ever guess?", ["Hop.", "Put a towel on your head.", "Nothing. Absolutely nothing."])
			await g.talk([["You hop.", ["Kit", FROM + "...ARE YOU HOPPING?"], "You stop hopping. A lady across the road starts. She's seen that it's allowed."],
				["You put a towel on your head. It's dark, and it smells of lemons.", ["Kit", FROM + "SOMEBODY'S PUT A TOWEL ON YOU! DON'T PANIC! I'LL GET THE TWEEZERS!"], "You take it off quite quickly."],
				["You do nothing. You're good at it.", ["Kit", FROM + "IT'S STOPPED! I'VE BROKEN IT!"], "You blink.", ["Kit", FROM + "NO, YOU'RE ALL RIGHT!"]]][i])
		"bigpillow":
			Sound.play("squeak", -2.0, 0.45)
			await g.talk(["There's a squeak. It's enormous, and it's coming from the whole sky.", "It goes all the way across, and all the way back. When it's gone by, everything's a bit bluer.", ["Gil", "Was that a bird?"] if g.place.folk.has("Gil") else "A bird falls off a wire. It gets back on, and looks at the wire.", ["Kit", FROM + "SORRY! THAT WAS ME! I WAS GIVING IT A WIPE!"]])
	got(id)


func _saw(id: String) -> void:
	await g.talk([["Kit", "I had you in my hand."], ["You", "What was I like?"], ["Kit", "Busy. You've got a cart like a grain of rice, and it squeaks. I had to hold my breath to hear it."],
		["Kit", "I've been dusting you since the day I got here. All of you. And nobody ever said."], ["You", "We thought it was the weather."]])
	await g.talk([["Kit", "Only, now I've had a good look, there's things in there that aren't where they go. It'll keep me up."], "Kit takes hold of the top, and unscrews it. Outside everything stops. There isn't any weather at all.",
		["Kit", "I've got the tweezers. I don't have the hands. Look at them. You do it."]])
	var how := await g.play(Tweezers.new({}))
	Sound.play("creak", -10.0, 1.3)
	await g.talk(["Kit screws the top back on. The weather starts up again, where it left off."])
	if g.place.folk.has("Gil"): await g.talk([["Gil", "(from the street) DID ANYBODY SEE THAT? MY VISOR CAME DOWN! OUT OF THE SKY! IT'S ON %s!" % ("STRAIGHT" if how > 0.8 else "BACKWARD")], ["Kit", "(not turning around) That's nice, Gil."]])
	await g.talk([["Kit", "If I can do that to them... then somebody could do that to us."], ["Kit", "They ought to be told."]])
	var i := await g.ask("Kit", "I'm never shaking it again. But whoever's got it next won't know. It needs a label. What do I put?", ["Please don't shake.", "Mind the people.", "This way up."])
	Sound.play("paper")
	await g.talk(["Kit does it in capitals, and licks the back, and sticks it on the outside of the glass. Pat, pat. One for each side."])
	Sound.play("thump", -1.0, 0.5)
	g.stage.shake = 0.4
	await g.talk(["Somewhere over the roof, something very big goes \"pat\".", "And then \"pat\".", ["Kit", "...Come back when it's dark."]])
	got(id, {"label": i})


func _up(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(OUT, 4.0, ["Kit"])
	var k := g.body("Kit") as Person
	if k:
		k.position = OUT + Vector3(1.3, 0, 0.1)
		k.turn(deg_to_rad(20.0))
	g.put_you(OUT, 20.0)
	park(OUT + Vector3(-2.6, 0, 0.4), 90)
	g.cam(OUT + Vector3(0.6, 0.6, 0), 6.0)
	await g.ui.fade(0.0, 0.4)
	await g.talk([["Kit", "It's a nice clear one. I did the glass."], ["Kit", "There. Over the diner. Give your eyes a minute."]])
	await g.play(Up.new({"t": LABELS[int(st().get("label", 0))]}))
	await g.talk([["Kit", "Somebody's put a label on us."], ["You", "It's backward."], ["Kit", "It's not for us."]])
	await g.talk(["It's on a bit crooked. Somebody's gone all the way around the edge with a thumb, to be sure it stays.", ["Kit", "I've sold nine hundred of those. Little towns. They go home in a suitcase, inside a sock. You never know what sort of a shelf they get."],
		["You", "We've been dusted."], ["Kit", "...I hope we're not over a radiator."]])
	Sound.play("chime", -8.0)
	await g.talk(["You wave. You do it straight up, to be on the safe side. Kit does, too.", "Behind you, on a shelf in a dark shop, two very small people have got their arms in the air."])
	g.cam_back()
	g.postcard()
	got(id)


func pressed(id: String) -> bool:
	const SEEN := ["You're in there. You're bending down to look at something on a shelf.", "The very small gift shop's open. The very small Kit's telling a very small customer that it isn't for sale.", "It's dusty. You give it a wipe. Outside, somebody says, \"Ooh, it's brightened up.\"", "There's nobody in the very small gift shop. You look behind you, to check. There's you.",
		"The label's still on. You press the corner down with your thumb. Somewhere up over the roof, somebody presses down a corner."]
	if not over() or id != "f_globe": return false
	await g.talk([Fresh.of(SEEN)])
	return true


## The shop's in the globe, and the globe's in the shop. It goes on like that, the same each time, for as long as you like.
class In extends Mini:
	const TIMES := 3
	const Q := 0.17 # how big the next one is
	const D := Vector2(0.17, 0.27) # and where
	var n := 0
	var deep := 0.0
	var seen := 0.0

	func own_way() -> bool: return false
	func auto() -> void: if deep >= n and n < TIMES: _closer()

	func _closer() -> void:
		n += 1
		Sound.play("whoosh", -12.0, 0.9 + n * 0.12)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if n < TIMES and deep >= n - 0.05: _closer()

	func step(dt: float) -> void:
		deep = minf(n, deep + dt * 0.62 * (9.0 if robot else 1.0))
		if n >= TIMES and deep >= n and seen <= 0.0: Sound.play("chime", -14.0, 1.5)
		if n >= TIMES and deep >= n: seen += dt * (9.0 if robot else 1.0)
		if seen > 3.0: end(1.0)

	func _who(at: Vector2, tall: float, c: Color, hair: Color, face: float) -> void:
		draw_line(at, at - Vector2(0, tall * 0.62), c, tall * 0.36, true)
		draw_circle(at - Vector2(0, tall * 0.84), tall * 0.2, Color("e4b890"), true, -1.0, true)
		draw_arc(at - Vector2(0, tall * 0.86), tall * 0.17, -PI, 0, 16, hair, tall * 0.12, true)
		var up := smoothstep(0.6, 1.2, seen) # they've seen you
		for side: float in [-1.0, 1.0]: draw_circle(at + Vector2((side * 0.07 + face * 0.07 * (1.0 - up)) * tall, -tall * (0.82 + 0.03 * up)), tall * (0.022 + 0.014 * up), Color("2a1a24"))

	func _globe(c: Vector2, r: float, left_: int) -> void:
		var base := PackedVector2Array([c + Vector2(-0.62, 0.78) * r, c + Vector2(0.62, 0.78) * r, c + Vector2(0.78, 1.24) * r, c + Vector2(-0.78, 1.24) * r])
		draw_colored_polygon(base, Color("7a3a34"))
		draw_circle(c, r, Color("5a78c0"), true, -1.0, true)
		var low := PackedVector2Array()
		for i in 25: low.append(c + Vector2.from_angle(lerpf(0.42, PI - 0.42, i / 24.0)) * r * 0.995)
		draw_colored_polygon(low, Color("c89a78"))
		for q: Array in [[-0.62, 0.42, 0.3], [-0.34, 0.42, 0.22]]: draw_colored_polygon(PackedVector2Array([c + Vector2(q[0] - q[2], q[1]) * r, c + Vector2(q[0] - q[2] * 0.6, 0.12) * r, c + Vector2(q[0] + q[2] * 0.6, 0.12) * r, c + Vector2(q[0] + q[2], q[1]) * r]), Color("b0604a"))
		draw_rect(Rect2(c + Vector2(-0.84, 0.3) * r, Vector2(0.52, 0.2) * r), Color("f0e0c8")) # the motel
		draw_rect(Rect2(c + Vector2(-0.87, 0.26) * r, Vector2(0.58, 0.06) * r), Color("d84a5a"))
		for i in 4: draw_rect(Rect2(c + Vector2(-0.79 + i * 0.12, 0.38) * r, Vector2(0.055, 0.12) * r), Color("3a9a8a"))
		draw_rect(Rect2(c + Vector2(-0.24, -0.26) * r, Vector2(0.94, 0.8) * r), Color("4a9088")) # the shop, with the front off
		draw_rect(Rect2(c + Vector2(-0.3, -0.36) * r, Vector2(1.06, 0.12) * r), Color("6a4a44"))
		draw_rect(Rect2(c + Vector2(-0.18, -0.2) * r, Vector2(0.82, 0.68) * r), Color("ffdf9a"))
		for i in 6: draw_rect(Rect2(c + Vector2(-0.12 + i * 0.12, -0.1 - (i % 2) * 0.02) * r, Vector2(0.07, 0.09 + (i % 2) * 0.02) * r), Color.from_hsv(i * 0.17, 0.45, 0.85))
		draw_rect(Rect2(c + Vector2(-0.14, -0.01) * r, Vector2(0.74, 0.025) * r), Color("8a5a3a"))
		_who(c + Vector2(-0.07, 0.54) * r, 0.44 * r, Color("3a9a8a"), Color("5a3424"), 1.0)
		_who(c + Vector2(0.52, 0.54) * r, 0.44 * r, Color("3a5a4c"), Color("241c1a"), -1.0)
		draw_rect(Rect2(c + Vector2(0.02, D.y + Q * 1.24) * r, Vector2(0.38, 0.1) * r), Color("7a4a34"))
		if left_ > 0 and r * Q > 0.7: _globe(c + D * r, r * Q, left_ - 1)
		for i in 9 if r > 40.0 else 0:
			var x := fposmod(i * 0.37 + sin(t * 0.7 + i) * 0.03, 1.6) - 0.8
			var y := fposmod(i * 0.61 + t * (0.05 + i % 3 * 0.02), 1.3) - 0.8
			if Vector2(x, y).length() < 0.92: draw_circle(c + Vector2(x, y) * r, r * 0.012, Color(1, 1, 1, 0.8))
		draw_arc(c, r * 0.86, -2.6, -1.9, 16, Color(1, 1, 1, 0.45), r * 0.05, true)
		draw_arc(c, r, 0, TAU, 72, Color(1, 1, 1, 0.35), maxf(1.0, r * 0.018), true)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("3e2a3c"))
		var r := size.y * 0.33
		var c := Vector2(size.x / 2, size.y * 0.47)
		var still := c + D * r / (1.0 - Q) # what stays put while everything goes by it
		var into := deep - floorf(deep)
		into = into * into * (3.0 - 2.0 * into)
		var big := pow(Q, -into)
		draw_rect(Rect2(still + (c + Vector2(-9.0, 1.24) * r - still) * big, Vector2(18.0, 6.0) * r * big), Color("7a4a34"))
		_globe(still + (c - still) * big, r * big, 5)
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), "%s to look closer." % Controls.key("use") if n == 0 else "..." if deep < n else ["", "There's a gift shop. %s to look closer." % Controls.key("use"), "There's another gift shop. %s to look closer." % Controls.key("use"), "They've seen you." if seen > 1.0 else "There's another..."][n], 27, UI.TEXT)


## The lid's off, and three things aren't where they go. It's a very small town and quite a big pair of tweezers.
class Tweezers extends Mini:
	const GROUND := 200.0
	## [what's said about it, what's said once you've got it, where it is, where it goes, what's said when it's there, by whom]
	const JOBS := [
		["That's Gil's visor, up on the sign.", "It goes on Gil. He's jumping. Wait for him.", Vector2(-150, 22), Vector2(-86, 143), "IT CAME BACK!"],
		["Those are Leon's goggles, in the pool.", "They go on Leon. Mind the mustache.", Vector2(84, 200), Vector2(172, 152), "I can see! It's all so big!"],
		["That cloud's been over the laundry since Monday.", "Put it over the pillow. She gets hot.", Vector2(262, 62), Vector2(-14, 92), "Well! It's brightened up."]]
	const OOPS := ["(from outside) Did something just go thud?", "(from outside) Is that hail?", "(from outside) Everybody stay where you are!"]
	var n := 0
	var held := false
	var goal := Vector2(20, -120)
	var tip := Vector2(20, -120)
	var fast := 0.0
	var where: Array = [] # each of the three, as it's lying now
	var fall := 0.0
	var oops := 0
	var said := ""
	var since := 0.0
	var pinch := 0.0
	var idle := 0.0

	func own_way() -> bool: return false
	func begin() -> void: where = JOBS.map(func(q: Array) -> Vector2: return q[2])
	func u() -> float: return size.y / 800.0 * 1.35
	func mid() -> Vector2: return Vector2(size.x / 2, size.y * 0.42)
	func hop() -> float: return absf(sin(t * 2.6)) * 30.0 if n == 0 else 0.0
	func to() -> Vector2: return JOBS[n][3] - Vector2(0, hop() if n == 0 else 0.0)
	func reach() -> float: return Settings.by(44.0, 32.0)

	func auto() -> void:
		if n >= JOBS.size(): return
		goal = to() if held else where[n]
		if tip.distance_to(goal) < 12.0: _press()

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0: return
		if e is InputEventMouseMotion: goal = _keep((e.position - mid()) / u())
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_press()

	func _keep(at: Vector2) -> Vector2: return at.clamp(Vector2(-310, -170), Vector2(310, 206))

	func _press() -> void:
		if n >= JOBS.size(): return
		pinch = 1.0
		if not held:
			held = tip.distance_to(where[n]) < reach()
			Sound.play("pick" if held else "tick", -8.0, 1.3)
			return
		held = false
		if tip.distance_to(to()) < reach():
			where[n] = to()
			said = JOBS[n][4]
			since = 0.0
			n += 1
			Sound.play("chime", -6.0, 1.0 + n * 0.12)
			return
		oops += 1
		fall = 0.0
		said = ""

	func step(dt: float) -> void:
		var was := tip
		goal = _keep(goal + Controls.stick() * dt * 330.0)
		tip = tip.lerp(goal, minf(1.0, dt * (5.0 if not robot else 20.0)))
		fast = lerpf(fast, (tip - was).length() / maxf(dt, 0.001), minf(1.0, dt * 4.0))
		if not robot: tip += Vector2(sin(t * 7.1), sin(t * 9.7 + 1.0)) * minf(2.0, 0.25 + fast * 0.004) # it's hard to be this careful in a hurry
		pinch = maxf(0.0, pinch - dt * 3.0)
		since += dt
		if n >= JOBS.size():
			idle += dt * (6.0 if robot else 1.0)
			if idle > 2.6: end(1.0 / (1.0 + oops * 0.15))
			return
		if held: where[n] = tip
		elif where[n].y < GROUND and where[n] != JOBS[n][2] and n < 2: # it's been let go of
			fall += dt * 900.0
			where[n].y = minf(GROUND, where[n].y + fall * dt)
			if where[n].y >= GROUND:
				Sound.play("thump", -6.0, 0.7)
				said = OOPS[(oops - 1) % OOPS.size()]
				since = 0.0

	func _man(at: Vector2, top: Color, hair: Color, up := 0.0) -> void:
		draw_line(at + Vector2(-6, 0), at + Vector2(-5, -20), Color("6a7a9a"), 8, true)
		draw_line(at + Vector2(6, 0), at + Vector2(5, -20), Color("6a7a9a"), 8, true)
		draw_line(at + Vector2(0, -20), at + Vector2(0, -34), top, 22, true)
		for side: float in [-1.0, 1.0]: draw_line(at + Vector2(side * 11, -34), at + Vector2(side * 19, -20 - up * 30), top, 7, true)
		draw_circle(at + Vector2(0, -48), 12, Color("e4ac88"), true, -1.0, true)
		draw_arc(at + Vector2(0, -49), 11, PI * 1.05, PI * 1.95, 14, hair, 6, true)
		for side: float in [-1.0, 1.0]: draw_circle(at + Vector2(side * 4, -50), 1.8, Color("2a1a24"))

	func _thing(i: int) -> void:
		var at: Vector2 = where[i]
		if i == 0 and n > 0: at = JOBS[0][3]
		match i:
			0:
				draw_line(at + Vector2(-13, 0), at + Vector2(13, 0), Color("4ac0a8"), 7, true)
				draw_line(at + Vector2(6, 3), at + Vector2(25, 5), Color("7be8d8"), 6, true)
			1:
				for side: float in [-1.0, 1.0]:
					draw_circle(at + Vector2(side * 6, 0), 6, Color("ff7a4a"), true, -1.0, true)
					draw_circle(at + Vector2(side * 6, 0), 3.4, Color("c8f0ff"), true, -1.0, true)
			2: for q: Array in [[-24, 4, 17], [-4, -6, 23], [20, 2, 18], [2, 8, 18]]: draw_circle(at + Vector2(q[0], q[1]), q[2], Color(0.96, 0.96, 1.0, 0.95), true, -1.0, true)

	func _ring(at: Vector2) -> void:
		draw_arc(at, 30 + sin(t * 5.0) * 3, 0, TAU, 32, Color(UI.AMBER, 0.9), 3.5, true)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("3e2a3c"))
		draw_rect(Rect2(0, size.y * 0.88, size.x, size.y), Color("7a4a34"))
		draw_set_transform(mid(), 0.0, Vector2.ONE * u())
		draw_circle(Vector2(0, -10), 340, Color("7ab0e0"), true, -1.0, true)
		var low := PackedVector2Array()
		var edge := asin((GROUND + 10.0 - 6.0) / 340.0)
		for i in 33: low.append(Vector2(0, -10) + Vector2.from_angle(lerpf(edge, PI - edge, i / 32.0)) * 339)
		draw_colored_polygon(low, Color("d8a880"))
		for q: Array in [[-176, 130], [-104, 80], [134, 110], [212, 66]]: # a long way off
			draw_colored_polygon(PackedVector2Array([Vector2(q[0] - q[1] * 0.6, GROUND - 5), Vector2(q[0] - q[1] * 0.4, GROUND - q[1]), Vector2(q[0] + q[1] * 0.4, GROUND - q[1]), Vector2(q[0] + q[1] * 0.6, GROUND - 5)]), Color("c88a78"))
		draw_rect(Rect2(-262, 142, 104, 58), Color("f4e6cc")) # the motel, and its sign
		draw_rect(Rect2(-270, 132, 118, 14), Color("e0607a"))
		for i in 3: draw_rect(Rect2(-250 + i * 32, 160, 17, 40), Color("3a9a8a"))
		draw_line(Vector2(-150, GROUND), Vector2(-150, 32), Color("5a4a5a"), 6, true)
		draw_rect(Rect2(-178, 32, 56, 32), Color("e0607a"))
		draw_rect(Rect2(-172, 38, 44, 20), Color("ffe9b0"))
		draw_set_transform(mid() + Vector2(-14, GROUND - 16) * u(), 0.0, Vector2(1.0, 0.42) * u()) # her
		draw_circle(Vector2.ZERO, 44, Color("fbf4ff"), true, -1.0, true)
		draw_set_transform(mid() + Vector2(84, GROUND + 12) * u(), 0.0, Vector2(1.0, 0.24) * u())
		draw_circle(Vector2.ZERO, 58, Color("f4ece0"), true, -1.0, true)
		draw_circle(Vector2.ZERO, 50, Color("48c8d8"), true, -1.0, true)
		draw_set_transform(mid(), 0.0, Vector2.ONE * u())
		for x: float in [220.0, 296.0]: draw_line(Vector2(x, GROUND - 4), Vector2(x, 122), Color("8a6a4a"), 5, true) # the laundry
		draw_line(Vector2(220, 126), Vector2(296, 126), Color("f4ece0"), 2, true)
		for i in 3: draw_rect(Rect2(227 + i * 23, 126, 17, 30 + (sin(t * 3.0 + i) * 3 if n > 2 else 0.0)), Color(["f4f0ff", "ffd0dc", "d0f0e8"][i]) if n > 2 else Color(["f4f0ff", "ffd0dc", "d0f0e8"][i]).darkened(0.22))
		_man(Vector2(-86, GROUND - hop()), Color("e08a7a"), Color("a88858"), 1.0 if n == 0 else 0.0)
		_man(Vector2(172, GROUND + 4), Color("4a8ac0"), Color("6a4a3a"))
		draw_arc(Vector2(172, GROUND - 38), 5, PI, TAU, 10, Color("6a4a3a"), 4, true)
		for i in 3: _thing(i)
		if n < JOBS.size(): _ring(to() if held else where[n])
		draw_arc(Vector2(0, -10), 340, -PI * 0.5 + 0.62, PI * 1.5 - 0.62, 90, Color(1, 1, 1, 0.5), 7, true) # the glass, with the top off
		draw_arc(Vector2(0, -10), 312, PI * 1.02, PI * 1.2, 24, Color(1, 1, 1, 0.4), 14, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-222, 252), Vector2(222, 252), Vector2(290, 400), Vector2(-290, 400)]), Color("7a3a34")) # what it stands on
		draw_line(Vector2(-222, 254), Vector2(222, 254), Color("a85a4a"), 8, true)
		var open := lerpf(17.0, 4.0, maxf(pinch, 1.0 if held else 0.0))
		var top := Vector2(tip.x * 0.55 + 60, -560)
		for side: float in [-1.0, 1.0]: # and these
			var knee := tip.lerp(top, 0.42) + Vector2(side * (open + 13), 0)
			draw_polyline(PackedVector2Array([top + Vector2(side * 9, 0), knee, tip + Vector2(side * open, -2)]), Color("5a6478"), 17, true)
			draw_polyline(PackedVector2Array([top + Vector2(side * 9, 0), knee, tip + Vector2(side * open, -2)]), Color("c8d2e4"), 10, true)
		if since < 2.6 and said != "" and n > 0 and not said.begins_with("("): # they're only little, and so's what they say
			var by: Vector2 = [Vector2(-86, 98), Vector2(172, 100), Vector2(258, 100)][n - 1]
			var w := Kit.ui.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
			draw_rect(Rect2(by.x - w / 2 - 10 - maxf(0.0, by.x + w / 2 - 290), by.y - 52, w + 20, 34), Color(0.06, 0.03, 0.1, 0.86))
			draw_string(Kit.ui, Vector2(by.x - w / 2 - maxf(0.0, by.x + w / 2 - 290), by.y - 28), said, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UI.TEXT)
		draw_set_transform(Vector2.ZERO)
		var hint: String = "..." if n >= JOBS.size() else JOBS[n][1] if held else JOBS[n][0]
		if n == 0 and not held and t < 7.0: hint = "%s to move, %s to pinch. " % [Controls.key("move"), Controls.key("use")] + hint
		if since < 2.2 and said.begins_with("("): hint = said
		var wide := Kit.ui.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 60
		draw_rect(Rect2(size.x / 2 - wide / 2, 26, wide, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), hint, 27, UI.TEXT)


## It takes a few blinks before you can see what's on the outside.
class Up extends Mini:
	const TIMES := 4
	var n := 0
	var lid := 0.0
	var clear_ := 0.0
	var idle := 0.0

	func own_way() -> bool: return false
	func auto() -> void: if lid <= 0.0 and n < TIMES: _blink()

	func _blink() -> void:
		n += 1
		lid = 1.0
		Sound.play("pick", -16.0, 0.7)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if lid <= 0.0 and n < TIMES: _blink()

	func step(dt: float) -> void:
		lid = maxf(0.0, lid - dt * 2.4 * (6.0 if robot else 1.0))
		if lid < 0.5 and clear_ < n:
			clear_ = n
			Sound.play("chime", -18.0, 0.7 + n * 0.15)
		if n >= TIMES and lid <= 0.0: idle += dt * (9.0 if robot else 1.0)
		if idle > 3.2: end(1.0)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("0c1030"))
		for i in 6: draw_rect(Rect2(0, size.y * (0.4 + i * 0.1), size.x, size.y * 0.1 + 1), Color("0c1030").lerp(Color("3a2a5a"), (i + 1) / 6.0))
		for i in 130: draw_circle(Vector2(fposmod(i * 0.6180, 1.0) * size.x, fposmod(i * i * 0.7549 + i * 0.31, 1.0) * size.y * 0.82), 1.0 + i % 3 * 0.7, Color(1, 0.95, 0.85, 0.35 + 0.3 * sin(t * 1.4 + i)))
		var k := clear_ / TIMES
		draw_arc(Vector2(size.x / 2, size.y * 1.35), size.y * 1.28, PI * 1.12, PI * 1.36, 60, Color(1, 1, 1, 0.12 * k), size.y * 0.05, true) # where the glass catches the light
		draw_arc(Vector2(size.x / 2, size.y * 1.35), size.y * 1.24, PI * 1.39, PI * 1.43, 20, Color(1, 1, 1, 0.12 * k), size.y * 0.05, true)
		var w := minf(size.x * 0.62, 900.0)
		var h := w * 0.24
		draw_set_transform(size / 2 - Vector2(0, size.y * 0.09), -0.05, Vector2(-1, 1)) # it's the right way round from out there
		draw_rect(Rect2(-w / 2, -h / 2, w, h), Color(0.93, 0.9, 1.0, 0.2 * k))
		draw_rect(Rect2(-w / 2, -h / 2, w, h).grow(-h * 0.07), Color(1, 1, 1, 0.2 * k), false, h * 0.02)
		var f := Kit.ui
		var px := int(h * 0.42)
		while px > 10 and f.get_string_size(o.t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w * 0.86: px -= 2
		if k > 0.3: draw_string(f, Vector2(-f.get_string_size(o.t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2, px * 0.36), o.t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.03, 0.03, 0.12, 0.8 * k))
		draw_set_transform(Vector2.ZERO)
		var y := size.y * 0.86
		for q: Array in [[0.0, 0.2, 0.05], [0.16, 0.18, 0.1], [0.42, 0.24, 0.07], [0.74, 0.3, 0.11]]: draw_rect(Rect2(size.x * q[0], y - size.y * q[2], size.x * q[1], size.y), Color("060414"))
		draw_rect(Rect2(0, y, size.x, size.y), Color("060414"))
		for i in 2: # the two of you, from behind
			var at := Vector2(size.x * (0.47 + i * 0.06), y - size.y * 0.015)
			draw_circle(at, size.y * 0.034, Color("38305e"), true, -1.0, true)
			draw_circle(at + Vector2(0, size.y * 0.068), size.y * 0.04, Color("38305e"), true, -1.0, true)
			draw_rect(Rect2(at + Vector2(-0.04, 0.068) * size.y, Vector2(0.08, 0.2) * size.y), Color("38305e"))
		var shut := sin(minf(1.0, 1.0 - lid) * PI) if lid > 0.0 else 0.0
		if shut > 0.0:
			draw_rect(Rect2(0, 0, size.x, size.y * 0.52 * shut), Color("040208"))
			draw_rect(Rect2(0, size.y * (1.0 - 0.52 * shut), size.x, size.y * 0.53), Color("040208"))
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), "%s to blink." % Controls.key("use") if n == 0 else ["", "It's only stars.", "There's a corner of something.", "It's got writing on.", "..."][n], 27, UI.TEXT)
