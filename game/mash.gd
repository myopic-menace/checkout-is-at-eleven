class_name Mash
extends RefCounted
## Two dreams that have leaked into each other. It's one guest's room, with somebody else's dream coming in at the seams and
## somebody else in it, lost. Any two will do: everybody has their own way of putting things, and MIND says what that is.
## It's a round like any other (see rounds.gd), with "with" saying whose the other dream is.

var g: Game
var s: Story
var r: Rounds
var other: Node3D # whoever's lost
var _way := PackedVector3Array()
var _look := 0.0
var _stop: Array = [] # how far along they'll stop to look at something
var _gone := 0.0
var _hold := 0.0
var _side := 0.0

## For each dream:
##   mix     the two halves of its name
##   place   what it looks like to somebody who's only just got here
##   stuff   what there is a lot of, that gets into things
##   leak    what comes through the wall: [prop, options, size]
##   things  what belongs in there: [prop, options, size, what it's called]
##   run     what gets loose: [what they're called, prop, what's said, size]
##   voice   what its guest says when somebody else's {stuff} gets in
##   lost    and when they find they're in somebody else's {place}
##   met     and about {who} they met, once it's over
##   swap    what they'd give for one of somebody else's {thing}
const MIND := {
	"breakfast": {"mix": ["The Big", "Breakfast"], "place": "somebody's breakfast", "stuff": "syrup",
		"leak": [["d_toast", {"n": 0}, 1.1], ["d_egg", {}, 1.1], ["d_fork", {}, 1.4], ["d_cup", {}, 0.6], ["d_berry", {"c": "e83a5a"}, 1.8]],
		"things": [["d_toast", {"n": 1}, 0.7, "A slice of toast"], ["d_egg", {}, 0.8, "A fried egg"], ["d_fork", {}, 0.8, "A very big fork"]], "run": ["toast", "d_toast", "Buttered. Of course it's buttered.", 0.5],
		"voice": "There's {stuff} on my toast. I've had worse. I've had truck stop toast.", "lost": "Took the exit after the pancakes. Now I'm in {place}. There's nowhere to turn a truck around.", "met": "Me and {who} are having breakfast tomorrow. Sitting down. We've shaken on it.", "swap": "I always wanted {thing}. There's never room in the cab."},
	"dog": {"mix": ["The Good", "Boy"], "place": "a garden with a lot of balls in it", "stuff": "tennis balls",
		"leak": [["d_ball", {"r": 1.1}, 1.0], ["d_bone", {}, 2.4], ["d_hydrant", {}, 1.5], ["d_ball", {"r": 0.6}, 1.0], ["doghouse", {}, 1.4]],
		"things": [["d_ball", {"r": 0.5}, 1.0, "A good ball"], ["d_bone", {}, 1.6, "A bone"], ["d_hydrant", {}, 0.8, "A small hydrant"]], "run": ["balls", "d_ball", "Boing.", 1.2],
		"voice": "THERE IS {stuff}. I HAVE ROLLED IN IT. THIS IS THE BEST DAY.", "lost": "I FOLLOWED A SMELL. NOW I AM IN {place}. I DO NOT LIVE HERE. I COULD LIVE HERE.", "met": "{who} IS MY BEST FRIEND. I HAVE ONLY HAD ELEVEN.", "swap": "IS THAT {thing}? I WOULD LIKE IT. I WOULD GIVE YOU ANYTHING. NOT THE BALL."},
	"laundry": {"mix": ["Laundry", "Night"], "place": "the sky, and it's damp", "stuff": "stars",
		"leak": [["d_star", {"s": 2.0}, 1.0], ["d_basket", {"n": 2}, 1.5], ["d_suds", {}, 1.5], ["d_washer", {"c": "8a6ae8", "n": 2, "w": "f0e0d0"}, 1.1], ["d_star", {"c": "8af0ff", "s": 1.4}, 1.0]],
		"things": [["d_star", {"c": "ffe08a", "s": 1.6}, 1.0, "A small star"], ["d_basket", {"n": 3}, 0.9, "A basket of evening"], ["d_suds", {}, 1.0, "Some suds"]], "run": ["stars", "d_star", "Fizzy.", 1.2],
		"voice": "I always check the pockets, dear. I ALWAYS check the pockets. And now there's {stuff} in the wash.", "lost": "I only went through to the next machine. Is this still the rinse? It looks like {place}.", "met": "I've named a star after {who}. It's a wobbly one. It's got a lot of character.", "swap": "Is that {thing}? I've only ever seen one through a telescope."},
	"luggage": {"mix": ["Lost", "Luggage"], "place": "an airport, and not the nice end", "stuff": "suitcases",
		"leak": [["d_case", {"c": "b8483a", "w": 2.2, "h": 2.6, "d": 1.4, "n": 1, "p": 16}, 1.0], ["d_tag", {"t": "LOST"}, 1.2], ["suitcase", {}, 1.6], ["d_case", {"c": "3a7a8a", "w": 1.7, "h": 1.4, "d": 1.0, "n": 3, "p": 15}, 1.0], ["waitbench", {}, 1.0]],
		"things": [["suitcase", {}, 1.2, "A suitcase"], ["d_tag", {"t": "MINE?"}, 0.8, "A luggage label"], ["d_smallcase", {}, 0.8, "Some hand luggage"]], "run": ["small suitcases", "d_smallcase", "It says it's carry-on.", 0.7],
		"voice": "I said I'd nothing to declare. Then they opened my case, and it was all {stuff}.", "lost": "They said gate forty. They never said it was {place}. Is there a lounge?", "met": "{who} asked me to stop for tea. I said I'd love to. I haven't even looked at my watch.", "swap": "Oh, I'd LOVE {thing}. I've been to sixty-one countries, and nobody ever sold me one."},
	"phones": {"mix": ["Missed", "Calls"], "place": "a wood, and it's for me", "stuff": "ringing",
		"leak": [["d_phonetree", {"n": 2}, 0.9], ["d_deskphone", {"c": "ff7ab0"}, 2.0], ["mushroom", {}, 1.4], ["d_storm", {"n": 1}, 0.9], ["d_deskphone", {"c": "8affd0"}, 1.5]],
		"things": [["d_deskphone", {"c": "ffd070"}, 1.2, "A telephone"], ["d_storm", {"n": 0}, 0.7, "A small storm"], ["mushroom", {}, 1.0, "A mushroom, on hold"]], "run": ["wrong numbers", "d_deskphone", "\"Sorry, wrong number,\" it says.", 1.0],
		"voice": "I picked one up, by mistake. It was just {stuff}. I said I'd call it back.", "lost": "I was hiding. I think I've overdone it. This is {place}.", "met": "I've given {who} my number. My REAL number. I feel a bit sick. It's nice.", "swap": "That's {thing}, isn't it? It looks restful. It looks like it never rings."},
	"opera": {"mix": ["Opening", "Night"], "place": "a theater, on the side you're not meant to see", "stuff": "applause",
		"leak": [["d_seatlamp", {"n": 1}, 1.4], ["d_wave", {"w": 6.0, "c": "2a7ac0", "g": 0.15}, 0.9], ["d_prop", {"n": 0}, 2.4], ["d_seatlamp", {"n": 4}, 1.4], ["d_chandelier", {}, 0.6]],
		"things": [["d_prop", {"n": 0}, 1.4, "A hat with a feather in it"], ["d_prop", {"n": 2}, 1.4, "A mustache"], ["d_seatlamp", {"n": 7}, 0.9, "A member of the audience"]], "run": ["critics", "d_seatlamp", "\"Bold,\" it says. \"Too bold.\"", 0.8],
		"voice": "There's {stuff} in the second act! It's getting a bigger hand than I am!", "lost": "I went off on the LEFT. I've never gone off on the left. Nobody told me it was {place}!", "met": "{who} has NOTES. They're good ones. I've written them on my cuff.", "swap": "Give me {thing}, and I'll give you the performance of a LIFETIME. It needn't be mine."},
	"tide": {"mix": ["Low", "Tide"], "place": "the seaside, and it's coming in", "stuff": "sea",
		"leak": [["d_coral", {"c": "ff7a8a"}, 1.1], ["d_paperboat", {}, 1.6], ["d_buoy", {}, 1.4], ["d_weedrock", {"n": 2}, 1.1], ["d_bubbles", {}, 1.3]],
		"things": [["d_paperboat", {}, 1.0, "A paper boat"], ["d_coral", {"c": "ffb05a"}, 0.6, "A bit of coral"], ["d_buoy", {}, 0.8, "A buoy"]], "run": ["paper boats", "d_paperboat", "It says it was only going around the corner.", 0.9],
		"voice": "I swallowed some {stuff} on length nine. I did stop. I asked whose it was. Nobody KNEW.", "lost": "I came up for air, and it was {place}. Do you know which way the wall is?", "met": "We've been the other side of a wall all week, me and {who}. I knocked. I got a knock BACK.", "swap": "I'd stop swimming for {thing}. I've stopped for less. I stopped for a cookie."},
	"train": {"mix": ["The Night", "Train"], "place": "a railway, and it's running", "stuff": "sheep",
		"leak": [["d_sheep", {"n": 0, "hat": 2}, 1.4], ["d_glimlamp", {"lit": 1}, 1.3], ["d_sheep", {"n": 0, "hat": 3}, 1.2], ["d_quilthill", {}, 0.35], ["d_glimlamp", {"lit": 1}, 1.0]],
		"things": [["d_sheep", {"n": 0, "hat": 1}, 0.9, "A sheep with a ticket"], ["d_glimlamp", {"lit": 1}, 0.9, "A carriage lamp"], ["d_loco", {}, 0.16, "A very small engine"]], "run": ["sheep", "d_sheep", "Baa. It's got a season ticket.", 0.8],
		"voice": "I looked out of the window, dear, and it was {stuff} as far as you could see. I thought, that's not my stop.", "lost": "I got off to stretch my legs, and off it went. So I'm in {place}. I'm having a lovely time.", "met": "I'm knitting {who} a sheep. It's just a sweater. It's a sweater with a FACE.", "swap": "I'd swap my window seat for {thing}. I would. I've seen the hills."},
	"jelly": {"mix": ["Jelly", "Canyon"], "place": "a canyon, and it WOBBLES", "stuff": "jelly",
		"leak": [["d_jelly", {"c": "ff5a8a", "y": 1.7}, 1.2], ["d_fruit", {"n": 0}, 1.2], ["d_boing", {}, 0.8], ["d_fruit", {"n": 2}, 1.1], ["d_bigspoon", {}, 0.5]],
		"things": [["d_fruit", {"n": 0}, 0.7, "A cherry or two"], ["d_jelly", {"c": "ffb04a", "y": 1.6}, 0.8, "A jelly"], ["d_fruit", {"n": 1}, 0.7, "Some grapes"]], "run": ["grapes", "d_fruit", "It's laughing. It can't run and laugh.", 0.6],
		"voice": "There's {stuff} in the jelly! It's SET in it! I can't... I can't BREATHE!", "lost": "I bounced. I just BOUNCED. And I came down in {place}! Don't make me laugh, I'll go up again!", "met": "I told {who} the joke. Give it a minute. Give it... THERE it goes!", "swap": "Is that {thing}? It's got a funny FACE! It hasn't got a face! That's what's FUNNY!"},
	"mountain": {"mix": ["Bedsheet", "Mountain"], "place": "a mountain, and it wants ironing", "stuff": "pillowcases",
		"leak": [["d_mitten", {"c": "d8404a", "face": 0}, 1.4], ["d_flagpole", {}, 0.8], ["d_tray", {}, 1.4], ["d_pillow", {}, 0.5], ["d_mitten", {"c": "3a7ab0", "face": 0}, 1.1]],
		"things": [["d_mitten", {"c": "d8404a", "face": 0}, 0.8, "A mitten"], ["d_tray", {}, 0.8, "A tea tray"], ["d_flagpole", {}, 0.4, "A small flag"]], "run": ["mittens", "d_mitten", "Another left.", 0.6],
		"voice": "I sat down on the bench, and there was {stuff} on it. I've sat in it. I'm not getting UP.", "lost": "I took the short way down. It's {place}. I'd like it noted that I'm sitting.", "met": "I've shown {who} how to sit down. It's a gift. You pass it on.", "swap": "I carried a flag up here. I'd have carried {thing}, if I'd known you could GET one."},
	"gameshow": {"mix": ["The Desert", "Game Show"], "place": "a quiz, and it's LIVE", "stuff": "confetti",
		"leak": [["trophycup", {}, 1.8], ["d_cactus", {}, 1.0], ["d_podium", {}, 1.0], ["d_bigdoor", {"n": 1}, 0.4], ["d_cactus", {}, 0.7]],
		"things": [["trophycup", {}, 1.1, "Second prize"], ["d_cactus", {}, 0.4, "A cactus with a number on"], ["d_podium", {}, 0.6, "A buzzer"]], "run": ["star prizes", "trophycup", "It'd rather be won.", 0.9],
		"voice": "I'm not complaining. I'm just saying there's {stuff}. In a loud voice.", "lost": "I picked door number three. It's {place}. I'd like a word with door number two.", "met": "I've written to {who}. \"No complaints.\" That's two this week. I'm a bit worried about myself.", "swap": "What do I have to win to get {thing}? I'll do the bonus round. I'll do it NOW."},
	"roller": {"mix": ["Roller", "Valley"], "place": "a roller rink, and there's no handrail", "stuff": "glitter",
		"leak": [["d_skate", {}, 0.3], ["mirrorball", {}, 1.6], ["speaker", {}, 1.6], ["d_hoop", {"c": "ff7ab0", "lit": 1}, 0.6], ["d_skate", {}, 0.22]],
		"things": [["d_skate", {}, 0.2, "One skate"], ["mirrorball", {}, 0.8, "A mirror ball"], ["d_judge", {"n": 0}, 0.6, "Somebody with a clipboard"]], "run": ["loose skates", "d_skate", "It wasn't running. It was rolling.", 0.15],
		"voice": "There is {stuff} on the rink. Two stars. It's trying.", "lost": "I didn't brake. I appear to be in {place}. I'd call it unexpected. I'd call it a four.", "met": "{who}. Eleven.", "swap": "I'd give {thing} a home. And a fair review."},
	"library": {"mix": ["The Library", "Cliffs"], "place": "a library, and it's got WEATHER", "stuff": "commas",
		"leak": [["d_booktower", {"n": 2}, 1.0], ["d_book", {"c": "8a2a30"}, 1.6], ["d_ladder", {}, 0.7], ["d_page", {}, 1.3], ["d_booktower", {"n": 5}, 0.8]],
		"things": [["d_book", {"c": "2a5a5c"}, 1.3, "A book, overdue"], ["d_page", {}, 1.0, "Page nine"], ["d_booktower", {"n": 1}, 0.5, "Some light reading"]], "run": ["loose pages", "d_page", "It ends in the middle of a", 0.9],
		"voice": "I never WROTE any {stuff}. It's all over chapter four. It's better than chapter four.", "lost": "I turned over two pages at once. Now it's {place}, and I don't know who anybody IS.", "met": "{who} is going in the book. I'll change the name. I'll change the hat.", "swap": "I could write a whole chapter about {thing}. It'd be the only one with anything IN it."},
	"choir": {"mix": ["The Mountain", "Choir"], "place": "a concert, and I'm facing the wrong way", "stuff": "humming",
		"leak": [["d_musicstand", {}, 1.2], ["d_notes", {"n": 1}, 1.4], ["rock", {}, 1.6], ["d_notes", {"n": 4}, 1.2], ["d_cobweb", {}, 1.0]],
		"things": [["d_musicstand", {}, 0.9, "A music stand"], ["d_notes", {"n": 2}, 1.0, "Half a tune"], ["d_cobweb", {}, 0.7, "An earful of snow"]], "run": ["quavers", "d_notes", "Hm hm HMM. Got you.", 0.9],
		"voice": "I asked for a glass of water, dear, and I think they heard \"{stuff}\".", "lost": "They said to come in on the second bar. So I came in, and it's {place}. There isn't a bar.", "met": "{who} has joined the band. I only said \"lovely\", and there we were.", "swap": "Is that {thing}? I had one of those. No. I had a budgie."},
	"quarry": {"mix": ["The Quiet", "Quarry"], "place": "a quarry, and there are PILLOWS in the walls", "stuff": "feathers",
		"leak": [["d_pillowblock", {"n": 1, "w": 2.0}, 1.0], ["d_squeak", {"loud": 0}, 1.0], ["d_pillowblock", {"n": 3, "w": 1.6}, 0.8], ["bush", {}, 1.0], ["d_pillow", {}, 0.5]],
		"things": [["d_pillowblock", {"n": 2, "w": 1.0}, 0.7, "A pillow, uncut"], ["d_squeak", {"loud": 0}, 0.6, "A quiet wheel"], ["bush", {}, 0.7, "A bush with eyeholes"]], "run": ["wild cushions", "d_pillowblock", "It bit me. It was like being bitten by a cloud.", 0.35],
		"voice": "(whispering) Don't frighten it. That's {stuff}. You don't normally see that this far up.", "lost": "(whispering) I tracked her for a mile. Then I looked up, and it's {place}. Nobody move.", "met": "(whispering) {who} is a natural. Didn't rustle once.", "swap": "(whispering) Is that {thing}? In the WILD?"},
	"weather": {"mix": ["The Weather", "Market"], "place": "a shop, and it's raining in aisle four", "stuff": "drizzle",
		"leak": [["d_cloud", {"c": "f0f2fa"}, 0.8], ["d_umbrella", {"c": "d84a5a"}, 1.4], ["d_jar", {"n": 0}, 1.4], ["d_umbrella", {"c": "3a8ab0"}, 1.2], ["d_jar", {"n": 2}, 1.4]],
		"things": [["d_jar", {"n": 1}, 1.0, "A jar of soft rain"], ["d_umbrella", {"c": "f0b040"}, 0.9, "An umbrella"], ["d_jar", {"n": 3}, 1.0, "A jar of thunder"]], "run": ["stray breezes", "d_umbrella", "It turned inside out. It's embarrassed.", 0.8],
		"voice": "I only asked if they'd got anything COOLER, and they sold me {stuff}!", "lost": "I was looking for the changing rooms. It's {place}. They haven't got it in my size.", "met": "{who} and I have gone halves on a breeze.", "swap": "How much is {thing}? Does it come in a shade? Does it GIVE any shade?"},
	"cake": {"mix": ["Cake", "City"], "place": "a wedding, and it's three stories up", "stuff": "icing",
		"leak": [["d_choux", {}, 1.4], ["d_bigcandle", {"n": 1}, 0.45], ["d_cakeslice", {}, 1.0], ["d_choux", {}, 1.1], ["d_bigcandle", {"n": 3}, 0.35]],
		"things": [["d_cakeslice", {}, 0.6, "A slice of the north side"], ["d_choux", {}, 0.7, "A wedding guest"], ["d_bigcandle", {"n": 2}, 0.2, "A candle that comes back"]], "run": ["wedding guests", "d_choux", "It was only going for the buffet.", 0.7],
		"voice": "There is {stuff} upon my cravat. One isn't angry. One is simply letting you know it's there.", "lost": "I stepped out to practice my speech, and stepped back into {place}. Nobody laughed at the bit about the fish.", "met": "I have lent {who} the second-best cravat. There's no greater trust.", "swap": "A gentleman never asks for {thing}. A gentleman coughs, and looks at it."},
	"golf": {"mix": ["Mountain", "Golf"], "place": "a golf course, and hole three's a volcano", "stuff": "sand",
		"leak": [["d_golfball", {}, 1.2], ["d_club", {}, 1.2], ["d_golfhole", {"n": 7}, 1.0], ["d_castle", {}, 0.22], ["d_volcano", {}, 0.14]],
		"things": [["d_club", {}, 0.8, "A golf club"], ["d_golfball", {}, 0.7, "A golf ball"], ["d_volcano", {}, 0.09, "A volcano, junior size"]], "run": ["golf balls", "d_golfball", "Out of bounds. So am I.", 0.6],
		"voice": "Found {stuff} on the fourth green. It's not in the rules. I've put up a sign.", "lost": "Sliced it. Went in after it. Now I'm in {place}. I'm calling it a drop shot.", "met": "{who} beat me by two. I've had it put on a sign.", "swap": "That's {thing}. I'd need to see a permit. Or I'd need to HAVE it."},
	"socks": {"mix": ["The Sock", "Desert"], "place": "a desert, and it wants darning", "stuff": "lambswool",
		"leak": [["d_bigsock", {"c": "c85a4a", "w": "f0e0c0"}, 0.5], ["d_wool", {}, 0.5], ["d_loner", {"n": 1}, 1.4], ["d_oddsock", {"n": 3}, 2.0], ["d_loner", {"n": 3}, 1.2]],
		"things": [["d_loner", {"n": 0}, 0.8, "A sock, standing up"], ["d_wool", {}, 0.24, "A ball of wool"], ["d_moth", {}, 0.5, "A moth in a bow tie"]], "run": ["odd ones", "d_loner", "It only wanted to be asked.", 0.6],
		"voice": "There's {stuff} all through the whites, dear. It won't come out. It says it's comfortable.", "lost": "I only leaned in to see if there was one left at the back. And I've come out in {place}.", "met": "I've done {who} a bit of darning. They hadn't even noticed the hole. You could see right THROUGH it.", "swap": "That's never {thing}! I'd give you a pair for that. A real pair."},
	"clock": {"mix": ["Lake", "Clock"], "place": "a lake, and it's nearly eleven", "stuff": "minutes",
		"leak": [["d_minute", {}, 1.4], ["d_numeral", {"n": 11}, 0.7], ["d_giantclock", {}, 0.3], ["d_numeral", {"n": 3}, 0.6], ["d_minute", {}, 1.1]],
		"things": [["d_minute", {}, 0.8, "A minute, in hand"], ["d_numeral", {"n": 5}, 0.35, "A five"], ["toolbox", {}, 0.8, "A box of wrenches"]], "run": ["minutes", "d_minute", "Got one. Take it. Sit down with it.", 0.6],
		"voice": "It's got {stuff} in the works. I can hear it. It isn't a clunk. It's more of a giggle.", "lost": "I went around the back to look at the hinges. There weren't any hinges. There was {place}.", "met": "Me and {who} mended a thing. I don't know what it was. It goes, though.", "swap": "I could do something with {thing}. I don't know what. I'd just like to have it in the shed."},
	"pears": {"mix": ["The Pear", "Orchard"], "place": "an orchard, and they're NOT CHARGING", "stuff": "pears",
		"leak": [["d_pear", {}, 1.0], ["d_pricetag", {"words": "$9"}, 1.3], ["d_pear", {}, 0.7], ["d_pricetag", {"words": "FREE"}, 1.3], ["crate", {}, 1.2]],
		"things": [["d_pear", {}, 0.35, "A pear, very nearly ready"], ["d_pricetag", {"words": "50c"}, 0.7, "A price"], ["crate", {}, 0.7, "A crate, to stand on"]], "run": ["windfalls", "d_pear", "It says Thursday. About four.", 0.24],
		"voice": "Somebody's gone and put {stuff} on my stall! I could SELL that! I'm not going to. But I COULD.", "lost": "I followed a customer. They said they were just looking. They were just looking at {place}!", "met": "I gave {who} a jar of air. For NOTHING. They opened it! They said it was LOVELY!", "swap": "What d'you want for {thing}? No, hang on. What d'you want for it that ISN'T money?"},
	"exam": {"mix": ["The Field", "Exam"], "place": "an examination, and I have not studied", "stuff": "pencil shavings",
		"leak": [["d_desk", {}, 1.2], ["d_paperstack", {}, 1.4], ["d_rubber", {}, 0.7], ["d_qmark", {}, 0.6], ["d_desk", {}, 1.0]],
		"things": [["d_paperstack", {}, 0.7, "Some answers"], ["d_rubber", {}, 0.4, "An eraser that says OOPS"], ["d_qmark", {}, 0.32, "A question"]], "run": ["loose questions", "d_qmark", "It doesn't know, either.", 0.26],
		"voice": "There is {stuff} in the data. I have drawn around it. It is now the best part of the graph.", "lost": "I sat down at the wrong desk. I put up my hand. Nobody came. I am in {place}, I think. I do not KNOW.", "met": "I asked {who}, \"How did you sleep?\", and then I LISTENED. It took an hour. It was very good.", "swap": "Is that {thing}? I should like to study it. I should like to study it by having it."},
	"garden": {"mix": ["The Vegetable", "Garden"], "place": "somebody's garden, and somebody LIVES in it", "stuff": "soup",
		"leak": [["d_sprout", {"n": 2}, 1.4], ["d_bigtom", {}, 0.9], ["d_sprout", {"n": 1}, 1.2], ["d_beanpole", {"h": 4.0}, 1.0], ["d_veghouse", {"n": 2}, 0.5]],
		"things": [["d_sprout", {"n": 3}, 0.8, "An onion, in good spirits"], ["d_bigtom", {}, 0.4, "A tomato"], ["d_sprout", {"n": 4}, 0.7, "A shy beet"]], "run": ["vegetables", "d_sprout", "\"I've got a MEETING,\" it says.", 0.7],
		"voice": "Found {stuff} in the soup. Left it in. It's better.", "lost": "Went out for a carrot. It's {place}. Didn't get the carrot.", "met": "{who} had two bowls. Said why. We talked. I TALKED.", "swap": "Is that {thing}? ...I'd put that on the hatch. So I could look at it."},
	"orbit": {"mix": ["Breakfast,", "in Orbit"], "place": "a diner, hon, only there's no DOWN", "stuff": "coffee",
		"leak": [["d_toastrock", {"n": 1}, 0.6], ["d_stool0", {}, 1.3], ["d_regular", {"n": 2}, 1.0], ["d_plate0", {"n": 1}, 1.8], ["d_star", {"s": 1.6}, 1.0]],
		"things": [["d_plate0", {"n": 0}, 1.2, "Somebody's eggs"], ["d_stool0", {}, 0.9, "A stool with a spin on it"], ["d_toastrock", {"n": 3}, 0.24, "Toast, in orbit"]], "run": ["breakfasts", "d_plate0", "Order UP! No, it's gone up. Order DOWN!", 0.9],
		"voice": "There's {stuff} on table four, and table four's DELIGHTED. What do I even charge for that?", "lost": "I went out to the walk-in for butter, hon. I walked in. It's {place}.", "met": "{who} asked me what I'M having. Just like that. I had to go and stand by the pie.", "swap": "Tell you what, I'll do you a breakfast for {thing}. With all the corners on."},
	"balloon": {"mix": ["Balloon", "Traffic"], "place": "a big street, and there's NEWS in it", "stuff": "news",
		"leak": [["d_balloon", {"r": 1.6, "a": "4a90c8"}, 1.0], ["d_traffic", {}, 1.0], ["d_news", {}, 1.6], ["d_balloon", {"r": 1.2, "a": "e8b040"}, 1.0], ["d_bike", {}, 1.2]],
		"things": [["d_news", {}, 1.0, "A late edition"], ["d_balloon", {"r": 0.6, "a": "a85ac8"}, 0.6, "A very small headline"], ["d_bike", {}, 0.8, "A bike, chained to itself"]], "run": ["headlines", "d_news", "It says \"READ ALL ABOUT IT\". It doesn't say what.", 1.0],
		"voice": "EXTRA! There's {stuff} on the front page and I didn't PUT it there! It's a SCOOP!", "lost": "I turned left at the balloon, and now it's {place}! What's it CALLED? How do you SPELL that?", "met": "I interviewed {who}! They said I ask good questions. I'm putting THAT on a balloon.", "swap": "Can I have {thing}? I'll put your NAME in. I'll put it in BIG."},
	"lift": {"mix": ["The Sky", "Elevator"], "place": "a floor I've not got a button for", "stuff": "going up",
		"leak": [["d_rider", {"n": 0}, 1.3], ["d_rider", {"n": 3}, 1.3], ["d_bigbutton", {}, 0.5], ["d_rider", {"n": 1}, 1.2], ["d_snowman", {}, 1.0]],
		"things": [["d_bigbutton", {}, 0.2, "A button for a floor"], ["d_rider", {"n": 2}, 0.6, "Somebody small, waiting"], ["d_snowman", {}, 0.6, "A snowman, for the top"]], "run": ["passengers", "d_rider", "\"Is this going DOWN?\" it says.", 0.7],
		"voice": "There's {stuff} on the second floor, dear, and it's holding the doors.", "lost": "It went ding, and the doors opened, and I got out, and it's {place}. I'll just wait for the next one.", "met": "I put {who} through to Peg. They've been on for an hour. I've been LISTENING.", "swap": "Ooh, {thing}. I'd have that by the switchboard. I'd have it where I could press it."},
	"museum": {"mix": ["The Ordinary", "Museum"], "place": "a museum. Please do touch", "stuff": "labels",
		"leak": [["d_label", {}, 1.6], ["d_attendant", {}, 1.2], ["d_barrier", {}, 1.0], ["d_plinth", {}, 0.4], ["d_label", {}, 1.3]],
		"things": [["d_label", {}, 0.8, "A label"], ["d_bigbutton", {}, 0.18, "A button, origin unknown"], ["d_attendant", {}, 0.7, "A chair in a hat"]], "run": ["exhibits", "d_label", "\"RUNNING,\" it says. \"(DETAIL.)\"", 0.8],
		"voice": "Somebody's donated some {stuff}. I've put it by the spoon. It's getting more visitors than the spoon.", "lost": "I went to see who was at the door, and it was {place}. There's no gift shop. It's so RESTFUL.", "met": "I've asked {who} if they'd like a bench. With a little plate on. They've gone quiet.", "swap": "I couldn't put a price on {thing}. No. I mean I'm not GOING to. Can I just look at it?"},
	"beacon": {"mix": ["The Cloud", "Lighthouse"], "place": "somewhere with a light on", "stuff": "fog",
		"leak": [["d_late", {"n": 0}, 1.5], ["d_cloudbank", {"n": 1}, 0.3], ["d_late", {"n": 1}, 1.5], ["d_pane", {}, 0.8], ["d_late", {"n": 2}, 1.4]],
		"things": [["d_beamend", {}, 0.8, "A bit of light"], ["d_late", {"n": 3}, 0.8, "Something that's late"], ["d_late", {"n": 0}, 0.8, "Something else that's late"]], "run": ["late arrivals", "d_late", "\"Sorry, sorry, sorry,\" it says.", 0.8],
		"voice": "There's {stuff} coming in. It isn't in the book. ...I'll put it in the book.", "lost": "I only shut my eyes for a second. That's NEW. And it was {place}.", "met": "I waited up for {who}. They said I needn't have. Nobody's said that before. I think I liked it.", "swap": "Can I mind {thing} for you? Just till morning. I'm good at just till morning."},
	"china": {"mix": ["The China", "Marsh"], "place": "somewhere you've got to mind your ELBOWS", "stuff": "best china",
		"leak": [["d_teacup", {}, 1.4], ["d_lotus", {}, 0.8], ["d_teacup", {}, 1.0], ["d_platepad", {"r": 2.0}, 1.0], ["d_lotus", {}, 0.6]],
		"things": [["d_teacup", {}, 0.8, "The good cup"], ["d_platepad", {"r": 1.4}, 0.5, "A side plate"], ["d_lotus", {}, 0.3, "A china flower"]], "run": ["teacups", "d_teacup", "Chink. It's very sorry. Chink.", 0.7],
		"voice": "There's {stuff} all over the good saucers, love. And do you know, it goes?", "lost": "I put my foot down. I just put my foot DOWN, love, like a person. And here I am in {place}.", "met": "{who} broke a cup. I said, oh, GOOD. You should have seen their face.", "swap": "Is that {thing}? I'd get the good tea out for that. I'd get it out on a Tuesday."},
	"bag": {"mix": ["The Sleeping", "Bag"], "place": "zzz, somewhere warm, zzz", "stuff": "snoring",
		"leak": [["d_bagfind", {"n": 3}, 1.5], ["d_bagfind", {"n": 0}, 1.5], ["d_teeth", {"n": 1}, 1.4], ["d_bagfind", {"n": 1}, 1.6], ["tent", {}, 1.0]],
		"things": [["d_bagfind", {"n": 0}, 0.9, "A flashlight"], ["d_bagfind", {"n": 1}, 0.8, "Half a cracker, with marshmallow"], ["d_bagfind", {"n": 3}, 0.7, "A bear called Barnaby"]], "run": ["marshmallows", "d_bagfind", "It bounces. It's a bit fluffy. It's from 1998.", 0.7],
		"voice": "Zzz. There's {stuff} in with me. Zzz. It's all right. There's room.", "lost": "Zzz. I've rolled over. Zzz. I think I've rolled into {place}. Zzz.", "met": "Zzz. {who} snores. Zzz. It's NICE. It's like the sea. Zzz.", "swap": "Zzz. Is that {thing}? Zzz. Put it down the side. Everything's down the side."}}

