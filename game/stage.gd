class_name Stage
extends Control
## The world on screen: a small picture drawn at an angle from above, shown large with hard edges.

var haze := 1.0 # how much of what's past the edge of the map goes off into the dark
var view: SubViewport
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var fill: DirectionalLight3D
var place: Place
var world: Node3D
var focus := Vector3.ZERO
var watch: Node3D # what the camera follows, instead of the player
var lean := Vector3.ZERO # how far it's moved over, so that whoever's talking can be seen
var zoom := 11.5
var want_zoom := 11.5
var close := 1.0 # a little nearer, while somebody's talking
var want_close := 1.0
var shake := 0.0
var _shot: TextureRect
var _edge: MeshInstance3D
var _lows := 0 # how many buildings are down
var _dots := 2
var _hour := -1.0
var screen: ColorRect
var indoors := 0.0 # how much you're in a building with an outside, which is then held back
var _landed := false
var night := 0.0 # how dark it is out: windows and neon come on by it
var _away := 0.8 # how much of what's outside is held back while you're in


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	clip_contents = true
	view = SubViewport.new()
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.positional_shadow_atlas_size = 1024
	add_child(view)
	_shot = TextureRect.new()
	_shot.texture = view.get_texture()
	_shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shot.stretch_mode = TextureRect.STRETCH_SCALE
	_shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shot)
	screen = ColorRect.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/screen.gdshader")
	screen.material = sm
	add_child(screen)
	world = Node3D.new()
	view.add_child(world)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 1.0
	cam.far = 160.0
	cam.rotation_degrees = Vector3(-32, 45, 0)
	view.add_child(cam)
	_edge = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	q.flip_faces = true
	_edge.mesh = q
	var em := ShaderMaterial.new()
	em.shader = load("res://shaders/edges.gdshader")
	em.render_priority = 100
	_edge.material_override = em
	_edge.extra_cull_margin = 16384
	_edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(_edge)
	_edge.position.z = -5
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.02
	env.glow_hdr_threshold = 1.05
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.92
	env.adjustment_contrast = 1.06
	var we := WorldEnvironment.new()
	we.environment = env
	view.add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 150.0
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.0
	sun.light_specular = 0.0
	view.add_child(sun)
	fill = DirectionalLight3D.new() # a soft light from the camera's side, so nothing goes flat
	fill.rotation_degrees = Vector3(-35, 75, 0)
	fill.light_specular = 0.0
	view.add_child(fill)
	Settings.changed.connect(_fit)
	get_tree().root.size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var win := Vector2(get_tree().root.size)
	_dots = maxi(1, roundi(Settings.pixels * win.y / 800.0))
	if Settings.pixels == 1:
		_dots = maxi(1, roundi(win.y / 1100.0))
	view.size = Vector2i(ceili(win.x / _dots) + 2, ceili(win.y / _dots) + 2)
	_edge.visible = Settings.outlines or _lows > 0
	(_edge.material_override as ShaderMaterial).set_shader_parameter("lines", 1.0 if Settings.outlines else 0.0)
	_hour = -1.0


func show_place(p: Place) -> void:
	if place and place != p:
		world.remove_child(place)
	place = p
	_landed = true
	if p.get_parent() != world:
		world.add_child(p)
	_hour = -1.0


var _tried := false

## The first time something's drawn in a new way everything waits for the graphics card to learn it. So the ways that only turn up once
## you're walking about are gone through while it's still dark, once, where nobody can see it: under the ground.
func try_out(at: Vector3) -> void:
	if _tried: return
	_tried = true
	var all := Node3D.new()
	all.position = at + Vector3(0, -4.0, 0)
	var part := Kit.prop("st_moth") as MeshInstance3D # what a building near you is drawn with
	part.material_override = Kit.building
	all.add_child(part)
	var sign_ := Kit.label(Transform3D(), "a", 0.2, Color.WHITE) # words on the back of one, going
	sign_.transparency = 0.9
	all.add_child(sign_)
	var snore := Kit.label(Transform3D(), "z", 0.2, Color.WHITE) # and over somebody who's asleep
	snore.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	snore.shaded = false
	all.add_child(snore)
	world.add_child(all)
	for i in 4: await get_tree().process_frame
	all.queue_free()


