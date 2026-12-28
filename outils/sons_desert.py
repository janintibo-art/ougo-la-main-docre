# Sons de la terre 6, le Desert des Os qui chantent : le squelette d'un gentil geant, qui sonne comme un xylophone.  python outils/sons_desert.py jeu/sons
import sys; sys.dont_write_bytecode = True
from instruments import *
def bruitage(nom, s, gain): n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain)   # ni clic au debut, ni clic a la fin
souf = lambda d, c, l=.5: bande(R.normal(size=int(d * SR)), c, l)   # bruit calcule en cercle : il se repete sans couture
fondu = lambda s, n=500: s * np.minimum(1, (len(s) - 1 - np.arange(len(s))) / n)   # une fin douce : jamais de coupure nette
peau = lambda f, d, v: fondu(tamb(f, d, v))
onde = lambda f: 2 * np.pi * np.cumsum(f) / SR
# instruments du desert
def osso(f, v=1.0, d=.7): t = T(d); return v * np.minimum(1, t * 1100) * np.minimum(1, (d - t) * 40) * (np.sin(2 * np.pi * f * t) * np.exp(-9 * (f / 520) ** .4 * t) + .34 * np.sin(2 * np.pi * f * 3.0 * t) * np.exp(-24 * t) + .13 * np.sin(2 * np.pi * f * 6.1 * t) * np.exp(-52 * t) + .10 * np.sin(2 * np.pi * f * 1.006 * t) * np.exp(-3.5 * t) + .22 * souffle(d, 1500, 95))   # lame d'os : la douzieme bien claire, un petit toc, un creux qui resonne
def mains(v=1.0): t = T(.16); x = souf(.16, 1350, .55); return v * .34 * x * sum(a * np.exp(-k * np.maximum(0, t - r)) * np.clip((t - r) * 900, 0, 1) for r, a, k in ((0, .7, 190), (.010, .8, 170), (.021, 1, 48))) * np.minimum(1, (.16 - t) * 60)   # plusieurs paires de mains, jamais tout a fait ensemble
def roseau(f, d, v=1.0): t = T(d); p = onde(f * (1 - .035 * np.exp(-34 * t)) * (1 + .008 * np.sin(2 * np.pi * 5.1 * t) * np.clip(t * 3 - .7, 0, 1))); return v * np.minimum(1, t * 45) * np.minimum(1, (d - t) * 24) * (np.sin(p) + .10 * np.sin(2 * p) + .27 * np.sin(3 * p) + .06 * np.sin(5 * p) + (.05 + .16 * np.exp(-26 * t)) * vapeur(np.full(len(t), f * 2.0), 500))   # tuyau bouche : creux et chaud, avec de l'air
def conque(f, d, v=1.0, h=.05): t = T(d); p = onde(f * (1 - .05 * np.exp(-t / h)) * (1 + .005 * np.sin(2 * np.pi * 4.7 * t) * np.clip(t * 2 - .5, 0, 1))); o = np.minimum(1, t / h); return v * o * np.minimum(1, (d - t) * 16) * (1 - .22 * np.minimum(1, t * 3)) * sum(a * o ** (k * .5) * np.sin(k * p) for k, a in ((1, 1), (2, .62), (3, .36), (4, .17), (5, .09), (6, .04))) * .62   # coquillage souffle : il s'eclaire en s'ouvrant
def cruche(f, d, v=1.0): t = T(d); p = onde(f * (1 + .10 * np.exp(-45 * t))); return v * np.minimum(1, t * 160) * np.minimum(1, (d - t) * 22) * np.exp(-2.4 * t) * (np.sin(p) + .55 * np.sin(2 * p) + .24 * np.sin(3 * p) + .10 * np.sin(4 * p) + .10 * np.exp(-30 * t) * lent(len(t), 700))   # basse ronde soufflee dans une cruche
def castagne(v=1.0, f=1750): t = T(.09); return v * (np.sin(2 * np.pi * f * t) * np.exp(-85 * t) + .6 * np.sin(2 * np.pi * f * 1.47 * t) * np.exp(-110 * t) + .3 * np.sin(2 * np.pi * f * .52 * t) * np.exp(-70 * t)) * np.minimum(1, t * 2500) * .7   # deux petits creux de bois qui se ferment
def grains(d, n, c0=700, c1=2200, e=None): # des grains de sable, chacun un minuscule choc rond
    b = np.zeros(int(d * SR)); e = np.ones(len(b)) if e is None else e
    for q, u, w in zip(R.random(n) * d, R.random(n), R.random(n)): f = c0 * (c1 / c0) ** u; k = T(.012); poser(b, np.sin(2 * np.pi * f * k) * np.exp(-330 * k) * np.minimum(1, k * 3000) * w ** 2 * e[int(q * SR)], q)
    return b
