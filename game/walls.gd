class_name Walls
## What everybody says when somebody else's dream has come through the wall (see mash.gd). Nobody puts it the way anybody else does.
## For each of them: that there's somebody else in there, how they come to be in the wrong one, what they'd want for a thing of theirs,
## that it's a deal, and that this is their own door.

enum {ELSE, THIN, SWAP, DEAL, DOOR, NIGHT}
const SAID := {
	"Harlan": ["There's somebody else on this road. I saw their lights.", "They ought to put a sign up. \"WALL. SOFT.\"", "What's the load?", "Shake on it. ...I've got syrup on my hand. Well, we're in it together now.", "That's my exit. I ought to know it. I've missed it often enough."],
	"Biscuit": ["ALSO THERE IS SOMEBODY ELSE. I CAN SMELL THEIR SHOES.", "I CAN DO DOORS.", "FOR WHAT? I MEAN YES. I MEAN FOR WHAT?", "DEAL. DEAL DEAL DEAL.", "THAT IS MY DOOR. I HAVE SCRATCHED IT. SEE.", "TELL THEM GOODNIGHT. TELL THEM THEY ARE GOOD."],
	"Professor Abara": ["There's one more of us than there was, dear. And I do count.", "It's only a wall, dear. They're mostly gaps. Everything is.", "In exchange for what? Do show your work.", "Take two, dear. I've got a whole arm of the galaxy at the back.", "That's my door, dear. It's the only thing out here that keeps still."],
	"Odette": ["Somebody's in the other line. Is it moving faster?", "I've had sixty-one hotels. You can always hear the neighbors. You don't usually get their weather.", "Would it go in a carry-on?", "Done. And there isn't a form?", "That's my gate. ...Door. That's my door. Isn't that a nice thing to say?"],
	"Theo": ["Is there... hello? Sorry. Is somebody there?", "I heard a phone ring, and I went the other way. I went a long way.", "Would I have to call anybody?", "Oh, good. I had my \"never mind\" all ready.", "That's mine. I'd know it anywhere. I've stood behind it a lot."],
	"Iggy": ["There is somebody in the wings! I can hear them not clapping!", "The scenery's given way again. They will build it out of paper.", "And what do I get? Besides flowers?", "Take it! Take it! I'll do a farewell!", "My dressing room! There's a star on it. I drew the star."],
	"Leon": ["Another lane. (breath) Somebody's in it. (breath) They're fast.", "Pushed off from the wall. (breath) Wall pushed off from me.", "Does it float? (breath) Doesn't matter. (breath) I'll hold it up.", "Yes. (breath) Can't shake on it. (breath) I'd sink.", "That's the edge. (breath) I mean the door. (breath) I always slap it. Watch."],
	"Dotty": ["Somebody's gotten on, dear, and I never felt it stop.", "I was asleep when the wall went. I'm asleep for most things.", "What'll they give me? I'd take a nap. I'd take theirs, if they're not using it.", "Oh, take it, take it. I'd only sleep on it.", "This is me, dear. D'you know, I've never once been awake for my own stop?"],
	"Imani": ["There's somebody else in here! I can hear them not laughing! That sets me off!", "I leaned on the wall to get my breath back, and it wobbled. Well. That did it.", "Is it going to make me laugh? It is, isn't it?", "Oh, take it, before I look at it again!", "That's my door! There's a sign on it that says QUIET! It gets me every time!"],
	"Flo": ["There's somebody else's flag up here! It's a sock! It's a very good flag!", "I put my foot through a wall! And then you have to go and see where the foot went!", "What does it weigh?", "DEAL! I'll wave to it when I get to the top!", "That's my door! I tied a ribbon on it, so I could find it on the way down!"],
	"Burt": ["There's somebody in here who isn't me. I'd like that looked into.", "I've been asking them to do something about these walls. I didn't mean this.", "What's wrong with it? ...Nothing? Then why would anybody give it to me?", "That's fair. I don't know what you're supposed to do when it's fair.", "That's my door. It sticks. I complained, and they fixed it, and I missed it. They've put it back."],
	"June": ["There is a second guest. It isn't in the brochure.", "The wall: one star. It isn't really trying to be a wall.", "In return for what? Be specific. Be brief.", "Acceptable. ...I'm being restrained. I'm thrilled.", "That is my door. I gave it a four. It's been trying for a five ever since."],
	"Vera": ["There's somebody in here that I didn't write.", "It's an old trick. You put in a thin wall when you're stuck on chapter nine.", "What's the catch? There ought to be a catch, by this page.", "Sold. I'd have made that take three chapters.", "And here's the door. You always want a door, at the end of a chapter."],
	"Mavis": ["There's somebody else on this hearing aid, dear.", "They said \"mind the wall\", dear. I heard \"find the hall\". So I did.", "A swap, dear? Oh, I thought you said a swan. I'd said yes to the swan.", "I didn't catch a word of that, dear. Yes.", "That's my door, dear. It hums. Or I do."],
	"Sol": ["(whispering) We're not alone. Don't look. It's got shoes.", "(whispering) I backed up, to get the whole of it in. I backed up quite a way.", "(whispering) Would it come quietly?", "(whispering) Take it. Slowly. Let it think it was its own idea.", "(whispering) That's my blind. You'd never know. It's got a number on it.", "(whispering) Say goodnight to {x}. Or just sort of nod."],
	"Aldo": ["There's somebody else's towel down!", "I only came in out of the rain! And it was my rain!", "Is it warm? I'll take anything that's warm!", "YES! I'd shake your hand, but I'm all over sunscreen! I'm always all over sunscreen!", "That's mine! It's the one with the puddle! He's waited up!"],
	"Reggie": ["One hears another guest. One does hope that they're dressed for it.", "One leaned on the wall, to make a point. The point went through.", "And in exchange? One wouldn't dream of asking. One is asking.", "My friend, you're being robbed. Quickly, before you notice.", "My own door. I shall bow to it. It's earned one."],
	"Lou": ["There's another set of tracks in here. Size nine. They're tired.", "That wall's not up to code. It's barely up.", "What've they got? And will it stay where I put it?", "That's fair by me. I'll write you a receipt. I like writing them.", "That's my trailhead. Porch light on, and nobody about. Best view in the county."],
	"Doris": ["There's one more of you than I put in, dear.", "It's the damp, dear. It gets into a wall, and the wall gets ideas.", "What for, dear? And would it run?", "Take it, dear. Mind, it's still warm.", "That's mine, dear. There's a sock on the handle. That's so the other one can find it."],
	"Walt": ["There's somebody else in here. That board only creaks for company.", "That's not a wall. That's paint, with a good attitude.", "Does it need fixing? ...It doesn't matter. I'll have it.", "(He nods.) Good. I'd have thrown in a hinge.", "That's mine. I hung that one. Hear that? Nothing. That's how you know."],
	"Gil": ["There's somebody else in here, and they haven't paid!", "The wall's gone! I could charge for the view!", "What's it worth? No! Don't tell me! I'm trying to give it up!", "I'd have gone twice that! ...I'm not supposed to tell you that.", "That's my door! World's... No. It's a door. It's a good size, for a door."],
	"Dr. Lindqvist": ["There is a second sleeper. My results have doubled.", "I have measured this wall. It is one pillowcase thick. It is not a wall. It is a courtesy.", "For what? I will need a sample.", "Agreed. I have written it down, so now it is science.", "That is my door. I am ninety-five percent sure. ...I have tried the handle. I am sure."],
	"Mae": ["Somebody's here. Set another place.", "Wall stopped. I didn't.", "For?", "Fine. Tell them to eat something.", "That's me. Smells right."],
	"Bev": ["I've got somebody at a table I don't have, hon.", "I leaned, hon. Once. And look.", "What are the specials?", "Sold, hon. I'd have put a pie in with it. I'm putting a pie in with it.", "That's mine, hon. You can hear the coffee from here."],
	"Pim": ["INTRUDER! I've got an intruder! What do I ask them?", "I was only listening at the wall! It was listening back!", "Is this on the record?", "DEAL! Can I quote me?", "That's mine! It says KEEP OUT! It doesn't mean you!"],
	"Nell": ["There's two of us on this line, sugar.", "It's a crossed line. It's only that it's crossed all the way down to the furniture.", "What are they offering, sugar? I'll hold.", "Putting you through. Hold on to your hat. And theirs.", "That's my floor. I'd know that ding anywhere. It's a B flat."],
	"Kit": ["I've got a customer, and I don't have a shop.", "You break it, you buy it. I put my elbow through that wall. I own a wall now.", "Do they have a receipt? ...Sorry. Habit. For what?", "Sold. I've never been this happy to say that.", "That's me. The sign says CLOSED. It's so restful."],
	"Otis": ["That's one more than I've got in the book. I'd better put the light on.", "They're always thin around now. You should hear four o'clock. You can hear people change their minds.", "Till when? ...Oh. To keep?", "Yes. Thank you. Do I sign for it?", "That's mine. I've walked a lot of people to their doors. I'd never been walked."],
	"Maureen": ["There's somebody else in here, love, and they haven't signed the book.", "My mother papered that wall, love. There's nine layers. I think it was only ever the paper.", "What for, love? Does it break? I'd like it if it did.", "Go on, love. Quick, before I put it somewhere safe.", "That's me, love. I've got a key to every door here, and that's the only one I knock on."],
	"Cal": ["Zzz. Somebody else's feet. Zzz. They're cold. Zzz.", "Zzz. There was a wall. Zzz. I thought it was the other pillow. Zzz.", "...zzz... for what... zzz... oh, that... zzz...", "Zzz. (There's a thumb up.) Zzz.", "Zzz. That's my... zzz. It's still warm. Zzz.", "Zzz. (There's a wave. It's at the wrong person, but it's a good one.) Zzz."]}
