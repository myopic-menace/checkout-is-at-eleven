class_name Breakfast
extends Dream
## Room 5. Harlan hasn't sat down to breakfast in nineteen years, and it's been keeping count.

var _t := 0.0
const CUP := Vector2(25, 24) # the middle of the pancakes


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
		{"id": "climb", "goal": "Climb the pancakes", "sub": "All ten of them. They're sticky, but they're springy: {use} as you land, and you fly up.", "arrow": func() -> Vector3: return Vector3(CUP.x, 8.6, CUP.y), "live": func(_dt: float) -> bool: return p.floor_at(you()) > 5.5, "bot": func() -> Vector3: return Vector3(CUP.x + 2.0, 0, CUP.y + 2.0), "do": _top},
		{"id": "harlan", "goal": "Have a word with Harlan", "at": "@Harlan", "do": _harlan},
		{"id": "ring", "goal": "Send it back", "sub": "Ring for the kitchen. There's only one bell it listens to.", "at": "@The Bell", "do": _ring},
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
		if p.floor_at(Vector3(x, 0, z)) == 0.0 and [[56, 52, 4.0], [54.5, 50.4, 4.4], [38, 54, 3.8], [32, 50.5, 3.4], [66, 12, 6.0], [10, 8, 5.5], [28, 4.4, 3.4], [12, 36.6, 4.0]].all(func(q: Array) -> bool: return Vector2(x - q[0], z - q[1]).length() > q[2]): add("d_berry", x, z, i * 40, {"c": "3a4ab8" if i % 3 else "e83a5a"}, {"s": 1.2 + (i % 4) * 0.5, "solid": true})
	for i in 3: add("d_steam", [36.6, 41.6, 30.6][i], [38.0, 30.0, 38.6][i], i * 50, {"n": i}, {"id": "steam%d" % i, "name": "Steam", "fix": true, "s": 1.5, "look": "It's lovely and warm and you can't see a thing."})
	for i in 3: p.things["steam%d" % i].reach = 2.8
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
		"cup": ["There's somebody doing lengths in it. They wave.", "It says WORLD'S BEST DAD. It's empty at the bottom, but there's a lot of cup before that."],
		"butter": ["There's a bed-shaped lump under it."],
		"@Harlan": [[["Harlan", "Be with you in a second. I'm just going to finish this one."]]], "@The Bell": [[["The Bell", "One ring for service. Two rings for more service."]]],
		"@Sunny": [[["Sunny", "I'm over easy. It took years."]], [["Sunny", "If you see a piece of toast with a hole in it, tell him I said hi."]]]}
	lines["pepper"][0] = [["The Pepper", "P."]]
	fixes = {"@Sunny": {"iron": [["Sunny", "NO. No, no, no. I've SEEN what you do to bacon."]], "vacuum": [["Sunny", "Careful, I'm runny!"]]}, "@The Bell": {"duster": [["The Bell", "(it dings, very quietly, in spite of itself)"]]}, "@Harlan": {"vacuum": ["He's got crumbs in that beard from 2009. The vacuum's asking for a raise."]}}


func after(id: String) -> void:
	match id:
		"breakfast_bacon":
			gone("curl")
			_bridge()
		"breakfast_ring":
			if p.things.has("butter"): p.remove("butter")
			node("bed").visible = true
	if id.begins_with("breakfast_steam:"): gone(id.get_slice(":", 1))


func _bridge() -> void:
	if p.things.has("bridge"): return
	add("d_baconflat", 45.0, 43.0, 90, {}, {"id": "bridge", "name": "Bacon"})
	p.walk(43.5, 39.5, 3, 7, 0.0)
	for t: Vector2i in p.blocks.keys(): # what stood in front of it
		p.blocks[t] = p.blocks[t].filter(func(b: Array) -> bool: return not Rect2(42, 46, 6, 2.6).has_point((b[0] as Rect2).get_center()))
	paths()


func tick(dt: float) -> void:
	_t += dt
	for i in 3:
		var n := node("steam%d" % i)
		if n: n.rotation.y += dt * 0.25


	_springs(dt)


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
		["Sunny", "Well, it's all come back. Every breakfast he never sat down for. And it won't stop coming, because nobody's told the kitchen he's had enough."], ["You", "Has he had enough?"], ["Sunny", "He doesn't know what it FEELS like!"],
		["Sunny", "You'll have to get over the coffee. The bacon used to go right across, but it's gone all..."], "She does a curly thing with her edges.", "Something heavy slides to the front of the cart. The cart looks pleased with itself.", ["The Cart", "(squeak)"]])
	g.give_tool("iron", "For anything that's meant to be flat.")


func _bacon(_id: String) -> void:
	Sound.play("fizz")
	await g.wait(0.7)
	await g.talk(["You press the bacon. It sighs, all forty feet of it, and lies down across the coffee.", ["Sunny", "It's a FREEWAY! Oh, that's beautiful work. Look at those edges."]])


func _steam(id: String) -> void:
	Sound.play("vacuum")
	await g.wait(0.5)
	g.bark(["It goes up the hose with a little whistle.", "The vacuum floats a bit now.", "Gone. The bag's gone all around, like a cloud."][clampi(so_many("breakfast_steam"), 0, 2)])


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
	await g.talk(["There is. A pancake the size of a trampoline goes by overhead, thinks about it, and carries on.", ["You", "Harlan? Housekeeping. How are you getting on?"], ["Harlan", "Behind. I'm way behind. I'm only up to 2011."]])
	var i := await g.ask("Harlan", "I've got to be in Tucson by... I've got to be somewhere by something. Haven't I?", ["You're sitting down.", "When did you last taste one?", "Tucson's shut."])
	await g.talk([[["Harlan", "I'm..."], ["Harlan", "I AM. Huh. There's a chair and everything. When'd that get there?"]], [["Harlan", "Taste one? I just..."], ["Harlan", "...It's got VANILLA in it. Has it always had vanilla in it?"]], [["Harlan", "The whole city?"], ["Harlan", "...Good for them."]]][i])

	await g.talk([["Harlan", "You know what, this is a good pancake. I think it's the last one I want."], ["Harlan", "I don't know who to tell, though. I've never got to the end of one before."], ["The Bell", "Ahem."]])
	g.cam_back()


## A pancake, going over. It turns, slowly, and it isn't in any hurry.
func _flyby() -> void:
	var n := add("d_pancakes", CUP.x - 10.0, CUP.y + 13.0, 0, {"n": 1, "r": 2.6, "dr": 0.0, "h": 0.4, "only": 0}, {"free": true})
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
	await g.talk([["The Bell", "TABLE ONE! HE'S FULL!"], "Somewhere past the edge of the table, an enormous kitchen says \"RIGHT YOU ARE\" and turns off the stove.", "Nineteen years of breakfasts let out their belts."])
	g.cam_back()
	await g.talk([["Harlan", "Full. So that's what that is."], ["Harlan", "I might just shut my eyes a minute."]])
	Sound.play("splash", -16.0, 0.7)
	node("bed").visible = true
	gone("butter")
	await g.wait(0.6)
	await g.talk(["The butter's melted. There was a bed under it the whole time."])


func _bed(_id: String) -> void:
	p.drop("Harlan")
	await tuck(func() -> void: await s.days.out_of(key))
