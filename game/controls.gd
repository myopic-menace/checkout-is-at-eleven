class_name Controls
## Every button, for keyboard and for a controller, and what to call it on screen.

static var pad := false
const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"use": [KEY_E, KEY_SPACE, KEY_ENTER], "back": [KEY_ESCAPE, KEY_BACKSPACE, 1000000000 + MOUSE_BUTTON_RIGHT], "run": [KEY_SHIFT], "tool": [KEY_F],
	"next": [KEY_R, KEY_PERIOD], "prev": [KEY_Q, KEY_COMMA], "bag": [KEY_I, KEY_TAB], "pause": [KEY_ESCAPE, KEY_P], "map": [KEY_M], "near": [KEY_EQUAL], "farther": [KEY_MINUS]}
const PAD := {
	"use": [JOY_BUTTON_A], "back": [JOY_BUTTON_B], "tool": [JOY_BUTTON_X], "bag": [JOY_BUTTON_Y], "next": [JOY_BUTTON_RIGHT_SHOULDER], "prev": [JOY_BUTTON_LEFT_SHOULDER],
	"pause": [JOY_BUTTON_START], "map": [JOY_BUTTON_BACK], "left": [JOY_BUTTON_DPAD_LEFT], "right": [JOY_BUTTON_DPAD_RIGHT], "up": [JOY_BUTTON_DPAD_UP], "down": [JOY_BUTTON_DPAD_DOWN]}
const AXES := {"left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0],
	"run": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "near": [JOY_AXIS_RIGHT_Y, -1.0], "farther": [JOY_AXIS_RIGHT_Y, 1.0]}
