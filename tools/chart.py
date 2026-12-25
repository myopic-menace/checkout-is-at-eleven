"""What opened when, out of what the charting robot wrote (tests/chart.gd). tools/chart.py log [--all]
A line for each day, then every wait of more than GAP minutes with nothing new to do in it, and every pile-up of PILE or more in FEW minutes."""
import sys, collections

GAP, PILE, FEW = 12, 4, 4
NEW = {"offer", "mended", "cabin", "regular", "visitor", "chapter", "trouble", "tale", "side"}


def main(path, everything):
    ev = []
    for line in open(path, errors="replace"):
        if line.startswith("EV|"):
            _, m, day, hour, step, place, kind, what = line.rstrip("\n").split("|", 7)
            ev.append((float(m), int(day), float(hour), step, place, kind, what))
    fresh = [e for e in ev if e[5] in NEW and not (e[5] == "side" and not e[6].split()[1] in ("1",) and e[6].split()[1] != e[6].split()[-1])]
    if everything:
        for e in ev:
            print("%6.1f  day %-2d %4.1f  %-18s %-16s %-8s %s" % (e[0], e[1], e[2], e[3], e[4], e[5], e[6][:90]))
    by = collections.OrderedDict()
    for e in ev: by.setdefault(e[1], []).append(e)
    for day, l in by.items():
        sides = [e[6] for e in l if e in fresh and e[5] != "offer"]
        ends = [s for s in sides if len(s.split()) == 4 and s.split()[1] == s.split()[3]]
        print("day %2d  %5.1f to %5.1f (%4.1f min)  games %2d  sides begun %d, over %d  | %s" % (day, l[0][0], l[-1][0], l[-1][0] - l[0][0], sum(e[5] == "game" for e in l),
              sum(e[5] == "side" and e[6].split()[1] == "1" for e in l), len(ends), ", ".join("%s %s" % (e[5], e[6]) for e in l if e[5] in ("mended", "cabin", "regular", "visitor", "chapter", "trouble", "tale") or e[5] == "side" and (e[6].split()[1] in ("1", e[6].split()[-1])))))
    last = 0.0
    for e in fresh:
        if e[0] - last > GAP: print("NOTHING NEW for %.0f minutes, up to %.0f, day %d, at %s" % (e[0] - last, e[0], e[1], e[3]))
        last = e[0]
    begun = [e for e in fresh if e[5] in ("side", "mended", "cabin", "chapter", "trouble")]
    i = 0
    while i < len(begun):
        l = [e for e in begun[i:] if e[0] < begun[i][0] + FEW]
        if len(l) >= PILE: print("ALL AT ONCE at %.0f, day %d: %s" % (l[0][0], l[0][1], ", ".join(e[6] for e in l)))
        i += max(1, len(l) if len(l) >= PILE else 1)


main(sys.argv[1], "--all" in sys.argv)
