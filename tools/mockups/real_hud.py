# Mock-up 1 (true to layout): the default 3.3.5 positions with Hearthbound UI's anchors and sizes, UI scale 1080/768.
from ui import *
from PIL import Image
import math
import sys
MODE = sys.argv[1] if len(sys.argv) > 1 else 'solo'
GROUP = MODE == 'group'
bg = Image.open('/mnt/attach/outputs/Hearthbound-Login-2560x1440.png')
sc = Screen(bg)
QS2 = Image.open('UI-Quickslot2.png').convert('RGBA')
def icon(n):
    t = blp('Micro_' + n); w, h = t.size
    return t.crop((int(w * .22), int(h * .22), int(w * .78), int(h * .78)))
def face(x, y, d, src=(1520, 540, 1640, 660)):
    f = bg.convert('RGBA').crop(src).resize((round(d * S), round(d * S)))
    m = Image.new('L', f.size, 0); ImageDraw.Draw(m).ellipse((0, 0, f.width - 1, f.height - 1), fill=255)
    f.putalpha(m); sc.c.alpha_composite(f, (round(x * S), round(y * S)))

# ---- player frame: portrait 64 at (23,16); art 230x88 at portrait TOPRIGHT -6,+12; ring 1.62x; badge 30
def unit(px, py, name, level, hp, mp, mpcol, mirror):
    face(px, py, 64)
    ax = px - 224 if mirror else px + 58; ay = py - 12
    sc.put(tex('UnitBars'), ax, ay, 230, 88, flip=mirror)
    sc.bar(ax + 21, ay + 20, 188, 19, hp, (40, 200, 40))
    if mp is not None: sc.bar(ax + 21, ay + 49, 188, 18, mp, mpcol)
    rr = 64 * 1.62; cx, cy = px + 32, py + 32
    sc.put(blp('PortraitRing'), cx - rr / 2, cy - rr / 2, rr, rr)
    bx = cx - rr / 2 + 14 if mirror else cx + rr / 2 - 14; by = cy + rr / 2 - 14
    sc.put(blp('LevelBadge'), bx - 15, by - 15, 30, 30)
    sc.text(bx, by, str(level), 11, anchor='mm', serif=True)
    sc.text(ax + 115, ay + 14, name, 13, (255, 210, 0), anchor='ms', serif=True)
    sc.text(ax + 115, ay + 30, '%d / %d' % (int(1450 * hp), 1450), 9, (255, 255, 255), anchor='mm')
    if mp is not None: sc.text(ax + 115, ay + 58, '%d / %d' % (int(100 * mp), 100), 9, (255, 255, 255), anchor='mm')
    return ax, ay
pax, pay = unit(23, 16, 'Admin Test', 12, 0.86, 0.35, (200, 40, 40), False)
# target: Gap() puts its board 40 right of the player's (art left 351 -> portrait 575)
tax, tay = unit(575, 16, 'Winter Wolf', 13, 0.42, None, None, True)
if GROUP:
    # target of target: TOPLEFT at the target board's BOTTOMLEFT +150,-6; portrait 35 at 5,5
    tx, ty = tax + 150, tay + 88 + 6; pcx, pcy = tx + 5 + 17.5, ty + 5 + 17.5
    w = 35 * 318 / 198; h = w * 386 / 318
    sc.put(tex('ToTFrame'), pcx - 157 / 318 * w, pcy - 155 / 386 * h, w, h)
    face(tx + 5, ty + 5, 35, (1060, 1000, 1220, 1160))
    sc.bar(pcx - 157 / 318 * w + 44 / 318 * w, pcy - 155 / 386 * h + 321 / 386 * h, 230 / 318 * w, 26 / 386 * h, 0.86, (40, 200, 40))
    sc.text(pcx, pcy - 155 / 386 * h + h + 2, 'Admin Test', 8, (255, 210, 0), anchor='mt')

if GROUP:
    # ---- party: PartyMemberFrame1 at 10,160, 63 apart; portrait 37 at 7,6
    for i, (nm, hp) in enumerate((('Thorn', 0.95), ('Mira', 0.62), ('Brannoc', 0.3))):
        fx, fy = 10, 160 + i * 63; pcx, pcy = fx + 7 + 18.5, fy + 6 + 18.5
        w = 37 * 916 / 210; h = w * 342 / 916; ax, ay = pcx - 168 / 916 * w, pcy - 168 / 342 * h
        sc.put(tex('PartyFrame'), ax, ay, w, h)
        face(fx + 7, fy + 6, 37, [(1100, 820, 1260, 980), (960, 1040, 1120, 1200), (1280, 660, 1440, 820)][i])
        sc.bar(ax + 365 / 916 * w, ay + 112 / 342 * h, 482 / 916 * w, 52 / 342 * h, hp, (40, 200, 40))
        sc.bar(ax + 365 / 916 * w, ay + 201 / 342 * h, 482 / 916 * w, 31 / 342 * h, 0.7, (0, 100, 230))
        sc.text(ax + 365 / 916 * w, ay + 16 / 342 * h + 6, nm, 10, anchor='ls', serif=True)

