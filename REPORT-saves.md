SPOILERS

# Save and interruption review
Pinned main commit: `1b1f31b4f398f60c383b804fd983f60c618dfcbf`

Source review only. No running game or modified game source. Final report.

## 1. A cabin visit interrupts a floating-guest job and leaves the weights missing
**STUCK (this attempt; leaving and restarting the job is a workaround) · READ · High.** Verify with an unlocked cabin and the floater doorstep surprise.
- Files: game/fixup.gd:124–125; game/cabins.gd:41–55,61–78,91–110; game/doorstep.gd:223–227,244,255–280,591–614; game/rounds.gd:300–310; game/story.gd:195–209,261–267.
- Reproduce: In Just the Motel (or post-story), repair a cabin. Accept the doorstep job where a guest floats at the gutter and you must find three heavy objects. Before tying all three, enter an available cabin, finish its stay, return to the town job.
- The job should resume with its guest and remaining objects, or explicitly cancel. Instead the original o_0 step is restored but its start cannot put the weights back. Doorstep.tick calls clean() when G.place != "town" (257–258); clean removes the o_heav objects and sets _k = "" (273–280). Cabins records back: G.step_id (47), only clears v_/r_ steps (62), and restores s.n from q.back (101), then calls begin_step (110). _node requires _k != "" (244); _aloft immediately returns if that lookup is null (591–593). The three required IDs are fixed in the step at 224. No weights remain to interact with.
- Checked safeguards: Fixup.quiet excludes live/auto steps and bell but this is an ordinary interactive step, so an unlocked available cabin is allowed; Story.usable accepts its use flag. The game reconstructs the current step but does not reconstruct Doorstep._k. Leaving the job via pause or bed returns to rest and can allow a fresh knock (Rounds.leave_off). It does not repair the interrupted attempt.
- **Code evidence:**
  - `game/doorstep.gd:257–259`

    ```gdscript
    257 	if not s.now.get("id", "").begins_with("o_") or G.place != "town":
    258 		if g.busy == 0 or G.place != "town": clean()
    259 		return
    ```
  - `game/doorstep.gd:273–280`

    ```gdscript
    273 		for id: String in p.things.keys(): if id.left(6) in ["o_twin", "o_note", "o_heav"]: p.remove(id)
    274 		for q: Dictionary in G.flags.get("rooms", []):
    275 			if int(q.room) == _room: p.drop(s.dreams[q.key].own)
    276 		s.town._part = ""
    277 	for n: Variant in _nodes: if is_instance_valid(n): n.queue_free()
    278 	_nodes = []
    279 	_cord = null
    280 	_k = ""
    ```
  - `game/doorstep.gd:591–594`

    ```gdscript
    591 func _aloft() -> void:
    592 	var n := _node()
    593 	if n == null: return
    594 	n.position.y = 3.9
    ```
  - `game/cabins.gd:100–110`

    ```gdscript
    100 	clear_steps()
    101 	s.n = s.index.get(q.back, s.index["rest"])
    102 	s.now = s.steps[s.n]
    103 	G.step_id = s.now.id
    104 	G.hour = float(q.hour)
    105 	await g.go("town", q.door, 20.0)
    106 	settle()
    107 	await g.talk(d.bye())
    108 	g.tip([6.0, 7.5, 11.0, 5.0][d.ch] + int(q.seed) % 5 * 0.5)
    109 	if d.ch == 2: g.postcard()
    110 	await s.begin_step()
    ```

