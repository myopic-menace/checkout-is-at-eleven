class_name Between
extends RefCounted
## What goes on between the rooms. Every week some of the guests take to each other, or don't, and it moves on a bit
## every night whether anybody's looking or not. You can have a word, or carry a note, or get it all sorted out in a dream.
## A tie is {a, b, warm, sweet, over, said, day}: warm goes from -4, not speaking, to 4, never apart. It's all in G.flags.between.
## What everybody's like about it is in tempers.gd.

var g: Game
var s: Story
var _marks: Array = [] # what's floating over them, in town
var _t := 0.0
var occasions := Occasions.new(self) # once it's gone as far as it goes

const PAIRS := 4
## Where two people might stand about: [x, z, which way] for each of them, and how far they get from each other when they're not speaking
const PLACES := [[[25.2, 19.6], [26.7, 19.6]], [[88.6, 24.0], [89.8, 25.2]], [[29.0, 47.6], [30.5, 47.6]], [[20.6, 27.2], [22.0, 26.4]], [[57.2, 39.4], [58.6, 39.4]], [[72.6, 20.8], [74.0, 20.8]]]


func on() -> bool: return G.step_id == "rest" or s.rounds.on() and G.flags.has("between") # it starts once the story's been told
func all() -> Array: return G.flags.get("between", {}).get("ties", [])
func busy_() -> float: return float(G.flags.get("sand_ties", 1.0))
func named(k: String) -> String: return s.dreams[k].own
func key_of(who: String) -> String:
	for k: String in Tempers.ALL: if s.dreams[k].own == who: return k
	return ""


## The one they're in, if they're in one.
func tie(k: String) -> Dictionary:
	for q: Dictionary in all(): if q.a == k or q.b == k: return q
	return {}


func other(q: Dictionary, k: String) -> String: return q.b if q.a == k else q.a


## "row", "pals", "sweet" or, when it could go either way, "new"
func kind(q: Dictionary) -> String:
	if int(q.warm) < 0: return "row"
	return "sweet" if q.sweet else "pals" if int(q.warm) > 0 else "new"


func words(q: Dictionary) -> String:
	var w := int(q.warm)
	if q.sweet: return "Not speaking. It's because they'd like to" if w < 0 else ["Being very careful near each other", "Sweet on each other", "Walking out together", "Walking out together", "Can't be told apart in a dark lobby"][w]
	return ["Nodding, so far", "Getting on", "Getting on", "Thick as thieves", "Never apart"][w] if w >= 0 else ["", "A bit short with each other", "Having words", "Not speaking", "Not speaking, loudly"][-w]


## Somebody they'd have in their dream, if there's anybody.
func friend(k: String) -> String:
	var q := tie(k)
	return other(q, k) if on() and not q.is_empty() and int(q.warm) >= 2 else ""


# ---------------------------------------------------------------- how it goes, night by night

## Told every morning. Any nights that have gone by since it was last asked get lived through now.
func wake() -> void:
	if not on(): return
	var day: int = s.rounds.season.rested()
	var b: Dictionary = G.flags.get("between", {})
	if b.is_empty() or int(b.n) != day / 7: b = _draw(day / 7, b)
	while int(b.day) < day:
		b.day = int(b.day) + 1
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("between%d%s" % [int(b.day), b.salt])
		for q: Dictionary in b.ties: _night(q, rng)
	G.flags["between"] = b
	for q: Dictionary in b.ties: _been(q)
	mark()


## What they've been to each other, for when it's blown over and somebody asks.
func _been(q: Dictionary) -> void:
	if kind(q) != "new": q["was"] = kind(q)


