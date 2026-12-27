extends Node
## Plays the whole story by itself: walks to whatever the arrow points at and uses it. On the way it picks up everything
## that's lost, takes it back, finds the soaps, and talks to everybody.
## godot --headless --path game --fixed-fps 30 -- --robot [--from=step] [--until=step] [--rounds=days] [--seed=n] [--cabins=visits] [--only=guest] [--regulars] [--repairs [--fires]] [--house] [--visitors] [--nights] [--cats] [--kind=cozy] [--carry-on] [--mash=n] [--read [--where]] [--watch] [--reload] [--film=folder]
## What there is to do in town after the story, dreams that got out and things that went wrong: --town [--troubles] [--trouble=kind] --rounds=days
## The rooms after the story, with the jobs picked for them: --jobs=hide,order,steady

var g: Game
var until := ""
var from := ""
var film := ""
var last := ""
var stuck := 0.0
var uses := 0 # in this step
var lines := 0
var shots := 0
var tries := {}
var tried := {} # what's been looked at, so nothing's tried twice
var extras := true
var aim := ""
var bound := Vector3.ZERO # where it is, whatever it is
var quick := false
var seen := {} # who's been in whom, and for how long: [times running, when last]
var read := false # writes down everything that's said
var before := [] # the step, and who was there, as it was before the rest
var wrote := [] # what you had when it was last saved with something still going on
var reload := false # goes out and comes back in again at every step, as anybody might
var travel := false # writes down where in town every use was, and every tip
var _had := 0.0
var where := false # and where whoever's saying it is, how they are, and what's beside them
var _goal := ""
var watch := false # keeps an eye out for anybody standing in anybody else
var rounds := 0 # how many days to go on for, once the story's done
var seed_ := 0
var visits := 0 # how many times to do every cabin, and nothing else
var favors := "" # one of the small stories in town, or all of them, a day at a time, and nothing else
var repairs := false # everything on Walt's list, then everything it brings, and nothing else
var house := false # everything in the catalogue, and all that goes on between people, and nothing else
var cans := false # every can filled, and two weeks of what comes of it, and nothing else
var cats := false # all five, everywhere they get to
var nights := false # the four chapters after the end, each on its day
var visitors := false # who comes because of it, all three times each
var regulars := false # the guests who come back, all five times each, and nothing else
var only := "" # and whose, if it's only one
var pace := 11.0 # how quick it is on its feet. Anybody else, running, is 5
var again := false # the whole of it, the second time round
var town := false # everything there is to put right in town, once the story's over
var trouble := "" # what goes wrong every day
var days := 0 # how many dreams of the day
var mash := 0 # every room a mix of two, starting from this one


func _ready() -> void:
	g = get_parent()
	G.path = "user://robot.json"
	var eyes: Node = load("res://tests/eyes.gd").new()
	eyes.g = g
	add_child(eyes)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--until="): until = a.get_slice("=", 1)
		if a.begins_with("--from="): from = a.get_slice("=", 1)
		if a.begins_with("--film="): film = a.get_slice("=", 1)
		if a.begins_with("--rounds="): rounds = int(a.get_slice("=", 1))
		if a.begins_with("--seed="): seed_ = int(a.get_slice("=", 1))
		if a.begins_with("--pace="): pace = float(a.get_slice("=", 1))
		if a.begins_with("--days="): days = int(a.get_slice("=", 1))
		if a.begins_with("--level="): Settings.level = int(a.get_slice("=", 1))
		if a.begins_with("--mash="): mash = int(a.get_slice("=", 1))
		if a == "--town": town = true
		if a.begins_with("--jobs="): More.only = Array(a.get_slice("=", 1).split(","))
		if a.begins_with("--up="): Doorstep.only = a.get_slice("=", 1)
		if a.begins_with("--trouble="): trouble = a.get_slice("=", 1)
		if a == "--again": again = true
		if a == "--quick": extras = false
		if a.begins_with("--cabins="): visits = int(a.get_slice("=", 1))
		if a == "--repairs": repairs = true
		if a.begins_with("--favors"): favors = a.get_slice("=", 1).get_slice(":", 0) if "=" in a else "all" # pim:3 is from partway through
		if a == "--regulars": regulars = true
		if a == "--house": house = true
		if a == "--visitors": visitors = true
		if a == "--nights": nights = true
		if a == "--cats": cats = true
		if a == "--cans": cans = true
		if a.begins_with("--only="): only = a.get_slice("=", 1)
		if a == "--read": read = true
		if a == "--where": where = true
		if a == "--watch": watch = true
		if a == "--travel": travel = true
		if a == "--reload": reload = true
	_start.call_deferred()


## Anything given to you after it's been written down, and before you're let go, is lost if you stop just then.
func _wrote(_ok: bool) -> void: wrote = [G.step_id, G.tips, G.keeps.size(), G.day * 1000 + int(G.flags.get("rested", 0)), str(get_stack().slice(2, 6).map(func(q: Dictionary) -> String: return "%s:%d" % [q.source.get_file(), q.line]))] if g.busy > 0 else []


