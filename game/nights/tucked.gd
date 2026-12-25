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
	if ended or not (e is InputEventKey or e is InputEventJoypadButton or e is InputEventMouseButton) or not e.is_pressed() or e.is_echo() or e.is_action_pressed("g_pause") or e.is_action_pressed("g_back"): return
	get_viewport().set_input_as_handled()
	still = 0.0
	said = NO[tries % NO.size()]
	tries += 1
	_gone = 1.6
	miss = 1.0
	Sound.play("rustle", -14.0, 0.7)


func head() -> String: return "Don't make the bed"
func hint() -> String: return "Don't press anything."


## You, in it. The blanket comes up as far as your chin.
func over_it(c: Vector2) -> void:
	var l := Cast.look("You")
	var at := c + Vector2(0, -112 + sin(t * 0.9) * 2.0)
	var skin := Color(l.get("skin", "ecc0a4"))
	var hair := Color(l.get("hair", "5a4030"))
	draw_circle(at + Vector2(0, -8), 60, hair)
	draw_circle(at, 50, skin)
	draw_set_transform_matrix(Transform2D(0.0, Vector2(_fits, _fits), 0.0, size / 2 * (1.0 - _fits) + at * _fits))
	draw_colored_polygon(PackedVector2Array([Vector2(-50, -12), Vector2(-40, -44), Vector2(0, -58), Vector2(40, -44), Vector2(50, -12), Vector2(18, -30), Vector2(-20, -28)]), hair)
	fit(Vector2(1280, 790))
	var open := clampf(1.0 - neat * 1.25, 0.0, 1.0) # they shut by themselves
	for x: float in [-19.0, 19.0]:
		if open > 0.12:
			draw_circle(at + Vector2(x, 4), 4.0 + 4.0 * open, Color("2a1c22"))
			draw_rect(Rect2(at + Vector2(x - 9, -6), Vector2(18, 16 * (1.0 - open))), skin)
		else: draw_arc(at + Vector2(x, 2), 8, 0.12 * PI, 0.88 * PI, 10, Color("2a1c22"), 3)
	draw_arc(at + Vector2(0, 20), 9, 0.15 * PI, 0.85 * PI, 10, Color("8a3a3a"), 3)


func under_it(c: Vector2) -> void:
	if said != "": middle(Vector2(c.x, c.y - 231), said, 27, UI.AMBER if _gone <= 0.0 else UI.TEAL)
