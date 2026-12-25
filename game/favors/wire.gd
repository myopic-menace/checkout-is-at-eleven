extends Favor
## The best sleeper Dr. Lindqvist has ever had. She's never met them. There's a wire.

const CLIPS := [Vector3(91.0, 0, 18.6), Vector3(89.6, 0, 31.0), Vector3(84.8, 0, 49.4), Vector3(61.2, 0, 53.0)] # on the way there
const OUT := Vector3(87.2, 0, 14.0) # the clinic's end
const OVEN := Vector3(66.9, 0, 26.2)
const GUESS := ["A bear.", "A baby.", "Somebody very rich."]
const NAMED := ["Bruno", "Little Otto", "The Baron"]


func _init() -> void:
	done_ = "Met Dr. Lindqvist's best sleeper"
	steps = [
		{"goal": "Look at something with Dr. Lindqvist", "at": "@Dr. Lindqvist", "do": _nine},
		{"goal": "Follow the wire out of the clinic", "at": "f_clip0", "do": _lawn},
		{"goal": "Follow the wire along the edge", "at": "f_clip1", "do": _edge},
		{"goal": "Follow the wire over the road", "at": "f_clip2", "do": _knot},
		{"goal": "Follow the wire behind the cabins", "at": "f_clip3", "do": _behind},
		{"goal": "See where the wire goes in", "at": "f_end", "do": _there},
		{"goal": "Tell Dr. Lindqvist who it is", "at": "@Dr. Lindqvist", "do": _tell},
		{"goal": "Have breakfast with Dr. Lindqvist, at the diner", "at": "@Dr. Lindqvist", "later": true, "wait": "Dr. Lindqvist would like to be alone with her notes till tomorrow", "do": _toast}]


func opens() -> bool: return G.day > 7


func guests(extra: Dictionary) -> void:
	if n() == 7 and not waiting(): bring(extra, {"Dr. Lindqvist": [63.8, 31.2, 200], "Bev": [63.6, 27.0, 0]})


func dress() -> void:
	if n() < 1 or over(): return
	var way := [OUT] + CLIPS + [Vector3(64.5, 0, 37.2), Vector3(64.5, 0, 31.2), Vector3(69.5, 0, 30.6), Vector3(69.3, 0, 27.3), OVEN]
	for i in mini(way.size() - 1, 1 + n() if n() < 5 else 99): # as much of it as you've followed, and the next bit
		var a: Vector3 = way[i]
		var b: Vector3 = way[i + 1]
		var node := add("j_wire", a.lerp(b, 0.5), rad_to_deg(atan2(b.x - a.x, b.z - a.z)), {"w": a.distance_to(b)})
		node.set_meta("wire", true)
	for i in CLIPS.size(): if n() > i: add("j_clip", CLIPS[i], 30, {"n": 1 if i == 2 and n() == 3 else 0}, "f_clip%d" % i, "A clothespin, holding a wire" if i != 2 else "A lot of wires")
	if n() == 5: add("j_dough", OVEN, 0, {}, "f_end", "Subject Nine")


func _nine(id: String) -> void:
	await g.talk([["Dr. Lindqvist", "I must show you something. You will tell nobody. Or you will tell everybody. I have not decided. This is Subject Nine."], "It's a chart. The line goes up, very slowly, all night long, without one wobble in it. It's the calmest thing you've ever seen.",
		["Dr. Lindqvist", "Every evening at ten, Subject Nine lies down. No tossing. No talking. One breath in. It takes seven hours."], ["You", "ONE?"], ["Dr. Lindqvist", "One. They swell to twice their size. I have never seen a person so relaxed."],
		["Dr. Lindqvist", "And at five in the morning the temperature goes up to four hundred and fifty degrees, and I lose the signal."], ["You", "..."], ["Dr. Lindqvist", "And then the next night they are back! What a constitution!"]])
	var i := await g.ask("Dr. Lindqvist", "You know everyone. Who sleeps like this?", GUESS)
	await g.talk([["Dr. Lindqvist", ["I thought so also. I put out honey. A different bear came.", "A baby, at four hundred and fifty degrees? I would have heard it.", "Yes. Somebody with nothing on their mind. A duke."][i]], ["You", "Can't you just look?"], ["Dr. Lindqvist", "Never. Once they have seen the doctor looking, they are only lying down. I have ruined eleven people that way."], ["You", "But you must have wired them up."], ["Dr. Lindqvist", "I threw the wire out of the window in the spring, and I asked for volunteers. In the summer, somebody plugged themselves in."],
		["Dr. Lindqvist", "I have been calling them %s. Please follow the wire. Do not wake them." % NAMED[i]]])
	got(id, {"named": i})


