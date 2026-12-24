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
		neat = lerpf(neat, float(n) / todo.size(), minf(1.0, dt * 9.0))

	func _go(way: int) -> void:
		if ended or n >= todo.size(): return
		if todo[n] == way:
			n += 1
			pull = 1.0
			Sound.play("rustle", -4.0, 0.9 + n * 0.05)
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

	func head() -> String: return "Make the bed"
	func hint() -> String: return "Pull the way the arrow points: %s" % Controls.key("move")
	func over_it(_c: Vector2) -> void: pass # on the pillow, under the blanket
	func under_it(_c: Vector2) -> void: pass # and anything there is to say about it

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.09, 0.72))
		fit(Vector2(1280, 790))
		var c := size / 2 + Vector2(0, 20)
		middle(Vector2(c.x, c.y - 270), head(), 58, UI.PINK, Kit.neon)
		var w := Vector2(250, 190)
		var mess := 1.0 - neat
		draw_rect(Rect2(c - w - Vector2(14, 34), w * 2 + Vector2(28, 48)), Color("5a3a2c"))
		draw_rect(Rect2(c - w, w * 2), Color("efe6d4"))
		for q: float in [-1.0, 1.0]:
			var pil := Rect2(c.x + q * 118 - 92, c.y - 172 + sin(q * 3.0) * 26 * mess, 184, 84)
			draw_rect(pil, Color("fffaf0"))
			draw_rect(pil, Color("c8b8b0"), false, 3)
		var over := PackedVector2Array() # the blanket's top edge, and its bottom one
		var under := PackedVector2Array()
		for i in 25:
			over.append(c + Vector2(-240 + i * 20, -56 + sin(i * 0.9 + 1.0) * 34 * mess))
			under.append(c + Vector2(-262 + i * 21.8, 194 + sin(i * 1.3) * 26 * mess))
		over_it(c)
		for i in 24: draw_colored_polygon(PackedVector2Array([over[i], over[i + 1], under[i + 1], under[i]]), Color("d8506a"))
		for k in 5:
			var l := PackedVector2Array()
			for i in 21: l.append(c + Vector2(-226 + i * 22.6, -8 + k * 42 + sin(i * 0.8 + k) * 20 * mess))
			draw_polyline(l, Color("ffb090") if k % 2 else Color("f07a80"), 9)
		if n < todo.size():
			var way: Vector2 = WAYS[todo[n]][1]
			var at := c + way * Vector2(320, 236) * (1.0 + sin(wait_ * 6.0) * 0.02) + Vector2(sin(miss * 40.0) * 12.0 * miss, 0)
			draw_circle(at, 50, Color(0.06, 0.03, 0.09, 0.9))
			draw_arc(at, 50, 0, TAU, 40, UI.TEAL if miss <= 0.0 else UI.PINK, 4)
			Small.arrow(self, at, way, 27, UI.TEAL if miss <= 0.0 else UI.PINK)
		else: middle(Vector2(c.x, c.y + 60), "Perfect.", 74, Color("fff0dc"), Kit.neon)
		under_it(c)
		for i in todo.size(): draw_circle(Vector2(c.x + (i - 3) * 30, c.y + 298), 8, UI.TEAL if i < n else Color(1, 1, 1, 0.2))
		middle(Vector2(c.x, c.y + 336), hint(), 21, UI.TEXT)


