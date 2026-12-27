class_name Cabins
extends RefCounted
## The four cabins over the road, once their boards are off. The guests who come to these aren't quite people.
## A stay is a dream of its own that can be done any day there's time for it, whatever else is going on: its steps are put on
## the end of the story's, and when it's over the story picks up where it was. All that's remembered is in G.flags.stay.

var g: Game
var s: Story
var dreams := {}

const DOORS := {"door21": ["balloons", "light", "tuesday"], "door22": ["general", "fog"], "door23": ["traffic", "umbrella"], "door24": ["echo", "snowman"]}


func _init() -> void:
	for d: Cabin in [StayBalloons.new(), StayLight.new(), StayTuesday.new(), StayGeneral.new(), StayFog.new(), StayTraffic.new(), StayUmbrella.new(), StayEcho.new(), StaySnowman.new()]: dreams[d.key] = d


func ready() -> void:
	for d: Cabin in dreams.values():
		d.g = g
		d.s = s


func visits(key: String) -> int: return int(G.flags.get("cabins", {}).get(key, 0))
func on() -> bool: return not G.flags.get("stay", {}).is_empty()


## Whoever's been the fewest times, so that they all take turns.
func here(door: String) -> Cabin:
	var best: String = DOORS[door][0]
	for k: String in DOORS[door]: if visits(k) < visits(best): best = k
	return dreams[best]


## The ones with somebody in who'd like their room done today.
func doors() -> Array:
	if G.day < 4 or s.nights.day_off(): return []
	return DOORS.keys().filter(func(id: String) -> bool: return s.fixup.did("cabin" + id.right(1)) and G.flags.get("stayed", {}).get(id, "") != s.fixup.today())


func use(id: String) -> bool:
	if not DOORS.has(id): return false
	var d := here(id)
	if s.nights.day_off(): await g.talk(["There's a card on the handle. \"WE'VE DONE OUR OWN. GO AND SIT DOWN.\""])
	elif not id in doors(): await g.talk([["DO NOT DISTURB. Under that, very neatly: \"I'm lovely and disturbed already, thank you.\"", "All done for today. Somebody's humming in there.", "The sign says COME BACK TOMORROW. There's a little drawing of tomorrow on it."][hash(id + s.fixup.today()) % 3]])
	elif not s.fixup.quiet(): await g.talk(["Not now. There's something that won't wait."])
	else:
		G.flags["stay"] = {"key": d.key, "ch": mini(visits(d.key), 3), "back": G.step_id, "hour": G.hour, "door": id, "seed": randi() % 1000000}
		for f: String in G.flags.keys():
			if f.begins_with("v_") or f.begins_with("r_"): G.flags.erase(f)
		add_steps()
		Sound.play("key")
		s.n = s.index[_first]
		await g.go("dream_" + d.key, "in", 225.0, "", ["Cabin " + "ABCD"[int(id.right(1)) - 1], d.titles[int(G.flags.stay.ch)]])
		await s.begin_step()
	return true


var _first := ""


func clear_steps() -> void:
	while s.steps[-1].id.begins_with("v_") or s.steps[-1].id.begins_with("r_"):
		s.index.erase(s.steps[-1].id)
		s.steps.pop_back()


func add_steps() -> void:
	clear_steps()
	var q: Dictionary = G.flags.stay
	var d: Cabin = dreams[q.key]
	d.ch = int(q.ch)
	_first = ""
	for st: Dictionary in d.stay(int(q.seed)):
		if not st.id.begins_with("r_"): st.id = "v_%s_%s" % [d.key, st.id]
		st.place = "dream_" + d.key
		if _first == "": _first = st.id
		s.index[st.id] = s.steps.size()
		s.steps.append(st)


## When a saved game's in the middle of one.
func resume() -> void:
	if on() and dreams.has(G.flags.stay.key):
		add_steps()
		if not s.index.has(G.step_id): G.step_id = _first
	elif G.step_id.begins_with("v_") or on():
		G.step_id = G.flags.get("stay", {}).get("back", "rest")
		G.flags["stay"] = {}


func finish(d: Cabin) -> void:
	var q: Dictionary = G.flags.stay
	var all: Dictionary = G.flags.get("cabins", {})
	all[d.key] = visits(d.key) + 1
	G.flags["cabins"] = all
	var gone: Dictionary = G.flags.get("stayed", {})
	gone[q.door] = s.fixup.today()
	G.flags["stayed"] = gone
	G.flags["stay"] = {}
	clear_steps()
	G.step_id = q.back
	s.rounds.doorstep.resume()
	s.n = s.index.get(q.back, s.index["rest"])
	s.now = s.steps[s.n]
	G.step_id = s.now.id
	G.hour = float(q.hour)
	await g.go("town", q.door, 20.0)
	settle()
	await g.talk(d.bye())
	g.tip([6.0, 7.5, 11.0, 5.0][d.ch] + int(q.seed) % 5 * 0.5)
	if d.ch == 2: g.postcard()
	await s.begin_step()


## Out and about: everybody who's stayed has somewhere they like to stand.
func settle() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p): return
	for d: Cabin in dreams.values():
		var v := visits(d.key)
		var id := "@" + d.guest
		if v == 0:
			p.remove(id)
			continue
		var o := d.dressed(v)
		if p.things.has(id):
			if p.things[id].node.get_meta("dressed", {}) == o: continue
			p.remove(id)
		var n := p.put(Cast.THINGS[d.guest][0], d.stand[0], d.stand[1], d.stand[2], o, {"id": id, "name": d.guest, "free": true})
		n.set_meta("dressed", o)
		p.things[id].reach = 2.0


func chat(who: String) -> bool:
	for d: Cabin in dreams.values():
		if d.guest != who: continue
		var l := d.chats(visits(d.key))
		var k: int = s._seen_lines.get("cabin" + who, 0)
		s._seen_lines["cabin" + who] = k + 1
		var line: Variant = l[k % l.size()]
		await g.talk(line if line is Array else [[who, line]])
		return true
	return false


## How many of them have had their three.
func settled() -> int: return dreams.keys().filter(func(k: String) -> bool: return visits(k) >= 3).size()
