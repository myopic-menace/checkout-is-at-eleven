class_name Breakfast
extends Dream
## Room 5. Harlan hasn't sat down to breakfast in nineteen years, and it's been keeping count.
## He isn't too full. He's never had the first one: somebody small made it, and he took it with him.

var _t := 0.0
const CUP := Vector2(25, 24) # the middle of the pancakes
const FOOT := Vector2(36.6, 32.4) # where the little one's been waiting
const TOP := Vector2(26.7, 25.3) # and where it waits when it's up there
const LATE := [["d_plate0", {"n": 0}], ["d_plate0", {"n": 1}], ["d_plate0", {"n": 2}], ["d_plate0", {"n": 1}], ["d_plate0", {"n": 0}]]


func _init() -> void:
	key = "breakfast"
	room = 5
	guest = "Harlan"
	called = "The Big Breakfast"


func steps() -> Array:
	return [
		{"id": "sunny", "goal": "Find out whose breakfast this is", "sub": "There's a fried egg waving.", "at": "@Sunny", "do": _sunny},
		{"id": "bacon", "goal": "Get over the coffee", "sub": "The bacon would reach, if somebody ironed it flat.", "at": "curl", "tool": "iron", "do": _bacon, "no": {"vacuum": "It got most of the way up the hose and then thought better of it."}},
		{"id": "steam", "goal": "Clear the steam", "sub": "It's hiding the pancakes. That's one for the vacuum.", "at": ["steam0", "steam1", "steam2"], "tool": "vacuum", "do": _steam, "no": {"iron": "It's made MORE steam."}},
		{"id": "little", "goal": "See who was in the steam", "sub": "There's somebody very small and very patient by the bottom pancake.", "at": "@The Little Pancake", "do": _little},
		{"id": "climb", "goal": "Climb the pancakes", "sub": "All ten. They're springy: {use} as you land, and you fly up.", "arrow": func() -> Vector3: return Vector3(CUP.x, 8.6, CUP.y), "live": func(_dt: float) -> bool: return p.floor_at(you()) > 5.5, "bot": func() -> Vector3: return Vector3(CUP.x + 2.0, 0, CUP.y + 2.0), "do": _top},
		{"id": "harlan", "goal": "Have a word with Harlan", "sub": "He looks like a man who's only come for the chair.", "at": "@Harlan", "do": _harlan},
		{"id": "ring", "goal": "Tell the kitchen to stop", "sub": "There's only one bell it listens to.", "at": "@The Bell", "do": _ring},
		{"id": "late", "goal": "Clear some room on the table", "sub": "Bat the late ones away as they come around.", "at": ["late0", "late1", "late2", "late3", "late4"], "verb": "Bat it away", "do": _late},
		{"id": "serve", "goal": "Serve number one", "sub": "It's been waiting long enough.", "at": "@Harlan", "verb": "Serve him", "do": _serve},
		{"id": "bed", "goal": "Make the bed", "sub": "It was under the butter.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(76, 60, "cf5a70", 16, "a890b8", 0.56, {"bg": Color("1f3048"), "sun": Color("ffc080"), "se": 1.0, "rot": Vector3(-30, 60, 0), "sat": 1.12}, "breakfast", 19.0)
	p.trees = [["d_berry", {"c": "3a4ab8"}], ["d_berry", {"c": "e83a5a"}], ["bush", {}]]
	river(0, 40, 76, 6, "4a2a1c")
	river(46, 0, 5, 40, "4a2a1c")
	for i in 10: p.walk_round(CUP.x, CUP.y, 13.0 - i * 1.0, 0.6 * (i + 1))
	_cakes = []
	_give = []
	for i in 10:
		var n := add("d_pancakes", CUP.x, CUP.y, 0, {"n": 10, "r": 13.0, "dr": 1.0, "h": 0.6, "only": i})
		n.position.y = 0.0 # it is the hill, it isn't on it
		_cakes.append(n)
		_give.append([0.0, 0.0])
	spring = Spring.new(g, 4.6, 2.3)
	add("d_knife", 48.5, 31.5, 0, {}, {})
	p.walk(45.0, 30.5, 7, 2, 0.1)
	p.spots = {"in": Vector3(62, 0, 53)}
	# this side of the coffee
	being("Sunny", 54.5, 50.4, 45, 1.5)
	add("d_curl", 45.0, 46.6, 0, {}, {"id": "curl", "name": "Curly bacon", "fix": true, "free": true})
	node("curl").position.y = -0.6 # it rests on its curl
	p.things["curl"].reach = 3.4
	p.block(Vector3(45, 0, 47.2), Vector3(5, 2, 1))
	add("d_toast", 66, 50, 10, {"n": 0}, {"solid": true}); add("d_toast", 66, 50, 30, {"n": 1}); add("d_toast", 66, 50, 5, {"n": 2})
	add("d_fork", 70, 55, 30, {}, {"s": 1.8, "solid": true}); add("d_egg", 38, 54, 20, {}, {"s": 1.6})
	add("d_shaker", 58, 57, 0, {"t": "S"}, {"id": "salt", "name": "The salt", "s": 1.4}); add("d_shaker", 32, 50.5, 0, {"t": "P"}, {"id": "pepper", "name": "The pepper", "s": 1.4})
	# the other side, and up
	add("d_cup", 58.5, 30, -20, {}, {"id": "cup", "name": "A cup of coffee", "s": 2.0}); p.things["cup"].reach = 6.4
	add("d_cup", 8, 34, 60, {}, {"s": 1.3, "solid": true}); add("d_cup", 66, 12, 60, {}, {"s": 2.6, "solid": true})
	add("d_fork", 42.5, 8, 25, {}, {"s": 3.0, "solid": true}); add("d_fork", 6, 12, -20, {}, {"s": 3.4, "solid": true}); add("d_fork", 56, 14, -30, {}, {"s": 2.4, "solid": true})
	add("d_egg", 40, 34, 20, {}, {"s": 2.4}); add("d_egg", 10, 8, 70, {}, {"s": 2.6}); add("d_egg", 58, 42, 50, {}, {"s": 0.01})
	for q: Array in [[38, 54, 1.6], [40, 34, 2.4], [10, 8, 2.6]]: p.block(Vector3(q[0], 0, q[1]), Vector3(1.35, 1, 1.35) * float(q[2])) # over the white, and round the yolk
	for i in 4: add("d_toast", 42.4, 22, i * 17, {"n": i}, {"s": 1.5, "solid": true} if i == 0 else {"s": 1.5})
	for i in 5: add("d_toast", 5.4, 24, i * 13, {"n": i}, {"s": 1.8, "solid": true} if i == 0 else {"s": 1.8})
	add("d_bacon", 28, 4.4, 10, {}, {"s": 1.6}); add("d_bacon", 12, 36.6, 0, {}, {"s": 1.3})
	for i in 24:
		var x := 3.0 + fmod(i * 13.7, 70.0)
		var z := 2.0 + fmod(i * 8.3, 56.0)
		if p.floor_at(Vector3(x, 0, z)) == 0.0 and [[56, 52, 4.0], [54.5, 50.4, 4.4], [38, 54, 3.8], [32, 50.5, 3.4], [66, 12, 6.0], [10, 8, 5.5], [28, 4.4, 3.4], [12, 36.6, 4.0], [25, 24, 15.0], [40, 34, 6.0], [41.6, 30, 4.6]].all(func(q: Array) -> bool: return Vector2(x - q[0], z - q[1]).length() > q[2]): add("d_berry", x, z, i * 40, {"c": "3a4ab8" if i % 3 else "e83a5a"}, {"s": 1.2 + (i % 4) * 0.5, "solid": true})
	for i in 3: add("d_steam", [36.6, 41.6, 30.6][i], [38.0, 30.0, 38.6][i], i * 50, {"n": i}, {"id": "steam%d" % i, "name": "Steam", "fix": true, "s": 1.5, "look": "It's lovely and warm and you can't see a thing."})
	for i in 3: p.things["steam%d" % i].reach = 2.8
	being("The Little Pancake", FOOT.x, FOOT.y, 45, 1.0)
	# the top
	add("chair", CUP.x - 0.95, CUP.y - 0.1, 90, {}, {})
	who("Harlan", CUP.x - 0.9, CUP.y - 0.1, 90, "sit")
	add("table", CUP.x + 0.1, CUP.y - 0.1, 0)
	add("d_toast", CUP.x + 0.1, CUP.y - 0.1, 0, {"n": 0}, {"y": 0.75, "s": 0.3})
	being("The Bell", CUP.x + 1.4, CUP.y - 2.2, 45, 1.0)
	add("d_butter", CUP.x - 1.8, CUP.y + 1.8, 20, {}, {"id": "butter", "name": "The butter", "free": true})
	bed(CUP.x - 1.8, CUP.y + 1.8, 0, "d85a6a", true)
	soap("soap_peach", 70.4, 33.0)
	for q: Array in [[58, 50], [40, 42], [25, 36], [44, 26]]: add("bulb", q[0], q[1], 0, {"lc": "ffe0b0", "e": 1.4, "r": 13.0}, {"y": 5.0})
	lines = {"salt": [["The salt is eleven feet tall and has one letter to say.", ["The Salt", "S."]], "It's said it."], "pepper": [["The Pepper", "P."], [["The Pepper", "...I know what I said."]]],
		"cup": ["There's somebody doing laps in it. They wave.", "It says WORLD'S BEST DAD. It's empty at the bottom, but there's a lot of cup before that."],
		"butter": ["There's a bed-shaped lump under it."],
		"@Harlan": [[["Harlan", "Be with you in a second. I'm just going to finish this one."]]], "@The Bell": [[["The Bell", "One ring for service. Two rings for more service."]]],
		"@The Little Pancake": [[["The Little Pancake", "I don't mind waiting. I've had practice."]], [["The Little Pancake", "Do I look more like it from the side?"]]],
		"@Sunny": [[["Sunny", "I'm over easy. It took years."]], [["Sunny", "If you see a piece of toast with a hole in it, tell him I said hi."]], [["Sunny", "You're not the usual one, are you? The usual one had a pencil behind one ear."]]]}
	lines["pepper"][0] = [["The Pepper", "P."]]
	fixes = {"@Sunny": {"iron": [["Sunny", "NO. No, no, no. I've SEEN what you do to bacon."]], "vacuum": [["Sunny", "Careful, I'm runny!"]]}, "@The Little Pancake": {"iron": [["The Little Pancake", "I'm flat ENOUGH, thank you."]], "duster": [["The Little Pancake", "That's not dust. That's flour. I'm keeping it."]]}, "@The Bell": {"duster": [["The Bell", "(it dings, very quietly, in spite of itself)"]]}, "@Harlan": {"vacuum": ["He's got crumbs in that beard from 2009. The vacuum's asking for a raise."]}}


func after(id: String) -> void:
	match id:
		"breakfast_bacon":
			gone("curl")
			_bridge()
		"breakfast_little": _coming = true
		"breakfast_climb":
			_coming = false
			if p.things.has("@The Little Pancake"): being("The Little Pancake", TOP.x, TOP.y, -60, 1.0)
		"breakfast_ring": _pile_up()
		"breakfast_serve":
			p.remove("@The Little Pancake")
			if p.things.has("butter"): p.remove("butter")
			node("bed").visible = true
	if id.begins_with("breakfast_steam:"): gone(id.get_slice(":", 1))
	if id.begins_with("breakfast_late:") and p.things.has(id.get_slice(":", 1)): p.remove(id.get_slice(":", 1))


func _bridge() -> void:
	if p.things.has("bridge"): return
	p.walk(43.5, 39.5, 3, 7, 0.0) # first, or it's put on the bottom of the coffee, where nobody's ever seen it
	add("d_baconflat", 45.0, 43.0, 90, {}, {"id": "bridge", "name": "Bacon", "free": true})
	for t: Vector2i in p.blocks.keys(): # what stood in front of it
		p.blocks[t] = p.blocks[t].filter(func(b: Array) -> bool: return not Rect2(42, 46, 6, 2.6).has_point((b[0] as Rect2).get_center()))
	paths()


func tick(dt: float) -> void:
	_t += dt
	for i in 3:
		var n := node("steam%d" % i)
		if n: n.rotation.y += dt * 0.25
	if _coming: _hop_along(dt)
	for i in LATE.size(): # round and round the table, just out of reach
		var n := node("late%d" % i)
		if n == null: continue
		var a := _t * Settings.by(0.5, 0.8) + i * TAU / LATE.size()
		var to := Vector3(CUP.x + cos(a) * 2.9, 0, CUP.y + sin(a) * 2.9)
		p.things["late%d" % i].at = to + Vector3(0, 6.0, 0)
		n.position = to + Vector3(0, 7.1 + sin(_t * 2.6 + i * 2.0) * 0.16, 0)
		n.rotation.y -= dt * 1.4
	_springs(dt)


var _coming := false # the little one's on its way up with you
var _way: Array[Vector3] = [] # where you've been, lately
var _hopping := 0.0


## It can't do hills, but it can do bounces: it goes where you went, a hop behind.
func _hop_along(dt: float) -> void:
	var n := node("@The Little Pancake")
	if n == null: return
	if _way.is_empty() or _way[-1].distance_to(you()) > 0.4: _way.append(Vector3(you().x, 0, you().z))
	while _way.size() > 6: _way.pop_front()
	var to: Vector3 = _way[0]
	var d := (to - n.position) * Vector3(1, 0, 1)
	if d.length() > 9.0: n.position = Vector3(to.x, p.floor_at(to), to.z)
	elif d.length() > 0.3 and _way.size() > 4: n.position += d.limit_length(dt * maxf(3.0, d.length() * 3.0))
	var was := _hopping
	_hopping = fmod(_hopping + dt * (2.0 + spring.go * 0.4), 1.0)
	if _hopping < was and d.length() > 1.2: Sound.play("boing", -24.0, 1.7)
	n.position.y = lerpf(n.position.y, p.floor_at(n.position) + sin(_hopping * PI) * (0.25 + spring.go * 0.3), minf(1.0, dt * 16.0))
	n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 6.0)) if d.length() > 0.3 else n.rotation.y
	p.things["@The Little Pancake"].at = Vector3(n.position.x, p.floor_at(n.position), n.position.z)


