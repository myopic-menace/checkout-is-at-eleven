class_name Gameshow
extends Dream
## Room 8. Burt is on The Desert Game Show, playing for eleven seconds.

var _t := 0.0
const DOORS := ["red", "teal", "gold", "green", "blue"]
const AT := [30.0, 38.0, 48.0, 58.0, 66.0]


func _init() -> void:
	key = "gameshow"
	room = 8
	guest = "Burt"
	called = "The Desert Game Show"


func steps() -> Array:
	return [
		{"id": "burt", "goal": "Find Burt", "sub": "He's up on the stage. He's got a badge on.", "at": "@Burt", "do": _burt},
		{"id": "quiz", "goal": "Round one", "sub": "You're his plus one. The Host has questions.", "at": "@The Host", "do": _quiz},
		{"id": "wheel", "goal": "Round two", "sub": "Spin The Wheel. It's got feelings.", "at": "wheel", "verb": "Spin it", "do": _wheel},
		{"id": "doors", "goal": "Round three", "sub": "Four doors, in any order. Not the gold one.", "at": ["door_red", "door_teal", "door_green", "door_blue"], "verb": "Open it", "do": _door},
		{"id": "gold", "goal": "Open the gold door", "sub": "Burt won't. He says there's a catch.", "at": "door_gold", "verb": "Open it", "do": _gold},
		{"id": "deal", "goal": "Hear what The Host has to offer", "sub": "There's always an offer. It always comes at the worst moment.", "at": "@The Host", "do": _deal},
		{"id": "bed", "goal": "Make the bed", "sub": "It's come up through the floor, with lights on.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 62, "b8785a", 12, "6a6090", 0.42, {"bg": Color("12243e"), "sun": Color("ffa870"), "se": 0.85, "rot": Vector3(-24, 64, 0), "sat": 1.14}, "gameshow", 17.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 1}], ["bush", {}]]
	p.spots = {"in": Vector3(70, 0, 52)}
	for i in 3: p.mound(48, 25, 18.0 - i * 1.3, 0.3 + i * 0.3, Color(["8a5a44", "a86a4c", "e0a860"][i]), 13 if i < 2 else 1)
	add("d_cliffset", 48, 7.0, 0, {"w": 56.0}, {"solid": true}); p.block(Vector3(48, 0, 7.0), Vector3(56, 6, 5))
	var cs := ["b8322e", "1f7a78", "e8a828", "4a7a3a", "3a4a98"]
	for i in 5:
		add("d_bigdoor", AT[i], 10.0, 0, {"c": cs[i], "w": 5.6 if i == 2 else 3.8, "h": 9.4 if i == 2 else 6.0, "n": i + 1}, {"id": "door_" + DOORS[i], "name": "The %s door" % DOORS[i], "solid": true})
		p.things["door_" + DOORS[i]].reach = 3.6
		p.things["door_" + DOORS[i]].at = Vector3(AT[i], 0, 11.6)
	for i in 5: # what's behind them
		add("d_ajar", AT[i], 9.5, 0, {"c": ["ff9a80", "80f0ff", "fff0b0", "b0ff90", "8080e0"][i]}, {"id": "behind%d" % i, "name": "Behind it", "s": 2.6 if i != 2 else 3.8, "free": true}).visible = false
	for i in [0, 1, 3, 4]: add("d_onshow", AT[i], 9.95, 0, {"n": i}, {"id": "show%d" % i, "name": "", "free": true}).visible = false
	p.folk["Small Burt"] = Person.make("Small Burt", Cast.look("Burt")); p.add_child(p.folk["Small Burt"])
	var small: Person = p.folk["Small Burt"]
	small.position = Vector3(AT[0] - 0.5, p.floor_at(Vector3(AT[0], 0, 10.1)) + 0.45, 10.05); small.scale = Vector3.ONE * 0.8; small.tall = 0.8; small.turn(0.0, true); small.visible = false
	for i in 4: add("d_beam", [22, 34, 62, 74][i], [14, 5, 5, 14][i], 0, {"tilt": [-24.0, -10.0, 10.0, 24.0][i]}, {"solid": true})
	for i in 40: # the house. It's full. It's cactuses
		var side := -1.0 if i % 2 else 1.0
		var row := i / 2 % 4
		var seat := Vector2(48.0 + side * (21.5 + row * 3.2 + fmod(i * 0.7, 1.0)), 17.0 + (i / 8) * 4.6 + fmod(i * 1.9, 1.4))
		if seat.distance_to(Vector2(48.0 + side * 26.0, 14)) > 3.6: add("d_cactus", seat.x, seat.y, i * 40, {"n": i}, {"s": 0.8 + fmod(i * 0.37, 0.5), "solid": true})
	who("Burt", 40.6, 24.6, 30)
	add("d_podium", 40.4, 26.4, 0, {"t": "BURT"}, {"solid": true}); add("d_podium", 44.0, 26.4, 0, {"t": "FRIEND"}, {"solid": true})
	being("The Host", 51.6, 23.6, 20, 1.25)
	add("d_wheel", 59.6, 21.0, 0, {}, {"id": "wheel", "name": "The Wheel", "solid": true, "s": 1.2}); p.things["wheel"].reach = 4.0
	for i in 8: add("lamppost", [16, 80, 26, 72, 40, 58, 8, 88][i], [44, 44, 52, 40, 48, 50, 30, 28][i], 0, {}, {"solid": true})
	for i in 7: add("rock", fmod(i * 23.0, 86.0) + 4, 46.0 + fmod(i * 5.3, 12.0), i * 50, {}, {"solid": true, "s": 1.6})
	add("projector", 47.6, 37.6, 180, {}, {"id": "camera", "name": "The camera", "s": 1.5, "solid": true, "look": "There's nobody behind it. There's a cactus next to it, telling it what to do."})
	bed(48, 29.0, 0, "ffb030", true)
	sock(86.4, 49.6)
	lines = {"@Burt": [[["Burt", "Shh. I'm on television."]]], "@The Host": [[["The Host", "You've been WONDERFUL! Have you been wonderful? They'll tell us after the break!"]]], "wheel": ["It's got eleven slices. Nobody's ever won the thin one."],
		"door_gold": ["It hums. It smells like the back seat of a car."]}
	fixes = {"@The Host": {"duster": [["The Host", "HA HA! That's my GRILLE, madam, sir, both!"]], "vacuum": [["The Host", "Test. Test. Is this... oh, that's horrible, it's all sibilance."]]}, "@Burt": {"iron": [["Burt", "This shirt's meant to look like this. I paid for the creases."]]}}


func after(id: String) -> void:
	if id == "gameshow_gold": _open(2)
	if id == "gameshow_deal": node("bed").visible = true
	if id.begins_with("gameshow_doors:door_"): _open(DOORS.find(id.get_slice("door_", 1)))


func _open(i: int) -> void:
	node("behind%d" % i).visible = true
	_reveal(i)
	node("door_" + DOORS[i]).position.y = -8.6 if i != 2 else -12.6


func _reveal(i: int) -> void:
	if i == 2: return
	node("show%d" % i).visible = true
	if i == 0: p.folk["Small Burt"].set_meta("always", true)


func tick(dt: float) -> void:
	_t += dt
	p.folk["Small Burt"].visible = node("show0").visible
	node("show1").position.y = sin(_t * 1.3) * 0.12 # it's the sea
	node("show4").scale = Vector3.ONE * (1.0 + sin(_t * 0.9) * 0.02) # it's breathing
	_prize(dt)


## What The Wheel gave you, for as long as you're on. It comes round with you.
var _won: Array = []
var _is := -1
var _steps := 0.0
var _last := Vector3.ZERO
const WON := {1: ["d_worn", 1, "wear"], 2: ["d_umbrella", 1, "over"], 4: ["armchair", 1, "hop"], 5: ["d_beeling", 7, "round"], 7: ["sandwich", 1, "round"], 10: ["d_bellsmall", 11, "hop"]}


func _prize(dt: float) -> void:
	var i := int(G.flags.get("gameshow_prize", -1)) if G.step_id in ["gameshow_doors", "gameshow_gold", "gameshow_deal", "gameshow_bed", "gameshow_wheel"] else -1
	if i != _is:
		_is = i
		for n: Node3D in _won: if is_instance_valid(n): n.queue_free()
		_won = []
		if i in [3, 9]: g.you.scale = Vector3.ONE * g.you.tall * (1.5 if i == 3 else 0.6)
		if WON.has(i): for k in WON[i][1]:
			var n := Kit.prop(WON[i][0], {})
			p.add_child(n)
			n.position = you() + Vector3(-1.0 - k * 0.5, 0, 1)
			if WON[i][0] == "d_bellsmall": n.scale = Vector3.ONE * 2.2
			_won.append(n)
	if i < 0: return
	var moved := (you() - _last) * Vector3(1, 0, 1)
	_last = you()
	if g.busy == 0 and moved.length() < 2.0: _steps += moved.length()
	if _steps > 9.0 and i in [0, 6]:
		_steps = 0.0
		if i == 6: _clap()
		else: g.bark(pick("cough", ["Somebody in row three coughs.", "A cough, from the back. It's passed along.", "You nearly cough. A cactus does it for you."]))
	for k in _won.size():
		var n: Node3D = _won[k]
		match WON[i][2]:
			"wear":
				n.position = you()
				n.rotation.y = g.you.rotation.y
			"over":
				n.position = you() + Vector3(0.1, 0.5 + sin(_t * 2.0) * 0.06, 0.1)
				n.scale = Vector3.ONE * 0.8
			"round":
				var a := _t * 1.7 + k * TAU / _won.size()
				n.position = you() + Vector3(cos(a) * 1.1, 1.3 + sin(_t * 3.0 + k * 1.7) * 0.35, sin(a) * 1.1)
				n.rotation.y = -a - PI / 2
			"hop": # one behind another, as best they can
				var to: Vector3 = you() if k == 0 else _won[k - 1].position
				var d := (to - n.position) * Vector3(1, 0, 1)
				var gap := 1.7 if k == 0 else 0.7
				if d.length() > 30.0: n.position = you()
				if d.length() > gap:
					n.position += d.normalized() * minf(d.length() - gap, dt * clampf(d.length() * 3.0, 1.0, 11.0))
					n.position.y = p.floor_at(n.position) + absf(sin(_t * 9.0 + k)) * 0.28
					n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 8.0))
				else: n.position.y = p.floor_at(n.position)


