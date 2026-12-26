class_name Dime
extends Mini
## Ten cents in the machine at the edge of town, and a good look at two hills. {"all": true} is the same two hills, once you know.
## {"far": true} is what anybody can see from the fence without a dime, on a good day.

## Where it is along the valley, how far down from the top, what it is, and what there is to be said about it.
const SIGHTS := [[610.0, 30.0, "crease", "There's a crease along the top. Rock doesn't crease."], [1110.0, 190.0, "hem", "The pines go in a line. Then they turn a corner. That's a hem."],
	[812.0, -12.0, "goat", "A goat. It goes up. It goes down. It isn't climbing."]]
const ROCK := ["c8704a", "d8905a", "a84a3e", "e0a068", "b05a48", "8a3f42", "7a3a48", "6a3448"]
const PATCH := ["c84a4a", "e8a84a", "4a7a8a", "e8d8b0", "8a4a7a", "5a8a5a", "d8784a", "6a6ab0", "f0b0a0"]
const CELL := 55.0
var at := Vector2(1500, 580)
var seen := {}
var on := ""
var dwell := 0.0
var said := ""
var shut := 1.0 # the lids
var _then := 0.0 # when there was only one to go
var _since := 0.0 # how long it's been since there was anything to look at
var last := 0.0 # how long since the last of the three
var pane := Control.new()


func begin() -> void:
	page_only = _wide()
	pane.clip_contents = true
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pane.draw.connect(_look)
	add_child(pane)


func auto() -> void: end(1.0)


func _input(e: InputEvent) -> void:
	if _wide() and t > 2.0 and not ended and (pressed(e) or e.is_action_pressed("g_back")):
		get_viewport().set_input_as_handled()
		end(1.0)


func step(dt: float) -> void:
	var gone := last > 3.4
	shut = move_toward(shut, 1.0 if gone else 0.0, dt * (5.0 if gone else 1.6))
	if _wide(): return
	if last > 0.0:
		if last < 3.4 and last + dt >= 3.4: Sound.play("clunk", -4.0)
		last += dt
		if last > 4.4 and not ended: end(1.0)
		return
	var push := Controls.stick()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): push = ((get_local_mouse_position() - area.get_center()) / 120.0).limit_length(1.0)
	at += push * dt * 430.0
	at = at.clamp(Vector2(430, 300), Vector2(1640, 700))
	var now := ""
	for q: Array in SIGHTS: if (q[2] != "goat" or seen.size() == 2) and Vector2(q[0], top(q[0]) + q[1]).distance_to(at) < 78.0: now = q[2]
	if now != on:
		on = now
		dwell = 0.0
	_since += dt
	if on == "" or seen.has(on): return
	dwell += dt
	if dwell < 0.35: return
	seen[on] = t
	_since = 0.0
	Sound.play("pick", -8.0)
	for q: Array in SIGHTS: if q[2] == on: said = q[3]
	if seen.size() == 2: _then = t
	if seen.size() == SIGHTS.size(): last = 0.01


## Which way to look, for anybody who's been at it a while.
func hint() -> String:
	if _since < Settings.by(12.0, 18.0): return ""
	return "Try the left one. Along the very top." if not seen.has("crease") else "Try the right one. Go down with the pines." if not seen.has("hem") else ""


## All of it at once, and nothing to look for.
func _wide() -> bool: return o.has("all") or o.has("far")


## In, and out. One goes down as the other comes up.
func breath() -> float: return sin(t * 0.95 - 0.6)


## How far down the picture the top of everything is, this far along.
func top(x: float) -> float:
	var b := breath() * (16.0 if o.has("all") else 9.0)
	if o.has("far"): # turning over, a bit at a time, and then keeping still
		var k := smoothstep(1.2, 3.4, t)
		b = -46.0 * k + sin(k * PI) * 30.0
	var hill := func(mid: float, wide: float) -> float: return 1.0 - smoothstep(0.34, 1.0, absf(x - mid) / wide)
	var y: float = 640.0 - 60.0 * hill.call(1480.0, 420.0) - 14.0 * sin(x / 90.0) + b * 0.4 * hill.call(1480.0, 420.0)
	return y - (290.0 + b) * hill.call(610.0, 260.0) - (270.0 - b) * hill.call(1010.0, 250.0) - (10.0 + b * 0.5) * hill.call(810.0, 120.0)


