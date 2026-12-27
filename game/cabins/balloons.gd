class_name StayBalloons
extends Cabin
## Cabin A, on the first stay. It's a party, above the clouds. Everybody at it's a balloon, and one of them's Dad.

const LOOSE := [Vector3(20, 0, 46), Vector3(34, 0, 24), Vector3(58, 0, 44), Vector3(66, 0, 26), Vector3(16, 0, 28), Vector3(44, 0, 50)]
const STRINGS := [Vector3(16, 0, 44), Vector3(14, 0, 24), Vector3(34, 0, 18), Vector3(62, 0, 22), Vector3(66, 0, 46)]
var _t := 0.0
var _kids: Chase
var _bob: Array = []
var _tied: Array = [] # everybody who's holding on
var _high := 0.0 # how far up everybody's gone


func _init() -> void:
	key = "balloons"
	guest = "Dad"
	titles = ["Hi, Sweetheart", "Dad Jokes", "Proud", "Hi, Sweetheart, again"]
	stand = [66.6, 55.6, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find somebody with feet", "sub": "There's one person here who isn't tied to anything.", "at": "@Wren", "do": _hello},
		{"id": "dad", "goal": "Meet her dad", "sub": "Red. Round. Mustache.", "at": "@Dad", "do": _dad},
		{"id": "party", "goal": "Say hello to everybody", "sub": "They've been told you're coming. They've all dressed up.", "at": ["@Number Nine", "@The Poodle", "@Get Well Soon"], "do": _party},
		{"id": "pin", "goal": "See who's by the gate", "sub": "Everybody's gone very quiet, and very high up.", "at": "@The Pin", "do": _pin},
		{"id": "banner", "goal": "Put the banner up", "sub": "There's only one person here who's any good at that.", "at": "banner", "verb": "Pin it up", "do": _banner}], [
		{"id": "hello1", "goal": "See how Dad is", "sub": "You can't miss him. You could see him from the parking lot.", "at": "@Dad", "do": _hello1},
		{"id": "heat", "goal": "Turn the thermostat down", "sub": "Somebody's touched it.", "at": "heat", "verb": "68. Not a hair over", "do": _heat},
		{"id": "static", "goal": "Dust the static off Dad", "sub": "He's rubbed against the carpet. Half the party's stuck to him.", "at": "@Dad", "tool": "duster", "do": _static, "no": {"vacuum": "Now the vacuum's stuck to him.", "iron": "You're not taking an iron to a balloon. You're both clear about that.", "spray": "\"I've had my bath,\" says Dad."}},
		{"id": "kids", "goal": "Round up six small balloons", "sub": "That was a big spark. They've gone off like popcorn.", "start": _loose, "live": func(dt: float) -> bool: return _kids != null and _kids.tick(dt), "bot": func() -> Vector3: return _kids.nearest() if _kids else you(), "arrow": func() -> Vector3: return (_kids.nearest() if _kids else you()) + Vector3(0, 3.6, 0), "do": _rounded},
		{"id": "joke", "goal": "Help Dad with his speech", "sub": "He's got one joke. It's all in the pause.", "at": "@Dad", "do": _joke}], [
		{"id": "news", "goal": "See what's the matter with Wren", "sub": "She's sitting next to something under a sheet.", "at": "@Wren", "do": _news},
		{"id": "tell", "goal": "Go with Wren to tell Dad", "at": "@Dad", "do": _tell},
		{"id": "strings", "goal": "Fly around and fetch everybody", "sub": "Sit on the suitcase. Hold on to the string.", "live": _riding, "bot": _ahead, "arrow": func() -> Vector3: return _ahead() + Vector3(0, 5.4, 0), "do": _all_on},
		{"id": "launch", "goal": "Launch the boat", "sub": "There isn't any water. Nobody's mentioned it.", "at": "boat", "verb": "Give it a push", "do": _launch},
		{"id": "string", "goal": "See how Dad is", "at": "@Dad", "do": _string}], []][ch]


