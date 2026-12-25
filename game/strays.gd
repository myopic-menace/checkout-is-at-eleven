class_name Strays
extends RefCounted
## What's left on the pillow. Every dream leaves one small thing over, and it's yours to keep, to give back or to let go.
## Kept things live on your shelf, returned ones write to you, and the ones that are let go move into town.
## Which it was is in G.flags["choices"], by dream, as [what, the day]. The end of the story reads it.

var g: Game
var s: Story
var _out: Array = [] # the ones that are loose in town, as nodes

const KEEP := "keep"
const BACK := "back"
const LOOSE := "loose"

## By dream: what it's called, how it's drawn [kind, options, size, how high], what you find, and then for each way:
## what happens, and what comes of it. "at" is where it lives in town, and "says" is who mentions it.
const ALL := {
	"breakfast": {"name": "A small fried egg", "draw": ["d_sunny", {}, 0.45, 0.0], "found": ["There's something left on the pillow. It's a very small fried egg.", "It's looking for the rest of breakfast. It's trying not to look as if it's looking."],
		"keep": "You make it a nest out of a washcloth. It turns around twice, and shines.", "shelf": "The egg comes up at seven and goes down at nine. You haven't needed the lamp.",
		"back": "You put it in Harlan's lunchbox, under the napkin. The lid glows around the edges.", "post": "\"Housekeeping. There's an EGG on my dashboard. He points at things. I've pulled over nine times since Amarillo. I never knew there was a lake. Yours, not in a hurry, H.\"",
		"loose": "You open the door. It bowls off down the walk like a hubcap, waving at everybody.", "at": [58.0, 37.4], "look": ["It's got a job outside the diner. It's the sign. It takes it very seriously.", "It waves at a car. The car comes back."], "says": ["Bev", "That egg's brought in more trade than the neon, hon. I'm paying it in salt."]},
	"dog": {"name": "The first ball", "draw": ["d_ball", {}, 0.4, 0.0], "found": ["There's a ball in the blankets. It's THE ball. It's got every throw it ever had still in it.", "It rolls into your hand. It isn't on a slope."],
		"keep": "It goes in your pocket. All day, you feel as if somebody's just about to say \"go on, then\".", "shelf": "The ball gives a small bounce whenever a car goes by.",
		"back": "It goes in the little suitcase, with the other one. It clicks shut on something that wags.", "post": "It's a paw print. Under it, in boot polish: \"HE WON'T PUT IT DOWN. NOR WILL I. THANK YOU.\"",
		"loose": "You throw it, as far as you can, out over the lot. It's still going.", "at": [28.0, 39.4], "look": ["You throw it. It comes back. It's brought somebody's hat.", "You throw it. It comes back. It's brought a different hat."], "says": ["Pim", "There's a ball that throws ITSELF. I ran after it. I didn't even decide to."]},
	"laundry": {"name": "An eighth star", "draw": ["d_star", {}, 0.6, 0.9], "found": ["Seven, there were. You counted them out, and you counted them in.", "There's an eighth one, in the turn of the sheet. It's got a bit of fluff on."],
		"keep": "You hang it up by the window. It's a bit pinker than the others. That'll be the darks.", "shelf": "The star twinkles if you say good night to it, and also if you don't.",
		"back": "You fold it into the Professor's reading glasses, on the left side.", "post": "\"My dear colleague. I have found a new star. It appears to be on my nose. I am naming it after you. It has fluff on it. With wonder, Abara.\"",
		"loose": "You let go of it at the door. It doesn't know which way up is. It picks a lamppost.", "at": [50.0, 25.2], "look": ["It's learning to be a streetlight. It's got the hum just right.", "A moth comes up and asks for an autograph."], "says": ["Leon", "I've been doing backstroke by that little star. You don't bump your head. It tells you."]},
	"luggage": {"name": "A suitcase with nothing in it", "draw": ["d_smallcase", {}, 0.8, 0.0], "found": ["There's a very small suitcase at the end of the bed. You open it.", "There's nothing in it. It's all in there, folded. It's the best nothing you've ever seen."],
		"keep": "It goes under your bed. If things get too much, you can have some.", "shelf": "The suitcase has got nothing in it. You take a bit out, and sit with it, and put it back.",
		"back": "You leave it on Odette's bench, where she'll find it when she isn't looking for anything.", "post": "\"I did nothing on Tuesday. I did it very well. I have enclosed some.\" You turn the envelope up. It's true. O.",
		"loose": "You open it on the step. For about a minute, nobody in Yawning Gap has got anything to do.", "at": [69.0, 39.0], "look": ["It's open. There's nothing coming out of it. You feel better.", "Somebody's put a cushion next to it."], "says": ["Flo", "I went by that little case, and I stopped. I just STOPPED. I was so MAD. It was marvelous."]},
	"phones": {"name": "A very young telephone", "draw": ["d_deskphone", {}, 0.5, 0.0], "found": ["Something's ringing under the pillow, about as loud as a cricket.", "It's a telephone. It's only little. It doesn't have a number yet."],
		"keep": "You put it by the bed. It rings once, at bedtime, to see if you're there.", "shelf": "The little telephone's learned a new noise. It's you, saying \"hello?\"",
		"back": "You leave it in Theo's good shoe. It's stopped ringing. It's listening for him.", "post": "\"It only takes calls from people I'd like to talk to. There turned out to be six. We've had a dinner. T.\"",
		"loose": "You put it down on the walk. It rings, and every phone in town looks up.", "at": [73.4, 20.8], "look": ["It's ringing. You pick it up. \"Nothing,\" says somebody. \"I just thought I'd call.\"", "It's for you. It's the ice machine."], "says": ["Nell", "There's a baby phone on my line! It's called up the BANK! It said \"boo\"!"]},
	"opera": {"name": "One of the audience", "draw": ["d_seatlamp", {}, 0.7, 0.0], "found": ["They've all gone home but one. There's a lamp, in the front row of the pillows.", "It's still got its program. It's hoping there's a THIRD half."],
		"keep": "You take it home. You fold a towel. It goes bright. It thinks you're WONDERFUL.", "shelf": "You put your socks on. The lamp gives you a standing ovation. It's always standing.",
		"back": "You leave it in Iggy's dressing room, which is his car.", "post": "\"Played Tulsa. House of nine. Eight and a LAMP. I have never been so good. It has asked for my autograph every night, and it can't read. Yours, trousered, Iggy.\"",
		"loose": "You let it out. It goes along the walk, looking in at every window, and claps.", "at": [43.4, 17.8], "look": ["It's watching the vending machine. It's gripped.", "Somebody gets a packet of chips. It weeps."], "says": ["Walt", "I changed a washer, and I got an encore. I haven't had that before. I did it AGAIN."]},
	"tide": {"name": "A letter nobody's opened", "draw": ["d_paperboat", {}, 0.3, 0.0], "found": ["One more boat's come in, right up onto the pillow. It isn't one of Leon's.", "On the side it says, \"To whoever's in the next lane\"."],
		"keep": "You don't open it. You put it where you'll see it. It's nice to have mail.", "shelf": "The paper boat rises when the pool does. You still haven't opened it.",
		"back": "You tuck it under the strap of Leon's goggles.", "post": "\"It was from RON! He'd been meaning to say hello since FEBRUARY! We've both been doing it! We're thinking of getting a third! L.\"",
		"loose": "You set it down in the gutter. There isn't any water in the gutter. It sails off anyway.", "at": [22.0, 41.0], "look": ["It's anchored in the road. It's got a small lamp up, and it's waiting for the tide.", "Somebody's left a stamp on it."], "says": ["Doris", "A little boat went by my window this morning. I thought, well, good for you."]},
	"train": {"name": "The twelfth sheep", "draw": ["d_sheep", {}, 0.4, 0.0], "found": ["You counted eleven. You counted them twice.", "There's a twelfth one, under the blanket. It's very small. It's holding a ticket. The ticket says \"SORRY\"."],
		"keep": "It gets on the end of your bed. It counts YOU. You're one.", "shelf": "The sheep's asleep on the shelf. It counted the shelf first.",
		"back": "You put it in Dotty's knitting. It fits right in.", "post": "\"Dear, there's a sheep in my knitting, and I've done two sleeves on it. It likes them. We stay up till ALL HOURS. It's nearly nine. D.\"",
		"loose": "You put it out on the grass. It looks at the grass. It looks at you. NOBODY had said.", "at": [18.0, 37.6], "look": ["It's eating the grass. It's leaving the flowers. It's got standards.", "\"...four hundred and six,\" it says. It's doing the grass."], "says": ["Lou", "Got a sheep on the shoulder. No tag. I asked it to move along, and it gave me a ticket."]},
	"jelly": {"name": "A wobble", "draw": ["d_wobbler", {}, 0.2, 0.0], "found": ["You smooth down the sheet. It won't smooth. There's a wobble left in it.", "You get it into your hands. It's about the size of a bun. It's trying not to laugh."],
		"keep": "It sits on your shelf, and shakes, very quietly, at nothing. By bedtime you're doing it too.", "shelf": "You look at the wobble. You mustn't look at the wobble. You've gone.",
		"back": "You slip it into Imani's purse. You can hear it, from in there.", "post": "\"I was in a LIBRARY. I was in a LIBRARY and it WENT. They've BANNED me. They were LAUGHING when they did it. I.\"",
		"loose": "You drop it on the walk. It goes along the doors. You hear them go, one after another. HA. HA. HA.", "at": [33.0, 36.8], "look": ["It wobbles. You wobble. A car goes past, wobbling.", "Somebody's told it the one about the mountain."], "says": ["Maureen", "I laughed at my own cardigan. In front of a guest. I had to pretend it had said something."]},
	"mountain": {"name": "A very small flag", "draw": ["d_flagpole", {}, 0.3, 0.0], "found": ["There's a flag in the pillow. It's planted right at the top.", "It doesn't say anybody's been here. It says \"NICE, ISN'T IT\"."],
		"keep": "You stick it in the soap dish. You climbed that.", "shelf": "The flag's flying. There isn't a breeze. It's just proud.",
		"back": "You put it down the side of Flo's boot.", "post": "\"I got to a gatepost, and I put the flag in it, and I said, that's far enough. I had a SANDWICH. I've done eleven gateposts. F.\"",
		"loose": "You let the wind have it. It goes up like a kite, and comes down somewhere it likes.", "at": [86.4, 30.6], "look": ["NICE, ISN'T IT. You look. It is.", "There's a line. Nobody minds."], "says": ["Kit", "People keep stopping by that flag to look at the view. They've been driving past it for forty years."]},
	"gameshow": {"name": "A buzzer", "draw": ["d_bellsmall", {}, 1.5, 0.0], "found": ["There's a buzzer on the pillow. There's a card with it.", "\"FOR WHEN YOU KNOW.\""],
		"keep": "You don't know anything yet. You keep it handy.", "shelf": "You press the buzzer. \"CORRECT,\" says somebody, a long way off. You didn't say anything.",
		"back": "You put it in Burt's coat, in the pocket with the complaints.", "post": "\"Dear Sir or Madam. My wife asked did I want to stay in tonight. I pressed it. DING. Yours, correct, B.\"",
		"loose": "You leave it on the wall outside. Within the hour, everybody's an expert.", "at": [52.4, 21.6], "look": ["\"WHAT'S FOR LUNCH,\" it says. DING. \"SOUP.\"", "You press it. \"FOR TWO POINTS,\" it says. \"ARE YOU HAPPY?\" You think about it for ages."], "says": ["Otis", "It asked me what the capital of Peru was. I said, Lima. I've been smiling since."]},
	"roller": {"name": "The other pair of skates", "draw": ["d_skate", {}, 0.16, 0.0], "found": ["There's a pair of skates on the end of the bed, side by side. They aren't June's.", "They're a size and a half up from yours. They look as if they've been waiting for a slow one."],
		"keep": "You try them on, in your room. There's not a lot of room. You go around twice.", "shelf": "The skates have moved a bit since this morning. They've done a figure of eight on the shelf.",
		"back": "You hang them on June's door handle, by the laces.", "post": "\"The skates were a size too big for me. I have had to find somebody to wear them. They fall over a great deal. Eleven. J.\"",
		"loose": "You set them down and give them a push. They go off hand in hand, if they'd had hands.", "at": [66.0, 40.8], "look": ["They're going around the lamppost. It's a couples' skate.", "They stop. They bow. They go the other way."], "says": ["Gil", "Two skates went past me with nobody in 'em, and I thought: aw."]},
	"library": {"name": "Page ten", "draw": ["d_page", {}, 0.7, 0.3], "found": ["Nine pages, Vera's book was. There's another one, under the pillow.", "It's page ten. There's nothing on it. It's got a number, and a lot of room."],
		"keep": "You put it on the shelf. There's a pencil next to it. You didn't put that there.", "shelf": "Page ten. You've written one word on it. It's \"So\".",
		"back": "You slide it into Vera's typewriter, and turn it up a line.", "post": "\"Chapter ten. She got home. They had soup. I hadn't known you were ALLOWED to do that. V.\"",
		"loose": "You let it go off the step. It folds itself up, and flaps.", "at": [80.0, 40.4], "look": ["It's roosting by the road. It's written itself a bit. It's about gravel. It's good.", "There's a new line: \"and somebody stopped to read it\"."], "says": ["Pim", "There's a page going about by itself, writing things down. I've offered it a JOB."]},
	"choir": {"name": "An echo", "draw": ["d_notes", {}, 0.7, 0.2], "found": ["You shake out the pillow. \"Pillow,\" says something.", "It's an echo. It got left behind when the mountains went. It's only got the two notes, and they're both yours."],
		"keep": "\"Goodnight,\" you say. \"Goodnight,\" it says. It says it a bit nicer than you did.", "shelf": "\"Hello,\" you say, to the shelf. \"...hello,\" says the shelf.",
		"back": "You let it into Mavis's hearing aid case. \"Case,\" it says.", "post": "\"DEAR. I say things TWICE now, and the second time I LISTEN. I'd no idea I was so FUNNY. M.\"",
		"loose": "\"Off you go,\" you say. \"Off you go,\" it says, from the lot, from the mesas, and from somewhere past them.", "at": [36.0, 40.6], "look": ["You say something. You wait. It's still thinking about it.", "\"Ding,\" it says. It's got that off the lobby bell. It's thrilled."], "says": ["Kit", "I said \"that's two dollars\", and something said \"that's two dollars\", and he PAID me twice."]},
	"quarry": {"name": "A pillow, very young", "draw": ["d_bolster", {}, 0.09, 0.0], "found": ["You go to plump the last pillow, and it plumps itself.", "It's a baby. It's still got its label. It shuffles into the crook of your arm, and stays there."],
		"keep": "It sleeps on your head. You're meant to do that the other way up. It doesn't know.", "shelf": "The little pillow's had its tea. You gave it a thistle.",
		"back": "You put it in Sol's camera bag. You don't tell anyone. He'll notice.", "post": "\"(In very small writing.) There's one in my BAG. I haven't taken a picture. I haven't MOVED. It's been four days. Please send sandwiches. S.\"",
		"loose": "You put it down by the plinth. The World's Largest Pillow has a look, and lifts up one corner.", "at": [40.6, 42.4], "look": ["It's having a lesson. It's learning to be sat on.", "It tries to be bigger than it is. It gets hiccups."], "says": ["Gil", "I'm a GRANDFATHER. Don't look at me. I've got a feather in my eye."]},
	"weather": {"name": "Half an hour of June", "draw": ["d_jar", {"n": 2}, 0.6, 0.0], "found": ["There's a jar in the bed. It's got half an hour of June in it.", "It's the good bit, too. It's just after tea. Somebody's cutting some grass."],
		"keep": "You put it on the shelf with the lid on. You can have it when you need it.", "shelf": "You undo the lid a tiny bit, and there's the smell of grass, and you do it up again. Twenty-nine minutes.",
		"back": "You put it in Aldo's beach bag, wrapped in a towel, so it doesn't burn him.", "post": "\"We had it on the balcony. In the rain! Half an hour! She said, that's a nice jar. I said, that's NOTHING, wait till you meet Brian! A.\"",
		"loose": "You take the lid off, on the step.", "at": [84.0, 22.4], "look": ["It's June, for about four feet. There's a deckchair in it already.", "There's a bee. It's got no idea."], "says": ["Mae", "It's June behind the clinic. I've been going out there to do my peas."]},
	"cake": {"name": "A profiterole", "draw": ["d_choux", {}, 0.7, 0.0], "found": ["One of the guests has missed the last carriage. She's sitting on the pillow with her shoes off.", "She's a profiterole. She's had a lovely time. She's just a bit tired."],
		"keep": "You make her up a bed in the soap dish. She tells you who everybody was.", "shelf": "The profiterole's telling the others about the wedding. It's got longer.",
		"back": "You put her in Reggie's top hat, where she can see out.", "post": "\"She has caught THREE bouquets. We are a great success on the sofa bed circuit. One has bought her a small hat. R.\"",
		"loose": "You hold the door. She picks up her hem. She asks you which way the dancing is.", "at": [62.0, 40.0], "look": ["She's got the crates up doing the conga.", "\"Do you COME here often?\" she says. You say you live here. \"How MARVELOUS.\""], "says": ["Dotty", "I was up till ELEVEN, dear. There was a profiterole. I've got a blister."]},
	"golf": {"name": "Your ball", "draw": ["d_golfball", {}, 0.35, 0.0], "found": ["There's a golf ball on the pillow. It's got your name on it. It's in Lou's writing.", "Under that: \"Nice round.\""],
		"keep": "You've never won anything before. You have to sit down.", "shelf": "Your ball. You putt it into a slipper, last thing. Seven feet, uphill.",
		"back": "You put it back in Lou's hat, where it was. She'll know.", "post": "It isn't a letter. It's a ranger's badge. It's a small one. On the back it says: \"CADDY.\"",
		"loose": "You put it down on the edge of the Gap, and you give it a good one.", "at": [89.4, 41.6], "look": ["It comes back every morning, a bit wet. Something's been playing the other end.", "There's a new dent in it. It's about nine feet across."], "says": ["Lou", "Somebody's hitting that ball back. I've been keeping score. They're letting us win."]},
	"socks": {"name": "The glove", "draw": ["d_loner", {"n": 4}, 0.55, 0.0], "found": ["There's somebody sitting on the edge of the pillow, with their one leg crossed.", "It's the glove. It never was a sock. It just liked the company."],
		"keep": "You try it on. It holds your hand. It's what it does.", "shelf": "The glove's on the shelf. It gives you a thumbs up. It gives everything a thumbs up.",
		"back": "You put it in the pocket of Doris's apron. A minute later, so does her hand.", "post": "\"Dear, it's a marvel with clothespins. We do the high ones together. I've knitted it a sock. It's a bit loose. It says it's PERFECT. Doris.\"",
		"loose": "It shakes hands with you. It goes off up the walk, waving at people it knows. It knows everyone.", "at": [54.0, 40.0], "look": ["It's directing the traffic. There's a tumbleweed. It's got it waiting.", "It gives you a wave. A goose goes past, on its signal."], "says": ["Flo", "A little glove stopped the road for me. It put its whole palm up. I've never felt so IMPORTANT."]},
	"clock": {"name": "A spare minute", "draw": ["d_minute", {}, 0.7, 0.0], "found": ["You put in five. You counted.", "There's a sixth one in the bed. It isn't off any clock. It says SPARE."],
		"keep": "You put it somewhere safe. You've never got a minute. You've got one now.", "shelf": "The spare minute's still there. You nearly used it on the ironing. You're so glad you didn't.",
		"back": "You leave it in Walt's toolbox. It doesn't have a label. He'll think of one.", "post": "\"Got the boy next door over. He's got a clock that won't go. We didn't mend it. We had a minute, so we looked at it. W.\"",
		"loose": "You open your hand, on the step. Everybody in the street slows down, and looks up, and can't think why.", "at": [47.0, 38.0], "look": ["You stand near it. You don't have to be anywhere. It goes on for ages.", "There's a man here who only stopped to tie his shoe. That was Tuesday."], "says": ["Reggie", "I had a minute to myself, outside the diner. I don't know whose it was. I've written to thank them."]},
	"pears": {"name": "A pip", "draw": ["d_pear", {}, 0.18, 0.0], "found": ["There's a seed on the pillow. It's the size of an egg, and it's warm.", "You can hear it. It's going, \"hard, hard, hard, hard\"."],
		"keep": "You put it in a pot on the sill. You don't look at it all the time. You look at it a bit.", "shelf": "There's a green bit. It's a very small green bit. You tell it that it's doing very well.",
		"back": "You put it in Gil's cash box, in with the pennies.", "post": "\"It's come UP. It's come up through the REGISTER. I've had to leave it open. People keep putting money IN. Gil.\"",
		"loose": "You press it into the grass, with your thumb, and you tell it to take its time.", "at": [72.0, 37.6], "look": ["There's a tree. It's only knee high. It's got one pear on, and it's leaning on it.", "There's a line. The pear says Thursday. About four."], "says": ["Mae", "There's a pear tree by the road. I go out and give it a squeeze. It says, \"Not YET, woman.\""]},
	"exam": {"name": "Question five", "draw": ["d_paperstack", {}, 0.35, 0.0], "found": ["There were only four questions. There's another one, under the pillow, folded up small.", "\"5. AND HOW ARE YOU?\""],
		"keep": "You read it. Nobody's asked you that for a bit. You sit down on the end of the bed, and think about it.", "shelf": "\"5. AND HOW ARE YOU?\" You tell it. It takes a while. It's a good question.",
		"back": "You tuck it into Dr. Lindqvist's clipboard, on the top.", "post": "\"I have asked it of every person in the clinic. I did not write down any numbers. I had to put out more chairs. Dr. L.\"",
		"loose": "You let it go. It goes down the street, and it stops in front of everybody.", "at": [88.0, 27.0], "look": ["\"AND HOW ARE YOU?\" it says. You'd only been going to walk past.", "Two people are standing by it. They're on the second hour. They'd never met."], "says": ["Nell", "A bit of paper asked how I was, and I TOLD it. I told it about my SISTER. I feel ten pounds lighter."]},
	"garden": {"name": "A pea", "draw": ["d_sprout", {"n": 0}, 0.4, 0.0], "found": ["You lie down, to see if you've got the sheets right. There's something under the mattress.", "It's a pea. \"I didn't like to say,\" it says."],
		"keep": "It sleeps in a matchbox. You wake up perfectly straight.", "shelf": "The pea's on the shelf, in its matchbox. It can tell if you've moved the shelf.",
		"back": "You put it back in Mae's boot. There was room by the carrot.", "post": "\"It sits on the hatch. It tells me who's not all right. It's better at it than me. We've changed the soup twice. Mae.\"",
		"loose": "You put it down on the step. It rolls off to see the world. It's going to tell the world if it's lumpy.", "at": [62.6, 36.6], "look": ["It's lying in the road. \"There's something UNDER here,\" it says. \"It's BIG.\"", "It's got a little sign up. \"LUMPY. BUT NICE.\""], "says": ["Lou", "There's a pea out there says that the whole valley's got something under it. I told it, take a number."]},
	"orbit": {"name": "A crumb of toast, in orbit", "draw": ["d_toastrock", {"n": 1}, 0.16, 0.9], "found": ["There's a crumb. You go to brush it off, and it goes around your hand.", "It goes around it again. It's found something to go around. It's delighted."],
		"keep": "It goes around your head all day. People keep saying you look well.", "shelf": "The crumb's going around the lamp. It has very small seasons. This one's spring.",
		"back": "You leave it in Bev's apron pocket. It goes around the pencil.", "post": "\"Hon, it goes around the coffee pot, and I just stand there and WATCH it. I let two tables go cold. They were watching too. Bev.\"",
		"loose": "You give it a push. It picks a lamppost, and leans into the bend.", "at": [77.6, 38.8], "look": ["Around it goes. A year's nine seconds, down there. You wish it a happy birthday.", "A moth's going around with it. They're holding hands, or whatever it is."], "says": ["Mavis", "There's a bit of toast going around the lamp, dear. I counted it. It's a hundred and four."]},
	"balloon": {"name": "A balloon with nothing on it", "draw": ["d_balloon", {"a": "7ac8d8", "b": "f4e8d0"}, 0.34, 0.0], "found": ["There's one balloon left, tied to the bedpost. Nobody's written on it.", "It isn't NO news. It just hasn't happened yet."],
		"keep": "You tie it to the lamp in your room. It goes to bed when you do.", "shelf": "The balloon's still blank. You look at it, and you think, well, anything, then.",
		"back": "You tie it to the handlebars of Pim's bike. The front wheel comes up a bit.", "post": "\"EXTRA! I went to write something on it and I couldn't think of ANYTHING WRONG. So I drew a dog. It's the best one I've ever done. PIM.\"",
		"loose": "You undo the string. It goes up, and stops, about as high as a person would like.", "at": [50.6, 33.2], "look": ["Somebody's written \"HELLO\" on it. It's a different person's writing from yesterday's hello.", "Today it says \"LOST: ONE BALLOON. FOUND IT.\""], "says": ["Gil", "It said \"NICE HAT\" on that balloon this morning. I don't have a hat. I went and bought one off myself."]},
	"lift": {"name": "A button that says YOURS", "draw": ["d_bigbutton", {}, 0.24, 0.0], "found": ["There's a button on the pillow. It isn't off a shirt. It's off an elevator.", "There isn't a number on it. It says \"YOURS\"."],
		"keep": "You stick it on the wall, by your bed. You press it. \"Going nowhere,\" says somebody nice. The doors don't open. Good.", "shelf": "You press the button. \"Your floor,\" it says. You look down. So it is.",
		"back": "You put it on Nell's switchboard, in the hole there's always been.", "post": "\"I pressed it, sugar, and Peg PICKED UP. She'd been pressing hers. We didn't say a word for a minute. We just went up. Nell.\"",
		"loose": "You leave it on a wall outside. Whoever presses it gets where they were going.", "at": [80.0, 20.4], "look": ["You press it. You're here. You were going here. It's very good.", "A man presses it. \"Oh,\" he says. \"HOME.\" He goes home."], "says": ["Walt", "There's a button on that wall, and it isn't wired to a thing. I've checked. I've pressed it nine times."]},
	"museum": {"name": "A label with nothing to go on", "draw": ["d_label", {}, 0.5, 0.0], "found": ["There's a label standing on the pillow. There isn't anything by it, except you.", "\"ON LOAN,\" it says. \"DO TOUCH.\""],
		"keep": "You stand it at the end of your bed. You wake up on show. You've never slept so tidily.", "shelf": "The label's behind the soap today. \"SOAP,\" it says. \"HALF WAY THROUGH. LOVELY.\"",
		"back": "You stand it by Kit's till, facing in.", "post": "\"People keep reading it, and then looking at me, and going \"mm\". A man took his hat off. I've started standing up straighter. Kit.\"",
		"loose": "You put it down outside, and it goes to stand next to things.", "at": [44.6, 24.4], "look": ["It's by a crack in the walk. \"CRACK,\" it says. \"IT'S COMING ON.\" You have a good look. It is.", "It's by a puddle. \"SKY,\" it says. \"(DETAIL.)\""], "says": ["Dr. Lindqvist", "It stood beside me, on the walk. It said, \"ONE OF ONE\". I have had to rewrite a chapter."]},
	"beacon": {"name": "The end of the beam", "draw": ["d_beamend", {}, 0.8, 0.0], "found": ["You turned the light off. You did it right. But there's a bit left on the pillow, about so long.", "It's the very end of the beam. It hadn't heard. It was a long way out."],
		"keep": "You put it in your sock drawer. You'll never wonder which one's black again.", "shelf": "There's a line of light under the drawer. Good night, you say. It dips.",
		"back": "You leave it under the desk, in Otis's slippers. One each foot. It'll sort itself out.", "post": "\"I got up for a glass of water. I didn't put a lamp on. It came along the hall in front of me. I went back to BED. In the NIGHT. Otis.\"",
		"loose": "You let it out. It goes all the way up the road, and has a look, and comes back.", "at": [92.0, 39.4], "look": ["It's going along the road, a bit at a time. It's found a glove. It's staying with it till somebody comes.", "It looks at you. It looks at your shoes. Your lace is undone. It's KIND about it."], "says": ["Odette", "Something lit up my doorstep, exactly as I was going to miss it. I said \"thank you\". I don't know who to."]},
	"china": {"name": "A saucer with a gold line in it", "draw": ["d_platepad", {}, 0.2, 0.12], "found": ["You go to do the pillow, and something chinks. It's a saucer. It's got one gold crack, all the way over.", "Somebody dropped it once. It's the best bit."],
		"keep": "You keep your buttons in it. You dropped it on Tuesday. It's got TWO gold lines now. It's thrilled.", "shelf": "You put the saucer down without looking. It chinks. It's fine. It was always going to be fine.",
		"back": "You put it on the front desk, under Maureen's cup. You don't use both hands.", "post": "\"I've had the good set out, love. On a TUESDAY. For the MILKMAN. There's four left. We had such a nice time. Maureen.\"",
		"loose": "You put it out on the step. It rolls away on its edge, singing one note.", "at": [38.0, 24.8], "look": ["A sparrow's having a bath in it. It isn't being careful at all.", "There's a bit of rain in it, and a bit of sky in the rain. There's a gold line in the sky."], "says": ["Bev", "I dropped a plate, hon, and I heard this little clap. It was a SAUCER. It was in the doorway. It was so proud of me."]},
	"bag": {"name": "The other end of the zipper", "draw": ["d_bagfind", {"n": 2}, 0.8, 0.0], "found": ["You've got right down to the bottom, and there's one more thing in the toe.", "It's small, and it's warm, and it's been looked for since 1998. \"Oh,\" it says. \"Is it morning?\" \"No,\" you say. \"Oh, GOOD.\""],
		"keep": "It goes in the bottom of your bed. Your feet haven't been cold since.", "shelf": "You put your hand down the side of the chair, for no reason. It's there. It squeezes back.",
		"back": "You put it back in the bag with Cal. He doesn't wake up. He moves over.", "post": "It's written very large, and it goes off the edge. \"Zzz. FOUND it. Zzz. Barnaby says hello. Zzz.\" There's a bit of drool on it.",
		"loose": "You put it out on the grass, in the sun. It turns around three times.", "at": [24.0, 36.8], "look": ["It's asleep. There's a dog asleep on it. There's a cat asleep on the dog.", "You only meant to look. You've been sitting here twenty minutes. Your shoulders have come down."], "says": ["Leon", "I had a nap. In the DAY. On the GRASS. I don't even LIKE lying down. There was somebody there already, and they scooted over."]}}


