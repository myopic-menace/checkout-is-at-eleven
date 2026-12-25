class_name Cats
extends RefCounted
## Ash, Margot, Magnus, Chip and Alice. They live at the motel, or it lives round them. They're hard to come by: some days ONE of them is
## about, for a part of the day, somewhere that suits it or in somebody's dream. The rest of the time there's nobody.
## They're somebody's own cats, so be nice to them: nothing sad, and nothing about where they've been. How they look is in kitty.gd.
## Nobody's sent to find them and nothing hangs on it. G.flags.cats is how often each has been petted, G.flags.cat_dreams where they've been met,
## G.flags.cat_day who it is today: [day, who, when (am, pm, eve or dream), which dream, how many days since anybody was].

var g: Game
var s: Story
var _town: Array = []
var _day := -1 # they've all moved on by the morning
var _dream: Array = []
var _town_p: Place
var _dream_p: Place

const ALL := ["Ash", "Margot", "Magnus", "Chip", "Alice"]
const FIRST := {"Ash": "the gray cat", "Margot": "the loud cat", "Magnus": "the cat with the tail", "Chip": "the cat on the floor", "Alice": "the black cat"}
## [x, z, which way] on the ground. Ash likes the middle of things.
const SPOTS := {
	"Ash": [[53.4, 14.4, 0], [35.0, 18.4, 20], [64.6, 31.6, 0], [80.0, 33.4, 0], [55.8, 21.6, 30]],
	"Margot": [[14.8, 20.4, 90], [46.8, 15.4, 0], [70.2, 38.7, 0], [24.4, 15.6, 20], [61.0, 20.6, 0]],
	"Magnus": [[52.2, 11.6, 0], [38.2, 27.6, 0], [68.0, 14.8, 0], [47.0, 42.6, 0], [74.6, 20.8, 0]],
	"Chip": [[34.0, 16.0, 0], [58.0, 15.8, 0], [47.0, 47.8, 0], [66.4, 21.0, 0], [83.0, 21.4, 0]],
}
## And Alice is on top of something she shouldn't be: [x, z, which way, how high, what's next to her, its options, its size, and which way it goes when it goes]
const PERCHES := [[56.3, 12.42, 0, 0.95, "d_cup", {}, 0.075, Vector3(0.38, 0, 0.55)], [64.5, 28.4, 0, 1.04, "d_cup", {}, 0.075, Vector3(0.34, 0, 0.6)], [49.4, 19.4, 20, 1.08, "d_oddsock", {"n": 2}, 0.7, Vector3(0.2, 0, 0.6)],
	[41.0, 24.2, 40, 1.38, "d_oddsock", {"n": 4}, 0.7, Vector3(0.5, 0, 0.9)], [71.1, 12.6, 0, 0.77, "d_oddsock", {"n": 1}, 0.7, Vector3(0.3, 0, 0.7)], [83.6, 30.9, 270, 0.95, "d_globe", {"n": 0}, 0.4, Vector3(-0.6, 0, -0.3)]]
## Once you know them all, this is where they are of an evening.
const BED := {"Ash": [51.5, 5.9, 20, 0.62, "loaf"], "Margot": [51.12, 6.42, 40, 0.62, "sit"], "Magnus": [51.88, 6.42, -30, 0.62, "loaf"], "Chip": [51.86, 5.4, 70, 0.62, "loaf"], "Alice": [54.8, 4.7, -10, 0.94, "sit"]}