## Sets the light for an hour of the day, 0 to 24.
func relight() -> void:
	var h := _hour
	_hour = -1.0
	light(h)


func light(hour: float) -> void:
	if absf(hour - _hour) < 0.01 or place == null:
		return
	_hour = hour
	env.adjustment_saturation = place.light.get("sat", 1.02)
	if not place.sky:
		var l := place.light
		sun.visible = l.has("sun")
		if sun.visible:
			sun.rotation_degrees = l.get("rot", Vector3(-44, 14, 0))
			sun.light_color = l.sun
			sun.light_energy = l.get("se", 0.8)
		env.ambient_light_color = place.tint
		env.ambient_light_energy = place.glow * 1.5
		env.background_color = l.get("bg", Color("0a0814"))
		fill.light_energy = 0.2
		fill.light_color = place.tint
		_after_dark(0.6)
		_lamps(1.0)
		return
	sun.visible = true
	var up := clampf(sin((hour - 5.5) / 14.5 * PI), 0.0, 1.0) if hour > 5.5 and hour < 20.0 else 0.0
	var low := clampf(1.0 - up * 1.5, 0.0, 1.0)
	if up > 0.0: # the sun comes up behind the camera's left shoulder and goes down behind the mesas
		sun.rotation_degrees = Vector3(-20 - up * 36, lerpf(85, -30, (hour - 5.5) / 14.5), 0)
		sun.light_color = Color("fff0d2").lerp(Color("ff9460"), low)
		sun.light_energy = 0.55 + up * 1.05
		env.ambient_light_color = Color("a8b0c8").lerp(Color("b088a8"), low)
		env.ambient_light_energy = 0.6 + up * 0.25
	else:
		sun.rotation_degrees = Vector3(-46, 12, 0)
		sun.light_color = Color("a89ae0")
		sun.light_energy = 0.5 * float(place.light.get("moon", 1.0)) # some nights nobody's doing it
		env.ambient_light_color = Color("6a6498")
		env.ambient_light_energy = lerpf(0.36, 0.6, minf(1.0, float(place.light.get("moon", 1.0))))
	fill.light_color = env.ambient_light_color
	fill.light_energy = 0.10 + up * 0.1
	env.background_color = Color("1a1626").lerp(Color("4a3a40"), up)
	var c: Color = place.light.get("dream", Color(0, 0, 0, 0)) # somebody's dream is out in it
	if c.a > 0.0:
		env.ambient_light_color = env.ambient_light_color.lerp(c, c.a)
		sun.light_color = sun.light_color.lerp(c.lightened(0.45), c.a)
		env.background_color = env.background_color.lerp(c.darkened(0.55), c.a)
	_after_dark(clampf(1.0 - up * 1.6, 0.0, 1.0))
	_lamps(clampf(1.0 - up * 1.4, 0.0, 1.0))


## Everything that goes by whether it's dark: from indoors there's daylight to be seen out there, and after dark there isn't.
func _after_dark(n: float) -> void:
	night = n
	RenderingServer.global_shader_parameter_set("night", n)
	RenderingServer.global_shader_parameter_set("peek", Vector2(0.34, 0.62).lerp(Vector2(0.10, 0.46), n))
	_away = lerpf(0.55, 0.8, n)
	RenderingServer.global_shader_parameter_set("plugs", Vector3(float(dim.call(20.0)), float(dim.call(60.0)), float(dim.call(85.0))) if dim.is_valid() and place.key == "town" else Vector3.ONE)


var dim := Callable() # how much of a lamp's on, going by where it is: there's been a blackout


func _lamps(on: float) -> void:
	for l: Light3D in get_tree().get_nodes_in_group("lamps"):
		var outdoors := place != null and place.sky and place.is_ancestor_of(l) and place.room_of(l.global_position) < 0
		l.light_energy = float(l.get_meta("energy")) * (on if outdoors else 1.0) * 1.45
		if dim.is_valid() and place != null and place.is_ancestor_of(l): l.light_energy *= float(dim.call(l.global_position.x))
		l.visible = l.light_energy > 0.02


