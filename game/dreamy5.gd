class_name Dreamy5
extends Dreamy4
## What the fourth lot of dreams is made of: a desert of socks, a lake that tells the time, pears as big as cars,
## an exam in a field, vegetables with people in, and breakfast, in space.

const LEAF := Color("4a7a3a")


## A knitted tube, bent, with a heel and a toe. It goes from `a`, and lies along +x.
static func sock_(m: Kit.Mesher, a: Vector3, s: float, c: Color, w: Color, g := 0.04) -> void:
	for i in 9:
		var k := i / 8.0
		m.soft(a + v(-3.4 + k * 4.4, 0.95 + (1.0 - k) * 0.5 + sin(k * 3.0) * 0.12, sin(k * 4.0) * 0.4) * s, v(0.78, 1.7 - k * 0.2, 2.1) * s, 0.35 * s, w if i in [1, 3] else c, 15, g, 5, 12)
	m.ball(a + v(1.5, 0.85, -0.5) * s, v(1.1, 0.95, 1.1) * s, w, 15, g, 8, 12)
	for i in 5: m.soft(a + v(2.2 + i * 0.1, 0.8, 0.5 + i * 0.75) * s, v(1.9, 1.5 - i * 0.06, 0.9) * s, 0.4 * s, c, 15, g, 5, 12)
	m.ball(a + v(2.65, 0.75, 4.1) * s, v(0.98, 0.74, 0.95) * s, w, 15, g, 8, 12)
	m.ball(a + v(-3.86, 1.45, 0.0) * s, v(0.12, 0.72, 0.86) * s, c.darkened(0.6), 15, 0, 6, 12)


## Leaves on a stalk, for the tops of vegetables.
static func tuft(m: Kit.Mesher, p: Vector3, n: int, long: float, c: Color, wide := 0.4) -> void:
	for i in n:
		var a := i * TAU / n + 0.4
		m.at(p, v(0, rad_to_deg(a), 0)).bar(v(0, 0, 0), v(0, long * 0.7, long * 0.35), 0.09 * long, c.darkened(0.2)).ball(v(0, long * 0.95, long * 0.62), v(wide, long * 0.42, wide * 0.4) , c, 15, 0.03, 6, 10)
	m.at()


static func door_(m: Kit.Mesher, p: Vector3, s := 1.0) -> void:
	m.box(p + v(0, 1.0, 0) * s, v(1.35, 2.1, 0.3) * s, Color("d8c8a8"), 13).box(p + v(0, 0.92, 0.12) * s, v(1.0, 1.8, 0.16) * s, Color("2a7a72"), 1).ball(p + v(0.34, 0.9, 0.24) * s, Vector3.ONE * 0.07 * s, GOLD, 0, 0.4)
	m.bar(p + v(0, 2.3, 0.1) * s, p + v(0, 2.3, 0.6) * s, 0.04 * s, INKY).ball(p + v(0, 2.15, 0.6) * s, v(0.16, 0.22, 0.16) * s, Color("ffce80"), 0, 1.8)


