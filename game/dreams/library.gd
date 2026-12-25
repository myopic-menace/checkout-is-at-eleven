class_name Library
extends Dream
## Room 2 again. Vera's asleep in the Library Cliffs, and somebody's reading.

var _t := 0.0
var _look := 0.0 # where it is between one page and the next
var _said := ""
var _beam: SpotLight3D
var _flock: Array = []
var _landing := false # they've seen there's room
var _landed := 0.0
var _clapping := false
const DESK := Vector3(22, 0, 21)


func _init() -> void:
	key = "library"
	room = 2
	guest = "Vera"
	called = "The Library Cliffs"


func steps() -> Array:
	return [
		{"id": "vera", "goal": "Find Vera", "sub": "She's under the biggest lamp she could find. She's chewing a pencil.", "at": "@Vera", "do": _vera},
		{"id": "pages", "goal": "Find the loose chapters", "sub": "One, two and nine. They've gone for a walk.", "at": ["page0", "page1", "page2"], "verb": "Pick it up", "do": _page},
		{"id": "hush", "goal": "Get to the desk", "sub": "When The Librarian looks up, stand still.", "start": _begin, "live": _hush, "bot": func() -> Vector3: return DESK, "arrow": func() -> Vector3: return DESK + Vector3(0, 2.6, 0), "do": _made_it},
		{"id": "ask", "goal": "Ask The Librarian", "sub": "Quietly.", "at": "@The Librarian", "do": _ask},
		{"id": "gap", "goal": "Put the book back", "sub": "There's a gap on a shelf, just that wide.", "at": "gap", "verb": "Put it back", "do": _gap},
		{"id": "bed", "goal": "Make the bed", "sub": "It's a big book. It's open. It's got a pillow in it.", "at": "bed", "verb": "Make it", "do": _bed}]