## Dreams in pieces, where nobody can be walked home and there's nowhere to race: the pieces don't join up.
const PIECES := ["jelly", "train", "orbit", "lift", "china"]
## What anybody says about a thing that isn't theirs.
const NOT_MINE := ["It's very nice. It isn't mine.", "No. Mine had a name on it. It was my name.", "I've never seen it before. It's looking at me as though I have.", "I'd remember that.", "I had one just like it. No, I didn't."]
const NOT_BIG := ["NOT MINE. I HAVE LICKED IT, SO IT COULD BE.", "NO. BUT I WILL LOOK AFTER IT. FOREVER.", "THIS IS NOT MINE. THIS SMELLS OF SOMEBODY'S UNCLE."]
const TORN := ["It's shut. Something on the other side said \"oh\".", "That's pressed flat. It'll have a crease in it, but so has everybody.", "Like a pants leg. A pants leg with a noise behind it.", "It hissed, and it went, and it left a very small draft.", "There. You can hardly see the join."]
const LOOKS := ["Hang on. What's THAT?", "Ooh. Can I just look at this?", "Wait. I've got a stone in my shoe. It's a good one.", "I've stopped. I don't know why.", "Is this bit always like this?"]
const LOOKS_BIG := ["SMELL. THERE IS A SMELL.", "WAIT. THIS BIT.", "I HAVE TO STOP HERE. IT'S IMPORTANT."]


