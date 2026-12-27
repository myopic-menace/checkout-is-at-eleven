class_name Place
extends Node3D
## A map: ground, buildings, props, people, what blocks the way and what can be seen.
## One tile is one metre. Walls stand on the edges between tiles.

const TALL := 2.6
const SHUT := 14 # a room you've never seen into, in a building with its roof off
const CUT := 0.32

var key := ""
var w := 40
var d := 40
var sky := true # false aboard ships and underground
var tint := Color("8fa0c8") # the light that is always there
var glow := 0.35 # how strong it is
var tune := "" # music
var beyond := true # the ground goes on past the edge of the map
var beyond_y := 0.0 # how high up it is out there. Below nothing it's the sea, and that goes a long way
var trees: Array = [] # and this is what stands on it: [[prop, options]]
var bright := false # a dream: nothing is hidden
var light := {} # and its light: bg, sun, se, rot, amb, ae, sat
var zoom := 0.0 # how far off to look from, when it isn't the usual
var cliff := Color(0, 0, 0, 0) # what the ground is made of, seen from the side
var cliff_p := 12
var low := 0.0 # how far down the sides go at the edge of everything
var glows := {} # ground patterns that light up: pattern -> how much
var hi := PackedFloat32Array() # how high the floor is, by the half metre. Empty where it's flat
var snow := false # under a foot of it
var _white: ImageTexture # where it lies: everywhere there is no roof
var rooms: Array[Dictionary] = []
var hums: Array[Node3D] = [] # what makes a noise by itself, for as long as it's there: see earshot.gd
var room_at := PackedInt32Array()
var edges := {} # Vector3i(x, z, dir): dir 0 lies along x on the north side of the tile, 1 along z on its west side
var houses := {}
var blocks := {} # tile -> [Rect2]
var _holds := {} # and which of those tiles something's in, by its instance id
var things := {} # id -> Dictionary(node, at, name, reach, look)
var folk := {} # name -> Person
var spots := {} # name -> Vector3
var doors: Array[Dictionary] = []
var grid := AStarGrid2D.new()
var inside := -2
var inside_house := ""

var _ground_c := PackedColorArray()
var _ground_p := PackedByteArray()
var _ground_h := PackedFloat32Array()
var _seen_now := PackedByteArray()
var _seen_ever := PackedByteArray()
var _img: PackedByteArray
var _old: PackedByteArray
var _tex: Array[ImageTexture] = []
var _flip := 0
var _ray := 0
var _mix := 1.0
var _still: Node3D # props that never move, by the hundred
var _outdoors: Array = [] # shop signs, which go when their house is opened up
var _writing: Array = [] # words out of doors, which don't go dark by themselves
var _hushed := false
var _indoors: Array = [] # props under a roof, hidden until their spot has been seen
var _tufts: Array[Transform3D] = []


func size_up(name_: String, ww: int, dd: int, c: Color, pat: int) -> void:
	key = name_
	name = name_
	w = ww
	d = dd
	room_at.resize(w * d)
	room_at.fill(-1)
	_ground_c.resize(w * d)
	_ground_c.fill(c)
	_ground_p.resize(w * d)
	_ground_p.fill(pat)
	_ground_h.resize(w * d)
	_ground_h.fill(0.0)
	_still = Node3D.new()
	add_child(_still)


func ground(x: int, z: int, ww: int, dd: int, c: Color, pat: int) -> void:
	for j in range(maxi(z, 0), mini(z + dd, d)):
		for i in range(maxi(x, 0), mini(x + ww, w)):
			_ground_c[j * w + i] = c
			_ground_p[j * w + i] = pat


# ---------------------------------------------------------------- high and low

const STEP := 0.72 # how high a step can be hopped up
const NONE := -99.0 # no floor at all


func _heights() -> void:
	if hi.is_empty():
		hi.resize(w * d * 4)
		hi.fill(0.0)


## Lifts a block of ground, sides and all.
func raise(x: int, z: int, ww: int, dd: int, h: float, c := Color(0, 0, 0, 0), pat := -1) -> void:
	walk(x, z, ww, dd, h)
	for j in range(maxi(z, 0), mini(z + dd, d)):
		for i in range(maxi(x, 0), mini(x + ww, w)):
			_ground_h[j * w + i] = h
			if pat >= 0:
				_ground_c[j * w + i] = c
				_ground_p[j * w + i] = pat


## The same, round.
func mound(cx: float, cz: float, r: float, h: float, c := Color(0, 0, 0, 0), pat := -1) -> void:
	for j in range(maxi(floori(cz - r), 0), mini(ceili(cz + r), d)):
		for i in range(maxi(floori(cx - r), 0), mini(ceili(cx + r), w)):
			if Vector2(i + 0.5 - cx, j + 0.5 - cz).length() <= r:
				raise(i, j, 1, 1, h, c, pat)


## Where the feet go on top of something that's drawn some other way.
func walk(x: float, z: float, ww: float, dd: float, h: float) -> void:
	_heights()
	for j in range(maxi(roundi(z * 2), 0), mini(roundi((z + dd) * 2), d * 2)):
		for i in range(maxi(roundi(x * 2), 0), mini(roundi((x + ww) * 2), w * 2)):
			hi[j * w * 2 + i] = h


func walk_round(cx: float, cz: float, r: float, h: float) -> void:
	_heights()
	for j in range(maxi(floori((cz - r) * 2), 0), mini(ceili((cz + r) * 2), d * 2)):
		for i in range(maxi(floori((cx - r) * 2), 0), mini(ceili((cx + r) * 2), w * 2)):
			if Vector2(i * 0.5 + 0.25 - cx, j * 0.5 + 0.25 - cz).length() <= r:
				hi[j * w * 2 + i] = h


## A slope, from h0 at the low end of x (or z) to h1 at the high end.
func ramp(x: float, z: float, ww: float, dd: float, h0: float, h1: float, along_x := true) -> void:
	_heights()
	for j in range(maxi(roundi(z * 2), 0), mini(roundi((z + dd) * 2), d * 2)):
		for i in range(maxi(roundi(x * 2), 0), mini(roundi((x + ww) * 2), w * 2)):
			var k := (i * 0.5 + 0.25 - x) / ww if along_x else (j * 0.5 + 0.25 - z) / dd
			hi[j * w * 2 + i] = lerpf(h0, h1, clampf(k, 0, 1))


## Nothing there: the sky, or the sea.
## Whether that bit of ground is still what the whole place was laid with.
func ground_c(x: float, z: float) -> bool:
	return _ground_c[clampi(floori(z), 0, d - 1) * w + clampi(floori(x), 0, w - 1)] == _ground_c[0] and floor_at(Vector3(x, 0, z)) > -0.1

func hole(x: int, z: int, ww: int, dd: int) -> void:
	raise(x, z, ww, dd, NONE, Color(0, 0, 0, 0), 0)


func floor_at(p: Vector3) -> float:
	if hi.is_empty(): return 0.0
	return hi[clampi(floori(p.z * 2), 0, d * 2 - 1) * w * 2 + clampi(floori(p.x * 2), 0, w * 2 - 1)]


## Whether something up in the air is in the building you're in, or between you and the picture of it. No weather there.
func over_home(at: Vector3) -> bool:
	if inside_house == "": return false
	var r := Rect2(houses[inside_house].rect).grow(0.2)
	for i in 6:
		var low := at.y * i / 5.0 * 1.13 # the way it's looked at, on its way down to the floor
		if r.has_point(Vector2(at.x - low, at.z - low)): return true
	return false


func steep(a: Vector3, b: Vector3) -> bool:
	return not hi.is_empty() and absf(floor_at(b) - floor_at(a)) > STEP


# ---------------------------------------------------------------- buildings

func house(id: String, x: int, z: int, ww: int, dd: int, o := {}) -> void:
	houses[id] = {"rect": Rect2i(x, z, ww, dd), "o": o, "lines": [], "roof": null}


func room(house_: String, name_: String, x: int, z: int, ww: int, dd: int, floor_c: Color, floor_p: int, wall_c: Color, wall_p := 0) -> void:
	var n := rooms.size()
	rooms.append({"name": name_, "house": house_, "rect": Rect2i(x, z, ww, dd), "wall": wall_c, "wall_p": wall_p})
	ground(x, z, ww, dd, floor_c, floor_p)
	for j in range(z, z + dd):
		for i in range(x, x + ww):
			room_at[j * w + i] = n
	for i in range(x, x + ww):
		_edge(i, z, 0, house_)
		_edge(i, z + dd, 0, house_)
	for j in range(z, z + dd):
		_edge(x, j, 1, house_)
		_edge(x + ww, j, 1, house_)


func _edge(x: int, z: int, dir: int, house_: String) -> void:
	var k := Vector3i(x, z, dir)
	if not edges.has(k):
		edges[k] = {"kind": "wall", "house": house_}


func door(x: int, z: int, dir: int, o := {}) -> void:
	var k := Vector3i(x, z, dir)
	assert(edges.has(k), "no wall for a door at %s in %s" % [k, key])
	edges[k]["kind"] = "door"
	var leaf := Node3D.new()
	leaf.position = Vector3(x, 0, z)
	leaf.rotation.y = 0.0 if dir == 0 else -PI / 2
	add_child(leaf)
	var m := Kit.Mesher.new()
	var c := Color(o.get("c", "7a5638"))
	if o.get("style", "") == "ship":
		m.soft(Vector3(0.5, 1.05, 0), Vector3(0.96, 2.08, 0.09), 0.04, Color(o.get("c", "b8b0cc")))
		m.box(Vector3(0.5, 1.05, 0), Vector3(0.04, 1.9, 0.11), Color("5a4a6a"))
		m.ball(Vector3(0.8, 1.1, 0), Vector3(0.05, 0.05, 0.07), Color("8affc8"), 0, 1.5)
	else:
		m.box(Vector3(0.5, 1.03, 0), Vector3(0.94, 2.06, 0.06), c, 1)
		for y: float in [0.55, 1.5]:
			m.box(Vector3(0.5, y, 0), Vector3(0.66, 0.7, 0.08), c.lightened(0.07), 1)
		m.ball(Vector3(0.86, 1.0, 0), Vector3(0.04, 0.04, 0.07), Color("d0a848"))
	var mesh := Kit.show(m.done())
	leaf.add_child(mesh)
	var dd := {"edge": k, "leaf": leaf, "open": 0.0, "lock": o.get("lock", ""), "id": o.get("id", ""), "style": o.get("style", ""), "at": Vector3(x + (0.5 if dir == 0 else 0.0), 0, z + (0.5 if dir == 1 else 0.0)), "house": edges[k]["house"]}
	doors.append(dd)
	if dd.id != "":
		things[dd.id] = {"node": leaf, "at": dd.at, "name": o.get("name", "Door"), "reach": 1.3, "look": o.get("look", ""), "door": dd}