func choices() -> Dictionary:
	if not G.flags.has("choices"): G.flags["choices"] = {}
	return G.flags.choices


func what(key: String) -> String: return choices()[key][0] if choices().has(key) else ""
func count(way: String) -> int: return choices().values().filter(func(q: Array) -> bool: return q[0] == way).size()
func today() -> int: return G.day + int(G.flags.get("rested", 0))


## On the pillow, just before you go: which way is it to be?
func choose(key: String) -> void:
	if not ALL.has(key) or choices().has(key) or s.dreams[key].guest != s.dreams[key].own: return
	var q: Dictionary = ALL[key]
	var d: Dream = s.dream()
	var n: Node3D = null
	if d and d.p == g.place and d.node("bed"):
		var bed := d.node("bed")
		n = d.add(q.draw[0], bed.position.x, bed.position.z, 45, q.draw[1], {"s": q.draw[2] * 1.3, "free": true})
		n.position.y = bed.position.y + 1.1
		g.cam(n, 9.0)
	Sound.play("chime", -8.0)
	await g.talk(q.found)
	if ITSELF.has(key): await _goes(key, ITSELF[key][0], n, ITSELF[key][1])
	else: await _ask(key, ["Keep it", "Give it back to " + s.dreams[key].own, "Set it loose"], n)
	g.cam_back()


