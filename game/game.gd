class_name Game
extends Control
## Runs everything: walking, using things, talking, and going from place to place.

const VERSION := "0.15.11"
## What's on the cart: [id, name, what it's doing, its sound]
const TOOLS := [["vacuum", "Vacuum", "Vacuum", "vacuum"], ["iron", "Iron", "Iron", "fizz"], ["spray", "Spray bottle", "Spray", "splash"], ["duster", "Feather duster", "Dust", "flutter"]]

static var me: Game

var stage: Stage
var ui: UI
var story: Story
var place: Place
var you: Person
var cart: Node3D
var busy := 0: # above nothing, the player can't walk
	set(n): busy = maxi(0, n) # whatever's let go of twice can't be owed one
var near := "" # what'd be used
var riding: Node3D # who's carrying you
var ride_y := 0.0
var route := PackedVector3Array()
var route_use := ""
var robot: Node
var playing := false # past the title
var away := 0 # days since this game was last played
var towns := {} # places that are kept once they're made
var push := Vector3.ZERO # what the floor is doing about it
var boost := 1.0 # breakfast
var steer := 1.0 # less than nothing, and left is right
var aloft := false # bouncing, so the button's for that
var _ahead := Vector3.ZERO
var ride: Ride
var puffs: Puffs
var jump := 0.0 # how far off the ground, in the middle of a leap
var _trail: Array[Vector3] = []
var heeding := ""
var heed: Node3D # who's got something to say to you, and has to be seen saying it
const EARSHOT := 32.0 # any farther and it's somebody shouting
var _glow_on: Node3D
var _stuck := 0.0
var _hop := 0.0
var _y := 0.0
var _said_tool := 0.0
var game_on: Mini # the small game that's being played
var _going := Vector3.ZERO # a moment to get up to speed, and another to stop
var _running := false
var _let_up := 0.0 # how long the stick's been let go
var _pressed := 0.0 # the button, a step too soon: it still counts for this long
var _led := false # the mouse is held down on open ground, and you follow it
var _left_behind := 0.0
var _leading := false # and it's been held for longer than a click
var _nobody_ready := true # there's somebody who's still to be made
var _led_in := 0.0 # till it looks where the mouse is again


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and playing and robot == null and not OS.get_cmdline_user_args().has("--window"):
		pause()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if playing and busy == 0:
			story.rounds.bell.leaving()
			_keep()
		leave()


func _ready() -> void:
	ride = Ride.new(self)
	me = self
	get_tree().auto_accept_quit = false # so it can be saved first
	get_tree().root.add_child.call_deferred(Nudge.new(self))
	get_window().window_input.connect(Controls.note) # before any page takes it
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE # or it keeps every click to itself, and nobody can walk with the mouse
	Controls.set_up()
	Input.joy_connection_changed.connect(func(id: int, there: bool) -> void:
		Adrift.gone(id)
		if not there: _let_go_of_it()
		if there or not Controls.pad or not Input.get_connected_joypads().is_empty() or not playing or robot: return
		pause("Your controller's nodded off. A keyboard does just as well.") # flat batteries, or somebody's sat on the wire
		if not get_tree().paused: ui.toast("Your controller's nodded off", "A keyboard does just as well.", UI.AMBER)) # there's a page up that waits anyway
	G.kept.connect(func(ok: bool) -> void:
		if not playing or robot: return
		if ok: ui.saved = 1.6
		else: ui.toast("That didn't save", "The disk may be full. It'll try again.", UI.PINK))
	stage = Stage.new()
	add_child(stage)
	ui = UI.new()
	ui.stage = stage
	add_child(ui)
	story = Story.new()
	stage.dim = func(x: float) -> float: return story.rounds.trouble.dim(x) if story.rounds else 1.0
	story.g = self
	for a in OS.get_cmdline_user_args():
		if a == "--robot" or a.begins_with("--robot="):
			robot = load("res://tests/%s.gd" % ("chart" if "--chart" in OS.get_cmdline_user_args() else "meddle" if "--meddle" in OS.get_cmdline_user_args() else "robot")).new()
			add_child(robot)
			return
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--window"): title()
	else: _studio()


## Who made it, before anything else. The title comes into focus out of it.
func _studio() -> void:
	Art.pic("title")
	var intro: CanvasLayer = load("res://studio/intro.gd").new()
	intro.volume_db = Sound._db(Settings.sound)
	intro.opening.connect(title)
	add_child(intro)


## The places that aren't on screen aren't in the tree, so nothing else would tidy them away.
func _exit_tree() -> void:
	for p: Variant in towns.values():
		if is_instance_valid(p) and not p.is_inside_tree(): p.free()
	towns = {}
	Art.let_go()
	Person.let_go()
	Kitty.let_go()


# ---------------------------------------------------------------- the title, and pages

func title() -> void:
	playing = false
	story.rounds.hand(self) # some of what's on this page is in there, and nobody's played yet
	Record.back()
	Slots.open()
	var kept := 0
	for i in Slots.MANY:
		var d := Slots.read(i)
		kept += int(not d.is_empty())
		Record.look(d)
	Sound.music("title")
	var rows := []
	if kept > 0:
		rows.append(["Back to work", func() -> void: _from_title(true), 0, _how_far(G.saved())])
	if kept > 0 and Again.can(G.saved()) and Slots.empty() >= 0: rows.append(["Do it all again", func() -> void: story.rounds.again.begin(), 0, "The whole story again, with every dream changed."])
	rows.append(["New housekeeper", _new, 0, "The whole story, from the first morning."])
	if kept > 0: rows.append(["Saved games", func() -> void: _over(Slots.new({"game": self})), 0, "%d of %d" % [kept, Slots.MANY]])
	if not Record.box("met").is_empty(): rows.append(["Dream of the day", func() -> void: story.rounds.day.calendar(), 0, story.rounds.day.words()])
	rows.append(["Settings", settings])
	rows.append(["Who made it", func() -> void: _over(Mini.Credits.new({"back": close_top}))])
	rows.append(["Leave", func() -> void: leave()])
	ui.over.add_child(TitlePage.new({"rows": rows, "left": true, "shade": 0.0}))


## How far along a saved game is, in a few words.
static func _how_far(d: Dictionary) -> String:
	var mins := int(float(d.get("seconds", 0.0)) / 60.0)
	var here := int(d.get("day", 1)) + int(d.get("flags", {}).get("rested", 0))
	var long := "%d min" % mins if mins < 60 else "%d h %d min" % [mins / 60, mins % 60]
	return "%s, day %d, %s" % [d.get("called", "You"), here, long if mins > 0 else "just started"]


func _new() -> void:
	var to := Slots.empty()
	if to >= 0:
		G.path = Slots.file(to)
		_from_title(false)
		return
	_over(Mini.Menu.new({"head": "It's full up", "sub": "All eight places are taken. Delete one to make room.", "rows": [["Saved games", func() -> void: close_top(); _over(Slots.new({"game": self}))], ["Never mind", close_top]], "back": close_top}))


func _from_title(old_one: bool) -> void:
	for c in ui.over.get_children(): c.queue_free()
	begin(old_one)


## Starts playing: a new game, or the one that's saved.
func begin(old_one: bool) -> void:
	busy += 1
	ui.black.color = Color.BLACK
	new_card = false
	_told = {}
	_seen = {}
	_tip = ""
	_walked = 0.0
	_ran = 0.0
	var last := int(G.saved().get("when", 0)) if old_one else 0
	away = (int(Time.get_unix_time_from_system()) - last) / 86400 if last > 0 and robot == null else 0
	if not (old_one and G.restore()):
		G.wipe()
		var m := Maker.new()
		Sound.music("motel")
		ui.over.add_child(m)
		ui.fade(0.0, 0.4) # not waited for: somebody quick would be done before it was, and that was never heard
		if robot: m.robot = true
		var made: float = await m.over
		m.queue_free()
		if made < 0.0: # changed their mind about the job
			busy -= 1
			title()
			return
		ui.black.color = Color.BLACK
	if you and is_instance_valid(you): # and somebody else to be in it
		dress()
		dress_cart()
	story.strangers()
	for p: Variant in towns.values(): # another game, another town
		if is_instance_valid(p) and p != place: p.queue_free()
	towns = {}
	playing = true
	_talking = false
	Settings.take_theirs()
	busy -= 1
	await story.start()


## Saved, wherever you're standing.
func _keep() -> bool:
	if you and place and G.place == "town" and not story.now.has("live"): G.at = [you.position.x, 0, you.position.z]
	if you and place and not story.now.has("live") and not story.now.is_empty(): story.note_down()
	return G.save()


static var tame := false # a test that presses anything at all, and mustn't shut the game


static func leave(code := 0) -> void:
	if tame: return
	(Engine.get_main_loop() as SceneTree).quit(code)


func close_top() -> void:
	var n := ui.over.get_child_count()
	for i in range(n - 1, -1, -1):
		var c := ui.over.get_child(i)
		if not c.is_queued_for_deletion():
			c.queue_free()
			ui.over.remove_child(c)
			return


