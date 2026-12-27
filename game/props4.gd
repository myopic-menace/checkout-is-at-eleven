class_name Props4
## Props for Route 9 and for what's under it: beds, golf, a very small waterfall, and a lot of beige.

const STEEL := Props.STEEL
const BLACK := Props.BLACK
const WHITE := Props.WHITE
const RED := Props.RED
const WOOD := Props.WOOD
const LILAC := Props.LILAC
const SHELL := Props.SHELL
const TEAL := Props.TEAL
const GOO := Props.GOO
const GOLD := Color("e8b83a")
const LOG := Color("5a4230")


static func flame(m: Kit.Mesher, at: Vector3, s := 1.0) -> void:
	for i in 5:
		var a := i * 1.3
		m.cyl(at + v(cos(a) * 0.11, 0, sin(a) * 0.11) * s, 0.12 * s, 0.0, (0.5 + 0.14 * (i % 3)) * s, Color("ff8a2a") if i % 2 else Color("ffb83a"), 0, 2.6, 7)
	m.cyl(at, 0.12 * s, 0.0, 0.5 * s, Color("fff0a0"), 0, 3.4, 7)
const DARK := Props.DARK
const PINE := Props.PINE
const GLOWY := Color("8affc8")
const PINK := Color("d88ab0")
const BEIGE := Color("b8a684")