func _clap() -> void: Sound.play("cheer", -4.0, randf_range(0.9, 1.1))


func _burt(_id: String) -> void:
	g.cam(Vector3(48, 3, 16), 34.0)
	await g.talk(["Room 8 had one complaint in it. Now it's got a studio audience.", "There are five doors, as tall as trees, cut into the side of a mesa. The front six rows are cactuses. They've got programs."])
	g.cam_back()
	await g.talk([["Burt", "You're my plus one. I put down \"wife\", and they said I didn't have one, so I put down \"housekeeping\"."], ["You", "What are we playing for?"], ["Burt", "My ELEVEN SECONDS."], ["Burt", "First night here. Best dream I ever had, it was right there, and it stopped after eleven seconds. I timed it. I wrote to the management."],
		["Burt", "They gave me my money back. It didn't help. So now I'm going to win it."], ["Burt", "And don't let me take the money. I always take the money."]])


const ASKED := [["What time is checkout?", "Eleven.", ["Eleven-ish.", "Whenever.", "When it stops raining.", "Six, but gently."]], ["What do you say when you knock?", "\"Housekeeping!\"", ["\"Horsekeeping!\"", "Nothing. You hum.", "\"I've got a warrant!\""]],
	["What's left on the pillow?", "A mint.", ["A small ham.", "A hint.", "Somebody's uncle."]], ["What hangs on the door handle?", "The little sign.", ["A coat. It's yours.", "The little sigh.", "The other door handle."]],
	["Finish it off: Do Not...", "Disturb.", ["Iron.", "Disrobe.", "Feed.", "Lend him money."]], ["What's got four corners and a fitted sheet?", "A bed.", ["Kansas.", "A bread.", "My last marriage."]],
	["Where's the ice machine?", "Down the hall.", ["In your heart.", "Down the wall.", "Ohio."]], ["What do you put out for the birds?", "Seed.", ["Speed.", "The cat.", "A strongly worded card."]],
	["What's a vacuum for?", "The carpet.", ["Company.", "The car. Then the pet.", "Sundays."]]]