func _start() -> void:
	G.kept.connect(_wrote)
	if "--carry-on" in OS.get_cmdline_user_args(): # from wherever the last robot stopped
		g.begin(true)
		return
	if days > 0:
		Record.path = "user://robot-record.json"
		Record.all = {"v": 1, "met": {}}
		for k: String in g.story.dreams: Record.all.met[k] = 1
		g.story.rounds.hand(g)
		g.story.rounds.day.begin(OneDay.date_of(OneDay.number("2027-01-01") + seed_))
		return
	if from == "" and again: from = g.story.steps[0].id
	if from == "":
		g.begin(false)
		return
	G.wipe()
	if again:
		G.flags["again"] = 1 + seed_
		seed_ = 0
		g.story.rounds.hand(g)
		g.story.rounds.again.weave()
	G.looks = Maker.usual()
	G.called = "Robin"
	G.step_id = from
	for i in g.story.index[from]: # as it would be by then
		var st: Dictionary = g.story.steps[i]
		if st.has("day"): G.day = st.day
		if st.has("hour"): G.hour = st.hour
	var n: int = g.story.index[from]
	for q: Array in [["cart", "vacuum"], ["breakfast_sunny", "iron"], ["dog_hello", "duster"], ["two", "spray"]]:
		if g.story.index[q[0]] < n: G.done("tool_" + q[1])
	for q: Array in Story.MORE: if g.story.index[q[1]] < g.story.index[from]: G.flags[q[0]] = true
	if seed_ > 0: G.flags["rested"] = seed_
	if nights: G.done("fifteen")
	if nights and only != "": G.flags["nights"] = Nights.ORDER.find(only)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="): # what sort of motel it is by now
			for spot: String in Manner.SPOTS:
				G.tips = 40.0
				g.story.manner._choose(spot, a.get_slice("=", 1))
			Manner.often = 2.0
	if visits > 0:
		G.flags["fixed"] = {}
		for k: String in Fixup.JOBS: G.flags.fixed[k] = true
	G.save()
	g.begin(true)


## Every dream in turn, with every other in turn leaking into it.
func pair_up(rooms: Array) -> void:
	var keys: Array = g.story.dreams.keys().filter(func(k: String) -> bool: return k != "eleven") # nobody is ever dealt that one
	for q: Dictionary in rooms:
		if q.has("as"): continue # a visitor has a room to themselves
		q.key = keys[(mash - 1) % keys.size()]
		q["with"] = keys[(mash - 1 + 1 + ((mash - 1) / keys.size() * 5 + mash - 1) % (keys.size() - 1)) % keys.size()]
		q.room = g.story.dreams[q.key].room
		q.plain = false
		if q.room == 11: q.erase("wait") # nobody's dealt Room 11, so it's got no door in town to come out under
		mash += 1
		print("MIX ", q.key, " with ", q["with"])


## A robot's quicker on its feet than anybody. `left` is how it would have been at a person's pace, more or less.
func day_over(date: String, q: Dictionary, sum: int, in_time: int) -> void:
	var they := 300 - (300 - in_time) * 2.6
	print("DAY ", date, " ", q.key, " ", q.rule, " ", q.get("with", ""), ": ", sum, " points, ", in_time, " seconds left. A person: about ", int(sum - in_time + maxf(they, 0)), ", with ", int(they), " left")
	days -= 1
	if days == 0:
		print("ROBOT DONE with the days")
		get_tree().quit()
		return
	g.story.rounds.day.begin(OneDay.date_of(OneDay.number(date) + 1))


## It waits, and it goes on, and it starts again in the morning. It never goes back.
var _was := [0, 0.0, 0.0]
func _clock() -> void:
	if not g or not g.playing or g.ui.black.color.a > 0.05: return
	var day := G.day + int(G.flags.get("rested", 0))
	if day == _was[0] and G.seconds >= _was[2] and G.hour < _was[1] - 0.01: print("CLOCK BACK at %s in %s: %.2f after %.2f" % [G.step_id, G.place, G.hour, _was[1]])
	_was = [day, G.hour, G.seconds]


func fail(why: String) -> void:
	print("ROBOT FAILED at ", G.step_id, " in ", G.place, " at ", g.you.position if g.you else "", " aiming for ", aim, " at ", g.place.things.get(aim, {}).get("at"), ": ", why, ". ROUTE ", g.route, " BUSY ", g.busy, " OVER ", g.ui.over.get_child_count(), " NOW ", g.story.now.get("id"), " BOT ", g.story.now.bot.call() if g.story.now.has("bot") else null, " WALK ", g.story.rounds.loose._walk, " BIG ", g.story.rounds.loose._herd,  g.story.rounds.loose._herd.position if is_instance_valid(g.story.rounds.loose._herd) else null, " NEAR ", g.place.stood.filter(func(q: Array) -> bool: return q[1].distance_to(g.you.position) < 3.0) if g.you else [])
	var up := g.story.rounds.doorstep
	if up and up.on(): print("AT THE DOOR: ", up._k, " room ", up._room, " with ", up._with, " they're at ", up._node().position if up._node() else null, " home's ", up._at(), " trail ", up._trail.slice(0, 5), " of ", up._trail.size())
	var c := g.story.rounds.chase
	if c and not c.left.is_empty(): print("STILL LOOSE: ", c.left.map(func(q: Array) -> Array: return [q[0].position, g.place.path(g.you.position, q[0].position).size(), g.story.dream().via(q[0].position)]), " route ", g.route, " push ", g.push, " free ", g.place.nearest_free(g.you.position))
	get_tree().quit(1)
	set_process(false)


func snap(what: String) -> void:
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%03d-%s-%s.png" % [film, shots, G.step_id, what])
	shots += 1


func heard(who: String, text: String) -> void:
	lines += 1
	if where: print("WHERE ", G.place.trim_prefix("dream_"), " %.1f " % G.hour, _whereabouts(who))
	if read: print("SAID ", who, ": ", text)
	if text.contains("\u2014") or text.contains("\u2013"): print("DASH: ", text)
	if text.length() > 330: print("LONG: ", text)
	if who != "You" and not Cast.THINGS.has(who) and not Cast.LOOKS.has(who) and not who in ["The Salt", "The Pepper", "The Phone", "Room 11", "The Whale"]: print("NOBODY CALLED: ", who)
	if film != "" and (lines % 9 == 1 or favors != ""): await snap("say")
	else: await get_tree().process_frame