static func has(k: String) -> bool: return MIND.has(k)
const MANY := ["commas", "feathers", "labels", "minutes", "pears", "pencil shavings", "pillowcases", "sheep", "stars", "suitcases", "tennis balls"]

static func say(line: String, what: Dictionary, who: String) -> String:
	if what.get("stuff", "") in MANY:
		for q: Array in [["There is {stuff}", "There are {stuff}"], ["THERE IS {stuff}", "THERE ARE {stuff}"], ["there was {stuff}", "there were {stuff}"], ["ROLLED IN IT", "ROLLED IN THEM"]]: line = line.replace(q[0], q[1])
	var out := line.format(what)
	return out.to_upper() if who == "Biscuit" else out


func on() -> bool: return r.on() and G.flags.round.get("with", "") != "" # not so when it's the story, the second time round
func host() -> Dream: return s.dreams[r.now().key]
func guest() -> Dream: return s.dreams[r.now()["with"]]
static func called(a: String, b: String) -> String: return "%s %s" % [MIND[a].mix[0], MIND[b].mix[1]]
static func pair(a: String, b: String) -> String: return a + "+" + b if a < b else b + "+" + a


## Somebody to leak into this one: whoever it hasn't met yet, for as long as there is one.
func partner(k: String, rng: RandomNumberGenerator, not_these: Array) -> String:
	if not has(k): return ""
	var l: Array = s.dreams.keys().filter(func(q: String) -> bool: return q != k and has(q) and not q in not_these)
	if l.is_empty(): return ""
	var seen: Dictionary = G.flags.get("pairs", {})
	var fresh := l.filter(func(q: String) -> bool: return not seen.has(pair(k, q)))
	if not fresh.is_empty(): l = fresh
	return l[rng.randi() % l.size()]


