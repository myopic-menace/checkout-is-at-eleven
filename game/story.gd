class_name Story
extends RefCounted
## What happens, in order. The story is one long list of steps, and each is a dictionary:
##   id      its name, which is what a saved game remembers
##   place   where it happens
##   goal, sub   what the box in the corner says
##   at      what has to be used: one thing, or a list of them in any order
##   chain   one of them at a time, in the order they're listed, and each sends you on to the next
##   goals   asked with whichever's next, and says [goal, sub] for it
##   tool    which of the cart's tools it has to be used with
##   do      what happens then (told which thing it was)
##   stay    true when it's never over by itself, and "one" when only one of a list is right
##   auto    true when it just happens
##   live    asked every frame whether it's done yet
##   bot     where a robot should walk while that's going on
##   hour, day   what the clock says from here on
## Dreams keep their own steps in dreams/, the days are in days.gd and week.gd, and rounds.gd makes them up as it goes.

var g: Game
var steps: Array = []
var index := {}
var n := 0
var now := {}
var _after := "" # what the arrow is on, when there are a few
var _think := 0.0 # when it looks for a nearer one
var dreams := {}
var town: Town
var days: Days
var week: Week
var later: Later
var staff: Staff
var finale: Finale
var strays: Strays
var today: Today
var rounds: Rounds
var fixup: Fixup # mending the place
var sitting: Sitting # anything you can sit on
var hem: Hem # the street past the cabins
var cabins: Cabins # and who comes to stay in the rest of it
var nights: Nights # and who comes once that's got about
var regulars: Regulars # and who comes back
var between: Between # and what goes on between them
var manner: Manner # what sort of a place it's got to be
var cats: Cats # there are five
var nods: Nods # and there's somebody else's van
var neighbors: Neighbors # what they say as you go by
var calls: Calls # and the telephone in the lot
var cans: Cans
var dusk: Dusk # what's lit after dark
var window: NightWindow # and who's open late
var odds: Odds # and one more thing in the gift shop
var favors: Favors # and what everybody's got going on
var running := false
var starts := 0 # and this only counts those
var goes := 0 # how many times somebody has stopped and gone back to the title
var _seen_lines := {}


func _init() -> void:
	town = Town.new()
	town.s = self
	days = Days.new()
	days.s = self
	week = Week.new()
	week.s = self
	later = Later.new()
	later.s = self
	staff = Staff.new()
	staff.s = self
	finale = Finale.new()
	finale.s = self
	strays = Strays.new()
	strays.s = self
	today = Today.new()
	today.s = self
	rounds = Rounds.new()
	rounds.s = self
	favors = Favors.new()
	favors.s = self
	fixup = Fixup.new()
	fixup.s = self
	cabins = Cabins.new()
	cabins.s = self
	hem = Hem.new()
	sitting = Sitting.new(self)
	hem.s = self
	nights = Nights.new()
	nights.s = self
	regulars = Regulars.new()
	regulars.s = self
	between = Between.new()
	between.s = self
	manner = Manner.new()
	manner.s = self
	cats = Cats.new()
	cats.s = self
	nods = Nods.new()
	nods.s = self
	neighbors = Neighbors.new()
	neighbors.s = self
	calls = Calls.new()
	calls.s = self
	cans = Cans.new()
	cans.s = self
	dusk = Dusk.new()
	dusk.s = self
	window = NightWindow.new()
	window.s = self
	odds = Odds.new()
	odds.s = self
	for d: Dream in [Breakfast.new(), GoodBoy.new(), Laundry.new(), Luggage.new(), Phones.new(), Opera.new(), Tide.new(), Train.new(), Jelly.new(), Mountain.new(), Gameshow.new(), Roller.new(), Library.new(), MountainChoir.new(), Quarry.new(), Weather.new(), Cake.new(), Golf.new(),
			Socks.new(), Clock.new(), Pears.new(), Exam.new(), Garden.new(), Orbit.new(), Balloon.new(), Lift.new(), Museum.new(), Beacon.new(), China.new(), SleepingBag.new(), Eleven.new()]:
		d.s = self
		d.own = d.guest
		dreams[d.key] = d
	steps = days.steps()
	_forward()
	for i in steps.size():
		assert(not index.has(steps[i].id), "two steps called " + steps[i].id)
		index[steps[i].id] = i


