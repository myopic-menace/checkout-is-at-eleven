class_name Person
extends Node3D
## Anyone who walks. Built from parts, moved by sums.

var look := {}
var alien := false
var pose := "stand" # stand sit lie float panic cower point hold cheer bored asleep type carry
var speed := 0.0 # metres a second, for the legs
var sneaking := false
var talking := 0.0
var who := ""
var tall := 1.0

var _t := randf() * 10.0
var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _arm: Array[Node3D] = []
var _fore: Array[Node3D] = []
var _leg: Array[Node3D] = []
var _shin: Array[Node3D] = []
var _eyes: Array[Node3D] = []
var _mouth: Node3D
var _stalks: Array[Node3D] = []
var _hip_y := 0.8
var _turn_to := 0.0
var _turning := false
var _zz: Label3D
var aside := Vector3.ZERO # how far they've stepped out of your way, while they're still where they were
var _aside := Vector3.ZERO
var _beside := Vector3.ZERO # the same, the way they're facing
var _step := 0.0
signal stepped


static func make(name_: String, l: Dictionary) -> Person:
	var p := Person.new()
	p.who = name_
	p.look = l
	p.alien = l.get("alien", false)
	p.tall = l.get("tall", 1.0)
	p.name = name_.validate_node_name()
	p._build()
	return p


var _ghost := false # seen, a little, through whatever is in front


## Whoever is being played shows as a shape when something hides them.
func show_through() -> void:
	_ghost = true
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if m.material_override == Kit.solid: m.material_overlay = Kit.ghost


func _part(parent: Node3D, at: Vector3, f: Callable) -> Node3D:
	var n := Node3D.new()
	n.position = at
	parent.add_child(n)
	var m := Kit.Mesher.new()
	f.call(m)
	if not m.v.is_empty():
		var mesh := Kit.show(m.done())
		mesh.set_instance_shader_parameter("dry", 0.94)
		n.add_child(mesh)
	return n


func _build() -> void:
	_build_human()
	scale = Vector3.ONE * tall


func _c(k: String, d: String) -> Color:
	return Color(look.get(k, d))


