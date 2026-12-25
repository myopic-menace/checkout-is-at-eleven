class_name Dreamy4
extends Dreamy3
## What the third lot of dreams is made of: cliffs full of books, mountains that sing, a pillow quarry,
## a shop that sells weather, a wedding cake with a road up it and a golf course nobody's finished.


## A face cut in stone, with its eyes shut.
static func carved(m: Kit.Mesher, p: Vector3, s: float, c: Color, open: float) -> void:
	for x: float in [-1.0, 1.0]:
		m.ball(p + v(x * 0.42, 0.42, 0.02) * s, v(0.36, 0.1, 0.2) * s, c.lightened(0.1), 13, 0.05, 6, 12)
		m.ball(p + v(x * 0.42, 0.24, 0.0) * s, v(0.27, 0.15, 0.2) * s, c, 13, 0.05, 6, 12)
		for i in 5: m.ball(p + v(x * 0.42 + (i - 2) * 0.1, 0.13 - (0.05 - absf(i - 2) * 0.025), 0.17) * s, v(0.07, 0.035, 0.05) * s, c.darkened(0.55), 0, 0, 4, 6)
	m.ball(p + v(0, 0.02, 0.16) * s, v(0.15, 0.36, 0.26) * s, c.lightened(0.07), 13, 0.05, 7, 12).ball(p + v(0, -0.22, 0.24) * s, v(0.24, 0.13, 0.2) * s, c.lightened(0.05), 13, 0.05, 6, 10)
	m.ball(p + v(0, -0.62, 0.1) * s, v(0.34, 0.1 + open * 0.24, 0.16) * s, c.lightened(0.12), 13, 0.05, 7, 14)
	if open > 0.0: m.ball(p + v(0, -0.62, 0.17) * s, v(0.25, 0.03 + open * 0.2, 0.14) * s, Color("3a1a20"), 0, 0.25, 7, 14)


