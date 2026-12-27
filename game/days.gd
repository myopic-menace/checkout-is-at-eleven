class_name Days
extends RefCounted
## The first three days in Yawning Gap: the steps between the dreams, what's in the paper, and what everybody has to say.

var g: Game
var s: Story:
	set(to):
		s = to
		hallway.s = to
var hallway := Hallway.new() # what happens in the night


func steps() -> Array:
	var out: Array = []
	# ------------------------------------------------ day one
	out += [
		{"id": "hello", "day": 1, "hour": 7.2, "auto": true, "do": _hello},
		{"id": "maureen", "goal": "Start your new job", "sub": "The lobby's on the far side of the motel.", "at": "@Maureen", "told": true, "hour": 7.4, "do": _maureen},
		{"id": "cart", "goal": "Fetch your cart", "sub": "It's outside the laundry, by the wall.", "at": "newcart", "told": true, "verb": "Take the cart", "start": _cart_out, "do": _cart},
		{"id": "room5", "goal": "Clean Room 5", "sub": "First door on the long side. The card says NO SYRUP LEFT.", "at": "door5", "verb": "Go in", "cart": true, "hour": 8.0, "do": _enter.bind("breakfast", "The Big Breakfast")}]
	out += _dream("breakfast")
	out += [
		{"id": "harlan", "goal": "See Harlan off", "sub": "He's got the keys in his hand, and he's just holding them.", "at": "@Harlan", "cart": true, "day": 1, "hour": 11.0, "do": _harlan},
		{"id": "room7", "goal": "Clean Room 7", "sub": "Bring something for a dog, says the card on the door.", "at": "door7", "verb": "Go in", "cart": true, "hour": 8.5, "do": _enter.bind("dog", "The Good Boy")}]
	out += _dream("dog")
	out += [
		{"id": "biscuit", "goal": "Check Biscuit out", "sub": "He's packed. It didn't take long.", "at": "@Biscuit", "cart": true, "day": 1, "hour": 11.0, "do": _biscuit},
		{"id": "why", "goal": "Ask why everybody dreams here", "sub": "Bev, Gil and Dr. Lindqvist. They'll all know. That's the trouble.", "at": ["@Bev", "@Gil", "@Dr. Lindqvist"], "hour": 14.0, "do": _why},
		{"id": "theory", "goal": "Tell Pim why everybody dreams here", "sub": "It's for the front page. You only get the one.", "at": "@Pim", "hour": 16.0, "do": _theory},
		{"id": "otis", "goal": "Find out where you're sleeping", "sub": "Ask Otis. He has the desk in the evenings.", "at": "@Otis", "hour": 20.5, "do": _otis},
		{"id": "sleep1", "goal": "Go to bed", "sub": "Room 0, behind the lobby.", "at": "yourbed", "verb": "Go to sleep", "do": _sleep},
		{"id": "hall1", "place": "hall", "goal": "Find your way back", "sub": "You were in bed a minute ago. You were pretty sure of that.", "at": "door11", "verb": "Try the door", "do": _hall1},
		# ------------------------------------------------ day two
		{"id": "two", "goal": "Tell Maureen about the hallway", "sub": "There was one last night. She'll say there wasn't.", "at": "@Maureen", "day": 2, "hour": 7.5, "spot": "bed", "start": _morning.bind("Day two", "Delicates"), "do": _two},
		{"id": "room2", "goal": "Clean Room 2", "sub": "On the short side. The card says STILL DAMP.", "at": "door2", "verb": "Go in", "cart": true, "hour": 8.0, "do": _enter.bind("laundry", "Laundry Night")}]
	out += _dream("laundry")
	out += [
		{"id": "abara", "goal": "See Professor Abara off", "sub": "There's a professor on the walk, holding one sock.", "at": "@Professor Abara", "cart": true, "day": 2, "hour": 11.0, "do": _abara},
		{"id": "room9", "goal": "Clean Room 9", "sub": "Please have your ticket ready.", "at": "door9", "verb": "Go in", "cart": true, "hour": 8.5, "do": _enter.bind("luggage", "Lost Luggage")}]
	out += _dream("luggage")
	out += [
		{"id": "odette", "goal": "See Odette off", "sub": "She's got one ear to the ground. It's about an earring.", "at": "@Odette", "cart": true, "day": 2, "hour": 11.0, "do": _odette},
		{"id": "linda", "goal": "Help Dr. Lindqvist", "sub": "She's in the clinic, looking at the needles.", "at": "@Dr. Lindqvist", "hour": 14.5, "do": _linda},
		{"id": "measure", "goal": "Listen to the ground", "sub": "The pool, the wall by Room 12, and the edge.", "at": ["pool", "icebox", "look"], "verb": "Listen", "do": _measure},
		{"id": "breath", "goal": "Tell Dr. Lindqvist", "sub": "She's going to want to sit down.", "at": "@Dr. Lindqvist", "do": _breath},
		{"id": "book", "goal": "Look in the old register", "sub": "It's on the desk in the lobby. Who was here before the dreams?", "at": "register", "verb": "Read it", "hour": 20.5, "do": _book},
		{"id": "sleep2", "goal": "Go to bed", "sub": "Otis says to sleep tight. He says it like you might not.", "at": "yourbed", "verb": "Go to sleep", "do": _sleep},
		{"id": "hall2", "place": "hall", "goal": "Follow the humming", "sub": "It's stopped at a door. It hasn't stopped humming.", "at": "door11", "verb": "Knock", "do": _hall2},
		# ------------------------------------------------ day three
		{"id": "three", "goal": "Show Maureen the slip", "sub": "It came out from under Room 11's door. It says sorry.", "at": "@Maureen", "day": 3, "hour": 7.5, "spot": "bed", "start": _morning.bind("Day three", "Do not disturb"), "do": _three},
		{"id": "room3", "goal": "Clean Room 3", "sub": "It's for you.", "at": "door3", "verb": "Go in", "cart": true, "hour": 8.0, "do": _enter.bind("phones", "Missed Calls")}]
	out += _dream("phones")
	out += [
		{"id": "theo", "goal": "See Theo off", "sub": "He's just come off the phone. Somebody's been nice to him.", "at": "@Theo", "cart": true, "day": 3, "hour": 11.0, "do": _theo},
		{"id": "room12", "goal": "Clean Room 12", "sub": "Places, please.", "at": "door12", "verb": "Go in", "cart": true, "hour": 8.5, "do": _enter.bind("opera", "Opening Night")}]
	out += _dream("opera")
	out += [
		{"id": "iggy", "goal": "See Iggy off", "sub": "He's taking a bow. There's nobody there. It doesn't seem to matter.", "at": "@Iggy", "cart": true, "day": 3, "hour": 11.0, "do": _iggy},
		{"id": "yawns", "goal": "Find out what's going around", "sub": "Ask Bev, Lou and Pim. The whole town's at it.", "at": ["@Bev", "@Lou", "@Pim"], "hour": 15.0, "do": _yawns},
		{"id": "ask", "goal": "Ask Maureen about Room 11", "sub": "She's gone out to look at the edge of town.", "at": "@Maureen", "hour": 19.4, "do": _ask11},
		{"id": "sleep3", "goal": "Go to bed", "sub": "You know what's coming. You brush your teeth anyway.", "at": "yourbed", "verb": "Go to sleep", "hour": 21.0, "do": _sleep},
		{"id": "hall3", "place": "hall", "goal": "Room 11", "sub": "It's only a door. You do doors.", "at": "door11", "verb": "Go in", "do": _hall3},
		{"id": "eleven", "place": "eleven", "goal": "Say hello", "sub": "It's been waiting a lot longer than you have.", "start": _look_up, "at": "note", "verb": "Read it", "do": _eleven}]
	return hallway.weave(out + s.week.steps())


