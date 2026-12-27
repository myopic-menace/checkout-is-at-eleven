class_name Doors
## What you hear at each room's door, and whether there's a light under it. Whoever's in there changes, and so does that: it starts the
## evening before a room wants doing, and once it's been put right there's only what's left on the mat.

## Who's in which room over the fifteen days, in order: [dream, day]
const IN := {5: [["breakfast", 1], ["jelly", 5], ["golf", 9], ["socks", 10]], 7: [["dog", 1], ["mountain", 5], ["orbit", 12]], 2: [["laundry", 2], ["library", 7], ["balloon", 13]],
	9: [["luggage", 2], ["roller", 6], ["cake", 9], ["beacon", 14]], 3: [["phones", 3], ["quarry", 8], ["lift", 13]], 12: [["opera", 3], ["weather", 8], ["china", 15]], 4: [["tide", 4], ["exam", 11]],
	6: [["train", 4], ["garden", 12]], 8: [["gameshow", 6], ["pears", 11]], 1: [["choir", 7], ["museum", 14]], 10: [["clock", 10], ["bag", 15]]}

const BEFORE := {
	"breakfast": "It smells of pancakes. A great many pancakes.", "dog": "Scratching. Then a sort of happy thump thump thump.", "laundry": "It's cold around the edges. There's starlight in the keyhole.",
	"luggage": "An announcement, a long way off. \"Would the last passenger...\"", "phones": "It's ringing. The door is ringing.", "opera": "Applause. It stops when you knock, and then there's a cough.",
	"tide": "Leon. There's splashing. There isn't a bath in Room 4.", "train": "Dotty. A small sign says DREAMING, COME BACK LATER. The sign yawns.", "gameshow": "Burt. \"IF THAT'S ABOUT THE REFUND, YES.\"",
	"choir": "Mavis. \"NO THANK YOU, I'VE GOT ONE,\" says somebody. Behind that there's humming. It's got echoes.",
	"jelly": "Somebody's laughing, with a pillow over it. The door wobbles. It stops. It hasn't quite stopped.", "mountain": "There's a drift against the inside of it. A long way up, somebody's jogging on the spot.",
	"roller": "Wheels, going around. An organ. \"Six,\" somebody says, like a door closing.", "library": "Something very large turns over. It's a page.", "quarry": "It's very quiet. It's the kind of quiet with somebody in it, whispering \"don't knock\".",
	"weather": "It goes \"shhhk\". The mat's wet at one end, and sunburned at the other.", "golf": "\"FORE!\" Something small goes tok on the other side of the door.", "cake": "Church bells. Under that, somebody's folding a napkin, perfectly.",
	"socks": "It smells of clean laundry. There's a bit of clothesline sticking out from under the door. It goes back in.", "clock": "It isn't ticking. You can hear exactly where the tick ought to be.",
	"pears": "A turnstile. Click. \"Twelve bucks.\" Click. \"Twelve bucks.\" It's the same voice both times.", "exam": "You can hear a pencil. It doesn't know what to put.", "garden": "It smells of rain, and onions. Something's leaning on the door. It's growing.",
	"orbit": "A spoon goes past the keyhole, very slowly. Then a cup. Then the same spoon.", "balloon": "A bicycle bell. Somebody's shouting the headlines, and getting farther away. Upward.", "lift": "Ding. \"Going up,\" says somebody. You wait. Ding.",
	"museum": "Footsteps, a long way apart, and a cough with an echo on it.", "beacon": "It's dark around the edges, in broad daylight. Something sweeps past the keyhole, and goes away, and comes back.",
	"china": "Somebody's putting a cup down on a saucer. They're taking all day about it.", "bag": "Cal, asleep. He's got a bed now. The snore's come down a whole octave."}

const SINCE := {
	"breakfast": "It doesn't smell of anything. There's one crumb on the mat. It looks full.", "dog": "It's quiet. There's a nose print on the door, quite low down. You've left it there.", "laundry": "There's daylight in the keyhole. It's just the ordinary kind. It's been very nicely folded.",
	"luggage": "No announcements. You find you're listening for one.", "phones": "It isn't ringing. It sounds like a room where somebody's just hung up, smiling.", "opera": "Nothing. Then you walk away, and one person claps. That'll be the pipes.",
	"tide": "It's dry. There's a line on the door, about knee high, where it wasn't.", "train": "The small sign says AWAKE now. It looks a bit startled about it.", "gameshow": "There's a note on the door. \"NO COMPLAINTS.\" He's signed it, and he's had it witnessed.",
	"choir": "There's humming. It's only one person now. She can hear it, too.", "jelly": "You knock. It doesn't wobble. It thinks about it.", "mountain": "There's a puddle on the mat. It's got a very small flag in it.",
	"roller": "There's glitter in the lock. There'll always be glitter in the lock.", "library": "It's nine pages of quiet. You'd know. You've dusted the rest of it.", "quarry": "There's one feather, sticking out from under the door. It's been left there on purpose.",
	"weather": "The mat's dry. Both ends.", "golf": "There's a small white ball on the mat. You'd swear it was waiting its turn.", "cake": "There's frosting on the door handle. Nobody's come forward.",
	"socks": "There are two clothespins on the mat, side by side.", "clock": "Tick. It's a bit late. It doesn't seem to mind.", "pears": "The turnstile's gone. There's a bowl of pears on the mat, and a card. HAVE ONE.",
	"exam": "The silence sign's been turned over. On the back it says YOU MAY TALK.", "garden": "There's a leek looking out of the keyhole. It nods.", "orbit": "You can hear a cup, staying exactly where it was put.",
	"balloon": "There's a newspaper on the mat. It's all sky.", "lift": "No ding. It's gotten where it was going.", "museum": "The rope's gone. There's a folding chair by the door, with a label on it. Please sit.",
	"beacon": "It's light around the edges. It's the daytime kind.", "china": "Somebody's been singing in there, and doing the dishes. You can tell. There's one piece missing.", "bag": "Nobody's snoring. You hadn't noticed how long you'd been walking in time to it."}

## What's hung on the knob, while it's going on in there and after. The rest have got nothing on them.
const CARDS := {"breakfast": ["NO SYRUP|LEFT", ""], "dog": ["BRING|SOMETHING|FOR A DOG", ""], "laundry": ["STILL|DAMP", ""], "train": ["DREAMING,|COME BACK|LATER", "AWAKE"], "gameshow": ["", "NO|COMPLAINTS"],
	"exam": ["SILENCE", "YOU MAY|TALK"]}

const CAL :=  "Cal, asleep. He's asleep in there and he's asleep out here. He's very good at it."


## [what you hear, is there still something going on in there]
static func at(s: Story, n: int) -> Array:
	for q: Dictionary in G.flags.get("rooms", []): # after the story
		if int(q.room) == n and BEFORE.has(q.key): return [SINCE[q.key], false] if q.done else [BEFORE[q.key], true]
	var last := ""
	for q: Array in IN[n]:
		if G.day >= Days.DONE or s.past(q[0] + "_bed"):
			last = q[0]
			continue
		if n == 10 and G.day < 9: return [CAL, false]
		if last == "" or G.day >= q[1] or G.day == q[1] - 1 and G.hour >= 18.5: return [BEFORE[q[0]], true]
		break
	return [SINCE[last], false]

