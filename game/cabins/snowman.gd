class_name StaySnowman
extends Cabin
## Cabin D, on alternate stays. It's a snowman. It's on its summer holidays.

const LOLLIES := [Vector2(14, 20), Vector2(62, 14), Vector2(68, 40)]
const PAILS := [Vector2(12, 34), Vector2(44, 14), Vector2(66, 30)]
var _t := 0.0
var _mits: Chase


func _init() -> void:
	key = "snowman"
	guest = "The Snowman"
	titles = ["The Warm Front", "Pen Friends", "Something to Hold", "The Warm Front, again"]
	stand = [22.2, 27.4, 60.0]


func visit() -> Array:
	return [[
		{"id": "hello", "goal": "Find The Snowman", "sub": "He's got a towel down.", "at": "@The Snowman", "do": _hello},
		{"id": "shade", "goal": "Put up three parasols", "sub": "All around him. Quickly, but without saying why.", "at": ["shade0", "shade1", "shade2"], "verb": "Put it up", "do": _shade},
		{"id": "lolly", "goal": "Fetch a popsicle", "sub": "They're as big as you are.", "at": ["lolly0", "lolly1", "lolly2"], "verb": "Take it", "do": _lolly},
		{"id": "sit", "goal": "Sit down with The Snowman", "at": "@The Snowman", "do": _sit}], [
		{"id": "hello1", "goal": "See how The Snowman is", "sub": "He's got a letter.", "at": "@The Snowman", "do": _hello1},
		{"id": "pails", "goal": "Fetch three buckets of sand", "sub": "Damp. Not wet. He was very clear about it.", "at": ["pail0", "pail1", "pail2"], "verb": "Fill it", "do": _pail},
		{"id": "meet", "goal": "Go and find the pen friend", "sub": "He's at the other end of the beach.", "at": "@The Sandman", "do": _meet},
		{"id": "tell", "goal": "Bring them together", "at": "@The Snowman", "do": _together}], [
		{"id": "hello2", "goal": "See how The Snowman is", "at": "@The Snowman", "do": _hello2},
		{"id": "mits", "goal": "Catch seven mittens", "sub": "They've come for the season.", "start": _loose, "live": func(dt: float) -> bool: return _mits != null and _mits.tick(dt), "bot": func() -> Vector3: return _mits.nearest() if _mits else you(), "arrow": func() -> Vector3: return (_mits.nearest() if _mits else you()) + Vector3(0, 1.8, 0), "do": _rounded},
		{"id": "fit", "goal": "Take them to The Snowman", "at": "@The Snowman", "do": _fit}], []][ch]


