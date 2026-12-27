class_name StayTuesday
extends Cabin
## Cabin A again, on alternate stays. It's Tuesday. Nobody's ever been looking forward to it.

const WHERE := {"Sunday": [16.0, 22.0], "Monday": [26.0, 17.0], "Wednesday": [48.0, 15.0], "Thursday": [57.0, 18.0], "Friday": [65.0, 24.0], "Saturday": [69.0, 33.0]}
const FOUND := [Vector2(12, 36), Vector2(34, 24), Vector2(52, 46), Vector2(72, 44), Vector2(22, 50)]
var _balloons: Chase


func _init() -> void:
	key = "tuesday"
	guest = "Tuesday"
	titles = ["The Other Days", "It Was a Tuesday", "A Week on Tuesday", "Tuesday, again"]
	stand = [57.6, 55.6, 0.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find Tuesday", "at": "@Tuesday", "do": _hello},
		{"id": "ask", "goal": "Ask about Tuesday", "sub": "Monday, Friday and Sunday.", "at": ["@Monday", "@Friday", "@Sunday"], "do": _ask},
		{"id": "card", "goal": "Find the seventh place card", "sub": "There's six on the table. It'll have blown behind something.", "at": "card", "verb": "Pick it up", "do": _card},
		{"id": "table", "goal": "Lay the seventh place", "at": "table", "verb": "Put the card down", "do": _table}], [
		{"id": "hello1", "goal": "See how Tuesday is", "at": "@Tuesday", "do": _hello1},
		{"id": "found", "goal": "Find what happened on a Tuesday", "sub": "Five things. They're small. They usually are.", "at": ["found0", "found1", "found2", "found3", "found4"], "verb": "Look", "do": _found},
		{"id": "monday", "goal": "Show Monday", "at": "@Monday", "do": _monday},
		{"id": "back", "goal": "Go back to Tuesday", "at": "@Tuesday", "do": _back}], [
		{"id": "hush", "goal": "Go to Wednesday", "sub": "Wednesday's going \"psst\".", "at": "@Wednesday", "do": _hush},
		{"id": "balloons", "goal": "Catch seven balloons", "sub": "They're Friday's. They've got no respect.", "start": _loose, "live": func(dt: float) -> bool: return _balloons != null and _balloons.tick(dt), "bot": func() -> Vector3: return _balloons.nearest() if _balloons else you(), "arrow": func() -> Vector3: return (_balloons.nearest() if _balloons else you()) + Vector3(0, 2.4, 0), "do": _tied},
		{"id": "fetch", "goal": "Fetch Tuesday", "sub": "Don't say what for.", "at": "@Tuesday", "do": _fetch}], []][ch]