func _ask(key: String, options: Array, n: Node3D = null) -> bool:
	var q: Dictionary = ALL[key]
	var i := await g.ask("You", q.name + ". What do you do with it?", options)
	if i > 2: return false
	await _goes(key, i, n, [ALL[key][[KEEP, BACK, LOOSE][i]]])
	return true


## Three of them don't wait to be asked, one each way.
const ITSELF := {
	"roller": [2, ["You reach for them. They've already gone. One goes, and then the other one, and they wait for each other at the foot of the bed.", "You get the door. That's all there is to do."]],
	"quarry": [0, ["You go to put it down. It's got hold of your sleeve. It's asleep.", "Well. That's that, then. It sleeps on your head. You're meant to do that the other way up. It doesn't know."]],
	"orbit": [1, ["You hold out your hand, to ask it what it'd like. It isn't there. It's found Bev.", "It goes around her twice, and in at her apron pocket. She pats the pocket. She doesn't know why."]]}


## Which way it went, and what was said about it.
func _goes(key: String, i: int, n: Node3D, says: Array) -> void:
	var way: String = [KEEP, BACK, LOOSE][i]
	choices()[key] = [way, today()]
	Sound.play(["pop", "paper", "whoosh"][i], -6.0)
	if n: n.visible = false
	await g.talk(says)
	if way == LOOSE: _put(key)
	if way == KEEP: _show_shelf()
	if not G.did("chose_" + way): # what it comes to, the first time each way
		G.done("chose_" + way)
		g.ui.toast(["You kept something", "You gave something back", "You set something loose"][i], ["It'll be on top of the shelf in your room, Room 0.", "People write, when they've got home. The mailbox is on the street.", "It lives in town now. You'll run into it, and people will talk about it."][i], UI.TEAL)


