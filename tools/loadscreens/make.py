# Loading-screen previews: wallpaper with the Hearthbound logo top centre (soft shadow), plus a contact sheet.
import struct, sys
from PIL import Image, ImageFilter
SRC = sys.argv[1:]
d = open('/home/claude/hbglue/Interface/Glues/Hearthbound/Logo.blp', 'rb').read()
w, h = struct.unpack('<II', d[12:20]); off = struct.unpack('<I', d[20:24])[0]
b, g, r, a = Image.frombytes('RGBA', (w, h), d[off:off + w * h * 4]).split()
logo = Image.merge('RGBA', (r, g, b, a)); logo = logo.crop(logo.getbbox())
out = []
for i, p in enumerate(SRC, 1):
    im = Image.open(p).convert('RGBA').resize((1920, 1080), Image.LANCZOS)
    lw = int(1920 * 0.23); lh = int(logo.height * lw / logo.width); L = logo.resize((lw, lh), Image.LANCZOS)
    x, y = (1920 - lw) // 2, 28
    sh = Image.new('RGBA', im.size, (0, 0, 0, 0)); blk = Image.new('RGBA', L.size, (0, 0, 0, 255)); blk.putalpha(L.getchannel('A').point(lambda v: v * 0.7))
    sh.alpha_composite(blk, (x + 4, y + 6)); sh = sh.filter(ImageFilter.GaussianBlur(10))
    im.alpha_composite(sh); im.alpha_composite(L, (x, y))
    fn = 'LS%02d.jpg' % i; im.convert('RGB').save(fn, quality=90); out.append(fn)
cols = 4; tw, th = 480, 270; rows = (len(out) + cols - 1) // cols
sheet = Image.new('RGB', (cols * tw + (cols + 1) * 8, rows * th + (rows + 1) * 8), (20, 16, 12))
from PIL import ImageDraw
for k, fn in enumerate(out):
    t = Image.open(fn).resize((tw, th)); x = 8 + (k % cols) * (tw + 8); y = 8 + (k // cols) * (th + 8); sheet.paste(t, (x, y))
    ImageDraw.Draw(sheet).text((x + 8, y + th - 22), str(k + 1), fill=(255, 220, 120))
sheet.save('/mnt/user-data/outputs/Hearthbound-Ladebildschirme-Uebersicht.jpg', quality=88)
