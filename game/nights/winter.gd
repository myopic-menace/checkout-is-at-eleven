class_name ChapterWinter
extends Chapter
## Three: Snow Day. Everybody's always so pleased when it's gone.

const PANES := [Vector2(14, 20), Vector2(52, 12), Vector2(60, 36)]
const MITTS := [Vector3(24, 0, 22), Vector3(40, 0, 16), Vector3(56, 0, 24)]
const BIG := Vector3(22, 0, 34)
const SACKS := [Vector2(44.6, 34.6), Vector2(70.4, 19.6), Vector2(78.4, 38.6)]
var _t := 0.0
var _flakes: Array = []


func _init() -> void:
	key = "winter"
	guest = "Winter"
	own = "Winter"
	room = 12
	called = "Snow Day"
	number = "The Night Off: Three"
	picture = "title-main"
	note = "\"Somebody's at the bus stop, and won't come in. Take them a cocoa. Take a coat. M.\""
	cast = ["Winter"]
	asks = [["Maureen", "There's somebody out by the bus stop. They've been there since it got light. I waved. They looked behind them."], ["Maureen", "They've got a reservation. It's written on the window. On the inside."], ["You", "Why don't they come in?"], ["Maureen", "I think they're waiting to be told that they can't."]]
	so_far = "The Night Off, three: gave winter a first snow of its own."
	paper = ["THE YAWNER. Wrap up.", "WINTER ARRIVES, STANDS OUTSIDE.", "\"NO, NO, I'M FINE HERE,\" it says.", "Weather: see above."]
	since = {"Dotty": "I've put my name down for next year, dear. For the first day. I'm going to be up for it.", "June": "I have skated on the pool. The edge was clean, the ice was honest, and somebody had left a chair out. Eleven.", "Aldo": "I got snowed on! I didn't burn! I didn't burn even a little!", "Bev": "I've had a postcard from it, hon. It melted. I got the gist.",
		"Walt": "I've got a shovel. I've had it for thirty years. I was so happy that I cried on it, and it froze.", "Mae": "I kept a stew back. You don't get to do a stew like that in summer.", "Kit": "The snow globes were all beside themselves. They've got somebody to look up to.", "Pim": "I made a snow reporter. It's got my hat. It's still got my hat.",
		"Doris": "There's a sheet missing. I looked out, and it was lying on the hill, and I thought, no. It suits you.", "Sol": "(whispering) They go white, in the winter. The pillows. I'd never been able to tell."}


func dream_name() -> String: return "No School Today"


# ---------------------------------------------------------------- the day

func day() -> Array:
	return [
		{"id": "meet", "goal": "Meet the new guest", "sub": "At the bus stop. They won't come in.", "at": "@Winter", "hour": 9.5, "do": _meet},
		{"id": "ask", "goal": "Ask who likes the winter", "sub": "Ask Bev, June and Kit. There must be somebody.", "at": ["@Bev", "@June", "@Kit"], "hour": 10.0, "do": _ask},
		{"id": "tell", "goal": "Bring Winter in", "at": "@Winter", "do": _bring},
		{"id": "go", "goal": "See to Room 12", "sub": "There's frost on the handle. It's in the shape of a sorry.", "at": "door12", "verb": "Go in", "cart": true, "do": enter}]


func evening() -> Array:
	return [
		{"id": "plan", "goal": "Tell Gil what Winter's never had", "sub": "He's by the stand. He's in earmuffs.", "at": "@Gil", "hour": 20.4, "do": _plan},
		{"id": "sacks", "goal": "Collect the pillows", "sub": "Everybody's put theirs out on the step.", "at": ["sack0", "sack1", "sack2"], "verb": "Take them", "do": _sack},
		{"id": "shake", "goal": "Make it snow", "sub": "They're all up on the roof. Give them the word.", "at": "@Walt", "verb": "Now!", "do": _shake},
		{"id": "wake", "goal": "Knock for Winter", "sub": "Room 12. Quietly. No, loudly.", "at": "door12", "verb": "Knock", "do": _wake},
		{"id": "night", "goal": "Go to bed", "at": "yourbed", "verb": "Go to sleep", "do": sleep},
		{"id": "bye", "goal": "See Winter off", "at": "@Winter", "cart": true, "do": _bye}]