func pause(why := "") -> void:
	if not playing or get_tree().paused: return
	var midway := busy > 0 # somebody's talking, or there's a game on: you can stop, but it isn't a place to save from
	if midway and ui.over.get_child_count() > 0 and (ui.over.get_child(-1) as Mini).page_only: return
	get_tree().paused = true
	Adrift.let_go(self)
	ui.stand_back()
	var out := func() -> void: get_tree().paused = false; close_top()
	Settings.save()
	var rows: Array = [["Back to it", out]]
	if game_on and not game_on.ended and not game_on.page_only:
		var m := game_on
		if not m.teach().is_empty(): rows.append(["How to play", func() -> void:
			var how := Howto.new(m.teach())
			how.over.connect(func(_k: float) -> void: how.queue_free())
			_over(how)])
		rows.append(["Skip this bit" if not m.o.has("cabinet") else "That'll do", func() -> void:
			if is_instance_valid(m): m.robot = true
			out.call()
			if is_instance_valid(m) and m.o.has("cabinet"): m.end(0.0), 0, "It gets done, and you get on." if not m.o.has("cabinet") else "It remembers how far you got."]) # it knows how to finish by itself
	if not midway: rows.append(["What you've got", func() -> void: out.call(); bag()])
	if story.rounds.bell.on and not midway: rows.append(["That's enough bells", func() -> void: out.call(); story.rounds.bell.left = 0.0, 0, "The night's added up, and you go to bed."])
	if G.step_id.begins_with("o_") and not midway: rows.append(["Leave this job", func() -> void: out.call(); story.rounds.leave_off(), 0, "It'll keep, or it won't."])
	rows.append(["What was said", func() -> void: _over(Said.new({"back": close_top}))])
	rows.append(["Settings", settings])
	if not midway:
		rows.append(["To the title", func() -> void:
			out.call()
			_kept_or(func() -> void:
				_leave_place()
				title()), 0, "It's saved on the way."])
	rows.append(["Stop for today", func() -> void:
		if midway: leave()
		else:
			close_top()
			get_tree().paused = false
			_kept_or(leave), 0, "Saves, and shuts the game." if not midway else "Next time starts from just before this bit."])
	_over(Mini.Menu.new({"head": "On your break", "sub": why, "rows": rows, "back": out}))


## Saves, and then does that. If it couldn't be saved, they hear about it first.
func _kept_or(then: Callable) -> void:
	story.rounds.bell.leaving()
	if _keep():
		then.call()
		return
	Sound.play("bad")
	get_tree().paused = true
	ui.stand_back()
	var out := func() -> void: get_tree().paused = false; close_top()
	_over(Mini.Menu.new({"head": "It wouldn't save", "sub": "The disk may be full. Your last save is still there.", "back": out,
		"rows": [["Try again", func() -> void: out.call(); _kept_or(then)], ["Carry on playing", out], ["Go anyway", func() -> void: out.call(); then.call(), 0, "You'd start from the last time it saved."]]}))


## Whatever was being held when the controller went isn't anymore, or you'd walk on into a wall.
func _let_go_of_it() -> void:
	for a: StringName in InputMap.get_actions(): if Input.is_action_pressed(a): Input.action_release(a)
	Nudge.let_go()
	_running = false
	_going = Vector3.ZERO


## A page that goes on while everything else has stopped.
func _over(m: Mini) -> void:
	m.process_mode = Node.PROCESS_MODE_ALWAYS
	ui.over.add_child(m)


func _leave_place() -> void:
	playing = false
	push = Vector3.ZERO # nothing one game was doing to them goes into the next
	jump = 0.0
	steer = 1.0
	boost = 1.0
	story.stop()
	heeding = ""
	_wordy = {}
	ui.hush()
	ui.quiet()
	ui.no_news()
	ui.view.modulate.a = 0.0
	ui.goal("")
	ui.target = null
	ui.extra = []


func settings() -> void:
	var pct := func(k: float) -> String: return "%d%%" % roundi(k * 100)
	var turn := func(k: String, step: float) -> Callable: return func(way: int) -> void:
		Settings.set(k, clampf(snappedf(Settings.get(k) + step * way, 0.1), 0.0, 1.0))
		Settings.save()
	var flip := func(k: String) -> Callable: return func(_way: int) -> void:
		Settings.set(k, not Settings.get(k))
		Settings.save()
	var on := func(k: bool) -> String: return "on" if k else "off"
	var page := func(head: String, l: Array) -> Callable: return func() -> void: _over(Mini.Menu.new({"head": head, "rows": l + [["Done", close_top]], "back": close_top, "shade": 0.8}))
	var work := [
		[func() -> String: return "Run: " + ("one press" if Settings.run_on else "hold the button"), flip.call("run_on"), 1, "One press, and you run until you stop."],
		[func() -> String: return "The cart: " + ("hop on after a run" if Settings.hop else "stay off it"), flip.call("hop"), 1, "It's quicker, and there's a breeze."],
		[func() -> String: return "Repeat beds: " + ("one good shake" if Settings.quick_bed else "the whole way"), flip.call("quick_bed"), 1, "For beds you've made before."],
		[func() -> String: return "Rumble: " + on.call(Settings.rumble), func(way: int) -> void: flip.call("rumble").call(way); Sound.play("bonk", -10.0), 1],
	]
	var picture := [
		[func() -> String: return "Dots: " + ["", "sharp", "chunky", "chunkier"][Settings.pixels], func(way: int) -> void: Settings.pixels = wrapi(Settings.pixels + way, 1, 4); Settings.save(), 1, "What everything's drawn in."],
		[func() -> String: return "Outlines: " + on.call(Settings.outlines), flip.call("outlines"), 1],
		[func() -> String: return "Smoothness: " + ("%d a second" % Settings.speed if Settings.speed else "all it can"), func(way: int) -> void:
			var l := [0, 60, 40, 30]
			Settings.speed = l[posmod(l.find(Settings.speed) + way, 4)]
			Settings.save(), 1, "Fewer is kinder to a battery."],
		[func() -> String: return "Full screen: " + on.call(Settings.full), flip.call("full"), 1],
		[func() -> String: return "Wobbles: " + on.call(Settings.wobble), flip.call("wobble"), 1, "The picture jumps when something enormous lands."],
	]
	var rows := [
		["Controls", func() -> void: _over(ButtonsPage.new({"back": close_top})), 0, "Change any button."],
		[func() -> String: return "Music: " + pct.call(Settings.music), turn.call("music", 0.1), 1],
		[func() -> String: return "Sounds: " + pct.call(Settings.sound), turn.call("sound", 0.1), 1],
		[func() -> String: return "Bigger words: " + ("off" if not Settings.big else "on" if not Settings.huge else "as big as they go"), func(way: int) -> void:
			var to := posmod((0 if not Settings.big else 1 if not Settings.huge else 2) + way, 3)
			Settings.big = to > 0
			Settings.huge = to == 2
			Settings.save(), 1, "What people say, and what's wanted."],
		[func() -> String: return "People talk: " + ["unhurried", "as they do", "quickly", "all at once"][Settings.reading], func(way: int) -> void: Settings.reading = posmod(Settings.reading + way, 4); Settings.save(), 1],
		[func() -> String: return "Challenge: " + Settings.LEVELS[Settings.level][0], func(way: int) -> void: Settings.level = wrapi(Settings.level + way, 0, Settings.LEVELS.size()); Settings.save(), 1, func() -> String: return Settings.LEVELS[Settings.level][1]],
		[func() -> String: return "Arrow: " + on.call(Settings.arrow), flip.call("arrow"), 1, "In town you can go by the map. In a dream there's no map, so it stays."],
		["Picture", page.call("Picture", picture)],
		["Walking and working", page.call("Walking and working", work)],
		["Put them back how they were", func() -> void:
			var put := func() -> void: close_top(); Settings.back_to_usual()
			_over(Mini.Menu.new({"head": "All of them?", "sub": "Your buttons stay where you put them.", "rows": [["Put them back", put], ["Leave them", close_top]], "back": close_top, "at": 1, "shade": 0.8}))],
	]
	page.call("Settings", rows).call()


var new_card := false # one that you've been told about and haven't looked at, so that's what it opens on

func bag(tab := 0) -> void:
	if not playing or ui.over.get_child_count() > 0: return
	busy += 1
	knows("map" if tab == 3 else "bag")
	new_card = false
	var b := Bag.new({"tab": tab})
	ui.over.add_child(b)
	await b.over
	b.queue_free()
	busy -= 1


# ---------------------------------------------------------------- going places

## Takes you somewhere, with a painting on the way when there is one.
func go(which: String, spot: Variant, turn := 45.0, view := "", words := ["", ""]) -> void:
	busy += 1
	route = PackedVector3Array()
	route_use = ""
	push = Vector3.ZERO
	steer = 1.0
	Sound.play("steps", -8.0)
	await ui.fade(1.0, 0.35)
	ui.quiet()
	var dreaming := which.begins_with("dream_")
	var p: Place = towns.get(which)
	if p == null:
		p = story.make(which)
		if dreaming or which == "hall": pass
		else: towns[which] = p
	var was := place
	place = p
	stage.show_place(p)
	if was and was != p and not towns.values().has(was): was.queue_free()
	if you == null or not is_instance_valid(you): _make_you()
	if you.get_parent() != p:
		if you.get_parent(): you.get_parent().remove_child(you)
		p.add_child(you)
		if cart.get_parent(): cart.get_parent().remove_child(cart)
		p.add_child(cart)
	riding = null
	ride.off()
	ride.fetched = false
	jump = 0.0
	aloft = false
	var at: Vector3 = spot if spot is Vector3 else p.spots.get(spot, Vector3(p.w / 2.0, 0, p.d / 2.0))
	put_you(at, turn)
	G.place = which
	if which == "town":
		story.town.p = p
		story.people()
	p.enter(you.position)
	story.town.fed(dreaming)
	if dreaming: story.rounds.after_go()
	stage.relight()
	if p.sky: stage.try_out(you.position)
	stage.watch = null
	p.from_ = Vector3.INF
	stage.lean = Vector3.ZERO
	stage.zoom = home_zoom() * 1.12
	stage.want_zoom = home_zoom()
	Sound.music(p.tune)
	var pic := Art.pic("view-" + view) if view != "" else null
	if pic or words[1] != "":
		await ui.title(words[0], words[1], 0.05 if robot else 2.4, pic)
	busy -= 1
	await ui.fade(0.0, 0.45)


