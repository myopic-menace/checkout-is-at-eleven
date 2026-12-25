class_name Sandbox
extends RefCounted
## Just the motel: no story, no last day, and a town that's set up the way you like it. It's a saved game like any other, which starts
## where the story leaves off (see rounds.gd). What it was set to is in G.flags.sandbox, and it can be changed at any time from the
## noticeboard in the lobby. Nobody in it ever says anything about the story: what they've got to say is in patter.gd.

var g: Game
var s: Story
var r: Rounds
var pending := {} # what's been picked, while somebody's being made to live in it
var nosy := Nosy.new()
var field := Field.new()
var _nodes: Array = []
var _for := ""

## What can be set: [its name, and what each of the five notches is called]
const DIALS := {
	"strange": ["How strange", ["Hardly", "A bit", "The usual", "Very", "Good grief"], ["Dreams stop in bed. Nothing gets out.", "Now and then a dream gets out, if it's left.", "Leave a room too long and its dream comes out after you.", "Two rooms a day won't wait.", "Hardly anything waits. Bring a coat."]],
	"nosy": ["How nosy", ["Not at all", "Hardly", "The usual", "Very", "They know already"], ["You could ride through on a horse. Nobody'd look up.", "Somebody might ask how you are.", "They notice things. They'll mention it.", "Everybody's got a window, and they're all at it.", "They've got what you had for lunch in the paper. You haven't had lunch."]],
	"unlucky": ["How unlucky", ["Not at all", "Hardly", "The usual", "Very", "Cursed"], ["Nothing ever goes wrong.", "Something goes wrong about once a week.", "Something goes wrong every other day.", "Something goes wrong most days.", "If it can fall off, it's fallen off."]],
	"busy": ["How busy", ["Quiet", "Steady", "The usual", "Busy", "Heaving"], ["Two rooms a day.", "Three rooms a day.", "Three to five, depending on the day.", "Five rooms a day.", "Six rooms a day, and a line."]],
	"generous": ["How generous", ["Tight", "Careful", "The usual", "Kind", "Silly with it"], ["Half tips. They'll say thank you.", "Tips are a bit thin.", "What people usually leave.", "Tips and a half.", "Double tips, and they'll come back to add some."]],
	"close": ["How the guests get on", ["Strangers", "Nodding", "The usual", "Thick as thieves", "It's like a play"], ["They keep themselves to themselves.", "The odd good morning.", "Friendships, feuds, and the odd romance.", "Something's always going on between two of them.", "Everybody's got something to do with everybody."]],
	"odd": ["Who turns up", ["Regulars", "Mostly regulars", "The usual", "All sorts", "Anybody at all"], ["The same few faces.", "Somebody new, now and then.", "It depends what sort of motel you make it.", "New people most days.", "Nobody's checked who any of these people are."]]}
const NOTCH := [0.0, 0.5, 1.0, 1.5, 2.0]
## Ways of setting them all at once: [its name, what's said about it, strange, nosy, unlucky, busy, generous, close, odd, how many odd rules]
const STARTS := [["An ordinary week", "Everything how it comes, and one odd rule.", 2, 2, 2, 2, 2, 2, 2, 1], ["Out of season", "Quiet. Two rooms, long shadows, and nothing in a hurry.", 1, 0, 1, 0, 2, 2, 1, 0],
	["A full moon", "Dreams all over the road.", 4, 2, 2, 2, 3, 3, 3, 1], ["The height of summer", "Six rooms a day and everybody knows everybody.", 2, 4, 2, 4, 2, 4, 4, 0],
	["One of those weeks", "If it can go wrong, it has, twice.", 3, 2, 4, 2, 1, 3, 2, 1], ["Everything at once", "You asked for it. It says so on the form.", 4, 4, 4, 4, 4, 4, 4, 3]]

