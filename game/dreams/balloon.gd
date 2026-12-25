class_name Balloon
extends Dream
## Room 2. Pim's got the biggest paper round in the world, and all the news is stuck in traffic.

var _t := 0.0
var _up: Array = []
const DOORS := [Vector2(12, 31), Vector2(30, 48), Vector2(50, 31), Vector2(70, 48), Vector2(84, 31)]
const SAG := [Vector2(37, 18.6), Vector2(46.5, 19), Vector2(55.6, 18.6)]
const ROOF := 7.2


func _init() -> void:
	key = "balloon"
	room = 2
	guest = "Pim"
	called = "Balloon Traffic"


func steps() -> Array:
	return [
		{"id": "pim", "goal": "Find Pim", "sub": "There's a whistle. It's being blown a LOT.", "at": "@Pim", "do": _pim},
		{"id": "lights", "goal": "Clean the traffic lights", "sub": "They've all been stuck on \"maybe\" since Tuesday.", "at": ["light0", "light1", "light2"], "tool": "spray", "do": _light, "no": {"vacuum": "It vacuums up the yellow. Now it's stuck on nothing.", "iron": "It goes redder. It's embarrassed.", "duster": "It giggles. It says it's DRIVING."}},
		{"id": "sag", "goal": "Cheer up the ones that have sagged", "sub": "They're on the roof. Take a string up. All they want is some hot air.", "at": ["sag0", "sag1", "sag2"], "tool": "iron", "do": _sag, "no": {"vacuum": "That's the WRONG WAY. It goes \"oof\".", "spray": "It's damp now, as well as sad.", "duster": "It smiles a bit. It's still on the floor."}},
		{"id": "bike", "goal": "Get on Pim's bike", "sub": "Pim says you can borrow it. Pim says it three times.", "at": "bike", "verb": "Climb on", "do": _bike},
		{"id": "round", "goal": "Do the paper route", "sub": "Five doors. You've got wheels. Ding ding.", "at": ["door0", "door1", "door2", "door3", "door4"], "verb": "Deliver it", "do": _deliver},
		{"id": "big", "goal": "See about the big gray one", "sub": "It's what's holding everybody up. It's always been there.", "at": "grey", "verb": "Read it", "do": _grey},
		{"id": "press", "goal": "Take Pim to The Press", "sub": "It's holding the front page. It's holding it in its teeth.", "at": "@The Press", "do": _press},
		{"id": "bed", "goal": "Make the bed", "sub": "It's a newspaper stand. It's got a pillow on it.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 64, "3c4660", 13, "7a80b8", 0.42, {"bg": Color("10203c"), "sun": Color("ffa060"), "se": 0.95, "rot": Vector3(-26, 62, 0), "sat": 1.16}, "balloon", 17.0)
	p.beyond = false
	p.spots = {"in": Vector3(86, 0, 54)}
	p.ground(0, 34, 94, 13, Color("28304a"), 7)
	for i in 15: p.ground(3 + i * 6, 40, 3, 1, Color("e8c860"), 7)
	p.raise(28, 10, 36, 16, ROOF, Color("7a6a78"), 13)
	var hues := ["8a7a88", "a0806a", "74809a", "94846a"]
	for i in 4: add("d_tenement", 32.5 + i * 9.0, 23.4, 0, {"h": 6.7, "w": 9.0, "c": hues[i], "n": i}).position.y = 0.0
	for i in 3: add("d_tenement", 4.8 + i * 9.4, 23.0 - i % 2, 0, {"h": 12.0 + (i % 2) * 4.0, "w": 9.0, "c": hues[(i + 2) % 4], "n": i + 4}, {"solid": true})
	for i in 3: add("d_tenement", 69.0 + i * 9.4, 23.0 - i % 2, 0, {"h": 14.0 - (i % 2) * 4.0, "w": 9.0, "c": hues[(i + 1) % 4], "n": i + 9}, {"solid": true})
	for i in 5: add("boxes", [31, 42, 52, 61, 38][i], [12, 13, 12, 14, 21][i], i * 40, {}, {"solid": true}).position.y = ROOF
	# the jam
	var words := ["GOOSE WINS", "LOST: ONE SHOE", "RAIN, POSSIBLY", "FOUND: ONE SHOE", "BAKE SALE", "MOON SEEN", "MAN WAVES", "CAT UP TREE"]
	_up = []
	for i in 8:
		var n := add("d_balloon", 8.0 + i * 11.4 + (7.0 if i == 5 else 0.0), [44.0, 37.0, 28.6][i % 3], 0, {"r": 2.6 + (i % 3) * 0.6, "a": ["d84a40", "3a7ab0", "e0a030", "6a4a9a"][i % 4], "b": ["f4e8d0", "f0f0f8"][i % 2], "words": words[i]})
		n.set_meta("always", true)
		_up.append([n, n.position])
	var grey := add("d_balloon", 24.0, 40.6, 0, {"r": 5.4, "a": "7a7e8a", "b": "8e929c", "words": "NOTHING HAPPENS HERE"}, {"id": "grey", "name": "The big gray one", "look": "NOTHING HAPPENS HERE, it says. It's parked across both lanes."})
	grey.set_meta("always", true)
	p.things["grey"].reach = 2.6
	for i in 3:
		add("d_traffic", [74.0, 48.0, 18.0][i], [48.4, 32.4, 48.4][i], 20, {"n": 1}, {"id": "light%d" % i, "name": "The lights", "fix": true, "solid": true, "look": "MAYBE, it says. MAYBE. MAYBE."})
		p.things["light%d" % i].reach = 2.0
		add("d_balloon", SAG[i].x, SAG[i].y, 0, {"r": 1.7, "a": ["f0a0b0", "a0d0a0", "f0d070"][i], "words": ["BIRTHDAY", "NEW KNEE", "FOUND IT"][i]}, {"id": "sag%d" % i, "name": "A sagging one", "fix": true, "free": true, "look": ["\"BIRTHDAY,\" it says, to the floor.", "\"NEW KNEE,\" it says. \"Not that anybody asked.\"", "\"FOUND IT.\" It doesn't say what. It's too tired."][i]})
		node("sag%d" % i).scale = Vector3(1.1, 0.34, 1.1)
		p.things["sag%d" % i].reach = 2.4
		p.things["sag%d" % i].at = Vector3(SAG[i].x, ROOF, SAG[i].y)
		node("sag%d" % i).position.y = ROOF
	for q: Array in [["string", 46.0, 29.4, 0.0], ["string2", 46.0, 22.6, ROOF]]:
		var n := add("d_balloon", q[1], q[2], 0, {"r": 1.2, "a": "ff7ab0"}, {"id": q[0], "name": "A string", "free": true, "verb": "Hold on"})
		n.set_meta("always", true)
		p.things[q[0]].at = Vector3(q[1], q[3], q[2])
		n.position.y = q[3]
	for i in 5:
		var d: Vector2 = DOORS[i]
		add("mailbox", d.x, d.y, 180 if d.y > 40 else 0, {}, {"id": "door%d" % i, "name": ["Number 1", "Number 14", "Number 9", "Number 40", "Number 11"][i], "look": ["There's nothing in it yet. It's got its flap up.", "Its flap's up. It thinks you might be the mail.", "There's a note in it. PLEASE KNOCK. The door's four inches high.", "It's got a coat of paint on for you. It's still tacky.", "It's empty. It's a good, warm, waiting sort of empty."][i]})
		p.things["door%d" % i].reach = 4.6 # you've got an arm
	add("d_bike", 78.0, 50.6, 60, {}, {"id": "bike", "name": "Pim's bike", "free": true})
	node("bike").set_meta("always", true)
	who("Pim", 80.0, 49.0, 40)
	add("d_newspress", 11.0, 52.6, 60, {}, {"id": "@The Press", "name": "The Press", "solid": true}); p.things["@The Press"].reach = 3.4
	for i in 4: add("d_news", 16.0 + i * 1.7, 55.0 + (i % 2) * 1.2, i * 30, {}, {"solid": true})
	for i in 7: add("lamppost", 6.0 + i * 13.4, 32.6 if i % 2 else 49.2, 0, {}, {"solid": true})
	add("bench", 60.0, 50.6, 180, {}, {"solid": true})
	bed(24.0, 55.0, 0, "d8ccb0", true)
	sock(58.0, 57.6)
	lines = {"@Pim": [[["Pim", "PHEEEEP! Not YOU. You're fine."]]], "@The Press": [[["The Press", "Mm mm mmm. (It's got a page in its mouth.)"]]]}
	fixes = {"@Pim": {"duster": [["Pim", "I'm on DUTY!"]], "vacuum": [["Pim", "That's my HELMET!"]]}, "@The Press": {"spray": [["The Press", "Oh, that's my INKY bit. Lovely."]]}}


func nooks() -> Array: return [[80, 52, 6], [52, 52, 7], [40, 40, 8], [68, 38, 6]]


func via(to: Vector3) -> Vector3:
	var up := p.floor_at(you()) > 3.0
	var there := p.floor_at(to) > 3.0
	return to if up == there else at("string2") if up else at("string")


func after(id: String) -> void:
	match id:
		"balloon_big":
			if node("grey"): gone("grey")
		"balloon_press": node("bed").visible = true
	if id.begins_with("balloon_lights:"):
		var k := id.get_slice(":", 1)
		var q := at(k)
		node(k).visible = false
		add("d_traffic", q.x, q.z, 20, {"n": 2})
	if id.begins_with("balloon_sag:"): _off(id.get_slice(":", 1))
	if id == "balloon_round" and g.place != p and G.flags.has("balloon_bike"): _leave_bike(Vector3(G.flags.balloon_bike[0], 0, G.flags.balloon_bike[1]))
	if id.begins_with("balloon_round:"):
		var q := at(id.get_slice(":", 1))
		if id.right(1) in ["0", "3"]: add("d_news", q.x + 0.8, q.z + 0.4, 20, {}, {"s": 0.7})


func _off(id: String) -> void:
	var n := node(id)
	if n == null: return
	p.things.erase(id)
	n.scale = Vector3.ONE
	n.set_meta("always", true)
	var t := n.create_tween()
	t.tween_property(n, "position:y", 26.0, 7.0 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	t.tween_callback(n.hide)


func tick(dt: float) -> void:
	_t += dt
	var free := s.past("balloon_big")
	for i in _up.size():
		var n: Node3D = _up[i][0]
		n.rotation.z = sin(_t * 0.7 + i) * 0.05
		if free: n.position.y = 3.0 + sin(_t * 0.5 + i) * 0.6
		if free: n.position.x = fposmod(n.position.x + dt * (2.0 + i % 3), 94.0)
	if not free: make_way(you(), dt)
	for id: String in ["string", "string2"]: node(id).rotation.z = sin(_t * 1.4) * 0.08
	if node("grey"): node("grey").rotation.z = sin(_t * 0.4) * 0.02
	if g.busy > 0: return
	if g.riding == null and G.step_id == "balloon_round" and node("bike"): _on() # you've been away, and it's still yours
	if g.riding:
		g.you.pose = "sit"
		return
	for q: Array in [["string", Vector3(46, 0, 18.6)], ["string2", Vector3(46, 0, 33.0)]]:
		if at(q[0]).distance_to(you()) < 1.3:
			Sound.play("whoosh", -8.0)
			g.leap(q[1], 6.0, 1.8)
			return


## They're polite. If you're behind one it goes up a bit, till you can be seen under it.
func make_way(at_: Vector3, dt: float) -> void:
	for q: Array in _up + ([[node("grey"), Vector3.ZERO]] if node("grey") and G.step_id != "balloon_big" else []):
		var n: Node3D = q[0]
		var r: float = 5.4 if n == node("grey") else 2.6 + (_up.find(q) % 3) * 0.6
		var d := (n.position - at_) * Vector3(1, 0, 1)
		var along := (d.x + d.z) * 0.7071
		var to := 0.0
		if absf(d.x - d.z) * 0.7071 < r + 1.6 and along > -1.0: # that's which way the camera is
			to = clampf(at_.y + 0.4 + along * 0.625 + (r + 1.6) * 1.18 - 3.4 - r, 0.0, 14.0) if along < 15.0 + r else 0.0
		n.position.y = lerpf(n.position.y, to, 1.0 - exp(-dt * 2.2))


func _pim(_id: String) -> void:
	g.cam(Vector3(48, 4, 34), 52.0)
	await g.talk(["Room 2's got a stop sign on it. It's drawn in crayon.", "Something squeaks past your ear. It's a balloon, and it's late for work. There are thousands of them, nose to nose, right up the boulevard. Nobody's getting anywhere."])
	g.cam_back()
	await g.talk([["Pim", "PHEEEEP! You! With the cart! KEEP LEFT!"], ["You", "Pim, what is all this?"], ["Pim", "It's the NEWS. It comes in by balloon. It's meant to go UP, and then everybody can see it. Only it's STUCK."],
		"The nearest one says \"LOST: ONE SHOE\". The one behind it says \"FOUND: ONE SHOE\". They can't see each other.", ["Pim", "The lights are broken, and there's three on the roof that have gone FLAT, and I've got a route to do, and I've only got two LEGS."], ["You", "I've got two."], ["Pim", "..."], ["Pim", "That's FOUR."]])
	g.give_tool("spray", "For lenses, brass, and anything that's stuck on \"maybe\".")


func _light(id: String) -> void:
	Sound.play("ding", -6.0, 1.2)
	g.bark({"light0": "It blinks. It thinks. \"GO,\" it says. \"No, really. GO.\"", "light1": "\"Oh! It's THURSDAY!\" It goes green all over.", "light2": "Three kinds of green. It's been saving them up."}[id])
	await g.wait(0.6)
	if so_many("balloon_lights") >= 2: await _all_go()


## All three say GO, so they all do, for about four feet. It never was the lights.
func _all_go() -> void:
	var was := you()
	g.cam(Vector3(40, 3, 38), 46.0)
	await g.talk(["\"GO,\" say the lights. All three of them, all at once."])
	Sound.play("honk", -4.0, 1.3)
	if g.robot == null:
		var t := create_lurch()
		await t.finished
	await g.talk(["Everybody goes. Everybody goes about four feet.", ["Pim", "(from the far end) PHEEEEP! ...It's not the LIGHTS, then!"], ["You", "What's that gray one?"], ["Pim", "(from the far end) That's just THERE! It's ALWAYS been there! You go AROUND it!"]])
	g.cam_back()


func create_lurch() -> Tween:
	var t := g.create_tween()
	var on := func(k: float) -> void:
		for q: Array in _up:
			var n: Node3D = q[0]
			var way := signf(24.0 - q[1].x)
			n.position.x = q[1].x + way * 5.0 * k
			n.scale = Vector3(1.0 - 0.16 * maxf(0.0, k - 0.8) * 5.0, 1.0, 1.0)
	t.tween_method(on, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		Sound.play("boing", 0.0, 0.6)
		g.stage.shake = 0.7)
	t.tween_method(on, 1.0, 0.0, 1.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	return t


func _sag(id: String) -> void:
	Sound.play("fizz", -4.0)
	Sound.play("whoosh", -8.0, 0.8)
	g.bark({"sag0": "A bit of hot air, and up she goes. BIRTHDAY! Somebody opens a window and claps.", "sag1": "\"NEW KNEE!\" It does a small kick on the way past the chimney.", "sag2": "\"FOUND IT!\" All down the street, people start patting their pockets."}[id])
	await g.wait(0.7)


func _on() -> void:
	g.riding = node("bike")
	g.ride_y = 0.62
	g.you.pose = "sit"


func _bike(_id: String) -> void:
	_on()
	Sound.play("ding")
	await g.talk([["Pim", "The bell's THERE. The brake's a bit... there isn't one. You put your FOOT down. Don't scratch her."]])


func _deliver(id: String) -> void:
	await _throw(id)
	await g.talk({"door0": ["The door opens a crack. \"Is it about the goose?\" says somebody. \"I've been WAITING.\""], "door1": ["It's snatched in before you've let go. There's a scream. \"MARGE! They've done the HOROSCOPES!\""], "door2": ["\"I only get it for the crossword,\" says the mail slot. \"I only get the crossword for the company.\""],
		"door3": ["Number forty reads it on the step. All of it. She gets to the end, and looks up, and then she goes next door, and knocks."], "door4": ["There isn't a door. There's only the box. You put one in anyway. A long way down, something large says \"...ooh...\"."]}[id])
	if ["door0", "door1", "door2", "door3", "door4"].filter(func(q: String) -> bool: return G.did("balloon_round:" + q)).size() >= 4: _park()


## You don't stop for a paper route. No two of them come down the same way.
func _throw(id: String) -> void:
	Sound.play("whoosh", -8.0, 1.5)
	if g.robot: return
	var box := at(id) * Vector3(1, 0, 1)
	var step := box + Vector3(0.8, 0.1, 0.4)
	var slot := box + Vector3(0, 1.1, 0)
	var n := add("d_rolled", you().x, you().z, 0)
	n.set_meta("always", true)
	n.position.y = 1.6
	n.scale = Vector3.ONE * 1.7
	g.cam((box + you()) * 0.5 + Vector3(0, 1.4, 0), 13.0)
	g.you.face_to(box)
	var hops: Array = {"door0": [[slot + Vector3(0, 0.6, 0), 1.6, 0.6, "bonk"], [step, 0.8, 0.4, "thud"]], # on the lid, and off
		"door1": [[slot, 1.4, 0.4, "slam"]], # it's hardly there before it's had
		"door2": [[box + Vector3(2.4, 0.1, 1.2), 1.4, 0.5, "thud"], [box + Vector3(1.1, 0.1, 0.6), 0.5, 0.3, "pop"], [slot, 0.9, 0.35, "pop"]], # short. Then it thinks about it
		"door3": [[box + Vector3(-0.6, 4.6, 0.6), 1.0, 0.5, "boing"], [box + Vector3(1.8, 3.8, -0.6), 1.2, 0.45, "boing"], [step, 0.6, 0.5, "thud"]], # off two of the headlines
		"door4": [[slot + Vector3(0, 0.4, 0), 5.0, 1.1, "paper"]]}[id]
	for h: Array in hops:
		var from := n.position
		var t := n.create_tween()
		t.tween_method(func(k: float) -> void:
			n.position = from.lerp(h[0], k) + Vector3.UP * sin(k * PI) * h[1]
			n.rotation = Vector3(0, k * 9.0, k * 7.0), 0.0, 1.0, h[2])
		await t.finished
		Sound.play(h[3], -8.0, 1.2)
	n.rotation = Vector3(0, 0.6, 0)
	if id in ["door1", "door2", "door4"]:
		n.visible = false
		Sound.play("paper", -8.0)
		if id == "door4": await g.wait(0.9) # it's still going down
	n.queue_free()
	g.cam_back()


func _park() -> void:
	if g.riding == null: return
	g.riding = null
	g.ride_y = 0.0
	g.you.pose = "stand"
	var to := you() + Vector3(1.2, 0, 0)
	G.flags["balloon_bike"] = [to.x, to.z] # where you left it
	_leave_bike(to)


func _leave_bike(to: Vector3) -> void:
	to.y = p.floor_at(to)
	node("bike").position = to
	p.things["bike"].at = to


func _grey(_id: String) -> void:
	g.cam(node("grey"), 26.0)
	await g.talk(["It takes up the whole of the road. It's the color of a Sunday with nobody in. NOTHING HAPPENS HERE.", ["You", "Pim? Whose is this one?"], ["Pim", "..."], ["Pim", "It's Ned's."], ["You", "Who's Ned?"], ["Pim", "My BROTHER. He went to the city. He's got a job with a LANYARD. And he got on the bus, and I said, why are you going? And he said, because nothing happens here."],
		["Pim", "So I started a paper."], ["Pim", "I send him it. Every day. The goose, and the pillow, and the... every DAY, so he'd SEE. That's a hundred and ninety-one. He's never written back."], "The rope's tied to the handlebars. Pim's been towing it.", ["You", "Have you ever looked around the other side?"], ["Pim", "It's TWO LANES WIDE."], "You go around the other side.",
		"There's writing on it. It's ballpoint. It goes all the way down.", "\"PIM. I read them out at lunch. Everybody comes. We've got a chart up, for the goose. I tell them, that's where I'm from. I should have written. I didn't have any news. NED.\""])
	Sound.play("chime")
	await g.talk([["Pim", "..."], ["Pim", "They've got a CHART?"], ["Pim", "He's got NO NEWS. He's in the CITY, and he's got NO NEWS!"], "Pim lets go of the rope. You don't think Pim means to."])
	await _lets_go()
	await g.talk(["There's only sky, where it was. The whole street goes \"OH\", and moves."])
	g.cam_back()


## Up it goes, past the chimneys. It's been wanting to for a hundred and ninety-one days.
func _lets_go() -> void:
	if g.robot: return
	var n := node("grey")
	var y := n.position.y
	g.cam(n.position + Vector3(0, 5.0, 0), 30.0)
	var t := n.create_tween()
	t.tween_property(n, "position:y", y - 0.5, 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(n, "position:y", y + 34.0, 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await g.wait(1.0)
	Sound.play("whoosh", -6.0, 0.6)
	await t.finished
	n.visible = false
	g.stage.shake = 0.25
	Sound.play("aah", -4.0, 1.1)
	for i in _up.size(): # everybody, at last
		var b: Node3D = _up[i][0]
		b.create_tween().tween_property(b, "position:x", b.position.x + 4.0, 2.4).set_trans(Tween.TRANS_SINE).set_delay(fmod(i * 0.13, 0.6))
	await g.wait(1.6)


func _press(_id: String) -> void:
	await g.talk([["The Press", "Mmmf. Phoo. At LAST. I've been holding this front page since NINE. My jaw's gone."], ["The Press", "What's it to be? It's got to be big. It's got to be TRUE. It's got to fit."], ["Pim", "I don't... I can't pick. It's too BIG. It's the biggest thing there's ever BEEN, it's waking UP. What if I put the wrong thing?"], ["Pim", "You do it. You were THERE."]])
	var l := ["NOTHING HAPPENS HERE (ALL AT ONCE)", "EVERYBODY HOME", "IT WAS UNDER US THE WHOLE TIME"]
	var i := await g.ask("You", "What goes on the front page?", l)
	G.flags["headline2"] = l[i]
	Sound.play("thud")
	Sound.play("paper")
	await g.talk([["The Press", ["Ha! Ha ha! Oh, that's going to look LOVELY next to a crossword.", "Two words. That's how you know. Hold on, I've got something in my roller.", "Seven words. I'll have to use the small teeth. It's worth it."][i]], "KA-CHUNK. KA-CHUNK. KA-CHUNK.", ["Pim", "...can I hold the first one?"], "Pim holds it by the edges. The ink's wet. It says so. \"INK: WET.\"",
		["Pim", "I'm not going to print it yet. I'm going to wait till it's HAPPENED."], ["Pim", "That's called ETHICS."]])
	after("balloon_press")


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
