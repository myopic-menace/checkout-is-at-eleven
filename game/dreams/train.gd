class_name Train
extends Dream
## Room 6. The Night Train. Dotty's never once been awake for her stop.

var _t := 0.0
var _pace := 9.0 # how fast the hills go by
var _hills: Array = []
const LONG := 132.0
const Z := 20.0


func _init() -> void:
	key = "train"
	room = 6
	guest = "Dotty"
	called = "The Night Train"


func steps() -> Array:
	return [
		{"id": "dotty", "goal": "Find Dotty", "sub": "Back carriage. Mind the gap.", "at": "@Dotty", "do": _dotty},
		{"id": "sheep", "goal": "Check the tickets", "sub": "They're sheep. They're supposed to be counted, and nobody's stayed up.", "at": ["sheep1", "sheep2", "sheep3", "sheep4", "sheep5"], "verb": "Tickets, please", "do": _ticket},
		{"id": "lamps", "goal": "Dust the lamps", "sub": "There's a tunnel coming. It's the kind with something in it.", "at": ["lamp0", "lamp1", "lamp2"], "tool": "duster", "start": _dark, "do": _lamp, "no": {"vacuum": "The dark went up the hose. More dark came.", "spray": "It hissed. Lamps don't like that.", "iron": "A warm lamp. Still not a light one."}},
		{"id": "fire", "goal": "See to the engine", "sub": "It runs on feathers, and it's running low.", "at": "firebox", "verb": "Shovel", "do": _fire},
		{"id": "driver", "goal": "Talk to The Driver", "sub": "Somebody very small is driving this.", "at": "@The Eleventh Sheep", "do": _driver},
		{"id": "count", "goal": "Take The Driver to Dotty", "sub": "All the way back down the train.", "at": "@Dotty", "do": _count},
		{"id": "bed", "goal": "Make the bed", "sub": "Bottom bunk, by the window.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(116, 40, "3a2a3a", 0, "7a78b0", 0.5, {"bg": Color("10243a"), "sun": Color("ffb070"), "se": 0.9, "rot": Vector3(-24, 60, 0), "sat": 1.12}, "train", 15.0)
	p.beyond = false
	p.spots = {"in": Vector3(8, 0, 21)}
	p.hole(0, 0, 116, 40)
	var reds := ["a8323a", "2a6a62", "b8782a", "3a4a8a", "8a3a5a"]
	for i in 5:
		p.raise(4 + i * 20, 17, 18, 6, 0.0, Color("7a4030"), 4)
		add("d_carriage", 13 + i * 20.0, Z, 0, {"c": reds[i], "w": 18.0})
		p.block(Vector3(13 + i * 20.0, 0, 16.7), Vector3(18, 4, 0.4))
		if i < 4: p.raise(22 + i * 20, 19, 2, 2, 0.0, Color("8a8a98"), 14)
	p.raise(102, 17, 4, 6, 0.0, Color("4a4450"), 14)
	add("d_loco", 114, 20.0, 0, {}, {"s": 0.95, "y": -1.2, "free": true, "id": "loco", "name": "The engine"})
	node("loco").position.y = -1.2; p.things["loco"].at = Vector3(105.4, 0, 20.4)
	# the back carriage is hers
	for i in 3: add("d_berth", 14.6 + i * 2.8, 18.0, 0, {"c": ["b84a5a", "4a7a9a", "c89a4a"][i]}, {"solid": true})
	who("Dotty", 11.6, 20.6, 60)
	bed(18.6, 21.0, 90, "a890e0", true)
	add("suitcase", 6.0, 18.4, 0, {}, {"id": "trunk", "name": "A trunk", "s": 1.4, "solid": true})
	# a dining car, a lounge, and one that's mostly plants
	for i in 3:
		add("table", 27.4 + i * 5.4, 18.4, 0, {}, {"solid": true}); add("d_dinerchair", 25.9 + i * 5.4, 18.4, 90); add("d_dinerchair", 28.9 + i * 5.4, 18.4, 270)
		add("couch", 48.0 + i * 5.6, 18.0, 0, {"c": ["a83a4a", "c8a04a", "3a7a72"][i]}, {"solid": true})
		add("plant", 66.0 + i * 5.6, 18.0, i * 40, {}, {"s": 1.7, "solid": true})
	add("piano", 56.6, 21.9, 180, {}, {"id": "piano", "name": "A piano", "solid": true})
	for i in 4: add("d_basket", 86.0 + i * 3.8, 18.2, i * 30, {"n": i + 1}, {"solid": true})
	var spot := [[30.2, 20.8, 1, 30], [38.6, 21.6, 2, 60], [51.0, 20.6, 3, 45], [70.0, 21.0, 0, 20], [78.8, 20.4, 2, 70]]
	for i in 5: add("d_sheep", spot[i][0], spot[i][1], spot[i][3], {"n": i + 1, "hat": spot[i][2]}, {"id": "sheep%d" % (i + 1), "name": "Sheep %d" % (i + 1), "free": true, "s": 1.2, "look": "Sheep %d nods. It's been counted." % (i + 1)})
	for i in 3: add("d_glimlamp", [33.6, 60.8, 90.8][i], [22.0, 18.0, 21.8][i], 0, {}, {"id": "lamp%d" % i, "name": "A dusty lamp", "fix": true, "free": true, "s": 1.3, "look": ["It's got a hundred years of dream on it.", "Somebody's written CLEAN ME in the dust, and somebody else has written SHH.", "It's so dusty that the moth's given up, and gone to bed on it."][i]})
	for i in 3: add("d_glimlamp", [33.6, 60.8, 90.8][i], [22.0, 18.0, 21.8][i], 0, {"lit": 1}, {"id": "lit%d" % i, "name": "A lamp", "free": true, "s": 1.3}).visible = false
	add("stove", 102.7, 17.9, 0, {}, {"id": "firebox", "name": "The firebox", "s": 1.3, "solid": true}); p.things["firebox"].reach = 2.4
	being("The Eleventh Sheep", 103.0, 21.2, 45, 1.0)
	sock(99.6, 22.2)
	# and the country it goes through, which is mostly bedding
	_hills = []
	for i in 11: _hills.append([add("d_quilthill", 0, [-7.0, -14.0][i % 2], 0, {"n": i, "w": [22.0, 30.0][i % 2], "h": [11.0, 19.0][i % 2]}, {"y": 9.0 - 14.0}), i * LONG / 11.0, [1.0, 0.7][i % 2]])
	for i in 5: _hills.append([add("d_hugepillow", 0, -21.0, i * 7 - 14, {"roll": i * 5.0 - 10.0}, {"y": 9.0 + 2.0, "s": 1.5}), i * LONG / 5.0, 0.45])
	for i in 14: _hills.append([add("d_quilthill", 0, 39.0 + (i % 3) * 2, 0, {"n": i + 2, "w": 15.0, "h": 6.0}, {"y": 9.0 - 9.0}), i * LONG / 14.0, 1.35])
	for i in 16: _hills.append([add("pine", 0, 5.0 + (i % 3) * 2.4, 0, {"n": i % 3}, {"y": 9.0 - 6.6, "s": 1.6}), i * LONG / 16.0, 1.15])
	for q: Array in _hills: q[0].set_meta("keep", true)
	lines = {"@Dotty": [[["Dotty", "Is it my stop? It's never my stop."]]], "@The Eleventh Sheep": [[["The Eleventh Sheep", "Shh. I'm driving. I think."]]], "loco": ["She's got a brass plate. THE FORTY WINKS."],
		"trunk": ["It's got labels from every town on the line. They've all been stuck on by somebody else, while she was asleep."], "piano": ["It plays the first half of a lullaby. It's never been asked for the second."]}
	fixes = {"@Dotty": {"duster": [["Dotty", "Ooh! Do the back of the mask!"]]}, "@The Eleventh Sheep": {"iron": [["The Eleventh Sheep", "You can't iron wool that's on somebody!"]]}}
	_pace = 9.0


func after(id: String) -> void:
	match id:
		"train_lamps":
			p.glow = 0.5
			if g.place == p: g.stage.relight()
		"train_driver":
			lines["@The Eleventh Sheep"] = [[["The Eleventh Sheep", "After y... No. I'm coming. I'm right behind you."]]]
			if g.place != p: being("The Eleventh Sheep", 10.4, 22.4, 20, 1.0)
		"train_jumped": being("The Eleventh Sheep", 10.4, 21.6, 60, 1.0)
		"train_count":
			_pace = 0.0
			_line_up(26.6, 2.0)
			being("The Eleventh Sheep", 13.4, 22.0, 20, 1.0)
			node("bed").visible = true
	if id.begins_with("train_lamps:"):
		var k := id.right(1)
		if p.things.has("lamp" + k):
			p.remove("lamp" + k)
			node("lit" + k).visible = true


func tick(dt: float) -> void:
	_t += dt
	for q: Array in _hills:
		q[1] = fposmod(q[1] - dt * _pace * q[2], LONG)
		var n: Node3D = q[0]
		n.position.x = q[1] - 8.0
	if G.step_id == "train_count" and g.place == p and g.busy == 0 and g.robot == null: _after_you(dt)
	if _pace > 1.0:
		g.stage.shake = maxf(g.stage.shake, 0.015)
		if fmod(_t, 1.36) < dt: Sound.play("tick", -20.0, 0.5)


var _tail: Array = [] # who's behind you, nearest first
var _been: Array[Vector3] = [] # and where you've been


## The Driver's on your heels, and everybody you go past joins on. They've never been counted all the way before.
func _after_you(dt: float) -> void:
	if _tail.is_empty(): _tail = ["@The Eleventh Sheep"]
	if _been.is_empty() or _been[-1].distance_to(you()) > 0.3: _been.append(you())
	for i in range(5, 0, -1):
		var id := "sheep%d" % i
		if not id in _tail and you().x < at(id).x - 1.5:
			_tail.append(id)
			Sound.play("baa", -14.0, 0.8 + i * 0.09)
	for i in _tail.size():
		var n := node(_tail[i])
		var far := 3.4 + i * 1.7
		var to := n.position * Vector3(1, 0, 1)
		var was := you()
		for k in range(_been.size() - 1, -1, -1):
			far -= was.distance_to(_been[k])
			was = _been[k]
			if far <= 0.0:
				to = was
				break
		_trot(n, to, dt, i)
		p.things[_tail[i]].at = n.position * Vector3(1, 0, 1)


func _trot(n: Node3D, to: Vector3, dt: float, i: int) -> void:
	var d := (to - n.position) * Vector3(1, 0, 1)
	var at_ := n.position * Vector3(1, 0, 1)
	if d.length() > 0.15:
		at_ += d.limit_length(dt * maxf(4.0, d.length() * 3.0))
		n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8.0))
	n.position = at_ + Vector3(0, absf(sin(_t * 9.0 + i)) * 0.22 if d.length() > 0.4 else 0.0, 0)


