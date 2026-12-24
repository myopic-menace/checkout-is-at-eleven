class_name Controls
## Every button, for keyboard and for a controller, and what to call it on screen.

static var pad := false
const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"use": [KEY_E, KEY_SPACE, KEY_ENTER], "back": [KEY_ESCAPE, KEY_BACKSPACE], "run": [KEY_SHIFT], "tool": [KEY_F],
	"next": [KEY_PERIOD, KEY_R], "prev": [KEY_COMMA, KEY_Q], "bag": [KEY_I, KEY_TAB], "pause": [KEY_ESCAPE, KEY_P], "map": [KEY_M], "near": [KEY_EQUAL], "farther": [KEY_MINUS]}
const PAD := {
	"use": [JOY_BUTTON_A], "back": [JOY_BUTTON_B], "tool": [JOY_BUTTON_X], "bag": [JOY_BUTTON_Y], "next": [JOY_BUTTON_RIGHT_SHOULDER], "prev": [JOY_BUTTON_LEFT_SHOULDER],
	"pause": [JOY_BUTTON_START], "map": [JOY_BUTTON_BACK], "left": [JOY_BUTTON_DPAD_LEFT], "right": [JOY_BUTTON_DPAD_RIGHT], "up": [JOY_BUTTON_DPAD_UP], "down": [JOY_BUTTON_DPAD_DOWN]}
const AXES := {"left": [JOY_AXIS_LEFT_X, -1.0], "right": [JOY_AXIS_LEFT_X, 1.0], "up": [JOY_AXIS_LEFT_Y, -1.0], "down": [JOY_AXIS_LEFT_Y, 1.0],
	"run": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "near": [JOY_AXIS_RIGHT_Y, -1.0], "farther": [JOY_AXIS_RIGHT_Y, 1.0]}
const NAMES := {"use": ["E", "A"], "back": ["Esc", "B"], "run": ["Shift", "RT"], "tool": ["F", "X"], "next": ["R", "RB"], "prev": ["Q", "LB"], "bag": ["I", "Y"],
	"pause": ["Esc", "Start"], "map": ["M", "View"], "move": ["WASD", "Left stick"], "zoom": ["+ and -", "Right stick"]}


static func set_up() -> void:
	for a: String in KEYS:
		var act := "g_" + a
		if InputMap.has_action(act):
			continue
		InputMap.add_action(act, 0.35)
		for k: Key in KEYS[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(act, e)
		for b: JoyButton in PAD.get(a, []):
			var e := InputEventJoypadButton.new()
			e.button_index = b
			e.device = -1
			InputMap.action_add_event(act, e)
		if AXES.has(a):
			var e := InputEventJoypadMotion.new()
			e.axis = AXES[a][0]
			e.axis_value = AXES[a][1]
			e.device = -1
			InputMap.action_add_event(act, e)


static func note(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > 0.5):
		pad = true
	elif e is InputEventKey or e is InputEventMouseButton:
		pad = false


## Words with buttons in them, like {use}, for whatever he's holding now.
static func words(s: String) -> String:
	if "{" in s:
		for a: String in NAMES: s = s.replace("{%s}" % a, key(a))
	return s


static func key(a: String) -> String:
	return NAMES.get(a, ["?", "?"])[1 if pad else 0]


static func stick() -> Vector2:
	return Input.get_vector("g_left", "g_right", "g_up", "g_down", 0.25)
