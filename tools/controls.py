# The small controls of kit part 2 as replacement textures for patch-HBU.MPQ: close button, check box, scroll
# buttons and knob, slider thumb and the drop-down frame. Each is placed where the stock picture has its art, so
# the templates' sizes and texture coordinates stay right.
import numpy as np
from PIL import Image, ImageEnhance, ImageOps
N = '/home/claude/kit2/named/'
import sys; sys.path.insert(0, '/home/claude/kit2/tools')
from harmonize import harmonize
def load(n): return harmonize(Image.open(N + n + '.png'))
def fit(part, box, size=(32, 32)):
    c = Image.new('RGBA', size); x0, y0, x1, y1 = box
    c.alpha_composite(part.resize((x1 - x0, y1 - y0), Image.LANCZOS), (x0, y0)); return c
def dark(im, f=0.72): rgb = ImageEnhance.Brightness(im.convert('RGB')).enhance(f).convert('RGBA'); rgb.putalpha(im.getchannel('A')); return rgb
def grey(im): g = ImageOps.grayscale(im.convert('RGB')).convert('RGBA'); g.putalpha(im.getchannel('A')); return dark(g, 0.8)
def nudge(im, d=1): c = Image.new('RGBA', im.size); c.alpha_composite(im, (d, d)); return c
def build():
    out = {}
    x = fit(load('close_button'), (6, 6, 26, 26))
    out['Interface\\Buttons\\UI-Panel-MinimizeButton-Up.blp'] = x
    out['Interface\\Buttons\\UI-Panel-MinimizeButton-Down.blp'] = nudge(dark(x))
    out['Interface\\Buttons\\UI-Panel-MinimizeButton-Disabled.blp'] = grey(x)
    box = fit(load('checkbox'), (4, 4, 28, 28)); chk = fit(load('checkbox_checked'), (4, 4, 28, 28))
    out['Interface\\Buttons\\UI-CheckBox-Up.blp'] = box
    out['Interface\\Buttons\\UI-CheckBox-Down.blp'] = dark(box)
    out['Interface\\Buttons\\UI-CheckBox-Check.blp'] = chk
    out['Interface\\Buttons\\UI-CheckBox-Check-Disabled.blp'] = grey(chk)
    sb = load('scrollbar')
    up = fit(sb.crop((26, 27, 81, 79)), (6, 6, 26, 26)); dn = fit(sb.crop((26, 264, 81, 316)), (6, 6, 26, 26))
    for name, im in (('ScrollUpButton', up), ('ScrollDownButton', dn)):
        out['Interface\\Buttons\\UI-ScrollBar-%s-Up.blp' % name] = im
        out['Interface\\Buttons\\UI-ScrollBar-%s-Down.blp' % name] = nudge(dark(im))
        out['Interface\\Buttons\\UI-ScrollBar-%s-Disabled.blp' % name] = grey(im)
    out['Interface\\Buttons\\UI-ScrollBar-Knob.blp'] = fit(sb.crop((29, 135, 77, 183)), (7, 7, 25, 25))
    out['Interface\\Buttons\\UI-SliderBar-Button-Horizontal.blp'] = fit(load('slider').crop((146, 22, 194, 68)), (8, 8, 24, 24))
    # the drop-down: its painted arrow goes (the template's own arrow button sits there), then it fills the frame
    # part of the 128 x 64 picture that the left, middle and right pieces cut (x 10-117, y 13-51)
    d = np.asarray(load('dropdown')).copy()
    d[30:70, 240:266] = d[30:70, 200:226]
    out['Interface\\Glues\\CharacterCreate\\CharacterCreate-LabelFrame.blp'] = fit(Image.fromarray(d, 'RGBA'), (10, 13, 117, 51), (128, 64))
    return out
if __name__ == '__main__':
    imgs = build(); x = 0; c = Image.new('RGBA', (90 * len(imgs), 70), (40, 90, 150, 255))
    for n, im in imgs.items(): c.alpha_composite(im.resize((im.width * 2, im.height * 2), Image.NEAREST) if im.width <= 32 else im, (x, 0)); x += 90 if im.width <= 32 else 140
    c.save('/tmp/ctl.png')