## Straight to somewhere else in town, for those who've seen the car park.
func whisk(to: Vector3) -> void:
	busy += 1
	route = PackedVector3Array()
	route_use = ""
	Sound.play("steps", -8.0)
	await ui.fade(1.0, 0.25)
	put_you(to, 225.0)
	place.look_round(you.position)
	await ui.fade(0.0, 0.3)
	busy -= 1


func home_zoom() -> float:
	return (place.zoom if place and place.zoom > 0.0 else 13.0) * Settings.near


func _make_you() -> void:
	you = Person.make("You", Cast.look("You"))
	you.show_through()
	you.stepped.connect(_footstep)
	cart = Node3D.new()
	dress_cart()


## What you're walking on, by the pattern it's drawn with. Anything else is hard.
const UNDERFOOT := {1: "stepwood", 4: "stepsoft", 15: "stepsoft", 11: "stepsoft", 6: "stepgrass", 12: "stepdirt", 10: "stepmetal"}
const SCUFF := {"stepgrass": -6.0, "stepdirt": -5.0, "stepmetal": -4.0} # these carry


func _footstep() -> void:
	if place == null or riding or ride.on: return
	var n: String = "stepsoft" if place.snow and place.inside < 0 else UNDERFOOT.get(place.underfoot(you.position), "step")
	Sound.play(n, SCUFF.get(n, 0.0) + (-20.0 if you.speed < 4.4 else -14.0), randf_range(0.88, 1.12))
	if you.speed > 4.8 and place.floor_at(you.position) > -8.0:
		_dusty().puff(you.position - you.facing() * 0.2 + Vector3(0, 0.08, 0), -you.facing() * 0.5 + Vector3(randf() - 0.5, 0.5, randf() - 0.5) * 0.7, 0.11, _floor_color())


## A ring of dust, where you've come down.
func dust(big: float) -> void:
	if robot or place == null or place.floor_at(you.position) < -8.0: return
	_dusty().ring(Vector3(you.position.x, place.floor_at(you.position), you.position.z), big, _floor_color())


func _dusty() -> Puffs:
	if puffs == null or not is_instance_valid(puffs):
		puffs = Puffs.new()
		stage.world.add_child(puffs)
	return puffs


func _floor_color() -> Color: return place.paint(clampi(int(you.position.x), 0, place.w - 1), clampi(int(you.position.z), 0, place.d - 1))


## The cart, with whatever Kit's done to it.
func dress_cart() -> void:
	for c in cart.get_children(): c.queue_free()
	cart.add_child(Kit.prop("d_cart", cart_looks()))


func cart_looks() -> Dictionary:
	var o := {}
	for k: String in G.flags.get("cart", {}): o[k] = 1
	if G.did("moon_hung") or story and story.index.has("light") and story.past("light"): o["lent"] = 1 # the small moon's got a job
	return o


func put_you(at: Vector3, turn := 45.0) -> void:
	at = place.nearest_free(at)
	at.y = place.floor_at(at)
	you.position = at
	you.speed = 0.0
	you.pose = "stand"
	you.turn(deg_to_rad(turn), true)
	_y = at.y
	_going = Vector3.ZERO
	_trail = []
	_came = 0.0 # and whoever that was with, it's over
	_side_step = Vector3.INF
	_cart_side = Vector3.INF
	cart.position = place.slide(at, you.facing() * -1.1)
	cart.position.y = at.y
	stage.focus = at + Vector3(0, 0.8, 0)


## Dressed again, after the mirror.
func dress() -> void:
	if you: you.wear(Cast.look("You"))


# ---------------------------------------------------------------- telling

func wait(s: float) -> void:
	if robot: await get_tree().process_frame
	else: await get_tree().create_timer(s, false).timeout


func say(who: String, text: String, alias := "") -> void:
	ui.say(who, text, alias)
	_speaking = body(who) if who != "You" else null
	if _wordy.get(who, 0) > 1:
		heed = body(who)
		heeding = who
		if not _fetch(who) and heed and not shouting(who) and heed != stage.watch:
			var on: Node3D = stage.watch if stage.watch and is_instance_valid(stage.watch) else you
			if heed.global_position.distance_to(on.global_position) > maxf(17.0, stage.want_zoom * 0.9): # they can't come to you, so the picture goes to them
				if not _peek: _was_on = [stage.watch, stage.want_zoom]
				cam(heed)
				_peek = true
	var p: Person = place.folk.get(who) if place else null
	if who == "You": p = you
	if p and alias != "*": p.talking = 0.6 + text.length() * 0.03
	if robot:
		await robot.heard(who, text)
		return
	await ui.advanced


## Several lines: [who, what] each. A plain string is somebody noticing something: nobody says it, so there's no name on it.
func talk(lines: Array) -> void:
	busy += 1
	await _floor()
	_wordy = {}
	for l: Variant in lines: if l is Array and l[0] != "You": _wordy[l[0]] = _wordy.get(l[0], 0) + 1
	_between.assign(_wordy.keys() if lines.size() > 1 or _came > 0.0 else []) # one more word from somebody it's already on doesn't lose them
	for l: Variant in lines:
		if l is Callable:
			_talking = false # it might have something to say itself
			var were := _between.duplicate()
			await l.call()
			await _floor()
			_between.assign(were)
		elif l is String: await say("You", l, "*")
		else: await say(l[0], l[1], l[2] if l.size() > 2 else "")
	_wordy = {}
	ui.hush()
	if _peek and stage.watch == heed: # and back to whatever it was on
		stage.watch = _was_on[0] if is_instance_valid(_was_on[0]) else null
		stage.want_zoom = _was_on[1]
	_peek = false
	_talking = false
	busy -= 1


## One at a time. If two things were said at once, the first to finish would shut the box on the other, and it'd wait there for good.
func _floor() -> void:
	while _talking: await get_tree().process_frame
	_talking = true


var _talking := false

var _was_on := [null, 0.0]
var _peek := false # the picture's gone to somebody for as long as they're talking
var _wordy := {} # how many lines each of them has got, this time


## Whoever that is, if they're here and can be looked at.
func body(who: String) -> Node3D:
	if place == null: return null
	var n: Node3D = place.folk.get(who)
	if n == null and place.things.has("@" + who): n = place.things["@" + who].node
	return n if is_instance_valid(n) and n.is_visible_in_tree() else null


## Whether they're meant to be out of sight.
func shouting(who: String) -> bool:
	var d: Dream = story.dreams.get(G.place.trim_prefix("dream_"))
	return d != null and who in d.far_off


## Somebody with a few things to say who's nowhere near comes hurrying up, from just off the picture.
func _fetch(who: String) -> bool:
	var p: Person = place.folk.get(who)
	if p == null or p != heed or p.pose != "stand" or riding or not G.place.begins_with("dream_") or shouting(who): return false
	if p.position.distance_to(you.position) < 17.0 or absf(place.floor_at(p.position) - place.floor_at(you.position)) > 2.0: return false
	var corners := place.path(you.position, p.position)
	if corners.size() < 2: return false
	var way: Array[Vector3] = [corners[0]] # a step at a time, all the way
	for i in range(1, corners.size()):
		var n := maxi(1, ceili(corners[i].distance_to(corners[i - 1])))
		for k in n: way.append(corners[i - 1].lerp(corners[i], (k + 1.0) / n))
	var stop := Vector3.INF
	var from := Vector3.INF
	var gone := 0.0
	for i in range(1, way.size()):
		gone += way[i].distance_to(way[i - 1])
		if stop == Vector3.INF and gone > 2.6: stop = way[i]
		if gone > stage.want_zoom * 0.95 and place.floor_at(way[i]) > -8.0: # out of the picture, whichever way it is
			from = way[i]
			break
	if from == Vector3.INF or stop == Vector3.INF: return false
	p.position = Vector3(from.x, place.floor_at(from), from.z)
	_come(p, who, stop)
	return true


func _come(p: Person, who: String, to: Vector3) -> void:
	await walk(p, to, 8.5)
	if not is_instance_valid(p): return
	p.face_to(you.position)
	if place.things.has("@" + who): place.things["@" + who].at = p.position


## Somewhere about the face of them.
func _face_of(n: Node3D) -> Vector3:
	if n is Person: return n.global_position + Vector3(0, 1.3, 0)
	var top := 1.6
	for id: String in place.things: if place.things[id].node == n: top = _top_of(place.things[id])
	return n.global_position + Vector3(0, top * 0.7, 0)


const CLOSE := 7.6 # how much there is to see, up and down, when two people are talking. It's 14 the rest of the time
const CLOSE_DREAM := 8.6
var _between: Array[String] = [] # who's in it, besides you
var _middle := Vector3.ZERO
var _shown: Array[Node3D] = [] # who the picture's been set up round
var _came := 0.0 # it stays for a moment, or it'd bob in and out between one thing and the next
var _how_close := 1.0