func _build_human() -> void:
	var skin := _c("skin", "e0ac8c")
	var top := _c("top", "5a6a7a")
	var pants := _c("legs", "4a4a55")
	var shoe := _c("shoes", "2a2624")
	var hair := _c("hair", "4a3222")
	var belly: float = look.get("belly", 0.0)
	var shorts: bool = look.get("shorts", false)
	var dress: bool = look.has("dress")
	var pat: int = look.get("pat", 15)
	_hip_y = 0.78
	_hips = _part(self, Vector3(0, _hip_y, 0), func(m: Kit.Mesher) -> void:
		m.soft(Vector3(0, 0.02, 0), Vector3(0.36 + belly * 0.12, 0.22, 0.24 + belly * 0.1), 0.1, _c("dress", "5a6a7a") if dress else pants, 15)
		if dress:
			m.cyl(Vector3(0, -0.36, 0), 0.27 + belly * 0.05, 0.18 + belly * 0.06, 0.42, _c("dress", "5a6a7a"), pat, 0, 14))
	_torso = _part(_hips, Vector3(0, 0.08, 0), func(m: Kit.Mesher) -> void:
		var tc := _c("dress", "5a6a7a") if dress else top
		m.soft(Vector3(0, 0.27, 0), Vector3(0.42 + belly * 0.08, 0.54, 0.25 + belly * 0.06), 0.12, tc, pat)
		if belly > 0.0:
			m.ball(Vector3(0, 0.14, 0.05), Vector3(0.235 + belly * 0.08, 0.21, 0.13 + belly * 0.16), tc, pat)
		if look.has("print"):
			m.box(Vector3(0, 0.31, 0.127 + belly * 0.045), Vector3(0.18, 0.13, 0.02), _c("print", "8affc8"))
			m.ball(Vector3(0, 0.32, 0.14 + belly * 0.045), Vector3(0.05, 0.06, 0.01), Color("2a3a34"))
		if look.has("coat"):
			var cc := _c("coat", "2a2a2e")
			m.soft(Vector3(0, 0.28, -0.035), Vector3(0.5 + belly * 0.1, 0.6, 0.27 + belly * 0.06), 0.12, cc, 15)
			for x: float in [-1.0, 1.0]:
				m.at(Vector3(x * (0.17 + belly * 0.05), 0.2, 0.1 + belly * 0.05), Vector3(0, x * 16, x * -4)).soft(Vector3(0, 0, 0), Vector3(0.12, 0.62, 0.08), 0.04, cc, 15).at()
			m.cyl(Vector3(0, -0.52, -0.05), 0.32 + belly * 0.06, 0.22 + belly * 0.06, 0.56, cc, 15, 0, 14)
		if look.has("apron"):
			m.soft(Vector3(0, 0.12, 0.1 + belly * 0.1), Vector3(0.3, 0.5, 0.1), 0.05, _c("apron", "e8e0d0"), 15)
		if look.has("badge"):
			m.ball(Vector3(0.11, 0.38, 0.13 + belly * 0.05), Vector3(0.035, 0.045, 0.012), Color("d8b83a"), 0, 0.3)
		if look.has("tie"):
			m.box(Vector3(0, 0.3, 0.13 + belly * 0.07), Vector3(0.06, 0.32, 0.02), _c("tie", "a83a32"))
		if look.has("straps"):
			for x: float in [-0.12, 0.12]:
				m.box(Vector3(x, 0.33, 0.12 + belly * 0.07), Vector3(0.05, 0.4, 0.02), _c("straps", "3a4a6a")))
	_head = _part(_torso, Vector3(0, 0.58, 0), func(m: Kit.Mesher) -> void:
		var jowl: float = look.get("jowl", 0.0)
		m.cyl(Vector3(0, -0.08, 0), 0.075 + jowl * 0.03, 0.07, 0.12, skin)
		m.soft(Vector3(0, 0.15, 0.01), Vector3(0.27 + jowl * 0.04, 0.31, 0.28), 0.12, skin)
		if jowl > 0.0:
			m.ball(Vector3(0, 0.05, 0.03), Vector3(0.14 + jowl * 0.02, 0.075, 0.125), skin)
		m.ball(Vector3(0, 0.135, 0.16), Vector3(0.032, 0.035, 0.035), skin.darkened(0.08))
		for x: float in [-1.0, 1.0]:
			m.ball(Vector3(x * 0.14, 0.14, 0), Vector3(0.025, 0.045, 0.035), skin.darkened(0.06))
			m.box(Vector3(x * 0.062, 0.235, 0.148), Vector3(0.065, 0.017, 0.02), hair.darkened(0.2))
		match look.get("beard", ""):
			"neck":
				# all of it below the chin, where he believes it looks best
				m.ball(Vector3(0, 0.015, 0.045), Vector3(0.135, 0.06, 0.115), hair, 6)
				m.ball(Vector3(0, -0.04, 0.04), Vector3(0.1, 0.05, 0.09), hair, 6)
				for x: float in [-0.12, 0.12]:
					m.box(Vector3(x, 0.08, 0.04), Vector3(0.03, 0.14, 0.07), hair, 6)
				m.box(Vector3(0, 0.095, 0.155), Vector3(0.11, 0.014, 0.015), hair.lightened(0.1))
			"full":
				m.ball(Vector3(0, 0.03, 0.06), Vector3(0.15, 0.12, 0.12), hair, 6)
			"tache":
				m.soft(Vector3(0, 0.095, 0.16), Vector3(0.17, 0.045, 0.04), 0.02, hair)
		match look.get("hair_style", "short"):
			"short":
				m.ball(Vector3(0, 0.24, -0.025), Vector3(0.15, 0.1, 0.15), hair)
				m.soft(Vector3(0, 0.17, -0.08), Vector3(0.28, 0.2, 0.15), 0.06, hair)
			"pony": # long, thin and proud of it
				m.ball(Vector3(0, 0.24, -0.025), Vector3(0.15, 0.1, 0.15), hair)
				m.soft(Vector3(0, 0.13, -0.09), Vector3(0.3, 0.28, 0.14), 0.06, hair)
				m.bar(Vector3(0, 0.12, -0.16), Vector3(0.02, -0.2, -0.2), 0.045, hair, 0, 0, 7, 0.015)
			"bun":
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.155, 0.11, 0.155), hair)
				m.ball(Vector3(0, 0.34, -0.09), Vector3(0.09, 0.08, 0.09), hair)
				m.soft(Vector3(0, 0.14, -0.08), Vector3(0.29, 0.2, 0.14), 0.06, hair)
			"curlers":
				m.ball(Vector3(0, 0.22, -0.02), Vector3(0.155, 0.11, 0.155), hair)
				for i in 9:
					var a := i * TAU / 6
					var y := 0.3 if i < 6 else 0.35
					var r := 0.12 if i < 6 else 0.05
					m.at(Vector3(cos(a) * r, y, sin(a) * r - 0.03), Vector3(0, -rad_to_deg(a), 90)).cyl(Vector3(0, -0.045, 0), 0.034, 0.034, 0.09, Color("e88aa8") if i % 2 else Color("8ac0d8"), 0, 0, 7).at()
			"long":
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.16, 0.12, 0.16), hair)
				m.soft(Vector3(0, 0.05, -0.08), Vector3(0.31, 0.42, 0.14), 0.06, hair)
			"spike":
				for i in 7:
					var a := i * TAU / 7
					m.bar(Vector3(cos(a) * 0.08, 0.25, sin(a) * 0.08), Vector3(cos(a) * 0.14, 0.38, sin(a) * 0.13), 0.05, hair, 0, 0, 5, 0.005)
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.15, 0.09, 0.15), hair)
			"beehive":
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.165, 0.12, 0.165), hair).soft(Vector3(0, 0.14, -0.08), Vector3(0.31, 0.22, 0.15), 0.06, hair)
				for i in 5: m.ball(Vector3(0, 0.32 + i * 0.075, -0.04), Vector3(0.165 - i * 0.022, 0.06, 0.165 - i * 0.022), hair.lightened(0.05 * (i % 2)))
			"afro":
				m.ball(Vector3(0, 0.25, -0.05), Vector3(0.27, 0.24, 0.24), hair, 15)
			"layers": # you can't get this anywhere else
				for i in 4:
					m.ball(Vector3(0, 0.27 - i * 0.05, -0.04), Vector3(0.165 + i * 0.022, 0.075, 0.15 + i * 0.012), hair.lightened(0.07 * (i % 2)))
				for x: float in [-1.0, 1.0]: m.bar(Vector3(x * 0.15, 0.24, 0.05), Vector3(x * 0.23, 0.04, 0.0), 0.05, hair.lightened(0.06), 0, 0, 7, 0.03).ball(Vector3(x * 0.24, 0.05, 0.01), Vector3(0.05, 0.03, 0.05), hair.lightened(0.1))
				m.bar(Vector3(-0.1, 0.29, 0.1), Vector3(0.1, 0.33, 0.12), 0.05, hair.lightened(0.1), 0, 0, 7)
			"swan":
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.165, 0.11, 0.165), hair).ball(Vector3(0, 0.37, -0.06), Vector3(0.18, 0.1, 0.25), hair)
				for x: float in [-1.0, 1.0]: m.ball(Vector3(x * 0.15, 0.43, -0.12), Vector3(0.04, 0.12, 0.22), hair)
				m.bar(Vector3(0, 0.38, 0.12), Vector3(0, 0.6, 0.2), 0.045, hair).bar(Vector3(0, 0.6, 0.2), Vector3(0, 0.7, 0.14), 0.045, hair).ball(Vector3(0, 0.71, 0.18), Vector3(0.055, 0.05, 0.08), hair).bar(Vector3(0, 0.7, 0.24), Vector3(0, 0.67, 0.33), 0.025, Color("e8902a"), 0, 0, 6, 0.008)
				for x: float in [-1.0, 1.0]: m.ball(Vector3(x * 0.045, 0.73, 0.21), Vector3(0.012, 0.012, 0.012), Color.BLACK)
			"tower":
				m.ball(Vector3(0, 0.23, -0.02), Vector3(0.155, 0.1, 0.155), hair)
				for i in 9: m.box(Vector3(0, 0.33 + i * 0.1, -0.03), Vector3(0.27 - i * 0.02, 0.09, 0.27 - i * 0.02), hair.lightened(0.09 * (i % 2)))
				m.bar(Vector3(0, 1.2, -0.03), Vector3(0, 1.4, -0.03), 0.02, hair).ball(Vector3(0, 1.41, -0.03), Vector3(0.03, 0.03, 0.03), Color("ff4a3a"), 0, 1.6)
			"ring":
				m.soft(Vector3(0, 0.15, -0.05), Vector3(0.3, 0.12, 0.2), 0.05, hair)
		if look.has("glasses"):
			for x: float in [-1.0, 1.0]:
				for i in 8:
					var a := i * TAU / 8
					var b := (i + 1) * TAU / 8
					m.bar(Vector3(x * 0.067 + cos(a) * 0.056, 0.185 + sin(a) * 0.056, 0.17), Vector3(x * 0.067 + cos(b) * 0.056, 0.185 + sin(b) * 0.056, 0.17), 0.009, _c("glasses", "22222a"), 0, 0, 4)
				m.bar(Vector3(x * 0.115, 0.19, 0.165), Vector3(x * 0.14, 0.19, 0), 0.008, _c("glasses", "22222a"), 0, 0, 4)
			m.box(Vector3(0, 0.19, 0.172), Vector3(0.03, 0.012, 0.01), _c("glasses", "22222a"))
		_hat(m, look.get("hat", ""), 0.27))
	if look.get("hat", "") == "fishbowl":
		_glass()
	for x: float in [-1.0, 1.0]:
		_eye(_head, Vector3(x * 0.065, 0.185, 0.158), 0.034 if look.has("glasses") else 0.029, 0.016)
	_mouth = _part(_head, Vector3(0, 0.07, 0.146), func(m: Kit.Mesher) -> void: m.box(Vector3.ZERO, Vector3(0.075, 0.016, 0.03), Color("7a3a36")))
	var sleeve := _c("coat", "2a2a2e") if look.has("coat") else (_c("dress", "5a6a7a") if dress else top)
	for x: float in [-1.0, 1.0]:
		var a := _part(_torso, Vector3(x * (0.245 + belly * 0.05), 0.46, 0), func(m: Kit.Mesher) -> void:
			m.soft(Vector3(0, -0.13, 0), Vector3(0.13, 0.32, 0.14), 0.06, sleeve, 15))
		_arm.append(a)
		_fore.append(_part(a, Vector3(0, -0.27, 0), func(m: Kit.Mesher) -> void:
			m.soft(Vector3(0, -0.1, 0), Vector3(0.1, 0.26, 0.11), 0.05, sleeve if look.has("coat") or look.get("sleeves", true) else skin, 15)
			m.ball(Vector3(0, -0.25, 0.01), Vector3(0.05, 0.06, 0.055), skin)))
		var l := _part(_hips, Vector3(x * 0.1, -0.02, 0), func(m: Kit.Mesher) -> void:
			m.soft(Vector3(0, -0.19, 0), Vector3(0.17, 0.4, 0.18), 0.07, skin if dress else pants, 15))
		_leg.append(l)
		_shin.append(_part(l, Vector3(0, -0.37, 0), func(m: Kit.Mesher) -> void:
			var bare := shorts or dress
			m.soft(Vector3(0, -0.15, 0), Vector3(0.13, 0.34, 0.14), 0.05, skin if bare else pants, 15)
			if look.has("socks") and not (x > 0.0 and look.has("one_sock")):
				m.soft(Vector3(0, -0.24, 0), Vector3(0.14, 0.2, 0.15), 0.05, _c("socks", "e8e4d8"), 15)
			if look.has("sandals"):
				m.soft(Vector3(0, -0.355, 0.05), Vector3(0.12, 0.08, 0.25), 0.035, skin if x > 0.0 and look.has("one_sock") else _c("socks", "e8e4d8"))
				m.box(Vector3(0, -0.385, 0.05), Vector3(0.14, 0.03, 0.28), Color("5a3c26"))
				m.box(Vector3(0, -0.33, 0.09), Vector3(0.135, 0.05, 0.05), Color("5a3c26"))
			else:
				m.soft(Vector3(0, -0.355, 0.045), Vector3(0.13, 0.1, 0.27), 0.045, shoe)))


