#!/usr/bin/env python3
"""Yawning Gap is in America. Finds anything said in the game that's spelled, or named, the British way.
tools/american.py says what it found; tools/american.py --fix puts it right."""
import glob, os, re, sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
WORDS = {  # whole words, however they're capitalized
    "for ever": "forever", "towards": "toward", "had a go at": "took a swing at", "might have a go at": "might take a crack at", "might have a go": "might give it a try", "has a go at": "tries", "given me a go of": "given me a turn of", "in the wardrobe": "in the closet", "number plate": "license plate", "number plates": "license plates", "colour": "color", "colours": "colors", "coloured": "colored", "colouring": "coloring", "favourite": "favorite", "favourites": "favorites",
    "greys": "grays", "greyer": "grayer", "honour": "honor", "honours": "honors", "honoured": "honored", "neighbour": "neighbor", "neighbours": "neighbors",
    "harbour": "harbor", "harbours": "harbors", "rumour": "rumor", "rumours": "rumors", "humour": "humor", "flavour": "flavor", "flavours": "flavors", "flavoured": "flavored",
    "behaviour": "behavior", "centre": "center", "centres": "centers", "theatre": "theater", "theatres": "theaters", "programme": "program", "programmes": "programs",
    "cancelled": "canceled", "travelling": "traveling", "travelled": "traveled", "traveller": "traveler", "pyjamas": "pajamas", "pyjama": "pajama", "draught": "draft", "draughts": "drafts", "draughty": "drafty",
    "storey": "story", "storeys": "stories", "moustache": "mustache", "moustaches": "mustaches", "cosy": "cozy", "plough": "plow", "apologised": "apologized", "apologise": "apologize",
    "realise": "realize", "alphabetised": "alphabetized", "cattle grid": "cattle guard", "reverse charges": "collect", "realised": "realized", "recognise": "recognize", "recognised": "recognized", "organised": "organized", "practised": "practiced", "practising": "practicing", "kerb": "curb", "learnt": "learned", "tyre": "tire", "tyres": "tires", "jewellery": "jewelry",
    "queue": "line", "queues": "lines", "queueing": "standing in line", "queuing": "standing in line", "jumper": "sweater", "jumpers": "sweaters", "mum": "mom", "mum's": "mom's", "car park": "parking lot", "torch": "flashlight", "torches": "flashlights",
    "letterbox": "mail slot", "postbox": "mailbox", "crisps": "chips", "spanner": "wrench", "spanners": "wrenches", "dressing gown": "bathrobe", "a fortnight": "two weeks", "lorry": "truck", "lorries": "trucks",
    "tannoy": "loudspeaker", "motorway": "freeway", "trolley": "cart", "trolleys": "carts", "pavement": "sidewalk", "hoover": "vacuum", "hoovers": "vacuums", "hoovered": "vacuumed", "hoovering": "vacuuming",
    "biscuits": "cookies", "a biscuit": "a cookie", "skirting board": "baseboard", "the washing up": "the dishes", "the washing-up": "the dishes", "poorly": "sick", "marrow": "zucchini", "till": None,
    "ask at the till": "ask at the register", "to the till": "to the register", "by the till": "by the register", "on the till": "on the register", "a till roll": "a roll of receipts", "on holiday": "on vacation", "the holidays": "vacation", "its holidays": "vacation", "better holiday": "better vacation",
    "loft": "attic", "doing lengths": "doing laps", "forty lengths": "forty laps", "ever such a": "such a", "the verge": "the shoulder", "puncture": "flat", "got the sack": "got fired", "postman": "mailman", "chopping board": "cutting board", "full marks": "full credit", "gone off the boil": "gone tepid", "icing sugar": "powdered sugar", "caster sugar": "sugar", "noticeboard": "bulletin board", "noticeboards": "bulletin boards", "notice board": "bulletin board", "levelled": "leveled", "levelling": "leveling", "its indicator": "its blinker", "indicators": "blinkers", "yodelled": "yodeled", "yodelling": "yodeling", "show your working": "show your work", "stopping on for": "staying on for", "doesn't half": "really", "next door but one": "two doors down", "a resit": "a retake", "a good job I": "a good thing I", "school party": "school group", "budge up": "scoot over", "budged up": "scooted over", "budges up": "scoots over", "budging up": "scooting over", "phone box": "phone booth", "phone boxes": "phone booths", "at the weekend": "on the weekend", "a rubber that": "an eraser that", "the rubber": "the eraser", "sofa-bed": "sofa bed",
    "trousers": "pants", "shan't": "won't", "biro": "ballpoint", "cheque": "check", "daft": "silly", "pram": "stroller", "hob": "stove", "waistcoat": "vest", "waistcoats": "vests", "cross with": "mad at",
    "gran": "grandma", "gran's": "grandma's", "lost property": "lost and found", "flannel": "washcloth", "wellingtons": "rain boots", "handbag": "purse", "ice lolly": "popsicle", "an ice lolly": "a popsicle", "a fete": "a fair", "full stop": "period", "corridor": "hallway",
    "moulting": "molting", "catalogue": "catalog", "peckish": "hungry", "swore blind": "swore", "the post": "the mail", "i've posted": "i've mailed", "round the corner": "around the corner", "the washing": "the laundry", "rung to book": "called to book", "somebody rung": "somebody called",
    "just stood there with": "just standing there with", "be stood": "be standing", "was stood": "was standing", "somebody stood there": "somebody standing there", "anybody stood": "anybody standing", "some stood": "some standing", "label stood": "label standing", "fellow stood": "fellow standing", "one stood there with": "one standing there with",
    "ring my mom": "call my mom", "rang my": "called my", "ringing my": "calling my", "rings my": "calls my", "ring me": "call me", "rang me": "called me", "ringing me": "calling me", "rings me": "calls me", "ring him": "call him", "rang him": "called him", "ringing him": "calling him", "rings him": "calls him", "ring her": "call her", "rang her": "called her", "ringing her": "calling her", "rings her": "calls her", "ring them": "call them", "rang them": "called them", "ringing them": "calling them", "rings them": "calls them", "ring you": "call you", "rang you": "called you", "ringing you": "calling you", "rings you": "calls you", "ring up": "call up", "rang up": "called up", "ringing up": "calling up", "rings up": "calls up", "ring down": "call down", "rang down": "called down", "ringing down": "calling down", "rings down": "calls down", "ring somebody": "call somebody", "rang somebody": "called somebody", "ringing somebody": "calling somebody", "rings somebody": "calls somebody", "ring someone": "call someone", "rang someone": "called someone", "ringing someone": "calling someone", "rings someone": "calls someone", "ring home": "call home", "rang home": "called home", "ringing home": "calling home", "rings home": "calls home", "rang to": "called to", "ring their": "call their", "rang the desk": "called the desk", "rang the box": "called the phone booth", "from the box outside": "from the phone booth outside", "why you rang": "why you called", "who rang whom": "who called whom", "rang a man": "called a man", "doesn't ring": "doesn't call", "didn't ring": "didn't call", "rang for tea": "called for tea", "he rang for": "he called for", "rang the speaking clock": "called the time lady", "ringing to say": "calling to say", "chap": "fellow", "chaps": "fellows", "marvellous": "marvelous", "trouser press": "pants press", "trouser leg": "pants leg", "rubbed out": "erased", "rubbing out": "erasing", "beetroot": "beet", "a rota": "a schedule", "tarmac": "asphalt", "been in a tin": "been in a can", "from a tin": "from a can", "one tin": "one can", "same tin": "same can", "gone seven": "past seven", "gone nine": "past nine", "not revised": "not studied", "a wash on": "a load in", "leg it": "make a run for it", "there's a pip": "there's a seed", "a tick": "a check mark", "ticks something off": "checks something off", "had a lie in": "slept in", "having a lie-in": "sleeping in", "she's sat on": "she's sitting on", "somebody sat on": "somebody sitting on", "chap sat by": "fellow sitting by", "giving this paper": "giving this exam", "down for her tea": "down for her supper", "ticked it off": "checked it off", "ticked off three": "checked off three",
    "the zip": "the zipper", "kinds of zip": "kinds of zipper", "whole zip": "whole zipper", "half a zip": "half a zipper", "'s zip": "'s zipper", "leant": "leaned", "dreamt": "dreamed", "did the sum": "did the math", "do the sum": "do the math", "done the sum": "done the math", "doing the sums": "doing the math", "i'm shattered": "i'm beat", "that was cheek": "that was a lot to ask",
    "practise": "practice", "your go to start": "your turn to start", "your go.": "your turn.", "drawing pins": "thumbtacks", "isn't there any more": "isn't there anymore", "medicine any more": "medicine anymore", "clear any more": "clear anymore", "a star any more": "a star anymore", "the hill any more": "the hill anymore", "breakfast any more": "breakfast anymore", "tighten it any more": "tighten it anymore", "i'd post them": "i'd mail them", "they post it all": "they slip it all", "got post": "got mail", "getting post": "getting mail", "to have post": "to have mail", "another go": "another try", "have a go": "give it a try", "one go left": "one try left", "goes left\"": "tries left\"", "first go": "first try", "nearly my go": "nearly my turn", "go %d of": "round %d of", "has first go": "goes first", "one go a day": "one try a day", "in one go": "all at once", "all in one go": "all at once",
    "duvet": "comforter", "a lolly": "a popsicle", "be the bin": "be the trash can", "love the bin": "love the trash", "in a bin": "in a dumpster", "washing up": "doing the dishes", "lamp post": "lamppost", "a parcel for": "a package for", "under the stairs": None, "cupboard under": "closet under", "gone half past": "past half past", "the tap on": "the faucet on", "just stood there": None,
    "a proper housekeeper": "a real housekeeper", "a proper look": "a good look", "a proper cup": "a real cup", "a proper one": "a real one", "that's proper": "that's a real one",
    "peg them": "hang them", "i peg things": "i hang things", "peg out the": "hang up the", "i can peg out": "i can hang things out", "i pegged out": "i hung it all out", "pegged them": "hung them", "pegged across": "hung across", "peg it": "hang it", "to peg it": "to pin it", "peg one on": "hang one up", "a peg in": "a clothespin in", "her own pegs": "her own clothespins", "the good pegs": "the good clothespins", "good at pegs": "good at clothespins", "on the pegs": "on the clothespins", "the pegs are": "the clothespins are", "all pegged the way she pegs": "all pinned the way she pins", "could peg": "could pin",
    "sat out in it": "sitting out in it", "can be sat in": "can be put in",
    "paper round": "paper route", "a round to do": "a route to do",
    "been stood": "been standing", "been sat": "been sitting", "'s stood": "'s standing", "'re stood": "'re standing", "are stood": "are standing", "'re sat": "'re sitting", "'m sat": "'m sitting", "was sat": "was sitting",
}
WORDS = {k: v for k, v in WORDS.items() if v}
# Over there it's "round the pool", and you turn round. Here it's "around". A round of golf's still a round.
AROUND = re.compile(r"(?<![\w-])(?<!round and )(?<!same )(?<!have it )(?<!like it )(?:round(?= (?:the|a|an|it|me|him|her|them|us|you|my|your|his|their|its|here|there|this|that|these|those|each|every|both|somebody|everybody|anybody|town|midnight|eleven|to|with|again|by)\b)"
	r"|(?<=turn )round|(?<=turns )round|(?<=turned )round|(?<=go )round|(?<=goes )round|(?<=going )round|(?<=went )round|(?<=gone )round|(?<=been )round|(?<=look )round|(?<=looks )round|(?<=looked )round|(?<=come )round|(?<=comes )round|(?<=coming )round|(?<=came )round|(?<=all )round|(?<=\bway )round|(?<=them )round|(?<=[a-z] it )round|(?<=somebody )round)(?! of | and round)\b", re.I)