## What they say when they've walked out into the street in their sleep, with the dream still on.
const SLEEP := {
	"Harlan": ["Did I leave the engine running? I can hear something purring. ...It's me.", "Go on around me. I'm wide. I'm only stopping for toast."],
	"Biscuit": ["ZZZ. I AM CHASING IT. IT IS MY LEG.", "ZZZ. SOMEBODY SAID \"PARK\"."],
	"Professor Abara": ["There's Orion, dear. No. That's the diner. It's a lovely diner.", "Don't touch that one, it's still spinning."],
	"Odette": ["I have nothing to do until Thursday. Say it again. Slower.", "Is this seat taken? Is this road taken?"],
	"Theo": ["It's ringing. Everybody lie down. They'll think we're out.", "You've reached Theo. I'm not here. I'm in the road, I think."],
	"Iggy": ["Higher! Bring up the moon! No, that's a streetlight. ...Bring it up anyway!", "Thank you! You've been a wonderful parking lot!"],
	"Leon": ["And turn! That was a mailbox! And turn!", "It's the shallow end. I can feel the gravel."],
	"Dotty": ["Next stop, dear, is wherever I've got to when I wake up.", "Is it Tuesday? Don't tell me. I'll see it when it goes by."],
	"Imani": ["I'm asleep! I'm asleep, and it's still funny!", "The bench said something! I'm not telling you! It'll set me off!"],
	"Flo": ["Base camp! We'll stop here! Has anybody got a mountain?", "It's all downhill from here! It's flat! That's even better!"],
	"Burt": ["I'd like to report a bench. It's comfortable. I wasn't warned.", "Who left this road out? Somebody could be very happy on this."],
	"June": ["The street. Drafty. A very high ceiling. Four stars, and I can see the others from here.", "I'd ask for a quieter road. I wouldn't go there. I'd just ask."],
	"Vera": ["Chapter twelve. She's outside, in her nightgown. Nobody knows why. I don't.", "Don't wake her yet, she's about to find out who did it."],
	"Mavis": ["Is that the bus, dear, or is it a low note?", "I'm on after the mailbox, dear. He's got a lovely voice."],
	"Sol": ["(whispering) Two of them. Out in the open. They've got their headlights off.", "(whispering) If you stand very still, the bench comes to you."],
	"Aldo": ["It's a beach! It goes on for miles! Somebody's painted lines on it!", "I've put sunscreen on! I've put it on the mailbox! He looked pale!"],
	"Reggie": ["I should like to thank the curb, without whom one wouldn't be standing up.", "Raise your glasses. Raise your trowels. Raise that small dog."],
	"Lou": ["No parking. No parking. ...All right. Just you. Just the once.", "Lost? No. I'm the one who finds folks. Where am I?"],
	"Doris": ["There's a street here that hasn't been ironed, dear. Pass me the corner.", "Who's left all this gravel out? It'll never be dry by six."],
	"Walt": ["It's not the hinge. It's what the hinge has been through.", "I had a screw left over. I put it in the moon. It's stopped wobbling."],
	"Gil": ["Free! It's all free! Oh, it's a nightmare. Oh, it's a nice one.", "How much for the road? I'll take the road! Wrap it!"],
	"Dr. Lindqvist": ["I am asleep. I have marked myself present.", "Question one. Is this a street? Show your slippers."],
	"Mae": ["Needs salt. The road does.", "Not done yet. Give it till morning."],
	"Bev": ["I've got you, hon. Sit anywhere. That's a hydrant. Sit there.", "Coffee's on. The coffee's on the roof."],
	"Pim": ["SLEEPING REPORTER FOUND IN STREET! By ME! I got there FIRST!", "No comment. No comment. ...Ask me again, I'll comment."],
	"Nell": ["Hold the line, sugar. Hold both ends. Now fold it.", "Going up. Mind the stars. They're only small, but there's a lot of them."],
	"Kit": ["That's not for sale. That's the sky. ...How much were you thinking?", "Please do touch. I've touched all of it. It's nice."],
	"Otis": ["I'm awake. I'm just checking the inside of my eyelids. All present.", "Evening. Evening. ...That's a mailbox. Evening."],
	"Maureen": ["Leave it, love. It's only a street. It'll make itself.", "I've put a mint on the road. Somebody might lie down."],
	"Cal": ["Zzz... no, there's room... put the road by the window... zzz...", "Zzz. Lovely mattress. Zzz. Bit firm. Zzz. It's got a curb."]}
