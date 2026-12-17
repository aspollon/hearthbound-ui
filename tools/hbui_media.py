# Media of the Hearthbound UI addon, all cut from the Hearthbound UI kit (power-of-two BLPs).
import sys; sys.path.insert(0,'/home/claude/mpqtool')
import numpy as np
from PIL import Image, ImageOps
from kitmap import kit, crisp, ring, hslice
import blp
OUT='/home/claude/hbui/Media/'
def save(im,name,size):
    im=crisp(im.resize(size,Image.LANCZOS)); blp.write(im,OUT+name+'.blp'); im.save('/home/claude/skin/hbui_'+name+'.png')
def pad(im,size):
    # into a power-of-two canvas, centred, keeping the shape; returns canvas and the used box as uv
    W,H=size; s=min(W/im.width,H/im.height); im=im.resize((round(im.width*s),round(im.height*s)),Image.LANCZOS)
    c=Image.new('RGBA',size); x=(W-im.width)//2; y=(H-im.height)//2; c.alpha_composite(im,(x,y))
    return c,(x/W,(x+im.width)/W,y/H,(y+im.height)/H)
uv={}
save(ring((256,256),"sheet5_00",78,126,shadow=False),'PortraitRing',(256,256))
c,uv['UnitBars']=pad(kit('sheet5_01'),(512,256)); save(c,'UnitBars',(512,256))
save(kit('sheet5_02'),'LevelBadge',(64,64))
c,uv['NamePlate']=pad(kit('sheet4_03'),(512,128)); save(c,'NamePlate',(512,128))
# neutral bar fill: the kit's bar in grey, so the game's own health/power colours tint it
f=kit('sheet5_04').convert('RGBA'); g=ImageOps.grayscale(f.convert('RGB')); g=ImageOps.autocontrast(g,cutoff=2)
g=Image.merge('RGBA',(g,g,g,f.split()[3])); save(g.point(lambda v: v),'BarFill',(256,32))
c,uv['ActionBoard']=pad(kit('sheet3_04'),(1024,256)); save(c,'ActionBoard',(1024,256))
m=np.asarray(kit('sheet3_02')).copy(); yy,xx=np.mgrid[:m.shape[0],:m.shape[1]]; r=np.hypot(xx-132,yy-154)
m[...,3]=np.where(r<85,0,np.where(r<88,m[...,3]*(r-85)/3,m[...,3])).astype(np.uint8)   # the map shows through
c,uv['MinimapRing']=pad(Image.fromarray(m,'RGBA'),(256,256)); save(c,'MinimapRing',(256,256))
save(kit('sheet9_00'),'PanelDark',(512,256))
save(kit('sheet1_08'),'Parchment',(256,256))
open('/home/claude/skin/hbui_uv.txt','w').write(repr(uv)); print(uv)

# --- second pass: wide action board, thin minimap ring, chat tabs, input slot ---
def board_wide(W,H):
    # caps keep the kit's end straps; the middle is strap-free wood, mirrored tile by tile so no seam shows
    src=kit('sheet3_04'); s=src.resize((round(src.width*H/src.height),H),Image.LANCZOS)
    c=round(H*0.55); mid=s.crop((c,0,round(s.width*0.445),H)); out=Image.new('RGBA',(W,H))
    out.paste(s.crop((0,0,c,H)),(0,0)); out.paste(s.crop((s.width-c,0,s.width,H)),(W-c,0))
    x=c; flip=False
    while x<W-c:
        t=ImageOps.mirror(mid) if flip else mid; w=min(t.width,W-c-x); out.paste(t.crop((0,0,w,H)),(x,0)); x+=w; flip=not flip
    return out
if __name__=='__main__' or True:
    b=board_wide(1792,128); c,uv['ActionBoardWide']=pad(b,(2048,256)); blp.write(crisp(c),OUT+'ActionBoardWide.blp'); c.save('/home/claude/skin/hbui_ActionBoardWide.png')
    save(ring((256,256),'sheet5_00',100,126,shadow=True),'MinimapRing',(256,256)); uv.pop('MinimapRing',None)
    for n,p in (('ChatTab','sheet9_01'),('ChatTabOn','sheet9_04')):
        save(hslice(kit(p),128*3,32*3,0.6),n,(128,32))
    ub=Image.open('/home/claude/skin/hbui_UnitBars.png').crop((30,29+38,482,29+95))   # one recessed slot with its rim
    save(hslice(ub,512*2,64*2*ub.height//ub.height,0.25).resize((1024,ub.height*1024//ub.width*0+128)),'InputField',(512,64))
    open('/home/claude/skin/hbui_uv.txt','w').write(repr(uv)); print(uv)