LINES = {  # where only that one's wrong
    "There's a note been pushed": "Somebody's pushed a note", "There's a car been parked": "There's been a car parked", "meant to budge UP": "meant to scoot OVER", "zzz... budge... ": "zzz... scoot... ", "That's the lot. ": "That's everything. ", "I've done the lot.": "I've done them all.", "the spoon, the lot.": "the spoon, all of it.", "of us that stops up.": "of us that stays up.", "he's only just gone off.": "he's only just dropped off.",
    "I've gone off symbolism": "I'm done with symbolism", "you think it's gone off.": "you think it's dropped off.", "that aren't from round here": "that aren't from around here", "written a nought over": "written a zero over", "We've always no room.": "We always have no room.", "We don't want paying": "We don't want to be paid",
    "and doesn't want painting": "and doesn't want to be painted", "I haven't ever had one": "I've never had one", "I've not ever had one": "I've never had one", "wants a going over with": "needs a going over with",
    "We haven't got it any more": "We don't have it anymore",
    "It isn't off a shirt. It's off a lift.": "It isn't off a shirt. It's off an elevator.", "There's somebody in the lift with a tray": "There's somebody in the elevator with a tray", "Six floors, no lift.": "Six floors, no elevator.",
    "Everybody in a lift looks": "Everybody in an elevator looks", "There's a lift in one of these": "There's an elevator in one of these", "at the back of the lift.": "at the back of the elevator.", "Take the lift.": "Take the elevator.",
    "holding the lift for somebody": "holding the elevator for somebody", "That's the lift, dear": "That's the elevator, dear", '"The lift"': '"The elevator"', "The big grey": "The big gray", "a plaster": "a bandage", "aaround": "around", "Manoeuvres": "Maneuvers", "manoeuvres": "maneuvers", "Honourable": "Honorable", "honourable": "honorable", "bring something round.": "bring something over.", "Righty round,": "Righty around,", "drew round Cal": "drew around Cal", "sleepwalkers round": "sleepwalkers around", "Get round behind": "Get around behind", "turns the lamp round": "turns the lamp around", "kept looking round.": "kept looking around.", "round one mattress": "around one mattress", "on my washing line": "on my clothesline", "I GAVE it them": "I GAVE it to them", "they gave it me.": "they gave it to me.", "I've been round to my dad's": "I've been over to my dad's", "having people round": "having people over", "had {b} round for": "had {b} over for", "next door round.": "next door over.", "{b}'s smalls round": "{b}'s socks over", "Fly round and": "Fly around and", "the Small Door round": "the Small Door around", "Somebody's Shadow round": "Somebody's Shadow around", "turn a truck round": "turn a truck around", "looking round for": "looking around for",
    "Take the lunches round": "Take the lunches around", "the register round": "the register around", "the telescopes round": "the telescopes around", "very slowly round.": "very slowly around.", "We stood round and": "We stood around and", "floats round once": "floats around once", "A dark line round": "A dark line around", "takes you round,": "takes you around,", "been dusted round.": "been dusted around.", "fourth time round": "fourth time around",
    "still out, round %s": "still out, around %s", "settled round %s": "settled around %s", "sat down round %s": "sat down around %s", "It's round %s, and": "It's around %s, and", "is out, round %s": "is out, around %s", "It's just stood there.": "It's just standing there.", "somebody stood at the": "somebody standing at the", "He never could PEG.": "He never could PIN.",
    "ring Danny": "call Danny", "rang Danny": "called Danny", "rang for Room 11": "called for Room 11", "had a LIE IN": "slept IN", "be sat there, looking": "be sitting there, looking", "The boy with the newspaper says ghosts, but he says it about parking.": "The child with the newspaper says ghosts, but the child with the newspaper says it about parking.",
    "a healthy tap": "a healthy faucet", "cried like a tap": "cried like a faucet", "it's the bins": "it's the trash", "Oh, mate.": "Oh, pal.", "years, mate.": "years, pal.", "using the marquee": "using the circus tent", "You're just stood there": "You're just standing there", "rung up the BANK": "called up the BANK", "Someone's rung": "Someone's called", "Nobody's rung": "Nobody's called", "had rung down": "had called down",
    "Beds, bins, bathrooms": "Beds, trash, bathrooms", "Beds, bins": "Beds, trash", "beds, bins": "beds, trash", "about the bins": "about the trash", "I said \\\"bins\\\"": "I said \\\"trash\\\"", "Bins is good": "Trash is good", "sign, and a bin.": "sign, and a trash can.", "behind a bin": "behind a trash can",
    "fix a tap.": "fix a faucet.", "went past a tap": "went past a faucet", "With the taps on": "With the faucets on", "the hot tap": "the hot faucet", "}'s tap.": "}'s faucet.", "a rubbish one": "a terrible one", "It's rubbish, and": "It's terrible, and", "Ooh, ta.": "Ooh, thanks.", "Ah. Ta.": "Ah. Thanks.",
    "It was a marquee.": "It was a circus tent.", "got a marquee": "got a circus tent", "That marquee": "That tent", "It's forty kilos": "It's ninety pounds", "wants anything fixing": "wants anything fixed", "Somebody posted a jelly": "Somebody mailed a jello",
    "ANY WASHING I": "ANY LAUNDRY I", "HELPS WITH WASHING": "HELPS WITH LAUNDRY", "}'s washing": "}'s laundry", "nobody's washing in it": "nobody's laundry in it", "the washing labels": "the laundry tags", "the washing still": "the laundry still", "of clean washing": "of clean laundry", "what washing have": "what laundry have", "with the washing.": "with the laundry.",
    "did its washing": "did its laundry", "Follow the washing line": "Follow the clothesline", "The washing line": "The clothesline", "about the washing": "about the laundry", "putting the washing out": "putting the laundry out",
}
FIND = re.compile("|".join(r"(?<![\w])%s(?![\w])" % re.escape(k) if k[0] != "'" else r"%s(?![\w])" % re.escape(k) for k in sorted(list(WORDS) + ["grey"], key=len, reverse=True)), re.I)


