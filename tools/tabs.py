# Tab atlases (wow-tab, wow-tab-top, spellbook/garrison top tabs) drawn from the kit's wooden chat-tab board:
# left cap, uniform centre (averaged column, so the tiling never shows), right cap, per state.
import numpy as np
from PIL import Image, ImageEnhance
from kitmap import kit, glow
from redbutton import put_uv
import atlas
def board(state, h, flip):
    src=kit('sheet9_04' if 'checked' in state else 'sheet9_01')
    b=src.resize((round(src.width*h/src.height),h),Image.LANCZOS)
    if 'disabled' in state: b=ImageEnhance.Brightness(ImageEnhance.Color(b).enhance(0.3)).enhance(0.6)
    if 'pressed' in state: b=ImageEnhance.Brightness(b).enhance(0.85)
    if flip: b=b.transpose(Image.FLIP_TOP_BOTTOM)
    return b
def pieces(state,h,flip,capw):
    b=np.asarray(board(state,h,flip)).astype(np.float32); W=b.shape[1]
    col=b[:,capw+4:W-capw-4].mean(axis=1); mid=np.repeat(col[:,None,:],64,axis=1)
    L=b[:,:capw].copy(); R=b[:,W-capw:].copy(); n=min(10,capw//2)
    w=np.linspace(0,1,n)[None,:,None]
    L[:,-n:]=L[:,-n:]*(1-w)+mid[:,:n]*w; R[:,:n]=R[:,:n]*w+mid[:,:n]*(1-w)
    im=lambda x: Image.fromarray(np.clip(x,0,255).astype(np.uint8),'RGBA')
    return im(L),im(mid),im(R)
def build(base, path, flip=False):
    A=base.copy()
    for name,(f,w,h,u0,u1,v0,v1) in atlas.of_file(path).items():
        state=name
        if 'highlight' in name:
            g=glow((w,max(h,2)),(0,0,w,max(h,2)),0.6); a=np.asarray(g).copy(); a[...,3]=np.clip(a[...,:3].max(-1)*3,0,255)
            put_uv(A,Image.fromarray(a,'RGBA'),u0,u1,v0,v1,bleed=0); continue
        L,M,R=pieces(state,h,flip,max(w,30) if not name.startswith('_') else 30)
        if name.startswith('_'): img=M.resize((w,h))
        elif 'left' in name: img=L.resize((w,h))
        elif 'right' in name: img=R.resize((w,h))
        else: continue
        put_uv(A,img,u0,u1,v0,v1,bleed=2 if not name.startswith('_') else 0)
    return A
