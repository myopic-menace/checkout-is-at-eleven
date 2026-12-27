class_name Nights
extends RefCounted
## The Night Off: what happens after the end. It's got about that there's a motel where you can stop for a bit, and the ones who
## come now have never been able to. Each chapter is a day: somebody at the desk, their dream, an evening when the town does
## their job for them, and the morning after. Like the cabins, a chapter's steps go on the end of the story's while it's on.

var g: Game
var s: Story
var dreams := {}
var _first := ""
var _put: Array = [] # what's been stood about in town for this bit of it
var _dressed := ""

const ORDER := ["sea", "moon", "winter", "you"]


func _init() -> void:
	for d: Chapter in [ChapterSea.new(), ChapterMoon.new(), ChapterWinter.new(), ChapterYou.new()]: dreams[d.key] = d


func ready() -> void:
	for d: Chapter in dreams.values():
		d.g = g
		d.s = s


func done() -> int: return int(G.flags.get("nights", 0))
func on() -> bool: return G.flags.get("night", "") != ""
func day_off() -> bool: return G.flags.get("night", "") == "you" # it's yours, and there's no work to be had
func now() -> Chapter: return dreams.get(G.flags.get("night", ""))
func had(key: String) -> bool: return ORDER.find(key) < done()


## Whether there's somebody at the desk. There's always an ordinary day in between.
func waiting() -> bool:
	if s.now.get("id", "") != "rest" or on() or done() >= ORDER.size() or not G.did("fifteen") or s.rounds.day.on(): return false
	return s.rounds.season.rested() >= int(G.flags.get("night_last", -1)) + 2


func errand() -> Array: return ["@Maureen"] if waiting() else []


func notes() -> Array:
	var out := []
	if waiting(): out.append(["Maureen would like a word, at the desk", false, "night"])
	for i in done(): out.append([dreams[ORDER[i]].so_far, true])
	return out


## First thing, when there's somebody waiting. Said the once.
func morning() -> void:
	if not waiting() or G.did("night_note%d" % done()): return
	G.done("night_note%d" % done())
	Sound.play("paper")
	await g.talk(["Somebody's pushed a note under your door.", dreams[ORDER[done()]].note])
	G.save()


# ---------------------------------------------------------------- the steps

func clear_steps() -> void:
	while s.steps[-1].id.left(2) in ["x_", "v_", "r_", "o_"]:
		s.index.erase(s.steps[-1].id)
		s.steps.pop_back()


func add_steps() -> void:
	clear_steps()
	var d := now()
	_first = ""
	for st: Dictionary in d.steps():
		st.id = "x_%s_%s" % [d.key, st.id]
		if _first == "": _first = st.id
		if s.index.has(st.id): push_error("Two steps called " + st.id)
		s.index[st.id] = s.steps.size()
		s.steps.append(st)


## When a saved game's in the middle of one. Before anything else that puts steps on the end.
func resume() -> void:
	clear_steps()
	_put = []
	_dressed = ""
	if now() != null:
		add_steps()
		var back: String = G.flags.get("stay", {}).get("back", "")
		if G.step_id.begins_with("x_") and not s.index.has(G.step_id): G.step_id = _first
		if back.begins_with("x_") and not s.index.has(back): G.flags.stay.back = _first
	else:
		G.flags.erase("night")
		if G.step_id.begins_with("x_"): G.step_id = "rest"


func begin() -> void:
	G.flags["night"] = ORDER[done()]
	for f: String in G.flags.keys(): if f.begins_with("x_"): G.flags.erase(f)
	for q: Dictionary in G.flags.get("rooms", []): q.done = true # Doris does them
	add_steps()
	s.n = s.index[_first]
	s.now = s.steps[s.n]


## The morning after it, and back to the rounds.
func finish() -> void:
	G.flags["nights"] = ORDER.find(now().key) + 1
	G.flags["night_last"] = s.rounds.season.rested()
	G.flags.erase("night")
	for f: String in G.flags.keys(): if f.begins_with("x_"): G.flags.erase(f)
	clear_steps()
	s.n = s.index["rest"]
	if G.hour > 12.0: G.hour = 9.0 # they've slept
	await s.begin_step()


# ---------------------------------------------------------------- the town, while it's going on

func step() -> String: return s.now.get("id", "").trim_prefix("x_%s_" % now().key) if on() and s.now.get("id", "").begins_with("x_") else ""


