class_name ChapterSea
extends Chapter
## One: Low Season. The sea's booked in. It's been going in and out since there was an out.

const BATH := Vector3(50, 0, 30)
const HAUL := [Vector2(15, 22), Vector2(26, 38), Vector2(43, 40), Vector2(54, 16)]
const WALK := [Vector3(54.5, 0, 20.4), Vector3(87.4, 0, 33.0), Vector3(33.6, 0, 29.6)]
const TIDE_AT := Vector3(16.6, 0, 16.8)
var _t := 0.0
var _water: Node3D
var _way := 0
var _trail: Array = []


func _init() -> void:
	key = "sea"
	guest = "The Sea"
	own = "The Sea"
	room = 4
	called = "Low Season"
	number = "The Night Off: One"
	picture = "title-drift"
	note = "\"Somebody's checked in. You'd best bring towels. All the towels. M.\""
	cast = ["The Sea", "The Tide"]
	asks = [["Maureen", "It's got about, you know. Late checkout. There's a motel where you can stop for a bit, and nobody minds."], ["Maureen", "I thought we'd get salesmen."], ["You", "Who've we got?"],
		"She turns the register around. The name's in blue, and it's still wet, and it's running down the page. Then it runs back up.", ["Maureen", "It's out by the pool. It's being very good about it. But the carpet's floating."]]
	so_far = "The Night Off, one: gave the sea a night in, and walked its tide."
	paper = ["THE YAWNER. This page is slightly damp.", "SEA CHECKS IN. \"One night, one suitcase, no view required.\"", "COASTS OF THE WORLD: \"It just went. It left a note.\"", "Weather: salt."]
	since = {"Leon": "It did a width with me. The whole of it. I've swum in it all my life, and I never knew that it couldn't dive.", "Doris": "I've had salt out of forty towels. I kept a bit. It's in a jar. It goes up and down.",
		"Walt": "There's a line on the wall, about so high. I was going to paint over it. I've put the date.", "Bev": "It left a tip under the saucer, hon. It's a pearl. I've put it in the drawer with the spoons, so it's not lonely.",
		"Kit": "All my postcards of the seaside have got it lying down now. They're selling better.", "Pim": "I asked it how deep it is. It said, \"I don't like to go on about it.\" That's a quote.",
		"Mavis": "I put a shell to my ear, dear, and it was snoring.", "Gil": "WORLD'S LARGEST GUEST. I had to take the sign down. There's somebody already got that one.", "Otis": "I said good night to the sea, and it said good night to me. I've been thinking about it all week."}


func dream_name() -> String: return "High Water"


# ---------------------------------------------------------------- the day

func day() -> Array:
	return [
		{"id": "meet", "goal": "Meet the new guest", "sub": "By the pool. It's hard to miss.", "at": "@The Sea", "hour": 9.5, "do": _meet},
		{"id": "ask", "goal": "Find somebody to do the tide", "sub": "It's only for the one night.", "at": ["@Leon", "@Walt", "@Doris"], "hour": 10.0, "do": _ask},
		{"id": "tell", "goal": "Tell The Sea it's all arranged", "at": "@The Sea", "do": _tell_it},
		{"id": "go", "goal": "See to Room 4", "sub": "There's water coming out from under it. Then there isn't.", "at": "door4", "verb": "Go in", "cart": true, "do": enter}]


func evening() -> Array:
	return [
		{"id": "lead", "goal": "Collect the Tide", "sub": "It's outside Room 4. It's been sitting very nicely.", "at": "@The Tide", "verb": "Take its leash", "hour": 20.5, "do": _lead},
		{"id": "walk", "goal": "Walk the Tide", "sub": "In to the lobby, out to the edge, and in again.", "start": _off, "live": _walking, "hour": 20.5, "do": _walked,
			"bot": func() -> Vector3: return WALK[mini(_way, 2)] if _tide() == null or _flat(_tide().position).distance_to(_flat(g.you.position)) < 9.0 else g.you.position, "arrow": func() -> Vector3: return WALK[mini(_way, 2)] + Vector3(0, 2.2, 0)},
		{"id": "pool", "goal": "Put the Tide to bed", "sub": "Leon's left the shallow end turned down.", "live": _walking, "at": "pool", "verb": "In you go", "do": _pool},
		{"id": "night", "goal": "Go to bed", "at": "yourbed", "verb": "Go to sleep", "do": sleep},
		{"id": "bye", "goal": "See The Sea off", "at": "@The Sea", "cart": true, "do": _bye}]


