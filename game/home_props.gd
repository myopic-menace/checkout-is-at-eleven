class_name HomeProps
extends Dreamy4
## What there is in the catalogue, who comes to stay because of it, and what hangs over two people who've taken to each other.

const TIMBER := Color("8a6242")
const STONE := Color("d8d0c0")
const LEAF := Color("4f8a52")
const STEEL := Color("8c9296")


static func heart(m: Kit.Mesher, p: Vector3, r: float, c: Color, glow := 0.6) -> void:
	for x: float in [-1.0, 1.0]:
		m.ball(p + v(x * r * 0.46, r * 0.36, 0), v(r * 0.56, r * 0.56, r * 0.34), c, 0, glow, 7, 12)
		m.at(p + v(x * r * 0.36, -r * 0.18, 0), v(0, 0, x * -42)).ball(v(0, 0, 0), v(r * 0.42, r * 0.86, r * 0.3), c, 0, glow, 7, 12).at()


static func pot(m: Kit.Mesher, p: Vector3, r: float, h: float, c: Color) -> void:
	m.cyl(p, r * 0.7, r, h, c).cyl(p + v(0, h - 0.05, 0), r * 1.1, r * 1.1, 0.07, c.lightened(0.12)).cyl(p + v(0, h, 0), r * 0.9, r * 0.9, 0.02, Color("4a3426"))


## Somebody else's van, from another game. It's lost.
static func van(m: Kit.Mesher, o: Dictionary) -> void:
	var a := Color("ef7f3a"); var b := Color("f4e6c4"); var tin := Color("a8a49a")
	var glass := Color("2a4a58")
	m.size = v(2.0, 2.3, 4.6)
	m.soft(v(0, 0.78, 0), v(2.0, 0.92, 4.6), 0.22, a)
	m.box(v(0, 1.2, 0), v(2.03, 0.1, 4.4), b)
	m.soft(v(0, 2.24, -0.12), v(1.92, 0.24, 4.2), 0.12, b)
	for x: float in [-0.92, 0.92]:
		for z: float in [-2.1, -0.95, 0.35, 1.45]: m.box(v(x, 1.7, z), v(0.09, 1.0, 0.16), b)
		m.bar(v(x * 0.98, 1.22, 2.2), v(x * 0.96, 2.18, 1.85), 0.06, b)
		m.box(v(x, 1.7, -1.52), v(0.03, 0.9, 1.05), glass, 0, 0.08) # curtained at the back
		m.box(v(x * 1.01, 1.7, -1.75), v(0.03, 0.9, 0.42), Color("d86a8a"), 16)
		for z: float in [-1.45, 1.45]:
			m.ball(v(x * 1.02, 0.62, z), v(0.1, 0.5, 0.56), a.darkened(0.35))
			m.at(v(x * 1.04, 0.38, z), v(0, 0, 90)).cyl(v(0, -0.14, 0), 0.4, 0.4, 0.28, INKY, 0, 0, 14).cyl(v(0, -0.16, 0), 0.2, 0.2, 0.32, tin if z > 0 or x < 0 else Color("e8c040"), 0, 0, 10).at()
		m.ball(v(x * 0.68, 0.86, 2.27), v(0.23, 0.23, 0.09), tin).ball(v(x * 0.68, 0.86, 2.33), v(0.18, 0.18, 0.07), Color("fff0b8"), 0, float(o.get("lit", 0.5)))
		m.box(v(x * 0.8, 0.95, -2.3), v(0.2, 0.3, 0.05), Color("d83a30"), 0, 0.3)
		m.bar(v(x * 1.0, 1.35, 1.75), v(x * 1.25, 1.5, 1.85), 0.025, tin).box(v(x * 1.28, 1.55, 1.85), v(0.16, 0.24, 0.05), tin)
	m.box(v(1.0, 0.8, 0.9), v(0.05, 0.72, 0.95), Color("5a9ab8")) # a door off some other van
	m.box(v(1.03, 1.0, 1.2), v(0.03, 0.05, 0.2), tin)
	for q: Array in [[1.0, 0.55, -0.7, 0.2], [1.0, 0.7, -0.35, 0.13], [1.0, 0.5, 1.98, 0.13], [0.3, 0.5, 2.28, 0.14]]: m.ball(v(q[0], q[1], q[2]), v(0.05 if q[0] == 1.0 else q[3], q[3], q[3] if q[0] == 1.0 else 0.05), Color("8a4a2a"), 12)
	m.at(v(1.02, 0.95, -1.0), v(35, 0, 0)).box(v(0, 0, 0), v(0.03, 0.1, 0.5), STEEL).at().at(v(1.02, 0.95, -1.0), v(-35, 0, 0)).box(v(0, 0, 0), v(0.035, 0.1, 0.5), STEEL).at()
	m.box(v(0, 0.48, 2.32), v(2.05, 0.16, 0.14), tin).box(v(0, 0.48, -2.32), v(2.05, 0.16, 0.14), tin)
	for i in 5: m.box(v(0, 0.72 + i * 0.07, 2.3), v(0.72, 0.03, 0.04), INKY)
	m.box(v(0, 0.48, 2.41), v(0.5, 0.2, 0.02), WHITE).say(v(0, 0.48, 2.425), v(0, 0, 0), "OOPS", 0.17, Color("3a5aa0"))
	m.box(v(0, 1.32, 0), v(1.7, 0.06, 3.9), Color("5a4038"))
	m.box(v(0, 1.7, -2.12), v(1.7, 0.85, 0.05), glass)
	for x: float in [-0.45, 0.45]: m.soft(v(x, 1.5, 0.62), v(0.62, 0.7, 0.16), 0.07, Color("a8583a"), 15)
	m.at(v(0.45, 1.5, 1.62), v(-60, 0, 0))
	for i in 10: m.bar(v(cos(i * TAU / 10) * 0.2, 0, sin(i * TAU / 10) * 0.2), v(cos((i + 1) * TAU / 10) * 0.2, 0, sin((i + 1) * TAU / 10) * 0.2), 0.03, INKY, 0, 0, 5)
	m.at()
	if o.get("rack", 1): # everything they own
		for z: float in [-1.9, -0.6, 0.7]: m.bar(v(-0.85, 2.42, z), v(0.85, 2.42, z), 0.03, tin)
		for x: float in [-0.85, 0.85]: m.bar(v(x, 2.46, -2.0), v(x, 2.46, 0.9), 0.03, tin)
		m.at(v(-0.35, 2.68, -1.3), v(0, 8, 0)).soft(v(0, 0, 0), v(0.9, 0.42, 1.0), 0.08, Color("8a4a3a"), 15).box(v(0, 0, 0), v(0.92, 0.44, 0.1), Color("d8b060")).at()
		m.at(v(0.45, 2.62, -1.2), v(0, -6, 0)).soft(v(0, 0, 0), v(0.6, 0.34, 1.1), 0.08, Color("3a8a9a"), 15).at()
		m.at(v(-0.3, 3.0, -1.3), v(0, -14, 4)).soft(v(0, 0, 0), v(0.7, 0.24, 0.7), 0.08, Color("e8b83a"), 16).at()
		m.at(v(0.1, 2.62, 0.05), v(0, 0, 90)).cyl(v(0, -0.75, 0), 0.17, 0.17, 1.5, Color("6a9a5a"), 15, 0, 10).at()
		m.at(v(0.5, 3.05, -1.15), v(0, 30, 0)).ball(v(0, 0, 0), v(0.16, 0.24, 0.16), Color("ff8ac0"), 0, 0.1).bar(v(0, 0.2, 0.08), v(0, 0.62, 0.1), 0.045, Color("ff8ac0")).ball(v(0, 0.66, 0.15), v(0.08, 0.08, 0.12), Color("ff8ac0")).bar(v(0, 0.65, 0.25), v(0, 0.55, 0.32), 0.03, INKY).at()