func build() -> void:
	dreamland(80, 62, "fff8fc", 15, "d8b0dc", 0.32, {"bg": Color("7a94e0"), "sun": Color("ffe0b0"), "se": 0.5, "rot": Vector3(-48, 24, 0), "sat": 1.12}, "party", 16.5)
	p.beyond = false
	p.low = -2.0
	p.cliff = Color("fff4fa")
	p.cliff_p = 15
	p.spots = {"in": Vector3(40, 0, 56)}
	_bob = []
	_tied = []
	_high = 0.0
	for x in range(22, 58): # a carpet, for the dancing, and for rubbing up against
		for z in range(18, 52):
			if Vector2(x + 0.5, z + 0.5).distance_to(Vector2(40, 35)) < 16.4: p.ground(x, z, 1, 1, Color("ffc8d4") if Vector2(x + 0.5, z + 0.5).distance_to(Vector2(40, 35)) > 15.0 or (x / 2 + z / 2) % 2 == 0 else Color("fff0d8"), 16)
	for i in 34: # it doesn't have sides. It's got a gradual loss of confidence
		var k := i * TAU / 34.0
		var q := Vector2(clampf(40.0 + cos(k) * 58.0, -0.6, 80.6), clampf(31.0 + sin(k) * 47.0, -0.6, 62.6))
		add("p_puff", q.x, q.y, 90.0 if absf(q.x - 40.0) > 40.4 else 0.0, {"n": i}, {"s": 1.0 + (i % 3) * 0.18})
	add("p_cake", 60.0, 41.6, 0, {}, {"id": "cake", "name": "The cake", "solid": true, "look": "There's nine candles. Nobody's nine. Nobody's blown them out, either. You don't, up here. You'd be calling somebody names."}); p.things["cake"].reach = 2.6
	# the big ones, that only come out for parades. They're on ropes, off the edge
	for q: Array in [[0, 34.0, -10.0, 25.0, 1.0, -2.5], [1, 66.0, -11.0, 10.0, 1.1, -3.0], [2, 90.0, -4.0, -10.0, 1.0, -1.0], [2, -9.0, 44.0, 60.0, 0.9, -2.0], [1, -10.0, 26.0, 70.0, 0.8, -3.0]]:
		var n := add("p_giant", q[1], q[2], q[3], {"n": q[0], "far": 1}, {"s": q[4]})
		n.position.y = q[5]
		_bob.append([n, q[5], 0.7, 0.4])
	add("p_castle", 14.0, 12.0, 20, {}, {"id": "castle", "name": "The bouncy castle", "solid": true, "look": "It's asleep. It's going up and down. Everybody's keeping their voices down, and their shoes off."}); p.things["castle"].reach = 6.0
	add("p_arch", 40.0, 50.0, 0, {}, {})
	add("p_arch", 74.6, 42.0, 90, {}, {"s": 0.8}) # the gate
	add("p_banner", 40.0, 25.0, 0, {"n": 0 if ch else 1}, {"id": "banner", "name": "A banner", "free": true, "look": "HI, SWEETHEART. He says it when he answers the phone. He says it when he doesn't know who it is."}); p.things["banner"].reach = 3.0
	for i in 5: # tables, held up by what's on them
		var q: Vector2 = [Vector2(24, 34), Vector2(56, 34), Vector2(30, 42), Vector2(52, 41), Vector2(66, 34)][i]
		add("table", q.x, q.y, i * 25, {}, {"solid": true})
	for i in 11:
		var q: Vector2 = [Vector2(6, 26), Vector2(8, 50), Vector2(26, 8), Vector2(34, 9), Vector2(63, 9), Vector2(74, 14), Vector2(74, 34), Vector2(73, 52), Vector2(26, 55), Vector2(56, 55), Vector2(8, 38)][i]
		_bob.append([add("p_bunch", q.x, q.y, i * 40, {"n": i}, {"solid": true}), 0.0, 0.12, 1.1])
	for i in 9: # nobody's introduced these
		var q: Vector2 = [Vector2(22, 31), Vector2(27, 36), Vector2(54, 31), Vector2(59, 36.4), Vector2(33, 44.4), Vector2(50, 43.6), Vector2(68, 31), Vector2(46, 32), Vector2(33, 32)][i]
		_bob.append([add("p_balloon", q.x, q.y, 20 + i * 9, {"c": Dreamy.hue(i * 0.11 + 0.05).to_html(false), "n": i % 3}, {"id": "small%d" % i, "name": "A small balloon", "free": true, "look": ["\"I'm holding on to a table. Or it is to me. We haven't discussed it.\"", "\"Have you met Dad? Everybody's met Dad.\"", "\"Somebody's going to let go of me one day, and I'll see everything.\"", "\"Is it cake time? It's always nearly cake time.\"", "\"I was blown up by a clown. He was very sad. He was very good at it.\"", "\"My cousin's a hot air balloon. He doesn't write.\"", "\"Don't look down. There isn't one.\"", "\"I say hi to every bird. One said it back.\"", "\"You've got feet. Do they go all the way down?\""][i]}), 0.0, 0.18, 1.4])
	for i in 26: # and everybody else
		var k := i * 2.4
		var r := 17.5 + fmod(i * 5.3, 9.0)
		var q := Vector2(40.0 + cos(k) * r * 1.25, 34.0 + sin(k) * r)
		if q.x < 4.0 or q.x > 76.0 or q.y < 5.0 or q.y > 58.0 or q.distance_to(Vector2(48, 17)) < 7.0 or q.distance_to(Vector2(14, 12)) < 9.0 or q.distance_to(Vector2(40, 56)) < 3.0 or q.distance_to(Vector2(60, 50)) < 3.5: continue
		_bob.append([add("p_balloon", q.x, q.y, 20 + i * 7, {"c": Dreamy.hue(i * 0.13).to_html(false), "n": i % 3}, {"s": 0.85 + (i % 4) * 0.12}), 0.0, 0.2, 1.1 + (i % 5) * 0.12])
	me("Number Nine", 27.0, 28.0, 20, 1.2, {})
	me("The Poodle", 54.0, 37.6, 30, 1.2, {})
	me("Get Well Soon", 61.0, 29.0, 10, 1.2, {})
	me("The Helium", 20.0, 40.0, 30, 1.2, {})
	me("The Long One", 71.0, 25.0, 0, 1.2, {})
	for x: String in ["Number Nine", "Get Well Soon", "The Long One"]: _bob.append([node("@" + x), 0.0, 0.14, 1.0 + x.length() * 0.05])
	add("p_thermo", 69.0, 20.0, 20, {"n": 1 if ch == 1 else 0}, {"id": "heat", "name": "The thermostat", "free": true, "look": "DO NOT TOUCH. He's written it on the front. He's written it on the back, for anybody who comes around that way."}); p.things["heat"].reach = 2.4
	add("p_boat", 48.0, 18.0, 180, {"n": 1 if ch > 2 else 0}, {"id": "boat", "name": "The boat" if ch > 2 else "Something under a sheet", "solid": true, "look": "It's boat-sized. It's boat-shaped. There's a sign on it that says NOT A BOAT."}); p.things["boat"].reach = 4.0
	if ch == 3: _away()
	match ch:
		0:
			who("Wren", 41.6, 46.0, 30)
			me("Dad", 40.0, 36.0, 10, 1.1, {})
			me("The Pin", 71.6, 45.4, 300, 1.2, {})
		1:
			who("Wren", 34.6, 38.0, 60)
			_cat(me("Dad", 40.0, 35.0, 10, 1.1, {"big": 3.2, "n": 1}), Vector3(0.3, 9.26, 0.2), 2.6)
			me("The Pin", 46.4, 26.0, 0, 1.2, {"n": 1})
			_reach_dad(5.0)
		2:
			who("Wren", 44.0, 21.0, 40)
			me("Dad", 34.0, 34.0, 20, 1.1, {"big": 1.3})
			me("The Pin", 46.4, 26.0, 0, 1.2, {"n": 1})
			for i in STRINGS.size(): add("p_bunch", STRINGS[i].x, STRINGS[i].z, i * 30, {"n": i * 3 + 1, "loose": 1}, {"id": "bunch%d" % i, "name": "Everybody", "free": true, "look": "They're all talking at once. They've got one string each, and they're offering you the end."})
		3:
			me("Dad", 40.0, 36.0, 10, 1.1, {"big": 1.3})
			me("The Pin", 46.4, 26.0, 0, 1.2, {"n": 1})
	bed(60.0, 50.0, 0, "e0506a")
	lines = {"@Dad": [[["Dad", "Are you warm enough, kiddo? I'm just asking. I'm not touching it."]], [["Dad", "I'm not lost. I know exactly where I am. I'm up."]]], "@Wren": [[["Wren", "He always waits at the window till you've gone. Then he waves again, in case."]], [["Wren", "He's always been like this. I don't mean round."]]],
		"@Number Nine": [[["Number Nine", "Upside down, I'm a six! Nobody ever asks!"]]], "@The Poodle": [[["The Poodle", "I'm one balloon, you know. All the way through. It's mostly attitude."]]], "@Get Well Soon": [[["Get Well Soon", "You look well. ...Did I do that?"]]],
		"@The Helium": [[["The Helium", "(very high up) Hello. Yes. This is my real voice. I'm a baritone."]]], "@The Long One": [[["The Long One", "I was going to be a sword. Then I was going to be a hat. I'm keeping my options open."]]], "@The Pin": [[["The Pin", "Don't mind me. Mind me a bit."]]]}
	fixes = {"@Dad": {"vacuum": [["Dad", "Whoa! Good suction. What's that, twelve amps?"]], "iron": [["Dad", "Let's keep that over there, kiddo."]], "spray": [["Dad", "Ah! Refreshing. I'm shiny now. How's that? Am I shiny?"]], "duster": [["Dad", "Ha! Ha ha! Not the knot! Not the knot!"]]}, "@The Pin": {"iron": [["The Pin", "I'm straight already. It's all I've got."]]}}


