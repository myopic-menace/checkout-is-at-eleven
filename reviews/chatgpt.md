# Controller-focused gameplay review

Reviewed main at `0909c82b17c7405cbce9a05eaf005f7b94f440a6` (0.9.12; `game/project.godot:5–9`).

**18 findings**, ranked by player impact. This is a static review, not a physical controller or rendered playthrough. I retrieved and hash-checked the full set of 166 source/configuration/test/fixture text files under game/ (35,064 lines), scanned the whole set including the individual dreams/cabins and tests, then followed each reported issue through its originating code and downstream consumer or missing cleanup. Each entry explicitly identifies both checks. Conditional disk failures and visual consequences are reproduction candidates, not claims that I saw them happen. File line numbers refer to the pinned main commit. The only repository change from this review is this Markdown file.

## P1 — Progress, persistence, or mode integrity

### 1. Saving can say it succeeded when promotion of the new save failed
- **Player sees:** Save indication appears. After returning to the title or restarting, the older checkpoint can load instead of the one just saved.
- **Check 1:** `game/state.gd:40–57`: writes and parses .new, then ignores the return codes from both rename_absolute calls at 55–56. Emits kept(true) regardless.
- **Check 2:** `game/state.gd:71–76`: loader prefers the existing primary before .new and .bak. `game/game.gd:61–64,187–189,225–232`: success signal drives the saved indicator; leaving the game calls save without awaiting verified success.
- **Why:** A valid temporary file is not proof it became the authoritative file. If the rename fails and the previous main survives, the loader chooses it.
- **Fix:** Check each filesystem result, preserve at least one verified previous save, verify the promoted file matches the intended data, and only then signal success. On failure keep .new recoverable, display an actionable warning and don't silently quit after an unsuccessful manual save. Regression: inject failed rotation and failed promotion separately, then reopen.

### 2. Rename/copy can damage the source slot or misreport success
- **Player sees:** In Saved games, naming a slot can destroy the latest version if writing is interrupted; making a copy can leave an empty slot while the page proceeds as if successful.
- **Check 1:** `game/slots.gd:57–62`: opens the destination primary directly with WRITE, truncating before writing, and validates via read(i). Lines 19–24 route read through G.saved.
- **Check 2:** `game/state.gd:71–76`: read can report a valid older .new/.bak, not necessarily the newly written primary. `game/slots.gd:145–156,254–262`: copy and name ignore write's boolean; name even plays the success sound.
- **Why:** These UI operations bypass the main save writer; recovery is mistaken for verification of a new write.
- **Fix:** Use one transactional slot writer for gameplay, rename, copy and legacy migration. Read back the exact target and compare bytes/data; leave source untouched when copying. Keep the UI open on failure and explain how to retry. Test disk-full, read-only destination and interruption for both operations.

### 3. Deleting a slot can destroy its promised recoverable copy
- **Player sees:** A deleted slot cannot be recovered from its .gone file if storage runs out during deletion. In the opposite failure case, the confirmation closes despite no deletion.
- **Check 1:** `game/slots.gd:65–74`: the stated design is to retain .gone; away writes it directly, closes it without validation, then removes primary, .new and .bak.
- **Check 2:** `game/slots.gd:159–165`: confirmation doesn't inspect any result; away has no result and silently returns if opening fails. The delete sound and refresh occur unconditionally.
- **Why:** A failed backup write can destroy all known-good copies; the recovery move and deleting the live files are not one verified transaction.
- **Fix:** Write a uniquely named temporary recovery file, flush, validate and promote before removing any live version. Check every remove and show success only after verification. Prefer a recoverable rename where possible. Test with a full disk and an existing .gone.

