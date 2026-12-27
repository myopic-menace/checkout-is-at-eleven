class_name Week
extends RefCounted
## Days four to six: the big guest starts asking for things.

var g: Game
var s: Story
var chase: Chase
var _pill: Node3D


func steps() -> Array:
	var d := s.days
	var out: Array = [
		{"id": "after", "day": 4, "hour": 7.5, "spot": "bed", "goal": "Tell Maureen it wants a wake-up call", "sub": "Room 11 does. For eleven. It didn't say eleven what.", "at": "@Maureen", "start": d._morning.bind("Day four", "Low water"), "do": _four},
		{"id": "room4", "goal": "Clean Room 4", "sub": "On the short side. Bring a towel. Bring a boat.", "at": "door4", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("tide", "Low Tide")}]
	out += d._dream("tide")
	out += [
		{"id": "leon", "goal": "Ask Leon how far he got", "sub": "He's dry. You've never seen him dry.", "at": "@Leon", "cart": true, "day": 4, "hour": 11.0, "do": _leon},
		{"id": "room6", "goal": "Clean Room 6", "sub": "Please have your tickets ready. Again.", "at": "door6", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("train", "The Night Train")}]
	out += d._dream("train")
	out += [
		{"id": "dotty", "goal": "See Dotty in the daylight", "sub": "So she's got a whole face. You'd wondered.", "at": "@Dotty", "cart": true, "day": 4, "hour": 11.0, "do": _dotty},
		{"id": "doris", "goal": "Help Doris", "sub": "There's shouting in the laundry.", "at": "@Doris", "hour": 14.5, "do": _doris},
		{"id": "mittens", "goal": "Catch nine mittens", "sub": "Washer 2's had a litter.", "start": _mittens, "live": _catching, "bot": _nearest, "arrow": func() -> Vector3: return _nearest() + Vector3(0, 1.6, 0), "do": _mittened},
		{"id": "ninth", "goal": "Find the ninth mitten", "sub": "It wasn't running away. It was going somewhere.", "start": _patting, "at": "ninth", "verb": "Go and get it", "do": _ninth},
		{"id": "slip", "goal": "See what's come through the mail slot", "sub": "Otis has got it in the lobby. It brought the mail slot with it.", "at": "@Otis", "hour": 20.5, "start": big_card, "do": _slip},
		{"id": "glass", "goal": "Find a big enough glass", "sub": "Bev's got glasses.", "at": ["@Bev", "@Gil", "@Walt"], "chain": true, "goals": _next_glass, "hour": 20.5, "do": _glass},
		{"id": "water", "goal": "Fetch a glass of water", "sub": "For Room 11. It's number one on its list. You'd better ask the pool.", "at": "pool", "verb": "Fill it up", "start": _trolley, "do": _water},
		{"id": "sleep4", "goal": "Go to bed", "sub": "The glass is full. Gerald's watching it.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall4", "place": "hall", "goal": "Take it to Room 11", "sub": "Two hands. Don't run.", "at": "door11", "verb": "Leave it outside", "do": _hall4},
		# ------------------------------------------------ day five
		{"id": "five", "goal": "Tell Maureen about the water", "sub": "Room 11 drank all of it. It said thank you. It said it twice.", "at": "@Maureen", "day": 5, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day five", "Somebody was thirsty"), "do": _five},
		{"id": "room5b", "goal": "Clean Room 5", "sub": "Imani's moved in. You can hear her from the lobby.", "at": "door5", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("jelly", "Jelly Canyon")}]
	out += d._dream("jelly")
	out += [
		{"id": "imani", "goal": "Tell Imani the joke", "sub": "She's been holding her breath since you came out.", "at": "@Imani", "cart": true, "day": 5, "hour": 11.0, "do": _imani},
		{"id": "room7b", "goal": "Clean Room 7", "sub": "There's snow coming out from under the door.", "at": "door7", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("mountain", "Bedsheet Mountain")}]
	out += d._dream("mountain")
	out += [
		{"id": "flo", "goal": "Check on Flo", "sub": "She's sitting down. Somebody ought to look into it.", "at": "@Flo", "cart": true, "day": 5, "hour": 11.0, "do": _flo},
		{"id": "sol", "goal": "Find out what Sol's shouting about", "sub": "He's whispering, but he's doing it very loudly.", "at": "@Sol", "hour": 14.5, "do": _sol},
		{"id": "herd", "goal": "Herd the World's Largest Pillow home", "sub": "It'll go the other way from you. Get around behind it.", "start": _loose, "live": _herd, "bot": _behind, "arrow": func() -> Vector3: return (_pill.position * Vector3(1, 0, 1) if is_instance_valid(_pill) else Vector3.ZERO) + Vector3(0, 3.4, 0), "do": _herded},
		{"id": "corner", "goal": "Look at the next thing on the list", "sub": "Otis has it on the desk. Also on the floor, and up the wall.", "at": "@Otis", "hour": 20.0, "do": _corner},
		{"id": "tuckin", "goal": "Tuck in the valley", "sub": "You all live on the blanket. There's a corner loose, at the edge.", "at": "look", "verb": "Tuck it in", "start": _untucked, "do": _tuckin},
		{"id": "sleep5", "goal": "Go to bed", "sub": "You tucked the place in yourself. You know it's comfortable.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall5", "place": "hall", "goal": "Listen at Room 11", "sub": "It might be up. It's had a drink.", "at": "door11", "verb": "Listen", "do": _hall5},
		# ------------------------------------------------ day six
		{"id": "six", "goal": "Tell Maureen somebody's coming", "sub": "At eleven. It dropped off before it could say who.", "at": "@Maureen", "day": 6, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day six", "The good cups"), "do": _six},
		{"id": "room8", "goal": "Clean Room 8", "sub": "Applause. Then a buzzer. Then more applause.", "at": "door8", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("gameshow", "The Desert Game Show")}]
	out += d._dream("gameshow")
	out += [
		{"id": "burt", "goal": "Collect Burt's complaint", "sub": "He's written it down. It took him all morning.", "at": "@Burt", "cart": true, "day": 6, "hour": 11.0, "do": _burt},
		{"id": "room9b", "goal": "Clean Room 9", "sub": "June's in it. She's reviewed the door.", "at": "door9", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("roller", "Roller Valley")}]
	out += d._dream("roller")
	out += [
		{"id": "june", "goal": "Get June's verdict", "sub": "They've asked her to leave the pool. She was never in it.", "at": "@June", "cart": true, "day": 6, "hour": 11.0, "do": _june},
		{"id": "nell", "goal": "Help Nell with the phones", "sub": "They've all gone at once.", "at": "@Nell", "hour": 14.5, "do": _nell},
		{"id": "story", "goal": "Get a bedtime story", "sub": "It's for Room 11. Pim's got a printing press.", "at": "@Pim", "hour": 19.5, "do": _story},
		{"id": "sleep6", "goal": "Go to bed", "sub": "Take the paper.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall6", "place": "hall", "goal": "Read it to Room 11", "sub": "It's a hundred and eleven years. Start with the headline.", "at": "door11", "verb": "Sit down and read", "do": _hall6},
		{"id": "dawn7", "place": "hall", "goal": "Wake up", "sub": "You're in the hallway. It's morning in it.", "start": _asleep, "at": "towel", "verb": "Sit up", "do": _dawn},
	]
	out += s.later.steps()
	out += s.staff.steps()
	out += s.finale.steps()
	out += [
		{"id": "rest", "day": Days.DONE, "hour": 9.0, "spot": "bed", "goal": "Do the rounds", "sub": "Any room, in any order. Your bed's there when you've had enough.", "cart": true, "stay": true, "start": s.rounds.morning, "do": s.rounds.use}]
	return out


func _asleep() -> void:
	var p: Place = g.place
	g.you.pose = "ground"
	if p.things.has("towel"): return
	var sun := Kit.lamp(Vector3(Hallway.MID - 0.4, 3.4, Hallway.END + 4.0), Color("fff0c8"), 9.0, 7.0) # and nowhere for it to be coming from
	p.add_child(sun)
	p.put("hw_towel", Hallway.MID - 0.6, Hallway.END + 1.7, 20, {}, {"id": "towel", "name": "Something over you", "look": "It's a towel. You're under some of it.", "free": true, "reach": 60.0})


## Who's still asleep, and who's come out to say how it went.
func guests(here: Dictionary) -> void:
	var st: String = G.step_id
	if st in ["after", "room4"]: here.Leon = []
	if st in ["after", "room4", "leon", "room6"]: here.Dotty = []
	if st in ["five", "room5b"]: here.Imani = []
	if st in ["five", "room5b", "imani", "room7b"]: here.Flo = []
	if st in ["six", "room8"]: here.Burt = []
	if st in ["six", "room8", "burt", "room9b"]: here.June = []
	if G.day == 5 and s.town.part() == "eve": here.Flo = [46.8, 34.0, 40, "ground"] # for ten minutes. Eleven, now
	match st:
		"leon": here.Leon = [16.0, 17.4, 60]
		"dotty": here.Dotty = [20.6, 15.6, 30]
		"imani": here.Imani = [17.0, 15.6, 30]
		"flo": here.Flo = [26.4, 15.8, 30, "ground"]
		"sol": here.Sol = [40.0, 45.4, 0]
		"tuckin": here.Walt = [90.2, 29.4, 80]
		"burt": here.Burt = [30.0, 15.6, 30]
		"june": here.June = [35.4, 15.8, 30]


func tick(_dt: float) -> void:
	if g.place and g.place.things.has("bigpillow") and G.place == "town":
		var lent := on_loan()
		var out := (G.step_id == "herd" and not _settled) or G.step_id == "sol" or lent
		var n: Node3D = g.place.things["bigpillow"].node
		if n.visible == out:
			n.visible = not out
			_plinth(out)
			g.place.things["bigpillow"].look = "WORLD'S LARGEST PILLOW, it says. ON LOAN. There's a dent in the stone. It's still warm." if lent else "The plinth says WORLD'S LARGEST PILLOW. There's no pillow on it. There are some feathers, and a feeling." if out else BIG


var _settled := false # home, and there's still something to say about it
var _stone: Node3D

## What she's usually on, by itself.
func _plinth(out: bool) -> void:
	if is_instance_valid(_stone): _stone.queue_free()
	_stone = null
	if not out: return
	var n: Node3D = g.place.things["bigpillow"].node
	_stone = Kit.prop("d_pillow", {"bare": true})
	n.get_parent().add_child(_stone)
	_stone.transform = n.transform


## She's down the hall from the ninth night on. If somebody's little job needs her, she's popped home for it.
func on_loan() -> bool:
	return (G.day > 9 or s.past("lead")) and G.day < 16 and not s.favors.going().any(func(f: Favor) -> bool: return "bigpillow" in f.left() and not f.waiting())


const BIG := "WORLD'S LARGEST PILLOW, it says. Somebody has written \"known\" in between, very small."


# ---------------------------------------------------------------- day four

func _four(_id: String) -> void:
	await g.talk([["Maureen", "You've been in there. In 11. I can tell, you've got a look. My mother had it."], ["You", "It wants a wake-up call. For eleven."], ["Maureen", "Eleven when?"], ["You", "It didn't say."], ["Maureen", "...Then we've got till it does."], ["You", "There's writing on the wall down there. It's signed C."], "She puts the top back on her pen. She does it twice.", ["Maureen", "That'll be Constance."], ["You", "Was Constance the last housekeeper?"], ["Maureen", "We don't discuss Constance."],
		["Maureen", "I'll tell you what we do. We do the beds. Nothing bad ever happened to anybody while the beds were being done."], ["Maureen", "Leon's not been out for his swim, and there's sand coming under his door. Room 4. Then there's Dotty."]])


func _leon(_id: String) -> void:
	await g.talk([["Leon", "I've only done the one lap today. I got to the end and there was a fellow there, so I asked him how he was."], ["You", "And how was he?"], ["Leon", "He's got a bad knee! His name's Ron! I've been swimming past Ron all week!"], ["Leon", "This was in the sink. I think it's mine, but it's got you in it. You're very small. You're on a table, running."]])
	g.give("globe_tide")
	g.tip(9.5)
	g.postcard()
	await g.talk([["Leon", "Who was the big chair for? I keep thinking about it. I'd have liked them to come."]])


func _dotty(_id: String) -> void:
	await g.talk([["Dotty", "Look, dear. No mask."], ["You", "How is it?"], ["Dotty", "It's bright. There's such a lot of it. Has that mesa always been there?"], ["You", "It moves about a bit."], ["Dotty", "I shall stay up and watch it, then. I've got sheep to do it with me."]])
	g.give("globe_train")
	g.tip(11.11)
	g.postcard()
	await g.talk([["Dotty", "The lamb said to tell you something. It said there's somebody who's been lying there since long before it was born, and they've never been counted either."]])


func _doris(_id: String) -> void:
	await g.talk([["Doris", "It's Washer 2. It's been rumbling since Monday, and I said to Walt, that's not a bearing, that's a tummy."], ["Walt", "It's a bearing."], "Washer 2 goes clunk. The door swings open.", "It's mittens. It's nine very new mittens, blinking.", ["Doris", "Ohhh."], ["Walt", "...That's not a bearing."]] if g.place.folk.has("Walt") else
		[["Doris", "It's Washer 2. It's been rumbling since Monday, and I said, that's not a bearing, that's a tummy."], "Washer 2 goes clunk. The door swings open.", "It's mittens. It's nine very new mittens, blinking.", ["Doris", "Ohhh."]])
	await g.talk([["Doris", "Shut the door! Shut the d..."], "They've gone. They've gone between your feet."])


func _mittens() -> void:
	if chase and not chase.left.is_empty() and is_instance_valid(chase.left[0][0]): return
	chase = Chase.on(g, "Catch nine mittens", [Vector3(64, 0, 21), Vector3(60, 0, 22), Vector3(70, 0, 22), Vector3(54, 0, 22), Vector3(52, 0, 27), Vector3(44, 0, 26), Vector3(38, 0, 22), Vector3(46, 0, 32)],
		func(i: int, at: Vector3) -> Node3D:
			var n: Node3D = s.town.add("d_mitten", at.x, at.z, i * 40, {"face": 1, "c": ["c8303a", "3a7ab0", "e0a030"][i % 3]}, {"s": 0.55})
			n.set_meta("always", true)
			return n,
		["It's warm. It's holding my thumb.", "Got you. You're a left.", "In the basket. No biting.", "It waved. It's all it can do.", "That one was halfway to being a glove.", "Don't look at me like that. You've got button eyes.", "They were all going the same way.", "That's eight. That's four pairs. There were nine."], 3.8)
	chase.all = 9
	_patting()


## The ninth one never ran. It's got somewhere to be.
func _patting() -> void:
	if s.town.p.things.has("ninth"): return
	var n: Node3D = s.town.add("d_mitten", WARM.x, WARM.z, 180, {"face": 1, "c": "c8303a"}, {"s": 0.55, "id": "ninth", "name": "The ninth mitten", "look": "It's patting the wall. It hasn't noticed you.", "free": true})
	n.set_meta("always", true)
	var t := n.create_tween().set_loops()
	for i in 3:
		t.tween_property(n, "rotation:x", -0.3, 0.12)
		t.tween_property(n, "rotation:x", 0.0, 0.22)
	t.tween_interval(0.9)


func _nearest() -> Vector3: return chase.nearest() if chase else g.you.position
func _catching(dt: float) -> bool: return chase != null and chase.tick(dt)


func _mittened(_id: String) -> void:
	await g.talk(["That's eight. You've got them in a pillowcase. It's purring."])


const WARM := Vector3(42.5, 0, 13.7) # the bit of wall between 10 and 12


func _ninth(_id: String) -> void:
	g.cam(Vector3(WARM.x, 0.2, WARM.z + 0.6), 8.0 * Settings.near)
	await g.talk(["It isn't hiding. It's standing at the bit of wall between 10 and 12, and it's patting it. Pat. Pat. Pat.", "It's the way you'd pat somebody who couldn't get off.", ["You", "Come on. There's a pillowcase."], "It shakes its head. It's all head. It shakes all of it.", "You put your hand on the wall, next to it. It's warm. And then, low down, there's one place that isn't."])
	Sound.play("thud", -10.0, 0.5)
	g.stage.shake = 0.15
	if s.town.p.things.has("ninth"):
		var n: Node3D = s.town.p.things["ninth"].node
		s.town.p.things.erase("ninth")
		var t := n.create_tween()
		t.tween_property(n, "position:z", WARM.z - 1.6, 0.9)
		t.tween_callback(n.queue_free)
	await g.wait(1.0 if g.robot == null else 0.0)
	await g.talk(["When you look around, there isn't a mitten.", "There isn't a hole, either. There's a bit of red wool, sticking out of the paint. It goes in, like spaghetti."])
	g.cam_back()
	g.tip(4.0)
	await g.talk(["You take the other eight back to the laundry."])
	await g.whisk(Vector3(68.4, 0, 12.6))
	await s.town.company.come("Doris")
	await g.talk([["Doris", "They'll all go to good homes. I've had a call from a snowman. ...Where's the little one?"], ["You", "It went in the wall."], ["Doris", "...Well. Whoever that's for, dear, they must have cold hands."],
		["Doris", "There's always the one over, isn't there? I do worry about odd ones."], ["Doris", "If you find any odd socks in those dreams, you bring them to me. I've got the other halves. I've got a drawer. I've got a drawer that sighs."]])


## It's the size of a rug. It's trying to take up less room.
func big_card() -> void:
	if s.town.p.things.has("bigcard"): return
	s.town.add("hw_card", 56.6, 15.7, 0, {}, {"id": "bigcard", "name": "A card", "look": "The pencil's gone right through in places. Somebody's been trying very hard to be neat.", "free": true}).set_meta("always", true)


func _slip(_id: String) -> void:
	await g.talk([["Otis", "So I was here, having my coffee, and the mail slot went. And I don't mean it rattled. I mean it went."], "There's a card on the lobby floor. It's got its corners up the walls. It's written in very careful pencil, each letter as long as your arm.",
		"\"DEAR HOUSEKEEPING.\"", "\"SORRY TO BE A NUISANCE. I CAN'T QUITE GET OFF. THERE ARE ELEVEN THINGS. THEY'RE ONLY SMALL.\"", "\"1. A GLASS OF WATER.\"", "The rest is folded under. It's holding the fold down with something. You think it's shy.", ["Otis", "Eleven things."], ["You", "It's room service, Otis. We're a motel."], ["Otis", "We do not do room service."], ["You", "We do now."],
		["Otis", "...How big a glass?"]])
	G.done("list")


func _glass(id: String) -> void:
	match id:
		"@Bev":
			await g.talk([["You", "Have you got a big glass?"], ["Bev", "How big, hon?"], ["You", "How big have you got?"], "She looks at you. She looks at the fish tank, by the coffee.", ["Bev", "That's Gerald's."], "Gerald's a goldfish. He looks at you too.", ["You", "It's for Room 11. It's thirsty."], ["Bev", "...Twenty-six years I've been pouring coffee on top of that poor thing's head."], "She holds a coffee cup up to the glass, for Gerald. Gerald goes and stands at the back.", ["Bev", "He says he's going with it. You tell them, hon. He's not a garnish."]])
			if not G.did("glass:@Gil"): await g.talk([["Bev", "It won't go far, though, will it? Not in something that size. Try Gil, hon. He's got half a teapot. He won't have told you that it's half."]])
		"@Gil":
			await g.talk([["Gil", "Twelve dollars."], ["You", "You don't know what I want yet."], ["Gil", "World's Largest Teapot, 1962. I've only got the lid. The teapot's in court."], ["You", "If you turned it over, it'd be a bowl."], ["Gil", "It's not a bowl. It's a..."], "He turns it over.", ["Gil", "...It's the WORLD'S LARGEST SAUCER."],
				["Gil", "Take it! Take it, it's on loan! I've got to go and do a sign!"]])
			if not G.did("glass:@Walt"):
				await _walt_comes()
				await _glass("@Walt")
				G.done("glass:@Walt")
		"@Walt":
			await g.talk([["Walt", "Where's the leak?"], ["You", "It isn't a leak. Somebody wants a drink of water."], "He doesn't ask who. He goes and gets a bucket. He looks at it. He goes and gets the other one.", ["Walt", "There's a noise in the pipes here, nights. I've had every one of them out. It's like somebody swallowing, only there's nothing there."],
				["Walt", "I've always put down \"air\"."], ["Walt", "That's my good bucket. That's my other good bucket. You tell them, there's plenty."]])
	Sound.play("chime", -6.0)


func _next_glass(id: String) -> Array:
	return {"@Gil": ["Ask Gil about his teapot", "Gerald's tank is big. It isn't that big."], "@Walt": ["Ask Walt for a bucket", "Two. Ask him for two."]}.get(id, ["Find a big enough glass", "Try Bev. She's got glasses. She's got nothing but glasses."])


## He's heard that somebody's going around asking for something to put water in.
func _walt_comes() -> void:
	var w := s.town.p.person("Walt", 52.4, 41.0, 270)
	g.cam(w)
	Sound.play("clunk", -8.0, 1.2)
	await g.walk(w, s.town.p.nearest_free(g.you.position + Vector3(2.0, 0, 0.4)), 4.2)
	if not is_instance_valid(w): return
	w.face_to(g.you.position)
	g.you.face_to(w.position)
	s.town.p.things["@Walt"].at = w.position
	g.cam_back()


func _trolley() -> void:
	if s.town.p.things.has("trolley"): return
	s.town.tank(false)
	s.town.add("hw_tank", 34.6, 24.8, 90, {}, {"id": "trolley", "name": "Three sorts of glass", "look": "Gerald's doing laps. He's checking the edges.", "free": true}).set_meta("always", true)


func _water(_id: String) -> void:
	Sound.play("splash")
	await g.talk(["It's a fish tank, two good buckets, and the lid off the World's Largest Teapot. Bev's lent you the cake cart. Gerald's supervising.", "You fill all of it. The pool goes down. The pool comes up again. It seems to want to help.", ["Leon", "Is that for the big chair?"], ["You", "I think it might be."], ["Leon", "Take my towel, then. In case it spills."]])


func _hall4(_id: String) -> void:
	await g.talk([func() -> void: Sound.play("thump", -12.0, 0.8), "You put it down outside Room 11. All of it. You knock, once, and step back.", "The door opens. Just enough."])
	var f: Node3D = g.place.put("hw_fingertip", Hallway.MID, Hallway.END + 0.2, 0, {}, {"free": true})
	f.scale.z = 0.05
	f.create_tween().tween_property(f, "scale:z", 1.0, 1.6 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	await g.talk(["It isn't a hand. It's the end of one finger. It's got a very clean nail, as wide as a door."])
	await g.talk(["And right on the tip of it, like a hat on a mountain, there's a very small red mitten."])
	Sound.play("splash", -4.0, 0.5)
	f.create_tween().tween_property(f, "scale:z", 0.02, 1.6 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	await g.talk(["Glug.", "...", "Then all the buckets come back out, in a row, upside down, the way you'd leave them to drain.", "The fish tank comes last. It's the right way up. It's been left an inch in it, for Gerald. He's got the look of somebody who's been to sea.", ["Room 11", "...thank you..."], ["Room 11", "...what a lot of trouble you've gone to..."], ["You", "It's no trouble."], ["Room 11", "...oh..."], "It's a very small \"oh\", for something that size."])
	await s.days._wake()


# ---------------------------------------------------------------- day five

func _five(_id: String) -> void:
	await g.talk([["Maureen", "The pool's an inch down, and there's a ring around the valley. Pim's measured it. What did you do?"], ["You", "I took it a glass of water."], ["Maureen", "You took it..."], ["Maureen", "Four generations. Lullabies in the jukebox, milk down the drains. Nobody opens a window without asking me."], ["Maureen", "And nobody ever took it a glass of water?"],
		["You", "Did anybody ask?"], ["Maureen", "..."], ["Maureen", "Room 5. Imani. She's been laughing since two, and the wall's going in and out. Then Flo's in 7, and she's let the weather in."]])


func _imani(_id: String) -> void:
	await g.talk([["Imani", "Well? Well? What did it say?"], "You tell her. All of it, from the big fellow to the end.", ["Imani", "..."], ["Imani", "That's terrible."], ["Imani", "That's the worst... he lies down... and he... ha! HAHAHA! Oh no! Oh it's got into me!"]])
	g.give("globe_jelly")
	g.tip(8.0)
	g.postcard()
	await g.talk([["Imani", "(wiping her eyes) You know, it had been told that joke by somebody lonely. You can tell. They do the voices."]])


func _flo(_id: String) -> void:
	await g.talk([["Flo", "I'm sitting down! Look at me! I've been sitting here ten minutes!"], ["You", "What's it like?"], ["Flo", "Awful! I love it! There's a bird!"]])
	g.give("globe_mountain")
	g.tip(6.75)
	g.postcard()
	await g.talk([["Flo", "Here's a funny thing, though. When I was up there, the shape of it... I know that shape. I've been looking at it all week. It's that mesa. It's somebody's knees, isn't it?"], ["You", "...I'd go and sit down, Flo."], ["Flo", "I am sitting down."]])
	G.hour = 14.0


func _sol(_id: String) -> void:
	await g.talk([["Sol", "(whispering) Nobody move. Nobody move."], ["Gil", "It's gone! My pillow! It's got a plaque!"], ["Sol", "(whispering) It hasn't gone. It's grazing."], _grazing, "In the road there's a pillow the size of a bus. It's eating the grass along the edge of the asphalt, very slowly, corner by corner.", g.cam_back,
		["Sol", "Forty years I've waited for this. The Great Plains Bolster. They were supposed to have died out with the feather bed."], ["Gil", "I bought it in Ohio!"], ["Sol", "They migrate. They get a feeling. Something's restless under there, and they come to settle it."], ["Sol", "She'll run from you, but she won't run far. Get around behind, and walk her home."]])


## There she is, down the road, before anybody's asked to go after her.
func _grazing() -> void:
	_loose()
	g.cam(_pill.position + Vector3(0, 1.0, 0), 16.0)


func _loose() -> void:
	_settled = false
	if is_instance_valid(_pill): return
	_pill = s.town.add("d_hugepillow", 62.0, 41.0, 30, {"tilt": 0.0, "roll": 0.0}, {"s": 0.3})
	_pill.set_meta("always", true)


func _home() -> Vector3: return Vector3(38.0, 0, 44.6)


func _behind() -> Vector3:
	if not is_instance_valid(_pill): return g.you.position
	var at := _pill.position * Vector3(1, 0, 1)
	return at + (at - _home()).normalized() * 1.6


func _herd(dt: float) -> bool:
	if not is_instance_valid(_pill): return false
	var at := _pill.position * Vector3(1, 0, 1)
	var d := at - g.you.position * Vector3(1, 0, 1)
	var pace := 0.0
	if d.length() < 5.0:
		pace = (5.0 - d.length()) * 1.5
		var go := d.normalized()
		var home := (_home() - at)
		if go.dot(home.normalized()) > 0.2: go = go.lerp(home.normalized(), 0.65).normalized() # she knows the way, really
		var to := at + go * pace * dt
		to = Vector3(clampf(to.x, 14, 90), 0, clampf(to.z, 38.6, 47.0))
		if not g.place.hits(to, 0.9): at = to
		else:
			to = at + Vector3(go.x, 0, 0).normalized() * pace * dt
			at = Vector3(clampf(to.x, 14, 90), 0, clampf(move_toward(at.z, 41.0, dt * 2.0), 38.6, 47.0))
		_pill.rotation.y = lerp_angle(_pill.rotation.y, atan2(go.x, go.z) + PI / 2, dt * 3.0)
		if pace > 2.0 and randf() < dt: Sound.play("rustle", -8.0, 0.7)
	_pill.position = Vector3(at.x, absf(sin(Time.get_ticks_msec() * 0.006)) * 0.25 * clampf(pace, 0.1, 1.0), at.z)
	return at.distance_to(_home()) < 4.0


func _herded(_id: String) -> void:
	if is_instance_valid(_pill): _pill.queue_free()
	_pill = null
	Sound.play("land")
	_settled = true
	g.tip(12.0)
	var on: Node3D = g.place.things["bigpillow"].node
	g.cam(on.position + Vector3(0, 1.0, 0), 16.0)
	if g.robot == null:
		var tw := on.create_tween().set_trans(Tween.TRANS_SINE)
		for i in 3: tw.tween_property(on, "scale", Vector3(1.06, 0.86, 1.06), 0.22); tw.tween_property(on, "scale", Vector3.ONE, 0.3)
	await g.talk(["She stops. She looks at the plinth. She goes around on it three times, and lies down, and there's a noise like a sofa being sat on by a choir.", g.cam_back, ["Sol", "(whispering) Did you see her? Did you see her corners?"], ["Gil", "...I'm going to need a bigger plaque. I'm going to need \"LIVE\"."], ["Sol", "Something settled. Down there. Did you feel it? She knew. They always know."]])


func _corner(_id: String) -> void:
	await g.talk([["Otis", "It's checked it off. Look. Number one. It's drawn a little glass."], "\"2. COULD SOMEBODY DO THE CORNER BY MY FOOT. THERE'S A DRAFT.\"", ["You", "The corner of what?"], "Otis turns the lamp around and points it out of the window. Past the diner, past the shop. The edge.", ["Otis", "I was a night clerk in Phoenix. It was just drunks."]])


var _flap: Node3D

func _untucked() -> void:
	if is_instance_valid(_flap): return
	_flap = Kit.prop("hw_flap", {})
	s.town.p.add_child(_flap)
	_flap.position = Vector3(93.6, -0.1, 27.0)
	_flap.rotation_degrees.z = -58.0
	var tw := _flap.create_tween().set_loops()
	for q: Array in [[-38.0, 0.9], [-62.0, 0.7], [-50.0, 0.5], [-66.0, 1.1]]: tw.tween_property(_flap, "rotation_degrees:z", q[0], q[1]).set_trans(Tween.TRANS_SINE)
	_flap.set_meta("flapping", tw)


## Up it comes, level, and then in, underneath the rest.
func _goes_in() -> void:
	if not is_instance_valid(_flap): return
	var tw := _flap.create_tween()
	tw.tween_property(_flap, "rotation_degrees:z", 0.0, 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_flap, "position", Vector3(84.0, -4.2, 27.0), 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	_flap.queue_free()


func _tuckin(_id: String) -> void:
	g.cam(Vector3(93, -2, 27), 26.0)
	await g.talk(["It's flapping. You've always thought it was the flag.", "An acre of ground, with pines on it, has come untucked at one corner and is hanging down into the Gap.",
		"Walt's here. He's got a mouthful of clothespins.", ["Walt", "I do this every night. It works loose. I thought it was a tarp."], ["You", "It's got trees on it, Walt."], ["Walt", "...I thought it was a good tarp."], ["Lou", "I've waved at it. I thought it was waving at me."], ["You", "It says it's by its foot."], "Walt looks at where he's been leaning. He takes his elbow off it. \"Pardon me,\" he says.",
		"Well. You've done smaller. You've done ones with people from Ohio in them."])
	_untucked()
	(_flap.get_meta("flapping") as Tween).kill()
	await g.play(Acre.new({"flap": _flap}))
	await _goes_in()
	g.stage.shake = 0.8
	Sound.play("boom", -8.0, 0.6)
	await g.talk(["It goes in, pines and all, with a noise like a train going over a hill.", "The draft stops. You hadn't known there was one. All over town, people take their cardigans off.", ["Walt", "You tucked it. ...All these years I've been pinning that up."], "He's still holding a clothespin. He looks at it. He clips it on his own cuff, where there's a draft.", "Way down in the Gap, something wriggles its toes."])
	g.cam_back()


func _hall5(_id: String) -> void:
	await g.talk(["In. Out. In. It's slower than it was.", ["Room 11", "...is that you..."], ["You", "It's only me."], ["Room 11", "...they're never usually awake when I am. it's always shh. shh shh shh..."], ["Room 11", "...i thought everybody must be very tired..."], ["You", "They thought you were."], ["Room 11", "...i am..."],
		["Room 11", "...but i'm meant to be up. i said i'd be up. somebody's coming for me at eleven..."], ["You", "Who is?"], "In.", "Out."])
	s.days.hallway.settle()
	await g.talk(["It's gone. It went in the middle of a word. You sit there a bit longer, in case it wants anything."])
	await s.days._wake()


# ---------------------------------------------------------------- day six

func _six(_id: String) -> void:
	await g.talk([["You", "It isn't just waking up, Maureen. Somebody's coming to collect it. At eleven."], ["Maureen", "Who's coming?"], ["You", "It fell asleep."], ["Maureen", "Something that size has got a friend?"], s.town.company.sit.bind("Maureen"), _no_glasses, "She sits down. She takes her glasses off, and cleans them, and forgets to put them back on.",
		["Maureen", "My great-grandmother's book. Ada, she was. First one on the desk. There's a line in it nobody could ever make out. \"One guest. The other to follow.\""], ["Maureen", "I thought it was luggage."], ["Maureen", "...Burt's in 8. He's applauding. Then June's in 9, and she's asked me for the word for \"fun\"."]])


func _no_glasses() -> void:
	var f: Person = s.town.p.folk.get("Maureen")
	if f == null: return
	var l := f.look.duplicate()
	l.erase("glasses")
	f.wear(l)


func _burt(_id: String) -> void:
	await g.talk([["Burt", "I've written you a letter."], "It says: \"Dear Sir or Madam. No complaints. Yours, B.\"", ["Burt", "Took me all morning. I had to keep crossing bits out."], ["Burt", "I called my dad. He's eighty-eight. I said, did you know? When I was asleep in the car? He said, \"Son, you weighed a ton and your eyelids were going a mile a minute.\""], ["Burt", "He knew."]])
	g.give("globe_gameshow")
	g.tip(11.0)
	g.postcard()
	await g.talk([["Burt", "And I'll tell you what. That eye, behind the blue one? It was only pretending, too."]])


func _june(_id: String) -> void:
	await g.talk([["June", "I've been asked to leave the pool. I was skating around it."], ["You", "What did you give it?"], ["June", "Eleven. I'm giving everything eleven. It's saving a great deal of time."]])
	g.give("globe_roller")
	g.tip(11.0)
	g.postcard()
	await g.talk([["June", "I telephoned the church hall, about a cup. It's been on the shelf for fifty years. They've been keeping the teabags in it. I said, leave them in."], ["June", "Those skates. The big ones. They'd been taken off very neatly, side by side, the way you'd leave them if you were only stopping for a minute."]])
	G.hour = 14.0


func _nell(_id: String) -> void:
	await g.talk([["Nell", "Every line in the valley's lit! They're all half asleep, and they're all saying the same thing! Can you do a switchboard?"], ["You", "I've done one in a forest."], ["Nell", "Then sit down, sugar."]])
	await g.play(Small.Board.new({"to": ["The diner", "Washer 2", "The Yawner, news desk", "The gift shop", "Dr. Lindqvist"], "calls": [
		["Hello, I'd like to report that everything's lovely. It's making me nervous.", 2, "\"HOLD THE FRONT PAGE!\" says Pim. \"There isn't anything else on it!\""], ["I'm awfully sorry, I dreamed I was a pie, and I'd like to know how I turned out.", 0, "\"Golden, hon,\" says Bev. \"You were golden.\""],
		["My mitten's come home, and it's brought a friend.", 1, "(happy sloshing)"], ["My snow globe's snowing upwards.", 3, "\"That's a feature,\" says Kit. \"That's two dollars more.\""], ["In. Out. In. Out. I'm not a person, I'm a floor.", 4, "\"FINALLY,\" says Dr. Lindqvist. \"A primary source.\""]],
		"wrong": ["\"We don't do that before six, hon.\"", "(angry sloshing)", "\"Is it news? Is it a goose?\"", "\"Have you tried shaking it?\"", "\"That is very interesting, but it is not science.\""]}))
	await g.talk([["Nell", "That's everything. No. There's one more."], "The last light's the one that isn't labeled. Nell looks at you. You pick it up.", ["Room 11", "...hello. it's only me. i don't want to be a bother..."], ["Room 11", "...number three. could somebody tell me how it all turned out. i dropped off in the middle..."], ["You", "The middle of what?"], ["Room 11", "...everything..."]])


func _story(_id: String) -> void:
	await g.talk([["Pim", "You want me to write down everything? Since 1911?"], ["You", "Just how it turned out. For somebody who's missed it."], ["Pim", "How long have I got?"], ["You", "Till bedtime."], ["Pim", "...I've been waiting for this. I've been waiting for this since I could hold a pencil."]])
	var i := await g.ask("Pim", "I need a headline. You've got to start with the headline. How did it all turn out?", ["PEOPLE MOSTLY KIND, STUDY FINDS.", "STILL HERE. STILL ARGUING ABOUT PIE.", "SO MUCH HAPPENED. YOU'D HAVE LOVED IT.", "NOBODY KNOWS. ISN'T IT EXCITING?"])
	G.flags["headline"] = i
	Sound.play("stamp")
	await g.talk([["Pim", "Oh, that's good. That's a front page. Give me an hour. Give me all the paper in the building."]])
	await g.ui.fade(1.0, 0.6)
	G.hour = maxf(G.hour, 20.5)
	var here: Vector3 = s.town.p.folk["Pim"].position if s.town.p.folk.has("Pim") else g.you.position
	var sheets: Array = []
	for q: Array in [["hw_news", 0.6, -2.6, 20, 1.5], ["hw_bits", -2.6, -0.6, 0, 1.0], ["hw_bits", 2.4, 0.4, 130, 1.0], ["hw_bits", 0.2, 2.2, 250, 1.0]]:
		var n := Kit.prop(q[0], {})
		s.town.p.add_child(n)
		n.position = Vector3(here.x + q[1], 0.02, here.z + q[2])
		n.rotation_degrees.y = q[3]
		n.scale = Vector3.ONE * q[4]
		sheets.append(n)
	Sound.play("paper")
	await g.ui.fade(0.0, 0.6)
	await g.talk(["It's a hundred and eleven years, on both sides, in crayon where the ink ran out. There's a weather map. There's a cartoon about a goose.", ["Pim", "I did the moon landing twice. The second time I got a better quote."]])
	await g.ui.fade(1.0, 0.3)
	for n: Node3D in sheets: n.queue_free()
	Sound.play("paper")
	await g.ui.fade(0.0, 0.3)


func _hall6(_id: String) -> void:
	var h: String = ["\"People mostly kind, study finds.\"", "\"Still here. Still arguing about pie.\"", "\"So much happened. You'd have loved it.\"", "\"Nobody knows. Isn't it exciting?\""][int(G.flags.get("headline", 0)) % 4]
	s.days.hallway.settle(true)
	await g.talk(["You sit down with your back against the door. It's warm. It gives a little, like a mattress.", ["You", "%s" % h], ["Room 11", "...oh, good..."], "You read all of it. The wars, quite fast. The moon landing twice. It wants to know about the dogs. It wants to know if they ever finished the railway.", "It laughs at the goose. All the lights in the hall swing.",
		["Room 11", "...and did they wait for me?"], ["You", "Who?"], ["Room 11", "...the other one. we were walking. i said, i'll just shut my eyes a minute, you go on ahead, i'll be up at eleven. and they said, all right. they said, don't be long..."], ["Room 11", "...how long have i been?"], "It's a hundred and some years. You don't know how to say it. You look down at the paper.", ["You", "Not long."], ["Room 11", "..."], ["Room 11", "...you're very kind..."]])
	Sound.play("sleep", 0.0, 0.6)
	await g.talk(["In.", "Out.", "And a long, long way off, so far that it might only be weather, past the mesas, past the end of the map, something else breathes in."])
	await g.ui.fade(1.0, 1.4)
	Sound.music("")
	await g.ui.title("Checkout", "Is at Eleven", 0.05 if g.robot else 3.0, Art.pic("view-corridor"))


## You only shut your eyes for a minute. (It's where day seven starts.)
func _dawn(_id: String) -> void:
	g.place.remove("towel")
	await g.talk(["You only shut your eyes for a minute.", "It's morning. You can tell, because the carpet's got sun on it, and there's nowhere for it to be coming from.", "There's something over you. It's a towel. It's an ordinary towel, out of this motel, and it's covering one knee and your left ear.", "Whoever tucked you in did it with the end of one finger.",
		["You", "...Is this mine?"], ["Room 11", "...oh, you're up. no, it's an old one. it was left behind. i didn't like to wake you..."], "There's a C on it, in pencil. You try to give it back. You push it under the door, and it stops halfway. There's somebody on the other end."])
	await g.play(Tugs.new({}))
	await g.talk([["Room 11", "...that was fun. the last one never woke up in time for that..."], ["You", "What last one?"], ["Room 11", "...they came in with the towel. they said, i'll just sit with you for five minutes, so you're not on your own. wasn't that nice?..."],
		["Room 11", "...and i yawned. i didn't mean to. and then they were breathing just like me..."], "You think about a pencil, going down a wall.", ["You", "Where are they now?"], ["Room 11", "...oh, i put them out. somewhere they'd be comfy. i put them down on a n..."], "In.", "Out.",
		["You", "On a N?"], "It's gone off again. A nail? A nest? A nun?"])
	G.done("last_one")
	g.you.pose = "stand"
	await g.talk(["It took you a long time to get down here last night. It's eleven steps back."])
	G.day = 7
	G.hour = 7.5
	await g.go("town", "bed", 20.0)


# ---------------------------------------------------------------- the paper, and what they all say

func news() -> Array:
	return {4: ["THE YAWNER. Two for a dime. Or one, twice.", "SEA FOUND IN ROOM 4, LOST AGAIN, FOUND AGAIN.", "MAUREEN HAS A THINK. Witnesses describe it as \"quiet\"."] + ([] if not G.flags.has("whogone") else ["LAST HOUSEKEEPER: \"%s\" Says NEW housekeeper, who ought to know." % Days.THEORIES[int(G.flags.whogone) - 1]]) + [ "Lost: sea. Found: sea."],
		5: ["THE YAWNER. Slightly damp.", "WHO DRANK THE POOL?", "Police have a suspect. We don't have police. Lou has a suspect. Lou won't say.", "Weather: a ring around the valley, like on a bath."],
		6: ["THE YAWNER. Cardigan number.", "DRAFT STOPS AFTER 111 YEARS.", "PILLOW FOUND GRAZING: \"SHE HAD LOVELY CORNERS,\" SAYS MAN.", "Letters: \"Sir, no complaints.\" B., Room 8. (We've had this framed.)"]}.get(G.day, ["THE YAWNER. Today's number.", ["ROOMS CLEANED, SAYS CART.", "GOOSE UPDATE: STILL A GOOSE.", "GUEST DREAMS SAME DREAM, BUT DIFFERENT, BUT SAME.", "MAN HAS NICE TIME. FULL STORY, PAGES 2 TO 9.", "ALL QUIET. TOO QUIET. NO, JUST QUIET."][int(G.flags.get("rested", 0)) % 5], "Weather: %s." % ["pillowy", "mostly hills", "a small amount of everything", "the usual breathing"][int(G.flags.get("rested", 0)) % 4]])


const TALK := {
	"Maureen": {4: ["Have a cookie. I'm having a think. I haven't had one since my wedding.", "It said please. Nobody's said please since the ice machine went in."], 5: ["A glass of water. I could kick myself. I'd need somebody to hold my cardigan."], 6: ["I got the good cups out. There's one that's always been too big. I thought it was a planter."]},
	"Otis": {4: ["I slept! I slept all day! Somebody else dreamed for me!"], 5: ["It's got lovely handwriting. You just have to stand on the roof."], 6: ["I read it the shipping news last night, through the vent. It said \"ooh\"."]},
	"Nell": {4: ["Someone called for Room 11. A long way off. The line was all wind.", "I said they were asleep. It said, \"Still?\""], 5: ["It's a new booking. No name. Under \"arriving\", it says \"presently\".", "It wants a double. I said, we only have the one big bed, and somebody's in it."], 6: ["My hair's gone flat on one side. That's not me. That's a change in the air."]},
	"Walt": {4: ["That's not a bearing. I've been in washers thirty years. I know a bearing."], 5: ["There's a tide mark around the parking lot. I've got a brush, but I don't have a brush brush."], 6: ["Every door shuts now. First time. They go \"click\". I stood there an hour, clicking."]},
	"Mae": {4: ["I had a pan boil over and it was only lukewarm. The sea's got into everything."], 5: ["Somebody that size, and we've been sending it soup. I'm doing a pie. I'll need the swimming pool."], 6: ["The big pie's in. I've got it in the kiln. We don't have a kiln. I've got it in the clinic."]},
	"Bev": {4: ["On the house, hon. The house insisted.", [["Bev", "That plate? That's eggs over easy. I'm keeping it for somebody, hon. They said \"back in five minutes\"."], ["You", "When was that?"], ["Bev", "June."], ["Bev", "I turn it around every morning. So it doesn't think I've forgotten."]]], 5: ["Its favorite song's button eleven. It's all button eleven. I've had that tune in my head since I was born."], 6: ["It's gone lovely and still. I put a cup down and it stayed."]},
	"Kit": {4: ["If you've got tips burning a hole, I do things for carts now. You'd be amazed what people do for a cart.", "I've started a card that says THINKING OF YOU, IN MY SLEEP. Too much?"], 5: ["You got a globe out of a dream? I get mine from a man in Reno."], 6: ["I've sold out of pillows to a pillow."]},
	"Gil": {4: ["Fifteen dollars. They're rested."], 5: ["If anybody asks, it's always been able to walk. It's extra."], 6: ["WORLD'S LARGEST LIVE PILLOW. Do not feed. Do feed. She likes thistles."]},
	"Dr. Lindqvist": {4: ["I am publishing. The paper is one word long. It is \"shh\"."], 5: ["It was thirsty. Thirty years of science, and nobody has written down \"thirsty\"."], 6: ["One needle has stopped agreeing with the others. It is the one that is pointing at Nebraska."]},
	"Lou": {4: ["Quiet up there. Good quiet. I left the gate open."], 5: ["I put up a new sign. PLEASE WIPE YOUR FEET. Feels like the least we can do."], 6: ["There's tracks out past the far ridge. Old ones. I had lunch in one. It was a heel."]},
	"Doris": {4: ["You bring me any odd socks, dear. I've got a drawer. It sighs."], 5: ["Eight of them took a bottle. I hear that the ninth's settled in. Is it nice, where it is?"], 6: ["No draft! I can hang out facing either way!"]},
	"Pim": {4: ["Front page is \"WET\". Page two is \"WHY\"."], 5: ["I measured the pool with a goose. It's one goose down."], 6: ["I've been asked to cover everything. That's my whole beat!"]},
	"Mavis": {4: ["Still here! I've extended.", "I dreamed I was in the parking lot. I was very good at it."], 5: ["My teeth moved an inch in the glass. I said good morning to them."], 6: ["I've taken my curlers out. I feel like a flag."]},
	"Leon": {4: ["Forty-one laps. Then a chat. Then no laps."], 5: ["Ron's coming at four. We're just going to hold the wall."], 6: ["An inch shallower, and it's still up to my neck. That's friendship."]},
	"Flo": {4: ["I waved from the top. Did you see? It waved back. The trees did."], 5: ["Sat down for ten minutes. Eleven, now."], 6: ["I've got a blister. From a bench. I've never been so proud."]},
	"Aldo": {4: ["It's peeling. I've got freckles underneath. I never had freckles."], 5: ["I asked for a room with a cloud. They said it'd be extra. I said I'd pay anything."], 6: ["There was a cloud! Over the ice machine! It wasn't for me! It was going somewhere!"]},
	"June": {4: ["Five stars. Don't tell anyone."], 5: ["The snow under Room 7's door is crisp, seasonal, and in my shoe."], 6: ["Eleven."]},
	"Cal": {4: ["...zzz..."], 5: ["...tell them... zzz... half past..."], 6: ["...there's two of 'em... zzz... one's walking..."]},
	"Reggie": {4: ["Mustard. I told you to brace yourself."], 5: ["A gentleman never remarks upon a tide mark."], 6: ["I have bought the pillow a cravat. She wears it better than I do. We won't speak of it."]},
	"Vera": {4: ["Second draft! There's a bed in it. It's very moving."], 5: ["I've got a character who's late, and I don't know for what. I'm furious with her."], 6: ["She's not late. They said a time. They never said a day. Oh, that's good. I need a pen."]},
	"Dotty": {4: ["I've been awake for six hours, dear. Is it always this long?"], 5: ["I waved to a train. It was a truck. He tooted!"], 6: ["I slept straight through, and I woke up just before the good bit. That's never happened."]},
	"Imani": {4: ["I'm staying another week. The jelly owes me an explanation."], 5: ["\"He lies down\"... ha! No. Stop. I'm fine. HA!"], 6: ["I told it to the diner. The jukebox laughed."]},
	"Sol": {4: ["They're back! One's brought a cushion home."], 5: ["(whispering) I have a photograph. It's blurred. I was crying."], 6: ["She let me plump her. Once."]},
	"Burt": {4: ["They've written back. They'd like me to describe the seven seconds after."], 5: ["I keep nearly dreaming it. It gets to the door. I can hear the rain."], 6: ["No complaints. It's a funny feeling. It's like not having a hat on."]}}


# ---------------------------------------------------------------- what tips are for

## What Kit does for carts: [what it's called, how much, what they say]
const EXTRAS := {
	"red": ["Paint it fire engine red", 6.0, "It thinks it's faster."], "gold": ["Paint it gold", 18.0, "Nobody's to lean on it."], "green": ["Paint it like the town sign", 6.0, "It hums a bit now."], "pink": ["Paint it dream pink", 6.0, "It blushed. Then it dried."],
	"duck": ["A duck", 11.0, "The duck faces forwards. The duck has always faced forwards."], "bell": ["A brass bell", 8.0, "Ding. It'll do it at every bump. You've done this to yourself."], "flag": ["A small brave flag", 5.0, "It doesn't have a country on it. It's got a pillow."],
	"lamp": ["A reading lamp", 9.0, "For the dark ones."], "ball": ["A mirror ball", 22.0, "Of course it can. It's been waiting to be asked."], "wings": ["Wings", 30.0, "They don't work. Don't tell it."]}


const PAINTS := ["red", "gold", "green", "pink"]


## Paint that's been paid for. You can have it back on for nothing.
func owned() -> Array: return PAINTS.filter(func(k: String) -> bool: return G.flags.get("cart", {}).has(k) or k in G.flags.get("paints", []))
func new_() -> Array: return EXTRAS.keys().filter(func(k: String) -> bool: return not G.flags.get("cart", {}).has(k) and not k in owned())
func sold_out() -> bool: return new_().is_empty()
func can_buy() -> bool: return new_().any(func(k: String) -> bool: return G.tips >= EXTRAS[k][1])


## `by_itself` is when you only came over to talk: then it starts on the last one, so nothing's bought by accident.
func shop(by_itself := false) -> void:
	var on: Dictionary = G.flags.get("cart", {})
	if sold_out() and not G.did("sold_out"):
		G.done("sold_out")
		await g.talk([["Kit", "That's everything I've got. That's the best-dressed cart in four counties. It's the only one, but still."]])
		return
	var l := new_() + owned().filter(func(k: String) -> bool: return not on.has(k))
	if PAINTS.any(func(k: String) -> bool: return on.has(k)): l.append("plain")
	var at := 0
	while true:
		var some := l.slice(at, at + 3)
		var words := some.map(func(k: String) -> String: return "Take the paint off" if k == "plain" else EXTRAS[k][0] + " again" if k in owned() else "%s, $%.0f" % [EXTRAS[k][0], EXTRAS[k][1]])
		if l.size() > 3: words.append("What else have you got?")
		words.append("Nothing today.")
		var i: int = await g.ask("Kit", "For the cart? You've got $%.2f. What would it like?" % G.tips, words, words.size() - 1, words.size() - 1 if by_itself else 0)
		by_itself = false
		if i < some.size():
			var k: String = some[i]
			var paid: bool = k == "plain" or k in owned()
			if not paid and G.tips < EXTRAS[k][1]:
				await g.talk([["Kit", "It's $%.0f, that one. It'll wait. It's got patience. It's a %s." % [EXTRAS[k][1], "duck" if k == "duck" else "very patient thing"]]])
				return
			if not paid: G.tips -= EXTRAS[k][1]
			if k == "plain" or k in PAINTS:
				G.flags["paints"] = owned() + ([k] if k in PAINTS and not k in owned() else [])
				for c: String in PAINTS: on.erase(c)
			if k != "plain": on[k] = true
			G.flags["cart"] = on
			G.save()
			Sound.play("win")
			g.dress_cart()
			await g.talk([["Kit", "There you go. That's what it came in." if k == "plain" else EXTRAS[k][2]], ["The Cart", "(squeak!)"]])
			return
		if i == some.size() and l.size() > 3: at = (at + 3) if at + 3 < l.size() else 0
		else: return


func socks() -> bool:
	var got := Keeps.SOCKS.filter(func(k: String) -> bool: return G.has(k))
	if got.is_empty(): return false
	for k: String in got:
		g.take(k)
		G.done("back_" + k)
		g.tip(3.0)
	var all := Keeps.SOCKS.filter(func(k: String) -> bool: return G.did("back_" + k)).size()
	await g.talk([["You", "I found %s." % ("this" if got.size() == 1 else "these")], ["Doris", "Oh! Oh, look who it is!"], "She opens a drawer. Something in it sits up.", ["Doris", "%s. Home." % ("That's one" if all == 1 else "That's %s of them" % (["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"][all] if all < 11 else str(all)))]] + ([["Doris", "And that's everybody. That's the drawer. Listen."], "It isn't sighing. It's the first time in years.", ["Doris", "Off you go, dear, before I start."]] if all == Keeps.SOCKS.size() else []))
	if all == Keeps.SOCKS.size(): g.postcard(true)
	G.save()
	return true
