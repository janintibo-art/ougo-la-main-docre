# Balades, reveries et ambiances : ce qu'on entend entre deux passages du theme d'une terre. Tout est calcule, aucun enregistrement.
# python sons_balades.py <nom|tout> <dossier>   -> m_<terre>_b.wav (balade), m_<terre>_c.wav (reverie), a_<terre>.wav (ambiance, en boucle)
import sys, ast, zlib, os; sys.dont_write_bytecode = True
from instruments import *
ici = os.path.dirname(os.path.abspath(__file__))
def emprunter(f, noms): # les instruments des autres ateliers, sans refabriquer leurs sons
    for n in ast.parse(open(f'{ici}/{f}', encoding='utf-8').read()).body:
        if (isinstance(n, ast.FunctionDef) and n.name in noms) or (isinstance(n, ast.Assign) and getattr(n.targets[0], 'id', '') in noms): exec(compile(ast.Module([n], []), f, 'exec'), globals())
emprunter('sons_falaises.py', ('onde', 'souf', 'fondu', 'peau', 'os_flute', 'corde', 'enfants', 'tambourin', 'boite'))
emprunter('sons_desert.py', ('osso', 'roseau', 'mains', 'cruche', 'castagne')); emprunter('sons_archipel.py', ('chant',))
def graine(nom): R.bit_generator.state = np.random.default_rng(zlib.crc32(nom.encode())).bit_generator.state
# ------------------------------------------------------------ les notes
MODES = dict(majeur=(0, 2, 4, 5, 7, 9, 11), mineur=(0, 2, 3, 5, 7, 8, 10), dorien=(0, 2, 3, 5, 7, 9, 10), lydien=(0, 2, 4, 6, 7, 9, 11), mixo=(0, 2, 4, 5, 7, 9, 10))
class Gamme:
    def __init__(s, t, m): s.t, s.m = t, MODES[m]
    def n(s, i): return s.t + 12 * (i // 7) + s.m[i % 7]                     # le i-eme degre
    def accord(s, d): return [d, d + 2, d + 4]
def proche(i, d): return min((d + k + 7 * o for k in (0, 2, 4) for o in range(-2, 5)), key=lambda x: (abs(x - i), x))   # la note de l'accord la plus voisine
RYTHMES = {4: [(1.5, .5, 1, 1), (1, 1, 2), (1, .5, .5, 2), (.5, .5, 1, 1, 1), (2, 1, 1), (1.5, .5, 2), (1, 1, 1, .5, .5)], 3: [(2, 1), (1, 1, 1), (1.5, .5, 1), (1, .5, .5, 1), (.5, .5, 2)]}
def air(suite, bt, bas, lent_=False): # une phrase par quatre mesures : une idee, sa reponse, un elan, et elle se pose
    r1, r2 = RYTHMES[bt][R.integers(len(RYTHMES[bt]))], RYTHMES[bt][R.integers(len(RYTHMES[bt]))]
    c1 = [int(x) for x in R.integers(-1, 3, len(r1))]; c2 = [int(x) for x in R.integers(-2, 2, len(r2))]; notes = []; i = bas + 4
    for m, d in enumerate(suite):
        p = m % 4; fin = p == 3; t = 0.0; r, c = (r1, c1) if p in (0, 1) else (r2, c2)
        if fin: r, c = ((bt - 1, 1) if (m // 4) % 2 == 0 else (bt,)), (0, 1)
        if lent_: r = (bt,) if p % 2 else (bt - 1, 1); c = (0, 1)
        but = bas + (4 if p == 0 else 5 if p == 1 else 8 if p == 2 else 2 if (m // 4) % 2 else 4) ; i = proche((i + but) // 2, d)
        for k, (l, e) in enumerate(zip(r, c)):
            if k: i = i + (e if e else 1); i = proche(i, d) if float(t).is_integer() and int(t) % 2 == 0 else i
            i = min(max(i, bas), bas + 11); notes.append((m * bt + t, i, l)); t += l
    return notes
memo = {}
def jouer(f, n, d, v): # la meme note deux fois : on ne la calcule qu'une
    k = (f, n, round(d, 3), round(v, 3))
    if k not in memo: memo[k] = JEU[f](F(n), d, v)
    return memo[k]
JEU = dict(flute=lambda f, d, v: flute(f, max(d, .25), v), flutiau=lambda f, d, v: flutiau(f, max(d, .25), v), kalimba=lambda f, d, v: kalimba(f, 1.8, v * 1.5), marimba=lambda f, d, v: marimba(f, v * 1.5, 1.1), celesta=lambda f, d, v: celesta(f, 2.0, v * 1.1),
    boite=lambda f, d, v: boite(f, 2.2, v), corde=lambda f, d, v: corde(f, v * 1.3, 1.9), osso=lambda f, d, v: osso(f, v * 1.5, .7), roseau=lambda f, d, v: roseau(f, max(d, .25), v), os_flute=lambda f, d, v: os_flute(f, max(d, .3), v * 1.2), enfants=lambda f, d, v: enfants(f, max(d, .6), v * 1.1),
    pizz=lambda f, d, v: pizz(f, v * 1.5, .7), voix=lambda f, d, v: voix(f, max(d, .6), v), cloche=lambda f, d, v: cloche(f, 2.6, v * .7), chant=lambda f, d, v: chant(max(d, 1.0), ((0, f * .94), (.25 * max(d, 1.0), f), (max(d, 1.0), f * .97)), v))
# ------------------------------------------------------------ les terres : tonique, mode, suites d'accords (degres), temps par mesure, vitesses, deux voix, un arpege, une percussion
LIEUX = dict(
    vallee=(60, 'majeur', (0, 3, 5, 4, 0, 5, 3, 4), (5, 3, 0, 4, 5, 3, 1, 4), 4, 92, 64, ('flute', 'kalimba'), 'pizz', 'bois'), marais=(57, 'mineur', (0, 5, 2, 6, 0, 3, 5, 4), (5, 6, 0, 0, 3, 5, 6, 0), 3, 104, 76, ('kalimba', 'flute'), 'marimba', 'peau'),
    foret=(64, 'dorien', (0, 3, 2, 6, 0, 3, 6, 0), (2, 6, 3, 0, 2, 6, 1, 4), 4, 96, 66, ('marimba', 'flutiau'), 'corde', 'bois'), toundra=(62, 'lydien', (0, 1, 5, 0, 0, 1, 4, 0), (5, 1, 0, 4, 5, 1, 2, 0), 4, 84, 58, ('boite', 'os_flute'), 'celesta', 'grelot'),
    volcan=(55, 'mixo', (0, 6, 3, 0, 0, 6, 3, 4), (3, 0, 6, 4, 3, 0, 1, 4), 4, 100, 68, ('marimba', 'roseau'), 'pizz', 'graines'), desert=(65, 'majeur', (0, 3, 1, 4, 0, 5, 1, 4), (5, 2, 3, 0, 5, 2, 1, 4), 4, 88, 62, ('roseau', 'osso'), 'corde', 'mains'),
    falaises=(67, 'majeur', (0, 3, 5, 4, 0, 1, 3, 4), (5, 2, 3, 0, 1, 5, 3, 4), 3, 112, 80, ('os_flute', 'boite'), 'corde', 'cadre'), archipel=(60, 'majeur', (0, 4, 5, 3, 0, 4, 3, 4), (3, 0, 5, 1, 3, 0, 1, 4), 4, 90, 60, ('marimba', 'flutiau'), 'kalimba', 'jarre'),
    plateau=(62, 'dorien', (0, 6, 3, 0, 0, 2, 6, 0), (2, 6, 0, 3, 2, 6, 3, 4), 4, 72, 54, ('flutiau', 'kalimba'), 'marimba', 'peau'), coeur=(60, 'majeur', (0, 5, 3, 4, 0, 2, 3, 4), (5, 2, 3, 0, 5, 1, 3, 4), 4, 80, 58, ('boite', 'flute'), 'celesta', 'plume'),
    # les grottes : une reverie seulement
    grotte=(57, 'mineur', (), (0, 6, 5, 4, 0, 3, 5, 4), 4, 0, 62, ('kalimba', 'flute'), 'celesta', ''), ventre=(52, 'mineur', (), (0, 5, 3, 6, 0, 2, 5, 4), 4, 0, 58, ('chant', 'kalimba'), 'marimba', ''), arbremere=(52, 'dorien', (), (0, 3, 6, 0, 2, 3, 6, 0), 4, 0, 60, ('flutiau', 'voix'), 'marimba', ''),
    glacier=(57, 'mineur', (), (0, 5, 2, 4, 0, 3, 5, 4), 3, 0, 70, ('boite', 'voix'), 'celesta', ''), panier=(51, 'majeur', (), (0, 5, 3, 1, 0, 2, 3, 4), 4, 0, 58, ('marimba', 'roseau'), 'kalimba', ''), crane=(53, 'majeur', (), (0, 5, 3, 1, 0, 2, 3, 4), 4, 0, 56, ('osso', 'roseau'), 'corde', ''),
    nid=(55, 'majeur', (), (0, 3, 5, 4, 1, 5, 3, 4), 3, 0, 72, ('boite', 'enfants'), 'corde', ''), nacre=(57, 'mineur', (), (0, 5, 2, 6, 0, 5, 3, 4), 4, 0, 56, ('chant', 'celesta'), 'kalimba', ''), tonnerre=(50, 'mineur', (), (0, 5, 3, 4, 0, 2, 5, 4), 4, 0, 58, ('kalimba', 'voix'), 'marimba', ''),
    page=(57, 'mineur', (), (0, 5, 3, 4, 0, 2, 5, 4), 4, 0, 54, ('boite', 'flute'), 'celesta', ''))
# les airs des balades, composes un par un : degre[:duree], une mesure entre deux barres (0 = la tonique de LIEUX, 7 = une octave plus haut)
AIRS = dict(
    vallee=('9 11:.5 9:.5 8 7|10 12:1.5 11:.5 10|9 7 5:2|8 9:.5 8:.5 6:2|9 11:.5 9:.5 8 7|9:1.5 12:.5 11 9|10:1.5 9:.5 8 7|8:3 4', '12:2 11 9|10 9:.5 10:.5 12:2|11:1.5 9:.5 7:2|8 9 8:2|12:2 13 14|12:1.5 10:.5 12 10|8 10 12 10|11:3 8'),
    marais=('11 12:.5 11:.5 9|12:2 9|11 9 13|10:2 8|7 9 11|14:1.5 13:.5 12|12 11 9|8:3', '14:2 12|13:1.5 12:.5 10|11 9 7|11:3|12:1.5 11:.5 10|9 12 14|13 10 8|7:3'),
    foret=('4:.5 4:.5 7 6:.5 4:.5 2|5:1.5 4:.5 3 5|6 4 2:.5 4:.5 6|8:3 6|7:.5 7:.5 9 8:.5 7:.5 4|5:1.5 7:.5 10:2|8 6 3:.5 6:.5 8|7:4', '9:1.5 8:.5 6 4|8:1.5 6:.5 3:2|5 7 10 9:.5 7:.5|7:3 4|9:1.5 8:.5 6 9|10:2 8 6|5 8 10 8|11:2 8 6'),
    toundra=('4:1.5 7:.5 9:2|10:1.5 9:.5 8:2|9 7 5 7|4:3 4|4:1.5 7:.5 11:2|12 10 8:2|8 9:.5 8:.5 6 4|7:4', '12:3 11|10:3 8|11 9 7 9|8:3 8|12:2 14 12|10:1.5 11:.5 12:2|13 11 9 6|7:4'),
    volcan=('11:.5 12:.5 11 9:.5 11:1.5|10:.5 11:.5 13 10:2|12:.5 14:.5 12 10:.5 12:1.5|11:2.5 9:.5 7|11:.5 12:.5 14 12:.5 11:1.5|13:.5 15:.5 13 10:2|14:1.5 12:.5 10 12|11:4', '14:1.5 16:.5 17:2|16 14 11:2|15:1.5 13:.5 10 13|11:3 11:.5 13:.5|14:1.5 16:.5 17 14|16 14 11:2|15 12 10 12|11:4'),
    desert=('4:.5 4:.5 2 4 7|5:1.5 6:.5 7:2|8 7:.5 5:.5 3 5|4:3 4:.5 4:.5|4:.5 4:.5 2 4 7|9:1.5 8:.5 7 5|8 7:.5 5:.5 3 1|4:4', '9:2 7 9|8:.5 9:.5 6 4:2|7 5 3 5|4:3 4|9:2 11 9|11:.5 9:.5 6 4:2|5 8 10 8|8:2 6 4'),
    falaises=('2:2 4|5 4 3|2:1.5 4:.5 7|6:3|7:2 9|8 7 5|5 3 5|4:3', '9 7 5|6:2 4|5 7 10|9:3|8 5 3|7 5 2|3 5 7|8:2 6'),
    archipel=('9:1.5 8:.5 7 4|8:1.5 7:.5 6 4|7 9 12 11:.5 9:.5|10:3 9:.5 8:.5|9:1.5 8:.5 7 9|11:1.5 8:.5 6 8|10 9:.5 10:.5 12 10|8:4', '12:1.5 10:.5 7 10|9:2 11 9|12 9 7 9|8:3 8|12:1.5 14:.5 12 10|11:2 9 7|8 10 12 10|11:4'),
    plateau=('4:3 7|8:2 6 3|5:1.5 7:.5 10:2|9 8 7:2|4:2 7 9|11:2 9 6|8 6 3:2|7:4', '11:2 13 11|10:2 8 6|9 7 4:2|5:3 7|9:1.5 11:.5 13:2|12 10 8:2|10 7 5 7|8:4'),
    coeur=('7 4 9 7|9 7 12:2|10 9:.5 8:.5 7 5|6:2 8:2|11 9 7 9|9 6 11:2|12 11:.5 10:.5 9 7|8:4', '12:2 9 12|11:2 9 6|10 12 14:2|11:3 9|12:2 9 7|10 8 5:2|7 10 12 14|13:2 11 8'))
def lire(texte, bt):
    notes = []
    for m, mes in enumerate(texte.split('|')):
        t = 0.0
        for x in mes.split(): i, _, l = x.partition(':'); l = float(l or 1); notes.append((m * bt + t, int(i), l)); t += l
        assert t == bt, (mes, t)
    assert m == 7; return notes
def percu(g, L, Q, o, bt, b, v, m):
    for q in range(bt):
        x = (o + q) * b; fort = q == 0
        if g == 'bois': poser(L if q % 2 else Q, bois(1150 if q % 2 else 760, .17 * v), x); (poser(L, tamb(88, .5, .55 * v), x) if fort or (q == 2 and m % 2) else None); (poser(Q, bois(1380, .10 * v), x + b * .5) if q % 2 else None)
        elif g == 'peau': poser(L, tamb(72 if fort else 128, .5, (.6 if fort else .22) * v), x)
        elif g == 'grelot': poser(Q if q % 2 else L, grelot((.28 if q % 2 == 0 else .15) * v), x); (poser(L, tamb(70, .5, .5 * v), x) if fort else None)
        elif g == 'graines': poser(Q, calebasse(.5 * v), x + b * .5); poser(L, calebasse(.25 * v), x); (poser(L, udu(96 if fort else 140, .5 * v), x) if q != 1 else None)
        elif g == 'mains': (poser(Q, mains(.55 * v), x) if q % 2 else poser(L, peau(92, .35, .5 * v), x)); (poser(L, castagne(.16 * v), x + b * .667) if q == 3 else None)
        elif g == 'cadre': poser(L if fort else Q, tambourin((.45 if fort else .20) * v), x)
        elif g == 'jarre': (poser(L, udu(105 if fort else 150, .5 * v), x) if q != 2 else poser(Q, udu(150, .35 * v), x + b * .5)); poser(Q, calebasse(.25 * v), x + b * .5)
        elif g == 'plume' and not fort: poser(Q, souffle(.10, 4200, 34) * .22 * v, x)
def mixer(nom, L, Q, db):
    e = np.zeros_like(L)
    for d, g in ((.31, .26), (.47, .17), (.79, .09)): k = int(d * SR); e[k:] += (L + Q)[:-k] * g
    G, D = L + Q * .55 + e * .8, L * .8 + Q + np.concatenate([np.zeros(400), e[:-400]]); tasser(G, D); n = len(G); f = np.minimum(1, np.arange(n) / 800) * np.minimum(1, (n - 1 - np.arange(n)) / (2.5 * SR))
    s = np.stack([G * f, D * f], 1); s *= 10 ** (db / 20) / np.sqrt((s ** 2).mean()); c = np.abs(s).max(); ecrire(nom, s, True, min(c, .89)); return n / SR
def balade(nom):
    t, mode, s1, s2, bt, v, _, (a1, a2), arp, per = LIEUX[nom]; graine('balade ' + nom); g = Gamme(t, mode); b = 60 / v
    plan = [('intro', s1[:4]), ('A', s1), ('B', s2), ('pause', s2[:4]), ('A', s1), ('fin', (s1[0], s1[1], s1[-1], 0))]; L = np.zeros(int((sum(len(s) for _, s in plan) * bt * b + 6) * SR)); Q = L.copy(); o = 0
    chants = dict(A=lire(AIRS[nom][0], bt), B=lire(AIRS[nom][1], bt)); passe = 0
    for bloc, s in plan:
        passe += bloc == 'A'
        for m, d in enumerate(s):
            a = g.accord(d); k = (o + m * bt); doux = bloc in ('pause', 'fin'); w = .7 if doux else 1
            motif = ((0, 1, 2, 1, 2, 1, 0, 1) if bloc != 'B' else (0, 2, 1, 2, 0, 2, 1, 2))[:bt * 2]
            for q, j in enumerate(motif):
                if doux and q % 2 or (bloc == 'B' and q in (3,)): continue
                poser(L if q % 2 else Q, jouer(arp, g.n(a[j]) + (0 if t >= 57 else 12), .6, (.20 if q else .26) * w), (k + q * .5 + .012 * R.random()) * b)
            n0 = g.n(d) - 24 + (12 if g.n(d) - 24 < 36 else 0); poser(L, basse(F(n0), min(1.7, bt * .5) * b * 1.1, .42 * w), k * b)
            if not doux: poser(L, basse(F(n0 + (7 if (g.n(d + 4) - g.n(d)) == 7 else 0)), .8 * b, .26), (k + bt - 1.5) * b)
            if bloc in ('B', 'pause') or passe > 1: [poser(L if i % 2 else Q, voix(F(g.n(x)), bt * b * 1.05, .085), k * b) for i, x in enumerate(a)]
            if per and not doux and not (bloc == 'intro' and m < 2): percu(per, L, Q, k, bt, b, .75 if bloc == 'B' else 1, m)
        if bloc in chants:
            for q, i, l in chants[bloc]:
                i2 = i; x = (o + q) * b; voix1 = a1 if bloc == 'A' else a2; poser(Q, jouer(voix1, g.n(i2), l * b * .95, .30), x)
                if bloc == 'A' and passe > 1: poser(L, jouer(a2, g.n(proche(i2 - 3, s1[int(q // bt)])), l * b * .95, .15), x + .015)   # la deuxieme fois, l'autre voix l'accompagne en dessous
        if bloc == 'fin': [poser(Q if i % 2 else L, jouer(arp, g.n(x) + 12, 1.5, .24), (o + 3 * bt + i * .5) * b) for i, x in enumerate((0, 2, 4, 7))]
        o += len(s) * bt
    return mixer(f'm_{nom}_b', L, Q, RMS[nom] - .5)
def reverie(nom):
    t, mode, _, s, bt, _, v, (a2, a1), arp, per = LIEUX[nom]; graine('reverie ' + nom); g = Gamme(t, mode); b = 60 / v; suite_ = list(s) + list(s[4:]) + list(s[:4]) + [0]; L = np.zeros(int((len(suite_) * bt * b + 7) * SR)); Q = L.copy(); base = 7 if t < 60 else 0
    ch = air(suite_[:-1], bt, base + 2, True)
    for m, d in enumerate(suite_):
        a = g.accord(d); k = m * bt; n0 = g.n(d) - 12; n0 -= 12 if n0 > 52 else 0
        for i, x in enumerate(a): poser(L if i % 2 else Q, voix(F(g.n(x)), bt * b * 1.35, .15), k * b)
        poser(L, voix(F(n0), bt * b * 1.2, .20), k * b); poser(Q, basse(F(n0), 2.4 * b, .22), k * b)
        for q in sorted(R.choice(bt * 2, 3 if m % 2 else 2, replace=False)): poser(L if q % 2 else Q, jouer(arp, g.n(a[int(R.integers(3))] + 7) + (0 if t >= 57 else 12), 1.5, .13 + .07 * R.random()), (k + q * .5 + .03 * R.random()) * b)
        if m % 4 == 3: [poser(L if i % 2 else Q, jouer(arp, g.n(x + 7) + (0 if t >= 57 else 12), 1.5, .12), (k + bt - 1.5 + i * .5) * b) for i, x in enumerate(a)]
    for q, i, l in ch:
        m = int(q // bt)
        if m < 2 or m % 8 in (6, 7): continue      # de la place pour ecouter
        poser(Q, jouer(a1 if m < 8 else a2, g.n(i), l * b * 1.05, .24), q * b)
        if m >= 10: poser(L, jouer(a1, g.n(proche(i - 3, suite_[m])), l * b * 1.05, .10), q * b + .02)
    return mixer(f'm_{nom}_c', L, Q, RMS[nom] - 2.5)
# ------------------------------------------------------------ les ambiances : 40 secondes qui se referment sur elles-memes
DUREE = 40.0
def lit(c, l, lent1=.10, creux=.45): # du vent, en cercle, qui enfle et retombe
    n = int(DUREE * SR); x = bande(R.normal(size=n), c, l); t = np.arange(n) / n * 2 * np.pi; e = 1 + creux * (np.sin(2 * t + R.random() * 6) * .5 + np.sin(5 * t + R.random() * 6) * .3 + np.sin(9 * t + R.random() * 6) * .2); return x * e * lent1
def oiseau(k): # k : une espece. Chacune a son petit mot
    f = (2900, 3600, 2300, 4200, 1900)[k % 5]; return suite([[(i * .13, ton(f, f * 1.25, .09, 12) * .8) for i in range(3)], [(0, ton(f * 1.2, f * .8, .22, 6)), (.26, ton(f * .85, f * 1.1, .16, 9))], [(i * .09, ton(f * (1 + .12 * (i % 2)), f, .06, 20)) for i in range(6)], [(0, ton(f, f * .7, .30, 5))], [(0, ton(f, f * 1.05, .18, 7)), (.3, ton(f * 1.3, f * 1.28, .30, 5))]][k % 5], .9)
def semer(L, Q, n, f, loin=(.3, 1.0)): # n fois, au hasard, de tous les cotes ; plus c'est loin, plus c'est doux et sourd
    for i in range(n): d = loin[0] + (loin[1] - loin[0]) * R.random(); s = filtre(f(i), 1200 + 6500 * d) * d; p = R.random(); x = (i + .15 + .7 * R.random()) * DUREE / n; poser(L, s * np.sqrt(1 - p), x); poser(Q, s * np.sqrt(p), x + .0004 * (p - .5) + .001)
def vague(i): d = 6.0; t = T(d); e = courbe(d, (0, 0), (2.0, .9), (2.6, 1), (4.2, .35), (d, 0), l=.3); return e * (bande(R.normal(size=len(t)), 420, 1.0) * .5 + bande(R.normal(size=len(t)), 2600, .9) * .22 * e)
def goutte(i): f = 700 + 900 * R.random(); return suite([(0, bulle(f, .09, .8, 1.7)), (.28, bulle(f, .09, .25, 1.7)), (.55, bulle(f, .09, .10, 1.7))], .9)
def grillon(i): f = 4100 + 500 * R.random(); return suite([(j * .055, np.sin(2 * np.pi * f * T(.035)) * np.hanning(int(.035 * SR))) for j in range(int(R.integers(5, 12)))], .9)
def tonnerre(i): d = 5.0; t = T(d); return courbe(d, (0, 0), (.3, 1), (1.2, .5), (1.8, .8), (d, 0), l=.1) * bande(R.normal(size=len(t)), 75, .9)
def pic(i): return suite([(j * .07, bois(1100, .9 - j * .07)) for j in range(9)], .9)
def page_(i): d = .9; return bande(R.normal(size=int(d * SR)), 3000, .9) * courbe(d, (0, 0), (.15, .7), (.4, .25), (.55, .8), (d, 0))
def rafale_(i): d = 7.0; return bande(R.normal(size=int(d * SR)), 560, .7) * np.sin(np.pi * T(d) / d) ** 2 + vapeur(courbe(d, (0, 420), (3, 640), (d, 430), l=.3), 160) * np.sin(np.pi * T(d) / d) ** 3 * .35
AMB = dict(
    vallee=(-35, [(900, 1.2, .5)], [(13, oiseau, (.2, .8)), (4, lambda i: suite([(0, hou(520, .25)), (.34, hou(430, .4))], .9) * .5, (.2, .4))]), marais=(-34, [(380, 1.0, .5)], [(16, grillon, (.2, .7)), (9, lambda i: suite([(0, coa(110 + 60 * R.random(), .22)), (.3, coa(130, .2))], .7) * .8, (.15, .5)), (6, goutte, (.3, .8))]),
    foret=(-35, [(1500, 1.1, .55), (300, .8, .3)], [(10, oiseau, (.15, .6)), (3, pic, (.2, .4)), (4, lambda i: suite([(0, ton(130, 90, .5, 4)), (.1, bois(300, .5))], .8), (.15, .3))]), toundra=(-35, [(480, .9, .5)], [(5, rafale_, (.3, .7)), (5, lambda i: celesta(F(int(R.choice((86, 90, 93, 98)))), 2.4, .5), (.1, .3))]),
    volcan=(-34, [(70, .8, .9), (600, .9, .18)], [(14, lambda i: bulle(90 + 120 * R.random(), .28, 1.0, 2.0), (.3, 1.0)), (4, lambda i: souffle(1.6, 2600, 2) * np.sin(np.pi * T(1.6) / 1.6), (.2, .5))]), desert=(-36, [(700, .8, .45)], [(4, rafale_, (.2, .5)), (9, lambda i: suite([(j * .03, np.sin(2 * np.pi * 5200 * T(.02)) * np.hanning(int(.02 * SR))) for j in range(40)], 1.3) * .5, (.15, .5))]),
    falaises=(-34, [(620, 1.0, .6)], [(7, rafale_, (.3, .8)), (5, lambda i: suite([(0, ton(1500, 1150, .35, 4)), (.45, ton(1450, 1050, .45, 4))], 1.1), (.12, .35))]), archipel=(-33, [(500, 1.1, .22)], [(6, vague, (.6, 1.0)), (4, lambda i: suite([(0, ton(1700, 1250, .3, 4)), (.36, ton(1600, 1200, .3, 4))], .9), (.1, .3)), (6, goutte, (.2, .5))]),
    plateau=(-35, [(260, 1.0, .6)], [(3, tonnerre, (.5, 1.0)), (4, rafale_, (.2, .5)), (4, oiseau, (.1, .3))]), coeur=(-38, [(1900, .9, .3)], [(6, page_, (.2, .6)), (7, lambda i: celesta(F(int(R.choice((84, 88, 91, 96)))), 2.6, .5), (.1, .3))]),
    grotte=(-36, [(190, .8, .6)], [(13, goutte, (.25, 1.0)), (3, lambda i: voix(F(45), 5.0, .5), (.2, .4))]))
def ambiance(nom):
    graine('ambiance ' + nom); db, lits, semis = AMB[nom]; L = sum(lit(c, l, g) for c, l, g in lits); Q = sum(lit(c, l, g) for c, l, g in lits); k = np.sqrt((L ** 2).mean()); x = np.zeros_like(L); y = np.zeros_like(L)
    for n, f, loin in semis: semer(x, y, n, f, loin)
    m = np.abs(np.concatenate([x, y])).max(); s = np.stack([L + x / m * k * 7, Q + y / m * k * 7], 1); s *= 10 ** (db / 20) / np.sqrt((s ** 2).mean()); c = np.abs(s).max(); ecrire(f'a_{nom}', s, True, min(c, .8)); return DUREE
RMS = dict(arbremere=-21.9, archipel=-20.3, coeur=-17.7, crane=-19.2, desert=-19.4, falaises=-20.6, foret=-20.6, glacier=-21.0, grotte=-18.0, marais=-18.3, nacre=-18.2, nid=-20.4, page=-19.1, panier=-18.8, plateau=-20.2, tonnerre=-18.6, toundra=-20.5, vallee=-19.3, ventre=-17.6, volcan=-19.3)   # force du theme de chaque lieu
if __name__ == '__main__':
    for nom in (list(LIEUX) if sys.argv[1] == 'tout' else sys.argv[1].split(',')):
        memo.clear(); r = [balade(nom)] if LIEUX[nom][2] else []; r.append(reverie(nom)); (ambiance(nom) if nom in AMB else None); print('BALADE', nom, [round(x) for x in r], flush=True)
