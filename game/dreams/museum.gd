class_name Museum
extends Dream
## Room 1. Kit's got a museum. There's nothing special in it. That's what it's a museum of.

var _t := 0.0
var _with: Array = [] # who's on the tour
var _trail: Array[Vector3] = [] # where you've been, newest first, for them to come after you
var _seen := 0
var _hold := 0.0
const SHOWS := [["spoon", 36.0, 21.0, "d_bigspoonup", "SPOON", 9.0], ["shoe", 53.0, 17.0, "d_bigshoe", "SHOE", 11.0], ["cup", 71.0, 24.0, "d_bigcuptea", "CUP OF TEA", 9.0], ["button", 30.0, 41.0, "d_bigbutton", "BUTTON", 7.0]]
const PARTY := ["Mavis", "Leon", "Flo", "Pim"]
const EMPTY := Vector3(51.0, 0, 38.0)
const BACK := Vector3(46, 0, 51) # where Kit stands, being a member of the public


func _init() -> void:
	key = "museum"
	room = 1
	guest = "Kit"
	called = "The Ordinary Museum"


func steps() -> Array:
	return [
		{"id": "kit", "goal": "Find Kit", "sub": "There's a rope up. It's a very nice rope.", "at": "@Kit", "do": _kit},
		{"id": "chair", "goal": "Talk to the attendant", "sub": "It's a folding chair. It's got a hat on.", "at": "@The Attendant", "do": _chair},
		{"id": "dust", "goal": "Dust the exhibits", "sub": "Start at the bottom. It's a long way to the top.", "at": ["spoon", "shoe", "cup", "button"], "tool": "duster", "do": _dust, "no": {"vacuum": "It gets the plaque off. You press it back on.", "spray": "\"DO NOT POLISH,\" says the chair. \"It'll see ITSELF.\"", "iron": "It's four floors high. You do a bit of the bottom."}},
		{"id": "labels", "goal": "Write the labels", "sub": "They've all blown clean. Kit had put the wrong thing on them anyway.", "at": ["lab_spoon", "lab_shoe", "lab_cup", "lab_button"], "verb": "Write one", "do": _label},
		{"id": "tour", "goal": "Show them around", "sub": "They follow whoever's got the cart. Don't lose Leon.", "start": _doors, "live": _touring, "bot": func() -> Vector3: return _stop(), "arrow": func() -> Vector3: return _stop() + Vector3(0, 1.6, 0), "do": _toured},
		{"id": "plinth", "goal": "Look at the empty plinth", "sub": "There's one with nothing on. Kit keeps walking around it.", "at": "empty", "verb": "Have a look", "do": _plinth},
		{"id": "bed", "goal": "Make the bed", "sub": "It's an exhibit. You're allowed.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(98, 64, "48683e", 6, "7a86b0", 0.44, {"bg": Color("12304c"), "sun": Color("ffa45c"), "se": 1.0, "rot": Vector3(-26, 62, 0), "sat": 1.14}, "museum", 18.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 2}], ["bush", {}]]
	p.spots = {"in": Vector3(80, 0, 52)}
	for way: Array in [[84, 53, 50, 45], [50, 45, 36, 28], [50, 45, 57, 25], [57, 25, 73, 31], [50, 45, 33, 47]]:
		for i in 26:
			var k := i / 25.0
			p.mound(lerpf(way[0], way[2], k), lerpf(way[1], way[3], k) + sin(k * PI) * 1.6, 2.2, 0.0, Color("b89a6a"), 12)
	for q: Array in SHOWS:
		add("d_plinth", q[1], q[2], 0, {"w": q[5], "words": q[4]}, {"solid": true})
		var n := add(q[3], q[1], q[2], 0, {}, {"id": q[0], "name": "The " + str(q[4]).to_lower(), "fix": true, "free": true, "look": {"spoon": "It's a spoon. It's a very ordinary spoon. You could row to it.", "shoe": "It's a left. It's been re-heeled twice. It's magnificent.", "cup": "It's just been poured. It's always just been poured.", "button": "It came off something. Nobody knows what. Everybody's got one."}[q[0]]})
		n.position.y = 1.35
		p.things[q[0]].at = Vector3(q[1], 0, q[2] + q[5] / 2 + 0.4)
		p.things[q[0]].reach = 2.6
		add("d_label", q[1] + q[5] * 0.5 + 0.9, q[2] + q[5] / 2 + 1.8, 20, {}, {"id": "lab_" + q[0], "name": "A label", "look": {"shoe": "It's blank. Somebody's breathed on it, to see if that'd help.", "button": "It's blank. It's got a pin at each corner. Whatever it said, they meant it."}.get(q[0], "It's blank. You can see where it said \"PRICELESS\".")})
		p.things["lab_" + str(q[0])].reach = 1.6
		for k in 2: add("d_barrier", q[1] + [-1.0, 1.0][k] * (q[5] / 2 + 2.4), q[2] + 1.0, 90, {}, {"solid": true})
	add("d_plinth", EMPTY.x, EMPTY.z, 0, {"w": 4.4, "words": "..."}, {"id": "empty", "name": "The empty plinth", "solid": true, "look": "There's nothing on it. It's been swept."}); p.things["empty"].reach = 3.6
	add("d_bigkey", 84.0, 17.0, 0, {}, {"solid": true}); add("d_fork", 22.0, 24.0, 0, {}, {"solid": true, "s": 1.2})
	who("Kit", 72.0, 48.0, 40)
	being("The Attendant", 62.0, 43.6, 40, 1.3); p.things["@The Attendant"].reach = 2.0
	add("booth", 78.0, 46.0, 300, {}, {"solid": true})
	for i in 10: add("lamppost", [84, 70, 58, 42, 37, 62, 68, 30, 20, 86][i], [56, 53, 50, 49, 34, 30, 37, 52, 34, 38][i], 0, {}, {"solid": true})
	for i in 5: add("bench", [63, 44, 40, 80, 38][i], [20, 24, 37, 34, 52][i], [0, 0, 60, 0, 180][i], {}, {"solid": true})
	for i in 9: add(["flowerbed", "rock", "bush"][i % 3], [90, 74, 56, 42, 22, 42, 64, 86, 20][i], [58, 58, 56, 56, 50, 12, 10, 26, 32][i], i * 40, {}, {"solid": true})
	bed(64.0, 38.0, 0, "3a5a4c", true)
	sock(86.0, 10.0)
	_with = []
	_seen = 0
	_astray = null
	lines = {"@Kit": [[["Kit", "Do stand back. No, do come closer. No, do... just stand how you'd STAND."]]], "@The Attendant": [[["The Attendant", "No touching. No running. No sitting on ME."]]]}
	fixes = {"@The Attendant": {"spray": [["The Attendant", "My HINGES. Ohhh. Do the left."]], "duster": [["The Attendant", "I am ON DUTY. ...Under the seat. There."]]}, "@Kit": {"iron": [["Kit", "Is there a crease? Is it a good one? Leave it. It's part of the collection."]]}}


func nooks() -> Array: return [[72, 46, 6], [56, 46, 6], [40, 40, 6], [61, 28, 4]]


func after(id: String) -> void:
	if id.begins_with("museum_labels:"): _card(id.get_slice(":", 1).trim_prefix("lab_"))
	match id:
		"museum_tour": _rope()
		"museum_plinth":
			node("bed").visible = true
			var i := int(G.flags.get("museum_piece", 0))
			var n := add(["d_teacup", "d_globe", "d_letter"][i], EMPTY.x, EMPTY.z, 20, {}, {"s": 1.6 if i < 2 else 2.4})
			n.position.y = 1.4
			p.things["empty"].name = "The full plinth"
			p.things["empty"].look = "There's something on it. People keep coming back to look."
			if g.place != p and node("@The Attendant"): # you've been away, and it hasn't got up
				_seated = true
				var a := node("@The Attendant")
				a.position = SEAT
				a.rotation = Vector3(-0.32, atan2(EMPTY.x - SEAT.x, EMPTY.z - SEAT.z), 0)
				a.scale = Vector3(1.55, 0.95, 1.7)
				p.things["@The Attendant"].at = SEAT


func tick(dt: float) -> void:
	_t += dt
	if node("@The Attendant") and not _seated: node("@The Attendant").rotation.x = sin(_t * 1.2) * 0.03
	var fans: Array = _with.filter(func(f: Person) -> bool: return f != _astray)
	if _kit_comes(): fans = [p.folk["Kit"]]
	if _astray and is_instance_valid(_astray) and g.busy == 0 and not _found: _wander(dt)
	if fans.is_empty(): return
	if _trail.is_empty() or _trail[0].distance_to(you()) > 0.3: _trail.push_front(you())
	if _trail.size() > 60: _trail.resize(60)
	for i in fans.size(): # one behind another, and round things the way you went
		var f: Person = fans[i]
		if not is_instance_valid(f): continue
		var to := _behind(1.8 * (i + 1))
		var d := (to - f.position) * Vector3(1, 0, 1)
		if to != Vector3.INF and d.length() > 0.3 and you().distance_to(f.position) > 1.6 and g.busy == 0:
			f.position += d.normalized() * minf(d.length(), dt * clampf(d.length() * 2.4, 1.2, 12.0))
			f.position.y = p.floor_at(f.position)
			f.turn(atan2(d.x, d.z))
			f.speed = 3.0
		else: f.speed = 0.0
		p.things["@" + f.who].at = f.position


## Kit can't leave it alone, and comes round with you while you dust and write.
func _kit_comes() -> bool: return _with.is_empty() and G.step_id in ["museum_dust", "museum_labels"] and p.folk.has("Kit")


var _astray: Person # there's always one
var _found := false
var _lost := 0 # how many times it's happened
var _off := PackedVector3Array()
## Who goes off after which stop, where to, what's said to you about it, and what they say when you've come for them.
const STRAY := {1: ["Leon", Vector3(43.4, 0, 27.0), "Leon's gone. He's standing on the wrong side of a bench, looking at the back of it.", "\"It says 'made in Ohio',\" says Leon. \"I've BEEN there.\""],
	2: ["Mavis", Vector3(65.4, 0, 31.6), "You're one short. It's Mavis. She's found a lamppost, and she's asking it if it's warm enough.", "\"I was only seeing if it was real,\" says Mavis. \"It's as real as I am.\""],
	3: ["Pim", Vector3(45.0, 0, 46.8), "No Pim. There's a sign that says DO NOT TOUCH, and Pim's touching it.", "\"It didn't say WHY,\" says Pim."]}


func _go_astray(n: int) -> void:
	if not STRAY.has(n): return
	var q: Array = STRAY[n]
	_astray = p.folk[q[0]]
	_found = false
	_lost = n
	_off = p.path(_astray.position, p.nearest_free(q[1]))
	g.bark(q[2])
	g.ui.goal("Go and get %s" % q[0], "There's always one.")


func _wander(dt: float) -> void:
	var f := _astray
	if _off.is_empty(): f.speed = 0.0
	else:
		var d := (_off[0] - f.position) * Vector3(1, 0, 1)
		if d.length() < 0.2: _off.remove_at(0)
		else:
			f.position += d.normalized() * minf(d.length(), dt * 5.0)
			f.position.y = p.floor_at(f.position)
			f.turn(atan2(d.x, d.z))
			f.speed = 3.0
	p.things["@" + f.who].at = f.position
	if f.position.distance_to(you()) < 2.2 and (_off.size() < 3 or g.robot):
		_found = true
		_astray = null
		g.bark(STRAY[_lost][3])
		Sound.play("chime", -10.0)
		g.story.show_goal()


## The place on your trail that's so far back.
func _behind(far: float) -> Vector3:
	for i in range(1, _trail.size()):
		var k := _trail[i].distance_to(_trail[i - 1])
		if k >= far: return _trail[i - 1].lerp(_trail[i], far / k)
		far -= k
	return Vector3.INF


func _kit(_id: String) -> void:
	g.cam(Vector3(50, 4, 26), 56.0)
	await g.talk(["Room 1's got a line barrier. There's nobody in it. You go up and down it anyway.", "Something's shining over the lawn. You bend back, and back. It's a spoon. Somebody's lit it from underneath."])
	g.cam_back()
	await g.talk([["Kit", "Welcome! Welcome. It's three dollars. It's free. I haven't decided."], ["You", "Is that a spoon?"], ["Kit", "THE spoon. Everybody's got the good silver somewhere, and there's a museum for that. But there's one spoon in the drawer that you always go for. You don't even know that you do it. And nobody's ever put up a PLAQUE."],
		"Kit's standing very straight. There's a rosette on. It says CURATOR.", ["Kit", "It's the shop, you see. They come in, and they want something to remember it BY. A globe. A card. And I sell them it. And I think, you were HERE. It was a Tuesday. You had egg on your tie. THAT'S what I'd keep."], ["Kit", "I open at eleven. The labels have blown clean, and nobody's dusted, and the attendant won't sit DOWN."]])


func _chair(_id: String) -> void:
	await g.talk([["The Attendant", "Halt. Bag."], ["You", "It's a cart."], ["The Attendant", "It's a big bag."], ["The Attendant", "All day, I stand here. A folding chair, in a museum. Do you know what they SAY to me? They say, \"Ooh, is this seat taken?\" I'm not a SEAT. I'm SECURITY."],
		["You", "Don't you ever sit down?"], ["The Attendant", "...How would I do that?"], "You both think about it.", ["The Attendant", "You'll want the feathers, for the big ones. Don't look up while you're doing it. You feel very small. It's lovely, but it slows you down."]])
	g.give_tool("duster", "For high things, and for things with a great deal of dignity.")


func _dust(id: String) -> void:
	Sound.play("flutter", -4.0)
	g.bark({"spoon": "You do as far as you can reach. The rest does itself, out of pride.", "shoe": "It wriggles. There's a toe in there somewhere, or the memory of one.", "cup": "There's no dust on it. It's never been put down long enough.", "button": "All four holes. You can hear somebody's coat."}[id])
	await g.wait(0.7)
	if id == "button" and g.robot == null: await _rolls(node(id))


## It's round, it's been polished, and nobody's holding it.
func _rolls(n: Node3D) -> void:
	var home := n.position
	var there := home + Vector3(1.0, -1.35, 5.4)
	var far := there + Vector3(17.0, 0, 0)
	var eye := Node3D.new() # it goes around, and the picture oughtn't to
	p.add_child(eye)
	eye.position = home
	g.cam(eye, 24.0)
	g.stage.shake = 0.3
	Sound.play("creak")
	var hop := func(k: float, a: Vector3, b: Vector3) -> void:
		eye.position = a.lerp(b, k)
		n.position = eye.position + Vector3(0, sin(k * PI) * 1.6, 0)
	var roll := func(k: float) -> void:
		eye.position = there.lerp(far, k)
		n.rotation.z = -(eye.position.x - there.x) / 2.6
		n.position = eye.position + Vector3(0, 2.7, 0) - Vector3(0, 2.7, 0).rotated(Vector3.BACK, n.rotation.z) # about its middle
	var t := n.create_tween()
	t.tween_method(hop.bind(home, there), 0.0, 1.0, 0.7)
	t.tween_callback(func() -> void:
		Sound.play("thud")
		Sound.play("roll")
		g.bark("Oh. It's OFF."))
	t.tween_method(roll, 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void: g.bark("\"NO RUNNING!\" says The Attendant. \"THAT INCLUDES ROLLING!\"", eye, 6.5))
	t.tween_interval(1.7)
	t.tween_callback(Sound.play.bind("roll", -6.0, 0.8))
	t.tween_method(roll, 1.0, 0.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(hop.bind(there, home), 0.0, 1.0, 0.7)
	t.tween_callback(Sound.play.bind("thud", -4.0))
	await t.finished
	n.rotation.z = 0.0
	n.position = home
	g.bark("It gets back up, and faces the front. It's trying to look as if it's been there since the thirties.")
	g.cam_back()
	eye.queue_free()


## What to say about a thing. There's one that's true, and two that are only correct.
const LABELS := {"spoon": ["It's a spoon. What does it say under it?", ["Stainless steel, 7 in.", "The one you always go for", "PRICELESS"], 1, [["Kit", "That's what it IS. It isn't what it's LIKE."], ["Kit", "That's it. That's the one. It's got a slightly bent neck, and you'd know it in the dark."], ["Kit", "That's what I had. Everybody read it, and nobody looked up."]]],
	"shoe": ["And the shoe?", ["Took him to work for seventeen years", "Shoe, left, brown", "Please do not try on"], 0, [["Kit", "And home again. Put \"and home again\"."], ["Kit", "I can see it's a SHOE."], ["Kit", "People will only try it on."]]],
	"cup": ["And the tea?", ["Beverage, hot", "Circa ten to four", "You were tired, and somebody made it for you"], 2, [["Kit", "I feel as if I've been told off."], ["Kit", "Closer. It IS about ten to four. But that's only when. It's not why."], ["Kit", "..."]]],
	"button": ["What about the button?", ["Kept, in case", "Button, origin unknown", "Not for sale"], 0, [["Kit", "In a jar. With all the others. In case of WHAT? Nobody knows. That's hope, that is. That's what hope LOOKS like."], ["Kit", "They'll walk straight past that. I nearly did."], ["Kit", "Gil's sent somebody around. He's asked what I'd take for it."]]]}


func _label(id: String) -> void:
	var q: Array = LABELS[id.trim_prefix("lab_")]
	var i := 0
	while true:
		i = await g.ask("You", q[0], q[1])
		await g.talk([q[3][i]])
		if i == q[2] or g.robot or await g.ask("You", "\"%s\". Is that what it says?" % q[1][i], ["That's what it says", "Try another"]) == 0: break
	G.flags["museum_l_" + id.trim_prefix("lab_")] = i
	Sound.play("paper", -4.0)
	after("museum_labels:" + id)
	g.bark(pick("card", ["You write it out in your best. It takes up the whole card.", "You do a border. It's only little dots, but they're your dots.", "The ink's wet. You blow on it. The card says thank you, in very small print.", "You underline it once. Twice would be showing off."]))


## The card, with what you put on it.
func _card(what: String) -> void:
	var i := int(G.flags.get("museum_l_" + what, LABELS[what][2]))
	var was: Dictionary = p.things.get("lab_" + what, {})
	if was.is_empty(): return
	var l: Array = [""]
	for w: String in str(LABELS[what][1][i]).split(" "):
		if l[-1].length() + w.length() > 17 and l[-1] != "": l.append(w)
		else: l[-1] = (l[-1] + " " + w).strip_edges()
	var at_: Vector3 = was.node.position
	was.node.visible = false
	var n := add("d_bigcard", at_.x, at_.z, 20, {"words": l}, {"free": true})
	was.node = n
	was.look = "It says, \"%s\". It's in your best writing." % LABELS[what][1][i]
	if g.robot == null and g.busy > 0:
		n.scale = Vector3.ONE * 0.1
		grow(n, 1.0, 0.5)


## What they make of what you put, in the order they come to them.
const ARGUE := {"spoon": [[["Leon", "Seven inches."], ["Mavis", "It never is. I've measured mine. I've measured it with a COOKIE."]], [["Flo", "\"The one you always go for\"."], ["Leon", "I don't have one."], ["Mavis", "You DO, dear. It's the one you've got in your top pocket."]], [["Pim", "What's \"priceless\"?"], ["Leon", "It's when they've lost the sticker."]]],
	"shoe": [[["Pim", "Seventeen YEARS? How far's that?"], ["Mavis", "There and back, dear."]], [["Leon", "\"Shoe, left, brown.\" Well, they've covered themselves."], ["Flo", "Where's the right one?"], "Nobody likes to say."], [["Pim", "I only want to put my HEAD in."], ["Flo", "It says please."]]],
	"cup": [[["Leon", "\"Beverage.\" My wife would've had something to say about \"beverage\"."], ["Mavis", "It's a cup of TEA."]], [["Mavis", "It is, you know. It's about ten to four."], ["Leon", "It's always about ten to four."], ["Pim", "Is that why I'm always HUNGRY?"]], [["Mavis", "Who made it?"], ["Leon", "It says. \"Somebody\"."], ["Mavis", "It's always somebody. I'd like to shake her hand."]]],
	"button": [[["Mavis", "In case of what?"], ["Leon", "In case of a shirt."]], [["Leon", "\"Origin unknown.\" That's what it says on MY file."], "Nobody asks."], [["Flo", "I wasn't going to buy it."], ["Pim", "How much ISN'T it for sale for?"]]]}


## The fifth one. They did it while nobody was looking.
func _rope() -> void:
	if node("kitcard"): return
	var k := BACK
	var f: Person = p.folk["Kit"]
	f.position = k
	f.turn(deg_to_rad(45), true)
	p.things["@Kit"].at = k
	for i in 2: add("d_barrier", k.x + [-1.5, 1.5][i], k.z, 90, {})
	add("d_bigcard", k.x + 2.4, k.z - 1.6, 20, {"words": ["THE ONE", "WHO ASKS IF", "YOU HAD A", "NICE TIME"]}, {"id": "kitcard", "name": "A card", "look": "It's in crayon. Under NICE TIME, there's a drawing of Kit. It's all smile."})


func _doors() -> void:
	if not _with.is_empty(): return
	for i in 4:
		var f := who(PARTY[i], 58.0 + i * 1.8, 45.0 + i, 40)
		p.things["@" + PARTY[i]].use = false
		_with.append(f)
	_seen = 0
	if G.did("museum_open"): return
	G.done("museum_open")
	Sound.play("ding")
	await g.talk([["The Attendant", "Doors OPEN. Single file. Leon, that's a double file. How are you DOING that?"], ["Kit", "They've come. There's four of them. There's four whole people. I can't... you do it. I'll stand at the back, and look as if I'm a member of the public."]])


func _stop() -> Vector3:
	if _astray and is_instance_valid(_astray): return p.nearest_free(_astray.position + Vector3(0.9, 0, 0.9))
	var q: Array = SHOWS[mini(_seen, 3)]
	return Vector3(q[1] - 1.0, 0, q[2] + q[5] / 2 + 3.4)


func _touring(dt: float) -> bool:
	if _with.is_empty(): _doors()
	if g.busy > 0: return false
	if _astray: return false
	if _seen >= 4: return true
	if you().distance_to(_stop()) < 2.4 and _with.all(func(f: Person) -> bool: return f.position.distance_to(you()) < 12.0): _hold += dt
	else: _hold = 0.0
	if _hold > (0.9 if g.robot == null else 0.0):
		_hold = 0.0
		_seen += 1
		_show(_seen - 1)
	return false


func _show(i: int) -> void:
	await _say(i)
	_go_astray(i + 1)


func _say(i: int) -> void:
	g.cam(node(SHOWS[i][0]), 26.0)
	await g.talk([[["Mavis", "Oh! We had that one. It's in my drawer NOW. It stirs lovely."], ["Mavis", "I've been eating with it for sixty years, dear, and I've never once said thank you."]],
		[["Leon", "My dad had those."], ["Leon", "Same crease. He'd sit on the stairs and do the laces. You'd hear it, and you'd know it was morning."], "He takes his hat off to it. He isn't wearing a hat."],
		[["Flo", "Who made it?"], ["You", "Who made yours?"], ["Flo", "..."], ["Flo", "My aunt. When I'd come in off the hill. She never said anything. She'd just put it by my HAND."]],
		[["Pim", "What did it come OFF?"], ["You", "Nobody knows."], ["Pim", "So it could be off ANYTHING. It could be off a PIRATE."], "Pim turns out a pocket. There's a button in it. Pim looks at it for quite a long time, and puts it back."]][i])
	var what: String = SHOWS[i][0]
	g.cam(node("lab_" + what), 13.0)
	await g.talk(ARGUE[what][int(G.flags.get("museum_l_" + what, LABELS[what][2]))])
	g.cam_back()


func _toured(_id: String) -> void:
	await g.talk(["They don't go home. They sit on the benches, and they talk to each other about spoons.", ["Kit", "They haven't bought ANYTHING."], ["You", "No."], ["Kit", "They haven't taken a single picture. They keep... look at them. They keep looking at each OTHER."]])
	await g.ui.fade(1.0, 0.25)
	_rope()
	g.put_you(BACK + Vector3(-1.9, 0, 1.5), 120)
	g._trail.clear()
	g.cart.position = BACK + Vector3(-4.0, 0, 3.4)
	for i in _with.size():
		var f: Person = _with[i]
		f.position = BACK + [Vector3(-2.9, 0, -0.6), Vector3(-1.9, 0, -2.0), Vector3(-4.6, 0, -0.6), Vector3(-3.6, 0, 0.8)][i]
		f.speed = 0.0
		f.turn(atan2(BACK.x - f.position.x, BACK.z - f.position.z), true)
		p.things["@" + f.who].at = f.position
	g.cam(BACK + Vector3(0.4, -0.8, -0.2), 10.0)
	await g.ui.fade(0.0, 0.25)
	Sound.play("flutter")
	await g.talk([["You", "Kit? You're roped off."], "There's a rope around Kit. It's the good one. There's a card, too. It's in crayon.", ["Kit", "I'm not... I'm only standing at the back. I'm a member of the PUBLIC."], ["Pim", "Shh. You're number FIVE."],
		"\"THE ONE WHO ASKS IF YOU HAD A NICE TIME,\" says the card. \"AND WAITS FOR YOU TO SAY.\"", ["Mavis", "We thought somebody ought to put one up, dear."], ["Kit", "..."], ["Kit", "They've spelled everything right."], "Flo leaves something by Kit's hand. It's a cup of tea. She doesn't say anything about it."])
	g.cam_back()


func _plinth(_id: String) -> void:
	await g.talk([["Kit", "That one's for here. For Yawning Gap. The last thing. I've had it empty for years."], ["Kit", "I tried the World's Largest Pillow. It looked like a pillow. I tried a yawn, in a jar. It was only a jar."], ["Kit", "It's waking up, isn't it? The one downstairs. And I thought, I'd better get something. Quick. In case it's all... in case we're only something that people REMEMBER."],
		["You", "What would they remember?"], ["Kit", "You tell me. You've been in all of the rooms."]])
	var i := await g.ask("You", "What goes on the plinth?", ["Bev's cup. The chipped one.", "A globe with nobody's name on it", "The first thing it asked for"])
	G.flags["museum_piece"] = i
	Sound.play("chime")
	await g.talk([["You don't have it with you. You've only got to think of it, though, and there it is. There's a bit of lipstick on the rim, and it's still warm."], ["You shake it, and set it down. It isn't a mesa in there. It's just the street, about four in the afternoon, with everybody on it."], ["It's a bit of ceiling. It says, \"1. A GLASS OF WATER, IF YOU'RE UP.\" It says it as if it's sorry to be a bother."]][i])
	after("museum_plinth")
	await g.talk([["Kit", "Oh."], ["Kit", "That isn't worth ANYTHING."], ["Kit", "Get the rope. Get the GOOD rope."], ["The Attendant", "If I might. If nobody minds. I'd like to look at that one sitting DOWN."]])
	await _sit_down()
	await g.talk(["Nobody knows how it does it. It just sort of leans, and sighs, and is a chair. It's got the best view in the house."])
	g.cam_back()


const SEAT := Vector3(56.2, 0, 34.6)
var _seated := false


## All day it stands there.
func _sit_down() -> void:
	var n := node("@The Attendant")
	if n == null or g.robot: return
	g.cam((SEAT + EMPTY) * 0.5 + Vector3(0, 0.8, 0), 12.0)
	_seated = true
	var from := n.position
	for k in 5: # it's never had to go anywhere
		var to := from.lerp(SEAT, (k + 1) / 5.0)
		var was := n.position
		var t := n.create_tween()
		t.tween_method(func(q: float) -> void: n.position = was.lerp(to, q) + Vector3.UP * sin(q * PI) * 0.45, 0.0, 1.0, 0.3)
		await t.finished
		Sound.play("clunk", -10.0, 0.9 + (k % 2) * 0.2)
	p.things["@The Attendant"].at = SEAT
	var d := EMPTY - SEAT
	var turn := n.create_tween()
	turn.tween_property(n, "rotation:y", atan2(d.x, d.z), 0.5).set_trans(Tween.TRANS_SINE)
	await turn.finished
	await g.wait(0.6)
	Sound.play("creak", -4.0, 0.7)
	var down := n.create_tween().set_parallel()
	down.tween_property(n, "rotation:x", -0.32, 1.3).set_trans(Tween.TRANS_SINE)
	down.tween_property(n, "scale", Vector3(1.55, 0.95, 1.7), 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await down.finished
	Sound.play("sleep", -8.0, 1.2)
	await g.wait(0.5)


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
