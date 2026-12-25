extends Favor
## The chair Walt made after everything was mended, so that something would want mending. It's got a bolt in it that he found left over.
## It never says anything, and it's never seen to move but the once. All it does is the rounds.

const HOME := Vector3(63.8, 0, 18.6)
const DINER := Vector3(62.2, 0, 36.2)
const LOBBY := Vector3(47.0, 0, 18.0)
const YOURS := Vector3(52.3, 0, 7.7)
const TRAP := ["Put flour down, all around it.", "Tie a bell to it.", "Leave it a note, and ask."]
const DOORS_ := [6, 7, 9, 10, 12]


func _init() -> void:
	done_ = "Found out where Walt's chair goes at night"
	steps = [
		{"goal": "See what Walt's made", "at": "@Walt", "do": _made},
		{"goal": "See Walt. He's looking under things", "at": "@Walt", "later": true, "wait": "Walt's chair is drying. He says it wants a night", "do": _gone},
		{"goal": "Find Walt's chair", "at": "f_chair", "do": _found},
		{"goal": "Walt's chair is out again. See if it's all right", "at": "f_chair", "later": true, "wait": "Walt's chair is back where it was. He's told it to stay", "do": _again},
		{"goal": "See what Walt's chair did in the night", "at": "f_chair", "later": true, "wait": "Something's been left out for Walt's chair. See what it makes of it in the morning", "do": _caught},
		{"goal": "Sit up with Walt's chair", "at": "f_chair", "dark": true, "wait": "Sit up with Walt's chair, once it's dark", "do": _night},
		{"goal": "Go in to Room 0. The door's open a bit", "at": "f_chair", "do": _yours},
		{"goal": "Tell Walt what he's made", "at": "@Walt", "do": _told}]


func opens() -> bool: return G.day >= 16 and s.rounds.season.rested() > 1


## Beside a door, and not in front of it.
static func by(n_: int) -> Vector3: return Town.outside(n_) + Vector3(1.7, 0, 1.5)


func _where() -> Variant:
	var same := int(st().get("day", 0)) == all.today()
	match n():
		0: return null
		1: return HOME if same else null
		2: return by(7)
		3: return HOME if same else DINER
		4: return HOME if same else LOBBY
		5: return LOBBY
		6, 7: return YOURS
	return by(DOORS_[hash("chair%d" % all.today()) % DOORS_.size()])


func dress() -> void:
	var at: Variant = _where()
	if at == null: return
	_chair(at, n() in [2, 3, 6, 7, 8] and at != HOME)


func _chair(at: Vector3, towel: bool) -> Node3D:
	var c := add("chair", at, 20.0, {"c": Color("d8a050")}, "f_chair", "Walt's chair")
	if towel: _swan(c)
	return c


func _swan(c: Node3D) -> void:
	var w := Kit.prop("d_swan", {})
	w.scale = Vector3.ONE * 0.34
	c.add_child(w)
	w.position = Vector3(0, 0.5, 0.02)


func _made(id: String) -> void:
	await g.talk([["Walt", "I've made a chair."], ["You", "What's wrong with it?"], ["Walt", "Nothing. That's what I can't get over. I was hoping something would be, by now."], ["Walt", "It's pine, and glue. And you know that bolt I had, off the floor of the workshop? The one that was left over, and everything was still up? I put that in. It went in like it had been there before."],
		["Walt", "Have a sit. Go on. You'd be the first."]])
	var i := await g.ask("Walt", "Well?", ["Lovely. It's very still.", "It's leaning a bit. As if it's off somewhere.", "Can I stay here?"])
	Sound.play("thud", -10.0)
	await g.talk([["Walt", ["Still. That's what I was going for.", "It is, isn't it? I've had a level on it. The level says it's straight. The level sounded surprised.", "That's what it's for."][i]], "You get up. You've only got six more things to do before lunch.", ["Walt", "I'll leave it out here to dry. It won't go anywhere."]])
	got(id)


func _gone(id: String) -> void:
	await g.talk([["Walt", "You haven't seen a chair?"], ["You", "What's it look like?"], ["Walt", "Like it was here."], "There are four small dents in the dirt, where it stood. There's nothing going away from them. There's nothing coming toward them, either.", ["Walt", "Nobody'd steal it. You'd have to carry it, and then you'd want to sit down."],
		["Walt", "Try along the rooms, would you? I'll do under things."]])
	got(id)


func _found(id: String) -> void:
	await g.talk(["It's outside Room 7. It isn't in front of the door. It's a bit to one side, where it won't be in anybody's way.", "There's a towel on the seat. It's been folded into a swan. It's a good one. It's got a neck.", ["You", "Who did the swan?"], "The chair doesn't say. It's a chair."])
	if g.cart.visible: await g.talk([["The Cart", "(squeak)"], "From somewhere about the chair, very quietly, there's another one."])
	Sound.play("squeak", -12.0, 0.8)
	await g.talk(["You carry it back to Walt. It's heavier going away from the rooms than it was going along them."])
	got(id)


