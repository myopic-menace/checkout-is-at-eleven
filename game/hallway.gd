class_name Hallway
extends RefCounted
## The hallway there isn't, and what's in it on each of the fifteen nights. The first one goes round and round. After that it knows you,
## it goes straight there, and there's something different to do on the way. Its steps start "h2_" and so on, and come before each "hall2".
## It's also where the last housekeeper wrote things down for whoever came next.

var s: Story
var g: Game:
	get: return s.town.g
var p: Place # this one, tonight
var _n := 0 # which night it is
var _t := 0.0
var _told := {} # what's been remarked on, this time down it
var _level := 1.0 # how much is left in the tank
var _wave := 0.0 # how far through a breath it is, on the night with the water
var _wet := 0.0
var _load: Node3D # what's being pushed
var _shoes: Array[Node3D] = []
var _tread := 0.0
var _late := 0.0
var _still := 0.0
var _heard := 0
var _was := Vector3.ZERO
var _shove := 0.0

const END := 26.0 # where it stops
const MID := 4.5
## Numbered, in pencil, for whoever's next. The first is on the cart, and there's one a night from then on.
const RULES := ["", "Never sit down.", "It's longer the first time. Keep walking. It isn't being rude, it's shy.", "Shoes off from here. It can feel you.", "Two hands, and don't run. I ran.", "It won't ask. You have to ask it.",
	"If there's footsteps behind you, don't worry. They've only ever been friendly.", "You'll go home with the tune in your head. That's all right. It was in there already.", "It says sorry a lot. Say \"What for?\" It never knows.",
	"Five minutes is longer than you'd think, down here.", "If you've got to yawn, do it facing the other way. It's catch", ""]
## What you make of them.
const THOUGHTS := {2: ["There's writing on the wallpaper. It's in pencil, about as high up as somebody pushing a cart."], 4: ["There's a ring on the carpet, under it. It's about the size of a bucket."], 6: ["You didn't have footsteps behind you. You have now that you've read it."],
	8: ["Somebody's drawn a little face next to it. It's got its eyebrows up."], 9: ["It's not as neat as the others. It leans."], 10: ["It stops there. There's just a long wobbly line after that, going down."],
	11: ["That's all there is of it. There's a number, and then the pencil goes for a walk."]}
## Doors that aren't what they ought to be. By the night, and then by how far down.
const DOORS := {2: {60: {"odd": 1}, 50: {"odd": 1}, 35: {"odd": 1}}, 7: {65: {"words": "10", "ajar": true}, 50: {"words": "12", "ajar": true}, 35: {"words": "10", "ajar": true}}, 12: {45: {"words": "10", "ajar": true}}}
const PLAIN := ["It's a 10. There's nothing the matter with it. It looks a bit hurt.", "It's a 12. It's just a 12.", "You try the handle. It's a very ordinary handle. It's proud of that.", "It's a door. You've been a housekeeper for two days. You know a door when you see one.", "10. You give it a wipe while you're here."]


## Which night it is, going by the step that's on.
func night() -> int:
	var id: String = s.steps[s.n].id
	for q: String in ["sleep", "hall", "h"]:
		if id.begins_with(q) and id.trim_prefix(q).get_slice("_", 0).is_valid_int(): return id.trim_prefix(q).get_slice("_", 0).to_int()
	return clampi(G.day, 1, 15)