func guests(step: String) -> Dictionary:
	match step:
		"meet", "ask", "tell": return {"The Sea": [35.6, 24.6, 30, 1.2]}
		"lead": return {"Vera": [21.4, 20.6, 220], "The Tide": [TIDE_AT.x, TIDE_AT.z, 60, 1.0]}
		"walk": return {"Vera": [21.4, 20.6, 220], "Flo": [57.6, 21.4, 200], "Walt": [51.8, 21.2, 160], "Lou": [90.4, 31.0, 250], "Kit": [84.8, 37.8, 300], "Leon": [30.6, 30.0, 45], "Doris": [68.6, 38.0, 0]}
		"pool": return {"Leon": [30.6, 30.0, 45]}
		"bye": return {"The Sea": [54.0, 21.4, 30, 1.2]}
	return {}


func dress(step: String) -> void:
	match step:
		"meet", "ask", "tell":
			for i in 3: put("m_puddle", 34.4 + i * 1.5, 26.6 + (i % 2) * 0.7, i * 50, {}, {"s": 0.32}).position.y = 0.02
			put("suitcase", 36.4, 28.0, 30, {}, {})
		"go", "lead": put("m_puddle", 14.2, 14.6, 0, {}, {"s": 0.4}).position.y = 0.02
		"walk", "pool":
			var n := put("x_tide", TIDE_AT.x, TIDE_AT.z, 60, {}, {"id": "tide", "name": "The Tide", "look": "It pulls."})
			n.set_meta("always", true)
			if step == "walk": _way = 0
			else: n.position = s.town.p.nearest_free(g.you.position + Vector3(1.6, 0, -0.6)) if g.you else TIDE_AT
			_trail = []
		"night": s.nights.rabbit()
		"bye": put("suitcase", 55.6, 21.4, 30, {}, {})


func says(step: String, who: String) -> Variant:
	if who == "The Sea": return "I keep thinking I've left something on. It's Portugal."
	if who == "The Tide": return ["It looks at the edge of town. It looks at you. It looks at the edge of town."]
	if step in ["meet", "ask", "tell", "go"]: return {"Aldo": "It said good morning to me. I'm wading.", "Maureen": "It asked if there was a charge for the extra bed. I said, love, which extra bed?", "Flo": "I've walked to it. Six times. It's never once walked to me.", "Burt": "I complained that the pool was cold. It got in, and put it right. I have nothing left.", "June": "Fluent. Slightly repetitive.",
		"Mavis": "Somebody's got the faucet on, dear.", "Bev": "It had the chowder, hon. I didn't know where to look.", "Pim": "The sea is here. It's got a suitcase. I've run out of capitals."}.get(who)
	if step in ["lead", "walk", "pool"]: return {"Flo": "Heel! Oh, it's no good. It's never heard of heels.", "Lou": "Leash law stops at the high-water mark. Go on through.", "Kit": "It went past the window, and all the shells on the shelf stood up.", "Doris": "I've put newspaper down. As far as the bus stop.", "Bev": "It came in, had a look around, and went out again. I've got customers like that.", "Otis": "In, out. In, out. It's like working the desk."}.get(who)
	return null


func _meet(_id: String) -> void:
	await g.talk(["It's standing by the pool, trying to take up less room than it does. The pool's gone very quiet, like somebody whose boss has come in.", ["The Sea", "Hello. I've got a reservation. I've got it in writing. It's in a bottle, and I can't find the bottle."], ["You", "That's all right. Have you come far?"],
		["The Sea", "In, mostly. And then out."], ["The Sea", "I've never stopped anywhere. I get up to the front step, and I have a look, and it all looks so nice. And then I'm wanted back."], ["You", "What happens if you don't go back?"], ["The Sea", "I don't know. It's never come up."]])
	var i := await g.ask("The Sea", "Do you think they'd manage? The beaches? If it was only the one night?", ["\"They'll be glad of the rest.\"", "\"We'll find somebody to do it for you.\"", "\"What does it involve, exactly?\""])
	await g.talk([["The Sea", ["Oh. I hadn't thought of that. I've been at them since they were rocks.", "Would you? You'd need boots.", "Well. You go in. And then you go out. It's not hard. It's just that there's such a lot of it."][i]], ["The Sea", "Somebody would have to walk it. The tide. It gets fidgety if it isn't walked."]])


