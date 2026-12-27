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

	func teach() -> Array: return ["Turn over two. If they match, they stay. If they don't, remember where they were."]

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
		frame(o.get("head", "Odd socks"), "Find two that match. %s to look, %s to turn it over" % [Controls.key("move"), Controls.key("use")])
		var tub := Rect2(area.position + Vector2(2, 62), Vector2(876, 436)) # the basket, from above
		RealSets3.pairs(self, tub)
		if said != "": stand_out(Vector2(area.get_center().x, area.position.y + 108), said, 25, UI.AMBER)
		for i in cards.size():
			if cards[i][2]: draw_rect(_spot(i), UI.TEAL, false, 3)
			if i == at: draw_rect(_spot(i).grow(5), UI.AMBER, false, 4)


## Things coming down, and a basket. `n` is how many to catch, `what` is what they are.
class Basket extends Mini:
	var x := 0.0
	var falling: Array = [] # [x, y, how fast, whether it's a bad one, turn]
	var got := 0
	var bad := 0
	var next := 0.6
	var bump := 0.0
	var down: Array = [] # what got past: [x, how it's lying, how much of it's left, whether it's a bad one]

	func teach() -> Array: return ["Move the basket under them: {move}. Let the ones with a price on go by."]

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

	func _draw() -> void:
		frame(o.get("head", "Catch them"), "Move the basket: %s.  Not the ones with a price on." % Controls.key("move"))
		RealSets3.orchard(self, Rect2(area.position + Vector2(2, 58), Vector2(876, 440)))
		draw_rect(Rect2(area.position + Vector2(2, 2), Vector2(876, 56)), Color("1a1022"))
		text(area.position + Vector2(24, 44), o.get("head", "Catch them"), 38, UI.PINK, Kit.neon)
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

	func teach() -> Array: return ["They come along in time to a tune. {use} as each one gets between the two white lines."]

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
				said = "Lovely." if run < 4 else "She's humming." if run < 9 else "The whole kitchen's stopped to watch."
				puff(area.position + Vector2(260, 300), Color(WHAT[q[1]]), 6, "dot", 230.0)
				if run in [5, 10, 15]: cry(area.position + Vector2(260, 200), "%d in a row" % run)
				Sound.play("snip", -2.0, 0.9 + (good % 4) * 0.1)
				Sound.play("thump", -10.0, 1.5)
				return
		run = 0
		Sound.play("bonk", -14.0)

	func _draw() -> void:
		frame(o.get("head", "In time"), "%s as each one gets between the white lines" % Controls.key("use"))
		var c := area.get_center()
		RealSets3.kitchen(self, Rect2(area.position + Vector2(2, 62), Vector2(876, 436)))
		var spot := Vector2(c.x - 180, area.position.y + 300)
		for q: float in [-1.0, 1.0]: draw_line(spot + Vector2(q * 50, -46), spot + Vector2(q * 50, 62), Color(1, 1, 1, 0.55), 3) # under the knife's between these
		if said != "": strip(area.position + Vector2(300, 462), said, 26, UI.PINK if run < 1 else UI.TEAL, Kit.bold)
		text(area.position + Vector2(730, 40), "%d of %d" % [good, notes.size()], 26, UI.AMBER, Kit.bold)


## Too many plates, on one arm. Lean against the way they're going till you're there.
class Balance extends Mini:
	var lean := 0.0
	var pace := 0.0
	var gone := 0.0
	var drops := 0
	var clock := 0.0
	var ouch := 0.0
	func teach() -> Array: return ["Get the lot of it across without it going over.", "If it's tipping one way, lean the other: {move}.", "Little leans, and early. A big one only starts it off the other way."]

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

	func _draw() -> void:
		frame(o.get("head", "Order up"), "Don't let it go over. When it tips, lean the other way: %s" % Controls.key("move"))
		RealSets3.plates(self, Rect2(area.position + Vector2(2, 62), Vector2(876, 436)))
		bar(area.position + Vector2(540, 26), 190, gone, UI.TEAL)
		text(area.position + Vector2(746, 42), "nearly there" if gone > 0.7 else "the heron" if o.has("tea") else "table eleven", 20, UI.DIM)
		if ouch > 0.0:
			draw_rect(Rect2(area.position + Vector2(150, 126), Vector2(580, 44)), Color(0.08, 0.04, 0.12, 0.85))
			middle(area.get_center() - Vector2(0, 113), "It's all right. They bounce. Nobody tell Maureen." if o.has("tea") or o.get("where", "") == "town" else "It's all right. Nothing falls very fast up here.", 26, UI.PINK, Kit.bold)
