# Sons de la terre 8, l'Archipel des Coquilles : des bulles, du bois mouille, une baleine.  python outils/sons_archipel.py jeu/sons
import sys, zlib; sys.dont_write_bytecode = True
from instruments import *
def graine(nom): R.bit_generator.state = np.random.default_rng(zlib.crc32(nom.encode())).bit_generator.state
def son(nom, gain):
    def faire(f): graine(nom); s = f(); n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain); return f
    return faire
onde = lambda f: 2 * np.pi * np.cumsum(f) / SR
def chant(d, pts, v=1.0): # la voix de la baleine : grave, ronde, qui glisse
    t = T(d); f = courbe(d, *pts, l=.12); p = onde(f * (1 + .008 * np.sin(2 * np.pi * 4.1 * t))); e = np.minimum(1, t * 3.5) * np.minimum(1, (d - t) * 2.2)
    return v * e * (np.sin(p) + .42 * np.sin(2 * p) + .20 * np.sin(3 * p) + .07 * np.sin(5 * p) + .05 * vapeur(f * 2, 200))
def chapelet(d, n, f0, f1, v=.5): b = np.zeros(int(d * SR)); [poser(b[:], bulle(f0 + (f1 - f0) * R.random(), .10 + .10 * R.random(), v * (.4 + .6 * R.random())), 0) for _ in range(0)]; return suite([(R.random() * (d - .25), bulle(f0 + (f1 - f0) * R.random(), .10 + .10 * R.random(), v * (.4 + .6 * R.random()))) for _ in range(n)], d)
@son('baleine_grogne', .75)
def _(): return chant(1.7, ((0, 74), (.5, 96), (1.0, 82), (1.7, 66)))
@son('baleine_inspire', .6)
def _(): d = 1.9; t = T(d); e = np.sin(np.pi * np.minimum(1, t / d) ** 1.6); return e * (.5 * bande(R.normal(size=len(t)), 620, .8) * .4 + .5 * np.sin(onde(70 + 60 * t / d)))
@son('baleine_souffle', .7)
def _(): d = 2.1; t = T(d); e = np.minimum(1, t * 6) * np.exp(-1.3 * t) * np.minimum(1, (d - t) * 5); return e * (.45 * bande(R.normal(size=len(t)), 900, .9) + .6 * np.sin(onde(125 - 60 * t / d))) + chapelet(d, 26, 260, 900, .30)
@son('baleine_pop', .8)
def _(): return suite([(0, tamb(120, .4)), (0, bulle(180, .34, 1.0, 5.0)), (.10, chapelet(.9, 16, 300, 1100, .4)), (.16, chant(.7, ((0, 140), (.3, 260), (.7, 210)), .45))], 1.15)
@son('baleine_brasse', .6)
def _(): d = 1.1; t = T(d); return np.sin(np.pi * t / d) ** 1.5 * (.6 * bande(R.normal(size=len(t)), 300, .8) + .3 * np.sin(onde(80 - 25 * t / d)))
@son('baleine_chant', .75)
def _(): return suite([(0, chant(1.9, ((0, 147), (.7, 196), (1.3, 220), (1.9, 196)))), (1.7, chant(1.5, ((0, 247), (.5, 294), (1.5, 220)), .8)), (3.0, chant(2.2, ((0, 196), (.6, 165), (1.4, 147), (2.2, 147)), .9)), (.4, chapelet(3.5, 14, 500, 1500, .10))], 5.2)
# ---------- les musiques
ACC = [(43, 59, 62, 67), (40, 59, 64, 67), (48, 60, 64, 67), (50, 57, 62, 66)]
MEL = {0: [(0, 74, 1), (1, 71, .5), (1.5, 74, 1.5), (3, 79, 1)], 1: [(0, 76, 1.5), (1.5, 74, .5), (2, 71, 2)], 2: [(0, 72, 1), (1, 76, 1), (2, 79, 1), (3, 76, 1)], 3: [(0, 74, 2.5), (2.5, 69, .5), (3, 71, 1)],
       4: [(0, 83, 1), (1, 81, .5), (1.5, 79, 1.5), (3, 74, 1)], 5: [(0, 76, 1), (1, 79, 1), (2, 83, 2)], 6: [(0, 84, 1), (1, 83, .5), (1.5, 79, .5), (2, 76, 1), (3, 79, 1)], 7: [(0, 74, 3)]}
