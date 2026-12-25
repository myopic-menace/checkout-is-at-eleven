class_name SleepingBag
extends Dream
## Room 10. Cal's asleep. Cal's asleep in a sleeping bag, and he's in there somewhere, and so's nearly everything.

var _t := 0.0
var _track: Array = [] # where the zip goes: [where, which way, the piece]
var _done := 0
const WAY := [Vector2(80, 50), Vector2(64, 44), Vector2(50, 47), Vector2(36, 40), Vector2(26, 30), Vector2(14, 24)]


func _init() -> void:
	key = "bag"
	room = 10
	guest = "Cal"
	called = "The Sleeping Bag"


func steps() -> Array:
	return [
		{"id": "cal", "goal": "Find Cal", "sub": "He's asleep. He's asleep IN his dream. You'd better knock.", "at": "@Cal", "do": _cal},
		{"id": "finds", "goal": "Empty the bag out a bit", "sub": "There's always something down in the folds. Four somethings, he says.", "at": ["find0", "find1", "find2", "find3"], "verb": "Feel about", "do": _find},
		{"id": "stars", "goal": "Pin up the lining", "sub": "There's a hole in it. That's where the draft's coming from. That, and the Milky Way.", "at": "rip", "verb": "Pin it up", "do": _stars},
		{"id": "zip", "goal": "Get on the zipper", "sub": "It's stuck. It's always stuck. It wants somebody to sit on it.", "at": "@The Zipper", "do": _zip},
		{"id": "ride", "goal": "Do up the zipper", "sub": "All the way to the bottom. Follow the teeth.", "live": _riding, "bot": _ahead, "arrow": func() -> Vector3: return _ahead() + Vector3(0, 2.0, 0), "do": _bottom},
		{"id": "spare", "goal": "Look at what's in the toe", "sub": "It's warm. It's got a ribbon around it.", "at": "spare", "verb": "Have a look", "do": _spare},
		{"id": "tell", "goal": "Go and tell Cal", "sub": "Quietly. Or don't. It never makes any difference.", "at": "@Cal", "do": _tell},
		{"id": "bed", "goal": "Make the bed", "sub": "You just give it a shake.", "at": "bed", "verb": "Shake it", "do": _bed}]


## A point some way along the zip, from 0 to 1, and which way it's going.
func _along(k: float) -> Array:
	var f := clampf(k, 0.0, 0.9999) * (WAY.size() - 1)
	var i := int(f)
	var a: Vector2 = WAY[i]
	var b: Vector2 = WAY[i + 1]
	var q := a.cubic_interpolate(b, WAY[maxi(i - 1, 0)], WAY[mini(i + 2, WAY.size() - 1)], f - i)
	return [Vector3(q.x, 0, q.y), atan2(b.x - a.x, b.y - a.y)]


