# Sons de la terre 7, les Falaises des Pteroplumes : du souffle, du duvet, une flute en os.  python outils/sons_falaises.py jeu/sons
import sys, zlib; sys.dont_write_bytecode = True
from instruments import *
def graine(nom): R.bit_generator.state = np.random.default_rng(zlib.crc32(nom.encode())).bit_generator.state   # chaque son a son propre hasard : en retoucher un ne change pas les autres
def bruitage(nom, s, gain): n = len(s); i = np.arange(n); ecrire(nom, s * np.minimum(1, i / 60) * np.minimum(1, (n - 1 - i) / 900), gain=gain)   # ni clic au debut, ni clic a la fin
def son(nom, gain, boucle=False): # @son : la fonction rend le son, qui est ecrit aussitot
    def faire(f): graine(nom); s = f(); ecrire(nom, s, gain=gain) if boucle else bruitage(nom, s, gain); return f
    return faire
souf = lambda d, c, l=.5: bande(R.normal(size=int(d * SR)), c, l)   # bruit calcule en cercle : il se repete sans couture
fondu = lambda s, n=500: s * np.minimum(1, (len(s) - 1 - np.arange(len(s))) / n)
onde = lambda f: 2 * np.pi * np.cumsum(f) / SR
peau = lambda f, d, v: fondu(tamb(f, d, v))
def rond(c): return c * round(c.sum() / SR) * SR / c.sum()   # nombre entier d'ondes : la boucle se referme
def env(d, *p, l=.03): return courbe(d, *p, l=l)

# ---------- les instruments des falaises
def os_flute(f, d, v=1.0, air=1.0): # un os creux perce de trous : presque pure, beaucoup d'air, chaque note arrive par en dessous
    t = T(d); p = onde(f * (1 - .030 * np.exp(-30 * t)) * (1 + .0065 * np.sin(2 * np.pi * 4.9 * t) * np.clip(t * 2.2 - .6, 0, 1))); e = np.minimum(1, t * 22) ** 1.3 * np.minimum(1, (d - t) * 11) * (1 - .18 * np.minimum(1, t * 2))
    return v * e * (np.sin(p) + .17 * np.sin(2 * p) + .09 * np.sin(3 * p) + .02 * np.sin(4 * p) + air * (.045 + .15 * np.exp(-24 * t)) * vapeur(np.full(len(t), f), 420) + air * .035 * vapeur(np.full(len(t), 2 * f), 800))
def corde(f, v=1.0, d=1.9): # boyau pince du bout du doigt : une petite harpe de bois
    t = T(d); s = sum(np.sin(np.pi * k * .29) / k ** 1.25 * np.sin(2 * np.pi * f * k * (1 + .00012 * k * k) * t) * np.exp(-(1.5 + 1.25 * k) * (f / 260) ** .45 * t) for k in range(1, max(2, min(12, int(8000 / f)) + 1)))
    return v * np.minimum(1, t * 700) * np.minimum(1, (d - t) * 12) * (s + .05 * souffle(d, 1100, 80))
def enfants(f, d, v=1.0, n=5): # des enfants, bouche fermee : « mmm ». Personne n'est tout a fait ensemble
    t = T(d); s = np.zeros(len(t)); a = min(.16, d * .3)
    for i in range(n):
        q = .035 * R.random(); g = f * (1 + .0045 * R.normal() + .0035 * lent(len(t), 3) - .035 * np.exp(-np.maximum(0, t - q) * 16) + .005 * np.sin(2 * np.pi * (5.0 + .7 * R.random()) * t + 6 * R.random()) * np.clip(t * 2 - .5, 0, 1)); p = onde(g) + 6 * R.random()
        s += np.clip((t - q) / a, 0, 1) ** 1.2 * (np.sin(p) + .30 * np.sin(2 * p) + .07 * np.sin(3 * p) + .035 * np.sin(4 * p))
    return v * s / n ** .7 * np.minimum(1, (d - t) / min(.22, d * .35)) * (1 + .05 * lent(len(t), 5))
def tambourin(v=1.0, f=118, cym=.5): # cadre tendu de peau, avec cinq petits coquillages dans le bord
    b = np.zeros(int(.42 * SR)); poser(b, fondu(tamb(f, .42, 1)), 0); [poser(b, .15 * cym * R.random() * np.sin(2 * np.pi * (3300 + 420 * i) * T(.10)) * np.exp(-46 * T(.10)) * np.minimum(1, T(.10) * 900), .004 + .021 * R.random()) for i in range(6)]; return v * b
def boite(f, d=2.2, v=1.0): # boite a musique dans une coquille d'oeuf : lame claire, petit corps rond
    t = T(d); return v * np.minimum(1, t * 900) * np.minimum(1, (d - t) * 10) * (np.sin(2 * np.pi * f * t) * np.exp(-2.1 * (f / 700) ** .4 * t) + .30 * np.sin(2 * np.pi * f * 2.0 * t + .4) * np.exp(-4.6 * t) + .13 * np.sin(2 * np.pi * f * 5.42 * t) * np.exp(-17 * t) + .16 * np.sin(2 * np.pi * 415 * t) * np.exp(-34 * t))
