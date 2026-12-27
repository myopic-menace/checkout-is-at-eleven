class_name RoomProps
extends Dreamy
## What fills the rooms people use: panels, pictures, rugs, and what gets left about. Only on the two walls you can see from inside
## (the far one, and the one on the left), and nothing big anywhere somebody stands or walks: see lay().

const BROWN := Color("5a3a26")
const PALE := Color("fffaf0")
const TIN := Color("e4e8ec")
const BLACK := Color("2a2024")


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("in_"): return false
	var c := Color(o.get("c", "ffffff"))
	var c2 := Color(o.get("c2", "e8c070"))
	var n := int(o.get("n", 0))
	var w: float = o.get("w", 1.0)
	var d: float = o.get("d", 1.0)
	m.size = v(0, 0, 0)
	match kind:
		# ---------------------------------------------------------------- on the walls
		"in_panel": # boards along the foot of a wall, with a rail on top
			m.box(v(0, 0.5, 0.02), v(w, 1.0, 0.04), c, int(o.get("p", 8)))
			m.box(v(0, 0.08, 0.05), v(w, 0.16, 0.04), c.darkened(0.25), 1)
			m.box(v(0, 1.02, 0.045), v(w, 0.07, 0.06), c2, 1)
		"in_rail":
			for y: float in [1.04, 1.14]: m.box(v(0, y, 0.03), v(w, 0.045, 0.05), TIN)
			m.box(v(0, 0.52, 0.02), v(w, 1.0, 0.04), c, 14)
		"in_stripe":
			m.box(v(0, 1.05, 0.02), v(w, 0.16, 0.03), c)
			m.box(v(0, 1.19, 0.02), v(w, 0.05, 0.03), c2)
		"in_frame": _picture(m, w, o.get("h", 0.5), c, n)
		"in_sconce":
			m.box(v(0, 1.62, 0.03), v(0.12, 0.26, 0.05), Color("b8903a")).bar(v(0, 1.62, 0.05), v(0, 1.66, 0.17), 0.018, Color("b8903a"))
			m.cyl(v(0, 1.68, 0.18), 0.13, 0.07, 0.17, c, 0, 1.1, 12)
			if o.has("l"): m.light(v(0, 1.75, 0.4), c, 0.7, 2.6)
		"in_clock": # with a ring of neon
			m.at(v(0, 1.85, 0.03), v(90, 0, 0)).cyl(v(0, 0, 0), 0.36, 0.36, 0.05, c, 0, 1.5, 20).cyl(v(0, 0.03, 0), 0.29, 0.29, 0.05, Color("fff4dc"), 0, 0.3, 20).at()
			m.bar(v(0, 1.85, 0.13), v(0, 2.03, 0.13), 0.015, BROWN).bar(v(0, 1.85, 0.13), v(0.13, 1.9, 0.13), 0.015, BROWN)
			for i in 12: m.box(v(sin(i * TAU / 12) * 0.24, 1.85 + cos(i * TAU / 12) * 0.24, 0.115), v(0.025, 0.025, 0.01), BROWN)
		"in_mugs": # a shelf, and what hangs under it
			m.box(v(0, 1.72, 0.14), v(w, 0.04, 0.28), Color("8a5a38"), 1)
			for x: float in [-w / 2 + 0.08, w / 2 - 0.08]: m.box(v(x, 1.63, 0.08), v(0.03, 0.16, 0.14), BROWN)
			for i in int(w / 0.2): m.cyl(v(-w / 2 + 0.14 + i * 0.2, 1.54, 0.18), 0.05, 0.055, 0.11, [PALE, Color("d8584e"), Color("5fb0a8"), Color("f0c860")][i % 4])
			for i in int(w / 0.3): m.cyl(v(-w / 2 + 0.2 + i * 0.3, 1.74, 0.14), 0.085, 0.085, 0.2 - (i % 3) * 0.04, [Color("c84a40"), TIN, Color("e0b050")][i % 3], 0, 0, 10)
		"in_hood":
			m.quad(v(-0.5, 1.7, 0.6), v(0.5, 1.7, 0.6), v(0.3, 2.2, 0.3), v(-0.3, 2.2, 0.3), TIN)
			m.quad(v(0.5, 1.7, 0.6), v(0.5, 1.7, 0.02), v(0.3, 2.2, 0.02), v(0.3, 2.2, 0.3), TIN.darkened(0.12))
			m.quad(v(-0.5, 1.7, 0.02), v(-0.5, 1.7, 0.6), v(-0.3, 2.2, 0.3), v(-0.3, 2.2, 0.02), TIN.darkened(0.12))
			m.box(v(0, 1.67, 0.31), v(1.02, 0.07, 0.6), TIN.darkened(0.08)).box(v(0, 2.35, 0.15), v(0.5, 0.4, 0.28), TIN)
			for i in 4: m.bar(v(-0.36 + i * 0.24, 1.64, 0.56), v(-0.36 + i * 0.24, 1.42, 0.56), 0.012, TIN.darkened(0.3)).box(v(-0.36 + i * 0.24, 1.38, 0.56), v(0.08, 0.1, 0.02), TIN.darkened(0.2))
		"in_soap": # a shelf of boxes and bottles
			m.box(v(0, 1.45, 0.16), v(w, 0.04, 0.32), Color("9a6a42"), 1)
			for x: float in [-w / 2 + 0.1, w / 2 - 0.1]: m.box(v(x, 1.35, 0.1), v(0.04, 0.18, 0.18), BROWN)
			var x := -w / 2 + 0.16
			var i := n
			while x < w / 2 - 0.14:
				var ink: Color = [Color("e8703a"), Color("4a90c0"), Color("f0d060"), Color("d85a8a"), Color("6ab07a"), PALE][i % 6]
				if i % 3 == 1: m.cyl(v(x, 1.47, 0.16), 0.07, 0.075, 0.2, ink, 0, 0, 10).cyl(v(x, 1.67, 0.16), 0.03, 0.03, 0.07, PALE)
				elif i % 3 == 2:
					for k in 3: m.soft(v(x + 0.04, 1.51 + k * 0.08, 0.16), v(0.28, 0.08, 0.24), 0.03, ink.lightened(0.2 + k * 0.08), 15)
					x += 0.08
				else: m.box(v(x, 1.6, 0.16), v(0.18, 0.27, 0.12), ink).box(v(x, 1.6, 0.225), v(0.11, 0.1, 0.01), PALE)
				x += 0.25
				i += 1
		"in_pipe":
			m.bar(v(-w / 2, 2.05, 0.12), v(w / 2, 2.05, 0.12), 0.05, Color("c8784a")).bar(v(-w / 2, 1.88, 0.1), v(w / 2, 1.88, 0.1), 0.035, Color("8fb0b0"))
			for i in int(w / 1.3) + 1: m.cyl(v(-w / 2 + 0.3 + i * 1.3, 2.0, 0.12), 0.075, 0.075, 0.1, Color("a85f38")).bar(v(-w / 2 + 0.3 + i * 1.3, 2.05, 0.12), v(-w / 2 + 0.3 + i * 1.3, 1.1, 0.12), 0.03, Color("c8784a"))
		"in_eyes": # the chart you read from the other side of a room
			m.box(v(0, 1.6, 0.02), v(0.62, 0.92, 0.03), Color("3a4a58")).box(v(0, 1.6, 0.03), v(0.56, 0.86, 0.03), PALE)
			for i in 5:
				var big := 0.17 - i * 0.03
				for k in i + 1: m.at(v((k - i / 2.0) * big * 1.5, 1.9 - i * 0.155, 0.05), v(0, 0, (k * 2 + i) % 4 * 90)).box(v(-big * 0.35, 0, 0), v(big * 0.24, big, 0.01), BLACK).box(v(0, big * 0.4, 0), v(big * 0.8, big * 0.2, 0.01), BLACK).box(v(0, 0, 0), v(big * 0.8, big * 0.2, 0.01), BLACK).box(v(0, -big * 0.4, 0), v(big * 0.8, big * 0.2, 0.01), BLACK).at()
		"in_basin":
			m.size = v(0.6, 0.9, 0.5)
			m.soft(v(0, 0.8, 0.24), v(0.56, 0.2, 0.46), 0.07, PALE).box(v(0, 0.9, 0.26), v(0.4, 0.02, 0.28), Color("b8ccd4")).cyl(v(0, 0, 0.2), 0.12, 0.09, 0.72, PALE)
			m.bar(v(0, 0.9, 0.07), v(0, 1.08, 0.07), 0.02, TIN.darkened(0.2)).bar(v(0, 1.08, 0.07), v(0, 1.05, 0.22), 0.02, TIN.darkened(0.2))
			m.box(v(0, 1.62, 0.02), v(0.5, 0.62, 0.03), TIN.darkened(0.1)).box(v(0, 1.62, 0.03), v(0.44, 0.56, 0.03), Color("cfe4ee"), 0, 0.12)
		"in_shirts": # on a rail, for sale
			m.bar(v(-w / 2, 1.72, 0.22), v(w / 2, 1.72, 0.22), 0.02, TIN.darkened(0.2))
			for x: float in [-w / 2, w / 2]: m.bar(v(x, 1.72, 0), v(x, 1.72, 0.22), 0.02, TIN.darkened(0.2))
			var many := int(w / 0.46)
			for i in many:
				var ink: Color = [Color("d8584e"), Color("f0c860"), Color("5fb0a8"), Color("8a6ab0"), PALE][(i + n) % 5]
				var x := (i - (many - 1) / 2.0) * 0.46
				m.soft(v(x, 1.36, 0.22), v(0.3, 0.52, 0.09), 0.03, ink, 15)
				for side: float in [-1.0, 1.0]: m.at(v(x + side * 0.18, 1.5, 0.22), v(0, 0, side * 40)).soft(v(0, 0, 0), v(0.13, 0.24, 0.08), 0.03, ink.darkened(0.06), 15).at()
				m.cyl(v(x, 1.6, 0.22), 0.025, 0.05, 0.1, BROWN)
				m.at(v(x, 1.4, 0.27), v(90, 0, 0)).cyl(v(0, 0, 0), 0.07, 0.07, 0.01, ink.darkened(0.35) if i % 2 else PALE.darkened(0.03 if ink != PALE else 0.5)).at()
		"in_flags": # little pennants on a string
			var many := int(w / 0.3)
			for i in many:
				var x := -w / 2 + i * 0.3
				var y := 2.22 - sin(float(i % 8) / 8.0 * PI) * 0.14
				var y2 := 2.22 - sin(float(i % 8 + 1) / 8.0 * PI) * 0.14
				m.bar(v(x, y, 0.06), v(x + 0.3, y2, 0.06), 0.008, BROWN, 0, 0, 3)
				var ink: Color = [Color("d8584e"), Color("f0c860"), Color("5fb0a8"), PALE, Color("e88ab0")][i % 5]
				m.quad(v(x + 0.15, (y + y2) / 2 - 0.26, 0.06), v(x + 0.28, y2, 0.06), v(x + 0.02, y, 0.06), v(x + 0.02, y, 0.06), ink, 15)
		"in_fairy": # small lights, on a string
			for i in int(w / 0.25):
				var x := -w / 2 + i * 0.25
				var y := 2.1 - sin(float(i % 6) / 6.0 * PI) * 0.12
				m.bar(v(x, y, 0.04), v(x + 0.25, 2.1 - sin(float(i % 6 + 1) / 6.0 * PI) * 0.12, 0.04), 0.008, BROWN, 0, 0, 3)
				m.ball(v(x, y - 0.04, 0.05), v(0.035, 0.045, 0.035), [Color("ffd890"), Color("ff9ab0"), Color("a0e8d8")][i % 3], 0, 1.6, 4, 6)
		# ---------------------------------------------------------------- on the floor
		"in_rug":
			m.box(v(0, 0.012, 0), v(w, 0.02, d), c, 4).box(v(0, 0.018, 0), v(w - 0.22, 0.02, d - 0.22), c2, 4).box(v(0, 0.024, 0), v(w - 0.34, 0.02, d - 0.34), c.darkened(0.1), 4)
			var across := maxi(1, int(w / 1.1))
			var down := maxi(1, int(d / 0.62))
			for i in across:
				for k in down:
					m.at(v((i - (across - 1) / 2.0) * (w - 0.6) / across, 0.035, (k - (down - 1) / 2.0) * (d - 0.5) / down), v(0, 45, 0)).box(v(0, 0, 0), v(0.3, 0.02, 0.3), c2, 4).box(v(0, 0.004, 0), v(0.15, 0.02, 0.15), c.lightened(0.15), 4).at()
			for i in int(w / 0.12):
				for side: float in [-1.0, 1.0]: m.box(v(-w / 2 + 0.06 + i * 0.12, 0.012, side * (d / 2 + 0.04)), v(0.03, 0.012, 0.09), c2)
		"in_coffee":
			m.size = v(0.7, 0.45, 1.15)
			m.soft(v(0, 0.4, 0), v(0.7, 0.07, 1.15), 0.03, Color("7a4a2c"), 1)
			for x: float in [-0.27, 0.27]:
				for z: float in [-0.46, 0.46]: m.bar(v(x, 0, z), v(x * 0.8, 0.38, z * 0.85), 0.03, BROWN)
			for k in 3: m.at(v(-0.08 + k * 0.08, 0.45 + k * 0.014, -0.25 + k * 0.12), v(0, k * 25 - 20, 0)).box(v(0, 0, 0), v(0.26, 0.015, 0.34), [Color("d8584e"), Color("f0e4c8"), Color("4a90a0")][k]).at()
			m.cyl(v(0.08, 0.43, 0.38), 0.05, 0.06, 0.1, PALE)
		"in_coats":
			m.size = v(0.4, 1.8, 0.4)
			m.cyl(v(0, 0, 0), 0.22, 0.05, 0.1, BROWN).bar(v(0, 0, 0), v(0, 1.8, 0), 0.035, BROWN)
			for i in 6: m.bar(v(0, 1.6, 0), v(cos(i * PI / 3 + 0.6) * 0.24, 1.78, sin(i * PI / 3 + 0.6) * 0.24), 0.022, BROWN)
			m.soft(v(0.1, 1.08, 0.12), v(0.3, 0.85, 0.16), 0.07, Color("8a3a40"), 15).soft(v(-0.15, 1.15, 0.05), v(0.16, 0.7, 0.3), 0.07, Color("4a6a8a"), 15)
		"in_cases":
			m.size = v(0.4, 0.9, 1.1)
			for q: Array in [[-0.27, 0.56, 0.5, 0.0, "8a4a3a"], [0.27, 0.46, 0.42, 0.0, "3a6a70"], [-0.24, 0.48, 0.3, 0.5, "d8a850"]]:
				m.soft(v(0, q[3] + q[2] / 2, q[0]), v(0.32, q[2], q[1]), 0.05, Color(q[4]), 15)
				for z: float in [-0.3, 0.3]: m.box(v(0, q[3] + q[2] / 2, q[0] + z * q[1]), v(0.335, q[2] + 0.01, 0.04), Color(q[4]).darkened(0.3))
				m.bar(v(0, q[3] + q[2] + 0.05, q[0] - 0.08), v(0, q[3] + q[2] + 0.05, q[0] + 0.08), 0.02, BLACK)
			m.box(v(-0.17, 0.3, -0.24), v(0.01, 0.12, 0.16), PALE)
		"in_gum":
			m.size = v(0.4, 1.3, 0.4)
			m.cyl(v(0, 0, 0), 0.17, 0.05, 0.1, c).bar(v(0, 0, 0), v(0, 0.75, 0), 0.045, c).box(v(0, 0.82, 0), v(0.26, 0.2, 0.26), c).box(v(0, 0.8, 0.135), v(0.08, 0.08, 0.02), TIN)
			m.ball(v(0, 1.1, 0), v(0.2, 0.2, 0.2), Color("d8eef2")).cyl(v(0, 1.27, 0), 0.12, 0.08, 0.07, c)
			for k in 26: m.ball(v(cos(k * 2.4) * 0.165, 0.98 + (k % 7) * 0.035, sin(k * 2.4) * 0.165), v(0.045, 0.045, 0.045), [Color("ff6a8a"), Color("ffd05a"), Color("4ac0b0"), Color("9a7ae0")][k % 4], 0, 0, 4, 6)
		"in_seats": # plastic, in a row
			m.size = v(0.55 * w, 0.85, 0.5)
			for i in int(w):
				var x := (i - (w - 1) / 2.0) * 0.55
				m.soft(v(x, 0.44, 0.02), v(0.48, 0.07, 0.44), 0.03, c).at(v(x, 0.7, -0.22), v(-8, 0, 0)).soft(v(0, 0, 0), v(0.46, 0.42, 0.06), 0.03, c).at()
				for z: float in [-0.16, 0.18]: m.bar(v(x, 0, z), v(x, 0.42, z), 0.02, TIN.darkened(0.3))
			m.bar(v(-w * 0.27, 0.3, 0), v(w * 0.27, 0.3, 0), 0.02, TIN.darkened(0.3))
		"in_iron":
			m.size = v(1.3, 0.9, 0.4)
			m.soft(v(0, 0.82, 0), v(1.25, 0.06, 0.36), 0.03, Color("7ab0c0"), 16).bar(v(-0.4, 0, 0.12), v(0.3, 0.8, 0), 0.02, TIN).bar(v(0.4, 0, -0.12), v(-0.3, 0.8, 0), 0.02, TIN)
			m.box(v(0.38, 0.88, 0), v(0.24, 0.05, 0.12), TIN).box(v(0.36, 0.95, 0), v(0.18, 0.05, 0.05), Color("d8584e")).soft(v(-0.2, 0.88, 0), v(0.4, 0.06, 0.3), 0.03, PALE, 15)
		"in_hampers":
			m.size = v(0.5, 0.8, 0.5)
			for k in 3: m.cyl(v(k * 0.02, k * 0.2, 0), 0.22, 0.27, 0.24, [Color("e0c89a"), Color("6ab0a8"), Color("e08a7a")][k], 14)
			m.soft(v(0.03, 0.68, 0), v(0.34, 0.14, 0.3), 0.07, Color("d8c0e0"), 15)
		"in_curtain": # round a bed, half open
			m.bar(v(-0.9, 2.1, 0), v(0.9, 2.1, 0), 0.02, TIN.darkened(0.15)).bar(v(0.9, 0, 0), v(0.9, 2.1, 0), 0.02, TIN.darkened(0.15))
			for i in 9: m.cyl(v(-0.84 + i * 0.1, 0.25, 0.03 * (1 if i % 2 else -1)), 0.06, 0.06, 1.82, c.darkened(0.08 if i % 2 else 0.0), 15, 0, 7)
		"in_scale":
			m.size = v(0.45, 1.4, 0.5)
			m.soft(v(0, 0.06, 0.05), v(0.4, 0.1, 0.44), 0.03, c).bar(v(0, 0.1, -0.16), v(0, 1.3, -0.16), 0.03, c).box(v(0, 1.32, -0.14), v(0.44, 0.07, 0.06), TIN).box(v(0.08, 1.32, -0.1), v(0.06, 0.12, 0.05), BLACK)
		"in_barrel": # with rolled up posters in
			m.size = v(0.55, 0.8, 0.55)
			m.cyl(v(0, 0, 0), 0.22, 0.27, 0.3, Color("8a5a38"), 1).cyl(v(0, 0.3, 0), 0.27, 0.22, 0.3, Color("8a5a38"), 1)
			for y: float in [0.1, 0.46]: m.cyl(v(0, y, 0), 0.265, 0.27, 0.04, Color("5a5660"))
			for i in 6: m.bar(v(cos(i) * 0.1, 0.5, sin(i) * 0.1), v(cos(i) * 0.2, 0.92 + (i % 3) * 0.08, sin(i) * 0.2), 0.04, [PALE, Color("9ad0d8"), Color("f0b0a0")][i % 3], 0, 0, 8)
		"in_toys": # a heap of small soft hills, with faces
			m.size = v(0.9, 0.7, 0.6)
			m.box(v(0, 0.15, 0), v(0.95, 0.3, 0.6), Color("8a5a38"), 1)
			for i in 7:
				var at := v(-0.32 + (i % 4) * 0.215, 0.38, -0.12 + (i % 2) * 0.22) if i < 4 else v(-0.2 + (i - 4) * 0.21, 0.56, 0.0)
				m.ball(at, v(0.12, 0.13, 0.12), [Color("c8a0d8"), Color("8ac8b0"), Color("f0b070"), Color("e88a9a")][i % 4], 15)
				for x: float in [-0.035, 0.035]: m.ball(at + v(x, 0.03, 0.11), v(0.014, 0.018, 0.012), BLACK, 0, 0, 3, 5)
		"in_night": # by a bed: a small table, a lamp, and whatever's being read
			m.size = v(0.42, 0.6, 0.42)
			m.box(v(0, 0.28, 0), v(0.42, 0.52, 0.4), Color("7a4a2c"), 1).box(v(0, 0.56, 0), v(0.46, 0.04, 0.44), Color("8a5a38"), 1).box(v(0, 0.36, 0.205), v(0.32, 0.16, 0.02), Color("8a5a38"), 1).ball(v(0, 0.36, 0.225), v(0.02, 0.02, 0.02), Color("d8b050"))
			m.cyl(v(-0.06, 0.58, -0.04), 0.07, 0.03, 0.16, Color("4a90a0")).cyl(v(-0.06, 0.74, -0.04), 0.14, 0.09, 0.16, Color("ffe0a8"), 0, 1.0)
			m.at(v(0.1, 0.6, 0.1), v(0, 20, 0)).box(v(0, 0, 0), v(0.16, 0.04, 0.22), Color("d8584e")).at()
			m.light(v(0, 0.95, 0.15), Color("ffd090"), 0.7, 2.4)
		# ---------------------------------------------------------------- on a counter
		"in_cake": # under glass, or it was
			m.cyl(v(0, 0, 0), 0.12, 0.04, 0.05, PALE).cyl(v(0, 0.04, 0), 0.03, 0.03, 0.09, PALE).cyl(v(0, 0.13, 0), 0.24, 0.24, 0.025, PALE, 0, 0, 16)
			if n == 0:
				m.cyl(v(0, 0.155, 0), 0.19, 0.19, 0.1, Color("a85a3a"), 0, 0, 16).cyl(v(0, 0.255, 0), 0.2, 0.19, 0.05, Color("f8d8dc"), 0, 0, 16)
				for i in 6: m.ball(v(cos(i * TAU / 6) * 0.13, 0.325, sin(i * TAU / 6) * 0.13), v(0.028, 0.028, 0.028), Color("d83040"), 0, 0, 4, 6)
			else:
				m.cyl(v(0, 0.155, 0), 0.15, 0.2, 0.06, Color("d8a050"), 0, 0, 16).cyl(v(0, 0.215, 0), 0.18, 0.15, 0.025, Color("a83a4a") if n == 1 else Color("e8b858"), 0, 0, 16)
				for i in 3:
					m.at(v(0, 0.245, 0), v(0, i * 60, 0)).box(v(0, 0, 0), v(0.36, 0.015, 0.03), Color("e8b868")).at()
		"in_sauce":
			m.box(v(-0.14, 0.09, 0), v(0.13, 0.18, 0.1), TIN).box(v(-0.14, 0.12, 0), v(0.1, 0.18, 0.03), PALE)
			m.cyl(v(0.0, 0, 0), 0.037, 0.03, 0.15, Color("d8302a")).cyl(v(0, 0.15, 0), 0.02, 0.008, 0.05, Color("d8302a")).cyl(v(0.1, 0, 0.01), 0.037, 0.03, 0.15, Color("f0c030")).cyl(v(0.1, 0.15, 0.01), 0.02, 0.008, 0.05, Color("f0c030"))
		"in_plate":
			m.cyl(v(0, 0, 0), 0.13, 0.16, 0.02, PALE, 0, 0, 14).cyl(v(0.25, 0, -0.06), 0.045, 0.055, 0.09, PALE)
			if n % 2: m.cyl(v(0, 0.02, 0), 0.1, 0.1, 0.03, Color("e0a850"), 0, 0, 12).cyl(v(0, 0.05, 0), 0.095, 0.095, 0.03, Color("d89a40"), 0, 0, 12).box(v(0.01, 0.085, 0), v(0.05, 0.015, 0.05), Color("fff0a0"))
			else: m.ball(v(-0.04, 0.03, 0), v(0.05, 0.03, 0.05), Color("f0b030")).bar(v(0.0, 0.035, 0.05), v(0.08, 0.035, -0.04), 0.012, Color("a84a34"))
		"in_menu":
			for z: float in [-0.2, 0.22]: m.at(v(z * 0.5 + 0.1, 0.775, z), v(0, z * 90, 0)).box(v(0, 0, 0), v(0.2, 0.015, 0.28), c).box(v(0, 0.006, 0), v(0.14, 0.01, 0.05), PALE).at()
		"in_till":
			m.box(v(0, 0.1, 0), v(0.34, 0.2, 0.36), Color("a8463c")).at(v(0, 0.28, -0.04), v(-25, 0, 0)).box(v(0, 0, 0), v(0.3, 0.2, 0.08), Color("8a3830")).box(v(0, 0.02, 0.045), v(0.2, 0.07, 0.01), Color("a8f0c0"), 0, 0.8).at()
			for i in 6: m.box(v(-0.08 + (i % 3) * 0.08, 0.215, 0.06 + (i / 3) * 0.07), v(0.05, 0.02, 0.045), PALE)
		_: return false
	return true


