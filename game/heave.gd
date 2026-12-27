class_name Heave
extends Mini
## Everybody's got hold of the blanket. You pull when they pull, and you breathe when they breathe.
## o: crew (whoever's behind you, nearest first), corner (what's being pulled), dir (which way), beats (how many good ones it takes), late (how many of them only turn up halfway)

const ROUND := 1.7 # once in, once out
const PULLING := 0.95 # and how much of that's the pull
var k := 0.0 # how far it's come
var lean := 0.0
var hem: Node3D
var _from := Vector3.ZERO
var _feet := Vector3.ZERO
var _said := -1


func teach() -> Array: return ["Everybody pulls together. Hold {use} when they heave, and let go when they breathe."]


func begin() -> void:
	_from = (o.corner as Node3D).position
	var dir: Vector3 = o.dir
	_feet = _from + dir * 2.1
	hem = Kit.prop("hw_hem", {"n": o.crew.size()})
	Game.me.place.add_child(hem)
	hem.rotation.y = atan2(dir.x, dir.z)
	for i in o.crew.size():
		var f: Person = o.crew[i]
		f.pose = "hold"
		f.visible = i < o.crew.size() - int(o.get("late", 0))
	Game.me.you.pose = "hold"
	_place()


func _exit_tree() -> void:
	if is_instance_valid(hem): hem.queue_free()
	Game.me.you.rotation.x = 0.0
	Game.me.you.pose = "stand"


func heaving() -> bool: return fmod(t, ROUND) < PULLING


func auto() -> void: # nobody's left out for being skipped
	for f: Person in o.crew: f.visible = true
	k = 1.0
	_place()
	end(1.0)


func step(dt: float) -> void:
	if ended: return
	var held := Input.is_action_pressed("g_use") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var now := heaving()
	if now and int(t / ROUND) != _said:
		_said = int(t / ROUND)
		Sound.play("groan", -14.0, 1.0 + 0.1 * (_said % 3))
	lean = move_toward(lean, (1.0 if held else 0.45) if now else 0.0, dt * 5.0)
	if held and now:
		k += dt / (PULLING * float(o.beats))
		Game.me.stage.shake = maxf(Game.me.stage.shake, 0.06)
	for i in int(o.get("late", 0)):
		var f: Person = o.crew[o.crew.size() - 1 - i]
		if k > 0.45 and not f.visible:
			f.visible = true
			Sound.play("pop", -6.0)
	k = minf(k, 1.0)
	_place()
	if k >= 1.0:
		Sound.play("rustle", 0.0, 0.5)
		end(1.0, 0.35)


func _place() -> void:
	var dir: Vector3 = o.dir
	var gone := dir * (k * 2.4)
	(o.corner as Node3D).position = _from + gone
	hem.position = _from + gone + Vector3(0, 0.72, 0)
	var all: Array = [Game.me.you]
	all.append_array(o.crew)
	for i in all.size():
		var f: Node3D = all[i]
		var side := dir.cross(Vector3.UP) * (0.34 if i % 2 == 0 else -0.34)
		var at: Vector3 = _feet + gone + dir * (i * 1.05 + lean * 0.12) + side
		f.position = Vector3(at.x, Game.me.place.floor_at(at), at.z)
		f.rotation = Vector3(-0.38 * lean, atan2(-dir.x, -dir.z), 0)


func _draw() -> void:
	var mid := size.x / 2
	var now := heaving()
	var grow := 1.0 + (0.16 * sin(fmod(t, ROUND) / PULLING * PI) if now else 0.0)
	draw_set_transform(Vector2(mid, 170), 0.0, Vector2(grow, grow))
	draw_string_outline(Kit.neon, Vector2(-230, 0), "HEAVE" if now else "and breathe", HORIZONTAL_ALIGNMENT_CENTER, 460, 76 if now else 48, 14, Color(0.06, 0.03, 0.12, 0.9))
	draw_string(Kit.neon, Vector2(-230, 0), "HEAVE" if now else "and breathe", HORIZONTAL_ALIGNMENT_CENTER, 460, 76 if now else 48, UI.PINK if now else UI.DIM)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	bar(Vector2(mid - 160, 196), 320, k, UI.AMBER)
	var tip := "Hold %s when they heave. Let go when they breathe." % Controls.key("use")
	draw_rect(Rect2(mid - 300, size.y - 92, 600, 40), Color(0.06, 0.03, 0.12, 0.8))
	middle(Vector2(mid, size.y - 64), tip, 24, UI.TEXT)
