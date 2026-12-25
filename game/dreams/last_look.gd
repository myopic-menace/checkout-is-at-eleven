class_name LastLook
extends RefCounted
## The last thing you see of a dream, the first time through: whoever wanted a bed gets into the one you've made, and there's the whole place, from a long way up.

## Who gets in, what there is to say about it, and anything they've got with them. Whoever isn't a person says how big they'd better be.
const ALL := {
	"breakfast": [["Harlan", ["Sunny", 0.45]], "Harlan's asleep with his mouth open. Sunny turns over next to him, very carefully. Over easy."],
	"dog": [[["Biscuit", 0.5]], "Biscuit's on the bed. He isn't allowed on the bed. The Boots have seen, and they've looked the other way."],
	"laundry": [["Professor Abara"], "Professor Abara's got one foot out of the covers, in a pink sock. She's on her second hour. She's only blinked for the comet."],
	"luggage": [["Odette"], "Odette's asleep with her shoes off. The Case hums a bit, whenever she breathes out. It isn't nerves."],
	"phones": [["Theo"], "Theo's in bed with the receiver. \"No, YOU hang up. Over.\" \"No, YOU hang up. Over.\"", ["d_deskphone", {"c": "d84a5a"}, 0.6, Vector3(0.5, 0.75, -0.6)]],
	"opera": [["Iggy"], "Iggy's asleep, center stage. Two hundred lamps give him a standing ovation. They do it lying down, with their eyes shut."],
	"tide": [["Leon"], "Leon's asleep on his back. It's the one stroke he'd never tried."],
	"train": [[["The Eleventh Sheep", 0.6]], "The Eleventh Sheep gets in. It counts people. It gets as far as Dotty."],
	"jelly": [["Imani"], "Imani lies very still. The bed doesn't. It'll be Thursday before it's finished saying good night."],
	"mountain": [["Flo", ["The Left Mitten", 0.35], ["The Right Mitten", 0.35]], "Flo's asleep with her boots off. The mittens have got in with her, one on each side. That's where mittens go."],
	"roller": [["June"], "June gives the bed a six. Then she remembers what it's out of, and leaves it."],
	"gameshow": [["Burt"], "Burt isn't asleep. He's pretending. Somebody's bound to come along and carry him in."],
	"weather": [["Aldo", ["The Little Cloud", 0.22]], "Aldo's asleep under an umbrella. Brian's under it as well. He's trying his best to keep it all to one side.", ["d_umbrella", {"c": "f0b040"}, 1.5, Vector3(0.7, -0.75, -0.9)]],
	"museum": [["Kit"], "There's a new label by the bed. \"KIT. ASLEEP. THE ORIGINAL.\" The Attendant's put the good rope up, and is sitting very quietly.", ["d_label", {}, 1.0, Vector3(1.5, 0, 0.7)]],
	"library": [["Vera"], "Vera's asleep with the book on her face. The Librarian comes by to see to the lamp, reads the last line, and leaves it on.", ["d_book", {"c": "7a3038"}, 0.34, Vector3(0, 0.76, -1.0)]],
	"exam": [["Dr. Lindqvist"], "Dr. Lindqvist's asleep. Nobody's written down when. She's smiling. She'll want to know that. You'll have to tell her."],
	"cake": [["Reggie"], "Reggie's asleep with his shoes on. The buns go home on tiptoe. They haven't got toes. They're doing it on principle."],
	"socks": [["Doris"], "Doris has gone to bed in one of her own, and one of Frank's. Both feet are warm."],
	"clock": [["Walt"], "Walt's asleep. It's one minute past eleven. A long way off, somebody turns out the light on a porch."],
	"beacon": [["Otis"], "Otis is only resting his eyes. He's told the lighthouse twice. The second time was mostly snoring."],
	"balloon": [["Pim"], "Pim's asleep, and the pencil's still going. \"MORE ON THIS,\" it says, \"TOMORROW.\""],
	"orbit": [["Bev"], "Bev's asleep in booth eleven. The comet's got the pots. It's going around however it likes."],
	"choir": [["Mavis"], "Mavis has put her ears back in their box. \"Lovely,\" she says, to nobody. She means that one, too."],
	"garden": [["Mae"], "Mae's asleep. The carrots have turned themselves down low. The turnip's left her some soup, with a plate on top."],
	"golf": [["Lou"], "Lou's asleep. You put a coin down, to mark where he is. It's only manners."],
	"lift": [["Nell"], "Nell's asleep. She breathes up, and she breathes down. \"Mind the doors,\" she says, about halfway."],
	"pears": [["Gil"], "Gil's asleep with his mouth open. One of the pears has a look in. \"He's gone soft,\" it says."],
	"china": [["Maureen"], "Maureen's asleep in the crumbs, with one arm out. If it knocks the lamp over, it knocks the lamp over."],
	"quarry": [["Sol"], "Sol's asleep. The big one turns over, as slowly as weather, so that he's got the cold side."],
	"bag": [["Cal"], "Cal gets in. He was asleep already. He's only moved it somewhere with corners."]}