func guests(step: String) -> Dictionary:
	match step:
		"meet", "ask", "tell": return {"Winter": [9.6, 43.6, 30, 1.0]}
		"plan", "sacks": return {"Walt": [44.0, 15.4, 0]}
		"shake": return {"Otis": [28.4, 16.6, 0], "Kit": [32.7, 16.6, 0], "Lou": [36.2, 16.6, 0], "June": [39.5, 16.6, 0], "Nell": [42.5, 16.6, 0], "Mae": [46.0, 16.6, 0], "Walt": [44.0, 16.6, 0], "Gil": [38.0, 16.6, 0], "Doris": [31.0, 16.6, 0], "Leon": [35.0, 17.8, 0], "Pim": [37.0, 19.8, 0]}
		"wake": return {"Walt": [47.0, 16.6, 30], "Gil": [38.0, 16.6, 30], "Doris": [31.0, 16.6, 30], "Leon": [35.0, 18.4, 30], "Pim": [37.2, 20.4, 200], "Aldo": [33.0, 20.0, 30], "Otis": [49.0, 20.6, 0], "Mavis": [48.2, 18.6, 330]}
		"night": return {"Winter": [44.8, 18.8, 30, 1.0], "Pim": [44.4, 20.8, 60], "Aldo": [33.0, 20.0, 30], "Leon": [35.0, 18.4, 30], "Otis": [49.0, 20.6, 0]}
		"bye": return {"Winter": [54.0, 21.4, 30, 1.0]}
	return {}


const UP := {"Doris": [31.0, true], "Leon": [34.4, false], "Gil": [38.0, true], "Pim": [41.0, false], "Walt": [44.0, true], "Otis": [28.4, false], "Kit": [32.7, false], "Lou": [36.2, false], "June": [39.5, false], "Nell": [42.5, false], "Mae": [46.0, false]} # and whether they stay there
const ROOF := 3.0


func snowing(step: String) -> bool: return step in ["wake", "night"]


func dress(step: String) -> void:
	if step == "meet" or step == "ask" or step == "tell":
		for i in 4: put("x_drift", 8.4 + i * 1.3, 42.4 + (i % 2) * 1.6, i * 40, {}, {"s": 0.3})
	if step == "sacks":
		for i in 3:
			if not G.did("x_winter_sacks:sack%d" % i): put("laundry", SACKS[i].x, SACKS[i].y, i * 50, {}, {"id": "sack%d" % i, "name": "A sack of pillows", "s": 1.4, "look": "Goose. Duck. One that says it's a swan."})
	_flakes = []
	if step in ["wake", "night"]:
		_flurry()
		for q: Array in [[36, 21, 1.1], [44, 27, 0.8], [22, 32, 1.3], [52, 30, 0.9], [62, 40, 1.2], [80, 21, 0.8]]: put("x_drift", q[0], q[1], q[2] * 90, {}, {"s": q[2] * 0.6})
	if step == "night": s.nights.rabbit()
	if step in ["night", "bye"]: snowman()


func snowman() -> void: put("m_snowman", 46.6, 17.8, 30, {"n": 0, "scarf": 1}, {"id": "snowman", "name": "A snowman", "free": false, "look": "He's wearing somebody's scarf. He's got no idea how lucky he is."})


func _flurry() -> void:
	for i in 60:
		var n := put("x_ball", 0, 0, 0, {}, {"s": 0.1 + (i % 3) * 0.04})
		n.set_meta("always", true)
		_flakes.append([n, fmod(i * 7.31, 26.0) - 13.0, fmod(i * 4.77, 22.0) - 11.0, fmod(i * 1.9, 9.0), 0.8 + (i % 5) * 0.16])


