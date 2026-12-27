class_name Town
extends RefCounted
## Yawning Gap: the motel, Main Street, the edge, and everybody in it. Also the hallway the motel hasn't got.

var g: Game
var s: Story
var p: Place
var lines := {}
var _seen := {}
var _part := ""
var strolls := Strolls.new(self)
var company := Company.new(self)
var loops := 0 # how far down the hallway
var _breath := 0.0
var swell := -1.0 # how far up it's gone, while somebody's got a glass to the ground (hark.gd)
var _fog: Array = [] # it comes up at night
var _rails: Array = []


## Where you stand at a room's door. It's the same before the town's been made.
static func outside(n: int) -> Vector3: return Vector3(13.4, 0, 14.5 + (4 - n) * 5) if n < 5 else Vector3(13.5 + [5, 6, 7, 8, 9, 10, 12].find(n) * 5, 0, 14.4)


const HANDED := ["I think this is yours.", "This was sitting out there, all by itself.", "Somebody's lost this. It looks like a you sort of thing.", "Lost and found. I'm doing deliveries.", "I found this. Or it found me.", "Is this anybody's you know?"]

func make(which: String) -> Place:
	match which:
		"hall": return hall()
		"eleven": return eleven()
	return build()


func add(k: String, x: float, z: float, t := 0.0, o := {}, use := {}) -> Node3D:
	return p.put(k, x, z, t, o, use if use.has("free") or use.has("id") or use.get("solid", false) else use.merged({"free": true}))