def vieux(f, d, v=1.0): # la voix du vieil Auvent qui fredonne : « mmh »
    t = T(d); n = len(t); p = onde(f * (1 - .05 * np.exp(-16 * t)) * (1 + .010 * np.sin(2 * np.pi * 4.3 * t + .5) * np.clip(t * 2 - .4, 0, 1) + .003 * lent(n, 6))); o = env(d, (0, .4), (d * .35, 1), (d, .5))
    return v * np.minimum(1, t * 12) * np.minimum(1, (d - t) * 9) * (np.sin(p) + .62 * o * np.sin(2 * p) + .34 * o * np.sin(3 * p) + .13 * o ** 2 * np.sin(4 * p) + .05 * o ** 2 * np.sin(5 * p) + .05 * vapeur(np.full(n, 420.), 300))
def pas_lourd(v=1.0, f=62): t = T(.6); return v * np.minimum(1, t * 220) * np.minimum(1, (.6 - t) * 20) * (np.sin(onde(f * (1 + .7 * np.exp(-24 * t)))) * np.exp(-6.5 * t) + .50 * np.sin(onde(f * 2.6 * (1 + .5 * np.exp(-30 * t)))) * np.exp(-14 * t) + .30 * souffle(.6, 520, 24))   # une grosse patte sur de la paille
def chuchote(f, d, v=1.0): # berceuse a peine dite : de l'air qui a la hauteur de la note, et une ombre de voix
    t = T(d); e = np.minimum(1, t / (d * .22)) * np.minimum(1, (d - t) / (d * .4)); p = onde(f * (1 - .02 * np.exp(-14 * t)) * (1 + .004 * np.sin(2 * np.pi * 4.6 * t)))
    return v * e * (.42 * np.sin(p) + .12 * np.sin(2 * p) + .20 * vapeur(np.full(len(t), 2. * f), 70) + .10 * vapeur(np.full(len(t), 3. * f), 160))

def grain_corde(d, r0, r1): # la ficelle qui glisse sur elle-meme : tout petits crans serres
    b = np.zeros(int(d * SR)); q = 0; k = T(.02)
    while q < d - .02: f = 620 + 260 * R.random(); poser(b, (np.sin(2 * np.pi * f * k) + .45 * np.sin(2 * np.pi * 2.3 * f * k)) * np.exp(-260 * k) * np.minimum(1, k * 2500) * np.sin(np.pi * min(1, (q + .01) / d)) ** .6 * (.7 + .3 * R.random()), q); q += 1 / (r0 * (r1 / r0) ** (q / d)) * (1 + .12 * R.normal())
    return b

# ---------- le vent d'Eventine
@son('ruban', .34, True)
def _(): t = T(2.0); w = np.pi * t; c = rond(610 + 130 * np.sin(w) + 45 * np.sin(3 * w + 1)); return np.tanh((.55 * vapeur(c, 330) + .30 * souf(2.0, 260, .7) + .10 * souf(2.0, 1500, .6)) * (.80 + .15 * np.sin(w - .8) + .05 * np.sin(4 * w)) * .55)
@son('ruban_monte', .42)
def _(): d = .5; c = env(d, (0, 330), (.15, 480), (.42, 1250), (d, 1400)); e = env(d, (0, 0), (.08, .45), (.33, 1), (d, 0)); return e * (.36 * vapeur(c, 200) + .10 * vapeur(c * 2, 500) + .20 * np.sin(onde(c)) * e)
@son('eventine', .42)
def _(): # pfff... hin !
    e = env(.31, (0, 0), (.03, .55), (.22, 1), (.27, .7), (.31, 0), l=.02)
    return suite([(0, peau(230, .07, .45)), (.012, e * (.15 * souf(.31, 2300, .55) + .17 * souf(.31, 950, .6))), (.325, gosier(.165, ((0, 470), (.05, 640), (.165, 720)), ((0, 380), (.165, 430)), ((0, 1700), (.165, 1900)), ((0, 0), (.03, 1), (.10, .8), (.165, 0)), pente=1.7, air=.08) * .62)], .5)
