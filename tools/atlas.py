# AtlasInfo.lua of the client: name -> (file, w, h, u0, u1, v0, v1)
import re
_A=None
def load():
    global _A
    if _A is None:
        s=open('/home/claude/skin/atlasinfo.lua',encoding='latin1').read(); _A={}
        for m in re.finditer(r'\["([^"]+)"\]\s*=\s*\{\s*"([^"]+)"\s*,\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.e-]+)\s*,\s*([\d.e-]+)\s*,\s*([\d.e-]+)\s*,\s*([\d.e-]+)',s):
            n,f,w,h,u0,u1,v0,v1=m.groups(); _A[n.lower()]=(f.replace('\\\\','\\').replace('/','\\').lower(),int(float(w)),int(float(h)),float(u0),float(u1),float(v0),float(v1))
    return _A
def of_file(path):
    p=path.lower().replace('/','\\'); return {n:v for n,v in load().items() if v[0]==p}