# ---------------------------------------------------------------- what comes of it

## In town: the ones that are loose, the letters, and a box for whatever was cleared away before anybody asked you.
func dress() -> void:
	_out = []
	_kept = []
	for key: String in choices(): if what(key) == LOOSE: _put(key)
	_show_shelf()
	if G.day >= Days.DONE and MORNING.has(G.flags.get("ending", "")): _left(G.flags.ending)


## What's in your room when it's all over, by how it ended: where it is, what it's called, what you find the first morning, and what there is to say about it after that.
const MORNING := {
	"keep": [Vector3(51.2, 0, 8.3), "A pinecone, with a label", ["They're all back on your shelf, in the right order. Somebody's dusted.", "There's one more than there was. It didn't fit, so it's on the floor. It's a pinecone, off the edge of the quilt.", "There's a label tied on. \"only a loan.\""],
		"A pinecone. \"only a loan.\" It doesn't say when it wants it back. You've got a feeling there's no rush."],
	"back": [Vector3(50.5, 0, 8.2), "A very big envelope", ["There's a letter. It's leaning on the wall. It wouldn't go under the door.", "\"dear housekeeping. i have never written one of these before. i am asleep. how do you\"", "That's as far as it goes. The writing goes up, and it goes down. You put it where you can see it."],
		"\"dear housekeeping. i have never written one of these before. i am asleep. how do you\" There's a new word. It's \"stop\"."],
	"loose": [Vector3(52.4, 0, 6.6), "A lot of footprints", ["Your door's open. You didn't leave it open.", "There's footprints, all across the rug and out. They're every size there is, and they're in twos. They're doing the conga.", "There's a space, near the end of the line. You put your foot next to it. It's about your size."],
		"Everybody's feet, going out of the door, one behind the other. There's a space in the line. It's still about your size."],
	"all": [Vector3(51.2, 0, 8.3), "Something small, on a pillow", ["Something's been left, at the end of your bed. It's got its own pillow.", "It's a hill. It's about as big as a loaf. It's got two knees and some trees, and it's asleep.", "It must have come in with the hat. You look at it. You think: well, then. What would YOU like?"],
		"It's asleep. It goes up a quarter of an inch, and down a quarter of an inch. You've put a sock over it."]}