## Steps that have gone, and where a saved game that stopped at one carries on from. A step's name is never used for anything else.
const WAS := {}


## The clock waits for you, but it never goes back. There are two rooms a morning, so whoever's out of the first one is seen off
## around half past nine, and it's eleven once the second's done.
func _forward() -> void:
	var was := {} # the last thing that said what time it was
	for st: Dictionary in steps:
		if st.has("day") and st.day != was.get("day", st.day): was = {}
		if not st.has("hour"): continue
		if st.hour < was.get("hour", 0.0):
			was.step["hour"] = 9.5
			st["hour"] = 9.75
		was = {"hour": st.hour, "step": st, "day": st.get("day", was.get("day", G.day))}


## What time it is when you come out of the dream you're in.
func out_at() -> float:
	if cabins.on(): return float(G.flags.stay.hour) # a stay in a cabin doesn't take any of your day
	if G.step_id.left(2) in ["r_", "o_"] and not rounds.day.on():
		var l: Array = G.flags.get("rooms", [])
		var done := 1 + l.filter(func(q: Dictionary) -> bool: return q.done).size()
		return maxf(G.hour, 11.0 if done >= l.size() else 8.5 + 2.5 * done / l.size())
	if dreams.has(G.place.trim_prefix("dream_")) and n + 1 < steps.size() and index.has(G.step_id): return steps[n + 1].get("hour", 11.0)
	return 11.0


## Where a story that thought it was over picks up again: [what's been seen by the end of it, the step it starts at]
const MORE := [["nine", "seven"], ["twelve", "ten"], ["fifteen", "thirteen"]]


func targets(st: Dictionary) -> Array:
	if st.get("id", "") == "rest": return rounds.doors()
	var a: Variant = st.get("at", [])
	return a if a is Array else [a]


func past(id: String) -> bool: return index[id] < n


func make(which: String) -> Place:
	_hand_out()
	if which.begins_with("dream_"):
		var k := which.trim_prefix("dream_")
		var d: Dream = dreams.get(k, cabins.dreams.get(k, nights.dreams.get(k)))
		d.g = g
		return d.make()
	return town.make(which)


func dream() -> Dream:
	if not G.place.begins_with("dream_"): return null
	var k := G.place.trim_prefix("dream_")
	return dreams.get(k, cabins.dreams.get(k, nights.dreams.get(k)))


## Everything that tells a bit of it needs the game to tell it with.
func _hand_out() -> void:
	for q: Object in [town, hem, days, week, later, staff, finale, strays, today, fixup, cabins, nights, regulars, between, manner, cats, nods, neighbors, calls, cans, odds, dusk, window, favors]: q.set("g", g)
	rounds.hand(g)
	cabins.ready()
	nights.ready()


## Carries on from wherever the saved game says, or from the beginning.
func start() -> void:
	_hand_out()
	for d: Dream in dreams.values():
		d.g = g
		d.guest = d.own
	fixup.fresh()
	nights.resume()
	rounds.clear_steps()
	rounds.again.weave()
	if rounds.on(): rounds.add_steps()
	if G.flags.get("fixing", false) and rounds.trouble.on(): rounds.trouble.add_steps()
	elif not rounds.loose.putting().is_empty(): rounds.loose.add_steps()
	else: rounds.doorstep.resume()
	cabins.resume()
	G.step_id = WAS.get(G.step_id, G.step_id)
	n = index.get(G.step_id, index["rest"] if G.step_id.begins_with("o_") else rounds.again.lost_step() if G.step_id.begins_with("r_") else 0)
	while n < steps.size() - 1 and steps[n].get("at") is Array and steps[n].at.size() > 1 and not steps[n].get("one", false) and not steps[n].get("stay", false) and steps[n].at.all(func(id: String) -> bool: return G.did(steps[n].id + ":" + id)): n += 1 # stopped between the last of them and what's next
	running = true
	var st: Dictionary = steps[n]
	var spot: Variant = st.get("spot", "in")
	if G.at.size() == 3 and G.place == st.get("place", "town"): spot = Vector3(G.at[0], 0, G.at[2])
	var mine := goes
	var turn := starts
	if n > 0: # the first morning has an entrance of its own
		_back = true
		await g.go(st.get("place", "town"), spot, 45.0)
		_back = false
		if goes != mine: return # they were out of the door again before the lights were up
	if g.away >= 3: await g.play(Remind.new({"days": g.away, "story": self}))
	g.away = 0
	if turn != starts: return
	await begin_step()
	if turn != starts: return # and nobody's told about the town once they've gone back to the title
	rounds.day.pay()
	await nights.morning()