func _quiz(_id: String) -> void:
	_clap()
	await g.talk([["The Host", "WELCOME BACK to the only show that's on when you're not! I'm The Host! He's Burt! And they are SOMEBODY WITH A CART!"], ["The Host", "Three questions! There are no wrong answers! There are some VERY DISAPPOINTING ones!"]])
	await g.talk([["The Host", "But FIRST! Fingers on BUZZERS! I read them out, and I'm ALSO playing!"], ["Burt", "He's always also playing."]])
	var how: float = await g.play(Buzz.new({"rival": "The Host", "asked": ASKED, "quips": ["I knew it! I wrote it on my hand!", "That's me! I'm so fast!", "MINE! Is anybody writing this down?", "I got one right! Somebody ring my mother!", "Too slow! It's all in the thumb!"],
		"cheers": ["CORRECT! They've done this before!", "YES! Listen to those prickles!", "RIGHT! I'd have said NINE!", "CORRECT! Who is this person?", "YES! I'm FURIOUS! I'm DELIGHTED!"], "jump": "TEN! ...That's my question. I've buzzed at my own question."}))
	_clap()
	await g.talk([["Burt", "You're good at this. I've never got past the first one. I always ask to see the rules."]] if how > 0.5 else [["The Host", "I WON! I've never WON! Is that ALLOWED?"], ["Burt", "No."]])
	var i := await g.ask("The Host", "Question one! What's the capital of Tuesday?", ["Wednesday Eve.", "It doesn't have one. It rents.", "Burt?"])
	_clap()
	await g.talk([["The Host", ["CORRECT! Population: tired!", "CORRECT! And the landlord's a Monday!", "It's Burt! The capital of Tuesday is Burt! Nobody's ever got that!"][i]]])
	i = await g.ask("The Host", "Question two! How many towels is too many towels?", ["There's no such thing.", "Nine.", "Is this about my cart?"])
	_clap()
	await g.talk([["The Host", ["The towels say that's right! They're in the building!", "NINE! Somebody's worked in hotels, folks!", "It's entirely about your cart! CORRECT!"][i]]])
	i = await g.ask("The Host", "And for the round! Burt! Why did you want your eleven seconds back?", ["Let him answer.", "(Nudge Burt.)", "Take your time."])
	Sound.play("buzzer", -4.0)
	await g.talk([["Burt", "Because I paid for them."], ["The Host", "Ooh. The judges are looking at their shoes. They're cactuses, so that's a commitment."], ["The Host", "We'll come BACK to that one! On to THE WHEEL!"]])


