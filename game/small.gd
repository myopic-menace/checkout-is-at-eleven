class_name Small
## The small games: tucking a bed in, joining up stars, putting callers through, and keeping a light on an actor.

const WAYS := [["up", Vector2(0, -1)], ["right", Vector2(1, 0)], ["down", Vector2(0, 1)], ["left", Vector2(-1, 0)]]


static func arrow(c: CanvasItem, at: Vector2, way: Vector2, r: float, col: Color) -> void:
	var side := way.orthogonal()
	c.draw_colored_polygon(PackedVector2Array([at + way * r, at - way * r * 0.2 + side * r * 0.9, at - way * r * 0.2 - side * r * 0.9]), col)
	c.draw_line(at - way * r, at, col, r * 0.62)


## Hospital corners. Pull each corner the way it wants to go.
class Bed extends Mini:
	var todo: Array = []
	var n := 0
	var pull := 0.0
	var neat := 0.0
	var miss := 0.0
	var wait_ := 0.0
	var _auto := 0.0
	var _off := -1.0 # till one of the corners comes off again. There's always one
	var _pinged := false

	func party() -> Array: return ["feather", Color("fffaf0")]
	func begin() -> void:
		for i in 7: todo.append(randi() % 4 if i else 3)
		for i in range(1, 7):
			if todo[i] == todo[i - 1]: todo[i] = (todo[i] + 1) % 4

	func auto() -> void:
		_auto += 1
		if int(_auto) % 3 == 0 and n < todo.size(): _go(todo[n])

	func step(dt: float) -> void:
		pull = maxf(0.0, pull - dt * 3.0)
		miss = maxf(0.0, miss - dt * 2.0)
		wait_ += dt
		if _off > 0.0 and not ended:
			_off -= dt
			if _off <= 0.0:
				n -= 1
				miss = 0.6
				Sound.play("boing", -6.0, 1.3)
				var at: Vector2 = size / 2 + Vector2(0, 20) + WAYS[todo[n]][1] * Vector2(250, 150)
				puff(at, Color("fffaf0"), 8, "feather")
				cry(at, Fresh.of(["Ping. It's come off again.", "Ping. It didn't like it there.", "Ping. There's always one."]), UI.PINK)
		neat = lerpf(neat, float(n) / todo.size(), minf(1.0, dt * 9.0))

	func _go(way: int) -> void:
		if ended or n >= todo.size() or _off > 0.0: return
		if todo[n] == way:
			n += 1
			pull = 1.0
			puff(size / 2 + Vector2(0, 20) + WAYS[way][1] * Vector2(250, 180), Color("fffaf0"), 5, "feather", 170.0)
			Sound.play("rustle", -4.0, 0.9 + n * 0.05)
			if n == 5 and pings() and not _pinged and not robot:
				_pinged = true
				_off = 0.35
			if n == todo.size():
				Sound.play("chime", -4.0)
				end(1.0, 0.9 if not robot else 0.0)
		else:
			miss = 1.0
			Sound.play("bonk", -12.0)

	func _input(e: InputEvent) -> void:
		for i in 4:
			if e.is_action_pressed("g_" + WAYS[i][0]):
				get_viewport().set_input_as_handled()
				_go(i)
				return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var d: Vector2 = e.position - area.get_center()
			_go((1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) else (2 if d.y > 0 else 0))

	func pings() -> bool: return true
	func head() -> String: return "Make the bed"
	func hint() -> String: return "Pull the way the arrow points: %s" % Controls.key("move")
	func under_it(_c: Vector2) -> void: pass # anything else there is to say about it

	## How near that is to the side that's just been pulled.
	func _by(u: float, v: float) -> float:
		var way: Vector2 = WAYS[todo[maxi(0, n - 1)]][1]
		return clampf(((u - 0.5) * way.x + (v - 0.5) * way.y) * 2.0, 0.0, 1.0)

	func _draw() -> void:
		fit(Vector2(1280, 790))
		var c := size / 2 + Vector2(0, 20)
		Beds.paint(self, c, 1.0 - neat, func(u: float, v: float) -> Vector2: return Vector2(0, -pull * 26.0 * _by(u, v)))
		stand_out(Vector2(c.x, c.y - 300), head(), 58, UI.PINK, Kit.neon)
		if n < todo.size():
			var way: Vector2 = WAYS[todo[n]][1]
			var at := c + Vector2(0, 66) + way * Vector2(196, 104) * (1.0 + sin(wait_ * 6.0) * 0.03) + Vector2(sin(miss * 40.0) * 12.0 * miss, 0)
			draw_circle(at, 50, Color(0.06, 0.03, 0.09, 0.9))
			draw_arc(at, 50, 0, TAU, 40, UI.TEAL if miss <= 0.0 else UI.PINK, 4)
			Small.arrow(self, at, way, 27, UI.TEAL if miss <= 0.0 else UI.PINK)
		else: stand_out(Vector2(c.x, c.y + 60), o.get("done", "Perfect."), 74, Color("fff0dc"), Kit.neon)
		under_it(c)
		for i in todo.size(): draw_circle(Vector2(c.x + (i - 3) * 30, c.y + 298), 8, UI.TEAL if i < n else Color(1, 1, 1, 0.2))
		middle(Vector2(c.x, c.y + 336), hint(), 21, UI.TEXT)