func _dream(k: String) -> Array:
	var l: Array = s.dreams[k].steps()
	for st: Dictionary in l:
		st.place = "dream_" + k
		st.id = k + "_" + st.id
	return l


## Guests who are here today and gone tomorrow. An empty list says they've left.
func guests() -> Dictionary:
	var here := {"Harlan": [], "Biscuit": [], "Professor Abara": [], "Odette": [], "Theo": [], "Iggy": []}
	match G.step_id:
		"cart": here.Doris = [66.6, 18.5, 280]
		"harlan": here.Harlan = [42.6, 33.6, 45]
		"biscuit": here.Biscuit = [24.0, 16.0, 45]
		"abara": here["Professor Abara"] = [15.2, 25.0, 60]
		"odette": here.Odette = [34.0, 15.6, 30, "listen"]
		"theo": here.Theo = [15.2, 19.4, 60]
		"iggy": here.Iggy = [41.4, 17.0, 30, "bow"]
		"why", "linda", "breath": here["Dr. Lindqvist"] = [83.0, 12.4, 0] # where her chair is
		"measure": here["Dr. Lindqvist"] = Company.HERS # she said she'd sit there and be excited
		"yawns": here.Mae = [68.4, 27.0, 0, "sleepwalk"]
		"ask": here.Maureen = [90.2, 33.4, 90]
	s.week.guests(here)
	s.later.guests(here)
	s.staff.guests(here)
	s.finale.guests(here)
	hallway.in_town()
	_packed(G.step_id == "biscuit")
	return here


## Everything he's got, next to him.
func _packed(there: bool) -> void:
	var p := s.town.p
	if there == p.things.has("packed"): return
	if there: p.put("suitcase", 24.9, 15.3, 30, {}, {"id": "packed", "name": "A very small suitcase", "free": true, "s": 0.6, "look": "It's got a ball in it."})
	else: p.remove("packed")


func _enter(_id: String, key: String, named: String) -> void:
	Sound.play("key")
	await g.go("dream_" + key, "in", 225.0, key, ["Room %d" % s.dreams[key].room, named])


## Back outside, at eleven.
func out_of(key: String) -> void:
	await g.go("town", "door%d" % s.dreams[key].room, 20.0)


func _morning(big: String, small: String) -> void:
	if G.did("saw_" + big): return
	G.done("saw_" + big)
	g.busy += 1
	g.ui.black.color = Color.BLACK
	await g.ui.title(big, small, 0.05 if g.robot else 2.2, Art.pic("view-" + {"Day two": "edge", "Day three": "gift-shop", "Day four": "overlook", "Day five": "diner", "Day six": "main-street",
		"Day seven": "lobby", "Day eight": "laundry-room", "Day nine": "edge", "Day ten": "gift-shop", "Day eleven": "overlook", "Day twelve": "diner", "Day thirteen": "main-street", "Day fourteen": "edge", "Day fifteen": "overlook"}.get(big, "night")))
	await g.ui.fade(0.0, 0.5)
	g.busy -= 1


# ---------------------------------------------------------------- day one

func _hello(_id: String) -> void:
	await g.go("town", "in", 45.0, "overlook", ["Day one", "Yawning Gap"])
	await _bus()
	var pim := s.town.p.person("Pim", 16.0, 42.4, 270)
	g.cam(pim, 8.5)
	await g.walk(pim, Vector3(12.6, 0, 42.2), 4.2, 270)
	await g.talk([["Pim", "You got off the bus! Nobody gets off the bus. People get off the bus, but not like that."], ["Pim", "You're the new housekeeper. I can tell. Tourists look at the mesas first. You looked at the gutters."],
		["Pim", "I'm Pim. I do the paper. I write it and print it and deliver it, and I'm the weather."],
		["Pim", "Maureen's in the lobby. It's that way, past the pool. Mind the Gap!"]])
	g.cam_back()
	_off(pim)


