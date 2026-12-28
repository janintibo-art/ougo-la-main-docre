# Terre 6, le Desert des Os qui chantent : le decor (cotes, arbres-pots, sable, village Cotelette-les-Dunes). Charge par modeles.py.
# Emprunte aux fichiers du volcan : VO_dbrin, VO_dneuf, VO_dteinte, et la pate a modeler vop_oeuf, vop_tige, vop_union, vop_moins, vop_sculpte.
DE_dOS, DE_dOSB, DE_dCREUX, DE_dSABLE, DE_dSABLEB, DE_dROC, DE_dROCB = '#fff3d6', '#e8c79a', '#b98a6a', '#ffc65a', '#f09a52', '#e0704a', '#8a3f56'
DE_dTURQ, DE_dMENTHE, DE_dROSE, DE_dBLEU, DE_dOR, DE_dENCRE, DE_dCORAIL, DE_dMAUVE = '#3fe0d0', '#8ff0c0', '#ff7ab8', '#4aa8ff', '#ffd166', '#2a1622', '#ff7d5e', '#b98ae0'
def DE_dos(s, a, b, r, R, col=DE_dOS, bas=DE_dOSB, cote=(1, 0, 0), n=8, sub=2, tetes=2, ventre=.8): # os aux bouts en coeur, de a vers b ; cote : ou s'ecartent les deux bosses
    a, b = V(a), V(b); d = (b - a).normalized(); u = V(cote); u = (u - d * u.dot(d)).normalized()
    s.tube([a, (a + b) / 2, b], [r * 1.12, r * ventre, r * 1.12], col, bas=bas, n=n, sub=sub, haut=tuple(d.cross(u)))
    for p, e in ((a, -1), (b, 1))[2 - tetes:]:
        for c in (-1, 1): s.boule(p + d * e * R * .45 + u * c * R * .72, R, col, bas=bas, sub=1 if R < .07 else 2)
def DE_dcotele(s, p, r, k, col, creux, rot=(0, 0, 0), h=5, amp=.13): # boule a k cotes, comme un cactus ou une courge
    r = r if isinstance(r, tuple) else (r, r, r); n = 2 * k; vs = []; prec = None; m = Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))); c1, c2 = lin(col), lin(creux)
    def pt(x, y, z, t): v = s.bm.verts.new(m @ V((x * r[0], y * r[1], z * r[2]))); v[s.col] = (*mix(c2, c1, t), 1); return v
    bout = [pt(0, 0, z * .93, .5) for z in (-1, 1)]
    for i in range(h):
        t = -1.5708 + (i + .8) / (h + .6) * 3.1416; an = [pt(C(a) * C(t) * q, S(a) * C(t) * q, S(t), (.55 + .45 * (S(t) * .5 + .5)) * (1 if j % 2 else .25)) for j in range(n) for a, q in ((j * 6.2832 / n, 1 if j % 2 else 1 - amp * 1.6),)]
        for j in range(n): s.bm.faces.new((prec[j], prec[(j + 1) % n], an[(j + 1) % n], an[j]) if prec else (an[(j + 1) % n], an[j], bout[0]))
        prec = an
    for j in range(n): s.bm.faces.new((prec[j], prec[(j + 1) % n], bout[1]))
    return m
def DE_deventail(s, m, R, col, creux, bord, k=7, ouv=2.05, rayons=(.42, .78), ep=.05, pli=.05, forme=lambda q, t: 0, dent=.90): # feuille ou coquille plissee : charniere a l'origine, elle s'ouvre vers +Y, dessus vers +Z ; k plis
    n = 2 * k + 1; c = [lin(creux), lin(col), lin(bord)]
    def pt(q, i, dz, cl): a = (i / (n - 1) * 2 - 1) * ouv; f = q * R * (1 if i % 2 else 1 - (1 - dent) * q); v = s.bm.verts.new(m @ V((S(a) * f, C(a) * f, forme(q, a) * R + (pli * q * (1 if i % 2 else -1)) * R + dz))); v[s.col] = (*cl, 1); return v
    T = [[pt(q, i, 0, mix(c[0], c[1], (.95 if i % 2 else .35) * (.55 + .45 * q))) for i in range(n)] for q in rayons]; B = [[pt(q, i, -ep, mix(c[0], c[1], .15)) for i in range(n)] for q in rayons]
    e = [pt(1, i, -ep / 2, c[2] if i % 2 else mix(c[1], c[2], .4)) for i in range(n)]; t0, b0 = pt(0, 0, 0, c[0]), pt(0, 0, -ep, c[0]); T.append(e); B.append(e); L = len(T); f = s.bm.faces.new
    for i in range(n - 1):
        f((t0, T[0][i], T[0][i + 1])); f((b0, B[0][i + 1], B[0][i]))
        for j in range(L - 1): f((T[j][i], T[j + 1][i], T[j + 1][i + 1], T[j][i + 1])); f((B[j][i + 1], B[j + 1][i + 1], B[j + 1][i], B[j][i]))
    for i in (0, n - 1):
        f((t0, b0, B[0][i], T[0][i]))
        for j in range(L - 1): f((T[j][i], B[j][i], B[j + 1][i], T[j + 1][i]) if j < L - 2 else (T[j][i], B[j][i], e[i]))
def DE_drepere(p, d, haut=(0, 0, 1)): # repere pose en p, +Y le long de d, +Z au plus pres de haut
    y = V(d).normalized(); x = y.cross(V(haut)).normalized(); z = x.cross(y); m = Matrix((x, y, z)).transposed().to_4x4(); m.translation = V(p); return m