## 2. A saved morning can still be the previous chapter's bedtime
**LOST · READ · High.** Verify by comparing the day counter and today's assignments across a forced stop during the new-week greeting.
- Files: game/nights/sea.gd:54–55; game/nights/moon.gd:49–50; game/nights/winter.gd:50–51; game/nights/chapter.gd:51–54; game/rounds.gd:210–239; game/season.gd:77–83; game/story.gd:195–218,249–254,339–358; game/game.gd:224–255.
- Reproduce: After the main story, accept an available night chapter (e.g. The Sea) on the last day of the seven-day motel cycle. Complete its tasks through the Go to bed goal. Go to bed. On the next morning's new-week dialogue, pause and Stop for today, then reopen. The same issue applies to the Winter and Full Moon chapters with the chapter sleep handler.
- Expected: The previous night is complete; save/load resumes the morning's farewell. Instead the save has already advanced the day and dealt rooms, but still points to the prior chapter's bedtime. Chapter.sleep calls await s.rounds.lie_down() (53). That function increments rested and clears rooms (217–219), calls morning() to deal new rooms, then G.save() (227–229), before awaiting season.say() (230). season.say awaits the new-week conversation on dow()==0 (82). Story._do doesn't advance to the following chapter step until sleep returns (342,358); G.step_id therefore still identifies the bedtime. Quitting during the dialogue uses the already-written save (Game.pause:249–255). Loading selects that old step (Story.start:145); completing it once more increments rested again and replaces the newly dealt rooms, potentially spilling them in Loose.night despite never having had a chance to do them.
- Checked safeguards: Nights.resume restores the existing x_ step if its ID is valid (nights.gd:79–87); it repairs missing IDs only, not a valid bedtime whose overnight side effects have already been saved. The morning routine has no persisted 'this chapter's sleep completed' guard. On an ordinary rest day there's no next chapter bedtime step to replay, so this finding is specific to scripted nights.
- **Code evidence:**
  - `game/rounds.gd:217–219`

    ```gdscript
    217 	G.flags["rested"] = int(G.flags.get("rested", 0)) + 1
    218 	if season.dow() == 0: sandbox.count("weeks")
    219 	G.flags["rooms"] = []
    ```
  - `game/rounds.gd:227–230`

    ```gdscript
    227 	morning()
    228 	s.show_goal()
    229 	G.save()
    230 	await season.say()
    ```
  - `game/story.gd:339–344`

    ```gdscript
    339 func _do(id: String) -> void:
    340 	g.busy += 1
    341 	var me := n
    342 	if now.has("do"): await now.do.call(id)
    343 	g.busy -= 1
    344 	if n != me or not running or now.get("stay", false): return
    ```
  - `game/game.gd:249–254`

    ```gdscript
    249 	rows.append(["Stop for today", func() -> void:
    250 		if midway: leave()
    251 		else:
    252 			close_top()
    253 			get_tree().paused = false
    254 			_kept_or(leave), 0, "Saves, and shuts the game." if not midway else "Next time starts from just before this bit."])
    ```

## 3. Resuming after catching an escaped dream changes the saved job's step order
**LOST · READ · High.** Compare the active list before and after relaunch in the single-dream variant.
- Files: game/loose.gd:491–517,541–559,780–817; game/story.gd:132–158,195–209,377–389; game/game.gd:224–255; game/state.gd:6,43–49.
- Reproduce: In a free-roaming day, leave a susceptible room until its dream gets out. Before it combines with another dream, accept the job to put it back while fewer than six creatures have been caught. Catch the remaining creatures, then wait for the next objective (not the walking-home finale). Pause and Stop for today, reopen the game.
- Expected: Resume the specific next objective with the completed catch recorded. Actual from code: the saved o_1 may now mean Walk back to Room ... or a differently seeded task; the middle cleanup is skipped. The generated original job contains catch, one cleanup, then walk home. Catch's do sets q["got"] = 6 (548). Story._finish_live advances (385–389) and begin_step saves the new step ID (195–204). On restore Story.start rebuilds the steps through Loose.add_steps (143). That function conditionally appends the catch only if q.got < 6 or mixed (513), consumes another RNG value only in that branch, then selects the cleanup and appends the walk (515–517). Rounds.put_out assigns IDs by index, not task identity (rounds.gd:289–296). Thus the saved o_1 no longer identifies the originally saved cleanup. If saving on o_2 instead, lookup falls back to rest (story.gd:145) with putting still set.
- Checked safeguards: this is specifically a single escaped dream, not mixed (which keeps the catch step). Ordinary room resume is irrelevant. The persisted flags are sufficient to reconstruct progress only if the step list is stable, which this one is not. A new attempt can be started, but the original progress/sequence does not survive.
- **Code evidence:**
  - `game/loose.gd:509–517`

    ```gdscript
    509 	rng.seed = int(q.seed) + 3
    510 	var out := []
    511 	var kinds := ["seams", "stuck", "big"]
    512 	var mixed: bool = q["with"] != ""
    513 	if int(q.got) < 6 or mixed: out += _job("run", q, rng.randi())
    514 	if mixed: out += _job("whose", q, rng.randi())
    515 	out += _job(kinds[rng.randi() % kinds.size()], q, rng.randi())
    516 	out.append({"goal": "Walk %s back to Room %d" % ["them both" if mixed else Cast.called(s.dreams[q.key].own), _home(q)], "sub": "They're asleep. Don't get too far ahead.", "start": _wake, "live": _walking, "bot": _lead, "arrow": func() -> Vector3: return _lead() + Vector3(0, 2.4, 0), "do": _in_bed})
    517 	r.put_out(out)
    ```
  - `game/loose.gd:547–549`

    ```gdscript
    547 			var goal := "Catch the %s" % Mash.MIND[q.key].run[0] if keys.size() == 1 else "Catch what's come of it"
    548 			return [{"goal": goal, "sub": "%d still loose. They like it out here." % n if keys.size() == 1 else "They're a bit of both. They're very proud of it.", "start": _start_run.bind(goal, q, n), "live": func(dt: float) -> bool: return r.chase != null and r.chase.tick(dt), "bot": func() -> Vector3: return r.chase.nearest() if r.chase else g.you.position, "arrow": func() -> Vector3: return (r.chase.nearest() if r.chase else g.you.position) + Vector3(0, 1.8, 0), "do": func(_id: String) -> void: q["got"] = 6}]
    549 		"whose":
    ```
  - `game/story.gd:142–145`

    ```gdscript
    142 	if G.flags.get("fixing", false) and rounds.trouble.on(): rounds.trouble.add_steps()
    143 	elif not rounds.loose.putting().is_empty(): rounds.loose.add_steps()
    144 	cabins.resume()
    145 	n = index.get(G.step_id, index["rest"] if G.step_id.begins_with("o_") else rounds.again.lost_step() if G.step_id.begins_with("r_") else 0)
    ```

