# Danses des terres, balades des grottes, themes des premiers gardiens. Tout est calcule, aucun enregistrement ; les airs sont ecrits un par un.
# python sons_danses.py <nom|tout> <dossier>   -> m_<terre>_d.wav, m_<grotte>_b.wav, m_<gardien>.wav (en boucle)
import sys; sys.dont_write_bytecode = True
import sons_balades as S
from sons_balades import *
S.MODES['phrygien'] = (0, 1, 3, 5, 7, 8, 10)
# tonique, mode, accords du couplet, accords du refrain, temps par mesure, vitesse, deux voix, l'accompagnement, la percussion, les deux airs (degre[:duree], 7 = une octave au-dessus de la tonique)
DANSES = dict(
    vallee=(60, 'majeur', (0, 0, 3, 4, 0, 5, 4, 0), (5, 2, 3, 0, 5, 2, 4, 4), 4, 116, ('flutiau', 'kalimba'), 'pizz', 'bois',
        '7:.5 9:.5 11 9 7|11:.5 12:.5 11 9:2|10:.5 12:.5 14 12 10|11:1.5 10:.5 8:2|7:.5 9:.5 11 9 7|12:.5 11:.5 9 12:2|11:.5 10:.5 8 11 8|7:3 4', '12 14:.5 12:.5 9:2|11:1.5 9:.5 6 9|10 12:.5 10:.5 7:2|9:3 7|12 14:.5 12:.5 9:2|11:.5 13:.5 11 9:2|8 11 13 11|15:2 13 11'),
    marais=(57, 'mineur', (0, 0, 6, 6, 5, 5, 4, 0), (3, 0, 3, 0, 5, 6, 4, 4), 4, 108, ('marimba', 'flute'), 'kalimba', 'jarre',
        '7:.5 7:.5 9 11 9|7:.5 7:.5 9 7:2|6:.5 6:.5 8 10 8|6:1.5 8:.5 6:2|5:.5 5:.5 7 9 7|12 9:.5 7:.5 5:2|4 6:.5 8:.5 11 8|7:3 4', '10:1.5 12:.5 14:2|11:1.5 9:.5 7:2|10:.5 12:.5 14 12 10|11:3 9|12:1.5 14:.5 12 9|13:1.5 15:.5 13 10|11 8 6 8|11:4'),
    foret=(64, 'dorien', (0, 0, 6, 0, 3, 0, 6, 0), (2, 6, 3, 0, 2, 6, 4, 4), 3, 138, ('flutiau', 'marimba'), 'corde', 'cadre',
        '4 7 8|9 7 4|8 6 3|4:2 4|7 10 9|9:1.5 8:.5 7|8 6 8|7:3', '11:1.5 9:.5 6|10:1.5 8:.5 6|10 7 5|7:2 4|9 11 13|13 10 8|11 8 6|8:3'),
    toundra=(62, 'lydien', (0, 1, 0, 4, 0, 1, 4, 0), (5, 2, 1, 4, 5, 2, 4, 0), 4, 126, ('os_flute', 'boite'), 'pizz', 'grelot',
        '7:.5 8:.5 9 11 9|10:.5 9:.5 8 5:2|7:.5 8:.5 9 11 14|13:1.5 12:.5 11:2|14:.5 13:.5 11 9 11|12:.5 10:.5 8 10:2|8 11:.5 10:.5 8 6|7:4', '9 12:.5 11:.5 9:2|9 11:.5 9:.5 6:2|8 10 12 10|11:3 8|14 12:.5 11:.5 9:2|13 11 9 11|8 11 13 15|14:4'),
    volcan=(55, 'mixo', (0, 0, 6, 6, 3, 3, 6, 0), (3, 0, 3, 0, 1, 4, 3, 4), 4, 122, ('marimba', 'flutiau'), 'corde', 'graines',
        '7:.5 7:.5 9:.5 7:.5 11 9|7:.5 7:.5 9:.5 11:.5 9:2|8:.5 8:.5 10:.5 8:.5 13 10|8:1.5 6:.5 8:2|10:.5 10:.5 12:.5 10:.5 14 12|10 12:.5 10:.5 7:2|8 10:.5 8:.5 6 8|7:3 4', '12:1.5 10:.5 7:2|11:1.5 9:.5 7:2|14:1.5 12:.5 10 12|11:4|10:1.5 12:.5 15:2|13 11 8:2|14 12 10 12|11:2 8 11'),
    desert=(65, 'majeur', (0, 4, 0, 4, 5, 2, 3, 4), (3, 0, 1, 4, 3, 0, 4, 0), 4, 112, ('osso', 'roseau'), 'corde', 'mains',
        '11:.5 9:.5 7 9:.5 11:.5 9|11:.5 8:.5 6 8:2|11:.5 9:.5 7 9:.5 11:.5 14|13:1.5 11:.5 8:2|12:.5 9:.5 7 9:.5 12:.5 14|13 11 9:2|10:.5 12:.5 14 12 10|11:4', '14:1.5 13:.5 12 10|11:2 9 7|12:1.5 10:.5 8 10|11:3 13|14:1.5 12:.5 10 12|11 9 7 9|8:.5 11:.5 13 11 8|7:4'),
    falaises=(67, 'majeur', (0, 4, 5, 2, 3, 0, 3, 4), (5, 2, 3, 0, 5, 2, 4, 0), 3, 150, ('corde', 'os_flute'), 'pizz', 'cadre',
        '11:2 9|8:2 11|12 11 9|6:2 9|10:2 12|11 9 7|10:1.5 9:.5 7|8:3', '14 12 9|11:2 9|12 10 7|9:3|14 16 14|13:2 11|13 11 8|7:3'),
    archipel=(60, 'majeur', (0, 3, 4, 0, 0, 3, 4, 0), (5, 4, 3, 0, 5, 4, 3, 4), 4, 118, ('kalimba', 'flutiau'), 'marimba', 'jarre',
        '9:.5 11:1 9:.5 7 9|10:.5 12:1 10:.5 7:2|11:.5 13:1 11:.5 8 11|9:3 7|9:.5 11:1 9:.5 14 11|12:.5 14:1 12:.5 10:2|11 8:.5 10:.5 11 8|7:4', '14:1.5 12:.5 9:2|13:1.5 11:.5 8:2|12:1.5 10:.5 7 10|11:3 9|14 12:.5 14:.5 16:2|15 13:.5 11:.5 8:2|10 12 14 12|11:2 13 15'),
    plateau=(62, 'dorien', (0, 0, 6, 6, 3, 3, 0, 0), (2, 6, 3, 0, 2, 6, 4, 4), 4, 94, ('flute', 'flutiau'), 'marimba', 'peau',
        '7:1.5 9:.5 11:2|9 7:.5 4:.5 7:2|8:1.5 10:.5 13:2|10 8 6:2|7:1.5 10:.5 12:2|14 12:.5 10:.5 7:2|9 11 9 8|7:4', '13:2 11 9|10:1.5 8:.5 6:2|12 10 7 10|9:3 7|11 13 16:2|15 13 10:2|11 13 15 13|11:4'),
    coeur=(60, 'majeur', (0, 3, 0, 4, 5, 1, 4, 0), (3, 0, 1, 4, 3, 0, 4, 0), 3, 108, ('celesta', 'flute'), 'pizz', 'plume',
        '11 9:.5 11:.5 14|12 10:.5 12:.5 14|11 9 7|8:2 6|9 7:.5 9:.5 12|10 8 5|6 8:.5 10:.5 11|9:3', '14:2 12|11 14 16|15:2 12|13 11 8|10 12 14|16 14 11|13 11:.5 10:.5 8|7:3'))