## Peg the stars back in their right order. `stars` are places from 0 to 1, in order; `name` is what it makes.
class Stars extends Mini:
	var at := 0
	var n := 0
	var bad := 0.0
	var shown := 0.0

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
			Sound.play("chime", -10.0, 0.8 + n * 0.08)
			if n == o.stars.size(): end(1.0, 2.6 if not robot else 0.0)
		elif at > n:
			bad = 1.0
			Sound.play("bonk", -12.0)

	func step(dt: float) -> void:
		bad = maxf(0.0, bad - dt * 2.0)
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
		frame("", "%s to a star, %s to peg it. Follow the numbers on the laundry tags." % [Controls.key("move"), Controls.key("use")])
		text(area.position + Vector2(26, 50), o.head, 44, UI.PINK, Kit.neon)
		for i in 60: draw_circle(area.position + Vector2(fmod(i * 173.0, 860) + 10, fmod(i * 97.0, 440) + 62), 1.6, Color(1, 1, 1, 0.12 + 0.12 * sin(t * 2.0 + i)))
		for i in range(1, n): draw_line(where(i - 1), where(i), Color("ffe08a", 0.9), 4)
		if n > 0 and not ended: draw_line(where(n - 1), where(at), Color(1, 1, 1, 0.2), 2)
		for i in o.stars.size():
			var c := where(i)
			var lit: bool = i < n
			var r := 17.0 + sin(t * 3.0 + i) * 2.0
			var pts := PackedVector2Array()
			for k in 10: pts.append(c + Vector2.from_angle(k * TAU / 10 - PI / 2) * (r * 1.25 if k % 2 == 0 else r * 0.6))
			if lit: draw_circle(c, r * 1.7, Color(1.0, 0.88, 0.54, 0.15))
			draw_colored_polygon(pts, Color("ffe08a") if lit else Color("7a88c0"))
			if not lit:
				var tag := Rect2(c + Vector2(14, 12), Vector2(34, 26))
				draw_rect(tag, Color("f4ead6"))
				middle(tag.get_center() + Vector2(0, 7), str(i + 1), 20, Color("2a1c30"), Kit.bold)
			if i == at and not ended: draw_arc(c, 31, 0, TAU, 32, UI.PINK if bad > 0.0 else UI.TEAL, 4)
		if ended:
			for q: Array in o.get("art", []): draw_polyline(PackedVector2Array(q.map(func(v: Vector2) -> Vector2: return area.position + Vector2(90, 90) + v * Vector2(700, 340))), Color(1, 0.8, 0.9, shown * 0.8), 5)
			middle(area.position + Vector2(440, 496), o.name, 40, Color(1, 0.94, 0.8, shown), Kit.neon)


## Callers on the left, people on the right. Listen, then plug the right two together.
class Board extends Mini:
	var n := 0
	var at := 0
	var said := ""
	var good := true
	var hold := 0.0
	var joined: Array = []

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
		if good: joined.append(at)
		Sound.play("lock" if good else "bonk", -5.0)

	func slot(i: int) -> Rect2: return Rect2(area.position + Vector2(500, 84 + i * 58), Vector2(350, 48))

	func _input(e: InputEvent) -> void:
		if ended: return
		if hold > 0.0:
			if pressed(e) and hold < 90.0: hold = minf(hold, 0.02)
			return
		if e.is_action_pressed("g_down"): at = (at + 1) % o.to.size(); Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_up"): at = (at + o.to.size() - 1) % o.to.size(); Sound.play("tick", -14.0)
		elif e is InputEventMouseMotion:
			for i in o.to.size():
				if slot(i).has_point(e.position): at = i
		elif pressed(e):
			get_viewport().set_input_as_handled()
			_plug()

	func _draw() -> void:
		frame("", "%s to choose who it's for, %s to put them through." % [Controls.key("move"), Controls.key("use")])
		text(area.position + Vector2(26, 52), "Putting you through", 44, UI.PINK, Kit.neon)
		var box := Rect2(area.position + Vector2(28, 84), Vector2(400, 280))
		draw_rect(box, Color("2a1a34"))
		draw_rect(box, UI.LINE, false, 2)
		text(box.position + Vector2(18, 34), "Caller %d of %d" % [n + 1, o.calls.size()], 21, UI.AMBER, Kit.bold)
		para(Kit.ui, box.position + Vector2(18, 72), "\"%s\"" % o.calls[n][0], HORIZONTAL_ALIGNMENT_LEFT, 364, 25, -1, UI.TEXT)
		for i in o.to.size():
			var r := slot(i)
			var on: bool = i == at
			draw_rect(r, Color(1.0, 0.5, 0.66, 0.25) if on else Color("2a1a34"))
			draw_rect(r, UI.PINK if on else UI.LINE, false, 2)
			draw_circle(r.position + Vector2(24, 24), 10, Color.BLACK)
			draw_circle(r.position + Vector2(24, 24), 6, Color("ffe08a") if i in joined else Color("50405c"))
			text(r.position + Vector2(48, 32), o.to[i], 23, UI.TEXT if on else UI.DIM)
		var from := box.end + Vector2(0, -60)
		var to := slot(at).position + Vector2(24, 24)
		var l := PackedVector2Array()
		for i in 17:
			var k := i / 16.0
			l.append(from.lerp(to, k) + Vector2(0, sin(k * PI) * 46.0))
		draw_polyline(l, Color("d83a4a"), 8)
		if said != "": para(Kit.ui, area.position + Vector2(40, 412), said, HORIZONTAL_ALIGNMENT_CENTER, 800, 25, -1, UI.TEAL if good else UI.PINK)