## Where somebody is and how, how far off you are, and what they're beside.
func _whereabouts(who: String) -> String:
	var n: Node3D = g.you if who == "You" else g.body(who)
	if n == null:
		n = g.place.folk.get(who, g.place.things["@" + who].node if g.place.things.has("@" + who) else null)
		if not is_instance_valid(n): return "NOT HERE"
		return "NOT HERE (out of sight, %.1f from you, %s)" % [n.global_position.distance_to(g.you.global_position), n.pose if n is Person else "thing"]
	var at := n.global_position
	var by := g.place.stood.filter(func(q: Array) -> bool: return q[1].distance_to(at) < 2.6)
	by.sort_custom(func(a: Array, b: Array) -> bool: return a[1].distance_to(at) < b[1].distance_to(at))
	return "%s %s, %.1f from you, by %s" % [at.snappedf(0.1), g.you.pose if who == "You" else n.pose if n is Person else "thing", at.distance_to(g.you.global_position), ", ".join(PackedStringArray(by.slice(0, 4).map(func(q: Array) -> String: return str(q[0]))))]


## Whoever's about, two at a time. Nobody should be in anybody, or in the furniture, or in mid air.
func _look_about() -> void:
	var all := []
	for id: String in g.place.things:
		var n: Variant = g.place.things[id].node
		if not id.begins_with("@") or not is_instance_valid(n) or not n.is_visible_in_tree() or n.scale.x < 0.3: continue
		var wide: float = Cast.THINGS[id.substr(1)][1] if Cast.THINGS.has(id.substr(1)) else 0.7
		all.append([id, n, minf(n.get_meta("size", Vector3(wide, 0, wide)).x, n.get_meta("size", Vector3(wide, 0, wide)).z) * n.scale.x * 0.5 if not n is Person else 0.3])
	if g.you and g.you.visible: all.append(["you", g.you, 0.3])
	for i in all.size():
		var at := _stands(all[i][1])
		for j in range(i + 1, all.size()):
			var to := _stands(all[j][1])
			if absf(at.y - to.y) < 1.0 and Vector2(at.x - to.x, at.z - to.z).length() < (all[i][2] + all[j][2]) * 0.72: _saw("%s in %s" % [all[i][0], all[j][0]], at)
		if not all[i][1] is Person: continue
		for q: Array in g.place.stood:
			if not is_instance_valid(q[4]) or not q[4].is_visible_in_tree() or q[4] == all[i][1]: continue
			var where: Vector3 = q[4].global_position # some of them move
			if absf(at.y - where.y) > 0.6 or q[0] in ["bed", "chair", "couch", "stool", "bench"]: continue
			var in_ := Vector2(at.x - where.x, at.z - where.z).rotated(deg_to_rad(q[2])).abs()
			if in_.x < q[3].x * 0.5 - 0.12 and in_.y < q[3].y * 0.5 - 0.12: _saw("%s in a %s" % [all[i][0], q[0]], at)
		var floor_ := g.place.floor_at(at)
		if g.busy == 0 and not all[i][1].has_meta("below") and absf(at.y - floor_) > 0.6: _saw("%s off the floor by %.1f" % [all[i][0], at.y - floor_], at)


func _stands(n: Node3D) -> Vector3: return n.global_position if not n is Person else Vector3(n._hips.global_position.x, n.global_position.y, n._hips.global_position.z)


func _saw(what: String, at: Vector3) -> void:
	var key := G.place + what.get_slice(" by ", 0)
	var now := Engine.get_process_frames()
	var was: Array = seen.get(key, [0, 0]) # brushing past is one thing, and stopping there's another
	seen[key] = [was[0] + 1 if now - was[1] <= 20 else 1, now]
	if seen[key][0] == 8: print("STAYS ", G.step_id, " ", G.place, ": ", what, " at ", at.snappedf(0.1), " busy ", g.busy, " pose ", g.you.pose, " frame ", now)
	if tried.has("saw " + key): return
	tried["saw " + key] = true
	print("ODD ", G.step_id, " ", G.place, ": ", what, " at ", at.snappedf(0.1), " frame ", Engine.get_process_frames())


func choose(options: Array) -> int:
	if options.is_empty(): fail("nothing to choose")
	lines += 1 # or it asks for the same thing for ever
	if read: print("ASKED ", options)
	if options[0] == "I'll see to it.": return 0
	if options[-1] == "Not today" and options[-2].contains("$"): return options.size() - 2 # all of it, in the can
	return (lines if not town else randi()) % options.size()


## Who and what's in a dream, and where, for telling whether it's the same after a rest.
func _all_here() -> Dictionary:
	var out := {}
	if not G.place.begins_with("dream_"): return out
	for id: String in g.place.things:
		var n: Node3D = g.place.things[id].node
		if is_instance_valid(n) and not id.begins_with("kitty_"): out[id] = [n.position, n.visible or id.begins_with("@"), n is Person]
	return out


## Anybody who's gone, or come back, or isn't where they were. Things that move about by themselves are let off a bit.
func _same(was: Dictionary, now: Dictionary) -> void:
	for id: String in was:
		if not now.has(id):
			if was[id][1]: print("CHANGED ", G.step_id, ": ", id, " has gone")
		elif was[id][1] != now[id][1]: print("CHANGED ", G.step_id, ": ", id, " is ", "there" if now[id][1] else "hidden", ", and wasn't")
		elif not now[id][1]: pass
		elif ((was[id][0] - now[id][0]) * Vector3(1, 0, 1)).length() > 1.5: print("CHANGED ", G.step_id, ": ", id, " was at ", was[id][0].snappedf(0.1), " and is at ", now[id][0].snappedf(0.1))
		elif absf(was[id][0].y - now[id][0].y) > 1.5: print("CHANGED ", G.step_id, ": ", id, " was ", snappedf(was[id][0].y, 0.1), " up and is ", snappedf(now[id][0].y, 0.1))
	for id: String in now: if not was.has(id) and now[id][1]: print("CHANGED ", G.step_id, ": ", id, " is back")