## Something in a frame: 0 the mesas, 1 three doors, 2 a cactus, 3 something typed, 4 a moon, 5 a pillow.
static func _picture(m: Kit.Mesher, w: float, h: float, c: Color, n: int) -> void:
	m.box(v(0, 1.62, 0.02), v(w, h, 0.04), BROWN).box(v(0, 1.62, 0.03), v(w - 0.09, h - 0.09, 0.04), c)
	var z := 0.055
	match n:
		0:
			m.box(v(0, 1.62 - h * 0.3, z), v(w - 0.09, h * 0.24, 0.01), Color("d89a5a"))
			for q: Array in [[-0.2, 0.26, 0.34], [0.14, 0.3, 0.24]]: m.box(v(w * q[0], 1.62 - h * 0.18 + h * q[2] / 2, z), v(w * q[1], h * q[2], 0.01), Color("c8643a"))
			m.ball(v(w * 0.28, 1.62 + h * 0.24, z), v(0.05, 0.05, 0.01), Color("fff0b0"), 0, 0, 4, 10)
		1: for k in 3: m.box(v((k - 1) * w * 0.26, 1.6, z), v(w * 0.17, h * 0.56, 0.01), [Color("d8b050"), Color("4a8a88"), Color("c85a4a")][k])
		2:
			m.box(v(0, 1.62, z), v(w * 0.13, h * 0.6, 0.01), Color("5a8a5a"))
			for x: float in [-1.0, 1.0]: m.box(v(x * w * 0.15, 1.62 - h * 0.02 * x, z), v(w * 0.22, h * 0.09, 0.01), Color("5a8a5a")).box(v(x * w * 0.23, 1.62 + h * (0.1 - 0.02 * x), z), v(w * 0.09, h * 0.25, 0.01), Color("5a8a5a"))
		3: for k in 5: m.box(v(-w * 0.04 * (k % 2), 1.62 + h * (0.28 - k * 0.13), z), v(w * (0.62 - 0.08 * (k % 2)), 0.022, 0.01), Color("6a5a54"))
		4:
			m.ball(v(0, 1.62 + h * 0.04, z), v(w * 0.22, w * 0.22, 0.01), Color("fff0c0"), 0, 0.3, 4, 14).ball(v(w * 0.1, 1.62 + h * 0.1, z + 0.006), v(w * 0.18, w * 0.18, 0.008), c, 0, 0, 4, 14)
			for k in 4: m.box(v(w * [-0.3, 0.32, -0.26, 0.28][k], 1.62 + h * [0.28, 0.32, -0.28, -0.22][k], z), v(0.025, 0.025, 0.01), PALE)
		5: m.soft(v(0, 1.6, z), v(w * 0.6, h * 0.4, 0.02), 0.01, PALE).box(v(0, 1.62 - h * 0.32, z), v(w * 0.5, 0.025, 0.01), Color("6a5a54"))