## Peg the stars back in their right order. `stars` are places from 0 to 1, in order; `name` is what it makes.
class Stars extends Mini:
	var at := 0
	var n := 0
	var bad := 0.0
	var shown := 0.0
	var gust := 0.0 # how much longer it's blowing. While it is, the tags are all the wrong way round
	var next_gust := 1.6
	var blow := 0.0 # and how hard, for the look of it

	func party() -> Array: return ["star", Color("ffe08a"), true]
	func begin() -> void: at = o.stars.size() / 2

	func where(i: int) -> Vector2: return area.position + Vector2(90, 90) + Vector2(o.stars[i]) * Vector2(700, 340)

	## The nearest star that way.
	func next(from: int, way: Vector2) -> int:
		var best := INF
		var to := from
		for i in o.stars.size():
			var d := where(i) - where(from)
			if i == from or d.normalized().dot(way) < 0.35: continue
			var far := d.length() * (2.0 - d.normalized().dot(way))
			if far < best:
				best = far
				to = i
		return to

	func auto() -> void:
		at = n
		_peg()

	func _peg() -> void:
		if ended: return
		if at == n:
			n += 1
			puff(sway(at), Color("ffe08a"), 9, "star", 200.0)
			Sound.play("chime", -10.0, 0.8 + n * 0.08)
			if n == o.stars.size(): end(1.0, 2.6 if not robot else 0.0)
		elif at > n:
			bad = 1.0
			cry(sway(at) + Vector2(0, -34), Fresh.of(["\"I'm %d.\"" % (at + 1), "\"Not yet. I'm %d.\"" % (at + 1), "\"Ooh. Cold hands.\"", "\"Do I look like %d to you?\"" % (n + 1)]), UI.PINK)
			Sound.play("bonk", -12.0)

	## Where it's hanging just now, with the wind in it.
	func sway(i: int) -> Vector2: return where(i) + Vector2(sin(t * 1.3 + i * 1.9) * 3.0 + blow * (16.0 + sin(t * 15.0 + i) * 4.0), blow * sin(t * 11.0 + i * 2.0) * 6.0)

	func step(dt: float) -> void:
		bad = maxf(0.0, bad - dt * 2.0)
		gust = maxf(0.0, gust - dt)
		blow = move_toward(blow, 1.0 if gust > 0.0 and not ended else 0.0, dt * 3.5)
		if n >= 2 and gust <= 0.0 and not ended and not robot:
			next_gust -= dt
			if next_gust <= 0.0:
				gust = Settings.by(1.5, 2.3)
				next_gust = Settings.by(7.0, 4.2)
				Sound.play("whoosh", -10.0, 0.7)
		if ended: shown = minf(1.0, shown + dt)

	func _input(e: InputEvent) -> void:
		if ended: return
		for q: Array in WAYS:
			if e.is_action_pressed("g_" + q[0]):
				get_viewport().set_input_as_handled()
				at = next(at, q[1])
				Sound.play("tick", -14.0)
				return
		if e is InputEventMouseMotion:
			for i in o.stars.size():
				if where(i).distance_to(e.position) < 40: at = i
		if pressed(e):
			get_viewport().set_input_as_handled()
			_peg()

	func _draw() -> void:
		frame("", "" if ended else "Hold on. The wind's got the tags." if gust > 0.0 else "%s to a star, %s to pin it. Follow the numbers." % [Controls.key("move"), Controls.key("use")])
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("141a48"), Color("5a4a86"))
		text(area.position + Vector2(24, 48), o.head, 40, UI.PINK, Kit.neon)
		for i in 60: draw_circle(r.position + Vector2(fmod(i * 173.0, 850) + 12, fmod(i * 97.0, 400) + 8), 1.6, Color(1, 1, 1, 0.2 + 0.2 * sin(t * 2.0 + i)))
		for i in 5: # what's already out, a long way down
			var at_ := r.position + Vector2(64 + i * 180, 392)
			draw_line(at_ + Vector2(-90 if i else -62, 0), at_ + Vector2(90, 0), Color("cfc4e4", 0.5), 2)
			var flap := Vector2(blow * 26.0 + sin(t * 2.0 + i) * 3.0, blow * sin(t * 13.0 + i) * 5.0)
			draw_colored_polygon(PackedVector2Array([at_ + Vector2(-34, 0), at_ + Vector2(34, 0), at_ + Vector2(32, 40) + flap, at_ + Vector2(-34, 40) + flap]), [Color("8a94cc"), Color("a888bc"), Color("7aa0b8")][i % 3].darkened(0.25))
			for k: float in [-28.0, 28.0]: draw_rect(Rect2(at_ + Vector2(k - 2, -5), Vector2(4, 11)), Color("e0c8a0"))
		if blow > 0.0: for i in 14: # you can see it coming
			var x := fposmod(i * 211.0 + t * 1100.0, 1000.0) - 60.0
			var y := 24.0 + fmod(i * 89.0, 390.0)
			var a := clampf(x, 0.0, 874.0)
			var b := clampf(x + 70.0, 0.0, 874.0)
			if b > a: draw_line(r.position + Vector2(a, y), r.position + Vector2(b, y + 3), Color(1, 1, 1, 0.22 * blow), 2)
		for i in range(1, n): draw_line(sway(i - 1), sway(i), Color("ffe08a", 0.9), 4)
		if n > 0 and not ended: draw_line(sway(n - 1), sway(at), Color(1, 1, 1, 0.2), 2)
		for i in o.stars.size():
			var c := sway(i)
			var lit: bool = i < n
			var big := 17.0 + sin(t * 3.0 + i) * 2.0
			var pts := PackedVector2Array()
			for k in 10: pts.append(c + Vector2.from_angle(k * TAU / 10 - PI / 2) * (big * 1.25 if k % 2 == 0 else big * 0.6))
			if lit: draw_circle(c, big * 1.7, Color(1.0, 0.88, 0.54, 0.15))
			draw_colored_polygon(pts, Color("ffe08a") if lit else Color("9aa8e0"))
			for x: float in [-4.5, 4.5]: # they've all got their eyes on you
				if lit: draw_arc(c + Vector2(x, 0), 2.6, PI, TAU, 6, Color("6a4a20"), 2.0)
				else: draw_circle(c + Vector2(x, -1), 2.0, Color("20204a"))
			if not lit:
				var w := absf(cos(blow * PI)) if gust <= 0.0 or blow < 1.0 else 1.0
				var back := blow > 0.5
				draw_set_transform(c + Vector2(31, 25), blow * (0.35 + sin(t * 17.0 + i) * 0.2), Vector2(maxf(0.08, w), 1.0))
				draw_rect(Rect2(-17, -13, 34, 26), Color("f4ead6") if not back else Color("cdbfa4"))
				if not back: draw_string(Kit.bold, Vector2(-17, 7), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 34, 20, Color("2a1c30"))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if i == at and not ended: draw_arc(c, 31, 0, TAU, 32, UI.PINK if bad > 0.0 else UI.TEAL, 4)
		if ended:
			for q: Array in o.get("art", []): draw_polyline(PackedVector2Array(q.map(func(v: Vector2) -> Vector2: return area.position + Vector2(90, 90) + v * Vector2(700, 340))), Color(1, 0.8, 0.9, shown * 0.8), 5)
			middle(area.position + Vector2(440, 531), o.name, 36, Color(1, 0.94, 0.8, shown), Kit.neon)


