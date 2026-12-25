class_name Patter
## What people say when there's no story going on: in "Just the motel" and nowhere else. None of them knows there ever was one.
## The facts are true. Everything else is what they think.

const TALK := {
	"Maureen": ["Beds first. Everything else is only what happens between beds.", "I've run this place for thirty years. I've been on vacation once. I made the bed when I left.", "There's a fitted sheet in that cupboard I've never folded. Nobody has. It's where we keep our pride.", "Oldest hotel in the world's in Japan. It opened in the year 705. Same family, fifty-odd generations. Think of the TOWELS.", "If somebody asks for a quiet room, give them one with a noisy one next to it. They like to have something to be quiet about.", "You're doing very well. I'd say so more often, but I have a face to keep up.", "I found a mint under a pillow this morning. I hadn't put it there. I ate it. I'm telling you so somebody knows."],
	"Otis": ["Did you know somebody once stayed awake for eleven days? It was for a school project. He got a good mark.", "I had a coffee at nine, and another one to keep it company.", "I like nights. It's the same as day, but with the volume down.", "Somebody called to ask what time breakfast was. I said seven. They said, \"Is it seven now?\" I said it's never seven NOW.", "I've alphabetized the keys. They've all got numbers on. It was a long night."],
	"Nell": ["We've had a booking for a party of nine and a half. I haven't asked. I've put out ten towels.", "Somebody wants a room that faces away from itself.", "You spend a third of your life asleep. That's twenty-five years or so. And they're ringing to ask about late checkout.", "\"Is there a pool?\" There is. \"Is it wet?\" Most days.", "I have a good telephone voice. This isn't it."],
	"Walt": ["Everything's either loose or stuck. I've got a thing for loose and a thing for stuck. That's the whole job.", "I've fixed the boiler. I say fixed. We've agreed on some hours.", "You know what's holding that sign up? No. Nor do I. I'm not going to touch it.", "The first alarm clock an American made only went off at four in the morning. 1787. Couldn't set it. That was HIS time, and that was that.", "I put a shelf up. It's level. The wall isn't, but that's between it and the floor.", "Righty tighty. Lefty... I've had that one on my mind for years. It should rhyme better."],
	"Bev": ["Honey doesn't go off. They found some in a pyramid, three thousand years old, and it was fine. That's how I feel about that pie.", "Eat something, hon. You look like a coat on a hook.", "A banana's a berry. A strawberry isn't. I've put a note on the menu. There've been letters.", "The eggs are fresh. The coffee's experienced.", "I have a customer who only eats round things. He came in for toast once. It was a hard day for both of us.", "I never write an order down. I look at their shoes."],
	"Mae": ["Bev does the talking. I do the soup.", "I put a bay leaf in everything. I've never met anybody who knows what it does. Nor have I ever met anybody who'd leave it out.", "Somebody sent back a pancake because it looked at them. It DID look at them. I'd done a face.", "Carrots used to be purple, mostly. Somebody must have been pleased with that orange one.", "I hum while I cook. If it's a waltz, it's soup."],
	"Kit": ["I've sold eleven snow globes, and it's not even snowed.", "That wheel of yours squeaks in B flat. I've checked it with the till.", "Half the things in this shop say HOME on them. Nobody's ever bought one and gone home. They have a look around first.", "I had a lady buy one glove. She said she knew what she was doing.", "A cloud weighs about five hundred tons. An ordinary one. I sell a postcard of it. The postcard's quite light."],
	"Gil": ["Twelve dollars! Local air! It's a dollar less if you breathe it here!", "A wombat's droppings are SQUARE. I'm not selling any. I'm only saying there's a gap in the market.", "Nothing's a bargain unless you didn't want it.", "I did a two-for-one on hats. A man bought two. He's only got the one head, but he's hopeful.", "I sell a map of the town. It's a mirror. No, it's a joke, it's a map. It IS a bit shiny."],
	"Dr. Lindqvist": ["A dolphin sleeps with one half of the brain at a time. I have tried this. I put a sock on the wrong foot, and only half of me minded.", "You dream for about two hours each night. You forget nearly all. It is like a very good cinema with a very bad door.", "Nobody sneezes when they are asleep. I have watched for nine years. I have now said this, and somebody will.", "I ask people to count sheep. One man counted to four hundred and gave me an invoice.", "The machine is drawing a duck. I did not know that it could draw a duck."],
	"Lou": ["Saw a swift go over. They can stay up ten months without landing. They sleep up there. I've got a chair, myself.", "Stay on the trail. If there's no trail, stay on where you'd have put one.", "Folks ask if there's bears. I say no. Then they look sad, so I say, \"Maybe one.\"", "Cows have best friends. It's been studied. I don't know who they asked.", "Quiet out. I like it. I told it so."],
	"Doris": ["Whites in one, colors in two, dear. Black in three, if it's sorry.", "Otters hold hands when they're asleep, so they don't float off. I think of that when I'm pegging out socks.", "You can tell everything about a person from a pillowcase. I'd never say. But I've stopped talking to Burt before noon.", "I lost a button in 1974. I haven't given up.", "It'll come out, dear. Everything comes out. It's only a matter of whether you still want it."],
	"Pim": ["Have you got any news? I'll take olds.", "Today's front page is a picture of yesterday's. It's about HISTORY.", "An octopus has three hearts! I wrote that down, and then I ran out of room, so that's the headline!", "I interviewed a bench. It's seen everything. It wouldn't be drawn.", "I've got a scoop, but it's melting. It's mint."],
	"Mavis": ["I had lovely legs, dear. I've still got them somewhere.", "I came for the weekend. I've stopped counting. It's been a very GOOD weekend.", "Speak up, dear. No, not that far up.", "My husband snored in two keys. I've had to get used to one.", "In old Egypt they slept with their heads on a STONE. I had an aunt like that."],
	"Leon": ["Forty lengths. Then I turned around, and it was a different forty.", "I'm in training. Don't ask for what. I don't want it to know I'm coming.", "A sloth can hold its breath longer than a dolphin. FORTY MINUTES. I've got a poster of one.", "The secret of swimming is not to be under it.", "I've done a hundred press-ups. This year."],
	"Flo": ["I walked nine miles this morning, and I'm forty yards from my door. It's about the JOURNEY.", "I've got a blister called Raymond.", "I met a man who'd walked here from Ohio. He'd only gone out for milk. He'd got the milk.", "Never pack more than you can put down.", "They call a lot of flamingos a flamboyance. I've been calling them \"hey, look\"."],
	"Aldo": ["I've put cream on. I've put a hat on. I've put a second hat on.", "I'm not red. I'm a warm pink. It's in all the magazines.", "I sat in the shade. The shade MOVED.", "On Venus, a day's longer than a year. Imagine the state of my NOSE."],
	"June": ["Two stars. One of them's for the soap.", "I've stayed in worse. I've stayed in better. I stayed in one once that was both. It had a door in the middle.", "The curtains don't match. They don't match ANYTHING. I'm beginning to admire it.", "I've written \"pleasant\". I've been staring at it for an hour. It's too much, isn't it?"],
	"Cal": ["...zzz... it's not my turn... zzz...", "...a koala does twenty hours a day... zzz... amateur...", "...zzz... put it with the other ones... zzz...", "...zzz... no, you keep the goose... zzz..."],
	"Reggie": ["A gentleman is never late. He is merely elsewhere, on time.", "I have ironed my laces. One feels it in the ankles.", "Scotland's national animal is the unicorn. One admires a country that puts its foot down.", "I require a lemon. I shall not say why. You would only want one too."],
	"Vera": ["Chapter nine. She opens the door. It's another door. I'm being paid by the word.", "I've killed off the butler. He was in the wrong book.", "I've got a very good last line. It's \"the end\". It's everything before it that's giving me trouble.", "Somebody asked where I get my ideas. I said the shop. They wrote the shop down."],
	"Dotty": ["I dreamed I was a teapot, dear. It was very straightforward. I knew exactly what was wanted.", "I've left my mask on. I'm saving my eyes for later.", "I had forty winks. I was hoping for fifty. You never know when somebody'll wink at you.", "I sleepwalked to the diner. They'd my order ready."],
	"Imani": ["What do you call a sheep with no legs? A CLOUD! No, wait, I do know how it goes...", "I laughed so hard at breakfast that somebody applauded. I don't know what I was laughing AT. It was toast.", "Why did the towel cross the road? It didn't! It's a TOWEL!", "I've got a joke about a bed. It's not made up yet. IT'S NOT MADE UP! You can have that."],
	"Sol": ["(whispering) There's a cushion on that wall. Don't look. It knows it's a cushion.", "(whispering) I've seen four kinds of pillow today. One of them saw me.", "(whispering) A sea otter's got a pocket. It keeps its favorite stone in it. I've got a pocket. I don't have a favorite.", "(whispering) I'm not whispering. This is just as loud as I go."],
	"Burt": ["I'd like to complain. It's very nice here. I'd planned for something else.", "I've written to the council about the moon. It's on ALL NIGHT.", "Is the ice supposed to be that cold? I'm only asking.", "They've put a chocolate on my pillow. Now I've got to brush my teeth again. It's a TRAP."],
	"The Squirrel": ["I'm nine feet tall! From here!", "I've buried something! I can't remember what! I think it was a CAR!", "Do you want to be deputy? It's just holding this!", "I forget where I put most of them! They turn into TREES! It's the best mistake there is!"],
	"Biscuit": ["YOU. HELLO. YOU. HELLO.", "I HAVE BEEN OUT. NOW I AM OUT AGAIN.", "I SLEPT ON MY OWN LEG. IT IS A DIFFERENT LEG NOW."]}