func _process(dt: float) -> void:
	_clock()
	if travel and not is_equal_approx(G.tips, _had):
		print("PAID\t%d\t%d\t%s\t%s\t%.2f\t%.2f" % [G.day, int(G.flags.get("rested", 0)), G.step_id, G.place, G.tips - _had, G.tips])
		_had = G.tips
	if read and (g.ui.goal_label.text + " | " + g.ui.goal_sub.text if g.ui.goal_box.visible else "") != _goal:
		_goal = (g.ui.goal_label.text + " | " + g.ui.goal_sub.text if g.ui.goal_box.visible else "")
		print("GOAL ", _goal)
	if last != G.step_id and g.story.running:
		last = G.step_id
		stuck = 0.0
		uses = 0
		print("STEP ", last, " day ", G.day, " ", snappedf(G.hour, 0.1), " in ", G.place, " frame ", Engine.get_process_frames())
		if film != "" and g.busy == 0: snap("step")
	if reload and g.playing and g.busy == 0 and g.story.running and g.ui.over.get_child_count() == 0 and not tried.has("back " + G.step_id):
		tried["back " + G.step_id] = true
		before = [G.step_id, _all_here()]
		g._leave_place()
		g.begin(true)
		return
	if not before.is_empty() and g.playing and g.busy == 0 and g.story.running:
		if before.size() < 3: before.append(0)
		before[2] += 1
		if before[2] < 20 and before[0] == G.step_id: return # whatever the step puts out is out by then
		if before[0] == G.step_id: _same(before[1], _all_here())
		before = []
	if not wrote.is_empty() and (G.tips > wrote[1] + 0.01 or G.keeps.size() > wrote[2]):
		print("LATE ", wrote[0], " to ", G.step_id, ": $%.2f and %d things came after it was saved, and before you were let go" % [G.tips - wrote[1], G.keeps.size() - wrote[2]], " ", wrote[4])
		wrote = []
	if g.busy == 0: wrote = []
	stuck += dt
	if watch and Engine.get_process_frames() % 20 == 0 and g.place and g.playing: _look_about()
	if stuck > 240.0: fail("nothing's happened for four minutes, stuck in something %s, pushed %s, busy %d, pages %s, talking %s" % [g.place.hits(g.you.position, 0.24), g.push, g.busy, g.ui.over.get_children().map(func(c: Node) -> String: return str(c.get("head"))), g.ui.talk_text.text.left(50) if g.ui.talk.visible else "no"])
	if not g.playing or g.busy > 0 or g.place == null or not g.story.running: return
	if g.ui.over.get_child_count() > 0 or g.story.now.is_empty(): return
	var st: Dictionary = g.story.now
	if st.id == until or st.id == "rest" and not extras and rounds == 0 and not nights: return done()
	if visits > 0 and G.place == "town": return _stays()
	if favors != "":
		_favors()
		return
	if repairs:
		_repairs()
		return
	if cats:
		_cats()
		return
	if house:
		_house()
		return
	if cans:
		_cans()
		return
	if visitors and st.id == "rest": return _visitors()
	if nights and st.id == "rest": return _nights()
	if regulars and st.id == "rest": return _regulars()
	if st.id != "night" and extras and _extra(): return
	if st.id == "rest" and int(G.flags.get("rested", 0)) - seed_ >= rounds: return done()
	if st.id == "rest" and town and _in_town(): return
	if st.has("right"): return _use(st.right)
	if st.get("one", false): return _use(st.at.filter(func(id: String) -> bool: return id.ends_with("_%d" % g.story.rounds._odd))[0])
	if st.id == "night":
		var to: Variant = g.story.rounds.bell.pick()
		if to == null: return
		stuck = 0.0
		if to is Vector3: return _to(to)
		_use(to)
		return
	if st.has("bot"): return _to(st.bot.call())
	if g.story.targets(st).is_empty(): return
	for id: String in g.story.targets(st):
		if g.story.wants(id):
			if G.place == "hall" and not g.place.things.has(id): return _to(g.you.position + Vector3(0, 0, -20))
			if not g.place.things.has(id): return fail("there's no " + id)
			return _use(id, st.get("tool", ""))


## In at one cabin and then the next, whatever day it is.
func _stays() -> void:
	var c := g.story.cabins
	for id: String in Cabins.DOORS:
		for k: String in Cabins.DOORS[id]:
			if c.visits(k) >= visits or only != "" and k not in only.split(","): continue
			G.flags["stayed"] = {}
			if c.here(id).key != k: G.flags.get_or_add("cabins", {})[c.here(id).key] = c.visits(k) + 1
			_use(id)
			return
	done()