func build() -> void:
	dreamland(84, 60, "f0e4cc", 14, "b0a0c0", 0.52, {"bg": Color("3a2a4a"), "sun": Color("ffcf90"), "se": 0.8, "rot": Vector3(-32, 40, 0), "sat": 1.12}, "gameshow" if ch == 2 else "breakfast", 17.0)
	p.spots = {"in": Vector3(56, 0, 52)}
	for i in 14: # the rest of the month
		for j in 9:
			if (i + j) % 2 == 0: p.ground(i * 6, j * 7, 5, 6, Color("fff6e2") if (i * 3 + j) % 5 else Color("f4c8b0"), 0)
	for i in 7: add("m_page", 11.0 + i * 10.4, 6.0 + absf(i - 3) * 1.5, 0, {"n": i}, {"solid": true, "id": "page%d" % i, "name": ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][i], "look": ["It smells of roast something. There's a sad bit at the end.", "Somebody's drawn a face on it. The face is doing its best.", "There's nothing written on it anywhere. It's very clean.", "HALFWAY! it says. HALFWAY! HALFWAY!", "\"Nearly Friday.\" It doesn't mind. It's a job.", "It's covered in glitter and phone numbers.", "It's all been slept on."][i]})
	for who_: String in WHERE: being(who_, WHERE[who_][0], WHERE[who_][1], 20, 1.25)
	add("m_table", 44.0, 33.0, 0, {"c": "ffe8f0"}, {"id": "table", "name": "The table", "solid": true, "look": "Seven chairs. Six of them have got a name on them. It's always been six and a chair."})
	p.things["table"].reach = 3.0
	for i in 7: add("chair", 41.7 + i * 1.15 if i < 5 else 41.0 + (i - 5) * 6.0, 35.0 if i < 5 else 33.0, 180 if i < 5 else [90, 270][i - 5], {}, {"solid": true})
	me("Tuesday", 52, 42, 60, 1.25, {})
	if ch == 0:
		add("d_note", 31.0, 9.4, 40, {}, {"id": "card", "name": "A small white card", "free": true, "s": 0.5})
		p.things["card"].reach = 1.8
	if ch == 1:
		for i in 5: add(["d_letter", "coffee", "d_oddsock", "redphone", "d_glimlamp"][i], FOUND[i].x, FOUND[i].y, i * 50, {"n": 1, "face": 0}, {"id": "found%d" % i, "name": "Something small", "free": true, "s": 1.6, "look": "."})
	if ch >= 2:
		for i in 10: add("m_balloon", 6.0 + i * 8.2, 54.0 + (i % 3) * 1.6, 0, {"c": Dreamy.hue(i * 0.13).to_html(false)})
	bed(66.0, 48.0, 0, "d86a4a")
	lines = {"@Tuesday": [[["Tuesday", "Don't mind me. Nobody does. It's all right. It's quite restful."]]], "@Monday": [[["Monday", "I know what they say about me. I've read the mugs."]]], "@Friday": [[["Friday", "WOOOO!"], ["Friday", "...Sorry. It just comes out."]]], "@Sunday": [[["Sunday", "Is it four o'clock already? It's always four o'clock already."]]],
		"@Wednesday": [[["Wednesday", "I'm halfway through a sentence. I always"]]], "@Thursday": [[["Thursday", "I've been told I've got potential."]]], "@Saturday": [[["Saturday", "Zzz. Is it noon? Then no."]]]}


func put_right(id: String) -> void:
	match id:
		"card": gone("card")
		"fetch": _gather()
	if id.begins_with("found:"): gone(id.get_slice(":", 1))


func _hello(_id: String) -> void:
	g.cam(Vector3(42, 6, 14), 46.0)
	await g.talk(["There are seven days, and they're as tall as churches. There's a table laid in front of them, with a cake on it."])
	g.cam_back()
	await g.talk([["Tuesday", "Oh! Hello. Were you looking for somebody? Friday's just along there."], ["You", "I was looking for you. It's your room."], ["Tuesday", "Is it? For me? I thought they'd put me in by accident."], ["Tuesday", "It's the Other Days' dinner. They have it every week. I always come. I stand over here. You get a very good view of it."], ["You", "Aren't you sitting down?"],
		["Tuesday", "I don't think there's a card. I don't like to ask. Would you ask?"]])


func _ask(id: String) -> void:
	match id:
		"@Monday": await g.talk([["Monday", "Tuesday? No. After me it's Wednesday. It feels like Wednesday. I mean, I'd know, everybody's stopped being mad at me by then."], ["You", "There's one in between."], ["Monday", "Is there? Who's been doing all the dishes, then?"], "..."])
		"@Friday": await g.talk([["Friday", "WOOO! Who? Tuesday? Is that the new place by the station?"], ["You", "It's a day. It comes after Monday."], ["Friday", "Babe. Nothing comes after Monday. You just lie there."]])
		_: await g.talk([["Sunday", "I remember somebody. Quiet. Carried the chairs in last time. And the time before."], ["Sunday", "Lovely manners. I did wonder who it was. I thought it was the venue."]])


func _card(_id: String) -> void:
	Sound.play("paper")
	await g.talk(["It was behind Tuesday's page. It's been there a while. There's a footprint on it. It looks like a Wednesday.", "There's nothing written on the front."])


