# Recolours the pulled textures and packs them into patch-HBU.MPQ (BLP2 uncompressed, zlib in the archive).
import os, sys, ctypes
sys.path.insert(0,'/home/claude/mpqtool'); sys.path.insert(0,'.')
import blp; from recolor import swap
from PIL import Image
L=ctypes.CDLL('/home/claude/StormLib/b/libstorm.so')
SKIP=('ChatFrameBackground','UI-Tooltip-Background')   # tinted by code; stay neutral
GLOW=('ButtonHilight-Square','Quickslot-Depress','Panel-Button-Highlight','MinimizeButton-Highlight')
out=sys.argv[1]; os.makedirs('blp',exist_ok=True); files=[]
for i,f in enumerate(sorted(os.listdir('orig'))):
    if any(k in f for k in SKIP): continue
    mode='glow' if any(g in f for g in GLOW) else 'brass' if 'UI-StatusBar' in f else 'material'
    im=swap(Image.open('orig/'+f).convert('RGBA'),i,mode); im.save('new/'+f)
    p='blp/'+f[:-4]+'.blp'; blp.write(im,p); files.append((p,f[:-4].replace('__','\\')+'.blp'))
import glue
names={n.lower():i for i,(p,n) in enumerate(files)}
import ingame, stage5
sys.path.insert(0,'/home/claude/kit2/tools'); import controls   # kit part 2: close, check box, scroll, slider, drop-down
for n,im in list(ingame.build().items())+list(stage5.build().items())+list(glue.build().items())+list(controls.build().items()):
    p='blp/'+n.replace('\\','__'); blp.write(im,p)
    if n.lower() in names: files[names[n.lower()]]=(p,n)
    else: files.append((p,n))
if os.path.exists(out): os.remove(out)
h=ctypes.c_void_p()
assert L.SFileCreateArchive(out.encode(),0,4096,ctypes.byref(h)), 'create'
for p,n in files:
    assert L.SFileAddFileEx(h,p.encode(),n.encode(),0x80000200,2,2), n
L.SFileCloseArchive(h); print(len(files),'files', os.path.getsize(out))
# the same files again as Data\\enUS\\patch-enUS-Z.MPQ: the locale patches (patch-enUS-3: chat tabs, minimap ring)
# outrank every patch in Data, so only a locale patch of our own can replace what they bring
import shutil; shutil.copy(out, os.path.join(os.path.dirname(out),'patch-enUS-Z.MPQ'))
