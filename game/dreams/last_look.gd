class_name LastLook
extends RefCounted
## The last thing you see of a dream, the first time through: whoever wanted a bed gets into the one you've made, and there's the whole place, from a long way up.

## Who gets in, what there is to say about it, and anything they've got with them. Whoever isn't a person says how big they'd better be.
const ALL := {
	"breakfast": [["Harlan", ["Sunny", 0.45]], "Harlan snores. Sunny turns over next to him, very carefully. Over easy."],
	"dog": [[["Biscuit", 0.5]], "Biscuit's on the bed. He isn't allowed on the bed. The Boots have seen, and they've looked the other way."],
	"laundry": [["Professor Abara"], "There's one foot out of the covers, in a pink sock. The Professor's on her second hour. She's only blinked for the comet."],
	"luggage": [["Odette"], "Odette's taken her shoes off, and she hasn't packed them. The Case hums a bit, whenever she breathes out. It isn't nerves."],
	"phones": [["Theo"], "Theo's in bed with the receiver. \"No, you hang up. Over.\" \"No, you hang up. Over.\"", ["d_deskphone", {"c": "d84a5a"}, 0.6, Vector3(0.5, 0.75, -0.6)]],
	"opera": [["Iggy"], "Two hundred lamps give Iggy a standing ovation. They do it lying down, with their eyes shut."],
	"tide": [["Leon"], "Leon's on his back. It's the one stroke he'd never tried."],
	"train": [[["The Eleventh Sheep", 0.6]], "The Eleventh Sheep gets in. It counts people. It gets as far as Dotty."],
	"jelly": [["Imani"], "Imani turns over. About a minute later, so does the bed."],
	"mountain": [["Flo", ["The Left Mitten", 0.35], ["The Right Mitten", 0.35]], "Flo's boots are off. The mittens have got in with her, one on each side. That's where mittens go."],
	"roller": [["June"], "June gives the bed a six. Then she remembers what it's out of, and leaves it."],
	"gameshow": [["Burt"], "Burt isn't asleep. He's pretending. Somebody's bound to come along and carry him in."],
	"weather": [["Aldo", ["The Little Cloud", 0.22]], "Aldo's asleep under an umbrella. Brian's under it as well. He's trying his best to keep it all to one side.", ["d_umbrella", {"c": "f0b040"}, 1.1, Vector3(0.75, 0.1, -1.5)]],
	"museum": [["Kit"], "There's a new label by the bed. \"KIT. ASLEEP. THE ORIGINAL.\" The Attendant's put the good rope up, and is sitting very quietly.", ["d_label", {}, 1.0, Vector3(1.5, 0, 0.7)]],
	"library": [["Vera"], "Vera's got the book on her face. The Librarian comes by to see to the lamp, reads the last line, and leaves it on.", ["d_book", {"c": "7a3038"}, 0.34, Vector3(0, 0.76, -1.0)]],
	"exam": [["Dr. Lindqvist"], "Dr. Lindqvist's asleep. Nobody's written down when. She's smiling. You'll have to tell her."],
	"cake": [["Reggie"], "The buns go home on tiptoe, so as not to wake Reggie. They don't have toes."],
	"socks": [["Doris"], "Doris has gone to bed in odd socks. One of them's hers."],
	"clock": [["Walt"], "It's one minute past eleven. A long way off, somebody turns out the light on a porch."],
	"beacon": [["Otis"], ""],
	"balloon": [["Pim"], "Pim's asleep, and the pencil's still going. \"MORE ON THIS,\" it says, \"TOMORROW.\""],
	"orbit": [["Bev"], "Booth eleven's taken. The comet's got the pots. It's going around however it likes."],
	"choir": [["Mavis"], "Mavis has put her ears back in their box. \"Lovely,\" she says, to nobody. She means that one, too."],
	"garden": [["Mae"], ""],
	"golf": [["Lou"], "You put a coin down, to mark where Lou is. It's only manners."],
	"lift": [["Nell"], "Nell breathes up, and she breathes down. \"Mind the doors,\" she says, about halfway."],
	"pears": [["Gil"], "One of the pears comes over for a look at Gil. \"He's gone soft,\" it says."],
	"china": [["Maureen"], ""],
	"quarry": [["Sol"], ""],
	"bag": [["Cal"], "Cal gets in. He was asleep already. He's only moved it somewhere with corners."]}


