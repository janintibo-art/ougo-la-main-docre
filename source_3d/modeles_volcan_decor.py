# Terre 5, le Volcan Ronron : le decor (roches, plantes, village thermal). Charge par modeles.py.
VO_DB1, VO_DB2, VO_DB3, VO_DLR, VO_DLO, VO_DLJ, VO_DIV, VO_DCO = '#6a5578', '#3d2c4c', '#a48db0', '#ff6f8f', '#ff9a4a', '#ffd36a', '#fff0cf', '#ff9fb8'
VO_DCOR, VO_DROS, VO_DOR = '#ff7d6b', '#ff9fb0', '#ffc65a'
def VO_dneuf(s, n0): return list(s.bm.verts)[n0:]
def VO_dteinte(s, vs, f): # recolore les sommets : f(position) rend une couleur ou rien
    for v in vs:
        c = f(v.co)
        if c: c = lin(c); v[s.col] = (c[0], c[1], c[2], 1)
def VO_dcache(s, n0, f): return [n0 + i for i, v in enumerate(VO_dneuf(s, n0)) if f(v.co)] # numeros des sommets noyes dans un mur
def VO_dote(s, H): L = list(s.bm.verts); bmesh.ops.delete(s.bm, geom=[L[i] for i in H], context='VERTS') # tout a la fin : enlever change l'ordre des suivants
def VO_dbrin(s, pts, rs, col, n=3, **k): # brin economique : anneaux de n points, bout pointu, pied ouvert ; rs = (largeur, epaisseur)
    A = [V(p) for p in pts]; prec = x = None; vs = []
    for i, p in enumerate(A[:-1]):
        t = (A[i + 1] - A[max(i - 1, 0)]).normalized(); x = t.cross(V((0, 0, 1))) if x is None else x - t * x.dot(t)
        if x.length < .02: x = t.cross(V((0, 1, 0)))
        x.normalize(); y = x.cross(t); r = rs[i] if isinstance(rs[i], tuple) else (rs[i], rs[i])
        an = [s.bm.verts.new(p + x * C(a) * r[0] + y * S(a) * r[1]) for a in (q * 6.2832 / n + (1.5708 if n == 3 else 0) for q in range(n))]; vs += an
        if prec:
            for q in range(n): s.bm.faces.new((prec[q], prec[(q + 1) % n], an[(q + 1) % n], an[q]))
        prec = an
    b = s.bm.verts.new(A[-1]); vs.append(b)
    for q in range(n): s.bm.faces.new((prec[q], prec[(q + 1) % n], b))
    return s.fin(vs, col, **k)
