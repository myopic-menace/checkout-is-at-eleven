class_name Occasions
extends RefCounted
## What it comes to, between two guests, once it's gone as far as it goes. Once for each two, and it takes a third person.
## Not speaking: they stand back to back and tell you what to tell the other one, and it's up to you what you say.
## Never apart: they teach you the handshake. Sweet on each other: they'd like a table for two, and somebody to wait on it.
## It's kept on the tie, as `big`: which of the three it was.

var b: Between
var _out: Array = [] # the tables

## What {a} wants said, the three ways you might put it, and what {b} has to say to each. The first way is what was said.
const TELL := [
	["Tell {b} I'm not speaking to them.", ["{a} isn't speaking to you.", "{a} says hello.", "{a} says there's something on your back."],
		["Tell {a} I'm not speaking back.", "...Do they? Say hello. Say it's only a small one.", "Where? Where? ...Tell them thank you."]],
	["If {b} wanted {ta}, {b} only had to ask. And now it's too late.", ["It's too late.", "You only had to ask.", "It's yours. There's a bow on it."],
		["I never wanted {ta}. ...I'd have looked after it.", "I could have asked? Well, now I feel silly.", "To keep? ...I'll have to get them something. Don't tell them that."]],
	["Tell {b} I can hear the humming. Through the wall.", ["They can hear the humming.", "They've learned the tune.", "They'd like to know if you do requests."],
		["Good. It's for the wall.", "All of it? There's a bit in the middle I make up. They know that?", "...Ask them what key."]],
	["This is my side of the street. That's {b}'s. Tell {b}.", ["That's your side. This is theirs.", "They've left you the side with the sun on it.", "They don't know where to stand."],
		["Good. Mine's got a drain.", "...It is nice over here. Say there's room. For one foot.", "Me neither! I've been pretending to look at a wall."]],
	["Tell {b} I've had a lovely time without them.", ["They've had a lovely time.", "They saved you a cookie.", "They've had a terrible time."],
		["Say so have I. Say I've had TWO.", "What sort? No. Don't tell me. ...What sort?", "Have they? Oh, good. I mean, oh. You know what I mean."]],
	["Say \"hmph\". Say it just like that.", ["\"Hmph.\"", "\"Hmm!\"", "That was a sneeze."],
		["Say \"HMPH\" back. With a bigger H.", "Hmm? What's that mean, hmm? ...Was it a nice one?", "Bless them. Don't tell them I blessed them."]],
	["Tell {b} it was never about the waffle.", ["It was never about the waffle.", "It was about the waffle.", "There's another waffle."],
		["Then what was it about? ...It was about the waffle.", "I knew it! I'd have gone halves! Nobody said HALVES!", "...Where?"]],
	["Ask {b} if they're sorry yet.", ["Are you sorry yet?", "They're sorry.", "Are you cold?"],
		["Are they? I will if they will. On three.", "They're what? Say it again. Say it slower.", "...A bit. Are they? I've got a spare blanket. Tell them it's not a present."]],
	["Tell {b} I'd only like my mug back.", ["They'd like their mug back.", "They'd like you to have the mug.", "They miss the mug. And whoever's got it."],
		["It's in the wash. It's been in the wash since Tuesday. It's very clean.", "But it's their good one. It says BEST on it.", "...It says BEST on it. I've been drinking out of the other side."]]]

## How it ends, if you did it well: they could hear the whole time.
const HEARD := [
	[["{a}", "They never said that. I can hear them. They're six feet away."], ["You", "..."], ["{b}", "Don't stop now. I'd like to know what I say next."]],
	[["{b}", "I've been listening. {a} never said any of that."], ["You", "..."], ["{a}", "No. It was awfully well put, though. I wish I had."]],
	[["{a}", "Is that what I sound like?"], ["You", "..."], ["{b}", "It's what you sound like when somebody else does it."]]]

const FIRST := [[["{a}", "It's the handshake. It's got eleven parts."], ["{b}", "One of them's a sit down."], ["{a}", "Do it right, all the way through, and you're in."], ["You", "In what?"], ["{b}", "We'll have to have a meeting about that."]],
	["Eleven. You're in. Nobody breathes for a moment, and then everybody does.", ["{a}", "That's three members."], ["{b}", "Now you have to put one on the end. Everybody who gets in puts one on."], ["You", "What did you two put?"], ["{a}", "Teapot."], ["{b}", "The sit down. {a} never stops, all day. That's two seconds. It's my favorite part."]]]
