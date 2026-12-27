class_name Rounds
extends RefCounted
## When the story's told as far as it goes: three rooms a day, with dreams in them that have come back different.
## A round is a short list of steps, made up fresh from who's staying, what's gone wrong and what the weather's like in there.
## Everything about it comes from G.flags.round, so a saved game carries on in the middle of one.

var g: Game
var s: Story
var chase: Chase
var mash: Mash
var day: OneDay
var season: Season
var bell: Bell
var again: Again
var loose: Loose
var trouble: Trouble
var unlike: Unlike # something different every day
var more: More
var hunch: Hunch # what you make of it all, once it's over
var doorstep: Doorstep # not everybody's in bed
var _things := {} # what this round has put in the dream: id -> node
var _odd := 0
var _fly := 0.0
var _race := 0.0
var _t := 0.0

## The dream's own room, who has it, and what they say on the way in and on the way out.
const GUESTS := {
	"breakfast": [["It's the pancakes again. They've gotten taller. I think they're showing off.", "I was only going to have toast.", "The syrup's got a tide. I've parked above the line.", "They've put a weigh station by the waffles. I'm over. I was always going to be over."], ["I'm full, and I haven't eaten. Best diet there is.", "Left a tip for the pancakes. Seemed only right.", "I sat down for the whole thing. I didn't look at the road once."]],
	"dog": [["HELLO. IT IS ME. IT IS STILL ME.", "THERE IS A NEW SMELL. IT IS YOU AGAIN. GOOD.", "I HAVE BURIED SOMETHING. I WILL SHOW YOU. I HAVE FORGOTTEN. LET US LOOK EVERYWHERE.", "THE GRASS IS VERY GRASS TODAY."], ["I DID NOT CATCH IT. IT WAS GREAT.", "I DUG A HOLE. IT IS MY BEST HOLE.", "YOU THREW IT. YOU THREW IT EVERY TIME."]],
	"laundry": [["I put a comet in by mistake, dear. It's come out as four.", "It's the universe again. It never stays folded.", "I've lost a moon down the back of the machine, dear. It'll be with the pen lids.", "It's on the delicate cycle. I've put the nebula in a net bag."], ["Everything twinkles. I might leave it unfolded and see what it does.", "All folded, and the edges meet. Nobody's going to believe me.", "I found a quarter in Orion. I've kept it."]],
	"luggage": [["Final call, it says. It's been the final call since I got here. I've stopped running.", "I've come back for the view. Isn't that awful? I've got nowhere to be.", "They're boarding by mood. I'm in the last group. It's lovely back here.", "My bag's come around nine times. We wave."], ["I'm not going anywhere. I've told the desk.", "I missed it on purpose, and had a cake.", "Nothing to declare. I said it with my whole chest."]],
	"phones": [["They're calling to say hello, now. It's unbearable. I've had to sit down.", "My brother's in this one. He's a phone. He says it suits him.", "There's one ringing very gently. I think it's shy. I know it is. It's my kind of phone.", "They've formed a line. The line's formed a line."], ["I've left it off the hook. On purpose. Just for an hour.", "I said \"hello\" first. Me. I'd like that written down somewhere.", "It went to voicemail, and the voicemail was birdsong."]],
	"opera": [["It's a matinee. Nobody told me it was a matinee.", "We're doing it backwards tonight. I die first. It's marvelous, I've got the evening off.", "The tenor's got hiccups. We're calling it modern.", "I've been given a horse. Nobody's told the horse the plot."], ["Four curtain calls. One was the curtain.", "The horse got flowers. I got a carrot. I've never been prouder.", "They threw roses. They threw the vase as well. That's love."]],
	"tide": [["It's in! It's staying in! It's just a bit... full of things.", "Lane 4's brought his mother.", "The deep end's gone for a walk. It said it wouldn't be long.", "I'm racing a crab. It's cheating. It's going sideways."], ["I floated. I just floated. Did you know you can do that?", "Crab won. We shook hands. I've got a bandage on it.", "I did a lap on my back. There's a whole ceiling up there."]],
	"train": [["We've gone around twice, dear. I didn't want to miss it.", "Somebody's given the sheep whistles.", "They've given me the whistle, dear. I've been told once. I've been told twice.", "There's a buffet car. It's all buffet. I can't find the car."], ["I saw every stop. There was one with a cow!", "I blew it at every bridge. The bridges blew back.", "I nodded off, in my sleep. It's twice as restful."]],
	"jelly": [["It's heard a new one. Don't let it tell you.", "It's lime tonight! I don't know why that's funny!", "It's got a skin on it, and it's ticklish!", "Somebody's told the strawberry one a secret! Look at it! It's going to burst!"], ["I've pulled something. I think it was a face.", "I'm all right. I'm all right. Don't say \"spoon\".", "It waved goodbye! It can't not!"]],
	"mountain": [["I'm only going halfway. I've packed a chair.", "There's a line for the bench! I started that!", "There's a shortcut. I haven't taken it. I've had a look at it, and I've sat down.", "I've met somebody coming down. They said it's nice up there. That'll do me. I'll take their word."], ["I sat down four times. Four.", "I got to the top by accident. I was looking for a bench.", "I had my sandwiches at the start. It changed everything."]],
	"gameshow": [["I'm hosting. He's off with his throat. Don't clap till I've sat down.", "They've asked me back. As a door.", "It's the quick-fire round. I've asked for it slower. They're looking into it.", "I'm up against a cactus. It's doing very well. It doesn't fidget."], ["No complaints. I had one, but I put it down somewhere.", "I lost to the cactus. It gave a lovely speech.", "I've won a chair. I was sitting on it at the time."]],
	"library": [["It's all poetry tonight. Don't step on the short lines.", "Somebody's put the cliffs back in the wrong order. It's better.", "Somebody's written in the margins. It's the cliff. It's got notes.", "The mysteries are all out. Nobody knows who has them."], ["I read a whole one. I didn't cross out a word.", "I took one out. It's thin, and it's about a duck. I cried twice.", "I left them my book. They've put it next to somebody good."]],
	"choir": [["They're doing a round. I've lost where it started.", "It's the hills' turn. The mountains have gone for a sit.", "The big one at the back's come in early, dear. By about a century.", "They've asked for requests. I said \"something with a tune\". There's been a silence."], ["I did a solo, dear. It was mostly \"lovely\".", "We held the last note till somebody opened a window.", "They clapped. When a mountain claps, you want to be standing well back."]],
	"quarry": [["(whispering) She's had a litter.", "(whispering) They've struck feather. It's gone everywhere.", "(whispering) Fresh tracks. Hexagonal. That's a quilt.", "(whispering) They're nesting. Don't sit on anything."], ["(whispering) I didn't see her. It was marvelous. I just sat there.", "(whispering) One came right up. It sniffed the cart.", "(whispering) I drew it. It's a rectangle. It's the finest rectangle I've ever seen."]],
	"weather": [["There's a sale on. Everything's got a bit of fog on it.", "Brian's brought his friends. I'm soaked. I've never been so popular.", "I came in for a cool front, and they've only got it in the back.", "There's a man giving out free samples of March. Keep walking."], ["Two for one on breezes. I've got one in each pocket.", "I got it exchanged. I had the receipt. It was slightly damp.", "I've bought a small shadow. It's just the size of my nose."]],
	"cake": [["It's an anniversary. I've been asked back.", "Somebody's had a slice of the north side. We've put up a sign.", "The bride's side and the groom's side have met in the middle. It was the jam that did it.", "One has been asked to cut a ribbon. It's marzipan. One's hungry."], ["I danced twice. I was asked both times.", "One had the corner piece. One will say no more about it.", "Somebody caught one's cravat. One hopes they'll be very happy."]],
	"golf": [["Volcano's in a mood. I'd club down.", "Windmill's going the other way today. It says it felt like a change.", "Goose on the ninth. Goose says it's playing through.", "They've moved the hole. It said it wanted a better view."], ["Didn't keep score. First time ever. Shot a nice view.", "Lost six balls. Found seven. Didn't ask.", "Let the goose win. It had a longer walk home."]],
	"socks": [["There's been a sandstorm. It's fluff. It's got in everything.", "The Moth's having people over. I said I'd do the cloths.", "They're lined up two by two, dear. I haven't the heart to check.", "There's one out there with a hole in it, and it's telling everybody it's a window."], ["All paired. I had one left over, and it was only shy.", "I turned them all the right way out. It was like opening curtains.", "I darned the horizon. You'd have to know where to look."]],
	"clock": [["It's past half past. It says it wanted to see what it was like.", "The red one's asked me out in the boat. She really goes.", "There's a cog missing. It's having its lunch. I said, \"Quite right.\"", "The tide's gone clockwise. I put it back. It's gone again."], ["Didn't look at the time once. Lovely evening. I think it was an evening.", "I oiled it, and it sighed. I know that sigh. That's my Sunday sigh.", "It struck nine, and I counted ten. We've left it at that."]],
	"pears": [["It's windfalls. They're all going free. I'm fine. I'm breathing.", "She's grown another one. It's got her chin.", "There's one that says it's an APPLE. I'm not getting involved.", "Somebody's asked for a bag. For one pear. I gave them the bag. Look at me!"], ["I sold nothing. Not a thing. I had a crowd.", "I had a free one. It was worth every penny.", "I put up a sign. It says \"HELP YOURSELF\". My hand did shake."]],
	"exam": [["It is a retake. I have failed on purpose. I wished to come back.", "It has asked me to set the questions. I have put, \"How are you?\"", "Question four is a drawing of me. I am to label it.", "There is a trick question. It is hiding behind the others. I can see its feet."], ["Everybody passed. I gave a mark to the moon.", "I finished early, and I looked out of the window. It was the best answer.", "I wrote \"I do not know\", and it was correct."]],
	"garden": [["They're having a fair. I'm judging. They're all so nervous.", "The Mayor's up for re-election. He's against chutney.", "There's been a scandal. It was the radish. I'm saying nothing.", "They've made a scarecrow. It's got my hat on. It's got my face on."], ["Said a few words. Said a few more. Couldn't stop.", "Sat with the beans. They're good listeners. They lean in.", "Picked nothing. They'd all dressed up."]],
	"orbit": [["There's a new regular, hon. It's a black hole. It's had sixteen waffles.", "Somebody's left the gravity on.", "The ketchup got loose, hon. It's very pretty. Don't stand under it.", "I've got a table for two asking for the window. It's all window."], ["I had the special. I sat down for it.", "I flipped an egg on Monday. It should be down any minute.", "Somebody left me a tip, and it's still going around."]],
	"balloon": [["There's a balloon that just says \"UM\". It's holding up the whole bridge.", "It's a slow news day. They're all going really slowly.", "There's a typo at two hundred feet! It says \"SUNNY SPELLINGS\"!", "The crossword's got away! Somebody's stuck on six ACROSS THE RIVER!"], ["Late edition! I was in it! I was the picture!", "I popped the horoscope. It said I would!", "I flew over my own house! I waved, and I wasn't in!"]],
	"lift": [["It's stuck between floors, sugar. It says it's thinking.", "Peg's here. She's pressed all of them.", "We're stopping at a floor that's all coats, sugar. They've asked us in.", "The doors opened, and it was us, going the other way."], ["Top floor, haberdashery, sisters. Such a nice ride.", "Somebody held the door for me. They'd held it so long they'd had their mail sent there.", "I pressed the one with nothing on it. It was a garden."]],
	"museum": [["We've got a new exhibit. It's a Wednesday.", "The attendant's sat down, and now it won't get up.", "There's a school group in. They're all looking at the fire exit. It's having the time of its life.", "Somebody's asked if the bench is an exhibit. I said, \"It is NOW.\""], ["Nobody bought a thing. I had to put out more benches.", "I lost the catalog, so I just looked at things.", "They all touched the thing you can't touch. It's come up lovely."]],
	"beacon": [["There's another bus. It's from last week. It's early.", "The moths have formed a line. I gave them a check-in time.", "There's a letter for me. It's from me. It's been held up in the fog.", "A ship's asked for directions. It isn't lost. It only wanted to chat."], ["All in. Light's off. I watched it come up. Again.", "Last one's in. It was a birthday card. It's only nine years late.", "I put the kettle on, and the light went around, and that was my evening."]],
	"china": [["The heron's got tap shoes, love. I gave it to them.", "Somebody's been putting it back in the cabinet. I think it's me.", "There's a gravy boat gone out without a captain. I'm not to worry. I'm not worrying. Look at me.", "Somebody's sneezed. It was four rooms away. We all heard it land."], ["Three cups, a gravy boat, and I never even looked around.", "One got chipped, love. It says it feels more itself.", "I used the good cups. It was only a Thursday."]],
	"bag": [["Zzz. It's gone lumpy. Zzz. I think it's Nebraska.", "Zzz. Barnaby says there's somebody in the hood. Zzz.", "Zzz. There's a crumb. Zzz. Everybody's to stay calm.", "Zzz. No, you go around. Zzz. I'll hold the river."], ["Zzz. That's better. Zzz. (He hasn't opened his eyes.)", "Zzz. Warm side. Zzz.", "Zzz. Tell them it was the left foot. Zzz. They'll know."]],
	"roller": [["They've made me a judge. I've given everybody eleven. There's been a riot.", "I've had my skates done. Don't look. Look.", "Somebody's put a corner in. I've given it a two, and I've been around it nine times.", "They're skating in pairs. I've been paired with a lamp. It's got better posture than I have."], ["I fell over twice. I'd recommend it.", "The lamp let go at the bend, and I didn't fall. Write that down.", "I did a spin. I've looked for a fault in it. I'm still looking."]]}

