class_name OneDay
extends RefCounted
## The dream of the day. The same for the whole of a date: one dream, one odd rule, four jobs, and it's nearly eleven.
## It's a round like any other (see rounds.gd), played out of a saved game of its own.

const OWN := "user://day.json" # where it's kept, and nowhere else
var g: Game
var s: Story
var r: Rounds
var left := 0.0 # seconds till eleven
var going := false
var points := 0
var jobs := 0
var extra := 0
var _was := ""
var _slide := Vector3.ZERO
var _still := 0.0
var _t := 0.0
var _hug: Node3D
var _hugged := 0.0
var _hops := false

const LONG := 300.0
const FAR := {"cake": 2.0, "mountain": 1.4, "weather": 1.4, "golf": 1.25, "library": 1.25, "luggage": 1.25} # there's more walking in some than in others
const FIRST := "2026-12-01"
## What's odd about it: [its name, what's said about it, the twist from rounds.gd that goes with it]
const RULES := {
	"ice": ["Just mopped", "The floor's been polished. You'll stop when it says so.", ""],
	"wind": ["A bit of a draft", "Somebody's left a window open. A big one.", ""],
	"wrong": ["Slippers on the wrong feet", "Left is right. Up is down. The arrow's fine, it's you.", ""],
	"coffee": ["Too much coffee", "Your feet have gone on ahead.", "quick"],
	"tiny": ["The small soup", "It's bigger. No. You're smaller.", "small"],
	"giant": ["The whole pie", "You bang your head on the sky.", "big"],
	"bounce": ["New mattress", "The floor's sprung. All of it.", ""],
	"night": ["Lights out", "Somebody's turned the dream down low.", "night"],
	"fidget": ["Don't stand still", "The clock only hurries when you don't.", ""],
	"hug": ["Somebody wants a hug", "It means well. It takes five seconds.", ""],
	"short": ["Lost your glasses", "It's all a bit close.", ""],
	"lost": ["No arrow", "The arrow's sleeping in. You'll have to look.", ""]}
const WORTH := [1.0, 1.2, 1.4, 1.6] # for each challenge level
const SAID := ["You've got till eleven. It's ten to.", "Quick as you like. Quicker, if you can.", "The clock's going. It doesn't usually do that."]


static func today() -> String: return Time.get_date_string_from_system()
static func number(date: String) -> int: return int(Time.get_unix_time_from_datetime_string(date)) / 86400
static func date_of(n: int) -> String: return Time.get_date_string_from_unix_time(n * 86400)


func on() -> bool: return G.flags.get("oneday", "") != ""
func _far() -> float: return FAR.get(G.flags.round.key, 1.0)
func rule() -> String: return G.flags.round.get("rule", "") if on() else ""


## What there is on a date. Once it's been played it's written down, and doesn't change.
func deal(date: String) -> Dictionary:
	var days := Record.box("days")
	if days.has(date): return days[date]
	var l: Array = Record.box("met").keys().filter(func(k: String) -> bool: return s.dreams.has(k))
	l.sort()
	if l.is_empty(): return {}
	var n := number(date)
	var i: int = hash("day%d" % n) % l.size()
	if l.size() > 1 and i == hash("day%d" % (n - 1)) % l.size(): i = (i + 1) % l.size()
	var out := {"key": l[i], "rule": RULES.keys()[(n * 5 + n / 12) % RULES.size()], "best": 0, "towels": 0, "goes": 0}
	if n % 7 == 3 and l.size() > 1 and Mash.has(l[i]): # Sundays have two dreams in them
		var o := l.filter(func(k: String) -> bool: return k != l[i] and Mash.has(k))
		if not o.is_empty(): out["with"] = o[hash("two%d" % n) % o.size()]
	return out


static func towels(score: int) -> int: return 3 if score >= 700 else 2 if score >= 580 else 1