## 4. A delivery note can become undeliverable when the week changes
**LOST · READ · High for the stated condition.** Test a week transition where the recipient is not paired in the next week's redraw, and another transition where they acquire a different partner.
- Files: game/between.gd:18–34,57–92,191–231,240–268,342–350; game/rounds.gd:122–128,210–239; game/state.gd:6,43–49; game/sandbox.gd:23–25,110–115,130–135.
- Reproduce: In Just the Motel, accept a note from a paired guest (Between._hand). Prefer a recipient who remains available in town. At the lobby noticeboard set How the guests get on to Strangers, then sleep until the next week without delivering the note. The dial sets sand_ties to 0.0 and the weekly draw creates zero pairs, so the recipient has no tie. Talk to the recipient. In the ordinary post-story game the same problem depends on the next week's pairings.
- Expected: An outstanding delivery stays deliverable to the named person, or is explicitly cancelled. The old note remains in Notes and can still point to the recipient but conversation never accepts it. wake redraws the ties every seven days (61), with new random selection (78–91); the old note is separately stored (228) and not removed by the redraw. chat calculates the new tie and returns to gossip when it is empty (195–196), before checking whether the note is addressed to this recipient (198–200). errands and notes continue advertising the old note (342–349); the next note offer requires not G.flags.has("note") (208). If the recipient instead has a different tie, _deliver is passed that new tie and nudges it, not the original sender-recipient tie (240–268).
- Checked safeguards: sleep calls morning/wake, which intentionally redraws existing ties, but does not retire or deliver the note; the only G.flags.erase("note") in the inspected path is inside _deliver. Save/load preserves the outstanding note. Another week could randomly make delivery possible, but the player has no reliable way to close the job when the recipient is unpaired.
- **Code evidence:**
  - `game/sandbox.gd:130–132`

    ```gdscript
    130 func _changed() -> void:
    131 	G.flags["sand_ties"] = NOTCH[dial("close")]
    132 	G.flags["sand_guests"] = NOTCH[dial("odd")]
    ```
  - `game/between.gd:79–80`

    ```gdscript
    79 	var many := clampi(roundi(PAIRS * busy_()), 0, 6)
    80 	while b.ties.size() < many and left.size() > 1:
    ```
  - `game/between.gd:195–200`

    ```gdscript
    195 	var q := tie(k) if k != "" else {}
    196 	if q.is_empty(): return await _gossip(who)
    197 	var o := other(q, k)
    198 	if G.flags.get("note", {}).get("to", "") == k:
    199 		await _deliver(q, k)
    200 		return true
    ```
  - `game/between.gd:228–231`

    ```gdscript
    228 	G.flags["note"] = {"from": k, "to": o, "n": int(q.over), "kind": kind(q)}
    229 	Sound.play("paper")
    230 	g.ui.toast("A note for %s" % named(o), "From %s. It's folded very small." % named(k), UI.AMBER)
    231 	G.save()
    ```