## Things that are so in this town and no other: [its name, what's said about it]
const RULES := {
	"any": ["A different one every week", "Whatever's odd this week, it won't be next week. It'll be something else."],
	"night": ["It's always evening", "The sun went for a lie-down in March, and nobody's liked to knock."],
	"paper": ["Walls like paper", "Every room's got two dreams in it."],
	"sheep": ["Somebody left a gate open", "There are sheep. There are sheep in everything."],
	"swap": ["Everybody's swapped jobs", "It was for a day. It was a good day. Nobody can remember who they were."],
	"boss": ["The Squirrel's in charge", "It won the motel at cards. It's got one thing it wants done every day, and it pays."],
	"tiny": ["Small towels", "The towels are the right size. It's you."],
	"giant": ["Mind your head", "You had the big breakfast. You had all of it."],
	"wind": ["It never stops blowing", "Hold on to your hat. That isn't your hat."],
	"bounce": ["They've had the road resprung", "The council did it. They'd some mattresses left over."],
	"doors": ["The numbers have moved", "Room 5's behind Room 9. Room 9's behind Room 2. Knock first."],
	"hurry": ["Nothing keeps", "Every room there is needs doing now."],
	"dozy": ["They've all dropped off", "The whole town's asleep on its feet. It gets on with things. It's rather good at it."],
	"quiet": ["Half of them have gone to the coast", "It's you, and whoever missed the coach."],
	"float": ["There isn't much gravity", "They're expecting some more on Thursday."]}

## Things worth doing, in no order. Each is worth a stamp: [what's counted, how many, what it says on the card]
const AIMS := [["rooms", 3, "Make three beds"], ["back", 1, "Walk a dream back to bed"], ["caught", 10, "Catch ten things in the street"], ["trouble", 1, "Put one thing right that went wrong"], ["rooms", 15, "Make fifteen beds"], ["mixed", 1, "Let two dreams find each other"],
	["back", 5, "Walk five dreams back to bed"], ["trouble", 5, "Put five things right"], ["weeks", 1, "See a week out"], ["whims", 3, "Do three things for The Squirrel, if it's ever in charge"], ["caught", 50, "Catch fifty things in the street"], ["rooms", 50, "Make fifty beds"], ["out", 12, "Let a dozen dreams out. It's not a competition"],
	["mixed", 6, "Let six pairs of dreams find each other"], ["back", 20, "Walk twenty dreams back to bed"], ["trouble", 20, "Put twenty things right"], ["weeks", 4, "See a month out"], ["rooms", 150, "Make a hundred and fifty beds"], ["field", 10, "Fill the field over the road"], ["weeks", 11, "Eleven weeks. Of course it's eleven"]]


func on() -> bool: return G.flags.has("sandbox")
func set_() -> Dictionary: return G.flags.get("sandbox", {})
func dial(k: String) -> int: return clampi(int(set_().get(k, 2)), 0, 4)
func rule(k: String) -> bool: return on() and k in rules()


## What's odd at the moment. "A different one every week" is whichever that comes to.
func rules() -> Array:
	var l: Array = set_().get("rules", [])
	if not "any" in l: return l
	var out := l.filter(func(k: String) -> bool: return k != "any")
	var free := RULES.keys().filter(func(k: String) -> bool: return k != "any" and _goes(k, out))
	var n := r.season.rested() / 7 # they each have a turn before any has another
	out.append(free[(int(set_().get("seed", 1)) + n * (5 if free.size() % 5 else 3)) % free.size()])
	return out


## Whether it can be so at the same time as these are.
static func _goes(k: String, l: Array) -> bool:
	if k in l: return false
	for q: Array in [["tiny", "giant"], ["bounce", "float"]]:
		if k in q and (q[0] in l or q[1] in l): return false
	return true


static func usual() -> Dictionary: return start(0)