## Another saved game, so nobody's met you yet today, whatever they said to whoever was playing before.
func strangers() -> void:
	_seen_lines = {}
	_after = ""
	town._seen = {}
	rounds.more.let_go()
	rounds.loose._said = {}


func stop() -> void:
	running = false
	goes += 1
	starts += 1
	rounds.bell.clean()
	now = {}


## Where everybody's got to in a dream, for whoever comes back to it after a rest.
func note_down() -> void:
	var d := dream()
	if d == null or not G.place.begins_with("dream_"):
		G.flags.erase("where")
		return
	var out := {}
	for w: String in d.p.folk:
		var n: Person = d.p.folk[w]
		if not is_instance_valid(n): continue
		var at: Vector3 = d.p.things["@" + w].at if d.p.things.has("@" + w) else n.position
		out[w] = [n.position.x, n.position.y, n.position.z, n.rotation.y, n.pose, at.x, at.y, at.z]
	var also := {}
	for id: String in d.p.things:
		var n: Variant = d.p.things[id].node
		if id.begins_with("@") and Cast.THINGS.has(id.substr(1)) and is_instance_valid(n) and not n is Person: also[id.substr(1)] = [n.position.x, n.position.z, rad_to_deg(n.rotation.y), n.scale.x, d.p.things[id].reach]
	G.flags["where"] = {"in": G.place, "step": now.id, "folk": out, "also": also}


## And puts them there. Told while the dream's being made.
func put_back(d: Dream) -> void:
	var was: Dictionary = G.flags.get("where", {})
	if was.is_empty() or was["in"] != "dream_" + d.key or was.step != steps[n].id: return
	for w: String in was.folk:
		var q: Array = was.folk[w]
		if not d.p.folk.has(w):
			if not Cast.LOOKS.has(w): continue
			d.who(w, q[0], q[2])
		var f: Person = d.p.folk[w]
		f.position = Vector3(q[0], q[1], q[2])
		f.turn(q[3], true)
		f.pose = q[4]
		if d.p.things.has("@" + w): d.p.things["@" + w].at = Vector3(q[5], q[6], q[7])
	for w: String in was.also:
		if d.p.things.has("@" + w): continue
		var q: Array = was.also[w]
		d.being(w, q[0], q[1], q[2], maxf(0.2, q[3]))
		d.p.things["@" + w].reach = q[4]
	for w: String in d.p.folk.keys(): if not was.folk.has(w): d.p.drop(w) # they'd gone home


var _back := false # carrying on with a saved game, and not there yet

## A town that's just been built gets everybody in it before the lights come up. It's a third of a second's work, and they'd be seen turning up.
func people() -> void:
	if not town.p.folk.is_empty(): return
	var was := now
	var id := G.step_id
	if _back:
		now = steps[n]
		_goes_on()
		G.step_id = now.id
	if n == 0: G.step_id = steps[1].id
	town.settle()
	for who: String in fixup.crew: town.company.come(who)
	now = was
	G.step_id = id


## The story used to stop at "rest", and now there's more of it.
func _goes_on() -> void:
	if now.id != "rest": return
	for q: Array in MORE:
		if G.flags.has(q[0]): continue
		G.flags["rested"] = 0
		for c: Array in strays.choices().values(): c[1] = mini(c[1], G.day - 1)
		n = index[q[1]]
		now = steps[n]
		return