func window(x: int, z: int, dir: int, n := 1) -> void:
	for i in n:
		var k := Vector3i(x + (i if dir == 0 else 0), z + (i if dir == 1 else 0), dir)
		if edges.has(k):
			edges[k]["kind"] = "window"


func gap(x: int, z: int, dir: int, n := 1) -> void:
	for i in n:
		edges.erase(Vector3i(x + (i if dir == 0 else 0), z + (i if dir == 1 else 0), dir))


func unlock(id: String) -> void:
	for dd in doors:
		if dd.id == id and dd.lock != "":
			dd.lock = ""
			_mark_paths()


func lock(id: String, why: String) -> void:
	for dd in doors:
		if dd.id == id:
			dd.lock = why
			_mark_paths()


# ---------------------------------------------------------------- props and people

## Puts a prop down. Options: id, name, look (makes it something to use), y, free (does not block), s (size).
func put(kind: String, x: float, z: float, turn := 0.0, o := {}, use := {}) -> Node3D:
	var up := float(use.get("y", 0.0))
	if kind == "bulb" and up >= 1.0: # it's the light that's up there, and it's a proper lamp if there's a ceiling
		kind = "ceiling" if x >= 0 and z >= 0 and x < w and z < d and room_at[int(z) * w + int(x)] >= 0 else "tube"
		up -= 0.15
	var n := Kit.prop(kind, o)
	n.set_meta("kind", kind)
	n.position = Vector3(x, up + maxf(floor_at(Vector3(x, 0, z)), -9.0), z)
	n.rotation.y = deg_to_rad(turn)
	if use.has("s"):
		n.scale = Vector3.ONE * float(use["s"])
	_still.add_child(n)
	if Earshot.KINDS.has(kind): hums.append(n)
	var s: Vector3 = n.get_meta("size")
	if kind in ["poster", "picture", "clock", "notice", "nowserving", "window", "board", "cork", "phone", "curtain", "d_num", "d_keys", "d_leak", "d_ajar", "m_guests", "m_review", "m_boards", "m_porch", "m_winbox", "h_strings", "x_hanger", "x_rota", "hw_doorcard"]:
		n.set_meta("wall", true)
	if not use.get("free", false) and s.x > 0.0 and s.z > 0.15 and use.get("y", 0.0) < 0.8:
		block(n.position, s * float(use.get("s", 1.0)), turn, n)
	if s.x > 0.3 and s.z > 0.3 and s.y > 0.3 and use.get("y", 0.0) < 0.3 and not n.has_meta("wall"): stood.append([kind, n.position, turn, Vector2(s.x, s.z) * float(use.get("s", 1.0)), n, s.y * float(use.get("s", 1.0))])
	if use.has("id"):
		add_thing(use["id"], n, use.get("name", kind.capitalize()), use.get("look", ""), use.get("reach", 0.75 + maxf(s.x, s.z) * 0.5))
	if not _parts.is_empty() and (n.has_meta("wall") or n.has_meta("roof") or up > 0.8) and room_of(n.position + n.basis.z.normalized() * 0.3) < 0: # it's gone up since you got here
		_sort_part(n)
		for id: String in _round: _swap(id, true)
	return n


const THIN := ["lamppost", "pine", "tree", "d_line", "d_bigwash"] # what's thinned out when it's in front of somebody who's talking

var _thinned := {} # each of them that is, or was a moment ago -> how much
var _thin_in := 0.0


## Lets you see through posts, trees and washing to these spots, and puts them back when there aren't any. `but` is what's to be looked at itself.
func see_through(spots: Array[Vector3], but: Array, dt: float) -> void:
	_thin_in -= dt
	if _thin_in <= 0.0 and not spots.is_empty():
		_thin_in = 0.2
		for n: Node in _still.get_children():
			if n.get_meta("kind", "") in THIN and not n in but and not _thinned.has(n) and _hides(n, spots): _thinned[n] = 0.0
	for n: Variant in _thinned.keys():
		if not is_instance_valid(n):
			_thinned.erase(n)
			continue
		var want := 0.8 if not spots.is_empty() and _hides(n, spots) else 0.0
		if _thinned[n] == want and want > 0.0: continue
		_thinned[n] = move_toward(_thinned[n], want, dt * 4.0)
		var gone: bool = want == 0.0 and _thinned[n] == 0.0
		var all: Array = n.find_children("*", "GeometryInstance3D", true, false)
		all.append(n)
		for m: Variant in all:
			if not m is GeometryInstance3D or not m.material_override in [Kit.solid, Kit.building]: continue
			m.material_override = Kit.solid if gone else Kit.building
			m.set_instance_shader_parameter("thin", _thinned[n])
		if gone: _thinned.erase(n)


func _hides(n: Node3D, spots: Array[Vector3]) -> bool:
	var s: Vector3 = n.get_meta("size", Vector3.ONE) * n.scale
	var box := AABB(Vector3(-s.x / 2.0, 0, -s.z / 2.0), s).grow(0.25)
	var back := (n.global_transform.orthonormalized()).affine_inverse()
	for p in spots:
		for high: float in [0.3, 1.0, 1.7]: # feet, middle and face
			var from := p + Vector3(0, high, 0) + EYE * 0.4
			if box.intersects_segment(back * from, back * (from + EYE * 14.0)) != null: return true
	return false


var stood := [] # what's standing where, and how much room it takes: tests/apart.gd looks for things in one another

const EYE := Vector3(0.6, 0.53, 0.6) # the way to the camera


## What somewhere's behind, a building or something big, so that you'd never see it from here. Nothing, mostly.
func behind(at: Vector3, high := 0.8) -> String:
	var a := at + Vector3(0, high, 0)
	var tall := stood.filter(func(s: Array) -> bool: return is_instance_valid(s[4]) and s[0] != "d_stand" and s[5] >= 1.7 and s[3].x >= 0.9 and s[3].y >= 0.5 and s[1].distance_to(at) >= 0.5 and s[1].distance_to(at) < 14.0)
	for i in range(4, 80):
		var q := a + EYE * i * 0.1
		for id: String in houses:
			var r := Rect2(houses[id].rect)
			if houses[id].o.get("roof", "") != "none" and q.y < 3.1 and r.has_point(Vector2(q.x, q.z)) and not r.has_point(Vector2(at.x, at.z)): return id
		for s: Array in tall:
			var v := Vector2(q.x - s[1].x, q.z - s[1].z).rotated(deg_to_rad(s[2]))
			var thin := 0.3 if s[0] in ["pine", "tree"] else 0.45
			if absf(v.x) < s[3].x * thin and absf(v.y) < s[3].y * thin and q.y - s[1].y < s[5] * 0.8: return s[0]
	return ""


func add_thing(id: String, n: Node3D, name_: String, look := "", reach := 1.2) -> void:
	things[id] = {"node": n, "at": n.position, "name": name_, "reach": reach, "look": look}


func block(at: Vector3, s: Vector3, turn := 0.0, owner_: Node = null) -> void:
	var side := absf(sin(deg_to_rad(turn))) > 0.7
	var sx := s.z if side else s.x
	var sz := s.x if side else s.z
	var r := Rect2(at.x - sx / 2, at.z - sz / 2, sx, sz)
	for j in range(floori(r.position.y), floori(r.end.y) + 1):
		for i in range(floori(r.position.x), floori(r.end.x) + 1):
			var t := Vector2i(i, j)
			if not blocks.has(t):
				blocks[t] = []
			blocks[t].append([r, owner_])
			if owner_: _holds.get_or_add(owner_.get_instance_id(), []).append(t)
	_moved = grid.region.size.x > 0 # it's been put down since the ways round were worked out


## Takes a prop away, and whatever it blocked with it.
func remove(id: String) -> void:
	if not things.has(id):
		return
	var n: Node3D = things[id]["node"]
	things.erase(id)
	unblock(n)
	stood = stood.filter(func(q: Array) -> bool: return q[4] != n) # or you'd get told about it after it's gone
	n.queue_free()


func blocks_way(n: Node) -> bool: return _holds.has(n.get_instance_id())


func unblock(n: Node) -> void:
	if not blocks_way(n): return # most things don't, and then there's nothing to work out again
	for t: Vector2i in _holds[n.get_instance_id()]: blocks[t] = blocks[t].filter(func(b: Array) -> bool: return b[1] != n)
	_holds.erase(n.get_instance_id())
	_moved = grid.region.size.x > 0 # the ways round are worked out again when somebody next wants one, and not once for every bit that's taken away


func person(who: String, x: float, z: float, turn := 0.0, pose := "stand", name_ := "") -> Person:
	var p := Person.make(name_ if name_ != "" else who, Cast.look(who))
	p.position = Vector3(x, floor_at(Vector3(x, 0, z)), z)
	p.turn(deg_to_rad(turn), true)
	p.pose = pose
	add_child(p)
	var id := p.who
	if folk.has(id):
		drop(id)
	folk[id] = p
	things["@" + id] = {"node": p, "at": p.position, "name": id, "reach": 1.4, "look": "", "person": p}
	return p


func drop(who: String) -> void:
	if folk.has(who):
		folk[who].queue_free()
		folk.erase(who)
		things.erase("@" + who)


func corn(x: int, z: int, ww: int, dd: int, paths: Array = []) -> void:
	for j in range(z, z + dd):
		for i in range(x, x + ww):
			var clear := false
			for r: Rect2i in paths:
				if r.has_point(Vector2i(i, j)):
					clear = true
			if clear:
				continue
			put("corn", i + 0.5, j + 0.5, 0, {"n": (i * 7 + j * 3) % 5})
			block(Vector3(i + 0.5, 0, j + 0.5), Vector3(1, 1, 1))


# ---------------------------------------------------------------- making it solid