## The twelfth part's yours. After that it gets about: [what it is, how they take it, how it looks when somebody else does it]
const TWELVE := [["A small bow.", "They try it. They get their heads knocked together, and do it again on purpose.", "a small bow"], ["Both elbows.", "They try it. It's like shaking hands with a deckchair. They're delighted.", "both elbows"],
	["Nothing at all. With eyebrows.", "They try it. Nobody moves. The eyebrows go up. A dog across the road gets up and leaves.", "nothing at all, with eyebrows"]]
## And what it's for, between the two of them.
const FOR := [
	[["{a}", "I'd only put my hand up to wave. {b} did something to it."], ["{b}", "It looked like it wanted a second part."]],
	[["{b}", "We do it if one of us has had a bad night. You can't do eleven parts and stay in one."], ["{a}", "I've tried. I got as far as the Drain."]],
	[["{b}", "{a} forgets part nine. Every time."], ["{a}", "{b} waits. That's my favorite part."]]]
## And there it is again. {twelve} is yours.
const CAME_BACK := [
	["Then they go straight on, without looking at each other, and do {twelve}.", ["You", "That's mine."], ["{b}", "That's part twelve. It's traditional."], ["{a}", "It's from the old country, I think."]],
	["And then part twelve. It's {twelve}. They do it better than you do.", ["{a}", "Whoever thought of that one knew what they were about."], ["You", "..."], ["{b}", "They say it was somebody with a cart."]],
	["And then, from the far end of the walk, somebody you've never met does {twelve}, and goes in.", ["{b}", "We don't know who that was."], ["{a}", "We never do, now. Isn't it good?"]]]
## The second time anybody shows you the handshake, you know it. So does everybody.
const AGAIN := [
	[[["{a}", "It's the handshake. It's got eleven parts. You start with..."], "You do the Teapot.", ["{a}", "...Who taught you that?"], ["{b}", "We invented that."], ["{a}", "Do the rest. Slowly. I want to see if it's ours."]],
		["Eleven. It's theirs. It's everybody's.", ["{a}", "So that's five members."], ["{b}", "We're going to need minutes."]]],
	[[["{a}", "We've got a handshake. You won't have..."], "You sit down.", ["{b}", "That's part six. Nobody gets part six on their own."], ["{a}", "All right. From the top. No looking at each other."]],
		["Eleven. A window goes up across the lot, and somebody applauds.", ["{a}", "%s members, now."], ["{b}", "It was going to be a secret club."], ["{a}", "It is. We've all kept it."]]],
	[["Nobody says anything. {a} holds up a hand, in the shape of a goose.", ["You", "The other one."], ["{b}", "They know."]],
		["Eleven. You could do it asleep. Somebody here probably has.", ["{b}", "%s of us. There's nobody left to have a handshake at."], ["{a}", "There's the bus driver."]]]]
const MANY := ["Three", "Five", "Seven", "Nine", "Eleven", "Thirteen", "Fifteen", "A lot of"]

## How the evening ends, at the table.
const LAST := [
	[["{a}", "Same time tomorrow?"], ["{b}", "I was going to say that."], "Neither of them was asking you. You take the tray."],
	[["{a}", "Same time tomorrow?"], ["{b}", "It's booked. There's a list, for the table."], ["{a}", "Who's on it?"], ["{b}", "Us. I put us down for all of it."]],
	[["{b}", "Do you do this for everybody?"], ["You", "..."], ["{a}", "Don't answer that. I'd like it to be the candle."]]]

## What's put down on the table, and what happens to it.
const DISH := [["Soup, and two spoons.", "One very long noodle.", "A grilled cheese, cut crooked."],
	["They both wait for the other one to start. It's cold soup now. They say it's the best they've ever had.", "They each start at an end. They're both being very careful not to notice what's in the middle.", "There's a big half and a small half. They push the big half back and forth until it's in the middle, getting cold."]]
const LIGHT := [["Light the candle.", "Hum something.", "Stand behind the ice machine."],
	["You light it. They both lean in to look at it. It's a perfectly ordinary candle. They look for some time.", "You do the only one you know. It's from the radio, and it's for carpets. They sway.", "You stand behind the ice machine. You can hear them not saying anything. It's a very good one, as they go."]]
const BILL := [["Give it to {a}.", "Give it to {b}.", "Say it's on the motel."],
	["{a} gets to it first. {b} had a hand on it too. Nobody's let go. That'll do for a bill.", "{b} pays, in quarters, slowly, so it takes longer. {a} helps count. They lose their place on purpose.", "They'd like to argue about it, and there's nothing to argue about. They thank you. They leave a tip each, and each says it's from the other."]]
