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
const VIEW := Rect2(18, 76, 840, 440) # the part of the page that's map
const FLAT := 0.53 # how much shorter up is than along, looked at from up here
const SCALE := 5.8
var marks := [] # what there is to do, and where it is
var on := -1 # the one of those that's being looked at, if that's what they're doing
const SHOWN := [4, 3, 13] # rows there's room for


func _init(opts := {}) -> void:
	super(opts)
	page_only = true


func begin() -> void:
	notes = Game.me.story.town.notes()
	if G.place == "town":
		ways = Game.me.story.town.ways() if not Game.me.story.now.has("live") else []
		_look_round()
		_draw_map()
	turn_to(o.get("tab", 0))


var _near := {} # where each thing in the notes is, by what it is to the arrow

func _look_round() -> void:
	var town: Town = Game.me.story.town
	marks = town.marks()
	_near = {}
	for q: Dictionary in marks:
		q["address"] = _up(town.address_of(q.thing) if q.thing != "" else town.address(q.at))
		q["way"] = town.way_to(q.at)
		_near[q.id] = q.address if _near.get(q.id, q.address) == q.address else "All over"
	for q: Array in notes: if q.size() == 3 and q[2].begins_with("at:"): _near[q[2]] = _up(town.address_of(q[2].trim_prefix("at:")))


func _up(s: String) -> String: return s.left(1).to_upper() + s.substr(1)


func pages_() -> int: return 4 if _map else 3


func turn_to(i: int) -> void:
	tab = i % pages_()
	at = 1 if tab == 2 and heading(0) else 0
	top = 0
	on = -1


## From a line in the notes to the same thing on the map.
func show_on_map() -> void:
	var id: String = notes[at][2].trim_prefix("at:") if notes[at].size() == 3 else ""
	turn_to(3)
	for i in marks.size(): if on < 0 and id != "" and id in [marks[i].id, marks[i].thing]: on = i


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
	at = clampi(at + by, 0, maxi(0, many() - 1)) if tab != 3 or on < 0 else at # back to the list, where it was
	on = -1
	if tab == 2 and heading(at): at = at + (1 if by >= 0 or at == 0 else -1) # there's nothing to do with one of those
	if tab == 2: top = clampi(top, at - int(SHOWN[2]) + 1, at - int(heading(at - 1))) # and it stays above the first of its own
	if tab < 2: top = clampi(top, at / cols() - int(SHOWN[tab]) + 1, at / cols())
	if at != was: Sound.play("tick", -16.0)


## Whether the arrow can be sent after this one.
func can_follow(i: int) -> bool: return tab == 2 and i < notes.size() and notes[i].size() == 3 and not notes[i][2].begins_with("at:")


func followed(i: int) -> bool: return can_follow(i) and notes[i][2] == G.flags.get("follow", "story")


func note_rect(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-536, -300 + 114 + (i - top) * 36 - 27), Vector2(1060, 36))


func _follow(id: String) -> void:
	if id == "story": G.flags.erase("follow")
	else: G.flags["follow"] = id
	Sound.play("pick", -8.0)
	Game.me.story.show_goal()


func choose() -> void:
	if can_follow(at):
		_follow(notes[at][2])
		return
	if tab == 3 and on >= 0:
		var q: Dictionary = marks[on]
		if q.id == "" or q.on: return
		_follow(q.id)
		_look_round()
		on = 0
		for i in marks.size(): if marks[i].at == q.at and marks[i].id == q.id: on = i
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
		elif tab == 2: show_on_map()
		else: turn_to(3)
	elif e.is_action_pressed("g_next"): turn_to(tab + 1); Sound.play("paper", -10.0)
	elif e.is_action_pressed("g_prev"): turn_to(tab + pages_() - 1); Sound.play("paper", -10.0)
	elif e is InputEventMouseMotion:
		var i := over_what(e.position)
		if i >= 0:
			at = i
			on = -1
		elif tab == 3 and _mark_at(e.position) >= 0: on = _mark_at(e.position)
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		move((1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1) * (cols() if tab < 2 else 1))
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in pages_():
			if tab_rect(i).has_point(e.position): turn_to(i)
		var i := over_what(e.position)
		if i >= 0:
			at = i
			on = -1
			choose()
		elif tab == 3 and _mark_at(e.position) >= 0:
			on = _mark_at(e.position)
			choose()
	elif tab == 3 and not marks.is_empty() and (e.is_action_pressed("g_right") or e.is_action_pressed("g_left")):
		on = Nudge.along(on if on >= 0 else 0, 1 if e.is_action_pressed("g_right") else -1, marks.size())
		Sound.play("tick", -16.0)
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


