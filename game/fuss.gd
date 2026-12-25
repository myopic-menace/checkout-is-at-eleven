class_name Fuss
extends Control
## What flies about over a small game: bits, a word or two going up, a shake when it goes wrong, and the fuss at the end when it's gone well.
## A game says where with puff() and cry(). What's gone right and wrong it knows by the sound of it, so there's nothing a new one has to do.
## Nothing in here is needed to play, and the robot never sees it.

const MOST := 90 # bits at once
const PERFECT := ["Somebody ought to have seen that.", "Not a wrinkle in it.", "You could do this for a living. You do.", "They'll bring that up at breakfast.", "You can blink now.", "Take a bow. Mind the cart.",
	"That's one for the refrigerator door.", "There's applause, from somewhere.", "Even the lamp's impressed.", "Spotless.", "You'd tip yourself for that.", "That's never been done before. Probably."]
const WELL := ["That'll do nicely.", "Mostly on purpose.", "Good enough to sleep on.", "It's all in the wrists.", "Tidy.", "You've got a knack. It's a small one.", "Nobody's more surprised than you.", "That's how it's done, more or less.",
	"Your apron's proud of you.", "It counts. You checked.", "Better than Tuesday's.", "Nicely folded, that."]
const AGAIN := [["That was the practice one", "Everybody gets a practice one."], ["You had something in your eye", "It was a feather. It's gone."], ["Somebody moved it", "They've put it back."], ["It'll come out in the wash", "Most things do."], ["Nobody was looking", "They've all found something on the ceiling."],
	["You were being modest", "It's very becoming."], ["It got away from you", "It hasn't gone far."], ["That's one way to do it", "There are others."]]

var bits: Array = [] # [where, how fast, color, how long it's got, what it is, how it's turned, how fast it turns]
var cries: Array = [] # [where, words, color, how long it's been up]
var shake := 0.0
var glow := 0.0 # round the edge of the page
var fine := true # and what for
var joy := 0.0 # for anybody watching, to go by
var gasp := 0.0
var said := "" # along the bottom, at the end
var said_t := 0.0
var _good := 0 # how many of each there'd been
var _bad := 0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_good = Sound.nice
	_bad = Sound.nasty


## Bits, flying out of somewhere. `what`: "dot", "star", "feather", "paper" or "suds".
func pop(at: Vector2, c: Color, n := 10, what := "dot", fast := 260.0) -> void:
	for i in mini(n, MOST - bits.size()):
		var v := Vector2.from_angle(randf() * TAU) * fast * randf_range(0.35, 1.0)
		bits.append([at, v + Vector2(0, -fast * 0.45), c.lerp(Color.WHITE, randf() * 0.4), randf_range(0.6, 1.1), what, randf() * TAU, randf_range(-7.0, 7.0)])


func up(at: Vector2, words: String, c: Color) -> void:
	for q: Array in cries: if absf(q[0].x - at.x) < 130.0 and absf(q[0].y - 46.0 * minf(q[3], 0.9) - at.y) < 28.0: q[0].y -= 28.0 # out of the way of the new one
	cries.append([at, words, c, 0.0, 0.6 + 0.04 * words.length()]) # as long as it takes to read


## It's over, and it went well.
func done(score: float, what: String, c: Color, ribbon: bool) -> void:
	var all := score >= 0.995
	if ribbon: said = Fresh.of(PERFECT if all else WELL)
	joy = 1.6
	var m: Mini = get_parent()
	for i in (3 if all else 2): pop(m.area.position + Vector2(m.area.size.x * [0.14, 0.86, 0.5][i], 70), c, 16, what, 330.0)


## Would they like another go at it? It's only asked once, and the better one counts.
static func again(g: Game) -> bool:
	var l: Array = Fresh.of(AGAIN)
	var yes := [false]
	var it: Array[Mini] = [null] # in a list, or the rows would only ever know it from before it was there
	var close := func(go: bool) -> void:
		yes[0] = go
		it[0].end()
	var m := Mini.Menu.new({"head": l[0], "sub": l[1], "shade": 0.8, "at": 1, "back": close.bind(false), "rows": [["Another try", close.bind(true)], ["That'll do", close.bind(false)]]})
	it[0] = m
	m.hold_on(0.35) # or they're still pressing something
	g.ui.over.add_child(m)
	await m.over
	m.queue_free()
	return yes[0]


