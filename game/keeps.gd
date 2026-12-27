class_name Keeps
## Everything there is to keep, find and give back.

## id: [name, picture, what it says about it]
const ALL := {
	"key5": ["Key to Room 5", "keep-cherry-key", "It smells of cherries. Everything Harlan touches does."],
	"key7": ["Key to Room 7", "keep-pine-key", "A pine tree. Biscuit has taken a swing at it."],
	"key2": ["Key to Room 2", "keep-moon-key", "Always a bit cold."],
	"key9": ["Key to Room 9", "keep-pool-key", "It's been to Lisbon without you."],
	"key3": ["Key to Room 3", "keep-fish-key", "If you hold it to your ear, you're put on hold."],
	"key12": ["Key to Room 12", "keep-master-key", "A gold star. Iggy asked for it specially."],
	# what a dream leaves behind
	"egg": ["Ringed egg", "keep-ringed-egg", "Still warm. It has its own small gravity, and one moon, which is a caper."],
	"pear": ["Moon pear", "keep-moon-pear", "Biscuit dug this up for you. He is very proud. There was no pear tree."],
	"moth": ["Glass moth", "keep-glass-moth", "It was in the lint trap. It likes the lamp."],
	"ticket": ["One-way ticket", "keep-train-ticket", "Both halves say \"HERE\"."],
	"storm": ["Tiny storm", "keep-tiny-storm", "It got left on hold. It rumbles when it's hungry."],
	"lily": ["Velvet lily", "keep-velvet-lily", "Somebody in the balcony threw it. The balcony was painted on."],
	"globe_tide": ["Snow globe: Low Tide", "keep-globe-tide", "If you leave it on its side, the sea goes out."],
	"globe_train": ["Snow globe: The Night Train", "keep-globe-train", "It's never where you left it. It's one stop further on."],
	"globe_jelly": ["Snow globe: Jelly Canyon", "keep-globe-jelly", "It giggles when it's shaken. It isn't snow in there. It's sugar."],
	"globe_mountain": ["Snow globe: Bedsheet Mountain", "keep-globe-mountain", "There's somebody at the top, sitting down."],
	"globe_gameshow": ["Snow globe: The Desert Game Show", "keep-globe-gameshow", "Put your ear to it, and there's applause. It's for you. It's always for you."],
	"globe_roller": ["Snow globe: Roller Valley", "keep-globe-roller", "June signed the bottom. \"Eleven.\""],
	"globe_library": ["Snow globe: The Library Cliffs", "keep-globe-library", "If you hold it still, you can hear somebody turn over a page."],
	"globe_choir": ["Snow globe: The Mountain Choir", "keep-globe-choir", "It hums. It's always slightly ahead of you."],
	"globe_quarry": ["Snow globe: The Quiet Quarry", "keep-globe-quarry", "There isn't any noise in it. You keep checking."],
	"globe_weather": ["Snow globe: The Weather Market", "keep-globe-weather", "It's got its own forecast. It's usually right about the kitchen."],
	"globe_cake": ["Snow globe: Cake City", "keep-globe-cake", "The snow's powdered sugar. There's a light on, on the third floor."],
	"globe_golf": ["Snow globe: Mountain Golf", "keep-globe-golf", "Tip it up, and the volcano goes \"bloop\"."],
	"globe_socks": ["Snow globe: The Sock Desert", "keep-globe-socks", "There's a moth in it. It's having dinner. There are two chairs."],
	"globe_clock": ["Snow globe: Lake Clock", "keep-globe-clock", "It's always got the right time. It doesn't say what for."],
	"globe_pears": ["Snow globe: The Pear Orchard", "keep-globe-pears", "There's a price tag on it. It says \"FREE\". It's in his writing."],
	"globe_exam": ["Snow globe: The Field Exam", "keep-globe-exam", "If you ask it something, it doesn't know either."],
	"globe_garden": ["Snow globe: The Vegetable Garden", "keep-globe-garden", "Hold it up to your nose. Somebody's started with an onion."],
	"globe_orbit": ["Snow globe: Breakfast, in Orbit", "keep-globe-orbit", "You've got to shake it gently, or she gets it all down her."],
	"globe_balloon": ["Snow globe: Balloon Traffic", "keep-globe-balloon", "Give it a shake, and it all moves up one."],
	"globe_lift": ["Snow globe: The Sky Elevator", "keep-globe-lift", "Hold it level. There's somebody in the elevator with a tray."],
	"globe_museum": ["Snow globe: The Ordinary Museum", "keep-globe-museum", "The label says, \"FROM KIT. IT WAS RAINING. YOU HAD THE CART.\""],
	"globe_beacon": ["Snow globe: The Cloud Lighthouse", "keep-globe-beacon", "The light looks at whoever's holding it. It's off in the daytime, now."],
	"globe_china": ["Snow globe: The China Marsh", "keep-globe-china", "It's got a chip in it. She did that herself. She's signed it."],
	"globe_sea": ["Snow globe: The Tide Table", "keep-globe-sea", "The water's lying down in it. If you shake it, it says \"ooh\", and turns over."],
	"globe_moon": ["Snow globe: Lights Out", "keep-globe-moon", "It's got a light on in it. You can turn it off. It took a while to find the switch."],
	"globe_winter": ["Snow globe: Snow Day", "keep-globe-winter", "There isn't a road in it, or a clock, or anywhere to be."],
	"globe_you": ["Snow globe: One More Bed", "keep-globe-you", "It's got a very small town in it, on a blanket. There are two hills at the end. One of them's just moved."],
	"lateform": ["Late Checkout, granted", "keep-lateform", "It's got your name on it. It's signed by everybody. There's a hoofprint, and a damp patch, which is the sea."],
	"globe_bag": ["Snow globe: The Sleeping Bag", "keep-globe-bag", "It's warm. If you put it down, it rolls over."],
	# socks, odd
	"sock_tide": ["Sock, still damp", "keep-sock-tide", "It's been to sea. It's got a small tattoo of an anchor."],
	"sock_train": ["Sock, first class", "keep-sock-train", "There's a ticket stub in the toe."],
	"sock_jelly": ["Sock, set", "keep-sock-jelly", "Strawberry. You haven't tried it. You've thought about it."],
	"sock_mountain": ["Sock, thermal", "keep-sock-mountain", "It planted a very small flag."],
	"sock_gameshow": ["Sock, a runner-up", "keep-sock-gameshow", "It came second. The other foot came first."],
	"sock_roller": ["Sock, sparkly", "keep-sock-roller", "The glitter's never coming out. It doesn't want to."],
	"sock_library": ["Sock, overdue", "keep-sock-library", "It's been stamped. It's got a date on the heel, and the date's \"presently\"."],
	"sock_choir": ["Sock, second tenor", "keep-sock-choir", "Hold it by the cuff, and it holds an E."],
	"sock_quarry": ["Sock, best white", "keep-sock-quarry", "It isn't really a sock. It's a very young pillow."],
	"sock_weather": ["Sock, changeable", "keep-sock-weather", "Damp at one end. A sunny spell in the toe."],
	"sock_cake": ["Sock, for best", "keep-sock-cake", "It's been to nine weddings. It cried at every one."],
	"sock_golf": ["Sock, one of a pair of slacks", "keep-sock-golf", "It's got a hole in it. Eighteen, if you count them."],
	"sock_socks": ["Sock, a right", "keep-sock-socks", "It says \"Frank\" in it, in marker pen. It's gone back to being one of a pair."],
	"sock_clock": ["Sock, wind-up", "keep-sock-clock", "It ticks when it's on. It's never once been late."],
	"sock_pears": ["Sock, reduced", "keep-sock-pears", "Was $9. Was $4. Was a dollar. Now it's just a sock, and it's a lot happier."],
	"sock_exam": ["Sock, revised", "keep-sock-exam", "It's got the answers written around the ankle. They're all \"SOCK\"."],
	"sock_garden": ["Sock, home grown", "keep-sock-garden", "It came up in a row with the beet."],
	"sock_orbit": ["Sock, weightless", "keep-sock-orbit", "You have to put a shoe on it, or it goes up to the ceiling."],
	"sock_balloon": ["Sock, full of hot air", "keep-sock-balloon", "FOUND: ONE SOCK, it says. It's laminated."],
	"sock_lift": ["Sock, going up", "keep-sock-lift", "It started at the ankle. It's at the knee. It's still going."],
	"sock_museum": ["Sock, exhibit 12", "keep-sock-museum", "It's got a plaque. \"THE COMFY ONE.\""],
	"sock_beacon": ["Sock, for nights", "keep-sock-beacon", "It's got a hole in the toe. There's a light on in there."],
	"sock_china": ["Sock, china", "keep-sock-china", "Don't put it on. Well. Put it on. See what happens."],
	"sock_bag": ["Sock, down the side", "keep-sock-bag", "It's been in there since 1998. It wants to know how everyone's been."],
	# lost, and somebody's
	"denture": ["Teeth, wind-up", "keep-denture", "Found by the pool. They were chasing something."],
	"slipper": ["One pink slipper", "keep-slipper", "Left foot. It's been outside all night and won't talk about it."],
	"hearing": ["Hearing aid", "keep-hearing-aid", "If you put it near the ground, it hums along to something."],
	"glasses": ["Cat-eye glasses", "keep-glasses", "Very strong. Everything looks slightly disappointed."],
	"mitten": ["Red mitten", "keep-mitten", "Walt says the washer makes them. Walt doesn't say it happily."],
	"camera": ["Camera", "keep-camera", "The last picture on it is of you, picking it up."],
	# soaps
	"soap_peach": ["Peach soap", "keep-peach-soap", "Do not eat. (There's a bite out of it.)"],
	"soap_shell": ["Shell soap", "keep-shell-soap", "You can hear the shower."],
	"soap_duck": ["Duck soap", "keep-duck-soap", "It's a duck, and soap, and it holds both against you."],
	"soap_cloud": ["Cloud soap", "keep-cloud-soap", "Gets smaller every time it rains."],
	"soap_mint": ["Mint soap", "keep-mint-soap", "Fresh. Suspicious, but fresh."],
	"soap_rose": ["Rose soap", "keep-rose-soap", "To my darling, it says underneath. It doesn't say whose."],
	# postcards
	"card_vacancy": ["Vacancy in the Sky", "card-vacancy", ""], "card_sleep": ["Sleep Loudly", "card-sleep", ""], "card_pool": ["No Diving in Bed", "card-pool", ""],
	"card_view": ["The View Stares Back", "card-view", ""], "card_towels": ["Towels Migrate South", "card-towels", ""], "card_breakfast": ["Breakfast Gets Away", "card-breakfast", ""],
	"card_parking": ["Free Parking Above", "card-parking", ""], "card_wildlife": ["Do Not Feed the Pillows", "card-wildlife", ""], "card_laundry": ["Socks Go Solo", "card-laundry", ""],
	"card_silence": ["Quiet Hours Roar", "card-silence", ""], "card_return": ["Wish You Were Awake", "card-return", ""], "card_checkout": ["Even Ghosts Check Out", "card-checkout", ""],
	# from people in town
	"presscard": ["Press card", "keep-train-ticket", "PRESS (HOUSEKEEPING). It's on a safety pin. It's the only safety pin."],
	"bigmint": ["Mint, very large", "keep-mint-soap", "It's the size of a hubcap. You've licked it twice. It's not got any smaller."],
	"townphoto": ["Photograph, from high up", "keep-camera", "The whole town, at night. Your light's on. There's a thumb over the corner."]}