def VO_dcol(s, x, y, r, z, h, tons, bas=VO_DB2, dessus='#cdb6d2', a0=.3, rot=(0, 0, 0), n=6, joint=None, pente=(0, 0)): # colonne de basalte : une nuance par face, aretes nettes, dessus clair
    vs = []; prec = None; L = [(1.04, 0), (1, h - .12 * r - .04), (.84, h)]
    if joint: L[1:1] = [(1.02, joint - .05), (.92, joint), (1.0, joint + .05)]
    for q, zz in L:
        an = [s.bm.verts.new((C(a) * r * q, S(a) * r * q, zz + ((C(a) * pente[0] + S(a) * pente[1]) * r if zz > h - .3 else 0))) for i in range(n) for a in (a0 + i * 6.2832 / n + .07, a0 + (i + 1) * 6.2832 / n - .07)]; vs += an; m = len(an)
        if prec:
            for i in range(m): s.bm.faces.new((prec[i], prec[(i + 1) % m], an[(i + 1) % m], an[i]))
        prec = an
    c = s.bm.verts.new((0, 0, h + .02 * r)); vs.append(c)
    for i in range(m): s.bm.faces.new((prec[i], prec[(i + 1) % m], c))
    for i, v in enumerate(vs): t = min(1, .15 + 1.1 * max(v.co.z, 0) / h); v[s.col] = (*(lin(dessus) if i >= len(vs) - m - 1 else mix(lin(bas), lin(tons[(i % m) // 2 % len(tons)]), t)), 1)
    bmesh.ops.transform(s.bm, matrix=Matrix.LocRotScale(V((x, y, z)), Euler(rot), V((1, 1, 1))), verts=vs); return s
def VO_dpad(s, p, R, h, col, bas, lob=7, amp=.09, ph=0, n=30, creux=.30, rot=(0, 0, 0), clair=None, **k): # coussin lobe : bombe dessus, creux dessous
    n0 = len(s.bm.verts); s.tour((0, 0, 0), [(R * .50, h * creux), (R * .84, h * .05), (R * .99, h * .30), (R * .94, h * .62), (R * .70, h * .88), (R * .35, h)], col, n=n, bas=bas, **k); vs = VO_dneuf(s, n0)
    for v in vs: a = math.atan2(v.co.y, v.co.x); d = math.hypot(v.co.x, v.co.y) / R; f = 1 + amp * d * d * (abs(C(a * lob / 2 + ph)) * 2 - 1.3); v.co.x *= f; v.co.y *= f
    if clair: VO_dteinte(s, [v for v in vs if v.co.z > h * .80], lambda q: clair)
    bmesh.ops.transform(s.bm, matrix=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), verts=vs); return s
def VO_dpeau(p, r, d, bruit=0, freq=1): # point de la peau d'un galet (boule bosselee) dans la direction d
    d = V(d).normalized(); r = V(r); q = V([p[i] + d[i] * r[i] for i in range(3)]); n = V([d[i] / r[i] for i in range(3)]).normalized(); return q + n * noise.noise(q * freq + V((7, 3, 1))) * bruit, n
def VO_dpatte(s, p, r, col, rot=(0, 0, 0), ep=.10, sub=2): # empreinte de chat a plat (doigts vers +Y avant rotation)
    M3 = Euler(rot).to_matrix()
    for x, y, a, b in ((0, -.20, .46, .36), (-.27, -.36, .27, .24), (.27, -.36, .27, .24), (-.66, .16, .19, .25), (-.25, .52, .20, .27), (.25, .52, .20, .27), (.66, .16, .19, .25)): s.boule(V(p) + M3 @ V((x * r, y * r, 0)), (a * r, b * r, ep * r), col, rot=rot, sub=sub)
def VO_doreille(s, p, r, h, col, bas, dedans, rot=(0, 0, 0), n=10, sub=3): # oreille de chat ronde du bout, creux rose vers -Y
    m = Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))); g = lambda *q: tuple(m @ V(q))
    s.tube([g(0, 0, -h * .1), g(0, 0, h * .35), g(0, 0, h * .85)], [(r, r * .55), (r * .78, r * .42), (r * .16, r * .14)], col, bas=bas, n=n, haut=tuple(m.to_3x3() @ V((0, 1, 0))), sub=sub)
    s.tube([g(0, -r * .42, h * .08), g(0, -r * .34, h * .38), g(0, -r * .10, h * .74)], [(r * .55, r * .14), (r * .42, r * .14), (r * .08, r * .08)], dedans, n=min(n, 8), haut=tuple(m.to_3x3() @ V((0, 1, 0))), sub=min(sub, 2))

@modele
def orgue(): # orgue de basalte : colonnes serrees, joints de lave ; les deux plus hautes font des oreilles
    b = P('orgue'); q = random.Random(11); r = .255; T = []
    for j in range(-2, 3):
        for i in range(-2, 3):
            x, y = r * 1.80 * (i + j * .5), r * 1.56 * j; d = math.hypot(x, y)
            if d < 1.0: T.append((x, y, d, 3.50 if j == 0 and abs(i) == 1 else 2.9 if d < .1 else max(1.0, 3.05 - d * 1.9 + y * .35 + q.uniform(-.28, .28))))
    for i, (x, y, d, h) in enumerate(T): VO_dcol(b, x, y, r, -.25, h + .22, ['#75608a', '#9881ac', '#5c4869'], dessus=VO_DLO if i in (1, 7, 14) else '#cdb6d2', a0=math.pi / 6, rot=(-y * .05, x * .05, 0), joint=h * q.uniform(.45, .75) if h > 1.9 else None, pente=(x * 1.5, 0) if h > 3.4 else (x * .3, y * .3))
    E = sorted([t for t in T if t[2] > .7], key=lambda t: math.atan2(t[1], t[0]))
    for i, (x, y, d, h) in enumerate(E):
        X, Y, _, H = E[(i + 1) % len(E)]; u = V(((x + X) / 2, (y + Y) / 2, 0)); u *= 1 + .10 / u.length; l = min(h, H)
        if i % 2 == 0: b.tube([(u.x * 1.06, u.y * 1.06, -.1), (u.x * 1.02, u.y * 1.02, l * .4), (u.x * .97, u.y * .97, l * q.uniform(.9, 1.0))], [.16, .115, .065], '#ff5f80', bas='#ffb84a', n=5, sub=1, haut=(-u.y, u.x, 0))
    for x, y in ((0, -1), (0, 1), (.87, .5), (-.87, -.5)): b.tube([(x * .56, y * .56, .9), (x * .54, y * .54, 1.5), (x * .50, y * .50, 2.15)], [.13, .10, .04], '#ff5f80', bas='#ffb84a', n=5, sub=1, haut=(-y, x, 0))
    for a in (.5, 2.9, 4.4): b.boule((C(a) * 1.0, S(a) * 1.0, .02), (.24, .20, .17), VO_DROS, bas='#c9507e', sub=2)
    return [b]
@modele
def parasol(): # arbre du volcan, repete 90 fois ; le dernier coussin a deux oreilles
    b = P('arbre'); K, KB = '#7d4a68', '#432640'
    b.tube([(0, 0, -.25), (.12, .02, .45), (-.22, .06, 1.30), (.17, -.04, 2.25), (-.03, 0, 3.2), (.02, .1, 3.95)], [.27, .17, .15, .13, .11, .08], K, bas=KB, n=8, sub=2, haut=(0, 1, 0))
    for x, y, z, X, Y, Z in ((-.17, .06, 1.35, -1.0, .25, 2.28), (.15, -.04, 2.15, .95, -.45, 2.92)): b.tube([(x, y, z), (x + (X - x) * .6, y + (Y - y) * .6, z + (Z - z) * .42), (X, Y, Z)], [.10, .085, .07], K, bas=KB, n=7, sub=2, haut=(0, 1, 0))
    for i in range(5): a = i * 1.257 + .5; b.tube([(C(a) * .08, S(a) * .08, .30), (C(a) * .30, S(a) * .30, .04), (C(a + .2) * .56, S(a + .2) * .56, -.12)], [.11, .09, .03], K, bas=KB, n=6, sub=1)
    VO_dpad(b, (-.95, .30, 2.12), 1.22, .72, VO_DCOR, '#b8386a', lob=6, ph=.4, rot=(-.04, -.10, 0), clair='#ff9d84')
    VO_dpad(b, (.85, -.40, 2.76), 1.30, .76, VO_DROS, '#c94c80', lob=6, ph=1, rot=(.05, .08, 0), clair='#ffc4c6')
    VO_dpad(b, (-.05, .20, 3.55), 1.46, .86, VO_DOR, '#dc6440', lob=7, ph=.2, amp=.08, clair='#ffe08a')
    for x in (-1, 1): VO_doreille(b, (x * .70, .20, 4.12), .46, .74, VO_DOR, '#ff9f52', VO_DROS, rot=(0, x * .22, 0), n=8, sub=1)
    for i in range(6): a = i * 1.047 + .3; R = (1.10, 1.16)[i % 2]; b.boule((C(a) * R + (.85 if i % 2 else -.95), S(a) * R + (-.4 if i % 2 else .3), 2.72 if i % 2 else 2.08), .085, VO_DLJ, sub=1)
    return [b]
@modele
def rocvolcan(): # galet de basalte, veine de lave et mousse rose
    b = P('roc'); p, r, k = (-.04, .02, .34), (.96, .88, .80), (.22, 1.3); b.boule(p, r, '#8670a0', bas=VO_DB2, sub=4, bruit=k[0], freq=k[1]); b.boule((.66, -.42, .10), (.36, .34, .32), '#9a84ae', bas=VO_DB2, sub=3, bruit=.08, freq=2)
    def veine(D, R):
        L = []
        for d in D: c, n = VO_dpeau(p, r, d, *k); L.append(c + n * .01)
        b.tube(L, R, VO_DLR, bas=VO_DLJ, n=7, sub=3)
    veine([(-.9, -.5, -.2), (-.62, -.75, .18), (-.30, -.86, .08), (-.02, -.85, .42), (.30, -.62, .66), (.42, -.2, .9), (.62, .25, .8)], [.05, .08, .065, .085, .07, .05, .02]); veine([(-.30, -.86, .08), (-.12, -.95, -.15), (.05, -.95, -.40)], [.05, .05, .03]); veine([(-.02, -.85, .42), (-.22, -.66, .62), (-.30, -.42, .80)], [.05, .045, .02])
    veine([(.2, .9, -.3), (-.05, .92, .15), (.25, .8, .45), (.62, .25, .8)], [.04, .07, .06, .02])
    for x, y, a, c in ((-.42, .18, .40, VO_DROS), (-.10, .38, .32, '#ff8aa6'), (-.66, .42, .28, '#ff8aa6'), (-.30, .02, .24, '#ffb9c4'), (-.34, .56, .30, VO_DROS)): e, n = VO_dpeau(p, r, (x, y, .80), *k); b.boule(e - n * .03, (a, a * .9, a * .48), c, bas='#d9507f', rot=(-n.y * .7, n.x * .7, 0), sub=2, bruit=.03, freq=5)
    for i in range(5): a = i * 1.257; e, n = VO_dpeau(p, r, (-.38 + C(a) * .16, .28 + S(a) * .16, .80), *k); e += n * .10; VO_dbrin(b, [e, e + n * .10 + V((C(a) * .03, S(a) * .03, 0)), e + n * .17 + V((C(a) * .11, S(a) * .11, 0))], [.045, .035], VO_DOR, bas='#ff8fa6')
    return [b]
@modele
def boulemousse(): # coussin de mousse fraiche, trois fleurs jaunes
    b = P('mousse'); A, B, G = '#3fc7b0', '#1c7a86', '#86dc6a'
    b.boule((0, 0, .15), (.36, .36, .32), A, bas=B, sub=3, bruit=.03, freq=5)
    for i, (a, d, r, z) in enumerate(((.3, .29, .20, .11), (1.35, .30, .18, .09), (2.45, .28, .21, .12), (3.55, .30, .19, .09), (4.6, .29, .21, .11), (5.5, .31, .17, .08))): b.boule((C(a) * d, S(a) * d, z), (r, r, r * .95), [A, G, '#56d2b4'][i % 3], bas=B, sub=2, bruit=.015, freq=7)
    for x, y, r, c in ((-.10, .08, .21, G), (.13, -.06, .19, '#56d2b4')): b.boule((x, y, .34), (r, r, r * .85), c, bas=A, sub=2, bruit=.015, freq=7)
    for x, y, z, t in ((.24, -.24, .36, 1.0), (-.22, -.17, .45, 1.15), (.08, .16, .55, 1.05)):
        m = Euler((-y * 1.6, x * 1.6, 0)).to_matrix(); g = lambda *q: V((x, y, z)) + m @ V(q); ro = (-y * 1.6, x * 1.6, 0); b.tube([g(0, 0, -.12), g(0, 0, 0)], [.016, .014], '#2f9a6a', n=4, sub=1)
        for k in range(5): a = k * 1.257; b.boule(g(C(a) * .062 * t, S(a) * .062 * t, .014), (.046 * t, .046 * t, .022), '#ffd63f', rot=ro, sub=1)
        b.boule(g(0, 0, .028), .034 * t, '#ff9a3a', sub=1)
    return [b]
@modele
def fleurbraise(): # bouquet de fleurs-flammes, repete 260 fois
    b = P('fleur')
    for i, (x, y, h, r) in enumerate(((0, 0, .27, 1.15), (.16, -.06, .20, 1.0), (-.15, -.10, .16, .95), (.06, .17, .15, .90), (-.13, .12, .23, 1.0))):
        VO_dbrin(b, [(x * .3, y * .3, -.04), (x * .8, y * .8, h * .6), (x, y, h + .02)], [.015, .013], '#3f9f86', bas='#2a5f6a'); c, d = (('#ff3d30', '#ffc83e'), ('#ff7a26', '#ffe06a'), ('#ff4a80', '#ffc24a'))[i % 3]
        VO_dbrin(b, [(x, y, h), (x, y, h + .035 * r), (x + .004, y, h + .075 * r), (x - .012, y, h + .115 * r), (x + .018 * r, y, h + .18 * r)], [.022, .062 * r, .060 * r, .032 * r], c, bas=d, n=6)
        for u in (-1, 1): VO_dbrin(b, [(x + u * .035 * r, y, h + .03 * r), (x + u * .068 * r, y, h + .075 * r), (x + u * .060 * r, y, h + .125 * r)], [.028 * r, .020 * r], c, bas=d)
        if i: a = i * 1.7; VO_dbrin(b, [(x * .3, y * .3, -.02), (x * .3 + C(a) * .07, y * .3 + S(a) * .07, .09), (x * .3 + C(a) * .16, y * .3 + S(a) * .16, .12)], [(.026, .008), (.030, .008)], '#5fc08a', bas='#2a5f6a')
    return [b]
@modele
def herbedoree(): # touffe rose et doree, repetee 2 600 fois : 56 sommets
    b = P('herbe')
    for i in range(8): a = i * .785 + .2 * (i % 2); h = (.35, .20, .30, .17)[i % 4]; d = (.13, .21, .17, .22)[i % 4]; VO_dbrin(b, [(C(a) * .035, S(a) * .035, -.05), (C(a) * d * .42, S(a) * d * .42, h * .62), (C(a) * d, S(a) * d, h)], [(.042, .015), (.036, .013)], ['#ffd670', '#ffa8b8', '#ffc850', '#ff8fa8'][i % 4], bas='#e0507f' if i % 2 else '#e86a5a')
    return [b]
@modele
def cuve(): # bain rond du village, deux oreilles au fond ; margelle a z = 0.75, eau a z = 0.62
    b = P('cuve'); q = random.Random(3); b.tour((0, 0, -.15), lisse([(1.74, 0), (1.78, .35), (1.70, .72)], 2) + [(1.44, .74), (1.40, .30), (.02, .26)], VO_DB2, bas='#2c1f3a', n=32); G = [VO_DB1, '#8b74a0', '#7a6390', '#a48db0']
    for i, (y, z) in enumerate(((-2.02, .24), (-2.42, .04))): b.bloc((0, y, z), (1.30 + i * .25, .56, .40), '#b7a0c2', bas=VO_DB1, biseau=.14, bruit=.03, freq=2)
    n0 = len(b.bm.verts)
    for z, n, r in ((.10, 15, .27), (.42, 16, .24)):
        for i in range(n): a = (i + .5 * (z > .2)) * 6.2832 / n; b.boule((C(a) * 1.70, S(a) * 1.70, z), (r * 1.30, .20, r * .82), G[(i * 3 + (z > .2)) % 4], bas=VO_DB2, rot=(0, 0, a + 1.5708), sub=2)
    H = VO_dcache(b, n0, lambda p: math.hypot(p.x, p.y) < 1.62)
    b.tube([(C(i * .1963) * 1.66, S(i * .1963) * 1.66, .64) for i in range(33)], [(.24, .11)] * 33, '#ffdcc8', bas='#e89a9a', n=8, sub=1)
    for x in (-1, 1): VO_doreille(b, (x * .82, 1.46, .68), .40, .60, '#ffdcc8', '#e89a9a', VO_DCO, rot=(0, x * .22, -x * .45))
    for a, r in ((-2.22, .27), (-2.43, .20), (-2.33, .16), (.35, .28), (.57, .20), (2.6, .24), (2.75, .18)): b.boule((C(a) * (1.76 + .4 * r), S(a) * (1.76 + .4 * r), .02), (r, r, r * .72), ['#3fc7b0', '#86dc6a'][r < .22], bas='#1c7a86', sub=2, bruit=.015, freq=7)
    e = P('eau'); e.tour((0, 0, .50), [(1.47, 0), (1.47, .10), (1.44, .12), (.9, .12), (.02, .12)], '#ffffff', n=32); VO_dote(b, H); return [b, e]
@modele
def hutteronde(): # maison du village thermal : une bonne tete de chat (yeux-fenetres, porte-bouche, oreilles)
    b = P('hutte'); b.tour((0, 0, -.1), [(1.78, 0), (1.86, .6), (1.80, 1.3), (1.55, 1.95), (.02, 2.0)], VO_DB2, bas='#2c1f3a', n=24); G = [VO_DB1, '#8b74a0', '#7a6390', '#a48db0', '#94809e']; H = []
    for l, (z, n, r, R) in enumerate(((.20, 12, .47, 1.76), (.70, 13, .43, 1.80), (1.16, 13, .40, 1.75), (1.60, 12, .33, 1.58))):
        for i in range(n):
            a = (i + .5 * (l % 2)) * 6.2832 / n - 1.5708; X, Y = C(a) * R, S(a) * R
            if Y < 0 and (abs(X) < .72 and z < 1.4 or abs(abs(X) - 1.03) < .38 and 1 < z): continue
            n0 = len(b.bm.verts); b.boule((X, Y, z), (r * 1.04, .25, r * .62), G[(i * 3 + l) % 5], bas=VO_DB2, rot=(0, 0, a + 1.5708), sub=2); H += VO_dcache(b, n0, lambda p: math.hypot(p.x, p.y) < R - .10)
    b.tour((0, 0, 1.75), lisse([(2.10, -.12), (2.12, 0), (1.55, .62), (.85, 1.15), (.02, 1.42)], 2), '#e85f62', bas='#a83a5c', n=24)
    for t, (m, r, z, c) in enumerate(((14, 1.95, 2.08, VO_DCOR), (11, 1.42, 2.55, '#ff9478'), (7, .85, 2.92, '#ffab86'))):
        for i in range(m): a = (i + t * .5) * 6.2832 / m; k = (.68, .55, .45)[t]; b.tube([(C(a) * r * k, S(a) * r * k, z + .48), (C(a) * r * .88, S(a) * r * .88, z + .18), (C(a) * r * 1.13, S(a) * r * 1.13, z - .30)], [(.20, .05), (.38, .07), (.05, .03)], c, bas='#d9486a', n=5 if t else 6, sub=1)
    for x in (-1, 1): VO_doreille(b, (x * .92, -.10, 2.66), .42, .92, VO_DCOR, '#d9486a', '#ffc9b0', rot=(0, x * .30, 0))
    n0 = len(b.bm.verts); b.boule((0, -1.78, .62), (.62, .20, .66), '#2f1730', sub=3); H += VO_dcache(b, n0, lambda p: p.y > -1.74); b.tube([(C(i * .5236) * .68, -1.92, .62 + S(i * .5236) * .72) for i in range(-1, 8)], [.11] * 9, VO_DIV, bas='#e0b070', n=7, sub=2, haut=(0, 1, 0))
    b.boule((0, -2.06, 1.36), (.17, .10, .12), VO_DCO, bas='#e0688f', sub=2)
    f = P('flamme')
    for x in (-1, 1):
        for d in (0, 1): b.tube([(x * .80, -1.96, 1.02 - d * .20), (x * 1.15, -1.90, 1.04 - d * .28), (x * 1.52, -1.72, 1.12 - d * .42)], [.045, .035, .012], VO_DIV, n=5, sub=1)
        a = -1.5708 + x * .56; X, Y = C(a), S(a); f.boule((X * 1.78, Y * 1.80, 1.34), (.27, .14, .29), '#ffe06a', rot=(0, 0, a + 1.5708), sub=2)
        b.tube([(X * 1.84 - Y * C(k * .785) * .32, Y * 1.84 + X * C(k * .785) * .32, 1.34 + S(k * .785) * .34) for k in range(9)], [.065] * 9, VO_DIV, bas='#e0b070', n=5, sub=1, haut=(X, Y, 0)); b.tube([(X * 1.95, Y * 1.95, 1.06), (X * 1.96, Y * 1.96, 1.34), (X * 1.95, Y * 1.95, 1.62)], [.025, .06, .025], '#7a4526', n=6, sub=1, haut=(X, Y, 0))
    b.boule((0, 0, 3.32), (.27, .27, .22), VO_DOR, bas='#ee7a4a', sub=2, bruit=.03, freq=6); VO_dote(b, H); return [b, f]
@modele
def etendoir(): # serviettes-feuilles qui sechent entre deux os
    b = P('etendoir'); f = (0, 1, 0)
    for x in (-1, 1):
        b.tube([(x * 1.09, 0, -.2), (x * 1.04, 0, .9), (x * 1.07, 0, 1.75)], [.115, .085, .10], VO_DIV, bas='#e0b070', n=9, haut=f)
        for d in (-1, 1): b.boule((x * 1.07 + d * .09, 0, 1.85), .125, VO_DIV, sub=2)
        for i in range(5): a = i * 1.257 + .4; b.boule((x * 1.09 + C(a) * .13, S(a) * .14, .03), (.12, .12, .10), [VO_DB1, '#a48db0', '#7a6390'][i % 3], bas=VO_DB2, sub=2)
        b.tube([(x * 1.06 + C(k * .785) * .11, S(k * .785) * .11, 1.64) for k in range(9)], [.035] * 9, '#a5603c', n=5, sub=1)
    b.tube([(-1.07, 0, 1.64), (-.6, 0, 1.54), (0, 0, 1.50), (.6, 0, 1.54), (1.07, 0, 1.64)], [.028] * 5, '#a5603c', n=6, sub=2)
    for x, c, d, n, l in ((-.65, '#4fd0b8', '#1d8f8a', '#c8f5dc', .92), (0, VO_DCOR, '#d0406a', '#ffd3c0', 1.10), (.65, VO_DOR, '#ee8244', '#fff0b8', .86)):
        z = 1.54 + abs(x) * .05; L = [(.11, -.46, .06), (.10, -.38, .22), (.06, -.10, .28), (0, .025, .30), (-.06, -.10, .32), (-.11, -l * .34, .34), (-.10, -l * .40, .29), (-.13, -l * .62, .28), (-.12, -l * .68, .21), (-.07, -l, .02)]
        b.tube([(x, y, z + h) for y, h, w in L], [(.024, w * .92) for y, h, w in L], c, bas=d, n=10, sub=1, haut=(1, 0, 0)); Y = lambda t: -.115 - .06 * S(min(1, t / .75) * 2.6) # peau de la feuille
        b.tube([(x, Y(t), z - l * t) for t in (.10, .35, .60, .92)], [(.024, .014), (.022, .014), (.018, .014), (.006, .006)], n, n=5, sub=1, haut=f)
        for k in range(4):
            for u in (-1, 1): t = .30 + k * .15; b.tube([(x, Y(t), z - l * t), (x + u * (.25 - k * .045), Y(t - .1) + .022, z - l * t + .10)], [(.016, .012), (.008, .006)], n, n=4, sub=1, haut=f)
        for u in (-1, 1): b.tube([(x + u * .17, -.06, z - .07), (x + u * .17, -.02, z + .09)], [.035, .026], VO_DIV, n=5, sub=1, haut=f)
    return [b]
@modele
def panierchat(): # panier d'osier, coussin rouge brode d'une patte ; l'avant est plus bas
    b = P('panier'); O, O2 = '#eab066', '#a8603a'; N = 40; bord = lambda a: 1 - .42 * max(0, -S(a)) ** 4
    b.tour((0, 0, 0), [(1.22, 0), (1.32, .06), (1.32, .14), (1.0, .12), (.02, .12)], O2, n=30)
    for k in range(4): b.tube([(C(a) * (1.33 + .02 * k + .03 * ((i // 2 + k) % 2)), S(a) * (1.33 + .02 * k + .03 * ((i // 2 + k) % 2)), .05 + k * .098 * bord(a)) for i, a in ((i, i * 6.2832 / N) for i in range(N + 1))], [(.075, .058)] * (N + 1), [O, '#f7ca86', '#d9924e'][k % 3], bas=O2, n=6, sub=1)
    for s in (0, 1): b.tube([(C(a) * (1.39 + .06 * C(a * 14 + s * 3.14)), S(a) * (1.39 + .06 * C(a * 14 + s * 3.14)), .355 * bord(a) + .045 * S(a * 14 + s * 3.14) + .01) for a in (i * 6.2832 / 84 for i in range(85))], [.055] * 85, ['#ffd694', '#e39d54'][s], n=5, sub=1)
    VO_dpad(b, (0, .02, .06), 1.27, .30, '#e8412f', '#8f1f3c', lob=9, amp=.04, n=36, clair='#ff5f45'); VO_dpatte(b, (0, .02, .355), .62, '#ffe3c0', ep=.03); return [b]
@modele
def portevapeur(): # entree du village : deux cotes d'ivoire, un coussinet de pierre rose
    b = P('arche')
    for x in (-1, 1):
        b.tube([(x * 2.02, 0, -.3), (x * 2.22, 0, 1.2), (x * 2.06, 0, 2.5), (x * 1.35, 0, 3.32), (x * .35, 0, 3.55)], [.30, .27, .24, .20, .12], VO_DIV, bas='#e0a870', n=11, haut=(0, 1, 0))
        for i in range(7): a = i * .898; r = .22 + .05 * (i % 3); b.boule((x * 2.04 + C(a) * .30, S(a) * .34, .08), (r, r * .95, r * .85), [VO_DB1, '#a48db0', '#7a6390'][i % 3], bas=VO_DB2, sub=2)
        for z, c in ((0, '#e8412f'), (.13, VO_DOR), (.26, '#e8412f')): b.tube([(x * (2.21 - z * .02) + C(k * .785) * .29, S(k * .785) * .29, 1.15 + z) for k in range(9)], [.055] * 9, c, n=6, sub=1)
    b.boule((0, 0, 3.42), (.86, .34, .78), '#df8bac', bas='#a3578c', sub=3, bruit=.04, freq=2)
    for s in (-1, 1): VO_dpatte(b, (0, s * .31, 3.44), .74, '#ffd6dc', rot=(1.5708, 0, 0) if s < 0 else (1.5708, 0, 3.1416), ep=.20)
    return [b]
@modele
def cailloulave(): # scories et braise, repete 60 fois
    b = P('caillou')
    for x, y, z, r, c, s in ((-.17, .08, .08, .19, '#7a6390', 2), (.18, .02, .06, .16, '#8b74a0', 2), (-.02, -.21, .05, .14, VO_DB1, 1), (.06, .24, .05, .13, VO_DB1, 1), (-.32, -.14, .03, .08, '#8b74a0', 1), (.31, -.19, .03, .08, '#7a6390', 1), (.34, .17, .02, .06, VO_DLR, 1)): b.boule((x, y, z), (r, r * .9, r * .8), c, bas=VO_DB2, sub=s, bruit=r * .3, freq=5)
    b.boule((.01, -.02, .16), (.16, .15, .13), '#ffb84a', bas='#ff4f7f', sub=2, bruit=.02, freq=8); return [b]
@modele
def pelotedecor(): # grosse pelote coloree, un fil qui traine
    b = P('pelote'); c = V((0, 0, .85)); b.boule(c, .78, '#b83a78', sub=3)
    def tours(W, k, pas, R0, col, de, a, e, m): # paquet de fils paralleles, autour de l'axe W
        w = V(W).normalized(); u = w.orthogonal().normalized(); v = w.cross(u)
        for i in range(k): d = de + (i - (k - 1) / 2) * pas; R = math.sqrt(max(0, 1 - d * d)) * R0; b.tube([c + w * d * R0 + (u * C(a + e * (j / (m - 1) - .5)) + v * S(a + e * (j / (m - 1) - .5))) * R for j in range(m)], [.062] * m, col[i % len(col)], n=5, sub=1)
    tours((.35, .25, .9), 13, .135, .80, ['#ff6f9f', '#f55f93'], 0, 0, 6.2832, 19)
    tours((.9, -.35, .25), 5, .135, .855, ['#ff8fb4', '#ff7fa8'], .10, 0, 4.4, 14); tours((-.3, .9, .3), 5, .135, .855, ['#ffa3c0', '#ff8fb4'], -.15, 3.2, 3.6, 12)
    b.tube([(.62, -.30, .28), (.90, -.52, .06), (1.30, -.45, .05), (1.52, -.80, .05), (1.25, -1.12, .05), (.92, -1.0, .05)], [.062] * 6, '#ff8fb4', n=6, sub=4); return [b]
@modele
def grelotgeant(): # grelot de collier, tombe du cou du chat
    b = P('grelot'); m = Matrix.LocRotScale(V((0, 0, .98)), Euler((-.96, .15, 0)), V((1, 1, 1))); g = lambda *p: m @ V(p); A = '#ffd25e'
    b.boule((0, 0, .98), 1.0, '#f0a93c', bas='#a5502e', sub=4); b.tube([g(C(i * .2618), S(i * .2618), .06) for i in range(25)], [.09] * 25, A, bas='#c9743a', n=8, sub=1)
    b.tube([g(S(t), 0, -C(t)) for t in (-1.0, -.6, -.2, .2, .6, 1.0)], [.085] * 6, '#2f1730', n=8, sub=2)
    for t in (-1.05, 1.05): b.boule(g(S(t) * .95, 0, -C(t) * .95), .185, '#2f1730', sub=2); b.tube([g(*(V((S(t), 0, -C(t))) * .985 + V((C(t), 0, S(t))) * C(k * .5236) * .20 + V((0, 1, 0)) * S(k * .5236) * .20)) for k in range(13)], [.035] * 13, A, bas='#c9743a', n=5, sub=1)
    for t, e in ((.62, .5), (.84, .22)): b.tube([g(S(t) * C(a), S(t) * S(a), C(t)) for a in (3.9 + e * (k / 4 - .5) * 2 for k in range(5))], [(.02, .015), (.045, .02), (.05, .02), (.045, .02), (.02, .015)], '#fff0b8', n=6, sub=1)
    b.tube([g(C(k * .5236) * .20, 0, 1.08 + S(k * .5236) * .20) for k in range(13)], [.07] * 13, A, bas='#c9743a', n=7, sub=1)
    b.tube([g(.50, -1.02, -.34), g(.38, -1.12, .02), g(.22, -.98, .46), g(.06, -.64, .86), g(0, -.24, 1.05), g(0, 0, 1.12), g(.03, .26, 1.05), g(.14, .66, .84), g(.36, .98, .40)], [(.06, .02), (.25, .03), (.24, .03), (.18, .03), (.12, .035), (.09, .035), (.12, .035), (.15, .03), (.05, .02)], '#e8412f', bas='#b52a44', n=8, sub=2, haut=tuple(m.to_3x3() @ V((.1, -.6, 1)))); return [b]
@modele
def coussinet(): # gros coussin violet a pois, quatre pompons
    b = P('coussin'); A, B = '#8a5bd0', '#4b2a8c'; n0 = len(b.bm.verts); prof = [(1.05, 0), (1.42, .05), (1.57, .20), (1.55, .30), (1.40, .42), (1.10, .50), (.70, .50), (.35, .44), (.12, .37), (.02, .36)]; b.tour((0, 0, 0), prof, A, bas=B, n=48)
    pli = lambda a: abs(S(a * 4)) ** .6
    for v in VO_dneuf(b, n0): a = math.atan2(v.co.y, v.co.x); d = math.hypot(v.co.x, v.co.y); v.co.z -= .07 * (1 - pli(a)) * (v.co.z / .5) * min(1, d / .5)
    b.tube([(C(i * .1963) * 1.57, S(i * .1963) * 1.57, .23) for i in range(33)], [.055] * 33, '#ffcf4a', bas='#e8923a', n=6, sub=1); b.boule((0, 0, .39), (.17, .17, .08), '#ffcf4a', sub=2)
    for i in range(8):
        a = (i + .5) * .7854
        for R, z, t, r in ((.62, .485, -.12, .10), (1.18, .475, .28, .155)): a2 = a + (.16 if R > 1 else 0) * (-1) ** i; b.boule((C(a2) * R, S(a2) * R, z), (r, r, .018), '#ffe3f0', rot=(0, t, a2), sub=2)
    for i in range(4): a = i * 1.5708 + .7854; b.boule((C(a) * 1.68, S(a) * 1.68, .20), .15, '#ff8fb4', bas='#d9507f', sub=2, bruit=.03, freq=9)
    return [b]
@modele
def poils(): # touffes de poils de chat : la ou il y en a, la peinture ne tient pas
    b = P('poils')
    for x, y, r, ph, n in ((0, 0, .34, 0, 9), (.52, .26, .24, 1.1, 7), (-.40, .42, .22, 2.3, 7), (-.30, -.46, .26, .6, 7), (.44, -.40, .20, 1.9, 6)):
        for i in range(n):
            a = ph + i * 6.2832 / n + .35 * S(i * 2.4); l = r * (1.0 + .28 * S(i * 1.7 + ph)); h = r * (1.05 + .3 * C(i * 2.1)); c = ('#fff4e2', '#ffb878', '#fff4e2', '#d9a7e6')[i % 4]
            VO_dbrin(b, [(x + C(a) * r * .10, y + S(a) * r * .10, -.03), (x + C(a) * l * .45, y + S(a) * l * .45, h * .75), (x + C(a + .5) * l * .95, y + S(a + .5) * l * .95, h * .95), (x + C(a + 1.0) * l * 1.25, y + S(a + 1.0) * l * 1.25, h * .62)], [(.11 * r / .3, .07 * r / .3), (.13 * r / .3, .06 * r / .3), (.085 * r / .3, .04 * r / .3)], c, n=4, bas='#c98a6a' if i % 4 == 1 else '#cdb0c0')
    return [b]
