#!/usr/bin/env python3
"""Every sound, prop and pose the game asks for has to be there. One that isn't makes no noise about it."""
import glob
import os
import re
import sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
have = {os.path.basename(f)[:-4] for f in glob.glob("game/sounds/*.ogg")}
bad = 0
for f in sorted(glob.glob("game/**/*.gd", recursive=True)):
    if f.startswith(("game/tests/", "game/rv/")):
        continue
    for n, line in enumerate(open(f, encoding="utf-8"), 1):
        for m in re.finditer(r"Sound\.play(?:\.bind)?\(([^,()]*)", line):
            said = re.sub(r'==\s*"[^"]*"|"[^"]*"\s*:', "", m[1])  # what's only being compared, or looked up
            for name in re.findall(r'"([^"]*)"', said):
                if name and name not in have:
                    print(f"{f}:{n}: there's no sound called {name}")
                    bad += 1

source = {f: open(f, encoding="utf-8").read() for f in glob.glob("game/**/*.gd", recursive=True) if not f.startswith(("game/tests/", "game/rv/"))}
made = set()  # what's a case in a match, anywhere
for text in source.values():
    for m in re.finditer(r'^\t+((?:"\w+"(?:, *)?)+):', text, re.M):
        made |= set(re.findall(r'"(\w+)"', m[1]))
for f, text in sorted(source.items()):
    asked = [("prop", m[1]) for m in re.finditer(r'\b(?:p\.put|p\.add|add|put)\("(\w+)", *[-\w.]+[^)]*?,', text)]
    asked += [("prop", m[1]) for m in re.finditer(r'"prop": "(\w+)"', text)]
    asked += [("pose", m[1]) for m in re.finditer(r'\.pose = "(\w+)"', text) if m[1] != "stand"]
    for kind, name in sorted(set(asked)):
        if name not in made:
            print(f"{f}: there's no {kind} called {name}")
            bad += 1
print(f"{bad} things missing")
sys.exit(1 if bad else 0)
