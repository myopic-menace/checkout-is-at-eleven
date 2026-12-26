class_name Dream
extends RefCounted
## One guest's dream. Each has a file of its own in dreams/, with what's in it, what's wrong and how it's put right.
## steps() is the story, in the same shape as everybody else's: see story.gd.

var g: Game
var s: Story
var p: Place
var key := "" # "breakfast"
var room := 5
var guest := "" # who's asleep in it, tonight
var own := "" # and whose it is. It can be lent
var called := "" # "The Big Breakfast"
var lines := {} # what's said about a thing: id -> [first time, second time...]
var fixes := {} # and what happens when one of the cart's tools is tried on it: id -> {tool: [lines] or a Callable}


func steps() -> Array: return []
func build() -> void: pass
## Where rounds can leave things, as [x, z, how far each way]. Nothing means anywhere that can be walked to.
func nooks() -> Array: return []
## What a step changes in the world, at once. Called when it's done, and for every step that's past when the dream is made again.
func after(_id: String) -> void: pass
func tick(_dt: float) -> void: pass
## What's to be moved when the dream's had a second time, for rounds.gd.
func again() -> void: pass
## Who's a long way off on purpose, and stays there to shout. Anybody else comes over when they've something to say.
var far_off := []
## Anything that moves over when you're behind it, so you can be seen. How long it's been, or a great deal for at once.
func make_way(_at: Vector3, _dt: float) -> void: pass
## Something in it's been used that it sees to by itself. Whether it has.
func pressed(_id: String) -> bool: return false
## Where to head first, on the way to somewhere that can't just be walked to.
func via(to: Vector3) -> Vector3: return to


var _new := {} # everything it remembers, as it was before anybody had set foot in it


