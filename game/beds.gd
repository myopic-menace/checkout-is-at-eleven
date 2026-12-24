class_name Beds
## Making the bed, which is how every dream ends. There's more than one way to do it, and it's always that bed's own blanket.

const WAYS := ["corners", "lumps", "shake", "chase", "pair"]
const FOUND := ["It's a sock. It's always a sock.", "It's a slipper. It looks relieved.", "It's a tennis ball, and it's still warm.", "It's a TV remote. Nobody's got that TV.", "It's a cookie, with one bite out. You leave it. It isn't yours.", "It's another, smaller blanket.",
	"It's a hot water bottle. It's gone cold, waiting.", "It's half a crossword. Seven across is \"nap\".", "It's an egg timer. It goes ding, and looks embarrassed.", "It's the other pillow. It had wanted to see what it was like."]


## The next way to do it, so it's not the same one twice running. The first ever is the plain one.
static func make(who: String, key := "", colour := "d8506a") -> Mini:
	var n := int(G.flags.get("tucked", 0))
	G.flags["tucked"] = n + 1
	var o := {"who": who, "c": colour, "motif": absi(hash(key)) % 5 if key != "" else 0, "found": n / WAYS.size() + absi(hash(key)) % 3}
	return of(WAYS[n % WAYS.size()], o)


static func of(way: String, o := {}) -> Mini:
	o["way"] = way
	return Small.Bed.new(o) if way == "corners" else Tuck.new(o)


## The bed, from above: a frame, a sheet, two pillows and what's on top. `lift` says how far any part of it's been moved, `mess` from 1 to 0 is how rumpled.
static func paint(m: Mini, c: Vector2, mess: float, lift: Callable) -> void:
	var w := Vector2(250, 190)
	var top := Color(str(m.o.get("c", "d8506a")))
	m.draw_rect(Rect2(c - w - Vector2(14, 34), w * 2 + Vector2(28, 48)), Color("5a3a2c"))
	m.draw_rect(Rect2(c - w, w * 2), Color("efe6d4"))
	for q: float in [-1.0, 1.0]:
		var pil := Rect2(c.x + q * 118 - 92, c.y - 172 + sin(q * 3.0) * 26 * mess, 184, 84)
		m.draw_rect(pil, Color("fffaf0"))
		m.draw_rect(pil, Color("c8b8b0"), false, 3)
	if m is Small.Bed: m.over_it(c) # whoever's in it
	var at := func(u: float, v: float) -> Vector2: # u across and v down, from 0 to 1
		var x := lerpf(-240 - v * 22, 240 + v * 22, u)
		return c + Vector2(x, lerpf(-56 + sin(u * 21.6 + 1.0) * 34 * mess, 194 + sin(u * 31.0) * 26 * mess, v)) + lift.call(u, v)
	var light := top.lightened(0.34) if top.get_luminance() < 0.62 else top.darkened(0.22)
	for i in 24:
		for j in 6:
			var a := i / 24.0
			var b := j / 6.0
			var col := top
			match int(m.o.get("motif", 0)):
				1: if (i / 3 + j) % 2 == 0: col = top.lerp(light, 0.45) # checks
				2: if i % 6 < 2: col = top.lerp(light, 0.6) # stripes, up and down
				4: col = top.lerp([light, Color("f4e8d0"), top.darkened(0.2), Color("7ab0b8")][(i / 4 * 7 + j / 2 * 3) % 4], 0.45) # odds and ends
			m.draw_colored_polygon(PackedVector2Array([at.call(a, b), at.call(a + 1 / 24.0, b), at.call(a + 1 / 24.0, b + 1 / 6.0), at.call(a, b + 1 / 6.0)]), col)
	if int(m.o.get("motif", 0)) == 0:
		for k in 5:
			var l := PackedVector2Array()
			for i in 21: l.append(at.call(0.03 + i * 0.047, 0.17 + k * 0.17))
			m.draw_polyline(l, light if k % 2 else top.lerp(light, 0.5), 9)
	elif int(m.o.get("motif", 0)) == 3:
		for i in 9: for j in 4: m.draw_circle(at.call(0.08 + i * 0.105, 0.14 + j * 0.24 + (i % 2) * 0.08), 9, light)
	var edge := PackedVector2Array()
	for i in 25: edge.append(at.call(i / 24.0, 0.0))
	m.draw_polyline(edge, light, 5)


