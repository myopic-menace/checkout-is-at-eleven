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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	quiet = DisplayServer.get_name() == "headless"
	for i in 14:
		_shots.append(_player())
	_tune = _player()
	_old = _player()
	_hiss = _player()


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


func play(n: String, db := 0.0, pitch := 1.0) -> void:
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


func static_noise(level: float) -> void:
	_hiss_to = level
	if level > 0.0 and not _hiss.playing and not quiet:
		_hiss.stream = _stream("res://sounds/static.ogg", true)
		_hiss.volume_db = -60.0
		_hiss.play()


func _process(dt: float) -> void:
	if quiet:
		return
	var want := _db(Settings.music) - 9.0 - (8.0 if _hiss_to > 0.0 else 0.0)
	if _tune.playing:
		_tune.volume_db = move_toward(_tune.volume_db, want, dt * (30.0 if _tune.volume_db > -30.0 else 90.0))
	if _old.playing:
		_old.volume_db = move_toward(_old.volume_db, -60.0, dt * 34.0)
		if _old.volume_db < -48.0:
			_old.stop()
	if _hiss.playing:
		_hiss.volume_db = lerpf(_hiss.volume_db, _db(maxf(_hiss_to, 0.001) * Settings.sound) - 14.0, minf(1.0, dt * 9.0))
		if _hiss_to <= 0.0:
			_hiss.stop()