# ---------- les nuages-coussins
@son('nuage_baille', .46)
def _(): d = .8; return filtre(gosier(d, ((0, 285), (.26, 415), (.45, 390), (d, 225)), ((0, 330), (.30, 640), (.48, 600), (d, 310)), ((0, 750), (.30, 1080), (d, 720)), ((0, 0), (.13, .55), (.32, 1), (.55, .7), (d, 0)), pente=1.6, air=.26), 2300) + .10 * souf(d, 700, .8) * env(d, (0, 0), (.1, .6), (.3, .3), (.6, .9), (d, 0))
@son('nuage_part', .46)
def _(): d = .42; return suite([(.0, .16 * souf(.6, 420, .7) * env(.6, (0, 0), (.12, 1), (.6, 0))), (0, bulle(170, .14, .45, 1.8)), (.07, filtre(gosier(d, ((0, 330), (.12, 455), (.26, 470), (d, 410)), ((0, 330), (.15, 390), (d, 320)), ((0, 760), (d, 690)), ((0, 0), (.06, .9), (.22, 1), (d, 0)), pente=1.8, air=.12), 1700) * .75)], .6)
@son('pouf_mer', .55)
def _(): return suite([(0, np.sin(onde(env(.34, (0, 185), (.12, 88), (.34, 70)))) * env(.34, (0, 0), (.02, 1), (.12, .55), (.34, 0), l=.02) * .75), (0, souf(.55, 430, .8) * env(.55, (0, 0), (.035, .34), (.16, .16), (.55, 0))), (.16, np.sin(onde(env(.26, (0, 95), (.26, 175)))) * np.sin(np.pi * T(.26) / .26) ** 1.5 * .30), (.12, souf(.68, 1100, .7) * env(.68, (0, 0), (.12, .09), (.35, .05), (.68, 0)))] + [(.30 + .13 * i, bulle(330 + 90 * i, .11, .16 - .035 * i, 1.7)) for i in range(3)], .8)
# ---------- l'oeuf-ballon
@son('oeuf_gonfle', .44)
def _(): # deux bonnes joues : fuu, fuuu
    b = lambda d, a, z, v: v * env(d, (0, 0), (d * .3, 1), (d * .75, .8), (d, 0)) * (.24 * vapeur(env(d, (0, a), (d, z)), 260) + .10 * souf(d, 1500, .6) + .42 * np.sin(onde(env(d, (0, a * .5), (d, z * .5)) * (1 + .015 * np.sin(2 * np.pi * 19 * T(d))))))
    return suite([(0, b(.19, 520, 760, .75)), (.21, b(.28, 640, 1180, 1.0)), (.47, peau(320, .03, .25))], .5)
@son('oeuf_noeud', .46)
def _(): return suite([(0, grain_corde(.10, 60, 130) * .55), (.115, grain_corde(.07, 90, 170) * .65), (.185, bois(540, .30)), (.185, peau(240, .08, .35)), (.20, gosier(.20, ((0, 560), (.06, 730), (.20, 600)), ((0, 480), (.08, 620), (.20, 480)), ((0, 1000), (.20, 960)), ((0, 0), (.03, 1), (.11, .8), (.20, 0)), pente=1.6, air=.06) * .75)], .4)
@son('oeuf_pop', .52)
def _(): # pop, puis hi hi hi hi
    hi = lambda f, d, v: v * gosier(d, ((0, f * .92), (d * .3, f * 1.1), (d, f * .84)), ((0, 520), (d, 470)), ((0, 1850), (d, 1500)), ((0, 0), (d * .22, 1), (d * .55, .7), (d, 0)), pente=1.7, air=.10)
    return suite([(0, np.sin(onde(env(.07, (0, 260), (.035, 900), (.07, 760), l=.01))) * env(.07, (0, 0), (.006, 1), (.07, 0), l=.006) * .85), (0, souffle(.06, 1500, 70) * .6), (0, peau(190, .12, .35))] + [(.13 + .118 * i, hi(f, .105 if i < 3 else .19, v)) for i, (f, v) in enumerate(((640, .50), (700, .55), (760, .56), (690, .50)))], .7)
# ---------- roues, noeuds, girouette
@son('moulinet', .36, True)
def _(): # huit plumes frolent la languette : f-tic, f-toc
    s = .05 * souf(1.0, 520, .7)
    for i in range(8): q = i / 8 + (.006 if i % 2 else 0); v = (1, .72, .86, .7, .94, .74, .82, .68)[i]; f = (560, 660, 590, 690, 545, 650, 600, 680)[i]; poser(s, .13 * v * souf(.075, 1250, .6) * np.sin(np.pi * T(.075) / .075) ** 1.5, (q - .05) % 1); poser(s, bois(f, .42 * v) * np.minimum(1, T(.13) * 900), q); poser(s, peau(210 + 25 * (i % 3), .09, .20 * v), q)
    return s
@son('ting_vent', .40)
def _(): d = .4; t = T(d); return fondu(sum(a * np.sin(2 * np.pi * F(91) * r * t) * np.exp(-k * t) for r, a, k in ((1, 1, 8), (2.0, .22, 14), (2.76, .20, 22), (.5, .16, 10))) * np.minimum(1, t * 500), 5000) + .02 * souf(d, 2000, .6) * np.exp(-30 * t)
@son('cage_noeud', .52)
def _(): # il tire, il ronchonne, il lache : flup
    return suite([(0, grain_corde(.24, 34, 62) * .85), (.25, grain_corde(.17, 60, 210) * 1.0), (.02, gosier(.34, ((0, 150), (.2, 185), (.34, 230)), ((0, 280), (.34, 330)), ((0, 800), (.34, 900)), ((0, 0), (.08, .6), (.26, .9), (.34, 0)), ((0, .7), (.34, .3)), 1.6, .04) * .34), (.42, bulle(240, .15, .75, 2.6)), (.43, peau(150, .22, .6)), (.42, souf(.36, 850, .8) * env(.36, (0, 0), (.04, .20), (.14, .10), (.36, 0)))] + [(.50 + .05 * i, corde(F(n), .30 - .04 * i, .3 - .05 * i)) for i, n in enumerate((74, 79, 83, 86))], .8)
