#!/bin/bash
# A robot plays the whole story, from the first morning to the end. tools/play_through.sh [built game]
# SHARE=0/2 does every second part, starting with the first, for when there are two machines at it.
set -uo pipefail
cd "$(dirname "$0")/.."
if [ -n "${1:-}" ]; then RUN=("$PWD/$1"); else RUN=(godot --path game); fi
part() { # name, options
  local home; home=$(mktemp -d); SECONDS=0
  HOME=$home XDG_DATA_HOME=$home timeout 900 "${RUN[@]}" --headless --fixed-fps 30 -- --robot "${@:2}" > "build/robot-$1.log" 2>&1
  local code=$? # it has to shut down properly as well
  if [ "$code" = 0 ] && grep -q "ROBOT DONE" "build/robot-$1.log" && ! grep -q "SCRIPT ERROR\|^ERROR: Condition\|ROBOT FAILED\|PROMPT\|CAN'T GET TO\|NOBODY CALLED\|NOWHERE TO PUT IT\|CLOCK BACK\|nobody let go of you\|^LOOK" "build/robot-$1.log"; then echo "$1: finished in ${SECONDS}s"; else
    echo "$1: FAILED after ${SECONDS}s (code $code)"; grep -A3 "SCRIPT ERROR\|^ERROR: Condition\|ROBOT FAILED\|PROMPT\|CAN'T GET TO\|NOBODY CALLED\|NOWHERE TO PUT IT\|CLOCK BACK\|nobody let go of you\|^LOOK" "build/robot-$1.log" | head -30; echo "and it got to:"; grep "STEP" "build/robot-$1.log" | tail -10; return 1; fi
}
mkdir -p build
parts=(
  "quick --quick --reload" # nothing but the story, in one go, stopping and starting at every step
  "first --until=three" # everything there is to find, three days at a time
  "second --from=three --until=six"
  "third --from=six --until=nine"
  "fourth --from=nine --until=twelve"
  "fifth --from=twelve"
  "repairs --from=rest --repairs" # everything on Walt's list
  "cabins1 --from=rest --cabins=4 --only=light,tuesday,general,fog,traffic" # every visit, and one more
  "cabins2 --from=rest --cabins=4 --only=balloons,umbrella,echo,snowman"
  "regulars1 --from=rest --regulars --only=breakfast,dog,laundry,luggage"
  "regulars2 --from=rest --regulars --only=phones,opera,tide,train"
  "regulars3 --from=rest --regulars --only=jelly,mountain,gameshow,roller"
  "cats --from=rest --cats" # all five, everywhere they get to, and the one in every dream
  "cans --from=rest --cans" # everything to save up for afterwards, and a month of it
  "house --from=rest --house" # the motel done up every way there is, and three weeks of who's speaking to whom
  "visitors1 --from=rest --visitors --only=pearl,tull,nurse,kettle,duchess,plume" # and who comes because of it
  "visitors2 --from=rest --visitors --only=small,chandelier,nobody,door,number,shadow"
  "nights1 --from=rest --nights --quick --reload" # the four chapters after the end, stopping and starting at every step
  "nights2 --from=rest --nights --watch" # and with everything there is to look at on the way
  "cozy --from=rest --rounds=3 --seed=9 --kind=cozy"
  "odd --from=rest --rounds=3 --seed=16 --kind=odd"
  "rounds1 --from=rest --rounds=5 --seed=4" # every day after the story is different
  "rounds2 --from=rest --rounds=5 --seed=5"
  "mash1 --from=rest --rounds=3 --seed=3 --mash=1" # two dreams in one room
  "mash2 --from=rest --rounds=3 --seed=8 --mash=10"
  "week1 --from=rest --rounds=4 --seed=11" # the end of a week, and a night or two on the bell
  "again1 --again --from=two --until=four" # the second time round, a different mix each
  "again2 --again --from=after --until=six --seed=2"
  "again3 --again --from=seven --until=nine --seed=1"
  "again4 --again --from=ten --until=thirteen --seed=3"
  "again5 --again --from=thirteen --seed=4"
  "motel1 --quick --sandbox=0 --rounds=5" # just the motel, set up one way and another
  "motel2 --quick --sandbox=3 --rounds=3 --seed=3 --rules=swap,boss,tiny"
  "motel3 --quick --sandbox=4 --rounds=4 --seed=4 --rules=night,paper,sheep"
  "motel4 --quick --sandbox=5 --rounds=4 --seed=5 --rules=giant,wind,doors"
  "motel5 --quick --sandbox=5 --rounds=4 --seed=6 --rules=bounce,hurry,dozy"
  "motel6 --quick --sandbox=2 --rounds=4 --seed=7 --rules=quiet,float,any"
  "trouble1 --quick --sandbox=1 --rounds=14 --seed=8 --troubles" # everything that goes wrong, a day each
  "favors --favors --from=rest --rounds=3" # the small stories people in town have of their own
  "days1 --days=6 --seed=7" # the dream of the day, a week of them at a time
  "days2 --days=6 --seed=13"
)
rm -f build/robot-*
if [ -n "${SHARE:-}" ]; then
  mine=()
  for i in "${!parts[@]}"; do [ $((i % ${SHARE#*/})) = "${SHARE%/*}" ] && mine+=("${parts[$i]}"); done
  parts=("${mine[@]}")
fi
for q in "${parts[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
  # shellcheck disable=SC2086
  { part $q && touch "build/robot-${q%% *}.ok"; } &
done
wait
[ "$(ls build/robot-*.ok 2>/dev/null | wc -l)" = "${#parts[@]}" ]
