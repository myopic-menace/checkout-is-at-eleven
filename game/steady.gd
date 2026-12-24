class_name Steady
extends Node
## A stick, a d-pad and the arrow keys, made fit for lists. A real stick says where it is dozens of times a second, and every
## one of them used to count as another press, so a list spun round and a crooked push went two ways at once. Now a push is one
## press, in whichever direction it's mostly in, and holding it runs on down a list. Small games get the one press and no more.
## It has to be last in the tree, so that it's asked first. Walking and steering read the stick themselves, and never come here.

const WAYS := ["g_left", "g_right", "g_up", "g_down"]
const WAIT := 0.42 # before it runs on
const EVERY := 0.1

static var again := false # this press is only a button that's still down

var g: Game
var _axes := {}
var _stick := "" # which way it's being pushed
var _keys: Array[String] = [] # and which are down on the d-pad or a keyboard, latest last
var _pulled := {} # triggers with something else on them: {action: true}
var _held := 0.0
var _way := ""
var _on: Node = null # the page it was pressed on. The next one wants a press of its own
var _todo: Array = [] # [action, down]


func _init(game: Game) -> void:
	g = game
	process_mode = PROCESS_MODE_ALWAYS


## From one place in a list to another. A press goes round the end of it, and holding on stops there.
static func along(at: int, by: int, many: int) -> int:
	return clampi(at + by, 0, many - 1) if again else posmod(at + by, many)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadMotion:
		var top := _top()
		if top is ButtonsPage and top.asking: return # it's listening for a trigger
		get_viewport().set_input_as_handled()
		_axes[e.axis] = e.axis_value
		if e.axis >= JOY_AXIS_TRIGGER_LEFT: _trigger(e.axis, e.axis_value)
		else: _push()
	elif (e is InputEventJoypadButton or e is InputEventKey) and not e.is_echo():
		for a: String in WAYS:
			if not e.is_action(a): continue
			_keys.erase(a)
			if e.is_pressed(): _keys.append(a)


func _push() -> void:
	var swap := 2 if Controls.picked.get("stick", 0) else 0
	var v := Vector2(_axes.get(JOY_AXIS_LEFT_X ^ swap, 0.0), _axes.get(JOY_AXIS_LEFT_Y ^ swap, 0.0))
	var side := absf(v.x)
	var tall := absf(v.y)
	var to := _stick
	if maxf(side, tall) < (0.5 if _stick == "" else 0.32): to = ""
	elif _stick == "" or (tall > side * 1.6 if _stick in ["g_left", "g_right"] else side > tall * 1.6): to = _named(v, side > tall) # it's got to mean it
	elif _named(v, _stick in ["g_left", "g_right"]) != _stick: to = _named(v, side > tall) # straight over to the other side
	if to == _stick: return
	_stick = to
	if to != "": _todo.append([to, true])


func _named(v: Vector2, level: bool) -> String:
	return ("g_right" if v.x > 0.0 else "g_left") if level else ("g_down" if v.y > 0.0 else "g_up")


## Anything can be put on a trigger, and that's one press too.
func _trigger(axis: int, k: float) -> void:
	for a: String in Controls.KEYS:
		if Controls.button(a, 1) != Controls.TRIGGER + axis: continue
		if k > 0.5 and not _pulled.has(a):
			_pulled[a] = true
			_todo.append(["g_" + a, true])
		elif k < 0.3 and _pulled.has(a):
			_pulled.erase(a)
			_todo.append(["g_" + a, false])


func _top() -> Node:
	var n := g.ui.over.get_child_count() if g.ui else 0
	return g.ui.over.get_child(n - 1) if n > 0 else null


## Whether holding on should run on: lists do, and small games don't.
func _runs(top: Node) -> bool:
	if top == null: return g.ui.talk.visible and g.ui._asking
	return top is Mini and not top is Slots.Naming and (top.page_only or top is Mini.Menu or top is Slots or top is ButtonsPage or top is Works.List or top is OneDay.Calendar)


func _process(dt: float) -> void:
	while not _todo.is_empty():
		var q: Array = _todo.pop_front()
		_send(q[0], q[1])
	var way: String = _stick if _stick != "" else _keys[-1] if not _keys.is_empty() else ""
	if way != _way:
		_way = way
		_held = 0.0
		_on = _top()
	if way == "" or g.ui == null: return
	_held += dt
	if _held < WAIT or not is_same(_on, _top()) or not _runs(_on): return
	_held -= EVERY
	again = true
	_send(way, true)
	again = false


func _send(a: String, down: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = down
	get_viewport().push_input(e)


func _notification(what: int) -> void:
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT: return
	_keys.clear() # nobody'll say when they let go
	_stick = ""
	_axes.clear()