## It comes down round wherever you are. It's always coming down somewhere, but that's where you'd be looking.
func town_tick(step: String, dt: float) -> void:
	_t += dt
	for who: String in UP: # along the front edge of the roof. You talk to them from underneath
		var f: Person = s.town.p.folk.get(who)
		if f == null: continue
		if step == "shake" or step == "wake" and UP[who][1]:
			f.position = Vector3(UP[who][0], ROOF, 13.0 + sin(UP[who][0]) * 0.2)
			f.set_meta("below", Vector3(UP[who][0], 0, 14.9))
		elif f.has_meta("below"): f.remove_meta("below")
	for q: Array in _flakes:
		if not is_instance_valid(q[0]): continue
		q[3] -= dt * q[4]
		if q[3] < 0.0: q[3] += 9.0
		q[0].position = Vector3(g.you.position.x + q[1] + sin(_t + q[1]) * 0.5, q[3], g.you.position.z + q[2] + cos(_t * 0.8 + q[2]) * 0.4)
		q[0].visible = not s.town.p.over_home(q[0].position)


func says(step: String, who: String) -> Variant:
	if who == "Winter": return "I'm not in the way? I can be in the way over there, if that's better." if step != "night" else "It's still doing it. Look. It's still doing it."
	if step in ["meet", "ask", "tell", "go"]: return {"Aldo": "At last! Somebody I can stand next to!", "Leon": "The pool's got a lid on it. I did a lap on my stomach. I've got a time I'm proud of.", "Maureen": "I took out a blanket. They said, \"Oh, no, that's how it starts.\"", "Mavis": "Is there a draft, dear, or have I got a visitor?", "Dotty": "I sleep right through it, usually. Nobody ever said there was somebody in it.",
		"Pim": "I asked, \"Are you cold?\" Winter said, \"Everybody says that.\"", "Flo": "I passed them on the road. I said good morning. They looked at me as if I'd given them a horse."}.get(who)
	if step in ["plan", "sacks", "shake"]: return {"Doris": "Mind the seams. I've got to put them all back.", "Leon": "I've got a snorkel. For the feathers.", "Pim": "I'm not telling anybody. I've told Bev.", "Otis": "I'll keep the lobby lights down. It wants to be a surprise. I love a surprise. I never used to be up for them.", "Bev": "I've got a pan of cocoa on, hon, as big as a hat.", "Walt": "Steady ladder. Good roof. I've waited my whole life to be told to do something silly on it."}.get(who)
	if step in ["wake", "night"]: return {"Pim": "It's in my boots! It's in both my boots!", "Aldo": "It's landing on me, and it's cold, and I love it!", "Leon": "Backstroke. Look. It leaves an angel.", "Otis": "I came out in my slippers. I'm not going back in for shoes. Look at it.", "Walt": "I don't know when the feathers stopped and that started. I had one sack left. I've still got it.", "Doris": "It's all going to need folding.", "Gil": "WORLD'S LARGEST... no. I'll just look at it.", "Mavis": "I had my tongue out, dear. I'm eighty-one. I got three."}.get(who)
	return null


func _meet(_id: String) -> void:
	await g.talk(["They're very tall, and they're standing very straight, so as to take up no room. Where they're standing it's January.", ["Winter", "I'm not stopping. I only came to see where it was."], ["You", "You've got a reservation."], ["Winter", "I know. I thought that I'd have it, and not use it. That way it's still nice."],
		["Winter", "I let people get on. They're in a hurry, when I'm about. Heads down. They run from the door to the car, and they run from the car to the door."], ["Winter", "And then I go. I always go when I'm meant to. And they all come out on their steps, and they say..."], ["You", "What?"], ["Winter", "\"Thank goodness that's over.\""], "A leaf comes down. It gets as far as Winter's shoulder, and it sits there, and goes white around the edges.", ["Winter", "They don't say it to be unkind. They say it to each other."]])


