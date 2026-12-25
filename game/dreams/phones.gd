class_name Phones
extends Dream
## Room 3. It's for Theo. It's all for Theo. He knows. He's just going to let it ring.

var _t := 0.0
var _ring := 0.0
var _dark := 0.0
const BIG := Vector2(17, 15)
const RED := Vector2(10, 46)


func _init() -> void:
	key = "phones"
	room = 3
	guest = "Theo"
	called = "Missed Calls"


func steps() -> Array:
	return [
		{"id": "theo", "goal": "Find the guest in Room 3", "sub": "He's under something.", "at": "@Theo", "do": _theo},
		{"id": "answer", "goal": "Answer some phones", "sub": "Somebody's got to.", "at": ["ph0", "ph1", "ph2"], "verb": "Pick up", "do": _answer},
		{"id": "board", "goal": "Help The Operator", "sub": "It's got eight arms, and they're all full.", "at": "@The Operator", "do": _board},
		{"id": "red", "goal": "Answer the other phone", "sub": "It isn't on the switchboard. Follow the ringing.", "at": "red", "verb": "Pick up", "start": _hush, "do": _red},
		{"id": "storm", "goal": "Clear the line", "sub": "There's weather on it. It's blowing about.", "at": ["storm0", "storm1", "storm2"], "tool": "vacuum", "do": _storm, "no": {"duster": "It's a thunderstorm. It isn't dusty.", "iron": "You've ironed out the thunder. The lightning's still creased.", "spray": "You've made it rain up."}},
		{"id": "fetch", "goal": "Tell Theo there's one he should take", "sub": "He's still under the table. He's got quite settled.", "at": "@Theo", "do": _fetch},
		{"id": "call", "goal": "Go with him to the big phone", "sub": "He'd like somebody next to him. You don't have to say anything.", "at": "big", "verb": "Pick up", "do": _call},
		{"id": "bed", "goal": "Make the bed", "sub": "In front of the big phone, where it's flat.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(76, 60, "3a6a68", 6, "7a7ac8", 0.66, {"bg": Color("0c0a26"), "sun": Color("8a90ff"), "se": 0.4, "sat": 1.15}, "phones", 18.0)
	p.trees = [["d_phonetree", {"n": 1, "dark": true, "bare": 1}], ["mushroom", {}], ["mushroom", {}]]
	p.spots = {"in": Vector3(66, 0, 51)}
	var clear := [Vector2(66, 51), Vector2(58, 44), Vector2(41, 33), BIG, Vector2(44, 50), Vector2(62, 26), Vector2(28, 44), RED, Vector2(30, 24), Vector2(24, 29), Vector2(34, 17)]
	for i in 58:
		var at_ := Vector2(3.0 + fmod(i * 23.7, 70.0), 3.0 + fmod(i * 13.9, 54.0))
		if clear.any(func(q: Vector2) -> bool: return q.distance_to(at_) < (9.5 if q == BIG else 4.6) or (absf((at_.x - q.x) - (at_.y - q.y)) < (8.0 if q == RED else 5.0) and at_.x > q.x and at_.x < q.x + (22.0 if q == BIG else 13.0))): continue
		add("d_phonetree", at_.x, at_.y, i * 60, {"n": i % 8, "dark": i % 3 > 0}, {"s": 1.0 + (i % 4) * 0.35, "solid": true})
	for i in 70:
		var at_ := Vector2(2.0 + fmod(i * 17.9, 72.0), 2.0 + fmod(i * 7.3, 56.0))
		if at_.distance_to(RED) < 2.4 or absf((at_.x - RED.x) - (at_.y - RED.y)) < 4.0 and at_.x > RED.x and at_.x < RED.x + 9.0: continue # or there'd be one in front of it
		if at_.distance_to(BIG) > 8.5 and at_.distance_to(Vector2(67, 52)) > 3.4 and at_.distance_to(Vector2(59, 45)) > 2.4: add("mushroom", at_.x, at_.y, i * 40, {}, {"s": 0.6 + (i % 3) * 0.5, "solid": i % 3 > 0})
	_big(false)
	who("Theo", 58.4, 44.4, 45, "ground")
	add("table", 58.4, 43.8, 0, {}, {"s": 1.4}); add("d_lampwave", 60.2, 43.4, 0, {"c": "ffd8a0"}, {"solid": true})
	for q: Array in [[0, 44, 50, "ff7ab0"], [1, 62, 26, "8affd0"], [2, 28, 44, "ffd070"]]:
		add("d_deskphone", q[1], q[2], 40, {"c": q[3]}, {"id": "ph%d" % q[0], "name": "A ringing phone", "s": 2.2}); p.things["ph%d" % q[0]].reach = 2.6
		add("d_ringing", q[1], q[2], 0, {"c": q[3]}, {"id": "r%d" % q[0], "name": "", "s": 1.8})
	being("The Operator", 41, 33, 45, 1.5)
	p.things["@The Operator"].reach = 2.8
	add("d_deskphone", RED.x, RED.y, 60, {"c": "a01a2a"}, {"id": "red", "name": "A red phone", "s": 1.6}); p.things["red"].reach = 2.4
	for i in 3: add("d_storm", [30, 24, 34][i], [24, 29, 17][i], i * 60, {"n": i}, {"id": "storm%d" % i, "name": "Bad weather", "fix": true, "free": true, "s": 1.7, "look": ["It's a small thunderstorm. It says SORRY I MISSED YOU, in lightning.", "This one's smaller. It says IT'S ONLY ME, and rumbles a bit, to show there's no hard feelings.", "This one's got as far as SORRY I. It's been trying to finish it for weeks."][i]}); p.things["storm%d" % i].reach = 3.2
	bed(BIG.x + 9.0, BIG.y + 9.0, 0, "5a5ab8", true)
	soap("soap_mint", 71.0, 10.4)
	lines = {"@Theo": [[["Theo", "Is it for me? Don't tell me."]]], "@The Operator": [[["The Operator", "Please hold. PLEASE hold. I've only got eight of these."]]], "big": ["It'd need its own room. It isn't ringing. It's holding its breath."],
		"red": ["A red phone, by itself. It isn't plugged into anything. It isn't ringing yet."]}
	fixes = {"@Theo": {"duster": [["Theo", "I'm not here."]]}, "@The Operator": {"spray": [["The Operator", "Ooh, thanks. It gets dry with all the talking."]]}}
	_dark = 0.0


func after(id: String) -> void:
	match id:
		"phones_answer":
			for i in 3: gone("r%d" % i)
		"phones_red":
			_dark = 0.0
			p.glow = 0.66
			if g.place == p: g.stage.relight()
		"phones_fetch":
			p.folk["Theo"].pose = "stand"
			p.folk["Theo"].position = Vector3(BIG.x + 9.4, 0, BIG.y + 4.4)
		"phones_call":
			node("bed").visible = true
			_big(true)
	if id.begins_with("phones_answer:"): gone(id.get_slice(":", 1).replace("ph", "r"))
	if id.begins_with("phones_storm:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	_ring -= dt
	for i in 3:
		var n := node("r%d" % i)
		if n: n.scale = Vector3.ONE * (1.8 + fmod(_t, 1.0) * 0.8)
		if node("ph%d" % i) and n: node("ph%d" % i).rotation.z = sin(_t * 50.0) * 0.06 * (1.0 if fmod(_t, 3.0) < 1.6 else 0.0)
	if _ring < 0.0 and node("r0") == null and node("r1") == null and node("r2") == null: _ring = 99.0
	elif _ring < 0.0 and g.busy == 0:
		_ring = 3.0
		Sound.play("ring", -20.0, randf_range(0.9, 1.2))


	if s.now.get("id", "") == "phones_red" and g.busy == 0: _follow(dt)
	if G.step_id == "phones_storm": _blow(dt)


var _lost := 0.0 # how long you've been listening for it
var _next := 0.0
var _warm := -1


## There's one phone ringing, in the dark. It's louder the nearer you are, and quicker, and you can feel it in your hands.
func _follow(dt: float) -> void:
	_lost += dt
	var far := (at("red") - you()).length()
	s.now = s.now.duplicate()
	s.now["hide"] = _lost < 30.0 and g.robot == null # and after that it shows you
	_next -= dt
	var near_ := clampf(1.0 - far / 60.0, 0.0, 1.0)
	node("red").rotation.z = sin(_t * 50.0) * 0.1 * near_ if fmod(_t, 1.2) < 0.7 else 0.0
	if _next <= 0.0:
		_next = lerpf(2.8, 0.75, near_ * near_)
		Sound.play("ring", lerpf(-22.0, -3.0, near_), 0.5)
		if Controls.pad and Settings.rumble: for j in Input.get_connected_joypads(): Input.start_joy_vibration(j, near_ * near_ * 0.5, near_ * 0.6, 0.25)
	var warm := 0 if far > 40.0 else 1 if far > 24.0 else 2 if far > 11.0 else 3
	if warm != _warm:
		g.ui.goal("Answer the other phone", ["It's a long way off. Listen.", "That's louder. You're going the right way.", "It's close. The mushrooms are humming.", "It's right here."][warm] if warm > _warm or _warm < 0 else "It's getting fainter. Not that way.")
		_warm = warm


var _homes: Array = []
var _puff := 0.0 # how long they've been at it


## The weather doesn't care to be cleared. It blows off when you come near, not very far, and it gets out of breath.
func _blow(dt: float) -> void:
	if _homes.is_empty(): _homes = [at("storm0"), at("storm1"), at("storm2")]
	if g.busy > 0 or g.robot: return
	var close := false
	for i in 3:
		var id := "storm%d" % i
		if not p.things.has(id): continue
		var n := node(id)
		var from := (n.position - you()) * Vector3(1, 0, 1)
		var home: Vector3 = _homes[i]
		var way := (home + Vector3(cos(_t * 0.5 + i * 2.0), 0, sin(_t * 0.7 + i)) * 2.0 - n.position) * Vector3(1, 0, 1) * 0.5
		if from.length() < 6.5:
			close = true
			way = from.normalized() * lerpf(6.4, 0.6, clampf(_puff / 7.0, 0.0, 1.0)) + from.normalized().cross(Vector3.UP) * 1.6
			if (n.position - home).length() > 8.0: way = way.slide((n.position - home).normalized()) # it's on a line, after all
		var to := n.position + way * dt
		if to.x > 3.0 and to.z > 3.0 and to.x < p.w - 3.0 and to.z < p.d - 3.0: n.position = Vector3(to.x, n.position.y, to.z)
		n.rotation.z = sin(_t * 4.0 + i) * 0.08
		p.things[id].at = n.position
	_puff = _puff + dt if close else maxf(0.0, _puff - dt * 0.3)


func _theo(_id: String) -> void:
	await g.talk(["There's a man in a good suit underneath a table, in a forest of telephones. Every one of them is ringing."])
	await g.talk([["Theo", "If it's for me, I'm out."], ["You", "It's all for you, I think."], ["Theo", "I know. Two hundred and fourteen. I counted them once and I've been under here since."], ["You", "Who are they?"], ["Theo", "Well, you don't answer one. You're busy. Then it's been a week, so you'd have to say sorry. Then it's been a year, and you'd need a REASON."],
		["Theo", "It's been six years. I'd need a brass band."], ["You", "I could take a few."], ["Theo", "Would you? Say I've got something. Say I've got both kinds of flu."]])


func _answer(id: String) -> void:
	Sound.play("clunk")
	await g.talk({"ph0": [["The Phone", "Hello! This is your dentist. You're due a cleaning."], ["You", "When's it for?"], ["The Phone", "1994. We've kept the chair warm. Dr. Patel's still in his mask."], ["You", "He says he's got both kinds of flu."], ["The Phone", "Oh, POOR thing. We'll pop him in for 1995."]],
		"ph1": [["The Phone", "Honk."], ["You", "I'm sorry?"], ["The Phone", "Honk?"], ["You", "I think you've got the wrong number."], ["The Phone", "...Honk."], "You know when somebody's embarrassed, even when it's a goose.", ["You", "No, no. It happens to everybody."]],
		"ph2": [["The Phone", "Hello, is that me? It's me. I'm nine."], ["You", "This is housekeeping. I can take a message."], ["The Phone", "Did we get to be a train driver?"], ["You", "He sells insurance, I think."], ["The Phone", "FOR TRAINS?"], ["You", "I'll find out. I'll tell him you called."], ["The Phone", "Tell him to call Danny. Danny's got the good walkie-talkie."]]}[id])


func _board(_id: String) -> void:
	await g.talk([["The Operator", "Help. Hello! Help. Putting you through. HELP."], ["The Operator", "I've been doing this whole forest on my own. I've got a bishop on hold since Easter. Take the headset, take a plug, you're hired."]])
	await g.play(Small.Board.new({"to": ["The vet", "Lost and found", "The weather report", "Theo, aged nine", "The bishop's mother"], "calls": [
		["Hello, I've lost a glove, a hat and most of March.", 1, "\"Lost and found. We've got April, if that's any good?\""], ["My cat's gone all the way around.", 0, "\"Is it a black one or a loud one?\" They're getting on well."], ["Good evening. It's mostly cloudy, it's gusting to forty, and I'm IN it.", 2, "\"Seventy percent chance of you by morning.\" \"Oh, thank goodness.\""],
		["This is the bishop. I'd like my mom.", 4, "\"Hello, bubba.\" It all goes very quiet and nice."], ["I want to talk to somebody about being a train driver.", 3, "\"Do you get to do the horn?\" \"That's ALL I do.\""]],
		"wrong": ["\"Is it a bird?\" It isn't a bird. Try another.", "\"We don't have one of those. We've never had one of those.\"", "\"Clearing by noon.\" It isn't what they wanted.", "\"I'm not allowed to talk to strangers.\" Fair.", "\"That's not my boy.\" Oh dear. Try again."]}))
	await g.talk([["The Operator", "You're a NATURAL. That's everybody. That's every line on the board."], ["The Operator", "..."], ["The Operator", "Well, there's one on hold from June, but they said don't mind them. They've got their hands full of towels."], ["The Operator", "..."], ["The Operator", "So what's THAT one?"]])


func _hush() -> void:
	_dark = 1.0
	_ring = 99.0
	p.glow = 0.34
	Sound.music("hallway")
	if g.place == p: g.stage.relight()
	Sound.play("ring", -4.0, 0.5)
	g.bark("Everything's stopped ringing. Except one.")


func _red(_id: String) -> void:
	await g.talk(["You pick it up.", ["Room 11", "..."], "Somebody's breathing. In. It goes on for a very long time. Then out.", ["You", "Hello? Housekeeping."], ["Room 11", "oh good"], ["Room 11", "is it late"], ["You", "It's... no. It's early. Who's calling?"], ["Room 11", "i didn't want to be any trouble"], "Click.", "It's a very old sort of click."])
	Sound.music(p.tune)
	g.bark("Wrong number. Probably.")


func _storm(id: String) -> void:
	_puff = 0.0
	await g.wait(0.5)
	g.bark(["Six years of \"I'll call him on the weekend\". Gone.", "It thunders in the bag for a bit, then has a nap.", "The line hums. It's clear all the way through."][clampi(so_many("phones_storm"), 0, 2)])


func _fetch(_id: String) -> void:
	await g.talk([["You", "There's one you should take."], ["Theo", "Is it the dentist?"], ["You", "It's the big one."], ["Theo", "..."], ["Theo", "That's my brother. That's Danny. It rang once, all night, the night I got the promotion, and I thought, I'll call him back when I've slept."], ["Theo", "He'll be furious."], ["You", "Then you'll know, and you can come out from under the table."],
		["Theo", "...Would you stand near me? You don't have to say anything."]])
	after("phones_fetch")


## The last one, with its receiver on or off.
func _big(off: bool) -> void:
	if node("big"): p.remove("big")
	add("d_bigphone", BIG.x, BIG.y, 40, {"off": off}, {"id": "big", "name": "The big phone", "s": 4.0})
	p.things["big"].reach = 9.4


func _call(_id: String) -> void:
	g.cam((node("big").position + you()) * 0.5 + Vector3(1.6, 0, 1.6), 27.0)
	Sound.play("ring", 0.0, 0.7)
	await g.talk([func() -> void: _big(true), "Between you, you get the receiver off. It takes both arms and a foot."])
	Sound.play("clunk")
	await g.talk([["Theo", "Danny? It's me. I'm sorry, I meant to, I was going to, there was a..."], ["The Phone", "Teddy! You'll never guess. Guess."], ["Theo", "...What?"], ["The Phone", "I found the walkie-talkie. It was in Mom's attic. It still WORKS. I've been talking into it for an hour, but there's nobody on the other one."], ["Theo", "Is that... is that why you called? Six years ago?"], ["The Phone", "Yeah! Why, what did you think it was?"]])
	await g.ask("Theo", "(he looks at you, with his hand over the receiver) What do I SAY?", ["\"Over.\"", "\"Come in, Danny.\"", "\"I'm here.\""])
	await g.talk([["Theo", "Come in, Danny. Reading you. Reading you loud and... I'm here. I'm here. Over."]])
	if g.robot == null:
		g.cam(Vector3(BIG.x, 2, BIG.y), 60.0)
		for k in 22: # further and further off
			Sound.play("clunk", -6.0 - k * 0.7, randf_range(0.9, 1.35))
			await g.wait(maxf(0.05, 0.22 - k * 0.012))
	await g.talk(["All over the forest, two hundred and fourteen phones hang themselves up, one after another, like rain stopping."])
	Sound.play("win", -6.0)
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