## What there is to do on the way there. These go in just before the step with the door in it.
func steps(n: int) -> Array:
	match n:
		2: return [{"id": "h2_odd", "goal": "Follow the humming", "sub": "Some of these doors aren't right. You'd know. You do doors.", "at": ["odd0", "odd1", "odd2"], "hide": true, "verb": "Look closer", "do": _odd}]
		3: return [{"id": "h3_shoes", "goal": "Go down the hall", "sub": "You know the way by now.", "at": "shoes", "verb": "Take yours off, too", "do": _shoes_off}]
		4: return [{"id": "h4_carry", "goal": "Take it down the hall", "sub": "Walk. When the floor comes up, stand still.", "live": _carrying, "bot": _down, "arrow": _ahead, "do": _carried}]
		5: return [{"id": "h5_which", "goal": "Find the right door", "sub": "They all say 11 tonight. Only one of them's breathing.", "at": ["nd0", "nd1", "nd2", "nd3"], "one": true, "right": "nd2", "hide": true, "verb": "Listen", "do": _which}]
		6: return [{"id": "h6_walk", "goal": "Read it to Room 11", "sub": "Keep walking.", "live": _followed, "bot": _down, "arrow": _ahead, "do": _stop}, {"id": "h6_turn", "goal": "Turn around", "sub": "You'll have to, sooner or later.", "at": "behind", "verb": "Turn around", "start": _put_behind, "do": _turned}]
		7: return [{"id": "h7_doors", "goal": "Hum it on the way", "sub": "There's a light on in some of these.", "at": ["hum0", "hum1", "hum2"], "verb": "Hum it", "do": _hummed}]
		8: return [{"id": "h8_still", "goal": "Listen for footsteps", "sub": "Stand quite still. It's a long way off.", "live": _listening, "bot": func() -> Vector3: return g.you.position, "hide": true, "do": _listened}]
		9: return [{"id": "h9_push", "goal": "Get her down the hall", "sub": "She's wider than it is.", "at": "pillow", "verb": "Push", "stay": true, "do": _push}]
		10: return [{"id": "h10_walkers", "goal": "Turn the sleepwalkers around", "sub": "By the shoulders. Gently. Don't wake them.", "at": ["@Kit", "@Gil", "@Mae"], "verb": "Turn them around", "do": _walker}]
		11: return [{"id": "h11_pins", "goal": "Get down the hall", "sub": "It's had pins and needles. It's getting over it.", "live": _staggering, "bot": _down, "arrow": _ahead, "do": _steady}]
		12: return [{"id": "h12_beg", "goal": "See who's whispering", "sub": "Somebody's up, and it isn't you.", "at": "beg", "verb": "Bend down", "do": _begged}]
		13: return [{"id": "h13_rule", "goal": "Go down the hall", "sub": "There's a clean bit of wallpaper, and there's a pencil.", "at": "blank", "verb": "Write something", "do": _wrote}]
		14: return [{"id": "h14_window", "goal": "Look out of the window", "sub": "There's never been a window.", "at": "window", "verb": "Look out", "do": _window}]
	return []


## The whole story, with the nights in it.
func weave(l: Array) -> Array:
	var out := []
	for st: Dictionary in l:
		if st.id.begins_with("hall") and st.id.trim_prefix("hall").is_valid_int():
			for q: Dictionary in steps(st.id.trim_prefix("hall").to_int()):
				q.place = "hall"
				out.append(q)
		out.append(st)
	return out


func _past(id: String) -> bool: return s.past(id)
func _down() -> Vector3: return Vector3(MID, 0, minf(g.you.position.z, END + 5.0) if g.you.position.z < END + 5.0 else END + 4.0)
func _ahead() -> Vector3: return Vector3(MID, 1.6, maxf(END + 2.0, g.you.position.z - 8.0))


# ---------------------------------------------------------------- what's in it

## One of the doors along the side.
func door(to: Place, z: int, ten: bool) -> void:
	p = to
	_n = night()
	var o: Dictionary = DOORS.get(_n, {}).get(z, {})
	if _n == 5: # they all say so, till you've found it
		if z in [65, 50, 40]: return # these can be listened at, and come after
		if not _past("h5_which"): o = {"words": "11"}
	if o.is_empty(): _put("d_halldoor", 2.08, z, 90, {"n": 10 if ten else 12})
	elif _n != 2: _put("hw_door", 2.08, z, 90, o) # and so do the odd ones


func _put(kind: String, x: float, z: float, turn: float, o := {}, use := {}) -> Node3D:
	use["free"] = true
	return p.put(kind, x, z, turn, o, use)


## Something on the wall, and where you stand for it.
func _wall(id: String, called: String, kind: String, z: float, o := {}, look := "", use := {}) -> void:
	_put(kind, 2.1, z, 90, o, use.merged({"id": id, "name": called, "look": look}))
	p.things[id].at = Vector3(3.2, 0, z)
	p.things[id].reach = 1.7


