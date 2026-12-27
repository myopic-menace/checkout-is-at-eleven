class_name Dime
extends Mini
## Ten cents in the machine at the edge of town, and a good look at two hills. {"all": true} is the same two hills, once you know.
## {"far": true} is what anybody can see from the fence without a dime, on a good day. With "still" as well, nobody's told you to look twice, and they're hills.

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


func teach() -> Array: return ["Look around with {move}. If something's not right, stay on it a moment."]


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
	if o.get("still", false): b = 0.0
	elif o.has("far"): # turning over, a bit at a time, and then keeping still
		var k := smoothstep(1.2, 3.4, t)
		b = -46.0 * k + sin(k * PI) * 30.0
	var hill := func(mid: float, wide: float) -> float: return 1.0 - smoothstep(0.34, 1.0, absf(x - mid) / wide)
	var y: float = 640.0 - 60.0 * hill.call(1480.0, 420.0) - 14.0 * sin(x / 90.0) + b * 0.4 * hill.call(1480.0, 420.0)
	return y - (290.0 + b) * hill.call(610.0, 260.0) - (270.0 - b) * hill.call(1010.0, 250.0) - (10.0 + b * 0.5) * hill.call(810.0, 120.0)


func _draw() -> void:
	frame("And then you see it" if o.has("all") else "Two hills" if o.has("far") else "Ten cents", "")
	pane.position = area.position + Vector2(2, 62)
	pane.size = Vector2(876, 412)
	RealSets6.valley(self, Rect2(pane.position, pane.size))
	pane.queue_redraw()
	var mid := area.get_center().x
	if _wide():
		var words := "The left one goes down, and the right one comes up." if t < 5.0 else "All the pines lean over, and lean back."
		if o.has("far"): words = "They're hills." if t < 1.4 else "Very slowly, one of the hills gets more comfortable."
		if o.get("still", false): words = "They're hills." if t < 3.0 else "They're very good at it."
		middle(Vector2(mid, area.end.y - 24), words, 24, UI.TEXT)
		if t > 2.0: text(Vector2(area.end.x - 110, area.position.y + 42), "%s  next" % Controls.key("use"), 20, UI.DIM)
		return
	for i in SIGHTS.size(): draw_circle(area.position + Vector2(800 + i * 24, 36), 7, UI.AMBER if i < seen.size() else Color("3a3050"))
	if seen.size() == 2 and t - _then > 3.5: middle(Vector2(mid, area.end.y - 24), "Something's moved. In the dip, in the middle.", 24, UI.TEXT)
	elif hint() != "": middle(Vector2(mid, area.end.y - 24), hint(), 24, UI.TEXT)
	elif said != "": middle(Vector2(mid, area.end.y - 24), said, 24, UI.TEXT)
	else: middle(Vector2(mid, area.end.y - 24), "Have a good look at it all: %s" % Controls.key("move") if t < 10.0 else "%s: look around. Try the edges." % Controls.key("move"), 22, UI.TEXT)


func _look() -> void:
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