func build() -> void:
	dreamland(80, 58, "f0d8a0", 15, "b0a8d0", 0.55, {"bg": Color("2a5a88"), "sun": Color("ffd080"), "se": 1.05 if ch != 2 else 0.8, "rot": Vector3(-40, 50, 0) if ch != 2 else Vector3(-18, 62, 0), "sat": 1.16}, "tide", 16.0)
	p.spots = {"in": Vector3(40, 0, 52)}
	river(0, 0, 80, 9, "3aa0c0", 0.4)
	p.ground(0, 9, 80, 2, Color("fff4dc"), 15)
	for i in 9: p.mound(6.0 + i * 9.0, 50.0 + (i % 2) * 5.0, 4.6, 0.5, Color("f8e4b0"), 15) if i != 4 and i != 3 else null
	me("The Snowman", 34.0, 28.0, 30, 1.35, {"n": 0})
	add("rug", 34.6, 30.0, 20, {}, {}); add("lawnchair", 37.0, 27.4, 200, {}, {"solid": true}); add("radio", 32.4, 29.4, 0, {}, {})
	for i in 10:
		var q := Vector2(6.0 + fmod(i * 27.0, 70.0), 14.0 + fmod(i * 17.0, 32.0))
		if q.distance_to(Vector2(34, 28)) > 7.0 and q.distance_to(Vector2(50, 34)) > 7.0: add("m_parasol", q.x, q.y, 0, {"c": ["e8604a", "3a90b0", "f0b040", "6aa86a"][i % 4]}, {"solid": true, "s": 1.2})
	add("m_castle", 58.0, 46.0, 30, {}, {"solid": true})
	add("rowboat", 22.0, 11.6, 60, {}, {"solid": true}); add("icebox", 72.0, 46.0, 200, {}, {"solid": true})
	if ch == 0:
		for i in 3:
			add("m_parasol", [31.0, 37.0, 34.0][i], [26.0, 25.4, 24.4][i], i * 50 - 25, {"shut": 1, "c": ["e8604a", "3a90b0", "f0b040"][i]}, {"id": "shade%d" % i, "name": "A parasol, shut", "free": true})
			p.things["shade%d" % i].reach = 1.8
			add("m_lolly", LOLLIES[i].x, LOLLIES[i].y, 45, {"c": ["ff6a8a", "ffb04a", "8ae06a"][i]}, {"id": "lolly%d" % i, "name": "A popsicle", "free": true, "s": 0.8})
			p.things["lolly%d" % i].reach = 1.9
	if ch == 1:
		for i in 3: add("bin", PAILS[i].x, PAILS[i].y, 0, {}, {"id": "pail%d" % i, "name": "A bucket", "free": true, "s": 0.7})
		me("The Sandman", 68.0, 22.0, 300, 1.35, {})
	if ch >= 3: me("The Sandman", 38.0, 25.0, 300, 1.35, {})
	bed(50.0, 34.0, 0, "8ac0ff")
	lines = {"@The Snowman": [[["The Snowman", "I'm not sweating. I'm glistening."]]], "@The Sandman": [[["The Sandman", "Don't breathe out."]]]}
	fixes = {"@The Snowman": {"iron": [["The Snowman", "No thank you. No. Thank you. No."]], "spray": [["The Snowman", "Ooh, do that again. It's gone hard."]]}, "@The Sandman": {"vacuum": [["The Sandman", "..."], ["The Sandman", "Please put me back."], "You put him back. He's a bit shorter. He says it's fine."]}}


func put_right(id: String) -> void:
	if id.begins_with("shade:"):
		var i := int(id.right(1))
		gone("shade%d" % i)
		add("m_parasol", [31.0, 37.0, 34.0][i], [26.0, 25.4, 24.4][i], 0, {"c": ["e8604a", "3a90b0", "f0b040"][i]}, {"s": 1.4})
	if id.begins_with("lolly:"): gone(id.get_slice(":", 1))
	match id:
		"pails": add("m_castle", 42.0, 31.0, 30, {}, {"s": 0.7, "solid": true})
		"tell": me("The Sandman", 35.4, 26.8, 310, 1.35, {})
		"fit": me("The Snowman", 34.0, 28.0, 30, 1.35, {"n": 1})


func tick(dt: float) -> void:
	_t += dt
	var n := node("@The Snowman")
	if n and g.busy == 0: n.scale = Vector3(1.35, 1.35 * (1.0 + sin(_t * 1.3) * 0.02), 1.35)


func _hello(_id: String) -> void:
	await g.talk(["It's a beach. It's a hot one. There's a snowman on it.", ["The Snowman", "HELLO! Isn't it glorious? I've been saving up! Nine winters, in a front yard in Duluth, looking at a fence!"], ["You", "Are you sure you should be..."], ["The Snowman", "I've got a hat."], ["You", "It's just that it's very warm."], ["The Snowman", "I KNOW!"],
		"There's a small puddle around the bottom of him. He's put his towel over it.", ["The Snowman", "They all said, you'll never last. I said, I don't want to last. I want to have been."], ["The Snowman", "...I wouldn't say no to a bit of shade, mind."]])


func _shade(id: String) -> void:
	Sound.play("whoosh", -6.0, 1.3)
	put_right("shade:" + id)
	g.bark(["Up it goes. He says you needn't.", "That's the sun seen to. It's gone around the side.", "A bit of shade. He says he hadn't noticed. He's stopped dripping."][int(id.right(1))])
	await g.wait(0.3)