func _left(way: String) -> void:
	s.town.add("hw_signed", 51.5, 7.02, 0, {}, {"id": "signed", "name": "DO NOT DISTURB", "look": "They've all signed it. There's Maureen, and Otis, and all of them. There's a paw, and a wing, and a squeak. There's one that starts at the left margin, and doesn't fit.", "free": true})
	var q: Array = MORNING[way]
	s.town.add("hw_left", q[0].x, q[0].z, 90 if way == "back" else 0, {"way": way}, {"id": "left", "name": q[1], "look": q[3], "free": true})


var _kept: Array = [] # and the ones on top of your shelf
const TOP := [[55.42, 8.98], [55.42, 8.6], [55.42, 8.22]]


## The last few that were kept, where they can be seen from the bed.
func _show_shelf() -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p): return
	if not p.is_inside_tree(): # you're in somebody's dream, and it can't be measured till you're home
		if not p.tree_entered.is_connected(_show_shelf): p.tree_entered.connect(_show_shelf, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
		return
	for n: Variant in _kept: if is_instance_valid(n): n.free()
	_kept = []
	var l := shelf()
	l = l.slice(maxi(0, l.size() - TOP.size()))
	for i in l.size():
		var q: Dictionary = ALL[l[i]]
		var n := s.town.add(q.draw[0], TOP[i][0], TOP[i][1], 60, q.draw[1], {"y": 1.92, "free": true})
		var big := Vector3.ONE * 0.1
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []): big = big.max((_from(n, m) * m.get_aabb()).size) # some of them don't say how big they are
		n.scale = Vector3.ONE * minf(q.draw[2], 0.42 / maxf(0.1, maxf(big.x, maxf(big.y, big.z))))
		for l_: OmniLight3D in n.find_children("*", "OmniLight3D", true, false): # it's only a small room
			l_.set_meta("energy", float(l_.get_meta("energy", l_.light_energy)) * 0.15)
			l_.light_energy *= 0.15
		_kept.append(n)