## Callers on the left, people on the right. Listen, then plug the right two together.
class Board extends Mini:
	var n := 0
	var at := 0
	var said := ""
	var good := true
	var hold := 0.0
	var joined: Array = []

	func party() -> Array: return ["paper", Color("ffe08a")]
	func auto() -> void:
		if hold <= 0.0:
			at = o.calls[n][1]
			_plug()

	func step(dt: float) -> void:
		if hold > 0.0:
			hold -= dt if not robot else 9.0
			if hold <= 0.0 and good:
				n += 1
				if n >= o.calls.size():
					n = o.calls.size() - 1
					hold = 99.0
					end(1.0, 0.1)
			if hold <= 0.0: said = ""

	func _plug() -> void:
		if hold > 0.0 or ended: return
		good = at == int(o.calls[n][1])
		said = o.calls[n][2] if good else o.wrong[at]
		hold = 1.6 + said.length() * 0.035
		if good:
			joined.append(at)
			puff(slot(at).position + Vector2(24, 24), Color("ffe08a"), 10, "star", 200.0)
		Sound.play("lock" if good else "bonk", -5.0)

	func slot(i: int) -> Rect2: return Rect2(area.position + Vector2(500, 84 + i * 58), Vector2(350, 48))

	func carries(way: String) -> bool: return way in ["up", "down"]

	func _input(e: InputEvent) -> void:
		if ended: return
		if hold > 0.0:
			if pressed(e) and hold < 90.0: hold = minf(hold, 0.02)
			if good or not (e.is_action_pressed("g_down") or e.is_action_pressed("g_up")): return
			hold = 0.0 # that's them told: on to somebody else
			said = ""
		if e.is_action_pressed("g_down"): at = Nudge.along(at, 1, o.to.size()); Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_up"): at = Nudge.along(at, -1, o.to.size()); Sound.play("tick", -14.0)
		elif e is InputEventMouseMotion:
			for i in o.to.size():
				if slot(i).has_point(e.position): at = i
		elif pressed(e):
			get_viewport().set_input_as_handled()
			_plug()

	func _draw() -> void:
		frame("", "%s to choose who it's for, %s to put them through." % [Controls.key("move"), Controls.key("use")])
		text(area.position + Vector2(26, 52), "Putting you through", 44, UI.PINK, Kit.neon)
		var r0 := Rect2(area.position + Vector2(2, 66), Vector2(876, 432))
		draw_rect(r0, Color("3c2430"))
		for i in 12: draw_line(r0.position + Vector2(0, 36 * i), r0.position + Vector2(876, 36 * i), Color(0, 0, 0, 0.16), 2)
		# the desk, and what's been left on it: a cup, a bell, and somebody's knitting
		var desk := Rect2(area.position + Vector2(2, 400), Vector2(876, 98))
		draw_rect(desk, Color("7a5230"))
		draw_rect(Rect2(desk.position, Vector2(876, 9)), Color("a87a48"))
		for i in 3: draw_line(desk.position + Vector2(0, 34 + i * 24), desk.position + Vector2(876, 34 + i * 24), Color("5e3c22"), 2)
		var cup := desk.position + Vector2(336, 14)
		draw_arc(cup + Vector2(28, -18), 11, -PI / 2, PI / 2, 10, Color("d8e4e8"), 5, true)
		draw_rect(Rect2(cup + Vector2(-24, -36), Vector2(50, 36)), Color("e8f0f0"))
		draw_rect(Rect2(cup + Vector2(-24, -22), Vector2(50, 7)), Color("4a8a9a"))
		for i in 2: draw_arc(cup + Vector2(-8 + i * 16, -52 - fmod(t * 9.0 + i * 5.0, 10.0)), 6, -1.2, 1.2, 8, Color(1, 1, 1, 0.3), 3, true)
		var wool := desk.position + Vector2(700, 0)
		draw_rect(Rect2(wool + Vector2(-130, 2), Vector2(116, 60)), Color("c86a8a"))
		for i in 4: draw_line(wool + Vector2(-130, 12 + i * 14), wool + Vector2(-14, 12 + i * 14), Color("e89ab0"), 4)
		draw_polyline(PackedVector2Array([wool + Vector2(-16, 58), wool + Vector2(20, 66), wool + Vector2(44, 34)]), Color("c86a8a"), 4, true)
		draw_circle(wool + Vector2(56, 22), 28, Color("c86a8a"))
		for i in 3: draw_arc(wool + Vector2(56, 22), 9.0 + i * 8.0, i * 1.1, i * 1.1 + 2.6, 12, Color("e89ab0"), 3, true)
		var box := Rect2(area.position + Vector2(28, 84), Vector2(400, 210))
		draw_rect(box, Color("fff4dc"))
		draw_colored_polygon(PackedVector2Array([box.end + Vector2(-290, -1), box.end + Vector2(-240, -1), box.end + Vector2(-284, 26)]), Color("fff4dc"))
		text(box.position + Vector2(18, 34), "Caller %d of %d" % [n + 1, o.calls.size()], 21, Color("a8483a"), Kit.bold)
		para(Kit.ui, box.position + Vector2(18, 72), "\"%s\"" % o.calls[n][0], HORIZONTAL_ALIGNMENT_LEFT, 364, 25, -1, Color("3a2030"))
		# whoever it is, on the end of the line. It bobs about while it's talking
		var talk := 1.0 if hold <= 0.0 else 0.0
		var c := area.position + Vector2(118, 352)
		var bob := Vector2(sin(t * 23.0), cos(t * 19.0)) * 2.0 * talk
		draw_colored_polygon(PackedVector2Array([c + Vector2(-58, 38), c + Vector2(58, 38), c + Vector2(36, -6), c + Vector2(-36, -6)]), Color("c8404a"))
		draw_circle(c + Vector2(0, 16), 19, Color("f4e4cc"))
		for i in 8: draw_circle(c + Vector2(0, 16) + Vector2.from_angle(i * TAU / 8.0) * 12.0, 2.8, Color("5a3a3a"))
		draw_arc(c + bob + Vector2(0, 6), 50, PI * 1.12, PI * 1.88, 18, Color("e0545c"), 15, true)
		for q: float in [-1.0, 1.0]: draw_circle(c + bob + Vector2(q * 47, -10), 14, Color("e0545c"))
		if hold <= 0.0: for i in 3: draw_arc(c + Vector2(66, -20), 14.0 + i * 10.0 + fmod(t * 14.0, 10.0), -0.7, 0.5, 8, Color("ffe08a", 0.7 - i * 0.2), 3, true)
		# the board, and a light over every hole
		draw_rect(Rect2(area.position + Vector2(488, 74), Vector2(374, 306)), Color("8a6234"))
		draw_rect(Rect2(area.position + Vector2(488, 74), Vector2(374, 306)), Color("d8a850"), false, 4)
		for i in o.to.size():
			var r := slot(i)
			var on: bool = i == at
			draw_rect(r, Color("5a2c44") if on else Color("2a1a26"))
			draw_rect(r, UI.PINK if on else Color("a87a3a"), false, 3 if on else 2)
			draw_circle(r.position + Vector2(24, 24), 13, Color("d8a850"))
			draw_circle(r.position + Vector2(24, 24), 8, Color.BLACK)
			var lamp := r.position + Vector2(322, 24)
			if i in joined: draw_circle(lamp, 17, Color(1.0, 0.88, 0.54, 0.25))
			draw_circle(lamp, 9, Color("ffe08a") if i in joined else Color("4a3440"))
			text(r.position + Vector2(48, 32), o.to[i], 23, UI.TEXT if on else Color("c8b0b8"))
		for k in joined.size(): # the ones that are through already, and they've stayed put
			if k < joined.size() - 1 or hold <= 0.0: _cord(area.position + Vector2(300 + k * 26, 396), slot(joined[k]).position + Vector2(24, 24), [Color("4a8a9a"), Color("d8a03a"), Color("7a6ab0"), Color("5a9a5a"), Color("c86a8a")][k % 5], 5.0)
		_cord(c + Vector2(58, 26), slot(at).position + Vector2(24, 24) + (Vector2(-26, 0) if hold <= 0.0 else Vector2.ZERO), Color("e8404e"), 8.0)
		if said != "":
			draw_rect(Rect2(area.position + Vector2(24, 408), Vector2(832, 82)), Color(0.08, 0.04, 0.1, 0.9))
			para(Kit.ui, area.position + Vector2(40, 440), said, HORIZONTAL_ALIGNMENT_CENTER, 800, 25, -1, UI.TEAL if good else UI.PINK)

	func _cord(from: Vector2, to: Vector2, c: Color, w: float) -> void:
		var l := PackedVector2Array()
		for i in 17: l.append(from.lerp(to, i / 16.0) + Vector2(0, sin(i / 16.0 * PI) * 46.0))
		draw_polyline(l, c.darkened(0.45), w + 3.0, true)
		draw_polyline(l, c, w, true)
		draw_circle(to, w * 0.9, Color("e8d8b0"))


