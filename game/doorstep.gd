class_name Doorstep
extends RefCounted
## Not everybody's in bed when the door opens. Most days after the story one of the rooms has a surprise at it, and it's seen to on the
## step, or not far off, before the dream's begun. Which it is goes with the room: {"up": "twins", "upped": true when it's over}.
## None comes round again till they all have. Any that takes you off down the lot can be left, and the room done anyway.

## [what's said when you've knocked, what the step's like after]
const ALL := {
	"story": "There's a light on under the door. It opens before you've knocked.",
	"parade": "You knock. Something in there says, \"One at a time, please.\"",
	"helper": "The door's open. There's a smell of polish. It isn't your polish.",
	"fort": "The door opens as far as a quilt, hung up on the inside. There's a flashlight on behind it.",
	"twins": "You knock, and three of them open it.",
	"walker": "The door's open, and the bed's warm. There are footprints going away down the lot. They're very relaxed footprints.",
	"tiny": "You knock. The door's open, and there's nobody there. Then a long way off something very small shouts, \"DOWN HERE.\"",
	"trail": "Nobody answers. There's a note on the door.",
	"floater": "You knock. Somebody says, \"Up here.\" They don't mean upstairs. There isn't an upstairs."}
const AWAY := ["twins", "walker", "tiny", "trail", "floater"] # these are seen to outside
## What the story's to be about, and what that does to the dream.
const PLACES := {
	"night": ["Under the moon, with the lamps turned low.", "Oh, good. I never know what to do with my face when it's bright."], "small": ["In a house so big that nobody'd ever seen the ceiling.", "Did they have a ladder? ...Don't tell me."],
	"big": ["In a house so small that they wore it as a hat.", "I had a hat like that. I had a house like that."], "quick": ["On a train that was late for itself.", "Then you'd better tell it quickly."],
	"sheep": ["On a hill with far too many sheep.", "How many? ...No. That's how they get you."], "bubbles": ["At the bottom of the sea. They'd stopped noticing.", "Was it damp? It sounds damp. Go on."],
	"gold": ["Somewhere so fancy that the soup had buttons.", "I'd want to sit up straight for that. I'll lie down straight."], "stars": ["In a house with no roof. They liked the company.", "I'd leave a lamp on. So they could see in."]}
const HEROES := [["a small king with a cold.", "The poor thing. Was it on his chest?"], ["a goose who was owed money.", "They never forget. Go on."], ["a door that only opened on Tuesdays.", "What did it do the rest of the week?"], ["a lamp that was afraid of the dark.", "It's always the ones you wouldn't expect."],
	["a spoon with ideas.", "I've met that spoon."], ["somebody just like you, only taller.", "How much taller?"]]
const ENDS := [["With everybody home.", "That's the right end. That's the one I'd have had."], ["With a sandwich.", "What was in it? ...No. Let me lie there and wonder."], ["It doesn't. They all just stop for the night.", "Can they do that? ...Can I?"]]
const TRAIN := [["lavalamp", "a lava lamp"], ["suitcase", "a suitcase"], ["d_teapot", "a teapot"], ["trophycup", "a trophy"], ["d_globe", "a very small town"], ["d_ball", "a ball"], ["d_paperboat", "a paper boat"], ["d_mitten", "a mitten"], ["gnome", "a gnome"], ["d_sheep", "a sheep"], ["d_oddsock", "an odd sock"], ["cat", "a cat"]]
## [what's asked, the answers with the right one first, what's said to it, and what's said to anything else]
const WORDS := [
	["What do you lose whenever you stand up?", ["Your lap.", "Your keys.", "The argument."], "...Yes. I've just checked. It's gone.", "No. I've still got that."],
	["What gets wetter the more it dries?", ["A towel.", "The weather.", "A joke."], "There's one in here. It's soaked.", "That isn't on my list. My list's got one thing on it."],
	["What's got a bed, and never sleeps in it?", ["A river.", "You.", "A furniture shop."], "It's nothing but bed, and it's up all night.", "That's personal. Try again."],
	["What's full of holes, and still holds water?", ["A sponge.", "An alibi.", "This motel."], "Right. It's a wonder it's not on the news.", "It'd leak. I'd know. I'm under it."],
	["What goes up and never comes down?", ["Your age.", "The elevator.", "The rent."], "Every year. You'd think it'd stop for lunch.", "I've seen that come down. I was in it."],
	["What can you catch and not throw?", ["A cold.", "A bus.", "My drift."], "Don't bring one in.", "Somebody will have thrown one. There's always somebody."],
	["What's got hands, and can't clap?", ["A clock.", "A glove shop.", "The night manager."], "That's why it always looks so sorry.", "I've heard it clap. It was only being polite."]]
