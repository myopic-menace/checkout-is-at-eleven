class_name Cabinet
## The machine in the corner of the diner. It's got the small games in it that you've met, one after another and a bit harder each
## time, for as long as you can keep it up. It remembers how far you got, and it doesn't count for anything.

## What it's called on the machine, what it says about it, and the step of the story you've to be past to have met it.
const ALL := {
	"pairs": ["Odd socks", "Turn two over. They're a pair, or they shake hands.", ["socks_bed"]],
	"choir": ["Say it back", "Somebody sings a bit. You sing the bit. It isn't sorry.", ["choir_bed"]],
	"basket": ["Mind your head", "Pears are free. Anything with a price on isn't.", ["pears_bed"]],
	"stack": ["Best white", "Pillows, straight up. They want to be a tower. Let them.", ["quarry_bed"]],
	"chop": ["Soup, in time", "The vegetables come to you. Don't keep them waiting.", ["garden_bed"]],
	"balance": ["Too many plates", "Lean the other way. No, the OTHER other way.", ["orbit_bed"]],
	"sled": ["Tea tray", "It doesn't steer. It takes suggestions.", ["mountain_bed"]],
	"buzz": ["Finger on the button", "Know the answer. Know it before he does.", ["gameshow_bed"]],
	"carry": ["Eleven cups", "Walk like nobody's asked you to.", ["china_bed"]],
	"stoke": ["Keep it in", "One more. Not that much more.", ["train_bed"]],
	"horn": ["Long and short", "It's rude not to answer a foghorn.", ["cabin:fog"]],
	"ease": ["Gently does it", "It's been stuck since 1911. It can wait another second.", ["cabin:general"]],
}
const LIVES := 3
const MORE := ["It's a bit harder. It's a bit pleased.", "It's stopped going easy on you. That was easy.", "It's sat up a little.", "It makes a noise like a small parade.", "It says it knew somebody who got this far. Once.", "A light's come on that Bev's never seen."]
const AGAIN := ["It's the same round again. It didn't see anything.", "The same one again. It's on your side, really.", "Again. It's told nobody."]
const HIGH := ["NEW BEST. It's asked for your initials. You put them in. They're in there for good.", "NEW BEST. The machine's playing a tune. Bev's humming it. She doesn't know she is.", "NEW BEST. Somebody in the end booth claps, and goes back to their pie."]
const LOW := ["GAME OVER, it says. Then, smaller: \"IT WAS LOVELY, THOUGH.\"", "GAME OVER. It gives you your quarter back. It's warm.", "GAME OVER. PLAYER ONE MAY LIE DOWN."]


static func met(s: Story, k: String) -> bool:
	return ALL[k][2].any(func(id: String) -> bool: return s.cabins.visits(id.get_slice(":", 1)) > 0 if id.begins_with("cabin:") else G.day >= Days.DONE or s.index.has(id) and s.past(id))


static func best(k: String) -> int: return int(G.flags.get("cabinet", {}).get(k, 0))


## Round `n` of that, counting from nought.
static func deal(k: String, n: int) -> Mini:
	var o := {"head": "%s, round %d" % [ALL[k][0], n + 1], "cabinet": true, "harder": minf(n * 0.22, 1.8), "quick": 1.0 + minf(n * 0.09, 0.8), "need": mark(k, n)}
	match k:
		"pairs":
			o["n"] = mini(4 + n, 8)
			return Small2.Pairs.new(o)
		"choir":
			o.merge({"who": ["Doris", "Leon", "Burt", "Mavis"], "rounds": [3 + n / 2, 4 + n / 2]})
			return Small.Choir.new(o)
		"basket":
			o["n"] = mini(8 + n, 16)
			return Small2.Basket.new(o)
		"stack":
			o["n"] = mini(5 + n / 2, 8)
			return Small.Stack.new(o)
		"chop":
			var bars := ["x-x-", "x-xx", "xxx-", "xxxx"]
			var tune: Array = []
			for i in 4 + mini(n, 4): tune.append(bars[mini(randi() % 2 + randi() % (1 + mini(n, 2)), 3)])
			o["tune"] = tune + ["x---"]
			return Small2.Chop.new(o)
		"balance":
			o["pace"] = 0.075 * float(o.quick)
			return Small2.Balance.new(o)
		"sled":
			o["what"] = "Mittens"
			return Small.Sled.new(o)
		"carry": return Small3.Carry.new(o)
		"stoke": return Small3.Stoke.new(o)
		"horn":
			o["rounds"] = [2 + n / 2, 3 + n / 2]
			return Small3.Horn.new(o)
		"ease":
			o["rounds"] = [["The shoulder", 0.86], ["The elbow", 0.76], ["That one finger", 0.68]].slice(0, 2 + mini(n / 2, 1))
			return Small3.Ease.new(o)
	o.merge({"rival": "The Machine", "crowd": "guests", "asked": Gameshow.ASKED, "quips": ["BEEP. That was me.", "I am a box, and I knew that.", "I have been here since 1981. I've had time.", "BEEP BEEP.", "I do not have a thumb. Think about that."],
		"cheers": ["CORRECT. I'm flashing.", "YES. A little light's come on.", "RIGHT. I'd clap.", "CORRECT. Tell nobody.", "YES. I felt that in my coin slot."], "jump": "ELEVEN. ...I was adding something up."})
	return Buzz.new(o)


## How well that has to go for the next round to come.
static func mark(k: String, n: int) -> float:
	match k:
		"pairs": return minf(0.4 + n * 0.02, 0.5)
		"choir", "balance", "buzz": return 0.99
		"basket": return 0.76
		"stack": return minf(0.5 + n * 0.03, 0.7)
		"chop", "carry", "stoke", "horn", "ease": return 0.65
	return minf(0.5 + n * 0.03, 0.75) # the tray


