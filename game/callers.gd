class_name Callers
## Who might turn up in anybody's dream once the story's over, wanting something (see rounds.gd and more.gd), and how each of them says it.
## hi: that they want something. got: it's been found. hid: they have. sky: the ceiling's come down. won, lost: how a bet went.

const SAID := {
	"The Sock": {"hi": ["Psst. Down here. Lower. I'm a SOCK.", "You're the one who did my heel. I've told everybody."],
		"got": ["That's it! That's the one! Don't pair us up yet. Let us TALK.", "You'd be amazed what you don't notice is missing, when you're one of two."],
		"hid": ["How did you KNOW? I've been in a drawer since 1974 and nobody's ever looked!", "I was being a glove. I thought it was going very well."],
		"sky": "It fell on me. I'm not hurt. I'm only a sock. Can you put it back the way it was?", "won": "I KNEW it. I read it on a label.", "lost": "Fine. FINE. I'll turn myself inside out."},
	"The Moon": {"hi": ["Excuse me. I can see everything from up here, and I still can't see it.", "Are you busy? I'm full."],
		"got": ["Oh, there it is. I'd only been looking on the bright side.", "I'd light you home, for that. I'd be doing it anyway. I'll MEAN it."],
		"hid": ["Was I showing? I'm always showing. It's the GLOW.", "I went behind a cloud. It was a pillow. It's an easy mistake."],
		"sky": "That's my whole neighborhood, on the floor. Could you put them back? They get shy.", "won": "I KNEW it. I was up that night.", "lost": "Well. I'll wane a bit, and then I'll be fine."},
	"The Clerk": {"hi": ["Next! Is that you? You're also the line.", "I seem to be at the wrong side of the window. I'd like to report something."],
		"got": ["Sign here. And here. That one's only so I can see your handwriting.", "Found. I have a stamp for that. I've never needed it before. Look how CLEAN it is."],
		"hid": ["I was closed for lunch. I was closed for lunch BEHIND something.", "You'll have to find me again at Window B. No? It's only a joke. I've got one a year."],
		"sky": "One ceiling, dropped. I'll need it back in the order it came in. There's a form. The form was on the ceiling.", "won": "Correct. In triplicate.", "lost": "I'd like to appeal. I'd be appealing to me. I'm very strict."},
	"The Left Mitten": {"hi": ["Can you give me a hand? I know. I KNOW. But can you?", "I'd come to you, but I've only got the thumb."],
		"got": ["Oh, that's lovely. I'd clap.", "I'd shake your hand. I'd BE your hand, if you were cold."],
		"hid": ["All right, all right. I've got my thumb up.", "I was waving the whole time! Did you think that was the WIND?"],
		"sky": "I only reached up to touch one, and the whole lot came away in my... in me. Can you put it back?", "won": "I'd put my thumb up, but it's always up.", "lost": "I'm not upset. It's just how I'm knitted."},
	"The Eleventh Sheep": {"hi": ["Is it my turn? No? I'll ask you something else, then.", "You've noticed me! People are usually asleep by now!"],
		"got": ["You went and FOUND it! And I was only eleventh in line!", "Ten people have found me things. No, they haven't. You're the first. You're number ONE."],
		"hid": ["I've been behind there since you got to ten.", "You kept COUNTING! Nobody ever gets to me!"],
		"sky": "I jumped. I finally JUMPED. And I brought the ceiling down. Can you put it back? Was it a good jump?", "won": "I got one RIGHT? Do I get to go over the fence?", "lost": "That's all right. I'm used to coming eleventh. There's only two of us. I'm still eleventh."},
	"The Operator": {"hi": ["Hello, caller. No, you're not calling. I am. It's lovely, isn't it?", "Please hold. ...That's long enough. I wanted to see what it's like from this end."],
		"got": ["You're through! I mean, you're wonderful! It's the same button!", "I'll put you on hold, for that. It's the nicest thing I've got. There's music."],
		"hid": ["The number you are looking for is behind a lamp!", "I had to put my own arm over my own bell!"],
		"sky": "I pulled out the wrong plug, and everything went. Can you connect it up again?", "won": "It's for you! It's the right answer!", "lost": "I'm sorry, that opinion's been disconnected."},
	"The Case": {"hi": ["Are you going my way? I don't have a way. I go with whoever's holding me.", "I'm a bit full. I might need help with something."],
		"got": ["Pop it in. There's room beside the afternoon.", "I'll look after that. I'm VERY good at it. It's the only thing I do."],
		"hid": ["I got in with some other luggage. I thought, I'll never be found. And then I thought, oh. I know that feeling.", "It was the wheels, wasn't it? I squeaked."],
		"sky": "It wouldn't fit in the overhead. I did tell it. Can you put it back up?", "won": "I had a feeling. I had it in the side pocket.", "lost": "I'll just go around the carousel again, and think about it."},
	"Sunny": {"hi": ["STAFF! Over here! Mind my edges!", "You! With the cart! I'm in a bit of a scramble!"],
		"got": ["Oh, you're a good egg. That's not a thing I say lightly. I'm related.", "I could just BREAK. I won't. It's a figure of speech. It's a horrible figure of speech."],
		"hid": ["I went under a napkin! I thought I'd be a mound!", "Did I run? I do that. I can't help it. I'm soft in the middle."],
		"sky": "It was all up there, and then somebody tossed a pancake. Can you put it back?", "won": "I'm BEAMING. Look at me. I'm all yellow.", "lost": "Well, that's on me. Most things are. I'm on toast."},
	"The Host": {"hi": ["And HERE they are, all the way from the DOOR! It's HOUSEKEEPING!", "Our next guest needs no introduction! What's your NAME?"],
		"got": ["And it's RETURNED! To its RIGHTFUL OWNER! That's ME! I've never WON anything!", "What a finish! Tell them what they've found! ...No, YOU tell me, I can't see it from here!"],
		"hid": ["I was behind door number TWO! There WAS a door number two!", "I tried to stay quiet! It's the longest I've EVER! It was NINE SECONDS!"],
		"sky": "That's the SET! That's the whole BACKDROP! We're on in ONE MINUTE! Can you put it back?", "won": "CORRECT! And I didn't even look at the CARD!", "lost": "Ohhh! And I go home with NOTHING! I LIVE here!"},
	"The Prompter": {"hi": ["(whispering) \"Hark. Who goes there?\" ...That's your line. You say that.", "(whispering) You've missed your cue. It's all right. So has everybody."],
		"got": ["(whispering) \"My treasure! Restored!\" I'm just telling you what I'd say. If I said things.", "(whispering) Thank you. That wasn't in the script. I went off the script."],
		"hid": ["(whispering) I'm always hiding. It's a hole, with a lid. How could you TELL?", "(whispering) \"Found! And by moonlight!\" It's only a lamp. But you've got to give them something."],
		"sky": "(whispering) That's the sky from act four. It's come in early. Can you put it back in order?", "won": "(whispering) I had it written down. I've got everything written down.", "lost": "(whispering) \"Alas.\" That's all. That's the whole speech. It's very good, if you stop in the right place."}}


static func by(who: String, what: String) -> String:
	var l: Variant = SAID[who][what]
	return Fresh.of(l) if l is Array else l
