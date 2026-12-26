class_name Pears
extends Dream
## Room 8. Gil's got an orchard, and there's a price on everything in it.

var _t := 0.0
const TAGS := [Vector2(70, 52), Vector2(55, 44), Vector2(36, 50), Vector2(26, 32), Vector2(60, 26)]
const TREES := [[80, 40, 9], [62, 60, 8], [52, 55, 9], [28, 58, 8], [12, 48, 9], [40, 34, 10], [78, 29, 8], [12, 28, 9], [84, 20, 9], [54, 14, 8]]
const GUESTS := ["@Bev", "@Pim", "@Lou", "@Mavis"]


func _init() -> void:
	key = "pears"
	room = 8
	guest = "Gil"
	called = "The Pear Orchard"


func steps() -> Array:
	return [
		{"id": "gil", "goal": "Find Gil", "sub": "You can hear him from here. He's having a sale.", "at": "@Gil", "do": _gil},
		{"id": "tags", "goal": "Get the price tags off", "sub": "They tickle. Something with feathers.", "at": ["tag0", "tag1", "tag2", "tag3", "tag4"], "tool": "duster", "do": _tag, "no": {"vacuum": "It takes the number off. Now it's priceless, and that's dearer.", "spray": "Now it's a wet $9.", "iron": "Nice and flat. Still nine dollars."}},
		{"id": "wind", "goal": "Catch what's coming down", "sub": "Without the tags on, they've all let go at once.", "at": "basket", "verb": "Pick it up", "do": _wind},
		{"id": "boing", "goal": "Get up to the big one", "sub": "She's at the end of the long branch. Pears are bouncier than they look.", "at": "bouncer", "verb": "Bounce", "do": _up},
		{"id": "grand", "goal": "Talk to The World's Largest Pear", "sub": "She's been up here the longest. She'll have a view.", "at": "@The Largest Pear", "do": _grand},
		{"id": "share", "goal": "Take them each a slice", "sub": "Quick, now. She's only perfect for ten minutes.", "at": GUESTS, "verb": "Have some", "start": _guests, "do": _slice},
		{"id": "free", "goal": "Take Gil his", "sub": "He's standing behind his stall. There's one tag left.", "at": "@Gil", "do": _free},
		{"id": "bed", "goal": "Make the bed", "sub": "It's under the tree. There's no charge.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(94, 68, "4e8440", 6, "7a88b0", 0.44, {"bg": Color("12304a"), "sun": Color("ffa860"), "se": 1.05, "rot": Vector3(-26, 64, 0), "sat": 1.14}, "pears", 17.0)
	p.trees = [["d_peartree", {"h": 7.0}], ["tree", {"n": 0}], ["bush", {}]]
	p.spots = {"in": Vector3(84, 0, 58)}
	for i in 34: # a path, going round
		var k := i / 33.0
		p.mound(lerpf(86, 20, k), 54.0 - sin(k * 5.0) * 12.0 - k * 12.0, 2.3, 0.0, Color("b08a5c"), 12)
	for i in TREES.size(): add("d_peartree", TREES[i][0], TREES[i][1], i * 50, {"h": float(TREES[i][2]), "n": i}, {"solid": true})
	for i in 22: # and what's on them
		var q: Array = TREES[i % TREES.size()]
		var a := i * 2.1
		add("d_pear", q[0] + cos(a) * 3.6, q[1] + sin(a) * 3.0, i * 40, {}, {"s": 0.7 + (i % 3) * 0.25}).position.y = float(q[2]) * 0.52 + (i % 3) * 0.5
	for i in 10: add("d_pear", 10.0 + fmod(i * 23.3, 76.0), 16.0 + fmod(i * 14.9, 46.0), i * 60, {}, {"s": 0.5 + (i % 3) * 0.2, "solid": true})
	# the old tree, at the back, with a branch you could drive along
	p.raise(22, 9, 34, 3, 5.6, Color("6a4a34"), 1); p.raise(14, 6, 9, 9, 5.6, Color("6a4a34"), 1)
	add("d_peartree", 9.0, 8.0, 20, {"h": 15.0, "n": 3}, {"solid": true, "s": 1.6})
	for i in 7: add("d_leafclump", 18.0 + i * 5.6, 8.0 + (i % 2) * 5.0, i * 50, {"n": i}, {}).position.y = 5.2
	being("The Largest Pear", 17.5, 9.0, 40, 1.0); p.things["@The Largest Pear"].reach = 5.0; p.block(Vector3(17.5, 0, 8.6), Vector3(4.4, 9, 4))
	node("@The Largest Pear").position.y = 5.6
	add("d_pear", 58.0, 16.6, 0, {"lit": 1}, {"id": "bouncer", "name": "A springy one", "s": 1.4, "free": true}); p.things["bouncer"].reach = 2.6
	add("d_pear", 50.0, 8.4, 0, {"lit": 1}, {"id": "down", "name": "The way down", "s": 0.8, "free": true, "look": "It says THIS WAY DOWN. It's a pear. It's never been wrong about that."}); node("down").position.y = 5.6; p.things["down"].at = Vector3(50, 5.6, 9.6)
	who("Gil", 76.0, 48.0, 40)
	add("desk", 75.0, 50.0, 40, {}, {"id": "stall", "name": "Gil's stall", "solid": true, "look": "EVERYTHING MUST GO. (It's crossed out \"GO\". It's put \"COST SOMETHING\".)"})
	add("crate", 72.6, 47.0, 10, {}, {"id": "basket", "name": "The big basket", "solid": true, "s": 1.3})
	for i in 5: add("d_pricetag", TAGS[i].x, TAGS[i].y, 40, {"words": ["$9", "$14", "50c", "$3", "$99"][i]}, {"id": "tag%d" % i, "name": ["On the breeze", "On a robin", "On the shade", "On some moss", "On the sunset"][i], "fix": true, "free": true, "s": 1.5, "look": ["$9. THE BREEZE. (Per gust.)", "$14. ROBIN. (Batteries included.) The robin looks embarrassed.", "50c. SHADE. (Discount after dark.)", "$3. MOSS. (Hand reared.)", "$99. THE SUNSET. (Ask about our layaway.)"][i]}); p.things["tag%d" % i].reach = 2.6
	add("d_scales", 56.0, 35.6, 0, {}, {"id": "scales", "name": "The weighing machine", "solid": true, "look": "You get on. \"ELEVEN,\" it says. You ask it to be kinder. \"TEN,\" it says, \"AND A HAT.\""})
	for i in 7: add("lamppost", [88, 72, 58, 44, 30, 18, 90][i], [50, 58, 48, 42, 42, 38, 30][i], 0, {}, {"solid": true})
	bed(69.0, 41.0, 0, "a8b840", true)
	sock(90.0, 12.0)
	lines = {"@Gil": [[["Gil", "You break it, you've bought it. You look at it, you've rented it."]]], "@The Largest Pear": [[["The Largest Pear", "Mind the bark. It's older than both of us."]]]}
	fixes = {"@Gil": {"duster": [["Gil", "HA! Hey! That's four dollars!"]], "vacuum": [["Gil", "My hair! That's stock!"]]}, "@The Largest Pear": {"spray": [["The Largest Pear", "Oh, that's dewy. Thank you."]], "iron": [["The Largest Pear", "I'm meant to be this shape."]]}}


func nooks() -> Array: return [[78, 54, 7], [54, 46, 8], [32, 46, 8], [52, 28, 7]]


func via(to: Vector3) -> Vector3:
	var up := p.floor_at(you()) > 3.0
	var there := to.z < 15.0 and to.x < 56.0
	return at("down") if up and not there else at("bouncer") if there and not up else to


func after(id: String) -> void:
	match id:
		"pears_wind":
			for i in 4: add("crate", 79.0 + i * 1.6, 45.6 - (i % 2) * 1.2, i * 20, {}, {"solid": true})
		"pears_share":
			_guests() # they're still eating, after a rest
			node("bed").visible = true
	if id.begins_with("pears_tags:"): gone(id.get_slice(":", 1))
	if id == "pears_tags:tag4": # the color it's been keeping back
		p.light = p.light.merged({"bg": Color("4a2450"), "sun": Color("ff7a6a"), "se": 1.25, "sat": 1.24}, true)
		p.tint = Color("9a80b8")
		if g.place == p: g.stage.relight()


func tick(dt: float) -> void:
	_t += dt
	var n := node("@The Largest Pear")
	n.rotation.z = sin(_t * 0.8) * 0.03
	n.scale = Vector3(1.0 + sin(_t * 1.3) * 0.012, 1.0 - sin(_t * 1.3) * 0.012, 1.0)
	for i in 5: if node("tag%d" % i): node("tag%d" % i).rotation.z = sin(_t * 2.0 + i) * 0.12
	if g.busy > 0: return
	if p.floor_at(you()) > 3.0 and (at("down") * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 1.6: g.leap(Vector3(57.4, 0, 20.4), 2.0, 0.9)
	elif s.past("pears_boing") and (at("bouncer") * Vector3(1, 0, 1)).distance_to(you() * Vector3(1, 0, 1)) < 1.5: _bounce()


func _bounce() -> void:
	node("bouncer").scale = Vector3(1.7, 0.7, 1.7)
	grow(node("bouncer"), 1.4, 0.6)
	await g.leap(Vector3(44.0, 0, 10.4), 7.0, 1.2)


func _gil(_id: String) -> void:
	g.cam(Vector3(40, 4, 30), 50.0)
	await g.talk(["Room 8's got a turnstile on it. It wants a quarter. You go around the side.", "There's a pear. You could live in it. Somebody's already put a price on it. There's an orchard of them, going off into the sunset, and a smell like the first day of vacation."])
	g.cam_back()
	await g.talk([["Gil", "ROLL UP! Roll up! Finest orchard in three states! Fifty cents to look, a dollar to say \"ooh\"!"], ["You", "Ooh."], ["Gil", "That's a dollar."], ["You", "What do they taste like?"], ["Gil", "Taste like? They taste... it's on the sign."], "It isn't on the sign. It says PEARS.", ["You", "Gil, there's nobody here."], ["Gil", "They'll come. I've got it all marked up, look. The breeze. The moss. I've done the sunset. That took a ladder."],
		"There's a robin, on a branch. It's got a tag on it. It gives you a look.", ["Gil", "Only she won't sell. The big one. World's Largest. I've offered her fifty percent, and she laughed."], ["You", "Maybe it's the tags."], ["Gil", "What's wrong with the tags?"], "He turns around to look. There's one on his back, too. You can't read it from here."])


func _tag(id: String) -> void:
	Sound.play("flutter", -4.0, 1.2)
	g.bark({"tag0": "Off it comes. The breeze goes out for a bit, to stretch.", "tag1": "The robin sings the whole of something, for nothing. It's been saving it.", "tag2": "The shade lies down.", "tag3": "The moss doesn't say anything. It's softer, though.", "tag4": "You reach right up. The sunset goes a color it's been keeping back."}[id])
	await g.wait(0.6)


func _wind(_id: String) -> void:
	await g.talk(["The orchard breathes out. Every pear in it has been holding on, in case it got charged for.", "There's a creak. Then there's a lot of creaks.", ["Gil", "Oh no. Oh no, they're letting go. Catch them! Don't let them bruise!"]])
	var k := await g.play(Small2.Basket.new({"head": "Mind your head", "n": 11}))
	await g.talk([["Gil", "Not a mark on them! I've had them come off the tree worse!" if k > 0.6 else "Bit bruised. That's all right. Bruised is the sweet bit."], ["You", "Is that a sweet one?"], ["Gil", "I expect so! They're very popular!"], ["Gil", "Where are you going? What's up there? Don't make her an offer! You'll go too high!"]])
	after("pears_wind")


func _up(_id: String) -> void:
	await _bounce()


func _grand(_id: String) -> void:
	g.cam(node("@The Largest Pear"), 24.0)
	await g.talk([["The Largest Pear", "Hello, dear. You're not here to buy me, are you?"], ["You", "I'm housekeeping."], ["The Largest Pear", "Oh, good. Sit down. Everybody who comes up here's got a tape measure."],
		["The Largest Pear", "He's a nice man. He came up every day. He'd say, \"What do you want for it?\" And I'd say, \"I want somebody to eat me.\" And he'd say, \"Ha ha, but seriously.\""], ["The Largest Pear", "You know about pears, do you?"], ["You", "They're hard for a week."], ["The Largest Pear", "Hard. Hard. Hard. Then one afternoon, for about ten minutes, there's nothing better in the world. And then it's soup."],
		["The Largest Pear", "You can't save it. You can't put it by. All you can do is be standing there, with some people you like, and a knife."], ["The Largest Pear", "He was going to put me under glass."]])
	var gold := OmniLight3D.new() # from the bottom up
	gold.light_color = Color("ffc040")
	gold.omni_range = 16.0
	gold.light_energy = 0.0
	node("@The Largest Pear").add_child(gold)
	gold.position = Vector3(2.0, 0.4, 3.4)
	var t := gold.create_tween().set_parallel()
	t.tween_property(gold, "light_energy", 7.0, 3.0)
	t.tween_property(gold, "position:y", 5.0, 3.0)
	Sound.play("whir", -10.0, 1.4)
	await g.talk(["She goes gold. She does it from the bottom up, like a thermometer.", ["The Largest Pear", "Oh! Oh, that's it. That's now. What time is it?"], ["You", "Ten to eleven."], ["The Largest Pear", "Go on, then! Get some plates!"]])
	Sound.play("chime")
	g.cam_back()


func _guests() -> void:
	for i in 4:
		if not p.folk.has(GUESTS[i].substr(1)): who(GUESTS[i].substr(1), [62.0, 50.0, 34.0, 64.0][i], [48.0, 38.0, 46.0, 40.6][i], [40, 60, 30, 20][i])


func _slice(id: String) -> void:
	Sound.play("munch")
	await g.talk({"@Bev": [["Bev", "I was only passing. What do I owe you?"], ["You", "Nothing."], ["Bev", "..."], "She has a bite. She holds on to the tree.", ["Bev", "Hon. I've been putting sugar on these."]],
		"@Pim": [["Pim", "Is it a story?"], ["You", "It's a pear."], ["Pim", "(it's a while before Pim can talk) ...It's a front page."]], "@Lou": [["Lou", "Not meant to eat on the trail."], ["You", "It's ten minutes. Then it's soup."], ["Lou", "...I'm off the trail."], "She sits down where she is. She's got juice on her badge."],
		"@Mavis": [["Mavis", "Is it a soft one, dear? I don't have my teeth in."], ["Mavis", "Oh. Oh, it doesn't need teeth. It's like eating a tune."], "She's brought the goat. The goat's had the plate."]}[id])


func _free(_id: String) -> void:
	await g.talk([["Gil", "They're all just... eating it."], ["You", "I brought you some."]])
	var i := await g.ask("Gil", "How much?", ["\"It's on the house.\"", "\"What have you got?\"", "\"Gil.\""])
	G.flags["said_pears"] = i
	await g.talk([[["Gil", "Whose house?"], "You both look up at what's left of the pear."], ["He goes through his pockets. There's a button, a peppermint, and a ticket to his own orchard.", "You take the peppermint. He looks relieved."], [["Gil", "I don't... I don't have any change."]]][i])
	await g.talk(["He takes it. He holds the plate as if it might go off.",
		["Gil", "I've never had one."], ["You", "You've never had a slice?"], ["Gil", "I've never had a pear. Thirty-six summers. I always said, I'll have the one that doesn't sell."], ["Gil", "They all sold! I'm very good at it!"], "He eats a bit of pear.", "Nothing happens to his face for a while. Then all of it does.",
		["Gil", "...I've been telling people that's worth a dollar."], ["You", "What's it worth?"], ["Gil", "I don't know! I'd have to stop eating it!"], "There's one tag left. It's the one on his back. You don't know if he knows. You turn it over.", "It says \"FREE\"."])
	Sound.play("win", -8.0)
	await g.talk([["Gil", "Is there any more of that? I'm just asking."]])


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
