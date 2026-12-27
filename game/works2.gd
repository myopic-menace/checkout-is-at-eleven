class_name Works2
## The pages that go with what sort of a motel it is: Otis's board of string, the catalogue, and an evening's game for each kind.


## Who's getting on and who isn't. `rows` and `past` are made by Between.board().
class Strings extends Mini:
	var at := 0

	func _init(opts := {}) -> void:
		super(opts)
		page_only = true

	func auto() -> void: end(1.0)

	func cell(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-566 + (i % 2) * 318, -226 + i / 2 * 168), Vector2(306, 156))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		var n: int = o.rows.size()
		var was := at
		if e.is_action_pressed("g_back") or e.is_action_pressed("g_pause") or e.is_action_pressed("g_use"): end(1.0)
		elif e.is_action_pressed("g_right"): at = mini(at + 1, n - 1)
		elif e.is_action_pressed("g_left"): at = maxi(at - 1, 0)
		elif e.is_action_pressed("g_down"): at = at + 2 if at + 2 < n else at
		elif e.is_action_pressed("g_up"): at = at - 2 if at >= 2 else at
		elif e is InputEventMouseMotion:
			for i in n: if cell(i).has_point(under(e.position)): at = i
			return
		else: return
		if at != was: Sound.play("tick", -14.0)
		get_viewport().set_input_as_handled()

	func _face(who: String, r: Rect2) -> void:
		draw_rect(r.grow(5), Color("fff6e0"))
		var pic := Figures.pic(who)
		draw_rect(r, Cast.ink(who).darkened(0.62))
		if pic: draw_texture_rect(pic, r, false)
		else:
			middle(r.get_center() + Vector2(0, 14), who.left(1), 40, Color.WHITE, Kit.title)

	func _heart(c: Vector2, r: float, col: Color) -> void:
		draw_circle(c + Vector2(-r * 0.5, -r * 0.3), r * 0.58, col)
		draw_circle(c + Vector2(r * 0.5, -r * 0.3), r * 0.58, col)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 1.02, -r * 0.05), c + Vector2(0, r * 1.05), c + Vector2(r * 1.02, -r * 0.05), c + Vector2(0, -r * 0.3)]), col)

	## Tight and straight when they're close, and a tangle when they're not.
	func _string(a: Vector2, b: Vector2, q: Dictionary) -> void:
		var pts := PackedVector2Array()
		var w := int(q.warm)
		for i in 25:
			var k := i / 24.0
			var p := a.lerp(b, k)
			if w < 0: p += Vector2(sin(i * 1.9) * 9, cos(i * 1.3) * -w * 8) * sin(k * PI)
			else: p.y += sin(k * PI) * (26 - w * 6)
			pts.append(p)
		draw_polyline(pts, Color("e0304a"), 3.5, true)
		var c := (a + b) / 2 + Vector2(0, 0 if w < 0 else 26 - w * 6)
		if q.kind == "sweet": _heart(c, 13, Color("ff6a90"))
		elif q.kind == "row":
			for s: float in [-1.0, 1.0]: draw_line(c + Vector2(-10, -10 * s), c + Vector2(10, 10 * s), Color("fff6e0"), 5)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.8))
		fit(Vector2(1210, 690))
		var a := Rect2(size / 2 - Vector2(590, 330), Vector2(1180, 660))
		draw_rect(a, Color("6e4c30"))
		for i in 60: draw_circle(a.position + Vector2(fmod(i * 197.0, 1180.0), fmod(i * 131.0, 660.0)), 3 + i % 3, Color("7e5a3a"))
		draw_rect(a, Color("3a2418"), false, 9)
		draw_rect(Rect2(a.position + Vector2(666, 90), Vector2(494, 512)), Color("2a1a1c"))
		text(a.position + Vector2(30, 66), "Who's getting on", 50, Color("ffd8e0"), Kit.neon)
		for i in o.rows.size():
			var q: Dictionary = o.rows[i]
			var r := cell(i)
			draw_rect(r, Color("8a6442") if i == at else Color("5e4028"))
			var f := Rect2(r.position + Vector2(20, 18), Vector2(84, 84))
			var g := Rect2(r.position + Vector2(202, 18), Vector2(84, 84))
			_face(q.a, f)
			_face(q.b, g)
			_string(f.position + Vector2(84, 30), g.position + Vector2(0, 30), q)
			draw_circle(f.position + Vector2(84, 30), 5, Color("3a7ab0"))
			draw_circle(g.position + Vector2(0, 30), 5, Color("3a7ab0"))
			middle(r.position + Vector2(62, 132), String(q.a).trim_prefix("Professor ").trim_prefix("Dr. "), 22, UI.TEXT)
			middle(r.position + Vector2(244, 132), String(q.b).trim_prefix("Professor ").trim_prefix("Dr. "), 22, UI.TEXT)
			if i == at: draw_rect(r.grow(2), UI.PINK, false, 4)
		if o.rows.is_empty(): middle(size / 2 + Vector2(-250, 0), "Nobody, this week.", 28, UI.DIM)
		else:
			var q: Dictionary = o.rows[at]
			var x := a.position + Vector2(690, 136)
			text(x, "%s and %s" % [q.a, q.b], 32, UI.AMBER, Kit.bold)
			text(x + Vector2(0, 36), q.words + ".", 24, UI.PINK if q.kind == "sweet" else Color("ff9a8a") if q.kind == "row" else UI.TEAL)
			var tall := Kit.hand.get_multiline_string_size(q.said, HORIZONTAL_ALIGNMENT_LEFT, 406, 23).y
			var c := Rect2(x + Vector2(0, 58), Vector2(446, tall + 40))
			draw_rect(c, Color("fff6e0"))
			para(Kit.hand, c.position + Vector2(20, 38), q.said, HORIZONTAL_ALIGNMENT_LEFT, 406, 23, -1, Color("3a2430"))
			var y := maxf(c.end.y + 40, x.y + 226)
			text(Vector2(x.x, y), "How they like to be told", 22, UI.DIM)
			for k in 2: para(Kit.ui, Vector2(x.x, y + 32 + k * 56), "%s: %s" % [[q.a, q.b][k], _known([q.ka, q.kb][k])], HORIZONTAL_ALIGNMENT_LEFT, 450, 22, -1, UI.TEXT)
			if not o.past.is_empty() and y < a.position.y + 446:
				text(Vector2(x.x, a.position.y + 560), "Before that", 20, UI.DIM)
				var p: Dictionary = o.past[at % o.past.size()]
				text(Vector2(x.x, a.position.y + 588), "Week %d: %s and %s%s" % [p.n, p.a, p.b, {"row": " didn't speak", "sweet": ", hand in hand", "pals": " got on"}.get(p.kind, " nodded")], 21, UI.TEXT)

	const LIKES := {"joke": "a joke", "tea": "a cup of tea", "plain": "straight talk", "quiet": "a bit of quiet"}
	func _known(k: Dictionary) -> String:
		var out := ""
		for w: String in LIKES: if int(k.get(w, 0)) > 0: out = "likes " + LIKES[w]
		for w: String in LIKES: if k.has(w) and int(k[w]) < 0: out += (", " if out != "" else "") + "has no patience for " + LIKES[w]
		var no := LIKES.keys().filter(func(w: String) -> bool: return k.has(w) and int(k[w]) == 0).map(func(w: String) -> String: return LIKES[w])
		if out == "" and not no.is_empty(): out = "not bothered about " + " or ".join(no)
		return out + "." if out != "" else "nobody's tried."