static func start(i: int) -> Dictionary:
	var q: Array = STARTS[i]
	var out := {"start": i, "seed": randi() % 1000000, "rules": []}
	for j in DIALS.size(): out[DIALS.keys()[j]] = int(q[2 + j])
	for j in int(q[-1]):
		var l := RULES.keys().filter(func(k: String) -> bool: return _goes(k, out.rules) and (k == "any") == (j == 0))
		out.rules.append(l[randi() % l.size()])
	return out


# ---------------------------------------------------------------- setting it up

## The page it's all set on. From the title it's a new game; from the noticeboard it's the one you're in.
func page(fresh: bool) -> void:
	var q: Dictionary = pending if fresh else set_().duplicate(true)
	q.merge(usual()) # anything that's not been set
	if fresh: pending = q
	var turn := func(k: String) -> Callable: return func(way: int) -> void: q[k] = wrapi(int(q[k]) + way, 0, 5)
	var rows := [[func() -> String: return "Start from: " + STARTS[int(q.start)][0], func(way: int) -> void: q.merge(start(wrapi(int(q.start) + way, 0, STARTS.size())), true), 1, func() -> String: return STARTS[int(q.start)][1]]]
	for k: String in DIALS: rows.append([func() -> String: return "%s: %s" % [DIALS[k][0], DIALS[k][1][int(q[k])].to_lower()], turn.call(k), 1, func() -> String: return DIALS[k][2][int(q[k])]])
	for i in 3:
		rows.append([func() -> String: return "%s: %s" % [["An odd rule", "And another", "And one more"][i], RULES[q.rules[i]][0].to_lower() if i < q.rules.size() else "none"], _turn_rule.bind(q, i), 1, func() -> String: return RULES[q.rules[i]][1] if i < q.rules.size() else "Something that's so in this town, and nowhere else."])
	if fresh:
		rows.append(["Open up", func() -> void: g._new(), 0, "Nothing here is forever. The bulletin board in the lobby changes any of it."])
		rows.append(["Not today", g.close_top])
		g._over(Mini.Menu.new({"head": "Just the motel", "sub": "No story. As many days as you like.", "rows": rows, "back": g.close_top, "shade": 0.8, "at": rows.size() - 2}))
		return
	var out := func() -> void:
		var was := set_().duplicate(true)
		G.flags["sandbox"] = q
		if str(was) != str(q): _changed()
		g.close_top()
	rows.append(["That'll do", out])
	g._over(Mini.Menu.new({"head": "The bulletin board", "sub": "It takes effect as soon as you let go of the pin.", "rows": rows, "back": out, "shade": 0.8, "at": rows.size() - 1}))


static func _turn_rule(way: int, q: Dictionary, i: int) -> void:
	var l: Array = q.rules
	var free: Array = RULES.keys().filter(func(k: String) -> bool: return i < l.size() and l[i] == k or _goes(k, l.filter(func(w: String) -> bool: return l.find(w) != i)))
	if i >= l.size():
		if not free.is_empty(): l.append(free[0] if way > 0 else free[-1])
		return
	var to := free.find(l[i]) + way
	if to < 0 or to >= free.size(): l.remove_at(i)
	else: l[i] = free[to]


func _changed() -> void:
	G.flags["sand_ties"] = NOTCH[dial("close")]
	G.flags["sand_guests"] = NOTCH[dial("odd")]
	_for = ""
	s.town._part = ""
	if s.town.p: s.town.settle()
	s.town.fed(false)
	g.stage.relight()


## The housekeeper's been made. This is where the story would have started.
func open_up() -> void:
	G.flags["sandbox"] = pending
	pending = {}
	for q: Array in Game.TOOLS: G.done("tool_" + q[0])
	for q: Array in Story.MORE: G.flags[q[0]] = true
	G.flags["sand_ties"] = NOTCH[dial("close")]
	G.flags["sand_guests"] = NOTCH[dial("odd")]
	G.flags["rested"] = 0
	G.tips = 10.0
	G.step_id = "rest"
	G.day = Days.DONE
	G.hour = 9.0
	G.save()


