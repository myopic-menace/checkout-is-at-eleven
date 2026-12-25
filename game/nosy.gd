class_name Nosy
extends RefCounted
## How much of a town knows your business, in "Just the motel". Everything they say about you is so: it comes out of what you've
## been doing, so nobody's nosy about a thing that never happened.

const EVERY := [0.0, 75.0, 34.0, 16.0, 8.0] # seconds between one remark in the street and the next
const NEAR := 4.5

var g: Game
var s: Story
var r: Rounds
var _t := 6.0
var _said: Array = [] # so that it's something else next time


func much() -> int: return r.sandbox.dial("nosy") if r.sandbox.on() else 0


## Everything there is to know about you just now.
func known() -> Array:
	var l: Array = []
	var t: Dictionary = G.flags.get("tally", {})
	var rooms: Array = G.flags.get("rooms", [])
	var done: Array = rooms.filter(func(q: Dictionary) -> bool: return q.done)
	var beds := int(t.get("rooms", 0))
	var back := int(t.get("back", 0))
	var caught := int(t.get("caught", 0))
	var right := int(t.get("trouble", 0))
	if beds > 1: l += ["That's %d beds you've made here. I haven't been counting. It's %d." % [beds, beds], "%d beds, and never a corner out. I looked." % beds]
	if back > 0: l += ["You walked a dream home. I had the curtain open that much.", "That's %s you've taken back to bed. They talk about you." % ("one dream" if back == 1 else "%d dreams" % back)]
	if caught > 4: l.append("You've caught %d things in that street. I've got it down as sport." % caught)
	if right > 0: l.append("Somebody said you'd put something right. It was me. I've said it to everybody.")
	if done.is_empty() and not rooms.is_empty(): l += ["Not started yet? I only ask because I've been watching.", "%s's room first today, is it? I'd do %s's room first." % [s.dreams[rooms[0].key].own, s.dreams[rooms[-1].key].own]]
	elif done.size() < rooms.size(): l += ["That's %s's room done. %d to go. Don't let me hold you up." % [s.dreams[done[-1].key].own, rooms.size() - done.size()], "You were a while in Room %d. I'm not saying anything. I'm saying it was a while." % int(done[0].room)]
	elif not rooms.is_empty(): l += ["All done for today, then. What'll you do NOW? Where? Who with?", "Finished, are you? I'd have finished, if I'd started."]
	if G.tips >= 20.0: l.append("There's $%d in that jar of yours. It's a clear jar. I'm not made of stone." % int(G.tips))
	elif G.tips < 5.0: l.append("I see you've been to the shop. I can see it in your jar.")
	if r.loose._in != "": l.append("You're standing in somebody's dream. I'm only telling you what everybody's thinking.")
	elif r.loose.all().size() > 1: l.append("%d dreams out, and you're having a walk. I would as well." % r.loose.all().size())
	if G.hour >= 18.0: l += ["You're up late. I know, because so am I.", "Your light went off at ten last night. Then it went on again. Then it was a cookie."]
	if G.called != "": l += ["There goes %s. I said to them, there goes %s." % [G.called, G.called], "%s. Two sugars, sleeps on the left. Don't ask me how I know." % G.called, "Morning, %s. I've told everybody you were coming." % G.called if G.hour < 12.0 else "Afternoon, %s. You're later than I'd got written down." % G.called]
	l += ["That wheel's squeaking. I know it's you from four doors down.", "New shoes? No. You've walked them in, then. Good.", "Don't mind me. I'm only looking at everything you do."]
	return l


## One of them, and not one you've just had.
func one() -> String:
	var l := known()
	var free := l.filter(func(w: String) -> bool: return not w in _said)
	if free.is_empty():
		_said.clear()
		free = l
	var w: String = free.pick_random()
	_said.append(w)
	if _said.size() > 12: _said.pop_front()
	return w


func tick(dt: float) -> void:
	var n := much()
	if n == 0 or G.place != "town" or g.busy > 0 or s.town.p == null or r.bell.on: return
	var best: Person = null
	var d := NEAR
	for who: String in s.town.p.folk:
		var f: Variant = s.town.p.folk[who]
		if not is_instance_valid(f) or not f.visible or f.pose != "stand": continue
		var far: float = Vector2(f.position.x - g.you.position.x, f.position.z - g.you.position.z).length()
		if n > 2 and far < NEAR * 1.6: f.face_to(g.you.global_position) # everybody's looking
		if far < d and who != "The Squirrel":
			d = far
			best = f
	_t -= dt
	if _t > 0.0 or best == null: return
	_t = EVERY[n] * randf_range(0.8, 1.3)
	best.face_to(g.you.global_position)
	g.bark(one(), best)


## On the front page, if there's nothing better, and there's never anything better.
func news() -> Array:
	var n := much()
	if n < 3 or n == 3 and r.season.rested() % 2: return []
	var beds := int(G.flags.get("tally", {}).get("rooms", 0))
	var i := hash("nosy%d" % r.season.rested()) % 5
	return [["HOUSEKEEPER SEEN.", "\"They were just THERE,\" says everybody."], ["HOUSEKEEPER HAS BREAKFAST.", "Turn to page two for what. Turn to page three for how."], ["%d BEDS, AND COUNTING." % beds, "We're counting. The housekeeper's only making them."], ["HOUSEKEEPER WALKS PAST WINDOW.", "Window \"thrilled\"."], ["WHERE'S THE HOUSEKEEPER?", "Behind you. Reading this. Look up and wave."]][i]
