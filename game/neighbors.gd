class_name Neighbors
extends RefCounted
## The town's own business, in the street and over people's heads, so that nothing ever has to stop for it. Somebody says hello as you
## go by. Two of them carry on with what they were talking about. And whoever saw you do something brings it up, once, later on.
## What they saw is in G.flags.saw: {what: [who, the day, which part of it]}. What's been said is in G.flags.street.

const SIGHT := 11.0 # how far off anybody'd notice from
const CLOSE := 3.6 # how near you've got to be to be told about it
const EARSHOT := 8.5
const APART := 9.3 # how far apart two people can be and still be talking to each other

## What people do about what they've seen you do. {when}'s when it was. "" is anybody who hasn't got a line of their own.
const SAW := {
	"ride": {"": ["I saw you go by {when}. On the cart. I want a go.", "Somebody went past me {when}, stood on a towel cart. I'm not saying who. It was you."],
		"Maureen": ["You came past me on that cart {when}, love. I'm not cross. I used to do it on the LUGGAGE cart."], "Walt": ["You had that cart up to nine {when}. The left wheel's only rated for seven."],
		"Pim": ["HOUSEKEEPER BREAKS SPEED LIMIT. We don't HAVE a speed limit. I'm looking into who's hiding it."], "June": ["The cart, {when}. Good line. Brave. You want to bend the knees."],
		"Burt": ["You went past on that cart {when}. I wrote it down. I put \"wheee\"."], "Otis": ["I saw you on the cart {when}. I thought I'd dreamed it. I wrote it in the log as \"swan\"."],
		"Reggie": ["One saw you upon the cart, {when}. Like a figurehead. With bleach."], "Leon": ["What was your TIME? On the cart? No. No, don't tell me."],
		"Flo": ["I saw you {when}, on the cart. You didn't walk ANY of that!"], "Dotty": ["You went by {when}, dear, and your feet weren't moving. I thought, oh, she's nodded off. He has. They have."],
		"Gil": ["Fifty cents a ride! On that cart! I saw you {when}! You're giving it away!"], "Mavis": ["You went past so fast {when}, dear, it did my hair for me."]},
	"bump": {"": ["I saw you stop {when}. I saw what stopped you, too.", "How's the cart? How's the thing you ran the cart into?"],
		"Walt": ["You found the corner {when}. With the cart. It's all right. I put corners in so that you'd know where to stop."], "June": ["The crash, {when}. Sudden. Committed. You held the finish."],
		"Imani": ["You went BONK! {when}! On the CART! Your FACE! I had to sit DOWN!"], "Burt": ["If you want to complain about that wall, I've got the form. I had one filled in ready."],
		"Doris": ["I heard you hit something {when}, dear. I said to the machines, that wasn't us."], "Pim": ["Would you like to COMMENT on the crash? The wall said no."]},
	"bell": {"": ["Was that you on the desk bell {when}? I stood up. I don't even work here."],
		"Maureen": ["You rang the bell {when}, love. I said \"coming\", and I was already there."], "Otis": ["You rang the bell {when}. I said \"front desk\" in the BATH."],
		"Nell": ["Somebody rang that desk bell {when}. I answered it, sugar. I said \"hold the line\" to a bell."], "Walt": ["That desk bell's half a note flat. I heard you ring it {when}. I've put it on the list."], "Bev": ["I heard the desk bell {when}, hon. I brought a menu."], "Doris": ["I heard the bell go {when}, dear. Nice clear ding. You've got a good finger."]},
	"creep": {"": ["You were creeping about {when}. I didn't look. I thought, let them have it.", "I didn't see you {when}. You were very good. You were behind that thing."],
		"Sol": ["(whispering) I saw you sneaking {when}. Lovely heel. Roll it a bit more. You'd get near a footstool with that."], "Burt": ["You were tiptoeing {when}. I'd like it noted that I wasn't asleep. It was nice, though."],
		"Vera": ["You crept past me {when}. I've put you in chapter two. You did it."], "Pim": ["I saw you SNEAKING {when}. I snuck after you. You snuck to nowhere. It's a GREAT story."],
		"Mavis": ["You went by on your toes {when}, dear. I didn't hear a thing. But then I don't."], "Lou": ["Saw you walking soft {when}. The ground likes that."],
		"Dotty": ["Were you being quiet for me, {when}? I was wide awake, dear! I was being quiet for YOU!"]},
	"still": {"": ["You stood in one place for a whole minute {when}. I thought, good for them.", "I saw you doing nothing {when}. You've got a gift."],
		"Maureen": ["You stopped {when}, love. Just stood there. I very nearly brought you a chair."], "Dr. Lindqvist": ["You were not moving {when}. I took your pulse from across the road. It was lovely."],
		"Flo": ["You just STOOD there {when}! For AGES! How do you DO it? Where do your FEET go?"], "June": ["You stood still {when}. I watched all of it. There wasn't a wasted moment."],
		"Aldo": ["I saw you standing out {when}! I nearly brought you a HAT!"], "Leon": ["You were treading water {when}. On LAND. It was beautiful."],
		"Lou": ["You stood and looked at it {when}. Most folks take a picture and go."], "Bev": ["You stood out there so long {when}, hon, I poured you a coffee. Then I drank it."]},
	"cat": {"": ["That cat let you pet it {when}. It's never let ME. I've got a sardine and everything.", "I saw you with that cat {when}. It was telling me about it after."],
		"June": ["You were reviewed by a cat {when}. It went well. I read its face."], "Pim": ["I asked that cat about you. It said NOTHING. It's protecting its source."], "Doris": ["You had cat on your sleeve {when}, dear. I didn't say. It suited you."]},
	"look": {"": ["You've done something. No, don't tell me. It's you, but more.", "I like it! Whatever it is you've changed! Was it the ears?"],
		"Reggie": ["You've altered your appearance. One noticed at a hundred yards. One applauded, in gloves."], "Maureen": ["You've smartened yourself up, love. It's nice. You look like somebody I'd give a set of keys to."],
		"Mavis": ["New hair, dear? No? Well, it's new to me."], "June": ["The new look. I've walked around it twice. No notes."], "Dotty": ["Is that you up there, dear? I only know the shoes."], "Kit": ["You look GREAT. You look like a card. I'd put you at the front."]}}

