# Voyages : un long morceau de plus pour chaque terre (m_<terre>_e) et chaque grotte (m_<grotte>_d). Tout est calcule, aucun enregistrement ; les airs sont ecrits un par un.
# python sons_voyages.py <nom|tout> <dossier>
import sys; sys.dont_write_bytecode = True
import sons_balades as S
from sons_balades import *
# tonique, mode, accords du couplet, du refrain, temps, vitesse, (voix, reponse), accompagnement, percussion, allure, air A, air B
VOYAGES = dict(
    vallee=(65, 'majeur', (0, 5, 3, 4, 0, 5, 1, 4), (3, 4, 2, 5, 3, 4, 0, 0), 3, 126, ('os_flute', 'kalimba'), 'corde', 'cadre', 'valse',
        '7:2 9|12:2 9|10 9 7|8:3|7:2 9|12:2 14|12 10 8|8:2 4', '10:2 12|11:2 8|9 11 13|12:3|10 12 14|13:2 11|9 8 7|7:3'),
    marais=(62, 'dorien', (0, 3, 0, 6, 0, 3, 6, 0), (2, 3, 6, 0, 2, 3, 4, 4), 4, 88, ('roseau', 'marimba'), 'pizz', 'jarre', 'marche',
        '7 9:.5 7:.5 4:2|5:.5 7:.5 10 8:2|7 9:.5 11:.5 9 7|6:3 4|7 9:.5 7:.5 11:2|12:.5 10:.5 8 7:2|8 6 3 6|7:4', '11:1.5 9:.5 6:2|10:1.5 8:.5 5:2|8 10 13 10|9:3 7|11:1.5 13:.5 9:2|12 10 8:2|11 8 6 8|4:4'),
    foret=(57, 'mineur', (0, 5, 6, 0, 3, 0, 6, 4), (5, 6, 2, 0, 5, 6, 0, 0), 4, 78, ('flute', 'celesta'), 'kalimba', 'plume', 'nuit',
        '7:3 8|9:2 7:2|8:1.5 6:.5 10:2|9:4|10:3 12|11:2 9:2|8 10 8 6|8:4', '12:3 11|10:2 13:2|11:1.5 9:.5 6:2|7:4|9:2 12:2|13:2 10:2|9 8 7 4|7:4'),
    toundra=(67, 'majeur', (0, 4, 5, 3, 0, 4, 3, 0), (5, 3, 0, 4, 5, 3, 4, 4), 3, 132, ('boite', 'flutiau'), 'celesta', 'grelot', 'valse',
        '4:2 7|8:2 6|5 7 9|7:3|9:2 7|6 8 11|10 8 7|7:3', '9:2 12|10:2 7|9 11 9|8:3|12:2 14|12 10 7|8 9 11|13:3'),
    volcan=(60, 'mixo', (0, 6, 0, 6, 3, 0, 6, 0), (3, 0, 4, 1, 3, 0, 6, 0), 4, 106, ('roseau', 'marimba'), 'marimba', 'graines', 'marche',
        '7:.5 9:.5 7 4 7|6:.5 8:.5 6 3:2|7:.5 9:.5 11 9 7|8:3 6|10 12:.5 10:.5 7:2|9 11:.5 9:.5 7:2|8:.5 6:.5 3 6 8|7:4', '12 10 12 14|11:2 9 7|11 13:.5 11:.5 8:2|12:3 10|14 12 10 12|11:2 9 11|13 10 8 6|7:4'),
    desert=(62, 'dorien', (0, 0, 3, 0, 6, 3, 0, 0), (2, 3, 0, 6, 2, 3, 4, 0), 3, 116, ('roseau', 'corde'), 'osso', 'mains', 'ronde',
        '7:1.5 8:.5 9|11:2 9|10 8 7|9:3|8:1.5 10:.5 13|12:2 10|9 8 7|7:3', '11:2 13|12 10 8|9 11 14|13:3|11:1.5 9:.5 6|10 8 5|8:1.5 9:.5 11|9:3'),
    falaises=(62, 'majeur', (0, 3, 0, 4, 5, 3, 1, 4), (3, 4, 0, 5, 3, 4, 0, 0), 4, 96, ('flutiau', 'boite'), 'pizz', 'bois', 'marche',
        '4:.5 7:.5 9 7:2|10:.5 9:.5 7 5:2|9 11 14 11|8:3 8|9 12 9 7|10:1.5 12:.5 10:2|8 10 12 10|11:4', '12:1.5 10:.5 7 10|11:1.5 13:.5 11:2|14 11 9 11|12:3 9|10 12 14 17|15:2 13 11|9 11 9 8|7:4'),
    archipel=(65, 'lydien', (0, 1, 0, 4, 5, 1, 4, 0), (5, 2, 1, 4, 5, 2, 4, 0), 3, 104, ('flute', 'marimba'), 'kalimba', 'jarre', 'valse',
        '9:2 7|8:2 10|11 9 7|8:3|9:1.5 11:.5 12|10:2 8|8 6 4|7:3', '12:2 14|13:2 11|12 10 8|11:3|14:2 12|11 9 6|8 11 13|14:3'),
    plateau=(57, 'dorien', (0, 2, 3, 0, 6, 3, 0, 0), (3, 0, 6, 2, 3, 0, 4, 4), 4, 84, ('os_flute', 'kalimba'), 'corde', 'peau', 'marche',
        '7:1.5 11:.5 9:2|9 11 13:2|12:1.5 10:.5 8 7|9:4|10:1.5 8:.5 6:2|10 12 14:2|11 9 8 4|7:4', '12:1.5 14:.5 12 10|11:2 9:2|13 10 8 10|11:3 9|14:1.5 12:.5 10:2|11 9 7 9|8 11 13 11|11:4'),
    coeur=(67, 'majeur', (0, 2, 3, 0, 1, 4, 0, 0), (5, 2, 3, 4, 5, 2, 4, 0), 4, 74, ('flute', 'boite'), 'kalimba', 'plume', 'nuit',
        '4:2 7 9|9:3 6|7:1.5 9:.5 10:2|9:4|8:2 10 12|11:2 8:2|9 8 7 4|7:4', '12:2 11 9|9:3 11|10 9 7 5|8:4|12:2 14:2|13:1.5 11:.5 9:2|8 6 8 11|9:4'),
    # les grottes
    grotte=(62, 'dorien', (0, 0, 3, 3, 6, 6, 0, 0), (2, 3, 0, 6, 2, 3, 4, 0), 3, 112, ('kalimba', 'flutiau'), 'marimba', 'jarre', 'ronde',
        '7:1.5 8:.5 9|11:2 7|10 12 10|8:3|6:1.5 8:.5 10|13:2 10|9 7 4|7:3', '11:2 9|10:1.5 12:.5 10|9 7 9|8:3|13 11 9|12 10 8|8 11 8|7:3'),
    ventre=(57, 'mineur', (0, 6, 5, 4, 0, 6, 5, 4), (3, 0, 5, 2, 3, 0, 4, 4), 3, 98, ('marimba', 'chant'), 'kalimba', 'jarre', 'valse',
        '7:2 9|8:2 6|7 9 12|11:3|9:2 11|10:2 8|9 7 5|8:3', '12:2 10|11:2 9|12 9 7|9:3|10 12 14|11:2 7|8 11 13|11:3'),
    arbremere=(59, 'mineur', (0, 3, 5, 6, 0, 3, 4, 0), (5, 6, 0, 2, 5, 6, 4, 4), 4, 72, ('os_flute', 'celesta'), 'corde', 'plume', 'nuit',
        '7:2 9 11|10:3 8|9:1.5 7:.5 5:2|6:4|7:2 9 14|12:2 10:2|11 8 6 8|7:4', '12:2 9:2|13:2 10:2|11:1.5 9:.5 7:2|9:4|12:2 14 16|15:2 13 10|11 8 11 13|11:4'),
    glacier=(64, 'dorien', (0, 6, 3, 0, 0, 6, 4, 0), (2, 6, 3, 0, 2, 6, 4, 4), 4, 76, ('celesta', 'flute'), 'boite', 'grelot', 'nuit',
        '9:2 7:2|8:1.5 10:.5 8:2|7 5 7 10|9:4|11:2 9:2|10:1.5 8:.5 6:2|8 6 4 6|7:4', '11:3 13|10:2 8:2|12 10 7 10|9:4|13:3 11|10:2 13:2|11:1.5 8:.5 6:2|8:4'),
    panier=(60, 'mixo', (0, 3, 0, 6, 0, 3, 6, 0), (3, 6, 0, 0, 3, 6, 4, 4), 3, 120, ('marimba', 'flute'), 'pizz', 'graines', 'ronde',
        '7 9 11|10:2 7|9 7 4|6:3|7 9 11|12:2 14|13 10 8|7:3', '12:2 10|13:2 10|11 9 7|9:3|12 14 12|10:2 13|11 8 11|8:3'),
    crane=(58, 'majeur', (0, 1, 4, 0, 5, 1, 4, 0), (3, 0, 1, 4, 3, 0, 4, 4), 3, 100, ('roseau', 'osso'), 'kalimba', 'mains', 'valse',
        '7:2 9|8 10 12|11:2 8|9:3|9:1.5 7:.5 5|8:2 10|11 8 6|7:3', '12:2 10|11 9 7|10:1.5 12:.5 15|13:3|14:2 12|11:2 9|8 6 8|11:3'),
    nid=(60, 'lydien', (0, 1, 0, 4, 0, 1, 4, 0), (5, 1, 2, 4, 5, 1, 4, 0), 4, 92, ('flutiau', 'boite'), 'celesta', 'bois', 'marche',
        '7:.5 9:.5 11 9:2|8:.5 10:.5 12 10:2|11 9 7 4|8:3 6|7:.5 9:.5 11 14:2|12 10 8:2|8 11 8 6|7:4', '12 9 12:2|10 8 10:2|9:1.5 11:.5 13:2|11:4|12 14 12 9|10:1.5 12:.5 15:2|13 11 8 6|7:4'),
    nacre=(62, 'lydien', (0, 1, 5, 4, 0, 1, 4, 0), (2, 5, 1, 4, 2, 5, 1, 0), 3, 88, ('celesta', 'chant'), 'boite', 'plume', 'nuit',
        '9:3|8:2 10|9:2 7|6:3|11:3|10:2 8|8:1.5 6:.5 4|7:3', '11:3|12:2 9|10:2 12|11:3|13:3|12:2 14|10 8 5|7:3'),
    tonnerre=(55, 'dorien', (0, 6, 0, 3, 0, 6, 4, 0), (2, 6, 3, 0, 2, 6, 4, 4), 4, 90, ('flutiau', 'marimba'), 'corde', 'peau', 'marche',
        '7 7:.5 9:.5 11:2|10 8:.5 6:.5 8:2|9 11 14 11|12:3 10|7 7:.5 9:.5 11:2|13:1.5 10:.5 8:2|11 8 6 4|7:4', '13:1.5 11:.5 9:2|10:1.5 8:.5 6:2|10 12 14 12|11:3 9|13 16 13 11|10:2 13:2|11 13 15 13|11:4'),
    page=(62, 'majeur', (0, 5, 2, 3, 0, 5, 4, 0), (3, 4, 2, 5, 1, 4, 0, 0), 3, 84, ('flute', 'boite'), 'kalimba', 'plume', 'valse',
        '9:2 7|9:2 5|6 9 11|10:3|11:2 9|12:2 9|8 6 8|7:3', '10:2 12|11:2 8|9:2 11|12:3|12 10 8|11:2 13|11 9 8|7:3'))