func finish() -> void:
	_make_ground()
	if beyond:
		_make_beyond()
	for id: String in houses:
		_make_house(id)
		_shine(id)
	for k: Vector3i in edges:
		var e: Dictionary = edges[k]
		if e.kind != "door":
			var at := Vector3(k.x + 0.5, 0, k.y) if k.z == 0 else Vector3(k.x, 0, k.y + 0.5)
			block(at, Vector3(1, 1, 0.12) if k.z == 0 else Vector3(0.12, 1, 1))
	grid.region = Rect2i(0, 0, w * 2, d * 2)
	grid.cell_size = Vector2(0.5, 0.5)
	grid.offset = Vector2(0.25, 0.25)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	_mark_paths()
	_seen_now.resize(w * d * 4)
	_seen_ever.resize(w * d * 4)
	_img.resize(w * d * 4)
	for i in 2:
		_tex.append(ImageTexture.create_from_image(Image.create_from_data(w * 2, d * 2, false, Image.FORMAT_R8, _img)))
	for n: Node3D in _still.get_children():
		if n.has_meta("wall") and room_of(n.position + n.basis.z.normalized() * 0.3) < 0:
			var back := room_of(n.position - n.basis.z.normalized() * 0.3)
			if back >= 0:
				_outdoors.append([n, rooms[back].house])
		var big: Vector3 = n.get_meta("size", Vector3.ZERO)
		if sky and big.x >= 2.0 and big.y >= 2.0 and room_of(n.position) < 0: # a stall by the front wall would hide the rooms behind it
			for id: String in houses:
				var f := Rect2(houses[id].rect)
				if f.grow_individual(0, 0, 3, 3).has_point(Vector2(n.position.x, n.position.z)): _outdoors.append([n, id])
		elif sky and big.y >= 1.4 and not n.has_meta("wall") and not n.has_meta("roof") and room_of(n.position) < 0:
			for id: String in houses:
				if _over(n, big * n.scale, id): _outdoors.append([n, id])
		var at := n.position + n.basis.z.normalized() * 0.3
		var r := room_of(at)
		if r < 0:
			continue
		if n.has_meta("roof"): # on the top of it, and lifted off with it
			_outdoors.append([n, rooms[r].house])
			continue
		var hang: Variant = null
		if n.has_meta("wall") and r >= 0:
			var side := absf(n.basis.z.normalized().x) > 0.7
			hang = [rooms[r].house, 1 if side else 0, roundi(n.position.x if side else n.position.z)]
		_indoors.append([n, cell(at), hang, rooms[r].house, houses[rooms[r].house].roof != null and _stands_out(n, houses[rooms[r].house].rect)])
	if snow:
		var im := Image.create(w, d, false, Image.FORMAT_R8)
		for z in d:
			for x in w: im.set_pixel(x, z, Color.WHITE if room_at[z * w + x] < 0 else Color.BLACK)
		_white = ImageTexture.create_from_image(im)
		_tufts.clear()
	if not _tufts.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var m := Kit.Mesher.new()
		Props.build("tuft", m, {})
		mm.mesh = m.done()
		mm.instance_count = _tufts.size()
		for i in _tufts.size():
			mm.set_instance_transform(i, _tufts[i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = Kit.solid
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


## Whether a pole or a sign out in front comes between the camera and the floor of a house.
func _over(n: Node3D, big: Vector3, id: String) -> bool:
	if houses[id].o.get("roof", "") == "none": return false
	var f := Rect2(houses[id].rect)
	var along := n.basis.x.normalized() * big.x * 0.5
	for i in range(2, 13):
		var up := big.y * i / 12.0
		for side: float in [-1.0, 0.0, 1.0]:
			var q := n.position + along * side - EYE * (up / EYE.y)
			if f.has_point(Vector2(q.x, q.z)): return true
	return false


func _make_ground() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	for cz in range(0, d, 16):
		for cx in range(0, w, 16):
			var m := Kit.Mesher.new()
			for j in range(cz, mini(cz + 16, d)):
				for i in range(cx, mini(cx + 16, w)):
					var c := _ground_c[j * w + i]
					var p := _ground_p[j * w + i]
					if c.a == 0.0: continue
					var y := _ground_h[j * w + i]
					m.quad(Vector3(i, y, j + 1), Vector3(i + 1, y, j + 1), Vector3(i + 1, y, j), Vector3(i, y, j), c, p, glows.get(p, 0.0), Vector2(i, -j - 1))
					var side := cliff if cliff.a > 0.0 else c.darkened(0.28)
					var yx := low if i == w - 1 else _ground_h[j * w + i + 1] if _ground_c[j * w + i + 1].a > 0.0 else low
					var yz := low if j == d - 1 else _ground_h[(j + 1) * w + i] if _ground_c[(j + 1) * w + i].a > 0.0 else low
					if y - yx > 8.0: # a cliff, in layers
						for b in 7:
							var y1 := lerpf(y, yx, b / 7.0)
							var y0 := lerpf(y, yx, (b + 1) / 7.0)
							m.quad(Vector3(i + 1, y0, j + 1), Vector3(i + 1, y0, j), Vector3(i + 1, y1, j), Vector3(i + 1, y1, j + 1), [side, side.lightened(0.16), side.darkened(0.14), side.lightened(0.06)][b % 4].darkened(b * 0.06), cliff_p, 0.0, Vector2(j, y0))
					elif yx < y: m.quad(Vector3(i + 1, yx, j + 1), Vector3(i + 1, yx, j), Vector3(i + 1, y, j), Vector3(i + 1, y, j + 1), side, cliff_p, 0.0, Vector2(j, yx))
					if y - yz > 8.0: # and round the corner
						for b in 7:
							var y1 := lerpf(y, yz, b / 7.0)
							var y0 := lerpf(y, yz, (b + 1) / 7.0)
							m.quad(Vector3(i, y0, j + 1), Vector3(i + 1, y0, j + 1), Vector3(i + 1, y1, j + 1), Vector3(i, y1, j + 1), [side, side.lightened(0.16), side.darkened(0.14), side.lightened(0.06)][b % 4].darkened(b * 0.06), cliff_p, 0.0, Vector2(i, y0))
					elif yz < y: m.quad(Vector3(i, yz, j + 1), Vector3(i + 1, yz, j + 1), Vector3(i + 1, y, j + 1), Vector3(i, y, j + 1), side.lightened(0.08), cliff_p, 0.0, Vector2(i, yz))
					if p == 6 and room_at[j * w + i] < 0 and rng.randf() < 0.3:
						_tufts.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.15)), Vector3(i + rng.randf(), 0, j + rng.randf())))
			var mi := Kit.show(m.done())
			if hi.is_empty(): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)


## What's past the edge of the map: more of the same, with trees on it, going off into the dark. Nobody can walk there.
func _make_beyond() -> void:
	var far := 14 if beyond_y >= 0.0 else 40
	var m := Kit.Mesher.new()
	var sunk := func(i: int, j: int) -> float: # water that comes up to the edge carries on, as low as it was
		var y := _ground_h[j * w + i]
		return y if y > -2.0 and y < 0.0 else 0.0
	var strip := func(x: float, z: float, ww: float, dd: float, i: int, j: int) -> void:
		var c := _ground_c[j * w + i]
		var p := _ground_p[j * w + i]
		if room_at[j * w + i] >= 0: # the wall of something
			c = _ground_c[0]
			p = _ground_p[0]
		if c.a > 0.0:
			var y := minf(beyond_y, sunk.call(i, j))
			m.quad(Vector3(x, y, z + dd), Vector3(x + ww, y, z + dd), Vector3(x + ww, y, z), Vector3(x, y, z), c, p, 0.0, Vector2(x, -z - dd))
			var up: float = minf(beyond_y, sunk.call(i, j - 1)) - y if dd == 1.0 and j > 0 else 0.0 # the bank behind it
			if up > 0.05: m.quad(Vector3(x, y, z), Vector3(x + ww, y, z), Vector3(x + ww, y + up, z), Vector3(x, y + up, z), _ground_c[(j - 1) * w + i].darkened(0.25), 0)
			up = minf(beyond_y, sunk.call(i - 1, j)) - y if ww == 1.0 and i > 0 else 0.0
			if up > 0.05: m.quad(Vector3(x, y, z + dd), Vector3(x, y, z), Vector3(x, y + up, z), Vector3(x, y + up, z + dd), _ground_c[j * w + i - 1].darkened(0.25), 0)
	for i in w:
		strip.call(i, -far, 1, far, i, 0)
		strip.call(i, d, 1, far, i, d - 1)
	for j in d:
		strip.call(-far, j, far, 1, 0, j)
		strip.call(w, j, far, 1, w - 1, j)
	strip.call(w, d, far, far, w - 1, d - 1)
	strip.call(-far, -far, far, far, 0, 0)
	strip.call(w, -far, far, far, w - 1, 0)
	strip.call(-far, d, far, far, 0, d - 1)
	var mi := Kit.show(m.done())
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var kinds: Array = trees
	if kinds.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key) + 5
	var stood := []
	for k in kinds:
		stood.append([])
	for n in int((w + d) * 1.6):
		var x := rng.randf_range(-9, w + 9)
		var z := rng.randf_range(-9, d + 9)
		if rng.randf() < 0.5: # half of them along each pair of sides
			x = rng.randf_range(-9, -1) if rng.randf() < 0.5 else rng.randf_range(w + 1, w + 9)
		else:
			z = rng.randf_range(-9, -1) if rng.randf() < 0.5 else rng.randf_range(d + 1, d + 9)
		var k := rng.randi() % kinds.size()
		var turn := rng.randf() * TAU
		if maxf(x - w, z - d) > 0.0 and maxf(x - w, z - d) < 5.0 and kinds[k][0] != "bush": # it'd stand in front of everything
			k = kinds.size() - 1
			if kinds[k][0] != "bush": continue
		var road := false
		for q: Vector2 in [Vector2.ZERO, Vector2(1.5, 0), Vector2(-1.5, 0), Vector2(0, 1.5), Vector2(0, -1.5)]:
			if _ground_p[clampi(floori(z + q.y), 0, d - 1) * w + clampi(floori(x + q.x), 0, w - 1)] != 6: road = true
		for o: Transform3D in stood[k]:
			if o.origin.distance_to(Vector3(x, 0, z)) < 2.0: road = true
		if not road:
			stood[k].append(Transform3D(Basis(Vector3.UP, turn), Vector3(x, 0, z)))
	for k in kinds.size():
		if stood[k].is_empty():
			continue
		var t := Kit.Mesher.new()
		Props.build(kinds[k][0], t, kinds[k][1])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = t.done()
		mm.instance_count = stood[k].size()
		for i in stood[k].size():
			mm.set_instance_transform(i, stood[k][i])
		var many := MultiMeshInstance3D.new()
		many.multimesh = mm
		many.material_override = Kit.solid
		add_child(many)


