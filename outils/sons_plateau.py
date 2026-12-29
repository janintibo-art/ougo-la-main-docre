# Sons de la terre 9, le Plateau des Geants.  python outils/sons_plateau.py jeu/sons
import sys, zlib; sys.dont_write_bytecode = True
from instruments import *
def graine(nom): R.bit_generator.state = np.random.default_rng(zlib.crc32(nom.encode())).bit_generator.state
def son(nom, gain):
    def faire(f): graine(nom); s = f(); n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain); return f
    return faire
onde = lambda f: 2 * np.pi * np.cumsum(f) / SR
@son('tonnerre', .6)
def _(): d = 1.7; t = T(d); r = R.normal(size=len(t)); return np.minimum(1, t * 14) * np.exp(-2.2 * t) * (.8 * bande(r, 110, .9) * (1 + .5 * np.sin(2 * np.pi * 7 * t)) + .5 * np.sin(onde(62 - 14 * t / d)))
@son('eclair', .5)
def _(): d = .5; t = T(d); return np.exp(-9 * t) * (.45 * bande(R.normal(size=len(t)), 2400, .9) + .4 * np.sign(np.sin(onde(420 * np.exp(-5 * t) + 90))) * .5)
@son('menhir_pas', .7)
def _(): d = .55; t = T(d); return np.exp(-8 * t) * (.9 * np.sin(onde(48 + 60 * np.exp(-22 * t))) + .35 * bande(R.normal(size=len(t)), 260, .8))
@son('orage_plein', .5)
def _(): d = .9; t = T(d); return np.minimum(1, t * 20) * np.exp(-3 * t) * sum(a * np.sin(2 * np.pi * f * t) for f, a in ((392, .4), (587, .35), (784, .3), (1175, .15)))