func build(to: Place) -> void:
	p = to
	_n = night()
	_t = 0.0
	_told = {}
	_level = float(G.flags.get("h4", 1.0))
	_wave = 0.0
	_wet = 0.0
	_load = null
	_shoes = []
	_tread = 0.0
	_still = 0.0
	_heard = 0
	_shove = 0.0
	if _n < 2: return # that one never stops, till it does
	stops(p)
	if _n != 5: _last(MID, END, 0.0)
	else: _wall_door("nd3", 0, END)
	if _n <= 11: # and what was written there, by whoever was here before
		var z := 57.5 if _n == 6 else 67.5
		_put("hw_writing", 2.1, z, 90, {"n": _n})
	match _n:
		2:
			_wall("odd0", "A door", "hw_door", 60, {"words": "12", "flip": not G.did("h2_odd:odd0")})
			_wall("odd1", "A very small door", "hw_door", 50, {"words": "1", "c": "7a5a9a"}, "", {"s": 0.36})
			_wall("odd2", "A door", "hw_door", 35, {"wet": true, "words": "12"})
			for i in 5: _wall("plain%d" % i, "A door", "tube", [75, 70, 65, 45, 40][i], {"lc": "ffc878", "e": 0.0, "r": 0.1}, PLAIN[i])
		3: if not _past("h3_shoes"): _pair("shoes", MID + 1.6, 36.0, "Somebody's shoes")
		4:
			_put("hw_ring", 3.6, 67.0, 0)
			if not _past("h4_carry"): _load = _put("hw_tank", MID, 76.0, 90, {}, {})
		5:
			_wall_door("nd0", 65)
			_wall_door("nd1", 50)
			if _past("h5_which"): _last(2.1, 40.0, 90.0)
			else: _wall_door("nd2", 40)
		6:
			if _past("h6_turn"): _sit()
			elif _past("h6_walk"): _put_behind()
		7:
			_sit()
			for i in 3: _wall("hum%d" % i, "A door, open a crack", "tube", [65, 50, 35][i], {"lc": "ffd890", "e": 0.0, "r": 0.1})
		8: _sit()
		9:
			_sit()
			if not _past("h9_push"):
				var at := 66.0 - 9.0 * int(G.flags.get("h9", 0))
				_load = _put("d_hugepillow", MID, at, 0, {"tilt": 0.0, "roll": 0.0}, {"s": 0.36, "id": "pillow", "name": "The World's Largest Pillow", "look": "She's holding her breath."})
				_load.set_meta("always", true)
				p.things["pillow"].at = Vector3(MID, 0, at + 1.4)
				p.things["pillow"].reach = 1.9
		10:
			for q: Array in [["Kit", 60.0], ["Gil", 51.0], ["Mae", 42.0]]:
				if not G.did("h10_walkers:@" + q[0]): p.person(q[0], MID, q[1], 0, "sleepwalk")
		11: for i in 8: _put("hw_pencil", 2.1, 65.0 - i * 5.0, 90, {"n": i, "w": 5.0, "down": i == 7})
		12: _wall("beg", "A door, open a crack", "tube", 45, {"lc": "ffd890", "e": 0.0, "r": 0.1})
		13:
			var mine := int(G.flags.get("rule", 0))
			_wall("blank", "A clean bit of wallpaper", "hw_writing", 47.5, {"n": 12 if mine > 0 else 0}, "" if mine == 0 else "\"12. %s\" It's in your writing." % OWN[mine - 1])
		14: _wall("window", "A window", "hw_window", 47.5)


## The end of it, with wallpaper on.
func stops(to: Place) -> void:
	to.put("hw_end", MID, END, 0, {}, {"free": true})
	to.block(Vector3(MID, 0, END - 0.3), Vector3(5, 3, 0.4))


## The one you've come for.
func _last(x: float, z: float, turn: float) -> void:
	_put("d_halldoor", x, z, turn, {"n": 11, "end": 1, "open": _n == 3}, {"id": "door11", "name": "Room 11", "look": "."})
	if turn != 0.0: p.things["door11"].at = Vector3(3.2, 0, z)
	p.things["door11"].reach = 2.0


func _wall_door(id: String, z: int, end := 0.0) -> void:
	var o := {"words": "11", "warm": id == "nd2"}
	if end > 0.0: _put("hw_door", MID, end, 0, o, {"id": id, "name": "Room 11", "look": ""})
	else: _wall(id, "Room 11", "hw_door", z, o)
	p.things[id].reach = 1.9


func _pair(id: String, x: float, z: float, called: String, turn := 180.0) -> void:
	_shoes = []
	for i in 2: _shoes.append(_put("hw_shoe", x - 0.13 + i * 0.26, z, turn, {"n": i}, {"s": 0.85}))
	p.add_thing(id, _shoes[0], called, "Size nine. They're scuffed on the inside of the left one, from kicking a brake off.", 1.5)
	p.things[id].at = Vector3(x, 0, z)