func build() -> Place:
	_fog = []
	_rails = []
	_cards = []
	p = Place.new()
	p.size_up("town", 100, 80, Color("8a7a4a"), 6)
	p.tune = "motel"
	p.trees = [["pine", {"n": 0}], ["pine", {"n": 1, "s": 1.25}], ["pine", {"n": 2, "s": 1.1}], ["bush", {}]]
	p.zoom = 14.0
	p.low = -14.0
	p.cliff = Color("b8603a")
	var tar := Color("5a5660")
	p.ground(12, 14, 36, 22, tar, 7)
	p.ground(0, 38, 93, 6, Color("46444e"), 7)
	p.ground(24, 34, 8, 5, tar, 7)
	p.ground(12, 13, 77, 1, Color("b8a8a0"), 13)
	p.ground(12, 13, 1, 20, Color("b8a8a0"), 13)
	p.ground(48, 18, 41, 2, Color("b8a8a0"), 13)
	p.ground(52, 20, 3, 17, Color("b8a8a0"), 13)
	p.ground(48, 36, 41, 2, Color("b8a8a0"), 13)
	p.hole(93, 0, 7, 80)
	# the motel: an L, one storey, every door outside
	var wall := {"c": "ecd09a", "p": 13, "rc": "9a3a34", "roof": "flat"}
	p.house("wing", 12, 7, 35, 6, wall.merged({"lit": [15, 16, 25, 26, 30, 31, 40, 41]}))
	p.house("side", 6, 13, 6, 20, wall.merged({"lit": [16, 17, 26, 27, 31, 32]}))
	var carpet := Color("8a6a5a")
	for i in 7: p.room("wing", "r%d" % i, 12 + i * 5, 7, 5, 6, carpet, 4, Color("c8a0a0"), 8)
	for i in 4: p.room("side", "s%d" % i, 6, 13 + i * 5, 6, 5, carpet, 4, Color("a0b0c8"), 8)
	var numbers := [5, 6, 7, 8, 9, 10, 12]
	for i in 7: _room(numbers[i], 13 + i * 5, 13, 0)
	for i in 4: _room(4 - i, 12, 14 + i * 5, 1)
	# the lobby, with your room at the back
	p.house("lobby", 50, 4, 12, 14, {"lit": true, "c": "e8c088", "p": 13, "rc": "9a3a34", "roof": "flat"})
	p.room("lobby", "Lobby", 50, 10, 12, 8, Color("8a3038"), 4, Color("2f6a64"), 17)
	p.room("lobby", "Room 0", 50, 4, 6, 6, Color("6a4a5a"), 4, Color("e0c0a0"), 8)
	p.room("lobby", "Office", 56, 4, 6, 6, Color("6a5040"), 1, Color("8a9a80"), 17)
	p.door(54, 18, 0, {"c": "2a7a72"})
	p.window(51, 18, 0, 2); p.window(57, 18, 0, 4); p.window(62, 12, 1, 3)
	p.door(52, 10, 0, {"c": "2a7a72"})
	p.door(58, 10, 0, {"c": "4a3a30", "lock": "shut", "id": "office", "name": "Office", "look": "MANAGER. There's a second word underneath, painted over. It's the same word."})
	for q: Array in [[56.2, 12.4, 0], [57.2, 12.4, 0], [58.2, 12.4, 0]]: p.put("counter", q[0], q[1], 0, {}, {"solid": true})
	add("d_keys", 54.6, 10.08, 0, {}, {"id": "keys", "name": "The key board", "look": "Twelve hooks. Eleven keys. 10, then 12. Nobody's drawn attention to it, which is a way of drawing attention to it.", "free": true})
	add("d_bellsmall", 55.6, 12.5, 0, {}, {"id": "bell", "name": "The bell", "y": 0.95, "free": true})
	add("d_register", 57.6, 12.5, -10, {}, {"id": "register", "name": "The register", "y": 0.95, "free": true})
	p.put("couch", 51.2, 14.6, 90, {"c": "b86a3a"}, {"solid": true}); p.put("armchair", 53.0, 16.6, 200, {"c": "4a7a70"}, {"solid": true})
	add("in_rug", 52.7, 14.7, 0, {"w": 3.0, "d": 2.8, "c": "7a2f3a", "c2": "d8b080"}); for q: Array in [["lamp", 50.8, 16.8], ["plant", 61.2, 17.0], ["plant", 61.2, 10.8]]: p.put(q[0], q[1], q[2], 0, {}, {"solid": true})
	add("clock", 57.0, 10.08, 0, {}, {"id": "clock", "name": "The clock", "look": "It's a good clock. It waits till you've finished.", "free": true})
	add("bulb", 54, 14, 0, {"lc": "ffd8a0", "e": 1.7, "r": 7.0}, {"y": 2.3}); add("bulb", 59, 14, 0, {"lc": "ffd8a0", "e": 1.7, "r": 7.0}, {"y": 2.3})
	add("picture", 60.4, 10.08, 0, {}, {"id": "oldpic", "name": "An old photograph", "look": "The motel, 1911. The same doors. The same sign. Eleven people wave from the lot. Behind them the two mesas are... closer together?", "free": true})
	# Room 0
	add("bed", 51.5, 5.6, 0, {"c": "4a90a0"}, {"id": "yourbed", "name": "Your bed"})
	p.put("dresser", 54.8, 4.6, 0, {}, {"id": "mirror", "name": "The mirror", "look": "."}); p.things["mirror"].use = true
	add("in_rug", 53.0, 7.4, 0, {"w": 2.6, "d": 1.8, "c": "3a5a7a", "c2": "e8c8a0"}); add("bulb", 53, 7.4, 0, {"lc": "ffc890", "e": 1.6, "r": 6.0}, {"y": 2.3})
	add("shelf", 53.35, 4.3, 0, {}, {"id": "shelf", "name": "Your shelf"})
	# the laundry
	p.house("laundry", 65, 8, 9, 9, {"lit": true, "c": "e8d0a0", "p": 13, "rc": "9a3a34", "roof": "flat"})
	p.room("laundry", "Laundry", 65, 8, 9, 9, Color("c8c090"), 5, Color("4a9080"), 13)
	p.door(68, 17, 0, {"c": "2a7a72"}); p.window(70, 17, 0, 3)
	for i in 4: p.put("washer", 66.4 + i * 1.3, 8.8, 0, {}, {"id": "washer%d" % i, "name": "Washer %d" % (i + 1), "look": ["It's going around. There's nobody's laundry in it.", "MITTENS ONLY, says a sign in Walt's handwriting. It isn't an instruction. It's a complaint.", "This one's just a window. There's a sea on the other side.", "Out of order. It says so. It says so every eleven minutes."][i]})
	p.put("table", 70.6, 12.6, 0, {}, {"solid": true}); add("laundry", 70.4, 12.6, 0, {}, {"y": 0.75}); add("laundry", 66.4, 14.6, 40); add("d_line", 69.6, 10.4, 0, {}, {"s": 0.45})
	add("ceiling", 69.5, 12.5, 0, {"lc": "f0ffe0", "e": 1.6, "r": 8.0}, {"y": 2.4})
	# the sleep clinic
	p.house("clinic", 77, 9, 10, 8, {"lit": true, "c": "d8e0e0", "p": 9, "rc": "5a7a88", "roof": "flat"})
	p.room("clinic", "Clinic", 77, 9, 10, 8, Color("a8b8b8"), 14, Color("b0c8d0"), 14)
	p.door(80, 17, 0, {"c": "4a7a90"}); p.window(82, 17, 0, 3)
	p.put("bed", 78.6, 10.4, 0, {"c": "8ab0e0"}, {"solid": true}); p.put("monitors", 81.4, 9.8, 0, {}, {"id": "needles", "name": "The machine", "look": "Eight needles, all drawing the same slow hill. She says it isn't plugged into anybody."})
	p.put("desk", 85.0, 10.6, 0, {}, {"solid": true}); p.put("filing", 86.4, 13.4, 270, {}, {"solid": true}); p.put("chair", 84.2, 13.0, 0, {}, {"solid": true}); add("chart", 83.4, 9.1, 0)
	add("ceiling", 82, 13, 0, {"lc": "e0f4ff", "e": 1.7, "r": 8.0}, {"y": 2.4})
	add("sign", 79.0, 18.0, 0, {"t": "SLEEP\nCLINIC", "w": 2.1, "h": 1.25}, {"solid": true})
	# Main Street
	p.house("diner", 57, 25, 15, 11, {"lit": true, "c": "2f8a80", "p": 13, "rc": "c8c0b8", "roof": "flat"})
	p.room("diner", "Diner", 57, 25, 15, 11, Color("e8e0d0"), 5, Color("e0a080"), 13)
	p.door(64, 36, 0, {"c": "c83a3a"}); p.window(58, 36, 0, 5); p.window(66, 36, 0, 5); p.window(72, 28, 1, 6)
	for i in 6: p.put("bar", 60.0 + i * 1.5, 28.4, 0, {}, {"solid": true})
	for i in 6: p.put("stool", 60.0 + i * 1.5, 29.6, 0, {"c": "c83a3a"}, {"solid": true})
	p.put("stove", 60.4, 25.7, 0, {}, {"solid": true}); p.put("fridge", 62.2, 25.7, 0, {}, {"solid": true}); p.put("counter", 65.0, 25.7, 0, {"on": "coffee"}, {"solid": true})
	for i in 3: p.put("booth", 59.4 + i * 3.4, 33.4, 0, {"c": "b83038"}, {"solid": true})
	add("jukebox", 71.0, 26.0, 0, {}, {"id": "jukebox", "name": "The jukebox", "look": "All eleven buttons play the same song. It's a lullaby, sort of. The locals hum it without noticing."})
	add("arcade", 58.0, 30.4, 90, {"t": "AGAIN?", "c": "8a2a5a"}, {"id": "cabinet", "name": "The cabinet", "solid": true}); p.things["cabinet"].use = true; p.things["cabinet"].verb = "Give it a try"
	add("board", 66.8, 25.1, 0, {"t": "DREAMS ALL DAY"}, {"id": "menu", "name": "The menu", "free": true}); p.things["menu"].reach = 4.4; p.things["menu"].use = true
	for q: Array in [[60, 31], [65, 31], [70, 31]]: add("bulb", q[0], q[1], 0, {"lc": "ffd090", "e": 1.8, "r": 7.5}, {"y": 2.3})
	add("neon", 73.4, 36.8, 0, {"t": "DINER", "c": "ff5a7a"}, {"y": 1.4}); add("bulb", 73.4, 38.0, 0, {"lc": "ff6a8a", "e": 2.6, "r": 7.0}, {"y": 2.8})
	for i in 12: _fog.append(add("d_steam", 97.0 + (i % 3) * 1.4, 3.0 + i * 6.6, i * 40, {}, {"y": -1.0, "s": 1.7}))
	p.house("shop", 75, 26, 11, 10, {"lit": true, "c": "b8604a", "p": 2, "rc": "6a4a44", "roof": "flat"})
	p.room("shop", "Gift shop", 75, 26, 11, 10, Color("8a5a3a"), 1, Color("4a9088"), 13)
	p.door(80, 36, 0, {"c": "2a6a5a"}); p.window(76, 36, 0, 3); p.window(82, 36, 0, 3)
	for i in 3: p.put("bigshelf", 77.4 + i * 3.0, 26.8, 0, {}, {"id": "shelf%d" % i, "name": "A shelf", "look": ["Pens, with the motel in them. You tip one up, and a very small bus goes by.", "Mugs. I SLEPT THROUGH YAWNING GAP. There's one that says I DIDN'T, and it's been marked down.", "Pencil toppers, key rings and a bell. The bell says PLEASE DON'T. You can see that people have."][i]})
	p.put("counter", 83.6, 30.4, 90, {}, {"solid": true}); p.put("d_cards", 78.0, 32.0, 20, {}, {"id": "cards", "name": "The postcard rack", "look": "WISH YOU WERE HERE. WISH YOU WERE THERE. I'M NOT SURE WHERE YOU ARE."})
	add("d_globes", 80.4, 30.0, 0, {}, {"id": "globes", "name": "Snow globes", "look": "Each one's got the motel in it. In one of them there's somebody looking at a snow globe."})
	add("bulb", 80, 31, 0, {"lc": "ffdca0", "e": 1.8, "r": 8.0}, {"y": 2.3})
	add("sign", 85.2, 37.0, 0, {"t": "GIFTS"}, {"solid": true}) # clear of the door
	# outside
	add("d_sign", 34.0, 34.4, 14, {"top": "star", "a": "e8483a", "b": "8affd8"}, {"id": "sign", "name": "The sign", "look": "VIVID DREAMS. CHECKOUT AT 11. It's got nothing to say about whether there's any room."})
	p.put("pool", 29.0, 24.0, 0, {"w": 9.0, "d": 5.0}, {"id": "pool", "name": "The pool", "look": "The water's a bit higher than a minute ago. Now it's a bit lower."})
	for i in 4: p.put("lawnchair", 25.6 + i * 2.2, 28.2, 180, {}, {"solid": true})
	for q: Array in [[17.0, 30.0, 90, "e86a5a", "Arizona plates. There's a map on the dash, folded so that this town's on the outside."], [17.0, 33.2, 90, "e8d8a0", "There's a pillow belted into the back seat."], [41.0, 20.4, 0, "5aa0b8", "The bags are still on the roof. They'd only stopped to ask the way."], [41.0, 25.0, 0, "c8a0d8", "It's been here longer than the lines have. They painted one around it."]]:
		p.put("car", q[0], q[1], q[2], {"c": q[3]}, {"id": "car%d" % int(q[0] + q[1]), "name": "A parked car", "look": q[4]})
	add("vending", 46.4, 13.6, 0, {}, {"id": "vending", "name": "Vending machine", "look": "A1 to A9: chips. B1 to B9: the feeling you've left the stove on."}); add("icebox", 41.1, 13.6, 0, {}, {"id": "icebox", "name": "The ice machine", "free": true, "look": "ICE. It hums when nobody's about. It thinks that nobody's about."})
	p.put("lawnchair", CHAIR.x, CHAIR.z, 0, {}, {"id": "calschair", "name": "A folding chair", "solid": true, "look": "It's a nice chair. It's got somebody's shape in it."}) # Cal's, since June. And nothing on the wall between 10 and 12
	p.put("busstop", 8.0, 45.8, 180, {}, {"id": "busstop", "name": "Bus stop", "look": "Every bus says YAWNING GAP on the front. Coming and going."})
	p.put("d_stand", 44.0, 46.4, 180, {}, {"solid": true}); p.put("d_pillow", 37.0, 48.0, 180, {}, {"id": "bigpillow", "name": "World's largest pillow", "look": "WORLD'S LARGEST PILLOW, it says. Somebody has written \"known\" in between, very small."})
	add("sign", 86.0, 46.0, 0, {"t": "RANGER", "w": 2.0, "h": 0.75}, {"solid": true}); p.put("d_bench", 87.6, 47.4, 200, {}, {"solid": true}); add("binoculars", 91.0, 33.0, 90, {}, {"id": "look", "name": "The binoculars", "look": "Ten cents. The mesas, close to. There's a goat up there. He looks as if he knows something."})
	for i in 33:
		if absf(1.5 + i * 2.4 - 41) > 3.4: _rails.append(p.put("rail", 92.2, 1.5 + i * 2.4, 90))
	for i in 3: p.put("crate", 91.6, 39.0 + i * 1.9, 0, {}, {"solid": true})
	add("bigsign", 88.6, 36.6, 30, {"t": "THE GAP\nMIND IT", "w": 2.3, "h": 1.2}, {"id": "gapsign", "name": "The sign", "look": "THE GAP. MIND IT. Under that: 1 MILE WIDE. ? DEEP. And in pencil: \"warm air comes up at night\"."})
	for q: Array in [[15.8, 24.6], [47.4, 17.2], [22.0, 36.6], [50.0, 24.0], [56.0, 37.2], [76.6, 37.2], [88.0, 26.0], [74.4, 18.8], [30.0, 45.6], [66.0, 45.6]]: p.put("lamppost", q[0], q[1], 0, {}, {"solid": true})
	if not s.fixup.did("garden"):
		for q: Array in [[53.0, 19.4], [57.6, 19.2], [59.6, 19.2]]: add("flowerbed", q[0], q[1])
	add("newsbox", 49.4, 19.4, 0, {}, {"id": "news", "name": "The Yawner"}); p.things["news"].use = true
	p.put("bench", 70.0, 37.2, 0, {}, {"solid": true}); add("mailbox", 49.2, 37.0, 0, {}, {"id": "post", "name": "The mailbox", "solid": true}); p.things["post"].use = true
	# somebody else's sleep, coming out from under the doors
	add("d_moon", 9.4, 25.0, 20, {}, {"y": 2.9}); add("d_whale", 33.0, 9.4, 12, {}, {"y": 5.4})
	add("d_vine", 20.5, 13.15, 0); add("d_vine", 21.9, 13.15, 0)
	add("d_bubbles", 33.6, 13.4, 0); add("d_card", 48.9, 15.8, 20, {"c": "ff9a4a", "y": 1.0, "s": 0.8, "g": 0.3, "hang": false})
	add("bed", 31.0, 24.4, 60, {"c": "e8909a"}, {"y": -0.02, "s": 1.1})
	# far off
	for q: Array in [[6, -9, 2.0], [40, -16, 2.6], [74, -10, 2.0], [-15, 22, 2.4]]: add("d_mesa", q[0], q[1], q[0] * 20, {}, {"s": q[2]})
	for q: Array in [[14, 3], [18.5, 4.4], [31, 3.4], [37, 2.6], [46, 3], [64, 4], [76, 5], [89, 6], [2, 14], [3, 21], [2, 28], [4, 34], [90, 22], [48.6, 30], [90.6, 59], [82, 59.4], [54, 58]] + [[4, 56], [24, 54], [12, 53]]: add("pine", q[0], q[1], q[0] * 40, {"n": int(q[0]) % 3}, {"s": 1.0 + fmod(q[0], 5.0) * 0.12, "solid": true})
	for q: Array in [[47.6, 28.0], [6.0, 36.4], [90.0, 12.0], [52.2, 55.6], [83.4, 46.8]]: add("rock", q[0], q[1], q[0] * 33, {}, {"solid": true})
	p.spots = {"in": Vector3(11, 0, 42), "lot": Vector3(35, 0, 32), "lobby": Vector3(54.5, 0, 15), "bed": Vector3(52.8, 0, 6.4), "diner": Vector3(64.5, 0, 34.6), "street": Vector3(56, 0, 40), "edge": Vector3(88, 0, 33)}
	for n: int in numbers + [1, 2, 3, 4]: p.spots["door%d" % n] = outside(n)
	if s.past("light"): s.later.hang_moon()
	if G.did("fifteen"): # there's two of them now, and they're next to each other
		add("d_mesa", 56, -13, 70, {}, {"s": 2.0})
		add("d_mesa", 90, -13, 20, {}, {"s": 2.0})
		var hat := add("d_hillhat", 74, -10, 30, {}, {"s": 0.8, "free": true})
		hat.position.y = 11.0
		hat.rotation.z = -0.12
		var goat := add("hw_goat", 74.0, -9.4, 60, {}, {"s": 1.7, "free": true})
		goat.position.y = 14.1
	s.hem.build(p)
	s.fixup.build(p)
	s.manner.build(p)
	s.nods.build(p)
	s.calls.build(p)
	s.strays.dress()
	_lost()
	s.rounds.season.shelf(p)
	s.rounds.again.wall(p)
	StreetProps.lay(self)
	RoomProps.lay(self)
	p.finish()
	p.add_child(Breeze.new(g, p))
	return p


