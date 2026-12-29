# ---------------------------------------------------------------- terre 8 : l'Archipel des Coquilles, les objets (noms propres a ce fichier : aro_)
@modele
def bulle(): # la peau est transparente dans le jeu (bulle.gdshader) ; les reflets, le petit poisson qui souffle dedans
    p = P('peau'); p.boule((0, 0, .85), (.98, .98, .98), '#bff4ff', sub=4)
    r = P('reflets')
    r.tube([(-.62, -.60, 1.30), (-.50, -.62, 1.44), (-.33, -.62, 1.54)], [(.05, .02), (.075, .03), (.03, .02)], '#ffffff', n=7, sub=2); r.boule((-.69, -.58, 1.13), (.05, .03, .06), '#ffffff', sub=1)
    f = P('poisson', 0, 0, .12)
    f.boule((0, 0, .12), (.17, .15, .14), '#ff9a5c', bas='#ffe9c8', sub=3); f.yeux(-.115, .16, .08, .028, blanc=True); f.tube([(-.03, -.155, .09), (0, -.17, .085), (.03, -.155, .09)], [.014, .020, .014], '#d9483a', n=6, sub=1)
    f.tube([(0, .12, .13), (0, .20, .17), (0, .27, .22)], [(.02, .03), (.03, .07), (.01, .02)], '#ff6f4a', n=6, sub=2)
    for x in (-1, 1): f.tube([(x * .14, 0, .11), (x * .21, .03, .14)], [(.02, .04), (.01, .02)], '#ff6f4a', n=6, sub=2)
    return [p, r, f]
@modele
def crabe(): # il marche de cote ; plateau du dos a z = 0.70, une grosse pince a sa droite, une petite a sa gauche
    R, RB, CR = '#ff6b4f', '#c93a4a', '#ffd9b0'
    c = P('corps', 0, 0, .35); c.boule((0, .02, .42), (.62, .48, .27), R, bas=RB, sub=4)
    c.tour((0, .04, .60), [(.02, 0), (.44, 0), (.48, .045), (.42, .09), (.02, .10)], '#ffe2a0', bas='#f0a860', n=22)
    for x, y in ((-.28, .10), (.02, .26), (.26, .02), (-.06, -.12)): c.boule((x, y, .70), (.055, .055, .012), '#ff9a6a', sub=1)
    for x in (-1, 1):
        c.tube([(x * .17, -.36, .58), (x * .18, -.42, .74), (x * .18, -.44, .84)], [.045, .04, .04], R, n=7, sub=2)
        c.boule((x * .18, -.46, .93), (.115, .10, .125), '#fffaf0', sub=2); c.boule((x * .165, -.545, .93), (.062, .03, .075), '#2a1622', sub=2); c.boule((x * .185, -.572, .965), (.022, .012, .024), '#ffffff', sub=1)
        c.boule((x * .33, -.42, .42), (.07, .04, .045), '#ff9fae', sub=1)
    c.tube([(-.11, -.475, .40), (0, -.49, .365), (.11, -.475, .40)], [.016, .024, .016], '#7c2230', n=6, sub=2)
    L = [c]
    for nom, x, g in (('pinceG', 1, .78), ('pinceD', -1, 1.15)):
        q = P(nom, x * .52, -.26, .42); q.tube([(x * .50, -.24, .42), (x * .74, -.42, .46), (x * .78, -.56, .52)], [.075, .07, .08], R, n=7, sub=2)
        a = (x * .78, -.68, .58); q.boule(a, (.17 * g, .20 * g, .14 * g), R, bas=RB, sub=3)
        q.tube([(a[0] + .07 * g, a[1] - .10 * g, a[2] + .02), (a[0] + .13 * g, a[1] - .28 * g, a[2] + .05), (a[0] + .03 * g, a[1] - .40 * g, a[2] + .06)], [.075 * g, .06 * g, .02], CR, n=7, sub=2)
        q.tube([(a[0] - .07 * g, a[1] - .10 * g, a[2] + .02), (a[0] - .11 * g, a[1] - .24 * g, a[2] + .05), (a[0] - .03 * g, a[1] - .34 * g, a[2] + .06)], [.06 * g, .045 * g, .018], CR, n=7, sub=2); L.append(q)
    for i, y in enumerate((-.12, .10, .30)):
        for n, x in (('G', 1), ('D', -1)):
            j = P('jambe%s%d' % (n, i), x * .5, y, .36); j.tube([(x * .48, y, .36), (x * .76, y + .06 * (i - 1), .46), (x * .92, y + .12 * (i - 1), .03)], [.065, .055, .025], RB, n=6, sub=2); L.append(j)
    return L