## Puts it all out. The far walls are at the least x and the least z of each room. Solid things keep out of the way of everybody's
## usual places, which are in SPOTS, cats.gd, stories.gd and staff.gd.
static func lay(t: Town) -> void:
	_lobby(t)
	_yours(t)
	_diner(t)
	_laundry(t)
	_clinic(t)
	_shop(t)


## Along a wall that faces the front (turn 0) or the right (turn 90), from one end to the other.
static func _along(t: Town, kind: String, from: float, to: float, at: float, turn: float, o: Dictionary) -> void:
	var mid := (from + to) / 2
	_hang(t, kind, mid if turn == 0.0 else at + 0.08, at + 0.08 if turn == 0.0 else mid, turn, o.merged({"w": to - from}))


## On a wall: it goes when that wall's cut away to see past it.
static func _hang(t: Town, kind: String, x: float, z: float, turn := 0.0, o := {}) -> void: t.add(kind, x, z, turn, o).set_meta("wall", true)


static func _lobby(t: Town) -> void:
	var wood := {"c": "6a3f28", "c2": "a06a3e"}
	for q: Array in [[50.1, 51.95], [53.05, 57.95], [59.05, 61.95]]: _along(t, "in_panel", q[0], q[1], 10, 0, wood)
	_along(t, "in_panel", 10.1, 17.9, 50, 90, wood)
	t.add("in_rug", 55.0, 15.7, 0, {"w": 1.5, "d": 4.2, "c": "2f6a68", "c2": "e8c070"})
	t.p.put("in_coffee", 52.55, 14.6, 0, {}, {"solid": true})
	t.p.put("in_coats", 51.8, 10.4, 0, {}, {"solid": true})
	t.p.put("in_cases", 61.65, 14.4, 0, {}, {"solid": true})
	_hang(t, "in_frame", 50.09, 14.05, 90, {"w": 0.8, "h": 0.56, "c": "9ac4d0", "n": 0})
	_hang(t, "in_frame", 50.09, 14.95, 90, {"w": 0.5, "h": 0.6, "c": "f0e0c0", "n": 2})
	for q: Array in [[53.5, 10.09, 0], [59.6, 10.09, 0], [50.09, 15.9, 90]]: _hang(t, "in_sconce", q[0], q[1], q[2], {"c": "ffd8a0", "l": 1})