@son('girouette_kric', .46)
def _(): # kriiic... par la
    b = np.zeros(int(.7 * SR)); q = .02; k = T(.05); rs = [(520, 1, 95), (930, .7, 130), (1480, .42, 180), (2350, .16, 260)]
    while q < .47: x = (q - .02) / .45; e = np.sin(np.pi * min(1, x * .94 + .06)) ** .7; w = .92 + .30 * x; poser(b, sum(a * np.sin(2 * np.pi * f * w * k) * np.exp(-z * k) for f, a, z in rs) * np.minimum(1, k * 1800) * e * (.75 + .25 * R.random()), q); q += (1 + .05 * R.normal()) / (48 + 92 * x ** 1.4 + 14 * np.sin(9 * x))
    return .72 * b + suite([(.50, bois(430, .55)), (.50, peau(135, .19, .5)), (.60, bois(520, .25))], .7)
# ---------- le Grand Vent se delie : tout un pays inspire, attend, et chante
@son('vent_libre', .80)
def _():
    a = 1.55; c = env(a, (0, 240), (.6, 380), (1.3, 980), (a, 1250), l=.2); e = env(a, (0, 0), (.5, .28), (1.25, 1), (a, 0), l=.08); d = 2.25; q = 1.72; air = env(d, (0, 0), (.12, 1), (.7, .45), (d, 0), l=.1)
    return suite([(0, e * (.26 * vapeur(c, 240) + .11 * vapeur(c * 1.9, 500) + .10 * souf(a, 200, .6))), (0, e ** 2 * .16 * np.sin(onde(env(a, (0, F(43)), (a, F(55)), l=.2)))), (q, pas_lourd(.75, 58)), (q, air * (.20 * souf(d, 520, .8) + .07 * souf(d, 1700, .7)))]
        + [(q + .035 * i, voix(F(n), d - .035 * i, .44 if n < 74 else .32)) for i, n in enumerate((55, 62, 67, 71, 74))] + [(q + .05, enfants(F(n), d - .1, .20)) for n in (74, 79)] + [(q + .06 * i, corde(F(n), .42 - .02 * i, 1.6)) for i, n in enumerate((55, 62, 67, 71, 74, 79, 83, 86))]
        + [(q + .55, os_flute(F(86), .28, .20)), (q + .80, os_flute(F(91), 1.2, .22))], 4.0)
# ---------- les petits
@son('oisillon', .31)
def _(): # cui !
    c = lambda d, *p: np.sin(onde(env(d, *p, l=.016))); t = T(.23); u = T(.06); e = env(.23, (0, 0), (.03, 1), (.12, .75), (.23, 0), l=.02); p = onde(env(.23, (0, 1250), (.05, 2350), (.11, 2650), (.23, 1950), l=.03))
    return suite([(0, c(.06, (0, 1500), (.06, 1950)) * np.sin(np.pi * u / .06) * .35), (.085, e * (np.sin(p) + .16 * np.sin(2 * p)) * (1 + .16 * np.sin(2 * np.pi * 34 * t)))], .4)
@son('ebouriffe_atchoum', .46)
def _(): # a... tchou !
    return suite([(0, gosier(.15, ((0, 400), (.15, 560)), ((0, 650), (.15, 760)), ((0, 1250), (.15, 1500)), ((0, 0), (.09, .6), (.14, .45), (.15, 0)), pente=1.6, air=.25) * .42), (.185, souf(.09, 2500, .5) * env(.09, (0, 0), (.012, .34), (.05, .22), (.09, 0), l=.01)), (.185, peau(200, .14, .55)), (.225, gosier(.17, ((0, 620), (.05, 540), (.17, 300)), ((0, 350), (.17, 320)), ((0, 950), (.17, 760)), ((0, 0), (.02, 1), (.09, .6), (.17, 0)), pente=1.4, air=.18) * .62), (.24, .13 * souf(.26, 800, .8) * env(.26, (0, 0), (.05, 1), (.26, 0)))], .5)
# ---------- Auvent, le vieux ptero : gorge de grand-pere, becs et ailes
@son('auvent_compte', .56)
def _(): # hmm. mm-mm... hmmm. (il compte, et il perd le fil)
    m = lambda f, d, v, h=1.0: v * gosier(d, ((0, f * .92), (d * .3, f * 1.06), (d, f * .84 * h)), ((0, 250), (d * .45, 330), (d, 240)), ((0, 640), (d * .45, 820), (d, 640)), ((0, 0), (d * .2, 1), (d * .6, .8), (d, 0)), ((0, .55), (d, .35)), 1.25, .05)
    return suite([(0, m(122, .24, .85)), (.29, m(134, .15, .62)), (.46, m(128, .17, .68)), (.70, m(112, .48, .9, .94)), (1.02, .05 * souf(.18, 700, .7) * np.sin(np.pi * T(.18) / .18))], 1.2)