func begin_step() -> void:
	now = steps[n]
	if now.id.begins_with("o_") and rounds.doorstep._k == "" and rounds.doorstep.resume(): # it was packed away while they were out
		now = steps[n]
		town._part = ""
	_goes_on()
	G.step_id = now.id
	var same: bool = now.get("day", G.day) == G.day and not now.id.begins_with("x_") # and those four go on all night
	if now.has("day"): G.day = now.day
	if now.has("hour"): G.hour = maxf(G.hour, now.hour) if same else now.hour
	if g.place and G.place != now.get("place", "town"): # a story that has moved on, or a spoiled save
		var mine := goes
		await g.go(now.get("place", "town"), now.get("spot", "in"))
		if goes != mine: return
	if g.place:
		G.at = [g.you.position.x, 0, g.you.position.z]
		note_down()
		G.save()
		if G.place == "town": town.settle(not now.has("start") and not now.get("auto", false)) # if there's something about to begin, they're in it already
	show_goal()
	if now.has("start"):
		await now.start.call()
		if now.get("id", "") == "rest" and not now.get("auto", false): show_goal() # it's the morning that deals the rooms
	if g.place and running and not now.get("auto", false) and g.ui.black.color.a > 0.05: g.ui.fade(0.0, 0.8) # the last one ended in the dark, and it's the same place
	if G.place == "town" and running and not rounds.day.on():
		await strays.glance()
		strays.word()
		today.show()
	if now.get("auto", false):
		g.busy += 1
		await now.do.call("")
		g.busy -= 1
		await advance()


## What's been picked in the notes for the yellow arrow to follow. {} is the story, and so is anything that's finished with.
func follow() -> Dictionary:
	var id: String = G.flags.get("follow", "")
	if id == "" or rounds.day.on() or rounds.bell.on: return {}
	for q: Dictionary in town.jobs():
		if q.id == id: return q if G.place == "town" and not now.has("live") and g.place.things.has(q.at) else {}
	G.flags.erase("follow")
	return {}


var _shown := ""

func show_goal() -> void:
	var f := follow()
	_shown = f.get("goal", "")
	if _shown != "":
		var near := town.whereabouts(f.at)
		g.ui.goal(_shown, ("By %s." % near if near != "" else "") + ("  Then: %s" % now.goal if now.get("goal", "") != "" else ""))
		return
	var l := targets(now)
	var sub: String = now.get("sub", "")
	if now.id == "rest": sub = ("All done. Wander, go to bed, or ring the night bell." if rounds.loose.still() == "" else "All done. " + rounds.loose.still() + " Bed's there when you want it.") if l == ["yourbed"] else sub + "  %d\u00a0to\u00a0go" % l.size() + ("" if rounds.loose.hint() == "" else ".  " + rounds.loose.hint())
	elif now.get("one", false): pass
	elif now.has("goals"):
		var q: Array = now.goals.call(following())
		g.ui.goal(q[0], q[1])
		return
	elif l.size() > 1:
		sub = _still(l, sub)
		sub += ("  " if sub != "" else "") + "%d\u00a0of\u00a0%d" % [l.filter(func(id: String) -> bool: return G.did(now.id + ":" + id)).size(), l.size()]
	_near = _by()
	g.ui.goal(now.get("goal", ""), sub + ("  " if sub != "" and _near != "" else "") + _near)


var _near := "" # where that is, for whoever's got the arrow off

func _by() -> String:
	if Settings.get("arrow") != false or G.place != "town" or town.p == null or now.get("hide", false) or now.get("told", false): return "" # or it's said so already
	var l := targets(now).filter(wants)
	return town.address_of(l[0]) + "." if l.size() == 1 and town.p.things.has(l[0]) else ""


## Who's left, once you've been to one of them. The rest of what it said was about all of them.
func _still(l: Array, sub: String) -> String:
	var left := l.filter(func(id: String) -> bool: return not G.did(now.id + ":" + id))
	if left.is_empty() or left.size() == l.size() or not l.all(func(id: String) -> bool: return id.begins_with("@")): return sub
	var who := PackedStringArray(left.map(func(id: String) -> String: return id.trim_prefix("@")))
	if who.size() == 1: return "Just %s left." % who[0]
	return "Still to ask: %s and %s." % [", ".join(who.slice(0, -1)), who[-1]] if now.get("goal", "").to_lower().contains("ask") or sub.begins_with("Ask") else "Still to see: %s and %s." % [", ".join(who.slice(0, -1)), who[-1]]


func advance() -> void:
	if not running: return
	var d := dream()
	if d and now.get("place", "") == "dream_" + d.key: d.after(now.id)
	n += 1
	if n < steps.size(): await begin_step()


func wants(id: String) -> bool:
	return running and id in targets(now) and not G.did(now.id + ":" + id) and (not now.get("chain", false) or id == following())


## Which of them's next.
func following() -> String:
	for id: String in targets(now): if not G.did(now.id + ":" + id): return id
	return ""


