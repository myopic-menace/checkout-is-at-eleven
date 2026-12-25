extends Favor
## One of the cabins over the road has opened by itself. It's on the house, so that nobody misses who's in it.


func _init() -> void:
	brief = true
	done_ = "Did what somebody bronze said"
	steps = [
		{"goal": "See why Walt's standing so still", "at": "@Walt", "do": _asked},
		{"goal": "See who's in Cabin B", "at": "door22", "do": _in}]


func opens() -> bool: return G.day > 6 and not s.fixup.did("cabin2") and not s.rounds.sandbox.on()


func _asked(id: String) -> void:
	await g.talk([["Walt", "You know those cabins, over the road. Boarded up since '74."], ["You", "They're on your list."], ["Walt", "They are. I was working up to it. Only somebody's gone and opened B."], ["You", "Who?"], ["Walt", "Couldn't say. They did it from the inside."]])
	await g.talk([["Walt", "So I went and knocked. And a voice said, \"HALT!\""], ["You", "What did you do?"], ["Walt", "I halted."], ["You", "And then what?"], ["Walt", "Well, that's the thing. He never said what came after. I stood there for two hours."],
		["Walt", "You go. You've got a uniform. There's no charge for that one, I never laid a finger on it. The tree's holding the roof up."]])
	await s.fixup.given("cabin2")
	got(id)


func _in(id: String) -> void:
	got(id)
	await s.cabins.use(id)
