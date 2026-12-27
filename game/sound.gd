extends Node
## Sounds and tunes. Silent when there is no screen, because running faster than life breaks the mixer.

var quiet := false
var _shots: Array[AudioStreamPlayer] = []
var _tune: AudioStreamPlayer
var _old: AudioStreamPlayer
var _playing := ""
var _hiss: AudioStreamPlayer
var _hiss_to := 0.0
var _have := {}
var _air: AudioStreamPlayer # what a place sounds like when nobody's talking
var _airs := ""
var _air_to := 0.0
## The town's got more than one tune, for the day and for once the sign's on, and they take turns: the next one comes after a rest,
## or when you've been away. If you're only gone for a moment, it carries on from where it was.
const TURNS := {"motel": ["motel", "motel_b", "motel_c"], "late": ["evening", "evening_b", "evening_c"]}
const AWAY := 100.0 # seconds: any less, and it carries on
var late := false # the game says when it's evening
var _late := false # and that's which of them is on
var _turn := {} # which of them it is, in each
var _left := -999.0 # when the town's was last heard
var _clock := 0.0
var _file := "" # the tune that's really on
var _stay := 150.0 # seconds of tune still to come before a rest
var _rest := 0.0 # and of the rest
var _was_at := {} # how far each of them had got
var _layers := {} # what goes on and on somewhere near you: see layer()
var _aside := 0.0 # how much the tune makes way for somebody else's, and for how long
var _aside_t := 0.0
var _began := {} # when each sound was last begun
## Some of them were made louder than others. In decibels, on top of what's asked for, so that nothing shouts and nothing's lost.
## Measured, not guessed: `python art/src/build_audio.py levels` says how loud each one really is.
const TRIM := {"scream": -6.0, "whir": -7.0, "alert": -4.0, "beep": -5.0, "bassnote": -4.0, "honk": -3.0, "meow": -3.0, "squeak": -2.5, "caught": -2.5, "pop": -2.0, "ribbit": -2.0,
	"win": -2.5, "clue": -2.5, "good": -2.5, "item": -2.5, "ding": -2.5, "chime": -2.0, "bonk": -2.5, "bad": -3.0, "thud": -2.5, "thump": -2.5, "slam": -2.5, "boom": -2.0, "whale": -3.0, "groan": -3.0,
	"ring": -1.0, "chitter": -1.0, "camera": 4.0, "locked": 4.0, "stamp": 3.0, "snip": 3.0, "key": 2.0, "pin": 1.5}
## Never quite the same twice, when nobody's asked for a note: a door, a knock, a page.
const LOOSE := ["door", "creak", "paper", "rustle", "thud", "thump", "bonk", "clunk", "slam", "whoosh", "splash", "munch", "flutter", "squeak", "pin", "stamp", "key"]
## What can be felt in a controller: how much of the light motor, of the heavy one, and for how long.
const FELT := {"boom": [0.4, 0.9, 0.5], "thunder": [0.1, 0.45, 0.7], "bonk": [0.5, 0.25, 0.14], "slam": [0.3, 0.6, 0.2], "win": [0.35, 0.0, 0.18], "thud": [0.0, 0.4, 0.12], "honk": [0.35, 0.1, 0.2], "land": [0.15, 0.4, 0.14], "boing": [0.25, 0.0, 0.1], "buzzer": [0.5, 0.3, 0.3], "whale": [0.05, 0.3, 1.0], "vacuum": [0.25, 0.1, 0.4]}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quiet = DisplayServer.get_name() == "headless"
	if not quiet: # when it all goes off at once
		var top := AudioEffectHardLimiter.new()
		top.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, top)
	for k: String in TURNS: _turn[k] = randi() % TURNS[k].size()
	for i in 14:
		_shots.append(_player())
	_tune = _player()
	_old = _player()
	_hiss = _player()
	_air = _player()


func _player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	return p


