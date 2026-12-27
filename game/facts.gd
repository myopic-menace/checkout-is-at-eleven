class_name Facts
extends RefCounted
## What you tell yourself when you press the tool button and there's nothing there that needs it. Something about whatever you're
## standing by, or about where you are, or just something you know. Nothing's said twice until its whole list has been round.
## Room for more, always: a line is cheap. No secrets in here, since any of them can turn up on any day.

## By what it is that's nearest.
const BY := {
	# what's out of the catalogue
	"h_slippers": ["Slippers only come in one size. It's feet that vary.", "If you warm them first, people stay another night. It's science. It's toast science.", "The left one always goes missing. The right one always knows why."],
	"h_topiary": ["You clip a bush twice a year. In between, it practices.", "That one was going to be a swan. I sneezed.", "Trees don't mind being round. It's the corners they can't hold."],
	"h_eyeshroom": ["They only blink when you do. That's manners.", "They're not staring. They don't have lids. It'd be cruel to bring it up.", "I dusted one. It cried. It was a happy cry."],
	"h_longtable": ["A long table's got no head. That's the point of it. That, and passing things.", "There's a law about odd chairs. It's that you always get the low one.", "Whoever does the dishes gets the last bit of cake. I've just made that up. It's holding."],
	"h_fountain": ["It's the same water, going around. It doesn't know. Don't.", "Pennies work out at about a wish and a half each.", "It goes up to come down. I know people like that.", "I asked it to keep the noise down. It thought I meant the water."],
	"h_moonrope": ["The moon's about a quarter of a million miles away. That one isn't. Don't lean on it.", "It pulls the tide in, a bit. It's mostly the puddle by Room 7.", "The rope's not to stop it going. It's so it's got something to hold."],
	"h_quilts": ["Every quilt's got one square that's wrong. It's on purpose. That's what they all say.", "That red one used to be a dress. The dress used to be curtains. The curtains are doing very well."],
	"h_crystal": ["You clean crystal with vinegar and nerve.", "There's four hundred bits. If you count four hundred and one, that's your earring."],
	"h_sky": ["There's a ten percent chance of rain by the desk. There's a mop at the other ninety.", "It's only small. It does all the same things, but nearer."],
	"h_ducks": ["In 1992 a ship dropped twenty-eight thousand bath toys in the Pacific. They're still turning up. They've had a lovely time.", "The big one's in charge. The little one's got ideas."],
	"h_swans": ["A swan can break your arm. It'd rather break your heart.", "They mate for life. Nobody said they'd enjoy it."],
	"h_paperlamp": ["Paper and a flame. You wouldn't think it'd work out. It's been together for centuries."],
	"h_fernurn": ["Ferns are older than flowers. They remember when it was all just green, and they'd like it back.", "An urn's a vase that's had a think."],
	"h_ear": ["Go on. Tell it something. It's all ears. It's one ear.", "It's heard about the trash. Everybody's told it about the trash.", "Corn's got ears, potatoes have got eyes. Nobody's got the whole set."],
	"h_yarn": ["You can't knit in a hurry. You can only knit, and be in a hurry.", "Dropped stitches go somewhere. I think it's the same place as the socks."],
	"h_lantern": ["A lamplighter did about three hundred lamps a night. Then he had to go around and put them all out."],
	"h_cocoa": ["You put the milk in after. You put the milk in first. I've seen families split up over it.", "The skin's the best bit. I'll not be taking questions."],
	"h_urn": ["Fries were invented three times, by people who all swore it was them."],
	"h_cushion": ["A cushion's a pillow that's gone into the family business."],
	"h_door": ["A door knocker's just a very patient fist.", "You can tell a good door by the noise it makes shutting. That one says \"good evening\"."],
	"h_lowlight": ["It's easier to dust down there. It says thank you. It rings for about a minute."],
	"h_nobody": ["A good coat keeps its shape. It's a comfort, if you don't have one."],
	"h_smalldoor": ["If it's too small for you, it isn't rude. It's for somebody else."],
	"h_number": ["There's as many numbers between six and seven as there are altogether. It gets quite crowded. They've asked for a bus."],
	"h_shadow": ["Your shadow's longest first thing and last thing. In the middle of the day it's having its lunch."],
	"h_kettle": ["A watched pot does boil. It just gets shy."],
	"f_box": ["A suggestion box is a mailbox that's been to a meeting.", "There was a shogun who put out a suggestion box, in 1721. He kept the key himself. I'd have liked him.", "Fold it twice. Once for tidy, and once so nobody sees."],
	"h_tonight": ["Chalk's millions of very small sea creatures. They'd be so pleased to know there's cocoa."],
	# the motel, mended
	"m_boards": ["Boards keep the weather out, and somebody in.", "There's a knot in that one that's been watching me. I've waved."],
	"m_weeds": ["A weed's only a flower that didn't book.", "Dandelions tell the time. That one says it's half past Walt."],
	"m_porch": ["A porch is for sitting on while you decide whether to go in.", "The third board creaks. The other boards are proud of it."],
	"m_winbox": ["Geraniums thrive on neglect. I'd love a job like that."],
	"m_bed_tall": ["Hollyhocks grow a foot a week. Then they look over the wall, and stop.", "Bees only ever talk about directions. I've had guests like that."],
	"m_poolside": ["Pool lamps are only bulbs that weren't told.", "NO RUNNING. NO DIVING. NO PETTING THE DEEP END.", "You've got to wait an hour after eating. The pool's just eaten."],
	"p_bunch": ["You need about four thousand balloons to lift one person. Nobody's ever told the four thousand.", "They're never in the way. They're just above it."],
	"p_balloon": ["A balloon's mostly someone else's breath. Be polite to it.", "It squeaks when it's thinking.", "Tie it to your wrist, and you've both got somebody."],
	"p_cake": ["Cake's only bread that got invited.", "It's always the corner piece that people lie about."],
	"p_castle": ["You're supposed to take your shoes off. It's ticklish.", "It's got no upstairs. It's all upstairs."],
	"p_boat": ["Every boat's got a name, so you've got something to shout.", "You launch it backward, so it can see who's waving."],
	"p_thermo": ["Sixty-eight. It's not a temperature. It's a way of life.", "Every house has got somebody who turns it up, and somebody who knows."],
	"p_poodle": ["It's one long balloon, all the way through. So are most poodles."],
	"p_arch": ["You walk in under it, and you've arrived. That's all an arch does. It's plenty."],
	"p_puff": ["The edge of a cloud's always further off than you'd think. Go carefully anyway."],
	"m_parasol": ["A parasol's an umbrella on vacation.", "It's always the next one along that's got the shade."],
	"m_board": ["It's called a springboard. It works all year.", "The trick to diving's to have already gone."],
	"m_fire": ["A fire's a good listener. It pops in the right places.", "You always sit where the smoke's going to be. It's a gift.", "A marshmallow's done just before you look at it.", "The loud pop's never the log you're watching."],
	"m_log": ["Everybody's got a favorite log. They don't talk about it."],
	"m_some": ["SOME VACANCY. That's how I feel on a Monday."],
	"m_griddle": ["The first pancake's always for the pan."],
	"m_dogbed": ["He only uses it to keep his toys comfy. He sleeps on my foot."],
	"m_scope": ["A telescope's only a very slow window. You're looking at last Tuesday."],
	"m_lamb": ["That lamb's never missed a night. It counts itself."],
	"m_halfway": ["Halfway's the only place you can see both ends from."],
	"m_praise": ["We had a complaint in there once. It turned out to be a spoon."],
	"m_review": ["Eleven out of ten. The ten's lodged an appeal."],
	"m_jokes": ["I read one of those a week. Any more, and it's a prescription."],
	"m_lane": ["The slow lane's got a waiting list. It's a slow one."],
	"d_soap": ["Soap's the only thing that gets smaller by being good at its job.", "A bar of soap's never dirty. It's only ever been somewhere dirty."],
	"d_lost": ["Things aren't lost. They know exactly where they are. It's you that doesn't.", "It's always in the last place you look. I look there first now. It's moved."],
	"lamppost": ["That lamppost comes on at dusk. If it's a nice dusk, it waits.", "Moths think that's the moon. The moon's never said anything.", "Walt changes that bulb twice a year. He tells it about his knee.", "There are ten lampposts in Yawning Gap. One of them's just tall."],
	"pine": ["That pine's a hundred years old. It doesn't look a day over ninety-eight.", "Pine needles get everywhere. I found one in a boiled egg.", "Trees sleep standing up. So do I, on a Friday.", "You can tell how old a tree is by asking it. You've got to be patient."],
	"bush": ["That's a bush. It wanted to be a tree. It's happier now.", "Something lives in there. It pays its own way.", "Somebody trimmed that once. It was a poodle for a week."],
	"rock": ["That rock's been there longer than the motel. It's never complained about the noise.", "That rock's about the right height to sit on. It's been waiting for somebody to say so.", "It's a rock. There isn't a trick to it."],
	"bench": ["Nobody's ever sat on a bench by accident.", "Benches are for two people who've run out of things to say, and like it.", "That bench has got a little brass plate. It says \"MIND THE LITTLE BRASS PLATE\"."],
	"waitbench": ["A waiting bench is the same as an ordinary one, only longer.", "There's always one seat with a coat on it. There's never anyone with the coat."],
	"vending": ["B6 is a sandwich. Nobody's ever pressed B6.", "It takes quarters, dimes, and one particular button off Leon's coat.", "If you say thank you, it drops two."],
	"laundry": ["A dryer eats one sock in nineteen. I worked it out. I had the time.", "Warm towels are the closest thing there is to being forgiven.", "Whites, colors, and things you'd rather not ask about. Three piles."],
	"mailbox": ["The mail comes at ten. The mail's always surprised to be here.", "Somebody mailed a jello in there. It got where it was going.", "A letter weighs the same whatever's in it. I've never been convinced."],
	"newsbox": ["Pim fills that on a Tuesday and it's empty by Tuesday. Pim buys most of them.", "The biggest headline there's ever been here was \"CLOUD\"."],
	"binoculars": ["A quarter gets you two minutes. The view stays put, if you don't have a quarter.", "If you look in the wrong end, everything's somebody else's problem."],
	"flowerbed": ["That's a flowerbed. I've never made it. It makes itself.", "Marigolds keep the greenfly off. Nobody's told the greenfly.", "Maureen talks to those. She's a lot nicer to them than she is to me.", "Put it straight, and the flowers do the rest. Put it crooked, and everybody asks if you're all right."],
	"plant": ["That's plastic. Somebody's been watering it. It's never liked to say.", "It leans toward the window. So does Otis."],
	"counter": ["Every counter's got a spot that's been leaned on more than the rest. That's the good spot.", "I could wipe a counter in my sleep. I have. It was a dream about a counter.", "A counter with a gap in it is only some cupboards that aren't speaking."],
	"stove": ["Four rings. Three of them work. The other one's got opinions.", "A pan's not hot till it says so."],
	"icebox": ["If you open it quickly enough, the light's still putting its shoes on.", "There's always half a lemon. It's not always the same half."],
	"jukebox": ["Button eleven plays the same tune, whatever you put on the label.", "If you kick it, it plays a waltz. If you kick it twice, it plays the same waltz, hurt."],
	"booth": ["You can fit six in a booth if two of them are in love.", "The best booth's by the window. The best seat's the one facing the pie."],
	"bed": ["Hospital corners: forty-five degrees, tuck, and don't look back.", "Everybody's got a side. Even people who sleep in the middle. It's the middle.", "A good mattress lasts ten years. A good pillow lasts till somebody borrows it."],
	"lamp": ["The switch is never where you'd think. It's where somebody else would think.", "A lamp makes a room look as if somebody's about to come back to it."],
	"desk": ["The top drawer's pens. The second drawer's pens that don't work. I don't know why there's a second drawer.", "There's a bell. You only ring it once. The second ring's for you."],
	"suitcase": ["Nobody's ever worn everything they packed. There's a sweater in there that's seen the world, and never been let out.", "If it won't shut, sit on it. If it still won't, it's got a point."],
	"tent": ["Tents sleep four. They mean four of somebody else.", "A tent's just a building that isn't sure."],
	"mushroom": ["Don't eat that one. Don't eat the other one either.", "Mushrooms come up overnight. They're the only ones who like the late shift."],
	"doghouse": ["It's bigger inside. Dogs know people. They know a fellow.", "It's got a name over the door. It says \"ME\"."],
	"car": ["You can tell how long somebody's been driving by how they shut the door.", "There's a map in every glovebox, and it's been folded wrong since the day it was bought."],
	"h_van": ["You can fit nine suitcases on the roof of one of those. Or eight and a flamingo.", "Nobody's lost if they've got a map. They're just not where the map is."],
	"d_cards": ["There's always one that's been put in upside down. It's nearly always the best one.", "People always take the one behind the front one. I don't know what they think happened to the front one."],
	"arcade": ["Most arcade machines only want a quarter and some company.", "There was one where you were a frog, and all you wanted was to get home. I think about that frog.", "If you put your initials in, you're in there for good. I'm in the one in the diner, twice."],
	"d_truck": ["Eighteen wheels. You only miss one if it goes.", "Harlan says a truck's just a small house that's late."],
	"d_tenement": ["Six floors, no elevator. The people at the top have got lovely calves.", "There's always one window with a light on. You never find out."],
	"d_star": ["Stars aren't hot when you get close. They're about the same as a mug.", "You can fold a star in three. It'll never be a square."],
	"d_paperboat": ["Paper boats go wherever they like. That's why nobody insures them."],
	"d_sheep": ["Sheep count people to get to sleep. It takes them longer. We don't line up."],
	"d_pillow": ["Shake it by the corners, never the middle. You wouldn't like it.", "Geese are born with a pillow's worth. They'd rather keep it."],
	# who comes once it's got about
	"x_window": ["Glass is only sand that's been talked into it.", "A window's a picture that somebody has to clean."],
	"x_haul": ["You're allowed to keep a shell. You're supposed to check that nobody's in.", "An anchor's the only thing on a boat that's happier off it."],
	"x_fridge": ["The light does go off when you shut it. There's a switch. It doesn't stop you wondering.", "Everything in a refrigerator is waiting for somebody to have an idea."],
	"x_scope": ["A telescope makes things nearer without them having to do anything. I'd like one for the laundry.", "The first ones were for looking at ships. Then somebody tipped one up."],
	"x_table": ["A round table's got no corners, so nobody can be put in one."],
	"x_drift": ["Fresh snow's mostly air. So's a good pillow. So's a good excuse.", "It's quieter when it's snowed. It soaks it up. I've got a towel that does that."],
	"x_ball": ["You need three for a person. It's two for a bowling pin."],
	"x_line": ["Mittens on a string can't be lost. They can only be lost together."],
	"x_pane": ["If you breathe on a window, you can write your name. If you breathe on it again next week, it's still there."],
	"x_little": ["There's a village in England with a model of itself in it. The model's got a model in it. That's got one too.", "The smaller the house, the harder it is to do the stairs."],
	"x_streetbed": ["It takes about two minutes to make a bed. If you live to eighty, that's nearly six weeks. It's been worth it.", "There's no such thing as the last bed. There's just one you get into."],
	"x_list": ["If you put \"write a list\" at the top of a list, you've already done one."],
	"x_rabbit": ["A towel rabbit takes one towel and two washcloths. The ears are all wrist.", "Rabbits sleep with their eyes open. It's how you know that one's real. It's a towel."],
	# what gets out, and what goes wrong in the street
	"gnome": ["A gnome can keep still for years. After the second one it's showing off.", "They were invented to help in the garden. Nobody's ever seen one lift a finger. He's got a rod.", "He's smiling. He knows where the trowel is."],
	"cow": ["Cows lie down when it's going to rain. They also lie down when it isn't. It keeps you guessing.", "A cow's got one stomach with four rooms in it. That's a better motel than some.", "You can lead a cow upstairs. It's down she won't do. Ask me how I know."],
	"dinosaur": ["We're nearer to that than that was to the other kind. Sixty million years, and nobody left a note.", "Most of them were about the size of a chicken. They never put that one on the lunchbox.", "It wouldn't fit in Room 6. I've measured. I had a slow Wednesday."],
	"tractor": ["A tractor's got a top speed, and it's behind you.", "Big wheels at the back, little ones at the front. It's always going slightly uphill, in its heart."],
	"statue": ["They cleaned a statue in Paris once, and it turned out to be smiling.", "It's somebody. They'll come back for it.", "You never see a statue of anybody looking for their glasses."],
	"d_piano": ["A piano's got eighty-eight keys, and I don't have a door for any of them.", "There's about twenty tons of pull in those strings. It's just sitting there, being polite about it.", "It takes four people to move a piano, and one to say \"left a bit\"."],
	"d_flagpole": ["If you plant a flag on something, it's yours. I did one on the last bun."],
	"d_plug": ["Three prongs. One's live, one's not, and one's just there for its friends."],
	"d_pancakes": ["The record for flipping one's over thirty feet up. It's not on the record who caught it.", "The first one's for the pan. The last one's for whoever's doing the dishes."],
	"d_cactus": ["A big one holds a ton of water. It doesn't like to be asked.", "They only grow arms after about seventy years. Before that they have nothing to say."],
	"d_bigspoon": ["You could stir a pool with that. Leon's asked.", "It was a normal spoon. Somebody was hungry."],
	"d_bigdoor": ["It's a door to the same place. It just makes more of it."],
	"d_oddsock": ["It's not odd. It's the only one here that's sure of itself.", "There's no such thing as an odd sock. There's a pair, on two different trips."],
	"d_mitten": ["A mitten's a glove that's stayed friends."],
	"d_globe": ["The snow in those used to be made of bone china. Now it's not, and it's stopped rattling.", "If you shake it, it's winter. If you put it down, it's April. You're very powerful."],
	"d_bubbles": ["A bubble's always round. You can blow it through a square. I've sat up trying."],
	"lavalamp": ["It was an egg timer, to begin with. Somebody watched it, and missed the egg."],
	"d_umbrella": ["There's more left on trains than there are trains."],
	"cork": ["Cork's bark. They take it off every nine years, and the tree says nothing, and does another.", "Anything pinned at eye level is important. Anything lower's a cat."],
	"washer": ["Four minutes left. It's had four minutes left since ten o'clock.", "It's not eating the socks. It's introducing them to each other."],
	"stool": ["Diner stools spin so you can leave without being rude to anybody.", "Three legs never wobble. Four legs is just showing off."],
	"rug": ["You lift a rug, you find out who you work with.", "A rug only ever slips for an audience."],
	"pool": ["Nobody's allowed to run by a pool. The water runs. Nobody says a word.", "It takes about a day to fill a pool with a hose, and one look away to flood a parking lot."],
	"fridge": ["The light does go off. I sat in there and checked. Don't sit in there and check.", "That hum's a B flat. Most of the country's humming along, and nobody's ever asked it to."],
	"busstop": ["Any bus stop's a good bus stop if you're not in a hurry. Then it's just a bench with ambitions."],
	"armchair": ["If you want to know where somebody's lost everything, it's down the side of that.", "I found a dollar ten, a comb and half a letter in one of those. The good half."],
	"lawnchair": ["There's a knack to folding one. Nobody's got it. Some people have got a lawn chair that likes them."],
	"neon": ["Neon only really glows red. All the other colors are some other gas, doing an impression."],
	"coffee": ["Goats found coffee. They wouldn't go to bed. A man had a word with the goats, and here we all are."],
	"table": ["Fold a napkin in seven and it'll fix any table. It won't fix the floor. Nobody ever blames the floor."],
	"filing": ["It's all filed under M, for Motel. It's quicker than you'd think."],
	"couch": ["A couch is where you sleep when you're not going to sleep."],
	"crate": ["This way up, it says. It's never been that way up."],
	"shelf": ["Everything on a shelf's waiting to be asked about. That's all a shelf is.", "The top of a shelf's the best shelf. It's the only one with no ceiling."],
	"picture": ["You can straighten a picture. You can't make it stay straightened. It's seen the room, and it's got its own opinion."],
	"dresser": ["The bottom drawer's always the stuck one. It's got the most to think about."],
	"bar": ["It's a counter till six. Then you put a lamp on it, and it's a bar."],
	"monitors": ["Eight hours of somebody asleep, on a tape. It's my favorite show. There's a bit where he turns over."],
	"bigsign": ["You can see that sign from the interstate, if the bulb's in the mood."],
	"d_mill": ["A windmill's only a building that's waving."],
	"d_castle": ["It takes about one bucket of water to eight of sand. After that it's up to you and the tide."],
	"d_wheel": ["A wheel's got no memory. If it's been nothing six times running, the seventh it's still only thinking about it."],
	"d_stage": ["Actors don't whistle backstage. The ropes used to be worked by sailors, and a whistle meant \"let go\"."],
	"d_balloon": ["Helium's a gas that's got somewhere to be.", "In 1982 a man tied forty-two balloons to a lawn chair and went up three miles. He'd packed sandwiches."],
	"d_news": ["Yesterday's news keeps better than today's. It's had time to set."],
	"d_bigbutton": ["Buttons were only for show, to start with. It took somebody ages to think of the hole."],
	"d_bigshoe": ["Shoes didn't use to have a left and a right. You just had to hope."],
	"d_bigcuptea": ["Nobody's ever finished a cup of tea that size. There's always a cold bit at the bottom."],
	"d_barrier": ["A rope says \"please\". It's the only thing holding anybody up."],
	"d_lighthouse": ["The lamp in a lighthouse is about the size of your hand. It's the glass that does the shouting."],
	"d_latebus": ["If a bus is late enough, it's the next one, and it's early."],
	"d_cloudbank": ["A nice white cloud weighs about the same as a hundred elephants. It just doesn't go on about it."],
	"d_heron": ["A heron stands on one leg to keep the other one warm. I tried it. I fell in a dumpster."],
	"d_goldcrack": ["In Japan they'll mend a cup with gold, so you can see where it's been. I've got a mug that'd be worth a fortune."],
	"d_bigteapot": ["The dribble's got a name. It's called the teapot effect. Scientists have worked on it for years, and they've still got damp tables."],
	"d_lotus": ["You can pour water on a lotus and it won't get wet. It just isn't interested."],
	"d_teeth": ["Zippers were going to be called clasp lockers. You can see why they had another think."],
	"d_hugepillow": ["A pillow weighs more every year. Don't look it up."],
	"d_traffic": ["Most traffic jams don't have a front. Somebody braked, an hour ago, and it's still going around."],
	"d_giantclock": ["It's right twice a day. The rest of the time it's just being sociable."],
	"f_place": ["Two of everything. That's not a table. That's an invitation."], "f_note": ["If a note's that small, whoever wrote it was close by."], "f_list": ["There's nothing wrong with a drip. It's only a clock that's got one word."], "f_corners": ["It's got eleven corners. I wouldn't change one."], "f_teeth": ["I knock before I dust around these."], "f_pillows": ["Eleven pillows is one bed for somebody very long, or eleven beds for somebody very short."], "f_slipper": ["A slipper pointing in means you're home. A slipper pointing out means it's thought of something."]}