## 5. Quitting midway through a doorstep job drops its saved progress
**ODD · READ · High.** Verify by unloading the process after the first trail note or first tied weight.
- Files: game/doorstep.gd:48–58,166–181,194–205,219–225,562–578,617–625; game/story.gd:132–158,195–204,339–358; game/game.gd:224–255; game/rounds.gd:172–191; game/state.gd:6,43–49.
- Reproduce: Accept a trail or floater doorstep job in ordinary rounds, read the first trail note or tie one weight, and quit from the pause menu once movement is available again. Reopen. Expected: The active goal and the guest/objects should return from the saved checkpoint. Instead startup maps the saved o_ ID to rest, and the door offers the entire job again. _k and _room are plain Doorstep fields (51–52); knock sets _k and _begin generates o_ steps (177–180) without any persisted active-doorstep record. G.save preserves step_id and flags, not those fields. Story.start only rebuilds o_ jobs for trouble/loose (142–143); its fallback for unknown o_ is rest (145). The room's upped flag is set only at completion or decline (194–196); reknocking offers a fresh job and _begin erases all o_ progress (204).
- Checked safeguards: the room is not permanently blocked. The next knock can restart or skip, so this is a checkpoint loss and missing active job/guest, not a permanent story lock. This finding is independent of cabin interruption while keeping the task in memory.
- **Code evidence:**
  - `game/story.gd:142–145`

    ```gdscript
    142 	if G.flags.get("fixing", false) and rounds.trouble.on(): rounds.trouble.add_steps()
    143 	elif not rounds.loose.putting().is_empty(): rounds.loose.add_steps()
    144 	cabins.resume()
    145 	n = index.get(G.step_id, index["rest"] if G.step_id.begins_with("o_") else rounds.again.lost_step() if G.step_id.begins_with("r_") else 0)
    ```
  - `game/doorstep.gd:194–205`

    ```gdscript
    194 func _over(q: Dictionary, paid: bool) -> void:
    195 	q["upped"] = true
    196 	if not paid: return
    197 	G.flags["ups_done"] = int(G.flags.get("ups_done", 0)) + 1
    198 	g.tip(PAY + int(q.seed) % 5 * 0.5)
    199 	if int(G.flags.ups_done) % 5 == 0: g.postcard()
    200 
    201 
    202 func _begin() -> void:
    203 	s.rounds.loose.drop_steps()
    204 	for f: String in G.flags.keys(): if f.begins_with("o_"): G.flags.erase(f)
    205 	_t = 0.0
    ```

