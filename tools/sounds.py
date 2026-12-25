#!/usr/bin/env python3
"""Every sound the game asks for has to be there. One that isn't makes no noise about it."""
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
print(f"{bad} sounds missing")
sys.exit(1 if bad else 0)
