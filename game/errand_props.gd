class_name ErrandProps
extends Dreamy4
## For the jobs around town that take you a bit farther: a slow walker, a bag of chips, and what gets screwed to things.


static func tortoise(m: Kit.Mesher, out: bool) -> void:
	var skin := Color("9aa860")
	m.ball(v(0, 0.3, 0), v(0.42, 0.34, 0.5), Color("7a5a34"), 0, 0.08, 9, 16).cyl(v(0, 0.14, 0), 0.47, 0.44, 0.1, Color("c8a058"), 0, 0.08, 16)
	for i in 6: m.ball(v(cos(i * TAU / 6) * 0.27, 0.45, sin(i * TAU / 6) * 0.32), v(0.13, 0.07, 0.13), Color("a88048"), 0, 0.1, 5, 6)
	m.ball(v(0, 0.61, 0), v(0.16, 0.06, 0.18), Color("a88048"), 0, 0.1, 5, 6)
	if not out: return
	for x: float in [-1.0, 1.0]:
		for z: float in [-0.3, 0.3]: m.ball(v(x * 0.36, 0.1, z), v(0.12, 0.11, 0.15), skin, 0, 0.1, 6, 8)
	m.bar(v(0, 0.24, 0.42), v(0, 0.36, 0.68), 0.1, skin, 0, 0.1).ball(v(0, 0.42, 0.74), v(0.15, 0.14, 0.18), skin, 0, 0.14, 7, 12)
	eyes(m, v(0, 0.47, 0.87), 0.08, 0.045)


