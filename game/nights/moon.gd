class_name ChapterMoon
extends Chapter
## Two: Lights Out. The moon's never been anywhere in the evening.

const SCOPES := [Vector2(14, 34), Vector2(22, 18), Vector2(46.6, 15), Vector2(54, 32)]
const NOTES := [Vector2(17, 25), Vector2(33, 40), Vector2(48, 24), Vector2(34, 12)]
const TABLE := Vector3(34, 0, 26)
const STARS := [Vector3(18, 0, 15.4), Vector3(36, 0, 32), Vector3(56, 0, 21.4), Vector3(74, 0, 21.4), Vector3(50.6, 0, 34), Vector3(70, 0, 40), Vector3(86, 0, 33)]
var _t := 0.0
var _stars: Chase


func _init() -> void:
	key = "moon"
	guest = "The Full Moon"
	own = "The Full Moon"
	room = 2
	called = "Lights Out"
	number = "The Night Off: Two"
	picture = "title-rain"
	note = "\"There's somebody in the lobby. Bring your sunglasses. M.\""
	cast = ["The Full Moon", "The Sun", "A Star"]
	asks = [["Maureen", "The sea sent us somebody. By word of mouth. By word of puddle."], ["Maureen", "I've had to put the lamps off in the lobby. There's no point in them."], ["You", "Who is it?"], ["Maureen", "Works nights. Very round. Won't sit in the window. You can't miss it, love, there's a man in France who can see it from there."]]
	so_far = "The Night Off, two: gave the moon an evening in, and hung our own."
	paper = ["THE YAWNER. Read it by the guest in the lobby.", "MOON SEEN IN SLIPPERS.", "TONIGHT'S MOON: to be announced.", "Weather: dark, then we'll see."]
	since = {"Dr. Lindqvist": "I have looked at it with instruments for thirty years. I had never once said good evening.", "Lou": "Ours did the whole night by itself. It wobbled a bit at about three. I wobble at three.", "Gil": "WORLD'S SMALLEST MOON. It asked if I could put \"for now\".",
		"Otis": "It came by the desk to ask what you do with an evening. I said, well, I've only had a few myself.", "Mavis": "It sat with me, dear. We looked at the sun coming up. It had never seen one. It cried all over my shawl.", "Nell": "I had a call from the tides. They wanted to know who was in charge. I said, it's in hand, sugar.",
		"Kit": "I've got a new postcard. It's of the sky, with a gap in it. BACK SOON.", "Pim": "I'm the only paper in the world that got an interview. It said, \"I'm not that bright. It's mostly the sun.\"", "Dotty": "I'd never seen it so close, dear. It's got a lovely complexion, considering."}


func dream_name() -> String: return "The Fridge Door"


# ---------------------------------------------------------------- the day

func day() -> Array:
	return [
		{"id": "meet", "goal": "Meet the new guest", "sub": "In the lobby, away from the window.", "at": "@The Full Moon", "hour": 9.5, "do": _meet},
		{"id": "ask", "goal": "Find somebody to do the night", "sub": "Otis, the doctor, Lou. They'd need to be up late, and visible from France.", "at": ["@Otis", "@Dr. Lindqvist", "@Lou"], "hour": 10.0, "do": _ask},
		{"id": "ours", "goal": "Ask the little one", "sub": "It's on the last post, where you hung it.", "at": "ourmoon", "verb": "Ask it", "do": _ours},
		{"id": "go", "goal": "See to Room 2", "sub": "It's bright around the edges.", "at": "door2", "verb": "Go in", "cart": true, "do": enter}]