@son('auvent_inspire', .52)
def _(): d = 1.4; e = env(d, (0, 0), (.25, .35), (1.1, 1), (1.3, .7), (d, 0), l=.08); c = env(d, (0, 260), (1.1, 720), (d, 800), l=.1); return e * (.34 * vapeur(c, 190) + .14 * vapeur(c * 2.1, 420) + .22 * souf(d, 170, .5)) * (1 + .10 * np.sin(onde(env(d, (0, 13), (d, 22))))) + .20 * e ** 2 * np.sin(onde(env(d, (0, 78), (d, 128)))) + suite([(1.28, .16 * gosier(.11, ((0, 165), (.11, 190)), ((0, 300), (.11, 330)), ((0, 750), (.11, 780)), ((0, 0), (.04, 1), (.11, 0))))], d)
@son('auvent_souffle', .60)
def _(): # un tres long « fouuu », avec le petit sifflet du bec ebreche
    d = 2.6; t = T(d); e = env(d, (0, 0), (.16, 1), (1.5, .85), (2.1, .45), (d, 0), l=.08); f = 760 + 38 * np.sin(2 * np.pi * 3.1 * t) + 30 * lent(len(t), 2)
    return e * ((.34 * souf(d, 340, .7) + .20 * vapeur(env(d, (0, 640), (.4, 820), (1.8, 700), (d, 430), l=.2), 300) + .07 * souf(d, 1700, .6)) * (1 + .13 * lent(len(t), 5)) + .13 * np.sin(onde(env(d, (0, 105), (.3, 118), (d, 82), l=.1)))) + .055 * np.sin(onde(f)) * env(d, (0, 0), (.4, 0), (.8, 1), (1.7, .7), (2.3, 0), l=.1)
@son('auvent_plonge', .66)
def _(): # il se jette, l'air file ; l'aile s'ouvre dessous : floup, et tout remonte
    d = .98; c = env(d, (0, 1050), (.25, 900), (.8, 380), (d, 300), l=.08); e = env(d, (0, 0), (.12, .30), (.72, 1), (.9, .55), (d, 0), l=.06); u = .62; g = env(u, (0, 330), (u, 700), l=.08)
    return suite([(0, e * (.32 * vapeur(c, 230) + .12 * vapeur(c * 2, 500) + .10 * souf(d, 220, .6))), (0, e * .14 * np.sin(onde(c * .25))), (.88, pas_lourd(1.0, 70)), (.88, .42 * souf(.30, 420, .9) * env(.30, (0, 0), (.03, 1), (.30, 0))), (.88, env(u, (0, 0), (.10, .75), (.3, .5), (u, 0)) * (.26 * vapeur(g, 200) + .07 * souf(u, 1500, .7)))] + [(1.00 + .065 * i, corde(F(n), .20, .5 - .065 * i)) for i, n in enumerate((67, 71, 74, 79))], 1.5)
@son('auvent_content', .58)
def _(): # ho ho ho, rrrou, et le bec qui claque doucement
    ho = lambda f, d, v: v * gosier(d, ((0, f * 1.08), (d * .3, f * 1.15), (d, f * .86)), ((0, 380), (d * .4, 500), (d, 380)), ((0, 780), (d, 740)), ((0, 0), (d * .22, 1), (d * .5, .7), (d, 0)), ((0, .2), (d, .35)), 1.3, .10); r = .56
    return suite([(0, ho(138, .20, .72)), (.215, ho(150, .19, .78)), (.42, ho(142, .24, .72)), (.75, .85 * gosier(r, ((0, 132), (.2, 178), (.38, 188), (r, 152)), ((0, 290), (.25, 420), (r, 300)), ((0, 720), (.25, 880), (r, 700)), ((0, 0), (.10, .8), (.32, 1), (r, 0)), ((0, .95), (.3, .75), (r, .4)), 1.35, .05)), (1.24, bois(480, .22)), (1.34, bois(430, .26)), (1.24, .05 * souf(.24, 700, .7) * np.sin(np.pi * T(.24) / .24))], 1.5)
# ---------- cailloux et boites
@son('galet_boude', .52)
def _(): return suite([(0, bois(250, .30)), (0, peau(105, .2, .45)), (.03, gosier(.36, ((0, 168), (.10, 176), (.36, 118)), ((0, 260), (.36, 240)), ((0, 640), (.36, 560)), ((0, 0), (.05, 1), (.22, .8), (.36, 0)), ((0, .25), (.36, .6)), 1.3, .04) * .8), (.37, .22 * souf(.20, 900, .8) * env(.20, (0, 0), (.025, 1), (.20, 0), l=.02))], .6)   # hmmmpf
@son('galet_oh', .50)
def _(): return suite([(0, bois(330, .28)), (.03, gosier(.34, ((0, 215), (.10, 345), (.20, 360), (.34, 300)), ((0, 380), (.12, 520), (.34, 400)), ((0, 820), (.34, 780)), ((0, 0), (.05, 1), (.2, .8), (.34, 0)), pente=1.4, air=.05) * .85)], .4)
@son('miam_boite', .54)   # « miam » existe deja (le piment du volcan) : celui-ci porte un autre nom pour ne pas l'ecraser
def _(): return suite([(0, bois(360, .40)), (0, peau(130, .16, .6)), (.05, gosier(.30, ((0, 235), (.10, 300), (.30, 205)), ((0, 260), (.12, 720), (.30, 250)), ((0, 1900), (.10, 1500), (.30, 780)), ((0, 0), (.05, .7), (.13, 1), (.23, .65), (.30, 0)), pente=1.4, air=.04) * .75), (.36, bulle(230, .12, .40, 1.9)), (.38, .06 * souf(.10, 1800, .6) * np.sin(np.pi * T(.10) / .10))], .5)
@son('grand_vent', .46, True)
def _(): t = T(2.0); w = np.pi * t; e = .72 + .22 * np.sin(w) + .06 * np.sin(3 * w + 1); return np.tanh(e * (.42 * souf(2.0, 190, .7) + .42 * vapeur(rond(430 + 110 * np.sin(w - .5) + 30 * np.sin(4 * w)), 230) + .14 * vapeur(rond(980 + 240 * np.sin(w - .5)), 380) + .06 * souf(2.0, 2000, .6)) * .7)

