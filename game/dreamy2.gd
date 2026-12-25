class_name Dreamy2
extends Dreamy
## More of them: people who are things, the hallway, and what's as big as a house.

const GOLD := Color("ffe08a")


static func eyes(m: Kit.Mesher, p: Vector3, apart: float, r: float, white := true) -> void:
	for x: float in [-1.0, 1.0]:
		if white: m.ball(p + v(x * apart, 0, 0), v(r, r * 1.15, r * 0.6), WHITE, 0, 0.3)
		m.ball(p + v(x * apart, 0, r * 0.45), v(r * 0.5, r * 0.6, r * 0.4), INKY).ball(p + v(x * apart + r * 0.15, r * 0.25, r * 0.75), v(r * 0.16, r * 0.16, r * 0.1), WHITE, 0, 1.0)


static func arm(m: Kit.Mesher, a: Vector3, b: Vector3, c: Color, r := 0.05) -> void:
	var mid := (a + b) / 2 + v(0, -0.12, 0.1)
	m.bar(a, mid, r, c).bar(mid, b, r, c).ball(b, Vector3.ONE * r * 1.9, WHITE)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---- people
		"d_sunny":
			m.size = v(1, 1.6, 0.6)
			m.at(v(0, 1.1, 0), v(-12, 0, 0))
			for i in 8: m.ball(v(cos(i * 0.785) * 0.55, sin(i * 0.785) * 0.5 + 0.02 * (i % 3), 0), v(0.42, 0.4, 0.12), WHITE, 0, 0.1)
			m.ball(v(0, 0.02, 0.08), v(0.46, 0.44, 0.3), Color("ffb42a"), 0, 0.35)
			eyes(m, v(0, 0.12, 0.36), 0.15, 0.08)
			for i in 5: m.ball(v((i - 2) * 0.07, -0.1 - 0.05 * (1.0 - absf(i - 2) / 2.0), 0.37), v(0.045, 0.03, 0.03), Color("a84a1a"))
			m.at()
			arm(m, v(0.8, 1.1, 0.05), v(1.25, 1.75, 0.2), WHITE); arm(m, v(-0.8, 1.0, 0.05), v(-1.1, 0.55, 0.25), WHITE)
			for x: float in [-0.25, 0.25]: m.bar(v(x, 0.6, 0), v(x, 0.05, 0), 0.05, WHITE).ball(v(x, 0.06, 0.1), v(0.12, 0.07, 0.2), Color("d83a3a"))
		"d_bell":
			m.size = v(2, 2, 2)
			m.cyl(v(0, 0, 0), 1.15, 1.1, 0.22, Color("5a3a2a"), 1, 0, 20).ball(v(0, 0.25, 0), v(1.0, 1.15, 1.0), Color("e8b83a"), 0, 0.18, 12, 22).cyl(v(0, 0.2, 0), 1.08, 1.0, 0.2, Color("c8962a"), 0, 0.1, 22)
			m.cyl(v(0, 1.35, 0), 0.14, 0.14, 0.22, Color("c8962a")).ball(v(0, 1.62, 0), v(0.24, 0.12, 0.24), Color("ffe8a0"), 0, 0.4)
			eyes(m, v(0, 0.85, 0.88), 0.27, 0.12)
			m.bar(v(-0.3, 0.55, 1.0), v(0, 0.6, 1.02), 0.06, Color("6a3a1a")).bar(v(0.3, 0.55, 1.0), v(0, 0.6, 1.02), 0.06, Color("6a3a1a")).light(v(0, 1.4, 1.4), GOLD, 1.2, 4.0)
		"d_sock":
			m.size = v(0.8, 1.6, 0.8)
			for i in 9: m.cyl(v(0, 0.45 + i * 0.13, 0), 0.3, 0.3, 0.135, Color("e85a7a") if i % 2 else WHITE, 15, 0.08, 12)
			m.cyl(v(0, 1.6, 0), 0.34, 0.36, 0.2, Color("4a6ad8"), 15, 0.1, 12).ball(v(0, 0.36, 0), v(0.34, 0.34, 0.34), Color("4a6ad8"), 15, 0.1).ball(v(0, 0.24, 0.42), v(0.3, 0.24, 0.42), Color("e85a7a"), 15, 0.08).ball(v(0, 0.24, 0.75), v(0.27, 0.22, 0.2), Color("4a6ad8"), 15, 0.1)
			eyes(m, v(0, 1.25, 0.28), 0.13, 0.09)
			m.bar(v(-0.1, 1.0, 0.32), v(0.1, 1.02, 0.32), 0.025, INKY)
		"d_clerk":
			m.size = v(2.4, 1.6, 1.4)
			if o.get("desk", 0):
				m.box(v(0, 0.55, 0.35), v(2.6, 1.1, 0.7), Color("7a4a34"), 17).box(v(0, 1.13, 0.35), v(2.8, 0.08, 0.9), Color("e8d8b0")).box(v(0, 2.75, 0), v(2.8, 0.6, 0.2), INKY).say(v(0, 2.75, 0.12), v(0, 0, 0), "WINDOW " + "ABC"[n], 0.44, GOLD)
				for x: float in [-1.3, 1.3]: m.box(v(x, 1.4, 0), v(0.12, 2.8, 0.16), Color("7a4a34"))
				m.cyl(v(0.9, 1.17, 0.4), 0.1, 0.12, 0.16, Color("c83a3a")).bar(v(0.9, 1.3, 0.4), v(0.9, 1.5, 0.4), 0.05, INKY).light(v(0, 2.3, 1.2), Color("ffe0a0"), 1.8, 5.0)
			# a green lamp that got a job
			m.soft(v(0, 1.2, -0.2), v(0.7, 0.9, 0.4), 0.15, Color("2a4a5a"), 15).box(v(0, 1.3, 0.02), v(0.1, 0.45, 0.04), Color("c83a3a"), 15).cyl(v(0, 1.6, -0.2), 0.06, 0.06, 0.25, GOLD).cyl(v(0, 1.75, -0.2), 0.5, 0.22, 0.42, Color("3ab07a"), 0, 0.75, 16)
			eyes(m, v(0, 1.92, 0.18), 0.14, 0.08)
			if n == 1:
				for x: float in [-1.0, 1.0]: m.bar(v(0, 1.78, 0.32), v(x * 0.28, 1.72 - (0.06 if x > 0 else 0.0), 0.28), 0.05, Color("4a3a1a"), 0, 0, 5, 0.01)
			if n == 2: m.cyl(v(0, 2.16, -0.2), 0.42, 0.42, 0.04, INKY).cyl(v(0, 2.18, -0.2), 0.24, 0.22, 0.24, INKY)
			arm(m, v(0.35, 1.45, -0.1), v(0.6, 1.25, 0.4), Color("2a4a5a")); arm(m, v(-0.35, 1.45, -0.1), v(-0.5, 1.25, 0.4), Color("2a4a5a"))
		"d_swan":
			m.size = v(1.6, 1.6, 1.2)
			m.soft(v(0, 0.35, 0.3), v(1.9, 0.7, 0.2), 0.1, Color("8a2a3a"), 15).ball(v(0, 0.6, -0.1), v(0.6, 0.4, 0.75), WHITE, 15, 0.12)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 0.5, 0.75, -0.2), v(0.16, 0.36, 0.62), WHITE, 15, 0.12)
			for i in 9: m.ball(v(sin(i * 0.38) * 0.16, 0.8 + i * 0.13, 0.42 + sin(i * 0.5) * 0.18), Vector3.ONE * (0.17 - i * 0.006), WHITE, 15, 0.12)
			m.ball(v(0, 1.98, 0.36), v(0.19, 0.17, 0.25), WHITE, 15, 0.12).bar(v(0, 1.95, 0.55), v(0, 1.9, 0.86), 0.08, Color("ff8a3a"), 0, 0.1, 6, 0.03)
			eyes(m, v(0, 2.05, 0.5), 0.11, 0.045, false)
			m.box(v(0, 0.82, 0.62), v(0.7, 0.5, 0.05), Color("f4ead6")).light(v(0, 1.5, 1.0), Color("ffe8c0"), 1.0, 3.5)
			for i in 4: m.box(v(0, 0.68 + i * 0.09, 0.65), v(0.5, 0.02, 0.02), Color("6a5a6a"))
		"d_littlemoon":
			m.size = v(0.8, 0.8, 0.8)
			m.ball(v(0, 0.5, 0), v(0.5, 0.46, 0.5), Color("f4ecd0"), 15, 0.75, 10, 16)
			for q: Array in [[-0.25, 0.75, 0.32, 0.1], [0.3, 0.3, 0.32, 0.08], [0.05, 0.86, 0.26, 0.06], [-0.32, 0.36, 0.3, 0.07]]: m.ball(v(q[0], q[1], q[2]), v(q[3], q[3], q[3] * 0.6), Color("d0c098"), 0, 0.5)
			eyes(m, v(0, 0.55, 0.47), 0.13, 0.06, false)
			m.bar(v(-0.08, 0.38, 0.47), v(0.08, 0.38, 0.47), 0.022, INKY).light(v(0, 0.9, 0.6), Color("fff0c0"), 1.6, 5.0)
		"d_operator":
			m.size = v(1.6, 1.8, 1.4)
			var k := Color("3ab08a")
			m.ball(v(0, 1.35, 0), v(0.62, 0.7, 0.58), k, 0, 0.25, 10, 16)
			eyes(m, v(0, 1.45, 0.5), 0.2, 0.13)
			m.ball(v(0, 1.12, 0.55), v(0.12, 0.06, 0.05), INKY)
			for i in 8:
				var a := i * TAU / 8 + 0.2
				var e := v(cos(a) * 1.35, 0.35 + (i % 3) * 0.45, sin(a) * 1.1)
				m.bar(v(cos(a) * 0.35, 0.8, sin(a) * 0.35), v(cos(a) * 0.95, 0.25, sin(a) * 0.8), 0.13, k, 0, 0.2, 6, 0.1).bar(v(cos(a) * 0.95, 0.25, sin(a) * 0.8), e, 0.1, k, 0, 0.2, 6, 0.05)
				if i % 2 == 0: m.soft(e + v(0, 0.12, 0), v(0.12, 0.42, 0.12), 0.05, hue(i * 0.13), 0, 0.4)
			ring(m, v(0, 1.5, 0), 0.68, 0.04, INKY, 0, 16); m.ball(v(0.68, 1.45, 0), v(0.1, 0.16, 0.16), Color("d83a4a")).bar(v(0.66, 1.4, 0.1), v(0.2, 1.05, 0.62), 0.02, INKY).light(v(0, 1.6, 1.0), Color("a0ffd8"), 1.4, 5.0)
		"d_smallcase":
			m.size = v(0.8, 0.7, 0.4)
			m.soft(v(0, 0.35, 0), v(0.85, 0.6, 0.3), 0.07, Color("b02a2a"), 15, 0.05)
			for x: float in [-0.27, 0.27]: m.box(v(x, 0.35, 0), v(0.07, 0.62, 0.32), Color("6a4428"), 15).ball(v(x, 0.06, 0), v(0.06, 0.06, 0.05), INKY)
			m.bar(v(-0.12, 0.65, 0), v(0.12, 0.65, 0), 0.03, Color("6a4428")); eyes(m, v(0, 0.42, 0.15), 0.12, 0.07)
		# ---- soap, and what's been lost
		"d_soap":
			match n:
				0: m.ball(v(0, 0.16, 0), v(0.2, 0.17, 0.2), Color("ffb08a"), 0, 0.3).ball(v(0.03, 0.34, 0), v(0.08, 0.03, 0.05), Color("5ab06a"))
				1:
					for i in 7: m.bar(v(0, 0.05, 0.08), v(sin((i - 3) * 0.35) * 0.3, 0.1 + cos((i - 3) * 0.35) * 0.26, 0), 0.05, Color("a0e0e8"), 0, 0.3)
				2: m.ball(v(0, 0.14, 0), v(0.18, 0.14, 0.24), Color("ffe04a"), 0, 0.3).ball(v(0, 0.34, 0.12), v(0.12, 0.12, 0.12), Color("ffe04a"), 0, 0.3).ball(v(0, 0.32, 0.26), v(0.07, 0.03, 0.07), Color("ff8a3a"))
				3:
					for i in 5: m.ball(v((i - 2) * 0.1, 0.14 + (i % 2) * 0.08, 0), Vector3.ONE * 0.14, Color("f0f4ff"), 0, 0.4)
				4: m.soft(v(0, 0.12, 0), v(0.42, 0.2, 0.3), 0.08, Color("9af0c0"), 0, 0.35)
				_:
					for i in 7: m.ball(v(cos(i * 0.9) * 0.1, 0.14 + (i % 3) * 0.05, sin(i * 0.9) * 0.1), Vector3.ONE * 0.11, Color("ff7a9a"), 0, 0.3)
			ring(m, v(0, 0.03, 0), 0.4, 0.03, WHITE, 1.3, 16, true); m.light(v(0, 0.6, 0.2), Color("fff0ff"), 0.9, 2.6)
		"d_lost":
			match n:
				0: m.soft(v(0, 0.1, 0), v(0.3, 0.07, 0.24), 0.03, Color("e86a7a")).soft(v(0, 0.24, -0.02), v(0.3, 0.07, 0.24), 0.03, Color("e86a7a")).box(v(0, 0.17, 0.09), v(0.24, 0.08, 0.04), WHITE).cyl(v(0.18, 0.17, 0), 0.05, 0.05, 0.03, Color("c0c8d0"))
				1: m.ball(v(0, 0.08, 0.02), v(0.13, 0.07, 0.26), Color("ff9ac0"), 15).ball(v(0, 0.14, 0.12), v(0.15, 0.1, 0.13), Color("ffb8d4"), 15)
				2: m.ball(v(0, 0.08, 0), v(0.08, 0.08, 0.05), Color("e8c0a0")).bar(v(0.05, 0.1, 0), v(0.12, 0.24, 0), 0.03, Color("e8c0a0"))
				3:
					ring(m, v(-0.13, 0.14, 0), 0.1, 0.022, Color("c83a4a"), 0, 10); ring(m, v(0.13, 0.14, 0), 0.1, 0.022, Color("c83a4a"), 0, 10)
				4: m.soft(v(0, 0.08, 0), v(0.24, 0.1, 0.34), 0.05, Color("d8383a"), 15).ball(v(0.16, 0.08, 0.02), v(0.07, 0.05, 0.1), Color("d8383a"), 15)
				_: m.soft(v(0, 0.14, 0), v(0.36, 0.24, 0.14), 0.03, INKY).cyl(v(0, 0.14, 0.05), 0.01, 0.01, 0.01, WHITE).ball(v(0, 0.14, 0.09), v(0.09, 0.09, 0.07), Color("7a98b0"), 0, 0.4)
			ring(m, v(0, 0.02, 0), 0.34, 0.025, GOLD, 1.0, 14, true)
		# ---- the motel
		"d_keys":
			m.box(v(0, 1.6, 0.03), v(2.2, 1.2, 0.06), Color("6a4028"), 1)
			for i in 12:
				var p := v(-0.85 + (i % 6) * 0.34, 1.95 - (i / 6) * 0.52, 0.08)
				m.ball(p, v(0.03, 0.03, 0.04), GOLD)
				if i != 10: m.bar(p, p + v(0, -0.12, 0.01), 0.015, GOLD).soft(p + v(0, -0.23, 0.01), v(0.13, 0.2, 0.03), 0.03, hue(0.47 + i * 0.09), 0, 0.2)
		"d_bellsmall": m.cyl(v(0, 0, 0), 0.12, 0.12, 0.03, INKY).ball(v(0, 0.03, 0), v(0.1, 0.1, 0.1), GOLD, 0, 0.3).ball(v(0, 0.15, 0), v(0.025, 0.025, 0.025), WHITE)
		"d_register": m.box(v(0, 0.04, 0), v(0.6, 0.07, 0.4), Color("5a1a24"), 15).box(v(-0.14, 0.085, 0), v(0.27, 0.03, 0.36), Color("f0e4c4")).box(v(0.14, 0.085, 0), v(0.27, 0.03, 0.36), Color("f0e4c4"))
		"d_globes":
			m.size = v(1.6, 1, 0.7)
			m.box(v(0, 0.4, 0), v(1.7, 0.8, 0.7), Color("7a4a34"), 1)
			for i in 6: m.cyl(v(-0.62 + (i % 3) * 0.62, 0.8, -0.16 + (i / 3) * 0.36), 0.13, 0.11, 0.1, Color("8a2a3a")).ball(v(-0.62 + (i % 3) * 0.62, 1.0, -0.16 + (i / 3) * 0.36), Vector3.ONE * 0.15, hue(0.5 + i * 0.05, 0.3), 0, 0.5)
			m.light(v(0, 1.5, 0.3), Color("c0f0ff"), 0.7, 3.0)
		"d_cards":
			m.size = v(0.8, 1.8, 0.8)
			m.cyl(v(0, 0, 0), 0.35, 0.35, 0.06, INKY).cyl(v(0, 0, 0), 0.04, 0.04, 1.9, Color("b0b8c0"))
			for i in 16:
				var a := (i % 4) * PI / 2
				m.at(v(sin(a) * 0.3, 0.5 + (i / 4) * 0.36, cos(a) * 0.3), v(-10, rad_to_deg(a), 0)).box(v(0, 0, 0), v(0.44, 0.29, 0.02), hue(i * 0.23, 0.55), 0, 0.15).at()
		"d_bench":
			m.size = v(2, 1, 0.6)
			m.box(v(0, 0.45, 0), v(2.0, 0.08, 0.5), Color("8a5a34"), 1).box(v(0, 0.8, -0.24), v(2.0, 0.34, 0.06), Color("8a5a34"), 1)
			for x: float in [-0.8, 0.8]: m.box(v(x, 0.22, 0), v(0.1, 0.44, 0.44), Color("4a3424"))
		"d_truck":
			m.size = v(8.4, 3.4, 2.6)
			m.box(v(-1.1, 1.95, 0), v(6.0, 2.7, 2.5), Color("e8e0cc"), 9).box(v(-1.1, 1.0, 1.27), v(6.0, 0.4, 0.04), Color("c83a2a")).say(v(-1.1, 2.1, 1.28), v(0, 0, 0), "HARLAN'S HAULING", 0.5, Color("c83a2a"), "title")
			m.soft(v(3.1, 1.5, 0), v(2.0, 2.2, 2.4), 0.25, Color("c83a2a"), 0, 0.03).box(v(3.4, 2.0, 0), v(1.45, 0.7, 2.44), Color("4a6a80"), 0, 0.1).box(v(2.8, 0.55, 0), v(3.0, 0.3, 2.2), INKY)
			for q: Array in [[-3.3, 1.1], [-2.2, 1.1], [1.0, 1.1], [3.2, 1.1], [-3.3, -1.1], [-2.2, -1.1], [3.2, -1.1]]: m.ball(v(q[0], 0.46, q[1]), v(0.46, 0.46, 0.18), INKY).ball(v(q[0], 0.46, q[1] + signf(q[1]) * 0.12), v(0.2, 0.2, 0.09), Color("b0b8c0"))
			m.ball(v(4.12, 0.95, 0.8), v(0.08, 0.14, 0.14), Color("fff0c0"), 0, 1.2).ball(v(4.12, 0.95, -0.8), v(0.08, 0.14, 0.14), Color("fff0c0"), 0, 1.2)
		# ---- the hallway there isn't
		"d_halldoor":
			var w := 1.0
			var open: bool = o.get("open", false)
			m.box(v(0, 1.12, 0.02), v(w + 0.24, 2.24, 0.1), Color("5a2a1a"), 1)
			if open: m.box(v(0, 1.05, 0.08), v(w - 0.06, 2.0, 0.02), Color("ffe0a0"), 0, 1.8).box(v(-0.5, 1.05, 0.45), v(0.06, 2.0, 0.8), Color("7a1a2a"), 1).light(v(0, 1.3, 1.0), Color("ffd890"), 3.0, 7.0)
			else:
				m.box(v(0, 1.05, 0.07), v(w - 0.04, 2.06, 0.06), Color("7a1a2a") if o.get("end", 0) else Color("2a7a72"), 1).ball(v(0.38, 1.0, 0.13), v(0.05, 0.05, 0.05), GOLD, 0, 0.4)
				for y: float in [0.55, 1.5]: m.box(v(0, y, 0.1), v(0.68, 0.7, 0.03), (Color("8a2434") if o.get("end", 0) else Color("358a80")), 1)
			m.box(v(0, 1.72, 0.125), v(0.34, 0.26, 0.03), INKY).say(v(0, 1.72, 0.15), v(0, 0, 0), str(n), 0.26, GOLD)
			if o.get("end", 0) and not open: m.box(v(0, 0.02, 0.16), v(0.96, 0.03, 0.12), GOLD, 0, 1.6).light(v(0, 0.3, 0.8), Color("ffc070"), 1.6, 4.0)
		"d_sconce": m.box(v(0, 1.7, 0.04), v(0.16, 0.24, 0.05), GOLD).cyl(v(0, 1.72, 0.16), 0.08, 0.15, 0.24, Color("ffe0b0"), 0, 1.3, 10).light(v(0, 1.9, 0.5), Color("ffb868"), 1.4, 4.5)
		"d_giantbed":
			m.size = v(30, 9, 32)
			m.soft(v(0, 2.0, 2), v(34, 5.0, 36), 1.6, Color("e8dcc8"), 15, 0.03, 8, 24).box(v(0, 6, -17), v(37, 15, 1.6), Color("6a3424"), 1).soft(v(0, 13.4, -17), v(38, 1.6, 2.2), 0.7, Color("8a4a30"), 1)
			m.at(v(-8, 6.4, -10), v(-12, 4, 0)).soft(v(0, 0, 0), v(14, 5.0, 10), 2.4, Color("fff6e8"), 15, 0.08, 10, 20).at().at(v(8.6, 6.6, -10), v(-14, -5, 0)).soft(v(0, 0, 0), v(14, 5.0, 10), 2.4, Color("fff6e8"), 15, 0.08, 10, 20).at()
			for x in 6: # a quilt, with somebody very large under it
				for z in 4:
					var h := 5.4 + 3.6 * exp(-pow((x - 2.5) / 1.7, 2)) + (1.6 if z == 1 else 0.0)
					m.soft(v(-15 + x * 6.0, h / 2 + 0.8, 0.5 + z * 6.0), v(6.4, h, 6.4), 1.5, [Color("4a7a5a"), Color("b86a3a"), Color("3a6a5a"), Color("d8944a")][(x + z) % 4], 16 if (x + z) % 2 else 15, 0.04, 6, 14)
		"d_giantlamp":
			m.size = v(3.8, 18, 3.8)
			m.cyl(v(0, 0, 0), 2.4, 2.0, 0.8, Color("8a5a34"), 0, 0, 20).cyl(v(0, 0.8, 0), 0.7, 0.4, 11, GOLD, 0, 0.1, 12).cyl(v(0, 11, 0), 6.0, 3.6, 6.5, Color("ffdca0"), 15, 1.0, 26).light(v(0, 10, 4), Color("ffcf90"), 7.0, 34.0)
		"d_giantclock":
			m.size = v(6, 8, 3)
			m.cyl(v(0, 3.4, -0.8), 0.1, 0.1, 0.1, INKY).ball(v(0, 3.6, 0), v(3.4, 3.4, 1.2), Color("c83a3a"), 0, 0.08, 12, 24).ball(v(0, 3.6, 0.5), v(2.9, 2.9, 0.85), WHITE, 0, 0.35, 12, 24)
			m.bar(v(0, 3.6, 1.45), v(0, 5.8, 1.2), 0.14, INKY).bar(v(0, 3.6, 1.45), v(-0.85, 5.1, 1.3), 0.2, INKY)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 2.0, 7.0, 0), v(1.1, 0.9, 1.0), GOLD, 0, 0.2).bar(v(x * 1.6, 0.9, 0), v(x * 2.2, 0, 0.2), 0.25, INKY)
		"d_giantslipper":
			m.size = v(3, 2, 6)
			m.soft(v(0, 0.4, 0), v(3.0, 0.8, 6.6), 0.4, Color("8a5a7a"), 15).ball(v(0, 1.1, 1.5), v(1.7, 1.4, 1.9), Color("b87aa0"), 15).ball(v(0, 2.3, 1.7), v(0.8, 0.7, 0.8), WHITE, 15, 0.1)
		"d_note":
			m.at(v(0, 0.25, 0), v(-50, 0, 0)).box(v(0, 0.6, 0), v(2.4, 1.6, 0.06), Color("fff6dc"), 0, 0.4)
			for i in 4: m.box(v(-0.1 + (i % 2) * 0.1, 1.05 - i * 0.3, 0.04), v(1.7 - (i % 3) * 0.3, 0.07, 0.02), Color("4a3a5a"))
			m.at().bar(v(1.6, 0.12, 1.0), v(3.8, 0.12, -0.4), 0.12, Color("ffb83a"), 0, 0.1).light(v(0, 1.8, 1.0), Color("fff0c0"), 1.6, 5.0)
		# ---- breakfast, bigger
		"d_pancakes":
			var h: float = o.get("h", 0.6)
			var only := int(o.get("only", -1)) # just the one of them
			for i in n:
				if only >= 0 and i != only: continue
				var r: float = o.r - i * float(o.dr)
				var k := Color("c98a42") if i % 2 else Color("e0a457")
				m.cyl(v(0, h * i, 0), r - 0.05, r + 0.22, h * 0.3, k.darkened(0.12), 15, 0, 48).cyl(v(0, h * (i + 0.3), 0), r + 0.22, r + 0.22, h * 0.4, k, 15, 0, 48).cyl(v(0, h * (i + 0.7), 0), r + 0.22, r - 0.02, h * 0.3, k.lightened(0.1), 15, 0, 48).cyl(v(0, h * (i + 1) - 0.03, 0), r - 0.3, r - 0.36, 0.05, Color("b06c30") if i % 2 else Color("bd7a3a"), 12, 0.0, 48)
			if o.get("dry", 0): # nothing on it but a bit of butter
				m.soft(v(0.1, h * n + 0.1, 0.05), v(0.7, 0.2, 0.6) * maxf(0.6, o.r * 0.4), 0.06, Color("ffe08a"), 0, 0.2)
				return true
			for q: Array in [[0.3, 6], [0.95, 9], [1.45, 4], [2.4, 7], [-0.6, 8], [3.5, 6], [5.0, 7]]: # syrup, going over the edge of every one of them
				for i in range(n - 1, n - 1 - q[1], -1):
					if only >= 0 and i != only: continue
					var r: float = o.r - i * float(o.dr) + 0.2
					var a := v(cos(q[0]), 0, sin(q[0]))
					m.bar(a * r + v(0, h * (i + 1) + 0.03, 0), a * r + v(0, h * i, 0), 0.42, Color("8a3510"), 0, 0.12, 8).ball(a * (r + 0.4) + v(0, h * i + 0.05, 0), v(0.75, 0.09, 0.75), Color("8a3510"), 0, 0.12)
			if only < 0 or only == n - 1: m.cyl(v(0, h * n - 0.02, 0), float(o.r) - n * float(o.dr) + 0.5, float(o.r) - n * float(o.dr) + 0.3, 0.05, Color("8a3a12"), 0, 0.12, 30)
		"d_littlecake": # it's meant to be a duck. Nobody's ever said so
			var k := Color("e2ac62")
			m.size = v(1.1, 1.2, 0.4)
			m.at(v(0, 0.12, 0), v(-10, 0, 0))
			for q: Array in [[0.0, 0.42, 0.46, 0.36], [0.24, 0.72, 0.27, 0.27], [-0.32, 0.5, 0.24, 0.2], [0.1, 0.36, 0.42, 0.28]]: m.ball(v(q[0], q[1], 0), v(q[2], q[3], 0.09), k, 15)
			m.ball(v(0.52, 0.7, 0), v(0.17, 0.09, 0.07), k.darkened(0.12), 15).ball(v(-0.5, 0.56, 0.01), v(0.12, 0.1, 0.09), Color("4a2c18"), 15)
			m.ball(v(-0.04, 0.4, 0.05), v(0.3, 0.2, 0.06), Color("f4d8a0"), 0, 0.1).ball(v(-0.22, 0.34, 0.1), v(0.06, 0.085, 0.02), Color("d8a860"))
			eyes(m, v(0.16, 0.7, 0.1), 0.1, 0.055)
			m.ball(v(0.26, 0.7, 0.13), v(0.07, 0.062, 0.05), Color("5a3018"), 13, 0.3).ball(v(0.275, 0.72, 0.175), v(0.012, 0.012, 0.01), WHITE, 0, 1.0) # they'd run out of blueberries
			m.bar(v(0.1, 0.55, 0.11), v(0.22, 0.55, 0.11), 0.018, INKY).at()
			for x: float in [-0.12, 0.14]: m.bar(v(x, 0.24, 0), v(x, 0.05, 0), 0.035, k.darkened(0.3)).ball(v(x, 0.04, 0.05), v(0.08, 0.04, 0.12), Color("d88a2a"))
		"d_knife": # it does for a bridge
			m.soft(v(1.0, 0.0, 0), v(9.0, 0.2, 2.1), 0.1, Color("d0d8e4"), 0, 0.12).soft(v(-5.4, 0.05, 0), v(5.0, 0.6, 1.3), 0.28, Color("e85a6a"), 0, 0.1).bar(v(-7.4, 0.3, 0), v(-7.0, 0.42, 0), 0.2, GOLD)
		"d_butter": m.soft(v(0, 0.5, 0), v(2.8, 1.1, 2.6), 0.2, Color("ffe88a"), 0, 0.2).ball(v(0, 0.03, 0), v(2.0, 0.05, 1.9), Color("ffdc6a"), 0, 0.2)
		"d_curl":
			for i in 26:
				var a := i * 0.42
				var r := 2.1 - i * 0.055
				var a2 := (i + 1) * 0.42
				var r2 := 2.1 - (i + 1) * 0.055
				for z in 5: m.quad(v(cos(a) * r, 2.1 + sin(a) * r, -1.5 + z * 0.6), v(cos(a2) * r2, 2.1 + sin(a2) * r2, -1.5 + z * 0.6), v(cos(a2) * r2, 2.1 + sin(a2) * r2, -0.9 + z * 0.6), v(cos(a) * r, 2.1 + sin(a) * r, -0.9 + z * 0.6), [Color("a83a32"), Color("f0c8a0"), Color("c04a40"), Color("f0d0b0"), Color("98302a")][z], 0, 0.1)
		"d_baconflat":
			for i in 16:
				var y := 0.06 + sin(i * 0.9) * 0.05
				var y2 := 0.06 + sin((i + 1) * 0.9) * 0.05
				for z in 5: m.quad(v(-4.4 + i * 0.55, y, -1.4 + z * 0.56), v(-3.85 + i * 0.55, y2, -1.4 + z * 0.56), v(-3.85 + i * 0.55, y2, -1.96 + z * 0.56), v(-4.4 + i * 0.55, y, -1.96 + z * 0.56), [Color("a83a32"), Color("f0c8a0"), Color("c04a40"), Color("f0d0b0"), Color("98302a")][z], 0, 0.12)
		"d_steam":
			for i in 26: m.ball(v(sin(i * 2.4) * (0.4 + (i % 5) * 0.34), 0.5 + (i % 9) * 0.42, cos(i * 2.4) * (0.4 + (i % 5) * 0.34)), Vector3.ONE * (0.55 + (i * 7 % 5) * 0.12), Color("e8d4dc"), 0, 0.12)
		"d_shaker":
			m.size = v(2, 5, 2)
			m.cyl(v(0, 0, 0), 1.2, 0.85, 3.4, Color("b8d0e0"), 0, 0.12, 14).cyl(v(0, 0.1, 0), 1.23, 1.05, 1.9, WHITE if o.get("t", "S") == "S" else Color("4a4040"), 12, 0.05, 14).cyl(v(0, 3.4, 0), 0.95, 0.75, 0.8, Color("b0b8c0"), 0, 0.1, 14).ball(v(0, 4.2, 0), v(0.75, 0.3, 0.75), Color("c8d0d8"), 0, 0.1).say(v(0.7, 2.5, 0.7), v(0, 45, 0), o.get("t", "S"), 1.3, INKY)
		# ---- the dog
		"d_letter":
			m.size = v(3.6, 6, 1)
			m.at(v(0, 3.0, 0), v(-6, 0, 0)).soft(v(0, 0, -0.35), v(4.4, 5.4, 0.5), 0.35, hue(0.02 + n * 0.13, 0.6), 0, 0.25).say(v(0, -0.1, -0.06), v(0, 0, 0), o.get("t", "G"), 5.2, Color("fff8e8"), "title").at().light(v(0, 4, 2.5), hue(0.02 + n * 0.13, 0.4), 1.8, 8.0)
		"d_dogbed":
			m.size = v(0, 0, 0)
			ring(m, v(0, 0.4, 0), 3.4, 0.6, Color("8a4a6a"), 0.05, 26, true, 16); m.cyl(v(0, 0.01, 0), 3.3, 3.3, 0.1, Color("c890a8"), 15, 0, 26)
		# ---- the wash
		"d_stain":
			for i in 14: m.ball(v(sin(i * 2.4) * (0.12 * i), 0.05 + (i % 3) * 0.02, cos(i * 2.4) * (0.1 * i)), v(0.6 - i * 0.02, 0.06, 0.5 - i * 0.02), hue(0.86 + i * 0.012 + n * 0.03, 0.65), 0, 0.8)
			for i in 9: m.ball(v(sin(i * 3.1) * 1.2, 0.15 + (i % 3) * 0.12, cos(i * 1.7) * 1.0), Vector3.ONE * 0.06, WHITE, 0, 1.6)
			m.light(v(0, 1.0, 0), Color("ff7ad0"), 1.5, 5.0)
		"d_bigmoon":
			m.ball(v(0, 0, 0), v(6.5, 6.5, 6.5), Color("f4ecd0"), 15, 0.7, 18, 30)
			for i in 15:
				var d := v(sin(i * 2.4) * 0.8, cos(i * 1.7) * 0.6 + 0.2, 0.75 + (i % 3) * 0.1).normalized()
				m.ball(d * 6.2, Vector3.ONE * (0.5 + (i * 5 % 4) * 0.28), Color("d8c89c"), 0, 0.55)
			m.light(v(0, -8, 3), Color("fff0c8"), 6.0, 30.0)
		# ---- lost luggage
		"d_belt":
			var w: float = o.get("w", 14)
			for i in int(w / 1.5):
				var x := -w / 2 + 0.75 + i * 1.5
				var s: float = o.get("way", 1.0)
				for z: float in [-1.0, 1.0]: m.bar(v(x + 0.35 * s, 0.05, 0), v(x - 0.35 * s, 0.05, z * 0.7), 0.07, GOLD, 0, 0.7, 5)
			for z: float in [-1.42, 1.42]: m.bar(v(-w / 2, 0.12, z), v(w / 2, 0.12, z), 0.12, Color("e8a83a"), 0, 0.4)
		"d_gate":
			m.size = v(3, 2, 0.6)
			for i in 9: m.box(v(-1.2 + i * 0.3, 0.55, 0), v(0.16, 1.0, 0.1), Color("d83a3a") if i % 2 else WHITE, 0, 0.1)
			m.bar(v(-1.4, 1.05, 0), v(1.4, 1.05, 0), 0.08, Color("d83a3a")).box(v(0, 1.95, 0), v(2.9, 1.3, 0.08), INKY).say(v(0, 1.95, 0.06), v(0, 0, 0), "NO FORM\nNO LUGGAGE", 0.5, GOLD)
			for x: float in [-1.4, 1.4]: m.box(v(x, 0.6, 0), v(0.18, 1.2, 0.18), Color("8a8a9a"))
		"d_board":
			m.size = v(3.4, 3, 0.5)
			m.box(v(0, 2.2, 0), v(3.6, 1.9, 0.25), INKY)
			for i in 3: m.say(v(0, 2.78 - i * 0.58, 0.14), v(0, 0, 0), ["LISBON  NOW", "HOME LATER", "HERE ON TIME"][i], 0.54, Color("ffc84a") if i < 2 else Color("8affc8"), "bold")
			for x: float in [-1.5, 1.5]: m.box(v(x, 0.65, 0), v(0.12, 1.3, 0.12), Color("8a8a9a"))
			m.light(v(0, 2.2, 1.4), Color("ffd070"), 1.2, 4.5)
		"d_picnic":
			for x in 6:
				for z in 5: m.box(v(-1.5 + x * 0.6, 0.03, -1.2 + z * 0.6), v(0.6, 0.04, 0.6), Color("d8483a") if (x + z) % 2 else WHITE, 15)
			m.soft(v(-1.1, 0.35, -0.8), v(0.8, 0.5, 0.55), 0.1, Color("c89a5a"), 16).cyl(v(0.9, 0.05, 0.5), 0.13, 0.1, 0.4, Color("ffe88a"), 0, 0.4).cyl(v(0.4, 0.05, 0.9), 0.24, 0.24, 0.03, WHITE, 0, 0.1).cyl(v(-0.5, 0.05, 0.9), 0.24, 0.24, 0.03, WHITE, 0, 0.1).box(v(1.0, 0.06, -0.6), v(0.5, 0.02, 0.4), WHITE)
		"d_cat": m.size = v(0.6, 0.4, 0.5); m.ball(v(0, 0.16, 0), v(0.34, 0.18, 0.26), Color("e8903a"), 15).ball(v(0.25, 0.2, 0.14), v(0.14, 0.12, 0.13), Color("e8903a"), 15).bar(v(-0.3, 0.12, 0.1), v(0.1, 0.08, 0.3), 0.05, Color("c8702a")).ball(v(0.2, 0.33, 0.14), v(0.04, 0.06, 0.03), Color("c8702a")).ball(v(0.33, 0.32, 0.12), v(0.04, 0.06, 0.03), Color("c8702a"))
		"d_sun": 
			m.ball(v(0, 0, 0), v(2.2, 2.2, 0.8), Color("ffd84a"), 0, 1.0, 10, 20)
			for i in 14: m.bar(v(cos(i * TAU / 14) * 2.5, sin(i * TAU / 14) * 2.5, 0), v(cos(i * TAU / 14) * 3.5, sin(i * TAU / 14) * 3.5, 0), 0.22, GOLD, 0, 1.0, 6, 0.04)
		# ---- the exchange
		"d_deskphone":
			m.size = v(0.7, 0.6, 0.6)
			m.soft(v(0, 0.2, 0), v(0.75, 0.4, 0.6), 0.14, c, 0, 0.3).at(v(0, 0.42, 0.08), v(-20, 0, 0)).cyl(v(0, 0, 0), 0.2, 0.2, 0.04, WHITE, 0, 0.3, 14)
			for i in 8: m.cyl(v(cos(i * 0.7) * 0.13, 0.035, -sin(i * 0.7) * 0.13), 0.03, 0.03, 0.02, INKY, 0, 0, 6)
			m.at().soft(v(0, 0.58, -0.1), v(0.86, 0.12, 0.14), 0.05, c, 0, 0.3).ball(v(-0.38, 0.52, -0.1), v(0.12, 0.1, 0.12), c, 0, 0.3).ball(v(0.38, 0.52, -0.1), v(0.12, 0.1, 0.12), c, 0, 0.3).light(v(0, 1.0, 0.5), c, 1.6, 4.0)
		"d_storm":
			for i in 18: m.ball(v(sin(i * 2.4) * (0.3 + (i % 5) * 0.3), 2.4 + (i % 4) * 0.28, cos(i * 2.4) * (0.3 + (i % 4) * 0.3)), Vector3.ONE * (0.5 + (i % 3) * 0.1), Color("5a5a88").lightened((i % 4) * 0.09), 0, 0.1)
			for i in 16: m.bar(v(sin(i * 1.9) * 1.1, 2.0 - (i % 3) * 0.5, cos(i * 2.7) * 1.0), v(sin(i * 1.9) * 1.1 + 0.05, 1.5 - (i % 3) * 0.5, cos(i * 2.7) * 1.0), 0.025, Color("8ac0ff"), 0, 0.8, 4)
			for q: Array in [[0.2, 2.1, 0.5, 1.5], [0.5, 1.5, 0.1, 1.3], [0.1, 1.3, 0.35, 0.5]]: m.bar(v(q[0], q[1], 0.7), v(q[2], q[3], 0.7), 0.06, Color("fff08a"), 0, 2.0, 5)
			m.light(v(0.2, 1.4, 1.0), Color("b0b0ff"), 1.6, 5.0)
		# ---- the house
		"d_theatre":
			var w: float = o.get("w", 40); var h: float = o.get("h", 16)
			for i in int(w / 1.1):
				var x := -w / 2 + 0.55 + i * 1.1
				if absf(x) > w * 0.3: m.cyl(v(x, 0.4, 0.4 + (i % 2) * 0.3), 0.66, 0.6, h - 1.5, Color("a81a3a") if i % 2 else Color("c82a4a"), 15, 0.05, 8)
				m.ball(v(x, h - 1.0, 0.9), v(0.75, 1.6 + 0.7 * absf(sin(i * 0.8)), 0.4), Color("e8b040") if i % 2 else Color("c82a4a"), 15, 0.15)
			m.box(v(0, h * 0.42, -0.1), v(w * 0.62, h * 0.84, 0.1), Color("3a5a98"), 12, 0.25)
			for i in 16: m.ball(v(-w * 0.28 + fmod(i * 7.7, w * 0.56), h * (0.3 + fmod(i * 0.37, 0.5)), 0.0), v(0.16, 0.16, 0.06), GOLD, 0, 1.6)
			for x: float in [-1.0, 1.0]:
				m.cyl(v(x * w / 2, 0, 0.8), 1.3, 1.1, h, Color("c89a3a"), 17, 0.08, 14).ball(v(x * w / 2, h + 0.8, 0.8), v(1.5, 1.3, 1.5), GOLD, 0, 0.3)
			for i in 24: m.ball(v(-w * 0.45 + i * w * 0.9 / 23.0, 0.75, 19.3), v(0.32, 0.26, 0.22), Color("fff0b0"), 0, 1.5)
			m.light(v(-w * 0.25, 9, 6), Color("ffdca0"), 5.0, 20.0).light(v(w * 0.25, 9, 6), Color("ffdca0"), 5.0, 20.0)
		"d_box":
			m.size = v(4, 6, 2)
			for q in 2:
				m.soft(v(0, 1.6 + q * 3.4, 0.4), v(4.2, 1.2, 2.0), 0.4, Color("c89a3a"), 0, 0.1).box(v(0, 3.0 + q * 3.4, -0.5), v(3.8, 2.4, 0.1), Color("5a1228"), 15)
				for i in 2: m.cyl(v(-0.8 + i * 1.6, 2.1 + q * 3.4, 0.2), 0.04, 0.04, 0.5, GOLD).cyl(v(-0.8 + i * 1.6, 2.5 + q * 3.4, 0.2), 0.5, 0.28, 0.5, hue(0.06 + i * 0.4 + q * 0.2, 0.35), 15, 1.0, 12)
			m.light(v(0, 3.4, 1.6), Color("ffd8b0"), 1.5, 6.0)
		"d_buoy": m.size = v(0, 0, 0); m.cyl(v(0, 0, 0), 0.5, 0.34, 0.7, Color("d83a3a"), 0, 0.1).cyl(v(0, 0.7, 0), 0.34, 0.1, 0.6, WHITE, 0, 0.1).ball(v(0, 1.4, 0), v(0.14, 0.14, 0.14), GOLD, 0, 1.6)
		"d_prop":
			m.size = v(0.8, 1, 0.6)
			m.box(v(0, 0.3, 0), v(0.8, 0.6, 0.6), Color("8a5a34"), 1)
			match n:
				0: m.soft(v(0, 0.68, 0), v(0.9, 0.1, 0.6), 0.05, INKY).soft(v(0, 0.86, 0), v(0.5, 0.34, 0.4), 0.12, INKY).box(v(0, 1.06, 0.1), v(0.4, 0.12, 0.14), Color("b06a3a")).box(v(0, 1.25, 0.1), v(0.02, 0.3, 0.02), WHITE).box(v(0.1, 1.28, 0.1), v(0.2, 0.2, 0.02), WHITE)
				1:
					m.bar(v(-0.6, 0.75, 0), v(0.75, 1.0, 0), 0.1, Color("d89848"), 12)
					for i in 5: m.bar(v(-0.3 + i * 0.2, 0.88 + i * 0.035, 0.07), v(-0.22 + i * 0.2, 0.94 + i * 0.035, 0.07), 0.03, Color("f4d8a0"))
				_:
					for x: float in [-1.0, 1.0]:
						m.ball(v(x * 0.13, 0.74, 0.1), v(0.18, 0.1, 0.09), INKY.lightened(0.12), 15).ball(v(x * 0.34, 0.82, 0.1), v(0.09, 0.07, 0.05), INKY.lightened(0.12), 15)
			ring(m, v(0, 0.02, 0), 0.7, 0.03, GOLD, 1.0, 16, true)
		"d_chandelier":
			for t in 3:
				var r := 4.0 - t * 1.2
				ring(m, v(0, t * 1.4, 0), r, 0.12, GOLD, 0.4, 26, true)
				for i in 14 - t * 3: m.ball(v(cos(i * TAU / (14 - t * 3)) * r, t * 1.4 + 0.35, sin(i * TAU / (14 - t * 3)) * r), v(0.18, 0.3, 0.18), Color("fff0c0"), 0, 1.7)
			m.bar(v(0, 0, 0), v(0, 9, 0), 0.08, GOLD).light(v(0, -3, 0), Color("ffe0b0"), 5.0, 24.0)
		_: return false
	return true