func _pile_up() -> void:
	for i in LATE.size(): add(LATE[i][0], CUP.x + 2.9, CUP.y, 0, LATE[i][1], {"id": "late%d" % i, "name": ["Two eggs", "A short stack", "The hash browns", "A waffle", "Two more eggs"][i], "s": 1.5, "free": true, "look": "It's been under a heat lamp since 2012."})
	for i in LATE.size(): p.things["late%d" % i].reach = 1.7


var spring: Spring
var _cakes: Array = [] # every pancake
var _give: Array = [] # and how far down it's been trodden, and how fast it's coming back
var _on := -1
var _stuck := false


## They sag when they're stood on, and they come back up, and so do you.
func _springs(dt: float) -> void:
	var on := clampi(roundi(p.floor_at(you()) / 0.6) - 1, -1, 9) if Vector2(you().x - CUP.x, you().z - CUP.y).length() < 13.2 else -1
	var climbing: bool = G.step_id == "breakfast_climb" and g.busy == 0 and g.robot == null
	if climbing: spring.tick(dt, on >= 0 and on < 9)
	elif spring.up > 0.0 and g.busy == 0: spring.stop()
	if on >= 0 and on < 9: # the last one's got a table on it
		if on != _on and spring.up <= 0.0: _give[on][1] -= 1.6
		elif climbing and spring.landed > 0.0: _give[on][1] -= spring.landed * 0.34
	_on = on
	if climbing: g.boost = 1.0 if on < 0 or on >= 9 else 0.62 if spring.go == 0 else 1.0 + spring.go * 0.15 # it's the syrup
	elif _stuck: g.boost = 1.0
	_stuck = climbing
	for i in _cakes.size():
		var q: Array = _give[i]
		q[1] += (-q[0] * 190.0 - q[1] * 7.0) * minf(dt, 0.03)
		q[0] = clampf(q[0] + q[1] * minf(dt, 0.03), -0.34, 0.16)
		_cakes[i].position.y = q[0]
	if climbing and on >= 0 and spring.up <= 0.02: g.jump = maxf(0.001, _give[on][0])


