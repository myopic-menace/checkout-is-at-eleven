"""Makes the paintings ready for the game. They were painted by ChatGPT and live on the branch concept-art.

    git archive origin/concept-art concept-art | tar -x -C /tmp/ca
    python art/src/build_art.py /tmp/ca/concept-art
"""
import glob, os, sys
from PIL import Image

SRC = sys.argv[1]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game/art')
os.makedirs(OUT, exist_ok=True)


def save(path, name, size, mode='RGB', quality=86):
    im = Image.open(path).convert(mode)
    im.thumbnail(size, Image.LANCZOS)
    im.save(os.path.join(OUT, name + '.webp'), quality=quality, method=6)


bare = lambda p: os.path.splitext(os.path.basename(p))[0].split('-', 1)[1]
for p in glob.glob(SRC + '/portraits/*.jpg'): save(p, 'face-' + bare(p), (384, 384))
for p in glob.glob(SRC + '/faces/*.png'):  # <name>-calm.png and <name>-surprised.png
    n = os.path.splitext(os.path.basename(p))[0]
    save(p, 'face-' + n.replace('-calm', '').replace('-surprised', '-wow'), (384, 384))
# What shows while a place or a dream opens. Two paintings were made of some of them: the one that's used.
VIEWS = {'main-street': 'places/01-main-street', 'lobby': 'places/02-motel-lobby', 'diner': 'places/03-diner-sunrise', 'overlook': 'places/04-town-overlook', 'night': 'places/01-night-court', 'laundry-room': 'places/03-laundry',
         'gift-shop': 'places/05-gift-shop', 'edge': 'places/07-edge-of-town', 'corridor': 'places/08-corridor', 'breakfast': 'places/05-breakfast-mountains', 'luggage': 'places/06-suitcase-city', 'laundry': 'places/07-cathedral-laundry',
         'dog': 'places/08-endless-lawn', 'phones': 'places/09-telephone-forest', 'opera': 'places/10-lamp-opera'}
for n, p in VIEWS.items(): save(SRC + '/' + p + '.jpg', 'view-' + n, (1920, 1080), quality=80)
for p in glob.glob(SRC + '/postcards/*.jpg'): save(p, 'card-' + bare(p), (1200, 800), quality=82)
for p in glob.glob(SRC + '/objects/*.png'): save(p, 'keep-' + bare(p), (320, 320), 'RGBA')
save(SRC + '/titles/01-skyfish.jpg', 'title', (2560, 1440), quality=86)
