extends Node
const FINE := [["pool", "bed"], ["couch", "d_ball"], ["d_weedrock", "d_paperboat"], ["d_tenement", "boxes"]] # they're meant to be
const ROWS := ["bar"] # they join up
## Looks for solid things standing in one another, and somewhere to come in, in every place there is.
## godot --headless --path game res://tests/apart.tscn


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	var bad := 0
	Nods.always = true
	var all := ["plain", "town", "town", "town", "hall"] # nothing mended, and then once for each sort of motel it can be
	for d: String in g.story.dreams: all.append("dream_" + d)
	G.flags["regulars"] = {} # and everything anybody's ever left there
	for k: String in Stories.ALL: G.flags.regulars[k] = Stories.ALL[k].ch.size()
	G.flags["choices"] = {}
	for k: String in Strays.ALL: G.flags.choices[k] = ["loose", 1]
	G.flags["visitors"] = {}
	for k: String in Visitors.ALL: G.flags.visitors[k] = 3
	var sort := 0
	for which: String in all:
		G.flags["fixed"] = {}
		if which != "plain": # with the motel all mended
			for id: String in Fixup.JOBS: G.flags.fixed[id] = true
		if which == "town":
			for spot: String in Manner.SPOTS: g.story.manner.book().out[spot] = Manner.KINDS[sort]
			sort += 1
		var p: Place = g.story.make("town" if which == "plain" else which)
		add_child(p)
		if not p.spots.has("in") or p.floor_at(p.spots["in"]) <= Place.NONE + 1.0 or p.hits(p.spots["in"], 0.3):
			bad += 1
			print("%s: there's nowhere to come in %s %s" % [which, p.floor_at(p.spots["in"]), p.hits(p.spots["in"], 0.3)])
		var l := p.stood
		for i in l.size():
			for j in range(i + 1, l.size()):
				if [l[i][0], l[j][0]] in FINE or l[i][0] == l[j][0] and (l[i][1].is_equal_approx(l[j][1]) or l[i][0] in ROWS): continue
				var deep := _in(l[i], l[j])
				if deep > 1.05: # any less is only leaning
					bad += 1
					print("%s: %s at %s is %.1f m into %s at %s" % [which, l[i][0], l[i][1].snappedf(0.1), deep, l[j][0], l[j][1].snappedf(0.1)])
		if which == "town": # and all of it's got to be got to
			for id: String in p.things:
				var t: Dictionary = p.things[id]
				if t.has("door") or not t.get("use", true): continue
				var at: Vector3 = t.at * Vector3(1, 0, 1)
				var way := p.path(p.spots["in"], at)
				if way.is_empty() or way[-1].distance_to(at) > t.get("reach", 1.5) + 0.3:
					bad += 1
					print("town: can't get to %s at %s" % [id, at.snappedf(0.1)])
		if which in ["plain", "town"]: # wherever the cats like to be, too
			for k: String in Cats.ALL:
				for q: Array in Cats.SPOTS.get(k, Cats.PERCHES):
					var at := Vector3(q[0], 0, q[1])
					if k != "Alice": at = p.nearest_free(at)
					var way := p.path(p.spots["in"], at)
					if way.is_empty() or way[-1].distance_to(at) > (1.7 if k == "Alice" else 1.25) or at.distance_to(Vector3(q[0], 0, q[1])) > 0.6:
						bad += 1
						print("town: %s can't be petted at %s" % [k, q.slice(0, 2)])
		if which in ["plain", "town"]: bad += unseen(which, p)
		else: unseen(which, p) # only to be looked at: behind a door can be the joke
		p.free()
	bad += town(g)
	print("APART PASSED" if bad == 0 else "APART FAILED: %d" % bad)
	get_tree().quit(bad)


## How far one's got into the other, seen from above.
func _in(a: Array, b: Array) -> float:
	if absf(a[1].y - b[1].y) > 1.0: return 0.0
	var least := INF
	var d := Vector2(b[1].x - a[1].x, b[1].z - a[1].z)
	for turn: float in [a[2], a[2] + 90.0, b[2], b[2] + 90.0]:
		var ax := Vector2.from_angle(-deg_to_rad(turn))
		var deep := -absf(d.dot(ax))
		for q: Array in [a, b]:
			var along := Vector2.from_angle(-deg_to_rad(q[2]))
			deep += absf(along.dot(ax)) * q[3].x / 2.0 + absf(along.orthogonal().dot(ax)) * q[3].y / 2.0
		least = minf(least, deep)
	return least


const EYE := Vector3(0.6, 0.53, 0.6) # the way to the camera


## What's behind a building or something big, where you'd never see it.
func hidden(p: Place, at: Vector3, high := 0.8) -> String:
	var a := at + Vector3(0, high, 0)
	for i in range(4, 80):
		var q := a + EYE * i * 0.1
		for id: String in p.houses:
			var r := Rect2(p.houses[id].rect)
			if p.houses[id].o.get("roof", "") != "none" and q.y < 3.1 and r.has_point(Vector2(q.x, q.z)) and not r.has_point(Vector2(at.x, at.z)): return id
		for s: Array in p.stood:
			if s[0] == "d_stand" or s[5] < 1.7 or s[3].x < 0.9 or s[3].y < 0.5 or s[1].distance_to(at) < 0.5: continue
			var v := Vector2(q.x - s[1].x, q.z - s[1].z).rotated(deg_to_rad(s[2]))
			var thin := 0.3 if s[0] in ["pine", "tree"] else 0.45
			if absf(v.x) < s[3].x * thin and absf(v.y) < s[3].y * thin and q.y - s[1].y < s[5] * 0.8: return s[0]
	return ""


func unseen(which: String, p: Place) -> int:
	var n := 0
	for id: String in p.things:
		var by := hidden(p, p.things[id].at)
		if by != "":
			n += 1
			print("%s: %s at %s is behind the %s" % [which, id, p.things[id].at.snappedf(0.1), by])
	return n


## Everybody in town, at every step of the story: not in one another, not in the furniture, and not behind anything.
func town(g: Game) -> int:
	var t: Town = g.story.town
	var p: Place = g.story.make("town")
	add_child(p)
	G.place = "town"
	var said := {}
	for st: Dictionary in g.story.steps:
		g.story.n = g.story.index[st.id]
		g.story.now = st
		G.step_id = st.id
		G.day = st.get("day", G.day)
		for hour: float in ([8.0, 14.0, 20.0] if st.id == "rest" else [st.get("hour", G.hour)]):
			G.hour = hour
			t._part = ""
			t.settle()
			for a: String in p.folk:
				var f: Person = p.folk[a]
				var by := hidden(p, f.position, 0.9 if f.pose == "stand" else 0.5)
				if by != "": said["%s at %s is behind the %s" % [a, f.position.snappedf(0.1), by]] = st.id
				if f.pose == "stand" and p.hits(f.position, 0.15): said["%s at %s is standing in something" % [a, f.position.snappedf(0.1)]] = st.id
				for b: String in p.folk:
					if a < b and f.position.distance_to(p.folk[b].position) < 0.7: said["%s and %s are in one another at %s" % [a, b, f.position.snappedf(0.1)]] = st.id
	for w: String in said: print("town, %s: %s" % [said[w], w])
	return said.size()