## Six places, three ways to do each. The score's row times three plus column, or less than nothing.
class Catalogue extends Mini:
	const SHOWN := {"doors": [["h_slippers", {}], ["h_topiary", {}], ["h_eyeshroom", {}]], "lot": [["h_longtable", {}], ["h_fountain", {}], ["h_moonrope", {}]], "lobby": [["h_quilts", {}], ["h_crystal", {}], ["h_sky", {}]],
		"pool": [["h_ducks", {}], ["h_swans", {}], ["d_whaletail", {}]], "street": [["h_paperlamp", {}], ["h_fernurn", {}], ["h_ear", {}]], "roof": [["h_chimney", {"n": 1}], ["h_flag", {}], ["h_napcloud", {}]]}
	var row := 0
	var col := 0
	var _view: SubViewport
	var _table: Node3D
	var _was := -1

	func _init(opts := {}) -> void:
		super(opts)
		page_only = true

	func begin() -> void:
		row = o.get("at", [0, 0])[0]
		col = o.get("at", [0, 0])[1]
		if robot: return
		_view = SubViewport.new()
		_view.size = Vector2i(440, 270)
		_view.own_world_3d = true
		add_child(_view)
		var c := Camera3D.new()
		c.projection = Camera3D.PROJECTION_ORTHOGONAL
		c.size = 1.5
		_view.add_child(c)
		c.look_at_from_position(Vector3(0, 1001.6, 4), Vector3(0, 1000.0, 0))
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.background_color = Color("2a1c3c")
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.ambient_light_color = Color("b0a4c8")
		e.ambient_light_energy = 0.5
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		var we := WorldEnvironment.new()
		we.environment = e
		_view.add_child(we)
		var s := DirectionalLight3D.new()
		s.rotation_degrees = Vector3(-38, 30, 0)
		s.light_color = Color("ffe0b8")
		s.light_energy = 0.95
		_view.add_child(s)
		_table = Node3D.new()
		_table.position.y = 1000.0
		_view.add_child(_table)

	func auto() -> void: # one of whatever it hasn't got and can afford
		for i in 18:
			var spot: String = Manner.SPOTS.keys()[i / 3]
			var k: String = Manner.KINDS[i % 3]
			if not o.m.owns(spot, k) and G.tips >= o.m.cost(spot, k):
				end(i)
				return
		end(-1.0)

	func _show() -> void:
		for c in _table.get_children(): c.free()
		var q: Array = SHOWN.values()[row][col]
		var n := Kit.prop(q[0], q[1])
		_table.add_child(n)
		var b := AABB()
		var first := true
		for m: Node in [n] + n.find_children("*", "VisualInstance3D", true, false):
			if not m is MeshInstance3D: continue
			var at: AABB = (_table.global_transform.affine_inverse() * m.global_transform) * m.get_aabb()
			b = at if first else b.merge(at)
			first = false
		var k := 1.25 / maxf(maxf(b.size.y * 1.15, b.size.x * 0.62), 0.1)
		n.scale = Vector3.ONE * k
		n.position = -b.get_center() * k

	func step(dt: float) -> void:
		if _table == null: return
		if _was != row * 3 + col:
			_was = row * 3 + col
			_show()
		_table.rotation.y = sin(t * 0.6) * 0.6
		if ended: _view.render_target_update_mode = SubViewport.UPDATE_DISABLED

	func cell(r: int, c: int) -> Rect2: return Rect2(size / 2 + Vector2(-566 + c * 218, -192 + r * 78), Vector2(210, 60))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		if e.is_action_pressed("g_down"): row = Nudge.along(row, 1, 6)
		elif e.is_action_pressed("g_up"): row = Nudge.along(row, -1, 6)
		elif e.is_action_pressed("g_right"): col = Nudge.along(col, 1, 3)
		elif e.is_action_pressed("g_left"): col = Nudge.along(col, -1, 3)
		elif e.is_action_pressed("g_back") or e.is_action_pressed("g_pause"): end(-1.0)
		elif e is InputEventMouseMotion:
			for i in 18:
				if cell(i / 3, i % 3).has_point(under(e.position)):
					row = i / 3
					col = i % 3
			return
		elif pressed(e):
			if e is InputEventMouseButton and not cell(row, col).has_point(under(e.position)): return
			var spot: String = Manner.SPOTS.keys()[row]
			if o.m.owns(spot, Manner.KINDS[col]) or G.tips >= o.m.cost(spot, Manner.KINDS[col]): end(row * 3 + col)
			else: Sound.play("bonk", -10.0)
			get_viewport().set_input_as_handled()
			return
		else: return
		Sound.play("tick", -14.0)
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		if robot: return
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.8))
		fit(Vector2(1210, 690))
		var a := Rect2(size / 2 - Vector2(590, 330), Vector2(1180, 660))
		draw_rect(a, Color("1a1022"))
		draw_rect(a, UI.LINE, false, 2)
		text(a.position + Vector2(30, 62), "The catalog", 50, UI.PINK, Kit.neon)
		var tips := "Tips $%.2f" % G.tips
		text(Vector2(a.end.x - 30 - Kit.bold.get_string_size(tips, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x, a.position.y + 54), tips, 26, UI.AMBER, Kit.bold)
		for c in 3:
			var ink := Color(Manner.INK[Manner.KINDS[c]])
			middle(Vector2(cell(0, c).get_center().x, size.y / 2 - 226), Manner.NAMES[Manner.KINDS[c]], 26, ink, Kit.bold)
		for r in 6:
			var spot: String = Manner.SPOTS.keys()[r]
			text(cell(r, 0).position + Vector2(2, -3), Manner.SPOTS[spot][0], legible(18), UI.DIM)
			for c in 3:
				var q := cell(r, c)
				var k: String = Manner.KINDS[c]
				var ink := Color(Manner.INK[k])
				var on: bool = o.m.out(spot) == k
				draw_rect(q, Color(ink, 0.3) if on else Color(1, 1, 1, 0.05))
				if on: draw_rect(q, ink, false, 2)
				if r == row and c == col: draw_rect(q.grow(3), UI.PINK, false, 4)
				text(q.position + Vector2(10, 25), Manner.SPOTS[spot][1 + c][0], legible(19), UI.TEXT)
				text(q.position + Vector2(10, 49), "It's out" if on else "In the shed" if o.m.owns(spot, k) else "$%d" % o.m.cost(spot, k), 19, ink if on or o.m.owns(spot, k) else UI.AMBER if G.tips >= o.m.cost(spot, k) else UI.DIM, Kit.bold)
		var spot: String = Manner.SPOTS.keys()[row]
		var k: String = Manner.KINDS[col]
		var x := size / 2 + Vector2(116, -240)
		draw_texture_rect(_view.get_texture(), Rect2(x, Vector2(440, 270)), false)
		draw_rect(Rect2(x, Vector2(440, 270)), Color(Manner.INK[k]), false, 2)
		text(x + Vector2(0, 312), Manner.SPOTS[spot][1 + col][0], 32, UI.AMBER, Kit.bold)
		para(Kit.ui, x + Vector2(0, 344), Manner.SPOTS[spot][1 + col][2], HORIZONTAL_ALIGNMENT_LEFT, 440, 22, 4, UI.TEXT)
		var can: bool = o.m.owns(spot, k) or G.tips >= o.m.cost(spot, k)
		text(x + Vector2(0, 460), "%s  Put it away" % Controls.key("use") if o.m.out(spot) == k else "%s  Put it out" % Controls.key("use") if o.m.owns(spot, k) else "%s  Have it for $%d" % [Controls.key("use"), o.m.cost(spot, k)] if can else "$%.2f more in tips." % (o.m.cost(spot, k) - G.tips), 25, UI.TEAL if can else UI.DIM, Kit.bold)
		text(x + Vector2(0, 504), "What sort of motel it is: ", 21, UI.DIM)
		text(x + Vector2(Kit.ui.get_string_size("What sort of motel it is: ", HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x, 504), o.m.called(), 21, Color(Manner.INK.get(o.m.kind(), "f4ecdc")), Kit.bold)
		for i in 6:
			var had := ""
			var n := i
			for q: String in Manner.KINDS:
				if n >= 0 and n < o.m.level(q): had = q
				n -= o.m.level(q)
			draw_circle(x + Vector2(10 + i * 26, 528), 9, Color(Manner.INK[had]) if had != "" else Color(1, 1, 1, 0.12))


## Hold to pour, let go at the line, and then put the right thing on the top. It's a minute, and people keep coming.
class Cocoa extends Mini:
	func teach() -> Array: return ["Hold {use} to pour, and let go at the line they asked for.", "Then the topping they said. They're set out in a cross: press that way.", "Do as many as you can before the time's up."]

	func way_words() -> String: return "that'll do"

	const TOPS := [["Marshmallows", "fff4f0"], ["Cinnamon", "d8783a"], ["A small umbrella", "f07ab0"], ["Nothing. It's perfect", "8a5a40"]] # up, right, down, left
	const WHO := ["Harlan", "Odette", "Theo", "Leon", "Dotty", "Imani", "Flo", "Burt", "June", "Vera", "Mavis", "Sol", "Aldo", "Reggie", "Lou", "Doris", "Walt", "Gil", "Otis", "Mae"]
	const WANTS := ["Up to %s, please.", "I'll have it to %s. I've thought about it.", "%s. I'm in my slippers.", "Is it too late? To %s, if it isn't."]
	const HOW := [["the ears of the duck", 0.86], ["the top of the daisy", 0.7], ["the cat's chin", 0.54], ["the crack", 0.4]]
	var clock := 50.0
	var cups := 0
	var spilt := 0
	var turn := 0
	var want := 0
	var top := 0
	var full := 0.0
	var part := 0 # 0 pouring, 1 the top, 2 there it goes
	var wait := 0.0
	var said := ""
	var pour := false
	var _glug := 0.0

	func begin() -> void:
		turn = randi() % 100
		_next()

	func _next() -> void:
		turn += 1
		want = (turn * 7 + randi() % 3) % HOW.size()
		top = randi() % TOPS.size()
		full = 0.0
		part = 0
		pour = false

	func auto() -> void:
		if part == 0:
			full = HOW[want][1]
			_stop()
		elif part == 1: _put(top)
		if cups >= 3: end(cups)

	func near() -> float: return Settings.by(0.1, 0.075)

	func _stop() -> void:
		pour = false
		if absf(full - HOW[want][1]) <= near():
			part = 1
			Sound.play("ding", -10.0, 1.2)
		elif full > HOW[want][1]: _spoil("That's over. That's all down the duck." if want == 0 else "Ooh. That's a bit much.")
		# too little isn't spoiled. You can always put a bit more in

	func _spoil(why: String) -> void:
		said = why
		spilt += 1
		part = 2
		wait = 1.0
		Sound.play("splash", -10.0, 1.4)

	func _put(i: int) -> void:
		if i != top:
			_spoil("I said %s." % TOPS[top][0].to_lower().replace(". it's perfect", ""))
			return
		cups += 1
		said = ["Ahh.", "Oh, that's gone right down to my feet.", "You've done this before.", "I'm going to sit on the end of the bed with that.", "It's got a face. It's lovely."][cups % 5]
		part = 2
		wait = 0.8
		puff(area.position + Vector2(350, 120), Color("fff4f0"), 9, "suds")
		Sound.play("chime", -8.0, 0.9 + (cups % 5) * 0.07)

	func step(dt: float) -> void:
		if ended: return
		clock -= dt
		if clock <= 0.0:
			Sound.play("ring", -6.0)
			end(cups, 1.4)
			return
		if part == 2:
			wait -= dt
			if wait <= 0.0: _next()
		elif part == 0 and pour:
			full += dt * (0.44 + minf(cups * 0.035, 0.36)) * Settings.by(0.75, 1.0)
			_glug -= dt
			if _glug <= 0.0:
				_glug = 0.13
				Sound.play("pop", -20.0, 0.6 + full * 0.8)
			if full > 1.0: _stop()

	func _input(e: InputEvent) -> void:
		if ended: return
		if e.is_action_pressed("g_back"): end(cups) # whichever half of it you're in
		elif part == 0 and pressed(e): pour = true
		elif part == 0 and pour and (e.is_action_released("g_use") or e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT): _stop()
		elif part == 1 and e is InputEventMouseButton and e.pressed:
			for i in 4: if e.position.distance_to(tray(i)) < 60.0: _put(i)
		elif part == 1:
			var i := -1
			for k in 4: if e.is_action_pressed("g_" + Small.WAYS[k][0]): i = k
			if i < 0: return
			_put(i)
		else: return
		get_viewport().set_input_as_handled()

	func tray(i: int) -> Vector2: return area.position + Vector2(706, 290) + Small.WAYS[i][1] * Vector2(108, 100)

	func _draw() -> void:
		frame(o.get("head", "Cocoa"), "Hold %s to pour, up to the line. Then a topping: %s" % [Controls.key("use"), Controls.key("move")])
		var q := area.position
		RealSets5.cocoa(self, Rect2(q + Vector2(2, 62), Vector2(876, 436)))
		bar(q + Vector2(600, 28), 250, clock / 50.0, UI.AMBER)
		text(q + Vector2(470, 44), "%d cup%s" % [cups, "" if cups == 1 else "s"], 26, UI.TEAL, Kit.bold)
		var who: String = WHO[turn % WHO.size()]
		if not Figures._body(who):
			var pic := Figures.pic(who, part == 2 and said.length() > 6)
			if pic: draw_texture_rect(pic, Rect2(q + Vector2(34, 86), Vector2(150, 150)), false)
		draw_rect(Rect2(q + Vector2(2, 238), Vector2(244, 260)), Color(0.08, 0.04, 0.12, 0.84))
		text(q + Vector2(24, 270), who, 26, Cast.ink(who), Kit.bold)
		var line: String = said if part == 2 else (WANTS[turn % WANTS.size()] % HOW[want][0] if part == 0 else ("%s on it, please." % TOPS[top][0] if top != 3 else "And nothing on it. It's perfect."))
		line = line.left(1).to_upper() + line.substr(1)
		para(Kit.ui, q + Vector2(24, 306), line, HORIZONTAL_ALIGNMENT_LEFT, 208, 25, -1, UI.TEXT)
		# the mug, with everything on it that anybody ever measured by
		var m := Rect2(q + Vector2(262, 120), Vector2(176, 300))
		for i in 4:
			var y := m.end.y - m.size.y * float(HOW[i][1])
			var on := i == want and part < 2
			if on: draw_rect(Rect2(m.position.x, y - m.size.y * near(), m.size.x, m.size.y * near() * 2.0), Color(0.4, 1.0, 0.7, 0.24))
			draw_line(Vector2(m.position.x, y), Vector2(m.end.x, y), Color("8affc0") if on else Color(1, 1, 1, 0.2), 4 if on else 2)
		for i in 4:
			var at := tray(i)
			if part == 1: draw_arc(at, 48, 0, TAU, 32, UI.TEAL, 3)
			else: draw_circle(at, 48, Color(0.08, 0.06, 0.12, 0.55))
			stand_out(at + Vector2(0, 66), TOPS[i][0].trim_suffix(". It's perfect"), 18, UI.TEXT if part == 1 else UI.DIM)


## Long names. You get a look, and then you've got to say it, a bit at a time, to a room full of people.
class Arrivals extends Mini:
	func teach() -> Array: return ["You get a look at somebody's name. It's a long one, so read it properly.", "Then it's gone, and you say it, a bit at a time. Choose the right bit: {move}.", "Three wrong, and that's the evening over."]

	func way_words() -> String: return "that'll do"

	const FIRST := ["The Dowager", "Sir", "His Late Majesty's", "The Right Reverend", "Lady", "The Honorable", "Major", "The Twice Honorable", "Madame", "The Acting"]
	const NAME := ["Hortensia", "Crispin", "Araminta", "Peregrine", "Otto", "Philippa", "Barnaby", "Clementine", "Montague", "Dave"]
	const MORE := ["Fitz-Teacup", "Ponsonby", "de Trop", "von Umlaut", "Biscuit-Barrel", "Featherstone", "O'Clock", "Marchbanks", "Butterworth", "Le Pillow"]
	const OF := ["of the Marsh", "of Nearly Hove", "of Upper Something", "of the Good Chairs", "of a Bridge", "of Lower Bath", "of the Second Floor", "of No Fixed Abode", "of Both Banks", "of Tuesday"]
	const AND := ["Keeper of the Spoons", "Holder of the Door", "Warden of the Geese", "Regent of the Buffet", "Hero of the Raffle", "Master of the Hat", "Friend to Moths", "Finder of Lost Gloves", "Bearer of the Trifle", "Third in Line"]
	const LAST := ["and dog", "and Mrs.", "and this is a coat", "and guest, who's shy", "retired", "with bar", "(twice)", "by invitation", "and nephew", "late, as usual"]
	const PARTS := [FIRST, NAME, MORE, OF, AND, LAST]
	const NO := ["\"I beg your pardon?\"", "\"That's my husband's second wife.\"", "\"Do I look like one of those?\"", "Somebody drops a fork."]
	var many := 0
	var slips := 0
	var name_: Array = []
	var part := 0 # which bit's being said
	var look := 0.0 # how long there is to read it
	var wait := 0.0
	var said := ""
	var pick: Array = []
	var good := 0
	var open := 0.0 # the doors
	var odd := 0 # what they look like, from outside

	func begin() -> void: _next()

	func _next() -> void:
		name_ = []
		for i in clampi(3 + many / 2, 3, 6): name_.append(PARTS[i][randi() % 10])
		part = -1
		odd = randi() % 900
		look = (1.6 + name_.size() * 0.8) / Settings.by(0.7, 1.0)
		said = ""

	func _ask() -> void:
		pick = [name_[part]]
		while pick.size() < 4:
			var w: String = PARTS[part][randi() % 10]
			if w not in pick: pick.append(w)
		pick.shuffle()

	func auto() -> void:
		if part < 0: look = 0.0
		elif wait <= 0.0: _say(pick.find(name_[part]))
		if many >= 2: end(many)

	func step(dt: float) -> void:
		open = move_toward(open, 1.0 if wait > 0.0 and part == name_.size() else 0.0, dt * 3.5)
		if ended: return
		if wait > 0.0:
			wait -= dt
			if wait <= 0.0:
				if slips >= 3 or many >= 12: end(many)
				else: _next()
			return
		if part < 0:
			look -= dt
			if look <= 0.0:
				part = 0
				_ask()

	func _say(i: int) -> void:
		if part < 0:
			look = 0.0
			return
		if pick[i] != name_[part]:
			slips += 1
			said = NO[(slips + many) % NO.size()]
			wait = 1.9
			Sound.play("bonk", -6.0)
			return
		part += 1
		Sound.play("chime", -10.0, 0.8 + part * 0.09)
		if part == name_.size():
			many += 1
			said = ["They come in. The whole room stands up.", "They come in, crying a bit. Nobody's ever got all of it.", "They come in. They do it again, because it was so nice.", "They come in, backwards, so as to face you."][many % 4]
			wait = 1.5
			puff(area.position + Vector2(742, 330), Color("ffe08a"), 16, "paper", 300.0)
			if fuss: fuss.joy = 1.5
			Sound.play("cheer", -10.0)
		else: _ask()

	func _input(e: InputEvent) -> void:
		if ended or wait > 0.0 and not e.is_action_pressed("g_back"): return
		if e.is_action_pressed("g_back"): end(many)
		elif part < 0 and pressed(e): look = 0.0 # got it
		elif e is InputEventMouseButton and e.pressed and part >= 0:
			for i in 4: if card(i).has_point(e.position): _say(i)
		else:
			var i := -1
			for k in 4: if e.is_action_pressed("g_" + Small.WAYS[k][0]): i = k
			if i < 0 or part < 0: return
			_say(i)
		get_viewport().set_input_as_handled()

	func card(i: int) -> Rect2: return Rect2(area.position + Vector2(196, 330) + Small.WAYS[i][1] * Vector2(152, 58), Vector2(264, 48))

	func _draw() -> void:
		frame(o.get("head", "The arrivals"), "Now say it, a bit at a time: %s" % Controls.key("move") if part >= 0 or wait > 0.0 else "It's about to go. Read it, and %s when you've got it" % Controls.key("use"))
		var q := area.position
		text(q + Vector2(500, 46), "Announced: %d" % many, 26, UI.TEAL, Kit.bold)
		for i in 3: draw_circle(q + Vector2(760 + i * 34, 38), 11, Color("ff6a5a") if i < slips else Color(1, 1, 1, 0.14))
		RealSets5.doors(self, Rect2(q + Vector2(2, 62), Vector2(876, 436)))
		var c := Rect2(q + Vector2(90, 78), Vector2(700, 172))
		draw_rect(c, Color("fff8e8"))
		draw_rect(c.grow(-9), Color("c8a040"), false, 2)
		var show := part < 0 or wait > 0.0
		var lines := ["", "", ""]
		for i in name_.size(): lines[i / 2] += ((" " if i % 2 else "") + (name_[i] if show or i < part else "." .repeat(maxi(6, String(name_[i]).length()))))
		for i in 3: middle(Vector2(c.get_center().x, c.position.y + (64 if name_.size() > 4 else 80) + i * 44), lines[i] + ("," if i == 1 and name_.size() > 4 else ""), 32, Color("4a2a3a"), Kit.title)
		if wait > 0.0:
			draw_rect(Rect2(q + Vector2(36, 306), Vector2(584, 58 if Kit.bold.get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x < 556 else 92)), Color(0.08, 0.04, 0.12, 0.85))
			para(Kit.bold, q + Vector2(50, 342), said, HORIZONTAL_ALIGNMENT_CENTER, 556, 26, 2, UI.TEAL if part == name_.size() else Color("ff9a8a"))
		elif part < 0: bar(q + Vector2(180, 340), 300, look / ((1.6 + name_.size() * 0.8) / Settings.by(0.7, 1.0)), UI.AMBER)
		else:
			for i in 4:
				var r := card(i)
				draw_rect(r, Color(0.3, 0.2, 0.42, 1.0))
				draw_rect(r, UI.TEAL, false, 2)
				middle(r.get_center() + Vector2(0, 8), pick[i], 23, UI.TEXT, Kit.bold)


## A room full of things. The lights go, and they come back, and one of them's not how it was.
class Moved extends Mini:
	func teach() -> Array: return ["Have a good look at the shelves. The lights are about to go.", "When they come back, one thing's different. Go to it, and press {use}.", "Three wrong, and that's the evening over."]

	func way_words() -> String: return "that'll do"

	const COLS := 5
	const INKS := ["ffb04a", "7be8d8", "ff8ab0", "b8a0ff", "ffe08a", "8ad878"]
	const SAID := ["It says it was always like that.", "It goes and stands where it was. It's sulking.", "\"Oh, you're good,\" it says.", "It blushes. It wasn't a thing that could blush."]
	var things: Array = [] # [which, which ink, upside down]
	var was: Array = []
	var odd := 0
	var at := 0
	var part := 0 # 0 looking, 1 dark, 2 choosing, 3 well?
	var wait := 0.0
	var found := 0
	var slips := 0
	var said := ""

	func begin() -> void: _next()

	func _next() -> void:
		var n := clampi(5 + found, 5, 15)
		things = []
		var kinds := range(12)
		kinds.shuffle()
		for i in n: things.append([kinds[i % 12], randi() % INKS.size(), false])
		part = 0
		at = n / 2
		wait = (2.2 + n * 0.28) / Settings.by(0.7, 1.0)

	func _swap() -> void:
		was = things.duplicate(true)
		odd = randi() % things.size()
		match randi() % 3:
			0: things[odd][2] = true
			1:
				var to: int = (int(things[odd][1]) + 2 + randi() % 3) % INKS.size()
				if to + int(things[odd][1]) == 4 and to * int(things[odd][1]) == 0: to = 3 # orange and yellow are the same, by lamplight
				things[odd][1] = to
			_: things[odd][0] = (int(things[odd][0]) + 5 + randi() % 3) % 12

	func auto() -> void:
		if part == 2: _choose(odd)
		elif part < 2: wait = 0.0
		if found >= 3: end(found)

	func step(dt: float) -> void:
		if ended or part == 2: return
		wait -= dt
		if wait > 0.0: return
		match part:
			0:
				part = 1
				wait = 0.75
				_swap()
				Sound.play("whoosh", -8.0, 0.6)
			1:
				part = 2
				Sound.play("tick", -8.0)
			3:
				if slips >= 3 or found >= 15: end(found)
				else: _next()

	func _choose(i: int) -> void:
		if part != 2: return
		at = i
		part = 3
		if i == odd:
			found += 1
			said = SAID[found % SAID.size()]
			wait = 1.2
			puff(cell(i), Color(INKS[things[i][1]]), 10, "star")
			Sound.play("chime", -6.0, 0.9 + (found % 5) * 0.07)
		else:
			slips += 1
			said = "No. That one's just got one of those faces."
			wait = 2.0
			Sound.play("bonk", -6.0)

	func cell(i: int) -> Vector2:
		var rows := ceili(things.size() / float(COLS))
		var row := i / COLS
		var here := mini(COLS, things.size() - row * COLS)
		return area.position + Vector2(440 + (i % COLS - (here - 1) / 2.0) * 158, 284 + (row - (rows - 1) / 2.0) * 130)

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		var n := things.size()
		if e.is_action_pressed("g_back"): end(found)
		elif e is InputEventMouseMotion:
			for i in n: if cell(i).distance_to(e.position) < 58.0: at = i
			return
		elif part == 0 and pressed(e): wait = minf(wait, 0.05) # seen enough
		elif pressed(e):
			if e is InputEventMouseButton and cell(at).distance_to(e.position) > 64.0: return
			_choose(at)
		elif e.is_action_pressed("g_right"): at = mini(at + 1, n - 1)
		elif e.is_action_pressed("g_left"): at = maxi(at - 1, 0)
		elif e.is_action_pressed("g_down"): at = _over(1)
		elif e.is_action_pressed("g_up"): at = _over(-1)
		else: return
		get_viewport().set_input_as_handled()

	## What's straight above or below: a short shelf's in the middle, so it isn't always the same place along.
	func _over(way: int) -> int:
		var best := at
		var how := INF
		for i in things.size():
			if i / COLS == at / COLS + way and absf(cell(i).x - cell(at).x) < how:
				how = absf(cell(i).x - cell(at).x)
				best = i
		return best

	func _draw() -> void:
		frame(o.get("head", "What's moved?"), ["Have a good look. %s when you've had one" % Controls.key("use"), "...", "Which one's different? %s and %s" % [Controls.key("move"), Controls.key("use")], ""][part])
		var q := area.position
		text(q + Vector2(500, 46), "Spotted: %d" % found, 26, UI.TEAL, Kit.bold)
		for i in 3: draw_circle(q + Vector2(760 + i * 34, 38), 11, Color("ff6a5a") if i < slips else Color(1, 1, 1, 0.14))
		if part == 1: # there's always eyes
			draw_rect(Rect2(q + Vector2(20, 76), Vector2(840, 410)), Color("06040a"))
			for i in 5: for x: float in [-9.0, 9.0]: draw_circle(q + Vector2(140 + i * 150 + x, 200 + (i * 97) % 180), 5, Color("ffe8a0"))
			return
		var r := Rect2(q + Vector2(2, 62), Vector2(876, 436)) # somebody's back parlor
		RealSets5.parlor(self, r)
		if part == 0: bar(q + Vector2(290, 478), 300, wait / ((2.2 + things.size() * 0.28) / Settings.by(0.7, 1.0)), UI.AMBER)
		for i in things.size():
			var c := cell(i)
			if part >= 2 and i == at: draw_rect(Rect2(c + Vector2(-62, -54), Vector2(124, 112)), UI.PINK, false, 4)
			if part == 3 and i == odd: draw_rect(Rect2(c + Vector2(-66, -58), Vector2(132, 120)), UI.TEAL, false, 4)
		if part == 3: middle(Vector2(area.get_center().x, area.end.y - 18), said, 24, UI.TEAL if at == odd else Color("ff8a7a"), Kit.bold)