## What's different this time: [what the door says, what it does]
const TWISTS := {
	"night": ["by moonlight", "Somebody's turned the dream down low."], "small": ["from underneath", "It's bigger. No. You're smaller."], "big": ["from on top", "You bang your head on the sky."], "quick": ["in a hurry", "Your shoes know something you don't."],
	"sheep": ["with sheep", "There are sheep in it. Nobody's counted them."], "bubbles": ["underwater", "It's underwater. You can breathe. It'd be rude not to."], "gold": ["in its best clothes", "Everything's gone gold around the edges."], "stars": ["with the roof off", "The sky's come down for a look."]}

## Who might turn up in it, wanting something.
const CALLERS := ["The Sock", "The Moon", "The Clerk", "The Left Mitten", "The Eleventh Sheep", "The Operator", "The Case", "Sunny", "The Host", "The Prompter"]
const LOSTS := [["d_ball", "my ball", "It bounced. I said, not in the house. It said, whose house?"], ["suitcase", "my suitcase", "It's got my other suitcase in it."], ["d_oddsock", "my better half", "We had words. They were about ankles."], ["d_paperboat", "my boat", "It said it was only going around the corner."], ["d_bone", "a bone", "I'm looking after it for somebody. He's very good."],
	["lavalamp", "my lamp", "I can't sleep without it. I can't sleep with it, either."], ["trophycup", "my trophy", "It's for losing things. I've lost it."], ["d_globe", "a very small town", "There were people in it. They'll be fine. They'll be shaken."]]