## In order, along the carriage, looking at the sofa.
func _line_up(x: float, apart: float) -> void:
	for i in 5:
		var id := "sheep%d" % (i + 1)
		var n := node(id)
		var to := Vector3(x + i * apart, 0, 21.9)
		p.things[id].at = to
		if g.place != p or g.robot:
			n.position = to
			continue
		if n.position.x > to.x + 9.0: n.position = Vector3(to.x + 9.0, 0, 20.0)
		n.create_tween().tween_property(n, "rotation:y", deg_to_rad(-90.0), 0.4)
		var from := n.position * Vector3(1, 0, 1)
		n.create_tween().tween_method(func(k: float) -> void: n.position = from.lerp(to, k) + Vector3(0, absf(sin(k * PI * 4.0)) * 0.25, 0), 0.0, 1.0, 1.4)


func _dotty(_id: String) -> void:
	Sound.play("whistle", -4.0)
	g.cam(Vector3(30, 6, 6), 38.0)
	await g.talk(["Room 6's window usually has a parking lot in it. Now it's got hills going by, and somebody's quilted them."])
	g.cam_back()
	await g.talk([["Dotty", "Is that the conductor? I can't see you, dear, I've got my mask on. I've always got my mask on."], ["You", "Where are you going?"], ["Dotty", "Home, I think. I've had the ticket fifty years. But I'm such a good sleeper, you see. I get in, I put my feet up, and I wake at the end of the line."],
		["Dotty", "Every time. Schools. Jobs. A very nice man in Delaware. \"Dotty, you slept right through it!\""], ["Dotty", "So I thought, this time I'll sit up. And then the sheep got on."], ["You", "Sheep?"], ["Dotty", "They need counting. They will not settle until they're counted. And if I count them, dear, I'll go straight off."], ["You", "I'll do the tickets."]])