## By where you are: the town, the hallway, or whose dream it is.
const HERE := {
	"sea": ["The sea's never the same height twice. It's as if somebody's sitting up in it.", "Most of the sea has never been looked at. It's said that it doesn't mind.", "Waves don't really go anywhere. It's only the up and down that travels."],
	"moon": ["The moon's got no light of its own. It's borrowed. It's never once been late giving it back.", "It's moving away from us, an inch and a half a year. I expect it's only stretching.", "There are footprints up there from 1969. Nobody's swept. I think about it more than I should."],
	"winter": ["Snow isn't white. It's clear. It's just that there's a lot of it, and it's all looking at you.", "A snowflake takes about an hour to come down. It isn't in a hurry. It's looking for somewhere.", "It's never too cold to snow. It's only sometimes too dry. Same as Doris."],
	"you": ["You can't fall asleep on purpose. You can only leave the door open.", "People turn over about thirty times a night. Nobody's ever thanked the mattress.", "Everybody's asleep somewhere. If you listen, you can hear them getting on with it."],
	"light": ["A lighthouse can't see its own feet. It's never known if they match.", "Ships don't thank a lighthouse. They just don't hit it. That's how you know."],
	"tuesday": ["Tuesday's the day that nobody's ever written a song about. There's one. It's in a minor key.", "You can't have a bad Tuesday. You can only have a Tuesday."],
	"general": ["You can tell how a statue died by how many feet the horse has got up. If the horse isn't there, it got away.", "Pigeons don't salute. They've got their own system."],
	"fog": ["You can't fold fog. You've got to roll it.", "It isn't thick. It's just got a lot on."],
	"traffic": ["Yellow's the shortest one, and it does all the thinking.", "Green means go. It's never said where."],
	"umbrella": ["An umbrella's only ever remembered when it's too late.", "It's bad luck to open one indoors. It's worse luck for the vase."],
	"echo": ["An echo always gets the last word. It's never the word it wanted.", "If you say something nice, it comes back. That's just how it's built."],
	"snowman": ["No two snowflakes are the same. They've never been told. It'd only start something.", "A snowman's mostly carrot, by personality."],
	"town": ["Yawning Gap: two hundred and eleven people, and one goose who votes.", "It never rains here on a Monday. It isn't a rule. It's just manners.", "The first motel in Yawning Gap was a tent with a bell.", "They come here for the dreams, and then they stay for the pie, and then they've missed the bus.", "Nobody knows how deep the Gap is. Somebody dropped a piano in it, in 1922. They're still listening.",
		"The mesas go pink at six, whether anybody's looking or not.", "You can get to anywhere from here. You've got to go somewhere else first.", "The town clock's four minutes slow. We've all agreed not to mention it.", "The road was meant to go around. It saw the diner.", "It's quiet here. Listen. That's the quiet. That's what it sounds like.", "The goose doesn't have a name. It's got a reputation.", "They tried to put the town on a map once. It wouldn't lie flat."],
	"hall": ["I shouldn't be here. I'm in my socks.", "The carpet's the same as the one upstairs. We don't have an upstairs.", "Hallways are only rooms that couldn't make their minds up.", "I'm not scared. I'm holding a duster.", "There are eleven lamps between here and there. There were eleven last time as well.", "Wallpaper's there to hide the wall. I've never asked from what."],
	"breakfast": ["Syrup finds its own level. The level's your sleeves.", "Toast lands butter side down because the butter wants to see.", "Harlan's not had a sit-down breakfast in nineteen years. That's nearly seven thousand mornings of steering.", "Bacon curls because one side shrinks faster than the other. I know couples like that.", "There's a bridge in there somewhere. You've only got to iron it."],
	"dog": ["A dog's nose is ten thousand times better than mine. It knows what I had on Tuesday. It's not going to say.", "In dog years, I've been on this shift two weeks.", "Every dog thinks it's you that's come back from the war."],
	"laundry": ["Cold wash for galaxies. Hot wash, and you get a smaller galaxy.", "You can't iron a nebula. You can only hang it up straight and hope.", "The night's only the day, inside out, drying."],
	"luggage": ["One bag in every two hundred goes missing. It's usually having the better vacation.", "They call it the lounge because nobody can.", "If you hear your own name over a loudspeaker, it's never good news. It's never jam."],
	"phones": ["A telephone rings four times before it starts taking it personally.", "The first thing anybody ever said on a telephone was \"come here\". It's been downhill since.", "You can tell who's calling by how it rings. That one's an aunt."],
	"opera": ["Break a leg. It means good luck. Don't say it to a table.", "Everybody in the audience thinks he's looking at them. He's looking for the exit.", "The back row's the best row. You can see all the hats."],
	"tide": ["High tide's twice a day. Low tide's just the sea having a think.", "Swimmers go in lanes because they have nothing to say to each other.", "Crabs go sideways so that nobody can say they're leaving."],
	"train": ["You don't feed a fire. You ask it what it could manage.", "Sheep travel second class. They could go first. They don't like the cushions looking at them.", "If you can hear the whistle, you've either missed it or you're on it.", "A train's the only place where looking out of the window's an activity.", "Sheep will follow anybody who looks as if they know where they're going. I've stopped looking like that."],
	"jelly": ["You can't stay mad on jelly. Better people than me have tried.", "Lime's the funniest one. It's something to do with the K sound it doesn't have.", "It isn't solid and it isn't liquid. It's just enjoying itself."],
	"mountain": ["The top's only a third of the way. There's the sitting down, and there's the coming back.", "A thread count of four hundred. I've climbed worse.", "People climb a mountain because it's there. Nobody's ever sat on a bench for a better reason.", "There's always somebody who's been up already. They'll tell you about it."],
	"gameshow": ["Nobody's ever won the car. The car's a drawing.", "The applause sign's got a dimmer switch. That's for sad prizes.", "Behind door three, there's a man whose job it is to be behind door three.", "Eleven seconds is longer than you'd think. Try holding a door for it."],
	"roller": ["You don't fall over on skates. You arrive early.", "The trick to skating's looking where you want to go. That's the trick to most of it.", "Left foot, right foot, sorry, sorry.", "Roller skates were first worn to a party in London, in about 1760. He went straight into the mirror."],
	"library": ["The quietest thing in a library's the book you were looking for. It's gone.", "If you fold the corner of a page down, a librarian somewhere sits up in bed.", "Cliffs are just shelves that nobody's dusted."],
	"choir": ["An echo's only the mountain being polite.", "Altos hold the whole thing up, and nobody's ever thrown them a flower.", "Always breathe before you sing. That goes for most things."],
	"quarry": ["Goose down's from geese. Quarry down's from quarries. You've got to blow it off the rock.", "Wild pillows sleep all day. Then they have a lie-down.", "Never wake a sleeping pillow. It doesn't do anything. It's just a shame."],
	"weather": ["You can get a good fog for a dollar fifty, but you can never find the shop again.", "There's no such thing as bad weather. There's just some that's been left out.", "Thunder's sold by the yard."],
	"cake": ["The bottom tier's fruit. It's load bearing.", "Icing sets in four hours. Romance varies.", "Never build on sponge. That's in the Bible, near enough."],
	"golf": ["Look where it'll stop, not where it'll start. That goes for the cart as well.", "Golf's a good walk with a grudge.", "You shout \"fore\". Nobody's ever found out what the other three were.", "The hole's always the same size. It's you that changes."],
	"socks": ["They don't get lost. They get out.", "A sock's right way out is a matter of opinion. It's the sock's opinion.", "Deserts are cold at night. You'd think they'd bring something."],
	"clock": ["A minute's sixty seconds, unless there's a kettle on it.", "It's quarter past somewhere.", "Time flies. I've seen the droppings."],
	"pears": ["A pear's ripe for ten minutes. You'll be in the bath.", "Never pick a pear that isn't ready. It'll bring it up later.", "You can't compare apples and pears. I've done it. The pears cried."],
	"exam": ["Always read the question. It likes to be asked nicely.", "If you don't know, put C. If you do know, put C and look worried.", "Show your work. Hide your crying."],
	"garden": ["Carrots help you see in the dark. That's why you never see a rabbit with a flashlight.", "You can't hurry a zucchini.", "Talk to your vegetables. Don't get attached. It's soup on Thursday."],
	"orbit": ["Up here the mail arrives slightly out of breath.", "You can see your house. It's asleep.", "Coffee goes around the Earth in ninety minutes. It's still too hot."],
	"balloon": ["No news is good news. It's also very light.", "The bigger the headline, the more of it's air.", "Always look both ways. Then up."],
	"lift": ["The button for closing the doors doesn't do anything. It just makes you feel involved.", "Everybody in an elevator looks at the numbers. The numbers are sick of it.", "What goes up says \"mind the doors\".", "You're allowed to change your mind in an elevator. It's the only room that'll change with it.", "Pressing the button twice doesn't bring it sooner. It does let it know who it's dealing with."],
	"museum": ["If you stand still long enough in here, somebody'll read about you.", "The most looked-at thing in any museum's the way out.", "It's not old. It's just stopped being in a hurry."],
	"beacon": ["Lighthouses don't go anywhere. That's how you find them.", "The light goes around so that everybody gets a turn.", "Fog's a cloud that's sat down."],
	"china": ["They only call it a gravy boat. I've tried.", "Saying \"careful\" makes it more likely. Saying nothing makes it your fault.", "A teacup's got one handle, so it's always somebody's turn."],
	"bag": ["You lose most of your heat through your head. You lose most of your cookies down the side.", "It's called a mummy bag. I don't ask.", "There are two kinds of zipper: the one that sticks, and the one that's about to."],
	"eleven": ["I've got the right shoes on. I don't know why that helps.", "It's a big room. It's just a very big room.", "Somebody's got to do it. It's on the sheet."]}