const SOAPS := ["soap_peach", "soap_shell", "soap_duck", "soap_cloud", "soap_mint", "soap_rose"]
const SOCKS := ["sock_tide", "sock_train", "sock_mountain", "sock_jelly", "sock_roller", "sock_gameshow", "sock_library", "sock_choir", "sock_quarry", "sock_weather", "sock_cake", "sock_golf", "sock_socks", "sock_clock", "sock_pears", "sock_exam", "sock_garden", "sock_orbit", "sock_balloon", "sock_lift", "sock_museum", "sock_beacon", "sock_china", "sock_bag"]
const CARDS := ["card_breakfast", "card_wildlife", "card_laundry", "card_towels", "card_silence", "card_vacancy", "card_sleep", "card_pool", "card_view", "card_parking", "card_return", "card_checkout"]
## What's lost: who it belongs to, and what they say to get it back
## The same things given back later on, when what they'd have said isn't so any more: {thing: [after this step, what they say then]}
const LATE := {
	"hearing": ["mavis", ["That's my old one, dear. It only ever got the fridge.", "You have it a minute. It's good for if you don't want to agree to something."]],
	"camera": ["sol2", ["My camera! Do you know, I'd forgotten I'd lost it.", "There's one picture on it. It's of you. That's the only one I'm keeping."]]}