func evening() -> Array:
	return [
		{"id": "dark", "goal": "Go to the little moon", "sub": "It's very dark. It's the first time that anybody's noticed how much.", "at": "ourmoon", "verb": "Sit with it", "hour": 20.8, "do": _dark},
		{"id": "stars", "goal": "Find seven stars", "sub": "They've come down to see what's going on.", "start": _loose, "live": func(dt: float) -> bool: return _stars != null and _stars.tick(dt), "bot": func() -> Vector3: return _stars.nearest() if _stars else g.you.position, "arrow": func() -> Vector3: return (_stars.nearest() if _stars else g.you.position) + Vector3(0, 1.8, 0), "do": _found},
		{"id": "up", "goal": "Let the little moon go", "sub": "Everybody's come to hold the string.", "at": "ourmoon", "verb": "Let go", "do": _up},
		{"id": "night", "goal": "Go to bed", "at": "yourbed", "verb": "Go to sleep", "do": sleep},
		{"id": "bye", "goal": "See The Full Moon off", "at": "@The Full Moon", "cart": true, "do": _bye}]


func guests(step: String) -> Dictionary:
	match step:
		"meet": return {"The Full Moon": [51.6, 12.6, 60, 0.95]}
		"ask", "ours": return {"The Full Moon": [51.6, 12.6, 60, 0.95], "Otis": [58.2, 21.0, 20]}
		"stars", "dark": return {"Gil": [86.8, 38.4, 60], "Lou": [90.0, 36.0, 60]}
		"up": return {"Gil": [86.8, 38.4, 60], "Lou": [90.0, 35.6, 60], "Doris": [87.6, 36.0, 60], "Otis": [85.6, 40.0, 60], "Dr. Lindqvist": [88.4, 40.6, 60], "Pim": [89.0, 34.4, 60]}
		"bye": return {"The Full Moon": [54.0, 21.4, 30, 1.0]}
	return {}


func dress(step: String) -> void:
	_moonlight(0.1 if step in ["dark", "stars", "up"] else 1.0)
	if step in ["meet", "ask"]:
		put("plant", 53.0, 13.6, 40, {}, {"id": "behind", "name": "A potted plant", "s": 1.5, "look": "It's in full flower. It's plastic."})
		for i in 5: put("d_star", 53.0 + sin(i * 1.3) * 0.3, 13.6 + cos(i * 1.3) * 0.3, i * 70, {"c": "ffe08a"}, {"s": 0.24}).position.y = 0.9 + (i % 3) * 0.18
	var up := step == "night"
	var n: Node3D = s.town.p.things["ourmoon"].node if s.town.p.things.has("ourmoon") else null
	if n: n.position = Vector3(92.0, 1.5, 38.0) if not up else Vector3(92.0, 15.0, 32.0)
	if step == "up":
		for i in 7: put("x_star", 91.0 + sin(i * 0.9) * 1.6, 38.0 + cos(i * 0.9) * 1.6, i * 50, {}, {"s": 0.6}).position.y = 1.4 + (i % 3) * 0.5
	if up:
		s.nights.rabbit()
		for i in 7: put("x_star", 88.0 + i * 1.2, 30.0 + (i % 3) * 2.4, i * 50, {}, {"s": 1.1}).position.y = 12.5 + (i % 4) * 1.3
		put("bulb", 60, 34, 0, {"lc": "dfe6ff", "e": 2.4, "r": 40.0}, {"y": 13.0})


## How much of it there is, on the ground.
func _moonlight(much: float) -> void:
	s.town.p.light["moon"] = much
	if g.place == s.town.p: g.stage.relight()