const PRIZES := ["A small cough", "Bankrupt", "Somebody else's umbrella", "One size up", "The good chair", "Bees (gentle)", "A round of applause", "Lunch, but yesterday's", "Another try", "One size down", "Eleven of something"]


func _wheel(_id: String) -> void:
	var i := int(await g.play(Small.Wheel.new({"head": "The Wheel", "prizes": PRIZES})))
	_clap()
	var said: Array = [[["The Host", "A SMALL COUGH!"], "Somewhere in row three, a cactus coughs. It takes a bow."], [["The Host", "BANKRUPT!"], ["Burt", "I'm not even surprised. I've brought my own barrel."]], [["The Host", "SOMEBODY ELSE'S UMBRELLA!"], "It's got a name in it. It's yours. You lost it in 2009."],
		[["The Host", "ONE SIZE UP!"], "The stage gets smaller. No. No, it doesn't."], [["The Host", "THE GOOD CHAIR!"], ["Burt", "Where is it?"], ["The Host", "Oh, it's at HOME, Burt! It's always been at home!"]], [["The Host", "BEES!"], "They're very gentle. One of them asks if you've eaten."],
		[["The Host", "A ROUND OF APPLAUSE!"], "It lasts a bit too long. Everybody's crying. Nobody knows why."], [["The Host", "LUNCH! BUT YESTERDAY'S!"], ["Burt", "That's just lunch."]], [["The Host", "ANOTHER TRY! Which will be the SAME! So we'll SKIP it!"]], [["The Host", "ONE SIZE DOWN!"], "The podium's gotten taller. Everything's gotten taller. Oh."], [["The Host", "ELEVEN OF SOMETHING!"], "It doesn't say what. You can hear them, though. They're ticking."]][i]
	G.flags["gameshow_prize"] = i
	_is = -1
	await g.talk(said)
	await g.talk([["The Host", "And NOW! It's time for DOORS!"]])


