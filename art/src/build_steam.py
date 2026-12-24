"""Makes the pictures for the Steam library out of the title painting and the neon lettering.

    pip install pillow fonttools brotli
    python art/src/build_steam.py concept-art/titles/01-skyfish.jpg      (from the branch concept-art)
"""
import io, os, sys
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..')
OUT = os.path.join(ROOT, 'release/steam-art/')
src = Image.open(sys.argv[1]).convert('RGB')
W, H = src.size
font = TTFont(os.path.join(ROOT, 'game/fonts/neon.woff2'))
font.flavor = None
NEON = io.BytesIO()
font.save(NEON)


def crop(w, h, cx, cy, tall=1.0):
    """A piece of the painting round cx, cy (0 to 1), `tall` of its height."""
    ch = H * tall
    cw = ch * w / h
    if cw > W: cw, ch = W, W * h / w
    x = min(max(cx * W - cw / 2, 0), W - cw)
    y = min(max(cy * H - ch / 2, 0), H - ch)
    return src.crop((int(x), int(y), int(x + cw), int(y + ch))).resize((w, h), Image.LANCZOS)


def neon(size, px, at):
    NEON.seek(0)
    f = ImageFont.truetype(NEON, px)
    m = Image.new('L', size, 0)
    for i, line in enumerate(('Checkout', 'Is at Eleven')):
        ImageDraw.Draw(m).text((at[0] + i * px * 0.2, at[1] + i * px * 0.86), line, font=f, fill=255)
    out = Image.new('RGBA', size, (255, 50, 86, 0))
    for r, k in ((0.28, 1.2), (0.1, 1.2), (0.04, 1.3)):
        c = Image.new('RGBA', size, (255, 50, 86, 255))
        c.putalpha(m.filter(ImageFilter.GaussianBlur(px * r)).point(lambda v: min(255, int(v * k))))
        out = Image.alpha_composite(out, c)
    c = Image.new('RGBA', size, (255, 236, 230, 255))
    c.putalpha(m)
    return Image.alpha_composite(out, c)


def lettered(im, px, at):
    return Image.alpha_composite(im.convert('RGBA'), neon(im.size, px, at)).convert('RGB')


def dark_below(im, k):
    g = Image.new('L', (1, im.height))
    for y in range(im.height): g.putpixel((0, y), int(255 * k * max(0.0, y / im.height - 0.5) * 2))
    im.paste(Image.new('RGB', im.size, (4, 16, 26)), (0, 0), g.resize(im.size))
    return im


lettered(dark_below(crop(600, 900, 0.75, 0.5), 0.6), 118, (46, 620)).save(OUT + 'cover.png')
lettered(crop(920, 430, 0.5, 0.35), 98, (30, 20)).save(OUT + 'header.png')
crop(1920, 620, 0.5, 0.4).save(OUT + 'hero.png')
sign = neon((1200, 560), 190, (90, 60))
sign.crop(sign.getbbox()).save(OUT + 'logo.png')
crop(256, 256, 0.69, 0.23, 0.42).save(OUT + 'icon.png')