## The bowl itself, see-through.
func _glass() -> void:
	var s := SphereMesh.new()
	s.radius = 0.29
	s.height = 0.56
	s.radial_segments = 20
	s.rings = 10
	var g := MeshInstance3D.new()
	g.mesh = s
	g.position = Vector3(0, 0.13, 0.01)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.72, 0.92, 1.0, 0.26)
	m.emission_enabled = true
	m.emission = Color(0.4, 0.6, 0.7)
	m.emission_energy_multiplier = 0.25
	m.render_priority = 110
	g.material_override = m
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_head.add_child(g)


## A trilby, whatever he says, in any colour.
func _brim(m: Kit.Mesher, y: float, c: Color, band: Color, pat := 15, glow := 0.0, s := 1.0) -> void:
	m.at(Vector3(0, y, -0.01), Vector3(-6, 0, 3)).cyl(Vector3.ZERO, 0.225 * s, 0.215 * s, 0.02, c, pat, glow, 18).cyl(Vector3(0, 0.015, 0), 0.155 * s, 0.125 * s, 0.14 * s, c, pat, glow, 14)
	m.cyl(Vector3(0, 0.02, 0), 0.158 * s, 0.153 * s, 0.035 * s, band, 0, glow, 14).box(Vector3(0, 0.155 * s, 0), Vector3(0.04, 0.02, 0.2) * s, c.darkened(0.4)).at()