func _sunny(_id: String) -> void:
	g.cam(Vector3(CUP.x, 3, CUP.y), 34.0)
	await g.talk(["Room 5. It's a bit bigger on the inside."])
	g.cam_back()
	await g.talk([["Sunny", "Oh, thank goodness, STAFF. Are you staff? You've got a cart. I'm Sunny. I'm the first thing he ordered."], ["You", "Who?"], ["Sunny", "Him! Up there! On top of the pancakes! Nineteen years he's been driving, and every morning he has his breakfast at the wheel. One hand. A bite at a time."],
		["Sunny", "Well, it's all come back. Every breakfast he never sat down for. And it won't stop coming, because nobody's told the kitchen he's had enough."], ["You", "Has he had enough?"], ["Sunny", "He doesn't know what it FEELS like!"], ["Sunny", "And if a small one shaped like Ohio tries to push in, tell it there's a LINE. It says it's first. They ALL say they're first."],
		["Sunny", "You'll have to get over the coffee. The bacon used to go right across, but it's gone all..."], "She does a curly thing with her edges.", "Something heavy slides to the front of the cart. The cart looks pleased with itself.", ["The Cart", "(squeak)"]])
	g.give_tool("iron", "For anything that's meant to be flat.")


func _bacon(_id: String) -> void:
	Sound.play("fizz")
	await g.wait(0.7)
	gone("curl")
	_bridge()
	if g.robot == null:
		node("bridge").scale = Vector3.ONE * 0.05
		grow(node("bridge"), 1.0, 0.9)
	await g.talk(["You press the bacon. It sighs, all forty feet of it, and lies down across the coffee.", ["Sunny", "It's a FREEWAY! Oh, that's beautiful work. Look at those edges."]])


