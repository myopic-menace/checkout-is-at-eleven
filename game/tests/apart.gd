extends Node
const FINE := [["pool", "bed"], ["couch", "d_ball"], ["d_weedrock", "d_paperboat"], ["d_tenement", "boxes"]] # they're meant to be
const ROWS := ["bar"] # they join up
## Looks for solid things standing in one another, and somewhere to come in, in every place there is.
## godot --headless --path game res://tests/apart.tscn


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	var bad := 0
	var all := ["town", "town", "town", "hall"] # once for each sort of motel it can be
	for d: String in g.story.dreams: all.append("dream_" + d)
	G.flags["fixed"] = {} # and with the motel all mended
	for id: String in Fixup.JOBS: G.flags.fixed[id] = true
	G.flags["regulars"] = {} # and everything anybody's ever left there
	for k: String in Stories.ALL: G.flags.regulars[k] = Stories.ALL[k].ch.size()
	G.flags["choices"] = {}
	for k: String in Strays.ALL: G.flags.choices[k] = ["loose", 1]
	G.flags["visitors"] = {}
	for k: String in Visitors.ALL: G.flags.visitors[k] = 3
	var sort := 0
	for which: String in all:
		if which == "town":
			for spot: String in Manner.SPOTS: g.story.manner.book().out[spot] = Manner.KINDS[sort]
			sort += 1
		var p: Place = g.story.make(which)
		add_child(p)
		if not p.spots.has("in") or p.floor_at(p.spots["in"]) <= Place.NONE + 1.0 or p.hits(p.spots["in"], 0.3):
			bad += 1
			print("%s: there's nowhere to come in" % which)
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
		p.free()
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