static func bag(m: Kit.Mesher, p: Vector3, turn := 0.0, s := 1.0) -> void:
	m.at(p, v(0, 0, turn)).soft(v(0, 0, 0), v(0.24, 0.32, 0.09) * s, 0.035 * s, Color("e8b830"), 0, 0.25).box(v(0, 0.165, 0) * s, v(0.24, 0.03, 0.02) * s, Color("d84a3a"), 0, 0.2).box(v(0, -0.165, 0) * s, v(0.24, 0.03, 0.02) * s, Color("d84a3a"), 0, 0.2)
	m.ball(v(0, 0.0, 0.045) * s, v(0.07, 0.05, 0.02) * s, Color("fff0b0"), 0, 0.3).at()


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("j_"): return false
	var n := int(o.get("n", 0))
	m.size = v(0, 0, 0)
	match kind:
		"j_tortoise": # n: 0 is out and about, 1 is in for the night
			m.size = v(0.9, 0.7, 1.2)
			tortoise(m, n == 0)
		"j_dandelion":
			m.size = v(0.3, 0.4, 0.3)
			m.bar(v(0, 0, 0), v(0.02, 0.34, 0), 0.018, Color("5a9a4a"), 0, 0.2).ball(v(0.02, 0.38, 0), v(0.12, 0.08, 0.12), Color("ffd83a"), 0, 0.6, 6, 12)
			for i in 4: m.at(v(0, 0.02, 0), v(0, i * 90 + 20, 0)).bar(v(0, 0, 0), v(0.24, 0.05, 0), 0.03, Color("5a9a4a"), 0, 0.1, 4, 0.008).at()
		"j_chalk": # where somebody's got to. t: what's written by it
			for i in 26: # it was done by hand, all the way around
				var a := i * TAU / 26.0
				m.at(v(sin(a) * (0.78 + sin(a * 3.0) * 0.03), 0.012, cos(a) * (0.96 + cos(a * 2.0) * 0.04)), v(0, rad_to_deg(a), 0)).box(v(0, 0, 0), v(0.23, 0.012, 0.06), Color("ff9ac0"), 0, 0.3).at()
			m.say(v(1.45, 0.02, 0.0), v(-90, 45, 0), o.get("t", ""), 0.34, Color("ff9ac0"), "hand")
		"j_odds": # what it's paying, down flat
			m.size = v(0.9, 0.1, 0.7)
			m.box(v(0, 0.03, 0), v(1.3, 0.06, 0.95), Color("8a6038"), 1).box(v(0, 0.065, 0), v(1.18, 0.02, 0.83), Color("2c4038"))
			m.say(v(0, 0.08, -0.2), v(-90, 0, 0), "WHY'S IT CROSSING?", 0.13, Color("fff4e0"), "hand").say(v(0, 0.08, 0.12), v(-90, 0, 0), "100 to 1", 0.24, Color("ffd83a"), "hand")
		"j_chips": # the bag, on the glass, by one corner
			bag(m, v(0, 0, 0), 24.0)
			m.bar(v(0.02, 0.2, -0.02), v(0.02, 0.27, -0.02), 0.012, Color("c0c8d0"), 0, 0.2)
			m.light(v(0, 0.1, 0.5), Color("ffe8a0"), 0.5, 1.6)
		"j_flag": # what a tour follows
			m.size = v(0.4, 1.8, 0.3)
			m.bar(v(0, 0, 0), v(0, 1.9, 0), 0.03, Color("c89a60"), 1).box(v(0.3, 1.66, 0), v(0.58, 0.38, 0.02), Color("fff4e0"), 15, 0.2).say(v(0.3, 1.66, 0.015), v(0, 0, 0), "TOUR", 0.17, Color("c83a3a"), "hand")
		"j_spot": # a few pebbles, till there's something to say about them. t: the brass, a line at a time
			m.size = v(0.8, 1.0, 0.3)
			var words: PackedStringArray = String(o.get("t", "")).split("|", false)
			for i in 3: m.ball(v(-0.3 + i * 0.27, 0.03, 0.1 * (i % 2)), v(0.07, 0.04, 0.06), Color("a8a090"), 13, 0, 4, 6)
			if not words.is_empty():
				for x: float in [-0.42, 0.42]: m.bar(v(x, 0, 0), v(x, 0.72, 0), 0.035, Color("5a4a40"), 1)
				m.at(v(0, 0.82, 0), v(-24, 0, 0)).box(v(0, 0, 0), v(1.3, 0.56, 0.05), Color("7a5a24"), 0, 0.1).box(v(0, 0, 0.03), v(1.2, 0.47, 0.01), Color("e0b048"), 0, 0.25)
				for i in words.size(): m.say(v(0, 0.11 - i * 0.2, 0.045), v(0, 0, 0), words[i], minf(0.17 if i == 0 else 0.11, 2.1 / maxf(1, words[i].length())), Color("3a2408")) 
				m.at()
		"j_mat": # t: what it says, a line at a time. bare: it's been taken, and that's where it was
			if o.get("bare", false):
				m.size = v(0, 0, 0)
				m.box(v(0, 0.004, 0), v(1.04, 0.008, 0.62), Color("c09a70"), 1)
			else:
				var words: PackedStringArray = String(o.get("t", "")).split("|", false)
				m.size = v(0, 0, 0)
				var col := Color(o.get("c", "c8b898"))
				m.box(v(0, 0.02, 0), v(1.1, 0.04, 0.68), col.darkened(0.35), 16).box(v(0, 0.03, 0), v(1.0, 0.04, 0.58), col, 16)
				for i in words.size(): m.say(v(0, 0.056, (i - (words.size() - 1) / 2.0) * 0.19), v(-90, 0, 0), words[i], minf(0.17, 1.55 / maxf(1, words[i].length())), Color("2a1c14"))
		"j_laid": # n: how many it's laid for
			m.size = v(0, 0, 0)
			for i in n:
				var x := (i % 2 - 0.5) * 0.8
				var z := 0.0 if n < 3 else (i / 2 - 0.5) * 0.46
				m.cyl(v(x, 0, z), 0.11, 0.17, 0.025, WHITE, 0, 0, 18).cyl(v(x, 0.026, z), 0.11, 0.11, 0.006, Color("7ab0b8"), 0, 0, 16)
				for q: float in [-0.23, 0.23]: m.box(v(x + q, 0.01, z), v(0.025, 0.012, 0.24), Color("c8d0d8"), 0, 0.1)
		"j_hooks": # n: how many people have been in, and left something
			m.size = v(0, 0, 0)
			m.box(v(0, 1.62, 0.03), v(0.9, 0.12, 0.05), Color("8a5a34"), 1)
			for i in 3: m.bar(v(-0.3 + i * 0.3, 1.6, 0.05), v(-0.3 + i * 0.3, 1.64, 0.16), 0.018, Color("c8a050"))
			for i in mini(n, 3): m.soft(v(-0.3 + i * 0.3, 1.2, 0.14), v(0.3, 0.8, 0.14), 0.06, [Color("4a6a8a"), Color("a84a4a"), Color("6a8a4a")][i])
			if n > 0: m.cyl(v(-0.3, 1.6, 0.18), 0.2, 0.2, 0.03, Color("7a5a34"), 0, 0, 14).cyl(v(-0.3, 1.62, 0.18), 0.12, 0.1, 0.13, Color("7a5a34"), 0, 0, 14)
			if n > 3: m.soft(v(0.12, 1.24, 0.25), v(0.4, 0.9, 0.16), 0.07, Color("c89a40"))
		"j_cone": # hat: it's in charge. n: 1 is standing up very straight
			m.size = v(0.5, 0.8, 0.5)
			m.box(v(0, 0.03, 0), v(0.52, 0.06, 0.52), Color("e8622a"), 0, 0.15).cyl(v(0, 0.04, 0), 0.2, 0.05, 0.72, Color("ff7a34"), 0, 0.25, 14).cyl(v(0, 0.3, 0), 0.146, 0.11, 0.17, WHITE, 0, 0.3, 14)
			if o.get("hat", false):
				var tilt := 0.0 if n == 1 else 14.0
				m.at(v(0, 0.72, 0), v(0, 0, tilt)).cyl(v(0, 0, 0), 0.17, 0.17, 0.09, Color("24346a"), 0, 0.12, 16).cyl(v(0, 0.09, 0), 0.17, 0.25, 0.12, Color("24346a"), 0, 0.12, 16).cyl(v(0, 0.015, 0), 0.178, 0.178, 0.045, Color("ffc83a"), 0, 0.5, 16)
				m.soft(v(0, 0.0, 0.19), v(0.28, 0.03, 0.17), 0.012, INKY, 0, 0.2).ball(v(0, 0.14, 0.21), v(0.06, 0.06, 0.03), Color("ffd85a"), 0, 0.7, 6, 8).at()
		"j_wire": # w: how long. It lies on the grass, in no hurry
			var long := float(o.get("w", 4.0))
			var many := maxi(4, int(long / 0.8))
			var was := v(0, 0.03, -long / 2)
			for i in many:
				var to := v(sin((i + 1) * 1.3) * 0.16 if i < many - 1 else 0.0, 0.03, -long / 2 + long * (i + 1) / many)
				m.bar(was, to, 0.035, Color("e86ab0"), 0, 0.45, 5)
				was = to
		"j_clip": # n: 1 is one wire of a great many
			m.size = v(0.4, 0.5, 0.4)
			m.bar(v(0, 0, 0), v(0, 0.5, 0), 0.03, Color("8a6a40"), 1)
			for x: float in [-0.05, 0.05]: m.at(v(x, 0.52, 0), v(0, 0, x * 220)).box(v(0, 0.06, 0), v(0.05, 0.36, 0.08), Color("e0b878"), 1, 0.15).at()
			m.ball(v(0, 0.5, 0), v(0.06, 0.05, 0.07), Color("b8c0cc"), 0, 0.3, 5, 8)
			if n == 1:
				for i in 5:
					for k in 7:
						var a := k * TAU / 7
						var b := (k + 1) * TAU / 7
						var r := 0.3 + i * 0.05
						var c := v(i * 0.12 - 0.24, 0.05 + i * 0.02, 0.1 * (i % 2))
						m.bar(c + v(cos(a) * r, 0, sin(a) * r), c + v(cos(b) * r, 0, sin(b) * r), 0.028, [Color("d85a4a"), Color("4a9ad8"), Color("e8b83a"), Color("8a5ac8"), Color("4ab87a")][i], 0, 0.3, 5)
		"j_dough": # somebody asleep on the counter, under a dish towel
			m.size = v(0.7, 0.4, 0.5)
			m.box(v(0, 0.42, 0), v(0.86, 0.84, 0.62), Color("c8b090"), 1, 0.05).soft(v(0, 0.88, 0), v(0.62, 0.1, 0.44), 0.04, Color("8a8a94"), 0, 0.1)
			m.ball(v(0, 0.98, 0), v(0.3, 0.2, 0.21), Color("f4e2b8"), 0, 0.25, 8, 14).ball(v(-0.02, 1.03, 0.01), v(0.27, 0.18, 0.2), Color("f4f8ff"), 15, 0.2, 8, 14)
			for x: float in [-0.12, 0.08]: m.box(v(x, 1.13, 0.16), v(0.05, 0.02, 0.14), Color("5a90d8"), 0, 0.2)
			m.light(v(0, 1.4, 0.7), Color("ffe0a0"), 0.6, 2.0)
		"j_spade":
			m.size = v(0.4, 1.2, 0.3)
			m.at(v(0, 0, 0), v(0, 0, 7)).bar(v(0, 0.1, 0), v(0, 1.15, 0), 0.03, Color("b8844a"), 1).box(v(0, 1.17, 0), v(0.24, 0.05, 0.05), Color("8a5a2c"), 1).soft(v(0, 0.12, 0), v(0.26, 0.34, 0.05), 0.02, Color("b8c0cc"), 0, 0.25)
			m.box(v(0.12, 0.92, 0.05), v(0.3, 0.17, 0.02), Color("fff4d8"), 15, 0.3).say(v(0.12, 0.92, 0.065), v(0, 0, 0), "TRY IT", 0.075, Color("8a2a2a"), "hand").at()
		"j_x":
			for a: float in [45.0, -45.0]: m.at(v(0, 0, 0), v(0, a, 0)).box(v(0, 0.02, 0), v(1.1, 0.02, 0.13), Color("ff9ac0"), 0, 0.5).at()
		"j_hole":
			m.cyl(v(0, 0.015, 0), 0.36, 0.36, 0.02, Color("6a4426"), 0, 0.05, 18).cyl(v(0, 0.03, 0), 0.24, 0.24, 0.02, Color("1a1008"), 0, 0, 18).ball(v(0.5, 0.05, -0.2), v(0.28, 0.17, 0.24), Color("7a4e2a"), 13, 0.05, 6, 10)
		"j_tee": # two clubs, a bucket, and a very official sign
			m.size = v(0.9, 1.0, 0.4)
			m.bar(v(-0.3, 0, 0), v(-0.3, 0.9, 0), 0.035, Color("5a4a40"), 1).at(v(-0.3, 1.0, 0.03), v(-10, 0, 0)).box(v(0, 0, 0), v(0.86, 0.48, 0.04), Color("2f6a3a"), 15, 0.15)
			m.say(v(0, 0.09, 0.03), v(0, 0, 0), "HOLES 1 TO 3", 0.12, WHITE, "bold").say(v(0, -0.1, 0.03), v(0, 0, 0), "made safe by the ranger", 0.068, Color("ffe9a0"), "hand").at()
			m.cyl(v(0.42, 0, 0.1), 0.15, 0.2, 0.3, Color("4a8ab0"), 0, 0.2, 14)
			for i in 5: m.ball(v(0.42 + cos(i * 1.3) * 0.1, 0.31, 0.1 + sin(i * 1.3) * 0.1), v(0.05, 0.05, 0.05), WHITE, 0, 0.35, 6, 8)
			for x: float in [0.3, 0.52]: m.bar(v(x, 0.2, 0.05), v(x + (x - 0.41) * 1.4, 1.05, -0.1), 0.018, Color("c0c4d0"), 0, 0.2)
	return true
