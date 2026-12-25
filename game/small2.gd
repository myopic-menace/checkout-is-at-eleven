class_name Small2
## More small games: matching socks, catching pears, chopping in time and carrying too many plates.


## Socks, face down. Turn two over; if they match they're a pair. `n` is how many pairs there are.
class Pairs extends Mini:
	var across := 6
	var cards: Array = [] # [which sock, how far it's turned over, whether it's been paired]
	var at := 0
	var up: Array = []
	var hold := 0.0
	var tries := 0
	var said := ""
	var swap: Array = [] # two of them changing places, when they think you're not looking
	var sly := 0.0 # how far there's still to go with that
	var _slid := 0

	func party() -> Array: return ["suds", Color("c8e8ff"), true]
	func begin() -> void:
		var n: int = o.get("n", 6)
		for i in n * 2: cards.append([i / 2, 0.0, false])
		cards.shuffle()
		across = 6 if n < 7 else 8

	func auto() -> void:
		if hold > 0.0: return
		if up.is_empty(): _turn(cards.find_custom(func(q: Array) -> bool: return not q[2]))
		else:
			for i in cards.size():
				if i != up[0] and cards[i][0] == cards[up[0]][0]: _turn(i)

	func step(dt: float) -> void:
		for i in cards.size(): cards[i][1] = move_toward(cards[i][1], 1.0 if i in up or cards[i][2] else 0.0, dt * 5.0 * (1.0 if not robot else 30.0))
		if sly > 0.0:
			sly = maxf(0.0, sly - dt / 1.1)
			return
		if hold <= 0.0: return
		hold -= dt * (1.0 if not robot else 30.0)
		if hold > 0.0: return
		if cards[up[0]][0] == cards[up[1]][0]:
			for i: int in up:
				cards[i][2] = true
				puff(_spot(i).get_center(), Color("c8e8ff"), 7, "suds", 200.0)
			Sound.play("chime", -6.0)
			said = Fresh.of(["Together at last.", "They haven't stopped talking.", "They did meet once, in a sleeve.", "One's shrunk. They don't mind.", "Snap."])
			if cards.all(func(q: Array) -> bool: return q[2]):
				said = "All paired."
				Sound.play("win", -6.0)
				end(clampf(float(cards.size()) / maxf(tries * 2.0, 1.0), 0.0, 1.0), 1.2 if not robot else 0.0)
		else:
			Sound.play("rustle", -10.0, 0.8)
			said = Fresh.of(["Not a pair. They shake hands. They don't have hands.", "No. But they've swapped addresses.", "Different feet entirely.", "They say it's not you."])
		up = []
		_sneak()

	## Half way through, and once more on the harder ones, a couple of them creep off. You can see them go, if you're looking.
	func _sneak() -> void:
		var had := cards.filter(func(q: Array) -> bool: return q[2]).size()
		if robot or ended or _slid >= [0, 1, 1, 2][Settings.level] or had < cards.size() * (0.33 if _slid == 0 else 0.6): return
		var left := range(cards.size()).filter(func(i: int) -> bool: return not cards[i][2])
		if left.size() < 4: return
		left.shuffle()
		swap = [left[0], left[1]]
		if cards[swap[0]][0] == cards[swap[1]][0]: swap[1] = left[2] # there'd be no telling
		var was: Array = cards[swap[0]]
		cards[swap[0]] = cards[swap[1]]
		cards[swap[1]] = was
		sly = 1.0
		_slid += 1
		said = Fresh.of(["Two of them have swapped. They think you didn't see.", "Hey. Get back in line."])
		Sound.play("squeak", -10.0)

	func _turn(i: int) -> void:
		if ended or sly > 0.0 or hold > 0.0 or i in up or cards[i][2]: return
		up.append(i)
		Sound.play("paper", -10.0, 1.1)
		if up.size() == 2:
			tries += 1
			hold = Settings.by(1.15, 0.85)

	func _input(e: InputEvent) -> void:
		for i in 4:
			if e.is_action_pressed("g_" + Small.WAYS[i][0]):
				get_viewport().set_input_as_handled()
				var d: Vector2 = Small.WAYS[i][1]
				var rows := ceili(cards.size() / float(across))
				at = posmod(at % across + int(d.x), across) + posmod(at / across + int(d.y), rows) * across
				at = mini(at, cards.size() - 1)
				Sound.play("tick", -14.0)
				return
		if e is InputEventMouse:
			for i in cards.size():
				if _spot(i).has_point(e.position): at = i
			if not (e is InputEventMouseButton): return
		if pressed(e):
			get_viewport().set_input_as_handled()
			_turn(at)

	func _spot(i: int) -> Rect2:
		var rows := ceili(cards.size() / float(across))
		var wide := 816.0 / across
		var s := Vector2(wide - 12, 128)
		return Rect2(area.get_center() + Vector2((i % across - (across - 1) / 2.0) * wide - s.x / 2, (i / across - (rows - 1) / 2.0) * 140 - s.y / 2 + 10), s)

	func _draw() -> void:
		frame(o.get("head", "Odd socks"), "%s to look, %s to turn it over" % [Controls.key("move"), Controls.key("use")])
		var tub := Rect2(area.position + Vector2(2, 62), Vector2(876, 436)) # the basket, from above
		draw_rect(tub, Color("9a6c3c"))
		for i in 22: for k in 11: draw_rect(Rect2(tub.position + Vector2(i * 40 + (3 if (i + k) % 2 else 1), k * 40 + 2), Vector2(34, 34)).intersection(tub), Color("b98a50") if (i + k) % 2 else Color("8a5e34"))
		draw_rect(tub.grow(-14), Color("4a2c46"))
		draw_rect(tub.grow(-14), Color("2c1a2c"), false, 5)
		middle(Vector2(area.get_center().x, area.position.y + 108), said, 25, UI.AMBER)
		for i in cards.size():
			var r := _spot(i)
			if sly > 0.0 and i in swap: # round each other, on tiptoe
				var from := _spot(swap[1] if i == swap[0] else swap[0])
				var k := smoothstep(0.0, 1.0, 1.0 - sly)
				r.position = from.position.lerp(r.position, k) + Vector2(0, sin(k * PI) * (26.0 if i == swap[0] else -26.0) - absf(sin(k * 18.0)) * 6.0)
			var k: float = cards[i][1]
			var w := absf(k * 2.0 - 1.0)
			var q := Rect2(r.get_center().x - r.size.x * w / 2, r.position.y, r.size.x * w, r.size.y)
			draw_rect(q, Color("f0e4cc") if k > 0.5 else Color("6a4a8a"))
			if k <= 0.5:
				for j in 5: draw_line(q.position + Vector2(0, 16 + j * 24), q.position + Vector2(q.size.x, 16 + j * 24), Color("8a68ac"), 5)
				if sly > 0.0 and i in swap: for x: float in [-13.0, 13.0]:
					draw_circle(q.get_center() + Vector2(x, -10), 9, Color.WHITE)
					draw_circle(q.get_center() + Vector2(x + (4 if i == swap[0] else -4), -10), 4, UI.BACK)
			else: _sock(q.get_center(), w, cards[i][0])
			if cards[i][2]: draw_rect(q, UI.TEAL, false, 3)
			if i == at: draw_rect(r.grow(5), UI.AMBER, false, 4)

	func _sock(c: Vector2, w: float, n: int) -> void:
		var a := Color.from_hsv(fposmod(n * 0.29 + 0.02, 1.0), 0.62, 0.8)
		var b := Color.from_hsv(fposmod(n * 0.29 + 0.45, 1.0), 0.3, 0.95)
		var pts := PackedVector2Array()
		for q: Vector2 in [Vector2(-22, -48), Vector2(14, -48), Vector2(14, 6), Vector2(38, 24), Vector2(40, 42), Vector2(26, 48), Vector2(-6, 44), Vector2(-22, 24)]: pts.append(c + q * Vector2(w, 1))
		draw_colored_polygon(pts, a)
		for j in 3:
			if n % 3 == 0: draw_line(c + Vector2(-22 * w, -36 + j * 16), c + Vector2(14 * w, -36 + j * 16), b, 7)
			elif n % 3 == 1: draw_circle(c + Vector2((-10 + (j % 2) * 14) * w, -32 + j * 17), 5, b)
			else: draw_line(c + Vector2((-14 + j * 10) * w, -46), c + Vector2((-14 + j * 10) * w, 12), b, 5)
		draw_circle(c + Vector2(33 * w, 38), 9, b)


