class_name Dreamy3
extends Dreamy2
## What the second lot of dreams is made of: a table that goes out to sea, a night train, a canyon of jelly,
## a mountain made of bedding, five doors in a desert and a pair of skates.


## A star like the ones on a quilt, lying on whatever's under it.
static func patch(m: Kit.Mesher, p: Vector3, r: float, a: Color, b: Color, turn := Vector3.ZERO) -> void:
	var keep := m.xf
	m.xf = keep * Transform3D(Basis.from_euler(turn * PI / 180.0), p)
	for i in 8:
		var q := i * TAU / 8
		var tip := v(cos(q) * r, 0, sin(q) * r)
		var l := v(cos(q - 0.39) * r * 0.5, 0.02, sin(q - 0.39) * r * 0.5)
		var k := v(cos(q + 0.39) * r * 0.5, 0.02, sin(q + 0.39) * r * 0.5)
		m.quad(v(0, 0.03, 0), k, tip, l, a if i % 2 else b, 15, 0.12)
	m.xf = keep


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	var g: float = o.get("g", 0.0)
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---- the tide's gone out
		"d_feast": # eight metres of table, laid for whoever turns up
			m.size = v(8, 1, 2.4)
			m.box(v(0, 0.92, 0), v(8.0, 0.1, 2.5), Color("f4ecd8"), 15, 0.1)
			for z: float in [-1.0, 1.0]:
				for i in 8: m.box(v(-3.5 + i, 0.62, z * 1.27), v(0.98, 0.62 + (i % 3) * 0.06, 0.07), Color("e8dcc0") if i % 2 else Color("f4ecd8"), 15, 0.06)
			for x: float in [-3.4, 3.4]: m.box(v(x, 0.3, 0), v(0.24, 0.6, 1.8), Color("5a3a24"), 1)
			for i in 4:
				for z: float in [-1.0, 1.0]:
					var x := -3.0 + i * 2.0
					m.cyl(v(x, 0.98, z * 0.8), 0.28, 0.32, 0.03, WHITE, 0, 0.15, 14).cyl(v(x, 1.01, z * 0.8), 0.18, 0.2, 0.02, hue(0.55 + i * 0.03, 0.3), 0, 0.1, 12)
					m.cyl(v(x + 0.45, 0.98, z * 0.62), 0.07, 0.09, 0.2, Color("a0d8e8"), 0, 0.4, 7)
					m.box(v(x - 0.42, 0.99, z * 0.8), v(0.04, 0.02, 0.34), GOLD)
			if n % 2 == 0:
				m.cyl(v(0, 0.98, 0), 0.2, 0.14, 0.3, Color("4a7ab0"), 14)
				for i in 9: m.ball(v(sin(i * 2.4) * 0.28, 1.42 + (i % 3) * 0.12, cos(i * 2.4) * 0.28), v(0.17, 0.15, 0.17), WHITE if i % 3 else Color("ffc0c8"), 0, 0.25, 5, 7)
			else:
				m.cyl(v(0, 0.98, 0), 0.22, 0.18, 0.08, GOLD).cyl(v(0, 1.0, 0), 0.05, 0.05, 1.5, GOLD).bar(v(0, 2.45, 0), v(0.5, 2.5, 0), 0.05, GOLD).cyl(v(0.6, 2.1, 0), 0.5, 0.14, 0.4, Color("ffd890"), 0, 1.4, 14).light(v(0.6, 1.9, 0), Color("ffce80"), 2.4, 8.0)
		"d_dinerchair":
			m.size = v(0.6, 1, 0.6)
			m.cyl(v(0, 0.5, 0), 0.3, 0.3, 0.07, Color("9a5a2a"), 1, 0, 12)
			for q: Array in [[-0.2, -0.2], [0.2, -0.2], [-0.2, 0.2], [0.2, 0.2]]: m.bar(v(q[0], 0.5, q[1]), v(q[0] * 1.3, 0, q[1] * 1.3), 0.035, Color("6a3a1c"))
			for i in 8:
				var a := i * PI / 8
				var b := (i + 1) * PI / 8
				m.bar(v(cos(a) * 0.27, 0.55 + sin(a) * 0.62, -0.26), v(cos(b) * 0.27, 0.55 + sin(b) * 0.62, -0.26), 0.035, Color("9a5a2a"), 0, 0, 5)
		"d_paperboat":
			m.size = v(1.6, 1, 0.8)
			var w := Color("f8f0dc")
			for z: float in [-1.0, 1.0]:
				m.quad(v(-1.4, 0.75, 0), v(-0.8, 0.0, z * 0.12), v(0.8, 0.0, z * 0.12), v(1.4, 0.75, 0), w, 0, 0.2)
				m.quad(v(-1.4, 0.75, 0), v(-0.5, 0.12, z * 0.5), v(0.5, 0.12, z * 0.5), v(1.4, 0.75, 0), w.darkened(0.06), 0, 0.25)
				m.quad(v(-0.55, 0.3, z * 0.1), v(0.55, 0.3, z * 0.1), v(0.02, 1.35, 0), v(-0.02, 1.35, 0), w.darkened(0.03), 0, 0.3)
			for i in 4: m.box(v(0, 0.4 + i * 0.14, 0.14 - i * 0.02), v(0.5 - i * 0.1, 0.03, 0.02), Color("6a7ab0"))
		"d_whaletail": # the rest of her's under the sand
			var w := Color("3e5f86")
			for i in 14:
				var k := i / 13.0
				m.ball(v(sin(k * 1.4) * 1.2, k * 13.0, 0), v(2.5 - k * 1.7, 1.2, 1.9 - k * 1.2), w.lightened(k * 0.12), 0, 0.06, 6, 14)
			for z: float in [-1.0, 1.0]:
				for i in 12:
					var k := i / 11.0
					m.ball(v(1.2 + sin(k * PI) * 0.7, 13.2 + k * 3.4 - k * k * 1.2, z * (0.5 + k * 7.4)), v(1.5 * (1.15 - k) + 0.25, 0.42 * (1.2 - k) + 0.1, 0.8), w.lightened(0.1 + k * 0.1), 0, 0.09, 6, 12)
				for i in 9: m.bar(v(1.4, 14.0 + i * 0.12, z * (1.4 + i * 0.7)), v(1.6, 12.6 - (i * 7 % 5) * 0.9, z * (1.4 + i * 0.7)), 0.05, Color("b0e8ff"), 0, 0.9, 4, 0.01)
			for i in 14: m.ball(v(sin(i * 0.45) * 5.0, 0.1, cos(i * 0.45) * 4.4), v(1.5, 0.5 + (i % 3) * 0.2, 1.2), Color("b8a078"), 12, 0, 5, 8)
			m.light(v(5, 9, 0), Color("80c0ff"), 3.0, 18.0)
		"d_plug":
			m.size = v(2.6, 1.5, 2.6)
			m.cyl(v(0, 0.0, 0), 1.2, 1.5, 0.8, Color("2a2a34"), 0, 0.05, 22).cyl(v(0, 0.8, 0), 1.7, 1.6, 0.25, Color("3a3a48"), 0, 0.08, 22)
			ring(m, v(0, 1.5, 0), 0.5, 0.1, Color("d8dce0"), 0.15, 14)
			for i in 14: m.ball(v(0.9 + i * 0.42, 1.2 - minf(i * 0.22, 1.0), sin(i * 0.7) * 0.5), v(0.17, 0.17, 0.17), Color("d8dce0"), 0, 0.15, 5, 7)
		"d_plughole":
			m.cyl(v(0, 0.01, 0), 2.6, 2.6, 0.05, Color("d8dce0"), 0, 0.1, 28).cyl(v(0, 0.06, 0), 2.0, 2.0, 0.02, Color("0c0c18"), 0, 0, 28)
			for i in 9: ring(m, v(0, 0.09, 0), 0.5 + i * 0.33, 0.035, Color("6ab8e0"), 0.6, 18, true)
		"d_weedrock":
			m.size = v(2.2, 1, 1.7)
			m.ball(v(0, 0.35, 0), v(1.2, 0.75, 0.9), Color("4a4648"), 12, 0, 6, 10).ball(v(0.6, 0.2, 0.5), v(0.7, 0.5, 0.55), Color("565052"), 12, 0, 5, 8)
			for i in 11: m.ball(v(sin(i * 2.1) * 0.8, 0.85 - absf(sin(i * 2.1)) * 0.3, cos(i * 1.7) * 0.5), v(0.34, 0.12, 0.26), Color("6a6a24").lerp(Color("3a5a2a"), i / 11.0), 6, 0, 4, 7)
			if n % 3 == 0:
				for i in 5: m.bar(v(0.7, 0.72, 0.62), v(0.7 + cos(i * TAU / 5) * 0.34, 0.72 + sin(i * TAU / 5) * 0.34, 0.66), 0.09, Color("ff8a4a"), 0, 0.3, 6, 0.03)
		"d_bigchair": # somebody's expected
			m.size = v(6, 8, 6)
			m.box(v(0, 4.2, 0), v(6.0, 0.6, 6.0), Color("7a4a2a"), 1).soft(v(0, 4.8, 0), v(5.4, 0.8, 5.4), 0.4, Color("a83a4a"), 15)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]: m.cyl(v(x * 2.6, 0, z * 2.6), 0.28, 0.36, 4.2 if z > 0 else 11.0, Color("7a4a2a"), 1, 0, 9)
				m.ball(v(x * 2.6, 11.2, -2.6), v(0.6, 0.6, 0.6), GOLD, 0, 0.25)
			for i in 3: m.box(v(0, 6.6 + i * 1.7, -2.6), v(5.0, 0.9, 0.3), Color("8a5632"), 1)
			m.box(v(0, 5.6, 2.2), v(2.2, 1.3, 0.1), Color("fff4dc"), 0, 0.3).say(v(0, 5.6, 2.27), v(0, 0, 0), "11", 1.0, Color("6a2a34"), "neon").light(v(0, 6.5, 4), Color("ffd890"), 2.0, 9.0)
		"d_sea": # comes and goes
			var w: float = o.get("w", 120.0)
			var d: float = o.get("d", 80.0)
			for j in 8:
				for i in 10: m.quad(v(-w + i * w / 10, 0, (j + 1) * d / 8), v(-w + (i + 1) * w / 10, 0, (j + 1) * d / 8), v(-w + (i + 1) * w / 10, 0, j * d / 8), v(-w + i * w / 10, 0, j * d / 8), Color("1f5a80"), 19, 0.1)
			for i in 40: m.ball(v(sin(i * 0.9) * 0.9, 0.08, i * d / 40 + 1.0), v(0.9, 0.24, 1.3), WHITE, 0, 0.35, 5, 8)
		# ---- the sleeper
		"d_carriage":
			var w: float = o.get("w", 18.0)
			m.box(v(0, -0.32, 0), v(w, 0.6, 7.0), c.darkened(0.45), 17).box(v(0, -0.9, 0), v(w - 1.0, 0.7, 5.6), INKY)
			m.box(v(0, 1.05, -3.42), v(w, 2.1, 0.16), c, 17).box(v(0, 3.4, -3.42), v(w, 0.5, 0.16), c, 17).box(v(0, 3.75, -3.3), v(w + 0.2, 0.22, 0.6), GOLD, 0, 0.2)
			for i in int(w / 3) + 1: m.box(v(-w / 2 + minf(i * 3.0, w), 2.6, -3.42), v(0.4, 1.4, 0.18), c, 17)
			for i in int(w / 3): m.box(v(-w / 2 + 1.5 + i * 3.0, 2.0, -3.3), v(2.4, 0.08, 0.2), GOLD).cyl(v(-w / 2 + 0.05 + i * 3.0, 2.75, -3.2), 0.2, 0.1, 0.24, Color("ffd890"), 0, 1.5, 8)
			for x: float in [-1.0, 1.0]:
				m.box(v(x * w / 2 - x * 0.08, 1.9, -2.6), v(0.16, 3.8, 1.6), c, 17).box(v(x * w / 2 - x * 0.08, 0.5, 2.9), v(0.16, 1.0, 1.2), c, 17)
				for z: float in [-2.2, 2.2]: m.at(v(x * w * 0.34, -1.3, z + 0.7), v(90, 0, 0)).cyl(v(0, 0, 0), 0.75, 0.75, 0.2, Color("5a5a68"), 0, 0, 16).at()
			m.box(v(0, 0.16, 3.4), v(w, 0.3, 0.16), GOLD, 0, 0.1)
			for i in 3: m.light(v(-w / 3 + i * w / 3, 2.6, -1.6), Color("ffd090"), 1.6, 7.0)
		"d_berth":
			m.size = v(2.4, 2.2, 1.4)
			for y: float in [0.35, 1.75]:
				m.box(v(0, y, 0), v(2.4, 0.14, 1.2), Color("6a3a24"), 1).soft(v(0, y + 0.2, 0), v(2.2, 0.26, 1.1), 0.1, WHITE, 15).soft(v(0.3, y + 0.3, 0.02), v(1.6, 0.2, 1.16), 0.09, c, 16).soft(v(-0.85, y + 0.36, 0), v(0.45, 0.2, 0.8), 0.09, WHITE, 15)
			for x: float in [-1.2, 1.2]: m.box(v(x, 1.25, 0.5), v(0.1, 2.5, 0.1), GOLD)
			for i in 4: m.bar(v(-0.25 + 1.2, 0.5 + i * 0.4, 0.62), v(0.25 + 1.2, 0.5 + i * 0.4, 0.62), 0.03, GOLD)
		"d_loco":
			m.size = v(12, 4, 5)
			m.at(v(0, 2.2, 0), v(0, 0, -90)).cyl(v(0, -5, 0), 1.9, 1.9, 9.5, Color("243a4a"), 0, 0.03, 20).cyl(v(0, 4.5, 0), 2.0, 1.7, 0.4, GOLD, 0, 0.15, 20).at()
			for i in 4: m.at(v(-4 + i * 2.6, 2.2, 0), v(0, 0, -90)).cyl(v(0, 0, 0), 1.97, 1.97, 0.18, GOLD, 0, 0.1, 20).at()
			m.cyl(v(3.4, 3.9, 0), 0.5, 0.95, 1.9, INKY, 0, 0, 14).ball(v(0, 4.2, 0), v(0.8, 0.8, 0.8), GOLD, 0, 0.2).box(v(-6.2, 2.6, 0), v(3.4, 4.6, 4.4), Color("8a2a34"), 17).box(v(-6.2, 5.0, 0), v(4.0, 0.3, 5.0), INKY)
			m.at(v(5.3, 2.3, 0), v(0, 0, -90)).cyl(v(0, 0, 0), 0.7, 0.8, 0.3, Color("fff0b0"), 0, 2.4, 14).at()
			for x: float in [-3.4, -0.4, 2.6]: m.at(v(x, 0.4, 2.3), v(90, 0, 0)).cyl(v(0, 0, 0), 1.25, 1.25, 0.25, Color("c83a3a"), 0, 0.05, 18).cyl(v(0, 0.25, 0), 0.3, 0.3, 0.1, GOLD).at()
			m.bar(v(-3.4, 0.2, 2.7), v(2.6, 0.2, 2.7), 0.13, GOLD).light(v(7.5, 2.4, 0), Color("fff0b0"), 4.0, 14.0)
		"d_quilthill":
			var w: float = o.get("w", 16.0)
			var h: float = o.get("h", 9.0)
			var cs := [Color("a8424a"), Color("e8dcc0"), Color("3a6078"), Color("c8a078"), Color("5a4a6a")]
			var r := v(w * 0.5, h, w * 0.42)
			for j in 9: # sewn from squares, all the way over
				for i in 26:
					var four: Array = []
					for z: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
						var a := z.x * TAU / 26.0
						var b := z.y * PI / 18.0
						four.append(v(sin(a) * cos(b), sin(b), cos(a) * cos(b)) * r)
					m.quad(four[0], four[1], four[2], four[3], cs[(i / 2 * 2 + j / 2 * 3 + n + (i / 2 * j / 2) % 2) % 5].darkened(0.1 if (i + j) % 2 else 0.0), 15, 0.05)
		"d_hugepillow":
			m.at(v(0, 3.4, 0), v(o.get("tilt", -14.0), 0, o.get("roll", 8.0))).soft(v(0, 0, 0), v(15, 5.4, 9), 2.7, Color("f0e6d0"), 15, 0.06, 12, 24)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]: m.ball(v(x * 7.1, 0, z * 4.1), v(1.0, 0.6, 0.9), Color("e8c890"), 15, 0.08)
			m.box(v(0, 0, 4.5), v(12, 0.16, 0.16), Color("c8a060")).at()
		"d_sheep":
			m.size = v(1.2, 1.2, 0.8)
			for i in 12: m.ball(v(cos(i * 2.4) * 0.38, 0.72 + sin(i * 1.3) * 0.2, sin(i * 2.4) * 0.26), v(0.3, 0.28, 0.28), WHITE, 15, 0.12, 5, 8)
			for x: float in [-0.3, 0.3]:
				for z: float in [-0.17, 0.17]: m.bar(v(x, 0.5, z), v(x, 0, z), 0.06, INKY)
			var h := v(0.0, 1.05, 0.42)
			m.ball(h, v(0.22, 0.27, 0.24), Color("3a3440"), 0, 0.04)
			for x: float in [-1.0, 1.0]: m.ball(h + v(x * 0.27, 0.06, -0.04), v(0.14, 0.06, 0.07), Color("4a4450"))
			m.ball(h + v(0, 0.24, -0.06), v(0.2, 0.14, 0.18), WHITE, 15, 0.12)
			eyes(m, h + v(0, 0.06, 0.2), 0.1, 0.065)
			m.box(v(0, 0.72, 0.62), v(0.3, 0.2, 0.03), Color("ffe08a"), 0, 0.3).say(v(0, 0.72, 0.65), v(0, 0, 0), str(n), 0.2, INKY)
			match int(o.get("hat", 0)):
				1: m.cyl(h + v(0, 0.3, 0), 0.32, 0.32, 0.04, Color("2a3a5a")).cyl(h + v(0, 0.33, 0), 0.24, 0.27, 0.18, Color("2a3a5a")).box(h + v(0, 0.4, 0.26), v(0.16, 0.1, 0.03), GOLD, 0, 0.4)
				2: m.cyl(h + v(0, 0.3, 0), 0.4, 0.4, 0.03, Color("e0c080")).cyl(h + v(0, 0.33, 0), 0.22, 0.2, 0.16, Color("e0c080")).cyl(h + v(0, 0.33, 0), 0.225, 0.225, 0.05, Color("c83a4a"))
				3: m.cyl(h + v(0, 0.28, 0), 0.22, 0.02, 0.5, Color("7a5ac8"), 15).ball(h + v(0, 0.8, 0), v(0.08, 0.08, 0.08), WHITE)
		"d_flygoose": # legs up, neck out, as they should be
			m.size = v(2.2, 0.6, 1.6)
			m.ball(v(0, 0.5, -0.1), v(0.24, 0.21, 0.42), WHITE, 0, 0.08).ball(v(0, 0.54, -0.55), v(0.12, 0.07, 0.18), WHITE, 0, 0.08)
			m.bar(v(0, 0.54, 0.2), v(0, 0.62, 0.82), 0.075, WHITE, 0, 0.08).ball(v(0, 0.65, 0.9), v(0.1, 0.09, 0.13), WHITE, 0, 0.08).ball(v(0, 0.63, 1.05), v(0.05, 0.03, 0.1), Color("f0942a"))
			for x: float in [-1.0, 1.0]:
				m.at(v(x * 0.55, 0.62, -0.02), v(0, x * -14, x * 16)).ball(v(0, 0, 0), v(0.5, 0.05, 0.24), Color("e8e4dc"), 0, 0.08).at(v(x * 1.15, 0.72, -0.2), v(0, x * -34, x * 4)).ball(v(0, 0, 0), v(0.4, 0.04, 0.15), Color("b8b4c0"), 0, 0.05).at()
		"d_driverhat": # by itself, for when it's in the air
			m.size = v(0.6, 0.3, 0.6)
			m.cyl(v(0, 0, 0), 0.32, 0.32, 0.04, Color("2a3a5a")).cyl(v(0, 0.03, 0), 0.24, 0.27, 0.18, Color("2a3a5a")).box(v(0, 0.1, 0.26), v(0.16, 0.1, 0.03), GOLD, 0, 0.4)
		"d_glimlamp": # out, till somebody dusts it
			m.size = v(0.6, 2, 0.6)
			m.cyl(v(0, 0, 0), 0.34, 0.26, 0.12, GOLD).cyl(v(0, 0, 0), 0.05, 0.05, 1.5, GOLD).cyl(v(0, 1.45, 0), 0.46, 0.26, 0.5, Color("ffce80") if o.get("lit", 0) else Color("4a4450"), 15, 1.5 if o.get("lit", 0) else 0.0, 14)
			if o.get("lit", 0): m.light(v(0, 1.6, 0.4), Color("ffce80"), 3.4, 10.0)
			else:
				for i in 5: # finger marks, on the side you see
					var a := PI / 4 + (i - 2) * 0.3
					m.bar(v(cos(a) * 0.3, 1.88, sin(a) * 0.3), v(cos(a) * 0.46, 1.47, sin(a) * 0.46), 0.015, Color("c8c8d8"), 0, 0.2, 3)
		# ---- it wobbles
		"d_jellymesa":
			var r: float = o.get("r", 6.0)
			var h: float = o.get("h", 6.0)
			for i in 14:
				var a := i * TAU / 14
				m.bar(v(cos(a) * r * 0.86, -0.2, sin(a) * r * 0.86), v(cos(a) * r * 0.7, h * 0.9, sin(a) * r * 0.7), r * 0.21, c, 11, g, 8, r * 0.17).ball(v(cos(a) * r * 0.69, h * 0.9, sin(a) * r * 0.69), v(r * 0.18, h * 0.08, r * 0.18), c.lightened(0.15), 11, g, 5, 8)
			m.cyl(v(0, 0, 0), r * 0.86, r * 0.74, h * 0.93, c.darkened(0.06), 11, g, 20)
			m.cyl(v(0, h * 0.93, 0), r * 0.74, r * 0.7, h * 0.05, c.lightened(0.12), 11, g, 20)
			for i in 8: m.ball(v(cos(i * 2.4) * r * 0.95, h * (0.15 + (i % 5) * 0.15), sin(i * 2.4) * r * 0.95), Vector3.ONE * (0.12 + (i % 3) * 0.1), WHITE, 0, 0.5, 5, 7)
			m.light(v(0, h + 2.0, r * 0.4), c, 2.2, r * 2.2)
		"d_boing": # the bouncy bit
			m.cyl(v(0, 0.02, 0), 1.35, 1.15, 0.22, Color("ffe08a"), 11, 0.7, 20).cyl(v(0, 0.24, 0), 0.95, 0.8, 0.1, Color("ff9ac0"), 11, 0.9, 18)
			for i in 3: m.at(v(0, 0.36, 0.42 - i * 0.42), v(0, 0, 0)).bar(v(-0.4, 0, 0.12), v(0, 0, -0.18), 0.07, WHITE, 0, 1.0, 4).bar(v(0.4, 0, 0.12), v(0, 0, -0.18), 0.07, WHITE, 0, 1.0, 4).at()
			m.light(v(0, 1.2, 0), Color("ffe08a"), 1.4, 4.0)
		"d_fruit":
			m.size = v(1.4, 1.5, 1.4)
			match n:
				0:
					for x: float in [-1.0, 1.0]: m.ball(v(x * 0.5, 0.55, 0), v(0.55, 0.52, 0.55), Color("c8203a"), 0, 0.15).bar(v(x * 0.5, 1.0, 0), v(0, 1.9, 0), 0.05, Color("5a8a3a")).ball(v(x * 0.5 - 0.2, 0.8, 0.36), v(0.1, 0.08, 0.06), WHITE, 0, 0.8)
					m.ball(v(0.3, 1.9, 0), v(0.4, 0.06, 0.2), Color("5ab04a"))
					eyes(m, v(-0.5, 0.65, 0.5), 0.17, 0.1); eyes(m, v(0.5, 0.65, 0.5), 0.17, 0.1)
				1:
					for i in 10: m.ball(v(sin(i * 2.4) * 0.42 * (1.0 - i * 0.05), 0.35 + i * 0.13, cos(i * 2.4) * 0.36), v(0.34, 0.34, 0.34), Color("7a3ab8").lightened((i % 3) * 0.08), 0, 0.2, 6, 9)
					eyes(m, v(0, 1.05, 0.62), 0.2, 0.12)
					m.bar(v(0, 1.6, 0), v(0.1, 2.0, 0), 0.06, Color("6a8a3a"))
				_:
					m.cyl(v(0, 0.3, 0), 0.85, 0.85, 0.55, Color("ffd040"), 0, 0.25, 18).cyl(v(0, 0.29, 0), 0.32, 0.32, 0.58, Color("e8a820"), 0, 0.1, 12)
					for i in 14: m.box(v(cos(i * TAU / 14) * 0.6, 0.86, sin(i * TAU / 14) * 0.6), v(0.16, 0.03, 0.05), Color("e8a820"))
					eyes(m, v(0, 0.62, 0.86), 0.24, 0.13)
					m.bar(v(-0.16, 0.42, 0.87), v(0.16, 0.42, 0.87), 0.035, Color("8a4a10"))
		"d_bigspoon":
			m.at(v(0, 0, 0), v(0, 0, -16)).ball(v(0, 2.0, 0), v(2.3, 3.0, 0.5), Color("d0d4e0"), 0, 0.12, 9, 18).ball(v(0, 2.1, 0.24), v(1.9, 2.5, 0.4), Color("a8b0c4"), 0, 0.08, 9, 18).bar(v(0, 4.8, 0), v(0, 15.0, 0), 0.36, Color("d0d4e0"), 0, 0.12, 8, 0.62).ball(v(0, 15.0, 0), v(0.9, 1.2, 0.3), Color("d0d4e0"), 0, 0.15).at()
		"d_wobbler": # the canyon itself, when it wants a word
			m.size = v(3, 3, 3)
			for i in 10: m.bar(v(cos(i * TAU / 10) * 1.5, 0, sin(i * TAU / 10) * 1.5), v(cos(i * TAU / 10) * 1.15, 2.1, sin(i * TAU / 10) * 1.15), 0.5, Color("ff6a9a"), 11, 0.55, 8, 0.4)
			m.cyl(v(0, 0, 0), 1.6, 1.25, 2.3, Color("ff7aa8"), 11, 0.5, 18).ball(v(0, 2.3, 0), v(1.35, 0.5, 1.35), Color("ff9ac0"), 11, 0.6)
			eyes(m, v(0, 1.55, 1.68), 0.42, 0.24)
			for i in 7: m.ball(v((i - 3) * 0.13, 0.95 - 0.14 * (1.0 - absf(i - 3) / 3.0), 1.95), v(0.09, 0.05, 0.05), Color("8a1a44"))
			m.light(v(0, 2.6, 2.4), Color("ff8ab0"), 2.4, 9.0)
		# ---- up the linen
		"d_fold": # a crease as tall as a house
			var w: float = o.get("w", 6.0)
			m.size = v(w, 2, 2.2)
			for i in 5: m.at(v(0, 0.5 + i * 0.42, (i % 2) * 0.35 - 0.2), v(0, 0, 0)).soft(v(0, 0, 0), v(w, 0.6, 2.4 - i * 0.28), 0.3, WHITE if i % 2 else Color("dcd8e8"), 15, 0.05, 6, 12).at()
			for i in 6: m.bar(v(-w / 2 + 0.6 + i * (w - 1.2) / 5, 0.1, 1.24), v(-w / 2 + 0.7 + i * (w - 1.2) / 5, 2.3, 0.6), 0.05, Color("a8a0c0"), 0, 0, 4)
		"d_drape":
			var w: float = o.get("w", 12.0)
			var h: float = o.get("h", 8.0)
			for i in 9:
				var x := (i - 4) * w / 8.0
				var k := cos(x / w * PI * 0.92)
				m.cyl(v(x, 0, sin(i * 1.7) * 0.7), w * 0.11, w * 0.02, h * (0.35 + 0.65 * k), WHITE if i % 2 else Color("d4d4ea"), 15, 0.05, 9)
			m.bar(v(-w * 0.52, 0.3, 1.8), v(w * 0.52, 0.3, 1.8), 0.3, Color("c8c4dc"), 15, 0.03, 8)
		"d_liftpole":
			m.size = v(1.2, 6, 1.2)
			m.box(v(0, 0.3, 0), v(1.5, 0.6, 1.5), Color("7a5a34"), 2)
			for x: float in [-0.35, 0.35]: m.bar(v(x, 0.5, 0), v(x * 0.7, 9.4, 0), 0.16, Color("9a7a44"), 0, 0.05)
			for i in 6: m.bar(v(-0.35, 1.0 + i * 1.4, 0), v(0.35, 2.2 + i * 1.4, 0), 0.07, Color("9a7a44"))
			m.box(v(0, 9.5, 0), v(0.6, 0.3, 4.6), Color("b89048"), 0, 0.08)
			for z: float in [-2.0, 2.0]: m.at(v(0.3, 9.9, z), v(0, 0, -90)).cyl(v(0, -0.15, 0), 0.55, 0.55, 0.25, GOLD, 0, 0.2, 14).at()
			m.ball(v(0.7, 6.0, 0.3), v(0.3, 0.42, 0.3), Color("ffce80"), 0, 1.7).light(v(0.9, 5.8, 0.6), Color("ffce80"), 2.6, 10.0)
		"d_mitten":
			m.size = v(1.0, 1.6, 0.7)
			var r := Color(o.get("c", "c8303a"))
			m.soft(v(0, 1.0, 0), v(1.05, 1.3, 0.62), 0.42, r, 15, 0.1, 8, 14).ball(v(0.62, 0.85, 0), v(0.24, 0.4, 0.24), r, 15, 0.1)
			for i in 3: m.box(v(-0.28 + i * 0.28, 1.0, 0.31), v(0.06, 0.9, 0.05), r.darkened(0.2), 15)
			for i in 7: m.ball(v(-0.42 + i * 0.14, 0.32 if o.get("up", 0) == 0 else 0.32, 0), v(0.11, 0.2, 0.34), WHITE, 15, 0.1, 5, 7)
			if o.get("face", 0):
				eyes(m, v(0, 1.2, 0.34), 0.19, 0.12)
				if o["face"] < 2: m.bar(v(-0.13, 0.9, 0.36), v(0.13, 0.93, 0.36), 0.03, INKY)
				else: # it's pleased
					for i in 6: m.bar(v(-0.21 + i * 0.07, 0.97 - sin(i * PI / 6.0) * 0.12, 0.37), v(-0.14 + i * 0.07, 0.97 - sin((i + 1) * PI / 6.0) * 0.12, 0.37), 0.035, INKY)
					for x: float in [-0.34, 0.34]: m.ball(v(x, 1.02, 0.3), v(0.08, 0.06, 0.04), Color("ff9aa8"), 0, 0.1)
				for x: float in [-0.2, 0.2]: m.bar(v(x, 0.2, 0), v(x, 0, 0.05), 0.06, WHITE)
		"d_lodge":
			m.size = v(7, 4, 5)
			m.box(v(0, 1.4, 0), v(6.6, 2.8, 4.4), Color("7a4a2a"), 9).gable(v(0, 2.8, 0), v(7.8, 2.4, 5.8), WHITE, 15, Color("8a5632"), 9)
			for x: float in [-2.0, 0.0, 2.0]: m.box(v(x, 1.5, 2.23), v(1.1, 1.2, 0.05), Color("ffce80"), 0, 1.6)
			m.box(v(1.8, 5.0, -0.6), v(0.7, 1.6, 0.7), Color("7a6a60"), 2).light(v(0, 1.8, 4), Color("ffc070"), 3.4, 11.0)
		"d_tray":
			m.size = v(0, 0, 0)
			m.soft(v(0, 0.15, 0), v(1.2, 0.12, 2.0), 0.05, Color("c8ccd8"), 0, 0.15).soft(v(0, 0.24, 0), v(1.0, 0.06, 1.8), 0.03, Color("8a94a8"), 0, 0.05)
			for z: float in [-1.0, 1.0]: m.bar(v(-0.3, 0.3, z), v(0.3, 0.3, z), 0.05, Color("c8ccd8"))
		# ---- and behind this one
		"d_bigdoor":
			var w: float = o.get("w", 4.0)
			var h: float = o.get("h", 6.5)
			m.size = v(w + 1, h, 1.4)
			m.box(v(0, h * 0.45, 0), v(w, h * 0.9, 0.5), c, 17, 0.06)
			for i in 10: # the round top
				var a := i * PI / 10
				var b := (i + 1) * PI / 10
				m.quad(v(cos(a) * w / 2, h * 0.9 + sin(a) * w * 0.4, 0.25), v(cos(b) * w / 2, h * 0.9 + sin(b) * w * 0.4, 0.25), v(0, h * 0.9, 0.25), v(0, h * 0.9, 0.25), c.lightened(0.06), 17, 0.08)
				m.bar(v(cos(a) * (w / 2 + 0.3), h * 0.9 + sin(a) * (w * 0.4 + 0.3), 0.1), v(cos(b) * (w / 2 + 0.3), h * 0.9 + sin(b) * (w * 0.4 + 0.3), 0.1), 0.36, Color("d8a868"), 13, 0.05, 7)
			for x: float in [-1.0, 1.0]: m.box(v(x * (w / 2 + 0.3), h * 0.45, 0.1), v(0.7, h * 0.9, 0.8), Color("d8a868"), 13, 0.05)
			for y: float in [0.24, 0.66]:
				for x: float in [-1.0, 1.0]: m.box(v(x * w * 0.23, h * y, 0.28), v(w * 0.34, h * 0.32, 0.08), c.darkened(0.18), 17, 0.03)
			m.ball(v(w * 0.4, h * 0.42, 0.45), v(0.24, 0.24, 0.24), GOLD, 0, 0.5).light(v(0, h * 0.6, 3.0), c.lightened(0.4), 1.8, 7.0)
			if n: m.ball(v(0, h * 1.08, 0.4), v(0.55, 0.55, 0.2), GOLD, 0, 0.3).say(v(0, h * 1.08, 0.62), v(0, 0, 0), str(n), 0.7, INKY)
		"d_cliffset":
			var w: float = o.get("w", 44.0)
			for i in 22:
				var x := -w / 2 + i * w / 21.0
				var k := 1.0 - pow(absf(x) / (w / 2), 2.0) * 0.6
				m.box(v(x, 6.4 * k, -1.8 - (i % 3) * 0.5), v(w / 20.0, 12.8 * k + (i % 4) * 0.7, 3.0), [Color("b8683a"), Color("c87a48"), Color("a85a34")][i % 3], 12)
		"d_beam":
			m.size = v(1.2, 6, 1.2)
			for x: float in [-0.5, 0.5]:
				for z: float in [-0.5, 0.5]: m.bar(v(x, 0, z), v(x * 0.5, 9, z * 0.5), 0.08, INKY)
			for i in 7: m.bar(v(-0.45, i * 1.25, 0.4), v(0.45, 1.2 + i * 1.25, 0.4), 0.05, INKY)
			m.at(v(0, 9.6, 0), v(40, o.get("tilt", 0.0), 0)).cyl(v(0, -0.2, 0), 0.7, 0.7, 0.2, INKY).at(v(0, 9.6, 0), v(130, o.get("tilt", 0.0), 0)).cyl(v(0, -0.6, 0), 0.6, 0.85, 1.5, Color("8a6a3a"), 0, 0, 14).cyl(v(0, 0.9, 0), 0.8, 0.8, 0.05, Color("fff0b8"), 0, 2.6, 14).at().light(v(0, 8.0, 3.5), Color("ffe0a0"), 3.4, 15.0)
		"d_host": # a microphone that's all teeth
			m.size = v(1, 2, 0.8)
			m.cyl(v(0, 0, 0), 0.45, 0.4, 0.1, GOLD, 0, 0.3, 16).cyl(v(0, 0.1, 0), 0.06, 0.06, 0.9, GOLD).soft(v(0, 1.05, 0), v(0.62, 0.6, 0.42), 0.14, Color("e84a9a"), 15, 0.15)
			for x: float in [-1.0, 1.0]: m.ball(v(x * 0.15, 1.3, 0.22), v(0.16, 0.1, 0.06), GOLD, 0, 0.4)
			m.soft(v(0, 1.85, 0), v(0.95, 1.0, 0.8), 0.4, Color("c8ccd8"), 14, 0.12, 8, 14).box(v(0, 1.75, 0), v(0.98, 0.09, 0.84), GOLD, 0, 0.3)
			eyes(m, v(0, 2.05, 0.38), 0.2, 0.11)
			m.soft(v(0, 1.6, 0.4), v(0.62, 0.18, 0.1), 0.06, WHITE, 0, 0.7)
			for i in 6: m.box(v(-0.25 + i * 0.1, 1.6, 0.46), v(0.012, 0.18, 0.01), Color("8a8a98"))
			arm(m, v(0.3, 1.2, 0.05), v(0.85, 1.7, 0.3), Color("e84a9a")); arm(m, v(-0.3, 1.2, 0.05), v(-0.7, 0.9, 0.3), Color("e84a9a"))
			m.light(v(0, 2.2, 1.2), Color("ffc0e0"), 1.4, 5.0)
		"d_podium":
			m.size = v(1.6, 1.2, 0.8)
			m.box(v(0, 0.55, 0), v(1.6, 1.1, 0.8), Color("7a3a9a"), 17, 0.1).box(v(0, 1.14, 0), v(1.8, 0.1, 1.0), GOLD, 0, 0.2).box(v(0, 0.62, 0.42), v(1.2, 0.5, 0.05), INKY).say(v(0, 0.62, 0.46), v(0, 0, 0), o.get("t", "BURT"), 0.36, Color("ff9ad0"), "bold")
			for i in 8: m.ball(v(-0.7 + i * 0.2, 0.98, 0.44), v(0.05, 0.05, 0.04), Color("fff0a0"), 0, 1.9, 4, 6)
		"d_wheel":
			m.size = v(4.4, 5, 1)
			for i in 11:
				var a := i * TAU / 11
				var b := (i + 1) * TAU / 11
				var mid := (a + b) * 0.5
				m.quad(v(0, 3.2, 0), v(cos(a) * 2.4, 3.2 + sin(a) * 2.4, 0), v(cos(mid) * 2.4, 3.2 + sin(mid) * 2.4, 0), v(cos(b) * 2.4, 3.2 + sin(b) * 2.4, 0), hue(i / 11.0, 0.65), 0, 0.35)
				m.ball(v(cos(a) * 2.4, 3.2 + sin(a) * 2.4, 0.06), v(0.13, 0.13, 0.1), Color("fff0a0"), 0, 1.9, 5, 7)
			ring(m, v(0, 3.2, 0), 2.45, 0.12, GOLD, 0.3, 26)
			m.ball(v(0, 3.2, 0.1), v(0.4, 0.4, 0.2), GOLD, 0, 0.4).bar(v(-1.4, 0, -0.3), v(0, 3.2, -0.2), 0.14, Color("7a3a9a")).bar(v(1.4, 0, -0.3), v(0, 3.2, -0.2), 0.14, Color("7a3a9a"))
		# ---- two left skates
		"d_skate":
			m.size = v(3.2, 4, 7)
			var l := Color(o.get("c", "ece0cc"))
			m.soft(v(0, 2.0, 0.3), v(2.6, 1.7, 6.4), 0.8, l, 0, 0.04, 9, 18).soft(v(0, 3.4, -1.4), v(2.3, 4.2, 2.9), 0.7, l, 0, 0.04, 8, 16).cyl(v(0, 5.3, -1.4), 1.05, 1.05, 0.2, INKY, 0, 0, 16)
			for i in 2: m.box(v(0, 3.2 + i * 0.5, -1.4), v(2.36, 0.22, 2.96), Color("c8303a"), 0, 0.05)
			for i in 6: m.bar(v(-0.6, 3.0 + i * 0.36, 0.1), v(0.6, 3.12 + i * 0.36, 0.1), 0.09, WHITE, 0, 0.1)
			m.box(v(0, 1.1, 0.2), v(2.2, 0.35, 6.6), Color("5a4438"), 1)
			for z: float in [-2.0, 2.2]:
				m.box(v(0, 0.9, z), v(2.6, 0.24, 0.5), Color("a8b0bc"), 0, 0.1)
				for x: float in [-1.35, 1.35]: m.at(v(x - 0.35, 0.72, z), v(0, 0, -90)).cyl(v(0, 0, 0), 0.72, 0.72, 0.7, Color("d83a3a"), 0, 0.12, 16).cyl(v(0, 0.7, 0), 0.3, 0.3, 0.04, WHITE).at()
			m.ball(v(0, 1.0, 3.7), v(0.4, 0.4, 0.3), Color("d83a3a"))
		"d_judge": # a lamp with opinions
			m.size = v(1.4, 1.6, 1)
			m.box(v(0, 0.5, 0.3), v(1.5, 1.0, 0.6), Color("2a4a6a"), 17).box(v(0, 1.02, 0.3), v(1.6, 0.08, 0.7), GOLD)
			m.cyl(v(0, 0.9, -0.3), 0.3, 0.25, 0.7, hue(n * 0.31, 0.5, 0.5), 15).cyl(v(0, 1.6, -0.3), 0.06, 0.06, 0.2, GOLD).cyl(v(0, 1.75, -0.3), 0.52, 0.28, 0.46, hue(n * 0.31, 0.45), 15, 0.9, 14)
			eyes(m, v(0, 1.92, 0.08), 0.15, 0.085)
			arm(m, v(0.28, 1.4, -0.2), v(0.62, 1.7, 0.2), hue(n * 0.31, 0.5, 0.5))
			if o.has("t"): m.box(v(0.62, 2.1, 0.22), v(0.72, 0.6, 0.04), WHITE, 0, 0.5).say(v(0.62, 2.1, 0.25), v(0, 0, 0), o.t, 0.42, INKY).say(v(0.62, 2.1, 0.19), v(0, 180, 0), o.t, 0.42, INKY) # you're standing behind them
			m.light(v(0, 2.2, 0.9), hue(n * 0.31, 0.35), 1.6, 5.0)
		"d_hoop": # skate through it
			m.size = v(0, 0, 0)
			ring(m, v(0, 1.9, 0), 1.9, 0.12, c, 1.6 if o.get("lit", 1) else 0.1, 22)
			if o.get("lit", 1): m.light(v(0, 2, 0.4), c, 2.0, 6.0)
		"d_glitter":
			m.size = v(0, 0, 0)
			for i in 26: m.box(v(sin(i * 2.4) * (0.2 + i * 0.05), 0.04 + (i % 4) * 0.02, cos(i * 2.4) * (0.2 + i * 0.05)), v(0.2, 0.03, 0.12), hue(i * 0.17, 0.6), 0, 0.7)
		# ---- small, and somebody's
		"d_oddsock":
			var k := hue(n * 0.137 + 0.02, 0.6)
			var w := hue(n * 0.137 + 0.45, 0.35)
			for i in 6: m.box(v(0, 0.5 + i * 0.09, 0), v(0.26, 0.092, 0.16), k if i % 2 else w, 15, 0.35)
			m.soft(v(0, 0.36, 0.1), v(0.26, 0.24, 0.42), 0.1, k, 15, 0.35).ball(v(0, 0.36, 0.3), v(0.14, 0.12, 0.1), w, 15, 0.35).light(v(0, 0.9, 0.3), w, 0.8, 2.6)
		"d_flagpole":
			m.size = v(0, 0, 0)
			m.bar(v(0, 0, 0), v(0, 4.2, 0), 0.07, GOLD, 0, 0.3).ball(v(0, 4.3, 0), v(0.16, 0.16, 0.16), GOLD, 0, 0.8)
			for i in 5: m.box(v(0.2 + i * 0.34, 3.6 + sin(i * 0.9) * 0.08, 0), v(0.35, 1.0, 0.05), Color("e85a6a") if i % 2 else WHITE, 15, 0.4)
			m.light(v(0.6, 3.4, 1.0), Color("ffd0b0"), 2.0, 7.0)
		"d_globe":
			m.size = v(0.5, 0.6, 0.5)
			m.cyl(v(0, 0, 0), 0.24, 0.2, 0.14, Color("6a3a24"), 1, 0, 14).ball(v(0, 0.34, 0), v(0.24, 0.24, 0.24), hue(n * 0.11 + 0.5, 0.35), 0, 0.7).ball(v(-0.08, 0.44, 0.16), v(0.05, 0.05, 0.03), WHITE, 0, 1.5)
		"d_order": # it's a very large hand, and it's been careful
			m.size = v(0, 0, 0)
			m.box(v(0, 0.06, 0), v(2.2, 0.03, 3.2), Color("fff4dc"), 0, 0.3)
			for i in 11: m.box(v(0.1, 0.08, -1.2 + i * 0.24), v(1.4 - (i * 5 % 4) * 0.2, 0.01, 0.05), Color("6a5a7a")).box(v(-0.86, 0.08, -1.2 + i * 0.24), v(0.12, 0.012, 0.12), Color("a8424a") if i < n else Color("d8c8b0"))
		_: return false
	return true