# "I haven't got one" is "I don't have one", unless there's somewhere they haven't got to yet
HAVE = re.compile(r"\b(haven't|hasn't|hadn't) got\b(?! (?:to|there|it any ?more)\b|\.\.\.)", re.I)
WANT = re.compile(r"\b(want)(s|ed)?\b(?= (?!anything|something|nothing|everything|paying|painting)[a-z]+ing\b(?! (?:with|to)\b))", re.I)  # a sign doesn't want mending, it needs it
IVE = re.compile(r"\b(I|you|we|they)('ve) not got\b(?! to\b)", re.I)
NOT = re.compile(r"\b(I|you|we|they)'ve (not|never not)\b(?! (?:only|just|so much))", re.I)
GOT = re.compile(r"\b(I|you|we|they)'ve (only )?(?=(?:a|an|the|no|one|two|three|some|any|enough|plenty|my|your|half)\b(?! good mind to))", re.I)  # "if you've a minute"
HAVEYOU = re.compile(r"\bhave (you|we|they) (?=(?:a|an|any)\b)", re.I)
DO = {"haven't": "don't have", "hasn't": "doesn't have", "hadn't": "didn't have"}


def like(was, now):
    if was.isupper() and len(was) > 1: return now.upper()
    return now[0].upper() + now[1:] if was[0].isupper() else now


