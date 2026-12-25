extends Favor
## Everything Mavis has said yes to.

const THREE := ["@Gil", "@Vera", "@Walt"]
const PLACE := Vector3(43.0, 0, 15.9)


func _init() -> void:
	done_ = "Kept all of Mavis's appointments"
	steps = [
		{"goal": "See who's been shaking Mavis's hand", "at": "@Mavis", "do": _asked},
		{"at": THREE, "goals": {"@Gil": "Ask Gil what Mavis said yes to", "@Vera": "Ask Vera what Mavis said yes to", "@Walt": "Ask Walt what Mavis said yes to"}, "do": _what},
		{"goal": "Break it to Mavis", "at": "@Mavis", "do": _broke},
		{"goal": "Go to all of it at once", "at": "@Mavis", "dark": true, "wait": "Mavis has got plans by the ice machine, after dark. She's got all of them", "do": _night},
		{"goal": "Mavis is on the telephone. See if she's all right", "at": "@Mavis", "later": true, "wait": "It'll be all over town by morning, about Mavis", "do": _rang}]


func opens() -> bool: return G.did("back_hearing")


func _asked(id: String) -> void:
	await g.talk([["Mavis", "Now that I can hear, dear, people keep coming up and shaking my hand. A man's given me a RECEIPT."], ["Mavis", "I just nod, you see. For two days I've been nodding. It's very restful. You'd be surprised how well it goes."],
		["Mavis", "Would you find out what I've said yes to? There's Gil, and Vera, and Walt. Walt cried."]])
	got(id)


func _what(id: String) -> void:
	match id:
		"@Gil": await g.talk([["Gil", "She bought a pillow. She bought ELEVEN. On the easy terms!"], ["You", "Did she know they were easy terms?"], ["Gil", "I read them out. All of them. I got to \"in perpetuity\", and she said, \"Lovely, and how's your mother?\""], ["Gil", "Nobody's ever let me get to the end before."]])
		"@Vera": await g.talk([["Vera", "She's my VICTIM. I've been here for weeks, and I can't murder anybody. They're all so nice about it."], ["Vera", "Reggie wanted to know what one wears. Burt wanted it in writing. I said to Mavis, \"Would you mind if I did away with you in chapter three?\""],
			["Vera", "And she said, \"Not at all, dear, so long as I'm back for tea.\" I had to go and sit in the bath."]])
		_: await g.talk([["Walt", "She's in my band."], ["You", "You've got a band?"], ["Walt", "No. I only said I'd been thinking about it. I've been thinking about it for thirty years. And she said, \"What time?\""], ["Walt", "So now there's a time."]])
	if got(id): g.bark("Pillows, a murder and a band. She'd better sit down.")


func _broke(id: String) -> void:
	await g.talk([["You", "You've bought eleven pillows. You're in a band. And you're being murdered in chapter three."], ["Mavis", "Oh, my. Which is first?"]])
	var i := await g.ask("Mavis", "I can hear now, so I suppose I'd better be sensible. What should I get out of?", ["The pillows.", "The murder.", "Do you want to get out of it?"])
	await g.talk([["Mavis", ["The PILLOWS? But what would I land on?", "At eighty-one, dear, it's nice to be thought worth the trouble.", "...Do you know, that's the first question I've heard all week that I liked."][i]], ["Mavis", "They don't ask me to things, these days. They ask my daughter whether I'd like to. And she says I'd be tired."],
		["Mavis", "It turns out I'd like to."], ["Mavis", "Tonight, then. All of it. By the ice machine. Tell them I'll bring the pillows."]])
	got(id)


func guests(extra: Dictionary) -> void:
	if n() == 4 and not waiting() and not extra.has("Mavis"): extra["Mavis"] = [Calls.AT.x + 1.1, Calls.AT.z + 0.5, 285]
	if n() != 3 or waiting(): return
	for q: Array in [["Mavis", [43.4, 15.7, 40]], ["Walt", [41.0, 15.3, 60]], ["Vera", [45.6, 16.9, 300]], ["Gil", [45.4, 14.9, 330]]]: if not extra.has(q[0]): extra[q[0]] = q[1]


func dress() -> void:
	if n() == 3 and not waiting(): add("f_pillows", Vector3(43.0, 0, 17.3), 10)
	if n() > 3: add("f_pillows", Vector3(14.4, 0, 34.6), 80, {}, "f_pillows", "Eleven pillows")