func _draw() -> void:
	frame("And then you see it" if o.has("all") else "Two hills" if o.has("far") else "Ten cents", "")
	pane.position = area.position + Vector2(2, 62)
	pane.size = Vector2(876, 412)
	pane.queue_redraw()
	var mid := area.get_center().x
	if _wide():
		var words := "The left one goes down, and the right one comes up." if t < 5.0 else "All the pines lean over, and lean back."
		if o.has("far"): words = "They're hills." if t < 1.4 else "Very slowly, one of the hills gets more comfortable."
		middle(Vector2(mid, area.end.y - 24), words, 24, UI.TEXT)
		if t > 2.0: text(Vector2(area.end.x - 110, area.position.y + 42), "%s  next" % Controls.key("use"), 20, UI.DIM)
		return
	for i in SIGHTS.size(): draw_circle(area.position + Vector2(800 + i * 24, 36), 7, UI.AMBER if i < seen.size() else Color("3a3050"))
	if seen.size() == 2 and t - _then > 3.5: middle(Vector2(mid, area.end.y - 24), "Something's moved. In the dip, in the middle.", 24, UI.TEXT)
	elif hint() != "": middle(Vector2(mid, area.end.y - 24), hint(), 24, UI.TEXT)
	elif said != "": middle(Vector2(mid, area.end.y - 24), said, 24, UI.TEXT)
	else: middle(Vector2(mid, area.end.y - 24), "%s: look around." % Controls.key("move") if t < 10.0 else "%s: look around. Try the edges." % Controls.key("move"), 22, UI.TEXT)


func _look() -> void:
	var z := 0.75 if o.has("far") else 0.44 if o.has("all") else 1.6
	var eye := Vector2(810, 540) if o.has("far") else Vector2(1070, 580) if o.has("all") else at
	pane.draw_set_transform(pane.size / 2 - eye * z, 0.0, Vector2(z, z))
	_valley()
	pane.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not _wide(): _lenses()
	var h := pane.size.y / 2 * shut
	if shut > 0.0:
		pane.draw_rect(Rect2(0, 0, pane.size.x, h), Color("0a0810"))
		pane.draw_rect(Rect2(0, pane.size.y - h, pane.size.x, h), Color("0a0810"))


## Two round holes to look through, and the dark there is around them.
func _lenses() -> void:
	var c := pane.size / 2
	var up := PackedVector2Array([Vector2.ZERO])
	var down := PackedVector2Array([Vector2(0, pane.size.y)])
	for i in 147:
		var x := i * 6.0
		var h := 0.0
		for q: float in [-138.0, 138.0]: h = maxf(h, sqrt(maxf(0.0, 200.0 * 200.0 - pow(x - c.x - q, 2.0))))
		up.append(Vector2(x, c.y - h + 0.5))
		down.append(Vector2(x, c.y + h - 0.5))
	up.append(Vector2(pane.size.x, 0))
	down.append(pane.size)
	for l: PackedVector2Array in [up, down]: pane.draw_colored_polygon(l, Color("0a0810"))