const MET := {
	"Ash": ["A gray cat, so gray he's nearly blue. He's been waiting for you to finish whatever that was.", "ASH, it says on his collar. He lifts his chin, so you can read it again."],
	"Margot": ["A black cat, in a white shirt front. \"MAAAAOW,\" she says.", "MARGOT, it says on her collar. You could have guessed it'd be in capitals."],
	"Magnus": ["A Siamese cat's going round and round. He's nearly got it. It's his.", "His collar goes by. Then it goes by again. MAGNUS."],
	"Chip": ["A tabby cat falls over. On purpose, and on your feet.", "You find the collar the third time she comes around. CHIP."],
	"Alice": ["A black cat's sitting very nicely next to where something was.", "ALICE, says her collar. She gives you a long, slow, innocent blink. Behind you, something else falls over."],
}
const PETS := {
	"Ash": ["He leans. That's it. That's the whole of him.", "He looks around, to see who's watching. Everybody should be.", "You stop. He puts your hand back.", "He's purring before you get there. It saves time.", "He'd like it noted that he was first."],
	"Margot": ["\"MRAAAAOW.\" She's right, you know.", "You pet her. She tells everybody about it.", "She stops yelling. You both listen to that. She starts again.", "\"MAOW.\" \"Is that so?\" \"MAOW.\"", "She's purring and yelling. It's like a very small motorbike with news."],
	"Magnus": ["He's found your shoelace. You weren't using it, were you?", "He looks at his tail. His tail looks at him.", "He's purring. Then the end of him moves, and he's off.", "He's caught it before now. It hurt. He can't work out why.", "Is that string? It isn't. It might be, though."],
	"Chip": ["She goes over like a dropped towel.", "She's all tummy. It's very good tummy.", "You pick her up, and she pours out again.", "She rolls away, and waits for you to catch up.", "She's upside down. She says it's you."],
	"Alice": ["She looks you right in the eye. Something falls off something.", "She's got your pen. You don't have a pen. She's got A pen.", "You're allowed one. That was it. She's busy.", "You check your pockets. They've been checked.", "She's purring. That's how you know she's done something."],
}
const DREAMT := ["You can't dream up a cat. They just turn up.", "It isn't their dream. They've sat in the middle of it anyway.", "Nobody's dreaming this one. The cat's just here.", "There's one in somebody's dream, now and then. They don't say how they get in.", "They'll be back at the motel before you are."]
const YELLS := ["MAAAAOW", "MRAAAAAAOW", "MAOW. MAOW. MAOW.", "MEEEEEEOWWW", "MA-A-A-AOW"]
const HUFF := ["(ahem)", "(ahem!)", "(He was here the whole time.)", "(He's not looking. He's not looking VERY HARD.)"]
const NO := {"vacuum": "Cats and vacuums have an agreement. It's that we don't.", "iron": "Nobody irons a cat. They come with the creases in the right place.", "spray": "Absolutely not. I'd never hear the end of it.", "duster": "They think that's a bird. I've just started something."}


const OUT := 0.6 # how often there's anybody at all
const DRY := 3 # but never more days than this in a row without
const ALL_IN := 6 # and this often, once you know them, it's all five on your bed
const SEEN := 26.0 # nobody comes or goes nearer to you than this
static var every := false # all of them out at once, for looking at


## Who's about today, and when. It's settled once and kept, so going in and out again doesn't bring another one.
func today() -> Array:
	var day := G.day + int(G.flags.get("rested", 0))
	var q: Array = G.flags.get("cat_day", [])
	if q.size() == 5 and int(q[0]) == day: return q
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("cats%d%s" % [day, G.called])
	var dry := int(q[4]) if q.size() == 5 else 0
	var who := ""
	if rng.randf() < OUT or dry >= DRY:
		var fresh := ALL.filter(func(k: String) -> bool: return petted(k) == 0)
		var l: Array = fresh if not fresh.is_empty() and rng.randf() < 0.75 else ALL
		who = l[rng.randi() % l.size()]
	q = [day, who, ["am", "pm", "eve", "dream", "dream"][rng.randi() % 5] if who != "" else "", "", 0 if who != "" else dry + 1]
	G.flags["cat_day"] = q
	return q


## The first evening after you've met the last of them, and now and then from there on.
func all_in() -> bool:
	if known() < ALL.size() or s.town.part() != "eve": return false
	var day := G.day + int(G.flags.get("rested", 0))
	var from := int(G.flags.get_or_add("cat_bed", day))
	return (day - from) % ALL_IN == 0


func petted(k: String) -> int: return int(G.flags.get("cats", {}).get(k, 0))
func known() -> int: return ALL.filter(func(k: String) -> bool: return petted(k) > 0).size()
func here() -> Array: return _town if G.place == "town" and g.place == _town_p else _dream if g.place == _dream_p else []


# ---------------------------------------------------------------- where they are