static func _yours(t: Town) -> void:
	_along(t, "in_fairy", 50.2, 55.8, 4, 0, {})
	_hang(t, "in_frame", 51.5, 4.09, 0, {"w": 0.7, "h": 0.5, "c": "35407a", "n": 4})
	_hang(t, "in_frame", 50.09, 6.2, 90, {"w": 0.5, "h": 0.6, "c": "f0d8a0", "n": 1})
	t.p.put("in_night", 52.5, 4.45, 0, {}, {"solid": true})


static func _diner(t: Town) -> void:
	_along(t, "in_rail", 57.1, 71.9, 25, 0, {"c": "2f8a80"})
	_along(t, "in_rail", 25.1, 35.9, 57, 90, {"c": "2f8a80"})
	_hang(t, "in_hood", 60.4, 25.09)
	_hang(t, "in_clock", 63.6, 25.09, 0, {"c": "ff5a7a"})
	_hang(t, "in_mugs", 58.3, 25.09, 0, {"w": 1.8})
	for q: Array in [[27.4, 0.85, 0.6, "9ac4d0", 0], [32.2, 0.55, 0.65, "f4ead0", 2], [33.3, 0.75, 0.52, "e8c8a0", 1], [34.4, 0.5, 0.6, "35407a", 4]]: _hang(t, "in_frame", 57.09, q[0], 90, {"w": q[1], "h": q[2], "c": q[3], "n": q[4]})
	var up := {"y": 1.05}
	for q: Array in [[60.7, 0], [65.6, 1], [68.0, 2]]: t.add("in_cake", q[0], 28.36, 0, {"n": q[1]}, up)
	for x: float in [60.2, 62.4, 64.0, 67.3]: t.add("in_sauce", x, 28.3, 0, {}, up)
	for q: Array in [[61.5, 1], [66.4, 0]]: t.add("in_plate", q[0], 28.55, 0, {"n": q[1]}, up)
	for i in 3: t.add("in_menu", 59.4 + i * 3.4, 33.4, 0, {"c": "d8584e"})
	t.add("in_rug", 64.5, 35.3, 0, {"w": 1.6, "d": 0.8, "c": "8a3038", "c2": "e8c070"})
	t.p.put("in_gum", 61.7, 35.5, 0, {"c": "c83a3a"}, {"id": "gum", "name": "The gumball machine", "look": "TEN CENTS. You turn the handle. Out comes a very small slip of paper. NOT TODAY, it says. It's still warm."})
	t.p.things["gum"].reach = 0.9 # or it can be had through the wall, from the sidewalk
	for x: float in [57.5, 71.5]: t.p.put("plant", x, 35.4, 0, {}, {"solid": true})