doux = lambda s: np.tanh(s / s.std() / 4.5)   # arrondit les grains trop forts : en boucle, un seul qui depasse s'entendrait revenir
# les petits chanteurs
def crri(f, n, v=1.0): d = n * .032 + .012; t = T(d); u = (t / .032) % 1; p = onde(f * (1 + .10 * t / d + .03 * np.sin(np.pi * u))); return v * np.sin(p) * (np.sin(np.pi * np.minimum(1, u * 1.12)) ** 1.3) * np.sin(np.pi * np.minimum(1, t / d)) ** .5 * (t < n * .032) + .10 * v * np.sin(2 * p) * np.sin(np.pi * t / d) ** 2
ecrire('grillon', suite([(.04, crri(2150, 5, .75)), (.29, crri(2150, 5, .8)), (.54, crri(2420, 9))], 1.0), gain=.28)
t = T(.10); bruitage('grillon_peur', suite([(0, np.sin(onde(1250 * 2.3 ** ((t / .1) ** .7))) * np.sin(np.pi * t / .1) ** .6), (.115, souf(.13, 1500, .6) * np.sin(np.pi * T(.13) / .13) * .13), (.215, osso(740, .35, .08))], .3), .38)
t = T(1.0); w = 2 * np.pi * t; f = 352 + 26 * np.sin(2 * w - .6) + 7 * np.sin(8 * w); f = f * 352 / f.mean(); p = onde(f); e = .16 + .84 * (.5 - .5 * np.cos(2 * w)) ** .7   # deux « nyiiin » par seconde, nombre entier d'ondes
s = sum(k ** -.9 * (1 / (1 + ((k * f - 1150 - 250 * np.sin(2 * w - 1.2)) / 330) ** 2) + .5 / (1 + ((k * f - 2500) / 420) ** 2) + .10) * np.sin(k * p) for k in range(1, 13)); ecrire('cigale', e * s * (.74 + .26 * np.cos(2 * np.pi * 24 * t)), gain=.36)
# le chant dans l'os, le sable
bruitage('os_chante', suite([(i * .042, osso(F(n), .55 + .09 * i, .5 - i * .042)) for i, n in enumerate((65, 69, 72, 74, 77, 81))] + [(0, fondu(ton(F(65), F(81), .28, 3), 2500) * .28)], .5), .6)
t = T(2.0); w = 2 * np.pi * t; bal = (.5 + .5 * np.cos(9 * w + 1.3 * np.sin(w))) ** 1.6; ecrire('sable', doux(.52 * souf(2.0, 190, .55) * (.45 + .55 * bal) + .22 * souf(2.0, 620, .7) * (.25 + .75 * bal) + .6 * grains(2.0, 1500, 500, 1900, .35 + .65 * bal) + .22 * np.sin(98 * w + .5 * np.sin(9 * w)) * (.5 + .5 * bal)), gain=.42)
bruitage('durcit', suite([(0, souf(.19, 700, .8) * courbe(.19, (0, 0), (.05, .9), (.12, .55), (.19, 0), l=.02) * .30), (0, grains(.18, 90) * .5), (.165, peau(128, .18, .75)), (.165, osso(392, .8, .18)), (.172, bois(610, .4))], .35), .6)
t = T(.9); bruitage('enfonce', suite([(0, np.sin(onde(150 * .36 ** (t / .9))) * courbe(.9, (0, 0), (.05, 1), (.5, .7), (.9, 0)) * .7), (0, souf(.9, 420, .8) * courbe(.9, (0, 0), (.1, .22), (.55, .16), (.9, 0))), (0, grains(.9, 420, 450, 1500, courbe(.9, (0, .3), (.2, 1), (.9, .1))))] + [(q, bulle(f, d, v, 1.8)) for q, f, d, v in ((.16, 215, .17, .55), (.31, 178, .17, .65), (.45, 148, .18, .7), (.60, 122, .20, .6))], .9), .68)
t = T(.42); bruitage('remonte', suite([(0, np.sin(onde(95 * 2.4 ** (t / .42))) * courbe(.42, (0, 0), (.3, .55), (.42, .1)) * .7), (0, souf(.45, 380, .7) * courbe(.45, (0, 0), (.35, .3), (.45, 0))), (.40, fondu(ton(260, 1050, .13, 14)) * 1.2), (.405, udu(185, .9)), (.40, osso(330, .5, .3)), (.44, souf(.76, 1300, .8) * courbe(.76, (0, 0), (.07, .17), (.3, .09), (.76, 0))), (.44, grains(.76, 520, 700, 2600, courbe(.76, (0, .6), (.1, 1), (.76, .02))) * .9)] + [(.62 + i * .11, bulle(300 + 60 * i, .09, .22 - .05 * i)) for i in range(3)], 1.2), .7)
bruitage('ptoui', suite([(0, souffle(.05, 1500, 70) * 1.1), (0, peau(210, .08, .7)), (.03, gosier(.30, ((0, 330), (.09, 410), (.30, 900)), ((0, 330), (.10, 400), (.30, 330)), ((0, 780), (.10, 900), (.24, 2300), (.30, 2400)), ((0, 0), (.03, 1), (.14, .75), (.24, .8), (.30, 0)), pente=1.4)), (.06, grains(.42, 200, 900, 2600, courbe(.42, (0, 1), (.42, 0))) * .8)] + [(.35 + .045 * i, bois(900 + 190 * i, .20 - .05 * i)) for i in range(3)], .5), .6)
# les choses en os
bruitage('porte_cotes', suite([(i * .062 + .004 * (i % 2), osso(F(n), .85 - .04 * i, .3)) for i, n in enumerate((53, 57, 60, 62, 65, 69, 72))] + [(i * .062, bois(430 + 55 * i, .5)) for i in range(7)] + [(0, souf(.5, 300, .6) * np.sin(np.pi * T(.5) / .5) * .10), (.40, peau(120, .2, .55))], .6), .62)
t = T(.36); c = courbe(.36, (0, 1500), (.2, 2500), (.36, 2100)); bruitage('coquille', suite([(0, (.40 * vapeur(c, 420) + .16 * vapeur(c * 1.5, 900)) * np.sin(np.pi * t / .36) ** .8 * (.55 + .45 * np.sin(2 * np.pi * (30 * t + 20 * t * t))) * .55), (.0, osso(587, .32, .2)), (.16, osso(784, .25, .2)), (.22, vapeur(courbe(.28, (0, 720), (.12, 900), (.28, 520)), 420) * np.sin(np.pi * T(.28) / .28) ** 1.3 * .42)], .5), .45)
t = T(1.0); bruitage('barque', np.sin(np.pi * t) ** 1.1 * (.5 * souf(1.0, 330, .6) + .30 * vapeur(courbe(1.0, (0, 620), (.5, 1050), (1, 700)), 500) + .5 * grains(1.0, 520, 600, 1700)) + suite([(.05, udu(150, .55)), (.52, udu(190, .30))], 1.0), .5)
bruitage('sel', suite([(0, crepite(.5, 46, 1500, 3600) * np.exp(-3 * T(.5)) * .8), (0, grains(.5, 260, 1100, 3600, courbe(.5, (0, .4), (.1, 1), (.5, 0)))), (0, souf(.5, 2300, .7) * courbe(.5, (0, 0), (.06, .10), (.5, 0)))] + [(.03 + i * .07, celesta(F(n), .35, .22 - .03 * i)) for i, n in enumerate((93, 89, 86, 81))], .5), .42)
t = T(2.0); w = 2 * np.pi * t; r = .55 + .45 * np.cos(3 * w + .7 * np.sin(w)); ecrire('colonne', doux(.55 * souf(2.0, 125, .5) * r + .36 * souf(2.0, 330, .5) * (.4 + .6 * r) + .13 * souf(2.0, 1500, .6) * (.8 + .2 * np.cos(2 * w)) + .4 * grains(2.0, 1100, 900, 2600) + suite([(q, x) for i, q in enumerate((.10, .43, .77, 1.12, 1.41, 1.78)) for x in (peau(92 + 9 * (i * 2 % 5), .2, .55), bois(300 + 40 * (i * 3 % 4), .22))], 2.0)), gain=.46)
q = np.cumsum([.085 - .045 * np.sin(np.pi * i / 13) for i in range(14)]) - .085; bruitage('serpent', suite([(x, osso(F(n), .45 + .4 * np.sin(np.pi * i / 13), .22)) for i, (x, n) in enumerate(zip(q, (48, 53, 50, 55, 53, 57, 55, 60, 57, 62, 57, 55, 53, 48)))] + [(x, bois(380 + 60 * (i % 3), .34)) for i, x in enumerate(q)] + [(0, souf(.85, 230, .6) * np.sin(np.pi * T(.85) / .85) * .20)], .9), .62)
bruitage('serpent_dore', suite([(q, x) for q, n, d in ((0, 65, .13), (.15, 72, .10), (.25, 72, .10), (.37, 77, .50)) for x in (conque(F(n), d, .55, .02), osso(F(n), .75, .5), osso(F(n + 12), .35, .4))] + [(.37, conque(F(69), .48, .35, .03)), (.37, conque(F(60), .48, .35, .03)), (.37, peau(110, .35, .8)), (0, peau(140, .2, .5)), (.62, mains(.7)), (.735, mains(.8))], .9), .7)
# une Grande Voix se reveille : elle baille, elle monte, elle trouve son accord
t = T(3.95); f = courbe(3.95, (0, F(41)), (.55, F(41)), (1.25, F(53)), (3.95, F(53)), l=.35) * (1 + .006 * np.sin(2 * np.pi * 4.4 * t) * np.clip(t - 1.2, 0, 1)); p = onde(f); o = courbe(3.95, (0, 0), (.5, .35), (1.3, 1), (2.6, .75), (3.95, 0), l=.2)
bruitage('grandevoix', suite([(0, sum(a * o ** (1 + .45 * k) * np.sin(k * p) for k, a in ((1, .8), (2, .75), (3, .5), (4, .3), (5, .17), (6, .10), (7, .05))) * .62), (0, vapeur(f * 2, 300) * o * .06)] + [(1.25 + .10 * i, voix(F(n), 2.65 - .10 * i, .42)) for i, n in enumerate((60, 65, 69, 72))] + [(1.30 + i * .11, osso(F(n), .42, 1.2)) for i, n in enumerate((65, 69, 72, 77, 81, 84))] + [(2.05, roseau(F(77), 1.5, .13)), (1.25, peau(66, .8, .55))], 4.0), .8)
# les scorpions
hi = lambda f, v: gosier(.075, ((0, f), (.03, f * 1.18), (.075, f * .9)), ((0, 480), (.075, 420)), ((0, 2300), (.075, 2100)), ((0, 0), (.02, 1), (.05, .6), (.075, 0)), pente=1.5) * v
bruitage('petit_scorpion', suite([(q, castagne(v, f)) for q, v, f in ((0, .7, 2300), (.055, .5, 2050), (.12, .8, 2300))] + [(.20 + .085 * i, hi(840 - 45 * i + 60 * (i % 2), .60 - .09 * i)) for i in range(3)], .5), .42)
bruitage('reine', gosier(1.0, ((0, 176), (.18, 168), (.42, 150), (.62, 172), (.85, 262), (1.0, 276)), ((0, 270), (.5, 300), (1.0, 330)), ((0, 780), (.45, 860), (1.0, 980)), ((0, 0), (.10, .8), (.40, .85), (.55, .7), (.82, 1), (1.0, 0)), ((0, .25), (.2, .05), (1, 0)), 1.3, .04), .5)   # la bouche fermee : hmm ?
hou3 = lambda f, d: gosier(d, ((0, f * 1.22), (d * .35, f * 1.1), (d, f * .8)), ((0, 330), (d * .4, 400), (d, 310)), ((0, 760), (d, 700)), ((0, 0), (d * .22, 1), (d * .6, .6), (d, 0)), ((0, .0), (d, .35)), 1.35, .10)
t = T(.20); bruitage('reine_triste', suite([(0, hou3(350, .27)), (.29, hou3(318, .24) * .85), (.55, hou3(285, .34) * .9), (.95, vapeur(courbe(.20, (0, 900), (.20, 2300)), 500) * np.sin(np.pi * t / .2) ** .8 * .26), (1.16, bulle(420, .12, .42, 1.9))], 1.3), .55)   # hou, hou, houu... snif, plic
def rrou(f, d): return gosier(d, ((0, f * .82), (d * .35, f * 1.12), (d * .6, f * 1.05), (d, f * .85)), ((0, 300), (d * .4, 430), (d, 320)), ((0, 760), (d * .4, 950), (d, 760)), ((0, 0), (d * .2, .9), (d * .6, 1), (d, 0)), ((0, .85), (d * .5, .7), (d, .3)), 1.4, .05)
bruitage('reine_contente', suite([(0, rrou(265, .46)), (.50, rrou(300, .40)), (.93, rrou(355, .50))] + [(q, castagne(v * 1.7, f)) for q, v, f in ((.02, .45, 1500), (.14, .3, 1750), (.21, .3, 1750), (.28, .5, 1500), (.52, .45, 1500), (.64, .3, 1750), (.71, .3, 1750), (.78, .5, 1500), (1.00, .35, 1750), (1.07, .35, 1750), (1.14, .4, 1750), (1.21, .4, 1750), (1.28, .65, 1400))], 1.5), .62)
bruitage('pompon', suite([(0, souf(.10, 2300, .7) * np.sin(np.pi * T(.10) / .10) * .20), (.085, souf(.11, 1800, .7) * np.sin(np.pi * T(.11) / .11) * .24), (.19, souf(.2, 520, .8) * np.exp(-20 * T(.2)) * .42), (.19, peau(105, .2, .9))], .4), .52)
t = T(.7); bruitage('anneau', vapeur(courbe(.7, (0, 1500), (.25, 950), (.7, 330)), 380) * courbe(.7, (0, 0), (.06, .8), (.25, .55), (.7, 0)) * .5 + .7 * grains(.7, 420, 500, 2200, courbe(.7, (0, 1), (.7, 0))) + suite([(0, peau(74, .5, 1.1)), (.02, osso(196, .5, .4))], .7), .66)
bruitage('pine', suite([(0, gosier(.33, ((0, 235), (.09, 262), (.33, 168)), ((0, 330), (.10, 520), (.33, 350)), ((0, 900), (.12, 1250), (.33, 800)), ((0, 0), (.04, 1), (.18, .8), (.33, 0)), ((0, .75), (.33, .9)), 1.2)), (.31, souf(.08, 1100, .6) * np.sin(np.pi * T(.08) / .08) * .2)], .4), .5)
# musiques. Croches ternaires : u est la derniere des trois. L'air saute sur un pied (long-court, long-looong)
u = .667
AIR = [[(0, 72, .55), (u, 68, .3), (1, 69, .55), (1 + u, 65, 1.1), (3, 62, .5), (3 + u, 65, .3)], [(0, 66, .55), (u, 69, .3), (1, 72, .55), (1 + u, 69, 1.1), (3, 74, .8)], [(0, 74, .55), (u, 69, .3), (1, 70, .55), (1 + u, 67, 1.1), (3, 64, .5), (3 + u, 67, .3)], [(0, 70, .55), (u, 72, .3), (1, 76, .55), (1 + u, 72, 1.1), (3, 79, .8)],
       [(0, 77, .55), (u, 71, .3), (1, 72, .55), (1 + u, 69, 1.1), (3, 65, .5), (3 + u, 69, .3)], [(0, 74, .55), (u, 73, .3), (1, 74, .55), (1 + u, 78, 1.1), (3, 74, .8)], [(0, 79, .55), (u, 74, .3), (1, 70, .55), (1 + u, 74, .3), (2, 72, .55), (2 + u, 67, .3), (3, 64, .55), (3 + u, 67, .3)], [(0, 65, .6), (1, 72, .3), (1 + u, 72, .3), (2, 77, .8)]]
