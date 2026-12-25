class_name UnlikeProps
extends MotelProps
## What's in town for the one day and gone by the next. See unlike.gd.


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("u_"): return false
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0, 0, 0)
	match kind:
		"u_tile": # a paving slab that can hold a tune
			m.soft(v(0, 0.03, 0), v(2.2, 0.1, 2.2), 0.05, c.darkened(0.35), 0, 0.1).soft(v(0, 0.06, 0), v(1.9, 0.1, 1.9), 0.05, c, 0, 0.45)
			m.ball(v(-0.18, 0.11, 0.3), v(0.3, 0.02, 0.22), INKY).box(v(0.07, 0.115, -0.15), v(0.09, 0.02, 0.95), INKY).box(v(0.27, 0.115, -0.55), v(0.45, 0.02, 0.16), INKY)
		"u_fort": # a quilt hung over a doorway, from the top down, with somebody in there and the light on
			m.box(v(0, -1.13, -0.03), v(1.34, 2.3, 0.02), Color("ffe49a"), 0, 1.3)
			for y in 6: for x in 4:
				m.soft(v(-0.435 + x * 0.29, -0.2 - y * 0.36, 0.02 + ((x + y) % 2) * 0.02), v(0.3, 0.37, 0.07), 0.03, [Color("c8485a"), Color("e8d4b0"), Color("4a8a94"), Color("d89a4a"), Color("7a6ab0")][(x * 2 + y * 3 + n) % 5], 15, 0.2)
			m.bar(v(-0.72, -0.01, 0.04), v(0.72, -0.01, 0.04), 0.035, Color("8a5a38"), 1)
			m.light(v(0, -1.0, 0.6), Color("ffe0a0"), 1.2, 3.5)
		"u_beam":
			m.ball(v(0, 0, 0), v(0.21, 0.21, 0.012), Color("fff2c0"), 0, 1.5, 6, 18)
		"u_marker":
			for i in 4: m.at(v(0, 1.0 + i * 0.16, 0)).cyl(v(0, 0, 0), 0.05 + i * 0.09, 0.14 + i * 0.09, 0.16, Color("ffe08a"), 0, 1.4, 14)
			m.at().light(v(0, 1.2, 0), Color("ffe08a"), 1.4, 4.0)
		"u_snowball":
			m.ball(v(0, 0.5, 0), v(0.5, 0.5, 0.5), Color("f6faff"), 15, 0.14, 9, 14)
			for i in 9: m.ball(v(0, 0.5, 0) + v(sin(i * 2.4) * cos(i * 0.9), sin(i * 0.9), cos(i * 2.4) * cos(i * 0.9)) * 0.42, v(0.16, 0.14, 0.16), Color("e2ecf8"), 15, 0.1, 5, 7)
			for i in 3: m.bar(v(sin(i * 2.1) * 0.4, 0.5 + cos(i * 2.6) * 0.3, cos(i * 2.1) * 0.36), v(sin(i * 2.1) * 0.62, 0.5 + cos(i * 2.6) * 0.42, cos(i * 2.1) * 0.52), 0.025, Color("6a5040")) # it's picked up a few twigs
		"u_domino":
			m.soft(v(0, 0.75, 0), v(0.9, 1.5, 0.24), 0.07, Color("fbf4e4"), 0, 0.12)
			m.box(v(0, 0.75, 0.125), v(0.7, 0.05, 0.02), INKY).box(v(0, 0.75, -0.125), v(0.7, 0.05, 0.02), INKY)
			for half in 2:
				var k := (n / (1 + half * 6)) % 7
				for q: Vector2 in [[], [Vector2.ZERO], [Vector2(-1, -1), Vector2(1, 1)], [Vector2(-1, -1), Vector2.ZERO, Vector2(1, 1)], [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)], [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2.ZERO],
						[Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0)]][k]:
					for z: float in [-0.125, 0.125]: m.ball(v(q.x * 0.22, 0.4 + half * 0.7 + q.y * 0.19, z), v(0.075, 0.075, 0.025), c, 0, 0.2, 5, 8)
		"u_bubble":
			m.ball(v(0, 0, 0), v(0.55, 0.55, 0.55), c.lightened(0.35), 0, 0.5, 9, 16)
			m.ball(v(-0.2, 0.26, 0.38), v(0.16, 0.11, 0.08), Color.WHITE, 0, 1.6, 5, 8).ball(v(0.24, -0.2, 0.42), v(0.07, 0.07, 0.05), Color.WHITE, 0, 1.2, 5, 7)
			m.light(v(0, 0.2, 0.4), c, 0.9, 3.0)
		"u_moon": # as round as it gets, and tired
			m.size = v(2.2, 2.4, 2.2)
			m.ball(v(0, 1.3, 0), v(1.3, 1.3, 1.3), Color("efe6c4"), 15, 0.42, 14, 22)
			for q: Array in [[-0.75, 1.95, 0.72, 0.26], [0.85, 0.85, 0.55, 0.22], [0.35, 2.2, 0.8, 0.17], [-0.8, 0.75, 0.7, 0.19]]: m.ball(v(q[0], q[1], q[2]), v(q[3], q[3], q[3] * 0.5), Color("cfc49c"), 15, 0.3, 6, 10)
			eyes(m, v(0, 1.5, 1.2), 0.38, 0.2, false)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.2, 1.68, 1.28), v(x * 0.58, 1.62, 1.2), 0.07, Color("cfc49c"), 15, 0.3).ball(v(x * 0.4, 1.22, 1.24), v(0.17, 0.05, 0.06), Color("b0a488"), 0, 0.2, 5, 8)
			m.bar(v(-0.16, 0.98, 1.24), v(0.16, 1.02, 1.24), 0.045, INKY).light(v(0, 1.6, 2.2), Color("fff0c0"), 0.8, 6.0)
		"u_pancake": # half a foot thick, with the butter still on
			m.cyl(v(0, 0, 0), 2.95, 3.2, 0.16, Color("b87a38"), 15, 0, 48).cyl(v(0, 0.16, 0), 3.2, 3.2, 0.18, Color("f0cc88"), 15, 0, 48).cyl(v(0, 0.34, 0), 3.2, 2.95, 0.16, Color("c98a42"), 15, 0, 48)
			for i in 9: m.ball(v(cos(i * 0.7) * (0.75 + (i % 3) * 0.32), 0.5, sin(i * 0.7) * (0.75 + (i % 2) * 0.4)), v(0.85, 0.03, 0.75), Color("8a3a12"), 0, 0.12, 5, 18)
			for i in 14: m.ball(v(cos(i * 2.4) * (0.7 + i * 0.15), 0.495, sin(i * 2.4) * (0.7 + i * 0.15)), v(0.16, 0.012, 0.13), Color("a86a2e"), 15, 0, 4, 8)
			m.at(v(0.1, 0.6, -0.1), v(0, 24, 0)).soft(v(0, 0, 0), v(0.95, 0.24, 0.95), 0.08, Color("fff0a0"), 0, 0.3).at()
		"u_hurdle":
			for x: float in [-1.0, 1.0]:
				m.box(v(0, 0.45, x), v(0.14, 0.9, 0.14), Color("f4ecdc"), 13).ball(v(0, 0.95, x), v(0.11, 0.11, 0.11), Color("d8483a"))
			for i in 2: m.box(v(0, 0.35 + i * 0.32, 0), v(0.08, 0.14, 2.0), Color("f4ecdc") if i else Color("d8483a"), 13)
	return true
