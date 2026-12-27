class_name Staff
extends RefCounted
## Days ten to twelve: seven, eight and nine on the list. For the first time since 1911 there's nobody who has to stay up,
## so the people who live here go to bed. They get staff rates.

var g: Game
var s: Story
var _pie: Node3D
var _line_up: Parade
var _finger: Node3D
var _step := 0
const POOL := Vector3(29.0, 0, 24.0)
const IN_POOL := Vector3(27.4, 0, 23.0)
const PIE_HOME := Vector3(30.0, 0, 31.0)
const PIE_FROM := Vector3(80.0, 0, 41.0)
const STAMPS := [Vector2(48, 41), Vector2(56, 43), Vector2(50, 39.6), Vector2(62, 41.6), Vector2(70, 43), Vector2(64, 39.6), Vector2(76, 41.4), Vector2(82, 43)]


func steps() -> Array:
	var d := s.days
	var out: Array = [
		{"id": "ten", "day": 10, "hour": 7.5, "spot": "bed", "goal": "See who's still up", "sub": "Hardly anybody. It's the first time since 1911.", "at": "@Maureen", "start": d._morning.bind("Day ten", "Staff rates"), "do": _ten},
		{"id": "room5d", "goal": "Clean Room 5", "sub": "Doris is in it. She took her own clothespins.", "at": "door5", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("socks", "The Sock Desert")}]
	out += d._dream("socks")
	out += [
		{"id": "doris2", "goal": "See if Doris is up", "sub": "It's a weekday. It's past nine. Nobody's said a word.", "at": "@Doris", "cart": true, "day": 10, "hour": 11.0, "do": _doris},
		{"id": "room10", "goal": "Clean Room 10", "sub": "It isn't ticking. That's what's wrong with it.", "at": "door10", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("clock", "Lake Clock")}]
	out += d._dream("clock")
	out += [
		{"id": "walt2", "goal": "Tell Walt what time it is", "sub": "He's only asking to be polite.", "at": "@Walt", "cart": true, "day": 10, "hour": 11.0, "do": _walt},
		{"id": "list7", "goal": "Read number seven", "sub": "Six done. This one isn't asking for anything. Otis has read it twice.", "at": "@Otis", "hour": 20.0, "do": _list7},
		{"id": "pegs", "goal": "Hang up the big one", "sub": "Room 11's helping with the laundry. Its pillowcase goes over the pool.", "start": _line, "at": ["peg0", "peg1", "peg2"], "goals": _next_peg, "verb": "Hang it", "do": _peg},
		{"id": "sleep10", "goal": "Go to bed", "sub": "Everything smells of clean laundry, for miles.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall10", "place": "hall", "goal": "Say thank you to Room 11", "sub": "It did a whole pillowcase. With one finger.", "at": "door11", "verb": "Say thank you", "do": _hall10},
		# ------------------------------------------------ day eleven
		{"id": "elevens", "goal": "See what Maureen's measuring", "sub": "She's out at the pool, with a tape measure.", "at": "@Maureen", "day": 11, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day eleven", "It had to happen"), "do": _elevens},
		{"id": "room8b", "goal": "Clean Room 8", "sub": "There's a turnstile on it. Gil's in there. It's his turnstile.", "at": "door8", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("pears", "The Pear Orchard")}]
	out += d._dream("pears")
	out += [
		{"id": "gil2", "goal": "See what Gil's giving away", "sub": "That's never been written down before.", "at": "@Gil", "cart": true, "day": 11, "hour": 11.0, "do": _gil},
		{"id": "suspects", "goal": "Go to the line-up", "sub": "Pim's got everybody outside Room 10. There aren't any police.", "at": "@Pim", "start": _suspects_in, "do": _suspects},
		{"id": "lineup", "goal": "Have a look at the suspects", "sub": "Pim says not to touch the one on the end.", "at": ["sus0", "sus1", "@Cal"], "verb": "Question", "start": _suspects_in, "do": _suspect},
		{"id": "accuse", "goal": "Tell Pim who it was", "sub": "Choose carefully. It's going in the paper.", "at": "@Pim", "start": _suspects_in, "do": _accuse},
		{"id": "room4b", "goal": "Clean Room 4", "sub": "There's a sign on it that says SILENCE. She made it herself.", "at": "door4", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("exam", "The Field Exam")}]
	out += d._dream("exam")
	out += [
		{"id": "linda2", "goal": "Ask Dr. Lindqvist for a reading", "sub": "She's got a crease down one side of her face, and no needles.", "at": "@Dr. Lindqvist", "cart": true, "day": 11, "hour": 11.0, "do": _linda},
		{"id": "list8", "goal": "Read number eight", "sub": "Room 11's list. Seven done. The whole street's got pins and needles.", "at": "@Otis", "hour": 20.0, "do": _list8},
		{"id": "stamp", "goal": "Stamp where the light is", "sub": "Room 11's foot's asleep. Wake it gently. In time, if you can.", "start": _gather, "live": _stamping, "bot": _spot, "arrow": func() -> Vector3: return _spot() + Vector3(0, 1.6, 0), "do": _woken},
		{"id": "toe", "goal": "Do something about the toe", "sub": "It's come up through the road. It's out in the cold.", "at": "toe", "verb": "Well?", "start": _toe_out, "do": _toe},
		{"id": "sleep11", "goal": "Go to bed", "sub": "Your own feet are lovely and warm.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall11", "place": "hall", "goal": "Ask Room 11 about its foot", "sub": "It went very quiet, after.", "at": "door11", "verb": "Ask", "do": _hall11},
		# ------------------------------------------------ day twelve
		{"id": "twelve", "goal": "It's waking up. Tell Maureen", "sub": "It only told you about the foot. She's here already. She's at the end of your bed.", "at": "@Maureen", "day": 12, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day twelve", "Something to eat, if it's no trouble"), "do": _twelve},
		{"id": "helping", "goal": "Go and look at the diner", "sub": "The sign says HELP YOURSELF. They're helping themselves.", "at": "@Leon", "hour": 8.0, "do": _helping},
		{"id": "room6b", "goal": "Clean Room 6", "sub": "Mae's in there. It smells of rain, and onions.", "at": "door6", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("garden", "The Vegetable Garden")}]
	out += d._dream("garden")
	out += [
		{"id": "mae2", "goal": "Hear what Mae's got to say", "sub": "There's more of it than usual.", "at": "@Mae", "cart": true, "day": 12, "hour": 11.0, "do": _mae},
		{"id": "room7c", "goal": "Clean Room 7", "sub": "Bev only went in to see if it needed anything. That was last night.", "at": "door7", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("orbit", "Breakfast, in Orbit")}]
	out += d._dream("orbit")
	out += [
		{"id": "bev2", "goal": "See what Bev's having", "sub": "That's her line. She's never had it said to her.", "at": "@Bev", "cart": true, "day": 12, "hour": 11.0, "do": _bev},
		{"id": "list9", "goal": "Read number nine", "sub": "Eight done. This one's very small. Otis has got the ladder out.", "at": "@Otis", "hour": 20.0, "do": _list9},
		{"id": "askpie", "goal": "Ask Mae about the big pie", "sub": "It's been in the clinic since day six. It's got a pulse.", "at": "@Mae", "do": _askpie},
		{"id": "pie", "goal": "Push the pie to the pool", "sub": "Get behind it. It's on wheels. Mind the corners.", "start": _wheel, "live": _pushing, "bot": func() -> Vector3: return s.behind(_pie, PIE_HOME, 2.8), "arrow": func() -> Vector3: return (_pie.position if is_instance_valid(_pie) else g.you.position) + Vector3(0, 3.0, 0), "do": _served},
		{"id": "sleep12", "goal": "Go to bed", "sub": "You had a slice. Everybody had a slice.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall12", "place": "hall", "goal": "See if Room 11's had enough", "sub": "It was a big pie. It's a big guest.", "at": "door11", "verb": "Knock", "do": _hall12}]
	return out


func guests(here: Dictionary) -> void:
	var st: String = G.step_id
	if st in ["ten", "room5d"]: here.Doris = []
	if st == "twelve": here.Maureen = [51.2, 7.9, 60] # she couldn't wait for you to get to the desk
	if st == "elevens": here.Maureen = [34.7, 23.6, 270]
	_printed(G.day == 11 and G.step_id != "toe", st == "elevens")
	if st in ["ten", "room5d", "doris2", "room10"]: here.Walt = []
	if st in ["elevens", "room8b"]: here.Gil = []
	if st in ["elevens", "room8b", "gil2", "room4b"]: here["Dr. Lindqvist"] = []
	if st in ["twelve", "helping", "room6b"]: here.Mae = []
	if st in ["twelve", "helping", "room6b", "mae2", "room7c"]: here.Bev = []
	match st:
		"doris2": here.Doris = [17.0, 16.0, 30]
		"walt2": here.Walt = [40.4, 16.0, 30]
		"gil2": here.Gil = [30.4, 16.0, 30]
		"suspects", "lineup", "accuse":
			here.Pim = [36.8, 19.6, 180]
			here.Cal = [36.9, 14.8, 0, "asleep"]
			here.Walt = [45.0, 16.4, 200]
			here.Reggie = [27.6, 18.6, 60]
		"toe":
			for q: Array in [["Bev", 61.6, 43.6, 60], ["Doris", 66.6, 44.0, 320], ["Mavis", 67.6, 41.4, 280], ["Lou", 60.4, 41.2, 90]]: here[q[0]] = q.slice(1)
		"linda2": here["Dr. Lindqvist"] = [15.4, 17.0, 60]
		"helping":
			here.Leon = [66.0, 30.6, 0]
			here.Burt = [61.4, 31.2, 180]
			here.Dotty = [68.8, 31.8, 300]
			here.Flo = [63.6, 31.6, 160]
		"mae2": here.Mae = [20.4, 16.0, 30]
		"bev2": here.Bev = [25.4, 16.0, 30]
		"pegs": here.Doris = [34.2, 27.6, 160] # out from behind the sign
		"stamp":
			var who := ["Bev", "Leon", "Flo", "Gil", "Mavis", "Lou", "Pim", "Doris"]
			for i in who.size(): here[who[i]] = [STAMPS[i].x + 1.8, STAMPS[i].y - 1.5, 30]
		"pie": # they're in the line
			here.Mae = []
			for who: String in Parade.LINE: here[who] = []


func tick(_dt: float) -> void:
	if G.place == "town" and g.place and g.place.things.has("sus0") and s.past("accuse"):
		for id: String in ["sus0", "sus1"]: g.place.remove(id)
	if G.place == "town" and g.place and g.place.things.has("toe") and s.past("sleep11"): g.place.remove("toe")


# ---------------------------------------------------------------- day ten

func _ten(_id: String) -> void:
	await g.talk([["Maureen", "It's snoring. Have you heard? It's got her in there, and it's snoring."], ["You", "Is that good?"], ["Maureen", "Good? I slept till six. I've never slept till six in my life."], ["Maureen", "There's always been one of us that stays up. My mother. Her mother. You'd sit in the office with a lamp, and you'd listen, in case it..."],
		["You", "In case it what?"], ["Maureen", "D'you know, nobody ever said."], ["Maureen", "Well. It's got a light on. It's got something to hold. It doesn't need watching."], ["Maureen", "So I've told them all, the whole street. You've lived on top of the best beds in the country all your lives, and there's not one of you that's had a night in one. Staff rates."],
		["Maureen", "Doris went first. She took her own clothespins. And Walt's in 10."], ["You", "Isn't Cal in 10?"], ["Maureen", "Cal's outside it. In a chair. He's not noticed, love."]])


func _doris(_id: String) -> void:
	await g.talk([["Doris", "I slept in, dear. On a weekday."], ["You", "Did you sleep?"], ["Doris", "Like a clothespin in a bag."], "She's got a brown sock in each hand. They match. She keeps looking at them, one and then the other.", ["Doris", "They were on the pillow. Left and right."], ["Doris", "And this. It's got wool on it. It says to say the curtains came up lovely."]])
	g.give("globe_socks")
	g.tip(11.0)
	await g.talk([["Doris", "I'm not going to pair them up. I'm going to wear them. It's a cold floor, in that laundry. He was always telling me."]])


func _walt(_id: String) -> void:
	await g.talk([["Walt", "What time is it?"], ["You", "Eleven."], ["Walt", "Is it."], "He doesn't look. He's got a white stripe around his wrist, where the sun's never been.", ["Walt", "I've left my watch in there. I'm not going back for it. It's got a lake."], ["Walt", "This was in the toolbox, though. Under \"WRENCH\"."]])
	g.give("globe_clock")
	g.tip(10.5)
	await g.talk([["Walt", "Has your foot been fizzing?"], ["You", "No."], ["Walt", "No. Mine only does it on Main Street."], ["Walt", "I'm going to go and sit on some stairs. Not for anything. Just to see if anybody comes in."]])


func _list7(_id: String) -> void:
	await g.talk([["Otis", "It isn't a want. All the other ones are wants."], "\"7. IS THERE ANY LAUNDRY I COULD HELP WITH. I'VE ONLY BEEN LYING HERE.\"", ["Otis", "It's embarrassed."], ["You", "It wants to be useful."], ["Otis", "It's holding up four counties."], ["You", "I don't think anybody's ever told it."],
		["Otis", "Well, what's it going to... it's the size of a... what laundry have we got that's that size?"], "Out of the window, by the pool, there's Doris. She's got a circus tent, and she's looking for the corners."])


func _line() -> void:
	var t := s.town
	if not t.p.things.has("bigwash"):
		t.add("d_bigwash", POOL.x, POOL.z, 0, {}, {"id": "bigwash", "name": "The big one", "free": true})
		t.p.things["bigwash"].use = false
		t.p.things["bigwash"].node.set_meta("always", true)
	for i in 3:
		if t.p.things.has("peg%d" % i) or G.did("pegs:peg%d" % i): continue
		t.add("d_bigpeg", [21.6, 29.0, 36.4][i], 28.2, 0, {}, {"id": "peg%d" % i, "name": "A peg", "free": true})
	_goosed()
	if not G.did("doris_line"):
		G.done("doris_line")
		g.cam(Vector3(33.4, 0.6, 26.8), 11.0)
		t.p.from_ = Vector3(34.4, 0, 28.6) # or there's nobody there, seen from the office
		t.p.look_round(t.p.from_)
		await g.wait(1.2) # it's a way off, and there's nobody in the picture till it gets there
		await g.talk([["Doris", "It's for her, dear. The pillow. She can't lie on it bare, she'll go shiny."], ["Doris", "I've got three clothespins. They were holding up a tent. You do those, and I'll hold my breath."]])
		g.cam_back()


const GOOSE := Vector3(41.4, 0, 33.4)


func _pegs_left() -> Array: return ["peg0", "peg1", "peg2"].filter(func(q: String) -> bool: return not G.did("pegs:" + q))


func _next_peg(id: String) -> Array:
	if _pegs_left().size() > 1: return ["Hang up the big one", "Room 11 wants to help with the laundry. This is a pillowcase about its size. It goes over the pool.  %d\u00a0of\u00a03" % (3 - _pegs_left().size())]
	return ["Get the last clothespin off the goose", "It isn't running away. It's just standing there with it."] if id != "" else ["", ""]


## The third one's gone for a walk.
func _goosed() -> void:
	var l := _pegs_left()
	if l.size() != 1 or s.town.p.things.has("peggoose"): return
	s.town.p.remove(l[0])
	s.town.add("hw_goose", GOOSE.x, GOOSE.z, 230, {}, {"id": "peggoose", "name": "The goose", "free": true}).set_meta("always", true)
	s.town.add("d_bigpeg", GOOSE.x - 0.5, GOOSE.z - 0.3, 60, {}, {"id": l[0], "name": "A peg", "free": true})
	s.town.p.things[l[0]].verb = "Ask for it back"


func _off_the_goose(id: String) -> void:
	await g.talk(["The goose has got one end of the clothespin. You take hold of the other. You look at each other.", ["You", "Please."], "Nobody's ever tried that. It has to think about it. It lets go."])
	await g.ui.fade(1.0, 0.3)
	s.town.p.remove("peggoose")
	g.put_you(Vector3([21.6, 29.0, 36.4][int(id.right(1))], 0, 29.2), 180.0)
	await g.ui.fade(0.0, 0.3)


func _peg(id: String) -> void:
	if s.town.p.things.has("peggoose"): await _off_the_goose(id)
	Sound.play("clunk", -4.0, 0.8)
	s.town.p.remove(id)
	var done_ := ["peg0", "peg1", "peg2"].filter(func(q: String) -> bool: return G.did("pegs:" + q)).size() + 1
	var wash: Node3D = s.town.p.things["bigwash"].node
	if done_ < 3:
		g.bark(["One end's up. The other end's in the pool.", "Two. It's got the middle wet."][done_ - 1])
		await g.wait(0.6)
		if done_ == 2:
			await g.talk([["Doris", "And there's one by my foot. There was one by my foot."], "The goose goes by, on its way to the parking lot. It's got a clothespin the size of a park bench. It doesn't look at anybody."])
			G.done("pegs:" + id)
			_goosed()
		return
	g.cam(POOL + Vector3(0, 2, 0), 24.0)
	await g.talk(["Three. You step back. It's up.", "It isn't, though. It's sagging. It's sagging slowly, right in the middle, down toward the deep end.", ["Doris", "It wants a prop. It wants a great long... oh, it'll be all over chlorine."], "The pool goes very still."])
	Sound.play("splash", 0.0, 0.5)
	_finger = s.town.add("d_finger", POOL.x, POOL.z + 0.3, 0, {}, {"free": true})
	_finger.set_meta("always", true)
	_finger.position.y = -9.0
	var warm: Node3D = s.town.add("d_mitten", POOL.x, POOL.z + 0.3, 0, {"face": 0, "c": "c8303a"}, {"s": 0.5, "free": true}) # it's still got it on
	warm.reparent(_finger)
	warm.position = Vector3(0, 4.6, 0)
	var t := g.create_tween()
	t.tween_property(_finger, "position:y", 0.0, 3.0 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(wash, "position:y", 1.6, 3.0 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	await g.wait(3.2)
	await g.talk(["It comes up in the middle of the pool, one finger, about as big as a grain silo, with a very clean nail.", "It finds the line. It lifts. It does it the way you'd lift up a cat's chin.", ["Doris", "...Left a bit, dear."], "It goes left a bit.", ["Doris", "There. Oh, that's perfect. That'll be dry by morning. Aren't you good?"],
		"The finger doesn't know what to do with itself. It goes slightly pink."])
	g.cam_back()


func _hall10(_id: String) -> void:
	await g.talk([["You", "It's dry already. Doris says you're the best prop she's ever had."], ["Room 11", "...oh. it was nothing. i was only lying here..."], ["You", "You're holding up a town. Did you know that?"], ["Room 11", "...am i?"], ["You", "There's a hundred and eleven people. There's a diner. They put flowers in, on your left knee."],
		["Room 11", "...i thought it was moss..."]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk([["Room 11", "...i was a bit ashamed, you know. to have dropped off. everybody else was getting on with it. mountains, and that. i thought they'd all be saying, look at that one, just lying there..."], ["You", "They came from all over. They came because you were lying there."], "It doesn't say anything. But the carpet goes warm, all the way up to the walls.", "And a long way off, under everything, trying ever so hard to be nobody at all:", "Tup."])
	Sound.play("thud", -6.0, 0.35)
	await s.days._wake()


# ---------------------------------------------------------------- day eleven

## What a finger leaves, if it's been in the water. And somebody's measuring it.
func _printed(on: bool, tape: bool) -> void:
	var t := s.town
	if on and not t.p.things.has("print"): t.add("hw_print", POOL.x + 0.4, POOL.z, 14, {}, {"y": 0.34, "id": "print", "name": "", "free": true, "s": 1.15})
	elif not on and t.p.things.has("print"): t.p.remove("print")
	if on: t.p.things["print"].use = false
	if tape and not t.p.things.has("tape"):
		t.add("hw_tape", 33.8, 23.6, 0, {}, {"y": 0.62, "id": "tape", "name": "", "free": true})
		t.p.things["tape"].use = false
	elif not tape and t.p.things.has("tape"): t.p.remove("tape")


func _elevens(_id: String) -> void:
	g.cam(POOL + Vector3(1, 0, 0), 15.0)
	await g.talk([["Maureen", "There's a fingerprint on my pool."], "She lets go of the tape. It goes back in its box, all nine feet of it.", ["Maureen", "Nine by six. And that's only the middle."], ["You", "It was helping with the laundry."], ["Maureen", "I know it was. I'm having it framed. I don't know how. I'm having it fenced."], "She's got a calendar out. She looks at the day. She turns it around, so that you can see.", ["Maureen", "Eleven. I've always hated an eleven. I've always kept my coat on."],
		["Maureen", "I don't have my coat on."], ["Maureen", "Gil's in 8. He's put a turnstile on it. He's charging himself."], ["Maureen", "And the doctor's in 4, and she told me she's only going in to take readings. She had her pajamas on, love. They've got needles on them."]])
	g.cam_back()


func _gil(_id: String) -> void:
	await g.talk([["Gil", "I owe you a dollar. You said \"ooh\"."], ["You", "That's the other way around."], ["Gil", "Is it? I got in a muddle. I woke up, and I had this in my hand, and I thought, that's twelve bucks. And then I thought, no, it isn't. It's a globe."]])
	g.give("globe_pears")
	await g.talk([["Gil", "There. No tip. I mean, there is a tip. It's: a pear's only good for ten minutes."], ["Gil", "I'm changing the sign. On the pillow, when she's back. It's going to say, \"WORLD'S LARGEST. HAVE A SIT.\""], ["Gil", "Watch the step on your way past. It's started tickling people."], "He gives you an apple, out of his pocket. He doesn't say anything about it. He's trembling slightly."])


func _linda(_id: String) -> void:
	await g.talk([["Dr. Lindqvist", "I slept."], ["You", "What did the needles say?"], ["Dr. Lindqvist", "I did not put them on. I do not have a reading. I have only got a..."], "She thinks about it. She's got a crease down her face from the pillow. It suits her.", ["Dr. Lindqvist", "It was lovely. That is not a unit."]])
	g.give("globe_exam")
	g.tip(11.11)
	await g.talk([["Dr. Lindqvist", "I have crossed out the title of my paper. It was \"On the Mechanism of the Yawn\". It is now \"I Do Not Know: A Study\". It is much shorter. It has got a picture of a dog in it."]])


func _list8(_id: String) -> void:
	await g.talk(["\"8. MY FOOT'S GONE TO SLEEP.\"", ["Otis", "The rest of it's asleep. How's it noticed the foot?"], "\"SORRY. IT'S THE LEFT.\"", ["You", "Where's its left foot?"], ["Otis", "I looked it up. I did it off Lou's map, with a ruler. It's Main Street."], "The coffee in his cup is fizzing. It doesn't have anything in it that fizzes.",
		["Dr. Lindqvist", "(on the telephone) You must stamp. Everybody. It is very simple. It is like a leg, on a train. But gently! And together! If it kicks, we are in Ohio."]])


func _gather() -> void:
	_step = 0
	if G.did("stamp_talk"): return
	G.done("stamp_talk")
	await g.talk([["Lou", "Right! Everybody out! Sensible shoes! Follow the housekeeper!"], ["Mavis", "I've come in my slippers, dear. I'll do the quiet ones."]])


func _spot() -> Vector3:
	var q: Vector2 = STAMPS[mini(_step, STAMPS.size() - 1)]
	return Vector3(q.x, 0, q.y)


func _stamping(_dt: float) -> bool:
	var t := s.town
	if not t.p.things.has("stampspot"):
		t.add("d_spot0", _spot().x, _spot().z, 0, {}, {"id": "stampspot", "name": "Here", "free": true})
		t.p.things["stampspot"].use = false
		t.p.things["stampspot"].node.set_meta("always", true)
	var n: Node3D = t.p.things["stampspot"].node
	n.position = _spot() + Vector3(0, 0.05, 0)
	if g.you.position.distance_to(_spot()) < 1.3:
		_step += 1
		Sound.play("thud", 0.0, 0.7 + _step * 0.05)
		g.stage.shake = 0.2 + _step * 0.05
		for f: Person in t.p.folk.values(): # everybody does it with you
			if f.position.distance_to(g.you.position) < 14.0:
				var w := f.create_tween()
				w.tween_property(f, "position:y", 0.45, 0.12)
				w.tween_property(f, "position:y", 0.0, 0.12)
		g.bark(["STAMP. The road goes \"fzzz\".", "STAMP. Every bell in the gift shop.", "STAMP. \"Is it doing anything?\" \"It's TINGLING.\"", "STAMP. A hubcap goes off by itself.", "STAMP. Somebody's started clapping on the off beat. It's the ice machine.", "STAMP. \"I can feel its toes!\"", "STAMP. The whole street's gone pins and needles.", "STAMP."][_step - 1])
	return _step >= STAMPS.size()


func _woken(_id: String) -> void:
	s.town.p.remove("stampspot")
	g.cam(Vector3(66, 0, 42), 34.0)
	Sound.play("boom", -4.0, 0.5)
	g.stage.shake = 1.0
	await g.talk(["It starts at the bus stop end, and it goes right the way along, under everybody's shoes. FZZZZZZZZZZ.", "And Main Street wiggles its toes.", "Only a bit. About four feet. The diner goes up and comes down, and the pie case goes \"ting\".", ["Bev", "Nobody spilled! Did you see that? Nobody spilled!"], "There's a sigh, from everywhere. Somebody's got the last boot off.",
		["Mavis", "Well, I think that's the best dance we've ever had."], ["Leon", "Same time tomorrow?"], "And then the road goes \"pop\"."])
	g.postcard()
	_toe_out()
	Sound.play("pop", 0.0, 0.4)
	Sound.play("boom", -6.0, 0.8)
	g.stage.shake = 0.8
	await g.wait(1.2)
	await g.talk(["Nobody says anything.", ["Mavis", "Is that...?"], ["Lou", "That's the big one."], ["You", "We stamped too well."], ["Bev", "Hon, it's in my loading zone."]])
	g.cam_back()


## It's in the road, till you've gone to bed. It isn't always wearing the same thing.
## Everybody, in a ring, for the time it takes.
func _gather_round() -> void:
	await g.ui.fade(1.0, 0.35)
	for q: Array in [["Bev", -2.6, -0.4], ["Lou", -2.0, -2.0], ["Doris", 0.2, -2.7], ["Mavis", 2.4, -1.3], ["Walt", 2.6, 0.8], ["Kit", 1.1, 2.6], ["Nell", -0.9, 2.7]]:
		s.town._stand(q[0], [64.0 + q[1], 41.6 + q[2], rad_to_deg(atan2(-q[1], -q[2]))])
	await g.ui.fade(0.0, 0.35)


func _toe_out() -> void:
	if s.town.p.things.has("toe"): return
	var on: String = ["", "heap", "sock", ""][int(G.flags.get("toe", 0))]
	s.town.add("hw_toe", 64.0, 41.6, 20, {"on": on}, {"id": "toe", "name": "The big toe", "solid": true, "look": "It's as big as a car. It wriggles when you look at it."})
	s.town.p.things["toe"].reach = 3.0
	s.town.p._mark_paths()


func _toe(_id: String) -> void:
	await g.talk(["You didn't know a toe could have gooseflesh. You can see that it'd rather be back in.", ["Doris", "It's caught cold, dear. Look at it. It's blue around the edges."], ["Lou", "We can't push it. That's four counties of leg."]])
	var i := await g.ask("You", "It's looking at you. It's a toe, and it's looking at you.", ["Put a towel on it", "Ask Doris for a sock", "Just hold it for a bit"])
	G.flags["toe"] = i + 1
	if i == 0:
		s.town.p.remove("toe")
		s.town.add("hw_toe", 64.0, 41.6, 20, {"on": "towel"}, {"id": "toe", "name": "The big toe", "solid": true})
		Sound.play("rustle", -2.0, 0.7)
		await g.talk(["You put a towel on it. It's a bath towel. It looks like a napkin on a whale.", "You put another one on. Then Mavis takes off her cardigan."])
	if i == 2: await g.talk(["You put your arms around it. They don't go around. It's like holding a cold loaf.", "After a while it isn't so cold. After a while there's somebody next to you. It's Bev. Then it's Lou."])
	if i != 1: await _gather_round()
	if i != 2: s.town.p.remove("toe")
	_toe_out()
	if i < 2: Sound.play("rustle", -2.0, 0.7)
	await g.talk([["Then there's a line, and everybody's got something.", ["Mavis", "It doesn't want to be covered, dear. It wants to know that somebody's minded."]],
		[["Doris", "I've got one. It came up out of the wash in 1988, and I've never known who to ask."], "It's brown, with a yellow top. It takes four of you, with a corner each, and Lou on a ladder shouting \"HEEL\". There isn't a heel.", "It fits. There's a hole in it, and the nail looks out.", ["Doris", "...I've got the other one, too. I'll keep it by."]],
		["Then it's the whole street, in a ring, not saying anything, holding a toe.", ["Bev", "I've been on worse dates."]]][i])
	Sound.play("whale", -8.0, 1.0)
	await g.talk(["It wriggles. The road gives a sort of a hiccup. It'll go back in by itself, when it thinks that nobody's looking.", "So everybody looks at the sky for a bit, and hums."])


# the line-up: everybody in town who begins with C, or might

func _suspects_in() -> void:
	var t := s.town
	if t.p.things.has("sus0"): return
	t.add("hw_constance", 33.0, 16.6, 0, {}, {"id": "sus0", "name": "Constance", "solid": true, "look": "It's a vacuum cleaner. It's watching you."})
	t.add("hw_goose", 35.2, 16.8, 0, {}, {"id": "sus1", "name": "The goose", "solid": true, "look": "It's got a pencil. It's not going to discuss it."})


func _suspects(_id: String) -> void:
	await g.talk([["Pim", "I've cracked it. Nearly. The last housekeeper! They signed everything C., so I got everybody in town that starts with C, and I made them stand in a line."], ["You", "That's two people and a goose."], ["Pim", "One of them isn't people."], ["Pim", "One of them's asleep, and one of them bit me. You question them. You're trained."]])


func _suspect(id: String) -> void:
	match id:
		"sus0": await g.talk(["It's a vacuum cleaner. She's as tall as you are, and there's a brass plate on her. CONSTANCE.", ["You", "This is Constance?"], ["Pim", "She ate a wedding veil. Maureen was in it."], "So that's why nobody discusses her.", ["Pim", "She was here in June, though. And she's got a motive. She's got attachments."], ["You", "Can she write?"], ["Pim", "I gave her a pencil. We don't have it anymore."]])
		"sus1": await g.talk([["You", "The goose doesn't begin with C."], ["Pim", "We don't know that. It won't give its name. It might be a Carol."], "There's a pencil in its beak. It's your pencil. You hadn't noticed it go.", "There's a pair of shoes by Cal's chair. You try one against its foot. It's about right, for width.", "The goose says nothing. It's very good at it.", ["Pim", "It's not got an alibi, either. It's just got a look."]])
		_: await g.talk(["Cal's asleep in his chair. He's got gray socks on. He doesn't have any shoes on.", "There's a pair of shoes right next to him. They're size nine. They weren't there yesterday.", ["Pim", "They came by themselves. I saw them at the crossing. They looked both ways."], ["Cal", "...zzz... five more minutes... zzz..."], ["You", "Pim."], ["Pim", "I know! That's what I thought! But he can't be staff. He's a guest. He's on the bill. Maureen's been charging him every night since June."]])


func _accuse(_id: String) -> void:
	var i := await g.ask("Pim", "Well? I go to press in ten minutes. Who was the last housekeeper?", ["Constance", "The goose", "Cal"])
	G.flags["accused"] = i + 1
	await g.talk([[["Pim", "I knew it. It's always the one who's been in the closet."], "Constance doesn't say anything. She never has. Her little lights go on.", ["Pim", "...Walk away slowly. Don't trip on the cord."]], [["Pim", "I knew it. Look at its eyes."], "The goose looks at you both. It puts the pencil down, very carefully, on your foot.", ["Pim", "Is that a confession?"], "It bites Pim.", ["Pim", "...That's a no comment."]],
		[["Pim", "Then... no. If it was him, Maureen's been charging her own housekeeper eleven dollars a night. To sleep on the job."], "You both look at the lobby. You can hear her in there, singing half a duet.", ["Pim", "I'm not telling her."], ["You", "Well, I'm not telling her."], ["Cal", "...zzz... 's all right... zzz... in a minute..."], ["Pim", "We'll wait till she's had her night in. She's put herself last on the list."]]][i])
	for id: String in ["sus0", "sus1"]: s.town.p.remove(id)


func _hall11(_id: String) -> void:
	await g.talk([["You", "How's the foot?"], ["Room 11", "...oh, much better. thank you. was that everybody?"], ["You", "Everybody. Mavis did it in her slippers."], ["Room 11", "...i felt that one. that was a nice one..."]] + ([] if not G.flags.has("toe") else [[["Room 11", "...and somebody put a napkin on my toe. and a cardigan. i've still got the cardigan. it's ever so small..."], ["You", "She says to keep it."]], [["Room 11", "...is it for keeps? the sock?..."], ["You", "It's yours. It always was. Doris has got the other one."], ["Room 11", "...i wondered where those went..."]], [["Room 11", "...and somebody was holding it. my toe..."], ["You", "That was me. Well. It was me first."], ["Room 11", "...nobody's ever done that..."]]][int(G.flags.toe) - 1]) + [ ["Room 11", "...i've been thinking. if my foot's woken up..."], ["You", "Yes."],
		["Room 11", "...then the rest of me'll be along."], "Neither of you says anything. You hadn't wanted to be the one to say it.", ["Room 11", "...it's nearly eleven, isn't it?"], ["You", "It's nearly eleven."]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk([["Room 11", "...i don't want to roll over on anybody..."], ["You", "We'll think of something. That's what housekeeping's for."], ["Room 11", "...all right..."], ["Room 11", "...they'll be hungry, too, when they get here. they never stop for lunch..."]])
	await s.days._wake()


# ---------------------------------------------------------------- day twelve

func _twelve(_id: String) -> void:
	await g.talk([["You", "It's waking up."], ["Maureen", "I know, love. My house moved eighteen inches. I've got a new view. It's nicer."], ["You", "It's worried it'll roll over on us."], ["Maureen", "Is it?"], s.town.company.sit.bind("Maureen", Vector3(51.5, 0, 6.9), 0.0, false), "She sits down, on the end of your bed. She doesn't do it because she's frightened. She does it the way you do when somebody's given you something.",
		["Maureen", "All those years, I lay there thinking, what if it hurts us. And it's lying there thinking the same."], ["Maureen", "...I don't know what we do. I don't. But I know that you don't do it on an empty stomach."], ["Maureen", "Mae's in 6. Bev's in 7. The diner's got a sign up. It says \"HELP YOURSELF\". It's chaos. Somebody's made a trifle."]])


## Mae's asleep and Bev's asleep, and there are eleven people in there with a whisk.
func _helping(_id: String) -> void:
	await g.talk([["Leon", "Thank goodness. Are you staff? I only came in for toast."], ["You", "What's that?"], ["Leon", "It's a trifle. I don't know how it happened. I turned around, and I'd made it."], "Somebody's frying a bagel. Somebody's washing a plate, and then drying it, and then washing it. Burt's standing in line. He's the only one in it.",
		["You", "Right. Sit down. All of you."]])
	sit_down()
	await g.talk(["They sit down. You've never seen anybody look so relieved. You find an apron. It says BEV, and it goes around you twice."])
	var fed := int(await g.play(Works.Rush.new({})))
	await g.talk(["It goes quiet, bit by bit, the way it does when everybody's got their mouth full.", ["Leon", ("You did %s. With your hands." % (["TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN"][fed - 2] if fed <= 10 else "about a hundred")) if fed > 1 else "Well, nobody starved. There's always the trifle."], "You've got egg up one sleeve. You look at the end stool, the one that nobody's ever seen anyone sit on.", ["You", "They do this every day?"], ["Leon", "Three times."]])
	var from := g.you.position
	g.you.position = Vector3(60.0, 0, 29.6)
	g.you.turn(PI, true)
	g.you.pose = "sit"
	await g.wait(0.8 if g.robot == null else 0.0)
	await g.talk(["You sit on it. It's only for a second.", "There's a dent in it. So somebody does sit here. They do it when there's nobody looking.", "There's an order pinned up under the edge of the counter, where you'd only see it from the stool. It's in Bev's writing.",
		"\"TOAST, ONE. FOR ME. WHEN IT'S QUIET.\"", "It's got a date on it. It's from March."])
	g.you.pose = "stand"
	g.you.position = from


func sit_down() -> void:
	for q: Array in [["Leon", 62.8, 32.6, 0, "sit"], ["Dotty", 59.4, 32.6, 0, "sit"], ["Burt", 59.4, 34.2, 180, "sit"], ["Flo", 62.8, 34.2, 180, "sit"], ["Imani", 66.2, 32.6, 0, "sit"]]: s.town._stand(q[0], q.slice(1))


func _mae(_id: String) -> void:
	await g.talk([["Mae", "I called my mom."], ["You", "What did she say?"], ["Mae", "She said, \"Who's this?\" I said, it's Mae. She said, \"It can't be. Mae doesn't call. Mae sends soup.\""], ["Mae", "We were on for an hour. I did most of it."], "That's four sentences in a row. She looks as surprised as you do.",
		"She holds out a ladle. There's a snow globe in it.", ["Mae", "Careful. It's hot."], "There's somebody in there, waving. It might be a leek."])
	g.give("globe_garden")
	g.tip(6.0)
	await g.talk([["Mae", "I've written it down. The recipe. It's on the wall, by the stove. It just says, \"LOOK WHO IT IS\"."]])


func _bev(_id: String) -> void:
	await g.talk([["Bev", "I had breakfast, hon."], ["You", "I know. I was there."], ["Bev", "I had it sitting down. It's a whole different meal!"], ["Bev", "I've been telling people for twenty-six years, \"enjoy your breakfast\". I had no idea what I was saying."], ["Bev", "Here. That's yours, it's still warm, and don't you dare tip me. I'm going in there, and I'm going to sit at my own counter, and wait to be asked."]])
	g.give("globe_orbit")
	g.tip(9.99)
	await _toast()
	await g.talk(["She does. It takes four minutes. It's Pim, up on a milk crate, with a pad.", ["Pim", "WHAT'LL IT BE, HON?"], ["Bev", "Toast. Just the one, hon. I've had it on order since March."], "There's a clank from the stove. Mae's put the ladle down.", ["Mae", "You eat?"], ["Bev", "I ate. Sitting. You?"], ["Mae", "...Two bowls."], "They look at each other as if they've both been caught."])


## Inside, with Bev on the wrong side of her own counter.
func _toast() -> void:
	await g.ui.fade(1.0, 0.35)
	g.put_you(Vector3(66.0, 0, 31.6), 225.0)
	s.town.stand("Bev", [63.0, 29.6, 180, "sit"])
	s.town.stand("Pim", [63.0, 27.2, 0, "hold"])
	s.town.stand("Mae", [61.2, 27.0, 30])
	s.town.add("crate", 63.0, 27.2, 0, {}, {"id": "co_seat", "name": "A milk crate", "free": true, "s": 0.5})
	s.town.p.things["co_seat"].use = false
	s.town.p.folk["Pim"].position = Vector3(63.0, 0.4, 27.2)
	g.place.look_round(g.you.position)
	await g.ui.fade(0.0, 0.35)


func _list9(_id: String) -> void:
	await g.talk(["You have to get up on the desk, to see it. It's down in the corner of the ceiling. The letters are only as big as a door.", "\"9. SOMETHING TO EAT, IF IT'S NO TROUBLE. ONLY IF YOU'RE MAKING SOMETHING ANYWAY.\"", ["Otis", "A hundred years of warm milk down the drains, and nobody ever thought to send it up a plate. And it's \"only if you're making something anyway\"."],
		["You", "Mae's got a pie."], ["Otis", "How big's the..."], "You both look out of the window, at the clinic. There's a crust, against the glass. It's all of the glass."])


func _askpie(_id: String) -> void:
	await g.talk([["You", "Is it ready?"], ["Mae", "It was ready Tuesday. I've been waiting to be asked."], ["You", "What's in it?"], ["Mae", "An onion. You start with an onion."], ["Mae", "And then I went and stood on the edge, and I had a look at who it was."], ["Mae", "It's barley. It's got a lot of pepper. And I left a bit of it plain."],
		"Walt's taken the front off the clinic. It took him ten minutes. It's on wheels. The pie, not the clinic.", ["Mae", "It goes in the pool. That's where it takes its water. You push. I'll walk next to it."]])


func _wheel() -> void:
	if is_instance_valid(_pie): return
	_pie = s.town.add("d_bigpie", PIE_FROM.x, PIE_FROM.z, 90, {}, {})
	_pie.set_meta("always", true)
	_line_up = Parade.behind(g, _pie, Vector3(77.4, 0, 38.8))


func _pushing(dt: float) -> bool:
	if not is_instance_valid(_pie): return false
	var was := _pie.position
	var done := s.herd(_pie, PIE_HOME, dt, 5.0, 1.6, 4.0, 0.9)
	var moved := _pie.position - was
	if moved.length() > 0.005:
		_pie.rotation.y = lerp_angle(_pie.rotation.y, atan2(moved.x, moved.z), dt * 3.0)
		if randf() < dt * 1.5: Sound.play("squeak", -18.0, 0.6)
		if randf() < dt * 0.09: g.bark(Fresh.of(["It smells so good that a door's opened by itself.", "\"Is that the pie?\" \"That's the pie.\"", "The goose is walking in front of it. It's cleared the road."]), _pie, 3.0)
	return done


func _served(_id: String) -> void:
	if is_instance_valid(_line_up): _line_up.gather()
	g.cam(POOL + Vector3(1.5, 0, 0.5), 19.0)
	var slow := 1.0 if g.robot == null else 0.01
	await g.talk([["Mae", "Mind your fingers. Mind its fingers."]])
	if is_instance_valid(_pie):
		_pie.position = IN_POOL + Vector3(0.4, 1.4, 3.2)
		_pie.scale = Vector3.ONE * 0.85
		var t := g.create_tween()
		t.tween_property(_pie, "position", IN_POOL + Vector3(0, -0.75, 0), 1.6 * slow).set_trans(Tween.TRANS_SINE)
		t.parallel().tween_property(_pie, "rotation:y", _pie.rotation.y + TAU, 9.0 * slow)
		await g.wait(1.4 * slow)
	Sound.play("splash", -8.0, 0.8)
	await g.talk(["It goes in very gently, with a noise like a duck sitting down. It floats around once, steaming. The pool goes gold."])
	if is_instance_valid(_pie):
		var t := g.create_tween()
		t.tween_property(_pie, "position:y", -5.5, 0.35 * slow).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		t.tween_callback(_pie.queue_free)
	_pie = null
	Sound.play("splash", 0.0, 0.5)
	await g.wait(0.7 * slow)
	await g.talk(["And then it isn't there."])
	await g.wait(1.0)
	Sound.play("munch", 4.0, 0.4)
	g.stage.shake = 0.6
	await g.talk(["Nobody says anything. Everybody's looking at the water.", "The mesas lift up. They hold it. They come all the way down, like somebody's shoulders."])
	var dish: Node3D = s.town.add("hw_dish", IN_POOL.x, IN_POOL.z, 45, {}, {"free": true, "s": 0.85})
	dish.set_meta("always", true)
	dish.position.y = -4.0
	g.create_tween().tween_property(dish, "position:y", -0.45, 1.8 * slow).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sound.play("splash", -6.0, 0.9)
	await g.talk(["Then the dish comes back up. Somebody's washed it. There's a daisy in it, the size of a cartwheel.", ["Mae", "...It had the plain bit first."], ["Mae", "...I'd better start another one. There's two of them."]])
	g.cam_back()
	dish.queue_free()
	if is_instance_valid(_line_up): _line_up.queue_free()
	_line_up = null


func _hall12(_id: String) -> void:
	await g.talk([["Room 11", "...that was lovely. that was the nicest thing. was it barley?"], ["You", "It was barley."], ["Room 11", "...i did leave some. i put it by, for when they..."], "It stops.", ["Room 11", "...listen..."]])
	Sound.music("")
	await g.talk(["You listen. You can hear the carpet.", ["Room 11", "...no. Listen..."], "It hums. It's the first bit, the bit that everybody knows. Hm hm hmmm, hm. It stops, where it always does. It leaves the gap.", "You've got your back against the door. You've got your hand flat on the floor. So you feel it before you hear it.", "It comes in through your shoes. It's a long, long way off. It's got wind in it, and Nebraska. It's a bit out of breath.",
		"It's the next line."])
	Sound.play("whale", 0.0, 0.5)
	g.stage.shake = 0.5
	await g.wait(2.4)
	await g.talk([["Room 11", "..."], ["Room 11", "...they've still got that voice..."], "Something wet comes under the door. It isn't much. It's about a bathtub. You fetch it a towel.", ["Room 11", "...i'm all right. i'm all right. i'm just going to lie here, and listen to them coming..."], "Hm hm hmmm, hm.", "Hm hm hmmm."])
	await g.ui.fade(1.0, 1.4)
	await g.ui.title("Checkout", "Is at Eleven", 0.05 if g.robot else 3.0, Art.pic("view-corridor"))
	await g.ui.title("Two to go, on the list", "Meanwhile, there are beds", 0.05 if g.robot else 3.6)
	G.flags["twelve"] = true
	G.day = 13
	G.hour = 9.0
	await g.go("town", "bed", 20.0)


# ---------------------------------------------------------------- the paper, and what they all say

func news() -> Array:
	return {10: ["THE YAWNER. Hushed edition.", "TOWN GOES TO BED. First time since records began. (The records were kept by somebody who was up.)", "KANSAS WATER TOWER KNOCKED OVER, STOOD BACK UP. Note on it says SORRY.", "PILLOW ON LOAN \"SETTLING IN\".", "Situations vacant: somebody to listen all night. No longer required."],
		11: ["THE YAWNER. All the ones.", "FINGER HELPS WITH LAUNDRY. \"Lovely nail,\" say onlookers.", "COULD YOU HOLD UP A TOWN? Take our quiz.", "Weather: tingling, from the left."],
		12: ["THE YAWNER. Eighteen inches to the west.", "MAIN STREET WIGGLES. Nobody spills."] + ([] if not G.flags.has("accused") else [["WAS IT CONSTANCE? \"No,\" says Maureen, from behind a door.", "GOOSE HELD. GOOSE RELEASED. GOOSE HOLDS GRUDGE.", "HOUSEKEEPER FOUND. (Editor has been advised not to say where.)"][int(G.flags.accused) - 1]]) + ["DINER UNSTAFFED. Man makes own trifle, wins prize, gives it to himself.", "Letters: \"Sir, when's lunch?\" We've had eleven of these. One's nine feet tall."]}[G.day]


const TALK := {
	"Maureen": {10: ["I had a dream, love. Me. I was a lawn chair. It was marvelous."], 11: ["I looked at the calendar, and I thought, oh, get on with it."], 12: ["I've measured. It's eighteen and a half. I've had to move the path."]},
	"Otis": {10: ["I'm the night clerk, and there's nobody up. I put my feet on the desk. Nothing happened. I put them on it again."], 11: ["It rang the bell for me last night. Just the once. I said, \"Front desk.\" It said, \"...just checking.\""], 12: ["I read it the menu. All of it. It wanted to know what a \"side\" was."]},
	"Nell": {10: ["No calls. Not one. I called the time lady, to see if it was all right."], 11: ["Everybody's booked in for a night. The whole street. I've put us down as \"the locals\"."], 12: ["That long-distance line's ringing on the hour. I pick up, and it's boots."]},
	"Walt": {10: ["I don't know what time it is. Ask me. Go on. I don't know."], 11: ["Pressure's up in the hot faucet. It's got a pulse. Seventy-two. That's a healthy faucet."], 12: ["I've put everything on wheels. Just in case. The clinic, the diner. The mailbox."]},
	"Mae": {10: ["Two more in the oven. Small ones. You could only get a cow in."], 11: ["It'll need feeding, a thing that size. When did it last... oh, love."], 12: ["I start with an onion. I tell people now. I told the milkman."]},
	"Bev": {10: ["Doris slept in, hon. I brought her coffee. She thought I was the dream."], 11: ["All the forks are pointing the same way this morning. East."], 12: ["I've had a chair put behind the counter, hon. I haven't used it. I just like knowing it's there."]},
	"Kit": {10: ["I'm knitting. I don't knit. I woke up, and I was ALREADY DOING IT."], 11: ["I've got a new card. \"WISH YOU WERE HERE. OH! YOU ARE.\""], 12: ["The whole shop did a hop last night. The trout's awake."]},
	"Gil": {10: ["They're all in there dreaming, for nothing. ...What's it like?"], 11: ["Go on, take a jar. It's only air. I got it for free."], 12: ["I gave away eleven things today. I feel sick. I'm going to do it again tomorrow."]},
	"Dr. Lindqvist": {10: ["Everybody is asleep, and I am awake, with a clipboard. This has been the whole of my career."], 11: ["It has a foot. I have waited my whole career to write \"it has a foot\"."], 12: ["The second needle is not pointing at Nebraska. It is pointing at Kansas. Then I had a cookie, and it was pointing at less of Kansas."]},
	"Lou": {10: ["There's a mesa on the skyline that isn't on the map. I've put it on the map. It's moved."], 11: ["I've walked over that foot every day for twenty years. I never once said excuse me."], 12: ["You'll want to look east, about sundown. There's a hill. It's got a hat on."]},
	"Doris": {10: ["Both feet warm. Both."], 11: ["That tent came up like a cloud. It ironed it with its thumb.", [["Doris", "Your cart always stops in the same place. By the chair outside 10. I've watched it. You let go, and it rolls over there, and it waits."], ["You", "It's got a bad wheel."], ["Doris", "A bad wheel goes around in circles, dear. That one goes there."]]], 12: ["I've started on a second pillowcase. I'm using the sky. No, I'm not. I'm using a parachute."]},
	"Pim": {10: ["Everybody's asleep. I could write anything. I wrote \"BUTT\". I took it out again."], 11: ["It's the eleventh. Of the elevens. I've got eleven pencils. I'm ready."], 12: ["ORDER UP! I'm a waiter now. I'm also press. I ask people how it was, and then I print it."]},
	"Mavis": {10: ["It's ever so quiet. I can hear the moon, dear. It's a bit flat."], 11: ["I did a stamp in the bath. The bath did one back."], 12: ["It was my slippers that did it. I'm not one to boast. I've told everybody."]},
	"Leon": {10: ["There's a sign on the pool: LAUNDRY. I've been swimming around a finger."], 11: ["Its nail's got a little white moon in it. I did six laps of the moon."], 12: ["The water's gone all savory. I'm not complaining. I've had thirds."]},
	"Flo": {10: ["I had a day off. On purpose. Then I didn't know what to do, so I had another one."], 11: ["I've been walking on a foot. I've been walking up a foot for eleven days. It's all the same foot!"], 12: ["I danced on it. I've got a blister. I've named it."]},
	"Aldo": {10: ["She's here! She got off the bus, and Brian rained on her, and she said, \"Oh, he's LOVELY.\""], 11: ["We went and looked at the edge. She held my hand. It didn't even sting."], 12: ["Brian's gone very still. He says there's something coming with its own weather."]},
	"June": {10: ["The silence was well judged. Eleven."], 11: ["Group stamping. Raw. Untrained. I was in the second row. I'm told I was magnificent."], 12: ["The trifle had a sense of humor. It fell off. Eleven."]},
	"Cal": {10: ["...zzz... good chair... zzz..."], 11: ["...zzz... left a bit... left foot... zzz..."], 12: ["...zzz... save me some pie... save them some, too... zzz..."]},
	"Reggie": {10: ["I'm in my bathrobe. Outdoors. One feels like a duke."], 11: ["I led off with the right. I was alone in that. It was the left that wanted it. One apologized."], 12: ["I've written a toast for the pie. It's four pages. It ate the pie."]},
	"Vera": {10: ["Everybody asleep but one. That's how you know it's nearly the last chapter."], 11: ["Chapter eleven. I'd been putting it off."], 12: ["She's got to the top of the hill. The one who's walking. She can see the light. I've had to put my pen down for a bit."]},
	"Dotty": {10: ["They're all asleep, dear, and I'm up! I've had to be quiet for everybody!"], 11: ["The sheep's asleep on my foot. So I knew just how it felt."], 12: ["There's a lovely smell of onions, dear, and I'm awake for it! Isn't it wonderful?"]},
	"Imani": {10: ["The finger went pink. She said \"aren't you good\" and it went pink. I had to lie down."], 11: ["It's ticklish. I felt it. When Mavis did the little ones. It's so ticklish."], 12: ["Something wiggled its toes, and I was on it. I'm going to be telling people that till I'm ninety."]},
	"Sol": {10: ["She's in there. Under that arm. I can hear her purring. It's coming up through the ice machine."], 11: ["I've stopped taking pictures. I do a drawing. It takes longer. That's what's good about it."], 12: ["There's a flock gone over. All white. All going west to east. They've gone to meet somebody."]},
	"Burt": {10: ["I'd like to report that I have nothing to report. I've filled that in, too. It's a lovely form."], 11: ["Somebody stepped on my toe. I said, \"No, no, my fault.\" I heard myself say it."], 12: ["Two bowls. I had two bowls. And then I called my dad, and told him about the bowls."]}}
