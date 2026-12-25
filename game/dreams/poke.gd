class_name Poke
extends RefCounted
## What comes of trying the cart's tools on things nobody asked you to. Whatever it is feels it, too: it's shivered, or flattened, or nearly gone up the hose.

## By dream, then by what it is. Somebody with an "@" says it themselves, unless it starts with a "*".
const ALL := {
	"breakfast": {
		"@Sunny": {"duster": "Ooh. That's going to make me go all frilly at the edges."},
		"@Harlan": {"spray": "Lemon? On EGGS? Get out of my room.", "duster": "*He laughs in his sleep. He'd deny it, awake. He'd deny being asleep."},
		"@The Little Pancake": {"spray": "I'd rather it was syrup. I'm not complaining. I'm putting it in the suggestion box."},
		"@The Bell": {"iron": "(ding) That's the nicest thing anybody's done to my skirt."},
		"butter": {"iron": "You iron the butter. For about four seconds there's never been a smoother butter. Then there isn't a butter.", "vacuum": "It goes up the hose like a letter. The vacuum's very quiet. It's savoring it."},
		"pepper": {"duster": "You dust the pepper. You'll be sneezing till Easter.", "vacuum": "The vacuum sneezes. You didn't know it could."},
		"salt": {"duster": "Some goes over your shoulder. That's lucky. Some goes in your shoe. That isn't."},
		"cup": {"spray": "Coffee with a twist. Somebody in the city's charging nine dollars for that."}},
	"dog": {
		"@Biscuit": {"duster": "*His leg starts going. He can't help it. Neither can you.", "vacuum": "*He barks at it. He has always barked at it. One day it'll leave, and he'll have won.", "spray": "*He sneezes, shakes, and looks at you as if you'd told him about baths.", "iron": "*He leans on it. He leans on everything. He's warm and he's flat, and it's the best day of his life."},
		"@The Squirrel": {"vacuum": "*It looks at the vacuum. It looks at you. It's got plans for BOTH of you."},
		"@The Boots": {"duster": "*They stamp. There's nobody in them, and they're still ticklish.", "spray": "*They come up lovely. They walk up and down a bit, to be looked at."},
		"hydrant": {"duster": "Biscuit's got four years of messages on that. You've just deleted Tuesday."},
		"mail": {"vacuum": "One postcard, and a catalog. The vacuum keeps the catalog."},
		"basket": {"vacuum": "You could knit another Biscuit out of that. You put it back. He's saving it."}},
	"laundry": {
		"@The Moon": {"duster": "Not the craters. Not the CRATERS. All right, one more.", "spray": "That's the first weather I've ever had."},
		"@Professor Abara": {"iron": "Just the elbows, dear. They've been on a telescope for forty years."},
		"@The Sock": {"spray": "I'm not DIRTY. I'm TRAVELED."},
		"drum0": {"vacuum": "You've vacuumed Mars. There's a rover up there with nothing to do now."},
		"drum1": {"iron": "You do a stripe. There are a lot more stripes. You see why nobody's started."},
		"drum2": {"spray": "It's raining on Neptune. It's always raining on Neptune. Today it's lemons."},
		"drum3": {"duster": "Somebody in there laughs. Now it's Somewhere With A Laugh."},
		"drum4": {"duster": "It's heard all of those, too."},
		"drum5": {"spray": "Fsssss. The spray's gone before it gets there. It likes the thought."}},
	"luggage": {
		"@Odette": {"iron": "I've got a jacket that doesn't crease. It took me thirty countries to find it. It's horrible.", "duster": "Is that allowed in the cabin?"},
		"@The Case": {"duster": "Hum. Hum-hum. HUM. Not the handle, I'll come open!", "spray": "Is that from a hotel? I've got four hundred of those."},
		"c1": {"vacuum": "\"SEE?\" says the smaller one, inside. \"It's started AGAIN.\""},
		"c3": {"duster": "\"I SAID it's occupied!\" says the case. Then, \"...Down a bit.\""},
		"c4": {"spray": "It comes up by about an inch. You'd better not do that again, it's carry-on."},
		"c6": {"duster": "Under the dust it's got a sticker. ROUND TRIP, it says. It's very proud of that."},
		"cat": {"duster": "It opens one eye. It weighs you. You're found to be a chair.", "vacuum": "It's slept through eleven thousand flights. It isn't going to get up for a hose."},
		"board": {"spray": "The letters run. LISBON's gone to NOB SLI. There's already a line for it."}},
	"phones": {
		"@Theo": {"vacuum": "Is it for me? If it's for me, I'm out.", "iron": "I'm lying low. Any lower and you could do both sides."},
		"@The Operator": {"duster": "One moment, caller, I'm being... hee... I'm being DUSTED."},
		"red": {"spray": "It's shinier. Somebody very important's going to say, \"Has this been CLEANED?\""},
		"big": {"vacuum": "You vacuum up a sentence somebody never finished. It was, \"Anyway, I'd better let you\"."}},
	"opera": {
		"@Iggy": {"vacuum": "UNHAND my FRILLS!", "duster": "Is it in the script? Then it's in the script NOW. Again! With FEELING!"},
		"@The Prompter": {"spray": "(whispering) Your line is, \"Sorry\"."},
		"whale": {"duster": "It's two people in there. You can hear them. \"Is that you?\" \"I thought it was YOU.\"", "iron": "It's plywood. It's the best-pressed plywood in the business."},
		"piano": {"duster": "Plink, plonk, plinkety. You've dusted a waltz."},
		"tache": {"iron": "You iron the mustache. It curls. It's twice the villain it was.", "vacuum": "Thup. The vacuum's got a mustache now. It thinks it's undercover."},
		"hat": {"iron": "It was a top hat. It's a beret. It's gone up in the world by coming down."},
		"sea": {"iron": "Dead calm. The whale sits down."},
		"welcome": {"duster": "\"I do BEG your pardon,\" says the lamp. \"...Both sides, please.\""}},
	"tide": {
		"@Leon": {"iron": "These trunks have been to every beach in Ohio. That's four. Leave the creases, they're souvenirs.", "vacuum": "You'd have to do the whole beach. ...Would you?"},
		"@The Whale": {"duster": "*It holds its breath. It goes on holding it. Then the tablecloth gets very wet.", "spray": "Oh, you've brought me some WATER. How kind."},
		"boat0": {"iron": "It's a letter again. \"Dear Leon,\" it says. You fold it back before you've read it."},
		"bigchair": {"duster": "You've only done one leg, and you're ready for lunch."}},
	"train": {
		"@Dotty": {"iron": "Mind the cape, it's got a secret pocket. It's got a secret SANDWICH.", "vacuum": "That's evidence! ...Actually, that's crackers."},
		"@The Eleventh Sheep": {"duster": "I'm trying to be COUNTED. You're making me go in and out.", "vacuum": "NO! I've SEEN what you do to fluff!"},
		"loco": {"spray": "It goes \"toot\", very quietly, in a shower cap sort of way.", "duster": "It's got a tickle in its chimney. A small around cloud comes out, and apologizes."},
		"firebox": {"iron": "You warm the iron on it. Nobody's ever thought to say thank you to the iron."},
		"sheep1": {"vacuum": "\"One,\" says the vacuum. It's feeling sleepy."},
		"piano": {"duster": "It plays the bit from the film where somebody's tied to the track. Everybody looks at the track."}},
	"jelly": {
		"@Imani": {"spray": "Is that LEMON? Do that bit of floor! We'll have a lemon BIT!", "iron": "Not near the FLOOR! I LIVE on that!"},
		"@The Canyon": {"iron": "Mm-MM. (it'd melt. It isn't joking.)"},
		"@The Cherries": {"duster": "Us FIRST! No, US!"},
		"@The Grapes": {"vacuum": "One at a TIME! There's a STALK!"},
		"@The Pineapple": {"duster": "Try it. Go on. I'm all elbows.", "iron": "I've been this shape since BEFORE there were irons."},
		"spoon": {"spray": "You can see yourself in it, upside down. You both look as if you're enjoying it."}},
	"mountain": {
		"@Flo": {"duster": "Is that DOWN? Goose or duck? What's it rated to?", "vacuum": "Leave the crumbs! I navigate by those!"},
		"@The Left Mitten": {"duster": "Hee! That's my palm! That's all PALM!"},
		"@The Right Mitten": {"iron": "Ooh, toasty. I'll shut the door. I can't let go of the door. Ooh, toasty.", "duster": "I can't scratch it! I've only got a THUMB!"},
		"lodge": {"vacuum": "It's got a mat that says WIPE YOUR PEAKS."},
		"tray": {"iron": "A hot tray. That's either breakfast in bed or the fastest way down."}},
	"gameshow": {
		"@Burt": {"duster": "Is this part of it? Do I say \"higher\"?", "vacuum": "I'll take the money!"},
		"@The Host": {"iron": "And there's the STEAM, folks! That means it's time for... what DOES that mean?", "spray": "A FINE mist! A lovely, lovely mist! Give it a HAND!"},
		"camera": {"duster": "Millions of people at home wonder why they've gone fluffy."},
		"wheel": {"duster": "Tick, tick, tick, tick. It lands on FEATHERS. That wasn't on it before."},
		"door_red": {"iron": "Now it's a warm door. Everybody in the crowd shouts, \"WARMER!\""},
		"welcome": {"spray": "\"That's me for the year,\" says the cactus. \"Thanks.\""}},
	"roller": {
		"@June": {"vacuum": "It's got better edges than you have.", "iron": "Do NOT touch the sequins. They're load-bearing."},
		"@The Judges": {"duster": "*Ten. Ten. Ten. It's the first thing they've ever agreed on."},
		"ball": {"duster": "Four hundred tiny mirrors, and in every one there's you, with a duster, having a lovely time."},
		"juke": {"duster": "It hiccups, and plays the B side. It's been too shy to, till now."},
		"skate": {"vacuum": "They're both on wheels. They go around twice before you can get them apart."},
		"glitter0": {"duster": "You've made it worse. You've made it GLORIOUS, but you've made it worse."},
		"welcome": {"spray": "\"I squeak because I'm EXCITED,\" says the skate. \"It isn't the wheels.\""}},
	"library": {
		"@Vera": {"vacuum": "Take the adverbs. Quietly. Nobody'll miss them.", "duster": "Is this what they mean by a light touch?"},
		"@The Librarian": {"iron": "(a very small smile) The spine, please. Thank you. That is overdue."},
		"desk": {"spray": "There's a ring where a mug's been. You leave it. It's the best thing anybody's written on there."},
		"gap": {"vacuum": "You vacuum the gap. There's more gap."},
		"page0": {"iron": "It's a lot less gripping, flat. You put some creases back in."}},
	"choir": {
		"@Mavis": {"duster": "Not my ears, dear, they're borrowed. ...They're MINE. Well, not my ears, all the same.", "spray": "It's good for the voice, lemon. You want honey with it. And a goat."},
		"@The Smallest Mountain": {"spray": "Is that a WATERFALL? Have I got a waterfall? MOM! I'VE GOT A WATERFALL!"},
		"singer0": {"duster": "The bass laughs. You feel it in your fillings. Four counties go and look at the boiler."},
		"singer2": {"duster": "The tenor goes up half a step, and wants everybody to know."},
		"singer3": {"iron": "She holds the note. She holds it flat. That's your fault."},
		"stand": {"iron": "It's nice and flat. \"FLAT?\" says a mountain."}},
	"quarry": {
		"@Sol": {"vacuum": "(whispering) Is there a setting between that and off?", "spray": "(whispering) Good. Now I smell like a hedge. A CLEAN hedge."},
		"@The Foreman": {"duster": "(whispering) Hee. (louder) HEE. (whispering) I'm writing myself up for that."},
		"crane": {"duster": "It's a long way up. You do the ankles."},
		"hide": {"iron": "It's meant to look like a bush. Now it looks like a bush with an interview."}},
	"weather": {
		"@The Cashier": {"duster": "Oh! Now I'm going to DRIZZLE. Clear the aisle!"},
		"@The Little Cloud": {"vacuum": "*He wraps himself around you and won't come out. You turn it off. You have to promise.", "iron": "*He goes thin, and a bit sunny. He's got it from his mother's side.", "duster": "*He giggles. It rains on one of your shoes."},
		"@Aldo": {"duster": "Lovely. Is it a breeze? Don't tell me. Let me think it's a breeze.", "vacuum": "Take the pollen. Take ALL of the pollen."},
		"brolly0": {"spray": "It opens. It's been waiting to be asked."},
		"tillbox": {"duster": "Ding! It gives you change. It's four snowflakes, and a warm front with a hole in it."}},
	"cake": {
		"@Reggie": {"duster": "I'm not CRYING. It's icing. It got in my cravat.", "vacuum": "Not the crumbs! The crumbs are FAMILY."},
		"@The Bride": {"duster": "Down here. No, there. Do you KNOW how long I've stood with my arm like this?", "iron": "It's ROYAL icing. You don't iron it, you curtsy to it."},
		"@The Groom": {"spray": "I'm going SHINY! Is that good? Darling, am I meant to be SHINY?"},
		"candle0": {"vacuum": "Phwup. The vacuum makes a wish. It won't tell you. It's hopeful, though."},
		"welcome": {"duster": "\"That's my SUGAR!\" says the bun. \"I'm not DRESSED!\""}},
	"golf": {
		"@Lou": {"vacuum": "You keep that away from my divots.", "iron": "You're holding it backward. I've seen folks win with it backward."},
		"castle": {"duster": "Somebody small holds up a card. It says THANK YOU. They turn it over. It says SHH."},
		"mill": {"duster": "You get one sail. You wait. You get the next one. It could go on like this all day, and be very happy."},
		"volcano": {"iron": "You both let off some steam. It's a relief to have somebody who understands.", "spray": "Hisssss. It smells like a hot lemon drink. It must have a cold."},
		"ball": {"iron": "It's got three hundred dimples, and you've done one. It's smiling on the other side.", "duster": "It rolls over, to have its other side done."},
		"dip": {"vacuum": "There's no sand to get up. There's only some very flat grass, and a leaf."}},
	"socks": {
		"@Doris": {"duster": "You want to keep that away from the wool, dear. They'll talk.", "iron": "That's it, dear. Hot iron, damp cloth."},
		"@The Moth": {"iron": "A HOT TOWEL. At LAST. Somebody who knows how to run a dining room."},
		"needles": {"duster": "Click. Click. Click-HEE. Click. You've made it drop a stitch. There'll be a wiggle in somebody's scarf."},
		"drawer": {"spray": "It'll be lovely and fresh for whoever it is that isn't coming."},
		"basket": {"duster": "Eleven socks giggle, and pretend it was the basket."},
		"welcome": {"iron": "\"Is this what being a PAIR is like?\" says the sock. \"It's so WARM.\""}},
	"clock": {
		"@The Clock": {"duster": "Hee. You've made me go tock-tick.", "spray": "Lemon! I'm FRESH! I'm a fresh eleven o'clock!", "vacuum": "Careful. I've only got so many seconds."},
		"@Walt": {"duster": "That's the wrong tool. It's a good tool. It's just the wrong one.", "vacuum": "There's a spring down there somewhere. If it goes \"ping\", that's mine.", "iron": "Never had a flat hat before. Hm."},
		"num8": {"iron": "You flatten the 8. It lies down. It goes on forever, now.", "duster": "It's all waist. It's very ticklish."},
		"num6": {"spray": "It turns over to do its back. Now it's a 9. There's a row about it."},
		"num11": {"duster": "You do one, and then you do the other one. It's only fair."},
		"tools": {"duster": "Every one's got its own place, and there's the shape of it drawn on the board. There's one shape with nothing in it. It's a sandwich."},
		"boat": {"spray": "She's not been wet before. She's thrilled."}},
	"pears": {
		"@Gil": {"spray": "Is that from the DISPLAY? That's a TESTER!", "iron": "Do the banner! No, do ME! No, do the banner!"},
		"@The Largest Pear": {"duster": "Ooh. Nobody's been up HERE with a feather since I was a blossom."},
		"stall": {"vacuum": "The vacuum picks up a price tag. It says FIVE CENTS. You'd have thought it was worth more than that. So would the vacuum."},
		"scales": {"iron": "It says it weighs eleven pounds. It's only being polite."},
		"bouncer": {"duster": "Boing. Hee. Boing. It's the only fruit you've met with a laugh."},
		"welcome": {"iron": "\"That's pear BUTTER,\" says the pear. \"That's a different STALL.\""}},
	"exam": {
		"@The Proctor": {"spray": "Tk. That is. Tk. Oiling a witness.", "iron": "Tk. I am. Tk. Always. Tk. Pressed. For time."},
		"@Dr. Lindqvist": {"duster": "This is GOOSE? I must know what the goose dreamed.", "iron": "Chairs are not ironed. I am still a chair.", "vacuum": "It is seventy decibels. I sleep through that. I have a CERTIFICATE."},
		"pencil": {"duster": "It draws a very small wiggly line. It'll have to say that was on purpose."},
		"rubber": {"spray": "It squeaks. It rubs out where you're standing. You move."},
		"desk": {"spray": "There are nine generations of gum under there. You salute it."},
		"welcome": {"vacuum": "The desk stops. It's a desk. It was never anything but a desk."}},
	"garden": {
		"@The Mayor": {"duster": "I'll not be tickled for votes! ...How MANY votes?", "vacuum": "That's TOPSOIL! That's my BACK GARDEN!"},
		"@Mae": {"spray": "(she closes her eyes, and turns her face up to it, like the lettuces do)", "iron": "(she shows you her hands. They're all creases. She likes them.)"},
		"pot": {"duster": "Now there's a feather in it. It's traditional, you say. It's a Tuesday soup."},
		"door0": {"spray": "\"Rain!\" shouts somebody, inside. \"Get the kids OUT, it's RAINING!\""},
		"door3": {"duster": "Everybody in there starts to cry. They're fine. It's only how they laugh."},
		"welcome": {"spray": "\"I GREW!\" says the sprout. \"Did you see? Were you LOOKING?\""}},
	"orbit": {
		"@Bev": {"duster": "Hon, if you've got time to do me, you've got time to do the booths.", "vacuum": "You turn that on up here, we'll lose the whole specials board."},
		"@The Comet": {"vacuum": "Not the TAIL! It took me nine thousand YEARS!", "duster": "Hee! Can't STOP! Hee! Can't STOP!"},
		"@The Small Moon": {"iron": "NO! No flat bits! I've worked SO hard!", "duster": "Go around. Go around again. Go around again. Oh, that's NICE."},
		"@The Satellite": {"iron": "Beep. (It's always wanted a crease. It's going in the report.)"},
		"@Somebody From Further Out": {"duster": "We have this on my world also. We do not have it for tickling.", "spray": "Ah. Lemon. I was there for the first one of those, too."},
		"juke": {"duster": "It's only got one record. It's the planet's. It goes around once a day."}},
	"balloon": {
		"@Pim": {"iron": "Is that STEAM? Is there a SCOOP in it?", "spray": "Acid rain! Lemon rain! STOP THE PRESS!"},
		"@The Press": {"duster": "Clunk-a, clunk-HEE, clunk-a. That's going to be in the late edition.", "iron": "Ooh, yes. It's cold off the press, usually."},
		"grey": {"duster": "It's a very big, very quiet laugh. You feel it more than hear it."},
		"bike": {"duster": "Ting, goes the bell. It's saying hello. It's a bike. It's the only thing it can say."},
		"light0": {"spray": "It goes green with envy. It'd been going to go amber."},
		"door4": {"duster": "Number 11's very clean already. It's nearly as if somebody's been doing it."},
		"welcome": {"duster": "\"BEEP!\" it says. \"Bee-hee-hee-HEEP!\""}},
	"lift": {
		"@Nell": {"spray": "Not on the BOARD, dear, you'll have Paris talking to Paris.", "iron": "I've got a line through to a laundry, if you want a second opinion."},
		"@The Penguin": {"iron": "The shirt's already done. It's always done. I'm BORN done.", "spray": "Is it cold? It's a START."},
		"@The Cactus": {"duster": "Go on. I'll wait. ...That's what everybody's duster looks like, after."},
		"@The Deckchair": {"duster": "Hee! I'll fold! I'll FOLD! Mind your FINGERS!"},
		"@The Owl": {"duster": "Is that a RELATION?"},
		"phone": {"duster": "It gives half a ring. It's nervous."},
		"snowman": {"iron": "You both have a think about that. You put the iron away.", "spray": "It's got a beautiful finish on it now. It says it feels like a car."}},
	"museum": {
		"@Kit": {"duster": "WAIT. Let me put a rope around it. THE HOUSEKEEPER, DUSTING. Carry on. Exactly like that.", "vacuum": "What did it get? Is it GOOD? Can I have the bag? I'll need the whole BAG."},
		"@The Attendant": {"iron": "I am CANVAS, and I am ON DUTY. ...Only the seat."},
		"shoe": {"spray": "You've done one eyelet. It took the whole bottle. It's a lovely eyelet."},
		"spoon": {"iron": "You're upside down in it, ironing. So is the whole park."},
		"cup": {"spray": "Milk OR lemon. You can't do both. Everybody's told you that."},
		"button": {"iron": "It's never been ironed over before. You always have to go around."},
		"empty": {"duster": "You dust the nothing. It's a very well-kept nothing.", "spray": "PLEASE DO NOT TOUCH, says the nothing. It doesn't, really. It's just how you feel."},
		"welcome": {"duster": "It adds a line. \"FEATHERS: OSTRICH. TOUCH: PROFESSIONAL.\""}},
	"beacon": {
		"@Otis": {"vacuum": "I like that. It's company. Leave it running a minute.", "spray": "Lemon. That'll be morning, then. Is it morning? It's all right. Don't look."},
		"house": {"duster": "You do as high as you can reach. That's the doorstep.", "spray": "It blinks. There are six ships out there that'd like to know what that meant."},
		"bus0": {"duster": "\"Sorry I'm late,\" says the bus. \"Hee. Sorry. HEE. Sorry.\""},
		"desk": {"duster": "There's a ring from a cup, and next to it, another one, from thirty years of the same cup, trying to get it in the same place."},
		"crank": {"spray": "It was squeaking a little tune. Now it's only humming it."}},
	"china": {
		"@Maureen": {"iron": "If you've got time for THAT, there's a stack by the... no. No. Go on. Do the collar.", "vacuum": "WHO taught you to do CORNERS like that? ...I did. They're good."},
		"@The Heron": {"spray": "Is it glaze? Do I look GLAZED?", "iron": "No, thank you. I've been fired once."},
		"pot": {"duster": "The lid goes tinka-tinka-tinka. Eleven cups look around."},
		"tea0": {"iron": "Now it's a saucer. It isn't, really. It just wanted to see your face."},
		"sign": {"duster": "Under the dust there's another sign. It says LOVELY TO SEE IT, THOUGH."}},
	"bag": {
		"@The Zipper": {"duster": "Hee-hee-hee-hee-hee-hee-hee. (It goes all the way along. It takes about a minute to get to the end.)", "iron": "Ow. No. It's metal, love. We BOTH are."},
		"spare": {"iron": "It's a flat pillow. You've invented the envelope."},
		"rip": {"duster": "Something on the other side dusts back."},
		"find1": {"iron": "It was flat already. You've made it official."}}}