static func _laundry(t: Town) -> void:
	_along(t, "in_stripe", 65.1, 73.9, 8, 0, {"c": "f0d880", "c2": "f4f0e0"})
	_along(t, "in_stripe", 8.1, 16.9, 65, 90, {"c": "f0d880", "c2": "f4f0e0"})
	_along(t, "in_pipe", 65.3, 71.9, 8, 0, {})
	_hang(t, "in_soap", 65.09, 11.0, 90, {"w": 1.7})
	_hang(t, "in_soap", 65.09, 13.2, 90, {"w": 1.3, "n": 3})
	_hang(t, "in_frame", 65.09, 15.2, 90, {"w": 0.5, "h": 0.62, "c": "f4ead0", "n": 3})
	t.p.put("in_iron", 65.45, 12.1, 90, {}, {"id": "iron", "name": "The ironing board", "look": "There's a scorch on it, the shape of an iron. Doris says that's so you know where to put it back."})
	t.p.put("in_hampers", 65.45, 10.4, 0, {}, {"solid": true})
	t.p.put("in_seats", 73.6, 12.6, 270, {"w": 3.0, "c": "e08a4a"}, {"solid": true})
	t.p.put("plant", 65.5, 16.4, 0, {}, {"solid": true})
	t.add("in_rug", 68.5, 16.4, 0, {"w": 1.5, "d": 0.8, "c": "3a7a78", "c2": "f0d880"})


