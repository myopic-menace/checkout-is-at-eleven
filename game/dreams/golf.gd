class_name Golf
extends Dream
## Room 5 again. Lou's mountain golf. The ball goes where it's hit, away from whoever's hitting it.

var _t := 0.0
var _v := Vector3.ZERO
var _from := Vector3.ZERO # where it was hit from, for when it goes in the water
var _dots: Array = []
var _ball: Node3D # the middle of it
var _sails: Node3D
var _hits := 0
var _planning := false # choosing how to hit it
var _through := false
var _wet := 0 # how many the fish has had to give back, on this hole
var _club := 0 # out of the bag on your cart: an iron, a mop, or the vacuum on blow
## Every hole: where the ball starts, where the cup is, and a way through, if there is one: [the way in, how wide, where it comes out, which way].
const HOLES := [[Vector3(80, 0, 52), Vector3(54, 0, 55), []], [Vector3(46, 0, 50), Vector3(18, 0, 24), [Vector3(27, 0, 44.4), 1.7, Vector3(27, 0, 33.0), Vector3(-2, 0, -5)]], [Vector3(34, 0, 17), Vector3(84, 0, 19), [Vector3(56, 0, 17.2), 2.4, Vector3(77, 0, 23), Vector3(3, 0, 1)]]]


const BIG := Vector3(72.6, 0, 27.6) # a foot short of it
const TOE := Vector3(71.4, -1.6, 32.0)


func _init() -> void:
	key = "golf"
	room = 5
	guest = "Lou"
	called = "Mountain Golf"


