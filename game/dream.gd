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
## Where to head first, on the way to somewhere that can't just be walked to.
func via(to: Vector3) -> Vector3: return to


func make() -> Place:
	p = Place.new()
	lines = {}
	fixes = {}
	build()
	if s.rounds.on(key): s.rounds.dress(self)
	p.finish()
	for st: Dictionary in s.steps:
		if st.get("place", "") != "dream_" + key: continue
		if s.past(st.id): after(st.id)
		elif st.has("at"):
			for id: String in s.targets(st):
				if G.did(st.id + ":" + id): after(st.id + ":" + id)
	if s.rounds.on(key): again()
	if guest != own: s.manner.stand_in(self)
	return p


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


func bed(x: float, z: float, turn := 0.0, c := "d85a6a", hidden := false) -> void:
	var n := add("bed", x, z, turn, {"c": c}, {"id": "bed", "name": "The bed", "s": 1.35, "free": true})
	p.things["bed"].reach = 2.0
	n.visible = not hidden


func at(id: String) -> Vector3: return p.things[id].at if p.things.has(id) else Vector3.ZERO
func node(id: String) -> Node3D: return p.things[id].node if p.things.has(id) else null
func you() -> Vector3: return g.you.position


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


## The last thing in every dream: the corners get tucked in, somebody wakes up, and it's eleven.
func tuck(back: Callable) -> void:
	var n := node("bed")
	g.cam(n, g.home_zoom() * 0.62)
	await g.play(Small.Bed.new({"who": guest}))
	G.done("dream_" + key)
	Sound.play("win")
	await s.strays.choose(key)
	G.hour = 11.0
	await g.ui.fade(1.0, 0.8, Color("fff4dc"))
	g.stage.watch = null
	await back.call()