## He won't stand still. Keep the light on him.
class Spot extends Mini:
	var light := Vector2(440, 260)
	var him := Vector2(440, 352) # with his feet on the boards
	var won := 0.0
	var said := ""
	var whale := 0.0 # how far across it's got, once it's on
	var _a := 0.0 # how far through his walk he is
	var _k := -1

	func party() -> Array: return ["star", Color("ffe8a0")]
	func auto() -> void: light = him

	func step(dt: float) -> void:
		if ended: return
		var still := smoothstep(0.84, 0.92, won) # and by the end he's standing there
		_a += dt * 0.8
		him = him.lerp(Vector2(440 + sin(_a * 1.1) * 300 + sin(_a * 2.7) * 70, 352 + sin(_a * 1.9) * 14).lerp(Vector2(440, 352), still), minf(1.0, dt * 6.0))
		if won > 0.4 and whale < 1.0 and not robot:
			if whale == 0.0: Sound.play("whale", -10.0)
			whale = minf(1.0, whale + dt / 5.5)
		light = (light + Controls.stick() * dt * 620.0).clamp(Vector2(60, 120), Vector2(820, 440))
		var on := light.distance_to(him) < Settings.by(120.0, 92.0)
		won = clampf(won + (dt if on else -dt * 0.35) * (0.075 if not robot else 3.0), 0.0, 1.0)
		var k := int(won * o.lines.size() * 0.999)
		if k > _k:
			_k = k
			said = o.lines[k]
			if k > 0: puff(area.position + him + Vector2(0, -60), Color("ffe8a0"), 7, "star", 170.0)
			if fuss and k > 0: fuss.joy = 0.8
			Sound.play("paper", -10.0)
		if won >= 1.0:
			Sound.play("cheer")
			end(1.0, 1.2 if not robot else 0.0)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion: light = (e.position - area.position).clamp(Vector2(60, 120), Vector2(820, 440))

	## Painted, on wheels, going right to left. Cut off at the wings.
	func _whale(at: Vector2) -> void:
		var side := func(x: float) -> float: return clampf(x, area.position.x, area.end.x)
		var body := PackedVector2Array()
		var belly := PackedVector2Array()
		for k in 21:
			var x := k / 20.0
			var top := pow(sin(pow(x, 0.62) * PI), 0.75) * 92.0
			body.append(Vector2(side.call(at.x - 124.0 + x * 248.0), at.y + 26.0 - top))
			belly.append(Vector2(side.call(at.x - 124.0 + x * 248.0), at.y + 26.0 + sin(x * PI) * 34.0))
		if body[20].x - body[0].x < 4.0: return
		for k in 20: if body[k + 1].x - body[k].x > 0.5: # in slices, so it can be half on
			draw_colored_polygon(PackedVector2Array([body[k], body[k + 1], Vector2(belly[k + 1].x, belly[k + 1].y + 1), Vector2(belly[k].x, belly[k].y + 1)]), Color("4a7a9a"))
			draw_line(Vector2(body[k].x, at.y + 26), Vector2(body[k].x, belly[k].y), Color("d8e8ec", 0.5), 3)
		draw_polyline(body, Color("8ab8cc"), 4, true)
		var inside := func(x: float, w: float) -> bool: return x - w > area.position.x and x + w < area.end.x
		if inside.call(at.x - 78.0, 8.0):
			draw_circle(at + Vector2(-78, 2), 8, Color.WHITE)
			draw_circle(at + Vector2(-80, 3), 4, UI.BACK)
		if inside.call(at.x + 132.0, 32.0): draw_colored_polygon(PackedVector2Array([at + Vector2(110, 18), at + Vector2(160, -34), at + Vector2(140, 10), at + Vector2(164, 40)]), Color("4a7a9a"))
		for x: float in [-60.0, 50.0]: if inside.call(at.x + x, 11.0):
			draw_circle(at + Vector2(x, 62), 11, Color("2a1a14"))
			draw_circle(at + Vector2(x, 62), 4, Color("a87a4a"))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.01, 0.05, 0.86))
		var q := area.position
		draw_rect(area, Color("1a0a16"))
		for i in 22: draw_rect(Rect2(q + Vector2(i * 40, 0), Vector2(38, 420)), Color("4a0e22") if i % 2 else Color("3c0a1c"))
		for i in 22: # the folds
			draw_rect(Rect2(q + Vector2(i * 40, 0), Vector2(9, 412)), Color(0, 0, 0, 0.28))
			draw_rect(Rect2(q + Vector2(i * 40 + 20, 0), Vector2(7, 412)), Color(1.0, 0.5, 0.5, 0.07))
		for i in 11: # and the frill along the top, with gold on
			var at := q + Vector2(40 + i * 80, 0)
			var pts := PackedVector2Array([at + Vector2(-40, 0)])
			for k in 13: pts.append(at + Vector2(-40 + k * 80.0 / 12.0, 12 + sin(k * PI / 12.0) * 13.0))
			pts.append(at + Vector2(40, 0))
			draw_colored_polygon(pts, Color("5e1430"))
			draw_polyline(pts.slice(1, 14), Color("d8a04a"), 4.0, true)
		draw_rect(Rect2(q + Vector2(0, 412), Vector2(880, 128)), Color("4a2c1a"))
		for i in 5: draw_rect(Rect2(q + Vector2(0, 412 + i * 26), Vector2(880, 2)), Color(0, 0, 0, 0.25))
		draw_rect(Rect2(q + Vector2(0, 408), Vector2(880, 6)), Color("7a4c2a"))
		var beam := PackedVector2Array([q + Vector2(430, 0), q + Vector2(450, 0)])
		for k in 17: beam.append(q + light + Vector2.from_angle(k * PI / 16.0) * 94.0) # round the bottom of the pool, so there's no edge across it
		draw_colored_polygon(beam, Color(1.0, 0.93, 0.7, 0.07))
		for r: Array in [[116.0, 0.08], [106.0, 0.1], [94.0, 0.2]]: draw_circle(q + light, r[0], Color(1.0, 0.93, 0.7, r[1]))
		var pic := Figures.pic("Iggy", fmod(t, 3.0) > 2.0, true)
		var lit := light.distance_to(him) < 100
		var r := Rect2(q + him - Vector2(84, 84) + Vector2(0, -absf(sin(t * 9.0)) * 9.0 * (1.0 - smoothstep(0.84, 0.92, won))), Vector2(168, 168))
		if pic: draw_texture_rect(pic, r, false, Color.WHITE if lit else Color(0.3, 0.25, 0.4))
		else: draw_circle(r.get_center(), 50, UI.PINK)
		if whale > 0.0 and whale < 1.0: _whale(q + Vector2(lerpf(1010.0, -130.0, whale), 352 + sin(whale * 40.0) * 7.0))
		Fuss.crowd(self, Rect2(q + Vector2(2, 398), Vector2(876, 80)), "lamps", 15, won)
		draw_rect(Rect2(q + Vector2(0, 476), Vector2(880, 64)), Color("1a1022"))
		text(q + Vector2(26, 74), "Keep the light on Iggy", 44, UI.PINK, Kit.neon)
		bar(q + Vector2(560, 44), 290, won, UI.AMBER)
		middle(q + Vector2(440, 516), said if whale <= 0.0 or whale >= 0.75 else "The whale's remembered how to come on.", 25, UI.TEXT)
		middle(q + Vector2(440, 572), "Move the light: %s" % Controls.key("move"), 21, UI.TEXT)