## Off to it. The real game's put down exactly as it was.
func begin(date: String) -> void:
	for c in g.ui.over.get_children(): c.queue_free()
	var was := G.saved() if Record.home == "" else {}
	if not was.is_empty():
		_looks = was.get("looks", {})
		_called = was.get("called", "")
		_cart = was.get("flags", {}).get("cart", {})
	Record.away(OWN)
	var q := deal(date)
	G.wipe()
	G.looks = _looks if not _looks.is_empty() else Maker.usual()
	G.called = _called if _called != "" else "Robin"
	G.keeps = Keeps.SOAPS + Keeps.SOCKS # they're for finding in the real one
	for t: Array in Game.TOOLS: G.done("tool_" + t[0])
	G.flags["cart"] = _cart
	G.flags["nine"] = true
	G.flags["oneday"] = date
	G.flags["rooms"] = []
	G.flags["round"] = {"key": q.key, "room": s.dreams[q.key].room, "seed": hash(date) % 1000000, "twist": RULES[q.rule][2], "rule": q.rule, "with": q.get("with", ""), "plain": false}
	G.step_id = "r_hello"
	G.hour = 10.5
	left = LONG * _far()
	going = false
	points = 0
	jobs = 0
	extra = 0
	_was = ""
	_slide = Vector3.ZERO
	_hops = false
	g.ui.black.color = Color.BLACK
	g.playing = true
	g.dress()
	if g.cart: g.dress_cart()
	await s.start()


var _looks := {}
var _called := ""
var _cart := {}


func steps(rng: RandomNumberGenerator) -> Array:
	var q: Dictionary = G.flags.round
	var d: Dream = s.dreams[q.key]
	var out := []
	if r.mash.on():
		out = r.mash.steps(rng)
		out.pop_back()
	else:
		out.append({"id": "r_hello", "goal": "See how %s is" % d.guest, "sub": RULES[q.rule][1], "at": "@" + d.guest, "do": r._say.bind(d.guest, Rounds.GUESTS[q.key][0][rng.randi() % 2])})
		var kinds := ["chase", "clean", "lost", "odd", "count", "race", "stars", "sled"]
		if q.key in Mash.PIECES: kinds.erase("race")
		for i in 4: out += r._job(kinds.pop_at(rng.randi() % kinds.size()), i, rng)
	out.append({"id": "r_bed", "goal": "Make the bed", "sub": "And that's that.", "at": "bed", "verb": "Make it", "do": func(_id: String) -> void: await s.dream().tuck(over)})
	return out


func clock() -> String:
	var m := 50.0 + 10.0 * (1.0 - maxf(left, 0.0) / (LONG * _far()))
	return "%s    %d" % ["10:%02d AM" % int(m) if left > 0.0 else "Gone eleven", points]


## Anything that would've been a tip is a few more points.
func tipped(dollars: float) -> void:
	_add(roundi(dollars * 20.0))
	extra += roundi(dollars * 20.0)


func _add(n: int) -> void:
	points += n
	g.ui.toast("+%d" % n, "", UI.TEAL)


# ---------------------------------------------------------------- what's odd about today

func dress(_d: Dream) -> void: pass


func arrive() -> void:
	_hug = null
	if rule() == "hug":
		var at: Vector3 = r._spots(3, 77, 10.0)[2]
		_hug = s.dream().add("d_mitten", at.x, at.z, 45, {"c": "ff7ab0", "face": 1}, {"s": 1.8})
	g.bark(SAID[hash(G.flags.oneday) % SAID.size()])


func tick(dt: float) -> void:
	if not on() or not s.running or not G.place.begins_with("dream_"): return
	_t += dt
	if G.step_id != _was: _next()
	if g.busy > 0:
		if _hops:
			_hops = false
			g.jump = 0.0
		return
	if going: left -= dt
	match rule():
		"ice":
			var now := g.you.facing() * g.you.speed
			_slide = _slide.lerp(now, 1.0 - exp(-dt * Settings.by(2.6, 1.7)))
			g.push = (_slide - now) * 0.85
		"wind": g.push = Vector3(1, 0, 0).rotated(Vector3.UP, _t * 0.23) * Settings.by(0.9, 1.5) * (0.55 + 0.45 * sin(_t * 1.1))
		"wrong": g.steer = -1.0
		"bounce":
			_hops = true
			var k := fmod(_t * 1.35, 1.0)
			g.jump = maxf(0.001, sin(k * PI) * (1.5 if g.you.speed > 0.5 else 0.5))
		"fidget":
			_still = 0.0 if g.you.speed > 0.6 else _still + dt
			if _still > 0.8 and going:
				left -= dt * 2.0
				if fmod(_still, 0.5) < dt: Sound.play("tick", -8.0)
		"short": g.stage.want_zoom = minf(g.stage.want_zoom, g.home_zoom() * 0.66)
		"hug": _hugging(dt)


