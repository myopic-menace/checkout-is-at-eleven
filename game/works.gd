class_name Works
## The pages that go with mending a motel: Walt's list, a paint roller, the diving board, the breakfast rush and the guest board.


## Walt's list. The score is which job was picked, or less than nothing.
class List extends Mini:
	func own_way() -> bool: return true

	var ids: Array = []
	var at := 0

	func begin() -> void:
		ids = Fixup.JOBS.keys()
		at = clampi(int(o.get("at", 0)), 0, ids.size() - 1)

	func auto() -> void:
		for i in ids.size():
			if o.f.can(ids[i]):
				end(i)
				return
		end(-1.0)

	func row(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-560, -222 + i * 41), Vector2(470, 37))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		if e.is_action_pressed("g_down"): at = Nudge.along(at, 1, ids.size()); Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_up"): at = Nudge.along(at, -1, ids.size()); Sound.play("tick", -14.0)
		elif e.is_action_pressed("g_back") or e.is_action_pressed("g_pause"): end(-1.0)
		elif e is InputEventMouseMotion:
			for i in ids.size():
				if row(i).has_point(under(e.position)): at = i
			return
		elif pressed(e):
			if e is InputEventMouseButton and not row(at).has_point(under(e.position)): return
			if o.f.can(ids[at]): end(at)
			else: Sound.play("bonk", -10.0)
		else: return
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.8))
		fit(Vector2(1210, 690))
		var a := Rect2(size / 2 - Vector2(590, 330), Vector2(1180, 660))
		draw_rect(a, Color("1a1022"))
		draw_rect(a, UI.LINE, false, 2)
		text(a.position + Vector2(30, 62), "What's wrong with it", 50, UI.PINK, Kit.neon)
		var tips := "Tips $%.2f" % G.tips
		text(Vector2(a.end.x - 30 - Kit.bold.get_string_size(tips, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x, a.position.y + 54), tips, 26, UI.AMBER, Kit.bold)
		for i in ids.size():
			var id: String = ids[i]
			var r := row(i)
			var on := i == at
			var had: bool = o.f.did(id)
			draw_rect(r, Color(1.0, 0.5, 0.66, 0.24) if on else Color(1, 1, 1, 0.04))
			if on: draw_rect(r, UI.PINK, false, 2)
			text(r.position + Vector2(16, 27), Fixup.JOBS[id][0], 23, UI.DIM if had or not o.f.can(id) and not on else UI.TEXT)
			var end_ := "done" if had else "later" if not o.f.open(id) else "$%d" % Fixup.JOBS[id][1]
			text(Vector2(r.end.x - 16 - Kit.bold.get_string_size(end_, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, r.position.y + 26), end_, 22, UI.TEAL if had else UI.AMBER if o.f.can(id) else UI.DIM, Kit.bold)
		var x := size / 2 + Vector2(-50, -190)
		var id: String = ids[at]
		text(x, Fixup.JOBS[id][0], 36, UI.AMBER, Kit.bold)
		var says: String = Fixup.JOBS[id][4] if o.f.did(id) else Fixup.JOBS[id][3]
		para(Kit.ui, x + Vector2(0, 48), says, HORIZONTAL_ALIGNMENT_LEFT, 590, 25, -1, UI.TEXT)
		var want := "Done." if o.f.did(id) else "Needs this first: %s." % Fixup.JOBS[Fixup.JOBS[id][2]][0].to_lower() if not o.f.open(id) else "%s  Do it for $%d" % [Controls.key("use"), Fixup.JOBS[id][1]] if o.f.can(id) else "$%.2f more in tips, and it's yours." % (Fixup.JOBS[id][1] - G.tips)
		text(x + Vector2(0, 236), want, 26, UI.TEAL if o.f.can(id) or o.f.did(id) else UI.DIM, Kit.bold)
		var s: float = o.f.stars()
		text(x + Vector2(0, 338), "How the motel's doing", 23, UI.DIM)
		for i in 5: Works.star(self, x + Vector2(30 + i * 62, 384), 26, clampf(s - i, 0, 1))
		middle(Vector2(size.x / 2 + 250, a.end.y - 20), "%s  choose     %s  close" % [Controls.key("move"), Controls.key("back")], 21, UI.DIM)


static func star(c: CanvasItem, at: Vector2, r: float, k: float) -> void:
	var pts := PackedVector2Array()
	for i in 10: pts.append(at + Vector2.from_angle(-PI / 2 + i * TAU / 10) * (r if i % 2 == 0 else r * 0.45))
	c.draw_colored_polygon(pts, Color(1, 1, 1, 0.12))
	if k >= 0.99: c.draw_colored_polygon(pts, UI.AMBER)
	elif k > 0.2:
		var half := PackedVector2Array([at + Vector2(0, -r)])
		for i in range(9, 4, -1): half.append(pts[i])
		c.draw_colored_polygon(half, UI.AMBER)


## A wall, and a roller. `c` is the colour, `head` what it's called. Somebody small lives on it, and doesn't want painting.
class Paint extends Mini:
	const W := 40
	const H := 20
	var wet := PackedByteArray()
	var done := 0
	var at := Vector2(80, 80)
	var snail := Vector2(600, 260)
	var way := 1.0
	var cross := 0.0
	var dabs := 0
	var _auto := 0.0
	var _hiss := 0.0

	func party() -> Array: return ["dot", Color(o.get("c", "2a7a72"))]
	func begin() -> void: wet.resize(W * H)

	func auto() -> void:
		wet.fill(1)
		done = W * H
		_auto = 1.0

	func wall() -> Rect2: return Rect2(area.position + Vector2(40, 70), Vector2(800, 400))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion: at = (e.position - wall().position).clamp(Vector2(20, 20), Vector2(780, 380))

	func step(dt: float) -> void:
		if ended: return
		var was := at
		at = (at + Controls.stick() * dt * 640.0).clamp(Vector2(20, 20), Vector2(780, 380))
		cross = maxf(0.0, cross - dt)
		if cross <= 0.0:
			snail += Vector2(way * dt * 26.0, sin(t * 0.7) * dt * 14.0)
			if snail.x > 760.0 or snail.x < 40.0: way = -way
			snail = snail.clamp(Vector2(38, 60), Vector2(762, 340))
		if at.distance_to(was) > 1.0 or t < 0.2:
			_hiss -= dt
			if _hiss <= 0.0:
				_hiss = 0.22
				Sound.play("rustle", -18.0, randf_range(0.6, 0.8))
			for j in range(-1, 2):
				for i in range(-2, 3):
					var c := Vector2i(floori(at.x / 20.0) + i, floori(at.y / 20.0) + j)
					if c.x < 0 or c.y < 0 or c.x >= W or c.y >= H or wet[c.y * W + c.x]: continue
					wet[c.y * W + c.x] = 1
					done += 1
			if cross <= 0.0 and absf(at.x - snail.x) < 56.0 and absf(at.y - snail.y) < 34.0:
				cross = 2.6
				dabs += 1
				way = signf(snail.x - at.x) if snail.x != at.x else 1.0
				Sound.play("bonk", -6.0, 1.5)
		if done >= W * H * minf(0.98, Settings.by(0.9, 0.96)):
			wet.fill(1)
			done = W * H
			Sound.play("win", -4.0)
			end(1.0 if dabs == 0 else 0.5, 1.4 if not robot else 0.0)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.09, 0.78))
		draw_rect(area, Color("1a1022"))
		text(area.position + Vector2(40, 52), o.get("head", "A lick of paint"), 40, UI.PINK, Kit.neon)
		var w := wall()
		draw_rect(w, Color("9a8a78"))
		for i in 10: draw_line(w.position + Vector2(0, i * 40), w.position + Vector2(800, i * 40), Color("8a7a6a"), 2)
		for i in 26: draw_circle(w.position + Vector2(fmod(i * 137.0, 800.0), fmod(i * 83.0, 400.0)), 5 + i % 4 * 3, Color("7a6a5c"))
		var c := Color(o.get("c", "2a7a72"))
		for j in H:
			for i in W:
				if wet[j * W + i]: draw_rect(Rect2(w.position + Vector2(i * 20, j * 20), Vector2(20.5, 20.5)), c.lightened(0.05 if (i * 7 + j * 3) % 5 == 0 else 0.0))
		for i in 10: draw_line(w.position + Vector2(0, i * 40), w.position + Vector2(800, i * 40), Color(0, 0, 0, 0.14), 2)
		# the resident
		var s := w.position + snail
		draw_line(s + Vector2(-30, 14), s + Vector2(30, 14), Color("e8c890"), 13)
		draw_circle(s + Vector2(-5, -2), 19, Color("b86a4a"))
		draw_arc(s + Vector2(-5, -2), 11, 0.4, TAU, 16, Color("7a3a2a"), 4)
		for x: float in [24.0, 34.0]:
			draw_line(s + Vector2(x * way, 10), s + Vector2(x * way + 3 * way, -12), Color("e8c890"), 4)
			draw_circle(s + Vector2(x * way + 3 * way, -14), 5, Color.WHITE)
			draw_circle(s + Vector2(x * way + 4 * way, -14), 2.4, UI.BACK)
		if cross > 0.0:
			var said: String = ["Excuse me.", "I LIVE here.", "It's not my color."][(dabs - 1) % 3]
			var r := Rect2(s + Vector2(-70, -66), Vector2(140, 34))
			draw_rect(r, Color("fff4dc"))
			middle(r.get_center() + Vector2(0, 8), said, 21, UI.BACK, Kit.bold)
		var p := w.position + at
		draw_line(p + Vector2(0, 14), p + Vector2(26, 96), Color("8a6242"), 8)
		draw_rect(Rect2(p - Vector2(50, 17), Vector2(100, 34)), c.lightened(0.2))
		draw_rect(Rect2(p - Vector2(50, 17), Vector2(100, 34)), UI.BACK, false, 3)
		bar(area.position + Vector2(500, 36), 340, float(done) / (W * H), UI.TEAL)
		middle(Vector2(area.get_center().x, area.end.y - 22), "Roll it on: %s. Go around the snail." % Controls.key("move"), 21, UI.DIM)


