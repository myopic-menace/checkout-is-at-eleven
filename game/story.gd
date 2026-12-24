class_name Story
extends RefCounted
## What happens, in order. The story is one long list of steps, and each is a dictionary:
##   id      its name, which is what a saved game remembers
##   place   where it happens
##   goal, sub   what the box in the corner says
##   at      what has to be used: one thing, or a list of them in any order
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
var dreams := {}
var town: Town
var days: Days
var week: Week
var later: Later
var rounds: Rounds
var running := false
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
	rounds = Rounds.new()
	rounds.s = self
	for d: Dream in [Breakfast.new(), GoodBoy.new(), Laundry.new(), Luggage.new(), Phones.new(), Opera.new(), Tide.new(), Train.new(), Jelly.new(), Mountain.new(), Gameshow.new(), Roller.new(), Library.new(), MountainChoir.new(), Quarry.new(), Weather.new(), Cake.new(), Golf.new()]:
		d.s = self
		dreams[d.key] = d
	steps = days.steps()
	for i in steps.size():
		assert(not index.has(steps[i].id), "two steps called " + steps[i].id)
		index[steps[i].id] = i


func targets(st: Dictionary) -> Array:
	if st.get("id", "") == "rest": return rounds.doors()
	var a: Variant = st.get("at", [])
	return a if a is Array else [a]


func past(id: String) -> bool: return index[id] < n


func make(which: String) -> Place:
	town.g = g
	days.g = g
	week.g = g
	later.g = g
	rounds.hand(g)
	if which.begins_with("dream_"):
		var d: Dream = dreams[which.trim_prefix("dream_")]
		d.g = g
		return d.make()
	return town.make(which)


func dream() -> Dream:
	return dreams.get(G.place.trim_prefix("dream_")) if G.place.begins_with("dream_") else null


## Carries on from wherever the saved game says, or from the beginning.
func start() -> void:
	town.g = g
	days.g = g
	week.g = g
	later.g = g
	rounds.hand(g)
	for d: Dream in dreams.values(): d.g = g
	rounds.clear_steps()
	rounds.again.weave()
	if rounds.on(): rounds.add_steps()
	n = index.get(G.step_id, rounds.again.lost_step() if G.step_id.begins_with("r_") else 0)
	running = true
	var st: Dictionary = steps[n]
	var spot: Variant = st.get("spot", "in")
	if G.at.size() == 3 and G.place == st.get("place", "town"): spot = Vector3(G.at[0], 0, G.at[2])
	if n > 0: # the first morning has an entrance of its own
		await g.go(st.get("place", "town"), spot, 45.0)
	await begin_step()
	rounds.day.pay()


func stop() -> void:
	running = false
	rounds.bell.clean()
	now = {}


func begin_step() -> void:
	now = steps[n]
	if now.id == "rest" and not G.flags.has("nine"): # the story used to stop here, and now it goes on
		G.flags["rested"] = 0
		n = index["seven"]
		now = steps[n]
	G.step_id = now.id
	if now.has("day"): G.day = now.day
	if now.has("hour"): G.hour = now.hour
	if g.place and G.place != now.get("place", "town"): # a story that has moved on, or a spoiled save
		await g.go(now.get("place", "town"), now.get("spot", "in"))
	if g.place:
		G.at = [g.you.position.x, 0, g.you.position.z]
		G.save()
		if G.place == "town": town.settle()
	show_goal()
	if now.has("start"): await now.start.call()
	if now.get("auto", false):
		g.busy += 1
		await now.do.call("")
		g.busy -= 1
		await advance()


func show_goal() -> void:
	var l := targets(now)
	var sub: String = now.get("sub", "")
	if now.id == "rest": sub = "All done. Have a wander, or go to bed. The night bell's by it." if l == ["yourbed"] else sub + "  %d\u00a0to\u00a0go" % l.size()
	elif now.get("one", false): pass
	elif l.size() > 1:
		sub += ("  " if sub != "" else "") + "%d\u00a0of\u00a0%d" % [l.filter(func(id: String) -> bool: return G.did(now.id + ":" + id)).size(), l.size()]
	g.ui.goal(now.get("goal", ""), sub)


