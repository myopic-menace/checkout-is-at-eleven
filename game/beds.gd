class_name Beds
## Making the bed, which is how every dream ends. There's more than one way to do it, and it's always that bed's own blanket.

const WAYS := ["corners", "lumps", "shake", "chase", "pair", "sweep", "roll"]
const FOUND := ["It's a sock. It's always a sock.", "It's a slipper. It looks relieved.", "It's a tennis ball, and it's still warm.", "It's a TV remote. Nobody's got that TV.", "It's a cookie, with one bite out. You leave it. It isn't yours.", "It's another, smaller blanket.",
	"It's a hot water bottle. It's gone cold, waiting.", "It's half a crossword. Seven across is \"nap\".", "It's an egg timer. It goes ding, and looks embarrassed.", "It's the other pillow. It had wanted to see what it was like."]


## Every dream's got its own: [the way it's made, another for when that's the one you've just done, what it says when it's right].
const OWN := {
	"breakfast": ["sweep", "shake", "Not a crumb."], "dog": ["chase", "lumps", "Good bed."], "luggage": ["corners", "roll", "Packed."],
	"laundry": ["shake", "corners", "Fresh."], "phones": ["chase", "lumps", "It's for you."], "opera": ["roll", "pair", "Bravo."],
	"tide": ["lumps", "pair", "High and dry."], "train": ["corners", "chase", "All aboard."], "jelly": ["lumps", "shake", "It's set."],
	"mountain": ["shake", "lumps", "Fresh snow."], "roller": ["roll", "pair", "Smooth."], "gameshow": ["chase", "roll", "You've won it."],
	"weather": ["shake", "sweep", "Bright spells."], "museum": ["sweep", "corners", "Please do touch."], "library": ["corners", "lumps", "The end."],
	"exam": ["sweep", "corners", "Full credit."], "cake": ["lumps", "sweep", "Iced."], "socks": ["chase", "pair", "A pair."],
	"clock": ["pair", "corners", "Right on time."], "beacon": ["shake", "lumps", "All clear."], "balloon": ["corners", "shake", "Hot off the press."],
	"orbit": ["shake", "roll", "Touchdown."], "choir": ["pair", "corners", "In tune."], "garden": ["sweep", "corners", "Raked."],
	"golf": ["roll", "lumps", "Under par."], "lift": ["pair", "roll", "Going down."], "pears": ["pair", "chase", "Ripe."],
	"china": ["pair", "lumps", "Not a chip."], "quarry": ["lumps", "roll", "Best white."], "bag": ["shake", "shake", "Snug."],
	# the cabins, and the evenings after
	"light": ["pair", "shake", "Safe home."], "tuesday": ["corners", "sweep", "That's Tuesday done."], "general": ["corners", "roll", "At ease."],
	"fog": ["shake", "lumps", "It's lifted."], "traffic": ["roll", "corners", "Green."], "balloons": ["chase", "shake", "Up, up."],
	"umbrella": ["shake", "corners", "Dry."], "echo": ["pair", "shake", "Perfect. Perfect."], "snowman": ["lumps", "shake", "Crisp."],
	"moon": ["pair", "shake", "Full."], "sea": ["lumps", "pair", "Calm."], "winter": ["shake", "lumps", "No footprints."]}
## What's under the covers, where it's got to be something in particular.
const UNDER := {"dog": "It's a tennis ball, and it's still warm.", "phones": "It's a phone. It's been trying to reach you.", "train": "It's a ticket. It's good for one more stop.", "gameshow": "It's tonight's star prize! It's a sock!",
	"socks": "It's the left one. The right one's in there somewhere, being brave.", "pears": "It's a pear. No charge.", "balloons": "It's a very small balloon. It says again. Again."}
## What there is to sweep off it: [what colors, how big, what it's called].
const BITS := {"breakfast": [["d89850", "f0c880", "a86030"], 9.0, "crumbs"], "exam": [["f0a0b0", "e07a90", "c8c0c0"], 8.0, "eraser dust"], "garden": [["5a8a40", "8a6a3a", "c89a3a"], 12.0, "leaves"], "cake": [["fff4f0", "ffb0c0", "f0e0a0"], 10.0, "icing"],
	"weather": [["e8f4ff", "c0dcf4", "ffffff"], 10.0, "hail"], "museum": [["b0a898", "8a8278", "c8c0b0"], 10.0, "dust"]}