func _lolly(id: String) -> void:
	Sound.play("pop")
	put_right("lolly:" + id)
	g.bark({"lolly0": "Strawberry. It's as tall as a door.", "lolly1": "Orange. It's sticking to you. You've become close.", "lolly2": "Lime. It's humming. It's happy to be picked."}[id])
	await g.wait(0.4)


func _sit(_id: String) -> void:
	g.you.pose = "ground" # there's only snow to sit on
	Sound.play("munch")
	await g.talk([["The Snowman", "Three! One each, and one to look at!"], "You sit. He holds his up against his face. A bit of him goes firm again.", ["The Snowman", "D'you know what the best bit is? Everybody's in a good mood. In the winter they run past me with their heads down. Here they lie down."], ["You", "Don't you mind? Melting?"]])
	var i := await g.ask("The Snowman", "Where d'you think it goes?", ["\"In the sea.\"", "\"Up. And then down again.\"", "\"I don't know.\""])
	g.you.pose = "stand"
	await g.talk([["The Snowman", ["I'll be the sea? The whole of it? Nobody told me!", "And then I'm snow! It's a return ticket!", "No. Nor me. Isn't that exciting? I know everything about that fence."][i]], ["The Snowman", "Anyway. Not today. Today I've got a popsicle."]])


func _hello1(_id: String) -> void:
	await g.talk([["The Snowman", "I've got a pen friend! He's on this very beach! We've been writing for years!"], ["You", "Why haven't you met?"], ["The Snowman", "Well. He says he's very warm. And I thought, ooh. And I wrote and said I'm rather cold. And he's not written back since."], ["The Snowman", "I thought, I'll build him something. A castle. So he'd know it was me."], ["The Snowman", "Only I've got sticks for arms. It's like doing up a button with a rake."]])


func _pail(id: String) -> void:
	Sound.play("rustle", -4.0, 0.6)
	gone(id)
	g.bark({"pail0": "Damp. Not wet. There's a crab in it, supervising.", "pail1": "This lot's got a shell in. It'll do for the front door.", "pail2": "It came out in the shape of a bucket. Very promising."}[id])
	await g.wait(0.4)
	if not ["pail0", "pail1", "pail2"].any(func(q: String) -> bool: return p.things.has(q)):
		Sound.play("good")
		await g.talk(["You tip them out beside him. He does the windows, with one twig, holding his breath."])


func _meet(_id: String) -> void:
	await g.talk(["He's exactly the same shape. He's got the same hat, nearly. He's made of sand.", ["The Sandman", "Don't tell him you saw me."], ["You", "He's just along there. He's built you a castle."], ["The Sandman", "He would. He's so kind. His writing's lovely. The ink runs."], ["The Sandman", "I said I was warm. I'm sand. I'm a hundred and ten degrees. If I shook his hand, he'd never get it back."],
		["You", "He thinks you didn't like that he was cold."], ["The Sandman", "Didn't like it? I lie here at noon, and I think about it!"]])


func _together(_id: String) -> void:
	put_right("tell")
	var close := node("@The Sandman").position
	node("@The Sandman").position = close + Vector3(0.75, 0, -0.65)
	await g.talk([["The Snowman", "Is that..."], ["The Sandman", "Hello, Norman."], ["The Snowman", "Hello, Clive."], "They stand there. There's a good yard in between them. It's a very carefully measured yard.", ["The Snowman", "You're taller than your handwriting."], ["The Sandman", "I like the castle. Is that a door?"], ["The Snowman", "It opens."], ["The Sandman", "..."],
		["The Sandman", "I'm not so bad after the sun goes in. I go right down. By about nine I'm practically tepid."], ["The Snowman", "I'm at my best around nine."]])
	Sound.play("chime")
	slide(node("@The Sandman"), close, 1.6)
	await g.talk(["Neither of them says anything for a bit. The gap's down to about a foot.", "Where it's just damp, and not too warm, and not too cold, it's exactly right for castles."])


