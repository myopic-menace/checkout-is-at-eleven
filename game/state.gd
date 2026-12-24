extends Node
## Everything the game remembers. Saved whole at each step of the story.

const PATH := "user://save.json"
const KEPT := ["step_id", "flags", "keeps", "looks", "called", "place", "at", "hour", "day", "seconds", "tool", "tips"]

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


func save() -> void:
	var d := {}
	for k: String in KEPT:
		d[k] = get(k)
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(d))
	f.close()
	if _read(path + ".new").is_empty():
		return # it didn't all get written: what's there already is better
	if not _read(path).is_empty(): # never let a broken one push out the last good one
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".new", path)


## A saved game, if there's a whole one in that file.
func _read(from: String) -> Dictionary:
	if not FileAccess.file_exists(from):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(from)) != OK:
		return {}
	return j.data if j.data is Dictionary and j.data.has("step_id") else {}


## The saved game. If that one's been damaged, the one before it.
func saved() -> Dictionary:
	for end: String in ["", ".new", ".bak"]:
		var d := _read(path + end)
		if not d.is_empty():
			return d
	return {}


## Starting over puts the old game to one side, and this swaps the two.
func put_by() -> void:
	var d := saved()
	if d.is_empty(): return
	var f := FileAccess.open(path + ".old", FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(d))


func old() -> Dictionary:
	return _read(path + ".old")


func swap_old() -> void:
	var was := old()
	if was.is_empty(): return
	put_by()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null: f.store_string(JSON.stringify(was))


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
