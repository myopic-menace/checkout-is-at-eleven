class_name Ride
extends RefCounted
## Run for long enough with the cart and you end up on it. Stop running and it carries on a bit by itself, the way they do.
## Nobody has to: it can be switched off in Settings. It stays out of anything with a race or a chase in it, or it'd win them.

const FAST := 8.6 # metres a second. Running's 5.8
const AFTER := 0.9 # seconds of running

var g: Game
var on := false
var fetched := false # it doesn't come into town by itself, but it'll come if it's wanted
var up := 0.0 # how far off the floor you are, stood on it
var _ran := 0.0
var _slow := 0.0
var _was := 0.0
var _lean := 0.0
var _roll := 0.0
var _whee := 0.0
var _got := 0.0 # it doesn't jump round to the front, it swings

const WHEE := ["Mind the ducks!", "No running! ...Is that running?", "Whose brakes are those? ...Has it got brakes?", "I used to do that. I used to have knees.", "She's off again. He's off again. They're off again.", "That's not what it's for! ...It's not not what it's for.",
	"Ding ding!", "I felt a breeze. It had towels on it.", "You'll have somebody's eye out! Not mine. I've moved it.", "Left a bit! ...Your other left.", "Do it again! I wasn't looking.", "Somebody should put a bell on that.", "That's going to end in a hedge.", "If you're going past the shop, get milk."]


func _init(game: Game) -> void: g = game


func may() -> bool:
	return Settings.hop and G.did("tool_vacuum") and g.busy == 0 and g.riding == null and g.robot == null and not g.aloft and g.jump <= 0.0 and g.steer > 0.0 and g.push.length() < 2.0 \
		and not G.place in ["hall", "eleven"] and not g.story.now.has("live") and not g.you.sneaking and (g.place.inside < 0 or g.place.bright)


## Every frame there's walking to be done in. running is whether they'd like to be.
func tick(dt: float, running: bool) -> void:
	_whee = maxf(0.0, _whee - dt)
	if not may():
		off()
		_ran = 0.0
		return
	if not g.story.now.get("cart", true) and G.place == "town": # it's got its brake on
		if on: off()
		fetched = false
		return
	if not on:
		_ran = _ran + dt if running and g.you.speed > Game.RUN * g.boost * 0.8 else 0.0
		if _ran > AFTER: _hop_on()
		return
	var top := FAST * g.boost
	_slow = _slow + dt if running and g.you.speed < top * 0.4 else 0.0
	if _slow > 0.16 or _got >= 1.0 and running and _dead_end(): _bump()
	elif not running and g.you.speed < 3.0: off()
	if on: _along(dt, top)


func _hop_on() -> void:
	on = true
	_got = 0.0
	_slow = -0.5 # it takes a bit to get going
	_was = g.you.rotation.y
	if not g.cart.visible: # it was round the corner
		fetched = true
		g.cart.position = g.you.position - g.you.facing() * 2.4
	Sound.play("boot", -13.0, 1.2)
	Sound.play("squeak", -15.0, 1.3)
	g.knows("ride")
	g.story.neighbors.saw("ride")


func off() -> void:
	if not on: return
	on = false
	_ran = 0.0
	if g.you.pose == "scoot": g.you.pose = "stand"
	g.cart.rotation.x = 0.0
	g._trail = []
	Sound.play("boot", -15.0, 0.95)


func _bump() -> void:
	off()
	g._going = Vector3.ZERO
	if g.place.hits(g.cart.position, 0.2) or g.place.floor_at(g.cart.position) < -8.0: # or it stays there, up against it
		g.cart.position = g.you.position - g.you.facing() * 1.0
	g.cart.position.y = g.place.floor_at(g.cart.position) if g.place.floor_at(g.cart.position) > -8.0 else g.you.position.y
	g.dust(0.7)
	Sound.play("clunk", -9.0, 1.1)
	if G.flags.get("cart", {}).has("bell"): Sound.play("ding", -5.0, 1.3)
	g.story.neighbors.saw("bump")


