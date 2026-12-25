class_name Orbit
extends Dream
## Room 7. Bev's diner has gone up in the world. It's gone right past the world.

var _t := 0.0
var _egg: Node3D
var _rocks: Array = []
## Bits of diner, going round: x, z, how wide.
const PODS := [[80.0, 54.0, 9.0], [58.0, 50.0, 7.0], [38.0, 56.0, 7.0], [22.0, 42.0, 7.0], [34.0, 24.0, 7.0], [60.0, 24.0, 11.0]]
const WHO := ["The Comet", "The Satellite", "The Small Moon", "Somebody From Further Out"]


## What they say to somebody else's breakfast.
const WRONG := {0: {1: ["The Comet", "Ooh! No! It'd be all down my TAIL!"], 2: ["The Comet", "I can't carry that! I don't have HANDS! I've got a TAIL!"]}, 1: {0: ["The Satellite", "Beep. (It's a no. It's a very brave no.)"], 2: ["The Satellite", "...Beep? (It's never been offered a doughnut. It's going to think about it for years.)"]},
	2: {0: ["The Small Moon", "But it's in a BOX. A box is ALL corners!"], 1: ["The Small Moon", "It WAS round. What have you done to it?"]}, 3: {0: ["Somebody From Further Out", "It is a very nice box. It is not what she is having."], 1: ["Somebody From Further Out", "I have had eggs. I was there for the first one."], 2: ["Somebody From Further Out", "I have come nine hundred years for this. It is not a doughnut."]}}