func _door(id: String) -> void:
	var i := DOORS.find(id.trim_prefix("door_"))
	Sound.play("creak")
	g.cam(Vector3(AT[i], 2, 13), 13.0)
	slide(node(id), Vector3(AT[i], -8.6, 10.0), 0.9)
	await g.wait(0.8)
	node("behind%d" % i).visible = true
	_reveal(i)
	match i:
		0: await g.talk(["Behind the red door there's a desk. Behind the desk there's Burt, but a bit smaller, and crosser.", ["Small Burt", "Complaints. Take a number."], ["Burt", "...Is that what I look like?"], ["Small Burt", "THAT'S A COMPLAINT. TAKE A NUMBER."]])
		1:
			Sound.play("splash")
			await g.talk(["Behind the teal door there's the sea, standing up.", "A fish looks out. It looks at the audience. It goes and gets the other fish."])
		3: await g.talk(["Behind the green door there's a slightly smaller green door.", "Behind that there's a slightly smaller one.", "This goes on for some time.", "Behind the last one, which you open with a pin, there's an ant in a bathrobe. \"Do you mind?\""])
		4:
			Sound.play("sleep")
			await g.talk(["Behind the blue door it's dark, and it's warm.", "There's a sort of curved wall. It's got a fringe on it, each hair as thick as a broom handle.", "It's an eye. It's shut.", ["The Host", "(whispering) That one's not ours. That one's just always been there. Close it. Close it GENTLY."]])
	if i != 3 and i != 4: _clap()
	if G.did("gameshow_doors") == false and ["door_red", "door_teal", "door_green", "door_blue"].filter(func(q: String) -> bool: return G.did("gameshow_doors:" + q)).size() == 3:
		await g.talk([["The Host", "Which leaves DOOR NUMBER THREE! Burt! You've been on this show NINE TIMES! And you've NEVER picked the gold one!"], ["Burt", "There's a catch. There's always a catch. It's the shiny one. I'm not stupid."], ["You", "I'll do it."]])
	g.cam_back()


func _gold(_id: String) -> void:
	Sound.music("")
	Sound.play("creak", -4.0, 0.7)
	g.cam(Vector3(48, 3, 13), 16.0)
	slide(node("door_gold"), Vector3(48, -12.6, 10.0), 2.0)
	g.walk(g.you, Vector3(51.4, 0, 17.6), 3.0)
	await g.wait(1.4)
	node("behind2").visible = true
	await g.talk(["It isn't a car. It isn't a boat, or money.", "It's the back seat of an old brown station wagon, at night. The heater's on. It's raining outside, and somebody's humming.", ["Burt", "...That's it. That's it. That's the whole..."], "The car stops. The door opens. Somebody says, \"Is he out?\" and somebody else says, \"He's OUT.\""])
	await _home()
	g.cam(p.folk["Burt"].position + Vector3(1.0, 0.6, 1.0), 13.0)
	await g.talk(["And a very small Burt, who isn't asleep at all, gets picked up, and carried in out of the rain.", ["Burt", "I was pretending."], ["Burt", "I was seven. I could've walked. I was pretending, so he'd carry me."], ["You", "How long was it?"], ["Burt", "From the car to the front door? It's about eleven seconds."]])
	Sound.music("gameshow")
	g.cam_back()