func build() -> void:
	dreamland(94, 64, "24525c", 11, "6a80a8", 0.4, {"bg": Color("0a1a34"), "sun": Color("ffb478"), "se": 0.85, "rot": Vector3(-26, 60, 0), "sat": 1.14}, "bag", 17.0)
	p.beyond = false
	p.spots = {"in": Vector3(86, 0, 54)}
	for i in 60: # the quilting
		var x := fmod(i * 17.3, 94.0)
		var z := fmod(i * 29.9, 64.0)
		if range(24).all(func(k: int) -> bool: return Vector2(x, z).distance_to(Vector2(_along(k / 23.0)[0].x, _along(k / 23.0)[0].z)) > 6.6): p.mound(x, z, 3.4 + i % 3, 0.6, Color("2a5a62") if i % 2 else Color("1f4a56"), 11)
	for i in 9: add("d_bagfold", 5.0 + i * 11.0, 4.0 + sin(i * 1.9) * 2.0, sin(i) * 14, {"n": i}, {"solid": true, "s": 1.2}).position.y = -0.4
	for i in 5: add("d_bagfold", 10.0 + i * 13.0, 61.0 + sin(i * 2.3), 180, {"n": i + 3}, {"solid": true, "s": 0.8}).position.y = -1.1
	_track = []
	_done = 0
	for i in 22:
		var q := _along(i / 21.0)
		var n := add("d_teeth", q[0].x, q[0].z, rad_to_deg(q[1]), {"n": 0})
		var shut := add("d_teeth", q[0].x, q[0].z, rad_to_deg(q[1]), {"n": 1})
		shut.visible = false
		_track.append([q[0], n, shut])
	being("The Zipper", WAY[0].x, WAY[0].y, 0, 1.0); p.things["@The Zipper"].reach = 3.4
	node("@The Zipper").rotation.y = float(_along(0.02)[1])
	node("@The Zipper").set_meta("always", true)
	who("Cal", 74.0, 54.6, 90, "asleep")
	add("beanbag", 74.4, 55.4, 0, {}, {})
	for i in 4:
		add("d_bagfind", [66.0, 46.0, 34.0, 56.0][i], [35.0, 54.4, 50.0, 30.6][i], i * 60, {"n": i}, {"id": "find%d" % i, "name": ["Something lit up", "Something flat", "Something soft", "Something with ears"][i], "free": true, "s": 1.4, "look": "It's right down in the fold. You'll have to put your whole arm in."}); p.things["find%d" % i].reach = 2.0
	for i in 40: add("d_star", 30.0 + fmod(i * 13.7, 34.0), 11.0 + fmod(i * 7.9, 9.0), i * 30, {}, {"s": 0.24 + (i % 4) * 0.12}).position.y = 0.8 + (i % 5) * 0.9
	add("d_hole", 46.0, 22.0, 0, {}, {"id": "rip", "name": "A hole in the lining", "free": true, "s": 2.2, "look": "There's a draft. It smells of outside, about four in the morning, a very long way up."}); p.things["rip"].reach = 2.8
	add("d_hugepillow", 9.0, 13.6, 30, {}, {"solid": true, "s": 0.4})
	add("d_hugepillow", 15.0, 18.0, 20, {}, {"id": "spare", "name": "Another pillow", "free": true, "s": 0.22}); p.things["spare"].reach = 3.2
	add("tent", 86.0, 40.0, 300, {}, {"solid": true}); add("campfire", 81.0, 42.6, 0, {}, {"solid": true})
	for i in 7: add("lamppost", [88, 70, 58, 44, 30, 24, 10][i], [47, 40, 52, 40, 46, 24, 30][i], 0, {}, {"solid": true})
	bed(68.0, 57.0, 0, "2a5a62", true)
	sock(90.0, 32.0)
	lines = {"@Cal": [[["Cal", "Zzz. (He gives you a thumbs up. He doesn't wake up to do it.)"]]], "@The Zipper": [[["The Zipper", "I'm NOT stuck. I'm THINKING."]]]}
	fixes = {"@Cal": {"vacuum": [["Cal", "Zzz. Bit to the left. Zzz."]], "iron": [["Cal", "Zzz. Lovely. Zzz."]], "duster": ["You do under his nose. Nothing. You do it again. He eats a bit of it."], "spray": [["Cal", "Zzz. (He puts an umbrella up. You don't know where he got it.)"]]}, "@The Zipper": {"spray": [["The Zipper", "Oh, you ANGEL. It's my teeth. I've got sixty thousand, and they all ache."]]}}


func nooks() -> Array: return [[80, 50, 6], [62, 46, 6], [38, 44, 6], [20, 28, 5]]


func after(id: String) -> void:
	match id:
		"bag_ride":
			_done = _track.size()
			for q: Array in _track:
				q[1].visible = false
				q[2].visible = true
			_off()
		"bag_tell": node("bed").visible = true
	if id.begins_with("bag_finds:"): gone(id.get_slice(":", 1))
	if id == "bag_stars": gone("rip")


func _off() -> void:
	if g.riding:
		g.riding = null
		g.ride_y = 0.0
		g.you.pose = "stand"
	var n := node("@The Zipper")
	n.position = Vector3(10.6, 0, 27.6)
	n.rotation.y = 0.7
	p.things["@The Zipper"].at = n.position