const RUNAWAYS := [["alarm clocks", "clock_", ["It says it's five more minutes.", "It's holding its own hands. It's nervous.", "It goes off. It says sorry. It goes off.", "This one's a day behind. It's still looking forward to today.", "It wasn't running. It was running late."]], ["mittens", "d_mitten", ["Another left.", "It lets you think you've caught it. You're wearing it.", "That one's a right. It's very embarrassed.", "It's got you by the thumb. Who's caught who?", "It shakes on it. You've made some kind of deal."]], ["stars", "d_star", ["Fizzy.", "Somebody'd wished on it. It's trying to remember what for.", "It twinkles at you. You're not falling for that. It fell for you.", "It's smaller up close. Don't tell it.", "Warm. Like a plate."]], ["toast", "d_toast", ["Buttered. Of course it's buttered.", "It lands jam side up. It's as surprised as you are.", "It's gone cold. It says so have you.", "There's a bite out of it. It won't say whose.", "It popped up again. It's all it knows how to do."]], ["odd socks", "d_oddsock", ["It's not lost. It's traveling.", "It's got stripes. It thought that'd make it look faster.", "It says there were two of it, when it left.", "It's got a hole in it. It says that's the way out.", "You've got it by the toe. It goes limp. It's pretending to be laundry."]], ["balls", "d_ball", ["Boing.", "It'd have come back. They do. You've spoiled the ending.", "It bounces off your head, and thanks you.", "It says it was on a roll.", "It's out of breath. It's mostly breath."]], ["snow globes", "d_globe", ["Somebody in there's waving.", "It's snowing sideways. Hold it level.", "There's a very small person in there, holding a snow globe. You both look up.", "They've had a snow day. They say thank you.", "There's a motel in this one. All the lights are on."]], ["small whales", "d_whale", ["It's never been picked up before. It's thrilled.", "It sings something. It's about you. It's quite long.", "It fits in your pocket. It's still the biggest thing in there.", "It blows. It's only a little one. It's all down your front.", "It isn't lost. It's small. It says people mix those up."]]]
## A mess: [what it's called, the prop, the tool, what's said about each of the three, how big]
const MESSES := [["a stain", "d_stain", "spray", ["Lemon wins.", "It was in the shape of a rabbit. You feel a bit bad.", "It's come out. It's on the cloth now, and it likes it there."], 1.0], ["glitter", "d_glitter", "vacuum", ["That's never all of it.", "You'll be finding it at Christmas. Not this one.", "It's on you. You look like an occasion."], 1.2], ["steam", "d_steam", "vacuum", ["Slurp.", "It had something written in it. It was \"HELLO\". Oh, dear.", "The kettle says that was his."], 0.7], ["a crease", "d_fold", "iron", ["Flat as a rumor.", "It had been a good fold, once. You tell it so.", "Hiss. It lets go of something it's been holding since the dryer."], 0.5], ["a lamp nobody's dusted", "d_glimlamp", "duster", ["It sneezed, and lit.", "It was only waiting to be asked.", "There's a moth on it. It's been waiting for this."], 1.1], ["suds", "d_suds", "vacuum", ["It tastes of Tuesday.", "One got away. It's got a rainbow on. Let it go.", "They pop one at a time. The last one looks around first."], 1.1]]


# ---------------------------------------------------------------- a day of it

func _init() -> void:
	mash = Mash.new()
	mash.r = self
	day = OneDay.new()
	day.r = self
	season = Season.new()
	season.r = self
	bell = Bell.new()
	bell.r = self
	again = Again.new()
	again.r = self
	loose = Loose.new()
	loose.r = self
	trouble = Trouble.new()
	trouble.r = self
	more = More.new()
	more.r = self
	hunch = Hunch.new()
	unlike = Unlike.new()
	doorstep = Doorstep.new()


func hand(game: Game) -> void:
	g = game
	hunch.g = game
	unlike.g = game
	unlike.s = s
	doorstep.g = game
	doorstep.s = s
	mash.g = game
	mash.s = s
	day.g = game
	day.s = s
	season.g = game
	season.s = s
	bell.g = game
	bell.s = s
	again.g = game
	again.s = s
	for q: RefCounted in [loose, trouble, more]:
		q.g = game
		q.s = s


func morning() -> void:
	G.hour = maxf(G.hour, 9.0)
	s.between.wake()
	if not G.flags.has("rooms") or G.flags["rooms"].is_empty():
		deal()
		trouble.deal()
	if s.town.p: s.town.settle()


## Today's rooms, no two the same number.
func deal() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("rounds%d%s" % [int(G.flags.get("rested", 0)), G.called])
	var keys: Array = GUESTS.keys().filter(func(k: String) -> bool: return not loose.has(k)) # those are in the street
	if g.robot and g.robot.only != "" and g.robot.visits == 0 and not g.robot.visitors and not g.robot.regulars and not g.robot.nights: keys = g.robot.only.split(",") # it's been told which ones to look at
	var last: Array = G.flags.get("last_rooms", [])
	var out := []
	var rooms := []
	var back := s.regulars.due(last, rng) if keys.size() > 6 else "" # one of them's for somebody with something going on
	if back != "" and s.regulars.can_come(G.flags.get("due_back", "")) and not G.flags.due_back in last: back = G.flags.due_back # the board said so
	G.flags.erase("due_back")
	for turn in 60:
		var k: String = back if turn == 0 and back != "" else keys[rng.randi() % keys.size()]
		var r: int = s.dreams[k].room
		if r in rooms or k in last and turn < 40: continue
		rooms.append(r)
		out.append({"key": k, "room": r, "seed": rng.randi() % 1000000, "twist": TWISTS.keys()[rng.randi() % TWISTS.size()], "done": false})
		if out.size() == season.rooms(): break
	if G.flags.has("rested") or made_up() > 2: # one of them's got two dreams in it
		var mix := out.filter(func(w: Dictionary) -> bool: return w.key != back) # not the one with something to say
		var q: Dictionary = mix[rng.randi() % mix.size()]
		q["with"] = mash.partner(q.key, rng, out.map(func(w: Dictionary) -> String: return w.key))
		if q["with"] != "": q["plain"] = false
	season.deal(out, rng)
	s.manner.deal(out, rng, back)
	s.between.deal(out)
	loose.fuses(out, rng)
	doorstep.deal(out, rng, back)
	if g.robot and g.robot.mash > 0: g.robot.pair_up(out)
	G.flags["rooms"] = out
	G.flags["last_rooms"] = out.map(func(q: Dictionary) -> String: return q.key)