# les grottes : accords, accords, temps, vitesse, percussion, airs ; le reste vient de LIEUX
GROTTES = dict(
    grotte=((0, 5, 3, 4, 0, 5, 6, 0), (5, 6, 0, 0, 3, 5, 4, 4), 4, 84, 'peau', '7:1.5 8:.5 9 11|12:2 9 7|10:1.5 9:.5 7 5|8:3 4|7:1.5 8:.5 9 11|14:2 12 9|13 10 8 6|7:4', '9 12 14:2|13 10 8:2|11:1.5 9:.5 7 9|11:4|10 12 14 12|12:1.5 11:.5 9:2|11 8 6 8|11:3 8'),
    ventre=((0, 3, 0, 4, 5, 3, 4, 0), (5, 2, 6, 0, 5, 2, 4, 4), 4, 76, 'jarre', '7:2 9 7|10:1.5 9:.5 7:2|9 11 9 7|8:4|9:1.5 11:.5 12:2|10 12 10 7|8:1.5 6:.5 4 6|7:4', '12:2 14 12|11:1.5 9:.5 6:2|10 8 6 8|7:3 9|12:1.5 14:.5 16:2|13 11 9:2|8 11 13 11|8:4'),
    arbremere=((0, 6, 3, 0, 0, 2, 6, 0), (2, 3, 6, 0, 2, 3, 4, 4), 4, 80, 'bois', '4:.5 7:1.5 9:2|8:1.5 6:.5 3:2|5 7 10 7|9:3 7|11:1.5 9:.5 7 9|11:.5 13:.5 11 9:2|10 8 6 8|7:4', '13:1.5 11:.5 9:2|12 10 7 10|8:1.5 10:.5 13:2|11:4|13:1.5 11:.5 9 6|7 10 12:2|11 8 6 8|11:4'),
    glacier=((0, 5, 2, 6, 0, 3, 4, 0), (5, 2, 3, 0, 5, 6, 4, 4), 3, 92, 'grelot', '11:2 9|12 9 7|9 11 13|10:3|11:2 14|12 10 7|8 11 8|7:3', '14:2 12|13 11 9|10 12 14|11:3|12 14 16|15 13 10|11 8 6|8:3'),
    panier=((0, 5, 1, 4, 0, 5, 3, 4), (3, 0, 1, 4, 3, 0, 4, 4), 4, 88, 'graines', '7:.5 9:.5 11 9 7|9:1.5 7:.5 5:2|8:.5 10:.5 12 10 8|11:3 8|9:.5 11:.5 14 11 9|12:1.5 9:.5 7:2|10 12 10 7|8:4', '14:2 12 10|11:1.5 9:.5 7:2|10 12 15 12|13:3 11|14:2 12 10|9 11 14:2|13 11 8 6|11:4'),
    crane=((0, 3, 1, 4, 5, 2, 3, 4), (5, 3, 0, 4, 5, 3, 1, 4), 4, 84, 'mains', '9:1.5 8:.5 7 4|7 5 3:2|5:1.5 8:.5 10:2|8:3 6|9:1.5 11:.5 12 9|11 9 6:2|7:.5 10:.5 12 10 7|8:4', '12 14:.5 12:.5 9:2|10 12:.5 10:.5 7:2|9:1.5 11:.5 14 11|13:4|12 14:.5 16:.5 14:2|12 10 7:2|8 10 12 10|11:4'),
    nid=((0, 5, 3, 4, 0, 2, 3, 0), (3, 0, 4, 5, 3, 0, 4, 4), 3, 108, 'cadre', '7 9 11|12:2 9|10 12 10|8:3|9 11 14|13:2 11|12 10 7|9:3', '14:2 12|11 9 7|8 11 13|12:3|14 12 10|11:2 9|8 11 8|6:2 8'),
    nacre=((0, 5, 3, 6, 0, 2, 4, 0), (5, 6, 2, 0, 3, 0, 4, 4), 4, 72, 'jarre', '11:2 9 7|12:3 9|10:1.5 12:.5 14 12|13:4|11:2 14 11|9 11 13:2|11:1.5 10:.5 8 6|7:4', '14:1.5 12:.5 9:2|15:1.5 13:.5 10:2|13 11 9 11|9:4|10 12 14 16|14:2 11 9|8 11 13 11|8:4'),
    tonnerre=((0, 0, 6, 6, 5, 5, 4, 4), (3, 0, 3, 6, 5, 2, 4, 4), 4, 82, 'peau', '7:1.5 7:.5 9 11|9:.5 8:.5 7 4:2|6:1.5 6:.5 8 10|13:2 10 8|5:1.5 5:.5 7 9|12:2 9 7|8 11 8 6|8:4', '14:1.5 12:.5 10:2|11:1.5 9:.5 7:2|10 12 14 12|13:3 10|12:1.5 14:.5 16 14|13 11 9:2|11 13 15 13|11:4'),
    page=((0, 3, 5, 4, 0, 3, 4, 0), (5, 2, 3, 0, 5, 6, 4, 4), 4, 66, 'plume', '11:3 9|10:2 7:2|9 12 11 9|8:4|11:2 14 11|12 10 7:2|8:1.5 9:.5 8 6|7:4', '12:2 14 16|13:3 11|10 12 14 12|11:4|14:2 12 9|10 13 15:2|11 13 11 8|11:4'))