def lagon(fin):
    def f(L, Q, b):
        graine('lagon')
        for m in range(16):
            a = ACC[m % 4]
            for q, n in ((0, 0), (1.5, 1), (2, 2), (2.5, 3), (3.5, 2)): poser(L if q % 1 else Q, marimba(F(a[n]), .46 if n else .7), (m * 4 + q) * b)   # une barque qui se balance
            poser(L, basse(F(a[0] - 12 if a[0] > 45 else a[0]), 1.4 * b, .5), m * 4 * b); poser(Q, basse(F(a[0] + (0 if a[0] < 45 else -5)), .9 * b, .34), (m * 4 + 2.5) * b)
            for q in (0, 1.5, 2.5): poser(Q, udu(150 if q else 105, .5), (m * 4 + q) * b)
            for q in range(8): poser(L if q % 2 else Q, calebasse(.55 if q % 4 == 2 else .28), (m * 4 + q * .5 + (.05 if q % 2 else 0)) * b)
            if m % 2: [poser(L if i % 2 else Q, bulle(420 + 260 * i, .16, .10), (m * 4 + 3 + i * .22) * b) for i in range(4)]
            if m >= 4 or fin:
                for t, n, d in MEL[m % 8]: poser(Q, flutiau(F(n), d * b * .92, .30), (m * 4 + t) * b); poser(L, celesta(F(n + 12), 1.4, .07), (m * 4 + t) * b)
            if fin and m % 4 == 0: poser(L, chant(6.5 * b, ((0, F(a[0] + 12)), (2 * b, F(a[0] + 16)), (4.5 * b, F(a[0] + 19)), (6.5 * b, F(a[0] + 12))), .26), m * 4 * b)
            if fin: [poser(Q if i % 2 else L, voix(F(n), 3.8 * b, .12), m * 4 * b) for i, n in enumerate(a[1:])]
        tasser(L, Q)
    return f
morceau('m_archipel', 100, 16, lagon(False)); morceau('m_archipel_fin', 104, 16, lagon(True))
def palais(L, Q, b):
    graine('palais'); acc = [(45, 64, 69, 71), (41, 65, 69, 72), (48, 64, 67, 71), (43, 62, 67, 74)]
    for m in range(12):
        a = acc[m % 4]
        for i, n in enumerate(a[1:]): poser(L if i % 2 else Q, voix(F(n), 4.2 * b, .16), m * 4 * b)
        poser(L, basse(F(a[0] - 12), 3 * b, .5), m * 4 * b)
        for q, n in ((0, 1), (.5, 2), (1, 3), (2, 2), (2.5, 3), (3, 1)): poser(Q if n % 2 else L, celesta(F(a[n] + 12), 2.0, .26 if q else .34), (m * 4 + q + .03 * R.random()) * b)
        if m % 2: poser(Q, cloche(F(a[3] + 12), 3.0, .10), (m * 4 + 3) * b); [poser(L, bulle(300 + 200 * i, .2, .10), (m * 4 + 1.5 + i * .25) * b) for i in range(3)]
        if m >= 4: [poser(Q, flute(F(n), d * b, .13), (m * 4 + t) * b) for t, n, d in ([(0, 76, 2), (2, 74, 1), (3, 71, 1)], [(0, 72, 3)], [(0, 71, 1.5), (1.5, 74, 1.5), (3, 79, 1)], [(0, 74, 3.5)])[m % 4]]
    tasser(L, Q)
morceau('m_nacre', 66, 12, palais)
def retient(L, Q, b): # elle retient son souffle : ca monte, ca monte, et rien ne sort
    graine('retient')
    for m in range(8):
        r = (40, 41, 43, 44)[m % 4]
        for q in range(7 if m % 4 == 3 else 8): poser(L if q % 2 else Q, basse(F(r), .42 * b, .7 if q % 4 == 0 else .4), (m * 4 + q * .5) * b); poser(Q, udu(95 + 12 * (m % 4), .8 if q in (0, 3, 6) else .3), (m * 4 + q * .5) * b)
        for q in (1, 3): poser(L, tamb(150, .3, .45), (m * 4 + q) * b) if m % 4 < 3 or q == 1 else None
        for t, n, d in ([(0, 64, .5), (.5, 67, .5), (1, 71, 1), (2.5, 70, 1)], [(0, 65, .5), (.5, 68, .5), (1, 72, 1), (2.5, 71, 1)], [(0, 67, .5), (.5, 71, .5), (1, 74, 1), (2.5, 73, 1)], [(0, 68, .5), (.5, 71, .5), (1, 76, 2)])[m % 4]: poser(Q, flutiau(F(n + (12 if m > 3 else 0)), d * b * .85, .34), (m * 4 + t) * b); poser(L, marimba(F(n), .4), (m * 4 + t) * b)
    tasser(L, Q)
morceau('m_baleine', 126, 8, retient)
def calme(L, Q, b): # une mesure on inspire, une mesure on souffle
    graine('calme'); acc = [(43, 62, 67, 71), (48, 64, 67, 72), (40, 59, 67, 71), (50, 62, 66, 69)]
    for m in range(8):
        a = acc[m // 2]; w = .24 if m % 2 == 0 else .15
        for i, n in enumerate(a[1:]): poser(Q if i % 2 else L, voix(F(n), 4 * b, w), m * 4 * b)
        if m % 2 == 0: poser(L, basse(F(a[0]), 3 * b, .5), m * 4 * b); poser(Q, chant(6 * b, ((0, F(a[0] + 12)), (3 * b, F(a[2])), (6 * b, F(a[1]))), .20), m * 4 * b)
        for q, n in ((0, 1), (1, 2), (2, 3), (3, 2)): poser(L if q % 2 else Q, celesta(F(a[n] + 12), 2.2, .22), (m * 4 + q) * b)
    tasser(L, Q)
morceau('m_baleine_calme', 60, 8, calme)
