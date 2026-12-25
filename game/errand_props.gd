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
			m.box(v(0, 0.012, 0), v(1.5, 0.012, 0.07), Color("ff9ac0"), 0, 0.3)
			m.say(v(1.15, 0.02, 0.0), v(-90, 45, 0), o.get("t", ""), 0.34, Color("ff9ac0"), "hand")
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
	return true
