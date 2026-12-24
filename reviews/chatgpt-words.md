# Checkout Is at Eleven — comedy and player-facing writing pass

**SPOILER WARNING: the review contains lines from the main story and all four Night Off chapters.**

Pinned main: `f49e607f54ce523a9d0f3a07bbb13ece6d34e376`, 0.10.0 (game/game.gd:5). The design review was completed separately before this pass. I rechecked main before starting this pass; it was unchanged. The 215-file text corpus (including game scripts, scenes, docs, changelog, and tests) was retrieved without errors. I systematically scanned 15,891 candidate dialogue/UI/flavor string literals in production GDScript, including the new story, recurring room jobs, cabin visits, guest letters, collectables, facts, menus, mini-games, signs, and controller-facing hints. I read their source context, including the underlying targets and associated response where relevant. I excluded debug-only strings. I did not run a human playthrough of all generated variants, read rasterized sign/art text, listen to audio, or visually measure wrapping on a physical Steam Deck. The source scan is comprehensive for available text, not a claim that every possible assembled line was rendered or hand-read. Existing real-world trivia answers are not independently fact-checked; the factual edits below concern internal consistency or basic arithmetic and copy. No code bug findings; the separate controller report covers those.

## 83 proposed line edits, worst first

Priority: contradictions/typos; then tone that risks undermining the game's warm center; clear instructions; screen-length and voice; finally repeated joke construction. Each is a literal from the pinned code with exact line and decoded current text. Proposed copy is not replacement GDScript syntax. Preserve quotes, capitalization, placeholders and branching/response semantics when implementing. If multiple edits share a line, apply together; do not alter IDs, answer identities, plots, puzzle logic, scoring, or triggers. Some very short goal subtitles grow a few words to be actionable; keep the same field and test font wrap. Keep the deliberately sincere repetitions in the final acts and guest letters unless individually listed. We want the strangeness of objects with manners, people who care, and a housekeeper who quietly gets it done, not a generic stream of punchlines.

### 1. [game/town.gd:231](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/town.gd#L231)

- **Current:** `Soaps found, one in every dream: %d of 6`
- **Problem:** Continuity: Keeps.SOAPS has six types (keeps.gd:93); there are thirty original dreams (story.gd:79–83), with soap placed only in selected dream scripts. The tracker implies thirty.
- **Replacement:** `Souvenir soaps found: %d of 6`

### 2. [game/keeps.gd:7](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/keeps.gd#L7)

- **Current:** `A pine tree. Biscuit has took a swing at it.`
- **Problem:** Grammar: unintentional error in inventory narration, not Biscuit's speech.
- **Replacement:** `A pine tree. Biscuit has taken a swing at it.`

### 3. [game/nights/moon.gd:111](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/moon.gd#L111)

- **Current:** `Two. There have only ever been one.`
- **Problem:** Grammar: singular past participle, in a goal's subtitle.
- **Replacement:** `Two. There's only ever been one.`

### 4. [game/facts.gd:113](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L113)

- **Current:** `It takes about two minutes to make a bed. If you live to eighty, that's five weeks. It's been worth it.`
- **Problem:** Continuity/math: two minutes every day for eighty years is about 40 days, nearly six weeks. Make the assumption explicit without overexplaining.
- **Replacement:** `Two minutes a day making a bed. Live to eighty, that's nearly six weeks. Worth it.`

### 5. [game/facts.gd:19](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L19)

- **Current:** `In 1992 a ship dropped twenty eight thousand bath toys in the Pacific. They're still turning up. They've had a lovely time.`
- **Problem:** Copy edit: compound number needs a hyphen. Retain the existing fact and punchline; fact not independently verified.
- **Replacement:** `In 1992 a ship dropped twenty-eight thousand bath toys in the Pacific. They're still turning up. They've had a lovely time.`

### 6. [game/facts.gd:215](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L215)

- **Current:** `A pear's ripe for eleven minutes. You'll be in the bath.`
- **Problem:** Continuity: both the pear sharing hint (pears.gd:25) and Lou's exchange (pears.gd:139) say ten minutes. Keep those agreed lines and fix the isolated random observation.
- **Replacement:** `A pear's ripe for ten minutes. You'll be in the bath.`

### 7. [game/stories.gd:196](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/stories.gd#L196)

