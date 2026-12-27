class_name MotelProps
extends Dreamy4
## What the motel gets when it's mended, who comes to stay in the cabins, and what they dream about.

const TIMBER := Color("8a6242")
const BRONZE := Color("5a8a78")


static func mouth(m: Kit.Mesher, p: Vector3, wide: float, c := Color("6a2a2a"), smile := 0.06) -> void:
	for i in 6:
		var a := (i / 6.0 - 0.5) * 2.0
		var b := ((i + 1) / 6.0 - 0.5) * 2.0
		m.bar(p + v(a * wide, a * a * smile, 0), p + v(b * wide, b * b * smile, 0), 0.022, c, 0, 0, 5)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("m_"): return false
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	var g: float = o.get("g", 0.0)
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---------------------------------------------------------------- mending
		"m_list": # Walt's list, on a bit of door
			m.size = v(1.5, 1.8, 0.4)
			for x: float in [-0.6, 0.6]: m.bar(v(x, 0, -0.1), v(x, 1.75, 0), 0.05, TIMBER, 1)
			m.at(v(0, 1.15, 0.05), v(-6, 0, 0)).box(v(0, 0, 0), v(1.5, 1.15, 0.07), Color("2a7a72"), 1).box(v(0, 0, 0.045), v(1.25, 0.95, 0.02), Color("f0e6d0"))
			for i in 6: m.box(v(-0.05 - (i % 3) * 0.05, 0.36 - i * 0.14, 0.06), v(0.8 - (i % 3) * 0.1, 0.035, 0.01), Color("5a4a5a")).box(v(-0.54, 0.36 - i * 0.14, 0.06), v(0.07, 0.07, 0.01), Color("c83a3a") if i % 2 else Color("3a9a6a"))
			m.at()
			m.cyl(v(0.62, 0, 0.35), 0.14, 0.17, 0.3, Color("b8bcc0")).cyl(v(0.62, 0.29, 0.35), 0.15, 0.15, 0.02, Color("e8a0a8"))
		"m_boards": # across a door that's not been opened since 1974
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, TIMBER)
			for q: Array in [[0.5, 6], [1.05, -9], [1.62, 4]]: m.at(v(0, q[0], 0.1), v(0, 0, q[1])).box(v(0, 0, 0), v(1.7, 0.2, 0.07), Color("a08058").darkened(absf(q[1]) * 0.02), 1).ball(v(-0.7, 0, 0.05), v(0.03, 0.03, 0.02), INKY).ball(v(0.7, 0, 0.05), v(0.03, 0.03, 0.02), INKY).at()
			for q: Array in [[-1.7, 1.3, 20], [-1.7, 1.45, -24]]: m.at(v(q[0], q[1], 0.1), v(0, 0, q[2])).box(v(0, 0, 0), v(1.2, 0.17, 0.06), Color("8a7050"), 1).at()
		"m_weeds":
			for i in 16: m.bar(v(sin(i * 2.4) * 0.09 * i, 0, cos(i * 2.4) * 0.05 * i), v(sin(i * 2.4) * 0.11 * i, 0.3 + (i * 7 % 5) * 0.12, cos(i * 2.4) * 0.07 * i), 0.03, Color("8a8a4a").lerp(Color("6a7a3a"), (i % 4) / 4.0), 0, 0, 4, 0.006)
		"m_porch": # what a cabin gets: a step, a lamp, a number and somewhere to sit
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, TIMBER)
			m.box(v(0, 0.05, 0.55), v(2.6, 0.1, 1.0), Color("9a7450"), 1)
			m.box(v(0, 2.32, 0.5), v(2.7, 0.08, 1.15), c.darkened(0.25), 3)
			for x: float in [-1.25, 1.25]: m.box(v(x, 1.2, 0.98), v(0.1, 2.25, 0.1), Color("f0e4c8"))
			m.box(v(0.96, 1.26, 0.06), v(0.4, 0.4, 0.05), Color("2a2430")).say(v(0.96, 1.26, 0.1), v(0, 0, 0), str(o.get("t", "ABCD"[n % 4])), 0.36, Color("ffe6a0"), "title")
			m.cyl(v(-0.75, 1.7, 0.18), 0.09, 0.12, 0.22, Color("ffdc90"), 0, 0.1 if o.get("off", false) else 1.9, 8)
			if not o.get("off", false): m.light(v(-0.6, 1.7, 0.9), Color("ffc880"), 1.7, 5.5)
			for i in 0 if o.has("t") else 7: m.ball(v(-1.2 + i * 0.4, 2.2, 1.06), v(0.05, 0.06, 0.05), hue(i * 0.17, 0.4), 0, 1.8, 5, 6)
		"m_winbox":
			m.box(v(0, 0.85, 0.16), v(1.8, 0.2, 0.24), c, 1)
			for i in 12:
				var x := -0.8 + i * 0.145
				m.bar(v(x, 0.92, 0.16), v(x + sin(i * 3.0) * 0.05, 1.1 + (i % 3) * 0.06, 0.2), 0.012, Color("4f8a4a"), 0, 0, 4).ball(v(x + sin(i * 3.0) * 0.05, 1.13 + (i % 3) * 0.06, 0.2), v(0.07, 0.06, 0.06), hue(0.9 + (i % 4) * 0.09, 0.55), 0, 0.15, 5, 6)
		"m_some": # there's always a bit of room now
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, INKY)
			m.box(v(-0.2, 2.35, 0), v(2.9, 0.62, 0.28), INKY).say(v(-0.2, 2.35, 0.16), v(0, 0, 0), "SOME VACANCY", 0.38, Color("ff8ab0"), "neon")
			for i in 11: m.ball(v(-1.6 + i * 0.28, 2.7, 0.14), v(0.05, 0.05, 0.04), GOLD, 0, 1.9, 4, 6).ball(v(-1.6 + i * 0.28, 2.0, 0.14), v(0.05, 0.05, 0.04), GOLD, 0, 1.9, 4, 6)
			m.light(v(-0.2, 2.3, 1.4), Color("ff8ab0"), 2.0, 7.0)
		"m_bed_tall": # flowers that heard about the place
			m.size = v(0, 0, 0)
			var w: float = o.get("w", 3.0)
			m.box(v(0, 0.08, 0), v(w, 0.16, 0.6), Color("6a4c36"), 12)
			for i in int(w * 6):
				var x := -w / 2 + 0.12 + i / 6.0
				var h := 0.45 + (i * 7 % 5) * 0.16
				var z := sin(i * 5.1) * 0.18
				var q := hue(0.86 + (i * 3 % 7) * 0.05, 0.55)
				m.bar(v(x, 0.12, z), v(x + sin(i * 2.0) * 0.08, h, z), 0.02, Color("4a8a4a"), 0, 0, 4)
				for k in 5: m.ball(v(x + sin(i * 2.0) * 0.08 + cos(k * TAU / 5) * 0.08, h, z + 0.03 + sin(k * TAU / 5) * 0.08), v(0.065, 0.04, 0.065), q, 0, 0.25, 4, 6)
				m.ball(v(x + sin(i * 2.0) * 0.08, h + 0.03, z + 0.03), v(0.045, 0.045, 0.045), GOLD, 0, 0.8, 4, 6)
		"m_poolside": # goes round the pool once it's been scrubbed. 9 by 5
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, WHITE)
			for i in 26:
				for z: float in [-2.68, 2.68]: m.box(v(-4.6 + i * 0.368, 0.12, z), v(0.34, 0.05, 0.3), [Color("f0eadc"), Color("ff8a7a"), Color("3aa098")][i % 3])
			for i in 14:
				for x: float in [-4.68, 4.68]: m.box(v(x, 0.12, -2.4 + i * 0.37), v(0.3, 0.05, 0.34), [Color("f0eadc"), Color("ff8a7a"), Color("3aa098")][i % 3])
			for q: Array in [[-3.4, 0], [0, 0], [3.4, 0]]: m.ball(v(q[0], 0.1, q[1]), v(0.5, 0.05, 0.5), Color("b0fff0"), 0, 1.2, 5, 12).light(v(q[0], 0.7, q[1]), Color("70f0e0"), 1.5, 5.5)
			ring(m, v(-2.0, 0.26, 1.1), 0.42, 0.15, Color("ff9ac0"), 0.1, 14, true)
			m.soft(v(1.0, 0.24, 1.6), v(1.9, 0.2, 0.8), 0.1, Color("ffd060"), 8, 0.1).soft(v(1.75, 0.36, 1.6), v(0.4, 0.16, 0.7), 0.08, Color("fff0b0"))
		"m_parasol":
			if o.get("shut", 0): # lying down, with its strap done up
				m.size = v(2.6, 0.5, 0.5)
				m.bar(v(-1.3, 0.16, 0), v(1.2, 0.16, 0), 0.035, Color("e8e0d0"))
				for i in 4: m.bar(v(-0.1 + i * 0.3, 0.18, 0), v(0.2 + i * 0.3, 0.18, 0), 0.17 - i * 0.03, c if i % 2 else WHITE, 15)
				return true
			m.size = v(0.5, 2.4, 0.5)
			m.cyl(v(0, 0, 0), 0.26, 0.26, 0.1, Color("d0c8b8")).cyl(v(0, 0, 0), 0.035, 0.035, 2.3, Color("e8e0d0"))
			for i in 10:
				var a := i * TAU / 10; var b := (i + 1) * TAU / 10
				m.quad(v(0, 2.6, 0), v(cos(a) * 1.3, 2.05, sin(a) * 1.3), v(cos(b) * 1.3, 2.05, sin(b) * 1.3), v(0, 2.6, 0), c if i % 2 else WHITE, 15)
				m.quad(v(0, 2.56, 0), v(cos(b) * 1.3, 2.03, sin(b) * 1.3), v(cos(a) * 1.3, 2.03, sin(a) * 1.3), v(0, 2.56, 0), c.darkened(0.3), 15)
		"m_board": # for going off
			m.size = v(1.0, 2.6, 1.0)
			for x: float in [-0.35, 0.35]:
				m.bar(v(x, 0, 0), v(x, 3.3, 0), 0.05, Color("d8dce0"))
				m.bar(v(x, 0, -0.9), v(x, 2.4, -0.1), 0.05, Color("d8dce0"))
			for i in 7: m.bar(v(-0.35, 0.3 + i * 0.33, -0.86 + i * 0.12), v(0.35, 0.3 + i * 0.33, -0.86 + i * 0.12), 0.035, Color("d8dce0"))
			m.box(v(0, 2.5, 1.0), v(0.66, 0.09, 3.0), Color("3aa098")).box(v(0, 2.56, 1.0), v(0.5, 0.02, 2.8), WHITE, 12)
			for z: float in [-0.3, 0.7]: m.bar(v(-0.35, 3.25, z * 0.6), v(-0.35, 3.2, z), 0.04, Color("d8dce0")).bar(v(0.35, 3.25, z * 0.6), v(0.35, 3.2, z), 0.04, Color("d8dce0"))
			m.ball(v(0, 2.75, 2.3), v(0.14, 0.1, 0.18), Color("f0c83a")).ball(v(0, 2.88, 2.4), v(0.08, 0.08, 0.08), Color("f0c83a")).ball(v(0, 2.87, 2.5), v(0.05, 0.02, 0.05), Color("e0803a")) # a duck. It hasn't decided
		"m_pies": # a glass case with a week in it
			m.size = v(1.6, 1.9, 0.7)
			m.box(v(0, 0.45, 0), v(1.6, 0.9, 0.7), Color("c83a3a"), 17).box(v(0, 1.95, 0), v(1.64, 0.1, 0.74), Color("d8dce0"))
			for x: float in [-0.78, 0.78]: m.box(v(x, 1.42, 0), v(0.05, 1.0, 0.66), Color("d8dce0"))
			for j in 2:
				m.box(v(0, 1.0 + j * 0.45, 0), v(1.5, 0.03, 0.6), Color("b0d8e0"), 0, 0.2)
				for i in 3: m.cyl(v(-0.48 + i * 0.48, 1.02 + j * 0.45, 0.05), 0.15, 0.2, 0.1, Color("d8a050"), 0, 0.1, 12).ball(v(-0.48 + i * 0.48, 1.12 + j * 0.45, 0.05), v(0.18, 0.07, 0.18), [Color("ff8a9a"), Color("ffe08a"), Color("a0d8ff"), Color("fff4e8"), Color("c8a0ff"), Color("ffb070")][i + j * 3], 0, 0.35, 5, 10)
			m.light(v(0, 1.7, 0.6), Color("fff0d0"), 1.2, 4.0)
		"m_fire": # a ring of stones, and something to sit on
			m.size = v(1.3, 0.6, 1.3)
			for i in 12: m.ball(v(cos(i * TAU / 12) * 0.72, 0.1, sin(i * TAU / 12) * 0.72), v(0.2, 0.16, 0.17), Color("8a8078").darkened((i % 3) * 0.1), 14)
			for i in 5: m.bar(v(cos(i * TAU / 5) * 0.5, 0.08, sin(i * TAU / 5) * 0.5), v(-cos(i * TAU / 5) * 0.06, 0.55, -sin(i * TAU / 5) * 0.06), 0.075, Color("5a3a24"), 1)
			if n:
				for i in 11:
					var a := i * 2.4
					m.bar(v(cos(a) * 0.2, 0.2, sin(a) * 0.2), v(cos(a) * 0.1, 0.8 + (i % 4) * 0.22, sin(a) * 0.1), 0.17, [Color("ff7a2a"), Color("ffb03a"), Color("ff5a3a")][i % 3], 0, 1.8, 5, 0.01)
				m.light(v(0, 1.4, 0), Color("ff9a50"), 3.6, 13.0)
		"m_log":
			m.size = v(2.0, 0.5, 0.5)
			m.at(v(-1.0, 0.25, 0), v(0, 0, -90)).cyl(v(0, 0, 0), 0.25, 0.23, 2.0, Color("7a5238"), 1, 0, 9).at().ball(v(1.0, 0.25, 0), v(0.03, 0.2, 0.2), Color("d8b080"))
		"m_guests": # everybody who's ever come back
			m.size = v(1.6, 1.6, 0.1)
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, TIMBER)
			m.box(v(0, 1.5, 0), v(1.7, 1.1, 0.06), Color("5a3626"), 1).box(v(0, 1.5, 0.03), v(1.56, 0.96, 0.04), Color("c8985a"), 12)
			for i in 15: m.at(v(-0.6 + (i % 5) * 0.3, 1.8 - (i / 5) * 0.3, 0.06), v(0, 0, (i * 37) % 17 - 8)).box(v(0, 0, 0), v(0.22, 0.24, 0.01), WHITE).box(v(0, 0.02, 0.008), v(0.17, 0.15, 0.01), hue(i * 0.13, 0.35, 0.7)).ball(v(0, 0.13, 0.02), v(0.02, 0.02, 0.02), Color("c83a3a"), 0, 0.3).at()
		# ---------------------------------------------------------------- what the regulars leave
		"m_griddle":
			m.size = v(2.0, 1.0, 1.0)
			m.box(v(0, 0.72, 0), v(2.0, 0.08, 1.0), TIMBER, 1)
			for x: float in [-0.85, 0.85]: m.bar(v(x, 0, 0.4), v(x, 0.7, -0.3), 0.05, TIMBER).bar(v(x, 0, -0.4), v(x, 0.7, 0.3), 0.05, TIMBER)
			m.box(v(0.35, 0.82, 0), v(0.9, 0.12, 0.7), INKY).cyl(v(0.2, 0.88, 0.1), 0.2, 0.2, 0.04, Color("d89a4a"), 0, 0, 12).cyl(v(0.6, 0.88, -0.1), 0.17, 0.17, 0.04, Color("e0a858"), 0, 0, 12)
			for i in 5: m.cyl(v(-0.55, 0.78 + i * 0.05, 0), 0.23, 0.23, 0.045, Color("d89a4a").lightened(i * 0.03), 0, 0, 12)
			m.box(v(0, 1.35, -0.55), v(1.8, 0.45, 0.05), Color("c83a2a")).say(v(0, 1.35, -0.51), v(0, 0, 0), "SUNDAYS", 0.36, WHITE, "title").bar(v(-0.8, 0.7, -0.5), v(-0.8, 1.2, -0.55), 0.03, TIMBER).bar(v(0.8, 0.7, -0.5), v(0.8, 1.2, -0.55), 0.03, TIMBER)
		"m_dogbed":
			m.size = v(1.1, 0.4, 0.8)
			m.soft(v(0, 0.15, 0), v(1.2, 0.3, 0.9), 0.15, Color("8a4a5a"), 16).soft(v(0, 0.26, 0.02), v(0.9, 0.14, 0.6), 0.07, Color("f0dcc0"), 15)
			m.ball(v(0.3, 0.42, 0.1), v(0.13, 0.13, 0.13), Color("d8e84a"), 15, 0.15).box(v(0, 0.16, 0.47), v(0.5, 0.16, 0.02), WHITE).say(v(0, 0.16, 0.49), v(0, 0, 0), "BISCUIT + 1", 0.1, INKY)
		"m_scope":
			m.size = v(0.9, 1.8, 0.9)
			for i in 3: m.bar(v(cos(i * TAU / 3) * 0.6, 0, sin(i * TAU / 3) * 0.6), v(0, 1.25, 0), 0.04, TIMBER, 1)
			m.at(v(0, 1.4, 0), v(0, 30, 38)).cyl(v(0, -0.7, 0), 0.09, 0.09, 0.5, Color("c8962a"), 0, 0.1).cyl(v(0, -0.25, 0), 0.14, 0.14, 0.9, Color("e8d8b0"), 0, 0.08).cyl(v(0, 0.65, 0), 0.18, 0.2, 0.3, Color("c8962a"), 0, 0.15).at()
			for i in 5: m.ball(v(sin(i * 2.4) * 0.6, 2.4 + (i % 3) * 0.25, cos(i * 2.4) * 0.4), v(0.05, 0.05, 0.05), Color("fff0b0"), 0, 1.9, 4, 6)
		"m_bench2":
			m.size = v(2.0, 1.0, 0.6)
			for i in 3: m.box(v(0, 0.48, -0.16 + i * 0.16), v(2.0, 0.05, 0.13), Color("c03a3a"), 1)
			for i in 2: m.box(v(0, 0.72 + i * 0.2, -0.28), v(2.0, 0.15, 0.05), Color("c03a3a"), 1)
			for x: float in [-0.8, 0.8]: m.box(v(x, 0.24, 0), v(0.08, 0.48, 0.5), INKY).box(v(x, 0.7, -0.31), v(0.08, 0.6, 0.05), INKY)
			m.box(v(0, 0.9, -0.24), v(0.42, 0.1, 0.02), GOLD, 0, 0.5).soft(v(-0.7, 0.6, 0.02), v(0.32, 0.24, 0.3), 0.05, Color("5a3a2a"))
		"m_payphone": # on a post, under a small roof, like a bird table for one bird
			m.size = v(0.8, 2.3, 0.7)
			m.cyl(v(0, 0.02, 0), 0.34, 0.28, 0.08, Color("8a8a94")).bar(v(0, 0, -0.1), v(0, 1.0, -0.1), 0.07, Color("9aa0a8"))
			m.soft(v(0, 1.45, -0.22), v(0.84, 1.1, 0.1), 0.04, Color("2a7a72"))
			for x: float in [-0.4, 0.4]: m.soft(v(x, 1.5, 0.02), v(0.06, 1.0, 0.5), 0.03, Color("7ac0b8"))
			m.soft(v(0, 2.08, 0.02), v(0.96, 0.24, 0.66), 0.06, Color("c86a3a")).say(v(0, 2.08, 0.36), v(0, 0, 0), "TELEPHONE", 0.13, Color("fff0d0"))
			m.soft(v(0.04, 1.42, -0.1), v(0.42, 0.62, 0.2), 0.04, Color("32323c")).box(v(0.1, 1.44, 0.01), v(0.2, 0.24, 0.02), Color("c8ccd4")).box(v(0.1, 1.66, 0.01), v(0.2, 0.06, 0.02), Color("ffe8a0"), 0, 1.0)
			for i in 9: m.box(v(0.04 + (i % 3) * 0.06, 1.5 - (i / 3) * 0.07, 0.025), v(0.04, 0.045, 0.02), Color("5a5a66"))
			m.bar(v(-0.11, 1.6, 0.05), v(-0.11, 1.28, 0.05), 0.035, Color("1c1c24")).ball(v(-0.11, 1.61, 0.07), v(0.06, 0.05, 0.06), Color("1c1c24")).ball(v(-0.11, 1.27, 0.07), v(0.06, 0.05, 0.06), Color("1c1c24"))
			m.light(v(0, 1.95, 0.25), Color("ffe0a0"), 1.3, 3.6)
		"m_box": # it only rings when somebody means it
			m.size = v(1.0, 2.4, 1.0)
			m.box(v(0, 0.06, 0), v(1.05, 0.12, 1.05), INKY).box(v(0, 2.4, 0), v(1.1, 0.26, 1.1), Color("c02a2a")).box(v(0, 2.38, 0.56), v(0.8, 0.15, 0.02), Color("fff0d0"), 0, 1.2).say(v(0, 2.38, 0.575), v(0, 0, 0), "JUST TO SAY HELLO", 0.095, INKY)
			for x: float in [-0.48, 0.48]:
				for z: float in [-0.48, 0.48]: m.box(v(x, 1.2, z), v(0.09, 2.3, 0.09), Color("c02a2a"))
			for y: float in [0.6, 1.1, 1.6]: m.box(v(-0.48, y, 0), v(0.05, 0.05, 0.9), Color("c02a2a")).box(v(0, y, -0.48), v(0.9, 0.05, 0.05), Color("c02a2a"))
			m.box(v(0, 1.2, -0.36), v(0.4, 0.6, 0.18), INKY).bar(v(-0.13, 1.4, -0.22), v(-0.13, 1.1, -0.22), 0.05, Color("3a3a44")).light(v(0, 2.0, 0.3), Color("ffe0a0"), 1.7, 5.0)
		"m_boards2": # a stage, about the size of a rug
			m.size = v(3.0, 0.4, 2.0)
			m.box(v(0, 0.16, 0), v(3.0, 0.32, 2.0), Color("8a5a34"), 1)
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 1.45, 0.3, -0.9), v(x * 1.45, 2.8, -0.9), 0.05, TIMBER)
				for i in 4: m.cyl(v(x * (1.3 - i * 0.17), 0.32, -0.88 + (i % 2) * 0.06), 0.13, 0.06, 2.35, Color("a01c30"), 15, 0.08, 8)
			m.bar(v(-1.5, 2.75, -0.9), v(1.5, 2.75, -0.9), 0.05, GOLD)
			for i in 7: m.ball(v(-1.2 + i * 0.4, 0.38, 0.92), v(0.09, 0.08, 0.06), GOLD, 0, 1.8, 5, 7)
			m.light(v(0, 0.9, 1.0), Color("ffd080"), 2.0, 6.0)
		"m_lane": # slow
			m.size = v(0.9, 1.6, 0.2)
			m.bar(v(0, 0, 0), v(0, 1.0, 0), 0.05, Color("d8dce0")).soft(v(0, 1.35, 0), v(1.3, 0.8, 0.08), 0.1, Color("3a6ab0")).say(v(0, 1.48, 0.06), v(0, 0, 0), "SLOW LANE", 0.22, WHITE).say(v(0, 1.2, 0.06), v(0, 0, 0), "SAY HELLO", 0.17, Color("ffe08a"))
		"m_jokes":
			m.size = v(1.0, 1.4, 0.6)
			for z: float in [-1.0, 1.0]: m.at(v(0, 0.7, z * 0.2), v(-z * 14, 0, 0)).box(v(0, 0, 0), v(1.0, 1.4, 0.06), TIMBER, 1).box(v(0, 0.03, z * 0.035), v(0.84, 1.16, 0.02), Color("243a34")).at()
			m.at(v(0, 0.7, 0.2), v(-14, 0, 0)).say(v(0, 0.42, 0.06), v(0, 0, 0), "JOKE OF THE DAY", 0.12, Color("ff9ac8"), "hand").say(v(0, 0.12, 0.06), v(0, 0, 0), "(it's not\nmy fault)", 0.14, WHITE, "hand").at()
		"m_halfway":
			m.size = v(0.4, 2.2, 0.4)
			m.bar(v(0, 0, 0), v(0, 2.3, 0), 0.07, TIMBER, 1)
			m.at(v(0.35, 1.95, 0.05), v(0, 0, 4)).box(v(0, 0, 0), v(1.3, 0.3, 0.06), Color("e8d8b0"), 1).say(v(0, 0, 0.04), v(0, 0, 0), "THE TOP", 0.2, INKY).at()
			m.at(v(-0.3, 1.5, 0.05), v(0, 0, -3)).box(v(0, 0, 0), v(1.4, 0.36, 0.06), Color("e07a4a"), 1).say(v(0, 0, 0.04), v(0, 0, 0), "HALFWAY", 0.24, WHITE).at()
			m.box(v(0, 0.9, 0.12), v(0.42, 0.3, 0.12), Color("8a3a3a")).box(v(0, 0.9, 0.19), v(0.36, 0.24, 0.02), WHITE)
		"m_praise":
			m.size = v(0.7, 1.4, 0.5)
			m.box(v(0, 0.45, 0), v(0.12, 0.9, 0.12), TIMBER).soft(v(0, 1.15, 0), v(0.72, 0.62, 0.42), 0.06, Color("3a6a9a")).box(v(0, 1.32, 0.2), v(0.44, 0.05, 0.04), INKY)
			m.say(v(0, 1.14, 0.22), v(0, 0, 0), "COMPLAINTS", 0.1, WHITE).bar(v(-0.3, 1.14, 0.225), v(0.3, 1.15, 0.225), 0.014, Color("ff5a5a"), 0, 0.6, 4).say(v(0, 0.99, 0.22), v(0, 0, 0), "praise", 0.16, GOLD, "hand")
		"m_lamb":
			m.size = v(0.8, 0.8, 0.6)
			for i in 9: m.ball(v(cos(i * 2.4) * 0.22, 0.46 + sin(i * 1.3) * 0.1, sin(i * 2.4) * 0.17), v(0.2, 0.18, 0.18), [Color("e07a9a"), Color("ffe0a0"), Color("7ab0d8")][i % 3], 15, 0.1, 5, 8) # it's a jumper
			for x: float in [-0.18, 0.18]:
				for z: float in [-0.1, 0.1]: m.bar(v(x, 0.34, z), v(x, 0, z), 0.045, INKY)
			var h := v(0, 0.78, 0.26)
			m.ball(h, v(0.16, 0.19, 0.17), Color("3a3440")).ball(h + v(0, 0.16, -0.04), v(0.13, 0.09, 0.12), WHITE, 15, 0.12)
			for x: float in [-1.0, 1.0]: m.ball(h + v(x * 0.2, 0.05, -0.03), v(0.11, 0.05, 0.06), Color("4a4450"))
			eyes(m, h + v(0, 0.03, 0.14), 0.07, 0.05)
		"m_review":
			m.size = v(1.0, 1.0, 0.1)
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, GOLD)
			m.box(v(0, 1.6, 0), v(0.9, 1.0, 0.06), GOLD, 0, 0.15).box(v(0, 1.6, 0.035), v(0.76, 0.86, 0.02), Color("fff8e8"))
			for i in 5: m.ball(v(-0.24 + i * 0.12, 1.9, 0.05), v(0.045, 0.045, 0.02), Color("e8a020"), 0, 0.9, 4, 6)
			for i in 6: m.box(v(0, 1.75 - i * 0.09, 0.05), v(0.56 - (i % 3) * 0.08, 0.025, 0.01), Color("8a7a8a"))
		# ---------------------------------------------------------------- who's in the cabins
		"m_lighthouse":
			m.size = v(1.2, 3, 1.2)
			var lit: bool = o.get("lit", 1)
			m.cyl(v(0, 0.12, 0), 0.62, 0.42, 1.8, WHITE, 0, 0.05, 16)
			for i in 3: m.cyl(v(0, 0.35 + i * 0.6, 0), 0.6 - i * 0.065, 0.565 - i * 0.065, 0.3, Color("d83a3a"), 0, 0.05, 16)
			m.cyl(v(0, 1.92, 0), 0.56, 0.56, 0.08, INKY, 0, 0, 16).cyl(v(0, 2.0, 0), 0.34, 0.34, 0.56, GOLD if lit else Color("5a5a70"), 0, 1.6 if lit else 0.1, 14).cyl(v(0, 2.56, 0), 0.48, 0.04, 0.42, Color("d83a3a"), 0, 0.05, 14).ball(v(0, 3.02, 0), v(0.07, 0.07, 0.07), GOLD)
			for i in 10: m.bar(v(cos(i * TAU / 10) * 0.52, 2.0, sin(i * TAU / 10) * 0.52), v(cos(i * TAU / 10) * 0.52, 2.2, sin(i * TAU / 10) * 0.52), 0.015, INKY, 0, 0, 4)
			eyes(m, v(0, 1.45, 0.47), 0.15, 0.1); mouth(m, v(0, 1.16, 0.5), 0.12)
			for x: float in [-0.26, 0.26]: m.ball(v(x, 0.07, 0.2), v(0.2, 0.1, 0.3), Color("f0b040")) # sandals
			m.cyl(v(0, 0.95, 0), 0.54, 0.52, 0.1, Color("50b0a0"), 15, 0.1, 16)
			if lit: m.light(v(0, 2.4, 1.2), Color("ffe8a0"), 3.0, 11.0)
		"m_day": # one of the seven
			m.size = v(1.0, 1.9, 0.6)
			var names := ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
			var cs := [Color("f0b83a"), Color("5a6a8a"), Color("d86a4a"), Color("6aa06a"), Color("8a6ab8"), Color("e05a8a"), Color("3ab0c0")]
			var h := 1.7 + (0.14 if n in [0, 6] else 0.0)
			m.soft(v(0, h - 0.55, 0), v(1.05, 1.25, 0.26), 0.07, WHITE, 0, 0.12).soft(v(0, h - 0.08, 0.02), v(1.1, 0.34, 0.3), 0.08, cs[n % 7], 0, 0.12).say(v(0, h - 0.09, 0.19), v(0, 0, 0), names[n % 7], 0.3, WHITE, "title")
			for x: float in [-0.3, 0.3]: ring(m, v(x, h + 0.14, 0), 0.09, 0.022, Color("b8bcc8"), 0.2, 10)
			eyes(m, v(0, h - 0.48, 0.15), 0.17, 0.09); mouth(m, v(0, h - 0.74, 0.15), 0.13, Color("6a2a2a"), 0.07 if n != 1 else -0.05)
			for x: float in [-0.22, 0.22]: m.bar(v(x, 0.5, 0), v(x, 0.06, 0), 0.05, cs[n % 7].darkened(0.3)).ball(v(x, 0.06, 0.08), v(0.12, 0.07, 0.2), INKY)
			arm(m, v(0.52, h - 0.6, 0), v(0.78, h - 0.95, 0.15), cs[n % 7]); arm(m, v(-0.52, h - 0.6, 0), v(-0.78, h - 0.95, 0.15), cs[n % 7])
			if n == 5: m.cyl(v(0, h + 0.1, 0), 0.24, 0.02, 0.5, Color("ffd040"), 15, 0.2)
			if n == 1: m.cyl(v(0, h + 0.09, 0), 0.42, 0.42, 0.04, INKY).cyl(v(0, h + 0.12, 0), 0.25, 0.27, 0.24, INKY)
		"m_general":
			m.size = v(1.0, 2.2, 0.9)
			var b := BRONZE
			m.cyl(v(0, 0, 0), 0.42, 0.36, 0.1, Color("8a8a84"), 13)
			for x: float in [-0.17, 0.17]: m.bar(v(x, 0.1, 0), v(x, 0.95, 0), 0.13, b, 13).ball(v(x, 0.14, 0.1), v(0.14, 0.09, 0.24), b.darkened(0.15), 13)
			m.soft(v(0, 1.35, 0), v(0.74, 0.9, 0.46), 0.18, b, 13).box(v(0, 1.02, 0), v(0.78, 0.1, 0.5), b.darkened(0.25))
			for i in 4: m.ball(v(0.0, 1.62 - i * 0.16, 0.24), v(0.035, 0.035, 0.03), GOLD, 0, 0.4)
			for x: float in [-0.4, 0.4]: m.soft(v(x, 1.72, 0), v(0.3, 0.1, 0.36), 0.05, GOLD.darkened(0.2), 0, 0.15)
			m.ball(v(0, 2.02, 0), v(0.25, 0.28, 0.25), b.lightened(0.08), 13)
			eyes(m, v(0, 2.06, 0.22), 0.1, 0.06)
			for x: float in [-1.0, 1.0]: m.bar(v(0, 1.95, 0.25), v(x * 0.24, 1.92, 0.2), 0.06, b.darkened(0.3), 13, 0, 5, 0.01)
			m.at(v(0, 2.26, 0), v(0, 0, 0)).ball(v(0, 0, 0), v(0.5, 0.12, 0.2), b.darkened(0.2), 13).ball(v(0, 0.1, 0), v(0.28, 0.16, 0.18), b.darkened(0.2), 13).at()
			m.bar(v(-0.38, 1.66, 0), v(-0.5, 1.1, 0.12), 0.1, b, 13)
			if n: # he's put it down at last. When it's 1, there's a bun in it
				m.bar(v(0.38, 1.66, 0), v(0.52, 1.24, 0.3), 0.1, b, 13)
			else: m.bar(v(0.38, 1.68, 0), v(0.62, 1.8, 0.95), 0.1, b, 13).bar(v(0.62, 1.8, 0.95), v(0.66, 1.82, 1.2), 0.04, b.lightened(0.1), 13)
			if n == 1: m.ball(v(0.5, 1.3, 0.44), v(0.17, 0.12, 0.17), Color("d89a4a"), 0, 0.1).ball(v(0.5, 1.38, 0.44), v(0.12, 0.05, 0.12), WHITE, 0, 0.2)
			if o.get("bird", 1): m.ball(v(0.1, 2.5, 0), v(0.12, 0.1, 0.17), Color("8a8a9a")).ball(v(0.1, 2.6, 0.14), v(0.07, 0.07, 0.07), Color("6a7a8a")).ball(v(0.1, 2.59, 0.22), v(0.02, 0.02, 0.05), GOLD)
		"m_fog":
			m.size = v(1.4, 1.8, 1.0)
			for i in 15: m.ball(v(sin(i * 2.4) * (0.62 - i * 0.02), 0.25 + i * 0.09, cos(i * 2.4) * (0.42 - i * 0.012)), v(0.42 - i * 0.01, 0.26, 0.36), Color("b8c4d0").lightened((i % 4) * 0.07), 15, 0.22, 6, 9)
			m.ball(v(0, 1.62, 0.02), v(0.36, 0.34, 0.32), Color("d4dce4"), 15, 0.25)
			m.ball(v(0, 1.8, -0.04), v(0.41, 0.25, 0.35), Color("c05a7a"), 15, 0.08).ball(v(0, 1.36, 0.26), v(0.11, 0.08, 0.08), Color("c05a7a"), 15, 0.08) # a headscarf
			eyes(m, v(0, 1.6, 0.3), 0.12, 0.07); mouth(m, v(0, 1.45, 0.34), 0.08)
			m.soft(v(0.72, 0.7, 0.3), v(0.42, 0.32, 0.2), 0.06, Color("5a3a4a")); ring(m, v(0.72, 0.92, 0.3), 0.13, 0.025, Color("5a3a4a"), 0, 10)
		"m_traffic":
			m.size = v(0.7, 2.6, 0.7)
			m.cyl(v(0, 0, 0), 0.34, 0.26, 0.14, INKY).bar(v(0, 0.1, 0), v(0, 1.2, 0), 0.08, Color("e8c83a"))
			m.soft(v(0, 1.9, 0), v(0.66, 1.6, 0.46), 0.1, Color("e8c83a"), 0, 0.06)
			var lamp: Array = [Color("ff3a3a"), Color("ffb03a"), Color("4aff7a")]
			for i in 3:
				var on := n == i or n == 4
				var q: Color = Color(o.lc) if n == 4 and o.has("lc") else lamp[i]
				m.cyl(v(0, 2.4 - i * 0.5, 0.2), 0.01, 0.01, 0.01, INKY).ball(v(0, 2.4 - i * 0.5, 0.2), v(0.2, 0.2, 0.1), q if on else q.darkened(0.72), 0, 2.0 if on else 0.05, 7, 14)
				m.box(v(0, 2.62 - i * 0.5, 0.32), v(0.46, 0.04, 0.24), INKY)
			eyes(m, v(0, 2.42, 0.3), 0.09, 0.055)
			m.bar(v(-0.34, 1.9, 0), v(-0.7, 1.55, 0.12), 0.045, INKY).bar(v(0.34, 1.9, 0), v(0.72, 2.2, 0.12), 0.045, INKY).ball(v(0.74, 2.24, 0.12), v(0.1, 0.1, 0.08), WHITE).ball(v(-0.72, 1.52, 0.12), v(0.1, 0.1, 0.08), WHITE)
			m.light(v(0, 2.4 - mini(n, 2) * 0.5, 1.0), Color(o.get("lc", "ffffff")) if n == 4 else lamp[mini(n, 2)], 2.6, 7.0)
		"m_umbrella":
			m.size = v(0.8, 2.0, 0.8)
			var q := Color("c03a5a")
			m.bar(v(0, 0.3, 0), v(0, 2.0, 0), 0.04, TIMBER)
			for i in 8: m.bar(v(0.02 * i, 0.3 - sin(i / 7.0 * PI) * 0.16, 0), v(0.02 * i + 0.02, 0.3 - sin((i + 1) / 7.0 * PI) * 0.16, 0), 0.05, TIMBER)
			if n: # open. It suits her
				for i in 12:
					var a := i * TAU / 12; var b := (i + 1) * TAU / 12
					var r := 1.35
					m.quad(v(cos(a) * 0.55, 2.1, sin(a) * 0.55), v(cos(a) * r, 1.62, sin(a) * r), v(cos(b) * r, 1.62, sin(b) * r), v(cos(b) * 0.55, 2.1, sin(b) * 0.55), q if i % 2 else Color("ffb0b8"), 15, 0.08)
					m.quad(v(0, 2.26, 0), v(cos(a) * 0.55, 2.1, sin(a) * 0.55), v(cos(b) * 0.55, 2.1, sin(b) * 0.55), v(0, 2.26, 0), q if i % 2 else Color("ffb0b8"), 15, 0.08)
					m.quad(v(cos(b) * 0.3, 2.1, sin(b) * 0.3), v(cos(b) * r, 1.61, sin(b) * r), v(cos(a) * r, 1.61, sin(a) * r), v(cos(a) * 0.3, 2.1, sin(a) * 0.3), q.darkened(0.35), 15)
				m.ball(v(0, 1.35, 0), v(0.2, 0.24, 0.18), Color("ffd0d0"), 15, 0.1)
				eyes(m, v(0, 1.4, 0.17), 0.08, 0.055); mouth(m, v(0, 1.26, 0.18), 0.07)
			else:
				m.cyl(v(0, 0.65, 0), 0.24, 0.1, 1.2, q, 15, 0.08, 10).cyl(v(0, 1.82, 0), 0.12, 0.03, 0.2, q, 15, 0.08, 10)
				if o.get("wrap", 0): # three towels, tucked in all around
					for i in 3: m.cyl(v(0, 0.5 + i * 0.2, 0), 0.44 - i * 0.06, 0.38 - i * 0.06, 0.2, [WHITE, Color("a8d0e0"), Color("f0c8c0")][i], 15, 0.06, 12)
				for i in 5: m.bar(v(cos(i * TAU / 5) * 0.23, 0.64, sin(i * TAU / 5) * 0.23), v(cos(i * TAU / 5) * 0.1, 1.84, sin(i * TAU / 5) * 0.1), 0.03, Color("ffb0b8"), 15, 0.1)
				eyes(m, v(0, 1.32, 0.18), 0.09, 0.06); mouth(m, v(0, 1.13, 0.2), 0.06, Color("5a1a2a"), -0.04)
			m.ball(v(0, 2.3 if n else 2.06, 0), v(0.035, 0.09, 0.035), GOLD)
		"m_echo": # what's left in the air after somebody's said something
			m.size = v(1.0, 1.8, 0.4)
			for i in 3:
				var k := 1.0 - i * 0.22
				var z := -i * 0.3
				var a := Color("ffe8c0").lerp(Color("8a7ab8"), i * 0.45)
				m.soft(v(i * 0.12, 1.25 + i * 0.16, z), v(1.3 * k, 0.9 * k, 0.1), 0.05, a, 0, 0.5 - i * 0.15).at(v(-0.3 * k + i * 0.12, 0.76 + i * 0.22, z), v(0, 0, 45)).box(v(0, 0, 0), v(0.26 * k, 0.26 * k, 0.09), a, 0, 0.5 - i * 0.15).at()
			eyes(m, v(0, 1.36, 0.08), 0.19, 0.09)
			for i in 3: m.ball(v(-0.14 + i * 0.14, 1.08, 0.07), v(0.045, 0.045, 0.03), INKY)
			m.light(v(0, 1.3, 1.0), Color("ffe0b0"), 1.5, 5.0)
		"m_snowman":
			m.size = v(1.1, 2.0, 1.1)
			var a := Color("f4f6fc")
			m.ball(v(0, 0.5, 0), v(0.62, 0.54, 0.6), a, 15, 0.12).ball(v(0, 1.2, 0), v(0.46, 0.42, 0.44), a, 15, 0.12).ball(v(0, 1.74, 0), v(0.32, 0.31, 0.31), a, 15, 0.12)
			m.soft(v(0, 1.8, 0.26), v(0.56, 0.17, 0.12), 0.06, INKY, 0, 0.1).bar(v(0, 1.68, 0.3), v(0.02, 1.64, 0.62), 0.06, Color("ff8a3a"), 0, 0.1, 6, 0.01); mouth(m, v(0, 1.54, 0.29), 0.11, INKY)
			if o.has("scarf"): # Winter's
				ring(m, v(0, 1.5, 0), 0.33, 0.1, Color("c8303a"), 0.1, 14, true)
				m.soft(v(0.16, 1.24, 0.42), v(0.17, 0.52, 0.09), 0.04, Color("c8303a"), 15, 0.1).soft(v(0.16, 1.02, 0.44), v(0.18, 0.07, 0.1), 0.03, Color("f4ecdc"), 15, 0.1)
			else: m.cyl(v(0, 1.98, 0), 0.58, 0.56, 0.04, Color("e8c878"), 15, 0, 16).cyl(v(0, 2.0, 0), 0.3, 0.26, 0.2, Color("e8c878"), 15, 0, 14).cyl(v(0, 2.0, 0), 0.305, 0.3, 0.07, Color("e85a7a"), 15, 0, 14)
			if not o.has("scarf"): ring(m, v(0, 0.86, 0), 0.52, 0.13, Color("ffb03a"), 0.1, 16, true) # a rubber ring, in case
			m.bar(v(0.4, 1.28, 0), v(0.95, 1.6, 0.1), 0.035, TIMBER).bar(v(-0.4, 1.28, 0), v(-0.85, 0.95, 0.2), 0.035, TIMBER)
			if n: m.at(v(0.98, 1.72, 0.1), v(0, 0, 0)).soft(v(0, 0, 0), v(0.24, 0.3, 0.14), 0.09, Color("c8303a"), 15, 0.1).ball(v(0.15, -0.04, 0), v(0.06, 0.1, 0.06), Color("c8303a"), 15, 0.1).at().at(v(-0.9, 0.86, 0.24), v(0, 0, 150)).soft(v(0, 0, 0), v(0.24, 0.3, 0.14), 0.09, Color("3a7ab0"), 15, 0.1).at()
		# ---------------------------------------------------------------- what they dream about
		"m_wheat": # by the armful, in the dark
			var w: float = o.get("w", 4.0)
			for i in int(w * 7):
				var x := -w / 2 + fmod(i * 0.618 * w, w)
				var z := fmod(i * 0.377, 1.6) - 0.8
				var h := 0.8 + (i * 7 % 5) * 0.12
				m.bar(v(x, 0, z), v(x + 0.12, h, z + 0.06), 0.022, Color("7a7a9a"), 0, 0.03, 4, 0.012).ball(v(x + 0.14, h + 0.07, z + 0.07), v(0.05, 0.14, 0.05), Color("c8b888"), 0, 0.16, 4, 5)
		"m_postlamp": # on or off
			m.size = v(0.5, 2.6, 0.5)
			m.cyl(v(0, 0, 0), 0.24, 0.16, 0.16, INKY).bar(v(0, 0.1, 0), v(0, 2.2, 0), 0.055, INKY)
			m.cyl(v(0, 2.2, 0), 0.2, 0.28, 0.5, Color("ffdc90") if n else Color("3a3a50"), 0, 1.8 if n else 0.05, 6).cyl(v(0, 2.7, 0), 0.34, 0.03, 0.26, INKY, 0, 0, 6)
			if n: m.light(v(0, 2.4, 0.4), Color("ffd890"), 3.4, 11.0)
		"m_page": # a day as tall as a church
			var cs := [Color("f0b83a"), Color("5a6a8a"), Color("d86a4a"), Color("6aa06a"), Color("8a6ab8"), Color("e05a8a"), Color("3ab0c0")]
			m.size = v(7, 9, 1.2)
			m.soft(v(0, 5.0, 0), v(7.4, 10.0, 0.8), 0.2, Color("f4ecdc"), 0, 0.08).soft(v(0, 9.1, 0.06), v(7.6, 2.0, 1.0), 0.2, cs[n % 7], 0, 0.15).say(v(0, 9.05, 0.6), v(0, 0, 0), ["SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"][n % 7], 0.98 if n % 7 == 3 else 1.15, WHITE, "title")
			for x: float in [-2.4, 2.4]: ring(m, v(x, 10.4, 0), 0.6, 0.12, Color("c8ccd8"), 0.2, 14)
			for j in 4:
				for i in 5: m.box(v(-2.5 + i * 1.25, 6.9 - j * 1.45, 0.42), v(1.0, 1.15, 0.05), cs[n % 7].lightened(0.55) if (i * 3 + j * 5 + n) % 4 else cs[n % 7].lightened(0.2), 0, 0.12)
			m.light(v(0, 5.5, 3.0), cs[n % 7].lightened(0.3), 2.2, 11.0)
		"m_balloon":
			m.ball(v(0, 1.7, 0), v(0.42, 0.52, 0.42), c, 0, 0.5, 8, 12).cyl(v(0, 1.13, 0), 0.08, 0.02, 0.1, c, 0, 0.4, 6).ball(v(-0.14, 1.88, 0.34), v(0.08, 0.12, 0.05), WHITE, 0, 0.9)
			for i in 8: m.bar(v(sin(i * 0.9) * 0.05, i * 0.14, 0), v(sin((i + 1) * 0.9) * 0.05, (i + 1) * 0.14, 0), 0.012, WHITE, 0, 0.3, 4)
		"m_table": # with a cloth on, and everything
			m.size = v(3.6, 1.0, 1.6)
			m.box(v(0, 0.8, 0), v(3.6, 0.1, 1.6), c, 16, 0.08)
			for z: float in [-0.8, 0.8]: m.box(v(0, 0.55, z), v(3.6, 0.5, 0.04), c, 16, 0.06)
			m.cyl(v(0, 0.85, 0), 0.5, 0.5, 0.35, Color("ffb0c8"), 0, 0.15, 16).cyl(v(0, 1.2, 0), 0.34, 0.34, 0.3, WHITE, 0, 0.15, 16)
			for i in 5: m.bar(v(cos(i * TAU / 5) * 0.22, 1.5, sin(i * TAU / 5) * 0.22), v(cos(i * TAU / 5) * 0.22, 1.72, sin(i * TAU / 5) * 0.22), 0.025, hue(i * 0.2), 0, 0.3).ball(v(cos(i * TAU / 5) * 0.22, 1.78, sin(i * TAU / 5) * 0.22), v(0.04, 0.07, 0.04), GOLD, 0, 2.0, 4, 6)
			for i in 6: m.cyl(v(-1.5 + i * 0.6, 0.86, 0.55), 0.08, 0.1, 0.16, hue(i * 0.17), 0, 0.2, 8)
			m.light(v(0, 2.0, 0.6), Color("ffd890"), 1.8, 6.0)
		"m_plinth":
			var h: float = o.get("h", 4.0)
			m.size = v(3.4, h, 3.4)
			m.box(v(0, 0.3, 0), v(3.6, 0.6, 3.6), Color("8a8494"), 13).box(v(0, h / 2, 0), v(2.8, h, 2.8), Color("a29cac"), 13).box(v(0, h, 0), v(3.3, 0.4, 3.3), Color("b4aebe"), 13)
			if o.has("t"): m.box(v(0, h * 0.55, 1.42), v(2.2, 0.9, 0.05), Color("c8962a"), 0, 0.15).say(v(0, h * 0.55, 1.46), v(0, 0, 0), o.t, 0.27, INKY)
		"m_pigeon":
			m.size = v(0.7, 1.0, 0.9)
			var a := [Color("8a8ea8"), Color("a8a0a8"), Color("6a7088")][n % 3] as Color
			m.ball(v(0, 0.55, 0), v(0.34, 0.32, 0.5), a, 0, 0.06).ball(v(0, 0.92, 0.34), v(0.17, 0.19, 0.17), Color("5a8a80"), 0, 0.12).ball(v(0, 0.75, 0.28), v(0.2, 0.2, 0.18), Color("8a6a9a"), 0, 0.15).bar(v(0, 0.9, 0.48), v(0, 0.87, 0.64), 0.05, GOLD, 0, 0.1, 5, 0.01).bar(v(0, 0.55, -0.4), v(0, 0.62, -0.85), 0.16, a.darkened(0.25), 0, 0, 5, 0.1)
			eyes(m, v(0, 0.97, 0.46), 0.1, 0.05)
			for x: float in [-0.12, 0.12]: m.bar(v(x, 0.3, 0.05), v(x, 0, 0.1), 0.03, Color("e8705a"))
			if o.get("medal", 0): m.bar(v(0, 0.75, 0.44), v(0, 0.55, 0.52), 0.05, Color("c83a4a"), 15).cyl(v(0, 0.42, 0.52), 0.01, 0.01, 0.01, GOLD).ball(v(0, 0.46, 0.55), v(0.12, 0.12, 0.05), GOLD, 0, 1.0)
		"m_bakery":
			m.size = v(6, 5, 4)
			m.box(v(0, 2.0, 0), v(6.0, 4.0, 4.0), Color("f0c8a0"), 9, 0.05).gable(v(0, 4.0, 0), v(6.8, 2.0, 5.0), Color("b84a3a"), 3, Color("f0c8a0"), 9)
			m.box(v(-1.0, 1.7, 2.02), v(3.2, 1.7, 0.08), Color("ffe8a8"), 0, 1.3).box(v(1.9, 1.2, 2.04), v(1.1, 2.4, 0.1), Color("3a6a5a"), 1)
			for i in 9: m.box(v(-2.8 + i * 0.7, 3.0 - 0.12, 2.5), v(0.7, 0.1, 1.1), Color("e85a5a") if i % 2 else WHITE, 15, 0.1)
			m.box(v(0, 3.72, 2.66), v(4.0, 0.9, 0.12), Color("5a2a2a")).say(v(0, 3.72, 2.74), v(0, 0, 0), "BUNS", 0.75, GOLD, "title")
			for i in 5: m.ball(v(-2.2 + i * 0.6, 1.16, 2.18), v(0.23, 0.16, 0.2), Color("d89a4a").lightened((i % 2) * 0.08), 0, 0.2)
			m.light(v(-1.0, 2.0, 3.4), Color("ffd890"), 3.4, 10.0)
		"m_bun":
			m.cyl(v(0, 0, 0), 0.5, 0.5, 0.06, WHITE, 0, 0.1, 16).ball(v(0, 0.3, 0), v(0.42, 0.3, 0.42), Color("d89a4a"), 0, 0.15, 8, 14)
			match n:
				0: m.ball(v(0, 0.5, 0), v(0.33, 0.14, 0.33), WHITE, 0, 0.4).ball(v(0, 0.66, 0), v(0.1, 0.1, 0.1), Color("d82a3a"), 0, 0.5)
				1: m.ball(v(0, 0.5, 0), v(0.33, 0.14, 0.33), Color("ff9ac0"), 0, 0.4)
				2:
					for x: float in [-1.0, 1.0]: m.bar(v(-0.28, 0.5, x * 0.28), v(0.28, 0.5, -x * 0.28), 0.06, WHITE, 0, 0.3)
				3:
					for i in 9: m.ball(v(sin(i * 2.4) * 0.3, 0.47 + (i % 2) * 0.06, cos(i * 2.4) * 0.3), v(0.05, 0.04, 0.05), Color("3a1a24"))
				_: m.ball(v(0, 0.48, 0), v(0.35, 0.16, 0.35), Color("5a2e1c"), 0, 0.2)
		"m_fountain":
			m.size = v(6, 3, 6)
			m.cyl(v(0, 0, 0), 3.2, 3.2, 0.7, Color("a29cac"), 13, 0, 24).cyl(v(0, 0.66, 0), 2.8, 2.8, 0.06, Color("60b0d8"), 19, 0.3, 24).cyl(v(0, 0.6, 0), 0.4, 0.3, 1.8, Color("b4aebe"), 13).cyl(v(0, 2.2, 0), 0.3, 1.3, 0.3, Color("b4aebe"), 13, 0, 18)
			for i in 10: m.bar(v(cos(i * TAU / 10) * 1.2, 2.5, sin(i * TAU / 10) * 1.2), v(cos(i * TAU / 10) * 1.9, 0.7, sin(i * TAU / 10) * 1.9), 0.06, Color("b0f0ff"), 0, 0.9, 4)
			m.light(v(0, 2.8, 1.6), Color("90d8ff"), 2.2, 9.0)
		"m_hutch": # a small house on a hill with its light on
			var h := 1.6 + (n % 3) * 0.4
			m.size = v(2.0, h, 1.7)
			m.box(v(0, h / 2, 0), v(2.0, h, 1.7), hue(0.02 + n * 0.09, 0.35, 0.8), 9, 0.04).gable(v(0, h, 0), v(2.4, 1.0, 2.1), Color("5a4a6a"), 3, hue(0.02 + n * 0.09, 0.35, 0.8), 9)
			for x: float in [-0.5, 0.5]: m.box(v(x, h * 0.55, 0.87), v(0.44, 0.5, 0.05), Color("ffdc90") if not o.get("dark", false) else Color("20243a"), 0, 1.7 if not o.get("dark", false) else 0.0)
			if n % 2 == 0: m.light(v(0, h * 0.6, 1.6), Color("ffd080"), 1.8, 6.0)
		"m_jetty":
			var w: float = o.get("w", 10.0)
			m.box(v(0, -0.08, 0), v(w, 0.14, 3.0), Color("8a6a4c"), 1)
			for i in int(w / 2.5) + 1:
				for z: float in [-1.5, 1.5]: m.cyl(v(-w / 2 + i * 2.5, -1.2, z), 0.16, 0.16, 2.0, Color("6a4a34"), 1, 0, 8)
		"m_ferry":
			m.size = v(6, 4, 3)
			m.at(v(0, 0.7, 0), v(0, 0, 0)).soft(v(0, 0, 0), v(7.0, 1.5, 3.0), 0.7, Color("2a5a8a"), 17, 0.05).box(v(0, 0.7, 0), v(6.4, 0.12, 2.8), Color("d8b888"), 1).box(v(-0.4, 1.6, 0), v(3.6, 1.7, 2.0), WHITE, 9, 0.08).box(v(-0.4, 2.52, 0), v(4.0, 0.16, 2.4), Color("d83a3a")).cyl(v(-1.0, 2.6, 0), 0.36, 0.32, 1.1, Color("e8b03a"), 0, 0.1).cyl(v(-1.0, 3.4, 0), 0.34, 0.34, 0.22, INKY).at()
			for i in 4: m.ball(v(-1.7 + i * 0.9, 2.4, 1.02), v(0.22, 0.22, 0.05), Color("ffe8a0"), 0, 1.6)
			eyes(m, v(2.6, 0.9, 1.4), 0.3, 0.17); m.light(v(0, 3.0, 2.0), Color("ffe0a0"), 2.6, 9.0)
		"m_easel":
			m.size = v(0.9, 1.8, 0.7)
			for x: float in [-0.35, 0.35]: m.bar(v(x, 0, 0.25), v(x * 0.4, 1.9, 0), 0.03, TIMBER)
			m.bar(v(0, 0, -0.4), v(0, 1.8, 0), 0.03, TIMBER).box(v(0, 1.2, 0.12), v(1.0, 0.75, 0.05), WHITE, 0, 0.1).box(v(0, 1.2, 0.15), v(0.9, 0.65, 0.02), Color("b8c4d0"), 0, 0.25)
		"m_sofa": # waiting to cross
			m.size = v(2.0, 1.0, 1.0)
			m.soft(v(0, 0.45, 0), v(2.1, 0.5, 0.95), 0.14, c, 15).soft(v(0, 0.85, -0.38), v(2.1, 0.8, 0.32), 0.14, c.darkened(0.06), 15)
			for x: float in [-0.95, 0.95]: m.soft(v(x, 0.66, 0.02), v(0.3, 0.5, 1.0), 0.13, c.darkened(0.1), 15)
			for x: float in [-0.7, 0.7]:
				for z: float in [-0.3, 0.3]: m.bar(v(x, 0.24, z), v(x, 0, z), 0.06, TIMBER)
			eyes(m, v(0, 0.95, -0.2), 0.24, 0.11)
		"m_drop": # going the wrong way
			m.ball(v(0, 0.6, 0), v(0.24, 0.26, 0.24), c, 0, 0.7, 7, 10).bar(v(0, 0.68, 0), v(0, 1.2, 0), 0.2, c, 0, 0.7, 8, 0.01).ball(v(-0.08, 0.66, 0.2), v(0.05, 0.08, 0.03), WHITE, 0, 1.2)
			if o.get("face", 0): eyes(m, v(0, 0.62, 0.2), 0.08, 0.05)
		"m_puddle": # up there
			for i in 7: m.ball(v(cos(i * TAU / 7) * 1.7, 0, sin(i * TAU / 7) * 1.2), v(1.5, 0.12, 1.2), Color("80c0f0"), 19, 0.5, 5, 12)
			m.ball(v(0, 0, 0), v(2.2, 0.16, 1.7), Color("a0d8ff"), 19, 0.6, 5, 14)
		"m_horn": # an ear trumpet for a hill
			m.size = v(3, 6, 3)
			var pts := [v(0, 0, 0), v(0.1, 1.6, 0), v(0.0, 3.0, 0.3), v(-0.2, 4.0, 1.0), v(-0.3, 4.7, 2.1), v(-0.35, 5.0, 3.4)]
			for i in 5: m.bar(pts[i], pts[i + 1], [0.45, 0.4, 0.5, 0.75, 1.15][i], c, 0, 0.1, 14, [0.4, 0.5, 0.75, 1.15, 1.95][i])
			m.ball(pts[5] + v(0, 0.02, 0.05), v(1.75, 1.75, 0.12), INKY, 0, 0, 8, 18).cyl(v(0, 0, 0), 0.9, 0.6, 0.4, TIMBER, 1).light(v(-0.35, 4.6, 5.0), c.lightened(0.3), 2.2, 9.0)
		"m_word":
			var t: String = o.get("t", "OI")
			var w := 0.5 + t.length() * 0.27
			m.size = v(w, 1, 0.3)
			m.soft(v(0, 0.75, 0), v(w, 0.62, 0.22), 0.1, c, 0, 0.4).say(v(0, 0.74, 0.13), v(0, 0, 0), t, 0.42, INKY, "title")
			for x: float in [-0.18, 0.18]: m.bar(v(x, 0.45, 0), v(x, 0, 0.04), 0.035, INKY)
		"m_lolly":
			m.size = v(1.6, 5, 0.8)
			m.box(v(0, 0.8, 0), v(0.5, 1.8, 0.24), Color("e8cca0"), 1).soft(v(0, 3.4, 0), v(2.2, 3.8, 0.9), 0.7, c, 0, 0.35, 8, 16).soft(v(0, 4.5, 0.02), v(2.24, 1.6, 0.94), 0.7, c.lightened(0.4), 0, 0.35, 8, 16)
			for i in 4: m.ball(v(-0.8 + i * 0.5, 1.35 - (i % 2) * 0.35, 0.2), v(0.12, 0.2, 0.12), c, 0, 0.5, 5, 7)
			m.light(v(0, 3.4, 2.0), c, 1.8, 7.0)
		"m_castle": # sand
			m.size = v(3, 2, 3)
			var a := Color("e0b878")
			m.box(v(0, 0.5, 0), v(2.6, 1.0, 2.6), a, 12)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]: m.cyl(v(x * 1.3, 0, z * 1.3), 0.6, 0.48, 1.7, a.lightened(0.05), 12, 0, 12).cyl(v(x * 1.3, 1.7, z * 1.3), 0.52, 0.02, 0.7, a.darkened(0.1), 12, 0, 12)
			m.cyl(v(0, 1.0, 0), 0.7, 0.55, 1.6, a.lightened(0.08), 12).bar(v(0, 2.5, 0), v(0, 3.5, 0), 0.03, TIMBER).box(v(0.3, 3.3, 0), v(0.6, 0.35, 0.03), Color("d83a4a"), 15, 0.2)
		"m_snail": # a resident
			m.size = v(0.8, 0.8, 1.0)
			m.ball(v(0, 0.12, 0.1), v(0.2, 0.13, 0.6), Color("e8c890"), 15, 0.1).ball(v(0, 0.42, -0.08), v(0.22, 0.36, 0.38), Color("b86a4a"), 0, 0.1)
			for x: float in [-1.0, 1.0]: ring(m, v(x * 0.2, 0.42, -0.08), 0.17, 0.045, Color("7a3a2a"), 0.05, 12)
			m.ball(v(0, 0.3, 0.6), v(0.16, 0.18, 0.16), Color("e8c890"), 15, 0.1); eyes(m, v(0, 0.56, 0.68), 0.12, 0.08); mouth(m, v(0, 0.24, 0.74), 0.07)
			for x: float in [-0.1, 0.1]: m.bar(v(x, 0.4, 0.6), v(x, 0.56, 0.64), 0.03, Color("e8c890"))
		"m_watch": # it's been timing something
			m.size = v(0.6, 0.8, 0.3)
			m.at(v(0, 0.45, 0), v(-12, 0, 0)).ball(v(0, 0, 0), v(0.36, 0.36, 0.1), GOLD, 0, 0.3, 7, 16).ball(v(0, 0, 0.05), v(0.29, 0.29, 0.08), WHITE, 0, 0.3, 7, 16).bar(v(0, 0, 0.14), v(0.1, 0.18, 0.14), 0.02, Color("c83a3a")).cyl(v(0, 0.34, 0), 0.07, 0.07, 0.12, GOLD, 0, 0.3); ring(m, v(0, 0.54, 0), 0.1, 0.025, GOLD, 0.3, 10); m.at()
		"m_duck": # it's going somewhere, and it's sure of itself
			m.size = v(0.6, 0.9, 0.8)
			m.ball(v(0, 0.34, 0), v(0.3, 0.26, 0.4), Color("ffd84a"), 0, 0.15).ball(v(0, 0.72, 0.24), v(0.2, 0.2, 0.2), Color("ffe06a"), 0, 0.2).bar(v(0, 0.69, 0.4), v(0, 0.67, 0.62), 0.07, Color("ff8a3a"), 0, 0.1).bar(v(0, 0.42, -0.34), v(0, 0.62, -0.56), 0.1, Color("ffd84a"), 0, 0.1)
			for x: float in [-0.1, 0.1]: m.ball(v(x, 0.78, 0.4), v(0.035, 0.05, 0.03), INKY).bar(v(x, 0.12, 0), v(x, 0, 0.1), 0.03, Color("ff8a3a"))
			if n: m.cyl(v(0, 0.86, 0.22), 0.16, 0.14, 0.14, Color("3a5a9a"))
		"m_sandman":
			m.size = v(1.1, 2.0, 1.1)
			var a := Color("e0b878")
			m.ball(v(0, 0.5, 0), v(0.62, 0.54, 0.6), a, 12, 0.05).ball(v(0, 1.2, 0), v(0.46, 0.42, 0.44), a, 12, 0.05).ball(v(0, 1.74, 0), v(0.32, 0.31, 0.31), a, 12, 0.05)
			eyes(m, v(0, 1.8, 0.27), 0.11, 0.06); mouth(m, v(0, 1.58, 0.29), 0.09, INKY); m.cyl(v(0, 1.98, 0), 0.24, 0.3, 0.34, Color("4a8ad8"), 0, 0.1, 12)
			m.bar(v(0.4, 1.28, 0), v(0.9, 1.45, 0.1), 0.05, Color("e8e0d0"), 0, 0, 5).bar(v(-0.4, 1.28, 0), v(-0.9, 1.45, 0.1), 0.05, Color("e8e0d0"), 0, 0, 5)
		_: return false
	return true
