# texture de coups de pinceau, qui se repete : R = touches, G et B = nuages
import numpy as np, sys
N = 512; r = np.random.default_rng(3); ky = np.fft.fftfreq(N)[:, None] * N; kx = np.fft.fftfreq(N)[None] * N
def champ(f, ax=1.0, ang=0.0):
    x, y = kx * np.cos(ang) + ky * np.sin(ang), -kx * np.sin(ang) + ky * np.cos(ang)
    s = np.fft.ifft2(np.fft.fft2(r.normal(size=(N, N))) * np.exp(-((np.hypot(x / ax, y * ax) - f) / (f * .45)) ** 2)).real
    s = s / s.std(); return np.clip(.5 + s * .17, 0, 1)
touches = champ(17, 2.2, .5) * .6 + champ(38, 2.4, .7) * .4
img = np.stack([np.clip((touches - .5) * 1.35 + .5, 0, 1), champ(5) * .7 + champ(12) * .3, champ(4) * .65 + champ(14) * .35], -1)
import bpy
im = bpy.data.images.new('t', N, N); a = np.ones((N, N, 4), np.float32); a[..., :3] = img; im.colorspace_settings.name = 'Non-Color'; im.pixels.foreach_set(a.ravel()); im.filepath_raw = sys.argv[-1]; im.file_format = 'PNG'; im.save()
