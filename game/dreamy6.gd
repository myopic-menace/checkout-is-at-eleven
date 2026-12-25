class_name Dreamy6
extends Dreamy5
## What the last lot of dreams is made of: balloons in a jam, a lift with weather in it, a museum of ordinary things,
## a lighthouse on the clouds, the best china, a very big sleeping bag, and whoever's in Room 11.

const BLUE := Color("2a56b0")
const CHINA := Color("f4f6ff")


## Little blue flowers, for china. All the way round, `n` of them, `r` out and `y` up.
static func _posy(m: Kit.Mesher, c: Vector3, r: float, n: int, s: float) -> void:
	for i in n:
		var a := i * TAU / n
		var q := c + v(sin(a) * r, 0, cos(a) * r)
		m.ball(q, v(s, s, s), BLUE, 0, 0.08, 5, 8)
		for x: float in [-1.0, 1.0]: m.ball(q + v(cos(a) * x * s * 1.5, s * 0.5, -sin(a) * x * s * 1.5), v(s * 0.6, s * 0.4, s * 0.6), BLUE.lightened(0.25), 0, 0.08, 4, 7)


static func _cup(m: Kit.Mesher, p: Vector3, s: float) -> void:
	m.cyl(p, 0.62 * s, 0.7 * s, 0.07 * s, CHINA, 0, 0.12, 14).cyl(p + v(0, 0.07, 0) * s, 0.24 * s, 0.46 * s, 0.5 * s, CHINA, 0, 0.12, 14)
	m.cyl(p + v(0, 0.55, 0) * s, 0.42 * s, 0.42 * s, 0.03 * s, Color("8a5030"), 0, 0.05, 12)
	ring(m, p + v(0.5, 0.34, 0) * s, 0.15 * s, 0.045 * s, CHINA, 0.12, 9)
	_posy(m, p + v(0, 0.36, 0) * s, 0.4 * s, 5, 0.06 * s)


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	m.size = v(0.1, 0.1, 0.1)
	match kind:
		# ---- balloons
		"d_tenement":
			var h: float = o.get("h", 9.0)
			var w: float = o.get("w", 8.0)
			m.size = v(w, h, 6)
			m.box(v(0, h / 2, 0), v(w, h, 6), c, 2).box(v(0, h + 0.2, 0), v(w + 0.6, 0.5, 6.6), c.lightened(0.2), 13).box(v(0, 1.9, 3.1), v(w + 0.2, 0.25, 0.4), c.lightened(0.25), 13)
			for j in range(1, int(h / 2.1)):
				for i in int(w / 1.7):
					var q := v(-w / 2 + 1.1 + i * 1.7, 0.9 + j * 2.1, 3.02)
					var on := (i * 7 + j * 5 + n) % 4 != 0
					m.box(q, v(0.9, 1.3, 0.1), Color("ffc870") if on else Color("22304a"), 0, 1.0 if on else 0.0).box(q + v(0, -0.75, 0.1), v(1.1, 0.12, 0.3), c.lightened(0.3), 13)
			m.box(v(-w / 4, 0.95, 3.05), v(1.2, 1.9, 0.14), Color("2a7a72"), 1).ball(v(-w / 4, 2.4, 3.4), Vector3.ONE * 0.18, Color("ffd890"), 0, 1.8)
			m.box(v(w / 4, h + 1.0, -1), v(0.9, 1.4, 0.9), c.darkened(0.2), 2)
		"d_balloon": # tied on at the bottom, so it goes up from there
			var r: float = o.get("r", 3.0)
			m.size = v(0, 0, 0)
			var a := Color(o.get("a", "d84a40"))
			var b := Color(o.get("b", "f4e8d0"))
			var up := v(0, 3.4 + r, 0)
			for i in 12: # gores
				var q := i * TAU / 12
				m.ball(up + v(sin(q), 0, cos(q)) * r * 0.26, v(r * 0.78, r * 1.06, r * 0.78), a if i % 2 else b, 15, 0.16, 9, 14)
			if o.has("words"):
				m.box(up + v(0, 0, r * 1.03), v(r * maxf(1.75, str(o.words).length() * 0.128 + 0.1), r * 0.62, 0.12), Color("fff8e8"), 15, 0.3).say(up + v(0, 0, r * 1.03 + 0.08), v(0, 0, 0), str(o.words), r * 0.26, INKY)
			m.cyl(up + v(0, -r * 1.16, 0), 0.24, 0.4, 0.4, a, 15, 0.1, 10)
			m.bar(v(0, 0, 0), up + v(0, -r * 1.12, 0), 0.05, Color("e8d8b0"))
			m.light(up + v(0, 0, r), a.lightened(0.4), 1.4, r * 2.6)
		"d_traffic":
			m.size = v(0.6, 3.6, 0.6)
			m.cyl(v(0, 0, 0), 0.3, 0.12, 0.4, INKY).bar(v(0, 0, 0), v(0, 2.4, 0), 0.09, Color("3a4a44")).soft(v(0, 3.1, 0), v(0.75, 1.9, 0.6), 0.16, Color("e0b030"))
			for i in 3: m.ball(v(0, 3.7 - i * 0.58, 0.28), v(0.22, 0.22, 0.1), [Color("ff4a40"), Color("ffc040"), Color("50e070")][i], 0, 2.2 if i == n else 0.1)
			eyes(m, v(0, 4.2, 0.12), 0.16, 0.12)
		"d_bike":
			m.size = v(0, 0, 0)
			for z: float in [-0.55, 0.6]: m.at(v(0, 0.38, z), v(0, 90, 0)); ring(m, v(0, 0, 0), 0.36, 0.05, INKY, 0.0, 14); ring(m, v(0, 0, 0), 0.3, 0.02, Color("d8dce4"), 0.2, 14); m.at()
			for q: Array in [[v(0, 0.38, -0.55), v(0, 0.85, -0.2)], [v(0, 0.85, -0.2), v(0, 0.85, 0.4)], [v(0, 0.85, 0.4), v(0, 0.38, 0.6)], [v(0, 0.4, 0.0), v(0, 0.85, 0.4)], [v(0, 0.4, 0.0), v(0, 0.85, -0.2)], [v(0, 0.85, 0.4), v(0, 1.08, 0.42)]]: m.bar(q[0], q[1], 0.045, Color("d83a3a"), 0, 0.1)
			m.soft(v(0, 0.92, -0.24), v(0.24, 0.1, 0.36), 0.05, INKY).bar(v(-0.3, 1.1, 0.36), v(0.3, 1.1, 0.36), 0.035, Color("d8dce4")).soft(v(0, 0.95, 0.72), v(0.5, 0.34, 0.36), 0.05, Color("b8844a"), 15)
			for i in 4: m.at(v(-0.15 + i * 0.1, 1.14, 0.72), v(0, 0, i * 8 - 12)).cyl(v(0, 0, 0), 0.06, 0.06, 0.34, WHITE, 0, 0.1, 7).at()
		"d_news":
			m.size = v(0.8, 0.5, 0.7)
			for i in 6: m.box(v(sin(i * 2.0) * 0.04, 0.05 + i * 0.08, 0), v(0.8, 0.07, 0.6), Color("f0ead8") if i % 2 else Color("ddd4c0"))
			m.bar(v(-0.42, 0.52, 0), v(0.42, 0.52, 0), 0.025, Color("c83a3a")).say(v(0, 0.54, 0.05), v(-90, 0, 0), "NEWS", 0.22, INKY)
		"d_rolled": # one paper, for throwing. It's got a rubber band on
			m.size = v(0.8, 0.3, 0.3)
			m.at(v(-0.42, 0, 0), v(0, 0, -90)).cyl(v(0, 0, 0), 0.17, 0.17, 0.84, Color("f0ead8"), 0, 0.1, 10).cyl(v(0, 0.38, 0), 0.19, 0.19, 0.08, Color("c83a3a"), 0, 0.1, 10).at()
		"d_newspress": # and it's got a face, since it's got a mouth
			m.size = v(5, 3.6, 3)
			m.soft(v(0, 1.4, 0), v(5.0, 2.6, 2.8), 0.4, Color("2a4a52"), 13).box(v(0, 0.2, 0), v(5.4, 0.4, 3.2), INKY, 13)
			for x: float in [-1.4, 0.0, 1.4]: m.at(v(x, 2.9, 0.2), v(90, 0, 0)).cyl(v(0, -1.2, 0), 0.55, 0.55, 2.4, Color("c8963c"), 0, 0.08, 14).at()
			eyes(m, v(0, 2.1, 1.42), 0.6, 0.34); m.box(v(0, 1.0, 1.42), v(2.6, 0.5, 0.14), INKY).at(v(0, 0.86, 1.9), v(24, 0, 0)).box(v(0, 0, 0), v(2.2, 0.06, 1.2), Color("f4ecd8"), 0, 0.2).at()
			m.light(v(0, 2.6, 2.6), Color("ffd8a0"), 2.0, 8.0)
		# ---- the lift
		"d_liftcage":
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0.02, 0), 1.9, 1.9, 0.12, Color("a8483a"), 4, 0.05, 20)
			for i in 12:
				var a := i * TAU / 12 + 0.26
				if i in [0, 11]: continue
				m.bar(v(sin(a) * 1.8, 0, cos(a) * 1.8), v(sin(a) * 1.8, 3.4, cos(a) * 1.8), 0.05, GOLD, 0, 0.25)
			ring(m, v(0, 3.4, 0), 1.8, 0.1, GOLD, 0.3, 20, true); m.cyl(v(0, 3.4, 0), 1.9, 0.3, 1.1, GOLD, 0, 0.2, 16).ball(v(0, 4.6, 0), Vector3.ONE * 0.28, GOLD, 0, 0.4)
			m.bar(v(0, 4.6, 0), v(0, 40, 0), 0.07, INKY).light(v(0, 2.8, 0), Color("ffd070"), 2.6, 8.0)
			m.box(v(1.3, 1.3, 0.9), v(0.4, 0.9, 0.1), Color("6a3a24"), 1)
			for i in 6: m.ball(v(1.22 + (i % 2) * 0.16, 1.0 + (i / 2) * 0.26, 0.97), Vector3.ONE * 0.06, Color("ffe8a0"), 0, 1.4)
		"d_shaftrail": # what it runs up, with a rung every so often to count
			m.size = v(0, 0, 0)
			var rh: float = o.get("h", 40.0) + 6.0
			for x: float in [-1.0, 1.0]: m.bar(v(-1.75 + x * 1.5, -5, -1.75 - x * 1.5), v(-1.75 + x * 1.5, rh, -1.75 - x * 1.5), 0.09, INKY)
			for i in int((rh + 5.0) / 1.6): m.bar(v(-3.25, -5 + i * 1.6, -0.25), v(-0.25, -5 + i * 1.6, -3.25), 0.05, GOLD.darkened(0.45))
		"d_landing": # a floor, seen from the elevator: it's all on the far side of it
			m.size = v(0, 0, 0)
			var gc := Color(str(o.get("c", "8a3a40")))
			m.cyl(v(-5.0, -0.5, -5.0), 5.6, 5.4, 1.0, gc, int(o.get("pat", 4)), 0.05, 28)
			m.cyl(v(-5.0, -1.1, -5.0), 5.2, 3.6, 0.5, gc.darkened(0.4), 9, 0.05, 28)
			for x: float in [-1.4, 1.4]: # and the gate
				m.bar(v(-1.45 + x, 0, -1.45 - x), v(-1.45 + x, 2.6, -1.45 - x), 0.08, GOLD, 0, 0.2)
			m.bar(v(-2.85, 2.6, -0.05), v(-0.05, 2.6, -2.85), 0.09, GOLD, 0, 0.2).ball(v(-1.45, 2.9, -1.45), Vector3.ONE * 0.24, Color("ffe08a"), 0, 1.4)
			m.light(v(-4.4, 3.4, -4.4), Color("ffd8a0"), 2.0, 9.0)
		"d_arch": # what's holding the floors up
			m.size = v(0, 0, 0)
			var w: float = o.get("w", 12.0)
			for x: float in [-1.0, 1.0]: m.box(v(x * w / 2, -5.0, 0), v(1.1, 10, 1.6), Color("a89474"), 13)
			for i in 9:
				var a := PI * i / 8.0
				m.at(v(cos(a) * w * 0.46, -4.6 + sin(a) * 3.6, 0), v(0, 0, rad_to_deg(a) + 90)).box(v(0, 0, 0), v(w * 0.2, 0.7, 1.4), Color("c0aa84"), 13).at()
		"d_rider": # people who want a different floor
			m.size = v(0.9, 1.6, 0.8)
			match n:
				0: # a penguin, in shorts
					m.ball(v(0, 0.75, 0), v(0.5, 0.72, 0.42), Color("22283a"), 15).ball(v(0, 0.68, 0.14), v(0.38, 0.6, 0.34), WHITE, 15, 0.08).ball(v(0, 1.42, 0), v(0.34, 0.32, 0.32), Color("22283a"), 15)
					eyes(m, v(0, 1.48, 0.24), 0.13, 0.1); m.cyl(v(0, 1.36, 0.3), 0.08, 0.02, 0.2, Color("f0a030"), 0, 0.2).ball(v(0, 1.34, 0.4), v(0.09, 0.06, 0.16), Color("f0a030"), 0, 0.2)
					m.soft(v(0, 0.3, 0), v(0.95, 0.4, 0.85), 0.14, Color("e84a6a"), 8, 0.08)
					for x: float in [-1.0, 1.0]: m.soft(v(x * 0.2, 0.05, 0.16), v(0.28, 0.1, 0.44), 0.05, Color("f0a030")).ball(v(x * 0.52, 0.8, 0), v(0.1, 0.42, 0.22), Color("22283a"), 15)
				1: # a cactus, in a scarf and a bobble hat
					m.cyl(v(0, 0, 0), 0.4, 0.5, 0.5, Color("c86a40"), 0, 0.0, 12).ball(v(0, 1.05, 0), v(0.4, 0.75, 0.4), Color("4a8a4a"), 15, 0.06)
					for x: float in [-1.0, 1.0]: m.bar(v(x * 0.3, 0.95, 0), v(x * 0.66, 1.0, 0), 0.13, Color("4a8a4a"), 15, 0.06, 8).ball(v(x * 0.7, 1.22, 0), v(0.14, 0.3, 0.14), Color("4a8a4a"), 15, 0.06)
					eyes(m, v(0, 1.36, 0.34), 0.14, 0.1); ring(m, v(0, 0.98, 0), 0.4, 0.12, Color("d84a4a"), 0.05, 14, true, 15); m.ball(v(0, 1.75, 0), v(0.38, 0.26, 0.38), Color("3a6ab0"), 15, 0.05).ball(v(0, 2.02, 0), Vector3.ONE * 0.13, WHITE, 15, 0.1)
				2: # a deckchair
					m.bar(v(-0.42, 0, 0.5), v(-0.42, 1.5, -0.5), 0.05, Color("c89a60"), 1).bar(v(0.42, 0, 0.5), v(0.42, 1.5, -0.5), 0.05, Color("c89a60"), 1).bar(v(-0.42, 0, -0.5), v(-0.42, 0.8, 0.4), 0.05, Color("c89a60"), 1).bar(v(0.42, 0, -0.5), v(0.42, 0.8, 0.4), 0.05, Color("c89a60"), 1)
					m.at(v(0, 0.86, -0.02), v(-34, 0, 0)).box(v(0, 0, 0), v(0.8, 1.35, 0.05), Color("f0c040"), 8, 0.1).at()
					eyes(m, v(0, 1.3, -0.12), 0.18, 0.13); m.bar(v(-0.12, 0.98, 0.12), v(0.12, 0.98, 0.12), 0.03, INKY)
				3: # an owl, with a briefcase
					m.ball(v(0, 0.75, 0), v(0.48, 0.7, 0.42), Color("8a6a4a"), 15).ball(v(0, 0.65, 0.16), v(0.32, 0.5, 0.3), Color("d8c09a"), 15).ball(v(0, 1.4, 0), v(0.44, 0.36, 0.38), Color("8a6a4a"), 15)
					eyes(m, v(0, 1.45, 0.28), 0.2, 0.19); m.ball(v(0, 1.3, 0.4), v(0.06, 0.1, 0.08), Color("f0b040"))
					for x: float in [-1.0, 1.0]: m.at(v(x * 0.3, 1.72, 0), v(0, 0, x * -20)).cyl(v(0, 0, 0), 0.1, 0.0, 0.3, Color("6a4e34"), 15).at()
					m.soft(v(0.62, 0.35, 0.1), v(0.2, 0.44, 0.6), 0.06, Color("5a3220"), 1)
		"d_snowman":
			m.size = v(1.2, 2, 1.2)
			m.ball(v(0, 0.6, 0), v(0.75, 0.68, 0.75), WHITE, 15, 0.12).ball(v(0, 1.55, 0), v(0.5, 0.48, 0.5), WHITE, 15, 0.12)
			eyes(m, v(0, 1.66, 0.42), 0.16, 0.08); m.at(v(0, 1.52, 0.46), v(90, 0, 0)).cyl(v(0, 0, 0), 0.08, 0.0, 0.42, Color("f08030")).at().cyl(v(0, 1.95, 0), 0.5, 0.5, 0.06, INKY).cyl(v(0, 2.0, 0), 0.32, 0.32, 0.45, INKY)
		"d_tallphone": # at the very top, where there's nobody to see
			m.size = v(1.4, 2.8, 1.4)
			m.box(v(0, 0.1, 0), v(1.7, 0.2, 1.7), Color("a8483a")).box(v(0, 2.9, 0), v(1.7, 0.4, 1.7), Color("c8503e")).box(v(0, 1.4, -0.75), v(1.5, 2.6, 0.1), Color("c8503e"))
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.78, 0, 0.78), v(x * 0.78, 2.8, 0.78), 0.07, Color("c8503e")).bar(v(x * 0.78, 0, -0.78), v(x * 0.78, 2.8, -0.78), 0.07, Color("c8503e"))
			m.soft(v(0, 1.5, -0.55), v(0.7, 0.9, 0.3), 0.08, INKY).bar(v(-0.3, 1.9, -0.3), v(0.3, 1.9, -0.3), 0.08, INKY).light(v(0, 2.5, 0.3), Color("ffe0a0"), 2.8, 8.0)
		# ---- the museum
		"d_plinth":
			var w: float = o.get("w", 7.0)
			m.size = v(w, 1.4, w)
			for i in 3: m.box(v(0, 0.24 + i * 0.44, 0), v(w - i * 0.9, 0.46, w - i * 0.9), Color("b8a888").lightened(i * 0.08), 13)
			for x: float in [-1.0, 1.0]: m.ball(v(x * w * 0.4, 1.0, w * 0.4), Vector3.ONE * 0.24, Color("ffd080"), 0, 1.6)
			if o.has("words"): m.box(v(0, 0.55, w / 2 + 0.04), v(w * 0.8, 0.95, 0.1), GOLD, 0, 0.15).say(v(0, 0.55, w / 2 + 0.11), v(0, 0, 0), str(o.words), 0.78, INKY)
			m.light(v(0, 2.0, w * 0.5), Color("ffc878"), 2.4, w * 1.6)
		"d_bigspoonup":
			m.size = v(0, 0, 0)
			for i in 14:
				var k := i / 13.0
				m.ball(v(sin(k * 2.6) * 0.5, k * 9.0, 0), v(0.95 - k * 0.55, 0.62, 0.34 - k * 0.12), Color("c8ccd8"), 0, 0.1, 7, 12)
			m.at(v(0.3, 11.6, 0.1), v(-8, 0, -6)).ball(v(0, 0, 0), v(2.1, 3.0, 0.62), Color("d0d4e0"), 0, 0.12, 12, 20).ball(v(0, 0.1, 0.36), v(1.7, 2.5, 0.42), Color("8a94b0"), 0, 0.2, 10, 18).ball(v(-0.6, 0.9, 0.7), v(0.3, 0.7, 0.12), WHITE, 0, 0.8).at()
		"d_bigshoe":
			m.size = v(0, 0, 0)
			var k := Color("9a5a34")
			m.soft(v(0, 0.35, 0), v(9.6, 0.7, 3.8), 0.3, Color("5a3420"), 1).soft(v(-3.6, 0.0, 0), v(2.6, 1.0, 3.6), 0.2, Color("4a2a1a"), 1)
			m.ball(v(2.6, 1.6, 0), v(2.5, 1.5, 1.8), k, 0, 0.06, 10, 18).soft(v(-1.8, 2.2, 0), v(5.4, 3.0, 3.3), 0.9, k, 0, 0.06).soft(v(-2.8, 3.9, 0), v(3.0, 1.0, 2.5), 0.4, k.darkened(0.5), 0)
			for i in 4:
				var q := v(1.5 - i * 0.8, 3.0 + i * 0.36, 0)
				m.bar(q + v(0, -0.1, -0.9), q + v(-0.35, 0.05, 0.9), 0.12, Color("e8d8b0"), 15, 0.05)
			for x: float in [-1.0, 1.0]: m.at(v(-0.7, 4.3, x * 0.7), v(x * 40, 0, 0)); ring(m, v(0, 0, 0), 0.65, 0.12, Color("e8d8b0"), 0.05, 12); m.at()
		"d_bigcuptea":
			m.size = v(0, 0, 0)
			_cup(m, v(0, 0, 0), 4.6)
			for i in 5: m.ball(v(sin(i * 1.4) * 0.7, 3.6 + i * 0.8, cos(i * 1.7) * 0.5), Vector3.ONE * (0.55 - i * 0.05), Color("f4f0ff"), 15, 0.3, 7, 11)
		"d_bigkey": # it doesn't fit anything
			m.size = v(0, 0, 0)
			m.at(v(0, 0, 0), v(0, 0, 8)); m.bar(v(0, 0, 0), v(0, 6.2, 0), 0.4, Color("c8963c"), 0, 0.12, 10); ring(m, v(0, 7.6, 0), 1.35, 0.4, Color("c8963c"), 0.12, 18)
			for i in 3: m.box(v(0.8, 0.6 + i * 0.85, 0), v(1.2 - (i % 2) * 0.4, 0.5, 0.5), Color("c8963c"), 0, 0.12)
			m.at()
		"d_bigbutton":
			m.size = v(0, 0, 0)
			m.at(v(0, 2.7, 0), v(90 - 12, 0, 0)).cyl(v(0, -0.3, 0), 2.6, 2.6, 0.6, Color("c84a5a"), 0, 0.1, 24)
			ring(m, v(0, 0.32, 0), 2.25, 0.24, Color("e07080"), 0.12, 24, true)
			for i in 4: m.cyl(v([-0.6, 0.6, 0.6, -0.6][i], 0.28, [-0.6, -0.6, 0.6, 0.6][i]), 0.3, 0.3, 0.08, INKY, 0, 0, 10)
			m.at()
		"d_attendant": # a folding chair, with a cap on
			m.size = v(1.0, 1.9, 1.0)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.42, 0, 0.42), v(x * 0.42, 1.5, -0.34), 0.05, Color("7a8494")).bar(v(x * 0.42, 0, -0.42), v(x * 0.42, 0.85, 0.36), 0.05, Color("7a8494"))
			m.soft(v(0, 0.82, 0.06), v(0.86, 0.12, 0.76), 0.05, Color("8a2a34"), 15).soft(v(0, 1.42, -0.32), v(0.92, 0.62, 0.12), 0.05, Color("8a2a34"), 15)
			eyes(m, v(0, 1.5, -0.24), 0.17, 0.12); m.box(v(0, 1.26, -0.25), v(0.4, 0.09, 0.05), Color("3a2a24")).cyl(v(0, 1.74, -0.32), 0.42, 0.46, 0.24, Color("22304a")).box(v(0, 1.76, 0.02), v(0.6, 0.05, 0.4), INKY).ball(v(0, 1.88, 0.06), Vector3.ONE * 0.08, GOLD, 0, 0.6)
			m.soft(v(0.5, 0.95, 0.3), v(0.1, 0.1, 0.5), 0.04, INKY).ball(v(0.5, 0.95, 0.6), v(0.12, 0.12, 0.06), Color("fff0b0"), 0, 2.0)
		"d_label": # on a stand
			m.size = v(0.7, 1.3, 0.5)
			m.cyl(v(0, 0, 0), 0.26, 0.26, 0.06, GOLD).bar(v(0, 0, 0), v(0, 1.0, 0), 0.04, GOLD).at(v(0, 1.1, 0.05), v(-40, 0, 0)).box(v(0, 0, 0), v(0.9, 0.6, 0.06), CARD, 0, 0.4)
			for i in 3: m.box(v(-0.05 + i * 0.03, 0.16 - i * 0.14, 0.05), v(0.6 - i * 0.12, 0.05, 0.02), INKY)
			m.at()
		"d_bigcard": # one that's been written on, big enough to be argued over: `words` is lines of it
			m.size = v(0.7, 1.3, 0.5)
			var cl: Array = o.get("words", ["..."])
			var ch_ := 0.5 + cl.size() * 0.42
			for x: float in [-1.0, 1.0]: m.bar(v(x, 0, -0.1), v(x, 1.2, -0.1), 0.05, GOLD)
			m.at(v(0, 1.2 + ch_ * 0.4, 0), v(-24, 0, 0)).box(v(0, 0, 0), v(3.5, ch_, 0.08), CARD, 0, 0.45)
			for i in cl.size(): m.say(v(0, (cl.size() - 1) * 0.21 - i * 0.42, 0.06), v(0, 0, 0), str(cl[i]), 0.42, INKY)
			m.at()
		"d_onshow": # what's behind a door on the television: n is which
			m.size = v(0, 0, 0)
			match n:
				0: # a counter, with a ticket machine on it
					m.box(v(0, 0.55, 0.6), v(3.0, 1.1, 0.8), Color("6a4028"), 1, 0.05).box(v(0, 1.13, 0.6), v(3.2, 0.1, 1.0), Color("8a5a3a"), 1)
					m.box(v(1.0, 1.4, 0.7), v(0.4, 0.5, 0.3), Color("d84a4a"), 0, 0.2).box(v(1.0, 1.2, 0.92), v(0.2, 0.3, 0.02), CARD, 0, 0.5)
					m.box(v(0, 4.4, 0), v(3.0, 0.8, 0.1), INKY).say(v(0, 4.4, 0.07), v(0, 0, 0), "COMPLAINTS", 0.5, Color("ffb0a0"))
				1: # the sea, stood on its end, and two of who lives in it
					m.box(v(0, 2.6, 0), v(3.6, 5.2, 0.5), Color("2a8ab0"), 19, 0.3)
					for i in 7: m.ball(v(-1.4 + i * 0.47, 5.2 + sin(i * 1.9) * 0.14, 0.1), v(0.3, 0.2, 0.3), Color("e8f8ff"), 0, 0.4)
					for i in 2:
						var fx := -0.7 + i * 1.5
						var fy := 1.9 + i * 1.3
						var fc := Color("ff9a4a") if i == 0 else Color("ffd84a")
						m.ball(v(fx, fy, 0.42), v(0.62, 0.42, 0.24), fc, 0, 0.25).ball(v(fx - 0.7, fy, 0.4), v(0.26, 0.4, 0.1), fc.darkened(0.15), 0, 0.2)
						m.ball(v(fx + 0.3, fy + 0.1, 0.66), Vector3.ONE * 0.14, WHITE, 0, 0.5).ball(v(fx + 0.34, fy + 0.1, 0.78), Vector3.ONE * 0.07, INKY)
				3: # a door, and a door, and a door, and an ant
					for i in 5:
						var sc := pow(0.72, i)
						m.box(v(0, 2.5 * sc, i * 0.16), v(3.2 * sc, 5.0 * sc, 0.12), Color("4a7a3a").lightened(i * 0.09), 17, 0.08).ball(v(1.2 * sc, 2.4 * sc, i * 0.16 + 0.1), Vector3.ONE * 0.12 * sc, GOLD, 0, 0.5)
					m.ball(v(0, 0.34, 1.0), v(0.13, 0.2, 0.12), Color("d8e8f0"), 0, 0.3).ball(v(0, 0.6, 1.0), Vector3.ONE * 0.12, INKY)
				4: # an eye, and it's shut
					m.ball(v(0, 2.6, -0.5), v(1.9, 2.4, 0.9), Color("5a4a78"), 6, 0.12, 12, 20)
					for i in 11:
						var a := lerpf(-1.1, 1.1, i / 10.0)
						m.bar(v(sin(a) * 1.7, 2.2 - cos(a) * 0.7, 0.34), v(sin(a) * 2.2, 1.5 - cos(a) * 1.1, 0.8), 0.07, INKY)
			m.at()
		"d_worn": # a barrel, with braces
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0.35, 0), 0.4, 0.46, 0.35, Color("9a6a3c"), 1, 0.03, 14).cyl(v(0, 0.7, 0), 0.46, 0.4, 0.4, Color("9a6a3c"), 1, 0.03, 14)
			for y_: float in [0.46, 0.96]: ring(m, v(0, y_, 0), 0.45, 0.035, Color("5a5a64"), 0.05, 18, true)
			for x: float in [-0.2, 0.2]: m.bar(v(x, 1.05, 0.36), v(x * 0.8, 1.36, 0.0), 0.04, Color("c84a4a"))
		"d_beeling":
			m.size = v(0, 0, 0)
			m.ball(v(0, 0, 0), v(0.16, 0.12, 0.12), Color("ffc830"), 0, 0.5).ball(v(-0.05, 0, 0), v(0.05, 0.125, 0.125), INKY).ball(v(0.06, 0, 0), v(0.03, 0.12, 0.12), INKY)
			for z: float in [-0.12, 0.12]: m.ball(v(0, 0.13, z), v(0.07, 0.05, 0.12), Color("e8f8ff"), 0, 0.6)
		"d_jokebit": # some of a joke, got loose
			m.size = v(0, 0, 0)
			var jw := str(o.get("words", "..."))
			m.soft(v(0, 0, 0), v(jw.length() * 0.27 + 0.9, 1.05, 0.3), 0.35, Color("fff4dc"), 0, 0.12).say(v(0, 0, 0.18), v(0, 0, 0), jw, 0.62, INKY)
			m.ball(v(-0.5, -0.66, 0), Vector3.ONE * 0.16, Color("fff4dc"), 0, 0.7).ball(v(-0.72, -0.98, 0), Vector3.ONE * 0.09, Color("fff4dc"), 0, 0.7).light(v(0, 0, 0.8), Color("ffe0b0"), 0.5, 4.0)
		"d_barrier":
			m.size = v(3, 1, 0.3)
			for x: float in [-1.5, 1.5]: m.cyl(v(x, 0, 0), 0.22, 0.2, 0.08, GOLD).bar(v(x, 0, 0), v(x, 0.95, 0), 0.05, GOLD, 0, 0.1).ball(v(x, 1.0, 0), Vector3.ONE * 0.1, GOLD, 0, 0.3)
			for i in 6: m.bar(v(-1.5 + i * 0.5, 0.86 - sin(i / 6.0 * PI) * 0.3, 0), v(-1.0 + i * 0.5, 0.86 - sin((i + 1) / 6.0 * PI) * 0.3, 0), 0.06, Color("a02a3a"), 15, 0.05)
		# ---- the lighthouse
		"d_lighthouse":
			m.size = v(6, 20, 6)
			for i in 8: m.cyl(v(0, i * 1.9, 0), 3.0 - i * 0.17, 2.83 - i * 0.17, 1.92, Color("f0e8d8") if i % 2 else Color("c8503e"), 13, 0.03, 20)
			m.cyl(v(0, 15.2, 0), 2.3, 2.3, 0.3, INKY, 0, 0, 20)
			for i in 14: m.bar(v(sin(i * TAU / 14) * 2.2, 15.3, cos(i * TAU / 14) * 2.2), v(sin(i * TAU / 14) * 2.2, 16.3, cos(i * TAU / 14) * 2.2), 0.05, INKY)
			ring(m, v(0, 16.3, 0), 2.2, 0.06, INKY, 0, 20, true); m.ball(v(0, 16.9, 0), Vector3.ONE * 1.15, Color("fff0b0"), 0, 2.4, 10, 16)
			for i in 8: m.bar(v(sin(i * TAU / 8) * 1.4, 15.4, cos(i * TAU / 8) * 1.4), v(sin(i * TAU / 8) * 1.4, 18.4, cos(i * TAU / 8) * 1.4), 0.07, INKY)
			m.cyl(v(0, 18.3, 0), 1.8, 0.2, 1.4, Color("b8402e"), 3, 0.05, 16).ball(v(0, 19.9, 0), Vector3.ONE * 0.24, GOLD, 0, 0.4)
			door_(m, v(0, 0, 2.95), 1.2)
			for i in 3: m.box(v(0, 5.0 + i * 3.4, 2.6 - i * 0.3), v(0.6, 1.0, 0.3), Color("ffc870"), 0, 1.4)
			m.light(v(0, 17, 3), Color("ffe8a8"), 4.0, 16.0)
		"d_beamend": # what's left over when it's been switched off
			m.size = v(0, 0, 0)
			for i in 5: m.soft(v(-1.0 + i * 0.5, 0.34 + i * 0.05, 0), v(0.62, 0.3 + i * 0.12, 0.2 + i * 0.06), 0.1, Color("ffe8a0"), 0, 1.6 - i * 0.18)
			eyes(m, v(1.0, 0.66, 0.24), 0.16, 0.1); m.light(v(0.6, 1.2, 0.6), Color("ffe8b0"), 1.2, 5.0)
		"d_cloudbank":
			m.size = v(0, 0, 0)
			for i in 9: m.ball(v(sin(i * 2.4) * 4.2, sin(i * 1.7) * 0.7, cos(i * 1.9) * 2.4), v(2.4 + (i % 3) * 0.7, 1.3 + (i % 2) * 0.5, 2.0 + (i % 3) * 0.4), Color("c8c0e0") if i % 3 else Color("f0b8a8"), 15, 0.16, 7, 12)
		"d_latebus":
			m.size = v(0, 0, 0)
			m.soft(v(0, 1.5, 0), v(2.5, 2.4, 6.4), 0.5, Color("b8402e"), 0, 0.05).soft(v(0, 2.7, 0), v(2.3, 0.7, 6.0), 0.3, Color("f0e0c0"), 0, 0.08)
			for x: float in [-1.0, 1.0]:
				for i in 4: m.box(v(x * 1.26, 2.0, -2.2 + i * 1.4), v(0.08, 0.8, 1.0), Color("ffd080"), 0, 1.3)
				m.ball(v(x * 0.8, 1.1, 3.2), Vector3.ONE * 0.26, Color("fff4c0"), 0, 2.4)
				for z: float in [-1.9, 1.9]: m.ball(v(x * 1.1, 0.3, z), v(0.5, 0.4, 0.8), Color("f0ecff"), 15, 0.15)
			m.box(v(0, 2.1, 3.2), v(1.9, 0.9, 0.08), Color("ffd890"), 0, 0.7).box(v(0, 2.85, 3.05), v(1.5, 0.36, 0.12), INKY).say(v(0, 2.85, 3.13), v(0, 0, 0), "LATE", 0.3, Color("ffd070")).light(v(0, 1.4, 4.4), Color("ffe8b0"), 2.0, 8.0)
		"d_pane":
			m.size = v(1.8, 2.8, 0.4)
			m.box(v(0, 0.1, 0), v(2.0, 0.2, 0.5), INKY).box(v(0, 1.5, 0), v(1.8, 2.6, 0.08), Color("8a94a8"), 14, 0.12 if n == 0 else 1.0)
			for x: float in [-1.0, 1.0]: m.bar(v(x * 0.95, 0, 0), v(x * 0.95, 2.9, 0), 0.08, GOLD)
			m.bar(v(-0.95, 2.9, 0), v(0.95, 2.9, 0), 0.08, GOLD)
			if n == 0:
				for i in 7: m.ball(v(sin(i * 2.2) * 0.6, 0.6 + i * 0.3, 0.06), v(0.32, 0.22, 0.04), Color("5a5048"))
		"d_switch":
			m.size = v(1, 1.6, 0.6)
			m.soft(v(0, 0.8, 0), v(1.0, 1.6, 0.5), 0.1, Color("e8e0d0")).box(v(0, 1.0, 0.26), v(0.34, 0.6, 0.06), INKY).bar(v(0, 1.0, 0.26), v(0, 1.28, 0.62), 0.09, Color("c8503e"), 0, 0.2, 8)
			m.say(v(0, 0.42, 0.27), v(0, 0, 0), "NIGHT", 0.2, INKY)
		"d_crank":
			m.size = v(1.4, 1.5, 1)
			m.soft(v(0, 0.6, 0), v(1.3, 1.2, 0.9), 0.14, Color("3a5a52"), 13); ring(m, v(0, 0.75, 0.5), 0.42, 0.08, GOLD, 0.15, 16)
			m.bar(v(0, 0.75, 0.5), v(0.36, 1.1, 0.56), 0.06, GOLD).bar(v(0.36, 1.1, 0.5), v(0.36, 1.1, 0.95), 0.08, Color("c8503e"), 0, 0.2).ball(v(0, 1.4, 0), Vector3.ONE * 0.14, Color("ffd070"), 0, 1.6)
		"d_late": # things that ought to have got here sooner
			m.size = v(0.9, 1.7, 0.9)
			match n:
				0: # a custard pie, in a bow tie
					m.cyl(v(0, 0, 0), 0.12, 0.12, 0.6, INKY).at(v(0, 1.05, 0), v(78, 0, 0)).cyl(v(0, -0.12, 0), 0.5, 0.62, 0.24, Color("c88a48"), 0, 0.1, 18).ball(v(0, 0.14, 0), v(0.52, 0.16, 0.52), Color("fff4d0"), 15, 0.25).at()
					eyes(m, v(0, 1.18, 0.24), 0.19, 0.13); m.bar(v(-0.2, 0.9, 0.3), v(0, 0.82, 0.32), 0.035, INKY).bar(v(0, 0.82, 0.32), v(0.2, 0.9, 0.3), 0.035, INKY)
					for x: float in [-1.0, 1.0]: m.at(v(x * 0.15, 0.55, 0.12), v(0, 0, x * 90)).cyl(v(0, 0, 0), 0.03, 0.15, 0.22, Color("d83a4a"), 15, 0.1, 8).at().soft(v(x * 0.16, 0.05, 0.1), v(0.24, 0.12, 0.42), 0.05, Color("d83a4a"))
				1: # a night's sleep: it's a pillow, in a dressing gown
					m.soft(v(0, 1.15, 0), v(1.0, 0.8, 0.5), 0.24, WHITE, 15, 0.2).soft(v(0, 0.5, 0), v(0.72, 0.9, 0.5), 0.2, Color("5a4a8a"), 16, 0.05).bar(v(-0.36, 0.55, 0.2), v(0.36, 0.55, 0.2), 0.05, Color("e8d060"))
					for x: float in [-1.0, 1.0]:
						for i in 3: m.bar(v(x * 0.2 + (i - 1) * 0.08, 1.2 - absf(i - 1) * -0.03, 0.27), v(x * 0.2 + (i - 0.4) * 0.08, 1.19, 0.27), 0.022, INKY)
						m.soft(v(x * 0.18, 0.05, 0.12), v(0.26, 0.14, 0.44), 0.06, Color("e88aa0"), 15)
					m.soft(v(0.52, 0.4, 0.1), v(0.2, 0.5, 0.6), 0.06, Color("8a5a34"), 1)
				2: # what you'd say, if you'd had a minute
					m.ball(v(0, 1.0, 0), v(0.72, 0.6, 0.3), WHITE, 0, 0.4, 10, 16).at(v(-0.3, 0.42, 0), v(0, 0, 150)).cyl(v(0, 0, 0), 0.16, 0.0, 0.5, WHITE, 0, 0.4, 8).at()
					eyes(m, v(0, 1.08, 0.27), 0.2, 0.11); m.bar(v(-0.14, 0.86, 0.3), v(0, 0.8, 0.31), 0.03, INKY).bar(v(0, 0.8, 0.31), v(0.14, 0.86, 0.3), 0.03, INKY)
					for x: float in [-1.0, 1.0]: m.ball(v(x * 0.44, 0.94, 0.25), v(0.1, 0.06, 0.04), Color("ff9aa8"), 0, 0.3).bar(v(x * 0.2, 0.5, 0), v(x * 0.2, 0, 0.06), 0.04, INKY)
					m.cyl(v(0, 1.55, 0), 0.4, 0.4, 0.05, Color("6a4a34"), 15, 0, 14).cyl(v(0, 1.58, 0), 0.25, 0.22, 0.2, Color("6a4a34"), 15, 0, 14)
		# ---- the best china
		"d_heron":
			m.size = v(0, 0, 0)
			for x: float in [-1.0, 1.0]:
				m.bar(v(x * 1.0, 0, x * 0.5), v(x * 0.9, 5.2, x * 0.2), 0.2, CHINA, 0, 0.14, 8).bar(v(x * 0.9, 5.2, x * 0.2), v(x * 0.7, 9.4, -0.6), 0.26, CHINA, 0, 0.14, 8).ball(v(x * 0.9, 5.2, x * 0.2), Vector3.ONE * 0.4, BLUE, 0, 0.1)
				for i in 3: m.bar(v(x * 1.0, 0.05, x * 0.5), v(x * 1.0 + (i - 1) * 0.9, 0.05, x * 0.5 + 1.3), 0.13, CHINA, 0, 0.1)
			m.at(v(0, 11.0, -0.8), v(-22, 0, 0)).ball(v(0, 0, 0), v(2.3, 2.1, 4.0), CHINA, 0, 0.16, 12, 20)
			for x: float in [-1.0, 1.0]:
				m.ball(v(x * 1.55, 0.3, -0.8), v(1.0, 1.7, 3.8), CHINA.darkened(0.05), 0, 0.14, 10, 16)
				for i in 9: m.ball(v(x * 2.5, 0.9 - (i % 3) * 0.75, 1.4 - (i / 3) * 1.5), v(0.14, 0.34, 0.4), BLUE, 0, 0.1, 5, 9).ball(v(x * 2.52, 1.15 - (i % 3) * 0.75, 1.75 - (i / 3) * 1.5), v(0.12, 0.16, 0.18), BLUE.lightened(0.3), 0, 0.1, 5, 8)
			for i in 5: m.ball(v(-0.8 + i * 0.4, -0.3, -4.2), v(0.26, 0.26, 1.5), BLUE if i % 2 else CHINA, 0, 0.12)
			m.at()
			var was := v(0, 12.4, 2.2)
			for i in range(1, 13):
				var k := i / 12.0
				var q := v(0, 12.4 + k * 6.0, 2.2 + sin(k * PI * 1.35) * 2.1)
				m.bar(was, q, 0.72 - k * 0.3, CHINA, 0, 0.16, 12)
				if i % 3 == 0: ring(m, q, 0.72 - k * 0.24, 0.1, BLUE, 0.1, 14, true)
				was = q
			m.ball(was + v(0, 0.5, 0.4), v(0.78, 0.78, 1.15), CHINA, 0, 0.18, 9, 14).at(was + v(0, 0.35, 1.3), v(90 + 8, 0, 0)).cyl(v(0, 0, 0), 0.4, 0.03, 4.2, Color("e8c050"), 0, 0.15, 9).at()
			eyes(m, was + v(0, 0.75, 0.95), 0.56, 0.24)
			for x: float in [-0.3, 0.0, 0.3]: m.bar(was + v(x, 1.0, -0.2), was + v(x * 2.4, 1.6, -2.4), 0.09, BLUE, 0, 0.12)
			m.light(v(0, 12, 6), Color("d0e0ff"), 3.4, 18.0)
		"d_platepad": # something to stand on
			var r: float = o.get("r", 3.0)
			m.size = v(0, 0, 0)
			m.cyl(v(0, -0.5, 0), r * 0.55, r, 0.42, CHINA, 0, 0.16, 28).cyl(v(0, -0.08, 0), r * 0.7, r * 0.7, 0.07, CHINA.darkened(0.06), 0, 0.14, 24)
			ring(m, v(0, -0.06, 0), r * 0.94, 0.1, BLUE, 0.14, 28, true); ring(m, v(0, -0.02, 0), r * 0.7, 0.05, BLUE, 0.14, 24, true)
			_posy(m, v(0, -0.06, 0), r * 0.82, maxi(7, int(r * 4)), 0.12)
			if n == 1: # cracked
				for i in 5:
					var a := i * 1.25 + r
					m.bar(v(0, 0.02, 0), v(sin(a) * r * 0.4, 0.02, cos(a) * r * 0.4), 0.05, INKY).bar(v(sin(a), 0.0, cos(a)) * r * 0.4, v(sin(a + 0.3) * r * 0.9, 0.0, cos(a + 0.3) * r * 0.9), 0.05, INKY)
		"d_goldcrack":
			m.size = v(0, 0, 0)
			var r: float = o.get("r", 3.0)
			for i in 5:
				var a := i * 1.25 + r
				m.bar(v(0, 0.05, 0), v(sin(a) * r * 0.4, 0.05, cos(a) * r * 0.4), 0.08, GOLD, 0, 1.0).bar(v(sin(a) * r * 0.4, 0.05, cos(a) * r * 0.4), v(sin(a + 0.3) * r * 0.9, 0.05, cos(a + 0.3) * r * 0.9), 0.08, GOLD, 0, 1.0)
			m.light(v(0, 0.8, 0), Color("ffd070"), 1.6, 5.0)
		"d_teacup": _cup(m, v(0, 0, 0), 1.0); m.size = v(1, 0.7, 1)
		"d_shards":
			m.size = v(0, 0, 0)
			for i in 7: m.at(v(sin(i * 2.4) * 0.5, 0.06, cos(i * 2.4) * 0.45), v(i * 31, i * 57, 20)).box(v(0, 0, 0), v(0.3, 0.05, 0.22), CHINA if i % 2 else BLUE.lightened(0.4), 0, 0.2).at()
		"d_bigteapot":
			m.size = v(6, 6, 5)
			m.ball(v(0, 2.7, 0), v(3.0, 2.6, 2.8), CHINA, 0, 0.14, 14, 24).cyl(v(0, 0, 0), 1.7, 1.5, 0.5, CHINA, 0, 0.1, 18).ball(v(0, 5.0, 0), v(1.4, 0.5, 1.4), CHINA, 0, 0.16).ball(v(0, 5.6, 0), Vector3.ONE * 0.36, BLUE, 0, 0.1)
			m.bar(v(2.4, 2.4, 0), v(4.6, 4.4, 0), 0.55, CHINA, 0, 0.14, 10, 0.3); ring(m, v(-3.2, 3.0, 0), 1.2, 0.24, CHINA, 0.14, 16)
			_posy(m, v(0, 2.9, 0), 2.95, 9, 0.26)
		"d_lotus":
			m.size = v(0, 0, 0)
			for j in 2:
				for i in 8:
					var a := i * TAU / 8 + j * 0.4
					m.at(v(sin(a), 0, cos(a)) * (0.6 - j * 0.25) + v(0, 0.3 + j * 0.2, 0), v(0, rad_to_deg(a), 0)).at(v(sin(a), 0, cos(a)) * (0.6 - j * 0.25) + v(0, 0.3 + j * 0.2, 0), v(30 - j * 18, rad_to_deg(a), 0)).ball(v(0, 0.1, 0), v(0.24, 0.42, 0.08), Color("fff0f4"), 0, 0.3, 6, 9).at()
			m.ball(v(0, 0.42, 0), Vector3.ONE * 0.2, GOLD, 0, 0.9)
		# ---- the sleeping bag
		"d_zip":
			m.size = v(0, 0, 0)
			var z := Color("d8a040")
			m.soft(v(0, 1.1, 0), v(3.2, 2.0, 4.2), 0.5, z, 0, 0.12).soft(v(0, 2.3, 0.2), v(1.2, 0.7, 2.6), 0.3, z.darkened(0.15), 0, 0.12)
			m.at(v(0, 2.6, 1.6), v(16, 0, 0)); ring(m, v(0, 0, 0.6), 0.7, 0.24, z, 0.14, 14, true); m.soft(v(0, 0, 3.4), v(1.7, 0.36, 4.2), 0.16, z, 0, 0.14).soft(v(0, 0.1, 4.4), v(0.8, 0.4, 1.4), 0.14, INKY).at()
			eyes(m, v(0, 1.4, 2.1), 0.7, 0.36)
			m.light(v(0, 3, 3), Color("ffd080"), 2.4, 9.0)
		"d_teeth": # a bit of zip: n is 1 when it's done up
			m.size = v(0, 0, 0)
			var gap := 0.0 if n == 1 else 1.7
			for i in 4:
				for x: float in [-1.0, 1.0]: m.soft(v(x * (0.32 + gap), 0.12, -1.35 + i * 0.9 + (0.45 if x > 0 else 0.0)), v(1.0, 0.34, 0.4), 0.1, Color("e0b050"), 0, 0.2, 4, 8)
			for x: float in [-1.0, 1.0]: m.soft(v(x * (1.3 + gap), 0.05, 0), v(1.3, 0.3, 3.7), 0.12, Color("20424a"), 15, 0.04)
		"d_bagfold":
			m.size = v(0, 0, 0)
			for i in 5: m.ball(v((i - 2) * 2.7, 0, sin(i * 2.0 + n) * 0.5), v(1.9, 2.2 + sin(i * 1.4 + n) * 0.8, 3.0), Color("2a5a62") if i % 2 else Color("23505a"), 11, 0.08, 9, 14)
		"d_bagfind":
			m.size = v(0.8, 0.6, 0.6)
			match n:
				0: m.at(v(0, 0.2, 0), v(0, 0, 0)).bar(v(-0.6, 0, 0), v(0.3, 0, 0), 0.14, Color("d83a3a"), 0, 0.1, 10).cyl(v(0, 0, 0), 0.01, 0.01, 0.01, INKY).ball(v(0.45, 0, 0), v(0.18, 0.24, 0.24), Color("fff4c0"), 0, 2.4).light(v(0.9, 0.2, 0), Color("fff0b0"), 2.2, 6.0).at()
				1: m.at(v(0, 0.3, 0), v(0, 20, 0)).box(v(0, 0, 0), v(0.9, 0.12, 0.8), Color("f0dcb0"), 15, 0.1).box(v(0, 0.12, 0), v(0.95, 0.1, 0.84), Color("e8b040"), 0, 0.1).box(v(0, 0.24, 0), v(0.9, 0.12, 0.8), Color("f0dcb0"), 15, 0.1).at()
				2: m.soft(v(0, 0.35, 0), v(0.8, 0.7, 0.7), 0.24, Color("fff4f0"), 15, 0.3); eyes(m, v(0, 0.42, 0.35), 0.13, 0.08)
				3: m.soft(v(0, 0.5, 0), v(0.9, 1.0, 0.45), 0.2, Color("8a6040"), 15).ball(v(0, 1.2, 0), v(0.36, 0.32, 0.3), Color("8a6040"), 15).ball(v(-0.26, 1.46, 0), Vector3.ONE * 0.13, Color("8a6040"), 15).ball(v(0.26, 1.46, 0), Vector3.ONE * 0.13, Color("8a6040"), 15); eyes(m, v(0, 1.26, 0.26), 0.12, 0.06)
		# ---- Room 11
		"d_sleeper": # as much of it as there's room for: a hill, in bed, with a face
			m.size = v(0, 0, 0)
			var k := Color("c88a6a")
			m.soft(v(0, 3.0, -7.0), v(30, 9, 9), 3.4, Color("f4ece0"), 15, 0.14, 9, 20)
			m.ball(v(0, 5.2, -1.6), v(8.6, 7.6, 5.4), k, 12, 0.1, 16, 28).ball(v(0, 4.6, 3.4), v(1.7, 1.5, 1.3), k.lightened(0.08), 12, 0.12, 9, 14)
			for x: float in [-1.0, 1.0]:
				m.ball(v(x * 3.5, 6.2, 2.4), v(1.9, 1.2, 0.9), k.darkened(0.1), 12, 0.08, 8, 14) # lids
				if n == 1 or n == 2 and x > 0.0: m.ball(v(x * 3.4, 5.95, 2.95), v(1.35, 0.8, 0.6), Color("fff8e8"), 0, 0.5, 8, 14).ball(v(x * 3.3, 5.9, 3.45), v(0.62, 0.62, 0.24), Color("7a4422"), 0, 0.2).ball(v(x * 3.3 + 0.2, 6.15, 3.68), Vector3.ONE * 0.18, WHITE, 0, 2.0)
				else:
					for i in 5: m.bar(v(x * (2.3 + i * 0.6), 5.35 - sin(i / 4.0 * PI) * 0.3, 3.1), v(x * (2.2 + i * 0.7), 4.95 - sin(i / 4.0 * PI) * 0.4, 3.4), 0.1, INKY)
				m.ball(v(x * 5.0, 3.5, 2.2), v(1.6, 1.1, 0.8), Color("e89a80"), 12, 0.2, 7, 12)
				for i in 3: m.ball(v(x * (5.4 + i * 1.0), 10.0 - i * 1.2, -1.6), v(1.0, 0.9, 0.8), Color("3a5a3a"), 6, 0.05, 6, 10) # trees, for eyebrows and sideburns
			for i in 6: m.bar(v(-2.4 + i * 0.8, 2.5 - sin(i / 6.0 * PI) * 0.7, 3.5 + sin(i / 6.0 * PI) * 0.2), v(-1.6 + i * 0.8, 2.5 - sin((i + 1) / 6.0 * PI) * 0.7, 3.5 + sin((i + 1) / 6.0 * PI) * 0.2), 0.2, Color("7a4030"), 0, 0.05, 8)
			m.at(v(0.4, 11.4, -1.8), v(0, 0, -14)).cyl(v(0, 0, 0), 6.4, 2.6, 3.6, Color("5a4a9a"), 8, 0.1, 22).at(v(3.0, 14.2, -1.8), v(0, 0, -62)).cyl(v(0, 0, 0), 2.6, 0.9, 5.0, Color("5a4a9a"), 8, 0.1, 18).at().ball(v(8.4, 15.4, -1.8), Vector3.ONE * 1.4, WHITE, 15, 0.3)
			ring(m, v(0.4, 11.5, -1.8), 6.3, 0.8, WHITE, 0.16, 26, true, 15)
			m.light(v(0, 9, 9), Color("ffd8b0"), 4.0, 26.0)
		"d_friend": # a hill, with a hat on, and boots
			m.size = v(0, 0, 0)
			var k := Color("7a8a5a")
			if n >= 2: # in bed. That's its pillow. Those are its boots
				m.soft(v(3.0, 5.0, -6.0), v(17, 8, 7), 3.0, Color("f0d8d0"), 15, 0.14, 9, 20)
				for x: float in [10.4, 14.6]: m.soft(v(x, 3.0, 5.4), v(3.4, 2.4, 5.0), 0.9, Color("6a4028"), 1, 0.05).cyl(v(x, 3.6, 4.0), 1.7, 1.8, 3.4, Color("6a4028"), 1, 0.05, 16)
				m.soft(v(16.0, 3.6, -1.0), v(3.4, 3.8, 2.4), 0.6, Color("a8483a"), 16).bar(v(15.2, 5.5, -1.0), v(16.8, 5.5, -1.0), 0.2, INKY)
			m.ball(v(0, 5.0, 0), v(7.0, 8.0, 5.0), k, 6, 0.06, 14, 24).ball(v(0, 6.2, 4.4), v(1.3, 1.1, 1.0), k.lightened(0.15), 6, 0.1)
			for x: float in [-1.0, 1.0]:
				if n == 1 or n == 3: # asleep, at last
					for i in 5: m.bar(v(x * (1.6 + i * 0.4), 7.8 - sin(i / 4.0 * PI) * 0.4, 4.7), v(x * (1.55 + i * 0.45), 7.45 - sin(i / 4.0 * PI) * 0.45, 4.8), 0.1, INKY)
				else: m.ball(v(x * 2.4, 7.8, 3.9), v(1.0, 1.0, 0.6), Color("fff8e8"), 0, 0.5).ball(v(x * 2.2, 7.7, 4.4), v(0.5, 0.5, 0.2), INKY).ball(v(x * 2.1, 7.95, 4.6), Vector3.ONE * 0.15, WHITE, 0, 2.0)
				m.ball(v(x * 4.2, 5.4, 3.0), v(1.3, 0.9, 0.7), Color("d89a70"), 6, 0.2)
				if n < 2: m.soft(v(x * 3.4, 0.4, 3.2), v(4.2, 2.4, 5.0), 0.9, Color("6a4028"), 1, 0.05)
			for i in 6: m.bar(v(-2.0 + i * 0.7, 4.3 - sin(i / 6.0 * PI) * 0.8, 5.0), v(-1.3 + i * 0.7, 4.3 - sin((i + 1) / 6.0 * PI) * 0.8, 5.0), 0.2, INKY)
			m.cyl(v(0, 12.0, 0), 7.4, 7.0, 0.6, Color("8a5a3a"), 15, 0.05, 26).cyl(v(0, 12.4, 0), 4.6, 3.6, 3.6, Color("8a5a3a"), 15, 0.05, 22); ring(m, v(0, 12.9, 0), 4.6, 0.4, Color("d84a4a"), 0.1, 24, true)
			m.bar(v(3.6, 14, 1.4), v(5.0, 18, 1.0), 0.16, LEAF).ball(v(5.2, 18.6, 1.0), v(0.9, 1.3, 0.4), Color("f0c040"), 15, 0.2)
			if n < 2: m.soft(v(-7.4, 2.4, 1.6), v(3.4, 3.8, 2.4), 0.6, Color("a8483a"), 16).bar(v(-8.2, 4.3, 1.6), v(-6.6, 4.3, 1.6), 0.2, INKY)
			m.light(v(0, 8, 9), Color("ffd8a0"), 3.6, 22.0)
		"d_hillhat": # the same hat, left on the end of the bed
			m.size = v(0, 0, 0)
			m.cyl(v(0, 0, 0), 7.4, 7.0, 0.6, Color("8a5a3a"), 15, 0.05, 26).cyl(v(0, 0.4, 0), 4.6, 3.6, 3.6, Color("8a5a3a"), 15, 0.05, 22); ring(m, v(0, 0.9, 0), 4.6, 0.4, Color("d84a4a"), 0.1, 24, true)
			m.bar(v(3.6, 2, 1.4), v(5.0, 6, 1.0), 0.16, LEAF).ball(v(5.2, 6.6, 1.0), v(0.9, 1.3, 0.4), Color("f0c040"), 15, 0.2)
		"d_form":
			m.size = v(3, 3.6, 0.6)
			m.at(v(0, 2.0, 0), v(-14, 0, 0)).box(v(0, 0, -0.08), v(3.2, 4.0, 0.12), Color("8a5a34"), 1).box(v(0, -0.1, 0), v(2.8, 3.5, 0.06), CARD, 0, 0.5).soft(v(0, 1.9, 0.06), v(1.2, 0.4, 0.2), 0.08, GOLD, 0, 0.2)
			m.say(v(0, 1.2, 0.05), v(0, 0, 0), "LATE", 0.5, INKY).say(v(0, 0.7, 0.05), v(0, 0, 0), "CHECKOUT", 0.42, INKY)
			for i in 4: m.box(v(0, 0.2 - i * 0.42, 0.05), v(2.2, 0.05, 0.02), Color("8a94b0"))
			m.at().light(v(0, 3, 1.6), Color("fff0c0"), 2.2, 7.0)
		"d_quiltcorner":
			m.size = v(0, 0, 0)
			for i in 4: m.soft(v(0, 0.4 + i * 0.36, -i * 0.3), v(3.6 - i * 0.5, 0.5, 2.0 - i * 0.2), 0.2, [Color("d84a5a"), Color("f0e0c0"), Color("3a8a8a"), Color("e0a040")][(i + n) % 4], 15, 0.12)
			m.ball(v(0, 2.0, -1.0), Vector3.ONE * 0.5, GOLD, 15, 0.4).light(v(0, 2.4, 0.6), Color("ffe0a0"), 1.8, 6.0)
		"d_streetbed":
			m.size = v(2, 1.2, 2.6)
			m.box(v(0, 0.4, 0), v(1.8, 0.3, 2.6), Color("7a4c30"), 1).soft(v(0, 0.7, 0), v(1.75, 0.4, 2.5), 0.14, WHITE, 15, 0.08).soft(v(0, 0.86, 0.4), v(1.85, 0.4, 1.7), 0.16, hue(n * 0.17, 0.45, 0.75), 16, 0.08).soft(v(0, 0.98, -0.85), v(1.2, 0.3, 0.55), 0.13, WHITE, 15, 0.12).box(v(0, 0.9, -1.32), v(1.9, 1.1, 0.12), Color("8a5a38"), 1)
			if n >= 0:
				m.ball(v(0, 1.2, -0.72), v(0.26, 0.25, 0.27), [Color("dca884"), Color("ecc0a4"), Color("d8a284"), Color("f0bc98"), Color("ecc0a8")][n % 5]).ball(v(0, 1.26, -0.9), v(0.31, 0.28, 0.24), [Color("2a1e18"), Color("c0bab4"), Color("8a7a68"), Color("c8602a"), Color("b8a0d8")][n % 5], 15)
				m.soft(v(0, 1.04, 0.35), v(0.7, 0.4, 1.6), 0.2, hue(n * 0.17, 0.45, 0.75), 16, 0.08)
		_: return Dreamy5.build(kind, m, o)
	return true