func says(step: String, who: String) -> Variant:
	if who == "The Full Moon": return "Is anybody looking? Don't look."
	if who == "A Star": return "Fizz."
	if step in ["meet", "ask", "ours", "go"]: return {"Maureen": "It asked for a room at the back. I said, love, there's no back to you.", "Mavis": "I thought it was morning, dear. I've had breakfast twice.", "Bev": "It had two eggs, over easy. It said it felt funny about it.", "Reggie": "Somebody quite spherical has complimented my suit. One hardly knows where to put oneself.",
		"Gil": "I sold it a ticket to look at the pillow. It said, \"Oh, I've SEEN that. I didn't like to say.\"", "Walt": "The gutters are all full of moths.", "Pim": "It let me hold its hat."}.get(who)
	if step in ["dark", "stars"]: return {"Gil": "I can't see my sign. I don't know what I'm the owner of.", "Lou": "Twenty years of night patrol. I never knew how much of it was somebody else's doing.", "Flo": "I'm walking by feel. I've met a cow.", "Bev": "I've put the neon on, hon, and the oven door open. It's not the same.", "Mavis": "Is that you, dear? Is that me?"}.get(who)
	return null


func _meet(_id: String) -> void:
	await g.talk(["It's behind the potted plant. The plant's in full flower. It wasn't, yesterday.", ["The Full Moon", "Are they looking?"], ["You", "Who?"], ["The Full Moon", "Everybody. They do. I come out, and they all go \"oh, look\". And I've only just got up. I've got a crease down one side."],
		["The Full Moon", "I'm on every night, and I don't mind that. It's a steady job. It's just that I've never once been in. I don't know what goes on in the evenings. I see the windows lit up, and I go by."], ["You", "Mostly people sit down."], ["The Full Moon", "With each other?"]])
	await g.talk([["The Full Moon", "I share a place. With the Sun. It's a lovely place. We've been in it for four billion years."], ["The Full Moon", "We haven't actually met."]])


func _ask(id: String) -> void:
	var last := last_of("ask")
	await g.talk({"@Otis": [["Otis", "Nights? I've only just come off nights."], ["Otis", "...I could do the hours. I couldn't do the height. I get funny on the second step."]],
		"@Dr. Lindqvist": [["Dr. Lindqvist", "I have calculated what is needed. It must be round. It must hang. It must have experience."], ["Dr. Lindqvist", "I am only one of these, after lunch."]],
		"@Lou": [["Lou", "I can hold a flashlight up. I did it all of August, for a bat."], ["Lou", "Hang on. Haven't we got one? On my fence? About so big?"]]}[id])
	if last: await g.talk(["Everybody looks down the road. There's a very small light at the end of it, trying to look like a bigger one."])


func _ours(_id: String) -> void:
	await g.talk(["You tell it. It goes on looking out over the Gap, so as not to have to look at you.", ["The Moon", "The whole sky?"], ["You", "Just for tonight."], ["The Moon", "I do a fence post. I'm good at the fence post. I know where the edges are."], ["The Moon", "The big one does the sea. I did a puddle, once. It was a nice puddle."]])
	var i := await g.ask("The Moon", "What if nobody can see me?", ["\"Then it'll be a night with stars in.\"", "\"They saw you from Nebraska.\"", "\"I'll see you.\""])
	await g.talk([["The Moon", ["...I hadn't thought about the stars. Would they be there? Do they come?", "They did, didn't they? They waved.", "All night? You'd have to stay up."][i]], ["The Moon", "Come and get me when it's dark. I'll have a think. I'm not promising. I'm only thinking."]])


# ---------------------------------------------------------------- the dream

func visit() -> Array:
	return [
		{"id": "hello", "goal": "Find The Full Moon", "sub": "Behind the refrigerator.", "at": "@The Full Moon", "do": _hello},
		{"id": "scopes", "goal": "Turn the telescopes around", "sub": "All four. They mean well.", "at": ["scope0", "scope1", "scope2", "scope3"], "verb": "Turn it around", "do": _scope},
		{"id": "notes", "goal": "Read the notes", "sub": "They're all over the house. It's the only way they talk.", "at": ["note0", "note1", "note2", "note3"], "verb": "Read it", "do": _note},
		{"id": "plates", "goal": "Carry the dinners in", "sub": "Two. There's only ever been one.", "at": "stove", "verb": "Dish up", "do": _plates},
		{"id": "sun", "goal": "Catch The Sun before it goes out", "sub": "It's at the front door, looking for its keys.", "at": "@The Sun", "do": _sun},
		{"id": "sit", "goal": "Fetch The Full Moon", "sub": "It says it isn't hungry.", "at": "@The Full Moon", "do": _sit}]