## What they make of the way the town's been set up. Said now and then instead of the other sort.
const RULED := {
	"night": ["It's a lovely evening. It was a lovely evening at breakfast.", "I've got a sundial. It's just an ornament, now.", "I said good morning to somebody, and they laughed at me."],
	"paper": ["I had somebody else's dream all night. It was better than mine. I've written to say thanks.", "The walls are so thin, I turned over, and next door said \"budge up\"."],
	"sheep": ["There's a sheep in my kitchen. It's done the dishes.", "I tried counting them. I woke up on Thursday.", "I asked one what it wanted. It said \"baa\". I said, \"Haven't we all.\""],
	"swap": ["I'm only doing this till whoever does it comes back. I think it's me.", "I've been somebody else for a week. She's got a better coat.", "Don't ask me anything technical. I'm the florist. Or I was. Do we HAVE a florist?"],
	"boss": ["The new owner's put everybody on nuts. It's not a diet. It's a wage.", "I had a meeting with the boss. It went up a tree halfway through.", "Say what you like, it's a hands-on sort of owner. And teeth."],
	"tiny": ["Mind out down there! Oh, it's you.", "I nearly put you in my pocket. I thought you were my keys.", "You're coming along. I can see your hat from here."],
	"giant": ["Could you get my kite down, while you're up there?", "It's gone dark. Oh. It's you.", "What's the weather like? Is it different?"],
	"wind": ["I had a newspaper. I've got a different newspaper now.", "That's my hat. No, that one. It WAS my hat.", "I leaned on the wind all morning, and at noon it stopped. I'm all right. The hedge isn't."],
	"bounce": ["I dropped an egg. I've still got it. It's been back twice.", "It takes me no time to get to the shops, now. It's getting IN."],
	"float": ["I put my tea down and it went the other way.", "Hold on to something, love. Not me."],
	"doors": ["I went to bed in 5 and I got up in 9. I've still got my slippers. They're not my slippers.", "I knocked at my own door. I wasn't in."],
	"hurry": ["Don't stop to talk. There's one coming under a door as we speak.", "They don't keep like they used to. I had a dream that lasted a week, once."],
	"dozy": ["(asleep) Morning. (asleep) Is it?", "(asleep) That'll be two dollars. (asleep) Keep the change.", "(asleep) I'm awake. I'm just resting everything."],
	"quiet": ["They've all gone to the coast. I missed the coach. I was on the wrong side of a sandwich.", "You can hear the ice machine think."]}