## A book, shut, standing up. `l` is how it's leaning.
static func spine(m: Kit.Mesher, p: Vector3, s: Vector3, c: Color) -> void:
	m.box(p, s, c, 15, 0.04).box(p + v(0, s.y * 0.3, s.z * 0.5 + 0.01), v(s.x * 0.8, s.y * 0.05, 0.02), GOLD, 0, 0.25)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---- quiet, please
		"d_bookcliff": # a cliff with shelves in it
			var w: float = o.get("w", 12.0)
			var h: float = o.get("h", 10.0)
			m.size = v(w, h, 3)
			var rock := [Color("a8704a"), Color("b87c50"), Color("946040")]
			m.box(v(0, h / 2, -0.9), v(w, h, 1.6), Color("4a2c20"), 1)
			var rows := int(h / 2.4)
			for i in 2:
				var x := (i - 0.5) * 2.0 * (w / 2 - 0.4)
				for j in int(h / 1.6) + 1: m.soft(v(x, j * 1.6 + 0.7, 0.1 + (j % 2) * 0.12), v(1.5 + (j + i + n) % 3 * 0.3, 1.8, 2.4), 0.4, rock[(j + i) % 3], 13, 0.02, 5, 10)
			for i in int(w / 2.2) + 1: m.soft(v(-w / 2 + 0.6 + i * (w - 1.2) / int(w / 2.2), h + 0.1 + (i * 7 + n) % 3 * 0.35, -0.2), v(2.8, 1.7, 3.0), 0.5, rock[(i + n) % 3], 13, 0.02, 5, 10)
			for j in rows:
				var y := 0.5 + j * (h - 1.0) / rows
				m.box(v(0, y, 0.15), v(w - 1.0, 0.24, 1.1), Color("7a4a2c"), 1, 0.05)
				var x := -w / 2 + 1.2
				var k := j * 13 + n * 5
				while x < w / 2 - 1.2:
					k += 1
					var bw := 0.26 + (k * 7 % 5) * 0.07
					var bh := 1.1 + (k * 11 % 6) * 0.1
					if k % 9 != 0: spine(m, v(x + bw / 2, y + 0.12 + bh / 2, 0.25), v(bw - 0.03, bh, 0.7), [Color("8a2a30"), Color("2a5a5c"), Color("b8863a"), Color("3a4a7a"), Color("6a3a5a"), Color("d8c8a0"), Color("4a6a3a")][k * 3 % 7])
					x += bw
			if o.get("lit", 1): m.bar(v(w / 2 - 0.4, h * 0.5, 1.3), v(w / 2 - 0.4, h * 0.5, 2.0), 0.07, INKY).ball(v(w / 2 - 0.4, h * 0.5 - 0.3, 2.0), v(0.35, 0.45, 0.35), Color("ffce80"), 0, 1.8).light(v(w / 2 - 1.0, h * 0.45, 3.4), Color("ffc070"), 2.6, 11.0)
		"d_book": # it's flown off
			m.size = v(0, 0, 0)
			for x: float in [-1.0, 1.0]:
				m.at(v(0, 0.7, 0), v(0, 0, x * 24.0)).box(v(x * 0.5, 0, 0), v(1.0, 0.06, 1.3), c, 15, 0.15).box(v(x * 0.47, 0.07, 0), v(0.92, 0.1, 1.2), Color("fff4dc"), 0, 0.45)
				for i in 5: m.box(v(x * 0.48, 0.13, -0.42 + i * 0.2), v(0.7, 0.01, 0.04), Color("8a7a70"))
				m.at()
			m.light(v(0, 1.2, 0.4), Color("ffe8b0"), 0.9, 3.4)
		"d_booktower":
			m.size = v(1.6, 2, 1.4)
			for i in 8: m.at(v(0, 0.17 + i * 0.32, 0), v(0, sin(i * 2.1 + n) * 24.0, 0)).box(v(0, 0, 0), v(1.6 - i * 0.05, 0.3, 1.1), hue(0.02 + (i * 3 + n) % 7 * 0.12, 0.5, 0.55), 15).box(v(0.04, 0, 0.03), v(1.56 - i * 0.05, 0.2, 1.1), Color("f0e4c8")).at()
		"d_librarian": # a reading lamp the size of a crane, with glasses on
			m.size = v(3, 9, 3)
			m.cyl(v(0, 0, 0), 1.9, 1.5, 0.5, GOLD, 0, 0.1, 22).cyl(v(0, 0.5, 0), 0.9, 0.5, 1.0, Color("2a5a4c"), 0, 0.06, 18).bar(v(0, 1.2, 0), v(-0.8, 5.0, -0.6), 0.24, GOLD, 0, 0.1, 10).ball(v(-0.8, 5.0, -0.6), v(0.45, 0.45, 0.45), GOLD, 0, 0.2).bar(v(-0.8, 5.0, -0.6), v(0, 8.4, 0.2), 0.22, GOLD, 0, 0.1, 10)
			m.at(v(0, 8.4, 0.4), v(38, 0, 0)).cyl(v(0, -1.0, 0), 2.1, 0.7, 1.9, Color("2a6a58"), 0, 0.1, 24).cyl(v(0, -1.04, 0), 1.9, 1.9, 0.06, Color("fff0b8"), 0, 2.2, 24).at()
			for x: float in [-1.0, 1.0]:
				ring(m, v(x * 0.75, 8.5, 1.9), 0.55, 0.08, Color("3a2430"), 0.05, 18)
				m.ball(v(x * 0.75, 8.5, 1.8), v(0.44, 0.44, 0.1), WHITE, 0, 0.8).ball(v(x * 0.75, 8.36, 1.94), v(0.16, 0.18, 0.06), INKY)
			m.bar(v(-0.22, 8.5, 1.95), v(0.22, 8.5, 1.95), 0.06, Color("3a2430"))
			m.light(v(0, 6.5, 4.0), Color("ffe8a0"), 3.4, 16.0)
		"d_ladder":
			m.size = v(1.2, 5, 1)
			for x: float in [-0.5, 0.5]: m.bar(v(x, 0, 0.7), v(x, 7.0, -0.4), 0.09, Color("b87a44"), 1)
			for i in 11: m.bar(v(-0.5, 0.6 + i * 0.6, 0.6 - i * 0.094), v(0.5, 0.6 + i * 0.6, 0.6 - i * 0.094), 0.06, Color("d8a060"), 1)
			for x: float in [-0.5, 0.5]: m.ball(v(x, 0.12, 0.7), v(0.1, 0.16, 0.16), GOLD)
		"d_returns":
			m.size = v(4.4, 1.4, 1.6)
			m.box(v(0, 0.62, 0), v(4.4, 1.24, 1.5), Color("6a3a24"), 17).box(v(0, 1.3, 0), v(4.8, 0.14, 1.9), Color("8a5632"), 1).box(v(0, 0.7, 0.77), v(2.6, 0.5, 0.04), Color("fff4dc"), 0, 0.3).say(v(0, 0.7, 0.8), v(0, 0, 0), "SHH", 0.4, Color("6a2a34"), "bold")
			m.ball(v(1.6, 1.5, 0.2), v(0.2, 0.17, 0.2), GOLD, 0, 0.4).box(v(-1.4, 1.52, 0), v(0.9, 0.3, 0.7), Color("8a2a30"), 15).box(v(-1.36, 1.8, 0.05), v(0.8, 0.24, 0.62), Color("2a5a5c"), 15)
		"d_page":
			m.size = v(0, 0, 0)
			for i in 9: m.at(v(sin(i * 2.4) * (0.3 + i * 0.07), 0.05 + i * 0.012, cos(i * 2.4) * (0.3 + i * 0.07)), v(0, i * 47.0, 0)).box(v(0, 0, 0), v(0.42, 0.01, 0.56), Color("fff4dc"), 0, 0.4).at()
		# ---- from the top, everybody
		"d_singer": # a mountain, in good voice
			var h: float = o.get("h", 16.0)
			m.size = v(h * 0.8, h, h * 0.4)
			var k: Color = [Color("b89a8c"), Color("a88c84"), Color("c4a898"), Color("9c8480")][n % 4]
			for i in 7: m.ball(v(sin(i * 1.9 + n) * h * 0.3, h * (0.16 + (i % 3) * 0.07), -h * 0.16 + cos(i * 2.3) * h * 0.08), v(h * 0.3, h * (0.3 + (i % 3) * 0.06), h * 0.2), k.darkened(0.12 + (i % 2) * 0.05), 13, 0.02, 7, 12)
			m.ball(v(0, h * 0.5, -h * 0.05), v(h * 0.33, h * 0.44, h * 0.25), k, 13, 0.04, 12, 20)
			m.ball(v(0, h * 0.86, -h * 0.1), v(h * 0.27, h * 0.17, h * 0.22), Color("f0ecf4"), 15, 0.08, 8, 16)
			for i in 6: m.ball(v((i - 2.5) * h * 0.09, h * (0.78 - absf(i - 2.5) * 0.035), h * 0.08), v(h * 0.06, h * (0.06 + i % 3 * 0.025), h * 0.05), Color("f0ecf4"), 15, 0.08, 5, 8)
			carved(m, v(0, h * 0.52, h * 0.2), h * 0.3, k, float(o.get("open", 1.0)))
			for i in 6: m.cyl(v((i - 2.5) * h * 0.15, 0, h * 0.2 + (i % 2) * h * 0.05), h * 0.05, 0.02, h * (0.16 + i % 3 * 0.04), Color("24483e"), 6, 0, 8)
			m.light(v(0, h * 0.4, h * 0.5), Color("ffb880"), 2.6, h * 1.3)
		"d_peak": # and the one at the end, who's only new
			m.size = v(2.6, 3, 2)
			m.ball(v(0, 1.0, 0), v(1.4, 1.5, 1.0), Color("c4a898"), 13, 0.06, 9, 16).ball(v(0, 2.2, -0.15), v(0.95, 0.55, 0.75), Color("f4f0f6"), 15, 0.12, 7, 12)
			m.ball(v(-1.0, 0.4, 0.1), v(0.6, 0.6, 0.6), Color("a88c84"), 13).ball(v(1.0, 0.35, 0.1), v(0.6, 0.55, 0.6), Color("a88c84"), 13)
			eyes(m, v(0, 1.5, 0.86), 0.28, 0.17)
			m.ball(v(0, 1.2, 1.0), v(0.14, 0.14, 0.14), Color("d8b8a8"), 13).ball(v(0, 0.82, 0.92), v(0.13, 0.09, 0.08), Color("4a2028")).light(v(0, 2.0, 2.0), Color("ffd0a0"), 1.8, 6.0)
		"d_musicstand":
			m.size = v(1.4, 2, 0.8)
			for i in 3: m.bar(v(0, 0.4, 0), v(cos(i * TAU / 3 + 0.5) * 0.7, 0.03, sin(i * TAU / 3 + 0.5) * 0.7), 0.05, GOLD)
			m.bar(v(0, 0.3, 0), v(0, 1.7, 0), 0.06, GOLD).at(v(0, 1.95, 0), v(-24, 0, 0)).box(v(0, 0, 0), v(1.5, 1.0, 0.06), Color("6a3a24"), 1).box(v(-0.34, 0.04, 0.05), v(0.62, 0.84, 0.03), Color("fff4dc"), 0, 0.6).box(v(0.34, 0.04, 0.05), v(0.62, 0.84, 0.03), Color("fff4dc"), 0, 0.6)
			for i in 5:
				for x: float in [-0.34, 0.34]: m.box(v(x, 0.34 - i * 0.15, 0.075), v(0.5, 0.012, 0.01), INKY).ball(v(x - 0.2 + (i * 3 % 5) * 0.1, 0.35 - i * 0.15, 0.08), v(0.04, 0.03, 0.02), INKY, 0, 0, 4, 6)
			m.at().bar(v(-0.5, 2.45, -0.2), v(0.5, 2.45, -0.1), 0.05, GOLD).cyl(v(0, 2.4, -0.1), 0.2, 0.3, 0.12, GOLD).light(v(0, 2.3, 0.6), Color("ffe0a0"), 2.0, 6.0)
		"d_cobweb": # it's got snow in it
			m.size = v(0, 0, 0)
			for i in 7: m.ball(v((i - 3) * 0.6, 0.5 + sin(i * 1.4) * 0.3, cos(i * 1.9) * 0.4), v(0.7, 0.55, 0.6), Color("f4f2fa"), 15, 0.14, 6, 9)
			for i in 8: m.bar(v(0, 1.3, 0.3), v(cos(i * PI / 7) * 2.2, 0.2 + sin(i * PI / 7) * 1.8, 0.5), 0.02, Color("d8dcf0"), 0, 0.4, 3)
			for j in 3:
				for i in 7: m.bar(v(cos(i * PI / 7) * (0.7 + j * 0.6), 0.5 + sin(i * PI / 7) * (0.6 + j * 0.5), 0.46), v(cos((i + 1) * PI / 7) * (0.7 + j * 0.6), 0.5 + sin((i + 1) * PI / 7) * (0.6 + j * 0.5), 0.46), 0.018, Color("d8dcf0"), 0, 0.4, 3)
		"d_notes": # some of the tune, got loose
			m.size = v(0, 0, 0)
			for i in 3: m.ball(v((i - 1) * 0.8, 1.4 + (i % 2) * 0.7, 0), v(0.2, 0.15, 0.12), hue(0.08 + i * 0.12 + n * 0.1, 0.4), 0, 1.2, 6, 9).bar(v((i - 1) * 0.8 + 0.17, 1.4 + (i % 2) * 0.7, 0), v((i - 1) * 0.8 + 0.17, 2.1 + (i % 2) * 0.7, 0), 0.035, hue(0.08 + i * 0.12 + n * 0.1, 0.4), 0, 1.2, 4).bar(v((i - 1) * 0.8 + 0.17, 2.1 + (i % 2) * 0.7, 0), v((i - 1) * 0.8 + 0.42, 1.85 + (i % 2) * 0.7, 0), 0.05, hue(0.08 + i * 0.12 + n * 0.1, 0.4), 0, 1.2, 4)
		# ---- shh, it's a quarry
		"d_crane":
			m.size = v(5, 14, 5)
			for x: float in [-1.0, 1.0]: m.soft(v(x * 1.9, 0.7, 0), v(1.3, 1.4, 5.6), 0.6, Color("4a4038"), 0, 0.02, 6, 12)
			var y := Color("c89a48")
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]: m.bar(v(x * 1.7, 1.2, z * 1.7), v(x * 0.8, 11.0, z * 0.8), 0.17, y, 0, 0.05)
			for i in 7:
				var k := i / 7.0
				var a := lerpf(1.7, 0.8, k)
				var b := lerpf(1.7, 0.8, k + 0.14)
				for s: float in [-1.0, 1.0]: m.bar(v(-a * s, 1.2 + k * 9.8, a), v(b * s, 2.6 + k * 9.8, b), 0.08, y).bar(v(a, 1.2 + k * 9.8, -a * s), v(b, 2.6 + k * 9.8, b * s), 0.08, y)
			m.box(v(0, 12.0, 0), v(3.4, 2.2, 3.0), Color("8a5a34"), 17).gable(v(0, 13.1, 0), v(4.0, 1.0, 3.8), Color("a83a34"), 3, Color("8a5a34"))
			for x: float in [-0.9, 0.0, 0.9]: m.box(v(x, 12.2, 1.52), v(0.7, 0.9, 0.05), Color("ffd890"), 0, 1.8)
			for z: float in [-0.6, 0.6]: m.bar(v(1.4, 12.6, z), v(15.5, 17.0, z * 0.4), 0.14, y).bar(v(1.4, 13.8, z * 0.5), v(15.5, 17.3, z * 0.2), 0.1, y)
			for i in 9: m.bar(v(2.0 + i * 1.5, 12.8 + i * 0.47, 0), v(2.8 + i * 1.5, 14.0 + i * 0.4, 0), 0.07, y)
			m.box(v(-3.0, 12.3, 0), v(2.2, 1.8, 2.4), Color("5a5048"), 13).light(v(0, 11, 5), Color("ffd090"), 3.4, 16.0)
		"d_load": # what's on the end of it
			m.size = v(0, 0, 0)
			m.soft(v(0, 0, 0), v(8.0, 2.8, 5.2), 1.4, Color("f4ecdc"), 15, 0.09, 10, 20)
			for x: float in [-1.8, 1.8]:
				for i in 12: m.bar(v(x, cos(i * TAU / 12) * 1.5, sin(i * TAU / 12) * 2.7), v(x, cos((i + 1) * TAU / 12) * 1.5, sin((i + 1) * TAU / 12) * 2.7), 0.12, Color("a87a4a"), 0, 0, 5)
				for z: float in [-1.0, 1.0]: m.bar(v(x, 1.3, z), v(0, 4.6, 0), 0.07, Color("a87a4a"))
			m.bar(v(0, 4.6, 0), v(0, 9.0, 0), 0.07, INKY).ball(v(0, 4.6, 0), v(0.3, 0.4, 0.3), GOLD, 0, 0.3)
		"d_pillowblock": # best white, cut this morning
			var w: float = o.get("w", 2.4)
			m.size = v(w, w * 0.6, w * 0.8)
			m.soft(v(0, w * 0.28, 0), v(w, w * 0.56, w * 0.8), w * 0.16, [Color("f4ecdc"), Color("e8e0d4"), Color("fbf6ea")][n % 3], 15, 0.07, 7, 14)
			m.box(v(0, w * 0.28, w * 0.4), v(w * 0.8, 0.05, 0.04), Color("c8a878"), 15)
		"d_quarrywall":
			var w: float = o.get("w", 16.0)
			var h: float = o.get("h", 7.0)
			m.size = v(w, h, 2)
			var rows := int(h / 1.6)
			for j in rows:
				var k := int(w / 2.6)
				for i in k: m.soft(v(-w / 2 + (i + 0.5 + (j % 2) * 0.3) * w / k, 0.8 + j * 1.6, -j * 0.5 + (i * 7 + j * 3 + n) % 3 * 0.24), v(w / k + 0.1, 1.72, 2.4), 0.34, [Color("d8ccc0"), Color("e4dacc"), Color("ccc0b8")][(i * 5 + j * 3 + n) % 3], 15, 0.04, 6, 12)
		"d_squeak": # a wheel on a post. It's asking for lemon
			m.size = v(1.4, 2.4, 1.4)
			m.box(v(0, 0.2, 0), v(1.5, 0.4, 1.5), Color("6a5a4a"), 13).bar(v(0, 0.3, 0), v(0, 2.2, 0), 0.16, Color("8a6a3a"))
			ring(m, v(0, 2.3, 0.3), 1.0, 0.13, Color("b8783a"), 0.1, 20)
			for i in 6: m.bar(v(0, 2.3, 0.3), v(cos(i * TAU / 6), 2.3 + sin(i * TAU / 6), 0.3), 0.07, Color("b8783a"))
			m.ball(v(0, 2.3, 0.45), v(0.24, 0.24, 0.16), GOLD, 0, 0.3)
			if o.get("loud", 1):
				for i in 5: m.bar(v(cos(i * 0.6 + 0.4) * 1.3, 2.4 + sin(i * 0.6 + 0.4) * 1.3, 0.4), v(cos(i * 0.6 + 0.4) * 1.9, 2.4 + sin(i * 0.6 + 0.4) * 1.9, 0.4), 0.05, Color("ff8a5a"), 0, 1.3, 4)
		"d_foreman": # a hot water bottle in a hard hat
			m.size = v(1.1, 2.2, 0.7)
			m.soft(v(0, 1.05, 0), v(1.15, 1.5, 0.55), 0.26, Color("c8504a"), 15, 0.1, 8, 14).soft(v(0, 1.95, 0), v(0.5, 0.45, 0.36), 0.12, Color("b8443e"), 15, 0.1)
			for i in 5: m.box(v(0, 0.5 + i * 0.16, 0.28), v(0.8, 0.04, 0.03), Color("a83a36"))
			eyes(m, v(0, 1.45, 0.27), 0.2, 0.11)
			m.bar(v(-0.13, 1.16, 0.3), v(0.13, 1.16, 0.3), 0.035, INKY)
			m.cyl(v(0, 2.12, 0.05), 0.56, 0.54, 0.07, Color("ffc83a"), 0, 0.2, 16).ball(v(0, 2.18, 0), v(0.42, 0.34, 0.42), Color("ffc83a"), 0, 0.2)
			arm(m, v(0.5, 1.4, 0), v(0.85, 0.95, 0.3), Color("b8443e")); arm(m, v(-0.5, 1.4, 0), v(-0.8, 1.8, 0.25), Color("b8443e"))
			for x: float in [-0.25, 0.25]: m.soft(v(x, 0.14, 0.08), v(0.32, 0.28, 0.5), 0.1, Color("6a4a2a"))
		"d_bolster": # as long as a street, and very shy
			m.size = v(0, 0, 0)
			for i in 15:
				var x := (i - 7) * 1.9
				var r := 2.3 - pow(absf(i - 7) / 7.0, 3.0) * 1.0
				m.ball(v(x, r + sin(i * 0.8) * 0.3, 0), v(1.9, r, r), Color("f8f0e0") if i % 2 else Color("ece0cc"), 15, 0.1, 9, 14)
			for i in 6:
				for z: float in [-1.0, 1.0]: m.ball(v(-9.0 + i * 3.6, 0.4, z * 1.5), v(0.5, 0.5, 0.5), Color("e8c890"), 15, 0.1, 5, 8)
			eyes(m, v(14.2, 3.2, 1.0), 0.45, 0.28)
			for i in 9: m.bar(v(-14.4, 2.0, 0), v(-16.2, 2.0 + sin(i * 0.7) * 1.4, cos(i * 0.7) * 1.4), 0.09, GOLD, 15, 0.2, 5)
			m.light(v(12, 4, 4), Color("fff0d0"), 2.6, 12.0)
		# ---- weather, by the jar
		"d_aisle":
			var w: float = o.get("w", 16.0)
			m.size = v(w, 4, 1.6)
			m.box(v(0, 2.2, 0), v(w, 4.4, 0.3), Color("1f4644"), 9)
			for i in int(w / 4) + 1: m.box(v(-w / 2 + i * w / int(w / 4), 2.3, 0), v(0.24, 4.6, 1.6), Color("2a5a54"), 1)
			var cs: Array = [[Color("ff9a5a"), Color("ffd060")], [Color("7ab8f0"), Color("a0e0ff")], [Color("d8e4ff"), Color("b0c0f0")], [Color("b48af0"), Color("ffe060")]][n % 4]
			for j in 4:
				m.box(v(0, 0.35 + j * 1.05, 0), v(w, 0.1, 1.5), Color("3a6a60"), 1)
				for z: float in [-1.0, 1.0]:
					for i in int(w / 0.62): 
						if (i * 7 + j * 3) % 11 != 0: m.cyl(v(-w / 2 + 0.4 + i * 0.62, 0.4 + j * 1.05, z * 0.45), 0.22, 0.2, 0.5, cs[(i + j) % 2].darkened((i * 5 % 4) * 0.09), 0, 0.55, 6).cyl(v(-w / 2 + 0.4 + i * 0.62, 0.9 + j * 1.05, z * 0.45), 0.2, 0.2, 0.08, Color("e8dcc0"), 0, 0, 6)
			m.box(v(0, 5.4, 0), v(5.2, 1.5, 0.2), Color("fff4dc"), 0, 0.5) # clear of the snow
			for z: float in [-1.0, 1.0]: m.say(v(0, 5.4, z * 0.13), v(0, 0 if z > 0 else 180, 0), ["SUN", "RAIN", "SNOW", "THUNDER"][n % 4], 1.05, Color("6a2a34"), "bold")
			if n % 4 == 2:
				for i in int(w / 1.4): m.ball(v(-w / 2 + 0.7 + i * 1.4, 4.5, 0), v(0.95, 0.26, 0.9), WHITE, 15, 0.14, 5, 9)
			m.light(v(0, 3.4, 3.0), cs[1], 2.4, 11.0)
		"d_jar": # what somebody came in for
			m.size = v(0.8, 1, 0.8)
			var k: Color = [Color("ffb04a"), Color("7ac8ff"), Color("f0f4ff"), Color("c09aff")][n % 4]
			m.cyl(v(0, 0.05, 0), 0.42, 0.4, 0.95, k.lightened(0.3), 0, 0.5, 14).cyl(v(0, 1.0, 0), 0.36, 0.36, 0.16, Color("c8983a"), 0, 0.2, 14).ball(v(0, 0.5, 0), v(0.3, 0.26, 0.3), k, 0, 1.6).box(v(0, 0.5, 0.41), v(0.44, 0.3, 0.02), Color("fff4dc"), 0, 0.6).light(v(0, 1.2, 0.6), k, 2.2, 6.0)
		"d_cloud": # somebody who's over the counter, and everything else
			m.size = v(2, 2.4, 1.4)
			for i in 9: m.ball(v(sin(i * 2.4) * 0.75, 1.75 + cos(i * 1.7) * 0.28, cos(i * 2.4) * 0.3), v(0.62, 0.5, 0.52), c.lightened((i % 3) * 0.06), 15, 0.16, 7, 11)
			if o.get("face", 1):
				eyes(m, v(0, 1.85, 0.86), 0.26, 0.15)
				m.bar(v(-0.15, 1.5, 0.86), v(0.15, 1.5, 0.86), 0.04, INKY)
			if o.has("hat"): m.box(v(0, 2.42, 0.1), v(0.9, 0.22, 0.6), Color("2a6a58"), 15, 0.1).box(v(0, 2.32, 0.5), v(0.8, 0.06, 0.4), Color("2a6a58"))
			for i in 7: m.bar(v(-0.8 + i * 0.27, 1.15 - (i % 2) * 0.12, 0), v(-0.88 + i * 0.27, 0.62 - (i % 3) * 0.14, 0), 0.03, Color("8ad0ff"), 0, 0.9, 4)
			m.light(v(0, 2.4, 1.6), c.lightened(0.3), 1.5, 5.0)
		"d_till":
			m.size = v(3.6, 1.4, 1.4)
			m.box(v(0, 0.55, 0), v(3.6, 1.1, 1.4), Color("2a5a54"), 17).box(v(0, 1.14, 0), v(3.8, 0.1, 1.6), INKY, 0, 0.05).soft(v(1.1, 1.5, 0), v(1.0, 0.7, 0.8), 0.14, Color("c8983a"), 0, 0.12).box(v(1.1, 2.0, -0.1), v(0.8, 0.4, 0.1), Color("fff4dc"), 0, 0.8).say(v(1.1, 2.0, -0.04), v(0, 0, 0), "0.11", 0.26, INKY, "led")
			m.box(v(-1.3, 2.6, 0), v(0.08, 3.0, 0.08), INKY).ball(v(-1.3, 4.2, 0), v(0.42, 0.42, 0.42), Color("ffce80"), 0, 1.6).light(v(-1.0, 3.6, 1.4), Color("ffd090"), 2.0, 7.0)
		"d_umbrella":
			m.size = v(0, 0, 0)
			m.bar(v(0, 0, 0), v(0, 2.1, 0), 0.04, Color("6a3a24")).cyl(v(0, 1.75, 0), 1.1, 0.08, 0.5, c, 15, 0.15, 8).ball(v(0, 2.3, 0), v(0.06, 0.1, 0.06), GOLD)
		# ---- a slice of it
		"d_swag": # icing along the edge of a storey
			var w: float = o.get("w", 12.0)
			m.size = v(0, 0, 0)
			var k := maxi(1, int(w / 2.4))
			for i in k:
				var x := -w / 2 + (i + 0.5) * w / k
				for j in 7:
					var a := (j - 3) / 3.0
					m.ball(v(x + a * w / k * 0.46, -0.5 - (1.0 - a * a) * 0.7, 0.18), v(0.26, 0.2, 0.2), Color("fff4ea"), 15, 0.16, 5, 7)
				m.ball(v(x - w / k * 0.5, -0.45, 0.24), v(0.34, 0.34, 0.26), Color("ffb0c0"), 15, 0.2, 5, 8)
			for i in int(w / 0.7): m.ball(v(-w / 2 + 0.35 + i * 0.7, 0.06, 0.0), v(0.36, 0.26, 0.36), Color("fffaf2"), 15, 0.18, 5, 7)
		"d_bigcandle":
			m.size = v(1.2, 5, 1.2)
			m.cyl(v(0, 0, 0), 0.62, 0.58, 4.4, WHITE, 0, 0.12, 14)
			for i in 9: m.bar(v(cos(i * 0.9) * 0.62, i * 0.48, sin(i * 0.9) * 0.62), v(cos(i * 0.9 + 0.9) * 0.62, (i + 1) * 0.48, sin(i * 0.9 + 0.9) * 0.62), 0.12, hue(n * 0.21 + 0.95, 0.6), 0, 0.2, 5)
			m.bar(v(0, 4.4, 0), v(0.06, 4.8, 0), 0.05, INKY)
		"d_flame":
			m.size = v(0, 0, 0)
			m.ball(v(0, 0.55, 0), v(0.38, 0.62, 0.38), Color("ffa03a"), 0, 1.9, 7, 10).ball(v(0, 1.05, 0), v(0.18, 0.5, 0.18), Color("ffe080"), 0, 2.2, 6, 8).light(v(0, 0.6, 0.8), Color("ffb060"), 3.6, 10.0)
		"d_sugar": # one of the two on top
			m.size = v(0.9, 2, 0.8)
			var bride := n == 1
			if bride: m.cyl(v(0, 0, 0), 0.75, 0.24, 1.15, Color("fffaf4"), 15, 0.22, 16).ball(v(0, 1.75, -0.1), v(0.42, 0.5, 0.36), Color("fffaf4"), 15, 0.25)
			else:
				for x: float in [-0.14, 0.14]: m.bar(v(x, 0, 0), v(x, 0.7, 0), 0.13, INKY)
			m.soft(v(0, 1.1, 0), v(0.5, 0.75, 0.36), 0.14, Color("fffaf4") if bride else Color("2a2438"), 15, 0.1)
			m.ball(v(0, 1.72, 0.06), v(0.27, 0.29, 0.26), Color("f8dcc8"), 0, 0.12)
			eyes(m, v(0, 1.76, 0.28), 0.1, 0.06)
			m.bar(v(-0.07, 1.6, 0.31), v(0.07, 1.6, 0.31), 0.02, Color("c84a5a"))
			if bride: m.ball(v(0, 1.0, 0.36), v(0.24, 0.2, 0.18), Color("ff8aa0"), 15, 0.4)
			else: m.cyl(v(0, 1.95, 0.02), 0.36, 0.36, 0.04, INKY).cyl(v(0, 1.97, 0.02), 0.24, 0.26, 0.4, INKY).box(v(0, 1.36, 0.19), v(0.2, 0.09, 0.05), Color("c83a4a"))
			arm(m, v(0.26, 1.3, 0), v(0.44, 0.9, 0.2), Color("fffaf4") if bride else Color("2a2438")); arm(m, v(-0.26, 1.3, 0), v(-0.44, 0.9, 0.2), Color("fffaf4") if bride else Color("2a2438"))
		"d_ring":
			m.size = v(0, 0, 0)
			ring(m, v(0, 0.75, 0), 0.62, 0.12, Color("ffd040"), 0.7, 22)
			m.ball(v(0, 1.5, 0), v(0.24, 0.24, 0.24), Color("c0f0ff"), 0, 1.6, 4, 6).light(v(0, 1.0, 0.6), Color("ffe080"), 1.8, 5.0)
		"d_rings": # and the big ones, right at the top
			m.size = v(0, 0, 0)
			ring(m, v(-1.7, 2.8, 0), 2.6, 0.3, Color("ffe0a0"), 0.6, 28); ring(m, v(1.7, 2.8, 0.3), 2.6, 0.3, Color("ffe0a0"), 0.6, 28)
			for i in 9: m.ball(v((i - 4) * 0.9, 0.3, 0.5), v(0.6, 0.45, 0.5), [Color("ffb0c0"), Color("fffaf2"), Color("ffd0a0")][i % 3], 15, 0.25, 6, 9)
			m.light(v(0, 3.0, 2.5), Color("ffe0b0"), 3.4, 14.0)
		"d_cakeslice":
			m.size = v(1.4, 1, 1.4)
			m.box(v(0, 0.3, 0), v(1.4, 0.5, 1.0), Color("e8b878"), 11).box(v(0, 0.62, 0), v(1.4, 0.14, 1.0), Color("ff9ab0"), 15).box(v(0, 0.9, 0), v(1.4, 0.44, 1.0), Color("e8b878"), 11).soft(v(0, 1.2, 0), v(1.6, 0.24, 1.2), 0.1, Color("fffaf2"), 15, 0.1).ball(v(0, 1.42, 0), v(0.18, 0.18, 0.18), Color("d8203a"), 0, 0.4)
		"d_choux": # guests
			m.size = v(0.9, 1.3, 0.9)
			for i in 6: m.ball(v(cos(i) * 0.28, 0.3, sin(i) * 0.28), v(0.3, 0.3, 0.3), Color("d8984a"), 11, 0.08, 6, 8)
			for i in 3: m.ball(v(cos(i * 2.1) * 0.18, 0.72, sin(i * 2.1) * 0.18), v(0.27, 0.27, 0.27), Color("e0a458"), 11, 0.08, 6, 8)
			m.ball(v(0, 1.08, 0), v(0.27, 0.26, 0.27), Color("e8b068"), 11, 0.1).ball(v(0, 1.28, 0), v(0.2, 0.08, 0.2), Color("5a2c1a"), 0, 0.1)
			eyes(m, v(0, 1.08, 0.25), 0.1, 0.065)
		# ---- fore
		"d_golfball":
			m.size = v(0, 0, 0)
			m.ball(v(0, 0.55, 0), v(0.55, 0.55, 0.55), WHITE, 0, 0.35, 12, 18)
			for i in 40:
				var a := i * 2.4
				var y := 1.0 - (i + 0.5) / 20.0
				var r := sqrt(1.0 - y * y)
				m.ball(v(cos(a) * r, y, sin(a) * r) * 0.53 + v(0, 0.55, 0), v(0.07, 0.07, 0.07), Color("b8bcd0"), 0, 0.15, 4, 6)
			m.light(v(0, 1.2, 0.6), Color("f0f4ff"), 1.0, 3.5)
		"d_footdip": # five toes, if you happen to be up a ladder
			m.size = v(0, 0, 0)
			var dips := [[-9.0, 0.0, 3.1], [-6.4, 0.2, 2.7], [-3.6, 0.7, 2.5], [-0.8, 0.5, 2.9], [2.0, 0.0, 3.5], [7.4, -3.0, 2.9], [8.2, 1.2, 1.7], [7.4, 4.0, 1.5], [6.2, 6.4, 1.3], [4.6, 8.3, 1.1]]
			for q: Array in dips: m.cyl(v(q[0], 0.015, q[1]), q[2] + 0.35, q[2] + 0.35, 0.03, Color("7ab050"), 6, 0, 26)
			for q: Array in dips: m.cyl(v(q[0], 0.03, q[1]), q[2], q[2], 0.04, Color("2a5436"), 6, 0, 26)
		"d_lefts": # eleven of them, all brown. `how`: by the toe, by the heel, and at last by the cuff
			var how: int = o.get("how", 0)
			m.size = v(0, 0, 0)
			for x: float in [-6.6, 6.6]: m.bar(v(x, 0, 0), v(x, 4.4, 0), 0.1, Color("7a5a3a"), 1)
			m.bar(v(-6.6, 4.2, 0), v(6.6, 4.2, 0), 0.035, Color("f4ecdc"))
			for i in 11:
				var x := -5.6 + i * 1.12
				var brown := Color("54402e").lerp(Color("6e563e"), (i % 3) / 2.0)
				var low: float = [1.0, 0.45, 0.0][how] # which end's up
				var tip: float = sin(i * 2.7) * [0.35, 0.18, 0.0][how]
				var a := v(x + tip, 4.05, 0)
				var b := v(x - tip, 2.75, 0)
				m.bar(a, b, 0.21, brown, 15)
				var foot := a if low > 0.9 else b
				m.bar(foot, foot + v(0.55, (0.1 if low > 0.9 else (0.42 if low > 0.2 else -0.05)), 0), 0.19, brown, 15)
				m.ball(b if low > 0.9 else a, v(0.25, 0.1, 0.25), Color("5a3a26"), 15)
				for q: float in ([-0.14, 0.14] if how == 2 else [0.0]): m.box(a + v(q, 0.2, 0.1), v(0.07, 0.3, 0.1), Color("f0d8a0"))
		"d_covers": # pulled up over whoever's in the bed
			m.size = v(1.3, 0.5, 1.4)
			m.soft(v(0, 0.6, 0.42), v(1.36, 0.36, 1.3), 0.16, Color(str(o.get("c", "d85a6a"))), 15)
			m.soft(v(0, 0.66, -0.2), v(1.38, 0.3, 0.22), 0.1, Color("fff8ec"), 15)
		"d_firstcup": # on a plinth, and it's got ears
			m.size = v(2.4, 5.4, 2.4)
			m.box(v(0, 0.5, 0), v(2.4, 1.0, 2.4), Color("3a2a4a"), 17).box(v(0, 1.06, 0), v(2.6, 0.12, 2.6), GOLD, 0, 0.2)
			m.box(v(0, 0.5, 1.22), v(1.7, 0.6, 0.04), Color("f8d878"), 0, 0.5).say(v(0, 0.5, 1.26), v(0, 0, 0), "JUNE", 0.5, Color("3a2a4a"))
			m.cyl(v(0, 1.1, 0), 0.8, 0.5, 0.3, GOLD, 0, 0.3, 18).cyl(v(0, 1.4, 0), 0.24, 0.24, 0.9, GOLD, 0, 0.3, 12).ball(v(0, 1.9, 0), v(0.42, 0.3, 0.42), GOLD, 0, 0.4)
			m.ball(v(0, 3.0, 0), v(1.2, 0.95, 1.2), GOLD, 0, 0.35, 10, 18).cyl(v(0, 3.0, 0), 1.2, 1.4, 1.3, GOLD, 0, 0.35, 20).cyl(v(0, 4.3, 0), 1.52, 1.52, 0.16, Color("ffe8a0"), 0, 0.5, 20).cyl(v(0, 4.44, 0), 1.3, 1.3, 0.04, Color("7a5010"), 0, 0.1, 20)
			for q: float in [-1.0, 1.0]: # the ears
				for i in 7:
					var a0 := -1.3 + i * 0.4
					var a1 := a0 + 0.4
					m.bar(v(q * (1.25 + cos(a0) * 0.75), 3.45 + sin(a0) * 0.75, 0), v(q * (1.25 + cos(a1) * 0.75), 3.45 + sin(a1) * 0.75, 0), 0.13, GOLD, 0, 0.4, 8)
			m.light(v(0, 3.4, 2.4), Color("ffd890"), 3.0, 12.0)
		"d_golfhole":
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0.02, 0), 1.35, 1.35, 0.04, WHITE, 0, 0.5, 26).cyl(v(0, 0.07, 0), 1.18, 1.18, 0.02, Color("14141e"), 0, 0, 26)
			m.bar(v(0, 0, -0.9), v(0, 5.4, -0.9), 0.08, WHITE, 0, 0.3)
			for i in 5: m.box(v(0.26 + i * 0.36, 4.7 + sin(i * 0.9) * 0.1, -0.9), v(0.37, 1.2 - i * 0.12, 0.05), Color("e83a3a"), 15, 0.5)
			m.say(v(0.8, 4.7, -0.85), v(0, 0, 0), str(n), 0.7, WHITE, "bold").light(v(0.6, 3.4, 1.0), Color("ffd0b0"), 2.4, 9.0)
		"d_mill":
			m.size = v(5, 9, 5)
			m.cyl(v(0, 0, 0), 2.9, 1.9, 8.0, Color("d8c0a0"), 13, 0.03, 18).ball(v(0, 8.0, 0), v(2.2, 1.7, 2.2), Color("a83a2e"), 3, 0.03, 8, 18)
			m.box(v(0, 1.3, 2.7), v(1.9, 2.6, 0.5), Color("1a1420")).ball(v(0, 2.6, 2.72), v(0.95, 0.6, 0.25), Color("1a1420"))
			for y: float in [4.2, 6.2]: m.box(v(0, y, 2.42 - y * 0.03), v(0.8, 1.0, 0.3), Color("ffce80"), 0, 1.7)
			m.bar(v(0, 7.2, 1.6), v(0, 7.2, 3.2), 0.3, Color("6a4a2a")).light(v(0, 4.0, 5.0), Color("ffc880"), 2.8, 11.0)
		"d_sails":
			m.size = v(0, 0, 0)
			for i in 4:
				m.at(v(0, 0, 0), v(0, 0, i * 90.0)).box(v(0, 3.4, 0), v(0.2, 6.4, 0.16), Color("8a6a44"), 1).box(v(0.62, 3.9, 0), v(1.05, 5.0, 0.05), Color("f0e4cc"), 15, 0.15)
				for j in 5: m.box(v(0.6, 1.6 + j * 1.15, 0.05), v(1.2, 0.09, 0.06), Color("8a6a44"))
				m.at()
			m.ball(v(0, 0, 0.1), v(0.45, 0.45, 0.3), GOLD, 0, 0.3)
		"d_castle":
			m.size = v(11, 8, 5)
			var s := Color("d0b8a4")
			m.box(v(-3.6, 2.0, 0), v(4.0, 4.0, 3.4), s, 13, 0.03).box(v(3.6, 2.0, 0), v(4.0, 4.0, 3.4), s, 13, 0.03).box(v(0, 3.6, 0), v(4.0, 1.8, 3.0), s, 13, 0.03)
			for q: Array in [[-5.4, 1.4, 6.0, 1.2], [5.4, 1.4, 6.0, 1.2], [-2.0, 0.2, 8.6, 1.3], [2.0, 0.2, 8.6, 1.3], [0.0, -1.6, 11.0, 1.5]]:
				m.cyl(v(q[0], 0 if absf(q[0]) > 0.1 else 3.0, q[1]), q[3], q[3], q[2] - (0.0 if absf(q[0]) > 0.1 else 3.0), s.lightened(0.05), 13, 0.03, 14).cyl(v(q[0], q[2], q[1]), q[3] * 1.25, 0.03, 2.8, Color("7a3448"), 3, 0.05, 14).box(v(q[0], q[2] - 1.2, q[1] + q[3]), v(0.5, 0.9, 0.12), Color("ffce80"), 0, 1.8)
			for i in 5: m.box(v(-5.0 + i * 0.8, 4.3, 1.5), v(0.5, 0.6, 0.5), s, 13).box(v(1.8 + i * 0.8, 4.3, 1.5), v(0.5, 0.6, 0.5), s, 13)
			m.light(v(0, 4, 5), Color("ffc890"), 3.0, 13.0)
		"d_volcano":
			m.size = v(12, 9, 11)
			m.cyl(v(0, 0, 0), 7.0, 2.6, 8.0, Color("5a4448"), 13, 0.02, 22).cyl(v(0, 8.0, 0), 2.3, 2.3, 0.05, Color("ff8a3a"), 0, 2.2, 22)
			for i in 9:
				var a := i * TAU / 9 + 0.3
				var q := v(cos(a) * 2.6, 8.0, sin(a) * 2.6)
				m.ball(q, v(0.9, 0.6, 0.9), Color("6a5052"), 13, 0, 5, 8)
				if i % 2: m.bar(q, v(cos(a + 0.1) * (4.2 + i % 3), 5.4 - i % 3 * 1.6, sin(a + 0.1) * (4.2 + i % 3)), 0.4, Color("ff7a2a"), 0, 1.9, 7, 0.16)
			m.light(v(0, 9.5, 2), Color("ff8a4a"), 5.0, 18.0)
		"d_spotdot": # the way it'll go
			m.size = v(0, 0, 0)
			m.ball(v(0, 0.16, 0), v(0.16, 0.05, 0.16), Color("fff0a0"), 0, 1.8, 5, 8)
		"d_club": # leaning on a tree, waiting to be asked
			m.size = v(0, 0, 0)
			m.bar(v(0, 0.1, 0), v(0.5, 5.6, -0.6), 0.11, Color("c0c4d0"), 0, 0.15).bar(v(0.4, 4.4, -0.46), v(0.5, 5.6, -0.6), 0.17, INKY).soft(v(-0.4, 0.3, 0.05), v(1.5, 0.6, 0.5), 0.2, Color("a87038"), 1, 0.1)
		_: return false
	return true
