class_name Cans
extends RefCounted
## What tips are for once the story's done: a coffee can at each of the far ends of town, with a slot in the lid. Whatever a can's for goes
## up beside it when it's full, and after that there's something new to see there every day.
## State: G.flags.cans = {in: {can: dollars}, n: {can: how many days' worth you've seen}, day: {can: the last one}, lit: bool}

var g: Game
var s: Story
var _put := {} # what's out, by its id: what it is and what day it's for

## id: [where it is, how much, what's on the label, where the can stands, what it buys: prop, where, its options, its name, how to use it]
const ALL := {
	"bus": ["at the bus stop", 60, "FOR WHOEVER'S WAITING", Vector3(5.0, 0, 47.4), "c_urn", Vector3(5.0, 0, 47.4), 30.0, "The hot chocolate", "Pour two"],
	"press": ["in the gift shop", 75, "FOR A MACHINE THAT SQUASHES PENNIES", Vector3(76.4, 0, 34.0), "c_press", Vector3(76.4, 0, 34.0), 90.0, "The penny press", "Press a penny"],
	"chair": ["in the clinic", 90, "FOR SOMEWHERE TO SIT THAT ISN'T A BED", Vector3(84.6, 0, 15.6), "armchair", Vector3(84.6, 0, 15.4), 35.0, "The comfortable chair", "Sit down for a minute"],
	"birds": ["by the ranger's bench", 110, "FOR THE BIRDS. THEY'VE ASKED", Vector3(90.4, 0, 50.4), "c_table", Vector3(90.4, 0, 50.4), 20.0, "The bird table", "See who's come"],
	"scope": ["at the edge", 130, "FOR SOMETHING THAT GOES FARTHER THAN TEN CENTS", Vector3(90.8, 0, 26.2), "m_scope", Vector3(90.8, 0, 26.2), 90.0, "The telescope", "Look through it"],
	"light": ["by the big pillow", 250, "WORLD'S LARGEST NIGHT-LIGHT. IT GOES WITH THE PILLOW", Vector3(32.6, 0, 48.4), "c_light", Vector3(32.6, 0, 48.4), 0.0, "World's largest night-light", "Sit under it"]}

## What's said when it goes up.
const UP := {
	"bus": ["It takes two of you to lift it down. It's got a tap, and a light, and a shelf for cups.", ["Gil", "Hot chocolate, at a bus stop. For nothing. I've had to sit down on a pear."], ["You", "Nobody ever gets off here."], ["Gil", "Nobody ever had a reason to. You watch."]],
	"press": ["It's got a wheel on the side as big as a hat.", ["Kit", "You put a penny in, and you turn it, and it comes out as something else."], ["You", "What does it come out as?"], ["Kit", "I don't know! It won't tell me! One a day, it says, or it gets silly."]],
	"chair": ["It's green, and it's had somebody's grandfather in it for forty years. You can tell.", ["Dr. Lindqvist", "It is not equipment. I have written it down as equipment."], ["Dr. Lindqvist", "You will sit. The machine will draw. I will not say anything, and then I will say something."]],
	"birds": ["It's a small table on a tall leg, with a roof. There are crumbs on it already. Nobody's put any crumbs on it.", ["Lou", "Put it up at nine. Had a line by ten past."], ["You", "What kind of birds?"], ["Lou", "Told them it was for birds. Didn't ask to see anything."]],
	"scope": ["It takes a minute to stop looking at your own eyelashes.", ["Lou", "Goes a good ways. Point it at Nebraska, you get Nebraska."], ["Flo", "Does it do people? There's somebody I like to wave to."], ["Lou", "Does anybody who's looking up."]],
	"light": ["It's the size of a rowboat, and it's shaped like a moon, and it's got a plug on it the size of a dog.", ["Walt", "It's in. It's all wired up. I haven't touched the switch."], ["Walt", "That's not mine to touch. You come back when it's dark."]]}

