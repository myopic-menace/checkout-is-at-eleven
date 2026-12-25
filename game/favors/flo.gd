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
		"@Lou": await g.talk([["Lou", "I wave."], ["You", "It's YOU?"], ["Lou", "That's not hello. That's get down. It's dark, and it's a mesa. Every night this week I've been doing it."], ["Lou", "Last night she blew me a kiss."], ["You", "Do you leave it a count of fifty?"], ["Lou", "I leave it a count of nothing. I'm using both arms and a flashlight."], ["Lou", "There's a cloud goes over the road about then. Always the same cloud. It's got five ends."], ["Lou", "Looks like a glove. Or a right mitten, with ideas. Walt'd know. He's got a box."]])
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

	func _hand(at: Vector2, k: float, c: Color, a: float) -> void:
		var arm := Vector2.from_angle(-PI / 2 + a)
		draw_line(at, at + arm * k, c, k * 0.26, true)
		draw_circle(at + arm * k * 1.12, k * 0.24, c)
		for i in 4: draw_line(at + arm * k * 1.12, at + arm * k * 1.2 + arm.rotated(-0.5 + i * 0.33) * k * 0.34, c, k * 0.09, true)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("08060c"))
		var c := size / 2 + Vector2(0, -6)
		var r := minf(size.y * 0.38, size.x * 0.24)
		var both: Array[Vector2] = [c - Vector2(r * 0.62, 0), c + Vector2(r * 0.62, 0)]
		for q: Vector2 in both: draw_circle(q, r, Color("1c2450"), true, -1.0, true)
		var inside := func(p: Vector2, pad := 6.0) -> bool: return both.any(func(q: Vector2) -> bool: return p.distance_to(q) < r - pad)
		for i in 90:
			var p := c + Vector2(fposmod(sin(i * 12.99) * 4375.5, 1.0) * r * 3.2 - r * 1.6, fposmod(sin(i * 78.23) * 9631.1, 1.0) * r * 1.3 - r)
			if inside.call(p): draw_circle(p, 1.0 + i % 3 * 0.7, Color(1, 0.95, 0.85, 0.35 + 0.35 * sin(t * 2.0 + i)))
		# a long way behind
		var far := c + Vector2(r * 0.78, r * 0.52)
		var rise := smoothstep(0.0, 1.0, other / 1.3)
		for j in 2 if o.get("late", false) else 1:
			var at := far + Vector2(j * r * 0.42, r * 0.05 * j)
			if other > 0.0: _hand(at + Vector2(0, (1.0 - rise) * r * 0.9), r * 0.6, Color("0e1230"), sin(t * 2.2 + j) * 0.24 * rise)
		# hills, cut to the shape of the glass
		for q: Array in [[0.34, "10153a", 0.05, 3.0], [0.46, "0a0c24", 0.03, 5.0]]:
			for i in int(r * 3.3 / 3.0):
				var x := c.x - r * 1.65 + i * 3.0
				var top: float = c.y + r * (q[0] - (0.3 if absf(x - c.x + r * 0.62) < r * 0.52 and q[0] > 0.4 else 0.0) + sin(i * 0.02 * q[3]) * q[2])
				var low := -INF
				for m: Vector2 in both: if absf(x - m.x) < r: low = maxf(low, m.y + sqrt(r * r - (x - m.x) * (x - m.x)))
				if low > top: draw_line(Vector2(x, top), Vector2(x, low), Color(q[1]), 3.4)
		# her
		var f := c + Vector2(-r * 0.62, r * 0.155)
		var k := r * 0.075
		draw_line(f, f - Vector2(0, k * 1.9), Color("e8a040"), k * 0.9, true)
		draw_circle(f - Vector2(0, k * 2.6), k * 0.62, Color("e8b890"))
		for side: float in [-1.0, 1.0]:
			var a := side * (0.5 + sin(t * 11.0) * 0.35 if hers > 0.0 else 2.3)
			var hand := f - Vector2(-side * k * 0.4, k * 1.7) + Vector2.from_angle(-PI / 2 + a) * k * 2.1
			draw_line(f - Vector2(-side * k * 0.4, k * 1.7), hand, Color("e8a040"), k * 0.4, true)
			draw_circle(hand, k * 0.62, Color("ff3a40"))
		var open_ := acos(0.62)
		draw_arc(both[0], r + 3, open_, TAU - open_, 64, Color("2a2034"), 9.0, true)
		draw_arc(both[1], r + 3, open_ - PI, PI - open_, 64, Color("2a2034"), 9.0, true)
		# you
		if up > 0.0: _hand(Vector2(c.x + r * 0.1, size.y * 0.97), size.y * 0.13, Color("3a9a8a"), sin(t * 15.0) * 0.4)
		draw_rect(Rect2(size.x / 2 - 330, 26, 660, 54), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 61), "There she is. %s to wave." % Controls.key("use") if waves == 0 else "She's seen you!" if waves < 3 else "She's counting. %d." % int(count) if count < 50.0 else "Fifty.", 27, UI.TEXT)
