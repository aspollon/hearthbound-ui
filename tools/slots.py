# Kit parts for the small shared pieces: item/action slots and the thin tooltip/dialog borders.
import numpy as np
from PIL import Image, ImageDraw
from kitmap import kit, crisp, bbox
def slot_frame(size, box, hole=True, glow=False):
    # the kit's square slot fitted onto CoA's slot footprint; for overlay borders the centre is cut open for the icon
    p=kit('sheet3_00' if glow else 'sheet3_01'); w,h=box[2]-box[0],box[3]-box[1]
    p=crisp(p.resize((w,h),Image.LANCZOS))
    if hole:
        a=np.asarray(p).copy(); m=int(w*0.17); a[m:h-m,m:w-m,3]=0; p=Image.fromarray(a,'RGBA')
    out=Image.new('RGBA',size); out.alpha_composite(p,(box[0],box[1])); return out
def edge_set(seg, n=8):
    # Blizzard backdrop edge file: n square segments left,right,top,bottom,TL,TR,BL,BR; a thin brass line with a
    # dark outline, and small brass corner brackets from the kit
    W=seg*n; img=Image.new('RGBA',(W,seg)); th=max(2,seg//6)
    def line_v(x0):
        t=Image.new('RGBA',(seg,seg)); d=ImageDraw.Draw(t)
        d.rectangle((x0-1,0,x0+th,seg),fill=(30,18,8,230)); d.rectangle((x0,0,x0+th-1,seg),fill=(205,160,82,255))
        d.line((x0,0,x0,seg),fill=(245,210,140,255)); return t
    L=line_v(seg//4); R=L.transpose(Image.FLIP_LEFT_RIGHT)
    T=L.rotate(-90); B=T.transpose(Image.FLIP_TOP_BOTTOM)   # Blizzard stores top/bottom turned on their side
    br=kit('sheet1_00').crop((0,0,78,78)).resize((seg,seg),Image.LANCZOS)
    TL=br; TR=br.transpose(Image.FLIP_LEFT_RIGHT); BL=br.transpose(Image.FLIP_TOP_BOTTOM); BRk=TR.transpose(Image.FLIP_TOP_BOTTOM)
    for i,p in enumerate((L,R,L,R,TL,TR,BL,BRk)):  # top/bottom pieces are drawn rotated by the game: they reuse L/R
        img.alpha_composite(p,(i*seg,0))
    return crisp(img)