func _process(dt: float) -> void:
	var m: Mini = get_parent()
	if Sound.nice != _good:
		glow = 1.0
		fine = true
		joy = maxf(joy, 1.0)
	if Sound.nasty != _bad:
		glow = 1.0
		fine = false
		gasp = 1.0
		if Settings.wobble: shake = 5.0
	_good = Sound.nice
	_bad = Sound.nasty
	if shake > 0.0: # a hair bigger while it does it, so there's nothing to see round the edges
		shake = maxf(0.0, shake - dt * 24.0)
		m.pivot_offset = m.size / 2
		m.scale = Vector2.ONE * (1.0 + shake * 3.0 / m.size.y)
		m.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	glow = maxf(0.0, glow - dt * 3.0)
	joy = maxf(0.0, joy - dt)
	gasp = maxf(0.0, gasp - dt * 1.3)
	if said != "": said_t += dt
	for b: Array in bits:
		var light: bool = b[4] in ["feather", "suds"]
		b[1].y += (150.0 if light else 560.0) * dt
		b[1] *= exp(-dt * (2.6 if light else 0.9))
		b[0] += b[1] * dt
		b[3] -= dt * (0.55 if light else 0.8)
		b[5] += b[6] * dt
	bits = bits.filter(func(b: Array) -> bool: return b[3] > 0.0)
	for q: Array in cries: q[3] += dt
	cries = cries.filter(func(q: Array) -> bool: return q[3] < q[4])
	queue_redraw()


func _draw() -> void:
	var m: Mini = get_parent()
	if m._soon > 0.0: return
	if glow > 0.0 and m.framed: draw_rect(m.area.grow(1), Color(UI.TEAL if fine else UI.PINK, glow * 0.8), false, 3.0)
	for b: Array in bits:
		var a := clampf(b[3] * 3.0, 0.0, 1.0)
		var c := Color(b[2], a)
		draw_set_transform(b[0], b[5])
		match b[4]:
			"star":
				for i in 5: draw_line(Vector2.ZERO, Vector2.from_angle(i * TAU / 5.0) * 7.0, c, 3.5)
			"feather":
				draw_arc(Vector2(0, 8), 10, -2.6, -0.5, 7, c, 5.0)
				draw_line(Vector2(-10, 4), Vector2(-14, 8), c, 1.5)
			"paper": draw_rect(Rect2(-5, -3, 10, 6), c)
			"suds":
				draw_circle(Vector2.ZERO, 7.0, Color(c, a * 0.25))
				draw_arc(Vector2.ZERO, 7.0, 0, TAU, 14, c, 1.5)
			_: draw_circle(Vector2.ZERO, 2.0 + b[3] * 3.0, c)
	draw_set_transform(Vector2.ZERO)
	for q: Array in cries:
		var w := Kit.bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var a := clampf((q[4] - q[3]) * 3.5, 0.0, 1.0)
		var at := Vector2(clampf(q[0].x - w / 2, m.area.position.x + 14, maxf(m.area.position.x + 14, m.area.end.x - w - 14)), q[0].y - 46.0 * minf(q[3], 0.9))
		draw_rect(Rect2(at + Vector2(-9, -24), Vector2(w + 18, 33)), Color(0.06, 0.03, 0.1, 0.85 * a))
		draw_string(Kit.bold, at, q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(q[2], a))
	if said_t > 0.0: # over the line at the bottom, which has nothing more to say
		var k := 1.0 - pow(1.0 - minf(said_t / 0.22, 1.0), 3.0)
		var r := Rect2(m.area.get_center().x - (m.area.size.x / 2 - 2) * k, m.area.end.y - 42, (m.area.size.x - 4) * k, 40)
		draw_rect(r, UI.AMBER)
		if k > 0.95: draw_string(Kit.bold, Vector2(r.position.x, r.end.y - 12), said, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 25, Color("3a1c30"))