## Things coming down, and a basket. `n` is how many to catch, `what` is what they are.
class Basket extends Mini:
	var x := 0.0
	var falling: Array = [] # [x, y, how fast, whether it's a bad one, turn]
	var got := 0
	var bad := 0
	var next := 0.6
	var bump := 0.0
	var down: Array = [] # what got past: [x, how it's lying, how much of it's left, whether it's a bad one]

	func party() -> Array: return ["dot", Color("b8c44a")]
	func poor() -> float: return 0.5
	func auto() -> void:
		for q: Array in falling: if not q[3]:
			x = q[0]
			return

	func best_yet() -> float: return 1.0 / (1.0 + bad * 0.3)

	func step(dt: float) -> void:
		bump = maxf(0.0, bump - dt * 3.0)
		if ended: return
		if robot: dt *= 6.0
		else:
			x = clampf(x + Controls.stick().x * dt * 720.0, -380.0, 380.0)
		next -= dt
		if next <= 0.0:
			next = Settings.by(1.05, 0.82) - minf(got, 10) * 0.02
			falling.append([randf_range(-360, 360), -190.0, randf_range(230, 320) * Settings.by(0.8, 1.0), randf() < 0.24, randf() * TAU])
		for q: Array in falling.duplicate():
			q[1] += q[2] * dt
			q[4] += dt * 1.4
			if q[1] > 146.0 and q[1] < 191.0 and absf(q[0] - x) < 78.0:
				falling.erase(q)
				bump = 1.0
				if q[3]:
					got = maxi(0, got - 1)
					bad += 1
					cry(area.get_center() + Vector2(x, 110), "One less.", UI.PINK)
					Sound.play("bonk", -4.0)
				else:
					got += 1
					puff(area.get_center() + Vector2(x, 146), Color("b8c44a"), 7)
					Sound.play("pop", -4.0, 0.8 + got * 0.04)
					if got >= int(o.get("n", 11)):
						Sound.play("win", -6.0)
						end(1.0 / (1.0 + bad * 0.3), 0.9 if not robot else 0.0)
			elif q[1] > 196.0:
				falling.erase(q)
				down.append([q[0], q[4], 1.0, q[3]])
				Sound.play("land", -18.0, 1.3)
		for q: Array in down: q[2] -= dt * 0.7
		down = down.filter(func(q: Array) -> bool: return q[2] > 0.0)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion: x = clampf(e.position.x - area.get_center().x, -380, 380)

	func _pear(at: Vector2, turn: float, spoiled: bool, big := 1.0) -> void:
		draw_set_transform(at, sin(turn) * 0.4, Vector2(big, big))
		if spoiled: # a price tag
			draw_rect(Rect2(-26, -20, 52, 40), Color("ffd84a"))
			draw_circle(Vector2(-17, 0), 4, UI.BACK)
			draw_string(Kit.bold, Vector2(-9, 9), "$9", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("a82a2a"))
		else:
			for r: Array in [[3.0, Color("5e6a1e")], [0.0, Color("9aac38")]]:
				draw_circle(Vector2(0, 10), 27 + r[0], r[1])
				draw_circle(Vector2(0, -14), 17 + r[0], r[1])
			draw_circle(Vector2(-4, 7), 21, Color("b8c44a"))
			draw_circle(Vector2(-3, -15), 13, Color("b8c44a"))
			draw_circle(Vector2(13, 14), 11, Color("d08a4a", 0.7))
			draw_circle(Vector2(-11, 0), 6, Color("e8f0a0", 0.8))
			draw_line(Vector2(0, -28), Vector2(4, -42), Color("5a4030"), 5)
			draw_colored_polygon(PackedVector2Array([Vector2(4, -38), Vector2(24, -46), Vector2(30, -34), Vector2(14, -30)]), Color("4a7a3a"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		frame(o.get("head", "Catch them"), "Move the basket: %s" % Controls.key("move"))
		var c := area.get_center()
		Small3.sky(self, Rect2(area.position + Vector2(2, 58), Vector2(876, 440)), Color("26406e"), Color("e0a080"))
		for i in 7: # the hills, and the rest of the orchard
			var h := area.position + Vector2(72 + i * 122, 430)
			var top := 96.0 + (i * 37) % 60
			draw_colored_polygon(PackedVector2Array([h + Vector2(-68, 0), h + Vector2(-50, -top * 0.7), h + Vector2(0, -top), h + Vector2(50, -top * 0.75), h + Vector2(68, 0)]), Color("6a5a80"))
		for i in 6:
			var h := area.position + Vector2(90 + i * 140, 430)
			draw_rect(Rect2(h + Vector2(-5, -44), Vector2(10, 44)), Color("4a3630"))
			for q: Vector2 in [Vector2(-18, -52), Vector2(18, -54), Vector2(0, -72)]: draw_circle(h + q, 25, Color("3c5a48"))
		Small3.sky(self, Rect2(area.position + Vector2(2, 428), Vector2(876, 70)), Color("6a9a48"), Color("33582e"))
		for i in 44: draw_line(area.position + Vector2(14 + i * 19.6, 440 + (i * 23) % 46), area.position + Vector2(17 + i * 19.6 + sin(t + i) * 2.0, 428 + (i * 23) % 46), Color("8aba58"), 3)
		for q: Array in down: _pear(c + Vector2(q[0], 184), q[1], q[3], minf(1.0, q[2] * 3.0))
		for q: Array in falling:
			Small3.shade(self, Vector2(c.x + q[0], c.y + 212), 12 + 16 * clampf((q[1] + 190.0) / 390.0, 0.0, 1.0), 7) # where it's coming down
			_pear(c + Vector2(q[0], q[1]), q[4], q[3])
		draw_line(area.position + Vector2(2, 74), area.position + Vector2(878, 66), Color("5a4030"), 20)
		for i in 32: # and the one it's all coming off
			var at_ := area.position + Vector2(30 + i * 26.4, 74 + (i * 29) % 34 + sin(t * 1.3 + i) * 2.0)
			draw_circle(at_, 24 - (i % 3) * 3, [Color("2e5230"), Color("3e6a34"), Color("4a7a3a"), Color("5c8e42")][(i * 7) % 4])
			draw_circle(at_ + Vector2(-6, -6), 9, Color("7aaa50", 0.45))
		draw_rect(Rect2(area.position + Vector2(2, 2), Vector2(876, 56)), Color("1a1022"))
		text(area.position + Vector2(24, 44), o.get("head", "Catch them"), 38, UI.PINK, Kit.neon)
		var b := c + Vector2(x, 180 + bump * 6)
		Small3.shade(self, b + Vector2(0, 34), 84, 13)
		for i in mini(got, 7): draw_circle(b + Vector2(-54 + i * 18, -34 - (i % 2) * 7), 17, Color("b8c44a").darkened(0.12 * (i % 2)))
		var weave := PackedVector2Array([b + Vector2(-80, -26), b + Vector2(80, -26), b + Vector2(62, 34), b + Vector2(-62, 34)])
		draw_colored_polygon(weave, Color("a87844"))
		for i in 9: for k in 4: draw_rect(Rect2(b + Vector2((i - 4) * (17.0 - k * 1.2) - 7, -24 + k * 14), Vector2(13, 11)), Color("c49358") if (i + k) % 2 else Color("8a5e34"))
		draw_rect(Rect2(b + Vector2(-88, -36), Vector2(176, 14)), Color("8a5e34"))
		draw_rect(Rect2(b + Vector2(-86, -36), Vector2(172, 9)), Color("d8a468"))
		text(area.position + Vector2(690, 40), "%d of %d" % [got, int(o.get("n", 11))], 26, UI.AMBER, Kit.bold)


## Chopping in time. They come along the board; press as each gets under the knife.
class Chop extends Mini:
	var notes: Array = [] # [when, which vegetable, 0 to come, 1 chopped, -1 missed]
	var clock := -2.2
	var knife := 0.0
	var good := 0
	var run := 0
	var said := ""
	const WHAT := ["e8782e", "8ab858", "e8482e", "8a2a4a", "f0e8d0"]

	func party() -> Array: return ["dot", Color("e8782e"), true]
	func poor() -> float: return 0.5
	func begin() -> void:
		var beat := Settings.by_more(0.62, 0.5)
		var k := 0.0
		for bar: String in o.get("tune", ["x-x-", "x-xx", "x-x-", "xxx-", "x-x-", "x-xx", "xxxx", "x---"]):
			for q in bar:
				if q == "x": notes.append([k, notes.size() % 5, 0])
				k += beat

	func auto() -> void:
		for q: Array in notes: if q[2] == 0:
			clock = q[0]
			_chop()
			return

	func step(dt: float) -> void:
		knife = maxf(0.0, knife - dt * 6.0)
		if ended: return
		clock += dt
		for q: Array in notes:
			if q[2] == 0 and clock > q[0] + 0.2:
				q[2] = -1
				run = 0
				said = Fresh.of(["It rolled on by. It's waving.", "That one's a free vegetable.", "It'll go in whole."])
		if notes[-1][2] != 0:
			var k := float(good) / notes.size()
			said = "Every one!" if k == 1.0 else "That's soup." if k > 0.6 else "Rustic."
			Sound.play("win", -6.0)
			end(k, 1.3 if not robot else 0.0)

	func _input(e: InputEvent) -> void:
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_chop()

	func _chop() -> void:
		if ended: return
		knife = 1.0
		for q: Array in notes:
			if q[2] == 0 and absf(clock - q[0]) < Settings.by_more(0.2, 0.15):
				q[2] = 1
				good += 1
				run += 1
				said = "Lovely." if run < 4 else "She's HUMMING." if run < 9 else "The whole kitchen's stopped to watch."
				puff(area.position + Vector2(260, 300), Color(WHAT[q[1]]), 6, "dot", 230.0)
				if run in [5, 10, 15]: cry(area.position + Vector2(260, 200), "%d in a row" % run)
				Sound.play("snip", -2.0, 0.9 + (good % 4) * 0.1)
				Sound.play("thump", -10.0, 1.5)
				return
		run = 0
		Sound.play("bonk", -14.0)

	func _draw() -> void:
		frame(o.get("head", "In time"), "%s as it gets to the knife" % Controls.key("use"))
		var c := area.get_center()
		var wall := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(wall, Color("31525c"))
		for i in 5: for k in 12: draw_rect(Rect2(wall.position + Vector2(4 + k * 73, 4 + i * 44), Vector2(69, 40)), Color("3c626c").lightened(0.05 * ((i * 5 + k * 3) % 4))) # tiles
		draw_rect(Rect2(wall.position + Vector2(0, 222), Vector2(876, 214)), Color("6a4a3a"))
		draw_rect(Rect2(wall.position + Vector2(0, 222), Vector2(876, 8)), Color("a87a5a"))
		draw_rect(Rect2(area.position + Vector2(20, 238), Vector2(840, 156)), Color(0, 0, 0, 0.28))
		draw_rect(Rect2(area.position + Vector2(20, 230), Vector2(840, 150)), Color("c8935a"))
		draw_rect(Rect2(area.position + Vector2(20, 230), Vector2(840, 8)), Color("ecc08a"))
		for i in 5: draw_line(area.position + Vector2(20, 250 + i * 28), area.position + Vector2(860, 254 + i * 28), Color("a87444"), 3)
		var spot := Vector2(c.x - 180, area.position.y + 300)
		draw_rect(Rect2(spot - Vector2(46, 70), Vector2(92, 150)), Color(1, 1, 1, 0.14))
		for q: Array in notes:
			var x: float = spot.x + (q[0] - clock) * 330.0
			if x < area.position.x + 40 or x > area.end.x - 40: continue
			var k := Color(WHAT[q[1]])
			if q[2] == 1:
				for i in 4: draw_circle(Vector2(x + (i - 1.5) * 24, spot.y + 14), 12, k)
			else:
				if q[2] == 0: Small3.shade(self, Vector2(x + 4, spot.y + 28), 32, 10)
				draw_circle(Vector2(x, spot.y), 32, k.darkened(0.22) if q[2] == 0 else Color(k, 0.4))
				if q[2] == 0:
					draw_circle(Vector2(x - 3, spot.y - 3), 28, k)
					draw_circle(Vector2(x - 13, spot.y - 16), 6, Color(1, 1, 1, 0.4))
				draw_circle(Vector2(x - 9, spot.y - 6), 5, UI.BACK); draw_circle(Vector2(x + 9, spot.y - 6), 5, UI.BACK)
				draw_line(Vector2(x, spot.y - 30), Vector2(x + 4, spot.y - 46), Color("4a7a3a"), 6)
		var y := spot.y - 150 + knife * 96
		draw_colored_polygon(PackedVector2Array([Vector2(spot.x - 22, y), Vector2(spot.x + 18, y), Vector2(spot.x + 18, y + 84), Vector2(spot.x + 6, y + 92), Vector2(spot.x - 22, y + 92)]), Color("b8c2d0"))
		draw_rect(Rect2(spot.x - 22, y, 12, 92), Color("f0f4fa"))
		draw_circle(Vector2(spot.x + 6, y + 12), 4, Color("31525c"))
		draw_rect(Rect2(spot.x - 12, y - 74, 24, 76), Color("3a2a30"))
		draw_rect(Rect2(spot.x - 12, y - 74, 7, 76), Color("6a4a50"))
		for k in 3: draw_circle(Vector2(spot.x + 2, y - 60 + k * 22), 3, Color("d8c0a0"))
		var bowl := area.position + Vector2(730, 452)
		for i in good: draw_circle(bowl + Vector2(sin(i * 2.4) * (16 + i * 2.6), -34 - (i % 5) * 7 - i * 0.7), 10, Color(WHAT[i % 5]))
		draw_colored_polygon(PackedVector2Array([bowl + Vector2(-100, -34), bowl + Vector2(100, -34), bowl + Vector2(64, 30), bowl + Vector2(-64, 30)]), Color("3a8a8a"))
		text(area.position + Vector2(24, 446), said, 26, UI.PINK if run < 4 else UI.TEAL, Kit.bold)
		text(area.position + Vector2(730, 40), "%d of %d" % [good, notes.size()], 26, UI.AMBER, Kit.bold)


## Too many plates, on one arm. Lean against the way they're going till you're there.
class Balance extends Mini:
	var lean := 0.0
	var pace := 0.0
	var gone := 0.0
	var drops := 0
	var clock := 0.0
	var ouch := 0.0
	func sits() -> bool: return true
	var perch := 0.0 # how far down it's got, the one who's come for a sit

	func party() -> Array: return ["paper", Color("fff8ec")]
	func poor() -> float: return 0.45
	func auto() -> void: gone = 1.0
	func best_yet() -> float: return 1.0 / (1.0 + drops * 0.5)

	func step(dt: float) -> void:
		ouch = maxf(0.0, ouch - dt)
		if ended or ouch > 0.0: return
		clock += dt
		if gone > 0.45 and perch < 1.0 and sits() and not robot:
			perch = minf(1.0, perch + dt / 1.6)
			if perch >= 1.0: # and down it comes, on one side of it
				pace += 0.35 * (1.0 if lean >= 0.0 else -1.0)
				Sound.play("pop", -6.0, 1.3)
				cry(area.position + Vector2(660, 330), "Somebody's sitting on that." if o.get("where", "") == "town" else "It's only resting its feet. It doesn't have feet.", UI.AMBER)
		var hard := Settings.by(0.7, 1.0) * (1.0 + 0.12 * perch)
		pace += (lean * 2.3 + sin(clock * 1.3) * 0.55 + sin(clock * 2.9 + 1.0) * 0.4 * (0.4 + gone)) * hard * dt
		pace += leaning(area.get_center().x) * dt * 4.2
		pace *= exp(-dt * 0.9)
		lean += pace * dt
		gone += dt * float(o.get("pace", 0.055))
		if absf(lean) > 1.0:
			drops += 1
			ouch = 1.1
			if fuss: fuss.gasp = 1.0
			puff(area.get_center() + Vector2(0, -60), Color("ffb428"), 16, "dot", 330.0)
			lean = 0.0
			pace = 0.0
			gone = maxf(0.0, gone - 0.12)
			Sound.play("clunk", 0.0, 1.4)
		if gone >= 1.0:
			Sound.play("cheer", -4.0)
			end(1.0 / (1.0 + drops * 0.5), 1.0 if not robot else 0.0)

	## Where you're carrying them: a floor with nothing under it, or a diner.
	func _place() -> void:
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		if o.get("where", "") == "town":
			Small3.sky(self, r, Color("2a5a54"), Color("3a746a"))
			for i in 8: # the windows go by, and the stools
				var x := fposmod(i * 220.0 - gone * 1500.0, 1760.0) - 200.0
				var w := Rect2(r.position + Vector2(x, 60), Vector2(130, 120)).intersection(r)
				if w.has_area():
					draw_rect(w, Color("f0c890"))
					draw_rect(w, Color("e8e0d0"), false, 6)
				if x > 14.0 and x < 846.0:
					draw_rect(Rect2(r.position + Vector2(x - 4, 330), Vector2(8, 52)), Color("c8ccd4"))
					draw_rect(Rect2(r.position + Vector2(maxf(x - 26, 0.0), 316), Vector2(52, 16)).intersection(r), Color("c83a4a"))
			draw_rect(Rect2(r.position + Vector2(0, 380), Vector2(876, 56)), Color("e8dcc8"))
			for i in 24: if i % 2: draw_rect(Rect2(r.position + Vector2(fposmod(i * 44.0 - gone * 2640.0, 1056.0) - 90.0, 384), Vector2(44, 52)).intersection(r), Color("8a3a40"))
			return
		Small3.sky(self, r, Color("0e1030"), Color("38245a"))
		for i in 34: draw_circle(r.position + Vector2(fposmod(i * 137.0 - gone * 700.0, 850.0) + 12, 10 + (i * 71) % 350), 1.5 + i % 3, Color(1, 1, 1, 0.5))
		var p := r.position + Vector2(lerpf(760.0, 640.0, gone), 118) # somewhere with a good view
		draw_circle(p, 70, Color("a8584a"))
		draw_circle(p + Vector2(-10, -9), 58, Color("d88a5a"))
		for i in 3: draw_line(p + Vector2(-58 + i * 9, -20 + i * 24), p + Vector2(34 - i * 6, -26 + i * 24), Color("f0b880", 0.6), 7, true)
		draw_arc(p, 98, -0.15, PI + 0.15, 40, Color("f0d8b0", 0.6), 5, true)
		draw_rect(Rect2(r.position + Vector2(0, 380), Vector2(876, 56)), Color("4a5470"))
		draw_rect(Rect2(r.position + Vector2(0, 380), Vector2(876, 7)), Color("aab8d0"))
		for i in 12: draw_circle(r.position + Vector2(fposmod(i * 80.0 - gone * 1900.0, 850.0) + 12, 408), 5, Color("8a98b8"))

	## Whoever's come down for a sit: a bird, or in the sky a star.
	func _percher(at: Vector2) -> void:
		var up := sin(clock * 16.0) * 9.0 if perch < 1.0 or ouch > 0.0 else 0.0
		if o.get("where", "") == "town":
			draw_circle(at, 14, Color("7a86a8"))
			draw_circle(at + Vector2(11, -13), 9, Color("8a96b8"))
			draw_colored_polygon(PackedVector2Array([at + Vector2(18, -16), at + Vector2(29, -11), at + Vector2(18, -8)]), UI.AMBER)
			draw_colored_polygon(PackedVector2Array([at + Vector2(-8, -4), at + Vector2(-32, -8 - up), at + Vector2(-6, 8)]), Color("5a6688"))
			draw_circle(at + Vector2(13, -15), 2.4, UI.BACK)
			return
		var pts := PackedVector2Array()
		for k in 10: pts.append(at + Vector2(0, up * 0.4) + Vector2.from_angle(k * TAU / 10 - PI / 2) * (24.0 if k % 2 == 0 else 12.0))
		draw_circle(at, 34, Color(1.0, 0.9, 0.55, 0.16))
		draw_colored_polygon(pts, Color("ffe08a"))
		for x: float in [-5.0, 5.0]: draw_arc(at + Vector2(x, up * 0.4), 3, 0.2, PI - 0.2, 6, Color("6a4a20"), 2.2) # it's shut its eyes

	func _draw() -> void:
		frame(o.get("head", "Order up"), "Lean the other way: %s" % Controls.key("move"))
		var foot := Vector2(area.get_center().x, area.position.y + 440)
		_place()
		Small3.you(self, foot - Vector2(32, 0), clock * 6.0 if ouch <= 0.0 else 0.4, clampf(-lean, -1.0, 1.0), Vector2(32, -152)) # one hand, right up over your head
		var n: int = o.get("n", 9)
		var at := foot + Vector2(0, -160)
		for i in n: # the higher it is, the further it's gone
			var q := at + Vector2(lean * i * i * 2.6, -i * minf(26.0, 200.0 / (n - 1)))
			if ouch > 0.0: q = Vector2(at.x + (i - n / 2.0) * 70, foot.y - 6 - absf(sin(ouch * 9.0 + i)) * 40.0 * ouch)
			var w := 62.0 if not o.has("tea") else 40.0
			draw_set_transform(q, lean * i * 0.05, Vector2.ONE)
			draw_colored_polygon(PackedVector2Array([Vector2(-w, -5), Vector2(w, -5), Vector2(w * 0.6, 7), Vector2(-w * 0.6, 7)]), Color("fff8ec"))
			if o.has("tea"): # a cup on every saucer
				draw_colored_polygon(PackedVector2Array([Vector2(-22, -16), Vector2(22, -16), Vector2(13, -4), Vector2(-13, -4)]), Color("cfdcf4"))
				draw_line(Vector2(-20, -11), Vector2(20, -11), Color("3a62b8"), 4)
				draw_arc(Vector2(24, -12), 6, -1.6, 1.8, 8, Color("e4ecf8"), 3)
			elif i == n - 1 and perch >= 1.0 and ouch <= 0.0: # it's had what was on there
				draw_circle(Vector2(0, -8), 6, Color("ffb428"))
			else:
				draw_circle(Vector2(-14, -10), 11, Color("ffb428") if i % 3 == 0 else Color("d89850") if i % 3 == 1 else Color("c86a3a"))
				draw_circle(Vector2(12, -9), 9, Color("fff0d8") if i % 2 else Color("e87a5a"))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if perch > 0.0:
			var i := n - 1
			var top := at + Vector2(lean * i * i * 2.6, -i * minf(26.0, 200.0 / (n - 1)) - 22)
			if ouch > 0.0: top += Vector2(0, -34 - absf(sin(ouch * 7.0)) * 14.0) # it's had to get up again
			_percher(top.lerp(top + Vector2(-330, -40), pow(1.0 - perch, 2.0)))
		bar(area.position + Vector2(540, 26), 190, gone, UI.TEAL)
		text(area.position + Vector2(746, 42), "nearly there" if gone > 0.7 else "the heron" if o.has("tea") else "table eleven", 20, UI.DIM)
		if ouch > 0.0:
			draw_rect(Rect2(area.position + Vector2(150, 126), Vector2(580, 44)), Color(0.08, 0.04, 0.12, 0.85))
			middle(area.get_center() - Vector2(0, 113), "It's all right. They bounce. Nobody tell Maureen." if o.has("tea") or o.get("where", "") == "town" else "It's all right. Nothing falls very fast up here.", 26, UI.PINK, Kit.bold)
