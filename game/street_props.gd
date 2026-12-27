class_name StreetProps
extends Dreamy
## What makes the town look lived in: paint on the road, awnings, neon, and what grows by the doors. Neon and lit windows are
## patterns 30 and 27 in the shader: they come on by themselves after dark, and go out when the plugs do (trouble.gd).

const PAINT := Color("d8d2c8")
const CHROME := Color("e4e8ec")
const GREEN := Color("4f8458")


static func build(kind: String, m: Kit.Mesher, o: Dictionary) -> bool:
	if not kind.begins_with("st_"): return false
	var c := Color(o.get("c", "ffffff"))
	var n := int(o.get("n", 0))
	var w: float = o.get("w", 1.0)
	m.size = v(0, 0, 0)
	match kind:
		"st_line": # painted a good while ago, and worn through in places
			var rng := RandomNumberGenerator.new()
			rng.seed = n + 4
			var bits := maxi(1, int(w / 0.35))
			var long := w / bits
			for i in bits:
				if rng.randf() > 0.07 or i == 0 or i == bits - 1: m.box(v((i + 0.5) * long, 0.012, 0), v(long, 0.012, o.get("d", 0.1)), c if o.has("c") else PAINT, 13)
		"st_dashes":
			for i in int(w / 3.0): m.box(v(1.2 + i * 3.0, 0.012, 0), v(1.6, 0.012, 0.16), Color("e0b040"), 13)
		"st_cross":
			for i in 7: m.box(v(0, 0.016, 0.78 * i), v(2.6, 0.012, 0.42), PAINT, 13)
		"st_curb": m.box(v(w / 2, 0.06, 0), v(w, 0.14, 0.2), Color("cfc4b8"), 13)
		"st_stop": m.soft(v(0, 0.09, 0), v(0.24, 0.2, 1.7), 0.06, Color("c4bcb0"), 13)
		"st_joints": # where one slab stops and the next starts
			for i in int(w / o.get("gap", 1.0)): m.box(v(i * o.get("gap", 1.0), 0.008, 0), v(0.04, 0.01, o.get("d", 1.9)), Color("8f8278"))
		"st_crack", "st_oil":
			var rng := RandomNumberGenerator.new()
			rng.seed = n * 7 + 1
			if kind == "st_oil":
				for k in 4: m.cyl(v(rng.randf_range(-0.4, 0.4), 0.007 + k * 0.0006, rng.randf_range(-0.3, 0.3)), 0.35, 0.35, 0.004, Color("454350"), 7, 0, 10)
			else:
				var at := v(0, 0.007, 0)
				var way := rng.randf() * TAU
				for k in 9:
					way += rng.randf_range(-0.7, 0.7)
					var to := at + v(cos(way), 0, sin(way)) * 0.42
					m.bar(at, to, 0.022, Color("37343f"), 0, 0, 3)
					if rng.randf() < 0.35:
						for i in 4: m.bar(to, to + v(cos(i * 1.6 + k) * 0.13, 0.16 + (i % 3) * 0.05, sin(i * 1.6 + k) * 0.13), 0.016, Color("6f8a46").lightened((i % 3) * 0.05), 26, 0, 3, 0.002)
					at = to
		"st_cover": m.cyl(v(0, 0.006, 0), 0.45, 0.45, 0.012, Color("3a3842"), 14, 0, 16)
		"st_awning": # on a wall, over a window
			m.size = v(w, 0.5, 0.1)
			var a := Color(o.get("a", "d8403a"))
			var b := Color("f6ead2")
			var many := int(w / 0.5)
			for i in many:
				var x := -w / 2 + i * 0.5
				var ink := a if i % 2 == 0 else b
				m.quad(v(x, 2.28, 0.72), v(x + 0.5, 2.28, 0.72), v(x + 0.5, 2.58, 0.08), v(x, 2.58, 0.08), ink, 15)
				m.quad(v(x, 2.10, 0.73), v(x + 0.5, 2.10, 0.73), v(x + 0.5, 2.28, 0.72), v(x, 2.28, 0.72), ink.darkened(0.08), 15)
		"st_band": # paint along the foot of a wall
			m.size = v(w, 0.44, 0.03)
			m.box(v(0, 0.22, 0), v(w, 0.44, 0.03), c, 13)
		"st_chrome":
			m.size = v(w, 0.4, 0.05)
			for y: float in [0.32, 0.48, 0.64]: m.box(v(0, y, 0), v(w, 0.07, 0.05), CHROME)
		"st_tube": # neon, along the top of a wall. Its light's in "l": one every so often
			m.size = v(w, 0.1, 0.1)
			var up: float = o.get("up", 2.62)
			m.bar(v(-w / 2, up, 0.2), v(w / 2, up, 0.2), 0.04, c, 30, 1.9)
			if o.has("c2"): m.bar(v(-w / 2, up + 0.2, 0.2), v(w / 2, up + 0.2, 0.2), 0.04, Color(o.c2), 30, 1.9)
			var lamps := int(o.get("l", 1))
			for i in lamps: m.light(v(-w / 2 + (i + 0.5) * w / lamps, 2.55, 1.3), Color(o.c2) if o.has("c2") and i % 2 else c, o.get("e", 1.0), o.get("r", 4.4))
		"st_mat": m.box(v(0, 0.02, 0), v(0.95, 0.035, 0.6), [Color("8a4a3a"), Color("3a6a68"), Color("8a6a3a")][n % 3], 15).box(v(0, 0.03, 0), v(0.75, 0.03, 0.42), [Color("a86a4a"), Color("5a8a80"), Color("b0904a")][n % 3], 15)
		"st_pot":
			m.size = v(0.4, 0.9, 0.4)
			m.cyl(v(0, 0, 0), 0.13, 0.19, 0.3, [Color("c8643a"), Color("e0b050"), Color("4a90a0")][n % 3])
			var g := Color("4f8a56")
			match n % 3:
				0: m.bar(v(0, 0.25, 0), v(0, 0.85, 0), 0.09, g, 0, 0, 8).ball(v(0, 0.86, 0), v(0.09, 0.09, 0.09), g).bar(v(0, 0.5, 0), v(0.2, 0.56, 0), 0.055, g).bar(v(0.2, 0.55, 0), v(0.2, 0.76, 0), 0.055, Color("5a9660")).ball(v(0, 0.96, 0), v(0.06, 0.05, 0.06), Color("ff7aa8"))
				1: for k in 7: m.bar(v(0, 0.26, 0), v(cos(k * 0.9) * 0.26, 0.62 + (k % 2) * 0.12, sin(k * 0.9) * 0.2), 0.035, Color("6aa070"), 0, 0, 4, 0.004)
				2:
					m.ball(v(0, 0.42, 0), v(0.18, 0.17, 0.18), Color("5a9a5c"))
					for k in 4: m.ball(v(cos(k * 1.6) * 0.1, 0.58, sin(k * 1.6) * 0.1), v(0.045, 0.045, 0.045), Color("ffd05a"))
		"st_cactus": # the tall sort, that's always waving
			var t := 1.9 + (n % 3) * 0.35
			m.size = v(0.5, t, 0.5)
			m.bar(v(0, 0, 0), v(0, t, 0), 0.2, GREEN, 17, 0, 9).ball(v(0, t, 0), v(0.2, 0.2, 0.2), GREEN)
			var s := 1.0 if n % 2 else -1.0
			for q: Array in [[s, 0.75, 1.35], [-s, 1.05, 1.55]]:
				var e := v(q[0] * 0.36, q[1] + 0.06, -q[0] * 0.36)
				m.bar(v(0, q[1], 0), e, 0.12, GREEN, 17, 0, 7).ball(e, v(0.12, 0.12, 0.12), GREEN).bar(e, v(e.x, q[2], e.z), 0.12, GREEN, 17, 0, 7).ball(v(e.x, q[2], e.z), v(0.12, 0.12, 0.12), GREEN)
			for k in 3: m.ball(v(cos(k * 2.1) * 0.1, t + 0.18, sin(k * 2.1) * 0.1), v(0.06, 0.05, 0.06), Color("ff8aa8"))
		"st_weed": # the sort that goes past
			m.size = v(0.8, 0.8, 0.8)
			var rng := RandomNumberGenerator.new()
			rng.seed = 3
			for k in 46:
				var a := v(rng.randfn(), rng.randfn(), rng.randfn()).normalized()
				var b := (a + v(rng.randfn(), rng.randfn(), rng.randfn()) * 0.7).normalized()
				m.bar(a * 0.42, b * 0.42, 0.022, Color("a8804a").lightened(rng.randf() * 0.2), 0, 0, 3)
				if k % 3 == 0: m.bar(a * 0.42, -b * 0.3, 0.018, Color("8a6638"), 0, 0, 3)
		"st_moth": m.box(v(0.03, 0, 0), v(0.06, 0.015, 0.055), Color("fff0c8"), 0, 0.7).box(v(-0.03, 0, 0), v(0.06, 0.015, 0.055), Color("e8d8b0"), 0, 0.6)
		_: return false
	return true