func build() -> void:
	dreamland(98, 66, "8a6248", 12, "8a7aa8", 0.42, {"bg": Color("122640"), "sun": Color("ffb070"), "se": 0.85, "rot": Vector3(-28, 62, 0), "sat": 1.12}, "library", 17.0)
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 1}], ["bush", {}]]
	p.spots = {"in": Vector3(86, 0, 56)}
	for i in 60: p.raise(int(88 - i * 1.15), int(55 - i * 0.55 + sin(i * 0.3) * 3.0), 3, 3, 0.02, Color("b08a60"), 12) # the way through
	p.mound(22, 18, 12.0, 0.3, Color("7a3a3a"), 4)
	for i in 6: # the back of the valley
		add("d_bookcliff", 9.0 + i * 16.0, 5.0 + (i % 2) * 2.0, 0, {"w": 16.0, "h": [15.0, 19.0, 13.0, 17.0, 14.0, 18.0][i], "n": i}, {"solid": true})
	for q: Array in [[48, 24, 13, 7.0], [72, 27, 15, 8.0], [30, 42, 12, 6.0], [56, 46, 12, 6.4], [8, 34, 10, 7.0]]:
		add("d_bookcliff", q[0], q[1], 0, {"w": float(q[2]), "h": q[3], "n": int(q[0])}, {"solid": true})
	add("d_librarian", 21, 14.4, 30, {}, {"id": "@The Librarian", "name": "The Librarian", "solid": true, "s": 1.0}); p.things["@The Librarian"].reach = 6.4
	add("d_returns", 24.4, 18.6, 0, {}, {"id": "desk", "name": "The desk", "solid": true, "look": "Three books and a bell. The bell's been told not to. The top one's called SITTING DOWN: A BEGINNER'S GUIDE. It's out to somebody called C. There's a pencil in it, to keep the place. It's at page two."})
	who("Vera", 78.0, 50.0, 30)
	add("table", 75.8, 48.6, 0, {}, {"solid": true}); add("d_booktower", 80.6, 47.6, 0, {"n": 1}, {"solid": true}); add("d_booktower", 73.0, 51.0, 20, {"n": 4}, {"solid": true})
	add("d_bigchair", 88, 40, 200, {}, {"solid": true, "s": 0.6})
	for i in 3: add("d_page", [64.0, 40.0, 88.0][i], [38.4, 56.0, 31.0][i], 0, {}, {"id": "page%d" % i, "name": "A chapter", "free": true, "s": 1.4})
	for q: Array in [[13.0, 7.0, 1.3], [51.0, 26.0, 0.9], [76.0, 29.0, 1.05], [27.0, 43.9, 0.76], [58.6, 47.9, 0.8], [61.0, 9.0, 1.3]]: add("d_ladder", q[0], q[1], 0, {}, {"solid": true, "s": q[2]}) # each against a shelf
	for i in 12: if not i in [0, 5, 9, 10, 11]: add("d_booktower", 8.0 + fmod(i * 31.7, 84.0), [58.0, 33.0, 60.0, 10.4][i % 4] + fmod(i * 1.3, 2.0), i * 40, {"n": i}, {"solid": true, "s": 0.8 + (i % 3) * 0.3})
	for i in 7: add("lamppost", [92, 66, 50, 34, 14, 58, 82][i], [60, 52, 36, 32, 52, 14, 20][i], 0, {}, {"solid": true})
	add("d_ajar", 45.0, 24.8, 0, {"c": "ffd890"}, {"id": "gap", "name": "A gap in the shelf", "s": 0.5, "free": true, "y": 1.2}); p.things["gap"].reach = 2.6; p.things["gap"].at = Vector3(45.0, 0, 26.6)
	node("gap").position.y = 0.62
	_flock = []
	for i in 16: _flock.append(add("d_book", 50, 30, 0, {"c": ["8a2a30", "2a5a5c", "b8863a", "3a4a7a"][i % 4]}, {"s": 1.0 + (i % 3) * 0.5}))
	_beam = SpotLight3D.new()
	_beam.spot_angle = 16.0
	_beam.spot_range = 60.0
	_beam.light_color = Color("fff0b0")
	_beam.light_energy = 0.0
	p.add_child(_beam)
	bed(30.6, 24.4, 90, "7a3038", true)
	sock(93.4, 24.0)
	_said = ""
	lines = {"@Vera": [[["Vera", "Don't talk to me, I'm nearly having an idea."]]], "@The Librarian": [[["The Librarian", "Shh."]], [["The Librarian", "Shh?"]]], "gap": ["There's a gap on the shelf. It's about one book wide. It's been dusted around."]}
	fixes = {"@The Librarian": {"vacuum": [["The Librarian", "SHHHHHHHH."], "You've never been shushed that hard. Your hair's moved."], "duster": [["The Librarian", "Ah. AH. Ah... (it doesn't sneeze. It's had a lot of practice.)"]]}, "@Vera": {"iron": [["Vera", "Do the draft. No. Don't. It's meant to be rough. It's CALLED a rough draft."]]}}


func after(id: String) -> void:
	if id == "library_gap":
		node("bed").visible = true
		gone("gap")
	if id.begins_with("library_pages:"): gone(id.get_slice(":", 1))


func tick(dt: float) -> void:
	_t += dt
	for i in _flock.size(): # they go round in a long line, like starlings
		var k := _t * 0.16 - i * 0.075
		var at_ := Vector3(48 + cos(k) * 30.0, 13.0 + sin(k * 2.0 + i * 0.2) * 3.0, 28 + sin(k) * 17.0)
		_flock[i].rotation = Vector3(0, atan2(at_.x - _flock[i].position.x, at_.z - _flock[i].position.z), sin(_t * 7.0 + i) * 0.3)
		_flock[i].position = at_ if _landed <= 0.0 else at_.lerp(_perch(i), smoothstep(0.0, 1.0, clampf(_landed * 1.7 - i * 0.045, 0.0, 1.0)))
		if _landed > 0.0: # and they fold up, to fit
			var shut := clampf(_landed * 1.7 - i * 0.045, 0.0, 1.0)
			_flock[i].rotation = _flock[i].rotation.lerp(Vector3.ZERO, shut)
			_flock[i].scale = Vector3.ONE * lerpf(1.0, 0.34, shut) * Vector3(1.0 - shut * 0.45, 1.0, 1.0)
		if _clapping: # up on their ends, and flapping
			_flock[i].position.y += absf(sin(_t * 9.0 + i * 1.7)) * 1.5
			_flock[i].scale = Vector3(0.3 + absf(sin(_t * 9.0 + i * 1.7)) * 0.7, 0.8, 0.8)
	if node("@The Librarian"): node("@The Librarian").rotation.z = sin(_t * 12.0) * 0.07 if _clapping else 0.0
	if _landing or s.past("library_gap"): _landed = minf(1.0, _landed + dt * (0.24 if _landing else 10.0))
	if s.now.get("id", "") != "library_hush": _beam.light_energy = move_toward(_beam.light_energy, 0.0, dt * 20.0)