## When there's nothing special about where you are.
const ANY := ["A jukebox remembers every quarter. It's never said which was its favorite.", "The last item on a list always takes the longest. It's had the most time to think.", "If you hand something back, it was borrowed. If you don't, it was found.", "Putting your feet up is the only exercise where the floor does the work.", "Snow's the only weather that tidies up first and makes the mess after.", "A fountain's a puddle with ambition.", "A swing works at any age. It's the getting off that has an age.", "Binoculars make everything closer except whatever you were looking for.", "A postcard's a letter that doesn't mind who knows.", "A doorknob card's the shortest letter anybody writes.", "A postcard's a picture of the place without you in the way.", "It's always darkest behind the ice machine.", "A treetop is the only part of a tree that gets any news.", "You can tell a lot about a town by its roofs. Mostly that it rains.", "A lost and found is a shop where everybody's already paid.", "The best thing on any shelf is the one nobody can explain the price of.", "One light on in a street is company. Two's a party. Three's a power bill.", "The back of a building is where it keeps its real personality. And its trash cans.", "Nobody's ever complimented a flat roof. They get on with it.", "If you walk around a building twice, it's a lap. Three times and somebody calls.", "A house number's the only thing a house has ever been asked to remember.", "Pancakes know when they're being watched. They do the other side better.", "A typewriter's a piano for people with something to say.", "A handshake with eleven parts is a conversation.", "A golf ball's got dimples because it's heard where it's going.", "Vending machines lean when they're thinking about it.", "Tweezers are a very small argument between two sticks.", "A knot's a rope that's thought about it too long.", "Snow globes only have the one kind of weather, and it's always your fault.", "A hint's only the answer with its coat on.", "Orange has no rhyme. Yellow's got plenty, and doesn't share.", "Somebody invented losing, and then had to go first.", "The shortest way between two points has usually got somebody's flowers on it.", "A cart with one good wheel has three opinions.", "Everybody walks faster past a building they owe money to.", "A clock only ticks. The tock's you, joining in.", "It's never quiet. It's only somebody else's turn.", "Pines don't whisper. They've just never been asked to speak up.", "Fog never knocks. It's in before you've got the door.", "A judge at a pool never gets wet, and doesn't want to talk about it.", "Every stage is a floor with a very high opinion of itself.", "If a diner leans, the soup knows first.", "Binoculars only make things closer to you. You're no closer to them.", "A roof's the only part of a house that's never been indoors.", "Moss hasn't hurried once, and it's got the whole north side.", "A porch light's only a lamp that's waiting up for somebody.", "Neon's a gas that found out it was pretty.", "Every street's got one house everybody knows about and nobody's been in.",
	"A label's only a rumor till you open the box.", "Nobody's ever been the second person to notice a smell.", "Every family has one member who knows what year it was. It's never the one who was there.",
	"An arrow only knows where a thing is. It's never had to walk there.", "The shortest sign ever put up said NO. Everybody still asked what about.", "A door you can't see around is mostly corner.", "A yawn's the only thing you can catch from a photograph.", "The inside of a pocket's older than the outside. Nobody knows how.", "Trains don't run late. They run, and then it's late.", "A pancake's done when it stops looking surprised.",
	"Socks don't get lost in pairs. One goes, and the other one covers for it.", "A map's always right about where the paper is.", "The first person to look under a rug found out what rugs are for.", "Nobody's ever finished a tube of lip balm. They go on ahead.", "Goldfish don't have eyelids, so they think everybody else is winking.",
	"A telescope works both ways. Nobody at the other end's ever been polite about it.", "The most-lost thing on any bus is the second glove. The first one's just been left.", "There's one spoon in every drawer that doesn't match. It thinks the others don't.", "Jigsaw puzzles come with every piece but one. The last one's sold separately, to a dog.", "If you whistle in an empty parking lot, somebody two streets over gets the tune. It's how it travels.", "An umbrella's just a very small roof that's scared of wind.",
	"The dime was the smallest thing the mint could think of, and then people started losing them.",
	"A pay phone takes about four hundred dimes before it's full. Nobody's ever told it when it was close.",
	"You can't see yourself fall asleep. Nobody's ever been awake for it.", "A fort's only a blanket that's been given a job.", "The hard part of a parade isn't the marching. It's knowing when you've run out of street.", "Ask a cat to move and it won't. Need the spot yourself, and it was just leaving.", "Swifts can stay up for ten months. They sleep on the wing, and nobody's ever had to change the sky.", "Horses can sleep standing up, but they've got to lie down to dream.", "Sea otters hold hands when they sleep, so nobody drifts off. Well. So nobody drifts off.", "It's bad luck to wake a sleepwalker, people say. It isn't. It's only awkward.", "The crust on a pie used to be called a coffin. People went right on having seconds.", "The wheels on a cart follow whatever's pushing. One of them always has its own idea.", "A zipper's two rows of teeth that can't stand each other until somebody comes between them.", "Fresh eggs sink and old ones float. It's the only time floating's a bad sign.", "Moonlight takes a bit over a second to get here. It's never mentioned the trip.", "If a machine says it's nearly your turn, it's your turn after that.", "Real maple syrup takes about forty gallons of tree to make one of syrup. Go easy.", "Dominoes only want one thing, and it's next to them.", "You can't count sheep and listen to them. Pick one.", "Every snowman's made of the same three ideas.", "A bubble's round because it's the least it can do.", "Coffee spills because a cup sloshes at just about the speed people walk. Somebody measured it. It isn't you.", "Every foghorn's got its own pattern, long ones and short ones, so you know which rocks you're about to hit.", "The first traffic light was in London, in 1868. It ran on gas, and it blew up. They went back to waving.", "If you want to know when to tell the end of a joke, watch the chairs. They creak forward.", "A crumb's only toast that's set out on its own.", "The second time you make a bed, it helps.", "You can roll a rug out all at once. It's stopping it that's the job.", "A parasol only works if you put it up. Lying down, it's a stick with opinions.", "A sign goes in front of the roof. It's no good telling the roof what you sell.", "Hair goes up, and a hat goes on. One of them's got to give, and it's never the hat.", "A cat can lie on its back without going through the floor. It's one of the first things they're taught.", "Weather's got no business indoors. It never wipes its feet.", "A bench only works if you sit on it. You'd be amazed.", "Nine cups stack better than eight. The eighth's got somebody to lean on.", "Shopping carts were invented in 1937, and nobody would touch them. He had to hire people to walk around the store pushing one.", "I gave the squeaky wheel a name. It stopped. I think that's all it wanted.", "The first bicycles didn't have pedals. You sat on it and ran. It was a walk, with a chair in it.", "Nobody ever faces the back of an elevator. Try it. People think you know something.", "Pancakes are older than plates, nearly. They found flour on a stone that was thirty thousand years old. Somebody was late for breakfast.", "A doctor wired a jelly up to a brain machine in 1974, and it said there was somebody in. Nobody's asked the jelly.", "A day off's just a day that nobody's written on.", "If you sit down for a minute, it's never a minute. It's either less or it's lunch.", "You can fold a sheet of paper seven times. You can fold a towel four. Then it folds you.", "If you find somebody in your spot on a mountain, it wasn't your spot. It was the mountain's.", "Everything's at sea level if you bring your own sea.", "The top of a hill is only the bottom of the sky, with a bench on it.", "If a thing's behind another thing, it's usually because of the first thing.", "A lamppost's never in the right place first time. They move it when you've gone.", "The best place for a bed is wherever you were already going to lie down.", "In golf you're allowed to move the ball if it's somewhere silly. I've tried it with the cart.", "Nearest and closest aren't the same. The kitchen's nearest. The door's around the other side.", "A cake with three floors ought to have an elevator. I've written to somebody.", "The odd one out always thinks it's the other four.", "If you walk instead of running, you get there later, but more of you does.", "I tried every door on the walk once. One of them was a painting of a door. It was locked.", "If somebody points, look where they're pointing. Unless it's a cat. A cat looks at the finger.", "Sliced bread used to be held together with a pin. The next best thing was somebody taking it out.", "A shadow's never had to ask the way home.", "If you say \"towel\" forty times, it stops being a word. It's still damp.", "Pillows don't get tired in front of people. They only go flat when you're not looking.", "A line's only a conga that's lost heart.", "Dust's only the outside, come in to see what you've got.", "Every umbrella's belonged to about four people. One of them bought it.", "You can't tickle yourself. You can startle yourself, with a mirror and a bad enough morning.", "The moon's a quarter million miles off, and people still close the curtains on it.", "I've got a favorite corner. I won't say which. The others would hear.", "An octopus tastes with its arms. I'd never get it to help with the bathroom.", "Honey doesn't go bad. Neither do people, if you keep the lid on.", "There's always one stair fewer than your foot thinks.", "Everybody's got a chair they put clothes on. In a motel it's my chair.", "When the lights go out, everybody says \"oh\". It's the same note. I've checked it on the piano.", "The dark isn't anything. It's only the room, minding its own business.", "Every map's got a crease in it, and that's always where you're going.", "A fuse is a very small, brave piece of wire.", "You only ever find the flashlight with another flashlight.", "The pillow goes at the top. There's no law. Try it the other way and see how you like it.", "If you shake a blanket hard enough, you find out where the other sock went.", "Hospital corners were invented by somebody who'd never stuck a foot out to cool it down.", "A bell's a bowl that's learned to complain.", "The night shift's the only one where you get to see how it ends.", "Everybody knows where they were up to. It's where they were going that's gone.", "A bed's never the same twice. It's the only river I can afford.", "A list gets shorter from the top, and longer from the bottom. Mostly it's a race.", "Three things is a day. Four things is a day and a half.", "Somebody who comes back is only a guest who remembered.",
	"Hide and seek's the only game where you can win and nobody comes to tell you.", "The last quarter inch of a full mug weighs more than the rest of it.", "Things have an order. Socks, then shoes. I've met people who found out the other way.", "Never bet with somebody who's already smiling.",
	"Small print's only ordinary print that's a long way off.", "If you want something read, put it where they're already looking. That's why there's a sign over the sink.", "Check the pockets, then check the pockets again. There's always one more pocket.",
	"A sign's only a wall that's got something to say.", "There's nothing behind the diner. I've looked. That's how I know what it looks like.", "A neon sign hums so it won't lose its place.", "If you pull a door that says PUSH, the whole lobby feels better about itself.", "The letters on a big sign have to be bigger than you'd think. It's the same with apologies.", "Windmills all turn the same way. Then you walk around the back, and they don't.", "A lighthouse is a night light for people with boats.", "Pillows weigh more in the morning. It's all the thinking.",
	"A towel's got a front. Nobody believes me, and then I show them.", "The first pillow was a stone. People complained, and that was the first review.", "Every motel's got one drawer that won't open. It's best to leave it.", "Soap floats if there's enough air in it. So do I.", "It's not a stain if you put a lamp on it.",
	"If two people meet in a doorway, whoever's carrying the towels goes first. That's the law of the walk.", "You learn a lot about people from which way they step when you both step the same way.", "I've never lost a cart. I've had one lose me.", "If you drop a bedspread from high enough, it makes the bed. I've got the chair. I've nearly got the timing.", "There's nothing you can't put down for a minute and come back to. Except soup.", "Every motel's got one light switch that doesn't do anything. It does. It's just somewhere else.", "The best way to carry nine pillows is twice.", "If you hold a mirror up to a mirror, you've got twice the cleaning.", "Old bedsprings are all in tune with each other. It's just nobody's asked for the tune.", "A drawer that sticks isn't broken. It's hoping you'll give up before you see what's in it.", "A clean window's one you walk into. That's how I check.", "Lost buttons roll north. Don't ask me why. Check under the north side.",
	"The oldest bed anybody's found is seventy-seven thousand years old. It's leaves. They'd changed the leaves.", "You're a quarter inch taller in the morning. By checkout it's gone.", "Tall people don't sleep any longer. They just take up more of it.", "Bats sleep twenty hours a day, upside down. I'd hate to do the pillows.", "If you've ever felt yourself fall just as you drop off, that's most people. Nobody's ever landed.", "A cat isn't ignoring you. It's got you on a list.", "Before alarm clocks, you could pay somebody to come around and tap on your window with a stick. I'd have been good at that.", "Housekeeping's ninety percent corners.", "You can tell everything about a person from how they leave a towel.", "There's a right way to fold a fitted sheet. There's one woman who knows it, and she's not telling.", "The quickest way to find something's to clean something else.", "Never knock twice. The first one's a question. The second one's a remark.",
	"I've made four thousand beds. I've slept in about three.", "The little shampoos aren't little. They're far away.", "A mint on the pillow means \"we were here\". Two mints means \"sorry about the lamp\".", "People who say \"don't mind the mess\" would like you to mind it a bit.", "If a guest says it was like that when they got here, it was like that just after they got here.",
	"You should always lift the lid. You should always be ready to put it down again.", "Lemon's the smell of somebody having made an effort.", "You can't dust the air. I've been told to stop.", "One squeaky wheel means it's working. Four means it's singing.", "Rubber gloves come in pairs, like penguins.",
	"You never finish the laundry. You just get ahead of it for a minute.", "Everybody hums. Vacuuming just tells you what key you're in.", "The ice machine makes four hundred pounds a day. It calls that a quiet shift.", "If you find a tooth, don't put it with the lost and found. Put it with the regrets.", "Turn the mattress in the spring and the fall. It likes to know how you've been.",
	"A person spends a third of their life asleep. I spend another third tidying up after it.", "It's bad luck to walk under a ladder. It's worse luck to be the one on it.", "The most stolen thing in a motel's the towel. The most left behind's the other shoe.", "Yawning's catching. You've probably just done it.", "Vinegar gets out most things. It got me out of a wedding.",
	"There are two sorts of guest: them that make the bed before I come in, and them that wave.", "The Do Not Disturb sign's got another side. Nobody's ever read it. It says \"Oh, go on then\".", "Cobwebs aren't dirt. They're somebody else's work.", "I've got a key for everything but my own front door.", "The best time for a cup of tea's just before you notice you want one.",
	"If it squeaks, oil it. If it still squeaks, it's a mouse, and you've oiled a mouse.", "Bath mats are only towels that didn't get the grades.", "The quickest way to bring somebody home is to start on their half of the sandwich.", "People iron creases out all their lives, and then they pay good money for a hat.", "Nobody ever dreams about housekeeping. It's a compliment.",
	"Two people can't stand in the same place. They can stand in the same line, and that's worse.", "The shortest way across a room's always got a coffee table in it.", "You can hear a clean room. It goes \"ahh\".",
	"If you let go of a balloon, it isn't lost. It's early.", "Every knot was easy to somebody, once.", "Anybody'll wave back, if you wave first. I've had a bus do it.", "The best jokes are the ones you see coming from the parking lot.",
	"The lost and found box has got nine umbrellas in it, and it hasn't rained for two years.", "Somebody left a tuba once. Somebody else came back for it.", "A clean window's a dangerous thing. Ask any pigeon.", "You're never alone with a cart.", "There's no word for the bit of carpet behind the door. I call it Steven.",
	"My mother always said, \"Do the top first.\" She meant shelves. It works for sandwiches.", "I've got a system. It's a pile.", "Half of cleaning's just putting things where you'd look for them next time.", "Eleven o'clock's when they check out. Five past eleven's when they remember the charger.", "If you can't say anything nice, say something about the curtains.",
	"Two people can share an umbrella. It takes three to share a towel.", "If two guests aren't speaking, they both call the desk for the same extra pillow. I bring them one. I leave it halfway.", "You can't make up with somebody while you're holding a tray. I've started offering to hold trays.", "People say sorry best sideways. That's what benches are for.", "I've seen more friendships start at an ice machine than anywhere. It's the noise. You've got to lean in.",
	"Nobody's ever fallen out over a cookie that there were two of.", "There's a knock for bad news, and a knock for towels, and they're the same knock. I've started whistling.",
	"Teeth are the only part of you that can go out without you.", "A mint's a very small way of saying somebody was here.", "People who say they're only resting their eyes are telling the truth. It's the rest of them that's asleep.", "Turn a left mitten inside out, and it's a right one. It works with some arguments, too.", "A stakeout's only sitting down with a reason.", "If you can't see a thing properly, you give it the benefit of the doubt. That's all I know about glasses.", "Nobody ever steals one of something on purpose. That's not a thief. That's a guest list.", "You can lay a table for somebody who isn't there. It's never the wrong day to find out they're coming.", "The bass is the one you don't notice till it stops.", "Slippers know every floor in the house. They don't gossip. They shuffle.", "The best place to hide is somewhere you've been told to stand.", "A thing that's mended comes loose again if you'd miss whoever mends it.", "Nobody's ever told a story the same size twice.", "Righty tighty, lefty company's coming.", "The person who counts to a hundred is only the first half of the game.",
	"A lot of cats together is called a clowder. It's also called \"my chair\".", "Cats can't taste sweet things. They have your ice cream on principle.", "If you want a cat to sit on something, put something important on it.", "Vacuum cleaners used to come to your house on a cart pulled by a horse. The horse waited outside, and looked embarrassed.", "Geese remember faces. It's mostly so they can bring it up later.", "Your big toe does nearly half the work of walking. Nobody's ever thanked it.", "If you want to be quiet, go slow at the edges of the stairs. The middle's where they keep the noise.", "A light left on isn't a waste if there's somebody it's for.", "Most towels are lent, if you think about it.", "You can say nearly anything with what's left over from other signs, as long as you don't need two K's.", "Pie slides because the crust's in a hurry and the filling isn't.", "When somebody's left the other half of a tune out, it's usually on purpose.", "If your shoes know the way, let them.", "The first vending machine sold holy water. You put a coin in, and it didn't ask what you'd done.", "You blink about fifteen times a minute. That's fifteen chances for something to move.",
	"There aren't any marks on a trombone to say where the notes are. You've got to know them by arm.", "Pigeons can be taught to tell one painter from another. They still can't tell a general from a bench.", "A bath mat's the only rug that's had a career.",
	"A handshake started out as a way of showing you weren't holding anything. Now I'm always holding a towel, so nobody knows where they stand.",
	"Six feet is as far apart as two people can stand and still be in the same argument.",
	"Giraffes get by on half an hour's sleep. It takes them that long to put their heads down.", "A snail can sleep for three years. I had a guest like that. He left a tip.", "Ducks at the end of the row sleep with one eye open. Somebody's always got to have the room by the ice machine.", "A doorstop's got one job, and it's lying down for it.", "The person who invented the revolving door had probably left something inside.", "Flamingos sleep on one leg. I've seen people do it in the lobby, holding a key.", "Mice sing. It's too high for us to hear. The mops go a bit funny, though.", "The best thing about a second sock is the first one stops asking.", "Nobody's ever stolen a doormat that said something true.", "There's a word for the smell after rain. It's \"petrichor\". I'd have gone with \"ahh\".",
	"A chair is the only furniture named after what it does to a meeting.", "The word \"housekeeping\" is older than the word \"hotel\". Somebody was already cleaning up.", "Mailboxes are blue so that you can tell them from the sky, which is up.", "Most people fall asleep in about seven minutes. The other six are for remembering things you said in 2009.", "An octopus has three hearts, and still only one bedtime.", "Shoes left in pairs overnight are found in pairs in the morning. Nobody has checked the middle part.",
	"A frog can sleep with its eyes open. So can anybody at a school concert.", "The first alarm clock could only ring at four in the morning. The man who made it had somewhere to be.", "A swan made out of a towel has the same number of bones as a towel.", "Sheep can remember fifty faces. You'll have been counted back.",
	"Ladders are older than writing. So the first one that was ever borrowed, there's no note.", "There isn't a horse in \"nightmare\". It's an old word for something that sits on your chest. I had a cat like that.", "A wall's only as thick as whoever's on the other side of it, listening.", "A sock keeps you warm by not letting go of you. It's the whole of it.", "A bee can count to four. After that it's just \"flowers\".", "Somebody in Kansas patented sticking pins in a cork board, in the 1920s. Before that you had to go around and tell everybody.", "Nobody knows who shook hands first. It needed two of them, so one of them must've thought it was a very odd thing to do.", "Lean two cards together and they'll stand up all day. Neither of them's doing it. It's the leaning.", "Two things happening one after the other isn't a reason. It's only a line. I've been in plenty of lines.", "Lamplighters used to carry the light around on a pole. Every street had somebody who said goodnight to it.",
	"A mirror's the only picture that's never been late.", "Every coat hanger thinks it's holding up the house.", "Nobody's seen the back of their own head. We've all just agreed about it.", "A doorbell's a very short song with somebody at the end of it.",
	"Good things come in threes. So do buses, and that's because the first one was late.", "Bees tell each other the way by dancing. If one of them's shy, nobody gets any lunch.", "A goose will give you back anything you ask for nicely. Nobody's ever been the first to try.",
	"The ampersand used to be the last letter of the alphabet. It's still waiting to hear who's next.", "A hat that's been blown off is only a hat on its day off.", "If you do one thing a day, by the end of the year you've done all but the leap ones."]