func seen() -> int: return G.flags.get("pairs", {}).size()
func all() -> int:
	var n: int = s.dreams.keys().filter(has).size()
	return n * (n - 1) / 2


# ---------------------------------------------------------------- what comes through the wall

## Told while the place is being made: the light's a bit of both, and there are things in it that aren't from round here.
func dress(d: Dream) -> void:
	var e := guest()
	var was: Color = d.p.tint
	d.p.tint = was.lerp(Cast.ink(e.guest).darkened(0.35), 0.5)
	other = null


## Told once it's there to be walked about in.
func arrive() -> void:
	var d := host()
	if r._things.has("mash"): return
	r._things["mash"] = null
	var l := r._spots(9, int(r.now().seed) + 40, 6.0)
	var leak: Array = MIND[guest().key].leak
	for i in 8:
		var q: Array = leak[i % leak.size()]
		var n := d.add(q[0], l[i].x, l[i].z, i * 77, q[1], {"s": q[2] * (1.0 if i < 5 else 0.75), "free": true})
		n.set_meta("always", true)
	if not G.did("r_home_" + host().key): _put_other(_near(l))


## Somewhere for the other one that isn't a hike from whoever's room it is: they've a lot to say to each other, and it's you that carries it.
func _near(l: Array) -> Vector3:
	var d := host()
	if not d.p.things.has("@" + d.guest): return l[8]
	var from: Vector3 = d.p.things["@" + d.guest].at * Vector3(1, 0, 1)
	var best: Vector3 = l[8]
	var far := INF
	for at: Vector3 in [l[8]] + r._spots(14, int(r.now().seed) + 71, 3.0):
		if at.distance_to(from) < 6.0 or l.slice(0, 8).any(func(q: Vector3) -> bool: return q.distance_to(at) < 2.2) or d.p.behind(at, 0.8) != "": continue
		var k := d.p.trek(from, at)
		if k >= far: continue
		far = k
		best = at
	return best


