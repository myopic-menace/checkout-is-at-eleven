class_name Field
extends RefCounted
## The field over the road, in "Just the motel". It's empty, and there's a jar. Everything that goes in it is paid for out of tips,
## it stays there, and there's something to do with it. What's been bought is in G.flags.field.

## What it is: [its name, how much, what's said about it on the page, where it goes, what they say when it's up]
const ALL := {
	"piano": ["A piano", 40, "It's been left out in the rain. It's found its own notes.", Vector3(30.0, 0, 50.4), "It took four people to carry it and one to say \"left a bit\"."],
	"wheel": ["A wheel of luck", 60, "One try a day. It's fixed, but nobody knows which way.", Vector3(24.0, 0, 48.6), "It went around once on its own, to see what it was like."],
	"pond": ["A duck pond", 75, "There's a hole already. It only wants the wet part.", Vector3(28.4, 0, 56.0), "The ducks came with the water. There was a slip to sign."],
	"you": ["A statue of you", 95, "Everybody's chipped in. You've chipped in the most.", Vector3(19.0, 0, 46.6), "They got your nose right. It took three goes. The other two are behind the diner."],
	"band": ["A bandstand", 115, "There's no band. There's nowhere for one to stand. You see the problem.", Vector3(36.0, 0, 53.8), "A band turned up inside the hour. Nobody'd called."],
	"balloon": ["A balloon", 135, "The kind you can go up in. It comes down again. That's the expensive part.", Vector3(44.8, 0, 53.6), "It's tied on. Walt tied it. So it's either there for good, or it isn't."],
	"clock": ["A town clock", 155, "It'd be nice to know. Not that anybody'd change anything.", Vector3(11.6, 0, 49.6), "It says eleven. It said eleven when it was in the box. Nobody's got the heart."],
	"mill": ["A windmill", 180, "It doesn't grind anything. It only likes the wind.", Vector3(20.6, 0, 56.2), "It's going around the wrong way. It says it's everything else."],
	"light": ["A lighthouse", 210, "It's sixty miles to the sea. You can't be too careful.", Vector3(4.2, 0, 53.6), "No ships so far. So it's working."],
	"castle": ["A castle", 260, "Sand. With real flags on. You can't go in, but you can be looked down on.", Vector3(12.4, 0, 57.2), "That's the field full. There's nothing left to want. Somebody'll think of something."]}
const SAYS := {
	"piano": ["You play the bit everybody knows. Nobody knows the next bit.", "Somebody's written the notes on it in chalk. They've written \"this one\" and \"not this one\".", "It's got a bird's nest in the low end. It improves the low end."],
	"pond": ["You throw a bit of toast in. There's a meeting about it.", "The big duck gives you a look. The look says, \"And?\"", "They're all asleep, going very slowly around. It's like a clock that doesn't mind."],
	"you": ["It's you, but you've got your shoulders back.", "There's a plate on it. It says HOUSEKEEPING, and under that it says NOT NOW.", "Somebody's put a tiny towel over its arm. It's folded properly. You check."],
	"band": ["You get up and take a bow. It costs nothing, and it's surprising how much it helps.", "You tap the microphone. The whole town says \"hello\" back.", "They do the one that goes hm hm hmmm. You're on the triangle. You miss it. It's lovely."],
	"clock": ["It says eleven. It's %s. You look at it. It looks at you. It says eleven.", "%s, and it's eleven. It's very sure of itself, for a clock.", "It's eleven, it says, and all's well. It's %s. All IS well."],
	"mill": ["It turns. That's all it does. You watch it for longer than you'd planned to.", "There's a door in the bottom, and behind it there's a draft, with its feet up.", "It creaks every fourth time around. You wait for it. There it is."],
	"light": ["It goes around. It lights up the diner, and then a cow, and then you.", "There's a book for ships to sign. A truck's signed it.", "Somebody's knitted it a scarf. It's gone around twice, and it'll need another."],
	"castle": ["A small flag goes up as you get there. Then it goes down again. It was lunch.", "There's a moat. It's got a duck in it, on secondment.", "You knock. It leaves a bit of a dent. You smooth it over."]}