## He won't stand still. Keep the light on him.
class Spot extends Mini:
	var light := Vector2(440, 260)
	var him := Vector2(440, 330)
	var won := 0.0
	var said := ""
	var _k := -1

	func auto() -> void: light = him

	func step(dt: float) -> void:
		if ended: return
		var a := t * 0.8
		him = Vector2(440 + sin(a * 1.1) * 300 + sin(a * 2.7) * 70, 330 + sin(a * 1.9) * 70)
		light = (light + Controls.stick() * dt * 620.0).clamp(Vector2(60, 120), Vector2(820, 440))
		var on := light.distance_to(him) < Settings.by(120.0, 92.0)
		won = clampf(won + (dt if on else -dt * 0.35) * (0.075 if not robot else 3.0), 0.0, 1.0)
		var k := int(won * o.lines.size() * 0.999)
		if k > _k:
			_k = k
			said = o.lines[k]
			Sound.play("paper", -10.0)
		if won >= 1.0:
			Sound.play("cheer")
			end(1.0, 1.2 if not robot else 0.0)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion: light = (e.position - area.position).clamp(Vector2(60, 120), Vector2(820, 440))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.01, 0.05, 0.86))
		var q := area.position
		draw_rect(area, Color("1a0a16"))
		for i in 22: draw_rect(Rect2(q + Vector2(i * 40, 0), Vector2(38, 420)), Color("4a0e22") if i % 2 else Color("3c0a1c"))
		draw_rect(Rect2(q + Vector2(0, 400), Vector2(880, 140)), Color("3a2214"))
		draw_circle(q + light, 112, Color(1.0, 0.93, 0.7, 0.16))
		draw_circle(q + light, 92, Color(1.0, 0.93, 0.7, 0.22))
		draw_colored_polygon(PackedVector2Array([q + Vector2(430, 0), q + Vector2(450, 0), q + light + Vector2(92, 0), q + light - Vector2(92, 0)]), Color(1.0, 0.93, 0.7, 0.07))
		var pic := Art.face("Iggy", "wow" if fmod(t, 3.0) > 2.0 else "")
		var lit := light.distance_to(him) < 100
		var r := Rect2(q + him - Vector2(56, 56) + Vector2(0, -absf(sin(t * 9.0)) * 9.0), Vector2(112, 112))
		if pic: draw_texture_rect(pic, r, false, Color.WHITE if lit else Color(0.3, 0.25, 0.4))
		else: draw_circle(r.get_center(), 50, UI.PINK)
		draw_rect(r, Color("ffe08a") if lit else Color("50405c"), false, 3)
		text(q + Vector2(26, 50), "Keep the light on Iggy", 44, UI.PINK, Kit.neon)
		bar(q + Vector2(240, 516), 400, won, UI.AMBER)
		middle(q + Vector2(440, 486), said, 25, UI.TEXT)
		middle(q + Vector2(440, 572), "Move the light: %s" % Controls.key("move"), 21, UI.TEXT)