func _draw(n: int, was: Dictionary) -> Dictionary:
	var b := {"n": n, "day": n * 7, "ties": [], "past": was.get("past", []), "known": was.get("known", {}), "salt": was.get("salt", "%s%d" % [G.called, randi() % 100000])}
	for q: Dictionary in was.get("ties", []): # how they left it
		b.past.push_front({"a": q.a, "b": q.b, "warm": q.warm, "sweet": q.sweet, "n": was.n})
	while b.past.size() > 40: b.past.pop_back()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("ties%d%s" % [n, b.salt])
	var left: Array = Tempers.ALL.keys()
	var many := clampi(roundi(PAIRS * busy_()), 0, 6)
	var back: Array = G.flags.get("bags", {}).get("back", []) # who's coming to swap their suitcases
	while b.ties.size() < many and left.size() > 1:
		var a: String = left.pop_at(rng.randi() % left.size())
		var c: String = left.pop_at(rng.randi() % left.size())
		if b.ties.is_empty() and back.size() == 2:
			left.append_array([a, c])
			a = back[0]
			c = back[1]
			left.erase(a)
			left.erase(c)
			G.flags.bags.erase("back")
		var q := {"a": a, "b": c, "warm": [-3, -2, -1, 0, 1, 1, 2][rng.randi() % 7], "sweet": false, "over": rng.randi() % 1000, "said": "", "day": -1}
		for old: Dictionary in b.past: # they've met
			if [old.a, old.b] in [[a, c], [c, a]]:
				q.warm = clampi(int(old.warm), -2, 2)
				q.sweet = old.sweet
				break
		if _might(q) and int(q.warm) == 1 and rng.randf() < 0.5: q.sweet = true
		q.said = _news(q, "sweet" if q.sweet else "row" if int(q.warm) < 0 else "pals" if int(q.warm) > 0 else "met", rng.randi())
		b.ties.append(q)
	return b


func _might(q: Dictionary) -> bool: return Tempers.ALL[q.a].get("heart", true) and Tempers.ALL[q.b].get("heart", true) and [q.a, q.b] != ["orbit", "garden"] and [q.a, q.b] != ["garden", "orbit"]


## What went on after lights out.
func _night(q: Dictionary, rng: RandomNumberGenerator) -> void:
	var w := int(q.warm)
	var luck := rng.randf()
	var pick := rng.randi()
	q.over = int(q.over) + 1
	if luck < 0.4 / maxf(0.4, busy_()): return
	if luck < 0.5 and w >= 0: # out of a clear sky
		q.warm = -2 if w < 3 else -1
		q.said = _news(q, "row", pick)
	elif w < 0:
		if rng.randf() < 0.45 + s.manner.level("cozy") * 0.1:
			q.warm = w + 1 if w < -1 else 1
			q.said = _news(q, "thaw" if w < -1 else "made", pick)
		else:
			q.warm = maxi(-4, w - 1)
			q.said = _news(q, "worse", pick)
	else:
		if w >= 2 and not q.sweet and _might(q) and rng.randf() < 0.4:
			q.sweet = true
			q.said = _news(q, "spark", pick)
		else: q.said = _news(q, "sweet" if q.sweet else "pals", pick)
		q.warm = mini(4, w + 1)


func thing(k: String, i: int) -> String:
	var l: Array = Mash.MIND[k].things
	var t: String = l[i % l.size()][3]
	return t.left(1).to_lower() + t.substr(1)


func fill(t: String, a: String, b: String, i := 0) -> String:
	var by := {"a": named(a), "b": named(b), "ta": thing(a, i), "tb": thing(b, i / 3), "sa": Mash.MIND[a].stuff, "sb": Mash.MIND[b].stuff}
	for k: String in by.keys(): by[k.to_upper()] = str(by[k]).to_upper() # Biscuit only talks loudly
	return t.format(by)


## What somebody's got to say about how it's going. Their own ways of putting it first, and then the ones anybody might, before any of it comes round again.
func _of_them(k: String, w: String, i: int) -> String:
	var l: Array = Tempers.NEW if w == "new" else Tempers.ALL[k][w]
	var n := l.size()
	if w != "new": l = l + Tempers.ANYBODY[w]
	var said: Dictionary = G.flags.get_or_add("tie_said", {})
	var key := k + " " + w
	var had: Array = said.get(key, [])
	if had.size() >= l.size(): had = [had.back()]
	var free := range(l.size()).filter(func(j: int) -> bool: return not float(j) in had and not j in had)
	var own := free.filter(func(j: int) -> bool: return j < n)
	var j: int = own[i % own.size()] if not own.is_empty() else free[(i + hash(key)) % free.size()]
	said[key] = had + [j]
	return l[j].to_upper() if k == "dog" else l[j]


func _news(q: Dictionary, what: String, i: int) -> String:
	return fill(Fresh.of(Tempers.NEWS[what]), q.a if i % 2 else q.b, q.b if i % 2 else q.a, i / 7)


