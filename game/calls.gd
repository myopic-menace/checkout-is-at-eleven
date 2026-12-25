class_name Calls
extends RefCounted
## The telephone in the lot, which is only ever for you: people who've been and gone, wanting to say how it's going. One a day at most,
## from the third day on, and nobody has to pick it up. And who's checking in of an evening, for the next day's rooms.

var g: Game
var s: Story
var _ring := 0.0

## By day. If one's missed, the next one's somebody else.
const DAYS := {3: "Harlan", 4: "Biscuit", 5: "Theo", 7: "Odette", 8: "Professor Abara", 9: "Iggy", 11: "Theo", 12: "Biscuit", 14: "Harlan"}
const AT := Vector3(50.6, 0, 26.2)

## [what's said first, what's asked, [the answers], [what comes of each], how it ends]
const SAID := {
	3: [[["Harlan", "Is that the motel? It's Harlan. Room 5. I had the number off the soap."], ["Harlan", "I've STOPPED. I pulled over. There's a sign that says SCENIC VIEW, and I've been past it every week since they put it up."], ["You", "How is it?"], ["Harlan", "It's scenic. I've been looking at it four minutes. I think I've finished."]],
		"What do you DO with one?", ["\"Look at the edges.\"", "\"Have your lunch at it.\"", "\"Show somebody.\""],
		[["You can hear an engine being turned off.", ["Harlan", "...There's a cow. It's right on the edge of it, looking the other way. I'd never have seen the COW."]],
			[["Harlan", "I've got a sandwich. I always have it at sixty-five miles an hour."], "There's some long, careful unwrapping.", ["Harlan", "...It's got MUSTARD in it."]],
			["The phone gets put down. \"Hey! You seen this?\" somebody calls. \"Seen what?\" says somebody else. It goes quiet. \"Oh,\" they say.", ["Harlan", "He'd never seen it either! He LIVES here!"]]],
		[["Harlan", "That's my dime. I'm going to do another four minutes. You look after those corners."]]],
	4: [[["You", "Hello?"], "Nobody says anything. Somebody's breathing, though. It's quick, and it's a bit damp.", ["You", "...Biscuit?"], "There's a crash, like a small table being thanked by a large tail."],
		"What do you say to him?", ["\"Who's a good boy?\"", "\"Are you allowed to use the phone?\"", "\"Woof.\""],
		[["The breathing stops. It's the one question he's sure of. He can't believe you've asked it.", "Then there's a thumping, and it goes on for some time."],
			["It's a very guilty silence. You can hear him looking at somebody, to see if they've noticed."],
			["There's a long pause. He's thinking about what you said. You wish you knew what it was."]],
		["Something gets put down next to the receiver, and it rolls. He's showing you his ball.", "A long way behind him, a man says, \"Who've you got there, boy? Well, say goodbye, then.\"", ["Biscuit", "Woof."], "Click. He's put it back on the hook. You'd love to know how."]],
	5: [[["Theo", "Good afternoon. It's Theo. I've nothing to report."], ["You", "That's all right."], ["Theo", "I've made a list. It's everybody I never called back. I'm doing it alphabetically. I'm up to D. A man called Desmond CRIED."],
			["Theo", "So I stopped for a rest. I thought, who'd just pick up? And you did. Only I've never had a call that wasn't ABOUT something."]],
		"What do people say?", ["\"What did you have for lunch?\"", "\"What's out of your window?\"", "\"You could just stay on.\""],
		[[["Theo", "Soup."], ["You", "What kind?"], ["Theo", "..."], ["Theo", "Nobody's ever asked me a follow-up."]],
			[["Theo", "A wall. It's next door's."], ["Theo", "It's YELLOW. When did they do that? It's rather nice. I've lived here twelve years."]],
			["You stay on. He stays on. You hear him stir a cup of tea. He hears the ice machine.", ["Theo", "I believe that's the best call I've ever had."]]],
		[["Theo", "Well! I'll let you get on. That's a thing people say, isn't it? I've always wanted somebody to say it TO."]]],
	7: [[["Odette", "Don't shout. I'm in an airport."], ["You", "You canceled Lisbon."], ["Odette", "I did! I was so proud of myself that I came down here to tell somebody."],
			["Odette", "I'm not GOING anywhere. I haven't got a ticket. I'm on a chair, watching everybody else run. It's WONDERFUL."], "There's an announcement behind her. It's for the last passenger.", ["Odette", "..."]],
		"That isn't me, is it?", ["\"It isn't you.\"", "\"What's the chair like?\"", "\"Do you want it to be?\""],
		[[["Odette", "No. It isn't me."], "Somebody goes past her, running, with a bag that's coming open.", ["Odette", "It's HIM! Run, dear! Left at the pretzels! ...He's done it. The whole row clapped."]],
			[["Odette", "It's orange. It's bolted to the floor. It isn't going anywhere either."], ["Odette", "...I think we understand each other."]],
			[["Odette", "..."], ["Odette", "I've had my hand on my bag this whole time. I hadn't noticed."], "There's a small thump. It's the sound of a bag being put down.", ["Odette", "There."]]],
		[["Odette", "I'm going to have a bun. Then I'm going to go home, and find out where that is."]]],
	8: [[["Professor Abara", "Ah, it's you, dear. Good. You remember my eleven stars? The ones that were missing, low down?"], ["You", "Behind the mesas."], ["Professor Abara", "They're BACK."], ["You", "That's good."], ["Professor Abara", "Yes! Only now there's a different eleven gone. Next door to the first ones."]],
		"Stars don't take turns. What would you say it was?", ["\"Something's walking past.\"", "\"Somebody's cleaning them.\"", "\"Are your glasses all right?\""],
		[[["Professor Abara", "..."], ["Professor Abara", "Yes. That's what I'd say, too. I'd hoped you would say something sillier."]],
			[["Professor Abara", "HA! I pinned them up myself, I ought to know. No. But I've written it down, and I've put a star by it."]],
			["There's some rubbing. There's quite a lot of rubbing.", ["Professor Abara", "I've been looking at the heavens through a thumbprint."], ["Professor Abara", "No, they're still gone. But they're ever so much SHARPER where they aren't."]]],
		[["Professor Abara", "It's very slow, whatever it is, and it's coming your way. I ought to be frightened. I've been trying to be, all morning."], ["Professor Abara", "I only keep thinking that somebody should put the kettle on."]]],
	9: [[["Iggy", "Is that the MOTEL? My car has died. It was a very good death. It went on for a mile."], ["Iggy", "I stood by the road in full costume, and a truck stopped. He said, \"Are you hurt?\" I said, \"Only in Act Two.\""], ["Harlan", "(from a long way off) Tell them hello!"], ["Iggy", "He says hello. He's the best audience I've ever had. He can't leave. He's DRIVING."], "HEARD"],
		"He'd like a song. What do I give him?", ["\"Something short.\"", "\"The whole opera.\"", "\"Let him do the chorus.\""],
		[["He does something short. It's eleven notes. The truck's horn does the last one.", ["Iggy", "...In TUNE. Did you hear? He's been carrying that about under the hood."]],
			["He does the whole opera. You put the receiver down, and you wipe the telephone, and the pole. When you pick it up again, somebody's dying.", ["Harlan", "(from a long way off) Is he all right?"], ["Iggy", "I'm MARVELOUS!"]],
			[["Iggy", "Harlan. When I point at you, go \"ho\"."], ["Harlan", "(from a long way off) ...Ho?"], ["Iggy", "..."], ["Iggy", "We're going to need a bigger truck."]]],
		["The money runs out. The last thing you hear is two people going \"ho\"."]],
	11: [[["Theo", "It's Theo. I've got nothing to report again."], ["You", "Go on, then."], ["Theo", "I'm in the M's. Only I've had to stop. The phone keeps RINGING. It's all of them. They're calling back."], "HEARD", ["Theo", "There's one left that I can't place. There's no name. I've only written down \"eleven\"."]],
		"Do you know anything about that one?", ["\"It's been picked up.\"", "\"I think that one's ours.\"", "\"How did it sound?\""],
		[[["Theo", "Oh, GOOD. I did worry."], "You can hear the pencil. He crosses it off with a ruler."],
			[["Theo", "I did wonder. Tell it that I'm sorry I was the wrong number. Tell it that it's welcome to have me again."]],
			[["Theo", "Like me. Like somebody who thinks that it's got too late to call."], ["Theo", "It hasn't, you know. I've been right through to M."]]],
		[["Theo", "That's my other line. I've got ANOTHER LINE. I'll let you get on!"]]],
	12: ["BISCUIT",
		"It seems to be your turn.", ["\"Woof.\"", "\"Woof WOOF.\"", "Wait"],
		[["\"Woof,\" says Biscuit. You seem to have agreed to something. You hope that it isn't a loan."],
			["There's a gasp. You don't know what you said. He's gone to tell somebody."],
			["You wait. He waits. It's a very good conversation. He's the first one to laugh. It's more of a sneeze."]],
		["A long way behind him, a man says, \"Is that the motel again? Ask them if they're sleeping all right.\"", ["You", "I'm sleeping all right."], ["Biscuit", "Woof."], "\"Says they are,\" says the man. \"Good lad. That's all we wanted.\" Click."]],
	14: [[["Harlan", "It's Harlan. I've not been to bed. I was on the shoulder till sunup. We all were. There were forty of us in a row, with the engines off."], ["You", "What happened?"], ["Harlan", "There was a hill going by."],
			["Harlan", "It had its hand out in front, feeling for the road. So as not to tread on anybody. And it couldn't SEE, on account of our lights."], ["Harlan", "So I got on the radio, and I said, let's have them off, fellas. And they went off, one after another, right back to the state line."],
			["Harlan", "And then it was dark. And there was this one little light, way out, low down."]],
		"Was that you?", ["\"That's us.\"", "\"That's the moon off my cart.\"", "\"It's been left on for somebody.\""],
		[[["Harlan", "I KNEW it. I told them all. I said, I've STAYED there."]],
			[["Harlan", "..."], ["Harlan", "Your cart had a moon."], ["You", "Only a small one."], ["Harlan", "I'm going to tell the fellas that it's a gas station."]],
			["He doesn't say anything. Somebody near him blows their nose. It goes on for a while, and there's a mustache in it."]],
		[["Harlan", "It saw it, too. It stood up straight. Then it looked down at the lot of us, and it touched its hat. You know. Like you do, when somebody's let you go first."], "A long way off, down the line, there's a truck's horn. Then there's another one, and another one. They're all doing it very quietly."]]}