func _put_other(at: Vector3) -> void:
	var d := host()
	var who := guest().guest
	if d.p.things.has("@" + who): # they were here before the rest
		other = d.p.things["@" + who].node
		return
	if Cast.THINGS.has(who):
		other = d.being(who, at.x, at.z, 45, 1.5)
		d.p.things["@" + who].reach = 2.4
	else:
		other = d.who(who, at.x, at.z, 45)


# ---------------------------------------------------------------- what's to be done about it

func steps(rng: RandomNumberGenerator) -> Array:
	var a := host()
	var b := guest()
	var m: Dictionary = MIND[a.key]
	var o: Dictionary = MIND[b.key]
	var out := [
		{"id": "r_hello", "goal": "See how %s is" % a.guest, "sub": "There's something else in here.", "at": "@" + a.guest, "do": _hello.bind(say(m.voice, o, a.guest))},
		{"id": "r_other", "goal": "See who that is", "sub": "Somebody's lost. They've still got their slippers on." if b.guest != "Biscuit" else "Somebody's lost. He doesn't mind.", "at": "@" + b.guest, "do": _lost.bind(say(o.lost, m, b.guest))}]
	var kinds := ["tears", "sort", "swap", "chase", "hold", "walk"]
	if a.key in PIECES: kinds = ["tears", "sort", "swap", "chase"]
	var picked := []
	for i in 3: picked.append(kinds.pop_at(rng.randi() % kinds.size()))
	if "walk" in picked: # whoever's walked home isn't there for the rest
		picked.erase("walk")
		picked.append("walk")
	for i in 3: out += _job(picked[i], "r_%d%s" % [i, picked[i]], rng.randi())
	out.append({"id": "r_bed", "goal": "Make the bed", "sub": "There's two of them in it. That's what all the pulling was.", "at": "bed", "verb": "Make it", "do": func(_id: String) -> void: await host().tuck(r.finish.bind(a.guest, say(m.met, {"who": Cast.called(b.guest)}, a.guest)))})
	return out