## Off the board. Press to jump when the board's low, press to tuck, press to open out. Three judges, and one of them's June.
class Dive extends Mini:
	var part := 0 # 0 bouncing, 1 in the air, 2 in the water
	var beat := 0.0
	var high := 0.0
	var y := 0.0
	var vy := 0.0
	var spin := 0.0
	var turns := 0.0
	var tuck := false
	var wet := 0.0
	var marks: Array = []
	var words := ""
	const WHO := ["Leon", "June", "Doris"]

	func party() -> Array: return ["suds", Color("c8f4ff")]
	func auto() -> void: _press()

	func _input(e: InputEvent) -> void:
		if ended or t < 0.4 or not pressed(e): return
		get_viewport().set_input_as_handled()
		_press()

	func _press() -> void:
		if part == 0 and beat > 0.6:
			high = 0.45 + 0.55 * (sin(beat * 3.4) * -0.5 + 0.5)
			vy = 330.0 + 270.0 * high
			part = 1
			Sound.play("boing", -2.0, 0.8 + high * 0.4)
		elif part == 1:
			tuck = not tuck
			Sound.play("whoosh", -14.0, 1.4 if tuck else 1.0)

	func step(dt: float) -> void:
		beat += dt
		if part == 1:
			vy -= 420.0 * dt * (Settings.by(0.8, 1.0)) * (1.0 if not robot else 6.0)
			y += vy * dt * (1.0 if not robot else 6.0)
			var pace := 8.4 if tuck else 1.5
			spin += pace * dt
			turns = spin / TAU
			if y < -200.0:
				part = 2
				var tilt := absf(wrapf(spin, -PI, PI)) # nothing is feet first, and half a turn's a proper dive
				var neat := 1.0 - minf(tilt, PI - tilt) / (PI / 2)
				if tuck: neat *= 0.35
				var whole := floorf(turns + 0.35)
				var good := clampf(neat * 0.55 + minf(whole, 3.0) * 0.12 + high * 0.12, 0.05, 1.0)
				words = "A lovely %s." % ["straight one", "single", "double", "triple", "blur"][clampi(int(whole), 0, 4)] if neat > 0.6 else ["That'll have stung.", "Flat as a tray. LOUD, though.", "The pool's half empty. That's you, that is."][int(high * 2.9) % 3]
				marks = [snappedf(clampf(good * 10.0 + 0.5, 1, 10), 0.5), 11.0, 9.5]
				Sound.play("splash", 2.0, 1.2 if neat > 0.6 else 0.7)
				if neat > 0.6: Sound.play("cheer", -8.0)
				o.score = good
				end(good, 3.4 if not robot else 0.0)
		elif part == 2: wet += dt

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.1, 0.86))
		draw_rect(area, Color("23406a"))
		var q := area.position
		for i in 6: draw_rect(Rect2(q + Vector2(0, i * 70), Vector2(880, 70)), Color("23406a").lerp(Color("d87a6a"), i * 0.14))
		draw_colored_polygon(PackedVector2Array([q + Vector2(420, 400), q + Vector2(500, 250), q + Vector2(610, 236), q + Vector2(660, 330), q + Vector2(730, 262), q + Vector2(800, 256), q + Vector2(880, 340), q + Vector2(880, 400)]), Color("7a4a5a"))
		var sea := q.y + 400.0
		draw_rect(Rect2(q.x, sea, 880, 140), Color("2f98b0"))
		for i in 22: draw_arc(Vector2(q.x + 20 + i * 40, sea + sin(t * 2.0 + i) * 3), 20, 0.2, PI - 0.2, 8, Color("8ae0e8"), 4)
		var bend := sin(beat * 3.4) * 16.0 if part == 0 else sin(beat * 20.0) * 8.0 * maxf(0.0, 1.0 - y / 300.0) if part == 1 else 0.0
		draw_rect(Rect2(q + Vector2(60, 214), Vector2(26, 190)), Color("c8ccd4"))
		draw_polyline(PackedVector2Array([q + Vector2(40, 210), q + Vector2(170, 210 + bend * 0.3), q + Vector2(300, 210 + bend)]), Color("3aa098"), 13)
		var me := q + Vector2(286 + (0.0 if part == 0 else minf((330.0 + 270.0 * high - vy) * 0.28, 300.0)), 178 + (bend if part == 0 else -y))
		if part < 2:
			draw_set_transform(me, spin, Vector2.ONE)
			var skin := Small3.own("skin")
			var suit := Color(G.looks.get("top", "2f8a80")) if G.looks.get("top") is String else UI.TEAL
			if tuck and part == 1:
				draw_circle(Vector2.ZERO, 23, suit)
				draw_circle(Vector2(6, -18), 13, skin)
				draw_line(Vector2(-14, 8), Vector2(18, 10), skin, 10)
			else:
				draw_rect(Rect2(-11, -14, 22, 34), suit)
				draw_circle(Vector2(0, -27), 13, skin)
				draw_line(Vector2(-8, -10), Vector2(-14, -48), skin, 7)
				draw_line(Vector2(8, -10), Vector2(14, -48), skin, 7)
				draw_line(Vector2(-6, 18), Vector2(-6, 40), skin, 8)
				draw_line(Vector2(6, 18), Vector2(6, 40), skin, 8)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			for i in 26:
				var a := -PI * (0.1 + 0.8 * i / 25.0)
				var far := wet * (280.0 + i * 37 % 160)
				draw_circle(Vector2(me.x, sea) + Vector2(cos(a), sin(a)) * far + Vector2(0, wet * wet * 330.0), maxf(1.0, 11.0 - wet * 5.0), Color("c8f4ff"))
			for i in 3:
				if wet < 0.5 + i * 0.35: continue
				var at := q + Vector2(170 + i * 270, 250)
				var pic := Figures.pic(WHO[i], i == 2)
				if pic: draw_texture_rect(pic, Rect2(at - Vector2(58, 58), Vector2(116, 116)), false)
				draw_rect(Rect2(at + Vector2(-58, 62), Vector2(116, 58)), Color("fff4dc"))
				middle(at + Vector2(0, 108), ("%.1f" % marks[i]).trim_suffix(".0"), 46, Color("8a2a3a"), Kit.title)
			middle(Vector2(size.x / 2, q.y + 130), words, 32, Color.WHITE, Kit.bold)
		draw_rect(area, UI.LINE, false, 3)
		text(q + Vector2(24, 50), "Off the board", 44, UI.PINK, Kit.neon)
		if part < 2: middle(Vector2(size.x / 2, area.end.y - 20), "%s: %s" % [Controls.key("use"), "jump. The lower the board, the higher you go" if part == 0 else "open out, before the water" if tuck else "tuck in and spin"], 23, Color.WHITE, Kit.bold)