- **Current:** `Dear Motel, Took Dad to see the sea. He went off in the car on the way home. So I carried him in. It's about eleven seconds, from the car to the front door. His eyelids were going like the CLAPPERS. I never said. Burt.`
- **Problem:** Continuity/voice: echo Burt's revised line exactly; keep the eleven seconds and tenderness.
- **Replacement:** `Dear Motel, Took Dad to see the sea. He fell asleep in the car. I carried him in, about eleven seconds to the door. Eyelids going a MILE A MINUTE. I never said. Burt.`

### 8. [game/patter.gd:7](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/patter.gd#L7)

- **Current:** `I've alphabetised the keys. They've all got numbers on. It was a long night.`
- **Problem:** Copy edit: the rest of the game generally uses American spelling; this is a stray UK form in Otis's voice.
- **Replacement:** `I've alphabetized the keys. They've all got numbers on. It was a long night.`

### 9. [game/dreams/breakfast.gd:74](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/breakfast.gd#L74)

- **Current:** `He's got crumbs in that beard from 2009. The vacuum's asking for a raise.`
- **Problem:** Tone: the very first guest has a sincere story; the joke shouldn't make his appearance disgusting. Keep the tool reaction harmless and specific.
- **Replacement:** `His beard flutters like a truck-stop flag. The vacuum salutes.`

### 10. [game/dreams/cake.gd:167](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/cake.gd#L167)

- **Current:** `"She's just asked if you're still hard."`
- **Problem:** Tone: an accidental sexual double meaning undermines the shy couple's scene. Preserve the bride asking about him and the next response.
- **Replacement:** `"She's just asked how you're holding up."`

### 11. [game/dreams/weather.gd:132](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/weather.gd#L132)

- **Current:** `"He's not fussy. Look at his shorts."`
- **Problem:** Tone: reassurance can come from the guest's lack of fussiness without a jab at his clothing/body. Paired response below.
- **Replacement:** `"He's happy with a cloud any size."`

### 12. [game/dreams/weather.gd:133](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/weather.gd#L133)

- **Current:** `...Those are very big shorts for somebody who's not fussy.`
- **Problem:** Tone: paired response to the revised answer; makes the cloud's relief the joke, not a person's size.
- **Replacement:** `...Any size? Even the little kind?`

### 13. [game/fixup.gd:310](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/fixup.gd#L310)

- **Current:** `It's delicious. You can see your own bones, a bit. They look happy.`
- **Problem:** Tone: the special menu item can be delightfully luminous without body horror.
- **Replacement:** `It's delicious. You can read a menu by your own glow.`

### 14. [game/keeps.gd:81](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/keeps.gd#L81)

- **Current:** `Do not eat. (There's a bite out of it.)`
- **Problem:** Tone: the collectible can be funny without the recurring eating-soap gag.
- **Replacement:** `Do not eat. (It smells VERY convincing.)`

### 15. [game/rounds.gd:69](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/rounds.gd#L69)

- **Current:** `It tastes of Tuesday.`
- **Problem:** Tone: cleaning-product suds should not imply tasting them; preserve Tuesday as absurd sensory detail.
- **Replacement:** `It bubbles like Tuesday.`

### 16. [game/more.gd:15](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/more.gd#L15)

- **Current:** `I'm telling it as a story. If they come on in the wrong order, it's a different story, and somebody dies.`
- **Problem:** Tone: an order puzzle does not need a threat of death; keep narrative stakes wonderfully tiny.
- **Replacement:** `I'm telling it as a story. In the wrong order, the ending happens in the middle. Nobody knows when to clap.`

### 17. [game/patter.gd:57](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/patter.gd#L57)

- **Current:** `Eleven days, in 1964. Then he slept for fourteen hours and got up for a wee.`
- **Problem:** Tone: skip the bathroom punchline on otherwise warm trivia. Keep date, reported sleep length and answer unchanged.
- **Replacement:** `Eleven days, in 1964. Then he slept for fourteen hours. Proper checkout.`

### 18. [game/stories.gd:36](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/stories.gd#L36)

- **Current:** `It's a very old ball. It's mostly spit and kindness.`
- **Problem:** Tone: Biscuit's beloved ball doesn't need a bodily-fluid gag to make it well loved.
- **Replacement:** `It's a very old ball. All kindness, very little bounce.`

### 19. [game/after.gd:12](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/after.gd#L12)

- **Current:** `Two plates went back up the hill, licked. I've not said whose hill.`
- **Problem:** Tone: Mae's post-story callback is warmer if the clean plates communicate appreciation, not lick imagery.
- **Replacement:** `Two plates went back up the hill, polished clean. I've not said whose hill.`

### 20. [game/dreams/choir.gd:75](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/choir.gd#L75)