func _hat(m: Kit.Mesher, hat: String, y: float) -> void:
	match hat:
		"fedora": _brim(m, y, _c("hat_c", "7a5234"), Color("2c2018")) # and he'll tell you it's one
		"cone":
			m.box(Vector3(0, y, 0), Vector3(0.4, 0.03, 0.4), Color("e86a2a")).cyl(Vector3(0, y, 0), 0.17, 0.04, 0.42, Color("e86a2a"), 0, 0, 14).cyl(Vector3(0, y + 0.14, 0), 0.128, 0.094, 0.11, Color("f4f0ea"), 0, 0.2, 14)
		"lampshade":
			m.cyl(Vector3(0, y - 0.08, 0), 0.27, 0.16, 0.3, Color("f0d8a0"), 15, 0.6, 16).cyl(Vector3(0, y - 0.085, 0), 0.275, 0.272, 0.025, Color("a83a4a"), 0, 0, 16)
			for i in 12: m.bar(Vector3(cos(i * TAU / 12) * 0.27, y - 0.08, sin(i * TAU / 12) * 0.27), Vector3(cos(i * TAU / 12) * 0.27, y - 0.13, sin(i * TAU / 12) * 0.27), 0.01, Color("a83a4a"), 0, 0, 4)
		"sheriff":
			var c := Color("a8906a")
			m.at(Vector3(0, y, 0), Vector3(-4, 0, 0)).cyl(Vector3(0, 0, 0), 0.29, 0.28, 0.02, c, 0, 0, 18).cyl(Vector3(0, 0.015, 0), 0.155, 0.12, 0.17, c, 0, 0, 12).cyl(Vector3(0, 0.02, 0), 0.16, 0.155, 0.03, Color("4a3626"), 0, 0, 12).at()
		"cap":
			var c := _c("hat_c", "4a7a3a")
			m.ball(Vector3(0, y - 0.03, -0.01), Vector3(0.16, 0.11, 0.165), c)
			m.soft(Vector3(0, y - 0.02, 0.19), Vector3(0.2, 0.025, 0.16), 0.02, c.darkened(0.1))
		"hairnet": m.ball(Vector3(0, y - 0.03, -0.01), Vector3(0.17, 0.13, 0.175), Color("e8e8ec"), 15).cyl(Vector3(0, y - 0.05, -0.01), 0.17, 0.17, 0.025, Color("c8d4dc"), 0, 0, 14)
		"nightcap":
			m.cyl(Vector3(0, y - 0.03, 0), 0.165, 0.165, 0.05, Color("f0ece0"), 15, 0, 14).cyl(Vector3(0, y + 0.01, 0), 0.155, 0.1, 0.13, Color("5a78b0"), 16, 0, 12)
			m.bar(Vector3(0, y + 0.12, 0), Vector3(0.16, y + 0.2, -0.03), 0.085, Color("5a78b0"), 16, 0, 8, 0.05).bar(Vector3(0.16, y + 0.2, -0.03), Vector3(0.26, y + 0.04, -0.03), 0.05, Color("5a78b0"), 16, 0, 8, 0.02).ball(Vector3(0.27, y, -0.03), Vector3(0.045, 0.045, 0.045), Color("f0ece0"))
		"boater":
			m.cyl(Vector3(0, y, 0), 0.25, 0.25, 0.025, Color("ecdcae"), 0, 0, 20).cyl(Vector3(0, y + 0.02, 0), 0.155, 0.155, 0.12, Color("ecdcae"), 0, 0, 18).cyl(Vector3(0, y + 0.03, 0), 0.16, 0.16, 0.05, Color("c83a32"), 0, 0, 18).cyl(Vector3(0, y + 0.045, 0), 0.162, 0.162, 0.018, Color("f4f0ea"), 0, 0, 18)
			m.ball(Vector3(0.1, y + 0.07, 0.13), Vector3(0.045, 0.045, 0.015), Color("3a6ac8"), 0, 0.2)
		"straw":
			m.cyl(Vector3(0, y, 0), 0.32, 0.3, 0.02, Color("cdb062"), 0, 0, 16).cyl(Vector3(0, y, 0), 0.155, 0.13, 0.12, Color("cdb062"), 0, 0, 12)
		"fishbowl":
			m.cyl(Vector3(0, y - 0.37, 0.0), 0.2, 0.2, 0.05, Color("8c9296"), 0, 0, 16)
			m.at(Vector3(0, y + 0.13, -0.01), Vector3(-6, 0, 3)).cyl(Vector3.ZERO, 0.225, 0.215, 0.02, Color("2b2a30"), 0, 0, 18).cyl(Vector3(0, 0.015, 0), 0.155, 0.125, 0.13, Color("2b2a30"), 15, 0, 14).cyl(Vector3(0, 0.02, 0), 0.158, 0.153, 0.035, Color("8a2f36"), 0, 0, 14).at()
		"antlers":
			m.cyl(Vector3(0, y - 0.03, 0), 0.172, 0.172, 0.03, Color("7a5234"), 0, 0, 14)
			for x: float in [-1.0, 1.0]: m.bar(Vector3(x * 0.08, y, 0), Vector3(x * 0.2, y + 0.3, 0), 0.02, Color("8a6a44"), 15, 0, 6).bar(Vector3(x * 0.14, y + 0.15, 0), Vector3(x * 0.3, y + 0.19, 0.02), 0.016, Color("8a6a44"), 15, 0, 6)
		"propeller":
			for i in 8:
				var a := i * TAU / 8
				m.ball(Vector3(cos(a) * 0.075, y + 0.0, sin(a) * 0.075), Vector3(0.09, 0.1, 0.09), [Color("c83a32"), Color("e8c040"), Color("3a7ac8"), Color("4aa050")][i % 4], 0, 0, 5, 7)
			m.cyl(Vector3(0, y + 0.08, 0), 0.015, 0.015, 0.09, Color("d8d4c8"))
			m.at(Vector3(0, y + 0.17, 0), Vector3(0, 35, 0)).box(Vector3.ZERO, Vector3(0.34, 0.012, 0.05), Color("e8c040")).at()
		"wizard":
			m.cyl(Vector3(0, y, 0), 0.29, 0.28, 0.02, Color("3a3a8a"), 15, 0, 16)
			m.bar(Vector3(0, y, 0), Vector3(0.03, y + 0.3, -0.03), 0.155, Color("3a3a8a"), 15, 0, 12, 0.08)
			m.bar(Vector3(0.03, y + 0.3, -0.03), Vector3(0.13, y + 0.48, -0.08), 0.08, Color("3a3a8a"), 15, 0, 10, 0.012)
			for i in 5:
				var a := i * TAU / 5
				m.ball(Vector3(cos(a) * 0.13, y + 0.08 + (i % 3) * 0.05, sin(a) * 0.13), Vector3(0.025, 0.025, 0.025), Color("ffd860"), 0, 0.8, 4, 5)
		"viking":
			m.ball(Vector3(0, y - 0.02, 0), Vector3(0.17, 0.16, 0.175), Color("9aa2a8"))
			m.cyl(Vector3(0, y - 0.03, 0), 0.178, 0.174, 0.045, Color("b8923a"), 0, 0, 14)
			m.box(Vector3(0, y - 0.06, 0.17), Vector3(0.03, 0.12, 0.02), Color("b8923a"))
			for x: float in [-1.0, 1.0]:
				m.bar(Vector3(x * 0.15, y + 0.03, 0), Vector3(x * 0.27, y + 0.09, 0), 0.05, Color("e0d8bc"), 0, 0, 8, 0.04)
				m.bar(Vector3(x * 0.27, y + 0.09, 0), Vector3(x * 0.3, y + 0.26, 0), 0.04, Color("e0d8bc"), 0, 0, 8, 0.006)
		"tophat":
			m.at(Vector3(0, y, 0), Vector3(-5, 0, 4)).cyl(Vector3.ZERO, 0.24, 0.24, 0.02, Color("1c1b20"), 0, 0, 18).cyl(Vector3(0, 0.01, 0), 0.15, 0.165, 0.27, Color("1c1b20"), 15, 0, 16).cyl(Vector3(0, 0.015, 0), 0.155, 0.156, 0.045, Color("7a3a8a"), 0, 0, 16).at()
		"crown":
			m.cyl(Vector3(0, y - 0.02, 0), 0.14, 0.155, 0.08, Color("e8b83a"), 0, 0.1, 10)
			for i in 6:
				var a := i * TAU / 6
				m.bar(Vector3(cos(a) * 0.145, y + 0.05, sin(a) * 0.145), Vector3(cos(a) * 0.165, y + 0.15, sin(a) * 0.165), 0.035, Color("e8b83a"), 0, 0.1, 5, 0.006)
		"bowler":
			m.cyl(Vector3(0, y, 0), 0.22, 0.22, 0.02, Color("2a2624"), 0, 0, 16).ball(Vector3(0, y + 0.02, 0), Vector3(0.16, 0.15, 0.16), Color("2a2624"))
		"visor":
			m.cyl(Vector3(0, y - 0.06, 0), 0.16, 0.16, 0.05, Color("3a8a5a"), 15, 0, 14)
			m.soft(Vector3(0, y - 0.05, 0.2), Vector3(0.26, 0.025, 0.2), 0.02, Color("4aa86a"), 0, 0.1)
		"bikehelmet":
			m.ball(Vector3(0, y - 0.02, -0.01), Vector3(0.185, 0.15, 0.2), Color("f0b020"), 0, 0.05)
			for x: float in [-0.07, 0.0, 0.07]: m.ball(Vector3(x, y + 0.1, 0.02), Vector3(0.018, 0.03, 0.12), Color("2a2430"))
			for x: float in [-1.0, 1.0]: m.bar(Vector3(x * 0.155, y - 0.05, 0), Vector3(0, y - 0.29, 0.08), 0.012, Color("5a4030"))
		"scarf":
			m.ball(Vector3(0, y - 0.02, -0.01), Vector3(0.165, 0.11, 0.17), Color("d83a3a"), 16).ball(Vector3(-0.06, y + 0.1, 0.1), Vector3(0.07, 0.03, 0.04), Color("d83a3a")).ball(Vector3(0.06, y + 0.1, 0.1), Vector3(0.07, 0.03, 0.04), Color("d83a3a"))
		"mask":
			m.soft(Vector3(0, y - 0.02, 0.15), Vector3(0.24, 0.08, 0.05), 0.03, Color("ff9ac0"), 15)