# ---- minimap: centre (UIW-87, 92), 140 wide; ring 1.33x; zone plate 175x30 under it
mx, my = UIW - 96 + 9, 92
m = bg.convert('RGBA').crop((400, 700, 800, 1100)).resize((round(140 * S), round(140 * S)))
mk = Image.new('L', m.size, 0); ImageDraw.Draw(mk).ellipse((0, 0, m.width - 1, m.height - 1), fill=255); m.putalpha(mk)
sc.c.alpha_composite(m, (round((mx - 70) * S), round((my - 70) * S)))
sc.put(blp('MinimapRing'), mx - 93, my - 93, 186, 186)
sc.put(tex('NamePlate'), mx - 87.5, my + 70 + 12, 175, 30)
sc.text(mx, my + 70 + 12 + 15, 'Coldridge Valley', 11, (255, 210, 0), anchor='mm', serif=True)
for n, x, y, s in (('zoom_in', 72, 25, 24), ('zoom_out', 50, 47, 24), ('mail', 55, -50, 28), ('calendar', 64, -78, 28),
                   ('tracking', -62, -48, 26), ('lfg_eye', -58, 52, 26)):
    sc.put(blp('Round_' + n), mx + x - s / 2, my + y - s / 2, s, s)

if False:
    # ---- buffs: TOPRIGHT -205,-13, 30 wide, 5 apart, frame 336/220 of the icon
    for i, (n, fr, t) in enumerate((('talents', 'AuraBuff', '58m'), ('spellbook', 'AuraBuff', '12m'), ('achievements', 'AuraBuff', '1h'), ('pvp', 'AuraGreen', '28m'))):
        x = UIW - 205 - 30 - i * 35; y = 13
        sc.put(icon(n), x, y, 30, 30); f = 30 * 336 / 220
        sc.put(blp(fr), x + 15 - f / 2, y + 15 - f / 2, f, f)
        sc.text(x + 15, y + 40, t, 8, (255, 210, 0), anchor='mm')
    sc.put(icon('lfg'), UIW - 205 - 30, 62, 30, 30); f = 30 * 336 / 220; sc.put(blp('AuraDebuff'), UIW - 205 - 15 - f / 2, 77 - f / 2, f, f)

# ---- main bar: 1024 wide at the bottom; buttons 36 at 8 + 42 i; menu from 552, 25 apart; bags at the right
L = (UIW - 1024) / 2; By = 768 - 53
abx = [L + 8 + 42 * i for i in range(12)]; aby = 768 - 4 - 36
bpx = L + 1024 - 6 - 37; bpy = 768 - 2 - 37
bl = abx[0] - 28.8; br = bpx + 37 + 28.8; bw = br - bl; bh = 36 * 1.75; bcy = aby + 18
sc.put(tex('ActionBoardWide'), bl, bcy - bh / 2, bw, bh)
xw = max(300, bw * 0.72); xy = bcy - bh / 2 + 7
rh = 3 * 108 / 25; rw = xw * 1406 / 1288
sc.three('XPBar', (UIW - rw) / 2, xy - rh / 2, rw, rh, 0.06, rh * 0.06 * 1406 / 108)
sc.bar((UIW - xw) / 2, xy - 1.5, xw, 3, 0.63, (150, 60, 200))
icons = ['spellbook', 'pvp', 'talents', 'lfg', 'achievements', 'social', 'questlog', 'mainmenu']
for i, x in enumerate(abx):
    sc.put(QS2, x - 15, aby - 15, 66, 66)
    sc.text(x + 33, aby + 3, '1234567890-='[i], 8, (200, 200, 200), anchor='rt')
for i, n in enumerate(['character', 'spellbook', 'talents', 'achievements', 'questlog', 'social', 'lfg', 'pvp', 'mainmenu', 'help']):
    sc.put(blp('Micro_' + n), L + 552 + 25 * i - 1, 768 - 2 - 1 - 30, 30, 30)
