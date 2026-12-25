class_name FavorProps
extends Dreamy4
## What goes missing round town, and what's left where it was.

const STEEL := Color("a8b0b8")


## What's put out for a thief who can only count to one.
static func bait(m: Kit.Mesher, p: Vector3, which: int) -> void:
	match which % 3:
		0: # a muffin
			m.cyl(p, 0.09, 0.13, 0.13, Color("d8b080"), 15, 0, 10).ball(p + v(0, 0.15, 0), v(0.16, 0.11, 0.16), Color("a8683a"), 12, 0.05)
			for i in 5: m.ball(p + v(cos(i * 2.4) * 0.09, 0.22 - i % 2 * 0.02, sin(i * 2.4) * 0.09), v(0.025, 0.025, 0.025), Color("4a3a80"))
		1: # a duck
			m.ball(p + v(0, 0.1, 0), v(0.16, 0.11, 0.13), Color("ffd03a"), 0, 0.12).ball(p + v(0.09, 0.25, 0), v(0.09, 0.09, 0.09), Color("ffd03a"), 0, 0.12)
			m.ball(p + v(0.19, 0.23, 0), v(0.06, 0.025, 0.045), Color("ff8a2a"), 0, 0.1).ball(p + v(-0.15, 0.16, 0), v(0.05, 0.04, 0.05), Color("ffd03a"), 0, 0.12)
			for z: float in [-0.045, 0.045]: m.ball(p + v(0.16, 0.27, z), v(0.016, 0.02, 0.016), INKY)
		_: # a candle
			m.cyl(p, 0.12, 0.12, 0.03, Color("c8a040"), 0, 0.05, 12).cyl(p + v(0, 0.03, 0), 0.055, 0.05, 0.3, Color("fff0e0"), 0, 0.15, 10).ball(p + v(0, 0.4, 0), v(0.03, 0.06, 0.03), Color("ffc860"), 0, 2.4)


static func shaker(m: Kit.Mesher, p: Vector3, c: Color, t: String) -> void:
	m.cyl(p, 0.09, 0.07, 0.2, c, 0, 0.08, 10).cyl(p + v(0, 0.2, 0), 0.075, 0.06, 0.05, Color("b0b8c0"), 0, 0.1, 10).ball(p + v(0, 0.25, 0), v(0.06, 0.03, 0.06), Color("c8d0d8"), 0, 0.1)
	m.say(p + v(0, 0.11, 0.095), v(0, 0, 0), t, 0.13, INKY if t == "S" else WHITE)


static func glove(m: Kit.Mesher, p: Vector3, side: float) -> void:
	var c := Color("c89a50")
	m.soft(p + v(0, 0.05, 0), v(0.2, 0.08, 0.22), 0.035, c, 15).box(p + v(0, 0.05, 0.15), v(0.21, 0.09, 0.09), Color("9a4a3a"), 15)
	for i in 4: m.bar(p + v(-0.075 + i * 0.05, 0.05, -0.1), p + v(-0.085 + i * 0.057, 0.045, -0.23 + absf(i - 1.5) * 0.02), 0.026, c, 15)
	m.bar(p + v(side * 0.09, 0.05, 0.02), p + v(side * 0.18, 0.045, -0.07), 0.028, c, 15)


static func mint(m: Kit.Mesher, p: Vector3, r: float) -> void:
	m.soft(p + v(0, r * 0.28, 0), v(r * 2.0, r * 0.55, r * 2.0), r * 0.26, Color("c8ffe4"), 0, 0.35, 8, 20)
	for i in 6: m.at(p + v(0, r * 0.52, 0), v(0, i * 60, 0)).ball(v(r * 0.55, 0, 0), v(r * 0.3, r * 0.07, r * 0.07), WHITE, 0, 0.4).at()