## A dream can be come back to: out and in again, or the whole story a second time. It starts afresh, and after() catches it up.
func _forget() -> void:
	var first := _new.is_empty()
	for q: Dictionary in get_property_list():
		if not int(q.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE or q.name in ["g", "s", "p", "key", "room", "guest", "own", "called", "lines", "fixes", "ch", "titles", "stand", "_new", "far_off"]: continue
		var is_: Variant = _new.get(q.name) if not first else get(q.name)
		if is_ is Array or is_ is Dictionary: is_ = is_.duplicate(true)
		if first: _new[q.name] = is_
		else: set(q.name, is_)


func make() -> Place:
	_forget()
	p = Place.new()
	lines = {}
	fixes = {}
	build()
	Welcome.put(self)
	Poke.put(self)
	Overheard.put(self)
	_firm_up()
	if s.rounds.on(key) or s.rounds.again.on() and s.dreams.has(key): # a cabin's the same every time
		s.rounds.again._key = key # we're not there yet
		s.rounds.dress(self)
		s.rounds.again._key = ""
	p.finish()
	for st: Dictionary in s.steps:
		if st.get("place", "") != "dream_" + key: continue
		if st.get("at") is Array:
			for id: String in st.at: # a bit of it at a time, and then the whole
				if s.past(st.id) or G.did(st.id + ":" + id): after(st.id + ":" + id)
		if s.past(st.id): after(st.id)
	if s.rounds.on(key): again()
	if guest != own: s.manner.stand_in(self)
	if s._back: s.put_back(self)
	s.cats.dream(self) # now and then there's one
	return p


## Anything big enough to bump into that's stood on the floor, and isn't for using, can be bumped into.
func _firm_up() -> void:
	var used := {}
	for id: String in p.things: used[p.things[id].node] = true
	for q: Array in p.stood:
		var n: Node3D = q[4]
		if not is_instance_valid(n) or used.has(n) or not n.visible or minf(q[3].x, q[3].y) < 0.55 or q[5] < 0.5: continue
		if absf(n.position.y - p.floor_at(n.position)) > 0.3 or n.position.distance_to(q[1]) > 0.3 or p.hits(n.position, 0.2): continue
		if p.spots.values().any(func(at_: Vector3) -> bool: return Vector2(at_.x - n.position.x, at_.z - n.position.z).length() < maxf(q[3].x, q[3].y) * 0.7 + 0.5): continue # never on the way in
		p.block(n.position, Vector3(q[3].x, 1.0, q[3].y) * 0.86, q[2], n)


func dreamland(w: int, d: int, c: String, pat: int, tint: String, glow: float, light: Dictionary, tune: String, zoom := 15.0) -> void:
	p.size_up("dream_" + key, w, d, Color(c), pat)
	p.sky = false
	p.bright = true
	p.tint = Color(tint)
	p.glow = glow
	p.light = light
	p.tune = tune
	p.zoom = zoom


## A prop. With an id it's something to use.
func add(kind: String, x: float, z: float, turn := 0.0, o := {}, use := {}) -> Node3D:
	if not use.has("id") and not use.has("free") and not use.get("solid", false): use = use.merged({"free": true})
	var n := p.put(kind, x, z, turn, o, use)
	if use.get("fix", false): p.things[use.id].fix = true
	return n


func who(name_: String, x: float, z: float, turn := 45.0, pose := "stand") -> Person:
	var q := p.person(name_, x, z, turn, pose)
	q.set_meta("always", true)
	return q


## Somebody who isn't a person, or not that sort: Sunny is a fried egg.
func being(name_: String, x: float, z: float, turn := 45.0, size := 1.0) -> Node3D:
	var f: Array = Cast.THINGS[name_]
	if p.things.has("@" + name_): p.remove("@" + name_) # there's only one of them
	var n := p.put(f[0], x, z, turn, f[3] if f.size() > 3 else {}, {"id": "@" + name_, "name": name_, "s": size, "free": true})
	p.things["@" + name_].reach = 1.3 * size
	return n


func soap(id: String, x: float, z: float) -> void:
	if not G.has(id):
		add("d_soap", x, z, 20, {"n": Keeps.SOAPS.find(id)}, {"id": id, "name": "Soap", "free": true})


## An odd sock. There's one in every dream from the seventh on, and Doris would like them back.
func sock(x: float, z: float) -> void:
	if not G.has("sock_" + key) and not G.did("back_sock_" + key):
		add("d_oddsock", x, z, 45, {"n": Keeps.SOCKS.find("sock_" + key)}, {"id": "sock_" + key, "name": "An odd sock", "free": true, "s": 1.3})


var _cover := "d85a6a" # what colour its blanket is
func bed(x: float, z: float, turn := 0.0, c := "d85a6a", hidden := false) -> void:
	_cover = c
	var n := add("bed", x, z, turn, {"c": c}, {"id": "bed", "name": "The bed", "s": 1.35, "free": true})
	p.things["bed"].reach = 2.0
	n.visible = not hidden
	n.set_meta("comes", true)
	p.block(n.position, (n.get_meta("size") as Vector3) * 1.35 * 0.8, turn, n) # nobody walks through a bed, once it's there


func at(id: String) -> Vector3: return p.things[id].at if p.things.has(id) else Vector3.ZERO
func node(id: String) -> Node3D: return p.things[id].node if p.things.has(id) else null
func you() -> Vector3: return g.you.position


## How many of a step's things were done before this one. What's said about the last of them ought to be said last.
func so_many(step: String) -> int:
	return G.flags.keys().filter(func(k: String) -> bool: return k.begins_with(step + ":")).size()


var _hats := {}
## One of these, and not one that's been said lately: they all get a turn first.
func pick(hat: String, l: Array) -> String:
	if _hats.get(hat, []).is_empty():
		_hats[hat] = l.duplicate()
		_hats[hat].shuffle()
	return _hats[hat].pop_back()


## Grows something, or shrinks it to nothing.
func grow(n: Node3D, to: float, secs := 0.6) -> void:
	if n == null or not is_instance_valid(n): return
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector3.ONE * maxf(to, 0.01), secs if g.robot == null else 0.01).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT if to > 0.1 else Tween.EASE_IN)
	if to <= 0.01: t.tween_callback(func() -> void: n.visible = false)


## Once somebody can walk where they couldn't, or the other way about.
func paths() -> void: p._mark_paths()


## Water, or coffee: it's there to look at, and nobody can walk on it.
func river(x: int, z: int, w: int, d: int, c: String, deep := 0.7) -> void:
	p.raise(x, z, w, d, -deep, Color(c), 19)
	p.walk(x, z, w, d, Place.NONE)


## The same, with rounder corners.
func pond(x: float, z: float, rx: float, rz: float, c: String, deep := 0.35) -> void:
	for j in range(floori(z - rz), ceili(z + rz)):
		for i in range(floori(x - rx), ceili(x + rx)):
			var q := Vector2((i + 0.5 - x) / rx, (j + 0.5 - z) / rz)
			if q.length() < 1.0 + sin(q.angle() * 3.0 + x) * 0.16 and i >= 0 and j >= 0 and i < p.w and j < p.d: river(i, j, 1, 1, c, deep)


## Down on something with a seat, facing the way it faces. "forward" and "turn" are for one that isn't in the middle.
var _up_from := Vector3.INF
func sit_on(id: String, forward := 0.0, turn := 0.0) -> void:
	_up_from = g.you.position
	var n := node(id)
	var way := n.rotation.y
	g.you.position = n.position + Vector3(sin(way), 0, cos(way)) * forward
	g.you.turn(way + turn, true)
	g.you.pose = "sit"


## And up again, where there was room to stand.
func stand_up() -> void:
	g.you.pose = "stand"
	if _up_from != Vector3.INF: g.you.position = _up_from
	_up_from = Vector3.INF