## Where a note might send you: [what it says, where]
const GONE := [["Gone to see if the water's in.", Vector3(30.0, 0, 30.4)], ["Gone where the socks go. Back in a minute.", Vector3(68.5, 0, 19.4)], ["Gone to catch a bus. If I catch it, I'll let it go again.", Vector3(10.6, 0, 43.0)], ["Gone to look at a pie. Only look.", Vector3(66.6, 0, 38.0)],
	["Gone to buy a postcard of here. I'm sending it here.", Vector3(80.5, 0, 38.0)], ["Gone to ring the bell on the front desk. I've always wanted to.", Vector3(54.5, 0, 20.4)], ["Gone as far as it goes. It goes quite a way.", Vector3(86.6, 0, 33.0)]]
const FOUND := ["You read them! Nobody ever reads them. I once left one that said \"HELP\", and somebody corrected the spelling.", "Is it time? I only came out for a second. I think it was a second yesterday.", "I was going to leave one more. It said \"Behind you\"."]
const HEAVY := [["suitcase", "A suitcase", "It's full of other suitcases."], ["trophycup", "A trophy", "It's for weightlifting. It looks pleased."], ["d_teapot", "A teapot", "It's still got the tea in."], ["rock", "A rock", "It's had nothing on all day."], ["gnome", "A gnome", "Solid. He'll be insufferable about it."], ["toilet", "A toilet", "Nobody says anything about the toilet."]]
const MUTTER := ["Zzz. Two tickets, please. One's for the horse.", "Zzz. Could you hold the ladder? Both ends.", "Zzz. It was like that when I got here.", "Zzz. Left a bit. That's Belgium.", "Zzz. I'd like to speak to the soup.", "Zzz. I'm not asleep. This is just my walk.", "Zzz. Tell the goose I'll pay on Friday."]
const PAY := 3.0

static var only := "" # for looking at one of them

var g: Game
var s: Story
var staged := false # the cart waits round the corner, so there's room to see
var _k := "" # what's going on outside, and at which room
var _room := 0
var _t := 0.0
var _trail: Array = [] # where you've been, for somebody small to go too
var _with := false # they've seen you
var _nodes: Array = []
var _was := Vector3.INF
var _cord: MeshInstance3D
var _just: Array = [] # tied on this minute, and not written down yet
var _off: Array = [] # lampposts that would have stood in front of it all


# ---------------------------------------------------------------- which room, and what

func deal(out: Array, rng: RandomNumberGenerator, back: String) -> void:
	if only == "" and rng.randf() > 0.8: return
	var l := out.filter(func(q: Dictionary) -> bool: return q.key != back and fits(q))
	if l.is_empty(): return
	var had: Array = G.flags.get("ups", []).filter(func(k: String) -> bool: return ALL.has(k))
	var left := ALL.keys().filter(func(k: String) -> bool: return not k in had)
	if left.is_empty():
		left = ALL.keys().filter(func(k: String) -> bool: return k != had[-1])
		had = []
	var k: String = left[rng.randi() % left.size()] if only == "" else only
	if k == "helper": # somebody with something to tell you has jobs of their own
		var free := l.filter(func(q: Dictionary) -> bool: return not s.regulars.on(q))
		if free.is_empty(): k = "story" if only == "" else k
		else: l = free
	had.append(k)
	G.flags["ups"] = had
	l[rng.randi() % l.size()]["up"] = k


## A room with one guest, on an ordinary sort of day, and somebody who can stand on a step.
func fits(q: Dictionary) -> bool:
	return q.get("with", "") == "" and not q.has("as") and Cast.LOOKS.has(s.dreams[q.key].own)


func on() -> bool: return _k != "" and s.now.get("id", "").begins_with("o_")
func _q() -> Dictionary:
	for q: Dictionary in G.flags.get("rooms", []): if int(q.room) == _room: return q
	return {}
func who() -> String: return s.dreams[_q().key].own if not _q().is_empty() else ""
func _rng(k := 0) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(_q().seed) + 31 + k
	return rng


func _at() -> Vector3: return Town.outside(_room)
func _out() -> Vector3: return Vector3(0, 0, 1) if _room > 4 else Vector3(1, 0, 0)
func _along() -> Vector3: return Vector3(1, 0, 0) if _room > 4 else Vector3(0, 0, 1)


## Some of them have got a way of putting things.
func _says(line: String) -> Array:
	match String(_q().key):
		"quarry": line = "(whispering) " + line
		"bag": line = "Zzz. " + line
	return [who(), line]


## Which way there's room, along the front: the two in the corner have a wall on one side, and so has the last one.
func _side() -> float: return -1.0 if _room == 12 else 1.0


## Whether anybody could walk from there to the door in a few steps. If not, it's the other side of a wall.
func _by_door(at: Vector3) -> bool:
	var p := s.town.p
	return not p.hits(at, 0.3) and p.room_of(at) < 0 and not p.path(_at(), at).is_empty() and p.path(_at(), at)[-1].distance_to(at) < 0.7 and p.trek(_at(), at) < at.distance_to(_at()) * 1.6 + 1.0