func welcome() -> void:
	if not on() or G.did("sand_hello"): return
	G.done("sand_hello")
	var who := "Maureen" if not rule("boss") else "The Squirrel"
	await g.talk([["Maureen", "You'll be the new one. There's no form. There was a form, but it wandered off."], ["Maureen", "Rooms need doing, dreams need putting back, and there's no last day. I looked."],
		["Maureen", "There's a bulletin board next to the couch, if you'd like the town any different. It listens. It's the only thing here that does."]])
	for k: String in rules(): await g.talk([["Maureen", RULES[k][0] + ". " + RULES[k][1]]])
	if who != "Maureen": await g.talk([["The Squirrel", "I'm the owner! Since Tuesday! Do you like nuts? Doesn't matter!"]])


# ---------------------------------------------------------------- what it does to the days

## How many rooms there are today, if it's got a view.
func rooms(usual_: int) -> int: return usual_ if not on() else [2, 3, usual_, 5, 6][dial("busy")]
func tips(d: float) -> float: return d if not on() else snappedf(d * [0.5, 0.75, 1.0, 1.5, 2.0][dial("generous")], 0.05)
func hour() -> float: return 21.0 if (rule("night") or r.trouble.dark()) and G.place == "town" else G.hour


## Told once the rooms are dealt, and before anybody's said how long they'll wait.
func deal(out: Array, rng: RandomNumberGenerator) -> void:
	if not on(): return
	if rule("paper"):
		for q: Dictionary in out:
			if q.get("with", "") == "" and not q.has("as"): q["with"] = r.mash.partner(q.key, rng, out.map(func(w: Dictionary) -> String: return w.key))
			if q.get("with", "") != "": q["plain"] = false
	if rule("sheep"): for q: Dictionary in out: q["twist"] = "sheep"
	if rule("doors"):
		var l := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12]
		for q: Dictionary in out: q["room"] = l.pop_at(rng.randi() % l.size())


func hurry(out: Array) -> void:
	if not rule("hurry"): return
	for i in out.size(): if not out[i].has("as") and Mash.has(out[i].key): out[i]["wait"] = maxi(int(out[i].get("wait", -1)), 1 + i / 2)


# ---------------------------------------------------------------- what it does to the town

## Everybody where they'd be, if they were who they usually are.
func spots(usual_: Dictionary) -> Dictionary:
	if not rule("swap") and not rule("quiet"): return usual_
	var out := usual_.duplicate()
	var l: Array = usual_.keys()
	if rule("swap"): for i in l.size(): out[l[i]] = usual_[as_(l[i])]
	if rule("quiet"): for i in l.size(): if i % 2 and not l[i] in ["Maureen", "Bev", "Kit", "Walt", "Gil"]: out.erase(l[i])
	return out


## Who they are today.
func as_(who: String) -> String:
	if not rule("swap"): return who
	var l: Array = Town.SPOTS.keys()
	var i := l.find(who)
	return l[(i + 7) % l.size()] if i >= 0 else who


func dress() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p): return
	var now := str(rules()) + str(on()) + str(p.get_instance_id()) + str(whim().get("done", ""))
	if now == _for: return
	_for = now
	for q: Array in r.loose._shy.duplicate(): if not is_instance_valid(q[0]) or q[0] in _nodes: r.loose._solid(q)
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_nodes = []
	for id: String in p.things.keys(): if id.begins_with("sand_"): p.things.erase(id)
	if not on(): return
	_nodes.append(s.town.add("cork", 50.12, 16.3, 90, {}, {"id": "sand_board", "name": "The bulletin board", "free": true}))
	p.things["sand_board"].at = Vector3(51.0, 0, 16.4)
	p.things["sand_board"].use = true
	if rule("sheep"):
		var rng := RandomNumberGenerator.new()
		rng.seed = int(set_().get("seed", 1))
		var taken := []
		for i in 16:
			var at: Vector3 = r.loose._spot(rng, i % Loose.AREAS.size(), taken, 3.0)
			var n := s.town.add("d_sheep", at.x, at.z, i * 67, {"n": 0, "hat": i % 4}, {"id": "sand_sheep%d" % i, "name": "A sheep", "free": true, "look": ["Baa.", "It's reading the menu. It's got as far as \"grass\".", "It's on its lunch.", "It'd like to speak to whoever's in charge of the gate.", "It was here first. It's got a photograph.", "It's counting you.", "Its name's Kevin. It's got it on a badge.", "It says it's with the coach party."][i % 8]})
			n.set_meta("always", true)
			_nodes.append(n)
			r.loose.shy(p, n)