var _under := {} # the light under each door

## Something on a wall that's only there some of the time. The building puts everything back up when you leave it, but not that.
func _hung(n: Variant, on: bool) -> void:
	if not is_instance_valid(n): return
	n.visible = on
	if on: n.remove_meta("off")
	else: n.set_meta("off", true)


var _cards := [] # what's hung on their knobs: [which room, what's to be heard at the door when it's up, the card]


func _room(n: int, x: int, z: int, dir: int) -> void:
	p.door(x, z, dir, {"c": s.fixup.door_colour(), "lock": "shut", "id": "door%d" % n, "name": "Room %d" % n, "look": Doors.at(s, n)[0]})
	p.window(x + 2 if dir == 0 else x, z if dir == 0 else z + 2, dir, 2)
	var along := 1.35 if dir == 0 else -0.3
	add("d_num", x + along if dir == 0 else x + 0.07, z + 0.07 if dir == 0 else z + along, 0 if dir == 0 else 90, {"n": n})
	var c: String = {5: "ffb04a", 7: "8aff5a", 2: "8a9aff", 9: "ff7a5a", 3: "ff70d0", 12: "ffe070", 6: "d8b0ff", 4: "40c8ff", 1: "ffd0e0"}.get(n, "")
	for q: Array in Doors.IN.get(n, []):
		for i in 2:
			var words: String = Doors.CARDS.get(q[0], ["", ""])[i]
			if words != "": _cards.append([n, [Doors.BEFORE, Doors.SINCE][i][q[0]], add("hw_doorcard", x + 0.78 if dir == 0 else x + 0.12, z + 0.12 if dir == 0 else z + 0.78, 0 if dir == 0 else 90, {"words": words, "n": n}, {"free": true, "y": 0.36})])
	if c != "": _under[n] = add("d_leak", x + 0.5 if dir == 0 else x + 0.1, z + 0.1 if dir == 0 else z + 0.5, 0 if dir == 0 else 90, {"c": c})


# ---------------------------------------------------------------- lost, and found

const WHERE := {"denture": [33.6, 28.6], "slipper": [47.4, 25.6], "hearing": [90.2, 24.0], "glasses": [73.4, 23.0], "mitten": [73.0, 15.8], "camera": [34.0, 51.0]}