## Moves it along, and says so.
func nudge(q: Dictionary, by: int, what := "") -> void:
	var was := kind(q)
	q.warm = clampi(int(q.warm) + by, -4, 4)
	if int(q.warm) == 0 and by > 0: q.warm = 1 # there's no such thing as nearly making up
	if what != "": q.said = what
	var now := kind(q)
	if now != was and was == "row":
		g.ui.toast("%s and %s have made it up" % [named(q.a), named(q.b)], words(q) + ".", UI.PINK)
		Sound.play("good", -4.0)
		g.tip(3.0)
	elif by > 0 and int(q.warm) >= 3 and not q.sweet and _might(q) and int(q.over) % 3 == 0:
		q.sweet = true
		q.said = _news(q, "spark", int(q.over))
		g.ui.toast("%s and %s" % [named(q.a), named(q.b)], "Something's changed. They've both gone pink.", UI.PINK)
	elif by != 0: g.ui.toast("%s and %s" % [named(q.a), named(q.b)], words(q) + ".", UI.TEAL if by > 0 else UI.DIM)
	mark()


# ---------------------------------------------------------------- having a word

const WAYS := ["joke", "tea", "plain", "quiet"]
const SAY := ["Make them laugh.", "Put the kettle on.", "Say it straight.", "Don't say anything. Just stand there."]
const ALSO := {"joke": ["You do the one about the two owls. You do the voices.", "You tell them the one that Otis told you. You get the end first. It's better."], "tea": ["You put the kettle on, and you turn the handles so they're both pointing in.", "You do two cups, and one plate. There's a cookie on it. There's only the one. That's how you get people talking."],
	"plain": ["You tell them. It takes about four seconds. They'd been not telling each other for days.", "You say it the way you'd say that somebody's got their shirt on inside out."], "quiet": ["You don't say a word. You straighten a lampshade. Everybody looks at the lampshade.", "You just stop there for a bit, being somebody who isn't in a hurry."]}
const DID := {"joke": "You tell them the one about the bath and the bishop.", "tea": "You find a kettle. There's always a kettle. You do two cups, and you put them down quite close together.", "plain": "You tell them what you'd want to be told.", "quiet": "You don't say anything. You stand there. You're quite good at it."}


func known(k: String) -> Dictionary: return G.flags.get("between", {}).get("known", {}).get(k, {})


func _learn(k: String, way: String, v: int) -> void:
	var all_: Dictionary = G.flags.between.known
	if not all_.has(k): all_[k] = {}
	all_[k][way] = v


## Everybody's got a way they like to be talked to, and one they don't. What's worked before is on Otis's board.
func word(q: Dictionary, k: String) -> void:
	var o := other(q, k)
	var home := await _over(named(k), named(o))
	var i := await g.ask("You", "%s and %s. How do you put it?" % [named(k), named(o)], SAY)
	var way: String = WAYS[i]
	await g.talk([Fresh.of([DID[way]] + ALSO[way])])
	var sum := 0
	for who: String in [k, o]:
		var v := 1 if Tempers.ALL[who].love == way else -1 if Tempers.ALL[who].hate == way else 0
		_learn(who, way, v)
		sum += v
		var l: Array = Tempers.ALL[who].yes if v > 0 else Tempers.ALL[who].no if v < 0 else Tempers.EH
		if v != 0 or who == k: await g.talk([[named(who), fill(l[(int(q.over) + i) % l.size()], who, o if who == k else k, int(q.over))]])
	nudge(q, [-1, -1, 1, 1, 2][sum + 2], "Housekeeping had a word. %s" % ["It didn't help. Everybody was very polite about it.", "One of them's stopped listening.", "It might have done something. It's hard to tell with people.", "It went in. You could see it go in.", "Whatever it was, it was the right thing."][sum + 2])
	_back(home)


## Whoever's in it, over to where the talking is. It's their dream, they can turn up where they like. Says where they were.
func _over(who: String, by: String) -> Array:
	if g.robot or not g.place.things.has("@" + who) or not g.place.things.has("@" + by): return []
	var n: Node3D = g.place.things["@" + who].node
	var there: Node3D = g.place.things["@" + by].node
	if n.position.distance_to(there.position) < 5.0: return []
	var right := g.stage.cam.global_basis.x
	for q: Array in [[right, -1.3], [right, 1.3], [right, -2.2], [right, 2.2]]:
		var to: Vector3 = there.position + q[0] * q[1]
		if to.distance_to(g.you.position) < 1.0 or g.place.hits(to, 0.4) or absf(g.place.floor_at(to) - g.place.floor_at(there.position)) > 0.3: continue
		var out := [n, n.position, n.rotation, n.get("pose")]
		n.position = Vector3(to.x, g.place.floor_at(to), to.z)
		if n is Person:
			n.pose = "stand"
			n.face_to(there.position)
		g.cart_aside(n)
		await _pop(n)
		return out
	return []