## Where one thing is inside another. The town's put away while you're in a dream, so there's no asking where anything is in the world.
func _from(top: Node3D, n: Node3D) -> Transform3D:
	var out := Transform3D.IDENTITY
	while n != null and n != top:
		out = n.transform * out
		n = n.get_parent() as Node3D
	return out


## Once, on the way out of the room: there it goes. After that you know.
func glance() -> void:
	if G.place != "town" or G.did("glanced") or count(LOOSE) == 0: return
	G.done("glanced")
	for q: Array in _out:
		if not is_instance_valid(q[0]): continue
		g.busy += 1
		g.show_off(q[0], 9.0)
		var near := s.town.whereabouts("stray_" + String(q[2]))
		g.ui.toast(ALL[q[2]].name, "It's moved in%s." % (", by %s" % near if near != "" else ""), UI.AMBER)
		await g.wait(2.6)
		g.cam_back()
		g.busy -= 1
		return


## First thing, if the mail's been.
func word() -> void:
	var l := letters()
	if l.is_empty() or G.place != "town" or int(G.flags.get("post_day", -1)) == today(): return
	G.flags["post_day"] = today()
	g.ui.toast("You've got mail", "It's from %s. The mailbox is on the street." % s.dreams[l[0]].own, UI.PINK)


func _put(key: String) -> void:
	var p := s.town.p
	if p == null or not is_instance_valid(p) or p.things.has("stray_" + key): return
	var q: Dictionary = ALL[key]
	var n := s.town.add(q.draw[0], q.at[0], q.at[1], 40, q.draw[1], {"s": q.draw[2], "y": q.draw[3], "id": "stray_" + key, "name": q.name, "free": true})
	p.things["stray_" + key].at = Vector3(q.at[0], 0, q.at[1])
	p.things["stray_" + key].reach = 1.5
	p.things["stray_" + key].use = true
	n.set_meta("always", true)
	_out.append([n, n.position, key])