func _lawn(id: String) -> void:
	await g.talk(["The wire comes out of the window and goes over the grass. Somebody's clipped it down with a clothespin.", "There's a tag on it: \"THIS WAS HERE WHEN I MOWED. I MOWED AROUND IT. WALT.\"", "It goes off toward the edge."])
	got(id)


func _edge(id: String) -> void:
	await g.talk(["Another clothespin. The wire's warm. If you hold it, there's something going along it, very slow, like somebody pushing a sofa up a hill.", "It turns around here, and goes across the road, and in behind the cabins. Whoever put it in wasn't in a hurry."])
	got(id)


func _knot(id: String) -> void:
	await g.talk(["Here's where it meets all the others. There's a telephone, and a string of lights, and something that's only ever been a clothesline.", "One of them's hers. You'll have to follow it with your eyes."])
	await g.play(Tangle.new({}))
	clean()
	dress()
	Sound.play("ding", -10.0)
	await g.talk(["That's the one. It gives a sort of a sigh when you pick it out.", "You plug the telephone back in, too. It rings once, straight away. It's for the clothesline."])
	got(id)


func _behind(id: String) -> void:
	await g.talk(["It goes along behind the cabins, and then it changes its mind, and goes underneath one, and back over the road. You could have gone straight there. It'd have been about forty steps.", "You stop. There's a smell. It's a very good smell. It's coming down the wire."])
	got(id)
	g.bark("(It goes in at the diner.)")


func _there(id: String) -> void:
	var name_: String = NAMED[int(st().get("named", 0))]
	g.cam(OVEN + Vector3(0.6, 0, 1.2), 6.5)
	await g.talk(["It goes along the floor of the diner, and around the end of the counter, and up, and under a dish towel.", "There's somebody under the dish towel. They're about as big as a cushion. They're warm. They're breathing in.", "You lift up one corner.", ["You", "..."], ["You", "Oh, no."],
		["Bev", "Mind the bread, hon."], ["You", "It's BREAD."], ["Bev", "It will be. It's got to rise first. Ten at night till five in the morning, and then it goes in."], ["You", "At four hundred and fifty."], ["Bev", "It likes it hot."], ["Bev", "There was a plug on the floor, back in the summer. It had a little pad on it. I thought it was a thermometer. It's been a wonderful loaf ever since."],
		"You put the towel back. You tuck it in a bit. That's %s." % name_])
	got(id, {})
	g.cam_back()


func _tell(id: String) -> void:
	var name_: String = NAMED[int(st().get("named", 0))]
	await g.talk([["Dr. Lindqvist", "You have found %s! What are they like? No, let me guess. They are kind." % name_], ["You", "They're... soft."], ["Dr. Lindqvist", "I knew it. A soft person. And they rise early?"]])
	var i := await g.ask("You", "How do you say this?", ["\"They're bread.\"", "\"They rise at ten, actually.\"", "\"Do you like toast?\""])
	await g.talk([["Dr. Lindqvist", ["...", "At TEN? But that is when they lie... They lie down, and they...", "I like it very much. I have it every morning, at the..."][i]], "She looks at the chart. She looks at the part at five in the morning, where it goes up to four hundred and fifty.", ["Dr. Lindqvist", "Oh."],
		["Dr. Lindqvist", "Every morning, Bev asks me, one slice or two."], ["Dr. Lindqvist", "I say two."], "She sits down on the patient's bed, and then she gets up again, and straightens it.", ["Dr. Lindqvist", "I would like to be alone with my notes."]])
	got(id)