const SINCE := {"slipper": 1, "glasses": 2, "denture": 3, "hearing": 4, "mitten": 5, "camera": 6} # they aren't all lost on the one day


func _lost() -> void:
	for id: String in WHERE:
		if G.has(id) or G.did("back_" + id) or G.day < SINCE[id] or p.things.has("lost_" + id): continue
		add("d_lost", WHERE[id][0], WHERE[id][1], 30, {"n": WHERE.keys().find(id)}, {"id": "lost_" + id, "name": Keeps.called(id), "look": ".", "free": true})


const PLACES := [["The lobby", Vector2(56, 11)], ["Rooms 1 to 4", Vector2(9.5, 23)], ["Rooms 5 to 12", Vector2(29.5, 10)], ["The laundry", Vector2(69.5, 12.5)],
	["The clinic", Vector2(82, 13)], ["The diner", Vector2(64.5, 30.5)], ["The gift shop", Vector2(80.5, 31)], ["The pool", Vector2(29, 24)],
	["Bus stop", Vector2(9, 46.5)], ["The edge", Vector2(91, 33)], ["Hem Street", Vector2(66, 72)]]


## What's written on the map, and where.
func names() -> Array: return PLACES + s.rounds.loose.names()


## Who to go to with what's been found.
func errands() -> Array: return jobs().map(func(q: Dictionary) -> String: return q.at)


var _asked := -1
var _errands: Array = []

## The same, for what wants to know every frame. It's only gone through once in each.
func errands_now() -> Array:
	if _asked != Engine.get_process_frames():
		_asked = Engine.get_process_frames()
		_errands = errands()
	return _errands


## Everything that could be done that isn't the story. "at" is who it's for, and "goal" is what goes in the corner if it's picked in the notes.
func jobs() -> Array:
	var out := []
	for id: String in Keeps.LOST:
		if G.has(id): out.append({"id": id, "at": "@" + Keeps.LOST[id][0], "goal": "Give back to %s: %s" % [Keeps.LOST[id][0], Keeps.called(id).to_lower()]})
	var socks := Keeps.SOCKS.filter(func(k: String) -> bool: return G.has(k)).size()
	if socks > 0 and not s.rounds.day.on(): out.append({"id": "socks", "at": "@Doris", "goal": "Take Doris %s" % ("an odd sock" if socks == 1 else "%d odd socks" % socks)})
	if s.fixup.first() and not G.did("walt_first"): out.append({"id": "first", "at": "@Walt", "goal": "See Walt about the sign"})
	if not s.strays.letters().is_empty(): out.append({"id": "post", "at": "post", "goal": "Read your letter from %s" % s.dreams[s.strays.letters()[0]].own})
	out += s.calls.jobs()
	if not s.strays.undecided().is_empty(): out.append({"id": "box", "at": "leftbox", "goal": "Look in Otis's box of things left on pillows"})
	out += s.favors.jobs()
	for id: String in s.rounds.trouble.errand(): out.append({"id": "trouble", "at": id, "goal": s.rounds.trouble.notes()[0][0]})
	for id: String in s.rounds.unlike.errand(): out.append({"id": "unlike", "at": id, "goal": s.rounds.unlike.notes()[0][0]})
	for id: String in s.nights.errand(): out.append({"id": "night", "at": id, "goal": s.nights.notes()[0][0]})
	return out


## Where each of the places is, for saying what's by what: [its name, how much of the town it takes up].
const GROUND := [["the lobby", Rect2(50, 4, 12, 14)], ["Rooms 1 to 4", Rect2(6, 13, 7, 20)], ["Rooms 5 to 12", Rect2(12, 7, 35, 7)], ["the laundry", Rect2(65, 8, 9, 9)], ["the clinic", Rect2(77, 9, 10, 8)], ["the diner", Rect2(57, 25, 15, 11)],
	["the gift shop", Rect2(75, 26, 11, 10)], ["the pool", Rect2(24, 22, 10, 6)], ["the bus stop", Rect2(7, 44, 3, 3)], ["the edge", Rect2(90, 4, 3, 40)], ["the big pillow", Rect2(35, 46, 4, 4)], ["the cabins", Rect2(53, 47, 29, 7)],
	["Walt's house", Rect2(5, 61, 8, 7)], ["Doris's house", Rect2(14, 61, 9, 7)], ["Gil's house", Rect2(24, 61, 8, 7)], ["No. 4", Rect2(33, 61, 8, 7)], ["the swings", Rect2(41, 62, 5, 5)], ["No. 5", Rect2(54, 61, 8, 7)], ["Kit's house", Rect2(63, 61, 8, 7)],
	["Maureen's house", Rect2(72, 61, 9, 7)], ["No. 8", Rect2(82, 61, 8, 7)], ["the fire station", Rect2(84, 52, 7, 6)], ["Hem Street", Rect2(0, 69, 93, 11)]]


## The nearest place with a name.
func whereabouts(id: String) -> String:
	return near_to(p.things[id].at) if G.place == "town" and p != null and p.things.has(id) else ""


func near_to(at: Vector3) -> String:
	var best := ""
	var far := INF
	for q: Array in GROUND:
		var r: Rect2 = q[1]
		var d := Vector2(at.x, at.z).distance_to(Vector2(at.x, at.z).clamp(r.position, r.end))
		if d < far:
			far = d
			best = q[0]
	return best


## The same, as an address: "In the diner", "By the pool".
func address(at: Vector3) -> String:
	var near := near_to(at)
	var r := p.room_at[clampi(int(at.z), 0, p.d - 1) * p.w + clampi(int(at.x), 0, p.w - 1)]
	return ("Out by " if near == "the edge" else "On " if near == "Hem Street" else "At " if near.begins_with("No.") else "By " if r < 0 else "In ") + near


func address_of(id: String) -> String:
	if G.place != "town" or p == null or not p.things.has(id): return ""
	return near_to(p.things[id].at) if id.begins_with("door") and not s.cabins.DOORS.has(id) else address(p.things[id].at)


## How far it is on foot, and which way: "40 steps east".
func way_to(at: Vector3) -> String:
	var me := g.you.position * Vector3(1, 0, 1)
	var to := at * Vector3(1, 0, 1)
	if me.distance_to(to) < 3.0: return "Right here"
	var far := 0.0
	var was := me
	for q: Vector3 in p.path(me, to) + PackedVector3Array([to]):
		far += was.distance_to(q * Vector3(1, 0, 1))
		was = q * Vector3(1, 0, 1)
	var points := ["east", "southeast", "south", "southwest", "west", "northwest", "north", "northeast"]
	return "%d steps %s" % [maxi(5, roundi(far * 1.4 / 5.0) * 5), points[posmod(roundi(atan2(to.z - me.z, to.x - me.x) / (PI / 4)), 8)]]


## Everywhere on the map there's something to do: where, what, whose it is, what it is to the arrow, and whether that's what the arrow's on.
func marks() -> Array:
	var out := []
	var f := s.follow()
	var goal: String = s.now.get("goal", "")
	var story := []
	if goal != "" and s.rounds.day.rule() != "lost": # it's no good asking the map, that day
		for id: String in s.targets(s.now): if not s.now.get("hide", false) and s.wants(id) and p.things.has(id): story.append([id, p.things[id].at])
		if story.is_empty() and s.now.has("arrow"):
			var to: Variant = s.now.arrow.call()
			if to != null: story.append(["", to])
	for q: Array in story: out.append({"at": q[1], "goal": goal, "name": _short(q[0]), "id": "story", "on": f.is_empty(), "thing": q[0]})
	if not s.rounds.bell.on:
		for q: Dictionary in jobs(): if p.things.has(q.at): out.append({"at": p.things[q.at].at, "goal": q.goal, "name": _short(q.at), "id": q.id, "on": q.id == f.get("id", ""), "thing": q.at})
		var said := {}
		for q: Array in s.between.notes(): if q.size() == 3: said[q[2].trim_prefix("at:")] = q[0]
		for id: String in s.between.errands() + (s.cabins.doors() if s.fixup.quiet() else []): if p.things.has(id): out.append({"at": p.things[id].at, "goal": said.get(id, "Look in on " + _short(id)), "name": _short(id), "id": "", "on": false, "thing": id})
	for q: Dictionary in out: q["far"] = q.at.distance_to(g.you.position)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.on if a.on != b.on else a.far < b.far) # what the arrow's on, and then whatever's nearest
	return out


