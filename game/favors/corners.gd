extends Favor
## The whole town's got a secret, and nobody in it can keep one.

const LOT := Vector3(36.6, 0, 21.4)
const BED := Vector3(51.5, 0.6, 5.6)


func _init() -> void:
	done_ = "Didn't notice a thing. Not one thing"
	steps = [
		{"goal": "Ask Doris why she's standing like that", "at": "@Doris", "do": _doris},
		{"at": ["@Bev", "@Walt", "@Gil"], "goals": {"@Bev": "Ask Bev about the napkins", "@Walt": "Ask Walt what he's doing to the ice machine", "@Gil": "Ask Gil why he's under his stand"}, "do": _cover},
		{"goal": "Follow the whispering", "at": "f_lesson", "dark": true, "wait": "They're all up to something. They'll be worse at hiding it after dark", "do": _lesson},
		{"goal": "Go to your room. Act natural", "at": "f_corners", "later": true, "wait": "You didn't see anything. You're to go on not seeing it till tomorrow", "do": _bed}]


func opens() -> bool: return G.day > 6 and Favors.ALL.keys().filter(func(k: String) -> bool: return k != key and not all.of(k).brief and all.of(k).over()).size() > 3


func guests(extra: Dictionary) -> void:
	if n() != 2 or waiting(): return
	for q: Array in [["Doris", [35.2, 20.8, 80]], ["Walt", [35.4, 22.2, 110]], ["Bev", [36.4, 19.6, 0]], ["Gil", [38.0, 20.4, 290]], ["June", [38.3, 21.7, 270]], ["Pim", [37.4, 19.7, 340]]]: if not extra.has(q[0]): extra[q[0]] = q[1]


func dress() -> void:
	if n() == 2 and not waiting(): add("f_lesson", LOT, 0, {}, "f_lesson", "A parking lot, acting natural")
	if n() == 3 and not waiting(): add("f_corners", BED, 0, {}, "f_corners", "Your bed")
	if over(): add("f_corners", BED, 0)


func _doris(id: String) -> void:
	await g.talk([["Doris", "I'm one sheet short, dear."], ["You", "Which one?"], ["Doris", "No, I'm not. Who said that? I've never been short in my life."], "She's got her back to the dryer, and both arms out, like somebody keeping a very small goal.",
		["Doris", "You go and have a nice away."]])
	got(id)
	g.bark("(A nice AWAY?)")


func _cover(id: String) -> void:
	await g.talk({"@Bev": ["Every fork on the counter's been tucked into its own napkin. They've got corners. One of them's being held shut with a toothpick.", ["Bev", "That's how they do it in Paris, hon."], ["You", "Have you been to Paris?"], ["Bev", "...There's one in Texas."]],
		"@Walt": ["The ice machine's got a tarp on. It's been tucked in, all around, very tightly, and it's come out again, all around.", ["Walt", "It was cold."], ["You", "It's an ICE machine."], ["Walt", "Then it'd know."]],
		"@Gil": ["There's a sign up. AT LUNCH. There's a leg sticking out from under the stand, and next to it there's most of a pillowcase.", ["Gil", "I'm not here. I'm at LUNCH."], ["You", "What are you having?"], ["Gil", "...A pillowcase."]]}[id])
	if got(id): g.bark("(Pim's just gone by and said \"No comment\". Nobody'd asked.)")


