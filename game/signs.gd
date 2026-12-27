class_name Signs
## The things you've read already, and what they say now. Each is [from which day, what it says]: before the first, it's what it said when
## you came. Nobody ever mentions it. It's only there for whoever looks twice.

const ALL := {
	"oldpic": [[3, "The motel, 1911. Eleven people wave from the lot. They've all moved up one. There's a gap at the end, about your size."],
		[5, "The motel, 1911. The mesas have shuffled up. You can tell by the fence. A photograph shouldn't be able to do that to a fence."],
		[8, "The motel, 1911. All eleven of them have got their mouths open. You'd always taken it for cheering. It's the second verse."],
		[10, "The motel, 1911. There's a light on in one of the windows. It wasn't on. You'd have noticed. It's your job."],
		[12, "The motel, 1911. All eleven people are standing on one leg."],
		[14, "The motel, 1911. They've stopped waving at the camera. They're waving at something behind it."],
		[16, "The motel, 1911. Eleven people wave from the lot. If you look at it for long enough, somebody yawns."]],
	"keys": [[3, "Twelve hooks. Eleven keys. There's a clean patch between 10 and 12, the shape of a key. Somebody's been dusting around it."],
		[7, "Twelve hooks. Eleven keys. The empty hook's warm."], [12, "Twelve hooks. Eleven keys. There's a very small sock on the empty one."], [14, "Twelve hooks. Eleven keys. Somebody's polished the empty one."]],
	"clock": [[6, "It says five to. It's said five to since you came in. It's holding the door for you."], [11, "It's a good clock. It yawned. It's put its hands over its face."]],
	"washer0": [[8, "It's going around. There's nobody's laundry in it. It's going around in time to something."]],
	"washer1": [[5, "THANK YOU FOR NOT ASKING, says the sign. It's Walt's handwriting. There's something in there, purring."]],
	"washer2": [[5, "This one's just a window. The sea's gone out. It's left a chair."], [9, "This one's just a window. There's a sea on the other side, and a light a long way out. It's being careful."], [14, "This one's just a window. There's a sea on the other side, and something wading."]],
	"washer3": [[10, "\"Out of order,\" it says. It waits. \"Only kidding.\" It's been working up to that."]],
	"needles": [[4, "Eight needles, all drawing the same slow hill. She's stopped saying it isn't plugged into anybody."], [9, "Eight needles, and there are two hills now. One of them's a long way behind."], [12, "Eight needles, two hills. One of the hills has got a wobble in it, about where you'd keep a foot."], [15, "Eight needles, two hills. They've very nearly got the same edge."]],
	"globes": [[6, "Each one's got the motel in it. In one of them somebody's just put a light on."], [12, "Each one's got the motel in it. In one of them there's somebody waving. You wave back. They'd already stopped."]],
	"jukebox": [[8, "All eleven buttons play the same song. Nobody's pressing them now. They're just humming it."], [13, "All eleven buttons play the same song. It's got another line in it. Nobody's been in to change the record."]],
	"vending": [[5, "A1 to A9: chips. C4's a glass of water. It's a very full one."], [9, "B7: the feeling that somebody's left a light on for you. SOLD OUT."], [13, "A1 to A9: pie."]],
	"look": [[4, "Ten cents. They're knees. You'll never see them as anything else. You put in another dime, to see if you can."], [10, "Ten cents. The mesas, close to. Something's scratched one of them, high up, where there isn't a ledge."], [15, "Ten cents. You keep your dime. You can see the hat from here."], [16, "Ten cents. The mesas, close to. It's still a dime well spent."]],
	"gapsign": [[4, "THE GAP. MIND IT. Under that: 1 MILE WIDE. ? DEEP. And in pencil: \"in for eleven. out for eleven.\""], [10, "THE GAP. MIND IT. Somebody's written underneath, \"IT DOESN'T MIND YOU.\""]],
	"pool": [[5, "It goes up a tile. You wait. It goes down a tile. You've started breathing in time."], [8, "The water's a bit higher, and it's humming. Now it's a bit lower, and it's humming."], [13, "It still smells of barley."]],
	"busstop": [[9, "There's a new line on the schedule, in very large writing. ON FOOT. There's no time given."], [14, "The schedule says ON FOOT: DUE."], [16, "Every bus says YAWNING GAP on the front. Coming and going."]],
	"cards": [[7, "WISH YOU WERE HERE. SHH. THERE'S SOMEBODY ASLEEP."], [13, "There's one with nothing on the front but an ankle. It says SEE OTHER CARDS."]]}


static func at(id: String) -> String:
	var out := ""
	if id == "keys" and int(G.flags.get("nights", 0)) >= 4: return "Twelve hooks. Eleven keys. There's a nail at the end, with a zero over it. There's nothing on it. You've got it with you."
	for q: Array in ALL[id]: if G.day >= q[0]: out = q[1]
	return out
