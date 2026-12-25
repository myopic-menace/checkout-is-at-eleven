extends Node
func _ready() -> void:
	var g: Game = load("res://main.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	await get_tree().process_frame
	g.set_process(false)
	var s := g.story
	if s == null: print("no story"); get_tree().quit(); return
	for d in range(1, 16):
		G.day = d
		var mm: Array = []
		for who: String in Cast.LOOKS:
			if s.days.lines(who) == ["Mm."]: mm.append(who)
		print("MM ", d, " ", mm)
	G.day = 16
	for who: String in Cast.LOOKS:
		var all := {}
		var rep := 0
		for r in 12:
			G.flags["rested"] = r
			for q: Variant in s.days.lines(who):
				if all.has(str(q)): rep += 1
				all[str(q)] = r
		print("REST ", who, " ", all.size(), " different, ", rep, " again in 12 days")
	get_tree().quit()
