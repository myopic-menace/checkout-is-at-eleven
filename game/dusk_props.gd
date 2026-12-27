class_name DuskProps
extends Dreamy4
## What's out after dark: see dusk.gd. All of it's lit, so that you'd notice from down the street.


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	match kind:
		"k_fire": # three suitcases that know each other from the airport
			m.size = v(2.6, 0.9, 2.6)
			for i in 10: m.ball(v(cos(i * 0.628) * 0.5, 0.08, sin(i * 0.628) * 0.5), v(0.15, 0.12, 0.14), Color("7a766c").darkened((i % 3) * 0.1), 14)
			for i in 4: m.bar(v(cos(i * 1.57) * 0.36, 0.06, sin(i * 1.57) * 0.36), v(-cos(i * 1.57) * 0.05, 0.4, -sin(i * 1.57) * 0.05), 0.06, Color("6a4a30"), 1)
			for i in 5: m.cyl(v(cos(i * 1.3) * 0.11, 0.16, sin(i * 1.3) * 0.11), 0.13, 0.0, 0.55 + 0.14 * (i % 3), Color("ff8a2a") if i % 2 else Color("ffb83a"), 0, 2.4, 7)
			m.light(v(0, 1.4, 0), Color("ff9a4a"), 3.0, 11.0)
			var c := [Color("7a5ab0"), Color("b0503e"), Color("3a7a6a")]
			for i in 3:
				var a: float = [200.0, 262.0, 330.0][i]
				var tall: float = [0.62, 0.86, 0.52][i]
				m.at(v(sin(deg_to_rad(a)) * 1.15, 0, cos(deg_to_rad(a)) * 1.15), v(0, a + 180.0, 0))
				m.soft(v(0, tall / 2 + 0.03, 0), v(0.7, tall, 0.26), 0.07, c[i], 0, 0.05).bar(v(-0.11, tall + 0.07, 0), v(0.11, tall + 0.07, 0), 0.025, INKY).box(v(0, tall / 2 + 0.03, 0), v(0.71, 0.05, 0.27), INKY)
				for k in 3: m.ball(v(-0.2 + k * 0.2, tall * (0.32 + (k % 2) * 0.36) + 0.03, 0.13), v(0.07, 0.06, 0.014), [Color("e8e4d8"), GOLD, Color("5ac0b0")][(i + k) % 3])
				if i < 2: m.bar(v(0.26, tall * 0.6, 0.16), v(0.16, 0.5, 0.72), 0.016, Color("8a6a4a")).ball(v(0.16, 0.51, 0.74), v(0.055, 0.05, 0.055), WHITE, 0, 0.3)
				m.at()
		"k_film": # a sheet, and a very good house
			m.size = v(3.2, 2.4, 3.0)
			for x: float in [-1.5, 1.5]: m.bar(v(x, 0, -1.3), v(x, 2.5, -1.3), 0.05, Color("8a5a3a"), 1)
			m.bar(v(-1.6, 2.42, -1.3), v(1.6, 2.42, -1.3), 0.03, Color("8a5a3a")).box(v(0, 1.42, -1.27), v(2.8, 1.9, 0.03), Color("d8c8a0"), 0, 0.12)
			m.box(v(-0.55, 1.3, -1.25), v(0.7, 1.1, 0.02), Color("8a6a5a"), 0, 0.4).box(v(-0.55, 1.22, -1.24), v(0.5, 0.94, 0.02), Color("5a7a8a"), 0, 0.4).ball(v(-0.38, 1.2, -1.22), v(0.03, 0.03, 0.02), GOLD, 0, 0.6) # there's a door,
			m.bar(v(0.25, 1.85, -1.24), v(0.25, 1.75, -1.24), 0.03, INKY).ball(v(0.25, 1.62, -1.24), v(0.15, 0.17, 0.03), Color("ffd040"), 0, 2.4) # and a porch light, and that's the whole of the plot
			for i in 8: m.box(v(0.25 + cos(i * TAU / 8) * 0.29, 1.62 + sin(i * TAU / 8) * 0.29, -1.245), v(0.05, 0.05, 0.02), Color("ffc030"), 0, 1.4)
			m.light(v(0.2, 1.9, 1.0), Color("fff0c0"), 1.9, 9.0)
			for r in 3:
				for i in 4 + r % 2:
					var p := v((i - (3 + r % 2) / 2.0) * 0.52, 0, -0.35 + r * 0.55)
					m.cyl(p, 0.09, 0.11, 0.16, Color("a83a4a"), 15, 0, 8).ball(p + v(0, 0.26, 0), v(0.05, 0.09, 0.05), Color("d8c8a8"), 15, 0.25)
					for x: float in [-1.0, 1.0]: m.at(p + v(x * 0.09, 0.27, 0.03), v(0, x * 24.0, x * 14.0)).ball(v(0, 0, 0), v(0.09, 0.11, 0.015), [Color("fff0d0"), Color("e8d0b0"), Color("d8e0f0")][(i + r) % 3], 15, 0.3).bar(v(-x * 0.06, 0.1, 0), v(-x * 0.02, 0.2, -0.03), 0.008, INKY).at()
		"k_lamp": # a chair, and a lamp, and somebody's book
			m.size = v(1.7, 1.4, 1.0)
			m.soft(v(-0.3, 0.3, 0), v(0.9, 0.36, 0.8), 0.12, Color("4a7a5a"), 15).soft(v(-0.3, 0.72, -0.32), v(0.9, 0.8, 0.24), 0.11, Color("4a7a5a"), 15)
			for x: float in [-0.75, 0.15]: m.soft(v(x, 0.46, 0.02), v(0.2, 0.46, 0.8), 0.09, Color("568a68"), 15)
			for s: float in [-1.0, 1.0]: m.at(v(-0.3 + s * 0.12, 0.53, 0.08), v(-8, 0, s * 12.0)).box(v(0, 0, 0), v(0.24, 0.03, 0.32), Color("fff8e8"), 0, 0.5).box(v(0, -0.02, 0), v(0.27, 0.02, 0.35), Color("a83a3a")).at()
			m.cyl(v(0.62, 0, -0.1), 0.2, 0.17, 0.05, INKY).bar(v(0.62, 0.05, -0.1), v(0.62, 1.4, -0.1), 0.028, GOLD).cyl(v(0.62, 1.32, -0.1), 0.32, 0.17, 0.34, Color("ffd890"), 15, 1.5, 14).light(v(0.5, 1.3, 0.35), Color("ffd488"), 2.8, 9.0)
		"k_tent": # there's nobody in it. There's only their shadow
			m.size = v(2.0, 1.5, 2.2)
			var c := Color("f0a850")
			m.gable(v(0, 0, 0), v(2.0, 1.5, 2.2), c, 15, c.lightened(0.15), 15)
			m.at(v(0.53, 0.72, 0.5), v(0, 0, 0)).at()
			m.box(v(0, 0.01, 1.35), v(0.7, 0.02, 0.5), Color("6a5a8a"), 15).light(v(0.3, 1.1, 1.6), Color("ffb860"), 2.4, 8.0).light(v(1.2, 1.2, 0.2), Color("ffb860"), 1.6, 5.0)
			m.quad(v(-0.7, 0.03, 1.115), v(0.7, 0.03, 1.115), v(0, 1.08, 1.115), v(0, 1.08, 1.115), Color("ffd890"), 0, 1.3)
			var dark := Color("5a3420") # brushing its teeth
			m.ball(v(0.02, 0.62, 1.125), v(0.13, 0.15, 0.012), dark).soft(v(0.02, 0.24, 1.125), v(0.34, 0.44, 0.02), 0.1, dark).bar(v(0.17, 0.32, 1.125), v(0.27, 0.46, 1.125), 0.04, dark).bar(v(0.27, 0.46, 1.125), v(0.1, 0.57, 1.125), 0.018, dark)
			for x: float in [-1.35, 1.35]: m.bar(v(x, 0, 1.2), v(x * 0.05, 1.45, 1.05), 0.012, Color("d8d0c0"))
		"k_step": # left by the lobby door for whoever's last in, on a box. k: what it is
			m.size = v(0.6, 0.7, 0.5)
			m.box(v(0, 0.17, 0), v(0.6, 0.34, 0.44), Color("9a6a42"), 1).box(v(0, 0.345, 0), v(0.64, 0.03, 0.48), Color("b8845a"), 1).light(v(0.2, 1.1, 0.5), Color("ffc878"), 1.5, 4.0)
			match String(o.get("k", "")):
				"slippers":
					for x: float in [-0.12, 0.12]: m.soft(v(x, 0.41, 0.0), v(0.18, 0.1, 0.38), 0.045, Color("d86a98"), 15).ball(v(x, 0.45, -0.09), v(0.1, 0.09, 0.12), Color("ff8ab8"), 15, 0.15).ball(v(x, 0.53, -0.12), v(0.045, 0.045, 0.045), WHITE, 15, 0.3)
				"lantern": m.cyl(v(0, 0.36, 0), 0.13, 0.13, 0.05, INKY, 0, 0, 8).cyl(v(0, 0.41, 0), 0.1, 0.1, 0.22, Color("ffd070"), 0, 2.0, 8).cyl(v(0, 0.63, 0), 0.15, 0.03, 0.1, INKY, 0, 0, 8).bar(v(-0.09, 0.7, 0), v(0.09, 0.7, 0), 0.015, INKY).box(v(0.17, 0.44, 0.13), v(0.14, 0.09, 0.01), Color("fff8e0"), 0, 0.4)
				"list":
					m.at(v(0, 0.54, 0), v(-14, 0, 0)).box(v(0, 0, 0), v(0.3, 0.38, 0.02), Color("fff8e0"), 0, 0.45).box(v(0, 0.17, 0.012), v(0.12, 0.05, 0.02), Color("a8b0b8")).say(v(0, 0.02, 0.015), v(0, 0, 0), "1. BED", 0.09, INKY, "hand").at()
				"mint":
					m.cyl(v(0, 0.36, 0), 0.1, 0.19, 0.04, WHITE, 0, 0.2, 14).ball(v(0, 0.43, 0), v(0.08, 0.05, 0.08), Color("a0f0c8"), 0, 0.7).at(v(0.2, 0.43, -0.06), v(-10, 20, 0)).box(v(0, 0, 0), v(0.17, 0.12, 0.01), Color("fff8e0"), 0, 0.4).at()
				"jar":
					m.cyl(v(-0.05, 0.36, 0), 0.12, 0.12, 0.26, Color("a8c8c0"), 0, 0.35, 12).ball(v(-0.05, 0.5, 0.05), v(0.05, 0.05, 0.05), Color("e8ff80"), 0, 3.0).cyl(v(0.19, 0.36, 0.1), 0.09, 0.09, 0.03, Color("c8983a"), 0, 0.1, 12)
				_: # a swan, out of a towel
					m.soft(v(0, 0.45, 0), v(0.36, 0.16, 0.24), 0.07, WHITE, 15, 0.25).bar(v(0.14, 0.48, 0), v(0.2, 0.68, 0), 0.045, WHITE, 15, 0.25).bar(v(0.2, 0.68, 0), v(0.28, 0.64, 0), 0.035, WHITE, 15, 0.25)
					for z: float in [-0.1, 0.1]: m.ball(v(-0.05, 0.52, z), v(0.15, 0.09, 0.03), Color("e8e4f0"), 15, 0.25)
		"k_window": # lost and found, on a post. up: it's after dark, and there's somebody in
			m.size = v(1.1, 2.0, 0.8)
			var up := o.has("up")
			m.box(v(0, 0.45, 0), v(0.16, 0.9, 0.16), Color("7a5236"), 1).box(v(0, 1.35, -0.32), v(1.0, 0.95, 0.06), Color("3a6a62"), 1).box(v(0, 0.92, 0), v(1.04, 0.08, 0.74), Color("4a8478"), 1)
			for x: float in [-0.49, 0.49]: m.box(v(x, 1.35, 0), v(0.06, 0.95, 0.68), Color("3a6a62"), 1)
			m.gable(v(0, 1.82, 0), v(1.3, 0.42, 1.0), Color("a8483a"), 3, Color("4a8478"), 1)
			m.box(v(0, 0.74, 0.3), v(1.02, 0.2, 0.03), Color("fff4dc"), 0, 0.3 if up else 0.12).say(v(0, 0.74, 0.32), v(0, 0, 0), "LOST + FOUND", 0.12, Color("3a2a4a"))
			if not up:
				m.box(v(0, 1.36, 0.3), v(0.92, 0.88, 0.04), Color("c8a868"), 1)
				for i in 5: m.box(v(0, 1.02 + i * 0.17, 0.325), v(0.92, 0.02, 0.02), Color("8a6a3a"))
				m.at(v(0.03, 1.4, 0.345), v(0, 0, -5)).box(v(0, 0, 0), v(0.56, 0.36, 0.02), Color("fff8e8"), 0, 0.2).say(v(0, 0.07, 0.015), v(0, 0, 0), "OPEN", 0.12, Color("a83a4a")).say(v(0, -0.08, 0.015), v(0, 0, 0), "AFTER DARK", 0.085, INKY).at()
			else:
				var c := Color("5a3420")
				m.box(v(0, 1.79, 0.3), v(0.92, 0.05, 0.06), Color("c8a868"), 1).box(v(0, 1.0, 0.36), v(0.96, 0.05, 0.3), Color("c8a868"), 1).box(v(0, 1.35, -0.28), v(0.9, 0.85, 0.02), Color("c8823c"), 1, 0.45)
				m.ball(v(0, 1.22, 0.02), v(0.27, 0.3, 0.2), c, 15, 0.12).ball(v(0, 1.18, 0.14), v(0.17, 0.2, 0.1), Color("a87a4a"), 15, 0.04).ball(v(0, 1.5, 0.05), v(0.26, 0.2, 0.19), c, 15, 0.06)
				for x: float in [-1.0, 1.0]:
					m.ball(v(x * 0.1, 1.5, 0.2), v(0.095, 0.095, 0.04), Color("fff4d0"), 0, 0.5).ball(v(x * 0.09, 1.49, 0.24), v(0.045, 0.05, 0.02), INKY).ball(v(x * 0.27, 1.2, 0.08), v(0.07, 0.2, 0.13), c.darkened(0.15), 15, 0.1)
				m.ball(v(0, 1.43, 0.24), v(0.03, 0.045, 0.04), Color("f0a030"), 0, 0.3).box(v(0, 1.6, 0.16), v(0.5, 0.05, 0.32), Color("1a9a50"), 0, 0.3)
				m.light(v(0.4, 0.9, 2.2), Color("ffd088"), 1.2, 6.0)
		"k_frame": # and what came out of the drawer, on your wall. k: which
			m.size = v(0, 0, 0)
			m.box(v(0, 1.75, 0.02), v(0.5, 0.5, 0.04), Color("8a5a3a"), 1).box(v(0, 1.75, 0.035), v(0.42, 0.42, 0.03), Color("fff4dc"), 0, 0.15)
			match String(o.get("k", "")):
				"button":
					m.at(v(0, 1.75, 0.05), v(90, 0, 0)).cyl(v(0, 0, 0), 0.13, 0.12, 0.03, Color("d8503e"), 0, 0.1, 16).at()
					for x: float in [-0.04, 0.04]:
						for y: float in [-0.04, 0.04]: m.ball(v(x, 1.75 + y, 0.082), v(0.018, 0.018, 0.008), INKY)
				"glove":
					m.soft(v(0, 1.69, 0.06), v(0.17, 0.18, 0.04), 0.05, Color("3a7ab0"), 15).box(v(0, 1.59, 0.06), v(0.16, 0.05, 0.045), Color("f0c83a"), 15).bar(v(0.08, 1.7, 0.06), v(0.14, 1.77, 0.06), 0.024, Color("3a7ab0"), 15)
					for i in 4: m.bar(v(-0.06 + i * 0.04, 1.76, 0.06), v(-0.075 + i * 0.05, 1.87 - absf(i - 1.6) * 0.015, 0.06), 0.022, Color("3a7ab0"), 15)
				_:
					m.box(v(0, 1.75, 0.055), v(0.36, 0.28, 0.01), Color("35407a"), 0, 0.1).ball(v(-0.09, 1.76, 0.065), v(0.045, 0.05, 0.008), Color("d8a880")).box(v(-0.09, 1.66, 0.065), v(0.1, 0.1, 0.01), Color("2a8a80")).ball(v(0.09, 1.75, 0.065), v(0.055, 0.055, 0.008), Color("9a7252")).ball(v(0.09, 1.67, 0.065), v(0.055, 0.06, 0.008), Color("9a7252")).box(v(0.09, 1.79, 0.07), v(0.11, 0.018, 0.012), Color("3ac07a")).bar(v(-0.05, 1.68, 0.07), v(0.05, 1.68, 0.07), 0.012, Color("e8d0a8"))
		_: return false
	return true