## Two of them, on about something. Every one of these is a line each, turn about, starting with the first. A number's the last day it makes sense on.
const MEET := [
	["Maureen", "Otis", ["Did you sleep?", "I leaned.", "Leaning's half of it."]],
	["Maureen", "Otis", ["Who moved my good pen?", "It's in my hand.", "That's not where it goes, love."]],
	["Maureen", "Otis", ["You've got your sweater on back to front.", "I'm on nights. This IS the front."]],
	["Maureen", "Nell", ["Any calls?", "One. They wanted to know if we were real.", "What did you say?", "I put them on hold, sugar, and went and looked."]],
	["Nell", "Maureen", ["What do I put for \"pool\"?", "Put \"yes\".", "They're asking if it's level.", "Put \"yes\" again, but smaller."]],
	["Maureen", "Burt", ["Everything all right, Burt?", "No.", "Lovely. Same as yesterday, then.", "...It was a bit better than yesterday."]],
	["Burt", "Maureen", ["My towel was warm.", "Is that a complaint?", "I'm deciding."]],
	["Bev", "Mae", ["Table two says it's the best soup of his life.", "Mm.", "She's THRILLED, hon."]],
	["Bev", "Mae", ["Are we out of pie?", "No.", "Are we NEARLY out of pie?", "Yes.", "I'll tell table four it's resting."]],
	["Mae", "Bev", ["Who had the toast?", "The one with the hat.", "Which hat?", "The one that had the toast, hon."]],
	["Bev", "Imani", ["More coffee, hon?", "I can't, it's the way it goes GLUG...", "I'll pour it around the corner."]],
	["Imani", "Bev", ["Bev! Say \"rutabaga\"!", "I'm holding hot soup, hon.", "HA! She nearly SAID it!"]],
	["Walt", "Doris", ["Washer 3's walking.", "It only wants to look out of the window.", "I'll put it on a mat."]],
	["Doris", "Walt", ["You've got a button coming off.", "It's fine.", "Take it off, dear. The shirt, not the button."]],
	["Walt", "Doris", ["Is it meant to hum like that?", "That was me, dear.", "...It's a good hum."]],
	["Aldo", "Dotty", ["Is it SUNNY? I'm not LOOKING!", "I couldn't tell you, dear. I've got a mask on.", "We should go into BUSINESS!"]],
	["Dotty", "Aldo", ["Which way's the pool, dear?", "I can't POINT! It STINGS!", "Never mind. I'll listen for the splash."]],
	["Aldo", "June", ["How do I LOOK?", "Pink.", "Pinker than YESTERDAY?", "It's a confident pink."]],
	["June", "Imani", ["What's so funny?", "Your FACE when you said that!", "...I've only got the one."]],
	["Imani", "June", ["You nearly SMILED! I SAW it!", "It was a sneeze.", "It was a sneeze with TEETH!"]],
	["Reggie", "Mae", ["Might one ask what's in it?", "No.", "...How WONDERFUL."]],
	["Reggie", "Bev", ["Has it anything yellow in it?", "There's mustard, hon.", "Leave the jar. We'll talk."]],
	["Lou", "Kit", ["Got any maps?", "I've got one. It's mostly gift shop.", "That's about right."]],
	["Kit", "Lou", ["Does that badge come in a magnet?", "It comes in a badge."]],
	["Vera", "Maureen", ["Is there another word for \"suddenly\"?", "\"Again\", around here."]],
	["Vera", "Mavis", ["Would you say you had a motive?", "Two, dear. They're in a glass by the bed."]],
	["Leon", "Aldo", ["Coming IN?", "I'd go off like a KETTLE!"]],
	["Pim", "Flo", ["Do you have a STATEMENT?", "My feet are fine!", "\"FEET FINE.\" That's page three."]],
	["Pim", "Vera", ["Is that TRUE, what you're writing?", "Not yet.", "...That's ALLOWED?"]],
	["Pim", "Reggie", ["How do you spell \"mustard\"?", "With a flourish.", "Is that one F or TWO?"]],
	["Dotty", "Burt", ["Is somebody there, dear?", "Only me. I don't have any complaints.", "Then who IS it?"]],
	["Mavis", "Bev", ["Is this seat taken?", "It's a flower bed, hon.", "It's ever so comfortable."]],
	["Sol", "Gil", ["(whispering) Is she asleep?", "The PILLOW? She's a PILLOW!", "(whispering) SHH!"], 8],
	["Gil", "Flo", ["Fresh air! In a JAR!", "I'm standing in some!", "THAT'S the free trial!"]],
	["Gil", "Sol", ["You haven't MOVED for an HOUR! Are you all RIGHT?", "(whispering) Thank you."]]]