func build() -> void:
	dreamland(68, 52, "3a4a5a", 4, "8088c0", 0.46, {"bg": Color("0a0a22"), "sun": Color("b8c0ff"), "se": 0.55, "rot": Vector3(-44, 34, 0), "sat": 1.12}, "moon", 16.0)
	p.spots = {"in": Vector3(34, 0, 46)}
	p.ground(22, 17, 24, 18, Color("c8b890"), 5)
	p.ground(0, 0, 14, 52, Color("e0a860"), 4)
	for i in 5: add("x_fridge", 24.0 + i * 4.6, 16.0, 0, {}, {"solid": true, "id": "fridge%d" % i, "name": "The refrigerator", "look": ["\"Back at dawn. S.\" \"Back at dusk. M.\" It's the same two notes, a few billion times.", "\"Is this your sock?\" \"No.\" \"It's not mine.\" \"Whose is it?\"", "\"Happy birthday. I didn't know when it was, so I've put one on every day.\"", "\"You left a light on. It was me. Sorry.\"", "\"What's it like, in the day?\" Under that, there's a pressed flower."][i]})
	add("stove", 45.0, 28.0, 270, {}, {"solid": true, "id": "stove", "name": "The oven", "s": 1.4, "look": "It's on low. It's been on low since the oceans."})
	p.things["stove"].reach = 2.2
	add("sink", 45.0, 22.0, 270, {}, {"solid": true, "s": 1.3})
	add("x_table", TABLE.x, TABLE.z, 0, {"n": 0}, {"id": "table", "name": "The table", "solid": true, "s": 1.5, "look": "It's got two chairs. One's worn on the left, and one's worn on the right. They've never been warm at the same time."})
	add("chair", 31.4, 26.0, 90, {"c": "4a5aa0"}, {"s": 1.4}); add("chair", 36.6, 26.0, 270, {"c": "e0803a"}, {"s": 1.4})
	for i in 4:
		add("x_scope", SCOPES[i].x, SCOPES[i].y, rad_to_deg(atan2(34.0 - SCOPES[i].x, 26.0 - SCOPES[i].y)), {"n": 0}, {"id": "scope%d" % i, "name": "A telescope", "solid": true, "s": 1.2, "look": "It's looking at The Full Moon. It hasn't blinked."})
		p.things["scope%d" % i].reach = 2.4
		add("x_note", NOTES[i].x, NOTES[i].y, 30, {"n": i}, {"id": "note%d" % i, "name": "A note", "s": 1.5})
	add("d_giantlamp", 60.0, 10.0, 0, {}, {"s": 0.6, "solid": true}); add("couch", 54.0, 43.0, 200, {"c": "4a5aa0"}, {"solid": true, "s": 1.5}); add("rug", 52.0, 40.0, 20, {}, {"s": 2.0})
	add("d_homedoor", 7.0, 26.0, 90, {}, {"s": 1.4, "solid": true}); add("coatrack", 7.0, 31.0, 0, {}, {"solid": true, "s": 1.4}); add("d_sun", -9.0, 4.0, 60, {}, {}).position.y = 5.0
	for i in 34: add("d_star", fmod(i * 17.7, 66.0) + 1.0, fmod(i * 11.3, 50.0) + 1.0, i * 40, {"c": ["ffe08a", "c0d8ff", "ffd0f0"][i % 3], "s": 0.6}, {}).position.y = 8.0 + fmod(i * 3.7, 6.0)
	for i in 4: add("d_moth", [20.0, 40.0, 52.0, 28.0][i], [38.0, 36.0, 20.0, 9.0][i], i * 80, {}, {"s": 0.45}).position.y = 3.6 + (i % 2)
	me("The Full Moon", 52.0, 14.0, 300, 1.25, {})
	me("The Sun", 11.0, 28.0, 60, 1.25, {})
	bed(24.0, 40.0, 0, "4a5aa0")
	p.things["note1"].at = Vector3(NOTES[1].x, 0, NOTES[1].y)
	lines = {"@The Full Moon": [[["The Full Moon", "Is it me they're looking at? Or have I got something behind me?"]]], "@The Sun": [[["The Sun", "Keys, thermos, hat. Keys. Where did I... I'm late. I can't be late, there'd be no morning."]]], "bed": ["A single. It's always made. Whoever's just got up has made it for whoever's coming in."]}
	fixes = {"@The Full Moon": {"iron": [["The Full Moon", "Ooh. Not the craters. I'm fond of the craters."]], "duster": [["The Full Moon", "It's been fifty years since anybody walked on that bit. Go on."]]}, "@The Sun": {"spray": ["Tsss.", ["The Sun", "Ha! Try harder!"]]},
		"stove": {"spray": ["You give it a wipe. Somebody's written \"thank you\" in the grease. It's faded. You go around it."]}}


