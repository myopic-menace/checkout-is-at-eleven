class_name Ambience
extends RefCounted
## What a place sounds like behind the music, by what sort of place it is: a cabin isn't the clinic, and Main Street isn't the pines.
## Sound.air() plays it, one at a time. What comes from one thing in it, a stove or a clock, is in earshot.gd. They're made by around() in
## art/src/build_audio.py. None of them has anything in it that you'd go and look for (a doorbell, a telephone, steps, a voice), and none
## of them sounds like anybody breathing. There's enough of that.

## By building, or by room if one isn't like the rest of its building.
const HOUSES := {
	"wing": "airmotel", "side": "airmotel", "lobby": "airlobby", "laundry": "airwash", "clinic": "airclinic", "diner": "airfood", "shop": "airshop",
	"barber": "airshop", "fire": "airhall", "hem": "airhome", "cabin": "aircabin",
}
const ROOMS := {"Room 0": "airmotel"}
## Parts of town that don't sound like the rest of it, the first one that fits: where it is, by day, and by night.
const PARTS := [
	[Rect2(86, 22, 40, 24), "airdesert", "airwind"], # the lookout, where the town stops
	[Rect2(46, 18, 40, 26), "airstreet", "airstreetnight"], # the diner, the shop and Main Street in front of them
	[Rect2(-20, 60, 140, 60), "airhem", "airnight"],
	[Rect2(50, 44, 34, 16), "airpines", "airnight"], # around the cabins
]
const SOON := 2.0 # seconds in another part of town before it sounds like it
## Every dream there is.
const DREAMS := {
	"dog": "airday", "mountain": "airday", "golf": "airday", "choir": "airday", "exam": "airday", "clock": "airday", "general": "airday", "tuesday": "airday", "snowman": "airday", "garden": "airgarden", "pears": "airgarden",
	"laundry": "airnight", "traffic": "airnight", "tide": "airsea", "sea": "airsea", "beacon": "airsea", "light": "airsea", "fog": "airsea",
	"balloon": "airwind", "balloons": "airwind", "weather": "airwind", "socks": "airwind", "echo": "airwind", "jelly": "airwind", "moon": "airwind", "cake": "airwind", "winter": "airwinter",
	"library": "airbooks", "opera": "airhall", "museum": "airhall", "luggage": "airhall", "gameshow": "airhall", "lift": "airroom", "phones": "airroom", "you": "airroom", "china": "airchina", "quarry": "airsoft", "bag": "airsoft",
	"breakfast": "airfood", "orbit": "airspace", "roller": "airrink", "train": "airtrain", "umbrella": "airrain", "eleven": "aircave",
}
## Small games that are set somewhere else than where you're standing, when they're played in town: "file" or "file.Class". The ones under ""
## are for listening to, or for keeping time with, and there's nothing else on, in a dream either. Any other sounds like where you are.
const GAMES := {
	"airnight": "small.Stars", "airgarden": "small2.Basket", "airwinter": "small.Sled", "airsoft": "small.Stack", "airhall": "small.Spot small3.Hush small.Wheel buzz", "airtrain": "small3.Stoke", "airfood": "small2.Balance", "airwash": "small2.Pairs",
	"": "hark hark.Far small3.Horn small.Choir small2.Chop nights/lull favors/moose.Slide",
}

static var _games := {} # a small game's script -> what it sounds like, or null
static var _part := -1 # which of PARTS you're in, by the sound of it
static var _since := 99.0
static var _of: Place = null


## Every frame: what's to be heard behind it all.
static func now(g: Game, dt: float) -> String:
	if g.place != _of: # you've come from somewhere else altogether
		_of = g.place
		_since = 99.0
	if elsewhere(g): return game(g.game_on)
	if G.place.begins_with("dream_"): return DREAMS.get(G.place.trim_prefix("dream_"), "")
	if G.place == "eleven": return DREAMS.eleven
	if G.place != "town": return "airroom" if G.place == "hall" else ""
	if g.place.inside >= 0: return room(g.place.rooms[g.place.inside])
	var i := part_of(g.you.position)
	_since = _since + dt if i != _part else 0.0
	if _since > SOON:
		_part = i
		_since = 0.0
	if g.place.snow: return "airwinter" # nothing's singing, and nobody's driving
	return outdoors(_part, g.story.rounds.trouble.hour(), g.story.rounds.trouble.dark())


static func room(r: Dictionary) -> String:
	return ROOMS.get(r.name, HOUSES.get(r.house, HOUSES.get(String(r.house).rstrip("0123456789"), "airroom")))


static func part_of(at: Vector3) -> int:
	for i in PARTS.size():
		if (PARTS[i][0] as Rect2).has_point(Vector2(at.x, at.z)): return i
	return -1


## `out` is when the street's been unplugged, and there's no sign on to hear.
static func outdoors(i: int, hour: float, out := false) -> String:
	var day := hour > 6.5 and hour < 19.5
	if i < 0: return "airday" if day else "airnight"
	return PARTS[i][1] if day else "airnight" if out and PARTS[i][2] == "airstreetnight" else PARTS[i][2]


## Whether there's a small game on that doesn't sound like where you are.
static func elsewhere(g: Game) -> bool:
	if not is_instance_valid(g.game_on) or g.game_on.page_only: return false
	var s: Variant = game(g.game_on)
	return s != null and (s == "" or G.place == "town")


static func game(m: Mini) -> Variant:
	var s: Script = m.get_script()
	if not _games.has(s):
		_games[s] = null
		for air: String in GAMES:
			for id: String in (GAMES[air] as String).split(" "):
				if script_of(id) == s: _games[s] = air
	return _games[s]


## "small.Stars" -> its script, or null if there's no such thing.
static func script_of(id: String) -> Script:
	var file := "res://%s.gd" % id.get_slice(".", 0)
	if not ResourceLoader.exists(file): return null
	return load(file) if not "." in id else (load(file) as GDScript).get_script_constant_map().get(id.get_slice(".", 1))
