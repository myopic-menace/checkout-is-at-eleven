class_name Odds
extends RefCounted
## Kit's odd shelf. There's one thing on it, it's a different one every few days, and if you take it home it's on the bench in your room for good.
## State: G.flags.odd = {w: which few days it's for, k: what's out, sold: whether you've had it, seen: whether you've looked, got: [], n: {k: how often you've tried it}}

var g: Game
var s: Story

const FROM := 4 # Kit starts selling you things on day four
const STAY := 3
const SHELF := Vector3(84.5, 0, 33.4)
const BENCH := Vector3(55.55, 0, 7.6)

## What it is, how much, what's on its card, what Kit says once it's yours, and what it does. In the order they turn up.
const ALL := {
	"fog": ["A jar of fog", 6, "BEST KEPT SHUT.", "Keep it out of the sun. You'd just have a jar.",
		["You hold it up to the lamp. There's a very small lighthouse going around in there.", "You take the lid off. About ten minutes later you find your bed again, by feel.", "Somebody in there says, \"Is that the shore?\" You have to tell them it's a dresser."]],
	"sign": ["A sign for some other town", 9, "NOT FROM AROUND HERE.", "It came in the mail. There wasn't a return address. Well. There was, sort of.",
		["WELCOME TO MERTZ. POP. 4, and the 4's still wet.", "You look around the back, in case. COME AGAIN SOON, it says.", "Somebody's left a casserole under it. There's a card. FOR THE NEW ONE ON THE CORNER."]],
	"umbrella": ["An umbrella, used once", 7, "ONE CAREFUL OWNER. LANDED FINE.", "They came down in the lot with it. They said they wouldn't need it for going back.",
		["You put it up. It's raining under there, and only under there.", "You put it up. It's a nice day under there. Somebody's got a radio on, about two towels over.", "You put it up, and you're an inch off the floor, and you put it down."]],
	"clock": ["A clock from somewhere else", 10, "KEEPS PERFECT TIME. NOT OURS.", "Don't set it. I set it once, and I got a call.",
		["Ten past four, there. Somebody's going down the street, putting the lights on.", "It strikes nineteen. They must have had a long day.", "It's nearly noon. You can smell their lunch."]],
	"horn": ["A foghorn, desk size", 8, "DON'T.", "You've read the card. Everybody reads the card.",
		["You do. A light goes on along the walk, and somebody says sorry.", "You do. Nothing. Then one answers, a long way out past the mesas.", "You only lean on it. That's all it takes."]],
	"phone": ["A telephone with no wire", 11, "INCOMING ONLY.", "It rang twice this week. I didn't like to.",
		["You pick it up. \"Sorry,\" somebody says. \"I was just about to call you.\"", "It's the weather, for a town called Mertz. Rain, clearing late. Bring the goat in.", "\"Hello?\" \"Hello?\" \"No, you go.\" \"No, no. You.\" You leave them to it."]],
	"camera": ["A camera with one picture left", 12, "ONE PICTURE LEFT. MAKE IT A GOOD ONE.", "It said that when I got it. I've taken about forty.",
		["Click. ONE PICTURE LEFT.", "You look through it. It's this room, in the fall, with somebody else's coat on the bed.", "You turn it around, and you smile. You'll look back at this one and wonder who took it."]],
	"ball": ["A crystal ball, secondhand", 14, "SHOWS YESTERDAY. NO RETURNS.", "There isn't much call for it. Everybody's already seen it.",
		["Yesterday. You're making a bed. You've missed a corner.", "Yesterday. You're looking into a crystal ball.", "Yesterday. There's somebody in the doorway behind you, with a towel. It's you. You'd gone back for the towel."]]}


func st() -> Dictionary: return G.flags.get_or_add("odd", {"w": -1, "k": "", "sold": false, "seen": false, "got": [], "n": {}})
func got() -> Array: return G.flags.get("odd", {}).get("got", [])
func today() -> int: return G.day + int(G.flags.get("rested", 0))
func open() -> bool: return today() >= FROM
func left() -> int: return STAY - (today() - FROM) % STAY
func full() -> bool: return got().size() >= ALL.size()


## What's out today. The next one you haven't had, every few days.
func out() -> String:
	if not open(): return ""
	var o := st()
	var w := (today() - FROM) / STAY
	if int(o.w) != w:
		var l := ALL.keys()
		var from := l.find(o.k)
		var next := ""
		for i in range(1, l.size() + 1):
			if next == "" and not l[posmod(from + i, l.size())] in o.got: next = l[posmod(from + i, l.size())]
		o.merge({"w": w, "k": next if next != "" else String(o.k), "sold": next == "", "seen": o.seen and next == String(o.k)}, true) # the last one left goes on being the same one
	return "" if o.sold else String(o.k)


