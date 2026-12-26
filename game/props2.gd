class_name Props2
## Props for the street, the town, the farm, the ship and the homeworld. Same rules as props.gd.

const WOOD := Props.WOOD
const DARK := Props.DARK
const PINE := Props.PINE
const STEEL := Props.STEEL
const BLACK := Props.BLACK
const WHITE := Props.WHITE
const RED := Props.RED
const GOO := Props.GOO
const LILAC := Props.LILAC
const SHELL := Props.SHELL
const TEAL := Props.TEAL


static func v(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func cow(m: Kit.Mesher, p: Vector3, turn := 0.0, hide := Color("d8d0c4")) -> void:
	var base := m.xf
	m.xf = base * Transform3D(Basis(Vector3.UP, deg_to_rad(turn)), p)
	m.soft(v(0, 0.92, 0), v(0.66, 0.72, 1.45), 0.26, hide, 18)
	for x: float in [-0.2, 0.2]:
		for z: float in [-0.5, 0.5]:
			m.box(v(x, 0.3, z), v(0.15, 0.62, 0.15), hide.darkened(0.12))
			m.box(v(x, 0.05, z), v(0.16, 0.1, 0.17), BLACK)
	m.soft(v(0, 1.25, 0.86), v(0.36, 0.4, 0.42), 0.13, hide, 18)
	m.soft(v(0, 1.16, 1.1), v(0.3, 0.24, 0.22), 0.09, Color("d8a49a"))
	for x: float in [-1.0, 1.0]:
		m.ball(v(x * 0.12, 1.33, 1.06), v(0.04, 0.045, 0.025), BLACK)
		m.ball(v(x * 0.27, 1.34, 0.82), v(0.12, 0.05, 0.07), hide.darkened(0.2))
		m.bar(v(x * 0.13, 1.42, 0.82), v(x * 0.19, 1.56, 0.84), 0.03, Color("c8b890"), 0, 0, 5, 0.01)
		m.ball(v(x * 0.06, 1.17, 1.21), v(0.02, 0.025, 0.01), Color("7a4a44"))
	m.ball(v(0, 0.55, -0.3), v(0.16, 0.12, 0.18), Color("d8a49a"))
	m.bar(v(0, 1.15, -0.72), v(0.05, 0.55, -0.82), 0.02, hide.darkened(0.2))
	m.xf = base


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> void:
	var col: Color = Color(o.get("c", "ffffff"))
	var has: bool = o.has("c")
	var tag: String = o.get("t", "")
	match kind:
		# ---------------------------------------------------------------- street
		"tree":
			var s: float = o.get("s", 1.0)
			var leaf := col if has else Color("55703a")
			m.size = v(0.6, 4.5, 0.6)
			m.bar(v(0, 0, 0), v(0.08, 2.2 * s, 0.03), 0.2 * s, DARK, 1, 0, 8, 0.12)
			m.bar(v(0.05, 1.5 * s, 0), v(0.75 * s, 2.5 * s, 0.2), 0.08, DARK, 1, 0, 5, 0.04)
			var rng := RandomNumberGenerator.new()
			rng.seed = int(o.get("n", 1))
			for i in 8:
				var a := i * 2.4
				var r := (0.35 + rng.randf() * 0.55) * s
				m.ball(v(cos(a) * r, (2.7 + rng.randf() * 1.3) * s, sin(a) * r), v(1, 0.8, 1) * (0.6 + rng.randf() * 0.35) * s, leaf.lightened(rng.randf() * 0.1).darkened(rng.randf() * 0.14), 29, 0, 5, 9)
		"pine":
			var s: float = o.get("s", 1.0)
			m.size = v(0.5, 5, 0.5)
			m.cyl(v(0, 0, 0), 0.14, 0.1, 0.8, DARK, 1)
			for i in 4:
				m.cyl(v(0, (0.6 + i * 0.85) * s, 0), (1.05 - i * 0.21) * s, 0.08, 1.3 * s, Color("3c5638").lightened(i * 0.03), 29, 0, 9)
		"bush":
			m.size = v(0.8, 0.8, 0.8)
			var leaf := col if has else Color("4c6a38")
			for i in 5:
				m.ball(v(cos(i * 1.4) * 0.24, 0.34 + (i % 2) * 0.12, sin(i * 1.4) * 0.24), v(0.33, 0.32, 0.33), leaf.lightened(i * 0.02), 29, 0, 5, 8)
			if o.has("flowers"):
				for i in 9:
					m.ball(v(cos(i * 2.1) * 0.36, 0.45 + (i % 3) * 0.13, sin(i * 2.1) * 0.36), v(0.05, 0.05, 0.05), Color(o["flowers"]), 0, 0.1, 4, 6)
		"hedge":
			m.size = v(1.0, 1.0, 0.6)
			m.soft(v(0, 0.5, 0), v(1.04, 1.0, 0.6), 0.12, Color("45613a"), 6)
		"picket":
			m.size = v(1.0, 0.9, 0.12)
			var w := col if has else WHITE
			for i in 4:
				m.box(v(-0.375 + i * 0.25, 0.42, 0), v(0.12, 0.84, 0.03), w)
				m.cyl(v(-0.375 + i * 0.25, 0.84, 0), 0.06, 0.0, 0.1, w, 0, 0, 4)
			for y: float in [0.25, 0.65]:
				m.box(v(0, y, -0.03), v(1.0, 0.07, 0.03), w.darkened(0.1))
		"rail":
			m.size = v(2.0, 1.0, 0.15)
			for x: float in [-1.0, 0.0]:
				m.box(v(x, 0.5, 0), v(0.12, 1.05, 0.12), WOOD.darkened(0.15), 1)
			for y: float in [0.4, 0.82]:
				m.box(v(0, y, 0.05), v(2.0, 0.11, 0.05), WOOD, 1)
		"chainlink":
			m.size = v(1.0, 1.6, 0.1)
			m.bar(v(-0.5, 0, 0), v(-0.5, 1.6, 0), 0.03, STEEL)
			m.bar(v(-0.5, 1.58, 0), v(0.5, 1.58, 0), 0.02, STEEL)
			for i in 7:
				m.bar(v(-0.5 + i * 0.15, 0.05, 0), v(-0.35 + i * 0.15, 1.55, 0), 0.007, STEEL, 0, 0, 3)
				m.bar(v(-0.35 + i * 0.15, 0.05, 0), v(-0.5 + i * 0.15, 1.55, 0), 0.007, STEEL, 0, 0, 3)
		"mailbox":
			m.size = v(0.25, 1.2, 0.45)
			m.box(v(0, 0.5, 0), v(0.09, 1.0, 0.09), WOOD)
			m.soft(v(0, 1.12, 0), v(0.24, 0.26, 0.48), 0.08, col if has else Color("50687c"))
			m.box(v(0.14, 1.18, 0.08), v(0.02, 0.18, 0.05), RED)
		"lamppost":
			m.size = v(0.25, 4.2, 0.25)
			m.cyl(v(0, 0, 0), 0.12, 0.09, 0.4, Color("4a5054"))
			m.bar(v(0, 0.3, 0), v(0, 4.0, 0), 0.055, Color("4a5054"))
			m.bar(v(0, 4.0, 0), v(0, 4.2, 0.9), 0.045, Color("4a5054"))
			m.box(v(0, 4.16, 1.0), v(0.2, 0.1, 0.5), Color("4a5054"))
			m.box(v(0, 4.1, 1.0), v(0.23, 0.05, 0.53), Color("ffd89a"), 30, 1.5)
			m.light(v(0, 3.6, 1.1), Color("ffbf70"), 2.6, 8.5)
		"pole":
			m.size = v(0.3, 7, 0.3)
			m.bar(v(0, 0, 0), v(0, 6.6, 0), 0.13, WOOD.darkened(0.25), 1, 0, 7, 0.1)
			m.box(v(0, 6.1, 0), v(2.0, 0.13, 0.13), WOOD.darkened(0.25), 1)
			m.cyl(v(0.3, 5.0, 0.1), 0.18, 0.18, 0.6, STEEL)
			for x: float in [-0.9, -0.4, 0.4, 0.9]:
				m.cyl(v(x, 6.15, 0), 0.04, 0.05, 0.14, Color("6f94a0"))
			if tag != "":
				m.box(v(0, 1.5, 0.14), v(0.36, 0.46, 0.01), WHITE)
				m.say(v(0, 1.52, 0.15), v(0, 0, 0), tag, 0.085, BLACK, "hand")
		"car":
			m.size = v(1.8, 1.45, 4.1)
			var w := col if has else Color("7a3b38")
			m.soft(v(0, 0.58, 0), v(1.76, 0.62, 4.1), 0.16, w)
			m.soft(v(0, 1.08, -0.25), v(1.5, 0.62, 2.1), 0.2, w.lightened(0.04))
			for x: float in [-1.0, 1.0]:
				m.box(v(x * 0.755, 1.1, -0.25), v(0.01, 0.34, 1.7), Color("26333c"))
				m.box(v(x * 0.76, 1.1, -0.25), v(0.012, 0.36, 0.07), w)
				for z: float in [-1.25, 1.3]:
					m.at(v(x * 0.8, 0.32, z), v(0, 0, 90)).cyl(v(0, -0.11, 0), 0.32, 0.32, 0.22, BLACK).cyl(v(0, -0.12, 0), 0.17, 0.17, 0.24, STEEL).at()
				m.box(v(x * 0.62, 0.64, 2.05), v(0.34, 0.16, 0.03), Color("e8e2c0"), 0, 0.2)
				m.box(v(x * 0.66, 0.66, -2.05), v(0.28, 0.16, 0.03), Color("a02a24"))
			m.at(v(0, 1.1, 0.83), v(-32, 0, 0)).box(v(0, 0, 0), v(1.26, 0.5, 0.02), Color("26333c")).at()
			m.at(v(0, 1.1, -1.32), v(28, 0, 0)).box(v(0, 0, 0), v(1.26, 0.44, 0.02), Color("26333c")).at()
			m.box(v(0, 0.4, 2.07), v(1.6, 0.14, 0.06), STEEL)
			m.box(v(0, 0.4, -2.07), v(1.6, 0.14, 0.06), STEEL)
			if o.has("police"):
				m.box(v(-0.3, 1.44, -0.25), v(0.4, 0.12, 0.2), Color("d83a34"), 0, 0.6)
				m.box(v(0.3, 1.44, -0.25), v(0.4, 0.12, 0.2), Color("3a5ad8"), 0, 0.6)
				m.say(v(0.89, 0.68, 0), v(0, 90, 0), "SHERIFF", 0.26, BLACK)
			if tag != "":
				m.say(v(0, 0.62, -2.1), v(0, 180, 0), tag, 0.17, WHITE)
		"hydrant":
			m.size = v(0.35, 0.8, 0.35)
			m.cyl(v(0, 0, 0), 0.15, 0.13, 0.6, RED)
			m.ball(v(0, 0.62, 0), v(0.14, 0.13, 0.14), RED)
			m.bar(v(-0.2, 0.42, 0), v(0.2, 0.42, 0), 0.06, RED.darkened(0.15))
		"bin":
			m.size = v(0.55, 1.0, 0.55)
			var w := col if has else Color("5d6668")
			m.cyl(v(0, 0, 0), 0.24, 0.28, 0.8, w)
			m.cyl(v(0, 0.8, 0), 0.31, 0.27, 0.07, w.lightened(0.1))
			m.cyl(v(0, 0.87, 0), 0.27, 0.05, 0.1, w.lightened(0.1))
		"bags":
			m.size = v(0.9, 0.6, 0.7)
			for i in 3:
				m.ball(v(-0.24 + i * 0.25, 0.24, (i % 2) * 0.2 - 0.1), v(0.27, 0.27, 0.25), Color("2a2c30"))
				m.cyl(v(-0.24 + i * 0.25, 0.46, (i % 2) * 0.2 - 0.1), 0.05, 0.1, 0.13, Color("2a2c30"))
		"gnome":
			m.size = v(0.3, 0.7, 0.3)
			var hat := col if has else RED
			m.cyl(v(0, 0, 0), 0.15, 0.11, 0.28, Color("4a6a94"))
			m.ball(v(0, 0.33, 0.01), v(0.11, 0.1, 0.1), Color("e0ae90"))
			m.cyl(v(0, 0.13, 0.08), 0.02, 0.1, 0.17, WHITE, 0, 0, 7)
			m.cyl(v(0, 0.38, -0.01), 0.12, 0.0, 0.32, hat, 0, 0, 9)
			m.ball(v(0, 0.335, 0.115), v(0.03, 0.03, 0.03), Color("d88a78"))
			for x: float in [-0.05, 0.05]:
				m.ball(v(x, 0.38, 0.09), v(0.014, 0.016, 0.01), BLACK)
				m.ball(v(x * 1.4, 0.02, 0.09), v(0.05, 0.035, 0.08), BLACK)
			if o.has("tin"):
				m.cyl(v(0, 0.4, 0), 0.15, 0.05, 0.16, Color("d0d8dc"), 0, 0.1, 6)
		"birdbath":
			m.size = v(0.6, 0.9, 0.6)
			m.cyl(v(0, 0, 0), 0.18, 0.08, 0.7, Color("a8a69a"), 13)
			m.cyl(v(0, 0.68, 0), 0.14, 0.34, 0.12, Color("a8a69a"), 13)
			m.cyl(v(0, 0.78, 0), 0.29, 0.29, 0.03, Color("6f94a0"), 19)
		"flowerbed":
			m.size = v(0, 0, 0)
			m.box(v(0, 0.05, 0), v(o.get("w", 1.8), 0.1, 0.5), Color("5a4432"), 12)
			for i in int(float(o.get("w", 1.8)) * 7):
				var x := -float(o.get("w", 1.8)) / 2 + 0.1 + i / 7.0
				var z := sin(i * 5.1) * 0.16
				m.bar(v(x, 0.1, z), v(x, 0.28, z), 0.012, Color("4f7a43"), 0, 0, 4)
				m.ball(v(x, 0.31, z), v(0.055, 0.045, 0.055), Color(["d8707a", "e8c050", "b87ac0", "e8e0d0"][i % 4]), 0, 0.05, 4, 6)
		"bench":
			m.size = v(1.6, 0.85, 0.55)
			for i in 3:
				m.box(v(0, 0.45, -0.12 + i * 0.16), v(1.6, 0.04, 0.12), PINE, 1)
			for i in 2:
				m.box(v(0, 0.65 + i * 0.17, -0.24), v(1.6, 0.12, 0.04), PINE, 1)
			for x: float in [-0.65, 0.65]:
				m.box(v(x, 0.22, 0.0), v(0.06, 0.45, 0.45), Color("3c4245"))
				m.box(v(x, 0.65, -0.27), v(0.06, 0.45, 0.04), Color("3c4245"))
		"swing":
			m.size = v(2.6, 2.3, 1.4)
			for x: float in [-1.3, 1.3]:
				for z: float in [-0.7, 0.7]:
					m.bar(v(x, 0, z), v(x, 2.3, 0), 0.04, Color("5a88a0"))
			m.bar(v(-1.3, 2.3, 0), v(1.3, 2.3, 0), 0.045, Color("5a88a0"))
			for x: float in [-0.6, 0.6]:
				for dx: float in [-0.2, 0.2]:
					m.bar(v(x + dx, 2.3, 0), v(x + dx, 0.5, 0), 0.01, STEEL, 0, 0, 4)
				m.box(v(x, 0.5, 0), v(0.46, 0.04, 0.2), BLACK)
		"slide":
			m.size = v(0.8, 1.8, 2.6)
			m.quad(v(-0.3, 0.2, 1.3), v(0.3, 0.2, 1.3), v(0.3, 1.6, -0.6), v(-0.3, 1.6, -0.6), Color("c8b84a"))
			for x: float in [-0.32, 0.32]:
				m.bar(v(x, 0.3, 1.3), v(x, 1.72, -0.6), 0.04, RED)
				m.bar(v(x, 0, -1.2), v(x, 1.6, -0.6), 0.04, STEEL)
			for i in 5:
				m.bar(v(-0.32, 0.3 + i * 0.3, -1.1 + i * 0.11), v(0.32, 0.3 + i * 0.3, -1.1 + i * 0.11), 0.025, STEEL)
		"bbq":
			m.size = v(0.7, 1.0, 0.6)
			for i in 3:
				m.bar(v(cos(i * 2.1) * 0.3, 0, sin(i * 2.1) * 0.3), v(0, 0.6, 0), 0.02, STEEL)
			m.ball(v(0, 0.75, 0), v(0.33, 0.24, 0.33), BLACK)
			m.cyl(v(0, 0.98, 0), 0.04, 0.04, 0.06, WOOD)
		"lawnchair":
			m.size = v(0.65, 0.8, 0.7)
			for i in 4:
				m.box(v(0, 0.36, 0.24 - i * 0.14), v(0.55, 0.02, 0.1), Color("6fae8a") if i % 2 else WHITE)
				m.box(v(0, 0.46 + i * 0.13, -0.3 - i * 0.03), v(0.55, 0.1, 0.02), Color("6fae8a") if i % 2 else WHITE)
			for x: float in [-0.3, 0.3]:
				m.bar(v(x, 0, 0.3), v(x, 0.58, -0.2), 0.018, STEEL)
				m.bar(v(x, 0, -0.35), v(x, 0.58, 0.25), 0.018, STEEL)
		"mower":
			m.size = v(0.6, 1.0, 1.1)
			m.soft(v(0, 0.2, 0.2), v(0.56, 0.22, 0.7), 0.06, Color("4a7a3a"))
			m.cyl(v(0, 0.3, 0.2), 0.14, 0.12, 0.14, BLACK)
			for x: float in [-0.22, 0.22]:
				m.bar(v(x, 0.25, -0.1), v(x, 1.0, -0.6), 0.02, STEEL)
			m.bar(v(-0.22, 1.0, -0.6), v(0.22, 1.0, -0.6), 0.025, BLACK)
		"dish":
			m.size = v(1.2, 2.2, 1.2)
			m.cyl(v(0, 0, 0), 0.12, 0.08, 1.2, STEEL)
			m.at(v(0, 1.45, 0.1), v(50, 0, 0)).cyl(v(0, 0, 0), 0.25, 0.9, 0.25, Color("b8bcb8")).cyl(v(0, 0.24, 0), 0.85, 0.85, 0.01, Color("8f9694")).bar(v(0, 0.2, 0), v(0, 0.9, 0), 0.02, STEEL).ball(v(0, 0.92, 0), v(0.07, 0.07, 0.07), RED).at()
		"sign", "bigsign":
			var w: float = o.get("w", 1.4)
			var hh: float = o.get("h", 0.7)
			var y: float = o.get("y", 1.3)
			m.size = v(w * 0.8, y + hh, 0.2)
			for x: float in [-w * 0.38, w * 0.38]:
				m.box(v(x, y / 2, 0), v(0.09, y, 0.09), Color(o.get("post", "6a5238")))
			m.box(v(0, y + hh / 2, 0), v(w, hh, 0.08), col if has else Color("3d5a40"))
			m.box(v(0, y + hh / 2, 0.035), v(w - 0.1, hh - 0.1, 0.03), (col if has else Color("3d5a40")).lightened(0.06))
			var lines := tag.split("\n")
			var long := 0.1 # as big as they'll go: small letters turn to crumbs from up there
			for l: String in lines: long = maxf(long, Kit.bold.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x / 48.0)
			m.say(v(0, y + hh / 2, 0.06), v(0, 0, 0), tag, o.get("px", minf((w - 0.24) / long, (hh - 0.12) / lines.size() * 0.95)), Color(o.get("tc", "efe8d0")), o.get("f", "bold"))
		"board": # a shop's name, hung on a wall
			var w := maxf(o.get("w", 3.0), Kit.title.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x / 48.0 * float(o.get("px", 0.36)) + 0.35)
			m.size = v(0, 0, 0)
			var y: float = o.get("y", 2.35)
			m.box(v(0, y, 0.08), v(w, o.get("h", 0.6), 0.12), col if has else Color("3a4a5a"))
			m.say(v(0, y, 0.15), v(0, 0, 0), tag, o.get("px", 0.36), Color(o.get("tc", "f2e6c0")), o.get("f", "title"))
			if o.has("glow"):
				m.light(v(0, y - 0.2, 0.9), Color(o["glow"]), 1.3, 5.0)
		"stop":
			m.size = v(0.2, 2.4, 0.2)
			m.bar(v(0, 0, 0), v(0, 2.2, 0), 0.03, STEEL)
			m.at(v(0, 2.2, 0.04), v(90, 22.5, 0)).cyl(v(0, 0, 0), 0.34, 0.34, 0.03, Color("b8322a"), 0, 0, 8).at()
			m.say(v(0, 2.2, 0.08), v(0, 0, 0), "STOP", 0.24, WHITE)
		"shed":
			m.size = v(2.2, 2.4, 1.8)
			m.box(v(0, 0.95, 0), v(2.1, 1.9, 1.7), Color("7a6a50"), 17)
			m.box(v(0, 0.85, 0.86), v(0.9, 1.6, 0.04), Color("5a4a36"), 17)
			m.at(v(0, 0, 0)).gable(v(0, 1.88, 0), v(2.5, 0.7, 2.1), Color("5a5a5e"), 3, Color("7a6a50"), 17)
		"doghouse":
			m.size = v(0.9, 1.0, 1.0)
			m.box(v(0, 0.35, 0), v(0.8, 0.7, 0.9), RED, 9)
			m.box(v(0, 0.28, 0.455), v(0.36, 0.5, 0.01), BLACK)
			m.at(v(0, 0, 0), v(0, 90, 0)).gable(v(0, 0.7, 0), v(1.1, 0.4, 1.0), Color("4a4a4e"), 3, RED).at()
		"pump":
			m.size = v(0.7, 1.7, 0.5)
			m.box(v(0, 0.08, 0), v(0.9, 0.16, 0.7), Color("8a8a84"), 13)
			m.soft(v(0, 0.95, 0), v(0.62, 1.6, 0.42), 0.05, WHITE)
			m.box(v(0, 1.35, 0.215), v(0.44, 0.3, 0.02), Color("2a3a34"))
			m.box(v(0, 1.68, 0), v(0.64, 0.2, 0.44), RED)
			m.bar(v(0.33, 1.1, 0), v(0.42, 0.5, 0.15), 0.025, BLACK)
			m.bar(v(0.42, 0.5, 0.15), v(0.33, 0.9, 0.2), 0.025, BLACK)
		"vending":
			m.size = v(0.95, 1.9, 0.8)
			var w := col if has else Color("a8342e")
			m.box(v(0, 0.95, 0), v(0.95, 1.9, 0.76), w)
			m.box(v(-0.1, 1.1, 0.385), v(0.62, 1.3, 0.02), Color("d8e8e0"), 0, 0.7)
			for i in 12:
				m.cyl(v(-0.32 + (i % 4) * 0.15, 0.58 + (i / 4) * 0.4, 0.4), 0.045, 0.045, 0.16, Color.from_hsv(fmod(i * 0.29, 1.0), 0.6, 0.75), 0, 0.2, 6)
			m.box(v(0.35, 1.2, 0.39), v(0.12, 0.3, 0.02), BLACK)
			m.light(v(0, 1.2, 0.9), Color("cfe8ff"), 0.7, 3.0)
			if tag != "":
				m.say(v(0, 1.8, 0.4), v(0, 0, 0), tag, 0.14, WHITE)
		"newsbox":
			m.size = v(0.5, 1.1, 0.45)
			m.box(v(0, 0.7, 0), v(0.48, 0.75, 0.42), Color("3a6a8c"))
			m.box(v(0, 0.82, 0.215), v(0.36, 0.34, 0.01), WHITE)
			m.say(v(0, 0.9, 0.225), v(0, 0, 0), "PUDDING\nPOST", 0.08, BLACK)
			Props.legs(m, 0.4, 0.36, 0.33, BLACK)
		"watertower":
			m.size = v(3.4, 9, 3.4)
			for i in 4:
				var a := PI / 4 + i * PI / 2
				m.bar(v(cos(a) * 2.2, 0, sin(a) * 2.2), v(cos(a) * 1.3, 6.0, sin(a) * 1.3), 0.11, Color("7a8284"))
				var b := a + PI / 2
				for j in 2:
					var r0 := 2.2 - j * 0.35
					var r1 := 1.85 - j * 0.35
					m.bar(v(cos(a) * r0, j * 2.4 + 0.2, sin(a) * r0), v(cos(b) * r1, j * 2.4 + 2.4, sin(b) * r1), 0.035, Color("7a8284"))
			m.cyl(v(0, 0, 0), 0.25, 0.25, 6.0, Color("7a8284"))
			m.cyl(v(0, 5.9, 0), 2.35, 2.35, 0.12, Color("666c6e"))
			m.cyl(v(0, 6.0, 0), 1.9, 1.9, 2.3, Color("b7c6c2"), 9, 0, 20)
			m.cyl(v(0, 8.3, 0), 2.05, 0.1, 1.0, Color("a5503c"), 3, 0, 20)
			m.ball(v(0, 9.4, 0), v(0.1, 0.1, 0.1), Color("ff3a2a"), 0, 3.0)
			m.say(v(1.36, 7.2, 1.36), v(0, 45, 0), "PUDDING\nFALLS", 0.62, Color("3a4a54"), "title")
		"statue":
			m.size = v(1.4, 3.4, 1.4)
			m.box(v(0, 0.5, 0), v(1.4, 1.0, 1.4), Color("a09c90"), 13)
			m.box(v(0, 0.55, 0.71), v(0.9, 0.4, 0.02), Color("b08a4a"))
			m.say(v(0, 0.55, 0.73), v(0, 0, 0), "EZEKIEL PUDDING\n1811 - 1849\nHE WENT OVER THEM", 0.09, DARK)
			var b := Color("6f8f80")
			m.box(v(-0.13, 1.4, 0), v(0.2, 0.8, 0.24), b).box(v(0.13, 1.4, 0.1), v(0.2, 0.8, 0.24), b)
			m.soft(v(0, 2.1, 0), v(0.62, 0.8, 0.4), 0.12, b)
			m.ball(v(0, 2.72, 0.02), v(0.18, 0.22, 0.19), b)
			m.cyl(v(0, 2.84, 0), 0.32, 0.32, 0.03, b).cyl(v(0, 2.86, 0), 0.18, 0.16, 0.28, b)
			m.bar(v(0.32, 2.35, 0), v(0.55, 2.9, 0.35), 0.08, b)
			m.bar(v(-0.32, 2.35, 0), v(-0.3, 1.9, 0.35), 0.08, b)
			m.cyl(v(-0.2, 1.92, 0.42), 0.12, 0.19, 0.14, b)
		# ---------------------------------------------------------------- shops
		"stool":
			m.size = v(0.4, 0.75, 0.4)
			m.cyl(v(0, 0, 0), 0.17, 0.15, 0.04, STEEL)
			m.cyl(v(0, 0.04, 0), 0.03, 0.03, 0.62, STEEL)
			m.cyl(v(0, 0.65, 0), 0.19, 0.19, 0.1, col if has else RED)
		"booth":
			m.size = v(1.3, 1.1, 2.1)
			var w := col if has else Color("a04038")
			for z: float in [-0.8, 0.8]:
				m.soft(v(0, 0.24, z), v(1.3, 0.46, 0.5), 0.06, w, 15)
				m.soft(v(0, 0.7, z * 1.22), v(1.3, 0.9, 0.14), 0.06, w, 15)
			m.box(v(0, 0.74, 0), v(1.25, 0.05, 0.75), WHITE)
			m.cyl(v(-0.4, 0, 0), 0.05, 0.05, 0.72, STEEL)
			m.cyl(v(0.45, 0.77, 0), 0.04, 0.04, 0.15, RED).cyl(v(0.45, 0.77, 0.1), 0.04, 0.04, 0.13, Color("d8b040"))
		"bar": # a long shop counter
			var w: float = o.get("w", 2.0)
			m.size = v(w, 1.05, 0.7)
			var c1 := col if has else Color("a8463c")
			m.box(v(0, 0.5, 0), v(w, 1.0, 0.6), c1, int(o.get("p", 14)))
			m.box(v(0, 1.02, 0), v(w + 0.04, 0.06, 0.74), WHITE.darkened(0.05) if not o.has("wood") else WOOD, 0 if not o.has("wood") else 1)
			m.box(v(0, 0.85, 0.31), v(w, 0.05, 0.02), STEEL.lightened(0.2))
			if o.has("till"):
				m.box(v(w * 0.3, 1.16, 0), v(0.36, 0.2, 0.36), Color("4a4a46"))
				m.at(v(w * 0.3, 1.32, -0.05), v(-30, 0, 0)).box(v(0, 0, 0), v(0.3, 0.2, 0.05), Color("4a4a46")).box(v(0, 0.03, 0.03), v(0.2, 0.06, 0.01), GOO, 0, 1.0).at()
			if o.has("pie"):
				m.cyl(v(-w * 0.28, 1.05, 0), 0.04, 0.15, 0.12, WHITE)
				m.cyl(v(-w * 0.28, 1.17, 0), 0.17, 0.2, 0.08, Color("c08a4a"))
				m.ball(v(-w * 0.28, 1.22, 0), v(0.22, 0.16, 0.22), Color("d8ecec"))
		"jukebox":
			m.size = v(0.9, 1.6, 0.6)
			m.box(v(0, 0.6, 0), v(0.9, 1.2, 0.58), Color("7a3a2a"), 1)
			m.at(v(0, 1.2, 0), v(90, 0, 0)).cyl(v(0, -0.29, 0), 0.45, 0.45, 0.58, Color("7a3a2a")).at()
			for i in 3:
				var cc: Color = [Color("ff7a4a"), Color("ffd04a"), Color("6ad8ff")][i]
				m.at(v(0, 1.2, 0.29), v(90, 0, 0)).cyl(v(0, 0, 0), 0.42 - i * 0.07, 0.42 - i * 0.07, 0.02 + i * 0.01, cc, 0, 1.2, 14).at()
				for x: float in [-1.0, 1.0]:
					m.box(v(x * (0.38 - i * 0.07), 0.65, 0.3 + i * 0.005), v(0.07, 1.0, 0.02), cc, 0, 1.2)
			m.at(v(0, 1.2, 0.33), v(90, 0, 0)).cyl(v(0, 0, 0), 0.2, 0.2, 0.02, BLACK).at()
			m.light(v(0, 1.0, 0.8), Color("ffae6a"), 0.9, 3.5)
		"arcade":
			m.size = v(0.75, 1.8, 0.85)
			var w := col if has else Color("3a3a7a")
			m.box(v(0, 0.5, 0), v(0.75, 1.0, 0.8), w)
			m.box(v(0, 1.35, -0.15), v(0.75, 0.9, 0.5), w)
			m.at(v(0, 1.32, 0.12), v(-15, 0, 0)).box(v(0, 0, 0), v(0.6, 0.5, 0.03), Color("5ad8a0"), 0, 1.2).at()
			m.box(v(0, 1.72, 0.12), v(0.75, 0.2, 0.1), Color("ffd05a"), 0, 0.8)
			m.say(v(0, 1.72, 0.18), v(0, 0, 0), tag if tag != "" else "SPACE RACCOON", 0.09, BLACK)
			m.box(v(0, 1.0, 0.36), v(0.7, 0.07, 0.24), BLACK)
			m.ball(v(-0.18, 1.12, 0.36), v(0.04, 0.04, 0.04), RED)
			m.bar(v(-0.18, 1.02, 0.36), v(-0.18, 1.1, 0.36), 0.012, STEEL)
			m.light(v(0, 1.3, 0.7), Color("5ad8a0"), 0.5, 2.5)
		"lane":
			var len_: float = o.get("len", 9.0)
			m.size = v(0, 0, 0)
			m.box(v(0, 0.02, 0), v(1.1, 0.04, len_), Color("d8a868"), 1)
			for x: float in [-0.66, 0.66]:
				m.box(v(x, 0.015, 0), v(0.22, 0.02, len_), Color("4a4a4e"))
			for i in 5:
				m.box(v(-0.3 + i * 0.15, 0.045, len_ * 0.18 + absf(i - 2) * 0.14), v(0.05, 0.005, 0.16), DARK)
		"pins":
			m.size = v(1.4, 1.6, 1.2)
			m.box(v(0, 1.55, 0), v(1.5, 0.9, 0.9), col if has else Color("3a5a7a"))
			m.say(v(0, 1.55, 0.46), v(0, 0, 0), tag, 0.5, WHITE, "title")
			m.box(v(0, 0.55, -0.55), v(1.5, 1.1, 0.05), BLACK)
			for r in 4:
				for i in r + 1:
					var p := v((i - r / 2.0) * 0.26, 0.04, 0.3 - r * 0.2)
					m.cyl(p, 0.045, 0.065, 0.14, WHITE, 0, 0, 7).cyl(p + v(0, 0.14, 0), 0.065, 0.03, 0.13, WHITE, 0, 0, 7)
					m.cyl(p + v(0, 0.27, 0), 0.032, 0.032, 0.03, RED, 0, 0, 7).ball(p + v(0, 0.33, 0), v(0.04, 0.05, 0.04), WHITE, 0, 0, 4, 7)
		"ballrack":
			m.size = v(1.6, 0.9, 0.5)
			for y: float in [0.35, 0.72]:
				m.box(v(0, y - 0.12, 0), v(1.6, 0.05, 0.44), Color("5a5a62"))
				for i in 6:
					m.ball(v(-0.65 + i * 0.26, y + 0.02, 0), v(0.115, 0.115, 0.115), Color.from_hsv(fmod(i * 0.23 + y, 1.0), 0.55, 0.6))
			for x: float in [-0.78, 0.78]:
				m.box(v(x, 0.38, 0), v(0.05, 0.76, 0.44), Color("5a5a62"))
		"trophies":
			m.size = v(1.8, 1.9, 0.45)
			m.box(v(0, 0.95, -0.18), v(1.8, 1.9, 0.05), WOOD, 1)
			for y: float in [0.1, 0.7, 1.25, 1.85]:
				m.box(v(0, y, 0), v(1.8, 0.06, 0.42), WOOD, 1)
			var g := Color("d8b048")
			for r in 3:
				for i in 5:
					var p := v(-0.7 + i * 0.35, 0.13 + r * 0.58, 0.02)
					if (i + r) % 4 == 3:
						m.box(p + v(0, 0.16, 0), v(0.24, 0.3, 0.02), WHITE).box(p + v(0, 0.16, 0.012), v(0.18, 0.22, 0.01), Color("7a8a9a"))
					else:
						m.box(p + v(0, 0.04, 0), v(0.12, 0.08, 0.12), DARK).cyl(p + v(0, 0.08, 0), 0.02, 0.03, 0.1, g).cyl(p + v(0, 0.17, 0), 0.03, 0.09, 0.13 + (i % 2) * 0.07, g, 0, 0.1)
		"filing":
			m.size = v(0.5, 1.35, 0.6)
			var w := col if has else Color("7a8078")
			m.box(v(0, 0.67, 0), v(0.5, 1.34, 0.6), w)
			for i in 4:
				m.box(v(0, 0.2 + i * 0.32, 0.305), v(0.44, 0.28, 0.02), w.lightened(0.07))
				m.box(v(0, 0.24 + i * 0.32, 0.325), v(0.14, 0.03, 0.02), STEEL.lightened(0.2))
		"desk":
			m.size = v(1.6, 0.8, 0.8)
			var w := col if has else Color("8a7a5a")
			m.box(v(0, 0.75, 0), v(1.6, 0.06, 0.8), w, 1)
			for x: float in [-0.6, 0.6]:
				m.box(v(x, 0.37, 0), v(0.36, 0.74, 0.74), w.darkened(0.12), 1)
			m.box(v(-0.3, 0.8, 0.05), v(0.3, 0.04, 0.4), WHITE)
			m.box(v(0.35, 0.8, -0.1), v(0.28, 0.02, 0.36), Color("b8a878"))
			m.cyl(v(0.6, 0.78, 0.15), 0.045, 0.05, 0.1, Color("4a6a8a"))
		"cellbars":
			m.size = v(1.0, 2.2, 0.1)
			for i in 7:
				m.bar(v(-0.45 + i * 0.15, 0, 0), v(-0.45 + i * 0.15, 2.3, 0), 0.022, STEEL.darkened(0.2))
			for y: float in [0.1, 1.2, 2.25]:
				m.box(v(0, y, 0), v(1.0, 0.06, 0.05), STEEL.darkened(0.25))
		"copier":
			m.size = v(0.9, 1.05, 0.7)
			m.box(v(0, 0.5, 0), v(0.9, 1.0, 0.65), Color("b8b4a4"))
			m.box(v(0, 1.02, 0), v(0.92, 0.06, 0.67), Color("6a6a66"))
			m.box(v(0.5, 0.75, 0), v(0.22, 0.03, 0.4), WHITE)
			m.box(v(-0.25, 0.94, 0.335), v(0.24, 0.07, 0.01), GOO, 0, 0.9)
		"bigshelf": # a double sided aisle
			var w: float = o.get("w", 2.0)
			m.size = v(w, 1.7, 0.8)
			var w1 := col if has else Color("b4b2a8")
			m.box(v(0, 0.85, 0), v(w, 1.7, 0.06), w1)
			for y in 4:
				m.box(v(0, 0.12 + y * 0.42, 0), v(w, 0.04, 0.78), w1)
				if o.get("of", "") == "books":
					for z: float in [-0.25, 0.25]:
						Props.books(m, -w / 2 + 0.05, w / 2 - 0.05, 0.14 + y * 0.42, z, y * 3 + int(z * 8) + int(o.get("n", 1)), 0.33)
				else:
					for i in int(w / 0.2):
						for z: float in [-0.22, 0.22]:
							m.box(v(-w / 2 + 0.12 + i * 0.2, 0.14 + y * 0.42 + 0.12, z), v(0.15, 0.24 - ((i * y) % 3) * 0.05, 0.22), Color.from_hsv(fmod((i / 3) * 0.23 + y * 0.31 + float(o.get("n", 0)) * 0.13, 1.0), 0.48, 0.7))
		"cooler":
			m.size = v(2.0, 2.0, 0.7)
			m.box(v(0, 1.0, -0.1), v(2.0, 2.0, 0.55), Color("5a6468"))
			for i in 2:
				m.box(v(-0.48 + i * 0.96, 1.05, 0.19), v(0.88, 1.6, 0.02), Color("bfe0ea"), 0, 0.6)
				for j in 15:
					m.cyl(v(-0.8 + i * 0.96 + (j % 5) * 0.16, 0.4 + (j / 5) * 0.5, 0.21), 0.05, 0.05, 0.22, Color.from_hsv(fmod(j * 0.21 + i * 0.4, 1.0), 0.55, 0.75), 0, 0.2, 6)
			m.light(v(0, 1.3, 0.9), Color("cfeaff"), 0.8, 3.5)
		"pew":
			m.size = v(2.0, 0.9, 0.5)
			m.box(v(0, 0.44, 0.03), v(2.0, 0.06, 0.45), WOOD, 1)
			m.box(v(0, 0.7, -0.2), v(2.0, 0.5, 0.05), WOOD, 1)
		# ---------------------------------------------------------------- farm
		"cow":
			m.size = v(0.8, 1.5, 1.8)
			cow(m, v(0, 0, 0), 0.0, col if has else Color("d8d0c4"))
			if tag != "":
				m.box(v(0.27, 1.22, 0.84), v(0.02, 0.1, 0.12), Color("e8b83a"))
		"cowstack":
			m.size = v(1.2, 5, 1.8)
			for i in int(o.get("n", 3)):
				cow(m, v(sin(i * 2.0) * 0.08, i * 1.24, 0), i * 24.0 - 12, [Color("d8d0c4"), Color("c09a78"), Color("d8d0c4"), Color("e0dcd4")][i % 4])
		"hay":
			m.size = v(1.4, 1.3, 1.2)
			m.at(v(0, 0.65, 0), v(0, 0, 90)).cyl(v(0, -0.6, 0), 0.65, 0.65, 1.2, Color("c8a452"), 6, 0, 14).at()
		"baleblock":
			m.size = v(1.1, 1.0, 1.1)
			for i in 3:
				m.box(v((i % 2) * 0.04, 0.17 + i * 0.33, 0), v(1.05, 0.32, 1.0 - i * 0.05), Color("c8a452").darkened(i * 0.03), 6)
		"tractor":
			m.size = v(1.8, 1.9, 3.0)
			var g := col if has else Color("4a7a3a")
			m.soft(v(0, 0.95, 0.6), v(0.75, 0.62, 1.7), 0.1, g)
			m.box(v(0, 0.75, -0.6), v(0.8, 0.5, 0.9), g)
			m.soft(v(0, 1.15, -0.65), v(0.5, 0.12, 0.45), 0.05, BLACK)
			m.box(v(0, 1.4, -0.88), v(0.5, 0.45, 0.08), BLACK)
			m.bar(v(0.18, 1.2, 0.9), v(0.18, 1.95, 0.9), 0.04, BLACK)
			m.bar(v(0, 1.1, -0.1), v(0, 1.45, -0.25), 0.025, BLACK)
			for x: float in [-1.0, 1.0]:
				m.at(v(x * 0.68, 0.72, -0.7), v(0, 0, 90)).cyl(v(0, -0.17, 0), 0.72, 0.72, 0.34, BLACK, 0, 0, 16).cyl(v(0, -0.18, 0), 0.36, 0.36, 0.36, Color("d8b83a")).at()
				m.at(v(x * 0.55, 0.4, 1.1), v(0, 0, 90)).cyl(v(0, -0.12, 0), 0.4, 0.4, 0.24, BLACK).cyl(v(0, -0.13, 0), 0.2, 0.2, 0.26, Color("d8b83a")).at()
		"scarecrow":
			m.size = v(0.4, 2.0, 0.4)
			m.bar(v(0, 0, 0), v(0, 1.9, 0), 0.04, WOOD)
			m.bar(v(-0.75, 1.4, 0), v(0.75, 1.4, 0), 0.035, WOOD)
			m.soft(v(0, 1.2, 0), v(0.5, 0.7, 0.26), 0.1, Color("8a4a3a"), 16)
			for x: float in [-0.5, 0.5]:
				m.soft(v(x, 1.4, 0), v(0.5, 0.18, 0.18), 0.07, Color("8a4a3a"), 16)
				m.ball(v(x * 1.55, 1.38, 0), v(0.09, 0.06, 0.06), Color("d8b860"))
			m.ball(v(0, 1.76, 0), v(0.17, 0.2, 0.17), Color("c8ac78"), 15)
			m.cyl(v(0, 1.88, 0), 0.34, 0.32, 0.03, Color("a88a4a")).cyl(v(0, 1.9, 0), 0.18, 0.06, 0.24, Color("a88a4a"))
			for x: float in [-0.06, 0.06]:
				m.box(v(x, 1.79, 0.16), v(0.04, 0.04, 0.02), BLACK)
		"corn":
			m.size = v(0, 0, 0)
			for i in 4:
				var p := v(-0.25 + (i % 2) * 0.5, 0, -0.25 + (i / 2) * 0.5) + v(sin(i * 9.1 + float(o.get("n", 0))) * 0.1, 0, cos(i * 7.3 + float(o.get("n", 0))) * 0.1)
				var tall := 1.7 + sin(i * 3.3 + float(o.get("n", 0)) * 2.0) * 0.2
				m.bar(p, p + v(0.03, tall, 0), 0.02, Color("7a9a4a"), 0, 0, 4)
				for j in 5:
					m.at(p + v(0, 0.3 + j * 0.28, 0), v(0, j * 137 + i * 40, 0)).quad(v(0, 0, -0.04), v(0, 0, 0.04), v(0.34, 0.24, 0.02), v(0.34, 0.24, -0.02), Color("6a8c3c").lightened(j * 0.03)).quad(v(0, 0, 0.04), v(0, 0, -0.04), v(0.34, 0.24, -0.02), v(0.34, 0.24, 0.02), Color("6a8c3c").lightened(j * 0.03)).at()
				m.bar(p + v(0.03, tall, 0), p + v(0.03, tall + 0.2, 0), 0.03, Color("c8b060"), 0, 0, 4, 0.005)
				m.ball(p + v(0.06, 1.0, 0.03), v(0.045, 0.13, 0.045), Color("d8b848"), 0, 0, 4, 6)
		"silo":
			m.size = v(2.8, 7, 2.8)
			m.cyl(v(0, 0, 0), 1.4, 1.4, 5.6, Color("a8aca8"), 9, 0, 18)
			m.ball(v(0, 5.6, 0), v(1.42, 1.0, 1.42), Color("8a4a40"), 0, 0, 6, 18)
			m.bar(v(1.0, 0, 1.0), v(1.0, 5.8, 1.0), 0.03, STEEL)
		"windmill":
			m.size = v(1.6, 7, 1.6)
			for i in 4:
				var a := PI / 4 + i * PI / 2
				m.bar(v(cos(a) * 1.0, 0, sin(a) * 1.0), v(cos(a) * 0.15, 5.5, sin(a) * 0.15), 0.05, WOOD, 1)
			for i in 10:
				var a := TAU * i / 10
				m.at(v(0, 5.7, 0.35), v(0, 0, rad_to_deg(a))).box(v(0, 0.75, 0), v(0.24, 1.0, 0.03), WHITE).at()
			m.ball(v(0, 5.7, 0.3), v(0.13, 0.13, 0.13), RED)
		"trough":
			m.size = v(1.8, 0.5, 0.6)
			m.box(v(0, 0.25, 0), v(1.8, 0.5, 0.6), STEEL)
			m.box(v(0, 0.49, 0), v(1.65, 0.03, 0.46), Color("5a828a"), 19)
		"tuft":
			m.size = v(0, 0, 0)
			for i in 6:
				var a := i * 1.05
				m.bar(v(cos(a) * 0.06, 0, sin(a) * 0.06), v(cos(a) * 0.17, 0.2 + (i % 3) * 0.06, sin(a) * 0.17), 0.018, (col if has else Color("6f8a46")).lightened((i % 3) * 0.05), 26, 0, 3, 0.002)
		_:
			Props4.build(kind, m, o)
