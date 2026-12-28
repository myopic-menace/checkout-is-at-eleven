extends Node
## Saved games made by versions that people have really had, opened in this one: they have to be where they were, with what they had.
## The ones kept in tests/old were made by the robot in the released games. A new one goes in there whenever how a game's saved changes.
## godot --headless --fixed-fps 60 --path game res://tests/old.tscn -- [--dir=/somewhere/else] [--part=0/4]

var g: Game
var bad := 0
var keep := func() -> void: pass # what tests/leaks.gd does with each before it's put away


func _ready() -> void:
	var dir := "res://tests/old"
	var part := [0, 1]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.get_slice("=", 1)
		if a.begins_with("--part="): part = [int(a.get_slice("=", 1).get_slice("/", 0)), int(a.get_slice("/", 1))]
	Record.path = "user://old-record.json"
	G.path = "user://old.json"
	g = load("res://main.tscn").instantiate()
	add_child(g)
	for i in 20: await get_tree().process_frame
	if part[0] == 0: _names("--write" in OS.get_cmdline_user_args())
	var l := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
	for i in l.size():
		if i % int(part[1]) == int(part[0]): await _open(dir + "/" + l[i], l[i])
	for f in DirAccess.get_files_at("user://"): if f.begins_with("old"): DirAccess.remove_absolute("user://" + f)
	print("OLD PASSED, %d of them" % l.size() if bad == 0 and not l.is_empty() else "OLD FAILED: %d" % bad)
	get_tree().quit(1 if bad > 0 or l.is_empty() else 0)


## Every step there's ever been, in tests/old/steps.txt. A saved game only knows where it was by the name of one, and if that's gone it
## starts the whole story again, so whatever's in the list has to be here still, or in Story.WAS. --write puts the new ones in.
func _names(write: bool) -> void:
	g.story._hand_out()
	var now := {}
	for st: Dictionary in g.story.steps: now[st.id] = true
	for k: String in Nights.ORDER: for st: Dictionary in g.story.nights.dreams[k].steps(): now["x_%s_%s" % [k, st.id]] = true
	var was := FileAccess.get_file_as_string("res://tests/old/steps.txt").split("\n", false)
	for id: String in was:
		if now.has(id) or now.has(Story.WAS.get(id, "")): continue
		bad += 1
		print("WRONG a saved game could be at %s, and there's no such step any more. Story.WAS says where it carries on from" % id)
	var new := now.keys().filter(func(id: String) -> bool: return not id in was)
	if not new.is_empty(): print("NEW STEPS, for steps.txt: ", ", ".join(new))
	if write: FileAccess.open("res://tests/old/steps.txt", FileAccess.WRITE).store_string("\n".join(Array(was) + new) + "\n")


func _open(from: String, called: String) -> void:
	var was: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from))
	for end in ["", ".new", ".bak"]: DirAccess.remove_absolute(G.path + end)
	var f := FileAccess.open(G.path, FileAccess.WRITE)
	f.store_string(JSON.stringify(was))
	f.close()
	g._from_title(true)
	for i in 600:
		await get_tree().process_frame
		if g.ui.talk.visible and not g.ui._asking: g.ui.advanced.emit()
		for c in g.ui.over.get_children(): if c is Remind and not c.ended and c.t > 0.4: c.end(1.0) # these are all more than three days old by now, so it says where they were, and waits for a button
		if i > 30 and g.playing and g.busy == 0 and not g.ui.talk.visible and g.ui.goal_label.text != "": break
	var why := []
	if G.step_id != was.step_id and not (was.step_id == "rest" and G.day < Days.DONE): why.append("it was at %s, and it's at %s" % [was.step_id, G.step_id]) # there's more story now than there was
	elif G.place == was.get("place") and was.get("at", []).size() == 3 and not g.story.now.has("live"):
		var off := Vector3(was.at[0], 0, was.at[2]).distance_to(g.you.position * Vector3(1, 0, 1))
		if off > 4.0: why.append("you're %.0f away from where you stopped" % off)
	if G.called != was.called or G.tips < was.tips or int(G.day) != int(was.day) and int(G.day) != int(g.story.now.get("day", -1)): why.append("somebody else's name, tips or day")
	for k: String in was.keeps: if not k in G.keeps: why.append("%s has gone" % k)
	if not g.playing or g.place == null or g.you == null or g.place.floor_at(g.you.position) <= Place.NONE + 1.0: why.append("there's nowhere to stand in %s" % G.place)
	if g.ui.goal_label.text == "" and g.busy == 0: why.append("there's nothing to be done")
	if was.step_id == "rest" and was.flags.get("fifteen", false) and int(was.flags.get("rested", 0)) > 1 and not was.flags.has("nights") and not g.story.nights.waiting(): why.append("nobody's come about the night off")
	if not why.is_empty(): bad += 1
	print("%s %s%s" % ["WRONG" if not why.is_empty() else "ok   ", called, "" if why.is_empty() else ": " + ", ".join(why)])
	await keep.call()
	g._leave_place()
	for c in g.ui.over.get_children(): c.free()
	g.busy = 0
