class_name Real
extends SubViewport
## A real place for a small game to happen in: made of the same things as the town, lit, and drawn in the same dots. The game goes on
## counting in dots of its own page, and at() says where in here that is, so nothing's anywhere other than where it's played.
## Get one with Real.of(), put things in `root`, and draw it with put(), before anything else.

const FAR := Vector3(50, 1000, 30) # over the middle of the town and clear of it, or it's lit as if it were standing in it

var page: Mini
var root := Node3D.new()
var unit := 0.005 # meters to a dot of the page
var sn := 1.0 # how steeply it's looked down on
var cs := 0.0
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var parts := {} # whatever the game wants to find again
var mid := Vector2.ZERO # where on the page the middle of root is, from the middle of the picture


## This page's own place. `build` is given it, the first time. One with more than the one place calls the others something else.
static func of(m: Mini, tilt: float, dot: float, build: Callable, called := "real") -> Real:
	if m.has_meta(called): return m.get_meta(called)
	var r := Real.new()
	r.page = m
	r.unit = dot
	r.sn = sin(deg_to_rad(tilt))
	r.cs = cos(deg_to_rad(tilt))
	m.set_meta(called, r)
	m.add_child(r)
	m.move_child(r, 0)
	r._light(tilt)
	build.call(r)
	return r


func _light(tilt: float) -> void:
	own_world_3d = true
	render_target_update_mode = UPDATE_ALWAYS
	positional_shadow_atlas_size = 1024
	root.position = FAR
	add_child(root)
	var stage := Game.me.stage
	var e: Environment = stage.env.duplicate()
	e.background_color = Color("1a1220")
	e.background_energy_multiplier = 1.0
	e.ambient_light_color = Color("9a8cb0")
	e.ambient_light_energy = 0.62
	e.adjustment_saturation = 1.02
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	parts["env"] = e
	sun.rotation_degrees = Vector3(-52, 38, 0)
	sun.light_color = Color("ffe6c4")
	sun.light_energy = 0.75
	sun.light_specular = 0.0
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_bias = 0.05
	add_child(sun)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.1
	cam.far = 60.0
	cam.rotation_degrees.x = -tilt
	add_child(cam)
	if Settings.outlines:
		var edge: MeshInstance3D = stage._edge.duplicate()
		edge.visible = true
		cam.add_child(edge)


## Where in root something is that's to be seen at `px` on the page, from the middle of it, `up` meters off the ground there.
func at(px: Vector2, up := 0.0) -> Vector3: return Vector3(px.x * unit, up, (px.y * unit + up * cs) / sn)


## The same, for something that stands up: how far out from the wall at the back of root it is.
func on_wall(px: Vector2, out := 0.0) -> Vector3: return Vector3(px.x * unit, (out * sn - px.y * unit) / cs, out)


## Draws it into a part of the page. `from` is where on the page root's middle goes.
func put(where: Rect2, from: Vector2) -> void:
	var big := page._fits
	var dots := float(Game.me.stage._dots)
	size = Vector2i((where.size * big / dots).ceil()).clamp(Vector2i(16, 16), Vector2i(2048, 2048))
	cam.size = size.y * dots / big * unit
	mid = from - where.get_center()
	cam.position = FAR + cam.basis * Vector3(-mid.x * unit, mid.y * unit, 25)
	page.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	page.draw_texture_rect(get_texture(), Rect2(where.position, Vector2(size) * dots / big), false)


## All of the screen, whatever shape it is. The town needn't be drawn behind it.
func fill(from: Vector2) -> void:
	var big := page.size / page._fits
	Game.me.stage.view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	put(Rect2(page.size / 2 - big / 2, big), from)


func _exit_tree() -> void: Game.me.stage.view.render_target_update_mode = SubViewport.UPDATE_ALWAYS


## Adds what's been made, and says what it is.
func add(m: Kit.Mesher, name_ := "") -> MeshInstance3D:
	var n := Kit.show(m.done())
	root.add_child(n)
	if name_ != "": parts[name_] = n
	return n


func prop(kind: String, where: Vector3, turn := 0.0, o := {}, big := 1.0) -> Node3D:
	var n := Kit.prop(kind, o)
	root.add_child(n)
	n.position = where
	n.rotation_degrees.y = turn
	n.scale = Vector3.ONE * big
	return n


## Somebody, stood there. Nothing, if they aren't the sort that stands.
func who(name_: String, where: Vector3, turn: float, pose := "stand") -> Person:
	if not Figures._body(name_): return null
	var p := Person.make(name_, Cast.look(name_))
	root.add_child(p)
	p.position = where
	p.turn(deg_to_rad(turn), true)
	p.pose = pose
	return p


## A dark edge along the top or the bottom of the page, so words can be read over whatever's there.
static func shade(m: Mini, top: bool, tall: float, how := 0.8) -> void:
	var big := m.size / m._fits
	var x := m.size.x / 2 - big.x / 2
	var y := m.size.y / 2 - big.y / 2 if top else m.size.y / 2 + big.y / 2
	var to := y + (tall if top else -tall)
	var dark := Color(0.06, 0.03, 0.09, how)
	var none := Color(dark, 0.0)
	m.draw_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + big.x, y), Vector2(x + big.x, to), Vector2(x, to)]), PackedColorArray([dark, dark, none, none]))
