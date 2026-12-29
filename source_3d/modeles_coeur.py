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
