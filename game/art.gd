class_name Art
## The paintings: the title, the places and the postcards.
## They were painted by ChatGPT. art/src/build_art.py makes them ready for the game.

## Kept hold of for a while: a painting that nobody holds is gone before it is drawn.
static var _held := {}
const HOLD := 48


static func pic(name_: String) -> Texture2D:
	var t: Texture2D = _held.get(name_)
	if t == null:
		var path := "res://art/%s.webp" % name_
		if not ResourceLoader.exists(path): return null
		t = load(path)
	_held.erase(name_)
	_held[name_] = t # the newest is last
	if _held.size() > HOLD: _held.erase(_held.keys()[0])
	return t


static func let_go() -> void: _held = {}