## From the car to the front door, in the rain. It takes as long as he says it did.
func _home() -> void:
	if g.robot: return
	g.ui.quiet()
	g.ui.goal_box.modulate.a = 0.0
	var se: float = p.light.get("se", 0.85)
	p.glow = 0.16
	p.light["se"] = 0.12
	g.stage.relight()
	var all: Array[Node3D] = []
	var car := add("car", 48.0, 11.5, 0, {"c": "b0845a"}, {"s": 1.15, "free": true})
	car.tree_exiting.connect(func() -> void: if is_instance_valid(g.ui): g.ui.goal_box.modulate.a = 1.0) # however this ends
	var lit := OmniLight3D.new() # the one in the roof, that comes on with the door
	lit.position = Vector3(-1.9, 1.5, -0.2)
	lit.light_color = Color("ffd890")
	lit.light_energy = 0.0
	lit.omni_range = 5.0
	car.add_child(lit)
	var step := add("d_ajar", 40.2, 18.6, 45, {"c": "ffc070"}, {"s": 1.35, "free": true})
	all.append_array([car, step])
	var wet := StandardMaterial3D.new()
	wet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wet.albedo_color = Color("8ab0d8")
	var drop := BoxMesh.new()
	drop.size = Vector3(0.035, 0.6, 0.035)
	drop.material = wet
	for i in 110:
		var n := MeshInstance3D.new()
		n.mesh = drop
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.add_child(n)
		var at_ := Vector3(35.0 + fmod(i * 7.31, 17.0), 0, 12.0 + fmod(i * 4.77, 13.0))
		n.position = at_ + Vector3(0, 9.0, 0)
		var r := n.create_tween().set_loops()
		r.tween_property(n, "position:y", 0.9, 0.55 + (i % 5) * 0.04).from(9.0 + fmod(i * 1.7, 5.0))
		all.append(n)
	g.cam(Vector3(44.2, 0.4, 17.6), 13.0)
	slide(car, Vector3(48.0, car.position.y, 16.6), 1.3)
	await g.wait(1.4)
	Sound.play("clunk", -6.0, 0.7)
	lit.light_energy = 5.0
	var dad := Person.make("Somebody", {"skin": "ecbca0", "hair": "6a5a48", "hair_style": "short", "top": "8a6a4a", "legs": "4a5068", "shoes": "2a2020"})
	var kid := Person.make("Somebody", {"skin": "ecbca0", "hair": "8a7a68", "hair_style": "spike", "top": "8ac0e8", "legs": "8ac0e8", "shoes": "f0f0f0", "tall": 0.62})
	p.add_child(dad)
	dad.set_meta("always", true)
	dad.position = Vector3(46.2, p.floor_at(Vector3(46.2, 0, 16.4)), 16.4)
	dad.turn(PI * 1.5, true)
	dad.add_child(kid)
	kid.scale = Vector3.ONE * 0.62
	kid.position = Vector3(0.08, 0.98, 0.3)
	kid.rotation = Vector3(0.25, PI, 0.12)
	kid.pose = "asleep"
	var on := OmniLight3D.new()
	on.position = Vector3(0, 2.6, 1.0)
	on.light_color = Color("ffd8a8")
	on.light_energy = 1.6
	on.omni_range = 4.0
	dad.add_child(on)
	all.append(dad)
	g.cam(Vector3(43.4, 0.6, 17.4), 6.0)
	await g.wait(0.8)
	var go := dad.create_tween()
	var from := dad.position
	var to := Vector3(40.9, 0, 19.3)
	dad.face_to(to)
	dad.pose = "hold"
	go.tween_method(func(k: float) -> void:
		var q := from.lerp(to, k)
		dad.position = Vector3(q.x, p.floor_at(q), q.z)
		dad.speed = 0.75, 0.0, 1.0, 11.0)
	await go.finished
	dad.speed = 0.0
	dad.visible = false
	Sound.play("clunk", -8.0, 0.9)
	grow(step, 0.0, 0.5)
	await g.wait(0.9)
	for n in all: n.queue_free()
	p.glow = 0.42
	p.light["se"] = se
	g.stage.relight()


func _deal(_id: String) -> void:
	await g.talk([["The Host", "What a MOMENT! Now, Burt! You can KEEP what's behind the gold door! OR! You can have a FULL REFUND!"], ["The Host", "Plus postage!"], ["Burt", "Plus postage?"], "The cactuses lean in. You can hear them prickle."])
	var i := await g.ask("You", "(Burt's looking at the money. He always takes the money.)", ["\"What's it worth, Burt?\"", "Stand on his foot.", "Say nothing. Hum the tune."])
	await g.talk([["Burt", ["It's worth... it's not worth anything. You couldn't give it away. It's just mine.", "OW. All right. ALL RIGHT.", "...He used to hum that. He was terrible at it."][i]], ["Burt", "Keep the money."], ["The Host", "I'm sorry, could you say that into my FACE?"], ["Burt", "KEEP THE MONEY!"]])
	_clap()
	Sound.play("win")
	p.glow = 0.8
	if g.place == p: g.stage.relight()
	if g.robot == null:
		g.cam(Vector3(48, 3, 18), 36.0)
		for k in 60:
			var n := add("d_star", 34.0 + fmod(k * 17.3, 30.0), 12.0 + fmod(k * 7.7, 18.0), k * 47.0, {"c": ["ffe08a", "8af0ff", "ffa0e0", "a0ffb0"][k % 4]}, {"s": 1.3, "y": 11.0 + fmod(k * 3.1, 8.0)})
			var t := n.create_tween().set_parallel()
			t.tween_property(n, "position:y", 0.2, 5.0 + fmod(k * 1.3, 3.0))
			t.tween_property(n, "rotation:y", n.rotation.y + 14.0, 7.0)
			t.chain().tween_property(n, "scale", Vector3.ONE * 0.01, 1.0)
			t.chain().tween_callback(n.queue_free)
	await g.talk(["Every light in the desert comes on. There's confetti. It's been washed, and it's folded.", ["The Host", "ELEVEN SECONDS! They're all HIS! Good NIGHT, everybody! Drive HOME! CARRY somebody IN!"]])
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
