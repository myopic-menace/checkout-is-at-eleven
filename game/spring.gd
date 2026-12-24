class_name Spring
extends RefCounted
## Somewhere bouncy. You go up and down by yourself, and pressing as you land sends you higher, up to four good ones in a row.

var g: Game
var up := 0.0
var vy := 0.0
var go := 0 # how many good ones in a row
var pressed := 9.0 # how long since you did
var since := 9.0 # and since you landed
var boosted := false
var low := 7.0 # how fast you leave the ground, at the least
var more := 2.4 # and how much is added for a good one
var landed := 0.0 # how hard, this time round. Nothing, mostly


func _init(game: Game, at_least := 7.0, extra := 2.4) -> void:
	g = game
	low = at_least
	more = extra


## `on` is whether what's under you is bouncy.
func tick(dt: float, on: bool) -> void:
	landed = 0.0
	pressed += dt
	since += dt
	if Input.is_action_just_pressed("g_use"): pressed = 0.0
	if up <= 0.0 and vy <= 0.0 and not on:
		go = 0
		g.aloft = false
		return
	if pressed == 0.0 and since < 0.14 and vy > 0.0 and not boosted: _boost() # only just late still counts
	vy -= 24.0 * dt
	up += vy * dt
	if up <= 0.0 and vy <= 0.0:
		landed = -vy
		up = 0.001
		since = 0.0
		boosted = false
		if not on:
			stop()
			return
		if pressed < Settings.by(0.34, 0.24): _boost()
		else:
			go = maxi(0, go - 1)
			g.dust(0.7)
			vy = low + go * more
			Sound.play("boing", -15.0, 0.8 + go * 0.08)
	g.jump = maxf(up, 0.001)
	g.aloft = true


func _boost() -> void:
	boosted = true
	go = mini(go + 1, 4)
	vy = low + go * more
	pressed = 9.0
	g.dust(0.8 + go * 0.2)
	g.stage.shake = 0.05 * go
	Sound.play("boing", -6.0, 0.9 + go * 0.14)


## Down you come, before anybody has to say anything.
func settle() -> void:
	while up > 0.0 and g.robot == null:
		var dt := g.get_process_delta_time()
		vy -= 24.0 * dt
		up = maxf(0.0, up + vy * dt)
		g.jump = up
		await g.get_tree().process_frame
	stop()


func stop() -> void:
	up = 0.0
	vy = 0.0
	go = 0
	g.jump = 0.0
	g.aloft = false