func _next() -> void:
	var id := G.step_id
	if _was == ("r_other" if r.mash.on() else "r_hello"): going = true
	var a := _was.substr(2, 1)
	if a.is_valid_int() and id.substr(2, 1) != a and id.begins_with("r_"):
		jobs += 1
		_add(100 if not r.mash.on() else 130)
	_was = id


func _hugging(dt: float) -> void:
	if _hug == null or not is_instance_valid(_hug): return
	_hugged = maxf(0.0, _hugged - dt)
	var d := (g.you.position - _hug.position) * Vector3(1, 0, 1)
	if _hugged > 0.0:
		_hug.position.y = maxf(g.place.floor_at(_hug.position), -9.0)
		return
	if d.length() < 1.0:
		_hugged = 7.0
		left -= 5.0
		Sound.play("squeak")
		g.bark(["It needed that.", "There, there. Yes. All right.", "It's got wool in my mouth."][randi() % 3])
		return
	_hug.position += d.normalized() * dt * Settings.by(1.8, 2.5)
	_hug.position.y = maxf(g.place.floor_at(_hug.position), 0.0) + absf(sin(_t * 6.0)) * 0.3
	_hug.rotation.y = atan2(d.x, d.z)


# ---------------------------------------------------------------- how it went

func over() -> void:
	var date: String = G.flags.oneday
	var q := deal(date).duplicate()
	var in_time := maxi(0, int(left / _far()))
	var sum := points + in_time
	var worth: float = WORTH[Settings.level]
	var score := roundi(sum * worth)
	var t := towels(sum)
	var was := int(q.get("best", 0))
	var had := int(q.get("towels", 0))
	q["goes"] = int(q.get("goes", 0)) + 1
	q["best"] = maxi(was, score)
	q["towels"] = maxi(had, t)
	Record.box("days")[date] = q
	var owed := Record.box("owed")
	owed["tips"] = float(owed.get("tips", 0.0)) + maxi(0, t - had) * 2.0
	Record.save()
	g._leave_place()
	var page := Done.new({"rows": [["Again", func() -> void: begin(date)], ["Another day", func() -> void: g.close_top(); calendar(date)], ["To the title", _home]], "back": _home,
		"score": score, "was": was, "towels": t, "lines": [["For your jar at the motel", "$%.2f" % ((t - had) * 2.0)]] if t > had else [], "key": q.key, "name": _name(q)})
	page.robot = g.robot != null
	g.ui.over.add_child(page)
	Sound.music("title")
	await g.ui.fade(0.0, 0.5)
	if g.robot: g.robot.day_over(date, q, sum, in_time)


func _home() -> void:
	for c in g.ui.over.get_children(): c.queue_free()
	g.title()


func _name(q: Dictionary) -> String: return Mash.called(q.key, q["with"]) if q.get("with", "") != "" else s.dreams[q.key].called


## What it says about it on the title.
func words() -> String:
	var had: Dictionary = Record.box("days").get(today(), {})
	return "One short dream against the clock." + ("" if had.is_empty() else " Today's best: %d." % int(had.best))


func calendar(date := "") -> void:
	g.ui.over.add_child(Calendar.new({"day": self, "date": date if date != "" else today()}))


## What the day desk owes whoever's really working here.
func pay() -> void:
	var owed := Record.box("owed")
	var tips := float(owed.get("tips", 0.0))
	if tips <= 0.0 or on(): return
	owed["tips"] = 0.0
	Record.save()
	g.tip(tips, "For the dream of the day.")
	G.save()