## Every other time. By then they've got ideas of their own about who's looking after who.
const DISH_2 := [["Something with a lid on it.", "Toast.", "The last of the pie."],
	["Nobody lifts the lid. \"Let's not know yet,\" says {a}. They have the crackers, and look at it.", "{a} butters {b}'s. {b} butters {a}'s. It takes twice as long, and it's the wrong amount on both.", "There's one piece, and two forks. They get down to one bite, and stop. It's still there now. You're not to touch it."]]
const ICE := [["Bow, as if it was planned.", "Say it was thunder.", "Bring them some ice."],
	["They clap. The ice machine does it again. It doesn't need encouraging.", "\"Then we'd better stay here till it's over,\" says {b}. There isn't a cloud. Nobody's going to bring that up.", "You put it in a bucket, with a towel over it. There's nothing in there but ice. {a} says it's a very good year."]]
const CHAIR := [["Sit down.", "Take it back inside.", "Put the towel on it."],
	["You've been on your feet since nine. {a} pours. {b} does your napkin. They get all the corners wrong. You don't say a word.", "You take it in. When you come out there's another one. They've both got very straight faces.", "\"It's the towel's night off, too,\" says {a}. When you look around it's been folded into a swan. It isn't a good swan. It's had two people at it."]]


func _init(b_: Between) -> void: b = b_


## Whether both of them are out, and near enough to be in it together.
func _here(q: Dictionary) -> bool:
	var p := b.s.town.p
	if p == null or not is_instance_valid(p) or G.place != "town": return false
	var x: Person = p.folk.get(b.named(q.a))
	var y: Person = p.folk.get(b.named(q.b))
	return x != null and y != null and is_instance_valid(x) and is_instance_valid(y) and x.position.distance_to(y.position) < 5.0


func _mid(q: Dictionary) -> Vector3: return (b.s.town.p.folk[b.named(q.a)].position + b.s.town.p.folk[b.named(q.b)].position) / 2.0


## What it's come to, if it's come to anything and they haven't had it yet.
func due(q: Dictionary) -> String:
	if q.has("big") or not _here(q) or [q.a, q.b].any(func(k: String) -> bool: return k in ["dog", "bag"]): return "" # Biscuit's never not spoken to anybody, and Cal's asleep
	if int(q.warm) <= -3: return "row"
	if int(q.warm) >= 3: return "sweet" if q.sweet else "pals"
	return ""


## True if that was it, for today.
func on(q: Dictionary, k: String) -> bool:
	var what := due(q)
	if what == "": return false
	if what != "row":
		var i := await b.g.ask(b.named(k), "We were just saying, we could do with a third person." if what == "pals" else "You wouldn't be any good at carrying a tray, would you? It's only for two.", ["I've got two hands.", "Not just now."])
		if i == 1:
			await b.g.talk([[b.named(k), "We'll be here. We're always here."]])
			return true
	b.g.cam(_mid(q), 7.0)
	match what:
		"row": await _go_between(q, k)
		"pals": await _shake(q, k)
		"sweet": await _table(q, k)
	b.g.cam_back()
	G.save()
	return true


## How many times you've done one of these before, for anybody. This is one more.
func _times(what: String) -> int:
	var all_: Dictionary = G.flags.get_or_add("occasions", {})
	all_[what] = int(all_.get(what, 0)) + 1
	return all_[what] - 1


func _say(l: Array, a: String, o: String, i := 0) -> Array:
	return l.map(func(x: Variant) -> Variant: return [b.fill(x[0], a, o), b.fill(x[1], a, o, i)] if x is Array else b.fill(x, a, o, i))