## One of the motel's own. He was after the string.
func _cat(on: Node3D, at_: Vector3, size: float, how := "loaf") -> void:
	var c := Kitty.make("Magnus")
	c.pose = how
	on.add_child(c)
	c.position = at_
	c.scale = Vector3.ONE * size


func _reach_dad(r: float) -> void: p.things["@Dad"].reach = r


## The boat's gone, but you can still see it, if you look right up.
func _away() -> void:
	if not p.things.has("boat"): return
	var n := node("boat")
	p.unblock(n)
	n.position = Vector3(30, 5.0, -4.0)
	n.rotation.y = 0.9
	_bob.append([n, 5.0, 0.4, 0.5])
	p.things.erase("boat")


func put_right(id: String) -> void:
	match id:
		"banner":
			swap("banner", "p_banner", {"n": 0})
			me("The Pin", 46.4, 26.0, 0, 1.2, {"n": 1})
		"heat":
			swap("heat", "p_thermo", {"n": 0})
			_cat(me("Dad", 40.0, 35.0, 10, 1.1, {"big": 1.7, "n": 1}), Vector3(0.2, 5.42, 0.15), 2.0)
			_reach_dad(3.0)
		"static":
			me("Dad", 40.0, 35.0, 10, 1.1, {"big": 1.3})
			if node("boat").get_child_count() < 2: _cat(node("boat"), Vector3(0, 1.8, -1.4), 1.5)
		"news":
			p.unblock(node("boat"))
			swap("boat", "p_boat", {"n": 1})
			p.block(node("boat").position, Vector3(2.4, 1.6, 5.6), 180.0, node("boat"))
			paths()
			p.things["boat"].name = "The boat"
		"tell":
			me("Dad", 34.0, 34.0, 20, 1.1, {"big": 1.9})
			p.drop("Wren")
			who("Wren", 45.0, 22.6, 200)
		"strings":
			for i in STRINGS.size(): _tie(i)
			_off()
		"launch":
			for n: Node3D in _tied: if is_instance_valid(n): n.queue_free()
			_tied = []
			p.drop("Wren")
			_away()
			p.things["@Dad"].reach = 2.4