var _side := 0.0 # which side you're going by something on


## Which way it goes, for where you're pushing. If there's a post or a parked car coming up it leans a bit, to whichever side is quicker,
## and keeps to that side till you're past. A wall's a wall.
func steer(to: Vector3) -> Vector3:
	if to.length() < 4.0: return to
	var at := g.you.position
	var see := 0.7 + g.you.speed * 0.3
	var way := to.normalized()
	if _open(at, at + way * see):
		_side = 0.0
		return to
	var over := way.cross(Vector3.UP)
	for by: float in [0.2, 0.4, 0.65, 0.95]: # over by that much, and then straight on
		for s: float in [_side] if _side != 0.0 else [1.0, -1.0]:
			for long: float in [2.2, 1.1]:
				var q := at + over * s * by + way * by * long
				if _open(at, q) and _open(q, q + way * maxf(0.8, see - by * long)):
					_side = s
					return (q - at).normalized() * to.length()
	_side = 0.0
	return to


func _open(at: Vector3, to: Vector3) -> bool:
	var n := ceili(at.distance_to(to) / 0.3)
	var was := at
	for i in n:
		var q := at.lerp(to, (i + 1.0) / n)
		if g.place.hits(q, 0.3) or g.place.steep(was, q): return false
		was = q
	return true


## Whether the front of it has met something that you couldn't slide along.
func _dead_end() -> bool:
	var way := g._going.normalized()
	if way == Vector3.ZERO or not g.place.hits(g.you.position + way * 1.25, 0.1): return false
	var q := g.you.position
	for i in 12: q = g.place.round_off(q, way * 0.15)
	return q.distance_to(g.you.position) < 1.25


func _along(dt: float, top: float) -> void:
	var you := g.you
	you.pose = "scoot"
	var turned := angle_difference(_was, you.rotation.y) / maxf(dt, 0.001)
	_was = you.rotation.y
	_lean = lerpf(_lean, clampf(-turned * 0.07, -0.26, 0.26), 1.0 - exp(-dt * 7.0))
	_roll -= dt * you.speed / top
	var hard: String = g.UNDERFOOT.get(g.place.underfoot(you.position), "step")
	if you.speed > 0.4: Sound.layer("cart", "wheels", -21.0 if hard == "stepsoft" else -14.0, clampf(0.5 + you.speed * 0.08, 0.5, 1.4))
	if _roll <= 0.0:
		_roll = 0.19
		if randf() < 0.05: Sound.play("squeak", -23.0, randf_range(0.9, 1.3))
		if absf(_lean) > 0.1 or randf() < 0.4: g._dusty().puff(g.cart.position - you.facing() * 0.6 + Vector3(0, 0.08, 0), -you.facing() * 0.8 + Vector3(randf() - 0.5, 0.5, randf() - 0.5), 0.13, g._floor_color())
	if _whee <= 0.0 and G.place == "town": _heard()


## Somebody on the sidewalk's got something to say about it.
func _heard() -> void:
	for id: String in g.place.things:
		if not id.begins_with("@"): continue
		var p := g.place.things[id].node as Person
		if p == null or not is_instance_valid(p) or not p.is_visible_in_tree() or p.pose in ["asleep", "lie"] or p.position.distance_to(g.you.position) > 3.4: continue
		_whee = 14.0
		if randf() < 0.6: g.bark(Fresh.of(WHEE), p)
		return


## Once you've moved: up onto it or down again, and the cart goes in front, the other way round from when it's following.
func settle(dt: float) -> void:
	up = move_toward(up, 0.24 if on else 0.0, dt * 1.6)
	if not on: return
	_got = minf(1.0, _got + dt * 5.0)
	var to := g.you.position + g.you.facing() * 1.02
	to.y = g._y
	g.cart.position = g.cart.position.lerp(to, _got)
	g.cart.rotation.y = lerp_angle(g.cart.rotation.y, g.you.rotation.y - PI / 2, maxf(_got * 0.5, 1.0 - exp(-dt * 16.0)))
	g.cart.rotation.x = -_lean