## Told whenever people change places.
func settle() -> void:
	var p := s.town.p
	var k := out()
	var changed := false
	for id: String in ["oddshelf", "oddbench"] + ALL.keys().map(func(q: String) -> String: return "mine_" + q): # somebody's gone back to an earlier save
		if p.things.has(id) and not (open() if id == "oddshelf" else not got().is_empty() if id == "oddbench" else id.trim_prefix("mine_") in got()):
			p.remove(id)
			changed = true
	if open() and not p.things.has("oddshelf"):
		s.town.add("o_shelf", SHELF.x, SHELF.z, 0, {}, {"id": "oddshelf", "name": "Kit's odd shelf", "solid": true})
		p.things["oddshelf"].merge({"use": true, "reach": 1.6}, true)
		changed = true
	for id: String in ALL:
		if p.things.has("odd_" + id) and id != k: p.remove("odd_" + id)
		if id == k and not p.things.has("odd_" + id):
			s.town.add("o_thing", SHELF.x, SHELF.z, 45, {"k": id}, {"id": "odd_" + id, "name": ALL[id][0], "y": 0.76, "s": 1.25, "free": true})
			p.things["odd_" + id].reach = 0.0 # it's the shelf you'd talk about
	if not got().is_empty() and not p.things.has("oddbench"):
		s.town.add("o_bench", BENCH.x, BENCH.z, 0, {}, {"id": "oddbench", "name": "The bench", "solid": true})
		p.things["oddbench"].reach = 0.0
		changed = true
	for i in got().size():
		var id := "mine_%s" % got()[i]
		if p.things.has(id) and absf(p.things[id].at.z - BENCH.z - (i - 3.5) * 0.48) < 0.1: continue
		p.remove(id)
		s.town.add("o_thing", BENCH.x, BENCH.z + (i - 3.5) * 0.48, 45, {"k": got()[i]}, {"id": id, "name": ALL[got()[i]][0], "y": 0.415, "free": true})
		p.things[id].merge({"use": true, "reach": 1.3}, true)
	if changed: p._mark_paths()


func use(id: String) -> bool:
	if id.begins_with("mine_") and ALL.has(id.trim_prefix("mine_")):
		var k := id.trim_prefix("mine_")
		var n := int(st().n.get(k, 0))
		st().n[k] = n + 1
		Sound.play({"horn": "honk", "phone": "ring", "clock": "tock", "camera": "camera"}.get(k, "pop"), -10.0)
		await g.talk([ALL[k][4][n % 3]])
		return true
	if id != "oddshelf": return false
	var k := out()
	var o := st()
	o.seen = true
	if k == "":
		if full(): await g.talk(["There's only a card on it, standing up by itself. ALL GONE TO A GOOD HOME."])
		else: await g.talk(["There's only the cloth, and a card. SOMETHING ELSE %s." % when().to_upper()])
		return true
	var q: Array = ALL[k]
	if not s.town.p.folk.has("Kit"):
		await g.talk(["%s, $%d. The card says %s There's nobody at the till. It'll keep." % [q[0], q[1], q[2]]])
		return true
	var i: int = await g.ask(q[0], "%s $%d, and it's here till %s. You've got $%.2f." % [q[2], q[1], "you want it" if last() else "tonight" if left() == 1 else "tomorrow" if left() == 2 else "the day after tomorrow", G.tips], ["Take it home", "Put it back"], 1)
	if i != 0: return true
	if G.tips < q[1]:
		await g.talk([["Kit", "You're a little short. If it goes back in the box, it'll be around again."]])
		return true
	G.tips -= q[1]
	o.sold = true
	o.got.append(k)
	G.save()
	Sound.play("ding")
	settle()
	s.town.settle()
	await g.talk([["Kit", q[3]]] + (["Kit throws in a bench, to stand it on. They're both in your room by the time you've got your change."] if o.got.size() == 1 else ["It'll be on the bench in your room."]) + ([["Kit", "That's the last of the odd ones. You've cleaned me out. Now they're just at yours."]] if full() else []))
	return true


## The only one left. It comes around again and again till you take it.
func last() -> bool: return st().got.size() == ALL.size() - 1


func when() -> String: return "tomorrow" if left() == 1 else "in %d days" % left()


## Said once, by Kit, after whatever else there was to say, whenever there's a new one out.
func hint() -> Array:
	if out() == "" or st().seen or st().get("told", "") == st().k: return []
	st().told = st().k
	return [["Kit", "There's something new on the odd shelf, if you like odd." if not got().is_empty() or int(st().w) > 0 else "I've started an odd shelf. It's for whatever's in the box that isn't anything. One at a time, or they talk."]]


func notes() -> Array:
	if not open(): return []
	var l := [["Kit's odd shelf: %d of %d in your room" % [got().size(), ALL.size()], true]] if not got().is_empty() else []
	var k := out()
	if k == "": return l
	if not st().seen: l.push_front(["There's something new on Kit's odd shelf, in the gift shop", false, "at:oddshelf"])
	else: l.push_front(["On Kit's odd shelf: %s, $%d. %s" % [ALL[k][0].to_lower().left(1) + ALL[k][0].substr(1), ALL[k][1], "It's the last one, and it'll wait" if last() else "It changes " + when()], false, "at:oddshelf"])
	return l