func tick(dt: float) -> void:
	_t += dt
	if p.folk.has("Cal"): p.folk["Cal"].scale = Vector3.ONE * (1.0 + sin(_t * 1.2) * 0.015)
	if G.step_id == "bag_ride" and g.riding == null and g.busy == 0 and not s.past("bag_ride"): _on() # it's where it was saved
	if g.riding: g.you.pose = "sit"


func _on() -> void:
	g.riding = node("@The Zipper")
	g.ride_y = 2.5
	g.put_you(_track[maxi(_done - 1, 0)][0], 225)
	g.you.pose = "sit"


func _ahead() -> Vector3: return _track[mini(_done, _track.size() - 1)][0]


func _riding(_dt: float) -> bool:
	if g.busy > 0: return false
	var to := _done # a corner can be cut: whatever's behind the furthest one you've reached does itself up
	for i in range(_done, mini(_done + 4, _track.size())): if _track[i][0].distance_to(you() * Vector3(1, 0, 1)) < 3.0: to = i + 1
	while _done < to:
		var q: Array = _track[_done]
		q[1].visible = false
		q[2].visible = true
		grow(q[2], 1.0, 0.3)
		_done += 1
		Sound.play("stamp" if _done % 2 else "pin", -6.0, 0.8 + _done * 0.03)
		if _done % 5 == 2: g.bark(["\"WHEEEE,\" says The Zipper. \"I mean, STEADY.\"", "\"Mind the fluff! There's always FLUFF!\"", "Zzzzzip. It's getting warmer behind you.", "\"I've never been past HERE! Nobody's ever done up the BOTTOM!\"", "ZZZZZIP."][_done / 5 % 5], node("@The Zipper"))
	return _done >= _track.size()


func _cal(_id: String) -> void:
	g.cam(Vector3(48, 2, 28), 52.0)
	await g.talk(["Room 10's open. Cal's not in the bed. There's a sleeping bag ON the bed. It's moving.", "You get in. You keep getting in. There's hills in here. There's a sky, where the lining's gone."])
	g.cam_back()
	await g.talk([["Cal", "Zzzzz."], ["You", "Cal?"], ["Cal", "Mm. Hi. I'm asleep."], ["You", "You're talking."], ["Cal", "I do that. Did you want something?"], ["You", "I'm meant to clean your room."], ["Cal", "'S not really a room, is it? It's more of a..."], "He waves an arm at it. There's a small moon over there. It's got somebody's socks on it.",
		["Cal", "People think I'm lazy. It's just, I can hear it. When I'm down here. Him, or her. Them. The one downstairs. I thought, they've been asleep on their own all that time. So I come and do it with them. For company."], ["You", "That's why you're always asleep?"], ["Cal", "Somebody ought to. I only sat down for five minutes. I was doing the towels."], ["Cal", "Has somebody got my cart?"], ["You", "...Me."], ["Cal", "Does it still bite?"], ["You", "Only when it's going downhill."], ["Cal", "Aw. Zzz."],
		["Cal", "There's a draft, though. And it's lumpy. I lost a few things down the side. About 1998."]])


func _find(id: String) -> void:
	Sound.play("rustle")
	await g.talk({"find0": ["It's a flashlight. It's still on. It's all on its own, and it's reading a comic. It's got as far as the last page, and it doesn't want it to end."], "find1": ["It's a cheese sandwich. It's in a bag. It's got a label on. \"CAL. EMERGENCY.\"", ["Cal", "(a long way off) Is it an EMERGENCY?"], "There's a stub of pencil in with it, worn right down, and a page off a motel notepad.", "\"11. All right. Sit down. Five minutes. C.\""], "find2": ["It's a marshmallow. It's asleep. You tuck it in your top pocket.", "It snores. It's about the size of a snore that you'd get from a marshmallow."],
		"find3": ["It's a bear. He's had one ear sucked flat. He looks at you as if you've come about something else, and he's too polite to say.", ["Cal", "BARNABY?"], "It's the only time you've ever heard him wake up. It's for about a second."]}[id])