static func use(g: Game) -> void:
	if ALL.keys().all(func(k: String) -> bool: return not met(g.story, k)):
		Sound.play("bonk", -12.0)
		await g.talk(["The screen's gray. It says \"DREAM SOMETHING FIRST\", and then \"THANK YOU\"."])
		return
	var at := 0
	while true:
		var i := int(await g.play(Page.new({"s": g.story, "at": at})))
		if i < 0 or not g.playing: return
		at = i
		await run(g, ALL.keys()[i])
		if g.robot: return


static func run(g: Game, k: String) -> void:
	var was := best(k)
	var n := 0
	var lives := LIVES
	while lives > 0:
		var m := deal(k, n)
		var left := [false]
		m.over.connect(func(_s: float) -> void: left[0] = m.robot and g.robot == null)
		var how: float = await g.play(m)
		if left[0]: break # they'd had enough, and said so
		if how >= mark(k, n):
			n += 1
			_keep(k, n)
			if g.robot and n >= 2: break
			g.ui.toast("Round %d" % (n + 1), MORE[(n - 1) % MORE.size()], UI.AMBER)
		else:
			lives -= 1
			if lives > 0: g.ui.toast("Two tries left" if lives == 2 else "One try left", AGAIN[(n + lives) % AGAIN.size()], UI.PINK)
		await g.wait(0.5)
	if n > was: await g.talk([HIGH[n % HIGH.size()]])
	elif lives == 0: await g.talk([LOW[(n + was) % LOW.size()]])
	G.save()


static func _keep(k: String, n: int) -> void:
	var b: Dictionary = G.flags.get_or_add("cabinet", {})
	b[k] = maxi(int(b.get(k, 0)), n)


## The front of it. The score's which one was picked, or less than nothing.
class Page extends Mini:
	var at := 0
	var ids: Array = Cabinet.ALL.keys()

	func _init(opts := {}) -> void:
		super(opts)
		page_only = true

	func begin() -> void: at = int(o.get("at", 0))

	func can(i: int) -> bool: return Cabinet.met(o.s, ids[i])

	func auto() -> void:
		for i in ids.size():
			if can(i):
				end(i)
				return
		end(-1.0)

	func cell(i: int) -> Rect2: return Rect2(size / 2 + Vector2(-456 + (i % 2) * 464, -218 + i / 2 * 68), Vector2(448, 58))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended: return
		if e.is_action_pressed("g_down"): at = (at + 2) % ids.size() if at + 2 < ids.size() or not Nudge.again else at
		elif e.is_action_pressed("g_up"): at = posmod(at - 2, ids.size()) if at >= 2 or not Nudge.again else at
		elif e.is_action_pressed("g_right") or e.is_action_pressed("g_left"): at ^= 1
		elif e.is_action_pressed("g_back") or e.is_action_pressed("g_pause"): end(-1.0)
		elif e is InputEventMouseMotion:
			for i in ids.size():
				if cell(i).has_point(under(e.position)): at = i
			return
		elif pressed(e):
			if e is InputEventMouseButton and not cell(at).has_point(under(e.position)): return
			if can(at):
				Sound.play("beep", -8.0)
				end(at)
			else: Sound.play("bonk", -10.0)
			get_viewport().set_input_as_handled()
			return
		else: return
		Sound.play("tick", -14.0)
		get_viewport().set_input_as_handled()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.8))
		fit(Vector2(1010, 680))
		var a := Rect2(size / 2 - Vector2(490, 325), Vector2(980, 650))
		draw_rect(a, Color("0e1a1c"))
		draw_rect(a, UI.TEAL, false, 3)
		text(a.position + Vector2(34, 64), "Again?", 50, UI.PINK, Kit.neon)
		var small := "Three goes. It gets harder."
		text(Vector2(a.end.x - 34 - Kit.ui.get_string_size(small, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, a.position.y + 58), small, 24, UI.TEXT)
		for i in ids.size():
			var r := cell(i)
			var had := can(i)
			draw_rect(r, Color(UI.TEAL, 0.14) if had else Color(1, 1, 1, 0.04))
			if i == at: draw_rect(r.grow(3), UI.PINK, false, 4)
			text(r.position + Vector2(18, 39), Cabinet.ALL[ids[i]][0] if had else "Not met yet", 28, UI.TEXT if had else UI.DIM, Kit.bold if had else Kit.ui)
			if not had: continue
			var b := Cabinet.best(ids[i])
			var says := "Best %d" % b if b > 0 else "New"
			text(Vector2(r.end.x - 18 - Kit.bold.get_string_size(says, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, r.position.y + 38), says, 24, UI.AMBER if b > 0 else UI.TEAL, Kit.bold)
		middle(Vector2(size.x / 2, size.y / 2 + 234), Cabinet.ALL[ids[at]][1] if can(at) else "You'll know it when you've dreamed it.", 26, UI.TEXT)
		middle(Vector2(size.x / 2, a.end.y - 28), "%s  choose     %s     %s  close" % [Controls.key("move"), "%s  play" % Controls.key("use") if can(at) else "", Controls.key("back")] if can(at) else "%s  choose     %s  close" % [Controls.key("move"), Controls.key("back")], 22, UI.DIM)
		for i in 160: draw_line(Vector2(a.position.x, a.position.y + i * 4 + 2), Vector2(a.end.x, a.position.y + i * 4 + 2), Color(0, 0, 0, 0.1)) # it's an old screen
