class_name PartyProps
extends MotelProps
## Balloons, and what you'd have round a balloon: Dad, everybody he knows, and a boat.

const FOIL := Color("e8e4f4")
const STRING := Color("f0e6cc")


## One balloon, from the knot up. `up` is where its middle is.
static func _balloon(m: Kit.Mesher, up: Vector3, r: float, col: Color, tail := 1.6) -> void:
	m.ball(up, v(r, r * 1.12, r), col, 0, 0.22, 11, 18).ball(up + v(0, -r * 0.72, 0), v(r * 0.52, r * 0.62, r * 0.52), col, 0, 0.18, 8, 14)
	m.cyl(up + v(0, -r * 1.42, 0), r * 0.16, r * 0.05, r * 0.16, col.darkened(0.15), 0, 0.1, 9)
	m.ball(up + v(-r * 0.42, r * 0.5, r * 0.66), v(r * 0.13, r * 0.2, r * 0.07), Color.WHITE, 0, 0.9, 5, 8)
	if tail > 0.0:
		var from := up + v(0, -r * 1.4, 0)
		for i in 5: m.bar(from + v(sin(i * 1.5) * 0.07, -tail * i / 5.0, 0), from + v(sin((i + 1) * 1.5) * 0.07, -tail * (i + 1) / 5.0, 0), 0.022, STRING, 0, 0.15, 5)


