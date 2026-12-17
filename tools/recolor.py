# Material swap: keeps every texture's alpha and shading, turns grey stone into oak and steel/gold rims into brass.
import os, numpy as np
from PIL import Image
WOOD=np.asarray(Image.open('/home/claude/uikit/src/wood.jpg').convert('RGB'),dtype=np.float32)/255
def wood(h,w,seed):
    r=np.random.RandomState(seed); y0=r.randint(0,WOOD.shape[0]-h) if WOOD.shape[0]>h else 0; x0=r.randint(0,WOOD.shape[1]-w) if WOOD.shape[1]>w else 0
    t=WOOD[y0:y0+h,x0:x0+w]
    if t.shape[0]<h or t.shape[1]<w: t=np.asarray(Image.fromarray((t*255).astype(np.uint8)).resize((w,h)),dtype=np.float32)/255
    m=t.mean(axis=(0,1),keepdims=True); t=t/np.maximum(m.mean(),1e-3); t=0.55+0.45*t  # calmer grain so slot grids stay readable
    return t*np.array([0.30,0.20,0.12])  # normalised oak tone
def seamless(t):
    # wraps cleanly so tiled backgrounds and edge strips show no seams
    h,w=t.shape[:2]
    if h<4 or w<4: return t
    r=np.roll(np.roll(t,h//2,0),w//2,1)
    wy=1-np.abs(np.linspace(-1,1,h)); wx=1-np.abs(np.linspace(-1,1,w)); m=np.minimum(wy[:,None],wx[None,:])
    m=np.clip(m*3,0,1)[...,None]; return t*m+r*(1-m)
def ramp(L,stops):
    xs=[s[0] for s in stops]; out=np.zeros(L.shape+(3,),np.float32)
    for c in range(3): out[...,c]=np.interp(L,xs,[s[1][c] for s in stops])
    return out
BRASS=[(0,(0.05,0.03,0.01)),(0.25,(0.30,0.18,0.06)),(0.5,(0.62,0.42,0.16)),(0.75,(0.86,0.66,0.32)),(1,(1.0,0.90,0.62))]
AMBER=[(0,(0,0,0)),(0.4,(0.55,0.28,0.04)),(1,(1.0,0.82,0.45))]
def smooth(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def swap(rgba,seed=0,mode='material'):
    a=np.asarray(rgba,dtype=np.float32)/255; rgb,al=a[...,:3],a[...,3:]
    L=(rgb*[0.3,0.59,0.11]).sum(-1); mx=rgb.max(-1); mn=rgb.min(-1); S=(mx-mn)/np.maximum(mx,1e-3)
    if mode=='keepwarm':   # parchment and painted pages stay; only the grey stone and metal around them change
        h,w=L.shape; wd=wood(h,w,seed); woodc=np.clip(wd*(0.30+1.45*L)[...,None],0,1)
        metal=smooth(0.30,0.50,L); new=woodc*(1-metal[...,None])+ramp(np.clip(L*1.15,0,1),BRASS)*metal[...,None]
        grey=(1-smooth(0.12,0.28,S))[...,None]
        out=rgb*(1-grey)+new*grey
    elif mode=='glow':      # highlight/glow textures: same brightness, amber light
        out=ramp(mx,AMBER)
    elif mode=='brass':
        out=ramp(L*1.1,BRASS)
    else:
        h,w=L.shape; wd=wood(h,w,seed)
        shade=0.30+1.45*L
        woodc=np.clip(wd*shade[...,None],0,1)
        metal=smooth(0.30,0.50,L)
        # gold-ish rims (saturated warm) count as metal even when darker
        warm=((rgb[...,0]>rgb[...,2]+0.06)&(S>0.35)).astype(np.float32)*smooth(0.12,0.3,L)
        metal=np.maximum(metal,warm)
        out=woodc*(1-metal[...,None])+ramp(np.clip(L*1.15,0,1),BRASS)*metal[...,None]
    return Image.fromarray((np.concatenate([np.clip(out,0,1),al],-1)*255+0.5).astype(np.uint8),'RGBA')