func _steam(id: String) -> void:
	Sound.play("vacuum")
	await g.wait(0.5)
	g.bark(["It goes up the hose with a little whistle.", "The vacuum floats a bit now.", "Gone. The bag's gone all around, like a cloud."][clampi(so_many("breakfast_steam"), 0, 2)])
	if so_many("breakfast_steam") == 2 and g.robot == null: # a vacuum full of steam's a balloon
		await g.wait(1.0)
		node(id).visible = false
		g.cam(you() + Vector3(0, 7, 0), 34.0)
		g.bark("Oh. It's not a cloud. It's a BALLOON.")
		await g.leap(you(), 13.0, 3.4)
		Sound.play("fizz", -4.0)
		g.bark("Pfffffffft. And down again.")
		g.cam_back()


## The first joke in here is what it's supposed to be. Harlan knows, and he's the only one who ever would.
func _little(_id: String) -> void:
	await g.talk([["The Little Pancake", "'Scuse me. Is this still the line?"], ["You", "The line for what?"], ["The Little Pancake", "Him. I'm number one. I've got the ticket and everything."],
		"The ticket does say 1. The one on the pancake in front of it says 6,940.", ["The Little Pancake", "I said \"after you\" to a waffle. It sort of went on from there."],
		"It's burnt at one end and raw in the middle, and it's got a thumbprint in it. It's quite a small thumb."])
	var i := await g.ask("The Little Pancake", "Can you tell what I'm meant to be?", ["Ohio?", "A mitten?", "A very good pancake."])
	await g.talk([[["The Little Pancake", "Everybody says Ohio. I looked Ohio up. I don't think I'm Ohio."]], [["The Little Pancake", "Ooh. I hadn't had mitten."]], [["The Little Pancake", "...Oh. Thank you. I'm meant to be something, though. Somebody tried really hard."]]][i])
	var guess := i
	await g.talk([["The Little Pancake", "I can't do hills. I can do bounces, if somebody else goes first."]])
	G.flags["duck_guess"] = guess


