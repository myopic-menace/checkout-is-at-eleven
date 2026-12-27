class_name ChapterYou
extends Chapter
## Four: Do Not Disturb. There's one bed that you've never made.

const FIRST := [Vector2(22, 38), Vector2(30, 33.6), Vector2(41, 38)]
const NEXT := [Vector2(15, 33), Vector2(49, 33.4), Vector2(52, 42), Vector2(13, 43)]
## Where the rest of them come up, two or three at a time, while you're seeing to those.
const REST := [Vector2(5, 30), Vector2(59, 30), Vector2(5, 35), Vector2(59, 35), Vector2(5, 40), Vector2(59, 40), Vector2(5, 45), Vector2(59, 45), Vector2(18, 50), Vector2(46, 50), Vector2(24, 50.4), Vector2(52, 50.4)]
const DOORS := [Vector2(20, 25.6), Vector2(33, 24.6), Vector2(46, 25.6)]
const HELP := [["Harlan", 28.0, 41.0, 60], ["June", 36.0, 41.6, 330], ["Odette", 19.0, 35.0, 60], ["Aldo", 45.0, 36.4, 300], ["Professor Abara", 52.0, 37.0, 250], ["Mavis", 25.4, 35.4, 40], ["Reggie", 38.0, 33.4, 300], ["Flo", 15.6, 39.6, 60]]
var _t := 0.0
var _still := 0.0
var _gap := 0.0
var _made := 0
var _was := Vector3.ZERO
var _told := 0.0


func _init() -> void:
	key = "you"
	guest = "You"
	own = "You"
	room = 0
	called = "Do Not Disturb"
	number = "The Night Off: Four"
	picture = "title-rabbit"
	note = "\"Room 0's booked for tonight. We've got a name for it. Come and see. No rush. M.\""
	asks = [["Maureen", "There's only the one arrival today. I've put them in Room 0."], ["You", "That's my room."], ["Maureen", "Is it?"], "She turns the register around. She's put a ruler under the line, so that there can't be any mistake about it.",
		func() -> void: await g.talk([["Maureen", "\"%s.\" One night. No luggage. \"Has been on their feet since they got here.\"" % (G.called if G.called != "" else "Housekeeping")]]),
		["You", "I can't be a guest. I work here."], ["Maureen", "The sea said the same thing, love. It didn't even take its coat off."]]
	so_far = "The Night Off, four: had one."
	paper = ["THE YAWNER. Quiet edition. Turn the pages slowly.", "ROOM 0 TAKEN.", "HOUSEKEEPING HAS DAY OFF. Town copes. Town copes fine. Do not go and check.", "Weather: whatever they'd like."]
	since = {"Maureen": "I've put you down for Thursdays. It's in ink. I pressed quite hard.", "Otis": "I've got the ears. I've got them. It's all in the thumbs. Yours looked like a mitten that had had some news.", "Walt": "I do the bottom left. I always have. You were going to find a wrench in there, sooner or later.",
		"Doris": "You sleep with your mouth open, dear. We all do. It's how you know it's working.", "Bev": "You didn't clear one plate, hon. I was so proud. I had to sit down. I don't sit down.", "Pim": "I'm not printing it. It's the best story I've ever had, and I'm not printing it. It's yours.",
		"Nell": "I had nineteen calls for you, sugar, and I told every one of them you were busy.", "Mae": "Nobody got you out of that chair. I'd put a pie on your lap. It's an old trick.", "Kit": "Somebody asked if we had a card of the housekeeper. I said, not for sale.",
		"Dr. Lindqvist": "I put one needle on you. It drew a line, and then a hill, and then it drew a small house. I have no explanation. I have framed it.", "Gil": "WORLD'S BEST... no. I'm keeping that one for a mug.", "Lou": "I went around the building twice, and told the coyotes to use their inside voices.",
		"Mavis": "I did your pillow, dear, on the Tuesday. I hummed into it. Did it work?", "Leon": "I did a sheet once. I did it front crawl.", "June": "The corners were mine. On the ninth. I'd hoped you'd notice.", "Dotty": "I stood outside and I counted for you, dear. You went off at four. Four!"}


func dream_name() -> String: return "One More Bed"


# ---------------------------------------------------------------- the day

func steps() -> Array:
	var in_ := visit()
	for st: Dictionary in in_: st.place = "dream_" + key
	return day() + in_ + evening()


func day() -> Array:
	return [
		{"id": "work", "goal": "Find something to do", "sub": "Ask Bev, Walt and Doris. There's bound to be something.", "at": ["@Bev", "@Walt", "@Doris"], "hour": 9.5, "do": _work},
		{"id": "cart", "cart": false, "goal": "Get your cart back", "sub": "It isn't where you left it. Otis is on the desk, and it's daytime.", "at": "@Otis", "hour": 11.0, "do": _cart},
		{"id": "hang", "cart": false, "goal": "Hang the sign on your door", "sub": "It's light work. It's the only job going.", "at": "hanger", "verb": "Hang it up", "do": _hang},
		{"id": "go", "cart": false, "goal": "Lie down", "sub": "It's ten past twelve. In the day.", "at": "yourbed", "verb": "Lie down, I suppose", "hour": 12.2, "do": _lie}]