func _put(p: Place, k: String, at: Vector3, turn: float) -> Dictionary:
	var n := Kitty.make(k)
	n.position = at
	n.turn(deg_to_rad(turn), true)
	p.add_child(n)
	p.add_thing("kitty_" + k, n, k, "", 0.95)
	p.things["kitty_" + k].at = Vector3(at.x, p.floor_at(at), at.z)
	p.things["kitty_" + k].use = true
	var c := {"k": k, "n": n, "p": p, "home": at, "face": deg_to_rad(turn), "pose": "sit", "way": PackedVector3Array(), "t": 0.0, "cd": randf() * 2.0, "part": 0, "high": at.y > p.floor_at(at) + 0.3}
	if c.high: p.things["kitty_" + k].reach = 1.4 # it's a bit of a stretch
	_named(c)
	return c


func _named(c: Dictionary) -> void: c.p.things["kitty_" + c.k].verb = "Pet " + (c.k if petted(c.k) > 0 else FIRST[c.k])


## Told whenever the people in town are moved about.
func settle() -> void:
	var p := s.town.p
	var bed := all_in()
	var q := today()
	var who: Array = ALL if bed or every else [q[1]] if q[1] != "" and q[2] == s.town.part() else []
	var about: bool = not every and _day == int(q[0]) and g.place == p and p == _town_p and g.playing and g.ui.black.color.a < 0.5 # and you'd see it
	if about and _town.any(func(c: Dictionary) -> bool: return is_instance_valid(c.n) and c.n.visible and c.n.position.distance_to(g.you.position) < SEEN): return
	for c: Dictionary in _town:
		if is_instance_valid(c.n):
			if c.p.things.has("kitty_" + c.k): c.p.remove("kitty_" + c.k)
			else: c.n.queue_free()
		if c.has("prop") and is_instance_valid(c.prop): c.prop.queue_free()
	_town = []
	_town_p = p
	_day = int(q[0])
	for k: String in who:
		if bed:
			var b: Array = BED[k]
			if about and p.seen(Vector3(b[0], 0, b[1])): return
			_town.append(_put(p, k, Vector3(b[0], b[3], b[1]), b[2]).merged({"pose": b[4], "bed": true}, true))
			continue
		var l: Array = SPOTS.get(k, PERCHES)
		var i := absi(hash("%s%d%s" % [k, q[0], s.town.part()]))
		var x: Array = l[i % l.size()]
		if about and Vector3(x[0], 0, x[1]).distance_to(g.you.position) < SEEN: # it'd come out of nowhere
			var far := l.filter(func(o: Array) -> bool: return Vector3(o[0], 0, o[1]).distance_to(g.you.position) >= SEEN)
			if far.is_empty(): continue
			x = far[i % far.size()]
		var at := Vector3(x[0], x[3] if k == "Alice" else 0.0, x[1])
		if k != "Alice": at = p.nearest_free(at)
		var c := _put(p, k, at, x[2])
		if k == "Alice": _beside(c, x[4], x[5], x[6], x[7])
		_town.append(c)


## Somebody needs the room. They've gone to sit just the other side of it, and it was their own idea.
func shoo(from: Vector3, far: float) -> void:
	for c: Dictionary in _town:
		if not is_instance_valid(c.n) or c.high or c.has("bed") or c.n.position.distance_to(from) > far: continue
		var p: Place = c.p
		for i in 60:
			var at := p.nearest_free(from + Vector3.FORWARD.rotated(Vector3.UP, i * 2.4) * (far + 0.5 + i * 0.12))
			if at.distance_to(from) <= far or p.hits(at, 0.4) or p.room_of(at) >= 0 or p.behind(at, 0.3) != "" or p.path(from, at).is_empty(): continue
			if _town.any(func(o: Dictionary) -> bool: return o.k != c.k and is_instance_valid(o.n) and o.n.position.distance_to(at) < 1.2): continue
			at.y = p.floor_at(at)
			c.n.position = at
			c.n.tilt = 0.0
			c.n.speed = 0.0
			c.merge({"home": at, "after": false, "way": PackedVector3Array(), "part": 0, "t": 0.0}, true)
			p.things["kitty_" + c.k].at = at
			break