func tick() -> void:
	var t := Time.get_ticks_msec() * 0.001
	for i in _out.size():
		if not is_instance_valid(_out[i][0]): continue # that was another game's town
		var n: Node3D = _out[i][0]
		var hop := absf(sin(t * 2.1 + i * 1.7))
		n.position = _out[i][1] + Vector3(sin(t * 0.4 + i) * 0.5, hop * 0.12, cos(t * 0.33 + i * 2.0) * 0.4)
		n.rotation.y = t * 0.5 + i


## Dreams that were done before there was a choice.
func undecided() -> Array:
	if s.rounds.sandbox.on(): return []
	return ALL.keys().filter(func(k: String) -> bool: return s.index.has(k + "_bed") and s.past(k + "_bed") and not choices().has(k))


func letters() -> Array:
	var wait := 2 if choices().keys().any(func(k: String) -> bool: return G.did("post_" + k)) else 1 # the first one's quick
	return choices().keys().filter(func(k: String) -> bool: return what(k) == BACK and not G.did("post_" + k) and today() >= int(choices()[k][1]) + wait)


func use(id: String) -> bool:
	if id.begins_with("stray_"):
		var key := id.trim_prefix("stray_")
		var l: Array = ALL[key].look
		var seen := int(G.flags.get("seen_" + id, 0))
		G.flags["seen_" + id] = seen + 1
		Sound.play("pop", -10.0)
		await g.talk([l[seen % l.size()]])
		return true
	if id == "post":
		var l := letters()
		if l.is_empty():
			await g.talk([["Nothing yet. The mail comes when it's ready, like everything here.", "Nothing. There's a moth in it. It says it's expecting something, too."][today() % 2]])
			return true
		for key: String in l:
			G.done("post_" + key)
			Sound.play("paper")
			await g.talk(["There's one from %s." % s.dreams[key].own, ALL[key].post])
			g.tip(3.0 + key.length() * 0.25)
		return true
	if id == "leftbox":
		var l := undecided()
		await g.talk([["Otis", "That's what's come out of the rooms you've done. I didn't like to throw it away. One of them SAID something."]] if not G.did("saw_leftbox") else [])
		G.done("saw_leftbox")
		for key: String in l:
			await g.talk([ALL[key].found[-1]])
			if not await _ask(key, ["Keep it", "Give it back to " + s.dreams[key].own, "Set it loose", "Leave it for now"]): break
		if undecided().is_empty(): s.town.p.remove("leftbox")
		return true
	return false


