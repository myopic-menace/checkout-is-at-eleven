class_name Hem
extends RefCounted
## Hem Street, past the cabins, where people go when they've finished being in town. Some of it's never open, some of it's open when
## there's somebody in, and there's one house that nobody lives in.

const TOP := 61 # how far down the backs of them are
## who: whose it is. at: how far along. w: how wide. off: there's no light on
const HOUSES := [
	{"who": "Walt", "at": 6, "w": 6, "c": "b8c4a0", "rc": "5a6a4a", "door": "8a4a34"},
	{"who": "Doris", "at": 15, "w": 7, "c": "e8c8c0", "rc": "7a4a5a", "door": "4a7a90"},
	{"who": "Gil", "at": 25, "w": 6, "c": "e8d080", "rc": "8a3a34", "door": "2a6a5a"},
	{"who": "", "at": 34, "w": 6, "c": "a8b8c0", "rc": "4a5260", "door": "6a4a7a"},
	{"who": "Dr. Lindqvist", "at": 55, "w": 6, "c": "d8e0e0", "rc": "3e6a6a", "door": "c8a040"},
	{"who": "Kit", "at": 64, "w": 6, "c": "d8a080", "rc": "5a4a6a", "door": "2a7a72"},
	{"who": "Maureen", "at": 73, "w": 7, "c": "ecd09a", "rc": "9a3a34", "door": "2a7a72"},
	{"who": "", "at": 83, "w": 6, "c": "9aa890", "rc": "5a5450", "door": "5a4a3a"}]
## Whose doormats have got something to say: [what it's called, which house, what's on it].
const MATS := [["mat1", 0, "MIND THE STEP.|(I FIXED IT.)", "b08a50"], ["mat2", 1, "SHOES OFF.|SOCKS WELCOME.", "d8a0a8"], ["mat3", 2, "YOU ARE STANDING|ON HISTORY", "e0b048"], ["mat4", 3, "", "c8b898"], ["mat5", 4, "WIPE EACH FOOT|SIX TIMES. SIX.", "8ab0b8"], ["mat6", 7, "NOBODY HOME", "8a7a68"]]

## What you get if you knock. In order, and then around again.
const KNOCKS := {
	"hem3": ["There's a brass plaque by the door. THE HOME OF GIL. ACTUAL SIZE.", "There's a slot, marked ADMISSION. Somebody's put a button in it.", "You can see the couch through the window. It's got a velvet rope around it."],
	"hem5": ["There's a form pinned to the door. TIME OF KNOCK. REASON FOR KNOCK. WERE YOU EXPECTING AN ANSWER.", "You knock. Something in there starts ticking. It stops when you stop.", "\"I am at the clinic,\" says the card. \"If I am not at the clinic, I am asleep. Please write down which.\""],
	"hem6": ["Everything on the porch has got a price tag on it. The porch is forty dollars.", "You press the bell. It's a music box. You have to wait for the end, or it's rude.", "There's a sign in the window. CLOSED. The sign's for sale."],
	"hem7": ["There's a lamp in the window. It's been left on for somebody.", "There's a bell, and a card. PLEASE RING FOR ATTENTION. You ring it. You stand up a bit straighter.", "Nobody's in. She'll be at the desk. There's a towel over the rail, folded in three, like a hotel."],
	"hem8": [["You knock.", "\"There's nobody in.\"", ["You", "You're in."], "\"I'm only answering the door.\""], ["You knock.", "\"Who is it?\"", ["You", "Housekeeping."], "\"I'm keeping it. Thank you.\""],
		["You knock.", "\"Is it raining?\"", ["You", "No."], "\"Then I needn't have stayed in.\""], ["You knock.", "\"Did you want something?\"", ["You", "No. I was just knocking."], "\"...It's a very good knock.\""],
		["You haven't knocked yet.", "\"Go on, then.\"", "You knock.", "\"There's nobody in.\""]],
	"barber": ["BACK AT THREE, says the card. It doesn't say who's back.", "One chair, one mirror, and one comb in a jar. The comb's asleep.", "There are three haircuts on the wall to pick from. They're all the same haircut."],
	"firehouse": ["YAWNING GAP FIRE DEPARTMENT. IN CASE OF FIRE, KNOCK LOUDER.", "There's a very shiny truck in there. It's got a dog bed in it. It's waiting for a dog.", "There's a board. DAYS SINCE LAST FIRE. Somebody's run out of numbers, and drawn a cake."]}