## Where they come down: along the top of the shelf with the gap in it, and scooted over.
func _perch(i: int) -> Vector3: return Vector3(42.6 + i * 0.72, 7.05, 24.6 if i % 2 else 24.2)


func _begin() -> void:
	_look = 0.0
	_said = ""


## Reading, then a page turning, then it looks up.
func _hush(dt: float) -> bool:
	var far := (you() * Vector3(1, 0, 1)).distance_to(DESK)
	if far < 3.0: return true
	if far > 46.0:
		_beam.light_energy = 0.0
		return false
	_look = fmod(_look + dt, 6.4 if not Settings.easy else 7.4)
	var calm := 6.4 - 2.4 if not Settings.easy else 7.4 - 2.0
	var now_ := "read" if _look < calm - 0.9 else "turn" if _look < calm else "look"
	if now_ != _said:
		_said = now_
		g.ui.goal("Get to the desk", {"read": "It's reading. Go.", "turn": "It's turning the page...", "look": "It's looking. Don't move."}[now_])
		if now_ == "turn": Sound.play("paper", 0.0, 0.7)
		if now_ == "look": Sound.play("ding", -10.0, 0.6)
	_beam.position = Vector3(21, 8.0, 15.4)
	_beam.look_at(you() + Vector3(0, 0.8, 0))
	_beam.light_energy = move_toward(_beam.light_energy, 26.0 if now_ == "look" else 0.0, dt * 120.0)
	if now_ == "look" and _look > calm + 0.35 and g.you.speed > 0.6 and g.robot == null: _caught()
	return false


func _caught() -> void:
	_look = 0.0
	_said = ""
	g.busy += 1
	Sound.play("whoosh", 0.0, 0.7)
	g.stage.shake = 0.6
	g.bark(Fresh.of(["SHHHHHH.", "Some of us are READING.", "The lamp tuts. It tuts for quite a long time.", "You've been returned. You weren't even overdue."]))
	var back := (you() * Vector3(1, 0, 1) - DESK).normalized() * 9.0
	await g.leap(p.nearest_free(you() * Vector3(1, 0, 1) + back), 2.0, 0.7)
	g.busy -= 1


func _vera(_id: String) -> void:
	g.cam(Vector3(40, 4, 20), 52.0)
	await g.talk(["Room 2 had one paperback in the drawer.", "It's had the whole night to think about it. There are cliffs now, all shelves, right up to where the sky starts, and a river of books going around at the top like starlings."])
	g.cam_back()
	await g.talk([["Vera", "Don't touch anything! It's all in order! I don't know what order!"], ["You", "Is this your book?"], ["Vera", "It's all THE book. I've done the beginning four hundred times. That's those. I've done the middle. That's the cliff with the damp."], ["Vera", "There's just a gap where the end goes. She's walking, and it's night, and somebody's waiting up for her. And I can't get her there."],
		["You", "Where's the rest of it?"], ["Vera", "It blew about. One, two and nine. And you'll have to ask at the desk, for endings. They're kept behind the desk."], ["Vera", "Mind The Librarian. It doesn't like it when you... anything."]])


func _page(id: String) -> void:
	Sound.play("paper")
	await g.talk({"page0": ["Chapter one. \"It was a perfectly ordinary night, except for the size of it.\""], "page1": ["Chapter two. \"They'd said eleven. They hadn't said which.\"", "Somebody's written GOOD in the margin, and somebody else has written IS IT?"], "page2": ["Chapter nine. It's just footprints. They go off the bottom of the page.", "They're very far apart."]}[id])


func _made_it(_id: String) -> void:
	_beam.light_energy = 0.0
	Sound.play("ding", -4.0)
	await g.talk(["You've got to the desk. You've got one hand on it. You haven't breathed since the ladder.", ["The Librarian", "..."], ["The Librarian", "(very, very quietly) Yes?"]])


