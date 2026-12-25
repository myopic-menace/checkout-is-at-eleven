class_name Figures
extends Node
## People as they are in the world, for the pages that need to show who's who: a counter with somebody at it, the guest board.
## Each is drawn once, the first time it's wanted, and kept.

const PX := 256
var _kept := {} # who, and how: the view they're in
var _new: Array = [] # [the view, frames since, how many had been drawn by the last one]


## Head and shoulders, or `whole` for all of them. Nothing at all, for somebody who doesn't look like anything.
static func pic(who: String, wow := false, whole := false) -> Texture2D:
	if Game.me == null or not (_body(who) or Cast.THINGS.has(who)): return null
	var f: Figures = Game.me.ui.figures
	var calm := f._view(who, false, whole)
	if not wow or not _body(who): return calm.get_texture()
	var v := f._view(who, true, whole)
	return (calm if f._new.any(func(q: Array) -> bool: return q[0] == v) else v).get_texture()


static func _body(who: String) -> bool: return who == "You" or Cast.LOOKS.has(who)


func _view(who: String, wow: bool, whole: bool) -> SubViewport:
	var key := "%s %s %s %s" % [who, wow, whole, Cast.look(who) if _body(who) else ""] # somebody can have something else on by now
	if not _kept.has(key):
		_kept[key] = _make(who, wow, whole)
		_new.append([_kept[key], 0, Engine.get_frames_drawn()])
	return _kept[key]


func _make(who: String, wow: bool, whole: bool) -> SubViewport:
	var v := SubViewport.new()
	v.size = Vector2i(PX, PX)
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("9ab0c0")
	e.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = e
	v.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-32, 60, 0)
	s.light_color = Color("ffe4c0")
	s.light_energy = 1.5
	v.add_child(s)
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.far = 100.0
	v.add_child(c)
	var up := Vector3(0, 1000, 0) # clear of the ground, or it's lit as if it were standing in it
	var n: Node3D
	if _body(who):
		var p := Person.make(who, Cast.look(who))
		n = p
		p.set_process(false)
		p._t = 0.12 # with their eyes open, and their mouth too if it's to be
		p.talking = 9.0 if wow else 0.0
		var y := 1.5 * p.tall
		c.size = 0.94 * p.tall
		if p.look.get("hat", "") in ["nightcap", "tophat", "lampshade", "cone"] or p.look.get("hair_style", "") == "beehive": # and all of what's on top of it
			c.size *= 1.25
			y += 0.1 * p.tall
		if whole:
			y = 0.95 * p.tall
			c.size = 2.1 * p.tall
		c.look_at_from_position(up + Vector3(0.75, y + 0.16, 2.0), up + Vector3(0, y, 0))
	else:
		var f: Array = Cast.THINGS[who]
		n = Kit.prop(f[0], f[3] if f.size() > 3 else {})
		c.size = f[2]
		c.look_at_from_position(up + Vector3(1.4, f[1] + 0.3, 6.0), up + Vector3(0, f[1], 0))
	n.position = up
	v.add_child(n)
	if n is Person: (n as Person)._process(0.0)
	return v


func _process(_dt: float) -> void:
	for q: Array in _new.duplicate():
		if q[2] == Engine.get_frames_drawn() and DisplayServer.get_name() != "headless": continue # nothing's been on the screen, so there's no picture of them yet
		q[2] = Engine.get_frames_drawn()
		q[1] += 1
		if q[1] < 3:
			q[0].render_target_update_mode = SubViewport.UPDATE_ONCE # and again, in case the last one was lost
			continue
		_new.erase(q)
		for c: Node in q[0].get_children(): c.queue_free() # the picture stays
