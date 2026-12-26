class_name Acre
extends Small.Bed
## The corner of the valley that's come untucked. It's the same as making a bed. It's only that the bed's out there.
## o: flap (the acre, which comes up as you go)

var _from := -58.0


func begin() -> void:
	super()
	_from = (o.flap as Node3D).rotation_degrees.z


func pings() -> bool: return false


func step(dt: float) -> void:
	super(dt)
	(o.flap as Node3D).rotation_degrees.z = lerpf(_from, 0.0, neat) + sin(t * 7.0) * 3.0 * (1.0 - neat) + pull * 2.5
	Game.me.stage.shake = maxf(Game.me.stage.shake, pull * 0.12)


func _draw() -> void:
	var c := Vector2(size.x * 0.58, size.y * 0.5) # which is where the acre is
	if n < todo.size():
		var way: Vector2 = Small.WAYS[todo[n]][1]
		var at := c + way * Vector2(250, 150) * (1.0 + sin(wait_ * 6.0) * 0.03) + Vector2(sin(miss * 40.0) * 12.0 * miss, 0)
		draw_circle(at, 50, Color(0.06, 0.03, 0.09, 0.9))
		draw_arc(at, 50, 0, TAU, 40, UI.TEAL if miss <= 0.0 else UI.PINK, 4)
		Small.arrow(self, at, way, 27, UI.TEAL if miss <= 0.0 else UI.PINK)
	draw_rect(Rect2(size.x / 2 - 222, size.y - 136, 444, 84), Color(0.06, 0.03, 0.12, 0.8))
	for i in todo.size(): draw_circle(Vector2(size.x / 2 + (i - (todo.size() - 1) / 2.0) * 30, size.y - 108), 8, UI.TEAL if i < n else Color(1, 1, 1, 0.2))
	middle(Vector2(size.x / 2, size.y - 68), hint(), 21, UI.TEXT)