## What people have got going on. When there's nothing to be done till dark, it's dark, and then it's the day after.
func _favors() -> void:
	var f := g.story.favors
	if not tried.has("lost"):
		tried["lost"] = true
		for k: String in Keeps.LOST: G.done("back_" + k)
		if favors != "all": for k: String in Favors.ALL: if k != favors: G.flags.get_or_add("favors", {})[k] = {"n": 99}
		if favors in ["walt", "moose", "all"]:
			for k: String in Fixup.JOBS: G.flags.get_or_add("fixed", {})[k] = true
			G.flags.get_or_add("favors", {})["halt"] = {"n": 99} # it's open already
		if favors in ["box", "all"]: G.flags["troubles_done"] = 3
		G.save()
		f.again()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--favors=") and ":" in a and not tried.has("partway"):
			tried["partway"] = true
			G.flags.favors[favors] = {"n": int(a.get_slice(":", 1)), "day": 0}
			G.save()
			f.again()
	var one := func(id: String) -> bool: return favors == "all" or id == favors
	var l := f.jobs()
	for k: Favor in f.going(): if k.hidden() and not k.waiting(): l.append({"id": "fav_" + k.key, "at": k.left()[0], "goal": "(it has to work that out)"})
	for q: Dictionary in l:
		if one.call(q.id.get_slice("_", 1)):
			var is_: String = q.id + str(f.of(q.id.get_slice("_", 1)).n())
			if not tried.has(is_):
				tried[is_] = true
				uses = 0
				stuck = 0.0
				print("FAVOR ", q.id, ": ", q.goal)
				if reload: # out, and back in again
					g._leave_place()
					g.begin(true)
					return
			_use(q.at)
			return
	if Favors.ALL.keys().all(func(k: String) -> bool: return f.of(k).over() or not one.call(k)):
		if tried.has("after"): return
		tried["after"] = true
		_favors_after(Favors.ALL.keys().filter(func(k: String) -> bool: return one.call(k) and not f.of(k).brief))
		return
	for k: Favor in f.going(): # it's been started, and nobody can go on with it just now. It has to say so somewhere
		if k.n() > 0 and one.call(k.key) and f.notes().is_empty(): return fail("%s has gone out of the notes, at step %d" % [k.key, k.n()])
	if tried.get("days", 0) > 60: return fail("nobody's got anything: %s" % [G.flags.get("favors")])
	if G.hour < 18.5: G.hour = 21.0
	else:
		G.hour = 9.0
		_was[1] = 0.0 # it's tomorrow
		G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
		tried["days"] = tried.get("days", 0) + 1
	f.again()


## What there is to say about it on the days that come after, till nobody's got anything new.
func _favors_after(l: Array) -> void:
	set_process(false)
	for day_ in 3:
		G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
		g.story.favors.again()
		for k: String in l:
			var had: Array = []
			for id: String in g.place.things.keys():
				if (id.begins_with("f_") or id.begins_with("@")) and await g.story.favors.of(k).pressed(id): had.append(id)
			if not had.is_empty(): print("AFTER ", k, ": ", had)
	done()


func _repairs() -> void:
	set_process(false)
	var f := g.story.fixup
	if "--fires" in OS.get_cmdline_user_args(): # only what's told round it
		for k: String in Fixup.JOBS: G.flags.get_or_add("fixed", {})[k] = true
		await f.rebuild(Fixup.JOBS.fire[5])
		for q: Dictionary in G.flags.get("rooms", []): q.done = true # nobody sits down with rooms still to do
		G.hour = 21.0
		for i in 16: # every story there is, and what comes of yours
			G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
			await f._fire()
			if film != "": await snap("fire")
		if not G.flags.get("yarn", {}).get("n", 0) == 7: return fail("the story round the fire never came back (%s, %s)" % [G.flags.get("yarn"), G.flags.get("rested")])
		return done()
	await f.walt()
	for k: String in Fixup.JOBS:
		G.tips = Fixup.JOBS[k][1]
		G.flags.erase("mends") # it's tomorrow
		if not f.can(k): return fail("can't do " + k)
		await f.mend(k)
		if not f.did(k): return fail("didn't do " + k)
		await g.wait(0.1)
	G.flags["regulars"] = {}
	for k: String in Stories.ALL: G.flags.regulars[k] = Stories.ALL[k].ch.size()
	G.flags["cabins"] = {}
	for k: String in g.story.cabins.dreams: G.flags.cabins[k] = 3
	await f.rebuild(Fixup.JOBS.sign[5])
	for hour: float in [10.0, 21.0]:
		G.hour = hour
		for k: String in g.place.things.keys():
			if not (k in ["works", "guests", "board", "rush", "fire"] or k.begins_with("gift_")): continue
			for i in 3: await g.use(k)
		if hour < 12.0:
			for k: String in g.story.cabins.dreams.values().map(func(d: Cabin) -> String: return d.guest):
				for i in 5: await g.story.cabins.chat(k)
			for q: Array in Fixup.EXTRAS: await f.served(q[1])
	print("STARS ", f.stars())
	done()


## One regular after another, till they've all been as often as they're going to.
func _regulars() -> void:
	for id: String in g.story.rounds.doors():
		if id != "yourbed":
			_use(id)
			return
	var l: Array = Stories.ALL.keys().filter(func(k: String) -> bool: return not g.story.regulars.done(k) and (only == "" or k in only.split(",")))
	if l.is_empty(): return done()
	G.flags["rooms"] = [{"key": l[0], "room": g.story.dreams[l[0]].room, "seed": g.story.regulars.stays(l[0]) * 7919 + 12, "twist": "gold", "done": false}]


## Everything else there is to do in a day, once the story's told.
func _in_town() -> bool:
	var rs := g.story.rounds
	if "--troubles" in OS.get_cmdline_user_args(): trouble = Trouble.ALL.keys()[rs.season.rested() % Trouble.ALL.size()]
	if trouble != "" and (rs.trouble.now().is_empty() or int(rs.trouble.now().day) != rs.season.rested()): G.flags["trouble"] = {"k": trouble, "seed": randi() % 100000, "day": rs.season.rested(), "done": false}
	if rs.trouble.waiting():
		_use("@" + rs.trouble.who())
		return true
	var l := rs.loose.all()
	if l.size() > 2 or not l.is_empty() and rs.season.rested() % 3 == 2:
		_use("@" + String(g.story.dreams[l[0].key].guest))
		return true
	if rs.season.rested() % 3 == 0 and G.flags.rooms.any(func(q: Dictionary) -> bool: return q.done):
		_use("yourbed")
		return true
	return false