## As you go past. These are for any time of day, and there's a turn of each before it's any of them again.
const PASS := {
	"Maureen": ["All right, love?", "Lovely apron.", "Is that my good towel? It suits you."], "Otis": ["Evening. Or the other one.", "Mind the step. There isn't one. Mind it anyway."],
	"Nell": ["Hey there, sugar.", "One moment, please. ...Hello!"], "Walt": ["How's she running?", "That'll be the left wheel."], "Mae": ["Mm.", "Eat something."], "Bev": ["Hi, hon!", "You eating, hon?"],
	"Kit": ["Just browsing? Me too.", "Smile! ...That'd make a good card."], "Gil": ["Smell that? That's MERCHANDISE.", "Special price! For YOU! It's the same price!"],
	"Dr. Lindqvist": ["Do not yawn. I have run out of paper.", "You are walking very well."], "Lou": ["Howdy.", "Good boots."], "Doris": ["Hello, dear. Pockets?", "Mind the wet, dear. All of it's wet."],
	"Pim": ["Any NEWS?", "I've got you down as MOVING."], "Mavis": ["Hello, dear! Pardon?", "Don't get up, dear. Oh, you are up."], "Leon": ["Nice stride! Sorry. Nice DAY!", "You're in the fast lane! It's the only lane!"],
	"Flo": ["Best foot forward! They're BOTH good!", "Going far? Good for YOU!"], "Aldo": ["I'd wave, but OW!", "Stay in the SHADE!"], "June": ["Prompt.", "You're passing. Noted. Well passed."],
	"Reggie": ["Good day. It's nearly a yellow one.", "(the hat goes up, and comes down)"], "Vera": ["Walk past again, slower. I'm describing it.", "You've got a look of chapter six."],
	"Dotty": ["I know that squeak! Hello, dear!", "Is that you, dear, or the mailbox?"], "Imani": ["HA! Sorry. It's how your apron SWINGS.", "Don't make me laugh! ...Too LATE!"],
	"Sol": ["(whispering) Hello.", "(a very small wave)"], "Burt": ["I've got nothing to say. I'd like that put down.", "You're in a hurry. I'm not complaining. I'm OBSERVING."]}

