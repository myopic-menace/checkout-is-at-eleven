extends Favor
## What June thought of it all, without her glasses on.

const CARDS := {"post": "\"THE CONCIERGE. Short, in blue, and out in all weathers. Took my letters, and never asked who they were to. FIVE STARS.\"",
	"pool": "\"THE SOUP. Served cold, outdoors. An enormous portion. There was a man in mine, doing lengths. FOUR STARS.\"",
	"vending": "\"ROOM SERVICE. Tall. Hums. I gave it a dollar. It dropped something, and said no more about it. FIVE STARS.\""}
## Near misses, once each
const NOT := {"jukebox": "It's tall. It hums. But you give it a dollar, and it goes on and ON about it.", "bell": "It's short. But it's never been out in weather in its life.", "news": "Short, and out in all weathers. But it'd have asked who the letters were to. It'd have printed it.",
	"bigpillow": "It's an enormous portion of something. It isn't soup.", "busstop": "It's out in all weathers. It's never once taken a letter. It's hardly ever taken a bus.", "truck": "Tall. Hums, in its sleep. She'd have mentioned the wheels.", "register": "It took your name. That's as far as it goes."}

var _been := {}


func _init() -> void:
	done_ = "Found out what June had been reviewing"
	steps = [
		{"goal": "Hear about June's mistake", "at": "@June", "do": _asked},
		{"at": CARDS.keys(), "hide": 3, "goals": {"post": "See if it's the concierge", "pool": "See if it's the soup", "vending": "See if it's room service"}, "do": _found},
		{"goal": "Tell June what they were", "at": "@June", "do": _told},
		{"goal": "See what's been screwed to the mailbox", "at": "f_plate", "later": true, "wait": "June's having something made. It'll be ready tomorrow", "do": _plate}]


func opens() -> bool: return G.did("back_glasses")
func notes() -> Array: return left().map(func(k: String) -> Array: return ["What did June mean? " + CARDS[k], false]) if n() == 1 else []


func _asked(id: String) -> void:
	await g.talk([["June", "I have made an error. I don't make many, so I've written it down."], ["June", "For two days I reviewed this town without my glasses on. I've now read the reviews. They're KIND."], ["You", "What did you review?"],
		["June", "That's the difficulty. I've no idea. Everything was a sort of warm smudge."], "She gives you three cards. She holds them by the edges.", CARDS.post, CARDS.pool, CARDS.vending, ["June", "Find out what they are. Discreetly. I've a name for being hard to please, and it took me years."]])
	got(id)
	g.ui.toast("Three reviews of something", "They're in your notes. Go and try whatever you think she meant.", UI.PINK)


func _found(id: String) -> void:
	Sound.play("clue", -4.0)
	await g.talk({"post": ["You hold the card up next to the mailbox. Short. In blue. Out in all weathers.", "The little flag goes up. You didn't touch it."],
		"pool": ["Cold. Outdoors. An enormous portion."] + ([["Leon", "Is this about Tuesday? Some lady leaned over and asked me for croutons."]] if s.town.p.folk.has("Leon") else ["There's a crouton floating in it. It's been there since Tuesday. It's having a lovely time."]),
		"vending": ["You put a dollar in. It hums. It drops the feeling that you've left the stove on, and says no more about it.", "Then it drops a second one, for nothing. It's heard about the stars."]}[id])
	if got(id): g.bark("That's all three. She's not going to like it.")
	else: g.ui.toast("That's one of June's", "%d to go." % left().size(), UI.PINK)


func pressed(id: String) -> bool:
	if id == "f_plate" and over():
		await g.talk([["\"BEST CONCIERGE.\" The mailbox has been standing up straighter.", "Somebody's polished it. It's got a nose print on it, about as high as June's nose.", "The flag's up. There isn't any mail. It's just up."][all.today() % 3]])
		return true
	if n() == 1 and NOT.has(id) and not _been.has(id):
		_been[id] = true
		G.flags.favors[key]["tries"] = int(st().get("tries", 0)) + 1 # after a few, she'd only point
		await g.talk([NOT[id]])
		return true
	if id != "@June" or not over() or int(st().day) == all.today() or st().get("said", false): return false
	G.flags.favors[key]["said"] = true
	await g.talk([["June", "I've been looking for that porter. I've taken my glasses off twice."], ["June", "I'm told that one can feel it going past. If one's lying down, and not marking anything."]] if not G.did("fifteen") else [["June", "That porter. I've worked out who it was. I've had to send away for more stars."]])
	return true


func _told(id: String) -> void:
	await g.talk([["You", "The concierge was the mailbox. The soup was the pool. And room service was the vending machine."], ["June", "...I told that mailbox about my sister."], ["You", "What did it say?"], ["June", "It didn't. It was extremely good about it."]])
	var i := await g.ask("June", "I suppose they'll have to be corrected. What would YOU give a mailbox?", ["Five. It listened.", "One. It's a mailbox.", "Ask me with your glasses off."])
	await g.talk([["June", ["It did. I've had that from nobody in Paris.", "That's what I'd have put. That's just what I'd have put. With my glasses on.", "(She takes them off, and looks at you.) ...You're a smudge. You're a very good one."][i]], ["June", "Sixty years of perfect eyesight, and nothing I looked at ever got more than a three. I take these off for two days, and I've a favorite mailbox."],
		["June", "They'll stand. All of them. I'm having something made."]])
	got(id, {"gave": i})


func dress() -> void: if n() == 3 and not waiting() or over(): add("f_plate", Vector3(49.5, 0, 37.55), 25, {"tucked": 0 if over() else 1}, "f_plate", "A small brass plate")


func _plate(id: String) -> void:
	await g.talk(["\"BEST CONCIERGE.\" Five stars, in brass. She's had it engraved. She's had it ENGRAVED.", "There's another card tucked in behind it. It's a fourth one. She didn't mention a fourth one.", "\"THE NIGHT PORTER. Enormous. Not a word. My blanket had come off, and then it was on again, and tucked in.\"", "\"I haven't given it any stars. I didn't know how many it goes up to.\"",
		"The motel hasn't got a night porter. It's got Otis. He's medium."])
	g.tip(4.0)
	g.postcard()
	got(id)
