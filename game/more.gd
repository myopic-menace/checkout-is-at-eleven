class_name More
extends RefCounted
## Four more kinds of job for the rounds, so that a week of them isn't the same three things: somebody hiding, things that have
## to be fetched in the right order, a mug that wants carrying carefully, and a bet to settle. rounds.gd deals them out.
## Each is told `id`, which its steps are named after, and `a`, a number that everything about it comes from.

const KINDS := ["hide", "order", "steady", "bet"]
## What there is to be put in order: [what it's called, the prop, how it's made, its size]
const THINGS := [["ball", "d_ball", {"r": 0.5}, 1.0], ["suitcase", "suitcase", {}, 1.2], ["odd sock", "d_oddsock", {"n": 1}, 1.6], ["paper boat", "d_paperboat", {}, 1.1], ["bone", "d_bone", {}, 1.6], ["lamp", "lavalamp", {}, 1.2], ["trophy", "trophycup", {}, 1.2],
	["snow globe", "d_globe", {"n": 2}, 1.8], ["umbrella", "d_umbrella", {"c": "f0b040"}, 0.9], ["mitten", "d_mitten", {"c": "ff7ab0", "face": 1}, 0.8], ["fried egg", "d_egg", {}, 1.0], ["star", "d_star", {"c": "ffe08a", "s": 1.6}, 1.0]]
## Ways of saying it. Only one order fits each: a, b, c, d.
const CLUES := ["Start with the {a}. The {d} goes after the {c}, and the {c} goes after the {b}.", "The {b} goes right after the {a}. The {c} isn't first, and the {d}'s last.", "The {d}'s last. The {c} goes right after the {b}, and the {a} goes before them both.",
	"The {c} is third. The {b} goes right after the {a}, and the {d} goes after the {c}.", "The {a} and the {d} are at the two ends. The {d} isn't first. The {b} won't stand next to the {d}.", "Nothing goes before the {a}. Nothing goes after the {d}. The {c} goes right before the {d}."]
const WHY := [["I'm packing. It only shuts if it goes in the right way around.", "It SHUT! Hear that? That's a zipper that's at peace."], ["It's a parade. It's only got four things in it, so they'd better not be in the wrong order.", "Look at them GO. I'd wave, but I'm crying."], ["It's a recipe. Don't ask what for. It's got a lamp in it, some days.", "Oh, that's coming along. Eleven hours in a low drawer, and don't open it to look."],
	["I'm telling it as a story. In the wrong order, the ending happens in the middle, and nobody knows when to clap.", "...and they all lived in a cupboard. The end. You were a lovely audience."], ["It's how I get to sleep. I go through them, one at a time. I've lost my place.", "That's it. That's the... that's... zzz."],
	["They're the directions to my house. I drew them as things. I don't know why I didn't use streets.", "I'm HOME. I'm not, but I know how I'd get there."], ["I'm introducing them to each other. If you do it out of order, somebody has to meet the same lamp twice.", "They're getting ON. I think there's going to be a wedding."], ["It's a tune. Each one's a note. I've only got four. It's a short tune.", "Did you hear it? No. It's not that sort of tune. It was lovely, though."], ["It's my family, by height. They all say they're the tall one.", "Look at that. You could hang that over a fireplace. They'd argue about which."]]
const NOT_NEXT := ["Not that one yet. It gets back in line, and it doesn't make a fuss.", "It's too soon for that. It says it'll wait. It's brought a book.", "That one's later. It's flattered to be asked.", "No. It had started to get up, too. It sits down again as if it was only stretching.", "That's not next. It points at the one that is, behind its hand. You don't catch it."]
const FOUND := ["You FOUND me! And I'd gotten as far as being furniture!", "Was it the breathing? It's always the breathing.", "I'd forgotten I was hiding. I thought everybody else was.", "Best of three? No? I'll stay here, then. I like it here."]
const GIGGLES := ["(Somebody's giggling.)", "(Somebody shushes themselves.)", "(\"They'll never look here,\" says somebody.)", "(Somebody's holding their breath. They're not good at it.)", "(Somebody says \"nobody\".)"]
const STAKES := ["Loser has to be the pillow.", "Loser has to tell the squirrel.", "There's a button on it. It's a GOOD button.", "Loser does the dishes. We don't have any dishes. We'd have to get some.", "Winner gets to be right. We've only got the one.", "Loser has to go first, next time it's dark.", "We've bet a sandwich. We've eaten the sandwich. It's the principle, now."]