## Something of somebody's, next to her. For now.
func _beside(c: Dictionary, kind: String, o: Dictionary, size: float, off: Vector3) -> void:
	var n := Kit.prop(kind, o)
	n.scale = Vector3.ONE * size
	var a := Vector3(off.x, 0, 0) if c.high else off * 0.55
	n.position = c.home + a.limit_length(0.4)
	c.p.add_child(n)
	c["prop"] = n
	c["was"] = n.position
	c["off"] = off


## Now and then one of them's got into a dream. Told once it's all been laid out.
func dream(d: Dream) -> void:
	_dream = []
	_dream_p = d.p
	if d.key == "eleven": return
	var i: int = s.dreams.keys().find(d.key)
	var seed_ := int(s.rounds.now().get("seed", 0)) if s.rounds.on(d.key) else 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("cat%s%d" % [d.key, seed_])
	var k: String = ALL[posmod((i if i >= 0 else hash(d.key)) + seed_, ALL.size())]
	if not every:
		var q := today()
		if q[1] == "" or q[2] != "dream" or not q[3] in ["", d.key]: return
		if q[3] == "" and hash("%s%d" % [d.key, q[0]]) % 2 and not G.flags.get("cat_next", -1) == q[0]:
			G.flags["cat_next"] = q[0] # not this one: the one after
			return
		q[3] = d.key
		k = q[1]
	var at := _nook(d, rng)
	if at == Vector3.INF: return
	var c := _put(d.p, k, at, rng.randf_range(0, 90))
	if k == "Alice": _beside(c, "d_cup", {}, 0.1, Vector3(0.7, 0, 0.2))
	_dream.append(c)


## Somewhere out of the way that can be walked to.
func _nook(d: Dream, rng: RandomNumberGenerator) -> Vector3:
	var p := d.p
	var from: Vector3 = p.spots["in"]
	var l := d.nooks()
	var tried := 0
	for turn in 240:
		var at := Vector3(rng.randf_range(3, p.w - 3), 0, rng.randf_range(3, p.d - 3))
		if not l.is_empty():
			var q: Array = l[rng.randi() % l.size()]
			at = Vector3(q[0] + rng.randf_range(-q[2], q[2]), 0, q[1] + rng.randf_range(-q[2], q[2]))
		var y := p.floor_at(at)
		if y < -0.2 or p.hits(at, 0.7) or at.distance_to(from) < 7.0: continue
		var near := 2.6 - turn * 0.006
		if p.things.values().any(func(q: Dictionary) -> bool: return Vector2(q.at.x - at.x, q.at.z - at.z).length() < near + float(q.reach) * 0.5): continue
		if l.is_empty():
			tried += 1
			if tried > 24: break
			var way := p.path(from, at)
			if way.is_empty() or way[-1].distance_to(at) > 0.36: continue
		if turn < 200 and p.behind(at + Vector3(0, y, 0), 0.4) != "": continue
		at.y = y
		return at
	return Vector3.INF


# ---------------------------------------------------------------- what they get up to

func tick(dt: float) -> void:
	for c: Dictionary in here().duplicate():
		if not is_instance_valid(c.n) or not c.p.things.has("kitty_" + c.k): continue
		var n: Kitty = c.n
		n.visible = c.p.seen(n.position)
		if c.has("prop") and is_instance_valid(c.prop): c.prop.visible = n.visible
		c.cd -= dt
		c.t -= dt
		var d := ((g.you.position - n.position) * Vector3(1, 0, 1)).length()
		n.look_at_ = g.you.global_position if d < 5.0 and n.visible else Vector3.INF
		if c.k == "Alice" and c.part == 2: n.look_at_ = Vector3.INF # what? where?
		if c.has("bed"):
			n.pose = c.pose
			continue
		if _follow(c, dt, d): pass
		else:
			match c.k:
				"Ash": n.pose = "sit"
				"Margot": _yell(c, d)
				"Magnus": _tail(c, dt)
				"Chip": _roll(c, dt, d)
				"Alice": _push(c, d)
		var q: Dictionary = c.p.things["kitty_" + c.k]
		q.at = Vector3(n.position.x, c.p.floor_at(n.position), n.position.z)