# ================================================================ whoever's watching

## Whoever's in the front rows, from behind: `kind` is "guests", "cactus" or "lamps". They sway, they jump about when it goes well, and they duck
## when it doesn't. `keen` is how taken they are with it, from 0 to 1, and it's lamps that show it most.
static func crowd(m: Mini, r: Rect2, kind: String, n: int, keen := 0.0) -> void:
	var glad: float = minf(1.0, m.fuss.joy) if m.fuss else 0.0
	var oh: float = m.fuss.gasp if m.fuss else 0.0
	for i in n:
		var x := r.position.x + (i + 0.5) * r.size.x / n + sin(i * 5.1) * 5.0
		var hop := absf(sin(m.t * 11.0 + i * 1.7)) * 13.0 * glad - oh * 12.0
		var at := Vector2(x + sin(m.t * 1.1 + i) * 2.0, r.end.y - r.size.y * (0.56 + 0.1 * sin(i * 2.3)) - hop)
		match kind:
			"cactus":
				var c := Color("2c5a44").lightened(0.07 * (i % 3))
				var w := 11.0 + i % 3 * 2.0
				m.draw_line(Vector2(at.x, r.end.y), at, c, w * 2)
				m.draw_circle(at, w, c)
				for q: float in [-1.0, 1.0]: # arms up, when there's something to be pleased about
					var out := at + Vector2(q * (w + 11.0), 21.0 + q * (i % 2) * 6.0)
					m.draw_polyline(PackedVector2Array([Vector2(at.x, out.y), out, out + Vector2(q * 2.0, -8.0 - glad * 15.0)]), c, 8.0, true)
					m.draw_circle(out + Vector2(q * 2.0, -8.0 - glad * 15.0), 4.0, c)
				for k in 3: m.draw_line(at + Vector2(-3, 7 + k * 11), at + Vector2(3, 5 + k * 11), Color("8ac0a0", 0.55), 2)
				if i % 4 == 1: m.draw_circle(at + Vector2(4, -w), 5, Color("ff8ab0"))
			"lamps":
				var on := clampf(0.2 + keen * 0.8 + glad * 0.3 - oh * 0.5, 0.1, 1.0)
				var c: Color = Color("6a4a3a").lerp([Color("ffe0a0"), Color("ffc890"), Color("ffe8c8")][i % 3], on)
				m.draw_line(Vector2(at.x, r.end.y), at, Color("3a2430"), 5)
				m.draw_circle(at + Vector2(0, -8), 34, Color(1.0, 0.86, 0.6, 0.1 * on))
				m.draw_colored_polygon(PackedVector2Array([at + Vector2(-19, 6), at + Vector2(19, 6), at + Vector2(11, -20), at + Vector2(-11, -20)]), c)
				m.draw_line(at + Vector2(-19, 5), at + Vector2(19, 5), c.darkened(0.3), 3)
			_:
				var hair := Color(["c0bab4", "3a2a2c", "5a3a28", "c87838", "2a1e26", "e0d4c4", "7a4a3a"][(i * 3) % 7]).darkened(0.25)
				var back := PackedVector2Array()
				for k in 11: back.append(Vector2(at.x, r.end.y) + Vector2.from_angle(PI + PI * k / 10.0) * Vector2(27.0, 24.0))
				m.draw_colored_polygon(back, Color(["5a3a6a", "3a5a6a", "6a3a4a", "4a5a3a"][i % 4]).darkened(0.2))
				m.draw_circle(at, 15, hair)
				match i % 4:
					0: m.draw_circle(at + Vector2(0, -15), 8, hair)
					1: for q: float in [-1.0, 1.0]: m.draw_circle(at + Vector2(q * 13, 4), 6, hair)
					2:
						m.draw_rect(Rect2(at + Vector2(-20, -11), Vector2(40, 4)), hair.darkened(0.5))
						m.draw_rect(Rect2(at + Vector2(-11, -30), Vector2(22, 20)), hair.darkened(0.5))