## 6. The four lunch guests disappear from the orchard after a reload
**ODD · READ · High.** Confirm before and after reopening at the Take Gil his objective.
- Files: game/dreams/pears.gd:18–27,31–60,72–77,131–147; game/dream.gd:40–72; game/story.gd:195–209,339–358; game/game.gd:224–255.
- Reproduce: On the story's Pear Orchard dream, finish serving all four guests at Take them each a slice. Once the Take Gil his objective is displayed, pause and choose Stop for today. Reopen the same save.
- Expected: The four guests you just served are still there as in uninterrupted play. Actual: They disappear from the orchard, even though Gil's next conversation refers to them collectively eating. _guests creates them only on the share step's start (25,131–133); build creates Gil and the pear but none of those four people (47,51), and after("pears_share") only reveals the bed (76). Dream.make replays after for past steps (63–68), not their start hooks. Story.begin_step then runs the current step's start only (207–209), and the free step has none (26).
- Checked safeguards: _slice does not remove the guests, and there is no departure or room transition between the share and bed steps. The game can continue with Gil, so this is a missing population after reload, not a story lock.
- **Code evidence:**
  - `game/dreams/pears.gd:25–27`

    ```gdscript
    25 		{"id": "share", "goal": "Take them each a slice", "sub": "Quick, now. She's only perfect for ten minutes.", "at": GUESTS, "verb": "Have some", "start": _guests, "do": _slice},
    26 		{"id": "free", "goal": "Take Gil his", "sub": "He's standing behind his stall. There's one tag left.", "at": "@Gil", "do": _free},
    27 		{"id": "bed", "goal": "Make the bed", "sub": "It's under the tree. There's no charge.", "at": "bed", "verb": "Make it", "do": _bed}]
    ```
  - `game/dreams/pears.gd:74–77`

    ```gdscript
    74 		"pears_wind":
    75 			for i in 4: add("crate", 79.0 + i * 1.6, 45.6 - (i % 2) * 1.2, i * 20, {}, {"solid": true})
    76 		"pears_share": node("bed").visible = true
    77 	if id.begins_with("pears_tags:"): gone(id.get_slice(":", 1))
    ```
  - `game/dream.gd:63–68`

    ```gdscript
    63 	for st: Dictionary in s.steps:
    64 		if st.get("place", "") != "dream_" + key: continue
    65 		if st.get("at") is Array:
    66 			for id: String in st.at: # a bit of it at a time, and then the whole
    67 				if s.past(st.id) or G.did(st.id + ":" + id): after(st.id + ":" + id)
    68 		if s.past(st.id): after(st.id)
    ```

## 7. Bev is back behind the counter after saving her sit-down moment
**ODD · READ · High.** Compare Bev's coordinate before and after loading the bed objective.
- Files: game/dreams/orbit.gd:20–28,46–52,103–109,167–178; game/dream.gd:51–72; game/story.gd:195–209,249–254.
- Reproduce: In the main story's orbital breakfast dream, finish Get Bev to sit down. Once Make the bed appears, quit via pause and reload.
- Expected: Bev remains at the new position she was moved to. Actual: In uninterrupted play _sit moves her from behind the counter to (60,0,23.6), updates her interaction point and turns her (172–173). The dream's build recreates her at (62,18.6), facing 10 degrees (51); the replay hook for orbit_sit only sets the bed visible (105). Dream.make replays that hook, not _sit itself. The next bed objective has no start hook that puts her back. So the loaded room has a person in the previous state/location instead of the completed position.
- Checked safeguards: No other move or removal occurs between these two steps in the inspected dream; bed remains usable. This is only an interrupted-scene continuity problem, not a criticism of the scene or a claim that it blocks completion.
- **Code evidence:**
  - `game/dreams/orbit.gd:51`

    ```gdscript
    51 	who("Bev", 62.0, 18.6, 10)
    ```
  - `game/dreams/orbit.gd:105`

    ```gdscript
    105 		"orbit_sit": node("bed").visible = true
    ```
  - `game/dreams/orbit.gd:172–173`

    ```gdscript
    172 	p.folk["Bev"].position = Vector3(60, 0, 23.6); p.things["@Bev"].at = p.folk["Bev"].position
    173 	p.folk["Bev"].turn(PI, true)
    ```

## Coverage

