extends Node
const FINE := [["pool", "bed"], ["couch", "d_ball"], ["d_weedrock", "d_paperboat"], ["d_tenement", "boxes"]] # they're meant to be
const ROWS := ["bar"] # they join up
## Looks for solid things standing in one another, in every place there is.
## godot --headless --path game res://tests/apart.tscn


func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	var bad := 0
	var all := ["town", "hall"]
	for d: String in g.story.dreams: all.append("dream_" + d)
	for which: String in all:
		var p: Place = g.story.make(which)
		add_child(p)
		var l := p.stood
		for i in l.size():
			for j in range(i + 1, l.size()):
				if [l[i][0], l[j][0]] in FINE or l[i][0] == l[j][0] and (l[i][1].is_equal_approx(l[j][1]) or l[i][0] in ROWS): continue
				var deep := _in(l[i], l[j])
				if deep > 1.05: # any less is only leaning
					bad += 1
					print("%s: %s at %s is %.1f m into %s at %s" % [which, l[i][0], l[i][1].snappedf(0.1), deep, l[j][0], l[j][1].snappedf(0.1)])
		p.free()
	print("APART PASSED" if bad == 0 else "APART FAILED: %d" % bad)
	get_tree().quit(bad)


## How far one's got into the other, seen from above.
func _in(a: Array, b: Array) -> float:
	if absf(a[1].y - b[1].y) > 1.0: return 0.0
	var least := INF
	var d := Vector2(b[1].x - a[1].x, b[1].z - a[1].z)
	for turn: float in [a[2], a[2] + 90.0, b[2], b[2] + 90.0]:
		var ax := Vector2.from_angle(-deg_to_rad(turn))
		var deep := -absf(d.dot(ax))
		for q: Array in [a, b]:
			var along := Vector2.from_angle(-deg_to_rad(q[2]))
			deep += absf(along.dot(ax)) * q[3].x / 2.0 + absf(along.orthogonal().dot(ax)) * q[3].y / 2.0
		least = minf(least, deep)
	return least