## What's come of what you told them: [which call it was, one for each answer, and one for if it never got picked up]
const SINCE := {
	9: [3, [["Iggy", "He pulled over to show me a cow. It was at the edge of a view. \"You've got to look at the EDGES,\" he said. I wept."]], [["Iggy", "He pulled over at a view, and he got out two sandwiches. \"You've got to stop for the mustard,\" he said. I wept."]], [["Iggy", "He pulled over to show me a view. There were nine people there already. He shows it to EVERYBODY. A man with a flat has started bringing chairs."]], [["Iggy", "He pulled over to show me a view. He gave me a full four minutes of it. I took a bow."]]],
	11: [5, [["Theo", "Desmond's been on twice. He wants to know what kind of soup it is TODAY."]], [["Theo", "Desmond's been on twice. We do windows. He's got a pond. There's a duck who comes on a Tuesday."]], [["Theo", "Desmond's been on twice. He doesn't say a word. I showed him how. We were on for an HOUR."]], [["Theo", "Desmond's been on twice. He's got a very nice laugh. I'd been avoiding it since 2009."]]],
	12: [4, ["Breathing. It's quick, and it's a bit damp.", ["You", "Who's a good boy?"], "THUMP THUMP THUMP. He called up just to hear you say it."], ["Breathing. It's quick, and it's a bit damp. Then somebody covers up the receiver, with a paw.", "He's checking that nobody's looking. He isn't supposed to be on here. He remembered."], ["Breathing. It's quick, and it's a bit damp.", ["Biscuit", "Woof."], "He's been thinking about what you said, and that's his answer."], ["Breathing. It's quick, and it's a bit damp.", ["You", "...Biscuit?"], "There's a crash, like a small table being thanked by a large tail."]]}