func _go_between(q: Dictionary, k: String) -> void:
	var o := b.other(q, k)
	var well := 0
	var times := _times("row")
	await b.g.talk(_say(["They're back to back. There's about six feet in it. You're in the six feet." if times == 0 else ["Back to back again, only it's {a} and {b}. You know where to stand. There's a bit of a dent.", "Six feet, back to back. {a} looks at the sky. {b} looks at a drain. They both look as if they'd like you to start."][times % 2]], k, o))
	for n in 3:
		var from := k if n != 1 else o
		var to := o if n != 1 else k
		var l: Array = Fresh.of(TELL)
		var i := await b.g.ask(b.named(from), b.fill(l[0], from, to, int(q.over)), _say(l[1], from, to, int(q.over)))
		if i > 0: well += 1
		await b.g.talk(_say([["{b}", l[2][i]]], from, to, int(q.over)))
	q["big"] = "row"
	if well < 2:
		await b.g.talk(["You've passed it all on, word for word. That was the trouble with it."])
		b.nudge(q, 1, b.fill("Housekeeping's been carrying messages between {a} and {b}. It's six feet. It wore a groove.", k, o))
		return
	await b.g.talk(_say(Fresh.of(HEARD), k, o))
	for who: String in [k, o]:
		if _here(q): b.s.town.p.folk[b.named(who)].face_to(b.s.town.p.folk[b.named(o if who == k else k)].position)
	await b.g.wait(0.5)
	await b.g.talk(_say(["They've turned around. It's a lot less than six feet, from the front."], k, o))
	b.nudge(q, 2 - int(q.warm), b.fill("Housekeeping told {a} what {b} said, and {b} what {a} said. Nobody had said any of it. It's worked.", k, o))


func _shake(q: Dictionary, k: String) -> void:
	var o := b.other(q, k)
	var times := _times("pals")
	var l: Array = AGAIN[(times - 1) % AGAIN.size()] if times > 0 else FIRST
	var many: String = MANY[mini(times, MANY.size() - 1)]
	await b.g.talk(_say(l[0], k, o))
	await b.g.play(Shake.new({"who": b.named(k), "too": b.named(o), "known": times > 0}))
	Sound.play("good")
	q["big"] = "pals"
	await b.g.talk(_say(l[1], k, o).map(func(x: Variant) -> Variant: return [x[0], x[1].replace("%s", many)] if x is Array else x))
	if not (G.flags.occasions as Dictionary).has("twelve"):
		var i := await b.g.ask("You", "What goes on the end?", TWELVE.map(func(x: Array) -> String: return x[0]))
		G.flags.occasions["twelve"] = i
		await b.g.talk(_say([TWELVE[i][1], ["{b}", "Part twelve. That's in for good, now. We don't have any way of taking them out."]], k, o))
	else: await b.g.talk(_mine(CAME_BACK[(times - 1) % CAME_BACK.size()] + FOR[(times - 1) % FOR.size()], k, o))
	b.nudge(q, 1, b.fill("{a} and {b} have let housekeeping into the club. There's still a waiting list. It's the goose.", k, o))
	b.g.tip(3.0)


## With whatever it was that you put on the end.
func _mine(l: Array, a: String, o: String) -> Array:
	var it: String = TWELVE[int(G.flags.occasions.twelve)][2]
	return _say(l, a, o).map(func(x: Variant) -> Variant: return [x[0], x[1].replace("{twelve}", it)] if x is Array else x.replace("{twelve}", it))


func _table(q: Dictionary, k: String) -> void:
	var o := b.other(q, k)
	q["big"] = "sweet"
	dress()
	Sound.play("item")
	var times := _times("sweet")
	await b.g.talk(_say(["It's the same table. You keep it behind the ice machine, now. You know which leg to fold the napkin under." if times > 0 else "You find a table. You find a cloth, or a pillowcase. You've got a towel over one arm. You've always got a towel over one arm."], k, o))
	var head := ["What's on the tray?", "It's gone quiet. It's a nice quiet, but it's quiet.", "They both ask for the check, at the same time."]
	var three := [DISH, LIGHT, BILL]
	if times % 2 == 1:
		head = [head[0], "The ice machine drops its ice, all at once. Everybody jumps.", "There's a third chair at the table. There wasn't before."]
		three = [DISH_2, ICE, CHAIR]
	for n in 3:
		var i := await b.g.ask("You", head[n], _say(three[n][0], k, o))
		if three[n] == LIGHT and i == 0: Sound.play("pop")
		await b.g.talk(_say([three[n][1][i]], k, o))
	await b.g.talk(_say(LAST[times % LAST.size()], k, o))
	b.nudge(q, 1, b.fill("{a} and {b} had a table for two, outside, in this weather. It's still there. So were they, till four.", k, o))
	b.g.tip(4.0)