func _ask(_id: String) -> void:
	g.cam(Vector3(22, 5, 17), 17.0)
	await g.talk([["You", "(quietly) I need an ending, please."], ["The Librarian", "(quietly) For whom?"], ["You", "Vera. Room 2."], ["The Librarian", "(quietly) She's been in before. She always takes one out, and she always brings it back. Unread."]])
	var i := await g.ask("The Librarian", "(quietly) What sort of an ending?", ["A happy one.", "One where she gets there.", "What have you got that's short?", "A LOUD one."])
	if i == 3: Sound.play("cheer", -10.0)
	await g.talk([["The Librarian", ["(quietly) They're all out. They're always all out. People hang on to them.", "(quietly) Ah. The oldest kind. We only have the one copy.", "(quietly) \"She got there.\" That's the whole of it. It's a classic.", "(quietly) ...Oh, go on, then. Nobody's looking. I'm the one who looks."][i]],
		"It goes along the shelf with one finger of light. It stops. It takes a book down, and it blows on it.", "It's thin. It's got no name on the front. It's a bit warm.", ["You", "When's it due back?"], ["The Librarian", "(quietly) That's the thing. It isn't late. It can't be late. Look at the stamp."], "There's a time on the stamp. It says eleven. Next to it, where the date goes, there's nothing at all.", ["The Librarian", "(quietly) Somebody else took out the other copy. A good while ago. Large feet."]])
	G.flags["library_asked"] = i
	g.cam_back()


func _gap(_id: String) -> void:
	Sound.play("lock")
	g.stage.shake = 0.3
	g.cam(Vector3(46, 5, 22), 44.0)
	_landing = true
	await g.talk(["It goes in as if it had been poured.", "All along the cliffs, one after another, the books straighten up. It sounds like a very long animal lying down.", "The ones in the sky come in to land. They fold themselves. They shuffle up to make room."])
	g.cam_back()
	await g.talk([["Vera", "What does it say? No! Don't! ...What does it say?"], ["You", "Should I read you the last line?"], ["Vera", "Just the last one."]])
	var how: int = G.flags.get("library_asked", -1)
	if how == 3: await g.talk(["You clear your throat. You did ask for a LOUD one."])
	await g.talk([["You", "\"AND THE LIGHT WAS STILL ON!\"" if how == 3 else "\"And the light was still on.\""], ["Vera", "..."], ["Vera", "Oh, that's not even... that's just SIX words. I had four HUNDRED pages of WEATHER in there."], ["Vera", "It was only ever about the LIGHT."], ["The Librarian", "Shh."], ["Vera", "(quietly) Sorry."], ["The Librarian", "(quietly) No, no. I was only saying. It's very good."]])
	if how >= 0: await g.talk([["The Librarian", ["(quietly) That WAS a happy one. I had it down under Lamps.", "(quietly) And she did get there. I've peeked.", "(quietly) And it's short. People will be so pleased.", "(quietly) I felt that one in my SPINE."][how]]])
	await _bravo()


## They've got two covers each. It turns out that's what they're for.
func _bravo() -> void:
	Sound.music("")
	g.cam(Vector3(39, 4, 22), 36.0)
	await g.wait(0.5 if g.robot == null else 0.0)
	await g.talk(["Somewhere up on the shelf, one of them shuts itself. Then it opens, and shuts itself again.", "It's a small noise. Clap."])
	Sound.play("cheer", -8.0, 0.8)
	_clapping = true
	await g.talk(["Then they're all at it. Every book in the valley's got two covers, and not one of them has ever been told what they were for.", "The Librarian puts up a finger. It takes a breath. You put your hands over your ears."])
	await g.talk([["The Librarian", "..."], ["The Librarian", "(quietly) Four hundred years I've been wanting to do this."]])
	Sound.play("cheer", 2.0)
	Sound.play("boom", -2.0, 1.3)
	g.stage.shake = 1.0
	await g.talk([["The Librarian", "BRAVO! BRAVO! OH, WELL DONE! ENCORE!"], ["Vera", "..."], ["Vera", "I didn't know you COULD."], ["The Librarian", "(hoarsely) Neither did I. Is it always so TICKLISH?"]])
	_clapping = false
	Sound.music("library")
	g.cam_back()


func _bed(_id: String) -> void:
	await tuck(func() -> void: await s.days.out_of(key))