func _top(_id: String) -> void:
	await spring.settle()
	g.cam(Vector3(CUP.x, 6, CUP.y), 30.0)
	await g.wait(1.4)
	await g.talk(["From up here you can see the whole table. It goes all the way to the edge, and then there's a chair."])
	g.cam_back()


func _harlan(_id: String) -> void:
	await g.talk([["Harlan", "Hey. Sorry. I'd get up, but there's another one coming."]])
	_flyby()
	await g.wait(1.6)
	g.cam(p.folk["Harlan"], 8.0)
	await g.walk(g.you, Vector3(CUP.x + 1.3, 0, CUP.y - 0.9), 2.4, -70.0) # and out of the way of whoever's being talked to
	g._trail.clear() # and the cart, so the one at the edge can be seen
	g.cart.position = Vector3(CUP.x - 0.4, 6.0, CUP.y - 2.6)
	await g.talk(["There is. A pancake the size of a trampoline goes by overhead, thinks about it, and carries on.", ["You", "Harlan? Housekeeping. How are you getting on?"], ["Harlan", "Behind. I'm way behind. I'm only up to 2011."]])
	var i := await g.ask("Harlan", "I've got to be in Tucson by... I've got to be somewhere by something. Haven't I?", ["You're sitting down.", "When did you last taste one?", "Tucson's shut."])
	await g.talk([[["Harlan", "I'm..."], ["Harlan", "I AM. Huh. There's a chair and everything. When'd that get there?"]], [["Harlan", "Taste one? I just..."], ["Harlan", "...It's got VANILLA in it. Has it always had vanilla in it?"]], [["Harlan", "The whole city?"], ["Harlan", "...Good for them."]]][i])

	g.cam(Vector3(CUP.x + 0.6, 5.0, CUP.y + 0.8), 10.0) # there's somebody small at the edge
	await g.talk([["Harlan", "They're good. They're ALL good. I've had about four thousand of them."], ["Harlan", "So how come I'm still hungry?"], "Everybody looks at the size of the hill you're standing on.", ["The Bell", "Ahem."]])
	g.cam_back()