## What moves a hand about.
static func by_hand() -> String: return Controls.key("move") if Controls.pad else "the mouse, or %s" % Controls.key("move")


## This dream's way to do it, or its other one if that's what you did last. If you've made it before, one good shake does it, unless you'd rather take your time.
static func make(who: String, key := "", colour := "d8506a") -> Mini:
	var n := int(G.flags.get("tucked", 0))
	G.flags["tucked"] = n + 1
	var o := {"who": who, "c": colour, "motif": absi(hash(key)) % 5 if key != "" else 0, "found": n / WAYS.size() + absi(hash(key)) % 3, "key": key}
	if OWN.has(key): o["done"] = OWN[key][2]
	if Settings.quick_bed and key != "" and G.did("dream_" + key): return Quick.new(o)
	var way: String = OWN[key][0] if OWN.has(key) else WAYS[n % WAYS.size()]
	if way == G.flags.get("last_bed", ""): way = OWN[key][1] if OWN.has(key) else WAYS[(n + 1) % WAYS.size()]
	G.flags["last_bed"] = way
	return of(way, o)


static func of(way: String, o := {}) -> Mini:
	o["way"] = way
	return Small.Bed.new(o) if way == "corners" else Tuck.new(o)


## The bed, and the room it's in: see real_bed.gd. `lift` says how far any part of the blanket's been moved, in dots, `mess` from 1 to 0 is how
## rumpled it is, and `out` is how much of it's been put on.
static func paint(m: Mini, c: Vector2, mess: float, lift: Callable, out := 1.0) -> Real: return RealBed.paint(m, c, mess, lift, out)


## One you've made before. It's up in the air already: one press, and down it comes.
class Quick extends Mini:
	var gone := -1.0 # how far down it's got

	func party() -> Array: return ["feather", Color("fffaf0")]
	func auto() -> void: _let_go()

	func _let_go() -> void:
		if ended or gone >= 0.0: return
		gone = 0.0
		Sound.play("flutter", -4.0)

	func step(dt: float) -> void:
		if gone < 0.0 or gone >= 1.0: return
		gone = minf(1.0, gone + dt * 2.6)
		if gone >= 1.0:
			Sound.play("chime", -4.0)
			end(1.0, 0.65 if not robot else 0.0)

	func _input(e: InputEvent) -> void:
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_let_go()

	func _draw() -> void:
		fit(Vector2(1280, 790))
		var c := size / 2 + Vector2(0, 20)
		var up := 1.0 - maxf(0.0, gone) * maxf(0.0, gone)
		Beds.paint(self, c, up * 0.5, func(u: float, v: float) -> Vector2: return Vector2(0, -up * (sin(u * PI) * 96.0 + 26.0) * (0.4 + v * 0.6) + sin(u * 9.0 + t * 5.0) * 8.0 * up))
		stand_out(Vector2(c.x, c.y - 300), "Make the bed", 58, UI.PINK, Kit.neon)
		if gone >= 1.0: stand_out(Vector2(c.x, c.y + 60), o.get("done", "Perfect."), 74, Color("fff0dc"), Kit.neon)
		middle(Vector2(c.x, c.y + 336), "You've done this one before. Let go: %s" % Controls.key("use"), legible(21), UI.TEXT)