func _short(id: String) -> String: return "" if not p.things.has(id) else String(p.things[id].name)


## All there is to know, sorted: [what it says, whether it's done, and what it is to the arrow, if the arrow can go there]. The ones with a
## fourth thing are the headings.
func notes() -> Array:
	var now_ := []
	var folk := []
	var find := []
	var far := []
	var sort := func(l: Array, open_: Array) -> void: # what's still to do goes under its heading, and what's been done goes with the rest of it
		for q: Array in l: (far if q[1] else open_).append(q)
	if s.now.get("goal", "") != "": now_.append([s.now.goal, false, "story"])
	for q: Dictionary in jobs():
		if q.id in ["trouble", "night", "unlike"]: continue
		(now_ if q.id in ["post", "box", "first", "call"] else folk).append([q.goal, false, q.id])
	sort.call(s.favors.notes() + s.nights.notes() + s.rounds.trouble.notes() + s.rounds.unlike.notes() + s.rounds.loose.notes(), now_)
	for q: Array in s.today.rows(false): if q[1] or not String(s.now.get("goal", "")).ends_with(q[0]): now_.append(q) # that one's at the top already
	if G.did("ate_%d" % (G.day + int(G.flags.get("rested", 0)))): now_.append(["Had breakfast at the diner", true])
	elif s.today.hired(): now_.append(["Eat at the diner. They say it changes your dreams", false, "at:menu"])
	# people
	if s.regulars.expecting() != "": folk.append([s.regulars.expecting(), false])
	sort.call(s.between.notes() + s.calls.notes(), folk)
	for id: String in Keeps.LOST:
		if G.did("back_" + id): folk.append(["Gave back: " + Keeps.called(id).to_lower() + ", to " + Keeps.LOST[id][0], true])
	if G.day > 3:
		folk.append(["Walt's list of what needs mending", s.fixup.many() == Fixup.JOBS.size(), "at:works"])
		if not G.flags.has("manner") and not G.did("saw_catalogue"): folk.append(["There's a catalog on the lobby desk, for doing up the motel", false, "at:catalogue"])
		folk.append(["Kit does up carts, for tips", s.week.sold_out(), "at:@Kit"])
	# things to find
	var soaps := Keeps.SOAPS.filter(func(k: String) -> bool: return G.has(k)).size()
	find.append(["Kinds of soap, in dreams: %d of 6%s" % [soaps, ". There's a postcard for the set" if soaps < 6 and not Keeps.CARDS.all(func(k: String) -> bool: return G.has(k)) else ""], soaps == 6])
	if G.day > 3:
		var socks := Keeps.SOCKS.filter(func(k: String) -> bool: return G.has(k) or G.did("back_" + k)).size()
		find.append(["Odd socks, for Doris: %d of %d" % [socks, Keeps.SOCKS.size()], socks == Keeps.SOCKS.size()])
	var cards := Keeps.CARDS.filter(func(k: String) -> bool: return G.has(k)).size()
	find.append(["Postcards: %d of 12" % cards, cards == 12])
	find += s.rounds.season.notes() + s.rounds.again.notes() + s.cats.notes() + s.odds.notes() + s.dusk.notes() + s.window.notes() + s.cans.notes()
	if G.flags.has("pairs"): find.append(["Dreams that have met: %d of %d" % [s.rounds.mash.seen(), s.rounds.mash.all()], false])
	# and what's behind you
	if s.rounds.made_up() > 0: far.append(["Beds made on the rounds: %d" % s.rounds.made_up(), true])
	far += s.manner.notes() + s.favors.past()
	for q: Array in [[Strays.KEEP, "Left on pillows, and kept: %d"], [Strays.BACK, "Left on pillows, and given back: %d"], [Strays.LOOSE, "Left on pillows, and set loose: %d"]]:
		if s.strays.count(q[0]) > 0: far.append([q[1] % s.strays.count(q[0]), true])
	far += After.so_far(s) + s.days.hallway.notes()
	var out := []
	for q: Array in [["Today", now_], ["People", folk], ["Things to find", find], ["So far", far]]:
		if not q[1].is_empty(): out += [[q[0], false, "", true]] + q[1]
	return out


# ---------------------------------------------------------------- everybody, and where they are

const CHAIR := Vector3(36.9, 0, 14.8)
## [x, z, which way, how]. By the time of day: morning, afternoon, evening.
const SPOTS := {
	"Maureen": {"am": [56.8, 11.4, 0], "pm": [48.8, 21.0, 60], "eve": [56.8, 11.4, 0]}, "Otis": {"eve": [58.2, 11.4, 0], "pm": [59.8, 21.4, 30, "bored"]},
	"Nell": {"am": [60.4, 14.6, 270], "pm": [58.2, 11.4, 0]}, "Walt": {"am": [39.4, 15.2, 200], "pm": [70.8, 15.2, 200], "eve": [70.8, 15.2, 200]},
	"Bev": {"am": [63.6, 27.0, 0], "pm": [63.6, 27.0, 0], "eve": [63.6, 27.0, 0]}, "Mae": {"am": [61.2, 27.0, 0], "pm": [68.4, 27.0, 0], "eve": [61.2, 27.0, 0]},
	"Kit": {"am": [84.8, 30.4, 270], "pm": [84.8, 30.4, 270], "eve": [84.8, 30.4, 270]}, "Gil": {"am": [46.3, 46.0, 50], "pm": [46.3, 46.0, 50], "eve": [46.3, 46.0, 50]},
	"Dr. Lindqvist": {"am": [83.0, 12.4, 0], "pm": [83.4, 19.4, 40], "eve": [83.0, 12.4, 0]}, "Lou": {"am": [88.8, 45.8, 20], "pm": [88.8, 45.8, 20], "eve": [90.4, 30.0, 90]},
	"Doris": {"am": [70.6, 14.0, 0], "pm": [68.2, 10.8, 0], "eve": [70.6, 14.0, 0]}, "Pim": {"am": [48.4, 20.4, 20], "pm": [66.8, 38.6, 0], "eve": [51.0, 39.6, 30]},
	"Mavis": {"am": [14.2, 28.2, 90], "pm": [58.6, 32.4, 0, "sit"], "eve": [14.2, 28.2, 90]}, "Leon": {"am": [22.6, 22.2, 60], "pm": [22.6, 22.2, 60], "eve": [34.8, 23.0, 270]}, "Flo": {"am": [50.6, 41.0, 40], "pm": [89.6, 28.6, 90], "eve": [46.8, 34.0, 40]},
	"Aldo": {"am": [27.8, 29.6, 0], "pm": [27.8, 29.6, 0], "eve": [38.0, 16.0, 0]}, "June": {"am": [72.8, 38.6, 20], "pm": [76.2, 38.2, 0], "eve": [40.0, 15.0, 20]}, "Cal": {"am": [36.9, 14.8, 0, "asleep"], "pm": [36.9, 14.8, 0, "asleep"], "eve": [36.9, 14.8, 0, "asleep"]},
	"Reggie": {"am": [33.8, 17.0, 20], "pm": [70.2, 30.8, 180], "eve": [52.0, 16.0, 60]}, "Vera": {"am": [51.45, 14.2, 90, "sit"], "pm": [49.4, 33.4, 0], "eve": [16.0, 16.6, 40]}, "Dotty": {"am": [21.0, 14.8, 0], "pm": [31.4, 29.6, 0], "eve": [21.0, 14.8, 0]},
	"Imani": {"am": [66.6, 31.0, 180], "pm": [79.0, 34.0, 200], "eve": [66.6, 31.0, 180]}, "Sol": {"am": [39.0, 46.0, 0], "pm": [48.0, 50.0, 20], "eve": [84.6, 40.6, 0]}, "Burt": {"am": [28.6, 14.8, 0], "pm": [50.4, 21.6, 20], "eve": [28.6, 14.8, 0]}}


