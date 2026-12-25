class_name Tugs
extends Mini
## There's a towel under a door, and there's somebody on the other end of it. However many times it tugs, you tug back.
## The last go's the other way round: you start.

const GO := [1, 3, 2, 0] # and 0's yours
var go := 0
var beat := 0.0 # till the next one of theirs
var left := 0 # how many they've still to do
var mine := 0
var quiet := 0.0 # since the last of yours
var pull := 0.0 # below 0 it's gone their way, above it's come yours
var turn := false # yours
var misses := 0
var slow := 1.0
var said := ""
var copy := false # it's doing yours back


func begin() -> void: _theirs(GO[0], 0.9)


func _theirs(n: int, wait: float) -> void:
	turn = false
	left = n
	beat = wait


func auto() -> void: end(1.0)


func _input(e: InputEvent) -> void:
	if ended or not turn or not pressed(e): return
	get_viewport().set_input_as_handled()
	if mine >= 11: return
	mine += 1
	quiet = 0.0
	pull = 1.0
	Sound.play("rustle", -4.0, 1.25)


func step(dt: float) -> void:
	pull = move_toward(pull, 0.0, dt * 3.4)
	if ended: return
	if not turn:
		beat -= dt
		if beat > 0.0: return
		if left > 0:
			left -= 1
			pull = -1.0
			beat = 0.5 * slow if left > 0 else 0.55
			Sound.play("rustle", -4.0, 0.7)
			return
		if copy: # and that's the end of the conversation
			said = "%s" % (["", "One. It got it.", "Two. It's very careful about it.", "Three. It knows that one."][mine] if mine < 4 else "All %d of them. It counted." % mine if mine < 11 else "Eleven. Of course it did.")
			Sound.play("whale", -14.0, 1.6)
			end(1.0, 2.2)
			return
		turn = true
		mine = 0
		quiet = 0.0
		return
	quiet += dt
	if mine == 0 or quiet < Settings.by_more(1.5, 1.1): return
	if GO[go] == 0:
		copy = true
		said = ""
		_theirs(mine, 0.5)
	elif mine == GO[go] or misses >= 1:
		said = ["That's right. It sounds pleased. It's a sort of settling.", "There's a small bump, behind the door. It might be clapping.", "It's stopped. It's waiting. It's your turn to start."][go] if mine == GO[go] else "Near enough, it seems to think."
		Sound.play("good", -10.0)
		go += 1
		misses = 0
		slow = 1.0
		if GO[go] == 0:
			turn = true
			mine = 0
			quiet = 0.0
		else: _theirs(GO[go], 1.7)
	else:
		misses += 1
		slow = 1.5
		said = "It waits. Then it does it again, slower, in case it was mumbling."
		_theirs(GO[go], 1.7)


func _draw() -> void:
	frame("Tug", "")
	var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
	var c := r.get_center().x
	draw_rect(r, Color("c89038")) # the wallpaper
	for i in 22: draw_rect(Rect2(r.position + Vector2(i * 40, 0), Vector2(18, 216)), Color("d8a24a"))
	draw_rect(Rect2(c - 300, r.position.y, 600, 206), Color("5a2a1a"))
	draw_rect(Rect2(c - 270, r.position.y, 540, 200), Color("b02c26"))
	draw_rect(Rect2(c - 210, r.position.y, 420, 130), Color("c23a30"))
	var breath := 0.5 + sin(t * 1.3) * 0.5
	draw_rect(Rect2(c - 270, r.position.y + 200, 540, 16), Color("ffd890").lerp(Color("ffb060"), breath)) # and a light on, under it
	draw_rect(Rect2(r.position + Vector2(0, 216), Vector2(876, 220)), Color("7a2a38"))
	for i in range(1, 8):
		draw_colored_polygon(PackedVector2Array([Vector2(c - 420 + i * 105, r.position.y + 296), Vector2(c - 385 + i * 105, r.position.y + 326), Vector2(c - 420 + i * 105, r.position.y + 356), Vector2(c - 455 + i * 105, r.position.y + 326)]), Color("8a3a44"))
	draw_colored_polygon(PackedVector2Array([Vector2(c - 270, r.position.y + 216), Vector2(c + 270, r.position.y + 216), Vector2(c + 330, r.position.y + 262), Vector2(c - 330, r.position.y + 262)]), Color(1.0, 0.85, 0.5, 0.16 + breath * 0.1))
	# the towel, as much of it as there is on this side
	var top := r.position.y + 206
	var y := r.position.y + 316 + pull * 46.0
	var w := 74.0 - absf(pull) * 10.0
	draw_colored_polygon(PackedVector2Array([Vector2(c - 54, top), Vector2(c + 54, top), Vector2(c + w, y), Vector2(c - w, y)]), Color("f4ead8"))
	for k: float in [0.55, 0.68]: draw_line(Vector2(c - lerpf(54, w, k), lerpf(top, y, k)), Vector2(c + lerpf(54, w, k), lerpf(top, y, k)), Color("4a90a0"), 7)
	draw_line(Vector2(c - 16, lerpf(top, y, 0.1)), Vector2(c - 20, y - 8), Color("d8ccb8"), 3, true)
	draw_line(Vector2(c + 20, lerpf(top, y, 0.2)), Vector2(c + 24, y - 8), Color("d8ccb8"), 3, true)
	for q: float in [-1.0, 1.0]: # your hands
		draw_line(Vector2(c + q * (w - 8), y + 4), Vector2(c + q * 130, r.end.y), Small3.own("top"), 40, true)
		draw_circle(Vector2(c + q * (w - 8), y + 2), 23, Small3.own("skin"))
		for i in 3: draw_line(Vector2(c + q * (w - 24) + (i - 1) * 11, y - 14), Vector2(c + q * (w - 24) + (i - 1) * 11, y + 4), Small3.own("skin").darkened(0.12), 4, true)
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022"))
	for i in mine if turn or copy else 0: draw_circle(Vector2(c + (i - (mine - 1) / 2.0) * 26, r.position.y + 180), 8, UI.AMBER)
	if said != "":
		draw_rect(Rect2(r.position.x, r.position.y + 14, 876, 42), Color(0.08, 0.04, 0.1, 0.82))
		middle(Vector2(c, r.position.y + 43), said, 24, UI.TEXT)
	var mind := "" if ended else "It's tugging." if not turn else "Your turn. %s to tug, as many as you like." % Controls.key("use") if GO[go] == 0 else "Your turn. %s to tug back." % Controls.key("use")
	middle(Vector2(c, area.end.y - 16), mind, 22, UI.AMBER if turn else UI.DIM)
