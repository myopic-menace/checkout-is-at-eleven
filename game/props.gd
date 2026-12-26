class_name Props
## How each prop is put together. The front of a prop faces +z, its feet are at y = 0.
## `m.size` is how much floor it takes and how tall it is.

const WOOD := Color("8a6242")
const DARK := Color("4b3426")
const PINE := Color("b48d5c")
const STEEL := Color("8c9296")
const BLACK := Color("25262a")
const WHITE := Color("d9d5c8")
const RED := Color("a63a32")
const GOO := Color("7fd6a0")
const LILAC := Color("9d86b8")
const SHELL := Color("c9c2d6")
const TEAL := Color("3f8f8a")


static func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func legs(m: Kit.Mesher, w: float, d: float, tall: float, col: Color, r := 0.035) -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			m.box(v(x * (w / 2 - r * 1.5), tall / 2, z * (d / 2 - r * 1.5)), v(r * 2, tall, r * 2), col)


static func books(m: Kit.Mesher, x0: float, x1: float, y: float, z: float, seed_: int, big := 0.26) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var x := x0
	var cols := ["7a3b34", "3d5a6c", "5f6b3c", "8c6d3f", "4a3d5c", "a39a80", "2f4a44", "94533a"]
	while x < x1 - 0.05:
		var w := rng.randf_range(0.035, 0.07)
		if rng.randf() < 0.12:
			x += 0.09
			continue
		var tall := rng.randf_range(0.7, 1.0) * big
		m.box(v(x + w / 2, y + tall / 2, z), v(w * 0.92, tall, 0.17), Color(cols[rng.randi() % cols.size()]))
		x += w


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> void:
	var col: Color = Color(o.get("c", "ffffff"))
	var has: bool = o.has("c")
	var tag: String = o.get("t", "")
	match kind:
		# ---------------------------------------------------------------- home
		"bed":
			m.size = v(1.3, 0.6, 2.1)
			var sheet := col if has else Color("5b6a86")
			m.box(v(0, 0.17, 0), v(1.3, 0.2, 2.05), DARK, 1)
			m.box(v(0, 0.5, -1.0), v(1.34, 0.9, 0.08), DARK, 1)
			m.soft(v(0, 0.38, 0.03), v(1.24, 0.26, 1.96), 0.09, WHITE, 15)
			m.soft(v(0.02, 0.45, 0.32), v(1.32, 0.24, 1.36), 0.1, sheet, 16 if o.has("plaid") else 15)
			m.at(v(0.1, 0.52, 0.5), v(0, 24, 8)).soft(v(0, 0.03, 0), v(0.8, 0.16, 0.6), 0.08, sheet.darkened(0.12), 15).at()
			m.soft(v(-0.05, 0.55, -0.72), v(0.75, 0.17, 0.42), 0.08, WHITE.darkened(0.05), 15)
		"desk_pc":
			m.size = v(1.9, 1.3, 0.8)
			m.box(v(0, 0.72, 0), v(1.9, 0.06, 0.8), WOOD, 1)
			m.box(v(-0.72, 0.35, 0), v(0.4, 0.7, 0.7), WOOD.darkened(0.12), 1)
			m.box(v(0.9, 0.35, 0), v(0.06, 0.7, 0.7), WOOD.darkened(0.12), 1)
			m.soft(v(0, 1.02, -0.12), v(0.56, 0.48, 0.5), 0.05, Color("b9b19a"))
			m.box(v(0, 1.04, 0.135), v(0.44, 0.34, 0.02), Color("4fd08a"), 0, 1.6)
			m.box(v(0, 1.10, 0.15), v(0.36, 0.05, 0.01), Color("d8ffe6"), 0, 1.8)
			m.box(v(-0.06, 1.01, 0.15), v(0.24, 0.03, 0.01), Color("d8ffe6"), 0, 1.4)
			m.box(v(0.04, 0.95, 0.15), v(0.28, 0.03, 0.01), Color("d8ffe6"), 0, 1.4)
			m.box(v(0, 0.77, 0.27), v(0.5, 0.04, 0.17), Color("a9a28d"))
			m.box(v(0.36, 0.77, 0.28), v(0.07, 0.04, 0.1), Color("a9a28d"))
			m.box(v(0.66, 0.98, -0.1), v(0.2, 0.44, 0.45), Color("b0a88f"))
			m.box(v(0.66, 1.1, 0.13), v(0.13, 0.03, 0.01), BLACK)
			for i in 4:
				m.cyl(v(-0.86 + i * 0.1 + (i % 2) * 0.02, 0.75, 0.2 - (i % 3) * 0.13), 0.033, 0.033, 0.13, [Color("6fbf3f"), Color("3c7fbf"), Color("6fbf3f"), RED][i], 0, 0, 7)
			m.box(v(-0.6, 0.77, -0.2), v(0.34, 0.03, 0.34), Color("c9a36a"))
			m.light(v(0, 1.1, 0.6), Color("7dffb4"), 0.9, 3.2)
		"radio":
			m.size = v(1.8, 1.5, 0.75)
			m.box(v(0, 0.7, 0), v(1.8, 0.06, 0.75), PINE, 1)
			legs(m, 1.8, 0.75, 0.7, STEEL)
			m.box(v(-0.35, 0.98, -0.08), v(0.8, 0.5, 0.45), Color("4a5148"))
			m.box(v(-0.5, 1.05, 0.15), v(0.4, 0.2, 0.02), Color("ffb64a"), 0, 1.5)
			for i in 3:
				m.at(v(-0.12, 0.86 + i * 0.13, 0.15), v(90, 0, 0)).cyl(v(0, 0, 0), 0.045, 0.04, 0.05, BLACK, 0, 0, 8).at()
			m.box(v(0.45, 0.9, -0.05), v(0.6, 0.34, 0.45), STEEL.darkened(0.3))
			m.box(v(0.45, 1.2, -0.08), v(0.5, 0.24, 0.35), Color("6d5a3d"))
			for i in 5:
				m.box(v(0.28 + i * 0.09, 0.95, 0.18), v(0.04, 0.04, 0.02), Color(["ff4a3a", "4aff6a", "ffcc3a", "4aff6a", "ff4a3a"][i]), 0, 1.6)
			m.bar(v(0.3, 1.3, -0.2), v(0.1, 2.0, -0.25), 0.012, STEEL)
			m.bar(v(0.6, 1.3, -0.2), v(0.85, 1.95, -0.25), 0.012, STEEL)
			m.ball(v(0.1, 2.0, -0.25), v(0.05, 0.05, 0.05), Color("cfd6da"))
			m.at(v(0.85, 1.95, -0.25), v(30, 0, 40)).cyl(v(0, 0, 0), 0.05, 0.16, 0.1, Color("cfd6da"), 0, 0, 10).at()
			m.soft(v(-0.3, 0.78, 0.25), v(0.22, 0.08, 0.16), 0.03, BLACK)
			m.light(v(-0.3, 1.1, 0.5), Color("ffb050"), 0.5, 2.2)
		"chair":
			m.size = v(0.5, 0.95, 0.5)
			var w := col if has else WOOD
			legs(m, 0.46, 0.46, 0.45, w.darkened(0.2))
			m.box(v(0, 0.47, 0), v(0.48, 0.05, 0.48), w, 1)
			for x: float in [-0.2, 0.0, 0.2]:
				m.box(v(x, 0.72, -0.21), v(0.05, 0.46, 0.04), w)
			m.box(v(0, 0.95, -0.21), v(0.48, 0.08, 0.05), w)
		"gamechair":
			m.size = v(0.7, 1.35, 0.7)
			for i in 5:
				var a := TAU * i / 5
				m.bar(v(0, 0.1, 0), v(cos(a) * 0.32, 0.05, sin(a) * 0.32), 0.03, BLACK)
			m.cyl(v(0, 0.1, 0), 0.04, 0.04, 0.35, STEEL)
			m.soft(v(0, 0.52, 0), v(0.62, 0.17, 0.6), 0.07, BLACK, 15)
			m.at(v(0, 0.55, -0.26), v(-10, 0, 0)).soft(v(0, 0.42, 0), v(0.58, 0.9, 0.16), 0.08, BLACK, 15)
			m.box(v(-0.17, 0.42, 0.075), v(0.07, 0.8, 0.02), Color("b8382f")).box(v(0.17, 0.42, 0.075), v(0.07, 0.8, 0.02), Color("b8382f"))
			m.box(v(0.05, 0.2, 0.085), v(0.22, 0.09, 0.01), Color("a0a4a6")).at() # the tape holding it together
			for x: float in [-0.34, 0.34]:
				m.box(v(x, 0.74, 0.02), v(0.07, 0.05, 0.36), BLACK)
				m.box(v(x, 0.62, 0), v(0.04, 0.2, 0.05), BLACK)
		"shelf":
			m.size = v(1.2, 1.9, 0.36)
			var w := col if has else WOOD
			m.box(v(0, 0.95, -0.15), v(1.2, 1.9, 0.04), w.darkened(0.3), 1)
			for x: float in [-0.58, 0.58]:
				m.box(v(x, 0.95, 0), v(0.05, 1.9, 0.36), w, 1)
			for i in 5:
				m.box(v(0, 0.06 + i * 0.45, 0), v(1.14, 0.05, 0.34), w, 1)
			var what: String = o.get("of", "books")
			for i in 4:
				var y := 0.09 + i * 0.45
				if what == "books":
					books(m, -0.53, 0.5, y, 0.0, i * 7 + int(o.get("n", 1)), 0.34)
				elif what == "toys":
					for j in 6:
						var x := -0.47 + j * 0.19
						var cc := Color.from_hsv(fmod(i * 0.23 + j * 0.31, 1.0), 0.45, 0.75)
						if (i + j) % 3 == 0:
							m.box(v(x, y + 0.13, 0), v(0.13, 0.26, 0.1), cc)
							m.ball(v(x, y + 0.13, 0.06), v(0.04, 0.08, 0.02), Color("e8e2d0"))
						else:
							m.cyl(v(x, y, 0), 0.05, 0.03, 0.14, cc)
							m.ball(v(x, y + 0.19, 0), v(0.05, 0.055, 0.05), Color("9ad08a") if j % 2 else Color("e0b898"))
				elif what == "jars":
					for j in 5:
						m.cyl(v(-0.44 + j * 0.22, y, 0), 0.075, 0.075, 0.2, Color.from_hsv(fmod(0.02 + j * 0.13 + i * 0.07, 0.35), 0.55, 0.65))
						m.cyl(v(-0.44 + j * 0.22, y + 0.2, 0), 0.08, 0.08, 0.04, STEEL)
				elif what == "parts":
					for j in 4:
						m.box(v(-0.4 + j * 0.27, y + 0.09, 0), v(0.22, 0.18, 0.26), Color(["566b7a", "7a6a56", "5b7a56", "7a5656"][(i + j) % 4]))
						m.box(v(-0.4 + j * 0.27, y + 0.09, 0.135), v(0.12, 0.06, 0.01), WHITE)
				elif what == "goods":
					for j in 7:
						m.box(v(-0.48 + j * 0.16, y + 0.12, 0.02), v(0.13, 0.2 + ((i * j) % 3) * 0.04, 0.2), Color.from_hsv(fmod(i * 0.17 + (j / 3) * 0.29, 1.0), 0.5, 0.72))
				elif what == "tapes":
					for j in 13:
						m.box(v(-0.5 + j * 0.082, y + 0.1, 0), v(0.06, 0.2, 0.14), BLACK.lightened(0.08 * (j % 3)))
						m.box(v(-0.5 + j * 0.082, y + 0.1, 0.075), v(0.045, 0.14, 0.01), Color.from_hsv(fmod(j * 0.37, 1.0), 0.3, 0.85))
		"cork":
			m.size = v(1.8, 2.0, 0.1)
			m.box(v(0, 1.45, 0), v(1.8, 1.15, 0.05), DARK, 1)
			m.box(v(0, 1.45, 0.02), v(1.7, 1.05, 0.04), Color("b98d5a"), 12)
			var spots := [v(-0.6, 1.7, 0.05), v(0.0, 1.78, 0.05), v(0.6, 1.66, 0.05), v(-0.35, 1.2, 0.05), v(0.3, 1.25, 0.05), v(0.7, 1.15, 0.05), v(-0.7, 1.1, 0.05)]
			for i in spots.size():
				m.at(spots[i], v(0, 0, (i * 37) % 21 - 10)).box(v(0, 0, 0), v(0.27, 0.2 + (i % 2) * 0.1, 0.012), WHITE if i % 3 else Color("7f93a6")).at()
			for i in spots.size() - 1:
				m.bar(spots[i] + v(0, 0, 0.02), spots[i + 1] + v(0, 0, 0.02), 0.008, Color("d8322a"), 0, 0.3, 4)
		"poster":
			m.size = v(0.8, 2.0, 0.05)
			m.box(v(0, 1.5, 0), v(o.get("w", 0.8), o.get("h", 1.05), 0.02), col if has else Color("1c2b45"))
			if o.get("art", "") == "ufo":
				m.at(v(0, 1.68, 0.02), v(90, 0, 0)).cyl(v(0, 0, 0), 0.24, 0.16, 0.02, Color("b8c0c8"), 0, 0.3, 12).at()
				m.ball(v(0, 1.75, 0.02), v(0.11, 0.09, 0.02), Color("8fd6d0"), 0, 0.5)
				m.quad(v(-0.1, 1.6, 0.015), v(0.1, 1.6, 0.015), v(0.22, 1.2, 0.015), v(-0.22, 1.2, 0.015), Color("e8e29a"), 0, 0.4)
				m.box(v(0, 1.14, 0.015), v(0.8, 0.13, 0.012), Color("26402c"))
			if tag != "":
				m.say(v(0, 1.08 if o.has("art") else 1.5, 0.025), v(0, 0, 0), tag, o.get("px", 0.13), Color(o.get("tc", "e8e2c8")))
		"lamp":
			m.size = v(0.4, 1.6, 0.4)
			m.cyl(v(0, 0, 0), 0.17, 0.15, 0.05, BLACK)
			m.cyl(v(0, 0.05, 0), 0.02, 0.02, 1.35, BLACK)
			m.cyl(v(0, 1.3, 0), 0.23, 0.14, 0.3, Color("ffdf9e"), 0, 0.9)
			m.light(v(0, 1.45, 0.05), Color("ffc87a"), 1.5, 6.0)
		"bulb":
			m.size = v(0.1, 2.6, 0.1)
			m.bar(v(0, 2.7, 0), v(0, 2.2, 0), 0.01, BLACK)
			m.ball(v(0, 2.14, 0), v(0.07, 0.09, 0.07), Color("ffe9b0"), 0, 2.5)
			m.light(v(0, 2.05, 0), Color(o.get("lc", "ffd08a")), o.get("e", 1.6), o.get("r", 7.0))
		"hangbulb": # only to look at
			m.size = v(0.1, 2.5, 0.1)
			m.bar(v(0, 2.56, 0), v(0, 2.2, 0), 0.01, BLACK)
			m.ball(v(0, 2.14, 0), v(0.07, 0.09, 0.07), Color("ffe9b0"), 0, 2.5)
		"tube":
			m.size = v(0.1, 2.6, 0.1)
			m.light(v(0, 2.2, 0), Color(o.get("lc", "dfeeff")), o.get("e", 1.5), o.get("r", 7.0))
		"ceiling": # a lamp that's up out of the picture: what's seen of it is a pool of light on the floor
			var lit := float(o.get("e", 1.5))
			var far := float(o.get("r", 7.0))
			m.size = v(0.1, 2.6, 0.1)
			m.light(v(0, 2.2, 0), Color(o.get("lc", "dfeeff")), lit * 0.42, far)
			m.pool(v(0, 2.75, 0), Color(o.get("lc", "dfeeff")), lit * 1.45, far)
		"couch":
			m.size = v(2.0, 0.85, 0.9)
			var w := col if has else Color("6f5a48")
			m.soft(v(0, 0.28, 0), v(2.0, 0.44, 0.9), 0.08, w, 15)
			m.soft(v(0, 0.6, -0.33), v(1.9, 0.62, 0.26), 0.1, w, 15)
			for x: float in [-0.9, 0.9]:
				m.soft(v(x, 0.42, 0.02), v(0.24, 0.5, 0.88), 0.09, w.darkened(0.08), 15)
			for x: float in [-0.4, 0.4]:
				m.soft(v(x, 0.52, 0.1), v(0.78, 0.17, 0.62), 0.07, w.lightened(0.07), 15)
			m.at(v(0.5, 0.72, -0.05), v(20, 12, 20)).soft(v(0, 0, 0), v(0.38, 0.36, 0.13), 0.06, Color("a68a4a"), 16).at()
		"armchair":
			m.size = v(0.95, 0.95, 0.9)
			var w := col if has else Color("5c6b4a")
			m.soft(v(0, 0.28, 0), v(0.94, 0.44, 0.88), 0.08, w, 15)
			m.soft(v(0, 0.65, -0.32), v(0.86, 0.75, 0.26), 0.11, w, 15)
			for x: float in [-0.38, 0.38]:
				m.soft(v(x, 0.45, 0.02), v(0.2, 0.46, 0.84), 0.08, w.darkened(0.1), 15)
			m.soft(v(0, 0.52, 0.08), v(0.56, 0.16, 0.6), 0.06, w.lightened(0.08), 15)
		"tv":
			m.size = v(1.3, 1.15, 0.55)
			m.box(v(0, 0.24, 0), v(1.3, 0.48, 0.5), WOOD, 1)
			m.box(v(0, 0.24, 0.255), v(0.6, 0.3, 0.01), BLACK)
			m.soft(v(0, 0.82, -0.02), v(0.92, 0.66, 0.5), 0.05, Color("54402f"), 1)
			m.box(v(-0.08, 0.83, 0.235), v(0.66, 0.5, 0.02), Color("9fc4dd"), 0, 1.0)
			m.bar(v(0, 1.15, -0.05), v(-0.25, 1.55, -0.1), 0.01, STEEL)
			m.bar(v(0, 1.15, -0.05), v(0.25, 1.55, -0.1), 0.01, STEEL)
			m.light(v(0, 0.9, 0.8), Color("9fc8ff"), 0.7, 3.5)
		"coffee":
			m.size = v(1.1, 0.42, 0.6)
			m.box(v(0, 0.4, 0), v(1.1, 0.05, 0.6), WOOD, 1)
			legs(m, 1.1, 0.6, 0.4, DARK)
			m.box(v(0, 0.14, 0), v(0.95, 0.03, 0.45), WOOD, 1)
			m.box(v(-0.25, 0.435, 0.05), v(0.24, 0.02, 0.3), Color("b9645a"))
			m.cyl(v(0.3, 0.425, -0.05), 0.045, 0.05, 0.1, WHITE)
		"rug":
			m.size = v(0, 0, 0)
			var w: float = o.get("w", 2.4)
			var d: float = o.get("d", 1.6)
			m.box(v(0, 0.012, 0), v(w, 0.02, d), col if has else Color("7c3f3a"), 4)
			m.box(v(0, 0.016, 0), v(w - 0.3, 0.02, d - 0.3), (col if has else Color("7c3f3a")).lightened(0.18), 4)
			m.box(v(0, 0.02, 0), v(w - 0.5, 0.02, d - 0.5), col if has else Color("7c3f3a"), 4)
		"washer":
			m.size = v(0.7, 0.95, 0.7)
			m.soft(v(0, 0.47, 0), v(0.7, 0.92, 0.68), 0.04, WHITE)
			m.box(v(0, 1.0, -0.28), v(0.7, 0.18, 0.12), WHITE.darkened(0.1))
			m.at(v(0, 0.46, 0.34), v(90, 0, 0)).cyl(v(0, 0, 0), 0.23, 0.23, 0.03, STEEL).cyl(v(0, 0.02, 0), 0.18, 0.18, 0.02, Color("2d3d4a")).at()
			m.box(v(-0.2, 1.02, -0.21), v(0.08, 0.08, 0.02), BLACK)
			m.box(v(0.15, 1.02, -0.21), v(0.2, 0.05, 0.02), Color("5a90b0"))
		"boiler":
			m.size = v(0.8, 1.9, 0.8)
			m.cyl(v(0, 0.12, 0), 0.34, 0.34, 1.45, Color("8f8c7e"))
			m.ball(v(0, 1.56, 0), v(0.34, 0.12, 0.34), Color("8f8c7e"))
			m.cyl(v(0, 0.5, 0), 0.35, 0.35, 0.05, BLACK)
			m.bar(v(0, 1.6, 0), v(0, 2.7, 0), 0.07, STEEL)
			m.bar(v(0.2, 1.6, 0), v(0.2, 2.7, 0), 0.03, Color("a5673f"))
			m.box(v(0, 0.35, 0.34), v(0.24, 0.24, 0.05), BLACK)
			m.box(v(0, 0.33, 0.37), v(0.12, 0.06, 0.02), Color("ff8a3a"), 0, 2.0)
			legs(m, 0.5, 0.5, 0.14, BLACK)
		"boxes":
			m.size = v(1.2, 1.1, 0.9)
			var b := Color("a9824f")
			m.box(v(-0.25, 0.27, 0), v(0.62, 0.54, 0.6), b)
			m.box(v(-0.25, 0.545, 0), v(0.1, 0.01, 0.61), Color("d0b98a"))
			m.at(v(0.36, 0.2, 0.05), v(0, 14, 0)).box(v(0, 0, 0), v(0.46, 0.4, 0.5), b.darkened(0.12)).at()
			m.at(v(-0.2, 0.75, 0.02), v(0, -12, 0)).box(v(0, 0, 0), v(0.5, 0.4, 0.45), b.lightened(0.08))
			m.say(v(0, 0, 0.23), v(0, 0, 0), tag if tag != "" else "NORB\nBABY", 0.12, DARK, "hand").at()
		"crate":
			m.size = v(0.8, 0.7, 0.8)
			m.box(v(0, 0.35, 0), v(0.78, 0.7, 0.78), PINE.darkened(0.15), 1)
			for x: float in [-0.36, 0.36]:
				m.box(v(x, 0.35, 0), v(0.08, 0.72, 0.8), PINE, 1)
		"laundry":
			m.size = v(0.7, 0.4, 0.6)
			m.cyl(v(0, 0, 0), 0.26, 0.32, 0.34, Color("7f95a8"))
			for i in 5:
				m.at(v(sin(i * 2.1) * 0.13, 0.36 + (i % 2) * 0.06, cos(i * 2.1) * 0.13), v(i * 30, i * 50, 20)).soft(v(0, 0, 0), v(0.28, 0.1, 0.22), 0.05, Color(["30343c", "6a3a3a", "d0ccc0", "3a4a3a", "30343c"][i]), 15).at()
		"clothes":
			m.size = v(0, 0, 0)
			for i in 4:
				m.at(v(sin(i * 1.9) * 0.22, 0.05, cos(i * 2.3) * 0.18), v(0, i * 47, 0)).soft(v(0, 0, 0), v(0.42, 0.1, 0.3), 0.05, Color(["30343c", "5a4a3a", "8a8678", "2e4a5a"][(i + int(o.get("n", 0))) % 4]), 15).at()
		"pizza":
			m.size = v(0.5, 0.5, 0.5)
			for i in int(o.get("n", 5)):
				m.at(v(0, 0.035 + i * 0.065, 0), v(0, (i * 41) % 25 - 12, 0)).box(v(0, 0, 0), v(0.46, 0.055, 0.46), Color("cdb28a") if i % 2 else Color("d8d2c2"))
				m.box(v(0, 0, 0.231), v(0.2, 0.025, 0.004), RED).at()
		"cans":
			m.size = v(0, 0, 0)
			for i in 7:
				var p := v(sin(i * 2.4) * 0.3, 0.0, cos(i * 1.7) * 0.25)
				var cc := Color("63b52f") if i % 3 else Color("2f6fb5")
				if i % 2:
					m.cyl(p, 0.035, 0.035, 0.13, cc, 0, 0, 7)
				else:
					m.at(p + v(0, 0.035, 0), v(90, i * 50, 0)).cyl(v(0, 0, 0), 0.035, 0.035, 0.13, cc, 0, 0, 7).at()
		"minifridge", "fridge":
			var big := kind == "fridge"
			m.size = v(0.8, 1.85, 0.75) if big else v(0.6, 0.85, 0.6)
			var s := m.size
			var w := col if has else Color("c9c4ae")
			m.soft(v(0, s.y / 2, 0), v(s.x, s.y, s.z), 0.05, w)
			var split := 0.66 if big else 0.78
			m.box(v(0, s.y * split, s.z / 2), v(s.x * 0.98, 0.025, 0.02), w.darkened(0.45))
			m.box(v(-s.x * 0.38, s.y * split + 0.14, s.z / 2 + 0.03), v(0.03, 0.18, 0.04), STEEL)
			m.box(v(-s.x * 0.38, s.y * split - 0.2, s.z / 2 + 0.03), v(0.03, 0.28, 0.04), STEEL)
			if big:
				for i in 6:
					m.at(v(0.05 + (i % 3) * 0.13, 0.75 + (i / 3) * 0.24, s.z / 2 + 0.01), v(0, 0, i * 13 - 30)).box(v(0, 0, 0), v(0.1, 0.13, 0.01), Color(["e8d27a", "d88a7a", "e8e4d8", "8ab0c8", "e8e4d8", "9ac08a"][i])).at()
		"stove":
			m.size = v(0.8, 0.95, 0.7)
			m.box(v(0, 0.45, 0), v(0.78, 0.9, 0.68), WHITE)
			m.box(v(0, 0.91, 0), v(0.78, 0.03, 0.68), BLACK)
			m.box(v(0, 0.42, 0.345), v(0.6, 0.42, 0.02), Color("3a2a22"), 0, 0.15)
			m.box(v(0, 0.7, 0.37), v(0.6, 0.03, 0.04), STEEL)
			m.box(v(0, 1.05, -0.3), v(0.78, 0.26, 0.08), WHITE.darkened(0.08))
			for i in 4:
				m.cyl(v(-0.19 + (i % 2) * 0.38, 0.925, -0.12 + (i / 2) * 0.28), 0.12, 0.12, 0.015, Color("a33a22") if i == 0 else Color("3a3a3e"), 0, 0.6 if i == 0 else 0.0)
			m.cyl(v(-0.19, 0.94, -0.12), 0.13, 0.14, 0.16, STEEL.lightened(0.1))
		"counter", "sink":
			m.size = v(1.0, 0.95, 0.65)
			var w := col if has else Color("9a7a55")
			m.box(v(0, 0.45, 0), v(1.0, 0.9, 0.6), w, 1)
			m.box(v(0, 0.92, 0.01), v(1.0, 0.05, 0.65), Color("c8bfa8"), 14)
			for x: float in [-0.25, 0.25]:
				m.box(v(x, 0.42, 0.305), v(0.44, 0.7, 0.02), w.lightened(0.08), 1)
				m.box(v(x * 0.35, 0.6, 0.33), v(0.02, 0.1, 0.02), STEEL)
			if kind == "sink":
				m.box(v(0, 0.948, 0.02), v(0.6, 0.012, 0.42), Color("5f676b"))
				m.bar(v(0, 0.94, -0.22), v(0, 1.2, -0.22), 0.018, STEEL.lightened(0.2))
				m.bar(v(0, 1.2, -0.22), v(0, 1.17, 0.0), 0.018, STEEL.lightened(0.2))
				for i in 4:
					m.cyl(v(0.12, 0.95 + i * 0.02, 0.1), 0.12, 0.12, 0.015, WHITE)
			elif o.has("on"):
				if o["on"] == "microwave":
					m.box(v(0, 1.1, -0.05), v(0.55, 0.32, 0.4), WHITE.darkened(0.12))
					m.box(v(-0.07, 1.1, 0.16), v(0.34, 0.22, 0.01), BLACK)
					m.box(v(0.19, 1.16, 0.16), v(0.09, 0.05, 0.01), Color("5affa0"), 0, 1.5)
				elif o["on"] == "tupperware":
					for i in 5:
						m.soft(v(-0.25 + (i % 3) * 0.24, 1.02 + (i / 3) * 0.13, 0), v(0.22, 0.12, 0.28), 0.03, Color(["d86a5a", "6aa8d8", "e0b84a", "7ac07a", "c07ac0"][i]))
				elif o["on"] == "coffee":
					m.box(v(-0.2, 1.12, -0.05), v(0.26, 0.38, 0.3), BLACK)
					m.cyl(v(-0.2, 0.96, 0.12), 0.08, 0.07, 0.15, Color("3a241a"))
					for i in 3:
						m.cyl(v(0.1 + i * 0.13, 0.95, 0), 0.045, 0.05, 0.1, WHITE)
		"table":
			var w: float = o.get("w", 1.6)
			var d: float = o.get("d", 0.95)
			m.size = v(w, 0.78, d)
			var wc := col if has else WOOD
			m.box(v(0, 0.75, 0), v(w, 0.06, d), wc, 1)
			legs(m, w - 0.1, d - 0.1, 0.74, wc.darkened(0.2), 0.045)
			if o.has("set"):
				for x: float in [-0.45, 0.45]:
					m.cyl(v(x, 0.785, 0.1), 0.14, 0.15, 0.015, WHITE)
					m.cyl(v(x + 0.22, 0.785, -0.1), 0.035, 0.04, 0.11, Color("b0c8d0"))
				m.cyl(v(0, 0.785, -0.05), 0.05, 0.09, 0.16, Color("6a8aa8"))
				for i in 5:
					m.ball(v(sin(i * 1.3) * 0.09, 1.02 + (i % 2) * 0.05, -0.05 + cos(i * 1.3) * 0.08), v(0.05, 0.045, 0.05), Color(["d86a7a", "e8c85a", "d86a7a", "e8e4d8", "e8c85a"][i]))
		"toilet":
			m.size = v(0.5, 0.9, 0.7)
			m.box(v(0, 0.62, -0.26), v(0.44, 0.42, 0.18), WHITE)
			m.cyl(v(0, 0, 0.05), 0.13, 0.2, 0.36, WHITE)
			m.cyl(v(0, 0.36, 0.07), 0.23, 0.23, 0.05, WHITE.darkened(0.08))
			m.cyl(v(0, 0.415, 0.07), 0.15, 0.15, 0.005, Color("7aa0b0"))
		"tub":
			m.size = v(1.7, 0.6, 0.8)
			m.soft(v(0, 0.3, 0), v(1.7, 0.6, 0.8), 0.12, WHITE)
			m.soft(v(0, 0.595, 0), v(1.45, 0.02, 0.56), 0.1, Color("7fa3ad"), 19)
			m.bar(v(-0.75, 0.6, 0), v(-0.75, 0.85, 0), 0.025, STEEL)
			m.bar(v(-0.75, 0.85, 0), v(-0.58, 0.8, 0), 0.025, STEEL)
		"basin":
			m.size = v(0.6, 0.9, 0.45)
			m.cyl(v(0, 0, 0), 0.1, 0.08, 0.75, WHITE)
			m.soft(v(0, 0.83, 0), v(0.6, 0.18, 0.45), 0.08, WHITE)
			m.box(v(0, 1.55, -0.2), v(0.55, 0.7, 0.03), Color("8fb0ba"), 0, 0.1)
		"dresser":
			m.size = v(1.1, 0.95, 0.5)
			var w := col if has else WOOD
			m.box(v(0, 0.47, 0), v(1.1, 0.94, 0.48), w, 1)
			for i in 6:
				m.box(v(-0.26 + (i % 2) * 0.52, 0.18 + (i / 2) * 0.29, 0.245), v(0.48, 0.25, 0.02), w.lightened(0.09), 1)
				m.ball(v(-0.26 + (i % 2) * 0.52, 0.18 + (i / 2) * 0.29, 0.27), v(0.025, 0.025, 0.02), Color("c8a85a"))
			if o.has("lamp"):
				m.cyl(v(0.35, 0.94, 0), 0.05, 0.04, 0.2, Color("a87a8a"))
				m.cyl(v(0.35, 1.12, 0), 0.14, 0.08, 0.18, Color("ffd9a0"), 0, 0.9)
				m.light(v(0.35, 1.3, 0.1), Color("ffc890"), 0.9, 4.0)
			m.box(v(-0.25, 1.06, -0.05), v(0.2, 0.24, 0.03), Color("c8a85a"))
			m.box(v(-0.25, 1.06, -0.03), v(0.15, 0.19, 0.01), Color("8fa8a0"))
		"plant":
			m.size = v(0.5, 1.0, 0.5)
			m.cyl(v(0, 0, 0), 0.14, 0.2, 0.32, Color("a5603f"))
			for i in 9:
				var a := i * 2.4
				m.at(v(cos(a) * 0.08, 0.34, sin(a) * 0.08), v(0, -rad_to_deg(a), 25 + (i % 3) * 14)).soft(v(0, 0.3, 0), v(0.12, 0.62, 0.04), 0.05, Color("4f7a43").lightened((i % 3) * 0.07)).at()
		"picture":
			m.size = v(0.5, 2.0, 0.05)
			m.box(v(0, 1.55, 0), v(o.get("w", 0.5), o.get("h", 0.42), 0.03), Color("7a5a32"))
			m.box(v(0, 1.55, 0.012), v(o.get("w", 0.5) - 0.08, o.get("h", 0.42) - 0.08, 0.02), col if has else Color("8c9c8a"))
			m.ball(v(0, 1.54, 0.022), v(0.07, 0.09, 0.01), Color("d8b090"))
			m.box(v(0, 1.42, 0.022), v(0.18, 0.08, 0.01), Color("6a4a5a"))
		"clock":
			m.size = v(0.4, 2.2, 0.05)
			m.at(v(0, 1.8, 0), v(90, 0, 0)).cyl(v(0, 0, 0), 0.19, 0.19, 0.04, DARK).cyl(v(0, 0.02, 0), 0.16, 0.16, 0.03, WHITE).at()
			m.bar(v(0, 1.8, 0.055), v(0, 1.92, 0.055), 0.01, BLACK)
			m.bar(v(0, 1.8, 0.055), v(0.08, 1.76, 0.055), 0.01, BLACK)
		"stairs_up":
			m.size = v(1.2, 2.6, 2.4)
			for i in 9:
				m.box(v(0, 0.14 + i * 0.145, 1.07 - i * 0.265), v(1.16, 0.28 + i * 0.29, 0.265), (PINE if not has else col).darkened(0.1 + 0.05 * (i % 2)), 1)
			m.bar(v(0.56, 1.0, 1.2), v(0.56, 3.0, -1.1), 0.03, DARK)
			for i in 3:
				m.bar(v(0.56, 0.2 + i * 0.95, 1.1 - i * 0.9), v(0.56, 1.05 + i * 0.82, 1.1 - i * 0.9), 0.025, DARK)
		"stairs_down":
			m.size = v(1.2, 0.3, 2.0)
			m.box(v(0, 0.012, 0), v(1.2, 0.02, 2.0), Color("0c0a0a"))
			for i in 6:
				m.box(v(0, 0.02, 0.85 - i * 0.3), v(1.1, 0.02, 0.24), PINE.darkened(0.15 + i * 0.13), 1)
			for x: float in [-0.6, 0.6]:
				m.bar(v(x, 0, 0.95), v(x, 0.9, 0.95), 0.03, DARK)
				m.bar(v(x, 0.9, 0.95), v(x, 0.9, -0.95), 0.03, DARK)
				m.bar(v(x, 0, -0.95), v(x, 0.9, -0.95), 0.03, DARK)
			m.bar(v(-0.6, 0.9, -0.95), v(0.6, 0.9, -0.95), 0.03, DARK)
		"treadmill":
			m.size = v(0.8, 1.4, 1.6)
			m.box(v(0, 0.12, 0.05), v(0.7, 0.16, 1.5), BLACK)
			m.box(v(0, 0.21, 0.05), v(0.5, 0.02, 1.4), Color("4a4a50"), 15)
			for x: float in [-0.33, 0.33]:
				m.bar(v(x, 0.2, -0.6), v(x, 1.2, -0.7), 0.035, STEEL)
				m.bar(v(x, 1.1, -0.7), v(x, 1.05, -0.1), 0.03, STEEL)
			m.box(v(0, 1.25, -0.7), v(0.75, 0.25, 0.1), BLACK)
			m.soft(v(-0.33, 1.0, -0.35), v(0.14, 0.42, 0.5), 0.05, Color("5a6a86"), 15)
			m.soft(v(0.33, 0.95, -0.4), v(0.14, 0.5, 0.42), 0.05, Color("3a3d44"), 15)
			m.soft(v(0, 1.36, -0.7), v(0.5, 0.12, 0.24), 0.05, Color("8a4a42"), 15)
		"litter":
			m.size = v(0.6, 0.2, 0.45)
			m.box(v(0, 0.09, 0), v(0.6, 0.18, 0.44), Color("6d7f94"))
			m.box(v(0, 0.17, 0), v(0.52, 0.03, 0.36), Color("b8ae98"), 12)
		"cat":
			m.size = v(0.3, 0.3, 0.5)
			var f := col if has else Color("c58a4a")
			m.ball(v(0, 0.14, -0.02), v(0.15, 0.14, 0.24), f)
			m.ball(v(0, 0.24, 0.23), v(0.1, 0.095, 0.095), f.lightened(0.05))
			for x: float in [-0.055, 0.055]:
				m.cyl(v(x, 0.31, 0.22), 0.035, 0.0, 0.07, f, 0, 0, 5)
				m.ball(v(x * 0.7, 0.255, 0.32), v(0.014, 0.016, 0.01), Color("222222"))
			m.bar(v(0, 0.1, -0.22), v(0.2, 0.05, -0.1), 0.03, f.darkened(0.15))
			for i in 3:
				m.box(v(0, 0.27, -0.12 + i * 0.09), v(0.14, 0.02, 0.03), f.darkened(0.25))
		"phone":
			m.size = v(0.3, 1.6, 0.12)
			m.box(v(0, 1.4, 0), v(0.22, 0.32, 0.08), Color("c8b48a"))
			m.soft(v(-0.02, 1.4, 0.07), v(0.07, 0.3, 0.06), 0.03, Color("c8b48a").darkened(0.12))
			for i in 9:
				m.box(v(0.05 + (i % 3) * 0.025 - 0.0, 1.45 - (i / 3) * 0.03, 0.045), v(0.018, 0.02, 0.01), WHITE)
		"curtain":
			m.size = v(0, 0, 0)
			for x: float in [-0.42, 0.42]:
				for i in 3:
					m.cyl(v(x + (i - 1) * 0.07, 0.85, 0), 0.05, 0.035, 1.35, col if has else Color("a86a5a"), 15, 0, 6)
			m.bar(v(-0.6, 2.2, 0), v(0.6, 2.2, 0), 0.02, STEEL)
		"sheetghost": # spare bedding over furniture
			m.size = v(1.0, 0.9, 0.8)
			m.soft(v(0, 0.45, 0), v(1.0, 0.9, 0.8), 0.18, Color("c8c4b8"), 15)
		"workbench":
			m.size = v(1.8, 0.95, 0.75)
			m.box(v(0, 0.88, 0), v(1.8, 0.09, 0.75), PINE, 1)
			legs(m, 1.75, 0.7, 0.84, PINE.darkened(0.25), 0.05)
			m.box(v(0, 0.25, 0), v(1.6, 0.04, 0.55), PINE.darkened(0.2), 1)
			m.box(v(-0.5, 1.0, 0), v(0.4, 0.16, 0.24), RED)
			m.box(v(0.2, 0.94, 0.1), v(0.36, 0.03, 0.06), STEEL)
			m.box(v(0.6, 1.02, -0.1), v(0.3, 0.2, 0.3), Color("55606a"))
			m.cyl(v(0.1, 0.93, -0.2), 0.06, 0.06, 0.12, Color("c8a030"))
			m.box(v(0, 1.6, -0.36), v(1.7, 0.7, 0.03), Color("9a7a4a"), 12)
			for i in 6:
				m.box(v(-0.7 + i * 0.28, 1.6, -0.33), v(0.05, 0.36 - (i % 3) * 0.08, 0.03), STEEL if i % 2 else RED)
		_:
			Props2.build(kind, m, o)
