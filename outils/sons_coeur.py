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
@son('blanc_soupir', .6)
def _(): d = 2.6; t = T(d); e = courbe(d, (0, 0), (.7, 1), (1.4, .6), (d, 0)); return e * (.7 * bande(R.normal(size=len(t)), 620, .8) + .25 * np.sin(onde(courbe(d, (0, 190), (.7, 230), (d, 120)))))
# ---------- musiques
CO_ACC = [(48, 64, 67, 72), (45, 60, 64, 69), (41, 60, 65, 69), (43, 59, 62, 67)]
CO_MEL = [[(0, 76, 1), (1, 74, .5), (1.5, 72, 1.5), (3, 67, 1)], [(0, 69, 1.5), (1.5, 72, .5), (2, 76, 2)], [(0, 77, 1), (1, 76, 1), (2, 72, 1), (3, 69, 1)], [(0, 71, 1), (1, 74, 1), (2, 67, 2)]]
def page(plein): # la boite a musique d'un livre qu'on ouvre ; plein : tout le village joue
    def f(L, Q, b):
        graine('page%d' % plein)
        for m in range(16):
            a = CO_ACC[m % 4]
            for q in range(8): poser(L if q % 2 else Q, celesta(F(a[1 + q % 3] + 12), 1.4, .16), (m * 4 + q * .5 + .02 * R.random()) * b)
            poser(L, basse(F(a[0]), 2.6 * b, .30 + .15 * plein), m * 4 * b)
            if m >= 2 or plein: [(poser(Q, flute(F(n), d * b, .15), (m * 4 + t) * b), poser(L, celesta(F(n + 12), 1.5, .16), (m * 4 + t) * b)) for t, n, d in CO_MEL[m % 4]]
            if plein:
                for q in (0, 1.5, 2, 3.5): poser(Q, udu(110, .4), (m * 4 + q) * b)
                for q in (1, 3): poser(L, tamb(150, .3, .35), (m * 4 + q) * b)
                for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n), 3.6 * b, .12 if m < 8 else .19), m * 4 * b)
                if m >= 8: [poser(L, pizz(F(n - 12), .3), (m * 4 + t) * b) for t, n, d in CO_MEL[m % 4]]
        tasser(L, Q)
    return f
morceau('m_coeur', 72, 16, page(0)); morceau('m_coeur_fin', 92, 16, page(1))
def presque(L, Q, b): # la Page Blanche : presque rien, et de la place entre les notes
    graine('presque'); acc = [(45, 60, 64, 71), (41, 60, 64, 69), (38, 57, 65, 69), (40, 59, 64, 68)]
    for m in range(12):
        a = acc[m % 4]; poser(L if m % 2 else Q, voix(F(a[1]), 4.2 * b, .13), m * 4 * b); poser(L, basse(F(a[0]), 3.4 * b, .30), m * 4 * b)
        for q, n in ((0, 3), (1.5, 2), (2.5, 1)) if m % 2 else ((.5, 2), (3, 3)): poser(Q if n % 2 else L, celesta(F(a[n] + 12), 2.6, .22), (m * 4 + q) * b)
    tasser(L, Q)
morceau('m_page', 60, 12, presque)
def blanc(L, Q, b): # il se souvient : la meme melodie, qui n'ose pas finir ses phrases
    graine('blanc'); acc = [(45, 60, 64, 69), (41, 60, 65, 69), (48, 60, 64, 67), (43, 59, 62, 67)]
    for m in range(16):
        a = acc[m % 4]; poser(L, basse(F(a[0]), 1.8 * b, .5), m * 4 * b); poser(Q, tamb(52, .9, .45), m * 4 * b); poser(Q, tamb(52, .7, .3), (m * 4 + .5) * b)
        for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n), 3.9 * b, .18), m * 4 * b)
        for q in range(8): poser(Q if q % 2 else L, marimba(F(a[1 + (q * 2) % 3]), .22), (m * 4 + q * .5) * b)
        for t, n, d in CO_MEL[m % 4][:3 if m < 8 else 4]: poser(Q, flute(F(n - 3 if m % 4 == 0 else n), d * b, .20), (m * 4 + t) * b)
    tasser(L, Q)
morceau('m_blanc', 84, 16, blanc)
