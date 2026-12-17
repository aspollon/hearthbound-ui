# Textures of Hearthbound's own glue screens (patch-HB.MPQ): panel nine-slice, roster rows, banners.
import sys; sys.path.insert(0,'/home/claude/mpqtool')
from PIL import Image, ImageEnhance
from kitmap import kit, hslice, crisp
import blp, os
OUT='/home/claude/hbglue/Interface/Glues/Hearthbound/'
os.makedirs(OUT,exist_ok=True)
def save(im,name,size):
    im=crisp(im.resize(size,Image.LANCZOS)); blp.write(im,OUT+name+'.blp'); im.save('/home/claude/skin/hb_'+name+'.png')
# panel: kit list panel, square 256 so the corners keep their shape; Lua cuts it into nine
save(kit('sheet4_06'),'Panel',(256,256))
save(kit('sheet1_08'),'Parchment',(256,256))
# roster row: a long wooden plaque, and the same with a warm rim for the selected one
save(hslice(kit('sheet2_01'),512,128,0.9),'Row',(512,128))
save(hslice(kit('sheet2_00'),512,128,0.9),'RowSelected',(512,128))
save(kit('sheet1_06'),'Banner',(256,64))   # near the kit's own size: shown small, it stays sharp
from kitmap import ring
save(ring((128,128),'sheet5_00',40,62,shadow=False),'Ring',(128,128))   # open centre: the portrait shows through
save(kit('sheet5_02'),'Badge',(64,64))
save(kit('sheet8_02'),'Ribbon',(512,128))
save(kit('sheet9_00'),'PanelDark',(256,256))   # dark wood panel behind the race and class choice
