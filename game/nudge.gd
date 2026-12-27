class_name Nudge
extends Node
## Makes a stick as good as a set of buttons for menus. A push of it is one step, however much it trembles on the way, and only ever one
## way at a time. Hold it, or an arrow, and lists carry on by themselves. It's last in the tree, so it hears everything first.

const FAR := 0.55 # how far it has to go
const BACK := 0.35 # and how far it has to come back
const WAIT := 0.38 # seconds before it carries on
const EVERY := 0.095

static var again := false # this press is only something that's still being held

static var me: Nudge

var g: Game
var _pulled := {} # triggers with something on them: {action: true}
var _x := 0.0
var _y := 0.0
var _way := ""
var _held := ""
var _for := 0.0


func _init(game: Game) -> void:
	g = game
	me = self
	process_mode = PROCESS_MODE_ALWAYS


## The controller's gone, and nothing on it's being held.
static func let_go() -> void:
	if not is_instance_valid(me): return
	me._x = 0.0
	me._y = 0.0
	me._way = ""
	me._held = ""
	me._pulled = {}


func _input(e: InputEvent) -> void:
	Adrift.heard(e)
	if not e is InputEventJoypadMotion: return
	if e.axis >= JOY_AXIS_TRIGGER_LEFT:
		var top := g.ui.over.get_child(-1) if g.ui.over.get_child_count() > 0 else null
		if top is ButtonsPage and top.asking: return # it's listening for a trigger
		get_viewport().set_input_as_handled()
		_trigger(e)
		return
	var first := JOY_AXIS_RIGHT_X if Controls.picked.get("stick", 0) else JOY_AXIS_LEFT_X
	if e.axis != first and e.axis != first + 1: return
	get_viewport().set_input_as_handled() # what's held still counts: that's looked up, not heard
	if e.axis == first: _x = e.axis_value
	else: _y = e.axis_value
	var most := maxf(absf(_x), absf(_y))
	if most < BACK: _way = ""
	if most < FAR: return
	var to := ("left" if _x < 0.0 else "right") if absf(_x) > absf(_y) * (1.0 if _way in ["left", "right"] else 1.25) else ("up" if _y < 0.0 else "down") if absf(_y) > absf(_x) * (1.0 if _way in ["up", "down"] else 1.25) else _way
	if to == _way: return
	_way = to
	_press.call_deferred(to)


func _press(way: String, on := true) -> void:
	var e := InputEventAction.new()
	e.action = "g_" + way
	e.pressed = on
	get_viewport().push_input(e)


func _process(dt: float) -> void:
	if is_instance_valid(g) and g.playing and not g.robot and not get_tree().paused: Adrift.tick(g, dt)
	var way := _way if not Adrift.ignored() else ""
	if way == "" and not Adrift.ignored():
		for a: String in ["up", "down", "left", "right"]: if Input.is_action_pressed("g_" + a) and absf(_x) < BACK and absf(_y) < BACK: way = a
	if way == "" or not _carries_on(way):
		_held = ""
		return
	if way != _held:
		_held = way
		_for = 0.0
		return
	_for += dt
	if _for < WAIT: return
	_for -= EVERY
	again = true
	_press(way)
	again = false


## From one place in a list to another. A press goes round the end of it, and holding on stops there.
static func along(at: int, by: int, many: int) -> int:
	return clampi(at + by, 0, many - 1) if again else posmod(at + by, many)


## Anything can be put on a trigger, and pulling one is one press too, however slowly it's pulled.
func _trigger(e: InputEventJoypadMotion) -> void:
	for a: String in Controls.KEYS:
		if Controls.button(a, 1) != Controls.TRIGGER + e.axis: continue
		if e.axis_value > 0.5 and not _pulled.has(a):
			_pulled[a] = true
			_press.call_deferred(a)
		elif e.axis_value < 0.3 and _pulled.has(a):
			_pulled.erase(a)
			_press.call_deferred(a, false)


## A list, or a question. Never a game: there, holding it means something else.
func _carries_on(way: String) -> bool:
	if g.ui.over.get_child_count() > 0:
		var p := g.ui.over.get_child(-1) as Mini
		return p != null and p.is_processing_input() and p.carries(way) and not p.ended
	return g.ui._asking and g.ui.talk.visible
