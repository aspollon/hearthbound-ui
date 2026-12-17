# Mock-up 2 (true to layout): quest, merchant, bags, loot and a dialog where 3.3.5 opens them, with the add-on's art
# boxes and the skin patch's buttons, close buttons, check box, drop-down and scroll bar.
from ui import *
import sys; sys.path.insert(0, '/home/claude/kit2/tools'); sys.path.insert(0, '/home/claude/skin')
import controls
from PIL import Image, ImageFilter, ImageEnhance
bg = Image.open('/mnt/attach/outputs/Hearthbound-Login-2560x1440.png').convert('RGBA')
bg = ImageEnhance.Brightness(bg.filter(ImageFilter.GaussianBlur(2))).enhance(0.75)
import sys
MODE = sys.argv[1] if len(sys.argv) > 1 else 'quest'
sc = Screen(bg)
CT = controls.build()
def ctl(name): return CT[name]
BTN = Image.open('/home/claude/skin/new/Interface__Buttons__UI-Panel-Button-Up.png').convert('RGBA')
def button(x, y, w, label, h=22):
    sc.put(BTN.crop((0, 0, 12, 22)), x, y, 12, h); sc.put(BTN.crop((12, 0, 68, 22)), x + 12, y, w - 24, h)
    sc.put(BTN.crop((68, 0, 80, 22)), x + w - 12, y, 12, h); sc.text(x + w / 2, y + h / 2, label, 9.5, (255, 210, 0), anchor='mm')
def close(fx, fy, fw):   # UIPanelCloseButton at TOPRIGHT -30,-8 as the template puts it, 32 square; the add-on moves it 7 left
    sc.put(ctl('Interface\\Buttons\\UI-Panel-MinimizeButton-Up.blp'), fx + fw - 30 - 32 - 7, fy + 8 + 1, 32, 32)
def icon(n, x, y, s=37):
    sc.rect(x, y, s, s, (30, 20, 12, 220)); return
    t = blp('Micro_' + n); w, h = t.size; sc.put(t.crop((int(w * .22), int(h * .22), int(w * .78), int(h * .78))), x, y, s, s)
if DARK:
    CT = {k: night(v) if hasattr(v, 'convert') else v for k, v in CT.items()}; BTN = night(BTN)
QS2 = Image.open('UI-Quickslot2.png').convert('RGBA')
ic = ['social'] * 10
ink = INK

if MODE == 'quest':
    # quest: UIPanel left slot, TOPLEFT 0,-104, 384x512; art inset 4,4,26,62
    qx, qy = 0, 104
    sc.put(tex('QuestWindow'), qx - 23, qy + 12, 408, 480)
    sc.text(qx + 180, qy + 58, 'Iveri Ashgrove', 11, ink, anchor='mm', serif=True, shadow=False)
    close(qx, qy, 384)
    sc.text(qx + 22, qy + 80, 'A Warm Place by the Fire', 13, ink, serif=True, shadow=False)
    body = ['The nights in Coldridge are long and the wind', 'bites. Gather dry wood from the ridge and bring', 'it back to the camp, so travellers have a fire', 'to come home to.', '', 'Quest Objectives', 'Collect 8 Bundles of Dry Wood.']
    for i, l in enumerate(body): sc.text(qx + 22, qy + 104 + i * 15, l, 10, ink, shadow=False, bold=(l == 'Quest Objectives'))
    sc.text(qx + 22, qy + 222, 'Rewards', 12, ink, serif=True, shadow=False)
    for i, n in enumerate(('pvp', 'talents')):
        sc.put(blp('Slot'), qx + 22 + i * 150 - 3, qy + 237, 43, 43); None
    sb = 'Interface\\Buttons\\UI-ScrollBar-'
    sc.put(ctl(sb + 'ScrollUpButton-Up.blp'), qx + 318, qy + 72, 24, 24); sc.put(ctl(sb + 'ScrollDownButton-Up.blp'), qx + 318, qy + 380, 24, 24)
    sc.put(ctl(sb + 'Knob.blp'), qx + 318, qy + 120, 24, 24)
    button(qx + 20, qy + 512 - 54 - 21 - 10, 77, 'Accept'); button(qx + 384 - 37 - 77, qy + 512 - 54 - 21 - 10, 77, 'Decline')

