class_name Cord
extends Node3D
## Four hundred feet of telephone cord, paid out behind you as you go, and the telephone at your end of it.

const EVERY := 1.1
const MOST := 220
var g: Game
var from: Vector3
var bits: Array[Node3D] = []
var phone: Node3D


static func pay_out(g_: Game, place: Node3D, start: Vector3) -> Cord:
	var c := Cord.new()
	c.g = g_
	c.from = start * Vector3(1, 0, 1)
	c.phone = Kit.prop("hw_handset")
	place.add_child(c)
	c.add_child(c.phone)
	return c


func _process(_dt: float) -> void:
	if g.you == null or not is_instance_valid(g.you): return
	phone.visible = g.you.visible
	phone.position = g.you.position + Vector3(0, 0.92, 0) + g.you.basis.z * 0.36
	phone.rotation.y = g.you.rotation.y
	var to := g.you.position * Vector3(1, 0, 1)
	if to.distance_to(from) > 40.0: from = to # you've been put somewhere else, by a door or the map
	while from.distance_to(to) > EVERY and bits.size() < MOST:
		var next := from.move_toward(to, EVERY)
		var b := Kit.prop("hw_cord", {"n": bits.size() % 4})
		add_child(b)
		b.position = from + Vector3(0, g.place.floor_at(from) + 0.03, 0)
		b.rotation.y = atan2(next.x - from.x, next.z - from.z)
		bits.append(b)
		from = next


## Back it all goes, from your end to the other.
func reel() -> void:
	set_process(false)
	phone.visible = false
	while not bits.is_empty():
		for i in maxi(1, bits.size() / 12):
			if not bits.is_empty(): bits.pop_back().queue_free()
		await get_tree().process_frame
	queue_free()
