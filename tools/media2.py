# Media of Hearthbound UI from kit part 1 (kit2/named): power-of-two BLPs into the add-on's Media folder,
# with the used box of each padded picture written to uv2.txt for Core.lua.
import sys; sys.path.insert(0, '/home/claude/mpqtool'); sys.path.insert(0, '/home/claude/skin')
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import blp
from kitmap import crisp
SRC = '/home/claude/kit2/named/'; OUT = '/home/claude/hbui/Media/'
uv = {}
from harmonize import harmonize
def load(n): return harmonize(Image.open(SRC + n + '.png'))
def put(im, name, size, key=True):
    # into a power-of-two canvas, centred and kept in shape; the used box is the uv of the named picture
    W, H = size; s = min(W / im.width, H / im.height)
    r = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
    c = Image.new('RGBA', size); x = (W - r.width) // 2; y = (H - r.height) // 2; c.alpha_composite(r, (x, y))
    c = crisp(c); blp.write(c, OUT + name + '.blp')
    if key and (r.width, r.height) != size: uv[name] = (x / W, (x + r.width) / W, y / H, (y + r.height) / H)
    return c
for n in ['micro_character', 'micro_spellbook', 'micro_talents', 'micro_achievements', 'micro_questlog', 'micro_social',
          'micro_lfg', 'micro_pvp', 'micro_mainmenu', 'micro_help']:
    put(load(n), 'Micro_' + n[6:], (64, 64))
for n in ['minimap_zoom_in', 'minimap_zoom_out', 'minimap_mail', 'minimap_calendar', 'minimap_tracking', 'minimap_lfg_eye', 'button_round_empty']:
    put(load(n), 'Round_' + n.split('_', 1)[1], (64, 64))
# the glow ring: its halo had a pink cast from the background, so it is turned amber
g = np.asarray(load('button_round_glow')).astype(np.float32)
lum = g[..., :3].mean(2, keepdims=True); halo = (g[..., 3:] < 250)
amber = np.concatenate([np.minimum(255, lum * 1.25 + 60), np.minimum(255, lum * 0.95 + 30), lum * 0.45], 2)
g[..., :3] = np.where(halo, amber, g[..., :3])
put(Image.fromarray(g.clip(0, 255).astype(np.uint8), 'RGBA'), 'Round_glow', (128, 128))
for n, o in [('aura_border_buff', 'AuraBuff'), ('aura_border_green', 'AuraGreen'), ('aura_border_debuff', 'AuraDebuff'),
             ('item_slot', 'Slot'), ('item_slot_highlight', 'SlotHighlight')]:
    put(load(n), o, (64, 64))
put(load('party_frame'), 'PartyFrame', (512, 256))
put(load('targettarget_frame'), 'ToTFrame', (256, 256))
put(load('cast_bar'), 'CastBar', (1024, 128))
put(load('xp_bar'), 'XPBar', (1024, 128))
put(load('bag_window'), 'BagWindow', (512, 512))
put(load('loot_window'), 'LootWindow', (256, 512))
put(load('merchant_window'), 'MerchantWindow', (512, 512))
put(load('quest_window'), 'QuestWindow', (512, 1024))
put(load('dialog_panel'), 'DialogPanel', (512, 512))
put(load('tooltip'), 'Tooltip', (512, 256))
bb = load('bagbar_backpack_slots')
put(bb.crop((0, 0, 410, bb.height)), 'Backpack', (128, 128))
# bag slots: square like everything else on the bar; the item socket cut close around its opening (61-322 of
# 384), with the opening itself left clear so the bag's icon shows
sl = load('item_slot').crop((45, 45, 339, 341)); a = np.asarray(sl).copy()
a[20:276, 20:276, 3] = 0
put(Image.fromarray(a, 'RGBA'), 'BagSlot', (64, 64))
open('/home/claude/kit2/uv2.txt', 'w').write('\n'.join('  %s = { %s },' % (k, ', '.join('%.6g' % v for v in t)) for k, t in sorted(uv.items())))
print(len(uv), 'padded')
# the empty round button with an open middle: a ring for icons the game keeps changing (tracking, add-on buttons)
ring = np.asarray(load('button_round_empty')).astype(np.float32)
hh, ww = ring.shape[:2]; yy, xx = np.mgrid[:hh, :ww]; rr = np.hypot(xx - ww / 2, yy - hh / 2)
ring[..., 3] *= np.clip((rr - 82) / 4, 0, 1)
put(Image.fromarray(ring.astype(np.uint8), 'RGBA'), 'RoundRing', (64, 64))
# the nameplate rail with its wood bands halved, so the groove is a larger share of its height (a nameplate's bar
# is only a few pixels high); picture 1259 x 98, groove y 42-58, x 24-1235
r = load('nameplate_rail')
top = r.crop((0, 0, r.width, 42)).resize((r.width, 21), Image.LANCZOS)
mid = r.crop((0, 42, r.width, 58))
bot = r.crop((0, 58, r.width, r.height)).resize((r.width, 20), Image.LANCZOS)
rail = Image.new('RGBA', (r.width, 57)); rail.alpha_composite(top, (0, 0)); rail.alpha_composite(mid, (0, 21)); rail.alpha_composite(bot, (0, 37))
put(rail, 'NameplateRail', (512, 32))
open('/home/claude/kit2/uv2.txt', 'w').write('\n'.join('  %s = { %s },' % (k, ', '.join('%.6g' % v for v in t)) for k, t in sorted(uv.items())))
# ---- alternatives of part 3: these replace pieces of the first kit
# chat tabs: dark plaque for the others, the lighter glowing one for the selected tab
put(load('tab_dark'), 'ChatTab', (128, 64)); put(load('tab_light'), 'ChatTabOn', (128, 64))
# minimap ring, centred on its opening (picture 882 x 894, centre 440,447, opening radius 337)
mr = load('minimap_ring2'); s = 256 / 447
c = Image.new('RGBA', (512, 512)); r = mr.resize((round(mr.width * s), round(mr.height * s)), Image.LANCZOS)
c.alpha_composite(r, (round(256 - 440 * s), round(256 - 447 * s))); blp.write(crisp(c), OUT + 'MinimapRing.blp')
# action board: strapped ends kept, the plain middle mirrored tile by tile to the bar's length
ab = load('action_board2'); H2 = 128; s = H2 / ab.height; ab = ab.resize((round(ab.width * s), H2), Image.LANCZOS)
cap = round(220 * s); mid = ab.crop((cap, 0, ab.width - cap, H2)); W2 = 1792
board = Image.new('RGBA', (W2, H2)); board.alpha_composite(ab.crop((0, 0, cap, H2)), (0, 0))
board.alpha_composite(ab.crop((ab.width - cap, 0, ab.width, H2)), (W2 - cap, 0))
x, flip = cap, False
while x < W2 - cap:
    t = mid.transpose(Image.FLIP_LEFT_RIGHT) if flip else mid; w = min(t.width, W2 - cap - x)
    board.alpha_composite(t.crop((0, 0, w, H2)), (x, 0)); x += w; flip = not flip
put(board, 'ActionBoardWide', (2048, 256))
# chat board: the panel (rows 0-344 of 441) in nine pieces, the input strip below it in three
cp = load('chat_panel')
put(cp.crop((0, 0, cp.width, 344)), 'ChatPanelTop', (1024, 512))
put(cp.crop((0, 330, cp.width, cp.height)), 'ChatPanelBottom', (1024, 128))
open('/home/claude/kit2/uv2.txt', 'w').write('\n'.join('  %s = { %s },' % (k, ', '.join('%.6g' % v for v in t)) for k, t in sorted(uv.items())))