## A pancake, going over. It turns, slowly, and it isn't in any hurry.
func _flyby() -> void:
	var n := add("d_pancakes", CUP.x - 10.0, CUP.y + 13.0, 0, {"n": 1, "r": 2.6, "dr": 0.0, "h": 0.4, "dry": 1}, {"free": true})
	n.position.y = 9.4
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "position", Vector3(CUP.x + 17.0, 10.4, CUP.y - 12.0), 6.5)
	t.tween_property(n, "rotation", Vector3(0.35, 5.0, -0.3), 6.5)
	t.chain().tween_callback(n.queue_free)


func _ring(_id: String) -> void:
	await g.talk([["The Bell", "I am a bell of very few words, and all of them are DING. Go on. One good one."]])
	Sound.play("ding", 2.0, 0.55)
	g.stage.shake = 0.7
	await g.wait(0.7)
	Sound.play("boom", -8.0)
	g.cam(Vector3(CUP.x, 6, CUP.y), 34.0)
	await g.talk([["The Bell", "KITCHEN! Table one's had ENOUGH!"], "Somewhere past the edge of the table, something the size of a county puts down a spatula.", "\"TABLE ONE?\" says the kitchen. \"TABLE ONE HASN'T BEEN SERVED.\"",
		"Four thousand breakfasts look at their feet.", "\"NUMBER ONE NEVER GOT THERE. CAN'T CLOSE A TABLE WITH NUMBER ONE STILL OUT. SO WE KEPT SENDING THE NEXT.\""])
	g.cam_back()
	await g.talk([["Harlan", "Number one? I don't remember any number one."], ["The Little Pancake", "'Scuse me."], "It gets as far as the edge of the table. Then the rest of 2012 arrives."])


## One of the late ones, sent on its way. They've all got something to say about it.
func _late(id: String) -> void:
	var n := node(id)
	var i := int(id.right(1))
	p.things.erase(id) # it's in the air, and nobody can use it
	var off := ((n.position - you()) * Vector3(1, 0, 1)).normalized()
	if off == Vector3.ZERO: off = Vector3.RIGHT
	Sound.play("ding", -6.0, 1.5)
	Sound.play("whoosh", -6.0)
	g.stage.shake = 0.15
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "position", n.position + off * 46.0 + Vector3(0, 13, 0), 1.7)
	t.tween_property(n, "rotation", n.rotation + Vector3(5, 22, 0), 1.7)
	t.chain().tween_callback(n.queue_free)
	g.bark(["\"We were only SIDES,\" say the eggs, getting smaller.", "For a short stack, it goes a very long way.", "The hash browns take the next exit.", "\"After you,\" says the waffle, and means it this time.", "The other eggs go after the first eggs. They're a set."][i])
	await g.wait(0.5)


