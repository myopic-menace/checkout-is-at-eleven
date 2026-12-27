class_name Today
extends RefCounted
## What sort of day it's going to be: the rooms there are to do, and one thing for afterwards. It comes up as a small card in the corner of
## a morning and again whenever a room's been done (see ui.gd), and it's at the top of the notes.

var g: Game
var s: Story

## The one thing, by day, so that a card in the morning doesn't give away what the afternoon's got in it.
const AFTER := {1: "Ask in town why everybody dreams here", 2: "Call on Dr. Lindqvist", 3: "Have a walk around town", 4: "Look in on Doris, at the laundry", 5: "Look in on Sol, by the pillow", 6: "Look in on Nell, at the desk", 7: "Lunch, at the diner", 8: "Call on Dr. Lindqvist",
	9: "Ask a pillow a favor", 10: "Something about clothespins", 11: "Somebody's under suspicion", 12: "Pie, if there's any left", 13: "Keep your ears open", 14: "Look east, about sundown", 15: "Everybody's meeting in the lobby"}


## Where today starts and stops, in the story's steps.
func _span() -> Array:
	var from := s.n
	while from > 0 and s.steps[from].get("spot", "") is String and s.steps[from].get("spot", "") != "bed": from -= 1
	var to := s.n + 1
	while to < s.steps.size() and s.steps[to].get("spot", "") is String and s.steps[to].get("spot", "") != "bed": to += 1
	return [from, to]


func _is_room(st: Dictionary) -> bool: return st.get("place", "town") == "town" and st.get("at", "") is String and String(st.get("at", "")).begins_with("door")


## The day's rooms, as places in the story's steps.
func _doors() -> Array:
	var q := _span()
	return range(q[0], q[1]).filter(func(i: int) -> bool: return _is_room(s.steps[i]))


## The first thing there is to do that isn't a room, or seeing somebody off from one. -1 if there isn't one.
func _after() -> int:
	var l := _doors()
	if l.is_empty(): return -1
	for i in range(l[-1] + 1, _span()[1]): # past the dream, and past whoever had it
		if s.steps[i].get("place", "town") == "town": return i + 1
	return -1


func resting() -> bool: return s.now.get("id", "") == "rest"


## Whether there's anything to put on a card at all. Not in the middle of something that has its own.
## Before you've seen Maureen, nobody's told you about any rooms.
func hired() -> bool: return s.past("maureen")


func on() -> bool:
	if s.rounds.day.on() or s.rounds.bell.on or not hired(): return false
	return resting() and not G.flags.get("rooms", []).is_empty() or G.day < Days.DONE and s.now.get("id", "").left(2) not in ["x_", "v_", "o_", "r_"] and not _doors().is_empty()


## [what it says, whether it's done]. The notes have somewhere else for the extra.
func rows(with_extra := true) -> Array:
	if not on(): return []
	var out := []
	if not resting():
		for i: int in _doors(): out.append(["Room %s" % String(s.steps[i].at).trim_prefix("door"), i < _done(i)])
		out.append([AFTER.get(G.day, "Whatever comes up"), false])
		return out
	for q: Dictionary in G.flags.rooms: out.append(["Room %d, %s" % [int(q.room), s.manner.sleeper(q, s.dreams[q.key])], q.done])
	var one := extra() if with_extra else ""
	if one != "": out.append([one, false])
	if with_extra: for q: Array in s.rounds.unlike.notes(): out.append([q[0], q[1]])
	return out


## A room's not done till whoever had it has been seen off.
func _done(i: int) -> int:
	for j in range(i + 1, s.n + 1): if s.steps[j].get("place", "town") == "town": return i + int(j < s.n)
	return i


## On an ordinary day, whichever of these there is.
func extra() -> String:
	if s.nights.waiting(): return s.nights.notes()[0][0]
	if s.rounds.trouble.waiting(): return "See %s, who's got a problem" % s.rounds.trouble.who()
	if not s.strays.letters().is_empty(): return "There's a letter in the mailbox"
	var c: String = s.cans.today()
	if c != "" and int(G.flags.get("rested", 0)) % 3 != 0: return c # two days out of three, somewhere that isn't the motel
	var k: String = s.fixup.next()
	if k != "": return "%s, $%d on Walt's list" % [Fixup.JOBS[k][0], Fixup.JOBS[k][1]]
	var w: Array = s.rounds.season.notes()
	return w[0][0] if not w.is_empty() and not w[0][1] else ""


## Told whenever there's something new to do: the card comes up if it's got something new on it.
func show() -> void:
	if G.place != "town" or not on(): return
	if not resting() and not s.n in _doors() and s.n != _after(): return
	g.ui.show_today("Today", rows())
