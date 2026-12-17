# Puts parts of the Hearthbound UI kit into the exact footprint of CoA's own textures.
import numpy as np
from PIL import Image, ImageFilter, ImageEnhance
from recolor import swap
KIT='/home/claude/uikit/parts2/'
def kit(n): return Image.open(KIT+n+'.png').convert('RGBA')
def bbox(im,t=0.15):
    a=np.asarray(im)[...,3]>t*255; ys,xs=np.nonzero(a); return xs.min(),ys.min(),xs.max()+1,ys.max()+1
def hslice(src,w,h,capf=1.0):
    # stretches only the middle: caps (capf x height wide) keep their shape at the target height
    s=src.resize((max(1,round(src.width*h/src.height)),h),Image.LANCZOS)
    if s.width<=w: return s.resize((w,h),Image.LANCZOS)
    c=min(int(h*capf),w//2-1,s.width//2-1); out=Image.new('RGBA',(w,h))
    out.paste(s.crop((0,0,c,h)),(0,0)); out.paste(s.crop((s.width-c,0,s.width,h)),(w-c,0))
    out.paste(s.crop((c,0,s.width-c,h)).resize((w-2*c,h),Image.LANCZOS),(c,0)); return out
def crisp(im):
    # downscaled kit art keeps its edges: a light unsharp mask on colour only, alpha untouched
    a=im.split()[3]; c=im.convert('RGB').filter(ImageFilter.UnsharpMask(radius=0.8,percent=70,threshold=1)); c.putalpha(a); return c
def into(base_size,part,box):
    part=crisp(part); out=Image.new('RGBA',base_size,(0,0,0,0)); out.alpha_composite(part,(int(box[0]),int(box[1]))); return out
def button(size,box,state):
    src=kit('sheet2_02' if state=='down' else 'sheet2_01')
    p=hslice(src,box[2]-box[0],box[3]-box[1])
    if state=='disabled': p=ImageEnhance.Brightness(ImageEnhance.Color(p).enhance(0.25)).enhance(0.6)
    return into(size,p,box)
def glow(size,box,strength=0.55):
    # ADD-blended highlight: warm light on black, strongest in the middle
    w,h=box[2]-box[0],box[3]-box[1]; yy,xx=np.mgrid[:h,:w]
    d=np.maximum(np.abs(xx-(w-1)/2)/(w/2),np.abs(yy-(h-1)/2)/(h/2)); v=np.clip(1-d,0,1)**0.8*strength
    rgb=np.stack([v*1.0,v*0.62,v*0.22],-1); a=np.ones_like(v)
    im=Image.fromarray((np.concatenate([rgb,a[...,None]],-1)*255).astype(np.uint8),'RGBA')
    out=Image.new('RGBA',size,(0,0,0,255)); out.paste(im,box[:2]); return out
def ring(size,part,r_in,r_out,halo=None,shadow=True):
    k=np.asarray(kit(part)).astype(np.float32); kh,kw=k.shape[:2]
    ys,xs=np.nonzero(k[...,3]>128); kcy,kcx=(ys.min()+ys.max())/2,(xs.min()+xs.max())/2; kin,kout=56.0,(xs.max()-xs.min())/2-1
    W,H=size; cy,cx=(H-1)/2,(W-1)/2; yy,xx=np.mgrid[:H,:W]; r=np.hypot(yy-cy,xx-cx); th=np.arctan2(yy-cy,xx-cx)
    t=np.clip((r-r_in)/(r_out-r_in),0,1); rs=kin+t*(kout-kin)
    sx=np.clip(kcx+rs*np.cos(th),0,kw-1).astype(int); sy=np.clip(kcy+rs*np.sin(th),0,kh-1).astype(int)
    out=k[sy,sx].copy(); inside=(r>=r_in-0.5)&(r<=r_out+0.5)
    edge=np.clip(np.minimum(r-r_in+1,r_out+1-r),0,1); out[...,3]=np.where(inside,255*edge,0)
    if shadow:
        sh=np.clip(1-(r-r_out)/10,0,1)*(r>r_out)*150; out[...,:3]=np.where((r>r_out)[...,None],0,out[...,:3]); out[...,3]=np.maximum(out[...,3],sh)
    if halo is not None:
        g=np.clip(1-(r-r_out)/18,0,1)**1.5*(r>r_out)*230; m=(r>r_out)
        for c,v in enumerate(halo): out[...,c]=np.where(m,v,out[...,c])
        out[...,3]=np.where(m,g,out[...,3])
    return Image.fromarray(out.astype(np.uint8),'RGBA')
def fit_part(size,part,box,keep_aspect=True):
    p=kit(part); w,h=box[2]-box[0],box[3]-box[1]
    if keep_aspect:
        s=min(w/p.width,h/p.height); p=p.resize((max(1,round(p.width*s)),max(1,round(p.height*s))),Image.LANCZOS)
        box=(box[0]+(w-p.width)//2,box[1]+(h-p.height)//2)
    else: p=p.resize((w,h),Image.LANCZOS)
    return into(size,p,box[:2]+(0,0))
def board_strip(state,w,h=128):
    # the kit's wooden button stretched to w x h with its brass caps kept
    src=kit('sheet2_02' if state=='pressed' else 'sheet2_01')
    p=hslice(src,w,h,0.62)
    if state=='disabled': p=ImageEnhance.Brightness(ImageEnhance.Color(p).enhance(0.25)).enhance(0.6)
    return crisp(p)