## In town, the camera comes in when somebody's got more than a word to say to you, and takes in all of them that are near.
## A scene that's picked its own view keeps it. In a dream it doesn't come in as far, and leaves room for whoever's the size of a house.
func _come_in(dt: float, eye: Node3D) -> float:
	_came = maxf(0.0, _came - dt)
	var own := eye != null and (eye is not Person or absf(stage.want_zoom - home_zoom()) > 0.1)
	if own or game_on != null or riding != null: _came = 0.0
	elif ui.talk.visible and not _between.is_empty():
		var c: Vector3 = you.global_position if eye == null else eye.global_position
		var box := AABB(c, Vector3.ZERO)
		var all: Array[Vector3] = [c]
		var who_: Array[Node3D] = [you]
		for who in _between:
			var b := body(who)
			if b == null or b.global_position.distance_to(c) > 7.5: continue
			box = box.expand(b.global_position)
			all.append(b.global_position)
			who_.append(b)
			if place.bright and _size(b) > 2.2:
				all.append(b.global_position + Vector3(0, _size(b) - 1.6, 0))
				box = box.expand(all[-1])
		if all.size() > 1:
			if _came <= 0.0: _side_step = _beside(body(_between[0]) as Person) if eye == null else Vector3.INF
			_middle = box.get_center()
			_shown = who_
			_came = 0.5
			var far := 0.0 # across the picture, which is wider than it's high
			var deep := 0.0
			for q in all:
				far = maxf(far, absf((q - _middle).dot(stage.cam.global_basis.x)))
				deep = maxf(deep, absf((q - _middle).dot(stage.cam.global_basis.y)))
			_how_close = clampf(maxf(CLOSE_DREAM if place.bright else CLOSE, maxf(far * 1.5 + 3.0, deep * 2.6 + 5.4)) * Settings.near / stage.want_zoom, 0.4, 0.98)
	if _came <= 0.0: _side_step = Vector3.INF
	elif _side_step != Vector3.INF: _step_over(dt)
	return _how_close if _came > 0.0 else 1.0


## How big somebody is, whichever way's the longest. Measured once.
func _size(b: Node3D) -> float:
	if b is Person: return 1.7 * b.scale.y
	if not b.has_meta("how_big"):
		var most := 0.0
		for v: VisualInstance3D in b.find_children("*", "GeometryInstance3D", true, false): most = maxf(most, (v.global_transform * v.get_aabb()).size[(v.global_transform * v.get_aabb()).size.max_axis_index()])
		b.set_meta("how_big", most)
	return b.get_meta("how_big")


var _side_step := Vector3.INF

## You're stood between them and the camera, so all there'd be to see is the back of your head. Somewhere next to them, if there's room.
func _beside(p: Person) -> Vector3:
	if p == null or robot or story.now.has("live") or you.pose != "stand" or jump > 0.0 or not place.folk.values().has(p): return Vector3.INF
	var across := stage.cam.global_basis.x
	var toward := (Vector3(1, 0, 1)).normalized()
	var d := (you.position - p.position) * Vector3(1, 0, 1)
	if absf(d.dot(across)) > 0.6 or d.dot(toward) < 0.0 or d.length() > 2.4: return Vector3.INF
	var first := 1.0 if d.dot(across) >= 0.0 else -1.0
	for s: float in [first, -first]:
		for near_: float in [0.35, 0.8, 0.0]:
			var to := p.position + across * s * 1.0 + toward * near_
			if place.hits(to, 0.26) or not place.clear(you.position, to) or absf(place.floor_at(to) - _y) > 0.1: continue
			var ok := true
			for i in 6: ok = ok and not place.hits(you.position.lerp(to, i / 6.0), 0.2) or i == 0
			for q: Person in place.folk.values(): ok = ok and (q == p or q.position.distance_to(to) > 0.7)
			if ok: return to
	return Vector3.INF


## The cart keeps out of the way too: of anybody who's talking, whether or not it's to you, and of whatever you've come for, once you've stopped.
func _mind_the_cart(dt: float) -> void:
	var talking := ui.talk.visible
	var them: Array[Vector3] = []
	if talking and not place.bright and robot == null and place.sky:
		them.append(you.global_position)
		for who in _between:
			if body(who) and body(who).global_position.distance_to(you.position) < 9.0: them.append(body(who).global_position)
		if is_instance_valid(_speaking) and _speaking.global_position.distance_to(you.position) < 14.0: them.append(_speaking.global_position)
	place.see_through(them, story.targets(story.now).map(func(id: String) -> Variant: return place.things[id].node if place.things.has(id) else null) + ([place.things["bigwash"].node] if G.step_id == "pegs" and place.things.has("bigwash") else []), dt)
	if not cart.visible or robot or ride.on or place.bright or not talking and (you.speed > 0.3 or busy > 0):
		_cart_side = Vector3.INF
		return
	var seen: Array[Vector3] = []
	if talking:
		for who in _between:
			if body(who): seen.append(body(who).global_position)
		if is_instance_valid(_speaking): seen.append(_speaking.global_position)
	if talking and _used != Vector3.INF: seen.append(_used)
	for id: String in story.targets(story.now): if place.things.has(id): seen.append(place.things[id].at)
	seen = seen.filter(func(q: Vector3) -> bool: return q.distance_to(you.position) < 7.5)
	if seen.is_empty(): return
	seen.append(you.position if _side_step == Vector3.INF else _side_step)
	if _covers(cart.position if _cart_side == Vector3.INF else _cart_side, seen): _cart_side = _cart_away(seen)


## Whether the cart, stood there, would be in front of any of those.
func _covers(c: Vector3, seen: Array[Vector3]) -> bool:
	var toward := Vector3(1, 0, 1).normalized()
	return seen.any(func(q: Vector3) -> bool: return absf((c - q).dot(stage.cam.global_basis.x)) < 0.95 and (c - q).dot(toward) > -1.5 and (c - q).dot(toward) < 2.6)


## Round to the far side of you, or wherever else there's room. You're the last of them.
func _cart_away(seen: Array[Vector3]) -> Vector3:
	var across := stage.cam.global_basis.x
	var toward := Vector3(1, 0, 1).normalized()
	var at: Vector3 = seen[-1]
	var first := 1.0 if (at - seen[0]).dot(across) >= 0.0 else -1.0
	for far: float in [1.35, 2.0, 2.8]:
		for back: float in [0.0, -0.8, 0.6, -1.6]:
			for s: float in [first, -first]:
				var to := at + across * s * far + toward * back
				if _covers(to, seen) or place.hits(to, 0.4) or absf(place.floor_at(to) - _y) > 0.1 or not place.clear(at, to): continue
				if place.folk.values().any(func(q: Person) -> bool: return q.position.distance_to(to) < 0.9): continue
				to.y = place.floor_at(to)
				return to
	return Vector3.INF


var _cart_side := Vector3.INF
var _speaking: Node3D
var _used := Vector3.INF # where the thing is that you've just used, till it's done

func _step_over(dt: float) -> void:
	var d := (_side_step - you.position) * Vector3(1, 0, 1)
	var p := body(_between[0]) as Person if not _between.is_empty() else null
	if you.pose != "stand" or riding != null or d.length() < 0.05:
		_side_step = Vector3.INF
		you.speed = 0.0
		if p:
			you.face_to(p.position)
			if p.pose == "stand": p.face_to(you.position)
		return
	you.speed = 2.0
	you.position += d.limit_length(2.0 * dt)
	you.turn(atan2(d.x, d.z))


## The camera moves over a bit when somebody's talking from the edge of the picture, or from behind the words.
func _lean(dt: float) -> void:
	var to := Vector3.ZERO
	if not ui.talk.visible or not is_instance_valid(heed) or not heed.is_visible_in_tree() or game_on: heed = null
	if heed:
		var at := _face_of(heed)
		if at.distance_to(stage.focus) < EARSHOT and (_came <= 0.0 or not heed in _shown):
			var in_it: Array[Vector3] = [at]
			if not is_instance_valid(stage.watch) or you.global_position.distance_to(stage.focus) < 12.0: in_it.push_front(you.global_position + Vector3(0, 0.9, 0)) # not if you're watching from a long way off
			to = stage.over_to(stage.focus, in_it)
	if _came > 0.0: to -= stage.cam.global_basis.y * stage.want_zoom * stage.want_close * 0.09 # up a bit, clear of the words
	stage.lean = stage.lean.lerp(to, 1.0 - exp(-dt * 5.0))


## With `out`, B gets them out of it, and that's what it answers.
func ask(who: String, text: String, options: Array, out := -1, first := 0) -> int:
	busy += 1
	await _floor()
	var told := who in ["You", ""] # you say it by picking one: up till then it's only what's going on, and nobody's name goes on that
	if not told and (_came > 0.0 or text.length() > 60): _between.assign([who])
	ui.say(who, text, "*" if told else "")
	if not robot:
		while not ui.line_done(): await get_tree().process_frame
	ui.ask(options, out, first)
	var i: int = 0
	if robot:
		await get_tree().process_frame
		i = robot.choose(options)
		ui._pick(i)
	else: i = await ui.picked
	ui.hush()
	_talking = false
	busy -= 1
	return i


func bark(text: String, who: Node3D = null, lift := 2.05) -> void:
	ui.bark(who if who else you, text, UI.TEXT, lift)
	var name_: String = "You" if who == null or who == you else who.who if who is Person else ""
	Said.note(Cast.called(name_) if name_ in ["", "You"] else str(place.things.get("@" + name_, {}).get("name", name_)), text, Cast.ink(name_) if name_ != "" else UI.DIM)