## Two stacks of pancakes, round the back of an egg. It pulls at whatever goes by: that's how you get round a corner.
class Sling extends Mini:
	const PULL := 5.2e6
	var turn := -0.2 # straight at the egg: that's the first thing anybody finds out
	var k := 0.5
	var landed := 0
	var goes := 0
	var fly: Variant = null # where it is, when it's in the air
	var _v := Vector2.ZERO
	var _air := 0.0
	var _far := 0.0 # where the table's got to
	var _says := ""
	var _when := 0.0
	var _splats: Array = []

	func _mid() -> Vector2: return area.position + Vector2(450, 262)
	func _pan() -> Vector2: return area.position + Vector2(92, 330)
	func _seat() -> Vector2: return _mid() + Vector2(cos(_far), sin(_far) * 0.72) * 262.0
	func _aim() -> Vector2: return Vector2.from_angle(turn) * (170.0 + k * 230.0)

	func _pull(at: Vector2) -> Vector2:
		var d := _mid() - at
		return d.normalized() * PULL / maxf(d.length_squared(), 3600.0)

	func _input(e: InputEvent) -> void:
		if ended or fly != null: return
		if e is InputEventMouseMotion:
			k = clampf(k + e.relative.x * 0.002, 0.0, 1.0)
			turn = clampf(turn + e.relative.y * 0.004, -1.5, 1.2)
			return
		if t < 0.2 or not pressed(e): return
		get_viewport().set_input_as_handled()
		fly = _pan()
		_v = _aim()
		_air = 0.0
		goes += 1
		Sound.play("whoosh", -6.0, 1.3)

	func step(dt: float) -> void:
		if ended: return
		if landed > 0: _far = sin(t * 0.5) * 0.5 * Settings.by(0.6, 1.0)
		if fly == null:
			var s := Controls.stick()
			k = clampf(k + s.x * dt * 0.5, 0.0, 1.0)
			turn = clampf(turn + s.y * dt * 0.9, -1.5, 1.2)
			return
		_air += dt
		for i in 4:
			_v += _pull(fly) * dt / 4.0
			fly += _v * dt / 4.0
			if fly.distance_to(_seat()) < Settings.by(46.0, 36.0):
				landed += 1
				Sound.play("chime", -4.0, 1.0 + landed * 0.1)
				_say(["One for them.", "And one for whoever it is they're waiting for."][mini(landed - 1, 1)])
				fly = null
				if landed >= 2: end(clampf(1.2 - goes * 0.1, 0.4, 1.0), 1.6)
				return
			if fly.distance_to(_mid()) < 88.0:
				_splats.append((fly - _mid()) as Vector2)
				_miss(["Eggs and pancakes. It's a classic.", "Splat. It slides down the yolk side.", "That's a side order, now."])
				return
			if _air > 9.0 or not area.grow(-6).has_point(fly):
				_miss(["Off it goes. Somebody's going to be very pleased, in about a thousand years.", "That one's a comet, now.", "\"ORDER UP,\" says Bev. She means it literally."])
				return

	func _miss(l: Array) -> void:
		Sound.play("pop", -4.0, 0.8)
		_say(l[goes % l.size()])
		fly = null

	func _say(s: String) -> void:
		_says = s
		_when = t

	func _cake(at: Vector2, r: float, spin: float) -> void:
		draw_set_transform(at, spin, Vector2(1.0, 0.45))
		draw_circle(Vector2(0, r * 0.45), r, Color("a8642c"))
		draw_circle(Vector2.ZERO, r, Color("eab060"))
		draw_circle(Vector2(0, -2), r * 0.3, Color("fff0a8"))
		draw_set_transform(Vector2.ZERO)

	func _draw() -> void:
		if area.size.x < 1.0: return # it hasn't been laid out yet
		frame("Table two", "How hard, and which way: %s.  Throw it: %s" % [Controls.key("move"), Controls.key("use")])
		for i in 60: draw_circle(area.position + Vector2(fmod(i * 137.3, 868.0) + 6.0, fmod(i * 71.9, 440.0) + 62.0), 1.0 + i % 2, Color(1, 1, 1, 0.12 + 0.1 * (i % 3)))
		var c := _mid()
		for i in 3: draw_arc(c, 130.0 + i * 44.0, 0, TAU, 60, Color(1, 1, 1, 0.05), 2.0, true)
		draw_circle(c, 88.0, Color("e8dcc8"))
		draw_circle(c + Vector2(-6, -6), 80.0, Color("fff8ec"))
		draw_circle(c + Vector2(10, 6), 38.0, Color("f0942c"))
		draw_circle(c + Vector2(6, 2), 33.0, Color("ffb93c"))
		draw_circle(c + Vector2(-6, -10), 8.0, Color("ffe6a0"))
		for q: Vector2 in _splats: _cake(c + q * 0.94, 17.0, q.angle() + PI / 2)
		# the table, and who's at it
		var s := _seat()
		draw_circle(s + Vector2(-30, -8), 25.0, Color("5a5088"))
		draw_circle(s + Vector2(-16, -14), 17.0, Color("7a70b0"))
		draw_arc(s + Vector2(-14, -12), 5.0, 0.2, PI - 0.2, 8, Color("1a1022"), 2.0, true)
		draw_rect(Rect2(s + Vector2(24, 2), Vector2(16, 20)), Color("c84a4a"))
		draw_circle(s + Vector2(32, -1), 9.0, Color("8a5a3a")) # a coat, on a stool
		draw_rect(Rect2(s + Vector2(-32, 2), Vector2(56, 7)), Color("e8e0d0"))
		draw_rect(Rect2(s + Vector2(-7, 9), Vector2(6, 20)), Color("9a98a8"))
		for i in landed: _cake(s + Vector2(-8 + i * 20, -3), 11.0, 0.0)
		if fmod(t, 2.4) < 1.6: text(s + Vector2(-6, -34), "z", 20, Color("b8b0ff"))
		draw_arc(s, 44.0 + sin(t * 3.0) * 3.0, 0, TAU, 40, Color(UI.TEAL, 0.5), 2.0, true)
		# you, and the pan
		var a := _pan()
		draw_line(a + Vector2(-44, 20), a + Vector2(-6, 6), Color("3a3440"), 9.0, true)
		draw_set_transform(a + Vector2(0, 6), 0.0, Vector2(1.0, 0.4))
		draw_circle(Vector2.ZERO, 32.0, Color("3a3440"))
		draw_set_transform(Vector2.ZERO)
		if fly == null and landed < 2:
			_cake(a, 21.0, 0.0)
			var at := a
			var v := _aim()
			var far := Settings.by(150.0, 78.0) + maxf(0.0, goes - landed - 2) * 26.0 # after a few goes, you've got your eye in
			for i in int(far):
				for j in 2:
					v += _pull(at) / 120.0
					at += v / 120.0
				if at.distance_to(c) < 88.0 or not area.grow(-6).has_point(at): break
				if i % 5 == 4: draw_circle(at, 4.0 - i / far * 2.0, Color(1, 1, 1, 0.85 - 0.5 * i / far))
				if at.distance_to(s) < 36.0: break
			draw_line(a + Vector2.from_angle(turn) * 40.0, a + Vector2.from_angle(turn) * (52.0 + k * 40.0), UI.PINK, 5.0, true)
		elif fly != null: _cake(fly, 19.0, _air * 7.0)
		if t - _when < 3.0 and _says != "": middle(Vector2(area.get_center().x, area.position.y + 84), _says, 22, UI.TEXT)