## These always work, whatever else gets picked, so there's no locking yourself out. Nothing else can have them.
const ALWAYS := {"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN, "use": KEY_ENTER, "back": KEY_ESCAPE, "pause": KEY_ESCAPE}
const PAGES := ["back"] # only in menus and pages, so it may share a button with something you do on your feet
const BOTH := ["use", "left", "right", "up", "down"]
const MOUSE := 1000000000 # a button is one number: a key, or this and a mouse button. On a controller: a button, or TRIGGER and an axis
const TRIGGER := 100

const XBOX := {JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", 104: "LT", 105: "RT", JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "View",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_PADDLE1: "R4", JOY_BUTTON_PADDLE2: "L4", JOY_BUTTON_PADDLE3: "R5", JOY_BUTTON_PADDLE4: "L5", JOY_BUTTON_MISC1: "Share", JOY_BUTTON_TOUCHPAD: "Touchpad"}
const SONY := {JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle", JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1", 104: "L2", 105: "R2", JOY_BUTTON_START: "Options", JOY_BUTTON_BACK: "Create"}
const NINTENDO := {JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X", JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R", 104: "ZL", 105: "ZR", JOY_BUTTON_START: "+", JOY_BUTTON_BACK: "-"}

static var picked := {} # what's been changed: {"tool": [key or -1, controller button or -1]}, and "stick": 1 if you walk with the right one
static var _whose := -1 # which controller was last touched
static var _style := "" # whose controller it is, for the names of the buttons


static func set_up() -> void:
	picked = Settings.buttons
	for a: String in KEYS:
		var act := "g_" + a
		if InputMap.has_action(act): InputMap.action_erase_events(act)
		else: InputMap.add_action(act, 0.35)
		var keys: Array = [button(a, 0)]
		for k: int in KEYS[a].slice(1): # the spare ones, unless they've been given to something else
			if k not in keys and k not in ALWAYS.values() and not KEYS.keys().any(func(b: String) -> bool: return b != a and _clash(a, b) and button(b, 0) == k): keys.append(k)
		if ALWAYS.has(a) and ALWAYS[a] not in keys: keys.append(ALWAYS[a])
		for k: int in keys:
			var e: InputEvent
			if k > MOUSE:
				e = InputEventMouseButton.new()
				e.button_index = k - MOUSE
			else:
				e = InputEventKey.new()
				e.physical_keycode = k
			InputMap.action_add_event(act, e)
		var pads: Array = [button(a, 1)] if PAD.has(a) or AXES.has(a) and AXES[a][0] == JOY_AXIS_TRIGGER_RIGHT else []
		for b: int in pads:
			if b < 0: continue
			if b >= TRIGGER: _axis(act, b - TRIGGER, 1.0)
			else:
				var e := InputEventJoypadButton.new()
				e.button_index = b
				e.device = -1
				InputMap.action_add_event(act, e)
		if AXES.has(a) and AXES[a][0] < JOY_AXIS_TRIGGER_LEFT: # the sticks, which can change places
			_axis(act, AXES[a][0] ^ 2 if picked.get("stick", 0) else AXES[a][0], AXES[a][1])


static func _axis(act: String, axis: int, way: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = way
	e.device = -1
	InputMap.action_add_event(act, e)


## Which button something's on. `hand` is 0 for the keyboard and mouse, 1 for a controller.
static func button(a: String, hand: int) -> int:
	var mine: int = int(picked[a][hand]) if picked.has(a) and picked[a] is Array else -1
	if mine >= 0: return mine
	if hand == 0: return KEYS[a][0]
	if PAD.has(a): return PAD[a][0]
	return TRIGGER + AXES[a][0] if AXES.has(a) and AXES[a][0] >= JOY_AXIS_TRIGGER_LEFT else -1


## Can't they be on the same button?
static func _clash(a: String, b: String) -> bool:
	if a in ["pause", "back"] and b in ["pause", "back"]: return true # there are games that B gets you out of
	return a in BOTH or b in BOTH or (a in PAGES) == (b in PAGES)


## Puts something on another button. Whatever was there gets the old one. Says what had to move, if anything did.
static func put(a: String, hand: int, to: int) -> String:
	var was := button(a, hand)
	var moved := ""
	for b: String in KEYS:
		if b != a and _clash(a, b) and button(b, hand) == to:
			_give(b, hand, was)
			moved = b
	_give(a, hand, to)
	keep()
	return moved


static func _give(a: String, hand: int, to: int) -> void:
	var l: Array = picked[a].duplicate() if picked.has(a) else [-1, -1]
	l[hand] = to
	picked[a] = l


static func reset() -> void:
	picked.clear()
	keep()


static func keep() -> void:
	Settings.buttons = picked
	Settings.save()
	set_up()


## The button in an event, or -1 if it can't be picked.
static func button_in(e: InputEvent, hand: int) -> int:
	if hand == 0:
		if e is InputEventKey and e.pressed and not e.echo: return e.physical_keycode if e.physical_keycode else e.keycode
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2]: return MOUSE + e.button_index
	elif e is InputEventJoypadButton and e.pressed: return e.button_index
	elif e is InputEventJoypadMotion and e.axis >= JOY_AXIS_TRIGGER_LEFT and e.axis_value > 0.6: return TRIGGER + e.axis
	return -1


static func taken(to: int, hand: int) -> bool:
	return to in ALWAYS.values() if hand == 0 else to in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_GUIDE]


static func note(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		if not pad or _style == "" or e.device != _whose: _style = _maker(Input.get_joy_name(e.device))
		_whose = e.device
		pad = true
	elif e is InputEventKey or e is InputEventMouseButton:
		pad = false


## Changes whenever what a button's called might have.
static func now() -> int: return hash([pad, _style, picked])


static func _maker(name_: String) -> String:
	var n := name_.to_lower()
	if "ps3" in n or "ps4" in n or "ps5" in n or "dualshock" in n or "dualsense" in n or "sony" in n or "playstation" in n: return "sony"
	return "nintendo" if "nintendo" in n or "switch" in n or "joy-con" in n else "xbox"


## Words with buttons in them, like {use}, for whatever's being held now.
static func words(s: String) -> String:
	if "{" in s:
		for a: String in ["move", "zoom"] + KEYS.keys(): s = s.replace("{%s}" % a, key(a))
	return s


static func key(a: String) -> String:
	return called(a, 1 if pad else 0)


## What's written on the button that does something.
static func called(a: String, hand: int) -> String:
	if a in ["move", "zoom"] or hand == 1 and button(a, 1) < 0 and AXES.has(a):
		if hand == 1:
			var side := "Right stick" if (a == "move") == bool(picked.get("stick", 0)) else "Left stick"
			return side + {"near": " up", "farther": " down"}.get(a, "")
		if a == "zoom": return "%s and %s" % [called("near", 0), called("farther", 0)]
		var l: Array = ["up", "left", "down", "right"].map(func(k: String) -> String: return called(k, 0))
		return ("" if l.all(func(k: String) -> bool: return k.length() == 1) else " ").join(l)
	return name_of(button(a, hand), hand)


static func name_of(b: int, hand: int) -> String:
	if hand == 0:
		if b > MOUSE: return {MOUSE_BUTTON_RIGHT: "Right click", MOUSE_BUTTON_MIDDLE: "Wheel click", MOUSE_BUTTON_XBUTTON1: "Mouse 4", MOUSE_BUTTON_XBUTTON2: "Mouse 5"}.get(b - MOUSE, "Mouse")
		if b in [KEY_ESCAPE, KEY_PERIOD, KEY_COMMA, KEY_EQUAL, KEY_MINUS, KEY_CTRL, KEY_SLASH, KEY_SEMICOLON, KEY_APOSTROPHE, KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_BACKSLASH, KEY_QUOTELEFT]:
			return {KEY_ESCAPE: "Esc", KEY_PERIOD: ".", KEY_COMMA: ",", KEY_EQUAL: "+", KEY_MINUS: "-", KEY_CTRL: "Ctrl", KEY_SLASH: "/", KEY_SEMICOLON: ";", KEY_APOSTROPHE: "'", KEY_BRACKETLEFT: "[", KEY_BRACKETRIGHT: "]", KEY_BACKSLASH: "\\", KEY_QUOTELEFT: "`"}[b]
		var k := DisplayServer.keyboard_get_keycode_from_physical(b) if DisplayServer.get_name() != "headless" else b # as it's printed on the keyboard
		return OS.get_keycode_string(k if k else b)
	var own: Dictionary = {"sony": SONY, "nintendo": NINTENDO}.get(_style, {})
	return own.get(b, XBOX.get(b, "Button %d" % b))


static func stick() -> Vector2:
	return Input.get_vector("g_left", "g_right", "g_up", "g_down", 0.25) if not Adrift.ignored() else Adrift.keys()