- **Current:** `Only they can't hear me! I said, "One, two, three," ever so nicely. It's snow. They've got it packed in both sides. My brother was the same, but with him it was chips.`
- **Problem:** Tone/readability: preserve Mavis's exasperation without implying food in someone's ears; give the obstacle and a comic count-in.
- **Replacement:** `They can't hear me! Snow in both ears. I counted them in three times. Only the foothills came in.`

### 21. [game/dreams/mountain.gd:71](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/mountain.gd#L71)

- **Current:** `Now I'm going to smell like a wet dog. Thanks.`
- **Problem:** Tone: the Left Mitten has a specific identity; use a joke about wool drying, rather than disparaging dogs.
- **Replacement:** `I'm going to spend the afternoon on a radiator. Thanks.`

### 22. [game/facts.gd:74](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L74)

- **Current:** `Whites, colors, and things you'd rather not ask about. Three piles.`
- **Problem:** Tone: household sorting observation gets funnier if the third category is an absurdly real laundry problem.
- **Replacement:** `Whites, colors, and one mystery sock. Three piles.`

### 23. [game/facts.gd:43](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L43)

- **Current:** `You've got to wait an hour after eating. The pool's just eaten.`
- **Problem:** Clarity: this reads like actual swimming advice. The magical pool can have a lunch rule of its own, without implying a real-world rule.
- **Replacement:** `POOL CLOSED FOR LUNCH. The pool's having lunch.`

### 24. [game/game.gd:757](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/game.gd#L757)

- **Current:** `The yellow arrow is where you're wanted`
- **Problem:** Clarity: explain what the arrow indicates, rather than an abstract phrase.
- **Replacement:** `Follow the yellow arrow to your current job.`

### 25. [game/game.gd:758](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/game.gd#L758)

- **Current:** `{tool} uses what's in your hand, bottom right`
- **Problem:** Clarity: the bottom-right element indicates the selected tool; an instruction should name the action.
- **Replacement:** `{tool} uses your selected tool (bottom right)`

### 26. [game/game.gd:758](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/game.gd#L758)

- **Current:** `{prev} and {next} swap what's in your hand`
- **Problem:** Clarity: distinguishes the tool switch from picking up a physical inventory object.
- **Replacement:** `{prev} and {next} switch tools`

### 27. [game/game.gd:758](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/game.gd#L758)

- **Current:** `{map} for the map. It's quicker from there`
- **Problem:** Clarity: the map supports quick travel in town when allowed; don't promise that everywhere.
- **Replacement:** `{map} for the map. Town shortcuts are on it.`

### 28. [game/days.gd:24](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L24)

- **Current:** `They'll all know. That's the trouble.`
- **Problem:** Clarity: the player needs the three actual conversation targets; the comic disagreement is established by their dialogue.
- **Replacement:** `Bev, Gil and Dr. Lindqvist. They all know.`

### 29. [game/days.gd:43](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L43)

- **Current:** `Follow the humming`
- **Problem:** Clarity: the goal names an auditory cue only. Give the door as the destination for players with sound off.
- **Replacement:** `Follow the humming to Room 11`

### 30. [game/days.gd:54](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L54)

- **Current:** `Find out what's going round`
- **Problem:** Clarity: say who to ask, not an opaque problem.
- **Replacement:** `Ask Bev, Lou and Pim about the yawning`

### 31. [game/days.gd:55](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L55)

- **Current:** `She's gone out to look at the edge.`
- **Problem:** Clarity: specify the town overlook, not the edge of the screen.
- **Replacement:** `She's at the overlook, by the edge of town.`

### 32. [game/week.gd:25](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/week.gd#L25)

- **Current:** `Something's come through the mail slot. It's brought the mail slot with it.`
- **Problem:** Clarity: keep the memorable joke but name the location of Otis, especially after the town chase.
- **Replacement:** `Otis is at the desk. The mail brought the mail slot.`

### 33. [game/later.gd:40](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/later.gd#L40)

- **Current:** `Put your ear on. Count.`
- **Problem:** Clarity: specify what to count at each of the three listening boxes, per the subsequent sound clue.
- **Replacement:** `Listen at each box. Count the beats.`

### 34. [game/staff.gd:44](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/staff.gd#L44)

- **Current:** `It's got to be woken up gently. In time, if you can.`
- **Problem:** Clarity: this is a timed moving-light stamping task, not an instruction to use a clock or a wake-up tool.
- **Replacement:** `Follow the light. Stamp in time if you can.`