def right(q):
    t = q.group(0)
    if " " not in t and not t[1:2].isupper(): return t  # it's only a name for something
    t = FIND.sub(lambda m: like(m.group(0), {**WORDS, "grey": "gray"}[m.group(0).lower()]), t)
    t = HAVE.sub(lambda m: like(m.group(1), DO[m.group(1).lower()]), t)
    t = WANT.sub(lambda m: like(m.group(1), "need") + (m.group(2) or ""), t)
    t = IVE.sub(lambda m: m.group(1) + " don't have", t)
    t = NOT.sub(lambda m: m.group(1) + " haven't", t)
    t = GOT.sub(lambda m: m.group(1) + " " + (m.group(2) or "") + "have ", t)
    t = HAVEYOU.sub(lambda m: like(m.group(0), "do ") + m.group(1) + " have ", t)
    return AROUND.sub(lambda m: like(m.group(0), "around"), t)


torn = [f for f in glob.glob("game/**/*.gd", recursive=True) + glob.glob("tools/*") if any(l.startswith(("<<<<<<" "< ", ">>>>>>" "> ")) for l in open(f, errors="replace"))]
if torn: sys.exit("Two versions of it, half joined: " + ", ".join(torn))
bad = 0
for f in sorted(glob.glob("game/**/*.gd", recursive=True)):
    if "/tests/" in f: continue
    out = []
    for n, l in enumerate(open(f), 1):
        new = l
        if not l.lstrip().startswith("#"):
            for a, b in LINES.items():
                if a in new: new = re.sub((r"(?<![A-Za-z])" if a[0].isalpha() else "") + re.escape(a), lambda m: b, new)  # "round one" isn't the end of "around one"
            new = re.sub(r'"(?:[^"\\]|\\.)*"', right, new)
        if new != l:
            bad += 1
            if "--fix" not in sys.argv: print("%s:%d" % (f, n))
        out.append(new)
    if "--fix" in sys.argv: open(f, "w").write("".join(out))
print("Fixed %d lines" % bad if "--fix" in sys.argv else "%d lines aren't American" % bad)
sys.exit(1 if bad and "--fix" not in sys.argv else 0)
