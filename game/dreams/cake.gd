class_name Cake
extends Dream
## Room 9 again. Reggie's best man at a wedding. The wedding's on top of the cake, and so is the town.

var _t := 0.0
var _lit: Array = [0.0, 0.0, 0.0, 0.0, 0.0] # how long till each candle's alight again. Nothing means that it's alight now
var _said := -1
var _big: Node3D # the pair on the top
var _rings: Chase
const C := Vector2(43, 43)
const R := [37.0, 28.0, 19.0, 9.5] # how wide each storey is
const UP := 3.0
const CANDLES := [15.0, 32.0, 49.0, 66.0, 83.0] # where they are round the first storey


func _init() -> void:
	key = "cake"
	room = 9
	guest = "Reggie"
	called = "Cake City"


func steps() -> Array:
	return [
		{"id": "reggie", "goal": "Find Reggie", "sub": "Follow the cravat.", "at": "@Reggie", "do": _reggie},
		{"id": "candles", "goal": "Blow the candles out", "sub": "All five at once. They're the sort that come back.", "start": _start, "live": _candles, "bot": _next, "arrow": func() -> Vector3: return _next() + Vector3(0, 6.6, 0), "do": _out},
		{"id": "groom", "goal": "Talk to The Groom", "sub": "Second story. He's got cold feet. He's standing in a sorbet.", "at": "@The Groom", "do": _groom},
		{"id": "rings", "goal": "Catch the rings", "sub": "They've rolled off. They're only round. It's not their fault.", "start": _drop, "live": func(dt: float) -> bool: return _rings != null and _rings.tick(dt), "bot": func() -> Vector3: return _rings.nearest() if _rings else you(), "arrow": func() -> Vector3: return (_rings.nearest() if _rings else you()) + Vector3(0, 2.0, 0), "do": _ringed},
		{"id": "speech", "goal": "Go up to the wedding", "sub": "Right at the top. Everybody's waiting.", "at": "@The Bride", "do": _speech},
		{"id": "bed", "goal": "Make the bed", "sub": "The honeymoon suite. It's marzipan.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(92, 92, "f4e8dc", 15, "a088a8", 0.48, {"bg": Color("142a48"), "sun": Color("ffb890"), "se": 0.9, "rot": Vector3(-28, 64, 0), "sat": 1.12}, "cake", 18.0)
	p.beyond = false
	p.low = -3.0
	p.cliff = Color("fff2e6")
	p.cliff_p = 15
	p.spots = {"in": Vector3(82, 0, 84)}
	p.raise(0, 0, 92, 92, 0.0, Color("5a7a50"), 6)
	for i in 4: p.mound(C.x, C.y, R[i], UP * (i + 1), Color(["fff4ea", "ffeef0", "fff8e8", "fffaf4"][i]), 15)
	# up the sides that face us: right, left, right, left
	for i in 4:
		var off: float = [10.0, 8.0, 4.0, 2.0][i]
		var edge := int(sqrt(R[i] * R[i] - off * off))
		for j in 7:
			var h := UP * (i + 1) - 0.42 - j * 0.42
			if i % 2 == 0: p.raise(int(C.x + off) - 2, int(C.y) + edge + j, 5, 1, h, Color("ffc0cc" if j % 2 else "fff4ea"), 15)
			else: p.raise(int(C.x) + edge + j, int(C.y + off) - 2, 1, 5, h, Color("ffc0cc" if j % 2 else "fff4ea"), 15)
	for i in 4: # icing, all round where it shows
		var n := int(R[i] * 0.95)
		for j in n:
			var a := -0.75 + j * (3.05 / n)
			var q: Vector2 = C + Vector2.from_angle(a) * (R[i] - 0.1)
			var up: float = p.floor_at(Vector3(C.x + cos(a) * (R[i] + 1.4), 0, C.y + sin(a) * (R[i] + 1.4)))
			if up > UP * i + 0.2: continue
			var m := add("d_swag", q.x, q.y, 90.0 - rad_to_deg(a), {"w": 3.05 * R[i] / n + 0.3}, {})
			m.position = Vector3(q.x, UP * (i + 1), q.y)
	who("Reggie", 72.4, 82.0, 30)
	being("The Groom", 60.4, 57.0, 50, 1.2); add("d_basket", 62.0, 58.6, 0, {"n": 2}, {})
	being("The Bride", 45.0, 45.6, 45, 1.2)
	_big = add("d_rings", C.x - 0.5, C.y - 4.0, 0, {}, {"solid": true})
	for i in 5:
		var q := _candle(i)
		add("d_bigcandle", q.x, q.z, 0, {"n": i}, {"id": "candle%d" % i, "name": "A candle", "solid": true, "look": "It'd do a family of four for the whole of a power cut. It's vanilla."})
		add("d_flame", q.x, q.z, 0, {}, {"id": "flame%d" % i, "name": "The flame"}); node("flame%d" % i).position.y = q.y + 4.7
	var here: Array[Vector2] = []
	for i in 30: # everybody's come, and nobody's on the stairs or up against a candle
		var a := 0.1 + fmod(i * 0.61, 1.5)
		var r: float = [23.5, 14.0, 33.0][i % 3]
		var q := C + Vector2.from_angle(a) * r
		if range(5).any(func(k: int) -> bool: return Vector2(_candle(k).x, _candle(k).z).distance_to(q) < 2.6): continue
		if absf(fposmod(p.floor_at(Vector3(q.x, 0, q.y)) + 0.5, UP) - 0.5) > 0.05: continue
		if here.any(func(at_: Vector2) -> bool: return at_.distance_to(q) < 3.2): continue
		here.append(q)
		if q.distance_to(Vector2(60.4, 57)) > 4.0: add("d_choux", q.x, q.y, 45, {}, {"s": 1.0 + (i % 3) * 0.2})
	for i in 6: add("d_choux", C.x + 3.0 + i * 1.0 - (3.0 if i > 2 else 0.0), C.y + (6.6 if i < 3 else 5.0), 200, {}, {"s": 0.9})
	for i in 12:
		var a := -0.6 + i * 0.25
		var q := C + Vector2.from_angle(a) * 41.4
		if q.x < 91 and q.y < 91 and q.distance_to(Vector2(53, 82)) > 6.0: add("lamppost", q.x, q.y, 0, {}, {"solid": true})
	for i in 9: add("pine", [88, 86, 66, 58, 89, 12, 6, 88, 80][i], [70, 60, 89, 88, 90, 86, 80, 12, 6][i], i * 40, {"n": i % 3}, {"solid": true, "s": 1.3})
	for i in 7: add("d_cakeslice", [78, 84, 70, 30, 22, 82, 87][i], [76, 78, 87, 88, 84, 24.4, 40][i], i * 50, {}, {"solid": true, "s": 1.2})
	bed(50.0, 39.4, 0, "ffb0c0", true)
	sock(16.0, 88.4)
	_lit = [0.0, 0.0, 0.0, 0.0, 0.0]
	_said = -1
	lines = {"@Reggie": [[["Reggie", "I have a speech in every pocket. I don't care for any of them."]]], "@The Groom": [[["The Groom", "Is it me, or is it melting in here?"]]], "@The Bride": [[["The Bride", "Is he coming? Is he still hard? They go so quickly, in the warm."]]]}
	fixes = {"@The Groom": {"duster": [["The Groom", "That's powdered sugar. That's my shoulders."]], "iron": [["The Groom", "NO HEAT! NO HEAT!"]]}, "@Reggie": {"iron": [["Reggie", "The cravat, if you'd be so kind. And we won't mention it."]]}}


func _candle(i: int) -> Vector3:
	var q := C + Vector2.from_angle(deg_to_rad(CANDLES[i])) * 32.6
	return Vector3(q.x, UP, q.y)


func after(id: String) -> void:
	match id:
		"cake_candles":
			for i in 5: node("flame%d" % i).visible = false
		"cake_speech":
			for i in 5: node("flame%d" % i).visible = true # they're the sort that come back
			node("bed").visible = true
			var n := node("@The Groom")
			n.position = Vector3(43.4, UP * 4, 46.4)
			p.things["@The Groom"].at = n.position
			var f: Person = p.folk["Reggie"]
			f.position = Vector3(47.6, UP * 4, 46.0)
			p.things["@Reggie"].at = f.position


func tick(dt: float) -> void:
	_t += dt
	for i in 5:
		var f := node("flame%d" % i)
		if f and f.visible: f.scale = Vector3(1.0 + sin(_t * 9.0 + i) * 0.06, 1.0 + sin(_t * 7.0 + i * 2) * 0.12, 1.0)


func _start() -> void: _said = -1


## The next one to do: the nearest that's alight.
func _next() -> Vector3:
	var best := INF
	var out := you()
	for i in 5:
		if _lit[i] > 0.0: continue
		var q := _candle(i)
		q += (you() * Vector3(1, 0, 1) - q * Vector3(1, 0, 1)).normalized() * 1.5
		var d := (q * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1))
		if d < best:
			best = d
			out = q
	return out * Vector3(1, 0, 1)


func _candles(dt: float) -> bool:
	var left := 0
	for i in 5:
		var f := node("flame%d" % i)
		if _lit[i] > 0.0:
			_lit[i] -= dt
			if _lit[i] <= 0.0:
				f.visible = true
				Sound.play("pop", -6.0, 0.8)
			elif _lit[i] < 3.0: f.visible = fmod(_lit[i], 0.5) < 0.12 # it's thinking about it
		elif (_candle(i) * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 2.5:
			_lit[i] = 34.0 if Settings.easy else 21.0
			f.visible = false
			Sound.play("whoosh", -2.0, 1.2)
			g.bark(["Pffff.", "You blew. It's gone. It's looking at you.", "Phoo.", "That one took a swing at your eyebrows.", "Hff."][i])
		if _lit[i] <= 0.0: left += 1
	if left != _said:
		_said = left
		g.ui.goal("Blow the candles out", "All five at once. They're the sort that come back.  %d\u00a0to\u00a0go" % left)
	return left == 0


func _reggie(_id: String) -> void:
	g.cam(Vector3(48, 8, 50), 72.0)
	await g.talk(["Room 9 smells of almonds.", "There's a streetlamp by the bed. It's marzipan. There's a street, and another street on top of it, four stories of them, and people going home in hats. They're buns."])
	g.cam_back()
	await g.talk([["Reggie", "Black tie, I see. How brave, to do it %s." % ("with an apron" if G.looks.has("apron") else "with a mop")], ["You", "Whose wedding is it?"], ["Reggie", "I haven't the faintest idea. I'm best man."], ["Reggie", "I'm always best man. Eleven times. I have a gift for it. One stands very straight, one loses the rings, one finds the rings, there's laughter."],
		["You", "And then?"], ["Reggie", "And then one gets one's coat."], ["Reggie", "But there's a difficulty. Someone's put candles on it. It isn't a birthday. They're melting the first floor, and there's a family living there."]])


func _out(_id: String) -> void:
	Sound.play("cheer", -4.0)
	await g.talk(["Pfff. All five. There's a second when nobody dares move, in case they've noticed.", "They've noticed. They stay out. They're impressed.", ["Reggie", "(from below) Did you make a wish?"], ["You", "I wished they'd stay out."], ["Reggie", "(from below) How practical."], "There's icing around the bottom of the last one. HAPPY, it says. The rest of it's melted."])


func _groom(_id: String) -> void:
	await g.talk([["The Groom", "I can't do it. I've got cold feet."], ["You", "You're standing in a sorbet."], ["The Groom", "I'm sugar! It's the only thing keeping me up!"], ["The Groom", "What if I'm only decoration? I've been on top of this for years. We've been side by side. Looking straight ahead. I've never even seen her face. We've got the same base."], ["The Groom", "And who lit those candles? We said no candles! We said it twice! They said, \"They aren't for you.\""]])
	var i := await g.ask("You", "He's sweating. It's syrup.", ["\"Turn around and look, then.\"", "\"She's just asked how you're holding up.\"", "\"Everybody's only decoration. It's a lovely cake.\""])
	await g.talk([["The Groom", ["Just... turn around? You can do that?", "She asked about me?", "...That's the nicest thing anybody's said to me on a plinth."][i]], ["The Groom", "Right. Right. Tell Reggie I'm coming up. Has he got the rings?"], "Something goes \"ting\". Something else goes \"ting\". It's the noise of two rings, going down a flight of stairs."])


func _drop() -> void:
	if _rings and not _rings.left.is_empty() and is_instance_valid(_rings.left[0][0]): return
	_rings = Chase.on(g, "Catch the rings", [Vector3(52, 0, 63.6), Vector3(64.6, 0, 48)],
		func(i: int, at_: Vector3) -> Node3D:
			var n := add("d_ring", at_.x, at_.z, i * 90, {}, {"s": 1.1})
			n.position.y = p.floor_at(at_)
			return n,
		["One. It's got YOURS inside it.", "Two. This one's got ALSO YOURS."], 5.0)
	_rings.fly = 0.15


func _ringed(_id: String) -> void:
	await g.talk(["They're warm. They've had a run. So have you. That's most of housekeeping, it turns out.", ["Reggie", "(from below) Have I lost the rings?"], ["You", "I've found them!"], ["Reggie", "(from below) Laughter!"], "The buns laugh. It's lovely. It's a very soft noise."])


func _speech(_id: String) -> void:
	after("cake_speech")
	node("bed").visible = false
	for i in 5: node("flame%d" % i).visible = false
	g.cam(Vector3(45, 13, 45), 17.0)
	if p.folk.has("Reggie"): g.cart_aside(p.folk.Reggie)
	await g.talk(["Everybody's here. The Groom has turned around. So has The Bride. They've been looking at each other for some time.", ["The Bride", "You've got a little spoon-mark on your ear."], ["The Groom", "You've got a dimple. I've been standing next to a dimple."], ["Reggie", "Ahem. If I may. I have a speech."], "He looks in one pocket. He looks in the other. He looks at the two of them.", ["Reggie", "...I seem to have only the one about a goat."]])
	var i := await g.ask("Reggie", "(whispering) You there. In the uniform. What does one actually say?", ["\"Say what you'd want somebody to say.\"", "\"Sit down, Reggie. Stay for the dancing.\"", "\"The goat one. Everybody likes a goat.\""])
	if i == 2: await g.talk([["Reggie", "Very well. There was once a goat, and it stood next to another goat for eleven years, and it never once turned its head."], ["Reggie", "And it was a damn fool."], "That's the whole of it. There isn't a dry bun in the house.", "Near the back, a goat turns its head. Mavis brought it. It's never been to a wedding."])
	else: await g.talk([["Reggie", "I've stood next to a great many people at the very best moment of their lives." if i == 0 else "Stay? One doesn't... nobody's ever... there's never a chair with one's name on."], ["Reggie", "And then I've gone and got my coat." if i == 0 else "There's a chair. It's a macaroon. It's got REGGIE on it, in icing."], ["Reggie", "I believe I'd have liked to be asked to dance." if i == 0 else "I seem to have something in my eye. It's a sprinkle. It's certainly a sprinkle."]])
	Sound.play("win")
	Sound.play("cheer", -4.0)
	g.stage.shake = 0.5
	if _big and g.robot == null:
		var t := _big.create_tween()
		t.tween_property(_big, "rotation:y", _big.rotation.y + TAU * 2.0, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		for k in 6: _big.create_tween().tween_callback(Sound.play.bind("ding", -4.0 - k, [0.7, 0.9, 0.8][k % 3])).set_delay(0.2 + k * 0.55)
	await g.talk(["The bells go. The big rings on the top turn around, and ring. That's what they were for."])
	await _birthday()
	await g.talk(["A bun in a very good hat holds out its hand. It doesn't have a hand. It holds out its cream.", ["Reggie", "Madam. I warn you. I lead."]])
	await _waltz()
	g.cam_back()
	node("bed").visible = true


## He does, too. For about a bar.
func _waltz() -> void:
	if g.robot: return
	var f: Person = p.folk["Reggie"]
	var home := f.position
	var bun := add("d_choux", home.x + 1.3, home.z, 270, {}, {"s": 1.05})
	bun.set_meta("always", true)
	bun.position.y = home.y
	var mid := home + Vector3(2.2, 0, -1.6)
	g.cam(mid + Vector3(0, 0.6, 0), 7.5)
	var t := f.create_tween()
	t.tween_method(func(k: float) -> void:
		var a := PI + k * TAU * 3.0
		var out := Vector3(cos(a), 0, sin(a)) * 0.62
		var go := mid + Vector3(sin(k * TAU) * 1.3, 0, 0)
		f.position = go + out + Vector3.UP * absf(sin(k * PI * 9.0)) * 0.16
		bun.position = go - out + Vector3.UP * absf(cos(k * PI * 9.0)) * (0.16 if k < 0.35 else 0.4)
		f.rotation.y = atan2(-out.x, -out.z)
		bun.rotation.y = atan2(out.x, out.z), 0.0, 1.0, 5.4)
	await t.finished
	f.position = home
	p.things["@Reggie"].at = home
	await g.talk([["Reggie", "Madam. I appear to be being led."]])


## Who were the candles for?
func _birthday() -> void:
	g.cam(Vector3(58, 2, 58), 44.0)
	_dim(true)
	await g.wait(0.6 if g.robot == null else 0.0)
	for i in 5:
		node("flame%d" % i).visible = true
		Sound.play("pop", -2.0, 0.7 + i * 0.1)
		if g.robot == null: await g.wait(0.45)
	await g.talk(["Down on the first floor, one at a time, the candles come back.", "And all the buns turn around, every one, on all four floors. They aren't looking at The Bride. They aren't looking at The Groom."])
	g.cam(Vector3(45, 13, 45), 17.0)
	await g.talk([["Reggie", "Is there something behind me?"], ["The Bride", "HAPPY BIRTHDAY, REGGIE."], ["Reggie", "...Who told you? I've never told a soul. One doesn't like to make it about oneself. I say it's in the spring, and change the subject."], ["You", "It's your dream, Reggie."], ["Reggie", "So it is. ...I must have said it in my sleep."], ["You", "Go on, then. You have to blow."]])
	g.cam(Vector3(58, 2, 58), 44.0)
	Sound.play("whoosh", 2.0, 0.6)
	g.stage.shake = 0.8
	for i in 5: node("flame%d" % i).visible = false
	await g.talk(["He gets all five, from the top of a cake. He gets two of the streetlamps, and somebody's hat."])
	g.cam(Vector3(45, 13, 45), 17.0)
	await g.talk([["You", "Did you make a wish?"], ["Reggie", "I wished they'd come back."]])
	g.cam(Vector3(58, 2, 58), 44.0)
	for i in 5:
		node("flame%d" % i).visible = true
		Sound.play("pop", 0.0, 0.9 + i * 0.12)
	Sound.play("cheer", 0.0)
	await g.wait(1.6 if g.robot == null else 0.0)
	_dim(false)
	g.cam(Vector3(45, 13, 45), 17.0)


## Somebody's found the switch.
func _dim(down: bool) -> void:
	p.glow = 0.13 if down else 0.48
	p.light["se"] = 0.12 if down else 0.9
	g.stage.relight()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