func tick(dt: float) -> void:
	_t += dt
	_high = move_toward(_high, 3.0 if ch == 0 and (G.step_id == "v_balloons_pin" or G.step_id == "v_balloons_banner") else 0.0, dt * 9.0)
	for i in _bob.size():
		var q: Array = _bob[i]
		if is_instance_valid(q[0]): q[0].position.y = q[1] + (_high if q[1] == 0.0 else 0.0) + sin(_t * q[3] + i * 1.7) * q[2]
	if ch != 2: return
	if G.step_id == "v_balloons_strings" and g.riding == null and g.busy == 0 and not s.past("v_balloons_strings"): _on()
	if g.riding:
		g.you.pose = "sit"
		for i in _tied.size():
			var n: Node3D = _tied[i]
			var a := i * TAU / 5.0 + _t * 0.15
			var to: Vector3 = g.riding.position + Vector3(cos(a) * 3.6, 1.6 + sin(_t * 1.3 + i) * 0.25, sin(a) * 3.6)
			n.position = n.position.lerp(to, 1.0 - exp(-dt * 3.0))


## Up on the suitcase.
func _on() -> void:
	me("Dad", 34.0, 34.0, 20, 1.0, {"big": 1.9, "up": 3.4})
	g.riding = node("@Dad")
	g.ride_y = 1.5
	g.put_you(Vector3(34, 0, 34), 20)
	g.you.pose = "sit"
	g.riding.set_meta("id", "@Dad") # so that he isn't somebody to talk to, on the way
	g.cam(g.you, 23.0)


func _off() -> void:
	if g.riding:
		g.riding = null
		g.ride_y = 0.0
		g.you.pose = "stand"
		g.put_you(Vector3(45.6, 0, 26.0), 180)
		g.cam_back()
	me("Dad", 40.6, 20.0, 60, 1.1, {"big": 2.6})
	_reach_dad(3.0)
	for i in _tied.size():
		var n: Node3D = _tied[i]
		n.position = Vector3(48.0 + [-3.0, 0.4, -3.6, 1.8, -1.2][i], [1.4, 1.2, 1.2, 1.6, 2.6][i], 18.0 + [-2.4, -4.6, 0.6, -2.4, -5.0][i])


func _tie(i: int) -> void:
	var id := "bunch%d" % i
	if not p.things.has(id): return
	var n := node(id)
	p.unblock(n)
	p.things.erase(id)
	_tied.append(n)


## Whoever's nearest and hasn't been fetched. After that, the boat.
func _ahead() -> Vector3:
	var best := Vector3.INF
	for i in STRINGS.size():
		if p.things.has("bunch%d" % i) and (best == Vector3.INF or flat(you()).distance_to(STRINGS[i]) < flat(you()).distance_to(best)): best = STRINGS[i]
	return best if best != Vector3.INF else Vector3(45, 0, 25)


