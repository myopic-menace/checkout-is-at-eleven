class_name NotYet
extends RefCounted
## What people only say once it's happened. Nobody thanks you for a lunch you haven't brought them yet.
##   the day, and who: [the step that's got to be behind you, how the line starts, what they say till then ("" for nothing extra)]

const TILL := {
	2: {
		"Doris": ["abara", "You smell of starch", "Starch is a kindness, dear. It holds you up till you can do it yourself."],
		"Dr. Lindqvist": ["breath", "In. Out.", "There are rings in my coffee. I have not touched the table. I have asked the table, and it has not touched me."]},
	4: {
		"Walt": ["doris", "That's not a bearing", "Washers have gone quiet. I don't like it. When they're quiet, they're talking about you."],
		"Doris": ["ninth", "You bring me any odd", "I've counted the socks, dear. It came out odd. It always comes out odd. That's socks."]},
	5: {
		"Gil": ["herd", "If anybody asks, it's", "People say, aren't you worried somebody'll take her? I say, she's nine feet across! What's she going to do, get up and walk?"],
		"Sol": ["herd", "(whispering) I have a photograph", "(whispering) If anybody asks, I'm a bush. You've been talking to a bush."]},
	6: {
		"Pim": ["story", "I've been asked to cover", "SLOW NEWS DAY! I've got four pages to fill! I've filled one and a half, and that's with big letters!"]},
	7: {
		"Walt": ["mavis", "It hummed, and every", "There's a note stuck in these pipes. B flat. I've been after it for years. I've offered it money."],
		"Bev": ["plates", "You did good", "Everybody gets their lunch today, hon. Even the ones who've gone and sat somewhere awkward."],
		"Burt": ["plates", "Sandwich was fine", "I'm expecting a sandwich. I've got my pen out."]},
	9: {
		"Gil": ["askher", "If anybody asks, she's", "A furniture store made me an offer for her. I said, she's not FURNITURE. She'd gone and stood behind me."],
		"Sol": ["lead", "She went off so proud", "(whispering) She keeps looking over at the motel. The big one does. The way you'd look at a friend's porch light."]},
	10: {
		"Leon": ["pegs", "There's a sign on the pool", "I've got the whole pool, and nobody's up. I did a lap for each of them. Mavis's was mostly floating."],
		"Imani": ["pegs", "The finger went pink", "I've got a really good one, and there's nobody up to tell! I told it to a chair. It's still thinking about it!"]},
	11: {
		"Dr. Lindqvist": ["stamp", "It has a foot", "I have a crease on my face. I have measured it. It is the only reading I took all day, and I am very proud of it."],
		"Lou": ["stamp", "I've walked over that foot", "Trail was tingling this morning. Twenty years I've walked it, and it's never once tingled."],
		"Flo": ["stamp", "I've been walking on a foot", "I sat down to do my boots up, and my whole leg went fizzy! And I'd only sat on the grass!"],
		"June": ["stamp", "Group stamping", "Pins and needles, all down one side of the street. Thorough. Evenly spaced."],
		"Mavis": ["stamp", "I did a stamp", "I've got a tingle, dear. At my age you don't ask. You just enjoy it."],
		"Reggie": ["stamp", "I led off with", "One's spats are prickling. One has had a word with them."],
		"Dotty": ["stamp", "The sheep's asleep on my foot", "My foot's gone to sleep without me, dear. After all I've done for it!"],
		"Imani": ["stamp", "It's ticklish", "The sidewalk's fizzy! It's like standing on a soda! It gets you right in the arches!"],
		"Burt": ["stamp", "Somebody stepped on my toe", "The sidewalk's gone prickly. I'd write to somebody, only it seems sorry."]},
	12: {
		"Leon": ["pie", "The water's gone all savory", "I carried a plate this morning. With food on it. I took the turns wide."],
		"Reggie": ["pie", "I've written a toast", "I'm in cream. There's a pie coming. It's a calculated risk."],
		"Burt": ["mae2", "Two bowls", "There's a soup on. I asked what kind. They said, \"Sit DOWN, Burt.\" I'm looking into it."],
		"June": ["helping", "The trifle had", "There's a crash from the diner about once a minute. I'm keeping a tally."]},
	13: {
		"Walt": ["how", "She'd leave the plate", ""],
		"Mavis": ["how", "I only came in to use the phone", ""]},
	14: {
		"Walt": ["wave", "It walked around my shed", "I've put little flags around my shed. You'd want somebody to tell you, if it was your feet."],
		"Gil": ["wave", "I asked it", "I'm going to ask about that hat. I've got a ladder, and I've got my indoor voice. I've had to borrow the indoor voice."],
		"Pim": ["wave", "I interviewed it", "I've got forty questions for it, and I think I only get one. I've got to pick the best one."],
		"Mavis": ["wave", "It winked", "I've put my lipstick on, dear. I did it large. I want it to show from up there."],
		"Leon": ["wave", "I waved my goggles", "I cleared a lane for it. Then I thought about how big it is. I've cleared all the lanes."],
		"Flo": ["wave", "Its laces", "I've got my good boots on, and I'm not going anywhere. I'm going to stand here and be walked to."],
		"June": ["wave", "Punctuality", "It's late. I'm prepared to overlook it. I've brought a folding chair to overlook it from."],
		"Reggie": ["wave", "It raised its hat", "Which hat does one wear, to meet a hat? I've brought four. I'm wearing three."],
		"Vera": ["wave", "I wrote \"The End\"", "I've typed \"Chapter Fourteen\". Since then I've mainly been looking east."],
		"Imani": ["wave", "I told it the one", "I've got a joke ready for it! It's got a big fellow in! What if it's heard it?"],
		"Burt": ["wave", "It stepped on my car", "I've parked with plenty of room on both sides. I'm being reasonable."]},
	15: {
		"Walt": ["plan", "There isn't a tool", "I've checked off the whole list. I turned it over, in case. There wasn't anything on the back."],
		"Mavis": ["plan", "I won't be a bit", "I only booked the one night, dear. I was looking at the slip. One night! Isn't that silly?"],
		"Leon": ["plan", "I'm going to float", "I haven't been in today. I just let my feet dangle. They said it was their turn."],
		"June": ["plan", "I'm not going to mark", "Weather: held. Company: all present. I've sharpened the pencil, and I can't think what for."],
		"Reggie": ["plan", "White tie", "I've laid out every suit I own, and not one of them says it. I may have to use words."],
		"Dotty": ["plan", "I've been asleep for the good", "I've had my breakfast, dear, and my lunch, and they tell me there's supper. All on the one day!"],
		"Imani": ["plan", "I'm not going to laugh", "I haven't laughed since breakfast. I'm not sad. I'm saving up."],
		"Sol": ["plan", "(whispering) We've got one each", "(whispering) There's a lot of rustling in the long grass. I haven't looked. They'll come when they're ready."],
		"Burt": ["plan", "I've brought my own pillow", "I've been trying since breakfast to find something wrong. I've got a paper cut. I'm quite fond of it."]}}


## Today's lines for somebody, with what hasn't happened yet left out.
static func sift(s: Story, who: String, l: Array) -> Array:
	var out := l
	var till: Array = TILL.get(G.day, {}).get(who, [])
	if not till.is_empty() and not s.past(till[0]):
		out = []
		for q: Variant in l:
			if not (q is String and q.begins_with(till[1])): out.append(q)
			elif till[2] != "": out.append(till[2])
	return _left_over(s, who) + out


## The evening of day fourteen's a short one. What they'd have said about it keeps till the morning.
static func _left_over(s: Story, who: String) -> Array:
	if G.day != 15 or not TILL[14].has(who) or s.past("plan"): return []
	for q: Variant in Finale.TALK[who][14]:
		if q is String and q.begins_with(TILL[14][who][1]) and not s.town.has_said(who, 14, q): return [q]
	return []
