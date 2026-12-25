extends Node
## Sounds and tunes. Silent when there is no screen, because running faster than life breaks the mixer.



var quiet := false
var _shots: Array[AudioStreamPlayer] = []
var _next := 0
var _tune: AudioStreamPlayer
var _old: AudioStreamPlayer
var _playing := ""
var _hiss: AudioStreamPlayer
var _hiss_to := 0.0
var _have := {}
var _air: AudioStreamPlayer # what a place sounds like when nobody's talking
var _airs := ""
var _air_to := 0.0
## What can be felt in a controller: how much of the light motor, of the heavy one, and for how long.
const FELT := {"boom": [0.4, 0.9, 0.5], "thunder": [0.1, 0.45, 0.7], "bonk": [0.5, 0.25, 0.14], "slam": [0.3, 0.6, 0.2], "win": [0.35, 0.0, 0.18], "thud": [0.0, 0.4, 0.12], "honk": [0.35, 0.1, 0.2], "land": [0.15, 0.4, 0.14], "boing": [0.25, 0.0, 0.1], "buzzer": [0.5, 0.3, 0.3], "whale": [0.05, 0.3, 1.0], "vacuum": [0.25, 0.1, 0.4]}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quiet = DisplayServer.get_name() == "headless"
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


func _stream(path: String, loop := false) -> AudioStream:
	if not _have.has(path):
		_have[path] = load(path) if ResourceLoader.exists(path) else null
		if loop and _have[path]:
			_have[path].loop = true
	return _have[path]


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
	var p := _shots[_next]
	_next = (_next + 1) % _shots.size()
	p.stream = s
	p.volume_db = db - 5.0 + _db(Settings.sound)
	p.pitch_scale = pitch
	p.play()


var hushed := false # somebody's talking


func music(n: String) -> void:
	if quiet or n == _playing:
		return
	_playing = n
	var t := _old
	_old = _tune
	_tune = t
	_tune.stop()
	if n != "":
		_tune.stream = _stream("res://music/%s.ogg" % n, true)
		_tune.volume_db = -50.0
		_tune.play()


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
		_air.play()


func static_noise(level: float) -> void:
	_hiss_to = level
	if level > 0.0 and not _hiss.playing and not quiet:
		_hiss.stream = _stream("res://sounds/static.ogg", true)
		_hiss.volume_db = -60.0
		_hiss.play()


func _process(dt: float) -> void:
	if quiet:
		return
	var want := _db(Settings.music) - 9.0 - (8.0 if _hiss_to > 0.0 else 0.0) - (7.0 if get_tree().paused else 0.0) - (3.0 if hushed else 0.0) # and quieter on your break
	if _tune.playing:
		_tune.volume_db = move_toward(_tune.volume_db, want, dt * (30.0 if _tune.volume_db > -30.0 else 90.0))
	if _old.playing:
		_old.volume_db = move_toward(_old.volume_db, -60.0, dt * 34.0)
		if _old.volume_db < -48.0:
			_old.stop()
	if _air.playing:
		_air.volume_db = move_toward(_air.volume_db, maxf(-60.0, _db(maxf(_air_to, 0.001) * Settings.sound) - 15.0), dt * (24.0 if _air_to > 0.0 else 45.0))
	if _hiss.playing:
		_hiss.volume_db = lerpf(_hiss.volume_db, _db(maxf(_hiss_to, 0.001) * Settings.sound) - 14.0, minf(1.0, dt * 9.0))
		if _hiss_to <= 0.0:
			_hiss.stop()
