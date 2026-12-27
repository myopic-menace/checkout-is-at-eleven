extends Favor
## Somebody waves back at Flo, and takes a count of fifty to do it.

func _init() -> void:
	done_ = "Waved to Flo. And to whoever takes a count of fifty"
	steps = [
		{"goal": "See who Flo's waving at", "at": "@Flo", "do": _asked},
		{"at": ["@Leon", "@Lou", "@Walt"], "chain": true, "goals": {"@Leon": "Ask Leon if it's him waving back", "@Lou": "Ask Lou who waves back at Flo", "@Walt": "Ask Walt for a right mitten"}, "do": _who},
		{"goal": "Tell Flo who it isn't", "at": "@Flo", "do": _two},
		{"goal": "Look for Flo, up on the mesa", "at": "look", "dark": true, "wait": "Flo's going up the mesa. Look for something red, after dark, from the end of the street", "do": _wave},
		{"goal": "Tell Flo who you saw", "at": "@Flo", "later": true, "wait": "Flo will be back tomorrow. Tell her what you saw", "do": _saw}]


func opens() -> bool: return G.did("back_mitten") and G.day > 8 # not before anybody else has seen it


func guests(extra: Dictionary) -> void: if n() == 3 and not waiting() and not extra.has("Flo"): extra["Flo"] = [] # she's up there


func _asked(id: String) -> void:
	await g.talk([["Flo", "Somebody waves at me! Every night! I get up as far as the bend, and I give the town a wave, and somebody waves back!"], ["You", "That's nice."], ["Flo", "It takes them a count of fifty! I've timed it! I wave, and I wait, and I think, well, that's that. And then up it goes!"],
		["Flo", "Who takes fifty to wave?"], "She shows you her wave. There's a mitten on one hand. The other one's in her armpit.", ["Flo", "And I've only got half a wave to give them. It looks like I'm after a taxi. Ask around! Ask who it is! And see if Walt's got a right!"]])
	got(id)


func _who(id: String) -> void:
	match id:
		"@Leon": await g.talk([["Leon", "At night? I'm in the pool at night. If she's seen something of mine waving, it was a foot."], ["You", "Would it have taken a count of fifty?"], ["Leon", "No. I'm very quick, for a foot."], ["Leon", "It's a funny time to swim, though, when she's up there. The whole pool goes dark for a second. I put it down to owls."], ["Leon", "Lou's up all night. Try Lou."]])
		"@Lou": await g.talk([["Lou", "I wave."], ["You", "It's you?"], ["Lou", "That's not hello. That's get down. It's dark, and it's a mesa. Every night this week I've been doing it."], ["Lou", "Last night she blew me a kiss."], ["You", "Do you leave it a count of fifty?"], ["Lou", "I leave it a count of nothing. I'm using both arms and a flashlight."], ["Lou", "There's a cloud goes over the road about then. Always the same cloud. It's got five ends."], ["Lou", "Looks like a glove. Or a right mitten, with ideas. Walt'd know. He's got a box."]])
		"@Walt":
			await g.talk([["Walt", "I'm up to twenty-six mittens out of that washer. All lefts. I wrote to the people who made it. They wrote back, \"What washer?\""]])
			var i := await g.ask("Walt", "Go on, then. How do you get a right out of a box of lefts?", ["Turn it inside out.", "Put it on backward.", "Ask the washer nicely."])
			await g.talk([["Walt tries it. His thumb goes out like a small sail.", "Walt tries it. His thumb ends up in the wrong county. He pulls it off by the cuff, and it comes off inside out, and he looks at it.", "You ask. The washer goes around twice, and thinks, and hands you one. It's inside out."][i],
				"He puts it on his other hand. It fits. He has to sit down on the washer.", ["Walt", "Twenty-six. I've had twenty-six rights."],
				["You", "Who'd take a count of fifty to wave?"], ["Walt", "Somebody with a very heavy arm."]])
	got(id)


func _two(id: String) -> void:
	await g.talk([["You", "It isn't Leon. And Lou's been telling you to get down."], ["Flo", "But Lou's got such a friendly get down!"], "You give her the other mitten. She puts it on. She does both hands, slowly, to see.", ["Flo", "TWO! That's a hello, and that's a hello!"],
		["Flo", "Right. It's somebody who isn't in a hurry, and isn't Lou. I'm going to the very top tonight, and I'll wave till they come out. You watch, and see where it comes from!"]])
	got(id)


func _wave(id: String) -> void:
	if G.hour < 18.5:
		await g.ui.fade(1.0, 0.4)
		G.hour = 21.0
		g.stage.relight()
		all.again()
		await g.ui.fade(0.0, 0.4)
	await g.talk(["Ten cents. The shutter goes up. There's a lot of dark, and then there's the top of the mesa."])
	await g.play(Far.new({"late": G.did("fifteen")}))
	if G.did("fifteen"): await g.talk(["Behind her two hills have each got a hand up. They've been practicing. They still can't do it in under fifty.", "Flo hasn't seen. She's waving at the town, and wondering who it'll be."])
	else: await g.talk(["Fifty. And a long way behind her, against the stars, something else waves.", "She's got her back to it. She's looking at the town. She's waited every night for the town to wave, and it's never once been the town.", "It isn't wearing a mitten.", "The shutter comes down. That's your ten cents."])
	got(id)