static func pear_(m: Kit.Mesher, p: Vector3, s: float, g := 0.06) -> void:
	m.ball(p + v(0, 1.0, 0) * s, v(1.0, 0.98, 1.0) * s, Color("a8b840"), 15, g, 10, 18).ball(p + v(0, 1.85, 0) * s, v(0.64, 0.86, 0.64) * s, Color("b8c44a"), 15, g, 9, 16)
	m.ball(p + v(0.44, 1.15, 0.48) * s, v(0.5, 0.62, 0.42) * s, Color("c8784a"), 15, g, 7, 12)
	m.bar(p + v(0, 2.6, 0) * s, p + v(0.14, 3.1, 0) * s, 0.07 * s, Color("5a4030"))
	m.at(p + v(0.1, 2.85, 0) * s, v(0, 20, -50)).ball(v(0, 0.42, 0) * s, v(0.24, 0.48, 0.07) * s, LEAF, 15, 0.05).at()


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---- socks
		"d_bigsock":
			m.size = v(8, 3, 6)
			sock_(m, v(0, 0, -1.0), 1.0, c, Color(o.get("w", "c84a4a")))
		"d_wool": # it's got to be rolled
			m.size = v(0, 0, 0)
			m.ball(v(0, 0, 0), Vector3.ONE * 2.7, Color("e8dcc4"), 15, 0.08, 14, 22)
			for i in 26:
				var a := v(sin(i * 2.4), cos(i * 1.7), sin(i * 0.9 + 1.0)).normalized()
				var b := a.cross(v(cos(i), 0.4, sin(i * 1.3))).normalized()
				var d := a.cross(b)
				for j in 7:
					var q := j * 0.32 - 1.0
					var r := (j + 1) * 0.32 - 1.0
					m.bar((a * cos(q) + b * sin(q) + d * 0.12) .normalized() * 2.74, (a * cos(r) + b * sin(r) + d * 0.12).normalized() * 2.74, 0.13, Color("f8eedc") if i % 3 else Color("d0bfa0"), 15, 0.08, 5)
		"d_needles": # knitting, with nobody at it
			m.size = v(9, 9, 3)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 5.4, 0, 0), v(-x * 2.6, 11.0, 0.3 * x), 0.3, Color("c8d0dc"), 0, 0.1, 8, 0.2).ball(v(-x * 2.7, 11.2, 0.3 * x), Vector3.ONE * 0.8, Color("d84a5a"), 0, 0.2)
			for i in 9:
				for j in 4: m.soft(v(-3.4 + i * 0.85, 1.0 + j * 1.0 + sin(i * 0.7) * 0.2, 0.0), v(0.8, 1.02, 0.42), 0.2, [Color("e0a040"), Color("3a8a8a"), Color("e8dcc4"), Color("c84a4a")][j], 15, 0.06, 4, 8)
			m.light(v(0, 5, 4), Color("ffd8a0"), 2.6, 12.0)
		"d_yarnbit":
			m.size = v(0, 0, 0)
			m.bar(v(sin(n) * 0.2, 0, -0.8), v(0, 0.04, 0.8), 0.13, Color("f8eedc"), 15, 0.1, 6)
		"d_loner": # a sock, standing up for itself
			m.size = v(0.9, 1.8, 0.9)
			var k := hue(n * 0.21 + 0.55, 0.45, 0.8)
			for i in 6: m.soft(v(0, 0.6 + i * 0.2, 0), v(0.66, 0.22, 0.54), 0.1, k if i % 2 else k.lightened(0.45), 15, 0.1, 4, 10)
			m.soft(v(0, 0.3, 0.24), v(0.66, 0.56, 1.1), 0.24, k, 15, 0.1).ball(v(0, 0.3, 0.76), v(0.32, 0.28, 0.24), k.lightened(0.45), 15, 0.1)
			eyes(m, v(0, 1.35, 0.29), 0.15, 0.1); m.bar(v(-0.09, 1.12, 0.3), v(0.09, 1.12, 0.3), 0.022, INKY)
		"d_moth":
			m.size = v(2.4, 2, 1.4)
			for i in 5: m.ball(v(0, 0.7 + i * 0.32, -i * 0.05), v(0.42 - i * 0.03, 0.26, 0.4 - i * 0.02), Color("c8b8a0") if i % 2 else Color("e8dcc8"), 15, 0.1)
			m.ball(v(0, 2.35, 0), v(0.44, 0.4, 0.38), Color("e8dcc8"), 15, 0.1)
			eyes(m, v(0, 2.38, 0.34), 0.19, 0.16)
			for x: float in [-1.0, 1.0]:
				m.at(v(x * 0.3, 1.5, -0.25), v(0, x * -28, x * -14)).ball(v(x * 1.0, 0.35, 0), v(1.05, 0.95, 0.07), Color("b89a80"), 15, 0.12, 8, 14).ball(v(x * 1.05, 0.4, 0.05), v(0.34, 0.34, 0.06), Color("4a3a5a"), 0, 0.1).ball(v(x * 1.05, 0.4, 0.09), v(0.17, 0.17, 0.05), Color("ffb060"), 0, 0.7).ball(v(x * 0.75, -0.75, 0), v(0.68, 0.62, 0.06), Color("d0b89c"), 15, 0.12, 7, 12).at()
				m.bar(v(x * 0.14, 2.65, 0.1), v(x * 0.5, 3.15, 0.3), 0.04, Color("8a7a68"))
			m.box(v(0, 1.45, 0.36), v(0.34, 0.24, 0.1), Color("c83a4a"), 15) # a bow tie: it's an occasion
		"d_drawer":
			m.size = v(9, 4, 5)
			m.box(v(0, 0.2, 0), v(9.0, 0.4, 5.0), Color("8a5a3a"), 1).box(v(0, 1.3, 2.4), v(9.6, 2.7, 0.5), Color("a86e44"), 1).box(v(0, 1.1, -2.4), v(9.0, 2.0, 0.3), Color("7a4c30"), 1)
			for x: float in [-1.0, 1.0]: m.box(v(x * 4.4, 1.1, 0), v(0.3, 2.0, 4.8), Color("7a4c30"), 1)
			m.ball(v(0, 1.4, 2.9), Vector3.ONE * 0.5, GOLD, 0, 0.15).say(v(0, 2.3, 2.67), v(0, 0, 0), "ODD", 0.6, Color("f8e8c8"))
			for i in 16: m.soft(v(-3.7 + (i % 6) * 1.45, 1.1 + (i % 3) * 0.22, -1.6 + (i / 6) * 1.5), v(1.5, 0.9, 1.1), 0.35, hue(i * 0.137, 0.42, 0.8), 15, 0.05, 5, 10)
		"d_hole": # in the knitting
			m.size = v(0, 0, 0)
			for i in 14:
				var a := i * TAU / 14
				m.soft(v(cos(a) * 1.3, 0.1, sin(a) * 1.0), v(0.62, 0.26, 0.5), 0.12, Color("f0e4cc"), 15, 0.08, 4, 8)
				if i % 2: m.bar(v(cos(a) * 1.2, 0.16, sin(a) * 0.9), v(cos(a + 0.5) * 0.7, 0.12, sin(a + 0.5) * 0.5), 0.045, Color("e8dcc4"), 15, 0.1)
			m.ball(v(0, 0.04, 0), v(1.15, 0.05, 0.85), Color("1a1424"))
		# ---- ten to eleven
		"d_numeral":
			m.size = v(3, 3.4, 1.2)
			m.soft(v(0, 0.3, 0), v(3.0, 0.7, 1.8), 0.3, Color("6a5a40"), 13).box(v(0, 1.9, 0), v(2.5, 2.7, 0.4), GOLD, 0, 0.1)
			m.say(v(0, 1.9, 0.23), v(0, 0, 0), str(n), 2.4, INKY).light(v(0, 2.6, 1.6), Color("ffd890"), 1.8, 7.0)
		"d_hand":
			var w: float = o.get("w", 16.0)
			m.size = v(0, 0, 0)
			m.box(v(0, 0, -w / 2), v(0.9, 0.28, w), GOLD, 0, 0.14)
			m.quad(v(-1.2, 0.16, -w), v(1.2, 0.16, -w), v(0, 0.16, -w - 2.6), v(0, 0.16, -w - 2.6), GOLD, 0, 0.2).ball(v(0, 0, 0), v(0.9, 0.4, 0.9), GOLD, 0, 0.14)
		"d_second": # the thin red one, that never stops
			m.size = v(0, 0, 0)
			m.box(v(0, 0.2, -11), v(0.26, 0.24, 25.0), Color("e8404a"), 0, 0.5).ball(v(0, 0.2, 2.4), v(0.8, 0.3, 0.8), Color("e8404a"), 0, 0.5)
		"d_hub": # The Clock, who's in the middle of it all
			m.size = v(3.4, 3.6, 3)
			m.cyl(v(0, 0, 0), 2.3, 1.9, 0.9, Color("8a7a60"), 13, 0.02, 18).cyl(v(0, 0.9, 0), 1.5, 1.5, 0.5, GOLD, 0, 0.1, 18)
			m.ball(v(0, 2.7, 0), v(1.55, 1.55, 0.6), Color("c8963c"), 0, 0.08, 10, 20).ball(v(0, 2.7, 0.2), v(1.32, 1.32, 0.5), Color("fff6e0"), 0, 0.4, 10, 20)
			for i in 12: m.box(v(sin(i * TAU / 12) * 1.1, 2.7 + cos(i * TAU / 12) * 1.1, 0.58), v(0.1, 0.1, 0.05), INKY)
			for x: float in [-1.0, 1.0]:
				m.ball(v(x * 0.42, 2.85, 0.68), v(0.24, 0.13, 0.08), Color("e8d0a8"), 0, 0.2).ball(v(x * 0.42, 2.75, 0.69), v(0.2, 0.09, 0.08), INKY) # tired
				m.ball(v(x * 0.9, 4.2, 0), v(0.55, 0.5, 0.5), GOLD, 0, 0.12).bar(v(x * 0.6, 3.8, 0), v(x * 0.9, 4.2, 0), 0.08, INKY)
			m.bar(v(-0.2, 2.25, 0.7), v(0.2, 2.3, 0.7), 0.035, INKY).light(v(0, 3.4, 2.2), Color("ffe8b0"), 2.4, 9.0)
		"d_rowboat":
			m.size = v(0, 0, 0)
			m.soft(v(0, 0.3, 0), v(1.7, 0.6, 3.2), 0.28, Color("8a5434"), 1).box(v(0, 0.62, 0), v(1.3, 0.06, 2.5), Color("5a3622"), 1)
			for z: float in [-0.7, 0.6]: m.box(v(0, 0.76, z), v(1.6, 0.1, 0.36), Color("b87a4c"), 1)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.7, 0.85, -0.1), v(x * 2.1, 0.2, 0.7), 0.055, Color("d0a878"), 1).box(v(x * 2.2, 0.16, 0.78), v(0.24, 0.05, 0.6), Color("d0a878"), 1)
			m.bar(v(0, 0.6, 1.4), v(0, 1.7, 1.4), 0.04, INKY).ball(v(0, 1.75, 1.4), v(0.16, 0.2, 0.16), Color("ffce80"), 0, 1.8).light(v(0, 2.0, 1.4), Color("ffd090"), 1.8, 6.0)
		"d_bigwash": # a marquee, on its way to being a pillowcase
			m.size = v(0, 0, 0)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 9.2, -2, 0), v(x * 9.2, 5.0, 0), 0.16, Color("8a5a3a"), 1)
			var was_ := v(-9.2, 4.9, 0)
			for i in range(1, 17):
				var k0 := i / 8.0 - 1.0
				var q := v(k0 * 9.2, 3.5 + k0 * k0 * 1.4, 0)
				m.bar(was_, q, 0.05, WHITE)
				var mid := (was_ + q) / 2.0
				m.box(mid + v(0, -1.35, sin(i * 1.1) * 0.12), v(1.2, 2.7, 0.07), Color("f4ece0") if i % 2 else Color("e8a0a0"), 15, 0.18)
				if i % 5 == 2: m.soft(q + v(0, 0.1, 0.05), v(0.2, 0.6, 0.24), 0.06, Color("c89a60"), 1)
				was_ = q
		"d_bigpeg":
			m.size = v(0.6, 1.2, 0.5)
			for x: float in [-1.0, 1.0]: m.at(v(x * 0.13, 0.6, 0), v(0, 0, x * -5)).soft(v(0, 0, 0), v(0.2, 1.3, 0.3), 0.06, Color("c89a60"), 1, 0.1).at()
			ring(m, v(0, 0.72, 0.02), 0.2, 0.05, Color("c0c8d0"), 0.3, 12)
		"d_finger":
			m.size = v(0, 0, 0)
			var skin := Color("c87a58")
			m.cyl(v(0, -6, 0), 1.5, 1.4, 9.0, skin, 12, 0.04, 20).ball(v(0, 3.0, 0), v(1.42, 1.75, 1.36), skin, 12, 0.04, 12, 20)
			for y: float in [-0.4, 0.0, 0.4]: ring(m, v(0, y, 0), 1.44, 0.06, skin.darkened(0.25), 0.0, 22, true)
			m.ball(v(0, 3.4, 0.86), v(0.92, 1.15, 0.62), Color("f0c8b0"), 0, 0.2, 9, 16).ball(v(0, 2.72, 1.2), v(0.66, 0.36, 0.3), Color("fff0e4"), 0, 0.3, 7, 12)
			m.light(v(0, 4, 4), Color("ffd8b0"), 2.0, 9.0)
		"d_bigpie":
			m.size = v(0, 0, 0)
			m.box(v(0, 0.55, 0), v(3.2, 0.24, 3.2), Color("8a5a3a"), 1)
			for i in 4: m.at(v(1.3 if i % 2 else -1.3, 0.3, 1.3 if i < 2 else -1.3), v(0, 0, 90)).cyl(v(0, -0.12, 0), 0.32, 0.32, 0.24, INKY).at()
			m.cyl(v(0, 0.68, 0), 1.7, 2.15, 1.0, Color("b8c4cc"), 0, 0.06, 22).cyl(v(0, 1.62, 0), 2.1, 2.1, 0.14, Color("e8a050"), 15, 0.12, 22).ball(v(0, 1.7, 0), v(2.05, 0.75, 2.05), Color("d88a3c"), 15, 0.12, 9, 22)
			for i in 20: m.ball(v(cos(i * TAU / 20) * 2.1, 1.75, sin(i * TAU / 20) * 2.1), v(0.4, 0.26, 0.4), Color("e8a050"), 15, 0.12, 6, 9)
			for i in 5: m.at(v(0, 2.36, 0), v(0, i * 72, 0)).ball(v(0, 0.02, 0.62), v(0.22, 0.09, 0.5), Color("f0b868"), 15, 0.16).at()
			for i in 5: m.ball(v(sin(i * 1.8) * 0.3, 2.9 + i * 0.46, cos(i * 1.5) * 0.3), Vector3.ONE * (0.24 + i * 0.07), WHITE, 0, 0.3, 6, 9)
			m.light(v(0, 2.6, 1.8), Color("ffc070"), 2.2, 9.0)
		"d_minute": # one of the ones that went over the side
			m.size = v(0, 0, 0)
			ring(m, v(0, 0.7, 0), 0.55, 0.09, GOLD, 0.5, 14); m.ball(v(0, 0.7, 0), v(0.5, 0.5, 0.08), Color("fff6e0"), 0, 0.7).bar(v(0, 0.7, 0.1), v(0.02, 1.05, 0.1), 0.04, INKY).bar(v(0, 0.7, 0.1), v(0.24, 0.6, 0.1), 0.04, INKY)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 0.68, 0.72, 0), v(0.2, 0.13, 0.05), Color("e8f0ff"), 0, 0.8)
			m.light(v(0, 1.2, 0.5), Color("ffe8b0"), 1.0, 4.0)
		# ---- pears
		"d_peartree":
			var h: float = o.get("h", 8.0)
			m.size = v(2.2, h, 2.2)
			for i in 5: m.bar(v(sin(i * 0.9) * 0.4, h * i / 5.0, cos(i * 1.1) * 0.3), v(sin((i + 1) * 0.9) * 0.4, h * (i + 1) / 5.0, cos((i + 1) * 1.1) * 0.3), 1.0 - i * 0.12, Color("6a4a34"), 1, 0, 9)
			for i in 5: m.bar(v(0, 0.5, 0), v(cos(i * 1.26) * 2.0, -0.1, sin(i * 1.26) * 2.0), 0.5, Color("5a3e2c"), 1, 0, 6, 0.1)
			for i in 4: m.bar(v(0, h * 0.86, 0), v(cos(i * 1.6 + n) * 4.0, h * 1.02, sin(i * 1.6 + n) * 3.4), 0.42, Color("6a4a34"), 1, 0, 7, 0.16)
			for i in 11: m.ball(v(cos(i * 2.4 + n) * (1.6 + i % 3 * 1.4), h * 1.05 + (i * 5 % 4) * 0.7, sin(i * 2.4 + n) * (1.6 + i % 3 * 1.2)), v(2.3, 1.5, 2.2), [LEAF, Color("5a8a40"), Color("3e6a34")][i % 3], 15, 0.03, 7, 11)
		"d_pear":
			m.size = v(2, 3, 2)
			pear_(m, v(0, 0, 0), 1.0)
			if o.get("lit", 0): m.light(v(0, 1.6, 2.0), Color("e8ff90"), 1.4, 5.0)
		"d_grandpear": # she's the one they've come to see
			m.size = v(6, 9, 6)
			pear_(m, v(0, 0, 0), 3.0, 0.1)
			eyes(m, v(0, 5.0, 1.85), 0.6, 0.36)
			m.bar(v(-0.35, 4.1, 2.2), v(0.0, 3.95, 2.3), 0.07, INKY).bar(v(0.0, 3.95, 2.3), v(0.35, 4.1, 2.2), 0.07, INKY)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 1.25, 4.3, 1.75), v(0.36, 0.24, 0.16), Color("e8906a"), 0, 0.2)
			m.light(v(0, 5, 5), Color("f0ffa0"), 3.0, 13.0)
		"d_halt": # a stop, for one
			m.size = v(0, 0, 0)
			m.box(v(0, -0.2, 0), v(9.0, 0.4, 2.8), Color("a89a8a"), 13).box(v(0, 0.01, -1.28), v(9.0, 0.03, 0.18), Color("f0e4b0"), 0, 0.2)
			for x: float in [-3.6, 0.0, 3.6]: m.box(v(x, -1.6, 0), v(0.4, 2.6, 2.0), Color("5a4438"), 4)
			for i in 3: m.box(v(-1.6, 0.5, -0.16 + i * 0.17), v(2.0, 0.06, 0.13), Color("7a5a3a"), 4)
			for i in 2: m.box(v(-1.6, 0.76 + i * 0.2, 0.28), v(2.0, 0.13, 0.06), Color("7a5a3a"), 4)
			for x: float in [-2.4, -0.8]: m.box(v(x, 0.25, 0.05), v(0.08, 0.5, 0.4), INKY)
			for x: float in [1.0, 3.0]: m.bar(v(x, 0, 0.5), v(x, 1.9, 0.5), 0.05, Color("5a4438"))
			m.box(v(2.0, 1.55, 0.5), v(2.4, 0.72, 0.1), Color("2a5a52")).say(v(2.0, 1.55, 0.57), v(0, 0, 0), "HERE", 0.6, Color("fff0d0"))
			m.bar(v(-3.7, 0, 0.4), v(-3.7, 2.3, 0.4), 0.06, INKY).ball(v(-3.7, 2.45, 0.4), v(0.2, 0.22, 0.2), Color("fff0c0"), 0, 0.9).light(v(-3.7, 2.4, 0.6), Color("ffe0a0"), 2.4, 8.0)
		"d_leafclump":
			m.size = v(0, 0, 0)
			for i in 6: m.ball(v(cos(i * 2.4 + n) * 2.0, sin(i * 1.7) * 0.7 - 0.6, sin(i * 2.4 + n) * 1.7), v(1.7, 1.2, 1.6), [LEAF, Color("5a8a40"), Color("3e6a34")][i % 3], 15, 0.03, 6, 10)
		"d_pricetag":
			m.size = v(0, 0, 0)
			m.at(v(0, 0.2, 0), v(0, 0, -12)).box(v(0, 0.9, 0), v(1.3, 1.6, 0.08), Color("ffd84a"), 0, 0.4).say(v(0, 0.95, 0.06), v(0, 0, 0), o.get("words", "$9"), 0.62, Color("a82a2a")).ball(v(0, 1.55, 0.02), v(0.12, 0.12, 0.08), INKY)
			m.at().bar(v(0.3, 1.9, 0), v(0.2, 3.0, 0), 0.03, Color("e8e0d0")).light(v(0, 1.4, 0.8), Color("ffe080"), 1.0, 4.0)
		"d_scales":
			m.size = v(7, 4, 5)
			m.cyl(v(0, 0, 0), 3.0, 2.6, 0.5, Color("4a5a78"), 0, 0.03, 20).box(v(0, 3.2, -2.4), v(1.0, 5.6, 0.7), Color("5a6a8a"))
			m.ball(v(0, 6.6, -2.2), v(1.9, 1.9, 0.4), Color("d8404a"), 0, 0.05, 10, 20).ball(v(0, 6.6, -2.0), v(1.6, 1.6, 0.36), Color("fff6e0"), 0, 0.5, 10, 20).bar(v(0, 6.6, -1.6), v(0.9, 7.5, -1.6), 0.09, Color("d8404a"))
			m.light(v(0, 6.5, 0.6), Color("ffe8c0"), 2.0, 8.0)
		# ---- eyes on your own paper
		"d_pencil":
			m.size = v(3, 20, 3)
			m.cyl(v(0, 0.0, 0), 0.1, 0.42, 1.0, INKY, 0, 0, 8).cyl(v(0, 1.0, 0), 0.42, 1.5, 3.2, Color("e8c898"), 1, 0.03, 6).cyl(v(0, 4.2, 0), 1.5, 1.5, 13.0, Color("e8a828"), 0, 0.06, 6)
			m.cyl(v(0, 17.2, 0), 1.6, 1.6, 1.5, Color("b8c0c8"), 0, 0.08, 14).cyl(v(0, 18.7, 0), 1.45, 1.35, 1.6, Color("e87a8a"), 0, 0.08, 14)
			m.say(v(0, 10.5, 1.32), v(0, 0, 90), "HB", 1.6, Color("6a3a1a"))
		"d_desk":
			m.size = v(1.5, 1.2, 1.4)
			m.at(v(0, 1.0, 0), v(12, 0, 0)).box(v(0, 0, 0), v(1.5, 0.1, 1.0), Color("b87a48"), 1).box(v(0, 0.07, 0.05), v(0.7, 0.02, 0.62), WHITE, 0, 0.35).at()
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.66, 0.95, 0.4), v(x * 0.66, 0, 0.4), 0.04, INKY).bar(v(x * 0.66, 0.95, -0.4), v(x * 0.66, 0, -0.4), 0.04, INKY)
			m.box(v(0, 0.55, 0.95), v(0.8, 0.08, 0.6), Color("a06a3c"), 1).box(v(0, 1.0, 1.24), v(0.8, 0.5, 0.07), Color("a06a3c"), 1).bar(v(0, 0.55, 0.95), v(0, 0, 0.95), 0.06, INKY)
		"d_proctor": # a metronome, with views
			m.size = v(2.6, 5, 2.2)
			m.at(v(0, 0, 0), v(0, 45, 0)).cyl(v(0, 0.4, 0), 2.1, 1.0, 4.4, Color("7a4430"), 1, 0.05, 4).at()
			m.box(v(0, 0.25, 0), v(3.4, 0.5, 3.4), Color("4a281c"), 1).box(v(0, 4.9, 0), v(1.6, 0.24, 1.6), Color("4a281c"), 1)
			m.at(v(0, 2.6, 1.18), v(-10, 0, 0)).box(v(0, 0, 0), v(1.3, 3.5, 0.12), Color("f0e4c8"), 0, 0.3).at()
			eyes(m, v(0, 3.5, 1.14), 0.34, 0.26)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.12, 3.86, 1.18), v(x * 0.62, 4.02, 1.14), 0.055, INKY)
			ring(m, v(0.34, 3.5, 1.4), 0.34, 0.035, GOLD, 0.2, 14)
			m.bar(v(-0.2, 2.75, 1.34), v(0.2, 2.75, 1.34), 0.04, INKY).light(v(0, 3.5, 3.0), Color("ffe0b0"), 1.8, 7.0)
		"d_inkdot":
			m.size = v(0, 0, 0)
			m.ball(v(0, 0.06, 0), v(0.75, 0.06, 0.75), Color("20242e"), 0, 0, 4, 12)
		"d_tick": # its arm, which goes to and fro
			m.size = v(0, 0, 0)
			m.bar(v(0, 0, 0), v(0, 5.0, 0), 0.07, Color("c8d0d8"), 0, 0.2).box(v(0, 3.4, 0), v(0.7, 0.8, 0.26), GOLD, 0, 0.2)
		"d_paperstack":
			m.size = v(1.6, 1.4, 1.2)
			for i in 9: m.at(v(0, 0.08 + i * 0.15, 0), v(0, i * 23 % 40 - 20, 0)).box(v(0, 0, 0), v(1.5, 0.13, 1.1), WHITE if i % 3 else Color("e8dcc0"), 0, 0.12).at()
		"d_rubber":
			m.size = v(3.2, 1.6, 2)
			m.soft(v(0, 0.8, 0), v(3.4, 1.6, 2.0), 0.3, Color("f0a0b0"), 0, 0.05).box(v(0.5, 0.8, 0), v(2.0, 1.66, 2.06), Color("3a6ab0")).say(v(0.5, 0.8, 1.05), v(0, 0, 0), "OOPS", 0.6, WHITE)
		"d_qmark":
			m.size = v(1.6, 5, 1.4)
			for i in 9:
				var a := -2.4 + i * 0.52
				m.ball(v(cos(a) * -1.2, 4.6 - sin(a) * 1.2, 0), v(0.55, 0.55, 0.55), LEAF.lightened((i % 3) * 0.06), 15, 0.03)
			m.ball(v(0.2, 3.1, 0), v(0.52, 0.6, 0.52), LEAF, 15).ball(v(0.05, 2.3, 0), v(0.5, 0.55, 0.5), LEAF, 15).ball(v(0, 0.7, 0), v(0.72, 0.72, 0.72), LEAF.lightened(0.08), 15)
		"d_spot0": # where the pencil's point is
			m.size = v(0, 0, 0)
			ring(m, v(0, 0.12, 0), 1.7, 0.1, Color("ffe08a"), 1.4, 20, true); m.light(v(0, 1.0, 0), Color("ffe08a"), 1.8, 6.0)
		# ---- people live here
		"d_veghouse":
			m.size = v(5.4, 5, 5)
			match n % 5:
				0:
					for i in 10:
						var a := i * TAU / 10
						m.ball(v(cos(a) * 1.5, 2.4, sin(a) * 1.5), v(1.6, 2.3, 1.6), Color("e87a28") if i % 2 else Color("d86a20"), 15, 0.05, 9, 11)
					m.bar(v(0, 4.4, 0), v(0.3, 5.8, 0.2), 0.42, Color("6a8a3a"), 1, 0, 7, 0.26).bar(v(0.3, 5.8, 0.2), v(1.3, 6.3, 0.3), 0.28, Color("6a8a3a"), 1, 0, 7, 0.14)
					m.ball(v(-1.5, 4.9, 0.8), v(1.2, 0.14, 0.9), LEAF, 15)
				1:
					m.ball(v(0, 2.2, 0), v(2.4, 2.3, 2.4), Color("8ab858"), 15, 0.04, 9, 14)
					for i in 9:
						var a := i * TAU / 9
						m.at(v(cos(a) * 1.7, 1.5, sin(a) * 1.7), v(0, 90 - rad_to_deg(a), 0)).ball(v(0, 0.3, 0.5), v(1.25, 1.75, 0.3), Color("6a9a48") if i % 2 else Color("5a8a40"), 15, 0.02, 7, 10).at()
				2:
					m.ball(v(0, 2.1, 0), v(2.5, 2.3, 2.5), Color("8a2a4a"), 15, 0.05, 9, 16).cyl(v(0, 4.0, 0), 0.9, 0.5, 0.6, Color("a03a5a"))
					tuft(m, v(0, 4.4, 0), 6, 2.4, Color("6a4a4a"), 0.5)
				3:
					m.ball(v(0, 2.1, 0), v(2.5, 2.2, 2.5), Color("d8a060"), 15, 0.06, 10, 16).cyl(v(0, 3.6, 0), 1.2, 0.2, 2.0, Color("c88c4c"), 15, 0.04, 12)
					tuft(m, v(0, 5.4, 0), 4, 0.9, Color("c8a868"), 0.14)
				4:
					for i in 14: m.ball(v(cos(i * 2.4) * (0.4 + i * 0.12), 3.0 + cos(i * 1.7) * 0.7, sin(i * 2.4) * (0.4 + i * 0.12)), v(1.0, 0.9, 1.0), Color("f0e8d0"), 15, 0.08, 6, 9)
					for i in 7: m.at(v(cos(i * 0.9) * 1.7, 0.9, sin(i * 0.9) * 1.7), v(0, 90 - rad_to_deg(i * 0.9), 0)).ball(v(0, 0.5, 0.3), v(1.2, 1.5, 0.3), Color("7aa84e"), 15, 0.02, 7, 10).at()
			var out := 0.75 if n % 5 == 0 else 0.0 # a pumpkin's got more of a front
			door_(m, v(0, 0, 2.35 + out), 1.0)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 1.5, 2.5, 2.05 + out), v(0.46, 0.5, 0.22), Color("ffce70"), 0, 1.5).bar(v(x * 1.5, 2.0, 2.28 + out), v(x * 1.5, 3.0, 2.28 + out), 0.04, INKY).bar(v(x * 1.5 - 0.46, 2.5, 2.28 + out), v(x * 1.5 + 0.46, 2.5, 2.28 + out), 0.04, INKY)
			m.light(v(0, 2.4, 4.0), Color("ffc880"), 2.4, 9.0)
		"d_sprout": # a citizen
			m.size = v(0.9, 1.3, 0.8)
			var k: Color = [Color("6a9a48"), Color("e8482e"), Color("e87a28"), Color("f0e8d0"), Color("8a2a4a"), Color("7a4a8a")][n % 6]
			var tall: float = [0.55, 0.55, 0.85, 0.6, 0.55, 0.8][n % 6]
			m.ball(v(0, 0.35 + tall, 0), v(0.52, tall, 0.5), k, 15, 0.08, 9, 14)
			if n % 6 == 2: m.cyl(v(0, 0.0, 0), 0.08, 0.42, 0.7, k, 15, 0.08)
			tuft(m, v(0, 0.3 + tall * 2, 0), 4, 0.5, LEAF, 0.12)
			eyes(m, v(0, 0.55 + tall, 0.46), 0.17, 0.11); m.bar(v(-0.09, 0.3 + tall, 0.49), v(0.09, 0.3 + tall, 0.49), 0.022, INKY)
			for x: float in [-1.0, 1.0]: m.soft(v(x * 0.2, 0.09, 0.08), v(0.26, 0.18, 0.4), 0.08, INKY)
			if o.get("chain", 0): ring(m, v(0, tall * 0.9 + 0.2, 0.32), 0.4, 0.06, GOLD, 0.5, 12)
		"d_beanpole":
			var h: float = o.get("h", 6.0)
			m.size = v(0, 0, 0)
			var last := v(0, 0, 0)
			for i in 12:
				var q := v(sin(i * 0.9) * 0.5, h * (i + 1) / 12.0, cos(i * 0.9) * 0.5)
				m.bar(last, q, 0.2, LEAF.lightened(0.1), 15, 0.05, 7)
				if i % 2: m.at(q, v(0, i * 70, -40)).ball(v(0, 0.6, 0), v(0.34, 0.7, 0.08), LEAF, 15, 0.05).at()
				if i % 3 == 2: m.soft(q + v(0.3, -0.4, 0.2), v(0.18, 1.0, 0.18), 0.08, Color("8ac858"), 0, 0.3)
				last = q
		"d_pot":
			m.size = v(6.4, 3.6, 6.4)
			m.cyl(v(0, 0.4, 0), 2.6, 3.2, 3.0, Color("4a5264"), 0, 0.03, 22).cyl(v(0, 3.3, 0), 3.4, 3.4, 0.3, Color("6a7488"), 0, 0.05, 22).cyl(v(0, 3.45, 0), 3.0, 3.0, 0.2, Color("e89a48"), 19, 0.25, 22)
			for i in 9: m.ball(v(sin(i * 2.4) * i * 0.27, 3.72, cos(i * 2.4) * i * 0.27), v(0.4, 0.22, 0.4), hue(0.05 + (i % 4) * 0.09, 0.6, 0.9), 15, 0.2)
			for i in 7: m.ball(v(sin(i * 0.9) * 2.4, 0.16, cos(i * 0.9) * 2.4), v(0.7, 0.4, 0.7), Color("ff8a3a"), 0, 1.4)
			m.light(v(0, 1.4, 4.2), Color("ff9a50"), 3.4, 13.0)
		"d_tear":
			m.size = v(0.2, 0.3, 0.2)
			m.ball(v(0, 0.12, 0), v(0.12, 0.12, 0.12), Color("8ad0ff"), 0, 0.6, 5, 8).cyl(v(0, 0.16, 0), 0.1, 0.01, 0.2, Color("8ad0ff"), 0, 0.6, 8)
		"d_soupbowl": # Mae's
			m.size = v(2.2, 0.9, 2.2)
			m.cyl(v(0, 0, 0), 0.5, 0.42, 0.16, Color("e8dcc4"), 0, 0.08, 18).cyl(v(0, 0.14, 0), 0.5, 1.08, 0.62, Color("f4ead6"), 0, 0.1, 22).cyl(v(0, 0.62, 0), 1.1, 1.1, 0.16, Color("c8483a"), 0, 0.1, 22).cyl(v(0, 0.76, 0), 0.96, 0.96, 0.06, Color("e89a48"), 19, 0.35, 22)
			for i in 7: m.ball(v(sin(i * 2.4) * i * 0.12, 0.83, cos(i * 2.4) * i * 0.12), v(0.16, 0.08, 0.16), hue(0.05 + (i % 4) * 0.09, 0.6, 0.9), 15, 0.2)
			m.bar(v(0.5, 0.8, 0.2), v(1.5, 1.5, 0.5), 0.07, Color("d8dce4"))
		"d_bigtom":
			m.size = v(2.2, 2, 2.2)
			m.ball(v(0, 0.95, 0), v(1.15, 0.98, 1.15), Color("d8382a"), 0, 0.08, 10, 16)
			tuft(m, v(0, 1.8, 0), 5, 0.75, LEAF, 0.14)
		"d_mayor": # a marrow. He got in on a landslide
			m.size = v(1.4, 2.2, 1.2)
			m.ball(v(0, 1.05, 0), v(0.72, 1.05, 0.68), Color("4a7a34"), 15, 0.06, 11, 16)
			for i in 7:
				var a := i * TAU / 7
				m.ball(v(cos(a) * 0.36, 1.05, sin(a) * 0.34), v(0.42, 1.02, 0.4), Color("5a8c3e") if i % 2 else Color("82a84c"), 15, 0.06, 9, 10)
			eyes(m, v(0, 1.45, 0.66), 0.21, 0.13); m.bar(v(-0.14, 1.14, 0.75), v(0.14, 1.14, 0.75), 0.03, INKY)
			for x: float in [-1.0, 1.0]: m.bar(v(0, 1.22, 0.78), v(x * 0.3, 1.16, 0.72), 0.05, Color("f0e8d8"), 15)
			for i in 9: m.ball(v(sin(-1.2 + i * 0.3) * 0.72, 0.86 - cos(-1.2 + i * 0.3) * 0.16, cos(-1.2 + i * 0.3) * 0.74), Vector3.ONE * 0.075, GOLD, 0, 0.3)
			m.cyl(v(0, 2.05, 0), 0.52, 0.52, 0.06, INKY).cyl(v(0, 2.1, 0), 0.34, 0.34, 0.5, INKY).box(v(0, 0.62, 0.8), v(0.26, 0.26, 0.05), GOLD, 0, 0.4)
		"d_board0": # a chopping board the size of a stage
			m.size = v(0, 0, 0)
			m.soft(v(0, 0.25, 0), v(9.0, 0.5, 5.6), 0.2, Color("c08a54"), 1, 0.03)
			m.at(v(2.6, 0.6, 0.4), v(0, 24, 0)).box(v(0, 0, 0), v(3.6, 0.1, 1.0), Color("d8e0e8"), 0, 0.2).box(v(-2.7, 0.05, 0), v(1.9, 0.26, 0.5), INKY).at()
		# ---- one egg, any style
		"d_eggworld":
			m.size = v(0, 0, 0)
			m.ball(v(0, 0, 0), v(9.0, 7.4, 9.0), Color("fff6e4"), 15, 0.28, 16, 28).ball(v(0, 4.4, 2.0), v(4.4, 3.4, 4.4), Color("ffb428"), 0, 0.7, 12, 22)
			for i in 9: m.ball(v(cos(i * 0.7) * 8.4, sin(i * 1.9) * 3.0 - 1.0, sin(i * 0.7) * 8.4), v(1.8, 1.4, 1.8), Color("e8b880"), 15, 0.2, 6, 9)
			ring(m, v(0, 0, 0), 13.0, 0.7, Color("b8743c"), 0.5, 40, true); ring(m, v(0, 0, 0), 14.8, 0.45, Color("e8c080"), 0.7, 44, true); ring(m, v(0, 0, 0), 16.2, 0.24, Color("fff0d0"), 1.0, 46, true)
			m.light(v(0, 6, 12), Color("ffd890"), 5.0, 30.0)
		"d_toastrock":
			m.size = v(0, 0, 0)
			m.at(v(0, 0, 0), v(n * 37, n * 61, n * 23)).soft(v(0, 0, 0), v(3.0, 3.0, 0.8), 0.4, Color("a86a30"), 15, 0.08).soft(v(0, 0, 0.1), v(2.6, 2.6, 0.8), 0.35, Color("f0d098"), 15, 0.2)
			if n % 2: m.soft(v(0.2, 0.2, 0.56), v(1.1, 1.0, 0.2), 0.1, Color("ffe070"), 0, 0.5)
			m.at()
		"d_mugworld":
			m.size = v(0, 0, 0)
			m.cyl(v(0, -2, 0), 2.6, 3.2, 5.0, Color("f0e8dc"), 0, 0.2, 22).cyl(v(0, 2.9, 0), 2.9, 2.9, 0.2, Color("6a3a1c"), 19, 0.2, 22)
			ring(m, v(3.8, 0.6, 0), 1.5, 0.4, Color("f0e8dc"), 0.2, 18)
			for i in 20: m.ball(v(sin(i * 0.5) * (1.0 + i * 0.1), 3.4 + i * 0.7, cos(i * 0.4) * 0.8), Vector3.ONE * (0.75 - i * 0.025), Color("8a4a24"), 0, 0.25, 6, 9)
		"d_podfloor": # a slice of diner, going round
			m.size = v(0, 0, 0)
			var r: float = o.get("r", 6.0)
			m.cyl(v(0, -1.4, 0), r * 0.5, r, 1.36, Color("8a98a8"), 10, 0.1, 26)
			for i in 14: m.ball(v(cos(i * TAU / 14) * r, -0.3, sin(i * TAU / 14) * r), Vector3.ONE * 0.2, Color("ff6a5a") if i % 2 else Color("5ae8d8"), 0, 1.8)
		"d_stool0":
			m.size = v(0.8, 1.0, 0.8)
			m.cyl(v(0, 0, 0), 0.36, 0.3, 0.1, Color("c8d0d8")).cyl(v(0, 0.1, 0), 0.07, 0.07, 0.7, Color("c8d0d8")).cyl(v(0, 0.78, 0), 0.44, 0.44, 0.18, Color("d8404a"), 0, 0.1, 14)
		"d_blob": # coffee, at large
			m.size = v(0, 0, 0)
			m.ball(v(0, 0, 0), v(0.75, 0.68, 0.75), Color("7a4020"), 0, 0.25, 9, 14).ball(v(0.62, 0.3, 0.2), v(0.3, 0.3, 0.3), Color("8a4a28"), 0, 0.25, 7, 10).ball(v(-0.5, -0.34, 0.3), v(0.24, 0.22, 0.24), Color("8a4a28"), 0, 0.25, 7, 10)
			m.ball(v(0.24, 0.3, 0.6), v(0.16, 0.1, 0.06), WHITE, 0, 0.8).light(v(0, 0.4, 1.0), Color("ffb070"), 1.0, 4.0)
		"d_regular": # they come in every morning. They come a long way
			m.size = v(1.4, 2, 1.2)
			match n % 4:
				0: # a comet
					m.ball(v(0, 1.2, 0), v(0.72, 0.72, 0.66), Color("8ad8f0"), 15, 0.6, 9, 14)
					for i in 6: m.ball(v(-0.2 + i * 0.1, 1.5 + i * 0.28, -0.4 - i * 0.24), Vector3.ONE * (0.5 - i * 0.07), Color("d0f4ff"), 0, 0.8, 6, 9)
				1: # a satellite, retired
					m.box(v(0, 1.2, 0), v(0.9, 1.0, 0.8), Color("d8c890"), 0, 0.15)
					for x: float in [-1.0, 1.0]: m.box(v(x * 1.15, 1.3, 0), v(1.1, 0.7, 0.06), Color("3a5ab0"), 5, 0.3)
					m.bar(v(0, 1.7, 0), v(0, 2.3, 0), 0.04, INKY).ball(v(0, 2.35, 0), Vector3.ONE * 0.13, Color("ff5a5a"), 0, 1.6)
				2: # a very small moon
					m.ball(v(0, 1.15, 0), v(0.85, 0.85, 0.8), Color("d8d0c0"), 15, 0.35, 10, 16)
					for i in 6: m.ball(v(sin(i * 2.1) * 0.66, 1.15 + cos(i * 1.7) * 0.56, 0.42), v(0.16, 0.16, 0.1), Color("a89c88"), 0, 0.1)
				3: # somebody from further out
					m.cyl(v(0, 0.3, 0), 0.6, 0.36, 1.1, Color("6ad890"), 15, 0.25, 14).ball(v(0, 1.65, 0), v(0.6, 0.5, 0.5), Color("7ae8a0"), 0, 0.3, 9, 14)
					for x: float in [-0.35, 0.0, 0.35]: m.bar(v(x, 1.95, 0), v(x * 1.6, 2.5, 0), 0.04, Color("7ae8a0")).ball(v(x * 1.6, 2.55, 0), Vector3.ONE * 0.12, Color("ffe070"), 0, 1.4)
			eyes(m, v(0, 1.3 if n % 4 != 3 else 1.68, 0.62 if n % 4 != 1 else 0.44), 0.2, 0.13)
			m.bar(v(-0.12, (1.0 if n % 4 != 3 else 1.4), 0.66 if n % 4 != 1 else 0.44), v(0.12, (1.0 if n % 4 != 3 else 1.4), 0.66 if n % 4 != 1 else 0.44), 0.03, INKY).light(v(0, 1.8, 1.2), Color("d0f0ff"), 1.0, 4.0)
		"d_plate0":
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0, 0), 0.4, 0.62, 0.1, WHITE, 0, 0.3, 18)
			match n % 3:
				0: m.ball(v(0, 0.14, 0), v(0.42, 0.07, 0.4), WHITE, 0, 0.4).ball(v(0.05, 0.2, 0), v(0.17, 0.12, 0.17), Color("ffb428"), 0, 0.7)
				1: for i in 3: m.cyl(v(0, 0.1 + i * 0.12, 0), 0.4, 0.4, 0.1, Color("d89850"), 15, 0.2, 14)
				2: m.soft(v(0, 0.26, 0), v(0.6, 0.34, 0.5), 0.12, Color("c86a3a"), 15, 0.2).ball(v(0, 0.46, 0), v(0.2, 0.12, 0.2), Color("ffe8a0"), 0, 0.4)
		_: return false
	return true