func play(m: Mini) -> float:
	busy += 1
	while get_tree().paused: await get_tree().process_frame # or it'd open on top of your break, and neither could be shut
	m.robot = robot != null
	if robot == null and not m.page_only and Howto.needed(m):
		var how := Howto.new(m.teach())
		how.hold_on(0.5)
		ui.over.add_child(how)
		await how.over
		how.queue_free()
		G.flags[Howto.key(m.teach())] = true
	game_on = m
	if not m.page_only and robot == null:
		m.hold_on(0.7)
		if not m.own_way():
			m.fuss = Fuss.new()
			m.add_child(m.fuss)
	ui.over.add_child(m)
	var s: float = await m.over
	game_on = null
	var retry := s < m.poor() and m.fuss != null and not m.robot and not (m.o.has("cabinet") or m.o.has("once"))
	if retry and await Fuss.again(self):
		m.visible = false
		m.o["once"] = true
		s = maxf(s, await play((m.get_script() as GDScript).new(m.o)))
	m.queue_free()
	busy -= 1
	return s


## Whether there's a small game on that the back button stops.
func way_out() -> bool: return playing and is_instance_valid(game_on) and not game_on.ended and not game_on.own_way() and not get_tree().paused


func give(id: String) -> void:
	if G.has(id): return
	G.keeps.append(id)
	Sound.play("item")
	var soap: bool = id in Keeps.SOAPS
	ui.toast(Keeps.called(id), Keeps.ALL[id][2] if not soap else "%d of %d soaps. %s" % [G.keeps.filter(func(k: String) -> bool: return k in Keeps.SOAPS).size(), Keeps.SOAPS.size(), Keeps.ALL[id][2]], UI.AMBER)
	if soap and Keeps.SOAPS.all(func(k: String) -> bool: return G.has(k)): postcard(true)


func take(id: String) -> void:
	G.keeps.erase(id)


## The next postcard, for doing something worth writing home about.
## They used to be gone by day four. Now they come a few days apart, and the last two are for what's been promised one (`sure`), or for after.
## How many are spoken for: one for all the soap, one for all the socks, and one for each star that June's still to give out, from the third.
func promised() -> int:
	var n := clampi(5 - int(story.fixup.stars()), 0, 3)
	if not Keeps.SOAPS.all(func(k: String) -> bool: return G.has(k)): n += 1
	if not Keeps.SOCKS.all(func(k: String) -> bool: return G.did("back_" + k)): n += 1
	return n


func postcard(sure := false) -> void:
	var had := Keeps.CARDS.filter(func(k: String) -> bool: return G.has(k)).size()
	if not sure and had >= mini(2 + G.day / 2 if G.day < Days.DONE else Keeps.CARDS.size(), Keeps.CARDS.size() - promised()): return
	for id: String in Keeps.CARDS:
		if not G.has(id):
			G.keeps.append(id)
			new_card = true
			Sound.play("paper")
			ui.toast("A postcard: " + Keeps.called(id), "%s to look at it." % Controls.key("bag"), UI.PINK)
			return


func tip(dollars: float, what_for := "") -> void:
	if story.rounds.day.on():
		story.rounds.day.tipped(dollars)
		return
	story.rounds.season.earned(dollars)
	G.tips += dollars
	Sound.play("ding", -4.0)
	ui.toast("Tip: $%.2f" % dollars, what_for, UI.TEAL)


## Looks at something else for a moment.
func cam(what: Variant, zoom := 0.0) -> void:
	if what is Vector3:
		var n := Node3D.new()
		place.add_child(n)
		n.position = what
		what = n
	stage.watch = what
	if zoom > 0.0: stage.want_zoom = zoom


## Up, over and down again, to somewhere that couldn't be walked to.
func leap(to: Vector3, high := 5.0, secs := 1.1) -> void:
	busy += 1
	var from := you.position * Vector3(1, 0, 1)
	var y0 := _y
	to *= Vector3(1, 0, 1)
	var y1 := place.floor_at(to)
	you.face_to(to)
	Sound.play("boing", -3.0, randf_range(0.9, 1.1))
	var fly := func(k: float) -> void:
		you.position = Vector3(lerpf(from.x, to.x, k), you.position.y, lerpf(from.z, to.z, k))
		_y = lerpf(y0, y1, k)
		jump = maxf(0.001, sin(k * PI) * high)
	var t := create_tween()
	t.tween_method(fly, 0.0, 1.0, secs if robot == null else 0.05)
	await t.finished
	jump = 0.0
	dust(1.2)
	_going = Vector3.ZERO
	_hop = 0.0
	_trail = []
	cart.position = Vector3(you.position.x, _y, you.position.z) - you.facing() * 1.1
	Sound.play("land", -8.0)
	route = PackedVector3Array()
	busy -= 1


## A look at something a good way off, with the light on over there.
func show_off(what: Variant, zoom := 0.0) -> void:
	cam(what, zoom)
	place.from_ = (stage.watch as Node3D).position * Vector3(1, 0, 1)
	place.look_round(place.from_)


func cam_back() -> void:
	stage.watch = null
	stage.haze = 1.0
	if place.from_ != Vector3.INF:
		place.from_ = Vector3.INF
		place.look_round(you.position)
	stage.want_zoom = home_zoom()


func walk(p: Person, to: Vector3, speed := 2.4, face := -999.0) -> void:
	var way := place.path(p.position, to)
	for q in way:
		while is_instance_valid(p):
			var d := (q - p.position) * Vector3(1, 0, 1)
			var dt := get_process_delta_time()
			if d.length() < 0.08: break
			if get_tree().paused:
				await get_tree().process_frame
				continue
			p.speed = speed
			p.position += d.limit_length((speed if not robot else 30.0) * dt)
			p.position.y = maxf(place.floor_at(p.position), -9.0)
			p.turn(atan2(d.x, d.z))
			await get_tree().process_frame
	if not is_instance_valid(p): return
	p.speed = 0.0
	if face > -900: p.turn(deg_to_rad(face))


# ---------------------------------------------------------------- the cart

func tools() -> Array:
	return range(TOOLS.size()).filter(func(i: int) -> bool: return G.did("tool_" + TOOLS[i][0]))


func give_tool(id: String, about: String) -> void:
	G.done("tool_" + id)
	for i in TOOLS.size():
		if TOOLS[i][0] == id: G.tool = i
	Sound.play("item")
	ui.toast(TOOLS[G.tool][1], about, UI.AMBER)


func tool_id() -> String:
	return TOOLS[G.tool][0] if G.tool in tools() else ""


func turn_tool(way: int) -> void:
	var l := tools()
	if l.size() < 2: return
	G.tool = l[wrapi(l.find(G.tool) + way, 0, l.size())]
	knows("swap")
	Sound.play("tick", -8.0)
	_said_tool = 1.6


## Nothing here needs it, so you tell yourself something instead. See facts.gd.
func muse() -> void:
	if busy > 0 or story.now.is_empty(): return
	if near != "" and place.bright and tool_id() != "" and Facts.told() % 2: # or you have a go anyway
		use_tool(near)
		return
	var n := Facts.told()
	bark(Facts.here(self))
	knows("facts")
	if n + 1 in [25, 75, 150, 300]: ui.toast("%d things you happen to know" % (n + 1), "Nobody asked. You were very interesting.", UI.AMBER)


func use_tool(id: String) -> void:
	if tool_id() == "" or not place.things.has(id) or busy > 0: return
	busy += 1
	knows("tool")
	_face(id)
	Sound.play(TOOLS[G.tool][3], -6.0)
	you.pose = "hold"
	await wait(0.5)
	you.pose = "stand"
	await story.tool(id, tool_id())
	busy -= 1


# ---------------------------------------------------------------- every frame

func _process(dt: float) -> void:
	if _nobody_ready and robot == null: _nobody_ready = Person.get_ready(3.0 if not playing or ui.black.color.a > 0.99 else 1.0) # so nobody has to be made in front of you
	if place == null or you == null: return
	dt = minf(dt, 0.1)
	if playing: G.seconds += dt
	if busy == 0 and ui.over.get_child_count() == 0: _move(dt)
	else:
		if _led and _leading: route = PackedVector3Array()
		_led = false # the mouse has to be pressed again, after
		ride.off()
		_going = Vector3.ZERO
		if you.speed > 0.0 and riding == null: you.speed = 0.0
	_nobody_left(dt)
	ui.out_of_the_way(playing and busy == 0 and you.speed > 0.5 and ui.over.get_child_count() == 0, dt)
	story.tick(dt)
	_carry(dt)
	place.tick(dt, you.position)
	ride.settle(dt)
	_push_cart(dt)
	_reach(dt)
	_left_behind = _left_behind + dt if busy == 0 and you.speed > 0.5 and stage.watch and is_instance_valid(stage.watch) and stage.watch != you else 0.0
	if _left_behind > 0.4: cam_back() # whoever had the picture last forgot to give it back
	stage.light(story.rounds.trouble.hour())
	var eye := stage.watch if stage.watch and is_instance_valid(stage.watch) else null
	var to := (eye.global_position if eye else you.global_position) + Vector3(0, 0.8, 0)
	_ahead = _ahead.lerp(_going * 0.32 if eye == null and riding == null and robot == null else Vector3.ZERO, 1.0 - exp(-dt * 1.7)) # a bit more of where you're off to
	if eye == null: to += _ahead
	var close := _come_in(dt, eye)
	_mind_the_cart(dt)
	if close < 1.0 and eye == null: to = _middle + Vector3(0, 0.8, 0)
	stage.want_close = close if close < 1.0 else 0.9 if ui.talk.visible and eye == null and game_on == null and place.bright else 1.09 if ride.on else 1.0
	stage.focus = stage.focus.lerp(to, 1.0 - exp(-dt * (9.0 if eye == null else 3.0)))
	_lean(dt)
	if busy == 0 and ui.over.get_child_count() == 0:
		var closer := Input.get_axis("g_near", "g_farther")
		if absf(closer) > 0.1: _look_from(exp(closer * dt * 0.8))
	if playing: Sound.air(Ambience.now(self, dt), 1.0 if not ui.talk.visible else 0.5)
	else: Sound.air("")
	Sound.late = G.hour >= 18.5 or G.hour < 6.0
	if playing and (G.place == "town" or G.place.begins_with("dream_")): Earshot.listen(self)
	var rs := RenderingServer
	rs.global_shader_parameter_set("player_at", you.global_position)
	_show_tool(dt)
	Sound.hushed = ui.talk.visible and playing
	ui.clock.text = story.clock() if playing else ""
	ui.hints.text = _teach(dt)