## The days of a month, with what there was on each of them.
class Calendar extends Mini:
	const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	const DAYS := ["S", "M", "T", "W", "T", "F", "S"]
	var day: OneDay
	var n := 0
	var last := 0
	var q := {}

	func begin() -> void:
		day = o.day
		last = OneDay.number(OneDay.today())
		n = mini(OneDay.number(o.date), last)
		q = day.deal(OneDay.date_of(n))

	func go(by: int) -> void:
		var to := clampi(n + by, OneDay.number(OneDay.FIRST), last)
		if to == n: return
		n = to
		q = day.deal(OneDay.date_of(n))
		Sound.play("tick", -14.0)

	func box() -> Rect2: return Rect2(size / 2 - Vector2(560, 300), Vector2(1120, 600))

	func first() -> int:
		var d := Time.get_date_dict_from_unix_time(n * 86400)
		return n - int(d.day) + 1

	func cell(i: int) -> Rect2: # the i-th day of the month
		var w := posmod(first() + 4, 7) + i
		return Rect2(box().position + Vector2(30 + (w % 7) * 82, 140 + w / 7 * 72), Vector2(76, 66))

	func long() -> int:
		var d := Time.get_date_dict_from_unix_time(n * 86400)
		return 31 if d.month in [1, 3, 5, 7, 8, 10, 12] else 30 if d.month != 2 else 29 if int(d.year) % 4 == 0 else 28

	func turn_(way: int) -> Rect2: return Rect2(box().position + Vector2(540 if way > 0 else 490, 26), Vector2(44, 40)) # another month, for a mouse

	func play_() -> Rect2: return Rect2(box().position + Vector2(650, 520), Vector2(440, 50))

	func carries(_way: String) -> bool: return true

	func _input(e: InputEvent) -> void:
		if ended or get_index() != get_parent().get_child_count() - 1: return
		if e.is_action_pressed("g_right"): go(1)
		elif e.is_action_pressed("g_left"): go(-1)
		elif e.is_action_pressed("g_down"): go(7)
		elif e.is_action_pressed("g_up"): go(-7)
		elif e.is_action_pressed("g_next"): go(first() + long() - n)
		elif e.is_action_pressed("g_prev"): go(first() - 1 - n)
		elif e.is_action_pressed("g_back"):
			Sound.play("pick", -10.0)
			ended = true
			day._home()
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if play_().has_point(e.position): _play()
			if turn_(1).has_point(e.position): go(first() + long() - n)
			elif turn_(-1).has_point(e.position): go(first() - 1 - n)
			for i in long():
				if cell(i).has_point(e.position): go(first() + i - n)
		elif e.is_action_pressed("g_use"): _play()
		else: return
		get_viewport().set_input_as_handled()

	func _play() -> void:
		if ended or q.is_empty(): return
		ended = true
		Sound.play("key")
		day.begin(OneDay.date_of(n))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.07, 0.72))
		var a := box()
		draw_rect(a, Color("1a1022"))
		draw_rect(a, UI.LINE, false, 2)
		var d := Time.get_date_dict_from_unix_time(n * 86400)
		text(a.position + Vector2(30, 56), "%s %d" % [MONTHS[d.month - 1], d.year], 34, UI.PINK, Kit.neon)
		for q_: Array in [[-1, "<"], [1, ">"]]: middle(turn_(q_[0]).get_center() + Vector2(0, 9), q_[1], 28, UI.TEAL, Kit.bold)
		var days := Record.box("days")
		for i in 7: middle(a.position + Vector2(68 + i * 82, 122), DAYS[i], 20, UI.DIM, Kit.bold)
		for i in long():
			var c := cell(i)
			var k := first() + i
			var had: Dictionary = days.get(OneDay.date_of(k), {})
			var can := k <= last and k >= OneDay.number(OneDay.FIRST)
			draw_rect(c, Color(1.0, 0.3, 0.42, 0.4) if k == n else Color(1, 1, 1, 0.06 if can else 0.015))
			if k == last: draw_rect(c, UI.TEAL, false, 2)
			text(c.position + Vector2(9, 25), str(i + 1), 21, UI.TEXT if can else Color(UI.DIM, 0.35), Kit.bold)
			for j in int(had.get("towels", 0)): OneDay.towel(self, c.position + Vector2(16 + j * 22, 48), 0.5)
		var x := a.position + Vector2(650, 30)
		if q.is_empty(): return
		var pic := Art.pic("view-" + q.key)
		if pic:
			var w := Vector2(pic.get_size())
			var h := w.x * 230.0 / 440.0
			draw_texture_rect_region(pic, Rect2(x, Vector2(440, 230)), Rect2(0, (w.y - h) / 2, w.x, h))
		draw_rect(Rect2(x, Vector2(440, 230)), UI.LINE, false, 2)
		text(x + Vector2(0, 268), day._name(q), 28, UI.AMBER, Kit.bold)
		text(x + Vector2(0, 304), OneDay.RULES[q.rule][0], 24, UI.TEAL, Kit.bold)
		para(Kit.ui, x + Vector2(0, 334), OneDay.RULES[q.rule][1], HORIZONTAL_ALIGNMENT_LEFT, 440, 22, -1, UI.TEXT)
		if int(q.get("goes", 0)) > 0:
			text(x + Vector2(0, 432), "Best: %d" % int(q.best), 26, UI.TEXT, Kit.bold)
			for j in 3: OneDay.towel(self, x + Vector2(200 + j * 52, 424), 1.1, j < int(q.towels))
		else: text(x + Vector2(0, 432), "Not done yet", 24, UI.DIM)
		draw_rect(play_(), Color(1.0, 0.3, 0.42, 0.85))
		middle(play_().get_center() + Vector2(0, 9), "%s   %s" % [Controls.key("use"), "Clock on" if int(q.get("goes", 0)) == 0 else "Have another try"], 25, Color.WHITE, Kit.bold)
		var sum := 0
		var full := 0
		for k: String in days:
			sum += int(days[k].get("towels", 0))
			full += 1
		if full > 0: text(a.position + Vector2(30, 584), "%d %s done, %d %s" % [full, "day" if full == 1 else "days", sum, "towel" if sum == 1 else "towels"], 21, UI.DIM)
		middle(Vector2(size.x / 2, a.end.y + 34), "%s %s  another month" % [Controls.key("prev"), Controls.key("next")], 20, UI.DIM)