func _again(id: String) -> void:
	await g.talk(["Outside the diner, this time. There's another swan. It's got a sugar packet under one wing.", ["Bev", "It was here when I opened up, hon. I thought it was waiting for a table."], ["You", "Did you see who brought it?"], ["Bev", "No. But I heard it. Eek, eek, eek. Then it stopped, about as long as it takes to make a bed. Then eek, eek, eek."],
		"It doesn't have any wheels. You turn it over to be sure. It's got four legs, and one bolt, and the bolt's nice and shiny."])
	var i := await g.ask("You", "It'll be off again tonight. How do you catch a chair?", TRAP)
	await g.talk([["Bev", ["I've got flour. I've got nothing but flour. Mind the cat.", "Take the one off the counter. Nobody rings it. They just look at me.", "Aw. You've got nice manners. Say please, hon. Chairs get sat on all day."][i]], "You take it back to Walt's, and you leave it all ready. Walt tells it to stay. He uses the voice that he uses for paint."])
	got(id, {"trap": i})


func _caught(id: String) -> void:
	var i := int(st().get("trap", 0))
	await g.talk([["There's flour all the way here from the laundry. You were hoping for footprints.", "It's four little squares, over and over, in a very straight line. It's stopped at every single door. At Room 9, it's wiped its feet."],
		["Everybody heard the bell. Nobody got up. They all say the same: it went along the rooms, one at a time. Ding, and a wait. Ding, and a wait.", "\"I thought, oh good,\" says somebody's note, \"and I went back to sleep.\""],
		["Your note's still on the seat. You'd put, \"Please, where do you go?\"", "It hasn't answered. It's been folded into a swan."]][i])
	await g.talk([["Pim", "It's ghosts! It's a ghost with tired legs!"], ["Dr. Lindqvist", "It is the altitude. I have checked. We are the same altitude as yesterday. So, that is suspicious."], ["Sol", "(whispering) It's wild. It's only a young one. It's got its first bolt."]])
	var k := await g.ask("You", "It stops at every door, for about as long as a bed takes. And it leaves a towel.", ["Somebody's carrying it.", "It's lost. It's looking for its room.", "I've met somebody like that."])
	await g.talk([[["Dr. Lindqvist", "Then somebody has got four very small feet."], ["Pim", "At every door? That's a lot of lost."], ["Sol", "(whispering) Who?"]][k], ["You", "I'll sit up with it. Tonight."], ["Sol", "(whispering) You can borrow the bush."]])
	got(id, {"guess": k})


func _night(id: String) -> void:
	g.busy += 1
	await g.ui.fade(1.0, 0.6)
	var hour := G.hour
	G.hour = 23.0
	room_for(Vector3(38, 0, 16), 26.0)
	g.stage.relight()
	g.put_you(Vector3(47.8, 0, 21.4), 200.0)
	park(Vector3(58.0, 0, 21.0)) # it isn't a bush
	g.ui.goal_box.modulate.a = 0.0
	var bush: Node3D = Kit.prop("bush", {})
	s.town.p.add_child(bush)
	bush.position = Vector3(47.9, 0, 21.9)
	var c: Node3D = s.town.p.things["f_chair"].node
	g.cam(LOBBY + Vector3(-0.6, 0, 2.6), 8.5)
	await g.ui.fade(0.0, 0.8)
	await g.talk(["Eleven o'clock. You're a bush. You've been one since ten.", "You're nearly off, when...", "Eek."])
	for door: int in [12, 10, 9]:
		await _along(c, by(door))
		if door == 12: await g.talk(["It's stopped outside Room 12. It waits. You can nearly hear it plumping.", "It gives the doormat a small nudge, till it's straight."])
		elif door == 10: await g.talk(["Room 10. It isn't long. Whoever it is only sleeps on the one side."])
		else: await g.talk(["You know this. You know it with your feet. Now it'll go back for the other corner."])
	g.cam(by(9), 8.0)
	await g.talk(["It goes back for the other corner.", ["You", "...It's doing the rounds."], "It does the whole row. It doesn't miss one. Then it stops, in the middle of the parking lot, and it seems to be counting on its legs.", "And it turns around, and it goes in at the lobby. There's one more. There's one that's never on the list."])
	await g.ui.fade(1.0, 0.8)
	bush.queue_free()
	g.ui.goal_box.modulate.a = 1.0
	G.hour = maxf(hour, 23.0)
	g.put_you(Vector3(54.6, 0, 15.6), 180.0)
	g.cam_back()
	got(id)
	await g.ui.fade(0.0, 0.6)
	g.busy -= 1


