# Checkout Is at Eleven

Housekeeping at a roadside motel in Yawning Gap, a small town a long way from anywhere, where everybody who sleeps has vivid dreams. Every room has a different guest's dream in it, and the dreams don't always leave when the guests do. Somebody has to clean that up.

**[Download it for the Steam Deck and Linux](../../releases/latest)**, unzip it, and double-click `install-checkout-is-at-eleven.sh`.

## Building it

It's made with [Godot 4.8](https://godotengine.org). Everything in the world is drawn by code; the paintings, the typefaces, the music and the sounds are the only files. Eight of the sounds are recordings (`art/sounds`).

| | |
|---|---|
| `game/` | the game. `story.gd` runs the steps, `days.gd`, `week.gd` and `dreams/` hold them, `rounds.gd` makes up the days after the story, `town.gd` is Yawning Gap |
| `game/tests/` | `robot.gd` plays it from start to end, `hands` tries every menu with a pretend controller, `saves.gd` spoils saved games, `apart` looks for things standing in one another |
| `art/src/` | what made the paintings ready and wrote the music |
| `tools/package.sh` | builds the zip |
| `tools/play_through.sh` | sets the robot going |

The story is in the source, so reading it will spoil it.

## Thanks

Paintings by ChatGPT. Typefaces: Barlow, VT323, Kalam, Bowlby One and Yellowtail, all under open licences (`game/fonts/OFL.txt`).