### 4. Shared records can roll back or be lost after interruption
- **Player sees:** Daily achievements, rewards and shared high scores may vanish after an interruption during a record save, even while the ordinary game slot survives.
- **Check 1:** `game/record.gd:16–31`: _load checks primary and .bak but not .new; save writes .new, closes it without parsing, promotes any existing primary to .bak regardless of validity, then ignores rename results.
- **Check 2:** `game/oneday.gd:223–236` persists the best score, towels and owed tips through Record.save; `game/bell.gd:110–120` likewise persists the shared high score. Neither checks a result.
- **Why:** A crash between the two renames leaves the latest .new ignored. A subsequent write following corruption can replace the healthy backup with a corrupt primary.
- **Fix:** Reuse the verified atomic writer and recovery strategy for this record file; keep the best valid previous copy, inspect .new on recovery, and acknowledge only durable accomplishments. Simulate interruption at each write/rotation boundary.

### 5. A syntactically valid but incomplete save defeats backup recovery
- **Player sees:** Continue can put the player back at an opening state, with missing progress or even an error in saved-game summaries, instead of reverting to a healthy backup.
- **Check 1:** `game/state.gd:60–76`: a JSON dictionary containing step_id is considered a whole save, regardless of type or other important fields. A primary such as {"step_id":null} prevents fallback.
- **Check 2:** `game/state.gd:79–87` wipes in-memory data then silently ignores mismatched fields and returns true. `game/story.gd:124–145` resolves missing/unknown ordinary step IDs to the beginning; `game/game.gd:125–131` assumes flags is a dictionary in the title summary.
- **Why:** File validity is only syntactic rather than schema/checkpoint validity. Defaults are indistinguishable from successful recovery.
- **Fix:** Validate core types and required keys, with explicit migrations for recognized old saves. Fall back to a known-good candidate; do not overwrite a working backup until recovery is verified. Test null step_id, missing flags, wrong flags type, and legitimate legacy fixtures.

### 6. Starting a cabin job can abandon an active night-bell shift
- **Player sees:** While minding the night bell, entering a renovated cabin starts another job; the bell objects/HUD disappear without its normal result and rewards. The original shift's completion awaits a signal that is never emitted along this route.
- **Check 1:** `game/rounds.gd:182–193` deliberately drops busy to zero and awaits bell.start. `game/bell.gd:42–83` sets the active step to night (no live or auto key), starts the timer and awaits _night.over.
- **Check 2:** `game/fixup.gd:124–125` quiet treats that town state as free. `game/fixup.gd:93–95`, `game/cabins.gd:36–54`, `game/story.gd:243–260` and `game/town.gd:340–342` allow use of an available renovated cabin. Then `game/bell.gd:244–248,275–277` cleans and returns on leaving town, but only emits over on the normal time-out.
- **Why:** Two mutually exclusive modes share a permissive availability gate; cleanup removes the mode rather than resolving its await.
- **Fix:** Model the bell as an exclusive timed mode. Gate cabin entrances and other mode-changing interactions while active, give clear feedback, and provide a deliberate end-shift option that resolves/cancels the outstanding await once. Test start shift → approach unlocked cabin → decline/finish → continue.

## P2 — Controller friction, interaction and state

### 7. Noticeboard navigation also moves the player behind the overlay
- **Player sees:** Opening the sandbox noticeboard and navigating its menus with the stick/D-pad can walk the housekeeper away behind the menu. Closing it may reveal a substantially different position.
- **Check 1:** `game/sandbox.gd:223–225,350–365`: the board is a usable object which opens overlays using _over, not await g.play; its use exits straight away. `game/town.gd:352` and `game/game.gd:885–896` return and decrement busy.
- **Check 2:** `game/game.gd:236–239,628–647,734–754`: _over does not set busy and _process polls movement and zoom whenever busy == 0, irrespective of overlays. The input-event guard at 906 doesn't block polled stick input. Compare g.play (466–476), which holds busy until the page closes.
- **Why:** The menu and the world both consume directional controls via different input paths.
- **Fix:** Add a modal input-ownership token or use an awaited page flow. Freeze world movement/zoom and clear movement velocity while a modal is on top. Test nested board pages with stick and D-pad, close and verify player position.

