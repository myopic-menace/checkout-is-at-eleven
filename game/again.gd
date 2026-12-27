class_name Again
extends RefCounted
## Doing it all again: the same town and the same story, with the dreams gone odd. Every guest's dream is mixed up with
## somebody else's, there's somebody lost in it to be seen home, the weather's different in there, the town has a feeling
## it's met you, and there are notes about, from whoever did this before. A different mix every time round.
## The steps are the story's own, with a few slipped in before each bed. Their names start "r_", as the rounds' do.

var g: Game
var s: Story
var r: Rounds
var _key := "" # whose dream the steps are being made for

## Under things, in the order they're found. It's nobody in the story. It's only somebody who had the cart.
const NOTES := [
	"If you're reading this, you've got my cart. Mind the left wheel. It has opinions.",
	"They told me it was a week's work. That's what they tell everybody. I stopped counting at the second calendar.",
	"Tip: the guests don't mind you being in their dreams. They mind you moving the furniture.",
	"I came through this one twice. It was different the second time. So was I. I'd had a sandwich.",
	"Whoever you are: it's all right to stop and look. The bed'll still need making.",
	"I found a sock today. I've left it where it was. Somebody'll need something to find.",
	"Two of them were in the same dream this morning, arguing about whose it was. I made it with hospital corners and they both went quiet.",
	"I've started leaving these. It's nice to think of somebody reading them. Hello. You've got something on your sleeve.",
	"The iron works on nearly anything. I tried it on a Tuesday once. Flat as you like.",
	"I asked Room 7 what he dreams about. He said, \"Ball.\" I've never met anybody so sure of anything.",
	"I had the choice to go home at the end of the season. I'd packed. Then somebody called the desk for towels.",
	"It isn't that nobody leaves. It's that nobody's finished their breakfast.",
	"Tip: if you get lost, stand still and listen for the squeak. The cart always knows the way. It only pretends to follow.",
	"I dreamed I was in one of my own rooms last night. It was very tidy. I left myself a tip.",
	"I've done every room there is, now. All of them, twice. I thought I'd be tired.",
	"People keep asking when I'll do something else. I made four hundred beds this year, and somebody woke up in every one of them, feeling better.",
	"I'm nearly at the end of the pad. If you've found all these you've looked in every corner, which makes you a real housekeeper. There's no badge. There's this.",
	"Tip: when two of them want the same pillow, give it to the one who hasn't asked.",
	"There's an elevator in one of these that goes to a beach. I had my lunch on it. I've never told anybody. I'm telling you.",
	"Somebody asked me what I'd put in a museum. I said the noise a bed makes when you get in it.",
	"I sat up with one of them till it got light. We didn't say anything. It was the best chat I've had all year.",
	"I broke a cup today. I've put it back together. It pours out of the side now. I like it more.",
	"The zipper always sticks at the same place. Don't pull. Go back a bit, and then go on. That's a tip for most things.",
	"Last one. I took the late checkout. The cart's yours. You were always going to be good at it. P.S. It's the left wheel."]
## What they say when they've a feeling they've met you.
const FEELING := {
	"Maureen": "Have we... no. You've just got one of those faces. I nearly gave you your own keys back.",
	"Otis": "I had a dream you started here. Then you started here. I'm taking the day off.",
	"Nell": "You knew where everything was on your first day. I wrote that down. I underlined it.",
	"Walt": "I've had a mitten in my pocket for you since before you came. I don't know why. It's a left.",
	"Bev": "The usual? I don't know why I said that. What is your usual?",
	"Mae": "I set a place for you before you walked in. Don't tell Bev. She thinks it was her.",
	"Kit": "I've had the oddest feeling I've already oiled that wheel. It says I haven't.",
	"Gil": "I've got a postcard here with your handwriting on it. It says \"back again\". It's dated tomorrow.",
	"Dr. Lindqvist": "My machine drew your face last night. It's a needle. It's not good at faces. It got the hat.",
	"Lou": "Seen you come up that road before. Or somebody with your walk. Same boots. Exactly the same boots.",
	"Doris": "I've put a sock by for you, dear. It isn't yours. It only felt like it wanted to be.",
	"Pim": "I wrote today's paper last week. You're in it. I thought I was making you up!",
	"Mavis": "I know your voice, dear. You were in the second row.",
	"Leon": "Didn't we have a race? You won. I don't remember when. My legs do.",
	"Flo": "I've already put you on my map. There's a little cart on it. I must have been tired.",
	"Aldo": "You again! Not again. The first time! It's this heat.",
	"June": "Don't tell me. I've met you, and I was wearing something else.",
	"Cal": "Zzz. Morning. Zzz. You're early this time. Zzz.",
	"Reggie": "One has the distinct impression one has already thanked you.",
	"Vera": "I wrote a chapter with you in it. I thought you were made up. I'd have given you more to do.",
	"Dotty": "You were on the train, dear! You had the window. No? I kept you a sandwich.",
	"Imani": "Don't make me laugh! You haven't said anything. You're going to. I can tell!",
	"Sol": "(whispering) I've seen this one before. Same markings. It came back.",
	"Burt": "I've already complained about you. It was glowing. I'd like to withdraw it, and send it in again.",
	"Harlan": "Took the same exit twice, and here you are both times."}