func _eye(parent: Node3D, at: Vector3, r: float, pupil: float, lid := Color.WHITE) -> void:
	var e := _part(parent, at, func(m: Kit.Mesher) -> void:
		m.ball(Vector3.ZERO, Vector3(r, r * 1.1, r * 0.55), Color("f2efe6"), 0, 0.06, 5, 9)
		m.ball(Vector3(0, 0, r * 0.5), Vector3(pupil, pupil * 1.1, r * 0.25), _c("eye", "2a221e"), 0, 0, 5, 8))
	_eyes.append(e)


func face_to(p: Vector3) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() > 0.05:
		turn(atan2(d.x, d.z))


func turn(a: float, now := false) -> void:
	_turn_to = a
	_turning = true
	if now:
		rotation.y = a


func facing() -> Vector3:
	return Vector3(sin(rotation.y), 0, cos(rotation.y))


## Changes clothes: rebuilds the body from new parts.
func wear(l: Dictionary) -> void:
	for c in [_hips, _zz]:
		if c:
			c.queue_free()
	_zz = null
	for list: Array in [_arm, _fore, _leg, _shin, _eyes, _stalks]:
		list.clear()
	look = l
	alien = l.get("alien", false)
	tall = l.get("tall", 1.0)
	_build()
	if _ghost: show_through()


