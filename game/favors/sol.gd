extends Favor
## Who was holding the camera.

const HERE := Vector3(34.0, 0, 50.6) # where it was lost in the first place
const POSED := ["looking natural. It's not your best", "pretending to be asleep. It's very convincing. You look as if you've been switched off", "upside down. It's caught both of your feet and one of your hands"]


func _init() -> void:
	done_ = "Found out who took Sol's picture"
	steps = [
		{"goal": "See what Sol's got a photograph of", "at": "@Sol", "do": _asked},
		{"goal": "Leave Sol's camera where you found it", "at": "f_spot", "dark": true, "wait": "Put Sol's camera back where you found it, after dark. Don't look around", "do": _leave},
		{"goal": "Fetch Sol's camera", "at": "f_camera", "later": true, "wait": "Leave Sol's camera alone till tomorrow. It's working", "do": _fetch},
		{"goal": "Show Sol the pictures", "at": "@Sol", "do": _show}]


func opens() -> bool: return G.did("back_camera")


func dress() -> void:
	if n() == 1 and not waiting(): add("d_spill", HERE, 0, {}, "f_spot", "A flat bit of grass", 0.2)
	if n() == 2 and not waiting(): add("f_camera", HERE, 40, {}, "f_camera", "Sol's camera", 1.3)


func _asked(id: String) -> void:
	await g.talk([["Sol", "(whispering) I had the picture developed. It's the one of you, picking the camera up."], ["You", "Didn't it come out?"], ["Sol", "(whispering) It came out beautifully. You're in focus. You're in the middle. So who was HOLDING it?"],
		"You look. It's a good picture. It's been taken from about eight inches off the ground.", ["Sol", "(whispering) What's eight inches tall, and knows about light?"]])
	var i := await g.ask("Sol", "(whispering) Think.", ["A cat.", "A very short tourist.", "A pillow."])
	await g.talk([["Sol", "(whispering) " + ["Cats won't do portraits. They've no interest in anybody else's good side.", "There's one in Room 10. I asked. He'd have got more sky in, he says.", "Don't. Don't say it unless you mean it."][i]], ["Sol", "(whispering) Take it back. Tonight. Put it down exactly where you found it, and walk away, and don't look around. They can tell."]])
	got(id, {"guess": i})


func _leave(id: String) -> void:
	await g.talk(["This is the place. There's a small flat patch in the grass, about as big as a cushion.", "You put the camera down in it. You feel as if you ought to do something."])
	var i := await g.ask("You", "What, though?", ["Look natural.", "Look asleep.", "A handstand."])
	s.town.p.remove("f_spot")
	add("f_camera", HERE, 40, {}, "", "", 1.3)
	g.you.pose = ["hips", "sleepwalk", "cheer"][i]
	await g.wait(1.4)
	g.you.pose = "stand"
	var to := s.town.p.nearest_free(HERE + Vector3(1.6, 0, -4.4))
	await g.walk(g.you, to, 2.2, 0.0)
	await g.talk(["You walk away. You don't look around.", "Behind you there's a soft sort of noise, like somebody sitting down on nothing."])
	Sound.play("camera", -4.0)
	await g.wait(0.7)
	got(id, {"pose": i})
	g.bark("(You don't look around.)")


func _fetch(id: String) -> void:
	await g.talk(["Eleven pictures. The first one's of you, last night, %s." % POSED[int(st().get("pose", 0))], "The next nine are all of somebody else. They're all of the same somebody else.", "You look at the last one for quite a long time. Then you put it at the bottom."])
	got(id)
	g.bark("Sol's going to want to sit down.")


func _show(id: String) -> void:
	await g.talk(["You lay them out in a row.", ["You", "Here's one of a man asleep in a lawn chair. Here's one of him asleep behind a bush, with binoculars. Here he is up a tree."], ["Sol", "(whispering) That's me."], ["You", "That's every night since you got here."],
		["Sol", "(whispering) I sit out there so STILL. And I always drop off, and I always think, well, I've missed them again..."], "Sol stops whispering.", ["Sol", "They've been photographing ME."], ["Sol", "Forty years I've been trying to get close enough. How close would you say this is?"], ["You", "About eight inches."],
		"Sol has to hold on to you for a bit.", ["Sol", "I'm not the photographer. I'm the WILDLIFE."], ["Sol", "What's that one, at the bottom?"], "It's the whole town, at night, from very high up. You can see the sign, and the pool, and a small light in Room 0."] + (["There's a thumb over one corner. There's a different thumb over the other corner. They're each about the size of a bus.", ["Sol", "They're SHARING it. Oh, bless them. They've only just got the one camera."]] if G.did("fifteen") else ["There's a thumb over the corner of the lens. It's a big thumb. There's a lamppost next to it, for scale.", ["Sol", "(whispering) ...Well, that's not a pillow."]]))
	g.give("townphoto")
	g.tip(4.0)
	g.postcard()
	got(id)


func pressed(id: String) -> bool:
	if id != "@Sol" or not over() or int(st().day) == all.today() or st().get("said", false): return false
	G.flags.favors[key]["said"] = true
	await g.talk([["Sol", "(whispering) I wore a tie, last night. In case they were out. You want to look as if you've made an effort."]])
	return true