## Somebody gets off the bus every day, now. [the prop, its options, how big, which way, who it is, what goes on, and what it says when it's been before]
const RIDERS := [
	["suitcase", {}, 1.2, 20, "A suitcase", ["It's here by itself. It takes the cup in its handle.", "\"I've been to nineteen airports,\" it says. \"I thought I'd try somewhere on purpose.\""], "\"Twenty,\" it says. \"I had to change somewhere.\" It's saved you the sticker."],
	["gnome", {}, 1.3, 30, "A gnome", ["He's got a very small ticket, and it's been punched so often that it's mostly hole.", "\"I had a lawn,\" he says. \"We've agreed to see other people.\""], "\"I went by the lawn,\" he says. \"It's got a birdbath now.\" He finishes his cup. \"It's a nice birdbath.\""],
	["lavalamp", {}, 2.0, 30, "A lamp", ["It takes its time answering. You can see it thinking. It goes up, and it splits in two, and it comes back down.", "\"Yes, please,\" it says. \"Two sugars.\""], "\"Two sugars,\" it says, right away. It must have started thinking about it on the bus."],
	["scarecrow", {}, 0.85, 40, "A scarecrow", ["\"I've got the week off,\" he says. \"I told the crows. They've made me a card.\"", "It's a good card. They've all signed it. They've all signed it with a foot."], "He's on his way home, with a bag of corn under his arm. \"For the crows,\" he says. \"They're going to act surprised.\""],
	["hw_goose", {}, 1.5, 60, "A goose", ["It drinks yours. It drinks its own. It looks at you, as if you've been keeping something back.", "It's got a return ticket. It wants you to know that it's got a return ticket."], "It's using the other half of the ticket. It has two cups, and one for the road, and it stands in the road to drink it."],
	["m_snowman", {}, 0.9, 40, "A snowman", ["You hold out the cup, and you both look at it, and you both think it through.", "\"I'll just hold it near me,\" he says. \"I'd like to know what everybody's been talking about.\""], "\"I had a sip, last time,\" he says. \"I had to be carried.\" He looks at the cup. \"Worth it.\""],
	["d_tallphone", {}, 0.9, 30, "A telephone", ["It rings. You pick it up. \"Hello,\" it says. \"I'm outside.\"", "\"I can see that,\" you say.", "\"I know,\" it says. \"I just like to call ahead.\""], "It rings. \"It's me again,\" it says. \"Is this a good time?\" You say that it is. There's a long pause. \"They don't usually say yes,\" it says."],
	["mannequin", {}, 0.95, 40, "Somebody from a store window", ["She's never been out of the window. She keeps stopping, and holding quite still, and waiting for people to look at the coat.", "\"It is a nice coat,\" you say. She goes pink. She didn't know she could."], "She's got a different coat on, and she can't stop walking up and down in it. She has her chocolate on the move."],
	["cow", {}, 0.75, 50, "A cow", ["She was told there'd be a moon to jump over. There's been some mix-up with the brochure.", "You tell her about the lot. She says she'll have a look at it. She says she isn't promising anything."], "\"I cleared the lot,\" she says. She looks up at the sky for a while, the way you'd look at a ladder."],
	["m_duck", {}, 1.7, 60, "A duck", ["\"Ohio?\" says the duck.", "\"No,\" you say. \"Yawning Gap.\"", "The duck sits back down. It's got a book with it. It's fine."], "\"Ohio?\" says the duck. \"Still Yawning Gap,\" you say. \"Good,\" it says. \"I've got a chapter left.\""],
	["d_attendant", {}, 0.9, 30, "A chair, from a museum", ["It's looked after the same room for years. Nobody's ever asked what it'd like to look at.", "You turn it around, to face the mesas. When you go by later, it's telling them not to touch."], "It's come back to see how the mesas are. \"They're both still there,\" it says. \"You'd be surprised how often that isn't so.\""],
	["statue", {}, 0.7, 40, "A statue", ["He's been pointing at the same hill since they put him up. He got the bus to see what was on it.", "\"It was a bench,\" he says. \"It was a very nice bench.\" He has a sip. \"I can put my arm down now.\""], "He's pointing at you. \"Sorry,\" he says. \"Habit.\" He takes the cup with the other hand."]]

## Eleven pennies, and then they start coming out as pennies.
const PENNIES := [["The moon, yawning", "You find that you've got one, too."], ["A left mitten", "It's got a thumb. It's got the wrong thumb."], ["Somebody else's grandmother", "She looks as if she'd like you to eat something."], ["A very long word", "It goes around the edge twice, and it hasn't finished."],
	["The motel, from above", "There's a small person in the lot, holding up a penny."], ["A duck. It might be Ohio", "It depends how you hold it."], ["Room 11's door", "It's ajar. You hold it up to your ear. It's snoring."], ["Tuesday", "You'd know it anywhere."],
	["The same penny", "It's exactly the same as when it went in. It looks relieved."], ["A cart, with a duck on it", "The duck's facing forwards."], ["You", "You're holding a towel. Somebody's gotten your nose exactly right."]]
