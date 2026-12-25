class_name Disk
## Writing things down so that they stay written. What's there already isn't touched until the new one's been read back, word for word,
## and the one before is always kept beside it. Saved games, copies of them and what's shared between them all go through here.


## Whether it got there.
static func put(path: String, d: Dictionary) -> bool:
	var words := JSON.stringify(d)
	if words == "" or not _write(path + ".new", words): return false
	if not whole(path).is_empty(): # never let a broken one push out the last good one
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".new", path) == OK and FileAccess.get_file_as_string(path) == words


## The same for words of any kind: `fits` says whether what's in a file is all there.
static func put_words(path: String, words: String, fits: Callable) -> bool:
	if not _write(path + ".new", words) or not fits.call(path + ".new"): return false
	if FileAccess.file_exists(path) and fits.call(path): DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".new", path) == OK


static func _write(path: String, words: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null: return false
	f.store_string(words)
	f.flush()
	f.close()
	return FileAccess.get_file_as_string(path) == words


## What's in one file, if all of it's there.
static func whole(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(path)) == OK and j.data is Dictionary else {}


## The best there is of it. If the last one never got as far as its proper place, it's still the last one.
static func best(path: String, fits: Callable) -> Dictionary:
	var main := whole(path)
	var late := whole(path + ".new")
	var was := whole(path + ".bak")
	if not fits.call(main): main = {}
	if not fits.call(late): late = {}
	if not late.is_empty() and (main.is_empty() or float(late.get("when", 0)) > float(main.get("when", 0))): return late
	if not main.is_empty(): return main
	return was if fits.call(was) else {}


## Put where the game won't look, as path.gone. Nothing's taken away until that's there.
static func away(path: String, d: Dictionary) -> bool:
	if not _write(path + ".gone.new", JSON.stringify(d)): return false
	if DirAccess.rename_absolute(path + ".gone.new", path + ".gone") != OK: return false
	var ok := true
	for end: String in [".bak", ".new", ""]: # the real one last, or an older one would turn up in its place
		if FileAccess.file_exists(path + end): ok = DirAccess.remove_absolute(path + end) == OK and ok
	return ok