func _ticket(id: String) -> void:
	Sound.play("baa", -4.0, 0.8 + int(id.right(1)) * 0.09)
	await g.talk({"sheep1": ["Its ticket says ONE.", "It's framed. It'd like you to know it's always first."],
		"sheep2": ["Its ticket says TWO. It's in a straw hat. It's going to a wedding.", ["Sheep 2", "It's one's wedding. It's always about One."]],
		"sheep3": ["This one has jumped the sofa eleven times since you came in.", ["Sheep 3", "It's a fence. Don't tell me it's a sofa. I've trained."]],
		"sheep4": ["It doesn't have a ticket. It's got a note from Three.", "It's found one on the floor, if that's any help. HOUSEKEEPING, ONE WAY. It's been punched. It's not yours."],
		"sheep5": ["Its ticket says FIVE, and then, in small letters, AND THAT'S USUALLY IT.", ["Sheep 5", "They drop off about here, mostly. I've never met Six. I've heard of Six."], ["You", "How many of you are there?"], ["Sheep 5", "There's a story about an eleven."], ["Sheep 5", "But that's just what you tell lambs."]]}[id])


func _dark() -> void:
	if p.glow < 0.2: return
	p.glow = 0.14
	g.stage.relight()
	Sound.play("whistle", -6.0, 0.8)
	Sound.play("whoosh")
	if g.robot == null: g.bark("Who turned the hills off?")