### 35. [game/dreams/breakfast.gd:19](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/breakfast.gd#L19)

- **Current:** `The bacon would reach, if it weren't so curly.`
- **Problem:** Clarity: teach the iron's environmental use in the first dream rather than rely only on trial and error.
- **Replacement:** `Iron the bacon flat to make a bridge.`

### 36. [game/dreams/breakfast.gd:20](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/breakfast.gd#L20)

- **Current:** `It's hiding the pancakes.`
- **Problem:** Clarity: follow the first tool tutorial with a direct reminder of what clears steam.
- **Replacement:** `Vacuum the steam off the pancakes.`

### 37. [game/dreams/breakfast.gd:23](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/breakfast.gd#L23)

- **Current:** `There's only one bell that kitchen listens to.`
- **Problem:** Clarity: the player is ringing the bell, not literally sending an object off.
- **Replacement:** `Ring the kitchen bell to stop the breakfasts.`

### 38. [game/dreams/laundry.gd:24](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/laundry.gd#L24)

- **Current:** `It shrank.`
- **Problem:** Clarity: objective with no named tool; fit the material punchline into the hint.
- **Replacement:** `Iron it. It shrank.`

### 39. [game/dreams/quarry.gd:21](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/quarry.gd#L21)

- **Current:** `It's a quiet quarry. It's meant to be.`
- **Problem:** Clarity: the squeaks are wheels and the solution is spray; the line is otherwise only flavor.
- **Replacement:** `Spray the squeaky wheels. Quiet quarry, please.`

### 40. [game/dreams/quarry.gd:23](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/quarry.gd#L23)

- **Current:** `Seven of the best white. One on top of the other. Quietly.`
- **Problem:** Clarity: tell the player what the seven things are before the crane mini.
- **Replacement:** `Stack seven white pillows. Quietly.`

### 41. [game/dreams/clock.gd:31](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/clock.gd#L31)

- **Current:** `See to the middle`
- **Problem:** Clarity: explicitly identify the clock hub, not the middle of the lake generally.
- **Replacement:** `Quiet the clock's squeaky hub`

### 42. [game/dreams/clock.gd:31](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/clock.gd#L31)

- **Current:** `Row up to it. Something for a squeak, Walt says.`
- **Problem:** Clarity: this is spray bottle use while rowing. The subtitle fits the action.
- **Replacement:** `Row to the hub. Use the spray bottle.`

### 43. [game/dreams/garden.gd:26](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/garden.gd#L26)

- **Current:** `Everybody's to come. Bring a chair.`
- **Problem:** Clarity: no chair is collected by this step; the invitation is not an item request.
- **Replacement:** `Knock at all five doors. Invite them in.`

### 44. [game/dreams/balloon.gd:26](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/balloon.gd#L26)

- **Current:** `See about the big gray one`
- **Problem:** Clarity: the target is the stationary gray balloon; the goal should name the actual thing to inspect.
- **Replacement:** `Read the big gray balloon`

### 45. [game/dreams/bag.gd:22](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/bag.gd#L22)

- **Current:** `Do up the lining`
- **Problem:** Clarity: the target is a rip; the verb is ‘Pin it up’. Use action-first language.
- **Replacement:** `Pin up the torn lining`

### 46. [game/dreams/bag.gd:24](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/bag.gd#L24)

- **Current:** `Do it up`
- **Problem:** Clarity: the live goal is riding along the zipper, not a use-tool action.
- **Replacement:** `Ride the zipper down`

### 47. [game/dreams/beacon.gd:28](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/beacon.gd#L28)

- **Current:** `The light looks where you walk. Stand so that it's on them, and hold it there.`
- **Problem:** Clarity: name the movement and pause sequence, which is crucial for a controller player.
- **Replacement:** `Move to aim the beam. Hold it on each bus.`

### 48. [game/dreams/lift.gd:25](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/lift.gd#L25)

- **Current:** `All the floors are ringing. Nell's only got the two ears.`
- **Problem:** Clarity: a useful instruction specifies the switchboard action, not just the premise.
- **Replacement:** `Connect callers to their floors. Nell's only got two ears.`

### 49. [game/cabins/fog.gd:27](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/fog.gd#L27)

- **Current:** `Teach them something better`
- **Problem:** Clarity: the instrument at horn1 begins the tune activity; name it.
- **Replacement:** `Lead the horns in a tune`

### 50. [game/cabins/fog.gd:30](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/fog.gd#L30)

- **Current:** `One to each door along the front.`
- **Problem:** Clarity: this goal is delivering to the doors, not finding objects. Specify the number from house0–2.
- **Replacement:** `Knock at all three front doors.`

