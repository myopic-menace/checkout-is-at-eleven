class_name Cast
## Who lives in Yawning Gap, who's only staying, and what they've got on.

const LOOKS := {
	# the motel, and the town
	"Nell": {"skin": "ecc0a4", "hair": "c0b4ac", "hair_style": "beehive", "coat": "1f6a66", "top": "f0e4d0", "legs": "1f6a66", "badge": 1, "shoes": "3a2430", "tall": 1.0, "ink": "8ae0d4"},
	"Norb": {"skin": "f0c8a8", "hair": "6a4630", "hair_style": "pony", "beard": "neck", "hat": "fedora", "top": "26242c", "print": "8affc8", "legs": "8a7a58", "shorts": true, "socks": "f0f0f0", "belly": 0.7, "shoes": "3a3430", "tall": 1.0, "ink": "8affc8"}, # he's only visiting
	"Walt": {"skin": "d8a284", "hair": "8a7a68", "beard": "full", "hat": "cap", "top": "6a5a4c", "legs": "3e5070", "straps": "3e5070", "belly": 0.3, "shoes": "4a3424", "tall": 1.02, "ink": "ff9a7a"},
	"Mae": {"skin": "8a5a40", "hair": "221816", "hair_style": "curlers", "hat": "scarf", "dress": "d8584e", "apron": "f4ead8", "belly": 0.5, "shoes": "f0f0f0", "tall": 0.95, "ink": "ff8a7a"},
	"Kit": {"skin": "e4b890", "hair": "241c1a", "hair_style": "short", "top": "3a5a4c", "pat": 16, "legs": "5a4438", "glasses": "c8a860", "tie": "8a2a34", "shoes": "5a3424", "tall": 1.03, "ink": "9ad88a"},
	"Lou": {"skin": "c08a66", "hair": "2a1e1a", "hair_style": "long", "hat": "sheriff", "top": "9a8456", "legs": "6a5a3c", "badge": 1, "shoes": "4a3020", "tall": 1.02, "ink": "e0c878"},
	"Doris": {"skin": "ecc0a8", "hair": "b8a0d8", "hair_style": "curlers", "dress": "a890cc", "pat": 15, "apron": "f4ecdc", "belly": 0.6, "shoes": "f0e8f0", "tall": 0.9, "ink": "d0b0ff"},
	"Maureen": {"skin": "ecc0a0", "hair": "8a8480", "hair_style": "bun", "top": "f0e8d8", "coat": "c88a28", "legs": "5a4438", "glasses": "8a5a2a", "belly": 0.5, "shoes": "4a2a20", "tall": 0.92, "ink": "ffd070"},
	"Otis": {"skin": "dca884", "hair": "2a1e18", "hair_style": "afro", "beard": "tache", "top": "a8b8c8", "legs": "3a3a4a", "tie": "7a2030", "shoes": "e8e0d0", "tall": 1.12, "ink": "a8b8ff"},
	"Bev": {"skin": "ecc0a4", "hair": "c0bab4", "hair_style": "beehive", "dress": "2f8a80", "apron": "f0ead8", "shoes": "f0f0f0", "tall": 1.0, "ink": "7ae8d8"},
	"Gil": {"skin": "e08a70", "hair": "a88858", "hair_style": "ring", "beard": "tache", "hat": "visor", "top": "e08a7a", "pat": 16, "legs": "7a9ac0", "shorts": true, "belly": 0.7, "sandals": true, "tall": 0.98, "ink": "9af0a0"},
	"Dr. Lindqvist": {"skin": "f0c8ac", "hair": "d8d0c0", "hair_style": "long", "coat": "f4f0e8", "top": "5a7ab0", "pat": 8, "legs": "5a7ab0", "shoes": "e88aa0", "tall": 1.04, "ink": "c0e0ff"},
	"Pim": {"skin": "f0bc98", "hair": "c8602a", "hair_style": "short", "hat": "bikehelmet", "top": "4a6a90", "legs": "8a7a58", "shorts": true, "socks": "f0f0f0", "shoes": "f0c040", "tall": 0.68, "ink": "ffb070"},
	"The Driver": {"skin": "9a6a4c", "hair": "8a8480", "hair_style": "ring", "beard": "tache", "hat": "cap", "top": "8aa0b8", "legs": "3a3a4a", "tie": "2a3a5a", "shoes": "2a2420", "tall": 1.0, "ink": "d0c890"},
	# with a dream each
	"Harlan": {"skin": "7a4e36", "hair": "5a5450", "beard": "full", "hair_style": "short", "top": "b83a2a", "pat": 16, "legs": "3a4a6a", "belly": 0.8, "shoes": "4a3424", "tall": 1.08, "ink": "ff9a80"},
	"Odette": {"skin": "f0c4a4", "hair": "1c1618", "hair_style": "long", "coat": "c02a2a", "top": "e8d0a8", "legs": "2a2430", "shoes": "1c1420", "tall": 1.0, "ink": "ff8a90"},
	"Professor Abara": {"skin": "6a4430", "hair": "b8b4b8", "hair_style": "afro", "coat": "6a2a50", "top": "2a3470", "legs": "3a2a3a", "glasses": "e8c040", "shoes": "3a2420", "tall": 0.95, "ink": "c0b8ff"},
	"Theo": {"skin": "e4b494", "hair": "6a5442", "hair_style": "ring", "coat": "6e4c34", "top": "e0d0b8", "legs": "6e4c34", "tie": "8a3a34", "shoes": "2a2420", "tall": 1.04, "ink": "d8c0a0"},
	"Iggy": {"skin": "ecc0a4", "hair": "d8d4d0", "hair_style": "long", "beard": "tache", "coat": "6a1430", "top": "f0e4d0", "legs": "2a1c30", "shoes": "1c1420", "tall": 1.06, "ink": "ff90b8"},
	"Small Burt": {"skin": "ecbca0", "hair": "8a7a68", "hair_style": "spike", "top": "e8e0d0", "tie": "c83a3a", "legs": "3a3a4a", "shoes": "2a2020", "tall": 0.7, "ink": "ffa07a"},
	# somebody's somebody, in somebody's dream
	"Josie": {"skin": "7a4e36", "hair": "241814", "hair_style": "afro", "top": "e8b040", "pat": 16, "legs": "3a4a6a", "badge": 1, "shoes": "e8e0d0", "tall": 1.05, "ink": "ffd080"},
	"Mr. Alvarez": {"skin": "c08a66", "hair": "e0dcd4", "hair_style": "ring", "beard": "tache", "hat": "cap", "coat": "6a7a5a", "top": "e8dcc0", "legs": "5a4a3c", "glasses": "3a2a20", "shoes": "4a3424", "tall": 0.94, "ink": "c0e0a0"},
	"Obi": {"skin": "5a3a2a", "hair": "1a1210", "hair_style": "short", "top": "3a5ab0", "pat": 8, "legs": "4a4a5a", "glasses": "e0e0e0", "shoes": "e86a3a", "tall": 1.08, "ink": "a0c0ff"},
	"Danny": {"skin": "e4b494", "hair": "8a6a4a", "hair_style": "ring", "beard": "full", "top": "5a8a5a", "pat": 16, "legs": "6a5a4a", "belly": 0.6, "shoes": "4a3424", "tall": 1.0, "ink": "b0e0a0"},
	"Joy": {"skin": "8a5a40", "hair": "e0a0c0", "hair_style": "bun", "hat": "scarf", "dress": "e06a98", "pat": 15, "belly": 0.5, "sandals": true, "tall": 0.92, "ink": "ffa0c8"},
	"Wren": {"skin": "e8b894", "hair": "7a4a2a", "hair_style": "pony", "top": "f0d890", "pat": 8, "straps": "4a6a9a", "legs": "4a6a9a", "shoes": "e0584a", "tall": 0.98, "ink": "a8d8ff"},
	"Win": {"skin": "f0ccb8", "hair": "f0ece4", "hair_style": "bun", "coat": "4a6a8a", "top": "f0e4d0", "legs": "5a5048", "shoes": "5a3c26", "tall": 0.84, "ink": "c0d8f0"},
	# who come because of what sort of place it's got to be: see visitors.gd
	"Auntie Pearl": {"skin": "8a5638", "hair": "e8e4ec", "hair_style": "bun", "dress": "e0885a", "pat": 16, "glasses": "c84a6a", "belly": 0.7, "shoes": "f0c0c8", "tall": 0.88, "ink": "ffc098"},
	"Mr. Tull": {"skin": "e8b898", "hair": "c8c4bc", "beard": "full", "hat": "cap", "coat": "3a4458", "top": "c8b48a", "legs": "4a4438", "shoes": "2a2420", "tall": 0.98, "ink": "ffd890"},
	"Nurse Adeyemi": {"skin": "5a3a2a", "hair": "2a2028", "hair_style": "bun", "dress": "5a9ab8", "apron": "f4f0e8", "badge": 1, "shoes": "f0f0f0", "tall": 1.02, "ink": "a0e0f0"},
	"The Duchess": {"skin": "f4d4c4", "hair": "e8e0f0", "hair_style": "beehive", "dress": "8a3a78", "pat": 15, "glasses": "e8c848", "belly": 0.4, "shoes": "e8c848", "tall": 1.06, "ink": "f0a8e0"},
	"Monsieur Plume": {"skin": "ecc0a0", "hair": "1c1618", "hair_style": "short", "beard": "tache", "coat": "3a2a4a", "top": "f4ecdc", "legs": "3a2a4a", "tie": "d8a83a", "shoes": "1c1420", "tall": 1.0, "ink": "d8c0ff"},
	"Lord Small-Hours": {"skin": "e8c0a8", "hair": "b8a890", "hair_style": "ring", "beard": "tache", "coat": "1f2a4a", "top": "f0ece0", "legs": "1f2a4a", "tie": "c83a4a", "belly": 0.2, "shoes": "141420", "tall": 1.12, "ink": "a8bcf0"},
	# only staying
	"Mavis": {"skin": "f0ccb8", "hair": "d8d4cc", "hair_style": "curlers", "dress": "a84a58", "pat": 15, "glasses": "6a3424", "belly": 0.3, "shoes": "e8a0b0", "tall": 0.86, "ink": "ffa8b8"},
	"Leon": {"skin": "6a4430", "hair": "1c1412", "hair_style": "short", "beard": "tache", "top": "3a5a8a", "pat": 8, "legs": "3a5a8a", "shorts": true, "sleeves": false, "belly": 0.5, "glasses": "e8c030", "sandals": true, "socks": "6a4430", "tall": 1.12, "ink": "8ac0ff"},
	"Flo": {"skin": "f0c4a4", "hair": "c8602a", "hair_style": "long", "hat": "straw", "top": "c8b080", "legs": "7a6a44", "shoes": "5a3c26", "tall": 1.0, "ink": "ffb070"},
	"Aldo": {"skin": "d8705a", "hair": "2a201c", "hair_style": "ring", "top": "e8dcc0", "legs": "b8a888", "shorts": true, "belly": 0.6, "sandals": true, "tall": 0.98, "ink": "ff9a80"},
	"June": {"skin": "ecc8a8", "hair": "1a1414", "hair_style": "short", "dress": "5a5a3a", "pat": 15, "shoes": "2a2020", "tall": 0.9, "ink": "d0d0a0"},
	"Cal": {"skin": "e0b090", "hair": "241a16", "hair_style": "afro", "top": "8a7050", "legs": "5a5a6a", "shoes": "d0d0d0", "tall": 1.02, "ink": "90b0e0"},
	"Reggie": {"skin": "7a4e36", "hair": "e0dcd4", "hair_style": "ring", "beard": "tache", "coat": "f0c830", "top": "e8dcc0", "legs": "f0c830", "tie": "e8a020", "shoes": "f8f0e0", "tall": 1.02, "ink": "ffe050"},
	"Vera": {"skin": "ecc0a4", "hair": "3a261e", "hair_style": "pony", "top": "f0e4d0", "straps": "7a3038", "legs": "7a3038", "shoes": "3a2420", "tall": 0.98, "ink": "e0a0a8"},
	"Dotty": {"skin": "f4c8b8", "hair": "d8d4d8", "hair_style": "bun", "hat": "mask", "dress": "b8a0e0", "pat": 15, "belly": 1.0, "jowl": 0.8, "shoes": "f0a0c0", "tall": 0.93, "ink": "d8b8ff"},
	"Imani": {"skin": "8a5638", "hair": "3a7a3a", "hair_style": "beehive", "dress": "4a7a3a", "glasses": "e08a30", "shoes": "8a5a30", "tall": 0.98, "ink": "a0e080"},
	"Sol": {"skin": "b88058", "hair": "7a7068", "beard": "full", "hat": "straw", "top": "8a7048", "legs": "5a4c38", "shoes": "4a3424", "tall": 1.0, "ink": "d8c090"},
	"Burt": {"skin": "ecbca0", "hair": "8a7a68", "hair_style": "spike", "top": "e85a3a", "pat": 16, "legs": "d8c8a0", "shorts": true, "sandals": true, "tall": 1.08, "ink": "ff8a5a"},
	# in on the bus, for the afternoon: see favors/tour.gd
	"Bernice": {"skin": "e8b898", "hair": "b84a3a", "hair_style": "bun", "hat": "visor", "top": "f0d060", "pat": 15, "legs": "4a6a9a", "belly": 0.4, "shoes": "f0f0f0", "tall": 0.94, "ink": "ffe07a"},
	"Hal": {"skin": "7a4e36", "hair": "d8d4cc", "hair_style": "ring", "top": "5aa0c8", "pat": 15, "legs": "c8b890", "shorts": true, "socks": "f0f0f0", "belly": 0.7, "sandals": true, "tall": 1.05, "ink": "8ad0ff"},
	"Wendell": {"skin": "f0ccb0", "hair": "4a3a30", "hair_style": "short", "hat": "straw", "coat": "8a9a6a", "top": "f0e8d8", "legs": "6a6048", "glasses": "3a2a20", "shoes": "5a3c26", "tall": 0.98, "ink": "c8e090"},
	# who it remembers
	"Ada": {"skin": "ecc0a0", "hair": "4a3428", "hair_style": "bun", "dress": "3a3a5a", "apron": "f4ecdc", "badge": 1, "belly": 0.3, "shoes": "1c1420", "tall": 0.94, "ink": "ffe0a0"},
	"Clive": {"skin": "f0c8b0", "hair": "c8c4d0", "hair_style": "ring", "hat": "cap", "coat": "5a4a8a", "top": "f0e8d8", "tie": "d8a83a", "legs": "5a4a8a", "shoes": "2a2030", "tall": 0.36, "ink": "b8a0f0"},
	"The Lamplighter": {"skin": "c08a66", "hair": "3a2a20", "hair_style": "short", "beard": "full", "hat": "cap", "coat": "4a4a3a", "top": "d8c8a0", "legs": "3a3428", "shoes": "2a2018", "tall": 1.1, "ink": "ffd880"},
	"Mr. Tuttle": {"skin": "f0c4a4", "hair": "8a6a4a", "hair_style": "ring", "beard": "tache", "coat": "7a5a3a", "top": "f0e8d8", "tie": "2a6a5a", "legs": "7a5a3a", "belly": 0.6, "shoes": "2a1c14", "tall": 0.96, "ink": "e0b890"},
	"The Misses Pell": {"skin": "f4d0bc", "hair": "b06a3a", "hair_style": "bun", "dress": "8a4a7a", "pat": 15, "shoes": "2a2030", "tall": 0.92, "ink": "f0a8e0"}}