func _ask(id: String) -> void:
	var last := last_of("ask")
	await g.talk({"@Leon": [["Leon", "Do the tide? In and out? That's laps! I've been in training for that!"], ["Leon", "I'll take the shallow end. I'll leave the light on in it."]],
		"@Walt": [["Walt", "Is there a manual?"], ["You", "I think it's just the moon."], ["Walt", "No manual. Right. I'll bring a mop, and I'll keep an open mind."]],
		"@Doris": [["Doris", "It'll come in wet, I suppose."], ["You", "I should think so."], ["Doris", "They all say that they'll wipe their feet. I'll get the big towels down. The ones that we did for the whale."]]}[id])
	if last: await g.talk(["That's one for the deep end, one for the floors and one for afterward. There ought to be somebody to hold the leash.", "They're all looking at you."])


func _tell_it(_id: String) -> void:
	await g.talk([["You", "It's all arranged. We'll walk it, and mop up after it, and put it to bed. You don't have to do a thing."], ["The Sea", "Not anything?"], ["You", "Not till eleven."], "It puts its case down. It's been holding it this whole time. There's a noise like a harbor letting go.", ["The Sea", "Would you look in on me, though? I've never done lying down. I'm not sure which way up it goes."]])


# ---------------------------------------------------------------- the dream

func visit() -> Array:
	return [
		{"id": "hello", "goal": "Find The Sea", "sub": "It's in here. It's nearly all of it in here.", "at": "@The Sea", "do": _hello},
		{"id": "haul", "goal": "Empty its pockets", "sub": "You can't sleep on an anchor.", "at": ["haul0", "haul1", "haul2", "haul3"], "verb": "Pick it up", "do": _haul},
		{"id": "whale", "goal": "Get the whale into the bath", "sub": "Push from behind. She's been told that it's bedtime.", "live": func(dt: float) -> bool: return herd(node("whale"), BATH, dt, 5.0, 1.6, 5.4, 1.8), "bot": func() -> Vector3: return behind(node("whale"), BATH, 2.6), "arrow": func() -> Vector3: return BATH + Vector3(0, 4.0, 0), "do": _bathed},
		{"id": "drapes", "goal": "Close the curtains", "sub": "There's somebody looking in.", "at": ["drape0", "drape1"], "verb": "Pull it across", "do": _drape},
		{"id": "hush", "goal": "Get The Sea to lie still", "at": "@The Sea", "do": _hush}]


