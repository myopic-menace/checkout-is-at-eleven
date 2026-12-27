class_name HallProps
extends Dreamy
## What's in the hallway there isn't, on one night or another.

const BRASS := Color("ffe08a")


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("hw_"): return false
	var c := Color(o.get("c", "2a7a72"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		"hw_door": # one of the doors, with whatever it says it is on it. "flip" and it's on its head, "ajar" and there's a light on inside, "warm" and somebody's in
			m.box(v(0, 1.12, 0.02), v(1.24, 2.24, 0.1), Color("5a2a1a"), 1)
			m.box(v(0, 1.05, 0.07), v(0.96, 2.06, 0.06), c, 1).ball(v(-0.38 if o.get("left", false) else 0.38, 1.0, 0.13), v(0.05, 0.05, 0.05), BRASS, 0, 0.4)
			for y: float in [0.55, 1.5]: m.box(v(0, y, 0.1), v(0.68, 0.7, 0.03), c.lightened(0.08), 1)
			m.box(v(0, 1.72, 0.125), v(0.42, 0.26, 0.03), INKY)
			if o.get("words", "") != "": m.say(v(0, 1.72, 0.15), v(0, 0, 180 if o.get("flip", false) else 0), o.words, 0.24, BRASS)
			if o.get("ajar", false): m.box(v(0.5, 1.05, 0.115), v(0.09, 2.0, 0.02), Color("ffe0a0"), 0, 1.8).light(v(0.4, 1.0, 0.9), Color("ffd890"), 1.8, 4.0)
			if o.get("warm", false): m.box(v(0, 0.02, 0.16), v(0.96, 0.03, 0.12), BRASS, 0, 1.6).light(v(0, 0.3, 0.8), Color("ffc070"), 1.8, 4.0)
			if o.get("wet", false): # it's been painted on, and not by anybody with a small brush
				m.box(v(0, 1.72, 0.145), v(0.5, 0.3, 0.02), c.lightened(0.2)).say(v(0, 1.72, 0.16), v(0, 0, -6), "12", 0.26, WHITE, "title")
				for i in 4: m.bar(v(-0.18 + i * 0.12, 1.58, 0.15), v(-0.18 + i * 0.12, 1.4 - (i * 7 % 4) * 0.07, 0.15), 0.018, WHITE)
		"hw_end": # where it stops: a wall to hang the last door on, and nothing at all behind it
			m.size = v(0, 0, 0)
			m.box(v(0, 1.3, -0.05), v(5.0, 2.6, 0.1), Color("d8a850"), 8).box(v(0, 0.09, 0.01), v(5.0, 0.18, 0.05), Color("5a2a1a"), 1)
			m.box(v(-0.05, 1.1, -12.1), v(5.3, 3.1, 24.0), Color("050308"))
		"hw_writing": # in pencil, on the wallpaper
			m.box(v(0, 1.3, 0.005), v(1.5, 0.95, 0.01), Color("e8bc62"), 8)
			m.say(v(-0.5, 1.52, 0.02), v(0, 0, 3), "%d." % n if n > 0 else "", 0.3, Color("4a3a4a"), "title")
			for i in 3 if n > 0 and n != 11 else 0: # it's not meant to be read from there
				for k in 5 - i % 2: m.bar(v(-0.2 + k * 0.17 if i == 0 else -0.6 + k * 0.25, 1.52 - i * 0.24 + (k * 3 % 2) * 0.02, 0.02), v(-0.09 + k * 0.17 if i == 0 else -0.43 + k * 0.25, 1.53 - i * 0.24 - (k % 2) * 0.03, 0.02), 0.014, Color("4a3a4a"))
			if n == 0: m.bar(v(0.35, 0.78, 0.05), v(0.62, 0.8, 0.05), 0.02, Color("e8c040")).bar(v(0.3, 0.777, 0.05), v(0.35, 0.78, 0.05), 0.014, INKY)
			if n > 0 and n < 11: m.say(v(0.55, 0.93, 0.02), v(0, 0, 0), "C.", 0.2, Color("4a3a4a"), "title")
			m.light(v(0, 1.5, 0.7), Color("ffe0b0"), 0.45, 2.2)
		"hw_towel": # over somebody, once. It's got a C in the corner
			m.soft(v(0, 0.05, 0), v(0.95, 0.07, 1.5), 0.03, WHITE, 15)
			for z: float in [-0.55, -0.45, 0.5]: m.box(v(0, 0.09, z), v(0.96, 0.012, 0.05), Color("4a90a0"))
			m.soft(v(0.2, 0.1, 0.25), v(0.4, 0.09, 0.5), 0.04, WHITE, 15).say(v(0.3, 0.1, 0.6), v(-90, 0, 0), "C", 0.2, Color("4a3a4a"), "title")
		"hw_constance": # a vacuum cleaner, from when they were built to last, and to frighten people
			m.size = v(0.9, 1.5, 0.9)
			m.soft(v(0, 0.2, 0.28), v(0.86, 0.32, 0.5), 0.1, Color("3a4a5a"), 1).box(v(0, 0.07, 0.5), v(0.78, 0.07, 0.1), INKY)
			for x: float in [-0.24, 0.24]: m.ball(v(x, 0.32, 0.5), v(0.085, 0.085, 0.06), Color("ffd070"), 0, 1.4)
			for x: float in [-0.38, 0.38]: m.ball(v(x, 0.15, -0.05), v(0.05, 0.15, 0.15), INKY)
			m.soft(v(0, 0.92, -0.06), v(0.52, 1.05, 0.44), 0.18, Color("8a2a3a"), 15).bar(v(0, 1.35, -0.12), v(0, 1.95, -0.34), 0.035, Color("c8d0d8")).bar(v(-0.14, 1.95, -0.34), v(0.14, 1.95, -0.34), 0.045, INKY)
			m.box(v(0, 1.0, 0.17), v(0.46, 0.13, 0.02), BRASS, 0, 0.3).say(v(0, 1.0, 0.185), v(0, 0, 0), "CONSTANCE", 0.085, INKY, "bold")
			for i in 6: m.box(v(-0.3 + i * 0.12, 0.13, 0.545), v(0.05, 0.05, 0.03), WHITE)
		"hw_goose": # it's got a pencil. It won't say whose
			m.size = v(0.6, 1.0, 0.8)
			m.ball(v(0, 0.5, -0.05), v(0.24, 0.22, 0.38), WHITE, 0, 0.05).ball(v(0, 0.58, -0.4), v(0.12, 0.09, 0.14), WHITE)
			for x: float in [-0.22, 0.22]: m.ball(v(x, 0.53, -0.08), v(0.05, 0.15, 0.3), Color("e8e4dc"))
			m.bar(v(0, 0.55, 0.22), v(0, 1.02, 0.34), 0.075, WHITE).ball(v(0, 1.07, 0.37), v(0.095, 0.09, 0.12), WHITE)
			m.ball(v(0, 1.045, 0.51), v(0.05, 0.03, 0.09), Color("f0942a"))
			for x: float in [-0.07, 0.07]: m.ball(v(x, 1.1, 0.42), v(0.017, 0.02, 0.017), INKY).bar(v(x * 1.3, 0.34, 0), v(x * 1.3, 0.04, 0.02), 0.022, Color("f0942a")).box(v(x * 1.5, 0.025, 0.1), v(0.12, 0.03, 0.2), Color("f0942a"))
			m.bar(v(-0.2, 1.035, 0.52), v(0.2, 1.045, 0.52), 0.016, Color("e8c040")).bar(v(0.2, 1.045, 0.52), v(0.23, 1.045, 0.52), 0.01, INKY)
		"hw_toe": # the big one. It's come out from under
			m.size = v(2.6, 2.0, 2.6)
			var skin := Color("c87a58")
			m.cyl(v(0, -0.5, 0), 1.45, 1.34, 1.7, skin, 12, 0.04, 20).ball(v(0, 1.2, 0), v(1.38, 1.1, 1.38), skin, 12, 0.04, 10, 20)
			m.ball(v(0, 1.62, 0.72), v(0.84, 0.66, 0.66), Color("f0c8b0"), 0, 0.2, 9, 16)
			for i in 9: m.box(v(cos(i * 0.7) * 1.75, 0.08, sin(i * 0.7) * 1.75), v(0.6, 0.14, 0.45), Color("4a4458").lightened((i % 3) * 0.06), 9)
			if o.get("on", "") == "sock": m.cyl(v(0, 0.1, 0), 1.5, 1.47, 1.1, Color("a86a3a"), 15, 0, 20).ball(v(0, 1.2, 0), v(1.48, 1.24, 1.48), Color("a86a3a"), 15, 0, 10, 20).cyl(v(0, 0.05, 0), 1.6, 1.58, 0.3, Color("e8c84a"), 15, 0, 20)
			elif o.get("on", "") == "towel": m.soft(v(0.1, 2.3, 0), v(1.5, 0.1, 1.0), 0.04, WHITE, 15).box(v(0.1, 2.36, 0.36), v(1.5, 0.015, 0.06), Color("4a90a0"))
			elif o.get("on", "") == "heap": # what everybody had with them
				m.soft(v(0.1, 2.3, 0), v(1.5, 0.1, 1.0), 0.04, WHITE, 15)
				var had := ["c84a6a", "4a7a8a", "e8c84a", "7a5aa0", "5a9a6a", "e08a4a", "f0e4cc", "4a5aa8", "b05a7a"]
				for i in 9: # over the top, and down all around, but not over the nail
					var turn := 60.0 + i * 37.0
					m.at(v(0, 0.55 + (i % 3) * 0.42, 0), v(0, turn, 0)).at(v(0, 0.55 + (i % 3) * 0.42, 0), v(0, turn, 0)).soft(v(0, 0, 1.36 - (i % 3) * 0.05), v(0.95, 0.75, 0.16), 0.06, Color(had[i]), 15, 0, 6, 10).at()
		"hw_phone": # on a small table, with rather a lot of cord
			m.size = v(0.8, 1.0, 0.7)
			m.box(v(0, 0.72, 0), v(0.7, 0.05, 0.55), Color("7a4a2a"), 1)
			for x: float in [-0.3, 0.3]:
				for z: float in [-0.22, 0.22]: m.bar(v(x, 0, z), v(x, 0.72, z), 0.022, Color("7a4a2a"))
			if n == 0: m.soft(v(0, 0.83, 0), v(0.36, 0.17, 0.3), 0.05, Color("c8303a"), 0).soft(v(0, 0.97, -0.02), v(0.46, 0.08, 0.1), 0.035, Color("c8303a"), 0).cyl(v(0, 0.86, 0.13), 0.09, 0.09, 0.03, WHITE, 0, 0.1, 14)
			for i in 40: m.bar(v(cos(i * 0.55) * (0.5 + (i % 7) * 0.03), 0.05 + i * 0.008, 0.55 + sin(i * 0.55) * 0.34), v(cos(i * 0.55 + 0.55) * (0.5 + (i % 7) * 0.03), 0.058 + i * 0.008, 0.55 + sin(i * 0.55 + 0.55) * 0.34), 0.02, Color("e8dcc4"))
		"hw_handset": # the same one, when you've got hold of it
			m.soft(v(0, 0, 0), v(0.4, 0.18, 0.32), 0.05, Color("c8303a"), 0).soft(v(0, 0.15, -0.02), v(0.52, 0.09, 0.12), 0.035, Color("c8303a"), 0).cyl(v(0, 0.03, 0.14), 0.1, 0.1, 0.03, WHITE, 0, 0.1, 14)
		"hw_cord": # a yard or so of it, lying where it's been walked. It's curly
			var was := v(0, 0, 0)
			for i in range(1, 9):
				var to := v(sin(i / 8.0 * PI * (2.0 if n % 2 == 0 else 1.0)) * (0.16 if n < 2 else -0.13), 0.0, i / 8.0 * 1.1)
				m.bar(was, to, 0.04, Color("f0e4cc"), 0, 0.25, 5)
				was = to
		"hw_hand": # as big as a truck. It's for talking with, when you can't talk
			var skin := Color("b8c88c")
			var how: String = o.get("how", "three")
			if how == "walk": m.at(v(0, 0, 0), v(0, 0, 180)) # going along on two fingers
			m.soft(v(0, 0, 0), v(2.5, 2.4, 1.2), 0.5, skin, 6, 0.35)
			var up: Array = {"three": [0, 1, 1, 1], "walk": [0, 1, 1, 0], "one": [0, 0, 1, 0], "all": [1, 1, 1, 1]}[how]
			for i in 4:
				var x := -0.92 + i * 0.61
				if up[i] == 1: m.bar(v(x, 0.9, 0), v(x * (1.35 if how != "all" else 1.05), 2.9 - absf(i - 1.6) * 0.25, 0.15 if how != "walk" else (0.9 if i == 1 else -0.9)), 0.33, skin.lightened(0.06), 6, 0.35, 8)
				else: m.ball(v(x, 1.1, 0.45), v(0.36, 0.4, 0.5), skin.lightened(0.06), 6, 0.35)
			m.bar(v(1.1, -0.3, 0.2), v(1.7, 0.7, 0.7) if how == "all" else v(0.5, 0.4, 0.9), 0.36, skin.lightened(0.04), 6, 0.35, 8)
		"hw_board": # under the big sign, with whatever you've told it to say. It goes where that goes
			var words: String = o.get("words", "COME IN")
			m.box(v(-0.2, 1.62, 0.04), v(3.3, 0.6, 0.26), INKY).say(v(-0.2, 1.62, 0.2), v(0, 0, 0), words, minf(0.44, 5.4 / maxf(1.0, words.length())), Color("ffd0e0"), "bold")
			for i in 12:
				for y: float in [1.29, 1.95]: m.ball(v(-1.75 + i * 0.282, y, 0.17), v(0.035, 0.035, 0.03), Color("ffe08a"), 0, 1.7, 4, 6)
		"hw_shoe": # size nine
			var side := -1.0 if n == 0 else 1.0
			m.soft(v(0, 0.06, 0.02), v(0.2, 0.08, 0.46), 0.04, WHITE).soft(v(0, 0.14, 0.09), v(0.185, 0.13, 0.27), 0.06, Color("4a90a0"), 15).soft(v(0, 0.19, -0.11), v(0.18, 0.2, 0.2), 0.05, Color("4a90a0"), 15)
			m.ball(v(0, 0.29, -0.11), v(0.065, 0.02, 0.075), INKY)
			for i in 3: m.bar(v(-0.06, 0.215, 0.13 - i * 0.055), v(0.06, 0.215, 0.11 - i * 0.055), 0.011, WHITE)
			m.ball(v(side * 0.05, 0.225, 0.02), v(0.05, 0.02, 0.025), WHITE)
		"hw_ring": # where somebody put something down in a hurry
			var r: float = o.get("r", 0.5)
			for i in 20:
				var a := i * TAU / 20
				m.ball(v(cos(a) * r, 0.012, sin(a) * r), v(0.11, 0.008, 0.11), Color("d89a9a"))
			for i in 7: m.ball(v(cos(i * 2.4) * (r + 0.25 + (i % 3) * 0.2), 0.012, sin(i * 2.4) * (r + 0.2 + (i % 3) * 0.2)), v(0.09, 0.008, 0.07), Color("d89a9a"))
		"hw_tank": # a fish tank, a teapot lid and two buckets, on somebody's cake trolley. It's full
			m.size = v(1.0, 1.1, 0.7)
			for y: float in [0.16, 0.52]: m.box(v(0, y, 0), v(1.0, 0.05, 0.66), Color("d8b060"), 0, 0.05)
			for x: float in [-0.46, 0.46]:
				for z: float in [-0.29, 0.29]: m.bar(v(x, 0.12, z), v(x, 0.6, z), 0.025, Color("d8b060")).ball(v(x, 0.07, z), v(0.07, 0.07, 0.04), INKY)
			m.box(v(0, 0.78, 0), v(0.84, 0.46, 0.52), Color("7ac8e0"), 0, 0.35).box(v(0, 1.0, 0), v(0.86, 0.03, 0.54), Color("d8f4ff"), 0, 0.6)
			m.ball(v(0.2, 0.8, 0.27), v(0.08, 0.05, 0.02), Color("ff9a4a"), 0, 0.3).ball(v(0.11, 0.8, 0.27), v(0.03, 0.045, 0.015), Color("ff9a4a"), 0, 0.3)
			for x: float in [-0.25, 0.25]: m.cyl(v(x, 0.19, 0), 0.13, 0.17, 0.26, Color("c8d0d8"), 0, 0.05, 12).cyl(v(x, 0.43, 0), 0.155, 0.155, 0.02, Color("a8e4f8"), 0, 0.5, 12)
		"hw_dish": # it's been washed. It's been dried. There's a daisy in it
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0.5, 0), 1.7, 2.15, 1.0, Color("c8d4dc"), 0, 0.12, 22).cyl(v(0, 1.0, 0), 2.0, 2.0, 0.04, Color("8a96a4"), 0, 0.1, 22)
			m.bar(v(0.3, 0.9, 0), v(0, 3.0, 0), 0.09, Color("6aa050"), 0, 0.2)
			for i in 13: m.at(v(0, 3.05, 0.1), v(62, 0, 0)).at(v(sin(i * TAU / 13) * 0.75, 3.1 + cos(i * TAU / 13) * 0.62, 0.12 - cos(i * TAU / 13) * 0.36), v(-30, 0, -i * 360.0 / 13)).ball(v(0, 0, 0), v(0.2, 0.46, 0.07), WHITE, 0, 0.35, 6, 9).at()
			m.ball(v(0, 3.1, 0.2), v(0.36, 0.34, 0.24), Color("ffc840"), 0, 0.5, 8, 12)
			m.light(v(0, 3.4, 2.0), Color("fff0c0"), 1.6, 8.0)
		"hw_print": # one finger, on the top of a swimming pool
			m.size = v(0, 0, 0)
			for i in 6:
				var a := 0.28 + i * 0.3
				for j in 22:
					if (j * 7 + i * 5) % 11 == 0: continue # they're never all joined up
					var b := j / 22.0 * TAU
					var c2 := (j + 1) / 22.0 * TAU
					m.bar(v(cos(b) * a * 1.5 + i * 0.05, 0, sin(b) * a), v(cos(c2) * a * 1.5 + i * 0.05, 0, sin(c2) * a), 0.055, Color("e8f8ff"), 0, 0.5)
		"hw_tape": # all of nine feet
			m.size = v(0, 0, 0)
			m.box(v(-3.0, 0, 0), v(6.0, 0.02, 0.16), Color("f0d040"), 0, 0.25).soft(v(0.1, 0.05, 0), v(0.3, 0.26, 0.2), 0.05, Color("c84a3a"))
			for i in 19: m.box(v(-0.3 - i * 0.3, 0.015, 0.04 if i % 3 else 0.0), v(0.03, 0.01, 0.08 if i % 3 else 0.16), INKY)
		"hw_cup": # and a saucer. It isn't rattling
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0, 0), 0.07, 0.1, 0.13, WHITE, 0, 0.1, 10).bar(v(0.1, 0.1, 0), v(0.16, 0.06, 0), 0.018, WHITE).cyl(v(0, 0.1, 0), 0.085, 0.085, 0.02, Color("6a4028"), 0, 0, 10)
		"hw_hem": # the edge of a blanket, long enough for everybody who's got hold of it
			m.size = v(0, 0, 0)
			var hem := ["6a4a7a", "4a5a8a", "a84a5a", "4a7a6a", "b08a4a", "5a4a78"]
			for i in int(o.get("n", 0)) + 3: m.soft(v(0, sin(i * 1.7) * 0.05, 0.4 + i * 1.05), v(0.5, 0.2, 1.12), 0.09, Color(hem[i % 6]).lightened(0.12), 15, 0.1, 6, 10)
		"hw_flap": # an acre of valley, with the hem showing. It hangs from its near edge
			m.size = v(0, 0, 0)
			m.box(v(4.5, -0.3, 0), v(9.0, 0.6, 13.0), Color("c8a848"), 15)
			for i in 5: # there's patches, once you see the side of it
				m.box(v(4.5, -0.62, -5.2 + i * 2.6), v(9.0, 0.1, 2.5), Color(["6a4a7a", "a84a5a", "4a7a6a", "b08a4a", "4a5a8a"][i]).lightened(0.1), 15)
			for i in 12: m.soft(v(9.1, -0.3, -6.0 + i * 1.09), v(0.7, 0.8, 1.16), 0.25, Color(["e8d8b0", "f0b0a0"][i % 2]), 15, 0.08, 6, 10)
			for q: Array in [[2.4, -4.2, 1.0], [5.6, -2.2, 1.25], [3.0, 0.6, 0.9], [6.6, 2.4, 1.1], [2.6, 4.4, 1.2], [7.2, 5.2, 0.8]]:
				var tall: float = q[2]
				m.cyl(v(q[0], 0, q[1]), 0.16 * tall, 0.12 * tall, 0.8 * tall, Color("5a4030"))
				for k in 3: m.cyl(v(q[0], (0.6 + k * 0.75) * tall, q[1]), (1.05 - k * 0.27) * tall, 0.06, 1.15 * tall, Color("4a7a4a").lightened(k * 0.05), 15, 0, 9)
		"hw_pillow": # one each
			m.size = v(0, 0, 0)
			var pc := Color(["f4ead8", "f0b0a0", "9ac0d8", "c8b0e0", "b0d0a0", "f0d890"][int(o.get("n", 0)) % 6])
			m.at(v(0, 0, 0), v(12, 0, 78)).soft(v(0, 0, 0), v(0.62, 0.2, 0.42), 0.1, pc, 15, 0.06, 6, 10).at()
		"hw_fork": # brought from home
			m.size = v(0, 0, 0)
			var tin := Color("e4e8f0")
			m.bar(v(0, 0, 0), v(0, 0.42, 0), 0.022, tin, 0, 0.35).box(v(0, 0.44, 0), v(0.15, 0.04, 0.03), tin, 0, 0.35)
			for x: float in [-0.06, 0.0, 0.06]: m.bar(v(x, 0.44, 0), v(x, 0.6, 0), 0.014, tin, 0, 0.35)
		"hw_news": # a hundred and eleven years, on both sides
			m.size = v(0, 0, 0)
			for x: float in [-1.0, 1.0]:
				m.at(v(x * 0.52, 0.5, 0), v(-32, x * -14, 0)).box(v(0, 0, 0), v(1.05, 1.1, 0.02), Color("f4ecd8"), 13, 0.12)
				m.box(v(0, 0.42, 0.015), v(0.86, 0.1, 0.01), INKY).box(v(0, 0.42, -0.015), v(0.86, 0.1, 0.01), INKY)
				for i in 6:
					for z: float in [-0.015, 0.015]: m.box(v(-0.02 * (i % 3), 0.24 - i * 0.13, z), v(0.84 - (i * 5 % 3) * 0.12, 0.035, 0.01), Color(["8a8478", "c8303a", "8a8478", "3a7ab0", "8a8478", "3a9a5a"][i]))
				m.at()
			for i in 3: m.at(v(-1.2 + i * 1.1, 0.03, 0.7 + (i % 2) * 0.4), v(0, i * 50, 0)).box(v(0, 0, 0), v(0.9, 0.015, 0.7), Color("ece2cc"), 13, 0.05).at()
		"hw_double": # the one blanket, for the both of them, up to the chin
			m.size = v(0, 0, 0)
			var bits := ["d84a5a", "f0e0c0", "3a8a8a", "e0a040", "7a5aa0", "5a8a5a", "e8a0a0"]
			for i in 8:
				for z in 3: m.soft(v(-17.5 + i * 5.0, 0.9 + sin(i * 1.3) * 0.15 - z * 0.25, z * 3.0), v(5.2, 2.4 - z * 0.5, 3.4), 0.7, Color(bits[(i * 3 + z * 2) % 7]), 15, 0.12, 6, 10)
				m.soft(v(-17.5 + i * 5.0, 1.9, -1.9), v(5.2, 0.8, 1.6), 0.35, Color("fff4e4"), 15, 0.18, 6, 10)
		"hw_left": # what's in your room, the morning after. It depends how you did things
			m.size = v(0, 0, 0)
			match o.get("way", "all"):
				"keep": # a pinecone, with a label tied on
					for i in 9:
						var r := 0.3 * sin((i + 1.2) / 10.6 * PI) + 0.05
						for j in 9: m.at(v(cos(j * TAU / 9 + i * 0.35) * r, 0.08 + i * 0.085, sin(j * TAU / 9 + i * 0.35) * r), v(0, 0, 0)).ball(v(0, 0, 0), v(0.085, 0.05, 0.085), Color("8a5434").lightened((i % 3) * 0.06), 1, 0.05, 5, 7).at()
					m.ball(v(0, 0.8, 0), v(0.15, 0.13, 0.15), Color("9a6444"), 1)
					m.ball(v(0, 0.45, 0), v(0.22, 0.4, 0.22), Color("5a3424"), 1).bar(v(0.05, 0.86, 0), v(0.38, 0.55, 0.3), 0.012, Color("d04a4a"))
					m.at(v(0.42, 0.36, 0.34), v(-12, 20, 8)).box(v(0, 0, 0), v(0.74, 0.46, 0.02), Color("fff6e0"), 0, 0.15).say(v(0, 0.1, 0.02), v(0, 0, 0), "only", 0.19, Color("4a3a4a"), "title").say(v(0, -0.1, 0.02), v(0, 0, 0), "a loan", 0.19, Color("4a3a4a"), "title").at()
				"back": # an envelope, as tall as you are, and the handwriting goes up and down
					m.at(v(0, 0.78, 0), v(-10, 0, 0)).box(v(0, 0, 0), v(2.1, 1.4, 0.05), Color("f6ecd2"), 13, 0.1)
					for x: float in [-1.0, 1.0]: m.bar(v(x * 1.03, 0.67, 0.035), v(0, -0.02, 0.035), 0.014, Color("b8a888"))
					m.ball(v(0, 0.0, 0.05), v(0.15, 0.15, 0.03), Color("c8303a"), 0, 0.15)
					for i in 22: m.bar(v(-0.8 + i * 0.075, -0.4 + sin(i * 0.55) * 0.09, 0.035), v(-0.8 + (i + 1) * 0.075, -0.4 + sin((i + 1) * 0.55) * 0.09, 0.035), 0.016, Color("4a3a4a"))
					m.at()
				"loose": # everybody's feet, in twos, going out of the door. There's a space
					for i in 9:
						if i == 5: continue
						var big := 1.0 + 0.5 * absf(sin(i * 2.3))
						for x: float in [-1.0, 1.0]:
							var at := v(sin(i * 0.8) * 0.3 + x * 0.17, 0.05, 0.1 + i * 0.46 + x * 0.1)
							m.ball(at, v(0.075, 0.008, 0.13) * big, Color("ffe0a0"), 0, 0.5).ball(at + v(0, 0, -0.17 * big), v(0.055, 0.008, 0.055) * big, Color("ffe0a0"), 0, 0.5)
				_: # about the size of a loaf. It's asleep
					m.soft(v(0, 0.07, 0), v(0.95, 0.14, 0.7), 0.06, WHITE, 15)
					m.ball(v(0, 0.12, 0), v(0.36, 0.3, 0.26), Color("7a9a58"), 12, 0.1, 10, 16)
					for x: float in [-1.0, 1.0]: m.ball(v(x * 0.12, 0.34, 0.05), v(0.1, 0.13, 0.1), Color("c87a58"), 12, 0.1).box(v(x * 0.1, 0.24, 0.245), v(0.09, 0.016, 0.02), INKY)
					for i in 7: m.cyl(v(-0.24 + i * 0.08, 0.32 + absf(sin(i * 1.7)) * 0.06, -0.1), 0.045, 0.0, 0.14, Color("2f5a40"))
					m.box(v(0, 0.12, 0.3), v(0.8, 0.12, 0.1), Color("4a90a0"), 15)
		"hw_signed": # the card off a doorknob. They've all put their names on it
			m.size = v(0, 0, 0)
			m.at(v(0, 0.62, 0.03), v(-4, 0, 3)).box(v(0, 0, 0), v(0.52, 0.86, 0.025), Color("f4c84a"), 0, 0.25).say(v(0, 0.24, 0.02), v(0, 0, 0), "DO NOT", 0.13, INKY).say(v(0, 0.1, 0.02), v(0, 0, 0), "DISTURB", 0.13, INKY)
			for i in 9: m.bar(v(-0.2 + (i % 3) * 0.14, -0.05 - (i / 3) * 0.09, 0.02), v(-0.1 + (i % 3) * 0.14, -0.03 - (i / 3) * 0.09 - (i % 2) * 0.03, 0.02), 0.008, [Color("7a2a4a"), Color("2a4a7a"), Color("2f5a40")][i % 3])
			m.bar(v(-0.25, -0.34, 0.02), v(0.26, -0.31, 0.02), 0.018, Color("4a3a4a")).bar(v(-0.05, 0.42, 0), v(0, 0.56, -0.02), 0.012, INKY).bar(v(0.05, 0.42, 0), v(0, 0.56, -0.02), 0.012, INKY).at()
		"hw_doorcard": # the same, before anybody's signed it, with something of their own on it
			var l: PackedStringArray = String(o.words).split("|")
			var px := minf(0.17, 0.95 / Array(l).map(func(w: String) -> int: return w.length()).max())
			m.size = v(0, 0, 0)
			m.at(v(0, 0.3, 0), v(0, 0, 4 if n % 2 else -3)).box(v(0, 0, 0), v(0.52, 0.6, 0.025), Color("f4c84a"), 0, 0.25)
			for i in l.size(): m.say(v(0, ((l.size() - 1) * 0.5 - i) * px * 1.35, 0.02), v(0, 0, 0), l[i], px, INKY)
			m.bar(v(-0.05, 0.28, 0), v(0, 0.42, -0.01), 0.012, INKY).bar(v(0.05, 0.28, 0), v(0, 0.42, -0.01), 0.012, INKY).at()
		"hw_cover": # over you, up to the chin. Three good corners, and one that somebody's done with a finger
			m.size = v(0, 0, 0)
			m.soft(v(0, 0.64, 0.38), v(1.34, 0.36, 1.36), 0.14, Color("4a90a0"), 15).soft(v(0, 0.76, -0.3), v(1.3, 0.16, 0.22), 0.07, WHITE, 15)
			m.ball(v(-0.6, 0.62, 1.02), v(0.2, 0.2, 0.2), Color("3a7484"), 15)
		"hw_goat": # it goes up. It isn't climbing
			var wool := Color("f4ead8")
			m.soft(v(0, 0.8, 0), v(0.62, 0.6, 1.15), 0.2, wool, 15)
			for x: float in [-1.0, 1.0]:
				for z: float in [-0.38, 0.38]: m.bar(v(x * 0.2, 0.6, z), v(x * 0.2, 0.0, z), 0.06, Color("b8a890"))
				m.bar(v(x * 0.1, 1.55, 0.72), v(x * 0.24, 1.95, 0.45), 0.045, Color("8a7a68")).ball(v(x * 0.17, 1.42, 0.92), v(0.035, 0.05, 0.05), INKY)
			m.bar(v(0, 1.0, 0.5), v(0, 1.35, 0.72), 0.15, wool).soft(v(0, 1.36, 0.88), v(0.32, 0.34, 0.5), 0.1, wool, 15)
			m.bar(v(0, 1.2, 1.02), v(0, 0.95, 1.0), 0.05, wool).bar(v(0, 1.0, -0.55), v(0, 1.25, -0.72), 0.07, wool)
		"hw_bits": # the pages that went wrong
			m.size = v(0, 0, 0)
			for i in 6: m.at(v(sin(i * 2.4) * (0.4 + i * 0.16), 0.02 + i * 0.004, cos(i * 2.4) * (0.4 + i * 0.14)), v(0, i * 67, 0)).box(v(0, 0, 0), v(0.6, 0.015, 0.45), Color("ece2cc").darkened((i % 3) * 0.05), 13, 0.05).box(v(0, 0.01, -0.14), v(0.46, 0.01, 0.06), INKY).at()
		"hw_card": # what came through the mail slot. It's got its corners up the furniture
			m.size = v(0, 0, 0)
			m.box(v(0, 0.03, 0), v(5.2, 0.03, 2.6), Color("f6ecd2"), 13)
			for x: float in [-1.0, 1.0]:
				for z: float in [-1.0, 1.0]: m.at(v(x * 2.55, 0.1, z * 1.25), v(z * -22, x * -45, x * 22)).box(v(0, 0, 0), v(0.9, 0.03, 0.6), Color("fff6e0"), 13).at()
			m.say(v(-0.9, 0.06, -0.8), v(-90, 0, 0), "DEAR HOUSEKEEPING.", 0.42, Color("4a3a4a"), "title").say(v(-0.9, 0.06, -0.1), v(-90, 0, 0), "1. A GLASS OF WATER", 0.38, Color("4a3a4a"), "title")
			for i in 4: m.bar(v(-2.2 + i * 0.7, 0.06, 0.55), v(-1.7 + i * 0.7, 0.06, 0.52 + (i % 2) * 0.06), 0.025, Color("8a7a7a"))
			m.at(v(1.75, 0.09, 0.4), v(0, 0, 8)).box(v(0, 0, 0), v(1.5, 0.05, 1.7), Color("e8dab8"), 13).at()
		"hw_fingertip": # just the end of one, lying down. Somebody's lent it a mitten
			m.size = v(0, 0, 0)
			var pink := Color("c87a58")
			m.at(v(0, 0.62, 0), v(90, 0, 0)).cyl(v(0, -0.12, 0), 0.56, 0.56, 0.3, pink, 12, 0.12, 18).at()
			m.ball(v(0, 0.62, 0.1), v(0.56, 0.54, 0.75), pink, 12, 0.12, 12, 18)
			m.ball(v(0, 0.92, 0.2), v(0.42, 0.28, 0.55), Color("f0c8b0"), 0, 0.2, 9, 14).ball(v(0, 0.9, 0.62), v(0.32, 0.18, 0.2), Color("fff0e4"), 0, 0.3, 7, 12)
			m.soft(v(0, 0.66, 0.98), v(0.42, 0.42, 0.5), 0.18, Color("c8303a"), 15, 0.15, 8, 12).ball(v(0.26, 0.6, 0.9), v(0.1, 0.1, 0.17), Color("c8303a"), 15, 0.15)
			for i in 7: m.ball(v(cos(i * 0.9) * 0.24, 0.66 + sin(i * 0.9) * 0.24, 0.72), v(0.09, 0.09, 0.09), WHITE, 15, 0.1, 5, 7)
			m.light(v(0, 1.4, 1.2), Color("ffd8b0"), 1.2, 4.0)
		"hw_pencil": # it's gone for a walk by itself, along the wall
			var long: float = o.get("w", 5.0)
			var k := int(long / 0.25)
			for i in k: m.bar(v(-long / 2 + i * 0.25, 1.1 + sin(i * 0.7 + n * 1.9) * 0.1 - (i * 0.02 if o.get("down", false) else 0.0), 0.02), v(-long / 2 + (i + 1) * 0.25, 1.1 + sin((i + 1) * 0.7 + n * 1.9) * 0.1 - ((i + 1) * 0.02 if o.get("down", false) else 0.0), 0.02), 0.016, Color("4a3a4a"))
		"hw_window": # there's never been one
			m.box(v(0, 1.45, 0.02), v(1.9, 1.5, 0.06), Color("6a3a24"), 1).box(v(0, 1.45, 0.05), v(1.7, 1.3, 0.02), Color("1a2a5a"), 0, 0.5)
			for i in 9: m.ball(v(-0.75 + fmod(i * 0.47, 1.5), 1.55 + fmod(i * 0.31, 0.45), 0.07), v(0.015, 0.015, 0.008), WHITE, 0, 1.6)
			m.ball(v(0.55, 1.85, 0.065), v(0.13, 0.13, 0.01), Color("fff0c0"), 0, 1.3)
			m.ball(v(-0.1, 0.95, 0.065), v(0.62, 0.55, 0.012), Color("2c3a70"), 0, 0.35).ball(v(-0.1, 1.48, 0.075), v(0.42, 0.05, 0.012), Color("c07a4a"), 0, 0.5).ball(v(-0.1, 1.58, 0.075), v(0.22, 0.14, 0.012), Color("c07a4a"), 0, 0.5)
			m.box(v(0, 1.45, 0.09), v(0.05, 1.3, 0.03), Color("6a3a24"), 1).box(v(0, 1.45, 0.09), v(1.7, 0.05, 0.03), Color("6a3a24"), 1).box(v(0, 0.68, 0.14), v(2.0, 0.07, 0.24), Color("6a3a24"), 1)
			m.light(v(0, 1.4, 1.0), Color("a0b8ff"), 1.8, 4.5)
	return true
