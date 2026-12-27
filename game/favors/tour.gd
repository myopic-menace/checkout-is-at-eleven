extends Favor
## Gil's sold three tickets to a tour. There isn't one. There's you.

const SPOTS := {"f_rock": Vector3(80.6, 0, 48.4), "f_crates": Vector3(90.0, 0, 42.4), "f_bench": Vector3(71.8, 0, 38.0)}
const WAIT := {"Bernice": [9.6, 44.6, 60], "Wendell": [8.4, 44.3, 40], "Hal": [7.0, 44.6, 30]} # by the bus stop
const HAL := [67.3, 10.3, 200] # gone
const LIES := {
	"f_rock": ["It fell out of the sky.", "It's our founder.", "Second biggest of its kind."],
	"f_crates": ["They're waiting for a ship.", "Nobody's allowed to ask.", "That's where we keep the echo."],
	"f_bench": ["A king sat there.", "Oldest bench still working.", "You have to make a wish."]}
const BRASS := {
	"f_rock": ["IT FELL|out of the sky, on a Tuesday|Nobody was using the spot", "OUR FOUNDER|He never complained|Please don't lean on him", "THE SECOND BIGGEST|The biggest isn't speaking to us|We don't know what we did"],
	"f_crates": ["WAITING FOR A SHIP|There's no water|It's running late", "DON'T ASK|You were going to|We saw your face", "THE ECHO|is kept in here|here, here"],
	"f_bench": ["A KING SAT HERE|He said it was fine|It was fine", "STILL WORKING|The oldest bench that does|No breaks since 1954", "MAKE A WISH|One each. Sit down first|No refunds"]}
const REMARKS := [["Hal", "Is this still part of it?"], ["Wendell", "\"Road... goes... along.\" Got it."], ["Bernice", "I like a guide who doesn't look back."], ["Hal", "I touched a lamppost!"], ["Bernice", "Is the cart included?"], ["Wendell", "How do you spell \"dust\"?"], ["Hal", "Somebody waved at me. I think I'm famous here."], ["Bernice", "My sister went to Rome. She never got a flag."]]

var _at := {} # where they've gotten to
var _way := {} # and the way there, for each of them
var _last := Vector3.INF
var _said := 0
var _talk := 6.0


func _init() -> void:
	done_ = "Gave the tour"
	steps = [
		{"goal": "See what Gil's sold this time", "at": "@Gil", "do": _sold},
		{"goal": "Meet the tour at the bus stop", "at": "@Bernice", "do": _meet},
		{"at": SPOTS.keys(), "goals": {"f_rock": "Show the tour the rock", "f_crates": "Show the tour the crates", "f_bench": "Show the tour the bench"}, "do": _stop},
		{"goal": "Find Hal. The tour's one short", "at": "@Hal", "hide": 2, "clue": "Hal's missing from the tour. Bernice says to look for something that goes around", "do": _hal},
		{"goal": "Finish the tour at the lookout", "at": "look", "do": _view},
		{"goal": "See what the line's for, by the rock", "at": "f_rock", "later": true, "wait": "The tour's gone home. Wendell's writing it all up", "do": _line}]


func opens() -> bool: return G.day > 3
func on_tour() -> Array: return ["Bernice", "Wendell"] + ([] if n() == 3 else ["Hal"])


func guests(extra: Dictionary) -> void:
	if n() >= 1 and n() <= 4:
		for who: String in WAIT:
			var at: Array = HAL if who == "Hal" and n() == 3 else WAIT[who]
			if n() > 1 and who in on_tour() and _at.has(who): at = [_at[who].x, _at[who].z, 45]
			extra[who] = at
	if n() == 5 and not waiting():
		bring(extra, {"Burt": [82.2, 48.9, 260], "June": [83.2, 49.0, 268], "Walt": [84.2, 49.2, 268]})


func dress() -> void:
	if n() < 2: return
	for k: String in SPOTS:
		if n() < 5 and not (n() == 2 and k in left()): continue
		add("j_spot", SPOTS[k], 40, {"t": brass(k) if n() == 5 and not waiting() or over() else ""}, k, {"f_rock": "The rock", "f_crates": "The crates", "f_bench": "The bench"}[k])
	if n() == 5 and not waiting() or over(): add("j_spot", Vector3(90.8, 0, 31.4), 40, {"t": "TWO HILLS|They're hills|(Our guide likes a joke)"}, "f_hills", "A brass plate")


func brass(k: String) -> String: return BRASS[k][int(st().get(k, 0))]