## And one more thing, by what you said to somebody in there. A save from before it was kept goes without.
const SAID := {
	"laundry": ["\"SOME,\" says the Sock, in its sleep. It goes slack, and snaps back. \"Hmph.\"", "\"Lovely,\" says the Sock, very quietly, when it thinks you've gone.", "The foot twitches. Ping. \"Ow,\" says the Sock, happily."],
	"luggage": ["She'd sat there till it was over. It was a quarter to four.", "Somebody went and got her a cardigan. Nobody left.", "An ant comes by. It looks at its watch, and lets her have another hour."],
	"weather": ["There's a jar on the nightstand. Somebody carried it up.", "There's a jar on the nightstand. It's rumbling. Nobody's counting.", "Out past the parking lot, there's one small rumble. It's about as far as you could wave."],
	"tide": ["A long way out, somebody very large is telling somebody else about your bath.", "A long way out, something flashes. It's binoculars. They wave.", "There's a salad on the end of the table, for whoever wakes up first. There's a crab in it. It says it's only looking."],
	"train": ["It does one more jump, in its sleep. It's about an inch. The whole train does it too.", "\"After you,\" it says, in its sleep. Nobody's there. It's gotten very good at it.", "It counts you, last of all. \"Real,\" it says, and it checks you off."],
	"quarry": ["And then you sneeze. It's been waiting since the blind. \"Bless you,\" says a bush. It isn't Sol.", "Your sneeze never did come back. It'll be asleep somewhere, between two towels.", "\"Pff,\" goes Sol, fast asleep. \"Bless you,\" you whisper. Fair's fair."],
	"pears": ["There's a ticket on the bedpost. ON THE HOUSE, it says. Underneath, in pencil, it says WHOSE?", "You've still got his peppermint. You put it on the pillow. That's what they're for.", "There's a ticket on the bed. There isn't a price on it. It says GIL."],
	"socks": ["There's a new label on the drawer. It says ODD. Somebody's crossed it out, and thought about it, and put it back.", "Over in the drawer, somebody's turned the label over again, to be sure. There's a cheer.", "They've left the drawer open a bit. There's a space at the end of the row, about your size."],
	"bag": ["\"Since always, then,\" says The Zipper, to nobody. \"I must have been busy.\"", "\"I've been thinking,\" says The Zipper. \"They could both be the good half.\"", "\"Half of something big,\" says The Zipper. It says it again, lower, to see how it sounds."]}


static func _said(k: String) -> Array:
	var i := int(G.flags.get("said_" + k, -1))
	return [SAID[k][i]] if SAID.has(k) and i >= 0 and i < SAID[k].size() else []


static func see(d: Dream) -> void:
	var bed := d.node("bed")
	if not ALL.has(d.key) or bed == null: return
	var g := d.g
	var row: Array = ALL[d.key]
	if g.robot:
		var said := _said(d.key)
		if row[1] != "": said.push_front(row[1])
		if not said.is_empty(): await g.talk(said)
		return
	g.busy += 1
	await g.ui.fade(1.0, 0.35, Color("fff4dc"))
	_in(d, bed, row)
	g.stage.zoom = 8.0
	g.cam(bed.position + Vector3(0, -0.5, 0), 8.0)
	Sound.play("sleep", -6.0)
	await g.ui.fade(0.0, 0.5)
	var more := _said(d.key)
	if row[1] != "": more.push_front(row[1])
	if not more.is_empty(): await g.talk(more)
	else: await g.wait(1.6) # some of them have said it already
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
	if (b * Vector3(0, 0, -1)).dot(Vector3(-1, 0, -1)) < -0.2: # the tall end's in the way, and there'd be nobody to see
		bed.rotation.y += PI if d.key != "tide" else -PI / 2 # past the sail
		b = Basis(Vector3.UP, bed.rotation.y)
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
