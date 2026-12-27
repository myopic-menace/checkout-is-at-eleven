class_name Maker
extends Mini
## Making the housekeeper: a turntable, a mirror and a long list.

const NAMES := ["Robin", "Sam", "Alex", "Jo", "Frankie", "Pat", "Casey", "Bernie", "Charlie", "Dusty", "Marty", "Lee", "Jamie", "Rosa", "Hank", "Mabel", "Ollie", "Winnie", "Ray", "Tess", "Gus", "Ida", "Kim", "Moe", "Nina", "Quinn", "Ruth", "Vic", "Wren", "Zed"]
const SKIN := ["f4cdb4", "ecc0a0", "e0ac88", "cf9570", "b57a54", "94603f", "744830", "573524"]
const HAIR := ["1c1614", "3a261c", "5e3c26", "8a5a34", "c08a4a", "e8c878", "c8582a", "9a9490", "e8e4dc", "d84a7a", "7a5ad0", "2f9a8a", "4a8ad8"]
const STYLES := [["short", "Short"], ["long", "Long"], ["pony", "Ponytail"], ["bun", "Bun"], ["afro", "Big and round"], ["curlers", "Still in curlers"], ["beehive", "Beehive"], ["spike", "Spiky"], ["ring", "Mostly gone"], ["swan", "Swan"], ["tower", "Radio tower"], ["layers", "Layers"], ["", "None"]]
const BEARD := [["", "None"], ["tache", "Mustache"], ["full", "Full"], ["neck", "It's below the chin"]]
const GLASSES := [["", "None"], ["22222a", "Black"], ["c83a5a", "Red"], ["e8c040", "Gold"], ["3a9a9a", "Teal"]]
const HATS := [["", "None"], ["cap", "Cap"], ["hairnet", "Hairnet"], ["scarf", "Headscarf"], ["visor", "Visor"], ["nightcap", "Nightcap"], ["mask", "Sleep mask"], ["straw", "Straw hat"], ["tophat", "Top hat"], ["propeller", "Propeller"], ["lampshade", "Lampshade"], ["cone", "Traffic cone"], ["crown", "Crown"]]
const CUT := [["pants", "Tunic and pants"], ["shorts", "Tunic and shorts"], ["dress", "Dress"], ["overalls", "Overalls"]]
const CLOTH := ["2f8a80", "c84a3a", "7a5ab0", "d8a030", "3a6ab0", "e07a9a", "5a8a4a", "e8e0d0", "3a3440"]
const PAT := [[15, "Plain"], [8, "Stripes"], [16, "Tartan"], [18, "Cow"], [9, "Pleats"]]
const APRON := [["f4ecdc", "White"], ["ffb0c0", "Pink"], ["8ad8d0", "Mint"], ["2a2430", "Black"], ["", "None"]]
const BUILD := [[0.0, "Slim"], [0.35, "Medium"], [0.7, "Round"], [1.0, "Rounder"]]
const TALL := [[0.84, "Short"], [0.93, "Shortish"], [1.0, "Middling"], [1.07, "Tall"], [1.15, "Mind the sign"]]
const SHOES := ["f0f0f0", "2a2430", "d83a3a", "e8b03a", "4aa0a0", "e88aa0"]

var pick := {"name": 0, "skin": 2, "hair": 1, "style": 0, "beard": 0, "glasses": 0, "hat": 0, "cut": 0, "cloth": 0, "pat": 0, "apron": 0, "build": 1, "tall": 2, "shoes": 0}
var called := NAMES[0]
var rows := [["name", "Name"], ["skin", "Skin"], ["style", "Hair"], ["hair", "Hair color"], ["beard", "Beard"], ["glasses", "Glasses"], ["hat", "Hat"], ["build", "Build"], ["tall", "Height"], ["cut", "Uniform"], ["cloth", "Uniform color"], ["pat", "Pattern"], ["apron", "Apron"], ["shoes", "Shoes"], ["any", "Surprise me"], ["done", "That's me"]]
var at := 0
var spin := 0.0
var _view: SubViewport
var _who: Person
var _table: Node3D


static func usual() -> Dictionary: return look_of({"skin": 2, "hair": 1, "style": 0, "beard": 0, "glasses": 0, "hat": 0, "cut": 0, "cloth": 0, "pat": 0, "apron": 0, "build": 1, "tall": 2, "shoes": 0})