func _side(k: Vector3i, front: bool, h: Dictionary) -> Array:
	# the paint on one side of a wall: the room it faces, or the outside of the house
	var x := k.x if k.z == 0 else (k.x if front else k.x - 1)
	var z := (k.y if front else k.y - 1) if k.z == 0 else k.y
	if x >= 0 and z >= 0 and x < w and z < d:
		var r := room_at[z * w + x]
		if r >= 0:
			return [rooms[r].wall, rooms[r].wall_p]
	return [Color(h.o.get("c", "a8a090")), int(h.o.get("p", 9))]


func _make_house(id: String) -> void:
	var h: Dictionary = houses[id]
	var lines := {}
	for k: Vector3i in edges:
		if edges[k].house == id:
			var lk := Vector2i(k.z, k.y if k.z == 0 else k.x)
			if not lines.has(lk):
				lines[lk] = []
			lines[lk].append(k)
	for lk: Vector2i in lines:
		var full := Kit.Mesher.new()
		var low := Kit.Mesher.new()
		for k: Vector3i in lines[lk]:
			_make_wall(full, k, h, TALL)
			_make_wall(low, k, h, CUT)
		var mesh := full.done()
		var f := Kit.show(mesh)
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var c := Kit.show(low.done())
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.visible = false
		var s := Kit.show(mesh)
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		for n: Node3D in [f, c, s]:
			add_child(n)
		h.lines.append({"dir": lk.x, "at": lk.y, "full": f, "low": c})
	var o: Dictionary = h.o
	if o.get("roof", "gable") != "none":
		var r: Rect2i = h.rect
		var m := Kit.Mesher.new()
		var rc := Color(o.get("rc", "5a4a48"))
		var mid := Vector3(r.position.x + r.size.x / 2.0, TALL, r.position.y + r.size.y / 2.0)
		if o.get("roof", "gable") == "gable":
			var along := r.size.x >= r.size.y
			var span := (r.size.y if along else r.size.x) + 0.9
			var long := (r.size.x if along else r.size.y) + 0.9
			m.at(mid, Vector3(0, 0 if along else 90, 0)).gable(Vector3.ZERO, Vector3(long, span * 0.36, span), rc, 3, Color(o.get("c", "a8a090")), int(o.get("p", 9)))
			if o.get("chimney", false):
				m.loose = true
				m.box(Vector3(long * 0.28, span * 0.3, -span * 0.2), Vector3(0.6, 1.5, 0.6), Color("8a5a4a"), 2)
				m.loose = false
			m.at()
		else:
			m.box(mid + Vector3(0, 0.08, 0), Vector3(r.size.x + 0.16, 0.16, r.size.y + 0.16), rc, 13)
			for q: Array in [[0, -1], [0, 1], [-1, 0], [1, 0]]:
				var along: bool = q[0] == 0
				m.box(mid + Vector3(q[0] * (r.size.x / 2.0 + 0.05), 0.3, q[1] * (r.size.y / 2.0 + 0.05)), Vector3(r.size.x + 0.4 if along else 0.2, 0.55, 0.2 if along else r.size.y + 0.4), Color(o.get("c", "a8a090")).darkened(0.1), 13)
			m.loose = true
			m.box(mid + Vector3(r.size.x * 0.2, 0.5, -r.size.y * 0.15), Vector3(1.3, 0.8, 1.0), Props.STEEL.darkened(0.2))
			m.cyl(mid + Vector3(-r.size.x * 0.25, 0.15, -r.size.y * 0.2), 0.16, 0.16, 0.7, Props.STEEL)
			m.loose = false
		var n := Kit.show(m.done())
		n.layers = 2 # the lamps inside don't shine on it
		add_child(n)
		h.roof = n


## Whether there's a light on in this window after dark. A house has "lit": true, or which of its windows, by how far along they start.
func lit(k: Vector3i, h: Dictionary) -> bool:
	var l: Variant = h.o.get("lit", false)
	return l is bool and l or l is Array and (k.x if k.z == 0 else k.y) in l


## And what comes out of them, onto the ground: one lamp for every three windows or so.
func _shine(id: String) -> void:
	var h: Dictionary = houses[id]
	if not h.o.has("lit"): return
	for k: Vector3i in edges:
		if edges[k].house != id or edges[k].kind != "window" or not lit(k, h): continue
		var on := Vector3i(1, 0, 0) if k.z == 0 else Vector3i(0, 1, 0)
		var n := 0 # which one of a row it is
		var many := 1
		while edges.get(k - on * (n + 1), {}).get("kind", "") == "window": n += 1
		while edges.get(k + on * many, {}).get("kind", "") == "window": many += 1
		many += n
		if n % 3 != (1 if many > 1 else 0): continue
		var r: Rect2i = h.rect
		var out := 1.0 if (k.y if k.z == 0 else k.x) > (r.position.y if k.z == 0 else r.position.x) else -1.0
		var q := Node3D.new() # the lamp's shown and hidden by the hour, so this is what goes when the house is opened up
		q.position = Vector3(k.x, 1.35, k.y) + (Vector3(0.5 if many != 2 else 0.0, 0, out * 0.75) if k.z == 0 else Vector3(out * 0.75, 0, 0.5 if many != 2 else 0.0))
		q.add_child(Kit.lamp(Vector3.ZERO, Color("ffa850"), 2.0, 4.0))
		add_child(q)
		_outdoors.append([q, id])


func _make_wall(m: Kit.Mesher, k: Vector3i, h: Dictionary, tall: float) -> void:
	var e: Dictionary = edges[k]
	var front := _side(k, true, h)
	var back := _side(k, false, h)
	var indoors := room_at[mini(k.y, d - 1) * w + mini(k.x, w - 1)] >= 0 # the front of it is
	var t := 0.06
	var spans: Array = [[0.0, tall]]
	if e.kind == "door":
		spans = [[2.1, tall]] if tall > 2.1 else []
	elif e.kind == "window":
		spans = [[0.0, minf(0.95, tall)]] + ([[2.0, tall]] if tall > 2.0 else [])
	var a := Vector3(k.x, 0, k.y)
	var along := Vector3(1, 0, 0) if k.z == 0 else Vector3(0, 0, 1)
	var out := Vector3(0, 0, 1) if k.z == 0 else Vector3(1, 0, 0) # towards the "front" side
	# walls run a little past their tile so that corners close
	var a0 := a - along * t
	var b0 := a + along * (1.0 + t)
	var cap := Color("1d1a1c")
	# Whatever ends inside another wall stops a hair short of its face, or the two flicker. The same goes for the top, under a roof.
	var hair := 0.01
	var at := Vector3i(k.x, k.y, 1 - k.z)
	var step := Vector3i(1, 0, 0) if k.z == 0 else Vector3i(0, 1, 0)
	var over := Vector3i(0, 1, 0) if k.z == 0 else Vector3i(1, 0, 0) # towards the "front" side
	var a_front := along * (hair if edges.has(at) else 0.0)
	var a_back := along * (hair if edges.has(at - over) else 0.0)
	var b_front := along * (hair if edges.has(at + step) else 0.0)
	var b_back := along * (hair if edges.has(at + step - over) else 0.0)
	var a_end := a_front.max(a_back)
	var b_end := b_front.max(b_back)
	var roofed: bool = tall > CUT and h.o.get("roof", "gable") != "none"
	for s: Array in spans:
		var lo := Vector3(0, s[0], 0)
		var hi := Vector3(0, s[1], 0)
		var u := float(k.x if k.z == 0 else k.y)
		var paint := func(p: Vector3, q: Vector3, side: Array, sgn: float) -> void:
			var o := out * t * sgn
			if (sgn > 0) == (k.z == 0):
				m.quad(p + o + lo, q + o + lo, q + o + hi, p + o + hi, side[0], side[1], 0.0, Vector2(u, s[0]))
			else:
				m.quad(q + o + lo, p + o + lo, p + o + hi, q + o + hi, side[0], side[1], 0.0, Vector2(u, s[0]))
		paint.call(a0 + a_front, b0 - b_front, front, 1.0)
		paint.call(a0 + a_back, b0 - b_back, back, -1.0)
		var o2 := out * t
		var o3 := out * (t - (hair if roofed else 0.0))
		var a1 := a0 + (a_end if roofed else Vector3.ZERO)
		var b1 := b0 - (b_end if roofed else Vector3.ZERO)
		var hi1 := hi - Vector3(0, hair * 2.0 if roofed else 0.0, 0) # and lower, so that nothing shows through between
		var top: Color = cap if s[1] == tall else (front[0] as Color).lightened(0.15)
		if k.z == 0: m.quad(a1 + o3 + hi1, b1 + o3 + hi1, b1 - o3 + hi1, a1 - o3 + hi1, top)
		else: m.quad(b1 + o3 + hi1, a1 + o3 + hi1, a1 - o3 + hi1, b1 - o3 + hi1, top)
		if s[0] > 0.0:
			m.quad(a0 - o2 + lo, b0 - o2 + lo, b0 + o2 + lo, a0 + o2 + lo, (front[0] as Color).darkened(0.4))
		for end: Vector3 in [a0, b0]:
			var sg := -1.0 if end == a0 else 1.0
			var x := end + a_end if end == a0 else end - b_end
			var p1 := x + o2 * sg
			var p2 := x - o2 * sg
			if k.z == 1:
				p1 = x - o2 * sg
				p2 = x + o2 * sg
			var in_ := along * -sg * 0.004 # or it'd fight with the wall it meets
			m.quad(p1 + lo + in_, p2 + lo + in_, p2 + hi + in_, p1 + hi + in_, ((back if indoors else front)[0] as Color).darkened(0.1), 0)
	if e.kind == "window" and tall > 2.0:
		var mid := a + along * 0.5
		var home := lit(k, h)
		var frame := Color("d8d2c2") if h.o.get("roof", "") != "none" else Color("c9c2d6")
		var s1 := Vector3(1, 0, 0) if k.z == 0 else Vector3(0, 0, 1)
		m.box(mid + Vector3(0, 1.47, 0), s1 * 1.0 + Vector3(0, 1.05, 0) + out * 0.03, Color("5f7f92"), 27 if home else 0, 1.15 if home else 0.12)
		m.box(mid + Vector3(0, 1.47, 0), s1 * 0.05 + Vector3(0, 1.05, 0) + out * 0.1, frame)
		m.box(mid + Vector3(0, 1.5, 0), s1 * 1.0 + Vector3(0, 0.05, 0) + out * 0.1, frame)
		m.box(mid + Vector3(0, 0.96, 0), s1 * 1.1 + Vector3(0, 0.06, 0) + out * 0.24, frame)
		m.box(mid + Vector3(0, 2.0, 0), s1 * 1.1 + Vector3(0, 0.07, 0) + out * 0.18, frame)
		for q: float in [-0.48, 0.48]:
			m.box(mid + along * q + Vector3(0, 1.48, 0), s1 * 0.07 + Vector3(0, 1.05, 0) + out * 0.16, frame)