## Where you'd stand: off to the side with nothing going on, or back a bit, wherever there's room.
func _yours(far: float, line := false) -> Vector3:
	var them := _at() + _out() * 0.5
	for side: float in [1.0] if line else [1.0, -1.0]: # beside them, not between them and whoever's watching, and not in the way of a parade
		for q: Vector2 in [Vector2(-far, 1.3), Vector2(-far, 2.2), Vector2(-far - 0.6, 1.8)]:
			var at := s.town.p.nearest_free(_at() + _along() * q.x * _side() * side + _out() * q.y)
			var d := at - them
			if d.x + d.z < 1.5 and absf(d.x - d.z) > 1.5 and _by_door(at): return at
	for q: Vector2 in [Vector2(-far, 1.3), Vector2(-far, 2.2), Vector2(-far * 0.7, 2.6), Vector2(-1.0, 3.0), Vector2(0, 3.0), Vector2(0.8, 2.4)]:
		var at := s.town.p.nearest_free(_at() + _along() * q.x * _side() + _out() * q.y)
		if _by_door(at): return at
	return _at()


## Room made on the step, and you standing back a bit: anybody who's in the way has gone for a wander.
func _stage(near := 9.5, line := false) -> void:
	await g.ui.fade(1.0, 0.25 if g.robot == null else 0.01)
	staged = true
	var p := s.town.p
	for w: String in p.folk.keys(): if w == who() or p.folk[w].position.distance_to(_at()) < (9.0 if near > 0.0 else 5.0): p.drop(w)
	for n: Node in p._still.get_children():
		if not n is Node3D or n.get_meta("kind", "") != "lamppost" or not n.visible: continue
		var d: Vector3 = n.position - _at()
		if d.x + d.z > 0.0 and d.x + d.z < 16.0 and absf(d.x - d.z) < 14.0:
			n.visible = false
			_off.append(n)
	s.cats.shoo(_at() + _out() * 1.5, 7.0)
	g.put_you(_yours(1.9 if near > 0.0 else 3.4, line))
	g.you.face_to(_at())
	if near > 0.0: g.cam(_at() + _out() * 1.2 + Vector3(0, 0.9, 0), near)
	await g.ui.fade(0.0, 0.25 if g.robot == null else 0.01)


func _lamps() -> void:
	for n: Variant in _off: if is_instance_valid(n): n.visible = true
	_off = []


## Out on the step, facing you.
func _stand() -> Person:
	var at := _at() + _out() * 0.5
	var n := s.town.p.person(who(), at.x, at.z)
	n.set_meta("always", true)
	n.face_to(g.you.position)
	g.you.face_to(at)
	return n


## The nearest there is to there that can be stood on, and seen, with nobody at it already.
func _clear(at: Vector3) -> Vector3:
	var p := s.town.p
	for ring in 9:
		for i in maxi(1, ring * 6):
			var to := p.nearest_free(at + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / maxi(1, ring * 6)) * ring * 0.8)
			if p.hits(to, 0.6) or p.room_of(to) >= 0 or p.behind(to) != "": continue
			if p.things.keys().any(func(id: String) -> bool: return not id.begins_with("o_") and id != "@" + who() and p.things[id].at.distance_to(to) < 1.7): continue
			return to
	return p.nearest_free(at)


# ---------------------------------------------------------------- knock, knock

## Told when a door's tried. Whether that's you off down the lot, or it's straight on in.
func knock(q: Dictionary) -> bool:
	if not q.has("up") or q.get("upped", false) or not ALL.has(q.up): return false
	_room = int(q.room)
	var k: String = q.up
	Sound.play("thump", -4.0, 1.4)
	await g.talk([ALL[k]])
	if k in AWAY:
		if k == "trail": await g.talk(["\"%s\"" % GONE[_way()[0]][0]])
		if await g.ask("You", {"twins": "Two of them must be dreams that got out early.", "walker": "They ought to be walked home. Gently.", "tiny": "It's a long lot, if you're that size.", "trail": "It's got an arrow on it, and the arrow's got a smile.", "floater": "They're up by the gutter, and they have a cord on their robe."}[k], ["I'll see to it.", "They'll manage. Do the room."], -1) == 1:
			_over(q, false)
			return false
		_k = k
		_begin()
		s.n = s.index["o_0"]
		await s.begin_step()
		return true
	await _stage(9.5, k == "parade")
	match k:
		"story": await _story(q)
		"parade": await _parade()
		"helper": await _helper(q)
		"fort": await _fort()
	_over(q, true)
	staged = false
	g.cam_back()
	return false


func _over(q: Dictionary, paid: bool) -> void:
	q["upped"] = true
	G.flags.erase("upon")
	if not paid: return
	G.flags["ups_done"] = int(G.flags.get("ups_done", 0)) + 1
	g.tip(PAY + int(q.seed) % 5 * 0.5)
	if int(G.flags.ups_done) % 5 == 0: g.postcard()


func _begin() -> void:
	for f: String in G.flags.keys(): if f.begins_with("o_"): G.flags.erase(f)
	G.flags["upon"] = _room
	_steps()


