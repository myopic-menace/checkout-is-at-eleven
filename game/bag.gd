class_name Bag
extends Mini
## What you've got: things from dreams, soap, postcards, and what people have asked for.

const TABS := ["Kept", "Postcards", "Notes"]
var tab := 0
var at := 0
var big := false


func begin() -> void: tab = o.get("tab", 0)
func auto() -> void: end(1.0)


func items() -> Array:
	return G.keeps.filter(func(k: String) -> bool: return Keeps.ALL.has(k) and (k in Keeps.CARDS) == (tab == 1))


func cols() -> int: return 6 if tab == 0 else 4


func cell(i: int) -> Rect2:
	var a := Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))
	if tab == 0: return Rect2(a.position + Vector2(24 + (i % 6) * 118, 84 + i / 6 * 118), Vector2(108, 108))
	return Rect2(a.position + Vector2(24 + (i % 4) * 268, 84 + i / 4 * 162), Vector2(258, 152))


func _input(e: InputEvent) -> void:
	if ended: return
	var l := items() if tab < 2 else []
	if big:
		if e.is_action_pressed("g_right") or e.is_action_pressed("g_next"): at = (at + 1) % l.size()
		elif e.is_action_pressed("g_left") or e.is_action_pressed("g_prev"): at = (at + l.size() - 1) % l.size()
		elif pressed(e) or e.is_action_pressed("g_back"): big = false
		else: return
	elif e.is_action_pressed("g_back") or e.is_action_pressed("g_bag"): end(1.0)
	elif e.is_action_pressed("g_next"): tab = (tab + 1) % 3; at = 0; Sound.play("paper", -10.0)
	elif e.is_action_pressed("g_prev"): tab = (tab + 2) % 3; at = 0; Sound.play("paper", -10.0)
	elif e is InputEventMouseMotion:
		for i in l.size():
			if cell(i).has_point(e.position): at = i
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in 3:
			if tab_rect(i).has_point(e.position): tab = i; at = 0
		if tab == 1:
			for i in l.size():
				if cell(i).has_point(e.position): at = i; big = true
	elif l.is_empty(): return
	elif e.is_action_pressed("g_right"): at = mini(at + 1, l.size() - 1)
	elif e.is_action_pressed("g_left"): at = maxi(at - 1, 0)
	elif e.is_action_pressed("g_down"): at = mini(at + cols(), l.size() - 1)
	elif e.is_action_pressed("g_up"): at = maxi(at - cols(), 0)
	elif pressed(e) and tab == 1: big = true
	else: return
	get_viewport().set_input_as_handled()


func tab_rect(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-540 + i * 190, -286), Vector2(180, 44))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.7))
	var a := Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))
	draw_rect(a, Color("1a1022"))
	draw_rect(a, UI.LINE, false, 2)
	for i in 3:
		var r := tab_rect(i)
		if i == tab: draw_rect(r, Color(1.0, 0.3, 0.42, 0.5))
		middle(r.get_center() + Vector2(0, 9), TABS[i], 25, UI.TEXT if i == tab else UI.DIM, Kit.bold)
	text(a.position + Vector2(930, 46), "Tips $%.2f" % G.tips, 24, UI.AMBER, Kit.bold)
	middle(Vector2(size.x / 2, a.end.y + 34), "%s %s  turn the page     %s  close" % [Controls.key("prev"), Controls.key("next"), Controls.key("back")], 20, UI.DIM)
	var l := items() if tab < 2 else []
	if tab == 2:
		var y := 130.0
		for q: Array in Game.me.story.town.notes():
			draw_circle(a.position + Vector2(40, y - 8), 7, UI.TEAL if q[1] else UI.PINK)
			text(a.position + Vector2(62, y), q[0], 23, UI.DIM if q[1] else UI.TEXT)
			y += 36
		return
	if l.is_empty(): middle(a.get_center(), ["Nothing yet. Dreams leave things behind.", "No postcards yet. Do something worth writing home about."][tab], 24, UI.DIM)
	for i in l.size():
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
		text(x + Vector2(0, 350), Keeps.called(l[at]), 27, UI.AMBER, Kit.bold)
		draw_multiline_string(Kit.ui, x + Vector2(0, 384), Keeps.ALL[l[at]][2], HORIZONTAL_ALIGNMENT_LEFT, 336, 22, -1, UI.TEXT)
	if big and at < l.size():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.05, 0.9))
		var pic := Keeps.pic(l[at])
		var k := minf((size.x - 80) / pic.get_width(), (size.y - 80) / pic.get_height())
		var s := Vector2(pic.get_size()) * k
		draw_texture_rect(pic, Rect2((size - s) / 2, s), false)
