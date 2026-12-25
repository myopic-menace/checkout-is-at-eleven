#!/bin/bash
# A player who does everything wrong, for a while: leaves halfway, mashes, pulls the controller out, kills the game and carries on
# from the save. It's started again whenever it quits, the way somebody would.
# tools/gremlin.sh SEED SECONDS [--from=STEP] [--sandbox=0] [--again=1] [--nights=key] [--no-kill] [--loud]
seed=${1:-1}; long=${2:-90}; shift 2; s=$seed; h=$(mktemp -d); end=$(( $(date +%s) + long )); c="$*"
while [ $(date +%s) -lt $end ]; do
  { HOME=$h XDG_DATA_HOME=$h timeout $(( end - $(date +%s) + 3 )) godot --headless --fixed-fps 30 --path "$(dirname "$0")/../game" res://tests/gremlin.tscn -- --seed=$s --mins=600 $c >> $h/log 2>&1; } 2> /dev/null # it kills itself, and bash would say so
  s=$((s + 1000)); c=--carry
done
echo "$(grep -c '^CUT' $h/log) kills, $(grep -c '^LEAVING' $h/log) times to the title, seed $seed"
if grep -aE "^WRONG |SCRIPT ERROR|Parse Error" -A2 $h/log | cut -c1-600 | head -30 | grep .; then echo "GREMLIN FAILED"; exit 1; fi
grep -q "^AT " $h/log && echo "GREMLIN PASSED" || { tail -20 $h/log; echo "GREMLIN FAILED: it never got anywhere"; exit 1; }