const MORE := ["It comes out as a dime. You're nine cents up.", "It comes out warm, with a small dent in it, as if it's slept on something.", "It comes out as Abraham Lincoln, laughing at something you've just missed."]

## What the machine draws. It isn't plugged into anybody.
const NAPS := [["It draws a hill. Then it draws a hill with somebody sitting on it.", "The one on the hill is you. You have your shoes off. It is a good result."], ["You only shut your eyes for a second. There's a blanket on you now.", "I do not know who put it there. I was holding the other end."],
	["It draws a straight line. It draws it for so long that you both lean in.", "It is concentrating. You are thinking about nothing. It has never seen it done so well."], ["All eight needles draw a different duck.", "This is not a symptom. This is only Wednesday."], ["It writes, in very small letters, DID YOU TURN OFF THE IRON.", "You did. I have checked. I also could not rest."],
	["You tell the ceiling about your day. The ceiling's heard worse.", "You said \"towel\" nineteen times. You said it kindly every time but one."], ["It draws eight people around a table. There's an empty chair.", "The chair is pulled out. It is for whoever comes in next. I believe that is you."], ["It doesn't draw anything. It hums.", "It hums when it is happy. I have not told it that I know."],
	["You wake up, and Dr. Lindqvist's asleep in the other one.", "I was not asleep. I was collecting data, lying down."], ["It draws a cup of coffee, and a cookie, and an arrow.", "The arrow points to my bottom drawer. It has betrayed me. ...You may have one."], ["It draws your whole life, quite small, all at once. There's plenty of paper left.", "That is the part I like. All of this, here. Look how much."]]

## [the prop, its options, how big, who's come]
const BIRDS := [["m_duck", {}, 0.7, "A duck. It's brought its own bread, and it isn't sharing."], ["m_pigeon", {}, 0.8, "A pigeon. It's got a message on its leg. It says YOU DON'T HAVE TO READ THIS."], ["hw_goose", {}, 0.62, "A goose. There were four others. They're not here now, and nobody's saying anything."], ["lavalamp", {}, 0.8, "It isn't a bird. It's doing its best. Lou's written it down as \"possibly a finch\"."],
	["d_paperboat", {}, 0.32, "A swan, or a very confident piece of paper."], ["d_teacup", {}, 0.6, "A teacup. There's somebody in it. All you can see is a beak, and a lot of steam."], ["c_teeth", {}, 1.5, "Reggie's teeth. They're pretending to be a robin. You pretend, too."], ["d_oddsock", {}, 0.7, "A sock. It hops. You look at it, and it stops hopping, and it's a sock."],
	["f_slipper", {}, 0.9, "A slipper, with something asleep in it. You go away again on tiptoe."], ["d_ball", {}, 0.6, "A ball. It's an egg. It's a ball. It's sat on itself, to be sure."], ["gnome", {}, 0.45, "He's not a bird, he says. He's just up here for the company."]]

const FAR := ["A lighthouse, a long way from any water. Somebody up there's looking through a telescope. You both wave. You both look behind you.", "A window with a light on. There's a man in it who can't sleep. He gets up and has a cookie. It seems to help.", "Nebraska. It's flatter than you'd think, and you'd thought it was flat.", "The interstate. All the trucks have got their lights on. From here it's somebody doing up a zipper.",
	"It's pointed the wrong way. You get a really good look at Walt's ear.", "Two people on a porch, not talking, in the way it takes about forty years to learn.", "A star. You look at it for a while. It twinkles in a way that says it's got company, and could you call back.", "A goat, on the left-hand mesa. He's got a telescope. He lowers it, slowly.",
	"A drive-in movie, forty miles off. You can't hear it. You make up all the words, and it's better.", "Somebody's laundry. It's got a dance going. It'll be sorry when the wind drops.", "The back of a sign. You'll never know what it says. It says WELCOME, though. You can tell by its shoulders."]

const LIT := ["The moths have come. They're all sitting facing it with their wings folded, like it's a movie.", "A trucker's pulled over to look. He says he can see it from the state line. He says he's been driving toward it since Tuesday.", "There's somebody asleep under it who's got a perfectly good bed. You step around them.", "The moon's come up. The two of them look at each other. Neither of them's going to say anything.",
	"Somebody's left a note on it. THANK YOU. I'M THIRTY-FOUR.", "It hums. It's the same tune everybody hums. It knows the whole of it.", "Sol's plumped the big pillow. It didn't need it. He says that it looked like a nice evening for it.", "You put your hand on it. It's as warm as a loaf.", "There's a line of very small shoes beside it. You don't ask.", "Nobody in town leaves a light on now. They don't have to. You did it for them.", "You sit down for a minute. It's a good minute. It goes on for an hour."]