const PLAIN := ["Is somebody else in here?", "The walls are awfully thin.", "For what?", "Is that all? I've got hundreds.", "That's me. That's my door. I'd know that draft anywhere."]

## And what you say, and what you see.
const LOOK := ["I'll have a look around.", "Leave it with me.", "I'll go and see. Stay in bed.", "You wouldn't be the first.", "I'll knock first.", "Don't get up. You're not up. Good.", "I've got a duster and a free morning.", "That's what the cart's for."]
const ROOMS := ["This is Room %d. Yours is Room %d.", "You're in Room %d. You went to sleep in Room %d.", "Room %d, this is. We'll get you back to Room %d."]
const THEIRS := ["It's %s's. I could ask.", "That came in with %s. Give me a minute.", "That's %s's. I'll see what I can do."]
const PART := ["Would you part with %s?", "How fond are you of %s?", "Are you using %s?", "There's somebody next door who'd love %s."]
const YOURS := ["It's yours, if %s can have %s.", "I asked. %s would like %s."]
const OVER := ["You carry {x} one way, and {y} the other. They pass each other on the cart, and nod.", "Out goes {x}, and in comes {y}. Everybody thinks they've got the better of it.", "For a moment you're holding {x} and {y}, both at once, and you're the richest person in the motel.", "You hand over {x}. You hand over {y}. It's the sort of errand you'd dream about. You don't mention it."]
const BYE := ["Say goodnight to {x} for me.", "Tell {x} it's a lovely dream. I only saw the corner of it.", "If {x} wants anything, I'm only through the wall.", "Tell {x} I didn't touch anything. I touched one thing."]


static func by(who: String, what: int) -> String:
	if not SAID.has(who): return PLAIN[what] if what < NIGHT else Fresh.of(BYE)
	return SAID[who][what] if what < SAID[who].size() else Fresh.of(BYE)