func doors() -> Array:
	var l: Array = G.flags.get("rooms", []).filter(func(q: Dictionary) -> bool: return not q.done).map(func(q: Dictionary) -> String: return "door%d" % int(q.room))
	return l if not l.is_empty() else ["yourbed"]


func use(id: String) -> void:
	if id == "yourbed":
		if not await s.favors.on_bed(): await to_bed()
		return
	for q: Dictionary in G.flags.rooms:
		if "door%d" % int(q.room) == id and not q.done:
			if await doorstep.knock(q) or not g.playing: return
			var d: Dream = s.dreams[q.key]
			G.hour = maxf(G.hour, 8.5)
			G.flags["round"] = q.duplicate()
			G.flags.round["more"] = true # one that was begun before there were these is the same as it was
			for f: String in G.flags.keys():
				if f.begins_with("r_"): G.flags.erase(f)
			add_steps()
			Sound.play("key")
			s.n = s.index["r_hello"]
			var two: bool = q.get("with", "") != ""
			await g.go("dream_" + d.key, "in", 225.0, d.key, ["Room %d, %s" % [int(q.room), TWISTS[q.twist][0] if not two else "and some of Room %d" % s.dreams[q["with"]].room if s.dreams[q["with"]].room != d.room else "twice"], d.called if not two else Mash.called(d.key, q["with"])])
			await s.begin_step()
			return


func to_bed() -> void:
	if not doors() == ["yourbed"]:
		if await g.ask("You", "There are still rooms to do. %s" % ("They'd keep." if not loose.leaks() else "One of them won't keep. It'll be out in the street by morning."), ["Do them. Up you get.", "Leave them. Goodnight."], 0) == 0: return
	else:
		var early := G.hour < 18.0
		var i := await g.ask("You", "That's everything. The night bell's on the desk, and there's nobody minding it.", ["Goodnight.", "Mind the bell for a bit."] + (["Put your feet up till it's dark."] if early else []) + ["Not yet."], 3 if early else 2)
		if i == 2 and early: await till_dark()
		if i >= 2: return
		if i == 1:
			var was := g.busy # it's to be walked about in
			g.busy = 0
			await bell.start()
			g.busy = was
			if not g.playing: return
	await lie_down()


## There's a good deal that's only out in the evening, and the rooms are done by eleven.
func till_dark() -> void:
	Sound.play("rustle", -8.0)
	await g.ui.fade(1.0, 0.8)
	G.hour = 20.0
	g.stage.relight()
	s.town.settle()
	await g.ui.fade(0.0, 0.8)
	await g.talk([Fresh.of(["You shut your eyes for a minute. The minute had other ideas.", "You watch the light go up the wall, and across the ceiling, and out. It's a good show. It's on every day.", "You put your feet up. They've been asking since breakfast.", "You do nothing at all, for hours. You're surprised how well you do it."])])


## A night's sleep, and everything that goes on in one.
func lie_down() -> void:
	await g.to_bed()
	Sound.play("sleep")
	await g.wait(1.0)
	await g.ui.fade(1.0, 1.0)
	if season.dow() == 6: await season.sum_up()
	await loose.night()
	G.flags.erase("upon")
	G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
	G.flags["rooms"] = []
	G.hour = 9.0
	Sound.play("ring")
	g.you.pose = "stand"
	var n: int = int(G.flags.rested)
	await g.ui.title(season.morning_name(n)[0], season.morning_name(n)[1], 0.05 if g.robot else 2.0, Art.pic("view-" + ["overlook", "main-street", "lobby", "diner", "edge"][n % 5]))
	s.now = s.steps[s.n] # the night bell had its own
	await g.go("town", "bed", 20.0)
	morning()
	s.show_goal() # and it's not saved till everything's been said, or whoever stopped halfway would miss the rest of the morning
	await season.say()
	await loose.morning()
	await trouble.morning()
	await unlike.morning()
	await s.nights.morning()
	s.show_goal()
	s.strays.word()
	s.today.show()
	G.save()


# ---------------------------------------------------------------- a round

func on(key := "") -> bool:
	var r: Dictionary = G.flags.get("round", {})
	return not r.is_empty() and (key == "" or r.key == key)


## What's written down about the dream that's going on, whether it's a round or the story the second time.
func now() -> Dictionary: return G.flags.round if on() else again.now()


func clear_steps() -> void:
	while s.steps[-1].id.begins_with("r_"):
		s.index.erase(s.steps[-1].id)
		s.steps.pop_back()
	for d: Dream in s.dreams.values(): d.guest = d.own # whoever was lent a room has given it back


func add_steps() -> void:
	clear_steps()
	hunch.clear()
	var r: Dictionary = G.flags.round
	var d: Dream = s.dreams[r.key]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(r.seed)
	d.guest = s.manner.sleeper(r, d)
	var lines: Array = GUESTS[r.key] if not r.has("as") else [Visitors.ALL[r["as"]].again, ["It's left just as it was, only better. There's a thank-you on the pillow."]]
	if day.on():
		_put_in(day.steps(rng))
		return
	if mash.on():
		_put_in(mash.steps(rng))
		return
	var out := [{"id": "r_hello", "goal": "See how %s is" % d.guest, "sub": TWISTS[r.twist][1], "at": "@" + d.guest, "do": _say.bind(d.guest, lines[0][rng.randi() % lines[0].size()])}]
	var kinds := ["chase", "clean", "lost", "odd", "count", "race", "stars", "sled"]
	if r.get("more", false): kinds += More.KINDS
	if r.key in Mash.PIECES: # neither's any good if there's a gap in the way
		kinds.erase("race")
		kinds.erase("hide")
	for i in int(r.get("jobs", 3)):
		var k: String = kinds.pop_at(rng.randi() % kinds.size())
		if i < More.only.size(): k = More.only[i]
		out += _job(k, i, rng)
	out.append({"id": "r_bed", "goal": "Make the bed", "at": "bed", "verb": "Make it", "do": _bed.bind(d.guest, lines[1][int(r.seed) / 7 % lines[1].size()])})
	_put_in(s.between.weave(s.regulars.weave(out, r, d), r))