## A safety net. If something's over and forgot to let go of you, nobody should have to shut the game to get out of it. Whatever's
## really going on says something, moves somebody or has a page up long before this runs out.
const LONG_ENOUGH := 15.0
const TOO_LONG := 40.0 # whoever happens to be walking past can't hold it up for longer than this
var _idle := 0.0
var _waited := 0.0

func _nobody_left(dt: float) -> void:
	var on := busy == 0 or not playing or ui.talk.visible or ui.over.get_child_count() > 0 or ui.black.color.a > 0.05 or ui.card.modulate.a > 0.05 or ui.view.modulate.a > 0.05 \
			or you.speed > 0.0 or jump > 0.0
	_waited = 0.0 if on else _waited + dt
	_idle = 0.0 if on or place.folk.values().any(func(p: Variant) -> bool: return is_instance_valid(p) and p is Person and p.speed > 0.0 and p.visible and p.position.distance_to(you.position) < 25.0) else _idle + dt
	if _idle < LONG_ENOUGH and _waited < TOO_LONG: return
	_idle = 0.0
	_waited = 0.0
	push_warning("nobody let go of you: busy %d, at %s in %s" % [busy, G.step_id, G.place])
	if robot and robot.has_method("fail"): robot.fail("nobody let go of you, at %s in %s" % [G.step_id, G.place])
	busy = 0
	_talking = false
	cam_back()
	if riding == null: you.pose = "stand"


## Things worth knowing, said once each and only when they'd help: [its name, how long it stays, the words]. The first that fits is shown.
const TIPS := [["walk", 60.0, "{move} to walk"], ["run", 16.0, "Hold {run} to run"], ["ride", 14.0, "Keep running, and you'll hop on the cart"], ["arrow", 9.0, "The yellow arrow points to where you're wanted"], ["bag", 14.0, "{bag} to see what you've got"],
	["tool", 14.0, "{tool} uses the tool you're holding, bottom right"], ["facts", 12.0, "{tool} with nothing to clean, and you'll tell yourself something"], ["swap", 18.0, "{prev} and {next} switch tools"], ["map", 14.0, "{map} for the map: who wants you, and how far off they are"],
	["run_on", 14.0, "Running can be one press instead: it's in Settings"], ["aside", 12.0, "The pink arrow is something else you could do. It'll keep"], ["follow", 10.0, "{bag}, then Notes, to pick what the yellow arrow follows"], ["zoom", 10.0, "{zoom} to look closer, or from farther off"]]
var _walked := 0.0
var _ran := 0.0
var _told := {} # how long each has been up
var _seen := {} # and how many times
var _tip := "" # what's up now


func knows(tip_: String) -> void: G.flags["told_" + tip_] = true


func _teach(dt: float) -> String:
	if busy > 0 or not playing or robot or ui.talk.visible or ui.over.get_child_count() > 0:
		_tip = ""
		return ""
	_walked += you.speed * dt
	if you.speed > 4.6: _ran += dt
	if _walked > 5.0: knows("walk")
	if _ran > 0.8: knows("run")
	for q: Array in TIPS:
		if G.did("told_" + q[0]) or not _would_help(q[0]): continue
		if q[0] != _tip: # it's come up again. Twice is plenty, whether or not it got its whole time
			_seen[q[0]] = _seen.get(q[0], 0) + 1
			if _seen[q[0]] > 2 and _told.get(q[0], 0.0) > 3.0:
				knows(q[0])
				continue
			_tip = q[0]
		_told[q[0]] = _told.get(q[0], 0.0) + dt
		if _told[q[0]] > q[1]: knows(q[0])
		var words: String = q[2]
		if q[0] == "walk" and not Controls.pad: words += ", or click where you'd like to go"
		if q[0] == "run" and Settings.run_on: words = "{run} to run"
		return Controls.words(words)
	_tip = ""
	return ""


func _would_help(tip_: String) -> bool:
	if tip_ == "facts": return near == "" and G.did("told_tool") and not story.now.has("tool") and story.now.has("at") and place.bright
	if tip_ in ["aside", "follow"] and not UI.arrowed(): return false
	match tip_:
		"walk", "run": return G.day == 1
		"ride": return G.did("told_run") and cart.visible and ride.may() and you.speed > 2.0
		"arrow": return ui.target != null and UI.arrowed()
		"run_on": return _ran > 45.0 and not Settings.run_on
		"bag": return not G.keeps.is_empty()
		"tool": return tool_id() != "" and place.bright and near != "" and story.now.has("tool")
		"swap": return tools().size() > 1 and place.bright
		"map": return G.place == "town" and G.did("tool_vacuum") and not story.now.has("live")
		"aside": return G.place == "town" and not ui.extra.is_empty() and G.did("told_arrow")
		"follow": return G.did("told_aside") and G.place == "town" and not story.town.jobs().is_empty() and not G.flags.has("follow")
		"zoom": return G.seconds > 420.0
	return false


func _show_tool(dt: float) -> void:
	_said_tool = maxf(0.0, _said_tool - dt)
	var on := playing and tool_id() != "" and place.bright and ui.over.get_child_count() == 0 and not ui.talk.visible
	ui.tool_box.visible = on
	if on:
		var l := tools()
		ui.tool_label.text = ("%s  %s  %s" % [Controls.key("prev"), TOOLS[G.tool][1], Controls.key("next")]) if l.size() > 1 and not G.did("told_swap") else TOOLS[G.tool][1]
		ui.tool_label.modulate = UI.AMBER if _said_tool > 0.0 else Color.WHITE


func _carry(dt: float) -> void:
	var f := place.floor_at(you.position)
	if absf(f - _y) > 0.2 and _hop <= 0.0:
		_hop = 1.0
		if f > _y: Sound.play("boot", -16.0, 1.3)
	_hop = maxf(0.0, _hop - dt * 4.0)
	if jump <= 0.0 or busy == 0: _y = move_toward(_y, f, dt * maxf(4.0, absf(f - _y) * 9.0))
	you.position.y = _y + jump + sin(_hop * PI) * 0.22 + (ride_y if riding else ride.up) + story.sitting.up
	if riding:
		riding.position = Vector3(you.position.x, _y + absf(sin(Time.get_ticks_msec() * 0.012)) * 0.25 * clampf(you.speed / 6.0, 0, 1), you.position.z)
		riding.rotation.y = lerp_angle(riding.rotation.y, you.rotation.y, minf(1.0, dt * 10.0))
		if place.things.has(riding.get_meta("id", "")): place.things[riding.get_meta("id")].at = riding.position
		you.pose = "sit"


const WALK := 3.5 # metres a second
const RUN := 5.8


func _look_from(k: float) -> void:
	Settings.near = clampf(Settings.near * k, 0.6, 1.7)
	stage.want_zoom = home_zoom()


## Which way they're pushing, with a stick or keys, or with the mouse held down ahead of you.
func leaning() -> Vector2:
	var s := Controls.stick()
	if s.length() > 0.1 or not _led or not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): return s
	return ((get_viewport().get_mouse_position() - stage.to_screen(you.position + Vector3(0, 0.7, 0))) / 160.0).limit_length(1.0)


func _move(dt: float) -> void:
	var s := Controls.stick() * steer
	story.sitting.tick()
	if story.sitting.on != "" and (s.length() > 0.1 or not route.is_empty()):
		story.sitting.off()
		return
	if _led and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_led = false
		if _leading: route = PackedVector3Array() # let go, and you stop. A click walks all the way
	_led_in -= dt
	if _led and _led_in < 0.0:
		_led_in = 0.16
		_leading = true
		route = place.way_up_to(you.position, stage.to_ground(get_viewport().get_mouse_position(), _y), 2.5)
		if not route.is_empty(): route.remove_at(0)
		_stuck = 0.0
	if Settings.run_on and Input.is_action_just_pressed("g_run"): _running = not _running
	_let_up = 0.0 if s.length() >= 0.1 or not route.is_empty() else _let_up + dt
	if _let_up > 0.12: _running = false # and not when the stick's only going past the middle, on its way round
	var run := _running if Settings.run_on else Input.is_action_pressed("g_run")
	var pace := (RUN if run else WALK) * boost
	if riding: pace = 10.5
	ride.tick(dt, run and (s.length() > 0.6 or not route.is_empty()))
	if ride.on: pace = Ride.FAST * boost
	if robot: pace = robot.pace
	var step := Vector3.ZERO
	if s.length() > 0.1:
		route = PackedVector3Array()
		route_use = ""
		_led = false
		var to := (Vector3(1, 0, -1) * s.x + Vector3(1, 0, 1) * s.y).normalized() * pace * minf(1.0, s.length())
		if ride.on: to = ride.steer(to)
		_going = _going.move_toward(to, dt * (24.0 if not ride.on else 19.0)) if robot == null else to
		step = _going * dt
	elif not route.is_empty():
		if route_use != "" and near == route_use and (_stuck > 0.5 or route.size() < 3): route = PackedVector3Array([you.position]) # that's close enough
		var d := (route[0] - you.position) * Vector3(1, 0, 1)
		if d.length() < 0.14:
			route.remove_at(0)
			_stuck = 0.0
		else:
			step = d.limit_length(minf(d.length(), pace * dt))
			_going = d.normalized() * pace
			_stuck += dt
			if _stuck > 1.2: route = PackedVector3Array()
	elif _going.length() > 0.3 and route_use == "" and robot == null:
		_going = _going.move_toward(Vector3.ZERO, dt * (30.0 if not ride.on else 17.0 if near == "" else 34.0))
		step = _going * dt
	elif route_use != "":
		var id := route_use
		route_use = ""
		if place.things.has(id) and _in_reach(id) < 90.0:
			use(id)
			return
	var before := you.position
	if step.length() > 0.0001:
		you.position = place.round_off(you.position, step) if robot == null else place.slide(you.position, step)
		var went := (you.position - before) * Vector3(1, 0, 1)
		if ride.on and went.length() > step.length() * 0.35: you.turn(atan2(went.x, went.z)) # along the wall, and not nose first into it
		else: you.turn(atan2(step.x, step.z))
		if you.pose in ["sit", "lie", "ground"] and riding == null: you.pose = "stand"
	you.speed = ((you.position - before) * Vector3(1, 0, 1)).length() / maxf(dt, 0.0001) if step.length() > 0.0001 else 0.0
	if push.length() > 0.01: you.position = place.slide(you.position, push * dt)
	_go_round()