func _toast(id: String) -> void:
	var name_: String = NAMED[int(st().get("named", 0))]
	room_for(Vector3(64.6, 0, 31.6), 1.0, ["Dr. Lindqvist", "Bev"])
	g.cam(Vector3(64.6, 0, 31.4), 7.0)
	await g.talk(["Dr. Lindqvist has a plate in front of her. There are two slices on it. She's wearing a black armband.", ["Dr. Lindqvist", "I have written it up. It is forty pages. It has been accepted."], ["You", "By a journal?"], ["Dr. Lindqvist", "By a bakery. They were very moved."],
		["Dr. Lindqvist", "\"%s went to bed at a sensible hour. They worried about nothing. They were no trouble to anyone, and they got up when they were done.\" Nobody has ever slept so well, and I have met a cat." % name_], "You both look at the plate.", ["You", "You don't have to."], ["Dr. Lindqvist", "It is what they were for."]])
	Sound.play("munch", -6.0)
	await g.talk(["She chews. She shuts her eyes.", ["Dr. Lindqvist", "..."], ["Dr. Lindqvist", "Very well rested."], ["Bev", "I've got rolls in tonight, hon. A dozen."], "Dr. Lindqvist puts her toast down. She gets her pencil out. Her hand's shaking a bit.", ["Dr. Lindqvist", "TWINS?"]])
	g.tip(9.0)
	g.postcard()
	got(id)
	g.cam_back()


func pressed(id: String) -> bool:
	if id.begins_with("f_clip"):
		await g.talk(["It's a clothespin, doing its job. The wire goes on."])
		return true
	return false


func news() -> Array:
	if not over() or all._since(int(st().get("day", 0))) != 1: return []
	return ["THE YAWNER. Baked fresh.", "LOCAL SLEEPER IS LOAF. \"They'll be missed,\" says Dr. Lindqvist. They'll be back at ten.", "THANKS to everybody who sent flour. We think you meant flowers."]