## On either side of the door, like a pair of dogs.
func _sit() -> void:
	_pair("oldshoes", MID + 1.5, END + 1.1, "The shoes", 0.0)
	p.things["oldshoes"].look = "Size nine. They've made themselves at home."


## Down on the carpet, with your back against the door.
func settle(news := false) -> void:
	g.you.position = Vector3(MID, 0, END + 0.75)
	g.you.turn(0.0, true)
	g.you.pose = "ground"
	Sound.play("rustle", -8.0)
	if news: g.place.put("hw_news", MID, END + 1.55, 0, {}, {"free": true})


# ---------------------------------------------------------------- walking down it

func tick(dt: float) -> void:
	if p == null or not is_instance_valid(p) or g.place != p or _n < 2: return
	_t += dt
	var z := g.you.position.z
	g.stage.want_zoom = 11.0 + sin(_t * 0.8) * 0.35
	if g.busy > 0: return
	if _n <= 11 and z < (57.5 if _n == 6 else 67.5) + 1.4 and not G.did("rule_%d" % _n):
		_read(_n)
		return
	match _n:
		3: # they wait till you're past, so as not to be rude
			for l: OmniLight3D in p.find_children("*", "OmniLight3D", true, false):
				if l.global_position.z > z + 2.5: l.set_meta("energy", move_toward(float(l.get_meta("energy", 0.0)), 0.0, dt * 1.6))
			if z < 60.0: _say("dark", "The lamps go out behind you, one at a time. They wait till you're past.")
			if z < 48.0: _say("dark2", "They're only saving electricity. That's all that is.")
		10:
			for w: String in ["Kit", "Gil", "Mae"]:
				if p.folk.has(w) and s.wants("@" + w):
					var f: Person = p.folk[w]
					if f.position.distance_to(g.you.position) > 2.0:
						f.position.z += sin(_t * 0.5 + f.position.x) * dt * 0.5
						f.turn(0.0 if sin(_t * 0.5 + f.position.x) > 0.0 else PI)
						f.speed = 0.5
					else: f.speed = 0.0
					p.things["@" + w].at = f.position


func _say(id: String, words: String) -> void:
	if _told.has(id) or g.robot != null: return
	_told[id] = true
	g.bark(words)


func _read(n: int) -> void:
	var l: Array = THOUGHTS.get(n, []).duplicate()
	var words := "\"%d. %s\"" % [n, RULES[n]] if n != 10 else "\"10. %s" % RULES[10]
	if n == 11: words = "\"11.\""
	if n in [2, 4, 9, 10, 11]: l = [l[0], words] if n in [2, 9] else [words] + l
	else: l = [words] + l
	if n == 2: l.append("It's signed. It just says C.")
	Sound.play("paper", -10.0)
	await g.talk(l)
	found(n)


func found(n: int) -> void:
	G.done("rule_%d" % n)


## For the notes in your bag.
func notes() -> Array:
	return ([["The last housekeeper sat with Room 11 for five minutes, and nodded off. It put them out somewhere comfy. It starts with an N.", s.past("bag_bed")]] if G.did("last_one") else []) + range(1, RULES.size()).filter(func(n: int) -> bool: return G.did("rule_%d" % n)).map(func(n: int) -> Array: return [("C.'s list" if G.did("rule_2") else "A list") + " for whoever's next. " + ("%d: %s" % [n, RULES[n]] if n < 10 else "10: It's catching. (It trails off.)" if n == 10 else "11: (There's nothing after it.)"), true])


# ---------------------------------------------------------------- the second night: doors

func _odd(id: String) -> void:
	match id:
		"odd0":
			await g.talk(["It's a 12. It's the right number. It's only on its head.", "You turn it the right way up. It squeaks, and it's grateful, and it swings straight back around again.", "You leave it. Some of them are just like that."])
		"odd1":
			Sound.play("chitter", -12.0, 1.3)
			await g.talk(["It comes up to your knee. It doesn't say 10 or 12. It says 1.", "You knock, with one finger. There's a scuffling.", "\"Next along,\" says a very small voice. \"EVERYBODY does that.\""])
		"odd2":
			Sound.play("squeak", -10.0, 0.6)
			await g.talk(["This one's still wet. Somebody's painted a 12 on it, and they've gone over the edges.", "You have a look under it, with your thumb. There's a 13. Under the 13 there's a bit that says NOBODY HERE.", "Under that it says \"please\"."])
	if s.targets(s.now).filter(func(q: String) -> bool: return not G.did("h2_odd:" + q)).size() <= 1:
		Sound.play("hum", -6.0, 0.6)
		await g.talk(["The humming's stopped. You get the feeling that somebody's been caught.", "And there's a light on, right down at the end."])