func put_right(id: String) -> void:
	if id.begins_with("scopes:"):
		var k := id.get_slice(":", 1)
		swap(k, "x_scope", {"n": 1})
		if node(k): node(k).rotation.y += PI
	if id.begins_with("notes:"): gone(id.get_slice(":", 1))
	match id:
		"hello": me("The Full Moon", 41.0, 32.0, 30, 1.25, {})
		"plates": swap("table", "x_table", {"n": 1})
		"sun": me("The Sun", 37.2, 26.0, 280, 1.25, {})
		"sit":
			me("The Full Moon", 30.8, 26.0, 80, 1.25, {"n": 1})
			me("The Sun", 37.2, 26.0, 280, 1.25, {})


func tick(dt: float) -> void:
	_t += dt
	var n := node("@The Full Moon")
	if n and g.busy == 0: n.position.y = 0.1 + absf(sin(_t * 1.1)) * 0.12
	n = node("@The Sun")
	if n and g.busy == 0 and not s.past("x_moon_sun"): n.position.x = 11.0 + sin(_t * 1.6) * 0.7


func _hello(_id: String) -> void:
	await g.talk(["It's a kitchen, at the time of night when it's nobody's turn. There are telescopes in it.", ["The Full Moon", "They've found me. I only came down for a glass of milk."], ["You", "What do they want?"], ["The Full Moon", "Nothing! They just look! They write it down! \"There it is.\" I know I'm here!"], ["You", "I could turn them around."], ["The Full Moon", "...Around to where?"]])
	put_right("hello")


func _scope(id: String) -> void:
	var last := last_of("scopes")
	Sound.play("creak", -8.0, 1.2)
	put_right("scopes:" + id)
	await g.talk({"scope0": ["You turn it around. It looks at the other half of the sky for the first time. It makes a small whirring noise.", "\"There's loads of it,\" somebody writes down."], "scope1": ["This one ends up pointing at a hedge. It's thrilled. It's got a nest in it."],
		"scope2": ["You turn it to the window. There's a woman across the way, practicing the trombone. She plays to it."], "scope3": ["%s doesn't want to." % ("The last one" if last else "This one"), "You put your sleeve over the end, and you wait, and you walk it around like a horse.", "It sees the Earth. It goes very quiet."]}[id])
	if last: await g.talk([["The Full Moon", "Nobody's looking."], ["The Full Moon", "Nobody's looking! I could do anything!"], "It thinks about it.", ["The Full Moon", "I'd quite like to read the mail."]])