const WINS := ["\"NOTHING.\" It says it in gold, with lights around it.", "\"ANOTHER TRY.\" Tomorrow, it means.", "\"FOUR DOLLARS.\"", "\"NINE DOLLARS.\"", "\"A POSTCARD.\"", "\"A NICE DAY.\" It's been one so far.", "\"ELEVEN DOLLARS.\""]
const PAYS := [0.0, 0.0, 4.0, 9.0, -1.0, 1.0, 11.0]
## Who'd rather be over there, once there's something to be over there for. Everybody else has got a counter to stand behind.
const GO := ["Pim", "Lou", "Dr. Lindqvist", "Doris", "Reggie", "Mavis", "Vera", "Sol", "Leon", "Flo", "Dotty", "June", "Aldo", "Theo", "Odette", "Harlan", "Iggy", "Professor Abara", "Burt", "Peg"]

var g: Game
var s: Story
var r: Rounds
var _sails: Node3D
var _wheel: Node3D
var _beam: Node3D
var _t := 0.0


func got() -> Array: return G.flags.get("field", [])
func has(k: String) -> bool: return r.sandbox.on() and k in got()


# ---------------------------------------------------------------- what's in it

func build(p: Place) -> void:
	if not r.sandbox.on(): return
	var t := s.town
	for k: String in ALL: if has(k):
		var at: Vector3 = ALL[k][3]
		var o := {"id": "field_" + k, "name": "The " + ALL[k][0].trim_prefix("A ") if k != "you" else "You", "solid": true}
		match k:
			"piano": t.add("d_piano", at.x, at.z, 30, {}, o)
			"wheel":
				_wheel = null
				t.add("d_wheel", at.x, at.z, 45, {}, o.merged({"s": 0.8}))
			"pond":
				t.add("pool", at.x, at.z, 0, {"w": 5.4, "d": 3.0}, o)
				t.add("h_ducks", at.x, at.z, 20)
			"you":
				t.add("d_plinth", at.x, at.z, 0, {}, o.merged({"s": 0.3}))
				var f := Person.make("Statue", Cast.look("You"))
				f.position = at + Vector3(0, 0.42, 0)
				f.scale = Vector3.ONE * 1.5
				f.pose = "cheer"
				p.add_child(f)
				f.turn(deg_to_rad(45), true)
			"band":
				t.add("d_stage", at.x, at.z, 0, {}, o.merged({"s": 0.42}))
				t.add("d_musicstand", at.x - 0.6, at.z + 0.2, 180, {}, {"y": 0.42, "s": 0.8})
				for i in 2: t.add("bulb", at.x - 1.8 + i * 3.6, at.z + 1.0, 0, {"lc": "ffd090", "e": 2.0, "r": 7.0}, {"y": 2.2})
			"balloon":
				t.add("crate", at.x, at.z, 20, {}, o)
				t.add("d_balloon", at.x, at.z, 0, {"r": 2.4, "a": "e0584a", "b": "f4e0b0"})
			"clock": t.add("d_giantclock", at.x, at.z, 45, {}, o.merged({"s": 0.45}))
			"mill":
				t.add("d_mill", at.x, at.z, 40, {}, o.merged({"s": 0.62}))
				_sails = t.add("d_sails", at.x + 1.35, at.z + 1.6, 40, {}, {"y": 4.46, "s": 0.62})
			"light":
				t.add("d_lighthouse", at.x, at.z, 0, {}, o.merged({"s": 0.42}))
				_beam = t.add("bulb", at.x + 3.0, at.z, 0, {"lc": "fff0c0", "e": 3.0, "r": 12.0}, {"y": 3.0})
			"castle": t.add("d_castle", at.x, at.z, 0, {}, o.merged({"s": 0.42}))
		p.things["field_" + k].use = true
		p.things["field_" + k].verb = {"piano": "Play it", "wheel": "Spin it", "pond": "Feed the ducks", "balloon": "Go up", "band": "Take a bow", "clock": "Check the time"}.get(k, "Look at it")


func tick(dt: float) -> void:
	_t += dt
	if G.place != "town" or not r.sandbox.on(): return
	if is_instance_valid(_sails): _sails.rotation.z = _t * 0.5
	if is_instance_valid(_beam): _beam.position = ALL.light[3] + Vector3(sin(_t * 0.6) * 5.0, 3.0, cos(_t * 0.6) * 5.0)


## Of an afternoon and an evening there's always somebody in it, and more of them the more there is.
func guests(here: Dictionary) -> void:
	if not r.sandbox.on() or got().is_empty() or s.town.part() == "am" or r.sandbox.rule("dozy"): return
	var day := r.season.rested()
	var l := GO.filter(func(w: String) -> bool: return Town.SPOTS.has(w) and not here.has(w) and Town.SPOTS[w].has(s.town.part()))
	for i in mini(1 + got().size() / 2, 5):
		if l.is_empty(): return
		var who: String = l.pop_at(hash("field%d%d" % [day, i]) % l.size())
		var at: Vector3 = ALL[got()[(day + i * 3) % got().size()]][3]
		var to := at + Vector3(3.0, 0, 0).rotated(Vector3.UP, i * 1.1 - 1.9)
		here[who] = [clampf(to.x, 2.0, 46.0), clampf(to.z, 45.0, 58.4), rad_to_deg(atan2(at.x - to.x, at.z - to.z))]


