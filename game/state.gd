extends Node
## Everything the game remembers. Saved whole at each step of the story.
signal kept(ok: bool) # it's been written down, or it couldn't be

const PATH := "user://save.json"
const KEPT := ["step_id", "flags", "keeps", "looks", "called", "place", "at", "hour", "day", "seconds", "tool", "tips", "label", "said"]

var path := PATH
var step_id := "" # where the story is, by name, so that a save still fits when the story grows
var flags := {}
var keeps: Array = [] # soaps, postcards, lost things and what the dreams left behind. Keeps.ALL says what they are
var looks := {} # the housekeeper, as they were made
var called := "" # and their name
var place := ""
var at: Array = [] # where they stood
var hour := 7.0
var day := 1
var seconds := 0.0
var tool := 0 # which of the cart's tools is in hand
var tips := 0.0 # dollars
var said: Array = [] # the last of what people have said: [who, words, colour]
var label := "" # what this saved game's called, if it's been given a name


func wipe() -> void:
	step_id = ""
	flags = {}
	keeps = []
	looks = {}
	called = ""
	place = ""
	at = []
	hour = 7.0
	day = 1
	seconds = 0.0
	tool = 0
	tips = 0.0
	said = []
	label = ""


## Whether it got written down.
func save() -> bool:
	if flags.has("oneday") and path != OneDay.OWN: return true # something of the daily dream's still finishing, and that's the real game's file
	var d := {}
	for k: String in KEPT:
		d[k] = get(k)
	d["when"] = int(Time.get_unix_time_from_system())
	var ok := Disk.put(path, d)
	kept.emit(ok)
	return ok


## Whether that's a saved game, and not only a bit of one.
static func fits(d: Dictionary) -> bool:
	return d.get("step_id") is String and d.step_id != "" and d.get("flags") is Dictionary and d.get("looks", {}) is Dictionary and d.get("keeps", []) is Array


## The saved game. If that one's been damaged, the one before it.
func saved() -> Dictionary: return Disk.best(path, fits)


func restore() -> bool:
	var d := saved()
	if d.is_empty():
		return false
	wipe()
	for k: String in KEPT:
		if d.has(k) and (typeof(d[k]) == typeof(get(k)) or get(k) is int and d[k] is float):
			set(k, int(d[k]) if get(k) is int else d[k])
	return true


func has(id: String) -> bool:
	return id in keeps


func did(f: String) -> bool:
	return flags.get(f, false)


func done(f: String) -> void:
	flags[f] = true


## As if nobody had ever worked here.
func forget() -> void:
	for end: String in ["", ".new", ".bak", ".old"]: DirAccess.remove_absolute(path + end)
	wipe()