static func look_of(q: Dictionary) -> Dictionary:
	var cloth: String = CLOTH[q.cloth]
	var l := {"skin": SKIN[q.skin], "hair": HAIR[q.hair], "hair_style": STYLES[q.style][0], "pat": PAT[q.pat][0], "belly": BUILD[q.build][0], "tall": TALL[q.tall][0], "shoes": SHOES[q.shoes]}
	match CUT[q.cut][0]:
		"dress": l.dress = cloth
		"overalls":
			l.top = "f0e8d8"
			l.legs = cloth
			l.straps = cloth
		_:
			l.top = cloth
			l.legs = Color(cloth).darkened(0.35).to_html(false)
			if CUT[q.cut][0] == "shorts": l.shorts = true
	for k: Array in [["beard", BEARD], ["glasses", GLASSES], ["hat", HATS], ["apron", APRON]]:
		if k[1][q[k[0]]][0] != "": l[k[0]] = k[1][q[k[0]]][0]
	return l


func _init(opts := {}) -> void:
	super(opts)
	page_only = true


func begin() -> void:
	if o.has("pick"): pick.merge(o.pick, true)
	if o.has("called"): called = o.called
	else:
		pick.name = randi() % NAMES.size()
		called = NAMES[pick.name]
		at = rows.size() - 1 # somebody's been made already. Anybody who'd rather just begin can
	_view = SubViewport.new()
	_view.size = Vector2i(260, 330)
	_view.own_world_3d = true
	add_child(_view)
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = 2.95 # room for the tallest of them, in the tallest hat
	_view.add_child(c)
	c.look_at_from_position(Vector3(0, 1002.3, 5), Vector3(0, 1001.2, 0))
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("17303a")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("a8a0c0")
	e.ambient_light_energy = 0.75
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = e
	_view.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation_degrees = Vector3(-34, 32, 0)
	s.light_color = Color("ffe0b8")
	s.light_energy = 1.5
	s.shadow_enabled = true
	_view.add_child(s)
	_table = Node3D.new()
	_table.position.y = 1000.0
	_view.add_child(_table)
	_table.add_child(Kit.prop("rug", {}))
	dress()


func dress() -> void:
	var l := look_of(pick)
	if _who: _who.wear(l)
	else:
		_who = Person.make("You", l)
		_table.add_child(_who)


func auto() -> void:
	at = rows.size() - 1
	turn(1)


func step(dt: float) -> void:
	spin += dt * 0.7
	_table.rotation.y = sin(spin) * 0.8


func list(k: String) -> Array:
	return {"name": NAMES, "skin": SKIN, "hair": HAIR, "style": STYLES, "beard": BEARD, "glasses": GLASSES, "hat": HATS, "cut": CUT, "cloth": CLOTH, "pat": PAT, "apron": APRON, "build": BUILD, "tall": TALL, "shoes": SHOES}[k]


func turn(way: int) -> void:
	var k: String = rows[at][0]
	if k == "done":
		G.called = called.strip_edges() if called.strip_edges() != "" else "Robin"
		G.looks = look_of(pick)
		G.flags["made"] = pick.duplicate()
		Sound.play("win", -4.0)
		end(1.0)
		return
	if k == "any":
		for q: String in pick:
			if q == "name": continue
			pick[q] = randi() % list(q).size()
		if randf() < 0.5: pick.hat = 0
		if randf() < 0.5: pick.beard = 0
		Sound.play("pop", -6.0)
	else:
		pick[k] = wrapi(int(pick[k]) + way, 0, list(k).size())
		if k == "name": called = NAMES[pick.name]
		Sound.play("tick", -10.0)
	dress()


func row_rect(i: int) -> Rect2: return Rect2(size.x / 2 - 40, size.y / 2 - 290 + i * 38, 500, 35)


## Any name at all, with a stick or with keys.
func _spell() -> void:
	get_parent().add_child(Slots.Naming.new({"was": called, "fresh": true, "head": "What do they call you?", "then": func(to: String) -> void: called = to}))


func carries(way: String) -> bool: return way in ["up", "down"]