## People who are things: [the prop, how high its face is, how much of it to show, options]
const THINGS := {"The Sea": ["x_sea", 1.4, 2.2], "The Tide": ["x_tide", 0.5, 1.3], "The Full Moon": ["x_moon", 1.6, 2.0], "The Sun": ["x_sun", 1.5, 2.2], "A Star": ["x_star", 0.3, 0.9], "Winter": ["x_winter", 1.95, 1.4], "The List": ["x_list", 1.25, 1.3], "Biscuit": ["d_dog", 0.72, 1.0], "Sunny": ["d_sunny", 1.1, 2.6], "The Bell": ["d_bell", 1.6, 4.2], "The Sock": ["d_sock", 1.3, 2.4], "The Clerk": ["d_clerk", 1.7, 2.6], "The Prompter": ["d_swan", 1.6, 3.0],
	"The Moon": ["d_littlemoon", 0.6, 1.8], "The Boots": ["d_boot", 1.5, 6.0], "The Squirrel": ["d_squirrel", 2.6, 4.4], "The Operator": ["d_operator", 1.6, 2.6], "The Case": ["d_smallcase", 0.5, 1.6], "The Cart": ["d_cart", 0.8, 2.2],
	"The Sheep": ["d_sheep", 1.0, 1.9, {"n": 4, "hat": 1}], "Sheep 2": ["d_sheep", 1.0, 1.9, {"n": 2, "hat": 2}], "Sheep 3": ["d_sheep", 1.0, 1.9, {"n": 3, "hat": 3}], "Sheep 5": ["d_sheep", 1.0, 1.9, {"n": 5, "hat": 2}],
	"The Whale": ["d_whaletail", 11.0, 22.0], "The Eleventh Sheep": ["d_sheep", 1.0, 1.9, {"n": 11, "hat": 1}], "The Cherries": ["d_fruit", 0.8, 2.6, {"n": 0}], "The Grapes": ["d_fruit", 1.0, 2.6, {"n": 1}], "The Pineapple": ["d_fruit", 0.6, 2.4, {"n": 2}],
	"The Canyon": ["d_wobbler", 1.3, 4.0], "The Left Mitten": ["d_mitten", 1.0, 2.2, {"face": 1}], "The Right Mitten": ["d_mitten", 1.0, 2.2, {"face": 1, "c": "d8404a"}], "The Host": ["d_host", 1.8, 2.0], "The Judges": ["d_judge", 1.8, 2.2],
	"The Librarian": ["d_librarian", 8.4, 5.4], "The Smallest Mountain": ["d_peak", 1.3, 3.4], "The Foreman": ["d_foreman", 1.5, 2.2], "The Cashier": ["d_cloud", 1.8, 2.4, {"c": "c8d4f0", "hat": 1}], "The Little Cloud": ["d_cloud", 1.8, 2.4, {"c": "f0f2fa"}], "The Thunder": ["d_cloud", 1.8, 2.4, {"c": "5a4a88"}], "The Groom": ["d_sugar", 1.75, 1.6, {"n": 0}], "The Bride": ["d_sugar", 1.75, 1.6, {"n": 1}],
	# from the cabins
	"Dad": ["p_dad", 2.6, 2.6], "Number Nine": ["p_nine", 2.7, 2.2], "The Poodle": ["p_poodle", 1.3, 1.8], "Get Well Soon": ["p_getwell", 2.45, 2.2], "The Long One": ["p_long", 3.1, 2.0], "The Pin": ["p_pin", 1.5, 1.7], "The Helium": ["p_tank", 1.2, 2.2], "A Small Balloon": ["p_balloon", 2.3, 1.7, {"c": "f0c040", "n": 1}],
	"The Lighthouse": ["m_lighthouse", 1.5, 2.6], "Tuesday": ["m_day", 1.2, 1.9, {"n": 2}], "Sunday": ["m_day", 1.3, 1.9, {"n": 0}], "Monday": ["m_day", 1.2, 1.9, {"n": 1}], "Wednesday": ["m_day", 1.2, 1.9, {"n": 3}], "Thursday": ["m_day", 1.2, 1.9, {"n": 4}], "Friday": ["m_day", 1.3, 2.1, {"n": 5}], "Saturday": ["m_day", 1.3, 1.9, {"n": 6}],
	"The General": ["m_general", 2.0, 1.7], "The Next Man": ["m_general", 2.0, 1.7, {"bird": 0}], "The Major": ["m_pigeon", 0.8, 1.3, {"medal": 1}], "The Corporal": ["m_pigeon", 0.8, 1.3, {"n": 1}], "The Private": ["m_pigeon", 0.8, 1.3, {"n": 2}], "The Baker": ["m_pigeon", 0.8, 1.3, {"n": 1}],
	"Mrs. Fog": ["m_fog", 1.4, 1.9], "The Foghorn": ["m_horn", 2.2, 4.6, {"c": "e8a03a"}], "The Painter": ["m_pigeon", 0.8, 1.3, {"n": 1}], "The Traffic Light": ["m_traffic", 2.0, 2.4], "The Umbrella": ["m_umbrella", 1.3, 2.4], "The Sofa": ["m_sofa", 0.8, 2.6, {"c": "8a5ac0"}], "A Drop": ["m_drop", 0.6, 1.4, {"c": "8ae0ff", "face": 1}],
	"The Echo": ["m_echo", 1.3, 2.0], "The Snowman": ["m_snowman", 1.5, 2.1], "The Sandman": ["m_sandman", 1.5, 2.1], "Gravy": ["cat", 0.35, 1.0], "The Kettle": ["h_kettle", 0.55, 1.4], "The Chandelier": ["h_lowlight", 0.95, 1.6], "Nobody": ["h_nobody", 1.6, 1.3], "The Small Door": ["h_smalldoor", 0.75, 1.3], "Six And A Bit": ["h_number", 0.8, 1.5], "Somebody's Shadow": ["h_shadow", 1.55, 1.1], "The Snail": ["m_snail", 0.4, 1.3],
	"The Moth": ["d_moth", 1.9, 2.6], "The Clock": ["d_hub", 2.7, 3.8], "The Largest Pear": ["d_grandpear", 4.8, 6.4], "The Proctor": ["d_proctor", 3.0, 4.0], "The Mayor": ["d_mayor", 1.4, 2.4],
	"The Comet": ["d_regular", 1.4, 2.2, {"n": 0}], "The Satellite": ["d_regular", 1.3, 2.6, {"n": 1}], "The Small Moon": ["d_regular", 1.15, 2.2, {"n": 2}], "Somebody From Further Out": ["d_regular", 1.5, 2.4, {"n": 3}],
	"The Press": ["d_newspress", 1.9, 3.4], "The Penguin": ["d_rider", 1.4, 1.7, {"n": 0}], "The Cactus": ["d_rider", 1.4, 1.8, {"n": 1}], "The Deckchair": ["d_rider", 1.2, 1.7, {"n": 2}], "The Owl": ["d_rider", 1.4, 1.6, {"n": 3}],
	"The Attendant": ["d_attendant", 1.6, 1.8], "The Punchline": ["d_late", 1.15, 1.7, {"n": 0}], "Tuesday's Sleep": ["d_late", 1.15, 1.7, {"n": 1}], "The Right Thing To Say": ["d_late", 1.1, 1.7, {"n": 2}],
	"The Heron": ["d_heron", 18.8, 7.0], "The Zipper": ["d_zip", 1.6, 4.4], "The Other One": ["d_friend", 7.2, 16.0],
	"The Little Pancake": ["d_littlecake", 0.8, 1.3]}
