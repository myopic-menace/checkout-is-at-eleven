class_name Overheard
extends Node
## What the things in a dream say to each other while you're walking past. It's nothing to do with you. Nobody's asked to listen.
## Each is said the once (and started again if somebody talks over it), when you're near enough, when nothing else is being said, and never while you're running after something.

## By dream: who starts, who answers, what's said (turn about), and, if it matters, the step it waits for and the step it has to be said by.
const ALL := {
	"breakfast": [["salt", "@Sunny", ["You'd go lovely with me.", "I'm in the middle of something.", "You ARE the middle of something."]], ["butter", "@The Bell", ["I'm at room temperature.", "(ding) How is it?", "Emotional."]], ["steam2", "pepper", ["Hssss.", "Bless you.", "That's just how I TALK."], "", "breakfast_steam"]],
	"dog": [["hydrant", "mail", ["He left me another message.", "What's it say?", "\"It's me.\"", "It's always \"It's me.\""]], ["@The Squirrel", "hydrant", ["I've buried something under you.", "Everybody tells me that."]]],
	"laundry": [["drum0", "drum1", ["You're hogging the hot.", "I've got a STORM in. It's been in since 1665.", "And?", "It's still DAMP."]], ["drum2", "drum3", ["Is it my turn yet?", "You take a hundred and sixty-five YEARS.", "I'm on Gentle."]], ["pegged3", "pegged4", ["It's nice, being in a row.", "We used to be a BEAR."], "laundry_stars", ""]],
	"luggage": [["gate", "desk0", ["Can't I let just ONE through?", "Have they got the form?", "They've got a nice FACE."], "", "luggage_form"], ["c4", "c6", ["That's three times around, and nobody's said a word.", "You stop minding. You start waving."]], ["board", "desk0", ["Everything's on time.", "There's nothing ON you.", "That's how it's done."]]],
	"phones": [["storm0", "storm1", ["Are you the crackle?", "I'm the hiss. The crackle's running late."], "", "phones_storm"]],
	"opera": [["piano", "sword", ["You're in the wrong act.", "I'm in every act. I'm the POINT."]], ["sea", "whale", ["You're not breathing.", "I'm plywood.", "...I'm a sheet."]], ["wave3", "wave2", ["We went left last night.", "We go left EVERY night. We're on a rail."]]],
	"tide": [["boat0", "wave0", ["Do you think he'll open me?", "He thinks he knows what you say.", "He doesn't. I've got a P.S."], "", "tide_boats"], ["guest0", "guest1", ["Which lane were you?", "Six. He splashed me in 1988.", "Me too! Wasn't it NICE?"], "tide_race", ""], ["bigchair", "wave2", ["You were in here a minute ago.", "I'm always in there a minute ago."]]],
	"train": [["sheep1", "sheep2", ["After you.", "I can't go after me. I'm Two.", "...This is why it takes all night."]], ["sheep3", "piano", ["Do you do requests?", "Yes. Nobody's ever stayed awake to make one."]]],
	"jelly": [["@The Pineapple", "pad3", ["Why's everybody wobbling?", "You're in a JELLY.", "They told me it was a COCKTAIL."]], ["@The Grapes", "pad2", ["There's one of us missing.", "There's always one missing. You're GRAPES."]]],
	"mountain": [["@The Left Mitten", "@The Right Mitten", ["Are you cold?", "I'm a MITTEN.", "...Are you cold, though?"]], ["lodge", "seat", ["You've had nobody all day.", "I've had snow. It stayed for hours."]]],
	"roller": [["judge0", "judge1", ["What do we do if they're ALL good?", "We've never had to know."]], ["juke", "judge0", ["Any requests?", "A nine."]]],
	"gameshow": [["door_red", "door_teal", ["What have you got?", "We're not allowed to look.", "Mine's BREATHING."], "", "gameshow_doors"], ["wheel", "door_green", ["Which is my good side?", "You don't have sides.", "I've got TWELVE."]]],
	"quarry": [["levers", "crane", ["(whispering) Left.", "(whispering) Which left?", "(whispering) There's only the one left."]]],
	"weather": [["jar3", "jar2", ["(very small) Boom.", "Bless you."], "", "weather_jars"], ["brolly0", "brolly1", ["I think it's brightening up.", "Don't SAY that. That's how you get left on a bus."]], ["tillbox", "@The Cashier", ["(ding) Eleven cents.", "Everything can't be eleven cents.", "(ding) It adds up."]]],
	"library": [["@The Librarian", "desk", ["Shh.", "I never said anything.", "You CREAKED."]], ["gap", "desk", ["Is it quiet, or is it just me?", "It's you. You're the quiet bit."], "", "library_gap"]],
	"choir": [["singer0", "singer1", ["Are we flat?", "We're MOUNTAINS.", "...Sharp, then."]], ["singer2", "singer3", ["There's something in my throat.", "It's a ski lift."]], ["stand", "@The Smallest Mountain", ["Stand up straight.", "This IS straight."]]],
	"golf": [["mill", "mill", ["Here they come. Look natural.", "...I've FORGOTTEN how I go around."]], ["volcano", "volcano", ["I'm not going to. I'm not going to.", "...Hic. Excuse me."]]],
	"cake": [["candle0", "candle1", ["Don't look down.", "What's down?", "FROSTING."]], ["@The Groom", "@The Bride", ["Are my feet supposed to be stuck?", "Mine are. I thought it was love."], "cake_groom", ""]],
	"socks": [["duck0", "duck1", ["What were you, before?", "A hole.", "So was I. Isn't it less BREEZY?"], "socks_holes", ""], ["basket", "lefts", ["All right up there?", "Eleven of us, and nobody's brought a deck of cards."], "", "socks_frank"]],
	"clock": [["num12", "num11", ["You always get there just before me.", "And they always say, \"Is that the TIME?\""]], ["num5", "num6", ["Everybody looks at me, around four.", "They only want ME, dear. You're in the way."]], ["num2", "num1", ["Nobody ever looks at us.", "They do. They say, \"Oh NO.\""]]],
	"pears": [["bouncer", "bouncer", ["Boing.", "...Boing? I'm sure there was more to it."]], ["scales", "basket", ["Be honest. Do I look heavy?", "You're asking ME?"]]],
	"exam": [["top", "pencil", ["Somebody's carved a heart on me.", "Who loves who?", "It doesn't say. The bell rang."]]],
	"garden": [["pot", "@The Mayor", ["What's for supper?", "Not ME. I'm in OFFICE."]], ["bean0", "bean1", ["Which way's up?", "Whichever way we're going. We're BEANS."], "", "garden_beans"]],
	"orbit": [["@The Comet", "pad1", ["I was here in 1910. The pie was better.", "I remember. I'm the stool."]], ["@The Satellite", "pad2", ["Beep.", "You've ordered, hon.", "Beep!", "It's COMING."], "", "orbit_serve"]],
	"balloon": [["light0", "bike", ["Maybe.", "Ding?", "...Maybe."], "", "balloon_lights"], ["sag0", "sag1", ["I used to be a surprise.", "You still are. We thought you'd LEFT."], "", "balloon_sag"], ["door2", "door3", ["Do you get much?", "A pizza menu. I've kept it."]]],
	"lift": [["@The Penguin", "@The Deckchair", ["Is anybody sitting there?", "I WISH."], "", "lift_riders"], ["@The Owl", "@The Cactus", ["May I lean on you?", "One could. Once."], "", "lift_riders"], ["button", "board", ["Everybody pushes me around.", "You're a BUTTON, hon."]]],
	"museum": [["cup", "lab_cup", ["What does it say I am?", "It doesn't say yet.", "Say I'm still WARM."], "", "museum_labels"], ["spoon", "lab_spoon", ["Put \"rare\".", "There's a whole DRAWER of you.", "Put \"rare in HERE\"."], "", "museum_labels"]],
	"beacon": [["switch", "crank", ["Go on. Just the once around.", "It's never just the ONCE around."]]],
	"china": [["tea1", "tea0", ["You've got a chip.", "I've got CHARACTER.", "You've got character on your left side."]], ["pot", "crack2", ["I can feel a draft.", "That's me. Hello."], "", "china_cracks"], ["tea3", "tea4", ["Has anybody ever had a drink out of you?", "Certainly NOT. ...No."], "", "china_pour"]],
	"bag": [["@The Zipper", "@Cal", ["Are you awake?", "No.", "Oh. Sorry."], "", "bag_finds"]]}