## And home again.
func _back(home: Array) -> void:
	if home.is_empty() or not is_instance_valid(home[0]): return
	home[0].position = home[1]
	home[0].rotation = home[2]
	if home[0] is Person: home[0].pose = home[3]


func _pop(n: Node3D) -> void:
	var full := n.scale
	n.scale = full * 0.05
	Sound.play("boing", -10.0, 1.3)
	var t := n.create_tween()
	t.tween_property(n, "scale", full, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished


## Whether they had anything to say about it. Told when you talk to somebody in town.
func chat(who: String) -> bool:
	if not on() or who == "": return false
	wake()
	var k := key_of(who)
	var q := tie(k) if k != "" else {}
	if k != "" and G.flags.get("note", {}).get("to", "") == k: # whoever it's from might have been last week's, and it's still a note
		await _deliver(_theirs(q, k), k)
		return true
	if who == "Nell" and G.flags.get("bags", {}).has("a") and s.rounds.season.rested() > int(G.flags.bags.day) + 1:
		await _bags_home()
		return true
	if q.is_empty(): return await _gossip(who)
	var o := other(q, k)
	var day: int = s.rounds.season.rested()
	var id := "tie_%s%d" % [k, day]
	if s._seen_lines.has(id): return false
	s._seen_lines[id] = 1
	var after := occasions.since(q, k) if day % 2 == 0 else []
	await g.talk(after if not after.is_empty() else [[who, fill(_of_them(k, kind(q), int(q.over)), k, o, int(q.over))]])
	if await occasions.on(q, k):
		q.day = day
		return true
	if int(q.day) == day: return true
	if (hash(id) + int(q.over)) % 3 == 0 and not G.flags.has("note"):
		q.day = day
		await _hand(q, k)
		return true
	var i := await g.ask("You", "Do you want to get into it?", ["Have a word.", "Leave them to it."])
	if i == 0:
		q.day = day
		await word(q, k)
	G.save()
	return true


# ---------------------------------------------------------------- carrying notes

func _hand(q: Dictionary, k: String) -> void:
	var o := other(q, k)
	var i := await g.ask(named(k), fill(["You're going past %s, aren't you? Would you take this?", "I've written it down. I can't say it. Would you give it to %s?", "It's only a note. It's for %s. It's only a note."][int(q.over) % 3] % named(o), k, o), ["Give it here.", "You'd better take it yourself."])
	if i == 1:
		await g.talk(["They look at it. They look at the door. They put it back in their pocket, and it stays there, being a note."])
		return
	G.flags["note"] = {"from": k, "to": o, "n": int(q.over), "kind": kind(q)}
	Sound.play("paper")
	g.ui.toast("A note for %s" % named(o), "From %s. It's folded very small." % named(k), UI.AMBER)
	G.save()


## How it is between them and whoever the note's from, whatever week it was written.
func _theirs(q: Dictionary, k: String) -> Dictionary:
	var from: String = G.flags.note.from
	if not q.is_empty() and other(q, k) == from: return q
	for old: Dictionary in G.flags.between.past:
		if [old.a, old.b] in [[k, from], [from, k]]: 
			old.merge({"over": int(G.flags.note.n), "said": "", "day": -1}) # so that it's remembered how this went
			return old
	return {"a": from, "b": k, "warm": 0, "sweet": false, "over": int(G.flags.note.n), "said": "", "day": -1}


func note_words() -> String:
	var n: Dictionary = G.flags.note
	var l: Array = Tempers.NOTES[n.kind]
	return fill(l[int(n.n) % l.size()], n.from, n.to, int(n.n))


func _deliver(q: Dictionary, k: String) -> void:
	var n: Dictionary = G.flags.note
	var read := false
	var how := -1
	while how < 0:
		var i := await g.ask("You", "%s's note, for %s." % [named(n.from), named(k)], ["Hand it over."] + (["Read it first."] if not read else []) + ["Add a kiss at the bottom.", "Say it was lost."])
		if not read and i == 1:
			read = true
			Sound.play("paper")
			await g.talk(["\"%s\"" % note_words()])
			continue
		how = i if i == 0 else i - 1 if not read else i
	var words_ := note_words()
	G.flags.erase("note")
	q.day = s.rounds.season.rested()
	var row: bool = n.kind == "row"
	match how:
		0:
			await g.talk(["%s reads it. It takes a while, for something that size." % named(k), [named(k), fill(["\"%s\"... Well. That's a bit more like it.", "Oh. It says \"%s\". In ink.", "I'll keep this. \"%s\" It's going in my shoe."][int(n.n) % 3] % _short(words_), k, n.from)]])
			nudge(q, 1, fill("{b} sent a note, and {a} has read it nine times.", k, n.from))
		1:
			Sound.play("pop")
			var good: bool = int(n.n) % 2 == 0 or q.sweet
			await g.talk(["You do a small x. It looks lonely, so you do another one.", [named(k), "There's kisses on it." if good else "Is this... are these kisses? From %s?" % named(n.from)]] + (["They fold it up again. They're smiling at the wall."] if good else ["They hold it a little further away. They look at it with the other eye."]))
			nudge(q, 2 if good else -1, fill("There were kisses on {b}'s note. {b} says it wasn't {b}." if not good else "There were kisses on {b}'s note, and nobody's owned up.", k, n.from))
		_:
			await g.talk(["You say it must have blown away.", [named(k), "Was it a nice one?"], ["You", "..."], [named(k), "It's all right. I'll ask."] if row else [named(k), "Oh. Never mind. Never mind!"]])
			nudge(q, 1 if row and int(n.n) % 3 == 0 else -1, fill("{b}'s note got lost, so {a} had to go and ask." if row else "{b}'s waiting to hear about a note. {a} never had one.", k, n.from))
	G.save()


func _short(t: String) -> String:
	var i := t.find(". ", 14)
	return (t.left(i) if i > 0 else t).trim_suffix(".")


## Somebody who isn't in it, and has an opinion. Once a day each.
func _gossip(who: String) -> bool:
	if who not in Tempers.TELLERS or all().is_empty() or s._seen_lines.has("told_%s%d" % [who, s.rounds.season.rested()]): return false
	s._seen_lines["told_%s%d" % [who, s.rounds.season.rested()]] = 1
	var q: Dictionary = all()[(hash(who) + s.rounds.season.rested()) % all().size()]
	var l: Array = Tempers.TELLERS[who]
	await g.talk([[who, fill(l[s.rounds.season.rested() % l.size()], q.a, q.b)], [who, q.said]])
	return true


# ---------------------------------------------------------------- in town

func guests(here: Dictionary) -> void:
	if not on(): return
	wake()
	var part := s.town.part()
	for i in all().size():
		var q: Dictionary = all()[i]
		var at: Array = PLACES[(i + s.rounds.season.rested() + (0 if part == "am" else 2)) % PLACES.size()]
		if "bag" in [q.a, q.b]: at = [[36.9, 14.8], [38.9, 15.3]] if q.a == "bag" else [[38.9, 15.3], [36.9, 14.8]] # Cal's not to be moved
		var mid := (Vector2(at[0][0], at[0][1]) + Vector2(at[1][0], at[1][1])) / 2.0
		for j in 2:
			var who := named([q.a, q.b][j])
			if not here.get(who, []).is_empty(): continue # they're wanted somewhere
			if who == "Cal": continue
			var p := Vector2(at[j][0], at[j][1])
			var off := (p - mid).normalized()
			if int(q.warm) < 0: p += off * 0.9
			var face := off if int(q.warm) < 0 else -off # back to back
			var turn := rad_to_deg(atan2(face.x, face.y))
			if int(q.warm) >= 0: turn = lerpf(turn, 0.0, 0.35) if absf(turn) < 170 else turn
			here[who] = [p.x, p.y, turn]


	if G.flags.has("note"): # whoever's to have it is about, whether or not they're one of this week's
		var to := named(G.flags.note.to)
		if not here.has(to) and to != "Cal" and not Town.SPOTS.has(to): here[to] = [58.6, 23.4, 30]


## What hangs over two people, for anybody who's looking.
func mark() -> void:
	for m: Array in _marks: if is_instance_valid(m[0]): m[0].queue_free()
	_marks = []
	var p: Place = s.town.p
	if p == null or not is_instance_valid(p) or not on() or not p.is_inside_tree() or G.place != "town": return
	occasions.dress()
	for q: Dictionary in all():
		var a: Person = p.folk.get(named(q.a))
		var at := Vector3.ZERO
		var n := 0
		for k: String in [q.a, q.b]:
			if p.things.has("@" + named(k)):
				at += p.things["@" + named(k)].node.position
				n += 1
		if n < 2 or kind(q) == "new": continue
		var far: float = p.things["@" + named(q.a)].node.position.distance_to(p.things["@" + named(q.b)].node.position)
		if far > 5.0: continue
		var m := Kit.prop("h_mark", {"n": {"row": 0, "pals": 1, "sweet": 2}[kind(q)]})
		p.add_child(m)
		m.position = at / 2.0 + Vector3(0, 2.75, 0)
		_marks.append([m, m.position.y])


func tick(dt: float) -> void:
	_t += dt
	for i in _marks.size():
		var m: Array = _marks[i]
		if not is_instance_valid(m[0]): continue
		m[0].position.y = m[1] + sin(_t * 1.8 + i) * 0.09
		m[0].rotation.y = PI / 4 + sin(_t * 0.9 + i) * 0.35


func errands() -> Array:
	if not on(): return []
	var out := ["@" + named(G.flags.note.to)] if G.flags.has("note") else []
	for q: Dictionary in all(): if occasions.due(q) != "": out.append("@" + named(q.a))
	return out


func notes() -> Array:
	if not on(): return []
	var out := []
	if G.flags.has("note"): out.append(["A note from %s, to give to %s" % [named(G.flags.note.from), named(G.flags.note.to)], false, "at:@" + named(G.flags.note.to)])
	for q: Dictionary in all(): out.append_array(occasions.notes(q))
	for q: Dictionary in all(): out.append(["%s and %s: %s" % [named(q.a), named(q.b), words(q).left(1).to_lower() + words(q).substr(1)], int(q.warm) >= 3])
	return out


# ---------------------------------------------------------------- in their dreams

## Told once the day's rooms are dealt: friends dream together, and they tidy up after each other. People who aren't speaking make a mess.
func deal(out: Array) -> void:
	if not on(): return
	wake()
	for q: Dictionary in out:
		if q.has("as"): continue
		var f := friend(q.key)
		if q.get("with", "") != "" and f != "" and s.rounds.mash.has(f): q["with"] = f
		var w := int(tie(q.key).get("warm", 0))
		if w >= 3 and not q.has("jobs"): q["jobs"] = 2


## Its own part of a round, in place of the first job. Whoever it's with is in there too.
func weave(out: Array, r: Dictionary) -> Array:
	var q := tie(r.key)
	if not on() or q.is_empty() or r.has("as") or r.get("with", "") != "": return out
	var o := other(q, r.key)
	var mine := []
	var put := false
	for st: Dictionary in out:
		if st.id.begins_with("r_0"):
			if not put: mine += _part_of(q, r.key, o, int(r.seed))
			put = true
			continue
		mine.append(st)
	return mine


func _part_of(q: Dictionary, k: String, o: String, a: int) -> Array:
	var who := named(o)
	var me := named(k)
	var ids := ["r_t_0", "r_t_1", "r_t_2"]
	var meet := {"id": "r_tw", "goal": "Talk to %s" % who, "sub": "%s is in here as well." % who, "at": "@" + who, "start": s.regulars._visit.bind(who, a), "do": _meet.bind(k, o)}
	match kind(q):
		"row": return [{"id": "r_t", "goal": "Clear up what's been said", "sub": "It's all still hanging there. It wants the vacuum.", "at": ids, "tool": "vacuum", "start": _hang.bind(ids, a), "do": _unsaid.bind(k, o)}, meet]
		"sweet": return [{"id": "r_t", "goal": "Pick something for %s" % who, "sub": "%s can't choose. There's three that'd do." % me, "at": ids, "verb": "Pick it", "start": _bloom.bind(ids, a), "do": _picked}, meet]
	return [{"id": "r_t", "goal": "Find what they need", "sub": "%s and %s are making something. They won't say what." % [me, who], "at": ids, "verb": "Pick it up", "start": _bits.bind(ids, k, o, a), "do": _bit}, meet]


func _hang(ids: Array, a: int) -> void:
	var l := s.rounds._spots(3, a + 71, 8.0)
	for i in 3:
		if G.did("r_t:" + ids[i]) or g.place.things.has(ids[i]): continue
		s.dream().add("h_words", l[i].x, l[i].z, 45, {"n": i}, {"id": ids[i], "name": "Something that was said", "fix": true, "free": true, "look": "It's still hanging in the air. It's got quite sharp corners."})
		g.place.things[ids[i]].reach = 2.4


func _unsaid(id: String, k: String, o: String) -> void:
	Sound.play("vacuum", -4.0)
	var l: Array = Tempers.WORDS
	await g.talk([fill(l[(int(G.flags.round.seed) + int(id.right(1)) * 5) % l.size()], k, o, int(id.right(1)))])
	s.dream().gone(id)


func _bloom(ids: Array, a: int) -> void:
	var l := s.rounds._spots(3, a + 73, 8.0)
	for i in 3:
		if G.did("r_t:" + ids[i]) or g.place.things.has(ids[i]): continue
		s.dream().add("h_bloom", l[i].x, l[i].z, 45, {"n": (a + i) % 5}, {"id": ids[i], "name": Tempers.BLOOMS[(a + i) % 5][0], "free": true})
		g.place.things[ids[i]].reach = 1.9


func _picked(id: String) -> void:
	Sound.play("pop")
	await g.talk([Tempers.BLOOMS[(int(G.flags.round.seed) + int(id.right(1))) % 5][1]])
	s.dream().gone(id)


func _bits(ids: Array, k: String, o: String, a: int) -> void:
	var l := s.rounds._spots(3, a + 77, 8.0)
	for i in 3:
		if G.did("r_t:" + ids[i]) or g.place.things.has(ids[i]): continue
		var q: Array = Mash.MIND[[k, o, k][i]].things[i]
		s.dream().add(q[0], l[i].x, l[i].z, i * 70 + 20, q[1], {"id": ids[i], "name": q[3], "free": true, "s": q[2], "look": "."})
		g.place.things[ids[i]].reach = 1.9


func _bit(id: String) -> void:
	Sound.play("item")
	g.bark(["That'll be for the middle.", "It says THIS WAY UP on every side.", "They'll want that. I don't know why. They will."][int(id.right(1))])
	s.dream().gone(id)
	await g.wait(0.3)


func _meet(_id: String, k: String, o: String) -> void:
	var q := tie(k)
	if q.is_empty(): return
	var w := kind(q)
	await g.talk([[named(o), fill(_of_them(o, w, int(q.over) + 1), o, k, int(q.over))]])
	if w in ["pals", "new"]:
		var m: Array = Tempers.MADE[int(G.flags.round.seed) % Tempers.MADE.size()]
		var home := await _over(named(k), named(o))
		await g.talk([fill(m[0], k, o), [named(k), fill(m[1], k, o)], [named(o), fill(m[2], o, k)]])
		_back(home)
		nudge(q, 1, fill(m[3], k, o))
	else: await word(q, k)


## What's said on the step about it, once the bed's made.
func bye(r: Dictionary) -> void:
	var q := tie(r.key)
	if not on() or q.is_empty() or r.has("as"): return
	var w := int(q.warm)
	if q.sweet and w >= 2:
		g.tip(2.0)
		await g.talk([fill("There's a flower on the cart. There's another one on the step of {b}'s room. Nobody saw anything.", r.key, other(q, r.key))])
	elif w >= 3: await g.talk([fill("{b}'s been in already, and done the towels. They're folded into a shape. It might be both of them.", r.key, other(q, r.key))])


# ---------------------------------------------------------------- Sunday, and the paper

## How they left it, told as the week's put away.
func sum_up() -> void:
	if all().is_empty(): return
	var out := ["That's the week. People are bringing their bags out."]
	var used := []
	for q: Dictionary in all():
		var l: Array = (Tempers.STAYED if _stays(q) else Tempers.END)["sweet" if q.sweet and int(q.warm) > 0 else "pals" if int(q.warm) > 1 else "row" if int(q.warm) < 0 else q.get("was", "new")]
		for i in l.size(): # nobody says goodbye the way the last two did
			var said := fill(l[(int(q.over) + i) % l.size()], q.a, q.b, int(q.over))
			if not used.has(l[(int(q.over) + i) % l.size()]) or i == l.size() - 1:
				used.append(l[(int(q.over) + i) % l.size()])
				out.append(said)
				break
	await g.talk(out)
	if G.flags.get("bags", {}).has("a"): await _bags_home() # nobody asked Nell all week
	await _labels()
	var good := all().filter(func(q: Dictionary) -> bool: return int(q.warm) >= 3).size()
	if good > 0: g.tip(good * 2.5)
	if good >= 3: g.postcard()


## One of them lives here, and isn't going anywhere.
func _stays(q: Dictionary) -> bool: return Tempers.HERE.has(q.a) or Tempers.HERE.has(q.b)


## The last thing anybody does for the week's guests. It's not always the right thing.
func _labels() -> void:
	var l := all().filter(func(q: Dictionary) -> bool: return not _stays(q))
	if l.is_empty(): return
	l.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x.warm) < int(y.warm)) # whoever needs it most
	var q: Dictionary = l[0]
	await g.talk(["There are two suitcases left by the bus, the same size and the same brown. The labels have come off.", fill("One label says {a}. The other one says {b}. The driver's looking at his watch.", q.a, q.b)])
	var i := await g.ask("You", "You've got a label in each hand.", ["Put them on right.", "Put them on wrong.", fill("Write \"{a} and {b}\" on both.", q.a, q.b)], 0)
	Sound.play("paper")
	await g.talk([fill(["{a} checks the label, and {b} checks the label. You can't fault it. They both look a bit let down.", "You've never done a thing like that in your life. The bus goes off down the hill, with {a}'s pajamas on their way to {b}'s house.", "{b} looks at the suitcase, and {a} looks at the suitcase. Nobody says anything. They both get hold of the handle."][i], q.a, q.b)])
	if i == 0: return
	if not G.flags.has("bags"): G.flags["bags"] = {}
	G.flags.bags.merge({"a": q.a, "b": q.b, "how": i, "kind": kind(q), "over": int(q.over), "day": s.rounds.season.rested()}, true)