## A folded towel, for doing it well.
static func towel(on_: CanvasItem, at: Vector2, k: float, got := true) -> void:
	var c := Color("ffe9e4") if got else Color(1, 1, 1, 0.1)
	for i in 3: on_.draw_rect(Rect2(at + Vector2(-18, 8 - i * 10) * k, Vector2(36, 9) * k), c.darkened(i * 0.0 + (0.12 if i == 1 else 0.0)))
	if got: on_.draw_rect(Rect2(at + Vector2(-18, -2) * k, Vector2(36, 3) * k), UI.PINK)


class Done extends Mini.Menu:
	func auto() -> void: pass

	func row_rect(i: int) -> Rect2: return Rect2(size.x / 2 - 170 + (i - (rows.size() - 1) / 2.0) * 350, size.y / 2 + 224, 340, 50)

	func _input(e: InputEvent) -> void: # they're side by side
		if e.is_action_pressed("g_right") or e.is_action_pressed("g_left"):
			at_ = posmod(at_ + (1 if e.is_action_pressed("g_right") else -1), rows.size())
			Sound.play("tick", -14.0)
			get_viewport().set_input_as_handled()
			return
		super(e)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("1a1022"))
		var pic := Art.pic("view-" + o.key)
		if pic:
			var k := maxf(size.x / pic.get_width(), size.y / pic.get_height())
			var s := Vector2(pic.get_size()) * k
			draw_texture_rect(pic, Rect2((size - s) / 2, s), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.08, 0.72))
		var c := size / 2
		middle(c + Vector2(0, -230), o.get("head", "It's eleven"), 64, UI.PINK, Kit.neon)
		middle(c + Vector2(0, -186), o.name, 25, UI.DIM)
		for i in 3:
			var up := clampf((t - 0.3 - i * 0.35) * 5.0, 0.0, 1.0)
			OneDay.towel(self, c + Vector2((i - 1) * 110, -120), 2.2 * (0.6 + 0.4 * up), i < int(o.towels) and up > 0.0)
		for i in o.lines.size():
			text(c + Vector2(-190, -40 + i * 36), o.lines[i][0], 24, UI.TEXT)
			var w: String = o.lines[i][1]
			text(c + Vector2(190 - Kit.ui.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x, -40 + i * 36), w, 24, UI.TEXT)
		var y := 2.0 + maxi(0, o.lines.size() - 1) * 36 + (52 if not o.lines.is_empty() else 40) # and it closes up if there's nothing to say
		var now := int(lerpf(0.0, float(o.score), clampf((t - 0.4) / 0.9, 0.0, 1.0)))
		middle(c + Vector2(0, y), str(now), 62, UI.AMBER, Kit.bold)
		middle(c + Vector2(0, y + 38), "Your best yet" if int(o.score) > int(o.was) else "Your best is %d" % int(o.was), 23, UI.TEAL if int(o.score) > int(o.was) else UI.DIM)
		for i in rows.size():
			var q := row_rect(i)
			draw_rect(q, Color(1.0, 0.3, 0.42, 0.85) if i == at_ else Color(0.03, 0.09, 0.11, 0.8))
			middle(q.get_center() + Vector2(0, 9), rows[i][0], 25, Color.WHITE if i == at_ else UI.TEXT, Kit.bold)
