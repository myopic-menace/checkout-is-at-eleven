class_name Bell
extends RefCounted
## Minding the night bell. It's midnight, everybody's in, and everybody wants something: out in the lot there's a table for
## each thing, you've got two hands, and they'll only wait so long. It's over at six, whatever happens, and nothing's lost by it.


## One night. A night that's walked out on goes, and whatever was waiting for it to end goes with it.
class Night extends RefCounted:
	signal over

const LONG := 135.0
## [what it's called, what they say, its colour]
const THINGS := [["towels", "They're all wet, and so's the wall.", "ff7fa8"], ["ice", "It's for the dream. It's boiling in there.", "8ae0ff"], ["cocoa", "The big mug. The BIG mug.", "e09a50"], ["a pillow", "This one's got somebody else's dream in it.", "f4ead6"]]
const SPOTS := [[24.5, 19.0], [44.4, 16.4], [35.0, 18.0], [16.4, 21.5]]
const LOOSE := [["a small whale", "d_whale", {}, 0.3], ["an alarm clock", "d_ringing", {}, 0.8], ["a sheep", "d_sheep", {"n": 0, "hat": 1}, 1.0], ["a wild cushion", "d_pillowblock", {"n": 1, "w": 1.4}, 0.6], ["somebody's left mitten", "d_mitten", {"c": "ff7ab0", "face": 1}, 1.0]]
const DOORS := [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12]
const THANKS := ["Oh, you're a dream.", "Bless you. Goodnight.", "Is it morning? No? Good.", "That's the one. Mmf.", "You're very quick. Do you sleep?", "I'd have come myself, but I'm in the sea.",
	"Shh. It's only just gone back to sleep.", "Put it on the end of the bed. There is an end. Keep walking.", "I'd tip you, but I've only got dream money. It's all got my face on.", "Oh, lovely. Is it still today?", "You've saved a sheep's life. I'll explain in the morning.", "I'll take it from here. Wherever here is.", "Thank you. And thank whoever's behind you.",
	"Perfect. It was a very specific emergency.", "I've rung the bell twice. Once was me, once was the bell.", "Goodnight. Or good morning. Good something.", "I'd get up, but there's a lot of me asleep.", "Ah. That's what I was missing. That, and my shoes.", "You were here before I rang. I've written it down.", "Tell the front desk they're doing a lovely job. That's you, isn't it?",
	"I was going to manage without. I managed for nearly nine minutes.", "Somebody in here asked for it. It might've been me.", "Leave it on the cloud, would you?", "That's twice you've saved the evening. I missed the first one.", "Marvelous. Mind the third step. It's mine.", "Mmf. Mmf mmf. (That was a thank you.)", "I'll sleep like a log. Like a whole forest.",
	"Is it raining, or is that in here?", "You've got a kind knock.", "I'll never forget this. I will. But it was very nice of you.", "It's just how I dreamed it. Exactly how.", "There's a spare one for you, if you ever stop."]
## And some are always in the same room: said there, now and then.
const OWN := {1: "Come in, dear. No, don't. Lovely. Hum a bit on your way out.", 2: "Careful, it's a long way down. It's a long way up, too.", 3: "Sorry, I was on the other line.", 4: "Just leave it at the shallow end.", 5: "You wouldn't have any syrup? No. No, it's late.", 6: "Forty-one. Forty-two. Thank you. Forty... oh.", 7: "I'd put that on a card, if I still did cards.",
	8: "It's gone off a bit, over in the corner. It'll be sunny by four.", 9: "I'm not asleep. I'm practicing.", 10: "Zzz. (He's got his hand out for it already.)", 12: "Mind the cups. There aren't any cups. Mind them anyway."}
## What goes by while you're out there.
const BY := ["A sleepwalker goes by, carrying their own pillow, like a cat being taken to the vet.", "The ice machine says something in its sleep.", "There's a light on in the pool. There isn't a light in the pool.", "Somebody's left a pair of slippers outside a door, for polishing.", "A dream's got out under a door. It has a look at the lot, and goes back in.", "The sign buzzes. It's trying to hum.", "Two moths are having a disagreement about a lamp.", "An owl asks who. You tell it.",
	"The vending machine drops something, all by itself. It sounds pleased.", "Far off, a train that doesn't stop here thinks about it.", "There's a smell of toast. Nobody's making toast.", "The whole motel breathes in. You wait. There it goes."]
const GONE := ["They've nodded off again. They'll have forgotten by morning.", "Too late. It's all gone quiet in there.", "There's snoring. That's a sort of answer."]