func usable(id: String) -> bool:
	if wants(id): return true
	if rounds.bell.on: return false # you've two hands, and they're both spoken for
	if id == "yourbed" and now.get("id", "").left(2) in ["re", "o_"]: return true # whenever you've had enough
	if Sitting.seat(id): return is_instance_valid(g.place.things[id].node) and g.place.things[id].node.visible and sitting.offered(id)
	var q: Dictionary = g.place.things[id]
	if not q.has("person") and is_instance_valid(q.node) and not q.node.visible: return false # it hasn't turned up yet
	return id.begins_with("@") or id.begins_with("soap_") or id.begins_with("sock_") or q.get("look", "") != "" or q.get("fix", false) or _lines(id).size() > 0 or q.get("use", false)


func verb(id: String) -> String:
	var q: Dictionary = g.place.things[id]
	if wants(id) and now.has("verb"): return now.verb
	if q.has("verb"): return q.verb
	if id.begins_with("@"): return "Talk to " + q.name
	if id.begins_with("soap_") or id.begins_with("sock_") or id.begins_with("lost_"): return "Pick it up"
	var bare: String = q.name.trim_prefix("A ").trim_prefix("An ")
	if bare != q.name and (wants(id) or favors.wants(id)): return bare.left(1).to_upper() + bare.substr(1) # there's more to do with it than look
	if q.name.left(2) == "A " or q.name.left(3) == "An ": return "Look at " + q.name.left(1).to_lower() + q.name.substr(1) # or it's "A  A lantern"
	return q.name


func _lines(id: String) -> Array:
	var d := dream()
	return (d.lines if d else town.lines).get(id, [])


func use(id: String) -> void:
	if wants(id) and not now.has("tool"):
		await _do(id)
		return
	if id.begins_with("soap_") or id.begins_with("sock_"):
		g.place.remove(id)
		g.give(id)
		return
	if Sitting.seat(id):
		await sitting.down(id)
		return
	if id == "w_note":
		await rounds.again.read_note()
		return
	if id.begins_with("w_"):
		rounds.season.pick(id)
		return
	if rounds.doorstep.use(id) or await cats.use(id) or await nods.use(id) or await rounds.unlike.use(id): return
	if await nights.use(id): return
	if dream() and dream().p == g.place and await dream().pressed(id): return
	if G.place == "town" or G.place == "hall":
		if await town.use(id): return
	var l := _lines(id)
	if not l.is_empty(): # a new one each time, and then the last one again
		var k: int = _seen_lines.get(id, 0)
		_seen_lines[id] = k + 1
		var line: Variant = l[mini(k, l.size() - 1)]
		await g.talk(line if line is Array else [line])
	elif wants(id): # it's one for the cart
		await g.talk(["I'll want something off the cart for this. (%s uses it, %s and %s swap it.)" % [Controls.key("tool"), Controls.key("prev"), Controls.key("next")]])
	elif g.place.things.has(id) and g.place.things[id].look != "":
		await g.talk([g.place.things[id].look])
	elif g.place.things.has(id) and g.place.things[id].get("fix", false): # and it isn't its turn
		await g.talk(["%s. It'll want something off the cart, when you get to it." % g.place.things[id].name])
	elif id.begins_with("@"): g.bark("Not just now.")


## Whether it'd come to anything.
func takes(id: String) -> bool:
	var d := dream()
	return wants(id) or g.place.things[id].get("fix", false) or d != null and d.p == g.place and d.fixes.has(id)


func tool(id: String, with: String) -> void:
	if id.begins_with("kitty_"):
		g.bark(Cats.NO.get(with, "I don't think so."))
		return
	if wants(id) and now.has("tool"):
		if now.tool == with: await _do(id)
		else: await g.talk([now.get("no", {}).get(with, Facts.with(with))])
		return
	var d := dream()
	var f: Variant = d.fixes.get(id, {}).get(with) if d else null
	if f is Callable: await f.call()
	elif f is Array: await g.talk(f)
	else: g.bark(Facts.with(with))


