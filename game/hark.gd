class_name Hark
extends Mini
## A glass on the ground, and an ear on the glass. It goes up, and you say when it turns. Then it goes down, and you've got a hill, on paper.
## o: which (pool, icebox or look), heard (how many places you've done already: the more there are, the less it says out loud)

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


func teach() -> Array: return ["Something's going up, very slowly, and then it's coming down again. You're counting how long it takes.", "Watch the line. Press {use} at the very top, when it turns around.", "If you miss it, it comes around again."]


func begin() -> void:
	_town = Game.me.story.town
	if o.which == "icebox" and Game.me.place.things.has("icebox"): _lifts = Game.me.place.things["icebox"].node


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
			if got >= 0.0 and int(o.get("heard", 0)) >= 2: # that's the third place. They know how it comes down
				end(1.0, 0.5)
				return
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
	if words == "": words = {"pool": "Up goes the water.", "icebox": "Up goes the wall.", "look": "Up comes the air."}[o.which]
	draw_rect(Rect2(mid - 222, size.y - 136, 444, 84), Color(0.06, 0.03, 0.12, 0.8))
	middle(Vector2(mid, size.y - 102), words, 23, UI.TEXT)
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


## The same glass's big sister: a box in the ground, and something a very long way off behind the breathing. You say when you feel it.
## o: box (0 is one bump, 1 is one with a long count before it, 2 is a pair), at (the box, which jumps)
class Far extends Mini:
	const EVERY := [3.8, 6.2, 4.4] # how long from one to the next
	const FIRST := [2.4, 1.4, 2.4]
	const EARLY := 0.5 # how far out you can be
	const LATE := 0.75 # nobody sees it coming, so there's longer after
	const APART := 0.62 # from the heel to the toe
	const SPEED := 74.0 # how fast the paper goes
	var felt := {} # which of them you've had: 0, and with a pair, 1
	var marks: Array = [] # [when, which]
	var said := ""
	var _hop := 0.0
	var _was := 0.0
	var _home := 0.0


	func teach() -> Array: return ["Two things are going on. The slow one's only the breathing.", "What you're after is a bump, behind it. Press {use} as soon as you feel one."]

	func begin() -> void: _home = (o.at as Node3D).position.y


	func _exit_tree() -> void:
		if is_instance_valid(o.at): (o.at as Node3D).position.y = _home


	func auto() -> void: end(1.0)


	func wants() -> int: return 2 if o.box == 2 else 1


	## Every one there's been, or is about to be, round about `when`: [when, which]
	func about(when: float, wide: float) -> Array:
		var out := []
		for i in wants():
			var from: float = FIRST[o.box] + i * APART
			var n := maxi(0, roundi((when - from) / EVERY[o.box]))
			var at: float = from + n * EVERY[o.box]
			if absf(at - when) <= wide: out.append([at, i])
		return out


	func _input(e: InputEvent) -> void:
		if ended or t < 0.2 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if felt.size() >= wants(): return
		var near := about(t, LATE).filter(func(q: Array) -> bool: return not felt.has(q[1]) and t > q[0] - EARLY) # with a pair, it's the heel first
		if o.box == 1 and t > FIRST[1] - EARLY and t < FIRST[1] + LATE:
			said = "That's one. Now count to the next."
			return
		if near.is_empty():
			said = "That's only the breathing. It's behind that."
			Sound.play("tick", -10.0, 0.7)
			return
		felt[near[0][1]] = true
		marks.append(near[0])
		said = "There." if felt.size() >= wants() else "There. And there's another bit to it."
		Sound.play("ding", -8.0, 0.6)
		if felt.size() >= wants(): end(1.0, 1.5)


	func step(dt: float) -> void:
		for i in wants():
			var at: float = FIRST[o.box] + i * APART
			while at < _was: at += EVERY[o.box]
			if at < t:
				Sound.play("thump", -3.0, 0.5 + 0.12 * i)
				Sound.felt(0.0, 0.35 - 0.1 * i, 0.15)
				Game.me.stage.shake = maxf(Game.me.stage.shake, 0.09)
				_hop = 1.0
		_was = t
		_hop = move_toward(_hop, 0.0, dt * 4.0)
		(o.at as Node3D).position.y = _home + sin(_hop * PI) * 0.16
		if not ended and t > FIRST[o.box] + EVERY[o.box] * 4.0: end(1.0)


	func _draw() -> void:
		var mid := size.x / 2
		var slip := Rect2(mid - 222, 96, 444, 150)
		draw_rect(slip.grow(5), Color(0.06, 0.03, 0.12, 0.85))
		draw_rect(slip, Color("f4ecd8"))
		var pen := slip.end.x - 60.0
		var pts := PackedVector2Array()
		var x := slip.position.x
		while x <= pen:
			var when := t - (pen - x) / SPEED
			var y := 92.0 - sin(when * TAU / 5.0) * 15.0
			for q: Array in about(when, 0.16): if when >= 0.0: y -= (1.0 - absf(when - q[0]) / 0.16) * (46.0 if q[1] == 0 else 36.0)
			pts.append(Vector2(x, slip.position.y + y))
			x += 2.0
		for q: Array in marks: # a heel's a small round thing. A toe end's a bigger one, and longer
			var at := pen - (t - float(q[0])) * SPEED
			if at < slip.position.x + 26.0: continue
			if o.box != 2: draw_circle(Vector2(at, slip.position.y + 126), 7.0, Color("d8784a"))
			else:
				draw_set_transform(Vector2(at, slip.position.y + 124), 0.0, Vector2(1.0, 0.62) if q[1] == 0 else Vector2(1.5, 0.8))
				draw_circle(Vector2.ZERO, 13.0, Color("d8784a"))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_polyline(pts, Color("7a2a4a"), 3.0, true)
		draw_circle(pts[-1], 7.0, Color("2a1a30"))
		if o.box == 1 and t > FIRST[1]:
			var n := clampi(int(fmod(t - FIRST[1], EVERY[1]) / EVERY[1] * 111.0) + 1, 1, 111)
			if felt.size() > 0: n = 111
			draw_string_outline(Kit.neon, Vector2(mid + 236, 198), str(n), HORIZONTAL_ALIGNMENT_CENTER, 150, 64, 14, Color(0.06, 0.03, 0.12, 0.9))
			draw_string(Kit.neon, Vector2(mid + 236, 198), str(n), HORIZONTAL_ALIGNMENT_CENTER, 150, 64, UI.AMBER)
		var words := said
		if words == "": words = ["In. Out. And something behind it.", "Tup. And now you count.", "It's closer. It comes in two bits."][o.box]
		draw_rect(Rect2(mid - 222, size.y - 136, 444, 84), Color(0.06, 0.03, 0.12, 0.8))
		middle(Vector2(mid, size.y - 102), words, 23, UI.TEXT)
		middle(Vector2(mid, size.y - 68), "%s when you feel it%s" % [Controls.key("use"), ", both times" if o.box == 2 else ""], 22, UI.DIM)