func evening() -> Array:
	return [
		{"id": "up", "cart": false, "goal": "See who's whispering", "sub": "It's past five. There's somebody outside your door. There are several somebodies.", "at": "@Pim", "hour": 17.4, "do": _caught},
		{"id": "rota", "cart": false, "goal": "Read what's on the wall", "sub": "It's behind the desk. It's always had a coat hung on it.", "at": "rota", "verb": "Read it", "do": _rota},
		{"id": "form", "cart": false, "goal": "Talk to Maureen", "sub": "She's got something behind her back.", "at": "@Maureen", "do": _form},
		{"id": "supper", "cart": false, "goal": "Sit down", "sub": "They've put tables out in the road. One chair's got your name on it.", "at": "seat", "verb": "Sit down", "hour": 19.4, "do": _supper},
		{"id": "night", "cart": false, "goal": "Go to bed", "sub": "You didn't wash up. They wouldn't let you see the sink.", "at": "yourbed", "verb": "Have a look", "hour": 21.5, "do": _fold},
		{"id": "hall", "place": "hall", "goal": "Say goodnight to Room 11", "sub": "Down the hall. Keep going.", "at": "door11", "verb": "Knock", "do": _hall},
		{"id": "bye", "goal": "Go and see Maureen", "sub": "It's twenty past eleven. In the morning.", "at": "@Maureen", "hour": 11.35, "do": _bye}]


func guests(step: String) -> Dictionary:
	match step:
		"work": return {"Walt": [44.6, 21.0, 60]}
		"cart", "hang", "go": return {"Otis": [57.2, 14.2, 330]}
		"up", "rota", "form": return {"Pim": [53.4, 7.6, 250] if step == "up" else [55.4, 15.4, 330], "Maureen": [54.6, 12.6, 250], "Otis": [53.0, 14.6, 200], "Walt": [57.4, 14.4, 250], "Doris": [59.4, 13.8, 260], "Bev": [59.6, 15.8, 260], "Nell": [57.8, 16.4, 250]}
		"supper": return {"Maureen": [59.4, 39.2, 0, "sit"], "Otis": [55.0, 39.0, 0, "sit"], "Walt": [53.4, 39.2, 0, "sit"], "Doris": [57.0, 39.0, 0, "sit"], "Pim": [61.2, 39.2, 0, "sit"], "Bev": [63.4, 39.0, 0, "sit"], "Mae": [65.2, 39.2, 0, "sit"], "Nell": [67.0, 39.0, 0, "sit"], "Kit": [68.8, 39.2, 0, "sit"], "Gil": [53.6, 43.4, 180, "sit"], "Lou": [55.4, 43.6, 180, "sit"],
			"Dr. Lindqvist": [57.2, 43.4, 180, "sit"], "June": [59.0, 43.6, 180, "sit"], "Mavis": [63.4, 43.6, 180, "sit"], "Leon": [65.2, 43.4, 180, "sit"], "Aldo": [67.0, 43.6, 180, "sit"], "Dotty": [68.8, 43.4, 180, "sit"], "Reggie": [51.4, 41.4, 90, "sit"], "The Tide": [71.8, 42.6, 270, 0.9]}
		"bye": return {"Maureen": [54.4, 20.4, 0]}
	return {}


func dress(step: String) -> void:
	match step:
		"cart", "hang", "go", "up", "rota", "form", "night":
			put("x_hanger", 53.3, 10.12, 0, {"n": 0 if step in ["cart", "hang"] else 1}, {"id": "hanger", "name": "A hook, by your door", "y": 1.1, "look": "DO NOT DISTURB. It's the right way up."})
			s.town.p.things["hanger"].at = Vector3(53.3, 0, 10.9)
	match step:
		"cart", "hang", "go": put("d_cart", 57.4, 16.6, 200, g.cart_looks(), {"id": "parked", "name": "The cart", "free": false, "look": "It's got its brake on. It's never had its brake on. It's looking straight ahead."})
		"up", "rota", "form":
			put("x_rota", 60.2, 10.12, 0, {}, {"id": "rota", "name": "A roster", "y": 1.0, "s": 1.1, "look": "It's got tomorrow filled in already."})
			s.town.p.things["rota"].at = Vector3(60.2, 0, 10.9)
			s.town.p.things["rota"].reach = 1.8
		"supper":
			for i in 2: put("d_feast", 57.0 + i * 8.2, 41.3, 0, {}, {"id": "feast%d" % i, "name": "The table", "free": false, "look": "There are four kinds of potato."})
			put("chair", 61.2, 43.4, 180, {"c": "4a90a0"}, {"id": "seat", "name": "A chair", "look": "It's got your name on it, in chalk."})
			for q: Array in guests(step).values(): if q.size() > 3 and q[3] is String: put("chair", q[0], q[1], q[2], {"c": "4a90a0"}, {"solid": false})
			for i in 4: put("bulb", 54.6 + i * 4.4, 41.3, 0, {"lc": "ffc070", "e": 2.2, "r": 8.0}, {"y": 2.4})
		"bye": s.nights.rabbit()