func st() -> Dictionary: return G.flags.get_or_add("cans", {"in": {}, "n": {}, "day": {}})
func in_(k: String) -> float: return float(G.flags.get("cans", {}).get("in", {}).get(k, 0.0))
func full(k: String) -> bool: return in_(k) >= ALL[k][1] - 0.001
func lit() -> bool: return bool(G.flags.get("cans", {}).get("lit", false))
func n(k: String) -> int: return int(G.flags.get("cans", {}).get("n", {}).get(k, 0))
func fresh(k: String) -> bool: return String(G.flags.get("cans", {}).get("day", {}).get(k, "")) != s.fixup.today()
func rested() -> int: return int(G.flags.get("rested", 0))


## The day after the last, and from then on. The big one's put out when three of the others are full.
func on() -> bool: return G.day >= Days.DONE and rested() > 0 and not s.rounds.day.on()
func out(k: String) -> bool: return on() and (k != "light" or full(k) or ALL.keys().filter(full).size() >= 3)


# ---------------------------------------------------------------- what's there

## Told whenever people change places: puts out what ought to be out, and takes in whatever shouldn't be.
func settle() -> void:
	var p := s.town.p
	var want := {}
	for k: String in ALL:
		if not out(k): continue
		if not full(k): want["can_" + k] = "can"
		else: want["got_" + k] = "lit" if k == "light" and lit() else "up"
	if want.has("got_bus"): want["rider"] = "%s %d" % [s.fixup.today(), seen("bus")]
	if want.has("got_birds"): want["bird"] = "%s %d" % [s.fixup.today(), seen("birds")]
	var changed := false
	for id: String in ["rider", "bird"] + ALL.keys().map(func(k: String) -> String: return "can_" + k) + ALL.keys().map(func(k: String) -> String: return "got_" + k):
		if p.things.has(id) and (not want.has(id) or p.things[id].get("is", "") != want[id]):
			p.remove(id)
			changed = true
		if want.has(id) and not p.things.has(id):
			_make(p, id)
			p.things[id]["is"] = want[id]
			p.things[id].use = true
			changed = true
	if changed: p._mark_paths()


## Which one it is today. It stays till tomorrow, once it's been seen.
func seen(k: String) -> int: return n(k) - int(not fresh(k))


func _make(p: Place, id: String) -> void:
	var k := id.get_slice("_", 1)
	if id == "rider":
		var q: Array = RIDERS[seen("bus") % RIDERS.size()]
		s.town.add(q[0], 3.2, 48.0, q[3], q[1], {"id": id, "name": q[4], "s": q[2], "solid": true})
		p.things[id].verb = "Pour two"
		p.things[id].reach = 1.8
	elif id == "bird":
		var q: Array = BIRDS[seen("birds") % BIRDS.size()]
		s.town.add(q[0], ALL.birds[5].x, ALL.birds[5].z, 30, q[1], {"id": id, "name": "Somebody on the bird table", "s": q[2], "y": 1.27, "free": true})
		p.things[id].merge({"at": ALL.birds[5], "reach": 1.7, "verb": ALL.birds[8]}, true)
	elif id.begins_with("can_"):
		s.town.add("c_can", ALL[k][3].x, ALL[k][3].z, 30, {}, {"id": id, "name": "A coffee can", "solid": true})
		p.things[id].verb = "Read the label"
		p.things[id].reach = 1.6
	else:
		s.town.add(ALL[k][4], ALL[k][5].x, ALL[k][5].z, ALL[k][6], {"c": "4a7a5a"} if k == "chair" else {"on": lit()} if k == "light" else {}, {"id": id, "name": ALL[k][7], "solid": true})
		p.things[id].verb = ALL[k][8] if k != "light" or lit() else "Switch it on"
		p.things[id].reach = 2.2 if k == "light" else 1.7


# ---------------------------------------------------------------- what they do

func use(id: String) -> bool:
	if id == "rider": id = "got_bus"
	if id == "bird": id = "got_birds"
	var k := id.get_slice("_", 1)
	if not (id.begins_with("can_") or id.begins_with("got_")) or not ALL.has(k): return false
	if not s.fixup.quiet() or s.nights.on():
		await g.talk(["You've got somewhere to be. It'll keep."])
		return true
	if id.begins_with("can_"): await _pay(k)
	elif k == "light": await _under()
	elif not fresh(k): await g.talk([_again(k)])
	else: await _today(k)
	return true


