#!/bin/bash
# The whole game again, the way a person does it: a stick, a few buttons, and following the arrow. tools/like_a_person.sh
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
rm -f build/person-*
godot --headless --path game --import > build/import.log 2>&1 # without this a fresh copy sits there for good
part() { # name, options
  local home log; home=$(mktemp -d); log=build/person-$1.log; SECONDS=0
  HOME=$home XDG_DATA_HOME=$home timeout 900 godot --headless --fixed-fps 30 --path game res://tests/person.tscn -- "${@:2}" > "$log" 2>&1
  if grep -q "PERSON PASSED" "$log" && ! grep -q "SCRIPT ERROR\|^ERROR: Condition\|nobody let go of you\|^LOOK" "$log"; then echo "$1: finished in ${SECONDS}s"; touch "build/person-$1.ok"; else
    echo "$1: FAILED after ${SECONDS}s"; grep -A3 "SCRIPT ERROR\|^ERROR: Condition\|^LOOK\|nobody let go of you\|WRONG\|PRESSING\|PERSON FAILED" "$log" | tail -30; fi
}
parts=(
  "first --until=five --gait=walk --seed=3"
  "second --from=five --until=nine --gait=nosy --seed=4 --big" # wandering off, and pressing everything on the way
  "third --from=nine --until=thirteen --gait=mixed --seed=5"
  "fourth --from=thirteen --gait=run --seed=6"
  "cabins --big --cabins=light,tuesday,general,fog,traffic,umbrella,echo,snowman,balloons --gait=nosy --seed=7"
  "days --from=rest --rounds=3 --gait=nosy --seed=8"
  "nights1 --nights=sea,moon --gait=nosy --seed=11"
  "nights2 --nights=winter,you --gait=mixed --seed=12 --big"
  "again1 --again=1 --from=two --until=four --gait=mixed --seed=71" # and the second time round
  "again2 --again=3 --from=eleven --until=thirteen --gait=nosy --seed=73"
  "motel --sandbox=1 --rounds=3 --gait=nosy --seed=9 --big"
)
for q in "${parts[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
  # shellcheck disable=SC2086
  part $q &
done
wait
[ "$(ls build/person-*.ok 2>/dev/null | wc -l)" = "${#parts[@]}" ]