def desert(L, Q, b): # fa majeur au soleil : une fanfare de poche en os, cruche et coquillages, qui marche en se dandinant
    ac = dict(F=(41, 60, 65, 69), D=(38, 60, 66, 69), G=(43, 58, 62, 67), C=(36, 58, 64, 67), B=(46, 58, 62, 65), N=(43, 59, 65, 67)); gr = 'F D G C F D GC F'.split(); suit = 'F B F C'.split() + gr + 'B F N C'.split() + gr
    pont = [[(0, 70, 1.5), (1 + u, 74, .3), (2, 77, 1.7)], [(0, 72, 1.5), (1 + u, 69, .3), (2, 65, 1.7)], [(0, 71, 1.5), (1 + u, 74, .3), (2, 79, 1.7)], [(0, 76, .6), (u, 74, .3), (1, 72, .6), (1 + u, 70, .3), (2, 67, .6), (2 + u, 70, .3), (3, 72, .9)]]
    for m in range(24):
        o = m * 4; k = suit[m]; a, z = ac[k[0]], ac[k[-1]]; air = 4 <= m < 12 or m >= 16; tous = m >= 16; fin = m in (11, 23); n5 = z[0] - 5 if z[0] > 40 else z[0] + 7
        for q, n, d, v in ((0, a[0], .85, .50), (2, n5 if len(k) < 2 else z[0], .85, .42)): poser(L, cruche(F(n), d * b, v), (o + q) * b)
        x = ac[suit[(m + 1) % 24][0]][0]; poser(L, cruche(F(x - 1 if m % 2 else x + 2), .3 * b, .34), (o + 3 + u) * b)
        for q in (1, 3): [poser(Q if i % 2 else L, conque(F(n), .30 * b, .15, .015), (o + q + .008 * i) * b) for i, n in enumerate((a if q < 2 else z)[1:])]; poser(L if q > 1 else Q, mains(.50 if m >= 4 else .36), (o + q) * b)
        for q in range(4): poser(Q, calebasse(.46, .14), (o + q) * b); poser(L, calebasse(.34, .06), (o + q + u) * b)
        for q, f, v in ((0, 82, .60), (1 + u, 122, .34), (2, 92, .44), (3 + u, 138, .28)): poser(L, udu(f, v), (o + q) * b)
        if m % 2: [poser(Q, bois(f, .26), (o + q) * b) for q, f in ((2 + u, 1050), (3, 840), (3 + u, 1050))]
        if not air or m >= 8: # le petit xylophone tourne derriere
            for q, i, h in ((u, 2, 12), (1, 3, 12), (1 + u, 1, 24), (2 + u, 3, 12), (3, 2, 12), (3 + u, 1, 24)): poser(L if i == 2 else Q, osso(F((a if q < 2 else z)[i] + h - (12 if air else 0)), .20 if air else .30, .5), (o + q) * b)
        if m < 4 and m % 2 == 0: [poser(Q, osso(F(n), .46), (o + t) * b) for t, n in ((0, 77), (u, 72), (1, 77))]
        if 12 <= m < 16:
            for t, n, d in pont[m - 12]: poser(Q, conque(F(n), d * b, .30, .04), (o + t) * b); poser(L, conque(F(max(x for x in range(n - 9, n - 2) if x % 12 in {y % 12 for y in a[1:]})), d * b, .20, .04), (o + t) * b)
            if m < 15: [poser(L if i % 2 else Q, osso(F(n), .40), (o + 2.333 + i / 3) * b) for i, n in enumerate(((77, 74, 70, 74, 77), (81, 77, 72, 77, 81), (83, 79, 74, 79, 83))[m - 12])]
        if air:
            for t, n, d in AIR[(m - 4) % 12]:
                poser(Q, roseau(F(n), d * b, .36), (o + t) * b); poser(L, osso(F(n + (12 if tous else 0)), .30 if tous else .52), (o + t) * b)
                if tous: poser(L, osso(F(n), .34), (o + t) * b)
                if tous and not fin: h = max(x for x in range(n - 9, n - 2) if x % 12 in {y % 12 for y in (a if t < 2 else z)[1:]}); poser(L, roseau(F(h), d * b, .12), (o + t) * b)
            if tous and not fin and len(k) < 2: [poser(Q if i % 2 else L, conque(F(n), d * b, .15, .02), (o + t) * b) for t, d in ((2.0, .28), (2 + u, .30)) for i, n in enumerate(a[1:])]   # les coquillages repondent dans les trous
        if fin: [poser(L, mains(.62), (o + t) * b) for t in (3, 3 + u)]; [poser(Q, conque(F(n), .7 * b, .16, .02), (o + 2) * b) for n in (60, 65, 69)]; [poser(L if i % 2 else Q, udu(100 + 18 * i, .30), (o + 2.667 + i / 3) * b) for i in range(4)]
    tasser(L, Q, .6)
