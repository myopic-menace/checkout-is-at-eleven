"""Makes the paintings ready for the game. They were painted by ChatGPT and live on the branch concept-art.

    git archive origin/concept-art concept-art | tar -x -C /tmp/ca
    python art/src/build_art.py /tmp/ca/concept-art
    python art/src/build_art.py /tmp/ca/concept-art balloon lift    (only those dreams)
"""
import glob, os, sys
import colorsys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

SRC = sys.argv[1]
ONLY = sys.argv[2:]
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../game/art')
os.makedirs(OUT, exist_ok=True)


def save(path, name, size, mode='RGB', quality=86):
    if ONLY and name[5:] not in ONLY: return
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
for n, p in {'rabbit': 'titles/02-rabbit-key', 'drift': 'titles/03-drift', 'rain': 'titles/04-rain-check', 'main': 'places/04-main-street'}.items(): save(SRC + '/' + p + '.jpg', 'title-' + n, (1920, 1080), quality=80)


# The second lot of dreams: the painting, and which bit of it is in the snow globe it leaves behind (middle and width, out of 1).
DREAMS = {'tide': ('07-low-tide', 0.42, 0.40, 0.50), 'train': ('08-night-train', 0.80, 0.34, 0.40), 'mountain': ('10-bedsheet-mountain', 0.62, 0.40, 0.52), 'jelly': ('12-jelly-canyon', 0.77, 0.42, 0.48),
          'roller': ('16-roller-valley', 0.42, 0.52, 0.46), 'gameshow': ('29-desert-game-show', 0.66, 0.52, 0.52),
          'library': ('17-library-cliffs', 0.36, 0.30, 0.46), 'choir': ('30-mountain-choir', 0.74, 0.32, 0.46), 'quarry': ('13-quiet-quarry', 0.56, 0.36, 0.48), 'weather': ('19-weather-market', 0.80, 0.40, 0.44),
          'cake': ('24-cake-city', 0.70, 0.36, 0.52), 'golf': ('23-mountain-golf', 0.24, 0.30, 0.42),
          'socks': ('11-sock-desert', 0.70, 0.28, 0.44), 'clock': ('21-lake-clock', 0.50, 0.52, 0.56), 'pears': ('09-pear-orchard', 0.24, 0.32, 0.40), 'exam': ('22-field-exam', 0.60, 0.42, 0.56),
          'garden': ('20-vegetable-garden', 0.80, 0.50, 0.50), 'orbit': ('14-breakfast-orbit', 0.56, 0.36, 0.50),
          'balloon': ('18-balloon-traffic', 0.34, 0.34, 0.50), 'lift': ('26-sky-elevator', 0.56, 0.42, 0.50), 'museum': ('25-ordinary-museum', 0.70, 0.52, 0.48), 'beacon': ('27-cloud-lighthouse', 0.80, 0.32, 0.40),
          'china': ('15-china-marsh', 0.36, 0.38, 0.52), 'bag': ('28-sleeping-bag', 0.38, 0.52, 0.52)}


def globe(path, name, cx, cy, wide):
    im = Image.open(path).convert('RGB')
    w, h = im.size
    r = wide * w / 2
    x, y = min(max(cx * w, r), w - r), cy * h
    if r * 2 > h: r = h / 2
    y = min(max(y, r), h - r)
    d = 520
    pic = im.crop((int(x - r), int(y - r), int(x + r), int(y + r))).resize((d, d), Image.LANCZOS)
    pic = pic.point(lambda v: min(255, int(v * 1.12)))
    ball = Image.new('L', (d, d))
    ImageDraw.Draw(ball).ellipse((4, 4, d - 4, d - 4), fill=255)
    dark = Image.new('L', (d, d), 90)  # darker towards the rim, the way glass is
    ImageDraw.Draw(dark).ellipse((26, 14, d - 26, d - 40), fill=255)
    pic = ImageChops.multiply(pic, Image.merge('RGB', [dark.filter(ImageFilter.GaussianBlur(34))] * 3))
    out = Image.new('RGBA', (640, 640))
    q = ImageDraw.Draw(out)
    q.polygon([(150, 520), (490, 520), (530, 628), (110, 628)], fill='#4a2818')
    q.polygon([(150, 520), (330, 520), (300, 628), (110, 628)], fill='#6e4026')
    q.rectangle((144, 508, 496, 530), fill='#d8a858')
    q.rectangle((106, 612, 534, 632), fill='#c08c44')
    out.paste(pic, (60, 6), ball)
    shine = Image.new('L', (640, 640))
    s = ImageDraw.Draw(shine)
    s.ellipse((150, 70, 240, 130), fill=110)
    s.arc((74, 20, 566, 512), 20, 80, fill=130, width=12)
    shine = shine.filter(ImageFilter.GaussianBlur(9))
    out.paste(Image.new('RGBA', out.size, '#fff6e0'), (0, 0), ImageChops.multiply(shine, out.getchannel('A')))
    q.ellipse((62, 8, 578, 524), outline='#f0dcb0', width=4)
    out.resize((320, 320), Image.LANCZOS).save(os.path.join(OUT, name + '.webp'), quality=88, method=6)


