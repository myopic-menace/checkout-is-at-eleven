class_name Nudge
extends Node
## Makes a stick as good as a set of buttons for menus. A push of it is one step, however much it trembles on the way, and only ever one
## way at a time. Hold it, or an arrow, and lists carry on by themselves. It's last in the tree, so it hears everything first.

const FAR := 0.55 # how far it has to go
const BACK := 0.35 # and how far it has to come back
const WAIT := 0.38 # seconds before it carries on
const EVERY := 0.095

var g: Game
var _x := 0.0
var _y := 0.0
var _way := ""
var _held := ""
var _for := 0.0


func _init(game: Game) -> void:
	g = game
	process_mode = PROCESS_MODE_ALWAYS


func _input(e: InputEvent) -> void:
	if not e is InputEventJoypadMotion: return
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


func _press(way: String) -> void:
	var e := InputEventAction.new()
	e.action = "g_" + way
	e.pressed = true
	get_viewport().push_input(e)


func _process(dt: float) -> void:
	var way := _way
	if way == "":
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
	_press(way)


## A list, or a question. Never a game: there, holding it means something else.
func _carries_on(way: String) -> bool:
	if g.ui.over.get_child_count() > 0:
		var p := g.ui.over.get_child(-1) as Mini
		return p != null and p.is_processing_input() and p.carries(way) and not p.ended
	return g.ui._asking and g.ui.talk.visible
