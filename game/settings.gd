extends Node
## Choices the player makes about the game itself, kept between runs.
signal changed
const PATH := "user://settings.cfg"
const KEPT := ["music", "sound", "pixels", "outlines", "level", "full", "speed", "reading", "run_on", "hop", "quick_bed", "rumble", "near", "big", "huge", "buttons", "arrow", "wobble"]
var music := 0.6
var sound := 0.8
var pixels := 2 # screen dots to one drawn dot, on an 800 line screen
var outlines := true
## How hard the small games, the races and anything with a clock are. It can be changed at any time, and nothing's ever lost by it.
const LEVELS := [["Gentle", "Slow clocks, wide targets, and everything lets itself be caught."], ["Regular", "How it comes."], ["Tricky", "Smaller, quicker, and it's had a coffee."], ["Extra spicy", "It's had all the coffee."]]
var level := 1 # one of LEVELS
var easy: bool: # the gentlest. New things use by()
	get: return level == 0
var full := true
var speed := 0 # pictures a second, at most. 0 is as many as it can. Fewer is kinder to a battery.
var reading := 1 # how fast people talk: 0 unhurried, 1 as they do, 2 quick, 3 all at once
var hop := true # onto the cart, when you've been running a bit
var quick_bed := true # one shake for a bed you've made before
var run_on := false # one press and you keep running, till you stop
var rumble := true
var near := 1.0 # how much closer or farther than usual you like to look
var buttons := {} # what's been moved, see controls.gd
var arrow := true # where you're wanted, pointed at. Without it there's the map
var wobble := true # the picture jumps when something big lands
var huge := false # and bigger again, for what's said, what's wanted and what's worth knowing
var big := false # bigger words, and bigger everything they're written on


## How everything on the page was to begin with. The buttons have a page, and a way back, of their own.
const USUAL := {"music": 0.6, "sound": 0.8, "pixels": 2, "outlines": true, "level": 1, "full": true, "speed": 0, "reading": 1, "run_on": false, "hop": true, "quick_bed": true, "rumble": true, "big": false, "huge": false, "arrow": true, "wobble": true}


## What goes with a saved game, and not with the computer: two people can share one, and neither gets the other's.
const THEIRS := ["level", "big", "huge", "reading", "run_on", "hop", "quick_bed", "buttons", "arrow"]
var _changed_at_home := {} # what's been changed on the title page, and only that. It goes for whichever game's opened next
var _were := {} # how it all was, before anybody touched anything there


func note_theirs(playing: bool) -> void:
	var l := {}
	for k: String in THEIRS: l[k] = get(k).duplicate(true) if get(k) is Dictionary else get(k)
	if playing:
		G.flags["ways"] = l
		_were = l.duplicate(true)
		return
	for k: String in THEIRS: if _were.has(k) and str(l[k]) != str(_were[k]) or _changed_at_home.has(k): _changed_at_home[k] = l[k]


## A saved game's been opened: everything how they like it. One that's never said keeps what's here now.
func take_theirs() -> void:
	var l: Dictionary = G.flags.get("ways", {}).duplicate(true)
	l.merge(_changed_at_home, true)
	_changed_at_home = {}
	for k: String in THEIRS:
		if not l.has(k): continue
		if get(k) is int: set(k, int(l[k]))
		elif typeof(l[k]) == typeof(get(k)): set(k, l[k].duplicate(true) if l[k] is Dictionary else l[k])
	level = clampi(level, 0, LEVELS.size() - 1)
	reading = clampi(reading, 0, 3)
	note_theirs(true)
	Controls.set_up()
	save()


func back_to_usual() -> void:
	for k: String in USUAL: set(k, USUAL[k])
	save()


func _ready() -> void:
	var f := ConfigFile.new()
	for end: String in ["", ".new", ".bak"]: if _whole(PATH + end) and f.load(PATH + end) == OK: break # a flat battery can't lose them
	if f.has_section("game"):
		for k: String in KEPT:
			set(k, f.get_value("game", k, get(k)))
		if not f.has_section_key("game", "level") and f.get_value("game", "easy", false): level = 0 # it used to be on or off
	level = clampi(level, 0, LEVELS.size() - 1)
	for k: String in THEIRS: _were[k] = get(k).duplicate(true) if get(k) is Dictionary else get(k)
	apply()


## A number that depends on how hard they like it: what it is on Gentle, and on Regular. Tricky goes half as far again the
## other way, and Extra spicy all the way. So by(1.5, 1.0) is 1.5, 1, 0.82 or 0.67, and by(0.75, 1.0) is 0.75, 1, 1.15 or 1.33.
func by(gentle: float, regular: float) -> float:
	if gentle == 0.0 or regular == 0.0: return gentle if level == 0 else regular
	var how: float = [-1.0, 0.0, 0.5, 1.0][level]
	if Game.me and is_instance_valid(Game.me.game_on): how += float(Game.me.game_on.o.get("harder", 0.0)) # the machine in the diner's getting into its stride
	return regular * pow(regular / gentle, how)


## The same, for the ones that are easy even when they're Tricky: from there up it goes half as far again.
func by_more(gentle: float, regular: float) -> float:
	return by(gentle, regular) * (pow(regular / gentle, [0.0, 0.0, 0.25, 0.5][level]))


func save() -> void:
	if Game.me and Game.me.robot == null: note_theirs(Game.me.playing)
	var f := ConfigFile.new()
	for k: String in KEPT:
		f.set_value("game", k, get(k))
	Disk.put_words(PATH, f.encode_to_text(), _whole)
	apply()


static func _whole(path: String) -> bool:
	if not FileAccess.file_exists(path): return false
	var f := ConfigFile.new()
	return f.load(path) == OK and f.has_section_key("game", KEPT[-1])


func apply() -> void:
	if DisplayServer.get_name() != "headless" and not OS.has_feature("editor") and not OS.get_cmdline_user_args().has("--window"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
	if DisplayServer.get_name() != "headless": get_window().min_size = Vector2i(960, 600) # any smaller and the words can't be read
	get_window().content_scale_factor = 1.12 if big else 1.0
	pace(true)
	changed.emit()


## No more pictures than he asked for, and fewer still while he's looking at something else. Tests go as fast as they can.
func pace(looking: bool) -> void:
	if OS.get_cmdline_user_args().is_empty() and DisplayServer.get_name() != "headless":
		Engine.max_fps = speed if looking else 30


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT: pace(false)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN: pace(true)