## Who's come for tomorrow's rooms, and what they say while they wait for a key: {the evening: {who: [where, what they say]}}
const COMING := {
	1: {"Professor Abara": [[59.0, 15.4, 30], "Room 2", [["Professor Abara", "Good evening, dear. Is it always that BRIGHT out there?"], ["You", "The sign?"], ["Professor Abara", "The sky. I've been making a point of not looking. I'm retired."], ["Professor Abara", "...Is that Vega, over the ice machine? No. Don't tell me."]],
			[["Professor Abara", "I've brought a book about soil. It's very good. It's all so nice and LOW."]]],
		"Odette": [[55.4, 15.6, 60], "Room 9", [["Odette", "Which one's the quickest room?"], ["You", "They don't go anywhere."], ["Odette", "No. No, of course they don't. How funny."], "She's got one hand on her suitcase. She hasn't noticed that she's sitting on nothing. She's only leaning as if she might."],
			[["Odette", "I've been here nine minutes, and I've seen it. It's very nice. Is there a gate?"]]]},
	2: {"Theo": [[59.0, 15.4, 30], "Room 3", [["Theo", "Is there a telephone in the room?"], ["You", "There is."], ["Theo", "Could you take it out?"], ["You", "Is it the ringing?"], ["Theo", "It's the not answering. I'm very good at it, but it does take all evening."]],
			[["Theo", "If anybody asks for me, I'm... what is it people are, when they're not in?"]]],
		"Iggy": [[55.4, 15.6, 60], "Room 12", [["Iggy", "Nobody's to know I'm here. I've come to be no one, for a night."], "He's wearing a cape.", ["Iggy", "Which is the room with the good acoustics? For NOT singing in."], ["You", "Room 12's got tiles."], ["Iggy", "...TILES."]],
			[["Iggy", "Do you ever dream that you're on, and you don't know a single line? No? How restful that must be."]]]}}


