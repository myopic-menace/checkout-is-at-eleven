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
		{"id": "seven", "day": 7, "hour": 7.5, "spot": "bed", "goal": "See what Maureen heard", "sub": "Room 11 laughed in the night. The whole street's out, picking its hats up. So's she.", "at": "@Maureen", "start": d._morning.bind("Day seven", "Read all about it"), "do": _seven},
		{"id": "room2b", "goal": "Clean Room 2", "sub": "Vera's in it. Something keeps turning over.", "at": "door2", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("library", "The Library Cliffs")}]
	out += d._dream("library")
	out += [
		{"id": "vera", "goal": "Ask Vera how it ends", "sub": "She's got the book under her arm, and it's shut.", "at": "@Vera", "cart": true, "day": 7, "hour": 11.0, "do": _vera},
		{"id": "room1", "goal": "Clean Room 1", "sub": "Mavis says she doesn't need one. She's never said why.", "at": "door1", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("choir", "The Mountain Choir")}]
	out += d._dream("choir")
	out += [
		{"id": "mavis", "goal": "Talk to Mavis. Quietly", "sub": "She's got her ears in. You could hear a pin drop. So could she.", "at": "@Mavis", "cart": true, "day": 7, "hour": 11.0, "do": _mavis},
		{"id": "lunch", "goal": "Help Bev", "sub": "Everybody's ordered at once, and nobody's said what.", "at": "@Bev", "hour": 13.0, "do": _lunch},
		{"id": "plates", "goal": "Take the lunches around", "sub": "Bev's written down what they look like. The lunches, not the people.", "at": ["@June", "@Burt", "@Sol", "@Imani"], "verb": "Lunch", "do": _plate},
		{"id": "four", "goal": "Read number four", "sub": "Three done. Otis is on a chair, to see the next one.", "at": "@Otis", "hour": 20.0, "do": _list4},
		{"id": "song", "goal": "Get everybody singing", "sub": "That's what Room 11 asked for. It's button eleven. Bev knows it. Everybody does.", "at": "@Bev", "hour": 21.0, "do": _song},
		{"id": "sleep7", "goal": "Go to bed", "sub": "You're still humming.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall7", "place": "hall", "goal": "Hum it to Room 11", "sub": "You've only got the first bit. It'll know.", "at": "door11", "verb": "Hum it", "do": _hall7},
		# ------------------------------------------------ day eight
		{"id": "eight", "goal": "Tell Maureen about the gap", "sub": "It stopped halfway last night. Room 11 was waiting for the rest.", "at": "@Maureen", "day": 8, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day eight", "The one that goes hmm hmm"), "do": _eight},
		{"id": "room3b", "goal": "Clean Room 3", "sub": "There's a towel over the phone. There's a note. It's whispering.", "at": "door3", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("quarry", "The Quiet Quarry")}]
	out += d._dream("quarry")
	out += [
		{"id": "sol2", "goal": "Ask Sol if he got the picture", "sub": "He's grinning, and he's got his lens cap on.", "at": "@Sol", "cart": true, "day": 8, "hour": 11.0, "do": _sol},
		{"id": "room12b", "goal": "Clean Room 12", "sub": "It goes \"shhhk\" when you get near it.", "at": "door12", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("weather", "The Weather Market")}]
	out += d._dream("weather")
	out += [
		{"id": "aldo", "goal": "See what's following Aldo", "sub": "It's keeping very close, and trying to look natural.", "at": "@Aldo", "cart": true, "day": 8, "hour": 11.0, "do": _aldo},
		{"id": "needle", "goal": "Help Dr. Lindqvist", "sub": "Somebody's coming. She's got a machine for listening to Nebraska.", "at": "@Dr. Lindqvist", "hour": 14.0, "do": _needle},
		{"id": "ears", "goal": "Listen at the three boxes", "sub": "There's something behind the breathing. Put your ear on. Count.", "start": _boxes, "at": ["ear0", "ear1", "ear2"], "chain": true, "goals": _next_box, "verb": "Listen", "do": _ear},
		{"id": "list5", "goal": "Read number five", "sub": "Four done, seven to go. Otis has got it by the window.", "at": "@Otis", "hour": 20.5, "do": _list5},
		{"id": "light", "goal": "Leave a light on", "sub": "Hang it at the edge of town, where whoever's coming will see it.", "at": "look", "verb": "Hang it up", "cart": true, "do": _light},
		{"id": "sleep8", "goal": "Go to bed", "sub": "You can see it from your window.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall8", "place": "hall", "goal": "Tell Room 11 it's on", "sub": "It asked you if anybody would.", "at": "door11", "verb": "Tell it", "do": _hall8},
		# ------------------------------------------------ day nine
		{"id": "nine", "goal": "See what Maureen's looking at", "sub": "She's out by the moon you hung up, in her slippers.", "at": "@Maureen", "day": 9, "hour": 7.5, "spot": "bed", "start": _cup, "do": _nine},
		{"id": "room5c", "goal": "Clean Room 5", "sub": "It isn't let. Somebody's shouting \"FORE\" in it.", "at": "door5", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("golf", "Mountain Golf")}]
	out += d._dream("golf")
	out += [
		{"id": "lou", "goal": "Find Lou", "sub": "She's got her hat on backwards. That isn't like her.", "at": "@Lou", "cart": true, "day": 9, "hour": 11.0, "do": _lou},
		{"id": "board", "goal": "See Walt about the big sign", "sub": "He's up a ladder, with a box of letters.", "at": "@Walt", "cart": true, "do": _board},
		{"id": "room9c", "goal": "Clean Room 9", "sub": "Reggie's asked for quiet. There are bells in there.", "at": "door9", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("cake", "Cake City")}]
	out += d._dream("cake")
	out += [
		{"id": "reggie", "goal": "Ask Reggie how it went", "sub": "He's humming. He isn't a man who hums.", "at": "@Reggie", "cart": true, "day": 9, "hour": 11.0, "do": _reggie},
		{"id": "list6", "goal": "Read number six", "sub": "Room 11's list. Five done. Otis has come out to find you. He's never come out to find you.", "at": "@Otis", "hour": 20.0, "do": _list6},
		{"id": "askher", "goal": "Ask the World's Largest Pillow", "sub": "If she'd keep Room 11 company tonight. Nicely.", "at": "bigpillow", "verb": "Ask her", "do": _ask_her},
		{"id": "lead", "goal": "Lead her to the lobby", "sub": "She'll follow you. Don't get too far ahead: she's got short corners.", "start": _come, "live": _lead, "bot": func() -> Vector3: return LOBBY if not _pill or _pill.position.distance_to(g.you.position) < 9.0 else g.you.position, "arrow": func() -> Vector3: return LOBBY + Vector3(0, 2.4, 0), "do": _there},
		{"id": "sleep9", "goal": "Go to bed", "sub": "She's taken your side.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall9", "place": "hall", "goal": "Take her to Room 11", "sub": "Knock first. She'll want a second to breathe in.", "at": "door11", "verb": "Knock", "do": _hall9}]
	return out


const LOBBY := Vector3(54.5, 0, 17.6)


func guests(here: Dictionary) -> void:
	var st: String = G.step_id
	if st == "seven": here.Maureen = [55.4, 38.8, 20] # out in the street, with everybody's hats
	if st == "list6": here.Otis = [36.4, 18.8, 200]
	if st in ["seven", "room2b"]: here.Vera = []
	if st in ["seven", "room2b", "vera", "room1"]: here.Mavis = []
	if st in ["eight", "room3b"]: here.Sol = []
	if st in ["eight", "room3b", "sol2", "room12b"]: here.Aldo = []
	_on_your_bed(st == "sleep9")
	if st == "nine": here.Maureen = [89.0, 40.0, 120]
	if st in ["nine", "room5c"]: here.Lou = []
	if st in ["nine", "room5c", "lou", "room9c"]: here.Reggie = []
	match st:
		"vera": here.Vera = [21.4, 15.8, 30]
		"mavis": here.Mavis = [15.6, 26.4, 60]
		"song":
			here.Kit = [80.5, 37.0, 20]
			here.Walt = [77.4, 37.6, 60]
			here.Mavis = [82.4, 38.2, 340]
		"lunch", "plates":
			for q: Array in [["June", 66.2, 34.2, 180], ["Sol", 66.2, 32.6, 0], ["Burt", 62.8, 32.6, 0], ["Imani", 62.8, 34.2, 180]]: here[q[0]] = [q[1], q[2], q[3], "sit"]
		"sol2": here.Sol = [17.6, 19.6, 60]
		"aldo": here.Aldo = [45.0, 15.8, 30]
		"ears": # nobody's in front of the boxes
			here.Sol = [55.6, 41.2, 300]
			here.Flo = [50.6, 41.0, 40]
		"lou": here.Lou = [27.0, 16.0, 30]
		"board": here.Walt = [36.2, 36.6, 330]
		"reggie": here.Reggie = [35.0, 16.0, 30]
		"needle": here["Dr. Lindqvist"] = [83.0, 12.4, 0]
		"ears": here["Dr. Lindqvist"] = [82.4, 15.4, 0] # by the window, so she can shout out of it


func tick(dt: float) -> void:
	_brian(dt)
	if g.place and g.place.things.has("bigpillow") and G.step_id in ["lead", "sleep9"]:
		var n: Node3D = g.place.things["bigpillow"].node
		if n.visible: n.visible = false


var _cloud: Node3D

## About an armchair wide. It came out of Room 12 with Aldo, and it's gone wherever he has ever since.
func _brian(dt: float) -> void:
	var t := s.town
	var p := t.p
	var him: Person = p.folk.get("Aldo") if p and is_instance_valid(p) and g.place == p else null
	if him == null or not s.past("room12b"):
		if is_instance_valid(_cloud): _cloud.visible = false
		return
	var over := him.position + Vector3(0, 1.42 + sin(Time.get_ticks_msec() / 900.0) * 0.05, 0)
	if not is_instance_valid(_cloud) or _cloud.get_meta("town", null) != p:
		_cloud = t.add("d_cloud", over.x, over.z, 45, {"c": "f0f2fa"}, {"free": true, "s": 0.52})
		_cloud.set_meta("always", true)
		_cloud.set_meta("town", p)
		for l: OmniLight3D in _cloud.find_children("*", "OmniLight3D", true, false): l.visible = false # it's shade
		_cloud.position = over
	_cloud.visible = him.is_visible_in_tree()
	_cloud.position = _cloud.position.lerp(over, minf(1.0, dt * 2.6)) if _cloud.position.distance_to(over) < 6.0 else over


# ---------------------------------------------------------------- day seven

func _seven(_id: String) -> void:
	await g.talk([["Maureen", "You've got carpet on your face, love."], ["You", "I sat down."], ["Maureen", "...Well, you got up again. That's one better than the last one."], ["Maureen", "It laughed. Did you hear? Half past eleven, all the lights went to and fro. My cardigan came down off its hook."], ["You", "I read it the paper."], ["Maureen", "All of it?"], ["You", "It liked the goose."],
		["Maureen", "My great-grandmother wrote it in the register. \"DO NOT DISTURB\", three times, underlined. We've been on tiptoe ever since."], ["Maureen", "And nobody ever thought to ask it if it wanted anything."], ["Maureen", "...Well. Beds. Vera's not been out for her supper, and there's paper blowing about under Room 2."], ["Maureen", "And then I want somebody to look in on Mavis. She's flat. No, not ill. Flat. B flat."]])


func _vera(_id: String) -> void:
	await g.talk([["Vera", "I've finished it! It's nine pages!"], ["You", "It was four hundred."], ["Vera", "It was mostly weather. It turns out it's just somebody walking home, and somebody who's left a light on. That's the whole book!"], ["Vera", "I've been using this to hold it down. I don't think I need to. You have it. It rustles."]])
	g.give("globe_library")
	g.tip(9.0)
	await g.talk([["Vera", "The funny thing is, I don't remember making her up. The one who's walking. I think I just heard her go by."]])


func _mavis(_id: String) -> void:
	await g.talk([["Mavis", "I've got my ears in! I put them in specially! I can hear everything!"], ["You", "What's it like?"], ["Mavis", "There's a fridge, dear. It's been humming all this time, and it's lovely, and nobody told me."], ["Mavis", "I thought it was all the fridge, but some of it was this, in with the tea. It's flat, dear. I haven't said."]])
	g.give("globe_choir")
	g.tip(7.77)
	await g.talk([["Mavis", "That one on the bottom, though. The low one. He knew all the words. I don't think there's anybody left alive that knows all the words."]])


const WANTS := {"@June": "The one you could give a mark to", "@Burt": "The one you could complain about", "@Sol": "The quiet one", "@Imani": "The one that wobbles"}
const NO := {"@June": [[["June", "This isn't mine. I'd have to be kind about it."]], [["June", "Neither is this. I've written \"neither is this\". I've underlined it."]], [["June", "I admire the consistency. It's a two."]]], "@Burt": [[["Burt", "I can't complain about this. I don't know where I'd start."]], [["Burt", "That's somebody else's. I could be mad about that. I'll save it."]], [["Burt", "Three wrong. In a row. That's the best service I've ever had."]]],
	"@Sol": [[["Sol", "(whispering) That one's looking at me."]], [["Sol", "(whispering) Too loud. I could hear it from the kitchen."]], [["Sol", "(whispering) Don't turn around. The other one's back."]]], "@Imani": [[["Imani", "Oh. It's very sensible, isn't it? I'd only feel sorry for it."]], [["Imani", "I looked at it, and I thought about taxes."]], [["Imani", "Is there one that's a bit less like my uncle?"]]]}
const PLATES := {"@June": ["It's soup, with a rosette on it.", ["June", "The temperature is correct. The spoon is a spoon. Eleven."]], "@Burt": ["It's a sandwich, with a complaints form in it instead of ham.", ["Burt", "It's exactly what I ordered. I don't know what to do about that."], "He fills in the form. He puts \"nice\"."],
	"@Sol": ["It's a boiled egg, in a cozy.", ["Sol", "(whispering) Is it a wild one?"], ["You", "(whispering) Free range."], ["Sol", "(whispering) Oh, well done."]], "@Imani": ["It's a jelly. A small one. It's been told not to.", ["Imani", "Don't. Don't you dare."], "The jelly goes \"...\"", ["Imani", "HA! It's got timing!"]]}
const HUMS := {"@June": ["She hums, while she blows on it. Hm hm hmmm, hm... She stops. She has a spoonful. She goes back to the start.", ["June", "It's got no ending. I've had to take half a point off, and I don't know who from."]],
	"@Burt": ["He's humming. Hm hm hmmm, hm... He stops. He turns the form over, and puts something on the back.", "\"TUNE: INCOMPLETE.\""],
	"@Sol": ["It's the quietest hum you've ever heard. Hm hm hmmm, hm... He stops. He puts up a hand.", ["Sol", "(whispering) Wait for it."], "You both wait for it.", ["Sol", "(whispering) ...No. It's gone again."]],
	"@Imani": ["She hums at it. Hm hm hmmm, hm... She stops. The jelly does one more.", ["Imani", "It knows something."]]}
const TUNE := [0.75, 0.84, 1.0, 0.89]


func _lunch(_id: String) -> void:
	await g.talk([["Bev", "Hon. Hon. I've got four plates, and one pair of hands, and I've written the orders down by what they'd like instead of what they're called."], ["You", "Who gets what?"], ["Bev", "You've cleaned their heads out, hon. You tell me."]])


func _hum(low: float) -> void:
	for q: float in TUNE:
		Sound.play("aah", -9.0, q * low)
		await g.wait(0.42 if g.robot == null else 0.0)


func _plate(id: String) -> void:
	var left := WANTS.keys().filter(func(q: String) -> bool: return q == id or not G.did("plates:" + q))
	var wrong := 0
	while left.size() > 1:
		var i := await g.ask("You", "Which one's for %s?" % id.trim_prefix("@"), left.map(func(q: String) -> String: return WANTS[q]))
		if left[i] == id: break
		await g.talk(NO[id][mini(wrong, 2)])
		wrong += 1
		left.remove_at(i)
	await g.talk(PLATES[id])
	Sound.play("munch")
	g.tip(1.11)
	await _hum({"@June": 1.2, "@Burt": 0.7, "@Sol": 0.8, "@Imani": 1.3}[id])
	await g.talk(HUMS[id])
	if WANTS.keys().all(func(q: String) -> bool: return q == id or G.did("plates:" + q)): await _where_it_stops()


## You've got nothing left to carry, so you hear it.
func _where_it_stops() -> void:
	g.you.position = Vector3(65.2, 0, 30.7)
	g.you.turn(0.0, true)
	await g.talk(["That's everybody. You get a cloth, and you do the counter.", "They're all at it. June, and Burt, and Sol, and Imani, and Mae, with the big ladle. They don't know that they are. It's all the one tune."])
	Sound.music("")
	for q: float in TUNE:
		for low: float in [0.7, 1.0, 1.3]: Sound.play("aah", -10.0, q * low)
		await g.wait(0.5 if g.robot == null else 0.0)
	await g.wait(1.6 if g.robot == null else 0.0)
	await g.talk(["And they stop. All of them, in the same place. There are four spoons and a ladle in the air.", "Then everybody has a mouthful, and goes back to the start."])
	var i := await g.ask("Bev", "Hon? You've stopped wiping. Are you waiting for something?", ["The next bit.", "I think everybody is.", "No. ...Am I?"])
	await g.talk([[["Bev", "The next bit of what?"]], ["Bev looks at them. She looks at the spoons.", ["Bev", "...Huh."]], [["Bev", "You've got your head on one side, hon."]]][i])
	await g.talk([["You", "That tune. It stops."], ["Bev", "It doesn't stop, hon. That's just where you breathe."]])
	Sound.music(g.place.tune)


func _list4(_id: String) -> void:
	await g.talk([["Otis", "It's checked off three. It's put a little star by the goose."], "\"4. THERE WAS A SONG. SOMEBODY USED TO SING IT. I CAN ONLY GET THE FIRST BIT.\"", "Under that it's drawn some music. It's drawn it on the wallpaper. The notes are the size of dinner plates.", ["Otis", "Hm hm hmmm, hm... I know that. Why do I know that? I'm from Phoenix."], ["You", "It's button eleven."], ["Otis", "It's all button eleven."]])


## Out on their steps, for the end of the song.
const OUT := {"Bev": [64.6, 37.0, 20], "Mae": [63.2, 37.2, 30], "Pim": [59.4, 37.4, 40], "Imani": [67.0, 37.4, 10], "Burt": [61.0, 39.4, 60], "Sol": [57.4, 39.6, 60], "June": [71.4, 37.6, 0], "Leon": [73.4, 39.2, 330],
	"Vera": [76.0, 38.4, 330], "Reggie": [78.4, 39.6, 330], "Doris": [68.6, 39.6, 10], "Dr. Lindqvist": [84.6, 38.0, 300], "Lou": [86.4, 39.6, 300], "Dotty": [65.0, 40.2, 20], "Aldo": [75.0, 40.8, 330]}


func _humming(l: Array) -> void:
	for i in l.size():
		if s.town.p.folk.has(l[i]): g.create_tween().tween_callback(func() -> void: if is_instance_valid(s.town.p.folk.get(l[i])): g.ui.bark(s.town.p.folk[l[i]], "Hm hm hmmm, hm...", Cast.ink(l[i]), 2.1)).set_delay(0.3 + i * 0.9)


func _song(_id: String) -> void:
	var bev: Array = [["Bev", "That old thing? My mother sang it. Her mother sang it. It's what you hum when you're wiping down."], ["Bev", "I never knew it had words. I never knew it had an end. It just goes around."], "She puts down the cloth. She hums it. Mae comes in on the second line, from the stove."]
	await g.talk(bev)
	if g.robot == null:
		g.show_off(Vector3(80.0, 0, 38.8), 12.0)
		_humming(["Kit", "Walt", "Mavis"])
	await g.talk(["Then there's Kit in the shop doorway, and Walt, on a ladder, and Mavis, with her ears in.", ["Mavis", "You do the stick, dear. You're ever so good."]])
	Sound.music("")
	await g.play(Small.Choir.new({"head": "Button eleven", "who": ["Mae", "Bev", "Walt", "Mavis"], "rounds": [3, 4, 5, 6], "grow": true}))
	Sound.play("whale", -6.0, 0.6)
	g.stage.shake = 0.4
	if g.robot == null:
		for who: String in OUT: s.town.stand(who, OUT[who])
		g.show_off(Vector3(70.0, 0, 41.4), 20.0)
		_humming(["Pim", "Burt", "Bev", "Leon", "Vera", "Kit"])
	await g.talk(["All down the street, people have come out on their steps. The goose is doing it. The ice machine's doing it.", "And at the end, where it always just goes around again, something under the road doesn't.", "It does the last line, a bit flat, and it stops on the way up, with one foot in the air.", "Nobody goes around again. The whole street's leaning forward.", ["Bev", "...Well, it can't leave it there."]])
	g.cam_back()


func _hall7(_id: String) -> void:
	await g.talk(["You hum it. You're not much of a hummer. You've only got the cart to go by.", ["Room 11", "...yes. that's it. that's the one..."], ["Room 11", "...they used to sing it when we were walking. they've got a lovely voice. you can feel it in your shoes..."], ["You", "Who's \"they\"?"]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk([["Room 11", "...we'd been up a very long time. you wouldn't believe how long. there wasn't anywhere to lie down, when we started. there wasn't anything to lie down on..."], ["Room 11", "...and i said, oh, look. what a comfy little place..."], "It's quiet. Then it hums the first bit again, very low, and stops, the way you do when you're leaving a gap for somebody.", "Nobody fills it in.", "Not yet."])
	await s.days._wake()


# ---------------------------------------------------------------- day eight

func _eight(_id: String) -> void:
	await g.talk([["Maureen", "I woke up humming. I haven't hummed since the boiler went. Hm hm hmmm, hm..."], "She stops. She frowns. She goes back, and has another run at it, and stops in the same place.", ["Maureen", "It always runs out there. My mother stopped there, and her mother. I thought somebody'd forgotten the rest."], ["You", "I think it's leaving a gap."], ["Maureen", "What for?"], ["You", "For whoever sings the other half."],
		["Maureen", "...It's a duet?"], ["Maureen", "Four generations we've been going about the place singing one half of a duet. And nobody ever came in."], "She gets out the good cups. She looks at the big one, the one that's always been a planter. She gets down another one, from behind it, the same size.", ["Maureen", "There's always been two. I thought it was a set."], ["Maureen", "Room 3. Go on. Before I start."]])


func _sol(_id: String) -> void:
	await g.talk([["Sol", "I saw her."], ["You", "Have you got a photograph?"], ["Sol", "No!"], ["Sol", "No, I don't have a single one! Isn't that wonderful?"], ["Sol", "I got this, though. I put my hat down, and when I picked it up, there it was. Listen to it. No, you can't. That's how you know."]])
	g.give("globe_quarry")
	g.tip(12.0)
	await g.talk([["Sol", "I've been thinking about what he said, the fellow in the hard hat. \"She does that for one.\""], ["Sol", "There was a dip in the ground next to mine. An old one. You could have put this whole town in it."]])


func _aldo(_id: String) -> void:
	await g.talk([["Aldo", "Look up! It's still here!"], "There's a cloud over him. It's about an armchair wide. It's come out of the dream with him, and it's trying to look as if it was always there.", ["Aldo", "I called my wife. I said, thank you for the umbrella. She said, what umbrella? I said, all of them."], ["Aldo", "She's getting the bus."]])
	g.give("globe_weather")
	g.tip(8.5)
	await g.talk([["Aldo", "It's made for one person, but it's scooted over. Brian. He says there's a big one coming. I said, a cloud? He said, taller."]])


func _needle(_id: String) -> void:
	await g.talk([["Dr. Lindqvist", "Look at these two needles. This one is our friend. In. Out. Eleven seconds. I could set my watch, and I have."], ["Dr. Lindqvist", "This one is pointing at Nebraska. For eleven years it only did what the others do, with one bump each November. I thought it was a truck. I put a plant on it."], ["You", "And now?"], ["Dr. Lindqvist", "Since breakfast the plant has fallen off four times."],
		["Dr. Lindqvist", "I have put three boxes in the ground. I need an ear that has been in many dreams, and it has not got a doctorate, because a doctorate gets in the way."]])


func _boxes() -> void:
	var t := s.town
	for i in 3:
		if t.p.things.has("ear%d" % i): continue
		t.add("valve", [24.0, 47.0, 90.6][i], [33.0, 48.4, 28.6][i], 30, {}, {"id": "ear%d" % i, "name": "A listening box", "solid": true, "look": "DO NOT TOUCH, it says. DO LISTEN."})
		t.p.things["ear%d" % i].reach = 1.8


func _next_box(id: String) -> Array:
	return {"ear1": ["Listen at the next box", "It's louder there. It's over by the pillow stand."], "ear2": ["Listen at the last box", "It's going east. So are you. Tiptoe."]}.get(id, ["Listen at the first box", "There's something behind the breathing. Put your ear on. Count."])


func _ear(id: String) -> void:
	await g.talk({"ear0": ["You put your ear on it. It's warm.", "In. Out. That's the one you know."], "ear1": ["You put your ear on it. In. Out."], "ear2": ["This one's nearest the edge. You can hear the wind in it."]}[id])
	var box: Node3D = s.town.p.things[id].node
	g.cam(box.position, 8.0)
	await g.play(Hark.Far.new({"box": int(id.right(1)), "at": box}))
	await g.talk({"ear0": ["It's so low that it's more of an idea. Tup."], "ear1": ["A hundred and eleven, from one to the next. Your knees have gone."], "ear2": ["It isn't a heart. It isn't a drum. It's got a heel on it, and then a toe.", "It's somebody in absolutely no hurry at all."]}[id])
	g.cam_back()
	if id == "ear0" and not G.did("ears:ear1"): await g.talk([["Dr. Lindqvist", "(from her window) The needle has jumped! It is louder in the next one! By the pillow!"]])
	if id == "ear1" and not G.did("ears:ear2"): await g.talk([["Dr. Lindqvist", "(from her window) And now the last one! By the edge! RUN!"], ["Dr. Lindqvist", "(from her window) No! WALK! They will hear you!"]])
	if ["ear0", "ear1", "ear2"].filter(func(q: String) -> bool: return G.did("ears:" + q)).size() == 2:
		await g.talk([["You", "It's footsteps."], ["Dr. Lindqvist", "(from her window) How many feet?"], ["You", "Two!"], ["Dr. Lindqvist", "(from her window) How big?"], "You look at the mesas. You look at how far it is to Nebraska.", ["You", "...Comfortable shoes!"]])


func _list5(_id: String) -> void:
	await g.talk(["\"5. COULD SOMEBODY LEAVE A LIGHT ON.\"", ["Otis", "I went and switched on everything we've got. The ice machine. The toaster. The big sign, so they could read it. It was very polite about it."], "Underneath, smaller: \"THAT'S LOVELY. ONLY IT'S NOT FOR ME.\"", ["You", "It's for the other one. So they can find the place."], ["Otis", "It'd have to be some light. You'd have to see it from Nebraska."]])
	await _rolls_in()
	await g.talk([["The Cart", "(squeak.)"], "It's come in from the lot by itself. Something's glowing, up beside the bottles. It's been there all week, and you'd stopped looking.", ["You", "The moon?"], ["The Cart", "(squeak, and it nudges you with it)"], ["Otis", "...Is that ours?"]])


## The cart, by itself, through the lobby door and over to you. It stays with you after.
func _rolls_in() -> void:
	if g.place != s.town.p: return
	if not g.cart.visible:
		var door := Vector3(LOBBY.x, 0, LOBBY.z - 0.6)
		g.cart.position = Vector3(door.x, g.place.floor_at(door), door.z)
		g._trail = []
	g.ride.fetched = true
	Sound.play("squeak", -10.0)
	if g.robot: return
	var from := g.cart.position
	var to := g._cart_away([g.body("Otis").position if g.body("Otis") else from, g.you.position] as Array[Vector3])
	if to == Vector3.INF: to = g.you.position.lerp(from, 1.4 / maxf(1.4, from.distance_to(g.you.position)))
	g._cart_side = Vector3.INF
	var t := g.create_tween()
	t.tween_property(g.cart, "position", to, 1.3).set_trans(Tween.TRANS_SINE)
	g.cart.rotation.y = atan2(to.x - from.x, to.z - from.z) + PI / 2
	await t.finished
	g._trail.assign([to, g.you.position])


func _light(_id: String) -> void:
	g.cam(Vector3(90, 2, 30), 30.0)
	await g.talk(["A small moon weighs about as much as a melon. This one got left in a pocket, probably.", "You hang it on the end of the last fence post, where the road stops."])
	hang_moon()
	G.done("moon_hung")
	g.dress_cart()
	Sound.play("chime")
	Sound.play("whale", -12.0, 1.2)
	await g.talk(["It doesn't do anything, for a second. Then it sort of clears its throat.", "It goes right out across the Gap, and over the far mesas, and the ones past that. If you hold it by the chin, you can point it."])
	_by_the_moon()
	await g.talk([["Lou", "Go on, then. Let's see who's up."]])
	await g.play(Faraway.new({}))
	await g.talk(["It was a hand. It was a long way past where the map stops, and it was up for as long as it takes to be sure that you saw it.", ["Lou", "Did that just wave?"], ["You", "I think it did."], ["Lou", "...At US?"], "You look behind you, both of you, in case there's somebody else."])
	g.cam_back()


## The two of you, close to.
func _by_the_moon() -> void:
	var lou := g.body("Lou")
	var mid := g.you.position if lou == null or lou.global_position.distance_to(g.you.position) > 8.0 else (g.you.position + lou.global_position) / 2.0
	g.cam(mid + Vector3(0, 0.3, 0), 9.0 * Settings.near)


## The moon the cart had, on the last post.
func hang_moon() -> void:
	if s.town.p.things.has("ourmoon"): return
	s.town.add("d_littlemoon", 92.0, 38.0, 60, {}, {"y": 1.5, "s": 1.5, "id": "ourmoon", "name": "The moon", "look": "That's ours. It's only small. It's doing its best, and it's plenty.", "free": true})
	s.town.p.things["ourmoon"].at = Vector3(90.6, 0, 37.6)


func _hall8(_id: String) -> void:
	await g.talk([["You", "It's on. We've left it on."], ["Room 11", "...i can see it under the door..."], ["Room 11", "...they'll have stopped to look at something. they do that. they'll have found a lake. they'll be standing there saying, oh, that wasn't here before..."], ["You", "...There is a lake."], ["You", "Have you been worried?"], ["Room 11", "..."],
		["Room 11", "...i thought that they might have knocked. and i didn't hear..."], ["You", "We'd have heard. We'd all have heard."], ["Room 11", "...yes. i suppose you would..."], "It laughs. A picture falls off the wall, but slowly, and somebody catches it. You don't see who."])
	await s.days._wake()


# ---------------------------------------------------------------- day nine

## The cup goes with her. It was rattling yesterday.
func _cup() -> void:
	var f: Person = s.town.p.folk.get("Maureen")
	if f and not f.has_node("cup"):
		var c := Kit.prop("hw_cup")
		c.name = "cup"
		f.add_child(c)
		c.position = Vector3(0.3, 0.98, 0.3)
	await s.days._morning("Day nine", "Somebody left a light on")


func _nine(_id: String) -> void:
	g.cam(Vector3(90.2, 0.4, 39.4), 9.5)
	await g.talk([["Maureen", "There's a moon on my fence. I've had nine telephone calls. There's a man in Kansas who wants to know if it does weddings."], ["You", "It's working, though. Somebody waved."], "She doesn't say anything. She holds up a cup, by the handle, and you both watch it.", ["You", "It isn't rattling."], ["Maureen", "It hasn't rattled since midnight. The doctor's been on the telephone. That needle of hers has gone nearly flat."],
		["Maureen", "They're getting fainter, love. Whoever it was, they're going the other way."], ["You", "But they waved."], ["Maureen", "..."], ["Maureen", "People do wave. When they're leaving."],
		"Neither of you says anything for a bit. The cup doesn't, either.", ["Maureen", "Lou stood out there waving back all night. She was so worn out, I told her, take five. She took it. She's in Room 5, asleep in her hat."],
		["Maureen", "You'd better do that one. And then Reggie. He's not come out, and there's rice coming out from under Room 9."]])
	g.cam_back()
	var f: Person = s.town.p.folk.get("Maureen")
	if f and f.has_node("cup"): f.get_node("cup").free()


func _lou(_id: String) -> void:
	await g.talk([["Lou", "I slept in a bed. First time in a month. I keep looking for the pebbles."], ["You", "Do you remember any of it?"], ["Lou", "I remember my score, and I'm not telling you."], ["Lou", "I found this in my hat. The volcano's got a cold."]])
	g.give("globe_golf")
	g.tip(6.18)
	await g.talk(["She looks out at the mesas. Her hat's on backwards.", ["Lou", "So they're coming here. Toes and all. We've both seen it. Then why's it gone quiet?"]])
	var i := await g.ask("Lou", "Say it's the middle of the night, and you're home late, and there's one light been left on. What do you do?", ["Turn it off", "Take your shoes off", "See what's in the fridge"])
	if i != 1: await g.talk([["Lou", "And who's that for, up on the fence? No. You see it, and you think, ah, somebody left that on for me. And then what?"]] if i == 0 else [["Lou", "Well, yes. Obviously. But what do you do before the fridge, so nobody hears you at the fridge?"]])
	await g.talk([["You", "You take your shoes off."], ["Lou", "..."], ["You", "They're not going away. They saw the light. They think we're all asleep."], ["Lou", "They're on tiptoe?"], "A long way off, very, very softly, something goes: tup.", "And then something else goes clang, and there's a pause, as if somebody was standing there with one foot up, wincing.",
		["Lou", "I'm taking that fence down. You don't put up a fence when you've got people coming."], ["Lou", "And have a word with Walt about that sign. You read it, if you were them. CHECKOUT AT 11. It tells you when to leave. There's nothing on it about coming in."]])


const SAYS := ["COME IN CLIVE", "COME IN ITS DRY", "CANDY COME IN"]


## What it says out front, from now on. It gets read, in the end.
func _board(_id: String) -> void:
	await g.talk([["Walt", "Lou shouted. I've got the ladder. I've got the letters. They're only what was left over from other signs, so it won't stretch to much."], ["Walt", "I've had a try. See what you think."]])
	var i := await g.ask("Walt", "Which'll it be?", SAYS + ["Give me the box"])
	if i < 3:
		await g.talk([[["You", "Who's Clive?"], ["Walt", "Well, they've got to be called something. I thought, it's friendly. And if they're not Clive, they'll say."]], [["Walt", "I wanted SORRY ABOUT THE STAIRS. There aren't the S's."], ["You", "There aren't any stairs."], ["Walt", "No. That's what I'd have been sorry about."]], [["You", "It sounds like a trap, Walt."], ["Walt", "It's hospitality."], ["Walt", "...I can hear it, now you've said it. But it's true, though. Maureen's got a bowl."]]][i])
	var it := Letters.new({"words": SAYS[i] if i < 3 else ""})
	await g.play(it)
	G.flags["board"] = it.words.strip_edges() if it.words.strip_edges() != "" else "COME IN"
	hang_board()
	s.town.get_down("Walt")
	Sound.play("chime")
	await g.talk(["He hangs it under the other two, and gets down, and you both stand back, and read it with your heads on one side.", ["Walt", "\"%s.\"" % G.flags.board], ["Walt", {0: "I'd come in.", 1: "Dry's about all you can ask.", 2: "I'd still come in. I'd just stand near the door."}.get(i if G.flags.board in SAYS else 3, "Well, I've never seen that on a motel. That's how they'll know which one it is.")], ["Walt", "They'll see that all right. I've put the good bulbs in."]])


func hang_board() -> void:
	var t := s.town
	if not G.flags.has("board"): return
	if t.p.things.has("board"): t.p.remove("board")
	t.add("hw_board", 34.0, 34.4, 14, {"words": str(G.flags.board)}, {"id": "board", "name": "The sign", "free": true, "look": "\"%s.\" You put that up. Walt did the bulbs." % G.flags.board})


func _reggie(_id: String) -> void:
	await g.talk([["Reggie", "One danced."], ["You", "How was it?"], ["Reggie", "One was led. By a profiterole. It was a revelation."], ["Reggie", "I have had eleven invitations on my mantelpiece for thirty years. All from people I was best man to. \"Do come and stay.\" I took it for manners."], ["Reggie", "I've written to all of them. I've said, how about Tuesday. It's my birthday, Tuesday. I've put that in. In brackets."]])
	g.give("globe_cake")
	g.tip(11.0)
	await g.talk([["Reggie", "It did strike me, up there. One stands next to somebody for years, looking straight ahead. All one had to do was turn around."], ["Reggie", "I expect that's what they're for. Mesas."]])


func _list6(_id: String) -> void:
	await g.talk([["Otis", "I didn't like to leave it on the desk. It's the hardest one yet."], "\"6. I HAD SOMETHING TO HOLD ON TO. I DON'T KNOW WHERE IT WENT. IT DOESN'T MATTER.\"", "It's crossed out \"IT DOESN'T MATTER\". Then it's written it in again.", ["Otis", "I looked in the lost and found. I've got a glove. I've got a trombone. What does something that size hold on to?"], ["You", "Something soft."], ["Otis", "How soft?"], ["You", "...World's Largest?"]])


func _ask_her(_id: String) -> void:
	if g.robot == null and g.place.behind(g.you.position, 1.2) != "": await g.walk(g.you, g.place.nearest_free(Vector3(40.0, 0, 50.2)), 4.6) # round to where you can be seen
	await g.talk([["Gil", "Oh no. No no no. She's mine. I've got a plaque. I've got a plaque that says LIVE."], ["You", "It doesn't have anything to hold, Gil."], ["Gil", "...Not anything?"], ["You", "Not since 1911."], "Gil looks at the pillow. The pillow looks at Gil. He gives her a pat, on her good corner.",
		["Gil", "She likes thistles. She likes the cold side. If it squashes her, I want it in writing."], ["Gil", "...Go on, girl. Go on. It's not forever. It's just for the night."], "She gets down off the plinth. She does it backwards, like somebody getting out of a pool."])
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
		if randf() < dt * 0.05: g.bark(Fresh.of(["She's stopped to smell a thistle.", "She does a little hop.", "You can hear her tag flapping."]), _pill)
	_pill.position = Vector3(at.x, absf(sin(Time.get_ticks_msec() * 0.008)) * (0.3 if pace > 0.0 else 0.0), at.z)
	return at.distance_to(LOBBY) < 5.0


func _there(_id: String) -> void:
	_come()
	g.cam(Vector3(54, 1.2, 19.6), 13.0)
	if g.you.position.distance_to(Vector3(54, 0, 20.4)) < 2.4: g.put_you(g.place.nearest_free(Vector3(57.2, 0, 20.6)), 250.0)
	var wide: Vector3 = _pill.scale
	var tw := _pill.create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(_pill, "position", Vector3(54, 0, 22.4), 0.7)
	tw.parallel().tween_property(_pill, "rotation:y", PI / 2, 0.7)
	await g.talk(["She looks at the lobby door. She looks at how wide she is.", "She breathes in. It's a thing you didn't know that pillows did."])
	if is_instance_valid(_pill):
		Sound.play("rustle", -4.0, 0.6)
		tw = _pill.create_tween().set_trans(Tween.TRANS_BACK)
		tw.tween_property(_pill, "scale", wide * Vector3(1.1, 1.35, 0.34), 0.8)
		tw.tween_interval(0.3)
		tw.tween_property(_pill, "position", Vector3(54, 0, 15.6), 0.3).set_trans(Tween.TRANS_QUAD)
		await g.wait(1.4)
		if is_instance_valid(_pill): _pill.queue_free()
	_pill = null
	Sound.play("land", -4.0, 0.8)
	g.stage.shake = 0.25
	_on_your_bed(true)
	await g.talk(["Fump.", ["Otis", "There's a... oh. Evening, ma'am."], "She's gone through to your room. She's got on the bed. There's still about a foot of it left."])
	g.cam_back()


## She's only stopping the one night.
func _on_your_bed(yes: bool) -> void:
	var t := s.town
	if yes and not t.p.things.has("bedpill"):
		t.add("d_hugepillow", 51.8, 5.7, 90, {"tilt": 0.0, "roll": 0.0}, {"id": "bedpill", "name": "", "free": true, "y": 0.35, "s": 0.15})
		t.p.things["bedpill"].use = false
	elif not yes and t.p.things.has("bedpill"): t.p.remove("bedpill")


const HALL_DOOR := Vector3(4.5, 0, 26.2)

## She's as wide as the hallway, so you're the one who gets out of the way.
func _comes_along() -> Node3D:
	if g.robot: return null
	var her := g.place.put("d_hugepillow", 4.5, 40.0, 0, {"tilt": 0.0, "roll": 0.0}, {"s": 0.36, "free": true})
	her.set_meta("always", true)
	her.create_tween().tween_property(her, "position:z", 31.6, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return her


func _hall9(_id: String) -> void:
	var her := _comes_along()
	await g.talk(["You don't have to lead her. She knows the way. She comes down the carpet to the door by herself, brushing both walls.", func() -> void: Sound.play("thump", -12.0, 0.8), "You knock.", ["Room 11", "...hello..."], ["You", "We've brought you something. It's only a loan."]])
	Sound.play("creak", -6.0, 0.6)
	await g.talk(["The door opens. It opens further than it's ever done.", "It's dark, and it's warm, and it smells of rain and wool. There's an arm. It goes back a long way. You can't see the shoulder. There's some weather in between."])
	if her:
		var t := her.create_tween().set_trans(Tween.TRANS_SINE)
		t.tween_property(her, "scale", Vector3(0.16, 0.42, 0.42), 0.5)
		t.tween_property(her, "position", Vector3(HALL_DOOR.x, 0, HALL_DOOR.z - 0.4), 1.2)
		t.parallel().tween_property(her, "scale", Vector3(0.05, 0.3, 0.05), 1.2)
		t.tween_callback(her.queue_free)
	await g.talk(["She doesn't wait to be asked. She goes in, and she gets under it, and turns around three times.", "The arm comes down. It comes down so slowly that you could have made a cup of tea.",
		["Room 11", "...oh, she's warm..."], "It's quiet for such a long time that you think it's dropped off.", ["Room 11", "...i did have one of these. they gave it to me. they said, you have it, i've got my coat..."], ["Room 11", "...is it still on? the light..."], ["You", "It's still on."], ["Room 11", "...then i'll just shut my eyes a minute..."]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk(["In.", "Out.", "You pull the door to, the way you do, so there's a bit of light left down the side.", "And under your feet, not in the hall, not in the motel, out past the fence that isn't there anymore, as softly as anything that size has ever done anything:"])
	Sound.play("thud", -9.0, 0.4)
	g.stage.shake = 0.15
	await g.wait(1.6)
	await g.talk(["Tup."])
	Sound.play("clunk", -4.0, 0.35)
	g.stage.shake = 0.5
	await g.wait(1.0)
	await g.talk(["Clang.", "It sounds like a water tower. It sounds like one in Kansas.", "Then it's quiet. Then, from a hundred miles off, in the smallest voice it's got, somebody very large says \"shh\" to it."])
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
		9: ["THE YAWNER. Night edition, but you can read it. There's a moon on the fence.", "WHO WAVED?", "IT'S GOING THE WRONG WAY. (More when we've stopped being upset.)", "RANGER TAKES FIVE.", "Letters: \"Sir, eleven.\" J., Room 9."]}[G.day]


const TALK := {
	"Maureen": {7: ["Nobody asked it. A hundred and eleven years. We should be ashamed of ourselves. Have a cookie."], 8: ["Two cups. Two saucers. I've been growing a fern in one."], 9: ["I've put a card in the window. NO VACANCIES, BUT WE'LL MANAGE."]},
	"Otis": {7: ["It did a little star by the goose. I've had bosses who never did me a star."], 8: ["I'm on no coffees. I just stand here, and I'm awake. Is this what it's like?"], 9: ["I read number six four times. I had to go and stand in the ice."]},
	"Nell": {7: ["Room 11 called the desk, and asked for nothing. It just said, \"Goodnight, Nell.\" It knows my name."], 8: ["That long-distance line's lit up again. It isn't just wind, now. It's wind and humming.", [["Nell", "The agency keeps calling for your last housekeeper. Every Monday. I say, they've just popped out."], ["You", "Have they?"], ["Nell", "I don't know, sugar. That's what it says on the pad. \"Just popped out.\" I didn't write it. It trails off at the end, look. There's a bit of dribble."]]], 9: ["I've had Kansas, I've had Iowa, and I've had a ship."]},
	"Walt": {7: ["It hummed, and every pipe in the place hummed back. I've been trying to get that B flat out for years. It was on purpose."], 8: ["I'm no singer. I came in on \"hmm\". I'm told it was a good \"hmm\"."], 9: ["I've oiled the gate. I've oiled all the gates. I've oiled a few things that aren't gates."]},
	"Mae": {7: ["The big pie's done. It's taking up the clinic. It's got a pulse, but that's the clinic."], 8: ["My mom's song. I sang it to the pie, and it rose."], 9: ["Two pies, now. If there's two of them. I'm not having anybody share."]},
	"Bev": {7: ["You did good with those plates, hon. June left a tip. It said, \"Keep going.\""], 8: ["All those years it just went around. I never thought to wonder who'd stopped."], 9: ["I've left the coffee on, too. It's a long walk, from wherever."]},
	"Kit": {7: ["The books have started selling themselves. I heard one do a voice."], 8: ["New card. It's just the word HMM. It's sold out."], 9: ["Everybody wants a moon. I've only got the one, and it's a lamp, and it's four dollars."]},
	"Gil": {7: ["She did a lap of the lot this morning. She's getting very confident."], 8: ["I said, what do you want for your supper? And she rolled over. I'm putting that on the plaque."], 9: ["If anybody asks, she's on loan. Like a painting."]},
	"Dr. Lindqvist": {7: ["I have read the whole newspaper. I cried at the railways. This is not science, and I do not care."], 8: ["I sang. In my laboratory. The needle danced. I have put \"danced\" in the paper."], 9: ["The needle goes so softly now. I have lain down on the floor to be nearer to it. My neighbor has lain down also, and does not know why."]},
	"Lou": {7: ["Mesas have shuffled up a bit. There's room between them. Like when you move your coat off a seat."], 8: ["Found a new one, past the interstate. Grass was still coming back up. I'm not saying anything. I'm just saying."], 9: ["Fence is down. Feels better already."]},
	"Doris": {7: ["It's lovely drying weather. It's coming up out of the ground."], 8: ["I hung out in time to it. Hm hm hmm. Eleven sheets."], 9: ["I'm doing a very big pillowcase. I'm using the circus tent."]},
	"Pim": {7: ["I've had a letter from my reader. It says \"MORE GOOSE\". It took four people to carry."], 8: ["I'm doing an investigation. It's called WHO'S WALKING. I've got a map, and a sandwich."], 9: ["Somebody waved. I saw. I was up past my bedtime, so I can't say how I know."]},
	"Mavis": {7: ["Pardon? No, I heard you. I just like saying it."], 8: ["We're doing Thursdays. Me and Walt and the ice machine."], 9: ["You could hear it hum the gap, dear. It left a gap. For the other part."]},
	"Leon": {7: ["Ron wrote. It's just a drawing of a wall, and two fellows holding it."], 8: ["The pool's humming. I float there, and it goes right through my trunks."], 9: ["Night swim. By moonlight. By our moonlight."]},
	"Flo": {7: ["Been reading! Sat down, reading! I don't know who I am!"], 8: ["I've walked halfway. I looked at it. I came home for lunch. It was the best walk of my life."], 9: ["I waved back, you know. With both mittens."]},
	"Aldo": {7: ["I've put a deposit on a cloud. Don't tell my skin."], 8: ["Brian's asleep. He does it on my head. It's like a hat that loves you."], 9: ["She's on the bus! She's brought the umbrella! She says it's for Brian!"]},
	"June": {7: ["I've reviewed the book in my room. It's a telephone directory. Strong cast."], 8: ["The singing was ragged, under-rehearsed, and I had to go and stand outside. Eleven."], 9: ["The moon is a little to the left. I wouldn't change it."]},
	"Cal": {7: ["...zzz... page nine... zzz..."], 8: ["...hm hm hmmm... zzz... that's my grandma's..."], 9: ["...zzz... leave it on... zzz... they're just looking at the lake..."]},
	"Reggie": {7: ["Ivory. For mourning my old hat. It isn't dead. It's in Tulsa."], 8: ["I took the descant. One was asked to put it back."], 9: ["Tuesday. I'm to stay a week. They've got a sofa bed. I shall wear all of it."]},
	"Vera": {7: ["Nine pages. I keep picking it up, to see if it's still finished."], 8: ["She's in Nebraska. I didn't write that. I just know."], 9: ["\"And the light was still on.\" And then you went and did it. That's very forward of you."]},
	"Dotty": {7: ["Would you believe there's two o'clocks? One of them's in the afternoon!"], 8: ["The sheep did the high part. She's a natural."], 9: ["I'm staying up for the moon, dear. I'm staying up on purpose."]},
	"Imani": {7: ["The jelly's got a new bit. It just wobbles, and waits. It's all in the pause."], 8: ["You can't laugh and sing at the same time. I've checked. I've pulled a rib."], 9: ["There's another one. I said there was another one. I was joking!"]},
	"Sol": {7: ["There's a quarry I've heard about. You can only find it lying down."], 8: ["(whispering, then not) I don't know why I'm whispering. I've seen her!"], 9: ["She went off so proud. Did you see her corners? She'd had them ironed."]},
	"Burt": {7: ["Sandwich was fine. It was fine. I had to lie down after."], 8: ["I came in late on the second verse, and nobody minded. I've written to thank them."], 9: ["I got carried in from the car, once. I don't suppose anybody's ever carried that one in."]}}