func part() -> String:
	var h := s.rounds.trouble.hour()
	return "am" if h < 12.0 else "pm" if h < 18.5 else "eve"


## It's only there when Harlan is: the first day, and whenever he's back for the pancakes. It comes and goes while you're asleep.
func truck(there: bool) -> void:
	if there == p.things.has("truck"): return
	if there: p.put("d_truck", 40.6, 30.6, 0, {}, {"id": "truck", "name": "A big truck", "look": "HARLAN'S HAULING. Under that: IF YOU CAN READ THIS I'M ASLEEP."})
	else: p.remove("truck")
	if there and p.grid.region.size.x > 0: p._mark_paths()


## Gerald's, in the diner. It's out on loan from when you've asked for a big glass till Room 11's finished with it.
func tank(there: bool) -> void:
	if there == p.things.has("gerald"): return
	if there: p.put("fishtank", 67.3, 25.6, 0, {}, {"id": "gerald", "name": "Gerald", "look": "He's a goldfish. He goes to the end, and he looks at you, and he goes back to tell somebody."})
	else: p.remove("gerald")
	if there and p.grid.region.size.x > 0: p._mark_paths()


## The desk in the lobby, the counter in the diner and Kit's: who's behind it, and how far off the other side is.
const COUNTERS := [[Rect2(55.4, 10.4, 5.0, 1.8), Vector3(0, 0, 1.9)], [Rect2(59.0, 26.0, 10.4, 2.0), Vector3(0, 0, 3.3)], [Rect2(84.2, 29.2, 1.4, 2.6), Vector3(-2.05, 0, 0)]]


## You talk to somebody over a counter from your own side of it. Zero, if they aren't behind one.
static func across(at: Vector3) -> Vector3:
	for q: Array in COUNTERS:
		if (q[0] as Rect2).has_point(Vector2(at.x, at.z)): return q[1]
	return Vector3.ZERO


## Kit's put a chair out by the door for the last day, and it's never gone back in.
func _please_sit() -> void:
	var out := G.day >= 14
	var there := is_instance_valid(_chair) and p.is_ancestor_of(_chair) # and not in the town that was here before
	if out == there: return
	if out: _chair = add("lawnchair", 82.3, 35.0, 200, {}, {"solid": true})
	else: # somebody's gone back to an earlier save
		p.add_thing("gone", _chair, "")
		p.remove("gone")
		_chair = null
	p._mark_paths()


var _chair: Node3D


## Puts everybody where they'd be by now.
func settle(walked := false) -> void: # `walked`: whoever you can see walks to wherever it is
	if p == null or not is_instance_valid(p): return
	tank(not s.past("glass") or s.past("hall4"))
	truck(G.day == 1 or G.day >= Days.DONE and G.flags.get("rooms", []).any(func(q: Dictionary) -> bool: return q.key == "breakfast"))
	s.cabins.settle()
	s.nights.dress()
	s.cans.settle()
	s.odds.settle()
	s.dusk.settle()
	s.window.settle()
	_please_sit()
	var k := "%d%s%s" % [G.day + int(G.flags.get("rested", 0)), part(), G.step_id]
	if k == _part and p.folk.size() > 0: return
	_part = k
	company.settle()
	var was := strolls.before() if walked else {}
	if not walked: strolls.stop()
	for n: int in Doors.IN:
		var q := Doors.at(s, n)
		p.things["door%d" % n].look = q[0]
		if _under.has(n): _hung(_under[n], q[1])
		for c: Array in _cards: if c[0] == n: _hung(c[2], c[1] == q[0])
	_lost()
	for id: String in Signs.ALL: if p.things.has(id) and Signs.at(id) != "": p.things[id].look = Signs.at(id)
	s.strays.settle()
	for r: Node3D in _rails: r.visible = not s.past("lou") # Lou took it down
	var extra: Dictionary = s.days.guests()
	s.between.guests(extra)
	s.nods.guests(extra)
	s.calls.guests(extra)
	s.rounds.loose.guests(extra)
	s.nights.guests(extra)
	s.rounds.doorstep.guests(extra)
	s.favors.guests(extra)
	s.hem.guests(extra)
	s.rounds.loose.dress()
	s.favors.dress()
	var l := SPOTS
	for who: String in p.folk.keys():
		if not (l.has(who) and l[who].has(part())) and not extra.has(who): _gone(who, walked)
	for who: String in l:
		if not extra.has(who) and l[who].has(part()): _stand(who, l[who][part()])
	for who: String in extra:
		if Cast.THINGS.has(who):
			p.remove("@" + who)
			if not extra[who].is_empty():
				var at := Vector3(extra[who][0], 0, extra[who][1])
				if g.place == p and g.you and g.you.position.distance_to(at) < 1.1: at = p.nearest_free(g.you.position + (Vector3(1.5, 0, 0.6) if at.x >= g.you.position.x else Vector3(-1.5, 0, 0.6))) # not on top of you
				add(Cast.THINGS[who][0], at.x, at.z, extra[who][2], {}, {"id": "@" + who, "name": who, "free": true, "s": extra[who][3] if extra[who].size() > 3 else 1.0})
		elif extra[who].is_empty(): _gone(who, walked)
		else: _stand(who, extra[who])
	for who: String in extra: _room_for(who)
	_up()
	s.between.mark()
	s.hem.settle()
	s.nods.settle()
	s.sitting.settle(p)
	s.cats.settle()
	strolls.after(was)


func _gone(who: String, walked: bool) -> void:
	if walked: strolls.leave(who)
	else: p.drop(who)


## Whoever's turned up where somebody already was takes a step or two along.
func _room_for(who: String) -> void:
	var f: Person = p.folk.get(who)
	if f == null or f.pose != "stand": return
	var free := func(at: Vector3) -> bool: return p.folk.values().all(func(q: Person) -> bool: return q == f or q.position.distance_to(at) > 0.95)
	var from := f.position
	for i in 24:
		if free.call(f.position): return
		f.position = p.nearest_free(from + Vector3.RIGHT.rotated(Vector3.UP, i * 0.785) * (1.0 + i / 8 * 0.6))
	f.position = from


## Who's up on something, by the step: [who, what, how high].
const UP := {"four": ["Otis", "chair", 0.47], "song": ["Walt", "d_ladder", 1.2], "board": ["Walt", "d_ladder", 1.2], "list9": ["Otis", "d_ladder", 0.9]}

func _up() -> void:
	p.remove("upon")
	var q: Array = UP.get(G.step_id, [])
	if q.is_empty() or not p.folk.has(q[0]): return
	var f: Person = p.folk[q[0]]
	if f.has_meta("going"): return
	var turn := rad_to_deg(f.rotation.y)
	var ladder: bool = q[1] == "d_ladder"
	add(q[1], f.position.x, f.position.z, turn + (180.0 if ladder else 0.0), {}, {"id": "upon", "name": "The ladder" if ladder else "The chair", "free": true, "s": 0.5 if ladder else 1.0, "look": "It's got somebody on it."})
	f.position.y = p.floor_at(f.position) + q[2]


func get_down(who: String) -> void:
	if p == null or not p.folk.has(who): return
	var f: Person = p.folk[who]
	f.position = p.nearest_free(f.position * Vector3(1, 0, 1) + f.facing() * 0.8)
	f.position.y = p.floor_at(f.position)


func stand(who: String, q: Array) -> void: _stand(who, q)


