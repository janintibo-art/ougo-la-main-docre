# Sons de la terre 5, le Volcan Ronron : un volcan qui est un gros chat.  python outils/sons_volcan.py jeu/sons
import sys; sys.dont_write_bytecode = True
from instruments import *
def bruitage(nom, s, gain): n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain)   # ni clic au debut, ni clic a la fin
souf = lambda d, c, l=.5: bande(R.normal(size=int(d * SR)), c, l)
# betes et choses du volcan
bruitage('tortue', suite([(0, gosier(1.0, ((0, 98), (.3, 158), (.5, 166), (1, 84)), ((0, 280), (.32, 640), (.6, 560), (1, 300)), ((0, 720), (.35, 1080), (.7, 900), (1, 620)), ((0, 0), (.07, .5), (.36, 1), (.68, .75), (1, 0)), ((0, .9), (.35, .35), (.6, .4), (1, .95)), 1.1)), (0, souf(1.0, 150, .5) * np.sin(np.pi * T(1.0)) * .14)] + [(q, bois(f, v)) for q, f, v in ((.02, 430, .35), (.08, 360, .3), (.13, 510, .25), (.2, 400, .2), (.8, 340, .22), (.88, 300, .3))], 1.0), .7)
croque = lambda v: suite([(q, souf(.05, c, .5) * np.exp(-75 * T(.05)) * v * .42) for q, c in ((0, 2600), (.022, 1700), (.05, 2200))] + [(0, bois(560, v * .9)), (.03, bois(430, v * .6))], .16)
t = T(.25); g = courbe(.25, (0, 340), (.10, 135), (.25, 520)); g = 2 * np.pi * np.cumsum(g) / SR
bruitage('miam', suite([(0, croque(1)), (.16, croque(.7)), (.33, (np.sin(g) + .35 * np.sin(2 * g) + .12 * np.sin(3 * g)) * courbe(.25, (0, 0), (.03, 1), (.10, .55), (.17, .95), (.25, 0)))], .6), .7)
bruitage('chauffe', suite([(0, crepite(.85, 60) * .7), (0, souf(.9, 4600, .5) * courbe(.9, (0, 0), (.06, .10), (.3, .05), (.9, 0))), (.24, gosier(.62, ((0, 225), (.2, 330), (.4, 350), (.62, 285)), ((0, 330), (.62, 380)), ((0, 760), (.3, 900), (.62, 700)), ((0, 0), (.09, 1), (.38, .8), (.62, 0)), pente=1.5, air=.14))], .9), .5)
# meche, explosion, vapeur
t = T(2.0); f = 620 * 3.1 ** ((t / 2) ** 1.35) * (1 + .010 * np.sin(2 * np.pi * np.cumsum(5 + 3 * t) / SR) * np.minimum(1, t)); p = 2 * np.pi * np.cumsum(f) / SR; e = .22 + .78 * (t / 2) ** 1.4
bruitage('meche', e * (np.sin(p) + .13 * np.sin(2 * p) + .3 * vapeur(f, 90) + .16 * vapeur(f * 2, 900)) + crepite(2.0, 170) * .35 * (.5 + .5 * t / 2), .36)
t = T(1.1); p = 2 * np.pi * np.cumsum(46 + 200 * np.exp(-9 * t)) / SR
bruitage('boum', suite([(0, (np.sin(p) + .42 * np.sin(2 * p) + .16 * np.sin(3 * p)) * np.exp(-3.8 * t) * np.minimum(1, t * 160)), (0, souffle(.9, 560, 5) * 1.1), (0, souffle(.12, 2600, 40) * .7), (.44, bulle(92, .30, .42, 2.6)), (.70, bulle(150, .18, .24, 2.4))] + [(.24 + i * .085, bois(520 - 45 * i, .20 - .02 * i)) for i in range(6)], 1.1), .85)
t = T(.7); bruitage('gresille', .8 * vapeur(courbe(.7, (0, 4300), (.2, 3100), (.7, 1700)), 1300) * np.exp(-5.5 * t) * .6 + crepite(.7, 150) * np.exp(-2.2 * t) * .7 + suite([(0, tamb(130, .16, .4)), (.1, bulle(260, .12, .25)), (.24, bulle(330, .10, .16))], .7), .62)
t = T(1.6); e = courbe(1.6, (0, 0), (.42, .04), (.85, .9), (1.05, 1), (1.25, .7), (1.6, 0)); c = courbe(1.6, (0, 420), (.4, 520), (1.1, 2300), (1.6, 3100))
bruitage('geyser', suite([(q, bulle(f, .17, v)) for q, f, v in ((0, 105, .55), (.11, 140, .6), (.2, 118, .7), (.29, 165, .75), (.37, 135, .8), (.44, 190, .7), (.51, 160, .6), (.58, 220, .5), (.66, 250, .35))] + [(0, e * (.55 * vapeur(c, 700) + .20 * vapeur(c * 2.1, 1500) + .30 * souf(1.6, 260, .6)) * (1 + .18 * np.sin(2 * np.pi * 13 * t)))], 1.6), .7)
bruitage('bulles', suite([(q, bulle(f, d, v)) for q, f, d, v in ((0, 105, .19, .8), (.13, 175, .11, .5), (.23, 120, .19, 1), (.37, 215, .10, .5), (.45, 140, .17, .95), (.57, 260, .09, .4), (.63, 185, .15, .7))] + [(0, filtre(R.normal(size=int(.8 * SR)), 300) * np.sin(np.pi * T(.8) / .8) * .35)], .8), .7)
t = T(.9); e = courbe(.9, (0, 0), (.10, .9), (.5, 1), (.9, 0)); c = 2900 + 350 * np.sin(2 * np.pi * 3.1 * t) + 500 * t; bruitage('siffle', e * (.55 * vapeur(c, 260) + .4 * vapeur(c * 1.25, 1500)) * (.72 + .28 * np.sin(2 * np.pi * 19 * t)), .42)
t = T(.7); bruitage('lave', suite([(0, filtre(R.normal(size=len(t)), 420) * np.exp(-8 * t) * np.minimum(1, t * 60) * 2.6), (0, ton(230, 66, .38, 7) * .9), (.16, bulle(98, .24, .9, 2.4)), (.36, bulle(150, .17, .55, 2.3)), (.51, bulle(215, .12, .3)), (.05, vapeur(np.full(int(.5 * SR), 2600.), 900) * np.exp(-7 * T(.5)) * .05)], .7), .75)
bruitage('pelote', filtre(suite([(q, tamb(118 + 14 * i, .15, v) * np.exp(-13 * T(.15))) for i, (q, v) in enumerate(((0, 1), (.13, .5), (.215, .24)))] + [(q, souffle(.07, 900, 45) * v) for q, v in ((0, .9), (.13, .45), (.215, .2))], .3), 900), .6)
# le chat, du plus gros au plus petit
s = ronronne(2.4, ((0, .16), (.35, .75), (.75, 1), (1.12, .7), (1.32, .16), (1.42, .16), (1.7, .6), (2.0, .66), (2.25, .3), (2.4, .16)), ((0, 22), (1.2, 23), (1.45, 26), (2.2, 25.5), (2.4, 22)), True)
q = int(np.argmin(np.convolve(np.abs(np.concatenate([s[-1000:], s[:1000]])), np.ones(90), 'same')[100:-100])) + 100 - 1000; ecrire('ronron', np.roll(s, -q), gain=.65)   # la couture tombe la ou il ne fait presque pas de bruit
def miaou(doux=False, d=1.3): # mrr... mia-ou
    if doux: return gosier(1.5, ((0, 205), (.24, 275), (.34, 290), (.62, 372), (.95, 318), (1.2, 300), (1.5, 345)), ((0, 300), (.3, 330), (.62, 760), (.9, 640), (1.2, 400), (1.5, 340)), ((0, 900), (.36, 1900), (.62, 1400), (.95, 1050), (1.5, 760)), ((0, 0), (.06, .5), (.26, .45), (.34, .55), (.62, 1), (1.0, .8), (1.25, .5), (1.5, 0)), ((0, .95), (.26, .9), (.4, .1), (1.1, .05), (1.5, .3)), 1.5)
    return gosier(d, *([(t * d / 1.3, v) for t, v in c] for c in (((0, 128), (.26, 165), (.36, 215), (.58, 318), (.8, 268), (1.05, 178), (1.3, 112)), ((0, 270), (.28, 330), (.40, 480), (.6, 880), (.82, 760), (1.08, 420), (1.3, 330)), ((0, 800), (.28, 1200), (.38, 1950), (.6, 1450), (.85, 1150), (1.1, 800), (1.3, 700)), ((0, 0), (.06, .55), (.26, .5), (.36, .7), (.56, 1), (.85, .85), (1.1, .5), (1.3, 0)), ((0, 1), (.28, .9), (.42, .25), (.8, .2), (1.0, .7), (1.3, 1)))), 1.05)
