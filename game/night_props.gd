class_name NightProps
extends MotelProps
## Who comes to stay once it's got about that there's such a thing as a night off, and what they dream about.

const SEA := Color("2f8fa8")
const FOAM := Color("f4fbff")
const ICE := Color("cfe6f8")


## The top of a wave, curling over.
static func curl(m: Kit.Mesher, p: Vector3, s: float, c := SEA) -> void:
	for i in 7:
		var a := -0.6 + i * 0.55
		var r := 0.62 - i * 0.055
		m.ball(p + v(sin(a) * r, cos(a) * r * 0.8, 0) * s, v(0.34 - i * 0.025, 0.3 - i * 0.02, 0.4 - i * 0.03) * s, c.lightened(i * 0.05), 19, 0.12, 6, 10)
	for i in 5: m.ball(p + v(0.62 - i * 0.2, 0.36 + sin(i * 1.7) * 0.08 + i * 0.04, (i % 2) * 0.2 - 0.1) * s, v(0.15, 0.12, 0.17) * s, FOAM, 15, 0.3, 5, 8)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("x_"): return false
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---------------------------------------------------------------- the first of them
		"x_sea": # all of it, more or less, with a suitcase
			m.size = v(1.3, 2.2, 1.1)
			for i in 6: m.ball(v(cos(i * TAU / 6) * 0.42, 0.1, sin(i * TAU / 6) * 0.36), v(0.4, 0.16, 0.36), FOAM, 15, 0.25, 5, 8)
			m.cyl(v(0, 0, 0), 0.62, 0.44, 0.9, SEA.darkened(0.18), 19, 0.08, 16).cyl(v(0, 0.88, 0), 0.44, 0.5, 0.6, SEA, 19, 0.12, 16)
			curl(m, v(-0.05, 1.62, 0), 0.95)
			eyes(m, v(0, 1.36, 0.45), 0.17, 0.1)
			mouth(m, v(0, 1.12, 0.5), 0.13, INKY, 0.05 if n == 0 else 0.09)
			if n == 0: # it's brought a case
				m.soft(v(0.78, 0.34, 0.12), v(0.26, 0.5, 0.7), 0.06, Color("a8583a"), 1).box(v(0.78, 0.34, 0.12), v(0.28, 0.06, 0.72), Color("e0b060")).bar(v(0.78, 0.6, -0.06), v(0.78, 0.6, 0.3), 0.03, INKY)
				m.bar(v(0.45, 1.0, 0.1), v(0.78, 0.62, 0.12), 0.09, SEA.lightened(0.12), 19, 0.1)
			else: # sunglasses, and nothing to do
				for x: float in [-0.17, 0.17]: m.soft(v(x, 1.37, 0.56), v(0.26, 0.17, 0.05), 0.05, INKY, 0, 0.05)
				m.bar(v(-0.08, 1.4, 0.58), v(0.08, 1.4, 0.58), 0.018, INKY)
		"x_tide": # it wants to go out. It wants to come in
			m.size = v(0.9, 0.8, 1.2)
			for i in 6: m.ball(v(sin(i * 1.3) * 0.16, 0.3 - i * 0.02, 0.4 - i * 0.24), v(0.36 - i * 0.03, 0.32 - i * 0.03, 0.26), SEA.lightened(i * 0.05), 19, 0.15, 6, 10)
			curl(m, v(0, 0.62, 0.42), 0.42)
			eyes(m, v(0, 0.52, 0.72), 0.12, 0.07)
			for i in 4: m.ball(v(cos(i * 2.1) * 0.3, 0.06, sin(i * 2.1) * 0.4), v(0.18, 0.09, 0.18), FOAM, 15, 0.3, 5, 8)
			m.cyl(v(0, 0.3, 0.38), 0.3, 0.3, 0.07, Color("d8483a"), 0, 0.1, 14).ball(v(0, 0.28, 0.72), v(0.06, 0.07, 0.03), GOLD, 0, 0.3)
		"x_feet": # yours, under a very big blanket
			m.size = v(10.0, 4.0, 5.0)
			for i in 2: m.ball(v(i * 5.0 - 2.5, 0.2, 0), v(2.1, 3.4 - i * 0.3, 1.9), Color("c86a3a").lightened(i * 0.1), 19, 0.06, 9, 14)
		"x_haul": # out of its pockets
			m.size = v(0.8, 0.7, 0.8)
			match n:
				0: m.at(v(0, 0.2, 0), v(0, 20, 78)).cyl(v(0, -0.4, 0), 0.16, 0.16, 0.6, Color("6ac090"), 0, 0.25).cyl(v(0, 0.2, 0), 0.14, 0.06, 0.18, Color("6ac090"), 0, 0.25).cyl(v(0, 0.36, 0), 0.06, 0.06, 0.1, TIMBER).cyl(v(0, -0.3, 0), 0.08, 0.08, 0.42, Color("f0e4c4"), 0, 0.3).at()
				1:
					m.bar(v(0, 0.12, 0), v(0, 1.0, 0.1), 0.07, Color("5a6470"), 1).bar(v(-0.3, 0.86, 0.1), v(0.3, 0.86, 0.1), 0.05, Color("5a6470"))
					for i in 6: m.bar(v(cos(PI + i * PI / 6) * 0.42, 0.44 + sin(PI + i * PI / 6) * 0.36, 0), v(cos(PI + (i + 1) * PI / 6) * 0.42, 0.44 + sin(PI + (i + 1) * PI / 6) * 0.36, 0), 0.06, Color("5a6470"), 1)
				2:
					for i in 5: m.bar(v(0, 0.1, 0), v(cos(i * TAU / 5) * 0.46, 0.08, sin(i * TAU / 5) * 0.46), 0.15, Color("ff8a5a"), 15, 0.15, 7, 0.05)
					eyes(m, v(0, 0.24, 0.06), 0.09, 0.05)
				_:
					m.soft(v(0, 0.3, 0), v(0.34, 0.6, 0.36), 0.12, Color("7a5a3a"), 1).soft(v(0, 0.12, 0.26), v(0.32, 0.24, 0.6), 0.1, Color("7a5a3a"), 1).box(v(0, 0.02, 0.18), v(0.36, 0.05, 0.8), INKY)
					m.ball(v(0, 0.66, 0), v(0.14, 0.1, 0.14), Color("ff7a5a"), 0, 0.15).ball(v(-0.05, 0.74, 0.08), v(0.03, 0.04, 0.03), INKY).ball(v(0.05, 0.74, 0.08), v(0.03, 0.04, 0.03), INKY)
		"x_curtain": # one side of a very big pair of them
			m.size = v(5.0, 12.0, 1.0)
			for i in 9: m.cyl(v(-2.2 + i * 0.55, 0.2, (i % 2) * 0.25), 0.42, 0.36, 11.4, Color("c8603a").darkened((i % 2) * 0.18), 15, 0.05, 8)
			m.soft(v(0, 3.4, 0.35), v(4.9 if n else 5.2, 0.5, 0.7), 0.2, GOLD, 0, 0.1)
		"x_window": # and what they're for
			m.size = v(12, 12, 0.8)
			m.box(v(0, 6.6, 0), v(12, 10, 0.3), Color("141a44"), 0, 0.35)
			for x: float in [-6, 0, 6]: m.box(v(x, 6.6, 0.1), v(0.4, 10.4, 0.5), Color("e8dcc0"), 1)
			for y: float in [1.6, 6.6, 11.6]: m.box(v(0, y, 0.1), v(12.4, 0.4, 0.5), Color("e8dcc0"), 1)
			for i in 26: m.ball(v(-5.6 + fmod(i * 3.7, 11.2), 2.2 + fmod(i * 2.9, 9.0), 0.2), v(0.06, 0.06, 0.03), WHITE, 0, 1.6, 4, 6)
		# ---------------------------------------------------------------- the second
		"x_moon": # in a dressing gown
			m.size = v(1.7, 2.4, 1.5)
			m.cyl(v(0, 0.12, 0), 0.62, 0.4, 0.85, Color("4a5aa0"), 15, 0.04, 14).bar(v(0, 0.96, 0.36), v(0, 0.2, 0.6), 0.035, GOLD)
			for x: float in [-0.24, 0.24]: m.soft(v(x, 0.1, 0.42), v(0.3, 0.2, 0.52), 0.09, Color("e8a0b0"), 15).ball(v(x, 0.22, 0.6), v(0.1, 0.09, 0.1), WHITE, 15)
			m.ball(v(0, 1.55, 0), v(0.82, 0.8, 0.8), Color("f0e4bc"), 15, 0.32, 12, 20)
			for q: Array in [[-0.5, 1.85, 0.5, 0.14], [0.5, 1.25, 0.52, 0.12], [0.3, 2.06, 0.46, 0.09], [-0.52, 1.2, 0.5, 0.1], [0.05, 1.05, 0.62, 0.08]]: m.ball(v(q[0], q[1], q[2]), v(q[3], q[3], q[3] * 0.6), Color("c0ae7c"), 0, 0.2)
			eyes(m, v(0, 1.62, 0.74), 0.24, 0.11 if n else 0.09)
			mouth(m, v(0, 1.34, 0.77), 0.15, INKY, 0.03 if n == 0 else 0.09)
			m.at(v(0.18, 2.28, 0), v(0, 0, -22)).cyl(v(0, 0, 0), 0.5, 0.05, 0.7, Color("4a5aa0"), 15, 0.05, 14).ball(v(0, 0.72, 0), v(0.13, 0.13, 0.13), WHITE, 15, 0.2).at().light(v(0, 0.7, 2.4), Color("fff0c8"), 2.0, 8.0)
		"x_sun": # off out. Always off out
			m.size = v(1.8, 2.5, 1.5)
			for i in 12: m.at(v(0, 1.5, -0.08), v(0, 0, i * 30)).cyl(v(0, 0.72, 0), 0.17, 0.02, 0.42 + (i % 2) * 0.16, Color("ff9a3a"), 0, 0.9, 6).at()
			m.ball(v(0, 1.5, 0), v(0.8, 0.8, 0.72), Color("ffc03a"), 0, 0.85, 12, 20)
			eyes(m, v(0, 1.6, 0.66), 0.23, 0.11)
			mouth(m, v(0, 1.3, 0.7), 0.17, Color("8a3a1a"), 0.1)
			for x: float in [-0.44, 0.44]: m.ball(v(x, 1.36, 0.58), v(0.13, 0.09, 0.05), Color("ff7a4a"), 0, 0.7)
			m.cyl(v(0, 0.1, 0), 0.5, 0.36, 0.7, Color("5a8a4a"), 16, 0.05, 14)
			for x: float in [-0.22, 0.22]: m.soft(v(x, 0.1, 0.36), v(0.28, 0.22, 0.5), 0.08, Color("6a4a30"), 1)
			m.cyl(v(0.72, 0.5, 0.2), 0.13, 0.13, 0.42, Color("c83a3a"), 0, 0.1).cyl(v(0.72, 0.92, 0.2), 0.1, 0.1, 0.12, Color("d8d8e0")).light(v(0, 1.6, 1.4), Color("ffc870"), 2.6, 9.0)
		"x_fridge": # with everything on the door that nobody's been in to say
			m.size = v(1.5, 2.6, 1.0)
			m.soft(v(0, 1.3, 0), v(1.45, 2.6, 0.95), 0.12, Color("9ad0c0"), 0, 0.05).box(v(0, 1.72, 0.49), v(1.4, 0.03, 0.02), INKY).bar(v(-0.55, 1.9, 0.54), v(-0.55, 2.3, 0.54), 0.03, Color("e0e0e8")).bar(v(-0.55, 1.1, 0.54), v(-0.55, 1.55, 0.54), 0.03, Color("e0e0e8"))
			for i in 9: m.at(v(-0.25 + (i % 3) * 0.3, 2.25 - (i / 3) * 0.52, 0.5), v(0, 0, sin(i * 5.0) * 12)).box(v(0, 0, 0), v(0.25, 0.3, 0.015), [Color("fff0a0"), Color("ffd0d8"), Color("d0e8ff")][i % 3], 0, 0.25).ball(v(0, 0.12, 0.02), v(0.03, 0.03, 0.02), Color("d8483a"), 0, 0.3).at()
		"x_note": # one more
			m.size = v(0.6, 0.6, 0.5)
			m.at(v(0, 0.28, 0), v(-28, 0, 4)).box(v(0, 0, 0), v(0.56, 0.6, 0.03), Color("fff0a0") if n % 2 == 0 else Color("d0e0ff"), 0, 0.35).at()
			for i in 4: m.at(v(0, 0.28, 0), v(-28, 0, 4)).box(v(-0.04, 0.17 - i * 0.11, 0.02), v(0.4 - (i % 2) * 0.1, 0.03, 0.01), Color("5a4a5a")).at()
		"x_scope": # they've all got the one idea
			m.size = v(1.8, 2.6, 1.8)
			for i in 3: m.bar(v(cos(i * TAU / 3 + 0.5) * 0.9, 0, sin(i * TAU / 3 + 0.5) * 0.9), v(0, 1.5, 0), 0.06, TIMBER, 1)
			m.at(v(0, 1.8, 0), v(58 if n == 0 else 96, 0, 0)).cyl(v(0, -1.0, 0), 0.13, 0.13, 0.7, GOLD, 0, 0.1).cyl(v(0, -0.35, 0), 0.24, 0.24, 1.1, Color("3a4a80"), 0, 0.08).cyl(v(0, 0.7, 0), 0.3, 0.34, 0.5, GOLD, 0, 0.1).cyl(v(0, 1.18, 0), 0.28, 0.28, 0.04, Color("a8e0ff"), 0, 0.7).at()
		"x_table": # laid for two
			m.size = v(2.6, 0.9, 1.6)
			m.cyl(v(0, 0, 0), 0.5, 0.2, 0.12, TIMBER, 1).cyl(v(0, 0.1, 0), 0.14, 0.14, 0.66, TIMBER, 1).cyl(v(0, 0.75, 0), 1.2, 1.2, 0.06, Color("f4ecdc"), 15, 0.06, 22)
			if n > 0:
				for x: float in [-0.66, 0.66]: m.cyl(v(x, 0.81, 0.1), 0.3, 0.33, 0.03, WHITE, 0, 0.2, 16).ball(v(x, 0.86, 0.1), v(0.16, 0.06, 0.16), Color("d8944a"), 15, 0.1).bar(v(x + 0.4, 0.83, -0.05), v(x + 0.4, 0.83, 0.3), 0.015, Color("d8d8e8"))
				m.cyl(v(0, 0.8, 0), 0.05, 0.05, 0.34, Color("f0e0c0"), 0, 0.2).ball(v(0, 1.22, 0), v(0.05, 0.1, 0.05), Color("ffc060"), 0, 2.2).light(v(0, 1.5, 0.4), Color("ffd090"), 1.6, 5.0)
		# ---------------------------------------------------------------- the third
		"x_winter": # trying to take up less room
			m.size = v(1.0, 2.6, 0.9)
			m.cyl(v(0, 0, 0), 0.58, 0.26, 1.7, Color("dfeaf6"), 15, 0.12, 14)
			for i in 9: m.at(v(cos(i * TAU / 9) * 0.5, 0.22, sin(i * TAU / 9) * 0.5), v(180, 0, 0)).cyl(v(0, 0, 0), 0.07, 0.01, 0.26 + (i % 3) * 0.05, ICE, 0, 0.5, 5).at()
			m.ball(v(0, 1.95, 0), v(0.31, 0.36, 0.3), Color("e8f0fa"), 15, 0.15, 9, 14)
			for i in 7: m.at(v(-0.24 + i * 0.08, 2.2, -0.04 + absf(i - 3) * -0.01), v(0, 0, 24 - i * 8)).cyl(v(0, 0, 0), 0.055, 0.01, 0.34 + (i % 2) * 0.16, ICE, 0, 0.6, 5).at()
			eyes(m, v(0, 2.0, 0.27), 0.12, 0.065)
			mouth(m, v(0, 1.82, 0.28), 0.08, Color("5a6a90"), 0.02 if n == 0 else 0.07)
			m.cyl(v(0, 1.58, 0), 0.34, 0.3, 0.17, Color("c8404a") if n else Color("8a98b0"), 16, 0.05, 14).soft(v(0.14, 1.3, 0.32), v(0.17, 0.62, 0.08), 0.04, Color("c8404a") if n else Color("8a98b0"), 16)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.26, 1.45, 0.05), v(x * 0.16, 1.02, 0.42), 0.075, Color("dfeaf6"), 15, 0.1).ball(v(x * 0.12, 1.0, 0.45), v(0.09, 0.09, 0.09), ICE, 0, 0.3)
		"x_ball": # of snow. It's got ideas about its size
			m.size = v(1.0, 1.0, 1.0)
			m.ball(v(0, 0, 0), v(0.5, 0.5, 0.5), Color("eef4fc"), 15, 0.14, 10, 16)
			for i in 8: m.ball(v(cos(i * 2.4) * 0.42, sin(i * 1.7) * 0.4, sin(i * 2.4) * 0.42), v(0.12, 0.12, 0.12), Color("dce8f6"), 15, 0.12, 5, 8)
		"x_pane": # somebody's nose is up against it
			m.size = v(2.4, 2.8, 0.6)
			m.box(v(0, 1.4, -0.1), v(2.4, 2.8, 0.2), Color("6a4a3a"), 1).box(v(0, 1.5, 0.02), v(1.9, 2.1, 0.06), Color("ffc870"), 0, 0.9)
			m.box(v(0, 1.5, 0.08), v(0.09, 2.1, 0.06), WHITE).box(v(0, 1.5, 0.08), v(1.9, 0.09, 0.06), WHITE).soft(v(0, 0.4, 0.2), v(2.3, 0.2, 0.5), 0.09, Color("eef4fc"), 15, 0.15)
			for i in 2 + n % 2:
				var x := -0.5 + i * (0.5 if n % 2 else 1.0)
				m.ball(v(x, 1.0, 0.1), v(0.26, 0.28, 0.12), [Color("e4b494"), Color("7a4e36"), Color("f0ccb8")][(i + n) % 3], 0, 0.3).ball(v(x, 0.98, 0.2), v(0.05, 0.04, 0.03), Color("ff9a8a"), 0, 0.3)
				eyes(m, v(x, 1.08, 0.2), 0.09, 0.045)
				m.ball(v(x, 1.24, 0.08), v(0.28, 0.16, 0.12), [Color("3a2820"), Color("c8602a"), Color("e0c060")][(i + n * 2) % 3], 15, 0.1)
			m.light(v(0, 1.5, 1.2), Color("ffc070"), 1.8, 6.0)
		"x_drift":
			m.size = v(3.0, 0.9, 2.2)
			for i in 6: m.ball(v(cos(i * 1.2) * 1.0, 0.1, sin(i * 1.2) * 0.6), v(0.95, 0.4 + (i % 3) * 0.14, 0.75), Color("eaf2fc"), 15, 0.1, 6, 12)
		"x_line": # a chair lift, for hands
			m.size = v(0.8, 5.0, 0.8)
			m.bar(v(0, 0, 0), v(0, 5.0, 0), 0.13, Color("8a3a34"), 1).bar(v(-1.1, 4.8, 0), v(1.1, 4.8, 0), 0.09, Color("8a3a34"), 1).ball(v(0, 5.1, 0), v(0.24, 0.16, 0.24), WHITE, 15, 0.1)
			for x: float in [-1.0, 1.0]: m.cyl(v(x, 4.85, 0), 0.16, 0.16, 0.08, GOLD)
		"x_chair": # that goes along it
			m.size = v(0.9, 1.6, 0.6)
			m.bar(v(0, 0, 0), v(0, 1.4, 0), 0.03, Color("5a5a6a")).box(v(0, 0, 0.1), v(0.9, 0.08, 0.5), TIMBER, 1).box(v(0, 0.3, -0.14), v(0.9, 0.5, 0.06), TIMBER, 1)
		# ---------------------------------------------------------------- and the last
		"x_rabbit": # it was a towel
			m.size = v(0.4, 0.5, 0.4)
			m.soft(v(0, 0.12, 0), v(0.34, 0.22, 0.4), 0.09, Color("fdf6ea"), 15, 0.12).ball(v(0, 0.3, 0.12), v(0.12, 0.12, 0.13), Color("fdf6ea"), 15, 0.12)
			for x: float in [-1.0, 1.0]: m.at(v(x * 0.06, 0.36, 0.08), v(-8, 0, -x * 12)).soft(v(0, 0.16, 0), v(0.08, 0.34, 0.06), 0.03, Color("fdf6ea"), 15, 0.12).soft(v(0, 0.16, 0.03), v(0.04, 0.26, 0.02), 0.01, Color("f0c0c0"), 15, 0.1).at().ball(v(x * 0.05, 0.33, 0.23), v(0.018, 0.022, 0.012), INKY)
			m.ball(v(0, 0.29, 0.25), v(0.02, 0.015, 0.012), Color("e08a90")).ball(v(0, 0.14, -0.22), v(0.07, 0.07, 0.06), WHITE, 15, 0.15)
		"x_little": # a house about as high as your knee, with somebody in
			m.size = v(1.0, 1.4, 0.9)
			var w: Color = [Color("e8c088"), Color("d8944a"), Color("c8705a"), Color("a8b888"), Color("e0b070")][n % 5]
			var tall := 0.8 + (n % 4) * 0.34
			m.box(v(0, tall / 2, 0), v(0.9, tall, 0.8), w, 2 if n % 2 else 13, 0.05).gable(v(0, tall, 0), v(1.06, 0.4, 0.96), Color("8a3a34").darkened((n % 3) * 0.12))
			for y in int(tall / 0.36): for x: float in [-0.24, 0.24]: m.box(v(x, 0.3 + y * 0.36, 0.41), v(0.18, 0.18, 0.03), Color("ffd880"), 0, 1.3).box(v(0.46, 0.3 + y * 0.36, x), v(0.03, 0.18, 0.18), Color("ffd880"), 0, 1.3)
		"x_seam": # the edge of a blanket, going by
			var w: float = o.get("w", 8.0)
			for i in int(w / 0.8): m.at(v(-w / 2 + 0.4 + i * 0.8, 0.06, 0), v(0, 28, 0)).soft(v(0, 0, 0), v(0.5, 0.08, 0.1), 0.03, Color("fff0d0"), 0, 0.15).at()
		"x_streetbed": # there's always one more
			m.size = v(1.4, 0.8, 2.1)
			for x: float in [-0.6, 0.6]: for z: float in [-0.95, 0.95]: m.cyl(v(x, 0, z), 0.04, 0.04, 0.9 if z < 0 else 0.6, GOLD)
			m.bar(v(-0.6, 0.86, -0.95), v(0.6, 0.86, -0.95), 0.035, GOLD).bar(v(-0.6, 0.58, 0.95), v(0.6, 0.58, 0.95), 0.035, GOLD).soft(v(0, 0.36, 0), v(1.2, 0.24, 1.86), 0.09, WHITE, 15, 0.05)
			if n: m.soft(v(0, 0.44, 0.28), v(1.28, 0.22, 1.3), 0.09, c, 16, 0.06).soft(v(0, 0.55, -0.66), v(0.8, 0.16, 0.42), 0.07, WHITE, 15, 0.08)
			else:
				for i in 5: m.at(v(-0.3 + (i % 3) * 0.3, 0.5 + (i % 2) * 0.08, 0.5 - i * 0.24), v(i * 9, i * 50, 12)).soft(v(0, 0, 0), v(0.66, 0.14, 0.5), 0.06, c.darkened(0.06 * (i % 3)), 16, 0.04).at()
		"x_list": # what there is to do. It's only short today
			m.size = v(1.0, 1.7, 0.7)
			m.at(v(0, 0.2, 0), v(-6, 0, 0)).box(v(0, 0.75, 0), v(0.8, 1.5, 0.05), Color("fff8e4"), 0, 0.3).cyl(v(-0.44, 1.5, 0), 0.1, 0.1, 0.02, GOLD)
			for i in 5: m.box(v(0.06, 0.72 - i * 0.14, 0.035), v(0.5 - (i % 2) * 0.12, 0.035, 0.01), Color("6a6a90")).box(v(-0.3, 0.72 - i * 0.14, 0.035), v(0.07, 0.07, 0.01), Color("d8483a"))
			m.at().at(v(-0.42, 1.72, 0), v(0, 0, -90)).cyl(v(0, 0, 0), 0.11, 0.11, 0.84, Color("f0e4c4"), 0, 0.2).at()
			eyes(m, v(0, 1.32, -0.08), 0.15, 0.08)
			mouth(m, v(0, 1.08, -0.02), 0.11, INKY, 0.03 if n == 0 else 0.08)
			for x: float in [-0.2, 0.2]: m.cyl(v(x, 0, 0.03), 0.05, 0.05, 0.24, Color("3a3a5a")).ball(v(x, 0.05, 0.1), v(0.09, 0.06, 0.14), Color("3a3a5a"))
			if n: # it had some more of itself behind its back
				for i in 22:
					var z := -0.3 - i * 0.42
					m.at(v(sin(i * 0.55) * 1.3, 0.05 + absf(sin(i * 0.9)) * 0.1, z), v(-90 + sin(i * 1.8) * 9, cos(i * 0.55) * 38, 0)).box(v(0, 0, 0), v(0.8, 0.5, 0.03), Color("fff8e4"), 0, 0.3).box(v(0.05, 0.08, 0.02), v(0.5, 0.04, 0.01), Color("6a6a90")).box(v(0.05, -0.1, 0.02), v(0.4, 0.04, 0.01), Color("6a6a90")).at()
		"x_hanger": # for your own door
			m.size = v(0.5, 0.9, 0.15)
			m.ball(v(0, 0.8, 0.05), v(0.03, 0.03, 0.05), GOLD)
			if n: m.box(v(0, 0.36, 0.05), v(0.42, 0.72, 0.03), Color("c8404a"), 0, 0.3).cyl(v(0, 0.74, 0.05), 0.1, 0.1, 0.02, Color("c8404a")).say(v(0, 0.52, 0.08), v(0, 0, 0), "DO NOT", 0.13, WHITE).say(v(0, 0.34, 0.08), v(0, 0, 0), "DISTURB", 0.11, WHITE)
		"x_rota": # it goes back a long way
			m.size = v(1.0, 1.2, 0.12)
			m.box(v(0, 0.6, 0.02), v(0.96, 1.2, 0.05), TIMBER, 1).box(v(0, 0.58, 0.06), v(0.8, 1.04, 0.02), Color("fff8e4"), 0, 0.35).box(v(0, 1.0, 0.08), v(0.66, 0.08, 0.01), Color("c8404a"))
			for i in 9: m.box(v(-0.2, 0.9 - i * 0.09, 0.08), v(0.22, 0.03, 0.01), Color("6a6a90")).box(v(0.14, 0.9 - i * 0.09, 0.08), v(0.3 - (i * 7 % 4) * 0.04, 0.03, 0.01), Color("4a6a5a"))
		"x_star": # out of one of the boxes
			m.size = v(0.6, 0.6, 0.6)
			for i in 5: m.bar(v(0, 0.3, 0), v(sin(i * TAU / 5) * 0.32, 0.3 + cos(i * TAU / 5) * 0.32, 0), 0.12, Color("ffe08a"), 0, 1.0, 6, 0.02)
			m.ball(v(0, 0.3, 0), v(0.17, 0.17, 0.1), Color("fff0b0"), 0, 1.2).ball(v(-0.05, 0.33, 0.1), v(0.02, 0.03, 0.02), INKY).ball(v(0.05, 0.33, 0.1), v(0.02, 0.03, 0.02), INKY)
		_: return false
	return true