## Steps that happen out in town, on an ordinary day of rounds: "o_0", "o_1" and on.
func put_out(out: Array) -> void:
	for i in out.size():
		var st: Dictionary = out[i]
		st.id = "o_%d" % i
		st.place = "town"
		st.cart = true
		s.index[st.id] = s.steps.size()
		s.steps.append(st)


## Whatever was being seen to in town, left as it was.
func leave_off() -> void:
	chase = null
	trouble.clean()
	doorstep.clean()
	G.flags.erase("fixing")
	G.flags.erase("putting")
	G.flags.erase("upon")
	loose.stop()
	loose.drop_steps()
	s.n = s.index["rest"]
	s.town._part = ""
	await s.begin_step()


## Something's been caught, or found, or finished with.
func loose_go(n: Node3D) -> void:
	if not is_instance_valid(n): return
	var t := n.create_tween()
	t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(n.queue_free)


func _put_in(out: Array) -> void:
	var r: Dictionary = G.flags.round
	for st: Dictionary in out:
		st.place = "dream_" + String(r.key)
		s.index[st.id] = s.steps.size()
		s.steps.append(st)


func _say(_id: String, name_: String, line: String) -> void: await g.talk([[name_, line]])


func _job(k: String, i: Variant, rng: RandomNumberGenerator) -> Array:
	var id := "r_%s%s" % [i, k]
	var a := rng.randi()
	if not day.on() and s.dreams.has(now().get("key", "")): hunch.heard(k, a, s.dreams[now().key].guest)
	if k in More.KINDS: return more.job(k, id, a)
	match k:
		"chase":
			var q: Array = RUNAWAYS[a % RUNAWAYS.size()]
			var n := 5 + a % 5 if not day.on() else 4
			var goal := "Catch %d %s" % [n, q[0]]
			return [{"id": id, "goal": goal, "sub": "They're loose. They're enjoying it.", "start": _start_chase.bind(goal, q, n, a), "live": func(dt: float) -> bool: return chase != null and chase.tick(dt), "bot": func() -> Vector3: return chase.nearest(), "arrow": func() -> Vector3: return chase.nearest() + Vector3(0, 1.8, 0)}]
		"clean":
			var q: Array = MESSES[a % MESSES.size()]
			var ids := [id + "_0", id + "_1", id + "_2"]
			return [{"id": id, "goal": "Clear up %s" % q[0], "sub": "Three of them. Something on the cart'll shift it.", "at": ids, "tool": q[2], "start": _put_mess.bind(ids, q, a), "do": _cleaned.bind(q)}]
		"lost":
			var who_: String = CALLERS[a % CALLERS.size()]
			var q: Array = LOSTS[(a / 16) % LOSTS.size()]
			return [{"id": id, "goal": "See what %s wants" % who_, "at": "@" + who_, "start": _put_caller.bind(who_, a), "do": _asked.bind(who_, q)},
				{"id": id + "_f", "goal": "Find what's lost", "sub": "%s wants %s back." % [who_, q[1]], "at": id + "_f", "verb": "Pick it up", "start": _put_lost.bind(id + "_f", who_, q, a), "do": _found},
				{"id": id + "_b", "goal": "Take it back to %s" % who_, "at": "@" + who_, "start": _put_caller.bind(who_, a), "do": _returned.bind(who_)}]
		"odd":
			var ids := []
			for j in 5: ids.append(id + "_%d" % j)
			return [{"id": id, "goal": "Find the one that's wrong", "sub": "Four of them are fine.", "at": ids, "hide": true, "verb": "This one", "start": _put_odd.bind(id, a), "one": true, "do": _picked.bind(id)}]
		"count":
			var n := 5 + a % 7
			return [{"id": id, "goal": "Count the sheep", "sub": "Then tell %s how many." % s.dreams[now().key].guest, "at": "@" + s.dreams[now().key].guest, "verb": "Tell them", "start": _put_sheep.bind(n, a), "do": _counted.bind(n)}]
		"race":
			return [{"id": id, "goal": "Beat The Squirrel to the flag", "sub": "It's only a bit of fun. It isn't. Go!", "start": _start_race.bind(a), "live": _racing, "bot": _flag, "arrow": func() -> Vector3: return _flag() + Vector3(0, 3.0, 0), "do": _raced}]
		"stars":
			var who_: String = CALLERS[(a + 3) % CALLERS.size()]
			return [{"id": id, "goal": "Help %s with the ceiling" % who_, "sub": "Some of it's come down.", "at": "@" + who_, "start": _put_caller.bind(who_, a), "do": _ceiling.bind(who_, a)}]
	return [{"id": id, "goal": "Try the tea tray", "sub": "There's a hill in the corner. There wasn't before.", "at": id, "verb": "Get on", "start": _put_tray.bind(id, a), "do": _slid}]


## Whatever's big enough in there to stand behind, and not be seen: what it is, how big, and something that can be asked whether a line goes through it.
func _bulk(p: Place) -> Array:
	if g.place != p: return []
	if p.has_meta("bulk"): return p.get_meta("bulk").filter(func(q: Array) -> bool: return is_instance_valid(q[0]))
	var out := []
	var solid := {}
	for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.is_inside_tree() or not m.is_visible_in_tree(): continue
		var box := m.global_transform * m.get_aabb()
		if box.size.y > 2.5 and maxf(box.size.x, box.size.z) > 2.0:
			if not solid.has(m.mesh): solid[m.mesh] = m.mesh.generate_triangle_mesh()
			if solid[m.mesh]: out.append([m, box, solid[m.mesh]])
	p.set_meta("bulk", out)
	return out


## Whether there's something between there and whoever's playing, going by somebody's feet, middle and head.
func _behind(at: Vector3, bulk: Array) -> bool:
	var eye := g.stage.cam.global_basis.z
	var shut := 0
	for y: float in [0.3, 0.9, 1.5]:
		var from := at + Vector3(0, y, 0)
		for q: Array in bulk:
			if not (q[1] as AABB).intersects_segment(from, from + eye * 90.0): continue
			var inv: Transform3D = q[0].global_transform.affine_inverse()
			if (q[2] as TriangleMesh).intersect_ray(inv * from, (inv.basis * eye).normalized()).is_empty(): continue
			shut += 1
			break
	return shut >= 2


