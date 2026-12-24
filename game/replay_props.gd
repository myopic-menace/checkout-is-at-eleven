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
			m.size = v(0, 0, 0)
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
		_: return false
	return true