static func hanging(m: Kit.Mesher, at: Vector3, tiers: int, wide: float) -> void:
	for t in tiers:
		var r := wide * (1.0 - t * 0.3)
		var y := t * 0.3
		ring(m, at + v(0, y, 0), r, 0.03, GOLD, 0.3, 18, true)
		var n := 10 - t * 2
		for i in n:
			var p := at + v(cos(i * TAU / n) * r, y, sin(i * TAU / n) * r)
			m.cyl(p, 0.035, 0.035, 0.13, WHITE, 0, 0.3, 6).ball(p + v(0, 0.19, 0), v(0.035, 0.07, 0.035), Color("ffe08a"), 0, 2.0, 5, 6)
			for k in 3: m.ball(p + v(0, -0.09 - k * 0.1, 0), v(0.035, 0.05, 0.035), hue(0.52 + k * 0.06 + i * 0.02, 0.25, 1.0), 0, 0.6, 4, 6)
	m.bar(at + v(0, -0.2, 0), at + v(0, tiers * 0.3 + 0.2, 0), 0.03, GOLD, 0, 0.3).ball(at + v(0, -0.28, 0), v(0.09, 0.12, 0.09), Color("d0f0ff"), 0, 0.8)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("h_"): return false
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---------------------------------------------------------------- between two people
		"h_mark": # a scribble, a tune, or the other thing
			m.size = v(0, 0, 0)
			match n:
				0:
					for i in 16: m.bar(v(cos(i * 1.9) * 0.24, sin(i * 2.6) * 0.19, sin(i) * 0.05), v(cos((i + 1) * 1.9) * 0.24, sin((i + 1) * 2.6) * 0.19, sin(i + 1.0) * 0.05), 0.022, Color("3a3050"), 0, 0.25, 5)
				1:
					for x: float in [-0.13, 0.15]: m.ball(v(x, -0.16 + x * 0.3, 0), v(0.1, 0.075, 0.06), UI.TEAL, 0, 1.0).bar(v(x + 0.08, -0.15 + x * 0.3, 0), v(x + 0.08, 0.24 + x * 0.3, 0), 0.022, UI.TEAL, 0, 1.0, 5)
					m.bar(v(-0.05, 0.2, 0), v(0.23, 0.285, 0), 0.045, UI.TEAL, 0, 1.0, 5)
				_: heart(m, v(0, 0, 0), 0.24, Color("ff6a90"), 0.9)
		"h_words": # what was said, still hanging there
			m.size = v(0, 0, 0)
			var dark := [Color("4a3a68"), Color("5a3048"), Color("34405e")][n % 3] as Color
			for i in 9: m.ball(v(cos(i * TAU / 9) * 0.62, 1.35 + sin(i * TAU / 9) * 0.32, 0), v(0.33, 0.28, 0.2), dark, 0, 0.2, 6, 10)
			m.ball(v(0, 1.35, 0), v(0.75, 0.4, 0.22), dark, 0, 0.2).say(v(0, 1.33, 0.3), v(0, 0, 0), ["HMPH", "FINE.", "WELL!", "AND ANOTHER"][n % 4], 0.4 if n % 4 < 3 else 0.2, Color("ffb0b8"), "title")
			for i in 3: m.ball(v(-0.2 - i * 0.14, 0.82 - i * 0.24, 0), Vector3.ONE * (0.13 - i * 0.035), dark, 0, 0.2)
			for i in 5: m.bar(v(cos(i * 1.3 + 0.4) * 0.95, 1.35 + sin(i * 1.3 + 0.4) * 0.6, 0), v(cos(i * 1.3 + 0.4) * 1.2, 1.35 + sin(i * 1.3 + 0.4) * 0.8, 0), 0.03, Color("ff8a9a"), 0, 0.9, 5, 0.008)
		"h_bloom": # n: a rose with a lampshade, a lily that yawns, slippers, a forget-me-what, a daisy that's up late
			m.size = v(0, 0, 0)
			m.bar(v(0, 0, 0), v(0.05, 0.7, 0), 0.03, LEAF, 0, 0.1)
			for x: float in [-1.0, 1.0]: m.at(v(x * 0.14, 0.32, 0), v(0, 0, x * -30)).ball(v(0, 0, 0), v(0.17, 0.05, 0.08), LEAF.lightened(0.15), 0, 0.1).at()
			match n % 5:
				0: m.cyl(v(0.05, 0.68, 0), 0.26, 0.14, 0.26, Color("ff8aa0"), 0, 1.2, 12).ball(v(0.05, 0.7, 0), v(0.1, 0.1, 0.1), Color("fff0b0"), 0, 2.0).light(v(0.05, 0.9, 0.3), Color("ffb0a0"), 0.9, 3.0)
				1:
					for i in 6: m.at(v(0.05, 0.74, 0), v(-55, i * 60, 0)).ball(v(0, 0.2, 0), v(0.09, 0.24, 0.04), Color("f4e0ff"), 0, 0.4).at()
					m.ball(v(0.05, 0.8, 0), v(0.1, 0.08, 0.1), Color("6a3a6a"))
				2: for x: float in [-0.12, 0.2]: m.ball(v(x, 0.78, 0.04), v(0.1, 0.07, 0.19), Color("ffa0b8"), 15, 0.3).ball(v(x, 0.83, -0.06), v(0.06, 0.04, 0.08), Color("fff0f0"), 0, 0.3)
				3:
					for i in 5: m.ball(v(0.05 + cos(i * TAU / 5) * 0.15, 0.78 + sin(i * TAU / 5) * 0.15, 0), v(0.1, 0.1, 0.05), Color("7ab0ff"), 0, 0.5)
					m.ball(v(0.05, 0.78, 0.04), v(0.08, 0.08, 0.04), Color("ffe08a"), 0, 0.8).say(v(0.05, 1.12, 0.05), v(0, 0, 0), "?", 0.3, Color("c0d8ff"))
				_:
					for i in 11: m.at(v(0.05, 0.78, 0), v(0, 0, i * 360.0 / 11)).ball(v(0, 0.2, 0), v(0.05, 0.13, 0.03), WHITE, 0, 0.5).at()
					m.ball(v(0.05, 0.78, 0.03), v(0.11, 0.11, 0.05), GOLD, 0, 1.2); eyes(m, v(0.05, 0.8, 0.08), 0.08, 0.03)
		# ---------------------------------------------------------------- to do with the running of it
		"h_book":
			m.at(v(0, 0.06, 0), v(0, 14, 0)).box(v(0, 0, 0), v(0.46, 0.09, 0.34), WHITE).box(v(0, 0.05, 0), v(0.5, 0.02, 0.38), Color("c8485a")).box(v(0, -0.05, 0), v(0.5, 0.02, 0.38), Color("c8485a")).box(v(0, 0.065, 0.02), v(0.3, 0.01, 0.16), GOLD, 0, 0.3).at()
			for i in 3: m.box(v(0.22, 0.05, -0.08 + i * 0.09), v(0.12, 0.012, 0.04), [Color("ffb070"), Color("ffe08a"), Color("b8a0ff")][i], 0, 0.4)
		"h_strings": # who's getting on, in red string
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, TIMBER)
			m.box(v(0, 1.55, 0), v(1.4, 1.0, 0.05), TIMBER, 1).box(v(0, 1.55, 0.03), v(1.28, 0.88, 0.03), Color("b88a5a"), 12)
			var pts := [v(-0.48, 1.8, 0.07), v(0.1, 1.86, 0.07), v(0.5, 1.7, 0.07), v(-0.3, 1.4, 0.07), v(0.2, 1.3, 0.07), v(0.52, 1.28, 0.07)]
			for i in 6: m.at(pts[i], v(0, 0, i * 23 % 17 - 8)).box(v(0, 0, 0), v(0.19, 0.22, 0.01), WHITE).box(v(0, 0.02, 0.01), v(0.14, 0.13, 0.01), hue(i * 0.17, 0.4, 0.7)).at()
			for q: Array in [[0, 3], [3, 1], [1, 4], [4, 2], [2, 5]]: m.bar(pts[q[0]] + v(0, 0.1, 0.02), pts[q[1]] + v(0, 0.1, 0.02), 0.008, Color("e0304a"), 0, 0.5, 4)
		"h_tonight": # a board, folded, for the pavement
			m.size = v(0.9, 1.2, 0.6)
			for z: float in [-1.0, 1.0]: m.at(v(0, 0.62, z * 0.16), v(z * -13, 0, 0)).box(v(0, 0, 0), v(0.86, 1.2, 0.05), TIMBER, 1).box(v(0, 0.03, z * 0.03), v(0.72, 1.0, 0.02), Color("262a38")).at()
			m.say(v(0, 0.92, 0.2), v(-13, 0, 0), "TONIGHT", 0.13, Color("ffe6a0"), "title")
			for i in 3: m.at(v(0, 0.66 - i * 0.13, 0.215 + i * 0.03), v(-13, 0, 0)).box(v(0, 0, 0), v(0.5 - i * 0.08, 0.025, 0.01), [Color("ff9ab0"), Color("a0e8d8"), WHITE][i], 0, 0.4).at()
		# ---------------------------------------------------------------- cozy
		"h_slippers":
			m.size = v(0, 0, 0)
			var q := hue(0.02 + n * 0.13, 0.45, 0.8)
			m.box(v(0, 0.02, 0), v(0.86, 0.03, 0.5), q, 16).box(v(0, 0.022, 0), v(0.92, 0.02, 0.4), WHITE)
			for x: float in [-0.11, 0.13]: m.ball(v(x, 0.08, 0.02), v(0.075, 0.05, 0.16), q.lightened(0.25), 15).ball(v(x, 0.11, 0.09), v(0.07, 0.055, 0.08), q.darkened(0.15), 15).ball(v(x, 0.16, 0.12), v(0.035, 0.035, 0.035), WHITE)
		"h_longtable":
			m.size = v(4.4, 0.8, 2.0)
			m.box(v(0, 0.76, 0), v(4.4, 0.08, 1.0), TIMBER, 1).box(v(0, 0.81, 0), v(3.9, 0.02, 1.06), Color("e86a5a"), 16)
			for x: float in [-1.9, 1.9]:
				for z: float in [-0.4, 0.4]: m.box(v(x, 0.37, z), v(0.1, 0.74, 0.1), TIMBER.darkened(0.2), 1)
			for i in 8:
				var x := -1.5 + (i % 4) * 1.0
				var z := 0.85 if i < 4 else -0.85
				var q := hue(i * 0.13 + 0.05, 0.4, 0.75)
				m.cyl(v(x, 0, z), 0.05, 0.05, 0.42, q.darkened(0.3)).soft(v(x, 0.45, z), v(0.42 + (i % 3) * 0.06, 0.1, 0.4), 0.05, q, 15)
				if i % 3: m.box(v(x, 0.72, z + signf(z) * 0.2), v(0.42, 0.42, 0.05), q, 1)
				m.cyl(v(x, 0.82, z * 0.42), 0.13, 0.15, 0.02, WHITE)
			m.cyl(v(0.5, 0.82, 0), 0.24, 0.24, 0.16, Color("fff0d8")).ball(v(0.5, 1.02, 0), v(0.06, 0.06, 0.06), Color("e83a5a"), 0, 0.4)
			m.cyl(v(-0.5, 0.82, 0), 0.09, 0.12, 0.05, INKY).cyl(v(-0.5, 0.87, 0), 0.1, 0.1, 0.2, Color("ffdc90"), 0, 1.6, 8).cyl(v(-0.5, 1.07, 0), 0.11, 0.04, 0.08, INKY).light(v(-0.5, 1.5, 0.2), Color("ffc880"), 2.0, 6.0)
		"h_quilts": # strung across, and pegged
			m.size = v(0, 0, 0)
			for j in 2:
				var z := -1.0 + j * 2.4
				m.bar(v(-4.6, 0.3, z), v(4.6, 0.3, z), 0.015, WHITE)
				for i in 6:
					var x := -3.9 + i * 1.55
					for a in 3:
						for b in 2:
							m.box(v(x - 0.42 + a * 0.42, 0.1 - b * 0.38 - absf(a - 1.0) * 0.03, z), v(0.42, 0.38, 0.03), hue(0.02 + (a * 3 + b * 5 + i * 7 + j) % 11 * 0.09, 0.42, 0.86), 15 if (a + b) % 2 else 16, 0.12)
					for a: float in [-0.5, 0.5]: m.box(v(x + a, 0.3, z), v(0.04, 0.12, 0.05), Color("e8c890"))
		"h_ducks":
			m.size = v(0, 0, 0)
			for i in 6:
				var p := v(-1.6 + i * 0.66, 0.1, sin(i * 1.4) * 0.6)
				var s := 1.5 if i == 5 else 0.75 + (i % 3) * 0.12
				var y := Color("ffd23a")
				m.ball(p + v(0, 0.13 * s, 0), v(0.24, 0.16, 0.18) * s, y, 0, 0.15).ball(p + v(0.16 * s, 0.34 * s, 0), v(0.13, 0.13, 0.13) * s, y, 0, 0.15).ball(p + v(0.3 * s, 0.32 * s, 0), v(0.08, 0.03, 0.06) * s, Color("f0803a")).ball(p + v(-0.24 * s, 0.22 * s, 0), v(0.08, 0.08, 0.08) * s, y, 0, 0.15)
				for z: float in [-0.09, 0.09]: m.ball(p + v(0.24 * s, 0.38 * s, z * s), v(0.025, 0.025, 0.025) * s, INKY)
		"h_paperlamp":
			m.size = v(0.3, 1.8, 0.3)
			var q := hue(0.02 + fmod(o.get("x", 0.0) as float, 1.0), 0.4, 1.0)
			m.bar(v(0, 0, 0), v(0, 1.75, 0), 0.03, TIMBER, 1).bar(v(0, 1.75, 0), v(0.32, 1.95, 0), 0.02, TIMBER, 1)
			m.ball(v(0.34, 1.6, 0), v(0.24, 0.28, 0.24), Color("ffd8a0") if q else WHITE, 0, 1.3, 8, 12).light(v(0.34, 1.6, 0.4), Color("ffc070"), 1.5, 5.0)
			for y: float in [1.45, 1.6, 1.75]: ring(m, v(0.34, y, 0), 0.22, 0.008, Color("d08a5a"), 0.2, 14, true)
		"h_van": van(m, o)
		"h_chimney":
			m.size = v(0, 0, 0)
			m.box(v(0, 0.6, 0), v(0.6, 1.2, 0.6), Color("b0604a"), 2).box(v(0, 1.24, 0), v(0.74, 0.12, 0.74), Color("d0b090"))
			for x: float in [-0.14, 0.14]: m.cyl(v(x, 1.3, 0), 0.1, 0.08, 0.26, Color("c8704a"))
			for i in 5: m.ball(v(0.1 + i * 0.2, 1.8 + i * 0.36, 0), Vector3.ONE * (0.15 + i * 0.07), Color("f0e8f0"), 0, 0.25)
			if n == 1: # somebody's found the warm bit
				m.ball(v(1.1, 0.2, 0.2), v(0.42, 0.22, 0.28), Color("d88a4a"), 15).ball(v(1.46, 0.28, 0.3), v(0.18, 0.16, 0.16), Color("d88a4a")).bar(v(0.72, 0.14, 0.3), v(1.0, 0.1, 0.52), 0.06, Color("b86a3a"))
				for x: float in [1.38, 1.54]: m.bar(v(x, 0.38, 0.3), v(x, 0.5, 0.3), 0.05, Color("d88a4a"), 0, 0, 5, 0.01)
		# ---------------------------------------------------------------- fancy
		"h_topiary": # a tree, in the shape of a smaller tree
			m.size = v(0, 0, 0)
			pot(m, v(0, 0, 0), 0.24, 0.34, Color("e8e0d0"))
			m.bar(v(0, 0.34, 0), v(0, 1.3, 0), 0.03, TIMBER)
			match n % 3:
				0: for i in 3: m.ball(v(0, 0.62 + i * 0.4, 0), Vector3.ONE * (0.28 - i * 0.06), LEAF, 14)
				1: m.cyl(v(0, 0.45, 0), 0.32, 0.02, 1.1, LEAF, 14, 0, 14)
				_: m.ball(v(0, 0.75, 0), v(0.34, 0.2, 0.22), LEAF, 14).ball(v(0.22, 1.05, 0), v(0.14, 0.13, 0.12), LEAF, 14).ball(v(0.38, 1.02, 0), v(0.09, 0.04, 0.06), LEAF.lightened(0.1), 14).ball(v(-0.32, 0.92, 0), v(0.1, 0.12, 0.08), LEAF, 14)
			for i in 6: m.ball(v(cos(i) * 0.2, 0.36, sin(i) * 0.2), v(0.04, 0.04, 0.04), WHITE, 0, 0.3, 4, 5)
		"h_fountain":
			m.size = v(3.0, 0.8, 3.0)
			var sea := Color("8ae0f0")
			m.cyl(v(0, 0, 0), 1.45, 1.5, 0.5, STONE, 9, 0, 22).cyl(v(0, 0.42, 0), 1.3, 1.3, 0.1, sea, 0, 0.5, 22).cyl(v(0, 0.4, 0), 0.2, 0.14, 0.8, STONE)
			m.cyl(v(0, 1.1, 0), 0.4, 0.78, 0.18, STONE, 0, 0, 18).cyl(v(0, 1.22, 0), 0.68, 0.68, 0.07, sea, 0, 0.6, 18).cyl(v(0, 1.28, 0), 0.12, 0.1, 0.5, STONE).cyl(v(0, 1.72, 0), 0.2, 0.38, 0.12, STONE).cyl(v(0, 1.8, 0), 0.32, 0.32, 0.05, sea, 0, 0.7)
			m.ball(v(0, 2.06, 0), v(0.13, 0.2, 0.12), STONE.darkened(0.1)).ball(v(0.06, 2.32, 0), v(0.12, 0.12, 0.12), STONE.darkened(0.1)).bar(v(0, 2.1, 0.1), v(0.2, 2.2, 0.14), 0.04, STONE.darkened(0.1)) # nobly
			for i in 14:
				var a := i * TAU / 14
				m.bar(v(cos(a) * 0.74, 1.24, sin(a) * 0.74), v(cos(a) * 0.92, 0.5, sin(a) * 0.92), 0.025, Color("d0f8ff"), 0, 0.8, 5, 0.04)
			m.light(v(0, 1.4, 1.2), Color("a0e8ff"), 1.6, 6.0)
		"h_crystal":
			m.size = v(0, 0, 0)
			hanging(m, v(0, 0, 0), 2, 0.62)
			m.light(v(0, -0.2, 0.3), Color("ffe6b0"), 1.6, 5.5)
		"h_swans":
			m.size = v(0, 0, 0)
			for s: float in [-1.0, 1.0]: # they've each got their back to the other
				var p := v(s * 1.0, 0.12, s * 0.9)
				m.ball(p + v(0, 0.2, 0), v(0.56, 0.26, 0.34), WHITE, 0, 0.1).ball(p + v(-s * 0.52, 0.36, 0), v(0.18, 0.13, 0.12), WHITE, 0, 0.1)
				for z: float in [-0.26, 0.26]: m.ball(p + v(-s * 0.1, 0.32, z), v(0.42, 0.18, 0.1), Color("e8e4f0"), 0, 0.1)
				var last := p + v(s * 0.42, 0.28, 0)
				for i in 7:
					var q := p + v(s * (0.56 + sin(i * 0.55) * 0.16), 0.36 + i * 0.13, 0)
					m.bar(last, q, 0.085 - i * 0.004, WHITE, 0, 0.1)
					last = q
				m.ball(last + v(s * 0.06, 0.02, 0), v(0.14, 0.1, 0.09), WHITE, 0, 0.1).ball(last + v(s * 0.22, -0.02, 0), v(0.11, 0.035, 0.05), Color("f0803a")).ball(last + v(s * 0.1, 0.05, 0.08), v(0.02, 0.02, 0.02), INKY).ball(last + v(s * 0.1, 0.05, -0.08), v(0.02, 0.02, 0.02), INKY)
		"h_fernurn":
			m.size = v(0.7, 1.0, 0.7)
			m.box(v(0, 0.1, 0), v(0.6, 0.2, 0.6), STONE).cyl(v(0, 0.2, 0), 0.12, 0.1, 0.16, STONE).cyl(v(0, 0.34, 0), 0.16, 0.36, 0.34, STONE, 0, 0, 14).cyl(v(0, 0.66, 0), 0.4, 0.4, 0.06, STONE.lightened(0.1), 0, 0, 14)
			for i in 14: m.bar(v(0, 0.7, 0), v(cos(i * 2.4) * (0.3 + i % 3 * 0.12), 1.0 + (i % 4) * 0.13, sin(i * 2.4) * (0.3 + i % 3 * 0.12)), 0.05, LEAF.lightened((i % 3) * 0.08), 14, 0, 5, 0.01)
		"h_flag":
			m.size = v(0, 0, 0)
			m.bar(v(0, 0, 0), v(0, 1.7, 0), 0.035, WHITE).ball(v(0, 1.78, 0), v(0.13, 0.13, 0.13), GOLD, 0, 0.8)
			for i in 5: m.box(v(0.14 + i * 0.2, 1.36 + sin(i * 1.2 + n) * 0.05, sin(i * 1.2 + n) * 0.05), v(0.21, 0.5 - i * 0.05, 0.03), Color("c83a5a") if (i + n) % 2 else GOLD, 0, 0.2)
		# ---------------------------------------------------------------- very strange
		"h_eyeshroom":
			m.size = v(0, 0, 0)
			for i in 3:
				var p := v([-0.18, 0.12, 0.3][i], 0, [0.05, -0.04, 0.12][i])
				var h: float = [0.42, 0.75, 0.26][i] + (n % 3) * 0.07
				var q := hue(0.72 + (n * 3 + i) % 7 * 0.06, 0.45)
				m.cyl(p, 0.06, 0.045, h, WHITE).ball(p + v(0, h, 0), v(0.21, 0.14, 0.21) * (0.8 + h * 0.4), q, 17, 0.25); eyes(m, p + v(0, h - 0.03, 0.17 * (0.8 + h * 0.4)), 0.13, 0.055)
		"h_moonrope":
			m.size = v(1.0, 0.8, 1.0)
			m.box(v(0, 0.14, 0), v(0.7, 0.28, 0.7), Color("6a6478"), 9).bar(v(0, 0.28, 0), v(0.3, 2.1, 0.1), 0.03, Color("e8d8b0"))
			ring(m, v(0, 0.3, 0), 0.24, 0.035, Color("e8d8b0"), 0.0, 14, true)
			var p := v(0.4, 3.1, 0.1)
			m.ball(p, v(1.05, 1.05, 1.05), Color("e8d8a8"), 0, 0.35, 12, 20)
			for q: Array in [[-0.4, 0.4, 0.8, 0.2], [0.45, -0.35, 0.82, 0.15], [-0.15, -0.6, 0.78, 0.12], [0.6, 0.35, 0.72, 0.1]]: m.ball(p + v(q[0], q[1], q[2]), v(q[3], q[3], 0.08), Color("c0a470"), 0, 0.2)
			m.at(p + v(-0.55, 0.05, 0.86), v(0, -30, 24)).box(v(0, 0, 0), v(0.46, 0.15, 0.04), Color("f0c0a0")).box(v(0, 0, 0.01), v(0.15, 0.13, 0.05), Color("fbe4d0")).at() # it's had a leak
			eyes(m, p + v(0.05, 0.12, 0.99), 0.36, 0.1); m.light(p + v(0, -0.6, 1.6), Color("ffeab0"), 2.4, 8.0)
		"h_sky":
			m.size = v(0, 0, 0)
			for i in 6: # small ones, with a bump or two each
				for k in 3: m.ball(v(sin(i * 2.4) * 2.7 + k * 0.3 - 0.3, 0.2 + sin(i * 1.7) * 0.18 + (0.09 if k == 1 else 0.0), cos(i * 1.9) * 1.6), v(0.3, 0.17 + (k % 2) * 0.07, 0.22), Color("a8b8e0"), 0, 0.12)
			for i in 12: m.ball(v(cos(i * 2.1) * 3.6, 0.35 + (i % 3) * 0.12, sin(i * 1.4) * 1.8), Vector3.ONE * 0.05, Color("fff0a0"), 0, 2.0, 4, 6)
			for i in 9: m.bar(v(1.3 + (i % 3) * 0.16, -0.1 - (i / 3) * 0.22, 0.2 + (i % 2) * 0.16), v(1.27 + (i % 3) * 0.16, -0.2 - (i / 3) * 0.22, 0.2 + (i % 2) * 0.16), 0.012, Color("90d8ff"), 0, 1.0, 4) # by the desk
			for i in 9: ring(m, v(-1.7, -0.25, 0.4), 0.72 - (i % 5) * 0.06, 0.028, hue(i * 0.13, 0.5), 0.8, 22) if i < 5 else null
			m.light(v(0, -0.3, 0.4), Color("c0d8ff"), 0.7, 6.0)
		"h_ear":
			m.size = v(0.4, 1.8, 0.4)
			var q := Color("f0b090")
			m.bar(v(0, 0, 0), v(0, 1.2, 0), 0.07, LEAF, 0, 0.1).ball(v(0.2, 0.5, 0), v(0.2, 0.06, 0.1), LEAF.lightened(0.15))
			m.ball(v(0, 1.62, 0), v(0.34, 0.48, 0.12), q, 0, 0.1, 9, 16).ball(v(-0.04, 1.62, 0.07), v(0.2, 0.32, 0.09), q.darkened(0.25), 0, 0.1).ball(v(-0.12, 1.24, 0.02), v(0.15, 0.17, 0.1), q, 0, 0.1)
			for i in 8: m.bar(v(cos(-0.7 + i * 0.42) * 0.25, 1.68 + sin(-0.7 + i * 0.42) * 0.36, 0.1), v(cos(-0.28 + i * 0.42) * 0.25, 1.68 + sin(-0.28 + i * 0.42) * 0.36, 0.1), 0.05, q.lightened(0.12), 0, 0.1)
		"h_napcloud":
			m.size = v(0, 0, 0)
			for i in 12: m.ball(v(-3.2 + i * 0.58, 0.8 + sin(i * 1.3) * 0.3, cos(i * 2.0) * 0.4), v(0.95, 0.62 + (i % 3) * 0.16, 0.8), Color("f0f0fa"), 0, 0.3, 7, 12)
			for x: float in [-0.7, 0.3]: # shut
				for i in 4: m.bar(v(x - 0.24 + i * 0.12, 0.92 - sin(i * PI / 4) * 0.1, 1.12), v(x - 0.12 + i * 0.12, 0.92 - sin((i + 1) * PI / 4) * 0.1, 1.12), 0.03, INKY)
			for z: float in [-0.1, 0.4]: m.bar(v(3.2, 0.5, z), v(4.2, 0.3, z + 0.1), 0.14, Color("f0f0fa"), 0, 0.3).ball(v(4.3, 0.44, z + 0.1), v(0.14, 0.24, 0.14), Color("ffb0c0"), 15, 0.3)
			for i in 3: m.say(v(-3.6 - i * 0.5, 1.9 + i * 0.5, 0.4), v(0, 0, 0), "z", 0.5 + i * 0.16, Color("c8d8ff"))
		# ---------------------------------------------------------------- who comes, and what they leave
		"h_yarn":
			m.size = v(0.7, 0.5, 0.7)
			m.cyl(v(0, 0, 0), 0.3, 0.38, 0.34, Color("c89a5a"), 16)
			for i in 5: m.ball(v(cos(i * 1.26) * 0.19, 0.42 + (i % 2) * 0.08, sin(i * 1.26) * 0.19), Vector3.ONE * 0.17, hue(0.02 + i * 0.17, 0.5), 15)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.05, 0.4, 0), v(x * 0.34, 0.98, 0.05), 0.017, WHITE).ball(v(x * 0.34, 0.99, 0.05), v(0.035, 0.035, 0.035), Color("e8485a"))
			for i in 7: m.box(v(0.42 + i * 0.13, 0.03, 0.2 + sin(i * 0.8) * 0.14), v(0.15, 0.04, 0.3), hue(0.06 + i * 0.11, 0.45, 0.88), 15)
		"h_lantern":
			m.size = v(0.4, 2.0, 0.4)
			m.cyl(v(0, 0, 0), 0.18, 0.12, 0.16, INKY).cyl(v(0, 0.14, 0), 0.05, 0.045, 1.6, INKY).box(v(0, 1.74, 0), v(0.3, 0.05, 0.3), INKY)
			m.cyl(v(0, 1.77, 0), 0.13, 0.19, 0.34, Color("ffe0a0"), 0, 1.7, 6).cyl(v(0, 2.11, 0), 0.24, 0.03, 0.18, INKY, 0, 0, 6).light(v(0, 1.9, 0.4), Color("ffc060"), 1.9, 6.5)
		"h_cocoa":
			m.size = v(1.1, 1.0, 0.6)
			m.box(v(0, 0.8, 0), v(1.1, 0.05, 0.56), WHITE).box(v(0, 0.32, 0), v(1.1, 0.05, 0.56), WHITE)
			for x: float in [-0.5, 0.5]:
				for z: float in [-0.24, 0.24]: m.bar(v(x, 0.08, z), v(x, 0.98, z), 0.025, Color("c0c8d0")).ball(v(x, 0.07, z), v(0.07, 0.07, 0.04), INKY)
			for i in 4: m.cyl(v(-0.34 + i * 0.22, 0.83, 0.08 if i % 2 else -0.1), 0.07, 0.08, 0.15, hue(i * 0.21 + 0.02, 0.4, 0.85)).cyl(v(-0.34 + i * 0.22, 0.965, 0.08 if i % 2 else -0.1), 0.065, 0.065, 0.02, Color("6a4030")).ball(v(-0.34 + i * 0.22, 0.99, 0.08 if i % 2 else -0.1), v(0.04, 0.02, 0.04), WHITE)
			m.cyl(v(0.4, 0.83, 0), 0.12, 0.1, 0.32, Color("d8485a")).light(v(0, 1.3, 0.4), Color("ffd0a0"), 0.8, 3.0)
		"h_kettle":
			m.size = v(0.8, 1.0, 0.8)
			var q := Color("e05a4a")
			m.cyl(v(0, 0, 0), 0.34, 0.3, 0.12, INKY).cyl(v(0, 0.11, 0), 0.4, 0.4, 0.03, Color("ff9a4a"), 0, 1.4)
			m.ball(v(0, 0.5, 0), v(0.42, 0.38, 0.42), q, 0, 0.1, 9, 16).cyl(v(0, 0.82, 0), 0.24, 0.16, 0.08, q.lightened(0.15)).ball(v(0, 0.95, 0), v(0.07, 0.07, 0.07), INKY)
			m.bar(v(0.32, 0.5, 0.1), v(0.7, 0.86, 0.1), 0.1, q, 0, 0.1, 8, 0.05)
			for i in 8: m.bar(v(cos(PI * i / 8) * 0.36, 0.82 + sin(PI * i / 8) * 0.38, 0), v(cos(PI * (i + 1) / 8) * 0.36, 0.82 + sin(PI * (i + 1) / 8) * 0.38, 0), 0.035, INKY)
			eyes(m, v(-0.02, 0.58, 0.38), 0.24, 0.09); MotelProps.mouth(m, v(-0.02, 0.4, 0.43), 0.1)
			for i in 4: m.ball(v(0.76 + i * 0.07, 0.98 + i * 0.16, 0.1), Vector3.ONE * (0.06 + i * 0.03), WHITE, 0, 0.5)
		"h_urn":
			m.size = v(0.8, 1.4, 0.8)
			var q := Color("d0d6e0")
			m.box(v(0, 0.3, 0), v(0.7, 0.6, 0.7), WHITE, 15).cyl(v(0, 0.6, 0), 0.14, 0.08, 0.1, q, 0, 0.2).cyl(v(0, 0.7, 0), 0.14, 0.34, 0.36, q, 0, 0.2, 14).cyl(v(0, 1.05, 0), 0.38, 0.38, 0.05, q.lightened(0.2), 0, 0.3, 14)
			for x: float in [-1.0, 1.0]: ring(m, v(x * 0.4, 0.92, 0), 0.12, 0.025, q, 0.2, 12)
			for i in 16: m.at(v(cos(i * 2.4) * 0.2, 1.16 + (i % 3) * 0.05, sin(i * 2.4) * 0.2), v(i * 31 % 60 - 30, i * 47, i * 23 % 70 - 35)).box(v(0, 0, 0), v(0.06, 0.32, 0.06), Color("f0c050"), 0, 0.15).at()
		"h_cushion":
			m.size = v(1.0, 0.8, 1.0)
			m.cyl(v(0, 0, 0), 0.4, 0.34, 0.5, STONE, 0, 0, 16).cyl(v(0, 0.5, 0), 0.44, 0.44, 0.06, STONE.lightened(0.1), 0, 0, 16).soft(v(0, 0.68, 0), v(0.92, 0.28, 0.92), 0.13, Color("7a3a68"), 15)
			for x: float in [-0.44, 0.44]:
				for z: float in [-0.44, 0.44]: m.ball(v(x, 0.64, z), v(0.05, 0.07, 0.05), GOLD, 0, 0.4)
			m.ball(v(0, 0.82, 0), v(0.05, 0.02, 0.05), GOLD, 0, 0.4)
		"h_door": # the good one
			m.size = v(1.5, 2.6, 0.4)
			m.box(v(0, 0.06, 0.14), v(1.6, 0.12, 0.7), STONE)
			for x: float in [-0.66, 0.66]: m.cyl(v(x, 0.12, 0), 0.12, 0.1, 2.2, WHITE)
			m.box(v(0, 2.42, 0), v(1.7, 0.18, 0.4), WHITE).gable(v(0, 2.5, 0), v(1.8, 0.4, 0.4), WHITE, 0, WHITE, 0)
			m.box(v(0, 1.2, 0), v(1.1, 2.15, 0.08), Color("1f4a3e"))
			for y: float in [0.62, 1.62]:
				for x: float in [-0.25, 0.25]: m.box(v(x, y, 0.045), v(0.36, 0.72, 0.03), Color("2a5e50"))
			m.ball(v(0.42, 1.12, 0.09), v(0.05, 0.05, 0.05), GOLD, 0, 0.5); ring(m, v(0, 1.5, 0.1), 0.09, 0.02, GOLD, 0.4, 12)
			ring(m, v(0, 1.9, 0.1), 0.2, 0.055, LEAF, 0.05, 14)
			for i in 5: m.ball(v(cos(i * 1.26) * 0.2, 1.9 + sin(i * 1.26) * 0.2, 0.15), v(0.03, 0.03, 0.03), Color("e8384a"), 0, 0.5)
		"h_lowlight": # a chandelier that's more comfortable down here
			m.size = v(1.0, 1.0, 1.0)
			hanging(m, v(0, 0.55, 0), 3, 0.72)
			m.ball(v(0, 0.95, 0.3), v(0.24, 0.24, 0.16), Color("e8f6ff"), 0, 0.7); eyes(m, v(0, 1.0, 0.45), 0.2, 0.075); MotelProps.mouth(m, v(0, 0.85, 0.46), 0.07)
			m.bar(v(0, 1.6, 0), v(0.1, 2.0, 0), 0.02, GOLD, 0, 0.3).light(v(0, 1.0, 0.8), Color("ffe6b0"), 1.6, 5.5)
		"h_nobody": # there's a hat, and there's a coat
			m.size = v(0.7, 1.8, 0.5)
			var q := Color("5a5068")
			m.cyl(v(0, 0.32, 0), 0.36, 0.2, 1.02, q, 0, 0, 14).soft(v(0, 1.3, 0), v(0.62, 0.22, 0.34), 0.1, q)
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 0.27, 1.3, 0), v(x * 0.4, 0.78, 0.1), 0.085, q).cyl(v(x * 0.4, 0.68, 0.11), 0.07, 0.07, 0.02, INKY)
				m.at(v(x * 0.1, 1.24, 0.19), v(0, 0, x * 24)).box(v(0, 0, 0), v(0.1, 0.36, 0.04), q.lightened(0.15)).at()
				m.ball(v(x * 0.13, 0.05, 0.04), v(0.08, 0.06, 0.15), INKY)
			for i in 3: m.ball(v(0, 1.0 - i * 0.2, 0.27 + i * 0.03), v(0.03, 0.03, 0.02), GOLD, 0, 0.3)
			m.cyl(v(0, 1.4, 0), 0.13, 0.15, 0.06, Color("c84a5a"), 16)
			m.cyl(v(0, 1.8, 0), 0.32, 0.32, 0.03, q.darkened(0.2)).cyl(v(0, 1.82, 0), 0.19, 0.17, 0.24, q.darkened(0.2)).cyl(v(0, 1.83, 0), 0.195, 0.19, 0.06, Color("c84a5a"))
			m.ball(v(0.17, 1.2, 0.23), v(0.06, 0.06, 0.03), Color("ffe08a"), 0, 0.6)
		"h_smalldoor":
			m.size = v(0.8, 1.2, 0.3)
			var q := Color(o.get("c", "e8b83a"))
			m.box(v(0, 0.62, -0.02), v(0.82, 1.24, 0.1), WHITE).box(v(0, 0.6, 0.04), v(0.64, 1.1, 0.06), q).box(v(0, 0.3, 0.075), v(0.42, 0.3, 0.02), q.darkened(0.12))
			eyes(m, v(0, 0.86, 0.09), 0.24, 0.085); MotelProps.mouth(m, v(-0.02, 0.62, 0.1), 0.1)
			m.ball(v(0.24, 0.56, 0.12), v(0.05, 0.05, 0.05), GOLD, 0, 0.6).box(v(0, 0.01, 0.2), v(0.6, 0.03, 0.3), Color("c86a5a"), 16)
			for x: float in [-0.2, 0.2]: m.ball(v(x, 0.03, 0.1), v(0.09, 0.05, 0.13), INKY)
			m.box(v(0, 0.02, 0.05), v(0.6, 0.03, 0.04), Color("fff0a0"), 0, 2.0)
		"h_number":
			m.size = v(0.9, 1.3, 0.6)
			m.soft(v(0, 0.62, 0), v(0.9, 1.24, 0.42), 0.2, Color("c8c0d8"), 9).box(v(0, 0.03, 0.05), v(1.1, 0.06, 0.6), LEAF, 14)
			m.say(v(-0.12, 0.72, 0.22), v(0, 0, 0), "6", 0.72, Color("5a3a8a"), "title").say(v(0.24, 0.52, 0.22), v(0, 0, 0), "+", 0.34, Color("e05a7a"), "title")
			eyes(m, v(0.02, 1.06, 0.2), 0.22, 0.07); MotelProps.mouth(m, v(0.02, 0.3, 0.22), 0.09)
		"h_shadow": # flat, and stood up
			m.size = v(0.6, 1.6, 0.3)
			var q := Color("2c2448")
			m.ball(v(0, 1.62, 0), v(0.2, 0.24, 0.05), q, 0, 0.12).cyl(v(0, 0.4, 0), 0.0, 0.0, 0.01, q)
			m.ball(v(0, 1.05, 0), v(0.27, 0.48, 0.05), q, 0, 0.12)
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 0.2, 1.3, 0), v(x * 0.46, 0.98 + (0.75 if x > 0 else 0.0), 0), 0.055, q, 0, 0.12).bar(v(x * 0.11, 0.7, 0), v(x * 0.15, 0.04, 0.02), 0.08, q, 0, 0.12)
				m.ball(v(x * 0.08, 1.66, 0.05), v(0.035, 0.05, 0.02), Color("e0d0ff"), 0, 1.2)
			for i in 8: m.ball(v(sin(i * 1.7) * 0.3, 0.02, 0.1 + i * 0.13), v(0.26 - i * 0.02, 0.015, 0.16), q, 0, 0.1)
		_: return false
	return true
