class_name Bag
extends Mini
## What you've got: things from dreams, soap, postcards, what people have asked for, and where everything is.

const TABS := ["Kept", "Postcards", "Notes", "Map"]
var tab := 0
var at := 0
var big := false
var top := 0 # the first row that's showing
var notes := []
var ways := [] # places to go, on the map
var to := Vector3.INF # and the one that's been picked
var _map: ImageTexture
const MAP := Vector2(8.4, 8.4) # a metre, on the map
const SHOWN := [4, 3, 13] # rows there's room for


func _init(opts := {}) -> void:
	super(opts)
	page_only = true


func begin() -> void:
	notes = Game.me.story.town.notes()
	if G.place == "town":
		ways = Game.me.story.town.ways() if not Game.me.story.now.has("live") else []
		_draw_map()
	turn_to(o.get("tab", 0))


func pages_() -> int: return 4 if _map else 3


func turn_to(i: int) -> void:
	tab = i % pages_()
	at = 1 if tab == 2 and heading(0) else 0
	top = 0


func auto() -> void: end(1.0)


func items() -> Array:
	return G.keeps.filter(func(k: String) -> bool: return Keeps.ALL.has(k) and (k in Keeps.CARDS) == (tab == 1))


func cols() -> int: return 6 if tab == 0 else 4


func cell(i: int) -> Rect2:
	var a := Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))
	if tab == 0: return Rect2(a.position + Vector2(24 + (i % 6) * 118, 84 + (i / 6 - top) * 118), Vector2(108, 108))
	return Rect2(a.position + Vector2(24 + (i % 4) * 268, 84 + (i / 4 - top) * 162), Vector2(258, 152))


func shows(i: int) -> bool: return i / cols() >= top and i / cols() < top + int(SHOWN[tab])


## How many there are to move about among.
func many() -> int: return [items().size(), items().size(), notes.size(), ways.size()][tab]


func way_rect(i: int) -> Rect2: # closer together when there's a dream or two out, so they all fit
	var step := minf(42.0, 456.0 / maxi(1, ways.size()))
	return Rect2(size / 2 + Vector2(306, -216 + i * step), Vector2(244, step * 0.88))


func over_what(p: Vector2) -> int:
	for i in many():
		if tab == 3 and way_rect(i).has_point(p) or tab == 2 and not heading(i) and i >= top and i < top + int(SHOWN[2]) and note_rect(i).has_point(p) or tab < 2 and shows(i) and cell(i).has_point(p): return i
	return -1


func heading(i: int) -> bool: return i < notes.size() and notes[i].size() > 3


func move(by: int) -> void:
	var was := at
	at = clampi(at + by, 0, maxi(0, many() - 1))
	if tab == 2 and heading(at): at = at + (1 if by >= 0 or at == 0 else -1) # there's nothing to do with one of those
	if tab == 2: top = clampi(top, at - int(SHOWN[2]) + 1, at - int(heading(at - 1))) # and it stays above the first of its own
	if tab < 2: top = clampi(top, at / cols() - int(SHOWN[tab]) + 1, at / cols())
	if at != was: Sound.play("tick", -16.0)


## Whether the arrow can be sent after this one.
func can_follow(i: int) -> bool: return tab == 2 and i < notes.size() and notes[i].size() == 3


func followed(i: int) -> bool: return can_follow(i) and notes[i][2] == G.flags.get("follow", "story")


func note_rect(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-536, -300 + 114 + (i - top) * 36 - 27), Vector2(1060, 36))


func choose() -> void:
	if can_follow(at):
		if notes[at][2] == "story": G.flags.erase("follow")
		else: G.flags["follow"] = notes[at][2]
		Sound.play("pick", -8.0)
		Game.me.story.show_goal()
		return
	if tab == 1 and at < many(): big = true
	elif tab == 3 and at < many():
		to = ways[at][1]
		Sound.play("pick", -8.0)
		end(1.0)


func carries(_way: String) -> bool: return true