# ---------- musiques. t est compte en croches ; une croche dure c secondes
def salle(L, Q, d, g, haut=5200): # le grand air autour : un echo de nuages, calcule en cercle pour que la boucle se referme
    n = len(L); t = T(d); r = []
    for x in (L * .75 + Q * .45, Q * .75 + L * .45): h = filtre(R.normal(size=len(t)), haut) * np.exp(-6.9 * t / d) * np.minimum(1, np.maximum(0, t - .018) * 40); r.append(np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(h / np.sqrt((h ** 2).sum()), n), n))
    L += g * r[0]; Q += g * r[1]
def musique(nom, croches, c, eff, air, f): # eff : niveau efficace voulu en dB, pour que la terre ne sonne ni plus fort ni moins fort que ses voisines
    graine(nom); L = np.zeros(int(round(croches * c * SR))); Q = L.copy(); f(L, Q, c); salle(L, Q, *air); s = np.stack([L, Q], 1); s -= s.mean(0); L, Q = s[:, 0].copy(), s[:, 1].copy()
    for _ in range(12):
        x = np.stack([L, Q], 1); x *= 10 ** (eff / 20) / np.sqrt((x ** 2).mean())
        if np.abs(x).max() <= .66: break
        tasser(L, Q, .88)
    ecrire(nom, x, True, np.abs(x).max())
CHANT = [[(0, 74, 2), (2, 76, 1), (3, 79, 3)], [(0, 83, 5)], [(0, 81, 2), (2, 79, 1), (3, 76, 3)], [(0, 79, 5)], [(0, 74, 2), (2, 76, 1), (3, 79, 2), (5, 81, 1)], [(0, 86, 5)], [(0, 84, 2), (2, 83, 1), (3, 79, 3)], [(0, 81, 5)],
         [(0, 83, 2), (2, 84, 1), (3, 86, 3)], [(0, 88, 2), (2, 86, 1), (3, 83, 3)], [(0, 84, 2), (2, 83, 1), (3, 79, 3)], [(0, 81, 2), (2, 79, 1), (3, 74, 3)], [(0, 76, 2), (2, 79, 1), (3, 84, 3)], [(0, 83, 2), (2, 79, 1), (3, 76, 3)], [(0, 79, 2), (2, 81, 1), (3, 83, 2), (5, 84, 1)], [(0, 86, 3), (3, 81, 2)],
         [(0, 74, 2), (2, 76, 1), (3, 79, 3)], [(0, 83, 5)], [(0, 81, 2), (2, 79, 1), (3, 76, 3)], [(0, 79, 3), (3, 84, 3)], [(0, 83, 2), (2, 86, 1), (3, 91, 3)], [(0, 88, 2), (2, 86, 1), (3, 84, 3)], [(0, 83, 2), (2, 79, 1), (3, 81, 3)], [(0, 79, 5)]]
AC = dict(G=(43, 59, 62, 67), C=(48, 60, 64, 67), E=(40, 59, 64, 67), D=(50, 57, 62, 66), A=(45, 60, 64, 69), B=(47, 59, 62, 66))
SUITE = 'GCECGDCD' 'EBCGAECD' 'GCECGCDG'
def dessous(n, k): return max(x for x in range(n - 9, n - 2) if x % 12 in {y % 12 for y in AC[k]})   # la deuxieme voix : la note de l'accord juste en dessous
def falaises(L, Q, c): # le pays retient son souffle : la flute commence, s'arrete, ecoute
    dit = {0: 3, 1: 1, 4: 4, 5: 1, 8: 3, 9: 1, 12: 3, 13: 1, 16: 3, 17: 1, 20: 1, 21: 3, 23: 1}   # mesure : combien de notes elle a la force de jouer
    for m in range(24):
        o = m * 6; a = AC[SUITE[m]]
        for x in CHANT[m][:dit.get(m, 0)]: poser(L, os_flute(F(x[1]), (x[2] + (.4 if x[0] >= 3 or x[2] > 3 else -.05)) * c, .40, 1.2), (o + x[0]) * c); poser(Q, os_flute(F(x[1]), (x[2] + (.4 if x[0] >= 3 or x[2] > 3 else -.05)) * c, .27, 1.2), (o + x[0]) * c + .011)
        if m % 2 == 0 or m in (7, 15, 23): poser(L, corde(F(a[0]), .80, 2.6), o * c)
        if m in dit:
            if CHANT[m][0][2] > 3: [poser((L, Q)[i % 2], corde(F(n), .55, 2.2), (o + 2 + i) * c) for i, n in enumerate(a[1:])]   # la harpe repond pendant la note tenue
            else: poser(Q, corde(F(a[2]), .45, 2.0), (o + 3) * c)
        elif m in (2, 10, 18): [poser(Q, corde(F(x[1] - 12), .60, 1.8), (o + x[0]) * c) for x in CHANT[m]]   # les cordes finissent la phrase a sa place, tout bas
        elif m in (7, 15, 22): poser(Q, corde(F(a[1] + 12), .44, 2.0), (o + 3) * c)
        if m in (3, 11, 19): d = 9 * c; e = np.sin(np.pi * T(d) / d) ** 2; x = vapeur(env(d, (0, 420), (d * .5, 640), (d, 380), l=.3), 260) * e; poser(L, x * .035, (o - 1) * c); poser(Q, np.roll(x, 700) * .05, (o - 1) * c)
