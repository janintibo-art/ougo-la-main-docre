# blender -b --factory-startup -P sons_mesure.py -- <fichiers ou dossier> : ou un morceau se fait trop discret (fenetres de 2 s, par rapport a sa force habituelle)
import aud, glob, os, sys, numpy as np
noms = sorted(f for a in sys.argv[sys.argv.index('--') + 1:] for f in (glob.glob(a + '/m_*.wav') + glob.glob(a + '/m_*.ogg') if os.path.isdir(a) else [a]))
for f in noms:
    s = aud.Sound(f); x = s.data(); r = s.specs[0]; d = len(x) / r; p = int(r / 2); e = (x.astype('f4') ** 2).mean(1); n = len(e) // p; e = e[:n * p].reshape(n, p).mean(1)
    e = 10 * np.log10(np.convolve(e, np.ones(4) / 4, 'same') + 1e-9); m = np.percentile(e, 60); bas = e < m - 10; trous = []; i = 0
    while i < n:
        j = i
        while j < n and bas[j]: j += 1
        if j - i >= 3: trous.append((round(i / 2, 1), round(j / 2, 1)))
        i = max(j, i + 1)
    print('MESURE %-22s %5.1f s  %5.1f dB  debut %4.1f  fin %4.1f  trous %s' % (os.path.basename(f), d, m, next(i for i in range(n) if not bas[i]) / 2, d - (n - next(i for i in range(n) if not bas[::-1][i])) / 2, [t for t in trous if t[0] > 0 and t[1] < n / 2]))
