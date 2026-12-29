# Sons de la terre 10, le Coeur du Blanc.  python outils/sons_coeur.py jeu/sons
import sys, zlib; sys.dont_write_bytecode = True
from instruments import *
def graine(nom): R.bit_generator.state = np.random.default_rng(zlib.crc32(nom.encode())).bit_generator.state
def son(nom, gain):
    def faire(f): graine(nom); s = f(); n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain); return f
    return faire
onde = lambda f: 2 * np.pi * np.cumsum(f) / SR
@son('pointille', .6)
def _(): d = 1.1; t = T(d); return sum(np.where(t > i * .07, np.exp(-6 * np.maximum(0, t - i * .07)) * np.sin(2 * np.pi * f * np.maximum(0, t - i * .07)), 0) * .3 for i, f in enumerate((523, 659, 784, 1047))) + .12 * np.exp(-14 * t) * bande(R.normal(size=len(t)), 1800, .8)
@son('pli_tire', .55)
def _(): d = .9; t = T(d); return bande(R.normal(size=len(t)), 2600, .8) * courbe(d, (0, 0), (.08, .9), (.4, .35), (d, 0)) * (.7 + .3 * np.sin(2 * np.pi * 23 * t))
@son('pli_pose', .7)
def _(): d = .6; t = T(d); return np.exp(-9 * t) * (.8 * np.sin(onde(62 + 50 * np.exp(-20 * t))) + .5 * bande(R.normal(size=len(t)), 900, .9))
@son('gomme', .5)
def _(): d = .55; t = T(d); return bande(R.normal(size=len(t)), 1500, .6) * np.abs(np.sin(2 * np.pi * 5.5 * t)) ** .7 * np.exp(-1.5 * t)