func _ask(id: String) -> void:
	var last := last_of("ask")
	await g.talk({"@Bev": [["Bev", "Winter? It's the only time anybody stays, hon. In July they eat it standing up."], ["Bev", "First really cold night, they all come in, and the windows go white, and nobody can see out. And nobody says so, but nobody wants to."]],
		"@June": [["June", "I was seven. The pond had frozen overnight. There was not a mark on it. Not one."], ["June", "I stood there with my skates around my neck. I have been to four Olympics. I have never been so happy as I was for that minute, before."]],
		"@Kit": [["Kit", "I sell four hundred snow globes a year. In a desert, near enough. You know what they all do? They pick it up, and they shake it, and they hold their breath."]]}[id])
	if last: await g.talk([["You", "Has anybody ever told them?"], "Everybody looks at their shoes.", ["Kit", "Well. You don't like to go out in it."]])


func _bring(_id: String) -> void:
	await g.talk([["You", "Come in. It's lovely and warm."], ["Winter", "That's what I'd be afraid of."], ["You", "We can turn it off."], ["Winter", "..."], ["Winter", "You'd turn it off?"], ["You", "Room 12. I'll open a window."]])
	Sound.play("chime", -4.0, 1.3)
	await g.talk(["They come in by the side door. They wipe their feet. It snows, very slightly, on the mat.", ["Winter", "I'll need to be up by the spring. If I oversleep, there's a whole lot of lambs."]])


# ---------------------------------------------------------------- the dream

func visit() -> Array:
	return [
		{"id": "hello", "goal": "Find Winter", "sub": "Out on the hill. It's five in the morning.", "at": "@Winter", "do": _hello},
		{"id": "hill", "goal": "Try the hill out", "sub": "Somebody ought to go first.", "at": "sled", "verb": "Get on", "do": _hill},
		{"id": "ball", "goal": "Roll the snowball down to the others", "sub": "It gets bigger. That's the whole idea.", "live": _rolling, "bot": func() -> Vector3: return behind(node("ball"), BIG, 1.3 + _size), "arrow": func() -> Vector3: return BIG + Vector3(0, 3.6, 0), "do": _rolled},
		{"id": "mitts", "goal": "Hang the mittens on the line", "sub": "They go up empty. They come down with somebody in.", "at": ["post0", "post1", "post2"], "verb": "Hang one up", "do": _mitt},
		{"id": "radio", "goal": "Switch the radio on", "sub": "It's nearly six. They read the list out at six.", "at": "radio", "verb": "Switch it on", "do": _radio},
		{"id": "panes", "goal": "Go and look at the windows", "sub": "Quietly. They're supposed to be asleep.", "at": ["pane0", "pane1", "pane2"], "verb": "Look", "do": _pane},
		{"id": "told", "goal": "Tell Winter", "at": "@Winter", "do": _tell}]


var _size := 0.7