func _job(k: String, id: String, a: int) -> Array:
	var them := guest().guest
	match k:
		"tears":
			var n := 3 + a % 2
			var ids := range(n).map(func(i: int) -> String: return id + "_%d" % i)
			return [{"id": id, "goal": "Press the seams shut", "sub": "That's where it's coming in.", "at": ids, "tool": "iron", "start": _tear.bind(ids, a), "do": _pressed, "no": {"vacuum": "It vacuumed up a bit of somebody else's evening.", "spray": "Now it's a damp hole.", "duster": "The hole giggled. It's not a hole's place to giggle."}}]
		"sort":
			var ids := range(5).map(func(i: int) -> String: return id + "_%d" % i)
			return [{"id": id, "goal": "Find out whose is whose", "sub": "It's all got mixed up.", "at": ids, "verb": "Pick it up", "start": _scatter.bind(ids, a), "do": _whose}]
		"swap":
			var x: Array = MIND[host().key].things[a % 3]
			var y: Array = MIND[guest().key].things[(a / 3) % 3]
			return [{"id": id, "goal": "See what %s wants" % host().guest, "at": "@" + host().guest, "do": _wants.bind(y)},
				{"id": id + "_b", "goal": "Ask %s about it" % them, "sub": "It's only %s." % _lower(y[3]), "at": "@" + them, "do": _trade.bind(x, y)},
				{"id": id + "_c", "goal": "Tell %s it's a deal" % host().guest, "at": "@" + host().guest, "do": _deal.bind(x, y)}]
		"chase":
			var q: Array = MIND[guest().key].run
			var n := 5 + a % 3
			var goal := "Catch %d %s" % [n, q[0]]
			return [{"id": id, "goal": goal, "sub": "They're not from this dream. They're making the most of it.", "start": _loose.bind(goal, q, n, a), "live": func(dt: float) -> bool: return r.chase != null and r.chase.tick(dt), "bot": func() -> Vector3: return r.chase.nearest(), "arrow": func() -> Vector3: return r.chase.nearest() + Vector3(0, 1.8, 0)}]
		"hold":
			return [{"id": id, "goal": "Hold the middle", "sub": "They're both pulling. Stand in the ring, and don't let either of them have it.", "start": _ring.bind(id, a), "live": _holding.bind(id), "bot": func() -> Vector3: return _at(id), "arrow": func() -> Vector3: return _at(id) + Vector3(0, 2.6, 0), "do": _held.bind(id)}]
	return [{"id": id, "goal": "Walk %s home" % Cast.called(them), "sub": "Their door's come through as well. Don't get too far ahead." if them != "Biscuit" else "His door's come through as well. Don't get too far ahead.", "start": _walk.bind(id, a), "live": _walking.bind(id), "bot": _lead.bind(id), "arrow": func() -> Vector3: return _lead(id) + Vector3(0, 2.4, 0), "do": _walked}]