func _riding(_dt: float) -> bool:
	if g.busy > 0 or g.riding == null: return false
	for i in STRINGS.size():
		if not p.things.has("bunch%d" % i) or flat(you()).distance_to(STRINGS[i]) > 3.4: continue
		_tie(i)
		Sound.play("chime", -3.0, 0.8 + _tied.size() * 0.1)
		g.bark(["\"Hop on! There's room! There's always room!\"", "\"You've got a string? Everybody got a string?\"", "\"Mind your knots on the way up!\"", "\"I could do this all day. Is it all day? It's all day.\"", "\"That's everybody! Who's hungry?\""][_tied.size() - 1], node("@Dad"), 6.4)
	g.ui.goal("Fly around and fetch everybody", "%d of 5 bunches." % _tied.size() if _tied.size() < 5 else "To the boat.")
	return _tied.size() >= 5 and flat(you()).distance_to(Vector3(45, 0, 25)) < 4.0


# The first time

func _hello(_id: String) -> void:
	g.cam(Vector3(40, 3, 14), 52.0)
	await g.talk(["Cabin A's got no ceiling. It's got a party. It's all balloons, and it's a very long way up."])
	g.cam_back()
	await g.talk([["Wren", "Oh, thank goodness. Feet."], ["You", "Housekeeping. Is this your room?"], ["Wren", "It's my dad's. I'm just visiting. I come up most Sundays."], ["You", "Which one's your dad?"], ["Wren", "The balloon."], ["You", "..."], ["Wren", "The one with the glasses."]])


func _dad(_id: String) -> void:
	g.cam(node("@Dad"), 9.0)
	await g.talk([["Dad", "HI, SWEETHEART!"], ["Wren", "That's not me, Dad. I'm over here."], ["Dad", "I know that! I say it to everybody. That way I've never missed you once."], ["Dad", "You must be Housekeeping. I'm Dad."], ["You", "You're a balloon."], ["Dad", "Hi, a Balloon. I'm Dad."]])
	var i := await g.ask("Dad", "Did you get that one, or should I go around again?", ["\"I got it.\"", "\"Does it bother you? Being a balloon?\"", "\"Has he always been like this?\""])
	await g.talk([[["Dad", "You got it! Twenty years I've been waiting for somebody to get it! Wren! Housekeeping got it!"], ["Dad", "Bother me? I've lost weight. I've got a better view. My knees haven't hurt since I stopped having them."], ["Wren", "Yes. He didn't used to be round. Otherwise, yes."]][i]])
	await g.talk([["You", "What's the suitcase for?"], ["Dad", "It's so I don't float off in the middle of a sentence. I like to finish a sentence."], ["Dad", "Go and say hi to the gang! Tell them I sent you! They'll know! I send everybody!"]])
	g.cam_back()


func _party(id: String) -> void:
	match id:
		"@Number Nine": await g.talk([["Number Nine", "Is anybody turning nine? Is it you? Are you nine?"], ["You", "Not lately."], ["Number Nine", "That's all right. I've got it narrowed down. It's somebody."], ["Number Nine", "Dad had a birthday. I went along. He wasn't nine. He said, \"I am per leg.\" He hasn't even got legs! He's so good!"]])
		"@The Poodle": await g.talk([["The Poodle", "I'm a purebred. I'm fourteen twists. Do you know who did me? A man at a mall. He did me in nine seconds, and he looked me in the eye the whole time."], ["You", "It's lovely work."], ["The Poodle", "I know. Dad throws a stick for me. I can't bring it back. I'd be a different animal."]])
		_: await g.talk([["Get Well Soon", "How are you? No, really. How are you?"], ["You", "I'm fine, thanks."], ["Get Well Soon", "It's working."], ["Get Well Soon", "I was bought for somebody, and they got well, and nobody took me down. I've been up ever since. I'm the longest thing that's ever gone right for them."]])
	if ["@Number Nine", "@The Poodle", "@Get Well Soon"].filter(func(k: String) -> bool: return not G.did("v_balloons_party:" + k)).size() <= 1:
		Sound.play("pin", -4.0, 1.4)
		await g.talk(["Something goes \"tink\", over by the gate.", "The whole party goes up ten feet, all at once, and stays there."])