func _table(_id: String) -> void:
	var i := await g.ask("You", "You've got a pencil. What does it say?", ["Tuesday", "The One Who Carries the Chairs", "Guest of Honor"])
	Sound.play("snip", -8.0)
	await g.talk(["You put it down in between Monday and Wednesday. There's just room. There was always just room."])
	me("Tuesday", 43.8, 36.6, 180, 1.25, {})
	Sound.play("chime")
	await g.talk([["Tuesday", ["It's got my name on it.", "Oh, they noticed. Oh, it's you. You noticed.", "Whose? Mine? I haven't done anything!"][i]], ["Monday", "Scoot over, everyone. ...Have you always been this warm?"], ["Wednesday", "I've been sitting in a draft for four thousand years, and it was you?"], ["Friday", "WOOOO! TUESDAY! ...That actually works!"]])


func _hello1(_id: String) -> void:
	await g.talk([["Tuesday", "I've got a seat now! It's a chair. It was always there. But I'm in it."], ["Tuesday", "Only they've started going around the table, saying what they've done. Saturday did weddings. Sunday did the whole of rest. And it got to me, and I said \"trash\"."], ["You", "Trash is good."], ["Tuesday", "Trash is Thursday, some places."],
		["Tuesday", "I must have had something happen on me. It'll be about. I never tidy up. I don't like to make a fuss."]])


func _found(id: String) -> void:
	Sound.play("chime", -8.0, 1.2)
	await g.talk({"found0": ["A letter. \"Dear Sir. We are pleased to\". It's been folded and unfolded so often it's gone soft.", "It's dated. It was a Tuesday."], "found1": ["A cup of coffee. Two people meant to have it and go.", "They're still married. It was a Tuesday."], "found2": ["One small sock, very small. Somebody took their first step in it. It was only going to the cookies.", "Tuesday."],
		"found3": ["A telephone. It rang. It was the hospital, and it was all right. It was all right!", "Somebody sat down on the stairs and laughed. It was ten past four, on a Tuesday."], "found4": ["A lamp. Nobody did anything under it. Somebody read a book and somebody else was in the room.", "That's all. It was one of the best ones. It was a Tuesday."]}[id])


func _monday(_id: String) -> void:
	await g.talk([["Monday", "What's all this?"], ["You", "It's what happened on Tuesday."], ["Monday", "..."], ["Monday", "That's the thing about me. I get everybody started. I never see how it goes."], ["Monday", "It goes like this?"], ["You", "Quite a lot of it."], ["Monday", "Well. Then I don't mind so much, about the mugs."]])


func _back(_id: String) -> void:
	await g.talk([["Tuesday", "Did you find anything? It's all right if you didn't."], ["You", "A letter, a coffee, a sock, a phone call, and an evening in."], ["Tuesday", "Oh, those. Those are only little."], ["You", "Everybody kept them."], ["Tuesday", "..."], ["Tuesday", "I thought if it was important it'd have a cake."]])


func _hush(_id: String) -> void:
	await g.talk([["Wednesday", "Psst. Don't look at Tuesday. You're looking. Don't."], ["Wednesday", "We've been doing the math. Four thousand years, and nobody's ever done anything for Tuesday's birthday."], ["You", "When is it?"], ["Wednesday", "It's a Tuesday. It's every Tuesday. That's fifty-two a year. We're two hundred thousand cakes behind."],
		["Wednesday", "Friday's done balloons. Friday's also let go of the balloons."], ["Friday", "WOOOO! ...Sorry."]])