# ---------------------------------------------------------------- the third: shoes

func _shoes_off(_id: String) -> void:
	await g.talk(["There's a pair of shoes on the carpet, side by side, with the toes to the wall. They're size nine. There's dust on them.", "Whoever it was took them off here, and went on down there, and didn't come back for them.",
		"You take yours off as well. You put them next to the others, so they've got company."])


# ---------------------------------------------------------------- the fourth: water

func _carrying(dt: float) -> bool:
	if not is_instance_valid(_load): return true
	var y := g.you.position
	_load.position = Vector3(y.x, _load.position.y, y.z - 1.05)
	_load.rotation.y = PI / 2
	_wave += dt
	_wet = maxf(0.0, _wet - dt)
	var round_ := fmod(_wave, 6.5) # it's a breath: a bit of quiet, a word of warning, and then up it comes
	if round_ > 4.0 and round_ < 5.3: _warn(int(_wave / 6.5))
	var up := round_ > 5.3
	p.position.y = sin((round_ - 5.3) / 1.2 * PI) * 0.35 if up else 0.0
	var v := g.you.speed
	var spill := 0.0
	if up and v > 0.6: spill = 0.16
	elif v > Game.WALK + 0.5: spill = 0.1
	if spill > 0.0 and g.robot == null:
		_level = maxf(0.2, _level - spill * dt)
		_load.rotation.z = sin(_wave * 22.0) * 0.05
		if _wet <= 0.0:
			_wet = 0.9
			Sound.play("splash", -8.0, 1.5)
			_put("hw_ring", y.x + randf_range(-0.6, 0.6), y.z - 0.6, randf() * 360.0, {"r": 0.16})
			g.bark(["Slop.", "That was Leon's end of it.", "Not the fish tank. Not the FISH TANK.", "It's all right. It's only carpet.", "Walk. You're a professional."][randi() % 5])
	else: _load.rotation.z = move_toward(_load.rotation.z, 0.0, dt)
	g.ui.goal("Take it down the hall", ("Walk. When the floor comes up, stand still." if not up else "Stand still!") + "  %d%% left" % int(_level * 100))
	return y.z < END + 5.2


func _warn(k: int) -> void:
	if _told.has("in%d" % k): return
	_told["in%d" % k] = true
	Sound.play("hum", -8.0, 0.4)
	g.bark("It's breathing in. Stand still." if k < 2 else ["In.", "Here it comes.", "Hold it."][k % 3])


func _carried(_id: String) -> void:
	p.position.y = 0.0
	G.flags["h4"] = _level
	await g.talk(["You've done it. You didn't lose a drop. You're so pleased that you nearly wave your arms about."] if _level > 0.97 else ["There's a bit less of it than there was. There's a trail of rings behind you, all down the carpet, next to somebody else's."] if _level > 0.6 else ["There's rather more of it in your shoes than you'd like. It's still a lot of water. It'd still do a horse."])


# ---------------------------------------------------------------- the fifth: they all say 11

func _which(id: String) -> void:
	match id:
		"nd0":
			Sound.play("vacuum", -16.0, 1.3)
			await g.talk(["You put your ear to it. There's a vacuum cleaner in there, practicing.", "It hears you, and it stops, and it pretends to be a coat."])
		"nd1": await g.talk(["You listen. Somebody's listening back.", "\"...Is it you?\" says somebody. \"No,\" you say. \"Oh, good,\" they say. \"Me neither.\""])
		"nd3": await g.talk(["You put your ear to it. You can hear the wall behind it.", "It isn't a door at all. It's the end of the hallway, dressed up. It's made a real effort with the handle."])
		"nd2":
			Sound.play("sleep", -4.0, 0.6)
			await g.talk(["In.", "Out.", "It's this one. The light under the door gets a bit brighter, and a bit dimmer.", "All the other numbers go back to being a 10, or a 12. You can hear them do it, all the way up the hall. Click. Click. Click."])
			p.remove("nd2")
			_last(2.1, 40.0, 90.0)
			G.done("odd_right")