## A building that's down is still in your way: what's on the far side of it goes dark (edges.gdshader).
func _far_side() -> void:
	var l: Array = place.lows() if place else []
	if l.is_empty() and _lows == 0: return
	_lows = l.size()
	_edge.visible = Settings.outlines or _lows > 0
	var m: ShaderMaterial = _edge.material_override
	m.set_shader_parameter("lows", _lows)
	if _lows == 0: return
	var where := PackedVector4Array()
	var how := PackedFloat32Array()
	var far := PackedFloat32Array()
	for q: Array in l:
		var r: Rect2 = q[0]
		where.append(Vector4(r.position.x, r.position.y, r.end.x, r.end.y))
		how.append(q[1])
		far.append(q[2])
	where.resize(4)
	how.resize(4)
	far.resize(4)
	m.set_shader_parameter("low", where)
	m.set_shader_parameter("low_how", how)
	m.set_shader_parameter("low_far", far)
	m.set_shader_parameter("eye", Vector2(place.looks_from.x, place.looks_from.z))


func _process(dt: float) -> void:
	close = lerpf(close, want_close, 1.0 - exp(-dt * 3.0))
	zoom = lerpf(zoom, want_zoom * close, 1.0 - exp(-dt * 6.0))
	cam.size = zoom
	_shelter(dt)
	var bg := env.background_color.srgb_to_linear() * env.background_energy_multiplier
	RenderingServer.global_shader_parameter_set("far_off", Vector4(bg.r, bg.g, bg.b, haze if place and (place.sky or place.beyond) else 0.0))
	_far_side()
	var target := focus + lean
	shake = maxf(0.0, shake - dt * 1.4)
	if shake > 0.0 and Settings.wobble:
		target += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake * 0.6
	var b := cam.global_basis
	var per := zoom / view.size.y # metres to one drawn dot
	var x := target.dot(b.x) / per
	var y := target.dot(b.y) / per
	var sx := roundf(x)
	var sy := roundf(y)
	cam.position = b.x * sx * per + b.y * sy * per + b.z * (target.dot(b.z) + 75.0)
	# what was rounded off is put back by nudging the big picture
	var s := size.y / float(get_tree().root.size.y) * _dots
	_shot.size = Vector2(view.size) * s
	_shot.position = Vector2(-s - (x - sx) * s, -s + (y - sy) * s)


## Eases between out of doors and in. When the picture's on something outside, the outside is what there is to see.
func _shelter(dt: float) -> void:
	if place == null: return
	var at := place.sheltered(watch.global_position if watch and is_instance_valid(watch) else Vector3.INF)
	if place.inside != -2 and _landed: # you've only just got here, so there's nothing to ease from
		_landed = false
		indoors = 1.0 if at else 0.0
	indoors = move_toward(indoors, 1.0 if at else 0.0, dt * 3.5)
	if at:
		var r: Rect2i = place.houses[place.inside_house].rect
		RenderingServer.global_shader_parameter_set("home_rect", Vector4(r.position.x, r.position.y, r.end.x, r.end.y))
	RenderingServer.global_shader_parameter_set("indoors", smoothstep(0.0, 1.0, indoors))
	env.background_energy_multiplier = 1.0 - _away * indoors
	place.hush(indoors > 0.5)


## How far to move over for all of these to be well in the picture, clear of the edges and of what's being said. The last ones matter most.
func over_to(at: Vector3, all: Array[Vector3]) -> Vector3:
	var b := cam.global_basis
	var tall := want_zoom * want_close
	var wide := tall * float(view.size.x) / view.size.y
	var x := 0.0
	var y := 0.0
	for q in all:
		var v := q - at
		x += _into(v.dot(b.x) - x, -wide * 0.38, wide * 0.38)
		y += _into(v.dot(b.y) - y, -tall * 0.1, tall * 0.34)
	return b.x * x + b.y * y


static func _into(v: float, lo: float, hi: float) -> float: return minf(v - lo, 0.0) + maxf(v - hi, 0.0)


func to_screen(p: Vector3) -> Vector2:
	return _shot.position + cam.unproject_position(p) * (_shot.size / Vector2(view.size))


func to_ground(at: Vector2, y := 0.0) -> Vector3:
	var q := (at - _shot.position) / (_shot.size / Vector2(view.size))
	var o := cam.project_ray_origin(q)
	var n := cam.project_ray_normal(q)
	return o + n * ((y - o.y) / n.y)