func _night(id: String) -> void:
	await g.ui.fade(1.0, 0.4)
	if G.hour < 18.5:
		G.hour = 21.0
		g.stage.relight()
		all.again()
	room_for(PLACE, 6.5, ["Mavis", "Walt", "Vera", "Gil", "Cal"])
	g.put_you(Vector3(41.4, 0, 16.9), 60.0)
	park(Vector3(37.4, 0, 16.6), 90)
	g.cam(PLACE + Vector3(0.6, 0, 1.6), 6.6)
	await g.ui.fade(0.0, 0.4)
	await g.talk([["Walt", "So that's me on the wrench, and the ice machine on the hum. And you, on... what've you got?"], ["Mavis", "A spoon, dear."], ["Walt", "And Mavis on the spoon."],
		["Vera", "I'll read as we go. It's chapter three. When I get to the third verse, somebody put the light out."], ["Gil", "Mind the pillows. They're not paid for."]])
	await g.play(Small3.Horn.new({"head": "Chapter three, with music", "who": ["The ice machine", "The wrench", "The spoon", "Everybody"], "rounds": [2, 3, 4]}))
	await g.talk([["Vera", "\"And on the third verse, in the dark, with everybody watching, and nobody watching...\""]])
	await g.ui.fade(1.0, 0.12)
	Sound.play("yell", -14.0, 1.2)
	await g.wait(0.7)
	Sound.play("land", -6.0, 0.8)
	await g.wait(0.6)
	var m := g.body("Mavis") as Person
	if m:
		m.position = Vector3(43.0, 0.62, 17.3)
		m.pose = "lie"
		g.cam(Vector3(43.3, 0.2, 18.0), 4.6)
	await g.ui.fade(0.0, 0.5)
	await g.talk(["Mavis is lying on eleven pillows. She's still got hold of the spoon.", ["Vera", "You fell like a DUCHESS."], ["Mavis", "Did I do it right? I've not been murdered before. I'd go again."]])
	if m:
		m.pose = "stand"
		m.position = s.town.p.nearest_free(Vector3(43.4, 0, 15.8))
		m.face_to(g.you.position)
	await g.talk([["Walt", "That was good. That was a BAND. Who was that on the bass?"], "Everybody looks at everybody.", ["Gil", "We haven't got a bass."], "You all look at the ice machine. The ice machine has stopped.",
		"It goes on for a while, by itself, very low. It's got the tune.", ["Mavis", "Oh, that. I took my ears out for that bit, dear. You don't need them. It comes up through your slippers."]])
	g.tip(6.0)
	g.postcard()
	got(id)
	g.cam_back()


## You only hear the one side of it.
func _rang(id: String) -> void:
	park(Calls.AT + Vector3(3.6, 0, 2.6), 90)
	g.cam(Calls.AT + Vector3(1.3, 0, 1.4), 5.4)
	var m := g.body("Mavis") as Person
	if m:
		m.face_to(Calls.AT)
		m.pose = "hold"
	await g.talk(["It's her daughter. She's heard. You can tell that from here.", ["Mavis", "Yes, dear. ...Yes. ...In the dark, dear, with a spoon. ...Eleven."], "The telephone asks her something. It goes up at the end. It's the one about whether she's tired.",
		["Mavis", "Lovely. And how's your mother?"], "The telephone doesn't say anything for quite a while. Then it says something small.", ["Mavis", "...Is she? ...Well. I should leave her to it, then."]])
	Sound.play("clunk", -12.0, 1.3)
	if m:
		m.pose = "stand"
		m.face_to(g.you.position)
	await g.talk(["She hangs up. She pats it.", ["You", "You've had your ears in this whole time."], ["Mavis", "Pardon, dear?"]])
	got(id)
	g.cam_back()


## The ones who were there have got something to say about it, afterward.
func pressed(id: String) -> bool:
	if id == "f_pillows" and n() > 3:
		await g.talk([["Eleven pillows, on easy terms. There's one dent, in the shape of somebody who enjoyed it.", "She's put a card on them. \"SCENE OF THE CRIME. PLEASE SIT.\"", "There are ten pillows. ...No. Eleven. One of them had its back to you."][all.today() % 3]])
		return true
	const AFTER := {"Vera": "She was so good that I've brought her back in chapter five. She says she's free.", "Gil": "I read somebody else the terms last night. They walked off at \"hereinafter\". It isn't the same.",
		"Walt": "Thirty years I'd been thinking about a band. Now I've got one, there's a gap. I've started thinking about a boat."}
	var who := id.trim_prefix("@")
	if who == "Mavis" and over() and int(st().day) != all.today() and not who in st().get("said", []):
		G.flags.favors[key].get_or_add("said", []).append(who)
		await g.talk([["Mavis", "Can't stop, dear. I'm booked."],
			"She shows you her appointment book. It's full. It's gone up the sides.", "\"MONDAY, band. TUESDAY, murdered (Vera). WEDNESDAY, Carol's coming to see. Mind she doesn't get tired.\""])
		return true
	if not over() or not AFTER.has(who) or who in st().get("said", []) or int(st().day) == all.today(): return false
	G.flags.favors[key].get_or_add("said", []).append(who)
	await g.talk([[who, AFTER[who]]])
	return true