- Read through the job controllers and their transition/state paths: `game/story.gd`, `game/rounds.gd`, `game/loose.gd`, `game/trouble.gd`, `game/between.gd`, `game/regulars.gd`, `game/sandbox.gd`, `game/cabins.gd`, `game/nights.gd`, `game/doorstep.gd`, `game/state.gd`, `game/disk.gd`, `game/chase.gd`. The longer fixed dialogue/configuration lists were skimmed rather than individually playtested; the review is of control flow.
- Read in part (relevant functions, state hooks, or searches for persistence and job lifecycle): `game/again.gd`, `game/bag.gd`, `game/bell.gd`, `game/buttons.gd`, `game/cabins/balloons.gd`, `game/cabins/cabin.gd`, `game/cabins/echo.gd`, `game/cabins/fog.gd`, `game/cabins/general.gd`, `game/cabins/light.gd`, `game/cabins/snowman.gd`, `game/cabins/traffic.gd`, `game/cabins/tuesday.gd`, `game/cabins/umbrella.gd`, `game/cats.gd`, `game/days.gd`, `game/dream.gd`, `game/dreams/bag.gd`, `game/dreams/balloon.gd`, `game/dreams/beacon.gd`, `game/dreams/breakfast.gd`, `game/dreams/cake.gd`, `game/dreams/china.gd`, `game/dreams/choir.gd`, `game/dreams/clock.gd`, `game/dreams/eleven.gd`, `game/dreams/exam.gd`, `game/dreams/gameshow.gd`, `game/dreams/garden.gd`, `game/dreams/golf.gd`, `game/dreams/good_boy.gd`, `game/dreams/jelly.gd`, `game/dreams/laundry.gd`, `game/dreams/library.gd`, `game/dreams/lift.gd`, `game/dreams/luggage.gd`, `game/dreams/mountain.gd`, `game/dreams/museum.gd`, `game/dreams/opera.gd`, `game/dreams/orbit.gd`, `game/dreams/pears.gd`, `game/dreams/phones.gd`, `game/dreams/quarry.gd`, `game/dreams/roller.gd`, `game/dreams/socks.gd`, `game/dreams/tide.gd`, `game/dreams/train.gd`, `game/dreams/weather.gd`, `game/field.gd`, `game/finale.gd`, `game/fixup.gd`, `game/game.gd`, `game/later.gd`, `game/manner.gd`, `game/mash.gd`, `game/more.gd`, `game/nights/chapter.gd`, `game/nights/lull.gd`, `game/nights/moon.gd`, `game/nights/sea.gd`, `game/nights/tucked.gd`, `game/nights/winter.gd`, `game/nights/you.gd`, `game/nods.gd`, `game/nosy.gd`, `game/oneday.gd`, `game/place.gd`, `game/record.gd`, `game/season.gd`, `game/slots.gd`, `game/staff.gd`, `game/town.gd`, `game/ui.gd`, `game/unlike.gd`, `game/week.gd`. The individual dream/cabin scripts were checked for restart hooks and state reconstruction, not for every unrelated interaction.
- Not inspected directly: `game/after.gd`, `game/art.gd`, `game/beds.gd`, `game/buzz.gd`, `game/cabinet.gd`, `game/cast.gd`, `game/controls.gd`, `game/dreamy.gd`, `game/dreamy2.gd`, `game/dreamy3.gd`, `game/dreamy4.gd`, `game/dreamy5.gd`, `game/dreamy6.gd`, `game/facts.gd`, `game/home_props.gd`, `game/keeps.gd`, `game/kit.gd`, `game/kitty.gd`, `game/maker.gd`, `game/mini.gd`, `game/motel_props.gd`, `game/night_props.gd`, `game/nudge.gd`, `game/party_props.gd`, `game/patter.gd`, `game/person.gd`, `game/props.gd`, `game/props2.gd`, `game/props4.gd`, `game/puffs.gd`, `game/remind.gd`, `game/replay_props.gd`, `game/ride.gd`, `game/said.gd`, `game/settings.gd`, `game/shaft.gd`, `game/small.gd`, `game/small2.gd`, `game/small3.gd`, `game/sound.gd`, `game/spring.gd`, `game/stage.gd`, `game/stories.gd`, `game/strays.gd`, `game/studio/intro.gd`, `game/tales.gd`, `game/tempers.gd`, `game/tests/apart.gd`, `game/tests/cats.gd`, `game/tests/coats.gd`, `game/tests/eyes.gd`, `game/tests/hands.gd`, `game/tests/licenses.gd`, `game/tests/look.gd`, `game/tests/looks.gd`, `game/tests/mash.gd`, `game/tests/monkey.gd`, `game/tests/old.gd`, `game/tests/pages.gd`, `game/tests/person.gd`, `game/tests/reader.gd`, `game/tests/robot.gd`, `game/tests/saves.gd`, `game/tests/seen.gd`, `game/tests/through.gd`, `game/today.gd`, `game/unlike_props.gd`, `game/visitors.gd`, `game/works.gd`, `game/works2.gd`. Art, audio, non-GDScript assets, platform export behavior, and unrelated text/design checks were outside this review.
- No runtime execution: every finding is READ. Reproduction steps are proposed tests, not claimed observations. The review does not certify all possible interleavings or future commits.