## What goes round and round is a copy: the same sound can be wanted once somewhere else, and it has to stop there.
func _stream(path: String, loop := false) -> AudioStream:
	var k := path + ("@" if loop else "")
	if not _have.has(k):
		var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if loop and s:
			s = s.duplicate()
			s.loop = true
		_have[k] = s
	return _have[k]


static func _db(k: float) -> float:
	return linear_to_db(maxf(k * k, 0.00001))


## Something in the controller, for whoever wants it: the light motor, the heavy one, and for how long.
func felt(light: float, heavy: float, secs: float) -> void:
	if not Controls.pad or not Settings.rumble or quiet: return
	for j in Input.get_connected_joypads(): Input.start_joy_vibration(j, light, heavy, secs)


## How many of each there's been, for whoever's watching a small game (see fuss.gd).
var nice := 0
var nasty := 0


func play(n: String, db := 0.0, pitch := 1.0) -> void:
	if n in ["win", "good", "chime", "ding"]: nice += 1
	elif n in ["bonk", "bad"]: nasty += 1
	if FELT.has(n) and db > -14.0: felt(FELT[n][0], FELT[n][1], FELT[n][2])
	if quiet or Settings.sound <= 0.0:
		return
	var s := _stream("res://sounds/%s.ogg" % n)
	if s == null:
		return
	if pitch == 1.0 and n in LOOSE: pitch = randf_range(0.95, 1.05)
	var now := Time.get_ticks_msec()
	if now - int(_began.get(n, [-99, 0.0])[0]) < 40 and absf(float(_began[n][1]) - pitch) < 0.12: return # twice at once is only louder
	_began[n] = [now, pitch]
	var p := _free()
	p.stream = s
	p.volume_db = db - 5.0 + TRIM.get(n, 0.0) + _db(Settings.sound)
	p.pitch_scale = pitch
	p.play()


## One that's got nothing to do, or else the one that's nearest to its end. A long one isn't cut off by a lot of short ones.
func _free() -> AudioStreamPlayer:
	var best := _shots[0]
	var least := INF
	for p in _shots:
		if not p.playing: return p
		var left := (p.stream.get_length() - p.get_playback_position()) / p.pitch_scale
		if left < least:
			least = left
			best = p
	return best


var hushed := false # somebody's talking


func music(n: String) -> void:
	if quiet or n == _playing:
		return
	if _playing == "motel":
		_left = _clock
		if _tune.playing and _rest <= 0.0: _was_at[_file] = _tune.get_playback_position()
	_playing = n
	if n == "motel" and _clock - _left > AWAY: _next_turn()
	_begin()


## Whatever's meant to be on comes up, while the last one goes down.
func _begin() -> void:
	_late = late
	_file = _of(_playing)
	_rest = 0.0
	_stay = maxf(_stay, 60.0)
	var t := _old
	_old = _tune
	_tune = t
	_tune.stop()
	if _playing != "":
		_tune.stream = _stream("res://music/%s.ogg" % _file, true)
		_tune.volume_db = -50.0
		_tune.play(_was_at.get(_file, 0.0) if _playing == "motel" else 0.0)


func _hours() -> String: return "late" if _late else "motel"
func _of(n: String) -> String: return TURNS[_hours()][_turn[_hours()]] if n == "motel" else n


func _next_turn() -> void:
	_turn[_hours()] = (_turn[_hours()] + 1) % TURNS[_hours()].size()
	_was_at.erase(_of("motel"))


## A couple of minutes of tune, and then half a minute of birds. It leaves off where it ends, and not in the middle of a line.
func _take_turns(dt: float) -> void:
	if _playing != "motel": return
	if _late != late: # the sign's come on, or gone off
		if _tune.playing and _rest <= 0.0: _was_at[_file] = _tune.get_playback_position()
		_begin()
	elif _rest > 0.0:
		_rest -= dt
		if _rest > 0.0: return
		_next_turn()
		_file = _of(_playing)
		_tune.stream = _stream("res://music/%s.ogg" % _file, true)
		_stay = randf_range(80.0, 120.0)
		_tune.volume_db = -40.0
		_tune.play()
	else:
		_stay -= dt
		if _stay <= 0.0 and _tune.playing and _tune.stream.get_length() - _tune.get_playback_position() < 3.5: _rest = randf_range(20.0, 35.0)


