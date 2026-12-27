class_name Dreamy
## Props for dreams, and for the town that has them.
const WHITE := Color("f0eadc")
const INKY := Color("1c1a2a")
const CARD := Color("c89a64")

static func v(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func hue(i: float, s := 0.6, b := 0.95) -> Color: return Color.from_hsv(fposmod(i, 1.0), s, b)

static func ring(m: Kit.Mesher, p: Vector3, r: float, t: float, col: Color, glow := 0.0, n := 20, flat := false, pat := 0) -> void:
	for i in n:
		var a := i * TAU / n
		var b := (i + 1) * TAU / n
		if flat: m.bar(p + v(cos(a) * r, 0, sin(a) * r), p + v(cos(b) * r, 0, sin(b) * r), t, col, pat, glow, 6)
		else: m.bar(p + v(cos(a) * r, sin(a) * r, 0), p + v(cos(b) * r, sin(b) * r, 0), t, col, pat, glow, 6)

static func moon(m: Kit.Mesher, p: Vector3, r: float, col: Color, glow: float) -> void: # a crescent, thick in the middle
	for i in 22:
		var a := -2.1 + i * 4.2 / 21 + PI
		var k := cos((i - 10.5) / 10.5 * PI / 2)
		m.ball(p + v(cos(a) * r, sin(a) * r, 0), v(0.05 + r * 0.3 * k, 0.05 + r * 0.3 * k, 0.05 + r * 0.17 * k), col, 0, glow, 6, 8)

static func fish(m: Kit.Mesher, p: Vector3, s: float, col: Color, glow := 0.0, pat := 0) -> void:
	m.ball(p, v(0.5 * s, 0.26 * s, 0.13 * s), col, pat, glow).ball(p + v(-0.58 * s, 0.12 * s, 0), v(0.2 * s, 0.1 * s, 0.05 * s), col.lightened(0.2), pat, glow).ball(p + v(-0.58 * s, -0.12 * s, 0), v(0.2 * s, 0.1 * s, 0.05 * s), col.lightened(0.2), pat, glow)
	m.ball(p + v(0, 0.26 * s, 0), v(0.2 * s, 0.12 * s, 0.04 * s), col.darkened(0.15), pat, glow).ball(p + v(0.3 * s, 0.06 * s, 0.12 * s), v(0.05 * s, 0.05 * s, 0.03 * s), WHITE, 0, 0.3).ball(p + v(0.32 * s, 0.06 * s, 0.145 * s), v(0.025 * s, 0.03 * s, 0.02 * s), INKY)

static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	var g: float = o.get("g", 0.0)
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		"d_num":
			m.cyl(v(0, 0, 0), 0.01, 0.01, 0.01, WHITE)
			m.box(v(0, 1.62, 0.02), v(0.56, 0.48, 0.05), Color("2a2430")).say(v(0, 1.62, 0.06), v(0, 0, 0), str(n), 0.46, Color("ffe6a0"))
			m.box(v(0.68, 1.75, 0.05), v(0.14, 0.24, 0.12), Color("ffd890"), 0, 1.5).light(v(0.68, 1.6, 0.6), Color("ffc880"), 0.7, 3.2)
		"d_leak":
			m.box(v(0, 0.03, 0.12), v(0.98, 0.05, 0.22), c, 0, 1.7).light(v(0, 0.6, 0.9), c, 2.3, 4.2)
			for i in 7: m.ball(v(sin(i * 2.3) * 0.5, 0.02, 0.4 + i * 0.16), v(0.34 - i * 0.03, 0.03, 0.16), c, 0, 0.75 - i * 0.08)
		"d_ajar": # the open one
			m.box(v(0, 1.03, -0.25), v(0.94, 2.06, 0.03), c, 0, 1.9).light(v(0, 1.2, 0.9), c, 3.4, 6.5)
		"d_sign":
			m.size = v(1.0, 6.0, 0.6)
			var a := Color(o.get("a", "ff5a8a")); var b := Color(o.get("b", "5af0e0"))
			m.box(v(-1.6, 2.6, 0), v(0.26, 5.2, 0.3), Color("4a4458")).box(v(1.2, 2.6, 0), v(0.26, 5.2, 0.3), Color("4a4458"))
			m.at(v(0, 5.0, 0), v(0, 0, 4)).soft(v(0, 0, 0), v(5.4, 1.5, 0.4), 0.3, a.darkened(0.35)).say(v(0, 0.02, 0.23), v(0, 0, 0), "MOTEL", 1.15, Color("fff4d8"), "title")
			for e: Array in [[v(-2.5, 0.9, 0.1), v(2.4, 0.9, 0.1)], [v(-2.5, -0.9, 0.1), v(2.4, -0.9, 0.1)], [v(-2.5, 0.9, 0.1), v(-2.85, 0, 0.1)], [v(-2.85, 0, 0.1), v(-2.5, -0.9, 0.1)]]: m.bar(e[0], e[1], 0.045, Color("ff5a9a"), 30, 2.0)
			m.at()
			for i in 26: m.at(v(0, 5.0, 0), v(0, 0, 4)).ball(v(-2.55 + (i % 13) * 0.425, 0.68 if i < 13 else -0.68, 0.22), v(0.07, 0.07, 0.05), Color("ffe08a"), 0, 1.9, 4, 6).at()
			m.box(v(-0.2, 3.75, 0), v(3.5, 0.62, 0.3), INKY).say(v(-0.2, 3.75, 0.17), v(0, 0, 0), "VIVID DREAMS", 0.42, b, "bold")
			m.box(v(-0.2, 3.02, 0), v(2.9, 0.55, 0.26), INKY).say(v(-0.2, 3.02, 0.15), v(0, 0, 0), "CHECKOUT AT 11", 0.31, Color("ffd890"), "bold")
			var s := v(2.9, 6.2, 0)
			if o.get("top", "star") == "star":
				for i in 12: m.bar(s, s + v(cos(i * TAU / 12) * (1.25 if i % 2 else 0.75), sin(i * TAU / 12) * (1.25 if i % 2 else 0.75), 0), 0.07, Color("ffe08a"), 0, 1.4, 5, 0.012)
				m.ball(s, v(0.26, 0.26, 0.2), b, 0, 1.6)
			else: moon(m, s, 0.95, Color("ffe8a8"), 1.3)
			m.light(v(0, 4.6, 1.8), a, 3.0, 11.0).light(v(2.6, 5.4, 1.0), Color("ffe0a0"), 1.4, 7.0)
		"d_moon": # on a string, tied to the roof
			moon(m, v(0, 4.4, 0), 1.7, Color("ffeeb8"), 1.0)
			m.bar(v(0.0, 0, 0), v(-1.0, 3.1, 0), 0.025, WHITE).light(v(0, 4.0, 1.0), Color("ffeab0"), 2.2, 9.0)
		"d_whale":
			var w := Color(o.get("c", "5a7ac8"))
			m.ball(v(0, 0, 0), v(2.3, 1.05, 1.1), w, 0, g, 9, 16).ball(v(0.3, -0.35, 0), v(1.95, 0.75, 0.98), WHITE, 0, g * 0.6, 8, 14)
			m.bar(v(-1.8, 0.1, 0), v(-3.2, 1.0, 0), 0.55, w, 0, g, 9, 0.16)
			for z: float in [-1.0, 1.0]: m.ball(v(-3.5, 1.15, z * 0.5), v(0.42, 0.13, 0.62), w, 0, g).at(v(0.4, -0.6, z * 1.05), v(z * 35, 0, 0)).ball(v(0, 0, 0), v(0.5, 0.1, 0.55), w.darkened(0.1), 0, g).at()
			m.ball(v(1.55, 0.12, 0.86), v(0.13, 0.13, 0.08), INKY).ball(v(1.58, 0.16, 0.93), v(0.04, 0.04, 0.03), WHITE, 0, 1.0)
		"d_vine":
			for i in 15:
				var y := i * 0.24
				var p := v(sin(i * 0.9) * 0.5, y, 0.1 + cos(i * 0.7) * 0.06)
				m.bar(p, v(sin((i + 1) * 0.9) * 0.5, y + 0.24, 0.1 + cos((i + 1) * 0.7) * 0.06), 0.06, Color("3aa06a"), 0, 0.15)
				m.ball(p + v(0.22 * (1 if i % 2 else -1), 0.05, 0.05), v(0.2, 0.08, 0.12), Color("5ad08a"), 0, 0.15)
				if i % 3 == 0: m.ball(p + v(0, 0, 0.14), v(0.17, 0.17, 0.1), hue(0.85 + i * 0.03), 0, 0.9).ball(p + v(0, 0, 0.23), v(0.07, 0.07, 0.05), Color("fff08a"), 0, 1.5)
		"d_bubbles":
			for i in 14: m.ball(v(sin(i * 2.4) * (0.3 + i * 0.07), 0.3 + i * 0.36, cos(i * 1.9) * 0.4 + 0.4), Vector3.ONE * (0.12 + (i * 7 % 5) * 0.055), hue(0.5 + i * 0.045, 0.35), 0, 0.7)
		"d_spill": # whatever it is, it's coming out
			for i in 16: m.ball(v(sin(i * 2.4) * 0.12 * i, 0.03, 0.3 + (i % 6) * 0.45), v(0.5, 0.05 + (i % 3) * 0.03, 0.4), c, int(o.get("p", 0)), g)
		"d_leg": # a very long arm in a very long sleeve, waving
			for i in 9: m.bar(v(sin(i * 0.55) * 0.6, i * 0.5, 0.3 + i * 0.06), v(sin((i + 1) * 0.55) * 0.6, (i + 1) * 0.5, 0.3 + (i + 1) * 0.06), 0.2, hue(0.02) if i % 2 else WHITE, 15)
			m.ball(v(sin(4.95) * 0.6, 4.75, 0.85), v(0.28, 0.32, 0.2), Color("e8b898"))
			for i in 5: m.bar(v(sin(4.95) * 0.6, 4.85, 0.85), v(sin(4.95) * 0.6 + (i - 2) * 0.2, 5.4 - absf(i - 2) * 0.09, 0.85), 0.07, Color("e8b898"))
		"d_cactus":
			m.size = v(0.7, 3, 0.7)
			var s: float = o.get("s", 1.0)
			var gc := Color("5a8a5a")
			m.cyl(v(0, 0, 0), 0.26 * s, 0.24 * s, 2.6 * s, gc, 17, 0, 10).ball(v(0, 2.6 * s, 0), v(0.24, 0.2, 0.24) * s, gc)
			for x: float in [-1.0, 1.0]: m.bar(v(0, (1.2 + x * 0.25) * s, 0), v(x * 0.65 * s, (1.3 + x * 0.25) * s, 0), 0.15 * s, gc).bar(v(x * 0.65 * s, (1.25 + x * 0.25) * s, 0), v(x * 0.65 * s, (2.1 + x * 0.25) * s, 0), 0.15 * s, gc).ball(v(x * 0.65 * s, (2.1 + x * 0.25) * s, 0), v(0.16, 0.14, 0.16) * s, Color("ff8ab0"), 0, 0.2)
		"d_mesa":
			m.size = v(8, 5, 6)
			for i in 5: m.cyl(v(0, i * 1.1, 0), 5.4 - i * 0.55, 5.1 - i * 0.55, 1.12, [Color("b8603a"), Color("d08048"), Color("a84a38"), Color("d8905a"), Color("b05a40")][i], 12, 0, 11)
		"d_house": # lighthouse
			m.size = v(3, 9, 3)
			for i in 6: m.cyl(v(0, i * 1.3, 0), 1.35 - i * 0.12, 1.23 - i * 0.12, 1.32, Color("d8483a") if i % 2 else WHITE, 13, 0, 16)
			m.cyl(v(0, 7.8, 0), 1.0, 1.0, 0.18, INKY).cyl(v(0, 8.0, 0), 0.55, 0.55, 0.9, Color("fff0b0"), 0, 1.9).cyl(v(0, 8.9, 0), 0.8, 0.05, 0.7, Color("d8483a")).light(v(0, 8.4, 0), Color("ffeab0"), 4.0, 16.0)
		"d_pillow":
			m.size = v(4.4, 3, 3)
			m.box(v(0, 0.35, 0), v(5.0, 0.7, 3.4), Color("8a7a90"), 2)
			if not o.get("bare", false): # or it's only the plinth
				m.at(v(0, 1.7, 0), v(-24, 0, 5)).soft(v(0, 0, 0), v(4.4, 1.5, 2.7), 0.75, Color("e8f0ff"), 15, 0.05, 10, 18)
				for i in 5: m.box(v(-1.7 + i * 0.85, 0.0, 0), v(0.12, 1.52, 2.4), Color("7aa8e0"), 15)
			m.at().box(v(0, 0.4, 1.74), v(4.2, 0.5, 0.06), Color("2a5a7a")).say(v(0, 0.4, 1.79), v(0, 0, 0), "WORLD'S LARGEST PILLOW", 0.32, Color("ffe8a0")).light(v(0, 1.4, 2.6), Color("ffe8c0"), 1.4, 5.0)
			m.box(v(0, 0.4, -1.74), v(4.2, 0.5, 0.06), Color("2a5a7a")).say(v(0, 0.4, -1.79), v(0, 180, 0), "WORLD'S LARGEST PILLOW", 0.32, Color("ffe8a0")).light(v(0, 1.4, -2.6), Color("ffe8c0"), 1.4, 5.0) # for whoever's behind it, and that's you
		"d_stand":
			m.size = v(3.4, 2.6, 1.6)
			m.box(v(0, 0.55, 0), v(3.2, 1.1, 1.2), Color("4a8a9a"), 17).box(v(0, 1.12, 0.05), v(3.4, 0.08, 1.4), WHITE)
			for x: float in [-1.6, 1.6]: m.box(v(x, 1.4, -0.5), v(0.1, 2.8, 0.1), WHITE)
			for i in 8: m.at(v(-1.4 + i * 0.4, 2.7, 0.1), v(18, 0, 0)).box(v(0, 0, 0), v(0.4, 0.06, 1.8), Color("ff7a90") if i % 2 else WHITE, 15).at()
			m.box(v(0, 0.6, 0.62), v(2.8, 0.56, 0.04), INKY).say(v(0, 0.6, 0.65), v(0, 0, 0), "I SLEPT HERE", 0.42, Color("ffe08a"))
			m.box(v(0, 0.6, -0.62), v(2.8, 0.56, 0.04), INKY).say(v(0, 0.6, -0.65), v(0, 180, 0), "I SLEPT HERE", 0.42, Color("ffe08a"))
			for i in 6: m.soft(v(-1.3 + i * 0.5, 1.26, 0.2), v(0.34, 0.2, 0.3), 0.08, hue(i * 0.17), 15)
			m.light(v(0, 2.2, 0.8), Color("ffe0b0"), 1.4, 5.0)
		"d_cart": # hers, or theirs
			m.size = v(1.5, 1.2, 0.7)
			var body := Color("c8303a") if o.has("red") else Color("e8b83a") if o.has("gold") else Color("2a8a80") if o.has("green") else Color("f08ab8") if o.has("pink") else Color("8a9aa8")
			var shiny := 0.06 if o.has("gold") else 0.0
			m.box(v(0, 0.22, 0), v(1.5, 0.06, 0.66), body, 0, shiny).box(v(0, 0.62, 0), v(1.4, 0.05, 0.62), body, 0, shiny).box(v(0, 1.02, 0), v(1.5, 0.06, 0.66), body.lightened(0.25), 0, shiny)
			for x: float in [-0.7, 0.7]:
				for z: float in [-0.29, 0.29]: m.box(v(x, 0.6, z), v(0.05, 0.86, 0.05), Color("d8e0e4")).ball(v(x, 0.09, z), v(0.09, 0.09, 0.05), INKY)
			for i in 5: m.soft(v(-0.42, 0.32 + i * 0.075, 0), v(0.5, 0.07, 0.5), 0.03, [WHITE, Color("ffb0c0"), WHITE, Color("a0d8e0"), WHITE][i], 15)
			for i in 4: m.soft(v(0.3, 0.7 + i * 0.075, 0), v(0.56, 0.07, 0.5), 0.03, [Color("ffe0a0"), WHITE, Color("c0b0f0"), WHITE][i], 15)
			for i in 4: m.cyl(v(-0.55 + i * 0.2, 1.05, 0.12), 0.06, 0.05, 0.22, hue(0.1 + i * 0.22), 0, 0.15, 7)
			if not o.has("lent"): m.ball(v(0.42, 1.22, -0.04), v(0.17, 0.17, 0.17), Color("fff0b0"), 0, 1.4).light(v(0.42, 1.5, 0.2), Color("ffeab0"), 0.8, 3.0) # somebody left a small moon
			m.soft(v(0.98, 0.65, 0), v(0.42, 0.95, 0.56), 0.12, Color("5a7ab0") if shiny == 0.0 else body.darkened(0.3), 15)
			m.bar(v(-0.86, 0.15, -0.1), v(-0.95, 1.9, -0.2), 0.03, Color("c89a5a")).ball(v(-0.86, 0.14, -0.1), v(0.2, 0.1, 0.16), WHITE, 15)
			if o.has("duck"): m.ball(v(-0.2, 1.52, 0.14), v(0.2, 0.15, 0.15), Color("ffd02a"), 0, 0.05).ball(v(-0.36, 1.7, 0.14), v(0.12, 0.12, 0.12), Color("ffd02a"), 0, 0.05).ball(v(-0.49, 1.68, 0.14), v(0.08, 0.03, 0.06), Color("ff8a3a")).ball(v(-0.42, 1.74, 0.23), v(0.02, 0.025, 0.02), INKY)
			if o.has("bell"): m.ball(v(-0.72, 1.16, 0.2), v(0.13, 0.13, 0.13), Color("f0b830"), 0, 0.1).ball(v(-0.72, 1.3, 0.2), v(0.04, 0.04, 0.04), Color("8a5a1a"))
			if o.has("flag"): m.bar(v(0.72, 0.9, -0.3), v(0.72, 2.7, -0.3), 0.025, CARD).box(v(0.42, 2.46, -0.3), v(0.58, 0.4, 0.03), Color("e85a6a"), 15, 0.2).soft(v(0.42, 2.46, -0.27), v(0.3, 0.18, 0.06), 0.05, WHITE, 0, 0.3)
			if o.has("lamp"): m.bar(v(0.1, 1.04, -0.26), v(0.1, 1.8, -0.26), 0.025, Color("c8a050")).cyl(v(0.1, 1.72, -0.2), 0.24, 0.12, 0.26, Color("7ae0c0"), 15, 0.5, 12).light(v(0.1, 1.8, 0.3), Color("ffe8b0"), 0.6, 7.0)
			if o.has("ball"): m.bar(v(-0.6, 1.0, -0.3), v(-0.6, 2.5, -0.3), 0.025, Color("c8a050")).bar(v(-0.6, 2.5, -0.3), v(-0.2, 2.5, -0.1), 0.025, Color("c8a050")).ball(v(-0.2, 2.22, -0.1), v(0.24, 0.24, 0.24), Color("e0e8ff"), 14, 0.25, 7, 12).light(v(-0.2, 2.0, 0.4), Color("ffb0f0"), 0.5, 5.0)
			if o.has("wings"):
				for z: float in [-1.0, 1.0]:
					for i in 4: m.at(v(0.1 + i * 0.14, 0.95 + i * 0.05, z * (0.5 + i * 0.13)), v(z * (24.0 + i * 9.0), 0, -18)).ball(v(0, 0, 0), v(0.34 - i * 0.05, 0.05, 0.3), WHITE, 15, 0.35).at()
		"d_pants": # and nobody in them
			var k := Color("e8b83a")
			m.size = v(0.8, 1.2, 0.5)
			m.soft(v(0, 0.98, 0), v(0.72, 0.36, 0.42), 0.12, k, 4).box(v(0, 1.17, 0), v(0.74, 0.08, 0.44), Color("7a2a5a"), 4).box(v(0, 1.17, 0.23), v(0.16, 0.12, 0.03), Color("f0d060"))
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 0.19, 0.88, 0), v(x * 0.26, 0.42, 0.12 * x), 0.17, k, 4).ball(v(x * 0.26, 0.4, 0.12 * x), v(0.24, 0.2, 0.24), k.lightened(0.1), 4).cyl(v(x * 0.26, 0.2, 0.12 * x), 0.15, 0.17, 0.08, Color("7a2a5a"), 4)
				for i in 3: m.ball(v(x * (0.3 + i * 0.03), 0.86 - i * 0.14, 0.17 + i * 0.03 * x), v(0.05, 0.05, 0.03), Color("f05a9a"), 0, 0.3)
		"d_wave": # a row of painted waves on a rail
			var w: float = o.get("w", 9.0)
			var k := int(w / 0.75)
			for i in k: m.ball(v(-w / 2 + 0.375 + i * 0.75, 0.3, 0), v(0.45, 0.52, 0.07), c, 15, g).ball(v(-w / 2 + 0.46 + i * 0.75, 0.42, 0.06), v(0.27, 0.32, 0.05), c.lightened(0.45), 15, g).ball(v(-w / 2 + 0.54 + i * 0.75, 0.52, 0.11), v(0.13, 0.15, 0.03), WHITE, 0, maxf(g, 0.2))
			m.box(v(0, 0.14, 0.02), v(w, 0.26, 0.05), c, 0, g).box(v(0, 0.04, 0.1), v(w, 0.06, 0.12), CARD, 1)
		"d_card": # a flat painted thing on a stick or a string
			var y: float = o.get("y", 2.0)
			var s: float = o.get("s", 1.0)
			fish(m, v(0, y, 0), s, c, g, int(o.get("p", 0)))
			if o.get("hang", true): m.bar(v(0, y + 0.3 * s, 0), v(0, 6.0, 0), 0.012, WHITE)
			else: m.bar(v(0, 0, 0), v(0, y, 0), 0.03, CARD)
		"d_jelly":
			var y: float = o.get("y", 2.0)
			var s: float = o.get("s", 1.0)
			m.ball(v(0, y, 0), v(0.55, 0.42, 0.55) * s, c, 0, 1.2).ball(v(0, y + 0.1 * s, 0.1), v(0.3, 0.26, 0.3) * s, c.lightened(0.5), 0, 1.7)
			for i in 7:
				for j in 5: m.bar(v(cos(i * 0.9) * 0.34 * s + sin(j * 1.3 + i) * 0.07, y - 0.2 * s - j * 0.24 * s, sin(i * 0.9) * 0.34 * s), v(cos(i * 0.9) * 0.34 * s + sin((j + 1) * 1.3 + i) * 0.07, y - 0.2 * s - (j + 1) * 0.24 * s, sin(i * 0.9) * 0.34 * s), 0.028 * s, hue(c.h + 0.1 + i * 0.02), 0, 1.3, 4)
			m.light(v(0, y - 0.3, 0.3), c, 1.9, 5.0)
		"d_coral":
			m.size = v(0.8, 1, 0.8)
			for i in 9:
				var a := i * 2.4
				var h := 0.6 + (i * 5 % 7) * 0.17
				m.bar(v(cos(a) * 0.12, 0, sin(a) * 0.12), v(cos(a) * 0.5, h, sin(a) * 0.5), 0.09, hue(c.h + i * 0.025, 0.75), 0, 1.0, 6, 0.06).ball(v(cos(a) * 0.5, h, sin(a) * 0.5), v(0.12, 0.12, 0.12), hue(c.h + 0.12 + i * 0.02, 0.5), 0, 1.6)
			m.light(v(0, 0.8, 0.4), c, 1.2, 3.4)
		"d_boat": # the bed, launched
			m.size = v(2, 1, 3)
			var hull := Color(o.get("c", "8a5a3a"))
			m.soft(v(0, 0.32, 0.1), v(2.0, 0.62, 3.2), 0.3, hull, int(o.get("p", 1)), g * 0.4).box(v(0, 0.95, -1.42), v(2.0, 1.3, 0.12), hull.darkened(0.2), 1)
			m.soft(v(0, 0.62, 0.1), v(1.7, 0.3, 2.8), 0.12, WHITE, 15, g * 0.3).soft(v(0, 0.76, 0.55), v(1.8, 0.24, 1.9), 0.1, Color(o.get("q", "d85a6a")), 16, g * 0.5).soft(v(0, 0.86, -0.95), v(1.2, 0.25, 0.6), 0.12, WHITE, 15, g * 0.3)
			m.bar(v(0, 0.6, 1.2), v(0, 4.0, 1.2), 0.06, CARD)
			for i in 6: m.box(v(0.72 - i * 0.06, 1.75 + i * 0.36, 1.2), v(1.36 - i * 0.2, 0.36, 0.04), WHITE if i % 2 else Color(o.get("sail", "7ab0d8")), 15, g * 0.5)
		"d_lampwave":
			m.size = v(0.6, 2, 0.6)
			m.cyl(v(0, 0, 0), 0.3, 0.26, 0.08, INKY).cyl(v(0, 0, 0), 0.03, 0.03, 1.5, Color("c8a050")).cyl(v(0, 1.45, 0), 0.38, 0.22, 0.45, c, 15, 1.1, 14).light(v(0, 1.5, 0.3), c, 1.8, 5.5)
		# ---- breakfast
		"d_cakes":
			m.size = v(6, 4, 6)
			for i in 7: m.soft(v(sin(i * 1.9) * 0.3, 0.42 + i * 0.62, cos(i * 1.7) * 0.25), v(6.2 - i * 0.12, 0.6, 6.2 - i * 0.12), 0.3, Color("d8964a") if i % 2 else Color("e8b060"), 15, 0.0, 6, 26)
			m.ball(v(0, 4.75, 0), v(2.3, 0.16, 2.2), Color("a84a1a"), 0, 0.25, 6, 20).soft(v(0.1, 5.1, 0), v(1.3, 0.6, 1.2), 0.12, Color("ffe88a"), 0, 0.12)
			for q: Array in [[2.6, 1.6, 4.2], [1.0, 3.0, 3.4], [3.1, -0.4, 2.8], [-0.8, 3.1, 4.4], [2.0, 2.5, 4.5]]:
				m.bar(v(q[0], 4.6, q[1]), v(q[0] * 1.06, 4.6 - q[2], q[1] * 1.06), 0.32, Color("a84a1a"), 0, 0.25, 8).ball(v(q[0] * 1.06, 4.6 - q[2], q[1] * 1.06), v(0.4, 0.42, 0.4), Color("b85a22"), 0, 0.25).bar(v(q[0] * 0.5, 4.75, q[1] * 0.5), v(q[0], 4.6, q[1]), 0.3, Color("a84a1a"), 0, 0.25, 8)
		"d_egg":
			for i in 7: m.ball(v(cos(i * 0.9) * 1.0, 0.06, sin(i * 0.9) * 0.9), v(1.0, 0.1, 0.9), WHITE)
			m.ball(v(0, 0.2, 0), v(0.85, 0.5, 0.85), Color("ffb02a"), 0, 0.25)
		"d_bacon": # a road
			for i in 14:
				var y := 0.35 + sin(i * 0.95) * 0.28
				var y2 := 0.35 + sin((i + 1) * 0.95) * 0.28
				for z in 5: m.quad(v(i * 0.6, y, z * 0.3), v((i + 1) * 0.6, y2, z * 0.3), v((i + 1) * 0.6, y2, z * 0.3 + 0.3), v(i * 0.6, y, z * 0.3 + 0.3), [Color("a83a32"), Color("f0c8a0"), Color("b8443a"), Color("f0d0b0"), Color("98302a")][z]).quad(v(i * 0.6, y - 0.02, z * 0.3 + 0.3), v((i + 1) * 0.6, y2 - 0.02, z * 0.3 + 0.3), v((i + 1) * 0.6, y2 - 0.02, z * 0.3), v(i * 0.6, y - 0.02, z * 0.3), Color("80241f"))
		"d_fork":
			m.size = v(1, 5, 0.6)
			for x in 4: m.bar(v(-0.48 + x * 0.32, 0.0, 0), v(-0.48 + x * 0.32, 1.3, 0), 0.08, Color("d0d8e4"), 0, 0.1)
			m.soft(v(0, 1.6, 0), v(1.2, 0.8, 0.2), 0.1, Color("d0d8e4"), 0, 0.1).bar(v(0, 1.9, 0), v(0, 5.6, -0.3), 0.15, Color("d0d8e4"), 0, 0.1, 8, 0.24)
		"d_cup":
			m.size = v(3, 3, 3)
			m.cyl(v(0, 0, 0), 2.1, 2.3, 0.16, WHITE, 0, 0, 24).cyl(v(0, 0.15, 0), 1.1, 1.65, 2.2, Color("e85a6a"), 0, 0.05, 24).cyl(v(0, 2.3, 0), 1.5, 1.5, 0.06, Color("4a2a1a"), 19, 0.1, 24)
			ring(m, v(0, 2.38, 0), 1.62, 0.09, WHITE, 0, 24, true)
			m.at(v(1.75, 1.4, 0)); ring(m, v(0.1, 0, 0), 0.62, 0.14, Color("e85a6a"), 0.05, 14); m.at()
			for i in 6: m.ball(v(sin(i * 1.1) * 0.5, 3.0 + i * 0.55, cos(i * 1.4) * 0.3), Vector3.ONE * (0.45 - i * 0.045), Color("f0e8f8"), 0, 0.3)
		"d_toast":
			m.size = v(2, 0.5, 2)
			m.soft(v(0, 0.22 + n * 0.42, 0), v(2.3, 0.42, 2.1), 0.2, Color("a8682a"), 15).soft(v(0, 0.35 + n * 0.42, 0), v(1.95, 0.22, 1.75), 0.1, Color("f0c880"), 12)
			if n % 2: m.ball(v(0.2, 0.47 + n * 0.42, 0.1), v(0.75, 0.05, 0.6), Color("c82a4a"), 0, 0.3)
		"d_berry":
			m.size = v(0.8, 0.85, 0.8)
			m.ball(v(0, 0.42, 0), v(0.46, 0.42, 0.46), c, 0, 0.1).cyl(v(0, 0.78, 0), 0.2, 0.26, 0.1, c.darkened(0.3), 0, 0, 6)
		# ---- telephones
		"d_phonetree":
			m.size = v(0.8, 5, 0.8)
			var h := 3.4 + (n % 3) * 0.7
			for i in 6: m.bar(v(sin(i * 0.8 + n) * 0.18, i * h / 6, 0), v(sin((i + 1) * 0.8 + n) * 0.18, (i + 1) * h / 6, 0), 0.24 - i * 0.02, Color("5a3a6a"), 17)
			for i in 6:
				var a := i * TAU / 6 + n
				var e := v(cos(a) * 1.5, h + 0.2 + (i % 2) * 0.4, sin(a) * 1.5)
				m.bar(v(0, h - 0.4, 0), e, 0.09, Color("5a3a6a")).ball(e + v(0, 0.25, 0), v(0.95, 0.5, 0.95), hue(0.47 + (i + n) * 0.03, 0.6, 0.6), 15, 0.18)
				if o.get("bare", 0): continue
				m.bar(e + v(0, -0.1, 0), e + v(0.06, -1.0, 0), 0.05, INKY.lightened(0.15), 0, 0.0, 4)
				var p := e + v(0, -1.25, 0)
				var k := hue(0.95 + (i * 3 + n) * 0.13, 0.7)
				m.box(p, v(0.15, 0.5, 0.13), k, 0, 0.55).ball(p + v(0, 0.26, 0.1), v(0.14, 0.12, 0.13), k, 0, 0.55, 4, 6).ball(p + v(0, -0.26, 0.1), v(0.14, 0.12, 0.13), k, 0, 0.55, 4, 6)
			m.ball(v(0, h + 0.7, 0), v(1.1, 0.65, 1.1), hue(0.45 + n * 0.02, 0.6, 0.6), 15, 0.18)
			if not o.get("dark", false): m.light(v(0, h - 1.0, 0.8), hue(0.95 + n * 0.17), 1.6, 5.0)
		"d_bigphone":
			m.size = v(3, 2, 2.4)
			m.soft(v(0, 0.7, 0), v(3.2, 1.4, 2.6), 0.45, Color("d8384a"), 0, 0.12).at(v(0, 1.5, 0.36), v(14, 0, 0)).cyl(v(0, -0.5, 0), 1.04, 1.0, 0.5, Color("b82c3e"), 0, 0.12, 22).cyl(v(0, 0, 0), 0.95, 0.95, 0.08, WHITE, 0, 0.3, 22)
			for i in 10: m.cyl(v(cos(i * 0.55 - 0.4) * 0.68, 0.1, -sin(i * 0.55 - 0.4) * 0.68), 0.15, 0.15, 0.05, INKY, 0, 0, 10)
			m.cyl(v(0, 0.1, 0), 0.32, 0.32, 0.06, Color("ffe08a"), 0, 0.8).at()
			if o.get("off", false): m.at(v(-1.9, -0.1, 1.35), v(0, 0, 68)) # off the hook, and leaning on it
			m.soft(v(0, 2.15, -0.5), v(3.6, 0.42, 0.5), 0.2, Color("d8384a"), 0, 0.12)
			for x: float in [-1.5, 1.5]: m.ball(v(x, 1.9, -0.45), v(0.5, 0.42, 0.5), Color("d8384a"), 0, 0.12)
			m.at().light(v(0, 2.2, 1.8), Color("ff9090"), 1.4, 5.0)
		"d_ringing":
			for i in 3: ring(m, v(0, 0.06, 0), 0.6 + i * 0.45, 0.03, c, 1.5 - i * 0.35, 22, true)
		# ---- the dog
		"d_ball":
			var r: float = o.get("r", 0.5)
			m.size = v(r, r, r) * 1.6
			m.ball(v(0, r, 0), Vector3.ONE * r, Color("d0f03a"), 15, 0.08, 10, 16)
			for i in 14:
				var a := i * TAU / 14; var b := (i + 1) * TAU / 14
				var f := func(t: float) -> Vector3: return v(0, r, 0) + v(cos(t), sin(t) * 0.8, sin(t * 2.0) * 0.5 + 0.35).normalized() * r
				m.bar(f.call(a), f.call(b), r * 0.05, WHITE)
		"d_boot":
			m.size = v(1.6, 6, 3)
			m.soft(v(0, 0.55, 0.6), v(1.7, 1.1, 3.4), 0.5, Color("2a2430"), 0).box(v(0, 0.1, 0.6), v(1.75, 0.2, 3.4), Color("100e16")).soft(v(0, 1.5, -0.35), v(1.6, 1.4, 1.5), 0.4, WHITE, 15).cyl(v(0, 2.0, -0.35), 0.95, 1.2, 7.0, Color("4a6aa8"), 15, 0, 16)
			m.box(v(0.98, 5.0, -0.35), v(0.3, 7.0, 0.2), Color("c83a3a"), 15)
			for i in 3: m.bar(v(-0.4, 1.05 - i * 0.02, 0.5 + i * 0.32), v(0.4, 1.05 - i * 0.02, 0.62 + i * 0.32), 0.05, WHITE)
		"d_squirrel":
			m.size = v(2, 4, 2)
			var k := Color("ffb84a")
			m.cyl(v(0, 0, 0), 1.6, 1.4, 0.9, Color("8a80a0"), 13, 0, 14).cyl(v(0, 0.9, 0), 1.2, 1.2, 0.15, Color("ffe08a"), 0, 0.4, 14)
			m.ball(v(0, 1.95, 0), v(0.65, 0.95, 0.6), k, 0, 0.25).ball(v(0, 3.15, 0.18), v(0.46, 0.44, 0.5), k, 0, 0.25)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 0.27, 3.62, 0.1), v(0.12, 0.22, 0.1), k, 0, 0.25).ball(v(x * 0.35, 2.3, 0.55), v(0.16, 0.16, 0.36), k, 0, 0.25).ball(v(x * 0.2, 3.25, 0.62), v(0.07, 0.09, 0.05), INKY).ball(v(x * 0.4, 1.2, 0.35), v(0.3, 0.2, 0.5), k, 0, 0.25)
			m.ball(v(0, 2.3, 0.95), v(0.24, 0.3, 0.24), Color("a8683a"))
			for i in 9: m.ball(v(0, 1.3 + i * 0.36, -0.85 - sin(i * 0.38) * 0.7), Vector3.ONE * (0.42 + sin(i * 0.36) * 0.28), k.lightened(0.1), 15, 0.25)
			m.light(v(0, 3.0, 2.0), Color("ffd880"), 2.4, 7.0)
		"d_dog":
			m.size = v(0.6, 0.8, 1.0)
			var k := Color("c88a4a")
			m.soft(v(0, 0.5, 0), v(0.44, 0.4, 0.95), 0.2, k, 15).ball(v(0, 0.82, 0.55), v(0.24, 0.23, 0.26), k, 15).ball(v(0, 0.74, 0.8), v(0.13, 0.11, 0.16), WHITE, 15).ball(v(0, 0.8, 0.95), v(0.05, 0.04, 0.04), INKY).bar(v(0, 0.6, -0.45), v(0.1, 1.05, -0.7), 0.06, k, 15).box(v(0, 0.64, 0.84), v(0.09, 0.03, 0.12), Color("ff7a90"))
			for x: float in [-1.0, 1.0]:
				m.ball(v(x * 0.24, 0.8, 0.5), v(0.07, 0.2, 0.12), k.darkened(0.35), 15).ball(v(x * 0.1, 0.88, 0.77), v(0.035, 0.04, 0.03), INKY)
				for z: float in [-0.35, 0.35]: m.bar(v(x * 0.15, 0.4, z), v(x * 0.15, 0.03, z), 0.07, k, 15)
			ring(m, v(0, 0.66, 0.42), 0.2, 0.04, Color("e83a4a"), 0.3, 12)
		"d_hydrant":
			m.size = v(1.4, 3, 1.4)
			m.cyl(v(0, 0, 0), 0.95, 0.95, 0.25, Color("a82a2a")).cyl(v(0, 0.2, 0), 0.7, 0.7, 2.2, Color("d83a32"), 0, 0.08, 16).ball(v(0, 2.4, 0), v(0.8, 0.55, 0.8), Color("d83a32"), 0, 0.08).ball(v(0, 3.0, 0), v(0.2, 0.2, 0.2), Color("ffe08a"), 0, 0.4)
			for x: float in [-1.0, 1.0]: m.bar(v(0, 1.6, 0), v(x * 1.0, 1.6, 0), 0.3, Color("ffe08a"), 0, 0.3, 10)
			m.bar(v(0, 1.5, 0), v(0, 1.5, 0.95), 0.36, Color("ffe08a"), 0, 0.3, 10)
		"d_bone": 
			m.bar(v(-0.9, 0.2, 0), v(0.9, 0.2, 0), 0.16, WHITE, 0, 0.1, 8)
			for x: float in [-1.0, 1.0]:
				for z: float in [-0.16, 0.16]: m.ball(v(x * 0.95, 0.22, z), v(0.24, 0.22, 0.24), WHITE, 0, 0.1)
		# ---- luggage city
		"d_case":
			var w: float = o.get("w", 2.0); var h: float = o.get("h", 3.0); var d: float = o.get("d", 1.4)
			m.size = v(w, h, d)
			m.soft(v(0, h / 2, 0), v(w, h, d), 0.12, c, int(o.get("p", 15)))
			for x: float in [-0.3, 0.3]: m.box(v(x * w, h / 2, 0), v(0.12, h + 0.03, d + 0.04), Color("6a4428"), 15).box(v(x * w, h * 0.8, d / 2 + 0.03), v(0.2, 0.16, 0.05), Color("e8c050"), 0, 0.3)
			m.bar(v(-0.25, h, 0), v(-0.25, h + 0.25, 0), 0.05, Color("6a4428")).bar(v(0.25, h, 0), v(0.25, h + 0.25, 0), 0.05, Color("6a4428")).bar(v(-0.28, h + 0.25, 0), v(0.28, h + 0.25, 0), 0.07, Color("6a4428"))
			var rows := int(h / 0.85); var cols := int((w - 0.3) / 0.55); var cz := int((d - 0.3) / 0.55)
			for y in rows:
				for x in cols:
					var lit := (x * 7 + y * 5 + n * 3) % 5 != 0
					m.box(v((x - (cols - 1) / 2.0) * 0.55, 0.55 + y * 0.85, d / 2 + 0.02), v(0.27, 0.4, 0.05), Color("ffd878") if lit else Color("3a3450"), 0, 1.3 if lit else 0.0)
				for z in cz:
					var lit := (z * 5 + y * 3 + n) % 4 != 0
					m.box(v(w / 2 + 0.02, 0.55 + y * 0.85, (z - (cz - 1) / 2.0) * 0.55), v(0.05, 0.4, 0.27), Color("ffc868") if lit else Color("3a3450"), 0, 1.3 if lit else 0.0)
			m.soft(v(0, 0.42, d / 2 + 0.03), v(0.45, 0.84, 0.06), 0.03, hue(n * 0.21, 0.6, 0.8), 0, 0.3)
			if n % 2 == 0: m.light(v(0, 1.2, d / 2 + 0.8), Color("ffc870"), 1.1, 4.0)
		"d_tag":
			m.bar(v(0, 0, 0), v(0, 2.6, 0), 0.05, INKY).box(v(0.6, 2.3, 0), v(1.2, 0.6, 0.05), Color("f0d8a0")).say(v(0.62, 2.3, 0.04), v(0, 0, 0), o.get("t", "LOST"), 0.3, INKY).ball(v(0.12, 2.3, 0.03), v(0.06, 0.06, 0.02), Color("c83a3a"))
		"d_carousel":
			for i in 28:
				var a := i * TAU / 28; var b := (i + 1) * TAU / 28
				var rx := 9.5; var rz := 5.4
				m.quad(v(cos(b) * rx, 0.16, sin(b) * rz), v(cos(b) * (rx - 1.5), 0.16, sin(b) * (rz - 1.5)), v(cos(a) * (rx - 1.5), 0.16, sin(a) * (rz - 1.5)), v(cos(a) * rx, 0.16, sin(a) * rz), Color("3a3a48") if i % 2 else Color("4a4a5c"), 13)
				m.bar(v(cos(a) * rx, 0.16, sin(a) * rz), v(cos(b) * rx, 0.16, sin(b) * rz), 0.09, Color("ffe08a"), 0, 0.6).bar(v(cos(a) * (rx - 1.5), 0.16, sin(a) * (rz - 1.5)), v(cos(b) * (rx - 1.5), 0.16, sin(b) * (rz - 1.5)), 0.07, Color("ffe08a"), 0, 0.6)
		# ---- the laundry of the planets
		"d_washer":
			m.size = v(3.4, 4, 2.4)
			m.soft(v(0, 2.0, 0), v(3.5, 4.0, 2.5), 0.2, Color(o.get("w", "e0e8f0")), 0, 0.03).box(v(0, 3.55, 1.27), v(3.2, 0.5, 0.06), Color("4a5a78"))
			for i in 4: m.ball(v(-1.2 + i * 0.4, 3.55, 1.33), v(0.12, 0.12, 0.06), hue(i * 0.27), 0, 1.4)
			ring(m, v(0, 1.75, 1.3), 1.22, 0.16, Color("9aa8bc"), 0, 24)
			m.ball(v(0, 1.75, 1.0), v(1.15, 1.15, 0.42), Color("1a2a5a"), 0, 0.5)
			var k := c
			m.ball(v(0, 1.7, 1.15), v(0.82, 0.82, 0.55), k, 0, 0.75, 10, 16)
			if n == 1: ring(m, v(0, 1.7, 1.45), 1.02, 0.07, Color("ffe8b0"), 1.0, 22, false)
			for i in 9: m.ball(v(sin(i * 2.4) * 0.95, 1.75 + cos(i * 2.4) * 0.9, 1.48), Vector3.ONE * (0.09 + (i % 3) * 0.05), WHITE, 0, 1.0)
			for i in 5: m.ball(v(sin(i * 1.8 + n) * 0.6, 1.7 + cos(i * 2.9 + n) * 0.5, 1.62), v(0.2, 0.13, 0.07), k.lightened(0.3), 0, 0.7)
			m.light(v(0, 1.7, 2.6), k, 2.0, 5.5)
		"d_line": # wet moons, pegged out
			var w := 13.0
			for x: float in [-w / 2, w / 2]: m.bar(v(x, 0, 0), v(x, 4.4, 0), 0.1, CARD, 1)
			for i in 14:
				var x0 := -w / 2 + i * w / 14; var x1 := x0 + w / 14
				m.bar(v(x0, 4.3 - (1.0 - pow(x0 / (w / 2), 2)) * 0.6, 0), v(x1, 4.3 - (1.0 - pow(x1 / (w / 2), 2)) * 0.6, 0), 0.03, WHITE)
			for i in 0 if o.get("bare", 0) else 7:
				var x := -w / 2 + 1.1 + i * 1.8
				var y := 3.0 - (1.0 - pow(x / (w / 2), 2)) * 0.6
				var r := 0.62
				m.box(v(x, y + r + 0.1, 0), v(0.09, 0.3, 0.12), CARD, 1)
				if i == 0 or i == 6: moon(m, v(x + 0.15, y, 0), r * 0.75, Color("fff0b8"), 1.0)
				else:
					m.ball(v(x, y, 0), v(r, r, 0.3), Color("f0e8c8").lerp(Color("a0a8d8"), absf(i - 3) * 0.3), 0, 0.85 - absf(i - 3) * 0.15, 9, 16)
					for j in 3: m.ball(v(x + sin(j * 2.3 + i) * 0.3, y + cos(j * 2.3 + i) * 0.28, 0.26), v(0.12, 0.1, 0.05), Color("c8b890"), 0, 0.4)
				m.ball(v(x, 0.03, 0.1), v(0.35, 0.03, 0.25), Color("fff0c0"), 0, 0.6)
			m.light(v(-3.5, 2.6, 1.5), Color("ffeebc"), 1.5, 6.0).light(v(3.5, 2.6, 1.5), Color("ffeebc"), 1.5, 6.0)
		"d_basket":
			m.size = v(1.6, 1, 1.2)
			m.cyl(v(0, 0, 0), 0.75, 0.95, 0.85, Color("e0b070"), 16, 0, 16)
			for i in 6: m.ball(v(sin(i * 2.4) * 0.5, 0.95 + (i % 2) * 0.2, cos(i * 2.4) * 0.5), Vector3.ONE * 0.34, hue(i * 0.17 + n * 0.1, 0.55), 0, 0.6)
			m.light(v(0, 1.5, 0.3), Color("ffd0f0"), 0.8, 3.0)
		"d_star":
			for i in 5: m.bar(v(0, 0, 0), v(sin(i * TAU / 5) * 0.4, cos(i * TAU / 5) * 0.4, 0) * float(o.get("s", 1.0)), 0.13 * float(o.get("s", 1.0)), c, 0, 1.3, 6, 0.02)
			if o.get("lit", 0): m.ball(v(0, 0, 0), v(0.26, 0.26, 0.2), WHITE, 0, 1.6).light(v(0, 0.3, 0.3), c, 2.0, 4.5)
		"d_suds":
			for i in 22: m.ball(v(sin(i * 2.4) * 0.16 * i * 0.6, 0.12 + (i % 4) * 0.12, cos(i * 2.4) * 0.12 * i * 0.6), Vector3.ONE * (0.2 + (i % 5) * 0.07), Color("e8f4ff"), 0, 0.4)
		# ---- the lamps have come to see you
		"d_seatlamp":
			m.size = v(0.7, 1.4, 0.7)
			m.soft(v(0, 0.45, 0.05), v(0.66, 0.2, 0.6), 0.08, Color("a82a4a"), 15).soft(v(0, 0.8, 0.34), v(0.66, 0.9, 0.14), 0.07, Color("a82a4a"), 15)
			m.ball(v(0, 0.75, 0), v(0.17, 0.24, 0.17), hue(n * 0.13, 0.5, 0.8)).cyl(v(0, 0.95, 0), 0.03, 0.03, 0.25, Color("c8a050")).cyl(v(0, 1.15, 0), 0.34, 0.2, 0.36, hue(0.05 + n * 0.09, 0.35), 15, 0.95, 12)
			if n % 3 == 0: m.light(v(0, 1.4, -0.2), hue(0.08 + n * 0.09, 0.3), 0.8, 3.0)
		"d_stage":
			m.size = v(14, 1, 5)
			m.box(v(0, 0.35, 0), v(14, 0.7, 5), Color("9a6a3a"), 1).box(v(0, 0.35, 2.52), v(14, 0.7, 0.06), Color("7a1a34"), 15)
			for i in 26: m.cyl(v(-6.5 + i * 0.52, 0.7, -2.2 + (i % 2) * 0.16), 0.3, 0.3, 6.5, Color("a81a3a") if i % 2 else Color("c82a4a"), 15, 0.05, 8)
			for i in 14: m.ball(v(-6.5 + i * 1.0, 6.7, -1.9), v(0.62, 0.75, 0.3), Color("e8b040"), 15, 0.15)
			for i in 9: m.ball(v(-6 + i * 1.5, 0.78, 2.3), v(0.18, 0.14, 0.14), Color("fff0b0"), 0, 1.6)
			m.light(v(0, 4.0, 2.0), Color("ffe8b0"), 4.0, 10.0)
		"d_piano":
			m.size = v(3, 2, 2)
			m.soft(v(0, 0.95, 0), v(2.8, 0.5, 2.2), 0.15, Color("e8508a"), 0, 0.12).at(v(-1.0, 1.7, -0.3), v(0, 0, 38)).box(v(0.7, 0.2, 0), v(2.4, 0.07, 2.0), Color("f06a9a"), 0, 0.15).at()
			for q: Array in [[-1.1, -0.8], [1.1, -0.8], [0, 0.9]]: m.bar(v(q[0], 0.75, q[1]), v(q[0], 0, q[1]), 0.1, Color("e8508a"))
			m.box(v(0, 0.98, 1.2), v(2.6, 0.1, 0.4), WHITE)
			for i in 12: if i % 7 not in [2, 6]: m.box(v(-1.15 + i * 0.21, 1.06, 1.1), v(0.1, 0.07, 0.24), INKY)
	return true
