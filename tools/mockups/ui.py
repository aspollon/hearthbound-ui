# Renders the in-game screen the way Hearthbound UI lays it out: the add-on's own textures (read from its BLPs),
# placed with the stock 3.3.5 frame positions and the add-on's anchors and sizes, at UI scale 1080/768.
import struct, os
import numpy as np
DARK = os.environ.get('HB_DARK') == '1'
INK = (236, 222, 190) if DARK else (61, 36, 15)
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
MEDIA = '/home/claude/hbui/Media/'
S = 1080 / 768; UIW = 1920 / S
FB = '/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'; FR = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
UV = {}
for line in open('/home/claude/hbui/Core.lua').read().split('HB.UV = {')[1].split('\n}')[0].splitlines():
    if '=' in line:
        k, v = line.split('=', 1); UV[k.strip()] = [float(x) for x in v.strip().strip(',').strip('{} ').split(',')]
_cache = {}
def blp(name):
    if name in _cache: return _cache[name]
    d = open(MEDIA + name + '.blp', 'rb').read()
    w, h = struct.unpack('<II', d[12:20]); off = struct.unpack('<16I', d[20:84])[0]
    b, g, r, a = Image.frombytes('RGBA', (w, h), d[off:off + w * h * 4]).split()
    im = Image.merge('RGBA', (r, g, b, a))
    if DARK and name not in ('BarFill',): im = night(im)
    _cache[name] = im; return im
def night(im):
    # dark mode as the add-on would tint it: wood and metal at ~55 %, a little cooler; parchment to dark leather
    a = np.asarray(im).astype(np.float32) / 255; rgb = a[..., :3]
    mx = rgb.max(-1); mn = rgb.min(-1); sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-4), 0)
    paper = np.clip((mx - 0.62) / 0.2, 0, 1) * np.clip((0.5 - sat) / 0.2, 0, 1)
    wood = rgb * np.array([0.52, 0.54, 0.6])
    lum = (rgb @ np.array([0.3, 0.59, 0.11]))[..., None]
    leather = np.array([0.16, 0.12, 0.10]) + (lum - 0.75) * np.array([0.35, 0.3, 0.27])
    out = wood * (1 - paper[..., None]) + leather * paper[..., None]
    a[..., :3] = np.clip(out, 0, 1)
    return Image.fromarray((a * 255).astype(np.uint8), 'RGBA')
def tex(name, u0=0, u1=1, v0=0, v1=1):
    """The used box of a medium (its UV), optionally a part of it in fractions."""
    im = blp(name); b = UV.get(name, [0, 1, 0, 1]); W, H = im.size
    U = lambda f: b[0] + (b[1] - b[0]) * f; V = lambda f: b[2] + (b[3] - b[2]) * f
    return im.crop((round(U(u0) * W), round(V(v0) * H), round(U(u1) * W), round(V(v1) * H)))
class Screen:
    def __init__(self, bg):
        self.c = bg.convert('RGBA').resize((1920, 1080), Image.LANCZOS)
    def put(self, im, x, y, w, h, alpha=1.0, flip=False):
        """x, y, w, h in UI units (origin top-left)."""
        if w <= 0 or h <= 0: return
        r = im.resize((max(1, round(w * S)), max(1, round(h * S))), Image.LANCZOS)
        if flip: r = r.transpose(Image.FLIP_LEFT_RIGHT)
        if alpha < 1: r.putalpha(r.getchannel('A').point(lambda v: int(v * alpha)))
        self.c.alpha_composite(r, (round(x * S), round(y * S)))
    def rect(self, x, y, w, h, rgba):
        self.put(Image.new('RGBA', (4, 4), rgba), x, y, w, h)
    def bar(self, x, y, w, h, frac, rgb):
        fill = blp('BarFill').convert('RGBA'); fw = w * frac
        if fw <= 0: return
        tint = Image.new('RGBA', fill.size, rgb + (255,))
        g = fill.convert('L').convert('RGBA'); col = Image.blend(g, tint, 0.0)
        col = Image.composite(tint, tint, fill.getchannel('A'))
        shade = fill.convert('L').point(lambda v: int(80 + v * 0.7))
        col = Image.merge('RGBA', [Image.eval(shade, lambda v, c=c: v * c // 255) for c in rgb] + [fill.getchannel('A')])
        self.put(col, x, y, fw, h)
    def nine(self, name, x, y, w, h, edge, cx, cy):
        cuts = [(0, cx), (cx, 1 - cx), (1 - cx, 1)]; rows = [(0, cy), (cy, 1 - cy), (1 - cy, 1)]
        xs = [x, x + edge, x + w - edge, x + w]; ys = [y, y + edge, y + h - edge, y + h]
        for r in range(3):
            for c in range(3):
                self.put(tex(name, cuts[c][0], cuts[c][1], rows[r][0], rows[r][1]), xs[c], ys[r], xs[c + 1] - xs[c], ys[r + 1] - ys[r])
    def three(self, name, x, y, w, h, cap, capw):
        self.put(tex(name, 0, cap), x, y, capw, h); self.put(tex(name, 1 - cap, 1), x + w - capw, y, capw, h)
        self.put(tex(name, cap, 1 - cap), x + capw, y, w - 2 * capw, h)
    def text(self, x, y, s, size, rgb=(255, 210, 0), anchor='la', bold=False, shadow=True, serif=False):
        d = ImageDraw.Draw(self.c); f = ImageFont.truetype(FB if serif or bold else FR, round(size * S))
        if shadow: d.text((x * S + 1, y * S + 1), s, font=f, fill=(0, 0, 0, 255), anchor=anchor)
        d.text((x * S, y * S), s, font=f, fill=rgb + (255,), anchor=anchor)
    def save(self, path): self.c.convert('RGB').save(path, quality=92)