const CALM := ["breakfast_climb", "clock_land", "socks_wool", "museum_tour"] # nothing much to keep an eye on
const NEAR := 12.5 # that's within earshot
const APART := 23.0 # and that's how far they'll shout

static var _said := {} # since the game was opened, and how many times they've had a go at it
var d: Dream
var _still := 2.5 # till anybody says anything
var _on: Array = []
var _line := 0
var _waited := 0.0 # for you to finish


static func put(d_: Dream) -> void:
	if not ALL.has(d_.key): return
	var o := Overheard.new()
	o.d = d_
	d_.p.add_child(o)


func _there(id: String) -> Node3D:
	var n := d.node(id)
	return n if n != null and is_instance_valid(n) and n.is_visible_in_tree() and n.scale.x > 0.3 else null


## However tall it is. Some of them are very tall.
func _tall(id: String) -> float:
	var q: Dictionary = d.p.things[id]
	if q.node is Person: return 2.05
	var top := 0.8
	for m: Node in [q.node] + q.node.find_children("*", "MeshInstance3D", true, false):
		if m is MeshInstance3D: top = maxf(top, ((m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()).end.y - q.node.global_position.y)
	return minf(top, 9.0)


## Whether you can see who's talking, and not only the words.
func _seen(id: String) -> bool:
	var ui := d.g.ui
	return Rect2(Vector2.ZERO, ui.size).grow(-20.0).has_point(d.g.stage.to_screen(d.node(id).global_position + Vector3(0, 0.8, 0)))


func _off(id: String) -> float: return (d.at(id) * Vector3(1, 0, 1)).distance_to(d.you() * Vector3(1, 0, 1))


func _open(q: Array) -> bool:
	if _said.get(q[2][0], 0) >= 2: return false # said, or given up on
	if q.size() > 3 and (q[3] != "" and not d.s.past(q[3]) or q[4] != "" and d.s.past(q[4])): return false
	if _there(q[0]) == null or _there(q[1]) == null: return false
	return _seen(q[0]) and _seen(q[1]) and _off(q[0]) < NEAR and _off(q[1]) < NEAR and d.at(q[0]).distance_to(d.at(q[1])) < APART


func _process(dt: float) -> void:
	if d.g.place != d.p or d.g.robot: return
	if d.g.busy > 0 or not d.g.playing or d.s.now.has("live") and d.s.now.id not in CALM: # somebody's got something to say to YOU
		if not _on.is_empty(): # and they wait, the way you would, and go on after
			for b: Array in d.g.ui.barks: if b[0] == _there(_on[0]) or b[0] == _there(_on[1]): b[2] = minf(b[2], 0.3)
		_waited += dt
		_still = maxf(_still, 0.9)
		return
	if _waited > 25.0: _on = [] # they've lost the thread, and start again another time
	_waited = 0.0
	_still -= dt
	if _still > 0.0: return
	if _on.is_empty():
		_still = 0.5
		if not d.g.ui.barks.is_empty(): return
		var l: Array = ALL[d.key].filter(_open)
		if l.is_empty(): return
		_on = l[0]
		for q: Array in l: if not _said.has(q[2][0]) and _said.has(_on[2][0]): _on = q # whoever hasn't had a go comes first
		_line = 0
		_said[_on[2][0]] = _said.get(_on[2][0], 0) + 1
	var id: String = _on[_line % 2]
	var n := _there(id)
	if n == null or _off(id) > NEAR + 10.0:
		_on = []
		_still = 3.0
		return
	d.g.bark(_on[2][_line], n, _tall(id) + 0.35)
	_line += 1
	_still = 1.8 + _on[2][_line - 1].length() * 0.045 * UI.linger()
	if _line >= _on[2].size():
		_said[_on[2][0]] = 2
		_on = []
		_still = 14.0
