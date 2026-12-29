# ---------------------------------------------------------------- terre 10 : le Coeur du Blanc (noms propres a ce fichier : co_ et CO_)
CO_PA, CO_PAB, CO_EN, CO_RO = '#fbf6ea', '#d8cfe6', '#3a2a5c', '#ff8fa8'
@modele
def pagepliee(): # une page de 3 x 6 m, couchee vers -y depuis sa charniere : des lignes, un dessin d'enfant, un coin corne
    b = P('page'); b.bloc((0, -3.0, -.12), (3.0, 6.0, .22), CO_PA, bas=CO_PAB, biseau=.05, bruit=.02)
    for i in range(9): b.tube([(-1.30, -.65 - i * .6, .0), (1.30, -.65 - i * .6 + .03, .0)], [.022, .022], '#8fb0e8', n=5, sub=1)
    b.tube([(-1.02, -.2, .004), (-1.02, -5.8, .004)], [.025, .025], '#ff9fb0', n=5, sub=1)
    b.tube([(C(i * .524) * .62 + .2, -3.4 + S(i * .524) * .62, .012) for i in range(13)], [.05] * 13, '#ffb52e', n=6, sub=1)
    for i in range(8): a = i * .785; b.tube([(C(a) * .82 + .2, -3.4 + S(a) * .82, .012), (C(a) * 1.12 + .2, -3.4 + S(a) * 1.12, .012)], [.05, .03], '#ffb52e', n=5, sub=1)
    return [b]
@modele
def languette(): # la languette rouge qui depasse : une fleche dit de tirer
    b = P('corps'); b.bloc((0, 0, 0), (.62, .10, .86), '#ff5f4a', bas='#c43a3f', biseau=.10); b.tube([(0, -.07, .22), (0, -.07, -.20)], [.05, .05], '#fff6e0', n=6, sub=1); b.tube([(-.16, -.07, -.06), (0, -.07, -.24), (.16, -.07, -.06)], [.05] * 3, '#fff6e0', n=6, sub=1)
    b.tube([(0, 0, -.42), (0, -.05, -.62)], [.05, .05], CO_EN, n=6, sub=1); b.tube([(C(i * .785) * .13, -.05, -.74 + S(i * .785) * .13) for i in range(9)], [.035] * 9, '#ffb52e', n=6, sub=1)
    return [b]
@modele
def gomme(): # une grosse gomme rose et bleue, tres consciencieuse, avec des petits pieds
    b = P('corps'); b.bloc((0, -.28, .78), (1.30, 1.10, 1.02), CO_RO, bas='#e0607f', biseau=.22, bruit=.05, freq=1.6); b.bloc((0, .52, .78), (1.32, .62, 1.04), '#5fb4e8', bas='#3a78c0', biseau=.18, bruit=.03)
    for x in (-1, 1):
        for y in (-.45, .45): b.boule((x * .42, y, .15), (.20, .28, .15), '#c94a6c', sub=2)
        b.boule((x * .27, -.86, .98), (.13, .06, .15), '#fffaf0', sub=2); b.boule((x * .26, -.915, .96), (.06, .03, .08), CO_EN, sub=2); b.tube([(x * .42, -.86, 1.20), (x * .14, -.90, 1.13)], [.04, .03], CO_EN, n=6, sub=1)
        b.boule((x * .46, -.82, .76), (.10, .04, .07), '#ff6a8a', sub=2)
    b.tube([(-.12, -.88, .72), (0, -.89, .70), (.12, -.88, .72)], [.026] * 3, CO_EN, n=6, sub=1)
    g = random.Random(4)
    for i in range(6): b.tube([(g.uniform(-.7, .7), .95 + g.uniform(0, .5), .05), (g.uniform(-.7, .7), 1.2 + g.uniform(0, .4), .07)], [.05, .03], '#ffc4d2', n=5, sub=1)
    return [b]
@modele
def tache(): # une tache de couleur, toute ronde, qui sourit : elle a perdu sa page
    b = P('corps'); b.boule((0, 0, .62), (.50, .46, .52), '#ffffff', bas='#e6dcf2', sub=3, bruit=.05)
    for i, (r, k) in enumerate(((.95, .16), (.80, .11), (1.0, .13), (.85, .17), (.96, .10))): a = i * 1.257 + .3; b.boule((C(a) * r * .75, S(a) * r * .75, .10), (k * 1.3, k * 1.3, .07), '#ffffff', sub=2)
    f = P('face')
    for x in (-1, 1): f.boule((x * .17, -.42, .70), (.055, .03, .08), CO_EN, sub=2)
    f.tube([(-.10, -.455, .54), (0, -.47, .50), (.10, -.455, .54)], [.025] * 3, CO_EN, n=6, sub=1); return [b, f]