## True, all of them: [the question, the answers, which one's right, what's said about it]
const FACTS := [
	["How many bones are there in a giraffe's neck?", ["Seven.", "Forty.", "It's all one bone."], 0, "Seven. Same as you. They've just been roomier about it."],
	["Whose fingerprints could you mistake for a person's?", ["A crab's.", "A koala's.", "A glove's."], 1, "A koala's. So if there's a window broken, and it smells of eucalyptus..."],
	["What color's a polar bear, under the fur?", ["White.", "Pink.", "Black."], 2, "Black. It's all just a very good coat."],
	["How many teeth has a snail got?", ["None. It's got gums.", "Thousands.", "One, and it's proud of it."], 1, "Thousands. And not one toothbrush among them."],
	["How does a bee tell the others where the flowers are?", ["It does a dance.", "It leaves a note.", "It's a secret."], 0, "It dances. The better the flowers, the longer the dance. I've known people like that."],
	["How many hearts has an octopus got?", ["One.", "Three.", "One in each leg."], 1, "Three. And it's still shy."],
	["What are a wombat's droppings shaped like?", ["Cubes.", "Commas.", "Wombats."], 0, "Cubes. They stack them. They're very proud."],
	["What's the longest anybody's stayed awake for an experiment at school?", ["Four days.", "Eleven days.", "Till the bus came."], 1, "Eleven days, in 1964. Then he slept for fourteen hours, and got up to go to the bathroom. They wrote that down too."],
	["Which of these is a berry?", ["A strawberry.", "A raspberry.", "A banana."], 2, "The banana. The other two have just got good publicity."],
	["What's Scotland's national animal?", ["The unicorn.", "The haggis.", "The midge."], 0, "The unicorn. They're not extinct. They're just very good at it."],
	["How does a sea otter sleep?", ["Holding hands.", "In a tree.", "It doesn't, it's a teacher."], 0, "Holding hands, so nobody drifts off. Well. So nobody drifts OFF."],
	["Which lasts longer on Venus?", ["A day.", "A year.", "A holiday."], 0, "The day. You'd have two birthdays before bedtime."],
	["How long does a koala sleep?", ["About eight hours.", "About twenty hours.", "It says it was only resting."], 1, "Twenty. The other four, it's mostly sitting."],
	["What's a lot of flamingos called?", ["A squint.", "A flamboyance.", "A lawn."], 1, "A flamboyance. Whoever named that went home early, and quite right."],
	["When did the oldest hotel in the world open?", ["The year 705.", "The year 1492.", "Any day now."], 0, "705, in Japan. They have a very good idea of when checkout is."],
	["What did people in old Egypt put their heads on at night?", ["Geese.", "A stand made of wood or stone.", "Each other."], 1, "Wood or stone. They built the pyramids because nobody could sleep."],
	["How long can a sloth hold its breath?", ["Forty seconds.", "Four minutes.", "Forty minutes."], 2, "Forty minutes. It isn't showing off. It forgot."],
	["How does a dolphin sleep?", ["Half its brain at a time.", "On its back, snoring.", "Under a boat."], 0, "Half at a time. The other half does the driving."],
	["About how much does an ordinary cloud weigh?", ["Nothing. It's a cloud.", "Five hundred tons.", "As much as a cow."], 1, "Five hundred tons. It's just very well spread out."],
	["What can't you do in your sleep?", ["Walk.", "Talk.", "Sneeze."], 2, "Sneeze. You wake up first. It's only manners."],
	["How long can a swift stay up without landing?", ["An afternoon.", "Ten months.", "Till teatime."], 1, "Ten months. Eats up there. Sleeps up there. Imagine the crumbs."],
	["What have they found in pyramids that's still good to eat?", ["Honey.", "Cake.", "A sandwich, with a note."], 0, "Honey. Three thousand years. It hadn't even set."],
	["What color were most carrots, once?", ["Purple.", "Blue.", "Shy."], 0, "Purple. Then somebody grew an orange one, and there was no going back."],
	["Who's got a best friend, according to science?", ["Cows.", "Spoons.", "Science."], 0, "Cows. They're calmer when they're standing next to them. Who isn't?"],
	["How much do people usually dream in a night?", ["About two hours.", "All of it.", "Four minutes."], 0, "Two hours or so. That's a film. Every night. And you've left before the credits."]]
