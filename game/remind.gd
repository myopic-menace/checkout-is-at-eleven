class_name Remind
extends Mini
## For somebody who's been away a while: what day it is, what's happened, and what they were just about to do.

var lines: Array = []


func _init(opts := {}) -> void:
	super(opts)
	page_only = true


func begin() -> void:
	var s: Story = o.story
	var far: Array = After.so_far(s) if not G.flags.has("sandbox") else []
	for q: Array in far.slice(maxi(0, far.size() - 3)): lines.append(q[0])
	if G.flags.has("sandbox"): lines.append("Just the motel, day %d. Nobody's checked out who wasn't meant to." % (int(G.flags.get("rested", 0)) + 1))
	elif int(G.flags.get("rested", 0)) > 0: lines.append("That was all a while ago. You've done %d more day%s since." % [int(G.flags.rested), "" if int(G.flags.rested) == 1 else "s"])
	elif far.is_empty(): lines.append("You'd only just started. You've got a cart, and it squeaks.")
	for i in range(G.said.size() - 1, -1, -1): # the last thing anybody else said
		var q: Array = G.said[i]
		if q[0] in ["", "You", "News", G.called] or str(q[1]).length() > 150: continue
		lines.append("The last thing you heard was %s: \"%s\"" % [q[0], q[1]])
		break


func auto() -> void: end(1.0)


func _input(e: InputEvent) -> void:
	if ended or t < 0.4: return
	if not pressed(e) and not e.is_action_pressed("g_back") and not e.is_action_pressed("g_pause"): return
	get_viewport().set_input_as_handled()
	Sound.play("paper", -6.0)
	end(1.0)


func _draw() -> void:
	frame("Where were we?", "%s to get on with it" % Controls.key("use"))
	var s: Story = o.story
	text(area.position + Vector2(26, 86), "You've been away %d days. It's day %d here, and it's %s." % [int(o.days), G.day + int(G.flags.get("rested", 0)), s.clock().split("  ")[-1].strip_edges()], 23, UI.DIM)
	var y := area.position.y + 132.0
	for l: String in lines:
		para(Kit.ui, Vector2(area.position.x + 26, y), l, HORIZONTAL_ALIGNMENT_LEFT, 828, 24, 3, UI.TEXT)
		y += Kit.ui.get_multiline_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, 828, 24).y + 14
	y = area.end.y - 132.0
	text(Vector2(area.position.x + 26, y), "And you were just about to:", 21, UI.TEAL, Kit.bold)
	text(Vector2(area.position.x + 26, y + 34), str(s.now.get("goal", steps_goal(s))), 30, UI.AMBER, Kit.bold)
	var sub := Controls.words(str(s.now.get("sub", "")))
	if sub != "": para(Kit.ui, Vector2(area.position.x + 26, y + 64), sub, HORIZONTAL_ALIGNMENT_LEFT, 828, 21, 2, UI.DIM)


func steps_goal(s: Story) -> String: return str(s.steps[s.n].get("goal", "Get on with your day"))