## Somewhere that can be walked to and seen, and isn't on top of anything.
func spot(d: Dream, rng: RandomNumberGenerator, taken: Array, apart := 7.0, spare := false) -> Vector3:
	var l := d.nooks()
	var from: Vector3 = d.p.spots["in"] if on() or g.place != d.p else g.you.position
	var big := _bulk(d.p)
	for turn in 160:
		var at := Vector3(rng.randf_range(3, d.p.w - 3), 0, rng.randf_range(3, d.p.d - 3))
		if not l.is_empty():
			var q: Array = l[rng.randi() % l.size()]
			at = Vector3(q[0] + rng.randf_range(-q[2], q[2]), 0, q[1] + rng.randf_range(-q[2], q[2]))
		if d.p.floor_at(at) <= Place.NONE + 1.0 or d.p.hits(at, 0.9): continue
		var near := apart * (1.0 - turn / 200.0)
		if taken.any(func(q: Vector3) -> bool: return q.distance_to(at) < near): continue
		if turn < 110 and _behind(Vector3(at.x, d.p.floor_at(at), at.z), big): continue # nobody wants to look for it by ear
		if l.is_empty():
			var way := d.p.path(from, at)
			if way.is_empty() or way[-1].distance_to(at) > 0.36: continue # any farther, and it could be the other side of a drop
		taken.append(at)
		return at
	if spare: return Vector3.INF
	print("NOWHERE TO PUT IT in ", d.key)
	return d.p.nearest_free(from)


func _spots(n: int, seed_: int, apart := 7.0, more := 0) -> Array: # and some more to pick from, if there's the room
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var d := s.dream()
	var taken := [d.p.spots["in"]]
	for id: String in ["bed", "@" + d.guest]:
		if d.p.things.has(id): taken.append(d.p.things[id].at * Vector3(1, 0, 1))
	var out := []
	for i in n: out.append(spot(d, rng, taken, apart))
	for i in more:
		var at := spot(d, rng, taken, apart, true)
		if at == Vector3.INF: break
		out.append(at)
	return out


## The first `n` of these, but for any that'd be a hike: round a hill and up it, say. Then it's whichever's the least of one.
func _handy(l: Array, n: int) -> Array:
	var out := []
	var from := g.you.position
	for i in n:
		var next: Vector3 = l[0]
		if g.place.trek(from, next) > 60.0:
			var best := INF
			for at: Vector3 in l:
				var d := g.place.trek(from, at)
				if d < best:
					best = d
					next = at
		l.erase(next)
		out.append(next)
		from = next
	return out


## All in the one piece of it, where a dream's in pieces, since nothing says which piece to look in: the piece you're on.
func _together(n: int, seed_: int) -> Array:
	var d := s.dream()
	var here := {}
	for q: Array in d.nooks(): here[(Vector3(q[0], 0, q[1])).distance_to(g.you.position * Vector3(1, 0, 1))] = q
	if here.is_empty(): return _handy(_spots(n, seed_, 7.0, n * 2), n)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var out := []
	var ways: Array = here.keys()
	ways.sort()
	for far: float in ways: # if it's too full, the next one
		var q: Array = here[far]
		out = []
		for turn in 200:
			var at := Vector3(q[0] + rng.randf_range(-q[2], q[2]), 0, q[1] + rng.randf_range(-q[2], q[2]))
			if d.p.floor_at(at) <= Place.NONE + 1.0 or d.p.hits(at, 0.9): continue
			if out.any(func(o: Vector3) -> bool: return o.distance_to(at) < 1.9): continue
			if d.p.things.values().any(func(t: Dictionary) -> bool: return t.get("use", true) and (t.at * Vector3(1, 0, 1)).distance_to(at) < 1.7): continue
			out.append(at)
			if out.size() == n: return out
	return _handy(_spots(n, seed_, 7.0, n * 2), n)


## Somewhere to stand that nobody's standing in already.
func by_nobody(seed_: int) -> Vector3:
	var at := Vector3.ZERO
	for i in 8:
		at = _spots(1, seed_ + i * 101)[0]
		if not g.place.things.keys().any(func(id: String) -> bool: return id.begins_with("@") and (g.place.things[id].at * Vector3(1, 0, 1)).distance_to(at) < 2.4): break
	return at


## The weather in there, and anything else that's to do with this time and no other.
func dress(d: Dream) -> void:
	if not on(): again.dress(d)
	else:
		chase = null
		_things = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = int(now().seed) + 7
	if mash.on():
		mash.dress(d)
		if not day.on(): return
	match String(now().twist):
		"night":
			d.p.glow *= 0.5
			d.p.tint = Color("5a70c0")
			for i in 14: d.add("d_lampwave", rng.randf_range(2, d.p.w - 2), rng.randf_range(2, d.p.d - 2), i * 30, {"c": ["ffce80", "8ae0ff", "ffa0d0"][i % 3]}, {"s": 1.2}) if d.nooks().is_empty() else null
		"gold":
			d.p.tint = Color("e0b060")
			d.p.light = d.p.light.merged({"sun": Color("ffcf60"), "sat": 1.25}, true)
		"stars":
			d.p.light = d.p.light.merged({"bg": Color("080a22")}, true)
			for i in 60: d.add("d_star", rng.randf_range(0, d.p.w), rng.randf_range(0, d.p.d), i * 40, {"c": ["ffe08a", "8af0ff", "ffa0e0"][i % 3], "s": 0.9}, {"y": 0.0}).position.y = rng.randf_range(4.0, 11.0)
		"bubbles":
			d.p.tint = Color("50a0c0")
			d.p.light = d.p.light.merged({"bg": Color("0a3040")}, true)
			for i in 30: d.add("d_bubbles", rng.randf_range(0, d.p.w), rng.randf_range(0, d.p.d), i * 30, {}, {"s": 1.3})
			for i in 9: d.add("d_card", rng.randf_range(0, d.p.w), rng.randf_range(0, d.p.d), i * 37, {"c": ["ff9a4a", "8ae0ff", "ffe06a"][i % 3], "g": 0.4, "y": 0.02, "s": 1.6, "hang": false}, {}).position.y = rng.randf_range(4, 8)


func after_go() -> void:
	if on():
		season.strew()
		if again.on() and not day.on(): again.leave_note()
	elif again.on() and s.dreams.has(G.place.trim_prefix("dream_")): again.arrive()
	else: return
	if day.on(): day.arrive()
	if mash.on():
		mash.arrive()
		if not day.on(): return
	match String(now().twist):
		"small": g.you.scale = Vector3.ONE * g.you.tall * 0.5
		"big": g.you.scale = Vector3.ONE * g.you.tall * 1.9
		"quick": g.boost = 1.6
		"sheep":
			if _things.has("flock"): return
			_things["flock"] = null
			var l := _spots(9, int(now().seed) + 11, 3.0)
			for i in l.size():
				var n := s.dream().add("d_sheep", l[i].x, l[i].z, i * 50, {"n": 0, "hat": i % 4}, {"id": "r_flock%d" % i, "name": "A sheep", "look": ["Baa.", "It's only passing through.", "It'd rather not be counted. It's its day off."][i % 3], "free": true})
				n.set_meta("always", true)


# ---------------------------------------------------------------- the jobs

func _clock_or(kind: String, i: int) -> Array:
	return ["d_ringing", {}] if kind == "clock_" else [kind, {"c": Dreamy.hue(i * 0.21).to_html(false), "n": i, "r": 0.4, "s": 1.0, "lit": 0, "face": 1}]