## A lot of wires, and one of them's ours. You follow it with your eyes, and then you say where it comes out.
class Tangle extends Mini:
	const WHAT := [["a lamp", "ffe27a"], ["the telephone", "8a8a9a"], ["a doorbell", "e8a04a"], ["a kite", "ff7a9a"], ["a toaster", "c0c8d0"], ["a goat", "f0ece0"]]
	const INKS := ["d85a4a", "4a9ad8", "e8b83a", "8a5ac8", "4ab87a", "e87ab0"]
	var n := 0
	var at := 0
	var said := ""
	var wait := 0.0
	var right := false
	var ends: Array = [] # where each of them comes out
	var rows: Array = [] # and what it does on the way
	var ours := 0
	var misses := 0

	func begin() -> void: _deal()
	func auto() -> void: end(1.0)
	func best_yet() -> float: return maxf(0.3, 1.0 - misses * 0.15)
	func many() -> int: return [3, 4, 5][mini(n, 2)] + (1 if Settings.level == 3 else 0)

	## Pairs of them change places, column by column, so they're always somewhere, and never on top of each other for long.
	func _deal() -> void:
		var l := range(many())
		rows = [l.duplicate()]
		for c in 3 + n:
			for k in 1 + n / 2:
				var i := randi() % (l.size() - 1)
				var was: int = l[i]
				l[i] = l[i + 1]
				l[i + 1] = was
			if l == rows[-1]:
				var was: int = l[0]
				l[0] = l[-1]
				l[-1] = was
			rows.append(l.duplicate())
		ends = l
		ours = randi() % many()
		at = many() / 2

	func _pick(i: int) -> void:
		if wait > 0.0 or ended: return
		right = ends[i] == ours
		at = i
		wait = 1.5 if right else 1.1
		if right: said = ["That's hers. It goes on a bit farther.", "That's hers. Who DID this?", "That's hers! You can let go of the goat."][n]
		else:
			misses += 1
			said = "That's %s." % WHAT[ends[i] % WHAT.size()][0]
		Sound.play("ding" if right else "bonk", -10.0)

	func _spot(i: int) -> Vector2: return Vector2(area.end.x - 92, area.position.y + 62 + 74 + (i + 0.5) * 344.0 / many())

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or wait > 0.0: return
		if e.is_action_pressed("g_up"): at = posmod(at - 1, many())
		elif e.is_action_pressed("g_down"): at = posmod(at + 1, many())
		elif e is InputEventMouseMotion:
			for i in many(): if absf(_spot(i).y - e.position.y) < 172.0 / many(): at = i
			return
		elif pressed(e):
			get_viewport().set_input_as_handled()
			_pick(at)
			return
		else: return
		get_viewport().set_input_as_handled()
		Sound.play("tick", -14.0)

	func step(dt: float) -> void:
		if wait <= 0.0 or ended: return
		wait -= dt
		if wait > 0.0 or not right: return
		if n == 2:
			end(best_yet(), 0.2)
			return
		n += 1
		said = ""
		_deal()

	func _draw() -> void:
		frame("Which one's hers?", "%s: choose where it comes out.  %s: that one" % [Controls.key("move"), Controls.key("use")])
		var r := Rect2(area.position + Vector2(2, 62), Vector2(876, 436))
		draw_rect(r, Color("6a7a3a"))
		for i in 60: draw_line(r.position + Vector2(fposmod(i * 137.0, 870), fposmod(i * 71.0, 420) + 8), r.position + Vector2(fposmod(i * 137.0, 870) + 4, fposmod(i * 71.0, 420)), Color("7e8e48"), 3)
		var m := many()
		var left := r.position.x + 104
		var wide := _spot(0).x - 40 - left
		for pass_ in 2:
			for w in m:
				var pts := PackedVector2Array()
				for c in rows.size() - 1:
					var a: float = _spot(rows[c].find(w)).y
					var b: float = _spot(rows[c + 1].find(w)).y
					for k in 13:
						var f := k / 13.0
						pts.append(Vector2(left + wide * (c + f) / (rows.size() - 1), lerpf(a, b, smoothstep(0.08, 0.92, f)) + sin((c + f) * 5.0 + w * 2.0) * 5.0))
				pts.append(Vector2(left + wide, _spot(rows[-1].find(w)).y))
				var c := Color(INKS[w % INKS.size()]) if Settings.level == 0 else Color("e8e0d0").darkened(0.05 * (w % 3)) # all much the same, unless you've asked for it gentle
				draw_polyline(pts, Color(0, 0, 0, 0.35) if pass_ == 0 else c, 13 if pass_ == 0 else 7, true)
		# the clinic's end
		var from := Vector2(left, _spot(rows[0].find(ours)).y)
		draw_circle(from, 13, UI.PINK)
		draw_rect(Rect2(from + Vector2(-92, -26), Vector2(72, 52)), Color("f4f0e8"))
		var beat := PackedVector2Array()
		for k in 20: beat.append(from + Vector2(-88 + k * 3.4, sin(k * 0.3 - t * 1.5) * 13))
		draw_polyline(beat, Color("c83a5a"), 3, true)
		draw_line(from + Vector2(-20, 0), from, Color("e8e0d0"), 7)
		for i in m:
			var p := _spot(i)
			var on := i == at
			draw_circle(p, 31, UI.TEAL if on else Color(0, 0, 0, 0.4))
			draw_circle(p, 26, Color("2a2030"))
			var shown := wait > 0.0 and on
			if shown and right:
				draw_circle(p + Vector2(0, 3), 15 + sin(t * 3.0) * 2.0, Color("e8c890"))
				middle(p + Vector2(0, 10), "z", 22, Color("4a2c1c"), Kit.bold)
			elif shown: draw_circle(p, 13, Color(WHAT[ends[i] % WHAT.size()][1]))
			else: middle(p + Vector2(0, 9), "?", 27, UI.TEXT, Kit.bold)
		draw_rect(Rect2(r.position, Vector2(876, 46)), Color(0.06, 0.03, 0.12, 0.85))
		middle(Vector2(r.get_center().x, r.position.y + 31), said if said != "" and (wait > 0.0 or not right) else ["The chart's plugged in on the left. Where does it come out?", "It goes on. So do the others.", "The last bit. There's a goat on one of these."][n], 23, UI.TEXT)