static func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> void:
	var col: Color = Color(o.get("c", "ffffff"))
	var has: bool = o.has("c")
	var tag: String = o.get("t", "")
	match kind:
		"showbed": # a bed nobody has bought
			m.size = v(1.5, 0.75, 2.2)
			var w := col if has else Color("d8d2c4")
			for x: float in [-0.65, 0.65]:
				for z: float in [-1.0, 1.0]:
					m.box(v(x, 0.1, z), v(0.08, 0.2, 0.08), Color("4b3426"))
			m.soft(v(0, 0.3, 0), v(1.46, 0.24, 2.16), 0.05, w.darkened(0.25), 15)
			m.soft(v(0, 0.54, 0), v(1.5, 0.28, 2.2), 0.09, w, 16 if o.get("p", "") == "check" else 15)
			for x: float in [-0.36, 0.36]:
				m.soft(v(x, 0.72, -0.78), v(0.6, 0.16, 0.4), 0.07, WHITE, 15)
			m.box(v(0, 0.55, -1.12), v(1.54, 0.95, 0.07), Color(o.get("head", "6a4a34")), 1)
			if o.has("wrap"): # still in its plastic
				m.soft(v(0, 0.56, 0), v(1.54, 0.33, 2.24), 0.09, Color("dfe8ea"), 0, 0.14)
				m.box(v(-0.2, 0.735, 0.35), v(0.13, 0.01, 0.3), Color("6a5a48")).box(v(0.14, 0.735, 0.1), v(0.13, 0.01, 0.3), Color("6a5a48"))
			m.at(v(0.45, 0.69, 0.72), v(-90, 0, -14)).box(v(0, 0, 0), v(0.5, 0.36, 0.02), Color("f0d84a")).at()
			m.at(v(0.45, 0.705, 0.72), v(-90, 0, -14)).say(v(0, 0, 0), v(0, 0, 0), o.get("price", "$99"), 0.15, RED).at()
		"mattstack":
			var n: int = o.get("n", 6)
			m.size = v(1.5, 0.27 * n, 2.1)
			for i in n:
				var c: Color = [Color("d8d2c4"), Color("b8c4cc"), Color("d4b8b4"), Color("c8ccb4")][(i * 3 + n) % 4]
				m.at(v(sin(i * 2.3) * 0.05, 0.13 + i * 0.265, cos(i * 1.7) * 0.05), v(0, sin(i * 4.1) * 3.0, 0)).soft(v(0, 0, 0), v(1.46, 0.25, 2.06), 0.08, c, 15).box(v(0, 0, 0), v(1.475, 0.03, 2.075), c.darkened(0.25))
			m.at()
		"crown":
			m.size = v(0, 0, 0)
			var g := Color("e8b83a")
			m.cyl(v(0, 0, 0), 0.62, 0.7, 0.4, g, 0, 0.2, 10)
			for i in 5:
				var a := i * TAU / 5 + 0.3
				m.bar(v(cos(a) * 0.62, 0.36, sin(a) * 0.62), v(cos(a) * 0.76, 1.0, sin(a) * 0.76), 0.16, g, 0, 0.2, 5, 0.02)
				m.ball(v(cos(a) * 0.77, 1.03, sin(a) * 0.77), v(0.09, 0.09, 0.09), RED, 0, 0.5)
		"tube_man": # the wobbly one outside every shop that is closing
			m.size = v(0.6, 3.6, 0.6)
			m.box(v(0, 0.2, 0), v(0.6, 0.4, 0.6), BLACK)
			var w := col if has else Color("d8502a")
			var last := v(0, 0.4, 0)
			for i in 6:
				var to := v(sin(i * 1.1 + 0.4) * 0.24, 0.85 + i * 0.46, cos(i * 0.9) * 0.12)
				m.bar(last, to, 0.2, w, 15, 0.08, 8)
				last = to
			m.ball(last + v(0, 0.12, 0), v(0.23, 0.26, 0.21), w, 15, 0.08)
			for x: float in [-1.0, 1.0]:
				m.bar(v(0.05, 2.4, 0.1), v(x * 0.7, 2.9 + x * 0.2, 0.1), 0.1, w, 15, 0.08, 6)
				m.ball(last + v(x * 0.08, 0.18, 0.18), v(0.05, 0.06, 0.03), WHITE)
			m.box(last + v(0, 0.05, 0.2), v(0.16, 0.05, 0.02), BLACK)
		"waterfall": # four feet of raw power
			m.size = v(3.6, 1.3, 1.2)
			for i in 9:
				var x := -1.7 + i * 0.42
				m.ball(v(x, 0.45, -0.25 + sin(i * 2.0) * 0.12), v(0.42, 0.75 + sin(i * 1.7) * 0.12, 0.42), Color("6a665e").darkened(0.05 * (i % 3)), 13, 0, 5, 8)
			m.box(v(0, 1.18, -0.3), v(1.5, 0.1, 0.9), Color("4f86a8"), 19, 0.1)
			m.at(v(0, 0.62, 0.22), v(-7, 0, 0)).box(v(0, 0, 0), v(1.4, 1.2, 0.06), Color("8ec4dc"), 19, 0.16).at()
			for i in 7:
				m.ball(v(-0.6 + i * 0.2, 0.08, 0.42 + sin(i * 3.0) * 0.08), v(0.18, 0.12, 0.16), Color("e4f0f4"), 0, 0.15, 4, 7)
		"rock":
			m.size = v(0.9, 0.6, 0.8)
			var n: int = o.get("n", 0)
			for i in 3:
				m.ball(v(sin(i * 2.1 + n) * 0.22, 0.18, cos(i * 1.7 + n) * 0.18), v(0.34, 0.3 + 0.08 * ((i + n) % 3), 0.3), Color("726e64").darkened(0.06 * i), 13, 0, 5, 8)
		"binoculars": # twenty five cents
			m.size = v(0.5, 1.5, 0.5)
			m.cyl(v(0, 0, 0), 0.22, 0.16, 0.1, STEEL)
			m.cyl(v(0, 0.1, 0), 0.07, 0.07, 1.0, STEEL)
			m.soft(v(0, 1.3, 0), v(0.44, 0.34, 0.3), 0.12, Color("4a6a7a"))
			for x: float in [-0.11, 0.11]:
				m.at(v(x, 1.34, -0.1), v(-90, 0, 0)).cyl(v(0, 0, 0), 0.075, 0.09, 0.26, BLACK).at()
				m.ball(v(x, 1.34, 0.15), v(0.06, 0.06, 0.03), WHITE)
			m.say(v(0, 1.18, 0.155), v(0, 0, 0), "10c", 0.12, Color("f0d84a"))
		"bigfork": # the world's second largest
			m.size = v(1.6, 7.0, 0.9)
			m.box(v(0, 0.2, 0), v(1.8, 0.4, 1.2), Color("8c897e"), 13)
			var s := Color("c4ccd0")
			m.bar(v(0, 0.3, 0), v(0, 4.4, 0), 0.16, s, 0, 0.04, 9, 0.12)
			m.soft(v(0, 4.8, 0), v(1.3, 0.9, 0.24), 0.11, s, 0, 0.04)
			for i in 4:
				m.bar(v(-0.53 + i * 0.353, 5.1, 0), v(-0.53 + i * 0.353, 6.9, 0.16), 0.09, s, 0, 0.04, 7, 0.04)
			m.ball(v(0.353 - 0.53, 5.9, 0.12), v(0.34, 0.3, 0.3), Color("d8a848"), 12)
		"screen": # the drive-in
			var w: float = o.get("w", 10.0)
			m.size = v(w, 6.4, 0.6)
			for x: float in [-w * 0.42, 0.0, w * 0.42]:
				m.bar(v(x, 0, -0.5), v(x, 5.8, 0), 0.09, STEEL.darkened(0.3))
				m.bar(v(x, 0, -1.6), v(x, 4.6, -0.05), 0.07, STEEL.darkened(0.35))
			m.box(v(0, 4.0, 0), v(w, 4.6, 0.12), Color("3a3a3c"))
			m.box(v(0, 4.0, 0.07), v(w - 0.4, 4.2, 0.03), Color("dfe4dc"), 0, 0.2 if o.has("on") else 0.0)
			if o.has("on"): # a round fellow, eight feet across, in a bath
				m.box(v(0, 4.0, 0.095), v(w - 0.4, 4.2, 0.02), Color("8fb4bc"), 14, 0.1)
				m.soft(v(0, 2.7, 0.11), v(4.2, 1.4, 0.1), 0.05, Color("e8e6dc"), 0, 0.1)
				m.ball(v(0, 4.2, 0.12), v(0.95, 1.0, 0.05), Color("e8c4a8"), 0, 0.1, 7, 16)
				m.ball(v(0, 5.0, 0.13), v(1.0, 0.5, 0.05), Color("d0d6da"), 0, 0.1, 5, 14)
				for x: float in [-0.35, 0.35]:
					m.ball(v(x, 4.3, 0.16), v(0.12, 0.14, 0.03), Color("2a221e"))
				m.box(v(0, 3.8, 0.16), v(0.5, 0.09, 0.03), Color("7a3a36"))
				for i in 9:
					m.ball(v(-1.7 + i * 0.42, 3.4 + sin(i * 2.0) * 0.1, 0.15), v(0.3, 0.24, 0.05), Color("f4f6f6"), 0, 0.1, 5, 8)
				m.ball(v(1.5, 3.75, 0.17), v(0.26, 0.24, 0.05), Color("f0c83a"), 0, 0.1)
				m.light(v(0, 3.4, 3.0), Color("c8e4ec"), 2.2, 13.0)
		"speaker":
			m.size = v(0.3, 1.2, 0.3)
			m.cyl(v(0, 0, 0), 0.05, 0.05, 1.1, STEEL)
			for x: float in [-0.13, 0.13]:
				m.soft(v(x, 1.1, 0), v(0.2, 0.28, 0.12), 0.03, Color("7a8288"))
				m.box(v(x, 1.1, 0.065), v(0.13, 0.15, 0.01), BLACK)
		"projector":
			m.size = v(0.6, 1.5, 1.0)
			m.bar(v(0, 0, 0), v(0, 0.9, 0), 0.12, STEEL.darkened(0.3))
			m.soft(v(0, 1.1, 0), v(0.4, 0.5, 0.8), 0.06, Color("4a5058"))
			for z: float in [-0.28, 0.28]:
				m.at(v(0.0, 1.55, z), v(0, 0, 90)).cyl(v(0, -0.05, 0), 0.26, 0.26, 0.1, BLACK, 0, 0, 14).cyl(v(0, -0.06, 0), 0.1, 0.1, 0.12, STEEL, 0, 0, 10).at()
			m.at(v(0, 1.15, -0.4), v(-90, 0, 0)).cyl(v(0, 0, 0), 0.09, 0.12, 0.2, Color("fff0c8"), 0, 1.5).at()
		"fairway": # a small golf hole, cup at one end
			var l: float = o.get("l", 5.0)
			m.size = v(0, 0, 0)
			m.box(v(0, 0.02, 0), v(1.5, 0.05, l), Color("3f8a52"), 4)
			for x: float in [-0.78, 0.78]:
				m.box(v(x, 0.09, 0), v(0.1, 0.18, l + 0.16), col if has else RED, 1)
			for z: float in [-l / 2 - 0.03, l / 2 + 0.03]:
				m.box(v(0, 0.09, z), v(1.6, 0.18, 0.1), col if has else RED, 1)
			m.cyl(v(0, 0.04, -l / 2 + 0.6), 0.13, 0.13, 0.012, BLACK)
			m.cyl(v(0, 0.04, -l / 2 + 0.6), 0.015, 0.015, 1.3, WHITE)
			m.box(v(0.17, 1.2, -l / 2 + 0.6), v(0.34, 0.24, 0.015), Color("f0d84a"))
			m.say(v(0.17, 1.2, -l / 2 + 0.62), v(0, 0, 0), tag, 0.2, BLACK)
			m.ball(v(0.2, 0.09, l / 2 - 0.6), v(0.05, 0.05, 0.05), WHITE, 0, 0.2)
		"clown": # hole nine
			m.size = v(1.8, 2.4, 0.7)
			m.ball(v(0, 1.2, 0), v(0.95, 1.1, 0.5), Color("ecdcc8"))
			for x: float in [-1.0, 1.0]:
				m.ball(v(x * 0.92, 1.75, -0.05), v(0.42, 0.42, 0.34), Color("d8702a"), 6)
				m.ball(v(x * 0.34, 1.5, 0.42), v(0.17, 0.23, 0.08), WHITE, 0, 0.1)
				m.ball(v(x * 0.31, 1.46, 0.5), v(0.07, 0.09, 0.04), BLACK)
				m.bar(v(x * 0.34, 1.75, 0.46), v(x * 0.34, 1.24, 0.5), 0.025, Color("4a78c8"))
			m.ball(v(0, 1.14, 0.52), v(0.2, 0.18, 0.18), RED, 0, 0.2)
			m.soft(v(0, 0.48, 0.38), v(1.05, 0.66, 0.24), 0.11, RED)
			m.soft(v(0, 0.36, 0.46), v(0.74, 0.7, 0.16), 0.07, Color("140a0c"))
			for i in 5:
				m.box(v(-0.28 + i * 0.14, 0.69, 0.55), v(0.11, 0.12, 0.03), WHITE)
			m.cyl(v(0, 2.2, 0), 0.4, 0.4, 0.05, Color("2f5a8a")).cyl(v(0, 2.22, 0), 0.26, 0.2, 0.4, Color("2f5a8a"))
		"dinosaur":
			m.size = v(1.4, 2.6, 2.8)
			var w := col if has else Color("5f8a4a")
			m.ball(v(0, 1.2, 0), v(0.55, 0.62, 0.95), w, 12)
			m.bar(v(0, 1.4, 0.7), v(0, 2.45, 1.05), 0.28, w, 12, 0, 8, 0.2)
			m.soft(v(0, 2.6, 1.25), v(0.42, 0.4, 0.75), 0.14, w, 12)
			m.bar(v(0, 1.1, -0.8), v(0.2, 0.35, -1.9), 0.32, w, 12, 0, 8, 0.05)
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 0.3, 1.0, -0.1), v(x * 0.36, 0, 0.05), 0.2, w, 12, 0, 8, 0.17)
				m.bar(v(x * 0.35, 1.5, 0.6), v(x * 0.36, 1.2, 0.95), 0.07, w)
				m.ball(v(x * 0.2, 2.72, 1.32), v(0.05, 0.07, 0.07), WHITE).ball(v(x * 0.24, 2.72, 1.35), v(0.025, 0.04, 0.04), BLACK)
			for i in 6:
				m.box(v(0, 2.44, 1.05 + i * 0.1), v(0.36, 0.05, 0.04), WHITE)
		"clubrack":
			m.size = v(1.0, 1.2, 0.4)
			for x: float in [-0.45, 0.45]:
				m.box(v(x, 0.55, 0), v(0.06, 1.1, 0.3), WOOD, 1)
			m.box(v(0, 0.85, 0), v(0.96, 0.06, 0.1), WOOD, 1)
			for i in 6:
				var x := -0.36 + i * 0.145
				m.bar(v(x, 1.05, 0.1), v(x + 0.03, 0.06, 0.2), 0.013, STEEL).box(v(x + 0.05, 0.05, 0.22), v(0.11, 0.06, 0.04), [RED, Color("4a78c8"), Color("e8b83a")][i % 3])
		"busstop":
			m.size = v(2.6, 2.3, 0.9)
			for x: float in [-1.2, 1.2]:
				m.box(v(x, 1.1, -0.35), v(0.07, 2.2, 0.07), Color("4a5a5a"))
				m.box(v(x, 1.1, 0.3), v(0.07, 2.2, 0.07), Color("4a5a5a"))
			m.box(v(0, 2.25, 0), v(2.7, 0.08, 1.0), Color("4a6a68"))
			m.box(v(0, 1.2, -0.37), v(2.34, 1.5, 0.03), Color("9ab8bc"), 0, 0.05)
			m.box(v(-0.2, 0.45, -0.15), v(1.8, 0.07, 0.35), WOOD, 1)
			m.box(v(1.55, 1.2, 0.3), v(0.05, 2.4, 0.05), STEEL)
			m.box(v(1.55, 2.3, 0.33), v(0.5, 0.5, 0.03), Color("2f5a8a"))
			m.say(v(1.55, 2.3, 0.35), v(0, 0, 0), "BUS", 0.2, WHITE).say(v(1.55, 2.3, 0.26), v(0, 180, 0), "BUS", 0.2, WHITE)
		"bus":
			m.size = v(2.4, 2.9, 8.0)
			var w := col if has else Color("c8b48a")
			m.soft(v(0, 1.6, 0), v(2.4, 2.4, 8.0), 0.18, w)
			m.box(v(0, 1.05, 0), v(2.43, 0.2, 7.8), Color("3f6a68"))
			for x: float in [-1.0, 1.0]:
				for i in 6:
					m.box(v(x * 1.2, 2.0, -3.0 + i * 1.15), v(0.03, 0.75, 0.95), Color("26333c"))
				for z: float in [-2.6, 2.6]:
					m.at(v(x * 1.08, 0.45, z), v(0, 0, 90)).cyl(v(0, -0.15, 0), 0.45, 0.45, 0.3, BLACK, 0, 0, 14).at()
				m.box(v(x * 0.85, 0.85, 4.0), v(0.35, 0.22, 0.05), Color("f0e8c0"), 0, 0.6)
			m.box(v(0, 2.0, 4.0), v(2.0, 0.95, 0.04), Color("26333c"))
			m.box(v(0, 2.66, 4.0), v(1.5, 0.26, 0.05), BLACK)
			m.say(v(0, 2.66, 4.03), v(0, 0, 0), "9: NOWHERE", 0.22, Color("ffb050"))
		"neon": # a sign on a pole, lit at night
			var w: float = o.get("w", 3.0)
			m.size = v(0.4, 4.6, 0.4)
			m.box(v(0, 2.0, 0), v(0.22, 4.0, 0.22), Color("5a5a5e"))
			m.box(v(0, 4.4, 0), v(w, 1.5, 0.24), Color("2a2c38"))
			m.box(v(0, 4.4, 0), v(w + 0.12, 1.62, 0.12), Color(o.get("glow", "ff7ab0")), 0, 0.8)
			m.say(v(0, 4.42, 0.16), v(0, 0, 5), tag.capitalize(), o.get("px", 1.25), Color(o.get("tc", "ffc0d8")), "neon")
			m.bar(v(-0.95, 3.9, 0.17), v(0.95, 4.02, 0.17), 0.035, Color("5affe0"), 30, 1.7)
			if o.has("sub"):
				m.say(v(0, 3.95, 0.14), v(0, 0, 0), o["sub"], 0.22, Color("8affc8"))
			m.light(v(0, 3.0, 1.2), Color(o.get("glow", "ff7ab0")), 1.6, 7.0)
		"icebox":
			m.size = v(1.1, 1.8, 0.8)
			m.box(v(0, 0.9, 0), v(1.1, 1.8, 0.8), Color("c8d4d8"))
			m.box(v(0, 1.55, 0.41), v(1.0, 0.36, 0.02), Color("3a6aa6"))
			m.say(v(0, 1.55, 0.43), v(0, 0, 0), "ICE", 0.28, WHITE)
			m.box(v(0, 0.85, 0.41), v(0.6, 0.5, 0.02), Color("26333c"))
		"pool":
			var w: float = o.get("w", 6.0)
			var dd: float = o.get("d", 4.0)
			m.size = v(w, 0.5, dd)
			m.box(v(0, 0.06, 0), v(w + 0.9, 0.13, dd + 0.9), Color("e8dcc4"), 14)
			m.box(v(0, 0.09, 0), v(w + 0.16, 0.10, dd + 0.16), Color("2a8a94"), 14)
			m.box(v(0, 0.10, 0), v(w, 0.10, dd), Color("3aa4b4"), 28)
			for i in 2: # the ladder
				var x := w * 0.38 + i * 0.5
				m.bar(v(x, 0.0, -dd / 2 - 0.32), v(x, 0.75, -dd / 2 - 0.30), 0.035, STEEL).bar(v(x, 0.75, -dd / 2 - 0.30), v(x, 0.75, -dd / 2 + 0.12), 0.035, STEEL).bar(v(x, 0.75, -dd / 2 + 0.12), v(x, 0.1, -dd / 2 + 0.16), 0.035, STEEL)
			for x: float in [-0.3, 0.3]: m.light(v(w * x, 0.9, 0), Color("4ae0e0"), 1.5, 5.5)
			m.ball(v(w * 0.2, 0.2, 0.3), v(0.45, 0.13, 0.55), Color("f0c83a"), 0, 0.05)
			m.ball(v(w * 0.2, 0.5, 0.75), v(0.17, 0.19, 0.18), Color("f0c83a"), 0, 0.05).ball(v(w * 0.2, 0.46, 0.95), v(0.09, 0.04, 0.1), Color("e0803a"))
		"conbooth": # a folding table with ambitions
			m.size = v(2.0, 2.2, 0.9)
			m.box(v(0, 0.4, 0.05), v(2.0, 0.78, 0.8), col if has else Color("4a5a8a"), 15)
			m.box(v(0, 0.8, 0.05), v(2.04, 0.04, 0.84), WHITE)
			for x: float in [-0.98, 0.98]:
				m.box(v(x, 1.1, -0.36), v(0.05, 2.2, 0.05), STEEL)
			m.box(v(0, 1.95, -0.36), v(2.0, 0.56, 0.05), (col if has else Color("4a5a8a")).lightened(0.12))
			m.say(v(0, 1.95, -0.32), v(0, 0, 0), tag, o.get("px", 0.2), Color("f4ecd0"))
			var n: int = o.get("n", 0)
			for i in 5:
				m.box(v(-0.75 + i * 0.36, 0.88, 0.1 + sin(i + n) * 0.12), v(0.24, 0.05 + 0.05 * ((i + n) % 3), 0.18), [RED, Color("e8b83a"), Color("5f8a4a"), Color("d8d2c4")][(i + n) % 4])
		"mannequin": # wearing the look
			m.size = v(0.5, 1.7, 0.5)
			var s := Color("d8c8b0")
			m.cyl(v(0, 0, 0), 0.24, 0.2, 0.06, STEEL)
			m.bar(v(0, 0, 0), v(0, 0.9, 0), 0.04, STEEL)
			m.cyl(v(0, 0.35, 0), 0.36, 0.22, 0.75, Color("2b2a30"), 15, 0, 14)
			m.soft(v(0, 1.05, 0), v(0.46, 0.5, 0.3), 0.12, Color("46505c"), 15)
			m.ball(v(0, 1.45, 0), v(0.13, 0.17, 0.14), s)
			m.ball(v(0, 1.34, 0.05), v(0.12, 0.07, 0.1), Color("6a4a2c"), 6)
			m.cyl(v(0, 1.56, 0), 0.23, 0.22, 0.02, Color("33313a"), 0, 0, 16).cyl(v(0, 1.57, 0), 0.15, 0.12, 0.14, Color("33313a"), 0, 0, 12)
		"riser":
			var w: float = o.get("w", 4.0)
			m.size = v(0, 0, 0)
			m.box(v(0, 0.06, 0), v(w, 0.12, o.get("d", 2.0)), Color("6a4a34"), 1)
		"gasmachine": # it was swamp gas the whole time. some of the time.
			m.size = v(4.4, 2.8, 1.6)
			var w := Color("7a8a5a")
			for x: float in [-1.4, 0.0, 1.4]:
				m.cyl(v(x, 0.1, 0), 0.62, 0.62, 1.9, w if x != 0.0 else w.lightened(0.1), 13, 0, 16)
				m.ball(v(x, 2.0, 0), v(0.62, 0.35, 0.62), w.lightened(0.05), 13)
				m.cyl(v(x, 0.7, 0), 0.64, 0.64, 0.08, STEEL, 0, 0, 16).cyl(v(x, 1.5, 0), 0.64, 0.64, 0.08, STEEL, 0, 0, 16)
				m.bar(v(x, 2.2, 0), v(x, 2.7, -0.2), 0.1, STEEL)
			m.bar(v(-1.5, 2.7, -0.2), v(2.1, 2.7, -0.2), 0.13, STEEL)
			m.bar(v(2.1, 2.7, -0.2), v(2.1, 0.2, -0.2), 0.13, STEEL)
			m.box(v(0, 1.05, 0.66), v(0.9, 0.7, 0.12), Color("3a3e3a"))
			m.at(v(-0.2, 1.15, 0.73), v(-90, 0, 0)).cyl(v(0, -0.01, 0), 0.17, 0.17, 0.03, WHITE, 0, 0.3, 14).at()
			m.bar(v(-0.2, 1.15, 0.77), v(-0.1, 1.25, 0.77), 0.014, RED)
			m.ball(v(0.22, 1.2, 0.74), v(0.07, 0.07, 0.04), Color("8affc8"), 0, 2.0)
			m.say(v(0, 0.84, 0.74), v(0, 0, 0), "SWAMP GAS  MK IV", 0.1, Color("e8d060"))
			for i in 4:
				m.ball(v(-1.4 + i * 0.9, 0.12, 0.8), v(0.22, 0.12, 0.2), Color("8fae5a"), 11, 0.35)
			m.light(v(0, 1.4, 1.4), Color("b8e070"), 1.6, 5.5)
		"valve":
			m.size = v(0.5, 1.3, 0.5)
			m.bar(v(0, 0, 0), v(0, 1.0, 0), 0.08, STEEL)
			m.at(v(0, 1.05, 0.1), v(-90, 0, 0))
			for i in 8:
				var a := i * TAU / 8
				var b := (i + 1) * TAU / 8
				m.bar(v(cos(a) * 0.22, 0, sin(a) * 0.22), v(cos(b) * 0.22, 0, sin(b) * 0.22), 0.035, RED)
				if i % 2 == 0:
					m.bar(v(0, 0, 0), v(cos(a) * 0.22, 0, sin(a) * 0.22), 0.025, RED)
			m.at()
		"monitors":
			m.size = v(3.0, 2.2, 0.6)
			m.box(v(0, 0.4, 0), v(3.0, 0.8, 0.6), BEIGE)
			for i in 8:
				var x := -1.11 + (i % 4) * 0.74
				var y := 1.12 + (i / 4) * 0.62
				m.soft(v(x, y, -0.05), v(0.7, 0.58, 0.44), 0.05, BEIGE.darkened(0.1))
				m.box(v(x, y, 0.18), v(0.54, 0.42, 0.02), [Color("8a7a5a"), Color("7a9a8a"), Color("9a8a6a"), Color("6a7a8a")][(i * 3) % 4], 0, 0.7)
				m.box(v(x + 0.06, y - 0.05, 0.195), v(0.12, 0.2, 0.01), BLACK)
			m.light(v(0, 1.4, 1.0), Color("e0d8b0"), 0.9, 4.0)
		"cubicle":
			m.size = v(1.9, 1.4, 1.7)
			var w := BEIGE.lightened(0.06)
			m.box(v(0, 0.7, -0.8), v(1.9, 1.4, 0.07), w, 15)
			m.box(v(-0.92, 0.7, 0), v(0.07, 1.4, 1.6), w, 15)
			m.box(v(0.05, 0.74, -0.45), v(1.75, 0.06, 0.62), Color("a89674"), 1)
			m.soft(v(0.2, 1.02, -0.5), v(0.46, 0.4, 0.4), 0.04, BEIGE)
			m.box(v(0.2, 1.03, -0.29), v(0.34, 0.27, 0.02), Color("d8ceb0"), 0, 0.4)
			m.box(v(-0.45, 0.8, -0.35), v(0.26, 0.05, 0.32), WHITE)
			m.box(v(-0.5, 1.15, -0.755), v(0.4, 0.3, 0.01), Color("c8bc9c"))
			m.soft(v(0.1, 0.42, 0.3), v(0.5, 0.1, 0.5), 0.05, Color("9a8a6c"), 15)
			m.bar(v(0.1, 0, 0.3), v(0.1, 0.4, 0.3), 0.04, STEEL)
		"reportwall": # every one of them, bound
			m.size = v(3.2, 2.4, 0.4)
			m.box(v(0, 1.2, -0.16), v(3.2, 2.4, 0.06), Color("5a3a26"), 1)
			for x: float in [-1.58, 1.58]:
				m.box(v(x, 1.2, 0), v(0.07, 2.4, 0.38), Color("5a3a26"), 1)
			for r in 5:
				m.box(v(0, 0.1 + r * 0.46, 0), v(3.12, 0.05, 0.38), Color("5a3a26"), 1)
				if r < 5:
					for i in 21:
						m.box(v(-1.46 + i * 0.146, 0.31 + r * 0.46, 0.02), v(0.12, 0.36 - 0.03 * ((i * 7 + r) % 3), 0.26), [Color("7a2f30"), Color("6a2a2c"), Color("84383a")][(i + r) % 3])
						m.box(v(-1.46 + i * 0.146, 0.38 + r * 0.46, 0.155), v(0.09, 0.03, 0.005), Color("e0b848"), 0, 0.25)
			m.light(v(0, 2.2, 0.9), Color("ffd890"), 1.3, 4.5)
		"beigebox":
			m.size = v(0.7, 0.8, 0.7)
			m.box(v(0, 0.4, 0), v(0.7, 0.8, 0.7), BEIGE, 13)
			m.box(v(0, 0.8, 0), v(0.74, 0.08, 0.74), BEIGE.lightened(0.08))
			m.say(v(0, 0.45, 0.36), v(0, 0, 0), tag, o.get("px", 0.13), Color("4a4030"))
		"coatrack":
			m.size = v(1.4, 1.8, 0.5)
			for x: float in [-0.65, 0.65]:
				m.bar(v(x, 0, 0), v(x, 1.7, 0), 0.03, STEEL)
			m.bar(v(-0.65, 1.7, 0), v(0.65, 1.7, 0), 0.03, STEEL)
			for i in 5:
				m.at(v(-0.5 + i * 0.25, 1.62, 0), v(0, 80, 0)).cyl(v(0, -1.0, 0), 0.22, 0.1, 0.98, BEIGE.darkened(0.05 * (i % 2)), 15, 0, 9).at()
		"soaker": # a mountain of mattresses to land on
			m.size = v(0, 0, 0)
			for i in 7:
				m.at(v(sin(i * 2.3) * 0.7, 0.13 + (i / 3) * 0.24, cos(i * 1.9) * 0.6), v(0, i * 51.0, 0)).soft(v(0, 0, 0), v(1.5, 0.24, 2.1), 0.08, [Color("d8d2c4"), Color("b8c4cc"), Color("d4b8b4")][i % 3], 15)
			m.at()
		"chute":
			m.size = v(0, 0, 0)
			m.cyl(v(0, 2.2, 0), 0.8, 0.95, 0.5, STEEL.darkened(0.2), 10, 0, 16)
			m.cyl(v(0, 2.18, 0), 0.7, 0.7, 0.03, BLACK, 0, 0, 16)
		"golfballs":
			m.size = v(1.1, 0.9, 1.1)
			m.box(v(0, 0.3, 0), v(1.1, 0.6, 1.1), STEEL, 13)
			for i in 26:
				var a := i * 2.4
				var r := 0.09 * sqrt(float(i))
				m.ball(v(cos(a) * r, 0.66 + 0.24 * (1.0 - r * 2.0), sin(a) * r), v(0.07, 0.07, 0.07), WHITE, 0, 0.1, 4, 6)
		"hosereel":
			m.size = v(0.7, 0.9, 0.4)
			m.box(v(0, 0.45, -0.1), v(0.6, 0.9, 0.12), WOOD, 1)
			m.at(v(0, 0.55, 0.05), v(-90, 0, 0)).cyl(v(0, -0.06, 0), 0.3, 0.3, 0.16, Color("3f8a52"), 0, 0, 16).cyl(v(0, -0.07, 0), 0.12, 0.12, 0.19, STEEL).at()
			m.bar(v(0.28, 0.4, 0.1), v(0.6, 0.05, 0.5), 0.035, Color("3f8a52"))
		"lavalamp":
			m.size = v(0.3, 0.9, 0.3)
			m.cyl(v(0, 0, 0), 0.13, 0.08, 0.16, Color("8c9296"))
			m.cyl(v(0, 0.16, 0), 0.09, 0.055, 0.42, Color("5a2a7a"), 0, 0.7)
			for i in 4:
				m.ball(v(sin(i * 2.0) * 0.03, 0.22 + i * 0.1, cos(i * 2.0) * 0.03 + 0.03), v(0.055, 0.05, 0.055), Color("ff6a4a"), 0, 1.6)
			m.cyl(v(0, 0.58, 0), 0.06, 0.04, 0.1, Color("8c9296"))
			m.light(v(0, 0.5, 0.2), Color("ff7a5a"), 0.9, 2.6)
		"beanbag":
			m.size = v(0.95, 0.6, 0.95)
			var w := col if has else Color("4a7a5a")
			m.ball(v(0, 0.24, 0), v(0.52, 0.27, 0.5), w, 15)
			m.ball(v(0, 0.45, -0.2), v(0.36, 0.28, 0.26), w.lightened(0.05), 15)
		"fishtank":
			m.size = v(0.9, 1.3, 0.45)
			m.box(v(0, 0.35, 0), v(0.9, 0.7, 0.45), Color("4b3426"), 1)
			m.box(v(0, 0.98, 0), v(0.86, 0.5, 0.4), Color("5ab8d0"), 19, 0.55)
			m.box(v(0, 1.25, 0), v(0.9, 0.06, 0.45), BLACK)
			m.box(v(0, 0.76, 0.2), v(0.84, 0.07, 0.02), Color("d8c08a"), 12, 0.2)
			m.ball(v(0.12, 1.0, 0.21), v(0.09, 0.06, 0.02), Color("ff9a30"), 0, 1.0)
			m.bar(v(0.05, 1.0, 0.21), v(-0.04, 1.03, 0.21), 0.05, Color("ff9a30"), 0, 1.0, 4, 0.02)
			m.cyl(v(-0.25, 0.78, 0.16), 0.1, 0.04, 0.09, Color("9aa2a8"), 0, 0.3)
			m.light(v(0, 1.0, 0.5), Color("7ad8f0"), 0.9, 3.0)
		"neontruth":
			m.size = v(0, 0, 0)
			m.box(v(0, 2.1, 0.03), v(1.5, 0.5, 0.04), Color("1c1a20"))
			m.say(v(0, 2.1, 0.07), v(0, 0, 0), "TRUTH", 0.42, Color("ff9ac8"), "title")
			m.light(v(0, 2.0, 0.6), Color("ff6ab0"), 1.4, 4.0)
		"mirrorball":
			m.size = v(0, 0, 0)
			m.bar(v(0, 2.0, 0), v(0, 2.6, 0), 0.01, STEEL)
			m.ball(v(0, 1.85, 0), v(0.22, 0.22, 0.22), Color("d0dce4"), 14, 0.35, 8, 14)
			for i in 6:
				m.light(v(cos(i * TAU / 6) * 1.7, 0.5, sin(i * TAU / 6) * 1.5), [Color("ff6a8a"), Color("6ac8ff"), Color("ffd86a")][i % 3], 0.5, 1.5)
		"chart": # gold stars, in columns
			m.size = v(0, 0, 0)
			m.box(v(0, 1.55, 0.03), v(0.9, 1.1, 0.03), Color("f4eed8"))
			m.box(v(0, 1.98, 0.05), v(0.84, 0.16, 0.01), Color("c84a42"))
			for i in 20:
				if (i * 7) % 5 != 0:
					m.ball(v(-0.33 + (i % 5) * 0.165, 1.78 - (i / 5) * 0.2, 0.05), v(0.05, 0.05, 0.012), Color("f0b820"), 0, 0.4, 4, 5)
		"trophycup":
			m.size = v(0, 0, 0)
			m.box(v(0, 0.06, 0), v(0.22, 0.12, 0.22), BLACK)
			m.cyl(v(0, 0.12, 0), 0.03, 0.05, 0.12, Color("e8b83a"), 0, 0.2).cyl(v(0, 0.24, 0), 0.05, 0.14, 0.2, Color("e8b83a"), 0, 0.2)
		"waitbench":
			m.size = v(2.4, 0.9, 0.6)
			for i in 4:
				m.soft(v(-0.9 + i * 0.6, 0.45, 0.03), v(0.54, 0.12, 0.5), 0.06, [TEAL, PINK, TEAL, Color("c8a84a")][i])
				m.soft(v(-0.9 + i * 0.6, 0.72, -0.22), v(0.5, 0.42, 0.1), 0.05, [TEAL, PINK, TEAL, Color("c8a84a")][i])
			m.bar(v(-1.1, 0.38, 0), v(1.1, 0.38, 0), 0.04, STEEL)
			for x: float in [-0.9, 0.9]:
				m.bar(v(x, 0, 0), v(x, 0.38, 0), 0.04, STEEL)
		"notice":
			m.size = v(0, 0, 0)
			m.box(v(0, 1.55, 0.02), v(o.get("w", 0.9), o.get("h", 0.75), 0.03), col if has else Color("e4dff0"))
			m.say(v(0, 1.55, 0.045), v(0, 0, 0), tag, o.get("px", 0.1), Color(o.get("tc", "3a3050")), o.get("f", "bold"))
		"mushroom", "shroomtree":
			var s: float = o.get("s", 1.0)
			m.size = v(0.7 * s, 3, 0.7 * s)
			var cap := col if has else Color("c86a8a")
			m.bar(v(0, 0, 0), v(0.1 * s, 2.0 * s, 0), 0.24 * s, Color("d8ccd8"), 0, 0, 10, 0.16 * s)
			m.cyl(v(0.1 * s, 1.85 * s, 0), 1.15 * s, 0.75 * s, 0.35 * s, cap, 0, 0, 16)
			m.ball(v(0.1 * s, 2.18 * s, 0), v(0.76, 0.42, 0.76) * s, cap, 0, 0, 7, 16)
			m.cyl(v(0.1 * s, 1.8 * s, 0), 0.9 * s, 1.1 * s, 0.06 * s, cap.lightened(0.4), 0, 0.5, 16)
			for i in 7:
				var a := i * 0.9
				m.ball(v(0.1 * s + cos(a) * 0.82 * s, 2.1 * s, sin(a) * 0.82 * s), v(0.13, 0.09, 0.13) * s, cap.lightened(0.45), 0, 0.35, 4, 7)
			m.light(v(0, 1.5 * s, 0), cap.lightened(0.3), 0.8, 4.0 * s)
		"sandwich":
			m.size = v(0.6, 1.4, 0.6)
			m.box(v(0, 0.45, 0), v(0.55, 0.9, 0.55), Color("4a2f24"), 1).cyl(v(0, 0.9, 0), 0.2, 0.2, 0.02, WHITE)
			m.box(v(0, 0.95, 0), v(0.24, 0.05, 0.22), Color("c89a5a"), 14).box(v(0, 0.985, 0), v(0.25, 0.02, 0.23), Color("6a8a3a")).box(v(0, 1.02, 0), v(0.24, 0.05, 0.22), Color("c89a5a"), 14)
			m.cyl(v(0, 0.9, 0), 0.26, 0.26, 0.02, GOLD).ball(v(0, 1.26, 0), v(0.03, 0.03, 0.03), GOLD)
			for i in 8: m.bar(v(cos(i * TAU / 8) * 0.25, 0.9, sin(i * TAU / 8) * 0.25), v(cos(i * TAU / 8) * 0.03, 1.24, sin(i * TAU / 8) * 0.03), 0.006, Color("d8f0f8"), 0, 0.5, 3)
		"redphone":
			m.size = v(0.55, 0.9, 0.5)
			var rc := GOLD if o.has("gold") else RED
			m.box(v(0, 0.34, 0), v(0.55, 0.06, 0.5), WOOD, 1).box(v(0, 0.1, 0), v(0.5, 0.04, 0.44), WOOD, 1)
			for x: float in [-0.23, 0.23]:
				for z: float in [-0.2, 0.2]: m.bar(v(x, 0, z), v(x, 0.62, z), 0.025, WOOD)
			m.box(v(0, 0.62, 0), v(0.58, 0.05, 0.52), WOOD, 1)
			m.soft(v(0, 0.71, 0), v(0.34, 0.14, 0.3), 0.05, rc, 0, 0.25).at(v(0, 0.78, 0.07), v(-30, 0, 0)).cyl(v(0, 0, 0), 0.09, 0.09, 0.02, Color("f4ecd8"), 0, 0.1, 14).at()
			m.bar(v(-0.16, 0.86, -0.03), v(0.16, 0.86, -0.03), 0.03, rc, 0, 0.25).ball(v(-0.18, 0.83, -0.03), v(0.05, 0.05, 0.05), rc, 0, 0.25).ball(v(0.18, 0.83, -0.03), v(0.05, 0.05, 0.05), rc, 0, 0.25)
			m.ball(v(0.22, 0.68, 0.2), v(0.03, 0.03, 0.03), Color("ffd06a"), 0, 3.0).box(v(-0.02, 0.655, 0.22), v(0.24, 0.02, 0.1), Color("f4ecd8"))
			m.light(v(0, 1.0, 0.2), rc.lightened(0.2), 0.5, 2.2)
		"stringlights":
			m.size = v(0, 0, 0)
			var w: float = o.get("w", 10.0)
			for x: float in [-w / 2, w / 2]: m.bar(v(x, 0, 0), v(x, 3.6, 0), 0.05, WOOD)
			var last := v(-w / 2, 3.6, 0)
			for i in range(1, int(w) + 1):
				var k := float(i) / int(w)
				var at := v(-w / 2 + w * k, 3.6 - sin(k * PI) * 0.55, 0)
				m.bar(last, at, 0.012, BLACK, 0, 0, 4)
				m.ball(at - v(0, 0.09, 0), v(0.08, 0.1, 0.08), [Color("ffd88a"), Color("ff9a7a"), Color("9affc8"), Color("9ac8ff")][i % 4], 0, 2.2, 5, 6)
				last = at
			m.light(v(0, 2.8, 0.4), Color("ffd8a0"), 1.0, 6.0)
		"suitcase":
			m.size = v(0.8, 0.6, 0.35)
			m.soft(v(0, 0.3, 0), v(0.8, 0.56, 0.28), 0.08, Color("7a5ab0")).bar(v(-0.12, 0.62, 0), v(0.12, 0.62, 0), 0.025, BLACK)
			for i in 4: m.ball(v(-0.25 + i * 0.17, 0.2 + (i % 2) * 0.2, 0.14), v(0.08, 0.07, 0.015), [Color("e8e4d8"), Color("5ac0b0"), Color("e86a8a"), GOLD][i])
		"rowboat":
			m.size = v(1.3, 0.6, 2.8)
			var c := Color("4a7a6a")
			m.box(v(0, 0.06, 0), v(0.9, 0.06, 2.0), Color("6a5236"), 17)
			for x: float in [-1.0, 1.0]:
				m.at(v(x * 0.55, 0.24, 0.05), v(0, 0, -x * 22)).box(v(0, 0, 0), v(0.06, 0.46, 2.1), c, 17).box(v(0, 0.24, 0), v(0.1, 0.05, 2.16), WHITE).at()
				m.at(v(x * 0.3, 0.27, -1.32), v(0, x * 44, -x * 16)).box(v(0, 0, 0), v(0.06, 0.48, 0.95), c, 17).box(v(0, 0.25, 0), v(0.1, 0.05, 0.98), WHITE).at()
				m.bar(v(x * 0.2, 0.52, 0.3), v(x * 1.35, 0.2, -0.3), 0.025, WOOD).box(v(x * 1.42, 0.18, -0.34), v(0.3, 0.03, 0.14), WOOD)
			m.box(v(0, 0.22, 1.1), v(1.2, 0.42, 0.06), c, 17)
			for z: float in [-0.5, 0.5]: m.box(v(0, 0.3, z), v(1.14, 0.05, 0.28), WOOD, 17)
		"lilypads":
			m.size = v(0, 0, 0)
			for i in 7:
				m.cyl(v(cos(i * 2.4) * 0.35 * sqrt(i), 0.03, sin(i * 2.4) * 0.35 * sqrt(i)), 0.24, 0.24, 0.02, Color("4a7a44").lightened((i % 3) * 0.06), 0, 0, 9)
			m.ball(v(0.1, 0.1, 0.3), v(0.1, 0.09, 0.1), Color("f0c0d8"))
		"reeds":
			m.size = v(0, 0, 0)
			for i in 14:
				var a := i * 2.4 + int(o.get("n", 0))
				var at := v(cos(a) * 0.14 * sqrt(i), 0, sin(a) * 0.14 * sqrt(i))
				var h := 0.9 + (i % 4) * 0.2
				m.bar(at, at + v(sin(i) * 0.1, h, 0), 0.015, Color("6a7a42"), 0, 0, 4)
				if i % 3 == 0: m.bar(at + v(sin(i) * 0.1, h - 0.1, 0), at + v(sin(i) * 0.1, h + 0.14, 0), 0.04, Color("6a4426"))
		"piano":
			m.size = v(1.5, 1.3, 0.7)
			m.box(v(0, 0.65, -0.1), v(1.5, 1.3, 0.45), Color("4a3020"), 17).box(v(0, 0.7, 0.22), v(1.5, 0.1, 0.36), Color("4a3020"), 17)
			m.box(v(0, 0.77, 0.26), v(1.36, 0.03, 0.22), Color("e8e0c4"))
			for i in 14:
				if i % 7 not in [2, 6]: m.box(v(-0.62 + i * 0.095, 0.8, 0.2), v(0.045, 0.04, 0.12), BLACK)
		"campfire":
			m.size = v(1.1, 0.7, 1.1)
			for i in 10: m.ball(v(cos(i * 0.628) * 0.56, 0.08, sin(i * 0.628) * 0.56), v(0.17, 0.13, 0.15), Color("7a766c").darkened((i % 3) * 0.1), 14)
			for i in 4: m.bar(v(cos(i * 1.57) * 0.4, 0.06, sin(i * 1.57) * 0.4), v(-cos(i * 1.57) * 0.05, 0.42, -sin(i * 1.57) * 0.05), 0.065, LOG, 1)
			flame(m, v(0, 0.16, 0), 1.25)
			m.light(v(0, 1.3, 0), Color("ff9a4a"), 2.6, 9.0)
		"tent":
			m.size = v(2.0, 1.4, 2.2)
			var c := col if has else Color("5a8a6a")
			m.gable(v(0, 0, 0), v(2.0, 1.4, 2.2), c, 15, c.darkened(0.2), 15)
			m.quad(v(-0.4, 0.01, 1.12), v(0.4, 0.01, 1.12), v(0, 1.0, 1.12), v(0, 1.0, 1.12), BLACK)
		"dumpster":
			m.size = v(2.4, 1.4, 1.2)
			m.box(v(0, 0.65, 0), v(2.4, 1.1, 1.2), Color("3f6a52")).box(v(0, 1.21, 0), v(2.2, 0.02, 1.0), BLACK)
			m.at(v(0, 1.5, -0.72), v(-20, 0, 0)).box(v(0, 0, 0), v(2.4, 0.9, 0.06), Color("36584a")).at()
			m.say(v(0, 0.7, 0.61), v(0, 0, 0), "BEAR PROOF", 0.24, WHITE).box(v(0.9, 0.95, 0.62), v(0.2, 0.26, 0.04), BLACK)
			m.soft(v(-0.6, 1.3, 0.1), v(0.6, 0.4, 0.5), 0.16, BLACK).soft(v(-1.5, 0.2, 0.5), v(0.6, 0.4, 0.5), 0.16, BLACK)
		"kiosk":
			m.size = v(1.8, 1.9, 1.2)
			m.box(v(0, 0.5, 0), v(1.8, 1.0, 1.2), col if has else Color("7a5a9a"))
			for x: float in [-0.8, 0.8]: m.bar(v(x, 1.0, -0.5), v(x, 2.1, -0.5), 0.04, STEEL)
			m.box(v(0, 2.1, -0.5), v(1.9, 0.4, 0.08), col if has else Color("7a5a9a"))
			m.say(v(0, 2.1, -0.45), v(0, 0, 0), tag, 0.16, Color("fff0c0"))
			for i in 18:
				m.box(v(-0.7 + (i % 6) * 0.28, 1.04, -0.3 + (i / 6) * 0.32), v(0.13, 0.06, 0.22), Color.from_hsv(fmod(i * 0.21, 1.0), 0.45, 0.8))
		"directory":
			m.size = v(1.4, 2.2, 0.4)
			m.box(v(0, 1.1, 0), v(1.4, 2.2, 0.25), Color("5a4a6a"))
			m.box(v(0, 1.25, 0.13), v(1.2, 1.6, 0.03), Color("e8e4d0"), 0, 0.35)
			for i in 7:
				m.box(v(-0.38 + (i % 3) * 0.38, 0.8 + (i / 3) * 0.4, 0.15), v(0.32, 0.3, 0.01), Color.from_hsv(i * 0.13, 0.35, 0.75))
			m.say(v(0, 1.95, 0.15), v(0, 0, 0), "YOU ARE HERE\n(SORRY)", 0.11, BLACK)
			m.ball(v(0.1, 1.0, 0.16), v(0.05, 0.05, 0.02), RED, 0, 0.5)
		"deadplant":
			m.size = v(0.9, 1.2, 0.9)
			m.cyl(v(0, 0, 0), 0.38, 0.45, 0.6, Color("a87a5a"), 0, 0, 10)
			m.cyl(v(0, 0.58, 0), 0.4, 0.4, 0.03, Color("4a3a2a"), 12)
			for i in 7:
				var a := i * TAU / 7
				m.bar(v(0, 0.6, 0), v(cos(a) * 0.35, 1.2, sin(a) * 0.35), 0.02, Color("7a6a3a"))
				m.bar(v(cos(a) * 0.35, 1.2, sin(a) * 0.35), v(cos(a) * 0.55, 0.85, sin(a) * 0.55), 0.03, Color("8a7a40"), 0, 0, 4, 0.01)
		"picnic":
			m.size = v(1.9, 0.8, 1.6)
			m.box(v(0, 0.74, 0), v(1.8, 0.07, 0.8), WOOD, 17)
			for z: float in [-0.65, 0.65]: m.box(v(0, 0.42, z), v(1.8, 0.06, 0.28), WOOD, 17)
			for x: float in [-0.65, 0.65]:
				m.bar(v(x, 0, -0.65), v(x, 0.74, 0.25), 0.04, WOOD).bar(v(x, 0, 0.65), v(x, 0.74, -0.25), 0.04, WOOD)
			if int(o.get("n", 0)) > 0:
				m.box(v(0.2, 0.8, 0), v(0.5, 0.03, 0.4), Color("d84a3a"), 16)
				m.cyl(v(-0.3, 0.78, 0.1), 0.05, 0.05, 0.14, Color("7ae05a"))
		"toolbox": # with the lid up, and a wrench too long for it
			m.box(v(0, 0.13, 0), v(0.62, 0.26, 0.3), RED)
			m.box(v(0, 0.262, 0), v(0.56, 0.02, 0.24), BLACK)
			m.at(v(0, 0.27, -0.15), v(-105, 0, 0)).box(v(0, 0.0, 0.13), v(0.62, 0.05, 0.26), RED.lightened(0.08))
			m.at()
			for i in 5: m.box(v(-0.2 + i * 0.09, 0.3, 0.02), v(0.035, 0.05 + i * 0.012, 0.2), STEEL.darkened(i * 0.05))
			m.at(v(0.12, 0.34, 0.05), v(0, 18, 24)).box(v(0, 0, 0), v(0.62, 0.035, 0.06), STEEL.lightened(0.15))
			m.box(v(0.31, 0, 0.05), v(0.1, 0.04, 0.05), STEEL.lightened(0.15))
			m.box(v(0.31, 0, -0.05), v(0.1, 0.04, 0.05), STEEL.lightened(0.15))
			m.at()
			for x: float in [-0.2, 0.2]: m.box(v(x, 0.2, 0.155), v(0.06, 0.07, 0.02), STEEL)
			m.size = v(0.65, 0.5, 0.35)
		_:
			if not StreetProps.build(kind, m, o) and not RoomProps.build(kind, m, o) and not CanProps.build(kind, m, o) and not OddProps.build(kind, m, o) and not DuskProps.build(kind, m, o) and not FavorProps.build(kind, m, o) and not ErrandProps.build(kind, m, o) and not HallProps.build(kind, m, o) and not NightProps.build(kind, m, o) and not UnlikeProps.build(kind, m, o) and not PartyProps.build(kind, m, o) and not HomeProps.build(kind, m, o) and not MotelProps.build(kind, m, o) and not Dreamy6.build(kind, m, o) and not ReplayProps.build(kind, m, o) and not Dreamy4.build(kind, m, o) and not Dreamy3.build(kind, m, o) and not Dreamy2.build(kind, m, o): Dreamy.build(kind, m, o)