GARDIENS = dict(
    gardien=(55, 'mineur', (0, 0, 3, 3, 5, 6, 0, 4), (5, 6, 0, 0, 3, 6, 4, 4), 124, ('kalimba', 'flute'), 'marimba', 'peau', '7:.5 7:.5 9 11:1.5 9:.5|11 9:.5 7:.5 4:2|10:.5 10:.5 12 14:1.5 12:.5|14 12:.5 10:.5 7:2|9:.5 9:.5 12 14 12|13 10:.5 8:.5 6:2|9 11:.5 9:.5 7 9|8:4', '12:1.5 14:.5 16:2|15:1.5 13:.5 10:2|14 11 9 11|14:4|14:1.5 12:.5 10 12|13 15 17:2|15 13 11 13|15:4'),
    cerf=(57, 'mineur', (0, 0, 6, 6, 5, 5, 4, 4), (3, 0, 3, 0, 5, 6, 4, 4), 138, ('os_flute', 'corde'), 'corde', 'bois', '7:.5 8:.5 9 7 11|9:.5 8:.5 7 4:2|6:.5 8:.5 10 8 13|10:.5 9:.5 8 6:2|5:.5 7:.5 9 7 12|14 12:.5 9:.5 7:2|8:.5 11:.5 13 11 8|11:3 11', '14:1.5 12:.5 10 12|11:1.5 9:.5 7 9|14 12 10 14|16:2 14:2|16:1.5 14:.5 12 14|15:1.5 13:.5 10 13|11:.5 13:.5 15 13 11|15:4'),
    mammouth=(50, 'mineur', (0, 0, 5, 5, 6, 6, 0, 4), (5, 6, 0, 0, 5, 6, 4, 4), 112, ('flutiau', 'voix'), 'marimba', 'grelot', '7:2 7 9|11:2 9:2|12:2 9 7|5:2 9:2|10:2 8 6|8:2 13:2|11 9 7 9|8:4', '12 14 16:2|13 15 17:2|16 14 11:2|14:4|12 14 16:2|17 15 13:2|11 13 15 18|15:4'),
    salamandre=(52, 'phrygien', (0, 1, 0, 1, 0, 3, 6, 0), (5, 6, 5, 6, 3, 3, 1, 1), 130, ('marimba', 'flute'), 'kalimba', 'jarre', '11:.5 10:.5 9 8 7|8:.5 10:.5 12 10 8|11:.5 10:.5 9 11 14|12:1.5 10:.5 8:2|14:.5 13:.5 11 9 7|10:.5 12:.5 14 12 10|10 8:.5 10:.5 13 10|7:4', '12:1.5 14:.5 12 9|13:1.5 15:.5 13 10|16 14 12 9|15 13 10:2|14:.5 12:.5 10 12 14|17:2 14 12|15 12 10 8|12:4'))
