class_name NightWindow
extends RefCounted
## The other lost and found. It's on Main Street, and it's only open after dark, and it says so. It's for things you haven't lost yet.
## State: G.flags.window = {met: whether you've seen that it's shut, got: how many times you've been given something, day: the last of them}

var g: Game
var s: Story

const AT := Vector3(40.4, 0, 37.0)
const FROM := 3
const LOOK := [["A button", "You'll lose it next winter. It's been a weight off, knowing that."], ["A left glove", "It fits. You never had it, and you'd know it anywhere."],
	["A photograph", "It's you, and an owl in a visor, shaking hands through a window. You've both got your eyes shut."]]


func st() -> Dictionary: return G.flags.get_or_add("window", {"met": false, "got": 0, "day": 0})
func got() -> int: return int(G.flags.get("window", {}).get("got", 0))
func today() -> int: return G.day + int(G.flags.get("rested", 0))
func open() -> bool: return s.town.part() == "eve"


## Told whenever people change places.
func settle() -> void:
	var p := s.town.p
	var want := "" if today() < FROM else "up" if open() else "down"
	if p.things.has("nightwindow") and p.things["nightwindow"].get("is", "") != want: p.remove("nightwindow")
	if want != "" and not p.things.has("nightwindow"):
		s.town.add("k_window", AT.x, AT.z, 25, {"up": 1} if want == "up" else {}, {"id": "nightwindow", "name": "Lost and found, nights", "solid": true})
		p.things["nightwindow"].merge({"use": true, "is": want, "reach": 1.9}, true)
		p._mark_paths()
	for i in LOOK.size():
		var id := "kept_night%d" % i
		if i < got() and not p.things.has(id):
			s.town.add("k_frame", 50.09, 7.5 + i * 0.75, 90, {"k": ["button", "glove", "photo"][i]}, {"id": id, "name": LOOK[i][0], "look": LOOK[i][1], "free": true})
		elif i >= got(): p.remove(id)


func use(id: String) -> bool:
	if id != "nightwindow": return false
	var o := st()
	o.met = true
	if not open():
		await g.talk(["The shutter's down. LOST AND FOUND, it says, and OPEN AFTER DARK." if got() == 0 else "The shutter's down till dark.", "Somebody's snoring in there. There's a bit of a hoot on the end of it."])
		return true
	Sound.play("hoot", -8.0)
	if int(o.day) == today():
		await g.talk(["\"One a night,\" says the owl. \"It's a small drawer.\""])
		return true
	if got() >= LOOK.size():
		await g.talk([["The owl looks you up on a card. \"Nothing tonight,\" it says. \"You're hanging on to things.\"", "\"There was somebody in for an umbrella,\" says the owl. \"I said, it isn't Thursday yet.\"", "It's doing the crossword. \"Six letters,\" it says. \"Something you put down for a second.\""][today() % 3]])
		return true
	match got():
		0: await g.talk(["The shutter's up. There's an owl in there, in a green visor, doing the crossword.", ["You", "Hi. Has anybody handed in anything of mine?"], "\"Not yet,\" says the owl. It looks through a drawer. \"Here we are. You lose this next winter.\"", "It's a button.", ["You", "I don't have a coat with a..."], "\"No,\" says the owl. \"It's a lovely coat.\""])
		1: await g.talk(["\"One glove,\" says the owl. \"Left. You'll tell people you never had it.\"", ["You", "I never had it."], "The owl writes that down. You try the glove on. It's got your thumb."])
		2: await g.talk(["The owl's got it out ready, face down on the counter. It's a photograph.", "It's the two of you, through the window, shaking hands.", ["You", "We haven't done that."], "The owl puts down its pencil, and holds out a wing."])
	o.got = got() + 1
	o.day = today()
	G.save()
	Sound.play("item")
	settle()
	g.ui.toast(LOOK[got() - 1][0], "It's up on your wall, in Room 0." if got() < LOOK.size() else "It's up on your wall, in Room 0. That's the drawer empty.", UI.AMBER)
	return true


func notes() -> Array:
	if not bool(G.flags.get("window", {}).get("met", false)): return []
	if got() >= LOOK.size(): return [["From the night lost and found: %d of %d, on your wall" % [got(), LOOK.size()], true]]
	if today() < FROM: return [] # met it the time before, and it isn't there yet
	return [["The lost and found on Main Street, by the motel sign. It's only open after dark%s" % ("" if got() == 0 else ": %d of %d so far" % [got(), LOOK.size()]), false, "at:nightwindow"]]
