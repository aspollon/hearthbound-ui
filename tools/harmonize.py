# Brings a piece of the second kit to the colours of the first: measured over the opaque pixels of both, the new
# pieces are as bright on average but about 18 % more saturated (HSV saturation 0.59 against 0.50).
import numpy as np
from PIL import Image
import matplotlib.colors as mc
SAT = 0.85
def harmonize(im):
    a = np.asarray(im.convert('RGBA')).astype(np.float32) / 255
    hsv = mc.rgb_to_hsv(a[..., :3]); hsv[..., 1] *= SAT
    a[..., :3] = mc.hsv_to_rgb(hsv)
    return Image.fromarray((a * 255 + 0.5).clip(0, 255).astype(np.uint8), 'RGBA')