func _pin(_id: String) -> void:
	await g.talk([["The Pin", "Hello. I've brought a card. It says HI. I did it in big letters, so people could read it from a long way off. They mostly are."], ["You", "You're a pin."], ["The Pin", "I've never popped anybody! I've never even leaned on anybody! I just like parties! I can hear them from my cushion!"],
		["The Pin", "I got as far as the gate, last time. Somebody said \"eek\". It was a very quiet \"eek\". They were being nice about it."]])
	var i := await g.ask("The Pin", "Should I go? I can go.", ["\"What are you good at?\"", "\"You could stand near me.\"", "\"Did you know the banner's on the floor?\""])
	await g.talk([["The Pin", ["Notices. I'm very good at notices. I once held up a lost cat for a year. They found him. I felt awful, I'd gotten to like him.", "Near you? How near? ...This near? Oh, that's very near.", "It's on the floor? With all the people it's got to say hi to?"][i]], "You both look at the banner. It's in a heap. A balloon tried it earlier. A balloon doesn't have anything to push with."])


func _banner(_id: String) -> void:
	await g.talk([["You", "Everybody! This is The Pin! It's here to put your banner up!"], "Nobody says anything. There's a lot of squeaking.", ["Dad", "Well, about time! Come on in! Get the pin a chair!"], ["Dad", "Does it need a chair? Get it a cushion!"]])
	Sound.play("pin", 0.0, 1.0)
	put_right("banner")
	Sound.play("pin", 0.0, 1.3)
	g.cam(node("banner"), 16.0)
	await g.talk(["One corner. The other corner. It goes up as straight as anything.", ["Number Nine", "It's got a point, and it's helping!"], ["The Pin", "..."], ["The Pin", "Is this it? Am I at it? Is this what it's like when you're at it?"]])
	g.cam_back()
	await g.talk([["Dad", "See, that's all it is, kiddo. You leave a bit of room, and you ask them what they're good at."], ["Dad", "And you keep them away from the bouncy castle."]])


# The second time

func _hello1(_id: String) -> void:
	g.cam(Vector3(40, 5, 32), 21.0)
	await g.talk([["Dad", "HI, SWEETHEART!"], "It moves your hair.", ["You", "You've gotten bigger."], ["Dad", "Warm air! It's only science! Somebody's touched the thermostat!"], ["Wren", "He's rubbed on the carpet, as well. He's got a menu on him. That's somebody's sock."], ["Dad", "That's my sock. I've been wondering. I don't know why I packed them."], ["You", "Is that a cat?"], ["Dad", "He was after my string. I haven't liked to say anything. He's settled."]])
	g.cam_back()


func _heat(_id: String) -> void:
	await g.talk(["It says 91. There's something long and green next to it, looking at the sky.", ["The Long One", "I was cold. There's a lot of me."], ["You", "You touched the thermostat."], ["The Long One", "I leaned."]])
	Sound.play("tick", 0.0, 0.8)
	put_right("heat")
	Sound.play("whoosh", -6.0, 0.7)
	g.cam(node("@Dad"), 18.0)
	await g.talk(["Tick. Tick. Sixty-eight. Over there, Dad goes \"ffffff\", and comes down to about the size of a shed.", ["Dad", "I felt that! Who's got that down to sixty-eight? That's a beautiful number! That's money in the bank!"]])
	g.cam_back()


func _static(_id: String) -> void:
	await g.talk([["Dad", "Mind the cat."], "You mind the cat. You start at the top, and do it in circles. He crackles. Every hair on your arm's trying to join in.", ["Dad", "Ha! Ha ha! It's building up! It's building up, kiddo! Stand well b-"]])
	Sound.play("crackle", 0.0, 0.8)
	await g.ui.fade(1.0, 0.08, Color("fffbe0"))
	put_right("static")
	await g.ui.fade(0.0, 0.5)
	await g.talk(["ZAP.", "The menu lands on a table, open at the desserts. The cat lands on the sheet by the wall, and carries on. The sock goes a very long way.", ["Dad", "I feel fantastic. Did everybody feel that?"], "Everybody felt that. The six little ones by the cake aren't by the cake."])


func _loose() -> void:
	if _kids and not _kids.left.is_empty() and is_instance_valid(_kids.left[0][0]): return
	_kids = Chase.on(g, "Round up six small balloons", LOOSE,
		func(i: int, at_: Vector3) -> Node3D: return add("p_balloon", at_.x, at_.z, i * 50, {"c": Dreamy.hue(i * 0.16 + 0.1).to_html(false), "n": 1}, {"s": 0.95}),
		["Got its string. It says again. Again.", "\"I went all the way over there!\"", "It's still crackling. So are you, now.", "\"Did you see me? Did Dad see me?\"", "This one thinks it was chasing you.", "Six. They want to know if he can do it on Thursday."], 4.4)
	_kids.fly = 0.9


func _rounded(_id: String) -> void:
	await g.talk([["A Small Balloon", "Is Dad doing his speech? He does a speech. There's a joke in it."], ["You", "Is it good?"], ["A Small Balloon", "We don't know. He always laughs before the end."]])


