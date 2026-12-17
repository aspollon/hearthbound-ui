# Builds the Hearthbound loading-screen patch: one 2048x1024 DXT1 BLP per wallpaper (composed for 16:9, the way the
# client stretches it), LoadingScreens.dbc rows for them and LoadingScreenVariation.dbc pools per map.
import struct, sys, os, ctypes, etcpak, numpy as np
from PIL import Image
import pools
LIST = open('list.txt').read().split()
DBC = '/mnt/user-data/uploads/Downloads/hbls/'
OUT = 'build/'
FIRST_ID = 20001

def blp_dxt1(im):
    w, h = im.size; mips = []
    while True:
        src = im if im.width >= 4 and im.height >= 4 else im.resize((max(4, im.width), max(4, im.height)))   # one block minimum
        a = np.ascontiguousarray(np.asarray(src.convert('RGBA')))
        mips.append(etcpak.compress_bc1(a.tobytes(), src.width, src.height))
        if im.width == 1 and im.height == 1: break
        im = im.resize((max(1, im.width // 2), max(1, im.height // 2)), Image.LANCZOS)
    head = b'BLP2' + struct.pack('<I', 1) + bytes([2, 0, 0, 1]) + struct.pack('<II', w, h)
    off = 20 + 64 + 64 + 1024; offs = []; sizes = []
    for m in mips: offs.append(off); sizes.append(len(m)); off += len(m)
    offs += [0] * (16 - len(offs)); sizes += [0] * (16 - len(sizes))
    return head + struct.pack('<16I', *offs) + struct.pack('<16I', *sizes) + b'\0' * 1024 + b''.join(mips)

def read_dbc(f):
    d = open(f, 'rb').read(); n, fc, rs, ss = struct.unpack('<4I', d[4:20])
    return [d[20 + i * rs:20 + (i + 1) * rs] for i in range(n)], d[20 + n * rs:], fc, rs

def write_dbc(rows, strings, fc, rs):
    return b'WDBC' + struct.pack('<4I', len(rows), fc, rs, len(strings)) + b''.join(rows) + strings

os.makedirs(OUT + 'Interface/Glues/LoadingScreens/Hearthbound', exist_ok=True)
os.makedirs(OUT + 'DBFilesClient', exist_ok=True)
keep = [i for i in range(1, len(LIST) + 1) if i not in pools.DROP]
ids = {n: FIRST_ID + n for n in keep}

if 'nopics' not in sys.argv:
    for n in keep:
        im = Image.open('LS%02d.jpg' % n).convert('RGB').resize((2048, 1024), Image.LANCZOS)
        open(OUT + 'Interface/Glues/LoadingScreens/Hearthbound/Hearthbound%02d.blp' % n, 'wb').write(blp_dxt1(im))

rows, st, fc, rs = read_dbc(DBC + 'LoadingScreens.J.dbc')
st = bytearray(st)
def add(s):
    o = len(st); st.extend(s.encode() + b'\0'); return o
for n in keep:
    path = 'Interface\\Glues\\LoadingScreens\\Hearthbound\\Hearthbound%02d.blp' % n
    rows.append(struct.pack('<4I', ids[n], add('Hearthbound%02d' % n), add(path), 0))
open(OUT + 'DBFilesClient/LoadingScreens.dbc', 'wb').write(write_dbc(rows, bytes(st), fc, rs))

vrows, vst, vfc, vrs = read_dbc(DBC + 'LoadingScreenVariation.dbc')
out = []
for r in vrows:
    m = struct.unpack('<I', r[:4])[0]
    pool = pools.POOLS.get(m, pools.POOLS[None])
    vals = [ids[n] for n in pool][:16]; vals += [0] * (16 - len(vals))
    out.append(struct.pack('<I16I', m, *vals))
open(OUT + 'DBFilesClient/LoadingScreenVariation.dbc', 'wb').write(write_dbc(out, vst, vfc, vrs))
print('screens', len(keep), 'maps', len(out))