func _start_chase(goal: String, q: Array, n: int, a: int) -> void:
	if chase and not chase.left.is_empty() and is_instance_valid(chase.left[0][0]): return
	var size: float = {"d_mitten": 0.6, "d_whale": 0.28, "d_toast": 0.5, "clock_": 0.7, "d_globe": 1.4, "d_oddsock": 1.3}.get(q[1], 1.2)
	chase = Chase.on(g, goal, _handy(_spots(n, a, 5.0, n * 2), n), func(i: int, at: Vector3) -> Node3D:
		var k := _clock_or(q[1], i)
		return s.dream().add(k[0], at.x, at.z, i * 50, k[1], {"s": size, "y": 0.4 if q[1] in ["d_whale", "d_star"] else 0.0}), q[2] + ["Come here. Come here.", "It's laughing at me.", "That one gave itself up.", "Gotcha."], 3.4 + (a % 3) * 0.5)


func _put_mess(ids: Array, q: Array, a: int) -> void:
	var l := _spots(3, a)
	for i in 3:
		if G.did(String(ids[i]).left(-2) + ":" + ids[i]) or g.place.things.has(ids[i]): continue
		s.dream().add(q[1], l[i].x, l[i].z, i * 60, {"n": i, "w": 4.0}, {"id": ids[i], "name": String(q[0]).capitalize(), "fix": true, "free": true, "s": q[4], "look": "It's %s. It's looking at you as if you started it." % q[0]})
		g.place.things[ids[i]].reach = 2.8


func _cleaned(id: String, q: Array) -> void:
	Sound.play("fizz")
	g.bark(q[3][int(id.right(1)) % q[3].size()])
	s.dream().gone(id)
	await g.wait(0.4)


func _put_caller(who_: String, a: int) -> void:
	if g.place.things.has("@" + who_): return
	var at := by_nobody(a + 5)
	s.dream().being(who_, at.x, at.z, 45, 1.2)
	g.place.things["@" + who_].reach = 2.6


func _asked(_id: String, who_: String, q: Array) -> void:
	await g.talk([[who_, Callers.by(who_, "hi")], [who_, "I've lost %s. %s" % [q[1], q[2]]]])


func _put_lost(id: String, who_: String, q: Array, a: int) -> void:
	_put_caller(who_, a)
	if g.place.things.has(id): return
	var at: Vector3 = _spots(4, a + 9, 14.0)[3]
	s.dream().add(q[0], at.x, at.z, 40, {"c": "ffb04a", "n": 1}, {"id": id, "name": String(q[1]).capitalize(), "free": true, "s": 1.2})


func _found(id: String) -> void:
	Sound.play("item")
	g.bark("There you are.")
	s.dream().gone(id)
	await g.wait(0.3)


func _returned(_id: String, who_: String) -> void:
	g.tip(1.5)
	await g.talk([[who_, Callers.by(who_, "got")]])


func _put_odd(id: String, a: int) -> void:
	_odd = a % 5
	if g.place.things.has(id + "_0"): return
	var l := _together(5, a + 13)
	var kind := (a / 8) % 4
	for i in 5:
		var o := [{"n": 8, "hat": 1}, {"c": "ff7ab0", "face": 1}, {"n": 2, "face": 0}, {"n": 1}][kind] as Dictionary
		var bad := i == _odd
		if bad: o = [{"n": 8, "hat": 2}, {"c": "ff7ab0"}, {"n": 5, "face": 0}, {"n": 2}][kind]
		s.dream().add(["d_sheep", "d_mitten", "d_oddsock", "d_fruit"][kind], l[i].x, l[i].z, 45, o, {"id": id + "_%d" % i, "name": ["A sheep", "A mitten", "A sock", "Some fruit"][kind], "free": true, "s": [1.3, 1.0, 1.8, 1.0][kind], "look": "."})


func _picked(id: String, step: String) -> void:
	if id != step + "_%d" % _odd:
		Sound.play("bad")
		await g.talk([["It says it's perfectly normal, and it's a bit hurt.", "No. It's just got one of those faces.", "It's fine. It's you that's odd, it says."][randi() % 3]])
		G.flags.erase(step + ":" + id)
		return
	Sound.play("win", -4.0)
	g.tip(1.25)
	await g.talk([Fresh.of(["That's the one. It wasn't from this dream at all. It thanks you, and goes and finds its own.", "It goes pink. It says it was only visiting, and how did you know, and was it the shoes.", "\"Drat,\" it says. It had been in there since Tuesday. It was about to be elected.", "It owns up at once. The others say they knew. They were being polite.", "It says it's here with a friend. You both look for the friend. It says it'll wait outside."])])
	for i in 5: s.dream().gone(step + "_%d" % i)
	G.done("odd_right")


func _put_sheep(n: int, a: int) -> void:
	if _things.has("count"): return
	_things["count"] = null
	for i in 9: s.dream().gone("r_flock%d" % i) # they'd only muddle it
	_live_here(false)
	var l := _handy(_spots(n, a + 17, 4.0, n), n)
	for i in n: s.dream().add("d_sheep", l[i].x, l[i].z, i * 50, {"n": 0, "hat": [0, 0, 2, 0, 3][i % 5]}, {"id": "r_sheep%d" % i, "name": "A sheep", "look": "It holds very still, so as to be fair.", "free": true, "s": 1.2})


## The Night Train's got five of its own, and they've been counted.
func _live_here(yes: bool) -> void:
	for i in range(1, 6): if s.dream().p.things.has("sheep%d" % i): s.dream().node("sheep%d" % i).visible = yes


func _counted(_id: String, n: int) -> void:
	var lo := maxi(3, n - 1 - n % 3)
	var l := range(lo, lo + 4)
	var who_: String = s.dreams[now().key].guest
	var i := await g.ask(who_, "How many was it?" if who_ != "Biscuit" else "HOW MANY? I COUNTED ONE, AND THEN A LOT.", l.map(func(q: int) -> String: return "%d." % q))
	if int(l[i]) == n or g.robot:
		g.tip(2.0)
		await g.talk([Fresh.of(["Right on the nose. There's a small, woolly cheer.", "Exactly right. They check, by counting you.", "That's all of them. One puts its hand down. It had a question, but it's gone."])])
	else: await g.talk([Fresh.of(["It was %d. One of them says it was behind a thing. They don't mind. They've dropped off.", "It was %d. Two of them were standing very close together. They've got nothing to say about it."]) % n])
	for k in n: s.dream().gone("r_sheep%d" % k)
	_live_here(true)


func _flag() -> Vector3: return _things["flag"].position * Vector3(1, 0, 1) if is_instance_valid(_things.get("flag")) else g.you.position