func _joke(_id: String) -> void:
	await g.talk([["Dad", "Right. Now. It's a good one. I've had it since Wren was four. I've never got to the end of it."], ["Dad", "It's the pause. You've got to leave a pause. I get to the pause, and I think about what's coming, and I go."], ["You", "I'll count you in."]])
	var how := await g.play(Small3.Hush.new({"head": "The pause", "who": "balloon", "yes": "He held it.", "no": "Pffft- ha! Ha! Sorry. Sorry. Go again.", "then": "Pffft. Never mind. Next bit.", "rounds": ["\"Why did the balloon go to school?\"", "Not yet. Look at the ceiling. There isn't one", "Here it comes. Wait for all of them"]}))
	g.cam(node("@Dad"), 11.0)
	await g.talk([["Dad", "Why did the balloon go to school?"], ["Dad", "..."], ["Dad", "Because he wanted to be a little brighter! No. Higher! Higher education! Wait."] if how < 0.5 else ["Dad", "Higher education."]])
	Sound.play("chime")
	await g.talk(["There's a silence. It goes all the way out to the edge, and it comes back.", ["The Pin", "Heh."], "And then the whole sky's laughing. The castle wakes up. The big duck goes \"HONK\".", ["Wren", "That's it? Twenty-six years, and that's the end of it?"], ["Dad", "Worth it?"], ["Wren", "...It's so bad, Dad."], ["Dad", "Thank you, sweetheart."]])
	g.cam_back()
	await g.talk(["He's a bit bigger than he was a minute ago. You look over at the thermostat. It says 68.", ["Wren", "It isn't the heat. He does that when he's pleased."]])


# The third time

func _news(_id: String) -> void:
	await g.talk([["Wren", "I've got to tell him something. I've been going to tell him for four Sundays."], ["You", "Is it about the thing under the sheet?"], ["Wren", "What thing?"], ["You", "The one that says NOT A BOAT."], ["Wren", "..."]])
	Sound.play("rustle")
	put_right("news")
	g.cam(node("boat"), 14.0)
	await g.talk(["It's a boat.", ["Wren", "I made it. In the garage. Out of his wood, and his tools, and a book. I'm going to go right around in it. The world. It'll be about a year."], ["Wren", "I've never been further than the lake. Who's going to come up on Sundays?"]])
	g.cam_back()
	var i := await g.ask("Wren", "What if he goes small?", ["\"Then we'll wait till he's done.\"", "\"Have you ever seen him go small?\"", "\"I'll come with you.\""])
	await g.talk([["Wren", ["We'd wait. Yes. All right. That's what he'd do.", "...No. I've seen him go quiet. He fixed a gutter.", "Would you? You can hold my hand. You can hold the duster, I'll hold your hand."][i]]])


func _tell(_id: String) -> void:
	var w := p.folk.get("Wren") as Node3D
	if w: w.position = Vector3(36.6, 0, 36.4)
	g.cam(node("@Dad"), 12.0)
	await g.talk([["Dad", "HI, SWEETHEART!"], ["Wren", "Hi, Dad. I made a boat."], ["Dad", "..."], ["Wren", "I used your good wood. I'm going to sail it around the world. I leave tonight. I'd have said, only I didn't know how to say it, so I made the boat first."], ["Dad", "..."], "He doesn't say anything. You've never heard it before. It's very round.", ["Dad", "Did you seal the ends?"], ["Wren", "Twice."], ["Dad", "Did you use the brass screws?"], ["Wren", "They're the only ones that don't rust. You told me when I was six."]])
	Sound.play("whoosh", -3.0, 0.6)
	put_right("tell")
	var n := node("@Dad")
	n.scale = Vector3.ONE * 0.75
	grow(n, 1.1, 1.6)
	g.cam(n, 19.0)
	await g.talk([["Wren", "Dad? Dad, you're... Who's touched the thermostat?"], ["Dad", "Nobody's touched it."], ["Dad", "She made a boat! Did you hear that? Brass screws! Everybody! MY KID MADE A BOAT!"], "It's sixty-eight degrees. He's as big as a house, and he's still going.", ["Dad", "Well, come on! It won't launch itself! There's no water!"], ["Dad", "Kiddo! Get on the suitcase! We'll need everybody!"]])
	g.cam_back()


func _all_on(_id: String) -> void:
	put_right("strings")
	await g.talk([["Dad", "Tie on! Anywhere! Is that a bowline? That's a beautiful bowline, who did that?"], ["The Pin", "I did. I held it while they tied it. I didn't even wobble."], ["Dad", "There's five bunches, and one whale, on a rope. That ought to do it. What's a boat weigh?"], ["Wren", "It's written on the side."], ["Dad", "..."], ["You", "It says HI, SWEETHEART."], ["Wren", "It's what it's called."], "He goes up another size. You have to take a step back."])