## What's said once it's all been done: which is mostly done, and not said.
func since(q: Dictionary, k: String) -> Array:
	if q.get("big", "") != b.kind(q): return []
	if q.big == "pals" and int(q.over) % 3 == 2 and G.flags.get("occasions", {}).has("twelve"): return _mine(["{a} sees you coming, and puts down everything they've got. It's {twelve}.", ["{a}", "You don't have to do it back. ...You do, though."]], k, b.other(q, k))
	return _say({"row": [], "pals": [["{a}", "Teapot."], ["You", "Goose."], "It saves a lot of talking."] if int(q.over) % 2 else ["You sit down. {a} sits down. You both get up. That's all been said, then."],
		"sweet": [["{a}", "We've kept the table. We can't agree whose turn it is to move it."]] if int(q.over) % 2 else [["{a}", "There's a third cup out, if you're passing. You've usually got a towel."]]}[q.big], k, b.other(q, k))


## The table stays out as long as they do.
func dress() -> void:
	for n: Variant in _out: if is_instance_valid(n): n.queue_free()
	_out = []
	for q: Dictionary in b.all():
		if q.get("big", "") != "sweet" or int(q.warm) < 1 or not _here(q): continue
		var m := Kit.prop("f_two", {})
		b.s.town.p.add_child(m)
		m.position = _mid(q)
		_out.append(m)


func notes(q: Dictionary) -> Array:
	var what := due(q)
	return [] if what == "" else [[b.fill({"row": "{a} and {b} need somebody to stand in the middle", "pals": "{a} and {b} need a third person, for something", "sweet": "{a} and {b} would like a table for two"}[what], q.a, q.b), false, "at:@" + b.named(q.a)]]