## Down a mountain on a tea tray. Left and right, and mind the furniture. `good` is what to pick up and `bad` is what to miss.
class Sled extends Mini:
	var x := 0.0
	var lean := 0.0
	var gone := 0.0
	var hurt := 0.0
	var got := 0
	var things: Array = [] # [how far down, how far across, 0 for good and 1 to 3 for not, had]
	var _been := PackedVector2Array() # [how far across, how far down]
	var _bits: Array = [] # snow in the air: [where, which way, how much of it's left]
	const LONG := 100.0

	func party() -> Array: return ["dot", Color("ffffff")]
	func poor() -> float: return 0.3
	func begin() -> void:
		var last := 0.0
		for i in 38:
			var good := i % 3 == 1
			last = clampf(last + randf_range(-0.9, 0.9), -1.0, 1.0) if good else last
			things.append([8.0 + i * 2.4, last if good else clampf(-last * 0.4 + randf_range(-0.9, 0.9), -1.0, 1.0), 0 if good else 1 + randi() % 3, false])

	func step(dt: float) -> void:
		if ended: return
		hurt = maxf(0.0, hurt - dt)
		var pace := (7.0 + gone * 0.05) * Settings.by(0.7, 1.0) * (0.35 if hurt > 0.0 else 1.0)
		gone += pace * dt * (1.0 if not robot else 20.0)
		lean = lerpf(lean, leaning(area.get_center().x + x * 330.0), minf(1.0, dt * 5.0))
		x = clampf(x + lean * dt * 1.9, -1.05, 1.05)
		if _been.is_empty() or gone - _been[-1].y > 0.12: _been.append(Vector2(x, gone))
		while _been.size() > 60: _been.remove_at(0)
		for q: Array in _bits:
			q[0] += q[1] * dt
			q[2] -= dt * 2.4
		_bits = _bits.filter(func(q: Array) -> bool: return q[2] > 0.0)
		if absf(lean) > 0.35 and _bits.size() < 60: _spray(1, Vector2(-signf(lean) * 150.0, -70.0), 60.0)
		for q: Array in things:
			if q[3] or absf(q[0] - gone) > 0.8: continue
			if absf(q[1] - x) < (0.24 if q[2] == 0 else 0.17):
				q[3] = true
				if q[2] == 0:
					got += 1
					puff(Vector2(area.get_center().x + x * 330.0, _down(gone)), Color("ff8a7a"), 8, "star")
					Sound.play("chime", -6.0, 0.8 + got * 0.06)
				elif hurt <= 0.0:
					hurt = 0.8
					_spray(18, Vector2(0, -60), 260.0)
					Sound.play("bonk", -4.0)
		if gone >= LONG: end(got / 13.0, 0.5 if not robot else 0.0)

	func auto() -> void: pass

	func _spray(n: int, way: Vector2, wide: float) -> void:
		for i in n: _bits.append([Vector2(area.get_center().x + x * 330.0, _down(gone) + 20.0), way + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * wide, randf_range(0.6, 1.0)])

	func _down(d: float) -> float: return area.position.y + 190.0 + (d - gone) * 40.0

	## Something soft-edged and round that the light's coming past, from the top left.
	func _shade(at: Vector2, w: float, h: float) -> void:
		draw_set_transform(at, 0.0, Vector2(1.0, h / w))
		draw_circle(Vector2.ZERO, w, Color(0.28, 0.3, 0.56, 0.22))
		draw_circle(Vector2.ZERO, w * 0.72, Color(0.28, 0.3, 0.56, 0.2))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _pine(at: Vector2, big: float) -> void:
		_shade(at + Vector2(20, 12) * big, 34 * big, 13 * big)
		draw_rect(Rect2(at + Vector2(-5, 8) * big, Vector2(10, 14) * big), Color("5a3a26"))
		for k in 4:
			var y := -62.0 + k * 19.0
			var w := 15.0 + k * 8.0
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, y) * big, at + Vector2(-w, y + 32) * big, at + Vector2(0, y + 38) * big, at + Vector2(w, y + 32) * big]), Color("1f4238").lightened(0.05 * (3 - k)))
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, y) * big, at + Vector2(-w, y + 32) * big, at + Vector2(-w * 0.35, y + 25) * big]), Color("e8eefc", 0.85))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.08, 0.8))
		var jolt := Vector2(sin(t * 61.0), cos(t * 53.0)) * 6.0 * clampf(hurt - 0.45, 0.0, 0.35) / 0.35
		var c := area.get_center().x
		var top := area.position.y
		var low := area.end.y
		draw_polygon(PackedVector2Array([area.position, Vector2(area.end.x, top), area.end, Vector2(area.position.x, low)]), PackedColorArray([Color("c4cdee"), Color("b4bee4"), Color("e2e8fa"), Color("d2d9f4")]))
		for i in 12: # folds in the linen going by, each lit along the top and shaded underneath
			var y := top + fposmod(i * 60.0 - gone * 40.0, 720.0) - 90.0
			var up := PackedVector2Array()
			var under_ := PackedVector2Array()
			for k in 23:
				var hump := sin(k * 0.45 + i * 2.3) * 16.0 + sin(k * 0.9 + i) * 5.0
				up.append(Vector2(area.position.x + k * 40, clampf(y + hump, top, low)))
				under_.append(Vector2(area.position.x + k * 40, clampf(y + hump + 9.0 + 9.0 * absf(sin(k * 0.3 + i)), top, low)))
			if y < top - 20 or y > low - 24: continue
			for k in 22: if under_[k].y - up[k].y > 1.0 and under_[k + 1].y - up[k + 1].y > 1.0: draw_colored_polygon(PackedVector2Array([up[k], up[k + 1], under_[k + 1], under_[k]]), Color(0.42, 0.46, 0.76, 0.2))
			draw_polyline(up, Color(1, 1, 1, 0.6), 3.0, true)
		for w: float in [-11.0, 11.0]: # where you've been
			var l := PackedVector2Array()
			for q: Vector2 in _been:
				var y := _down(q.y)
				if y > top + 62: l.append(Vector2(c + q.x * 330.0 + w, y))
			if l.size() > 1: draw_polyline(l, Color(0.4, 0.44, 0.72, 0.4), 5.0, true)
		for side: float in [-1.0, 1.0]: # trees along both edges, so it goes by
			for i in 7:
				var y := top + fposmod(i * 97.0 + (40.0 if side > 0.0 else 0.0) - gone * 40.0, 679.0) - 20.0
				if y > top + 40 and y < low - 24: _pine(Vector2(c + side * (406.0 - 5.0 * (i % 2)), y), 0.6)
		for q: Array in things:
			var at := Vector2(c + q[1] * 330.0, _down(q[0]))
			if q[3] and q[2] == 0 or at.y < top + 20 or at.y > low - 34: continue
			match q[2]:
				0:
					_shade(at + Vector2(5, 26), 22, 8)
					at.y += sin(t * 5.0 + q[0]) * 4.0 - 4.0
					draw_circle(at, 34, Color(1.0, 0.85, 0.5, 0.22))
					for r: Array in [[3.0, Color("7a1420")], [0.0, Color("d83a44")]]:
						draw_circle(at + Vector2(0, -20), 15 + r[0], r[1])
						draw_circle(at + Vector2(18, -5), 9 + r[0], r[1])
						draw_rect(Rect2(at + Vector2(-15, -20), Vector2(30, 34)).grow(r[0]), r[1])
					draw_line(at + Vector2(-8, -24), at + Vector2(-8, 4), Color("f08088"), 4)
					draw_rect(Rect2(at + Vector2(-19, 11), Vector2(38, 12)), Color("fff4e4"))
				1: _pine(at, 1.0)
				2: # a pillow, minding its own business
					_shade(at + Vector2(8, 20), 38, 12)
					var pts := PackedVector2Array()
					for k in 24:
						var v := Vector2.from_angle(k * TAU / 24.0)
						pts.append(at + Vector2(signf(v.x) * pow(absf(v.x), 0.45) * 36.0, signf(v.y) * pow(absf(v.y), 0.5) * 21.0))
					draw_colored_polygon(pts, Color("fbf6ea"))
					pts.append(pts[0])
					draw_polyline(pts, Color("c8a878"), 3.0, true)
					for k: float in [-1.0, 1.0]: draw_line(at + Vector2(k * 9.0, 3), at + Vector2(k * 17.0, 3), Color("6a5a70"), 2.5)
				_: # and an alarm clock
					_shade(at + Vector2(8, 24), 28, 10)
					var shy := Vector2(sin(t * 50.0 + q[0]) * 2.0, 0)
					for k: float in [-1.0, 1.0]:
						draw_line(at + Vector2(k * 12, 18), at + Vector2(k * 18, 29), Color("7a5420"), 5)
						draw_circle(at + shy + Vector2(k * 16, -24), 10, Color("d8a04a"))
					draw_circle(at + shy, 27, Color("8a5e24"))
					draw_circle(at + shy, 24, Color("d8a04a"))
					draw_circle(at + shy, 19, Color("fff4dc"))
					draw_line(at + shy, at + shy + Vector2(0, -13), UI.BACK, 3)
					draw_line(at + shy, at + shy + Vector2(9, -8), UI.BACK, 3)
		_rider(Vector2(c + x * 330.0, _down(gone)) + jolt)
		for q: Array in _bits: if q[0].y > top + 62 and q[0].y < low - 6: draw_circle(q[0], 5.0 * q[2] + 1.0, Color(1, 1, 1, 0.85 * q[2]))
		draw_rect(area, UI.LINE, false, 3)
		draw_rect(Rect2(area.position, Vector2(880, 62)), Color(0.08, 0.04, 0.12, 0.85))
		text(area.position + Vector2(24, 44), o.get("head", "Downhill"), 38, UI.PINK, Kit.neon)
		text(area.position + Vector2(700, 42), "%s %d" % [o.get("what", "Mittens"), got], 26, UI.AMBER, Kit.bold)
		bar(area.position + Vector2(360, 26), 300, gone / LONG, UI.TEAL)
		var how := "Steer: %s" % Controls.key("move")
		var w := Kit.bold.get_string_size(how, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		draw_rect(Rect2(c - w / 2 - 14, low - 42, w + 28, 34), Color(1, 1, 1, 0.7))
		middle(Vector2(c, low - 18), how, 21, Color("2a2444"), Kit.bold)

	## You, sat on a tea tray, going away from yourself.
	func _rider(me: Vector2) -> void:
		var top_: Color = Color(G.looks.top) if G.looks.get("top") is String else UI.TEAL
		_shade(me + Vector2(12, 16), 36, 26)
		draw_set_transform(me, -lean * 0.45 + (sin(t * 30.0) * 0.25 if hurt > 0.0 else 0.0), Vector2.ONE)
		var tray := PackedVector2Array()
		for k in 28:
			var v := Vector2.from_angle(k * TAU / 28.0)
			tray.append(Vector2(signf(v.x) * pow(absf(v.x), 0.6) * 27.0, signf(v.y) * pow(absf(v.y), 0.6) * 39.0))
		draw_colored_polygon(tray, Color("8a93a8"))
		var rim := tray.duplicate()
		rim.append(tray[0])
		draw_polyline(rim, Color("eef2fc"), 3.0, true)
		for k: float in [-1.0, 1.0]: # knees, and holding on
			draw_line(Vector2(k * 8, 4), Vector2(k * 10, 27), Color("2c3448"), 10)
			draw_circle(Vector2(k * 10, 28), 7, Color("20222e"))
			draw_line(Vector2(k * 13, -10), Vector2(k * 23, 8), top_.darkened(0.15), 8)
			draw_circle(Vector2(k * 23, 9), 5, Small3.own("skin"))
		draw_circle(Vector2(0, -4), 16, top_)
		draw_rect(Rect2(-16, -4, 32, 13), top_)
		var fly := PackedVector2Array() # a scarf, in the wind
		for k in 6: fly.append(Vector2(6 + lean * k * 5.0 + sin(t * 14.0 - k) * k * 1.4, -16 - k * 7.0))
		draw_polyline(fly, Color("e8b040"), 7.0, true)
		draw_circle(Vector2(0, -14), 12, Small3.own("hair"))
		draw_circle(Vector2(0, -10), 9, Small3.own("skin"))
		draw_line(Vector2(-9, -3), Vector2(9, -3), Color("e8b040"), 6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Round and round. `prizes` are what's on it, and the score is which one it stopped at.
class Wheel extends Mini:
	var turn := 0.0
	var pace := 5.0
	var braked := false
	var at := 0

	func auto() -> void: braked = true

	func _input(e: InputEvent) -> void:
		if ended or braked or t < 0.5 or not pressed(e): return
		get_viewport().set_input_as_handled()
		braked = true
		Sound.play("clunk")

	func step(dt: float) -> void:
		if ended: return
		var n: int = o.prizes.size()
		if braked: pace = move_toward(pace, 0.0, dt * (2.2 if not robot else 99.0))
		turn += pace * dt
		var was := at
		at = int(fposmod(-turn, TAU) / TAU * n) % n
		if was != at: Sound.play("tick", -12.0, 0.8 + pace * 0.08)
		if pace <= 0.0:
			Sound.play("win")
			for q: float in [-1.0, 1.0]: puff(area.get_center() + Vector2(q * 230, -120), Color("ffe08a"), 14, "paper", 330.0)
			end(float(at), 1.8 if not robot else 0.0)

	func _draw() -> void:
		frame(o.get("head", "The Wheel"), "%s stops it. Eventually." % Controls.key("use"))
		var c := area.get_center() + Vector2(0, -4)
		var n: int = o.prizes.size()
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		Small3.sky(self, r, Color("5a1c5a"), Color("b03a6a"))
		for i in 12:
			var a := i * TAU / 12.0 + t * 0.1
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * 215.0, c + Vector2.from_angle(a + 0.24) * 215.0]), Color(1, 1, 1, 0.06))
		for i in 2: # who's running it, and who's paying for it
			var who: String = ["The Host", "Burt"][i]
			var pic := Figures.pic(who, braked, true)
			var at_ := r.position + Vector2(116 + i * 644, 330 - (absf(sin(t * 8.0 + i)) * 12.0 if braked and not ended else 0.0))
			if pic: draw_texture_rect(pic, Rect2(at_ - Vector2(100, 100), Vector2(200, 200)), false)
		draw_circle(c, 208, Color("3a1430"))
		for i in n:
			var a := turn - PI / 2 + i * TAU / n
			var pts := PackedVector2Array([c])
			for k in 7: pts.append(c + Vector2.from_angle(a + k * TAU / n / 6.0) * 190.0)
			draw_colored_polygon(pts, Color.from_hsv(float(i) / n, 0.55, 0.85 if i == at else 0.5))
			draw_line(c, c + Vector2.from_angle(a) * 190.0, UI.AMBER, 3)
			draw_circle(c + Vector2.from_angle(a) * 198.0, 7, Color("fff0a0") if (i + int(t * 6.0)) % 2 or ended and int(t * 8.0) % 2 else Color("b0762a"))
		draw_circle(c, 34, UI.AMBER)
		draw_circle(c, 24, Color("ffe0a0"))
		var flick := fposmod(-turn, TAU / n) / (TAU / n) # it catches on every pin
		var tip := c + Vector2(-14.0 * (1.0 - flick) * minf(1.0, pace), -180)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-17, -222), c + Vector2(17, -222), tip]), UI.TEXT)
		var w := Kit.bold.get_string_size(o.prizes[at], HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 44
		draw_rect(Rect2(c.x - w / 2, area.end.y - 92, w, 46), Color(0.08, 0.04, 0.12, 0.92))
		draw_rect(Rect2(c.x - w / 2, area.end.y - 92, w, 46), UI.AMBER, false, 2)
		middle(Vector2(c.x, area.end.y - 58), o.prizes[at], 32, UI.AMBER, Kit.bold)


## A tune, one bit longer each time. Whoever's singing lights up: do it back. `who` is who's up, right, down and left, and `rounds` how long each go is.
class Choir extends Mini:
	const TUNE := [0, 2, 1, 3, 1, 0, 2, 3, 1, 2]
	const NOTE := [1.335, 1.122, 0.749, 0.891]
	var go := 0
	var line: Array = []
	var showing := -0.9 # how far through showing it we are
	var got := 0
	var lit := -1
	var glow := 0.0
	var wrong := 0.0
	var slips := 0
	var known := 0 # how much of it's the same as last time, where it grows
	var from_ := 0

	func party() -> Array: return ["paper", Color("ffd0e0")]
	func best_yet() -> float: return 1.0 / (1.0 + slips)

	func begin() -> void: _deal()

	func _deal() -> void:
		known = line.size() if o.get("grow", false) else 0
		if known > 0: # it's the same one, with a bit on the end
			for i in range(known, int(o.rounds[go])): line.append(TUNE[(from_ + i) % TUNE.size()])
			showing = -0.9
			got = 0
			return
		line = []
		var off := randi() % TUNE.size()
		from_ = off
		for i in int(o.rounds[go]): line.append(TUNE[(off + i + go * 3) % TUNE.size()])
		showing = -0.9
		got = 0

	func auto() -> void:
		if showing >= line.size(): _go(line[got])

	func _light(i: int, k := 1.0) -> void:
		lit = i
		glow = 1.0
		Sound.play("aah", -3.0, NOTE[i] * k)

	func step(dt: float) -> void:
		glow = maxf(0.0, glow - dt * 1.9)
		wrong = maxf(0.0, wrong - dt * 1.4)
		if ended or showing >= line.size(): return
		var was := floori(showing)
		showing += dt * Settings.by(1.35, 1.75) * (1.7 if showing >= 0.0 and showing < known else 1.0) * (1.0 if not robot else 30.0) # over the bit you know it goes quicker
		var now := floori(showing)
		if now != was and now >= 0 and now < line.size(): _light(line[now])

	func _go(i: int) -> void:
		if ended or showing < line.size(): return
		if line[got] == i:
			_light(i)
			got += 1
			if got < line.size(): return
			go += 1
			Sound.play("good", -8.0)
			if go == o.rounds.size(): end(1.0 / (1.0 + slips), 1.2 if not robot else 0.0)
			else: _deal()
		else:
			slips += 1
			wrong = 1.0
			_light(i, 0.94)
			showing = -1.4
			got = 0

	func _input(e: InputEvent) -> void:
		for i in 4:
			if e.is_action_pressed("g_" + WAYS[i][0]):
				get_viewport().set_input_as_handled()
				_go(i)
				return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var d: Vector2 = e.position - area.get_center()
			_go((1 if d.x > 0 else 3) if absf(d.x) > absf(d.y) * 1.4 else (2 if d.y > 0 else 0))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.05, 0.12, 0.84))
		var c := size / 2 + Vector2(0, 14 if size.y > 760 else 26)
		middle(Vector2(c.x, 78 if size.y > 760 else 56), o.get("head", "From the top"), 56 if size.y > 760 else 44, UI.PINK, Kit.neon)
		for i in 4:
			var at: Vector2 = c + WAYS[i][1] * Vector2(330, minf(188.0, size.y / 2 - 190))
			var on := glow if lit == i else 0.0
			var hot := Color.from_hsv([0.12, 0.5, 0.75, 0.94][i], 0.45, 0.7 + on * 0.3)
			if on > 0.0: draw_circle(at, 92 + on * 26.0, Color(hot, 0.25 * on))
			var name_: String = o.get("who", ["", "", "", ""])[i]
			middle(at + Vector2(0, 104), name_, 22, UI.TEXT if on > 0.0 else UI.DIM, Kit.bold)
			var face := Figures.pic(name_, on > 0.3)
			if face: # somebody from town
				var r := 74.0 + on * 10.0
				draw_texture_rect(face, Rect2(at - Vector2(r, r + 4), Vector2(r, r) * 2), false, Color(1, 1, 1).lerp(Color(0.62, 0.58, 0.7), 1.0 - on))
				draw_line(at + Vector2(-r, r - 4), at + Vector2(r, r - 4), hot, 3.0 + on * 4.0)
				continue
			var pts := PackedVector2Array() # a mountain
			for q: Vector2 in [Vector2(-104, 74), Vector2(-76, 4), Vector2(-52, -14), Vector2(-26, -70), Vector2(4, -84), Vector2(30, -62), Vector2(58, -8), Vector2(82, 10), Vector2(106, 74)]: pts.append(at + q)
			draw_colored_polygon(pts, Color("5a4a58").lerp(hot, 0.25 + on * 0.75))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-26, -70), at + Vector2(4, -84), at + Vector2(30, -62), at + Vector2(12, -50), at + Vector2(-6, -58)]), Color("f4f0f8"))
			for x: float in [-20.0, 20.0]: draw_arc(at + Vector2(x, -14), 10, 0.2, PI - 0.2, 10, UI.BACK, 4)
			draw_circle(at + Vector2(0, 22), 7.0 + on * 17.0, UI.BACK)
		var mine := showing >= line.size()
		for i in line.size(): draw_circle(Vector2(c.x + (i - (line.size() - 1) / 2.0) * 30, c.y + 4), 9, UI.TEAL if mine and i < got else UI.AMBER if not mine and i <= showing else Color(UI.TEAL, 0.45) if i < known else Color(1, 1, 1, 0.2))
		middle(Vector2(c.x, c.y - 24), "Ooh. Not quite. Listen again." if wrong > 0.0 or showing < -0.9 else "Now you" if mine else "You know this bit" if known > 0 and showing < known else "And now the new bit" if known > 0 else "Listen", 28, UI.PINK if wrong > 0.0 else UI.TEAL if mine else UI.AMBER, Kit.bold)
		middle(Vector2(c.x, size.y - 34), "Round %d of %d.  Point at who's next: %s" % [mini(go + 1, o.rounds.size()), o.rounds.size(), Controls.key("move")], 21, UI.TEXT)