## What came of it.
func _bags_home() -> void:
	var q: Dictionary = G.flags.bags
	var said: Array
	if int(q.how) == 1:
		said = [["Nell", fill("I've had {a} on the line, sugar. They got home, and they opened the suitcase, and it was {b}'s. It had {tb} in it.", q.a, q.b, int(q.over))], ["You", "Oh no."]]
		said.append(["Nell", {"row": "They weren't speaking. So they've been not speaking long distance. Three hours, last night. You could hear them both breathing.", "sweet": "They're going to meet halfway, and swap. They got a map out. Halfway's here."}.get(q.kind, "They've called each other every night since, to arrange to swap back. They're being very thorough.")])
	else:
		said = [["Nell", fill("{a} called, sugar. Nobody could tell whose suitcase was whose. So {a} took them both, and {b} got off the bus after them.", q.a, q.b)], ["You", "And?"], ["Nell", fill("{b}'s still there. They've unpacked one, to see. It had {ta} in it. That didn't settle anything.", q.a, q.b, int(q.over))]]
	await g.talk(said + [["Nell", "They'd like to know who did the labels."], ["You", "..."], ["Nell", "I said I couldn't think, sugar. They've booked for next week. The pair of them."]])
	for old: Dictionary in G.flags.get("between", {}).get("past", []):
		if [old.a, old.b] in [[q.a, q.b], [q.b, q.a]]:
			old.warm = 2
			break
	G.flags["bags"] = {"back": [q.a, q.b]}


func headlines() -> Array:
	var out := []
	var used := [] # not the same goose twice in one paper
	for q: Dictionary in all().slice(0, 3):
		var l: Array = Tempers.PAPER[kind(q)]
		var i: int = (int(q.over) + hash(q.a) + G.day) % l.size()
		for n in l.size(): if l[i] in used: i = (i + 1) % l.size()
		used.append(l[i])
		out.append(fill(l[i], q.a, q.b, int(q.over)))
	return out


## For the page: who's who this week, and how it went before.
func board() -> Dictionary:
	wake()
	var rows := []
	for q: Dictionary in all(): rows.append({"a": named(q.a), "b": named(q.b), "kind": kind(q), "warm": int(q.warm), "words": words(q), "said": q.said, "ka": known(q.a), "kb": known(q.b)})
	var past := []
	for q: Dictionary in G.flags.get("between", {}).get("past", []): past.append({"a": named(q.a), "b": named(q.b), "kind": "sweet" if q.sweet and int(q.warm) > 0 else kind(q), "n": int(q.n) + 1})
	return {"rows": rows, "past": past}