static func _clinic(t: Town) -> void:
	_along(t, "in_stripe", 77.1, 86.9, 9, 0, {"c": "5a9ab0", "c2": "f0f8f8"})
	_along(t, "in_stripe", 9.1, 16.9, 77, 90, {"c": "5a9ab0", "c2": "f0f8f8"})
	_hang(t, "in_eyes", 77.09, 12.6, 90)
	_hang(t, "in_frame", 77.09, 11.4, 90, {"w": 0.6, "h": 0.5, "c": "a8d0c8", "n": 5})
	_hang(t, "in_frame", 84.7, 9.09, 0, {"w": 0.6, "h": 0.6, "c": "35407a", "n": 4})
	_hang(t, "in_frame", 85.6, 9.09, 0, {"w": 0.45, "h": 0.58, "c": "f4f0e4", "n": 3})
	t.add("in_curtain", 79.75, 10.3, 90, {"c": "9ad0c8"})
	t.p.put("in_basin", 77.09, 13.7, 90, {}, {"solid": true})
	t.p.put("in_seats", 77.45, 15.4, 90, {"w": 2.0, "c": "5a9ab0"}, {"solid": true})
	t.p.put("in_scale", 77.5, 12.4, 90, {"c": "e8eef0"}, {"id": "scale", "name": "The scale", "look": "You get on. The needle thinks about it. AWAKE, it says. It's that sort of a scale."})
	t.p.put("plant", 86.4, 16.3, 0, {}, {"solid": true})
	t.add("in_rug", 80.5, 16.3, 0, {"w": 1.5, "d": 0.8, "c": "4a7a90", "c2": "d8ecec"})