static func put(d: Dream) -> void:
	for id: String in ALL.get(d.key, {}):
		var row: Dictionary = ALL[d.key][id]
		if not d.fixes.has(id): d.fixes[id] = {}
		for with: String in row:
			if d.fixes[id].has(with): continue # what it says itself comes first
			var said: String = row[with]
			var who := id.substr(1)
			d.fixes[id][with] = [said.trim_prefix("*")] if not id.begins_with("@") or said.begins_with("*") else [[who, said]]
	for id: String in d.fixes:
		for with: String in d.fixes[id]:
			var l: Variant = d.fixes[id][with]
			if l is Array: d.fixes[id][with] = func() -> void:
				_feel(d, id, with)
				await d.g.talk(l)


## What it's like, for a second, to be a thing that's had that done to it.
static func _feel(d: Dream, id: String, with: String) -> void:
	var n := d.node(id)
	if d.g.robot or n == null or n.has_meta("felt"): return
	n.set_meta("felt", true)
	var was := n.scale
	var t := n.create_tween()
	match with:
		"iron": # down, and then remembering what shape it was
			t.tween_property(n, "scale", was * Vector3(1.22, 0.55, 1.22), 0.12)
			t.tween_interval(0.35)
			t.tween_property(n, "scale", was, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"vacuum": # nearly
			t.tween_property(n, "scale", was * Vector3(0.72, 1.3, 0.72), 0.3).set_trans(Tween.TRANS_SINE)
			t.tween_property(n, "scale", was, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			Sound.play("pop", -8.0, 0.8)
		"spray":
			t.tween_property(n, "scale", was * Vector3(0.92, 1.08, 0.92), 0.08)
			t.tween_property(n, "scale", was, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_: # it's ticklish
			for i in 4: t.tween_property(n, "scale", was * Vector3(1.06, 0.95, 1.0) if i % 2 == 0 else was * Vector3(0.96, 1.05, 1.0), 0.08)
			t.tween_property(n, "scale", was, 0.1)
	t.tween_callback(n.remove_meta.bind("felt"))