# ---------------------------------------------------------------- paying for it

## The page on the noticeboard. The dearest things only turn up once there's something for them to stand next to.
func page(back: Callable) -> void:
	var rows := []
	for k: String in ALL:
		if has(k): rows.append([ALL[k][0] + "  \u2713", func() -> void: pass, 0, ALL[k][4]])
		elif rows.size() < got().size() + 4: rows.append(["%s: $%d" % [ALL[k][0], ALL[k][1]], _buy.bind(k), 0, ALL[k][2] if G.tips >= ALL[k][1] else ALL[k][2] + " You've got $%.2f." % G.tips])
	rows.append(["Back", back])
	g._over(Mini.Menu.new({"head": "The field over the road", "sub": "%d of %d. It all comes out of the jar." % [got().size(), ALL.size()], "rows": rows, "back": back, "shade": 0.8, "at": got().size() if got().size() < ALL.size() else rows.size() - 1}))


func _buy(k: String) -> void:
	if G.tips < ALL[k][1]:
		Sound.play("bad", -10.0)
		g.ui.toast("Not yet", "It's $%d, and there's $%.2f in the jar." % [ALL[k][1], G.tips], UI.AMBER)
		return
	g.close_top()
	G.tips -= ALL[k][1]
	G.flags["field"] = got() + [k]
	await _up(k)


func _up(k: String) -> void:
	var at: Vector3 = ALL[k][3]
	s.town._part = ""
	await s.fixup.rebuild(at + Vector3(0.6, 0, -3.6))
	g.busy += 1
	g.cam(at + Vector3(0, 1.0, 0), g.home_zoom() * 1.15)
	Sound.play("win", -6.0)
	g.busy -= 1
	await g.talk([ALL[k][4]])
	g.cam_back()
	g.postcard()
	r.sandbox.count("field")
	G.save()


# ---------------------------------------------------------------- having it

func use(id: String) -> bool:
	if not id.begins_with("field_"): return false
	var k := id.trim_prefix("field_")
	match k:
		"wheel": await _spin()
		"balloon": await _aloft()
		_:
			if k == "piano": _tune()
			if k == "band": Sound.play("cheer", -8.0)
			if k == "pond": Sound.play("splash", -10.0)
			var n: int = _seen.get(k, r.season.rested())
			_seen[k] = n + 1
			var line: String = SAYS[k][n % 3]
			await g.talk([line % s.clock().get_slice("   ", 1) if k == "clock" else line])
	return true


var _seen := {}


func _tune() -> void:
	var l := [0, 4, 7, 12, 7, 4, 9, 7]
	for i in l.size():
		if G.place != "town": return
		Sound.play("chime", -8.0, pow(2.0, (l[i] - 5) / 12.0))
		await g.get_tree().create_timer(0.17).timeout


func _spin() -> void:
	var day := r.season.rested()
	if int(G.flags.get("spun", -1)) == day:
		await g.talk(["It's had its go for today. So have you."])
		return
	G.flags["spun"] = day
	var i := randi() % WINS.size()
	g.busy += 1
	for j in 14:
		Sound.play("tick", -6.0, 1.3 - j * 0.04)
		await g.get_tree().create_timer(0.05 + j * 0.014).timeout
	g.busy -= 1
	Sound.play("ding" if i > 1 else "boing", -4.0)
	await g.talk([WINS[i]])
	if PAYS[i] > 0.0: g.tip(PAYS[i])
	elif PAYS[i] < 0.0: g.postcard()
	G.save()


## All the way up, for a look at the lot of it.
func _aloft() -> void:
	g.busy += 1
	Sound.play("whoosh", -8.0, 0.7)
	g.cam(Vector3(36, 0, 32), 46.0)
	await g.wait(3.2)
	g.busy -= 1
	await g.talk([["There's the whole town. You could put a towel over it.", "You can see every bed you've ever made. You can't, but you know where they are.", "It's very quiet. Somebody down there's waving. You wave. It was a sheet."][r.season.rested() % 3]])
	g.cam_back()