func build() -> void:
	dreamland(72, 54, "e4ecf8", 15, "a8b4e0", 0.5, {"bg": Color("26345c"), "sun": Color("ffd0b0"), "se": 0.6, "rot": Vector3(-24, 60, 0), "sat": 1.08}, "winter", 16.0)
	p.snow = true
	p.spots = {"in": Vector3(38, 0, 47)}
	for q: Array in [[8, 8, 8, 1.4], [34, 6, 9, 1.8], [66, 20, 7, 1.4], [10, 48, 6, 1.0], [62, 50, 7, 1.0]]: p.mound(q[0], q[1], q[2], q[3], Color("e4ecf8"), 15)
	for i in 3:
		add("x_pane", PANES[i].x, PANES[i].y, [40, 0, -40][i], {"n": i}, {"id": "pane%d" % i, "name": "A window", "solid": true, "s": 1.5, "look": "The curtain's twitching."})
		p.things["pane%d" % i].reach = 2.6
		add("m_hutch", PANES[i].x - [2.4, 0.0, -2.4][i], PANES[i].y - 3.6, [40, 0, -40][i], {"n": i * 2}, {"solid": true, "s": 1.5})
	for i in 3:
		add("x_line", MITTS[i].x, MITTS[i].z, 60, {}, {"id": "post%d" % i, "name": "The chairlift", "solid": true, "look": "It's a chairlift, for hands."})
		p.things["post%d" % i].reach = 1.9
	for i in 6: add("x_chair", 19.0 + i * 7.4, 23.6 - i * 1.2 + (i % 2) * 2.0, 70, {}, {}).position.y = 3.2
	for i in 22:
		var q := Vector2(4.0 + fmod(i * 23.9, 64.0), 5.0 + fmod(i * 15.7, 44.0))
		if q.distance_to(Vector2(38, 40)) > 12.0 and q.distance_to(Vector2(22, 32)) > 9.0 and q.y < 46.0 and not _by_things(q): add("pine", q.x, q.y, i * 40, {"n": i % 3}, {"solid": true, "s": 1.1})
	for i in 7: add("x_drift", [4.0, 28.0, 46.0, 71.0, 21.0, 77.0, 20.0][i], [30.0, 50.0, 48.0, 42.0, 14.0, 10.0, 46.0][i], i * 50, {}, {})
	add("radio", 45.0, 38.0, 200, {}, {"id": "radio", "name": "A radio", "s": 2.2, "look": "It's warming up. So's the man in it."})
	add("x_drift", 33.0, 18.4, 0, {}, {"id": "sled", "name": "A sled", "s": 0.6, "look": "There's a sled in it. It's been waiting since last year."})
	p.things["sled"].reach = 2.2
	add("x_ball", BIG.x - 2.6, BIG.z - 1.4, 0, {}, {"s": 3.0, "solid": true}).position.y = 1.2
	add("x_ball", BIG.x - 2.6, BIG.z - 1.4, 60, {}, {"s": 2.1}).position.y = 3.1
	var b := add("x_ball", 44.0, 31.0, 0, {}, {"id": "ball", "name": "A snowball", "s": 1.2, "look": "It's about the size of a bad idea."})
	b.position.y = 0.6
	b.set_meta("rolls", 0.7)
	b.set_meta("high", 0.6)
	_size = 0.6
	me("Winter", 38.0, 38.0, 30, 1.25, {})
	bed(28.0, 42.0, 0, "8a98b0")
	for i in 50:
		var n := add("x_ball", fmod(i * 17.7, 72.0), fmod(i * 11.3, 54.0), 0, {}, {"s": 0.14 + (i % 3) * 0.05})
		_flakes.append([n, n.position.x, n.position.z, fmod(i * 1.9, 9.0), 0.7 + (i % 5) * 0.16])
	lines = {"@Winter": [[["Winter", "I like it before anybody's up. It's got no mistakes in it."]]], "bed": ["The covers are pulled right up. There's a hot water bottle in it. It's made of ice."]}
	fixes = {"@Winter": {"iron": [["Winter", "Oh. No. Thank you. That's... could you put it a bit further away?"]], "vacuum": [["Winter", "You can't tidy it up yet. Nobody's even seen it."]], "duster": [["Winter", "That tickles. Nobody's ever... that tickles."]]}, "radio": {"spray": ["That's better. You can see the man now. He's got a list."]}}


func _by_things(q: Vector2) -> bool:
	for a: Vector2 in PANES: if q.distance_to(a) < 7.0: return true
	for a: Vector3 in MITTS: if q.distance_to(Vector2(a.x, a.z)) < 3.4: return true
	return q.distance_to(Vector2(45, 38)) < 4.0 or q.distance_to(Vector2(33, 18)) < 6.0