var g: Game
var s: Story
var r: Rounds
var on := false
var asks: Array = [] # {door, what, t, all, node} and what's loose has door 0
var hand: Array = []
var left := 0.0
var score := 0
var streak := 0
var run := 0
var answered := 0
var missed := 0
var night := 0 # how many there've been
var _next := 0.0
var _three := false
var _pane: Pane
var _load: Node3D
var _step := {}
var _t := 0.0
var _night: Night
var _thanks: Array = []
var _by: Array = []
var _owned: Array = [] # rooms that have said their own thing tonight
var _odd := 0.0


func start() -> void:
	on = true
	night = int(G.flags.get("bells", 0))
	G.flags["bells"] = night + 1
	asks = []
	hand = []
	left = LONG
	score = 0
	streak = 0
	run = 0
	answered = 0
	missed = 0
	_next = 1.5
	_three = false
	_owned = []
	_odd = 14.0
	_t = 0.0
	G.hour = 23.0
	s.town.settle()
	for i in THINGS.size():
		var id := "n_%d" % i
		if g.place.things.has(id): g.place.remove(id)
		g.place.put("n_table", SPOTS[i][0], SPOTS[i][1], 45, {"n": i, "c": THINGS[i][2]}, {"id": id, "name": THINGS[i][0].capitalize(), "look": "."})
		g.place.things[id].reach = 1.7
		g.place.things[id].verb = "Take " + THINGS[i][0]
	g.place._mark_paths() # they're solid, so there's a way round them
	for f: Person in g.place.folk.values(): # whoever's still up isn't stood in the towels
		var by := f.position
		for i in 16:
			if f.pose != "stand" or SPOTS.all(func(q: Array) -> bool: return Vector2(f.position.x - q[0], f.position.z - q[1]).length() > 1.5): break
			f.position = g.place.nearest_free(by + Vector3.RIGHT.rotated(Vector3.UP, i * 0.785) * (1.8 + i / 8 * 0.8))
	g.put_you(Vector3(29.5, 0, 19.5), 45.0)
	g.stage.want_zoom = 17.0
	_pane = Pane.new()
	_pane.bell = self
	g.ui.add_child(_pane)
	g.ui.move_child(_pane, 1)
	_step = {"id": "night", "place": "town", "goal": "Mind the night bell", "sub": "It's all on the tables. You've got two hands.", "at": [], "stay": true, "hide": true, "do": use, "arrow": arrow}
	s.now = _step
	s.show_goal()
	Sound.play("ding")
	g.boost = 1.25
	_night = Night.new()
	await _night.over
	await _end()


## Whether it's halfway through or not: the tables go in, and it's quiet.
func clean() -> void:
	on = false
	if g and not g.playing: _night = null
	for q: Dictionary in asks:
		if is_instance_valid(q.node): q.node.queue_free()
	asks = []
	hand = []
	if _pane and is_instance_valid(_pane): _pane.queue_free()
	if _load and is_instance_valid(_load): _load.queue_free()
	_pane = null
	_load = null
	var p := s.town.p
	if p and is_instance_valid(p):
		for i in THINGS.size():
			if p.things.has("n_%d" % i): p.remove("n_%d" % i)
	if g: g.boost = 1.0


## What it's come to so far, in the jar and in the book.
func pay() -> float:
	var tips := snappedf(score / 100.0 * (2.0 if r.season.dow() == 6 else 1.0), 0.25)
	r.season.earned(tips)
	G.tips += tips
	var w := r.season.week()
	w["bells"] = int(w.bells) + answered
	var b := Record.box("night")
	b["best"] = maxi(int(b.get("best", 0)), score)
	b["answered"] = int(b.get("answered", 0)) + answered
	Record.save()
	return tips


## Off to the title, or home, in the middle of it. What's been done counts, and only the once.
func leaving() -> void:
	if not on: return
	pay()
	score = 0
	answered = 0
	missed = 0


func _end() -> void:
	clean()
	g.busy += 1
	Sound.play("win", -4.0)
	g.ui.goal("")
	var big := r.season.dow() == 6
	var was := int(Record.box("night").get("best", 0))
	var tips := pay()
	var of := answered + missed
	var page := OneDay.Done.new({"head": "Six o'clock", "name": "That's the night over", "key": "lobby", "score": score, "was": was, "towels": 0 if answered == 0 else 3 if missed <= of / 12 else 2 if missed <= of / 4 else 1,
		"lines": [["Bells answered", "%d of %d" % [answered, of]], ["Tips" if not big else "Tips, doubled", "$%.2f" % tips]]})
	page.o["rows"] = [["To bed", func() -> void: page.end()]]
	await g.ui.fade(1.0, 0.4)
	g.ui.over.add_child(page)
	g.ui.fade(0.0, 0.4)
	if g.robot:
		print("Bell night ", night, ": ", score, " points, ", answered, " of ", of, ", ", run, " in a row")
		await g.get_tree().process_frame
	else: await page.over
	page.queue_free()
	g.busy -= 1