## "A slice of toast" in the middle of a sentence.
static func _lower(w: String) -> String: return w.left(1).to_lower() + w.substr(1)
func _at(id: String) -> Vector3: return g.place.things[id].at * Vector3(1, 0, 1) if g.place.things.has(id) else g.you.position


func _hello(_id: String, line: String) -> void:
	var a := host().guest
	await g.talk([[a, line], [a, "Is somebody ELSE in here?" if a != "Biscuit" else "ALSO THERE IS SOMEBODY ELSE. I CAN SMELL THEIR SHOES."], ["You", ["I'll have a look around.", "Leave it with me.", "I'll go and see. Stay in bed.", "You wouldn't be the first."][int(G.flags.get("rested", 0)) % 4]]])


func _lost(_id: String, line: String) -> void:
	var a := host()
	var b := guest()
	await g.talk([[b.guest, line], ["You", "This is Room %d. Yours is Room %d." % [a.room, b.room]] if a.room != b.room else ["You", "This is Room %d. So's yours. They've gone in on top of each other." % a.room], [b.guest, "The walls are ever so thin." if b.guest != "Biscuit" else "I CAN DO DOORS."]])


# ---------------------------------------------------------------- the seams

func _tear(ids: Array, a: int) -> void:
	var l := r._spots(ids.size(), a, 9.0)
	var c := Cast.ink(guest().guest).to_html(false)
	for i in ids.size():
		if G.did(_step(ids[i]) + ":" + ids[i]) or g.place.things.has(ids[i]): continue
		host().add("d_tear", l[i].x, l[i].z, 45, {"c": c, "n": i}, {"id": ids[i], "name": "A torn seam", "fix": true, "free": true, "look": "You can see through it. It's %s." % MIND[guest().key].place})
		g.place.things[ids[i]].reach = 2.6


func _step(id: String) -> String: return id.left(id.rfind("_"))


func _pressed(id: String) -> void:
	Sound.play("fizz")
	g.bark(TORN[(int(id.right(1)) + int(r.now().seed)) % TORN.size()])
	host().gone(id)
	await g.wait(0.4)


# ---------------------------------------------------------------- whose is whose