func put_right(id: String) -> void:
	if id.begins_with("mitts:"):
		var i := int(id.right(1))
		add("d_mitten", MITTS[i].x + 0.8, MITTS[i].z, 40, {"c": ["d8404a", "3a8ac0", "e8b040"][i], "face": 1}, {"s": 0.8}).position.y = 3.0
	match id:
		"hill": gone("sled")
		"ball":
			var n := node("ball")
			if n:
				slide(n, Vector3(BIG.x - 2.6, 4.7, BIG.z - 1.4), 1.0)
				n.scale = Vector3.ONE * 1.5
			add("d_mitten", BIG.x - 0.7, BIG.z - 0.6, 20, {"c": "d8404a"}, {"s": 0.6}).position.y = 3.0
		"told": me("Winter", 38.0, 38.0, 30, 1.25, {"n": 1})


func tick(dt: float) -> void:
	_t += dt
	for q: Array in _flakes:
		if not is_instance_valid(q[0]): continue
		q[3] -= dt * q[4]
		if q[3] < 0.0: q[3] += 9.0
		q[0].position = Vector3(q[1] + sin(_t * 0.7 + q[2]) * 0.7, q[3], q[2] + cos(_t * 0.6 + q[1]) * 0.5)


func _hello(_id: String) -> void:
	await g.talk(["It's dark still, but the ground isn't. It's come down in the night, all of it, and there's not a footprint anywhere. You feel bad about yours.", ["Winter", "You found it, then. This is it. This is my favorite bit."], ["You", "What happens?"], ["Winter", "Nothing. This is before."], ["Winter", "I did it when they were all asleep. I put it on everything. I did the tops of the gateposts. I did each twig."],
		["Winter", "And in a minute they'll be up, and there'll be shovels, and somebody'll say a word about a bus. So I go around the back."], ["You", "Have you never stayed to see?"], ["Winter", "See what?"]])


func _hill(_id: String) -> void:
	await g.talk([["Winter", "That's been there since last year. It's just in case. I sort of... leave it where it might be found."], ["You", "Scoot over."]])
	await g.play(Small.Sled.new({"head": "First down the hill", "what": "Mittens"}))
	put_right("hill")
	await g.talk(["You come to a stop upside down in a hedge. It's the best thing that you've done all week.", ["Winter", "Is that what it's for?"], ["You", "What did you think it was for?"], ["Winter", "I thought that it was firewood."]])


func _rolling(dt: float) -> bool:
	var n := node("ball")
	if n == null: return false
	var was := n.position
	var done := herd(n, BIG, dt, 2.4 + _size, 1.8, 3.4, 0.9)
	var went := (n.position - was) * Vector3(1, 0, 1)
	if went.length() > 0.001:
		_size = minf(1.35, _size + went.length() * 0.035)
		n.set_meta("rolls", _size)
		n.set_meta("high", _size)
		var turn := n.basis.orthonormalized()
		n.basis = turn.scaled(Vector3.ONE * _size * 2.0)
		if randf() < dt * 1.2: Sound.play("rustle", -14.0, 0.5)
	return done


func _rolled(_id: String) -> void:
	put_right("ball")
	Sound.play("land", -4.0)
	await g.talk(["It goes on the top. It's got a list to one side. It's perfect.", ["Winter", "Who is it?"], ["You", "Whoever you like. It wants a hat."], "Winter thinks about it for a long time, and then takes off their scarf.", "They hold it. They put it back on.", ["Winter", "Sorry. I will. I just want to be sure that he's staying."]])


func _mitt(id: String) -> void:
	var last := last_of("mitts")
	Sound.play("squeak", -8.0, 1.2)
	put_right("mitts:" + id)
	g.bark({"post0": "A red one. It's got a string on it, and the string goes on up a sleeve that isn't here yet.", "post1": "A blue one. It's been chewed. It's had a good life.", "post2": "Yellow. It's got a name sewn in. It's somebody else's name."}[id])
	await g.wait(0.6)
	if last: await g.talk([["Winter", "I find them. In the spring, on the railings. All with one finger up, like that. I thought they'd been thrown at me."], ["You", "Somebody puts them on the railings so that they can be found."], ["Winter", "..."], ["Winter", "They want them back?"]])