def envol(L, Q, c): # les trois vents sont revenus : meme chant, mais tout le monde respire
    for m in range(24):
        o = m * 6; k = SUITE[m]; a = AC[k]; haut = m >= 16; milieu = 8 <= m < 16; h = [a[1], a[2], a[3], a[1] + 12, a[3], a[2]]
        poser(L, corde(F(a[0]), .74, 1.5), o * c); poser(L, corde(F(a[0] + (7 if a[0] + 7 < 56 else -5)), .46, 1.0), (o + 3) * c); poser(Q, corde(F(a[0] + 12), .26, 1.2), o * c)
        for i, n in enumerate(h): poser(Q if i % 2 else L, corde(F(n + 12 * (i == 3 and haut)), .34 if i % 3 == 0 else .25, 1.0), (o + i + .02 * (i % 3 == 1)) * c)
        for q, v, f in ((0, .80, 112), (2, .44, 172), (3, .62, 132), (5, .50, 172)): poser(L if q % 2 else Q, tambourin(v, f, .8 if q in (2, 5) else .5), (o + q) * c); poser(Q if q % 2 else L, tambourin(v * .6, f, .3), (o + q) * c)
        if m % 8 == 7: [poser(Q, tambourin(.16 + .06 * i, 150, .9), (o + 3 + i * .5) * c) for i in range(6)]
        for x in CHANT[m]:
            q, n, d = x; d = (d + (.35 if q >= 3 or d > 3 else -.06)) * c; b = dessous(n, k); poser(L, os_flute(F(n), d, .40), (o + q) * c); poser(Q, os_flute(F(n), d, .20), (o + q) * c + .010)
            if not milieu or q >= 3: poser(Q, os_flute(F(b), d, .25), (o + q) * c + .006); poser(L, os_flute(F(b), d, .09), (o + q) * c + .013)
            if haut: poser(L, enfants(F(n - 12), d, .34), (o + q) * c); poser(Q, enfants(F(n - 12), d, .37), (o + q) * c)
        if milieu and len(CHANT[m]) > 1 and m % 2: [poser(Q, os_flute(F(n), .9 * c, .15), (o + 4 + i) * c) for i, n in enumerate((dessous(CHANT[m][-1][1], k), CHANT[m][-1][1]))]   # la deuxieme flute rattrape la premiere
        if not haut: [poser((L, Q)[i % 2], enfants(F(n), 6.3 * c, .26 if m < 8 else .32), (o - .15) % 144 * c) for i, n in enumerate(a[1:])]
        else: poser(L, enfants(F(a[1]), 6.3 * c, .20), (o - .15) * c); poser(Q, enfants(F(a[2]), 6.3 * c, .20), (o - .15) * c)
C1 = .625 / 3   # 6/8, 96 a la noire pointee
musique('m_falaises', 144, C1, -20.6, (2.6, .50), falaises)
musique('m_falaises_fin', 144, C1, -19.2, (1.8, .26), envol)
def nid(L, Q, c): # le meme chant remonte a l'envers dans sa boite, deux fois huit mesures
    for bloc, deb in enumerate((16, 0)):
        l = [(6 * (m - deb) + q, n, m) for m in range(deb, deb + 8) for q, n, d in CHANT[m]]; fin = [x[0] for x in l[1:]] + [48]
        for (q, n, m), z in zip(l, fin): t = bloc * 48 + 48 - z; h = .012 * R.normal(); poser(L, boite(F(n), 2.6, .50), (t + .05 + h) * c); poser(Q, boite(F(n), 2.6, .34), (t + .05 + h) * c + .012); poser(Q, boite(F(n + 12), 1.4, .07), (t + .05 + h) * c)
        for i in range(8):
            a = AC[SUITE[deb + 7 - i]]; o = bloc * 48 + i * 6
            poser(L, boite(F(a[0] + 12), 3.0, .40), o * c); [poser(Q if j % 2 else L, boite(F(a[1 + (2 - j)] + (0 if i % 2 else 12)), 2.0, .15), (o + 2 + 2 * j) * c) for j in range(2 if i % 4 == 3 else 1 + i % 2)]
            if i % 2 == 0: d = 13 * c; [poser((L, Q)[j], enfants(F(n), d, .085, 3), (o - .5) % 96 * c) for j, n in enumerate((a[1], a[3]))]
    for i in range(96): poser(Q if i % 2 else L, bois(1150 + 130 * (i % 3), .012 + .006 * (i % 6 == 0)), i * c)   # le petit peigne qui tourne
