# Packs /home/claude/hbglue/Interface into patch-HB.MPQ.
import os, sys, ctypes
L=ctypes.CDLL('/home/claude/StormLib/b/libstorm.so'); root='/home/claude/hbglue'; out=sys.argv[1]
files=[]
for d,_,fs in os.walk(root+'/Interface'):
    for f in fs: p=os.path.join(d,f); files.append((p,os.path.relpath(p,root).replace('/','\\')))
if os.path.exists(out): os.remove(out)
h=ctypes.c_void_p(); assert L.SFileCreateArchive(out.encode(),0,256,ctypes.byref(h))
for p,n in files: assert L.SFileAddFileEx(h,p.encode(),n.encode(),0x80000200,2,2), n
L.SFileCloseArchive(h); print(len(files),'files',os.path.getsize(out))