## Whoever's gone home for the night: where they are, and what they say there, once they've said everything they had for the day.
const HOME := {
	"Walt": [[10.9, 67.6, 30], ["This step's the first thing I ever fixed that stayed fixed. I miss it.", "That chair wobbles. I leave it. It's company.", "Listen to that. Nothing's dripping. I could cry.", "I had the evening off. I've spent it looking at the gutter. We've got an understanding."]],
	"Doris": [[18.6, 63.9, 40], ["Sit down, dear. Not there, that's Frank's. ...Oh, go on.", "I'm not so much as folding a napkin. I'm looking at one, though.", "I do like a knock. All day long it's buzzers.", "Socks off if you like, dear. I've got plenty."]],
	"Dr. Lindqvist": [[59.6, 67.6, 30], ["At home I do not measure anything. ...You blinked twice.", "This is my porch. My hypothesis is that it's nice.", "I bought a lawn chair. I fell asleep before I could observe it.", "My neighbors ask how I slept. I tell them. They have stopped asking."]],
	"Kit": [[68.6, 67.6, 30], ["I brought some work home. It's a snow globe. It wouldn't settle.", "I don't price things in the evening. ...What would you give me for the window box?", "It's quiet, isn't it? You couldn't sell that. I've tried.", "Everything in there's a second. I like a thing with something wrong with it."]]}

var g: Game
var s: Story
var _put := {} # which mats are out, and what they looked like when they were


## What there is to see of everybody's mail without being nosy. No. 1 first.
const BOXES := ["This one's Walt's. The hinge has been mended. So has the mend.", "This one's Doris's. There's a sock in it, with a stamp on.", "This one's Gil's. There's a price on it.", "There's nothing in it. It's a very hopeful sort of nothing.", "This one's Dr. Lindqvist's. There's a chart inside the lid. Letters, by day of the week.",
	"This one's Kit's. You open it, and there's a smaller mailbox in it.", "This one's Maureen's. It's all catalogs. Somebody's circled a lampshade.", "There's dust all over it, and a clean patch the size of a letter."]


## Two lines on a mat, in one.
static func says(i: int) -> String: return String(MATS[i][2]).replace("|", " ")
func which(id: String) -> int: return MATS.find_custom(func(q: Array) -> bool: return q[0] == id)
func _mats() -> Favor: return s.favors.of("mats")
func moved_in() -> bool: return _mats().over() # No. 4's got a doormat


func build(p: Place) -> void:
	_put = {}
	_lit = false
	var t := s.town
	var path := Color("b8a890")
	p.ground(48, 44, 3, 26, path, 12) # the lane down from Main Street
	p.ground(80, 44, 2, 25, path, 12) # and the other one
	p.ground(0, 70, 93, 4, Color("46444e"), 7)
	p.ground(0, 69, 93, 1, Color("b8a8a0"), 13)
	for i in HOUSES.size(): _house(p, i)
	_doris(p)
	_walt(p)
	_four(p)
	p.house("barber", 42, 50, 5, 5, {"c": "d8d0c0", "p": 13, "rc": "7a3a3a", "roof": "flat"})
	p.room("barber", "Barber", 42, 50, 5, 5, Color("c8c0b0"), 5, Color("8ab0a8"), 13)
	p.door(47, 52, 1, {"c": "c83a3a", "lock": "shut", "id": "barber", "name": "The barber's", "look": "."})
	p.window(47, 50, 1, 2)
	p.window(43, 55, 0, 3)
	t.add("sign", 47.5, 56.0, 40, {"t": "HAIRCUT", "w": 1.7, "h": 0.6}, {"solid": true})
	p.house("fire", 84, 52, 7, 5, {"c": "b04a3a", "p": 2, "rc": "5a4a48", "roof": "flat"})
	p.room("fire", "Fire station", 84, 52, 7, 5, Color("8a8a8a"), 7, Color("c8b8a0"), 13)
	p.door(85, 57, 0, {"c": "e8e0d0", "lock": "shut", "id": "firehouse", "name": "The fire station", "look": "."})
	p.window(87, 57, 0, 3)
	t.add("hydrant", 83.2, 58.0, 0, {}, {"id": "hydrant", "solid": true, "name": "The hydrant", "look": "It says TEST DAILY. Under that there's a list of days, with a nose print by most of them."})
	# somewhere for whoever's small
	for q: Array in [["swing", 42.6, 63.6, 0], ["slide", 45.4, 66.4, 90]]: p.put(q[0], q[1], q[2], q[3], {}, {"solid": true})
	t.add("sign", 2.4, 68.0, 20, {"t": "SCHOOL\n1/2 MILE", "w": 1.9, "h": 1.0}, {"id": "schoolsign", "name": "A sign", "solid": true, "look": "SCHOOL, HALF A MILE. A bell goes, a long way off. Somebody's late, and it isn't you."})
	t.add("sign", 52.0, 68.4, 20, {"t": "HEM STREET", "w": 2.1, "h": 0.55}, {"solid": true})
	for q: Array in [[13.6, 69.4], [32.6, 69.4], [47.4, 69.4], [62.4, 69.4], [82.4, 69.4]]: p.put("lamppost", q[0], q[1], 0, {}, {"solid": true})
	for q: Array in [[24.0, 76.4, 1], [58.0, 76.8, 0], [90.0, 76.4, 2]]: t.add("pine", q[0], q[1], q[0] * 40, {"n": q[2]}, {"solid": true})
	for i in 14: p.put("picket", 8.5 + i, 75.2, 0, {}, {"solid": true})
	for i in 10: p.put("hedge", 66.5 + i, 75.4, 0, {}, {"solid": true})
	p.put("car", 30.0, 71.0, 90, {"c": "7a9a5a"}, {"id": "hemcar", "name": "A parked car", "look": "There's a note under the wiper. NICE PARKING, it says. You read it twice. They mean it."})