func says(step: String, who: String) -> Variant:
	if step in ["work", "cart", "hang", "go"]: return {"Maureen": "You're a guest, love. You can ask me for a towel, if you like. One towel.", "Mae": "Out of my kitchen. I mean it nicely. Out.", "Kit": "I was just going to dust that. I've dusted it. Look, it's done. It's been done for ages.", "Gil": "Nothing to see! Nothing to straighten! That sign's MEANT to be crooked!",
		"Leon": "You could float. No? You've got the look of somebody who's going to skim it.", "Pim": "I'm supposed to follow you, and say if you pick anything up.", "Nell": "I'll put you through to somebody who can help you do nothing. Hold the line. It's me. Do nothing, sugar.", "Mavis": "Come and sit by me, dear. I'm doing it too. There's a knack.",
		"Dr. Lindqvist": "You have a broom in your eyes. Please put it down.", "June": "I made my own bed this morning. It was a six. I am leaving it a six.", "Lou": "I've checked the trail. I've checked it for litter. There's nothing out there for you.", "Burt": "I was going to complain. I've folded it up very small, and I've put it away.", "Dotty": "Would you like to borrow a sheep?"}.get(who)
	if step in ["up", "rota", "form"]: return {"Otis": "I nearly told you nine times. I wrote it on my hand.", "Walt": "I squeak, when I'm trying not to laugh. It's the boots. I'm saying that it's the boots.", "Doris": "I did the hems. Nobody looks at a hem. But you'd have known.", "Bev": "I left you a mint, hon. On the twelfth. You slept on it.", "Nell": "I was lookout. I had a system of coughs.", "Pim": "I can do one ear.", "Maureen": "Don't you look at me like that. You'd have done the same. You did do the same."}.get(who)
	if step == "supper": return {"The Tide": ["It's under the table. It's got somebody's roll."], "Maureen": "Sit, love. It's getting cold, and we're none of us starting.", "Pim": "It's that chair. I did the chalk.", "Bev": "Don't you touch that ladle."}.get(who, "Sit down! Go on! We can't start till you do!")
	return null


func _work(id: String) -> void:
	var last := last_of("work")
	await g.talk({"@Bev": [["You", "I could do the plates."], ["Bev", "What plates, hon?"], "There's a stack of them as high as the coffee machine. She takes a step to the left, so that she's in front of it. It's still there on both sides.", ["Bev", "What plates?"]],
		"@Walt": [["You", "Have you got anything that squeaks?"], ["Walt", "The gate."], ["You", "I'll do the gate."], ["Walt", "I've done the gate! I did it at five this morning! I did it so that you couldn't ask me!"], "He looks as if he might cry. He's holding a very small can of oil."],
		"@Doris": ["You pick up a towel. She takes it off you.", "You pick up another one. She takes that. It goes on like this for some time.", ["Doris", "I can do this all day, dear. I had four boys."]]}[id])
	if last: await g.talk(["That's everybody. There isn't a crumb. There isn't a crooked picture. The whole town's holding its breath, with a duster behind its back.", ["You", "...I'll just get the cart."], "The cart isn't there."])


func _cart(_id: String) -> void:
	await g.talk([["You", "You're on at six, Otis."], ["Otis", "I swapped. With me."], ["You", "Where's my cart?"], ["Otis", "It came in here by itself. It's parked. It's put its own brake on. I never touched it."], ["The Cart", "(...squeak.)"], ["You", "I've got to do something."], ["Otis", "Why?"],
		"It isn't a trick. He's really asking. He's a man who sat up for nineteen years.", ["You", "In case somebody needs anything."], ["Otis", "I used to think that. I used to think that if I shut my eyes, it'd all stop. The ice. The sign. All of it."], ["Otis", "And then I did, and I came out in the morning, and it had all just been... going on. It was the nicest thing that anybody's ever done for me."]])
	await g.talk([["Otis", "Look, there is one job. It's not much. It's a sign needs hanging up."]])
	Sound.play("item")
	await g.talk(["It's red, and it's got a hole in the top for the hook. You must have straightened four hundred of them. You've never been on this side of one."])


func _hang(_id: String) -> void:
	Sound.play("pick", -6.0)
	await g.talk(["You hang it up. You straighten it. You go back, and you straighten it again.", ["Otis", "(not looking up) It's straight."]])


func _lie(_id: String) -> void:
	await g.to_bed()
	await g.talk(["You lie on top of the covers, with your shoes over the edge, so as not to make a mark.", "You've got a view of the ceiling. You've done it with a broom every Friday, and you've never once seen it. There's a stain on it like a duck."])
	await g.wait(0.8)
	Sound.play("squeak", -14.0)
	await g.talk(["It's all still going on out there. There's a cart. There's a door. There's a plate, going round and round on its edge.", "You sit up.", ["Bev", "(from across the street) I've got it!"], "You lie down.", "You'll just shut your eyes. You won't sleep. You'll only be a minute."])
	Sound.play("sleep")
	await g.ui.fade(1.0, 1.2)
	g.you.pose = "stand"
	await g.go("dream_" + key, "in", 225.0, key, ["Room 0", dream_name()])


# ---------------------------------------------------------------- the dream

func visit() -> Array:
	return [
		{"id": "hello", "goal": "See what there is to do", "sub": "There's always something to do.", "at": "@The List", "do": _hello},
		{"id": "beds", "goal": "Make the beds", "sub": "It's only three. You'll be sitting down by ten.", "at": ["bed0", "bed1", "bed2"], "verb": "Make it", "do": _make},
		{"id": "more", "goal": "Make the other beds", "sub": "It's only four.", "at": ["next0", "next1", "next2", "next3"], "verb": "Make it", "do": _more},
		{"id": "knock", "goal": "See what the little houses want", "sub": "Somebody's tugging on your sock.", "at": ["house0", "house1", "house2"], "verb": "Bend down", "do": _knock},
		{"id": "ask", "goal": "Ask The List what's at the bottom", "at": "@The List", "do": _bottom},
		{"id": "still", "goal": "Let them", "sub": "Stand still. It's harder than it looks.", "live": _standing, "bot": func() -> Vector3: return you(), "hide": true, "do": _stood},
		{"id": "in", "goal": "Get in", "sub": "It's the last one. It's yours.", "at": "bed", "verb": "Get in", "do": _in}]