## Pillows off a crane, one on top of another. `n` is how many. What hangs over's not a disaster: it's a pillow.
class Stack extends Mini:
	var pile: Array = [] # how far across each one is
	var x := 0.0
	var clock := 0.0
	var fall := -1.0 # how far down the one that's been let go is
	var lost := 0
	var tumble: Array = [] # [where, how fast, tilt]
	const W := 190.0
	const H := 46.0

	func party() -> Array: return ["feather", Color("fffaf0")]
	func poor() -> float: return 0.35
	func auto() -> void: _drop()
	func best_yet() -> float: return 1.0 if lost < 4 else 0.0 # only so many pillows in the machine

	func _top() -> float: return area.end.y - 96.0 - pile.size() * H

	func _input(e: InputEvent) -> void:
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		_drop()

	func _drop() -> void:
		if ended or fall >= 0.0 or clock < 0.25: return
		if robot: x = pile[-1] if not pile.is_empty() else 0.0
		fall = 0.0
		Sound.play("whoosh", -14.0, 1.3)

	func step(dt: float) -> void:
		clock += dt
		for q: Array in tumble:
			q[1] += dt * 900.0
			q[0].y += q[1] * dt
			q[2] += dt * 2.0
		if ended: return
		if fall < 0.0:
			x = sin(clock * (1.3 + pile.size() * 0.13) * Settings.by(0.75, 1.0)) * 300.0
			return
		fall += dt * (7.0 + fall * 6.0) * (1.0 if not robot else 20.0)
		if fall < 1.0: return
		var off: float = x - (pile[-1] if not pile.is_empty() else 0.0)
		if pile.is_empty() or absf(off) < W * Settings.by(0.62, 0.5): # the first can go anywhere
			pile.append(x)
			Sound.play("land", -6.0, 0.8 + pile.size() * 0.05)
			var at := Vector2(area.get_center().x + x, area.end.y - 96.0 - (pile.size() - 1) * H)
			puff(at, Color("fffaf0"), 7, "feather", 200.0)
			if absf(off) < 14.0 and pile.size() > 1:
				Sound.play("chime", -10.0)
				cry(at + Vector2(0, -34), Fresh.of(["Dead on.", "Snug.", "Like a glove. Like a pillow.", "Perfect."]))
			if pile.size() >= int(o.get("n", 7)):
				var lean := 0.0
				for i in range(1, pile.size()): lean += absf(pile[i] - pile[i - 1])
				Sound.play("win", -6.0)
				end(clampf(1.0 - lean / (pile.size() * W * 0.5), 0.0, 1.0), 1.4 if not robot else 0.0)
		else:
			lost += 1
			tumble.append([Vector2(x, _top()), 0.0, 0.0])
			Sound.play("rustle", 0.0, 0.7)
		fall = -1.0

	func _pillow(at: Vector2, tilt := 0.0) -> void:
		draw_set_transform(at, tilt, Vector2.ONE)
		var pts := PackedVector2Array()
		for i in 33:
			var a := i * TAU / 32
			pts.append(Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.4) * W / 2, signf(sin(a)) * pow(absf(sin(a)), 0.55) * H / 2))
		draw_colored_polygon(pts.slice(0, 32), Color("dccfc4"))
		draw_set_transform(at + Vector2(-2, -4).rotated(tilt), tilt, Vector2(0.95, 0.8))
		draw_colored_polygon(pts.slice(0, 32), Color("fbf6ea"))
		draw_set_transform(at, tilt, Vector2.ONE)
		draw_polyline(pts, Color("b89a78"), 3, true)
		for q: float in [-1.0, 1.0]: draw_line(Vector2(q * W * 0.42, 0), Vector2(q * W * 0.26, 4 * q), Color("dccab0"), 3, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08, 0.8))
		Small3.sky(self, area, Color("1c2a5a"), Color("c88a84"))
		for i in 30: draw_circle(area.position + Vector2(fmod(i * 197.0, 860.0) + 8, 84 + fmod(i * 71.0, 150.0)), 1.5 + i % 2, Color(1, 1, 1, 0.5))
		for i in 4: # the way down into it, cut in steps
			for q: float in [-1.0, 1.0]:
				var wide := 300.0 - i * 62.0
				var x0 := area.position.x if q < 0.0 else area.end.x - wide
				var y0 := area.position.y + 250.0 + i * 58.0
				draw_rect(Rect2(x0, y0, wide, area.end.y - y0), Color("8a7a96").lerp(Color("d8c0b0"), i / 3.0))
				draw_rect(Rect2(x0, y0, wide, 9), Color("f4ead8", 0.75))
				for k in 4: draw_line(Vector2(x0 + 30 + k * wide / 4.0, y0 + 18), Vector2(x0 + 24 + k * wide / 4.0, y0 + 50), Color(0.3, 0.2, 0.36, 0.22), 3)
		var c := area.get_center().x
		draw_rect(Rect2(area.position.x, area.end.y - 52, 880, 52), Color("5a4a5c"))
		for i in 11: draw_rect(Rect2(c - 326 + i * 60, area.end.y - 62, 30, 18), Color("6a4630")) # a good big pallet
		draw_rect(Rect2(c - 340, area.end.y - 74, 680, 13), Color("c8935a"))
		draw_rect(Rect2(c - 340, area.end.y - 74, 680, 4), Color("ecc08a"))
		draw_rect(Rect2(c - 340, area.end.y - 48, 680, 8), Color("8a5e3c"))
		for i in pile.size(): _pillow(Vector2(c + pile[i], area.end.y - 96.0 - i * H))
		var up := area.position.y + 122.0
		var y := up if fall < 0.0 else lerpf(up, _top(), clampf(fall, 0.0, 1.0))
		draw_rect(Rect2(area.position + Vector2(0, 62), Vector2(880, 12)), Color("c89a48"))
		draw_rect(Rect2(c + x - 26, area.position.y + 56, 52, 24), Color("8a5a34"))
		if not ended:
			if fall < 0.0:
				draw_line(Vector2(c + x, area.position.y + 78), Vector2(c + x, y - 34), UI.BACK, 4)
				for q: float in [-1.0, 1.0]: draw_line(Vector2(c + x, y - 34), Vector2(c + x + q * 60, y - 14), Color("a87a4a"), 4)
			_pillow(Vector2(c + x, y))
		for q: Array in tumble:
			if q[0].y < area.end.y - 66: _pillow(Vector2(c + q[0].x, q[0].y), q[2])
		draw_rect(area, UI.LINE, false, 3)
		draw_rect(Rect2(area.position, Vector2(880, 52)), Color(0.08, 0.04, 0.12, 0.9))
		text(area.position + Vector2(20, 38), o.get("head", "Best white"), 32, UI.PINK, Kit.neon)
		text(area.position + Vector2(730, 37), "%d of %d" % [pile.size(), int(o.get("n", 7))], 26, UI.AMBER, Kit.bold)
		draw_rect(Rect2(area.position.x + 2, area.end.y - 38, 876, 36), Color("1a1022"))
		middle(Vector2(c, area.end.y - 13), "%s lets go.%s" % [Controls.key("use"), "" if lost == 0 else "  (It's only a pillow.)"], 21, UI.TEXT)