## The handshake. Eleven parts. They tell you which way, the first time each one comes up, and after that it's just the name of it.
class Shake extends Mini:
	const PARTS := [["Teapot", "g_up", Vector2(0, -1)], ["Drain", "g_down", Vector2(0, 1)], ["Goose", "g_left", Vector2(-1, 0)], ["Other Goose", "g_right", Vector2(1, 0)]]
	const ALL := [0, 1, 2, 0, 3, -1, 2, 1, 3, 0, 2]
	const SIT := 2.2 # how long a sit down is
	var parts: Array = ALL.duplicate()
	var n := 0
	var met := {}
	var clap := 0.0 # since the last one landed
	var last := 0
	var said := ""
	var sat := 0.0
	var rest := 0.0
	var stuck := false # so they show you again

	func begin() -> void:
		if not o.get("known", false): return
		for i in 4: met[i] = true # nobody has to tell you which way. Everybody does them in their own order, though
		parts = parts.map(func(i: int) -> int: return i if i < 0 else [2, 3, 1, 0][i])

	func own_way() -> bool: return false
	func _part() -> int: return parts[n] if n < parts.size() else -2
	func shown() -> bool: return stuck or not met.has(_part())
	func auto() -> void: if rest <= 0.0 and _part() >= 0: _go(_part())

	func _next(what: int) -> void:
		met[what] = true
		stuck = false
		last = what
		n += 1
		sat = 0.0
		clap = 1.0
		rest = 0.0 if robot else 0.32
		if n == ALL.size(): end(1.0, 0.0 if robot else 1.3)

	func _go(i: int) -> void:
		if ended or rest > 0.0: return
		var want := _part()
		if want == -1:
			sat = 0.0
			said = "You got up. You have to stay down."
			Sound.play("bonk", -12.0)
		elif i == want:
			said = ""
			Sound.play("thump", -6.0, 0.9 + i * 0.12)
			_next(i)
		else:
			said = "That was the %s." % PARTS[i][0]
			stuck = true
			Sound.play("bonk", -10.0)

	func step(dt: float) -> void:
		clap = maxf(0.0, clap - dt * 2.4)
		rest = maxf(0.0, rest - dt)
		if ended or rest > 0.0 or _part() != -1: return
		sat += dt * (20.0 if robot else 1.0)
		if sat >= SIT:
			said = ""
			Sound.play("creak", -10.0)
			_next(-1)

	func _input(e: InputEvent) -> void:
		for i in 4:
			if e.is_action_pressed(PARTS[i][1]):
				get_viewport().set_input_as_handled()
				_go(i)
				return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			var d: Vector2 = e.position - _mid()
			_go((3 if d.x > 0 else 2) if absf(d.x) > absf(d.y) else (1 if d.y > 0 else 0))

	func _mid() -> Vector2: return Vector2(size.x / 2, size.y * 0.56)

	## A hand, with the fingers toward `way`.
	func _hand(at: Vector2, way: float, r: float, skin: Color, cuff: Color, thumb: float) -> void:
		var f := Vector2.from_angle(way)
		var s := f.orthogonal()
		draw_line(at - f * r * 0.7, at - f * r * 6.0, cuff, r * 1.5, true)
		draw_line(at - f * r * 0.7, at - f * r * 1.2, cuff.lightened(0.25), r * 1.7, true)
		var dark := skin.darkened(0.22)
		for i in 4:
			var from := at + s * (i - 1.5) * r * 0.46
			var tip: Vector2 = from + f * r * float([1.25, 1.5, 1.45, 1.15][i])
			draw_line(from, tip, dark, r * 0.46, true)
			draw_circle(tip, r * 0.23, dark, true, -1.0, true)
			draw_line(from, tip, skin, r * 0.36, true)
			draw_circle(tip, r * 0.18, skin, true, -1.0, true)
		draw_line(at + s * thumb * r * 0.5, at + s * thumb * r * 1.15 + f * r * 0.55, skin, r * 0.42, true)
		draw_circle(at + s * thumb * r * 1.15 + f * r * 0.55, r * 0.21, skin, true, -1.0, true)
		draw_circle(at, r * 0.92, skin, true, -1.0, true)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("1c1430"))
		var c := _mid()
		var u := minf(size.x / 1280.0, size.y / 800.0)
		for i in 18: # rays, for the occasion
			var a := i * TAU / 18 + t * 0.05
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * size.x, c + Vector2.from_angle(a + TAU / 36) * size.x]), Color("2a1c48"))
		var what := _part()
		var sitting := what == -1
		var way := Vector2.ZERO
		if clap > 0.0 and last >= 0: way = PARTS[last][2] # where they've just met
		elif what >= 0 and shown(): way = PARTS[what][2] * 0.5
		var gap := lerpf(96.0, 34.0, clampf(clap * 1.6, 0.0, 1.0)) * u
		var low := Vector2(0, minf(1.0, sat * 3.0) * 120 * u) if sitting else Vector2.ZERO
		var at := c + way * Vector2(230, 130) * u + low
		var who := [Cast.look(o.get("who", "")), Cast.look("You")]
		for i in 2:
			var side := -1.0 if i == 0 else 1.0
			var l: Dictionary = who[i]
			var cloth := Color(str(l.get("coat", l.get("top", l.get("dress", ["3a8a80", "c85a7a"][i])))))
			_hand(at + Vector2(side * gap, sin(t * 2.0 + i * 2.0) * 5 * u), (0.0 if i == 0 else PI) - side * 0.25, 62.0 * u, Color(str(l.get("skin", "ecc0a4"))), cloth, -side)
		if clap > 0.3 and last >= 0:
			for i in 9: draw_line(at + Vector2.from_angle(i * TAU / 9 + 0.2) * 120 * u, at + Vector2.from_angle(i * TAU / 9 + 0.2) * (120 + 70 * clap) * u, UI.AMBER, 7 * u, true)
		if what >= 0 and shown() and clap <= 0.3: # which way
			var p: Vector2 = c + PARTS[what][2] * Vector2(420, 250) * u
			var f: Vector2 = PARTS[what][2]
			draw_colored_polygon(PackedVector2Array([p + f * 44 * u, p + f.orthogonal() * 34 * u, p - f.orthogonal() * 34 * u]), UI.AMBER)
		if sitting:
			draw_arc(c - Vector2(0, 90) * u, 44 * u, -PI / 2, -PI / 2 + TAU * clampf(sat / SIT, 0.0, 1.0), 40, UI.TEAL, 12 * u, true)
		var head: String = "THE SIT DOWN" if sitting else "THAT'S ELEVEN" if what == -2 else "THE " + PARTS[what][0].to_upper()
		middle(Vector2(size.x / 2, 92 * u + 10), head, int(64 * u), UI.PINK, Kit.neon)
		middle(Vector2(size.x / 2, 138 * u + 12), said if said != "" else "Don't press anything. You're sitting down." if sitting else "Everybody's very proud." if what == -2 else ("That's this way: %s" % ["up", "down", "left", "right"][what]) if shown() else "You know this one.", 26, UI.TEXT)
		for i in ALL.size(): draw_circle(Vector2(size.x / 2 + (i - 5) * 34, size.y - 74), 10, UI.TEAL if i < n else Color(UI.TEAL, 0.25), true, -1.0, true)
		middle(Vector2(size.x / 2, size.y - 30), "Part %d of 11.  %s" % [mini(n + 1, 11), Controls.key("move")], 21, UI.TEXT)