## The box, and the flag on the mailbox, as they should be by now.
func settle() -> void:
	var p := s.town.p
	var wants := not undecided().is_empty()
	if wants and not p.things.has("leftbox"):
		s.town.add("crate", 60.2, 16.6, 10, {}, {"id": "leftbox", "name": "Left on pillows", "s": 0.8, "free": true})
		p.things["leftbox"].use = true
	if p.things.has("post"): p.things["post"].name = "You've got mail" if not letters().is_empty() else "The mailbox"


func shelf() -> Array:
	return choices().keys().filter(func(k: String) -> bool: return what(k) == KEEP)


## Somebody who's noticed one of them, once each.
func remark(who: String) -> Array:
	for key: String in choices():
		if what(key) == LOOSE and ALL[key].says[0] == who and not G.did("said_" + key) and today() > int(choices()[key][1]):
			G.done("said_" + key)
			return [[who, ALL[key].says[1]]]
	for q: Array in LEANS:
		if q[0] == who and count(q[1]) >= q[2] and not G.did("lean_%s%d" % [q[1], q[2]]):
			G.done("lean_%s%d" % [q[1], q[2]])
			return [[who, q[3]]]
	return []


## What they make of what you've been doing: [who, which way, how many of them, what they say]
const LEANS := [["Otis", KEEP, 3, "There's a light on under your door. It's about four different lights. I'm not saying anything."], ["Maureen", KEEP, 6, "You have a lot in that room, love. You know you can keep a thing without having it."], ["Otis", KEEP, 10, "Your room's got bigger. I paced it. Don't tell Maureen, she'll let half of it."],
	["Maureen", BACK, 3, "That's the third thank-you letter this week. We've never had ONE. I've started a drawer."], ["Pim", BACK, 6, "I did a survey. Everybody you've cleaned for is nicer than they were. I don't have a headline for that."], ["Maureen", BACK, 10, "They all want to come back. I've told them, it's a motel, you're meant to LEAVE."],
	["Pim", LOOSE, 3, "Things keep turning up in town that weren't there when I went to bed. I LOVE it."], ["Dr. Lindqvist", LOOSE, 6, "I have made a list of what in this street is a dream, and what is not. I am on both."], ["Maureen", LOOSE, 10, "A man asked me this morning if he was awake. I said, \"Does it matter?\" And I MEANT it. I had to have a cookie."]]