## How hard to hit a ball, and a bit to one side or the other. `show` is told both each time they change, and draws where it'd go. The score's how hard.
class Swing extends Mini:
	var k := 0.35
	var turn := 0.0
	var _shown := Vector2(-1, 0)

	func _input(e: InputEvent) -> void:
		if ended: return
		if e is InputEventMouseMotion:
			k = clampf(k - e.relative.y * 0.0028, 0.0, 1.0)
			turn = clampf(turn + e.relative.x * 0.0022, -0.6, 0.6)
			return
		if t < 0.2 or not pressed(e): return
		get_viewport().set_input_as_handled()
		end(k, 0.15)

	func step(dt: float) -> void:
		if not ended:
			var s := Controls.stick()
			k = clampf(k - s.y * dt * 0.5, 0.0, 1.0)
			turn = clampf(turn + s.x * dt * 0.5, -0.6, 0.6)
		if _shown != Vector2(k, turn) and o.has("show"):
			if int(_shown.x * 11.0) != int(k * 11.0) and _shown.x >= 0.0: Sound.play("tick", -17.0, 0.7 + k * 0.9)
			_shown = Vector2(k, turn)
			o.show.call(k, turn)

	func _draw() -> void:
		var r := Rect2(size.x / 2 - 260, size.y - 196, 520, 122)
		draw_rect(r, Color("1a1022"))
		draw_rect(r, UI.LINE, false, 2.0)
		text(r.position + Vector2(18, 34), o.get("head", "Hit it"), 25, UI.TEAL, Kit.bold)
		var b := Rect2(r.position + Vector2(18, 48), Vector2(484, 22))
		for i in 44: draw_rect(Rect2(b.position + Vector2(i * 11, 0), Vector2(10, 22)), Color("5ad8a0").lerp(Color("ffb04a"), i / 44.0).lerp(Color("e8405a"), maxf(0.0, i / 22.0 - 1.0)) if i / 44.0 <= k else Color(1, 1, 1, 0.1))
		text(r.position + Vector2(18, 92), "A tap", 20, UI.DIM)
		text(r.position + Vector2(424, 92), "A wallop", 20, UI.DIM)
		middle(Vector2(size.x / 2, r.end.y - 9), "How hard, and which way: %s.  Hit it: %s" % [Controls.key("move"), Controls.key("use")], 20, UI.TEXT)