func _note(id: String) -> void:
	var last := last_of("notes")
	Sound.play("paper")
	put_right("notes:" + id)
	await g.talk({"note0": ["\"Dinner's in the oven. It was very hot. I hope that's right. S.\"", "\"It was perfect. I had it cold. That's how I like it. M.\""], "note1": ["\"I watered the plants. S.\"", "\"I told them a story. M.\""],
		"note2": ["\"There was a dog today who lay down in the exact patch that I was making. All afternoon. I didn't dare move. S.\"", "\"I had one who sang to me. M.\""], "note3": ["This one's older. It's gone soft at the folds.", "\"I came home early once. I got as far as the hill. You were just going. You looked so nice that I didn't like to shout. S.\"", "There isn't an answer. There's a place at the bottom where somebody's started to write one, a great many times."]}[id])
	if last: await g.talk([["The Full Moon", "Was that on the floor? How long's it been... I thought it was from the electric company."], ["The Full Moon", "They got as far as the hill?"], ["You", "Who's got the next shift?"], ["The Full Moon", "They'll be going out about now. They're always going out about now."], ["You", "Not on an empty stomach."]])


func _plates(_id: String) -> void:
	await g.talk(["There's one dinner in the oven. You look at it. You get another plate down.", "It's not hard to make it into two. It's as if it's been hoping."])
	await g.play(Small2.Balance.new({"head": "Dinner for two", "n": 6}))
	put_right("plates")
	Sound.play("ding")
	await g.talk(["You put one here, and one there. You light the candle. You have to blow on it, to get it to stop being shy."])


func _sun(_id: String) -> void:
	await g.talk([["The Sun", "Can't stop! Can't stop! Somebody's got to do breakfast time!"], ["You", "Dinner's ready."], ["The Sun", "I've had my... no, I haven't. I've never had it. I just cook it."], ["You", "The Moon's in."], ["The Sun", "In where?"], ["You", "In the kitchen."]])
	Sound.play("chime")
	await g.talk(["The Sun stops. It's never done that. All down the hall, every shadow that was on the move goes \"oh!\", and sits.", ["The Sun", "...now? In there now?"], ["The Sun", "Have I got anything on my face?"], ["You", "Spots."], ["The Sun", "They're supposed to be there. How long have I got?"], ["You", "Four minutes. You could say it was an eclipse."]])
	put_right("sun")


func _sit(_id: String) -> void:
	await g.talk([["The Full Moon", "I'm not hungry."], ["You", "It isn't about that."], ["The Full Moon", "What if we've got nothing to say? We've got such a nice door."], ["You", "Start with the dog."]])
	put_right("sit")
	g.cam(TABLE + Vector3(-0.9, 0, -0.9), 13.0)
	Sound.play("whale", -14.0, 1.5)
	await g.talk(["It pulls out the chair that's worn on the left.", ["The Sun", "Hello."], ["The Full Moon", "Hello."], ["The Sun", "You're a lot bigger up close."], ["The Full Moon", "So are you."], "Everybody, everywhere, in the middle of what they were doing, looks up. The birds stop. Somebody pulls over.", "They think that it's gone dark. It hasn't. It's just that it's all in here.",
		["The Full Moon", "Tell me about the dog."], ["The Sun", "Oh, he was brown..."]])
	await g.wait(1.2)
	await g.talk(["It's four minutes. It's the longest four minutes that there's ever been. They have seconds.", ["The Sun", "I've got to..."], ["The Full Moon", "I know. Go on. You'll miss the milkman."], ["The Sun", "Same time next... when's the next one?"], ["The Full Moon", "August."], ["The Sun", "I'll do a pie."]])
	g.cam_back()


# ---------------------------------------------------------------- the evening

func _little() -> Node3D: return s.town.p.things["ourmoon"].node if s.town.p and s.town.p.things.has("ourmoon") else null


