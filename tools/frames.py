# Redraws the window frame (NineSlice "UI-Frame-Metal") from kit beams, brackets and the portrait ring,
# inside the same atlas cells and on the same line positions as CoA's metal frame.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from kitmap import kit, ring
TH=8   # beam thickness in px (CoA's line is 6; a touch wider so the grain reads)
def _plain(n,box): return kit(n).crop(box)
HB=_plain('sheet1_07',(48,4,150,46)); VB=_plain('sheet1_04',(4,45,46,150))
BR=kit('sheet1_00').crop((0,0,78,78))
def beam_h(img,x0,x1,y,th=TH):
    t=HB.resize((max(1,round(HB.width*th/HB.height)),th),Image.LANCZOS); x=x0
    while x<x1: w=min(t.width,x1-x); img.alpha_composite(t.crop((0,0,w,th)),(x,y)); x+=w
def beam_v(img,y0,y1,x,th=TH):
    t=VB.resize((th,max(1,round(VB.height*th/VB.width))),Image.LANCZOS); y=y0
    while y<y1: h=min(t.height,y1-y); img.alpha_composite(t.crop((0,0,th,h)),(x,y)); y+=h
def bracket(img,x,y,flip_x=False,flip_y=False,s=22):
    b=BR.resize((s,s),Image.LANCZOS)
    if flip_x: b=b.transpose(Image.FLIP_LEFT_RIGHT)
    if flip_y: b=b.transpose(Image.FLIP_TOP_BOTTOM)
    img.alpha_composite(b,(x,y))
def shadow(img):
    a=img.split()[3].filter(ImageFilter.GaussianBlur(2)); sh=Image.new('RGBA',img.size,(0,0,0,0)); sh.putalpha(a.point(lambda v:int(v*0.55)))
    out=Image.new('RGBA',img.size); out.alpha_composite(sh,(1,1)); out.alpha_composite(img); return out
def cell(draw_fn,w=132,h=132):
    from kitmap import crisp
    c=Image.new('RGBA',(w,h)); draw_fn(c); return shadow(crisp(c))
def tl(c,title=True):
    beam_v(c,14,132,10); beam_h(c,10,132,14)
    if title: beam_h(c,16,132,35,6)
    bracket(c,6,10)
def tr(c,double=False):
    beam_v(c,14,132,121); beam_h(c,0,129,14); beam_h(c,0,121,35,6)
    if double: beam_v(c,14,41,99,6)
    bracket(c,111,10,flip_x=True)
def bl(c): beam_v(c,0,129,10); beam_h(c,10,132,121); bracket(c,6,111,flip_y=True)
def br(c): beam_v(c,0,129,121); beam_h(c,0,129,121); bracket(c,111,111,flip_x=True,flip_y=True)
def ptl(c):
    beam_h(c,60,132,14); beam_h(c,60,132,35,6); beam_v(c,60,132,10)
    r=ring((132,132),'sheet5_00',24,38,shadow=False); off=(39-66,38-66)
    c.alpha_composite(r,off)   # ring centred where CoA puts the portrait
def edge_top(w=128,h=132):
    c=Image.new('RGBA',(w,h)); beam_h(c,0,w,14); beam_h(c,0,w,35,6); return shadow(c)
def edge_bottom(w=128,h=132):
    c=Image.new('RGBA',(w,h)); beam_h(c,0,w,121); return shadow(c)
def edge_left(w=132,h=128):
    c=Image.new('RGBA',(w,h)); beam_v(c,0,h,10); return shadow(c)
def edge_right(w=132,h=128):
    c=Image.new('RGBA',(w,h)); beam_v(c,0,h,121); return shadow(c)
def paste_uv(atlas,img,u0,u1,v0,v1):
    W,H=atlas.size; box=(round(u0*W),round(v0*H),round(u1*W),round(v1*H))
    img=img.resize((box[2]-box[0],box[3]-box[1]),Image.LANCZOS)
    atlas.paste(Image.new('RGBA',img.size,(0,0,0,0)),box[:2]); atlas.paste(img,box[:2])
def build(base_metal,base_h,base_v):
    M=base_metal.copy(); Hh=base_h.copy(); V=base_v.copy()
    paste_uv(M,cell(tl),0.525391,0.783203,0.00195312,0.259766)
    paste_uv(M,cell(ptl),0.263672,0.521484,0.263672,0.521484)
    paste_uv(M,cell(tr),0.00195312,0.259766,0.263672,0.521484)
    paste_uv(M,cell(lambda c:tr(c,True)),0.00195312,0.259766,0.525391,0.783203)
    paste_uv(M,cell(bl),0.00195312,0.259766,0.00195312,0.259766)
    paste_uv(M,cell(br),0.263672,0.521484,0.00195312,0.259766)
    paste_uv(Hh,edge_top(),0,1,0.263672,0.521484); paste_uv(Hh,edge_bottom(),0,1,0.00195312,0.259766)
    paste_uv(V,edge_left(),0.00195312,0.259766,0,1); paste_uv(V,edge_right(),0.263672,0.521484,0,1)
    return M,Hh,V
def build2x(M,Hh,V):
    M=M.copy(); Hh=Hh.copy(); V=V.copy()
    paste_uv(M,cell(tl),0.520508,0.77832,0.000976562,0.258789); paste_uv(M,cell(ptl),0.260742,0.518555,0.260742,0.518555)
    paste_uv(M,cell(tr),0.000976562,0.258789,0.260742,0.518555); paste_uv(M,cell(lambda c:tr(c,True)),0.000976562,0.258789,0.520508,0.77832)
    paste_uv(M,cell(bl),0.000976562,0.258789,0.000976562,0.258789); paste_uv(M,cell(br),0.260742,0.518555,0.000976562,0.258789)
    paste_uv(Hh,edge_bottom(),0,1,0.000976562,0.258789); paste_uv(Hh,edge_top(),0,1,0.260742,0.518555)
    paste_uv(V,edge_left(),0.000976562,0.258789,0,1); paste_uv(V,edge_right(),0.260742,0.518555,0,1)
    return M,Hh,V