## With one of the cats about. Most of these are so.
const CATS := {
	"Ash": ["He's got two coats on, one under the other. The top one's for visitors.", "A cat sleeps fifteen hours a day. The rest of the time it's waiting to be asked how it slept.", "Every cat's nose is different, like a fingerprint. Ash would like you to have a good look at his.", "He's not jealous. He just thinks there's been a mistake.", "Cats get called blue when they're gray. It's marketing."],
	"Margot": ["Grown cats hardly ever meow at each other. They only do it to us. So that's all for me, that.", "She's got a white shirt front and a black coat. She's either going to the opera or she is the opera.", "I asked her to keep it down. She'd been keeping it down.", "A cat can make about a hundred different noises. Margot's got one. It's enough.", "She's got a lot to say, and it's all \"now\"."],
	"Magnus": ["Siamese cats go dark where they're cold. Ears, paws and tail. It's a map of the drafts.", "He's a very clever cat. The tail's cleverer.", "I've had to tuck my laces in, and the mop's asked to be moved.", "Kittens chase their tails to learn how. Magnus has gone back for his degree.", "String isn't a toy. It's a calling."],
	"Chip": ["All tabbies have got an M on their forehead. It's for \"more\".", "If a cat shows you her tummy, it's trust. It isn't always an invitation. With Chip, it's an invitation.", "A cat's got no collarbone to speak of. That's how they pour.", "She's not fallen over. That's the way up she goes.", "Cats always land on their feet. Somebody ought to tell her."],
	"Alice": ["Black cats go a bit rusty in the sun. Alice says that wasn't rust, that was jam.", "In some places a black cat's good luck. It's never good luck for the ornaments.", "Cats knock things over to see if anyone's coming. Somebody's always coming.", "A cat's whiskers are as wide as it is. It's so they know what they can get into. She knows.", "I've stopped asking who did it."],
}