func _stand(who: String, q: Array) -> void:
	var f: Person = p.folk.get(who)
	var pose: String = q[3] if q.size() > 3 else "stand"
	if f and f.has_meta("going"): return # on the way there now
	if f == null: f = p.person(who, q[0], q[1], q[2], pose)
	f.position = p.nearest_free(Vector3(q[0], 0, q[1])) if pose == "stand" else Vector3(q[0], 0, q[1])
	f.turn(deg_to_rad(q[2]), true)
	f.pose = pose
	f.seat = 0.3 if pose == "asleep" and f.position.distance_to(CHAIR) < 0.3 else 0.0


## The first odd thing anybody could see, if anybody looked. It's on the way from one room to the next.
func _inch() -> void:
	G.flags["inch"] = true
	var was := (sin(_breath * TAU / 22.0) + 1.0) / 2.0
	var tw := g.create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(k: float) -> void: swell = k, was, 1.0, 1.4)
	tw.tween_method(func(k: float) -> void: swell = k, 1.0, 0.0, 2.2)
	tw.tween_callback(func() -> void:
		_breath = -5.5
		swell = -1.0)
	g.bark("The pool goes up an inch. It goes down an inch. Nobody looks.", p.things["pool"].node, 1.6)


func tick(dt: float) -> void:
	_breath += dt
	if p and is_instance_valid(p) and g.place == p:
		strolls.tick(dt)
		s.favors.tick(dt)
	if G.step_id == "room7" and g.busy == 0 and not G.flags.has("inch") and not G.did("pool_inch") and p and g.place == p and g.you.position.distance_to(Vector3(31, 0, 26)) < 8.0: _inch()
	if p and p.things.has("pool"): # it goes up and down. Pools don't
		var n: Node3D = p.things["pool"].node
		var up := sin(_breath * TAU / 22.0)
		if swell >= 0.0: up = swell * 2.0 - 1.0
		n.position.y = up * 0.05 if swell < 0.0 else up * 0.16
		for f: Node3D in _fog: f.position.y = -11.0 + up * (1.6 if swell < 0.0 else 5.0)


# ---------------------------------------------------------------- using things

func use(id: String) -> bool:
	if G.place == "hall": return false
	if not id.begins_with("@") and await s.favors.use(id) or await s.fixup.use(id) or await s.cabins.use(id) or await s.regulars.use(id) or await s.manner.use(id) or await s.calls.use(id) or await s.cans.use(id) or await s.odds.use(id) or await s.dusk.use(id) or await s.window.use(id) or await s.hem.use(id): return true
	if id.begins_with("lost_"):
		var k := id.trim_prefix("lost_")
		p.remove(id)
		g.give(k)
		await g.talk(["%s. That's somebody's. (Whose is in your notes, and on the map.)" % Keeps.called(k)])
		return true
	if id.begins_with("@"):
		await chat(id.substr(1))
		return true
	if await s.strays.use(id): return true
	match id:
		"mirror":
			await mirror()
			return true
		"menu":
			await breakfast()
			return true
		"cabinet":
			await Cabinet.use(g)
			return true
		"news":
			var l := s.rounds.loose.news()
			if l.is_empty(): l = s.favors.news()
			if l.is_empty(): l = Hunch.news()
			if not s.nights.news().is_empty(): l = s.nights.news()
			await g.talk((l if not l.is_empty() else s.days.news()) + s.favors.small_ads())
			return true
		"shelf":
			var l := G.keeps.filter(func(k: String) -> bool: return k in ["egg", "pear", "moth", "ticket", "storm", "lily"] or k.begins_with("globe_"))
			await g.talk(["An empty shelf. It looks hopeful." if l.is_empty() else "On your shelf: %s." % ", ".join(l.map(func(k: String) -> String: return Keeps.called(k).to_lower()))])
			for key: String in s.strays.shelf(): await g.talk([Strays.ALL[key].shelf])
			return true
		"yourbed":
			for q: String in ["f_corners", "f_mint"]: if p.things.has(q) and await s.favors.use(q): return true # that's what you came for
			if G.step_id == "rest":
				await s.rounds.to_bed()
				return true
			if G.step_id.begins_with("o_"):
				if await g.ask("You", "You're in the middle of something.", ["Best get on with it.", "Leave it. It'll keep, or it won't."], 0) == 1: await s.rounds.leave_off()
				return true
			await g.talk(["Not yet. The sheets are cold, and there's things to do."])
			return true
		"look": # what there is to see from there. On the last two days there's something in the way
			if not G.day in [14, 15]: await g.play(Dime.new({"far": true, "still": G.day < 4}))
			return false
		"bell":
			Sound.play("ding")
			s.neighbors.saw("bell")
			await g.talk(["Ding.", ["The Cart", "(squeak)"]] if g.cart.visible else ["Ding. Somewhere a long way under the floor, something turns over."])
			return true
		"register":
			await g.talk(s.days.register())
			return true
	return false


func mirror() -> void:
	var m := Maker.new({"pick": G.flags.get("made", {}), "called": G.called})
	var was := str(G.flags.get("made", {}))
	await g.play(m)
	if was != "{}" and str(G.flags.get("made", {})) != was: s.neighbors.saw("look")
	g.dress()
	G.save()


const MENU := [["Pie, all of it", "pie", "You feel bigger. You feel like you'd have to duck."], ["The small soup", "soup", "The spoon seems to be getting heavier. Or you're getting lighter."], ["Toast, urgent", "toast", "Your feet would like to get going."], ["Just coffee", "coffee", "It's coffee. It's really good coffee."]]


func breakfast() -> void:
	if G.did("ate_%d" % (G.day + int(G.flags.get("rested", 0)))):
		await g.talk([["Bev", "One a day, hon. I'm not cleaning that up twice."]])
		return
	var all := MENU.duplicate()
	if s.fixup.did("diner"): all = [MENU[0], MENU[1], MENU[2]] # there's another half to it now
	var other: Array = [MENU[3]] + Fixup.EXTRAS
	var i := await g.ask("Bev", "Dream breakfasts. Whatever you have, you'll have it in there with you. What'll it be?", all.map(func(q: Array) -> String: return q[0]) + (["What's on the other half?"] if all.size() == 3 else []), -2)
	if i == -2: return
	if i >= all.size():
		all = other
		i = await g.ask("Bev", "New. I say new. They were in the freezer. One of them was humming.", all.map(func(q: Array) -> String: return q[0]), -2)
		if i == -2: return
	G.done("ate_%d" % (G.day + int(G.flags.get("rested", 0))))
	G.flags["ate"] = all[i][1]
	Sound.play("munch")
	await g.talk([all[i][2]])


## What breakfast does, once you're in somebody's dream.
func fed(dreaming: bool) -> void:
	var a: String = G.flags.get("ate", "") if dreaming and G.did("ate_%d" % (G.day + int(G.flags.get("rested", 0)))) else "" # today's, and nobody else's
	g.boost = 1.3 if a == "toast" else 1.1 if a == "coffee" else 1.0
	g.you.scale = Vector3.ONE * g.you.tall * (1.45 if a == "pie" else 0.62 if a == "soup" else 1.0)
	s.fixup.served(a)


func chat(who: String) -> void:
	if await s.calls.chat(who): return
	if await s.favors.chat(who) or await _handed(who) or await s.nights.chat(who) or await s.cabins.chat(who) or await s.rounds.loose.chat(who) or await s.rounds.trouble.chat(who) or who == "Walt" and await s.fixup.walt(): return
	if who == "Doris" and await s.week.socks(): return
	if who == "Kit" and G.day > 3 and heard("Kit"):
		await s.week.shop()
		return
	if await s.rounds.again.feeling(who): return
	if await s.between.chat(who): return
	var more := s.rounds.loose.remark(who)
	if more.is_empty(): more = s.strays.remark(who)
	if not more.is_empty():
		await g.talk(more)
		return
	if s.favors.aside(who) or s.hem.chat(who): return
	var l: Array = s.days.lines(who)
	if l.is_empty(): return
	var k := "%s%d" % [who, G.day + s.rounds.season.rested()]
	var had: Array = _seen.get_or_add(k, [])
	var new := l.filter(func(q: Variant) -> bool: return not str(q) in had)
	if new.is_empty(): # you've had all there is for today. Once, that's just a nod. After that you must want to hear it again
		had.clear()
		if p.folk.has(who):
			Sound.play("pop", -16.0, 1.2)
			g.bark((NODS.get(who, NODS[""]) as Array)[absi(hash(k)) % NODS.get(who, NODS[""]).size()], p.folk[who])
			return
		new = l
	had.append(str(new[0]))
	After2.heard(who, new[0])
	if had.size() >= l.size(): _seen[k + " all"] = true
	await g.talk((new[0] if new[0] is Array else [[who, new[0]]]) + (s.odds.hint() if who == "Kit" else []))
	if who == "Kit" and G.day > 3 and s.week.can_buy(): await s.week.shop(true) # it's what the notes sent you for


