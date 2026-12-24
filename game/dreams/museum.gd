class_name Museum
extends Dream
## Room 1. Kit's got a museum. There's nothing special in it. That's what it's a museum of.

var _t := 0.0
var _with: Array = [] # who's on the tour
var _trail: Array[Vector3] = [] # where you've been, newest first, for them to come after you
var _seen := 0
var _hold := 0.0
const SHOWS := [["spoon", 26.0, 20.0, "d_bigspoonup", "SPOON", 9.0], ["shoe", 52.0, 16.0, "d_bigshoe", "SHOE", 11.0], ["cup", 76.0, 26.0, "d_bigcuptea", "CUP OF TEA", 9.0], ["button", 18.0, 44.0, "d_bigbutton", "BUTTON", 7.0]]
const PARTY := ["Mavis", "Leon", "Flo", "Pim"]
const EMPTY := Vector3(48.0, 0, 38.0)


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
		{"id": "tour", "goal": "Show them round", "sub": "They follow whoever's got the cart. Don't lose Leon.", "start": _doors, "live": _touring, "bot": func() -> Vector3: return _stop(), "arrow": func() -> Vector3: return _stop() + Vector3(0, 1.6, 0), "do": _toured},
		{"id": "plinth", "goal": "Look at the empty plinth", "sub": "There's one with nothing on. Kit keeps walking round it.", "at": "empty", "verb": "Have a look", "do": _plinth},
		{"id": "bed", "goal": "Make the bed", "sub": "It's an exhibit. You're allowed.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(98, 64, "48683e", 6, "7a86b0", 0.44, {"bg": Color("12304c"), "sun": Color("ffa45c"), "se": 1.0, "rot": Vector3(-26, 62, 0), "sat": 1.14}, "museum", 18.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 2}], ["bush", {}]]
	p.spots = {"in": Vector3(90, 0, 54)}
	for way: Array in [[90, 54, 50, 44], [50, 44, 26, 27], [50, 44, 52, 25], [50, 44, 76, 34], [50, 44, 22, 48]]:
		for i in 26:
			var k := i / 25.0
			p.mound(lerpf(way[0], way[2], k), lerpf(way[1], way[3], k) + sin(k * PI) * 1.6, 2.2, 0.0, Color("b89a6a"), 12)
	for q: Array in SHOWS:
		add("d_plinth", q[1], q[2], 0, {"w": q[5], "words": q[4]}, {"solid": true})
		var n := add(q[3], q[1], q[2], 0, {}, {"id": q[0], "name": "The " + str(q[4]).to_lower(), "fix": true, "free": true, "look": {"spoon": "It's a spoon. It's a very ordinary spoon. You could row to it.", "shoe": "It's a left. It's been re-heeled twice. It's magnificent.", "cup": "It's just been poured. It's always just been poured.", "button": "It came off something. Nobody knows what. Everybody's got one."}[q[0]]})
		n.position.y = 1.35
		p.things[q[0]].at = Vector3(q[1], 0, q[2] + q[5] / 2 + 0.4)
		p.things[q[0]].reach = 2.6
		add("d_label", q[1] + q[5] * 0.5 - 0.4, q[2] + q[5] / 2 + 1.8, 20, {}, {"id": "lab_" + q[0], "name": "A label", "look": "It's blank. You can see where it said \"PRICELESS\"."})
		p.things["lab_" + str(q[0])].reach = 1.6
		for k in 2: add("d_barrier", q[1] + [-1.0, 1.0][k] * (q[5] / 2 + 2.4), q[2] + 1.0, 90, {}, {"solid": true})
	add("d_plinth", EMPTY.x, EMPTY.z, 0, {"w": 4.4, "words": "..."}, {"id": "empty", "name": "The empty plinth", "solid": true, "look": "There's nothing on it. It's been swept."}); p.things["empty"].reach = 3.6
	add("d_bigkey", 88.0, 14.0, 0, {}, {"solid": true}); add("d_fork", 6.0, 20.0, 0, {}, {"solid": true, "s": 1.2})
	who("Kit", 80.0, 50.0, 40)
	being("The Attendant", 62.0, 46.0, 40, 1.3); p.things["@The Attendant"].reach = 2.0
	add("booth", 86.0, 48.0, 300, {}, {"solid": true})
	for i in 10: add("lamppost", [84, 70, 58, 42, 34, 62, 68, 30, 14, 92][i], [56, 53, 50, 48, 36, 30, 38, 52, 36, 42][i], 0, {}, {"solid": true})
	for i in 5: add("bench", [66, 44, 30, 84, 26][i], [22, 27, 35.6, 34, 54][i], [0, 0, 60, 0, 180][i], {}, {"solid": true})
	for i in 9: add(["flowerbed", "rock", "bush"][i % 3], [94, 74, 56, 38, 8, 40, 64, 92, 10][i], [58, 58, 57, 58, 54, 12, 10, 28, 32][i], i * 40, {}, {"solid": true})
	bed(64.0, 38.0, 0, "3a5a4c", true)
	sock(90.0, 9.0)
	_with = []
	_seen = 0
	lines = {"@Kit": [[["Kit", "Do stand back. No, do come closer. I can never decide."]]], "@The Attendant": [[["The Attendant", "No touching. No running. No sitting on ME."]]]}
	fixes = {"@The Attendant": {"spray": [["The Attendant", "My HINGES. Ohhh. Do the left."]], "duster": [["The Attendant", "I am ON DUTY. ...Under the seat. There."]]}, "@Kit": {"iron": [["Kit", "Is there a crease? Is it a good one? Leave it. It's part of the collection."]]}}


func nooks() -> Array: return [[78, 48, 7], [56, 46, 7], [32, 40, 7], [64, 26, 5]]


func after(id: String) -> void:
	match id:
		"museum_plinth":
			node("bed").visible = true
			var i := int(G.flags.get("museum_piece", 0))
			var n := add(["d_teacup", "d_globe", "d_letter"][i], EMPTY.x, EMPTY.z, 20, {}, {"s": 1.6 if i < 2 else 2.4})
			n.position.y = 1.4


func tick(dt: float) -> void:
	_t += dt
	if node("@The Attendant"): node("@The Attendant").rotation.x = sin(_t * 1.2) * 0.03
	if _with.is_empty(): return
	if _trail.is_empty() or _trail[0].distance_to(you()) > 0.3: _trail.push_front(you())
	if _trail.size() > 60: _trail.resize(60)
	for i in _with.size(): # one behind another, and round things the way you went
		var f: Person = _with[i]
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


## The place on your trail that's so far back.
func _behind(far: float) -> Vector3:
	for i in range(1, _trail.size()):
		var k := _trail[i].distance_to(_trail[i - 1])
		if k >= far: return _trail[i - 1].lerp(_trail[i], far / k)
		far -= k
	return Vector3.INF


func _kit(_id: String) -> void:
	g.cam(Vector3(50, 4, 26), 56.0)
	await g.talk(["Room 1's got a line barrier. There's nobody in it. You go up and down it anyway.", "It's a park, at sundown. There's a spoon as tall as a church. Somebody's lit it from underneath."])
	g.cam_back()
	await g.talk([["Kit", "Welcome! Welcome. It's three dollars. It's free. I haven't decided."], ["You", "Is that a spoon?"], ["Kit", "THE spoon. Everybody's got the good silver somewhere, and there's a museum for that. But there's one spoon in the drawer that you always go for. You don't even know that you do it. And nobody's ever put up a PLAQUE."],
		"Kit's standing very straight. There's a rosette on. It says CURATOR.", ["Kit", "It's the shop, you see. They come in, and they want something to remember it BY. A globe. A card. And I sell them it. And I think, you were HERE. It was a Tuesday. You had egg on your tie. THAT'S what I'd keep."], ["Kit", "I open at eleven. The labels have blown clean, and nobody's dusted, and the attendant won't sit DOWN."]])


func _chair(_id: String) -> void:
	await g.talk([["The Attendant", "Halt. Bag."], ["You", "It's a cart."], ["The Attendant", "It's a big bag."], ["The Attendant", "Forty years I've stood here. A folding chair, in a museum. Do you know what they SAY to me? They say, \"Ooh, is this seat taken?\" I'm not a SEAT. I'm SECURITY."],
		["You", "Don't you ever sit down?"], ["The Attendant", "...How would I do that?"], "You both think about it.", ["The Attendant", "You'll want the feathers, for the big ones. Don't look up while you're doing it. You feel very small. It's lovely, but it slows you down."]])
	g.give_tool("duster", "For high things, and for things with a great deal of dignity.")


func _dust(id: String) -> void:
	Sound.play("flutter", -4.0)
	g.bark({"spoon": "You do as far as you can reach. The rest does itself, out of pride.", "shoe": "It wriggles. There's a toe in there somewhere, or the memory of one.", "cup": "There's no dust on it. It's never been put down long enough.", "button": "All four holes. You can hear somebody's coat."}[id])
	await g.wait(0.7)


## What to say about a thing. There's one that's true, and two that are only correct.
const LABELS := {"spoon": ["It's a spoon. What does it say under it?", ["Stainless steel, 7 in.", "The one you always go for", "PRICELESS"], 1, [["Kit", "That's what it IS. It isn't what it's LIKE."], ["Kit", "That's it. That's the one. It's got a slightly bent neck, and you'd know it in the dark."], ["Kit", "That's what I had. Everybody read it, and nobody looked up."]]],
	"shoe": ["And the shoe?", ["Took him to work for nineteen years", "Shoe, left, brown", "Please do not try on"], 0, [["Kit", "And home again. Put \"and home again\"."], ["Kit", "I can see it's a SHOE."], ["Kit", "People will only try it on."]]],
	"cup": ["And the tea?", ["Beverage, hot", "Circa ten to four", "You were tired, and somebody made it for you"], 2, [["Kit", "I feel as if I've been told off."], ["Kit", "Closer. It IS about ten to four. But that's only when. It's not why."], ["Kit", "..."]]],
	"button": ["What about the button?", ["Kept, in case", "Button, origin unknown", "Not for sale"], 0, [["Kit", "In a jar. With all the others. In case of WHAT? Nobody knows. That's hope, that is. That's what hope LOOKS like."], ["Kit", "They'll walk straight past that. I nearly did."], ["Kit", "Gil's sent somebody round. He's asked what I'd take for it."]]]}


func _label(id: String) -> void:
	var q: Array = LABELS[id.trim_prefix("lab_")]
	var tries := 0
	while true:
		var i := await g.ask("You", q[0], q[1])
		await g.talk([q[3][i]])
		tries += 1
		if i == q[2] or tries > 3: break
	Sound.play("paper", -4.0)
	g.bark(pick("card", ["You write it out in your best. It takes up the whole card.", "You do a border. It's only little dots, but they're your dots.", "The ink's wet. You blow on it. The card says thank you, in very small print.", "You underline it once. Twice would be showing off."]))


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
	var q: Array = SHOWS[mini(_seen, 3)]
	return Vector3(q[1] - 1.0, 0, q[2] + q[5] / 2 + 3.4)


func _touring(dt: float) -> bool:
	if _with.is_empty(): _doors()
	if g.busy > 0: return false
	if _seen >= 4: return true
	if you().distance_to(_stop()) < 2.4 and _with.all(func(f: Person) -> bool: return f.position.distance_to(you()) < 12.0): _hold += dt
	else: _hold = 0.0
	if _hold > (0.9 if g.robot == null else 0.0):
		_hold = 0.0
		_seen += 1
		_say(_seen - 1)
	return false


func _say(i: int) -> void:
	g.cam(node(SHOWS[i][0]), 26.0)
	await g.talk([[["Mavis", "Oh! We had that one. It's in my drawer NOW. It stirs lovely."], ["Mavis", "I've been eating with it for fifty years, dear, and I've never once said thank you."]],
		[["Leon", "My dad had those."], ["Leon", "Same crease. He'd sit on the stairs and do the laces. You'd hear it, and you'd know it was morning."], "He takes his hat off to it. He isn't wearing a hat."],
		[["Flo", "Who made it?"], ["You", "Who made yours?"], ["Flo", "..."], ["Flo", "My aunt. When I'd come in off the hill. She never said anything. She'd just put it by my HAND."]],
		[["Pim", "What did it come OFF?"], ["You", "Nobody knows."], ["Pim", "So it could be off ANYTHING. It could be off a PIRATE."], "Pim turns out a pocket. There's a button in it. Pim looks at it for quite a long time, and puts it back."]][i])
	g.cam_back()


func _toured(_id: String) -> void:
	await g.talk(["They don't go home. They sit on the benches, and they talk to each other about spoons.", ["Kit", "They haven't bought ANYTHING."], ["You", "No."], ["Kit", "They haven't taken a single picture. They keep... look at them. They keep looking at each OTHER."]])


func _plinth(_id: String) -> void:
	await g.talk([["Kit", "That one's for here. For Yawning Gap. The last thing. I've had it empty for years."], ["Kit", "I tried the World's Largest Pillow. It looked like a pillow. I tried a yawn, in a jar. It was only a jar."], ["Kit", "It's waking up, isn't it? The one downstairs. And I thought, I'd better get something. Quick. In case it's all... in case we're only something that people REMEMBER."],
		["You", "What would they remember?"], ["Kit", "You tell me. You've been in all of the rooms."]])
	var i := await g.ask("You", "What goes on the plinth?", ["Bev's cup. The chipped one.", "A globe with nobody's name on it", "The first thing it asked for"])
	G.flags["museum_piece"] = i
	Sound.play("chime")
	await g.talk([["You haven't got it with you. You've only got to think of it, though, and there it is. There's a bit of lipstick on the rim, and it's still warm."], ["You shake it, and set it down. It isn't a mesa in there. It's just the street, about four in the afternoon, with everybody on it."], ["It's a bit of ceiling. It says, \"1. A GLASS OF WATER, IF YOU'RE UP.\" It says it as if it's sorry to be a bother."]][i])
	after("museum_plinth")
	await g.talk([["Kit", "Oh."], ["Kit", "That isn't worth ANYTHING."], ["Kit", "Get the rope. Get the GOOD rope."], ["The Attendant", "If I might. If nobody minds. I'd like to look at that one sitting DOWN."], "Nobody knows how it does it. It just sort of leans, and sighs, and is a chair. It's got the best view in the house."])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