static func see(d: Dream) -> void:
	var bed := d.node("bed")
	if not ALL.has(d.key) or bed == null: return
	var g := d.g
	var row: Array = ALL[d.key]
	if g.robot:
		await g.talk([row[1]])
		return
	g.busy += 1
	await g.ui.fade(1.0, 0.35, Color("fff4dc"))
	_in(d, bed, row)
	g.stage.zoom = 8.0
	g.cam(bed.position + Vector3(0, -0.5, 0), 8.0)
	Sound.play("sleep", -6.0)
	await g.ui.fade(0.0, 0.5)
	await g.talk([row[1]])
	g.cam(bed.position, 8.0)
	var t := bed.create_tween()
	var mid := Vector3(d.p.w * 0.5, bed.position.y, d.p.d * 0.5)
	t.tween_property(g.stage.watch, "position", bed.position.lerp(mid, 0.6), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t = bed.create_tween()
	t.tween_property(g.stage, "want_zoom", 58.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await g.wait(1.9)
	g.busy -= 1


## Everybody who's getting in, with the covers up.
static func _in(d: Dream, bed: Node3D, row: Array) -> void:
	var b := Basis(Vector3.UP, bed.rotation.y)
	var them: Array = row[0]
	var many := them.size()
	var up := 0.48 if d.key == "tide" else 0.0 # a boat's got sides
	var l := b * Vector3(-1.7, 0, 0.3)
	var r := b * Vector3(1.7, 0, 0.3)
	var by := l if l.x + l.z < r.x + r.z else r # round the back of it, out of the way
	d.g.put_you(bed.position + by, rad_to_deg(atan2(-by.x, -by.z)))
	d.add("d_covers", bed.position.x, bed.position.z, rad_to_deg(bed.rotation.y), {"c": d._cover}, {"s": 1.35, "free": true}).position.y = bed.position.y + up
	if row.size() > 2: d.add(row[2][0], bed.position.x, bed.position.z, rad_to_deg(bed.rotation.y) + 20.0, row[2][1], {"s": row[2][2], "free": true}).position = bed.position + b * row[2][3]
	for i in many:
		var side: float = [[0.0], [-0.3, 0.42], [0.0, -0.66, 0.66]][many - 1][i]
		var who: Variant = them[i]
		if who is String:
			d.p.drop(who)
			var f := d.who(who, bed.position.x, bed.position.z, rad_to_deg(bed.rotation.y), "lie")
			f.position = bed.position + b * Vector3(side, 0.62 + up, -0.1)
			f.rotation.y = bed.rotation.y
			d.p.things.erase("@" + who) # and nobody's to wake them
			continue
		var n := d.being(who[0], bed.position.x, bed.position.z, rad_to_deg(bed.rotation.y), who[1])
		n.position = bed.position + b * Vector3(side, 0.8, -0.5)