# ---------------------------------------------------------------- they come along behind

func tick(dt: float) -> void:
	if n() < 2 or n() > 4 or g.busy > 0 or not g.playing or not is_instance_valid(g.you): return
	var p := s.town.p
	var at := g.you.position * Vector3(1, 0, 1)
	var r := p.room_of(at)
	if r >= 0 and p.rooms[r].house == "lobby": return # there's nothing in there they've paid for
	var jumped := _last != Vector3.INF and _last.distance_to(at) > 3.0
	_last = at
	var l := on_tour()
	var moving := false
	for i in l.size():
		var f: Person = p.folk.get(l[i])
		if f == null: continue
		var from := f.position * Vector3(1, 0, 1)
		var way: Array = _way.get_or_add(l[i], [])
		if jumped or from.distance_to(at) > 16.0:
			f.position = p.nearest_free(at + Vector3(-1.5 + i * 1.3, 0, 1.9))
			f.speed = 0.0
			way.clear()
			_at[l[i]] = f.position
			if i == 0 and g.robot == null: g.bark("We've caught up! Hal had to go back for his sandwich." if "Hal" in l else "We've caught up!", f)
			continue
		if way.is_empty() or way[-1].distance_to(at) > 0.3: way.append(at)
		way.assign(Regulars.short_cut(way, from))
		var going := false
		if from.distance_to(at) > 2.3 + i * 1.05 and not way.is_empty():
			var d: Vector3 = way[0] - from
			if d.length() < 0.35: way.pop_front()
			else:
				going = true
				var to := from + d.limit_length(dt * (5.4 if from.distance_to(at) > 5.5 else 3.9))
				f.position = Vector3(to.x, p.floor_at(to), to.z)
				f.turn(atan2(d.x, d.z))
		f.speed = 3.0 if going else 0.0
		if not going: f.turn(atan2(at.x - from.x, at.z - from.z))
		moving = moving or going
		_at[l[i]] = f.position
	if moving and g.robot == null:
		_talk -= dt
		if _talk < 0.0 and _said < REMARKS.size():
			_talk = 11.0
			var q: Array = REMARKS[_said]
			_said += 1
			if q[0] in l and p.folk.has(q[0]): g.bark(q[1], p.folk[q[0]])


## Everybody in a row, looking at whatever it is.
func _gather(at: Vector3) -> void:
	await g.ui.fade(1.0, 0.25)
	var p := s.town.p
	var l := on_tour()
	room_for(at, 2.0, l)
	g.put_you(at + Vector3(-1.3, 0, 0.3), 90.0)
	park(p.nearest_free(at + Vector3(-3.4, 0, 1.6)), 90)
	for i in l.size():
		var f: Person = p.folk.get(l[i])
		if f == null: continue
		f.position = p.nearest_free(at + [Vector3(0.9, 0, 1.3), Vector3(-0.2, 0, 1.7), Vector3(1.7, 0, 0.5)][i])
		f.speed = 0.0
		f.turn(atan2(at.x - f.position.x, at.z - f.position.z), true)
		_at[l[i]] = f.position
		_way[l[i]] = []
	g.cam(at + Vector3(0.6, -0.2, 0.9), 7.0)
	await g.ui.fade(0.0, 0.25)


# ---------------------------------------------------------------- the tour

func _sold(id: String) -> void:
	await g.talk([["Gil", "There you are! How are your feet? Can you walk backward? Doesn't matter! You're the tour!"], ["You", "What tour?"], ["Gil", "The tour! Two dollars a head! I sold three tickets off the last bus, and then they asked me when it starts!"],
		["You", "Where does it go?"], ["Gil", "That's the beauty of it! Nobody's asked!"], "Gil gives you a flag. It says TOUR. On the back it says MATTRESSES, and that's been crossed out."])
	var i := await g.ask("Gil", "Three stops! Keep it moving! What'll you tell them?", ["The truth.", "I'll think of something.", "What is there to see?"])
	await g.talk([["Gil", ["No, no, no! They paid!", "That's what I said! In nineteen ninety-one!", "There's a rock! There's some boxes! There's a bench! That's three more things than there were yesterday!"][i]], ["Gil", "Rock's down past the cabins! Boxes are by the edge! The bench is the one outside the diner! They're at the bus stop! Hold the flag up!"]])
	got(id)