## Every can filled, in two goes, and then whatever's at each of them, every day till they've all come round again.
func _cans() -> void:
	set_process(false)
	var l := g.story.cans
	G.flags["rooms"] = []
	G.flags["rested"] = 1
	g.story.town.settle()
	for k: String in Cans.ALL:
		if not g.place.things.has("can_" + k): return fail("there's no can for the " + k)
		var way := g.place.path(g.you.position, g.place.things["can_" + k].at)
		if way.is_empty() or way[-1].distance_to(g.place.things["can_" + k].at) > g.place.things["can_" + k].reach + 0.3: return fail("can't get to the can for the " + k)
		for part: float in [0.4, 0.6]:
			G.tips = Cans.ALL[k][1] * part + (3.0 if part > 0.5 else 0.0)
			g.put_you(way[-1])
			await g.use("can_" + k)
		if not l.full(k) or absf(G.tips - 3.0) > 0.01: return fail("the can for the %s has got $%.2f in it, and there's $%.2f left" % [k, l.in_(k), G.tips])
		if film != "": await snap(k)
	for day in 26:
		G.flags["rested"] = 2 + day
		G.hour = 21.0
		g.story.town._part = ""
		g.story.town.settle()
		for k: String in Cans.ALL:
			for id: String in ["got_" + k] + (["rider"] if k == "bus" else ["bird"] if k == "birds" else []):
				if not g.place.things.has(id) or not g.story.usable(id): return fail("nobody can use " + id)
				var way := g.place.path(g.place.spots.street, g.place.things[id].at)
				if way.is_empty() or way[-1].distance_to(g.place.things[id].at) > g.place.things[id].reach + 0.3: return fail("can't get to " + id)
				await g.use(id)
				if film != "" and k == "light" and day == 0: await snap("lit")
		if l.today() != "" or g.stage.watch != null: return fail("there's something left over: " + l.today())
	if not l.lit() or l.n("bus") != 26: return fail("it's only counted %s" % [G.flags.cans])
	done()


## How often there's one about, and then every cat in every place it might be, and one in every dream. They've all got to be got to.
func _cats() -> void:
	set_process(false)
	var l := g.story.cats
	var where := {}
	var out := {}
	var days := 0
	for day in 200: # not often, and never two at once
		G.flags["rested"] = day
		for h: float in [9.0, 14.0, 20.0]:
			G.hour = h
			l.settle()
			if l.here().size() > 1: return fail("%d cats at once" % l.here().size())
			for c: Dictionary in l.here(): out[c.k] = true
		days += int(l.today()[1] != "")
	if days < 90 or days > 150 or out.size() < 5: return fail("cats on %d days in 200, %s" % [days, out.keys()])
	G.flags.erase("cat_day")
	Cats.every = true
	g.story.town._part = ""
	for day in 24:
		G.flags["rested"] = day
		G.hour = [9.0, 14.0, 20.0][day % 3]
		g.story.town.settle()
		for k: String in Cats.ALL:
			var q: Dictionary = g.place.things["kitty_" + k]
			where["%s %s" % [k, q.at.snappedf(0.1)]] = true
			var way := g.place.path(g.place.spots["in"], q.at)
			if way.is_empty() or way[-1].distance_to(q.at) > q.reach + 0.4: return fail("can't get to %s at %s" % [k, q.at])
			g.put_you(way[-1])
			for i in 90: await get_tree().process_frame
			if not l.here().any(func(c: Dictionary) -> bool: return c.k == k and c.n.visible): return fail("can't see %s at %s" % [k, q.at])
			await g.use("kitty_" + k)
			for i in 150: await get_tree().process_frame
			if day % 6 == 0: print("CAT ", k, " ", g.story.cats.here().map(func(c: Dictionary) -> String: return "%s %s %s" % [c.k, c.n.pose, c.n.position.snappedf(0.1)]))
	print("SPOTS ", where.size(), " ", where.keys())
	if l.known() != 5: return fail("not all of them")
	Cats.every = false
	G.flags.erase("cat_bed")
	var beds := 0
	for day in 24:
		G.flags["rested"] = day
		G.hour = 20.0
		l.settle()
		if l.here().size() == 5: beds += 1
		elif l.here().size() > 1: return fail("%d cats of an evening" % l.here().size())
	if beds != 4: return fail("all five on the bed %d evenings in 24" % beds)
	Cats.every = true
	for day in 12: # the van comes and goes
		G.flags["rested"] = day
		G.hour = 14.0
		g.story.town.settle()
		if g.place.things.has("van") != (day % 6 == 5): return fail("the van's here on the wrong day")
	for id: String in ["leaflets", "arcade", "van"]:
		var t: Dictionary = g.place.things[id]
		var way := g.place.path(g.place.spots["in"], t.at)
		if way.is_empty() or way[-1].distance_to(t.at) > t.reach + 0.4: return fail("can't get to the " + id)
		for i in 9: await g.use(id)
	var none := []
	for key: String in g.story.dreams:
		G.step_id = "rest"
		await g.go("dream_" + key, "in")
		if l.here().is_empty():
			none.append(key)
			continue
		var c: Dictionary = l.here()[0]
		print("DREAM ", key, " ", c.k, " ", c.n.position.snappedf(0.1))
		g.put_you(c.p.nearest_free(c.n.position + Vector3(0.8, 0, 0.3)))
		for i in 60: await get_tree().process_frame
		await g.use("kitty_" + c.k)
		for i in 120: await get_tree().process_frame
	print("NO CAT in ", none)
	if none != ["eleven"]: return fail("somebody hasn't got a cat")
	done()