func build() -> void:
	_made = 0
	_gap = 0.0
	_still = 0.0
	dreamland(64, 54, "c86a3a", 16, "b0785a", 0.48, {"bg": Color("1c1230"), "sun": Color("ffc078"), "se": 0.7, "rot": Vector3(-32, 52, 0), "sat": 1.12}, "you", 17.0)
	p.spots = {"in": Vector3(32, 0, 47)}
	var patch := ["c8603a", "e8c890", "a84a30", "d8a060"]
	for z in range(0, 54, 6): # it's a blanket. You'd know it anywhere
		for x in range(0, 64, 8): p.ground(x, z, mini(8, 64 - x), mini(6, 54 - z), Color(patch[(x / 8 + z / 6 * 3) % 4]).darkened(0.1), 16)
	for q: Array in [[16, 7, 6.5], [48, 7, 6.5]]: p.mound(q[0], q[1], q[2], 0.5, Color("c86a3a"), 16) # where the feet go. There aren't any in it
	for i in 3: add("x_seam", [10.0, 32.0, 54.0][i], 28.2, 0, {"w": 20.0}, {})
	add("x_seam", 32.0, 53.4, 0, {"w": 60.0}, {})
	# the town, about as high as your knee, and a bit more in the middle
	var k := 0
	for r in 9:
		for i in 20:
			var x := 7.4 + i * 2.6 + (r % 2) * 0.7
			var z := 5.6 + r * 2.15
			k += 1
			if Vector2(x, z).distance_to(Vector2(32, 9)) < 4.0 or absf(x - 32.0) < 1.5 and z > 9.0 or absf(z - 14.2) < 0.9 or k % 9 == 4 or x > 58.6: continue
			add("x_little", x, z, (k * 7 % 5 - 2) * 6, {"n": k}, {"s": 0.62 + (k % 3) * 0.14, "solid": true})
	for i in 7: add("x_little", 29.0 + i, 9.2 - absf(i - 3) * 0.7, 0, {"n": i * 4 + 3}, {"s": 0.9 + (3 - absf(i - 3)) * 0.22, "solid": true})
	for i in 3:
		add("x_little", DOORS[i].x, DOORS[i].y, 0, {"n": [4, 10, 2][i]}, {"id": "house%d" % i, "name": "A very small house", "s": 0.8, "solid": true, "look": "There's a light on in it. There's always a light on in it."})
		p.things["house%d" % i].reach = 1.8
	for i in 14: add("lamppost", 5.0 + i * 4.2, [28.8, 27.6][i % 2], 0, {}, {"s": 0.3})
	for i in 14: add("d_star", 3.0 + i * 4.5, 3.0 + (i * 5) % 9, i * 30, {"c": ["ffe08a", "ffc070"][i % 2], "s": 0.7}, {}).position.y = 9.0 + (i * 3) % 5
	add("d_bigmoon", 40.0, 0.6, 0, {}, {"s": 0.5}).position.y = 9.0
	add("d_giantlamp", 60.0, 21.0, 0, {}, {"s": 0.7, "solid": true})
	for i in 3: _bed("bed%d" % i, FIRST[i], i, 0)
	bed(32.0, 37.6, 0, "4a90a0")
	p.things["bed"].look = "This one's yours. It isn't on the list. It'll keep."
	p.things["bed"].use = true
	me("The List", 35.0, 44.0, 10, 1.15, {})
	add("bulb", 32, 42, 0, {"lc": "ffc890", "e": 2.2, "r": 15.0}, {"y": 5.0, "free": true})
	lines = {"@The List": [[["The List", "Don't mind me! You carry on! You're doing so well!"]], [["The List", "I'd help, only I'm paper."]]], "bed": ["You'll do that one last. You always do that one last.", "Later."]}
	fixes = {"@The List": {"iron": [["The List", "Oh. Oh, that's lovely. That's got all the creases out. I'm two inches longer."]], "vacuum": ["It gets hold of one end. There's a noise like a window blind.", ["The List", "...I felt that in my Wednesdays."]], "spray": [["The List", "I'll run! I'll run! I'll be illegible!"]]},
		"bed": {"duster": ["You dust it. It isn't dusty. Somebody else has been doing it."]}}


func _bed(id: String, at_: Vector2, n: int, made: int) -> void:
	add("x_streetbed", at_.x, at_.y, 0, {"n": made, "c": ["d85a6a", "3a8a8a", "e0a040", "7a6ab0", "6a9a5a"][n % 5]}, {"id": id, "name": "A bed", "solid": true, "s": 1.25, "look": "It's been slept in. Whoever it was, they enjoyed it."})
	p.things[id].reach = 2.1


func _spread(n: int) -> void: # there's always one more
	for i in n:
		if not p.things.has("rest%d" % i): _bed("rest%d" % i, REST[i], i + 2, 0)
	paths()


func _neat(id: String, n: int) -> void: swap(id, "x_streetbed", {"n": 1, "c": ["d85a6a", "3a8a8a", "e0a040", "7a6ab0", "6a9a5a"][n % 5]})


func put_right(id: String) -> void:
	if id.begins_with("beds:"): _neat("bed" + id.right(1), int(id.right(1)))
	if id.begins_with("more:"):
		_neat("next" + id.right(1), int(id.right(1)) + 3)
	match id:
		"beds":
			me("The List", 35.0, 44.0, 10, 1.15, {"n": 1})
			for i in 4: if not p.things.has("next%d" % i): _bed("next%d" % i, NEXT[i], i + 3, 0)
			for i in 4: if G.did("x_you_more:next%d" % i): _spread(so_many("more") * 3)
			paths()
		"more": _spread(REST.size())
		"ask": _come()
		"still":
			for i in REST.size(): _neat("rest%d" % i, i + 2)
			me("The List", 35.0, 44.0, 10, 0.8, {})


