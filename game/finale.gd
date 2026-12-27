class_name Finale
extends RefCounted
## Days thirteen to fifteen: the last two things on the list, the last six rooms, and eleven o'clock.

var g: Game
var s: Story
var _hill: Node3D
var _hands: Array[Node3D] = []
var _cord: Cord
var _home := 8.0 # which way the hill's facing
const HILL := Vector3(104.0, -2.0, 20.0)
const LOOK := Vector3(88.0, 0, 34.0)
const BANK := [[-4.0, -5.4, 7.0, 1.0], [3.0, -5.8, 8.0, 1.2], [10.0, -5.6, 4.0, 1.2], [14.0, -5.4, -6.0, 1.4], [8.0, -5.0, -12.0, 1.4], [20.0, -6.4, -14.0, 1.6], [8.0, -10.0, 17.0, 1.5], [18.0, -9.0, 8.0, 1.6], [-2.0, -11.0, 24.0, 1.4]] # the clouds it stands in: how far off, how high, how big
const BEDS := [["Otis", 48.0, 41.4], ["Bev", 54.6, 41.8], ["Walt", 61.2, 41.2], ["Pim", 67.8, 41.8], ["Doris", 74.4, 41.4]]
## What you've decided to say, and what it was made of.
const WORDS := [["It's all right. You were tired.", "It's all right. You were tired."], ["We're so glad you stopped here.", "We're so glad you stopped here."], ["Morning. There's no rush.", "Morning. There's no rush."]]