## Carried on with, after a rest or a stay in a cabin: it's all put back but what's been seen to. Whether there was one.
func resume() -> bool:
	var room := int(G.flags.get("upon", 0))
	if room == 0: return false
	_room = room
	var q := _q()
	if q.is_empty() or q.get("done", false) or q.get("upped", false) or not q.get("up", "") in AWAY or not (G.step_id.begins_with("o_") or s.now.get("id", "").begins_with("o_") or str(G.flags.get("stay", {}).get("back", "")).begins_with("o_")):
		G.flags.erase("upon")
		return false
	_k = q.up
	_steps()
	return true


func _steps() -> void:
	s.rounds.loose.drop_steps()
	_t = 0.0
	_trail = []
	_with = false
	_was = Vector3.INF
	_just = []
	var w := who()
	var out := []
	match _k:
		"twins":
			var ids := ["o_twin0", "o_twin1", "o_twin2"]
			out = [{"goal": "Find the real one", "sub": "Two of them are only being dreamed. Have a good look.", "at": ids, "one": true, "right": ids[_rng().randi() % 3], "hide": true, "verb": "It's you", "start": _three, "do": _chosen}]
		"walker":
			out = [{"goal": "Steer %s home" % w, "sub": "They're asleep. Get behind them, and they'll walk.", "start": _asleep, "live": _steer, "bot": func() -> Vector3: return s.behind(_node(), _at(), 1.4), "arrow": func() -> Vector3: return _node().position + Vector3(0, 2.6, 0) if _node() else _at(), "do": _home.bind([["Zzz. Is this my stop?"]], "In they go, and the bed creaks. They never opened their eyes.")}]
		"tiny":
			out = [{"goal": "Bring %s home" % w, "sub": "They've got very short legs. Don't get too far ahead.", "start": _shrunk, "live": _follow, "bot": _wait_up, "arrow": func() -> Vector3: return _wait_up() + Vector3(0, 1.4 if _wait_up() != _at() else 2.6, 0), "do": _home.bind([["Thank you. It's the curbs. They're cliffs."], ["I'll be the right size again once I've lain down. It's only the altitude."]], "They go in under the door. They could have used the door.")}]
		"trail":
			var l := _way()
			for i in 2: out.append({"goal": "\"%s\"" % GONE[l[i]][0], "sub": "That's all the note says.", "at": "o_note%d" % i, "hide": true, "verb": "Read it", "start": _pin.bind(i), "arrow": _nudge.bind("o_note%d" % i), "do": _read.bind(i)})
			out.append({"goal": "\"%s\"" % GONE[l[2]][0], "sub": "It's a bit smudged. They can't be far ahead.", "at": "@" + w, "hide": true, "start": func() -> void: _t = 0.0, "arrow": _nudge.bind("@" + w), "do": _caught})
		"floater":
			out = [{"goal": "Find something heavy", "sub": "Three of them ought to bring %s down." % w, "at": ["o_heavy0", "o_heavy1", "o_heavy2"], "verb": "Tie it to the cord", "start": _aloft, "do": _tied},
				{"goal": "See if %s is all right" % w, "at": "@" + w, "do": _landed}]
	s.rounds.put_out(out)
	if _k != "trail": for st: Dictionary in out: st.cart = false # it'd be in the way of whoever's behind you


## Whoever's out there on account of it, for whoever puts people where they stand.
func guests(extra: Dictionary) -> void:
	if not on() or _q().is_empty(): return
	var at := _up()
	match _k:
		"walker", "tiny": at = _far()
		"trail": at = _clear(GONE[_way()[2]][1])
	extra[who()] = [at.x, at.z, 45, "stand"]


## Where the one with the cord comes down.
func _up() -> Vector3: return _at() + _along() * (4.0 if _room == 7 else 1.5) * _side() + _out() * 2.2 # there's a vine by Room 7


func _node() -> Person: return s.town.p.folk.get(who()) if s.town.p and is_instance_valid(s.town.p) and _k != "" else null


## A fair walk off, and not a hike.
func _far() -> Vector3:
	var l := [Vector3(37.0, 0, 20.0), Vector3(21.0, 0, 36.0), Vector3(45.0, 0, 33.0), Vector3(51.0, 0, 40.0), Vector3(29.0, 0, 33.4), Vector3(47.0, 0, 21.0), Vector3(25.0, 0, 43.0)].map(_clear)
	var near := l.filter(func(v: Vector3) -> bool: return s.town.p.trek(v, _at()) > 16.0 and s.town.p.trek(v, _at()) < 40.0)
	return near[_rng(5).randi() % near.size()] if not near.is_empty() else l[0]