func _saw(id: String) -> void:
	await g.talk([["Flo", "Well? Well? Where did it come from? The diner? Is it Bev?"], ["You", "It was behind you."], ["Flo", "There isn't a behind me. Behind me's just sky, for about four states."], ["You", "They waved."],
		["Flo", "But I only ever saw the shadow go up! On the road! I thought that was how you all did it!"], "She thinks about it. You can see it go all the way around.", ["Flo", "...Did they have gloves on?"], ["You", "No."], ["Flo", "It's freezing up there!"],
		"She's off up the road before you can say anything. She's back by lunch, with one mitten.", ["Flo", "I've left the other one on the pole at the top. I know it's only the one. But you've got to start somewhere."]])
	g.tip(8.0)
	g.postcard()
	if G.did("fifteen"): await g.talk([["Flo", "And I faced the right way this time! I gave it both arms! I got two back!"]])
	else: await g.talk([["Flo", "And I counted, while I was up there. I faced the right way, this time."], ["You", "Fifty?"], ["Flo", "Forty-six."]])
	got(id)


func pressed(id: String) -> bool:
	if id != "@Flo" or not over() or int(st().day) == all.today() or st().get("said", false): return false
	G.flags.favors[key]["said"] = true
	await g.talk([["Flo", "Lou came up the mesa last night! All the way! To tell me to get down in person!"], ["You", "And did you?"], ["Flo", "We had to wait! We were at forty-one!"]])
	return true


## Ten cents' worth, a long way off. Each press is a wave.
class Far extends Mini:
	var waves := 0
	var up := 0.0 # how lately you waved
	var hers := 0.0
	var other := 0.0
	var count := 0.0 # to fifty
	var idle := 0.0

	func own_way() -> bool: return false
	func auto() -> void: if up <= 0.0: _wave()

	func _wave() -> void:
		waves += 1
		up = 0.8
		idle = 0.0
		hers = 2.2
		Sound.play("whoosh", -14.0, 1.0 + waves * 0.1)

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if up <= 0.0 and waves < 4: _wave()

	func step(dt: float) -> void:
		up = maxf(0.0, up - dt)
		hers = maxf(0.0, hers - dt)
		if waves >= 3: count = minf(50.0, count + dt * (4.0 + count * 0.35) * (1.0 if not robot else 9.0))
		if count >= 50.0 and other <= 0.0: Sound.play("whoosh", -16.0, 0.8) # that isn't either of you
		if count >= 50.0: other = minf(3.4, other + dt * (1.0 if not robot else 9.0))
		if other >= 3.4: end(1.0)

	func _hand(at: Vector2, k: float, a: float) -> void:
		var arm := Vector2.from_angle(-PI / 2 + a)
		var skin := Small3.own("skin")
		var top := Small3.own("top")
		draw_line(at, at + arm * k * 0.86, top.darkened(0.3), k * 0.34, true)
		draw_line(at + arm.orthogonal() * k * 0.03, at + arm * k * 0.86 + arm.orthogonal() * k * 0.03, top, k * 0.24, true)
		for pass_ in 2: # the edge of it, and then it
			var c := skin.darkened(0.3) if pass_ == 0 else skin
			var more := k * 0.03 * (1 - pass_)
			draw_line(at + arm * k * 0.84, at + arm * k * 1.1, c, k * 0.18 + more * 2, true)
			for i in 4:
				var tip := at + arm * k * 1.2 + arm.rotated(-0.5 + i * 0.33) * k * 0.34
				draw_line(at + arm * k * 1.12, tip, c, k * 0.1 + more * 2, true)
				draw_circle(tip, k * 0.05 + more, c, true, -1.0, true)
			draw_line(at + arm * k * 1.05, at + arm * k * 1.2 - arm.orthogonal() * k * 0.34, c, k * 0.1 + more * 2, true)
			draw_circle(at + arm * k * 1.12, k * 0.21 + more, c, true, -1.0, true)

	## Everything that isn't in one or the other of them.
	func _round(both: Array[Vector2], r: float) -> void:
		var up := PackedVector2Array([Vector2.ZERO])
		var down := PackedVector2Array([Vector2(0, size.y)])
		var x0 := both[0].x - r
		var x1 := both[1].x + r
		for i in 129:
			var x := lerpf(x0, x1, i / 128.0)
			var h := 0.0
			for q: Vector2 in both: h = maxf(h, sqrt(maxf(0.0, r * r - (x - q.x) * (x - q.x))))
			up.append(Vector2(x, both[0].y - h + 0.5))
			down.append(Vector2(x, both[0].y + h - 0.5))
		up.append(Vector2(size.x, both[0].y))
		down.append(Vector2(size.x, both[0].y))
		up.append(Vector2(size.x, 0))
		down.append(size)
		up.insert(1, Vector2(0, both[0].y))
		down.insert(1, Vector2(0, both[0].y))
		for l: PackedVector2Array in [up, down]: draw_colored_polygon(l, Color("08060c"))

	func _draw() -> void:
		var c := size / 2 + Vector2(0, -6)
		var r := minf(size.y * 0.38, size.x * 0.24)
		var both: Array[Vector2] = [c - Vector2(r * 0.62, 0), c + Vector2(r * 0.62, 0)]
		RealSets8.way_off(self, c, r, smoothstep(0.0, 1.0, other / 1.3))
		_round(both, r)
		var open_ := acos(0.62)
		draw_arc(both[0], r + 3, open_, TAU - open_, 64, Color("2a2034"), 9.0, true)
		draw_arc(both[1], r + 3, open_ - PI, PI - open_, 64, Color("2a2034"), 9.0, true)
		# you
		if up > 0.0: _hand(Vector2(c.x + r * 0.1, size.y * 0.97), size.y * 0.13, sin(t * 15.0) * 0.4)
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), "There she is. %s to wave." % Controls.key("use") if waves == 0 else "She's seen you!" if waves < 3 else "She's counting. %d." % int(count) if count < 50.0 else "Fifty.", 27, UI.TEXT)