## Eek, eek, eek.
func _along(c: Node3D, to: Vector3) -> void:
	var from := c.position
	var hops := maxi(3, roundi(from.distance_to(to) / 0.9))
	for i in hops:
		var a := from.lerp(to, float(i) / hops)
		var b := from.lerp(to, float(i + 1) / hops)
		if i % 2 == 0: Sound.play("squeak", -10.0, 0.9 + 0.1 * (i % 4))
		g.cam(b + Vector3(1, 0, 1.5), 8.0)
		for f in 5:
			await g.wait(0.045)
			if not is_instance_valid(c): return
			var k := (f + 1) / 5.0
			c.position = a.lerp(b, k) + Vector3.UP * sin(k * PI) * 0.12
			c.rotation.z = sin(k * PI) * (0.09 if i % 2 else -0.09)


func _yours(id: String) -> void:
	await g.talk(["It's by your bed. It's a bit to one side.", "Your bed's been made. It's got corners on it. They're your corners. Nobody else does the little tuck.", "There's a swan on the seat. It's the best one yet, and it's holding a card, off your own cart. It says HOUSEKEEPING.",
		"You've made every bed in this motel, and you still don't know where to look when somebody makes yours."])
	Sound.play("good")
	park(Vector3(54.4, 0, 6.2))
	_sit()
	await g.talk(["You sit down.", "You've got nothing in your hands.", "...", "It's a very good chair."])
	_up()
	got(id)


## In it, and out of it again. The swan minds not being sat on, so it's on your lap.
func _sit() -> void:
	var c: Node3D = s.town.p.things["f_chair"].node
	g.put_you(c.position + Vector3(0.05, 0, 0.12), 20.0)
	g.you.pose = "sit"
	g.cam(c.position, 6.5)


func _up() -> void:
	g.cam_back()
	g.you.pose = "stand"
	g.put_you(s.town.p.nearest_free(g.you.position + Vector3(0.3, 0, 0.9)), 20.0)


func _told(id: String) -> void:
	await g.talk([["You", "It isn't haunted. It's housekeeping."], ["Walt", "...The bolt."], "He gets down beside your cart, and he looks at the front wheel. There are three bolts in it. There are four holes.", ["Walt", "It must have shaken out, one night, going around. It's done nine hundred doors, that bolt. It wouldn't know what else to be."],
		["The Cart", "(squeak)"], ["Walt", "By rights, it's yours. I could have it out in a minute, and it'd be an ordinary chair."]])
	var i := await g.ask("Walt", "What do you think?", ["Leave it. It's good at it.", "Ask the cart.", "Would it still do my room?"])
	await g.talk([[["Walt", "It is, isn't it? Lovely corners."], "You both look at the cart. The cart rolls about an inch, all by itself, and bumps the chair. It's a very small bump. It's the sort you'd give a kid on their first day.", ["Walt", "I'd say that's the only one it'd do. The rest's just practice."]][i],
		["Walt", "I'll find you another bolt. ...Not one off the floor."], ["Walt", "I wanted something to go wrong with it, you know. So I'd have something to mend."], ["You", "It never stays where you put it."], "Walt looks at the four small dents in the dirt. He starts to smile.", ["Walt", "It doesn't, does it? I'll have to go and get it every day."]])
	g.tip(9.0)
	g.postcard()
	got(id, {"bolt": i})


func pressed(id: String) -> bool:
	if id != "f_chair" or n() in [2, 3, 4, 5, 6] and not waiting(): return false
	if n() == 7:
		_sit()
		await g.talk(["You sit down again. There's no hurry. Walt's not going anywhere, and now neither is this."])
		_up()
		return true
	if not over():
		await g.talk(["Walt's chair. It's a good, plain chair. It's keeping very still. It's keeping stiller than it needs to."])
		return true
	var i := await g.ask("You", "Walt's chair. It's got a fresh swan on it. It must have been a long night.", ["Sit down for a minute.", "Take the swan in to whoever's room it is.", "Leave it to its work."])
	if i == 0:
		_sit()
		await g.talk(Fresh.of([["You sit. A bird does a bit of something. Nobody wants anything.", "Then you both get back to work."], ["You sit, with the swan on your lap. You nod at a passing goose. It nods back. It thinks you're somebody."], ["You put your feet out in front of you. They're your feet. You'd been meaning to look at them."], ["You sit just long enough to hear Walt coming.", ["Walt", "There it is."], "He's been looking since eight. He's having a wonderful morning."]]))
		_up()
	elif i == 1: await g.talk(Fresh.of([["You hang it on the door handle. It'll be a nice surprise for somebody with wet hands."], ["Somebody opens up, takes the swan, and says, \"Oh, THANK you.\" They say it to the chair. That's fair."], ["You leave it on the mat. By the time you look back, there's a small hand, and then there isn't a swan."]]))
	return true
