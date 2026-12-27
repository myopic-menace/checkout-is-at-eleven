extends Favor
## Who was holding the camera.

const HERE := Vector3(34.0, 0, 50.6) # where it was lost in the first place
const POSED := ["looking natural. It's not your best", "pretending to be asleep. It's very convincing. You look as if you've been switched off", "upside down. It's caught both of your feet and one of your hands"]


func _init() -> void:
	done_ = "Found out who took Sol's picture"
	steps = [
		{"goal": "See what Sol's got a photograph of", "at": "@Sol", "do": _asked},
		{"goal": "Leave Sol's camera where you found it", "at": "f_spot", "dark": true, "wait": "Put Sol's camera back where you found it, after dark. Don't look around", "do": _leave},
		{"goal": "Fetch Sol's camera", "at": "f_camera", "later": true, "wait": "Leave Sol's camera alone till tomorrow. It's working", "do": _fetch},
		{"goal": "Show Sol the pictures", "at": "@Sol", "do": _show}]


func opens() -> bool: return G.did("back_camera")


func dress() -> void:
	if n() == 1 and not waiting(): add("d_spill", HERE, 0, {}, "f_spot", "A flat bit of grass", 0.2)
	if n() == 2 and not waiting(): add("f_camera", HERE, 40, {}, "f_camera", "Sol's camera", 1.3)


func _asked(id: String) -> void:
	await g.talk([["Sol", "(whispering) I had the picture developed. It's the one of you, picking the camera up."], ["You", "Didn't it come out?"], ["Sol", "(whispering) It came out beautifully. You're in focus. You're in the middle. So who was holding it?"],
		"You look. It's a good picture. It's been taken from about eight inches off the ground.", ["Sol", "(whispering) What's eight inches tall, and knows about light?"]])
	var i := await g.ask("Sol", "(whispering) Think.", ["A cat.", "A very short tourist.", "A pillow."])
	await g.talk([["Sol", "(whispering) " + ["Cats won't do portraits. They have no interest in anybody else's good side.", "There's one in Room 10. I asked. He'd have got more sky in, he says.", "Don't. Don't say it unless you mean it."][i]], ["Sol", "(whispering) Take it back. Tonight. Put it down exactly where you found it, and walk away, and don't look around. They can tell."]])
	got(id, {"guess": i})


func _leave(id: String) -> void:
	await g.talk(["This is the place. There's a small flat patch in the grass, about as big as a cushion.", "You put the camera down in it. You feel as if you ought to do something."])
	var i := await g.ask("You", "What, though?", ["Look natural.", "Look asleep.", "A handstand."])
	s.town.p.remove("f_spot")
	add("f_camera", HERE, 40, {}, "", "", 1.3)
	g.you.pose = ["hips", "sleepwalk", "cheer"][i]
	await g.wait(1.4)
	g.you.pose = "stand"
	var to := s.town.p.nearest_free(HERE + Vector3(1.6, 0, -4.4))
	await g.walk(g.you, to, 2.2, 0.0)
	await g.talk(["You walk away. You don't look around.", "Behind you there's a soft sort of noise, like somebody sitting down on nothing."])
	Sound.play("camera", -4.0)
	await g.wait(0.7)
	got(id, {"pose": i})
	g.bark("(You don't look around.)")


func _fetch(id: String) -> void:
	await g.talk(["Eleven pictures. The first one's of you, last night, %s." % POSED[int(st().get("pose", 0))], "The rest are of somebody else. They've got out of order. Whoever it was didn't number them.", "You look at the last one for quite a long time. Then you put it at the bottom."])
	got(id)
	g.bark("Sol's going to want to sit down.")


func _show(id: String) -> void:
	await g.talk([["Sol", "(whispering) Don't tell me. Lay them out. Put them in order. You get their habits that way."]])
	await g.play(Roll.new({}))
	await g.talk([["Sol", "(whispering) ...That's my hat."], ["You", "That's every night since you got here."],
		["Sol", "(whispering) I sit out there so still. And I always drop off, and I always think, well, I've missed them again..."], "Sol stops whispering.", ["Sol", "They've been photographing me."], ["Sol", "Forty years I've been trying to get close enough. How close would you say this is?"], ["You", "About eight inches."],
		"Sol has to hold on to you for a bit.", ["Sol", "I'm not the photographer. I'm the wildlife."], ["Sol", "What's that one, at the bottom?"], "It's the whole town, at night, from very high up. You can see the sign, and the pool, and a small light in Room 0."] + (["There's a thumb over one corner. There's a different thumb over the other corner. They're each about the size of a bus.", ["Sol", "They're sharing it. Oh, bless them. They've only just got the one camera."]] if G.did("fifteen") else ["There's a thumb over the corner of the lens. It's a big thumb. There's a lamppost next to it, for scale.", ["Sol", "(whispering) ...Well, that's not a pillow."]]))
	g.give("townphoto")
	g.tip(7.0)
	g.postcard()
	got(id)