@modele
def nautile(): # bateau vivant : proue vers -y, banc a z = 0.34, sa coquille a rayures derriere, une feuille pour voile
    CR, OR, RO, TU = '#fff0d8', '#ff8a4a', '#d9486e', '#35c9c0'
    c = P('corps', 0, 0, 0)
    c.tour((0, 0, -.26), [(.02, 0), (.50, .04), (.80, .24), (.90, .52), (.84, .58), (.74, .54), (.66, .34), (.02, .32)], CR, bas='#ffb98a', n=28)
    for v in c.bm.verts: v.co.y *= 1.42; v.co.x *= .92
    for y in (-.62, -.2, .22, .64): # rayures qui epousent la coque
        w = math.sqrt(max(0, 1 - (y / 1.28) ** 2)) * .83
        for x in (-1, 1): c.tube([(x * w * .86, y, -.03), (x * w * 1.01, y, .14), (x * (w + .01), y, .27)], [(.05, .02), (.07, .02), (.05, .02)], OR, n=6, sub=2)
    # la coquille : une spirale qui s'enroule derriere le siege
    n = 26; pts, rs = [], []
    for i in range(n + 1):
        t = i / n; a = -1.2 + t * 8.2; r = .47 * (1 - t) ** .8 + .03; pts.append((0, 1.02 + C(a) * r, .62 + S(a) * r)); rs.append((.30 * (1 - t) + .06, .23 * (1 - t) + .05))
    for i in range(0, n, 2): c.tube(pts[i:i + 3], rs[i:i + 3], RO if i // 2 % 2 else CR, n=12, haut=(1, 0, 0), sub=2)
    # la frimousse
    for x in (-1, 1):
        c.boule((x * .30, -1.17, .34), (.15, .11, .17), '#fffaf0', sub=3); c.boule((x * .285, -1.27, .34), (.085, .035, .10), '#2a1622', sub=2); c.boule((x * .315, -1.30, .385), (.03, .014, .032), '#ffffff', sub=1); c.boule((x * .47, -1.08, .20), (.075, .05, .05), '#ff9fae', sub=1)
    c.tube([(-.10, -1.27, .19), (0, -1.295, .155), (.10, -1.27, .19)], [.016, .024, .016], '#7c2230', n=6, sub=2)
    for i, x in enumerate((-.34, -.12, .12, .34)): c.tube([(x, -1.14, .02), (x * 1.25, -1.42, -.04), (x * 1.5, -1.60, .08 + .05 * (i % 2)), (x * 1.45, -1.64, .20)], [.075, .06, .045, .02], '#ffb0a0', n=7, sub=3)
    v = P('voile', 0, .62, .34); v.tube([(0, .62, .30), (0, .60, 1.2), (0, .66, 2.15)], [.05, .04, .025], '#a8645a', n=7, sub=3)
    N = 9; A = []
    for i in range(N + 1):
        t = i / N; w = math.sin(min(1, t * 1.02) * math.pi) ** .7 * .62 + .02; z = .85 + t * 1.35; A.append([(x * w, .54 - .22 * (1 - x * x) * math.sin(t * 3.14), z) for x in (-1, -.5, 0, .5, 1)] + [(x * w, .57 - .22 * (1 - x * x) * math.sin(t * 3.14), z) for x in (1, .5, 0, -.5, -1)])
    deo_peau(v, A, None, peint=lambda i, j: lin('#ffffff') if j in (2, 7) else lin(TU if i % 3 else '#8fe8d8'))
    return [c, v]