## After you, while they've a mind to, and then back to where they were. Whether they're on their way anywhere.
func _follow(c: Dictionary, dt: float, d: float) -> bool:
	var n: Kitty = c.n
	if not c.get("after", false): return false
	var to: Vector3 = g.you.position if c.t > 0.0 else c.home
	var far := ((to - n.position) * Vector3(1, 0, 1)).length()
	if far < (1.25 if c.t > 0.0 else 0.2):
		n.speed = 0.0
		n.pose = "sit"
		c.way = PackedVector3Array()
		if c.t <= 0.0:
			c.after = false
			n.turn(c.face)
		else:
			n.face_to(g.you.position)
			if c.k == "Ash" and c.cd <= 0.0 and d < 2.0:
				c.cd = 6.0
				_say(c, Fresh.of(HUFF))
				Sound.play("mrrp", -9.0, 0.9)
		return true
	c["look"] = c.get("look", 0.0) - dt
	if c.look <= 0.0 or c.way.is_empty():
		c.look = 0.5
		c.way = c.p.path(n.position, to)
	while c.way.size() > 0 and ((c.way[0] - n.position) * Vector3(1, 0, 1)).length() < 0.25: c.way.remove_at(0)
	if c.way.is_empty(): # nothing for it
		n.speed = 0.0
		n.pose = "sit"
		return true
	var go: Vector3 = ((c.way[0] - n.position) * Vector3(1, 0, 1)).normalized()
	n.speed = 4.2 if far > 4.0 else 2.4
	n.pose = "stand"
	n.position += go * minf(n.speed * dt, far)
	n.position.y = lerpf(n.position.y, c.p.floor_at(n.position), minf(1.0, dt * 10.0))
	n.turn(atan2(go.x, go.z))
	return true


func _say(c: Dictionary, words: String) -> void:
	if c.n.visible: g.ui.bark(c.n, words, UI.TEXT, 1.15)


func _yell(c: Dictionary, d: float) -> void:
	var n: Kitty = c.n
	n.pose = "sit"
	n.bold = c.t > 0.0
	if d < 5.0 and n.visible and c.cd <= 0.0 and g.busy == 0:
		c.cd = 11.0
		c.t = 1.3
		n.face_to(g.you.position)
		Sound.play("yell", -9.0 - d, randf_range(0.94, 1.08))
		_say(c, Fresh.of(YELLS))


## Round and round, and then a sit down.
func _tail(c: Dictionary, dt: float) -> void:
	var n: Kitty = c.n
	if c.t <= 0.0:
		c.part = 1 - c.part
		c.t = randf_range(3.0, 5.0) if c.part == 1 else randf_range(2.5, 6.0)
	if c.part == 0:
		n.speed = 0.0
		n.pose = "sit"
		return
	n.pose = "stand"
	n.speed = 2.2
	c["a"] = c.get("a", 0.0) + dt * 6.5
	var to: Vector3 = c.home + Vector3(cos(c.a), 0, -sin(c.a)) * 0.26
	n.position = n.position.lerp(Vector3(to.x, c.p.floor_at(to), to.z), minf(1.0, dt * 12.0))
	n.turn(c.a + PI, true)


## Over she goes, and there she stays, with her feet up, while there's anybody to see.
func _roll(c: Dictionary, dt: float, d: float) -> void:
	var n: Kitty = c.n
	match int(c.part):
		0:
			n.pose = "loaf" if d > 7.0 else "sit"
			n.tilt = 0.0
			if d < 3.4 and n.visible and c.cd <= 0.0:
				var side := Vector3(cos(n.rotation.y), 0, -sin(n.rotation.y)) # to her left
				c["go"] = 0.0
				for w: float in [1.0, -1.0]:
					var to: Vector3 = n.position + side * w * 1.15
					if not c.p.hits(to, 0.3) and absf(c.p.floor_at(to) - c.p.floor_at(n.position)) < 0.1 and to.distance_to(c.home) < 2.4:
						c.go = w
						break
				c["from"] = n.position
				c["side"] = side
				c.part = 1
				c.t = 1.5
				Sound.play("mrrp", -12.0, 1.15)
		1:
			var k := clampf(1.0 - c.t / 1.5, 0.0, 1.0)
			n.pose = "roll"
			n.tilt = -ease(k, -1.6) * (TAU + 2.5) * (c.go if c.go != 0.0 else 1.0)
			n.position = c.from + c.side * c.go * 1.15 * ease(k, -1.6)
			if k >= 1.0: c.part = 2
		2:
			n.pose = "roll"
			n.tilt += sin(Time.get_ticks_msec() * 0.003) * dt * 0.5
			if d > 5.0 or c.t < -7.0:
				c.part = 0
				c.cd = 1.5