### 8. Rule changes or quitting a challenge can leave movement physics active in another mode
- **Player sees:** In sandbox, disable the wind or floating rule at the noticeboard; the housekeeper can continue drifting or hovering. A timed bounce challenge left via To the title while airborne can also leave a height offset on re-entering a normal game.
- **Check 1:** `game/sandbox.gd:110–138,250–256` changes the rules and sets push/jump only when matching rules are active, with no reset when rules stop. `game/town.gd:416–420` resets scale and boost, not jump or push.
- **Check 2:** `game/oneday.gd:160–180` only clears jump on a subsequent busy tick; `game/game.gd:225–229,242–250` quits the active place without clearing it; `game/story.gd:163–167,316–319` stops ticking; `game/game.gd:298–325,396–408` clears push/steer but not jump, and 710–717 always adds the retained jump to the rendered height.
- **Why:** Transient movement modifiers live on Game rather than a mode-owned state with entry/exit reset.
- **Fix:** Reset jump, push, steer and associated interpolation/timers on every modifier exit, rule change, slot transition and mode exit. Reapply only currently active rules. Test disable float/wind in town and abandon daily bounce midway before loading a different save.

### 9. A remapped Pause button can silently terminate a minigame
- **Player sees:** Bind Pause to the usual Back button, then start the diner rush. Trying to pause can immediately finish the activity and use the day's attempt.
- **Check 1:** `game/controls.gd:9–17,49–57,79–94,124–125`: BACK is a PAGES action; pause is neither PAGES nor BOTH, so _clash returns false. Both mappings can share B. `game/buttons.gd:119–141` applies the binding.
- **Check 2:** `game/works.gd:363–379`: g_back ends the rush and marks the event handled. `game/game.gd:901–905` sees pause only in unhandled input; `game/fixup.gd:261–273` marks last_rush after the result, including zero served.
- **Why:** Back and pause overlap in a context where both have distinct effects, contrary to the remapping assumption.
- **Fix:** Treat pause as incompatible with any action used in an active minigame, or define and enforce a consistent precedence. Preview collisions in Controls; distinguish cancel from finished from skipped so cancel is not a completed attempt. Test the remapped button in every minigame.

### 10. Optional choices force the player to spend tips or take a meal
- **Player sees:** Opening a colour choice for doors/cabins and deciding against it leaves no normal way back. Both pages only offer colours or more colours. Likewise inspecting the diner menu forces a meal selection (and uses the once-a-day choice).
- **Check 1:** `game/fixup.gd:148–175` cycles colour pages until choosing a colour, then deducts tips. `game/town.gd:398–412` offers only food choices, including the second page, then records ate.
- **Check 2:** `game/game.gd:445–459` waits for picked; `game/ui.gd:431–457` handles directional/use inputs but no g_back cancellation in a choice. The general pause menu in `game/game.gd:210–232` doesn't offer cancel for this kind of in-progress dialogue.
- **Why:** The shared choice UI has no optional cancellation mechanism and these transactions provide no explicit Never mind.
- **Fix:** Add a consistent cancel answer or optional back sentinel for nonmandatory questions; handle that sentinel before any deduction, effect, or daily flag. Show a Back hint. Verify A opens choices and B leaves both menus without spending or recording anything.

### 11. A sandbox request can be issued after there are no qualifying jobs left
- **Player sees:** Turn on the optional boss rule after finishing all today's rooms, then ask for a request/open Notes. On a seed choosing a bed task, the request says to make two or three beds even though all today's rooms are already complete.
- **Check 1:** `game/sandbox.gd:95–116` permits changing rules during a day. Lines 298–313 create one request per day; room eligibility checks the length of G.flags.rooms, not unfinished rooms, and several impossible requests fall back to a two-bed request without checking eligibility.
- **Check 2:** `game/rounds.gd:156–158,673–679` retains finished entries with done = true, filters them out for usable rooms, and only increments the room counter upon actual completion. `game/sandbox.gd:316–324,333–336` requires new events for that request.
- **Why:** Dealt jobs are confused with available jobs; first activation can be late.
- **Fix:** Pick from requests feasible from remaining unfinished jobs, outstanding trouble/catchables and available people. If none, offer tomorrow's request or an explicit completed-day state; don't promise impossible progress. Test enable rule after all jobs and on a partly finished day.