func guests(here: Dictionary) -> void:
	if not on(): return
	if rule("boss"): here["The Squirrel"] = [59.0, 15.4, 20, 0.45]
	else: here["The Squirrel"] = []
	if rule("dozy"):
		for who: String in Town.SPOTS:
			if not here.has(who) and Town.SPOTS[who].has(s.town.part()):
				var q: Array = spots(Town.SPOTS).get(who, {}).get(s.town.part(), [])
				if not q.is_empty(): here[who] = q.slice(0, 3) + ["asleep"]
	field.guests(here)


var _odd := false # there's something going on with the floor


func tick(dt: float) -> void:
	nosy.tick(dt)
	field.tick(dt)
	if not on() or G.place != "town" or g.busy > 0 or g.robot or r.loose._in != "" or r.bell.on: return
	if _odd: # some of it might have been taken off the board
		if not rule("wind"): g.push = Vector3.ZERO
		if not rule("bounce") and not rule("float"): g.jump = 0.0
	_odd = rule("wind") or rule("bounce") or rule("float")
	if rule("wind"): g.push = Vector3(1, 0, 0).rotated(Vector3.UP, r._t * 0.11) * 0.8 * (0.5 + 0.5 * sin(r._t * 0.9))
	if rule("bounce"): g.jump = absf(sin(r._t * 7.0)) * 0.5 * clampf(g.you.speed / 3.0, 0.0, 1.0)
	elif rule("float"): g.jump = 0.4 + sin(r._t * 1.5) * 0.2


func size() -> float: return 0.55 if rule("tiny") else 1.6 if rule("giant") else 1.0


# ---------------------------------------------------------------- things to aim at

## One more of something. When there've been enough of them, there's a stamp in it.
func count(k: String, n := 1) -> void:
	var l: Dictionary = G.flags.get("tally", {})
	var was := int(l.get(k, 0))
	l[k] = was + n
	G.flags["tally"] = l
	if rule("boss"): _whim(k, n)
	if not on(): return
	for q: Array in AIMS:
		if q[0] == k and was < int(q[1]) and was + n >= int(q[1]):
			Sound.play("win", -8.0)
			g.ui.toast("A stamp: %s" % q[2], "%d of %d on the card." % [stamps(), AIMS.size()], UI.PINK)
			g.tip(5.0)
			g.postcard()


func stamps() -> int: return AIMS.filter(func(q: Array) -> bool: return int(G.flags.get("tally", {}).get(q[0], 0)) >= int(q[1])).size()


## The card, for the notes: how it's going, and the next three things on it.
func notes() -> Array:
	if not on(): return []
	var l: Dictionary = G.flags.get("tally", {})
	var out := [["Stamps on your card: %d of %d" % [stamps(), AIMS.size()], stamps() == AIMS.size()]]
	for q: Array in AIMS:
		var n := int(l.get(q[0], 0))
		if n < int(q[1]) and out.size() < 4 and (q[0] != "whims" or rule("boss")): out.append(["%s%s" % [q[2], "" if int(q[1]) == 1 else ". %d so far" % n], false])
	var w := whim()
	if not w.is_empty(): out.push_front(["For The Squirrel: " + w.words, w.done])
	return out


# ---------------------------------------------------------------- the owner