## Three of one, two of the other, and nobody's told which.
func _things(a: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = a
	var x: Array = MIND[host().key].things.map(func(q: Array) -> Array: return q + [0])
	var y: Array = MIND[guest().key].things.map(func(q: Array) -> Array: return q + [1])
	var l := x + y
	for i in range(l.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var was: Array = l[i]
		l[i] = l[j]
		l[j] = was
	return l.slice(0, 5)


func _scatter(ids: Array, a: int) -> void:
	r._things["sort"] = _things(a)
	var l := r._spots(5, a + 3, 6.0)
	for i in 5:
		if G.did(_step(ids[i]) + ":" + ids[i]) or g.place.things.has(ids[i]): continue
		var q: Array = r._things.sort[i]
		host().add(q[0], l[i].x, l[i].z, 45, q[1], {"id": ids[i], "name": q[3], "free": true, "s": q[2]})
		g.place.things[ids[i]].reach = 2.4


func _whose(id: String) -> void:
	var q: Array = r._things.sort[int(id.right(1))]
	var them := [host().guest, guest().guest]
	var i := await g.ask("You", "%s. Whose is this?" % q[3], ["%s's." % Cast.called(them[0]), "%s's." % Cast.called(them[1]), "Mine, now."])
	if g.robot: i = int(q[4])
	if i == int(q[4]):
		Sound.play("item")
		g.tip(0.75)
		g.bark("Back where it goes.")
	elif i == 2:
		Sound.play("bad")
		await g.talk(["You put it on the cart. The cart looks at you. You take it back off the cart.", "It was %s's." % Cast.called(them[int(q[4])])])
	else:
		Sound.play("bad")
		var no := NOT_BIG if them[i] == "Biscuit" else NOT_MINE
		await g.talk([[them[i], no[hash(id + q[3]) % no.size()]], "It was %s's, then." % Cast.called(them[int(q[4])])])
	host().gone(id)


# ---------------------------------------------------------------- a fair swap

func _wants(_id: String, y: Array) -> void:
	var a := host().guest
	await g.talk([[a, say(MIND[host().key].swap, {"thing": _lower(y[3])}, a)], ["You", "It's %s's. I could ask." % Cast.called(guest().guest)]])


func _trade(_id: String, x: Array, y: Array) -> void:
	var b := guest().guest
	await g.talk([["You", "Would you part with %s?" % _lower(y[3])], [b, "For what?" if b != "Biscuit" else "FOR WHAT? I MEAN YES. I MEAN FOR WHAT?"], [b, say(MIND[guest().key].swap, {"thing": _lower(x[3])}, b)]])


func _deal(_id: String, x: Array, y: Array) -> void:
	var a := host().guest
	Sound.play("win", -6.0)
	g.tip(2.0)
	await g.talk([["You", "It's yours, if %s can have %s." % [Cast.called(guest().guest), _lower(x[3])]], [a, "Is that all? I've got HUNDREDS." if a != "Biscuit" else "DEAL. DEAL DEAL DEAL."], "You carry %s one way, and %s the other. They pass each other on the cart, and nod." % [_lower(x[3].get_slice(",", 0)), _lower(y[3].get_slice(",", 0))]])


func _loose(goal: String, q: Array, n: int, a: int) -> void:
	if r.chase and not r.chase.left.is_empty() and is_instance_valid(r.chase.left[0][0]): return
	r.chase = Chase.on(g, goal, r._spots(n, a, 5.0), func(i: int, at: Vector3) -> Node3D: return host().add(q[1], at.x, at.z, i * 50, {"n": i, "r": 0.4, "c": Dreamy.hue(i * 0.21).to_html(false), "s": 1.0, "lit": 1, "loud": 0, "w": 2.0, "hat": 1 + i % 3 if q[1] == "d_sheep" else 0}, {"s": q[3]}), [q[2], "Got you.", "Back you go.", "Through the wall with you.", "It says it was homesick anyway.", "That one waved."], 3.4 + (a % 3) * 0.5)


# ---------------------------------------------------------------- two people, one blanket

func _ring(id: String, a: int) -> void:
	_hold = 0.0
	_side = 1.0
	if g.place.things.has(id): return
	var at: Vector3 = r._spots(1, a + 5)[0]
	host().add("d_holdring", at.x, at.z, 0, {"c": Cast.ink(host().guest).to_html(false), "b": Cast.ink(guest().guest).to_html(false)}, {"id": id, "name": "The middle", "free": true})


## They take turns to pull. It counts for as long as you're in the ring, and wears off when you aren't.
func _holding(dt: float, id: String) -> bool:
	var d := g.you.position * Vector3(1, 0, 1) - _at(id)
	var t := r._t
	var was := _side
	_side = signf(sin(t * 0.9) + sin(t * 2.3) * 0.5)
	if d.length() < 9.0:
		g.push = Vector3(1, 0, -1).normalized() * _side * Settings.by(1.5, 2.3) * (0.7 + absf(sin(t * 1.7)) * 0.5)
		if was != _side: Sound.play("whoosh", -12.0, 0.8 if _side > 0.0 else 1.1)
	else: g.push = Vector3.ZERO
	if g.robot: g.push = Vector3.ZERO
	var before := int(_hold * 10.0)
	_hold = clampf(_hold + (dt / Settings.by(7.0, 10.0) if d.length() < 2.3 else -dt * 0.1) * (1.0 if g.robot == null else 9.0), 0.0, 1.0)
	if int(_hold * 10.0) != before:
		g.ui.goal("Hold the middle", "%d%%. %s's got hold of it." % [roundi(_hold * 100), Cast.called(host().guest if _side > 0.0 else guest().guest)])
		if int(_hold * 10.0) > before: Sound.play("tick", -8.0, 0.7 + _hold * 0.6)
	if _hold < 1.0: return false
	g.push = Vector3.ZERO
	return true


func _held(_id: String, id: String) -> void:
	Sound.play("win", -4.0)
	g.tip(2.5)
	await g.talk([["Both sides stop at once. There's a bit of an embarrassed silence, and then a lot of blanket.", "Everybody lets go to be polite. It's the first thing they've agreed on.", "It stops. It turns out there's plenty of it. There always was. They'd only been looking at the edge.", "They both give up in the same second, and each of them thinks they've lost."][int(G.flags.get("rested", 0)) % 4], [guest().guest, "I didn't know anybody ELSE was holding it." if guest().guest != "Biscuit" else "I THOUGHT IT WAS A GAME. IT WAS A GOOD GAME."]])
	host().gone(id)


# ---------------------------------------------------------------- seeing somebody home

func _walk(id: String, a: int) -> void:
	_gone = 0.0
	_look = 0.0
	_way = PackedVector3Array()
	_stop = []
	if not is_instance_valid(other):
		_put_other(r._spots(1, a + 8)[0])
	var from := other.position * Vector3(1, 0, 1)
	var best := from
	for q: Vector3 in r._spots(9, a + 5, 5.0):
		if absf(q.distance_to(from) - 34.0) < absf(best.distance_to(from) - 34.0): best = q
	if not g.place.things.has(id):
		host().add("d_homedoor", best.x, best.z, 45, {"n": guest().room, "c": Cast.ink(guest().guest).to_html(false)}, {"id": id, "name": "Room %d" % guest().room, "free": true})
	for i in roundi(Settings.by(1.0, 2.0)): _stop.append(6.0 + i * 8.0)


## They've stopped to look at something, and won't come on till they're fetched.
func _lead(id: String) -> Vector3:
	if is_instance_valid(other) and (_look > 0.0 or other.position.distance_to(g.you.position) > 6.0): return other.position * Vector3(1, 0, 1)
	return _at(id)


func _walking(dt: float, id: String) -> bool:
	if not is_instance_valid(other): return false
	var big := guest().guest == "Biscuit"
	var me := other.position * Vector3(1, 0, 1)
	var you := g.you.position * Vector3(1, 0, 1)
	var door := _at(id)
	var man := other as Person
	if man: man.speed = 0.0
	if _look > 0.0:
		if you.distance_to(me) < 1.9:
			_look = 0.0
			g.bark("Coming!" if not big else "COMING! COMING!", other, 2.05 if man else 2.6)
		return false
	if not _stop.is_empty() and _gone > float(_stop[0]) and me.distance_to(door) > 5.0:
		_stop.pop_front()
		_look = 1.0
		var l := LOOKS_BIG if big else LOOKS
		g.bark(l[(int(_gone) + int(r.now().seed)) % l.size()], other, 2.05 if man else 2.6)
		Sound.play("hoot", -14.0)
		return false
	if me.distance_to(door) < 2.6: return true
	var near := you.distance_to(me)
	var to := door if near < 6.5 and you.distance_to(door) < 4.0 else you
	if near > 9.0 or near < 1.6 and to == you: return false # too far to see you, or right behind you
	if _way.is_empty() or _way[-1].distance_to(to) > 1.2:
		_way = g.place.path(me, to)
		if not _way.is_empty(): _way.remove_at(0)
	if _way.is_empty(): return false
	var d := (_way[0] - me) * Vector3(1, 0, 1)
	var pace := 3.8 if g.robot == null else 9.0
	var step := d.limit_length(pace * dt)
	if d.length() < 0.15: _way.remove_at(0)
	me += step
	_gone += step.length()
	other.position = Vector3(me.x, maxf(g.place.floor_at(me), -9.0) + (0.0 if man else absf(sin(r._t * 9.0)) * 0.25), me.z)
	g.place.things["@" + guest().guest].at = me
	if man:
		man.speed = pace
		man.turn(atan2(d.x, d.z))
	else: other.rotation.y = lerp_angle(other.rotation.y, atan2(d.x, d.z), minf(1.0, dt * 9.0))
	return false


func _walked(_id: String) -> void:
	var b := guest().guest
	if other is Person: (other as Person).speed = 0.0
	Sound.play("door")
	g.tip(2.5)
	await g.talk([[b, "That's me. That's my door. I'd know that draft anywhere." if b != "Biscuit" else "THAT IS MY DOOR. I HAVE SCRATCHED IT. SEE."], [b, "Say goodnight to %s for me." % Cast.called(host().guest) if b != "Biscuit" else "TELL THEM GOODNIGHT. TELL THEM THEY ARE GOOD."]])
	G.done("r_home_" + host().key)
	Sound.play("lock", -6.0)
	host().grow(other, 0.0, 0.5)
	if g.place.folk.has(b): g.place.folk.erase(b)
	g.place.things.erase("@" + b)
	other = null


# ---------------------------------------------------------------- next morning

## Both of them out on the step, in dressing gowns.
func morning_after() -> void:
	var a := host()
	var b := guest()
	var met: Dictionary = G.flags.get("pairs", {})
	var fresh := not met.has(pair(a.key, b.key))
	met[pair(a.key, b.key)] = true
	G.flags["pairs"] = met
	await g.talk([[b.guest, say(MIND[b.key].met, {"who": Cast.called(a.guest)}, b.guest)]])
	g.tip(4.5 + Settings.by(0.75, 1.0) * 1.0)
	if fresh: g.ui.toast("Dreams that have met: %d" % met.size(), "Out of %d. The walls really are very thin." % all(), UI.PINK)