func build() -> void:
	dreamland(64, 54, "8a3a40", 4, "7aa0b8", 0.5, {"bg": Color("0c1c30"), "sun": Color("ffd8a0"), "se": 0.65, "rot": Vector3(-46, 40, 0), "sat": 1.14}, "sea", 17.0)
	p.spots = {"in": Vector3(34, 0, 46)}
	p.ground(4, 40, 56, 2, Color("d8a858"), 4)
	add("x_window", 26, 3.0)
	for i in 2:
		add("x_curtain", 16.0 if i == 0 else 36.0, 4.2, 0, {"n": i}, {"id": "drape%d" % i, "name": "The curtains", "free": true, "look": "You could make a circus out of them."})
		p.things["drape%d" % i].at = Vector3(17.0 if i == 0 else 35.0, 0, 6.4)
		p.things["drape%d" % i].reach = 2.6
	var m := add("d_bigmoon", 26, 1.4, 0, {}, {"y": 7.0, "s": 0.62, "id": "peep", "name": "The Moon"})
	m.position.y = 7.0
	p.things["peep"].use = false
	add("d_giantlamp", 7.0, 9.0, 0, {}, {"s": 0.8}); p.block(Vector3(7, 0, 9), Vector3(4, 1, 4), 0, add("rug", 7, 9))
	add("d_giantslipper", 13.0, 47.0, 30, {}, {"solid": true}); add("d_giantslipper", 18.6, 48.6, 12, {}, {"solid": true})
	add("d_giantclock", 58.0, 8.0, -30, {}, {"solid": true, "s": 0.9})
	add("tub", BATH.x + 1.4, BATH.z - 0.4, 90, {}, {"s": 4.0, "solid": true, "id": "bath", "name": "The bath", "look": "It's run. It's warm. There's a duck in it, as big as a car, minding its own business."})
	for i in 5: add("d_paperboat", [10.0, 20.0, 32.0, 42.0, 57.0][i], [17.0, 13.0, 11.0, 13.6, 24.0][i], i * 70, {"c": "ffb04a"}, {"s": 1.4})
	for i in 7: add("d_card", 6.0 + i * 8.6, 9.0 + (i * 5) % 9, 30, {"c": ["8ad0e0", "ffb04a", "f0a0b0"][i % 3], "y": 4.6 + i % 3, "s": 1.1, "g": 0.35}, {})
	for i in 4: add("x_haul", HAUL[i].x, HAUL[i].y, i * 70, {"n": i}, {"id": "haul%d" % i, "name": ["A bottle", "An anchor", "A starfish", "A boot, taken"][i], "s": 1.7})
	var w := add("d_whale", 14.0, 31.0, 20, {}, {"id": "whale", "name": "A whale", "look": "She's got a toothbrush. She's pretending that she can't find it."})
	w.position.y = 1.3
	w.set_meta("high", 1.3)
	p.things["whale"].reach = 3.4
	me("The Sea", 34.0, 25.0, 30, 1.7, {})
	bed(40.0, 21.0, 0, "3a8ca8")
	_water = add("d_sea", 32, 24, 180, {"w": 34.0, "d": 34.0}, {})
	_water.position.y = 0.1
	add("bulb", 34, 30, 0, {"lc": "ffd8a0", "e": 2.2, "r": 16.0}, {"y": 5.0, "free": true})
	lines = {"@The Sea": [[["The Sea", "Is it always this flat, being indoors?"]]], "@The Tide": ["It's having a lovely time with the rug."], "bed": ["It's a bed. It's got a high-water mark."]}
	fixes = {"@The Sea": {"iron": [["The Sea", "That's how you get a millpond. No, thank you. I went out with one."]], "vacuum": ["You get about nine gallons. The cart's stopped squeaking. It's sloshing."], "spray": [["The Sea", "That's very kind. I've got some."]]},
		"whale": {"duster": ["She likes that. She's lost her place now. She'll have to start being chased again from the beginning."], "spray": ["She turns around, so you can do her back."]}}


func put_right(id: String) -> void:
	if id.begins_with("haul:"): gone(id.get_slice(":", 1))
	if id.begins_with("drapes:"): slide(node(id.get_slice(":", 1)), Vector3(23.4 if id.ends_with("0") else 28.6, 0, 4.2), 1.6)
	match id:
		"whale":
			var n := node("whale")
			if n: slide(n, Vector3(BATH.x + 1.2, 2.4, BATH.z - 0.4), 0.9)
		"drapes": if node("peep"): node("peep").visible = false
		"hush": me("The Sea", 36.0, 23.0, 30, 1.7, {"n": 1})


func tick(dt: float) -> void:
	var still := s.past("x_sea_hush") if s.index.has("x_sea_hush") else false
	_t += dt * (0.35 if still else 1.0)
	if is_instance_valid(_water): _water.position.z = 24.0 + sin(_t * 0.7) * (2.0 if still else 7.0)
	var n := node("@The Sea")
	if n and g.busy == 0:
		n.scale = Vector3.ONE * 1.7 * Vector3(1.0 - sin(_t * 1.4) * 0.04, 1.0 + sin(_t * 1.4) * 0.05, 1.0)
		if not still: n.position.z = 25.0 + sin(_t * 0.7) * 0.7


func _hello(_id: String) -> void:
	g.cam(Vector3(30, 3, 16), 30.0)
	await g.talk(["It's Room 4, only it's the size that a room is if you're the sea. The carpet's a long way off, and there's a tide on it."])
	g.cam_back()
	await g.talk([["The Sea", "I'm doing it. I'm lying down. Is this it?"], ["You", "You're going in and out."], ["The Sea", "Am I? ...I am. I'm sorry. It's habit."], ["The Sea", "It's no good. I lie on my side, and something digs in. I turn over, and something sings."], ["You", "What've you got in your pockets?"], ["The Sea", "Oh, just what people have dropped."]])