func pressed(id: String) -> bool:
	if id != "@Sol" or not over() or int(st().day) == all.today() or st().get("said", false): return false
	G.flags.favors[key]["said"] = true
	await g.talk([["Sol", "(whispering) I wore a tie, last night. In case they were out. You want to look as if you've made an effort."]])
	return true


## Six nights of the same thing, from a bit nearer each time. You put them in order, and then you flick through.
class Roll extends Mini:
	const NEAR := [0.055, 0.08, 0.115, 0.165, 0.23, 0.31] # how big a head is
	const NO := ["That's a later one. He's nearer.", "Start from further off than that.", "The moon was thinner than that.", "No. You could count his eyebrows in that one."]
	var loose: Array = [3, 0, 5, 2, 4, 1]
	var n := 0 # how many are in their places
	var at := 0
	var said := ""
	var _no := 0
	var flick := 0.0

	func teach() -> Array: return ["Put the photos in order, with the farthest off first. {move} to choose, {use} to put it down."]

	func own_way() -> bool: return false
	func auto() -> void: if flick <= 0.0: _pick(loose.find(n))

	func _pick(i: int) -> void:
		if flick > 0.0 or i < 0 or loose[i] < n: return
		if loose[i] != n:
			said = NO[_no % NO.size()]
			_no += 1
			Sound.play("rustle", -12.0, 0.8)
			return
		n += 1
		said = ["That's the first night.", "That's the second.", "Three.", "Four. You can see the binoculars.", "Five.", ""][n - 1]
		Sound.play("paper", -8.0, 0.9 + n * 0.06)
		if n >= loose.size(): flick = 0.01
		else:
			while loose[at] < n: at = (at + 1) % loose.size()

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or flick > 0.0: return
		for i in 4:
			if e.is_action_pressed("g_" + Small.WAYS[i][0]):
				get_viewport().set_input_as_handled()
				var d: Vector2 = Small.WAYS[i][1]
				at = posmod(at % 3 + int(d.x), 3) + posmod(at / 3 + int(d.y), 2) * 3
				Sound.play("tick", -14.0)
				return
		if e is InputEventMouse:
			for i in 6: if _spot(i).has_point(e.position): at = i
			if not (e is InputEventMouseButton): return
		if pressed(e):
			get_viewport().set_input_as_handled()
			_pick(at)

	func step(dt: float) -> void:
		if flick <= 0.0: return
		var was := _frame()
		flick += dt * (6.0 if robot else 1.0)
		if _frame() != was: Sound.play("paper", -14.0, 0.8 + _frame() * 0.1)
		if flick > 6.2: end(1.0)

	## Which one's on top, flicking through: once slowly, and stop on the last.
	func _frame() -> int: return clampi(int((flick - 0.7) / 0.62), 0, 5)

	func _spot(i: int) -> Rect2:
		var w := minf(size.x * 0.24, size.y * 0.37)
		var s := Vector2(w, w * 0.74)
		return Rect2(Vector2(size.x / 2 + (i % 3 - 1) * w * 1.12, size.y * 0.29 + (i / 3) * s.y * 1.14) - s / 2, s)

	func _photo(q: Rect2, i: int, dim := 0.0) -> void:
		var h := q.size.y
		draw_rect(q, Color("fffaf0"))
		var p := q.grow(-h * 0.05)
		RealSets8.photo(self, p, i)
		if dim > 0.0: draw_rect(q, Color(0.1, 0.06, 0.14, dim))

	func _draw() -> void:
		var hint := "The farthest off goes first. %s to choose, %s to put it down." % [Controls.key("move"), Controls.key("use")]
		if flick > 0.7:
			var h := size.y * 0.68
			var c := Vector2(size.x / 2, size.y * 0.52)
			var pile := []
			for i in 4: pile.append([Rect2(c - Vector2(h * 0.66, h / 2) + Vector2(7, 7) * i, Vector2(h * 1.32, h)), 0.06 - 0.015 * i])
			RealSets8.table(self, pile)
			_photo(Rect2(c - Vector2(h * 0.66, h / 2), Vector2(h * 1.32, h)), _frame())
			hint = "..."
		else:
			var w := _spot(0).size.x * 0.56
			var down := func(i: int) -> Rect2: return Rect2(Vector2(size.x / 2 + (i - 2.5) * w * 1.08 - w / 2, size.y * 0.785), Vector2(w, w * 0.74))
			var there := []
			for i in 6: there.append([_spot(i) if loose[i] >= n else down.call(loose[i]), 0.0])
			RealSets8.table(self, there)
			for i in 6:
				if i >= n: draw_rect(down.call(i), Color(0, 0, 0, 0.25))
				else: _photo(down.call(i), i)
				if loose[i] < n:
					if i == at: draw_rect(_spot(i), Color(UI.AMBER, 0.7), false, 4) # nothing there any more, but it's where you are
					continue
				if i == at and flick <= 0.0: draw_rect(_spot(i).grow(7), UI.AMBER)
				_photo(_spot(i), loose[i])
		draw_rect(Rect2(size.x / 2 - 400, 26, 800, 50), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 60), said if said != "" and flick <= 0.7 else hint, 26, UI.TEXT)