## Told all the time.
func tick(dt: float) -> void:
	if _k == "":
		if not _off.is_empty() and (g.busy == 0 or G.place != "town"): _lamps()
		return
	if not s.now.get("id", "").begins_with("o_") or G.place != "town":
		if g.busy == 0 or G.place != "town": clean()
		return
	_t += dt
	var n := _node()
	if _k == "floater" and n and s.now.id == "o_0":
		var up := 1.3 * (3 - _tied_on()) + (sin(_t * 1.3) * 0.16)
		n.position.y = lerpf(n.position.y, up, minf(1.0, dt * 2.0))
		n.pose = "float"
		_string(n)


## Everything back where it was.
func clean() -> void:
	var p := s.town.p
	if p and is_instance_valid(p):
		for id: String in p.things.keys(): if id.left(6) in ["o_twin", "o_note", "o_heav"]: p.remove(id)
		for q: Dictionary in G.flags.get("rooms", []):
			if int(q.room) == _room: p.drop(s.dreams[q.key].own)
		s.town._part = ""
	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
	_nodes = []
	_cord = null
	_lamps()
	_k = ""


## Done out there, and the room's still to do.
func _done() -> void:
	var by_hand: bool = s.now.has("at") # those don't go on to the next one by themselves
	_over(_q(), true)
	clean()
	s.rounds.loose.drop_steps()
	s.now = {}
	s.n = s.index["rest"] - 1
	if by_hand:
		s.n += 1
		await s.begin_step()


## When they're spoken to, in the middle of it.
func use(id: String) -> bool:
	if not on() or id != "@" + who(): return false
	match _k:
		"walker": g.bark(Fresh.of(MUTTER), _node())
		"tiny": g.bark("LEAD ON! I'm right behind you!" if _with else "There you are!", _node(), 0.9)
		_: g.bark("Any time you like.", _node())
	return true


func _home(_id: String, lines: Array, then: String) -> void:
	var n := _node()
	if n: n.speed = 0.0
	Sound.play("chime", -6.0)
	await g.talk(lines.map(func(l: Array) -> Array: return _says(l[0]) if _k != "walker" else [who(), l[0]]) + [then])
	await _done()


# ---------------------------------------------------------------- on the step

func _story(q: Dictionary) -> void:
	_stand()
	var rng := _rng()
	await g.talk([_says("I can't get off. I tried counting sheep, and they started counting back."), _says("You don't know any stories, do you? It needn't be good.")])
	var l := HEROES.duplicate()
	var three := []
	for i in 3: three.append(l.pop_at(rng.randi() % l.size()))
	var i := await g.ask("You", "Once upon a time there was...", three.map(func(h: Array) -> String: return "..." + h[0]))
	await g.talk([_says(three[i][1])])
	var keys := PLACES.keys()
	var four := []
	for k in 4: four.append(keys.pop_at(rng.randi() % keys.size()))
	i = await g.ask(who(), "Where did they live?", four.map(func(k: String) -> String: return PLACES[k][0]))
	q["twist"] = four[i]
	await g.talk([_says(PLACES[four[i]][1])])
	i = await g.ask(who(), "And how does it end?", ENDS.map(func(e: Array) -> String: return e[0]))
	await g.talk([_says(ENDS[i][1]), "They've gone, before the last word's out. On the other side of the door you can hear it starting, from the beginning."])


