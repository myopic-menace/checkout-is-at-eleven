#!/usr/bin/env python3
"""Yawning Gap is in America. Finds anything said in the game that's spelled, or named, the British way.
tools/american.py says what it found; tools/american.py --fix puts it right."""
import glob, os, re, sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
WORDS = {  # whole words, however they're capitalized
    "colour": "color", "colours": "colors", "coloured": "colored", "colouring": "coloring", "favourite": "favorite", "favourites": "favorites",
    "greys": "grays", "greyer": "grayer", "honour": "honor", "honours": "honors", "honoured": "honored", "neighbour": "neighbor", "neighbours": "neighbors",
    "harbour": "harbor", "harbours": "harbors", "rumour": "rumor", "rumours": "rumors", "humour": "humor", "flavour": "flavor", "flavours": "flavors", "flavoured": "flavored",
    "behaviour": "behavior", "centre": "center", "centres": "centers", "theatre": "theater", "theatres": "theaters", "programme": "program", "programmes": "programs",
    "cancelled": "canceled", "travelling": "traveling", "travelled": "traveled", "traveller": "traveler", "pyjamas": "pajamas", "pyjama": "pajama", "draught": "draft", "draughts": "drafts", "draughty": "drafty",
    "storey": "story", "storeys": "stories", "moustache": "mustache", "moustaches": "mustaches", "cosy": "cozy", "plough": "plow", "apologised": "apologized", "apologise": "apologize",
    "realise": "realize", "realised": "realized", "recognise": "recognize", "recognised": "recognized", "organised": "organized", "practised": "practiced", "practising": "practicing", "kerb": "curb", "learnt": "learned", "tyre": "tire", "tyres": "tires", "jewellery": "jewelry",
    "queue": "line", "queues": "lines", "queueing": "standing in line", "queuing": "standing in line", "jumper": "sweater", "jumpers": "sweaters", "mum": "mom", "mum's": "mom's", "car park": "parking lot", "torch": "flashlight", "torches": "flashlights",
    "letterbox": "mail slot", "postbox": "mailbox", "crisps": "chips", "spanner": "wrench", "spanners": "wrenches", "dressing gown": "bathrobe", "a fortnight": "two weeks", "lorry": "truck", "lorries": "trucks",
    "tannoy": "loudspeaker", "motorway": "freeway", "trolley": "cart", "trolleys": "carts", "pavement": "sidewalk", "hoover": "vacuum", "hoovers": "vacuums", "hoovered": "vacuumed", "hoovering": "vacuuming",
    "biscuits": "cookies", "a biscuit": "a cookie", "skirting board": "baseboard", "the washing up": "the dishes", "the washing-up": "the dishes", "poorly": "sick", "marrow": "zucchini", "till": None,
    "ask at the till": "ask at the register", "to the till": "to the register", "by the till": "by the register", "on the till": "on the register", "a till roll": "a roll of receipts", "on holiday": "on vacation", "the holidays": "vacation", "its holidays": "vacation", "better holiday": "better vacation",
    "loft": "attic", "at the weekend": "on the weekend", "a rubber that": "an eraser that", "the rubber": "the eraser", "sofa-bed": "sofa bed",
    "been stood": "been standing", "been sat": "been sitting", "'s stood": "'s standing", "'re stood": "'re standing", "are stood": "are standing", "'re sat": "'re sitting", "'m sat": "'m sitting", "was sat": "was sitting",
}
WORDS = {k: v for k, v in WORDS.items() if v}
LINES = {  # where only that one's wrong
    "It isn't off a shirt. It's off a lift.": "It isn't off a shirt. It's off an elevator.", "There's somebody in the lift with a tray": "There's somebody in the elevator with a tray", "Six floors, no lift.": "Six floors, no elevator.",
    "Everybody in a lift looks": "Everybody in an elevator looks", "There's a lift in one of these": "There's an elevator in one of these", "at the back of the lift.": "at the back of the elevator.", "Take the lift.": "Take the elevator.",
    "holding the lift for somebody": "holding the elevator for somebody", "That's the lift, dear": "That's the elevator, dear", '"The lift"': '"The elevator"', "The big grey": "The big gray", "a plaster": "a bandage",
    "ANY WASHING I": "ANY LAUNDRY I", "HELPS WITH WASHING": "HELPS WITH LAUNDRY", "}'s washing": "}'s laundry", "nobody's washing in it": "nobody's laundry in it", "the washing labels": "the laundry tags", "the washing still": "the laundry still", "of clean washing": "of clean laundry", "what washing have": "what laundry have", "with the washing.": "with the laundry.",
    "did its washing": "did its laundry", "Follow the washing line": "Follow the clothesline", "The washing line": "The clothesline", "about the washing": "about the laundry", "putting the washing out": "putting the laundry out",
}
FIND = re.compile("|".join(r"(?<![\w])%s(?![\w])" % re.escape(k) if k[0] != "'" else r"%s(?![\w])" % re.escape(k) for k in sorted(list(WORDS) + ["grey"], key=len, reverse=True)), re.I)


def like(was, now):
    if was.isupper() and len(was) > 1: return now.upper()
    return now[0].upper() + now[1:] if was[0].isupper() else now


def right(q):
    t = q.group(0)
    if " " not in t and not t[1:2].isupper(): return t  # it's only a name for something
    return FIND.sub(lambda m: like(m.group(0), {**WORDS, "grey": "gray"}[m.group(0).lower()]), t)


bad = 0
for f in sorted(glob.glob("game/**/*.gd", recursive=True)):
    if "/tests/" in f: continue
    out = []
    for n, l in enumerate(open(f), 1):
        new = l
        if not l.lstrip().startswith("#"):
            for a, b in LINES.items(): new = new.replace(a, b)
            new = re.sub(r'"(?:[^"\\]|\\.)*"', right, new)
        if new != l:
            bad += 1
            if "--fix" not in sys.argv: print("%s:%d" % (f, n))
        out.append(new)
    if "--fix" in sys.argv: open(f, "w").write("".join(out))
print("Fixed %d lines" % bad if "--fix" in sys.argv else "%d lines aren't American" % bad)
sys.exit(1 if bad and "--fix" not in sys.argv else 0)
