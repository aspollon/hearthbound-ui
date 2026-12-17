# Keys out the magenta background of the generated kit sheets and saves every separate piece as its own PNG.
import cv2, numpy as np, sys, os, glob
src, out = sys.argv[1], sys.argv[2]
MAG = np.array([255, 0, 255], np.float32)  # BGR
for path in sorted(glob.glob(src + '/*.jpg')):
    img = cv2.imread(path).astype(np.float32)
    b, g, r = img[..., 0], img[..., 1], img[..., 2]
    # "magenta-ness" is about 255 on the background and 15 or less on wood, brass, parchment and stone
    m = np.minimum(r, b) - g
    alpha = np.clip((235 - m) / 220.0, 0, 1)
    alpha[alpha < 0.06] = 0
    # unmix: take the magenta share back out of edge and glow pixels, so no pink fringe is left
    a3 = np.maximum(alpha, 1e-3)[..., None]
    img = np.where(alpha[..., None] > 0, (img - (1 - a3) * MAG) / a3, 0)
    a8 = (alpha * 255).astype(np.uint8)
    mask = cv2.morphologyEx((a8 > 40).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    n, lab, stats, _ = cv2.connectedComponentsWithStats(mask)
    name = os.path.splitext(os.path.basename(path))[0]
    k = 0
    for i in range(1, n):
        x, y, w, h, area = stats[i]
        if area < 1500: continue
        k += 1
        pad = 6
        x0, y0, x1, y1 = max(0, x - pad), max(0, y - pad), min(img.shape[1], x + w + pad), min(img.shape[0], y + h + pad)
        # a piece keeps its soft halo (glows) but not its neighbours
        own = cv2.dilate((lab == i).astype(np.uint8), np.ones((15, 15), np.uint8))[y0:y1, x0:x1]
        piece = np.dstack([np.clip(img[y0:y1, x0:x1], 0, 255).astype(np.uint8), a8[y0:y1, x0:x1] * own])
        cv2.imwrite(f'{out}/{name}_{k:02d}.png', piece)
    print(name, k)