## The other ways. "lumps": smooth it with your hand. "shake": send it up, and catch it as it lands. "chase": there's something under it.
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

	func begin() -> void:
		match str(o.way):
			"lumps": for i in 5: lumps.append([Vector2([-170, -60, 60, 165, 0][i], [20, 120, 10, 105, 70][i]) + Vector2(randf_range(-22, 22), randf_range(-18, 18)), 1.0, i % 2 == 1])
			"chase": lumps.append([Vector2(120, 60), 1.0, false])

	func _busy_hand() -> bool: return o.way in ["lumps", "chase"]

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
				var fast := Settings.by(220.0, 350.0) * (1.0 if shy <= 0.0 else 1.9)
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
				if _t_up() < 0.0: miss = maxf(miss, 0.0)
			"pair":
				hers = sin(clock * 0.9 + 0.4) * 0.6 + sin(clock * 1.7) * 0.32
				mine = clampf(mine + s.y * dt * 2.6, -1.0, 1.0)
				var near := absf(mine - hers) < Settings.by(0.42, 0.3)
				done = clampf(done + (dt / 3.4 if near else -dt / 12.0), 0.0, 1.0)
				if near and int(clock * 4.0) != int((clock - dt) * 4.0): Sound.play("rustle", -16.0, 0.9 + done * 0.4)
				if done >= 1.0: finish(0.8)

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
		elif o.way == "shake":
			if pressed(e):
				get_viewport().set_input_as_handled()
				_flap()
		elif e is InputEventMouseMotion:
			if o.way == "pair": mine = clampf((under(e.position).y - mid.y - 70.0) / 110.0, -1.0, 1.0)
			else: hand = (under(e.position) - mid).clamp(Vector2(-235, -50), Vector2(235, 185))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.09, 0.72))
		fit(Vector2(1280, 790))
		var c := size / 2 + Vector2(0, 20)
		middle(Vector2(c.x, c.y - 270), "Make the bed" if o.way != "all" else "Everybody take a corner", 58, UI.PINK, Kit.neon)
		var up := _high() if o.way == "shake" and not ended else 0.0
		var lift := func(u: float, v: float) -> Vector2:
			var out := Vector2.ZERO
			if o.way == "shake": out.y = -up * (sin(u * PI) * 120.0 + 22.0) * (0.35 + v * 0.65) + sin(u * 9.0 + clock * 8.0) * 9.0 * up
			if o.way == "pair": out.y = (lerpf(hers, mine, u) * 46.0 + sin(u * PI) * absf(hers - mine) * 34.0) * (1.0 - done * 0.6)
			for l: Array in lumps:
				var d: Vector2 = Vector2(lerpf(-250, 250, u), lerpf(-56, 194, v)) - l[0]
				out.y -= exp(-d.length_squared() / 3400.0) * 30.0 * l[1]
			return out
		Beds.paint(self, c, (1.0 - done) * (0.9 if o.way in ["lumps", "all"] else 0.35), lift)
		for l: Array in lumps: # what's under it, catching the light
			var wob := Vector2(sin(clock * 23.0), cos(clock * 19.0)) * (3.0 if o.way == "chase" else 0.0)
			draw_set_transform_matrix(get_transform_of(c + l[0] + wob, l[1]))
			draw_circle(Vector2(0, 14), 46, Color(0, 0, 0, 0.22))
			draw_circle(Vector2.ZERO, 44, Color(str(o.get("c", "d8506a"))).lightened(0.12))
			draw_circle(Vector2(-10, -14), 22, Color(str(o.get("c", "d8506a"))).lightened(0.3))
			fit(Vector2(1280, 790))
		var says := ""
		match str(o.way):
			"lumps": says = "Smooth the lumps out: %s" % ("move the mouse" if not Controls.pad else Controls.key("move"))
			"chase": says = "There's something under it. Pat it: %s" % ("move the mouse" if not Controls.pad else Controls.key("move"))
			"shake": says = "Give it a shake each time it lands: %s" % Controls.key("use")
			"pair": says = "Keep your side level with theirs: %s" % ("move the mouse" if not Controls.pad else Controls.key("move"))
			"all": says = "Pull the way the arrow points: %s" % Controls.key("move")
		if _busy_hand() and not ended: _hand(c + hand)
		if o.way == "pair":
			for q: Array in [[-1.0, hers, UI.AMBER], [1.0, mine, UI.TEAL]]:
				var at := c + Vector2(q[0] * 292, 60 + q[1] * 110)
				draw_line(c + Vector2(q[0] * 292, -60), c + Vector2(q[0] * 292, 180), Color(1, 1, 1, 0.14), 6)
				if q[0] > 0: draw_line(c + Vector2(276, 60 + hers * 110), c + Vector2(308, 60 + hers * 110), UI.AMBER, 4)
				draw_circle(at, 22, q[2])
				draw_circle(at, 22, Color(0.06, 0.03, 0.09), false, 4)
			var name_ := str(o.get("who", ""))
			middle(c + Vector2(-292, 222), Cast.called(name_) if name_ != "" else "Them", 21, UI.AMBER)
			middle(c + Vector2(292, 222), "You", 21, UI.TEAL)
		if o.way == "shake" and not ended:
			var at := c + Vector2(0, 74)
			draw_circle(at, 34, Color(0.06, 0.03, 0.09, 0.8))
			draw_arc(at, 34, 0, TAU, 32, UI.TEAL if _low() else UI.PINK if miss > 0.0 else UI.DIM, 5)
			draw_arc(at, 34 + up * 60.0, 0, TAU, 40, Color(1, 1, 1, 0.5), 3)
			middle(at + Vector2(0, 9), Controls.key("use") if Controls.key("use").length() < 6 else "!", 25, UI.TEXT, Kit.bold)
		if o.way == "all": _everybody(c)
		elif ended: middle(Vector2(c.x, c.y + 60), "Perfect." if o.way != "chase" else "Got it.", 74, Color("fff0dc"), Kit.neon)
		if ended and o.way == "chase":
			says = Beds.FOUND[int(o.get("found", 0)) % Beds.FOUND.size()]
		var of: int = {"lumps": 5, "chase": 3, "shake": 4, "all": 8}.get(o.way, 0)
		for i in of: draw_circle(Vector2(c.x + (i - (of - 1) / 2.0) * 30, c.y + 298), 8, UI.TEAL if i < n else Color(1, 1, 1, 0.2))
		if of == 0: bar(Vector2(c.x - 120, c.y + 290), 240, done, UI.TEAL)
		middle(Vector2(c.x, c.y + 336), says, 21, UI.TEXT)

	func get_transform_of(at: Vector2, big: float) -> Transform2D:
		return Transform2D(0.0, size / 2 * (1.0 - _fits)) * Transform2D(0.0, Vector2(_fits, _fits), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2.ONE * maxf(0.05, big), 0.0, at)

	func _hand(at: Vector2) -> void:
		var skin := Color(str(G.looks.get("skin", "e0ac88")))
		for i in 4: draw_line(at + Vector2(-15 + i * 10, 0), at + Vector2(-19 + i * 12.5, -30 + absf(i - 1.5) * 5), skin.darkened(0.12), 11)
		draw_line(at + Vector2(14, 8), at + Vector2(32, -6), skin.darkened(0.12), 11)
		draw_circle(at, 21, skin)
		draw_rect(Rect2(at + Vector2(-15, 15), Vector2(30, 18)), Color(str(G.looks.get("top", "2f8a80"))))

	## Two to a side, and each of them's there once they've got hold.
	func _everybody(c: Vector2) -> void:
		for i in ROUND.size():
			var way: Vector2 = Small.WAYS[ROUND[i][1]][1]
			var side := -1.0 if i < 4 else 1.0
			var at := c + Vector2(way.x * 330, way.y * 170 + 60 if way.x == 0.0 else 60.0) + (Vector2(side * 390, 0) if way.x == 0.0 else Vector2(0, side * 78))
			if way.y < 0: at.y = c.y - 170
			if i > n or i == n and ended: continue
			var face := Art.face(ROUND[i][0])
			var r := Rect2(at - Vector2(38, 38), Vector2(76, 76))
			draw_rect(r.grow(4), UI.TEAL if i < n else UI.DIM)
			if face: draw_texture_rect(face, r, false, Color.WHITE if i < n else Color(0.45, 0.45, 0.5))
			else: draw_rect(r, Color("2a2036"))
			if i == n:
				var to := c + Vector2(way.x * 205, way.y * 112 + 62)
				draw_circle(to, 46, Color(0.06, 0.03, 0.09, 0.9))
				draw_arc(to, 46, 0, TAU, 40, UI.TEAL if miss <= 0.0 else UI.PINK, 4)
				Small.arrow(self, to + Vector2(sin(miss * 40.0) * 10.0 * miss, 0), way, 25, UI.TEAL if miss <= 0.0 else UI.PINK)
		if ended: middle(Vector2(c.x, c.y + 80), "Room for everybody.", 60, Color("fff0dc"), Kit.neon)