# ---------------------------------------------------------------- what they want

func hard() -> float: return minf(night, 12.0) # it gets busier the more of them you've done


func _ask() -> void:
	var busy: Array = asks.map(func(q: Dictionary) -> int: return q.door)
	var free := DOORS.filter(func(n: int) -> bool: return not n in busy)
	if free.is_empty(): return
	var n: int = free[randi() % free.size()]
	var what := randi() % THINGS.size()
	var all := Settings.by(42.0, 31.0) - hard() * 0.7
	var at: Vector3 = g.place.things["door%d" % n].at
	var out := Vector3(0, 0, 0.7) if n > 4 else Vector3(0.7, 0, 0)
	var node := g.place.put("n_item", at.x + out.x, at.z + out.z, 45, {"n": what, "c": THINGS[what][2], "big": 1}, {"free": true, "s": 1.5})
	node.set_meta("always", true)
	asks.append({"door": n, "what": what, "t": all, "all": all, "node": node})
	Sound.play("ding", -6.0, randf_range(0.9, 1.15))
	_list()


func _let_out() -> void:
	var q: Array = LOOSE[randi() % LOOSE.size()]
	var at := g.place.nearest_free(Vector3(randf_range(16, 46), 0, randf_range(16, 33)))
	var node := g.place.put(q[1], at.x, at.z, 45, q[2], {"free": true, "s": q[3]})
	node.set_meta("always", true)
	var all := Settings.by(40.0, 30.0)
	asks.append({"door": 0, "what": q[0], "t": all, "all": all, "node": node, "way": PackedVector3Array()})
	Sound.play("squeak")


## What there is to use: the tables, and any door that's ringing.
func _list() -> void:
	_step["at"] = range(THINGS.size()).map(func(i: int) -> String: return "n_%d" % i) + asks.filter(func(q: Dictionary) -> bool: return q.door > 0).map(func(q: Dictionary) -> String: return "door%d" % q.door)


func use(id: String) -> void:
	if id.begins_with("n_"):
		var what := int(id.right(1))
		if hand.size() == 2: hand.pop_front()
		hand.append(what)
		Sound.play("pick", -4.0)
		_carry()
		return
	var n := int(id.trim_prefix("door"))
	for q: Dictionary in asks:
		if q.door != n: continue
		if not q.what in hand:
			Sound.play("thud")
			g.bark("It's %s they're after." % THINGS[q.what][0])
			return
		hand.erase(q.what)
		_carry()
		var own: bool = OWN.has(n) and randf() < 0.3 and not n in _owned
		if own: _owned.append(n)
		_did(q, OWN[n] if own else _next_of(_thanks, THANKS))
		return


## The next one out of the hat. It's not filled up again till they've all been said, however many nights that takes.
func _next_of(hat: Array, l: Array) -> String:
	if hat.is_empty():
		hat.append_array(l)
		hat.shuffle()
	return hat.pop_back()


func _did(q: Dictionary, words: String) -> void:
	streak += 1
	run = maxi(run, streak)
	answered += 1
	score += 20 + roundi(30.0 * q.t / q.all) + mini(streak, 10) * 2
	Sound.play("chime", -3.0, 0.8 + mini(streak, 12) * 0.05)
	g.bark(words)
	_drop(q)


func _drop(q: Dictionary) -> void:
	asks.erase(q)
	var n: Node3D = q.node
	if is_instance_valid(n):
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.25)
		t.tween_callback(n.queue_free)
	_list()


func _carry() -> void:
	if _load and is_instance_valid(_load): _load.queue_free()
	_load = Node3D.new()
	g.you.add_child(_load)
	for i in hand.size():
		var n := Kit.prop("n_item", {"n": hand[i], "c": THINGS[hand[i]][2]})
		n.position = Vector3(0, 1.95 + i * 0.5, 0)
		_load.add_child(n)


func arrow() -> Variant:
	if Settings.level > 1: return null
	var q := _urgent()
	if q.is_empty(): return null
	if q.door == 0: return q.node.position + Vector3(0, 1.6, 0)
	if q.what in hand: return g.place.things["door%d" % q.door].at + Vector3(0, 3.6, 0)
	return g.place.things["n_%d" % q.what].at + Vector3(0, 2.0, 0)


## Whoever'd be best to see to next: what's in hand first, and then whoever's waited longest.
func _urgent() -> Dictionary:
	var best := {}
	var least := INF
	for q: Dictionary in asks:
		var k: float = q.t - (100.0 if q.door > 0 and q.what in hand else 0.0)
		if k < least:
			least = k
			best = q
	return best