func _input(e: InputEvent) -> void:
	if ended: return
	var n := many()
	if big:
		if e.is_action_pressed("g_right") or e.is_action_pressed("g_next"): at = Nudge.along(at, 1, n)
		elif e.is_action_pressed("g_left") or e.is_action_pressed("g_prev"): at = Nudge.along(at, -1, n)
		elif pressed(e) or e.is_action_pressed("g_back") or e.is_action_pressed("g_bag") or e.is_action_pressed("g_pause"): big = false
		else: return
		move(0)
	elif e.is_action_pressed("g_back") or e.is_action_pressed("g_bag") or e.is_action_pressed("g_pause"): end(1.0)
	elif e.is_action_pressed("g_map"):
		if tab == 3 or _map == null: end(1.0)
		else: turn_to(3)
	elif e.is_action_pressed("g_next"): turn_to(tab + 1); Sound.play("paper", -10.0)
	elif e.is_action_pressed("g_prev"): turn_to(tab + pages_() - 1); Sound.play("paper", -10.0)
	elif e is InputEventMouseMotion:
		var i := over_what(e.position)
		if i >= 0: at = i
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		move((1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1) * (cols() if tab < 2 else 1))
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in pages_():
			if tab_rect(i).has_point(e.position): turn_to(i)
		var i := over_what(e.position)
		if i >= 0:
			at = i
			choose()
	elif e.is_action_pressed("g_right") and tab < 2: move(1)
	elif e.is_action_pressed("g_left") and tab < 2: move(-1)
	elif e.is_action_pressed("g_down"): move(cols() if tab < 2 else 1)
	elif e.is_action_pressed("g_up"): move(-cols() if tab < 2 else -1)
	elif pressed(e): choose()
	else: return
	get_viewport().set_input_as_handled()


func tab_rect(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-540 + i * 190, -286), Vector2(180, 44))


## The town from above, a dot to a metre.
func _draw_map() -> void:
	var p: Place = Game.me.place
	var img := Image.create(p.w, p.d, false, Image.FORMAT_RGBA8)
	for z in p.d:
		for x in p.w:
			var c := p.paint(x, z)
			var r: int = p.room_at[z * p.w + x]
			if r >= 0: c = Color(p.houses[p.rooms[r].house].o.get("rc", "9a3a34")).lerp(Color(p.houses[p.rooms[r].house].o.get("c", "e0c0a0")), 0.25)
			if c.a <= 0.0: c = Color("6a3448") if x > p.w - 3 - (z * 7 / 5) % 2 else Color("4a2540") # down the Gap
			img.set_pixel(x, z, c)
	for x in 9:
		for z in 5: img.set_pixel(25 + x, 22 + z, Color("4ac0c8")) # the pool
	_map = ImageTexture.create_from_image(img)


func _pin(at_: Vector2, c: Color) -> void:
	var tri := PackedVector2Array([at_ + Vector2(-9, -17), at_ + Vector2(9, -17), at_])
	draw_colored_polygon(tri, c)
	draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(0, 0, 0, 0.8), 2.0)


