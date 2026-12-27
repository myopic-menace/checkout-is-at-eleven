extends Favor
## Why is there always something?
## It's after the story, once a few things have gone wrong in town (see trouble.gd). When it's over, the box is yours to put things in.

const AT := Vector3(56.5, 0.95, 12.6) # clear of the catalog, or there's no getting at it
const IN_IT := ["\"Lights. (I'll put them back after. W.)\"", "\"Fruit, off the roof. Who's got a ladder? K.\"", "\"It's somebody's birthday. (It's always somebody's.) P.\"", "\"Something big, in the road. I know a tomato. L.\""]
## Who's at the meeting, and where. They've all got hold of a chair, or a cookie.
const THERE := {"Maureen": [56.8, 11.4, 0], "Nell": [58.3, 11.4, 0], "Walt": [52.0, 12.5, 60], "Bev": [53.5, 12.1, 40], "Doris": [51.7, 13.3, 80], "Otis": [55.0, 12.0, 20], "Pim": [57.8, 14.4, 250], "Gil": [59.3, 14.0, 260], "Kit": [54.0, 13.8, 40], "Lou": [60.7, 13.6, 270]}
## For each thing that's ever gone wrong: what you say about it, and who owns up. Only what you've really been had by comes up.
const OWN := {
	"lights": ["You unplugged your own lights.", "Walt", "I coiled them up first. I'm not an animal."],
	"washing": ["Somebody let the laundry out.", "Doris", "I only left the window open, dear. And whispered."],
	"gnomes": ["The gnomes were in on it.", "Gil", "They came up with it! I was against it! I was outvoted!"],
	"cases": ["Who does arithmetic on a suitcase?", "Nell", "I had help, sugar. He's five. He was the brains."],
	"plates": ["There were eleven plates, and ten people.", "Bev", "I can count, hon. I counted you."],
	"quiz": ["June gave me an exam.", "Maureen", "June's not in on it, love. We just told her you liked questions."],
	"stray": ["There was something in the road, as big as a truck. I had to push it.", "Lou", "It's a volunteer."],
	"card": ["It wasn't anybody's birthday.", "Pim", "It was somebody's."],
	"pairs": ["You mixed up your own socks.", "Doris", "I cried the whole way through, dear."],
	"race": ["And Leon, with the flags?", "Otis", "Leon doesn't know there's a box. Leon just likes flags."],
	"jars": ["That shelf never fell down.", "Gil", "I had to push it nine times. I build a very good shelf."],
	"chop": ["And forty people wanting soup?", "Bev", "No, that one was real, hon. That was only a Wednesday."],
	"pears": ["You put fruit on your own roof.", "Kit", "It took four of us. The squirrel wanted paying."],
	"tune": ["And the choir was one short.", "Maureen", "Mavis hid a tenor, love. He's been very good about it."]}


func _init() -> void:
	done_ = "Found out why there's always something"
	steps = [
		{"goal": "See what's in the box at the front desk", "at": "f_box", "do": _look},
		{"at": ["@Walt", "@Bev", "@Gil"], "goals": {"@Walt": "Ask Walt about the box", "@Bev": "Ask Bev about the box", "@Gil": "Ask Gil about the box"}, "do": _cover},
		{"goal": "There's a meeting in the lobby. Nobody's told you", "at": "@Maureen", "later": true, "wait": "Everybody's stopped talking whenever you come in. Whatever it is, it's tomorrow", "do": _meeting}]


## And not on top of the chair: it's one thing in the night at a time.
func opens() -> bool: return G.day >= 16 and int(G.flags.get("troubles_done", 0)) >= 3 and all.of("chair").over() and all.today() - int(all.of("chair").st().get("day", 0)) > 1
func early() -> bool: return opens()
func dress() -> void: if n() > 0 or all.offered(key): add("f_box", AT, 6, {}, "f_box", "A box with a slot in it")


## What's overheard on the way, the first few times you put something right.
func hint(times: int, w: String) -> Array:
	if n() > 0: return []
	match times:
		1: return [[w, "Was it fun? ...I mean, what a nuisance. For you."]]
		2: return ["You go back past the laundry. \"Was it too easy?\" says somebody. \"SHHH,\" says quite a lot of somebody else."]
		3: return ["There's a bit of paper on the ground. You pick it up. You pick everything up.", "\"THURSDAY: BEV. FRIDAY: ??? ANYBODY? PUT IT IN THE BOX.\""]
	return ["You go in for a clean cloth. There's a box on the front desk, with its lid off. Everybody in the lobby is not looking at it as hard as they can."] if times == 5 else ["The box on the front desk has a ribbon on it now. There's an arrow on the wall, pointing at it. The arrow's still wet."] if times == 8 else []


func _look(id: String) -> void:
	Sound.play("paper", -4.0)
	await g.talk(["It's a shoebox, with a slot in the lid. There's a label. PLEASE FOLD.", "You weren't going to look. It's only that it needed dusting, and it came open.", IN_IT[0], IN_IT[1], IN_IT[2], IN_IT[3],
		"There's about forty of them. They're all in different handwriting. One's in gravy.", "There's another label, inside the lid. THINGS THAT COULD GO WRONG.", ["You", "..."], ["You", "It's a complaints box. For things that haven't happened yet."]])
	got(id)