static func teeth(m: Kit.Mesher, p: Vector3, k: float, gum: Color) -> void:
	for up: float in [0.0, 1.0]:
		m.soft(p + v(0, (0.035 + up * 0.13) * k, 0), v(0.2, 0.06, 0.16) * k, 0.025 * k, gum, 0, 0.15)
		for i in 5: m.box(p + v((-0.07 + i * 0.035) * k, (0.07 + up * 0.055) * k, 0.07 * k), v(0.031, 0.05, 0.025) * k, WHITE, 0, 0.3)
	m.bar(p + v(0.1, 0.09, -0.02) * k, p + v(0.17, 0.12, -0.02) * k, 0.012 * k, STEEL).ball(p + v(0.19, 0.13, -0.02) * k, v(0.035, 0.045, 0.012) * k, STEEL, 0, 0.2)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("f_"): return false
	var n := int(o.get("n", 0))
	m.size = v(0.4, 0.4, 0.4)
	match kind:
		"f_place": # a room for one, without the room
			m.size = v(1.5, 0.5, 0.9)
			var two: bool = o.get("two", false)
			m.soft(v(0, 0.045, 0), v(1.6, 0.09, 0.9), 0.04, Color("f4f0e4"), 15, 0.06).box(v(0, 0.092, 0.3), v(1.56, 0.012, 0.07), Color("3aa090"), 0, 0.1).box(v(0, 0.092, -0.3), v(1.56, 0.012, 0.07), Color("3aa090"), 0, 0.1)
			m.at(v(-0.52, 0.1, -0.05), v(0, 0, 0)).soft(v(0, 0.06, 0), v(0.42, 0.13, 0.5), 0.05, WHITE, 15, 0.12).box(v(0, 0.13, 0.14), v(0.4, 0.02, 0.2), Color("8ab8e0"), 15, 0.1).at()
			shaker(m, v(-0.14, 0.09, -0.14), Color("4a4040"), "P")
			glove(m, v(0.16, 0.09, -0.12), 1.0)
			m.bar(v(-0.16, 0.11, 0.12), v(0.05, 0.11, 0.2), 0.012, STEEL, 0, 0.3).ball(v(0.05, 0.11, 0.2), v(0.03, 0.03, 0.03), Color("e84a3a"), 0, 0.3)
			bait(m, v(0.5, 0.09, 0.08), n)
			if two:
				shaker(m, v(-0.14, 0.09, 0.06), Color("f0f0ea"), "S")
				glove(m, v(0.16, 0.09, 0.16), -1.0)
				m.bar(v(-0.18, 0.11, 0.2), v(0.03, 0.11, 0.28), 0.012, STEEL, 0, 0.3).ball(v(0.03, 0.11, 0.28), v(0.03, 0.03, 0.03), Color("3a7ae8"), 0, 0.3)
				bait(m, v(0.5, 0.09, 0.3 if n % 3 != 1 else -0.18), n)
			m.at(v(0.12, 0.09, -0.36), v(-14, 0, 0)).box(v(0, 0.17, 0), v(0.44, 0.3, 0.015), Color("fff6dc"), 0, 0.2).say(v(0, 0.17, 0.012), v(0, 0, 0), o.get("card", "FOR: 1"), 0.11 if String(o.get("card", "")).length() < 9 else 0.068, Color("3a3060"), "hand").at()
			m.light(v(0, 1.0, 0.6), Color("ffe0b0"), 0.7, 3.0)
		"f_bait": # two of them, on a box
			m.size = v(0.8, 0.6, 0.5)
			m.box(v(0, 0.16, 0), v(0.8, 0.32, 0.5), Color("a8743e"), 9)
			if n >= 0: bait(m, v(-0.2, 0.32, 0), n)
			if o.get("left", 2) == 2: bait(m, v(0.2, 0.32, 0), n)
			else:
				m.box(v(0.2, 0.325, 0), v(0.26, 0.012, 0.26), WHITE, 15, 0.1)
				mint(m, v(0.2, 0.33, 0), 0.07)
		"f_teeth": # his, hers, and a glass. n: 0 is the one in the glass and the other one calling, 1 is both of them in it, 2 is out for the evening
			m.size = v(0.7, 0.7, 0.5)
			m.cyl(v(0, 0, 0), 0.03, 0.03, 0.42, Color("6a4a34")).cyl(v(0, 0.42, 0), 0.36, 0.36, 0.05, Color("8a6242"), 1, 0, 16)
			if n != 2:
				m.cyl(v(-0.12, 0.47, 0), 0.13, 0.15, 0.3, Color("b8e4f4"), 0, 0.3, 14)
				teeth(m, v(-0.12, 0.6, 0.08), 0.8, Color("ff9ab0"))
				teeth(m, v(0.2, 0.47, 0.04) if n == 0 else v(-0.08, 0.74, 0.02), 1.0, Color("e8607a"))
				if n == 0: m.bar(v(0.2, 0.55, 0.12), v(0.3, 0.8, 0.12), 0.012, Color("4f8a52")).ball(v(0.31, 0.84, 0.12), v(0.07, 0.06, 0.07), Color("ffd84a"), 0, 0.3)
			else:
				teeth(m, v(-0.15, 0.47, 0), 1.1, Color("ff9ab0")); teeth(m, v(0.17, 0.47, 0), 1.1, Color("e8607a"))
			m.light(v(0, 1.0, 0.4), Color("ffe0c0"), 0.7, 3.0)
		"f_bite": # 0 a flower, 1 a lemon, 2 a toothbrush
			m.size = v(0.4, 0.3, 0.4)
			match n % 3:
				0:
					m.bar(v(-0.3, 0.03, 0), v(0.12, 0.05, 0.05), 0.022, Color("4f8a52"))
					for i in 6: m.ball(v(0.2 + cos(i * TAU / 6) * 0.1, 0.09, 0.06 + sin(i * TAU / 6) * 0.1), v(0.075, 0.04, 0.075), Color("ff8ab0"), 0, 0.3)
					m.ball(v(0.2, 0.12, 0.06), v(0.06, 0.05, 0.06), Color("ffd84a"), 0, 0.4)
				1: m.ball(v(0, 0.16, 0), v(0.22, 0.16, 0.16), Color("ffe23a"), 0, 0.35).ball(v(0.23, 0.16, 0), v(0.05, 0.04, 0.04), Color("ffe23a"), 0, 0.3).ball(v(0.03, 0.27, 0.07), v(0.08, 0.06, 0.07), Color("fff8c0"), 0, 0.4)
				_: m.bar(v(-0.32, 0.06, 0), v(0.22, 0.06, 0), 0.03, Color("3ab0c8"), 0, 0.3).box(v(0.3, 0.12, 0), v(0.18, 0.12, 0.08), WHITE, 15, 0.4).ball(v(0.3, 0.2, 0), v(0.1, 0.05, 0.05), Color("9affe0"), 0, 0.5)
		"f_camera":
			m.size = v(0.5, 0.4, 0.3)
			m.soft(v(0, 0.17, 0), v(0.5, 0.3, 0.2), 0.05, Color("2a2a34")).box(v(0, 0.17, 0), v(0.51, 0.13, 0.205), Color("8a5a3a"), 15).cyl(v(0.12, 0.31, 0), 0.03, 0.03, 0.04, Color("e84a3a"), 0, 0.3)
			m.at(v(0, 0.17, 0.1), v(90, 0, 0)).cyl(v(0, 0, 0), 0.11, 0.1, 0.12, STEEL, 0, 0.1).cyl(v(0, 0.12, 0), 0.08, 0.08, 0.01, Color("4a7ac0"), 0, 0.5).at().box(v(-0.16, 0.36, 0), v(0.12, 0.08, 0.1), Color("fff8e0"), 0, 0.5)
		"f_slipper": # n: 0 both, 1 is Lefty, 2 is Righty
			m.size = v(0.5, 0.3, 0.6)
			for side: float in [-1.0, 1.0]:
				if n == 1 and side > 0.0 or n == 2 and side < 0.0: continue
				var x := side * 0.17 if n == 0 else 0.0
				m.at(v(x, 0, 0), v(0, side * -7.0, 0)).soft(v(0, 0.05, 0), v(0.24, 0.1, 0.56), 0.045, Color("d86a98"), 15).ball(v(0, 0.13, 0.13), v(0.13, 0.12, 0.16), Color("ff8ab8"), 15, 0.1).ball(v(0, 0.27, 0.17), v(0.06, 0.06, 0.06), WHITE, 15, 0.3).at()
		"f_pillows": # eleven of them, on easy terms
			m.size = v(2.0, 0.9, 1.4)
			for i in 11: m.at(v(-0.62 + (i % 3) * 0.62 + (i / 3) * 0.05, 0.16 + (i / 6) * 0.26, -0.35 + (i % 2) * 0.62), v(0, i * 37 % 40 - 20, i * 23 % 16 - 8)).soft(v(0, 0, 0), v(0.78, 0.26, 0.56), 0.12, [WHITE, Color("d8e8ff"), Color("ffe8ec")][i % 3], 15, 0.08).at()
		"f_plate": # what she thought of the mailbox, in brass. A card's been tucked in behind it
			m.size = v(0.3, 0.3, 0.1)
			m.box(v(0, 0.42, 0), v(0.46, 0.3, 0.03), Color("d8a840"), 0, 0.15).say(v(0, 0.49, 0.02), v(0, 0, 0), "BEST CONCIERGE", 0.052, Color("4a3010")).say(v(0, 0.36, 0.02), v(0, 0, 0), "* * * * *", 0.13, Color("4a3010"))
			if o.get("tucked", 0): m.at(v(0.2, 0.6, -0.02), v(0, 0, -12)).box(v(0, 0, 0), v(0.24, 0.3, 0.01), Color("fff6dc"), 0, 0.3).at()
		"f_list": # a door, the other way round, and there's a washer on a nail
			m.size = v(1.2, 2.0, 0.3)
			m.at(v(0, 0, 0), v(-6, 0, 0)).box(v(0, 1.0, 0), v(1.15, 1.95, 0.06), Color("c8a878"), 1).box(v(0, 1.48, 0.035), v(0.95, 0.72, 0.02), Color("e8dcc0"), 0, 0.12)
			var words: String = o.get("t", "")
			for i in 2:
				var l := words.split(" ")
				m.say(v(0, 1.66 - i * 0.14, 0.05), v(0, 0, 0), " ".join(l.slice(0, (l.size() + 1) / 2) if i == 0 else l.slice((l.size() + 1) / 2)), 0.12, Color("3a3060"), "hand")
			m.say(v(-0.1, 1.28, 0.05), v(0, 0, 0), "1. The drip", 0.11, Color("3a3060"), "hand")
			m.bar(v(0.38, 0.95, 0.02), v(0.38, 0.95, 0.12), 0.012, STEEL)
			for i in 10: m.bar(v(0.38 + cos(i * TAU / 10) * 0.055, 0.9 + sin(i * TAU / 10) * 0.055, 0.1), v(0.38 + cos((i + 1) * TAU / 10) * 0.055, 0.9 + sin((i + 1) * TAU / 10) * 0.055, 0.1), 0.02, Color("8a3a34"), 0, 0.2, 5)
			m.at()
		"f_note": # a scrap on a bit of green thread. n: which one it is, and they get crosser
			m.size = v(0.5, 0.4, 0.1)
			for x: float in [-0.13, 0.13]: m.bar(v(x, 0.12, -0.02), v(0, 0.27, -0.1), 0.012, Color("3a8a5a"), 0, 0.3)
			m.at(v(0, 0, 0.02), v(-8, 0, -6 + int(n) * 4)).box(v(0, 0, 0), v(0.46, 0.27, 0.015), Color("fff4d8"), 15, 0.25)
			m.say(v(0, 0, 0.02), v(0, 0, 0), o.get("t", ""), 0.1 if n < 2 else 0.085, Color("2a5a3a"), "hand")
			if n == 1: m.box(v(0, -0.07, 0.012), v(0.3, 0.012, 0.01), Color("2a5a3a"))
			m.at()
		"f_lesson": # a mattress in a parking lot, and what's been done to it
			m.size = v(1.4, 0.6, 2.1)
			m.soft(v(0, 0.16, 0), v(1.3, 0.3, 2.0), 0.1, Color("d8c8b0"), 15, 0.1)
			for i in 7: m.at(v(-0.42 + (i % 3) * 0.42, 0.34, -0.7 + (i / 3) * 0.62), v(0, i * 47, i * 31 % 24 - 12)).soft(v(0, 0, 0), v(0.62, 0.14, 0.6), 0.06, WHITE, 15, 0.12).at()
		"f_corners": # yours, and everybody's had a go. The one at the foot's somebody else's
			m.size = v(1.4, 0.3, 2.1)
			for i in 10:
				var side := -1.0 if i % 2 else 1.0
				m.at(v(side * 0.62, 0.03, -0.62 + (i / 2) * 0.33), v(0, side * (28 + i * 17 % 30), side * -14)).box(v(0, 0, 0), v(0.3, 0.025, 0.24), [WHITE, Color("f4e8d0"), Color("e8f0ff")][i % 3], 15, 0.14).at()
			m.bar(v(-0.62, 0.06, -0.28), v(-0.42, 0.06, -0.16), 0.014, STEEL) # Bev's fork
			m.box(v(0.62, 0.06, 0.04), v(0.09, 0.04, 0.3), Color("a8743e"), 1)
			for z: float in [-0.04, 0.12]: m.cyl(v(0.62, 0.08, z), 0.02, 0.02, 0.015, STEEL)
			m.box(v(-0.6, 0.06, 0.4), v(0.12, 0.012, 0.08), Color("ffd84a"), 0, 0.3)
			m.box(v(0, 0.05, 0.86), v(1.24, 0.035, 0.34), WHITE, 15, 0.2)
			m.at(v(0, 0.075, 0.74), v(0, 0, 0)).box(v(0, 0, 0), v(1.24, 0.02, 0.05), Color("cfd8ea"), 15, 0.1).at()
		"f_globe": # the only one that isn't for sale, on a stand of its own. t: what it says on the glass
			m.size = v(0.6, 1.4, 0.6)
			m.cyl(v(0, 0.42, 0), 0.2, 0.26, 0.84, Color("7a4a34"), 1).cyl(v(0, 0.9, 0), 0.2, 0.24, 0.12, Color("8a2a3a"))
			m.ball(v(0, 1.16, 0), Vector3.ONE * 0.26, Color("a8c8f0"), 0, 0.35)
			m.box(v(0.05, 1.02, 0.2), v(0.16, 0.08, 0.02), Color("d84a5a"), 0, 0.3)
			if o.get("t", "") != "": m.at(v(-0.04, 1.2, 0.27), v(-6, 0, 4)).box(v(0, 0, 0), v(0.4, 0.13, 0.01), Color("fff6dc"), 0, 0.4).say(v(0, 0, 0.012), v(0, 0, 0), o.t, 0.036, Color("3a2a3a")).at()
			m.light(v(0, 1.5, 0.3), Color("c0e0ff"), 0.5, 2.0)
		"f_bone": # a trombone. n: 0 stood on its bell with a tag on, 1 the same with a glove on the far end, 2 being played, out to the right
			var brass := Color("e8b040")
			var up := n < 2
			m.size = v(0.6, 1.5, 0.5) if up else v(2.2, 0.6, 0.5)
			m.at(v(0, 0, 0) if up else v(-0.1, 0, 0), v(0, 0, 0) if up else v(0, 0, -90))
			m.cyl(v(-0.1, 0, 0), 0.24, 0.07, 0.24, brass, 0, 0.3, 16).cyl(v(-0.1, 0.24, 0), 0.07, 0.028, 0.3, brass, 0, 0.3, 12).bar(v(-0.1, 0.5, 0), v(-0.1, 1.2, 0), 0.026, brass, 0, 0.3)
			m.bar(v(-0.1, 1.2, 0), v(-0.02, 1.3, 0), 0.026, brass, 0, 0.3).bar(v(-0.02, 1.3, 0), v(0.06, 1.2, 0), 0.026, brass, 0, 0.3).bar(v(0.06, 1.2, 0), v(0.06, 0.42, 0), 0.026, brass, 0, 0.3)
			var far := 0.1 if up else -0.9
			for x: float in [0.06, 0.24]: m.bar(v(x, 0.9, 0), v(x, far, 0), 0.022, Color("f4d890"), 0, 0.35)
			m.bar(v(0.06, far, 0), v(0.24, far, 0), 0.026, brass, 0, 0.3).bar(v(0.06, 0.82, 0), v(0.24, 0.82, 0), 0.016, brass, 0, 0.3).bar(v(0.24, 0.9, 0), v(0.24, 1.0, 0), 0.02, brass, 0, 0.3).cyl(v(0.24, 1.0, 0), 0.025, 0.045, 0.06, STEEL, 0, 0.3, 10)
			if up: m.at(v(0.0, 0.86, 0.06), v(0, 0, -9)).box(v(0, 0, 0), v(0.2, 0.28, 0.012), Color("fff0d0"), 0, 0.3).say(v(0, 0.05, 0.01), v(0, 0, 0), "HANDED IN BY", 0.022, INKY).say(v(0, -0.04, 0.01), v(0, 0, 0), "~vVv~", 0.06, Color("3a3060"), "hand")
			if n == 1: glove(m.at(v(0.16, far + 0.05, 0.1), v(-70, 0, 0)), v(0, 0, 0), 1.0)
			m.at()
		"f_box": # a shoebox, with a slot
			m.size = v(0.5, 0.3, 0.4)
			m.box(v(0, 0.13, 0), v(0.52, 0.26, 0.34), Color("d8a868"), 13, 0.12).box(v(0, 0.28, 0), v(0.56, 0.07, 0.38), Color("c84a5a"), 13, 0.15).box(v(0, 0.32, 0), v(0.24, 0.012, 0.035), INKY)
			m.say(v(0, 0.17, 0.176), v(0, 0, 0), "THINGS THAT", 0.075, INKY).say(v(0, 0.08, 0.176), v(0, 0, 0), "COULD GO WRONG", 0.062, INKY)
			m.at(v(0.1, 0.35, 0), v(0, 20, 14)).box(v(0, 0, 0), v(0.13, 0.1, 0.008), Color("fff6e0")).at()
		"f_two": # a table for two, with a pillowcase on it
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0, 0), 0.2, 0.16, 0.05, Color("3a3040"), 0, 0.05, 12).cyl(v(0, 0.05, 0), 0.04, 0.04, 0.62, Color("3a3040"), 0, 0.05, 8)
			m.cyl(v(0, 0.5, 0), 0.43, 0.38, 0.2, Color("f4ecf0"), 0, 0.12, 14).cyl(v(0, 0.7, 0), 0.38, 0.38, 0.02, Color("fff8fa"), 0, 0.15, 18)
			bait(m, v(0, 0.72, 0), 2)
			for x: float in [-0.22, 0.22]: m.cyl(v(x, 0.72, 0.08), 0.045, 0.06, 0.09, Color("7ac0d0"), 0, 0.1, 10)
			m.cyl(v(-0.22, 0.72, 0.08), 0.1, 0.11, 0.012, Color("7ac0d0"), 0, 0.1, 12) # one saucer
		"f_bowl": # soup, and whatever it's got to say. t: that
			m.size = v(0.5, 0.2, 0.5)
			m.cyl(v(0, 0.0, 0), 0.13, 0.3, 0.15, Color("f4ead8"), 0, 0.2, 18).cyl(v(0, 0.13, 0), 0.31, 0.31, 0.025, Color("3a7a90"), 0, 0.2, 18).cyl(v(0, 0.14, 0), 0.27, 0.27, 0.02, Color("d8762e"), 0, 0.45, 18)
			var words: PackedStringArray = String(o.get("t", "")).split(" ")
			for i in words.size(): m.say(v(0, 0.166, 0) + v(0.09, 0, 0.09) * (i - (words.size() - 1) / 2.0), v(-90, 45, 0), words[i], 0.13 if words.size() < 3 else 0.09, Color("fff6d0"))
			m.box(v(-0.42, 0.012, 0.06), v(0.2, 0.02, 0.24), Color("fff6ec"))
		"f_moose": # she put up a sign
			m.size = v(1.0, 1.2, 0.3)
			m.bar(v(0, 0, 0), v(0, 1.2, 0), 0.035, Color("8a5a3a"), 1).box(v(0, 0.95, 0.04), v(1.05, 0.5, 0.05), Color("fff0d0"), 1, 0.25).say(v(0, 1.04, 0.075), v(0, 0, 0), "THERE IS", 0.13, INKY).say(v(0, 0.86, 0.075), v(0, 0, 0), "NO MOOSE", 0.17, Color("c83a3a"))
		"f_mint": # somebody's idea of how big a person is
			m.size = v(0.7, 0.3, 0.7)
			m.at(v(0, 0.01, 0), v(0, 9, 0)).box(v(0, 0, 0), v(0.98, 0.02, 0.9), WHITE, 15, 0.1).at().at(v(0.42, 0.03, 0.36), v(0, 40, 6)).box(v(0, 0, 0), v(0.26, 0.03, 0.2), Color("ece8dc"), 15, 0.1).at()
			mint(m, v(0, 0.02, 0), 0.36)
	return true
