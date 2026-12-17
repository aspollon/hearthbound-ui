# Recolours CoA's retail-style frame atlases in place (layout untouched): grey metal -> brass, stone -> dark oak.
import os
from PIL import Image
from recolor import swap
SKIP=('questmaplogatlas','questlogframe2x','UI-Character-Tab-Highlight','PaperDollSideTabs')  # parchment pages, tinted fills and the side tabs' icons keep their colours
GLOW=('Tab-Highlight',)
def build():
    T={}
    for i,f in enumerate(sorted(os.listdir('orig3'))):
        if any(k.lower() in f.lower() for k in SKIP): continue
        im=Image.open('orig3/'+f).convert('RGBA')
        T['\\'.join(f[:-4].split('__'))+'.blp']=swap(im,100+i,'material')
    import frames, redbutton, tabs
    for f,flip in (('Common__WowTabAtlas',False),('Common__WowTabTopAtlas',False),('Common__spellBookTabTopAtlas',False),('Common__GarrTabAtlas',False),('Common__GarTabTopAtlas',False)):
        key='Interface\\'+f.replace('__','\\')+'.blp'
        if key in T: T[key]=tabs.build(T[key],'interface\\'+f.replace('__','\\').lower(),flip)
    # built on the recoloured atlas: no red pixel left anywhere for the smaller mip levels to mix in
    T['Interface\\Buttons\\128RedButton.blp']=redbutton.build(T['Interface\\Buttons\\128RedButton.blp'])
    o=lambda n: Image.open('orig3/Interface__FrameGeneral__'+n+'.png').convert('RGBA')
    M,H,V=frames.build(o('UIFrameMetal'),o('UIFrameMetalHorizontal'),o('UIFrameMetalVertical'))
    T['Interface\\FrameGeneral\\UIFrameMetal.blp']=M; T['Interface\\FrameGeneral\\UIFrameMetalHorizontal.blp']=H; T['Interface\\FrameGeneral\\UIFrameMetalVertical.blp']=V
    M,H,V=frames.build2x(o('UIFrameMetal2x'),o('UIFrameMetalHorizontal2x'),o('UIFrameMetalVertical2x'))
    T['Interface\\FrameGeneral\\UIFrameMetal2x.blp']=M; T['Interface\\FrameGeneral\\UIFrameMetalHorizontal2x.blp']=H; T['Interface\\FrameGeneral\\UIFrameMetalVertical2x.blp']=V
    return T
