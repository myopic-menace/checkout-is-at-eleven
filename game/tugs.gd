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


func teach() -> Array: return ["It tugs, and you count. Then you tug back, as many times as it did: {use}."]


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
	RealSets6.towel(self, r)
	draw_rect(Rect2(area.position.x + 1, r.end.y, 878, area.end.y - r.end.y - 1), Color("1a1022"))
	for i in mine if turn or copy else 0: draw_circle(Vector2(c + (i - (mine - 1) / 2.0) * 26, r.position.y + 180), 8, UI.AMBER)
	if said != "":
		draw_rect(Rect2(r.position.x, r.position.y + 14, 876, 42), Color(0.08, 0.04, 0.1, 0.82))
		middle(Vector2(c, r.position.y + 43), said, 24, UI.TEXT)
	var mind := "" if ended else "It's tugging. Count them." if not turn else "Your turn. %s to tug." % Controls.key("use") if GO[go] == 0 else "Your turn. %s to tug back, the same number." % Controls.key("use")
	middle(Vector2(c, area.end.y - 16), mind, 22, UI.AMBER if turn else UI.DIM)