var g: Game
var s: Story
var _still := 0.0
var _crept := 0.0
var _hush := 14.0 # till somebody says something again
var _far := {} # who you've been away from since they last said hello
var _hi := {}
var _on := {} # two people in the middle of something: {who, l, i, t}


## Only when there's nothing else going on. Whatever the story's got to say goes first.
func _may() -> bool:
	return G.place == "town" and g.place == s.town.p and g.busy == 0 and g.playing and g.robot == null and g.riding == null and s.past("cart") and not s.now.has("live") \
		and not s.rounds.sandbox.on() and not s.nights.on() and not s.rounds.bell.on


func _body(who: String) -> Person:
	var f: Variant = s.town.p.folk.get(who)
	if not is_instance_valid(f) or not f is Person or not f.is_visible_in_tree() or f.pose in ["asleep", "lie"] or f.has_meta("going"): return null
	return f


func _off(f: Person) -> float: return Vector2(f.position.x - g.you.position.x, f.position.z - g.you.position.z).length()
func _today() -> int: return G.day + s.rounds.season.rested()


# ---------------------------------------------------------------- what they saw

## You've done something. Whoever's nearest saw it, if anybody did, and the first time's the one they remember.
func saw(what: String) -> void:
	if G.place != "town" or g.robot != null or s.town.p == null or g.place != s.town.p or not s.past("cart") or s.rounds.sandbox.on(): return
	var all_: Dictionary = G.flags.get_or_add("saw", {})
	if all_.has(what): return
	if what == "look": # nobody saw you do it. Somebody's going to see that it's been done
		all_[what] = [SAW.look.keys().filter(func(q: String) -> bool: return q != "").pick_random(), _today(), s.town.part()]
		return
	var best := ""
	var d := SIGHT
	for who: String in s.town.p.folk:
		var f := _body(who)
		if f == null or not PASS.has(who): continue
		var far := _off(f) * (0.6 if SAW[what].has(who) else 1.0) # somebody with something to say about it would be looking
		if far < d and _off(f) < SIGHT:
			d = far
			best = who
	if best != "": all_[what] = [best, _today(), s.town.part()]


## What somebody's been meaning to say to you, or "". It waits till it's a different time of day.
func brought_up(who: String) -> String:
	var said: Array = G.flags.get("street", [])
	for what: String in G.flags.get("saw", {}):
		var q: Array = G.flags.saw[what]
		if q[0] != who or what in said or not SAW.has(what) or int(q[1]) == _today() and q[2] == s.town.part(): continue
		return what
	return ""


static func when(day: int, part: String, today: int) -> String:
	if day == today: return "this morning" if part == "am" else "this afternoon"
	return "the other day" if day < today - 1 else "last night" if part == "eve" else "yesterday"


