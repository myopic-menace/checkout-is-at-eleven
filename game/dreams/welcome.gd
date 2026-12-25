class_name Welcome
extends Node
## Somebody by the way in, where there'd otherwise only be a lawn. They say one thing, the first time, and they've got one thing to be looked at for.

## What it is, how it's made, how big, what it's called, what it does, what's said, and what there is to see.
const ALL := {
	"opera": ["d_seatlamp", {"n": 2}, 1.0, "A lamp in evening dress", "", "\"Is this seat taken?\" says a lamp. \"Only, I'm in it.\"", "Its program's upside down. It's enjoying it already."],
	"roller": ["d_skate", {}, 0.2, "A small skate", "roll", "\"Size eleven?\" says a skate. \"No. Nobody ever is. In you go.\"", "One of its laces is undone. It's being very brave about it."],
	"gameshow": ["d_cactus", {"n": 3}, 0.8, "An usher", "", "\"Ticket?\" says the cactus. \"Lovely. I won't shake hands.\"", "It's got a flashlight, and nowhere to keep it."],
	"library": ["d_book", {"c": "2a5a5c"}, 0.8, "A book", "fly", "A book comes down, reads you for a second, and goes back to the beginning.", ""],
	"choir": ["", {}, 1.0, "", "", "Your cart goes \"squeak\". A long way up, somebody goes \"squeak\" back, a third lower.", ""],
	"cake": ["d_choux", {}, 0.8, "A bun with a list", "hop", "\"Bride or groom?\" says a bun. \"Or are you only here for the cake?\"", "She's got a list of who's who. It's mostly who."],
	"socks": ["d_loner", {"n": 2}, 0.8, "A sock, by itself", "hop", "\"Are you a left?\" it says. \"I'm looking for a left.\"", "It's a right. You can tell by the way it stands."],
	"clock": ["d_minute", {}, 1.1, "A mushroom, it says", "hop", "\"You haven't seen me,\" says a minute. \"I'm not one of the five.\"", "It's being a mushroom. It isn't very good at it. It ticks."],
	"pears": ["d_pear", {}, 0.5, "A pear with an offer", "hop", "\"Psst. Two for one,\" says a pear. \"The other one's me as well.\"", "Its tag says 99 CENTS, and under that, OR A KIND WORD."],
	"exam": ["d_desk", {}, 1.0, "A desk, on its way out", "creep", "You could swear that desk was further away.", "There's nobody in it. It's edging toward the door. You didn't see a thing."],
	"garden": ["d_sprout", {"n": 0}, 0.8, "Somebody who's come early", "hop", "\"Are we late? Are we early? I've been up since March!\"", "It's brought a chair, and a blanket, and its mother."],
	"museum": ["d_label", {}, 1.0, "A label", "", "\"A VISITOR,\" says the label. \"LATE HOUSEKEEPING PERIOD.\"", "There's some more, lower down. \"CART: ORIGINAL. EXPRESSION: LATER.\""],
	"balloon": ["d_balloon", {"a": "e8b040", "b": "f4e8d0"}, 0.3, "A small balloon", "hop", "\"BEEP,\" says a small balloon. It doesn't have a horn. It's doing it itself.", "It says MILK'S GONE UP. It has, too. It's about four feet up."]}

## And what they say to somebody who's been before.
const BACK := {
	"opera": "\"Don't tell me how it ends,\" says the lamp. \"I've only seen it the once. It was twice as long.\"",
	"roller": "\"You're the one who can count!\" says the skate. \"Out of six!\"",
	"gameshow": "\"Returning champion,\" says the cactus. It leans in for a hug. You both think better of it.",
	"library": "A book comes down, and falls open at the page with you in it.",
	"choir": "Your cart goes \"squeak\". A long way up, there's a rustle. Everybody's finding the place.",
	"cake": "\"Family,\" says the bun, and doesn't even look at the list.",
	"socks": "\"I found one!\" it says. \"She's a mitten. We don't talk about it.\"",
	"clock": "\"I'm not hiding,\" says the minute. \"I'm early. It's a whole different feeling.\"",
	"pears": "\"No charge,\" says the pear. \"For you, no charge. Don't tell the others. They're also no charge.\"",
	"exam": "The desk holds the door for you. It gives you a look that says, \"Me too, pal.\"",
	"garden": "\"I'm a leaf taller!\" says the sprout. \"Get your back against me. No, don't duck.\"",
	"museum": "\"RETURNED,\" says the label. \"BY POPULAR DEMAND. (KIT ASKED.)\"",
	"balloon": "\"BEEP!\" It's still not got a horn. It's got a lot better at it, though."}
static var _seen_by := {} # when they last said so: once an evening's enough

var d: Dream
var n: Node3D
var row: Array
var _t := 0.0
var _said := false
var _words := "" # in place of the usual
var _from := Vector3.ZERO


## Off to one side of the way in, before anything's been worked out about where you can walk.
static func put(dream: Dream) -> void:
	if not ALL.has(dream.key) or not dream.p.spots.has("in"): return
	var w := Welcome.new()
	w.d = dream
	w.row = ALL[dream.key]
	w._said = G.did("dream_" + dream.key) or dream.s.past(dream.key + "_" + str(dream.steps()[0].id))
	if dream.s.rounds.on(dream.key) and _seen_by.get(dream.key) != G.day:
		_seen_by[dream.key] = G.day
		w._said = false
		w._words = BACK[dream.key]
	if w.row[0] != "":
		var at: Vector3 = dream.p.spots["in"] + Vector3(-4.2, 0, -1.4)
		w.n = dream.add(w.row[0], at.x, at.z, 60, w.row[1], {"id": "welcome", "name": w.row[3], "s": w.row[2], "look": w.row[6], "free": true} if w.row[6] != "" else {"s": w.row[2], "free": true})
		if w.row[4] == "fly": w.n.position.y += 3.0
		w._from = w.n.position
	dream.p.add_child(w)


func _process(dt: float) -> void:
	if d.g == null or d.g.place != d.p or d.g.busy > 0: return
	_t += dt
	if n and row[4] == "creep" and _t < 12.0 and is_instance_valid(n): # only when you're not looking, and that's hard to be sure of
		n.position.x = _from.x + 2.2 * smoothstep(0.0, 1.0, _t / 12.0)
		n.rotation.z = sin(_t * 9.0) * 0.03
		if d.p.things.has("welcome"): d.p.things["welcome"].at = n.position * Vector3(1, 0, 1)
	if _said or _t < 0.7: return
	_said = true
	d.g.bark(row[5] if _words == "" else _words, n, 2.05 if n == null else (3.2 if d.key in ["balloon", "gameshow"] else 1.6))
	if n == null or d.g.robot: return
	Sound.play("pop", -12.0, 1.4)
	var t := n.create_tween()
	match row[4]:
		"hop":
			for i in 3:
				t.tween_property(n, "position:y", _from.y + 0.4, 0.14).set_ease(Tween.EASE_OUT)
				t.tween_property(n, "position:y", _from.y, 0.14).set_ease(Tween.EASE_IN)
		"roll":
			t.tween_property(n, "position", _from + Vector3(-1.2, 0, 1.2), 0.9).set_trans(Tween.TRANS_SINE)
			t.tween_property(n, "position", _from, 1.1).set_trans(Tween.TRANS_SINE)
		"fly":
			t.tween_property(n, "position:y", 1.3, 0.8).set_trans(Tween.TRANS_SINE)
			t.tween_interval(1.4)
			t.tween_property(n, "position", _from + Vector3(-14, 14, -14), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			t.tween_callback(n.hide)
		_: t.tween_interval(0.1)
