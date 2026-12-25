class_name Hark
extends Mini
## A glass on the ground, and an ear on the glass. It goes up, and you say when it turns. Then it goes down, and you've got a hill, on paper.
## o: which (pool, vending or look), heard (how many places you've done already: the more there are, the less it says out loud)

const LONG := 11.0 # what it counts to
const PACE := 0.56 # and how long each of them takes. Nobody's got eleven whole seconds
const NEAR := 1.3 # how close is close enough
var count := 0.0 # up to eleven, and back down again
var down := false
var got := -1.0 # when you said it had turned
var goes := 0
var said := ""
var still := 0.0
var _last := -1
var _town: Town
var _lifts: Node3D


func begin() -> void:
	_town = Game.me.story.town
	if o.which == "vending" and Game.me.place.things.has("vending"): _lifts = Game.me.place.things["vending"].node


func _exit_tree() -> void:
	_town.swell = -1.0
	if is_instance_valid(_lifts): _lifts.position.y = 0.0


func full() -> float: return sin(clampf(count / LONG, 0.0, 1.0) * PI / 2)


func auto() -> void: end(1.0)


func _input(e: InputEvent) -> void:
	if ended or down or still > 0.0 or not pressed(e): return
	get_viewport().set_input_as_handled()
	if count < LONG - NEAR:
		said = "Not yet. It's still going." if count > 3.0 else "It's only just started."
		Sound.play("tick", -8.0, 0.7)
		return
	_turn(true)


func _turn(yours: bool) -> void:
	if yours:
		got = count
		said = "There."
		Sound.play("ding", -6.0, 0.7)
	else:
		said = "It's turned. Get it the next time." if goes == 0 else "And that's it turned."
	count = LONG
	still = 0.7


func step(dt: float) -> void:
	_town.swell = full()
	if _lifts: _lifts.position.y = full() * 0.22
	if ended: return
	if still > 0.0:
		still -= dt
		if still <= 0.0:
			down = true
			Sound.play("hum", -8.0, 0.4)
		return
	if not down:
		if count == 0.0: Sound.play("hum", -8.0, 0.5)
		count += dt / PACE
		if int(count) != _last and int(count) <= int(LONG):
			_last = int(count)
			Sound.play("tick", -16.0, 0.8 + full() * 0.4)
		if count >= LONG + NEAR: _turn(false)
		return
	count -= dt / PACE * 2.2
	if count > 0.0: return
	count = 0.0
	goes += 1
	if got >= 0.0 or goes >= 3:
		end(1.0, 0.5)
		return
	down = false
	said = ""
	_last = -1


## How much of the number you're told. The first time, all of it. After that you know.
func told() -> bool:
	var n: int = o.get("heard", 0)
	return down or still > 0.0 or n == 0 or count < (5.0 if n == 1 else 2.0)


func _draw() -> void:
	var mid := size.x / 2
	var slip := Rect2(mid - 222, 96, 444, 150)
	draw_rect(slip.grow(5), Color(0.06, 0.03, 0.12, 0.85))
	draw_rect(slip, Color("f4ecd8"))
	for i in 12: draw_line(Vector2(slip.position.x + i * 40.3, slip.position.y), Vector2(slip.position.x + i * 40.3, slip.end.y), Color("d8c8b0"), 1.0)
	for i in int(o.get("heard", 0)): _hill(slip, LONG * 2, Color("c8a0a8"), 5.0 - i) # the ones from before, underneath. It's always the same hill
	var far := LONG * 2 - count if down else minf(count, LONG)
	var tip := _hill(slip, far, Color("7a2a4a"), 3.0)
	draw_circle(tip, 7.0, Color("2a1a30"))
	var big := "?"
	if told(): big = str(mini(int(count), int(LONG)))
	draw_string_outline(Kit.neon, Vector2(mid + 236, 198), big, HORIZONTAL_ALIGNMENT_CENTER, 110, 76, 14, Color(0.06, 0.03, 0.12, 0.9))
	draw_string(Kit.neon, Vector2(mid + 236, 198), big, HORIZONTAL_ALIGNMENT_CENTER, 110, 76, UI.AMBER if not down else UI.DIM)
	var words := said
	if words == "": words = {"pool": "Up goes the water.", "vending": "Up goes the wall.", "look": "Up comes the air."}[o.which]
	draw_rect(Rect2(mid - 330, size.y - 136, 660, 84), Color(0.06, 0.03, 0.12, 0.8))
	middle(Vector2(mid, size.y - 102), words, 24, UI.TEXT)
	middle(Vector2(mid, size.y - 68), "%s when it turns around" % Controls.key("use"), 22, UI.DIM)


## The line, as far as it's gotten. Gives back where the pen is.
func _hill(r: Rect2, far: float, c: Color, wide: float) -> Vector2:
	var pts := PackedVector2Array()
	var steps := maxi(2, int(far * 4.0))
	for i in steps + 1:
		var x := far * i / steps
		var up := sin(minf(x, LONG * 2 - x) / LONG * PI / 2)
		pts.append(Vector2(r.position.x + x / (LONG * 2) * r.size.x, r.end.y - 22 - up * (r.size.y - 48)))
	draw_polyline(pts, c, wide, true)
	return pts[-1]