func _pay(k: String) -> void:
	var to_go: float = ALL[k][1] - in_(k)
	if not G.did("can_" + k):
		G.done("can_" + k)
		await g.talk(["It's a coffee can, with a slot in the lid. \"%s.\"" % ALL[k][2]] + (["It's in Walt's writing. Under that it says NO RUSH, and that's in everybody's."] if ALL.keys().filter(func(q: String) -> bool: return G.did("can_" + q)).size() == 1 else []))
	if G.tips < 0.01:
		await g.talk(["It wants $%.2f more. There's nothing in your jar. It doesn't mind. It's a can." % to_go])
		return
	var all_ := minf(G.tips, to_go)
	var some := [5.0, 20.0].filter(func(d: float) -> bool: return d < all_ - 0.001)
	var words := some.map(func(d: float) -> String: return "Put $%d in" % int(d)) + [("Fill it up, $%.2f" if to_go <= G.tips + 0.001 else "Put it all in, $%.2f") % all_, "Not today"]
	var i := await g.ask("You", "$%.2f of $%d. There's $%.2f in your jar." % [in_(k), ALL[k][1], G.tips], words, words.size() - 1)
	if i < 0 or i == words.size() - 1: return
	var d: float = (some + [all_])[i]
	G.tips = maxf(0.0, G.tips - d)
	st()["in"][k] = float(ALL[k][1]) if d >= to_go - 0.001 else in_(k) + d
	G.save()
	Sound.play("ding", -4.0)
	if not full(k):
		g.ui.toast("In the can: $%.2f" % in_(k), "$%.2f to go." % (ALL[k][1] - in_(k)), UI.AMBER)
		return
	await _up(k)


func _up(k: String) -> void:
	await g.ui.fade(1.0, 0.5)
	for q in 3:
		Sound.play("thud", -4.0, 0.9 + q * 0.15)
		await g.wait(0.28)
	settle()
	if s.town.p.hits(g.you.position, 0.3): g.put_you(s.town.p.nearest_free(g.you.position), 0)
	g.cam(ALL[k][5] + Vector3(0.7, 0, 0.7), 9.0)
	await g.ui.fade(0.0, 0.5)
	Sound.play("win")
	await g.talk(UP[k])
	g.cam_back()


func _seen(k: String) -> int:
	var i := n(k)
	st()["n"][k] = i + 1
	st()["day"][k] = s.fixup.today()
	G.save()
	return i


func _again(k: String) -> String:
	return {"bus": "They've got a cup, and so have you. The next bus is tomorrow.", "press": "ONE A DAY, it says. It's put its own cover on.", "chair": "One a day, or you'd never get up.", "birds": "Still there. It looks at you. You look at something else, out of manners.", "scope": "It's steamed up. It says it's seen enough for one day, and so have you."}[k]


func _today(k: String) -> void:
	var i := _seen(k)
	match k:
		"bus":
			Sound.play("pop", -10.0, 0.8)
			var q: Array = RIDERS[i % RIDERS.size()]
			await g.talk(q[5] if i < RIDERS.size() else [q[6]])
		"press":
			Sound.play("creak", -6.0)
			await g.wait(0.5)
			Sound.play("clunk", -4.0)
			if i < PENNIES.size():
				g.ui.toast("Penny %d of %d" % [i + 1, PENNIES.size()], PENNIES[i][0] + ".", UI.AMBER)
				await g.talk(["%s. %s" % PENNIES[i]] + ([["Kit", "That's all eleven! I've never had anybody get all eleven!"], ["Kit", "I've had it a week. But still."]] if i == PENNIES.size() - 1 else []))
			else: await g.talk([MORE[i % MORE.size()]])
		"chair":
			var q: Array = NAPS[i % NAPS.size()]
			await g.ui.fade(1.0, 0.7)
			await g.wait(0.6)
			await g.ui.fade(0.0, 0.7)
			await g.talk([q[0], ["Dr. Lindqvist", q[1]]] if s.town.p.folk.has("Dr. Lindqvist") else [q[0], "There's a note on your knee, in very straight handwriting. \"%s\"" % q[1]])
		"birds": await g.talk([BIRDS[i % BIRDS.size()][3]])
		"scope":
			Sound.play("clunk", -8.0)
			await g.talk([FAR[i % FAR.size()]])