func _cover(id: String) -> void:
	match id:
		"@Walt": await g.talk([["Walt", "That's my lunch box."], ["You", "It's got a slot in it."], ["Walt", "For the lunch."], ["You", "It says THINGS THAT COULD GO WRONG."], ["Walt", "...You've never had my lunch."]])
		"@Bev": await g.talk([["Bev", "Those? Those are recipes, hon."], ["You", "\"Eleven plates, and only the one Mae.\""], ["Bev", "It's a kind of a casserole."]])
		_: await g.talk([["Gil", "Never seen it. Never seen it in my life. That isn't my writing."], ["You", "Which isn't?"], ["Gil", "That one. \"SHELF COMES DOWN.\" Or that one. ...That one's good, though, isn't it? You've got to admit that that one's good."]])
	if got(id): g.bark("They're all in on it. Whatever it is.")


func _in(who: String, q: Array) -> void:
	var b := s.town.p.folk.get(who) as Person
	if b == null: b = s.town.p.person(who, q[0], q[1], q[2])
	b.position = Vector3(q[0], s.town.p.floor_at(Vector3(q[0], 0, q[1])), q[1])
	b.turn(deg_to_rad(q[2]), true)
	b.pose = "stand"


func _meeting(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	room_for(Vector3(56, 0, 14.4), 7.0, THERE.keys())
	for who: String in THERE: _in(who, THERE[who])
	g.put_you(Vector3(55.0, 0, 16.4), 160.0)
	park(Vector3(52.6, 0, 19.6), 90)
	g.cam(Vector3(56.2, 0, 14.0), 7.0)
	await g.ui.fade(0.0, 0.4)
	await g.talk(["The whole lobby's full. They've got the good cookies out. Everybody turns around, and then everybody looks at something else.", ["Maureen", "We were just saying. What a nice ceiling."], ["Gil", "It's so high."], "You put the box down on the desk.",
		["You", "You do it on purpose."]])
	Sound.play("creak", -8.0)
	var did: Array = G.flags.get("troubles", []).filter(func(k: String) -> bool: return OWN.has(k))
	did = did.slice(maxi(0, did.size() - 3))
	if did.is_empty(): did = ["lights", "pears"]
	await g.talk(["Somebody's chair creaks. It goes on for some time."])
	for k: String in did: await g.talk([["You", OWN[k][0]], [OWN[k][1], OWN[k][2]]])
	await g.talk([["You", "But why?"], "They all look at Maureen. Maureen looks at the register. It's shut."])
	await g.talk([["Maureen", "You'd finished, love. All thirty beds. And then Walt saw you, down at the bus stop. Looking at the times."], ["Walt", "You had your hand on it."], ["You", "I was dusting it."]])
	await g.wait(0.9)
	await g.talk([["Bev", "...You were dusting it?"], ["You", "It was dusty."], "Nobody says anything. Somebody puts down a cookie.",
		["Maureen", "Only, we thought, if there was always some little thing. You'd never go off and leave it half done."], ["You", "I've got a mug here. It's got my name on it. I wasn't going anywhere."]])
	for who: String in THERE:
		var b := g.body(who) as Person
		if b: b.pose = "cheer" if who in ["Pim", "Kit", "Bev"] else "hold"
	Sound.play("aah", -8.0)
	await g.talk(["It goes around the lobby from one to the next, like somebody turning lamps on.", ["Gil", "So we can stop? Oh, thank goodness. I've been up since four, shaking a shelf."], "They start putting the chairs away. Nobody's putting them away very fast."])
	for who: String in THERE:
		var b := g.body(who) as Person
		if b: b.pose = "stand"
	await g.talk([["Pim", "But it's my turn on Thursday."]])
	var i := await g.ask("You", "It's gone quiet again. They're all being very careful not to look at you.", ["What was Thursday going to be?", "You'd better not stop, then.", "When's my turn?"])
	await g.talk([[["Pim", "I can't tell you! It's a surprise! ...It's got wheels."]], [["Maureen", "Are you sure, love? It's an awful lot of fruit."], ["You", "I like fruit."]], [["Walt", "Your what?"], ["You", "I live here. Don't I get a turn?"], "They look at each other. In all that planning, it had never come up."]][i] + ["Otis finds you a pencil. There's one slip left at the bottom of the box."])
	await _slip()
	await g.talk(["You fold it up, and you put it through the slot. All over the lobby, people put their fingers in their ears.", ["Maureen", "We won't know a thing about it. We'll be so surprised."], ["Gil", "I'll be amazed. I've been practicing."]])
	g.tip(4.0)
	g.postcard()
	got(id)
	g.cam_back()
	all.again()


## You choose what goes wrong tomorrow.
func _slip() -> void:
	var had: Array = G.flags.get("troubles", [])
	var l: Array = Trouble.ALL.keys().filter(func(k: String) -> bool: return not k in had)
	var some := []
	for i in 3: some.append(l[(all.today() * 5 + i * 3) % l.size()])
	if some[0] == some[1] or some[1] == some[2] or some[0] == some[2]: some = l.slice(0, 3)
	var i := await g.ask("You", "What could go wrong tomorrow?", some.map(func(k: String) -> String: return Trouble.ALL[k][1]))
	G.flags["box_pick"] = some[i]
	Sound.play("paper")


func pressed(id: String) -> bool:
	if id != "f_box" or not over(): return false
	if G.flags.has("box_pick"):
		await g.talk([["Your slip's in there. Somebody's written \"OOH\" on the back of it.", "It's full again. Somebody's put in the same one eleven times. It's the goose one. There isn't a goose one.", "There's a lot of whispering behind the office door. It stops. \"NOBODY'S IN HERE,\" says Gil."][all.today() % 3]])
		return true
	if await g.ask("You", "THINGS THAT COULD GO WRONG. There's a pencil on a string.", ["Put one in.", "Leave it to them."], 1) == 0:
		await _slip()
		g.bark("Nobody saw that.")
		G.save()
	return true