## Something of theirs that you found. It comes before whatever else they had on their mind.
func _handed(who: String) -> bool:
	for id: String in Keeps.LOST:
		if Keeps.LOST[id][0] == who and G.has(id):
			g.take(id)
			G.done("back_" + id)
			var said: Array = Keeps.LATE[id][1] if Keeps.LATE.has(id) and G.did(Keeps.LATE[id][0]) else Keeps.LOST[id][1]
			await g.talk([["You", Fresh.of(HANDED)]] + said.map(func(t: String) -> Array: return [who, t]))
			g.tip(2.0 + (id.length() % 4) * 0.75)
			g.postcard()
			G.save()
			return true
	return false


func has_said(who: String, day: int, line: String) -> bool: return line in (_seen.get("%s%d" % [who, day + s.rounds.season.rested()], []) as Array)


## What people do when you come by again, and they've already told you.
const NODS := {"": ["Hello again.", "That was it. That was my news.", "Still here!", "I haven't thought of another one yet.", "Same as before, only later.", "Come back tomorrow. I'll have more.", "You've had my best one.", "Me again. No, that's you."],
	"Cal": ["...zzz...", "...zzz... you again... zzz..."], "Mae": ["Mm."], "Sol": ["(a very quiet wave)", "(he points at his lips, then at a cushion)"], "Dotty": ["Hello again, dear. Or is it the first time?"], "Mavis": ["Lovely, dear.", "Pardon? Oh, you didn't say anything."],
	"Dr. Lindqvist": ["I have no new results. I have an old cookie.", "You are still awake. I have written it down."], "June": ["I have nothing to add. It's a strong nothing."], "Reggie": ["One nods.", "(the hat goes up an inch)"], "Pim": ["NO COMMENT!", "I'm on a deadline!"], "Doris": ["Hello again, dear."],
	"Imani": ["HA! ...No, it was still that one."], "Burt": ["I have no complaints. I'm looking into it."], "Otis": ["Evening. Still."], "Lou": ["Yep.", "Trail's where it was."], "Vera": ["Shh. I'm nearly at a comma."], "Leon": ["(he waves. He goes under a bit)"], "Gil": ["Still twelve dollars!"]}


## Whether they've said everything they had for today, in the morning or since.
func heard(who: String) -> bool:
	return _seen.has("%s%d all" % [who, G.day + s.rounds.season.rested()]) or s.days.lines(who).is_empty()


# ---------------------------------------------------------------- the hallway

const LONG := 90


func hall() -> Place:
	p = Place.new()
	p.size_up("hall", 10, LONG, Color("0a0608"), 0)
	p.sky = false
	p.beyond = false
	p.tint = Color("b88a70")
	p.glow = 0.36
	p.light = {"bg": Color("050308")}
	p.tune = "hallway"
	p.zoom = 11.0
	p.house("h", 2, 2, 5, LONG - 4, {"roof": "none"})
	p.room("h", "Hallway", 2, 2, 5, LONG - 4, Color("8a2430"), 4, Color("d8a850"), 8)
	for i in range(0, LONG - 8, 5): # the same, over and over, so that nobody can tell where they are
		var z := 4 + i
		var ten := (i / 5) % 2 == 0
		s.days.hallway.door(p, z + 1, ten)
		if ten: add("tube", 4.5, z + 1.0, 0, {"lc": "ffc878", "e": 1.5, "r": 6.5}, {"y": 0.05}) # only the light of it: there's no ceiling to see it hang from
		else: add("d_sconce", 2.1, z + 3.4, 90)
	p.spots = {"in": Vector3(4.5, 0, LONG - 12)}
	loops = 0
	s.days.hallway.build(p)
	p.finish()
	return p


const HALLWAY := ["This motel doesn't have a hallway.", "10. 12. 10. 12.", "It's carpet. It's a bit warm. It's going up and down, very slowly, about as much as a chest does.", "10. 12. The cart isn't with you. You hadn't noticed it go.", "Something is humming the jukebox song.", "There's no way of telling how long you've been walking. Long enough to have opinions about the wallpaper."]


const ROUNDS := 3 # how many times, on the first night. After that it knows you: see hallway.gd


## Walk far enough and it moves you back, without a word. After enough of that, there's an end to it.
func tick_hall(dt: float) -> void:
	_breath += dt
	if g.place != p or not is_instance_valid(p): return
	if s.days.hallway.night() > 1:
		s.days.hallway.tick(dt)
		return
	g.stage.want_zoom = 11.0 + sin(_breath * 0.8) * 0.35
	if g.you.position.z > 34.0 or loops > ROUNDS: return
	loops += 1
	if loops <= ROUNDS:
		var by := Vector3(0, 0, 30)
		g.you.position += by
		g.stage.focus += by
		for i in g.route.size(): g.route[i] += by
		if loops - 1 < HALLWAY.size(): g.bark(HALLWAY[loops - 1])
		p.look_round(g.you.position)
		if loops == ROUNDS:
			add("d_halldoor", 4.5, 26.0, 0, {"n": 11, "end": 1}, {"id": "door11", "name": "Room 11", "look": ".", "free": true})
			p.things["door11"].reach = 2.0
			s.days.hallway.stops(p)
			p._mark_paths()


## What's in it.
func eleven() -> Place:
	p = Place.new()
	p.size_up("eleven", 80, 70, Color("5a3a5a"), 4)
	p.sky = false
	p.bright = true
	p.tint = Color("7a6ab0")
	p.glow = 0.5
	p.zoom = 24.0
	p.light = {"bg": Color("120a20"), "sun": Color("ffd8a0"), "se": 0.55, "rot": Vector3(-30, 40, 0), "sat": 1.12}
	p.tune = "hallway"
	add("d_giantbed", 32, 22, 0)
	for i in 2: add("d_giantpillow", 24.0 + i * 16.6, 12.0, 0, {"n": i}, {"y": 6.4 + i * 0.2, "id": "bigpillow%d" % i, "name": "", "free": true})
	add("d_giantquilt", 32, 22, 0, {}, {"id": "quilt", "name": "", "free": true})
	for id: String in ["bigpillow0", "bigpillow1", "quilt"]: p.things[id].use = false
	var tw := p.things["quilt"].node.create_tween().set_loops() as Tween # eleven up, eleven down
	for k: float in [1.05, 1.0]: tw.tween_property(p.things["quilt"].node, "scale:y", k, 5.5).set_trans(Tween.TRANS_SINE)
	p.things["quilt"].node.set_meta("breath", tw)
	add("d_halldoor", 61.5, 52.0, 225, {"n": 11, "end": 1, "open": true})
	add("d_giantlamp", 60, 16, 0); add("d_giantclock", 50, 12, 0)
	add("d_giantslipper", 56, 40, 20)
	add("d_note", 51.0, 45.4, 20, {}, {"id": "note", "name": "A card", "look": ".", "free": true})
	p.things["note"].reach = 2.0
	p.block(Vector3(28, 0, 20), Vector3(38, 6, 36))
	p.spots = {"in": Vector3(57, 0, 48.6)}
	p.finish()
	return p