## It doesn't stop here. It slows down.
func _bus() -> void:
	var t := s.town.p
	var bus := t.put("bus", 12.6, 47.6, 270, {}, {"free": true})
	bus.set_meta("always", true)
	g.cam(Vector3(13.5, 0, 44.4), 12.5)
	while g.ui.view.modulate.a > 0.05 and is_instance_valid(bus): await g.get_tree().process_frame # the picture's still up
	if not is_instance_valid(bus): return
	var him := t.person("The Driver", g.you.position.x - 1.15, g.you.position.z + 0.15, 90) # down off it, or he'd be a voice behind a bus
	him.set_meta("always", true)
	him.face_to(g.you.position)
	g.you.face_to(him.position)
	await g.talk([["The Driver", "Yawning Gap. You're sure?"], ["You", "I've got a job here."], ["The Driver", "I'm not turning the engine off. I shut my eyes at this stop once, just while a lady found her change."],
		["The Driver", "I was a lighthouse for forty years. I had a wife."], ["You", "...What happened?"], ["The Driver", "She found her change."]])
	if is_instance_valid(him): await g.walk(him, Vector3(him.position.x, 0, 45.6), 3.4) # round behind it, and in
	t.drop("The Driver")
	Sound.play("door", -6.0, 0.7)
	if not is_instance_valid(bus): return
	if g.robot == null:
		var out := bus.create_tween()
		out.tween_property(bus, "position:x", -24.0, 3.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await g.wait(1.6)
	if is_instance_valid(bus): bus.queue_free()


## All the way to wherever they'd be at this time of day, on their own two feet.
func _off(who: Person) -> void:
	who.set_meta("going", true)
	var q: Array = Town.SPOTS.Pim.am
	await g.walk(who, Vector3(q[0], 0, q[1]), 4.5, q[2])
	if is_instance_valid(who): who.remove_meta("going")


func _maureen(_id: String) -> void:
	await g.talk([["Maureen", "There you are. %s, isn't it. I'm Maureen, I'm the manager. My mother was the manager. It goes back." % G.called],
		["Maureen", "Guests come here to dream. We advertise it. Trouble is, a really good one doesn't fit in a head. It gets out. By morning it's all over the room."],
		["Maureen", "So you go in, you find what's bothering it, you put it right, you make the bed. Then the guest wakes up and has the rest of their life. Tips are yours."],
		["Maureen", "One rule. Checkout is at eleven."], ["You", "What happens at eleven?"], ["Maureen", "Checkout."], ["Maureen", "Don't look so worried, the clock's very good about it. It waits till you're done. It always has."],
		["You", "What happened to the last housekeeper?"], ["Maureen", "Sat down."], ["You", "...Is that all?"], "She's gone back to her paperwork. She's got it upside down.",
		["Maureen", "Your cart's outside the laundry. Start with Room 5. He's a truck driver. %s" % ("Keep the apron on." if G.looks.has("apron") else "I'd wear an apron.")]])
	g.give("key5")


func _cart_out() -> void:
	if s.town.p and not s.town.p.things.has("newcart"): s.town.add("d_cart", 63.4, 19.0, 20, {}, {"id": "newcart", "name": "The cart", "free": true})


func _cart(_id: String) -> void:
	await g.talk(["A cart. Towels, soap, a small moon somebody left, and one wheel with a mind of its own.", _nudge, ["The Cart", "(squeak)"], "It's following you. You haven't touched it.", ["Doris", "Oh, it likes you! It's been sulking since June."],
		"There's a notepad on it, on a string. \"TO WHOEVER'S NEXT. Things that nobody's going to tell you.\"", "\"1. Never sit down.\"", "It's in pencil. The rest of the pad's been torn off."])
	hallway.found(1)
	var was: Vector3 = s.town.p.things["newcart"].node.position
	var way: float = s.town.p.things["newcart"].node.rotation.y
	s.town.p.remove("newcart")
	g.give_tool("vacuum", "For steam, fog, weather and crumbs.")
	g.put_you(g.you.position, rad_to_deg(g.you.rotation.y))
	g.cart.position = was
	g.cart.rotation.y = way


## A bit nearer, by itself.
func _nudge() -> void:
	var n: Node3D = s.town.p.things["newcart"].node
	Sound.play("squeak", -6.0)
	if g.robot: return
	var d := (g.you.position - n.position) * Vector3(1, 0, 1)
	if d.length() > 1.5: await n.create_tween().tween_property(n, "position", n.position + d.normalized() * (d.length() - 1.3), 0.7).set_trans(Tween.TRANS_SINE).finished


func _harlan(_id: String) -> void:
	await g.talk([["Harlan", "Morning! I had the strangest... no. It's gone. There was a hill."], ["Harlan", "I feel like I've eaten, though. I feel like I've eaten for about a year."], ["You", "Sleep well?"], ["Harlan", "Like something that sleeps. I'm not even in a hurry. I'm always in a hurry. What is that?"],
		["Harlan", "Here, this was on my pillow. It's hovering. I reckon it's yours."]])
	g.give("egg")
	g.tip(8.5)
	g.postcard()
	await g.talk([["Harlan", "I keep thinking about a duck."], ["You", "What sort of a duck?"], ["Harlan", "Burnt."], "He thinks about it some more.", ["Harlan", "I'm going to go sit in the truck a minute, and make a call. I don't know what I'm going to say. I'm going to open with the duck."], "Room 7 is next. There's a card on the door, in very bad handwriting."])
	g.give("key7")
	if s.fixup.first(): g.ui.toast("Walt's got an idea for that tip", "He's by the ice machine.", UI.PINK)


func _biscuit(_id: String) -> void:
	await g.talk([["Biscuit", "Woof."], "Biscuit is guarding a very small suitcase. The suitcase has a ball in it. That's all that's in it.", ["Biscuit", "(He puts something at your feet and looks at you as if it were a car.)"]])
	g.give("pear")
	g.tip(0.35)
	g.postcard()
	await g.talk(["Thirty-five cents, and a cookie. He's signed the register. It's mostly nose.", _wagon, "A station wagon pulls up. Two enormous boots get out. Well. Ordinary boots.", ["Biscuit", "!!!!!!"], _homeward, "He doesn't look back once. That's how you know it went well.", s.town.company.come.bind("Pim"),
		["Pim", "Two rooms, and it's not even lunch! Quick, then, while you're new. Why does everybody here dream?"], ["You", "I only got here this morning."], ["Pim", "That's what I mean! You haven't made your mind up! Ask Bev. Ask Gil. Ask Dr. Lindqvist. It's for the front page. So far it's only got a front."]])
	g.cam_back()
	G.hour = 14.0


var _car: Node3D

## In off the road, and up between the parked ones and the pool.
func _wagon() -> void:
	if g.robot: return
	var t := s.town.p
	_car = t.put("car", 20.3, 42.0, 180, {"c": "6a7a5a"}, {"free": true})
	_car.set_meta("always", true)
	g.cam(Vector3(22.4, 0, 20.6), 16.5)
	await _car.create_tween().tween_property(_car, "position:z", 25.0, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).finished
	Sound.play("door", -8.0, 0.8)
	t.person("Mr. Alvarez", 21.8, 24.6, 20).set_meta("always", true)


## The fastest anybody's ever checked out.
func _homeward() -> void:
	var t := s.town.p
	if g.robot or not is_instance_valid(_car) or not t.things.has("@Biscuit"): return
	var n: Node3D = t.things["@Biscuit"].node
	var from := n.position
	var to := Vector3(22.3, 0, 23.4)
	n.rotation.y = atan2(to.x - from.x, to.z - from.z)
	Sound.play("boing", -8.0, 1.4)
	await _hops(n, from, to, 1.1, 4)
	await _hops(n, to, to, 0.9, 3) # and again, on the spot
	if not is_instance_valid(_car): return
	Sound.play("door", -8.0, 0.8)
	t.drop("Mr. Alvarez")
	if is_instance_valid(n): n.visible = false
	t.remove("packed")
	var out := _car.create_tween()
	out.tween_interval(0.5)
	out.tween_property(_car, "position:z", 44.0, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	out.tween_callback(_car.queue_free)


func _hops(n: Node3D, from: Vector3, to: Vector3, secs: float, times: int) -> void:
	await n.create_tween().tween_method(func(k: float) -> void: n.position = from.lerp(to, k) + Vector3(0, absf(sin(k * PI * times)) * 0.45, 0), 0.0, 1.0, secs).finished


func _why(id: String) -> void:
	match id:
		"@Bev":
			await g.talk([["Bev", "Why does everybody dream here? It's the water, hon. Comes up warm. I make the coffee with it."], ["Bev", "Don't take my word for it. There's a glass. Fill it to the line, and then don't touch it."]])
			await g.play(Theory.new({"which": "water"}))
			await g.talk([["You", "It's going up and down."], ["Bev", "It does that. My grandmother said don't drink it after nine. My grandmother also married a man she'd only met asleep."], ["Bev", "Have a look at the menu while you're in. What you eat out here, you're still full of in there."]])
		"@Gil":
			await g.talk([["Gil", "The dreams? Pillows. It's my pillows. Stuffed with local air! Twelve dollars. Fourteen with the case. The case is where the air is."], ["Gil", "Only that one's got out. It's been out since Tuesday. You're housekeeping. Get it back in."]])
			await g.play(Theory.new({"which": "pillow"}))
			await g.talk([["You", "What did people dream on before you?"], ["Gil", "Rolled-up coats. Terrible. All their dreams had buttons."]])
		"@Dr. Lindqvist":
			await g.talk([["Dr. Lindqvist", "Ah, the staff! I have been measuring for eleven years, and nobody in this town will tell me the same reason twice."], ["Dr. Lindqvist", "Water. Pillows. The child with the newspaper says ghosts, but the child with the newspaper says it about parking."],
				["Dr. Lindqvist", "I have only this. When one person here falls asleep, the next one falls asleep faster. And the next, faster than that. It goes down the street like gossip."], ["Dr. Lindqvist", "Sit in my chair. I will drop off. You will not."]])
			await g.play(Theory.new({"which": "chair"}))
			await g.talk([["Dr. Lindqvist", "...What time is it?"], ["You", "I don't know. I was asleep."], ["Dr. Lindqvist", "You see?"], ["You", "So who goes first?"], ["Dr. Lindqvist", "I have checked. I have checked for eleven years. Nobody goes first."], s.town.company.her_chair, ["Dr. Lindqvist", "...I have had to sit down."]])


## Whose reason goes in the paper. It's nobody's, as it turns out, but everybody's got something to say about it.
const FRONT := ["IT'S THE WATER, SAYS HOUSEKEEPER. Diner runs out of cups.", "IT'S THE PILLOWS, SAYS HOUSEKEEPER. Pillow man asks for forty copies, and a frame.", "IT GOES AROUND LIKE GOSSIP, SAYS HOUSEKEEPER. Town hurt. Town had heard by ten.", "NOBODY KNOWS, SAYS HOUSEKEEPER. Town relieved. \"We thought it was only us.\""]
const SORRY := ["CORRECTION. We said it was the water. It's a good deal bigger than that. We'd like to apologize to the water.", "CORRECTION. We said it was the pillows. It was who was on them. The pillows have been very good about it.", "CORRECTION. We said it goes around like gossip. It does. We'd only not said who started it.", "CORRECTION. We said nobody knows. Everybody knows now. It was nicer when it was a secret, so please don't mention it."]
const NEXT := {"Bev": ["\"It's the water.\" I've had eleven people in since six, hon, and they all want it neat.", "Pillows. Pillows. Your coffee's on the house, hon, but I want you to know that it's read the paper.", "Like gossip, is it? I wouldn't know, hon. Nell told me you'd said it before you'd said it.", "\"Nobody knows.\" Well, I do, hon. It's the water."],
	"Gil": ["Water! Fine. I've stood a bowl of it next to the pillows. Thirteen dollars.", "Did you see it? It's framed. It's got its own light. The light was twelve bucks.", "If it goes around, then it goes around on a pillow. I've done a sign.", "\"Nobody knows.\" That's not a no. I've put that on the sign. \"THAT'S NOT A NO.\""],
	"Dr. Lindqvist": ["I have tested the water. It is water. I drank the rest of it, and I had a lovely afternoon.", "I have bought a pillow. It is for science. ...It is an excellent pillow.", "You have quoted me! In a newspaper! I have sent it to my mother.", "\"Nobody knows.\" It is the best paper that has come out of this town, and I did not write it."]}


func _theory(_id: String) -> void:
	await g.talk([["Pim", "You've been asking. I can tell. You've got a wet shoe, and a feather on you, and you've been asleep in a chair."], ["Pim", "I've got a hole in the front page, and it's this big."]])
	var i := await g.ask("Pim", "So why does everybody dream here?", ["\"It's the water.\"", "\"It's the pillows.\"", "\"It goes around. Like gossip.\"", "\"I don't know yet.\""])
	Sound.play("stamp")
	await g.talk([[["Pim", "Water. Oh, that's good. That's got a headline in it already. Bev's going to be unbearable."]], [["Pim", "Pillows. Gil's going to want it framed. He'll want me framed."]], [["Pim", "Gossip? I can't print that. They'll all want to know who said it."], ["You", "I did."], ["Pim", "...I'd already told Bev it was Gil."]],
		[["Pim", "You can't print that."], ["Pim", "\"NOBODY KNOWS.\""], ["Pim", "...I think that might be the first true one I've ever had."]]][i])
	G.flags["theory"] = i


func _otis(_id: String) -> void:
	await g.talk([["Otis", "Evening. I'm nights. I'm Otis. This is a coffee. It's the same coffee, I've been on it since March."], ["Otis", "You're in Room 0. It's staff. It's behind the desk, it's got a bed, a mirror and a shelf. I think the shelf's the nicest part."],
		["You", "You don't sleep?"], ["Otis", "Not here, no. Not on purpose."], ["Otis", "Can I ask you something? If you're up in the night, and you happen to see a hallway..."], ["You", "It's a motel. All the doors are outside."], ["Otis", "Right. Yeah. Exactly. That's what I say."],
		["Otis", "The last one went down it with a towel. I heard the shoes go. I know everybody's shoes."], ["You", "And?"], ["Otis", "And I'm still listening."], ["Otis", "...I just don't go down it, is all."]])


func _sleep(_id: String) -> void:
	await g.to_bed()
	Sound.play("sleep")
	await g.wait(1.0)
	await g.ui.fade(1.0, 1.2)
	var late := LightsOut.new(s)
	await late.play()
	await g.go("hall", "in", 180.0)


func _hall1(_id: String) -> void:
	await g.talk(["Room 11.", "There's a 10, and there's a 12. You've vacuumed outside both.", "The handle's warm. It doesn't turn. There's a sound on the other side, very slow, in and then out, like a big door in a draft.", "In.", "...", "......", "Out."])
	await _wake()


func _wake() -> void:
	Sound.play("ring")
	await g.ui.fade(1.0, 0.5, Color.WHITE)
	g.you.pose = "stand"
	G.day += 1
	G.hour = 7.5
	await g.go("town", "bed", 20.0)


# ---------------------------------------------------------------- day two

func _two(_id: String) -> void:
	await g.talk([["Maureen", "You look like you slept."], ["You", "I was in a hallway."], ["Maureen", "We don't have a hallway."], ["You", "That's what I told it."], ["Maureen", "...Well. New bed. Room 2 this morning. She's an astronomer, retired. Take the iron, and don't touch anything that twinkles without asking."],
		["Maureen", "And %s? If you dream about a door, love, you leave it shut. It's only manners." % G.called]])
	g.give_tool("spray", "Lemon. Good on stains, plants and tempers.")
	g.give("key2")


func _abara(_id: String) -> void:
	await g.talk([["Professor Abara", "Forty years I looked up. Do you know what I dreamed? That I was down there with them, pinning them up."], ["Professor Abara", "I'd thought I was finished with it all. Retired. One gives back the key to the telescope."], ["Professor Abara", "I'm going to buy a telescope."],
		["Professor Abara", "This was asleep in my sock. I believe it's a moth. I believe it's glass. I'm very old and I've stopped arguing."]])
	g.give("moth")
	g.tip(11.0)
	g.postcard()
	await g.talk([["Professor Abara", "One thing. I counted the stars over this valley last night, from the lot. There are eleven missing, low down, behind the mesas. As if something were in front of them. Good morning!"]])
	g.give("key9")


func _odette(_id: String) -> void:
	s.town.company.pose("Odette", "stand")
	await g.talk([["Odette", "I've been to sixty-one countries. I was just telling the man at the pool. He asked which was best, and I couldn't think of a single afternoon in any of them."], ["Odette", "I've canceled Lisbon. I'm going to find a bench."], ["You", "There's one by the diner."], ["Odette", "Is it good?"], ["You", "It's a bench."], ["Odette", "Perfect. Here, I won't need this."]])
	g.give("ticket")
	g.tip(9.0)
	g.postcard()
	await g.talk([["Odette", "You should hear that floor, by the way. I put my ear to it to look for an earring. It's got a pulse."]])
	G.hour = 14.5


func _linda(_id: String) -> void:
	await g.talk([["Dr. Lindqvist", "Look. Look at the needles. There are eight. I unplugged seven. They are all still drawing."], ["Dr. Lindqvist", "Very slow. Up for eleven seconds, down for eleven seconds. It is not weather. It is not trucks. What goes up and down for eleven seconds?"],
		["You", "The pool."], ["Dr. Lindqvist", "The...?"], ["Dr. Lindqvist", "Take this. It is a glass. You put it on the ground and you put your ear on the glass. Science was once very cheap."], ["Dr. Lindqvist", "The pool. The wall by Room 12. And the edge."], s.town.company.her_chair, ["Dr. Lindqvist", "Go, go, I will sit here and be excited."]])


func _measure(id: String) -> void:
	await g.talk({"pool": ["You put the glass to the tiles, and your ear to the glass."],
		"icebox": ["The wall between Room 10 and Room 12 is about as wide as a wall.", "You get in next to the ice machine, and you put the glass to it."],
		"look": ["There's warm air coming up, at the edge. It lifts your hair."]}[id])
	g.cam({"pool": Vector3(31, 0, 26), "icebox": Vector3(42, 1, 15), "look": Vector3(91.5, 0, 30.5)}[id], 8.0)
	await g.play(Hark.new({"which": id, "heard": ["pool", "icebox", "look"].filter(func(q: String) -> bool: return G.did("measure:" + q)).size()}))
	match id:
		"pool": await g.talk(["Eleven up. Eleven down. The water climbs a tile, and then it climbs back.", ["Leon", "It does that. I've stopped timing my laps."]])
		"icebox": await g.talk(["It's a very big room.", "In the wall."])
		"look": await g.talk(["Your hair comes back down.", "It smells of clean sheets."])
	g.cam_back()


func _breath(_id: String) -> void:
	await g.talk([["You", "Eleven up. Eleven down. Everywhere."], ["Dr. Lindqvist", "In. Out. In. Out."], ["You", "It's breathing."], ["Dr. Lindqvist", "Please don't say that. If you say that, I have to write it down."], ["Dr. Lindqvist", "..."], ["Dr. Lindqvist", "I have written it down."],
		["Dr. Lindqvist", "This motel is old. There is a register. If somebody was here before the dreams, they signed in. Everybody signs in!"]])


func _book(_id: String) -> void:
	await g.talk([["Otis", "The register? Help yourself. It goes back to the start. Nobody reads it, on account of it being a list of names."], "The first page. 1911. November.", "Room 10, a Mr. Tuttle, brushes. Room 12, the Misses Pell.", "And between them, one line. The ink's gone through six pages. The signature starts at the left margin and doesn't fit.",
		"\"Room 11. One guest.\" Then there's a smudge. It might be a word. It might be gravy.", "\"Arrived 11:00, 11th of the 11th. Nights: \"", "It's blank. Nights, blank. Checked out, blank.", ["Otis", "Huh. So whoever that is, they're still..."], ["Otis", "...I'm going to get another coffee. I'm going to get it in a different building."]])


func _hall2(_id: String) -> void:
	await g.talk(["Room 11. It's got its own number on. It must have run out of paint.", func() -> void: Sound.play("thump", -12.0, 0.8), "You knock. You're housekeeping. It's what you do.", "The breathing stops.", "It's a very long eleven seconds.", "Something slides out from under the door. It's a breakfast card, the sort you hang on the handle. It's as big as a tablecloth.", "It's filled in, in enormous careful pencil.", "BREAKFAST FOR: 1. TIME: 11. ANYTHING ELSE WE SHOULD KNOW:", "\"sorry\""])
	Sound.play("paper")
	await _wake()


# ---------------------------------------------------------------- day three

func _three(_id: String) -> void:
	await g.talk([["You", "This came under the door."], ["Maureen", "What door?"], "She's seen it before. She's gone the color of the towels.", ["Maureen", "\"Sorry.\" Oh, bless it."], ["You", "Who's in 11, Maureen?"], ["Maureen", "There's two rooms need doing and it's past seven."], ["You", "Maureen."],
		["Maureen", "A guest. It's a guest, and it's asleep, and in this business we don't wake people. My mother didn't. Her mother didn't. Now, Room 3's been ringing since four."]])
	g.give("key3")


func _theo(_id: String) -> void:
	await g.talk([["Theo", "I called my brother. Just now, from the phone booth outside. Seven in the morning, his time."], ["You", "What did he say?"], ["Theo", "He said, \"Is somebody dead?\" I said no. He said, \"Then what is it?\" and I said, \"Nothing. How's the dog?\""], ["Theo", "Forty minutes. About a dog."],
		["Theo", "There's a small storm in my shoe. I'd like you to have it."]])
	g.give("storm")
	g.tip(7.25)
	g.postcard()
	g.give("key12")
	await g.talk([["Theo", "One of those calls, by the way. In the dream. It wasn't for me, was it? The one with the breathing."], ["You", "No. I think it was a wrong number."], ["Theo", "It sounded so tired."]])


func _iggy(_id: String) -> void:
	s.town.company.pose("Iggy", "stand")
	await g.talk([["Iggy", "They stayed to the END. Did you see? Who WERE they?"], ["You", "They were lamps."], ["Iggy", "Tough crowd, lamps."], ["Iggy", "Thirty-one years I've had that dream. No lines, no pants. Last night I had no lines and I had YOU. It's never going to come back, is it?"], ["You", "I made the bed. That's usually it."],
		["Iggy", "Then I shall miss it, and tour. This was thrown. One keeps what's thrown."]])
	g.give("lily")
	g.tip(12.0)
	g.postcard()
	await g.talk([["Iggy", "I'll tell you what was odd. The yawn. I've had yawners. But that came from under the stage, and it took the whole HOUSE. I'm still...", ""], ["Iggy", "(he yawns)"], ["Iggy", "Do excuse me."], "And so do you. You can't help it."])
	G.hour = 15.0


## One of the good cups. It knows where the door is.
func _rolls() -> void:
	if g.robot: return
	var n := s.town.p.put("d_cup", 62.2, 30.7, 0, {}, {"free": true, "s": 0.13})
	n.set_meta("always", true)
	var tw := n.create_tween()
	tw.tween_interval(0.9)
	tw.tween_property(n, "position", Vector3(63.4, 0, 35.2), 3.4).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(n, "rotation:y", 5.0, 3.4)


func _yawns(id: String) -> void:
	Sound.play("sleep", -4.0)
	match id:
		"@Bev":
			await g.talk([["Bev", "What'll you haaaaaave. Sorry, hon. It's been all morning. Mae's asleep in the pies."], ["Bev", "My grandmother had a word for days like this. \"Turning over,\" she called it. You put the good cups on the floor and you stay off the stairs."], _rolls, "She puts a cup on the floor. It goes across the diner by itself, and it stops by the door.", ["Bev", "...Hon. The pies."]])
			var kept := await g.play(Pies.new({}))
			await g.talk([["Bev", "Not one. I've seen people do that job for twenty-six years, and they've never..."] if kept > 0.99 else ["Bev", "There's floor pie, and there's shelf pie. We've got both, now. It's more of a range."], "Mae's gone the length of the counter and back. She's got a cherry on her nose. She hasn't woken up.", ["Mae", "...zzz... mind the gap... zzz..."]])
		"@Lou": await g.talk([["Lou", "Trail's shut. I walked the north mesa at dawn. Same path I've walked twenty years."], ["Lou", "It's moved. Both of them have. They're a foot closer together, and the crease on top's gone, like..."], ["Lou", "Like when you pull your knees up. I'm putting \"erosion\". Don't tell the kid."]])
		"@Pim":
			await g.talk([["Pim", "EXTRA! I've got a headline and no story. That's never happened. It's usually the other way around."], ["Pim", "\"IT'S NEARLY MORNING.\" I woke up and I'd already printed it. Four hundred copies! It isn't even my handwriting! It's print!"]])
			if G.flags.has("theory"): await g.talk([["Pim", ["You said it was the water. I drank eleven glasses, to check. I didn't dream anything. I was just up.", "You said it was the pillows. So I slept on a loaf. I dreamed about the loaf.", "You said it goes down the street, like gossip. I've made a map of who yawned at who. It's got everybody on it.", "You said nobody knows. I printed that, and people were furious. They'd all thought it was only them."][clampi(int(G.flags.theory), 0, 3)]]])
			var i := await g.ask("Pim", "I need a story that's mine. What do you think happened to the last housekeeper?", THEORIES)
			G.flags["whogone"] = i + 1
			await g.talk([["Pim", ["Ate them? In uniform? I'm putting that on the front!", "Where? Who's got a better job than you? You've got a cart!", "Around here where? We'd have noticed! We notice everything! There's nothing else to do!"][i]], "It's all been written down. There's a bit that's been underlined, and it's \"in uniform\"." if i == 0 else "It's all been written down, with your name next to it, spelled wrong."])


## You've had the pool, the needles, the register and a smell of clean sheets. It's you who gets to say it.
func _ask11(_id: String) -> void:
	RealSets6.valley_soon({})
	await g.talk([["Maureen", "I come out here when I can't settle. My mother did, too."], ["Maureen", "Those two hills. It says \"mesas\" on the map. My great-grandmother drew the map, and she had to put something."],
		"She puts a dime in the binoculars. She doesn't look. She holds them still for you."])
	Sound.play("pin", -4.0)
	await g.play(Dime.new({}))
	RealSets6.valley_soon({"all": true})
	await g.talk([["You", "There's a goat."], ["Maureen", "He's been up there for years. He likes it. He says nothing."]])
	g.cam(Vector3(97, 0, 27), 30.0)
	var said := -1
	for go in 3:
		said = await g.ask("Maureen", ["Go on, then. You've been listening to walls for two days. What do they look like to you?", "They do, a bit. Look again. Look at the way they go down together, at the far end.", "Warmer. What've you got, at the end of the bed, when you're lying in it?"][go], [["Knees.", "A pair of hats.", "Bread."], ["Knees.", "Two people in a tent."], ["Knees."]][go])
		if said == 0: break
	Sound.play("hum", -4.0, 0.4)
	g.stage.shake = 0.25
	await g.talk([["Maureen", "..."], ["Maureen", "Took me till I was forty."]])
	await g.play(Dime.new({"all": true}))
	await g.talk([["You", "It's lying down. It's under the town."],
		["Maureen", "The town's on the blanket, %s. School, diner, everybody. My great-grandmother checked it in. One night, it said. It was so tired." % G.called]])
	g.cam_back()
	await g.talk([["Maureen", "And it lay down, and it yawned. And that's never quite finished, has it. You're looking at it. MIND THE GAP."], ["You", "So everybody who sleeps here..."], ["Maureen", "Catches it. Yes. They're catching, yawns."],
		["Maureen", "Four generations we've kept it asleep. Warm milk down the drains. That song on the jukebox. Because if it ever wakes up and sits up..."], ["You", "Maureen. It said sorry. It thinks it's overslept."], ["Maureen", "..."],
		["You", "The last housekeeper. Did they go in there?"], ["Maureen", "I sent them down with a clean towel."], ["Maureen", "It was one of my good towels."], ["Maureen", "Go to bed, love. Whatever it is you're thinking of doing, you'd have to do it there anyway."]])


func _hall3(_id: String) -> void:
	await g.talk(["Room 11. The door's open. There's lamplight in it.", "You've got a cart full of towels, somewhere. You've got a job.", ["You", "Housekeeping."]])
	Sound.play("creak")
	await g.go("eleven", "in", 225.0)


func _look_up() -> void:
	g.busy += 1 # nobody walks off out of this one
	g.cam(Vector3(33, 7, 24), 62.0)
	await g.wait(3.4)
	g.cam_back()
	g.busy -= 1


func _eleven(_id: String) -> void:
	await g.talk(["It's a card. The kind you leave for the front desk. The pencil's as long as a canoe.", "\"WAKE-UP CALL, PLEASE.\"", "\"11:00.\"", "\"IF IT ISN'T ANY TROUBLE.\""])
	g.cam(Vector3(38, 7, 18), 44.0)
	await g.wait(1.6)
	Sound.play("boom", -6.0, 0.5)
	g.stage.shake = 1.0
	_stirs()
	await g.talk(["Behind you, the mesa of pillow goes down on one side.", "Something very large is trying very hard to be no bother.", ["Room 11", "...is it morning?"]])
	await g.ui.fade(1.0, 1.4)
	Sound.music("")
	await g.ui.title("Checkout", "Is at Eleven", 0.05 if g.robot else 3.4, Art.pic("view-corridor"))
	G.day = 4
	G.hour = 9.0
	await g.go("town", "bed", 20.0)


## Up on one elbow. It's only the elbow you can see the use of.
func _stirs() -> void:
	if g.robot: return
	var pillow: Node3D = g.place.things["bigpillow1"].node
	var quilt: Node3D = g.place.things["quilt"].node
	(quilt.get_meta("breath") as Tween).kill()
	var tw := pillow.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(pillow, "rotation:z", -0.24, 1.6)
	tw.tween_property(pillow, "position:y", pillow.position.y - 1.7, 1.6)
	tw.tween_property(quilt, "scale:y", 1.32, 3.0).set_trans(Tween.TRANS_SINE)


## What happened to whoever had the cart before. You're asked on the third day, and again when you ought to know.
const THEORIES := ["Room 11 ate them.", "They got a better job.", "They're still around here somewhere."]


# ---------------------------------------------------------------- the paper, and the book

func news() -> Array:
	if s.between.on(): return ["THE YAWNER.Ten cents, or a good fact."] + [s.manner.headline()] + s.between.headlines()
	if G.day in [7, 8, 9]: return s.later.news() + ([SORRY[int(G.flags.theory)]] if G.day == 7 and G.flags.has("theory") else [])
	if G.day in [10, 11, 12]: return s.staff.news()
	if G.day in [13, 14, 15]: return s.finale.news()
	if G.day > 3: return s.week.news()
	return {1: ["THE YAWNER.Ten cents, or whatever.", "NEW HOUSEKEEPER ARRIVES, LOOKS AT GUTTERS.", "Weather: some. Lost: one slipper, left. Found: one slipper, left, but it says it isn't hers.", "Letters: \"Sir, my dream was too short and I would like another.\" B., Room 8."],
		2: ["THE YAWNER.Ten cents, or a good fact."] + ([FRONT[int(G.flags.theory)]] if G.flags.has("theory") else []) + ["WHERE IS LAST HOUSEKEEPER? \"Sat down,\" says manager. Will not say on what.", "TRUCKER NOT IN A HURRY, WITNESSES SAY.", "DOG CHECKS OUT, LEAVES FIVE-STAR REVIEW. (It's a paw print. There are five bits to it.)", "Weather: warm air from the Gap, smelling of linen. Same as ever."],
		3: ["THE YAWNER.Free today, I've got so many.", "IT'S NEARLY MORNING.", "That's all it says. All four pages."]}[G.day]


func register() -> Array:
	var cats: Array = [] if s.cats.known() < Cats.ALL.size() else ["And in the margin, in Otis's writing: \"Five cats. Rooms: whichever.\" There's a paw print where you'd sign."]
	if s.past("book"): return ["\"Room 11. One guest. Nights: \" Still blank."] + cats
	return ["The register. Today's page is all today. The old pages are a lot of trouble to turn, and Maureen's watching."] + cats


# ---------------------------------------------------------------- what they've all got to say

const TALK := {
	"Maureen": {1: [[["You", "And if I don't put it right?"], ["Maureen", "Then I've got a room with a sea in it and a couple from Ohio at three."]], [["Maureen", "You've done housekeeping before? Beds, trash, bathrooms?"], ["You", "Beds, trash, bathrooms."], ["Maureen", "Lovely. This is mostly the beds."]], "Beds, love. The beds are the thing.", "If a dream follows you out, don't feed it.", "Late checkout? There was a form for it, once. It was in a drawer. I don't know where they put the drawer."], 2: ["Lovely corners on that bed. My mother would've cried. She cried at towels too.", "We don't have a hallway. I'd know. I'd have to clean it."], 3: ["Not now, love. I'm listening.", "Mind how you walk today. Softly."]},
	"Otis": {1: ["I had a dream here once. I was the night clerk. It went on for eight hours."], 2: ["The bell rang at three. By itself. I said \"front desk\" and it said \"thank you\"."], 3: ["I'm on the last of the coffee. I can see the bottom of the cup. There's a face. It's mine."]},
	"Nell": {1: ["I do the bookings. We're full till March, and the March after that.", "They ask for a room with a view. I say of what, and they say surprise me."], 2: ["Someone's called to book Room 11. I said we don't have one. They said, \"oh, sorry. i'm in it.\" I assume a prank."], 3: ["Nobody's called all day. It's as if everybody's waiting."]},
	"Walt": {1: ["Washer 2's making mittens again. I've had the back off. There's nobody in there.", "Ice machine's fixed. It does ice now. It used to do bees."], 2: ["I leveled the pool on Monday. It's a slope again. I level it, it slopes. We've got a relationship.", [["Walt", "Somebody here's going around in their socks. I'm not naming names. I don't have any."], ["You", "How can you tell?"], ["Walt", "You can always tell. Somebody's in shoes, they say good morning like they're on their way. Socks, they're staying."]]], 3: ["Every door in the place is a quarter inch out. All the same way. Like the floor breathed in."]},
	"Mae": {1: ["Bev does the talking and I do the food. I put things in the food so I can get a word in."], 2: ["A pancake got away this morning. I let it go. You've got to, sometimes."], 3: ["...zzz... table four... zzz..."]},
	"Bev": {1: ["Sit anywhere, hon. Not there. That's where the draft sits."], 2: ["You did 5, didn't you? He came in, ordered one egg, and enjoyed it. I didn't know where to look."], 3: ["Good cups are on the floor. Step over."]},
	"Kit": {1: ["Postcards are free if you've done something nice. I just know. It's a gift. It's a gift shop.", "Don't shake that snow globe. They've only just got it all put back."], 2: ["I sold a stuffed trout to a lady who said it looked relaxed. It's not stuffed. It's just relaxed."], 3: ["All the snow globes are snowing. I haven't touched them."]},
	"Gil": {1: ["Twelve dollars! Local air!", "WORLD'S LARGEST PILLOW. There's a bigger one in Finland but it's not a competition. It is a competition."], 2: ["I had a man give one back. Said it was full of somebody else's dream. I said that's extra."], 3: ["I measured the pillow. It's got a dent in it, this morning. Nine feet across. Head-shaped."]},
	"Dr. Lindqvist": {1: ["Do you dream in color? In stereo? With a coat on? There are forty pages of this, please sit."], 2: ["In. Out. I have moved my bed to the car. The car goes up and down also."], 3: ["The needles have stopped going up and down. They are going... sideways. I have been a scientist for thirty years and I would like my mother."]},
	"Lou": {1: ["Stay on the trail. Stay off the crease. Don't yodel.", "Edge is that way. It's not going anywhere. That's what I tell people."], 2: ["Folks ask how deep it is. I dropped a pebble in, first week on the job. Something dropped it back."], 3: ["Trail's shut."]},
	"Doris": {1: ["Whites in one, colors in two, regrets in three. Not four, dear, four's shy.", [["Doris", "There's a housekeeper's uniform here, pressed and paid for, and nobody's ever come for it. Since June, the ticket says."], ["You", "Anything in the pockets?"], ["Doris", "A boiled egg, a list of rules, and a yawn."], "She holds the pocket open. You're halfway through one yourself before you can look away."]], 2: ["You smell of starch and the Milky Way. Room 2? She was a love."], 3: ["All the sheets came out warm this morning. I hadn't put them in yet."]},
	"Pim": {1: [[["Pim", "Did you sleep on the bus? You didn't, did you. Good. You'd know if you had."], ["Pim", "Everybody who sleeps in Yawning Gap has a dream. A big one. People drive for days for it. There's a gift shop!"]], "What's the scoop? If there isn't one, I've got one. It's about a goose.", "I interviewed the ice machine. It was cold."], 2: ["There's no Room 11. I counted. That's either a mistake or a story."], 3: ["It's not my headline. I keep telling everyone. It just came out."]},
	"Mavis": {1: ["These curlers were on the pillow when I got here, dear. I thought it was a service."], 2: ["I dreamed I was younger and twice as cranky. It took me right back."], 3: ["I've put my teeth in for the end of the world. Just in case it's catered."]},
	"Leon": {1: ["Forty laps. The pool's thirty feet. It's all in the turns. It's all turns."], 2: ["The deep end's deeper today. I met a fellow coming up."], 3: ["I floated for an hour and it rocked me. Like a boat. Like a mother. I cried a bit. Goggles hide it."]},
	"Flo": {1: ["I'm walking to the top of the comforter! The mesa. I mean the mesa. Why did I say comforter?"], 2: ["Nobody tells you the ground here's soft. I've got no blisters. I've got the opposite."], 3: ["I got halfway and it sort of... shrugged."]},
	"Aldo": {1: ["I got this sunburn in bed. There was a sunrise. Indoors. Seven inches from my face!"], 2: ["I asked for a room without a sunrise. They gave me one with a sunset. I'm burnt on the other side."], 3: ["I'm so tired I've stopped going ow."]},
	"June": {1: ["The haunting in my room is adequate.", "Three stars. The third is for the towels."], 2: ["Last night I was chased by a lemon. I've been chased by better."], 3: ["Something breathed on me through the floor. Politely. Four stars."]},
	"Cal": {1: ["...zzz... no, I'm up... zzz..."], 2: ["...is it... zzz... eleven..."], 3: ["...it's... trying to get up... let it... zzz..."]},
	"Reggie": {1: ["A suit this yellow is a responsibility.", "I require lemons. Not to eat. As colleagues."], 2: ["I dreamed I was in black and white. I woke up screaming."], 3: ["One must dress for the occasion, even when one has no notion what the occasion is."]},
	"Vera": {1: ["I'm correcting it. My dream. The middle's far too long and nobody has a motive."], 2: ["Page four. A hallway. I crossed it out and it came back longer."], 3: ["I've got the ending. I don't know what it's the ending of."]},
	"Dotty": {1: ["This mask works both ways, dear. I can't see you, and you can't see what I'm thinking."], 2: ["I had a lovely one. I was a duchess and a trampoline."], 3: ["I'm going back to bed. I feel somebody ought to keep it company."]},
	"Imani": {1: ["The jelly spoke to me. It went (she makes a noise). It was the way it said it!"], 2: ["I laughed so hard in my sleep I woke the people upstairs. There is no upstairs!"], 3: ["I yawned in the middle of a laugh. Have you ever done that? You nearly turn inside out."]},
	"Sol": {1: ["I found a feather in my room. Foam pillows. Foam. So something's been in there, and it's got wings, and it's sorry about the mess."], 2: ["The wild pillow is shy, but if you sit very still, and you're tired, they come to you."], 3: ["They've all gone. Every pillow. Flew east at sunrise. Animals know."]},
	"Burt": {1: ["Eleven seconds. My dream was eleven seconds. I was a man looking for a refund.", "I'd like to speak to whoever's in charge of sleep."], 2: ["Had a longer one. I was in a line. Whole night. I want half back."], 3: ["I yawned so wide I heard the sea. I'll be wanting something for that."]}}


func lines(who: String) -> Array:
	if G.day >= DONE: return After.lines(who)
	if G.day == 2 and NEXT.has(who) and G.flags.has("theory"): return [NEXT[who][int(G.flags.theory)]] + NotYet.sift(s, who, TALK[who][2])
	for t: Dictionary in [TALK, Week.TALK, Later.TALK, Staff.TALK, Finale.TALK]:
		if t.get(who, {}).has(G.day): return NotYet.sift(s, who, t[who][G.day])
	return ["Mm."]


## The first day after the story, when it's rounds from then on.
const DONE := 16