func _come() -> void:
	lines.merge({"@Harlan": [[["Harlan", "I've got this end. You've got no end. That's the arrangement."]]], "@June": [[["June", "I'm giving it an eight. I'm not telling you what for."]]], "@Odette": [[["Odette", "I folded capes half my life. A sheet's only a cape that's calmed down."]]],
		"@Aldo": [[["Aldo", "It's got four corners, and I've lost two of them. Don't help. I've got it. I've got one."]]], "@Professor Abara": [[["Professor Abara", "I've calculated the best way to fold it. It's to let Mavis do it."]]], "@Mavis": [[["Mavis", "Off your feet, dear. I'm eighty-one, and I'm enjoying it."]]],
		"@Reggie": [[["Reggie", "One doesn't make a bed. One introduces it to its sheets."]]], "@Flo": [[["Flo", "I've walked around this one twice. It's flat! You don't get many flat ones!"]]], "@The Sea": [[["The Sea", "I've only got the one way of doing it. It does seem to come out smooth."]]],
		"@The Full Moon": [[["The Full Moon", "I'm just holding the light. I'm good at that."]]], "@Winter": [[["Winter", "I've brought a white one. I've always got a white one."]]], "@Biscuit": ["He's got a pillowcase. He isn't giving it back. He's helping."]}, true)
	for q: Array in HELP: if not p.folk.has(q[0]): who(q[0], q[1], q[2], q[3])
	me("The Sea", 9.0, 37.0, 70, 1.2, {"n": 1})
	me("The Full Moon", 55.0, 33.0, 300, 1.0, {})
	me("Winter", 47.0, 43.0, 320, 1.1, {"n": 1})
	me("Biscuit", 29.6, 44.6, 40, 1.0, {})
	paths()


func tick(dt: float) -> void:
	_t += dt
	var n := node("@The List")
	if n and g.busy == 0: n.rotation.z = sin(_t * 1.7) * 0.03


func _hello(_id: String) -> void:
	await g.talk(["It's your own blanket. You'd know it anywhere. There's a town on it.", "It's only about as high as your knee. It's got all its lights on. It goes right down to the end, where there are two low hills for where the feet would be.", ["The List", "Morning! It's only me! I'm awful short today!"], ["You", "What have we got?"], ["The List", "Three beds! That's all! Three beds, and then you can sit down!"],
		"It's got a kind face. It's got a good deal of itself rolled up behind its back.", ["You", "What's that?"], ["The List", "What's what?"]])


func _make(id: String) -> void:
	var last := last_of("beds")
	Sound.play("rustle", -2.0, 0.9)
	put_right("beds:" + id)
	g.bark({"bed0": "Pull, tuck, smooth. You could do it asleep.", "bed1": "There's a dent in the pillow. It's still warm.", "bed2": "Hospital corners. Nobody's going to look. You do them anyway."}[id])
	await g.wait(0.5)
	if last:
		await g.talk([["You", "There. That's three."], ["The List", "Lovely. That's the lot! That's every... oh."], "There's a noise like a window blind going up. It's coming down.", ["The List", "I'd had my thumb on it. There's four more. It's only four!"]])
		put_right("beds")


func _more(id: String) -> void:
	var k := so_many("more") + 1
	Sound.play("rustle", -2.0, 0.9 + k * 0.06)
	put_right("more:" + id)
	_spread(k * 3)
	s.now.sub = ["", "Nineteen to go.", "Forty-six to go.", "A hundred and one to go.", ""][k]
	if k < 4:
		g.bark(["", "You smooth it down, and there's a creak behind you. There's another one. There are three.", "You do the corners. When you look around, there's a whole street of them.", "Somebody's got into this one while you were doing the other side."][k])
		await g.wait(0.5)
		return
	await g.talk([["The List", "That's another one done! There's only... there's..."], ["The List", "A hundred and eleven."], ["The List", "I'm sorry. I don't do it on purpose. I'm a list. I only go the one way."], ["You", "It's all right. I'll just be a bit quicker."],
		"You've got a sheet in each hand. You've got one in your teeth. You've got a pillow under your chin, and you're wondering about your knees.", "Something pulls at your sock.", "It's a window. It's about as big as a stamp, and it's open, and somebody's leaning out of it as far as they can."])


func _knock(id: String) -> void:
	var last := last_of("knock")
	Sound.play("chime", -10.0, 1.6)
	await g.talk({"house0": ["You have to get right down, with your ear on the blanket.", "\"Excuse me,\" says a very small voice. \"Is it you who does the beds?\"", ["You", "It is. I'm coming. I'm nearly around to you."], "\"Oh, no, ours is fine. Ours has been fine since Tuesday. It's just, you keep doing it while we're in it.\""],
		"house1": ["\"We don't like to make a fuss,\" says somebody. \"It's a lovely blanket. We've been very happy on it.\"", "\"Only it's a bit chilly, up this end. There's supposed to be somebody under it.\""],
		"house2": ["This one's got a lamp in the window. There's a chair next to it, and somebody small in the chair, who jumps up.", "\"It's them! You're early! We leave the light on for you! We hear you go by. Every night, up and down, up and down. We say, they can't be much longer.\"", ["You", "How long have you been doing that?"], "\"Since you got here,\" they say. \"It's no trouble.\""]}[id])
	if last: await g.talk(["You stand up. You look along the blanket. You look all the way down it, past the last of the roofs, to where the feet ought to be.", "It's flat.", "There's a whole town here, with its lights on, waiting for somebody to get in."])