# ---------------------------------------------------------------- the telephone

## Whoever's on the other end just now, by the day they'd call. 0 for nobody.
func waiting() -> int:
	if not DAYS.has(G.day) or G.day >= Days.DONE or G.hour < 11.0 or G.did("call_%d" % G.day): return 0
	if s.rounds.on() or s.rounds.day.on() or s.rounds.sandbox.on() or s.now.get("place", "town") != "town" or s.now.has("live") or String(s.now.get("id", "")).left(2) in ["x_", "v_", "o_", "r_"]: return 0
	return G.day


func use(id: String) -> bool:
	if id != "payphone": return false
	var k := waiting()
	if k == 0:
		await g.talk([["You pick it up. There's a tone. It's in the same key as the ice machine.", "Nobody's on it. There's a dime in the slot. It's always the same dime.", "LOCAL CALLS 10c, it says. LONG DISTANCE 25c. VERY LONG DISTANCE, ASK NELL."][(G.day + int(G.flags.get("called_no", 0))) % 3]])
		G.flags["called_no"] = int(G.flags.get("called_no", 0)) + 1
		return true
	Sound.play("lock")
	var q: Array = SAID[k]
	await g.talk(_heard(q[0], k))
	var i := await g.ask(DAYS[k] if k != 12 else "You", q[1], q[2])
	await g.talk(q[3][i])
	await g.talk(q[4])
	Sound.play("clunk", -8.0)
	G.done("call_%d" % k)
	G.flags["said_%d" % k] = i
	g.tip(0.1)
	await g.talk(["The telephone gives you a dime. It isn't yours. It won't take it back."] if G.flags.keys().filter(func(f: String) -> bool: return f.begins_with("said_") and f.trim_prefix("said_").is_valid_int()).size() == 1 else ["It gives you the dime again."] if k in [5, 8, 12] else [])
	G.save()
	return true


## With what you told them last time put in where it goes.
func _heard(l: Variant, k: int) -> Array:
	if not SINCE.has(k): return l
	var was: Array = SINCE[k]
	var bit: Array = was[1 + int(G.flags.get("said_%d" % was[0], 3))]
	if l is String: return bit
	var out := []
	for line: Variant in l:
		if line is String and line == "HEARD": out.append_array(bit)
		else: out.append(line)
	return out


func jobs() -> Array:
	return [{"id": "call", "at": "payphone", "goal": "Answer the telephone in the lot"}] if waiting() > 0 else []


func build(p: Place) -> void:
	s.town.add("m_payphone", AT.x, AT.z, 45, {}, {"id": "payphone", "name": "The telephone", "solid": true})
	p.things["payphone"].use = true
	p.things["payphone"].verb = "Pick it up"
	p.things["payphone"].reach = 1.7


func tick(dt: float) -> void:
	_ring -= dt
	if _ring > 0.0 or g.busy > 0: return
	_ring = 3.4
	if waiting() == 0: return
	if not G.did("rang_%d" % G.day):
		G.done("rang_%d" % G.day)
		g.ui.toast("The telephone in the lot's ringing", "It's across from the lobby. Pick it up or don't.", UI.PINK)
	var far := g.you.position.distance_to(AT)
	if far < 22.0: Sound.play("ring", -6.0 - far * 0.8)
	var n: Node3D = g.place.things["payphone"].node if g.place.things.has("payphone") else null
	if n == null or far > 22.0: return
	var t := n.create_tween() # it hops, a bit
	for i in 6: t.tween_property(n, "rotation:z", 0.035 * (1 if i % 2 == 0 else -1), 0.05)
	t.tween_property(n, "rotation:z", 0.0, 0.05)


# ---------------------------------------------------------------- the evening before

func _tonight() -> Dictionary:
	if s.now.get("id", "") in ["otis", "sleep1"]: return COMING[1]
	if s.now.get("id", "") in ["book", "sleep2"]: return COMING[2]
	return {}


func guests(here: Dictionary) -> void:
	for who: String in _tonight(): here[who] = _tonight()[who][0]


func chat(who: String) -> bool:
	if not _tonight().has(who): return false
	var q: Array = _tonight()[who]
	var k: String = "coming" + who
	await g.talk(q[3] if s._seen_lines.has(k) else q[2])
	s._seen_lines[k] = 1
	return true


func notes() -> Array: return _tonight().keys().map(func(who: String) -> Array: return ["Checking in tonight: %s, %s" % [who, _tonight()[who][1]], false])