# ---------------------------------------------------------------- the sixth: somebody behind you

func _followed(dt: float) -> bool:
	var v := g.you.speed
	_late = 0.75 if v > 0.5 else _late - dt # they go on for just a bit longer than you do
	if v > 0.5 or _late > 0.0:
		_tread += dt * (2.6 if v < 4.5 else 4.0)
		if _tread > 1.0:
			_tread -= 1.0
			Sound.play("step", -7.0 if v <= 0.5 else -11.0, 0.8)
	var z := g.you.position.z
	if z < 72.0: _say("s1", "That's funny. There's more footsteps than you've got feet.")
	if z < 64.0: _say("s2", "You stop. They stop. They're a bit late.")
	if z < 53.0: _say("s3", "It'll be an echo. It's an echo with a squeaky left shoe.")
	return z < 45.0


func _stop(_id: String) -> void:
	Sound.play("step", -4.0, 0.8)
	await g.talk(["You stop.", "Step.", "Step.", "They stop. They're right behind you."])


func _put_behind() -> void:
	if p.things.has("behind"): return
	var at := g.you.position if g.you and G.place == "hall" else Vector3(MID, 0, 45)
	_pair("behind", clampf(at.x, 3.2, 5.6), minf(at.z + 1.7, 84.0), "Whoever that is")
	for n: Node3D in _shoes: n.visible = false
	p.things["behind"].reach = 3.4


func _turned(_id: String) -> void:
	for n: Node3D in _shoes: n.visible = true
	g.you.turn(0.0)
	Sound.play("creak", -12.0, 1.6)
	await g.talk(["You turn around.", "It's the shoes.", "There's nobody in them. They're standing there with their toes turned in, the way you do when you've been caught.", ["You", "...Are you lost?"], "The left one goes up and down, once. The right one looks at the carpet.", ["You", "Whose are you?"], "They don't know the word for it. They've only got the walk."])
	p.remove("behind")
	for n: Node3D in _shoes: if is_instance_valid(n): n.queue_free()
	_sit()
	await g.talk(["They come the rest of the way with you. They sit down by the door, one on top of the other's toe."])


# ---------------------------------------------------------------- the seventh: the tune

func _hummed(id: String) -> void:
	Sound.play("aah", -8.0, 0.8 + int(id.right(1)) * 0.2)
	await g.talk({"hum0": ["You hum the first bit at the crack in the door. Hm hm hmmm.", "\"Hm,\" says somebody in there. They go back to sleep on it. They've got a lovely \"hm\"."],
		"hum1": ["This one knows it already. It's doing the low part.", "It's got the words wrong. There aren't any words. It's managed it all the same, and it's put a potato in."],
		"hum2": ["You've hardly started, and it's all of them. It's every door in the place, open an inch, and coming in on the second bar.", "You've never been good at this. You're SURROUNDED by it. You sound marvelous."]}[id])


# ---------------------------------------------------------------- the eighth: listening

const NOISES := ["That's your knee.", "That's the ice machine. It's thinking.", "That's Otis, two walls away, not looking at the hallway.", "That's the carpet. It's growing."]

func _listening(dt: float) -> bool:
	if g.you.speed > 0.3 and g.robot == null:
		if _still > 0.8: g.bark(["You can't hear a thing over your own feet.", "Shh. That was you.", "Stand still. No, stiller."][randi() % 3])
		_still = 0.0
		return false
	_still += dt
	if _still > (2.6 if g.robot == null else 0.1) and _heard < NOISES.size():
		_still = 0.0
		Sound.play(["creak", "clunk", "snip", "rustle"][_heard], -12.0, 0.8)
		g.bark(NOISES[_heard])
		_heard += 1
		g.ui.goal("Listen for footsteps", "Stand quite still. %s" % ["It's a long way off.", "It's farther than that.", "Farther.", "Nearly.", "There."][_heard])
	return _heard >= NOISES.size() and _still > (2.2 if g.robot == null else 0.1)


