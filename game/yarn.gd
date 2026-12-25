class_name Yarn
extends RefCounted
## Everybody round the fire has a story, and sooner or later it's your turn. What happens to yours after that is out of your hands.
## State: G.flags.yarn = {n: how far it's got, day: when it last moved, at, who, end: what you said}

const AT := ["At a bus stop", "In a rowboat", "In an elevator"]
const WHO := ["A goose", "A very tall man", "A judge"]
const END := ["I never got my hat back", "Everybody had soup", "It was me all along"]
## Who might be sitting there anyway. The first ones who aren't telling it.
const EARS := ["Mavis", "Walt", "Doris", "Pim", "Lou", "Mae"]
## Where there's room: on the logs, and then behind them.
const SEATS := [[64.2, 56.4, 90, "sit"], [69.0, 57.6, 270, "sit"], [64.2, 57.6, 90, "sit"], [69.0, 56.4, 270, "sit"], [65.8, 54.7, 10, "stand"], [67.6, 54.7, 350, "stand"], [70.6, 58.6, 240, "stand"]]

var g: Game
var s: Story


func st() -> Dictionary: return G.flags.get("yarn", {})
func n() -> int: return int(st().get("n", 0))


## What's said after tonight's story, if it's a night for it: a night off between, always.
func after() -> Array:
	if n() >= 7 or (n() > 0 and int(s.fixup.today()) - int(st().get("day", 0)) < 2): return []
	return [_asked, _asked_again, _yours, _bigger, _played, _mended, _cousin][n()].call()


## Everybody who's got something to say sits where you can see them, and a few more, because it's a fire.
func gather(lines: Array) -> void:
	var here: Array = []
	for l: Variant in lines: if l is Array and l[0] is String and l[0] != "You" and not l[0] in here and not Cast.THINGS.has(l[0]): here.append(l[0])
	if n() == 2: here = here.filter(func(q: String) -> bool: return not q in ["Pim", "Lou", "Mavis"]) + ["Pim", "Lou", "Mavis"] # it might be your turn, and they've things to ask
	for who: String in EARS: if here.size() < 4 and not who in here: here.append(who)
	g.you.position = Vector3(66.6, g.place.floor_at(Vector3(66.6, 0, 58.9)), 58.9)
	g.you.turn(PI, true)
	g.you.pose = "sit"
	g._trail.assign([g.you.position]) # and the cart waits over there
	g.cart.position = Vector3(71.6, g.place.floor_at(Vector3(71.6, 0, 56.4)), 56.4)
	for i in mini(here.size(), SEATS.size()):
		g.place.drop(here[i])
		g.place.person(here[i], SEATS[i][0], SEATS[i][1], SEATS[i][2], SEATS[i][3])


func home() -> void:
	g.put_you(Vector3(66.6, 0, 60.2), 180)
	s.town._part = "" # everybody goes back to where they were
	s.town.settle()


## The night's over, and it's kept.
func done(more := {}) -> void:
	var q := st().duplicate()
	q.merge(more, true)
	q["n"] = n() + 1
	q["day"] = int(s.fixup.today())
	G.flags["yarn"] = q


# ---------------------------------------------------------------- how it goes

func _asked() -> Array:
	return [["Pim", "Your turn!"], ["You", "I haven't got one."], ["Pim", "EVERYBODY'S got one. What did you do today?"], ["You", "I made some beds."], ["Pim", "..."], ["Pim", "We'll come back to you."], func() -> void: done()]


func _asked_again() -> Array:
	return ["It's gone quiet. They're all looking at you, in a kind way, which is worse.", ["Mavis", "Leave them be, dears. It's like a sneeze. If you all stare, it goes back in."], func() -> void: done()]


func _yours() -> Array:
	return ["Nobody asks. Nobody even looks. And you hear somebody say, \"I've got one.\" It's you.", _tell]


func _tell() -> void:
	var at := await g.ask("Pim", "Where was it?", AT.map(func(q: String) -> String: return q + "."))
	var who := await g.ask("Pim", "Who was there?", WHO.map(func(q: String) -> String: return q + "."))
	var end := await g.ask("Pim", "And what happened?", END.map(func(q: String) -> String: return q + "."))
	await g.talk([["You", "%s. %s. And the last bit is, %s." % [AT[at], WHO[who], _small(END[end])]], "The fire pops. That's the whole story. You've run out of it.",
		[["Lou", "...What KIND of hat?"], ["Lou", "...What KIND of soup?"], ["Lou", "...WHO was?"]][end], "They talk about it for an hour. You only said three things.", ["Mavis", "There. Bless you."]])
	done({"at": at, "who": who, "end": end})


func _bigger() -> Array:
	return [["Mavis", "I heard a good one, dear. %s." % ["It was on a bus, and the bus was on fire", "It was on a liner. There was a ballroom", "It was up a mountain, and somebody'd put an elevator in it"][st().at]], ["Mavis", "And in come eleven %s." % ["geese", "very tall men", "judges"][st().who]], ["You", "That's mine. There was only one."], ["Mavis", "There was only one when YOU had it."], func() -> void: done()]


func _played() -> Array:
	return ["Reggie stands up. He's got notes.", ["Reggie", "I have been asked to do the %s. Nobody asked. But I felt it." % ["goose", "very tall man", "judge"][st().who]], ["Pim", "And I'm YOU! I've got a MOP!"], ["You", "I didn't have a mop."], ["Pim", "The mop's the best PART."],
		"%s He gets a round of applause. The mop gets a bigger one." % ["Reggie honks, once. It's got a whole marriage in it.", "Reggie doesn't stand on anything. He just looks down at everybody, sadly, until he's tall.", "Reggie bangs a log and sentences the fire to life."][st().who], func() -> void: done()]


func _mended() -> Array:
	return [["Vera", "That one of yours. I've fixed the ending."], ["You", "What was wrong with it?"], ["Vera", "Nothing. I couldn't sleep. In mine, it goes, \"%s.\"" % ["And the hat never got its man back", "And nobody would say who'd made the soup", "And it was everybody else all along"][st().end]],
		["You", "..."], ["You", "That's better."], ["Vera", "I know. I'm FURIOUS. It's still yours."], func() -> void: done()]


func _cousin() -> Array:
	return ["Burt's got one. Burt's never had one. Everybody budges up.", ["Burt", "This is a TRUE story. This happened to my cousin."], ["Burt", "%s. %s. And the last bit is, %s." % [AT[st().at], WHO[st().who], _small(END[st().end]).replace("I never got my", "he never got his").replace("it was me", "it was him")]],
		"It's word for word. He even stops where you stopped, because you'd run out of it.", ["You", "Burt, that's m-"], ["Burt", "He was THERE. My cousin. He doesn't like to talk about it."],
		["Maureen", "Let it go, love. That's what you want. It's been all around town, and it's come home, and it doesn't know you."], "So you ask him what happened next. You really want to know.", ["Burt", "...Nobody's ever asked me that."],
		func() -> void:
			g.tip(5.0)
			g.postcard()
			done()]


func _small(t: String) -> String: return t if t.begins_with("I ") else t.left(1).to_lower() + t.substr(1)