# ---------------------------------------------------------------- walking about

func hits(p: Vector3, r: float) -> bool:
	if p.x < r or p.z < r or p.x > w - r or p.z > d - r:
		return true
	for j in range(floori(p.z - r), floori(p.z + r) + 1):
		for i in range(floori(p.x - r), floori(p.x + r) + 1):
			for b: Array in blocks.get(Vector2i(i, j), []):
				if is_instance_valid(b[1]) and b[1] is Node3D and b[1].has_meta("comes") and not b[1].visible: continue # it hasn't turned up yet
				var q: Rect2 = b[0]
				var c := Vector2(clampf(p.x, q.position.x, q.end.x), clampf(p.z, q.position.y, q.end.y))
				if c.distance_squared_to(Vector2(p.x, p.z)) < r * r:
					return true
	for dd in doors:
		if dd.lock != "" and Vector2(dd.at.x - p.x, dd.at.z - p.z).length() < 0.9:
			var k: Vector3i = dd.edge
			var c := Vector2(clampf(p.x, k.x, k.x + 1), k.y) if k.z == 0 else Vector2(k.x, clampf(p.z, k.y, k.y + 1))
			if c.distance_to(Vector2(p.x, p.z)) < r + 0.05:
				return true
	return false


## Moves something round along `step`, sliding on what it meets.
func slide(p: Vector3, step: Vector3, r := 0.24) -> Vector3:
	if hits(p, r): # already stuck in something: let it walk out
		var free := nearest_free(p)
		return p.move_toward(free, step.length() + 0.02)
	var n := maxi(1, ceili(step.length() / 0.15))
	for i in n:
		var s := step / n
		var reach_ := s.normalized() * 0.2
		if not hits(p + s, r) and not steep(p, p + s) and not steep(p, p + reach_):
			p += s
		elif not hits(p + Vector3(s.x, 0, 0), r) and not steep(p, p + Vector3(s.x + signf(s.x) * 0.15, 0, 0)):
			p.x += s.x
		elif not hits(p + Vector3(0, 0, s.z), r) and not steep(p, p + Vector3(0, 0, s.z + signf(s.z) * 0.15)):
			p.z += s.z
	return p


## How you go yourself: as slide does, but when you're caught on a door frame, a post or a corner with room to go by just to
## the side, you're helped along that way. Straight at a wall, or at something wide, you still stop.
const ELBOW := 0.36
func round_off(p: Vector3, step: Vector3, r := 0.24) -> Vector3:
	var to := slide(p, step, r)
	var far := step.length()
	if far < 0.0001 or (to - p).dot(step) > 0.3 * far * far or hits(p, r): return to
	var way := step / far
	var side := way.cross(Vector3.UP)
	var shut := [false, false]
	for i in range(1, 7):
		var by := ELBOW * i / 6.0
		for k in 2:
			if shut[k]: continue
			var q := p + side * (by if k == 0 else -by)
			if hits(q, r) or steep(p, q): shut[k] = true
			elif not hits(q + way * 0.18, r) and not hits(q + way * 0.36, r) and not hits(q + way * 0.6, r) and not steep(q, q + way * 0.2) and not steep(q + way * 0.2, q + way * 0.6):
				return p.move_toward(q, far)
	return to


var _moved := false


## Where nobody can walk because the floor's gone, or it's too much of a step. It's only looked for again when the floor's moved.
var _steep: Array[Vector2i] = []
var _hi_was := PackedFloat32Array()

func _find_steep() -> void:
	_hi_was = hi.duplicate()
	_steep.clear()
	var ww := w * 2
	var dd := d * 2
	for j in dd:
		for i in ww:
			var h := hi[j * ww + i]
			if h <= NONE or (i > 0 and absf(h - hi[j * ww + i - 1]) > STEP) or (i < ww - 1 and absf(h - hi[j * ww + i + 1]) > STEP) or (j > 0 and absf(h - hi[(j - 1) * ww + i]) > STEP) or (j < dd - 1 and absf(h - hi[(j + 1) * ww + i]) > STEP):
				_steep.append(Vector2i(i, j))


func _mark_paths() -> void: # there's a lot of this, and it's done with somebody watching, so nothing's gone over twice
	_moved = false
	_broad = {}
	grid.fill_solid_region(grid.region, false)
	for t: Vector2i in blocks:
		for b: Array in blocks[t]:
			var r: Rect2 = b[0]
			if floori(r.position.x) != t.x or floori(r.position.y) != t.y: continue # it's in every tile it touches, and this isn't the first
			r = r.grow(0.245)
			var from := Vector2i(maxi(0, ceili(r.position.x * 2 - 0.5)), maxi(0, ceili(r.position.y * 2 - 0.5)))
			var to := Vector2i(mini(w * 2, floori(r.end.x * 2 - 0.5) + 1), mini(d * 2, floori(r.end.y * 2 - 0.5) + 1))
			if to.x > from.x and to.y > from.y: grid.fill_solid_region(Rect2i(from, to - from))
	if not hi.is_empty():
		if _hi_was != hi: _find_steep()
		for c in _steep: grid.set_point_solid(c)
	for dd in doors:
		if dd.lock != "":
			var k: Vector3i = dd.edge
			for i in 2:
				var c := Vector2i(k.x * 2 + i, k.y * 2) if k.z == 0 else Vector2i(k.x * 2, k.y * 2 + i)
				for q: Vector2i in [c, c - (Vector2i(0, 1) if k.z == 0 else Vector2i(1, 0))]:
					if grid.is_in_boundsv(q):
						grid.set_point_solid(q)


func cell(p: Vector3) -> Vector2i:
	return Vector2i(clampi(floori(p.x * 2), 0, w * 2 - 1), clampi(floori(p.z * 2), 0, d * 2 - 1))


func nearest_free(p: Vector3) -> Vector3:
	if _moved: _mark_paths()
	var c := cell(p)
	if not grid.is_point_solid(c):
		return Vector3(c.x * 0.5 + 0.25, 0, c.y * 0.5 + 0.25)
	var best := p
	var far := INF
	for r in range(1, 9):
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				var q := c + Vector2i(i, j)
				if maxi(absi(i), absi(j)) == r and grid.is_in_boundsv(q) and not grid.is_point_solid(q):
					var at := Vector3(q.x * 0.5 + 0.25, 0, q.y * 0.5 + 0.25)
					if at.distance_to(p) < far:
						far = at.distance_to(p)
						best = at
		if far < INF:
			return best
	return best


func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array()
	if _moved: _mark_paths()
	if grid.is_point_solid(cell(a)): out.append(a) # tight up against something: it has to step out first, not cut the corner
	for q in grid.get_point_path(cell(nearest_free(a)), cell(nearest_free(b)), true):
		out.append(Vector3(q.x, 0, q.y))
	return out


## The way to where you could reach something from. The nearest floor to it might be the other side of a wall.
func way_up_to(a: Vector3, thing: Vector3, reach: float) -> PackedVector3Array:
	var way := path(a, thing)
	thing.y = 0.0
	if not way.is_empty() and way[-1].distance_to(thing) < reach and clear(way[-1], thing): return way
	var c := cell(thing)
	var r := ceili(reach * 2)
	var l := []
	for j in range(-r, r + 1): for i in range(-r, r + 1):
		var q := c + Vector2i(i, j)
		var at := Vector3(q.x * 0.5 + 0.25, 0, q.y * 0.5 + 0.25)
		if grid.is_in_boundsv(q) and not grid.is_point_solid(q) and at.distance_to(thing) < reach and clear(at, thing): l.append(at)
	l.sort_custom(func(x: Vector3, y: Vector3) -> bool: return x.distance_to(thing) < y.distance_to(thing))
	for at: Vector3 in l.slice(0, 12):
		var other := path(a, at)
		if not other.is_empty() and other[-1].distance_to(at) < 0.1: return other
	return way


var _broad := {} # the same grid, for something this wide: {how wide: grid}

## The way round for something too big to go where a person would. It'll squeeze through a gap if that's the only way, but it'd sooner not.
func broad_path(a: Vector3, b: Vector3, r: float) -> PackedVector3Array:
	if _moved: _mark_paths()
	if not _broad.has(r):
		var l := AStarGrid2D.new()
		l.region = grid.region
		l.cell_size = grid.cell_size
		l.offset = grid.offset
		l.diagonal_mode = grid.diagonal_mode
		l.update()
		for j in d * 2: for i in w * 2: if grid.is_point_solid(Vector2i(i, j)): l.set_point_solid(Vector2i(i, j))
		var seen := {}
		for t: Vector2i in blocks:
			for q: Array in blocks[t]:
				var box: Rect2 = (q[0] as Rect2).grow(r + 0.1)
				if seen.has(box): continue
				seen[box] = true
				var from := Vector2i(maxi(0, ceili(box.position.x * 2 - 0.5)), maxi(0, ceili(box.position.y * 2 - 0.5)))
				var to := Vector2i(mini(w * 2, floori(box.end.x * 2 - 0.5) + 1), mini(d * 2, floori(box.end.y * 2 - 0.5) + 1))
				if to.x > from.x and to.y > from.y: l.fill_weight_scale_region(Rect2i(from, to - from), 25.0)
		_broad[r] = l
	var out := PackedVector3Array()
	for q: Vector2 in _broad[r].get_point_path(cell(nearest_free(a)), cell(nearest_free(b)), true): out.append(Vector3(q.x, 0, q.y))
	return out


## How far it is on foot, which isn't how far it is. Where there's no way on, the rest of it counts for a lot.
func trek(a: Vector3, b: Vector3) -> float:
	var out := 0.0
	var was := a * Vector3(1, 0, 1)
	for q in path(a, b):
		out += was.distance_to(q)
		was = q
	return out + was.distance_to(b * Vector3(1, 0, 1)) * 4.0


## What colour the ground is, for the map.
func paint(x: int, z: int) -> Color: return _ground_c[z * w + x]