func steps() -> Array:
	var d := s.days
	var out: Array = [
		{"id": "thirteen", "day": 13, "hour": 7.5, "spot": "bed", "goal": "They sang. Tell Maureen", "sub": "Whoever's coming sang the next line. Nobody's ever heard the next line.", "at": "@Maureen", "start": d._morning.bind("Day thirteen", "Unlucky for some"), "do": _thirteen},
		{"id": "last2", "goal": "Clean Room 2", "sub": "There's a bike outside, chained to itself. That's Pim.", "at": "door2", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("balloon", "Balloon Traffic")}]
	out += d._dream("balloon")
	out += [
		{"id": "pim2", "goal": "See what Pim's writing", "sub": "It isn't the paper. It's got \"Dear\" at the top.", "at": "@Pim", "cart": true, "day": 13, "hour": 11.0, "do": _pim},
		{"id": "last3", "goal": "Clean Room 3", "sub": "Nell's in there. All the phones in town have stopped, to let her sleep.", "at": "door3", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("lift", "The Sky Elevator")}]
	out += d._dream("lift")
	out += [
		{"id": "nell2", "goal": "See who Nell's got on the line", "sub": "She's laughing. It's long distance.", "at": "@Nell", "cart": true, "day": 13, "hour": 11.0, "do": _nell},
		{"id": "ring", "goal": "Answer the phone", "sub": "They've all been switched off. One of them's ringing.", "at": "oldphone", "verb": "Pick it up", "hour": 15.0, "start": _phone_in.bind(false), "do": _ring},
		{"id": "listen", "goal": "Take the phone for a walk", "sub": "The cord's four hundred feet long. Let it have a listen.", "at": ["pool", "@Mavis", "jukebox"], "chain": true, "goals": _next_ear, "verb": "Hold the phone out", "start": _phone_in.bind(true), "do": _listen},
		{"id": "list10", "goal": "Read number ten", "sub": "Room 11's list. Nine done. Otis says it isn't a thing you can fetch.", "at": "@Otis", "hour": 20.0, "do": _list10},
		{"id": "how", "goal": "Ask Bev how you'd say it", "sub": "To somebody who thinks they've let everyone down.", "at": "@Bev", "do": _how},
		{"id": "words", "goal": "Work out what to say", "sub": "The first thing Room 11 hears, when it wakes up. Otis has got a pencil.", "at": "@Otis", "do": _words},
		{"id": "sleep13", "goal": "Go to bed", "sub": "You say it over to yourself, on the way.", "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall13", "place": "hall", "goal": "Sit with Room 11 for a bit", "sub": "It's got something on its mind.", "at": "door11", "verb": "Knock", "do": _hall13},
		# ------------------------------------------------ day fourteen
		{"id": "fourteen", "goal": "Tell Maureen its secret", "sub": "It doesn't want to get up. It only thinks it promised.", "at": "@Maureen", "day": 14, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day fourteen", "Hat, on the horizon"), "do": _fourteen},
		{"id": "last1", "goal": "Clean Room 1", "sub": "There's a rope across the door. It's velvet. It's Kit.", "at": "door1", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("museum", "The Ordinary Museum")}]
	out += d._dream("museum")
	out += [
		{"id": "kit2", "goal": "See what Kit's done to the prices", "sub": "There's a lot of string around, and some very small labels.", "at": "@Kit", "cart": true, "day": 14, "hour": 11.0, "do": _kit},
		{"id": "last9", "goal": "Clean Room 9", "sub": "Otis went in at six this morning, with his shoes off.", "at": "door9", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("beacon", "The Cloud Lighthouse")}]
	out += d._dream("beacon")
	out += [
		{"id": "otis2", "goal": "Find Otis in the daytime", "sub": "He's in his socks, and he's looking up.", "at": "@Otis", "cart": true, "day": 14, "hour": 11.0, "do": _otis},
		{"id": "list11", "goal": "Look at the ceiling", "sub": "Number eleven, the last one. Otis waited for you.", "at": "@Otis", "hour": 18.8, "do": _list11},
		{"id": "wave", "hour": 19.0, "goal": "Go to the edge of town, and look east", "sub": "About sundown. Look for a hill with a hat on.", "start": _hat, "live": func(_dt: float) -> bool: return g.you.position.distance_to(LOOK) < 3.0, "bot": func() -> Vector3: return LOOK, "arrow": func() -> Vector3: return LOOK + Vector3(0, 1.8, 0), "do": _wave},
		{"id": "sleep14", "goal": "Go to bed", "sub": "Tomorrow's eleven.", "hour": 20.0, "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall14", "place": "hall", "goal": "Tell Room 11 they're nearly here", "sub": "Take a breath first. Take two.", "at": "door11", "verb": "Tell it", "do": _hall14},
		# ------------------------------------------------ day fifteen
		{"id": "fifteen", "goal": "Find out where Maureen is", "sub": "There's nobody on the desk. There's a note.", "at": "@Otis", "day": 15, "hour": 7.5, "spot": "bed", "start": d._morning.bind("Day fifteen", "Checkout is at eleven"), "do": _fifteen},
		{"id": "last12", "goal": "Clean Room 12", "sub": "Maureen's in it. She's put the DO NOT DISTURB on upside down.", "at": "door12", "verb": "Go in", "cart": true, "hour": 8.0, "do": d._enter.bind("china", "The China Marsh")}]
	out += d._dream("china")
	out += [
		{"id": "maureen2", "goal": "Ask Maureen what the crash was", "sub": "Something broke. Then somebody laughed.", "at": "@Maureen", "cart": true, "day": 15, "hour": 11.0, "do": _maureen},
		{"id": "toesin", "goal": "Look at the shoes outside Room 10", "sub": "You've met these. They were in the hallway.", "start": func() -> void: s.days.hallway.in_town(), "at": "nines", "verb": "Pick them up", "cart": true, "do": _toes_in},
		{"id": "last10", "goal": "Clean Room 10", "sub": "Somebody's finally noticed Cal. They've moved him to a bed. He didn't notice.", "at": "door10", "verb": "Go in", "cart": true, "hour": 8.5, "do": d._enter.bind("bag", "The Sleeping Bag")}]
	out += d._dream("bag")
	out += [
		{"id": "ledger", "goal": "Tell Maureen who it was", "sub": "The last housekeeper's been asleep outside Room 10 the whole time. Take the pencil.", "at": "@Maureen", "day": 15, "hour": 12.0, "do": _ledger},
		{"id": "plan", "goal": "Tell everybody the plan", "sub": "The bed zips. Nobody's got to get up. It's only got to scoot over.", "at": "@Maureen", "day": 15, "hour": 20.0, "start": _pillows, "do": _plan},
		{"id": "beds", "goal": "Tuck the town in", "sub": "They're sleeping out. If it's got to scoot over, it'll want everybody lying down.", "start": _beds, "at": ["sb0", "sb1", "sb2", "sb3", "sb4"], "verb": "Tuck in", "do": _tuck},
		{"id": "sleep15", "goal": "Go to bed", "sub": "It's ten to eleven.", "hour": 22.84, "at": "yourbed", "verb": "Go to sleep", "do": d._sleep},
		{"id": "hall15", "place": "hall", "goal": "Go in", "sub": "It's open. You've still never gone in without knocking.", "at": "door11", "verb": "Go in", "do": _hall15}]
	out += d._dream("eleven")
	return out


func guests(here: Dictionary) -> void:
	var st: String = G.step_id
	if st in ["thirteen", "last2"]: here.Pim = []
	if st in ["thirteen", "last2", "pim2", "last3"]: here.Nell = []
	if st in ["fourteen", "last1"]: here.Kit = []
	if st in ["fourteen", "last1", "kit2", "last9"]: here.Otis = []
	if st in ["fifteen", "last12"]: here.Maureen = []
	if st in ["fifteen", "last12", "maureen2", "toesin", "last10", "ledger"]: here.Cal = [] # still in a bed. The chair's empty, and somebody's about to say so
	match st:
		"ring", "listen":
			here.Mavis = [44.6, 24.0, 60]
			here.Maureen = [56.8, 11.4, 0] # out of the way of the phone
			here.Burt = [28.6, 14.8, 0]
			if st == "listen": for w: String in LUNCH: here[w] = LUNCH[w]
		"pim2": here.Pim = [17.4, 22.0, 60]
		"nell2": here.Nell = [15.4, 20.0, 60]
		"otis2": here.Otis = [35.4, 16.0, 30]
		"fifteen": here.Otis = [53.4, 11.4, 30]
		"toesin": here.Walt = [45.0, 16.4, 200]
		"maureen2": here.Maureen = [44.6, 16.0, 30]
		"ledger": here.Maureen = [56.8, 11.3, 30] # at the desk, with the big ledger under it
		"plan":
			for w: String in ALL: here[w] = ALL[w]
		"beds", "sleep15":
			for q: Array in BEDS: here[q[0]] = []
			if st == "sleep15": for w: String in Town.SPOTS: here[w] = [] # everybody's lying down, with a blanket. Maureen said


func tick(_dt: float) -> void: pass


# ---------------------------------------------------------------- day thirteen

func _thirteen(_id: String) -> void:
	await g.talk([["You", "It heard them. They sang the next line."], ["Maureen", "I know. My windows sang it. I was in the bath."], ["You", "They're close, Maureen."], ["Maureen", "Lou's been on the roof with the big glasses. There's a hill the far side of Kansas that wasn't there on Sunday. It's got its sleeves rolled up."],
		"She isn't wringing her hands. She's got them flat on the desk. She's looking at them.", ["Maureen", "Two to go, on that list. And we've only got the five of us left who've not had a night in one. I drew up a schedule. I was going to put myself last."], ["You", "Are you scared?"], ["Maureen", "Do you know, I'm so tired of it that I can't tell."],
		["Maureen", "Pim's in 2. I read out the rules, and I got as far as \"no running\". And Nell's in 3. She's put a card on the switchboard. It says, \"SORT IT OUT AMONG YOURSELVES.\""]])


func _pim(_id: String) -> void:
	await g.talk([["Pim", "I'm going to write to him."], ["You", "You write to him every day."], ["Pim", "No, I send him the paper. I'm going to write, \"Dear Ned, how are you?\" I never asked. I'm a reporter, and I never asked."], ["Pim", "And that's your copy. It isn't paper. It was all snowing when I woke up, and then it went up."]])
	g.give("globe_balloon")
	g.tip(1.91)
	await g.talk([["Pim", "That's a cent for every issue. I've got a front page, too. I know what it says. I'm not telling anyone. It's in my sock."]])


func _nell(_id: String) -> void:
	await g.talk([["Nell", "She's coming on the Thursday bus."], ["You", "Peg?"], ["Nell", "I woke up with the telephone in my hand, sugar. The real one. And she was still on. She said, \"You snore.\" I said, \"You hum.\" It's cost me forty dollars."], ["Nell", "She's bringing the hat."]])
	g.give("globe_lift")
	g.tip(11.5)
	await g.talk([["Nell", "I've been putting it off for thirty-one years, and it took one ring. I think people ought to be told that."]])


func _phone_in(out: bool) -> void:
	if out: s.town.p.remove("oldphone") # it's in your hand, and there's only the table
	if not s.town.p.things.has("oldphone"): s.town.add("hw_phone", 47.6, 19.4, 20, {"n": int(out)}, {"id": "oldphone", "name": "A telephone", "solid": true, "look": "It's off. It's very definitely off." if not out else "Only the table's left, and an end of cord. It goes off across the lot."})
	if out and not is_instance_valid(_cord): _cord = Cord.pay_out(g, s.town.p, Vector3(47.6, 0, 19.9))


func _ring(_id: String) -> void:
	Sound.play("ring", -6.0, 0.7)
	await g.talk([["You", "Housekeeping."], ["Room 11", "...oh. oh, it works..."], ["You", "Did you want something?"], ["Room 11", "...no. i only wanted to see if there'd be somebody..."], ["You", "How did you dial?"], ["Room 11", "...i leaned on it..."],
		["Room 11", "...what's that? behind you? that noise..."], "You listen. You can't hear anything.", ["You", "That's just outside. That's just people."], ["Room 11", "...what are they doing?..."], "You look at the cord. It's in a heap, as high as a chair. Nell never throws anything away."])


## Who's in for lunch, the day the telephone comes around.
const LUNCH := {"Burt": [62.8, 32.6, 0, "sit"], "Flo": [62.8, 34.2, 180, "sit"], "Imani": [66.2, 34.2, 180, "sit"], "June": [66.2, 32.6, 0, "sit"], "Dotty": [59.4, 32.6, 0, "sit"], "Gil": [61.5, 29.7, 180, "sit"], "Kit": [66.0, 29.7, 180, "sit"], "Walt": [64.4, 31.2, 90]}


## One each, and then whatever else is on the table.
func _forks() -> void:
	var in_: Array = LUNCH.keys().filter(func(w: String) -> bool: return s.town.p.folk.has(w))
	var gap := 0.42
	for i in in_.size() * 2:
		var f: Person = s.town.p.folk[in_[i % in_.size()]]
		var it := Kit.prop("hw_fork", {})
		s.town.p.add_child(it)
		var from := f.position + Vector3(0.45, 1.3, 0.35)
		it.position = from
		it.scale = Vector3.ONE * 2.4
		if i % 3 == 0: g.bark(["Clink.", "Clink.", "Clang.", "Clink.", "Whoops.", "Clink."][i / 3 % 6], f)
		var tw := it.create_tween()
		tw.tween_property(it, "position", from - Vector3(0, 1.26, 0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(it, "rotation:z", 1.5, 0.24)
		tw.tween_callback(func() -> void: Sound.play("pin" if i % 5 != 4 else "clunk", -4.0, 0.9 + fmod(i * 0.37, 0.5)))
		tw.tween_interval(2.6)
		tw.tween_callback(it.queue_free)
		await g.wait(gap)
		gap = maxf(0.12, gap * 0.88)
	await g.wait(0.6)


func _next_ear(id: String) -> Array:
	return {"@Mavis": ["Let Room 11 hear who's humming", "It's Mavis. She doesn't know that she does it."], "jukebox": ["Take the phone to lunch", "It can hear the forks from here. The cord'll reach."]}.get(id, ["Take the phone for a walk", "The cord's four hundred feet long. Start with the pool. It can hear splashing."])


func _listen(id: String) -> void:
	var last := ["pool", "@Mavis", "jukebox"].filter(func(q: String) -> bool: return G.did("listen:" + q)).size() >= 2
	if id == "jukebox": g.cam(Vector3(64.6, 0, 32.0), 9.0)
	await g.talk({"pool": ["You hold it out over the water. Slosh. Slosh. Slosh. Turn.", ["Room 11", "...somebody's having a bath..."], ["You", "That's Leon. He's doing laps."], ["Room 11", "...laps of what?..."], "You've never thought about it."],
		"@Mavis": [["Mavis", "Who is it, dear?"], ["You", "It's Room 11."], "She takes the phone. She pats her hair first.", ["Mavis", "You're very good on the low part."], "There's such a long pause that you check the cord.", ["Room 11", "...nobody ever said..."]],
		"jukebox": ["You hold it up in the middle of the diner. Everybody finds out who it is. Everybody stops talking.", "Nobody can think of a thing to say. Then somebody drops a fork.", ["Room 11", "...what was that?..."], ["You", "That was a fork."], ["Room 11", "...do it again..."]]}[id])
	if id == "jukebox":
		await _forks()
		await g.talk(["They all do it. The whole diner. It goes on for some time.", ["Room 11", "...that's my favorite..."]])
		g.cam_back()
	if id == "pool" and not G.did("listen:@Mavis"): await g.talk([["Room 11", "...and who's that? there's somebody humming..."], "You listen. There is, too. She's just along the walk."])
	if id == "@Mavis" and not G.did("listen:jukebox"): await g.talk([["Room 11", "...is it raining?..."], ["You", "No. Why?"], ["Room 11", "...something's going clink. a long way off. there's ever so much of it..."], ["You", "Oh. That's lunch."]])
	if not last: return
	await g.talk([["Room 11", "...is it like that all the time?..."], ["You", "Pretty much."], ["Room 11", "...i thought it'd all have stopped. till i was up. i thought they'd all be out in the road with their coats on..."], ["You", "No. They've just been having days."], ["Room 11", "...i've been ever so worried about nothing, haven't i. i'll have to think what to say..."], "Click. It puts the phone down very gently. Every window in town goes \"ting\"."])
	if is_instance_valid(_cord):
		Sound.play("whoosh", -6.0)
		await _cord.reel()
		await g.talk(["The cord goes home, all four hundred feet of it."])
	s.town.p.remove("oldphone")


func _list10(_id: String) -> void:
	await g.talk(["This one goes right across the ceiling, from the door to the desk. It's been erased, and done again.", "\"10. WHAT DO I SAY WHEN THEY GET HERE.\"", ["Otis", "There's a bit under it that's been crossed out. I got the ladder. It says, \"THEY'LL BE SO CROSS.\""], ["You", "They've come all that way on tiptoe. Nobody goes on tiptoe when they're cross."], ["Otis", "It doesn't know that. It thinks it's ruined it."],
		["Otis", "And it isn't only them, is it? It's all of us. What do we say? When it opens its eyes, and there's a town on it, and everybody looking?"], "Neither of you knows. You've done beds, trash and bathrooms.", ["Otis", "Ask around. Somebody must've had to say it to someone."]])


func _how(_id: String) -> void:
	Sound.play("pick", -10.0)
	await g.talk([["You", "If somebody'd missed the whole thing, Bev. If they'd slept through, and they thought everyone was mad. What'd you say?"], ["Bev", "I had a fella fall asleep in his eggs, hon. A trucker. Three hours. He came to, and he was so ashamed."], ["You", "What did you tell him?"], ["Bev", "I said, \"It's all right. You were tired.\" And he cried like a faucet."],
		["Bev", "But that's eggs. Walt's wife used to say, \"There's no rush.\" And Maureen says, \"We're so glad you stopped here.\" She said it to Mavis. Mavis only came in to use the phone."]])


func _words(_id: String) -> void:
	await g.talk([["Otis", "Well? What've they got?"], "You tell him. He writes them all down on the back of a breakfast card. He's got lovely handwriting. You look at them."])
	var i := await g.ask("Otis", "It'll only want the one. What do we say?", WORDS.map(func(q: Array) -> String: return q[1]))
	G.flags["words"] = i
	await g.talk([["Otis", "..."], ["Otis", ["That's it. That's the whole thing. That'd do for nearly anybody.", "I'd like that. I'd like somebody to come in the door and say that to me.", "\"Morning.\" You'd just say it as if it was any morning. Yes. Yes."][i]], ["Otis", "You'd better have a run at it, though. On somebody. Hang on. I'll be it."],
		_under_it.bind(true), "He gets up on the desk, and he pulls the tablecloth over his head, and he makes himself as large as he can. It's mostly elbows.", ["Otis", "...i'm late... i've missed all of it... i've only gone and missed all of it..."], ["You", WORDS[i][1]], "The tablecloth doesn't say anything. It's shaking a bit.", ["You", "Otis?"], ["Otis", "It's dusty under here."], _under_it.bind(false), ["Otis", "..."], ["Otis", "It works."],
		"He pins it up under the ceiling, where it can be seen from bed."])


## Up on the desk, being as large as he can.
func _under_it(yes: bool) -> void:
	var f: Person = s.town.p.folk.get("Otis")
	if f == null: return
	s.town.p.remove("cloth")
	f.pose = "ground" if yes else "stand"
	if yes and not f.has_meta("desk"):
		f.set_meta("desk", f.position)
		f.position = Vector3(58.2, 0.95, 12.3)
		s.town.add("sheetghost", 58.2, 12.45, 0, {}, {"id": "cloth", "name": "The tablecloth", "free": true, "y": 0.95})
		var cloth: Node3D = s.town.p.things["cloth"].node
		cloth.scale = Vector3(1.15, 1.7, 1.35)
		var shake := cloth.create_tween().set_loops()
		shake.tween_property(cloth, "rotation:z", 0.03, 0.09)
		shake.tween_property(cloth, "rotation:z", -0.03, 0.09)
		s.town.p.things["cloth"].use = false
	elif not yes and f.has_meta("desk"):
		f.position = f.get_meta("desk")
		f.remove_meta("desk")


func _hall13(_id: String) -> void:
	await g.talk([["Room 11", "...did you see it? number ten?..."], ["You", "I saw it."], ["Room 11", "...is there anything? that you say?..."], ["You", "There is. I'm keeping it, for when you need it."], ["Room 11", "...is it long?..."], ["You", "It's not long."], ["Room 11", "...oh, good. i'd only forget..."]])
	Sound.play("sleep", 0.0, 0.6)
	s.days.hallway.settle()
	await g.talk(["You sit down with your back on the door. The carpet comes up a bit, to be a cushion.", ["Room 11", "...that's where we were off to, you know. the sea. i'd have liked to see it..."], ["You", "What's stopping you?"], ["Room 11", "...i'm so comfy..."], "It says it very quietly indeed. You can tell that it's never told anyone.", ["Room 11", "...isn't that awful?..."], "Tup. Tup. They're steadier, now. It's somebody who can see a light on."])
	Sound.play("thud", -2.0, 0.35)
	await s.days._wake()


# ---------------------------------------------------------------- day fourteen

func _fourteen(_id: String) -> void:
	await g.talk([["You", "Maureen. It doesn't want to get up."], ["Maureen", "What?"], ["You", "It's comfy. It only thinks it ought to. It thinks it promised."], ["Maureen", "All that time. My mother, with the lamp. \"Don't let it wake.\" And it's lying there going, \"I mustn't sleep in\"."], "She starts to laugh. It isn't a big one. It's rusty. She has to hold on to the bell.",
		["Maureen", "Well, it can't stop there like that. There's somebody coming for it. You can see them from the parking lot, love. You can see the hat."], ["Maureen", "...Kit's in 1. There's a rope. And you'll never guess who's in 9."], "You look around. Nobody's at the night desk, only a coffee, still going around.", ["Maureen", "He took his shoes off."]])


func _kit(_id: String) -> void:
	await g.talk([["Kit", "I've taken the prices off."], ["You", "All of them?"], ["Kit", "I've put labels on instead. Look. That magnet. \"BOUGHT IN THE RAIN, WITH A MAN CALLED PHIL.\" They're just guesses. But they pick them up, and they read them, and then they tell me theirs."]])
	g.give("globe_museum")
	g.tip(3.0)
	await g.talk([["Kit", "And I've got a chair by the door. A folding one. I looked at it this morning, and I said, \"Sit down, why don't you?\" To a chair. I felt so dumb. It creaked."]])


func _otis(_id: String) -> void:
	await g.talk(["He's standing on the walk in his socks. He's looking at the sky as if somebody had just had it done.", ["Otis", "It's blue."], ["You", "It does that."], ["Otis", "I'd seen pictures."], ["Otis", "There was a fellow came out of 10, and he went past me, and he said, \"Morning.\" And I said it back."]])
	g.give("globe_beacon")
	g.tip(11.0)
	await g.talk([["Otis", "I'll do tonight. I want to do tonight. And then I thought I might take a crack at... what comes after? Tuesdays? Daytime ones?"]])


func _list11(_id: String) -> void:
	await g.talk([["Otis", "I haven't looked. I've been standing here with my hand over my eyes. I walked into the fern."], "You look up together. It's covered all the ceiling there is, and gone on to the walls.", "It must have taken it all day. You can see where it's leaned on the pencil. It's the biggest it's ever written, and it's the shortest one there's been.", "\"11. FIVE MORE MINUTES.\"", ["Otis", "...That's it?"],
		"There's something else, down by the baseboard. You have to get on your knees for it.", "\"IF THAT'S ALL RIGHT WITH EVERYBODY.\"", ["Otis", "...What's five minutes? To something that size?"], ["You", "I don't know. How long was \"a minute\"?"], ["Otis", "Hundred and eleven years."], "You both do the math.", ["Otis", "Oh, I like that."],
		["You", "It can't, though. Somebody's come all this way to fetch it."], ["Otis", "Then you'd better go and have a look at them. Take a flashlight. Take a cookie."]])


func _hat() -> void:
	if is_instance_valid(_hill): return
	_hill = s.town.add("d_friend", HILL.x, HILL.z, _home, {}, {"free": true})
	_hill.position.y = HILL.y
	_hill.set_meta("always", true)
	_sunlit()
	for q: Array in BANK: # it's up to its boots in cloud, and there's more behind
		var n := s.town.add("d_cloudbank", HILL.x + q[0], HILL.z + q[2], q[0] * 9.0, {}, {"free": true, "s": q[3]})
		n.position.y = q[1]
		n.set_meta("always", true)


## The last of the sun, on its face.
func _sunlit() -> void:
	var glow := Kit.lamp(Vector3(-6, 10, 15), Color("ffc89a"), 5.0, 34.0)
	_hill.add_child(glow)
	g.stage.relight()


func _wave(_id: String) -> void:
	_hat()
	g.cam(Vector3(100, -1, 24), 34.0)
	await g.talk(["There's the edge of town, and there's the Gap, and there's the sunset going on behind you.", "And there's a hill, with a hat on. It's come around the end of the mesas, sideways, so as not to knock anything, and it's brought a suitcase.", "It sees you. You're about as big as a crumb, and it sees you."])
	Sound.play("thud", 2.0, 0.35)
	g.stage.shake = 0.6
	await g.wait(1.0)
	var i := await g.ask("You", "It's looking right at you.", ["Wave", "Wave the towel", "Put a finger on your lips"])
	G.flags["waved"] = i + 1
	_face(true)
	_mimes([["all", -10.5, 8.0, 4.0, 14.0]] if i < 2 else [["one", 0.0, 2.8, 7.4, 0.0]])
	await g.talk([["You wave. It thinks about it. It waves back. It does it very small, with one finger, down by its side."], ["You wave the towel. Its whole face goes up. It gets a hanky out. It's a cornfield. It waves that."], ["You go \"shh\". It goes \"shh\" too. It puts its hand right over its mouth. All the birds in Kansas land."]][i])
	_mimes([["three", -10.0, 7.5, 5.0, 0.0]])
	await g.talk(["It opens its mouth. It looks at the mesas. It shuts it again, and it holds up three fingers.", ["You", "...Three words?"], "It nods. A reservoir slops over."])
	_mimes([["walk", -11.0, 5.0, 7.5, 0.0]], Vector3(17, 0, 0))
	await _mime("It walks two fingers along the top of the mesas. They go a very long way. One of them gets a blister.", [
		["You walked here", ""], ["You're a spider", "It looks at its hand. It can see how you got there. It does it again, with a limp."], ["You play the piano", "It's flattered. It shakes its head. That's tomorrow's weather, that is."]],
		"It taps its nose. A mesa falls over. It stands it back up, and the goat with it, and looks to see if you noticed.")
	_mimes([["all", -3.0, 3.9, 6.6, -74.0], ["all", -2.6, 2.5, 6.2, -74.0]])
	await _mime("Then it points. It points at the mesas, and the pines, and the little lights. It puts its hands together, under its cheek.", [
		["You want a pillow", "It shakes its head. It looks as if it might come back to that."], ["It's asleep", ""], ["You're saying grace", "It's very polite about it. It says a quick one, in case. Then it shakes its head."]],
		"You see its shoulders come down. You hadn't known that they were up. There's a landslide, but it's only a small one.")
	_mimes([["one", -6.4, 4.0, 6.6, -70.0]])
	await g.talk(["There's one more. It points to itself, this time."])
	_mimes([["all", -3.0, 3.9, 6.6, -74.0], ["all", -2.6, 2.5, 6.2, -74.0]])
	_nod_off()
	await _mime("It puts its hands together, under its cheek. It keeps them there.", [
		["You want to wake it up", "It shakes its head so hard that its hat goes around."], ["You're asleep too", "It opens one eye. It very nearly is."], ["You're tired", ""]],
		"It goes to tap its nose. It misses.")
	_mimes([])
	await g.talk([["You", "I've got a cookie, if that's any good."], "You hold it up. A thumb and a finger come down out of the clouds. They take it as if it were asleep.", "It looks at the cookie for a long time. It breaks it down the middle. It eats the one half, and it puts the other in its hatband."])
	G.flags["cookie"] = true
	_face(false)
	await g.talk(["It looks for somewhere to sit where there isn't anybody. It takes ages. It sits down on the county line, with its suitcase on its knees, like somebody at a station.",
		"It isn't here to fetch anyone. It's worn out."])
	g.cam_back()
	g.postcard()


## Charades, with a hill. It acts it out, and you guess till you've got it; what you've already guessed isn't asked again.
func _mime(act: String, guesses: Array, got: String) -> void:
	await g.talk([act])
	var left := guesses.duplicate()
	while true:
		var i := await g.ask("You", "What's it doing?", left.map(func(q: Array) -> String: return q[0]))
		var q: Array = left[i]
		_sway(q[1] == "")
		if q[1] == "": break
		left.remove_at(i)
		await g.talk([q[1]])
	Sound.play("good", -8.0)
	await g.talk([got])


## Its hands, as [how, x, y, z, how far it's tipped], from where its feet are. They go "by" that much and back, for as long as they're out.
func _mimes(l: Array, by := Vector3.ZERO) -> void:
	for h in _hands: if is_instance_valid(h): h.queue_free()
	_hands.clear()
	if not is_instance_valid(_hill): return
	for q: Array in l:
		var h := Kit.prop("hw_hand", {"how": q[0]})
		_hill.add_child(h)
		_hands.append(h)
		var at := Vector3(q[1], q[2], q[3])
		h.position = at
		h.rotation.z = deg_to_rad(q[4])
		h.scale = Vector3.ONE * 0.2
		h.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(h, "scale", Vector3.ONE * 1.35, 0.35)
		var t := h.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		if by != Vector3.ZERO:
			for k in range(1, 9): t.tween_property(h, "position", at + by * k / 8.0 + Vector3(0, 0.7 * (k % 2), 0), 0.24)
			t.tween_interval(0.5)
			t.tween_property(h, "position", at, 0.4)
		else:
			t.tween_property(h, "position", at + Vector3(0, 0.25, 0), 0.8)
			t.tween_property(h, "position", at, 0.8)


## Round to where you can see it, or back to looking at the town.
func _face(you: bool) -> void:
	if not is_instance_valid(_hill): return
	_home = 22.0 if you else 8.0
	_hill.create_tween().set_trans(Tween.TRANS_SINE).set_parallel().tween_property(_hill, "rotation", Vector3(0, deg_to_rad(_home), 0), 0.8)


func _nod_off() -> void:
	if is_instance_valid(_hill): _hill.create_tween().set_trans(Tween.TRANS_SINE).tween_property(_hill, "rotation:z", 0.14, 1.2)


## A nod or a shake of the head, from something with a county on its shoulders.
func _sway(yes: bool) -> void:
	if not is_instance_valid(_hill): return
	Sound.play("thud", -6.0, 0.4)
	g.stage.shake = 0.25
	var home := deg_to_rad(_home)
	var t := _hill.create_tween().set_trans(Tween.TRANS_SINE)
	for k: float in [1.0, -1.0, 0.0]:
		if yes: t.tween_property(_hill, "position:y", HILL.y - absf(k) * 0.9 * float(k > 0), 0.28)
		else: t.tween_property(_hill, "rotation:y", home + k * 0.12, 0.28)


func _hall14(_id: String) -> void:
	await g.talk([["You", "They're here. They're sitting outside. They didn't want to wake you."], ["Room 11", "...have they still got the hat?..."], ["You", "They've still got the hat."], "There's a snort. It's the start of a laugh, and it's had a hundred and eleven years to get ready. All of the doors open and shut.",
		["Room 11", "...what do they look like? are they all right?..."], ["You", "They look tired."], ["Room 11", "...TIRED?..."], "It hadn't thought of that. You can hear it thinking of it. It thinks of it all the way down the hall and back.", ["Room 11", "...but there's only the one bed..."]])
	Sound.play("sleep", 0.0, 0.6)
	await s.days._wake()


# ---------------------------------------------------------------- day fifteen

func _fifteen(_id: String) -> void:
	await g.talk([["Otis", "She's not here. She left a note."], "It's on the back of a breakfast card. \"GONE TO BED. DON'T LET ANYTHING HAPPEN. DO LET IT, IF IT WANTS TO. M.\"", ["Otis", "I'm on days. Look at me. There was a delivery."], ["You", "They're both tired, Otis. That's all it is."], ["Otis", "And there's one bed."], ["You", "There's one bed."],
		["Otis", "...Well, that's not eleven o'clock's problem. That's a rooms problem. We're a motel."], ["Otis", "She's in 12. And somebody's found Cal. He's been in that chair since June. They've put him in 10."], ["Otis", "He said, \"Ooh, thanks\", and he didn't open an eye. I'd go and see him. He always seems like a person who'd know about beds."]])


func _maureen(_id: String) -> void:
	await g.talk([["Maureen", "I've broken my best cup."], ["You", "I know."], ["Maureen", "No, love. The real one. I woke up, and I went to the cabinet, and I got it out, and I looked at it. And then I had my tea in it."], ["You", "And then?"], ["Maureen", "I dropped it doing the dishes. I was dancing."],
		"There's a bandage on her finger. She's very proud of it.", ["Maureen", "I've stuck it back. It's got a wobbly bit. I like the wobbly bit. Here, this was in the saucer."]])
	g.give("globe_china")
	g.tip(19.11)
	await g.talk([["Maureen", "I used to lie there, and I'd think, how do we stop it. Every night. And d'you know what I thought this morning? I thought, I do hope they're both comfy."]])


## Size nine, and very neat. They've been walking about the hallway, and then by the chair, and now they're here.
func _toes_in(_id: String) -> void:
	await g.talk(["They were by the chair. The chair's empty. Now they're outside Room 10, side by side, with their toes pointing at the door.", "They look like somebody who's got the right address, and is just getting up the nerve.", ["You", "Size nine."], ["The Cart", "(squeak.)"], ["You", "...What do you know about it?"], ["The Cart", "(squeak. It gives you a push, in the back of the knees.)"]])


## C. was here all along, and there's a bill.
func _ledger(_id: String) -> void:
	g.give("globe_bag")
	await g.talk([["Maureen", "How was he?"], "You put a pencil down on the desk. There's about an inch of it left, and that's been chewed.", ["You", "I know what the N was. It was a nice chair."],
		["Maureen", "You've lost me, love."], ["You", "Cal's not a guest. Cal's C. He's your last housekeeper."] if int(G.flags.get("accused", 0)) != 3 else ["You", "I told Pim it was Cal. I had it down as a guess. That's his pencil."], "She gets down the big ledger. She turns the pages back, quite slowly, and then quite fast.", ["Maureen", "\"June the eleventh. Young man about the job. Gave him a towel.\""], ["Maureen", "\"June the twelfth. Young man asleep in chair. Eleven dollars.\""], ["Maureen", "\"June the thirteenth. Young man asleep in...\""]])
	Sound.play("thud", -8.0, 0.6)
	await g.talk([["Maureen", "I've been charging him. I only met him the once, and he was standing up."], ["You", "He never stopped working, you know. He could hear that it was on its own down there."],
		"She looks out of the window, at the empty chair, for some time.", ["Maureen", "Four generations of us, frightened to death. And he took it a towel, and he sat down."], "She crosses out GUEST. She does it with a ruler. She writes STAFF. There's a column for hours. She thinks about it, and she puts: ALL OF THEM."])
	g.tip(11.0)
	var said := int(G.flags.get("accused", 0))
	if said > 0: await g.talk([["Maureen", "I'd better say sorry to Constance."] if said == 1 else ["Maureen", "And Pim had you down as saying it was the goose."] if said == 2 else ["Maureen", "You told Pim? On day eleven? And nobody told me?"]])


## Where everybody is, for the plan. There's room to get to the desk.
const ALL := {"Nell": [59.4, 13.9, 300], "Dr. Lindqvist": [60.9, 13.3, 300], "Lou": [60.7, 15.2, 290], "Gil": [58.9, 15.6, 300], "Leon": [57.3, 15.3, 310], "Mae": [56.9, 16.9, 320],
	"Kit": [58.2, 17.3, 320], "Walt": [51.6, 12.0, 70], "Otis": [52.9, 11.4, 60], "Bev": [53.4, 13.0, 70], "Pim": [55.0, 14.2, 20], "Doris": [51.5, 17.2, 60]}


## One each. They've come as they are.
func _pillows() -> void:
	if not s.town.p.things.has("plangoose"): s.town.add("hw_goose", 53.0, 14.6, 60, {}, {"id": "plangoose", "name": "A goose", "look": "It's still got the pencil. It'd like the plan in writing.", "free": true})
	for i in ALL.size():
		var f: Person = s.town.p.folk.get(ALL.keys()[i])
		if f == null or f.has_node("pillow"): continue
		var q := Kit.prop("hw_pillow", {"n": i})
		q.name = "pillow"
		f.add_child(q)
		q.position = Vector3(0.36, 0.78, 0.12)


func _plan(_id: String) -> void:
	g.give("globe_bag")
	await g.talk(["They're all here. Nell, and the doctor. Leon, in his trunks, with a pillow. A goose.", "Everybody's talking, and then everybody stops, and they look at you.", ["You", "It zips."], ["Gil", "What does?"], ["You", "The whole... it's a double. The valley. It's been lying on the one side of it. There's a pillow on the other side, and it's had a ribbon around it since 1911."],
		"Nobody says anything.", ["You", "It doesn't have to get up. They don't have to go. We don't have to do anything. It's just got to be told that it's all right, and then it's got to scoot over."], ["Dr. Lindqvist", "With the town on it."], ["You", "Yes."], ["Dr. Lindqvist", "How far?"], ["You", "About a bed."], ["Lou", "...I can move the signs."],
		["Maureen", "Right. Then I want everybody lying down. I'm not having anybody standing on a ladder when it goes. Walt, how many of those beds have got wheels?"], ["Walt", "All of them. I did it Friday. I didn't know why."], ["Maureen", "Main Street. Everybody. Bring a blanket. Bring next door."], ["Maureen", "And you, %s. You do the rounds. And then you go and tell it." % G.called]])
	await g.ui.fade(1.0, 0.6)
	Sound.play("roll", -6.0)
	s.town.p.remove("plangoose")
	for w: String in ALL:
		var f: Person = s.town.p.folk.get(w)
		if f and f.has_node("pillow"): f.get_node("pillow").free()


func _beds() -> void:
	for i in BEDS.size():
		if not s.town.p.things.has("sb%d" % i): s.town.add("d_streetbed", BEDS[i][1], BEDS[i][2], 0, {"n": i}, {"id": "sb%d" % i, "name": BEDS[i][0], "solid": true, "s": 1.1})
		s.town.p.things["sb%d" % i].reach = 2.2
	s.town.p._mark_paths() # they're in the road


func _tuck(id: String) -> void:
	Sound.play("rustle", -4.0)
	await g.talk({"sb0": [["Otis", "I'm in bed. It's night, and I'm in bed. Who's on the desk?"], ["You", "Nobody."], ["Otis", "...See you in the morning."]], "sb1": [["Bev", "I've left the sign on, hon. And the pot. In case they want anything."], ["Bev", "You did that corner lovely. I'm not getting up to say so."]], "sb2": [["Walt", "Chocks are off. She'll roll with it."], ["Walt", "No rush."]],
		"sb3": [["Pim", "I'm not asleep. I'm going to stay awake, for the whole thing, and I'm going to write down every..."], "You take the pencil out of Pim's hand. You put it behind Pim's ear."], "sb4": [["Doris", "Both feet warm, dear. And there's a line out, if they've got any damp."], "She pats the edge. You tuck it in. She was going to do it herself. She lets you."]}[id])
	if range(5).any(func(i: int) -> bool: return id != "sb%d" % i and not G.did("beds:sb%d" % i)): return
	await g.talk(["That's everybody. You've done the whole street. You've got one blanket left over.", ["Otis", "Who does yours?"], ["You", "...I'm staff."], "It goes quiet. Then somebody whispers something, three beds down, and it goes all the way along the road, and somebody says \"shh\"."])


func _hall15(_id: String) -> void:
	await g.talk(["No humming. No breathing. It's holding it.", "10. 12. And there it is. You've got your cart with you, this time. You don't know how. It's never come before.", func() -> void: Sound.play("thump", -12.0, 0.8), "You knock. You're housekeeping. It's what you do.", ["Room 11", "...it's open..."]])
	Sound.play("creak", -4.0, 0.6)
	await g.go("dream_eleven", "in", 225.0, "corridor", ["Room 11", "Housekeeping"])


# ---------------------------------------------------------------- the end

## How it ends leans whichever way you did, with what was left on the pillows.
func way() -> String:
	var l := [[s.strays.count(Strays.KEEP), "keep"], [s.strays.count(Strays.BACK), "back"], [s.strays.count(Strays.LOOSE), "loose"]]
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return l[0][1] if l[0][0] >= l[1][0] + 3 else "all"


const ENDS := {
	"keep": ["Shelf", "You'd left your door open. They've come across the lot on their own, everything off your shelf: {a}, {b}, {c}. They go up the quilt in a line, holding on to each other.", "They get in along the headboard, and they light up, one after another, low, the way you'd leave a landing light.",
		["Room 11", "...whose are those?..."], ["You", "Mine. They're only a loan."], ["Room 11", "...did you look after all of them?..."], ["You", "It's what I do."], ["Room 11", "...yes. yes, it is, isn't it..."]],
	"back": ["Post", "Something rustles. It's the mail, from everybody you ever gave a thing back to.", "They've all written, and they've all brought it themselves, and they're standing along the edge of the bed with their glasses on.", "They read them out. Harlan does his about the lake. Theo does the one with the dinner in. They're only small things: soup, and socks, and who called whom.",
		["Room 11", "...all that was going on? on top of me?..."], ["You", "All the time."], ["The Other One", "That's better than the sea."], ["Room 11", "...read the one about the goose again..."]],
	"loose": ["Parade", "Something goes past you. It's {a}. There's {b}, and {c}, and {d}, and they've got hold of each other, in a line. It's everything you ever opened the door for. They're doing the conga.", "They go around the bed, and over it, and off down the road with the lamps, and wherever they've been it's a bit less like a town that's waiting, and a bit more like a town.",
		["Room 11", "...where are they all going?..."], ["You", "I don't know. I never asked."], ["The Other One", "That's the way to do it."], "The Lamplighter picks up his ladder. Mr. Tuttle picks up his brushes. The Misses Pell have gone on ahead. They're running."],
	"all": ["Ordinary", "They're all here. There's some off your shelf, lighting up the headboard.", "Some came with a letter. Some came through the window, since nobody'd told them about doors.", "You never did have a rule about it. You'd just look at the thing, in your hand, and you'd think: what would you like?",
		["Room 11", "...is it always like this? with people?..."], ["You", "It's different every room."], ["Room 11", "...how do you know what to do?..."], ["You", "You knock. And then you see."]]}


## The things in it are the ones you had.
func _named(line: Variant) -> Variant:
	if not line is String or not "{" in line: return line
	var mine := s.strays.choices().keys().filter(func(k: String) -> bool: return s.strays.what(k) == G.flags.ending)
	var said := {}
	for i in 4:
		var n: String = Strays.ALL[mine[i * (mine.size() - 1) / 3]].name if mine.size() > 3 else ["A small fried egg", "An eighth star", "Half an hour of June", "A wobble"][i]
		said["abcd"[i]] = n[0].to_lower() + n.substr(1)
	return line.format(said)


func ending() -> void:
	var w := way()
	G.flags["ending"] = w
	G.hour = 23.02 # a minute past
	g.ui.goal("") # there isn't one
	var e: Array = ENDS[w]
	await g.talk(e.slice(1).map(_named))
	Sound.play("chime")
	var bed: Eleven = s.dreams["eleven"]
	if bed.p.folk.has("Ada"): g.cam(bed.p.folk["Ada"].position + Vector3(0, 1, 0), 13.0)
	await g.talk([["Ada", "Well, that's the last one in. I think I might go up, myself."], "She gives you the ring of keys. She has a look at the clock. It says a minute PAST.", ["Ada", "Ooh. I've never seen it do that."]])
	g.cam(Vector3(37, 7.0, 14), 42.0)
	await g.talk(["And then there's only the hill, and the hill next to it, and the one blanket.",
		["The Other One", "Scoot over a bit more."], ["Room 11", "...i'm on the edge..."], ["The Other One", "Night, then."], ["Room 11", "...night..."]])
	var them: Eleven = s.dreams["eleven"]
	them.eyes("none")
	await g.wait(1.6)
	them.eyes("one")
	await g.talk(["It opens one eye.", ["Room 11", "...%s? are you still there?..." % G.called.to_lower()], ["You", "I'm still here."], ["Room 11", "...you've been ever so nice. what do we owe you?..."],
		["You", "Checkout's at eleven. You can settle up then."], ["Room 11", "...eleven what?..."], ["You", "Go to sleep."]])
	them.eyes("none")
	Sound.play("sleep", 0.0, 0.6)
	await g.talk(["In.", "Out.", "And a bit after that, a bit lower down, with a whistle in it: in. Out.", "They're not quite in time. You stand there, with your hand on the door, until they are."])
	Sound.music("")
	await g.ui.fade(1.0, 2.0)
	var quick := g.robot != null
	await g.ui.title("Checkout", "Is at Eleven", 0.05 if quick else 3.4, Art.pic("title"))
	await g.ui.title("The Yawner", str(G.flags.get("headline2", "EVERYBODY HOME")), 0.05 if quick else 3.6)
	await g.ui.title({"keep": "You kept the lights on", "back": "You gave it all back", "loose": "You opened the door", "all": "You asked every one"}[w], "Goodnight, Room 11", 0.05 if quick else 3.6)
	G.flags["fifteen"] = true
	G.day = Days.DONE
	G.hour = 9.0
	g.stage.watch = null
	await g.go("town", "bed", 20.0)
	g.ui.goal("")
	g.you.position = Vector3(51.5, 0, 5.75)
	g.jump = 0.46 # up on the bed
	var cover := s.town.add("hw_cover", 51.5, 5.6, 0, {}, {"free": true})
	g.cam(Vector3(51.9, 0, 7.0), 7.0)
	g.you.turn(0.0, true)
	g.you.pose = "lie"
	Sound.music("motel")
	await g.talk(["It's morning. It's past nine. Nobody woke you.", "You've been tucked in. Three of the corners are very good. The other one's been done with the end of one finger.", "There's a DO NOT DISTURB hung on the end of your bed. Everybody's signed it."])
	g.jump = 0.0
	cover.queue_free()
	g.you.pose = "stand"
	g.put_you(Vector3(53.6, 0, 5.4) if w == "loose" else Vector3(52.8, 0, 6.4), 200 if w == "loose" else 20)
	g.cam(Strays.MORNING[w][0] + (Vector3(1.0, 0, 4.4) if w == "loose" else Vector3(0.6, 0.6, 0)), 7.0 if w == "loose" else 6.0)
	await g.talk(Strays.MORNING[w][2])
	g.cam_back()
	g.show_off(Vector3(74, 10, -6), 32.0)
	s.town.p.from_ = Vector3(74.0, 0, 1.0) # as far off as the town goes
	s.town.p.look_round(s.town.p.from_)
	g.stage.haze = 0.2
	await g.talk(["You go to the window. The mesas have moved over. There's another two behind them, and there's a hat on the end one.", "The goat's on the hat. It'll be a nice place for a parking lot."])
	var bus: Node3D = s.town.p.put("bus", 34.0, 47.6, 270, {}, {"free": true})
	g.cam_back()
	g.show_off(Vector3(13, 0, 44), 16.0)
	bus.create_tween().tween_property(bus, "position:x", 12.6, 2.2 if g.robot == null else 0.01).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await g.talk(["There's somebody on the bus. There's always somebody on the bus. They've got a pillow under their arm, and they look as if they could sleep for a hundred years."])
	bus.queue_free()
	g.cam_back()
	await g.talk(["You leave the notepad where they'll find it. There's a new page.", "\"12. %s\"" % Hallway.OWN[clampi(int(G.flags.get("rule", 1)) - 1, 0, Hallway.OWN.size() - 1)]])


# ---------------------------------------------------------------- the paper, and what they all say

func news() -> Array:
	return {13: ["THE YAWNER. Written in bed.", "KANSAS REPORTS HILL. \"It said excuse me,\" says farmer.", "SONG HEARD, SECOND VERSE. Nobody knew there was one.", "Lost: one watch. Not wanted back. W."],
		14: ["THE YAWNER. With a pull-out hat.", "HAT SIGHTED. See map. You don't need the map.", "NIGHT CLERK SEEN BY DAY. \"Taller than we thought.\"", "Weather: footsteps, clearing by eleven."],
		15: ["THE YAWNER. There's only one thing in it today.", "IT'S TODAY.", "(The rest of the page has been left for you to write on.)"]}[G.day]


const TALK := {
	"Maureen": {13: ["I went to bed at nine, and I lay there, and I listened, and I thought: what lovely big lungs."], 14: ["Thirty years, and I've never turned anybody away. I'm wondering how you'd turn that one down a bed."], 15: ["Look at my hands. Look. Nothing in them."]},
	"Otis": {13: ["Two to go. I don't want it to be two to go. I like getting mail."], 14: ["Good... what is it? Is it still the afternoon? I've only ever read about those."], 15: ["I've made a fresh pot. The other one can finally go home."]},
	"Nell": {13: ["There's nobody on the lines. They're all out on the road, looking east, saying \"ooh\"."], 14: ["Peg says you can see it from Tulsa. Well, you can see where it's been."], 15: ["I've put one call through today. It just said, \"Nearly there.\" I didn't charge it."]},
	"Walt": {13: ["I've checked the bolts on everything. Then I thought, no. And I loosened them.", "She'd leave the plate in the oven. She never said what time it was. She'd just say, \"Evening. There's no rush.\""], 14: ["It walked around my shed. It could've walked on it. It went around."], 15: ["There isn't a tool for this. I looked. So I've just come."]},
	"Mae": {13: ["I've got a second pie in. Bigger tin. It's a wading pool."], 14: ["It'll be footsore. I've got a bath of salts on. It's the reservoir."], 15: ["Barley again. It's what you want, on a last night. ...It's what you want on a first one."]},
	"Bev": {13: ["There's a cup out on the end of the counter, hon. A big one. In case."], 14: ["The forks have stopped pointing, hon. They don't need to."], 15: ["I'm not saying goodbye to anybody. I'm saying what I always say. See you in the morning, hon."]},
	"Kit": {13: ["I've been trying to do a postcard of it. I can't get it all in. I've got an ankle."], 14: ["There's a bird's nest in that hatband. With birds."], 15: ["I'm not keeping anything of today. I'm just going to have it."]},
	"Gil": {13: ["WORLD'S LARGEST HAT. I've got the sign done. I'm not going to put it up till I've asked."], 14: ["I asked it! In my indoor voice! It bent right down to hear, and it took it off to me. I had to sit down."], 15: ["I've given the whole shop away. There's one magnet left. It's shaped like a yawn. You have it."]},
	"Dr. Lindqvist": {13: ["Both needles are pointing at each other. They are trembling. I have had to look away."], 14: ["I have done the math, for how far it walked. Then I did the math for why. It is a much bigger number."], 15: ["I have put away my machine. If there is anything to know, it will tell me. Or it will not. How lovely."]},
	"Lou": {13: ["I've done forty miles of fence since breakfast. I've been taking it down."], 14: ["New rule. If it's bigger than you, and it's being careful, you say thank you."], 15: ["Trail's closed. Trail's asleep."]},
	"Doris": {13: ["What size do you think it takes? In a sock. Roughly. In acres."], 14: ["That hat wants a brush. I'd need a ladder. I'd need a hill."], 15: ["I've aired everything. If they want a clean pair of sheets, there's Ohio."]},
	"Pim": {13: ["I've got a headline. I'm not saying. It's the best one there's ever been."], 14: ["I interviewed it. In a whisper. I said, \"How was the walk?\" It said, \"Long.\" That's a quote."], 15: ["I'm not writing today down. I'm looking at it. I'll write it down tomorrow."]},
	"Mavis": {13: ["I knew that second verse, dear. I'd just thought I'd made it up.", "I only came in to use the phone, dear. And Maureen said, \"We're so glad you stopped here.\" I haven't left since."], 14: ["It winked at me. I'm eighty-one. I've still got it."], 15: ["I won't be a bit of trouble. I shall just lie here and be glad."]},
	"Leon": {13: ["Pool's got two tides in it now. They're saying hello."], 14: ["I waved my goggles. It waved a barn. It put it back."], 15: ["I'm going to float. If the whole valley scoots over, I want to be the last to know."]},
	"Flo": {13: ["Somebody who walked to both oceans. I've got so many questions. They're all about boots."], 14: ["Its laces were undone. I did one. It took me till dark."], 15: ["I always thought the good bit was getting there. It's when you get your boots off."]},
	"Aldo": {13: ["Brian won't come down. He says he wants to be first to say hello!"], 14: ["She's put the big umbrella up. The beach one. She said, \"It'll want some shade, a head like that.\" I love her so much!"], 15: ["We've got one bed, and one cloud, and one hot water bottle, and I'm not sore anywhere!"]},
	"June": {13: ["I have rated the tremor. I've put \"considerate\"."], 14: ["Punctuality: poor. Everything else: I had to buy a longer pencil."], 15: ["I'm not going to mark tonight. I'm going to be in it."]},
	"Reggie": {13: ["One hears that it's wearing a hat. At last. Somebody one can talk to."], 14: ["It raised its hat to me. I raised mine. I've never been so outdone in my life. I was thrilled."], 15: ["White tie. With slippers. I believe that's correct."]},
	"Vera": {13: ["\"And from a long way down the road, somebody was singing.\" I wrote that yesterday."], 14: ["I wrote \"The End\". It looked at me. I crossed out \"The\"."], 15: ["I don't know what happens next. I don't know! Oh, I'd forgotten what this was like!"]},
	"Dotty": {13: ["The sheep's packed a bag, dear. It's got a toothbrush in it."], 14: ["Stay up late, dear? Tonight? I've had a nap specially. I've had four."], 15: ["I've been asleep for the good bit all my life. I'm going to be asleep for this one too. But on purpose."]},
	"Imani": {13: ["It's got a laugh, the one that's coming! You can hear it! It's about a mile wide!"], 14: ["I told it the one about the big fellow. It said, \"I KNOW him.\" HA! It said it knew him!"], 15: ["I'm not going to laugh. It's a solemn... don't look at me. Look at the goose. It's got a nightcap."]},
	"Sol": {13: ["(whispering) They've all lined up along the road. Every pillow in the county. They're facing east."], 14: ["(whispering) There was one asleep in the hatband. It's got its foot over its face. I'm never going to be this happy again. I said that on Friday."], 15: ["(whispering) We've got one each, tonight. Nobody asked them. They just came."]},
	"Burt": {13: ["I was asked to complain about the noise. I said, what noise? That's somebody coming home."], 14: ["It stepped on my car. It left a note. I've had it laminated."], 15: ["I've brought my own pillow. I'm not saying there's anything wrong with yours. I'm sharing."]},
	"Cal": {13: ["Zzz."], 14: ["Zzz. (He's smiling.)"], 15: ["Zzz. Told you. Zzz."]}}