@modele
def crayon(): # un bout de crayon perdu, taille a la dent
    b = P('corps'); b.tour((0, 0, .16), [(.13, 0), (.13, .62), (.10, .66)], '#ffffff', n=6, bas='#e8e0f2'); b.tour((0, 0, .78), [(.13, 0), (.045, .24)], '#f3d2a0', n=6); b.tour((0, 0, 1.0), [(.05, 0), (.005, .12)], '#ffffff', n=6); b.boule((0, 0, .14), (.14, .14, .08), '#5b4a7c', sub=2); return [b]
@modele
def gribouillis(): # un mur de gribouillage, 4,4 m de large : des boucles a l'encre, rageuses
    b = P('corps'); g = random.Random(11)
    for c, w in (('#5a3fa0', .085), ('#ff6f61', .06), ('#3a2a5c', .07)):
        L = [(-2.1 + i * .105 + S(i * 1.9) * .34, g.uniform(-.28, .28), 1.75 + S(i * 1.27 + w * 40) * 1.45 + g.uniform(-.15, .15)) for i in range(41)]; b.tube(L, [w] * 41, c, n=6, sub=3)
    for i in range(6): x = -1.9 + i * .76; b.tube([(x, 0, .02), (x + g.uniform(-.3, .3), g.uniform(-.2, .2), 1.6), (x + g.uniform(-.4, .4), 0, 3.3)], [.07, .06, .04], '#3a2a5c', n=6, sub=2)
    return [b]
@modele
def taches(): # la forme qu'on ne reconnait pas : trois ronds l'un dans l'autre
    b = P('corps'); b.boule((0, 0, .55), (.72, .72, .55), '#ffffff', sub=3); b.boule((.34, .10, 1.10), (.40, .40, .36), '#ffffff', sub=3); b.boule((-.36, -.06, 1.02), (.32, .32, .30), '#ffffff', sub=3); return [b]
@modele
def huttepapier(): # une feuille pliee en deux, un crayon pour poteau, une porte jamais finie
    b = P('hutte')
    for x in (-1, 1): b.bloc((x * .98, 0, 1.42), (.14, 3.5, 3.3), CO_PA, bas=CO_PAB, rot=(0, x * -.66, 0), biseau=.05, bruit=.02); [b.tube([(x * (1.95 - k * .42), -1.72, .28 + k * .54), (x * (1.95 - k * .42), 1.72, .28 + k * .54)], [.03, .03], '#8fb0e8', n=5, sub=1) for k in range(5)]
    b.bloc((0, 1.45, 1.05), (2.5, .12, 2.1), CO_PA, bas=CO_PAB, biseau=.05); b.tour((0, -1.55, 0), [(.12, 0), (.12, 2.6), (.03, 2.95)], '#ffb52e', n=6, bas='#e0862f'); b.boule((0, -1.55, 2.95), (.05, .05, .08), CO_EN, sub=1)
    b.tube([(-.72, -1.62, .02), (-.74, -1.62, 1.05), (-.42, -1.62, 1.55), (-.05, -1.64, 1.60)], [.05] * 4, CO_EN, n=6, sub=2)   # le trait de la porte s'arrete en route
    return [b]
@modele
def trousse(): # une trousse renversee et ses crayons
    b = P('corps'); b.boule((0, 0, .42), (1.05, .46, .42), '#5fb4e8', bas='#2f6ab0', sub=3, bruit=.04); b.tube([(-.9, -.02, .74), (0, -.02, .86), (.9, -.02, .74)], [.035] * 3, '#ffe08a', n=6)
    for i, c in enumerate(('#ff6f61', '#ffd34f', '#5fd08a', '#b07ae0')): a = -.5 + i * .33; b.tube([(1.0, a * .3, .2 + .05 * i), (1.9, a, .14)], [.10, .10], c, n=6, sub=1); b.tube([(1.9, a, .14), (2.1, a * 1.13, .12)], [.10, .01], '#f3d2a0', n=6, sub=1)
    return [b]
@modele
def croquis(): # Maitre Croquis, le maire : un crayon sur l'oreille, un cote jamais colorie
    L = humain('#e0a078', '#3a2a5c', '#4f7fd8', CO_PA, barbe=True, os=False, main='#e0a078', nez='#c98460'); t = L[1]; t.tube([(.40, -.30, 1.10), (.52, .34, 1.20)], [.055, .055], '#ffb52e', n=6, sub=1); t.tube([(.40, -.30, 1.10), (.37, -.44, 1.08)], [.055, .008], '#f3d2a0', n=6, sub=1); return L