func underfoot(p: Vector3) -> int:
	return _ground_p[clampi(floori(p.z), 0, d - 1) * w + clampi(floori(p.x), 0, w - 1)]


func room_of(p: Vector3) -> int:
	var x := floori(p.x)
	var z := floori(p.z)
	return room_at[z * w + x] if x >= 0 and z >= 0 and x < w and z < d else -1


## Can something at `a` see `b`? Walls and shut doors are in the way, windows are not.
func clear(a: Vector3, b: Vector3) -> bool:
	var s := b - a
	var n := ceili(s.length() / 0.2)
	var p := a
	for i in n:
		var q := a + s * (float(i + 1) / n)
		if _crosses(p, q):
			return false
		p = q
	return true


func _crosses(p: Vector3, q: Vector3) -> bool:
	var px := floori(p.x); var pz := floori(p.z); var qx := floori(q.x); var qz := floori(q.z)
	if px != qx and _shut(Vector3i(maxi(px, qx), pz, 1)):
		return true
	if pz != qz and _shut(Vector3i(qx, maxi(pz, qz), 0)):
		return true
	return false


func _shut(k: Vector3i) -> bool:
	var e: Variant = edges.get(k)
	if e == null or e.kind == "window":
		return false
	return e.kind == "wall" or e.get("shut", true)


# ---------------------------------------------------------------- every frame

func tick(dt: float, at: Vector3) -> void:
	for dd in doors:
		var near := false
		if dd.lock == "":
			near = Vector2(dd.at.x - at.x, dd.at.z - at.z).length() < 1.25
			if not near:
				for n: String in folk:
					if (folk[n] as Person).speed > 0.1 and folk[n].position.distance_to(dd.at) < 1.1:
						near = true
		var was: float = dd.open
		dd.open = move_toward(dd.open, 1.0 if near else 0.0, dt * 4.5)
		if was == 0.0 and dd.open > 0.0 and absf(dd.at.x - at.x) + absf(dd.at.z - at.z) < 9.0:
			Sound.play("whoosh" if dd.style == "ship" else "door", -10.0)
		edges[dd.edge]["shut"] = dd.open < 0.5
		var leaf: Node3D = dd.leaf
		var e: float = ease(dd.open, -1.8)
		if dd.style == "ship":
			leaf.get_child(0).position.x = e * 0.92
		else:
			leaf.get_child(0).rotation.y = e * 1.65
	var r := room_of(at if from_ == Vector3.INF else from_) # a roof comes back on when you're being shown it from outside
	var hs: String = rooms[r].house if r >= 0 else ""
	if r != inside:
		inside = r
		if hs != inside_house:
			for n: Variant in _unseen:
				if is_instance_valid(n): _blot(n, false)
			_unseen.clear()
			_open_house(inside_house, false)
			inside_house = hs
		if hs != "":
			_open_house(hs, true)
	if not bright: _look(dt, at if from_ == Vector3.INF else from_)
	_see_round(at if from_ == Vector3.INF else from_, dt)
	for n: String in folk:
		var p: Person = folk[n]
		if things.has("@" + n): things["@" + n]["at"] = p.get_meta("below", p.position) # somebody on a roof's talked to from underneath
		_give_way(p, at)
		p.visible = (seen(p.position) or p.has_meta("always")) and not _tucked(p.position) and (_round.is_empty() or p.has_meta("always") or not dark(p.position))
	_was_at = at


const ROOM := 0.66 # how close anybody'll stand to anybody
var _was_at := Vector3.ZERO

## Nobody's ever in the way, and nobody's ever walked through: they step to one side, and back again when you've gone by.
func _give_way(p: Person, at: Vector3) -> void:
	var d := (p.position - at) * Vector3(1, 0, 1)
	var strolling := p.has_meta("stroll") # they see you coming
	if d.length() > (ROOM if not strolling else 1.5) or absf(p.position.y - at.y) > 1.0 or p.speed > 0.1 and not strolling or p.pose in ["sit", "lie", "asleep", "type", "float"]:
		p.aside = Vector3.ZERO
		return
	var way := (at - _was_at) * Vector3(1, 0, 1) if p.speed < 0.1 else p.facing() # somebody on their way goes round you
	if p.aside == Vector3.ZERO or not p.has_meta("side"):
		var side := way.normalized().cross(Vector3.UP) if way.length() > 0.001 else d.normalized() if d.length() > 0.01 else Vector3.RIGHT
		if side.dot(d) < 0.0: side = -side
		if hits(p.position + side * ROOM, 0.2) and not hits(p.position - side * ROOM, 0.2): side = -side
		p.set_meta("side", side)
	var to: Vector3 = p.get_meta("side")
	var lean := d.dot(to)
	var along := (d - to * lean).length()
	p.aside = to * maxf(0.001, (sqrt(maxf(0.0, ROOM * ROOM - along * along)) if not strolling else ROOM) - lean)


func _open_house(id: String, open: bool) -> void:
	if not houses.has(id):
		return
	var h: Dictionary = houses[id]
	_outdoors = _outdoors.filter(func(q: Array) -> bool: return is_instance_valid(q[0])) # some of it only hangs there for a day or two
	for q: Array in _outdoors:
		if q[1] == id:
			(q[0] as Node3D).visible = not open and not q[0].has_meta("off")
	if h.roof:
		(h.roof as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if open else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var r := Rect2i()
	if open:
		r = rooms[inside].rect
	for l: Dictionary in h.lines:
		var full := true
		if open:
			full = l.at <= (r.position.y if l.dir == 0 else r.position.x)
		l.full.visible = full
		l.low.visible = not full
	for dd in doors:
		if dd.house == id:
			var k: Vector3i = dd.edge
			var full := true
			if open:
				full = (k.y <= r.position.y) if k.z == 0 else (k.x <= r.position.x)
			(dd.leaf as Node3D).scale.y = 1.0 if full else 0.16


func seen(p: Vector3) -> bool:
	if bright: return true
	var c := cell(p)
	return not _img.is_empty() and maxi(_img[c.y * w * 2 + c.x], _old[c.y * w * 2 + c.x] if not _old.is_empty() else 0) > 140


const TURNS := 8 # how many goes it takes to see all there is to see: four quarters of the circle, three thirds of the picture, and showing it
const RAYS := 220
var _next := PackedByteArray() # the picture that's being made, while the last one's still up
var _from := Vector3.ZERO # and where from

## Works out what can be seen, a bit of it each frame so that no frame's a long one, and paints it on the vision map.
func _look(dt: float, at: Vector3) -> void:
	_mix = minf(1.0, _mix + dt * 9.0)
	RenderingServer.global_shader_parameter_set("vision_mix", _mix if _flip == 0 else 1.0 - _mix)
	var goes := 1 if dt < 0.022 else 2 # when there's fewer frames, more's done in each
	if _ray == 0 and 1.0 - _mix > dt * 9.0 * TURNS / goes: return # the last one's still coming up, and it'd be ready long before that's done
	for i in goes:
		if _ray < 4: _look_out(at)
		elif _ray < 7: _paint(_ray - 4)
		elif _mix < 1.0: return
		else: _show_seen()
		_ray = (_ray + 1) % TURNS


func _reach_() -> float: return 18.5 if sky else 14.5 # the last three metres fade


func _look_out(at: Vector3) -> void:
	var ww := w * 2
	var far := int(_reach_() / 0.33)
	for i in range(_ray * RAYS / 4, (_ray + 1) * RAYS / 4):
		var a := TAU * i / RAYS
		var step := Vector2(cos(a), sin(a)) * 0.33
		var p := Vector2(at.x, at.z)
		var x := floori(p.x); var z := floori(p.y)
		for s in far:
			p += step
			var nx := floori(p.x); var nz := floori(p.y)
			if nx != x and _shut(Vector3i(maxi(nx, x), z, 1)):
				break
			if nz != z and _shut(Vector3i(nx, maxi(nz, z), 0)):
				break
			x = nx; z = nz
			if x < 0 or z < 0 or x >= w or z >= d:
				break
			_seen_now[floori(p.y * 2) * ww + floori(p.x * 2)] = 1
	if _ray < 3: return
	var me := cell(at)
	for j in range(-1, 2):
		for i in range(-1, 2):
			if grid.is_in_boundsv(me + Vector2i(i, j)):
				_seen_now[(me.y + j) * ww + me.x + i] = 1
	_from = at
	_next = _img.duplicate()


func _paint(third: int) -> void:
	var ww := w * 2
	var reach := _reach_()
	var me := cell(_from)
	var r := int(reach) * 2 + 8
	var out := 105 if sky else 0
	var top := maxi(0, me.y - r)
	var deep := mini(d * 2, me.y + r) - top
	for j in range(top + deep * third / 3, top + deep * (third + 1) / 3):
		var row := j * ww
		for i in range(maxi(0, me.x - r), mini(ww, me.x + r)):
			var c := row + i
			var v := 0
			if _seen_now[c]:
				v = maxi(maxi(out, 46), int(255.0 * clampf((reach - Vector2(i * 0.5 + 0.25 - _from.x, j * 0.5 + 0.25 - _from.z).length()) / 3.0, 0.0, 1.0)))
			if v == 0:
				# fill the pinholes between rays
				if i > 0 and i < ww - 1 and _seen_now[c - 1] and _seen_now[c + 1]:
					v = maxi(_next[c - 1], 46) # as its neighbour, which has just been done
				elif room_at[(j >> 1) * w + (i >> 1)] < 0 and sky:
					v = out
				elif _seen_ever[c]:
					v = 46
				elif sky and _open_top(rooms[room_at[(j >> 1) * w + (i >> 1)]].house):
					v = SHUT # a room he hasn't been in: there, but only just
			else:
				_seen_ever[c] = 1
			_next[c] = v


func _show_seen() -> void:
	_old = _img
	_img = _next
	_seen_now.fill(0)
	_flip = 1 - _flip
	_tex[_flip].update(Image.create_from_data(w * 2, d * 2, false, Image.FORMAT_R8, _img))
	_hide_unseen()
	# a is the older picture when _flip is 0
	_mix = 0.0
	RenderingServer.global_shader_parameter_set("vision_mix", 0.0 if _flip == 0 else 1.0)


## Starts looking all over again, from wherever you are now.
func _look_afresh() -> void:
	_ray = 0
	_seen_now.fill(0)


## Whether a house can be looked down into: the one he's in, and any that never had a roof.
func _open_top(id: String) -> bool:
	return id == inside_house or houses[id].roof == null


func _hide_unseen() -> void:
	for q: Array in _indoors:
		if not is_instance_valid(q[0]): # taken away
			continue
		var n: Node3D = q[0]
		var c: Vector2i = q[1]
		var on := false
		for o: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var z := c + o
			if z.x >= 0 and z.y >= 0 and z.x < w * 2 and z.y < d * 2 and _img[z.y * w * 2 + z.x] >= (40 if room_at[(z.y >> 1) * w + (z.x >> 1)] >= 0 else 300):
				on = true
				break
		if on and q[2] != null and q[2][0] == inside_house and inside >= 0:
			var r: Rect2i = rooms[inside].rect
			on = q[2][2] <= (r.position.y if q[2][1] == 0 else r.position.x)
		if q[3] != inside_house and (q[4] or _round.get(q[3], 0.0) > 0.0): on = false # it's under the roof, or there's no room for it: the building's down
		n.visible = on


# ---------------------------------------------------------------- seeing round buildings

const VAST := 200.0 # square metres. Everything up to a shop is smaller
const ROUND := 24.0 # how close a building has to be to be in the way of anything

var _parts := {} # a house -> all that's drawn of it out of doors: [meshes, words, where it stands, how high it goes, what else stands around it, once that's been asked, how far out it hides the ground]
var _whose := {} # a tile -> the house on it
const LOW := 0.7 # how high a building still is when it's down, as in world.gdshaderinc
const BESIDE := 6.0 # how near something has to be for a building to go down for it

var looks_from := Vector3.ZERO # you, or what a scene's looking at
var _built := {} # everything that's part of a building
var _tall := [] # what's of any height out of doors, and not part of a building
var _unseen := {} # what's gone, because it's on the far side of one that's down
var _round := {} # the ones you're near -> how far down it is, 0 to 1
var _going := {} # the same, before it's eased
var _down := {} # whether it's to be down
var _kept := {} # when it last had to be
var _turn := 0
var _clock := 0.0
var _beside: Array[String] = [] # what there is to use near you
var _beside_from := Vector3.INF
var _beside_of := 0
var _round_from := [] # where he was when that was worked out


## Where whatever's behind this spot would be on the ground, the way the game's looked at (Stage.cam).
static func shadow(p: Vector3) -> Vector2: return Vector2(p.x, p.z) - Vector2.ONE * p.y * 1.1316


## Whether something in a house is tall enough, and near enough to the back, to stick up in front of what's outside.
func _stands_out(n: Node3D, r: Rect2i) -> bool:
	var s: Vector3 = n.get_meta("size", Vector3.ONE)
	var half := maxf(s.x, s.z) / 2.0
	var at := shadow(n.position + Vector3(-half, maxf(s.y, 0.6), -half))
	return at.x < r.position.x or at.y < r.position.y


## Somebody in a building that's down, or on top of it, and you aren't in it: there's no room for them.
func _tucked(p: Vector3) -> bool:
	var r := room_of(p)
	if p.y > 1.0: return _round.get(_whose.get(Vector2i(floori(p.x), floori(p.z)), ""), 0.0) > 0.5
	return r >= 0 and rooms[r].house != inside_house and _round.get(rooms[r].house, 0.0) > 0.0


## Whether there's a building that's down between you and this spot, so that it's black there. edges.gdshader draws that, the same way.
func dark(p: Vector3, most := 1.7) -> bool:
	if inside_house != "": return false
	var from := Vector2(looks_from.x, looks_from.z)
	var way := Vector2(p.x, p.z) - from
	if absf(way.x) < 0.001: way.x = 0.001
	if absf(way.y) < 0.001: way.y = 0.001
	for id: String in _round:
		if _round[id] < 0.5: continue
		var a: Vector2 = (_parts[id][2].position - from) / way
		var b: Vector2 = (_parts[id][2].end - from) / way
		var in_ := maxf(maxf(minf(a.x, b.x), minf(a.y, b.y)), 0.0)
		var out_ := minf(minf(maxf(a.x, b.x), maxf(a.y, b.y)), 1.0)
		if (out_ - in_) * way.length() > most and (1.0 - out_) * way.length() < _reach(id) * 2.0: return true
	return false


## How many metres past a building it's quite dark. What's in front of a big one can't be seen from behind it at all, but a house that
## put half the screen out would be worse than one that's in the way.
func _reach(id: String) -> float:
	return 1000.0 if (_parts[id][2] as Rect2).get_area() > VAST else 4.0


## A lamp post or a tree on the far side would be a black shape across what you can see past it, so it goes, and its shadow too.
func _clear_dark() -> void:
	var unseen := {}
	for id: String in _round:
		if _round[id] < 0.5: continue
		if _parts[id][4] == null: _parts[id][4] = _tall.filter(func(n: Variant) -> bool: return is_instance_valid(n) and (_parts[id][2] as Rect2).grow(20.0).has_point(Vector2(n.position.x, n.position.z)))
		for n: Variant in _parts[id][4]:
			if is_instance_valid(n) and dark(n.position, 1.2): unseen[n] = true
	for n: Variant in _unseen.keys():
		if unseen.has(n): continue
		_unseen.erase(n)
		if is_instance_valid(n): _blot(n, false)
	for n: Node3D in unseen:
		if _unseen.has(n): continue
		_unseen[n] = true
		_blot(n, true)


func _blot(n: Node3D, on: bool) -> void:
	if n is GeometryInstance3D: _unpaint(n, on)
	for m: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false): _unpaint(m, on)