## Down a mountain on a tea tray. Left and right, and mind the furniture. `good` is what to pick up and `bad` is what to miss.
class Sled extends Mini:
	var x := 0.0
	var lean := 0.0
	var gone := 0.0
	var hurt := 0.0
	var got := 0
	var things: Array = [] # [how far down, how far across, 0 for good and 1 to 3 for not, had]
	const LONG := 100.0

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
		lean = lerpf(lean, Controls.stick().x, minf(1.0, dt * 5.0))
		x = clampf(x + lean * dt * 1.9, -1.15, 1.15)
		for q: Array in things:
			if q[3] or absf(q[0] - gone) > 0.8: continue
			if absf(q[1] - x) < (0.24 if q[2] == 0 else 0.17):
				q[3] = true
				if q[2] == 0:
					got += 1
					Sound.play("chime", -6.0, 0.8 + got * 0.06)
				elif hurt <= 0.0:
					hurt = 0.8
					Sound.play("bonk", -4.0)
		if gone >= LONG: end(got / 13.0, 0.5 if not robot else 0.0)

	func auto() -> void: pass

	func _down(d: float) -> float: return area.position.y + 150.0 + (d - gone) * 34.0

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.08, 0.8))
		draw_rect(area, Color("aab4dc"))
		for i in 15: # folds in the linen going by
			var y := area.position.y + fposmod(i * 40.0 - gone * 34.0, 600.0) - 30.0
			if y < area.position.y or y > area.end.y - 6: continue
			var l := PackedVector2Array()
			for k in 23: l.append(Vector2(area.position.x + k * 40, clampf(y + sin(k * 0.7 + i * 2.0) * 12.0, area.position.y, area.end.y)))
			draw_polyline(l, Color("8c94c4") if i % 2 else Color("d4daf2"), 5)
		var c := area.get_center().x
		for q: Array in things:
			var at := Vector2(c + q[1] * 330.0, _down(q[0]))
			if q[3] and q[2] == 0 or at.y < area.position.y + 20 or at.y > area.end.y - 30: continue
			match q[2]:
				0:
					draw_rect(Rect2(at + Vector2(-15, -22), Vector2(30, 36)), Color("c8303a"))
					draw_circle(at + Vector2(0, -22), 15, Color("c8303a"))
					draw_circle(at + Vector2(19, -6), 9, Color("c8303a"))
					draw_rect(Rect2(at + Vector2(-18, 12), Vector2(36, 10)), UI.TEXT)
				1: # a pine
					for k in 3: draw_colored_polygon(PackedVector2Array([at + Vector2(0, -52 + k * 18), at + Vector2(-16 - k * 7, -20 + k * 18), at + Vector2(16 + k * 7, -20 + k * 18)]), Color("24483e").lightened(0.06 * k))
				2: # a pillow, minding its own business
					draw_rect(Rect2(at + Vector2(-32, -18), Vector2(64, 36)), Color("f4eee0"))
					draw_rect(Rect2(at + Vector2(-32, -18), Vector2(64, 36)), Color("c8a878"), false, 3)
				_: # and an alarm clock
					draw_circle(at, 25, Color("b8863a"))
					draw_circle(at, 19, Color("fff4dc"))
					draw_line(at, at + Vector2(0, -13), UI.BACK, 3)
					draw_line(at, at + Vector2(9, -8), UI.BACK, 3)
					draw_circle(at + Vector2(-17, -23), 8, Color("b8863a"))
					draw_circle(at + Vector2(17, -23), 8, Color("b8863a"))
		var me := Vector2(c + x * 330.0, _down(gone) + (sin(t * 40.0) * 5.0 if hurt > 0.0 else 0.0))
		draw_set_transform(me, -lean * 0.45, Vector2.ONE)
		draw_rect(Rect2(-22, -34, 44, 68), Color("7a8498"))
		draw_rect(Rect2(-17, -29, 34, 58), Color("c8ccd8"))
		draw_circle(Vector2(0, -4), 15, Color(G.looks.get("top", "2f8a80")) if G.looks.get("top") is String else UI.TEAL)
		draw_circle(Vector2(0, -16), 10, Color("ecc0a4"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_rect(area, UI.LINE, false, 3)
		draw_rect(Rect2(area.position, Vector2(880, 62)), Color(0.08, 0.04, 0.12, 0.85))
		text(area.position + Vector2(24, 44), o.get("head", "Downhill"), 38, UI.PINK, Kit.neon)
		text(area.position + Vector2(700, 42), "%s %d" % [o.get("what", "Mittens"), got], 26, UI.AMBER, Kit.bold)
		bar(area.position + Vector2(360, 26), 300, gone / LONG, UI.TEAL)
		middle(Vector2(c, area.end.y - 16), "Steer: %s" % Controls.key("move"), 21, Color("2a2444"), Kit.bold)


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
			end(float(at), 1.8 if not robot else 0.0)

	func _draw() -> void:
		frame(o.get("head", "The Wheel"), "%s stops it. Eventually." % Controls.key("use"))
		var c := area.get_center() + Vector2(0, -14)
		var n: int = o.prizes.size()
		for i in n:
			var a := turn - PI / 2 + i * TAU / n
			var pts := PackedVector2Array([c])
			for k in 7: pts.append(c + Vector2.from_angle(a + k * TAU / n / 6.0) * 190.0)
			draw_colored_polygon(pts, Color.from_hsv(float(i) / n, 0.55, 0.85 if i == at else 0.5))
			draw_line(c, c + Vector2.from_angle(a) * 190.0, UI.AMBER, 3)
			draw_circle(c + Vector2.from_angle(a) * 196.0, 7, Color("fff0a0"))
		draw_circle(c, 34, UI.AMBER)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -218), c + Vector2(16, -218), c + Vector2(0, -184)]), UI.TEXT)
		middle(Vector2(c.x, area.end.y - 46), o.prizes[at], 32, UI.AMBER, Kit.bold)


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

	func begin() -> void: _deal()

	func _deal() -> void:
		line = []
		var off := randi() % TUNE.size()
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
		showing += dt * (1.35 if Settings.easy else 1.75) * (1.0 if not robot else 30.0)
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
			var face := Art.pic("face-%s-wow" % name_.to_lower()) if on > 0.3 else null
			if face == null: face = Art.pic("face-" + name_.to_lower())
			if face: # somebody from town
				var r := 74.0 + on * 10.0
				draw_texture_rect(face, Rect2(at - Vector2(r, r + 4), Vector2(r, r) * 2), false, Color(1, 1, 1).lerp(Color(0.62, 0.58, 0.7), 1.0 - on))
				draw_rect(Rect2(at - Vector2(r, r + 4), Vector2(r, r) * 2), hot, false, 3.0 + on * 4.0)
				continue
			var pts := PackedVector2Array() # a mountain
			for q: Vector2 in [Vector2(-104, 74), Vector2(-76, 4), Vector2(-52, -14), Vector2(-26, -70), Vector2(4, -84), Vector2(30, -62), Vector2(58, -8), Vector2(82, 10), Vector2(106, 74)]: pts.append(at + q)
			draw_colored_polygon(pts, Color("5a4a58").lerp(hot, 0.25 + on * 0.75))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-26, -70), at + Vector2(4, -84), at + Vector2(30, -62), at + Vector2(12, -50), at + Vector2(-6, -58)]), Color("f4f0f8"))
			for x: float in [-20.0, 20.0]: draw_arc(at + Vector2(x, -14), 10, 0.2, PI - 0.2, 10, UI.BACK, 4)
			draw_circle(at + Vector2(0, 22), 7.0 + on * 17.0, UI.BACK)
		var mine := showing >= line.size()
		for i in line.size(): draw_circle(Vector2(c.x + (i - (line.size() - 1) / 2.0) * 30, c.y + 4), 9, UI.TEAL if mine and i < got else UI.AMBER if not mine and i <= showing else Color(1, 1, 1, 0.2))
		middle(Vector2(c.x, c.y - 24), "Ooh. Not quite. Listen again." if wrong > 0.0 or showing < -0.9 else "Now you" if mine else "Listen", 28, UI.PINK if wrong > 0.0 else UI.TEAL if mine else UI.AMBER, Kit.bold)
		middle(Vector2(c.x, size.y - 34), "Go %d of %d.  Point at who's next: %s" % [mini(go + 1, o.rounds.size()), o.rounds.size(), Controls.key("move")], 21, UI.TEXT)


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

	func auto() -> void: _drop()

	func _top() -> float: return area.end.y - 62.0 - pile.size() * H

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
			x = sin(clock * (1.3 + pile.size() * 0.13) * (0.75 if Settings.easy else 1.0)) * 300.0
			return
		fall += dt * (7.0 + fall * 6.0) * (1.0 if not robot else 20.0)
		if fall < 1.0: return
		var off: float = x - (pile[-1] if not pile.is_empty() else 0.0)
		if absf(off) < W * (0.62 if Settings.easy else 0.5):
			pile.append(x)
			Sound.play("land", -6.0, 0.8 + pile.size() * 0.05)
			if absf(off) < 14.0: Sound.play("chime", -10.0)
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
		draw_colored_polygon(pts, Color("f8f0e2"))
		draw_polyline(pts, Color("b89a78"), 3)
		draw_line(Vector2(-W * 0.3, 3), Vector2(W * 0.3, 5), Color("dccab0"), 4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08, 0.8))
		draw_rect(area, Color("22345a"))
		for i in 5: draw_rect(Rect2(area.position + Vector2(0, 300 + i * 48), Vector2(880, 48)), Color("4a5276").lerp(Color("8a7a88"), i / 4.0))
		var c := area.get_center().x
		draw_rect(Rect2(c - 170, area.end.y - 40, 340, 40), Color("d8ccc0"))
		for i in pile.size(): _pillow(Vector2(c + pile[i], area.end.y - 62.0 - i * H))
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
			if q[0].y < area.end.y - 20: _pillow(Vector2(c + q[0].x, q[0].y), q[2])
		draw_rect(area, UI.LINE, false, 3)
		draw_rect(Rect2(area.position, Vector2(880, 52)), Color(0.08, 0.04, 0.12, 0.9))
		text(area.position + Vector2(20, 38), o.get("head", "Best white"), 32, UI.PINK, Kit.neon)
		text(area.position + Vector2(730, 37), "%d of %d" % [pile.size(), int(o.get("n", 7))], 26, UI.AMBER, Kit.bold)
		middle(Vector2(c, area.end.y - 12), "%s lets go.%s" % [Controls.key("use"), "" if lost == 0 else "  (It's only a pillow.)"], 21, Color("2a2444"), Kit.bold)


