# The textures CoA's in-game interface really draws (from the HB Texture Dump): chat tabs and classic tabs from the
# kit, highlights as warm light, everything else recoloured (painted pages kept).
import os
import numpy as np
from PIL import Image
from recolor import swap
from kitmap import kit, crisp, bbox, hslice
def tab_piece(name, size, part):
    src=kit('sheet9_04' if 'selected' in name or 'activetab' in name and 'inactive' not in name else 'sheet9_01')
    w,h=size; b=src.resize((round(src.width*h/src.height),h),Image.LANCZOS); cap=min(b.width//3,w)
    if part=='left': p=b.crop((0,0,cap,h)).resize((w,h),Image.LANCZOS)
    elif part=='right': p=b.crop((b.width-cap,0,b.width,h)).resize((w,h),Image.LANCZOS)
    else:
        a=np.asarray(b).astype(np.float32); col=a[:,cap:b.width-cap].mean(axis=1); p=Image.fromarray(np.repeat(col[:,None,:],w,axis=1).astype(np.uint8),'RGBA')
    return crisp(p)
def build():
    T={}
    for i,f in enumerate(sorted(os.listdir('/home/claude/skin/orig5'))):
        im=Image.open('/home/claude/skin/orig5/'+f).convert('RGBA'); l=f.lower(); key='\\'.join(f[:-4].split('__'))+'.blp'
        if 'button-backpack' in l or 'calendar-button' in l or 'bookicon' in l or 'macroframe-icon' in l: continue
        if 'chatframetab-bg' in l or 'chatframetab-selected' in l:
            part='left' if l.endswith('left.png') else 'right' if l.endswith('right.png') else 'mid'
            bb=bbox(im,0.05); out=Image.new('RGBA',im.size); out.alpha_composite(tab_piece(l,(bb[2]-bb[0],bb[3]-bb[1]),part),(bb[0],bb[1])); T[key]=out; continue
        if 'activetab' in l:
            bb=bbox(im,0.1); out=Image.new('RGBA',im.size)
            src=kit('sheet9_04' if 'inactive' not in l else 'sheet9_01'); out.alpha_composite(crisp(hslice(src,bb[2]-bb[0],bb[3]-bb[1],1.0)),(bb[0],bb[1])); T[key]=out; continue
        if any(k in l for k in ('highlight','hilight','focus')):
            T[key]=swap(im,i,'glow'); continue
        mode='keepwarm' if any(k in l for k in ('spellbook-page','professions-book','questlogdualpane','questlog-empty','friendsframe','channelframe','macroframe-bot')) else 'material'
        T[key]=swap(im,300+i,mode)
    return T