func _launch(_id: String) -> void:
	var b := node("boat")
	var w := p.folk.get("Wren") as Person
	g.put_you(Vector3(52.0, 0, 23.0), 200)
	g.cam(Vector3(48, 4, 16), 27.0)
	if w:
		w.position = Vector3(48.0, 0.95, 17.4)
		w.pose = "sit"
	await g.talk([["Dad", "Have you got your sweater?"], ["Wren", "Yes, Dad."], ["Dad", "Have you got your other sweater?"], ["Wren", "I'm wearing it."], ["Dad", "Call me when you get there. Call me when you set off. Call me in the middle, if there's a nice bit."], "You put your shoulder against it. You push. It doesn't move, and it doesn't move."])
	Sound.play("creak")
	Sound.play("whoosh", -2.0, 0.8)
	var up: Array = [b, w] + _tied
	for n: Node3D in up:
		if n == null: continue
		var t := n.create_tween()
		t.tween_property(n, "position", n.position + Vector3(0, 6.5, -3.0), 3.4 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	await g.wait(1.6)
	await g.talk(["And then it isn't touching anything.", ["Wren", "DAD! IT FLOATS!"], ["Dad", "OF COURSE IT FLOATS! YOU MADE IT!"]])
	g.cam(Vector3(46, 6, 4), 46.0)
	Sound.play("win")
	await g.talk(["It goes up past the banner. It goes up past the whale, and the whale turns around to look.", "Everybody's got a string. Everybody's got hold of the same boat. You didn't know you could hear a balloon cheer. It's mostly squeaking.", "She waves till she's about the size of a button. Then she waves again, in case."])
	await g.ui.fade(1.0, 0.5, Color("fff4e8"))
	put_right("launch")
	g.cam_back()
	await g.ui.fade(0.0, 0.6)


func _string(_id: String) -> void:
	g.cam(node("@Dad"), 14.0)
	await g.talk([["You", "Are you all right?"], ["Dad", "Me? I'm great. I'm a bit... it's the wind. It's windy, up here, around the glasses."]])
	Sound.play("beep", -2.0, 1.4)
	await g.talk(["The suitcase starts ringing. You open it for him. There's one phone in it, and nothing else.", ["Dad", "HI, SWEETHEART!"], ["Wren", "(very small, and very clear) Hi, Dad. I'm at the first nice bit."], ["Dad", "Is it nice?"], ["Wren", "It's so nice, Dad."],
		"He listens for ages. He nods. She can't see him nod. He knows that.", ["Dad", "You know, everybody thinks it's them holding on to my string."], ["Dad", "I've had the other end of hers since she was seven pounds. It's a good long one. It goes all the way around."], ["Dad", "Well! That bed won't make itself! ...Ha. It would if it was water. No. Hang on. I'll get it."]])
	g.cam_back()


func bye() -> Array:
	return [[["Dad", "Lovely place! Great towels! I got on the ceiling for a bit. You've got a cobweb up there. I said hi to it."]], [["Dad", "I touched your thermostat. I just want to be honest. I turned it down."]], [["Dad", "She called again! There's a dolphin! She put it on!"], ["Dad", "I'm staying on for a while, if that's all right. There's a good signal by the cabins, if I let my string out."]], [["Dad", "Leave the light on when I go out. No, turn it off. I'm not paying to light the- it's your light. Leave it on!"]]][ch]


func dressed(v: int) -> Dictionary: return {"big": [1.0, 1.0, 1.05, 1.2][mini(v, 3)]}


func chats(v: int) -> Array:
	var l: Array = ["I'm tired. Hi, Tired, I'm Dad! ...I do both parts, if nobody's around.", "I've had a look at your gutters. I was up there anyway. Those are good gutters.", "Do you know why they put the ice machine outside? So it can chill."]
	if v > 1: l += ["Walt and me talked about lumber for two hours. I've never been so happy.", "I left a pause this morning. A good one. Gil's still in it."]
	if v > 2: l += [[["Dad", "She's past the big rocks. She's having soup."], ["You", "Did she say that?"], ["Dad", "She held the phone near the soup."]], ("Somebody was up early this morning, looking at the sky, over that way. Big fella. Somebody else's kid, I guess. I said \"HI, SWEETHEART!\" You should've seen the smile. It took about a minute to get all the way across." if G.day < Days.DONE else "The big fella's asleep, over that way. Somebody else's kid, I guess. I said \"night, sweetheart\", as quiet as I could. I still got a smile. It took about a minute to get all the way across.")]
	return l


func again_lines() -> Array: return ["HI, SWEETHEART! We're having a party! It's for a Tuesday! Nobody'd ever thrown one!", "She sent a postcard! It's got a balloon on it! It's a bit like my cousin!", "The Pin's got its own cushion now! It's got its name on it! Nobody sits there! We all remember!"]