func _process(dt: float) -> void:
	_t += dt
	if _turning:
		rotation.y = lerp_angle(rotation.y, _turn_to, 1.0 - exp(-dt * 12.0))
	talking = maxf(0.0, talking - dt)
	var k := 1.0 - exp(-dt * 14.0)
	var was := _aside
	_aside = _aside.move_toward(aside, dt * 3.2)
	var feet := maxf(speed, was.distance_to(_aside) / maxf(dt, 0.001) * 0.6)
	var walk := clampf(feet / 1.6, 0.0, 1.0)
	var run := clampf((speed - 2.6) / 1.6, 0.0, 1.0)
	var pace := (5.2 + run * 3.0) * (1.25 if alien else 1.0)
	var before := _step
	if feet > 0.1:
		_step += dt * pace * clampf(feet / 2.0, 0.7, 1.3)
		if floorf(before / PI) != floorf(_step / PI):
			stepped.emit()
	var sw := sin(_step) * walk
	var breathe := sin(_t * 1.8)
	var hip := Vector3(0, _hip_y + absf(cos(_step)) * 0.035 * walk + breathe * 0.004, 0)
	var hipr := Vector3.ZERO
	var tor := Vector3(0.05 * walk + 0.13 * run, sw * 0.08, sw * (0.09 if alien else 0.03))
	var head := Vector3(0, sin(_t * 0.43) * 0.16, breathe * 0.01)
	var stride := 0.55 + run * 0.35
	var l0 := Vector3(sw * stride, 0, 0); var l1 := Vector3(-sw * stride, 0, 0)
	var s0 := Vector3(maxf(0, -cos(_step)) * walk * (0.7 + run * 0.6), 0, 0); var s1 := Vector3(maxf(0, cos(_step)) * walk * (0.7 + run * 0.6), 0, 0)
	var out := 0.22 if look.get("belly", 0.0) > 0.5 else 0.1
	if alien: out = 0.35
	var a0 := Vector3(-sw * stride * 0.8, 0, -out); var a1 := Vector3(sw * stride * 0.8, 0, out)
	var f0 := Vector3(-0.12 - run * 1.2, 0, 0); var f1 := Vector3(-0.12 - run * 1.2, 0, 0)
	if sneaking and pose == "stand":
		hip.y -= 0.16 if not alien else 0.05
		tor.x += 0.5
		head.x = -0.35
		l0.x -= 0.6; l1.x -= 0.6; s0.x += 1.0; s1.x += 1.0
		a0.x -= 0.6; a1.x -= 0.6; f0.x = -1.4; f1.x = -1.4
	match pose:
		"shamble": # up, but not awake
			var sh := sin(_t * 2.1 + tall * 40.0)
			tor = Vector3(0.24, sh * 0.12, sh * 0.13); head = Vector3(0.42, sh * 0.1, 0.38 + sh * 0.08)
			a0 = Vector3(-1.05 + sh * 0.12, 0, -0.1); a1 = Vector3(-0.85 - sh * 0.12, 0, 0.12); f0 = Vector3(-0.35, 0, 0); f1 = Vector3(-0.5, 0, 0)
			l0 *= 0.6; l1 *= 0.6; s1 = Vector3.ZERO
		"tee": # nobody told the arms
			hip.y = _hip_y; tor = Vector3.ZERO; head = Vector3.ZERO
			a0 = Vector3(0, 0, -PI / 2); a1 = Vector3(0, 0, PI / 2); f0 = Vector3.ZERO; f1 = Vector3.ZERO
		"sit":
			hip.y = 0.52 if not alien else 0.42
			l0 = Vector3(-1.5, 0, -0.12); l1 = Vector3(-1.5, 0, 0.12); s0 = Vector3(1.45, 0, 0); s1 = Vector3(1.45, 0, 0)
			a0 = Vector3(-0.35, 0, -0.1); a1 = Vector3(-0.35, 0, 0.1); f0.x = -0.8; f1.x = -0.8
		"scoot": # stood on the back of the cart, holding on. A push with one foot, now and then
			var kick := maxf(0.0, sin(_t * 5.0)) if fmod(_t, 3.8) < 1.3 else 0.0
			tor = Vector3(0.3 + kick * 0.12, 0, 0); head = Vector3(-0.22, sin(_t * 0.8) * 0.12, 0)
			hip.y = _hip_y - 0.05 - kick * 0.04
			l0 = Vector3(-0.22, 0, -0.04); s0 = Vector3(0.3, 0, 0)
			l1 = Vector3(0.35 + sin(_t * 2.3) * 0.08 + kick * 0.5, 0, 0.04); s1 = Vector3(0.75 - kick * 0.7, 0, 0)
			a0 = Vector3(-1.15, 0.1, -0.12); a1 = Vector3(-1.15, -0.1, 0.12); f0 = Vector3(-0.35, 0, 0); f1 = Vector3(-0.35, 0, 0)
		"type":
			hip.y = 0.52
			l0 = Vector3(-1.5, 0, -0.12); l1 = Vector3(-1.5, 0, 0.12); s0 = Vector3(1.45, 0, 0); s1 = Vector3(1.45, 0, 0)
			tor.x = 0.12
			a0 = Vector3(-0.75, 0.2, -0.05); a1 = Vector3(-0.75, -0.2, 0.05); f0.x = -0.75 + sin(_t * 17) * 0.1; f1.x = -0.75 + cos(_t * 19) * 0.1
			head.y = sin(_t * 0.7) * 0.06
		"lie":
			hip = Vector3(0, 0.16, 0)
			hipr = Vector3(-PI / 2, 0, 0)
			tor = Vector3.ZERO
			head = Vector3(0, sin(_t * 0.4) * 0.3, 0)
			a0 = Vector3(0, 0, -0.25); a1 = Vector3(0, 0, 0.25); l0 = Vector3(0, 0, -0.08); l1 = Vector3(0, 0, 0.08); s0 = Vector3.ZERO; s1 = Vector3.ZERO
		"float":
			hip.y += 0.1 + sin(_t * 1.6) * 0.08
			hipr = Vector3(sin(_t * 0.9) * 0.35 - 0.3, 0, cos(_t * 0.7) * 0.25)
			l0 = Vector3(sin(_t * 5) * 0.6, 0, -0.2); l1 = Vector3(-sin(_t * 5) * 0.6, 0, 0.2); s0.x = 0.6; s1.x = 0.6
			a0 = Vector3(-2.4 + sin(_t * 9) * 0.5, 0, -0.6); a1 = Vector3(-2.4 - sin(_t * 9) * 0.5, 0, 0.6)
		"panic":
			a0 = Vector3(-2.7 + sin(_t * 15) * 0.3, 0, -0.35); a1 = Vector3(-2.7 + cos(_t * 15) * 0.3, 0, 0.35); f0.x = -0.3; f1.x = -0.3
			head.x = -0.2
			hip.y += absf(sin(_t * 11)) * 0.03
		"ground": # sat on the grass, by the water
			hip.y = 0.17 + breathe * 0.004
			l0 = Vector3(-1.75, 0, -0.16); l1 = Vector3(-1.62, 0, 0.16); s0 = Vector3(0.75, 0, 0); s1 = Vector3(0.5, 0, 0)
			tor.x = 0.12
			a0 = Vector3(-0.75, 0, 0.12); a1 = Vector3(-0.75, 0, -0.12); f0.x = -0.35; f1.x = -0.35
		"cower":
			hip.y -= 0.3 if not alien else 0.08
			tor.x = 0.7
			l0.x = -1.2; l1.x = -1.2; s0.x = 1.9; s1.x = 1.9
			a0 = Vector3(-2.3, 0.4, 0.2); a1 = Vector3(-2.3, -0.4, -0.2); f0.x = -1.5; f1.x = -1.5
			tor.z = sin(_t * 30) * 0.02
		"point":
			a1 = Vector3(-1.55 + sin(_t * 6) * 0.04, 0, 0.1); f1.x = -0.05
		"hold":
			a0 = Vector3(-0.8, 0, 0.1); a1 = Vector3(-0.8, 0, -0.1); f0.x = -1.0; f1.x = -1.0
		"cheer":
			a0 = Vector3(-2.8, 0, -0.4 + sin(_t * 9) * 0.2); a1 = Vector3(-2.8, 0, 0.4 - sin(_t * 9) * 0.2)
			hip.y += absf(sin(_t * 7)) * 0.08
		"lecture": # one finger up. Actually...
			a1 = Vector3(-2.0 + sin(_t * 8) * 0.2, 0, 0.25); f1.x = -0.9
			a0 = Vector3(0.2, 0, -0.5); f0.x = -1.4
			head.x = -0.12 + sin(_t * 9) * 0.05
		"bored":
			head.x = 0.35 + sin(_t * 1.3) * 0.15; head.z = 0.2
			tor.x = 0.18
			a0 = Vector3(0, 0, -0.08); a1 = Vector3(0, 0, 0.08)
		"asleep":
			hip.y = 0.2 if not alien else _hip_y - 0.12
			head = Vector3(0.5 + breathe * 0.05, 0, 0.25)
			l0 = Vector3(-1.4, 0, -0.2); l1 = Vector3(-1.4, 0, 0.2); s0 = Vector3.ZERO; s1 = Vector3.ZERO
			a0 = Vector3(0, 0, -0.15); a1 = Vector3(0, 0, 0.15); tor.x = 0.1
		"arms":
			a0 = Vector3(-0.75, 0.6, 0.5); a1 = Vector3(-0.75, -0.6, -0.5); f0.x = -1.7; f1.x = -1.7
		"hips":
			a0 = Vector3(0.25, 0, -0.75); a1 = Vector3(0.25, 0, 0.75); f0 = Vector3(-0.4, 0, 1.3); f1 = Vector3(-0.4, 0, -1.3)
	if talking > 0.0:
		head.x += sin(_t * 9.0) * 0.05
		head.z += sin(_t * 5.3) * 0.05
		if pose == "stand":
			a1.x -= 0.5 + sin(_t * 4.0) * 0.25; f1.x -= 0.7
	_hips.position = (_hips.position - _beside).lerp(hip, k)
	_beside = global_basis.inverse() * _aside
	_hips.position += _beside
	_hips.rotation = _hips.rotation.lerp(hipr, k)
	_torso.rotation = _torso.rotation.lerp(tor, k)
	_head.rotation = _head.rotation.lerp(head, k)
	_arm[0].rotation = _arm[0].rotation.lerp(a0, k); _arm[1].rotation = _arm[1].rotation.lerp(a1, k)
	_fore[0].rotation = _fore[0].rotation.lerp(f0, k); _fore[1].rotation = _fore[1].rotation.lerp(f1, k)
	_leg[0].rotation = _leg[0].rotation.lerp(l0, k); _leg[1].rotation = _leg[1].rotation.lerp(l1, k)
	_shin[0].rotation = _shin[0].rotation.lerp(s0, k); _shin[1].rotation = _shin[1].rotation.lerp(s1, k)
	var shut := 0.12 if fmod(_t, 3.7) < 0.12 or pose == "asleep" else (0.55 if pose == "bored" else 1.0)
	for i in _eyes.size():
		_eyes[i].scale = Vector3(1, shut, 1)
	for i in _stalks.size():
		_stalks[i].rotation = Vector3(sin(_t * 1.3 + i * 1.7) * 0.13 - tor.x, 0, cos(_t * 1.1 + i) * 0.14 + (0.7 * (i * 2 - 1) if pose == "asleep" else 0.0))
	_mouth.scale.y = 1.0 + (absf(sin(_t * 13.0)) * (4.0 if not alien else 2.6) if talking > 0.0 else (3.0 if pose in ["panic", "float"] else 0.0))
	if pose == "asleep" and _zz == null:
		_zz = Kit.label(Transform3D(Basis(), Vector3(0.2, 1.5, 0)), "z", 0.4, Color("cfe0ff"))
		_zz.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_zz.shaded = false
		add_child(_zz)
	if _zz:
		_zz.visible = pose == "asleep"
		_zz.text = "z" if fmod(_t, 1.8) < 0.6 else ("zz" if fmod(_t, 1.8) < 1.2 else "zZz")
		_zz.position.y = 1.35 + fmod(_t, 1.8) * 0.15


## A small ball of static that says something is wrong with this person.
func flash(c: Color, a: float) -> void:
	for m in find_children("*", "MeshInstance3D", true, false):
		m.set_instance_shader_parameter("flash", Color(c, a))