## Whether a building hides this spot from the camera, or it's so near to being hidden that it might as well be.
static func covers(r: Rect2, at: Vector3, far: Vector2, over := 0.5) -> bool:
	if at.x >= r.position.x + 0.05 and at.z >= r.position.y + 0.05: return false # it's inside, or it's round the front
	var k := maxf(r.position.x - at.x, r.position.y - at.z) # as far along as it takes to be under it
	return k < (far.x if r.position.x - at.x > r.position.y - at.z else far.y) and r.grow(over).has_point(Vector2(at.x + maxf(k, 0.0), at.z + maxf(k, 0.0)))


## A building near you that has you behind it, or something you can use, goes down until it's only as high as LOW (building.gdshader), and
## comes up again when you're past. It's still in your way: what's on the far side of it is dark meanwhile (Stage._far_side).
## Not when you're indoors: then the one you're in is open.
func _see_round(at: Vector3, dt := 0.0) -> void:
	if _parts.is_empty(): return
	looks_from = at
	_part(at, dt)
	var now := [inside_house, floori(at.x * 2.0), floori(at.z * 2.0)]
	if now == _round_from: return
	var walked := not _round_from.is_empty() and absi(now[1] - _round_from[1]) < 9 and absi(now[2] - _round_from[2]) < 9
	_round_from = now
	RenderingServer.global_shader_parameter_set("see_round", 1.0 if inside_house == "" else 0.0)
	var measured := false
	for id: String in _parts:
		var r: Rect2 = _parts[id][2]
		var on := inside_house == "" and r.grow(ROUND if _round.has(id) else ROUND - 2.0).has_point(Vector2(at.x, at.z))
		if on == _round.has(id): continue
		if on and walked and _parts[id][3] == 0.0: # finding out how big it is takes a moment, so it's one a frame. They're still far off
			if measured:
				_round_from = [now[0], now[1], now[2], 0] # and the rest next time
				continue
			measured = true
		_swap(id, on, at)
	_clear_dark()
	if inside_house == "" and (_beside_from.distance_to(at) > 2.0 or _beside_of != things.size()):
		_beside_from = at
		_beside_of = things.size()
		_beside.clear()
		for id: String in things:
			var q: Vector3 = things[id].at
			if absf(q.x - at.x) < BESIDE + 2.0 and absf(q.z - at.z) < BESIDE + 2.0 and q.y < 2.0 and not id.begins_with("@"): _beside.append(id)