musique('m_nid', 96, .4, -20.4, (2.4, .42), nid)
def auvent(L, Q, c): # sept croches par mesure : grand pas, puis la patte qui traine
    ac = dict(E=(40, 55, 59, 64), C=(36, 55, 60, 64), G=(43, 55, 59, 62), A=(45, 57, 60, 64), F=(42, 57, 60, 64), B=(47, 57, 63, 66), D=(38, 57, 62, 66)); s = 'EECGAEFB' 'EDCGACBE'
    air = [[(0, 59, 2), (2, 62, 1), (3, 64, 4)], [(0, 67, 6)], [(0, 66, 2), (2, 64, 1), (3, 60, 4)], [(0, 62, 6)], [(0, 60, 2), (2, 64, 1), (3, 69, 4)], [(0, 67, 2), (2, 64, 1), (3, 59, 4)], [(0, 60, 2), (2, 64, 1), (3, 66, 4)], [(0, 63, 6)],
           [(0, 64, 2), (2, 67, 1), (3, 71, 4)], [(0, 69, 2), (2, 66, 1), (3, 62, 4)], [(0, 67, 2), (2, 64, 1), (3, 60, 4)], [(0, 62, 3), (3, 67, 4)], [(0, 72, 2), (2, 71, 1), (3, 69, 4)], [(0, 67, 2), (2, 66, 1), (3, 64, 4)], [(0, 64, 3), (3, 63, 4)], [(0, 64, 5)]]
    for m in range(16):
        o = m * 7; a = ac[s[m]]; b = a[0]; doux = 8 <= m < 12
        poser(L, pas_lourd(.95, 58), o * c); poser(L, pas_lourd(.50, 72), (o + 4.12) * c); poser(Q, pas_lourd(.55, 58), o * c); poser(Q, .19 * souf(.42, 620, .7) * np.sin(np.pi * T(.42) / .42) ** 1.5, (o + 5) * c)   # boum... boum, et ca frotte
        poser(L, vieux(F(b), 3.4 * c, .40), o * c); poser(L, vieux(F(b + (7 if b < 43 else -5)), 1.7 * c, .27), (o + 4.12) * c); poser(Q, corde(F(b + 12), .30, 1.4), o * c)
        for q, v in ((2, .30), (3, .22), (6, .26)): [poser(Q if i % 2 else L, corde(F(n), v, 1.0), (o + q + .05 * i) * c) for i, n in enumerate(a[1:])]
        for q, n, d in air[m]: d *= c * .97; poser(Q, vieux(F(n), d, .50 if not doux else .28), (o + q) * c); poser(L, vieux(F(n), d, .32 if not doux else .20), (o + q) * c + .012); poser(L, os_flute(F(n + 12), d, .15 if not doux else .34), (o + q) * c + .02)
        if doux: [poser((L, Q)[i % 2], voix(F(n), 7.4 * c, .20), (o - .2) * c) for i, n in enumerate(a[1:3])]
        if m in (3, 7, 15): [poser(Q, bois(f, .20), (o + q) * c) for q, f in ((5.5, 420), (6, 470))]   # le bec ebreche
    tasser(L, Q, .7)
musique('m_auvent', 112, .25, -19.0, (1.9, .28), auvent)
def calme(L, Q, c): # la berceuse se perd, il ne reste qu'une note : un re, qui respire
    berce = [[(0, 74, 2), (2, 76, 1), (3, 79, 3)], [(0, 83, 5)], [(0, 81, 2), (2, 79, 1), (3, 76, 3)], [(0, 79, 5)], [(0, 74, 3), (3, 76, 3)], [(0, 74, 6)]]
    for m, l in enumerate(berce):
        a = AC['GCECCG'[m]]; o = m * 6; v = 1 - .09 * m
        for q, n, d in l: d = (d + .5) * c; poser(L, chuchote(F(n - 12), d, .62 * v), (o + q) * c); poser(Q, chuchote(F(n - 12), d, .62 * v), (o + q) * c + .02); poser(Q, boite(F(n), 2.4, .10 * v), (o + q) * c)
        poser(L, corde(F(a[0]), .30 * v, 2.8), o * c); poser(Q, corde(F(a[2]), .17 * v, 2.4), (o + 3) * c)
    d = 47 * c; e = env(d, (0, 0), (5 * c, .45), (12 * c, 1), (20 * c, .74), (29 * c, 1), (34 * c, .70), (39 * c, .92), (d, 0), l=1.2)
    for b, x in ((L, .0), (Q, .5)): t = T(d); p = onde(F(62) * (1 + .0008 * np.sin(2 * np.pi * .31 * t + x) + .0003 * lent(len(t), 2))); poser(b, e * (.30 * np.sin(p + x) + .16 * np.sin(2 * p) * (.7 + .3 * np.sin(2 * np.pi * .17 * t + x)) + .05 * np.sin(3 * p) + .035 * vapeur(np.full(len(t), F(74)), 60)), 26 * c)
    for q, n in ((44, 86), (54, 81), (64, 86)): poser(Q if q == 54 else L, boite(F(n), 2.6, .055), q * c)   # une plume de craie qui se pose
musique('m_auvent_calme', 72, .37, -21.0, (3.0, .50), calme)
print('sons des falaises ok')