def juste(nom, texte, suite_, bt): # la premiere note de chaque mesure est dans l'accord : sinon on le dit
    for q, i, l in lire(texte, bt):
        if q % bt == 0 and (i - suite_[int(q // bt)]) % 7 not in (0, 2, 4): print('  note hors accord', nom, 'mesure', int(q // bt) + 1, i)
def danser(nom, spec, boucle=False):
    t, mode, s1, s2, bt, v, (a1, a2), arp, per, airA, airB = spec; juste(nom + ' A', airA, s1, bt); juste(nom + ' B', airB, s2, bt)
    graine('danse ' + nom); g = Gamme(t, mode); b = 60 / v; A, B = lire(airA, bt), lire(airB, bt); haut = 12 if t < 57 else 0
    plan = [('A', s1, 0), ('A', s1, 1), ('B', s2, 1), ('C', s1, 0), ('A', s1, 2)] if boucle else [('intro', s1[:4], 0), ('A', s1, 0), ('A', s1, 1), ('B', s2, 1), ('C', s1, 0), ('B', s2, 2), ('A', s1, 2), ('fin', (s1[0], s1[2], s1[6], 0), 1)]
    tot = sum(len(s) for _, s, _ in plan) * bt * b; L = np.zeros(int((tot + 6) * SR)); Q = L.copy(); o = 0
    for bloc, s, fort in plan:
        for m, d in enumerate(s):
            a = g.accord(d); k = o + m * bt; c = bloc == 'C'; n0 = g.n(d) - 24; n0 += 12 if n0 < 36 else 0
            for q in range(bt): # la basse marche, l'accord repond a contretemps
                if c and q % 2: continue
                bas = n0 if q == 0 else n0 + 12 if boucle and q % 2 else n0 + (g.n(d + 4) - g.n(d)) if q == 2 else None
                if bas is not None: poser(L, basse(F(bas), .8 * b, (.44 if q == 0 else .30) * (.8 if c else 1)), (k + q) * b)
                if boucle: poser(L, basse(F(n0), .4 * b, .24), (k + q + .5) * b)
                if q or bt == 4: [poser(Q if i % 2 else L, jouer(arp, g.n(x) + haut, .4, .13 if not c else .10), (k + q + .5 + .008 * i) * b) for i, x in enumerate(a) if not (bt == 4 and q == 0 and i)]
            if fort == 2 or bloc == 'B': [poser(L if i % 2 else Q, voix(F(g.n(x)), bt * b * 1.02, .07), k * b) for i, x in enumerate(a)]
            if per and not (c and m < 4 and not boucle): percu(per, L, Q, k, bt, b, (1.25 if boucle else 1.1) if not c else .7, m)
            if boucle: [poser(L if q % 2 else Q, tamb(66 if q == 0 else 110, .4, (.85 if q == 0 else .35) * (.6 if c else 1)), (k + q * .75) * b) for q in range(5)]
            elif bloc in ('A', 'B') and fort: [poser(Q, mains(.16), (k + q) * b) for q in range(1, bt, 2)]
            if m % 4 == 3 and not c: [poser(L if i % 2 else Q, tamb(150 - 18 * i, .25, .22 + .06 * i), (k + bt - 1 + i * .25) * b) for i in range(4)]   # un roulement ramene la phrase
        if bloc in 'ABC':
            for q, i, l in (B if bloc == 'B' else A):
                x = (o + q) * b; un, deux = (a1, a2) if bloc != 'B' else (a2, a1)
                if bloc == 'C': # l'air en questions et reponses, tout doux, une voix puis l'autre
                    poser(Q if (q // bt) % 2 else L, jouer(a1 if (q // bt) % 2 else a2, g.n(i), l * b * .95, .24), x); continue
                poser(Q, jouer(un, g.n(i), l * b * .92, .31), x)
                if fort: poser(L, jouer(deux, g.n(proche(i - 3, s[int(q // bt)])), l * b * .92, .15), x + .012)
                if fort == 2 and q % 1 == 0: poser(L, jouer('celesta' if un != 'celesta' else 'kalimba', g.n(i) + 12, l * b, .10), x + .006)
        if bloc == 'fin': [poser(Q if i % 2 else L, jouer(a1, g.n(x), 1.2 if i == 4 else .3, .26), (o + 3 * bt + i * .5) * b) for i, x in enumerate((7, 9, 11, 12, 14))]
        o += len(s) * bt
    if not boucle: return mixer(f'm_{nom}_d', L, Q, RMS[nom] - .5)
    n = int(round(tot * SR)) # en boucle : ce qui depasse a la fin revient au debut
    for x in (L, Q): r = x[n:].copy(); x[:len(r)] += r; x[n:] = 0
    L, Q = L[:n], Q[:n]; e = sum(np.roll(L + Q, int(dd * SR)) * gg for dd, gg in ((.31, .20), (.47, .12))); s = np.stack([L + Q * .55 + e * .7, L * .8 + Q + np.roll(e, 400) * .7], 1)
    s *= 10 ** (-18 / 20) / np.sqrt((s ** 2).mean()); s = np.tanh(s * 1.1) / 1.1; ecrire(f'm_{nom}', s, True, min(np.abs(s).max(), .89)); return n / SR
def faire(nom):
    memo.clear()
    if nom in DANSES: r = danser(nom, DANSES[nom])
    elif nom in GARDIENS: x = GARDIENS[nom]; r = danser(nom, x[:4] + (4,) + x[4:], True)
    else: s1, s2, bt, v, per, a, b = GROTTES[nom]; x = LIEUX[nom]; LIEUX[nom] = (x[0], x[1], s1, s2, bt, v, x[6], x[7], x[8], per); AIRS[nom] = (a, b); juste(nom + ' A', a, s1, bt); juste(nom + ' B', b, s2, bt); r = balade(nom)
    print('DANSE', nom, round(r), flush=True)
if __name__ == '__main__':
    for nom in (list(DANSES) + list(GROTTES) + list(GARDIENS) if sys.argv[1] == 'tout' else sys.argv[1].split(',')): faire(nom)