func _init() -> void:
	key = "orbit"
	room = 7
	guest = "Bev"
	called = "Breakfast, in Orbit"


func steps() -> Array:
	return [
		{"id": "bev", "goal": "Find Bev", "sub": "It's a long way up. Mind the gap.", "at": "@Bev", "do": _bev},
		{"id": "orders", "goal": "Take the orders", "sub": "The regulars. They've come a long way.", "at": ["@The Comet", "@The Satellite", "@The Small Moon", "@Somebody From Further Out"], "verb": "What'll it be?", "do": _order},
		{"id": "coffee", "goal": "Get the coffee back in the pot", "sub": "It's got loose. It's going about in blobs.", "at": ["blob0", "blob1", "blob2"], "tool": "vacuum", "do": _blob, "no": {"spray": "Now it's lemon coffee. Nobody ordered that. Nobody's EVER ordered that.", "duster": "It goes around it.", "iron": "It hisses. It's toast-flavored."}},
		{"id": "plates", "goal": "Pick up the plates", "sub": "There are nine of them. You've got an arm.", "at": "pass", "verb": "All of them", "do": _plates},
		{"id": "serve", "goal": "Give them their breakfasts", "sub": "It's on your pad: one to GO, one BEEP, one with NO CORNERS, and one you couldn't spell.", "at": ["@The Comet", "@The Satellite", "@The Small Moon", "@Somebody From Further Out"], "verb": "Breakfast", "do": _serve},
		{"id": "table", "goal": "See about table two", "sub": "Bev says it's been waiting since the ice age.", "at": "@Bev", "do": _table},
		{"id": "sit", "goal": "Get Bev to sit down", "sub": "There's an empty stool. There's always been an empty stool.", "at": "@Bev", "do": _sit},
		{"id": "bed", "goal": "Make the bed", "sub": "Booth eleven. It folds out.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 68, "0a1024", 0, "8a90d0", 0.5, {"bg": Color("060a1c"), "sun": Color("ffc080"), "se": 0.85, "rot": Vector3(-34, 58, 0), "sat": 1.16}, "orbit", 17.0)
	p.beyond = false
	p.low = -0.9
	p.hole(0, 0, p.w, p.d)
	p.spots = {"in": Vector3(83, 0, 57)}
	for i in PODS.size():
		var q: Array = PODS[i]
		for j in range(floori(q[1] - q[2]), ceili(q[1] + q[2])):
			for k in range(floori(q[0] - q[2]), ceili(q[0] + q[2])):
				if Vector2(k + 0.5 - q[0], j + 0.5 - q[1]).length() < q[2] - 0.3: p.raise(k, j, 1, 1, 0.0, Color("e8e0d0") if (k + j) % 2 else Color("c84a4a"), 14)
		add("d_podfloor", q[0], q[1], 0, {"r": q[2] - 0.1}).position.y = -0.06
	for i in 5:
		_pad(i, i + 1, "pad%d" % i)
		_pad(i + 1, i, "back%d" % i)
	# the counter, and what's behind it
	for i in 9: add("counter", 56.0 + i, 20.4, 0, {}, {"solid": true})
	add("stove", 56.0, 16.6, 0, {}, {"solid": true}); add("icebox", 65.0, 17.0, 0, {}, {"solid": true}); add("jukebox", 68.4, 21.0, 300, {}, {"id": "juke", "name": "The jukebox", "solid": true, "look": "It's playing button eleven. Up here you can hear the end."})
	for i in 5: add("d_stool0", 56.0 + i * 2.0, 22.4, 0, {}, {"solid": true})
	add("d_plate0", 59.0, 20.4, 0, {"n": 1}, {"id": "pass", "name": "The plates", "y": 1.1}); p.things["pass"].at = Vector3(59, 0, 21.4); p.things["pass"].reach = 2.2
	who("Bev", 62.0, 18.6, 10)
	p.things["@Bev"].reach = 3.2
	for i in 4:
		var q: Array = PODS[i + 1]
		being(WHO[i], q[0] - 1.6, q[1] - 1.8, 40, 1.4)
		add("booth", q[0] - 3.4, q[1] + 1.8, 90, {}, {"solid": true})
	# and outside
	_egg = add("d_eggworld", 74.0, 4.0, 0); _egg.position.y = -9.0; _egg.rotation = Vector3(0.24, 0, 0.18); _egg.set_meta("always", true)
	var mug := add("d_mugworld", 8.0, 16.0, 0); mug.position.y = -5.0; mug.rotation.z = -0.3
	_rocks = []
	for i in 12:
		var n := add("d_toastrock", 5.0 + fmod(i * 31.7, 86.0), 4.0 + fmod(i * 19.1, 60.0), i * 40, {"n": i}, {"s": 0.5 + (i % 4) * 0.35})
		n.position.y = -5.0 - (i % 4) * 2.0
		_rocks.append(n)
	for i in 46: add("d_star", fmod(i * 17.9, 94.0), fmod(i * 23.3, 68.0), i * 30, {}, {"s": 0.3 + (i % 3) * 0.16}).position.y = -9.0 - (i % 5) * 3.0
	for i in 3: add("d_blob", [80.6, 41.0, 29.0][i], [50.0, 59.6, 24.6][i], 0, {"c": "7a4020"}, {"id": "blob%d" % i, "name": "Some coffee", "fix": true, "free": true, "look": "It's about a cupful. It's got away. It's looking in at the windows."}); p.things["blob%d" % i].reach = 2.6
	bed(66.6, 28.0, 0, "d8404a", true)
	sock(19.0, 44.6)
	lines = {"@Bev": [[["Bev", "Counter's this way, hon. Everything's this way. There's no other way, it's a circle."]]], "@The Comet": [[["The Comet", "Can't stop! I CAN'T stop! It's a whole THING!"]]], "@The Satellite": [[["The Satellite", "Beep. (It means it nicely.)"]]], "@The Small Moon": [[["The Small Moon", "I just go around, really. Somebody's got to."]]], "@Somebody From Further Out": [[["Somebody From Further Out", "This is my favorite place. I have been to all of the places."]]]}
	fixes = {"@The Satellite": {"duster": [["The Satellite", "Beep! Beep beep! (nobody's done that since the launch)"]]}, "@The Comet": {"spray": [["The Comet", "Ooh, I'm ALL ice. Do my back!"]]}}


func _pad(from: int, to: int, id: String) -> void:
	var a := Vector2(PODS[from][0], PODS[from][1])
	var b := Vector2(PODS[to][0], PODS[to][1])
	var way := (b - a).normalized()
	var q := a + way * (float(PODS[from][2]) - 2.4) + way.orthogonal() * (2.2 if id.begins_with("back") else -2.2)
	add("d_boing", q.x, q.y, rad_to_deg(atan2(-way.x, -way.y)), {}, {"id": id, "name": "A stool with a spring in", "free": true})
	p.things[id].to = b - way * (float(PODS[to][2]) - 4.6)
	p.things[id].use = false


func _pod(at_: Vector3) -> int:
	var best := 0
	var far := INF
	for i in PODS.size():
		var d := Vector2(at_.x - PODS[i][0], at_.z - PODS[i][1]).length() - float(PODS[i][2])
		if d < far:
			far = d
			best = i
	return best


func nooks() -> Array: return PODS.map(func(q: Array) -> Array: return [q[0], q[1], float(q[2]) * 0.4])


func via(to: Vector3) -> Vector3:
	var a := _pod(you())
	var b := _pod(to)
	return to if a == b else at("pad%d" % a if b > a else "back%d" % (a - 1))


func after(id: String) -> void:
	match id:
		"orbit_sit":
			node("bed").visible = true
			_seated()
	if id.begins_with("orbit_coffee:"): gone(id.get_slice(":", 1))
	if id.begins_with("orbit_serve:"):
		var q := at(id.get_slice(":", 1))
		add("d_plate0", q.x + 1.3, q.z + 0.6, 0, {"n": int(q.x)}, {"y": 0.02})


func tick(dt: float) -> void:
	_t += dt
	_egg.rotation.y += dt * 0.05
	for i in _rocks.size():
		_rocks[i].rotation += Vector3(0.12, 0.2, 0.07) * dt * (1.0 + i % 3)
		_rocks[i].position.x = fposmod(_rocks[i].position.x + dt * (0.5 + (i % 3) * 0.3), 94.0)
	for i in 3:
		var b := node("blob%d" % i)
		if b:
			b.position.y = 1.0 + sin(_t * 1.1 + i * 2.0) * 0.4
			b.scale = Vector3(1.0 + sin(_t * 2.3 + i) * 0.12, 1.0 - sin(_t * 2.3 + i) * 0.12, 1.0)
	for i in 4: if node("@" + WHO[i]): node("@" + WHO[i]).position.y = 0.15 + sin(_t * 1.4 + i) * 0.12
	if g.busy > 0: return
	for i in 5:
		for id: String in ["pad%d" % i, "back%d" % i]:
			if (at(id) * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 1.15:
				var to: Vector2 = p.things[id].to
				node(id).scale = Vector3(1.2, 0.4, 1.2)
				grow(node(id), 1.0, 0.5)
				g.leap(Vector3(to.x, 0, to.y), 9.0, 1.9) # there's not much down, up here
				return


func _bev(_id: String) -> void:
	g.cam(Vector3(68, 0, 14), 44.0)
	await g.talk(["There's a line outside Room 7. It goes around the corner, and up.", "The diner's in there. All of it. It's come apart a bit, and it's going around an egg."])
	g.cam_back()
	await g.talk([["Bev", "There you are, hon! Grab a pad! Table two's been waiting since the ICE AGE, and that's not a joke, hon, I mean they ordered in it."], ["You", "How long have you been up here?"], ["Bev", "What time is it?"], ["You", "I don't think there is one."], ["Bev", "Then I'm still on shift."],
		"She's got a pot in each hand. She doesn't have her feet on the floor. She hasn't noticed.", ["Bev", "They come in every morning. All the way from wherever. You can't not be OPEN."]])


func _order(id: String) -> void:
	Sound.play("pick", -8.0)
	await g.talk({"@The Comet": [["The Comet", "Hi! Hello! Can't stop! I get in every seventy-six years! Usual!"], ["You", "What's the usual?"], ["The Comet", "Something to GO!"]], "@The Satellite": [["The Satellite", "Beep."], ["You", "Eggs? Over easy?"], ["The Satellite", "(very softly) Beep."], "They stopped listening for it in 1983. It still sends in a report every morning. It's mostly about the eggs."],
		"@The Small Moon": [["The Small Moon", "Could I have it round? I like it round."], ["You", "What?"], ["The Small Moon", "Anything. I'm not fussy. Just so there isn't a CORNER."]], "@Somebody From Further Out": [["Somebody From Further Out", "I would like to have what SHE is having."], ["You", "Who?"], ["Somebody From Further Out", "The one with the pots. I have been coming for nine hundred years. I have never seen her have anything."]]}[id])


func _blob(id: String) -> void:
	Sound.play("vacuum", -6.0, 1.2)
	var before := clampi(so_many("orbit_coffee"), 0, 2)
	g.bark(["Shloop. The vacuum's never had coffee before. It's gone a bit bright around the eyes.", "Shloop. It wants to know if you've ever really LOOKED at a carpet.", "Shloop. IT FEELS GREAT. IT COULD DO THE STAIRS."][before])
	await g.wait(0.6)
	if before == 2 and g.robot == null: await _all_go()


## Three cups, in something with wheels.
func _all_go() -> void:
	var from := atan2(g.cart.position.z - you().z, g.cart.position.x - you().x)
	var t := g.create_tween()
	t.tween_interval(1.0)
	t.tween_callback(Sound.play.bind("vacuum", -2.0, 1.6))
	t.tween_method(func(k: float) -> void:
		var a := from + k * TAU * 4.0
		g._trail.assign([you() + Vector3(cos(a), 0, sin(a)) * (1.2 + sin(k * PI) * 1.6), you()]), 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	g.bark("It's stopped. It's got a headache. It's very sorry about the carpet thing.")
	await g.wait(0.5)


func _plates(_id: String) -> void:
	await g.talk([["Bev", "ORDER UP! That's nine. Stack them on the inside of your arm, like you're carrying a cat that's made of plates."], ["Bev", "And don't look down, hon. There isn't one."]])
	var k := await g.play(Small2.Balance.new({"head": "Nine plates, no gravity", "n": 9}))
	await g.talk([["Bev", "Would you LOOK at that. Thirty years, I've never seen it done first try." if k > 0.9 else "They bounce, up here. That's the one good thing about it."]])


func _serve(id: String) -> void:
	var fed := ["Pancakes. In a box, with a lid.", "Eggs, over easy.", "A doughnut."]
	var right: int = {"@The Comet": 0, "@The Satellite": 1, "@The Small Moon": 2}.get(id, 3)
	var left := [0, 1, 2]
	if g.robot == null:
		for tries in 3: # you took the orders
			var some: Array = left.map(func(q: int) -> String: return fed[q])
			if right == 3: some.append("Um.")
			var i := await g.ask(id.trim_prefix("@"), {0: "Hi! Hello! Is that MINE?", 1: "Beep?", 2: "Ooh. Is mine the round one?", 3: "I have my fork."}[right], some)
			var got: int = left[i] if i < left.size() else 3
			if got == right: break
			left.erase(got)
			await g.talk([WRONG[right][got]])
			if left.size() == 1 and right != 3: break
			if left.is_empty(): break
	Sound.play("munch")
	await g.talk({"@The Comet": ["Pancakes, in a box, with a lid.", ["The Comet", "To GO! You REMEMBERED! See you in seventy-six years! Save my SEAT!"], "It doesn't go, though. It has a look at the box. It opens one end. It sits down."], "@The Satellite": ["Eggs, over easy.", ["The Satellite", "Beep."], "It's put it in its report. You see it go off, up over the counter, a little blue light. \"ALL WELL,\" it'll say. \"EGGS.\""],
		"@The Small Moon": ["It's a doughnut.", ["The Small Moon", "Oh, it's ROUND! It's round, and it's round in the MIDDLE!"], "It puts it on its head. It's got a ring, now. It can't stop looking at itself in a spoon."], "@Somebody From Further Out": [["Somebody From Further Out", "And what is SHE having?"], ["You", "I don't know. I'll go and ask."], ["Somebody From Further Out", "I will wait. I have put my name down."]]}[id])


func _table(_id: String) -> void:
	await g.talk([["Bev", "That's the lot, then. Bar table two."], ["You", "Which one's table two?"], ["Bev", "Around the back of the egg. It's always around the back of the egg. I've been running after that table since I opened, hon. I've never once caught it up."], ["Bev", "They want two stacks. I've had them keeping warm since the ice went out."],
		"She looks at the egg. She looks at the pancakes. She looks at your arm.", ["Bev", "It's all downhill if you get it going fast enough."]])
	await g.play(Sling.new({}))
	Sound.play("ding", -4.0)
	g.cam(_egg, 40.0)
	await g.talk(["Ding, goes a very small bell, on the far side of breakfast.", ["Bev", "Hold on, hon. I've got a spoon for this."], "She holds it out over the edge, at arm's length. You can see around the back of the egg in it, upside down. It's a table for two.", "Somebody's asleep at it. They've got one enormous cheek on the menu. The other stool doesn't have anybody on it. It's got a coat on it, to save it.",
		["Bev", "...Oh, hon."], ["You", "They ordered for two."], ["Bev", "They said, we'll start when the other one gets here. They said, any minute."], "One stack's got a hat put over it, to keep it warm. The other one's gone."])
	g.cam_back()
	await g.talk(["Something comes sailing back round. It's the tip. It's a dime and a penny, and they're both from 1911.", ["Bev", "Well, somebody go and tell them it's on the house."]])


func _seated() -> void:
	p.folk["Bev"].position = Vector3(60, 0, 23.6); p.things["@Bev"].at = p.folk["Bev"].position
	p.folk["Bev"].turn(PI, true)


func _sit(_id: String) -> void:
	await g.talk([["You", "What do you want for breakfast, Bev?"], ["Bev", "Ha! What? No, hon, who's it for?"], ["You", "You."], ["Bev", "No, but what table?"], "She's stopped. The pots have stopped. Up over the counter, the egg's stopped going around.", ["Bev", "..."], ["Bev", "I don't know."], ["Bev", "Isn't that the... I could tell you what the whole county has. I know who's off dairy. I know who has it cut in triangles. Nobody's ever... I've never had one. I have the corner off a toast, standing up."]])
	var i := await g.ask("You", "There's a stool. What do you put in front of her?", ["Pancakes. All of them.", "One egg, looked after.", "Toast. With all four corners."])
	Sound.play("chime")
	await g.talk([["It's a stack, and it's got a cherry on. She looks at it as if it's going to ask her for something."], ["It's only one egg. You did it slowly. It looks up at her."], ["Nobody's had the corners off it. She counts them. She counts them again."]][i])
	_seated()
	await g.talk(["She sits down. She does it a bit at a time, like getting into the sea.", "Nobody says anything. The comet's got its fork down. All the way along the counter, all the way out, everybody who's ever had a breakfast is watching her have one.", ["Bev", "..."], ["Bev", "Oh. Oh, that's... is it always like THIS?"], ["Somebody From Further Out", "Yes."],
		["Somebody From Further Out", "I will have what she's having."]])
	Sound.play("cheer", -6.0)
	await g.talk([["Bev", "Who's on the pots?"], ["You", "I am."], ["Bev", "You're good, hon. You're real good. You want to go around to the left, though."], ["Bev", "...No. No, you know what? Go around however you like."]])
	after("orbit_sit")


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
