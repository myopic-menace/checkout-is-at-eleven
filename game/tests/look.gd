extends Node
## Pictures of places, as they are at a step of the story.
## godot --rendering-driver vulkan --path game res://tests/look.tscn -- --window --out=/tmp/x step@place@x,z@zoom@hour step@place@spot ...
## A page can be put after an equals sign: maureen@town@in=bag1. They are listed in _open.


func _ready() -> void:
	Howto.told = true
	if get_parent() != get_tree().root: return # tests/looks.gd only wants somebody to open the pages
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	for c in g.ui.over.get_children(): c.queue_free()
	var out := "/tmp/look"
	if "--big" in OS.get_cmdline_user_args():
		Settings.big = true
		Settings.huge = "--huge" in OS.get_cmdline_user_args()
		Settings.apply()
	G.path = "user://look.json"
	G.looks = Maker.usual()
	G.called = "Robin"
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	for a in OS.get_cmdline_user_args(): # --fixed and everything's mended, --gifts and all the regulars have been and gone
		if a == "--fixed" or a == "--gifts":
			G.flags["fixed"] = {}
			for k: String in Fixup.JOBS: G.flags.fixed[k] = true
			G.flags["door_c"] = "d8584e"
			G.flags["cabin_c"] = {"0": "e8b040", "1": "50a090", "2": "d880a0", "3": "6a80d0"}
		if a == "--gifts":
			G.flags["regulars"] = {}
			for k: String in Stories.ALL: G.flags.regulars[k] = Stories.ALL[k].ch.size()
		if a.begins_with("--unlike="): G.flags["unlike"] = {"day": int(G.flags.get("rested", 0)), "k": a.get_slice("=", 1), "got": [], "done": false}
		if a == "--nods": Nods.always = true
		if a == "--cats" or "@cat" in a: Cats.every = true
		if a == "--cats": # and they've all been met
			G.flags["cats"] = {}
			for k: String in Cats.ALL: G.flags.cats[k] = 2
		if a.begins_with("--flags="): G.flags.merge(JSON.parse_string(a.trim_prefix("--flags=")), true) # anything else that's to be so
		if a.begins_with("--kind="): # and what's out of the catalogue, and who's speaking to whom
			for spot: String in Manner.SPOTS: G.flags.get_or_add("manner", {"own": [], "out": {}}).out[spot] = a.get_slice("=", 1)
			G.flags["manner"].own = ["doors_cozy", "lot_cozy", "roof_odd"] + Manner.SPOTS.keys().map(func(k: String) -> String: return k + "_" + a.get_slice("=", 1))
			G.flags["visitors"] = {}
			for k: String in Visitors.ALL: G.flags.visitors[k] = 3
			G.tips = 21.5
	g.playing = true
	g.ui.black.color.a = 0.0
	RenderingServer.render_loop_enabled = false
	var i := 0
	var late: Array[Callable] = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
		if a.begins_with("--"): continue
		var f := a.get_slice("=", 0).split("@")
		g.story._hand_out()
		var inside := f[0] if f[0].begins_with("v_") else "" # v_fog_owl@dream_fog:1 is partway through a cabin
		if inside != "": f[0] = "rest"
		if f[0].begins_with("x_"): # x_sea_haul@dream_sea is partway through a chapter
			G.flags["night"] = f[0].get_slice("_", 1)
			G.flags["nights"] = Nights.ORDER.find(G.flags.night)
			G.flags["rested"] = 3
			G.flags["rooms"] = []
			g.story.nights.add_steps()
		for d: Dream in g.story.dreams.values(): d.g = g
		g.story.n = g.story.index[f[0]]
		g.story.now = g.story.steps[g.story.n]
		G.step_id = f[0]
		for q in g.story.n + 1:
			var st: Dictionary = g.story.steps[q]
			G.day = st.get("day", G.day)
			G.hour = st.get("hour", G.hour)
		if f.size() > 4: G.hour = f[4].to_float()
		g.towns = {}
		G.flags["fifteen"] = f[0] == "rest" or f[0].begins_with("x_")
		if f[1].begins_with("dream_") and not f[0].begins_with("x_") and not g.story.dreams.has(f[1].trim_prefix("dream_").get_slice(":", 0)): # dream_fog:1 is a cabin, and the second visit to it
			var stay := f[1].trim_prefix("dream_").split(":")
			f[1] = "dream_" + stay[0]
			G.flags["stay"] = {"key": stay[0], "ch": int(stay[1]) if stay.size() > 1 else 0, "back": "rest", "hour": 9.0, "door": "door21", "seed": 3}
			g.story.cabins.add_steps()
			if inside != "":
				g.story.n = g.story.index[inside]
				g.story.now = g.story.steps[g.story.n]
				G.step_id = inside
			for st: Dictionary in g.story.steps: # everything it puts out, all at once
				if st.id.begins_with("v_") and st.has("start"): late.append(st.start)
		if ":" in f[1]: # dream_tide:pearl is somebody who's been lent it
			var d: Dream = g.story.dreams[f[1].get_slice(":", 0).trim_prefix("dream_")]
			d.guest = Visitors.ALL[f[1].get_slice(":", 1)].who
			f[1] = f[1].get_slice(":", 0)
		G.flags["choices"] = {}
		if a.ends_with("=loose"): # everything that's been left on a pillow, out in the street
			for key: String in Strays.ALL: G.flags.choices[key] = ["loose", 1]
		g.busy = 0
		g.robot = Nobody.new() # no waiting about
		var spot: Variant = f[2]
		if f[2].begins_with("cat"): spot = "in" # next to one of the cats, catAsh, or whichever it is that's in the dream
		if f[2].begins_with("~"): spot = "@" + f[2].substr(1) # by somebody
		if "," in f[2]: spot = Vector3(f[2].get_slice(",", 0).to_float(), 0, f[2].get_slice(",", 1).to_float())
		await g.go(f[1], spot if f[2] != "by" else "in", 20.0)
		if f[0] in ["lineup", "toe", "toesin", "dawn7", "ring", "listen", "ninth", "slip", "glass", "water"]: g.story.now.start.call() # what the step puts there itself
		g.ui.black.color.a = 0.0
		if G.place == "town": g.story.town.settle()
		if f[0] == "plan": g.story.now.start.call() # there's got to be somebody to hold them
		g.story.show_goal()
		g.story.running = true
		if G.place == "town" and (G.flags.has("loose")):
			g.story.town._part = ""
			g.story.town.settle()
			g.story.town.fed(false)
		for c: Callable in late: c.call()
		late.clear()
		if f[2].begins_with("cat"):
			for c: Dictionary in g.story.cats.here():
				if f[2] == "cat" or f[2] == "cat" + c.k: g.put_you(g.place.nearest_free(c.home + Vector3(1.3, 0, -0.9)), 300.0)
			for k in 110: await get_tree().process_frame
		if f[2] == "by" and g.story.dream(): g.put_you(g.story.dream().at("@" + g.story.dream().guest) * Vector3(1, 0, 1) + Vector3(1.6, 0, 0.4)) # next to whoever's asleep in it
		if f[2] == "bed" and g.place.things.has("bed"): g.put_you(g.place.nearest_free(g.place.things.bed.at * Vector3(1, 0, 1) + Vector3(-1.6, 0, 2.0))) # next to where it all ends
		if f[0].begins_with("x_") and g.story.now.has("start"): g.story.now.start.call()
		if f[0] in ["ears", "lead", "pegs", "pie", "wave", "beds"]: g.story.now.start.call()
		if f.size() > 3 and f[3] != "": g.stage.want_zoom = f[3].to_float()
		for k in 14: await get_tree().process_frame
		if f.size() > 3 and f[3] != "": g.stage.zoom = f[3].to_float()
		if "=" in a: await _open(g, a.get_slice("=", 1))
		g.ui.black.color.a = 0.0
		RenderingServer.render_loop_enabled = true # it isn't drawn till there's something to see
		for k in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s-%02d.jpg" % [out, i], 0.9)
		print("SHOT ", a.left(60), " \"", g.ui.hints.text, "\"", " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		for c in g.ui.over.get_children(): c.free()
		g.ui.hush()
		RenderingServer.render_loop_enabled = false
		get_tree().paused = false
		i += 1
	get_tree().quit()


func _open(g: Game, what: String) -> void:
	Controls.pad = true
	get_tree().paused = false
	g.robot = null # nobody plays it by itself
	match what:
		_ when what.begins_with("with "): # standing with somebody, and they've got something to say
			var who := what.trim_prefix("with ")
			g.put_you(g.place.nearest_free(g.place.things["@" + who].at + Vector3(0.9, 0, 0.9)))
			for k in 20: await get_tree().process_frame
			g.busy += 1
			await g._out_of_the_way(g.place.folk[who])
			g.talk([[who, "Hello. This is about as much as anybody says at once, so that you can see my face."], ["You", "Hello."]])
			for k in 150: await get_tree().process_frame
		_ when what.begins_with("say "): g.ui.say(what.trim_prefix("say "), "Hello. This is about as much as anybody says at once, so that you can see my face.")
		_ when what.begins_with("mime "): # the hill, acting something out: wave@town@88,34=mime walk
			var f: Finale = g.story.finale
			g.robot = Nobody.new()
			f._hat()
			f._face(true)
			f._mimes({"three": [["three", -10.0, 7.5, 5.0, 0.0]], "walk": [["walk", -11.0, 5.0, 7.5, 0.0]], "all": [["all", -3.0, 3.9, 6.6, -74.0], ["all", -2.6, 2.5, 6.2, -74.0]], "one": [["one", -6.4, 4.0, 6.6, -70.0]], "shh": [["one", 0.0, 2.8, 7.4, 0.0]], "wave": [["all", -10.5, 8.0, 4.0, 14.0]]}[what.get_slice(" ", 1)])
			g.cam(Vector3(100, -1, 24), 34.0)
			for k in 60: await get_tree().process_frame
			g.stage.zoom = 34.0
			g.ui.say("You", "It walks two fingers along the top of the mesas. They go a very long way.")
			for k in 30: await get_tree().process_frame
		"dish": g.place.put("hw_dish", 27.4, 23.0, 45, {}, {"free": true, "s": 0.85}).position.y = -0.45
		"news": g.story.days.hallway.settle(true)
		"finger": g.place.put("hw_fingertip", Hallway.MID, Hallway.END + 0.2, 0, {}, {"free": true})
		"seated": g.story.staff.sit_down()
		"stray": g.story.strays.choose(g.story.dream().key)
		"bag0", "bag1", "bag2", "bag3":
			G.keeps = Keeps.ALL.keys()
			g.bag(what.right(1).to_int())
		"card":
			G.keeps = Keeps.ALL.keys()
			g.bag(1)
			g.ui.over.get_child(-1).big = true
		"pause":
			g.playing = true
			g.pause()
		"settings": g.settings()
		"credits": g._over(Mini.Credits.new({"back": g.close_top}))
		"settings3":
			g.settings()
			g.ui.over.get_child(-1).rows[7][1].call()
		"settings2":
			g.settings()
			g.ui.over.get_child(-1).at_ = 3
		"big":
			Settings.big = true
			Settings.apply()
			g.settings()
		"buttons": g._over(ButtonsPage.new({"back": g.close_top}))
		"bigbuttons":
			Settings.big = true
			Settings.apply()
			g._over(ButtonsPage.new({"back": g.close_top}))
			g.ui.over.get_child(-1).row = 4
		"said":
			for q: Array in [["Maureen", "You're late. You're not late. I say it to everybody."], ["You", "Morning."], ["Maureen", "The cart's outside the laundry. It squeaks. It means it nicely."]]: Said.note(q[0], q[1], Cast.ink(q[0]))
			g._over(Said.new({"back": g.close_top}))
		"maker": g.play(Maker.new())
		"naming":
			Controls.pad = true
			g.ui.over.add_child(Slots.Naming.new({"was": "Quinn", "fresh": true, "head": "What do they call you?", "then": func(_to: String) -> void: pass}))
		"flyby":
			g.story.dream()._flyby()
			for k in 9: await get_tree().process_frame
		"title": g.title()
		"title2": # with something to go back to
			G.path = Slots.file(0)
			G.flags.erase("oneday")
			G.save()
			g.title()
		"calendar": g.story.rounds.day.calendar()
		"done", "done2":
			var l := [["Bells answered", "21 of 24"], ["Tips, doubled", "$18.40"]] if what == "done2" else []
			g.ui.over.add_child(OneDay.Done.new({"head": "Six o'clock" if what == "done2" else "It's eleven", "name": "That's the night over", "key": "lobby", "score": 2140, "was": 1800, "towels": 2, "lines": l,
				"rows": [["To bed", g.close_top]] if what == "done2" else [["Again", g.close_top], ["Another day", g.close_top], ["To the title", g.close_top]]}))
			await g.wait(2.0)
		"remind":
			G.said = [["Maureen", "You're late. You're not late. I say it to everybody.", "ffffff"]]
			g.play(Remind.new({"days": 14, "story": g.story}))
		"bed": g.play(Small.Bed.new({}))
		"awake", "awake2": # keeping your eyes open, and not quite
			g.play(load("res://favors/pim.gd").Awake.new({}))
			var m: Mini = g.ui.over.get_child(-1)
			m._soon = 0.0
			m.t = 15.0 if what == "awake" else 25.0
			m.open = 0.72 if what == "awake" else 0.24
		"globe", "globe_in", "globe2": # what's in it, and what's on the outside
			var c: Mini = load("res://favors/globe.gd").Up.new({"t": "PLEASE DON'T SHAKE"}) if what == "globe2" else load("res://favors/globe.gd").In.new({})
			g.play(c)
			c._soon = 0.0
			c.n = {"globe": 0, "globe_in": 1, "globe2": 4}[what]
			if what == "globe_in": c.deep = 0.62
			if what == "globe2": c.clear_ = 4
		"hunch": # the longest there could be
			var h: Hunch = g.story.rounds.hunch
			h._all = [["The Eleventh Sheep", "had it all in the wrong order", true], ["The Left Mitten", "lost a very small town", true], ["some fruit that wasn't on the list", "wanted to be looked for", true]]
			G.flags["rested"] = 40
			h.ask()
			await g.wait(0.6)
			g.ui.finish_line()
		"tweezers", "tweezers2", "tweezers3":
			var c: Mini = load("res://favors/globe.gd").Tweezers.new({})
			g.play(c)
			c._soon = 0.0
			c.n = {"tweezers": 0, "tweezers2": 1, "tweezers3": 2}[what]
			if what == "tweezers2":
				c.held = true
				c.goal = Vector2(150, 90)
				c.said = c.JOBS[0][4]
			if what == "tweezers3": c.said = c.JOBS[1][4]
		"cards", "cards2", "cards3": # from somebody small
			var c: Mini = load("res://favors/dotty.gd").Cards.new({})
			g.play(c)
			c._soon = 0.0
			c.n = {"cards": 0, "cards2": 2, "cards3": 1}[what]
			c.back = what == "cards2"
		"stamp", "stamp2": # who's in charge
			var c: Mini = load("res://favors/boss.gd").Stamp.new({})
			g.play(c)
			c._soon = 0.0
			c.n = 12 if what == "stamp2" else 9
			if what == "stamp": c._stamp(true)
			c.next = 99.0 if what == "stamp" else 0.0
		"tangle", "tangle2": # hers, and everybody else's
			var c: Mini = load("res://favors/wire.gd").Tangle.new({})
			g.play(c)
			c._soon = 0.0
			c.n = 2
			c._deal()
			if what == "tangle2":
				c._pick((c.ends.find(c.ours) + 1) % c.many())
				c.wait = 99.0
		"dig", "dig2":
			var c: Mini = load("res://favors/holes.gd").Dig.new({"n": 1})
			g.play(c)
			c._soon = 0.0
			if what == "dig2":
				c.can = Vector2i(6, 1)
				for q in [Vector2i(1, 0), Vector2i(7, 3), Vector2i(4, 1), Vector2i(5, 1)]:
					c.at = q
					c._spade()
		"putt", "putt2", "putt3":
			var c: Mini = load("res://favors/holes.gd").Putt.new({})
			g.play(c)
			c._soon = 0.0
			c.n = ["putt", "putt2", "putt3"].find(what)
			c._tee()
			c.holding = true
			c.held = 0.7
			c.hits = 2
			if what == "putt2": c.said = "Over the edge. ...And then it comes back up. Somebody's thrown it back."
		"stop", "stop2", "stop3": # a paddle, and two directions
			var c: Mini = load("res://favors/cross.gd").Stop.new({})
			g.play(c)
			c._soon = 0.0
			c.side = 1
			c.gone = {"stop": 0.02, "stop2": 0.55, "stop3": 0.8}[what]
			c.cars[0].merge({"far": 0.3, "calm": 9.0 if what != "stop" else 0.0, "n": 2 if what == "stop3" else 4}, true)
			c.cars[1].merge({"far": 0.5, "calm": 9.0 if what == "stop3" else 0.0, "held": 0.8, "n": 1}, true)
			if what == "stop2":
				c.hid = 9.0
				c.said = "HONK. It's gone in. Give it a moment."
			elif what == "stop3": c.said = "The one on the right has gotten the knitting out."
		"rock", "rock2", "rock3": # a machine that's got a grip on something
			var c: Mini = load("res://favors/chips.gd").Rock.new({})
			g.play(c)
			c._soon = 0.0
			c.a = {"rock": 0.0, "rock2": 0.8, "rock3": 0.0}[what]
			c.slips = {"rock": 0, "rock2": 2, "rock3": 3}[what]
			if what != "rock": c.said = "It saw you! It's gotten a better grip. Look at something else."
		"roll", "roll2": # six nights
			var c: Mini = load("res://favors/sol.gd").Roll.new({})
			g.play(c)
			c._soon = 0.0
			c.n = 2
			c.at = 3
			if what == "roll2": c.flick = 3.6
		"shake", "shake2", "shake3": # eleven parts
			var c: Mini = Occasions.Shake.new({"who": "Bev"})
			g.play(c)
			c._soon = 0.0
			c.n = {"shake": 2, "shake2": 5, "shake3": 4}[what]
			c.last = 1
			if what == "shake3": c.clap = 0.9
			c.met = {0: true}
		"tied0", "tied1", "tied2": # three pairs, all as far as it goes
			g.story.between.wake()
			var l: Array = G.flags.between.ties
			for i in l.size(): l[i].merge({"warm": [4, 3, -4, 1][i], "sweet": i == 0}, true)
			if l.size() > 0: l[0]["big"] = "sweet"
			g.story.town._part = ""
			g.story.town.settle()
			var mid: Vector3 = g.story.between.occasions._mid(l[int(what.right(1))])
			g.put_you(mid + Vector3(0.4, 0, 1.5), 180)
			g.story.between.mark()
		"spell", "spell2": # a few words, in noodles
			var c: Mini = load("res://favors/soup.gd").Spell.new({"say": "YOU FIRST"})
			g.play(c)
			c._soon = 0.0
			if what == "spell2":
				c.n = 5
				c.said = "That's an R. Put it back. It's got a family."
			c.spin = 0.4
		"slide", "slide2": # two people and a trombone
			var c: Mini = load("res://favors/moose.gd").Slide.new({})
			g.play(c)
			c._soon = 0.0
			if what == "slide2":
				c.n = 10
				c.k = 1.05
				c.shut = 5.6
				c.loud = 1.0
			else: c.k = 0.3
		"show": # one corner, slowly
			g.play(load("res://favors/corners.gd").Show.new({}))
			var m: Mini = g.ui.over.get_child(-1)
			m._soon = 0.0
			m.n = 3
			m.at = [3.0, 3.0, 3.0, 2.4, 1.9]
		"far", "far2": # ten cents' worth
			g.play(load("res://favors/flo.gd").Far.new({"late": what == "far2"}))
			var m: Mini = g.ui.over.get_child(-1)
			m._soon = 0.0
			m.waves = 3
			m.hers = 2.0
			m.other = 1.5
			m.count = 50.0
		"tucked": g.play(Tucked.new({}))
		"lull": g.play(Lull.new({"head": "In, and out", "n": 6, "said": ["That's it."]}))
		"bed_quick":
			var quick := Beds.Quick.new({"c": "3a7a72", "motif": 1, "done": "Not a crumb."})
			g.play(quick)
		"bed_sweep", "bed_roll": g.play(Beds.of(what.get_slice("_", 1), {"c": "c86a3a", "motif": 2, "key": "breakfast"}))
		"golf": # choosing how to hit it, at whichever hole it is: golf_two@dream_golf@46.6,51.2=golf
			g.robot = null
			(g.story.dream() as Golf)._hit("")
			for k in 60: await get_tree().process_frame
			(g.game_on as Small.Swing).k = 0.62
			(g.game_on as Small.Swing).turn = 0.1
			for k in 60: await get_tree().process_frame
		"howto", "howto2": g.ui.over.add_child(Howto.new((Works.Rush.new({}) if what == "howto" else Small3.Stoke.new({})).teach()))
		"carry": g.play(Small3.Carry.new({"head": "Don't chink", "n": 11, "to": "the heron"}))
		"theory_water", "theory_pillow", "theory_chair":
			g.play(Theory.new({"which": what.get_slice("_", 1)}))
			for k in 90: await get_tree().process_frame
			var th := g.game_on as Theory
			if th: th.level = 0.62
		"pies":
			var pi := Pies.new({})
			g.play(pi)
			for k in 60: await get_tree().process_frame
			pi.said = "Leave it, hon. It's happier there."
			pi.shown = 2.0
		"tugs": g.play(Tugs.new({}))
		"acre":
			g.story.now.start.call()
			(g.story.week._flap.get_meta("flapping") as Tween).kill()
			var ac := Acre.new({"flap": g.story.week._flap})
			g.play(ac)
			for k in 60: await get_tree().process_frame
			ac.n = 4
			for k in 40: await get_tree().process_frame
		"tup0", "tup1", "tup2":
			var nf := int(what.right(1))
			var fr := Hark.Far.new({"box": nf, "at": g.place.things["ear%d" % nf].node})
			g.play(fr)
			while fr.t < Hark.Far.FIRST[nf] + Hark.Far.EVERY[nf] + 0.9: await get_tree().process_frame
			fr.marks = fr.about(fr.t - 0.9, 0.7)
		"hark", "hark_two":
			var hk := Hark.new({"which": "pool" if what == "hark" else "icebox", "heard": 0 if what == "hark" else 2})
			g.play(hk)
			for k in 60: await get_tree().process_frame
			hk.count = 7.4
		"dime", "dime_hem", "dime_crease":
			var dm := Dime.new({})
			g.play(dm)
			if what != "dime": dm.at = Vector2(1112, 560) if what == "dime_hem" else Vector2(610, 380)
			for k in 90: await get_tree().process_frame
		"dime_goat":
			var di := Dime.new({})
			g.play(di)
			for k in 60: await get_tree().process_frame
			di.at = Vector2(812, di.top(812) - 12)
			di.said = Dime.SIGHTS[2][3]
			di.seen = {"crease": 0.0, "hem": 0.0, "goat": 0.0}
		"dime_all":
			g.play(Dime.new({"all": true}))
			for k in 170: await get_tree().process_frame
		"dime_still":
			g.play(Dime.new({"far": true, "still": true}))
			for k in 230: await get_tree().process_frame
		"dime_far":
			g.play(Dime.new({"far": true}))
			for k in 230: await get_tree().process_frame
		"beam": g.play(Faraway.new({}))
		"letters": g.play(Letters.new({"words": "COME IN CLIVE"}))
		"stoke": g.play(Small3.Stoke.new({"head": "Forty winks"}))
		"ease": g.play(Small3.Ease.new({"head": "The General's elbow", "rounds": [["The shoulder, first", 0.88], ["Now the elbow. GENTLY", 0.74], ["And the finger. Mind the pigeon", 0.62]]}))
		"ease_face": g.play(Small3.Ease.new({"head": "So there's this horse", "what": "face", "who": "Imani", "yes": "Held it.", "rounds": [["He asks for a double room. For him and his wife", 0.74]]}))
		"tone": g.play(Small3.Tone.new({"head": "Being a traffic light", "rounds": [["Red. Firm, but not mad", "e8483a"], ["Yellow. As if you've just thought of something", "f0b030"], ["Green. Like opening a window", "4ac878"]]}))
		"hush": g.play(Small3.Hush.new({"head": "The pause", "who": "balloon", "rounds": ["\"Why did the balloon go to school?\"", "Not yet. Look at the ceiling. There isn't one", "Here it comes. Wait for ALL of them"]}))
		"hush_guests": g.play(Small3.Hush.new({"head": "Not yet, not yet", "rounds": ["They're looking for the good cookies", "They've sat down"]}))
		"horn": g.play(Small3.Horn.new({"head": "Something better", "who": ["The big one", "The brass one", "The shy one", "The ferry"], "rounds": [4, 5]}))
		"bed_lumps", "bed_shake", "bed_chase", "bed_pair", "bed_all": g.play(Beds.of(what.get_slice("_", 1), {"who": "Dr. Lindqvist", "c": ["3a7a72", "e0a030", "5a5ab8", "c84a4a", "8a5a9a"][["bed_lumps", "bed_shake", "bed_chase", "bed_pair", "bed_all"].find(what)], "motif": ["bed_all", "bed_lumps", "bed_shake", "bed_chase", "bed_pair"].find(what)}))
		"shaft", "shaft_calls", "shaft_top", "shaft_1", "shaft_2", "shaft_3", "shaft_4":
			var sh := Lift.shaft(g, {"shaft_calls": "calls", "shaft_top": "top"}.get(what, "riders"))
			g.play(sh)
			for k in 50: await get_tree().process_frame
			if what.right(1).is_valid_int():
				sh.y = what.right(1).to_int() * Shaft.GAP
				sh.landed = -1
			for k in 60: await get_tree().process_frame
		"buzz":
			g.play(Buzz.new({"rival": "The Host", "asked": Gameshow.ASKED, "quips": ["I got one RIGHT! Somebody ring my MOTHER!"], "cheers": ["CORRECT! They've done this BEFORE!"]}))
			for k in 220: await get_tree().process_frame
		"wobbly": g.play(Jelly.Wobbly.new({"head": "Hold it steady", "pace": 0.085}))
		"bounce":
			G.step_id = "jelly_words"
			(g.story.dream() as Jelly)._bits = []
			(g.story.dream() as Jelly)._loosen()
			for k in 30: await get_tree().process_frame
			(g.story.dream() as Jelly).spring.go = 3
			(g.story.dream() as Jelly).spring.vy = 14.0
			(g.story.dream() as Jelly).spring.up = 0.1
			for k in 9: await get_tree().process_frame
		"ride":
			g.robot = null
			g.ride.on = true
			g.ride._slow = -99.0
			g.ride._got = 1.0
			g._going = Vector3(8, 0, 0)
			g.you.turn(PI / 2, true)
			Input.action_press("g_run")
			for k in 14:
				g.ride._lean = -0.12
				await get_tree().process_frame
				Input.action_press("g_right", 0.7)
				Input.action_press("g_down", 0.7)
		"dust":
			g.dust(1.6)
			for k in 3: g._dusty().puff(g.you.position + Vector3(-0.5 - k * 0.5, 0.1, 0.5 + k * 0.5), Vector3(0, 0.4, 0), 0.13, g._floor_color())
			g.puffs._process(0.13)
			g.puffs.set_process(false)
		"choir": g.play(Small.Choir.new({"head": "Button eleven", "who": ["Mae", "Bev", "Walt", "Mavis"], "rounds": [4, 5, 5, 6]}))
		"stack": g.play(Small.Stack.new({"head": "Best white", "n": 7}))
		"swing": g.play(Small.Swing.new({"head": "The first"}))
		"pairs": g.play(Small2.Pairs.new({"head": "Eight pairs, in there somewhere", "n": 8}))
		"basket": g.play(Small2.Basket.new({"head": "Mind your head", "n": 11}))
		"chop": g.play(Small2.Chop.new({"head": "Mae's got the tune"}))
		"balance": g.play(Small2.Balance.new({"head": "Nine plates, no gravity", "n": 9}))
		"balance_town": g.play(Small2.Balance.new({"head": "Eleven plates", "n": 11, "where": "town"}))
		"stars": g.play(Small.Stars.new({"head": "Pegging out", "name": "The Great Sock", "stars": [Vector2(0.34, 0.04), Vector2(0.36, 0.42), Vector2(0.3, 0.72), Vector2(0.5, 0.94), Vector2(0.78, 0.86), Vector2(0.6, 0.6), Vector2(0.56, 0.06)]}))
		"calls": g.play(Small.Board.new({"to": ["The vet", "Lost and found", "The weather report", "Theo, aged nine", "The bishop's mother"], "calls": [["Hello, I've lost a glove, a hat and most of March, and I've somebody here who'd like a word about it.", 1, "Good."]], "wrong": ["a", "b", "c", "d", "e"]}))
		"another": Fuss.again(g)
		"sled":
			var sl := Small.Sled.new({})
			g.play(sl)
			for k in 60:
				Input.action_press("g_right" if k > 35 else "g_left", 0.8)
				Input.action_release("g_left" if k > 35 else "g_right")
				await get_tree().process_frame
			for k: String in ["g_left", "g_right"]: Input.action_release(k)
		"wheel": g.play(Small.Wheel.new({"prizes": ["A small cough", "Bankrupt", "One size up", "The good chair", "Bees (gentle)", "Another try", "One size down", "Eleven of something"]}))
		"cart": # everything Kit sells
			G.flags["cart"] = {"gold": true, "duck": true, "bell": true, "flag": true, "lamp": true, "ball": true, "wings": true}
			g.dress_cart()
		"hint": # the first thing it would tell you here
			for k in 6: await get_tree().process_frame
		"list": g.play(Works.List.new({"f": g.story.fixup, "at": 2}))
		"paint": g.play(Works.Paint.new({"c": "d8584e", "head": "Red doors"}))
		"dive": g.play(Works.Dive.new({}))
		"dive_up": # as high as it goes
			var up := Works.Dive.new({})
			g.play(up)
			for k in 6: await get_tree().process_frame
			up.part = 1
			up.high = 1.0
			up.y = 430.0
			up.set_process(false)
			for k in 6:
				up.queue_redraw()
				await get_tree().process_frame
		"scores": # and what they made of it
			var dv := Works.Dive.new({})
			g.play(dv)
			dv.part = 2
			dv.wet = 1.6
			dv.marks = [7.5, 6.0, 10.0]
			dv.set_process(false)
			for k in 6:
				dv.queue_redraw()
				await get_tree().process_frame
		"horse": g.play(Small3.Ease.new({"head": "So there's this horse", "what": "face", "who": "Imani", "rounds": [["There's this horse.", 3.0]]}))
		"foot": g.play(load("res://dreams/mountain.gd").Foot.new({}))
		"rush": g.play(Works.Rush.new({}))
		"guests": g.play(Works.Guests.new({"who": g.story.regulars.board()}))
		"other": # the back of the guest board
			g.play(Works.Guests.new({"who": g.story.regulars.board(), "more": g.story.manner.board()}))
			g.ui.over.get_child(-1).side = 1
			g.ui.over.get_child(-1).at = 4
		"strings":
			g.story.between.wake()
			var b: Dictionary = G.flags.between
			for i in b.ties.size(): b.ties[i].merge({"warm": [3, -3, 1, -1][i], "sweet": i == 0}, true)
			b.known[b.ties[0].a] = {"tea": 1, "joke": -1}
			b.known[b.ties[0].b] = {"plain": 0}
			b.past = [{"a": "breakfast", "b": "tide", "warm": -2, "sweet": false, "n": 0}]
			g.play(Works2.Strings.new(g.story.between.board()))
		"today": g.ui.show_today("Today", [["Room 5", true], ["Room 11, Professor Abara", false], ["The diner's other half, $18 on Walt's list", false]])
		"cabinet2": # the second round of something
			Cabinet.run(g, "stack")
			g.ui.over.get_child(-1).end(1.0)
		"cabinet":
			for k: String in ["pairs", "choir", "sled"]: Cabinet._keep(k, 3 + k.length())
			g.play(Cabinet.Page.new({"s": g.story, "at": 2}))
		"catalogue": g.play(Works2.Catalogue.new({"m": g.story.manner, "at": [1, 1]}))
		"catalogue2": g.play(Works2.Catalogue.new({"m": g.story.manner, "at": [5, 2]}))
		"cocoa":
			g.play(Works2.Cocoa.new({"head": "Cocoa, for anybody"}))
			g.ui.over.get_child(-1).full = 0.44
			g.ui.over.get_child(-1).pour = true
		"cocoa2":
			g.play(Works2.Cocoa.new({"head": "Cocoa, for anybody"}))
			g.ui.over.get_child(-1).full = 0.7
			g.ui.over.get_child(-1).part = 1
		"arrivals":
			g.play(Works2.Arrivals.new({"head": "The arrivals"}))
			g.ui.over.get_child(-1).many = 6
			g.ui.over.get_child(-1)._next()
			g.ui.over.get_child(-1).part = 2
			g.ui.over.get_child(-1)._ask()
		"moved":
			g.play(Works2.Moved.new({"head": "What's moved?"}))
			g.ui.over.get_child(-1).found = 7
			g.ui.over.get_child(-1)._next()
			g.ui.over.get_child(-1)._swap()
			g.ui.over.get_child(-1).part = 2
		"spot": g.play(Small.Spot.new({"lines": ["He's doing the walk."]}))
		"ask":
			Settings.big = true
			Settings.apply()
			g.ui.toast("Feather duster", "It's ticklish. Ask anybody.", UI.AMBER)
			g.ui.say("Harlan", "I've got to be in Tucson by... I've got to be somewhere by something. Haven't I?")
			g.ui.ask(["You're sitting down.", "When did you last taste one?", "Tucson's shut.", "Hold on. I'll need to look that up, and it's a very long book, and I've only the one pair of glasses."])
			for k in 30: await get_tree().process_frame
		"bigbag":
			Settings.big = true
			Settings.apply()
			G.keeps = Keeps.ALL.keys()
			g.bag(3)
		"note":
			g.say("You", "You press the bacon. It sighs, all forty feet of it, and lies down across the coffee.", "*")
			for k in 30: await get_tree().process_frame
			g.ui.finish_line()
		"talk":
			g.use(g.story.targets(g.story.now)[0])
			for k in 60: await get_tree().process_frame
			g.ui.finish_line()
		"do": # whatever this step does, up to the page it opens
			g.story._do(g.story.targets(g.story.now)[0])
			for k in 900:
				await get_tree().process_frame
				if g.ui.over.get_child_count() > 0: break
				g.ui.advanced.emit()
	for k in 8: await get_tree().process_frame
	if g.ui.over.get_child_count() > 0: g.ui.over.get_child(-1).robot = false
	for m in g.ui.over.get_children(): m.t = maxf(m.t, 3.0)


## Stands in for the robot, and does nothing at all.
class Nobody extends Node:
	var pace := 11.0
	var aim := ""
	func heard(_who: String, _text: String) -> void: pass
	func choose(_options: Array) -> int: return 0