func _radio(_id: String) -> void:
	Sound.play("crackle", -14.0)
	await g.talk(["It crackles. Somebody rustles a very long piece of paper.", "\"...and it's six o'clock, and well, folks. Have you looked out of your window?\"", "\"I've got the list here. Number Four Elementary: closed. Pine Street: closed. Saint Agnes: closed. The dentist: Closed.\""])
	Sound.play("cheer", -14.0, 1.4)
	await g.talk(["A long way off, in one of the houses, there's a noise. It's a very high noise. It goes on for some time.", ["Winter", "What's that? Is somebody hurt?"], ["You", "No."], "There's another. There's one over there. They're going off all down the valley, like kettles.", ["Winter", "...I'd better go. That'll be the shovels."], ["You", "Stay there. Don't move. I'm going to have a look."]])


func _pane(id: String) -> void:
	var last := last_of("panes")
	await g.talk({"pane0": ["There are two of them, with their noses on the glass. They've been there for so long that there's a pair of clear patches.", "\"It stuck,\" says one. \"I told you. I dreamed it.\""], "pane1": ["Three, in a row, in order. They're in their coats. They've got their coats on over their pajamas, and their boots on the wrong feet.", "They're not allowed out until seven. They're watching the clock like it's an egg."],
		"pane2": ["It's only the one curtain. There's an old man behind it. He's got his hand flat on the glass.", "\"Hello, you,\" he says."]}[id])
	if last: await g.talk(["You look back up the hill. Winter's standing where you left them, holding their own elbow.", "They can't see in. From out there, all that you'd ever see is the reflection."])


func _tell(_id: String) -> void:
	await g.talk([["Winter", "Are they cross?"], ["You", "They've been up since four."], ["Winter", "Because of the noise?"], ["You", "Because of you. They went to bed with their pajamas on inside out. They put spoons under their pillows. It's to make you come."], ["Winter", "To make me come?"]])
	g.cam(Vector3(36, 3, 28), 36.0)
	Sound.play("cheer", -4.0, 1.2)
	await g.talk(["And all the doors open.", "They don't run to the car. They run out into the middle of it, and they stop. They stand there with their arms out, and they tip their heads back, and they open their mouths.", "It's very quiet. You can hear it landing."])
	g.cam_back()
	put_right("told")
	await g.talk([["Winter", "..."], ["Winter", "That's before. That's what they look like before."], ["Winter", "I always go around the back."], "Something hits Winter on the shoulder. It's a snowball. It's a small one, and it's a very good shot.", ["Winter", "...What do I do?"], ["You", "I'd run."]])


# ---------------------------------------------------------------- the evening

func _plan(_id: String) -> void:
	await g.talk([["Gil", "Asleep? With the window open? I've put a scarf on the pillow. The big one. She asked."], ["You", "They've never seen it, Gil. The first snow. They've only ever been the one doing it."], ["Gil", "..."], ["Gil", "Never been snowed on?"], ["You", "Not once."], ["Gil", "How many pillows have we got?"], ["You", "It's a motel."],
		"He's already running.", ["Gil", "(from a long way off) Walt! GET THE LADDER!"]])


func _sack(id: String) -> void:
	var last := last_of("sacks")
	Sound.play("rustle")
	s.town.p.remove(id)
	g.bark({"sack0": "Doris has unpicked them all along the one side. She's kept the thread.", "sack1": "There's a note on it. \"USE MINE. I'LL HAVE A COAT. B.\" That's Burt.", "sack2": "Dotty's sent her best four. You didn't think she'd let them out of her sight."}[id])
	await g.wait(0.5)
	if last: await g.talk(["You've got every pillow in Yawning Gap over your shoulder. It weighs the same as a cat.", "There's a line of people on the motel roof. They're being so quiet that you can hear them from here."])