## Fried eggs, small moons, and beds that weren't there a minute ago: nobody walks through them, they go round.
func _go_round() -> void:
	if riding != null: return
	for id: String in place.things:
		if id != "bed" and not id.begins_with("@"): continue
		var n: Variant = place.things[id].node
		if not is_instance_valid(n) or n is Person or not n.is_visible_in_tree() or not n.has_meta("size"): continue
		var was: Vector3 = n.get_meta("was", n.global_position)
		n.set_meta("was", n.global_position)
		if was.distance_to(n.global_position) > 0.004 or absf(n.global_position.y - you.position.y) > 1.2: continue # it's on the move, and it minds itself
		var size: Vector3 = n.get_meta("size")
		var wide := minf(minf(size.x, size.z) * n.scale.x * 0.42 + 0.15, float(place.things[id].reach) - 0.35)
		var d: Vector3 = (you.position - n.global_position) * Vector3(1, 0, 1)
		if d.length() >= wide or d.length() < 0.02: continue
		if not route.is_empty() and ((route[0] - n.global_position) * Vector3(1, 0, 1)).length() < wide: route.remove_at(0)
		var side := d.normalized().rotated(Vector3.UP, 0.12) # a little to the left, so nobody's ever stuck on the middle
		you.position = place.slide(you.position, (side * wide - d).limit_length(0.2))

## The cart comes along by itself. Nobody's ever asked it to.
func _push_cart(dt: float) -> void:
	cart.visible = (story.with_cart() or ride.fetched) and riding == null
	if not cart.visible or ride.on: return
	if _cart_side != Vector3.INF:
		cart.position = cart.position.lerp(_cart_side, 1.0 - exp(-dt * 5.0))
		_trail.assign([cart.position, you.position]) # and it's there it comes along from, after
		return
	if _trail.is_empty() or _trail[-1].distance_to(you.position) > 0.25: _trail.append(you.position)
	var long := 0.0
	for i in range(_trail.size() - 1, 0, -1):
		long += _trail[i].distance_to(_trail[i - 1])
		if long > 1.7:
			_trail = _trail.slice(i - 1)
			break
	if long < 1.6: return
	var to: Vector3 = _trail[0]
	to.y = place.floor_at(to)
	if to.y <= -9.0: return
	var d := (to - cart.position) * Vector3(1, 0, 1)
	cart.position = cart.position.lerp(to, minf(1.0, dt * 9.0))
	if d.length() > 0.05: cart.rotation.y = lerp_angle(cart.rotation.y, atan2(d.x, d.z) + PI / 2, minf(1.0, dt * 8.0))
	if you.speed > 0.5: Sound.layer("cart", "wheels", -25.0, clampf(0.45 + you.speed * 0.07, 0.5, 1.1))
	if you.speed > 0.5 and randf() < dt * 0.2: Sound.play("squeak", -22.0, randf_range(0.8, 1.2))


## How far off you can use it from. If there's a counter in between, it's as far as your side of it.
func _arm(id: String) -> float:
	var over := Town.across(place.things[id].at) if G.place == "town" and id.begins_with("@") else Vector3.ZERO
	return over.length() + 0.15 if over != Vector3.ZERO else float(place.things[id].reach)


func _in_reach(id: String) -> float:
	if riding and riding.get_meta("id", "") == id: return 99.0
	var q: Dictionary = place.things[id]
	var d: Vector3 = (q.at - you.position) * Vector3(1, 0, 1)
	var far := _arm(id)
	if d.length() > far + 0.4 + (1.2 if riding else 0.0): return 99.0
	if absf(q.at.y - _y) > 2.2 and not q.has("tall"): return 99.0
	if q.has("door") and q.door.lock == "" and not story.wants(id): return 99.0
	var there: Vector3 = q.at + (you.position - q.at).limit_length(0.1)
	if not q.has("door") and not place.bright and not place.clear(you.position, there): return 99.0
	return d.length() - far * 0.4 - (0.55 if you.facing().dot(d.normalized()) > 0.5 else 0.0) - (1.4 if story.wants(id) else 0.0) - (0.2 if id.begins_with("@") else 0.0)


func _reach(dt := 0.0) -> void:
	var was := near
	near = ""
	_pressed = maxf(0.0, _pressed - dt)
	if busy > 0 or aloft or ui.over.get_child_count() > 0: _pressed = 0.0
	if busy == 0 and not aloft:
		var best := 90.0
		var jobs: Array = story.town.errands_now() if G.place == "town" else []
		for id: String in place.things:
			var d := _in_reach(id)
			if d < 90.0 and Sitting.seat(id): d += 40.0 # a seat's only if there's nothing better
			elif d < 90.0 and id == "gerald": d -= 1.2 # or the menu, that you can read from anywhere, gets it every time
			elif d < 90.0 and id == "pool": d += 45.0 # it's all along behind the lawn chairs
			if d < 90.0 and story.wants(id): d -= 3.0 # what the arrow's pointing at comes first
			elif d < 90.0 and id in jobs: d -= 2.0 # and then the pink ones
			if id == was: d -= 0.12 # and it doesn't flicker between two of them
			if d < best and story.usable(id):
				best = d
				near = id
		if _pressed > 0.0 and near != "":
			_pressed = 0.0
			use(near)
			return
	var n: Node3D = place.things[near].node if near != "" else null
	if n != _glow_on:
		if _glow_on and is_instance_valid(_glow_on): _tint(_glow_on, 0.0)
		_glow_on = n
		if n: _tint(n, 0.14)
	ui.prompt.visible = near != "" and ui.over.get_child_count() == 0
	if ui.prompt.visible:
		var q: Dictionary = place.things[near]
		var by_hand: bool = not (story.wants(near) and story.now.has("tool") and tool_id() != "")
		var with_tool: bool = place.bright and tool_id() != "" and (q.get("fix", false) or not by_hand)
		ui.prompt_keys[0].text = Controls.key("use")
		ui.prompt_keys[0].visible = by_hand
		ui.prompt_label.text = story.verb(near) if by_hand else str(q.name)
		ui.prompt_keys[1].text = "  " + Controls.key("tool")
		ui.prompt_tool.text = TOOLS[G.tool][2] if with_tool else ""
		ui.prompt_keys[1].visible = with_tool
		ui.prompt_tool.visible = with_tool
		var p := stage.to_screen(q.at + Vector3(0, 2.1 if near.begins_with("@") else _top_of(q), 0))
		ui.prompt.reset_size()
		ui.prompt.position = Vector2(clampf(p.x - ui.prompt.size.x / 2, 12, size.x - ui.prompt.size.x - 12), clampf(p.y - ui.prompt.size.y, 70, size.y - ui.prompt.size.y - 60)).round()
		ui.clear_of(ui.prompt)


func _top_of(q: Dictionary) -> float:
	if q.has("door"): return 2.2
	if not q.has("top"):
		var top := 0.0
		for m: Node in [q.node] + q.node.find_children("*", "MeshInstance3D", true, false):
			if m is MeshInstance3D:
				var b: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
				top = maxf(top, b.end.y - q.at.y)
		q.top = clampf(top + 0.15, 0.8, 3.2)
	return q.top


func _tint(n: Node3D, a: float) -> void:
	for m: Node in [n] + n.find_children("*", "MeshInstance3D", true, false):
		if m is MeshInstance3D: (m as MeshInstance3D).set_instance_shader_parameter("flash", Color(1.0, 0.9, 0.7, a))


func _face(id: String) -> void:
	var at: Vector3 = place.things[id].at
	if at.distance_to(you.position) > 0.2: you.face_to(at)


func use(id: String) -> void:
	if busy > 0 or not place.things.has(id): return
	if story.wants(id) and story.now.has("tool") and place.bright and story.now.tool == tool_id(): # it's in your hand already
		use_tool(id)
		return
	busy += 1
	_used = place.things[id].at
	_face(id)
	if id.begins_with("@") and place.folk.has(id.substr(1)):
		var p: Person = place.folk[id.substr(1)]
		await _out_of_the_way(p)
		if p.pose not in ["sit", "lie", "asleep", "type"]: p.face_to(you.position)
	elif id.begins_with("@") and is_instance_valid(place.things[id].node): await _out_of_the_way(place.things[id].node)
	elif id == "bed" and place.things[id].node: _cart_off(place.things[id].node.position)
	await story.use(id)
	_used = Vector3.INF
	busy -= 1


