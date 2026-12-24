extends SceneTree
## Spoils the saved game in every way that happens, and checks you get one back.
## godot --headless --path game -s res://tests/saves.gd (give it its own HOME)

var bad := 0


func _init() -> void:
	await process_frame
	var g: Node = root.get_node("G")
	g.path = "user://spoiled.json"
	g.forget()
	_is("nothing saved", g.saved().is_empty())
	g.wipe()
	g.step_id = "one"
	g.save()
	_is("saved once", g.saved().get("step_id") == "one")
	g.step_id = "two"
	g.save()
	_is("saved twice", g.saved().get("step_id") == "two")
	_spoil(g.path, "")
	_is("empty file", g.saved().get("step_id") == "one")
	_spoil(g.path, "{\"step\": 3, \"step_")
	_is("half a file", g.saved().get("step_id") == "one")
	g.step_id = "three"
	g.save()
	_is("saved over a broken one", g.saved().get("step_id") == "three")
	_spoil(g.path, "??")
	_is("the last good one was kept", g.saved().get("step_id") == "one")
	DirAccess.remove_absolute(g.path)
	_is("file gone", g.saved().get("step_id") == "one")
	_is("restores", g.restore() and g.step_id == "one")
	g.put_by()
	g.step_id = "new"
	g.save()
	g.swap_old()
	_is("swapped back", g.saved().get("step_id") == "one" and g.old().get("step_id") == "new")
	g.forget()
	_is("forgotten", g.saved().is_empty())
	print("SAVES PASSED" if bad == 0 else "SAVES FAILED: %d" % bad)
	quit(bad)


func _spoil(path: String, with: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(with)
	f.close()


func _is(what: String, so: bool) -> void:
	if not so:
		bad += 1
		print("  WRONG: ", what)