func _shake(_id: String) -> void:
	await g.talk([["Walt", "All set. Is it too much? Doris says that it's too much."], ["Doris", "I said it's not enough."], ["Walt", "On your word."]])
	g.cam(Vector3(39.5, 0, 15.5), 19.0)
	Sound.play("whoosh", -2.0, 0.6)
	for who: String in UP: if s.town.p.folk.has(who): s.town.p.folk[who].pose = "cheer"
	_flurry()
	await g.talk(["Eleven people turn eleven sacks upside down, and shake.", "It comes down past the windows. It comes down past the sign, and goes pink, and then blue. It takes its time. It's never been let out before."])
	await g.ui.fade(1.0, 0.8, Color("f4f8ff"))
	s.nights._snow(s.town.p, true) # and when you can see again, it's settled
	for who: String in UP: if s.town.p.folk.has(who): s.town.p.folk[who].pose = "stand"
	g.cam_back()
	await g.wait(0.4)
	await g.ui.fade(0.0, 1.2, Color("f4f8ff"))


func _wake(_id: String) -> void:
	Sound.play("thump", -4.0)
	await g.talk(["Knock knock.", ["Winter", "Is it March? Am I late?"], ["You", "Look out of the window."]])
	g.cam(Vector3(41, 1, 18), 17.0)
	await g.wait(1.4)
	Sound.play("chime", -2.0, 1.2)
	await g.talk(["The curtain moves. There's a hand on the glass. There's a clear patch, about as big as a nose.", ["Winter", "..."], ["Winter", "It stuck."], "The door bangs open. They don't have their shoes on."])
	var them := put("x_winter", 46.4, 15.2, 20, {"n": 1}, {})
	var run := them.create_tween()
	run.tween_property(them, "position", Vector3(44.4, 0, 18.8), 1.2).set_trans(Tween.TRANS_SINE)
	g.cam(Vector3(43.4, 1, 18.4), 12.0)
	await g.wait(1.4)
	await g.talk(["They run right out into the middle of it, and stop.", "They stand there with their arms out. They tip their head back."])
	await g.wait(1.0)
	await g.talk(["Nobody goes in. Nobody puts their head down. Pim's got a tongue out. So's Mavis.", ["Walt", "(quietly) Doris. I've stopped shaking. I've still got a whole sack here."], ["Doris", "(quietly) So've I."], "It's still coming down."])
	g.cam_back()


func found() -> Array: return ["Your bed's made. It's got an extra blanket on it. It's the good one, from the cupboard that Maureen says is empty.", "The rabbit's wearing a scarf. Somebody's knitted it. It must have taken them ages. It's about four stitches wide.", ["You", "All right. Who is that?"], "There's a creak in the passage. There's a sort of a giggle. Then there's somebody trying to walk away in slippers, very slowly, so that it sounds like nobody."]


func _bye(_id: String) -> void:
	await g.talk([["Winter", "I got snow in my ear."], ["You", "How was it?"], ["Winter", "It was cold!"], "They're laughing. It sounds like a pond.", ["Winter", "I'd better go. I've got a town in Vermont that thinks it's gotten away with it."], ["Winter", "I'm going to do it in the night, the same. And then I'm going to sit on a wall. I'm going to stay for the windows."]])
	g.give("globe_winter")
	g.tip(12.25)
	await g.talk(["They've left the scarf. It's around the neck of the snowman, outside Room 12. It's summer in every direction, and he doesn't have so much as a drip.", ["Winter", "Do you know, you're the first one who's never said it to me. \"Thank goodness that's over.\""], ["You", "I was asleep."], ["Winter", "No, you weren't. You were up. You're always up. I've seen your light."],
		["Winter", "I've done every house there is. I know who's in, and who's asleep. When do you stop?"], "It isn't a hard question. You just can't think of the answer."])
	await s.nights.finish()