const LOST := {
	"denture": ["Reggie", ["Ah. My traveling pair. I never wear them, they're for emphasis.", "Observe. (He winds them up. They finish his sentence.)"]],
	"slipper": ["Dotty", ["LEFTY! Oh, she does this. Every new town. She just wants to see it.", "Righty never goes anywhere. Righty's very bitter."]],
	"hearing": ["Mavis", ["Is that mine? Oh good. I've been agreeing to things for two days.", "I think I'm in a band."]],
	"glasses": ["June", ["Those are mine. I see you've smudged them.", "...The view is adequate. I'll be adding half a star."]],
	"mitten": ["Flo", ["A mitten! Is there another one? No? That's all right, I've only got the one cold hand.", "I'll wear it to the top of the mesa. I'll wave. You'll know it's me, it'll be red."]],
	"camera": ["Sol", ["My camera! Eleven days I've been waiting to photograph a pillow in the wild.", "It says there's one picture taken. It's of you. You look like someone who gives cameras back."]]}


## What it's for, in as few words as there are.
static func what_for(id: String) -> String:
	if LOST.has(id): return "%s's. Give it back." % LOST[id][0]
	if id in SOCKS: return "For Doris, in the laundry."
	if id in SOAPS: return "One of six." + (" The set's worth a postcard." if not CARDS.all(func(k: String) -> bool: return G.has(k)) else "")
	return "Yours to keep."


static func called(id: String) -> String: return ALL[id][0]
static func pic(id: String) -> Texture2D: return Art.pic(ALL[id][1])