func _bottom(_id: String) -> void:
	await g.talk([["You", "What's at the bottom?"], ["The List", "Of what?"], ["You", "Of you."], ["The List", "Nothing! It's blank! It's just the maker's name!"], "You find the end of it. It takes a while. It goes around the lamp.", "It's in your own writing. It's been there the longest. It's been crossed out, and carried over, and crossed out, and carried over, till the paper's nearly through.",
		"\"Go to bed.\"", ["The List", "You always say \"tomorrow\"."], ["You", "I can't now. There's a hundred and eleven of them."], ["The List", "There are, aren't there?"], "It sounds different. It sounds as if it's looking at something over your shoulder."])
	put_right("ask")
	Sound.play("cheer", -14.0, 0.9)
	g.cam(Vector3(32, 1, 40), 20.0)
	await g.talk([["Harlan", "Where d'you want me?"], "He's got his sleeves rolled up. They've all got their sleeves rolled up.", "June's brought a ruler. Odette's put her suitcase down. She's put it down as if she's not in any hurry to pick it up.", ["You", "You're guests."], ["June", "I shall do corners. I have waited a long time to do corners."],
		["The Sea", "I'll do the in and out."], ["The Full Moon", "I'll hold the light."], ["Winter", "I can do sheets. I've done whole counties."], ["You", "But I haven't finished. I've only got to..."], ["Harlan", "Friend. You did mine when it was forty feet deep in syrup."], ["Harlan", "Put the pillow down."]])
	g.cam_back()


## Nothing to press. It goes on as long as you leave it alone.
func _standing(dt: float) -> bool:
	var me_ := flat(you())
	_told -= dt
	if me_.distance_to(_was) > 0.05:
		if _still > 0.6 and _told <= 0.0:
			_told = 5.0
			g.bark(["Somebody takes you by the shoulders, and turns you around again.", "\"Ah,\" says June. \"Ah. No.\"", "You were only going to straighten it.", "The dog sits on your foot."][_made % 4])
		_still = 0.0
	_was = me_
	_still += dt
	if _still > (maxf(0.62, _gap) if g.robot == null else 0.1) and _made < REST.size():
		_still = 0.0
		_gap = 0.55 + _made * 0.05 # slower toward the end, and longer when there's something to read
		if _made + 1 in [3, 7, 10]: _gap = 2.8
		_neat("rest%d" % _made, _made + 2)
		Sound.play("rustle", -8.0, 0.8 + _made * 0.04)
		_made += 1
		g.ui.goal("Let them", "%d to go." % int(round(111.0 * (1.0 - float(_made) / REST.size()))))
		if _made in [3, 7, 10]: g.bark({3: "The sea does nine at once. It only has to go over them the one time.", 7: "Aldo's got a fitted sheet on his head. He says it's going very well.", 10: "They're laughing, over there. You didn't know that you could, doing this."}[_made])
	return _made >= REST.size() and _still > 0.9


func _stood(_id: String) -> void:
	put_right("still")
	await g.talk(["That's a hundred and eleven. You didn't do one of them.", "Nothing's fallen down.", ["The List", "Oh! Oh, I'm light. Look at me! I'm hardly a note!"], "It comes over. It's about as long as your hand. There's only one thing on it, and it's holding it up, in case you can't see.", ["Mavis", "It's turned down, dear. It's just there behind you."], "They're none of them going anywhere. They're all looking at the ceiling, very politely, so as not to rush you."])


func _in(_id: String) -> void:
	await g.talk(["You sit on the edge of it. You take your shoes off, and you put them side by side.", ["You", "What if somebody needs something?"], ["Odette", "Then I'll be here. I've got nowhere to be. You showed me how."]])
	g.you.visible = false
	g.cart.position = Vector3(28.4, 0, 40.0) # out from in front of it
	g._trail = []
	g.cam(node("bed"), 9.0)
	await g.play(Tucked.new({}))
	Sound.play("whale", -14.0, 1.2)
	var feet := add("x_feet", 32.0, 3.6, 0, {}, {"free": true})
	feet.position.y = -6.0
	g.cam(Vector3(33.5, 0, 9.5), 24.0)
	feet.create_tween().tween_property(feet, "position:y", 0.0, 4.0 if g.robot == null else 0.05).set_trans(Tween.TRANS_SINE)
	var out := func(k: float) -> void:
		g.stage.dim = func(x: float) -> float: return clampf((x - k) * 0.3, 0.12, 1.0)
		g.stage.relight()
	await g.talk(["At the far end of the town, very slowly, two hills come up.", "They're your feet."])
	g.create_tween().tween_method(out, -4.0, 66.0, 6.0 if g.robot == null else 0.05)
	await g.talk(["There's a sort of a sigh, from all the little chimneys. It's got warm. All down the streets, one after another, they're putting out the lamps that they'd left on for you."])
	g.cam(node("bed"), 9.0)
	if node("@The List"): node("@The List").visible = false
	add("x_rabbit", 32.0, 38.6, 30, {}, {"free": true, "s": 1.2}).position.y = 0.75
	await g.talk([["The List", "...that's everything..."], "It's folded itself up on the end of the bed. It's folded itself into a rabbit."])
	G.done("dream_" + key)
	Sound.play("win", -6.0)
	await g.ui.fade(1.0, 1.4, Color("fff4dc"))
	g.you.visible = true
	g.stage.dim = Callable()
	g.stage.watch = null
	await g.go("town", "bed", 20.0)


