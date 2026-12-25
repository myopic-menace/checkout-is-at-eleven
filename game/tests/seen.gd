extends Node
## Can you see what you're after? At every step of every dream, looks from what's wanted, and from where you'd stand to use it,
## back along the way the camera looks, and says what's in between.
## And whether what's written on things can be read: the camera never goes around to the other side.
## godot --headless --path game res://tests/seen.tscn [-- --only=breakfast,dog --all]

const EYE := Vector3(0.5997, 0.5299, 0.5997) # towards the camera, from anywhere: see stage.gd
const MEANT := ["breakfast steam", "fog boat"] # steam to be cleared, and boats to be found in fog
const TURNED := ["library 11", "balloon NORB", "balloons HI", "traffic 2", "snowman ICE", "eleven 11"] # doors from behind, and things that swing about
var _solid := {} # a mesh -> something that can be asked whether a line goes through it
var _said := {}


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	g.set_process(false)
	var only := ""
	var every := "--all" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--only="): only = a.get_slice("=", 1)
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.path = "user://seen.json"
	var s := g.story
	s._hand_out()
	for d: Dream in s.dreams.values(): d.g = g
	var bad := 0
	for key: String in s.dreams.keys():
		if only != "" and key not in only.split(","): continue
		for st: Dictionary in s.steps.filter(func(q: Dictionary) -> bool: return q.get("place", "") == "dream_" + key):
			s.n = s.index[st.id]
			s.now = st
			G.step_id = st.id
			G.day = st.get("day", G.day)
			bad += await _look(g, s.dreams[key], st, every)
	for key: String in s.cabins.dreams.keys():
		if only != "" and key not in only.split(","): continue
		for ch in 3:
			G.flags["stay"] = {"key": key, "ch": ch, "back": "rest", "hour": 9.0, "door": "door21", "seed": 3}
			s.cabins.add_steps()
			for st: Dictionary in s.steps.filter(func(q: Dictionary) -> bool: return q.id.begins_with("v_")):
				s.n = s.index[st.id]
				s.now = st
				G.step_id = st.id
				bad += await _look(g, s.cabins.dreams[key], st, every)
			s.cabins.clear_steps()
	for key: String in s.nights.dreams.keys():
		if only != "" and key not in only.split(","): continue
		G.flags["night"] = key
		s.nights.add_steps()
		for st: Dictionary in s.steps.filter(func(q: Dictionary) -> bool: return q.id.begins_with("x_") and q.get("place", "") == "dream_" + key):
			s.n = s.index[st.id]
			s.now = st
			G.step_id = st.id
			bad += await _look(g, s.nights.dreams[key], st, every)
		G.flags.erase("night")
		s.nights.clear_steps()
	if only == "" or "town" in only.split(","): bad += await _town(g)
	print("SEEN: %s" % ("everything" if bad == 0 else "%d hidden" % bad))
	get_tree().quit(0 if bad == 0 else 1)


func _look(g: Game, d: Dream, st: Dictionary, every: bool) -> int:
	G.place = "dream_" + d.key
	var p := d.make()
	g.place = p
	add_child(p)
	await get_tree().process_frame
	await get_tree().process_frame
	var bad := 0
	for id: String in p.things.keys().filter(func(q: String) -> bool: return not q.begins_with("letter") and not q.begins_with("guest") and not q.begins_with("door_")): # the bacon you cross the coffee on was at the bottom of it for months
		var it: Node3D = p.things[id].node
		if is_instance_valid(it) and it.is_visible_in_tree() and it.global_position.y < -8.5: bad += _tell(d.key, st.id, id, "being %.1f down" % it.global_position.y)
	var l := g.story.targets(st)
	if every: l = p.things.keys()
	for id: String in l:
		if not p.things.has(id): continue
		var q: Dictionary = p.things[id]
		var n: Node3D = q.node
		if not is_instance_valid(n) or not n.is_visible_in_tree(): continue
		if n.global_position.y < q.at.y - 2.5 and n.global_position.y < -1.0:
			bad += _tell(d.key, st.id, id, "being %.1f down" % n.global_position.y)
			continue
		d.make_way(q.at, 99.0)
		var all := _boxes(p)
		var box := AABB()
		for m: Array in all:
			if n == m[0] or n.is_ancestor_of(m[0]): box = m[1] if box.size == Vector3.ZERO else box.merge(m[1])
		if box.size == Vector3.ZERO: continue
		var pts := []
		for x: float in [0.25, 0.5, 0.75]:
			for y: float in [0.45, 0.7, 0.92]: for z: float in [0.3, 0.7]: pts.append(box.position + box.size * Vector3(x, y, z))
		bad += _tell(d.key, st.id, id, _hidden(all, pts, n))
		if id.begins_with("soap_") or id.begins_with("sock_"): continue
		var from := 0 # and you, from however many sides it can be used from
		var shut := 0
		var by := ""
		for i in 8:
			var at := p.nearest_free((q.at as Vector3) * Vector3(1, 0, 1) + Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)) * maxf(0.7, q.reach * 0.75))
			at.y = p.floor_at(at)
			if at.y < -9.0 or absf(at.y - q.at.y) > 3.0 and not q.has("tall"): continue
			from += 1
			d.make_way(at, 99.0)
			pts = []
			for x: float in [-0.2, 0.0, 0.2]: for y: float in [0.5, 0.9, 1.3, 1.6]: pts.append(at + Vector3(x, y, -x))
			var what := _hidden(_boxes(p), pts, null)
			if what != "":
				shut += 1
				by = what
		if from > 0 and shut > from * 0.7: bad += _tell(d.key, st.id, "you, at %s from %d sides of %d" % [id, shut, from], by)
	bad += _lettering(p, d.key, st.id)
	remove_child(p)
	p.free()
	return bad