func _listened(_id: String) -> void:
	Sound.play("thud", -2.0, 0.35)
	g.stage.shake = 0.35
	await g.wait(1.8)
	Sound.play("thud", -8.0, 0.33)
	await g.wait(1.8)
	Sound.play("thud", -15.0, 0.3)
	await g.wait(1.2)
	await g.talk(["Tup.", "...", "Tup.", "...", "(tup.)", "You wait for the next one. You wait a good long while.", "That's odd. They were getting quieter.", "You decide not to mention it. Not down here."])
	G.done("quieter")


# ---------------------------------------------------------------- the ninth: a pillow

func _push(_id: String) -> void:
	var k := int(G.flags.get("h9", 0))
	Sound.play(["squeak", "groan", "creak", "pop"][mini(k, 3)], -4.0, 0.7)
	if is_instance_valid(_load):
		var to := 57.0 - 9.0 * k
		if g.robot == null:
			g.cam(_load)
			var t := _load.create_tween()
			t.tween_property(_load, "scale", Vector3(0.3, 0.44, 0.36), 0.25)
			t.tween_property(_load, "position:z", to, 1.1).set_trans(Tween.TRANS_BACK)
			t.parallel().tween_property(_load, "scale", Vector3.ONE * 0.36, 1.1)
			await t.finished
		else: _load.position.z = to
		p.things["pillow"].at = Vector3(MID, 0, to + 1.4)
		if g.robot == null: g.show_off(_load)
	G.flags["h9"] = k + 1
	await g.talk([["She's stuck. She's got a wall on each side of her, and she's trying to look as if she'd meant to stop here.", "You put your shoulder in, and you push. It's like moving a cloud up a sleeve."],
		["That's another four doors. There's a feather coming out of the keyhole of every one of them.", ["You", "Breathe in."], "She breathes in. All the wallpaper goes with her."],
		["She's got the idea now. She does a sort of shimmy.", "The shoes have come up to watch. They're not helping. They're giving it a lot of thought."]][mini(k, 2)])
	if k + 1 < 3:
		g.cam_back()
		return
	Sound.play("pop", -2.0, 0.6)
	g.cam_back()
	if g.robot == null and is_instance_valid(_load): _load.create_tween().tween_property(_load, "position:z", END + 3.0, 5.0).set_trans(Tween.TRANS_SINE)
	await g.talk(["And she's through, all at once, like a cork. She goes off down the carpet by herself, with her tag up."])
	g.cam_back()
	p.remove("pillow")
	await s.advance()


# ---------------------------------------------------------------- the tenth: everybody's asleep

func _walker(id: String) -> void:
	var w := id.trim_prefix("@")
	await g.talk({"Kit": [["Kit", "(asleep) We're closed. We're open. It's the same door."], "You take Kit by the elbows, and point Kit the other way."], "Gil": [["Gil", "(asleep) Twelve dollars."], ["You", "Go back to bed, Gil."], ["Gil", "(asleep) ...Eleven."]],
		"Mae": ["Mae's got a tray. There isn't a tray. She's carrying it very carefully.", ["Mae", "(asleep) Table four."], "You take the nothing off her, and you put it down, and you thank her. She pats your face with a hand that's got flour on it."]}[w])
	if p.folk.has(w):
		if g.robot == null: _off(p.folk[w], w)
		else: p.drop(w)
	if s.targets(s.now).filter(func(q: String) -> bool: return not G.did("h10_walkers:" + q)).size() > 1: return
	await g.talk(["That's the last of them. They shuffle off to their beds, in a line, with their arms out.", "And after them, at the back, there's a pair of shoes. Size nine. There's nobody in those, either.", "They go by you without a word. They look as if they've finally remembered where they left somebody."])
	G.done("shoes_home")


func _off(f: Person, w: String) -> void:
	p.things.erase("@" + w)
	await g.walk(f, Vector3(f.position.x + 1.2, 0, 84.0), 1.3)
	if is_instance_valid(p) and p.folk.get(w) == f: p.drop(w)


# ---------------------------------------------------------------- the eleventh: pins and needles

func _staggering(dt: float) -> bool:
	var was := fmod(_shove, 1.7)
	_shove += dt
	var now := fmod(_shove, 1.7)
	var side := 1.0 if int(_shove / 1.7) % 2 == 0 else -1.0
	if now < was:
		Sound.play("thump", -8.0, 0.8)
		g.stage.shake = 0.3
		var k := int(_shove / 1.7)
		if g.robot == null and k % 3 == 1: g.bark(["Ooh. Ow. Ooh.", "The carpet's gone fizzy.", "It's doing that thing where you shake it about.", "You find that you're saying \"ooh\" as well."][k / 3 % 4])
	g.push = Vector3(side * 3.4, 0, 1.2) if now < 0.34 and g.robot == null else Vector3.ZERO
	return g.you.position.z < END + 5.2


