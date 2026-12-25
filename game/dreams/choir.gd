class_name MountainChoir
extends Dream
## Room 1. Mavis thinks she's in a band. She's in front of one, and every one of them's a mountain.
## She can't hear a word of it, and she's stopped saying so. The little one at the end can't be heard, and it's stopped trying. They ought to meet.

var _t := 0.0
var _rows: Array = []
var _sing := 0.0
const TALL := 8.5 # how big the smallest is, when it isn't crouching
var _tall := 1.0
var _up := 1.0 # and where it's got to
const AT := [[14.0, 9.0, 17.0], [33.0, 7.0, 21.0], [55.0, 8.0, 19.0], [76.0, 10.0, 16.0]]


func _init() -> void:
	key = "choir"
	room = 1
	guest = "Mavis"
	called = "The Mountain Choir"


func steps() -> Array:
	return [
		{"id": "mavis", "goal": "Find Mavis", "sub": "She's waving. She may be conducting. It's hard to say.", "at": "@Mavis", "do": _mavis},
		{"id": "webs", "goal": "Get the snow out of their ears", "sub": "They've been standing here since the ice. They can't hear the note.", "at": ["web0", "web1", "web2"], "tool": "duster", "do": _web, "no": {"vacuum": "The vacuum's cold, and it's full, and it's gone \"brrr\".", "spray": "Lemon snow. No. Nobody wants that.", "iron": "TSSSS. Now it's an icicle. Now it's an icicle with a grudge."}},
		{"id": "sing", "goal": "Take them through it", "sub": "The music's on the stand.", "at": "stand", "verb": "Tap the stand", "do": _first},
		{"id": "peak", "goal": "See who isn't singing", "sub": "Right at the end. The little one.", "at": "@The Smallest Mountain", "do": _peak},
		{"id": "ears", "goal": "Tell Mavis who it is", "sub": "She said \"lovely\". She may not have caught it.", "at": "@Mavis", "do": _ears},
		{"id": "solo", "goal": "From the top, everybody", "sub": "There's somebody who'll want a look, when it's nearly their go. Not a big look.", "at": "stand", "verb": "Tap the stand", "do": _second},
		{"id": "bed", "goal": "Make the bed", "sub": "Front row. Best seat in the house.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(92, 62, "8a7a78", 12, "8088b8", 0.45, {"bg": Color("122844"), "sun": Color("ffb488"), "se": 0.85, "rot": Vector3(-26, 60, 0), "sat": 1.1}, "choir", 18.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 2}], ["pine", {"n": 1}]]
	p.spots = {"in": Vector3(80, 0, 54)}
	for i in 3: p.mound(46, 40, 13.0 - i * 2.0, 0.3 + i * 0.3, Color(["9a8a84", "7a5a44", "a87850"][i]), [13, 13, 1][i])
	for i in 40: # snow, where it's stopped
		var x := fmod(i * 29.3, 90.0)
		var z := 16.0 + fmod(i * 17.9, 42.0)
		if Vector2(x, z).distance_to(Vector2(46, 40)) > 16.0: p.mound(x, z, 1.6 + (i % 4) * 0.8, 0.12, Color("f0ecf6"), 15)
	_rows = []
	for i in 4:
		_rows.append(add("d_singer", AT[i][0], AT[i][1], [24, 10, -4, -16][i], {"h": AT[i][2], "n": i}, {"id": "singer%d" % i, "name": ["The bass", "The other bass", "The tenor", "The alto"][i], "solid": true}))
		p.things["singer%d" % i].at = Vector3(AT[i][0], 0, AT[i][1] + 7.0)
	for q: Array in [[4, 20, 9, 1], [90, 22, 10, 2], [2, 38, 7, 3]]: add("d_singer", q[0], q[1], 30 if q[0] < 40 else -10, {"h": float(q[2]), "n": q[3], "open": 0.7}, {"solid": true})
	being("The Smallest Mountain", 82.0, 34.0, 20, 1.0); p.block(Vector3(82, 0, 34), Vector3(3, 3, 2)); p.things["@The Smallest Mountain"].reach = 3.0
	for i in 3: add("d_cobweb", [15.4, 35.0, 57.0][i], [17.4, 17.6, 17.6][i], 0, {}, {"id": "web%d" % i, "name": "An earful of snow", "fix": true, "free": true, "s": 1.3, "look": "It's packed in. There's a small bird in it, and it's got a season ticket."}); p.things["web%d" % i].reach = 2.8
	add("d_musicstand", 46, 40.0, 180, {}, {"id": "stand", "name": "The music", "solid": true, "s": 1.2}); p.things["stand"].reach = 2.4
	who("Mavis", 50.4, 43.0, 30)
	for i in 9: add("d_notes", 6.0 + i * 10.0, 22.0 + (i * 7 % 5) * 1.2, 0, {"n": i}, {"s": 1.3})
	for i in 8: add("lamppost", [64, 28, 72, 18, 46, 88, 8, 34][i], [50, 50, 24, 36, 56, 46, 54, 24][i], 0, {}, {"solid": true})
	for i in 10: add("rock", 6.0 + fmod(i * 19.3, 80.0), 47.0 + fmod(i * 5.7, 12.0), i * 40, {}, {"solid": true, "s": 1.4})
	for i in 6: add("waitbench", [36, 41, 46, 51, 56, 61][i], 52.0, 180, {}, {"solid": true})
	bed(40.0, 45.6, 40, "a84a58", true)
	sock(88.4, 56.4)
	lines = {"@Mavis": [[["Mavis", "I'm not sure what I've agreed to, but I've bought the gloves."]]], "@The Smallest Mountain": [[["The Smallest Mountain", "(mouthing the words)"]]], "singer0": ["It's got a voice you feel in your shoes first."], "singer1": ["It says it isn't competing with the other one. It is."], "singer2": ["Its eyes are shut. That's how you know it's good."], "singer3": ["There's a goat on its chin. The goat's moved by it."]}
	fixes = {"@The Smallest Mountain": {"duster": [["The Smallest Mountain", "Hee! Sorry. Sorry, everyone."]]}, "@Mavis": {"vacuum": [["Mavis", "Lovely. What key's it in?"]]}}


func after(id: String) -> void:
	if id == "choir_solo":
		node("bed").visible = true
		_tall = TALL
		_up = TALL
	if id.begins_with("choir_webs:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	_sing = move_toward(_sing, 0.0, dt * 0.15)
	for i in _rows.size():
		var k := sin(_t * (0.9 + i * 0.13) + i)
		_rows[i].scale = Vector3(1.0 - k * 0.006, 1.0 + k * (0.012 + _sing * 0.03), 1.0)
	if p.things.has("@The Smallest Mountain"): node("@The Smallest Mountain").scale = Vector3.ONE * _up * (1.0 + sin(_t * 1.6) * 0.02 + (_sing * 0.4 if _tall == 1.0 else 0.0))
	_up = lerpf(_up, _tall, minf(1.0, dt * 1.1)) if absf(_up - _tall) > 0.01 else _tall


func _mavis(_id: String) -> void:
	g.cam(Vector3(46, 7, 18), 54.0)
	await g.talk(["Room 1 is where the singing's coming from. You'd thought it was the pipes.", "There's a mountain with its mouth open. There's another one next to it. There's a whole row, as big as mountains are, with their eyes shut, holding a note."])
	g.cam_back()
	await g.talk([["Mavis", "Hello, dear! They asked if I'd do it, and I didn't have my ears in, so I said \"lovely\"."], ["You", "Do what?"], ["Mavis", "Well, I thought it was a raffle. I've got a ticket. Pink. Sixty-six."], "The mountains are looking at her. As much as you can with your eyes shut.", ["Mavis", "They've been holding that one note since I got here. I think they're waiting to be told the next one."],
		["Mavis", "Only they can't hear me! I said, \"One, two, three,\" very nicely. It's snow. They've got it packed in both sides."], ["You", "So they can't hear you, and you can't hear them."], ["Mavis", "Lovely."]])


func _web(id: String) -> void:
	Sound.play("rustle")
	g.stage.shake = 0.2
	g.bark({"web0": "\"Pardon?\" says the mountain. It's been wanting to say that since the ice.", "web1": "There was a whole avalanche in there. It's very relieved.", "web2": "\"OH,\" says the tenor. \"There's a TUNE?\""}[id])
	await g.wait(0.6)
	if so_many("choir_webs") >= 2: await _avalanche()


## It's all got to go somewhere.
func _avalanche() -> void:
	if g.robot: return
	await g.wait(1.0)
	Sound.play("slam", -4.0, 0.6)
	g.stage.shake = 0.6
	var n := add("d_snowman", you().x, you().z, 45, {}, {"free": true})
	n.position.y = you().y
	grow(n, 1.25, 0.25)
	g.you.visible = false
	g.bark("All of that had to go somewhere. It's gone on you.", n, 2.9)
	await g.wait(2.6)
	g.bark("\"Lovely HAT, dear!\"", p.folk["Mavis"])
	await g.wait(1.8)
	Sound.play("rustle")
	g.stage.shake = 0.2
	g.you.visible = true
	n.queue_free()


func _first(_id: String) -> void:
	await g.talk([["Mavis", "You do it, dear, you've got a stick. I'll hum."], "It's a feather duster. They're all looking at it."])
	await g.play(Small.Choir.new({"head": "Take it from the top", "who": ["The alto", "The tenor", "The bass", "The other bass"], "rounds": [3, 4]}))
	_sing = 1.0
	Sound.play("cheer", -6.0)
	await g.talk(["Something rolls down the valley. It might be thunder. It might be a man clearing his throat with intent.", ["Mavis", "Oh, that's got the hairs up. That's got everybody's hairs up. It's got the MOSS up."], ["Mavis", "One of them's only doing the mouth, though. You don't have to HEAR that. I can spot it from here."]])


func _peak(_id: String) -> void:
	await g.talk([["The Smallest Mountain", "I was! I was singing!"], ["You", "Were you?"], ["The Smallest Mountain", "...I was doing the mouth."], ["The Smallest Mountain", "I'm not really a mountain. I'm a hill with a good coat. I keep down, and I do the mouth, and nobody's said anything. They'll HEAR."]])
	var i := await g.ask("You", "(It's got snow on its boots. It's trying to look taller.)", ["\"I've only been doing this a week.\"", "\"They can't hear you. That's why they stopped.\"", "\"Mavis thought it was a raffle.\""])
	await g.talk([["The Smallest Mountain", ["A week? And they let you wave the STICK?", "They stopped... for ME?", "...Did she win?"][i]], ["The Smallest Mountain", "There's a note in the middle nobody does. I hear it every time. I thought everybody could hear it, and they were being polite."], ["You", "I think that one's yours."], ["The Smallest Mountain", "..."], ["The Smallest Mountain", "Will you look at me when it's nearly my turn? Not a big look."]])
	G.flags["choir_told"] = i


## She does it as well. She's done it for years.
func _ears(_id: String) -> void:
	await g.talk([["You", "It's the little one at the end. It's got the note nobody's doing."], ["Mavis", "Lovely."], ["You", "Mavis. Did you hear any of that?"], ["Mavis", "Not a word, dear."],
		"She looks along the row. The smallest mountain sees her looking, and does the mouth, very hard.", ["Mavis", "Oh, I know THAT one. That's MY one. You nod, and you do the mouth, and you say \"lovely\"."], ["Mavis", "You ask people to say it again, and they say \"never mind\". So you stop asking. I'm on four committees. I've got a share in a BOAT."]])
	var i := await g.ask("You", "(She's still nodding, in case you said something.)", ["\"I'll say it again. As often as you like.\"", "\"What kind of boat?\"", "\"Never mind.\""])
	await g.talk([[["Mavis", "...Would you? You wouldn't sigh?"], ["You", "I wouldn't sigh."]], [["Mavis", "Do you know, I've never found out. I didn't like to ask."]], ["She gives you a look you could iron with.", ["You", "Sorry. I'll say it again."]]][i])
	Sound.play("paper")
	await g.talk(["She opens her purse. There's a very small box in there, and in the box there are two very small ears.", ["Mavis", "I was keeping them for best."], "She puts them in. It's like watching somebody open the curtains."])
	g.cam(Vector3(46, 7, 18), 50.0)
	await g.wait(0.8)
	await g.talk([["Mavis", "...Is THAT what a mountain sounds like?"], ["Mavis", "YOU, dear! At the end! In the good coat! I didn't catch that! Would you say it AGAIN?"], "Nobody's ever asked it to. It looks behind it, to see who she means."])
	g.cam_back()


## Somebody shy, being looked at. It comes up out of its collar as it goes, and too much looking sends it pink.
class Glance extends Small3.Ease:
	func _arm(r: Rect2, shake_: Vector2, all: float) -> void:
		Small3.sky(self, r, Color("1c3050"), Color("8a86b0"))
		var hills := PackedVector2Array([Vector2(r.position.x, r.end.y)])
		for i in 45: hills.append(Vector2(r.position.x + i * 876.0 / 44.0, r.end.y - 50.0 - absf(sin(i * 0.21)) * 74.0))
		hills.append(r.end)
		draw_colored_polygon(hills, Color("4a4458"))
		var shy := clampf((strain / most() - 0.6) * 2.5, 0.0, 1.0) if hurt <= 0.0 else 1.0
		var b := Vector2(r.position.x + 330, r.end.y + 150 - all * 130.0) + shake_
		var k := Color("c4a898").lerp(Color("f0909a"), shy * 0.8)
		var pts := PackedVector2Array([Vector2(r.position.x + 100, r.end.y)])
		for i in 25:
			var q := b + Vector2.from_angle(PI + i * PI / 24.0) * Vector2(224, 350)
			pts.append(Vector2(q.x, minf(q.y, r.end.y)))
		pts.append(Vector2(r.position.x + 560, r.end.y))
		draw_colored_polygon(pts, k)
		for i in 7: draw_circle(b + Vector2((i - 3) * 38, -322 + absi(i - 3) * absi(i - 3) * 7), 40.0 - absi(i - 3) * 3, Color("f4f0f6"))
		var look := Vector2(8, 0) if strain > LOW else Vector2(-9, 5) # it looks back, as long as it's being looked at
		for x: float in [-1.0, 1.0]:
			var e := b + Vector2(x * 62, -196)
			draw_circle(e, 29, Color.WHITE)
			draw_circle(e + look, 13, UI.BACK)
			draw_circle(e + look + Vector2(4, -5), 4, Color.WHITE)
			draw_circle(b + Vector2(x * 112, -146), 26, Color(1.0, 0.4, 0.5, 0.2 + shy * 0.6))
		draw_circle(b + Vector2(0, -120), 6.0 + all * 20.0, Color("4a2028"))


func _second(_id: String) -> void:
	await g.play(Small.Choir.new({"head": "Everybody", "who": ["The alto", "The tenor", "The bass", "The other bass"], "rounds": [3, 5], "grow": true}))
	Sound.music("")
	_sing = 1.0
	g.cam(Vector3(82, 0.6, 36), 16.0)
	await g.wait(1.5) # it's a long way along the row
	await g.talk(["Then there's the bar where nobody does anything. It's coming up now. It's nearly somebody's go."])
	await g.play(Glance.new({"head": "Look at it. Not a big look", "what": "look", "who": "The Smallest Mountain", "yes": "It saw.", "no": "Too much. It's gone pink.", "noise": "hum", "bad": "squeak", "rounds": [["The end of the line before", 0.8], ["The breath", 0.66]]}))
	Sound.play("aah", 0.0, 1.0)
	await g.talk(["It sings.", "It's one note, and it's about as wide as a door. All the others come up underneath it, like a floor.", "And it forgets to keep down."])
	Sound.play("boom", -4.0)
	g.stage.shake = 1.1
	_tall = TALL
	g.cam(Vector3(74, 4, 30), 64.0)
	await g.wait(3.2)
	await g.talk(["It goes up. It goes on going up. The clouds move over for it.", "It hadn't been small. It had been CROUCHING.", ["The Smallest Mountain", "...Was that in the way?"], ["Mavis", "It was LOVELY!"], "She means that one. You can hear the difference."])
	Sound.play("win")
	Sound.music("choir")
	_sing = 1.0
	g.stage.shake = 0.9
	g.cam(Vector3(46, 7, 18), 58.0)
	await g.talk(["The snow comes off the pines. The river stops to listen. Somewhere a long way below the river, something very large hums the next line, a bit flat, and doesn't wake up.", ["Mavis", "Who's THAT on the bottom?"], ["You", "I think that's Room 11."], ["Mavis", "Well, he can come again."],
		"Then there's a bar with nothing written in it. Nobody's told them to, but they all leave it. They all look off at the far hills, till it's gone by.", ["Mavis", "Somebody's missed their turn, dear."]])
	g.cam(Vector3(AT[0][0], 4, AT[0][1] + 4.0), 34.0)
	await g.wait(1.2)
	await g.talk(["The bass opens one eye. It clears its throat. A road closes, somewhere.", "\"Pink ticket,\" it says. \"Number sixty-six.\"", ["Mavis", "That's ME!"], "It WAS a raffle. First prize is the goat."])
	if int(G.flags.get("choir_told", -1)) == 2: await g.talk([["The Smallest Mountain", "(from a very long way up) She WON! You said! Did she WIN? She WON!"]])
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