func _lesson(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(LOT, 5.0, ["Doris", "Walt", "Bev", "Gil", "June", "Pim", "Cal"])
	g.put_you(LOT + Vector3(1.4, 0, 3.6), 200.0)
	park(LOT + Vector3(-0.2, 0, 4.4), 20)
	g.cam(LOT + Vector3(0.4, 0.2, 1.2), 6.2)
	await g.ui.fade(0.0, 0.4)
	await g.talk(["They're all out here in the dark, around one mattress. Nobody's brought a light. They've brought June.", ["June", "Again. And this time nobody lie down on it."], ["Walt", "It's in. I've got it in. It's in. ...It's out."],
		["Bev", "How's it DONE? I've watched it a hundred times. There's a sort of a flick, and then it's just FLAT."], ["Gil", "It's the hands. You'd have to buy the hands."], ["Doris", "I can wash them, and I can dry them. I've never been any use to anybody once they're lying down."]])
	Sound.play("squeak", -6.0)
	await g.talk(["That was your cart.", "Everybody freezes. It's six people and a mattress, pretending to be a parking lot."])
	for w: String in ["Doris", "Walt", "Bev", "Gil", "June", "Pim"]:
		var b := g.body(w) as Person
		if b: b.turn(b.rotation.y + PI)
	var i := await g.ask("You", "(Whatever this is, you're not supposed to see it.)", ["Admire the moon. Loudly.", "Say good evening to the parking lot.", "Notice a towel that needs folding."])
	await g.talk([["\"What a MOON,\" you say. There isn't one.", "\"Good evening,\" you say. \"Evening,\" says the parking lot, in Walt's voice, and somebody steps on his foot.", "There's always a towel that needs folding. It's the best excuse in the business."][i],
		"You get a clean towel off the cart. You lay it on the lid, with your back to them. You do a corner. You do it as if nobody in the world was looking, very, very slowly."])
	await g.play(Show.new({}))
	await g.talk([["You", "(To the towel.) Long side first. Then you just let it think it was its own idea."], "You don't look around. You can hear a pencil.", "All the way back to the lobby, you don't look around. It's the hardest thing you've done all day."])
	g.cam_back()
	got(id, {"said": i})


func _bed(id: String) -> void:
	g.cam(BED + Vector3(0.2, 0, 0.4), 3.6)
	await g.talk(["Somebody's made your bed.", "You make everybody's. Yours, you get out of in the morning, and it waits."])
	await g.talk(["One corner's got a crease in it that you could slice cheese on. That's Doris. One's got a fork in it.", "One's been done with two screws and a piece of wood. It's not coming out again. It's not coming out ever.", "One's got a price on, crossed out, and FREE, crossed out, and then just a sort of a heart. One's a drawing of a corner. There's a goose on it.",
		"There's a card on the pillow. \"SEVEN. Points for nerve. J.\"", "You count them. A bed's got four corners. This one's got eleven."])
	g.cam(BED + Vector3(0.1, -0.2, 1.1), 2.6)
	Sound.play("clue", -6.0)
	await g.talk(["Ten of them, you could put a name to.", "The other one's down at the foot. It's as wide as the bed. It's perfect. Somebody did the long side first.", "Somebody must have been watching from further back than the parking lot."])
	Sound.play("chime", -8.0)
	await g.talk(["You try it out. It's too tight, and it's lumpy on both sides, and you've got a fork in your knee.", "You're not going to touch a thing. But who's going to make it like that tomorrow?"])
	g.cam_back()
	g.postcard()
	got(id)


func pressed(id: String) -> bool:
	const AFTER := {"Doris": "Sleep well, dear? No reason. I'm only asking everybody. I'm only asking you.", "Gil": "How's your... weather? In your room? On the left-hand side? Down by the foot?", "Bev": "You haven't seen a fork, have you, hon? No? Good. I mean, that's terrible.", "Walt": "If a person wanted to get OUT of a bed, and it was screwed down, I could bring something over. I'm only saying. As a remark.", "June": "Seven is a very good mark for amateurs. If you'd seen the earlier attempts. Which you didn't."}
	var who := id.trim_prefix("@")
	if not over() or not AFTER.has(who) or who in st().get("told", []) or int(st().day) == all.today(): return false
	G.flags.favors[key].get_or_add("told", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true


## The only bed there is where it's no good being quick. A fold with each press, and then you wait for the slowest of them.
class Show extends Mini:
	const WHO := [["Doris", "b8a0d8", 1.15], ["Bev", "3a8a90", 0.8], ["June", "7a6a48", 1.4], ["Gil", "e8908a", 0.55], ["Walt", "6a5648", 0.42]]
	const SAY := ["Pull it straight. They're watching.", "Long side first.", "Lift. Hold it there. Let them see.", "Tuck.", "And smooth it, as if you'd all the time in the world."]
	const SLIP := ["Too soon! %s has got a thumb in it.", "%s has tucked in a sleeve.", "Wait for %s.", "%s has folded it into a hat."]
	var n := 0
	var at := [0.0, 0.0, 0.0, 0.0, 0.0]
	var said := ""
	var hold := 0.0
	var peek := 0.0

	func own_way() -> bool: return false
	func ready_() -> bool: return at.min() >= n - 0.01
	func auto() -> void: if ready_(): _fold()

	func _fold() -> void:
		if hold > 0.0: return
		if not ready_():
			var i := at.find(at.min())
			at[i] = maxf(0.0, floorf(at[i]))
			said = SLIP[(n + i) % SLIP.size()] % WHO[i][0]
			hold = 0.7
			peek = 1.0
			Sound.play("squeak", -10.0, 0.8)
			return
		n += 1
		said = ""
		Sound.play("rustle", -6.0, 0.8 + n * 0.06)
		if n >= SAY.size(): said = "Nobody breathes."

	func _input(e: InputEvent) -> void:
		if ended or _soon > 0.0 or not pressed(e): return
		get_viewport().set_input_as_handled()
		if n < SAY.size(): _fold()

	func step(dt: float) -> void:
		hold = maxf(0.0, hold - dt)
		peek = maxf(0.0, peek - dt)
		if hold <= 0.0: for i in 5: at[i] = minf(n, at[i] + dt * WHO[i][2] * Settings.by(1.5, 1.1) * (8.0 if robot else 1.0))
		if n >= SAY.size() and ready_(): end(1.0)

	## A corner of a sheet, k folds along: a loose flap that comes in, and up, and under.
	func _corner(c: Vector2, w: float, k: float, col: Color) -> void:
		var f := clampf(k / 5.0, 0.0, 1.0)
		var top := PackedVector2Array([c + Vector2(-w, -w * 0.42), c + Vector2(w * 0.55, -w * 0.42), c + Vector2(w * 0.55, w * 0.1), c + Vector2(-w, w * 0.1)])
		draw_colored_polygon(PackedVector2Array([top[3], top[2], top[2] + Vector2(0, w * 0.34), top[3] + Vector2(0, w * 0.34)]), Color("c8b8a0"))
		draw_colored_polygon(top, col)
		var drop := w * lerpf(0.62, 0.2, f)
		var out := w * lerpf(0.5, 0.0, smoothstep(0.0, 0.8, f))
		var wave := (1.0 - f) * w * 0.09
		var hem := PackedVector2Array([top[3], top[2]])
		for i in 9: hem.append(top[2].lerp(top[3], i / 8.0) + Vector2(out * (1.0 - i / 8.0), drop + sin(i * 1.9 + t * 1.6) * wave))
		draw_colored_polygon(hem, Color("3a7a50"))
		if k > 0.5: draw_line(top[2], top[2] + Vector2(out * 0.6 - w * 0.34 * minf(1.0, k - 0.5), drop * 0.94), col.darkened(0.32), w * 0.02, true)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("120c22"))
		var u := size.y / 800.0
		for i in 60: draw_circle(Vector2(fposmod(i * 271.3, size.x), fposmod(i * 97.7, size.y * 0.34)), 1.0 + i % 3 * 0.6, Color(1, 0.95, 0.85, 0.3 + 0.2 * sin(t + i)))
		draw_rect(Rect2(0, size.y * 0.5, size.x, size.y * 0.5), Color("241a34"))
		for i in 5: # behind you, being a parking lot
			var c := Vector2(size.x * (0.14 + i * 0.18), size.y * 0.42 + (i % 2) * 14.0 * u)
			var col := Color(WHO[i][1])
			var late: bool = at[i] < n - 0.01
			draw_circle(c + Vector2(0, 84 * u), 58 * u, col.darkened(0.35))
			draw_circle(c + Vector2(0, -9 * u), 44 * u, [Color("b8a8d0"), Color("f4f0e8"), Color("241a24"), Color("a86a4a"), Color("6a5a4a")][i]) # hair, and a hat or two
			draw_circle(c + Vector2(0, 5 * u), 35 * u, Color("e0b898").darkened(0.12))
			if i > 2: draw_rect(Rect2(c + Vector2(-42, -30) * u, Vector2(84, 14) * u), Color("3a7a50"))
			for side: float in [-1.0, 1.0]:
				var eye := c + Vector2(side * 14 * u, 4 * u)
				draw_circle(eye, 9 * u, Color("fff8ec"))
				draw_circle(eye + (Vector2(0, 4) if late else Vector2(clampf(size.x / 2 - c.x, -4, 4), 2)) * u, 4.4 * u, Color("241828"))
				if i == 2: draw_arc(eye, 13 * u, 0, TAU, 24, Color("2a1a30"), 2.6 * u, true)
			for side: float in [-1.0, 1.0]: draw_circle(c + Vector2(6 + side * 50, 96) * u, 11 * u, Color("e0b898").darkened(0.12))
			if late: draw_line(c + Vector2(-7, 22) * u, c + Vector2(8, 20) * u, Color("7a3a3a"), 4 * u, true)
			_corner(c + Vector2(6, 92) * u, 46 * u, at[i], Color("efe8f4") if late else Color("fffaf0"))
		_corner(Vector2(size.x * 0.52, size.y * 0.77), 190 * u, float(n), Color("fffdf6"))
		draw_rect(Rect2(size.x / 2 - 400, 26, 800, 88), Color(0.06, 0.03, 0.1, 0.86))
		middle(Vector2(size.x / 2, 62), "One corner, very slowly", 32, UI.PINK, Kit.neon)
		middle(Vector2(size.x / 2, 97), said if said != "" and (hold > 0.0 or n >= SAY.size()) else ("%s for the next bit." % Controls.key("use") if ready_() else "Let them catch up. Don't look around."), 23, UI.AMBER if ready_() else UI.TEXT)
		if n < SAY.size():
			draw_rect(Rect2(size.x / 2 - 400, size.y - 78, 800, 50), Color(0.06, 0.03, 0.1, 0.86))
			middle(Vector2(size.x / 2, size.y - 45), SAY[n], 25, UI.TEXT)