func _steady(_id: String) -> void:
	g.push = Vector3.ZERO
	await g.talk(["You've got hold of the wall. It's got hold of you.", "The pencil line's come all this way with you. It's gone down the wallpaper, and along the baseboard. It goes under the door.", "It never comes out again."])


# ---------------------------------------------------------------- the twelfth: pie

func _begged(_id: String) -> void:
	var i := await g.ask("You", "There's a door open, about an inch, down by the floor. \"Excuse us,\" says somebody. \"We can smell PIE.\"", ["Give them a bit of the crust.", "\"It's spoken for.\"", "\"How many of you are there?\""])
	G.flags["crust"] = i + 1
	await g.talk([["It's taken in through the crack, very politely, by a great many small hands.", "\"It's BARLEY,\" says somebody. There's a noise like a church emptying."], ["\"Oh,\" they say. \"Who for?\"", ["You", "Next door."], "\"Oh, THEM,\" they say. \"Oh, no, they should have it. They never ask for anything.\"", "Something's pushed out to you, under the door. It's a very small fork."],
		["There's some counting. It goes on for a while. There's an argument about somebody called Clive.", "\"Ten,\" they say. \"Or twelve. It depends which door.\"", "You leave them the crust. It ought to do ten. It'd do twelve if Clive's good."]][i])


# ---------------------------------------------------------------- the thirteenth: one of your own

## What you'd tell whoever's next. It's still there after it's all over.
const OWN := ["It's all right to sit down.", "Knock. Then wait. Then knock nicer.", "The cart likes to be talked to.", "Ask it how it slept."]

func _wrote(_id: String) -> void:
	await g.talk(["You've walked down here twelve times. Somebody else did it before you, and wrote things on the wall, so you wouldn't be on your own with it.", "There's a clean bit of wallpaper. There's a pencil in your apron. There's nobody looking."])
	var i := await g.ask("You", "What do you put, for whoever's next?", OWN)
	G.flags["rule"] = i + 1
	Sound.play("paper", -8.0)
	await g.talk(["\"12. %s\"" % OWN[i], "You look at it. You put a little face next to it, with its eyebrows up."])


# ---------------------------------------------------------------- the fourteenth: a window

func _window(_id: String) -> void:
	g.cam(p.things["window"].node, 6.0)
	await g.talk(["There's never been a window. There's one now. It's got curtains. Somebody's ironed them.", "It's night out there, and there's all that desert, and there's a hill sitting on the edge of it with its hat on its knees.", "You put your hand up. You feel a bit silly.", "A long way off, very slowly, so as not to knock anything over, somebody puts up theirs."])
	g.cam_back()


# ---------------------------------------------------------------- back in town

## They got there in the end. Nobody's said anything about it. It's there for anybody to see.
func in_town() -> void:
	var t := s.town.p
	if t == null or not is_instance_valid(t): return
	if G.flags.has("board") and not t.things.has("board") and s.past("board") and not s.rounds.sandbox.on(): s.later.hang_board()
	if G.day >= Days.DONE: return
	var there := s.past("hall10") and not s.past("bag_bed")
	var at := Vector3(39.5, 0, 14.9) if s.past("maureen2") else Vector3(37.8, 0, 15.5)
	if there and t.things.has("nines") and t.things["nines"].node.position.distance_to(at) > 0.3: t.remove("nines") # they've moved
	if there == t.things.has("nines"): return
	if not there:
		t.remove("nines")
		return
	var n := t.put("hw_shoe", at.x, at.z, 20 if at.x < 39.0 else 180, {"n": 0}, {"id": "nines", "name": "A pair of shoes", "free": true, "s": 0.85, "look": "Size nine. They weren't here yesterday. They're side by side by the chair, very neat, looking up at it." if at.x < 39.0 else "Size nine. Their toes are pointing at the door."})
	var b := Kit.prop("hw_shoe", {"n": 1})
	b.position = Vector3(0.28, 0, 0)
	n.add_child(b)
	t.things["nines"].reach = 1.0