func on() -> bool: return int(G.flags.get("again", 0)) > 0


## Whether a saved game's come far enough to be done again.
static func can(d: Dictionary) -> bool: return d.get("flags", {}).get("fifteen", false) or d.get("step_id", "") == "rest" or String(d.get("step_id", "")).begins_with("r_") and not d.get("flags", {}).get("round", {}).is_empty()


## A new game in an empty place, with what's worth keeping from this one. The old one's left just as it is.
func begin() -> void:
	var was := G.saved()
	var to := Slots.empty()
	if was.is_empty() or to < 0: return
	var f: Dictionary = was.get("flags", {})
	G.path = Slots.file(to)
	G.wipe()
	G.looks = was.get("looks", {})
	G.called = was.get("called", "Robin")
	G.tips = float(was.get("tips", 0.0))
	G.keeps = was.get("keeps", []).filter(func(k: String) -> bool: return k in Keeps.CARDS or k in Keeps.SOAPS or k in Keeps.SOCKS or k.begins_with("globe_"))
	for k: String in f: # the cart, what's on the floor of your room, and who's met whom
		if k in ["cart", "paints", "shelf", "odd", "dusk", "window", "pairs", "bells", "made", "notes", "facts"] or k.begins_with("back_sock_"): G.flags[k] = f[k]
	G.flags["again"] = int(f.get("again", 0)) + 1
	G.step_id = s.steps[0].id
	G.day = 1
	G.save()
	g._from_title(true)


## The one that's just how it was.
const LAST := "eleven"


## Puts the extra steps in, or takes them out for somebody who's here for the first time.
func weave() -> void:
	s.steps = s.steps.filter(func(st: Dictionary) -> bool: return not st.has("woven"))
	if on():
		for k: String in s.dreams:
			if k == LAST: continue
			var last := -1
			for i in s.steps.size():
				if s.steps[i].get("place", "") == "dream_" + k and s.steps[i].get("at", "") is String and s.steps[i].get("at", "") == "bed": last = i
			if last < 0: continue
			_key = k
			var l := _steps(k)
			for i in l.size():
				l[i].place = "dream_" + k
				l[i].woven = true
				s.steps.insert(last + i, l[i])
			_key = ""
	s.index.clear()
	for i in s.steps.size(): s.index[s.steps[i].id] = i


## Whoever turns up in somebody else's dream already, being somebody else.
const IN_IT := {"pears": ["orbit", "choir", "golf"], "museum": ["choir", "tide", "mountain", "balloon"]}


## Where to go on from when a step that was slipped in isn't there any more: that dream's bed.
func lost_step() -> int:
	for i in s.steps.size():
		if s.steps[i].get("place", "") == G.place and G.place.begins_with("dream_") and s.steps[i].get("at", "") is String and s.steps[i].get("at", "") == "bed": return i
	return 0


## What a round would have written down about this dream. Mash and Rounds read it when there isn't a round going on.
func now() -> Dictionary:
	var k: String = _key if _key != "" else G.place.trim_prefix("dream_")
	if not s.dreams.has(k): return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("again%d%s%s" % [int(G.flags.get("again", 0)), G.called, k])
	var out := {"key": k, "seed": rng.randi() % 1000000, "twist": Rounds.TWISTS.keys()[rng.randi() % Rounds.TWISTS.size()], "with": ""}
	if Mash.has(k):
		var mix: Dictionary = G.flags.get("mix", {}) # once it's mixed it stays mixed, however many dreams there come to be
		if not s.dreams.has(mix.get(k, "")) or mix[k] in IN_IT.get(k, []):
			var l: Array = s.dreams.keys().filter(func(q: String) -> bool: return q != k and Mash.has(q) and not q in IN_IT.get(k, []))
			mix[k] = l[rng.randi() % l.size()]
			G.flags["mix"] = mix
		out["with"] = mix[k]
	return out