func _haul(id: String) -> void:
	var last := last_of("haul")
	Sound.play("pop")
	put_right("haul:" + id)
	await g.talk({"haul0": ["A bottle, with a letter in it. \"To whoever finds this: hello.\" That's all it says.", ["The Sea", "I've had that ninety years. I didn't like to write back. My hands are always wet."]],
		"haul1": ["An anchor. There's a ship's worth of rope, and then no ship.", ["The Sea", "They dropped it, and they went off without it. I ran after them. I always do. They think it's weather."]],
		"haul2": ["A star. It's got five arms, and it's holding on to you with all of them.", ["The Sea", "That isn't mine. She only comes for the company."]],
		"haul3": ["A boot. There's a crab in it. He's got a tiny lamp, and he's reading.", ["The Sea", "Mind the door on your way out, Gerald."]]}[id])
	if last: await g.talk(["You line them all up along the baseboard, where they'll be easy to find in the morning.", ["The Sea", "That's a lot better. There's only the whale."]])


func _bathed(_id: String) -> void:
	Sound.play("splash")
	put_right("whale")
	g.cam(node("bath"), 15.0)
	await g.talk(["She goes in backwards. It's a very large bath. It's a very exact fit.", "A good deal of it comes out over the sides, and joins in with everything else.", ["The Sea", "She'll be ages. She does the voices for all the ducks."]])
	g.cam_back()


func _drape(id: String) -> void:
	var last := last_of("drapes")
	Sound.play("rustle", -2.0, 0.6)
	put_right("drapes:" + id)
	if not last:
		await g.talk(["You walk it across, with your whole weight. It's like pulling a hill by its hem.", ["The Full Moon", "Oh! Don't mind me. I was only..."], ["The Sea", "Is that you? Are you pulling again?"], ["The Full Moon", "I'm not doing it on purpose. I just come up, and you come with me."]])
		return
	g.cam(Vector3(26, 5, 4), 20.0)
	await g.talk([["You", "It's having a night off. Could you not look at it, just for tonight?"], ["The Full Moon", "Not look? At all?"], ["The Full Moon", "...What's it like? A night off?"], ["You", "I'll let you know."], "The curtains meet in the middle. There's a line of silver down the join. Then it moves away, very tactfully, and it's just curtains."])
	put_right("drapes")
	g.cam_back()


func _hush(_id: String) -> void:
	await g.talk([["The Sea", "It's gone slack. There's nobody pulling. Oh, I don't like it. What do I do with my edges?"], ["You", "Breathe in. And then out. And a bit slower every time."], ["The Sea", "That's the job, though."], ["You", "It's the same as the job. You just don't go anywhere."]])
	await g.play(Lull.new({"head": "In, and out", "n": 7, "said": ["There. That's one.", "And out. You're doing well.", "Somebody's stopped rocking a boat.", "A harbor's gone quiet.", "There isn't a ripple on the rug.", "It's got one eye open.", "Flat calm."]}))
	put_right("hush")
	await g.talk([["The Sea", "..."], ["The Sea", "Is it still there? The beach?"], ["You", "It's still there."], ["The Sea", "It didn't follow me?"], ["You", "It's waiting for you. It's had a sit down."], ["The Sea", "I always thought that if I stopped, I'd be a lake."]])


# ---------------------------------------------------------------- the evening

func _flat(at_: Vector3) -> Vector3: return at_ * Vector3(1, 0, 1)
func _tide() -> Node3D: return s.town.p.things["tide"].node if s.town.p and s.town.p.things.has("tide") else null


func _lead(_id: String) -> void:
	await g.talk(["The Sea's asleep. You can tell, because it's stopped at the doorstep.", "What it does all day is sitting outside on the mat. It's got a collar. It's about as big as a dog, and it's looking at you, and then at the road, and then at you.", ["You", "Come on, then. In, and then out."], "It's off before you've got the leash around your hand."])


func _off() -> void:
	var n := _tide()
	if n and _way == 0 and n.position.distance_to(g.you.position) > 12.0: n.position = s.town.p.nearest_free(g.you.position + Vector3(1.6, 0, 1.0))