# ---------------------------------------------------------------- the evening

func _caught(_id: String) -> void:
	await g.to_bed()
	g.cam(Vector3(52.6, 0, 8.4), 10.0)
	await g.talk(["You don't move. You've got a cover on you, and you know that you got in on top of it.", ["Pim", "(whispering) I can't do the ears. They keep going to be a duck."], ["Walt", "(whispering) Fold it over. No, over the other... that's its foot."], ["Bev", "(whispering) Is it supposed to have a foot?"], ["You", "..."], ["You", "Hello."],
		"There's a towel in the air. It comes down.", ["Pim", "It's not me!"], ["Pim", "It's only me Thursdays!"], "The door opens the rest of the way. They're all behind it. It isn't a very wide door, and they'd all been leaning.", ["You", "It was you."], ["Doris", "Which one of us, dear?"], "You look at them. They look at their feet. There are a lot of slippers.", ["Maureen", "Oh, take the coat off it, Otis. Let them see."]])
	g.jump = 0.0
	g.put_you(Vector3(52.8, 0, 6.6), 20)
	g.cam_back()


func _rota(_id: String) -> void:
	Sound.play("paper")
	await g.talk(["It says ROOM 0 at the top. It's got a column for the night, and a column for the name, and one that says REMARKS.", "\"Day one. Maureen. Found them asleep on top of the covers, in uniform, holding a sponge. Made the bed around them.\"", "\"Day two. Walt. Same again. Got the sponge off them.\"", "\"Day three. Otis, 4 AM. Thought I'd leave something nice. It's meant to be a swan.\"",
		"\"Day four. Nell. Saw the rabbit. Did another rabbit.\"", "After that they're all rabbits.", ["You", "I never saw one. Not till the sea came."], ["Maureen", "You were never awake to see it, love. You'd come in with your eyes shut, and go down on it like a tree."], ["Doris", "We got one out of your hair."]])
	await g.talk(["It goes on down the page, and on to another page, and then somebody's had to staple a menu to it. Every night. There isn't a gap.", "Mae. Lou. Kit. Dr. Lindqvist (\"Subject smiled. Cause unknown.\"). Harlan did one on his way through to Omaha. June did the ninth.", "On the twentieth there's one in very small pencil: \"Zzz. Tested it first. C.\" It's got the best ears of the lot.",
		"There's one that doesn't have a name next to it. It's written right across, in pencil, in letters as tall as your hand, and very faint, by somebody who was trying not to press.", "\"I KEPT THE FLOOR STILL.\"", "You read that one a couple of times.", ["Otis", "Every time we went in, you'd just finished doing it for somebody else. It seemed only fair."]])


func _form(_id: String) -> void:
	await g.talk([["Maureen", "It was under the door, when I got up. The hallway we don't have. I'd know my great-grandmother's hand anywhere."], "It's in triplicate. It smells of pencils. It says LATE CHECKOUT.", ["You", "I'm not checking out."], ["Maureen", "I should hope not. It's got nothing to do with out, love. It never did."],
		func() -> void: await g.talk([["Maureen", "\"Name of guest.\" %s. I can do that one by myself." % (G.called if G.called != "" else "Housekeeping")]])])
	var why := await g.ask("Maureen", "\"Reason for late checkout.\"", ["I'm tired", "Somebody made the bed", "Nobody minds"])
	await g.talk([[["Maureen", "..."], ["Maureen", "Do you know that you've never said that? All this time. You've said \"nearly done\". You've said \"I'll just\"."], ["Maureen", "\"Tired.\" There. It's only five letters. It's all right."]], [["Maureen", "Eleven of them, it says on the roster, the one night. We had to take turns at the pillow."], ["Maureen", "\"Bed made.\" That's quite in order."]], [["Maureen", "No. They don't, do they?"], ["Maureen", "I told a very large person that, not so long ago. I got it off you."]]][why])
	var till := await g.ask("Maureen", "\"Until.\"", ["Eleven", "I've had my supper", "Thursday"])
	G.flags["yourtill"] = till
	await g.talk([[["Maureen", "Tomorrow's eleven, or the one after?"], ["Maureen", "I'll leave it. It's always worked before."]], [["Maureen", "That's handy. There's a supper. I wasn't to say."], ["Bev", "MAUREEN."]], [["Maureen", "Thursday. Every Thursday. That's what's called a day off, love, and I should've been locked up."]]][till])
	Sound.play("stamp")
	await g.talk(["GRANTED.", "Then it goes around. Walt signs it, and Otis, and Bev, who puts a kiss.", "Pim signs it twice. Nell signs for everybody who called. There's a hoofprint, from somebody. There's a damp patch, which is the sea.", "There isn't any room left on it at all."])
	g.give("lateform")