func _meet(id: String) -> void:
	await g.talk([["Bernice", "You've got the flag! Wendell, it's got a flag. I'm Bernice. I've got my walking shoes on, and I've got my other shoes in my bag."], ["Wendell", "Wendell. I write guidebooks. I've done nine towns. Two of them have asked me not to come back."],
		["Hal", "I'm Hal. Is this it? Is this the first thing? I love it."], ["Bernice", "Hal's easily pleased. We lost him for two hours once, in an elevator."], ["Bernice", "You go in front, dear. We'll look at the back of your head."]])
	got(id)
	g.bark("(They'll follow you. All three stops, in any order.)")


func _stop(id: String) -> void:
	await _gather(SPOTS[id])
	var k := 3 - left().size() # how many there've been
	await g.talk({"f_rock": ["It's a rock. It's about as big as a stove. It isn't doing anything.", ["Hal", "Oh, wow."]], "f_crates": ["It's three wooden crates, by a drop. Nothing's written on them. There's no road to them, either.", ["Bernice", "Well, somebody put them there."]],
		"f_bench": ["It's a bench.", ["Wendell", "I've got a whole page for this one."]]}[id])
	var i := await g.ask("Wendell", ["And what's the story here?", "Pencil's ready. What are we looking at?", "Last stop. Make it a good one."][k], LIES[id])
	await g.talk({
		"f_rock": [["Everybody looks up.", ["Bernice", "Will there be another one?"], ["You", "Not today."], ["Bernice", "They think of everything here."]], ["Hal reaches up to take a hat off, and there isn't one, so it's more of a salute.", ["Wendell", "How do you spell him?"], ["You", "R, O, C, K."], ["Wendell", "Scottish."]],
			[["Bernice", "Where's the biggest one?"], ["You", "Ohio."], ["Bernice", "We've been to Ohio! Nobody said!"]]],
		"f_crates": [["You all look at the edge. There's a mile of air. There's no water in it.", ["Hal", "It's late, then."], ["Wendell", "\"Harbor... quiet.\""]], [["Wendell", "Why not?"], "You look at Wendell for as long as you can.", ["Wendell", "I withdraw the question."]],
			[["Hal", "HELLO?"], "Nothing. The three of them lean in.", ["You", "It's asleep."], ["Hal", "(whispering) Sorry."]]],
		"f_bench": [[["Bernice", "Which one?"], ["You", "He didn't like to say."], "All three of them sit down on it, very straight, one at a time, and get up again a bit grander."], [["Wendell", "What does it do?"], ["You", "You're looking at it."], "They watch it work. It's sort of restful."],
			["Hal sits down, and shuts both eyes, and thinks hard.", ["Hal", "I wished I'd come on this tour."], ["Bernice", "Well, look at that. It works."]]]}[id][i])
	if left().size() > 1:
		got(id, {id: i})
		g.cam_back()
		return
	await g.talk([["Wendell", "That's three. Is there a finish? A tour wants a finish."], ["You", "There's a lookout, at the edge. Come on, all three of you."], ["Bernice", "Both."], ["You", "What?"], ["Bernice", "Both of us. Hal's gone."],
		["Wendell", "He was here for the %s." % {"f_rock": "rock", "f_crates": "crates", "f_bench": "bench"}[id]], ["Bernice", "He'll be looking at something. It'll be going around. It's always something that goes around."]])
	got(id, {id: i})
	g.cam_back()


func _hal(id: String) -> void:
	await g.talk(["Hal's sitting on an upturned bucket, in front of Washer 1. There's nothing in it. It's going around.", ["Hal", "Shh. It's about to do the good part."], "You wait. It does it.", ["You", "..."], ["You", "That was good."],
		["Hal", "Is this one of the three?"], ["You", "It's extra."], ["Hal", "There's always something extra, if you get lost right. The others never get lost. They've only ever seen what was on the list."], "You watch it go around once more. Then you count everybody. Then you count again, slowly, pointing."])
	_at["Hal"] = Vector3(HAL[0], 0, HAL[1])
	got(id)