def DE_dcristal(s, p, r, h, tons, bas, rot=(0, 0, 0), n=6, pointe=.36): # cristal aux aretes nettes : une nuance par face
    vs = []; prec = None
    for q, z in ((.70, 0), (1, h * .20), (.90, h * (1 - pointe)), (.10, h * .985)):
        an = [s.bm.verts.new((C(a) * r * q, S(a) * r * q, z)) for i in range(n) for a in (i * 6.2832 / n + .06, (i + 1) * 6.2832 / n - .06)]; vs += an; m = len(an)
        for i in range(m if prec else 0): s.bm.faces.new((prec[i], prec[(i + 1) % m], an[(i + 1) % m], an[i]))
        prec = an
    c = s.bm.verts.new((0, 0, h)); vs.append(c); s.bm.faces.new(vs[:m][::-1])
    for i in range(m): s.bm.faces.new((prec[i], prec[(i + 1) % m], c))
    for i, v in enumerate(vs): v[s.col] = (*mix(lin(bas), lin(tons[(i % m) // 2 % len(tons)]), .1 + 1.3 * v.co.z / h), 1)
    bmesh.ops.transform(s.bm, matrix=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), verts=vs)
def DE_dcailloux(s, L, tons=(DE_dROC, DE_dSABLEB, '#ffb27a'), bas=DE_dROCB, sub=2): # petits galets au pied des choses : (x, y, rayon)
    for i, (x, y, r) in enumerate(L): s.boule((x, y, r * .30), (r, r * .88, r * .70), tons[i % len(tons)], bas=bas, rot=(0, 0, x * 3), sub=sub)

@modele
def cotegeante(): # grande cote plantee, en croissant vers -Y ; repetee 40 fois
    b = P('cote'); n0 = len(b.bm.verts); c = V((0, -4.58, 2.8)); A = [-.62 + i / 8 * 2.09 for i in range(9)]
    b.tube([c + V((0, 5.2 * C(a), 5.92 * S(a))) for a in A], [(.44 - .034 * i, .50 - .036 * i) for i in range(9)], DE_dOS, bas='#f0cc98', n=12, sub=3, haut=(1, 0, 0), bruit=.07, freq=.7)
    for v in VO_dneuf(b, n0): # le creux de la cote est plus sombre
        d = v.co - c; t = 1 - math.hypot(d.y / 5.2, d.z / 5.92); q = v[b.col]; v[b.col] = (*mix(tuple(q[:3]), lin('#d79a76'), min(.6, t * 14)), 1)
    b.boule((0, .02, 0), (.66, .62, .34), DE_dOSB, bas=DE_dCREUX, sub=2); return [b]
@modele
def vertebregeante(): # vertebre a demi enfouie : un tambour, un anneau, trois bosses
    b = P('vertebre'); O, T = vop_oeuf, vop_tige
    f = vop_union([O((0, .02, 1.45), (.80, .50, .62)), T((0, .05, 1.8), (0, .12, 2.10), .36, .32), (O((-.24, .12, 2.27), (.31, .31, .31)), .16), (O((.24, .12, 2.27), (.31, .31, .31)), .16)] + [T((x * .5, 0, 1.42), (x * 1.25, .05, 1.30), .27, .24) for x in (-1, 1)] + [O((x * 1.38, .05, 1.30), (.32, .34, .33)) for x in (-1, 1)], .22)
    f = vop_moins(f, T((0, -1, 1.62), (0, 1, 1.62), .25, .25), .14)
    vop_sculpte(b, f, (-1.9, -.75, .75), (1.9, .75, 2.8), .135, DE_dOS, lambda p, n: ('#a8605e', .9) if math.hypot(p.x, p.z - 1.62) < .31 else None, bas='#efd0a2')
    n0 = len(b.bm.verts); b.tour((0, 0, .48), [(.40, -.58), (.74, -.68), (.93, -.80), (1.08, -.72), (1.06, -.50), (.92, -.15), (.92, .15), (1.06, .50), (1.08, .72), (.93, .80), (.74, .68), (.40, .58)], DE_dOS, rot=(1.5708, 0, 0), n=22, bas=DE_dOSB, bruit=.04, freq=1.5)
    VO_dteinte(b, VO_dneuf(b, n0), lambda p: '#e79a86' if abs(p.y) < .72 and math.hypot(p.x, p.z - .48) < .80 else None); return [b]
@modele
def palmos(): # arbre du desert : pots empiles, feuilles rondes plissees ; repete 90 fois
    b = P('arbre'); z = -.12; ax = lambda z: .16 * S(z * 1.55) - .02 * z; h = .65
    for i in range(6):
        r = .43 - i * .032; c = (DE_dOS, '#f2935a')[i % 2]; n0 = len(b.bm.verts)
        b.tour((ax(z), 0, z), [(r * .60, 0), (r * .92, h * .42), (r * 1.10, h * .82), (r * 1.04, h * .98), (r * .60, h * .93)], c, rot=(0, .16 * C(z * 1.55), 0), n=10, bas=('#e2ab7c', '#a84f52')[i % 2]); z += h * .92
    x = ax(z); b.boule((x, 0, z + .06), (.30, .30, .26), '#2fa99a', bas='#a84f52', sub=2)
    for i in range(8):
        haut = i > 4; a = (i * 1.2566 + .35) if not haut else (i - 5) * 2.0944 - .5; e = (.62 if i == 5 else .92) if haut else .20 + .12 * (i % 2); d = V((C(a) * C(e), S(a) * C(e), S(e))); p = V((x, 0, z + .10)); q = p + d * (.42 if haut else .50) + V((0, 0, .10)); R = .88 if haut else 1.0
        col, creux, bord = ((DE_dTURQ, '#168a94', DE_dMENTHE), (DE_dMENTHE, '#2fae9c', '#e4ffd0'), (DE_dROSE, '#c23f86', '#ffc0dc'))[2 if i == 5 else i % 2]
        VO_dbrin(b, [p, p + (q - p) * .5 + V((0, 0, .06)), q + d * R * .3], [.075, .06], '#2fa99a', bas='#1f7f86', n=4)
        DE_deventail(b, DE_drepere(q, d), R, col, creux, bord, k=8, forme=(lambda q, t: -.34 * q * q) if not haut else (lambda q, t: -.12 * q * q), pli=.045, dent=.93)
    for i in range(4): a = i * 1.5708 + .9; b.boule((x + C(a) * .30, S(a) * .30, z - .02), .125, ('#ffb03a', DE_dCORAIL)[i % 2], bas='#d94a5e', sub=1)
    return [b]
@modele
def cactusrond(): # trois boules potelees et une fleur ; repete 60 fois
    b = P('cactus'); G, K = '#5fdc9a', '#1f8f86'; T = [((0, 0, .42), (.54, .54, .50), 8, (0, 0, .2)), ((-.05, .02, 1.02), (.36, .36, .34), 7, (0, -.12, 0)), ((.50, -.06, .82), (.23, .23, .24), 6, (0, .5, 0))]
    for i, (p, r, k, ro) in enumerate(T):
        m = DE_dcotele(b, p, r, k, (G, '#7fe8a4', '#a4f0a0')[i], K, rot=ro)
        for j in range(k):
            for t in ((-.05, .62) if i < 2 else (.35,)):
                a = (2 * j + 1) * 3.1416 / k; d = V((C(a) * C(t), S(a) * C(t), S(t))); q = V((d.x * r[0], d.y * r[1], d.z * r[2])); VO_dbrin(b, [m @ (q * .97), m @ (q + d * .085)], [.030], '#fff6d0', bas='#fff6d0')
    for x, z, u, c, c2, g, o in ((-.09, 1.35, 1.0, DE_dROSE, '#ffb8dc', 7, 0), (.62, 1.04, .55, '#ffd84a', '#fff0a0', 5, .45)):
        m = Matrix.LocRotScale(V((x, 0, z)), Euler((-.25, o, 0)), V((u, u, u)))
        for i in range(g): a = i * 6.2832 / g; w = V((C(a), S(a), 0)); VO_dbrin(b, [m @ (w * .05), m @ (w * .15 + V((0, 0, .09))), m @ (w * .25 + V((0, 0, .12))), m @ (w * .32 + V((0, 0, .10))), m @ (w * .35 + V((0, 0, .08)))], [(.05 * u, .03 * u), (.090 * u, .04 * u), (.095 * u, .04 * u), (.055 * u, .025 * u)], c, n=5)
        b.boule(m @ V((0, 0, .09)), (.085 * u, .085 * u, .07 * u), '#fff0a0' if u == 1 else DE_dCORAIL, bas='#ffb03a', sub=1)
    return [b]
@modele
def rocsable(): # rocher en crepes empilees, de travers
    b = P('roc'); z = -.42
    for i, (x, y, r, h, c, d) in enumerate(((0, 0, .98, .40, '#c9583f', DE_dROCB), (.06, .05, .84, .26, '#ffb765', '#d9694a'), (-.04, .02, 1.0, .34, DE_dROC, '#a34850'), (-.10, .06, .86, .18, '#ffd9a0', '#e58a58'), (-.16, .02, .93, .30, '#ee8657', '#b24f50'), (-.24, .08, .64, .22, '#ffc474', '#dc7550'))):
        n0 = len(b.bm.verts); r *= .94; b.tour((x, y, z), [(r * .72, 0), (r * .95, h * .20), (r, h * .52), (r * .93, h * .84), (r * .72, h * 1.03), (r * .30, h * 1.08)], c, bas=d, n=20, bruit=.17, freq=1.15, rot=(.05 * S(i * 2.1), .07 * C(i * 1.7), i))
        for v in VO_dneuf(b, n0): v.co.y = y + (v.co.y - y) * .86
        z += h * .88
    DE_dcailloux(b, ((.62, -.74, .23), (.88, -.52, .13), (-.80, .70, .17)), ('#ffb765', DE_dROC, '#ee8657')); return [b]
@modele
def herbesable(): # touffe seche doree, deux plumets mauves ; repetee 2 600 fois
    b = P('herbe')
    for i in range(5): a = i * 1.2566 + .3; h = (.24, .16, .21, .15, .19)[i]; d = (.14, .19, .16, .20, .17)[i]; VO_dbrin(b, [(C(a) * .03, S(a) * .03, -.05), (C(a) * d * .5, S(a) * d * .5, h * .78), (C(a) * d, S(a) * d, h)], [(.040, .015), (.034, .013)], ('#ffdc78', '#ffc24e', '#ffe79a')[i % 3], bas='#d9803f')
    for x, y, h, c in ((.05, .02, .36, '#c79af0'), (-.05, -.03, .29, '#e6a4e0')): VO_dbrin(b, [(x * .3, y * .3, -.04), (x, y, h * .50), (x * 1.5, y * 1.5, h * .68), (x * 2.4, y * 2.4, h)], [.012, .012, .036], c, bas='#c9764a')
    return [b]
@modele
def fleursable(): # cinq etoiles a ras du sable ; repetees 260 fois
    b = P('fleur')
    for i, (x, y, h, r, c, c2) in enumerate(((0, .02, .29, .150, DE_dROSE, '#ffd0e6'), (.21, -.07, .19, .135, '#fffaf0', '#ffc2de'), (-.20, -.10, .15, .135, '#ff9ccb', '#ffe0ee'), (.10, .22, .17, .125, '#fffaf0', '#ffc2de'), (-.15, .18, .22, .130, '#ff5fa6', '#ffc0dc'))):
        VO_dbrin(b, [(x * .35, y * .35, -.04), (x, y, h)], [.016], '#3fae98'); m = Euler((-y * .8 + .22, x * .9, i * .5)).to_matrix(); o = V((x, y, h))
        for k in range(5): a = k * 1.2566; w = V((C(a), S(a), 0)); n0 = len(b.bm.verts); VO_dbrin(b, [o + m @ (w * r * .10), o + m @ (w * r * .55 + V((0, 0, r * .16))), o + m @ (w * r + V((0, 0, r * .30)))], [(r * .15, r * .07), (r * .30, r * .09)], c); VO_dteinte(b, VO_dneuf(b, n0)[-1:], lambda p: c2)
        VO_dbrin(b, [o - m @ V((0, 0, .01)), o + m @ V((0, 0, r * .16)), o + m @ V((0, 0, r * .34))], [r * .14, r * .20], '#ffd23f')
    for a in (.9, 3.0, 5.0): VO_dbrin(b, [(C(a) * .04, S(a) * .04, -.03), (C(a) * .16, S(a) * .16, .09), (C(a) * .30, S(a) * .30, .06)], [(.035, .012), (.045, .012)], '#7fe0a8', bas='#2f9f90')
    return [b]
@modele
def rosesable(): # rose des sables : petales mineraux ouverts, au bord clair
    b = P('rose'); q = random.Random(3)
    for k, (m, d, R, t, z, c, e) in enumerate(((7, .275, .23, .52, .10, '#f4808e', '#b84a72'), (6, .185, .215, .92, .19, '#ff9c8c', '#cf5f7c'), (4, .095, .175, 1.22, .27, '#ffb79c', '#e27a84'), (2, .035, .125, 1.45, .32, '#ffd0b4', '#ee9490'))):
        for i in range(m):
            a = (i + k * .45) * 6.2832 / m + q.uniform(-.09, .09); r = R * q.uniform(.93, 1.08); o = V((C(a) * d, S(a) * d, z)); n0 = len(b.bm.verts)
            b.tour(o, [(r * .55, -.030), (r * .90, -.022), (r, .002), (r * .90, .024), (r * .5, .020)], c, rot=(0, -t + q.uniform(-.10, .10), a), n=12, bas=e, bruit=.03, freq=6)
            VO_dteinte(b, VO_dneuf(b, n0)[24:36], lambda p: '#ffe9d4')
    b.boule((0, 0, .03), (.30, .30, .13), '#d9607a', bas='#a8486a', sub=2); return [b]
@modele
def coquillage(): # petite coquille Saint-Jacques couchee, sa perle a cote
    b = P('coquillage'); m = Matrix.LocRotScale(V((0, -.065, .02)), Euler((.80, 0, 0)), V((1, 1, 1)))
    DE_deventail(b, m, .215, '#ffb0a0', '#e8607e', '#fff0dc', k=7, ouv=1.12, rayons=(.35, .74), ep=.03, pli=.028, forme=lambda q, t: .36 * S(min(1, q * 1.02) * 3.0) ** .8 * C(t * .75) if 0 < q < 1 else 0, dent=.96)
    b.boule((0, -.065, .02), (.06, .032, .032), '#ffd9c0', bas='#e8607e', sub=1); b.boule((.10, -.105, .025), .034, '#fff8ee', bas='#d9b8f0', sub=1); return [b]
@modele
def galetbord(): # trois galets plats, 0.90 de large : un bout de margelle
    b = P('galet')
    for i, (x, w, d, h, c, t) in enumerate(((-.305, .150, .165, .110, '#f7c08a', .10), (.005, .165, .175, .122, '#ea8a62', -.06), (.310, .145, .155, .104, '#ffd9a8', .05))):
        vs = []; A = [s for s in ((.78, 0), (1, .45), (.72, .92))]; prec = None
        for q, z in A:
            an = [b.bm.verts.new((C(a) * w * q, S(a) * d * q, z * h)) for a in (j * .7854 + .39 for j in range(8))]; vs += an
            for j in range(8 if prec else 0): b.bm.faces.new((prec[j], prec[(j + 1) % 8], an[(j + 1) % 8], an[j]))
            prec = an
        for r, z in ((vs[:8][::-1], 0), (prec, h)): v = b.bm.verts.new((0, 0, z)); vs.append(v); [b.bm.faces.new((r[j], r[(j + 1) % 8], v)) for j in range(8)]
        b.fin(vs, c, bas='#b8586a', mat=Matrix.LocRotScale(V((x, 0, 0)), Euler((0, 0, t)), V((1, 1, 1))))
    return [b]
@modele
def huttecote(): # maison du village : peaux tendues entre huit cotes
    b = P('hutte'); f = P('flamme'); L = [(-.15, 1.98), (.35, 2.0), (.95, 1.90), (1.55, 1.62), (2.10, 1.18), (2.55, .72), (2.85, .40), (3.0, .30)]; K = .7854
    def R(z):
        for (a, r), (c, q) in zip(L, L[1:]):
            if z <= c: return r + (q - r) * (z - a) / (c - a)
        return L[-1][1]
    def peau(a, z, e=0): t = ((a + 1.5708) / K + .5) % 1; r = (R(z - .12) + R(z) * 2 + R(z + .12)) / 4 * (1 - .10 * S(t * 3.1416) * min(1, (3.1 - z) / 1.2)) + e; return V((C(a) * r, S(a) * r, z)) # la peau se creuse entre deux cotes
    T = (.02, .18, .36, .5, .64, .82, .98); Z = [-.15, .1, .4, .7, 1.0, 1.3, 1.6, 1.9, 2.2, 2.5, 2.75, 3.0]; prec = None
    for z in Z:
        an = []
        for k in range(8):
            c, d = ((DE_dCORAIL, '#c8405a'), ('#ffbe4e', '#e8794a'))[k % 2]
            for t in T: v = b.bm.verts.new(peau(-1.5708 + (k - .5 + t) * K, z)); v[b.col] = (*mix(lin(d), lin(c), .1 + z / 1.7 + .12 * noise.noise(v.co * 1.7)), 1); an.append(v)
        m = len(an)
        for i in range(m if prec else 0): b.bm.faces.new((prec[i], prec[(i + 1) % m], an[(i + 1) % m], an[i]))
        prec = an
    b.bm.faces.new(prec); b.tour((0, 0, 2.86), [(.30, 0), (.33, .10), (.2, .20)], '#8a3f56', n=14)
    for k in range(8): # les cotes, une couronne de pointes en haut
        a = -1.5708 + (k + .5) * K; u = V((C(a), S(a), 0)); h = 3.38 - .17 * (k % 2)
        b.tube([u * (R(z) + e) + V((0, 0, z)) for z, e in ((-.2, .06), (.6, .05), (1.25, .05), (1.85, .04), (2.4, .03), (2.85, .02))] + [u * .50 + V((0, 0, h))], [.15, .125, .115, .105, .095, .08, .055], DE_dOS, bas='#e0b283', n=8, sub=2, haut=tuple(u)); b.boule(u * 2.05 + V((0, 0, .02)), (.21, .21, .17), DE_dOS, bas=DE_dCREUX, sub=2)
        for i, z in enumerate((.75, 1.45, 2.05)): # coutures
            if k in (0, 7): continue
            for e in (-1, 1): w = e * .19 / R(z); b.tube([peau(a + w * .35, z + .02, .05), peau(a + w * 1.35, z - .05, .025)], [.022, .016], '#fff0c8', n=5, sub=1)
    b.tube([(C(i * K / 2) * .42, S(i * K / 2) * .42, 2.80) for i in range(17)], [.075] * 17, '#e8412f', n=6, sub=1); b.tube([(C(i * K / 2) * .62, S(i * K / 2) * .62, 2.64) for i in range(17)], [.06] * 17, DE_dTURQ, n=6, sub=1)
    # la porte : sombre, sous une peau roulee
    b.boule((0, -1.72, .60), (.56, .22, .82), '#3b1c3a', sub=3)
    b.tube([(-.50, -1.86, 0), (-.56, -1.90, .6), (-.44, -1.86, 1.14), (0, -1.86, 1.42), (.44, -1.86, 1.14), (.56, -1.90, .6), (.50, -1.86, 0)], [.085] * 7, '#fff0c8', bas='#d99a6a', n=8, sub=3, haut=(0, 1, 0))
    b.tube([(-.62, -1.86, 1.56), (0, -1.92, 1.50), (.62, -1.86, 1.56)], [.12, .14, .12], '#ffbe4e', bas='#e8794a', n=9, sub=3)
    for x in (-1, 1): b.tube([(x * .34, -2.02, 1.66), (x * .34, -2.07, 1.50), (x * .34, -1.98, 1.34)], [(.035, .02)] * 3, '#e8412f', n=5, sub=2); b.boule((x * .72, -1.86, 1.57), .10, DE_dOS, bas=DE_dOSB, sub=2)
    b.bloc((0, -2.18, .02), (1.0, .55, .16), DE_dOSB, bas=DE_dCREUX, biseau=.07)
    for k in (-1, 1, 2, -2, 3, 4, 5): # fenetres rondes, ou soleils peints
        k %= 8; a = -1.5708 + k * K; n = V((C(a), S(a), 0)); u = V((-S(a), C(a), 0))
        if k in (1, 7, 4):
            p = peau(a, 1.22); up = V((-C(a) * .33, -S(a) * .33, 1)); f.boule(p + n * .03, (.29, .11, .29), '#ffc93e', bas='#ff9a36', rot=(-.3, 0, a + 1.5708), sub=2)
            b.tube([p + (u * C(j * K) + up * S(j * K)) * .30 + n * .05 for j in range(9)], [.062] * 9, DE_dOS, bas=DE_dOSB, n=6, sub=1, haut=tuple(n))
        else:
            c = '#fff0c8' if k % 2 == 0 else '#e8412f'; b.tube([peau(a + (.03 + j * .035) * C(j * .8) / 1.6, 1.15 + (.03 + j * .035) * S(j * .8), .012) for j in range(10)], [(.036, .016)] * 10, c, n=5, sub=1, haut=tuple(n))
            for j in range(7): g = j * .8976; b.tube([peau(a + C(g) * q / 1.7, 1.15 + S(g) * q, .012) for q in (.42, .54)], [(.034, .016), (.02, .012)], c, n=5, sub=1, haut=tuple(n))
    for k in range(1, 8): # vague turquoise du bas
        b.tube([peau(-1.5708 + (k - .5 + t) * K, .42 + .07 * S(t * 12.566), .012) for t in (.07 + j * .0573 for j in range(16))], [(.018, .045)] * 16, DE_dTURQ, n=5, sub=1, haut=(0, 0, 1))
    for i, (a, r) in enumerate(((-.9, .19), (-.68, .13), (-2.22, .15), (.6, .2), (.85, .14), (2.3, .22), (2.6, .15), (3.6, .17))): b.boule((C(a) * 2.13, S(a) * 2.13, .03), (r, r * .9, r * .7), (DE_dROC, '#ffb27a', DE_dSABLEB)[i % 3], bas=DE_dROCB, sub=2)
    return [b, f]
@modele
def hamac(): # une peau rayee entre deux os, deux osselets la tiennent ouverte
    b = P('hamac'); K = ((DE_dCORAIL, '#c8405a'), ('#fff0d0', '#eab890'), (DE_dTURQ, '#1f98a0'), ('#fff0d0', '#eab890')); X = [-.86 + i * .1433 for i in range(13)]
    pos = lambda x, t: V((x, t * (.40 + .09 * (1 - (x / .86) ** 2)), .42 + .50 * (x / .86) ** 2 + (.26 - .22 * (x / .86) ** 2) * abs(t) ** 2.2))
    T = [(i, -1 + (i + u) * 2 / 7) for i in range(7) for u in (.02, .5, .98)]; m = len(T); G = []
    for dz in (0, -.045):
        G.append([[b.bm.verts.new(pos(x, t) + V((0, 0, dz))) for i, t in T] for x in X])
        for x, r in zip(X, G[-1]):
            for (i, t), v in zip(T, r): v[b.col] = (*mix(lin(K[i % 4][1]), lin(K[i % 4][0]), .25 + .75 * abs(x / .86) + (.25 if dz == 0 else -.2)), 1)
    A, B = G; f = b.bm.faces.new
    for i in range(12):
        for j in range(m - 1): f((A[i][j], A[i + 1][j], A[i + 1][j + 1], A[i][j + 1])); f((B[i][j + 1], B[i + 1][j + 1], B[i + 1][j], B[i][j]))
        for j in (0, m - 1): f((A[i][j], B[i][j], B[i + 1][j], A[i + 1][j]))
    for i in (0, 12):
        for j in range(m - 1): f((A[i][j], A[i][j + 1], B[i][j + 1], B[i][j]))
    for x in (-1, 1):
        DE_dos(b, (x * 1.14, 0, -.2), (x * 1.28, 0, 1.40), .095, .125, n=9, sub=3, tetes=1); b.tube([(x * 1.255 + C(k * .7854) * .115, S(k * .7854) * .115, 1.17) for k in range(9)], [.038] * 9, '#a5553a', n=5, sub=1)
        DE_dos(b, (x * .88, -.40, .92), (x * .88, .40, .92), .042, .062, cote=(0, 0, 1), n=7, sub=1)
        for y in (-.32, 0, .32): b.tube([(x * 1.17, y * .15, 1.16), (x * .90, y, .95)], [.020] * 2, '#a5553a', n=5, sub=1)
        DE_dcailloux(b, ((x * 1.32, -.12, .13), (x * 1.02, -.14, .10), (x * 1.16, .17, .12)))
        for i in range(5): q = pos((i - 2) * .30, x); b.tube([q, q + V((0, x * .02, -.16))], [.014, .012], '#fff0d0', n=4, sub=1); b.boule(q + V((0, x * .02, -.19)), .044, DE_dOR, bas='#e8794a', sub=1)
    b.boule((-.56, 0, .72), (.17, .27, .095), '#ffd98a', bas='#e8794a', rot=(0, .50, 0), sub=3, taches='#e8412f', tf=7, seuil=.12); return [b]
@modele
def lampecoquille(): # la coquille pend en (0.60, 0, 1.38)
    b = P('socle'); f = P('flamme'); c = V((.60, 0, 1.38)); h = (0, 1, 0)
    b.tube([(0, 0, -.25), (-.05, 0, .55), (-.09, 0, 1.35), (.03, 0, 1.98), (.34, 0, 2.17), (.60, 0, 2.04)], [.125, .09, .08, .078, .07, .062], DE_dOS, bas='#e0b283', n=9, haut=h)
    for x, z in ((.61, 2.13), (.68, 1.99)): b.boule((x, 0, z), .095, DE_dOS, bas=DE_dOSB, sub=2)
    b.boule((0, 0, .03), (.21, .21, .16), DE_dOS, bas=DE_dCREUX, sub=2); DE_dcailloux(b, ((.20, -.10, .13), (-.18, -.14, .12), (-.12, .18, .13), (.13, .19, .09)))
    for z, k in ((1.02, '#e8412f'), (1.11, DE_dTURQ), (1.20, '#e8412f')): b.tube([(-.077 + C(i * .7854) * .092, S(i * .7854) * .092, z) for i in range(9)], [.043] * 9, k, n=6, sub=1)
    b.tube([(.62, 0, 1.98), (.60, 0, 1.70)], [.022, .022], '#a5553a', n=5, sub=1)
    # nautile : un tuyau enroule qui grossit
    n = 27; P2 = []; G = []
    for i in range(n): t = i / (n - 1); a = 2.2 - (1 - t) * 11.2; r = .030 + .245 * t ** 1.55; P2.append(c + V((C(a) * r, 0, S(a) * r))); G.append((.030 + .165 * t ** 1.35, .030 + .125 * t ** 1.5))
    n0 = len(f.bm.verts); f.tube(P2, [(e, r) for e, r in G], '#ffe27a', n=12, sub=2, haut=h)
    for i, v in enumerate(VO_dneuf(f, n0)): # la couture de la spirale est rouge orange, le ventre dore
        k, a = i // 12, (i % 12) * .5236; v[f.col] = (*mix(mix(lin('#ffb52e'), lin('#ff8f3a'), .5 + .5 * S(k * 1.25)), lin('#d9402a'), max(0, abs(C(a)) * 1.9 - .95)), 1)
    d = P2[-1] - P2[-2]; f.boule(P2[-1] + d.normalized() * .07, (.105, .125, .105), '#ffd95a', sub=2)
    b.boule((.60, 0, 1.69), (.085, .085, .06), DE_dOS, bas=DE_dOSB, sub=2)
    return [b, f]
@modele
def lingeos(): # tunique, culotte et chaussette de peau sur une corde
    b = P('linge'); h = (0, 1, 0)
    for x in (-1, 1): DE_dos(b, (x * 1.08, 0, -.2), (x * 1.11, 0, 1.62), .085, .115, n=9, sub=3, tetes=1); DE_dcailloux(b, ((x * 1.18, -.10, .12), (x * .96, -.10, .10), (x * 1.08, .15, .12))); b.tube([(x * 1.108 + C(k * .7854) * .10, S(k * .7854) * .10, 1.50) for k in range(9)], [.032] * 9, '#a5553a', n=5, sub=1)
    corde = lambda x: 1.50 - .16 * (1 - (x / 1.15) ** 2); b.tube([(x, 0, corde(x)) for x in (-1.1, -.7, -.3, 0, .3, .7, 1.1)], [.022] * 7, '#a5553a', n=5, sub=2)
    z = corde(-.62) + .02; k = dict(bas='#e0602f', taches='#7a2d1c', tf=5, seuil=.16) # la tunique tachetee
    b.tube([(-.62, 0, z), (-.62, -.02, z - .18), (-.62, -.03, z - .42), (-.62, 0, z - .68)], [(.15, .045), (.17, .06), (.19, .07), (.27, .06)], '#ff9c2e', n=14, sub=3, haut=h, **k)
    b.tube([(-.72, 0, z - .03), (-.86, -.01, z - .14), (-.95, 0, z - .24)], [(.09, .04), (.09, .045), (.10, .045)], '#ff9c2e', n=9, sub=2, haut=h, **k)
    for i in range(6): x = -.62 + (i - 2.5) * .095; b.tube([(x, 0, z - .66), (x * 1.0 + (i - 2.5) * .01, 0, z - .83)], [(.06, .04), (.012, .012)], '#ff9c2e', bas='#e0602f', n=6, sub=1, haut=h)
    z = corde(.05); b.tube([(-.20, 0, z), (.05, -.01, z - .02), (.30, 0, z)], [.052, .06, .052], '#fff0d0', n=7, sub=2) # la culotte
    b.boule((.05, 0, z - .17), (.26, .07, .19), DE_dTURQ, bas='#1f98a0', sub=3)
    for x in (-1, 1): b.tube([(.05 + x * .13, 0, z - .18), (.05 + x * .17, 0, z - .38)], [(.125, .06), (.13, .06)], DE_dTURQ, bas='#1f98a0', n=10, sub=2, haut=h); b.tube([(.05 + x * .06, -.0, z - .40), (.05 + x * .28, -.0, z - .40)], [.045, .045], '#fff0d0', n=6, sub=1)
    b.boule((.05, -.065, z - .13), (.07, .025, .07), DE_dROSE, sub=2)
    z = corde(.68) + .02; b.tube([(.66, 0, z), (.66, -.01, z - .22), (.67, -.02, z - .42), (.78, -.02, z - .53), (.90, -.01, z - .55)], [(.09, .06), (.088, .06), (.10, .065), (.105, .065), (.085, .06)], DE_dROSE, n=10, sub=3, haut=h); n0 = len(b.bm.verts) # la chaussette
    for i, d in enumerate((.10, .20, .30)): b.tube([(.565, -.005, z - d), (.66, -.075, z - d), (.755, -.005, z - d)], [.022] * 3, '#fff0d0', n=5, sub=2); b.tube([(.565, 0, z - d), (.66, .06, z - d), (.755, 0, z - d)], [.022] * 3, '#fff0d0', n=5, sub=2)
    b.tube([(.555, 0, z - .01), (.66, 0, z - .015), (.765, 0, z - .01)], [(.05, .07)] * 3, '#fff0d0', n=8, sub=1, haut=(0, 0, 1)); b.boule((.93, -.01, z - .55), (.075, .07, .09), '#fff0d0', sub=2)
    for x in (-.70, -.54, -.10, .20, .62, .70): zz = corde(x); b.tube([(x, -.055, zz - .06), (x, -.03, zz + .07)], [.024, .020], DE_dOS, n=5, sub=1, haut=h)
    return [b]
@modele
def jarre(): # panse rayee, couvercle en coquille
    b = P('jarre'); p = lisse([(.20, 0), (.34, .14), (.405, .34), (.34, .54), (.21, .645), (.20, .69), (.25, .73)], 4); n0 = len(b.bm.verts); b.tour((0, 0, 0), p, '#f08a52', bas='#b8505a', n=28)
    r = lambda z: next(a[0] + (c[0] - a[0]) * (z - a[1]) / (c[1] - a[1]) for a, c in zip(p, p[1:]) if z <= c[1])
    def anneau(z, e, c, w=lambda a: 0, m=33): b.tube([(C(a) * (r(z + w(a)) + .003), S(a) * (r(z + w(a)) + .003), z + w(a)) for a in (i * 6.2832 / (m - 1) for i in range(m))], [(.016, e)] * m, c, n=6, sub=1)
    anneau(.10, .030, DE_dOS); anneau(.19, .024, DE_dTURQ); anneau(.35, .026, DE_dOS, lambda a: .045 * (abs((a * 9 / 6.2832) % 1 * 2 - 1) * 2 - 1), 37); anneau(.51, .024, DE_dTURQ); anneau(.575, .024, DE_dOS)
    for i in range(9): a = (i + .5) * 6.2832 / 9; b.boule((C(a) * .412, S(a) * .412, .355), (.030, .030, .030), '#e8412f', sub=1)
    for x in (-1, 1): b.tube([(x * .20, 0, .665), (x * .36, 0, .675), (x * .385, 0, .56), (x * .32, 0, .50)], [.038, .04, .038, .032], DE_dOS, bas=DE_dOSB, n=8, haut=(0, 1, 0))
    DE_dcotele(b, (0, 0, .722), (.30, .30, .125), 10, '#ffc0b8', '#e8708e', h=4, amp=.08); b.tube([(C(i * .3927) * .272, S(i * .3927) * .272, .705) for i in range(17)], [.030] * 17, '#ffe9d4', n=6, sub=1); b.tube([(.10, .02, .82), (.03, .09, .85), (-.06, .03, .865), (0, -.04, .885), (.035, .01, .91)], [.055, .055, .048, .038, .016], '#ffe0cc', bas='#ff9aa8', n=7, sub=3); return [b]
@modele
def osselet(): # osselets et cailloux epars ; repetes 60 fois
    b = P('os')
    for x, y, a, l, r in ((-.06, .06, .5, .19, .048), (.16, -.20, -.75, .10, .036)):
        u = V((C(a), S(a), 0)); v = V((-S(a), C(a), 0)); p = V((x, y, r * .9)); b.tube([p - u * l, p + u * l], [r * .62] * 2, DE_dOS, bas=DE_dOSB, n=5, sub=1)
        for e in (-1, 1):
            for c in (-1, 1): b.boule(p + u * e * l * 1.12 + v * c * r * .85, r * 1.15, DE_dOS, bas=DE_dOSB, sub=1)
    for x, y, r, c in ((-.27, -.17, .080, '#ea8a62'), (.30, .13, .070, '#ffcf96'), (-.13, -.28, .045, DE_dROC)): b.boule((x, y, r * .4), (r, r * .85, r * .7), c, bas=DE_dROCB, sub=1)
    return [b]
@modele
def cristalorange(): # grappe d'ambre de la grotte
    b = P('socle'); f = P('flamme'); T = ('#ffb03a', '#ff8a24', '#f2641e')
    for x, y, r, c in ((0, .05, .40, '#7a4a78'), (.38, -.10, .26, '#96608a'), (-.36, -.12, .28, '#8a5684'), (.10, -.34, .24, '#a06e94'), (-.22, .32, .27, '#7a4a78'), (.30, .30, .22, '#96608a')): b.boule((x, y, .04), (r, r * .92, r * .75), c, bas='#43264e', sub=3 if r > .3 else 2, bruit=.05, freq=3)
    for x, y, r, h, rx, ry in ((0, .04, .215, 1.42, .02, .05), (.20, -.06, .155, 1.02, .16, .40), (-.20, -.02, .165, 1.12, .08, -.36), (.04, -.22, .125, .74, .52, .10), (-.08, .24, .13, .80, -.46, -.12)): DE_dcristal(f, (x, y, .02), r, h, T, '#c93038', rot=(rx, ry, 0))
    for x, y, r, h, rx, ry in ((.44, -.20, .075, .42, .45, .62), (-.44, -.18, .08, .46, .35, -.62), (.30, .30, .08, .44, -.5, .5), (-.20, -.36, .065, .34, .75, -.25)): DE_dcristal(f, (x, y, .05), r, h, T, '#c93038', rot=(rx, ry, 0), n=5)
    return [b, f]
@modele
def arbremort(): # bois flotte ; un oiseau rond dort sur la branche de gauche
    b = P('arbre'); K, KB, G = '#fbead2', '#c08a94', '#c9a0a0'; tr = [(.05, 0, -.25), (.10, .02, .30), (-.10, .05, .85), (.06, -.03, 1.35), (.30, .02, 1.80), (.20, .05, 2.25), (-.02, .02, 2.52)]; r = [.30, .215, .185, .165, .125, .085, .03]
    b.tube(tr, r, K, bas=KB, n=12, sub=4, haut=(0, 1, 0), bruit=.03, freq=3)
    for pts, rs in (([(-.06, .03, .92), (-.40, -.02, 1.12), (-.78, -.04, 1.20), (-1.08, 0, 1.38), (-1.16, .04, 1.66), (-1.02, .04, 1.78)], [.125, .10, .088, .07, .045, .015]), ([(.26, 0, 1.70), (.60, -.08, 1.74), (.88, -.05, 1.98), (.86, 0, 2.24), (.70, 0, 2.28)], [.10, .08, .06, .04, .014]), ([(-.05, .04, .70), (.32, -.06, .82), (.55, -.10, 1.06)], [.09, .065, .02]), ([(.86, -.05, 1.92), (1.08, -.10, 1.94), (1.20, -.10, 2.06)], [.045, .035, .012]), ([(.22, .04, 2.12), (.02, .20, 2.24), (-.18, .24, 2.20)], [.055, .04, .012])): b.tube(pts, rs, K, bas='#e0b8a8', n=9, sub=3, haut=(0, 1, 0))
    for i in range(6): a = i * 1.047 + .3; l = (.66, .52, .60)[i % 3]; b.tube([(.08 + C(a) * .10, S(a) * .10, .34), (.05 + C(a) * .32, S(a) * .32, .10), (.05 + C(a + .25) * l, S(a + .25) * l, -.08)], [.12, .095, .03], K, bas=KB, n=8, sub=2)
    A = [V(p) for p in tr] # les fibres du bois tournent autour du tronc
    for ph in (3.6, 5.2, 1.4): b.tube([A[i] + V((C(ph + i * .55), S(ph + i * .55), 0)) * r[i] * 1.0 for i in range(1, 5)], [.012, .022, .022, .010], G, n=5, sub=3)
    b.boule((.02, -.165, 1.06), (.085, .04, .115), '#7a4a5c', sub=2); b.tube([(.02 + C(k * .7854) * .095, -.175, 1.06 + S(k * .7854) * .125) for k in range(9)], [.028] * 9, K, bas='#e0b8a8', n=5, sub=1)
    O, u = V((-.72, -.05, 1.545)), 1.34; o = lambda x, y, z: O + V((x, y, z)) * u; R = lambda *r: tuple(q * u for q in r) # l'oiseau
    b.boule(O, R(.225, .230, .210), DE_dROSE, bas='#e0508f', sub=3); b.boule(o(0, -.082, -.040), R(.172, .172, .150), '#ffe3d0', sub=3)
    for x in (-1, 1):
        b.tube([o(x * .095 - .042, -.222, .052), o(x * .095, -.236, .022), o(x * .095 + .042, -.216, .052)], [.0135 * u] * 3, DE_dENCRE, n=5, sub=2)
        b.tube([o(x * .195, .01, .05), o(x * .235, .06, -.06), o(x * .185, .17, -.12)], [R(.03, .05), R(.035, .085), R(.015, .02)], '#d9428a', n=8, sub=2, haut=(0, 0, 1)); b.tube([o(x * .07, -.02, -.19), o(x * .07, -.10, -.215)], [.022 * u, .018 * u], '#ffb02e', n=5, sub=1)
    b.tube([o(0, -.21, .005), o(0, -.30, -.022)], [.040 * u, .012 * u], '#ffb02e', n=6, sub=1); b.tube([o(0, .16, -.02), o(0, .36, .03)], [R(.06, .025), R(.075, .015)], '#d9428a', n=7, sub=2)
    for d, h in ((-.05, .08), (0, .12), (.05, .08)): VO_dbrin(b, [o(d * .4, 0, .19), o(d, .02, .21 + h * .5), o(d * 2, .06, .21 + h)], [.028 * u, .024 * u], '#e0508f', n=4)
    return [b]
@modele
def arcos(): # entree du village : deux cotes nouees d'un ruban
    b = P('arche'); h = (0, 1, 0)
    for x in (-1, 1):
        y = x * .11; b.tube([(x * 1.95, 0, -.35), (x * 2.20, 0, .9), (x * 2.20, 0, 2.05), (x * 1.72, y * .5, 3.15), (x * .72, y, 3.80), (x * -.38, y, 4.02)], [(.29, .27), (.25, .22), (.24, .20), (.21, .18), (.17, .15), (.09, .09)], DE_dOS, bas='#e6bc8c', n=11, sub=4, haut=h)
        b.boule((x * -.40, y, 4.02), .125, DE_dOS, sub=2); b.boule((x * 1.97, 0, .04), (.42, .38, .26), DE_dOS, bas=DE_dCREUX, sub=3); DE_dcailloux(b, ((x * 2.36, -.22, .20), (x * 1.62, -.28, .17), (x * 1.98, -.42, .13), (x * 2.28, .30, .18), (x * 1.70, .32, .15)))
        for z, c in ((1.10, '#e8412f'), (1.25, DE_dOR), (1.40, DE_dTURQ)): b.tube([(x * 2.225 + C(k * .7854) * .245, S(k * .7854) * .225, z) for k in range(9)], [.062] * 9, c, n=6, sub=1)
        for i in range(2): X = x * (.98 + i * .52); z = 3.52 - i * .52; l = .26; b.tube([(X, 0, z), (X, 0, z - l)], [.018] * 2, '#a5553a', n=5, sub=1); DE_deventail(b, DE_drepere((X, .02, z - l), (0, 0, -1), (0, -1, 0)), .36, (DE_dOR, DE_dROSE)[i], '#c8405a', '#fff0dc', k=4, ouv=1.0, rayons=(.5,), ep=.08, forme=lambda q, t: .22 * S(q * 3.1) if 0 < q < 1 else 0) # coquilles qui tintent
    R, RB = DE_dCORAIL, '#c8405a' # le ruban, un noeud de chaque cote
    for i in (-1, 0, 1): b.tube([(i * .13, C(k * .7854) * .31, 3.92 + S(k * .7854) * .24) for k in range(9)], [.078] * 9, R, bas=RB, n=7, sub=1)
    for s in (-1, 1):
        y = s * .36
        for x in (-1, 1):
            b.tube([(x * .05, y, 3.94), (x * .44, y + s * .05, 4.08), (x * .86, y + s * .04, 4.02)], [(.07, .08), (.24, .12), (.25, .08)], R, bas=RB, n=10, sub=3, haut=h); b.boule((x * .66, y + s * .125, 4.05), (.17, .05, .12), RB, sub=2)
            b.tube([(x * .06, y, 3.84), (x * .30, y + s * .06, 3.44), (x * .30, y + s * .02, 3.06), (x * .50, y + s * .05, 2.74)], [(.07, .05), (.13, .045), (.15, .04), (.18, .035)], R, bas=RB, n=8, sub=3, haut=h)
        b.boule((0, y + s * .06, 3.94), (.18, .14, .19), '#ff9a72', bas=R, sub=3)
    return [b]