func _stars(_id: String) -> void:
	await g.talk(["The lining's come right away. There's all of outer space, and it's getting in down somebody's neck.", "You've got some safety pins. You've got the stars. It's only like curtains."])
	await g.play(Small.Stars.new({"head": "Pin up the sky", "name": "Two people, under one blanket", "stars": [Vector2(0.06, 0.8), Vector2(0.16, 0.38), Vector2(0.28, 0.2), Vector2(0.4, 0.42), Vector2(0.52, 0.5), Vector2(0.64, 0.36), Vector2(0.76, 0.12), Vector2(0.88, 0.34), Vector2(0.95, 0.8)],
		"art": [[Vector2(0.06, 0.8), Vector2(0.16, 0.38), Vector2(0.28, 0.2), Vector2(0.4, 0.42), Vector2(0.52, 0.5), Vector2(0.64, 0.36), Vector2(0.76, 0.12), Vector2(0.88, 0.34), Vector2(0.95, 0.8), Vector2(0.06, 0.8)]]}))
	await g.talk(["You stand back. It's not a bear, and it isn't a plow. It's two people, under one blanket. One's got a hat on.", ["Cal", "Oh, them. They've always been up there. Zzz."]])


func _zip(_id: String) -> void:
	await g.talk([["The Zipper", "I'm not STUCK."], ["You", "You haven't moved."], ["The Zipper", "It's a big JOB. It's four hundred miles! And every time I get going, somebody says \"ow\", and I've got a bit of their PAJAMAS."], ["The Zipper", "...It's dark down there. I've never been to the bottom. What if there's a... what if there's a FOOT?"], ["You", "I'll come with you."], ["The Zipper", "Will you? Will you sit on me? Hold on to the tag. If I shut my eyes, you're DRIVING."]])
	Sound.play("creak")


func _bottom(_id: String) -> void:
	after("bag_ride")
	await g.talk([["The Zipper", "I DID it! I'm at the BOTTOM! There's nothing DOWN here! It's just WARM!"], "It is, too. It's warm like the inside of a loaf. The draft's gone. Way back up the valley, Cal turns over, and says \"ahh\".", ["The Zipper", "Hang on. That's funny. There's another set of teeth."], ["You", "Where?"], ["The Zipper", "On the OUTSIDE. All down the edge. They don't go to anything. They look as if they're waiting for..."], "It stops.",
		["The Zipper", "I'm half a ZIPPER."]])
	var i := await g.ask("You", "(It's taking this quite hard. It's got a lot of teeth to grit.)", ["\"Since when?\"", "\"Which half?\"", "\"Half of something big, though.\""])
	G.flags["said_bag"] = i
	await g.talk([[["The Zipper", "Since JUST NOW! I was fine till I got to the BOTTOM!"]], [["The Zipper", "I'd always thought, the GOOD half."]], [["The Zipper", "...Look at the SIZE of me. And that's only HALF."]]][i])


func _spare(_id: String) -> void:
	g.cam(node("spare"), 14.0)
	await g.talk(["It's another pillow. It's never been slept on. It's been plumped, though. It's been plumped every night, for a hundred and eleven years.", "There's a ribbon around it, and there's a label. The writing's as big as you are.", "\"FOR WHEN THEY GET HERE.\""])
	Sound.play("chime")
	await g.talk(["You think about it. You've got your hand on the zipper, the half that doesn't go to anything.", "It's not a sleeping bag. It's ONE of a sleeping bag.", ["You", "...They zip TOGETHER."]])
	g.cam_back()


func _tell(_id: String) -> void:
	await g.talk([["You", "Cal. CAL. It's a double."], ["Cal", "Mm?"], ["You", "The bag. There's another half. They zip together. It's not meant to wake up and GO. It's meant to scoot OVER."], ["Cal", "...Oh, yeah."], ["You", "Did you KNOW?"], ["Cal", "I thought everyone knew. That's why it's on the one side."], "You think about it. It is. It's right over on the one side. It's been right over on the one side of the valley since 1911. It's left room.",
		["Cal", "Zzz."], ["Cal", "Somebody'll have to tell it that it's ALLOWED, though. It'll only worry."], ["Cal", "Zzz. You'd be good."]])
	after("bag_tell")


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