const INKS := {"Clive": "b8a0f0", "The Sea": "90e0f0", "The Tide": "b0f0ff", "The Full Moon": "fff0c0", "The Sun": "ffc860", "A Star": "ffe890", "Winter": "d0e4ff", "The List": "fff0c8", "Biscuit": "ffc070", "Sunny": "ffd840", "The Bell": "ffe0a0", "The Sock": "ffb0c0", "The Clerk": "a0e0b0", "The Prompter": "fff0f0", "The Moon": "fff0c0", "The Boots": "a0b8e8", "The Squirrel": "ffc060", "The Operator": "90f0c0", "The Case": "ffa0a0", "Room 11": "c8b0ff", "The Cart": "b0d0e0", "The Whale": "90c0ff", "The Eleventh Sheep": "f0f0e0", "The Cherries": "ff8a9a", "The Grapes": "d0a0ff", "The Pineapple": "ffe060",
	"The Canyon": "ff9ac8", "The Left Mitten": "ff9080", "The Right Mitten": "ffa8a0", "The Host": "ff9ad8", "The Judges": "ffe0a0",
	"The Librarian": "a0e8c8", "The Smallest Mountain": "f0d0c0", "The Foreman": "ff9a88", "The Cashier": "b8d0ff", "The Little Cloud": "e0e8ff", "The Thunder": "c8b0ff", "The Groom": "c8c0e8", "The Bride": "ffd0dc",
	"The Moth": "ffe0b0", "The Clock": "ffe08a", "The Largest Pear": "d8f080", "The Proctor": "f0c0a0", "The Mayor": "b0e080", "The Comet": "a0ecff", "The Satellite": "ffe8a0", "The Small Moon": "e8e0d0", "Somebody From Further Out": "90f0b8",
	"The Press": "a8d8d8", "The Penguin": "a8c8ff", "The Cactus": "90e090", "The Deckchair": "ffe070", "The Owl": "e8c8a0", "The Attendant": "ff9aa0", "The Punchline": "ffd890", "Tuesday's Sleep": "c8b8ff", "The Right Thing To Say": "ffffff",
	"The Heron": "a8c8ff", "The Zipper": "ffd070", "The Other One": "c8e890",
	"The Lighthouse": "ffe090", "Tuesday": "ffa080", "Sunday": "ffd070", "Monday": "a0b0d0", "Wednesday": "a0d8a0", "Thursday": "c0a8f0", "Friday": "ff98c0", "Saturday": "80dce8", "The General": "90d0b8", "The Next Man": "a0c0b0", "The Major": "c0c0e0", "The Corporal": "d8c8d8", "The Private": "a8b8d8", "The Baker": "f0c8a0",
	"Dad": "ff9a8a", "Number Nine": "ffe070", "The Poodle": "ffa0d0", "Get Well Soon": "a0f0e0", "The Long One": "a0f080", "The Pin": "90d0ff", "The Helium": "ffa8d0", "A Small Balloon": "ffe080",
	"Mrs. Fog": "d8e8f4", "The Foghorn": "f0b860", "The Painter": "e0d0e0", "The Traffic Light": "ffe060", "The Umbrella": "ff98a8", "The Sofa": "c8a0f0", "A Drop": "90e4ff", "The Echo": "ffe8c8", "The Snowman": "e8f0ff", "The Sandman": "f0d898", "The Snail": "e0a088", "The Kettle": "ff9a88", "The Chandelier": "ffeab0", "Nobody": "c8b8d8", "The Small Door": "ffd860", "Six And A Bit": "c8a8ff", "Somebody's Shadow": "a898e8", "Gravy": "f0c090",
	"The Little Pancake": "ffcf90"}


static func look(who: String) -> Dictionary:
	if who == "You": return G.looks if not G.looks.is_empty() else Maker.usual()
	return LOOKS.get(who, {})


static func called(who: String) -> String:
	return (G.called if G.called != "" else "You") if who == "You" else who


static func ink(who: String) -> Color:
	if who == "You": return UI.TEAL
	return Color(INKS.get(who, LOOKS.get(who, {}).get("ink", "f0d8c8")))