func _house(p: Place, i: int) -> void:
	var q: Dictionary = HOUSES[i]
	var id := "hem%d" % (i + 1)
	var x: int = q.at
	var name_ := "No. %d" % (i + 1)
	var dark: bool = i == 7 or i == 3 and not moved_in()
	p.ground(x - 1, TOP + 5, int(q.w) + 2, 3, Color("7a8a3c"), 6)
	p.house(id, x, TOP, q.w, 5, {"c": q.c, "p": 9, "rc": q.rc, "chimney": i % 3 == 1, "lit": not dark})
	p.room(id, name_, x, TOP, q.w, 5, Color("8a6a4a"), 1, [Color("c8b890"), Color("e0c0b8"), Color("c0b080"), Color("a8b0c0")][i % 4], 8)
	p.ground(x + 3, TOP + 5, 1, 3, Color("b8a890"), 12)
	p.door(x + 3, TOP + 5, 0, {"c": q.door, "lock": "" if i == 0 else "shut", "id": id, "name": "%s, %s" % [name_, q.who] if q.who != "" else name_, "look": "" if i == 0 else "."})
	p.window(x + 1, TOP + 5, 0, 1)
	if int(q.w) > 6: p.window(x + 5, TOP + 5, 0, 1)
	p.window(x + int(q.w), TOP + 2, 1, 2)
	var porch := s.town.add("m_porch", x + 3.5, TOP + 5.02, 0, {"t": str(i + 1), "c": q.c, "off": dark}, {})
	if i == 3: _porch = porch
	if i in [1, 5, 6]: s.town.add("m_winbox", x + 1.4, TOP + 5.02, 0, {"c": q.door}, {"s": 0.6})
	p.put("mailbox", x + 5.4, TOP + 7.5, 0, {"c": q.door}, {"id": "hembox%d" % i, "name": "%s's mailbox" % name_, "look": BOXES[i]})
	if q.who != "" and i % 2 == 0: p.put("lawnchair", x + 0.8, TOP + 6.4, 160, {}, {"solid": true})
	p.spots[id] = Vector3(x + 3.5, 0, TOP + 7.2)


func _thing(p: Place, kind: String, x: float, z: float, turn: float, id: String, name_: String, look: String, o := {}, up := 0.0) -> void:
	p.put(kind, x, z, turn, o, {"id": id, "name": name_, "look": look} if up == 0.0 else {"id": id, "name": name_, "look": look, "y": up, "free": true})