@modele
def rature(): # Tante Rature : une grande croix sur la robe, et elle en est fiere
    L = humain('#8f5a3c', '#ff8fa8', '#fbf6ea', '#ff5f4a', barbe=False, chignon=True, os=False, main='#8f5a3c', nez='#774a30'); c = L[0]
    for s in (-1, 1): c.tube([(s * .24, -.33, .62), (0, -.41, .44), (-s * .24, -.36, .24)], [.04] * 3, '#ff5f4a', n=6, sub=2)
    return L
@modele
def gribouillon(): # Gribouillon, dessine en dix secondes : des cheveux en ressort
    L = humain('#f0b890', '#5a3fa0', '#8fdc9a', '#5a3fa0', barbe=False, os=False, main='#f0b890', nez='#dc9a72'); t = L[1]
    for k in range(5): a = k * 1.257; t.tube([(C(a + j * .9) * (.10 + .02 * j) + C(a) * .16, .08 + S(a + j * .9) * (.10 + .02 * j) + S(a) * .16, 1.28 + j * .075) for j in range(8)], [.035] * 8, '#5a3fa0', n=6, sub=2)
    return L
@modele
def blanc(): # le Blanc : une grande feuille qui s'est levee, deux yeux, et une main qui n'a jamais rien pose
    b = P('corps'); b.tour((0, 0, 0), [(2.9, 0), (2.75, .5), (2.2, 1.8), (1.9, 3.2), (1.75, 4.5), (1.35, 5.6), (.7, 6.25), (.05, 6.4)], '#ffffff', bas='#cfc6e4', n=26, bruit=.22, freq=.8)
    for i in range(11): a = i * .571; b.tube([(C(a) * 2.75, S(a) * 2.75, .1), (C(a) * 2.2, S(a) * 2.2, 1.7), (C(a + .06) * 1.9, S(a + .06) * 1.9, 3.1)], [.10, .06, .02], '#c4bbe0', n=5, sub=2)
    b.tube([(-.62, -1.05, 5.55), (-.2, -1.15, 6.35), (.5, -.5, 6.7)], [.05, .05, .02], '#c4bbe0', n=5, sub=2)   # un coin corne
    y = P('yeux')
    for x in (-1, 1): y.boule((x * .62, -1.60, 4.62), (.17, .08, .24), CO_EN, sub=2); y.boule((x * .58, -1.68, 4.72), (.05, .03, .07), '#ffffff', sub=1)
    t = P('triste'); t.tube([(-.30, -1.76, 3.98), (0, -1.82, 4.10), (.30, -1.76, 3.98)], [.05] * 3, CO_EN, n=6, sub=2)
    for x in (-1, 1): t.tube([(x * .92, -1.46, 4.98), (x * .42, -1.58, 5.16)], [.05, .04], CO_EN, n=6, sub=1)
    s = P('sourit'); s.tube([(-.42, -1.74, 4.12), (0, -1.86, 3.90), (.42, -1.74, 4.12)], [.06] * 3, CO_EN, n=6, sub=2); [s.boule((x * 1.0, -1.42, 4.22), (.24, .08, .15), '#ffb0c0', sub=2) for x in (-1, 1)]
    m = P('main', 1.9, -1.2, 2.6); m.tube([(1.75, -.7, 2.9), (2.25, -1.9, 2.2), (1.7, -3.1, 1.35)], [.42, .38, .34], '#ffffff', bas='#cfc6e4', n=10, sub=3); m.boule((1.6, -3.45, 1.15), (.72, .62, .30), '#ffffff', bas='#cfc6e4', sub=3)
    for k in range(5): a = -2.75 + k * .55; m.tube([(1.6 + C(a) * .5, -3.45 + S(a) * .45, 1.15), (1.6 + C(a) * 1.15, -3.45 + S(a) * 1.05, 1.12)], [.19, .15], '#ffffff', bas='#cfc6e4', n=8, sub=2)
    return [b, y, t, s, m]
@modele
def grandemain(): # la premiere empreinte du Blanc, a plat sur la page
    b = P('corps'); b.boule((0, 0, .02), (1.0, .95, .05), '#ffffff', sub=3)
    for k in range(5): a = .35 + k * .61; b.tube([(C(a) * .7, S(a) * .7, .03), (C(a) * 1.9, S(a) * 1.8, .03)], [.24, .20], '#ffffff', n=8, sub=2)
    return [b]