func advance() -> void:
	if not running: return
	var d := dream()
	if d and now.get("place", "") == "dream_" + d.key: d.after(now.id)
	n += 1
	if n < steps.size(): await begin_step()


func wants(id: String) -> bool:
	return running and id in targets(now) and not G.did(now.id + ":" + id)


func usable(id: String) -> bool:
	if wants(id): return true
	var q: Dictionary = g.place.things[id]
	return id.begins_with("@") or id.begins_with("soap_") or id.begins_with("sock_") or q.get("look", "") != "" or q.get("fix", false) or _lines(id).size() > 0 or q.get("use", false)


func verb(id: String) -> String:
	var q: Dictionary = g.place.things[id]
	if wants(id) and now.has("verb"): return now.verb
	if q.has("verb"): return q.verb
	if id.begins_with("@"): return "Talk to " + q.name
	if id.begins_with("soap_") or id.begins_with("sock_") or id.begins_with("lost_"): return "Pick it up"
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
	if id == "w_note":
		await rounds.again.read_note()
		return
	if id.begins_with("w_"):
		rounds.season.pick(id)
		return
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


func tool(id: String, with: String) -> void:
	if wants(id) and now.has("tool"):
		if now.tool == with: await _do(id)
		else: await g.talk([now.get("no", {}).get(with, WRONG[with][randi() % WRONG[with].size()])])
		return
	var d := dream()
	var f: Variant = d.fixes.get(id, {}).get(with) if d else null
	if f is Callable: await f.call()
	elif f is Array: await g.talk(f)
	else: g.bark(WRONG[with][randi() % WRONG[with].size()])


const WRONG := {"vacuum": ["It's too big. The vacuum gave me a look.", "That's not coming up.", "I've just vacuumed it for nothing. It's cleaner, I suppose."],
	"iron": ["It's as flat as it's going to get.", "Now it's warm.", "Not everything wants pressing."],
	"spray": ["Now it's wet.", "It smells of lemons. That's all that's happened.", "A light mist. Very atmospheric."],
	"duster": ["It's ticklish. It's pretending it isn't.", "Dusted.", "There. It was fine before."]}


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
		week.tick(dt)
		later.tick(dt)
	rounds.tick(dt)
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


func _arrow() -> void:
	g.ui.target = null
	g.ui.extra = []
	if g.busy > 0: return
	var best := INF
	for id: String in targets(now) if not now.get("hide", false) else []:
		if wants(id) and g.place.things.has(id):
			var q: Dictionary = g.place.things[id]
			var far: float = q.at.distance_to(g.you.position)
			if far < best:
				best = far
				g.ui.target = q.at + Vector3(0, 2.3 if id.begins_with("@") else g._top_of(q) + 0.3, 0)
	if now.has("arrow"):
		var to: Variant = now.arrow.call()
		if to != null: g.ui.target = to
	if rounds.day.rule() == "lost": g.ui.target = null
	var d := dream()
	if d and d.p == g.place and g.ui.target != null:
		var first := d.via(g.ui.target)
		if first != g.ui.target: g.ui.target = first + Vector3(0, 2.0, 0)
	if G.place == "town":
		for id: String in town.errands():
			if g.place.things.has(id): g.ui.extra.append(g.place.things[id].at + Vector3(0, 2.4, 0))


func with_cart() -> bool:
	return G.did("tool_vacuum") and G.place != "hall" and (G.place != "town" or now.get("cart", false))


func clock() -> String:
	if rounds.day.on(): return rounds.day.clock()
	if rounds.bell.on: return rounds.bell.clock()
	if G.place == "hall": return "--:--"
	var h := G.hour
	return "Day %d   %d:%02d %s" % [G.day + int(G.flags.get("rested", 0)), 12 if int(h) % 12 == 0 else int(h) % 12, int(fmod(h, 1.0) * 60), "AM" if h < 12.0 else "PM"]
