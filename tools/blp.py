# BLP2 writer, uncompressed BGRA with mipmaps (the 3.3.5 client reads it as is)
import struct, sys
from PIL import Image
def write(img, path):
    img = img.convert('RGBA'); w, h = img.size
    mips = []; cur = img
    while True:
        r, g, b, a = cur.split(); mips.append(Image.merge('RGBA', (b, g, r, a)).tobytes())
        if cur.size == (1, 1) or len(mips) == 16: break
        cur = cur.resize((max(1, cur.size[0] // 2), max(1, cur.size[1] // 2)), Image.LANCZOS)
    off = 148 + 1024; offs = []; sizes = []
    for m in mips: offs.append(off); sizes.append(len(m)); off += len(m)
    offs += [0] * (16 - len(offs)); sizes += [0] * (16 - len(sizes))
    hdr = b'BLP2' + struct.pack('<IBBBBII', 1, 3, 8, 8, 1, w, h) + struct.pack('<16I', *offs) + struct.pack('<16I', *sizes)
    open(path, 'wb').write(hdr + b'\0' * 1024 + b''.join(mips))
if __name__ == '__main__':
    im = Image.open(sys.argv[1]).convert('RGBA'); w, h = map(int, sys.argv[3].split('x'))
    write(im.resize((w, h), Image.LANCZOS), sys.argv[2])