## Goodbye to a thing that was in the way.
func gone(id: String) -> void:
	if p.things.has(id):
		grow(node(id), 0.0, 0.5)
		p.unblock(node(id))
		p.things.erase(id)


func slide(n: Node3D, to: Vector3, secs := 1.0) -> void:
	var t := n.create_tween()
	t.tween_property(n, "position", to, secs if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)


## Something too big to carry, that goes where it's pushed from: see story.gd.
func herd(n: Node3D, home: Vector3, dt: float, near_ := 4.2, pace := 1.7, there := 3.0, wide := 1.4) -> bool: return s.herd(n, home, dt, near_, pace, there, wide)
func behind(n: Node3D, home: Vector3, off := 1.8) -> Vector3: return s.behind(n, home, off)


## Islands, for dreams with nothing much between things: [x, z, how wide]. `links` says which can be sprung between, and
## `spring` is what's stood at the edge to do it with. Call hop() from tick() and isle_via() from via().
var isles: Array = []
var _links: Array = []


func link(links: Array, spring: String, o := {}, size := 1.0) -> void:
	_links = []
	for l: Array in links:
		for q: Array in [[l[0], l[1]], [l[1], l[0]]]:
			var a := Vector2(isles[q[0]][0], isles[q[0]][1])
			var b := Vector2(isles[q[1]][0], isles[q[1]][1])
			var way := (b - a).normalized()
			var from := a + way * (float(isles[q[0]][2]) - 1.2)
			var to := b - way * (float(isles[q[1]][2]) - 3.4)
			var id := "hop%d_%d" % q
			add(spring, from.x, from.y, 0, o, {"id": id, "name": "", "free": true, "s": size})
			p.things[id].use = false
			_links.append([q[0], q[1], id, Vector3(to.x, 0, to.y), size])


func isle_at(at_: Vector3) -> int:
	var best := 0
	var far := INF
	for i in isles.size():
		var d := Vector2(at_.x - isles[i][0], at_.z - isles[i][1]).length() - float(isles[i][2])
		if d < far:
			far = d
			best = i
	return best


func isle_via(to: Vector3) -> Vector3:
	var a := isle_at(you())
	var b := isle_at(to)
	if a == b: return to
	var from := {b: b} # outwards from there, until it gets to here
	var todo: Array = [b]
	while not todo.is_empty() and not from.has(a):
		var i: int = todo.pop_front()
		for l: Array in _links:
			if l[1] == i and not from.has(l[0]):
				from[l[0]] = i
				todo.append(l[0])
	return at("hop%d_%d" % [a, from[a]]) if from.has(a) else to


func hop(high := 5.0, secs := 1.2) -> void:
	if g.busy > 0: return
	for l: Array in _links:
		if p.things.has(l[2]) and (at(l[2]) * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 1.1:
			node(l[2]).scale = Vector3(1.2, 0.4, 1.2) * l[4]
			grow(node(l[2]), l[4], 0.5)
			g.leap(l[3], high, secs)
			return


## The first time, one or two of them have seen to it themselves.
const MADE := {
	"library": ["It's made. It's got all its pillows on, and they've been put in order of height.", ["You", "Did you do this?"], ["Vera", "I was thinking. I do beds when I'm thinking. My house is spotless."], "You look for something to straighten. There isn't anything. You straighten it anyway."],
	"clock": ["It's been made. He's done all four corners, and then he's undone one, so there's a way in.", ["Walt", "I had the time."], "He hears himself say it. He looks at his wrist. There's only a stripe on it."],
	"lift": ["It's made. There's a mint on the pillow. There are two mints on the pillow.", ["Nell", "I was waiting on a line, sugar. You'd be amazed what I get done, waiting on a line."], ["You", "That's my job."], ["Nell", "Then you have a sit-down. Go on. I'll tell you if anybody calls."], "You sit down. Nobody calls. It's wonderful."]}


## The last thing in every dream: the corners get tucked in, somebody wakes up, and it's eleven, or getting on for it.
func tuck(back: Callable) -> void:
	var n := node("bed")
	var new: bool = s.now.get("id", "") != "r_bed" and not G.did("dream_" + key) and s.dreams.has(key) and s.dreams[key].guest == s.dreams[key].own
	g.cam(n, g.home_zoom() * 0.62)
	if new and MADE.has(key): await g.talk(MADE[key])
	else: await g.play(Beds.make(guest, key, _cover))
	G.done("dream_" + key)
	Sound.play("win")
	await s.strays.choose(key)
	if new: await LastLook.see(self)
	G.hour = s.out_at()
	await g.ui.fade(1.0, 0.8, Color("fff4dc"))
	g.stage.watch = null
	await back.call()