static func _shop(t: Town) -> void:
	_along(t, "in_panel", 75.1, 85.9, 26, 0, {"c": "a86a40", "c2": "f0d8a0"})
	_along(t, "in_panel", 26.1, 35.9, 75, 90, {"c": "a86a40", "c2": "f0d8a0"})
	_along(t, "in_flags", 75.2, 85.8, 26, 0, {})
	_hang(t, "in_shirts", 75.09, 29.2, 90, {"w": 2.4})
	for q: Array in [[31.2, 0.8, 0.56, "9ac4d0", 0], [32.2, 0.5, 0.62, "f0e0c0", 2]]: _hang(t, "in_frame", 75.09, q[0], 90, {"w": q[1], "h": q[2], "c": q[3], "n": q[4]})
	t.p.put("in_barrel", 75.6, 31.4, 0, {}, {"id": "posters", "name": "A barrel of posters", "look": "They're all of the mesas. On the back of each one there's a second one, of the backs of the mesas."})
	t.p.put("in_toys", 75.6, 29.2, 90, {}, {"id": "toys", "name": "A heap of small soft hills", "look": "You pick one up, and it's got a face. You put it back facing the others. It seemed only fair."})
	t.add("in_till", 83.6, 30.1, 90, {}, {"y": 0.95})
	t.add("in_rug", 80.5, 34.6, 0, {"w": 2.2, "d": 1.6, "c": "2f7a70", "c2": "f0c870"})
	t.p.put("plant", 85.4, 35.3, 0, {}, {"solid": true})
