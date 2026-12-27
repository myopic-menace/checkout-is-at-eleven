class_name OddProps
extends Dreamy4
## Kit's odd shelf, the bench it all ends up on, and what's been on it. They're all about as big as a lunchbox.


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	match kind:
		"o_shelf": # a small table with a cloth on it, and room for one
			m.size = v(0.9, 0.8, 0.9)
			for x: float in [-0.3, 0.3]:
				for z: float in [-0.3, 0.3]: m.bar(v(x, 0, z), v(x * 0.8, 0.7, z * 0.8), 0.04, Color("6a3a24"))
			m.cyl(v(0, 0.68, 0), 0.46, 0.46, 0.07, Color("8a4a2e"), 1, 0, 16).cyl(v(0, 0.52, 0), 0.52, 0.47, 0.24, Color("6a2f6e"), 15, 0.06, 16)
			for i in 12: m.ball(v(cos(i * TAU / 12) * 0.52, 0.52, sin(i * TAU / 12) * 0.52), v(0.035, 0.045, 0.035), GOLD, 0, 0.15)
			m.at(v(0.36, 0.86, 0.36), v(0, 45, 0)).box(v(0, 0, 0), v(0.36, 0.2, 0.02), Color("fff4dc"), 0, 0.35).say(v(0, 0, 0.015), v(0, 0, 0), "ODD", 0.13, Color("6a2f6e")).at()
			m.light(v(0.3, 1.9, 0.3), Color("ffdca0"), 1.1, 3.0)
		"o_bench": # it came with the first one
			m.size = v(0.5, 0.4, 3.9)
			m.box(v(0, 0.38, 0), v(0.5, 0.07, 3.9), Color("a8683e"), 1)
			for z: float in [-1.75, 0.0, 1.75]: m.box(v(0, 0.17, z), v(0.4, 0.35, 0.08), Color("7a452a"), 1)
			m.box(v(0, 0.12, 0), v(0.3, 0.05, 3.5), Color("7a452a"), 1)
		"o_thing":
			m.size = v(0.4, 0.5, 0.4)
			match String(o.get("k", "")):
				"fog":
					m.cyl(v(0, 0, 0), 0.17, 0.17, 0.36, Color("b8ccd8"), 0, 0.12, 14).cyl(v(0, 0.36, 0), 0.14, 0.14, 0.07, Color("c8983a"), 0, 0.1, 14)
					for i in 6: m.ball(v(cos(i * 1.05) * 0.1, 0.08 + (i % 3) * 0.1, sin(i * 1.05) * 0.1), v(0.1, 0.07, 0.1), Color("eef4fa"), 15, 0.3)
					m.box(v(0, 0.17, 0.175), v(0.23, 0.15, 0.015), Color("fff4dc"), 0, 0.3).say(v(0, 0.17, 0.19), v(0, 0, 0), "FOG", 0.1, INKY)
				"horn":
					m.box(v(0, 0.04, 0), v(0.3, 0.08, 0.34), Color("6a3a24"), 1).bar(v(0, 0.08, -0.08), v(0, 0.22, -0.1), 0.04, Color("a8763a"))
					m.bar(v(0, 0.24, -0.2), v(0, 0.28, 0.06), 0.06, Color("e84a3a"), 0, 0.08, 12, 0.08).bar(v(0, 0.28, 0.06), v(0, 0.31, 0.24), 0.08, Color("e84a3a"), 0, 0.08, 14, 0.21).ball(v(0, 0.312, 0.245), v(0.18, 0.18, 0.02), INKY)
					m.ball(v(0, 0.24, -0.25), v(0.08, 0.08, 0.08), Color("2a2a34"))
				"umbrella": # it's in its stand
					m.cyl(v(0, 0, 0), 0.13, 0.15, 0.26, Color("3a6a8a"), 0, 0.05, 12).cyl(v(0, 0.24, 0), 0.03, 0.1, 0.24, Color("f0c83a"), 15, 0.12, 8).cyl(v(0, 0.48, 0), 0.1, 0.03, 0.08, Color("e85a5a"), 15, 0.12, 8)
					m.bar(v(0, 0.5, 0), v(0, 0.72, 0), 0.02, Color("6a3a24")).bar(v(0, 0.72, 0), v(0.06, 0.77, 0), 0.02, Color("6a3a24")).bar(v(0.06, 0.77, 0), v(0.11, 0.7, 0), 0.02, Color("6a3a24"))
				"sign":
					m.box(v(0, 0.03, 0), v(0.3, 0.06, 0.2), Color("6a3a24"), 1)
					for x: float in [-0.1, 0.1]: m.box(v(x, 0.2, 0), v(0.035, 0.36, 0.035), Color("a87a4a"), 1)
					m.box(v(0, 0.42, 0.03), v(0.46, 0.28, 0.03), Color("2a7a52"), 0, 0.12).box(v(0, 0.42, 0.045), v(0.42, 0.24, 0.012), Color("349060"), 0, 0.12)
					m.say(v(0, 0.46, 0.056), v(0, 0, 0), "MERTZ", 0.11, WHITE).say(v(0, 0.35, 0.056), v(0, 0, 0), "POP. 4", 0.07, Color("ffe8a0"))
				"clock":
					m.soft(v(0, 0.2, 0), v(0.4, 0.4, 0.14), 0.12, Color("7a4ab0"), 0, 0.05).cyl(v(0, 0, 0), 0.14, 0.1, 0.05, Color("5a3488"), 0, 0, 12)
					m.at(v(0, 0.21, 0.07), v(90, 0, 0)).cyl(v(0, 0, 0), 0.155, 0.15, 0.02, Color("fff4dc"), 0, 0.5, 18).at()
					for i in 12: m.ball(v(sin(i * TAU / 12) * 0.125, 0.21 + cos(i * TAU / 12) * 0.125, 0.095), v(0.012, 0.012, 0.006), INKY)
					m.bar(v(0, 0.21, 0.1), v(0.07, 0.24, 0.1), 0.012, INKY).bar(v(0, 0.21, 0.1), v(0.06, 0.12, 0.1), 0.009, INKY).ball(v(0, 0.43, 0), v(0.07, 0.05, 0.07), GOLD, 0, 0.1)
				"phone":
					m.soft(v(0, 0.09, 0), v(0.36, 0.18, 0.3), 0.07, Color("3ab0a0"), 0, 0.06).at(v(0, 0.17, 0.05), v(25, 0, 0)).cyl(v(0, 0, 0), 0.1, 0.09, 0.03, Color("fff4dc"), 0, 0.3, 14)
					for i in 8: m.ball(v(cos(i * 0.7) * 0.065, 0.032, sin(i * 0.7) * 0.065), v(0.014, 0.008, 0.014), INKY)
					m.at().bar(v(-0.17, 0.27, -0.06), v(0.17, 0.27, -0.06), 0.035, Color("2a8a7e"), 0, 0.06, 8)
					for x: float in [-0.18, 0.18]: m.ball(v(x, 0.24, -0.06), v(0.065, 0.055, 0.065), Color("2a8a7e"), 0, 0.06)
					for x: float in [-0.1, 0.1]: m.box(v(x, 0.2, -0.06), v(0.03, 0.09, 0.05), Color("3ab0a0"))
				"camera":
					m.soft(v(0, 0.16, 0), v(0.42, 0.28, 0.18), 0.05, Color("2a2a34")).box(v(0, 0.16, 0), v(0.43, 0.12, 0.185), Color("c87a4a"), 15).cyl(v(0.12, 0.29, 0), 0.03, 0.03, 0.04, Color("e84a3a"), 0, 0.3)
					m.at(v(0, 0.16, 0.08), v(90, 0, 0)).cyl(v(0, 0, 0), 0.1, 0.09, 0.1, Color("a8b0b8"), 0, 0.1).cyl(v(0, 0.1, 0), 0.07, 0.07, 0.01, Color("4a7ac0"), 0, 0.5).at().box(v(-0.12, 0.33, 0), v(0.12, 0.09, 0.1), Color("fff8e0"), 0, 0.5)
				_: # the ball
					m.cyl(v(0, 0, 0), 0.16, 0.1, 0.12, Color("c8983a"), 0, 0.1, 12).ball(v(0, 0.28, 0), v(0.18, 0.18, 0.18), Color("a8c8f0"), 0, 0.45).ball(v(0.05, 0.34, 0.12), v(0.05, 0.04, 0.03), WHITE, 0, 1.0).ball(v(-0.03, 0.24, 0.13), v(0.08, 0.05, 0.05), Color("c0a0f0"), 0, 0.6)
		_: return false
	return true