def sock(n, name):
    """One of a pair. The other one's in a dream."""
    c = lambda h, s, v: tuple(int(q * 255) for q in colorsys.hsv_to_rgb(h % 1, s, v))
    a, b = c(n * .137 + .02, .55, .66), c(n * .137 + .45, .2, .86)
    shape = Image.new('L', (640, 640))
    q = ImageDraw.Draw(shape)
    q.rounded_rectangle((190, 50, 370, 430), 36, fill=255)
    q.rounded_rectangle((190, 350, 530, 560), 100, fill=255)
    body = Image.new('RGB', (640, 640), a)
    d = ImageDraw.Draw(body)
    if n % 3 == 0:
        for i in range(6): d.rectangle((0, 130 + i * 56, 640, 156 + i * 56), fill=b)
    elif n % 3 == 1:
        for i in range(40): d.ellipse((150 + i % 6 * 70 + (i // 6 % 2) * 34, 140 + i // 6 * 62, 180 + i % 6 * 70 + (i // 6 % 2) * 34, 170 + i // 6 * 62), fill=b)
    else:
        for i in range(8): d.line([(k * 40, 130 + i * 62 + (26 if k % 2 else -26)) for k in range(17)], fill=b, width=16)
    d.rectangle((0, 0, 640, 112), fill=b)
    d.ellipse((440, 340, 640, 580), fill=b)  # the toe
    d.ellipse((150, 440, 290, 600), fill=b)  # and the heel
    ribs = Image.new('L', (640, 640), 255)
    for i in range(0, 640, 10): ImageDraw.Draw(ribs).line((i, 0, i + 14, 640), fill=205, width=3)
    grain = Image.effect_noise((640, 640), 46).filter(ImageFilter.GaussianBlur(2.2)).point(lambda v: min(255, 160 + int(v * .7)))
    warm = Image.merge('RGB', [ribs.point(lambda v: v), ribs.point(lambda v: int(v * .95)), ribs.point(lambda v: int(v * .82))])
    body = ImageChops.multiply(ImageChops.multiply(body, warm), Image.merge('RGB', [grain] * 3))
    lit = Image.new('L', (640, 640), 100)
    ImageDraw.Draw(lit).ellipse((170, 20, 400, 480), fill=255)
    ImageDraw.Draw(lit).ellipse((230, 350, 520, 500), fill=255)
    body = ImageChops.multiply(body, Image.merge('RGB', [lit.filter(ImageFilter.GaussianBlur(40))] * 3))
    out = Image.new('RGBA', (640, 640))
    out.paste(Image.new('RGB', out.size, '#3a2230'), (0, 0), shape.filter(ImageFilter.MaxFilter(9)))
    out.paste(body, (0, 0), shape)
    out.resize((320, 320), Image.LANCZOS).save(os.path.join(OUT, name + '.webp'), quality=88, method=6)


for i, (n, (p, x, y, w)) in enumerate(DREAMS.items()):
    if ONLY and n not in ONLY: continue
    save(SRC + '/dreams/' + p + '.jpg', 'view-' + n, (1920, 1080), quality=80)
    globe(SRC + '/dreams/' + p + '.jpg', 'keep-globe-' + n, x, y, w)
    sock(i, 'keep-sock-' + n)

# Who comes once it's got about that there's such a thing as a night off. Painted as rooms, and a bit less wide, so they're cut to fit.
for n, (p, x, y, w) in {'sea': ('01-tide-table', 0.44, 0.52, 0.44), 'moon': ('08-lunar-moths', 0.68, 0.26, 0.40), 'winter': ('05-snow-day', 0.44, 0.48, 0.44), 'you': ('14-little-city', 0.54, 0.40, 0.46)}.items():
    if ONLY and n not in ONLY: continue
    im = Image.open(SRC + '/dream-rooms/' + p + '.jpg').convert('RGB')
    im.crop((0, 80, 1536, 944)).resize((1920, 1080), Image.LANCZOS).save(os.path.join(OUT, 'view-' + n + '.webp'), quality=80, method=6)
    globe(SRC + '/dream-rooms/' + p + '.jpg', 'keep-globe-' + n, x, y, w)


def form(name):
    """In triplicate. It's been round everybody."""
    from PIL import ImageFont
    f = lambda n, s: ImageFont.truetype(os.path.join(OUT, '../fonts', n + '.ttf'), s)
    out = Image.new('RGBA', (640, 640))
    for i, (c, a) in enumerate([('#e8b0b8', 9), ('#f0dc98', 4), ('#f6eeda', -3)]):
        page = Image.new('RGBA', (430, 560), c)
        q = ImageDraw.Draw(page)
        if i == 2:
            q.text((215, 46), 'LATE CHECKOUT', font=f('bold', 42), fill='#5a3a30', anchor='mm')
            for y in range(94, 214, 38): q.line((36, y + 26, 394, y + 26), fill='#b8a890', width=2)
            q.ellipse((300, 440, 420, 540), fill='#d8dcd0')  # that's the sea
            q.ellipse((312, 450, 408, 528), fill='#e6e6d8')
            for k, (who, x, y, s, col) in enumerate([('Tired.', 52, 126, 34, '#2a3a7a'), ('Walt', 40, 236, 36, '#2a3a7a'), ('Otis', 170, 226, 40, '#7a2a4a'), ('Bev x', 290, 240, 36, '#c03a4a'), ('Pim', 48, 290, 44, '#2a6a4a'), ('Pim', 330, 296, 30, '#2a6a4a'),
                                                    ('Doris', 160, 292, 36, '#4a3a7a'), ('Nell', 246, 328, 38, '#2a3a7a'), ('Mae', 60, 350, 40, '#8a4a20'), ('June', 160, 376, 30, '#2a2a2a'), ('Lou', 306, 380, 40, '#2a5a3a'), ('Kit', 48, 410, 36, '#a03a8a'), ('Gil', 128, 424, 36, '#2a3a7a'), ('Mavis', 214, 424, 34, '#6a3a2a')]):
                q.text((x, y), who, font=f('hand', s), fill=col, anchor='lm')
            for x in (58, 92): q.ellipse((x, 470, x + 28, 520), fill='#7a5a40')  # and that's a hoof
            stamp = Image.new('RGBA', (300, 90))
            z = ImageDraw.Draw(stamp)
            z.rounded_rectangle((4, 4, 296, 86), 10, outline='#c02a2ae0', width=7)
            z.text((150, 46), 'GRANTED', font=f('bold', 52), fill='#c02a2ae0', anchor='mm')
            stamp = stamp.rotate(14, expand=True, resample=Image.BICUBIC)
            page.alpha_composite(stamp, (118, 100))
        page = page.rotate(a, expand=True, resample=Image.BICUBIC)
        out.alpha_composite(page, ((640 - page.width) // 2 + (2 - i) * 14, (640 - page.height) // 2))
    edge = Image.new('RGBA', out.size, '#3a2230')
    edge.putalpha(out.getchannel('A').filter(ImageFilter.MaxFilter(9)))
    edge.alpha_composite(out)
    edge.resize((320, 320), Image.LANCZOS).save(os.path.join(OUT, name + '.webp'), quality=90, method=6)


if not ONLY or 'lateform' in ONLY: form('keep-lateform')