## How far out it hides the ground, to the west of it and to the north. The top of a roof is over the middle, so it's mostly the walls that
## do that. What only stands on the roof is thin, and doesn't count.
func _shades(id: String) -> Vector2:
	var r: Rect2 = _parts[id][2]
	var far := Vector2.ZERO
	for n: Variant in _parts[id][0]:
		if not is_instance_valid(n) or not n is MeshInstance3D or n.mesh == null or n.has_meta("up"): continue
		var xf: Transform3D = n.global_transform
		var box: AABB = xf * (n as MeshInstance3D).get_aabb()
		if box.end.y * 1.1316 - maxf(box.position.x - r.position.x, 0.0) <= far.x and box.end.y * 1.1316 - maxf(box.position.z - r.position.y, 0.0) <= far.y: continue
		for i in n.mesh.get_surface_count():
			var l: Array = n.mesh.surface_get_arrays(i)
			var kinds: PackedVector2Array = l[Mesh.ARRAY_TEX_UV2] if l[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
			var v: PackedVector3Array = xf * (l[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			for k in v.size():
				var p := v[k]
				if p.y < 1.5: continue
				var x := p.y * 1.1316 - maxf(p.x - r.position.x, 0.0)
				var z := p.y * 1.1316 - maxf(p.z - r.position.y, 0.0)
				if x <= far.x and z <= far.y or kinds.size() > k and fposmod(kinds[k].x, 1.0) > 0.1: continue
				far = far.max(Vector2(x, z))
	return far.clamp(Vector2.ZERO, Vector2(9, 9))


## Whether it's to go down: you're behind it, or somebody or something to use is that you're near and could see from there.
## Not for what's farther off, or whole houses would go up and down all along the street.
func _worth_it(id: String, at: Vector3) -> bool:
	var r: Rect2 = _parts[id][2]
	var is_down: bool = _down.get(id, false)
	var out_: Vector2 = _parts[id][5]
	if covers(r, at, out_ + Vector2.ONE * (0.4 if is_down else -0.5), 1.3 if is_down else 0.6): return true
	var over := 1.2 if is_down else 0.5 # you see around a corner a little before you're at it, and it doesn't flicker as you stand there
	if at.x > r.position.x + over and at.z > r.position.y + over: return false
	var far := BESIDE + (1.5 if is_down else 0.0)
	for who: String in folk:
		var p: Person = folk[who]
		if is_instance_valid(p) and p.visible and p.speed < 0.1 and p.position.distance_to(at) < far and room_of(p.position) < 0 and covers(r, p.position, out_, 0.0) and clear(at, p.position): return true
	for q: String in _beside:
		if not things.has(q): continue
		var t: Dictionary = things[q]
		if (t.at as Vector3).distance_to(at) < far and covers(r, t.at, out_, 0.0) and (t.has("door") or room_of(t.at) < 0) and clear(at, t.at): return true
	return false


## The buildings near you go down and come up.
func _part(at: Vector3, dt: float) -> void:
	_clock += dt
	if inside_house != "" or _round.is_empty(): return
	var ids := _round.keys()
	_turn = (_turn + 1) % ids.size() # asking about one a frame is plenty
	_ask(ids[_turn], at)
	var moved := false
	for id: String in ids:
		if covers(_parts[id][2], at, _parts[id][5] - Vector2.ONE * 0.5, 0.6): _down[id] = true # but you're never out of sight yourself
		var want := 1.0 if _down.get(id, false) else 0.0
		if _going.get(id, 0.0) == want: continue
		_going[id] = move_toward(_going.get(id, 0.0), want, dt * 3.6)
		_lower(id)
		moved = true
	if moved:
		_hide_unseen()
		_clear_dark()


func _ask(id: String, at: Vector3) -> void:
	var yes := _worth_it(id, at)
	if yes: _kept[id] = _clock
	elif _down.get(id, false) and _clock - float(_kept.get(id, 0.0)) < 0.6: return # not up and down again as you go by a corner
	_down[id] = yes


## Puts a building as far down as it's got.
func _lower(id: String) -> void:
	_round[id] = smoothstep(0.0, 1.0, _going.get(id, 0.0))
	for n: Variant in _parts[id][0]:
		if is_instance_valid(n): (n as GeometryInstance3D).set_instance_shader_parameter("parted", _round[id])
	var top := lerpf(_parts[id][3], LOW, _round[id])
	for l: Array in _parts[id][1]: # words go as the top gets to them
		if not is_instance_valid(l[0]): continue
		var hides: bool = _round[id] > 0.0 and _middle(l[0]) > top
		if hides != l[1]:
			l[1] = hides
			_unpaint(l[0], hides)


## How high up it is. A picture's node can be down on the floor.
static func _middle(n: GeometryInstance3D) -> float: return n.global_position.y if n is Label3D else (n.global_transform * n.get_aabb()).get_center().y


## Words, and pictures with a paint of their own. Whether they're `visible` is somebody else's business.
func _unpaint(n: GeometryInstance3D, on: bool) -> void:
	if n is Label3D: n.transparency = 1.0 if on else 0.0
	elif n.layers == (1 if on else 0): n.layers = 0 if on else 1


## The ones that are down, or on the way, the nearest first: [where it stands, how far down, how far past it it's dark].
func lows() -> Array:
	var l := []
	if inside_house != "": return l
	for id: String in _round:
		if _round[id] > 0.0: l.append([_parts[id][2], _round[id], _reach(id)])
	if l.size() > 1:
		var me := Vector2(looks_from.x, looks_from.z)
		var off := func(r: Rect2) -> float: return me.distance_squared_to(me.clamp(r.position, r.end))
		l.sort_custom(func(a: Array, b: Array) -> bool: return off.call(a[0]) < off.call(b[0]))
	return l.slice(0, 4)


func _swap(id: String, on: bool, at := Vector3.ZERO) -> void:
	if not on:
		for l: Dictionary in [_round, _going, _down, _kept]: l.erase(id)
	elif not _round.has(id):
		if _parts[id][3] == 0.0:
			for n: Variant in _parts[id][0]:
				if is_instance_valid(n) and n.is_inside_tree(): _parts[id][3] = maxf(_parts[id][3], ((n as Node3D).global_transform * (n as GeometryInstance3D).get_aabb()).end.y)
			_parts[id][5] = _shades(id)
		_ask(id, at)
		_going[id] = 1.0 if _down[id] else 0.0
		_round[id] = _going[id]
	var r: Rect2 = _parts[id][2]
	for n: Variant in _parts[id][0]:
		if not is_instance_valid(n): continue
		var m: GeometryInstance3D = n
		m.material_override = Kit.building if on else Kit.solid
		if on: m.set_instance_shader_parameter("stands", Vector4(r.position.x, r.position.y, r.end.x, r.end.y))
		if on: m.set_instance_shader_parameter("tall", _parts[id][3])
		if on and m.has_meta("up"): m.set_instance_shader_parameter("loose", 1.0)
	if on:
		_lower(id)
		return
	for l: Array in _parts[id][1]:
		if l[1] and is_instance_valid(l[0]): _unpaint(l[0], false)
		l[1] = false


## Goes through everything there is once, and gives each building what's its own: walls, roof, doors, signs, and what's on the roof.
func _sort_parts() -> void:
	for id: String in houses:
		var r: Rect2i = houses[id].rect
		_parts[id] = [[], [], Rect2(r), 0.0, null, Vector2.ZERO]
		for x in range(r.position.x, r.end.x + 1):
			for z in range(r.position.y, r.end.y + 1):
				if r.has_point(Vector2i(x, z)) or not _whose.has(Vector2i(x, z)): _whose[Vector2i(x, z)] = id
		for l: Dictionary in houses[id].lines: _parts[id][0].append(l.full)
		if houses[id].roof: _claim(houses[id].roof, id)
	for dd in doors:
		if _parts.has(dd.house): _claim(dd.leaf, dd.house)
	var inside_ := {}
	for q: Array in _indoors: inside_[q[0]] = true
	var late := []
	for l: Array in [get_children(), _still.get_children()]:
		for n: Node in l:
			if inside_.has(n): continue
			if n is Node3D and n.position.y > 0.6: late.append(n) # what hangs on a stall comes after the stall
			else: _sort_part(n)
	for n: Node in late: _sort_part(n)


## One thing that's outside, given to the building it's on. Trees, trucks and stalls are left whole.
func _sort_part(n: Node) -> void:
	if not n is Node3D or n is Person: return
	var box := AABB()
	if n is GeometryInstance3D: box = (n as Node3D).transform * (n as GeometryInstance3D).get_aabb()
	elif n.get_child_count() == 1 and n.get_child(0) is GeometryInstance3D: # a poster hangs on a node of its own
		box = (n as Node3D).transform * (n.get_child(0) as Node3D).transform * (n.get_child(0) as GeometryInstance3D).get_aabb()
		if box.position.y < 0.6: return
	else: return
	var mid := box.get_center()
	var on_ := mid - (n as Node3D).basis.z.normalized() * 0.4 if n.has_meta("wall") else mid # it goes with the wall that it's on, not the one around the corner
	var id: String = _whose.get(Vector2i(floori(on_.x), floori(on_.z)), _whose.get(Vector2i(floori(mid.x), floori(mid.z)), ""))
	if id == "" and box.position.y > 0.6: # it hangs on the back of a house
		id = _whose.get(Vector2i(floori(mid.x + 0.7), floori(mid.z)), _whose.get(Vector2i(floori(mid.x), floori(mid.z + 0.7)), ""))
	if id == "":
		if box.end.y > 1.2 and n.get_parent() == _still: _tall.append(n)
	elif box.end.y > LOW: _claim(n, id, box.position.y > 2.4 and box.size.x * box.size.z < 12.0)


func _claim(n: Node, id: String, up := false) -> void: # `up` is for what's on the roof
	_built[n] = true
	if n is Label3D: _parts[id][1].append([n, false])
	elif n is GeometryInstance3D and (n as GeometryInstance3D).material_override == Kit.solid:
		if n in _parts[id][0]: return
		_parts[id][0].append(n)
		if up: n.set_meta("up", true)
	elif n is GeometryInstance3D: _parts[id][1].append([n, false]) # a picture, or a pane of glass
	for q in n.get_children(): _claim(q, id, up)


var from_ := Vector3.INF # where it's being looked at from, when that isn't where you are


## He's jumped somewhere else in the same room: looks all the way round at once.
func look_round(at: Vector3) -> void:
	_look_afresh()
	for i in 8: _look(0.2, at)


## Whether you're in a building with an outside to keep out. `eye` is what a scene is looking at, if it isn't you.
func sheltered(eye := Vector3.INF) -> bool:
	if not sky or inside < 0 or not houses.has(inside_house): return false
	return eye == Vector3.INF or Rect2(houses[inside_house].rect).grow(0.3).has_point(Vector2(eye.x, eye.z))


## Signs outside can't be read from in here.
func hush(on: bool) -> void:
	if on == _hushed: return
	_hushed = on
	if on:
		_writing = [] if not sky else find_children("*", "Label3D", true, false).filter(func(n: Label3D) -> bool: return n.layers == 1 and room_of(n.global_position + n.global_basis.z.normalized() * 0.3) < 0)
	for n: Variant in _writing:
		if is_instance_valid(n): (n as Label3D).layers = 0 if on else 1


## Shows this place: its vision map takes over from the last one.
func enter(at: Vector3) -> void:
	inside = -2
	hush(false)
	_round_from = []
	RenderingServer.global_shader_parameter_set("see_round", 0.0)
	if sky and _parts.is_empty(): _sort_parts()
	for id: String in houses:
		_open_house(id, false)
	inside_house = ""
	if sky:
		_img.fill(105)
		for z in d * 2:
			for x in w * 2:
				var q := room_at[(z >> 1) * w + (x >> 1)]
				if q >= 0:
					_img[z * w * 2 + x] = SHUT if _open_top(rooms[q].house) else 0
	else:
		_img.fill(0)
	for t in _tex:
		t.update(Image.create_from_data(w * 2, d * 2, false, Image.FORMAT_R8, _img))
	var rs := RenderingServer
	rs.global_shader_parameter_set("vision_a", _tex[1])
	rs.global_shader_parameter_set("vision_b", _tex[0])
	rs.global_shader_parameter_set("vision_rect", Vector4(0, 0, w, d))
	rs.global_shader_parameter_set("open_sky", 0.85 if sky else 0.0)
	rs.global_shader_parameter_set("snow", 1.0 if snow else 0.0)
	if snow: rs.global_shader_parameter_set("snow_mask", _white)
	_mix = 1.0
	_look_afresh()
	if bright:
		reveal()
		return
	for i in 6:
		_look(0.2, at)


## Shows everything at once, for pictures and for when he looks from above.
func reveal() -> void:
	RenderingServer.global_shader_parameter_set("see_round", 0.0)
	for q: Array in _indoors:
		(q[0] as Node3D).visible = true
	_img.fill(255)
	for t in _tex:
		t.update(Image.create_from_data(w * 2, d * 2, false, Image.FORMAT_R8, _img))