## When you've tried a tool on something that didn't need it.
const WITH := {
	"vacuum": ["It's too big. The vacuum gave me a look.", "That's not coming up.", "I've just vacuumed it for nothing. It's cleaner, I suppose.", "The vacuum picked up a dime. It's keeping it.", "It went \"thup\". That's never good.", "That wasn't dirt. That was the pattern.", "The bag's full of Tuesday.", "I've given it a part.", "It likes that. You can tell by the pitch.", "The attachment for that's in a drawer in 1974.", "It nearly had my lace."],
	"iron": ["It's as flat as it's going to get.", "Now it's warm.", "Not everything needs pressing.", "That's a polyester. We'll say no more.", "Steam. Very dramatic. Nothing else.", "There's a crease in it now. There wasn't before. It's quite smart.", "I've ironed worse. I've ironed a sandwich. It's called a panini.", "It's asked for medium.", "Cotton, linen, wool, and whatever that is.", "It's ready for its interview."],
	"spray": ["Now it's wet.", "It smells of lemons. That's all that's happened.", "A light mist. Very atmospheric.", "It blinked. I don't think it's meant to do that.", "Streak free. It'd be a shame to touch it. I've touched it.", "Kills ninety-nine percent. I don't like to think about the other one. It's had a hard life.", "That's done the front. The back's between it and its conscience.", "Pfft, pfft. You've got to do two. One's rude.", "There's a rainbow in it, if you stand here. No, here.", "Now it's shiny and confused."],
	"duster": ["It's ticklish. It's pretending it isn't.", "Dusted.", "There. It was fine before.", "The dust's gone. It's gone about four feet.", "That's ostrich, that duster. It looks out for its own.", "I've dusted around it. That's what professionals do.", "It sneezed. Or I did. One of us is embarrassed.", "A flick, a flick, and a twirl. The twirl's for me.", "I found the date on it. I'm not saying.", "It looks ten minutes younger."]}


