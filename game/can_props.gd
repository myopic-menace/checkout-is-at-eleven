class_name CanProps
extends Dreamy4
## What the tips in the coffee cans go to buy: see cans.gd.

const TIN := Color("c8ccd4")
const WOODEN := Color("8a6242")


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("c_"): return false
	match kind:
		"c_can": # on a post, where nobody has to bend down
			m.size = v(0.6, 1.4, 0.6)
			m.bar(v(0, 0, 0), v(0, 0.85, 0), 0.07, WOODEN, 1).box(v(0, 0.87, 0), v(0.6, 0.06, 0.6), WOODEN, 1)
			m.cyl(v(0, 0.9, 0), 0.23, 0.23, 0.5, Color("c83a3a"), 0, 0.1, 16).cyl(v(0, 0.98, 0), 0.235, 0.235, 0.28, Color("f4e8cc"), 0, 0.1, 16)
			m.cyl(v(0, 1.4, 0), 0.25, 0.25, 0.04, TIN, 0, 0.2, 16).box(v(0, 1.445, 0), v(0.2, 0.012, 0.045), INKY)
			m.say(v(0, 1.12, 0.245), v(0, 0, 0), "TIPS", 0.17, Color("8a2a2a"), "hand")
			m.at(v(0.03, 1.47, 0), v(70, 0, 0)).cyl(v(0, 0, 0), 0.075, 0.075, 0.015, GOLD, 0, 0.5, 14).at()
		"c_urn": # a tap, a light, and a shelf for cups
			m.size = v(1.5, 2.1, 0.7)
			for x: float in [-0.66, 0.66]: m.box(v(x, 1.0, 0), v(0.08, 2.0, 0.5), WOODEN, 1)
			m.box(v(0, 0.78, 0), v(1.4, 0.07, 0.6), WOODEN, 1).box(v(0, 2.02, 0.05), v(1.66, 0.08, 0.85), Color("c83a3a"), 3)
			m.cyl(v(-0.22, 0.82, 0), 0.24, 0.27, 0.6, TIN, 0, 0.15, 16).ball(v(-0.22, 1.44, 0), v(0.25, 0.12, 0.25), TIN.lightened(0.1), 0, 0.2).ball(v(-0.22, 1.58, 0), v(0.05, 0.05, 0.05), INKY)
			m.bar(v(-0.22, 0.96, 0.22), v(-0.22, 0.96, 0.38), 0.03, GOLD, 0, 0.3).bar(v(-0.22, 0.96, 0.36), v(-0.22, 0.88, 0.36), 0.025, GOLD, 0, 0.3)
			for i in 4: m.cyl(v(0.18 + (i % 2) * 0.24, 0.82, -0.06 + (i / 2) * 0.22), 0.07, 0.085, 0.15, hue(i * 0.22, 0.45), 0, 0.1, 10)
			m.ball(v(0.1, 1.86, 0.1), v(0.09, 0.11, 0.09), Color("ffe0a0"), 0, 2.0).light(v(0.1, 1.6, 0.6), Color("ffc880"), 1.8, 6.0)
			for i in 3: m.ball(v(-0.2 + i * 0.07, 1.72 + i * 0.1, 0), v(0.08 + i * 0.02, 0.06, 0.07), WHITE, 0, 0.5, 5, 8)
		"c_press": # a wheel as big as a hat
			m.size = v(0.9, 1.7, 0.7)
			m.box(v(0, 0.45, 0), v(0.8, 0.9, 0.6), Color("2a6a7a"), 1).box(v(0, 0.93, 0), v(0.9, 0.07, 0.7), Color("e8c060"))
			for x: float in [-0.3, 0.3]: m.box(v(x, 1.25, 0), v(0.08, 0.6, 0.3), Color("4a5a64"))
			for y: float in [1.12, 1.36]: m.at(v(0, y, 0), v(0, 0, 90)).cyl(v(0, -0.27, 0), 0.115, 0.115, 0.54, TIN, 0, 0.2, 14).at()
			ring(m, v(0.5, 1.24, 0), 0.3, 0.035, Color("c83a3a"), 0.1, 18)
			m.box(v(0, 1.6, 0), v(0.86, 0.2, 0.34), Color("c83a3a")).say(v(0, 1.6, 0.18), v(0, 0, 0), "ONE CENT", 0.16, Color("ffe6a0"), "title")
			for i in 3: m.at(v(-0.2 + i * 0.2, 0.55, 0.31), v(90, 0, 0)).cyl(v(0, 0, 0), 0.075, 0.075, 0.015, Color("c8783a"), 0, 0.4, 12, ).at()
		"c_teeth":
			m.size = v(0.4, 0.3, 0.4)
			FavorProps.teeth(m, v(0, 0, 0), 1.0, Color("ff9ab0"))
		"c_table":
			m.size = v(0.9, 2.1, 0.9)
			m.bar(v(0, 0, 0), v(0, 1.2, 0), 0.06, WOODEN, 1)
			for i in 3: m.bar(v(cos(i * TAU / 3) * 0.32, 0, sin(i * TAU / 3) * 0.32), v(0, 0.35, 0), 0.035, WOODEN, 1)
			m.box(v(0, 1.22, 0), v(0.95, 0.06, 0.95), WOODEN.lightened(0.15), 1)
			for i in 9: m.ball(v(sin(i * 2.4) * 0.036 * (i + 3), 1.265, cos(i * 2.4) * 0.036 * (i + 3)), v(0.025, 0.018, 0.025), Color("f0d8a0"))
			for x: float in [-0.42, 0.42]: m.bar(v(x, 1.24, -0.4), v(x, 2.0, -0.4), 0.03, WOODEN, 1)
			m.at(v(0, 2.04, -0.3), v(24, 0, 0)).box(v(0, 0, 0), v(1.12, 0.05, 0.62), Color("2a7a72"), 3).at()
		"c_light": # it's shaped like a moon, and it's got a plug the size of a dog
			var on: bool = o.get("on", false)
			var c := Color("ffe9b0") if on else Color("d8d0c0")
			m.size = v(1.8, 3.4, 1.2)
			m.cyl(v(0, 0, 0), 0.8, 0.62, 0.34, Color("4a7a90"), 0, 0.05, 18).cyl(v(0, 0.34, 0), 0.3, 0.2, 0.3, Color("4a7a90"), 0, 0.05, 14)
			var rim := func(a: float, inner: bool) -> Vector3: # a crescent, thick in the middle: one round edge, and another that's been moved over
				return v(-cos(a) * 1.2 + 0.4, 1.98 + sin(a) * 1.2, 0) if not inner else v(-cos(a) * 0.72 + 0.4 + 0.06, 1.98 + sin(a) * 1.2, 0)
			for i in 24:
				var a0 := deg_to_rad(-90.0 + i * 7.5)
				var a1 := deg_to_rad(-82.5 + i * 7.5)
				var deep := func(a: float) -> Vector3: return v(0, 0, 0.05 + 0.2 * cos(a))
				var o0: Vector3 = rim.call(a0, false)
				var o1: Vector3 = rim.call(a1, false)
				var i0: Vector3 = rim.call(a0, true)
				var i1: Vector3 = rim.call(a1, true)
				var d0: Vector3 = deep.call(a0)
				var d1: Vector3 = deep.call(a1)
				var glow := 1.5 if on else 0.05
				m.quad(o0 + d0, i0 + d0, i1 + d1, o1 + d1, c, 0, glow).quad(i0 - d0, o0 - d0, o1 - d1, i1 - d1, c, 0, glow)
				m.quad(i0 + d0, i0 - d0, i1 - d1, i1 + d1, c.darkened(0.08), 0, glow).quad(o0 - d0, o0 + d0, o1 + d1, o1 - d1, c.darkened(0.12), 0, glow)
			for i in 4: m.bar(v(-0.62 + i * 0.09, 2.08 - sin(i * PI / 4) * 0.08, 0.27), v(-0.53 + i * 0.09, 2.08 - sin((i + 1) * PI / 4) * 0.08, 0.27), 0.028, INKY) # shut
			for i in 3: m.bar(v(-0.5 + i * 0.08, 1.6 - sin(i * PI / 3) * 0.04, 0.27), v(-0.42 + i * 0.08, 1.6 - sin((i + 1) * PI / 3) * 0.04, 0.27), 0.022, INKY)
			m.bar(v(0, 0.6, 0), v(0.1, 0.84, 0), 0.11, Color("4a7a90"), 0, 0.05).box(v(0.62, 0.5, 0.42), v(0.2, 0.42, 0.14), WHITE, 0, 0.1).box(v(0.62, 0.58 if on else 0.44, 0.5), v(0.1, 0.18, 0.08), Color("c83a3a"), 0, 0.2)
			var was := v(-0.6, 0.06, -0.3)
			for i in 6:
				var to := v(-0.9 - i * 0.22, 0.05, -0.3 + sin(i * 1.4) * 0.28)
				m.bar(was, to, 0.05, INKY)
				was = to
			m.soft(was + v(-0.22, 0.14, 0), v(0.44, 0.3, 0.34), 0.08, INKY)
			if on: m.light(v(0.2, 2.0, 1.3), Color("ffdc98"), 3.4, 15.0)
	return true