### 51. [game/cabins/general.gd:27](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/general.gd#L27)

- **Current:** `Get to the front`
- **Problem:** Clarity: the interactable is the next man in the line, not just walking to the front.
- **Replacement:** `Talk to The Next Man in line`

### 52. [game/cabins/balloons.gd:34](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/balloons.gd#L34)

- **Current:** `Go with her to tell him`
- **Problem:** Clarity: make the conversation destination explicit rather than ambiguous pronouns.
- **Replacement:** `Go with Wren to tell Dad`

### 53. [game/cabins/umbrella.gd:26](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/umbrella.gd#L26)

- **Current:** `See who's come for it`
- **Problem:** Clarity: the task is three conversations, not picking up something.
- **Replacement:** `Ask who owns The Umbrella`

### 54. [game/nights/you.gd:52](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/you.gd#L52)

- **Current:** `There's bound to be something.`
- **Problem:** Clarity: the three named targets are essential while the joke is delivered in conversations.
- **Replacement:** `Ask Bev, Walt and Doris for work.`

### 55. [game/nights/you.gd:144](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/you.gd#L144)

- **Current:** `There's always something to do.`
- **Problem:** Clarity: the target is The List, a character; preserve the emotional premise.
- **Replacement:** `Talk to The List. It never runs out.`

### 56. [game/nights/moon.gd:39](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/moon.gd#L39)

- **Current:** `They'd need to be up late, and visible from France.`
- **Problem:** Clarity: humor in a subtitle replaces the names of the three people the player must ask.
- **Replacement:** `Ask Otis, the doctor and Lou. Visible from France?`

### 57. [game/nights/winter.gd:39](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/winter.gd#L39)

- **Current:** `There must be somebody.`
- **Problem:** Clarity: supply the three required people, rather than an open-ended search.
- **Replacement:** `Ask Bev, June and Kit.`

### 58. [game/rounds.gd:339](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/rounds.gd#L339)

- **Current:** `Four of them are fine.`
- **Problem:** Clarity: the player must select one outlier, not clean all of them.
- **Replacement:** `Pick the odd one out of five.`

### 59. [game/more.gd:38](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/more.gd#L38)

- **Current:** `It's hide and seek. Nobody asked you. You're it.`
- **Problem:** Clarity and tone: give the mechanic rather than a complaint about the assignment.
- **Replacement:** `Hide and seek. Follow the giggling.`

### 60. [game/nights.gd:209](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights.gd#L209)

- **Current:** `Have you got it in you? It'll take the rest of the day.`
- **Problem:** Clarity: distinguish an epilogue story day from an ordinary shift and remove pressure from declining.
- **Replacement:** `A special stay. It'll take the rest of today. Ready?`

### 61. [game/week.gd:26](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/week.gd#L26)

- **Current:** `A big one. You'd better ask the pool.`
- **Problem:** Clarity: the interactable is the pool, not a person; keep its absurd generosity.
- **Replacement:** `Fill the big glass at the pool.`

### 62. [game/fixup.gd:209](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/fixup.gd#L209)

- **Current:** `Ring that bell on the counter if you want to help with the rush. Once a day. Pies up top, coffee on the right, eggs at the bottom, toast on the left. Don't think. If you think, you're lost.`
- **Problem:** Readability: practical instruction is dense; preserve where, frequency and four directional controls. Remove the discouraging 'you're lost'.
- **Replacement:** `Ring the counter bell once a day. Pies up, coffee right, eggs down, toast left. Go on, hon.`

### 63. [game/days.gd:125](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L125)

- **Current:** `Guests come here to dream. We advertise it. Trouble is, a really good one doesn't fit in a head. It gets out. By morning it's all over the room.`
- **Problem:** Readability: Pim has just explained the premise; Maureen should sound like a practical manager, not repeat the same exposition.
- **Replacement:** `We advertise dreams. A good one won't fit in a head. By morning it's all over the room.`

### 64. [game/days.gd:212](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L212)

- **Current:** `One thing. I counted the stars over this valley last night, from the lot. There are eleven missing, low down, behind the mesas. As if something were in front of them. Good morning!`
- **Problem:** Readability: clue buried in a long aside. Keep location, time and exact number.
- **Replacement:** `Last night, from the lot, I counted eleven stars missing low behind the mesas. As if something were in front of them. Good morning!`

### 65. [game/dreams/exam.gd:115](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/exam.gd#L115)