## The motel done up three ways, with the evening that goes with each, and then three weeks of who's speaking to whom.
func _house() -> void:
	set_process(false)
	G.flags["nights"] = Nights.ORDER.size() # a chapter beginning halfway sends everybody home
	var m := g.story.manner
	var t := g.story.between
	for id: String in ["catalogue", "strings", "tonight"]: await g.use(id)
	for k: String in Manner.KINDS:
		for spot: String in Manner.SPOTS:
			G.tips = 40.0
			if m.out(spot) != k and not m._choose(spot, k) or m.out(spot) != k: return fail("couldn't have the %s for %s" % [k, spot])
		await g.story.fixup.rebuild(Vector3(54.5, 0, 19.6))
		await m._told()
		if m.kind() != k or m.level(k) != 6: return fail("it isn't %s" % k)
		G.hour = 20.0
		G.flags.erase("last_tonight")
		for i in 2: await g.use("tonight") # it says no, every other time
		if int(G.flags.get("tonights", {}).get(k, 0)) < 2: return fail("nothing went on, of a %s evening" % k)
		await g.use("tonight")
		for id: String in ["catalogue", "strings", "news", "lot_out"]: await g.use(id)
		if not m._choose("roof", k) or m.out("roof") != "" or m._choose("roof", k) == false: return fail("couldn't put it away")
	for who: String in Visitors.ALL: G.flags.get_or_add("visitors", {})[who] = 3
	await g.story.fixup.rebuild(Vector3(54.5, 0, 19.6))
	for who: String in Visitors.ALL:
		for i in 4: await g.use("gift_" + who)
	await g.use("guests")
	G.flags["between"] = {"n": -1, "salt": "house"} # the same people every time it's run. By chance, now and then, there's nobody to be sweet on
	var seen := {}
	var big := {}
	for night in 21:
		G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
		G.hour = [9.0, 14.0, 20.0][night % 3]
		t.wake()
		g.story.town.settle()
		if night in [1, 2, 3, 4, 5]: # as far as each of the three ways goes
			for i in t.all().size():
				t.all()[i].erase("big")
				t.all()[i].merge({"warm": [-4, 3, 4][(i + night) % 3], "sweet": (i + night) % 3 == 2 and t._might(t.all()[i]), "day": -1}, true)
			g.story.town._part = ""
			g.story.town.settle()
		for q: Dictionary in t.all():
			seen[t.kind(q)] = int(seen.get(t.kind(q), 0)) + 1
			for k: String in [q.a, q.b]:
				await g.story.town.chat(t.named(k))
				if G.flags.has("note"): await g.story.town.chat(t.named(G.flags.note.to))
			if q.has("big"): big[q.big] = true
		for who: String in Tempers.TELLERS: await t.chat(who)
		await g.use("strings")
		if night % 7 == 2 and night > 6 and t.on(): # what came of the labels, both ways
			var l := t.all().filter(func(q: Dictionary) -> bool: return not t._stays(q))
			if not l.is_empty():
				G.flags["bags"] = {"a": l[0].a, "b": l[0].b, "how": 1 + night / 7 % 2, "kind": t.kind(l[0]), "over": 5, "day": 0}
				await t.chat("Nell")
				if not G.flags.bags.has("back"): return fail("nobody asked Nell about the suitcases")
		if night % 7 == 6: await t.sum_up()
	for what: String in ["row", "pals", "sweet"]: if not big.has(what): return fail("it never came to anything, of a %s" % what)
	print("TIES ", seen, " known ", G.flags.between.known.size(), " past ", G.flags.between.past.size())
	done()


## The same as the regulars, for whoever's come because of the slippers.
func _visitors() -> void:
	var m := g.story.manner
	for id: String in g.story.rounds.doors():
		if id != "yourbed":
			_use(id)
			return
	var l: Array = Visitors.ALL.keys().filter(func(k: String) -> bool: return m.stays(k) < 3 and (only == "" or k in only.split(",")))
	if l.is_empty(): return done()
	var i: int = Visitors.ALL.keys().find(l[0]) * 5 + m.stays(l[0]) * 4
	var key: String = Manner.LENDS[i % Manner.LENDS.size()]
	G.flags["rooms"] = [{"key": key, "as": l[0], "with": "", "room": g.story.dreams[key].room, "seed": i * 7919 + 12, "twist": "gold", "done": false}]


## Whoever's at the desk, and an ordinary day in between, with nothing done in it.
func _nights() -> void:
	var l := g.story.nights
	if l.done() >= (Nights.ORDER.find(only) + 1 if only != "" else Nights.ORDER.size()): return done()
	if l.waiting(): _use("@Maureen")
	else: G.flags["rested"] = int(G.flags.get("rested", 0)) + 1


func done() -> void:
	set_process(false)
	var cards := G.keeps.filter(func(k: String) -> bool: return k in Keeps.CARDS).size()
	var soaps := G.keeps.filter(func(k: String) -> bool: return k in Keeps.SOAPS).size()
	var socks := Keeps.SOCKS.filter(func(k: String) -> bool: return G.has(k) or G.did("back_" + k)).size()
	print("ROBOT DONE at ", G.step_id, ": ", lines, " lines, ", cards, " postcards, ", soaps, " soaps, ", socks, " socks, ", g.story.rounds.made_up(), " rounds, ", int(G.flags.get("notes", 0)), " notes, ", str(G.flags.get("tally", {})), " $", G.tips, ", ", G.seconds, " seconds")
	if from == "" and until == "" and extras and (cards < 12 - g.promised() or soaps != 6 or socks != Keeps.SOCKS.size()): return fail("something's not been found: %s" % [Keeps.SOCKS.filter(func(k: String) -> bool: return not (G.has(k) or G.did("back_" + k)))])
	if film != "": await snap("end")
	get_tree().quit()