## From a place in town to a place on the page. It's turned the way the town is when you're walking about in it.
func spot(at_: Vector2) -> Vector2: return size / 2 - Vector2(560, 300) + VIEW.get_center() + Vector2(at_.x - at_.y - 20.5, (at_.x + at_.y - 78.0) * FLAT) * SCALE
func ground(q: Vector2) -> Vector2: # and back again
	var d := (q - (size / 2 - Vector2(560, 300)) - VIEW.get_center()) / SCALE
	return Vector2(d.x + 20.5 + d.y / FLAT + 78.0, d.y / FLAT + 78.0 - d.x - 20.5) / 2


func _pin_at(q: Dictionary) -> Vector2:
	var r := Rect2(size / 2 - Vector2(560, 300) + VIEW.position, VIEW.size).grow(-14)
	return spot(Vector2(q.at.x, q.at.z)).clamp(r.position + Vector2(0, 10), r.end)


func _mark_at(at_: Vector2) -> int:
	for i in marks.size(): if (_pin_at(marks[i]) - Vector2(0, 8)).distance_to(at_) < 15.0: return i
	return -1


const NAMED := [["Cabins", Vector2(67, 55)], ["Big pillow", Vector2(37, 50)]]


func _town(a: Rect2) -> void:
	var g := Game.me
	var r_ := Rect2(a.position + VIEW.position, VIEW.size)
	var corners := PackedVector2Array([r_.position, Vector2(r_.end.x, r_.position.y), r_.end, Vector2(r_.position.x, r_.end.y)])
	var uv := PackedVector2Array()
	for q in corners: uv.append(ground(q) / Vector2(g.place.w, g.place.d)) # past the edge of town there's more of whatever was last
	draw_colored_polygon(corners, Color.WHITE, uv, _map)
	draw_rect(r_, UI.LINE, false, 2)
	var said: Array[Rect2] = [Rect2(Vector2(r_.end.x - 92, r_.position.y), Vector2(92, 74))] # where there's a name already, or an arrow
	for q: Dictionary in marks: said.append(Rect2(_pin_at(q) - Vector2(10, 21), Vector2(20, 25)))
	var me := spot(Vector2(g.you.position.x, g.you.position.z))
	said.append(Rect2(me - Vector2(12, 12), Vector2(24, 24)))
	var put := func(at_: Vector2, name_: String, px: int, c: Color) -> void:
		var wide := Kit.bold.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		at_.x = clampf(at_.x, r_.position.x + wide / 2 + 6, r_.end.x - wide / 2 - 6)
		var from := at_
		for go in 9: # wherever there's room, up or down
			at_.y = from.y + 11.5 * ((go + 1) / 2) * (1 if go % 2 else -1)
			var box := Rect2(at_ - Vector2(wide / 2, px * 0.56), Vector2(wide, px * 1.12))
			if r_.encloses(box) and not said.any(func(r: Rect2) -> bool: return r.intersects(box)): break
		said.append(Rect2(at_ - Vector2(wide / 2, px * 0.56), Vector2(wide, px * 1.12)))
		draw_string_outline(Kit.bold, at_ - Vector2(wide / 2, -px * 0.32), name_, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 7, Color(0.08, 0.04, 0.1, 0.9))
		middle(at_ + Vector2(0, px * 0.32), name_, px, c, Kit.bold)
	for i in marks.size(): # who it is, for the ones that matter just now
		if marks[i].name != "" and (marks[i].on or i == on): put.call(_pin_at(marks[i]) + Vector2(0, 15), marks[i].name, 19, UI.AMBER if marks[i].on else UI.PINK)
	for q: Array in g.story.town.ways().map(func(w: Array) -> Array: return [w[0], w[2]]) + NAMED:
		if q[1] == Vector2.INF: continue
		var name_: String = q[0].trim_prefix("The ")
		put.call(spot(q[1]), name_[0].to_upper() + name_.substr(1), 18, UI.TEXT)
	var look := on if on >= 0 else 0
	for i in range(marks.size() - 1, -1, -1):
		var c := UI.AMBER if marks[i].on else UI.PINK
		if i == on: draw_arc(_pin_at(marks[i]) - Vector2(0, 9), 17.0, 0, TAU, 28, UI.TEXT, 2.5, true)
		_pin(_pin_at(marks[i]) + (Vector2(0, sin(t * 4.0) * 3.0) if marks[i].on else Vector2.ZERO), c)
	# you, and which way you're facing
	var way := Vector2(sin(g.you.rotation.y), cos(g.you.rotation.y))
	way = Vector2(way.x - way.y, (way.x + way.y) * FLAT).normalized()
	var tri := PackedVector2Array([me + way * 14, me - way * 8 + way.orthogonal() * 9, me - way * 4, me - way * 8 - way.orthogonal() * 9])
	draw_colored_polygon(tri, UI.TEAL)
	draw_polyline(tri + PackedVector2Array([tri[0]]), Color(0, 0, 0, 0.85), 2.0)
	# the compass
	var mid := Vector2(r_.end.x - 46, r_.position.y + 38)
	draw_circle(mid, 34, Color(0.08, 0.04, 0.1, 0.72))
	for q: Array in [["N", Vector2(1, -FLAT)], ["E", Vector2(1, FLAT)], ["S", Vector2(-1, FLAT)], ["W", Vector2(-1, -FLAT)]]:
		var to_: Vector2 = q[1]
		draw_line(mid, mid + to_ * 13, UI.AMBER if q[0] == "N" else UI.DIM, 2.0)
		middle(mid + to_ * 22 + Vector2(0, 5), q[0], 15, UI.AMBER if q[0] == "N" else UI.TEXT, Kit.bold)
	# and in words
	var line := a.position + Vector2(20, VIEW.end.y + 32)
	if not marks.is_empty():
		var q: Dictionary = marks[look]
		_pin(line + Vector2(9, 1), UI.AMBER if q.on else UI.PINK)
		text(line + Vector2(28, 0), q.goal, _to_fit(q.goal, 24, 806, Kit.bold), UI.TEXT, Kit.bold)
		text(line + Vector2(28, 30), "%s%s. %s." % [q.name + ". " if q.name != "" and marks.filter(func(m: Dictionary) -> bool: return m.id == q.id).size() > 1 and q.id != "" else "", q.address, q.way], 21, UI.DIM)
	else: text(line, "You're %s." % g.story.town.address(g.you.position).to_lower().replace("rooms", "Rooms"), 21, UI.DIM)
	text(a.position + Vector2(868, 46), "Go straight to" if not ways.is_empty() else "Not just now", 22, UI.AMBER if not ways.is_empty() else UI.DIM, Kit.bold)
	for q: Array in [[UI.AMBER, "Where you're wanted"], [UI.PINK, "Something you could do"]]: # what the arrows are
		var k := a.position + Vector2(882, 558 if q[0] == UI.AMBER else 584)
		_pin(k + Vector2(0, 4), q[0])
		text(k + Vector2(18, 3), q[1], 18, UI.DIM)
	for i in ways.size():
		var r := way_rect(i)
		draw_rect(r, Color(1.0, 0.5, 0.66, 0.22) if i == at and on < 0 else Color(1, 1, 1, 0.04))
		if i == at and on < 0: draw_rect(r, UI.TEAL, false, 1)
		var big_ := mini(21, int(r.size.y * 0.72))
		while big_ > 14 and Kit.ui.get_string_size(ways[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big_).x > r.size.x - 22: big_ -= 1
		text(r.position + Vector2(14, r.size.y / 2 + big_ * 0.36), ways[i][0], big_, UI.TEXT if i == at and on < 0 else UI.DIM)


## As big as that, or as big as there's room for.
func _to_fit(s: String, px: int, w: float, f: Font) -> int:
	while px > 15 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w: px -= 1
	return px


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
	if tab == 3 and on >= 0: what = "%s  follow this one     " % Controls.key("use") if marks[on].id != "" and not marks[on].on else ""
	if tab == 3 and marks.size() > 1: what = "Left, right  see the others     " + what
	if tab == 2 and _map and at < notes.size() and notes[at].size() == 3 and marks.any(func(q: Dictionary) -> bool: return notes[at][2].trim_prefix("at:") in [q.id, q.thing]): what += "%s  on the map     " % Controls.key("map")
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
			var near: String = _near.get(notes[i][2], "") if notes[i].size() == 3 else ""
			var wide := Kit.ui.get_string_size(near, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
			text(a.position + Vector2(62, y), notes[i][0], _to_fit(notes[i][0], 23, 1000.0 - wide, Kit.ui), UI.DIM if notes[i][1] else UI.TEXT)
			if near != "": text(a.position + Vector2(1084 - wide, y), near, 20, UI.TEAL)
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