func _dark(_id: String) -> void:
	await g.talk(["You feel your way along the fence. It's so dark that you can hear people being careful.", ["The Moon", "It's a lot, isn't it? When there's nobody doing it."], ["The Moon", "I had a look. It goes right over. It goes down behind. I'd be on my own up there."], ["You", "You wouldn't. There's stars."], ["The Moon", "Where?"],
		"You both look. There isn't one.", "Something small and bright runs across the road with its hands over its mouth. It's giggling.", ["You", "...Oh, for goodness' sake."]])


func _loose() -> void:
	if _stars and not _stars.left.is_empty() and is_instance_valid(_stars.left[0][0]): return
	_stars = Chase.on(g, "Find seven stars", STARS, func(i: int, at_: Vector3) -> Node3D:
		var n := s.town.add("x_star", at_.x, at_.z, i * 50, {}, {"s": 1.1})
		n.set_meta("always", true)
		return n,
		["Got one. It's warm. It's like holding a yawn.", "It says is it time already.", "This one had got into the ice machine. It's got a cube.", "It wanted to see what a door does.", "It was only reading the newspaper. It's in it.", "It says to tell its mother that it was with the others.", "Seven. They're all holding hands. They've gone very good."], 4.4)


func _found(_id: String) -> void: await g.talk(["They're too bright to look at, and too pleased with themselves to tell off.", "You walk them back down the road in a line, like ducks. People come out on their steps to see by them."])


func _up(_id: String) -> void:
	await g.talk([["The Moon", "Are they coming up too? All of them?"], ["The Moon", "...All right. All right. Has somebody got the string?"], "There's a good deal of string. Doris has brought hers, and Lou's got a rope. Gil's got the other end, and he isn't letting anybody else have it.", ["Gil", "I've done this before. You've got to let them."], ["You", "After three?"], ["The Moon", "After you."]])
	var n := _little()
	g.cam(Vector3(86, 6, 34), 34.0)
	Sound.play("chime")
	if n:
		var t := n.create_tween()
		t.tween_property(n, "position", Vector3(92.0, 15.0, 32.0), 5.0 if g.robot == null else 0.01).set_trans(Tween.TRANS_SINE)
	var brighter := g.create_tween()
	brighter.tween_method(_moonlight, 0.1, 1.0, 5.0)
	await g.wait(2.6)
	await g.talk(["It goes up past the fence. It goes up past the top of the sign, and it stops there, and looks down, and you can see it wish that it hadn't.", "Then the stars go by it, all seven, on their way to work. The last one takes its hand."])
	await g.wait(1.6)
	Sound.play("win", -4.0)
	await g.talk(["It isn't very big. It's about the size of a dinner plate. It does the lot, and the road, and the pool. It does Maureen's window.", "It's exactly enough.", ["Lou", "Well, I'll be. You could read by that."], ["Pim", "I AM reading by that!"], ["Gil", "That's ours, that is."]])
	g.cam_back()


func found() -> Array: return ["Your bed's been made again. The corners are different. It's somebody else's corners.", "There's another rabbit. This one's got a very small moon on its head. It's a sugar cube.", ["You", "Hello?"], "Somebody in the lobby starts whistling. They aren't very good at whistling."]


func _bye(_id: String) -> void:
	await g.talk([["The Full Moon", "I stayed in. I sat on the edge of the bath, and I listened to the pipes. Somebody next door was brushing their teeth. It was marvelous."], ["The Full Moon", "Then I looked out of the window. And there was one. A little one. And I said it out loud. I said..."], ["You", "\"Oh, look.\""], ["The Full Moon", "\"Oh, LOOK.\""],
		["The Full Moon", "They're not after anything, are they? When they say it. I always thought that I had something on my chin."]])
	g.give("globe_moon")
	g.tip(28.0)
	await g.talk([["The Full Moon", "There's somebody else who goes around. We share a few weeks. Tall. Doesn't say much. Everybody's always so pleased when they've gone."], ["The Full Moon", "I don't think they know that you can hear that."], ["The Full Moon", "I've written them your address. I put it on a window. They'll see it."]])
	await s.nights.finish()