func _steps(k: String) -> Array:
	var q := now()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(q.seed)
	var d: Dream = s.dreams[k]
	var id := "r_%s_" % k # not a number: the story can grow, and a saved game has to find its way back
	var out := []
	if q["with"] == "":
		var kinds := ["chase", "clean", "lost", "odd", "count", "stars", "sled"]
		for i in 2: out += r._job(kinds.pop_at(rng.randi() % kinds.size()), "%s_%d" % [k, i], rng)
		return out
	var m := r.mash
	var b: Dream = s.dreams[q["with"]]
	out.append({"id": id + "other", "goal": "See who that is", "sub": "Somebody's lost. This didn't happen last time.", "at": "@" + b.guest, "start": _within_reach.bind(b.guest), "do": m._lost.bind(Mash.say(Mash.MIND[b.key].lost, Mash.MIND[k], b.guest))})
	var kinds := ["tears", "sort", "chase", "hold"]
	var whole := not k in Mash.PIECES
	if not whole: kinds.erase("hold")
	for i in 1 if whole else 2:
		var j: String = kinds.pop_at(rng.randi() % kinds.size())
		out += m._job(j, id + j, rng.randi())
	if whole: out += m._job("walk", id + "walk", rng.randi())
	return out


## By now there may be a wall between you, or a river that wasn't there.
func _within_reach(who: String) -> void:
	var id := "@" + who
	if g.place.things.has(id):
		var to: Vector3 = g.place.things[id].at * Vector3(1, 0, 1)
		var way := g.place.path(g.you.position, to)
		if not way.is_empty() and way[-1].distance_to(to) < 1.2: return
		if g.place.folk.has(who): g.place.drop(who)
		else: g.place.remove(id)
	r.mash._put_other(r._spots(3, int(now().seed) + 3, 6.0)[1])


# ---------------------------------------------------------------- in a dream

func dress(d: Dream) -> void:
	r.chase = null
	r._things = {}
	if now()["with"] != "": r.mash.dress(d)


func arrive() -> void:
	var q := now()
	if q.key == LAST: return
	if q["with"] != "":
		r.mash.arrive()
		_met(q)
	leave_note()


## One in every dream, till it's found. If it was missed in the story, it's still there on the rounds.
func leave_note() -> void:
	var q := r.now()
	if int(G.flags.get("notes", 0)) == 0: g.bark("There's a bit of paper in here somewhere. I can hear it.")
	if G.did("noted_" + q.key) or g.place.things.has("w_note") or int(G.flags.get("notes", 0)) >= NOTES.size(): return # there are more dreams than notes, and the last one's a goodbye
	var at: Vector3 = r._spots(8, int(q.seed) + 90, 12.0)[7]
	s.dream().add("d_note", at.x, at.z, 20, {}, {"id": "w_note", "name": "A folded note", "look": ".", "free": true})
	g.place.things["w_note"].verb = "Read it"
	g.place.things["w_note"].reach = 1.8


func _met(q: Dictionary) -> void:
	var met: Dictionary = G.flags.get("pairs", {})
	met[Mash.pair(q.key, q["with"])] = true
	G.flags["pairs"] = met


func read_note() -> void:
	var key := G.place.trim_prefix("dream_")
	G.done("noted_" + key)
	s.dream().gone("w_note")
	var n := int(G.flags.get("notes", 0))
	G.flags["notes"] = n + 1
	Sound.play("paper")
	await g.talk(["A note, folded small. It's in ballpoint, and it's old.", "\"%s\"" % NOTES[n % NOTES.size()]])
	g.ui.toast("Notes: %d of %d" % [mini(n + 1, NOTES.size()), NOTES.size()], "" if n + 1 != NOTES.size() else "You keep the last one on your wall.", UI.AMBER)
	if n + 1 == NOTES.size(): g.tip(18.0)
	G.save()


# ---------------------------------------------------------------- in town

## They'll each say it once.
func feeling(who: String) -> bool:
	if not on() or not FEELING.has(who) or G.did("felt_" + who): return false
	G.done("felt_" + who)
	await g.talk([[who, FEELING[who]]])
	return true


func notes() -> Array:
	if not on(): return []
	var n := mini(int(G.flags.get("notes", 0)), NOTES.size())
	return [["Notes from whoever had the cart before: %d of %d" % [n, NOTES.size()], n == NOTES.size()]]


func wall(p: Place) -> void:
	if int(G.flags.get("notes", 0)) >= NOTES.size():
		p.put("d_note", 54.0, 4.12, 0, {}, {"id": "lastnote", "name": "A note, pinned up", "free": true, "y": 1.2, "s": 0.7, "look": "\"%s\"" % NOTES[-1]})
