class_name Record
## What's remembered whoever's playing: which dreams have been met, the best of every day, and the best nights.
## It lives beside the saved games and never inside one, so that starting over doesn't lose it.

static var path := "user://record.json"
static var home := "" # where the real saved game is, while something else is being played
static var all := {}


static func box(k: String) -> Dictionary:
	if all.is_empty(): _load()
	if not all.has(k) or not all[k] is Dictionary: all[k] = {}
	return all[k]


static func _load() -> void:
	all = {"v": 1}
	for from: String in [path, path + ".bak"]:
		var j := JSON.new()
		if FileAccess.file_exists(from) and j.parse(FileAccess.get_file_as_string(from)) == OK and j.data is Dictionary and j.data.has("v"):
			all = j.data
			return


static func save() -> void:
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify(all))
	f.close()
	if FileAccess.file_exists(path): DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".new", path)


## Which dreams there've been, in any game there is.
static func look(d: Dictionary) -> void:
	var met := box("met")
	var was := met.size()
	var f: Variant = d.get("flags", {})
	if not f is Dictionary: return
	for k: String in f:
		if k.begins_with("dream_") and f[k]: met[k.trim_prefix("dream_")] = 1
	if met.size() != was: save()


## Plays something out of a saved game of its own, so that nothing in it can touch the real one.
static func away(to: String) -> void:
	if home == "": home = G.path
	G.path = to


static func back() -> void:
	if home != "": G.path = home
	home = ""