func _view(id: String) -> void:
	await _gather(Vector3(89.6, 0, 30.4))
	g.cam(Vector3(94.0, 0, 28.6), 14.0)
	await g.talk(["You've run out of rock, and boxes, and bench. There's only the sky, and the two hills, a long way off.", ["Wendell", "And those?"], "You've told three lies in a row. You're tired. You tell the truth."])
	var i := await g.ask("You", "The truth is:", ["They move. Not a lot.", "They used to be farther apart.", "I think they're listening."])
	await g.talk([["Bernice", "..."], "They laugh. They laugh so much that Hal has to be held up.", ["Bernice", ["\"They move!\" Oh, that's good. That's very dry.", "\"FARTHER APART!\" Oh, that's good. Like an old couple!", "\"LISTENING!\" Oh, that's good. Hello, boys!"][i]], ["Wendell", "You had me with the %s. You nearly had me with the bench. But I know a hill when I see one." % ["rock falling on a Tuesday", "founder", "one in Ohio"][int(st().get("f_rock", 0))]],
		["You", "Ha."], "You laugh too. It seems like the thing to do. Then you look past them."])
	await g.play(Dime.new({"far": true}))
	Sound.play("honk", -14.0)
	await g.talk([["Bernice", "That's our bus! Best two dollars I ever spent. We're telling everybody."], ["Hal", "Goodbye, rock!"]])
	await g.ui.fade(1.0, 0.4)
	g.tip(6.0)
	got(id, {"truth": i})
	g.cam_back()
	await g.ui.fade(0.0, 0.4)


func _line(id: String) -> void:
	var words := brass("f_rock").split("|")
	await g.ui.fade(1.0, 0.25)
	room_for(SPOTS[id], 1.2, ["Burt", "June", "Walt"])
	g.put_you(SPOTS[id] + Vector3(2.1, 0, -0.6), 110.0)
	park(s.town.p.nearest_free(SPOTS[id] + Vector3(4.6, 0, -1.6)), 90)
	g.cam(SPOTS[id] + Vector3(1.5, 0, 0.9), 7.5)
	await g.ui.fade(0.0, 0.25)
	await g.talk([["Burt", "Back of the line's back there."], ["You", "For the rock?"], ["June", "Shh. There are people reading."], "There's a brass plate on two posts. It wasn't here yesterday. It says %s." % words[0], ["Walt", "%s. %s. I've walked past that every day of my life." % [words[1], words[2]]],
		["You", "I made that up."], ["Burt", "Did you now."], ["You", "Yesterday. For the tour."], ["Burt", "It's in brass. Look at it. They don't put made-up things in brass. It's too heavy."],
		["June", "It's in the guidebook, too. Wendell's sent forty copies. \"A town that has everything, and doesn't mention it.\""], ["You", "And the hills? I told him about the hills."], "June finds the page. It's a short one.", ["June", "\"TWO HILLS. They are hills. The guide will try to tell you otherwise. The guide has a wonderful sense of humor.\""]])
	Sound.play("honk", -12.0)
	await g.talk([["Gil", "MAKE ROOM! There's forty on this one! Who's got the flag? Who's got my flag?"], ["Burt", "There's a trick to it. I'll show them. You stand here, and you squint, and you can see where it's been thinking."], "It isn't on the plate, that part. You never said it. You look at the rock.", "You squint."])
	g.tip(6.0)
	g.postcard()
	got(id)
	g.cam_back()


func pressed(id: String) -> bool:
	if n() >= 5 and id in SPOTS.keys() + ["f_hills"]:
		if id == "f_hills": await g.talk(["TWO HILLS. They're hills. (Our guide likes a joke.)", "You look past the plate at the hills. They're a bit closer together than they are in the picture."])
		elif over(): await g.talk(["%s. %s. %s." % Array(brass(id).split("|")), {"f_rock": "Somebody's left it a flower.", "f_crates": "Somebody's put an ear to one of them, and left a bit of ear on it.", "f_bench": "Somebody's polished it. Only the bit where you'd sit."}[id]])
		else: return false
		return true
	if n() < 2 or n() > 4: return false
	match id:
		"@Bernice": await g.talk([["Bernice", ["After you, dear. You've got the flag.", "My feet are fine. Ask me again and they won't be."][randi() % 2]]])
		"@Wendell": await g.talk([["Wendell", ["Don't mind me. I'm describing you. How do you spell \"brisk\"?", "I've got a page on the parking lot. It's a good one. It's got lines in it."][randi() % 2]]])
		"@Hal": await g.talk([["Hal", ["Is this one of the three?", "This is my favorite part. All of it so far."][randi() % 2]]])
		_: return false
	return true


func news() -> Array:
	if not over() or all._since(int(st().get("day", 0))) != 1: return []
	return ["THE YAWNER. Now also in the guidebook.", "FORTY VISITORS SEE ROCK. \"It's smaller than the picture,\" says one. There wasn't a picture. We're looking into it.", "WANTED: another bench. Same as the first one, but older. See Gil."]