## Puts it all out. Called while the town's being laid out, before it's made solid.
static func lay(t: Town) -> void:
	_road(t)
	_fronts(t)
	_neon(t)


static func _road(t: Town) -> void:
	# where you park
	for i in 5: t.add("st_line", 14.6, 21.05 + i * 3.2, 0, {"w": 4.8, "n": i})
	for i in 5: t.add("st_line", 36.95 + i * 2.75, 27.3, 90, {"w": 9.2, "n": i + 5})
	t.add("st_line", 36.9, 22.7, 0, {"w": 11.1, "n": 11})
	for i in 4: t.add("st_stop", 14.9, 22.6 + i * 3.2)
	# the road
	t.add("st_dashes", 0, 41.0, 0, {"w": 93.0})
	t.add("st_dashes", 0, 72.0, 0, {"w": 93.0})
	t.add("st_joints", 0.6, 69, 0, {"w": 92.0})
	for q: Array in [[0, 24], [24, 24], [48, 24], [72, 21]]:
		for z: float in [38.3, 43.7]: t.add("st_line", q[0], z, 0, {"w": float(q[1]), "d": 0.09, "n": q[0] + int(z)})
	t.add("st_cross", 64.5, 38.75)
	for q: Array in [[0, 24, 37.93], [32, 61, 37.93], [0, 48, 44.07], [51, 29, 44.07], [82, 11, 44.07], [0, 93, 69.93]]: # with a gap for the lanes down to Hem Street
		t.add("st_curb", q[0], q[2], 0, {"w": float(q[1])})
	t.add("st_joints", 48.6, 37, 0, {"w": 41.0})
	t.add("st_joints", 48.6, 19, 0, {"w": 40.0, "gap": 2.0})
	t.add("st_joints", 13, 13.5, 0, {"w": 34.0, "gap": 2.0, "d": 0.98})
	t.add("st_cover", 52.5, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 26:
		var at := Vector2(rng.randf_range(15, 46), rng.randf_range(16, 35)) if i < 15 else Vector2(rng.randf_range(4, 90), rng.randf_range(39, 43))
		if Rect2(24, 21, 10, 6).has_point(at): continue # that's the pool
		t.add("st_oil" if i % 3 == 0 else "st_crack", at.x, at.y, 0, {"n": i})
	for i in 60:
		var x := rng.randf_range(2, 90) if i % 2 else rng.randf_range(56, 88)
		t.add("tuft", x, rng.randf_range(44.6, 46.4) if i % 2 else rng.randf_range(20.4, 24.4), rng.randf() * 90, {"c": ["b89a4a", "9a8a3e", "7f9a4e"][i % 3]}, {"s": 1.5})
	for q: Array in [[53.6, 45.8, 7], [70.2, 45.6, 8], [22.6, 45.8, 9], [91.3, 28.2, 10], [71.9, 22.1, 11], [51.4, 28.6, 12]]: t.p.put("st_cactus", q[0], q[1], 0, {"n": q[2]}, {"solid": true})


## Something flat on the outside of a building. It goes when the building's opened up, like the signs do.
static func _on(t: Town, kind: String, x: float, z: float, turn: float, o: Dictionary) -> void: t.add(kind, x, z, turn, o).set_meta("wall", true)


static func _fronts(t: Town) -> void:
	for q: Array in [[60.5, 36.0, 5.0, "d8403a"], [68.5, 36.0, 5.0, "d8403a"], [77.5, 36.0, 3.0, "2a7a72"], [83.5, 36.0, 3.0, "2a7a72"], [71.5, 17.0, 3.0, "4a9080"], [83.5, 17.0, 3.0, "4a7a90"]]: _on(t, "st_awning", q[0], q[1] + 0.02, 0, {"w": q[2], "a": q[3]})
	_on(t, "st_chrome", 60.5, 36.09, 0, {"w": 6.9}); _on(t, "st_chrome", 68.5, 36.09, 0, {"w": 6.9}); _on(t, "st_chrome", 72.09, 30.5, 90, {"w": 10.9})
	# a stripe along the motel, and something at every door
	var pots: bool = t.s.manner.out("doors") == ""
	var garden: bool = t.s.fixup.did("garden")
	for i in 7:
		_on(t, "st_band", 16.0 + i * 5, 13.075, 0, {"w": 4.0, "c": "d07a5a"})
		if t.s.manner.out("doors") != "cozy": t.add("st_mat", 13.5 + i * 5, 13.5, 0, {"n": i})
		if pots and i < 6 and not (garden and i in [1, 4]): t.add("st_pot", 16.6 + i * 5, 13.4, 0, {"n": i})
	for i in 4:
		_on(t, "st_band", 12.075, 17.0 + i * 5 if i < 3 else 31.5, 90, {"w": 4.0 if i < 3 else 3.0, "c": "d07a5a"})
		if t.s.manner.out("doors") != "cozy": t.add("st_mat", 12.5, 14.5 + i * 5, 90, {"n": i + 1})
		if pots and i < 3: t.add("st_pot", 12.4, 17.6 + i * 5, 0, {"n": i + 2})


static func _neon(t: Town) -> void:
	_on(t, "st_tube", 29.6, 13.06, 0, {"w": 35.0, "c": "ff4a90", "l": 6, "r": 5.0})
	_on(t, "st_tube", 12.06, 23.1, 90, {"w": 20.0, "c": "ff4a90", "l": 3, "r": 5.0})
	_on(t, "st_tube", 64.6, 36.04, 0, {"w": 15.2, "up": 2.78, "c": "ff4a90", "c2": "3af0d8", "l": 4, "e": 1.8, "r": 5.0})
	_on(t, "st_tube", 72.04, 30.6, 90, {"w": 11.2, "up": 2.78, "c": "3af0d8", "c2": "ff4a90", "l": 2, "e": 1.6, "r": 5.0})
	_on(t, "st_tube", 56.1, 18.04, 0, {"w": 12.2, "up": 2.78, "c": "ffb040", "l": 2, "r": 4.6})
	_on(t, "st_tube", 80.6, 36.04, 0, {"w": 11.2, "up": 2.78, "c": "3af0d8", "l": 1, "e": 1.2, "r": 5.5})