bruitage('miaou', miaou(), .75)
bruitage('miaou_doux', miaou(True) + ronronne(1.5, ((0, .1), (.4, .3), (.9, .35), (1.5, 0)), ((0, 24), (1.5, 26))) * .5, .62)
bruitage('chaton', gosier(.45, ((0, 700), (.1, 960), (.2, 1080), (.45, 800)), ((0, 700), (.12, 1250), (.25, 1150), (.45, 700)), ((0, 2900), (.12, 2500), (.45, 1500)), ((0, 0), (.05, .6), (.16, 1), (.3, .6), (.45, 0)), ((0, .5), (.09, 0)), 1.3), .42)
t = T(.9); e = courbe(.9, (0, 0), (.05, 1), (.22, .85), (.5, .45), (.9, 0)); c = courbe(.9, (0, 1500), (.08, 2500), (.35, 2900), (.9, 1700)); bruitage('feule', e * (.6 * vapeur(c, 900) + .22 * vapeur(c * 1.9, 1400)) * (1 - .35 * np.exp(-4 * t) * (.5 + .5 * np.sin(2 * np.pi * 41 * t))) + .5 * gosier(.9, ((0, 150), (.15, 210), (.5, 140)), ((0, 500), (.5, 420)), ((0, 1500), (.5, 1100)), ((0, 0), (.05, .6), (.3, .2), (.5, 0)), ((0, .9),)), .5)
bruitage('pattechat', suite([(0, ronronne(4.0, ((0, 0), (.5, .35), (1.7, .9), (2.6, 1), (3.3, .5), (4.0, 0)), ((0, 17), (2.4, 25), (4, 23))) * .8), (0, tamb(50, 1.0, .5))] + [(q, voix(F(n), 3.9 - q, v)) for q, n, v in ((.3, 43, 1.0), (.5, 55, .75), (.8, 59, .6), (1.0, 62, .6), (1.3, 69, .32))] + [(1.25 + q, kalimba(F(n), 1.7, .85)) for q, n in ((0, 74), (.17, 74), (.51, 71), (.68, 74), (.85, 76), (1.02, 79), (1.19, 83))] + [(2.44, flutiau(F(86), 1.2, .13))], 4.0), .85)
# musiques. Un petit air les relie : deux notes pareilles, un silence, et ca repart (ron-ron... ron-ron)
AIR = [[(0, 74, .42), (.5, 74, .42), (1.5, 71, .42), (2, 74, .5), (2.5, 76, 1), (3.5, 74, .45)], [(0, 72, .42), (.5, 72, .42), (1.5, 69, .42), (2, 72, .5), (2.5, 74, 1.2)], [(0, 76, .42), (.5, 76, .42), (1.5, 79, .42), (2, 76, .5), (2.5, 74, .5), (3, 72, .9)], [(0, 71, .5), (.5, 69, .42), (1, 67, 1.3)],
       [(0, 74, .42), (.5, 74, .42), (1.5, 71, .42), (2, 74, .5), (2.5, 76, 1), (3.5, 74, .45)], [(0, 72, .42), (.5, 72, .42), (1.5, 69, .42), (2, 72, .5), (2.5, 77, 1), (3.5, 76, .45)], [(0, 76, .5), (.5, 74, .42), (1, 72, .5), (1.5, 76, .5), (2, 74, .5), (2.5, 72, .42), (3, 69, .9)], [(0, 67, .42), (.5, 67, .42), (1.5, 79, 1)]]