func _do(id: String) -> void:
	g.busy += 1
	var me := n
	if now.has("do"): await now.do.call(id)
	g.busy -= 1
	if n != me or not running or now.get("stay", false): return
	var l := targets(now)
	if now.get("one", false): # only one of them's right
		if not G.did("odd_right"): return
		G.flags.erase("odd_right")
	elif l.size() > 1:
		G.done(now.id + ":" + id)
		var d := dream()
		if d: d.after(now.id + ":" + id)
		show_goal()
		G.at = [g.you.position.x, 0, g.you.position.z]
		note_down()
		G.save()
		if l.any(func(q: String) -> bool: return not G.did(now.id + ":" + q)): return
		Sound.play("good", -6.0)
	await advance()


func tick(dt: float) -> void:
	if not running: return
	var d := dream()
	if d and g.place == d.p: d.tick(dt)
	if G.place == "town":
		town.tick(dt)
		calls.tick(dt)
		week.tick(dt)
		later.tick(dt)
		staff.tick(dt)
		if G.place == "town": strays.tick()
		neighbors.tick(dt)
		between.tick(dt)
		dusk.tick(dt)
	rounds.tick(dt)
	fixup.tick(dt)
	nights.tick(dt)
	cats.tick(dt)
	if G.place == "hall": town.tick_hall(dt)
	if now.has("live") and g.busy == 0:
		if now.live.call(dt):
			now = now.duplicate()
			now.erase("live")
			_finish_live()
	_arrow()


func _finish_live() -> void:
	g.busy += 1
	if now.has("do"): await now.do.call("")
	g.busy -= 1
	await advance()


## Which of these is least of a walk. In a dream with stairs, what looks nearest can be twice round the outside.
func _least(l: Array) -> String:
	var me := g.you.position
	var near := func(a: String, b: String) -> bool: return g.place.things[a].at.distance_to(me) < g.place.things[b].at.distance_to(me)
	l.sort_custom(near)
	if l.size() == 1 or dream() == null or g.place.things[l[0]].at.distance_to(me) < 3.0:
		_after = l[0]
		return _after
	if not _after in l or G.seconds > _think or G.seconds < _think - 2.0:
		_think = G.seconds + 1.5
		var best := INF
		var was := _after
		for id: String in l.slice(0, 8):
			var d := g.place.trek(me, g.place.things[id].at) * (0.7 if id == was else 1.0)
			if d < best:
				best = d
				_after = id
	return _after


func _arrow() -> void:
	g.ui.target = null
	g.ui.next = null
	g.ui.extra = []
	if g.busy > 0 or now.is_empty(): return # or nothing has begun yet
	var f := follow()
	if _shown != f.get("goal", "") or _shown == "" and _near != _by(): show_goal()
	var l: Array = targets(now).filter(func(id: String) -> bool: return wants(id) and g.place.things.has(id)) if not now.get("hide", false) else []
	if not l.is_empty():
		var id := _least(l)
		var q: Dictionary = g.place.things[id]
		g.ui.target = q.at + Vector3(0, 2.3 if id.begins_with("@") else g._top_of(q) + 0.3, 0)
	if now.has("arrow"):
		var to: Variant = now.arrow.call()
		if to != null: g.ui.target = to
	if now.has("live") and not _pushed.is_empty() and is_instance_valid(_pushed[0]) and absf(G.seconds - _pushed[1]) < 0.5: # first to what wants pushing, and then to where it goes
		var it: Vector3 = _pushed[0].position
		if (it - g.you.position).length() > _pushed[2]: g.ui.target = it + Vector3(0, 2.6, 0)
	if rounds.day.rule() == "lost": g.ui.target = null
	var d := dream()
	if d and d.p == g.place and g.ui.target != null:
		var first := d.via(g.ui.target) # the arrow goes straight to it all the same
		if first != g.ui.target: g.ui.next = first
	if not f.is_empty(): g.ui.target = g.place.things[f.at].at + Vector3(0, 2.4, 0)
	if G.place == "town" and not rounds.bell.on: _pink(f.get("at", ""))


var _pinned := "" # who the pink arrow's on


## One pink arrow, to the nearest thing there is to do on the side. The rest are on the map. Never right beside the yellow one.
func _pink(but: String) -> void:
	var best := INF
	var was := _pinned
	_pinned = ""
	for id: String in town.errands_now() + between.errands() + (cabins.doors() if fixup.quiet() and g.you.position.z > 35.0 else []):
		if not g.place.things.has(id) or id == but: continue
		var at: Vector3 = g.place.things[id].at
		if g.ui.target != null and Vector2(at.x - g.ui.target.x, at.z - g.ui.target.z).length() < 3.0: continue
		var d := at.distance_to(g.you.position) - (2.0 if id == was else 0.0) # so it doesn't go back and forth between two
		if d < best:
			best = d
			_pinned = id
	if _pinned != "": g.ui.extra = [g.place.things[_pinned].at + Vector3(0, 2.4, 0)]