func _serve(_id: String) -> void:
	g.cam(p.folk[guest] if p.folk.has(guest) else node("@Harlan"), 7.5)
	await g.walk(g.you, Vector3(CUP.x + 1.5, 0, CUP.y - 1.3), 3.0, -60.0) # behind the table, so everybody can be seen
	g.cart.position = Vector3(CUP.x - 0.4, 6.0, CUP.y - 2.6)
	Sound.play("boing", -8.0, 1.5)
	var n := node("@The Little Pancake")
	if n:
		var t := n.create_tween()
		t.tween_property(n, "position", Vector3(CUP.x + 0.15, 7.6, CUP.y - 0.1), 0.25 if g.robot == null else 0.01)
		t.tween_property(n, "position:y", 6.82, 0.15 if g.robot == null else 0.01)
		n.rotation.y = 0.5 # it's shown to him from its best side
	await g.wait(0.7)
	await g.talk([["The Little Pancake", "Number one. Sorry about the wait."], "Harlan doesn't pick up his fork. He doesn't do anything at all, for a bit.", ["Harlan", "That's a duck."], ["The Little Pancake", "...I'm a DUCK?"], ["The Little Pancake", ["I looked OHIO up!", "I'd gotten used to mitten.", "Somebody told me I was a very good pancake. I'm not even a PANCAKE!"][clampi(int(G.flags.get("duck_guess", 0)), 0, 2)]],
		["Harlan", "That's the bill. We'd run out of blueberries, so one of the eyes is a raisin."], ["Harlan", "There was a chair pushed up to the stove. There was flour on the DOG. And I'd got my keys in my hand."],
		["Harlan", "I said, \"That's great. Stick it in a napkin, I'll have it on the way.\""], "He looks down at the chair he's sitting in.", ["Harlan", "It was on the dash till Amarillo. I told everybody it was delicious."]])
	var i := await g.ask("The Little Pancake", "Well, go ON, then. Quick. While I'm still a duck.", ["Pull up a chair.", "Hold his keys for him."])
	await g.talk([["There isn't another chair, so you sit on the butter. It's fine. It's warm."], ["They're heavy. They've got the keys to a truck on, and a house, and something with a very small lock."]][i])
	if n and is_instance_valid(n): grow(n, 0.0, 1.2)
	Sound.play("munch", -4.0)
	await g.wait(1.4)
	await g.talk(["It takes him five bites and about ten minutes. Nobody goes anywhere.", ["Harlan", "It's raw. It's burnt AND it's raw. How'd anybody even do that?"], ["Harlan", "It's the best breakfast I ever had."], "This time he means it. You can see it arrive."])
	Sound.play("ding", 0.0, 0.55)
	_flock()
	g.cam(Vector3(CUP.x, 7, CUP.y), 36.0)
	await g.wait(1.0)
	await g.talk(["\"NUMBER ONE'S IN,\" says the kitchen, quite quietly, and turns off the stove.", "And every breakfast he never sat down for gets up off the table and goes south, in a V. Some of them are honking."])
	g.cam_back()
	await g.talk([["Harlan", "Full. So that's what that is."], ["Harlan", "I might just shut my eyes a minute."]])
	Sound.play("splash", -16.0, 0.7)
	node("bed").visible = true
	gone("butter")
	await g.wait(0.6)
	await g.talk(["The butter's melted. It wasn't only butter. There's a bed."])


## Sixty pancakes, leaving, the way geese do.
func _flock() -> void:
	if g.robot != null: return
	Sound.play("whoosh", -4.0, 0.6)
	var ahead := Vector3(-0.8, 0, -0.6)
	var across := Vector3(0.6, 0, -0.8)
	for i in 60:
		var v := i / 15 # four lots of them
		var k := i % 15
		var arm := (k + 1) / 2 * (1 if k % 2 else -1)
		var spot := Vector3(CUP.x, 0, CUP.y) + across * (arm * 2.3 + (v - 1.5) * 15.0) - ahead * (absi(arm) * 1.7 + (v % 2) * 9.0 - 3.0)
		var n := add("d_pancakes", CUP.x, CUP.y, 0, {"n": 1, "r": 1.0, "dr": 0.0, "h": 0.3, "dry": 1}, {"free": true})
		n.position = Vector3(spot.x, -2.0, spot.z)
		n.scale = Vector3.ONE * (0.8 + (i * 7 % 5) * 0.09)
		var t := n.create_tween()
		t.tween_interval(absi(arm) * 0.08 + v * 0.25)
		t.tween_property(n, "position", Vector3(spot.x, 9.0 + (i % 3) * 0.4, spot.z) + ahead * 7.0, 1.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(n, "position", Vector3(spot.x, 15.0, spot.z) + ahead * 90.0, 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(n.queue_free)
		var flap := n.create_tween().set_loops(12)
		flap.tween_property(n, "rotation:z", 0.3, 0.35)
		flap.tween_property(n, "rotation:z", -0.3, 0.35)


func _bed(_id: String) -> void:
	p.drop("Harlan")
	await tuck(func() -> void: await s.days.out_of(key))