def volcan(L, Q, b): # sol, avec un fa naturel gourmand : la basse marche, les graines glissent, le marimba repond a contretemps
    ac = dict(G=(31, 59, 62, 67), F=(29, 57, 60, 65), C=(36, 60, 64, 67), E=(28, 59, 64, 67), A=(33, 57, 60, 64), D=(26, 57, 62, 66)); gr = 'G F C G G F CF G'.split(); suit = 'G F C G'.split() + gr + 'E C A D'.split() + gr
    pont = [[(0, 79, 1.5), (1.5, 76, .5), (2, 71, 1), (3, 74, 1)], [(0, 76, 1.5), (1.5, 74, .5), (2, 72, 2)], [(0, 72, 1), (1, 76, 1), (2, 81, 1.5), (3.5, 79, .5)], [(0, 78, 1), (1, 74, .5), (1.5, 76, .5), (2, 78, .5), (2.5, 81, 1)]]
    for m in range(24):
        o = m * 4; k = suit[m]; a, z = ac[k[0]], ac[k[-1]]; air = 4 <= m < 12 or m >= 16; fin = m in (15, 23)
        for q, n, d, v in ((0, a[0] + 12, 1.5, .44), (2, z[2] - 12 if z[0] < 33 else z[0] + 7, .8, .35), (3, z[0] + 12, .8, .38)): poser(L, basse(F(n), d * b, v), (o + q) * b)
        if m % 2: x = suit[(m + 1) % 24][0]; poser(L, basse(F(ac[x][0] + 12 - (1 if x in 'FC' else 2)), .4 * b, .28), (o + 3.53) * b)
        for q in (.53, 1.53, 2.53, 3.53):
            for i, n in enumerate((a if q < 2 else z)[1:]): poser(Q if i % 2 else L, marimba(F(n), .17, .5), (o + q + .012 * i) * b)
        for q, v, d in ((0, .5, .2), (1, .3, .07), (1.53, .36, .07), (2, .5, .2), (3, .3, .07), (3.53, .36, .07)): poser(Q, calebasse(v, d), (o + q) * b)
        for q, f, v in ((0, 74, .62), (1.53, 118, .30), (2, 84, .42), (2.77, 142, .26), (3.53, 118, .34)): poser(L, udu(f, v), (o + q) * b)
        for q in ((0, 1.5, 3) if m % 2 == 0 else (1, 2)): poser(Q, bois(980, .27), (o + q) * b)
        if m >= 12: [poser(L if q == 1 else Q, patte(.50), (o + q) * b) for q in (1, 3)]
        for i in (1, 2): poser(L if i > 1 else Q, voix(F(a[i]), 4.1 * b, .075), o * b)
        if not air:
            for q, i, u in ((0, 2, 12), (.77, 3, 12), (1.53, 1, 12), (2, 2, 12), (2.77, 3, 12), (3.53, 1, 24)): poser(L if i == 3 else Q, kalimba(F(a[i] + u), 1.4, .27), (o + q) * b)
        if 12 <= m < 16:
            for t, n, d in pont[m - 12]: poser(L, kalimba(F(n), 1.8, .36), (o + t) * b); poser(L, marimba(F(n), .26), (o + t) * b); poser(Q, voix(F(n), max(.5, d * b * 1.1), .13), (o + t) * b)
        if air:
            for t, n, d in AIR[(m - 4) % 12 % 8]:
                t += .03 * (t % 1 == .5); poser(Q, flutiau(F(n), d * b, .41), (o + t) * b); h = max(x for x in range(n - 9, n - 2) if x % 12 in {y % 12 for y in (a if t < 2 else z)[1:]})   # la seconde voix : la note d'accord juste dessous
                if m >= 16: poser(L, marimba(F(h), .26), (o + t) * b); poser(L, kalimba(F(n + 12), 1.2, .10), (o + t) * b)
        if m in (3, 7, 11, 19, 23): [(poser(L, marimba(F(n), .42), (o + t) * b), poser(Q, kalimba(F(n + 12), 1.2, .16), (o + t) * b)) for t, n in ((2.53, 74), (3, 74), (3.53, 79))]   # la reponse : ron-ron... hop
        if fin: [poser(L if i % 2 else Q, udu(90 + 22 * i, .34), (o + 2.5 + i * .25) * b) for i in range(6)]
    tasser(L, Q, .72)