func _town(a: Rect2) -> void:
	var g := Game.me
	var from := a.position + Vector2(18, 76)
	draw_texture_rect(_map, Rect2(from, Vector2(g.place.w, g.place.d) * MAP), false)
	draw_rect(Rect2(from, Vector2(g.place.w, g.place.d) * MAP), UI.LINE, false, 2)
	var said: Array[Rect2] = [] # where there's a name already, or an arrow
	var f: Dictionary = g.story.follow()
	var pins := [] # [where, what color]
	for id: String in g.story.town.errands():
		if id != f.get("at", "") and g.place.things.has(id): pins.append([from + Vector2(g.place.things[id].at.x, g.place.things[id].at.z) * MAP, UI.PINK])
	for id: String in g.story.targets(g.story.now) if f.is_empty() else [f.at]:
		if (g.story.wants(id) or not f.is_empty()) and g.place.things.has(id): pins.append([from + Vector2(g.place.things[id].at.x, g.place.things[id].at.z) * MAP, UI.AMBER])
	for q: Array in pins: said.append(Rect2(q[0] - Vector2(10, 21), Vector2(20, 25)))
	for q: Array in g.story.town.ways() + [["Cabins", null, Vector2(66, 52.5)]]:
		if q[2] == Vector2.INF: continue
		var at_: Vector2 = from + (q[2] as Vector2) * MAP
		var name_: String = q[0].trim_prefix("The ")
		name_ = name_[0].to_upper() + name_.substr(1)
		var wide := Kit.bold.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		at_.x = clampf(at_.x, from.x + wide / 2 + 6, from.x + g.place.w * MAP.x - wide / 2 - 6)
		for go in 6:
			if said.any(func(r: Rect2) -> bool: return r.intersects(Rect2(at_ - Vector2(wide / 2, 11), Vector2(wide, 22)))): at_.y += 23
		said.append(Rect2(at_ - Vector2(wide / 2, 11), Vector2(wide, 22)))
		draw_string_outline(Kit.bold, at_ - Vector2(wide / 2, -6), name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 7, Color(0.08, 0.04, 0.1, 0.9))
		middle(at_ + Vector2(0, 6), name_, 19, UI.TEXT, Kit.bold)
	for q: Array in pins: _pin(q[0] + (Vector2(0, sin(t * 4.0) * 3.0) if q[1] == UI.AMBER else Vector2.ZERO), q[1])
	var me := from + Vector2(g.you.position.x, g.you.position.z) * MAP
	draw_circle(me, 9, Color(0, 0, 0, 0.8))
	draw_circle(me, 6, UI.TEAL)
	text(a.position + Vector2(868, 46), "Go straight to" if not ways.is_empty() else "Not just now", 22, UI.AMBER if not ways.is_empty() else UI.DIM, Kit.bold)
	for q: Array in [[UI.AMBER, "Where you're wanted"], [UI.PINK, "Something you could do"]]: # what the arrows are
		var k := a.position + Vector2(882, 558 if q[0] == UI.AMBER else 584)
		_pin(k + Vector2(0, 4), q[0])
		text(k + Vector2(18, 3), q[1], 18, UI.DIM)
	for i in ways.size():
		var r := way_rect(i)
		draw_rect(r, Color(1.0, 0.5, 0.66, 0.22) if i == at else Color(1, 1, 1, 0.04))
		if i == at: draw_rect(r, UI.TEAL, false, 1)
		var big_ := mini(21, int(r.size.y * 0.72))
		while big_ > 14 and Kit.ui.get_string_size(ways[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big_).x > r.size.x - 22: big_ -= 1
		text(r.position + Vector2(14, r.size.y / 2 + big_ * 0.36), ways[i][0], big_, UI.TEXT if i == at else UI.DIM)


## Which rows are showing, when there are more.
func _slider(a: Rect2) -> void:
	var rows := notes.size() if tab == 2 else ceili(many() / float(cols()))
	if rows <= int(SHOWN[tab]): return
	var r := Rect2(a.position + Vector2(736 if tab == 0 else 1104, 84), Vector2(5, 460))
	draw_rect(r, Color(1, 1, 1, 0.07))
	draw_rect(Rect2(r.position + Vector2(0, r.size.y * top / rows), Vector2(5, r.size.y * int(SHOWN[tab]) / rows)), UI.TEAL)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.7))
	var a := Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))
	draw_rect(a, Color("1a1022"))
	draw_rect(a, UI.LINE, false, 2)
	for i in pages_():
		var r := tab_rect(i)
		if i == tab: draw_rect(r, Color(1.0, 0.3, 0.42, 0.5))
		middle(r.get_center() + Vector2(0, 9), TABS[i], 25, UI.TEXT if i == tab else UI.DIM, Kit.bold)
	if tab != 3: text(a.position + Vector2(930, 46), "Tips $%.2f" % G.tips, 24, UI.AMBER, Kit.bold)
	var what: String = ["", "%s  look closer     " % Controls.key("use"), "%s  follow this one     " % Controls.key("use") if can_follow(at) and not followed(at) else "", "%s  go there     " % Controls.key("use")][tab] if many() > 0 else ""
	if not big: middle(Vector2(size.x / 2, a.end.y + 34), "%s%s %s  turn the page     %s  close" % [what, Controls.key("prev"), Controls.key("next"), Controls.key("back")], 21, UI.TEXT)
	if tab == 3:
		_town(a)
		return
	_slider(a)
	if tab == 2:
		for i in range(top, mini(notes.size(), top + 13)):
			var y := 114.0 + (i - top) * 36
			if heading(i):
				text(a.position + Vector2(26, y), notes[i][0], 24, UI.AMBER, Kit.bold)
				var w := Kit.bold.get_string_size(notes[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
				draw_line(a.position + Vector2(42 + w, y - 8), a.position + Vector2(1084, y - 8), UI.LINE, 1.0)
				continue
			if i == at: draw_rect(note_rect(i), Color(1, 1, 1, 0.06))
			if followed(i): _pin(a.position + Vector2(40, y), UI.AMBER)
			else: draw_circle(a.position + Vector2(40, y - 8), 7, UI.TEAL if notes[i][1] else UI.PINK)
			text(a.position + Vector2(62, y), notes[i][0], 23, UI.DIM if notes[i][1] else UI.TEXT)
		return
	var l := items()
	if l.is_empty(): middle(a.get_center(), ["Nothing yet. Dreams leave things behind.", "No postcards yet. Do something worth writing home about."][tab], 24, UI.DIM)
	for i in l.size():
		if not shows(i): continue
		var r := cell(i)
		draw_rect(r, Color(1, 1, 1, 0.05))
		var pic := Keeps.pic(l[i])
		if pic:
			var k := minf((r.size.x - 12) / pic.get_width(), (r.size.y - 12) / pic.get_height())
			var s := Vector2(pic.get_size()) * k
			draw_texture_rect(pic, Rect2(r.get_center() - s / 2, s), false)
		if i == at: draw_rect(r, UI.PINK, false, 3)
	if tab == 0 and at < l.size():
		var x := a.position + Vector2(756, 90)
		var pic := Keeps.pic(l[at])
		if pic:
			var k := 300.0 / maxf(pic.get_width(), pic.get_height())
			var s := Vector2(pic.get_size()) * k
			draw_texture_rect(pic, Rect2(x + Vector2(168, 150) - s / 2, s), false)
		var tall := Kit.bold.get_multiline_string_size(Keeps.called(l[at]), HORIZONTAL_ALIGNMENT_LEFT, 336, 27).y
		para(Kit.bold, x + Vector2(0, 350), Keeps.called(l[at]), HORIZONTAL_ALIGNMENT_LEFT, 336, 27, -1, UI.AMBER)
		para(Kit.ui, x + Vector2(0, 384 + tall - Kit.bold.get_height(27)), Keeps.ALL[l[at]][2], HORIZONTAL_ALIGNMENT_LEFT, 336, 22, -1, UI.TEXT)
	if big and at < l.size():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05, 0.9))
		var pic := Keeps.pic(l[at])
		var k := minf((size.x - 80) / pic.get_width(), (size.y - 80) / pic.get_height())
		var s := Vector2(pic.get_size()) * k
		draw_texture_rect(pic, Rect2((size - s) / 2, s), false)
		var words := "%s %s  the next one     %s  put it down" % [Controls.key("prev"), Controls.key("next"), Controls.key("back")]
		var w := Kit.ui.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 36
		draw_rect(Rect2(size.x / 2 - w / 2, size.y - 50, w, 36), Color(0.05, 0.03, 0.08, 0.86))
		middle(Vector2(size.x / 2, size.y - 25), words, 21, UI.TEXT)