const WHIMS := [["rooms", 2, "I want two beds made! I'm not tired! I just like looking at them!"], ["caught", 5, "Catch me five of anything that's loose! I'll know if it's four!"], ["back", 1, "There's a dream out! Put it back! It looked at my nuts!"], ["trouble", 1, "Something'll go wrong today! It always does! Put it right!"], ["rooms", 3, "THREE beds! In a row! I've got a bet on!"], ["talked", 6, "Go and say hello to six people! Tell them I'm tall!"]]


func whim() -> Dictionary:
	if not rule("boss"): return {}
	var n := r.season.rested()
	var w: Dictionary = G.flags.get("whim", {})
	if w.is_empty() or int(w.day) != n:
		var i := hash("whim%d%d" % [n, int(set_().get("seed", 1))]) % WHIMS.size()
		if WHIMS[i][0] in ["back", "caught"] and r.loose.all().is_empty(): i = 0
		if WHIMS[i][0] == "caught" and r.loose.all().reduce(func(left: int, q: Dictionary) -> int: return left + maxi(0, 6 - int(q.got)), 0) < WHIMS[i][1]: i = 0
		if WHIMS[i][0] == "trouble" and (r.trouble.now().is_empty() or r.trouble.now().get("done", false)): i = 5
		var left: int = G.flags.get("rooms", []).filter(func(q: Dictionary) -> bool: return not q.get("done", false)).size() # only what there's still time for
		if WHIMS[i][0] == "rooms" and left < WHIMS[i][1]: i = 0 if left >= 2 else 5
		w = {"day": n, "k": WHIMS[i][0], "n": WHIMS[i][1], "words": WHIMS[i][2], "got": 0, "done": false}
		G.flags["whim"] = w
	return w


func _whim(k: String, n: int) -> void:
	var w := whim()
	if w.is_empty() or w.k != k or w.done: return
	w["got"] = int(w.got) + n
	if int(w.got) < int(w.n): return
	w["done"] = true
	g.ui.toast("That's The Squirrel happy", "It's left you something. It's mostly money.", UI.AMBER)
	g.tip(6.0)
	count("whims")


func chat(who: String) -> bool:
	if not on(): return false
	var k := "talk%d%s" % [r.season.rested(), who]
	if not _talked.has(k):
		_talked[k] = true
		count("talked")
	if who == "The Squirrel" and rule("boss"):
		var w := whim()
		await g.talk([[who, "You DID it! I had eleven nuts on it! I've got twenty-two nuts!" if w.done else w.words]])
		return true
	return false


var _talked := {}


## A new week, and whatever comes with it.
func morning() -> void:
	if not on() or r.season.dow() != 0 or not "any" in set_().get("rules", []): return
	var k: String = rules()[-1]
	await g.talk([["Maureen", "There's something different about this week."], ["Maureen", RULES[k][0] + ". " + RULES[k][1]]])


func use(id: String) -> bool:
	if id != "sand_board": return await field.use(id)
	board()
	return true


func board() -> void:
	g._over(Mini.Menu.new({"head": "The bulletin board", "sub": "There's a pin for everything.", "rows": [
		["What sort of town it is", _then.bind(page.bind(false)), 0, "How strange, how nosy, how unlucky. All of it can be changed."],
		["The field over the road", _then.bind(field.page.bind(_then.bind(board))), 0, "%d of %d things in it. There's $%.2f in the jar." % [field.got().size(), Field.ALL.size(), G.tips]],
		["Leave it", g.close_top]], "back": g.close_top, "shade": 0.8}))


func _then(what: Callable) -> void:
	g.close_top()
	what.call()


func register() -> Array:
	var l: Array = G.flags.get("rooms", [])
	return ["The register. Today: " + ", ".join(l.map(func(q: Dictionary) -> String: return "%s in Room %d%s" % [s.dreams[q.key].own, int(q.room), " (done)" if q.done else ""])) + ".", "Under \"Reason for visit\" they've all put \"sleep\"."]