func _valley() -> void:
	var know := smoothstep(0.8, 3.6, t) if o.has("all") else 0.0 # once you've seen it, you can't not
	var day: bool = o.has("far") and G.hour < 18.0 # the other two are only ever at sundown
	for i in 90: pane.draw_rect(Rect2(-100, 40 + i * 8, 2400, 9), Color("5a9ad0" if day else "2a2450").lerp(Color("f4e4c0" if day else "f08a5a"), clampf(i / 72.0, 0.0, 1.0)))
	if not day: for i in 40: pane.draw_circle(Vector2(fmod(i * 317.0, 2300.0), 60 + fmod(i * 71.0, 200.0)), 1.6, Color(1, 0.95, 0.85, 0.5 + 0.3 * sin(t * 2.0 + i)))
	pane.draw_circle(Vector2(1660, 330), 34, Color("fff0d0"))
	# what it breathes out
	for i in 16:
		var k := fposmod(i / 16.0 + t * 0.045, 1.0)
		pane.draw_circle(Vector2(1905 + sin(i * 2.4) * (30 + k * 90), 720 - k * 330), 26 + k * 44, Color(0.95, 0.84, 0.92, 0.7 * (1.0 - k)))
	for i in 34:
		var x := i * CELL
		var tops: Array[float] = []
		for e in 5: tops.append(top(x + e * CELL / 4.0))
		for j in 13:
			var y := j * 62.0
			var c := Color(ROCK[j % ROCK.size()]).lerp(Color(PATCH[(i * 4 + j * 2 + (i / 3 + j) * (j / 2) % 3) % PATCH.size()]).darkened(0.22), know)
			var l := PackedVector2Array()
			for e in 5: l.append(Vector2(x + e * CELL / 4.0 + (0.6 if e == 4 else 0.0), tops[e] + y))
			for e in 5: l.append(Vector2(x + (4 - e) * CELL / 4.0 + (0.6 if e == 0 else 0.0), tops[4 - e] + y + 63))
			pane.draw_colored_polygon(l, c)
			if know > 0.0: # the stitches
				for q in 4: pane.draw_line(l[q].lerp(l[q + 1], 0.2), l[q].lerp(l[q + 1], 0.7), Color(1, 0.95, 0.85, 0.55 * know), 2.5)
	pane.draw_rect(Rect2(34 * CELL, 640, 122, 700), Color("120c20"))
	pane.draw_rect(Rect2(34 * CELL + 120, 625, 400, 700), Color("5a3048"))
	if not o.has("far"): _signs() # from here, you'd only call it rock
	for i in 46: # pines
		var x := 20.0 + i * 41.0
		if absf(x - 610) > 130 and absf(x - 1010) > 260: _pine(Vector2(x, top(x) + 130 + fmod(i * 53.0, 190.0)), 0.9)
	if o.has("far"): return # everybody's behind you
	# everybody
	for i in 15:
		var x := 1270.0 + i * 31.0
		var p := Vector2(x, top(x) + 6 + (i % 3) * 13)
		pane.draw_rect(Rect2(p + Vector2(-11, -16), Vector2(22, 18)), Color("3a2a40"))
		pane.draw_colored_polygon(PackedVector2Array([p + Vector2(-14, -15), p + Vector2(0, -26), p + Vector2(14, -15)]), Color("a03a3a"))
		pane.draw_rect(Rect2(p + Vector2(-5, -11), Vector2(9, 7)), Color("ffe08a"))
	if seen.size() < 2 and not o.has("all"): return # it's only just wandered up
	var trot := 0.0 if o.has("all") or seen.has("goat") else maxf(0.0, 1.0 - (t - float(seen.values().max())) / 2.6)
	_goat(Vector2(812 - trot * 60.0, top(812 - trot * 60.0)))


## The crease and the hem, for anybody who's paid to look.
func _signs() -> void:
	# the crease, which is a fold in the top of something
	var fold := PackedVector2Array()
	for i in 12: fold.append(Vector2(525 + i * 15.5, top(525 + i * 15.5) + 26 + sin(i * 0.9) * 5.0))
	pane.draw_polyline(fold, Color("6a2c34"), 6, true)
	for i in fold.size(): fold[i].y += 6
	pane.draw_polyline(fold, Color("f0b888"), 3, true)
	# pines, in rows. The hem's the row that turns a corner.
	for i in 13: _pine(Vector2(890 + i * 18.5, top(890 + i * 18.5) + 200), 1.0)
	for i in 9: _pine(Vector2(1112, top(1112) + 200 + i * 24), 1.0)


func _pine(p: Vector2, s: float) -> void:
	var lean := breath() * (13.0 if o.has("all") else 3.0)
	for i in 3:
		var l := PackedVector2Array([Vector2(-11 + i * 2.5 + lean * i * 0.3, -i * 10), Vector2(11 - i * 2.5 + lean * i * 0.3, -i * 10), Vector2(lean * (i + 1) * 0.33, -16 - i * 10)])
		for k in 3: l[k] = p + l[k] * s
		pane.draw_colored_polygon(l, Color("2c4a40"))


func _goat(p: Vector2) -> void:
	var c := Color("f4ead8")
	for q: float in [-11.0, -6.0, 7.0, 12.0]: pane.draw_line(p + Vector2(q, -10), p + Vector2(q, 1), Color("b8a890"), 3)
	pane.draw_rect(Rect2(p + Vector2(-14, -23), Vector2(28, 15)), c)
	pane.draw_line(p + Vector2(-14, -21), p + Vector2(-19, -27), c, 4)
	pane.draw_rect(Rect2(p + Vector2(10, -34), Vector2(15, 12)), c)
	for q: float in [12.0, 17.0]: pane.draw_line(p + Vector2(q, -33), p + Vector2(q - 6, -43), Color("8a7a68"), 3, true)
	pane.draw_line(p + Vector2(21, -23), p + Vector2(20, -16), c, 3) # the beard
	pane.draw_circle(p + Vector2(19, -29), 1.6, Color("181018"))
