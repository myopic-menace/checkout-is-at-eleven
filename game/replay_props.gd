class_name ReplayProps
## Props for what comes round again: seams, doors that have come through, and rings to stand in.

static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		"d_tear": # you can see somebody else's evening through it
			m.size = v(0, 0, 0)
			var l := []
			for i in 9:
				var k := i / 8.0
				var w := sin(k * PI) * (0.42 + 0.12 * sin(i * 2.7 + n)) + 0.02
				l.append([sin(i * 2.1 + n * 1.7) * 0.2 * sin(k * PI), 0.12 + k * 2.6, w])
			for i in 8:
				var a: Array = l[i]
				var b: Array = l[i + 1]
				for q: Array in [[1.0, c, 0.0, 1.5], [0.55, c.lightened(0.6), 0.02, 2.2]]:
					var p0 := v(a[0] - a[2] * q[0], a[1], q[2]); var p1 := v(a[0] + a[2] * q[0], a[1], q[2]); var p2 := v(b[0] + b[2] * q[0], b[1], q[2]); var p3 := v(b[0] - b[2] * q[0], b[1], q[2])
					m.quad(p0, p1, p2, p3, q[1], 0, q[3])
					var back := v(0, 0, -2.0 * q[2] - 0.01)
					m.quad(p1 + back, p0 + back, p3 + back, p2 + back, q[1], 0, q[3])
				for side: float in [-1.0, 1.0]: # the thread that was holding it
					var at := v(a[0] + a[2] * side, a[1], 0.0)
					m.bar(at, at + v(side * 0.2, 0.05 * sin(i * 3.0), 0.05), 0.018, Color("f4ead6"), 0, 0.1, 4)
					m.bar(at, v(b[0] + b[2] * side, b[1], 0.0), 0.035, c.darkened(0.45), 15, 0.1, 5)
			m.light(v(0, 1.4, 0.6), c, 2.4, 5.5)
		"d_homedoor": # it's come without its wall
			m.size = v(1.4, 2.3, 0.4)
			m.box(v(-0.6, 1.1, 0), v(0.16, 2.2, 0.22), Color("f0e4cc"), 1).box(v(0.6, 1.1, 0), v(0.16, 2.2, 0.22), Color("f0e4cc"), 1).box(v(0, 2.24, 0), v(1.36, 0.16, 0.24), Color("f0e4cc"), 1)
			m.box(v(0, 1.1, -0.06), v(1.04, 2.14, 0.03), c, 0, 1.7)
			m.at(v(-0.52, 0, 0.05), v(0, -68, 0)).box(v(0.5, 1.08, 0), v(1.0, 2.1, 0.07), Color("2a7a72"), 1).ball(v(0.88, 1.0, 0.07), v(0.05, 0.05, 0.05), Color("e8c050"), 0, 0.4)
			m.box(v(0.5, 1.66, 0.05), v(0.4, 0.3, 0.03), Color("1c1a2a")).say(v(0.5, 1.66, 0.075), v(0, 0, 0), str(n), 0.27, Color("ffe6a0")).at()
			m.box(v(0, 0.02, 0.55), v(1.0, 0.03, 0.6), Color("a8623a"), 16)
			m.light(v(0, 1.2, 0.8), c, 2.6, 6.0)
		"d_holdring": # two colours, and neither of them winning
			m.size = v(0, 0, 0)
			var b := Color(o.get("b", "ffffff"))
			for i in 32:
				var a := i * TAU / 32
				var e := (i + 0.8) * TAU / 32
				m.bar(v(cos(a) * 2.3, 0.06, sin(a) * 2.3), v(cos(e) * 2.3, 0.06, sin(e) * 2.3), 0.07, c if sin(a + 0.785) > 0.0 else b, 0, 1.5, 5)
			for i in 8: m.box(v(cos(i * TAU / 8) * 1.2, 0.02, sin(i * TAU / 8) * 1.2), v(0.3, 0.02, 0.3), c.lerp(b, float(i % 2)), 11, 0.7)
			m.light(v(0, 1.0, 0), c.lerp(b, 0.5), 1.6, 6.0)
		"n_table", "n_item": # what they ring for in the night, and where it's kept
			var up := 0.0
			var k := 1.0
			if kind == "n_table":
				m.size = v(1.5, 1.2, 0.9)
				m.box(v(0, 0.42, 0), v(1.5, 0.84, 0.9), c.darkened(0.25), 16).box(v(0, 0.86, 0), v(1.6, 0.06, 1.0), Color("f4ead6"), 16)
				for i in 5: m.box(v(-0.64 + i * 0.32, 0.72, 0.46), v(0.16, 0.2, 0.02), Color("f4ead6"), 16)
				m.light(v(0, 1.8, 0.7), c, 2.2, 5.0)
				up = 0.89
				k = 1.6
			var glow := 0.5 if o.get("big", 0) else 0.15
			match n:
				0:
					for i in 3: m.box(v(0, up + (0.06 + i * 0.12) * k, 0), v(0.46, 0.11, 0.32) * k, [c, Color("ffe9e4"), c.lightened(0.3)][i], 16, glow)
				1:
					m.cyl(v(0, up, 0), 0.15 * k, 0.21 * k, 0.28 * k, Color("8a98a8"), 9, glow * 0.5)
					for i in 5: m.box(v(cos(i * 1.26) * 0.1 * k, up + (0.3 + 0.04 * (i % 2)) * k, sin(i * 1.26) * 0.1 * k), v(0.13, 0.13, 0.13) * k, c, 0, glow + 0.4)
				2:
					m.cyl(v(0, up, 0), 0.16 * k, 0.19 * k, 0.32 * k, Color("e8483a"), 0, glow).cyl(v(0, up + 0.3 * k, 0), 0.165 * k, 0.165 * k, 0.03 * k, Color("5a3020"), 0, glow)
					m.bar(v(0.18, up + 0.08, 0) * v(k, 1, 1), v(0.18 * k, up + 0.25 * k, 0), 0.035 * k, Color("e8483a"), 0, glow)
					for i in 2: m.ball(v((-0.05 + i * 0.1) * k, up + 0.35 * k, 0), v(0.06, 0.04, 0.06) * k, Color("fff4e8"), 0, glow + 0.2)
				3:
					m.ball(v(0, up + 0.13 * k, 0), v(0.32, 0.13, 0.22) * k, c, 16, glow)
					for i in 4: m.ball(v((-0.27 if i < 2 else 0.27) * k, up + 0.12 * k, (-0.16 if i % 2 else 0.16) * k), v(0.07, 0.05, 0.07) * k, c.lightened(0.2), 16, glow)
		_: return false
	return true