func _start_race(a: int) -> void:
	if _things.has("flag"): return
	var l := _spots(12, a + 21, 5.0)
	var best: Vector3 = l[0]
	for q: Vector3 in l:
		if absf(q.distance_to(g.you.position) - 32.0) < absf(best.distance_to(g.you.position) - 32.0): best = q
	_things["flag"] = s.dream().add("d_flagpole", best.x, best.z, 45, {})
	var way := g.place.path(g.you.position, best)
	var from := g.place.nearest_free(g.you.position + Vector3(1.5, 0, -1.5))
	_things["runner"] = s.dream().add("d_squirrel", from.x, from.z, 0, {}, {"s": 0.5})
	_things["way"] = way
	_race = 0.0
	Sound.play("chitter")
	if g.robot == null: g.bark("Ready? No? GO!", _things["runner"], 2.6)


func _racing(dt: float) -> bool:
	if not is_instance_valid(_things.get("runner")): return false
	var way: PackedVector3Array = _things.way
	var long := 0.0
	for i in range(1, way.size()): long += way[i].distance_to(way[i - 1])
	_race += dt * Settings.by(4.9, 5.7) / maxf(long, 1.0)
	var to := clampf(_race, 0, 1) * long
	var n: Node3D = _things.runner
	for i in range(1, way.size()):
		var part := way[i].distance_to(way[i - 1])
		if to <= part:
			var at := way[i - 1].lerp(way[i], to / maxf(part, 0.001))
			n.rotation.y = atan2(way[i].x - way[i - 1].x, way[i].z - way[i - 1].z)
			n.position = Vector3(at.x, g.place.floor_at(at) + absf(sin(_t * 12.0)) * 0.4, at.z)
			break
		to -= part
	return _flag().distance_to(g.you.position * Vector3(1, 0, 1)) < 1.8


func _raced(_id: String) -> void:
	if _race < 1.0:
		g.tip(2.5)
		Sound.play("cheer")
		await g.talk([["The Squirrel", Fresh.of(["Oh, well done. I let you. I didn't. How did you do that?", "That was my second fastest. I was saving the other one. I'm still saving it.", "You cut a corner! There isn't a corner. ...There was one, and you've cut it!", "I'd like to see your knees. I'd like to know what's in those."])]])
	else: await g.talk([["The Squirrel", Fresh.of(["There you are! I've had a sandwich. Same time tomorrow?", "Is that you? I'd nearly retired!", "You had me worried, in the middle. No. I had me worried. I tripped. I got up again."])]])
	for k: String in ["runner", "flag"]:
		if is_instance_valid(_things.get(k)): s.dream().grow(_things[k], 0.0, 0.4)


func _ceiling(_id: String, who_: String, a: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = a
	var q: Array = SHAPES[a % SHAPES.size()]
	var pts: Array = q[1].map(func(v: Array) -> Vector2: return Vector2(v[0], v[1]))
	await g.talk([[who_, Callers.by(who_, "sky")]])
	await g.play(Small.Stars.new({"head": "Join them up", "name": q[0], "stars": pts, "art": [pts + [pts[0]]]}))
	g.tip(1.75)
	await g.talk([[who_, q[2]]])


const SHAPES := [["The Lesser Teapot", [[0.2, 0.3], [0.05, 0.5], [0.25, 0.7], [0.3, 0.95], [0.7, 0.95], [0.78, 0.6], [0.98, 0.35], [0.7, 0.3], [0.45, 0.1]], "The Teapot! It pours to the west. That's why it's damp."], ["The Bed, Unmade", [[0.05, 0.2], [0.08, 0.9], [0.3, 0.7], [0.9, 0.75], [0.95, 0.95], [0.97, 0.5], [0.5, 0.4], [0.2, 0.45]], "The Bed. Sailors used to steer by it. They were very late."],
	["The Goose", [[0.1, 0.35], [0.22, 0.2], [0.3, 0.55], [0.5, 0.6], [0.95, 0.35], [0.8, 0.8], [0.55, 0.92], [0.3, 0.8], [0.18, 0.4]], "It's a goose. It was always going to be a goose."], ["The Left Shoe", [[0.15, 0.05], [0.15, 0.7], [0.1, 0.95], [0.9, 0.95], [0.92, 0.7], [0.55, 0.55], [0.45, 0.05]], "The Left Shoe. Nobody's found the right one. They've got telescopes."],
	["The Key to Something", [[0.05, 0.4], [0.2, 0.15], [0.35, 0.4], [0.95, 0.42], [0.95, 0.75], [0.82, 0.6], [0.7, 0.75], [0.6, 0.58], [0.2, 0.7]], "It's a key. It's got a number on it. It's too far away to read."], ["The Second Mesa", [[0.05, 0.95], [0.2, 0.3], [0.42, 0.28], [0.5, 0.7], [0.6, 0.35], [0.85, 0.32], [0.98, 0.95]], "Two hills. Nobody ever steered by it. You'd only have hit the hills."]]


func _put_tray(id: String, a: int) -> void:
	if g.place.things.has(id): return
	var at: Vector3 = _spots(1, a + 29)[0]
	s.dream().add("d_tray", at.x, at.z, 45, {}, {"id": id, "name": "A tea tray", "free": true})


func _slid(id: String) -> void:
	var how := await g.play(Small.Sled.new({"head": "A short cut", "what": "Mittens"}))
	g.tip(1.0 + snappedf(how * 3.0, 0.25))
	Sound.play("land")
	await g.talk([Fresh.of(["You come out where you went in, going rather fast.", "You come out where you went in, sitting up very straight, as if it had been your idea.", "You come out where you went in. Your left shoe comes out after you.", "You come out where you went in. You'd like to go again. You don't say so."]) if how < 0.7 else "You come out where you went in, wearing most of the mittens."])
	s.dream().gone(id)


func _bed(_id: String, name_: String, line: String) -> void:
	if not mash.on(): await hunch.ask()
	await s.dream().tuck(finish.bind(name_, line))


func finish(name_: String, line: String) -> void:
	var r: Dictionary = G.flags.round
	for q: Dictionary in G.flags.rooms:
		if q.key == r.key: q.done = true
	var two := mash.on()
	season.did_room()
	G.flags["made_up"] = int(G.flags.get("made_up", 0)) + 1
	clear_steps()
	s.n = s.index["rest"]
	s.now = s.steps[s.n]
	G.step_id = "rest"
	await g.go("town", "door%d" % int(r.room), 20.0)
	if not await s.regulars.bye(r): await g.talk([[name_, line]] if not r.has("as") else [line])
	await s.between.bye(r)
	s.manner.tips()
	if two: await mash.morning_after()
	G.flags["round"] = {}
	g.tip(4.0 + int(r.seed) % 9 * 0.75)
	if int(G.flags.made_up) % 3 == 0: g.postcard()
	await s.begin_step()
	await loose.tick_over()
	s.show_goal()
	G.save()


func tick(dt: float) -> void:
	_t += dt
	day.tick(dt)
	bell.tick(dt)
	loose.tick(dt)
	unlike.tick(dt)
	doorstep.tick(dt)
	trouble.tick(dt)


## How many beds have been made since the story paused for breath.
func made_up() -> int: return int(G.flags.get("made_up", 0))