## She's got the one chair she sits in.
func _doris(p: Place) -> void:
	p.put("bulb", 18.6, 63.4, 0, {"lc": "ffd0a0", "e": 1.6, "r": 6.0}, {"y": 2.3, "free": true})
	p.put("rug", 18.6, 63.8, 0, {}, {"free": true})
	p.put("armchair", 16.0, 63.4, 90, {"c": "c88a90"}, {"solid": true})
	_thing(p, "armchair", 16.0, 65.0, 90, "frankschair", "The other armchair", "Nobody sits in this one. It's been dusted, though. There's a peppermint on the arm.", {"c": "7a8a9a"})
	_thing(p, "dresser", 20.4, 61.6, 0, "dorisdrawer", "A chest of drawers", "The bottom drawer's shut a bit more carefully than the rest. You leave it that way.")
	_thing(p, "picture", 17.6, 61.08, 0, "frankpic", "A photograph", "A man with one end of a fitted sheet. He's laughing so hard that he's come out blurred. The sheet's come out fine.", {}, 0.001)
	p.put("lamp", 21.4, 64.8, 0, {}, {"solid": true})


## Everything in here works.
func _walt(p: Place) -> void:
	p.put("bulb", 9.0, 63.4, 0, {"lc": "ffd8a0", "e": 1.6, "r": 6.0}, {"y": 2.3, "free": true})
	_thing(p, "workbench", 7.6, 61.7, 0, "waltbench", "Walt's workbench", "Four of everything, in order of size. There's a gap with a label. LADDER. I WISH.")
	_thing(p, "clock", 10.4, 61.08, 0, "waltclock", "A kitchen clock", "It's an old one. It's been wound this morning. It's been wound every morning.", {}, 0.001)
	p.put("bed", 6.9, 64.4, 0, {"c": "6a8a5a"}, {"solid": true})
	_thing(p, "toolbox", 11.2, 63.8, 90, "walttoast", "A toolbox", "There's half a sandwich in the tray for the small screws. It's been put away tidily.")


## Nobody's in. It's very glad you came.
const HOOKS := ["There's a row of hooks, for coats. There's nothing on them yet.", "There's a hat and a coat. They're Walt's. He only put his head around the door.", "There's a hat, and two coats. One of them's really an apron. It says DINER on it.", "Three coats, and the hat. The hat's been forgotten so many times that it's really the house's hat.", "There's no hook left. Somebody's hung their coat on somebody else's coat. Nobody minds."]
const TABLE := ["Somebody's laid it for two. There's only been one visitor. It didn't like to say anything.", "It's laid for more of them every night. There's still only the one chair. They take turns."] # and once there's a coat on the hooks

func _four(p: Place) -> void:
	if moved_in(): _light(p)
	p.put("rug", 37.4, 63.8, 0, {}, {"free": true})
	_thing(p, "armchair", 37.4, 62.2, 0, "fourchair", "A chair", "There's only the one. It's facing the door.", {"c": "8a6a9a"})
	_thing(p, "table", 35.2, 63.4, 0, "fourtable", "A table", TABLE[0])
	_lay(p, 2)


func _lay(p: Place, many: int) -> void:
	if is_instance_valid(_laid): _laid.queue_free()
	_laid = p.put("j_laid", 35.2, 63.4, 0, {"n": many}, {"y": 0.79, "free": true})


var _porch: Node3D # No. 4's
var _laid: Node3D
var _lit := false

func _light(p: Place) -> void:
	_lit = true
	p.put("bulb", 37.0, 63.4, 0, {"lc": "ffc890", "e": 1.7, "r": 6.0}, {"y": 2.3, "free": true})


# ---------------------------------------------------------------- who's in, and what's out

## Whoever's got nothing left to say, and nobody waiting for them, goes home in the evening.
func guests(extra: Dictionary) -> void:
	if not _quiet() or s.town.part() != "eve": return
	var wanted: Array = s.targets(s.now) + s.town.jobs().map(func(q: Dictionary) -> String: return q.at) + s.between.errands()
	for who: String in HOME: if not extra.has(who) and not "@" + who in wanted and s.town.heard(who): extra[who] = HOME[who][0]


func _quiet() -> bool: return s.favors.on() and not s.now.has("live")
func home(who: String) -> bool:
	return HOME.has(who) and s.town.p.folk.has(who) and s.town.p.folk[who].position.distance_to(Vector3(HOME[who][0][0], 0, HOME[who][0][1])) < 2.0