## Somebody's playing something of their own, this near (1.0 is right here): the tune makes way for it, for so many seconds.
func aside(near: float, seconds := 1.5) -> void:
	_aside = clampf(near, 0.0, 1.0)
	_aside_t = seconds


## Something near you that goes on and on: water, a motor, your own wheels. Say it every frame, for as long as it's there to be
## heard, and it stops by itself when nobody does.
func layer(id: String, n: String, db: float, pitch := 1.0, loud := -1.0) -> void:
	if quiet: return
	if not _layers.has(id): _layers[id] = {"p": _player(), "n": "", "to": -60.0, "for": 0.0}
	var l: Dictionary = _layers[id]
	var p: AudioStreamPlayer = l.p
	if l.n != n:
		l.n = n
		p.stream = _stream("res://sounds/%s.ogg" % n, true)
	if p.stream == null: return
	if not p.playing:
		p.volume_db = -60.0
		p.play(randf() * p.stream.get_length())
	l.to = db - 5.0 + _db(Settings.sound if loud < 0.0 else loud)
	l.for = 0.15
	p.pitch_scale = lerpf(p.pitch_scale, pitch, 0.2)


## The background of a place, under the music. It goes round and round.
func air(n: String, level := 1.0) -> void:
	_air_to = level if n == _airs else 0.0
	if quiet or n == _airs or _air.playing and _air.volume_db > -55.0:
		return
	_airs = n
	_air.stop()
	if n != "":
		_air.stream = _stream("res://sounds/%s.ogg" % n, true)
		_air.volume_db = -60.0
		_air.play(randf() * _air.stream.get_length()) # or it's the same bird, every time you come out of a door


func static_noise(level: float) -> void:
	_hiss_to = level
	if level > 0.0 and not _hiss.playing and not quiet:
		_hiss.stream = _stream("res://sounds/static.ogg", true)
		_hiss.volume_db = -60.0
		_hiss.play()


func _process(dt: float) -> void:
	if quiet:
		return
	_clock += dt
	_aside_t -= dt
	for l: Dictionary in _layers.values():
		var p: AudioStreamPlayer = l.p
		if not p.playing: continue
		l.for -= dt
		p.volume_db = move_toward(p.volume_db, l.to if l.for > 0.0 else -60.0, dt * 60.0)
		if l.for <= 0.0 and p.volume_db < -57.0: p.stop()
	_take_turns(dt)
	var want := _db(Settings.music) - 6.0 - (24.0 * _aside if _aside_t > 0.0 else 0.0) - (8.0 if _hiss_to > 0.0 else 0.0) - (7.0 if get_tree().paused else 0.0) - (3.0 if hushed else 0.0) # and quieter on your break
	want = maxf(want, -60.0)
	if _tune.playing and _rest > 0.0:
		_tune.volume_db = move_toward(_tune.volume_db, -60.0, dt * 7.0)
		if _tune.volume_db < -55.0: _tune.stop()
	elif _tune.playing:
		_tune.volume_db = move_toward(_tune.volume_db, want, dt * (30.0 if _tune.volume_db > -30.0 else 90.0))
	if _old.playing:
		_old.volume_db = move_toward(_old.volume_db, -60.0, dt * 34.0)
		if _old.volume_db < -48.0:
			_old.stop()
	if _air.playing:
		_air.volume_db = move_toward(_air.volume_db, maxf(-60.0, _db(maxf(_air_to, 0.001) * Settings.sound) - (9.0 if _rest > 0.0 else 13.0)), dt * (24.0 if _air_to > 0.0 else 45.0))
	if _hiss.playing:
		_hiss.volume_db = lerpf(_hiss.volume_db, _db(maxf(_hiss_to, 0.001) * Settings.sound) - 14.0, minf(1.0, dt * 9.0))
		if _hiss_to <= 0.0:
			_hiss.stop()