func _walking(dt: float) -> bool:
	var n := _tide()
	if n == null: return false
	_t += dt
	var me_ := _flat(g.you.position)
	if _trail.is_empty() or me_.distance_to(_trail[-1]) > 0.6: _trail.append(me_)
	var at_ := _flat(n.position)
	var far := at_.distance_to(me_)
	var pace := 0.0
	if far > 1.9 and not _trail.is_empty():
		pace = (6.2 if far < 12.0 else 3.4) * (1.0 if g.robot == null else 3.0)
		var to: Vector3 = _trail[0]
		at_ = at_.move_toward(to, pace * dt)
		if at_.distance_to(to) < 0.3: _trail.pop_front()
		n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x - at_.x, to.z - at_.z), dt * 6.0)
		if randf() < dt * 0.9: Sound.play("splash", -20.0, 1.5)
	elif far < 1.2 and _trail.size() > 2: _trail = _trail.slice(-2)
	n.position = Vector3(at_.x, absf(sin(_t * 7.0)) * (0.16 if pace > 0.0 else 0.03), at_.z)
	s.town.p.things["tide"].at = at_
	if randf() < dt * 0.04: g.bark(Fresh.of(["It's stopped to smooth out some gravel.", "It's brought you a stick. It's driftwood.", "It's been in a flowerbed. The flowerbed's a rock pool now."]), n)
	if _way >= WALK.size(): return false # it's only coming with you
	if me_.distance_to(WALK[_way]) < 3.0 and at_.distance_to(WALK[_way]) < 6.0:
		_way += 1
		Sound.play("good", -6.0)
		if _way == 1: g.bark("In. It goes right up to the lobby step, and has a look, and leaves a shell.", n)
		if _way == 2: g.bark("Out. It leans over the edge. A mile down, something goes \"ssshh\".", n)
	return _way >= WALK.size()


func _walked(_id: String) -> void:
	await g.talk(["In as far as the lobby. Out as far as there's any out. And in.", "They're all on their doorsteps. Doris has got a towel over each arm. Somebody's put a deckchair out, and it's floating, and it looks delighted.", ["Leon", "That's twice a day it does that? Every day?"], ["You", "Every day."], ["Leon", "And I got a certificate for forty laps."]])


func _pool(_id: String) -> void:
	var n := _tide()
	g.cam(Vector3(28.6, 0, 25.2), 13.0)
	if n: # around, and around, and around
		s.town.p.things["tide"].at = Vector3(-90, 0, -90)
		var from := n.position
		var around := func(k: float) -> void:
			var a := k * TAU * 3.0
			var to := Vector3(27.6 + sin(a) * 1.3 * (1.0 - k * 0.7), 0.05 + absf(sin(k * 40.0)) * 0.1, 22.9 + cos(a) * 0.9 * (1.0 - k * 0.7))
			n.position = from.lerp(to, minf(1.0, k * 6.0))
			n.rotation.y = a + PI / 2.0
		var t := n.create_tween()
		t.tween_method(around, 0.0, 1.0, 3.6 if g.robot == null else 0.1)
	Sound.play("splash", -4.0, 0.9)
	await g.talk(["It goes around three times, to flatten it, and it lies down in the shallow end with its nose on the steps.", "The pool goes up a bit. The pool goes down a bit. It always did that, but it's got company now.", ["Leon", "I'll sit with it. Go on. You've been in and out all day."]])


func found() -> Array: return ["Somebody's made your bed. It wasn't you. You haven't been in here since this morning.", "There's a towel on it, folded into a rabbit.", "It's a good one. It's got the ears.", "Nobody's about."]


## The Tide, around the end of the building and up against its legs.
func _home() -> void:
	var n := put("x_tide", 68.4, 20.4, 270, {}, {})
	n.set_meta("always", true)
	n.create_tween().tween_property(n, "position", Vector3(55.0, 0, 22.4), 1.8 if g.robot == null else 0.1).set_trans(Tween.TRANS_SINE)
	Sound.play("splash", -12.0, 1.3)


func _bye(_id: String) -> void:
	await g.talk([["The Sea", "I did nothing. I did it all night. I lay there, and it all went by without me."], ["You", "How was it?"], ["The Sea", "I dreamed that I was a puddle, and somebody jumped in me. On purpose. With both feet."], ["You", "Your tide's been out. It's had a run."], _home, "It comes around the end of the building with its leash in its mouth. There's a good deal of licking.",
		["The Sea", "Did they manage? The beaches?"], ["You", "They slept in."], ["The Sea", "I'm glad. I'll be gentle. I'll just do up to their ankles, to start with."]])
	g.give("globe_sea")
	g.tip(11.11)
	await g.talk([["The Sea", "There's somebody that you ought to have in here. Up all night, every night, and everybody looking. I'd write it down for them, but it'd only run."], ["The Sea", "I'll tell them. I see them most evenings."], "It picks up its case. It gets as far as the road, and it comes back a bit, and it goes a bit further than that. It takes it about an hour to leave."])
	await s.nights.finish()
