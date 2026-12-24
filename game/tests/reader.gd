extends RefCounted
## What tests/looks.gd and the robot both know about reading a screen: nothing off the edge, on top of anything else, or out of its box.

const EDGE := 5.0


## What's wrong with what's been written on a page (Mini.noted), as far as `p` goes: [[why, where]]
static func page(l: Array, p: Mini) -> Array:
	var out := []
	if l.is_empty(): return out
	l = l.filter(func(q: Array) -> bool: return q[3] == l[-1][3]) # the last time it was drawn
	var box := Rect2()
	for i in range(l.size() - 1, -1, -1): # a page with a frame starts with it
		if l[i][0] != "" or l[i][2] != p: continue
		box = l[i][1]
		l = l.slice(i)
		break
	l = l.filter(func(q: Array) -> bool: return q[0] != "" and q[2] == p)
	var whole := Rect2(Vector2.ZERO, p.size).grow(-EDGE)
	var once := {} # some of them draw twice in a frame, and that's not a thing on top of another
	for q: Array in l: once["%s%s" % [q[0], q[1]]] = q
	l = once.values()
	for i in l.size():
		var r: Rect2 = l[i][1]
		if unfinished(l[i][0]): out.append(["\"%s\" has got a hole in it" % l[i][0], r])
		if not whole.encloses(r): out.append(["\"%s\" is off the edge" % l[i][0], r])
		if box.has_area() and box.has_point(r.position) and not box.grow(-6).encloses(r): out.append(["\"%s\" sticks out of its box" % l[i][0], r])
		for j in range(i + 1, l.size()):
			var both := r.intersection(l[j][1])
			if both.size.x > 1.5 and both.size.y > 2.5: out.append(["\"%s\" is on top of \"%s\"" % [l[i][0], l[j][0]], both])
	if p is Mini.Menu:
		for i in p.rows.size():
			var s: String = p.rows[i][0].call() if p.rows[i][0] is Callable else p.rows[i][0]
			for q: Array in l:
				if q[0] == s and q[1].end.x > p.row_rect(i).end.x - (60 if p.turns(i) else 8): out.append(["\"%s\" doesn't fit its row" % s, q[1]])
	return out


## Somewhere a word or a number should have gone, and didn't.
static func unfinished(s: String) -> bool:
	return "{" in s or "}" in s or "%s" in s or "%d" in s or "<null>" in s or "<Object" in s or "nan" == s.to_lower() or "Nil" in s or "$-" in s or "-0" in s


## And with what's up while you're walking about, or being talked to.
static func about(ui: UI) -> Array:
	var out := []
	var l := []
	for q: Array in [["the goal", ui.goal_box], ["who's talking", ui.talk], ["the tool", ui.tool_box], ["the button", ui.prompt]]:
		if q[1].is_visible_in_tree() and q[1].modulate.a > 0.2: l.append([q[0], q[1].get_global_rect()])
	for q: Array in [["the clock", ui.clock], ["the hint", ui.hints]]:
		if not q[1].is_visible_in_tree() or q[1].text == "" or q[1].modulate.a < 0.2: continue
		var r: Rect2 = q[1].get_global_rect()
		var w: float = q[1].get_theme_font("font").get_string_size(q[1].text, HORIZONTAL_ALIGNMENT_LEFT, -1, q[1].get_theme_font_size("font_size")).x
		l.append([q[0], Rect2(r.get_center().x - w / 2 if q[1] == ui.hints else r.end.x - w, r.position.y, w, r.size.y)])
	for c: Control in ui.toasts.get_children():
		if c.modulate.a > 0.2: l.append(["some news", c.get_global_rect()])
	for b: Array in ui.barks:
		if is_instance_valid(b[1]) and b[1].visible and b[1].modulate.a > 0.2: l.append(["what's said in passing", b[1].get_global_rect()])
	for c: Label in [ui.goal_label, ui.goal_sub, ui.talk_text, ui.talk_name, ui.prompt_label, ui.hints, ui.clock, ui.tool_label]:
		if c.is_visible_in_tree() and unfinished(c.text): out.append(["\"%s\" has got a hole in it" % c.text, c.get_global_rect()])
	var whole := Rect2(ui.global_position, ui.size)
	for i in l.size():
		var r: Rect2 = l[i][1]
		if l[i][0] != "the button" and not whole.grow(-3).encloses(r): out.append(["%s is off the edge" % l[i][0], r])
		for j in range(i + 1, l.size()):
			var both := r.intersection(l[j][1])
			if l[i][0] == l[j][0] and l[i][0] != "some news" or "what's said in passing" in [l[i][0], l[j][0]] and not l[i][0] in ["the goal", "the clock", "the button"]: continue # they talk over one another, and under the rest
			if both.size.x > 3.0 and both.size.y > 3.0: out.append(["%s is on top of %s" % [l[i][0], l[j][0]], both])
	return out