## How hard to hit a ball. Up it goes and down it comes: the score's how hard.
class Swing extends Mini:
	var k := 0.0
	var clock := 0.0

	func _input(e: InputEvent) -> void:
		if ended or t < 0.2: return
		if e.is_action_pressed("g_back"): return
		if not pressed(e): return
		get_viewport().set_input_as_handled()
		end(k, 0.25)

	func step(dt: float) -> void:
		if ended: return
		clock += dt * (0.55 if Settings.easy else 0.75)
		k = 1.0 - absf(fposmod(clock, 2.0) - 1.0)

	func _draw() -> void:
		var r := Rect2(size.x / 2 - 260, size.y - 190, 520, 116)
		draw_rect(r, Color("1a1022"))
		draw_rect(r, UI.LINE, false, 2.0)
		text(r.position + Vector2(18, 34), o.get("head", "Hit it"), 25, UI.TEAL, Kit.bold)
		var b := Rect2(r.position + Vector2(18, 48), Vector2(484, 26))
		for i in 44: draw_rect(Rect2(b.position + Vector2(i * 11, 0), Vector2(10, 26)), Color("5ad8a0").lerp(Color("ffb04a"), i / 44.0).lerp(Color("e8405a"), maxf(0.0, i / 22.0 - 1.0)) if i / 44.0 <= k else Color(1, 1, 1, 0.1))
		text(r.position + Vector2(18, 102), "A tap", 20, UI.DIM)
		text(r.position + Vector2(424, 102), "A wallop", 20, UI.DIM)
		middle(Vector2(size.x / 2, r.end.y - 14), "%s to hit it" % Controls.key("use"), 21, UI.TEXT)