## Lost things, soaps and conversation. Never anything the story's waiting for.
func _extra() -> bool:
	if g.riding or G.place == "hall" or G.place == "eleven": return false
	var ids: Array = g.place.things.keys()
	if aim in ids: # it finishes what it started
		ids.erase(aim)
		ids.push_front(aim)
	if aim in g.place.things and not g.story.usable(aim): aim = "" # it's gone back indoors, so going after it again counts as another try
	var rested_ := int(G.flags.get("rested", 0))
	var errands: Array = g.story.town.errands() + ids.filter(func(k: String) -> bool: return k.begins_with("can_") or k.begins_with("got_")) if travel and G.place == "town" else []
	for id: String in ids:
		var key := G.place + str(G.day) + ("" if G.place != "town" else g.story.town.part()) + id + (G.step_id + str((g.you.position / 9.0).round()) if id.begins_with("soap_") or id.begins_with("sock_") else "")
		if travel and rested_ > 1 and G.place == "town": # every day after the end it does whatever there is to do, and doesn't stop to look at the rest
			if not id in errands: continue
			key += str(rested_)
		if g.story.wants(id) or tried.has(key) or not g.story.usable(id): continue
		if id.begins_with("lift") and G.place == "dream_lift": continue # it rides those by standing in them
		if G.step_id.begins_with("r_") and not id.begins_with("w_") or G.step_id.begins_with("v_") or G.step_id.begins_with("x_") and G.place != "town" or id == "yourbed" or g.place.things[id].has("door") and G.day > 1: continue
		if G.place != "town" and not id.begins_with("soap_") and not id.begins_with("sock_") and id != aim and not _near_enough(id): continue
		if id == "@The Squirrel" and G.step_id == "dog_chase": continue
		var way := g.place.path(g.you.position, g.place.things[id].at)
		if way.is_empty() or way[-1].distance_to(g.place.things[id].at * Vector3(1, 0, 1)) > g.place.things[id].reach + 0.3:
			tried[key] = true # not from here
			if id.begins_with("soap_") or id.begins_with("sock_") or id.begins_with("lost_"): continue
			if G.place == "town" and not g.place.things[id].has("door"): print("CAN'T GET TO ", id, " at ", g.place.things[id].at, " from ", g.you.position, " door ", G.hour)
			continue
		if aim != id: # something indoors can't be seen from the street, and it won't go in and out all day
			tries[key] = tries.get(key, 0) + 1
			if tries[key] > 6: tried[key] = true
		if _use(id, "", true): tried[key] = true
		return true
	return false


func _near_enough(id: String) -> bool:
	return g.place.things[id].at.distance_to(g.you.position) < 14.0


func _to(at: Vector3) -> void:
	bound = at
	if g.story.dream() and g.story.dream().p == g.place: at = g.story.dream().via(at) * Vector3(1, 0, 1)
	if g.route.is_empty() or Engine.get_process_frames() % 15 == 0:
		var pads := g.place.things.keys().filter(func(k: String) -> bool: return (k.begins_with("pad") or k.begins_with("back")) and G.place == "dream_jelly" and (g.place.things[k].at * Vector3(1, 0, 1)).distance_to(at) > 1.0)
		var shut: Array[Vector2i] = []
		for k: String in pads: # it goes round the ones it doesn't want to be thrown by
			for i in 25:
				var c := g.place.cell(g.place.things[k].at + Vector3(i % 5 - 2, 0, i / 5 - 2) * 0.5)
				if not g.place.grid.is_point_solid(c): shut.append(c)
		for c in shut: g.place.grid.set_point_solid(c)
		g.route = g.place.path(g.you.position, at)
		for c in shut: g.place.grid.set_point_solid(c, false)
		if not g.route.is_empty(): g.route.remove_at(0)


## Where it was, and what for: the story, a room, a job somebody's got, or only to have a look.
func _went(id: String) -> void:
	var what := "look"
	for q: Dictionary in g.story.town.jobs(): if q.at == id: what = q.id.get_slice("_@", 0)
	if g.story.wants(id): what = "room" if id.begins_with("door") else "story"
	var at: Vector3 = g.place.things[id].at
	print("WENT\t%d\t%d\t%.1f\t%s\t%s\t%s\t%.1f\t%.1f" % [G.day, int(G.flags.get("rested", 0)), G.hour, G.step_id, what, id, at.x, at.z])


func _use(id: String, with := "", maybe := false) -> bool:
	if aim != id:
		aim = id
		g.route = PackedVector3Array()
	if g._in_reach(id) < 90.0:
		g.route = PackedVector3Array()
		g.you.face_to(g.place.things[id].at)
		aim = ""
		uses += 1
		if uses < 160: stuck = 0.0 # it's getting somewhere. There are over a hundred things to look at in town
		if travel and G.place == "town": _went(id)
		if with == "": g.use(id)
		else:
			for i in Game.TOOLS.size():
				if Game.TOOLS[i][0] == with: G.tool = i
			if not G.did("tool_" + with):
				fail("there's no " + with + " yet")
				return false
			if g.near != id and not maybe:
				g._reach()
				if g.near != id: print("PROMPT is on ", g.near, " instead of ", id)
			g.use_tool(id)
		return true
	_to(g.place.things[id].at)
	return false