func _supper(_id: String) -> void:
	g.you.position = Vector3(61.2, 0, 43.4)
	g.you.turn(PI, true)
	g.you.pose = "sit"
	g.cam(Vector3(62.4, 0, 42.8), 16.0)
	await g.talk(["It's got your name on it, in chalk. You sit down.", "You get up, to give Mae a hand with the pie. Nineteen people say \"SIT\".", "You sit down.", ["Mae", "I've done you a bit of everything. It's the only way that I know how to say it."], "Somebody passes the potatoes. They come to you first. You hold on to them for a while. You're not sure what happens next.", ["Doris", "You put some on your plate, dear."]])
	await g.talk([["Nell", "There's mail. The blue one's damp. \"Dear all, I'm at Portugal. I did one very slow one, just for me. Nobody noticed. It was wonderful.\""], "It's a clear night. The moon's come up a bit early. It isn't looking. It's got its eyes shut. You can tell it's only being polite.", "And one snowflake comes down out of nowhere at all, and lands on the butter, and stays there.", ["Pim", "It's not even cold."], ["Aldo", "Say hello, then!"]])
	await g.talk([["Maureen", "I don't do speeches."], s.town.company.pose.bind("Maureen", "stand"), "She gets up. She holds on to the back of the chair.", ["Maureen", "There's a board of hooks behind that desk. My great-grandmother put it up. There's a key on it for everybody who's ever only been staying the night."], ["Maureen", "I put up another one this morning. It's just a nail. I've written a zero over it."], ["Maureen", "It's not for a guest, that one. And it isn't for the staff."],
		s.town.company.pose.bind("Maureen", "sit"), "She sits down. Then she gets up again.", s.town.company.pose.bind("Maureen", "stand"), ["Maureen", "It's so you know you live here. That's all. Eat your potatoes."]])
	Sound.play("cheer", -10.0)
	await g.talk(["Somebody starts on button eleven. Everybody knows how it finishes, now. The hills do the low part, both of them, and they only move one fence.", "You don't do the plates."])
	g.you.pose = "stand"
	g.cam_back()


func _fold(_id: String) -> void:
	await g.talk(["The bed isn't made.", "It's just as you left it, with a dent in it that's exactly you. There's a towel at the end. It's flat. There's a card on it, and it's signed by everybody.", "\"YOUR TURN.\""])
	Sound.play("rustle", -4.0)
	await g.talk(["You've folded about nine thousand towels. You've never folded one that anybody would look at.", "It takes you twenty minutes. It's got three ears. One of them might be an arm. It looks as if it's just heard something about itself."])
	var i := await g.ask("You", "It's got to go on somebody's bed.", ["Maureen's", "Pim's", "Otis's"])
	G.flags["yourturn"] = i
	await g.talk([["She's asleep in the chair in the office, with her shoes on. She was only going to be a minute.", "You get the good blanket out of the cupboard that's supposed to be empty. You make the bed around her."], ["There's a flashlight on under the covers, and somebody's writing. By the time you've put the rabbit down, it's stopped, and the pencil's rolling across the floor.", "You take the helmet off. You put it where a hand would find it."],
		["He's flat on his back, with his mouth open, in the middle of the night, like anybody. He's got his hands in his pajama pockets.", "You put it on his chest. It goes up. It goes down."]][i])
	await g.talk(["You write it on the roster. There's a space.", "Then you go to bed. You don't think about anything. You only notice that afterward."])
	await g.to_bed()
	Sound.play("sleep")
	await g.wait(0.8)
	await g.ui.fade(1.0, 1.2)
	g.you.pose = "stand"
	await g.go("hall", "in", 180.0)


func _hall(_id: String) -> void:
	await g.talk([["Room 11", "...is it a glass of water?..."], ["You", "No. I'm not here about anything."], ["Room 11", "...oh. are you all right?..."], ["You", "I've got the night off."], ["Room 11", "...what's it like?..."]])
	s.days.hallway.settle()
	await g.talk(["You sit down with your back on the door. The carpet comes up a bit, to be a cushion. It remembers how you like it.", ["You", "It's a bit like being you."],
		["Room 11", "..."], ["Room 11", "...it's nice, isn't it? you just lie there, and they all come and stand about being fond of you. i didn't know what to do with my face..."], ["The Other One", "...scoot over. they'll want some of the blanket..."]])
	Sound.play("rustle", -6.0, 0.6)
	await g.talk(["Something comes under the door. It's a corner. It's red and yellow, and it smells of rain and wool, and it's about as big as a tennis court. It goes around you twice.", ["Room 11", "...i asked for eleven things. you didn't ask for any..."], ["You", "I couldn't think of one."], ["Room 11", "...well. if you do..."], "In. Out. And then the other one, just behind. In. Out."])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk([["Room 11", "...goodnight, housekeeping..."], ["You", "Goodnight."], "You're asleep before you've finished saying it."])
	await s.rounds.lie_down()


func _bye(_id: String) -> void:
	await g.talk([["Maureen", "What time d'you call this?"], ["You", "Eleven."], ["Maureen", "It's twenty past."], "She's got her arms folded. She's trying to look like somebody whose housekeeper's late. She can't keep her mouth straight.", ["Maureen", "Well? How did you sleep?"],
		"You think about it. You've asked it about four hundred times. Nobody's ever told you how hard a question it is.", ["You", "Like a town."]])
	g.give("globe_you")
	g.tip(11.0)
	await g.talk([["Maureen", "That's from the kitty. We'd put it by for a swan."], ["Maureen", "There's rooms need doing, when you're ready. They'll keep. I asked them."], ["The Cart", "(squeak!)"], "It's taken its brake off.", "There's a rabbit on your bed. It's got the ears."])
	Sound.play("chime")
	await g.ui.fade(1.0, 1.0)
	await g.ui.title("The Night Off", "Everybody ought to have one", 0.05 if g.robot else 4.0, Art.pic("title-rabbit"))
	await g.ui.fade(0.0, 0.8)
	await s.nights.finish()