morceau('m_volcan', 108, 24, volcan)
def panier(L, Q, b): # la grotte est un panier : quelqu'un d'enorme y dort, une respiration par mesure
    ac = [(39, 55, 58, 62, 65), (36, 55, 58, 62, 63), (32, 55, 60, 62, 63), (31, 53, 58, 62, 65), (39, 55, 58, 62, 65), (36, 55, 58, 62, 63), (29, 56, 60, 63, 67), (34, 56, 60, 63, 65), (32, 55, 60, 62, 63), (31, 53, 58, 62, 65), (29, 56, 60, 63, 67), (35, 54, 58, 63, 65)]
    air = [((1, 70), (1.5, 70), (3, 67)), ((1.5, 75), (2.5, 74)), ((1, 72), (1.5, 72), (3, 67)), ((2, 65), (3.5, 70)), ((1, 70), (1.5, 70), (2.5, 74), (3.25, 79)), ((2, 75), (3, 74)), ((1, 72), (1.5, 72), (2.5, 68), (3.5, 67)), ((1.5, 65), (3, 70)), ((.5, 74), (1, 74), (2.5, 79), (3.5, 75)), ((1.5, 74), (3, 70)), ((1, 72), (1.5, 72), (3, 68)), ((1, 65), (2, 63), (3, 58))]
    for m in range(12):
        a = ac[m]; o = m * 4; d = 4 * b; poser(L, ronronne(d, ((0, .1), (.22 * d, .85), (.36 * d, 1), (.5 * d, .55), (.56 * d, .1), (.62 * d, .1), (.76 * d, .5), (.88 * d, .5), (d, .1)), ((0, 21), (.5 * d, 22), (.62 * d, 25), (d, 24))) * .20, o * b)
        for i, n in enumerate(a): poser(Q if i % 2 else L, voix(F(n if i else n + 12 * (n < 36)), 5.2 * b, .10 if i else .24), (o - .5) % 48 * b)
        poser(L, marimba(F(a[0] + 12), .34, 1.6), o * b); poser(Q, marimba(F(a[2]), .13, 1.4), (o + 2) * b)
        for t, n in air[m]: poser(Q if n > 70 else L, kalimba(F(n), 2.8, .44), (o + t) * b); poser(L if n > 70 else Q, kalimba(F(n + 12), 2.2, .07), (o + t + .75) * b)
        if m % 4 == 3: [poser(Q if i % 2 else L, patte(.13 - .02 * i), (o + .5 + i * .5) * b) for i in range(4)]   # un chaton passe sur la pointe des pattes
        if m == 7: poser(Q, filtre(gosier(.5, ((0, 520), (.25, 640), (.5, 560)), ((0, 420), (.5, 520)), ((0, 1500), (.5, 1200)), ((0, 0), (.15, 1), (.5, 0)), ((0, .9),), 1.6), 1800) * .05, (o + 3.4) * b)   # et reve un peu
    tasser(L, Q, .7)