## The other ways. "lumps": smooth it with your hand. "shake": send it up, and catch it as it lands. "chase": there's something under it.
## "sweep": it's got bits on, and they go over the side. "roll": it comes off a roll, and wants stopping at the foot.
## "pair": somebody's got the other side. "all": the last one, with everybody round it.
class Tuck extends Mini:
	const ROUND := [["Maureen", 0], ["Otis", 1], ["Mae", 2], ["Walt", 3], ["Doris", 0], ["Kit", 1], ["Pim", 2], ["Nell", 3]]
	var hand := Vector2(0, 40)
	var lumps: Array = [] # [where, how big, whether it's got a slide left in it]
	var done := 0.0 # from nothing to 1
	var n := 0
	var clock := 0.0
	var hers := 0.0
	var mine := 0.0
	var pull := 0.0
	var miss := 0.0
	var run_ := Vector2.RIGHT
	var shy := 0.0
	var _auto := 0.0
	var bits: Array = [] # [where, which way it's going, colour, how big, how far it's fallen]
	var out := 0.0 # how much of it's been rolled out
	var pace := 0.0
	var push := false # with a mouse
	var _was := Vector2(0, 40)
	const FOOT := 0.88 # near enough to the end

	func teach() -> Array: return [{"lumps": "Push every lump flat with your hand: %s.", "chase": "Something's under there. Get your hand on it wherever it goes: %s.", "pair": "Somebody's got the other side. Keep your dot in their ring: %s.", "sweep": "Push it all off over the side: %s.",
			"shake": "It goes up, and it comes down. Press {use} each time it lands.", "roll": "Hold {use} and it rolls out. Let go by about halfway: it keeps going on its own.", "all": "The arrow says which way your corner wants to go. Pull it that way: {move}."}[str(o.way)].replace("%s", Beds.by_hand())]

	func party() -> Array: return ["feather", Color("fffaf0")]
	func begin() -> void:
		match str(o.way):
			"sweep":
				var kind: Array = Beds.BITS.get(o.get("key", ""), Beds.BITS.museum)
				for i in 13: bits.append([Vector2(-170 + (i * 97) % 341, 2 + (i * 53) % 141) + Vector2(randf_range(-14, 14), randf_range(-10, 10)), Vector2.ZERO, Color(kind[0][i % 3]), kind[1] * randf_range(0.85, 1.25), 0.0])
			"lumps":
				hand = Vector2(-215, 175) # clear of all of them, or it starts without you
				_was = hand
				for i in 5: lumps.append([Vector2([-170, -60, 60, 165, 0][i], [20, 120, 10, 105, 70][i]) + Vector2(randf_range(-22, 22), randf_range(-18, 18)), 1.0, i % 2 == 1])
			"chase": lumps.append([Vector2(120, 60), 1.0, false])

	func _busy_hand() -> bool: return o.way in ["lumps", "chase", "sweep"]

	func finish(wait: float) -> void:
		if ended: return
		done = 1.0
		Sound.play("chime", -4.0)
		end(1.0, wait if not robot else 0.0)

	func auto() -> void:
		_auto += 1
		match str(o.way):
			"lumps", "chase": if not lumps.is_empty(): hand = hand.move_toward(lumps[0][0], 40.0)
			"shake": if _low(): _flap()
			"sweep": for b: Array in bits: if b[4] == 0.0:
				b[1] = Vector2(signf(b[0].x) * 900.0, 0)
				return
			"roll": pace = 0.6 if out < FOOT else 0.0
			"pair": mine = hers
			"all": if int(_auto) % 3 == 0: _tug(ROUND[mini(n, 7)][1])

	func step(dt: float) -> void:
		clock += dt
		pull = maxf(0.0, pull - dt * 3.0)
		miss = maxf(0.0, miss - dt * 2.0)
		if ended: return
		var s := Controls.stick() if not robot else Vector2.ZERO
		match str(o.way):
			"lumps":
				hand = (hand + s * dt * 520.0).clamp(Vector2(-235, -50), Vector2(235, 185))
				for l: Array in lumps.duplicate():
					if l[0].distance_to(hand) > Settings.by(78.0, 62.0): continue
					if l[2] and l[1] < 0.7: # there's always one
						l[2] = false
						l[0] = (Vector2(-l[0].x, l[0].y) + Vector2(randf_range(-40, 40), 0)).clamp(Vector2(-190, 0), Vector2(190, 150))
						Sound.play("squeak", -12.0)
						continue
					l[1] -= dt * 2.2
					if int(clock * 8.0) != int((clock - dt) * 8.0): Sound.play("rustle", -14.0, 1.1)
					if l[1] <= 0.0:
						lumps.erase(l)
						n += 1
						Sound.play("rustle", -4.0, 0.9 + n * 0.06)
				done = n / 5.0
				if lumps.is_empty(): finish(0.8)
			"chase":
				hand = (hand + s * dt * 520.0).clamp(Vector2(-235, -50), Vector2(235, 185))
				if lumps.is_empty(): return
				var l: Array = lumps[0]
				shy = maxf(0.0, shy - dt)
				var away: Vector2 = l[0] - hand
				if away.length() < 190.0 or shy > 0.0: run_ = run_.slerp(away.normalized() if away.length() > 1.0 else Vector2.RIGHT, minf(1.0, dt * 5.0)).normalized()
				var fast := minf(430.0, Settings.by(220.0, 350.0)) * clampf(1.4 - clock / 40.0, 0.55, 1.0) * (1.0 if shy <= 0.0 else 1.9)
				l[0] += run_ * fast * dt * (1.0 if away.length() < 230.0 or shy > 0.0 else 0.25)
				if absf(l[0].x) > 200.0: run_ = Vector2(-signf(l[0].x) * 0.7, signf(75.0 - l[0].y) * 0.7)
				if l[0].y < 0.0 or l[0].y > 150.0: run_ = Vector2(signf(-l[0].x) * 0.7 if absf(l[0].x) > 60.0 else run_.x, signf(75.0 - l[0].y) * 0.7)
				l[0] = l[0].clamp(Vector2(-202, -2), Vector2(202, 152))
				if shy <= 0.0 and l[0].distance_to(hand) < Settings.by(66.0, 52.0):
					n += 1
					done = n / 3.0
					pull = 1.0
					if n == 3:
						lumps.clear()
						Sound.play("pop")
						finish(1.9)
					else:
						shy = 0.7
						Sound.play("squeak", -4.0, 1.0 + n * 0.15)
			"shake":
				pass
			"sweep":
				hand = (hand + s * dt * 620.0).clamp(Vector2(-285, -70), Vector2(285, 215))
				_sweep(dt)
			"roll":
				if miss > 0.0: # it's off the end, and being wound back
					out = move_toward(out, 0.55, dt * 0.9)
					pace = 0.0
					return
				var go := maxf(s.y, 1.0 if push or Input.is_action_pressed("g_use") and not robot else 0.0)
				pace = maxf(0.0, pace + (go * Settings.by(0.8, 1.15) - pace * 1.5) * dt)
				if go <= 0.0 and pace < 0.03: pace = 0.0
				out += pace * dt
				if pace > 0.05 and int(out * 22.0) != int((out - pace * dt) * 22.0): Sound.play("rustle", -14.0, 0.8 + pace * 0.5)
				if out > 1.0:
					out = 1.0
					miss = 2.0
					Sound.play("thump", -6.0)
				elif out >= FOOT and pace <= 0.0:
					n += 1
					if n == 2: finish(1.0)
					else:
						done = 0.5
						out = 0.0
						Sound.play("good", -8.0)
			"pair":
				hers = sin(clock * 0.9 + 0.4) * 0.6 + sin(clock * 1.7) * 0.32
				mine = clampf(mine + s.y * dt * 2.6, -1.0, 1.0)
				var near := absf(mine - hers) < Settings.by(0.42, 0.3)
				done = clampf(done + (dt / 3.4 if near else -dt / 12.0), 0.0, 1.0)
				if near and int(clock * 4.0) != int((clock - dt) * 4.0): Sound.play("rustle", -16.0, 0.9 + done * 0.4)
				if done >= 1.0: finish(0.8)

	## They go the way they're pushed, and over the side they go.
	func _sweep(dt: float) -> void:
		var going := (hand - _was) / maxf(dt, 0.001)
		_was = hand
		for b: Array in bits:
			if b[4] > 0.0:
				b[4] += dt * 2.4
				b[0] += b[1] * dt + Vector2(0, 240.0 * b[4] * dt)
				continue
			var off: Vector2 = b[0] - hand
			var near := Settings.by(62.0, 50.0)
			if off.length() < near:
				var way := (off.normalized() + going.limit_length(600.0) / 500.0).normalized() if off.length() > 1.0 else Vector2.DOWN
				b[1] = way * maxf(260.0, going.length() * 0.8)
			b[0] += b[1].limit_length(900.0) * dt
			b[1] *= exp(-dt * 5.0)
			b[0].y = maxf(b[0].y, -40.0) # not up under the pillows
			if absf(b[0].x) > 246.0 or b[0].y > 190.0:
				b[4] = 0.01
				n += 1
				Sound.play("pick", -12.0, 0.9 + n * 0.04)
		bits = bits.filter(func(b: Array) -> bool: return b[4] < 1.0)
		done = n / 13.0
		if n >= 13: finish(0.9)

	## Where it's got to on its way up and down again.
	func _t_up() -> float: return sin(clock * Settings.by(2.1, 2.9))
	func _high() -> float: return absf(_t_up())
	func _low() -> bool: return _high() < Settings.by(0.42, 0.32)

	func _flap() -> void:
		if ended: return
		if _low():
			n += 1
			done = n / 4.0
			clock = 0.18 # and up it goes
			pull = 1.0
			Sound.play("flutter", -4.0, 0.9 + n * 0.07)
			if n == 4: finish(1.0)
		else:
			miss = 1.0
			Sound.play("bonk", -12.0)

	func _tug(way: int) -> void:
		if ended or n >= ROUND.size(): return
		if ROUND[n][1] != way:
			miss = 1.0
			Sound.play("bonk", -12.0)
			return
		n += 1
		done = n / 8.0
		pull = 1.0
		Sound.play("rustle", -3.0, 0.8 + n * 0.06)
		if n == ROUND.size(): finish(1.6)

	func _input(e: InputEvent) -> void:
		if ended: return
		var mid := size / 2 + Vector2(0, 20)
		if o.way == "all":
			for i in 4:
				if e.is_action_pressed("g_" + Small.WAYS[i][0]):
					get_viewport().set_input_as_handled()
					_tug(i)
					return
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				var d: Vector2 = under(e.position) - mid
				_tug((1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) else (2 if d.y > 0 else 0))
		elif o.way == "roll":
			if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT: push = e.pressed
		elif o.way == "shake":
			if pressed(e):
				get_viewport().set_input_as_handled()
				_flap()
		elif e is InputEventMouseMotion:
			if o.way == "pair": mine = clampf((under(e.position).y - mid.y - 70.0) / 110.0, -1.0, 1.0)
			elif o.way == "sweep": hand = (under(e.position) - mid).clamp(Vector2(-285, -70), Vector2(285, 215))
			else: hand = (under(e.position) - mid).clamp(Vector2(-235, -50), Vector2(235, 185))

	func _draw() -> void:
		fit(Vector2(1280, 790))
		var c := size / 2 + Vector2(0, 20)
		var up := _high() if o.way == "shake" and not ended else 0.0
		var flat := out if n < 2 else 1.0
		var lift := func(u: float, v: float) -> Vector2:
			var by := Vector2.ZERO
			if o.way == "shake": by.y = -up * (sin(u * PI) * 120.0 + 22.0) * (0.35 + v * 0.65) + sin(u * 9.0 + clock * 8.0) * 9.0 * up
			if o.way == "pair": by.y = (lerpf(hers, mine, u) * 46.0 + sin(u * PI) * absf(hers - mine) * 34.0 - 52.0) * (1.0 - done) # they've both got hold of it
			for l: Array in lumps: by.y -= _bump(Vector2(lerpf(-250, 250, u), lerpf(-56, 194, v)), l)
			return by
		var top: String = o.get("c", "d8506a")
		if o.way == "roll" and n == 0: o["c"] = "bcd4e0" # the sheet goes on first
		var r := Beds.paint(self, c, (1.0 - done) * (0.9 if o.way in ["lumps", "all"] else 0.0 if o.way == "roll" else 0.35), lift, flat if o.way == "roll" else 1.0)
		if o.way == "roll":
			RealBed.roll(r, flat, Color(o.c), FOOT, n >= 2)
			if n < 2: for q: float in [-1.0, 1.0]: Small.arrow(self, Vector2(c.x + q * 300, c.y - 56.0 + FOOT * 250.0 + 13), Vector2(-q, 0), 13, UI.TEAL)
		o["c"] = top
		if o.way == "sweep" and (r.parts.has("bits") or not bits.is_empty()): RealBed.bits(r, bits)
		if _busy_hand():
			var under_ := 0.0
			for l: Array in lumps: under_ += _bump(hand, l)
			RealBed.hand(r, hand, under_ * RealBed.DOT / r.cs)
			r.parts.hand.visible = not ended
		if o.way == "all": _come(r)
		stand_out(Vector2(c.x, c.y - 300), "Make the bed" if o.way != "all" else "Everybody take a corner", 58, UI.PINK, Kit.neon)
		var says := ""
		match str(o.way):
			"lumps": says = "Smooth the lumps out: %s" % Beds.by_hand()
			"chase": says = "There's something under it. Pat it: %s" % Beds.by_hand()
			"shake": says = "Give it a shake each time it lands: %s" % Controls.key("use")
			"pair": says = "Keep your side level with theirs: %s" % Beds.by_hand()
			"sweep": says = "Sweep the %s off: %s" % [Beds.BITS.get(o.get("key", ""), Beds.BITS.museum)[2], Beds.by_hand()]
			"roll": says = "It's gone off the end. Wind it back." if miss > 0.0 else "Hold %s to roll it out. Let go by about halfway." % Controls.key("use")
			"all": says = "Pull the way the arrow points: %s" % Controls.key("move")
		if o.way == "pair":
			for q: Array in [[-1.0, hers, UI.AMBER], [1.0, mine, UI.TEAL]]:
				var at := c + Vector2(q[0] * 262, 60 + q[1] * 110)
				draw_line(c + Vector2(q[0] * 262, -60), c + Vector2(q[0] * 262, 180), Color(1, 1, 1, 0.14), 6)
				if q[0] > 0: draw_arc(c + Vector2(262, 60 + hers * 110), 27, 0, TAU, 32, UI.AMBER, 4) # where theirs is
				draw_circle(at, 22, q[2])
				draw_circle(at, 22, Color(0.06, 0.03, 0.09), false, 4)
			var name_ := str(o.get("who", ""))
			stand_out(c + Vector2(-292, 226), Cast.called(name_) if name_ != "" else "Them", legible(21), UI.AMBER)
			middle(c + Vector2(292, 226), "You", legible(21), UI.TEAL)
		if o.way == "shake" and not ended:
			var at := c + Vector2(0, 74)
			draw_circle(at, 34, Color(0.06, 0.03, 0.09, 0.8))
			draw_arc(at, 34, 0, TAU, 32, UI.TEAL if _low() else UI.PINK if miss > 0.0 else UI.DIM, 5)
			draw_arc(at, 34 + up * 60.0, 0, TAU, 40, Color(1, 1, 1, 0.5), 3)
			middle(at + Vector2(0, 9), Controls.key("use") if Controls.key("use").length() < 6 else "!", 25, UI.TEXT, Kit.bold)
		if o.way == "all": _everybody(c)
		elif ended: stand_out(Vector2(c.x, c.y + 60), o.get("done", "Perfect.") if o.way != "chase" else "Got it.", 74, Color("fff0dc"), Kit.neon)
		if ended and o.way == "chase":
			says = Beds.UNDER[o.key] if Beds.UNDER.has(o.get("key", "")) else Beds.FOUND[int(o.get("found", 0)) % Beds.FOUND.size()]
		var of: int = {"lumps": 5, "chase": 3, "shake": 4, "all": 8, "roll": 2}.get(o.way, 0)
		for i in of: draw_circle(Vector2(c.x + (i - (of - 1) / 2.0) * 30, c.y + 298), 8, UI.TEAL if i < n else Color(1, 1, 1, 0.2))
		if of == 0: bar(Vector2(c.x - 120, c.y + 290), 240, done, UI.TEAL)
		middle(Vector2(c.x, c.y + 336), says, legible(21), UI.TEXT)

	## How far something under the blanket holds it up, there.
	func _bump(at: Vector2, l: Array) -> float:
		var wob := Vector2(sin(clock * 23.0), cos(clock * 19.0)) * (4.0 if o.way == "chase" else 0.0)
		return exp(-(at - l[0] - wob).length_squared() / 2400.0) * 62.0 * l[1]

	## Two to a side, and each of them comes in when it's their turn.
	func _place(i: int) -> Vector2:
		var way: Vector2 = Small.WAYS[ROUND[i][1]][1]
		var side := -1.0 if i < 4 else 1.0
		return Vector2(side * 455, -96.0 if way.y < 0 else 270.0) if way.x == 0.0 else Vector2(way.x * (352.0 + side * 12.0), 130 + side * 58)

	func _come(r: Real) -> void:
		for i in ROUND.size():
			var at := _place(i)
			var id := "at%d" % i
			if i <= n and not r.parts.has(id):
				var to := r.at(at)
				r.parts[id] = r.who(ROUND[i][0], Vector3(to.x, RealBed.FLOOR, r.at(at, RealBed.FLOOR).z), rad_to_deg(atan2(-to.x, 0.3 - to.z)), "stand")
			if r.parts.get(id) != null: r.parts[id].pose = "cheer" if ended else "push" if i < n else "stand"

	func _everybody(c: Vector2) -> void:
		for i in ROUND.size():
			var way: Vector2 = Small.WAYS[ROUND[i][1]][1]
			if i == n and not ended:
				var to := c + Vector2(way.x * 205, way.y * 112 + 62)
				draw_circle(to, 46, Color(0.06, 0.03, 0.09, 0.9))
				draw_arc(to, 46, 0, TAU, 40, UI.TEAL if miss <= 0.0 else UI.PINK, 4)
				Small.arrow(self, to + Vector2(sin(miss * 40.0) * 10.0 * miss, 0), way, 25, UI.TEAL if miss <= 0.0 else UI.PINK)
		if ended: stand_out(Vector2(c.x, c.y + 80), "Room for everybody.", 60, Color("fff0dc"), Kit.neon)