func _hello2(_id: String) -> void:
	await g.talk([["The Snowman", "Last day of the season. You can smell it. It smells of fries going cold."], ["The Snowman", "I've had a grand time. I only have the one regret. I never got to hold anything. Not to hold. It's the twigs. You offer somebody a twig, and they think you're giving them a twig."],
		["You", "What did you want to hold?"], ["The Snowman", "Oh, I'm not fussy. A cup. A hand."], "Something red goes by, very low, and extremely fast. It's laughing.", ["The Snowman", "Not again. They come every year. Mittens. They're all over the boardwalk."]])


func _loose() -> void:
	if _mits and not _mits.left.is_empty() and is_instance_valid(_mits.left[0][0]): return
	_mits = Chase.on(g, "Catch seven mittens", [Vector3(20, 0, 30), Vector3(48, 0, 18), Vector3(60, 0, 34), Vector3(28, 0, 40), Vector3(12, 0, 18), Vector3(70, 0, 20), Vector3(44, 0, 42)],
		func(i: int, at_: Vector3) -> Node3D: return add("d_mitten", at_.x, at_.z, i * 50, {"c": Dreamy.hue(i * 0.15).to_html(false), "face": 1}, {"s": 0.6}),
		["Got its thumb.", "It's never been on a hand. It's heard about them.", "It says is it a warm hand.", "It bit you. With what?", "A left. They're all lefts.", "This one's been crying in a rock pool.", "Seven. They've gone quiet. They're holding each other."], 4.6)


func _rounded(_id: String) -> void:
	await g.talk([["The Left Mitten", "We didn't mean any harm. We only come to look at the hands."], ["The Left Mitten", "They've all got them out, here. In the sun. And nobody needs us."], ["You", "I know somebody."]])


func _fit(_id: String) -> void:
	await g.talk([["The Snowman", "What've you got there? What are they... oh, no. I couldn't. They want hands. I've only got twigs."], ["The Left Mitten", "Are they cold?"], ["The Snowman", "...They're freezing."], ["The Left Mitten", "Oh, we could weep."]])
	Sound.play("pop", 0.0, 1.2)
	put_right("fit")
	g.cam(node("@The Snowman"), 9.0)
	await g.talk(["One goes on the left. One goes on the right. The rest go up his front, like buttons, and hang on.", "He holds them up. He looks at the front, and he looks at the back.", ["The Snowman", "I've got thumbs."], "He puts one out. He isn't giving you a twig. You take it.", "It's cold, and it's warm, both, and it holds on.", ["The Snowman", "..."], ["The Snowman", "That's better than the fence."]])
	g.cam_back()


func bye() -> Array:
	return [[["The Snowman", "I slept in the bath! With the faucets on! Cold! It was like being tucked in!"]], [["The Snowman", "Clive's taken the room next door. We've got the window open in between. There's a lovely draft."]], [["The Snowman", "I've shaken hands with everybody. I did Otis twice. I did the ice machine. We're cousins."]], [["The Snowman", "I'm about four inches down on yesterday! I've never felt better!"]]][ch]


func dressed(v: int) -> Dictionary: return {"n": 1 if v >= 3 else 0}


func chats(v: int) -> Array:
	var l := ["Come on in, the water's lovely! I can't. I'd be it.", "Leon's lent me a pool ring. I've got one. Now I've got two. I'm practically a boat."]
	if v > 1: l.append("Clive says that if you put us both in a bucket, you'd get a very good path.")
	if v > 2: l.append(("I had my hand shaken this morning. By somebody big. I was looking at the ice machine, and this great soft hand came down around the end of the building, and it shook mine, very gently, with one finger. I looked around and there was only a hill." if G.day < Days.DONE else "I had my hand shaken, a while back. By somebody big. I was looking at the ice machine, and this great soft hand came down around the end of the building, and it shook mine, very gently, with one finger. I looked around and there was only a hill. There are two of them now."))
	return l


func again_lines() -> Array: return ["It's snowing! On the beach! Clive's never seen it! He's gone solid with joy!", "The mittens have started a choir. It's all clapping.", "Low tide! There's more beach than there's ever been! I've only got two feet! I don't have any!"]