## The next one on a list, in an order of its own, so that they've all been round before any comes back.
static func _next(list: Array, name_: String) -> String:
	if not G.flags.has("facts"): G.flags["facts"] = {}
	var seen: int = int(G.flags.facts.get(name_, 0))
	G.flags.facts[name_] = seen + 1
	var n := list.size()
	var step := maxi(1, int(n * 0.6))
	while _shared(step, n): step += 1
	return list[(absi(hash(name_)) + seen * step) % n]


static func _shared(a: int, b: int) -> bool:
	while b != 0:
		var c := a % b
		a = b
		b = c
	return a != 1


static func told() -> int:
	var n := 0
	for k: String in G.flags.get("facts", {}): n += int(G.flags.facts[k])
	return n


static func _fresh(list: Array, name_: String) -> bool: return int(G.flags.get("facts", {}).get(name_, 0)) < list.size()


## What there is to say, standing here.
static func here(g: Game) -> String:
	var cat := g.story.cats.nearest(3.0)
	if cat != "" and _fresh(CATS[cat], "cat_" + cat): return _next(CATS[cat], "cat_" + cat)
	var near_ := ""
	var best := 3.2
	for q: Array in g.place.stood:
		if not is_instance_valid(q[4]) or not q[4].visible: continue
		var d: float = (q[4].position * Vector3(1, 0, 1)).distance_to(g.you.position * Vector3(1, 0, 1))
		if d < best and BY.has(q[0]) and _fresh(BY[q[0]], q[0]):
			best = d
			near_ = q[0]
	if near_ != "": return _next(BY[near_], near_)
	var where := G.place.trim_prefix("dream_")
	if where == "town" and g.story.rounds.loose._in != "": where = g.story.rounds.loose._in # it's come out to you
	if HERE.has(where) and _fresh(HERE[where], where) and told() % 3 != 2: return _next(HERE[where], where)
	return _next(ANY, "any")


static func with(tool_: String) -> String: return _next(WITH[tool_], tool_)