- **Current:** `(from under a desk) There is a FOURTH question. Nobody has seen it. It is on the front desk, face down. If I could only read it, I could prepare. For perhaps another thirty years.`
- **Problem:** Readability: preserve the face-down paper and joke about another thirty years; simplify the instruction.
- **Replacement:** `(under a desk) A FOURTH question. Face down on the front desk. If I read it, I could prepare. For another thirty years, perhaps.`

### 66. [game/dreams/exam.gd:165](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/exam.gd#L165)

- **Current:** `I have eleven thousand nights on paper. I have forty pages of whether it is in COLOR. And every person I have ever met, I have asked them, "And how did you sleep?" And I have written down the NUMBER.`
- **Problem:** Readability and voice: maintain the data, color and number exchange, keep the research cadence.
- **Replacement:** `Eleven thousand nights on paper. Forty pages on COLOR. Everyone I meet: 'And how did you sleep?' Then I write down the NUMBER.`

### 67. [game/dreams/museum.gd:111](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/dreams/museum.gd#L111)

- **Current:** `THE spoon. Everybody's got the good silver somewhere, and there's a museum for that. But there's one spoon in the drawer that you always go for. You don't even know that you do it. And nobody's ever put up a PLAQUE.`
- **Problem:** Readability: keep the contrast between grand museum and favorite ordinary spoon, with one concrete example.
- **Replacement:** `THE spoon. There's a museum for the good silver. But your hand always goes to one spoon in the drawer. Nobody's ever given THAT one a plaque.`

### 68. [game/cabins/traffic.gd:233](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/traffic.gd#L233)

- **Current:** `There was somebody stood at the crossing up on the north road. Ever so tall. No cars, nothing for miles. He'd been waiting there since Sunday for the man to go green. There isn't a man! It's a CATTLE GRID! I went up and did it for him.`
- **Problem:** Readability and US phrasing: keep the week-long wait, empty road and cattle-guard punchline, not the redundant setup.
- **Replacement:** `Someone stood at the north road crossing. Tall. No cars for miles. Waiting since Sunday for the WALK sign. There isn't one. It's a CATTLE GUARD! I went up and helped.`

### 69. [game/cabins/snowman.gd:169](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/snowman.gd#L169)

- **Current:** `I had my hand shaken this morning. By somebody big. I was looking at the ice machine, and this great soft hand came down round the end of the building, and it shook mine, ever so gently, with one finger. I looked round and there was only a hill.`
- **Problem:** Readability: keep the ice machine, scale, one-finger handshake and hill reveal. That is the whole scene.
- **Replacement:** `At the ice machine this morning, a great soft hand came around the building and shook mine, ever so gently, with one finger. I looked around. Just a hill.`

### 70. [game/cabins/fog.gd:182](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/fog.gd#L182)

- **Current:** `I went round somebody on the way here. It took me nearly all night. I thought it was a hill. It said "oh, that's nice and cool, thank you". So polite. Going your way, I think.`
- **Problem:** Readability: preserve the hill mistake and unexpected gratitude, with shorter phrasing.
- **Replacement:** `I went around somebody last night. Took hours. Thought it was a hill. 'Oh, that's nice and cool, thank you,' it said. Polite. Going your way, I think.`

### 71. [game/cabins/umbrella.gd:169](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/cabins/umbrella.gd#L169)

- **Current:** `It rained a bit on the north road. There was somebody sat out in it. A big somebody. There was a whole family of rabbits keeping dry under his knee. He'd not moved all night, so as not to wake them. I thought, oh, he's one of US.`
- **Problem:** Readability: keep the image and the recognition, not the multiple introductions.
- **Replacement:** `A big somebody sat in the rain on the north road. Rabbits kept dry under his knee. He hadn't moved all night, so as not to wake them. One of US.`

### 72. [game/finale.gd:194](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/finale.gd#L194)

- **Current:** `She's in 12. And somebody's found Cal. He's been in that chair since June. They've put him in 10. He said, "Ooh, thanks", and he didn't open an eye. I'd go and see him. He always seems like a person who'd know about beds.`
- **Problem:** Readability: two important room assignments are embedded in a long Cal anecdote. Keep the joke and both destinations.
- **Replacement:** `She's in 12. They found Cal in that chair he's had since June and put him in 10. 'Ooh, thanks,' eyes shut. He'd know about beds.`

### 73. [game/nights/you.gd:340](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/nights/you.gd#L340)

