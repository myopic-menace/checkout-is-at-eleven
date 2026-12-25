class_name Nods
extends RefCounted
## Bits of the other games by the same person, passing through. They never matter to anything, and they never give anything away.
## What's in each game, and how it's worded, is on a list that all of them share.

var g: Game
var s: Story
static var always := false # everything out at once, for looking at

const LEAFLETS := [
	"THE LAST INN. BED, BREAKFAST, BOO. There's a tall purple house on it, and it's crooked, or the photographer was. \"Always room for one more at supper.\"",
	"NEXT EXIT. It's a fold-out map. Somebody's folded it back wrong. There's a coffee ring around a town, and \"NOT THIS ONE EITHER\".",
	"\"WHAT'S IN YOUR BASEMENT? A free talk, by Norb. Bring snacks. Bring YOUR OWN snacks.\" The corners are joined up with red string.",
	"FLEET. A lot of little ships, flying in close. EVERYBODY HOME, it says. You can keep the badge.",
	"ENVOY. There's a cream and gold ship on the front, going a very long way, quite politely.",
	"LULL. It's all little squares. Somebody's started filling them in. It's going to be a room key.",
	"THE CLAUS FILE. It's a red folder, and it's been stamped, and stamped again. There's glitter in it. There's always going to be glitter in it.",
	"They're all printed by the same people, it turns out. M. MENACE & CO. There's a small thumbprint by it."]
const VAN := ["It's orange, mostly. One of the doors is blue, and used to be on something else. There's a flamingo on the roof. The license plate says OOPS.",
	"There's a note in the window. \"BACK IN FIVE MINUTES. WE'VE GONE TO ASK.\" Under that, in different writing: \"I SAID IT WAS THE NEXT EXIT.\"",
	"There's a map across both the front seats. It's been unfolded so far that it's got into the back.",
	"It ticks as it cools down. It sounds like it's counting. It gets to nine, and starts again."]
const ARCADE := ["FLEET, it says. \"INSERT COIN TO BRING EVERYBODY HOME.\" You put a quarter in. You bring nearly everybody home. You put another quarter in.",
	"HIGH SCORES. 1: NORB. 2: NORB. 3: NORB. 4: MAE. She's got his number, and she's got a lunch break.",
	"There's another game underneath, if you press both buttons. It's called ENVOY. It's got no shooting in it. You sit, and look at the stars, and the dryer goes around."]


func day() -> int: return int(G.flags.get("rested", 0)) if G.day >= Days.DONE else -1


## Who's in for the afternoon.
func guests(here: Dictionary) -> void:
	if always or day() % 6 == 2 and s.town.part() == "pm": here["Norb"] = [27.8, 26.6, 0]


func build(p: Place) -> void:
	s.town.add("d_cards", 61.3, 12.7, 20, {}, {"id": "leaflets", "name": "Leaflets", "s": 0.8, "solid": true})
	p.things["leaflets"].use = true
	p.things["leaflets"].verb = "Take a leaflet"
	s.town.add("arcade", 72.7, 9.0, 0, {"t": "FLEET", "c": "2a3a6a"}, {"id": "arcade", "name": "The arcade machine", "solid": true})
	p.things["arcade"].use = true


func settle() -> void:
	var p := s.town.p
	var there := always or day() % 6 == 5
	if there == p.things.has("van"): return
	if not there:
		p.remove("van")
		return
	s.town.add("h_van", 80.0, 42.8, 90, {}, {"id": "van", "name": "A van", "solid": true})
	p.things["van"].use = true
	p.things["van"].reach = 2.6
	p._mark_paths()


func use(id: String) -> bool:
	var l: Array = {"leaflets": LEAFLETS, "van": VAN, "arcade": ARCADE}.get(id, [])
	if l.is_empty(): return false
	var n := int(G.flags.get("nod_" + id, 0))
	G.flags["nod_" + id] = n + 1
	Sound.play({"leaflets": "paper", "arcade": "beep"}.get(id, "creak"), -8.0)
	await g.talk([l[n % l.size()]])
	return true