## The town, and anywhere else that isn't a dream, once for each day and hour there is.
func _town(g: Game) -> int:
	var bad := 0
	var s := g.story
	var been := {}
	for st: Dictionary in s.steps:
		var where: String = st.get("place", "town")
		if where.begins_with("dream_"): continue
		G.day = st.get("day", G.day)
		G.hour = st.get("hour", G.hour)
		if been.has([where, G.day, G.hour]): continue
		been[[where, G.day, G.hour]] = true
		s.n = s.index[st.id]
		s.now = st
		G.step_id = st.id
		G.place = where
		var p := s.make(where)
		g.place = p
		add_child(p)
		if st.get("start") is Callable: st.start.call()
		await get_tree().process_frame
		await get_tree().process_frame
		bad += _lettering(p, where, st.id)
		remove_child(p)
		p.free()
	return bad


## Anything written on something, if none of its sides that say so are towards you.
func _lettering(p: Place, key: String, step: String) -> int:
	var l := p.find_children("*", "Label3D", true, false).filter(func(t: Label3D) -> bool: return t.is_visible_in_tree() and t.billboard == BaseMaterial3D.BILLBOARD_DISABLED)
	var fine := {}
	for t: Label3D in l: if t.global_basis.z.normalized().dot(EYE) > 0.12: fine["%d %s" % [t.get_parent().get_instance_id(), t.text]] = true
	var bad := 0
	for t: Label3D in l:
		var says := t.text.replace("\n", " ")
		if fine.has("%d %s" % [t.get_parent().get_instance_id(), t.text]) or _said.has(key + says) or TURNED.any(func(q: String) -> bool: return (key + " " + says).begins_with(q)): continue
		_said[key + says] = true
		print("AWAY %s %s: \"%s\" on %s at %s" % [key, step, says, t.get_parent().get_meta("kind", "something"), t.global_position.snappedf(0.1)])
		bad += 1
	return bad


## Every mesh there is, and the box it's in.
func _boxes(p: Place) -> Array:
	var all := []
	for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
		if m.mesh and m.is_visible_in_tree(): all.append([m, m.global_transform * m.get_aabb()])
	return all


func _tell(key: String, step: String, what: String, by: String) -> int:
	if MEANT.any(func(m: String) -> bool: return m.get_slice(" ", 0) == key and m.get_slice(" ", 1) in what): return 0
	if by == "" or _said.has(key + what): return 0
	_said[key + what] = true
	print("HIDDEN %s %s: %s, by %s" % [key, step, what, by])
	return 1


## What's in the way, if hardly any of it's to be seen.
func _hidden(all: Array, pts: Array, mine: Node3D) -> String:
	var shut := 0
	var who := {}
	for at: Vector3 in pts:
		for m: Array in all:
			if mine and (mine == m[0] or mine.is_ancestor_of(m[0])): continue
			var b: AABB = m[1]
			if not b.intersects_segment(at, at + EYE * 90.0): continue
			var mesh: Mesh = m[0].mesh
			if not _solid.has(mesh): _solid[mesh] = mesh.generate_triangle_mesh()
			var tri: TriangleMesh = _solid[mesh]
			if tri == null: continue
			var inv: Transform3D = m[0].global_transform.affine_inverse()
			if tri.intersect_ray(inv * at, (inv.basis * EYE).normalized()).is_empty(): continue
			shut += 1
			var k := "%s %s %s" % [m[0].name, m[0].global_position.snappedf(0.1), b.size.snappedf(0.1)]
			who[k] = int(who.get(k, 0)) + 1
			break
	if shut < pts.size() * 0.85: return ""
	return str(who)
