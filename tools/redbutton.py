# CoA's 128RedButton atlas (SharedButtonTemplate: Enter World, Delete, Back, Change Realm...) drawn from the kit board.
from PIL import Image
from kitmap import board_strip, glow
def uvbox(im,u0,u1,v0,v1):
    W,H=im.size; return (round(u0*W),round(v0*H),round(u1*W),round(v1*H))
def put(atlas,img,box,bleed=2):
    # the piece plus its own edge pixels repeated sideways, so filtering at the cell border never reaches the red
    # neighbours; only 1px up and down, where the next cell starts right away
    w,h=box[2]-box[0],box[3]-box[1]; img=img.resize((w,h),Image.LANCZOS)
    bx,by=bleed,min(bleed,1)
    pad=Image.new('RGBA',(w+2*bx,h+2*by))
    pad.paste(img.crop((0,0,1,h)).resize((bx,h)),(0,by)) if bx else None
    pad.paste(img.crop((w-1,0,w,h)).resize((bx,h)),(w+bx,by)) if bx else None
    pad.paste(img,(bx,by))
    if by: pad.paste(pad.crop((0,by,w+2*bx,by+1)),(0,0)); pad.paste(pad.crop((0,h+by-1,w+2*bx,h+by)),(0,h+by))
    atlas.paste(pad,(box[0]-bx,box[1]-by))
def pieces(state):
    # left cap, a 64px middle tile and right cap at 128px height. The middle is built from the board's averaged
    # column (rims identical everywhere, so tiles show no steps) with the kit's wood grain laid only over the
    # plank rows; the caps fade into that same column, so no piece boundary can show.
    import numpy as np
    from PIL import ImageEnhance
    from kitmap import kit, crisp
    src=kit('sheet2_02' if state=='pressed' else 'sheet2_01'); s=128/src.height
    b=src.resize((round(src.width*s),128),Image.LANCZOS)
    if state=='disabled': b=ImageEnhance.Brightness(ImageEnhance.Color(b).enhance(0.25)).enhance(0.6)
    A=np.asarray(b).astype(np.float32); cap=78; W=A.shape[1]
    col=A[:,cap+12:W-cap-12].mean(axis=1)                       # 128 x 4
    tile=np.repeat(col[:,None,:],64,axis=1)
    grain=A[:,W//2-48:W//2+48].copy()
    a=grain[:,:64]; b=np.roll(a,32,axis=1); w=(1-np.abs(np.linspace(-1,1,64)))[None,:,None]
    g=a*w+b*(1-w)   # seamless: column 63 runs on into column 0
    lum=(col[:,:3]*[.3,.59,.11]).sum(-1); plank=(lum<lum.max()*0.62).astype(np.float32)
    plank=np.convolve(plank,np.ones(3)/3,'same')[:,None,None]
    tile[...,:3]=tile[...,:3]*(1-0.7*plank)+g[...,:3]*0.7*plank
    def fade(capimg,side):
        c=capimg.copy(); n=18
        w=np.linspace(0,1,n)[None,:,None] if side=='left' else np.linspace(1,0,n)[None,:,None]
        seg=c[:,-n:] if side=='left' else c[:,:n]
        flat=tile[:,:n]
        seg[...]=seg*(1-w)+flat*w
        return c
    L=fade(A[:,:cap].copy(),'left'); R=fade(A[:,W-cap:].copy(),'right')
    im=lambda x: Image.fromarray(np.clip(x,0,255).astype(np.uint8),'RGBA')
    return im(L),im(tile),im(R)   # no sharpening per piece: it would draw an edge at every seam
def strip(left,mid,right,w):
    # tiles are laid so a whole tile ends exactly at the right edge (left piece) and starts at the left edge (right
    # piece): the centre tile CoA repeats next to them then continues the wood seamlessly
    out=Image.new('RGBA',(w,128)); x=(w % mid.width)-mid.width if left else 0
    while x<w: out.paste(mid,(x,0)); x+=mid.width
    if left: out.paste(left,(0,0))
    if right: out.paste(right,(w-right.width,0))
    return out
def put_uv(atlas,img,u0,u1,v0,v1,bleed=4):
    # paints img so that the atlas's exact float uv span (which sits on half pixels) shows it 1:1: every piece of a
    # button then lands on the same rows, and rims meet without a step
    import math
    W,H=atlas.size; ax,bx,ay,by=u0*W,u1*W,v0*H,v1*H
    c0,c1=max(0,math.floor(ax)-bleed),min(W,math.ceil(bx)+bleed); r0,r1=max(0,math.floor(ay)-1),min(H,math.ceil(by)+1)
    sx=img.width/(bx-ax); sy=img.height/(by-ay)
    out=img.transform((c1-c0,r1-r0),Image.AFFINE,(sx,0,(c0-ax)*sx,0,sy,(r0-ay)*sy),resample=Image.BICUBIC,fillcolor=None)
    # outside the span: repeat the piece's edge instead of transparent
    import numpy as np
    o=np.asarray(out).copy(); src=np.asarray(img)
    xs=np.clip(((np.arange(c1-c0)+c0+0.5-ax)*sx).astype(int),0,img.width-1); ys=np.clip(((np.arange(r1-r0)+r0+0.5-ay)*sy).astype(int),0,img.height-1)
    near=src[ys][:,xs]; m=o[...,3]==0; o[m]=near[m]
    atlas.paste(Image.fromarray(o,'RGBA'),(c0,r0))
def build(base):
    A=base.copy()
    hb=uvbox(A,0.00195312,0.863281,0.190918,0.253418)
    g=glow((hb[2]-hb[0],hb[3]-hb[1]),(20,14,hb[2]-hb[0]-20,hb[3]-hb[1]-14),0.5)
    import numpy as np; ga=np.asarray(g).copy(); ga[...,3]=np.clip(ga[...,:3].max(-1)*3,0,255); g=Image.fromarray(ga,'RGBA')   # no black block next to the pieces
    put(A,g,hb,0)
    for st,(c,l,r) in {'normal':((0,0.125,0.000488281,0.0629883),(0.763672,0.986328,0.444824,0.507324),(0.00195312,0.572266,0.254395,0.316895)),
                       'pressed':((0,0.125,0.127441,0.189941),(0.482422,0.705078,0.508301,0.570801),(0.00195312,0.572266,0.381348,0.443848)),
                       'disabled':((0,0.125,0.0639648,0.126465),(0.255859,0.478516,0.508301,0.570801),(0.00195312,0.572266,0.317871,0.380371))}.items():
        L,M,R=pieces(st)
        put_uv(A,strip(L,M,None,114),*l)
        put_uv(A,strip(None,M,R,292),*r)
        # the whole row, not just the 64px cell: sampling at the cell's left edge wraps round to the last column
        # of the texture, which must be the same wood (the tile repeats a whole number of times across the row)
        put_uv(A,strip(None,M,None,64*8),0,1,c[2],c[3],bleed=0)
    return A
