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
@son('geant_soupir', .7)
def _(): d = 2.4; t = T(d); e = courbe(d, (0, 0), (.5, 1), (1.1, .7), (d, 0)); f = courbe(d, (0, 92), (.5, 104), (d, 58)); r = R.normal(size=len(t)); return e * (.5 * np.sin(onde(f)) + .22 * np.sin(onde(f * 2)) + .10 * np.sin(onde(f * 3)) + .30 * bande(r, 420, .8))
@son('geant_tremble', .4)
def _(): d = 1.3; t = T(d); e = np.sin(np.pi * t / d); return e * (.6 * np.sin(onde(np.full(len(t), 54.0))) + .35 * bande(R.normal(size=len(t)), 180, .7)) * (.6 + .4 * np.sin(2 * np.pi * 17 * t))
@son('porteur_baille', .6)
def _(): d = 1.5; t = T(d); e = courbe(d, (0, 0), (.25, .8), (.9, 1), (d, 0)); f = courbe(d, (0, 120), (.5, 210), (d, 98)); return e * (.55 * np.sin(onde(f)) + .25 * np.sin(onde(f * 2)) + .14 * np.sin(onde(f * 3)) + .12 * bande(R.normal(size=len(t)), 700, .7))
# ---------- les musiques : le tonnerre bat toutes les 3,2 s, donc 75 a la noire. Un pas lourd, un silence, un pas.
F = lambda n: 440 * 2 ** ((n - 69) / 12)
ACC = [(38, 62, 65, 69), (36, 60, 64, 67), (34, 58, 62, 65), (33, 57, 61, 64), (38, 62, 65, 69), (41, 60, 65, 69), (43, 58, 62, 67), (45, 57, 61, 64)]
MEL = [[(0, 74, 1.5), (1.5, 77, .5), (2, 76, 1), (3, 74, 1)], [(0, 72, 2.5), (3, 67, .5), (3.5, 69, .5)], [(0, 70, 1.5), (1.5, 74, .5), (2, 72, 1), (3, 70, 1)], [(0, 69, 3)], [(0, 74, 1), (1, 77, 1), (2, 81, 1.5), (3.5, 79, .5)], [(0, 77, 2), (2, 76, 1), (3, 72, 1)], [(0, 74, 1.5), (1.5, 70, 1.5), (3, 67, 1)], [(0, 69, 2.5), (3, 73, 1)]]
def marche(fin):
    def f(L, Q, b):
        graine('marche%d' % fin)
        for m in range(16):
            a = ACC[m % 8]; poser(L, tamb(64, .7, .9), m * 4 * b); poser(Q, tamb(80, .5, .5), (m * 4 + 2) * b)
            for q in (0, 1.5, 2, 3.5) if fin else (0, 2): poser(L if q % 1 else Q, basse(F(a[0]), 1.2 * b, .55), (m * 4 + q) * b)
            for i in range(8): poser(Q if i % 2 else L, udu(150 + 24 * (i % 3), .30 if i % 4 == 3 else .15), (m * 4 + i * .5) * b)
            for i, q in enumerate((.5, 1, 1.5, 2.5, 3, 3.5)): poser(L if i % 2 else Q, marimba(F(a[1 + i % 3] + (12 if i > 3 else 0)), .30), (m * 4 + q + .02 * R.random()) * b)
            if m >= 4 or fin:
                for t, n, d in MEL[m % 8]: poser(Q, flutiau(F(n), d * b * .92, .34), (m * 4 + t) * b); poser(L, kalimba(F(n), 1.4, .16), (m * 4 + t) * b)
            if fin:
                for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n), 4 * b, .14), m * 4 * b)
                poser(Q, cloche(F(a[2] + 24), 2.4, .08), (m * 4 + 3) * b)
        tasser(L, Q)
    return f
morceau('m_plateau', 75, 16, marche(False)); morceau('m_plateau_fin', 86, 16, marche(True))
def gorge(L, Q, b): # tout en bas, ou le tonnerre n'arrive plus : trois ronfleurs et des gouttes de lumiere
    graine('gorge'); acc = [(38, 62, 65, 69), (34, 58, 65, 69), (31, 58, 62, 67), (33, 57, 64, 67)]
    for m in range(12):
        a = acc[m % 4]
        for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n - 12), 4.2 * b, .17), m * 4 * b)
        poser(L, basse(F(a[0]), 3 * b, .5), m * 4 * b); poser(Q, tamb(58, .8, .45), m * 4 * b)
        for q, n in ((0, 1), (.75, 3), (1.5, 2), (2.5, 3), (3.25, 1)): poser(Q if n % 2 else L, celesta(F(a[n] + 12), 2.0, .20), (m * 4 + q + .03 * R.random()) * b)
        if m % 2: poser(Q, marimba(F(a[1] - 12), .4), (m * 4 + 2) * b); poser(L, marimba(F(a[2] - 12), .3), (m * 4 + 2.5) * b)
        if m >= 4: [poser(Q, flute(F(n), d * b, .13), (m * 4 + t) * b) for t, n, d in ([(0, 74, 2), (2, 77, 1), (3, 76, 1)], [(0, 74, 3)], [(0, 70, 1.5), (1.5, 74, 1.5), (3, 79, 1)], [(0, 76, 2), (2, 73, 1.5)])[m % 4]]
    tasser(L, Q)
morceau('m_tonnerre', 66, 12, gorge)
def releve(L, Q, b): # la releve : tout le monde pousse ensemble, ho hisse
    graine('releve')
    for m in range(16):
        a = ACC[m % 8]
        for q in range(8): poser(L if q % 2 else Q, basse(F(a[0]), .42 * b, .7 if q % 4 == 0 else .38), (m * 4 + q * .5) * b); poser(Q, udu(98 + 14 * (m % 4), .75 if q in (0, 3, 6) else .28), (m * 4 + q * .5) * b)
        for q in (0, 1, 2, 3): poser(L if q % 2 else Q, tamb(72 if q % 2 == 0 else 120, .4, .7 if q % 2 == 0 else .4), (m * 4 + q) * b)
        for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n), .9 * b, .26), (m * 4 + 0) * b); poser(Q if i % 2 else L, voix(F(n), .9 * b, .20), (m * 4 + 2) * b)
        for t, n, d in MEL[m % 8]: poser(Q, flutiau(F(n + (12 if m > 7 else 0)), d * b * .88, .30), (m * 4 + t) * b); poser(L, pizz(F(n), .30), (m * 4 + t) * b)
    tasser(L, Q)
morceau('m_geants', 112, 16, releve)