func _under() -> void:
	if not lit():
		if not s.favors.dark():
			await g.talk(["There's a switch as long as your arm. It's broad daylight. It'd be a waste.", "Come back when it's dark, or when the rooms are done."])
			return
		await _switch()
		return
	if not s.favors.dark(): await g.talk(["It's off, in the day. It gets its rest like anybody else."])
	elif not fresh("light"): await g.talk(["It's still on. So are you. One of you ought to go to bed."])
	else: await g.talk([LIT[_seen("light") % LIT.size()]])


## All of them, in the road, in the dark, and you've got the switch.
const CROWD := [["Maureen", 35.0, 52.6, 210], ["Walt", 30.2, 47.6, 110], ["Sol", 37.0, 52.6, 225], ["Doris", 30.4, 51.4, 150], ["Otis", 29.0, 46.4, 130], ["Bev", 28.4, 49.4, 95], ["Pim", 31.0, 45.8, 150]]

func _switch() -> void:
	await g.ui.fade(1.0, 0.8)
	G.hour = maxf(G.hour, 21.0)
	g.stage.relight()
	s.town.settle()
	for q: Array in CROWD:
		s.town.p.drop(q[0])
		s.town.p.person(q[0], q[1], q[2], q[3], "stand")
	g.put_you(Vector3(32.6, 0, 50.6), 180)
	g._trail.assign([g.you.position])
	g.cart.position = Vector3(26.6, s.town.p.floor_at(Vector3(26.6, 0, 46.6)), 46.6)
	g.cam(Vector3(34.2, 0, 51.0), 13.5)
	await g.ui.fade(0.0, 0.8)
	await g.talk(["Somebody must have said something. They've all come out in their slippers.", ["Walt", "It's either going to come on, or we'll all find out what a fuse sounds like."], ["Pim", "Count down! You have to count down!"], ["Otis", "From eleven?"], "Everybody looks at him. Of course from eleven."])
	await g.ui.fade(1.0, 0.25)
	Sound.play("clunk", -2.0)
	st()["lit"] = true
	st()["day"]["light"] = s.fixup.today()
	G.save()
	settle()
	await g.wait(0.7)
	await g.ui.fade(0.0, 1.6)
	Sound.play("win")
	await g.talk(["Oh.", ["Bev", "...Well, look at that. You can see everybody's face."], ["Doris", "I'd forgotten what color the road was, dear."], ["Sol", "(whispering) She's never had a night-light. All this time. Nobody asked."], ["Maureen", "I used to leave the lobby lamp on, love. So there'd be one. I can turn it off now."], "Nobody goes home for ages."])
	await g.ui.fade(1.0, 0.6)
	g.cam_back()
	s.town._part = "" # and everybody's back where they'd be
	s.town.settle()
	await g.ui.fade(0.0, 0.6)


# ---------------------------------------------------------------- what's said about them elsewhere

func notes() -> Array:
	if not on(): return []
	var out_ := []
	var not_met := 0
	for k: String in ALL:
		if not out(k): continue
		if full(k):
			if k == "light" and not lit(): out_.append(["Switch on the night-light, once it's dark", false])
			elif k == "press": out_.append(["Squashed pennies: %d of %d" % [mini(n(k), PENNIES.size()), PENNIES.size()], n(k) >= PENNIES.size()])
		elif G.did("can_" + k): out_.append(["The can %s: $%.2f of $%d" % [ALL[k][0], in_(k), ALL[k][1]], false])
		else: not_met += 1
	if not_met > 0: out_.append(["Coffee cans, out around town: %d still to find" % not_met, false])
	return out_


## One line for the card in the corner of a morning. Somewhere different every day.
func today() -> String:
	if not on(): return ""
	if out("light") and full("light") and not lit(): return "The night-light, once it's dark"
	var l := []
	for k: String in ALL:
		if not out(k): continue
		if not full(k):
			if not G.did("can_" + k): l.append("There's a coffee can %s" % ALL[k][0])
			elif G.tips >= ALL[k][1] - in_(k): l.append("There's enough in your jar to fill the can %s" % ALL[k][0])
		elif fresh(k): l.append({"bus": "Somebody's gotten off the bus", "press": "Squash a penny, at the gift shop", "chair": "Sit down for a minute, at the clinic", "birds": "Something's on the bird table", "scope": "Look through the telescope, at the edge", "light": "Sit under the night-light, once it's dark"}[k])
	return "" if l.is_empty() else l[rested() % l.size()]