morceau('m_desert', 104, 24, desert)
def crane(L, Q, b): # dans la tete d'un geant qui reve : il respire toutes les deux mesures, l'air du desert lui revient par petits bouts
    ac = [(41, 57, 60, 64, 67), (41, 57, 60, 64, 67), (38, 57, 60, 65, 69), (38, 57, 60, 64, 69), (46, 57, 62, 65, 69), (46, 57, 62, 64, 69), (43, 58, 62, 65, 69), (36, 58, 62, 65, 67), (41, 57, 60, 64, 67), (45, 55, 60, 64, 67), (46, 57, 62, 65, 69), (36, 58, 62, 64, 67)]
    air = [((1, 72), (1.667, 68), (2, 69)), ((.5, 65), (2.5, 72)), ((1, 74), (1.667, 71), (2, 72)), ((.5, 69), (3, 64)), ((1, 77), (2, 74), (2.667, 69)), ((1, 76), (2.5, 72)), ((1, 74), (1.667, 69), (2, 70)), ((.5, 67), (2.5, 72)), ((1, 79), (1.667, 76), (2, 77)), ((.5, 72), (2.5, 67)), ((1, 70), (1.667, 72), (2, 74), (3.5, 77)), ((1, 76), (2.5, 67))]
    for m in range(12):
        a = ac[m]; o = m * 4
        if m % 2 == 0: # l'air entre (3 temps), attend, sort longuement
            d = 8 * b; t = T(d); e = courbe(d, (0, 0), (.30 * d, .8), (.40 * d, .12), (.46 * d, .12), (.60 * d, 1), (.95 * d, 0), (d, 0), l=.4); c = courbe(d, (0, 300), (.32 * d, 560), (.48 * d, 480), (d, 230), l=.4); x = vapeur(c, 260) * e; poser(L, x * .16, o * b); poser(Q, np.roll(x, 500) * .13, o * b); poser(L, np.sin(onde(np.full(len(t), F(29 if m != 6 else 31)))) * e ** 1.5 * .16, o * b)
        for i, n in enumerate(a): poser(Q if i % 2 else L, voix(F(n), 5.4 * b, .13 if i else .30), (o - .7) % 48 * b)
        poser(L, osso(F(a[0] + 12), .34, 1.6), o * b); poser(L, peau(54, 1.0, .34), o * b)
        for t, n in air[m]: [poser((L, Q)[(i + (n > 70)) % 2], filtre(osso(F(n), v, 1.4), c), (o + t + i * .75) % 48 * b) for i, (v, c) in enumerate(((.62, 6000), (.27, 2400), (.14, 1500), (.07, 1000)))]; poser(Q, celesta(F(n + 12), 2.4, .06), (o + t) * b)   # chaque os sonne puis s'eloigne au fond du crane
        if m in (3, 7, 11): poser(Q, conque(F(a[2]), 3.2 * b, .13, .5), (o + .5) * b)
        if m % 4 == 1: poser(Q, ton(900, 1500, .09, 20) * .10, (o + 3.4) * b)
    tasser(L, Q, .7)
