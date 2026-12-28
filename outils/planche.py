import bpy, sys, numpy as np
a = sys.argv[sys.argv.index('--') + 1:]; sortie, col, L = a[0], int(a[1]), int(a[2]); ims = []
for f in a[3:]:
    i = bpy.data.images.load(f); i.scale(L, int(i.size[1] * L / i.size[0])); p = np.empty(i.size[0] * i.size[1] * 4, np.float32); i.pixels.foreach_get(p); ims.append(p.reshape(i.size[1], i.size[0], 4))
h = ims[0].shape[0]; g = 8; li = -(-len(ims) // col); T = np.ones((li * (h + g) - g, col * (L + g) - g, 4), np.float32)
for k, p in enumerate(ims): y = (li - 1 - k // col) * (h + g); x = (k % col) * (L + g); T[y:y + h, x:x + L] = p[:h]
o = bpy.data.images.new('o', T.shape[1], T.shape[0]); o.pixels.foreach_set(T.ravel()); o.filepath_raw = sortie; o.file_format = 'JPEG'; o.save(quality=88)
