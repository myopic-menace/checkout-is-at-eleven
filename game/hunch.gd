class_name Hunch
extends RefCounted
## Three things have gone wrong in the same room, and there's nobody to say why. So it's up to whoever's holding the pillow (see rounds.gd).
## Any two of them will do: this happened, so that did. Whoever you say began it gets in the paper, and the third one's never explained.
## It's once a day at the most. G.flags.hunch is the last one, and how often each of the callers has been blamed.

const MESS := {"a stain": ["the stain", "made itself at home"], "glitter": ["the glitter", "went off"], "steam": ["the steam", "came in under the door"], "a crease": ["the crease", "got comfortable"], "a lamp nobody's dusted": ["a dusty lamp", "sneezed"], "suds": ["the suds", "came out for a look around"]}
const ODD := ["a sheep nobody knew", "a strange mitten", "a sock from somewhere else", "some fruit that wasn't on the list"]
const HEAD := ["(One thing at a time is just a room. Three is a case. Who started it?)", "(You've got the pillow in your hands. You do your best thinking on a pillow. Who started it?)", "(It didn't all go wrong by itself. Something went first. What was it?)",
	"(There's a story in here somewhere. There's three bits of one. How did it go?)", "(Nobody's asked you what happened. You'd like to be ready.)"]
## {a} is who's to blame, and {c} is what's left over.
const OWNS_UP := ["There's a silence. \"It was only the once,\" says somebody, from about where {a} would be.", "You say it out loud, to see how it sounds. Behind you somebody coughs. It's a guilty cough. It came from the direction of {a}.",
	"That's it. It all fits. From {a} there's not one word, and that's how you know.", "You're very nearly sure. You give {a} a look. You get half of one back.", "\"I'd like to see you prove it,\" says a voice. You hadn't said a name. You look at {a}."]
const LEFT := ["That doesn't explain {c}. You decide that nothing does.", "It leaves {c}. You fold the sheet over that part.", "You don't bring up {c}. You've got to work with these people.", "And {c}? You'll say that was the weather.", "There's still {c}. There's always one piece over. It's how you know it's a real one."]
## In the next day's paper: [the top of it, what's under it]
const PRINTED := [["IT WAS {A}.", "Housekeeping's certain. \"{it}\" We asked about {c}. Housekeeping had to go."], ["{A} BLAMED.", "\"{it}\" That's the whole theory. It's been called \"tidy\"."], ["ROOM SOLVED.", "\"{it}\" The rest of the room is standing by {a}."]]

var g: Game
var _all: Array = [] # [who, what they did, whether it's one of the callers]


func clear() -> void: _all = []


## What's in the room, as it's dealt. `a` is the job's own number, and picks the same things as it does there.
func heard(k: String, a: int, guest: String) -> void:
	var who: String = Rounds.CALLERS[a % Rounds.CALLERS.size()]
	match k:
		"chase": _all.append(["the " + String(Rounds.RUNAWAYS[a % Rounds.RUNAWAYS.size()][0]), "ran off", false])
		"clean": _all.append(MESS[Rounds.MESSES[a % Rounds.MESSES.size()][0]] + [false])
		"lost": _all.append([who, "lost " + String(Rounds.LOSTS[(a / 16) % Rounds.LOSTS.size()][1]).replace("my ", "a "), true])
		"odd": _all.append([ODD[(a / 8) % 4], "moved in", false])
		"count": _all.append(["the sheep", "wouldn't stand still", false])
		"race": _all.append(["The Squirrel", "was in a hurry", true])
		"stars": _all.append([Rounds.CALLERS[(a + 3) % Rounds.CALLERS.size()], "leaned on the ceiling", true])
		"sled": _all.append(["the tea tray", "went down the hill by itself", false])
		"hide": _all.append([who, "wanted to be looked for", true])
		"order": _all.append([who, "had it all in the wrong order", true])
		"steady": _all.append([guest, "wanted cocoa", false])
		"bet": _all.append([who, "had a bet on it", true])


static func _up(t: String) -> String: return t.left(1).to_upper() + t.substr(1)


func due() -> bool:
	var f: Dictionary = G.flags.get("hunch", {})
	var n := int(f.get("n", 0))
	if int(G.flags.get("rested", 0)) - int(f.get("day", -9)) < (1 if n < 6 else 2 + n % 2): return false # it stays a treat
	return _all.size() == 3 and _all[0][0] != _all[1][0] and _all[1][0] != _all[2][0] and _all[0][0] != _all[2][0]


func ask() -> void:
	if not due(): return
	var says := range(3).map(func(i: int) -> String: return _up("%s %s, so %s %s." % [_all[i][0], _all[i][1], _all[(i + 1) % 3][0], _all[(i + 1) % 3][1]]))
	var i := await g.ask("You", Fresh.of(HEAD), says)
	var it := {"a": _all[i][0], "A": String(_all[i][0]).to_upper(), "c": _all[(i + 2) % 3][0], "it": says[i]}
	await g.talk([String(Fresh.of(OWNS_UP)).format(it), String(Fresh.of(LEFT)).format(it)])
	var f: Dictionary = G.flags.get_or_add("hunch", {})
	f.merge({"n": int(f.get("n", 0)) + 1, "day": int(G.flags.get("rested", 0)), "a": it.a, "c": it.c, "it": it.it}, true)
	if not _all[i][2]: return
	var blamed: Dictionary = f.get_or_add("blamed", {})
	blamed[it.a] = int(blamed.get(it.a, 0)) + 1
	if int(blamed[it.a]) == 2: await g.talk(["That's twice now that it's been %s." % it.a, "There's a note on the cart. It wasn't there a minute ago. \"ALL RIGHT. IT WAS ME. IT'S USUALLY ME. NOBODY EVER WORKS IT OUT.\"", "There's a button stuck to it, for your trouble. It's a good button."])


## What there is about it in the paper, on the day after.
static func news() -> Array:
	var f: Dictionary = G.flags.get("hunch", {})
	if int(f.get("day", -9)) != int(G.flags.get("rested", 0)) - 1: return []
	var it := {"a": f.a, "A": String(f.a).to_upper(), "c": f.c, "it": f.it}
	return PRINTED[hash(f.it) % PRINTED.size()].map(func(t: String) -> String: return t.format(it))