static var only := [] # what every room's jobs are, for a robot that wants to try them

var g: Game
var s: Story
var r: Rounds
var _hid: Node3D
var _next := 0.0
var _hint := ""
var _mug: Node3D
var _hot := 1.0
var _said := 0.0


func job(k: String, id: String, a: int) -> Array:
	var callers: Array = Rounds.CALLERS
	var them: String = callers[a % callers.size()]
	match k:
		"hide": return [{"id": id, "goal": "Find %s" % them, "sub": "It's hide and seek. Nobody asked you. You're it.", "start": _hide.bind(them, a), "live": _seek.bind(them), "bot": _hidden, "do": _spotted.bind(them, a)}]
		"order":
			var l := four(a)
			var clue := clue_of(a)
			var ids := range(4).map(func(i: int) -> String: return "%s_%d" % [id, i])
			var out := [{"id": id, "goal": "See what %s wants" % them, "at": "@" + them, "start": r._put_caller.bind(them, a), "do": _asked.bind(them, clue, a)}]
			for i in 4: out.append({"id": id + "_p%d" % i, "goal": "Fetch the %s one" % ["first", "second", "third", "last"][i], "sub": clue, "at": ids.slice(i), "one": true, "right": ids[i], "hide": true, "verb": "This one", "start": _put_four.bind(ids, i, l, them, a), "do": _fetched.bind(ids[i], i, them, a)})
			return out
		"steady":
			var to: String = s.dreams[r.now().key].guest
			return [{"id": id, "goal": "Fetch %s's cocoa" % to, "sub": "It's over there. Of course it's over there.", "at": id, "verb": "Pick it up", "start": _pour.bind(id, a), "do": _lifted.bind(id)},
				{"id": id + "_b", "goal": "Carry it back to %s" % to, "start": _carry, "live": _steady.bind(to), "bot": _home.bind(to), "arrow": func() -> Vector3: return _home(to) + Vector3(0, 2.4, 0), "do": _drunk.bind(to)}]
	var other: String = callers[(a + 1 + (a / 16) % (callers.size() - 1)) % callers.size()]
	return [{"id": id, "goal": "Settle a bet", "sub": "%s and %s have got a button on it." % [them, other], "at": "@" + them, "start": _put_both.bind(them, other, a), "do": _bet.bind(them, other, a)}]


## Another dream, or another game. Nothing's in your hands.
func let_go() -> void:
	if is_instance_valid(_mug): _mug.queue_free()
	_mug = null
	_hid = null


# ---------------------------------------------------------------- hide and seek

func _hide(them: String, a: int) -> void:
	_next = 0.6
	_hint = ""
	if g.place.things.has("@" + them): # it lives here, so it knows all the good places
		_hid = g.place.things["@" + them].node
		g.place.things["@" + them].use = true
		return
	var at: Vector3 = r._spots(4, a + 41, 14.0)[3]
	_hid = s.dream().being(them, at.x, at.z, 45, 0.5)


func _hidden() -> Vector3: return _hid.position * Vector3(1, 0, 1) if is_instance_valid(_hid) else g.you.position