## A bit of balloon that's been twisted off: a sausage, from here to there.
static func _twist(m: Kit.Mesher, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	for i in 5: m.ball(a.lerp(b, i / 4.0), Vector3.ONE * r * (1.0 - absf(i - 2) * 0.07), col, 0, 0.2, 7, 12)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("p_"): return false
	var c := Color(o.get("c", "e8584a"))
	var n := int(o.get("n", 0))
	match kind:
		"p_dad": # tied to his own suitcase, so as not to be any trouble. n is 1 when he's had his back rubbed
			var b: float = o.get("big", 1.0)
			var up: float = o.get("up", 0.0) # when he's off the ground, and there's somebody sitting on the suitcase
			var at_ := v(0, 1.1 + 1.45 * b + up, 0)
			m.size = v(0.8, 1.2, 0.8)
			_balloon(m, at_, b, Color("e04a40"), 0.0)
			var y0 := 0.62 + up * 0.35
			for i in 6: m.bar(v(sin(i * 1.3) * 0.05, lerpf(y0, up + 1.07, i / 6.0), 0), v(sin((i + 1) * 1.3) * 0.05, lerpf(y0, up + 1.07, (i + 1) / 6.0), 0), 0.025, STRING, 0, 0.15, 5)
			m.soft(v(0, y0 - 0.28, 0), v(0.8, 0.52, 0.32), 0.08, Color("8a5a38"), 16).box(v(0, y0 - 0.28, 0.165), v(0.1, 0.5, 0.02), GOLD).bar(v(-0.12, y0 - 0.02, 0), v(0.12, y0 - 0.02, 0), 0.035, INKY)
			var f := at_ + v(0, 0.12 * b, b * 0.93) # his face
			eyes(m, f + v(0, 0.12 * b, 0), 0.3 * b, 0.16 * b)
			for x: float in [-1.0, 1.0]:
				ring(m, f + v(x * 0.3 * b, 0.12 * b, 0.1 * b), 0.23 * b, 0.028 * b, INKY, 0.0, 14)
				m.bar(f + v(x * 0.14 * b, 0.45 * b, 0.0), f + v(x * 0.46 * b, 0.42 * b, -0.08 * b), 0.045 * b, Color("5a3a28"))
				m.ball(f + v(x * 0.13 * b, -0.19 * b, 0.06 * b), v(0.17, 0.09, 0.08) * b, Color("5a3a28"), 0, 0, 6, 10).ball(f + v(x * 0.3 * b, -0.22 * b, 0.0), v(0.1, 0.06, 0.06) * b, Color("5a3a28"), 0, 0, 5, 8)
			m.bar(f + v(-0.07 * b, 0.12 * b, 0.12 * b), f + v(0.07 * b, 0.12 * b, 0.12 * b), 0.025 * b, INKY)
			mouth(m, f + v(0, -0.36 * b, -0.02 * b), 0.2 * b, Color("7a1a1a"), 0.1 * b)
			var k := at_ + v(0, -1.36 * b, 0.12 * b) # a tie. It's a work day
			m.soft(k, v(0.2, 0.16, 0.12) * b, 0.03 * b, Color("2a5a8a")).at(k + v(0, -0.27 * b, 0.02 * b)).soft(v(0, 0, 0), v(0.24, 0.42, 0.07) * b, 0.03 * b, Color("3a7ab0"), 16).at()
			if n: # what's stuck to him
				m.at(at_ + v(-0.78 * b, 0.1 * b, 0.62 * b), v(0, -50, 20)).soft(v(0, 0, 0), v(0.18, 0.44, 0.06) * b, 0.03, Color("f0c040"), 16).soft(v(0.1 * b, -0.2 * b, 0), v(0.32, 0.16, 0.06) * b, 0.03, Color("f0c040"), 16)
				m.at(at_ + v(0.82 * b, 0.36 * b, 0.5 * b), v(0, 56, -14)).box(v(0, 0, 0), v(0.4, 0.52, 0.02) * b, Color("f8f0dc")).say(v(0, 0.08 * b, 0.02 * b), Vector3.ZERO, "MENU", 0.12 * b, INKY)
				m.at(at_ + v(0.15 * b, 1.16 * b, 0.1 * b)).ball(v(0, 0.1 * b, 0), v(0.3, 0.18, 0.2) * b, Color("d8a860"), 15).ball(v(0.27 * b, 0.22 * b, 0.05 * b), Vector3.ONE * 0.14 * b, Color("d8a860"), 15)
				for x: float in [0.2, 0.34]: m.cyl(v(x * b, 0.32 * b, 0.05 * b), 0.05 * b, 0.0, 0.12 * b, Color("c89850"), 0, 0, 4)
				m.at()
			m.light(at_ + v(0, 0, b * 1.4), Color("ffb0a0"), 1.6, 4.0 + b * 3.0)
		"p_balloon": # somebody small, with a face. n is the look on it
			m.size = v(0.3, 0.3, 0.3)
			_balloon(m, v(0, 2.3, 0), 0.52, c, 1.55)
			eyes(m, v(0, 2.4, 0.48), 0.15, 0.09)
			mouth(m, v(0, 2.14, 0.5), 0.1 if n else 0.07, Color("4a1a2a"), 0.05 if n != 2 else -0.04)
		"p_bunch": # nobody in particular, and quite a few of them
			m.size = v(0.5, 0.5, 0.5)
			for i in 7:
				var a := i * TAU / 6
				var q := v(cos(a) * 0.95, 3.2 + sin(i * 2.4) * 0.4, sin(a) * 0.95) if i < 6 else v(0, 4.1, 0)
				_balloon(m, q, 0.56, Dreamy.hue(i * 0.14 + n * 0.07), 0.0)
				m.bar(q + v(0, -0.78, 0), v(0, 0.5, 0), 0.02, STRING, 0, 0.12, 4)
			if not o.has("loose"): m.cyl(v(0, 0, 0), 0.34, 0.26, 0.5, Color("e8c860"), 16, 0.05, 10)
		"p_nine":
			m.size = v(0.6, 0.4, 0.4)
			var g := Color("f0c850")
			for i in 11:
				var a := i * TAU / 11
				m.ball(v(cos(a) * 0.46, 2.6 + sin(a) * 0.52, 0), v(0.24, 0.24, 0.2), g, 0, 0.35, 7, 10)
			for i in 6: m.ball(v(0.46 - i * i * 0.022, 2.5 - i * 0.24, 0), v(0.24, 0.24, 0.2), g, 0, 0.35, 7, 10)
			eyes(m, v(-0.02, 3.12, 0.2), 0.13, 0.085); mouth(m, v(0, 2.1, 0.2), 0.1)
			m.bar(v(0, 1.0, 0), v(0.05, 0, 0), 0.022, STRING, 0, 0.15, 5).bar(v(0.05, 1.3, 0), v(0, 1.0, 0), 0.022, STRING, 0, 0.15, 5)
		"p_poodle":
			m.size = v(0.6, 1.4, 1.0)
			var q := Color("f07ab0")
			for x: float in [-0.2, 0.2]:
				for z: float in [-0.42, 0.42]: _twist(m, v(x, 0.16, z), v(x, 0.72, z), 0.15, q)
			_twist(m, v(0, 0.86, -0.42), v(0, 0.86, 0.42), 0.2, q)
			_twist(m, v(0, 1.0, 0.48), v(0, 1.44, 0.56), 0.15, q)
			for x: float in [-1.0, 1.0]: _twist(m, v(x * 0.14, 1.6, 0.44), v(x * 0.34, 1.34, 0.4), 0.13, q)
			_twist(m, v(0, 1.62, 0.56), v(0, 1.52, 0.96), 0.14, q)
			_twist(m, v(0, 0.98, -0.52), v(0, 1.3, -0.7), 0.09, q); m.ball(v(0, 1.46, -0.76), Vector3.ONE * 0.2, q, 0, 0.2)
			eyes(m, v(0, 1.72, 0.72), 0.1, 0.07); m.ball(v(0, 1.56, 1.11), Vector3.ONE * 0.05, INKY)
		"p_getwell": # foil. It was bought for somebody who did
			m.size = v(0.4, 0.4, 0.3)
			m.ball(v(0, 2.4, 0), v(0.86, 0.86, 0.34), FOIL, 0, 0.35, 10, 20)
			ring(m, v(0, 2.4, 0), 0.84, 0.05, Color("70c0b0"), 0.2, 20)
			eyes(m, v(0, 2.56, 0.3), 0.17, 0.09); mouth(m, v(0, 2.36, 0.34), 0.09)
			m.say(v(0, 2.04, 0.34), v(8, 0, 0), "GET WELL SOON", 0.17, Color("2a8a7a"))
			m.bar(v(0, 1.56, 0), v(0, 0.36, 0), 0.022, STRING, 0, 0.15, 5).soft(v(0, 0.18, 0), v(0.4, 0.34, 0.4), 0.05, Color("70c0b0"), 16)
		"p_long":
			m.size = v(0.4, 1.4, 0.4)
			for i in 9: m.ball(v(sin(i * 0.7) * 0.16, 0.7 + i * 0.36, 0), v(0.26, 0.3, 0.26), Color("7ad060"), 0, 0.22, 7, 12)
			m.cyl(v(0, 0.24, 0), 0.03, 0.1, 0.2, Color("5aa848"))
			eyes(m, v(sin(5.6) * 0.16, 3.62, 0.24), 0.12, 0.08); mouth(m, v(sin(5.6) * 0.16, 3.42, 0.26), 0.08)
		"p_pin": # n is 1 when there's something for it to hold up
			m.size = v(0.4, 1.4, 0.4)
			m.cyl(v(0, 0, 0), 0.015, 0.07, 0.5, Color("c8ccd8"), 0, 0.2, 8).cyl(v(0, 0.5, 0), 0.07, 0.07, 0.75, Color("d8dce8"), 0, 0.2, 8)
			m.ball(v(0, 1.6, 0), v(0.4, 0.38, 0.4), Color("50a0e0"), 0, 0.12, 10, 16)
			eyes(m, v(0, 1.66, 0.35), 0.14, 0.09); mouth(m, v(0, 1.45, 0.37), 0.06, Color("1a2a5a"), -0.03 if n == 0 else 0.05)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.06, 1.0, 0), v(x * 0.4, 1.24 if n else 0.8, 0.14), 0.035, Color("d8dce8"))
			if n == 0: m.at(v(0, 0.92, 0.2), v(-12, 0, 0)).box(v(0, 0, 0), v(0.44, 0.32, 0.03), Color("fff4e0")).say(v(0, 0, 0.02), Vector3.ZERO, "HI", 0.16, Color("c04a5a")).at()
		"p_banner":
			m.size = v(8.0, 3.0, 0.3)
			for x: float in [-4.6, 4.6]: m.cyl(v(x, 0, 0), 0.12, 0.09, 4.6, Color("f0e0c0"), 1).ball(v(x, 4.7, 0), Vector3.ONE * 0.22, GOLD, 0, 0.2)
			if n: m.soft(v(0, 0.3, 0), v(5.0, 0.5, 1.1), 0.24, Color("fff4e0"), 15).soft(v(1.4, 0.5, 0.2), v(1.8, 0.4, 0.9), 0.2, Color("fff4e0"), 15)
			else: m.box(v(0, 3.6, 0), v(9.0, 1.5, 0.08), Color("fff4e0"), 15, 0.12).say(v(0, 3.58, 0.06), Vector3.ZERO, str(o.get("words", "HI, SWEETHEART")), 1.0, Color("d04a5a"))
		"p_thermo": # everybody's told not to touch it. n is how far up it's been turned
			m.size = v(1.0, 2.4, 0.4)
			m.soft(v(0, 1.3, 0), v(1.9, 2.6, 0.36), 0.12, Color("f4ecd8")).cyl(v(0, 0, 0), 0.9, 0.7, 0.2, Color("d8c8a8"))
			m.at(v(0, 1.6, 0.2), v(90, 0, 0)).cyl(v(0, 0, 0), 0.66, 0.6, 0.12, GOLD, 0, 0.1, 22).at()
			m.at(v(0, 1.6, 0.36), v(0, 0, -100.0 if n else 40.0)).box(v(0, 0.26, 0), v(0.09, 0.5, 0.05), Color("d83a3a") if n else Color("3a8ab0")).at()
			m.say(v(0, 0.6, 0.19), Vector3.ZERO, "91" if n else "68", 0.42, Color("d83a3a") if n else Color("3a8ab0"))
			m.say(v(0, 2.42, 0.19), Vector3.ZERO, "DO NOT TOUCH. - DAD", 0.17, INKY)
		"p_puff": # the edge of a cloud, where it's not made its mind up
			m.size = v(0, 0, 0)
			for i in 11:
				var a := i * 2.4 + n
				var r := 0.9 + fmod(i * 0.37 + n * 0.21, 1.0) * 1.1
				m.ball(v(cos(a) * (3.4 - r), r * 0.36, sin(a) * (1.9 - r * 0.4)), v(r * 1.25, r, r), Color("fffaff").lerp(Color("ffdce8"), (i % 4) * 0.16), 0, 0.14, 9, 15)
		"p_cake": # there's always cake. There's always just about to be cake
			m.size = v(2.6, 2.2, 2.6)
			m.cyl(v(0, 0, 0), 0.3, 0.2, 0.9, Color("c89058"), 1).cyl(v(0, 0.86, 0), 1.7, 1.7, 0.12, Color("fff4e0"), 15, 0.05, 24)
			for i in 12: m.ball(v(cos(i * TAU / 12) * 1.68, 0.8, sin(i * TAU / 12) * 1.68), v(0.3, 0.2, 0.3), Color("e8506a") if i % 2 else Color("fff4e0"), 15, 0.05, 6, 9)
			for i in 3:
				m.cyl(v(0, 0.98 + i * 0.5, 0), 1.15 - i * 0.32, 1.15 - i * 0.32, 0.5, Color(["ffc0d0", "fff0dc", "a0e0e8"][i]), 0, 0.1, 22)
				for j in 12 - i * 2: m.ball(v(cos(j * TAU / (12 - i * 2)) * (1.15 - i * 0.32), 1.48 + i * 0.5, sin(j * TAU / (12 - i * 2)) * (1.15 - i * 0.32)), Vector3.ONE * 0.12, Color("fffaf0"), 0, 0.15, 5, 8)
			for i in 9:
				var q := v(cos(i * 0.7) * 0.36, 2.46, sin(i * 0.7) * 0.36)
				m.cyl(q, 0.04, 0.04, 0.34, Dreamy.hue(i * 0.11), 0, 0.2, 6).ball(q + v(0, 0.44, 0), v(0.07, 0.12, 0.07), Color("ffd060"), 0, 2.0, 5, 7)
			m.light(v(0, 3.6, 0.6), Color("ffd890"), 1.6, 6.0)
		"p_arch":
			m.size = v(0, 0, 0)
			for i in 19:
				var a := i * PI / 18
				var q := v(cos(a) * 4.2, sin(a) * 5.0 + 0.3, 0)
				for j in 2: m.ball(q + v(sin(i * 2.1 + j * 3) * 0.3, cos(i * 1.7) * 0.2, j * 0.5 - 0.25), Vector3.ONE * (0.5 + (i * 7 + j * 3) % 4 * 0.07), Dreamy.hue((i * 3 + j * 2) % 7 * 0.14), 0, 0.2, 7, 11)
		"p_castle": # it's got a face too, but it's asleep
			m.size = v(9.0, 5.0, 7.0)
			m.soft(v(0, 0.6, 0), v(9.0, 1.2, 7.0), 0.5, Color("f0c040"), 0, 0.1)
			for x: float in [-3.8, 3.8]:
				for z: float in [-2.8, 2.8]: m.cyl(v(x, 0.8, z), 0.8, 0.8, 4.2, Color("5a8ae0"), 0, 0.12, 14).cyl(v(x, 5.0, z), 1.05, 0.0, 1.8, Color("e0506a"), 0, 0.12, 14)
			m.soft(v(0, 2.5, -2.8), v(7.0, 2.8, 0.9), 0.4, Color("7ab8f0"), 0, 0.1)
			for x: float in [-3.8, 3.8]: m.soft(v(x, 1.8, 0), v(0.9, 1.6, 5.0), 0.4, Color("7ab8f0"), 0, 0.1)
			for x: float in [-0.8, 0.8]: m.bar(v(x - 0.4, 2.9, -2.3), v(x + 0.4, 2.8, -2.3), 0.08, INKY)
			mouth(m, v(0, 2.1, -2.3), 0.5, INKY)
		"p_giant": # the big ones, that come out for parades
			m.size = v(0, 0, 0)
			if n == 0: # a dog, twisted
				var q := Color("f0903a")
				for x: float in [-1.5, 1.5]:
					for z: float in [-3.4, 3.4]: _twist(m, v(x, 1.0, z), v(x, 5.0, z), 1.2, q)
				_twist(m, v(0, 6.2, -3.4), v(0, 6.2, 3.4), 1.6, q); _twist(m, v(0, 7.4, 3.9), v(0, 10.4, 4.4), 1.2, q)
				for x: float in [-1.0, 1.0]: _twist(m, v(x * 1.1, 12.0, 3.6), v(x * 2.6, 10.0, 3.2), 1.0, q)
				_twist(m, v(0, 11.8, 4.4), v(0, 11.0, 7.6), 1.15, q); _twist(m, v(0, 7.4, -4.2), v(0, 10.2, -5.6), 0.7, q)
				eyes(m, v(0, 12.7, 5.6), 0.8, 0.5); m.ball(v(0, 11.4, 8.6), Vector3.ONE * 0.42, INKY)
			elif n == 1: # a duck
				var q := Color("f4d040")
				m.ball(v(0, 4.4, 0), v(4.0, 3.4, 5.2), q, 0, 0.18, 14, 24).ball(v(0, 9.4, 3.0), v(2.6, 2.6, 2.6), q, 0, 0.18, 12, 20).ball(v(0, 6.6, -4.4), v(1.4, 1.6, 1.8), q, 0, 0.18)
				for x: float in [-1.0, 1.0]: m.ball(v(x * 3.8, 4.8, -0.4), v(0.8, 1.9, 3.0), q.darkened(0.08), 0, 0.15, 9, 14)
				m.ball(v(0, 8.8, 5.8), v(1.5, 0.5, 1.4), Color("f08030"), 0, 0.15); eyes(m, v(0, 10.2, 5.2), 1.1, 0.5)
			else: # a whale
				var q := Color("5a90e0")
				m.ball(v(0, 5.0, 0), v(3.8, 3.6, 7.0), q, 0, 0.18, 14, 24).ball(v(0, 3.4, 1.2), v(3.2, 2.4, 5.4), Color("e0ecf8"), 0, 0.15, 12, 20)
				m.ball(v(0, 6.4, -7.2), v(1.2, 1.0, 2.6), q, 0, 0.18)
				for x: float in [-1.0, 1.0]: m.ball(v(x * 1.8, 7.4, -9.4), v(2.0, 0.5, 1.2), q, 0, 0.18).ball(v(x * 4.0, 3.6, 1.6), v(1.6, 0.4, 1.0), q, 0, 0.18)
				eyes(m, v(0, 5.6, 6.2), 2.0, 0.55); mouth(m, v(0, 4.0, 6.6), 1.4, INKY, 0.5)
			m.light(v(0, 6, 8), Color("ffe0c0"), 1.6, 16.0)
			for q: Vector3 in [v(-3, 0, 3), v(3, 0, -3)]: m.bar(q + v(0, 4.5, 0), q * 1.5 + v(0, -6.0, 0), 0.06, STRING, 0, 0.1, 5)
		"p_boat": # n is 0 under its sheet, 1 when it's been shown
			m.size = v(2.4, 1.6, 5.6)
			if n == 0:
				m.soft(v(0, 0.95, 0), v(2.7, 1.7, 6.2), 0.6, Color("e8e0d0"), 15).soft(v(0, 1.9, 1.2), v(0.7, 0.9, 0.7), 0.3, Color("e8e0d0"), 15)
			else:
				var q := Color("2a7a8a")
				for i in 9: # planks, bent round
					var z0 := -2.6 + i * 0.6
					var w0 := 1.1 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, z0) / 2.9, 2.0)))
					var w1 := 1.1 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, z0 + 0.6) / 2.9, 2.0)))
					for x: float in [-1.0, 1.0]:
						for j in 4:
							var y := 0.3 + j * 0.3
							var s := 0.62 + j * 0.13
							m.bar(v(x * w0 * s, y, z0), v(x * w1 * s, y, z0 + 0.6), 0.16, q if j != 2 else Color("f4ecd8"), 1, 0.06, 6)
					m.bar(v(-w0 * 0.6, 0.24, z0 + 0.3), v(w0 * 0.6, 0.24, z0 + 0.3), 0.2, Color("a87848"), 1, 0, 5)
				m.box(v(0, 0.75, -2.6), v(2.0, 1.1, 0.14), q, 1, 0.06).say(v(0, 0.86, -2.69), v(0, 180, 0), "HI, SWEETHEART", 0.24, Color("fff4e0"))
				for z: float in [-1.4, 0.2]: m.box(v(0, 0.86, z), v(1.9, 0.1, 0.46), Color("c89058"), 1)
				for x: float in [-1.0, 1.0]: m.say(v(x * 1.32, 0.96, -0.9), v(0, x * 90, 0), "HI, SWEETHEART", 0.3, Color("d04a5a"))
				m.light(v(0, 1.6, 0), Color("ffe0a0"), 1.2, 6.0)
		"p_tank": # helium. It knows it sounds like that
			m.size = v(1.0, 2.0, 1.0)
			m.cyl(v(0, 0, 0), 0.5, 0.5, 1.6, Color("e070a0"), 0, 0.08, 16).ball(v(0, 1.6, 0), v(0.5, 0.36, 0.5), Color("e070a0"), 0, 0.08).cyl(v(0, 1.9, 0), 0.12, 0.12, 0.24, Color("c8ccd8")).bar(v(0, 2.06, 0), v(0.34, 2.06, 0.1), 0.05, Color("c8ccd8"))
			eyes(m, v(0, 1.3, 0.47), 0.17, 0.1); mouth(m, v(0, 1.02, 0.5), 0.06)
		_: return false
	return true