func tick(dt: float) -> void:
	if not on: return
	if not g.playing or G.place != "town":
		clean()
		return
	_t += dt
	for q: Dictionary in asks:
		if q.door > 0 and is_instance_valid(q.node): q.node.position.y = 2.5 + sin(_t * 3.0 + q.door) * 0.12
	if g.busy > 0: return
	left -= dt
	g.stage.want_zoom = maxf(g.stage.want_zoom, 15.0)
	var through := 1.0 - left / LONG
	_odd -= dt
	if _odd <= 0.0 and g.ui.barks.is_empty(): # it's quiet enough to notice things
		_odd = randf_range(20.0, 32.0)
		g.bark(_next_of(_by, BY))
	if left > 8.0: _next -= dt
	if _next <= 0.0:
		_next = maxf(3.0, Settings.by(9.5, 7.6) - hard() * 0.22 - through * 2.4)
		if asks.size() < 3 + int(through * 3.0) + int(hard() / 4.0):
			if randf() < 0.16 and not asks.any(func(q: Dictionary) -> bool: return q.door == 0): _let_out()
			else: _ask()
	if not _three and through > 0.5:
		_three = true
		g.bark("Three o'clock. It's always three o'clock.")
		for i in 2 + int(hard() / 5.0): _ask()
	for q: Dictionary in asks.duplicate():
		q.t -= dt
		if q.door == 0: _wander(q, dt)
		if q.t <= 0.0 and q in asks:
			missed += 1
			streak = 0
			Sound.play("sleep" if q.door > 0 else "squeak", -4.0)
			g.bark(GONE[missed % 3] if q.door > 0 else "It's gone under a door. It's somebody's dream now.")
			_drop(q)
	if left <= 0.0:
		on = false
		_night.over.emit()


func _wander(q: Dictionary, dt: float) -> void:
	var n: Node3D = q.node
	if (n.position - g.you.position).length() < 1.5:
		_did(q, "Got you. Back in your dream.")
		return
	if q.way.is_empty(): q.way = g.place.path(n.position, g.place.nearest_free(Vector3(randf_range(14, 47), 0, randf_range(15, 34))))
	if q.way.is_empty(): return
	var d: Vector3 = (q.way[0] - n.position) * Vector3(1, 0, 1)
	if d.length() < 0.15: q.way.remove_at(0)
	else:
		n.position += d.limit_length(dt * Settings.by(1.6, 2.4))
		n.position.y = absf(sin(_t * 8.0)) * 0.25
		n.rotation.y = atan2(d.x, d.z)


## For a robot: what to use next, or where to go.
func pick() -> Variant:
	var q := _urgent()
	if q.is_empty(): return null
	if q.door == 0: return q.node.position * Vector3(1, 0, 1)
	return "door%d" % q.door if q.what in hand else "n_%d" % q.what


func clock() -> String:
	var h := 6.0 * (1.0 - maxf(left, 0.0) / LONG)
	return "%d:%02d AM    %d" % [12 if int(h) == 0 else int(h), int(fmod(h, 1.0) * 6) * 10, score]


## Who's rung, what for, and how long they'll put up with it.
class Pane extends Control:
	var bell: Bell

	func _ready() -> void:
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_dt: float) -> void:
		visible = Game.me.ui.over.get_child_count() == 0
		queue_redraw()

	func _draw() -> void:
		var y := Game.me.ui.goal_box.position.y + Game.me.ui.goal_box.size.y + 8.0
		for q: Dictionary in bell.asks:
			var k: float = q.t / q.all
			var a := Rect2(16, y, 270, 42)
			var c := Color(Bell.THINGS[q.what][2]) if q.door > 0 else UI.TEAL
			var held: bool = q.door > 0 and q.what in bell.hand
			draw_rect(a, UI.BACK)
			draw_rect(a, UI.TEAL if held else UI.LINE, false, 2)
			draw_rect(Rect2(a.position + Vector2(10, 11), Vector2(14, 14)), c)
			draw_string(Kit.bold, a.position + Vector2(34, 26), "Room %d" % q.door if q.door > 0 else "Loose", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, UI.TEXT)
			draw_string(Kit.ui, a.position + Vector2(112, 26), Bell.THINGS[q.what][0] if q.door > 0 else q.what, HORIZONTAL_ALIGNMENT_LEFT, 150, 21, c)
			draw_rect(Rect2(a.position + Vector2(10, 33), Vector2(250, 4)), Color(1, 1, 1, 0.1))
			draw_rect(Rect2(a.position + Vector2(10, 33), Vector2(250 * k, 4)), UI.TEAL if k > 0.5 else UI.AMBER if k > 0.25 else Color("ff5a5a"))
			y += 48.0