func with_cart() -> bool:
	if rounds.doorstep.staged and G.place == "town": return false
	return G.did("tool_vacuum") and not G.place in ["hall", "eleven"] and (G.place != "town" or now.get("cart", false))


func clock() -> String:
	if rounds.day.on(): return rounds.day.clock()
	if rounds.bell.on: return rounds.bell.clock()
	if G.place == "hall": return "--:--"
	var h := G.hour
	return "Day %d   %d:%02d %s" % [G.day + int(G.flags.get("rested", 0)), 12 if int(h) % 12 == 0 else int(h) % 12, int(fmod(h, 1.0) * 60), "AM" if h < 12.0 else "PM"]


# ---------------------------------------------------------------- pushing big things about

var _way := PackedVector3Array()
var _way_t := 0.0
var _left := 0.0
var _wedged := 0.0
var _broad := 1.0 # how wide it is


## Which way is home from here, going round things.
func _homeward(at: Vector3, home: Vector3) -> Vector3:
	if _way_t <= 0.0:
		_way_t = 0.7
		_way = g.place.broad_path(at, home, _broad)
	for q in _way:
		if (q - at).length() > 2.2: return ((q - at) * Vector3(1, 0, 1)).normalized()
	return ((home - at) * Vector3(1, 0, 1)).normalized()


## Something too big to carry, that goes where it's pushed from. Whether it's home yet. It'd rather go home than not.
var _pushed := [] # what's being pushed about, when it last was, and how near is near enough to be getting on with it

func herd(n: Node3D, home: Vector3, dt: float, near_ := 4.2, pace := 1.7, there := 3.0, wide := 1.4) -> bool:
	if n == null or not is_instance_valid(n): return false
	_way_t -= dt
	_broad = wide
	_pushed = [n, G.seconds, near_ + 3.0]
	var p := g.place
	var at := n.position * Vector3(1, 0, 1)
	var d := at - g.you.position * Vector3(1, 0, 1)
	if d.length() < near_:
		var go := d.normalized()
		var way := _homeward(at, home)
		if go.dot(way) > 0.1: go = go.lerp(way, 0.7).normalized()
		var step := go * (near_ - d.length()) * pace * dt * (1.0 if g.robot == null else 2.0)
		var ways := [step, Vector3(step.x, 0, 0), Vector3(0, 0, step.z), way * step.length()]
		var left := 0.0 # how far there still is to go, the way a person would walk it
		for i in _way.size(): left += (_way[i] - (at if i == 0 else _way[i - 1])).length()
		if left < _left - 0.4 or left > _left + 6.0:
			_left = left
			_wedged = 0.0
		elif go.dot(way) > 0.1: _wedged += dt
		if _wedged > 2.0: # it's got itself stuck on a corner. It breathes in, and goes the way you'd go
			for q in _way:
				if (q - at).length() < 0.5: continue
				ways.push_front((q - at).normalized() * minf(step.length(), (q - at).length()))
				break
		for q: Vector3 in ways:
			var to := at + q
			if p.hits(to, wide if _wedged <= 2.0 else 0.3) and (_wedged <= 2.0 or q != ways[0]) or p.floor_at(to) < -1.0 or absf(p.floor_at(to) - p.floor_at(at)) > 0.75: continue
			n.position = Vector3(to.x, lerpf(n.position.y, p.floor_at(to) + float(n.get_meta("high", 0.0)), minf(1.0, dt * 6.0)), to.z)
			if n.has_meta("rolls") and q.length() > 0.001: n.basis = Basis(Vector3.UP.cross(q).normalized(), q.length() / float(n.get_meta("rolls"))) * n.basis
			break
	return at.distance_to(home) < there


## Where to stand to push it home.
func behind(n: Node3D, home: Vector3, off := 1.8) -> Vector3:
	if n == null or not is_instance_valid(n): return g.you.position
	var at := n.position * Vector3(1, 0, 1)
	return at - _homeward(at, home) * off