- **Current:** `It goes on down the page, and on to another page, and then somebody's had to staple a menu to it. Every night. There isn't a gap. Mae. Lou. Kit. Dr. Lindqvist ("Subject smiled. Cause unknown."). Harlan did one on his way through to Omaha. June did the ninth.`
- **Problem:** Readability: longest single passage among the late chapter notes; preserve names, quote, city, ninth, and stapled menu image.
- **Replacement:** `Page after page, then a stapled-on menu. Every night. Mae, Lou, Kit. Dr. Lindqvist: "Subject smiled. Cause unknown." Harlan on his way to Omaha. June did the ninth.`

### 74. [game/days.gd:166](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L166)

- **Current:** `Ah, the staff! I am measuring. Eleven years I am measuring. Nobody in this town will tell me the same reason twice.`
- **Problem:** Voice: the doctor is a careful scientist; don't turn her into a foreign-accent caricature with repeated atypical grammar.
- **Replacement:** `Ah, the staff! Eleven years of measurements. Nobody here will give me the same reason twice.`

### 75. [game/days.gd:167](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/days.gd#L167)

- **Current:** `I have only this. When one person here falls asleep, the next one falls asleep faster. As with yawning. You understand? It is CATCHING.`
- **Problem:** Voice/readability: her scientific conclusion should be crisp; drop the unnecessary 'You understand?' without removing the clue.
- **Replacement:** `One person falls asleep. The next falls asleep faster. Like yawning. It's CATCHING.`

### 76. [game/stories.gd:97](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/stories.gd#L97)

- **Current:** `Dear Motel, A gentleman called the phone booth when I was in it. Reverse charges, from the road. He asked if I knew the way to Yawning Gap, and would he be too late. I said it was never too late, I had it on good authority. We talked about his feet. Theo and Danny.`
- **Problem:** Voice/readability: Theo's phone vocabulary lands better in US English; preserve the collect call, reassurance and feet.
- **Replacement:** `Dear Motel, A gentleman called the phone booth collect, from the road. Asked the way to Yawning Gap, and if he was too late. I said it was never too late. We talked about his feet. Theo and Danny.`

### 77. [game/week.gd:270](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/week.gd#L270)

- **Current:** `I called my dad. He's eighty-eight. I said, did you know? When I was asleep in the car? He said, "Son, you weighed a ton and your eyelids were going like the clappers."`
- **Problem:** Voice/readability: Burt's dad sounds like the locale and the recurring eye movement is the joke, not a British idiom. Match later letter.
- **Replacement:** `I called Dad. He's eighty-eight. 'Did you know, when I slept in the car?' He said, 'Son, you weighed a ton. Your eyelids were going a mile a minute.'`

### 78. [game/facts.gd:237](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L237)

- **Current:** `The ice machine makes four hundred pounds a day. Nobody's ever asked it why.`
- **Problem:** Repetition: several lore barks end with 'nobody's ever' or 'nobody's asked'; give the ice machine a specific personality rather than another identical cadence.
- **Replacement:** `The ice machine makes four hundred pounds a day. It calls that a quiet shift.`

### 79. [game/facts.gd:228](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L228)

- **Current:** `Nobody's ever stood a lamppost in the right place first time. They move it when you've gone.`
- **Problem:** Repetition: vary the same nobody-ever formula without changing lore.
- **Replacement:** `I've got a theory about lampposts. They move one inch each time you look away.`

### 80. [game/facts.gd:228](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/facts.gd#L228)

- **Current:** `Nobody's ever seen a pillow get tired. They only go flat when you're not looking.`
- **Problem:** Repetition: another rhetorical nobody-ever line close to lamppost line; give the pillow a household-specific bureaucratic excuse.
- **Replacement:** `When pillows go flat, I think they've clocked out.`

### 81. [game/rounds.gd:53](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/rounds.gd#L53)

- **Current:** `The moths have formed a line. I don't know what for.`
- **Problem:** Repetition: 'I don't know what for' appears in many voices. Otis's night desk etiquette gives the absurdity an identity.
- **Replacement:** `The moths have formed a line. I gave them a check-in time.`

### 82. [game/tempers.gd:23](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/tempers.gd#L23)

- **Current:** `{b} said "good morning, Nell". I said "which floor?" I don't know WHY.`
- **Problem:** Voice: Nell's literal switchboard speech can be funny with an actual floor number rather than generic confusion; keep the existing substitution.
- **Replacement:** `{b} said "good morning, Nell". I said "third floor, dear." Habit.`

### 83. [game/tempers.gd:158](https://github.com/myopic-menace/checkout-is-at-eleven/blob/f49e607f54ce523a9d0f3a07bbb13ece6d34e376/game/tempers.gd#L158)