## The breakfast counter. Four things to hand, one on each side of you. Everybody wants theirs in the order they said it.
class Rush extends Mini:
	func way_words() -> String: return "that'll do"

	const FOOD := [["Pie", "e8a050"], ["Coffee", "8a5a3a"], ["Eggs", "ffd040"], ["Toast", "d89a5a"]] # up, right, down, left
	const WHO := ["Leon", "Doris", "Sol", "Imani", "Burt", "Flo", "Reggie", "Vera", "Dotty", "June", "Gil", "Lou", "Pim", "Mavis", "Aldo", "Nell", "Otis", "Walt", "Kit"]
	const YES := ["\"You're a love.\"", "\"That was QUICK.\"", "\"It's looking at me. Perfect.\"", "\"Just how my mother never did it.\"", "\"Oh, it's still singing!\""]
	const NO := ["\"I've been waiting so long I've had lunch.\"", "\"I'll get something from the machine. It's only feelings.\""]
	var seats: Array = [null, null, null] # {who, want, got, left, all}
	var clock := 45.0
	var fed := 0
	var lost := 0
	var on := 0 # who's being served
	var gap := 0.2
	var said := ""
	var said_t := 0.0
	var miss := 0.0
	var last := -1
	var turn := 0

	func begin() -> void: turn = randi() % WHO.size()

	func auto() -> void: # does three, and that'll do
		if seats[on] != null: _hand(seats[on].want[seats[on].got])
		if fed >= 3: end(fed)

	func step(dt: float) -> void:
		if ended: return
		clock -= dt
		gap -= dt
		said_t -= dt
		miss = maxf(0.0, miss - dt * 3.0)
		var brisk := Settings.by(0.75, 1.0)
		for i in 3:
			if seats[i] == null:
				if gap <= 0.0 and clock > 4.0:
					var want := []
					for k in 2 + int(fed >= 3) + int(fed >= 9): want.append(randi() % 4)
					turn += 1
					var all := (11.0 - minf(fed * 0.3, 4.0)) / brisk
					seats[i] = {"who": WHO[turn * 7 % WHO.size()], "want": want, "got": 0, "left": all, "all": all}
					gap = 1.6
					Sound.play("ding", -14.0)
				continue
			seats[i].left -= dt
			if seats[i].left <= 0.0:
				seats[i] = null
				lost += 1
				_say(NO[lost % NO.size()])
				Sound.play("bad", -8.0)
		if seats[on] == null or seats[on].left <= 0.0: _next(0)
		if clock <= 0.0:
			Sound.play("ring", -6.0)
			end(fed, 1.6)

	func _say(s: String) -> void:
		said = s
		said_t = 2.0

	func _next(way: int) -> void: # whoever's nearest to giving up, unless you say
		if way != 0:
			for k in range(1, 4):
				var i := posmod(on + way * k, 3)
				if seats[i] != null:
					on = i
					return
		var best := INF
		for i in 3:
			if seats[i] != null and seats[i].left < best:
				best = seats[i].left
				on = i

	func _hand(i: int) -> void:
		if ended or seats[on] == null: return
		last = i
		var q: Dictionary = seats[on]
		if q.want[q.got] != i:
			miss = 1.0
			Sound.play("bonk", -10.0)
			return
		q.got += 1
		Sound.play("munch" if q.got == q.want.size() else "tick", -6.0, 0.9 + q.got * 0.1)
		if q.got == q.want.size():
			seats[on] = null
			fed += 1
			_say(YES[fed % YES.size()])
			puff(seat(on) + Vector2(0, 40), Color("ffe08a"), 9, "star")
			Sound.play("chime", -8.0, 0.9 + (fed % 5) * 0.07)
			_next(0)

	func _input(e: InputEvent) -> void:
		if ended: return
		for i in 4:
			if e.is_action_pressed("g_" + Small.WAYS[i][0]):
				get_viewport().set_input_as_handled()
				_hand(i)
				return
		if e.is_action_pressed("g_next"): _next(1)
		elif e.is_action_pressed("g_prev"): _next(-1)
		elif e.is_action_pressed("g_back"): end(fed)
		elif e is InputEventMouseButton and e.pressed:
			for i in 4:
				if e.position.distance_to(tray(i)) < 56.0: _hand(i)
			for i in 3:
				if absf(e.position.x - seat(i).x) < 130.0 and e.position.y < area.position.y + 320.0 and seats[i] != null: on = i
		else: return
		get_viewport().set_input_as_handled()

	func tray(i: int) -> Vector2: return area.position + Vector2(440, 420) + Small.WAYS[i][1] * Vector2(150, 62)
	func seat(i: int) -> Vector2: return area.position + Vector2(160 + i * 280, 170)

	func food(at: Vector2, i: int, r: float, dim := false) -> void:
		var c := Color(FOOD[i][1])
		if dim: c = c.darkened(0.65)
		var w := Color("fff4e4") if not dim else Color("5a5058")
		match i:
			0:
				draw_colored_polygon(PackedVector2Array([at + Vector2(-r, r * 0.6), at + Vector2(r, r * 0.6), at + Vector2(r * 0.7, -r * 0.3), at + Vector2(-r * 0.7, -r * 0.3)]), c)
				draw_circle(at + Vector2(0, -r * 0.3), r * 0.55, Color("d8405a") if not dim else c)
				draw_line(at + Vector2(-r * 0.75, -r * 0.2), at + Vector2(r * 0.75, -r * 0.2), c.lightened(0.2), r * 0.3)
			1:
				draw_rect(Rect2(at + Vector2(-r * 0.7, -r * 0.6), Vector2(r * 1.2, r * 1.3)), w)
				draw_arc(at + Vector2(r * 0.6, 0), r * 0.35, -PI / 2, PI / 2, 10, w, r * 0.18)
				draw_rect(Rect2(at + Vector2(-r * 0.55, -r * 0.6), Vector2(r * 0.9, r * 0.25)), c)
			2:
				draw_circle(at + Vector2(-r * 0.2, 0), r * 0.75, w)
				draw_circle(at + Vector2(r * 0.3, r * 0.15), r * 0.65, w)
				draw_circle(at, r * 0.38, c)
			3:
				draw_rect(Rect2(at + Vector2(-r * 0.75, -r * 0.55), Vector2(r * 1.5, r * 1.3)), c.darkened(0.25))
				draw_rect(Rect2(at + Vector2(-r * 0.6, -r * 0.42), Vector2(r * 1.2, r * 1.04)), c.lightened(0.25))
				draw_rect(Rect2(at + Vector2(-r * 0.2, -r * 0.15), Vector2(r * 0.4, r * 0.35)), Color("fff08a") if not dim else c)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.06, 0.85))
		var q := area.position
		draw_rect(area, Color("2a5a54"))
		for i in 11: draw_rect(Rect2(q + Vector2(i * 80, 0), Vector2(40, 330)), Color("2e645c"))
		draw_rect(Rect2(q + Vector2(0, 322), Vector2(880, 218)), Color("8a2a34"))
		draw_rect(Rect2(q + Vector2(0, 306), Vector2(880, 24)), Color("e8e0d0"))
		text(q + Vector2(24, 48), "Breakfast rush", 42, UI.PINK, Kit.neon)
		text(q + Vector2(664, 46), "Fed %d" % fed, 30, UI.AMBER, Kit.bold)
		text(q + Vector2(778, 46), "0:%02d" % maxi(0, ceili(clock)), 30, UI.TEXT if clock > 10 else UI.PINK, Kit.bold)
		for i in 3:
			if seats[i] == null: continue
			var s: Dictionary = seats[i]
			var at := seat(i)
			var hot: bool = s.left < s.all * 0.3
			var pic := Figures.pic(s.who, hot)
			var r := Rect2(at + Vector2(-62 + (sin(t * 40.0) * 3.0 if hot else 0.0), 10), Vector2(124, 124))
			if pic: draw_texture_rect(pic, r, false)
			else: draw_circle(r.get_center(), 50, Cast.ink(s.who))
			var n: int = s.want.size()
			var b := Rect2(at + Vector2(-26 * n - 8, -94), Vector2(52 * n + 16, 62))
			draw_rect(b, Color("2a1a34") if i == on else Color("1f2a30"))
			draw_rect(b, Color(1, 1, 1, 0.3), false, 2)
			for k in n:
				food(b.position + Vector2(34 + k * 52, 31), s.want[k], 19, k < s.got)
				if k == s.got and i == on: draw_rect(Rect2(b.position + Vector2(9 + k * 52, 4), Vector2(50, 54)), UI.PINK, false, 4)
			bar(at + Vector2(-60, 116), 120, s.left / s.all, UI.PINK if hot else UI.TEAL)
		for i in 4:
			var at := tray(i) + Vector2(sin(miss * 40.0) * 9.0 * miss if i == last else 0.0, 0)
			draw_circle(at, 47, Color("1a1022"))
			draw_arc(at, 47, 0, TAU, 30, UI.TEAL, 3)
			food(at, i, 25)
			var tip: Vector2 = at + Small.WAYS[i][1] * 62
			if i % 2 == 0: tip = at + Vector2(66, 0)
			Small.arrow(self, tip, Small.WAYS[i][1], 11, UI.TEAL)
		if said_t > 0.0: middle(q + Vector2(210, 440), said, 22, UI.TEXT) if said.length() < 30 else para(Kit.ui, q + Vector2(24, 420), said, HORIZONTAL_ALIGNMENT_LEFT, 210, 22, -1, UI.TEXT)
		middle(Vector2(area.get_center().x, area.end.y + 30), "Hand it over: %s     Somebody else: %s %s" % [Controls.key("move"), Controls.key("prev"), Controls.key("next")], 21, UI.DIM)