## Something's on the edge. Then it isn't.
func _push(c: Dictionary, d: float) -> void:
	var n: Kitty = c.n
	if not c.has("prop") or not is_instance_valid(c.prop):
		n.pose = "sit"
		return
	match int(c.part):
		0:
			n.pose = "sit"
			if d < 3.2 and n.visible and c.cd <= 0.0 and g.busy == 0:
				c.part = 1
				c.t = 1.5
				n.face_to(c.prop.position)
		1:
			n.pose = "reach"
			if c.t <= 0.0:
				c.part = 2
				n.turn(c.face)
				var to: Vector3 = c.home + c.off
				to.y = c.p.floor_at(to) + 0.05
				var t: Tween = c.prop.create_tween()
				t.tween_property(c.prop, "position", Vector3(to.x, c.was.y + 0.06, to.z).lerp(c.was, 0.4), 0.16)
				t.tween_property(c.prop, "position", to, 0.28).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
				t.parallel().tween_property(c.prop, "rotation:z", 1.7, 0.28)
				t.tween_callback(func() -> void: Sound.play("clunk", -8.0, 1.3))
		2:
			n.pose = "sit"
			if d > 8.0: # somebody's put it back. She's pleased
				c.prop.position = c.was
				c.prop.rotation.z = 0.0
				c.part = 0


# ---------------------------------------------------------------- being petted

func use(id: String) -> bool:
	if not id.begins_with("kitty_"): return false
	var k := id.trim_prefix("kitty_")
	var c := {}
	for q: Dictionary in here(): if q.k == k: c = q
	if c.is_empty(): return true
	var n := petted(k)
	G.flags.get_or_add("cats", {})[k] = n + 1
	s.neighbors.saw("cat")
	_named(c)
	c.n.face_to(g.you.position)
	Sound.play("meow" if k == "Margot" else "purr", -6.0)
	if n == 0: await g.talk(MET[k])
	else: g.bark(PETS[k][(n - 1) % PETS[k].size()])
	if G.place.begins_with("dream_"):
		var been: Dictionary = G.flags.get_or_add("cat_dreams", {})
		if not been.has(s.dream().key):
			been[s.dream().key] = k
			if been.size() <= DREAMT.size() and n > 0: await g.talk([DREAMT[been.size() - 1]])
	if k == "Magnus" and not c.has("bed"): _come(c, 9.0)
	if k != "Ash": _jealous(c)
	elif c.get("after", false): c.t = 4.0 # that's better
	if n == 0 and known() == ALL.size():
		Sound.play("win")
		g.ui.toast("That's all five of them", "Ash, Margot, Magnus, Chip and Alice. Have a look at your bed, some evening.", UI.AMBER)
		G.save()
	return true


func _come(c: Dictionary, secs: float) -> void:
	c["after"] = true
	c.t = secs
	c.part = 0


## He's heard. It doesn't matter where he was.
func _jealous(c: Dictionary) -> void:
	for q: Dictionary in here():
		if q.k != "Ash": continue
		if q.has("bed"):
			_say(q, Fresh.of(HUFF))
			return
		if q.n.position.distance_to(g.you.position) < 26.0:
			_come(q, 16.0)
			q.cd = 1.0
		return


## For the facts, and for anybody who points a vacuum at one.
func nearest(reach: float) -> String:
	var best := reach
	var out := ""
	for c: Dictionary in here():
		if not is_instance_valid(c.n) or not c.n.visible: continue
		var d: float = c.n.position.distance_to(g.you.position)
		if d < best:
			best = d
			out = c.k
	return out


func notes() -> Array:
	var n := known()
	if n == 0: return []
	var l := ", ".join(ALL.filter(func(k: String) -> bool: return petted(k) > 0))
	return [["Cats petted: %s" % l if n < ALL.size() else "Cats petted: every one. " + l, n == ALL.size()], ["Dreams you've met a cat in: %d" % G.flags.get("cat_dreams", {}).size(), true]]