func _lamp(id: String) -> void:
	Sound.play("flutter")
	g.bark(["It sneezes, and lights.", "There's a moth asleep in it. It's got a ticket.", "On. And there was something in the tunnel. It was a tablecloth."][clampi(so_many("train_lamps"), 0, 2)])
	after("train_lamps:" + id)
	await g.wait(0.5)


func _fire(_id: String) -> void:
	await g.talk(["The boiler's full of goose down. It says 0 WINKS and there's a needle, and the needle's lying down."])
	await g.play(Small3.Stoke.new({"head": "Forty winks", "yes": "WHOOMPH."}))
	Sound.play("whistle")
	_pace = 13.0
	g.stage.shake = 0.6
	_geese()
	if g.robot == null: await g.wait(2.4)
	await g.talk(["Feathers come out of the chimney and turn into geese. That's how it's meant to work, probably.", "Somebody up front says thank you. It's a very small voice. \"I couldn't reach the shovel!\""])
	g.cam_back()


## Out of the top they go, and back along the train, in the shape geese do.
func _geese() -> void:
	if g.robot: return
	g.cam(Vector3(111, 4.5, 21), 27.0)
	for i in 17:
		var arm := (i + 1) / 2 * (1 if i % 2 else -1)
		var n := add("d_flygoose", 117.2, 20.0, 270, {}, {"s": 1.5})
		n.set_meta("always", true)
		n.scale = Vector3.ONE * 0.01
		n.position = Vector3(117.2, 4.0, 20.0)
		var up := Vector3(103.0 + absi(arm) * 2.3, 6.4 + (i % 3) * 0.2, 20.6 + arm * 1.4)
		var t := n.create_tween()
		t.tween_interval(0.3 + i * 0.13)
		if i % 4 == 0: t.tween_callback(Sound.play.bind("honk", -12.0, 1.3 + i * 0.03))
		t.tween_property(n, "scale", Vector3.ONE * 1.5, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(n, "position", up, 1.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.tween_interval((16 - i) * 0.13)
		t.tween_property(n, "position", up + Vector3(-70, 12, -14), 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(n.queue_free)
		var flap := n.create_tween().set_loops(24)
		flap.tween_property(n, "rotation:z", 0.22, 0.18)
		flap.tween_property(n, "rotation:z", -0.22, 0.18)


func _driver(_id: String) -> void:
	await g.talk([["The Eleventh Sheep", "Are you a passenger? Passengers aren't allowed up here. I don't know. Nobody's ever come."], "It's got a hat on that says DRIVER. The hat's upside down. The ticket around its neck says ELEVEN.", ["You", "You're Eleven."],
		["The Eleventh Sheep", "You've heard of me?"], ["The Eleventh Sheep", "I wait, you know. Every night. I get up on the fence and I do my stretches. One, two, three, and by six or seven they're always snoring."], ["The Eleventh Sheep", "I've never jumped. Not once. So I came and drove the train. It's the last job before you get to the end."]])
	var i := await g.ask("You", "(It's straightening its ticket. It's a very small ticket.)", ["\"What's your jump like?\"", "\"What do you do up there?\"", "\"Everybody wonders about you.\""])
	G.flags["said_train"] = i
	if i == 0: g.stage.shake = 0.6
	await g.talk([["It does you a little one, on the spot. The whole train does it too."], [["The Eleventh Sheep", "I say, \"After you.\" I've gotten very good at \"After you.\""]], [["The Eleventh Sheep", "What do they wonder?"], ["You", "If you're real."], ["The Eleventh Sheep", "...So do I, some nights."]]][i])
	await g.talk([["You", "Do you know which stop is Dotty's?"], ["The Eleventh Sheep", "Oh yes. It's the one just after me."], ["You", "...Come on. Bring your hat."]])


## It's catching. Count each of them as it goes over, and you'll keep your eyes open. Nearly.
class Nod extends Mini:
	const SAID := ["\"One.\"", "\"Two. In the hat, very smart.\"", "\"Three. Oh, well jumped.\"", "\"Four...\"", "\"...five...\"", "\"...mmm...\"", "\"...sixsev...\""]
	var n := 0
	var k := -0.15 # how far over it is
	var lid := 0.12 # and how far down they are
	var _show := 0.12
	var gone := 0.0 # you've dropped off
	var got := 0
	var _hit := 0.0
	var _was := "" # what she said about the last one

	func _input(e: InputEvent) -> void:
		if ended or gone > 0.0 or t < 0.3 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if _hit <= 0.0 and absf(k - 0.5) < Settings.by(0.23, 0.17):
			_hit = 0.5
			got += 1
			lid = maxf(0.0, lid - 0.3)
			Sound.play("baa", -6.0, 0.9 + n * 0.05)
		elif _hit <= 0.0 and (k < 0.5 or k > 0.5 + Settings.by(0.23, 0.17) + 0.08): # that was only you, nodding. A bit late is only late
			lid = minf(0.9, lid + 0.08)
			Sound.play("pop", -14.0, 0.6)

	func auto() -> void: end(1.0)

	func step(dt: float) -> void:
		_show = lerpf(_show, lid if gone <= 0.0 else 1.0, minf(1.0, dt * 6.0))
		_hit -= dt
		if ended: return
		if gone > 0.0:
			gone -= dt
			if gone <= 0.0:
				lid = 0.35
				Sound.play("bonk", -10.0, 1.4)
			return
		lid = minf(1.0, lid + dt * Settings.by(0.1, 0.13))
		k += dt / 1.55
		if lid >= 1.0:
			gone = 2.0
			Sound.play("sleep", -4.0)
		if k > 0.55: _was = SAID[n]
		if k < 1.15: return
		n += 1
		k = -0.15
		if n == SAID.size():
			n -= 1
			end(got / float(SAID.size()), 0.4)

	func _draw() -> void:
		var mid := Vector2(size.x / 2, size.y * 0.5)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.1, 0.55))
		draw_set_transform(Vector2(mid.x, mid.y), 0.0, Vector2(1.7, 1.7)) # all of it from the middle, and big
		var x := (k - 0.5) * 560.0
		var y := 40.0 - maxf(0.0, sin(clampf((k - 0.15) / 0.7, 0.0, 1.0) * PI)) * (165.0 if n == 2 else 120.0) # the third can really jump
		var on := absf(k - 0.5) < Settings.by(0.23, 0.17)
		draw_rect(Rect2(-74, 4, 148, 50), Color("c24a4a")) # it's a fence. Don't tell it that it's a sofa
		draw_rect(Rect2(-74, 46, 148, 30), Color("a83a3a"))
		draw_rect(Rect2(-1, 46, 2, 30), Color("7a2028"))
		for i: int in [-1, 1]:
			draw_rect(Rect2(i * 86 - 15, 26, 30, 54), Color("8a2a30"))
			draw_circle(Vector2(i * 86, 26), 15.0, Color("b04040"))
			draw_rect(Rect2(i * 80 - 4, 80, 8, 9), Color("5a3420"))
		var lean := (k - 0.5) * 0.9
		draw_set_transform(mid + Vector2(x, y) * 1.7, lean, Vector2(1.7, 1.7))
		for i in 4: draw_rect(Rect2(-34 + i * 20, 22, 8, 26), Color("2a2430"))
		for i in 9: draw_circle(Vector2(cos(i * 0.7) * 34, sin(i * 0.7) * 17), 22.0, Color("f4eee0"))
		draw_circle(Vector2(50, -10), 17.0, Color("2a2430"))
		draw_circle(Vector2(56, -14), 4.0, Color.WHITE)
		draw_circle(Vector2(57, -14), 2.0, Color("2a2430"))
		if n == 1: # very smart
			draw_rect(Rect2(32, -30, 36, 5), Color("d8a040"))
			draw_rect(Rect2(39, -52, 22, 23), Color("d8a040"))
			draw_rect(Rect2(39, -36, 22, 5), Color("a83a3a"))
		draw_set_transform(Vector2.ZERO)
		var over := mid + Vector2(x, y - 50.0) * 1.7
		if on and _hit <= 0.0 and gone <= 0.0: middle(over, Controls.key("use"), 30, UI.AMBER)
		if _hit > 0.0: middle(over, str(n + 1), 60, UI.PINK, Kit.neon)
		var down := _show * size.y * 0.52
		var far := size.x * 0.5
		for up: float in [-1.0, 1.0]: # a pair of lids, with you behind them
			var edge := PackedVector2Array()
			for i in 25:
				var q := i / 24.0
				edge.append(Vector2(q * size.x, mid.y + up * (size.y * 0.5 - down * lerpf(1.0 - 0.6 * sin(q * PI), 1.0, _show * _show))))
			var l := edge.duplicate()
			l.append(Vector2(size.x, mid.y + up * (size.y * 0.5 + 4.0)))
			l.append(Vector2(0, mid.y + up * (size.y * 0.5 + 4.0)))
			if down > 2.0: draw_colored_polygon(l, Color("140c1c"))
			if down > 2.0: draw_polyline(edge, Color("3a2438"), 5.0)
		var words := "...and there's nothing to count, and it's lovely..." if gone > 0.7 else "Somebody puts a hoof on your knee." if gone > 0.0 else _was
		middle(Vector2(far, size.y - 112), words, 30, UI.TEXT)
		middle(Vector2(far, size.y - 66), "Don't nod off. Count them as they go over: %s" % Controls.key("use"), 21, UI.TEAL)


func _count(_id: String) -> void:
	Sound.play("baa", -2.0, 1.4)
	await g.talk([["Dotty", "Who's this? This one's got a hat on. I can feel a hat."], ["You", "Dotty, take your mask off, and count."], ["Dotty", "I'll go straight off, dear."], ["You", "Go on. I'll sit here."], _line_up.bind(15.4, 1.5), "She pushes the mask up. She's got very blue eyes. The sheep line up along the hallway, and nobody pushes.",
		"You sit where you can see. It's only sheep. It's only sheep, going over a sofa, one after another, and it's so warm in here."])
	if g.robot == null: await g.play(Nod.new({}))
	else: await g.talk([["Dotty", "One. Two. In the hat, very smart. Three. Oh, well jumped."], ["Dotty", "Four... five... mmm... sixsev..."]])
	await g.talk([["The Eleventh Sheep", "(very quietly) It's fine. It's fine, I'm used to it."], ["Dotty", "...No. No. Eight! Nine! Ten!"], ["Dotty", "And who are you, you beautiful creature?"], ["The Eleventh Sheep", "ELEVEN!!!"]])
	await _jump()
	Sound.play("win")
	_pace = 5.0
	await g.wait(0.5)
	Sound.play("whistle", -4.0, 0.9)
	var t := g.create_tween()
	t.tween_property(self, "_pace", 0.0, 1.4 if g.robot == null else 0.01)
	g.stage.shake = 0.6
	await g.talk(["That's how somebody jumps who's been practicing since the beginning of time.", "And the train slows down, and sighs, and stops.", ["Dotty", "Which stop is it? Don't tell me. I'm going to look."], "There's a platform, a bench and a lamp. The sign says HERE.", ["Dotty", "Well, I've been asleep right through it. For fifty years."], ["Dotty", "Would you make up the bunk, dear? I won't be needing it. But that lamb's been on since the dawn of time."]])


## The one everybody's been waiting for, the sheep most of all. The hat hasn't been told.
func _jump() -> void:
	if p.things.has("@The Eleventh Sheep"): p.remove("@The Eleventh Sheep") # it's gone around to the far side, for a run at it
	if g.robot: return
	var sofa := Vector3(7.4, 0, 21.4)
	var lands := Vector3(10.3, 0, 21.4)
	if minf(you().distance_to(sofa), you().distance_to(lands)) < 4.0: await g.walk(g.you, Vector3(13.4, 0, 20.2), 5.0)
	if g.cart.position.distance_to(lands) < 4.0 or g.cart.position.distance_to(sofa) < 4.0: g.cart.position = Vector3(14.6, 0, 19.7)
	var fence := add("couch", sofa.x, sofa.z, 90, {"c": "a83a4a"})
	fence.scale = Vector3.ONE * 0.01
	grow(fence, 1.5, 0.4)
	var n := add("d_sheep", 4.7, sofa.z, 90, {"n": 11, "hat": 0}, {"s": 1.25})
	var hat := add("d_driverhat", 4.7, sofa.z, 90, {}, {"s": 1.25})
	for q: Node3D in [fence, n, hat]: q.set_meta("always", true)
	var head := Vector3(0.52, 1.7, 0) # from its feet to its hat
	hat.position = n.position + head
	g.cam(Vector3(8.4, 0.6, 21.4), 9.5)
	await g.wait(0.8)
	for i in 2: # you'd want to be sure, too
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3(1.4, 1.0, 1.4), 0.16)
		t.tween_property(n, "scale", Vector3.ONE * 1.25, 0.16)
		var h := hat.create_tween()
		h.tween_property(hat, "position:y", head.y - 0.32, 0.16)
		h.tween_property(hat, "position:y", head.y, 0.16)
		await t.finished
		await g.wait(0.15)
	Sound.play("boing", -4.0, 0.8)
	var from := n.position
	var fly := n.create_tween()
	fly.tween_method(func(k: float) -> void:
		n.position = from + Vector3(5.6 * k, sin(k * PI) * 3.6, 0)
		n.rotation.x = -sin(k * TAU) * 0.4 # nose up, and then nose down
		if k < 0.5:
			hat.position = n.position + head.rotated(Vector3.BACK, -n.rotation.x)
			hat.rotation.x = n.rotation.x, 0.0, 1.0, 1.7)
	await g.wait(0.85)
	Sound.play("chime", -6.0, 1.3)
	var up := hat.create_tween() # it stops at the top, for a look
	up.tween_property(hat, "rotation:x", 0.0, 0.2)
	up.parallel().tween_property(hat, "position:y", hat.position.y + 0.7, 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	up.parallel().tween_property(hat, "position:x", from.x + 5.6 + head.x, 1.1)
	up.tween_interval(0.35)
	await fly.finished
	Sound.play("land", -4.0)
	g.stage.shake = 0.3
	await up.finished
	var down := hat.create_tween()
	down.tween_property(hat, "position:y", head.y, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await down.finished
	Sound.play("pop", -4.0, 0.8)
	Sound.play("baa", -4.0, 1.2)
	await g.wait(0.9)
	hat.queue_free()
	n.queue_free()
	var off := fence.create_tween()
	off.tween_property(fence, "scale", Vector3.ONE * 0.01, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	off.tween_callback(fence.queue_free)
	await g.wait(0.45)
	after("train_jumped")
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