func _loose() -> void:
	if _balloons and not _balloons.left.is_empty() and is_instance_valid(_balloons.left[0][0]): return
	_balloons = Chase.on(g, "Catch seven balloons", [Vector3(30, 0, 30), Vector3(20, 0, 40), Vector3(62, 0, 40), Vector3(36, 0, 48), Vector3(56, 0, 28), Vector3(12, 0, 28), Vector3(74, 0, 50)],
		func(i: int, at_: Vector3) -> Node3D: return add("m_balloon", at_.x, at_.z, 0, {"c": Dreamy.hue(i * 0.14).to_html(false)}, {"s": 1.1}),
		["Got it by the string.", "It squeaked. They do that.", "It's got a 7 on it. It's upside down. It says L.", "That one came quietly.", "It's trying to be a moon.", "Nearly lifted you off your feet, that one.", "Seven. One each."], 3.6)
	_balloons.fly = 0.9


func _tied(_id: String) -> void:
	await g.talk([["Wednesday", "Tie them to Thursday. Thursday won't mind."], ["Thursday", "I'm very reliable."], ["Wednesday", "Right. Lights. Everybody behind the cake. Go and get Tuesday. Say it's the trash."]])


func _fetch(_id: String) -> void:
	await g.talk([["Tuesday", "They're all behind the cake. I've counted the feet. Have I done something?"], ["You", "It's about the trash."], ["Tuesday", "Oh. Right. I'll get my gloves."]])
	_gather()
	g.cam(Vector3(44, 1, 34), 15.0)
	Sound.play("cheer")
	await g.talk([["Friday", "SURPRISE!"], ["Sunday", "Surprise, dear."], ["Saturday", "Zzz-rprise."], ["Tuesday", "..."], ["Tuesday", "But there's nothing on today."], ["Wednesday", "There's you on."], ["Monday", "I got them all out of bed. They said \"what for\", and I said, \"it's Tuesday\". You should have seen them move."],
		["Wednesday", "You go first, you know. Every week. I only ever know what to do because I've watched you do it."]])
	var i := await g.ask("Tuesday", "I've got to blow them out. What do I wish for?", ["\"Same again next week.\"", "\"Something small.\"", "\"You don't have to say.\""])
	Sound.play("whoosh")
	await g.talk([["Tuesday", ["Oh, that's a good one. And I'll get it.", "Yes. About the size of a sock.", "I don't have one left. It's this. It was this."][i]], "It blows out all five. Friday says woo, but softly."])
	g.cam_back()


func _gather() -> void:
	me("Tuesday", 44.0, 36.8, 0, 1.25, {})
	var i := 0
	for who_: String in WHERE:
		me(who_, 39.0 + i * 1.9, 30.6 - (1.0 if i in [2, 3] else 0.0), 0, 1.25, {})
		i += 1


func bye() -> Array:
	return [[["Tuesday", "I sat down. I had the bit with the icing. Is that what it's like every week?"]], [["Tuesday", "I've been thinking. If you never notice me, it's because nothing's gone wrong."], ["Tuesday", "I might put that on a mug."]],
		[["Tuesday", "Walt shook my hand this morning. He said, \"Is it Tuesday?\" and I said \"Yes.\""], ["Tuesday", "It was Saturday. We both agreed it didn't matter."]], [["Tuesday", "Same time next week? I know when that is. It's me."]]][ch]


func chats(v: int) -> Array:
	var l := ["It's a nice ordinary day. I should know.", "Pim interviewed me for the paper. The headline's \"TUESDAY CONTINUES\"."]
	if v > 1: l.append("Somebody called the desk to say they got the job. On a Tuesday! I had to go and stand behind the icebox.")
	if v > 2: l.append(("There's a big fellow on his way here. He asked Thursday what day he'd be in. Thursday said, \"What day would you like?\" He said, \"A quiet one.\" So I've put myself down." if G.day < Days.DONE else "There was a big fellow who wanted a quiet day to arrive on. He asked all seven of us. I put myself down. I'm told it went very well, and nobody will say whose it was."))
	return l


func again_lines() -> Array: return ["It's my turn to do the dinner! I've done a quiche. It's a very Tuesday thing, a quiche.", "Monday's been in tears. Nice ones. Somebody said \"have a good week\", and they did.", "There's a leap year in. It doesn't know anybody. I've sat it next to me."]