sc.put(blp('Backpack'), bpx + 18.5 - 23, bpy + 18.5 - 23, 46, 46)
for i in range(4):
    x = bpx - 5 - 30 - 32 * i; y = 768 - 2 - 33
    sc.rect(x, y, 30, 30, (32, 22, 14, 235))
    sc.put(blp('BagSlot'), x + 15 - 17.25, y + 15 - 17.25, 34.5, 34.5)

if GROUP:
    # ---- cast bar: 230x16 at BOTTOM 0,100; art from the groove's measured place
    cx0, cy0 = (UIW - 230) / 2, 768 - 100 - 16
    aw, ah = 230 * 1390 / 1087, 16 * 129 / 31; ax, ay = cx0 - 214 / 1390 * aw, cy0 - 48 / 129 * ah
    sc.put(tex('CastBar'), ax, ay, aw, ah)
    sc.bar(cx0, cy0, 230, 16, 0.58, (255, 180, 0))
    sc.text(cx0 + 115, cy0 + 8, 'Hearthstone', 10, (255, 255, 255), anchor='mm')

# ---- chat: ChatFrame1 at 32,95 (430x120); board -40,+6 to +10,-58; strip 111/1028 of the width
cx, cy, cw, ch = 32, 768 - 150 - 120, 430, 120
px0, py0, px1, py1 = cx - 32, cy - 6, cx + cw + 10, cy + ch + 58
pw = px1 - px0; sh = pw * 111 / 1028
sc.nine('ChatPanelTop', px0, py0, pw, py1 - py0 - sh, 22, 0.0486, 0.145)
sc.three('ChatPanelBottom', px0, py1 - sh, pw, sh, 0.0486, sh * 50 / 111)
for i, (t, on) in enumerate((('General', True), ('Combat Log', False))):
    tw = 78 if i == 0 else 92; tx = cx + i * 84
    sc.put(tex('ChatTabOn' if on else 'ChatTab'), tx + 4, cy - 26, tw - 8, 22)
    sc.text(tx + tw / 2, cy - 15, t, 10, (255, 210, 0), anchor='mm')
lines = [('[1. General] [Iveri Ashgrove]: Aye, this stream\'s water is fit for a stout dwarf.', (255, 192, 192)),
         ('[Thorn] whispers: Meet you by the fire at the camp?', (255, 128, 255)),
         ('You receive loot: [Linen Cloth]x2.', (0, 170, 0)),
         ('[Mira] says: The wolves are thicker up the ridge.', (255, 255, 255))]
for i, (l, col) in enumerate(lines): sc.text(cx, cy + ch - 14 * (len(lines) - i) + 2, l, 9.5, col)
sc.text(px0 + sh * 50 / 111 + 6, py1 - sh + sh * 50 / 111, 'Say:', 10, (255, 255, 255), anchor='lm')

if GROUP:
    # ---- tooltip: default anchor BOTTOMRIGHT -13,70
    tw, th = 196, 88; tx, ty = UIW - 13 - tw, 768 - 70 - th
    sc.nine('Tooltip', tx - 2, ty - 2, tw + 4, th + 4, 14, 0.0504, 0.18)
    for i, (s, col, sz) in enumerate((('Hearthstone', (255, 255, 255), 12), ('Soulbound', (255, 255, 255), 9.5), ('Use: Returns you to your camp.', (0, 255, 0), 9.5),
                                      ('Cooldown: 30 min', (255, 255, 255), 9.5), ('"A warm place by the fire."', (255, 210, 0), 9.5))):
        sc.text(tx + 10, ty + 10 + i * 15, s, sz, col)

# ---- nameplates: health bar 106x9 in the rail
for x, y, nm, hp, col in (((830, 330, 'Coldridge Mountaineer', 1.0, (0, 200, 0)),) if GROUP else ()) + ((450, 395, 'Winter Wolf', 0.42, (220, 30, 20)),):
    sc.put(tex('NameplateRail'), x - 55, y - 16, 110, 32)
    sc.bar(x - 53, y - 4.5, 106 * hp, 9, 1, col)
    sc.text(x, y - 18, nm, 9, (255, 255, 255) if hp == 1 else (255, 90, 70), anchor='ms', bold=True)
sc.save('/mnt/user-data/outputs/Hearthbound-Mockup-%s%s.jpg' % ({'solo': '1-Unterwegs', 'group': '2-Gruppe'}[MODE], '-Dunkel' if DARK else '')); print('ok')