## Everybody who comes back: who they are, how far they've got, and what they wrote last. `who` is made by Regulars.board(), and `more` is who's on the other side.
class Guests extends Mini:
	func own_way() -> bool: return true

	var at := 0
	var side := 0
	var cols: int: # one more across when there'd be one row too many down
		get: return 5 if all().size() <= 20 else 6

	func auto() -> void: end(1.0)

	func two() -> bool: return not o.get("more", []).is_empty()
	func all() -> Array: return o.more if side == 1 else o.who
	func tab() -> Rect2: return Rect2(size / 2 + Vector2(150, -316), Vector2(410, 60))

	func _turn() -> void:
		side = 1 - side
		at = 0
		Sound.play("paper", -8.0)

	func cell(i: int) -> Rect2:
		var w := 690.0 / cols
		return Rect2(size / 2 + Vector2(-566 + (i % cols) * w, -218 + i / cols * 122), Vector2(w - 8, 114))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		var n := all().size()
		var was := at
		if two() and (e.is_action_pressed("g_next") or e.is_action_pressed("g_prev")): _turn()
		elif two() and e is InputEventMouseButton and e.pressed and tab().has_point(e.position): _turn()
		elif e.is_action_pressed("g_back") or e.is_action_pressed("g_pause") or e.is_action_pressed("g_use"): end(1.0)
		elif e.is_action_pressed("g_right"): at = mini(at + 1, n - 1)
		elif e.is_action_pressed("g_left"): at = maxi(at - 1, 0)
		elif e.is_action_pressed("g_down"): at = mini(at + cols, n - 1)
		elif e.is_action_pressed("g_up"): at = at - cols if at >= cols else at
		elif e is InputEventMouseMotion:
			for i in n:
				if cell(i).has_point(under(e.position)): at = i
			return
		else: return
		if at != was: Sound.play("tick", -14.0)
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.8))
		fit(Vector2(1210, 690))
		var a := Rect2(size / 2 - Vector2(590, 330), Vector2(1180, 660))
		draw_rect(a, Color("3a2418"))
		draw_rect(a, Color("8a5a3a"), false, 5)
		text(a.position + Vector2(30, 66), "The guest board" if side == 0 else "The other side of it", 50, UI.PINK, Kit.neon)
		if two(): text(tab().position + Vector2(0, 42), "%s %s  Turn it over" % [Controls.key("prev"), Controls.key("next")], 23, Color("e8c8a0"))
		for i in all().size():
			var q: Dictionary = all()[i]
			var r := cell(i)
			draw_rect(r, Color("f4ead4") if q.met else Color("6a4a34"))
			if q.met:
				var pic := Figures.pic(q.name)
				var f := Rect2(r.position + Vector2(r.size.x / 2 - 36, 6), Vector2(72, 72))
				draw_rect(f, Cast.ink(q.name).darkened(0.62))
				if pic: draw_texture_rect(pic, f, false)
				else:
					middle(f.get_center() + Vector2(0, 14), q.letter, 40, Color.WHITE, Kit.title)
				for k in int(q.all): draw_circle(r.position + Vector2(r.size.x / 2 + (k - (q.all - 1) / 2.0) * 19, 96), 6.5, Color("c83a4a") if k < q.got else Color(0, 0, 0, 0.18))
			else: middle(r.get_center() + Vector2(0, 14), "?", 42, Color("8a6a50"), Kit.title)
			draw_circle(r.position + Vector2(r.size.x / 2, 4), 5, Color("c83a3a"))
			var when: String = "today" if q.name in o.get("here", {}) and q.met else "tomorrow" if q.met and q.name == o.get("due", "") and side == 0 else ""
			if when != "":
				var w := Kit.bold.get_string_size(when, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 14
				draw_rect(Rect2(r.position + Vector2((r.size.x - w) / 2, 62), Vector2(w, 22)), Color("8a2a4a") if when == "today" else Color("2a6a72"))
				middle(r.position + Vector2(r.size.x / 2, 79), when, 17, Color.WHITE, Kit.bold)
			if i == at: draw_rect(r.grow(3), UI.PINK, false, 4)
		if side == 0 and o.get("next", "") != "": text(size / 2 + Vector2(150, -234), o.next, 21, Color("ffe0b0"), Kit.bold)
		var q: Dictionary = all()[at]
		var x := size / 2 + Vector2(150, -190)
		text(x, q.name if q.met else "Nobody yet", 36, UI.AMBER, Kit.bold)
		para(Kit.ui, x + Vector2(0, 42), (("In today, %s. " % o.here[q.name] if q.met and q.name in o.get("here", {}) else "") + q.about), HORIZONTAL_ALIGNMENT_LEFT, 410, 24, -1, UI.TEXT)
		if q.met and q.note != "":
			var tall := Kit.hand.get_multiline_string_size(q.note, HORIZONTAL_ALIGNMENT_LEFT, 372, 22).y
			var c := Rect2(x + Vector2(0, minf(124.0, 418.0 - tall)), Vector2(410, tall + 42))
			draw_rect(c, Color("fff6e0"))
			draw_circle(c.position + Vector2(205, 4), 6, Color("3a7ab0"))
			para(Kit.hand, c.position + Vector2(20, 40), q.note, HORIZONTAL_ALIGNMENT_LEFT, 372, 22, -1, Color("3a2430"))
		middle(Vector2(size.x / 2, a.end.y - 20), "%s  look around     %s  close" % [Controls.key("move"), Controls.key("back")], 21, Color("c8a888"))
