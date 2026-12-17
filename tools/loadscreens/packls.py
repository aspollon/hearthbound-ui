# Packs build/ into the loading-screen MPQ (StormLib from the sandbox build).
import ctypes, os, sys
L = ctypes.CDLL('/home/claude/StormLib/b/libstorm.so')
out = sys.argv[1]
if os.path.exists(out): os.remove(out)
files = []
for root, _, names in os.walk('build'):
    for n in names:
        p = os.path.join(root, n); files.append((p, os.path.relpath(p, 'build').replace('/', '\\')))
h = ctypes.c_void_p()
assert L.SFileCreateArchive(out.encode(), 0, 256, ctypes.byref(h)), 'create'
for p, n in files:
    assert L.SFileAddFileEx(h, p.encode(), n.encode(), 0x80000200, 2, 2), n   # MPQ_FILE_COMPRESS|REPLACEEXISTING, zlib
L.SFileCloseArchive(h)
print(len(files), os.path.getsize(out))