morceau('m_crane', 60, 12, crane)
def reine(L, Q, b): # valse boiteuse en re mineur : deux tours par mesure, et toutes les quatre mesures il manque un temps (une chaussette a glisse)
    ac = dict(D=(38, 57, 62, 65), S=(38, 57, 60, 66), G=(43, 58, 62, 67), A=(45, 55, 61, 64), F=(41, 57, 60, 65), C=(36, 58, 64, 67), B=(46, 58, 62, 65), E=(40, 58, 62, 67)); suit = 'DD GG AA DD DS GC FB EA FF CC GC FA DD GG AA DD'.split()
    m1 = [[(0, 69), (1, 68), (2, 69), (3, 74, 1.7), (5, 69)], [(0, 70), (1, 69), (2, 70), (3, 74, 1.7), (5, 70)], [(0, 73), (1, 70), (2, 67), (3, 64), (4, 67), (5, 70)], [(0, 69), (1, 65), (2, 64), (3, 62)]]
    air = m1 + [[(0, 69), (1, 68), (2, 69), (3, 78, 1.7), (5, 74)], [(0, 79), (1, 77), (2, 74), (3, 76), (4, 74), (5, 70)], [(0, 72), (1, 69), (2, 72), (3, 77, 1.7), (5, 74)], [(0, 76), (1, 74), (2, 70), (3, 73), (4, 76)],
        [(0, 77, 1.9), (2, 76, .9), (3, 72, 2.7)], [(0, 74, 1.9), (2, 72, .9), (3, 67, 2.7)], [(0, 70, .9), (1, 72, .9), (2, 74, .9), (3, 76, 1.9), (5, 79, .9)], [(0, 77, 2.7), (3, 73, .8), (4, 76, .8)]] + m1[:2] + [[(0, 76), (1, 73), (2, 70), (3, 67), (4, 64), (5, 61)], [(0, 62), (1, 65), (2, 69), (3, 74)]]
    o = 0
    for m in range(16):
        n6 = 5 if m % 4 == 3 else 6; tendre = 8 <= m < 12; dernier = m == 15
        for h in (0, 3):
            a = ac[suit[m][h // 3]]; court = h + 3 > n6; w = lambda q: (o + h + q + (.12 if q == 1 else 0)) * b   # le deuxieme temps traine la patte
            poser(L, pizz(F(a[0] + (0 if h == 0 or suit[m][0] != suit[m][1] or a[0] < 40 else -5)), .85, .5), w(0)); poser(L, cruche(F(a[0]), .7 * b, .26), w(0)); poser(L, peau(84, .35, .42 if h == 0 else .28), w(0))
            if not (dernier and h):
                for q in (1,) if court else (1, 2): [poser(Q if i % 2 else L, pizz(F(n), .27 if q == 1 else .20, .28), w(q + .012 * i)) for i, n in enumerate(a[1:])]; poser(Q, calebasse(.36, .06), w(q))
            for q, v, f in ((1, .34, 1500), (1.5, .20, 1800), (1.75, .20, 1800), (2, .32, 1500)) if h and not court and not tendre else ((2, .22, 1800),) if not court else (): poser(Q if f > 1600 else L, castagne(v, f), w(q))
            if tendre: poser(L, voix(F(a[1]), 3.3 * b, .15), w(0)); poser(Q, voix(F(a[2]), 3.3 * b, .15), w(0)); [poser(Q if q % 2 else L, celesta(F(a[1 + q] + 12), 1.4, .15), w(q)) for q in range(2 if court else 3)]
        for x in air[m]:
            t, n = x[:2]; d = x[2] if len(x) > 2 else .5; q = (o + t + (.12 if t % 3 == 1 else 0)) * b
            if tendre: poser(Q, roseau(F(n), d * b, .32), q); poser(L, osso(F(n + 12), .15), q)
            else:
                poser(Q, pizz(F(n), .72, .5), q); poser(L, osso(F(n + 12), .24, .5), q)
                if m >= 12 and not dernier: poser(L, roseau(F(n), max(.45, d * .9) * b, .20), q)
                elif d > 1: poser(Q, roseau(F(n), d * b, .20), q)
        if n6 == 5 and not tendre: [poser(L if i % 2 else Q, castagne(v, f), (o + 3 + s) * b) for i, (s, v, f) in enumerate(((1, .46, 1350), (1.33, .30, 1800), (1.66, .40, 1500)))]   # oups : clac-a-clac
        if m == 7 or dernier: [poser(Q if i % 2 else L, castagne(.12 + .03 * i, 1800), (o + 4 + i / 6) * b) for i in range(6)]
        o += n6
    tasser(L, Q, .45)
morceau('m_reine', 168, 23, reine)   # 3 x 6 + 5 temps, quatre fois : 92 temps
print('sons du desert ok')