morceau('m_panier', 64, 12, panier)
def chat(L, Q, b): # le gros matou veut jouer : l'air du volcan passe en mineur et sautille
    ac = dict(G=(43, 58, 62, 67), C=(36, 60, 63, 67), D=(38, 57, 60, 66), E=(39, 58, 63, 67), B=(34, 58, 62, 65), F=(41, 57, 60, 65)); suit = 'G G C D G E CD G E B C G E F D D'.split(); w = lambda t: t + .14 * (t % 1 == .5)   # croches qui boitent
    air = [((0, 74), (.5, 74), (1.5, 70), (2, 74), (2.5, 75), (3, 74)), ((0, 72), (.5, 72), (1.5, 69), (2, 70), (3, 67)), ((0, 75), (.5, 75), (1.5, 72), (2, 75), (2.5, 77), (3, 75)), ((0, 74), (.5, 73), (1, 74), (2, 69), (3, 66)), ((0, 74), (.5, 74), (1.5, 70), (2, 74), (2.5, 79)), ((0, 79), (.5, 79), (1.5, 75), (2, 79), (2.5, 80), (3, 79)), ((0, 75), (.5, 74), (1, 72), (1.5, 75), (2, 74), (2.5, 72), (3, 69), (3.5, 66)), ((0, 67), (1, 67), (2, 79)),
           ((0, 82, 1), (1, 79, .5), (1.5, 80, .5), (2, 79, 1), (3, 75, 1)), ((0, 77, 1), (1, 74, .5), (1.5, 75, .5), (2, 74, 1), (3, 70, 1)), ((0, 75, .5), (.5, 74, .5), (1, 75, .5), (1.5, 79, 1), (2.5, 77, .5), (3, 75, 1)), ((0, 74, 1.5), (1.5, 70, .5), (2, 67, 1.5)), ((0, 79, 1), (1, 82, .5), (1.5, 80, .5), (2, 79, 1), (3, 75, 1)), ((0, 77, 1), (1, 81, .5), (1.5, 79, .5), (2, 77, 1), (3, 81, 1)), [(i * .5, 62 + i) for i in range(8)], ((0, 74),)]
    for m in range(16):
        o = m * 4; k = suit[m]; a, z = ac[k[0]], ac[k[-1]]; fort = m < 14
        if fort:
            for q, n in ((0, a[0]), (1, a[0] + 7 if a[0] < 40 else a[0] - 5), (2, z[0]), (3, z[0] + 7 if z[0] < 40 else z[0] - 5)): poser(L, pizz(F(n), .80, .5), (o + q) * b); poser(L, basse(F(n), .42 * b, .30), (o + q) * b)
            for q in (0, 1, 2, 3): [poser(Q if i % 2 else L, pizz(F(n), .26, .3), (o + q + .64 + .01 * i) * b) for i, n in enumerate((a if q < 2 else z)[1:])]
            for q, f, v in ((0, 78, .95), (1.64, 104, .55), (2, 78, .70), (3.64, 126, .55)): poser(Q, tamb(f, .4, v), (o + q) * b)
            for q in (1, 3): poser(L, patte(.80), (o + q) * b)
            for q in range(4): poser(Q, calebasse(.22, .06), (o + q) * b); poser(L, calebasse(.40, .06), (o + q + .64) * b)
        for x in air[m]:
            t, n = x[:2]; poser(Q, pizz(F(n), .62, .5), (o + w(t)) * b); poser(L, marimba(F(n + 12), .17, .5), (o + w(t)) * b)
            if len(x) > 2: poser(Q, flutiau(F(n), x[2] * b * .9, .36), (o + w(t)) * b)
        if m in (3, 7): [poser(Q if i % 2 else L, tamb(170 - 18 * i, .25, .42), (o + 2.67 + i / 3) * b) for i in range(4)]
        if m == 7: [poser(L, bois(f, .6), (o + t) * b) for t, f in ((2.64, 1150), (3, 860))]   # toc toc
        if m == 14: [poser(L if i % 2 else Q, patte(.20 + .03 * i), (o + w(i * .5)) * b) for i in range(8)]; d = 4 * b; poser(L, ronronne(d, ((0, 0), (d * .85, 1), (d, 0)), ((0, 20), (d, 28))) * .35, o * b)   # il approche a pas de loup, il ronronne
        if m == 15: poser(L, tamb(70, .6, .8), o * b); poser(L, pizz(F(38), 1.0, .6), o * b); poser(Q, miaou(d=.85) * .42, (o + .9) * b); [poser(Q if i % 2 else L, tamb(92 + 9 * i, .25, .30 + .05 * i), (o + 3 + i / 6) * b) for i in range(6)]
    tasser(L, Q, .4)
morceau('m_chat', 132, 16, chat)
print('sons du volcan ok')