- **Current:** `I sat DOWN, hon. At {b}'s table. I don't sit. I've got a stool behind there I've never used.`
- **Problem:** Voice/readability: Bev's small triumph is sitting with the other person; tighten repetition and retain the stool and substitution.
- **Replacement:** `I sat DOWN, hon. At {b}'s table. That stool behind the counter finally got a rival.`

## Ten running jokes that deserve one more payoff

Use the proposed line only once in the named already-unlocked context; these are not new quests, mechanics or changes to the ending.

1. **The cart's squeak is a language** — Existing source: game/days.gd:136–140; game/dreams/breakfast.gd:108–111; game/facts.gd:233,236. After a successful routine checkout, one new cart inspect line: You: “You did well.” Cart: “(one very small squeak)” You: “I know. ME TOO.” A tiny reward for the player, rather than another speech.

2. **Otis's endless coffee** — Existing source: game/days.gd:170–172; game/patter.gd:7; game/after.gd:8. After Otis's already-written change of shift, an optional desk exchange: “I ordered one fresh. The old one wrote me a lovely reference.” He puts the new mug down untouched for a moment. No new drink or task.

3. **Pim's news desk versus the uncooperative goose** — Existing source: game/facts.gd:192–193; game/patter.gd:75; game/after.gd:21. One headline in the existing news rotation: GOOSE DECLINES INTERVIEW. Under it: 'Our reporter thanks him for the very clear mug shot.' A brief newsroom joke, not a mystery to solve.

4. **The Squirrel must win, except when companionship matters** — Existing source: game/dreams/good_boy.gd:126–163; game/rounds.gd:343–344,635–640. One optional bark at the end of a later race: “I came in second. I wrote it on the flag. It looks surprisingly nice there.” Keep the competitive voice, and don't add another reward.

5. **June marks everything out of eleven** — Existing source: game/week.gd:278; game/keeps.gd:24; game/facts.gd:64. One poolside small-talk line: June: “I gave the water eleven. Then I sat down without getting in. I gave myself an eleven as well.” The point is the change in her standards, not another rating challenge.

6. **Dad's thermostat is sacred** — Existing source: game/cabins/balloons.gd:29,88,297,335,408; game/facts.gd:49. At an already-unlocked cabin visit, one optional comment: “68. I wrote it on a sticky note. Then I laminated the sticky note. That seemed like the economical thing to do.” No new thermostat rule.

7. **Walt gives mundane repairs formal dignity** — Existing source: game/fixup.gd:9–22; game/after.gd:11. After the sign repair, one optional Walt bark: “Tightened the last screw. The sign said thank you. I wrote it down under Labor.” Don't attach another upgrade.

8. **Ash requires witnesses to affection** — Existing source: game/cats.gd:30,37; game/cats.gd:39–41. On a later pet interaction after another cat has been petted: “Ash has washed the exact place you put your hand on the other cat. That's ours now, apparently.” Use once, and let the cats' behavior rather than exposition carry the personality.

9. **Nell makes switchboard etiquette cosmic** — Existing source: game/dreams/phones.gd:104,144; game/dreams/lift.gd:192–201; game/after.gd:10. One later desk/telephone conversation: “Somebody rang the wrong number, dear. I offered to put them through to the right one. They said they'd rather stop here.” Warm rather than making the caller incompetent.

10. **Ordinary things deserve extraordinary labels** — Existing source: game/dreams/museum.gd:111–112; game/finale.gd:142; game/facts.gd:71. In the existing souvenir context after the museum visit, Kit: “I labeled that empty hook. ‘COAT, ABSENT. PERSON EXPECTED BACK.’ It's been our most popular exhibit all morning.” No new exhibit asset required, just a line.

## Apply and check

Run the existing words/looks, robot and controller checks after applying selected edits; at 1280×800 with normal and the largest text setting, spot-check the first dream tutorials, the new Night Off goals, the order-of-four job, cabinet/cabin tasks, the longest chosen dialogue, goal/notes rows with placeholders, and choice responses (especially the paired cloud replacement). Do not edit the source while applying this report alone; it contains recommendations only. Jokes relying on a deliberate unusual perspective, such as the clock and repeated eleven motif, should stay unless the contradiction or wording is demonstrably confusing. Keep the voiced character distinctions: Pim reports, Otis defers, Maureen reassures, Bev feeds, Nell connects, Walt repairs and the housekeeper sees the kindness in ordinary things.