MOTIFS = dict(valse={3: ((0,), (1, 2), (1, 2))}, ronde={3: ((0,), (2,), (1,))}, marche={4: ((0,), (1, 2), (0,), (1, 2))}, nuit={4: ((0,), (1,), (2,), (1,)), 3: ((0,), (1,), (2,))})
def voyage(nom, fin_nom):
    t, mode, s1, s2, bt, v, (a1, a2), arp, per, allure, airA, airB = VOYAGES[nom]; graine('voyage ' + nom); b = 60 / v; A, B = lire(airA, bt), lire(airB, bt)
    for lettre, notes, s in (('A', A, s1), ('B', B, s2)):
        for k, (q, i, l) in enumerate(notes): # la premiere note de chaque mesure est dans l'accord : sinon elle glisse a cote
            if q % bt == 0 and proche(i, s[int(q // bt)]) != i: notes[k] = (q, proche(i, s[int(q // bt)]), l); print('  ', nom, lettre, 'mesure', int(q // bt) + 1, i, '->', notes[k][1])
    nuit = allure == 'nuit'; monte = 2 if mode in ('majeur', 'lydien', 'mixo') else 3   # vers la fin, tout le morceau monte d'un cran
    plan = [('intro', s1[:2], 0, 0), ('A', s1, 0, 0), ('A', s1, 1, 0), ('B', s2, 1, 0), ('pont', s1[4:], 0, 0), ('D', s1, 1, 0), ('B', s2, 2, monte), ('A', s1, 2, monte), ('fin', (s1[0], s1[3], 4, 0), 0, monte)]
    L = np.zeros(int((sum(len(s) for _, s, _, _ in plan) * bt * b + 6) * SR)); Q = L.copy(); o = 0
    for bloc, s, fort, dt in plan:
        g = Gamme(t + dt, mode); haut = 12 if t < 57 else 0; w = .75 if bloc in ('intro', 'pont', 'fin') else 1
        for m, d in enumerate(s):
            a = g.accord(d); k = o + m * bt; n0 = g.n(d) - 24; n0 += 12 if n0 < 36 else 0
            for q, notes in enumerate(MOTIFS[allure][bt]):
                poser(Q if q % 2 else L, sum(jouer(arp, g.n(a[j]) + haut, .7, (.22 if q == 0 else .16) * w) for j in notes), (k + q + .01 * R.random()) * b)
                if allure in ('ronde', 'nuit') or fort == 2: poser(L if q % 2 else Q, jouer(arp, g.n(a[(q + 1 + m) % 3]) + haut, .5, .12 * w), (k + q + .5) * b)
            poser(L, basse(F(n0), min(1.9, bt * .6 * b), .42 * w), k * b)
            if not nuit and bloc not in ('intro', 'fin'): poser(L, basse(F(n0 + g.n(d + (4 if m % 2 else 2)) - g.n(d)), .8 * b, .27 * w), (k + 2) * b)
            if fort or nuit or bloc == 'pont': [poser(L if i % 2 else Q, voix(F(g.n(x)), bt * b * 1.08, .10 if nuit or bloc == 'pont' else .065), k * b) for i, x in enumerate(a)]
            if bloc not in ('intro', 'fin') and not (bloc == 'pont' and m < 2): percu(per, L, Q, k, bt, b, (.55 if nuit else 1.0) * (.7 if bloc == 'pont' else 1), m)
            if m % 4 == 3 and not nuit and bloc in 'ABD': [poser(L if i % 2 else Q, tamb(140 - 16 * i, .25, .16 + .05 * i), (k + bt - 1 + i * .25) * b) for i in range(4)]
        if bloc in ('A', 'B', 'D'):
            un, deux = (a1, a2) if bloc != 'B' else (a2, a1); notes = B if bloc == 'B' else A
            for q, i, l in notes:
                x = (o + q) * b; d = s[int(q // bt)]; mes = int(q // bt)
                if bloc == 'D': # l'air passe d'une voix a l'autre, et l'autre repond par des echos
                    poser(Q if mes % 2 else L, jouer(a2 if mes % 2 else a1, g.n(i), l * b * .95, .28), x); poser(L if mes % 2 else Q, jouer(a1 if mes % 2 else a2, g.n(proche(i - 5, d)), l * b * .9, .11), x + .5 * b); continue
                poser(Q, jouer(un, g.n(i), l * b * .95, .31), x)
                if fort: poser(L, jouer(deux, g.n(proche(i - 2 if fort == 2 else i - 4, d)), l * b * .95, .14), x + .014)
                if fort == 2 and l >= 2: [poser(L if z % 2 else Q, jouer('celesta', g.n(c) + 12, 1.0, .07), x + (.5 + z * .5) * b) for z, c in enumerate(g.accord(d + 2)[:int(l)])]   # les longues notes ont des paillettes
        if bloc == 'pont': [poser(Q if i % 2 else L, jouer(a2, g.n(proche(9 - (i % 3) * 2, s[i // 2])), bt * b * .48, .20), (o + i * bt / 2) * b) for i in range(len(s) * 2)]
        if bloc == 'fin': [poser(Q if i % 2 else L, jouer(arp, g.n(x) + haut, 1.5, .24), (o + 3 * bt + i * .5) * b) for i, x in enumerate((0, 2, 4, 7, 9))]
        o += len(s) * bt
    return mixer(fin_nom, L, Q, RMS[nom] - .5)
if __name__ == '__main__':
    for nom in (list(VOYAGES) if sys.argv[1] == 'tout' else sys.argv[1].split(',')): memo.clear(); print('VOYAGE', nom, round(voyage(nom, f'm_{nom}_' + ('e' if nom in AIRS else 'd'))), flush=True)