### 12. Holding directions doesn't scroll most menus, lists or the name editor
- **Player sees:** Holding D-pad down in Settings, Notes or the calendar advances once instead of continuously; renaming a save can take dozens of individual presses for each letter.
- **Check 1:** `game/mini.gd:237–255` advances one row per input event. Mini._process (49–70) calls step, whose default is pass; Menu does not implement timed repeat. Settings has 15 rows (`game/game.gd:261–280`).
- **Check 2:** `game/bag.gd:74–79,118–124`, `game/slots.gd:237–250` and `game/oneday.gd:315–333` make single increments from events as well. In contrast, `game/game.gd:645–647` continuously polls zoom, and `game/ui.gd:466–473` already implements its own timed dialogue hold.
- **Why:** The discrete menus rely on event frequency rather than a deliberate repeat interval for joypad input.
- **Fix:** Share a directional repeat helper (e.g. immediate action, 350 ms initial delay, 100 ms repeat, reset on release/overlay change); add it to lists, date movement, names and numeric settings. Leave use/back single-shot. Test holding versus tapping both D-pad and stick.

### 13. Cart can visually cut corners or intersect walls after a reposition
- **Player sees:** Tight turns around a solid corner can make the cart cut through the geometry rather than follow the same walkable route. Repositioning the player near an obstruction can place the cart on the other side of it. This is a source-derived geometry risk, not a rendered observation.
- **Check 1:** `game/game.gd:803–819` stores player trail points, then linearly interpolates the cart to the oldest one, checking only the destination floor height, not the swept footprint. `game/game.gd:396–408` places cart behind the player without collision checking.
- **Check 2:** `game/place.gd:663–677` provides incremental collision-tested sliding; `game/game.gd:774–781` uses it for the player but the cart does not. A straight segment between valid points on opposite sides of a corner need not be valid.
- **Why:** Character and cart use different collision guarantees.
- **Fix:** Follow trail segments with a cart-sized swept footprint, choose a reachable starting point on reposition, and gently hide/reposition when no safe trailing spot exists. Regress with deliberate tight turns around a solid wall and loading against an obstruction.

### 14. The fire offers a Sit down prompt in a state where it silently does nothing
- **Player sees:** If a restored fire is present while the current town step is live/automatic, pressing the displayed interaction does nothing (no explanation, no status change).
- **Check 1:** `game/fixup.gd:76–80` always sets use=true and verb Sit down for that prop. `game/story.gd:222–235` treats use=true as usable; `game/game.gd:835–842,909–910` selects and dispatches that interaction.
- **Check 2:** `game/fixup.gd:124–125,227–239,277–288` dispatches the fire as handled, but _fire exits immediately if not quiet. Its other blocked cases do explain why. A concrete later town-state example is the gnome-search live task in `game/trouble.gd:124–131,145–147`.
- **Why:** Eligibility is checked only after selection and this particular guard has no feedback.
- **Fix:** Use one eligibility function for prompt and action. Either hide/disable the prompt until available or explain that the player must finish the active task first, matching the other side activities.

## P3 — Clarity and visual polish

### 15. Enlarged postcards hide the exit hint and ignore the usual close shortcuts
- **Player sees:** Select a postcard to enlarge it. The full-screen view shows only the art; the usual bag and Start buttons do nothing, and there is no visible suggestion that A/B closes it or LB/RB browses.
- **Check 1:** `game/bag.gd:90–104` handles only left/right, shoulder buttons, use and back in big view. The normal bag branch supports bag/pause/back as close.
- **Check 2:** `game/bag.gd:202–211,243–248` draws the ordinary footer before covering it with the full-screen image/veil; it never draws replacement controls. Bag is page_only (18–20); `game/game.gd:210–214,283–292` prevents the pause menu over this busy page.
- **Why:** The enlarged sub-view does not share the page's exit conventions or redraw its help.
- **Fix:** Draw a discreet persistent controls strip over the artwork and make bag/Start/back consistent. A/B remains a working escape; this is not a hard lock.