func steps() -> Array:
	return [
		{"id": "lou", "goal": "Find Lou", "sub": "By the first tee. She's got a badge on, and one glove.", "at": "@Lou", "do": _lou},
		{"id": "one", "goal": "The first hole", "sub": "It goes the way you're not. Stand behind it.", "start": _tee.bind(0), "at": "ball", "verb": "Hit it", "stay": true, "do": _hit},
		{"id": "two", "goal": "The second hole", "sub": "Through the windmill. Mind the sails.", "start": _tee.bind(1), "at": "ball", "verb": "Hit it", "stay": true, "do": _hit},
		{"id": "three", "goal": "The third hole", "sub": "Into the volcano. You read that right.", "start": _tee.bind(2), "at": "ball", "verb": "Hit it", "stay": true, "do": _hit},
		{"id": "thru", "goal": "Let them play through", "sub": "Somebody's shouted \"FORE\". It was a long way off, and a long time ago.", "start": _fore, "at": "big", "verb": "Have a look", "do": _thru},
		{"id": "last", "goal": "Find Lou", "sub": "She's at the last hole. She's gone quiet.", "at": "@Lou", "do": _last},
		{"id": "bed", "goal": "Make the bed", "sub": "In the clubhouse. There isn't a clubhouse. There's a bed.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(98, 66, "3e6a3c", 6, "8088b0", 0.45, {"bg": Color("122844"), "sun": Color("ffbc80"), "se": 0.9, "rot": Vector3(-28, 62, 0), "sat": 1.16}, "golf", 17.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 1}], ["pine", {"n": 2}]]
	p.spots = {"in": Vector3(88, 0, 58)}
	for q: Array in [[80, 52, 7], [68, 53, 8], [54, 55, 8], [46, 50, 6], [36, 48, 7], [27, 46, 6], [27, 31, 5], [18, 24, 8], [34, 17, 7], [46, 18, 7], [55, 20, 5], [77, 23, 6], [84, 19, 7]]: p.mound(q[0], q[1], q[2], 0.0, Color("6aa84a"), 6)
	for q: Array in [[54, 55, 4], [18, 24, 4], [84, 19, 4]]: p.mound(q[0], q[1], q[2], 0.0, Color("8ac85a"), 6)
	pond(67, 59.5, 6, 3, "3a78a8"); pond(41, 56.5, 4, 3, "3a78a8"); pond(8, 34, 5, 4, "3a78a8"); pond(44, 8.5, 6, 3, "3a78a8"); pond(90, 33, 5, 4, "3a78a8")
	for q: Array in [[60, 48, 2.6], [12, 17, 2.4], [40, 25, 2.6], [88, 13, 2.2]]: p.mound(q[0], q[1], q[2], 0.0, Color("ecd49a"), 12)
	add("d_mill", 27, 40.0, 0, {}, {"id": "mill", "name": "The windmill", "solid": true, "look": "There's a mouse hole in it as big as a door. It's got a very small WELCOME mat."}); p.things["mill"].reach = 5.0
	_sails = add("d_sails", 27, 43.2, 0, {}, {}); _sails.position.y = 7.2
	for i in 5:
		add("hedge", 23.0 - i * 2.0, 40.0, 0, {}, {"solid": true})
		add("hedge", 31.0 + i * 2.0, 40.0, 0, {}, {"solid": true})
	add("d_volcano", 58, 10.0, 0, {}, {"id": "volcano", "name": "The volcano", "solid": true, "look": "PAR 11, it says. It's got a sign up. DO NOT FEED."}); p.things["volcano"].reach = 7.0
	add("d_ajar", 56.0, 15.8, 0, {"c": "ff8a4a"}, {"s": 1.5}) # a cave, with a glow in it
	add("d_castle", 10.0, 8.0, 0, {}, {"id": "castle", "name": "The castle", "solid": true, "look": "Somebody small is in the top window, holding up a card. It says QUIET PLEASE."}); p.things["castle"].reach = 6.0
	add("d_club", 91.6, 47.0, 0, {}, {}); add("d_club", 40.0, 11.4, 40, {}, {})
	for i in 3: p.mound(HOLES[i][1].x, HOLES[i][1].z, 1.9, 0.0, Color("8ac85a"), 15) # no grass growing up through it
	for i in 3: add("d_golfhole", HOLES[i][1].x, HOLES[i][1].z, 0, {"n": i + 1}, {})
	add("d_golfball", 80, 52, 0, {}, {"id": "ball", "name": "The ball", "free": true}); p.things["ball"].reach = 1.5
	var skin := MeshInstance3D.new() # it turns about its middle, not about where it's touching the ground
	skin.mesh = node("ball").mesh
	skin.material_override = node("ball").material_override
	skin.position.y = -0.55
	_ball = Node3D.new()
	_ball.position.y = 0.55
	_ball.add_child(skin)
	node("ball").add_child(_ball)
	node("ball").mesh = null
	_dots = []
	for i in 12: _dots.append(add("d_spotdot", 0, 0, 0, {}, {}))
	who("Lou", 76.4, 48.8, 30)
	for i in 34:
		var x := 3.0 + fmod(i * 27.7, 92.0)
		var z := 3.0 + fmod(i * 19.1, 60.0)
		if p.ground_c(x, z) and Vector2(x, z).distance_to(Vector2(88, 58)) > 6.0 and Vector2(x, z).distance_to(Vector2(58, 10)) > 9.5 and Vector2(x, z).distance_to(Vector2(66, 34)) > 13.0 and Vector2(x, z).distance_to(Vector2(27, 40)) > 6.0 and absf(z - 40.0) > 2.0: add("pine", x, z, i * 40, {"n": i % 3}, {"solid": true, "s": 1.0 + (i % 4) * 0.16})
	add("d_footdip", 64.0, 35.0, 0, {}, {"id": "dip", "name": "A bunker", "free": true, "look": "No sand in it. It's a funny shape for a bunker."}); p.things["dip"].reach = 4.0
	add("d_golfball", BIG.x, BIG.z, 40, {}, {"s": 5.0, "id": "big", "name": "Somebody's ball", "look": "It's as big as a shed. It's still warm from being hit."}); p.things["big"].reach = 5.0
	node("big").visible = false
	p.things["big"].at = Vector3(0, -40, 0)
	for i in 7: add("lamppost", [92, 74, 60, 40, 14, 42, 74][i], [54, 45, 62, 42, 48, 28, 28][i], 0, {}, {"solid": true})
	bed(90.0, 26.4, 200, "4a8a4a", true)
	sock(94.0, 40.0)
	_through = false
	_hits = 0
	_v = Vector3.ZERO
	lines = {"@Lou": [[["Lou", "Keep your head down. Keep your eye on it. If it looks back, that's a bird."]]], "ball": ["It's got your name on it. It's got everybody's."]}
	fixes = {"@Lou": {"duster": [["Lou", "That's a nine iron if I ever saw one."]]}, "ball": {"vacuum": ["Pock. It's stuck on the end. You've made a very bad lollipop."]}}


func _hole() -> int: return {"golf_one": 0, "golf_two": 1, "golf_three": 2}.get(s.now.get("id", ""), -1)


func after(id: String) -> void:
	match id:
		"golf_one": _lou_to(39.0, 45.0)
		"golf_two": _lou_to(37.0, 21.4)
		"golf_three":
			_lou_to(80.0, 25.4)
			node("ball").visible = false
			p.things["ball"].at = Vector3(0, -40, 0)
		"golf_thru": _big_at(TOE)
		"golf_last": node("bed").visible = true


func _lou_to(x: float, z: float) -> void:
	var f: Person = p.folk["Lou"]
	f.position = Vector3(x, 0, z)
	p.things["@Lou"].at = f.position


func _big_at(to: Vector3) -> void:
	node("big").visible = true
	node("big").position = to
	p.things["big"].at = Vector3(to.x, 0, to.z)


## Somebody a good deal bigger is on the hole behind.
func _fore() -> void:
	var b := node("big")
	b.visible = true
	b.position = Vector3(-30, 40, 30)
	if g.robot:
		_big_at(BIG)
		return
	g.busy += 1
	g.cam(Vector3(60, 0, 30), 46.0)
	Sound.play("boom", -8.0, 0.6)
	await g.wait(0.8)
	var from := b.position
	for hop: Array in [[Vector3(22, 0, 30), 8.0, 1.0], [Vector3(47, 0, 33), 13.0, 1.1], [Vector3(62, 0, 25), 5.0, 0.8], [BIG, 0.0, 1.6]]:
		var t := b.create_tween()
		t.tween_method(func(k: float) -> void:
			b.position = from.lerp(hop[0], k if hop[1] > 0.0 else 1.0 - pow(1.0 - k, 2.5)) + Vector3(0, sin(k * PI) * hop[1], 0)
			b.rotation.z = -b.position.x * 0.36, 0.0, 1.0, hop[2])
		await t.finished
		from = hop[0]
		if hop[1] > 0.0:
			Sound.play("thud", 0.0, 0.7)
			g.stage.shake = 0.9
	_big_at(BIG)
	g.bark("\"...fore,\" says somebody, a very long way off.")
	await g.wait(1.4)
	g.cam_back()
	g.busy -= 1


func _put(at_: Vector3) -> void:
	node("ball").position = at_
	p.things["ball"].at = at_


func _tee(i: int) -> void:
	_hits = 0
	_club = 0
	_wet = 0
	_through = false
	_v = Vector3.ZERO
	_put(HOLES[i][0])


func tick(dt: float) -> void:
	_t += dt
	if _sails: _sails.rotation.z = _t * (0.7 if Settings.easy else 1.0)
	var i := _hole()
	var b := node("ball")
	if _planning: return
	var near_ := i >= 0 and g.busy == 0 and (b.position - you()).length() < 2.4
	var way := ((b.position - you()) * Vector3(1, 0, 1)).normalized()
	for k in _dots.size():
		_dots[k].visible = near_
		_dots[k].scale = Vector3.ONE
		if near_ and k < 7: _dots[k].position = b.position + way * (1.3 + k * 0.9)
		elif k >= 7: _dots[k].visible = false


## Where it'd go, if it was hit like that: the dots run along the way, and the last one's where it'd stop. The mill's sails are your own lookout.
func _plan(way: Vector3, k: float, turn: float) -> void:
	var at_ := node("ball").position
	var v := way.rotated(Vector3.UP, -turn) * _hard(k)
	var line: Array = [at_]
	var far := 0.0
	var hole: Array = HOLES[_hole()]
	for q in 400:
		var to := at_ + v / 45.0
		if p.hits(Vector3(to.x, 0, at_.z), 0.45): v.x *= -0.7
		if p.hits(Vector3(at_.x, 0, to.z), 0.45):
			if not hole[2].is_empty() and not _through and absf(at_.x - hole[2][0].x) < hole[2][1] and at_.z > hole[2][0].z - 2.6 and v.z < 0.0: break # in it goes
			v.z *= -0.7
		v = v.rotated(Vector3.UP, _curl(v) / 45.0)
		at_ += v / 45.0
		far += v.length() / 45.0
		line.append(at_)
		if p.floor_at(at_) < -0.1: break # plop
		var left: Vector3 = (hole[1] - at_) * Vector3(1, 0, 1)
		if left.length() < 1.25 and v.length() < 10.0: break
		v *= exp(-(1.0 if p.ground_c(at_.x, at_.z) == false else 2.0) * 0.75 / 45.0)
		if v.length() < 0.35: break
	var some := [1.0, 1.0, 0.7, 0.45][Settings.level] as float # the trickier it is, the less you're told
	var gone := 0.0
	var next := 0
	for q in range(1, line.size()):
		gone += line[q].distance_to(line[q - 1])
		while next < 12 and gone >= far * some * (next + 1) / 12.0 - 0.01:
			_dots[next].position = Vector3(line[q].x, node("ball").position.y, line[q].z)
			_dots[next].scale = Vector3.ONE * (2.1 if next == 11 and some == 1.0 else 1.0)
			_dots[next].visible = true
			next += 1
	for q in range(next, 12): _dots[q].visible = false


func _lou(_id: String) -> void:
	g.cam(Vector3(46, 4, 30), 58.0)
	await g.talk(["Room 5 has had its carpet mown.", "It's a golf course. It's the whole valley, and there's a windmill, and a castle, and a volcano that's got a flag in it."])
	g.cam_back()
	await g.talk([["Lou", "Morning. You're my caddy, I'm told."], ["You", "You're not a guest."], ["Lou", "I was up on the ridge all night. Maureen said take five, and I took it literally. I took Room 5."], ["Lou", "I only came in to follow the tracks. They go right through here. And then I thought, well. Nice morning. One round."],
		["Lou", "You hit it, I'll do the wise silence. It goes the opposite way from you, so stand behind it. Look where it'd end up, first. Take as long as you like. It's only a ball."],
		["Lou", "And mind that bunker. It's a funny shape for one. There's never been any sand in it. I rake it anyway."]])


## The bag's only got what's on the cart in it. Asked once a hole.
func _bag() -> void:
	var i := _hole()
	_club = await g.ask("Lou", ["Clubs are in your cart. Well. What HAVE you got in your cart?", "It's a long one, this, with a door in it. What are you using?", "Last hole. What does a person use on a volcano?"][i], ["The iron. It's an iron.", "The mop.", "The vacuum, on blow."])
	await g.talk([[["Lou", ["Can't argue with that. It's got steam.", "Good and straight. Crisp, even.", "It'll go in hot and come out pressed."][i]]],
		[["Lou", ["You'll get a curl on it with that. It comes around to the left. You'll also get a very clean ball.", "It'll come around to the left, mind. It'll come around to the left and it'll squeak.", "I've never seen that done. I'm going to stand a bit further off."][i]]],
		[["Lou", ["That's not in the rules. It's not NOT in the rules. It'll go a long way.", "Mind the mill. You'll have it going backward.", "At a VOLCANO? Go on, then. I want to see who blinks."][i]]]][_club])


## How fast it goes off, and how much it comes around. The dots know too.
func _hard(k: float) -> float: return 4.0 + k * (27.0 if _club == 2 else 19.0)


func _curl(v: Vector3) -> float: return 0.42 * clampf(v.length() / 6.0, 0.0, 1.0) if _club == 1 else 0.0


## Whether the mill's door has a sail across it.
func _shut() -> bool: return absf(fposmod(_sails.rotation.z + PI / 4, PI / 2) - PI / 4) < 0.26


func _hit(_id: String) -> void:
	var i := _hole()
	if _hits == 0: await _bag()
	if g.robot: _club = 0 # it asks, but it only knows how to use an iron
	var hole: Array = HOLES[i]
	var b := node("ball")
	var way := ((b.position - you()) * Vector3(1, 0, 1)).normalized()
	var power := 0.0
	if g.robot:
		var aim := _aim(i)
		way = ((aim - b.position) * Vector3(1, 0, 1)).normalized()
		power = clampf(((aim - b.position).length() * 1.2 - 3.0) / 19.0, 0.0, 1.0)
	else:
		var swing := Small.Swing.new({"head": ["The first", "The second", "The third"][i], "show": func(k: float, turn: float) -> void: _plan(way, k, turn)})
		_planning = true
		g.cam(b, 30.0)
		power = await g.play(swing)
		way = way.rotated(Vector3.UP, -swing.turn)
		_planning = false
		if swing.robot: # you'd rather skip it, so somebody who can play has a go
			_club = 0
			var aim := _aim(i)
			way = ((aim - b.position) * Vector3(1, 0, 1)).normalized()
			power = clampf(((aim - b.position).length() * 1.2 - 3.0) / 19.0, 0.0, 1.0)
	_hits += 1
	_from = b.position
	g.you.pose = "stand"
	Sound.play("bonk", -4.0, 1.5 - _club * 0.35)
	if _club == 2: Sound.play("whoosh", -4.0)
	await _roll(way * _hard(power), i)
	if (b.position * Vector3(1, 0, 1)).distance_to(hole[1]) < 0.4: await _in(i)
	elif not _reachable(b.position):
		g.bark("It's right in the bushes. The bushes hand it back.")
		_put(_from)


## Whether somebody could walk up to it.
func _reachable(at_: Vector3) -> bool:
	var way := p.path(you(), at_)
	return not way.is_empty() and way[-1].distance_to(at_ * Vector3(1, 0, 1)) < 1.2


## Where a robot would hit it to: as far along the way there as can be seen.
func _aim(i: int) -> Vector3:
	var hole: Array = HOLES[i]
	var to: Vector3 = hole[1] if hole[2].is_empty() or _through else hole[2][0] - Vector3(0, 0, 1.6)
	var b := node("ball").position * Vector3(1, 0, 1)
	var way := p.path(b, to)
	var best := to
	for q in way:
		var ok := true
		for k in 18:
			var at_ := b.lerp(q, k / 20.0)
			if p.hits(at_, 0.5) or p.floor_at(at_) < -0.1: ok = false
		if ok: best = q
	return to if b.distance_to(to) < 3.0 else best


func _roll(v: Vector3, i: int) -> void:
	_v = v
	var b := node("ball")
	var hole: Array = HOLES[i]
	g.cam(b, 20.0)
	for k in 1500:
		var dt := 1.0 / 60.0
		if g.robot == null or k % 20 == 0:
			await g.get_tree().process_frame
			if g.robot == null: dt = minf(g.get_process_delta_time(), 0.05)
		for sub in 2: # small steps, or it'd go through a hedge
			var to := b.position + _v * dt * 0.5
			if p.hits(Vector3(to.x, 0, b.position.z), 0.45):
				_v.x *= -0.7
				Sound.play("bonk", -14.0, 1.2)
			if p.hits(Vector3(b.position.x, 0, to.z), 0.45):
				if not hole[2].is_empty() and not _through and absf(b.position.x - hole[2][0].x) < hole[2][1] and b.position.z > hole[2][0].z - 2.6 and _v.z < 0.0:
					if i == 2 or not _shut() or g.robot:
						await _under(i)
						return
					g.bark("Whap, says the windmill.")
				_v.z *= -0.7
				Sound.play("bonk", -14.0, 1.2)
			_v = _v.rotated(Vector3.UP, _curl(_v) * dt * 0.5)
			b.position += _v * dt * 0.5
		var left: Vector3 = (hole[1] - b.position) * Vector3(1, 0, 1)
		if left.length() < 1.25 and _v.length() < 10.0:
			_put(hole[1])
			_v = Vector3.ZERO
			break
		if p.floor_at(b.position) < -0.1:
			Sound.play("splash")
			_wet += 1
			g.bark("Plop. It comes back up. It's got a fish's opinion on it." if _wet < 2 else ["Plop. The fish has had enough. It has a go for you.", "Plop. \"FORE,\" says the fish.", "Plop. The fish asks what you've been doing with your elbow. It shows you."][_wet % 3])
			await g.wait(0.7)
			_put(_from)
			if _wet > 1: _put(_clear(_aim(i), hole[1])) # it's a better shot than you are
			_v = Vector3.ZERO
			break
		var drag := 1.0 if p.ground_c(b.position.x, b.position.z) == false else 2.0 # it's slower off the short grass
		_v *= exp(-dt * 0.75 * drag)
		_ball.rotate(Vector3(_v.z, 0.001, -_v.x).normalized(), _v.length() * dt)
		if _v.length() < 0.35: break
	_put(_clear(b.position * Vector3(1, 0, 1), hole[1]))
	_ball.rotation = Vector3.ZERO
	g.cam_back()


## A club's length, no penalty: it's never left where nobody could stand behind it. Not when it's in, or nearly.
func _clear(at_: Vector3, hole: Vector3) -> Vector3:
	if at_.distance_to(hole) < 1.5 or _roomy(at_): return at_
	for r: float in [0.5, 1.0, 1.5, 2.0, 2.5]:
		for k in 16:
			var to := at_ + Vector3(r, 0, 0).rotated(Vector3.UP, k * TAU / 16)
			if _roomy(to) and not p.hits((to + at_) / 2, 0.2) and _reachable(to): return to
	return at_


## Whether there's room to stand on any side of it.
func _roomy(at_: Vector3) -> bool:
	for k in 8:
		var by := at_ + Vector3(1.3, 0, 0).rotated(Vector3.UP, k * TAU / 8)
		if p.hits(by, 0.36) or p.floor_at(by) < -0.1: return false
	return true


## In at the front, and out at the back.
func _under(i: int) -> void:
	var b := node("ball")
	var hole: Array = HOLES[i]
	_through = true
	b.visible = false
	Sound.play("roll")
	await g.wait(0.7)
	if i == 2:
		g.stage.shake = 1.4
		Sound.play("boom")
		g.cam(Vector3(64, 5, 14), 34.0)
		b.visible = true
		var t := b.create_tween()
		t.tween_method(func(k: float) -> void: b.position = Vector3(58, 8, 10).lerp(hole[2][2], k) + Vector3(0, sin(k * PI) * 9.0, 0), 0.0, 1.0, 1.7 if g.robot == null else 0.01)
		await t.finished
		Sound.play("thud")
		g.bark("BLOOP. It's been returned, medium rare.")
	else: g.bark("Clonk, clonk, clonk, clonk, out. Somebody in there said \"FORE\".")
	b.visible = true
	_put(hole[2][2])
	var before := _from
	_from = hole[2][2]
	await _roll(hole[2][3], i)
	if (b.position * Vector3(1, 0, 1)).distance_to(before) < 0.1: _put(hole[2][2])


func _in(i: int) -> void:
	Sound.play("chime")
	Sound.play("cheer", -8.0)
	g.stage.shake = 0.2
	var said: String = "Hole in one!" if _hits == 1 else "In %d." % _hits
	await g.talk([[["Lou", said + " " + ("I'd retire now, if I were you. I'd frame your arm." if _hits == 1 else "That's under par. I don't know what par is. I've never told anyone." if _hits < 6 else "The course enjoyed it. It got to see a lot of you.")]], [["Lou", said + " My granddad put that mill up. It's never ground anything but its teeth."]], [["Lou", said + " It's not a real volcano. It's snoring. Hot breath, comes up through the gravel. There's one on every course, if you know where to put your hand."]]][i])
	await s.advance()


func _thru(_id: String) -> void:
	_lou_to(76.0, 30.6)
	g.cam(Vector3(71, 0, 30), 32.0)
	await g.talk([["Lou", "That's a golf ball."], ["You", "It's as big as a shed."], ["Lou", "Well, it's not ours."], "It's come right over the ridge, past the mill and past the volcano. It's stopped about a foot short of the bunker.", ["Lou", "Ooh. That's cruel. I hate to see that."],
		["Lou", "They've been stuck behind us. Did you look back? I didn't look back. You're supposed to let people play through."]])
	var i := await g.ask("Lou", "It's only a foot short. What's the etiquette?", ["Lean on it. Nobody's looking.", "Shout, \"THAT'S GOOD!\"", "Leave it. It's their shot."])
	if i == 0:
		g.walk(g.you, BIG + Vector3(1.6, 0, -3.4), 4.0)
		await g.wait(0.8)
		g.you.face_to(BIG)
		g.you.pose = "push"
	await g.talk([["You lean. It thinks about it. Then it goes."], [["You", "THAT'S GOOD!"], "It goes off over the valley, good, good, good. There's a wait.", "Then there's a big sigh of relief. It's warm, and it's got some leaves in it. It rolls the ball in."], ["You both stand back, with your hands folded, being polite.", "It gets breezy. It's only from the one side. Lou holds her hat on. Somebody's BLOWING."]][i])
	var b := node("big")
	if g.robot == null:
		var t := b.create_tween()
		t.tween_method(func(k: float) -> void:
			b.position = BIG.lerp(TOE, k)
			b.rotation.x = k * 1.6, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	_big_at(TOE)
	g.you.pose = "stand"
	Sound.play("chime", 0.0, 0.6)
	g.stage.shake = 0.6
	await g.talk(["In it goes. It fits. It fits very well.", "Past the ridge, a long way past it, two hands come up into the moonlight, and clap. There isn't any noise.", ["Lou", "Wait for it. It's like thunder. One. Two. Three..."], "She gets to eleven."])
	await _clap()
	await g.talk(["The hands go up again. They clap again.", ["Lou", "One. Two..."], "She gets to ten."])
	await _clap()
	await g.talk(["And again.", "She gets to nine."])
	await _clap()
	await g.talk([["Lou", "..."], ["Lou", "Go and stand over there a second, would you? No. Stay here. I'll go. I want to look at that bunker."]])
	g.cam_back()


func _clap() -> void:
	if g.robot == null: await g.wait(0.5)
	Sound.play("boom", 0.0, 1.5)
	g.stage.shake = 0.8
	await g.wait(0.7)


func _last(_id: String) -> void:
	Sound.music("")
	g.cam(Vector3(66, 0, 34), 36.0)
	await g.talk([["You", "What's wrong with the bunker?"], "It's a long dip, with a round end. At the other end there are five smaller dips, in a row. The ball's in the biggest.", ["Lou", "It's not a bunker, is it?"], ["You", "No."], ["Lou", "I've been raking that since I was nine."], ["Lou", "I found one like it out past the far ridge. That one was old. It had an oak in it. I found another one Tuesday, the far side of the interstate, and the grass was still coming back up."],
		["You", "They're getting closer."], ["Lou", "One a year, it was. My granddad's got them in his notebook, my mother's got them in hers. Everybody's always said it was somebody going away. I waved to them all last night. I thought I was waving goodbye."], ["Lou", "It's the toes. We'd been reading it backwards. The toes point HERE."], ["Lou", "Eleven. Ten. Nine. I wasn't counting how far they'd GOT. I was counting how far they've got LEFT."]])
	var i := await g.ask("Lou", "What do you do, when somebody that size is coming over?", ["\"Fresh towels.\"", "\"Leave the light on.\"", "\"Get the good cups out.\""])
	Sound.music("golf")
	await g.talk([["Lou", ["That'll be a lot of towels.", "Yeah. Yeah, that's what you do. That's all there is to do.", "Maureen'll want to know. She'll say, \"What TIME?\" They always say what time."][i]], ["Lou", "I'm going to stand here a bit. Go on, you've got a bed to do. I'll just keep it company."]])
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
