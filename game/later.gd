class_name Later
extends RefCounted
## Days seven to nine: four, five and six on the list, and somebody a long way off gets nearer.

var g: Game
var s: Story
var _pill: Node3D
var _trail: Array = []


func steps() -> Array:
	var d := s.days
	var out: Array = [
		{"id": "seven", "day": 7, "hour": 7.5, "spot": "bed", "goal": "See what Maureen's got for you", "at": "@Maureen", "start": d._morning.bind("Day seven", "Read all about it"), "do": _seven},
		{"id": "room2b", "goal": "Clean Room 2", "sub": "Vera's in it. Something keeps turning over.", "at": "door2", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("library", "The Library Cliffs")}]
	out += d._dream("library")
	out += [
		{"id": "vera", "goal": "See how Vera is", "at": "@Vera", "cart": true, "day": 7, "hour": 11.0, "do": _vera},
		{"id": "room1", "goal": "Clean Room 1", "sub": "Mavis says she doesn't need one. She's never said why.", "at": "door1", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("choir", "The Mountain Choir")}]
	out += d._dream("choir")
	out += [
		{"id": "mavis", "goal": "See how Mavis is", "at": "@Mavis", "cart": true, "day": 7, "hour": 11.0, "do": _mavis},
		{"id": "lunch", "goal": "Help Bev", "sub": "Everybody's ordered at once, and nobody's said what.", "at": "@Bev", "hour": 13.0, "do": _lunch},
		{"id": "plates", "goal": "Take the lunches round", "sub": "Bev's written down what they look like. The lunches, not the people.", "at": ["@June", "@Burt", "@Sol", "@Imani"], "verb": "Lunch", "do": _plate},
		{"id": "four", "goal": "Go and see Otis", "sub": "There's a new bit of list. He's standing on a chair to read it.", "at": "@Otis", "hour": 20.0, "do": _list4},
		{"id": "song", "goal": "Get everybody singing", "sub": "Button eleven. Bev knows it. Everybody does.", "at": "@Bev", "hour": 21.0, "do": _song},
		{"id": "sleep7", "goal": "Go to bed", "sub": "You're still humming.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall7", "place": "hall", "goal": "Hum it to Room 11", "at": "door11", "verb": "Hum it", "do": _hall7},
		# ------------------------------------------------ day eight
		{"id": "eight", "goal": "Tell Maureen", "at": "@Maureen", "day": 8, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day eight", "The one that goes hmm hmm"), "do": _eight},
		{"id": "room3b", "goal": "Clean Room 3", "sub": "There's a towel over the phone. There's a note. It's whispering.", "at": "door3", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("quarry", "The Quiet Quarry")}]
	out += d._dream("quarry")
	out += [
		{"id": "sol2", "goal": "See how Sol is", "at": "@Sol", "cart": true, "day": 8, "hour": 11.0, "do": _sol},
		{"id": "room12b", "goal": "Clean Room 12", "sub": "It goes \"shhhk\" when you get near it.", "at": "door12", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("weather", "The Weather Market")}]
	out += d._dream("weather")
	out += [
		{"id": "aldo", "goal": "See how Aldo is", "at": "@Aldo", "cart": true, "day": 8, "hour": 11.0, "do": _aldo},
		{"id": "needle", "goal": "Help Dr. Lindqvist", "sub": "She's got a machine for listening to Nebraska.", "at": "@Dr. Lindqvist", "hour": 14.0, "do": _needle},
		{"id": "ears", "goal": "Listen at the three boxes", "sub": "Put your ear on. Count.", "start": _boxes, "at": ["ear0", "ear1", "ear2"], "verb": "Listen", "do": _ear},
		{"id": "list5", "goal": "Go and see Otis", "sub": "Number five. He's got it by the window.", "at": "@Otis", "hour": 20.5, "do": _list5},
		{"id": "light", "goal": "Leave a light on", "sub": "At the edge, where it'll be seen.", "at": "look", "verb": "Hang it up", "do": _light},
		{"id": "sleep8", "goal": "Go to bed", "sub": "You can see it from your window.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall8", "place": "hall", "goal": "Tell Room 11 it's on", "at": "door11", "verb": "Tell it", "do": _hall8},
		# ------------------------------------------------ day nine
		{"id": "nine", "goal": "See what Maureen's got for you", "at": "@Maureen", "day": 9, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day nine", "Somebody left a light on"), "do": _nine},
		{"id": "room5c", "goal": "Clean Room 5", "sub": "It isn't let. Somebody's shouting \"FORE\" in it.", "at": "door5", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("golf", "Mountain Golf")}]
	out += d._dream("golf")
	out += [
		{"id": "lou", "goal": "Find Lou", "at": "@Lou", "cart": true, "day": 9, "hour": 11.0, "do": _lou},
		{"id": "room9c", "goal": "Clean Room 9", "sub": "Reggie's asked for quiet. There are bells in there.", "at": "door9", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("cake", "Cake City")}]
	out += d._dream("cake")
	out += [
		{"id": "reggie", "goal": "See how Reggie is", "at": "@Reggie", "cart": true, "day": 9, "hour": 11.0, "do": _reggie},
		{"id": "list6", "goal": "Go and see Otis", "sub": "Number six. He says it's the hardest one yet.", "at": "@Otis", "hour": 20.0, "do": _list6},
		{"id": "askher", "goal": "Ask the World's Largest Pillow", "sub": "Nicely.", "at": "bigpillow", "verb": "Ask her", "do": _ask_her},
		{"id": "lead", "goal": "Lead her to the lobby", "sub": "She'll follow you. Don't get too far ahead: she's got short corners.", "start": _come, "live": _lead, "bot": func() -> Vector3: return LOBBY if not _pill or _pill.position.distance_to(g.you.position) < 9.0 else g.you.position, "arrow": func() -> Vector3: return LOBBY + Vector3(0, 2.4, 0), "do": _there},
		{"id": "sleep9", "goal": "Go to bed", "sub": "She's taken your side.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall9", "place": "hall", "goal": "Take her to Room 11", "at": "door11", "verb": "Knock", "do": _hall9}]
	return out


const LOBBY := Vector3(54.5, 0, 17.6)


func guests(here: Dictionary) -> void:
	var st: String = G.step_id
	if st in ["seven", "room2b"]: here.Vera = []
	if st in ["seven", "room2b", "vera", "room1"]: here.Mavis = []
	if st in ["eight", "room3b"]: here.Sol = []
	if st in ["eight", "room3b", "sol2", "room12b"]: here.Aldo = []
	if st in ["nine", "room5c"]: here.Lou = []
	if st in ["nine", "room5c", "lou", "room9c"]: here.Reggie = []
	match st:
		"vera": here.Vera = [21.4, 15.8, 30]
		"mavis": here.Mavis = [15.4, 28.6, 60]
		"sol2": here.Sol = [17.6, 19.6, 60]
		"aldo": here.Aldo = [45.0, 15.8, 30]
		"lou": here.Lou = [27.0, 16.0, 30]
		"reggie": here.Reggie = [35.0, 16.0, 30]


func tick(_dt: float) -> void:
	if g.place and g.place.things.has("bigpillow") and G.step_id in ["lead", "sleep9"]:
		var n: Node3D = g.place.things["bigpillow"].node
		if n.visible: n.visible = false


# ---------------------------------------------------------------- day seven

func _seven(_id: String) -> void:
	await g.talk([["Maureen", "It LAUGHED. Did you hear? Half past eleven, all the lights went to and fro. My cardigan's come down off its hook."], ["You", "I read it the paper."], ["Maureen", "All of it?"], ["You", "It liked the goose."],
		["Maureen", "Four generations we've tiptoed round that thing. My great-grandmother wrote it in the register. \"DO NOT DISTURB\", three times, underlined. And nobody ever thought to ask it if it wanted ANYTHING."], ["Maureen", "...Well. Beds. Vera's not been down for her supper, and there's paper blowing about under Room 2. And then I want somebody to look in on Mavis. She's flat. No, not ill. She's FLAT. B flat."]])


func _vera(_id: String) -> void:
	await g.talk([["Vera", "I've FINISHED it! It's nine pages!"], ["You", "It was four hundred."], ["Vera", "It was mostly weather. It turns out it's just somebody walking home, and somebody who's left a light on. That's the whole BOOK!"], ["Vera", "I've been using this to hold it down. I don't think I need to. You have it. It rustles."]])
	g.give("globe_library")
	g.tip(9.0)
	await g.talk([["Vera", "The funny thing is, I don't remember making her up. The one who's walking. I think I just heard her go by."]])


func _mavis(_id: String) -> void:
	await g.talk([["Mavis", "I've got my ears in! I put them in specially! I can hear EVERYTHING!"], ["You", "What's it like?"], ["Mavis", "There's a FRIDGE, dear. It's been humming all this time, and it's lovely, and nobody TOLD me."], ["Mavis", "I thought it was ALL the fridge, but some of it was this, in with the tea. It's flat, dear. I haven't said."]])
	g.give("globe_choir")
	g.tip(7.77)
	await g.talk([["Mavis", "That one on the bottom, though. The low one. He knew all the words. I don't think there's anybody left alive that knows all the words."]])


const PLATES := {"@June": ["Something you'd have to give a mark to. It's soup, with a rosette on it.", ["June", "The temperature is correct. The spoon is a spoon."], ["June", "Eleven. I can't seem to stop."]], "@Burt": ["A sandwich, with a complaints form in it instead of ham.", ["Burt", "It's exactly what I ordered. I don't know what to DO about that."], "He fills in the form. He puts \"nice\"."],
	"@Sol": ["Something quiet. It's a boiled egg, in a cozy.", ["Sol", "(whispering) Is it a wild one?"], ["You", "(whispering) Free range."], ["Sol", "(whispering) Oh, WELL done."]], "@Imani": ["A jelly. A small one. It's been told not to.", ["Imani", "Don't. Don't you DARE."], "The jelly goes \"...\"", ["Imani", "HA! It's got TIMING!"]]}


func _lunch(_id: String) -> void:
	await g.talk([["Bev", "Hon. HON. I've got four plates, and one pair of hands, and I've written the orders down by what they'd LIKE instead of what they're CALLED."], ["You", "Who gets what?"], ["Bev", "You've cleaned their heads out, sweetheart. You tell me."]])


func _plate(id: String) -> void:
	await g.talk(PLATES[id])
	Sound.play("munch")
	g.tip(1.11)


func _list4(_id: String) -> void:
	await g.talk([["Otis", "It's checked off three. It's put a little star by the goose."], "\"4. THERE WAS A SONG. SOMEBODY USED TO SING IT. I CAN ONLY GET THE FIRST BIT.\"", "Under that it's drawn some music. It's drawn it on the wallpaper. The notes are the size of dinner plates.", ["Otis", "Hm hm hmmm, hm... I KNOW that. Why do I know that? I'm from PHOENIX."], ["You", "It's button eleven."], ["Otis", "It's ALL button eleven."]])


func _song(_id: String) -> void:
	await g.talk([["Bev", "That old thing? My mother sang it. HER mother sang it. It's what you hum when you're wiping down."], ["Bev", "I never knew it had words. I never knew it had an END. It just goes round."], "She puts down the cloth. She hums it. Mae comes in on the second line, through the hatch.", "Then there's Kit in the shop doorway, and Walt, on a ladder, and Mavis, with her ears in.", ["Mavis", "You do the stick, dear. You're ever so good."]])
	Sound.music("")
	await g.play(Small.Choir.new({"head": "Button eleven", "who": ["Mae", "Bev", "Walt", "Mavis"], "rounds": [3, 4, 5, 6], "grow": true}))
	Sound.play("whale", -6.0, 0.6)
	g.stage.shake = 0.4
	await g.talk(["All down the street, people have come out on their steps. The goose is doing it. The ICE MACHINE'S doing it.", "And at the end, where it always just goes round again, something under the road goes on. It does the next line. It does the END.", "Nobody says anything for a bit.", ["Bev", "...So THAT'S how it finishes."]])


func _hall7(_id: String) -> void:
	await g.talk(["You hum it. You're not much of a hummer. You've only got the cart to go by.", ["Room 11", "...yes. that's it. that's the one..."], ["Room 11", "...they used to sing it when we were walking. they've got a lovely voice. you can feel it in your shoes..."], ["You", "Who's \"they\"?"]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk([["Room 11", "...we'd been up a very long time. you wouldn't believe how long. there wasn't anywhere to lie down, when we started. there wasn't anything to lie down ON..."], ["Room 11", "...and i said, oh, look. what a comfy little place..."], "It's quiet. Then it hums the first bit again, very low, and stops, the way you do when you're leaving a gap for somebody.", "Nobody fills it in.", "Not yet."])
	await s.days._wake()


# ---------------------------------------------------------------- day eight

func _eight(_id: String) -> void:
	await g.talk([["Maureen", "I woke up HUMMING. I've not hummed since the boiler went."], ["You", "There are two of them. There's another one."], ["Maureen", "Another WHAT?"], ["You", "Guest. They were together. It stopped for a lie down, and the other one went on ahead."], ["Maureen", "..."], ["Maureen", "In 1911."], ["You", "They said they'd be back at eleven."],
		["Maureen", "And it's been lying there all this time with its EAR out."], "She gets out the good cups. She looks at the big one, the one that's always been a planter. She gets down another one, from behind it, the same size.", ["Maureen", "There's always been two. I thought it was a SET."], ["Maureen", "Room 3. Go on. Before I start."]])


func _sol(_id: String) -> void:
	await g.talk([["Sol", "I SAW her."], ["You", "Have you got a photograph?"], ["Sol", "No!"], ["Sol", "No, I haven't got a single one! Isn't that WONDERFUL?"], ["Sol", "I got this, though. I put my hat down, and when I picked it up, there it was. Listen to it. No, you can't. That's how you know."]])
	g.give("globe_quarry")
	g.tip(12.0)
	await g.talk([["Sol", "I've been thinking about what he said, the fellow in the hard hat. \"She does that for one.\" There was a dip in the ground next to mine. An OLD one. You could have put this whole town in it."]])


func _aldo(_id: String) -> void:
	await g.talk([["Aldo", "Look UP! It's still HERE!"], "There's a cloud over him. It's about an armchair wide. It's come out of the dream with him, and it's trying to look as if it was always there.", ["Aldo", "I called my wife. I said, thank you for the umbrella. She said, what umbrella? I said, ALL of them."], ["Aldo", "She's getting the bus."]])
	g.give("globe_weather")
	g.tip(8.5)
	await g.talk([["Aldo", "It's made for one person, but it's budged up. Brian. It says there's a big one coming. Not weather. It says it just SHADES things, like weather."]])


func _needle(_id: String) -> void:
	await g.talk([["Dr. Lindqvist", "I have two needles. This one is our friend. In. Out. Eleven seconds. I could set my watch, and I have."], ["Dr. Lindqvist", "THIS one is pointing at Nebraska. For thirty years it is a straight line. I thought that it was broken. I put a plant on it."], ["You", "And now?"], ["Dr. Lindqvist", "The plant is falling off."],
		["Dr. Lindqvist", "I have put three boxes in the ground. I need an ear that has been in many dreams, and it has not got a doctorate, because a doctorate gets in the way."]])


func _boxes() -> void:
	var t := s.town
	for i in 3:
		if t.p.things.has("ear%d" % i): continue
		t.add("valve", [24.0, 47.0, 84.0][i], [33.0, 48.4, 26.0][i], 30, {}, {"id": "ear%d" % i, "name": "A listening box", "solid": true, "look": "DO NOT TOUCH, it says. DO LISTEN."})
		t.p.things["ear%d" % i].reach = 1.8


func _ear(id: String) -> void:
	Sound.play("thud", -10.0, 0.4)
	await g.talk({"ear0": ["You put your ear on it. It's warm.", "In. Out. That's the one you know.", "And behind that, so low that it's more of an idea: tup."], "ear1": ["In. Out.", "Tup.", "You count. You get to a hundred and eleven. Your knees go. You're about to get up.", "Tup."], "ear2": ["This one's nearest the edge. You can hear the wind in it.", "Tup.", "It isn't a heart. It isn't a drum. It's got a heel on it, and then a toe.", "It's somebody in absolutely no hurry at all."]}[id])
	if ["ear0", "ear1", "ear2"].filter(func(q: String) -> bool: return G.did("ears:" + q)).size() == 2:
		await g.talk([["You", "It's footsteps."], ["Dr. Lindqvist", "(from her window) How MANY feet?"], ["You", "Two!"], ["Dr. Lindqvist", "(from her window) How BIG?"], "You look at the mesas. You look at how far it is to Nebraska.", ["You", "...Comfortable shoes!"]])


func _list5(_id: String) -> void:
	await g.talk(["\"5. COULD SOMEBODY LEAVE A LIGHT ON.\"", ["Otis", "I went and switched on everything we've got. The sign, the ice machine. The toaster. It was very polite about it."], "Underneath, smaller: \"THAT'S LOVELY. ONLY IT'S NOT FOR ME.\"", ["You", "It's for the other one. So they can find the place."], ["Otis", "It'd have to be some light. You'd have to see it from NEBRASKA."],
		["The Cart", "(squeak.)"], "It's come in from the lot by itself. It's got something under its towels. It's been there all week, glowing. You'd got so used to it you'd stopped looking.", ["You", "The moon?"], ["The Cart", "(squeak, and it nudges you with it)"], ["Otis", "...Is that OURS?"]])


func _light(_id: String) -> void:
	g.cam(Vector3(90, 2, 30), 30.0)
	await g.talk(["It's only a small moon. It weighs about as much as a melon. It got left in a pocket, probably.", "You hang it on the end of the last fence post, where the road stops."])
	hang_moon()
	Sound.play("chime")
	Sound.play("whale", -12.0, 1.2)
	await g.talk(["It doesn't do anything, for a second. Then it sort of clears its throat.", "It goes right out across the Gap. It goes over the far mesas, and the ones past that. There are places out there that have never been lit up before, and they look quite shy about it.", ["Lou", "Well, look at that. You can see all the way to where the map stops."], "And a long way past where the map stops, for as long as it takes to be sure that you saw it, something lifts up one hand, and waves."])
	g.cam_back()


## The moon the cart had, on the last post.
func hang_moon() -> void:
	if s.town.p.things.has("ourmoon"): return
	s.town.add("d_littlemoon", 92.0, 38.0, 60, {}, {"y": 1.5, "s": 1.5, "id": "ourmoon", "name": "The moon", "look": "It's ours. It's only a small one. It's doing its best, and it's plenty.", "free": true})
	s.town.p.things["ourmoon"].at = Vector3(90.6, 0, 37.6)


func _hall8(_id: String) -> void:
	await g.talk([["You", "It's on. We've left it on."], ["Room 11", "...i can see it under the door..."], ["Room 11", "...they'll have stopped to look at something. they do that. they'll have seen a lake. they'll be standing there saying, oh, that wasn't here before..."], ["You", "Have you been worried?"], ["Room 11", "..."],
		["Room 11", "...i thought that they might have knocked. and i didn't hear..."], ["You", "We'd have heard. We'd ALL have heard."], ["Room 11", "...yes. i suppose you would..."], "It laughs. A picture falls off the wall, but slowly, and somebody catches it. You don't see who."])
	await s.days._wake()


# ---------------------------------------------------------------- day nine

func _nine(_id: String) -> void:
	await g.talk([["Maureen", "There's a moon on my fence."], ["You", "It's so they can find us."], ["Maureen", "I've had NINE telephone calls. There's a man in Kansas who wants to know if it does weddings."], ["Maureen", "Lou waved to it all night. She was that worn out I told her, take five. She took it. She's in Room 5, asleep in her hat, and she's not even PAID."],
		["Maureen", "You'd better do that one. And then Reggie. He's not come down, and there's rice coming out from under Room 9."]])


func _lou(_id: String) -> void:
	await g.talk([["Lou", "I slept in a BED. First time in a month. I keep looking for the pebbles."], ["You", "Do you remember any of it?"], ["Lou", "I remember my score, and I'm not telling you."], ["Lou", "I found this in my hat. The volcano's got a cold."]])
	g.give("globe_golf")
	g.tip(6.18)
	await g.talk([["Lou", "I've gone back through my granddad's notebook. He's got a page for every step. The last one he saw, he wrote next to it: \"Stopped to look at the lake. Nice of 'em.\""], ["Lou", "I'm taking that fence down. The one at the edge. You don't put a fence up when you've got people coming."]])
	G.hour = 11.5


func _reggie(_id: String) -> void:
	await g.talk([["Reggie", "One DANCED."], ["You", "How was it?"], ["Reggie", "One was led. By a profiterole. It was a revelation."], ["Reggie", "I have had eleven invitations on my mantelpiece for thirty years. All from people I was best man to. \"Do come and stay.\" I took it for manners."], ["Reggie", "I've written to all of them. I've said, how about Tuesday."]])
	g.give("globe_cake")
	g.tip(11.0)
	await g.talk([["Reggie", "It did strike me, up there. One stands next to somebody for years, looking straight ahead. All one had to do was turn round."], ["Reggie", "I expect that's what they're for. Mesas."]])


func _list6(_id: String) -> void:
	await g.talk(["\"6. I HAD SOMETHING TO HOLD ON TO. I DON'T KNOW WHERE IT WENT. IT DOESN'T MATTER.\"", "It's crossed out \"IT DOESN'T MATTER\". Then it's written it in again.", ["Otis", "I looked in the lost and found. I've got a glove. I've got a trombone. What does something THAT size hold on to?"], ["You", "Something soft."], ["Otis", "How soft?"], ["You", "...World's Largest?"]])


func _ask_her(_id: String) -> void:
	await g.talk([["Gil", "Oh no. No no no. She's MINE. I've got a PLAQUE. I've got a plaque that says LIVE."], ["You", "It hasn't got anything to hold, Gil."], ["Gil", "..."], ["Gil", "Not anything?"], ["You", "Not since 1911."], "Gil looks at the pillow. The pillow looks at Gil. He gives her a pat, on her good corner.",
		["Gil", "She likes thistles. She likes the cold side. If it squashes her, I want it in WRITING."], ["Gil", "...Go on, girl. Go on. It's not forever. It's just for the night."], "She gets down off the plinth. She does it backwards, like somebody getting out of a pool."])
	G.done("gil_lent_her")


func _come() -> void:
	if is_instance_valid(_pill): return
	_pill = s.town.add("d_hugepillow", 41.0, 42.0, 30, {"tilt": 0.0, "roll": 0.0}, {"s": 0.3})
	_pill.set_meta("always", true)
	_trail = []


func _lead(dt: float) -> bool:
	if not is_instance_valid(_pill): return false
	var me := g.you.position * Vector3(1, 0, 1)
	if _trail.is_empty() or me.distance_to(_trail[-1]) > 0.6: _trail.append(me)
	var at := _pill.position * Vector3(1, 0, 1)
	var far := at.distance_to(me)
	var pace := 0.0
	if far > 3.4 and not _trail.is_empty():
		pace = (4.4 if far < 12.0 else 2.2) * (1.0 if g.robot == null else 3.0)
		var to: Vector3 = _trail[0]
		at = at.move_toward(to, pace * dt)
		if at.distance_to(to) < 0.3: _trail.pop_front()
		_pill.rotation.y = lerp_angle(_pill.rotation.y, atan2(to.x - at.x, to.z - at.z) + PI / 2, dt * 3.0)
		if randf() < dt * 0.6: Sound.play("rustle", -14.0, 0.7)
		if randf() < dt * 0.05: g.bark(["She's stopped to smell a thistle.", "She does a little hop.", "You can hear her tag flapping."].pick_random(), _pill)
	_pill.position = Vector3(at.x, absf(sin(Time.get_ticks_msec() * 0.008)) * (0.3 if pace > 0.0 else 0.0), at.z)
	return at.distance_to(LOBBY) < 5.0


func _there(_id: String) -> void:
	if is_instance_valid(_pill): _pill.queue_free()
	_pill = null
	Sound.play("land", -4.0, 0.8)
	await g.talk(["She looks at the lobby door. She looks at how wide she is.", "She breathes in. It's a thing you didn't know that pillows did.", "Fump.", ["Otis", "There's a... oh. Evening, ma'am."], "She's gone through to your room. She's got on the bed. There's still about a foot of it left."])


func _hall9(_id: String) -> void:
	await g.talk(["You don't have to lead her. She knows the way. She goes ahead of you down the carpet, brushing both walls.", "You knock.", ["Room 11", "...hello..."], ["You", "We've brought you something. It's only a lend."]])
	Sound.play("creak", -6.0, 0.6)
	await g.talk(["The door opens. It opens further than it's ever done.", "It's dark, and it's warm, and it smells of rain and wool. There's an arm. It goes back a long way. You can't see the shoulder. There's some weather in between.", "She doesn't wait to be asked. She goes in, and she gets under it, and turns round three times.", "The arm comes down. It comes down so slowly that you could have made a cup of tea.",
		["Room 11", "..."], ["Room 11", "...oh, she's WARM..."], "It's quiet for such a long time that you think it's gone off.", ["Room 11", "...i did have one of these. they gave it me. they said, you have it, i've got my coat..."], ["Room 11", "...is it still on? the light..."], ["You", "It's still on."], ["Room 11", "...then i'll just shut my eyes a minute..."]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk(["In.", "Out.", "You pull the door to, the way you do, so there's a bit of light left down the side.", "And under your feet, not in the hall, not in the motel, out past the fence that isn't there any more:"])
	Sound.play("thud", 0.0, 0.35)
	g.stage.shake = 0.7
	await g.wait(1.6)
	await g.talk(["Tup."])
	await g.ui.fade(1.0, 1.4)
	Sound.music("")
	await g.ui.title("Checkout", "Is at Eleven", 0.05 if g.robot else 3.0, Art.pic("view-corridor"))
	await g.ui.title("Five to go, on the list", "Meanwhile, there are beds", 0.05 if g.robot else 3.6)
	G.flags["nine"] = true
	G.day = 10
	G.hour = 9.0
	await g.go("town", "bed", 20.0)


# ---------------------------------------------------------------- the paper, and what they all say

func news() -> Array:
	return {7: ["THE YAWNER. Yesterday's was a hundred and eleven years long. This one's a page.", "IT LIKED THE GOOSE. (Goose unavailable for comment.)", "ROOM 1 IN TUNE. ROOM 2 OVERDUE.", "Weather: papery."],
		8: ["THE YAWNER. Sing-along number.", "SONG HAS END. Town stunned.", "SCIENTIST TO PLANT: \"HOLD ON.\"", "Weather: one cloud. He's called Brian."],
		9: ["THE YAWNER. Night edition, but you can read it. There's a moon on the fence.", "WHO WAVED?", "RANGER TAKES FIVE.", "Letters: \"Sir, eleven.\" J., Room 9."]}[G.day]


const TALK := {
	"Maureen": {7: ["Nobody ASKED it. A hundred and eleven years. We should be ashamed of ourselves. Have a cookie."], 8: ["Two cups. Two saucers. I've been growing a FERN in one."], 9: ["I've put a card in the window. NO VACANCIES, BUT WE'LL MANAGE."]},
	"Otis": {7: ["It did a little star by the goose. I've had bosses who never did me a star."], 8: ["I'm on NO coffees. I just stand here, and I'm AWAKE. Is this what it's like?"], 9: ["I read number six four times. I had to go and stand in the ice."]},
	"Nell": {7: ["Room 11 called down, and asked for nothing. It just said, \"Goodnight, Nell.\" It knows my NAME."], 8: ["It's that long-distance line again. It's not just wind, now. It's wind and HUMMING.", [["Nell", "The agency keeps calling for your last housekeeper. Every Monday. I say, they've just popped out."], ["You", "Have they?"], ["Nell", "I don't KNOW, sugar. That's what it says on the pad. \"Just popped out.\" I didn't write it. It trails off at the end, look. There's a bit of dribble."]]], 9: ["I've had Kansas, I've had Iowa, and I've had a ship."]},
	"Walt": {7: ["It hummed, and every pipe in the place hummed back. I've been trying to get that B flat out for YEARS. It was on purpose."], 8: ["I'm no singer. I came in on \"hmm\". I'm told it was a good \"hmm\"."], 9: ["I've oiled the gate. I've oiled all the gates. I've oiled a few things that aren't gates."]},
	"Mae": {7: ["The big pie's done. It's taking up the clinic. It's got a PULSE, but that's the clinic."], 8: ["My mom's song. I sang it to the pie, and it ROSE."], 9: ["Two pies, now. If there's two of them. I'm not having anybody SHARE."]},
	"Bev": {7: ["You did good with those plates, hon. June left a tip. It said, \"Keep going.\""], 8: ["All those years it just went round. I never thought to wonder who'd stopped."], 9: ["I've left the coffee on, too. It's a long walk, from wherever."]},
	"Kit": {7: ["The books have started selling themselves. I heard one do a VOICE."], 8: ["New card. It's just the word HMM. It's sold out."], 9: ["Everybody wants a moon. I've only got the one, and it's a lamp, and it's four dollars."]},
	"Gil": {7: ["She did a lap of the lot this morning. She's getting ever so confident."], 8: ["I said, what do you want for your supper? And she rolled over. I'm putting that on the PLAQUE."], 9: ["If anybody asks, she's on LOAN. Like a painting."]},
	"Dr. Lindqvist": {7: ["I have read the whole newspaper. I cried at the railways. This is not science, and I do not care."], 8: ["I sang. In my LABORATORY. The needle danced. I have put \"danced\" in the paper."], 9: ["One step in each hundred and eleven breaths. They are matching. Do you understand? They are walking in TIME."]},
	"Lou": {7: ["Mesas have shuffled up a bit. There's room between them. Like when you move your coat off a seat."], 8: ["Found a new one, past the interstate. Grass was still coming back up. I'm not saying anything. I'm just saying."], 9: ["Fence is down. Feels better already."]},
	"Doris": {7: ["It's lovely drying weather. It's coming up out of the GROUND."], 8: ["I hung out in time to it. Hm hm HMM. Eleven sheets."], 9: ["I'm doing a very big pillowcase. I'm using the circus tent."]},
	"Pim": {7: ["I've had a letter from my READER. It says \"MORE GOOSE\". It took four people to carry."], 8: ["I'm doing an investigation. It's called WHO'S WALKING. I've got a map, and a sandwich."], 9: ["SOMEBODY WAVED. I SAW. I was up past my bedtime, so I can't say how I know."]},
	"Mavis": {7: ["Pardon? No, I heard you. I just like saying it."], 8: ["We're doing Thursdays. Me and Walt and the ice machine."], 9: ["You could hear it hum the gap, dear. It left a GAP. For the other part."]},
	"Leon": {7: ["Ron wrote. It's just a drawing of a wall, and two fellows holding it."], 8: ["The pool's humming. I float there, and it goes right through my trunks."], 9: ["Night swim. By moonlight. By OUR moonlight."]},
	"Flo": {7: ["Been reading! Sat DOWN, reading! I don't know who I am!"], 8: ["I've walked halfway. I looked at it. I came home for lunch. It was the best walk of my LIFE."], 9: ["I waved back, you know. With both mittens."]},
	"Aldo": {7: ["I've put a deposit on a cloud. Don't tell my skin."], 8: ["Brian's asleep. He does it on my head. It's like a hat that loves you."], 9: ["She's on the bus! She's brought the UMBRELLA! She says it's for Brian!"]},
	"June": {7: ["I've reviewed the book in my room. It's a telephone directory. Strong cast."], 8: ["The singing was ragged, under-rehearsed, and I had to go and stand outside. Eleven."], 9: ["The moon is a little to the left. I wouldn't change it."]},
	"Cal": {7: ["...zzz... page nine... zzz..."], 8: ["...hm hm hmmm... zzz... that's my grandma's..."], 9: ["...zzz... leave it on... zzz... they're just looking at the lake..."]},
	"Reggie": {7: ["Ivory. For mourning my old hat. It isn't dead. It's in Tulsa."], 8: ["I took the descant. One was asked to put it back."], 9: ["Tuesday. I'm to stay a WEEK. They've got a sofa bed. I shall wear all of it."]},
	"Vera": {7: ["Nine pages. I keep picking it up, to see if it's still finished."], 8: ["She's in Nebraska. I didn't write that. I just know."], 9: ["\"And the light was still on.\" And then you went and DID it. That's very forward of you."]},
	"Dotty": {7: ["Would you believe there's TWO o'clocks? One of them's in the afternoon!"], 8: ["The sheep did the high part. She's a natural."], 9: ["I'm staying up for the moon, dear. I'm staying up on PURPOSE."]},
	"Imani": {7: ["The jelly's got a new bit. It just wobbles, and WAITS. It's all in the pause."], 8: ["You can't laugh and sing at the same time. I've checked. I've pulled a rib."], 9: ["There's ANOTHER one. I SAID there was another one. I was JOKING!"]},
	"Sol": {7: ["There's a quarry I've heard about. You can only find it lying down."], 8: ["(whispering, then not) I don't know why I'm whispering. I've SEEN her!"], 9: ["She went off so proud. Did you see her corners? She'd had them ironed."]},
	"Burt": {7: ["Sandwich was fine. It was FINE. I had a lie down after."], 8: ["I came in late on the second verse, and nobody minded. I've written to thank them."], 9: ["I got carried in from the car, once. I don't suppose anybody's ever carried THAT one in."]}}