func _seek(dt: float, them: String) -> bool:
	if not is_instance_valid(_hid): return false
	var far := _hidden().distance_to(g.you.position * Vector3(1, 0, 1))
	_next -= dt
	if _next <= 0.0 and far < 30.0:
		_next = clampf(far * 0.16, 0.5, 3.2)
		Sound.play("chitter", clampf(-4.0 - far * 0.6, -22.0, -4.0), 1.4)
	var hint := "It's RIGHT THERE." if far < 3.5 else "Boiling." if far < 7.0 else "Warm." if far < 13.0 else "Chilly." if far < 24.0 else "Freezing."
	if hint != _hint:
		if _hint == "Warm." and hint == "Boiling.": g.bark(Fresh.of(GIGGLES), _hid, 1.6)
		_hint = hint
		g.ui.goal("Find %s" % them, "It's hiding. Listen. " + hint)
	return far < 2.0


func _spotted(_id: String, them: String, a: int) -> void:
	Sound.play("win", -6.0)
	if is_instance_valid(_hid) and _hid.scale.x < 0.9: s.dream().grow(_hid, 1.0, 0.4)
	g.tip(1.5)
	await g.talk([[them, Callers.by(them, "hid") if Callers.SAID.has(them) else Fresh.of(FOUND)]])


# ---------------------------------------------------------------- in the right order

## Which four, first to last.
static func four(a: int) -> Array:
	var l := range(THINGS.size())
	var out := []
	var k := absi(a)
	for i in 4:
		out.append(THINGS[l.pop_at(k % l.size())])
		k /= 7
	return out


static func clue_of(a: int) -> String:
	var l := four(a)
	return CLUES[a / 32 % CLUES.size()].format({"a": l[0][0], "b": l[1][0], "c": l[2][0], "d": l[3][0]})


func _asked(_id: String, them: String, clue: String, a: int) -> void: await g.talk([[them, WHY[a / 64 % WHY.size()][0]], [them, clue]])


func _put_four(ids: Array, from: int, l: Array, them: String, a: int) -> void:
	r._put_caller(them, a)
	if range(from, 4).all(func(i: int) -> bool: return g.place.things.has(ids[i])): return
	var at := r._together(4, a + 43)
	for i in range(from, 4):
		if g.place.things.has(ids[i]): continue
		var q: Array = l[i]
		var to: Vector3 = at[(i * 3 + a) % 4] # not laid out in the answer
		s.dream().add(q[1], to.x, to.z, 45, q[2], {"id": ids[i], "name": "The " + q[0], "free": true, "s": q[3], "look": "."})


func _fetched(id: String, right: String, i: int, them: String, a: int) -> void:
	if id != right:
		Sound.play("bad")
		await g.talk([NOT_NEXT[(a + i) % NOT_NEXT.size()]])
		return
	G.done("odd_right")
	Sound.play("item", 0.0, 0.9 + i * 0.12)
	s.dream().gone(id)
	if i < 3:
		await g.wait(0.3)
		return
	Sound.play("win", -4.0)
	g.tip(2.25)
	await g.talk([[them, WHY[a / 64 % WHY.size()][1]]])


# ---------------------------------------------------------------- a mug, and a long way to walk with it

func _pour(id: String, a: int) -> void:
	if g.place.things.has(id): return
	var at: Vector3 = r._spots(4, a + 47, 14.0)[3]
	s.dream().add("n_item", at.x, at.z, 45, {"n": 2, "c": "e09a50"}, {"id": id, "name": "A mug of cocoa", "free": true, "s": 1.5, "look": "."})


func _lifted(_used: String, id: String) -> void:
	Sound.play("item")
	s.dream().gone(id)
	g.bark("It's full. It's fuller than full.")
	await g.wait(0.2)


func _carry() -> void:
	let_go()
	_hot = 1.0
	_said = 0.0
	_hint = ""
	_mug = Kit.prop("n_item", {"n": 2, "c": "e09a50"})
	g.you.add_child(_mug)
	_mug.position = Vector3(0, 1.95, 0)


func _home(to: String) -> Vector3: return g.place.things["@" + to].at * Vector3(1, 0, 1) if g.place.things.has("@" + to) else g.you.position