func settle() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p) or not p.things.has("hem2"): return
	_open("hem2", home("Doris"))
	_open("hem4", moved_in())
	if moved_in() and not _lit: # it's only just been asked in
		_light(p)
		if is_instance_valid(_porch): _porch.queue_free()
		_porch = s.town.add("m_porch", HOUSES[3].at + 3.5, TOP + 5.02, 0, {"t": "4", "c": HOUSES[3].c}, {})
	var since := s.favors._since(int(_mats().st().get("day", 0))) if moved_in() else 0
	var many := clampi((since + 1) / 2, 0, HOOKS.size() - 1)
	if not p.things.has("fourhook") or p.things["fourhook"].many != many:
		p.remove("fourhook")
		s.town.add("j_hooks", 38.8, TOP + 0.08, 0, {"n": many}, {"id": "fourhook", "name": "The coat hooks", "look": HOOKS[many], "free": true})
		p.things["fourhook"].many = many
		p.things["fourtable"].look = TABLE[mini(many, 1)]
		_lay(p, 2 + mini(many, 2))
	var l: Array = _mats().at()
	for i in MATS.size():
		var o := {"bare": true} if l[i] < 0 else {"t": MATS[l[i]][2] if l[i] != 3 else _mats().words(), "c": MATS[l[i]][3]}
		if _put.get(i) == str(o) and p.things.has(MATS[i][0]): continue
		_put[i] = str(o)
		p.remove(MATS[i][0])
		s.town.add("j_mat", HOUSES[MATS[i][1]].at + 3.5, TOP + 5.72, 0, o, {"id": MATS[i][0], "name": "A doormat" if l[i] >= 0 else "Where a doormat goes", "free": true, "y": 0.1})
		p.things[MATS[i][0]].look = "."
		p.things[MATS[i][0]].reach = 1.0


func _open(id: String, open_: bool) -> void:
	var p := s.town.p
	var dd: Dictionary = p.things[id].door
	if open_ == (dd.lock == ""): return
	if open_:
		p.unlock(id)
		p.things[id].look = "" # there's nothing to do to an open door
	else:
		var r: Rect2i = p.houses[id].rect
		if g.place == p and Rect2(r).grow(0.3).has_point(Vector2(g.you.position.x, g.you.position.z)): return # not with you in it
		p.lock(id, "shut")
		p.things[id].look = "."


func use(id: String) -> bool:
	if which(id) >= 0:
		var i: int = _mats().at()[which(id)]
		var it: String = "" if i < 0 else says(i) if i != 3 else _mats().words().replace("|", " ")
		await g.talk(["There's a clean patch, where a doormat was." if i < 0 else "\"%s\"" % it if it != "" else "There's nothing on it. It's just a doormat, waiting to be asked."])
		return true
	if id == "hem2":
		await g.talk([_next(id, ["Doris is out. There's a card for the milkman. \"Home by dark, dear. If it's socks, use the slot.\"", "It smells of clean sheets from here, and the door's shut.", "There's nobody in till the evening. There's a lamp on for the furniture."])])
		return true
	if id == "hem4":
		await g.talk([_next(id, ["There's nobody at No. 4. There hasn't been for years. The step's been swept, though.", "You knock. It's the sort of quiet you get when somebody's holding their breath.", "You look in at the window. There's one chair in there. It's facing the door."])])
		return true
	if not KNOCKS.has(id): return false
	Sound.play("thump", -8.0, 1.6)
	var l: Variant = _next(id, KNOCKS[id])
	await g.talk(l if l is Array else [l])
	return true


func _next(id: String, l: Array) -> Variant:
	var had: Dictionary = G.flags.get_or_add("knocks", {})
	var i := int(had.get(id, 0))
	had[id] = i + 1
	return l[i % l.size()]


## At home there's always one more thing. It's a different one tomorrow.
func chat(who: String) -> bool:
	if not home(who) or not s.town.heard(who): return false
	var had: Dictionary = G.flags.get_or_add("at_home", {})
	var q: Array = had.get(who, [0, -1])
	if int(q[1]) == s.favors.today(): return false
	had[who] = [int(q[0]) + 1, s.favors.today()]
	g.bark(HOME[who][1][int(q[0]) % HOME[who][1].size()], g.body(who))
	return true
