extends Favor
## Something for the other hand.

func _init() -> void:
	done_ = "Waved to Flo. And to whoever that was"
	steps = [
		{"goal": "See about Flo's other hand", "at": "@Flo", "do": _asked},
		{"goal": "Ask Walt for a right mitten", "at": "@Walt", "do": _walt},
		{"goal": "Take Flo her other mitten", "at": "@Flo", "do": _two},
		{"goal": "Look for Flo, up on the mesa", "at": "look", "dark": true, "wait": "Flo's going up the mesa. Look for something red, after dark, from the end of the street", "do": _wave},
		{"goal": "Tell Flo you saw her", "at": "@Flo", "later": true, "wait": "Flo will be back tomorrow. Tell her what you saw", "do": _saw}]


func opens() -> bool: return G.did("back_mitten")


func guests(extra: Dictionary) -> void: if n() == 3 and not waiting() and not extra.has("Flo"): extra["Flo"] = [] # she's up there


func _asked(id: String) -> void:
	await g.talk([["Flo", "Problem! This hand's got a mitten, and now the OTHER one's jealous!"], ["Flo", "I can only do half a wave. From up there, half a wave looks like you're hailing a taxi."], ["Flo", "Walt's got a whole box of them. He says they're no use to me. He says they're all lefts."]])
	got(id)


func _walt(id: String) -> void:
	await g.talk([["Walt", "I'm up to twenty-six. All lefts. I wrote to the people who made the washer. They wrote back, \"What washer?\""], ["Walt", "I'd give a week's tips to see a right."]])
	var i := await g.ask("Walt", "Go on, then. How do you get a right out of a box of lefts?", ["Turn it inside out.", "Put it on backward.", "Ask the washer nicely."])
	await g.talk([["Walt tries it. His thumb goes out like a small sail.", "Walt tries it. His thumb ends up in the wrong county. He pulls it off by the cuff, and it comes off inside out, and he looks at it.", "You ask. The washer goes around twice, and thinks, and hands you one. It's inside out."][i],
		"He puts it on his other hand. It fits. He has to sit down on the washer.", ["Walt", "Twenty-six. I've had TWENTY-SIX rights."], ["Walt", "Don't tell anybody. Tell Flo. Don't tell anybody else."]])
	got(id, {"how": i})


func _two(id: String) -> void:
	await g.talk([["Flo", "TWO! I've got two! Look! That's a hello, and THAT'S a hello, and that's both of them at once!"], ["Flo", "I'm going right to the top tonight. Look out for me! I'll be the red bit!"]])
	got(id)


func _wave(id: String) -> void:
	await g.talk(["Ten cents. The shutter goes up. There's a lot of dark, and then there's the top of the mesa."])
	await g.play(Far.new({"late": G.did("fifteen")}))
	if G.did("fifteen"): await g.talk(["Behind her two hills put a hand up, one each. They've been practicing.", "Flo hasn't noticed. She's waving at a taxi."])
	else: await g.talk(["You wave. She can't possibly see you. She waves back with both hands.", "And then, a long way behind her, against the stars, something else waves.", "It isn't wearing a mitten.", "The shutter comes down. That's your ten cents."])
	got(id)


func _saw(id: String) -> void:
	await g.talk([["Flo", "Did you SEE me? I saw YOU! You were the size of a crumb! You were a really friendly crumb!"], ["You", "There was somebody behind you."], ["Flo", "Behind me? There isn't a behind me. Behind me's just sky, for about four states."], ["You", "They waved."],
		["Flo", "...Did they have gloves on?"], ["You", "No."], ["Flo", "It's FREEZING up there!"], "She's off up the road before you can say anything. She's back by lunch, with one mitten.", ["Flo", "I've left the other one on the pole at the top. I know it's only the one. But you've got to start somewhere."]])
	g.tip(3.0)
	g.postcard()
	got(id)


## Ten cents' worth, a long way off. Each press is a wave.
class Far extends Mini:
	var waves := 0
	var up := 0.0 # how lately you waved
	var hers := 0.0
	var other := 0.0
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
		if waves >= 3: other = minf(3.4, other + dt * (1.0 if not robot else 9.0))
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
		middle(Vector2(size.x / 2, 61), "There she is. %s to wave." % Controls.key("use") if waves == 0 else "She's seen you!" if waves < 3 else "..." if other < 1.0 else "Hang on.", 27, UI.TEXT)