### 16. The soap collection note sends players looking for something not present in most dreams
- **Player sees:** Notes says “Soaps found, one in every dream: X of 6”, implying every dream has soap. A player can search a dream that contains none.
- **Check 1:** `game/town.gd:224–234` hard-codes that claim, while `game/keeps.gd:88–90` defines six soaps and a separate list of socks.
- **Check 2:** `game/story.gd:76–80` registers 31 dreams; `game/dream.gd:116–124` separates soap from socks, and e.g. `game/dreams/lift.gd:63–65` places a sock, no soap. Some later maps duplicate an earlier soap ID (e.g. garden.gd:58 and opera.gd:65), so even the six distinct types aren't one per map.
- **Why:** The text survived expansion of the dream and collectible system.
- **Fix:** Say “Six kinds of soap to collect: X of 6”; optionally show discovered types and known places without spoilers. Derive the total from Keeps.SOAPS.size().

### 17. Several collectible names overrun the right-hand bag card
- **Player sees:** Select a long-named snow globe in Kept at the 1280×800 logical viewport; the title extends past the intended panel edge, rather than wrapping or fitting. This is a font-width/code measurement, not a screenshot.
- **Check 1:** `game/bag.gd:202,234–242` uses a 1120-pixel panel, right column begins 756 pixels in, and draws a 27px bold unwrapped title. Only 364 pixels remain to the outer edge (336 for the description). `game/mini.gd:83–85` passes width -1 to draw_string.
- **Check 2:** `game/keeps.gd:23,35,39–40` supplies the long names. Measuring the actual `game/fonts/bold.ttf` at 27px, "Snow globe: The Desert Game Show" is approximately 389px wide, and "Snow globe: The Vegetable Garden" about 376px; the outer edge is exceeded by about 25px and 12px respectively before any margin. `game/project.godot:23–27` confirms the baseline viewport.
- **Why:** The description is width constrained but the title is not.
- **Fix:** Wrap title to the right column (prefer two lines without shrinking below a legible font), move the description down based on actual measured height, and test every Keeps name at Deck resolution and with larger words.

### 18. Controller prompts retain the previous controller's button names
- **Player sees:** Switch between, for example, an Xbox controller and a connected PlayStation controller without touching the keyboard; the game continues using the original button names. A label already visible may stay stale even when the controller changes.
- **Check 1:** `game/controls.gd:128–139` only calls _maker when pad is false or _style empty. Once a controller is recognized, a different controller's event leaves _style unchanged. `game/controls.gd:165–173` chooses button labels from _style.
- **Check 2:** `game/game.gd:54` connects input to Controls.note. `game/ui.gd:488–497` refreshes goal and dialogue prompts only on change of pad boolean, not on controller device/style or a remapping.
- **Why:** Device identity and binding revision aren't part of the UI's refresh trigger.
- **Fix:** Track the most recently active device and bindings revision; update the style on meaningful input from a new controller and refresh all prompt strings when either changes. Test Xbox → PlayStation → Nintendo/Deck with no keyboard, and remap a button mid-game.

---

## Suggested regression order

1. Fault-injected persistence: primary/temporary/backup rotation, slot rename/copy/delete and shared records, plus legacy schema migration.
2. Night-bell isolation, sandbox modal ownership, rule changes and cross-mode physics reset.
3. Controller-only pause/back remapping, cancel optional choices, all list repeat behavior, and contextual prompt checks.
4. Cart collision scenarios and 1280×800 UI captures for every collectible title; verify device switch/label refresh.

All proposed fixes should be applied by the development team; this review intentionally changes no game code.