const NEWS := [["LOCAL MAN SURE HE'S FORGOTTEN SOMETHING.", "SOMETHING FOUND."], ["TOWEL RETURNED AFTER NINE YEARS.", "\"It's seen the world,\" says family."], ["ICE MACHINE CELEBRATES BIRTHDAY.", "It didn't want a fuss. It got a fuss."], ["GOOSE SEEN.", "GOOSE DENIES IT."], ["COUNCIL VOTES TO HAVE A SIT-DOWN.", "Carried. Then put down again."], ["MAN FINISHES CROSSWORD.", "Four across was \"nap\"."], ["BENCH VOTED BEST BENCH.", "There's another bench. It isn't speaking to anybody."],
	["PIE FOUND TO HAVE NO MIDDLE.", "\"I'd got down that far,\" says diner."], ["WIND FROM THE LEFT.", "Those on the right advised to wait."], ["LOST: ONE BALL.", "FOUND: ONE DOG, VERY PLEASED."], ["CLOCK RIGHT TWICE.", "Clock says it's right all the time, and it's everybody else."]]


static func lines(s: Story, who: String) -> Array:
	var b := s.rounds.sandbox
	var out: Array = TALK.get(b.as_(who), ["Mm."]).duplicate()
	var l: Array = b.rules()
	var day := s.rounds.season.rested()
	var from := hash(who + str(day))
	out = out.slice(from % out.size()) + out.slice(0, from % out.size()) # something different first, each day
	for i in l.size(): if (from / 7 + i) % 2 == 0 and who != "The Squirrel":
		var q: Array = RULED[l[i]]
		out.insert(mini(1, out.size()) if day % 2 else 0, q[(from / 3) % q.size()])
	if b.nosy.much() > 1 and (from / 11) % 3 < b.nosy.much() - 1: out.insert(mini(1, out.size()), b.nosy.one())
	return out


static func news(s: Story) -> Array:
	var i := hash(str(s.rounds.season.rested()) + str(s.rounds.sandbox.set_().get("seed", 1)))
	var q: Array = FACTS[(i / 5) % FACTS.size()]
	var about := s.rounds.sandbox.nosy.news()
	return ["THE YAWNER. Ten cents, or a nice stone."] + (NEWS[i % NEWS.size()] if about.is_empty() else about) + ["Did you know? %s %s" % [q[0], q[3]], "Weather: %s." % ["mostly", "in places", "yes", "it's thinking about it", "same again"][i % 5]]