func guests(here: Dictionary) -> void:
	for d: Chapter in dreams.values():
		for who: String in d.cast: here[who] = []
	if step() == "": return
	here.merge(now().guests(step()), true)


## What's been put out for this step, and taken in again after it.
func dress() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p): return
	var k := "%s %d %d %d" % [step(), p.get_instance_id(), done(), s.rounds.season.rested()]
	if k == _dressed: return
	_dressed = k
	p._indoors = p._indoors.filter(func(w: Array) -> bool: return not _put.any(func(q: Array) -> bool: return is_same(q[1], w[0])))
	for q: Array in _put:
		if not is_instance_valid(q[1]) or not p.is_ancestor_of(q[1]): continue
		if q[0] != "": p.remove(q[0])
		else: q[1].queue_free()
	_put = []
	_snow(p, now().snowing(step()) if step() != "" else s.rounds.unlike.k() == "snow") # or it's only that sort of a day
	if had("winter"): dreams.winter.snowman() # he's been told he can stay
	if step() != "": now().dress(step())
	elif done() >= ORDER.size() and (s.rounds.season.rested() % 3 == 0 or int(G.flags.get("night_last", -1)) == s.rounds.season.rested()): rabbit()


func put(kind: String, x: float, z: float, turn := 0.0, o := {}, use := {}) -> Node3D:
	var n := s.town.add(kind, x, z, turn, o, use.merged({"free": true}))
	_put.append([use.get("id", ""), n])
	var p := s.town.p
	if n.has_meta("wall"): # it goes when the wall it's on does, as if it had always been there
		var at := n.position + n.basis.z.normalized() * 0.3
		var r := p.room_of(at)
		if r >= 0: p._indoors.append([n, p.cell(at), [p.rooms[r].house, 0, roundi(n.position.z)], p.rooms[r].house, false])
	return n


## On your bed, folded.
func rabbit() -> void:
	put("x_rabbit", 51.8, 6.1, 30, {}, {"id": "rabbit", "name": "A towel", "look": "It's been folded into a rabbit. It's a good one. It's got the ears.", "s": 1.2}).position.y = 0.6


func _snow(p: Place, yes: bool) -> void:
	if p.snow == yes: return
	p.snow = yes
	if yes:
		var im := Image.create(p.w, p.d, false, Image.FORMAT_R8)
		for z in p.d: for x in p.w: im.set_pixel(x, z, Color(0.5, 0.5, 0.5) if p.room_at[z * p.w + x] < 0 else Color.BLACK)
		p._white = ImageTexture.create_from_image(im)
	if g.place != p: return
	RenderingServer.global_shader_parameter_set("snow", 1.0 if yes else 0.0)
	if yes: RenderingServer.global_shader_parameter_set("snow_mask", p._white)


func tick(dt: float) -> void:
	if step() != "" and G.place == "town": now().town_tick(step(), dt)


# ---------------------------------------------------------------- who says what

func use(id: String) -> bool:
	if step() != "" and G.place == "town": return await now().used(step(), id)
	return false


func chat(who: String) -> bool:
	if who == "Maureen" and waiting():
		await _offer()
		return true
	if step() != "":
		var line: Variant = now().says(step(), who)
		if line == null: return false
		await g.talk(line if line is Array else [[who, line]])
		return true
	var said: Array = G.flags.get_or_add("night_said", [])
	for i in range(done() - 1, -1, -1): # everybody's got something to say about it, the once
		var k := "%s %s" % [ORDER[i], who]
		var line: String = dreams[ORDER[i]].since.get(who, "")
		if line == "" or k in said: continue
		said.append(k)
		await g.talk([[who, line]])
		return true
	return false


func news() -> Array: return now().paper if step() != "" else []


func _offer() -> void:
	var d: Chapter = dreams[ORDER[done()]]
	await g.talk(d.asks)
	var l := s.rounds.doors()
	if await g.ask("Maureen", "Doris says she'll do your rooms, if you'll see to this one." if l != ["yourbed"] else "Have you got it in you? It'll take the rest of the %s." % ("day" if G.hour < 18.0 else "night"), ["I'll see to it.", "Not just now."]) == 1:
		await g.talk([["Maureen", "No hurry. That's rather the point of the place."]])
		return
	begin()
	Sound.play("chime")
	await g.ui.fade(1.0, 0.8)
	await g.ui.title(d.number, d.called, 0.05 if g.robot else 3.0, Art.pic(d.picture))
	await g.ui.fade(0.0, 0.6)
	await s.begin_step()