func _tell(what: String, who: String) -> String:
	var q: Array = G.flags.saw[what]
	var l: Array = SAW[what].get(who, SAW[what][""])
	var w := str(Fresh.of(l)).replace("{when}", when(int(q[1]), q[2], _today()))
	return w[0].to_upper() + w.substr(1)


func _done(k: String) -> void:
	var l: Array = G.flags.get_or_add("street", [])
	if not k in l: l.append(k)


# ---------------------------------------------------------------- all of it, as you go along

func tick(dt: float) -> void:
	if not _may():
		_still = 0.0
		_crept = 0.0
		_on = {}
		return
	var moving := g.you.speed > 0.4
	_still = 0.0 if moving else _still + dt
	_crept = _crept + dt if g.you.sneaking and moving else 0.0
	if _still > 40.0 and _still - dt <= 40.0: saw("still")
	if _crept > 3.0 and _crept - dt <= 3.0: saw("creep")
	if not _on.is_empty():
		_carry_on(dt)
		return
	_hush = maxf(0.0, _hush - dt)
	if _hush > 0.0 or not g.ui.barks.is_empty(): return
	var wanted: Variant = s.now.get("at", "")
	for who: String in s.town.p.folk:
		if not PASS.has(who): continue
		var f := _body(who)
		if f == null: continue
		var d := _off(f)
		if d > 6.0: _far[who] = true
		if d > CLOSE or wanted is String and wanted == "@" + who or wanted is Array and "@" + who in wanted: continue # they've got something better to say
		var what := brought_up(who)
		if what != "":
			_say(f, _tell(what, who))
			_done(what)
			_hush = 25.0
			return
		if d < 2.6 and moving and _far.get(who, false) and _hi.get(who, -1) != _today():
			_far[who] = false
			_hi[who] = _today()
			_say(f, Fresh.of(PASS[who]))
			_hush = 22.0
			return
	_meet()


func _say(f: Person, text: String) -> void:
	if f.pose == "stand" and not f.has_meta("stroll"): f.face_to(g.you.global_position)
	g.bark(text, f)


## Whether there's two of them near enough to each other, and to you, who've something left to say.
func _meet() -> void:
	if G.day in [3, 10, 15] or G.day in [11, 14] and G.hour >= 19.0: return # nobody's chatting at a time like that
	var said: Array = G.flags.get("street", [])
	var can := []
	for i in MEET.size():
		var q: Array = MEET[i]
		if _key(q) in said or q.size() > 3 and G.day > q[3]: continue
		var a := _body(q[0])
		var b := _body(q[1])
		if a == null or b == null or a.position.distance_to(b.position) > APART or a.has_meta("stroll") or b.has_meta("stroll"): continue
		if _off(a) > EARSHOT or _off(b) > EARSHOT or minf(_off(a), _off(b)) < 1.6: continue
		can.append(q)
	if can.is_empty():
		_hush = 1.0
		return
	var got: Array = can.pick_random()
	_on = {"q": got, "i": 0, "t": 0.0}
	_done(_key(got))


## It's by what's said, so that there can be more of these one day and nobody's save minds.
static func _key(q: Array) -> String: return "m%d" % (str(q[2][0]) + q[0]).hash()


func _carry_on(dt: float) -> void:
	_on.t -= dt
	if _on.t > 0.0: return
	var l: Array = _on.q[2]
	var i: int = _on.i
	var a := _body(_on.q[i % 2])
	var b := _body(_on.q[1 - i % 2])
	if i >= l.size() or a == null or b == null or _off(a) > EARSHOT * 1.6:
		_on = {}
		_hush = 50.0
		return
	for f: Array in [[a, b], [b, a]]: if f[0].pose == "stand": f[0].face_to(f[1].global_position)
	g.bark(l[i], a)
	_on.i = i + 1
	_on.t = (1.1 + str(l[i]).length() * 0.045) * UI.linger()
