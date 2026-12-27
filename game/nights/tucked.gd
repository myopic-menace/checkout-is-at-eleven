class_name Tucked
extends Small.Bed
## The same bed, and the same arrows, and this time they're somebody else's. It's won by not pressing anything.

var still := 0.0 # how long it's been since you tried to help
var tries := 0
var said := ""
var _gone := 0.0 # till what's been said has been said long enough

## What there is to get up for, and who's got it.
const CALLS := ["The phone's ringing. (Nell's got it.)", "Somebody's dropped a towel. (Doris has got it.)", "Room 6 wants a pillow. (Pim's got it.)", "There's a drip. (Walt's got it.)", "The toast's on fire. (Bev's got it. It's how he likes it.)", "Did you lock the... (Otis has got it.)", "There's nothing. (Everybody's got it.)"]
const NO := ["Hands in, love.", "We've got it.", "That one's Walt's corner.", "Lie down, dear.", "Not a finger."]


func begin() -> void:
	super()
	said = CALLS[0]


func auto() -> void: pass
func teach() -> Array: return [] # it isn't telling
func pings() -> bool: return false


func step(dt: float) -> void:
	super(dt)
	if n >= todo.size(): return
	_gone -= dt
	still += dt * (1.0 if not robot else 30.0)
	if _gone <= 0.0: said = CALLS[n]
	if still > 2.1:
		still = 0.0
		_go(todo[n])
		if n < todo.size(): said = CALLS[n]


func _input(e: InputEvent) -> void:
	# a push of the stick gets here as an action, from Nudge
	if ended or not (e is InputEventKey or e is InputEventJoypadButton or e is InputEventMouseButton or e is InputEventAction) or not e.is_pressed() or e.is_echo() or e.is_action_pressed("g_pause") or e.is_action_pressed("g_back"): return
	get_viewport().set_input_as_handled()
	still = 0.0
	said = NO[tries % NO.size()]
	tries += 1
	_gone = 1.6
	miss = 1.0
	Sound.play("rustle", -14.0, 0.7)


func head() -> String: return "Don't make the bed"
func hint() -> String: return "Don't press anything."


func under_it(c: Vector2) -> void:
	if said != "": stand_out(Vector2(c.x, c.y - 256), said, 27, UI.AMBER if _gone <= 0.0 else UI.TEAL)