func _input(e: InputEvent) -> void:
	if ended or get_index() != get_parent().get_child_count() - 1: return
	# the name can be typed as well
	if at == 0 and e is InputEventKey and e.pressed: # so W and S are letters here, and only the arrows go up and down
		if e.keycode == KEY_BACKSPACE:
			called = called.left(-1)
			get_viewport().set_input_as_handled()
			return
		if e.unicode >= 32 and called.length() < 14 and e.keycode not in [KEY_ENTER, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			called += char(e.unicode)
			get_viewport().set_input_as_handled()
			return
	if at == 0 and e is InputEventKey and e.pressed and e.keycode not in [KEY_ENTER, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ESCAPE]: return
	if e.is_action_pressed("g_back") and not e is InputEventMouseButton: end(-1.0)
	elif e.is_action_pressed("g_down"): at = Nudge.along(at, 1, rows.size()); Sound.play("tick", -14.0)
	elif e.is_action_pressed("g_up"): at = Nudge.along(at, -1, rows.size()); Sound.play("tick", -14.0)
	elif e.is_action_pressed("g_right"): turn(1) if rows[at][0] != "done" and not (Nudge.again and rows[at][0] == "any") else null
	elif e.is_action_pressed("g_left"): turn(-1) if rows[at][0] != "done" and not (Nudge.again and rows[at][0] == "any") else null
	elif e.is_action_pressed("g_use") and rows[at][0] == "name":
		Sound.play("pick", -8.0)
		get_viewport().set_input_as_handled()
		_spell()
	elif e.is_action_pressed("g_use"): turn(1)
	elif e.is_action_pressed("g_tool"):
		at = rows.size() - 2
		turn(1)
	elif e.is_action_pressed("g_pause") and Controls.pad: at = rows.size() - 1
	elif e is InputEventMouseMotion:
		for i in rows.size():
			if row_rect(i).has_point(e.position): at = i
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		for i in rows.size():
			if row_rect(i).has_point(e.position):
				at = i
				turn(-1 if e.button_index == MOUSE_BUTTON_RIGHT or e.position.x < row_rect(i).position.x + 250 and e.position.x > row_rect(i).position.x + 190 else 1)
	else: return
	get_viewport().set_input_as_handled()


func _draw() -> void:
	var pic := Art.pic("view-laundry-room")
	if pic:
		var k := maxf(size.x / pic.get_width(), size.y / pic.get_height())
		draw_texture_rect(pic, Rect2((size - pic.get_size() * k) / 2, pic.get_size() * k), false, Color(0.4, 0.4, 0.46))
	middle(Vector2(size.x / 2, size.y / 2 - 312), "The new housekeeper", 46 if size.y < 760 else 62, UI.PINK, Kit.neon)
	var r := Rect2(size.x / 2 - 500, size.y / 2 - 290, 430, 545)
	draw_rect(r.grow(8), Color("6a4028"))
	draw_texture_rect(_view.get_texture(), r, false)
	draw_rect(r, Color("e8c078"), false, 4)
	for i in rows.size():
		var q := row_rect(i)
		var on := i == at
		var k: String = rows[i][0]
		draw_rect(q, Color(1.0, 0.3, 0.42, 0.6) if on else Color(0.06, 0.05, 0.1, 0.86))
		if on: draw_rect(q, UI.PINK, false, 2)
		text(q.position + Vector2(14, 25), rows[i][1], 22, UI.TEXT if on else UI.DIM, Kit.bold)
		if k in ["any", "done"]: continue
		var v: Variant = list(k)[pick[k]]
		if on: text(q.position + Vector2(196, 25), "<", 22, UI.TEAL)
		if on: text(q.position + Vector2(474, 25), ">", 22, UI.TEAL)
		if k == "name": text(q.position + Vector2(220, 25), called + ("_" if on and fmod(t, 1.0) < 0.5 and not Controls.pad else ""), 22, UI.TEXT)
		elif v is Array: text(q.position + Vector2(220, 25), str(v[1]), 22, UI.TEXT)
		else:
			for j in list(k).size():
				var dot := q.position + Vector2(230 + j * 18, 18)
				draw_circle(dot, 9.5 if j == pick[k] else 6.5, Color(1, 1, 1, 0.55)) # or the dark ones aren't there at all
				draw_circle(dot, 8 if j == pick[k] else 5, Color(str(list(k)[j])))
				if j == pick[k]: draw_arc(dot, 10, 0, TAU, 20, Color.WHITE, 2)
	middle(Vector2(size.x / 2, size.y / 2 + (340 if size.y < 760 else 350)), ("%s to spell it, or %s for one of these." % [Controls.key("use"), Controls.key("move")] if Controls.pad else "Type it, or the arrow keys for one of these.") if at == 0 else "%s to choose,%s %s to leave. Your mirror changes it later." % [Controls.key("move"), " %s for a surprise," % Controls.key("tool") if Controls.pad else "", Controls.key("back")], 20, UI.TEXT)