## Walk, and it's fine. Run, and it's on your shoes. Stand about, and it goes cold.
func _steady(dt: float, to: String) -> bool:
	_said = maxf(0.0, _said - dt)
	var fast: bool = g.robot == null and g.you.speed > Game.WALK * maxf(g.boost, 0.2) * 1.15
	if fast:
		_hot -= dt * Settings.by(0.22, 0.32)
		if _said <= 0.0:
			_said = 2.4
			Sound.play("splash", -12.0, 1.4)
			g.bark(["That's my sleeve.", "Easy. EASY.", "It's got my shoe."][int(_hot * 10.0) % 3])
	else: _hot -= dt * 0.008
	if is_instance_valid(_mug): _mug.rotation.z = lerpf(_mug.rotation.z, sin(r._t * 14.0) * 0.3 if fast else 0.0, minf(1.0, dt * 10.0))
	if _hot <= 0.0:
		_hot = 1.0
		Sound.play("splash", -4.0)
		g.bark("That's all of it. ...It's filled itself up again. It's that sort of mug.")
	var left := "%d%% of it left. " % (ceili(_hot * 20.0) * 5) + ("You're SPILLING it." if fast else "Walk, don't run.")
	if left != _hint:
		_hint = left
		g.ui.goal("Carry it back to %s" % to, left)
	return _home(to).distance_to(g.you.position * Vector3(1, 0, 1)) < 2.4


func _drunk(_id: String, to: String) -> void:
	var full := _hot
	let_go()
	Sound.play("munch")
	g.tip(snappedf(0.75 + full * 1.5, 0.25))
	if to == "Biscuit": await g.talk([[to, "IS IT FOR ME? IT IS FOR ME. IT IS GONE." if full > 0.6 else "THERE IS SOME ON YOUR SHOE. I WILL SEE TO IT."]])
	else: await g.talk([[to, "Right to the BRIM. How did you do that? Don't tell me. Mmf." if full > 0.85 else "That's just how I like it. Mostly in there." if full > 0.5 else "There's a drop left. It's a very good drop. It must've been through a lot."]])


# ---------------------------------------------------------------- who's right

func _put_both(them: String, other: String, a: int) -> void:
	r._put_caller(them, a)
	if g.place.things.has("@" + other): return
	var by: Vector3 = g.place.things["@" + them].at * Vector3(1, 0, 1)
	var at := g.place.nearest_free(by + Vector3(2.6, 0, -1.2))
	for i in 12: # on the same bit of floor, and not on top of anybody
		if at.distance_to(by) > 1.8 and at.distance_to(by) < 4.5 and absf(g.place.floor_at(at) - g.place.floor_at(by)) < 0.5: break
		at = g.place.nearest_free(by + Vector3(2.6, 0, 0).rotated(Vector3.UP, i * 0.52))
	s.dream().being(other, at.x, at.z, 45, 1.2)
	g.place.things["@" + other].reach = 2.6


func _bet(_id: String, them: String, other: String, a: int) -> void:
	var q: Array = Patter.FACTS[a / 32 % Patter.FACTS.size()]
	var right: String = q[1][q[2]]
	var wrong: String = q[1][(int(q[2]) + 1 + a / 8 % 2) % 3]
	var first := a / 4 % 2 == 0 # whether it's the one who asked
	await g.talk([[them, "You'll know. We've got a bet on. " + STAKES[a / 128 % STAKES.size()]], [them, q[0]], [them, "I say, \"%s\"" % (right if first else wrong)], [other, "And I say, \"%s\"" % (wrong if first else right)]])
	var i := await g.ask("You", "Who's right?", ["%s." % them, "%s." % other])
	if g.robot: i = 0 if first else 1
	var well := i == (0 if first else 1)
	Sound.play("good" if well else "bad", -5.0)
	var won := them if first else other
	await g.talk([["You", "It's %s." % (them if i == 0 else other)], [won, (Callers.by(won, "won") + " " if well else "It isn't, you know. It's me. ") + q[3]]] + ([[other if first else them, Callers.by(other if first else them, "lost")]] if well else []))
	g.tip(2.0 if well else 0.5)