if MODE == 'merchant':
    # merchant: second UIPanel slot (x 384); art inset 2,-14,24,58
    mx, my = 0, 104
    sc.put(tex('MerchantWindow'), mx, my - 50, 430, 537)
    sc.text(mx + 215, my + 52, 'Bennan the Trader', 11, (255, 210, 0), anchor='mm', serif=True)
    close(mx, my, 384)
    items = [('Warm Bedroll', '2g'), ('Iron Kettle', '35s'), ('Camp Lantern', '1g 20s'), ('Rough Stone', '10c'), ('Mild Spices', '10c'), ('Hearty Stew', '25s'), ('Pine Torch', '5c'), ('Flint', '8c'), ('Wool Blanket', '45s'), ('Salted Fish', '20s')]
    ic = ['social', 'mainmenu', 'help', 'achievements', 'questlog', 'spellbook', 'lfg', 'pvp', 'character', 'talents']
    for i, (nm, pr) in enumerate(items):
        c, r = i % 2, i // 2; x = mx + 80 + c * 165; y = my + 76 + r * 52
        icon(ic[i], x, y); sc.put(QS2, x - 15, y - 15, 66, 66)

# backpack: CONTAINER_OFFSET 0,70, 192 wide, 4 rows; art -26,+10 to +28,-16; items 41 apart from BOTTOMRIGHT -11,9
fw, fh = 192, 64 + 4 * 41 + 9; fx, fy = UIW - fw, 768 - 70 - fh
sc.put(tex('BagWindow'), fx - 26, fy - 10, fw + 54, fh + 26)
sc.text(fx + fw / 2 + 10 - 13, fy - 10 + 18, 'Backpack', 11, (255, 210, 0), anchor='mm', serif=True)
close(fx, fy - 4, fw + 20)
for k in range(16):
    col, row = k % 4, k // 4; x = fx + fw - 11 - 37 - col * 41; y = fy + fh - 9 - 37 - row * 41
    sc.put(blp('Slot'), x + 18.5 - 21.5, y + 18.5 - 21.5, 43, 43)

if MODE == 'quest':
    # loot: at the cursor; art inset 2,2,64,6; buttons at 9,-68, 41 apart
    lx, ly = 760, 240
    sc.put(tex('LootWindow'), lx + 2, ly + 2, 256 - 42, 256 - 8)
    for i, (nm, col) in enumerate((('Wolf Pelt', (255, 255, 255)), ('Linen Cloth', (255, 255, 255)), ('Frostbitten Charm', (30, 255, 0)))):
        icon(ic[i + 3], lx + 20, ly + 68 + i * 41); sc.put(QS2, lx + 5, ly + 53 + i * 41, 66, 66)
    close(lx, ly - 4, 256 - 40)

if MODE == 'merchant':
    # dialog: StaticPopup1 at TOP 0,-135, 320 wide; art -16,+26 to +16,-14; text darkened by the add-on
    dw, dh = 320, 116; dx, dy = (UIW - dw) / 2, 135
    sc.put(tex('DialogPanel'), dx - 16, dy - 26, dw + 32, dh + 40)
    sc.text(dx + dw / 2, dy + 32, 'Leave the camp packed up?', 11, INK, anchor='mm', shadow=False)
    sc.put(ctl('Interface\\Buttons\\UI-CheckBox-Check.blp'), dx + 70, dy + 44, 26, 26)
    sc.text(dx + 98, dy + 57, 'Keep the fire burning', 10, INK, anchor='lm', shadow=False)
    button(dx + 30, dy + dh - 34, 128, 'Okay'); button(dx + dw - 30 - 128, dy + dh - 34, 128, 'Cancel')
sc.save('/mnt/user-data/outputs/Hearthbound-Mockup-%s%s.jpg' % ({'quest': '3-Quest-Beute-Taschen', 'merchant': '4-Haendler-Dialog-Taschen'}[MODE], '-Dunkel' if DARK else '')); print('ok')