## You're both there to be seen, when somebody's got something to say. If you'd be stood right in front of them, or the cart would, you go round to one side first.
func _out_of_the_way(p: Node3D) -> void:
	if robot or riding or aloft or absf(p.position.y - you.position.y) > 0.6: return
	var near_ := stage.cam.global_basis.z * Vector3(1, 0, 1) # toward whoever's playing
	near_ = near_.normalized()
	var right := stage.cam.global_basis.x
	var from := you.position - p.position
	if absf(from.dot(near_)) > 0.1 and absf(from.dot(right)) < 0.7: # behind them's no better
		var way := signf(from.dot(right)) if absf(from.dot(right)) > 0.05 else 1.0
		for side: float in [way, -way]:
			var to := p.position + right * side * 1.05 + near_ * 0.25
			if place.hits(to, 0.25) or not place.clear(you.position, to) or absf(place.floor_at(to) - place.floor_at(you.position)) > 0.3: continue
			if place.folk.values().any(func(f: Person) -> bool: return f != p and f.position.distance_to(to) < 0.6): continue
			await _sidle(to)
			break
	you.face_to(p.position)
	cart_aside(p)


## The cart, out from in front of whoever's talking.
func cart_aside(p: Node3D) -> void:
	if robot or not cart.visible or riding or ride.on or not place.bright: return # _mind_the_cart does it in town
	var near_ := (stage.cam.global_basis.z * Vector3(1, 0, 1)).normalized()
	var right := stage.cam.global_basis.x
	var from := (_trail[0] if not _trail.is_empty() and _trail[0].distance_to(p.position) < cart.position.distance_to(p.position) else cart.position) - p.position # it may still be rolling up
	if from.length() > 3.0 or from.dot(near_) < -0.2 or absf(from.dot(right)) > 1.3: return
	var mine := signf((you.position - p.position).dot(right))
	var spot := you.position + right * (mine if mine != 0.0 else 1.0) * 1.5
	if place.hits(spot, 0.4): spot = you.position + near_ * 1.9
	if place.hits(spot, 0.4) or absf(spot.x - p.position.x) + absf(spot.z - p.position.z) < 1.2: return
	_park(spot)


## It was behind you, and that's where the bed is.
func _cart_off(bed: Vector3) -> void:
	if robot or not cart.visible or riding or ride.on or (cart.position - bed).length() > 2.0: return
	var away := (you.position - bed) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.1 else Vector3(-0.7, 0, 0.7)
	for turn: float in [0.0, 0.8, -0.8, 1.4, -1.4]:
		var spot := you.position + away.rotated(Vector3.UP, turn) * 1.4
		if spot.distance_to(bed) < 2.2 or place.hits(spot, 0.4) or absf(place.floor_at(spot) - place.floor_at(you.position)) > 0.3: continue
		_park(spot)
		return


func _park(spot: Vector3) -> void:
	_trail = [spot, you.position]
	cart.create_tween().set_trans(Tween.TRANS_SINE).tween_property(cart, "position", Vector3(spot.x, cart.position.y, spot.z), 0.35)


## Up onto your own bed, if it's there, and flat on your back.
func to_bed() -> void:
	if place and place == story.town.p and place.things.has("yourbed"):
		await leap(Vector3(51.5, 0, 5.75), 0.6, 0.35)
		if cart.visible and not robot: _park(Vector3(51.3, 0, 8.8)) # by the wall, or it's in front of the bed
		if place.things.has("rabbit"): place.things["rabbit"].node.visible = false # it goes on the floor, for the night
		jump = 0.46
		you.turn(0.0, true)
	you.pose = "lie"


## A step or two sideways, and no more.
func _sidle(to: Vector3) -> void:
	var t := 0.0
	while t < 0.8:
		var d := (to - you.position) * Vector3(1, 0, 1)
		var dt := get_process_delta_time()
		if d.length() < 0.06: break
		you.speed = 3.4
		you.position += d.limit_length(3.4 * dt)
		you.turn(atan2(d.x, d.z))
		t += dt
		await get_tree().process_frame
	you.speed = 0.0


# ---------------------------------------------------------------- buttons

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("g_pause") and playing:
		get_viewport().set_input_as_handled()
		pause()
		return
	if e.is_action_pressed("g_back") and way_out(): # nobody gets shut in with a small game
		get_viewport().set_input_as_handled()
		pause()
		return
	if not playing or ui.over.get_child_count() > 0: return
	if ui.handle(e): return
	if busy > 0: return
	if e.is_action_pressed("g_use"):
		if near != "": use(near)
		elif you.speed > 0.5: _pressed = 0.22
	elif e.is_action_pressed("g_tool"):
		if near != "" and place.bright and tool_id() != "" and story.takes(near): use_tool(near)
		else: muse()
	elif e.is_action_pressed("g_next"): turn_tool(1)
	elif e.is_action_pressed("g_prev"): turn_tool(-1)
	elif e.is_action_pressed("g_bag"): bag(1 if new_card else 0)
	elif e.is_action_pressed("g_map"):
		if G.place == "town": bag(3)
		else: bark(Fresh.of(["There's no map of this. Somebody's asleep, that's all.", "It'd be different by the time you'd drawn it."]))
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: _look_from(0.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.08)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _click(e.position)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
		if near != "" and place.bright and tool_id() != "" and story.takes(near): use_tool(near)
		else: muse()


func _click(at: Vector2) -> void:
	var best := 60.0
	var hit := ""
	for id: String in place.things:
		var q: Dictionary = place.things[id]
		if not story.usable(id) or not (place.seen(q.at) or id == near): continue
		if story.now.has("live") and not story.wants(id): continue # you're after somebody, and this isn't the time for a chat
		var d := stage.to_screen(q.at + Vector3(0, 0.7, 0)).distance_to(at)
		if d < best:
			best = d
			hit = id
	var to := stage.to_ground(at, _y)
	if hit != "":
		if _in_reach(hit) < 90.0:
			use(hit)
			return
		to = place.things[hit].at + (Town.across(place.things[hit].at) if G.place == "town" and hit.begins_with("@") else Vector3.ZERO)
		route_use = hit
	_led = hit == ""
	_led_in = 0.2
	_leading = false
	route = place.way_up_to(you.position, to, place.things[hit].reach if hit != "" else 2.5)
	if not route.is_empty(): route.remove_at(0)
	_stuck = 0.0


## The sign comes on, and hums.
class TitlePage extends Mini.Menu:
	var _pic: Texture2D
	const NAME := ["Checkout", "Is at Eleven"]

	func begin() -> void:
		super()
		_pic = Art.pic("title")

	func row_rect(i: int) -> Rect2:
		var h := minf(50.0, (size.y * 0.48 - 70.0) / rows.size()) # with room for a few words below
		return Rect2(96, size.y * 0.52 + i * h, 380, h - 5)

	func _draw() -> void:
		var k := maxf(size.x / _pic.get_width(), size.y / _pic.get_height()) * (1.03 + sin(t * 0.13) * 0.02)
		var s := Vector2(_pic.get_size()) * k
		draw_texture_rect(_pic, Rect2((size - s) / 2 + Vector2(sin(t * 0.09) * 8.0, 0), s), false)
		for i in 6: # darker towards the left
			var c0 := Color(0.02, 0.05, 0.09, 0.8 * pow(1.0 - i / 6.0, 1.6))
			var c1 := Color(0.02, 0.05, 0.09, 0.8 * pow(1.0 - (i + 1) / 6.0, 1.6))
			draw_polygon(PackedVector2Array([Vector2(i * 120, 0), Vector2(i * 120 + 120, 0), Vector2(i * 120 + 120, size.y), Vector2(i * 120, size.y)]), PackedColorArray([c0, c1, c1, c0]))
		var lit := 1.0 if t > 1.7 else (1.0 if fmod(t * 7.3, 1.0) > 0.55 - t * 0.2 else 0.12)
		if fmod(t, 13.0) > 12.8: lit = 0.35
		for i in 2:
			var at := Vector2(88 + i * 26, 168 + i * 112)
			var px := 132 if i == 0 else 118
			var second := lit if i == 0 or t > 2.6 or fmod(t * 5.1, 1.0) > 0.7 else 0.12
			for q: Array in [[44, 0.05], [30, 0.08], [18, 0.14], [9, 0.3]]:
				draw_string_outline(Kit.neon, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, q[0], Color(1.0, 0.22, 0.36, q[1] * second))
			draw_string(Kit.neon, at, NAME[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0.4, 0.16, 0.2).lerp(Color("ffe9e4"), second))
		text(Vector2(100, 336), "Yawning Gap. Mind it.", 24, Color("ffe0b0"))
		for i in rows.size():
			var r := row_rect(i)
			var on := i == at_
			draw_rect(r, Color(1.0, 0.3, 0.42, 0.85) if on else Color(0.03, 0.09, 0.11, 0.72))
			text(r.position + Vector2(18, r.size.y / 2 + 8), rows[i][0], 25, Color.WHITE if on else UI.TEXT, Kit.bold)
		if rows[at_].size() > 3:
			var at := Vector2(98, row_rect(rows.size() - 1).end.y + 36)
			draw_string_outline(Kit.ui, at, about_words(), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 8, Color(0.02, 0.05, 0.09, 0.9))
			text(at, about_words(), 22, Color("ffe0b0"))
		var v := "Version " + Game.VERSION
		text(Vector2(size.x - 130, size.y - 20), v, 18, Color(1, 1, 1, 0.6))