func _parade() -> void:
	var rng := _rng()
	var l := TRAIN.duplicate()
	var row := []
	for i in 5: row.append(l.pop_at(rng.randi() % l.size()))
	await g.talk(["It opens, and out they come. You'd better keep track. Somebody's bound to ask."])
	var from := _at() + _out() * 1.0
	g.cam(from + _along() * 3.2 * _side(), 8.0)
	await g.wait(0.6)
	var p := s.town.p
	for q: Array in row:
		var n := Kit.prop(q[0], {})
		p.add_child(n)
		n.set_meta("always", true)
		n.position = from
		n.rotation.y = 0.5
		n.scale = Vector3.ONE * 0.05
		_nodes.append(n)
		Sound.play("pop", -6.0, rng.randf_range(0.8, 1.3))
		var big := _fit(n)
		var t := n.create_tween()
		t.tween_property(n, "scale", Vector3.ONE * big, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(n, "position", from + _along() * 7.0 * _side(), 2.8)
		for hop in 5: # and they hop
			t.parallel().tween_property(n, "rotation:z", 0.14 * (1 if hop % 2 == 0 else -1), 0.5).set_delay(hop * 0.55)
		t.tween_property(n, "scale", Vector3.ONE * 0.05, 0.25)
		t.tween_callback(n.queue_free)
		await g.wait(1.5 if g.robot == null else 0.05)
	await g.wait(1.9 if g.robot == null else 0.05)
	g.cam(_at() + _out() * 1.2 + Vector3(0, 0.9, 0), 9.5)
	_stand()
	await g.talk([_says("Have they all gone? I only had one of them in for a glass of water.")])
	var right := 0
	var k := 1 + rng.randi() % 3
	right += await _which("What came out right after %s?" % row[k - 1][1], row[k][1], row, row[k - 1][1], rng)
	right += await _which("And who was last out?", row[4][1], row, "", rng)
	await g.talk([_says(["I'll never know, then. I'll leave the window open.", "That's one of them. I'll wait up for the other.", "Then that's everybody. You ought to be on the door of somewhere."][right])])
	if right == 2: g.tip(1.5)


func _which(what: String, right: String, row: Array, not_: String, rng: RandomNumberGenerator) -> int:
	var l := row.map(func(q: Array) -> String: return q[1]).filter(func(n: String) -> bool: return n != right and n != not_)
	while l.size() > 2: l.pop_at(rng.randi() % l.size())
	l.insert(rng.randi() % 3, right)
	var i := await g.ask(who(), what, l.map(func(n: String) -> String: return n[0].to_upper() + n.substr(1) + "."))
	Sound.play("good" if l[i] == right else "bonk", -8.0)
	return 1 if l[i] == right else 0


## So they're all about as big as each other, going by what there is of them to see.
func _fit(n: Node3D) -> float:
	var all := AABB()
	for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
		if not m is MeshInstance3D: continue
		var box: AABB = n.global_transform.affine_inverse() * (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		all = box if all.size == Vector3.ZERO else all.merge(box)
	return clampf(1.25 / maxf(0.05, all.get_longest_axis_size()), 0.2, 8.0)


func _helper(q: Dictionary) -> void:
	_stand()
	await g.talk([_says("I've done it. I thought I'd save you the bother. I've done them all."), "You look in. The bed's made, with the lamp in it. The towels have been folded into something. It might be a swan. It might be a warning."])
	var i := await g.ask(who(), "Well? You can be honest.", ["It's the best I've ever seen.", "You've made the bed on top of the lamp.", "Is that a swan?"])
	await g.talk([_says(["I knew it. I've been wasted on the other thing.", "He looked tired.", "It's a towel. You're thinking of a different towel."][i]), _says("I've started on the dream, too. There's only a couple of things left. I couldn't reach them.")])
	q["jobs"] = 2


func _fort() -> void:
	var rng := _rng()
	var p := s.town.p
	var quilt := Kit.prop("u_fort", {"n": rng.randi() % 6})
	quilt.position = p.things["door%d" % _room].node.position + _along() * 0.5 + _out() * 0.12 + Vector3(0, 2.3, 0) # it's hung from the top
	quilt.rotation.y = 0.0 if _room > 4 else PI / 2.0
	quilt.set_meta("always", true)
	p.add_child(quilt)
	var beam := Kit.prop("u_beam", {}) # whoever's in there is having a look round
	quilt.add_child(beam)
	var t := beam.create_tween().set_loops()
	for at: Vector2 in [Vector2(-0.3, -0.7), Vector2(0.26, -1.1), Vector2(0.1, -0.55), Vector2(-0.24, -1.5)]: t.tween_property(beam, "position", Vector3(at.x, at.y, 0.12), 1.1).set_trans(Tween.TRANS_SINE)
	await g.talk([[who(), "Halt! This is a fort. It's got rules."], [who(), "There's a question, and then there's the password."]])
	var q: Array = WORDS[rng.randi() % WORDS.size()]
	await _riddle(q[0], q[1], q[2], q[3], rng)
	await _riddle("What's the password?", ["Please?", "Swordfish.", "Housekeeping."], "...Nobody's ever got that. They all try \"swordfish\".", "That's what somebody who didn't know would say.", rng)
	t.kill()
	beam.visible = false
	Sound.play("paper", -6.0, 0.7)
	quilt.create_tween().tween_property(quilt, "scale:y", 0.08, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await g.wait(0.4 if g.robot == null else 0.01)
	_stand()
	await g.talk(["The quilt goes up. There's a flashlight, half a cracker, and a sign that says KEEP OUT, facing in.", _says("You can come in. Mind the moat. It's the bath mat.")])
	if is_instance_valid(quilt): quilt.queue_free()


func _riddle(what: String, answers: Array, yes: String, no: String, rng: RandomNumberGenerator) -> void:
	var l := answers.duplicate()
	while true:
		var order := []
		var from := l.duplicate()
		while not from.is_empty(): order.append(from.pop_at(rng.randi() % from.size()))
		var i := await g.ask(who(), what, order)
		if order[i] == answers[0]:
			Sound.play("good", -6.0)
			await g.talk([_says(yes)])
			return
		Sound.play("bonk", -8.0)
		await g.talk([_says(no)])
		l.erase(order[i]) # so there's an end to it


# ---------------------------------------------------------------- three of them

func _row() -> Array:
	var l := range(3).map(func(i: int) -> Vector3: return _at() + _out() * 0.8 + _along() * (i - 1) * 1.8)
	for turn in 8: # along a bit, till none of them's in a wall
		if l.all(_by_door): break
		l = l.map(func(v: Vector3) -> Vector3: return v + _along() * 0.45 * _side() + _out() * 0.1)
	return l


func _three() -> void:
	var p := s.town.p
	p.drop(who())
	await _stage(0.0)
	staged = false
	var right := int(String(s.now.right).right(1))
	var tells := [0, 1, 2]
	tells.remove_at(_rng(3).randi() % 3)
	var row := _row()
	for i in 3:
		var at: Vector3 = row[i]
		var n := Person.make(who(), Cast.look(who()))
		n.position = at
		n.turn(0.0 if _room > 4 else PI / 2.0, true)
		n.set_meta("always", true)
		p.add_child(n)
		var id := "o_twin%d" % i
		p.things[id] = {"node": n, "at": at, "name": who(), "reach": 1.1, "look": ""}
		if i == right: continue
		match tells.pop_back():
			0: n.position.y += 0.34 # it hasn't noticed the ground
			1: n.speed = 2.6 # it's going somewhere, and it isn't getting there
			2: n.scale = Vector3.ONE * 0.84 # it's been dreamed from a bit farther off
	g.bark("It's me!", p.things["o_twin0"].node)
	await g.wait(0.5)
	g.bark("No, it's me!", p.things["o_twin2"].node)


func _chosen(id: String) -> void:
	if id != s.now.right:
		var n: Node3D = s.town.p.things[id].node
		await g.talk([[who(), "Well spotted! ...Oh. No. Hang on."], "It looks down at itself, says \"Oh, that's a shame\", and goes out like a lamp."])
		s.town.p.things.erase(id)
		s.rounds.loose_go(n)
		Sound.play("bonk", -8.0)
		return
	for other: String in ["o_twin0", "o_twin1", "o_twin2"]:
		if other != id and s.town.p.things.has(other):
			s.rounds.loose_go(s.town.p.things[other].node)
			s.town.p.things.erase(other)
	Sound.play("win", -6.0)
	await g.talk([_says("Thank you. I was starting to think it was one of the others."), _says("They all moved up for me. One of them's got my good manners.")])
	await _done()


# ---------------------------------------------------------------- bringing them home

func _asleep() -> void:
	var n := _node()
	if n == null: return
	n.pose = "sleepwalk"
	n.set_meta("always", true)


func _steer(dt: float) -> bool:
	var n := _node()
	if n == null: return false
	var was := n.position
	var there := s.herd(n, _at(), dt, 3.6, 1.7, 2.4, 0.4)
	var went := (n.position - was) * Vector3(1, 0, 1)
	n.speed = lerpf(n.speed, minf(4.0, went.length() / maxf(dt, 0.001)), minf(1.0, dt * 8.0))
	if went.length() > 0.004: n.turn(atan2(went.x, went.z))
	s.town.p.things["@" + who()].at = n.position
	if randf() < dt * 0.16: g.bark(Fresh.of(MUTTER), n)
	return there


func _shrunk() -> void:
	var n := _node()
	if n == null: return
	n.scale = Vector3.ONE * 0.36
	n.set_meta("always", true)
	n.pose = "cheer"


## Who to go to, or where to take them.
func _wait_up() -> Vector3:
	var n := _node()
	if n == null: return _at()
	return n.position * Vector3(1, 0, 1) if not _with or n.position.distance_to(g.you.position) > 5.5 else _at()


func _follow(dt: float) -> bool:
	var n := _node()
	if n == null: return false
	var me := g.you.position * Vector3(1, 0, 1)
	var from := n.position * Vector3(1, 0, 1)
	if not _with:
		if me.distance_to(from) > 2.2: return false
		_with = true
		n.pose = "stand"
		_trail = [me]
		Sound.play("squeak", -8.0, 1.6)
		g.bark("Finally! I've been waving since yesterday!", n, 0.9)
	if _trail.is_empty() or _trail[-1].distance_to(me) > 0.3: _trail.append(me)
	_trail.assign(Regulars.short_cut(_trail, from))
	var going := false
	if from.distance_to(me) > 1.1:
		while _trail.size() > 1 and _trail[0].distance_to(from) < 0.3: _trail.pop_front()
		var d: Vector3 = _trail[0] - from
		if d.length() > 0.05:
			going = true
			var to := from + d.limit_length(dt * (3.9 if from.distance_to(me) < 6.0 else 4.6))
			n.position = Vector3(to.x, s.town.p.floor_at(to), to.z)
			n.turn(atan2(d.x, d.z))
	n.speed = 5.0 if going else 0.0 # very short legs
	s.town.p.things["@" + who()].at = n.position
	if from.distance_to(me) > 7.0 and _t > 6.0:
		_t = 0.0
		g.bark("Wait for me! I'm doing nine steps to your one!", n, 0.9)
	return from.distance_to(_at()) < 2.6


# ---------------------------------------------------------------- notes

## Which three, and in what order: never two that are next to each other.
func _way() -> Array:
	var rng := _rng()
	var out := []
	var from := _at()
	for i in 3:
		var l := range(GONE.size()).filter(func(k: int) -> bool: return not k in out and GONE[k][1].distance_to(from) > 13.0 and GONE[k][1].distance_to(from) < 48.0)
		if l.is_empty(): l = range(GONE.size()).filter(func(k: int) -> bool: return not k in out)
		out.append(l[rng.randi() % l.size()])
		from = GONE[out[-1]][1]
	return out


func _pin(i: int) -> void:
	_t = 0.0
	var at := _clear(GONE[_way()[i]][1])
	var n := s.town.add("d_letter", at.x, at.z, 30, {}, {"id": "o_note%d" % i, "name": "Another note", "free": true, "s": 1.1})
	n.set_meta("always", true)
	s.town.p.things["o_note%d" % i].reach = 1.8


## It's left to you for a bit, and then the arrow gives in.
func _nudge(id: String) -> Variant:
	return s.town.p.things[id].at + Vector3(0, 2.3 if id.begins_with("@") else 1.2, 0) if _t > 14.0 and s.town.p.things.has(id) else null


func _read(id: String, i: int) -> void:
	Sound.play("paper", -6.0)
	await g.talk(["\"%s\"" % GONE[_way()[i + 1]][0]])
	s.town.p.remove(id)


func _caught(_id: String) -> void:
	await g.talk([_says(FOUND[_rng(2).randi() % FOUND.size()]), _says("I'll see you back there. I know a short cut. It's lying down.")])
	await _done()


# ---------------------------------------------------------------- up by the gutter

func _tied_on() -> int: return range(3).filter(func(i: int) -> bool: return G.did("o_0:o_heavy%d" % i) or i in _just).size()


func _aloft() -> void:
	var n := _node()
	if n == null: return
	n.position.y = 1.3 * (3 - _tied_on())
	n.pose = "float"
	n.set_meta("always", true)
	n.set_meta("below", n.position * Vector3(1, 0, 1)) # they're talked to from underneath
	var rng := _rng()
	var l := HEAVY.duplicate()
	var taken := [_at(), n.position * Vector3(1, 0, 1)]
	for i in 3:
		if G.did("o_0:o_heavy%d" % i): # it's on there already
			l.pop_at(rng.randi() % l.size())
			continue
		var at := Vector3.ZERO
		for turn in 200:
			at = _at() + _out() * rng.randf_range(2.0, 14.0) + _along() * rng.randf_range(-15.0, 15.0)
			at = s.town.p.nearest_free(at)
			if s.town.p.behind(at) != "": continue
			if taken.all(func(v: Vector3) -> bool: return v.distance_to(at) > 4.0) and s.town.p.trek(_at(), at) < 24.0 and not s.town.p.hits(at, 0.7) and s.town.p.room_of(at) < 0: break
		taken.append(at)
		var q: Array = l.pop_at(rng.randi() % l.size())
		var it := s.town.add(q[0], at.x, at.z, 30, {}, {"id": "o_heavy%d" % i, "name": q[1], "free": true})
		it.set_meta("always", true)
		it.set_meta("said", q[2])
		s.town.p.things["o_heavy%d" % i].reach = 1.7
	g.bark("I only had the one bubble bath.", n)


func _tied(id: String) -> void:
	var said: String = s.town.p.things[id].node.get_meta("said")
	Sound.play("lock", -4.0)
	await g.talk([said])
	s.town.p.remove(id)
	_just.append(int(id.right(1)))
	var left := 3 - _tied_on()
	if left > 0:
		Sound.play("creak", -10.0, 1.3)
		g.bark(["", "I can see my feet! ...I can see your feet!", "Lower! I was just getting used to the view!"][left], _node())


func _landed(_id: String) -> void:
	if _cord and is_instance_valid(_cord): _cord.visible = false
	await g.talk([_says("That's better. There's a ball up there on the roof. And a shoe. And a man called Keith. He says he's fine."), _says("I'll keep the weights on till I'm under the covers.")])
	await _done()


## The cord of a robe, and it's a long one.
func _string(n: Person) -> void:
	if _cord == null or not is_instance_valid(_cord):
		_cord = MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.025
		m.bottom_radius = 0.025
		m.height = 1.0
		_cord.mesh = m
		var c := StandardMaterial3D.new()
		c.albedo_color = Color("f0d8a0")
		c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_cord.material_override = c
		s.town.p.add_child(_cord)
		_nodes.append(_cord)
	var top := Vector3(n.position.x, n.position.y + 0.9, n.position.z)
	var end := Vector3(n.position.x, 0.12, n.position.z)
	var d := g.you.position - end
	if d.length() < 6.0: end += Vector3(0.707, 0, -0.707) * clampf(1.0 - absf(d.x - d.z) * 0.707, 0.0, 1.0) * (1.1 if d.x < d.z else -1.1) # it swings out of your way, so it isn't drawn down the front of you
	var way := top - end
	_cord.transform = Transform3D(Basis(Quaternion(Vector3.UP, way.normalized())).scaled_local(Vector3(1, maxf(0.1, way.length()), 1)), (top + end) * 0.5)
