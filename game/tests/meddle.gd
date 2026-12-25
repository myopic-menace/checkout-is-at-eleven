extends "res://tests/robot.gd"
## The story, by somebody who can't leave anything alone: before every single thing the story asks for in town, something else is done
## first. Walt mends something, or there's a stay in a cabin, or a side story goes on a step, or it's breakfast, a fire, or a rest.
## Whatever the story wants has still got to be there afterwards. godot --headless --path game --fixed-fps 30 -- --robot --meddle [--first=n] [--until=step]

const WAYS := ["mend", "cabin", "side", "eat", "fire", "leave", "mend_side", "cabin_leave"]
var first := 0
var n := 0
var done_ := {} # step: true


func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--first="): first = int(a.get_slice("=", 1))
	super()
	extras = false


func _process(dt: float) -> void:
	if g.playing and g.busy == 0 and g.place and g.story.running and g.ui.over.get_child_count() == 0 and G.place == "town" and not g.story.now.is_empty() and g.story.now.get("id", "").left(2) not in ["v_", "r_"] and g.story.now.id != "rest" and not done_.has(G.step_id) and is_processing():
		if g.story.fixup.quiet():
			done_[G.step_id] = true
			_meddle(WAYS[(first + n) % WAYS.size()])
			n += 1
			return
	super(dt)


func _meddle(way: String) -> void:
	set_process(false)
	stuck = 0.0
	var f := g.story.fixup
	var id := G.step_id
	var hour := G.hour
	print("MEDDLE ", way, " at ", id)
	for w in way.split("_"):
		match w:
			"mend":
				G.done("walts_list")
				var k: String = Fixup.JOBS.keys().filter(func(q: String) -> bool: return not f.did(q) and f.open(q)).front() if f.many() < Fixup.JOBS.size() else ""
				if k == "": await f.rebuild(g.you.position)
				else:
					G.tips += Fixup.JOBS[k][1]
					G.flags.erase("mends")
					await f.mend(k)
			"cabin":
				if G.day < 4: continue
				for q: String in ["cabin1", "cabin2"]: if not f.did(q): await f.given(q)
				G.flags["stayed"] = {}
				var c := g.story.cabins
				await c.use(["door21", "door22"][n / 8 % 2])
				set_process(true) # the stay's played like anything else
				var t := 0
				while G.place != "town" and t < 20000:
					t += 1
					await get_tree().process_frame
				while g.busy > 0 or not g.playing or G.step_id.begins_with("v_"): await get_tree().process_frame
				set_process(false)
			"side":
				for q: Dictionary in g.story.favors.jobs().slice(0, 2):
					if not g.story.wants(q.at) and g.place.things.has(q.at):
						print("  SIDE ", q.goal)
						await g.use(q.at)
			"eat": await g.story.town.breakfast()
			"fire":
				if f.did("fire"): await f._fire()
			"leave":
				g._leave_place()
				g.begin(true)
				while not g.playing or g.busy > 0: await get_tree().process_frame
	for i in 5: await get_tree().process_frame
	if g.busy != 0: print("MEDDLED BUSY ", g.busy, " at ", id, " after ", way)
	if G.step_id != id: print("MEDDLED MOVED from ", id, " to ", G.step_id, " after ", way)
	if G.hour < hour - 0.01: print("MEDDLED CLOCK at ", id, " after ", way, ": ", hour, " to ", G.hour)
	for q: String in g.story.targets(g.story.now):
		if g.story.wants(q) and not g.place.things.has(q): print("MEDDLED GONE: ", q, " at ", id, " after ", way)
		elif g.story.wants(q):
			var way_ := g.place.path(g.you.position, g.place.things[q].at)
			if way_.is_empty() or way_[-1].distance_to(g.place.things[q].at * Vector3(1, 0, 1)) > g.place.things[q].reach + 0.4: print("MEDDLED OUT OF REACH: ", q, " at ", id, " after ", way)
	tried = {}
	set_process(true)
