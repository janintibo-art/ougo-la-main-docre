# Terre 7, les Falaises des Pteroplumes : le decor (arbres, rochers, nids, village Nid-sur-Nid, grotte). Charge par modeles.py.
# Emprunte aux autres terres : VO_dbrin, VO_dneuf, VO_dteinte, voo_bosses, voo_anneau, vop_courbe, vop_vers, deo_peau. Tout ce qui est propre a ce fichier commence par FA_d.
FA_dFR, FA_dFRB, FA_dCR, FA_dAB, FA_dCO, FA_dJA, FA_dME, FA_dVE, FA_dTU = '#d9486e', '#7a2c5c', '#ffe9cf', '#ffc9a8', '#ff7a66', '#ffd93b', '#a8e6c0', '#7fd6c4', '#35c9c0'
FA_dPA, FA_dPAB, FA_dBO, FA_dBOB, FA_dCD, FA_dRO, FA_dOC, FA_dEN, FA_dNO = '#ffd76a', '#d9a24a', '#b87060', '#83465a', '#ff9a3c', '#ffd0dc', '#e08a3c', '#2a1622', '#3b1c3a'
FA_dVB = '#3fa79c' # ombre des feuillages

def FA_dtige(s, pts, rs, col, n=5, sub=1, plat=1, **k): # tige economique : anneaux de n points et deux bouts pointus
    A = vop_courbe(pts, rs, sub); vs = []; x = prec = None; m = len(A) - 1
    for i, (p, w) in enumerate(A):
        t = (A[min(i + 1, m)][0] - A[max(i - 1, 0)][0]).normalized(); x = t.cross(V((0, 0, 1))) if x is None else x - t * x.dot(t)
        if x.length < .02: x = t.cross(V((0, 1, 0)))
        x.normalize(); y = t.cross(x); an = [s.bm.verts.new(p + x * C(a) * w + y * S(a) * w * plat) for a in (q * 6.2832 / n for q in range(n))]; vs += an
        if i in (0, m):
            c = s.bm.verts.new(p + t * w * (.6 if i else -.6)); vs.append(c)
            for q in range(n): s.bm.faces.new((an[q], an[(q + 1) % n], c))
        for q in range(n if prec else 0): s.bm.faces.new((prec[q], prec[(q + 1) % n], an[(q + 1) % n], an[q]))
        prec = an
    return s.fin(vs, col, **k)
FA_dT1 = ((0, .10), (.13, .11), (.21, .52), (.42, .92), (.66, 1.0), (.84, .82), (.95, .45))
FA_dT2 = ((0, .14), (.20, .34), (.48, .95), (.74, .95), (.92, .52))
def FA_dplume(s, pts, w, cols, e=None, face=(0, -1, 0), T=FA_dT1, coches=(), creux=0, sub=8, leger=False): # plume : un tuyau clair, deux barbes ; cols = (bord, coeur, bout) ; coches = (place, cote) ; face : ou regarde le plat
    L = [p for p, _ in vop_courbe(pts, [0] * len(pts), sub)]; m = len(L) - 1; e = e or w * .17; F = V(face); M = 4 if leger else 6; prec = None
    def larg(t):
        for (a, p), (b, q) in zip(T, T[1:]):
            if t <= b: return p + (q - p) * (t - a) / (b - a)
        return T[-1][1]
    W = [(t, q, q) for t, q in T]
    for t, c in coches: W = [x for x in W if not t - .05 < x[0] < t + .05] + [(t - .045, larg(t), larg(t)), (t, larg(t) * (.50 if c < 0 else 1), larg(t) * (.50 if c > 0 else 1)), (t + .012, larg(t), larg(t))]
    W.sort(); c0, c1, c2 = (lin(c) for c in cols); c1 = mix(c0, c1, .55); tu = lin('#fff3dc')
    def pos(t): i = min(int(t * m), m - 1); return L[i].lerp(L[i + 1], t * m - i), (L[i + 1] - L[i]).normalized()
    for t, a, b in W:
        p, d = pos(t); x = d.cross(F).normalized(); y = x.cross(d); g = e * (1 - .55 * t); q = min(.11, a * .8); an = []
        if y.dot(F) < 0: y = -y
        for u, h, c in ((-a, 0, 0), (0, 1, 1), (b, 0, 0), (0, -1, 1)) if leger else ((-a, 0, 0), (-q, 1, 1), (q, 1, 1), (b, 0, 0), (q, -1, 1), (-q, -1, 1)):
            v = s.bm.verts.new(p + x * u * w + y * (h * g + creux * w * u * u)); z = mix(c0, c2, (t - .60) / .16) if not c else mix(c1, c2, (t - .66) / .2 * .8); z = tu if t < .15 else z; k = 1 + .06 * noise.noise(v.co * 4); v[s.col] = (*(j * k for j in z), 1); an.append(v)
        for i in range(M if prec else 0): s.bm.faces.new((prec[i], prec[(i + 1) % M], an[(i + 1) % M], an[i]))
        if not prec: s.bm.faces.new(an[::-1])
        prec = an
    b = s.bm.verts.new(L[-1]); b[s.col] = (*c2, 1)
    for i in range(M): s.bm.faces.new((prec[i], prec[(i + 1) % M], b))
    return s
def FA_dgalbe(prof, ey=1, sub=6): # surface tournee a partir d'un galbe (rayon, hauteur) ; rend f(angle, avancee 0..1) -> point, dehors, montee, et la longueur du galbe
    L = [p for p, _ in vop_courbe([(r, 0, z) for r, z in prof], [0] * len(prof), sub)]; D = [0]
    for a, b in zip(L, L[1:]): D.append(D[-1] + (b - a).length)
    def f(a, u):
        d = max(0, min(1, u)) * D[-1]; i = next((j for j in range(len(L) - 1) if D[j + 1] >= d), len(L) - 2); t = (d - D[i]) / max(D[i + 1] - D[i], 1e-6); p = L[i].lerp(L[i + 1], t); g = L[min(i + 1, len(L) - 1)] - L[max(i - 1, 0)]
        U = V((C(a) * g.x, S(a) * g.x * ey, g.z)).normalized(); T = V((-S(a), C(a) * ey, 0)).normalized(); return V((C(a) * p.x, S(a) * p.x * ey, p.z)), T.cross(U), U
    return f, D[-1]
def FA_drang(s, f, u, K, ph, amp, h, ep, clair, sombre, par=3, a0=None, a1=None, cache=None): # un rang de vannerie : gros boudin qui passe devant puis derriere les K montants
    n = K * par; plein = a0 is None; A = [i * 6.2832 / n for i in range(n)] if plein else [a0 + (a1 - a0) * i / max(1, round((a1 - a0) * n / 6.2832)) for i in range(round((a1 - a0) * n / 6.2832) + 1)]
    c1, c2 = lin(clair), lin(sombre); R = []
    for a in A:
        p, N, U = f(a, u); o = C(K * a / 2 + 3.1416 * ph); an = []; g = 1 + .10 * noise.noise(p * 1.7)
        for t in (-1.75, -.8, 0, .8, 1.75): v = s.bm.verts.new(p + N * (amp * o + C(t) * ep) + U * S(t) * h); k = 1 + .10 * noise.noise(v.co * 5); v[s.col] = (*(z * k for z in mix(c2, c1, .42 + .34 * o + .34 * C(t) + .12 * S(t))), 1); an.append(v)
        R.append(an)
    for a, b in zip(R, R[1:] + R[:1] if plein else R[1:]):
        for q in range(4): s.bm.faces.new((a[q], b[q], b[q + 1], a[q + 1]))
def FA_dbrindilles(s, f, q, nb, cols, r, l, bas=None, sauf=lambda p: False, sort=.12, u=(.03, .97), n=4, pente=.10): # brindilles folles couchees sur un nid, bouts qui depassent
    i = 0; essais = 0
    while i < nb and essais < nb * 20:
        essais += 1; a, v = q.uniform(0, 6.2832), q.uniform(*u); R = max(.25, V(f(a, v)[0].xy).length); da = q.uniform(*l) / R / 3; du = q.uniform(-pente, pente); w = q.uniform(*r); P2 = []
        for k, h in enumerate((q.uniform(.3, 1), .2, .2, q.uniform(.4, 1.3))): p, N, U = f(a + da * k, v + du * (k - 1.5) / 1.5); P2.append(p + N * (h * sort + w))
        if any(sauf(p) for p in P2): continue
        FA_dtige(s, P2, [w * .7, w, w * .95, w * .45], cols[i % len(cols)], n=n, bas=bas); i += 1
def FA_doeuf(s, p, r, col, bas=None, rot=(0, 0, 0), sub=3, pois=None, rp=.16, L=()): # oeuf de rayon r, un peu pointu en haut, pois couches dessus ; L = directions des pois
    n0 = len(s.bm.verts); m = Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))); s.boule((0, 0, 0), 1, col, bas=bas, sub=sub); g = lambda d: V((d.x * r * (1 - .16 * d.z), d.y * r * (1 - .16 * d.z), d.z * r * 1.28))
    for v in VO_dneuf(s, n0): v.co = m @ g(v.co.normalized())
    for i, d in enumerate(L): d = V(d).normalized(); N = V((d.x, d.y, d.z / 1.4)).normalized(); s.boule(m @ g(d), (r * rp * (1 + .35 * (i % 2)),) * 2 + (r * .045,), pois, rot=vop_vers(m.to_3x3() @ N), sub=1)
FA_dDP = ((.2, -1, .35), (-.62, -.8, .0), (.75, -.65, -.25), (0, -.9, -.55), (-.35, -.5, .85), (.55, -.2, .85), (-1, -.1, .4), (1, .1, .2), (-.8, .5, -.2), (.4, .9, .2), (-.2, .8, .7), (.7, .7, -.4))
def FA_dbague(s, p, R, r, col, n=8, m=5, axe=(0, 0, 1), **k): # petite bague de corde
    rot = Euler(vop_vers(axe)).to_matrix(); return FA_dboucle(s, [V(p) + rot @ V((C(i * 6.2832 / n) * R, S(i * 6.2832 / n) * R, 0)) for i in range(n)], r, col, m, **k)
def FA_dboucle(s, L, r, col, m=5, **k): # boudin ferme passant par des points
    n = len(L); L = [V(p) for p in L]; c = sum(L, V((0, 0, 0))) / n; A = []
    for i, p in enumerate(L):
        t = (L[(i + 1) % n] - L[i - 1]).normalized(); x = p - c; x = (x - t * x.dot(t)).normalized(); y = t.cross(x); A.append([s.bm.verts.new(p + x * C(a) * r + y * S(a) * r) for a in (j * 6.2832 / m for j in range(m))])
    for i in range(n):
        for j in range(m): s.bm.faces.new((A[i][j], A[(i + 1) % n][j], A[(i + 1) % n][(j + 1) % m], A[i][(j + 1) % m]))
    return s.fin([v for a in A for v in a], col, **k)
def FA_dtresse(s, pts, r, w, cols, tours, pas=30, n=5, brins=3, ferme=False): # tresse : brins qui tournent autour d'une ligne
    L = [p for p, _ in vop_courbe(pts, [0] * len(pts), 8)]; m = len(L) - 1
    def pos(t): i = min(int(t * m), m - 1); return L[i].lerp(L[i + 1], t * m - i), (L[i + 1] - L[i]).normalized()
    for b in range(brins):
        P2 = []; x = None
        for i in range(pas + 1): p, d = pos(i / pas); x = d.cross(V((0, 1, .02))) if x is None else x - d * x.dot(d); x.normalize(); y = d.cross(x); a = b * 6.2832 / brins + i / pas * tours * 6.2832; P2.append(p + x * C(a) * w + y * S(a) * w)
        FA_dtige(s, P2, [r] * len(P2), cols[b % len(cols)], n=n)
def FA_drond(a, F, p=6): return sum(max(0, C(a - t) / d) ** p for t, d in F) ** (-1 / p) # polygone aux coins ronds : F = (direction, distance) de chaque bord
def FA_dtrait(s, m, a, b, w, e, col, n=4): # touche de peinture bombee, a plat dans le repere m (plan XY, dessus +Z), de a vers b ; w = demi-largeurs
    a, b = V((*a, 0)), V((*b, 0)); d = (b - a).normalized(); x = V((-d.y, d.x, 0)); vs = []; L = []
    for p, r, t0 in ((b, w[1], -1.5708), (a, w[0], 1.5708)): L += [p + (d * C(t) - x * S(t)) * r for t in (t0 + i * 3.1416 / n for i in range(n + 1))]
    vs = [s.bm.verts.new(m @ p) for p in L]; h = [s.bm.verts.new(m @ (p + V((0, 0, e)))) for p in (b, a)]; k = n + 1
    for i in range(n): s.bm.faces.new((vs[i], vs[i + 1], h[0])); s.bm.faces.new((vs[k + i], vs[k + i + 1], h[1]))
    s.bm.faces.new((vs[n], vs[k], h[1], h[0])); s.bm.faces.new((vs[2 * k - 1], vs[0], h[0], h[1])); s.fin(vs + h, col)
def FA_dpatte(s, m, r, col): # empreinte de pteroplume : trois doigts devant (+Y), un derriere
    for x, y in ((0, 1.0), (-.72, .66), (.72, .66), (0, -.55)): FA_dtrait(s, m, (x * .10 * r, (.0 if y > 0 else -.05) * r), (x * r, y * r), (.13 * r, .20 * r), .035, col, n=3)
def FA_dpompon(s, p, r, col, bas, sub=2, piq=.05): # boule duveteuse : quelques sommets depassent
    n0 = len(s.bm.verts); s.boule((0, 0, 0), 1, col, sub=sub); q = random.Random(3)
    for v in VO_dneuf(s, n0): i = len(v.link_edges) == 5; d = v.co.normalized(); v[s.col] = (*mix(lin(bas), lin(col), .55 + .5 * d.z + (.3 if i % 2 else 0)), 1); v.co = V(p) + V([d[j] * (r if not isinstance(r, tuple) else r[j]) * (1 + (piq if i % 2 else -piq * .3)) for j in range(3)])
def FA_dtouffe(s, p, L, ech, col, bas, sub=3, plat=.35, rot=(0, 0, 0), **k): # feuillage en nuage : bosses rondes dessus, dessous aplati et sombre
    n0 = len(s.bm.verts); voo_bosses(s, (0, 0, 0), L, col, sub=sub, ech=ech); vs = VO_dneuf(s, n0); h = max(v.co.z for v in vs); c1, c2, c3 = lin(col), lin(bas), lin(k.get('clair', col))
    for v in vs:
        z = v.co.z; v.co.z = z if z > 0 else z * plat; t = z / h; g = 1 + .08 * noise.noise(v.co * 2.3); c = mix(c2, c1, .35 + t * 1.2) if t < .55 else mix(c1, c3, (t - .55) * 2.4); v[s.col] = (*(q * g for q in c), 1)
    bmesh.ops.transform(s.bm, matrix=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), verts=vs)

# ---------------------------------------------------------------- la falaise et ses plantes
@modele
def pinpenche(): # pin couche par le vent (vers +X) ; repete 34 fois
    b = P('arbre'); tr = [(-1.0, 0, -.3), (-.92, 0, .35), (-.80, .03, 1.2), (-.38, -.03, 2.15), (.22, .02, 2.95), (.62, 0, 3.70), (.72, 0, 4.2)]; r = [.40, .27, .22, .195, .165, .12, .06]; n0 = len(b.bm.verts); h = (0, 1, 0)
    b.tube(tr, r, FA_dFR, bas='#8e2f5c', n=9, sub=3, haut=h)
    for i, v in enumerate(VO_dneuf(b, n0)): # l'ecorce en anneaux, comme les falaises
        if (i // 9) % 4 == 2: v[b.col] = (*mix(v[b.col], lin('#ff9a9e'), .75), 1)
    for a in (.3, 1.7, 2.8, 4.1, 5.3): b.tube([(-.96 + C(a) * .12, S(a) * .12, .22), (-.98 + C(a) * .42, S(a) * .42, -.04), (-1.0 + C(a) * .62, S(a) * .62, -.22)], [.13, .10, .04], FA_dFR, bas='#8e2f5c', n=6, sub=1)
    for pts, rs in (([(-.55, 0, 1.75), (.02, -.14, 1.98), (.55, -.24, 2.15)], [.12, .09, .06]), ([(-.20, 0, 2.40), (-.55, .10, 2.85), (-.62, .12, 3.10)], [.11, .08, .05]), ([(.25, .02, 2.98), (.95, .16, 3.12), (1.25, .2, 3.25)], [.10, .08, .05])): b.tube(pts, rs, '#c03f68', bas=FA_dFR, n=6, sub=2, haut=h)
    B = [((0, 0, 0), .66), ((.55, .05, .02), .54), ((-.48, .04, 0), .46), ((.20, -.40, 0), .48), ((.10, .42, .02), .46), ((1.0, -.05, -.02), .34)] # une touffe : des ronds, la pointe vers +X
    for p, e, ro, col, cl in (((.72, -.30, 2.02), (.96, 1.06, 1.12), .10, '#8fdcc0', '#c4f4d4'), ((-.72, .12, 2.86), (.78, .88, 1.05), -.06, FA_dME, '#dcf9d6'), ((1.32, .16, 3.10), (.84, .98, 1.05), .10, '#8fdcc0', '#c4f4d4'), ((.60, .0, 3.98), (1.16, 1.18, 1.45), .08, FA_dME, '#e2fbd6')): FA_dtouffe(b, p, B, e, col, FA_dVB, rot=(0, -ro, 0), clair=cl, plat=.42)
    for x, y, z in ((.45, -.98, 2.16), (1.30, -.68, 3.22), (.40, -.98, 4.12), (-.66, -.60, 2.98)): b.boule((x, y, z), (.10, .10, .13), FA_dCO, bas='#c23a5c', sub=1) # pommes de pin
    return [b]
def FA_dstrates(s, cont, L, n, z0, onde=.05, creux=.92, centre=(0, 0), anneaux=4): # roche en gateau : une seule peau, L = (hauteur, grosseur, couleur, ombre)
    R, K = [], []; z = z0; m = len(L); c = V((*centre, 0))
    for i, (h, g, col, bas) in enumerate(L):
        for t, q, k in (((0, creux, .15), (.24, 1, .6), (.74, 1, 1), (1, creux + .01, .75)) if anneaux == 4 else ((.03, 1, .3), (.97, 1, 1))):
            an = []
            for j in range(n): a = j * 6.2832 / n; w = onde * (S(2 * a + i * (1 if t < .5 else 1) + (1 if t > .5 else 0)) + .6 * S(3 * a + 2.1 * (i + (t > .5)))) * (0 if i == 0 and t < .5 else 1); r = cont(a, i) * g * q * (1 + .045 * noise.noise(V((C(a) * 1.3, S(a) * 1.3, i * 1.7)))); an.append(c + V((C(a) * r, S(a) * r, z + h * t + w)))
            R.append(an); K.append(mix(lin(bas), lin(col), k))
        z += h
    deo_peau(s, R, K); return z
def FA_dglace(s, cont, z, n, col, bas, ep=.06, coule=.30, k=5, ph=0, haut=.16, centre=(0, 0)): # nappage qui coule sur le bord du rocher
    c = V((*centre, 0)); A = [j * 6.2832 / n for j in range(n)]; d = [coule * (.35 + .65 * max(0, C(a * k / 1.0 + ph)) ** 1.2 * (.65 + .35 * S(a * 2 + ph))) for a in A]
    R = [[c + V((C(a) * cont(a) * q, S(a) * cont(a) * q, z - d[j] * w + h)) + V((C(a), S(a), 0)) * ep * e for j, a in enumerate(A)] for q, w, h, e in ((1, 1, 0, -.6), (1, 1, .015, 1), (1, .55, 0, 1.25), (.97, 0, 0, .9), (.82, 0, haut * .6, 0), (.45, 0, haut, 0))]
    deo_peau(s, R, [mix(lin(bas), lin(col), t) for t in (0, .35, .8, 1, 1, 1)])
@modele
def rocstrate(): # une part de gateau de falaise ; repetee 26 fois
    b = P('roc'); F = [(1.5708, .62), (-.52, .70), (3.66, .70)]; cont = lambda a, i=0: FA_drond(a, F, 5) * 1.02
    z = FA_dstrates(b, cont, [(.62, 1.06, FA_dFR, FA_dFRB), (.24, .94, FA_dCR, '#f0a890'), (.50, 1.02, '#e8607e', '#a83a64'), (.22, .92, FA_dAB, '#ea8a7c'), (.42, .98, FA_dFR, '#9c3462')], 24, -.18, onde=.035, centre=(0, -.10))
    FA_dglace(b, lambda a: cont(a) * .98, z + .03, 24, '#fff2dc', '#f2b89c', ep=.075, coule=.44, k=5, ph=.6, haut=.20, centre=(0, -.10))
    for x, y, r, zz in ((-.34, .16, .25, .22), (-.06, .30, .19, .22), (-.56, -.04, .15, .17)): FA_dpompon(b, (x, y - .1, z + zz), (r, r, r * .9), FA_dME, FA_dVB)
    for x, y, r in ((.46, -.18, .15), (.62, -.02, .10)): b.boule((x, y - .1, z + .24), (r, r, r * .85), '#e8607e', bas=FA_dFRB, sub=2)
    for x, y, r in ((.98, -.42, .20), (-.92, -.30, .15), (.72, -.80, .13)): b.boule((x, y, r * .25), (r, r * .9, r * .75), (FA_dAB, '#e8607e', FA_dCR)[int(r * 100) % 3], bas=FA_dFRB, sub=2 if r > .18 else 1)
    return [b]
@modele
def touffeplume(): # hautes plumes au lieu d'herbes ; repetee 40 fois
    b = P('touffe'); W, G = ('#ffffff', '#e6fff0', '#bff0d2'), (FA_dVE, '#d8fbe0', FA_dME)
    for i in range(8): a = i * 2.3999 + .5; d = (.04, .15, .18, .21, .24, .25, .27, .28)[i]; h = (.84, .72, .66, .74, .56, .50, .58, .44)[i]; u = V((C(a), S(a), 0)); FA_dplume(b, [u * d * .25 + V((0, 0, -.06)), u * d * .55 + V((0, 0, h * .55)), u * d * 1.35 + V((.03, 0, h))], .088 + .012 * (i % 3), W if i % 3 == 1 else G if i % 3 == 0 else (FA_dME, '#f4fff0', '#ffffff'), T=((0, .16), (.30, .52), (.62, 1.0), (.82, .92), (.95, .52)), face=(C(a) * .6, S(a) * .6 - .8, 0), sub=4, leger=True)
    for i in range(5): a = i * 1.2566 + 1; VO_dbrin(b, [(C(a) * .06, S(a) * .06, -.04), (C(a) * .20, S(a) * .20, .20), (C(a) * .33, S(a) * .33, .22)], [(.035, .012), (.030, .012)], FA_dVE, bas=FA_dVB)
    return [b]
@modele
def pissenlit(): # une aigrette blanche, une fleur d'or ; repete 220 fois
    b = P('fleur'); VO_dbrin(b, [(0, 0, -.04), (-.03, 0, .24), (-.05, 0, .46)], [.017, .014], FA_dVE, bas=FA_dVB); FA_dpompon(b, (-.055, 0, .49), .128, '#ffffff', '#ecc6e2')
    for i in range(6): a = i * 1.0472 + .4; x, z = -.055 + C(a) * .165 + .02, .49 + S(a) * .16; VO_dbrin(b, [(x, -.03, z), (x + C(a) * .035, -.03, z + S(a) * .035)], [.020], '#ffffff') # graines qui s'envolent
    VO_dbrin(b, [(.03, -.02, -.04), (.09, -.03, .15), (.12, -.05, .29)], [.016, .014], FA_dVE, bas=FA_dVB); m = Matrix.LocRotScale(V((.12, -.075, .30)), Euler((.95, .22, 0)), V((1, 1, 1)))
    vs = [b.bm.verts.new(m @ V((C(i * .5236) * r, S(i * .5236) * r, z))) for h, z in ((.030, -.02), (None, .012), (.050, .036)) for i in range(12) for r in ((h or (.125 if i % 2 else .070)),)]; t, u = b.bm.verts.new(m @ V((0, 0, .058))), b.bm.verts.new(m @ V((0, 0, -.03)))
    for i in range(12): j = (i + 1) % 12; [b.bm.faces.new((vs[k * 12 + i], vs[k * 12 + j], vs[k * 12 + 12 + j], vs[k * 12 + 12 + i])) for k in (0, 1)]; b.bm.faces.new((vs[24 + i], vs[24 + j], t)); b.bm.faces.new((vs[j], vs[i], u))
    for i, v in enumerate(vs + [t, u]): v[b.col] = (*lin((FA_dVE, FA_dJA, '#ffb52e')[i // 12] if i < 36 else '#ff9a2e'), 1)
    for a in (.4, 2.2, 3.7, 5.2): VO_dbrin(b, [(C(a) * .02, S(a) * .02, -.02), (C(a) * .10, S(a) * .10, .055), (C(a) * .19, S(a) * .19, .02)], [(.022, .010), (.036, .010)], '#6fd2a8', bas=FA_dVB)
    return [b]
@modele
def herbelongue(): # quatre brins couches par le vent (vers +X) ; repetee 1 700 fois
    b = P('herbe')
    for x, y, h, d, w in ((-.05, .02, .50, .20, .034), (.05, -.03, .38, .24, .032), (-.02, -.06, .29, .13, .030), (.02, .07, .33, .09, .030)):
        n0 = len(b.bm.verts); VO_dbrin(b, [(x, y, -.05), (x + d * .12, y, h * .45), (x + d * .48, y * 1.4, h * .82), (x + d, y * 1.8, h)], [(w, w * .4), (w * 1.05, w * .4), (w * .75, w * .35)], FA_dME, bas='#4fb8a0'); vs = VO_dneuf(b, n0)
        for v in vs[-1:]: v[b.col] = (*lin(FA_dJA), 1)
        for v in vs[-4:-1]: v[b.col] = (*mix(lin(FA_dME), lin(FA_dJA), .35), 1)
    return [b]

# ---------------------------------------------------------------- les nids
@modele
def nidpetit(): # petit nid et son oeuf
    b = P('nid'); q = random.Random(5); f, l = FA_dgalbe([(.40, 0), (.56, .10), (.64, .24), (.60, .36)])
    b.tour((0, 0, -.02), [(.36, 0), (.54, .10), (.635, .30), (.62, .43), (.53, .43), (.44, .28), (.30, .20), (.05, .18)], '#f0b850', bas='#a8643a', n=18)
    for i, u in enumerate((.12, .45, .78, 1.0)): FA_drang(b, f, u, 14, i % 2, .034, .080, .070, (FA_dPA, '#ffe59a', '#f7c258', '#ffe08a')[i], '#c07f3a', par=2)
    FA_dbrindilles(b, f, q, 30, (FA_dPA, '#fff0b4', '#e8a848', '#a8506e'), (.017, .026), (.45, .9), sort=.13, u=(.1, 1), pente=.25)
    for a, h, c in ((.25, .36, (FA_dCO, '#ffc0b0', '#ffe0d0')),): FA_dplume(b, [(C(a) * .50, S(a) * .50, .26), (C(a) * .62, S(a) * .62, .26 + h * .6), (C(a) * .82, S(a) * .82, .26 + h)], .075, c, face=(0, -1, .3))
    FA_doeuf(b, (-.05, -.03, .37), .26, '#fff4e0', bas='#ffd2b0', rot=(.16, -.22, 0), pois=FA_dCO, rp=.17, L=FA_dDP[:10]); return [b]
def FA_dfumee(s, p, r): s.boule(p, r, '#ffffff', bas=FA_dRO, sub=2)
@modele
def nidmaison(): # maison de Nid-sur-Nid : un nid geant retourne
    b = P('hutte'); f0 = P('flamme'); rd = P('rideau', 0, -2.0, 1.8); q = random.Random(12); K = 18
    f, l = FA_dgalbe([(2.02, -.12), (2.12, .5), (2.04, 1.2), (1.78, 1.95), (1.30, 2.62), (.72, 3.08), (.42, 3.22)]); T = ((FA_dPA, '#b9743c'), ('#ffe59a', '#c98a44'), ('#f4b954', '#a8623a'))
    deo_peau(b, [[f(a * .3491, u)[0] for a in range(18)] for u in (0, .3, .55, .78, 1)], ['#8a4a3c'] * 5)
    for i in range(12): FA_drang(b, f, .03 + i * .0855, K, i % 2, .060, .215, .13, *T[i % 3], par=2 if i > 7 else 3)
    for k in range(K): a = (k + 0) * 6.2832 / K; FA_dtige(b, [f(a, u)[0] + f(a, u)[1] * .06 for u in (0, .25, .5, .75, .97)], [.095, .09, .08, .065, .045], '#c9785a', n=4, bas='#8a4458')
    hors = lambda p: p.y < 0 and abs(p.x) < 1.25 and p.z < 2.15 or min((p - w).length for w in FE) < .55
    FE = [f(-1.5708 + x * .96, .37)[0] for x in (-1, 1)] + [f(1.75, .40)[0]]
    FA_dbrindilles(b, f, q, 46, ('#fff0b4', FA_dPA, '#a8506e', '#e8a848', FA_dPA), (.028, .045), (.9, 1.7), sort=.26, u=(.04, .98), sauf=hors, pente=.10)
    # la porte : un gros bourrelet de paille, un rond de bois ocre
    c = V((0, -2.13, .93)); n = 22; rond = lambda R, y, z=0: [c + V((C(i * 6.2832 / n) * R, y, S(i * 6.2832 / n) * R + z)) for i in range(n)]
    b.tour((0, -1.9, .93), [(.80, 0), (.84, .44), (.80, .47), (.02, .47)], FA_dNO, rot=(1.5708, 0, 0), n=20)
    FA_dboucle(b, rond(1.06, -.02), .27, '#ffe08a', 8, bas='#c98a44')
    for i in range(11): # liens de corde autour du bourrelet
        a = -.45 + i * .404
        if i % 2 == 0: w = V((C(a), 0, S(a))); FA_dbague(b, c + w * 1.06 + V((0, -.02, 0)), .285, .042, FA_dCD, n=9, m=4, axe=(-S(a), 0, C(a)))
    FA_dboucle(b, rond(.84, -.24), .105, FA_dOC, 6, bas='#b4583c'); b.tour((0, -2.55, -.10), [(.95, 0), (.92, .14), (.78, .19), (.02, .20)], FA_dCR, bas='#d99a8a', n=16); 
    # le rideau, roule sur sa barre et tire d'un cote
    FA_dtige(rd, [(-1.02, -2.52, 1.80), (0, -2.54, 1.83), (1.02, -2.52, 1.80)], [.055, .06, .055], FA_dBO, n=6)
    for x in (-1, 1): rd.boule((x * 1.06, -2.52, 1.80), .105, FA_dCO, bas='#c23a5c', sub=2)
    N, H = 15, 7; X = lambda i, j: -.74 + (i / (N - 1)) * (1.28 - .30 * S(min(1, j / (H - 1) * 1.1) * 1.9)); G = []
    for dy in (0, .05):
        G.append([[rd.bm.verts.new((X(i, j), -2.55 + dy - .055 * C(i * 1.35) * (.4 + j / H), 1.84 - j * (1.12 + .10 * abs(S(i * .7))) / (H - 1))) for i in range(N)] for j in range(H)])
        for j, r in enumerate(G[-1]):
            for i, v in enumerate(r): v[rd.col] = (*(lin(FA_dCR) if j >= H - 1 else lin(FA_dTU) if j == H - 2 else mix(lin('#c9663a'), lin('#f2a85a'), .55 - .5 * C(i * 1.35) * -1)), 1)
    A, B = G; fc = rd.bm.faces.new
    for j in range(H - 1):
        for i in range(N - 1): fc((A[j][i], A[j + 1][i], A[j + 1][i + 1], A[j][i + 1])); fc((B[j][i + 1], B[j + 1][i + 1], B[j + 1][i], B[j][i]))
        for i in (0, N - 1): fc((A[j][i], B[j][i], B[j + 1][i], A[j + 1][i]))
    for j in (0, H - 1):
        for i in range(N - 1): fc((A[j][i], A[j][i + 1], B[j][i + 1], B[j][i]))
    for i in range(4): x = -.66 + i * .36; FA_dbague(rd, (x, -2.54, 1.82), .085, .024, '#fff0c8', n=8, m=4, axe=(1, 0, 0))
    # les fenetres rondes
    for w in range(3):
        a = (-1.5708 - .96, -1.5708 + .96, 1.75)[w]; p, Nn, U = f(a, (.37, .37, .40)[w]); m = Matrix((U.cross(Nn), U, Nn)).transposed(); p = p + Nn * .17
        f0.boule(p + Nn * .02, (.33, .33, .10), '#ffc83e', bas='#ff9a3a', rot=m.to_euler(), sub=2); FA_dboucle(b, [p + m @ V((C(i * .4488) * .37, S(i * .4488) * .37, .06)) for i in range(14)], .085, FA_dOC, 6, bas='#b4583c')
        for d in ((1, 0, 0), (0, 1, 0)): d = m @ V(d); FA_dtige(b, [p + d * -.34 + Nn * .12, p + d * .34 + Nn * .12], [.034, .034], '#b4583c', n=4)
    # la cheminee : un petit nid, et trois plumes
    g, _ = FA_dgalbe([(.40, 3.12), (.56, 3.28), (.60, 3.46), (.54, 3.56)])
    b.tour((0, 0, 3.05), [(.36, 0), (.52, .26), (.52, .46), (.40, .48), (.30, .34), (.02, .30)], FA_dNO, n=14)
    for i, u in enumerate((.10, .52, .95)): FA_drang(b, g, u, 10, i % 2, .02, .10, .08, (FA_dPA, '#ffe59a', '#f4b954')[i], '#b9743c', par=2)
    FA_dbrindilles(b, g, q, 12, ('#fff0b4', '#a8506e', FA_dPA), (.018, .026), (.4, .8), sort=.16, u=(.2, 1), pente=.3)
    for i, (a, h, co) in enumerate(((.5, .62, (FA_dCO, '#ffc0b0', '#ffe9cf')), (1.05, .78, (FA_dJA, '#fff3b0', '#ffffff')), (1.6, .60, (FA_dTU, '#b8f4ea', '#ffe9cf')))): FA_dplume(b, [(C(a) * .44, S(a) * .44, 3.40), (C(a) * .52, S(a) * .52, 3.40 + h * .6), (C(a) * .76, S(a) * .76, 3.40 + h)], .15, co, face=(-.3, -1, .1), coches=((.55, 1 if i % 2 else -1),))
    # autour du pied : herbe et cailloux
    for i, a in enumerate((-.62, -2.45, .35, 1.3, 2.4, 3.3)): FA_dpompon(b, (C(a) * 2.32, S(a) * 2.32, .06), (.24, .24, .20), FA_dME, FA_dVB); b.boule((C(a + .13) * 2.34, S(a + .13) * 2.34, .03), (.15, .14, .11), ('#e8607e', FA_dAB, FA_dCR)[i % 3], bas=FA_dFRB, sub=1)
    return [b, f0, rd]
@modele
def grandnid(): # le nid d'Auvent : entree de la grotte. Ouverture vide |x| < 1.7, z < 3.8, du bord avant jusqu'a y = 2
    b = P('nid'); q = random.Random(21); K = 26; prof = [(3.60, -.35), (3.94, .7), (4.22, 2.0), (4.40, 3.5), (4.44, 4.8), (4.28, 5.75)]; f, l = FA_dgalbe(prof, .91); N = 13; du = .078
    trou = lambda p, e=0: p.y < 0 and abs(p.x) < 2.10 + e and p.z < 4.35 + e; bord = lambda u: math.asin(2.14 / f(0, u)[0].x)
    T = ((FA_dPA, '#a8603e'), ('#f4b954', '#94506a'), ('#ffe59a', '#b9743c'), ('#b05a78', '#5c2850'), ('#ffcf60', '#a8603e'))
    for i in range(N):
        u = .02 + i * du; z = f(0, u)[0].z; o = bord(u) if z < 4.45 else None
        FA_drang(b, f, u, K, i % 2, .10, .32, .20, *T[i % 5], par=2, a0=None if o is None else -1.5708 + o, a1=None if o is None else 4.7124 - o)
    # l'ame du nid, sombre, puis le dessus creux garni de paille
    A = [i * 6.2832 / 32 for i in range(32)]; zu = next(i / 200 for i in range(200) if f(0, i / 200)[0].z > 4.30)
    for us, ouv in (([zu * q for q in (0, .25, .5, .75, 1)], 1), ([zu, (zu + 1) / 2, 1], 0)): # en bas la peau s'arrete au bord de la porte, en haut elle fait le tour
        G = [[b.bm.verts.new(f(-1.5708 + (bord(u) + (6.2832 - 2 * bord(u)) * i / 31 if ouv else i * 6.2832 / 32), u)[0]) for i in range(32)] for u in us]
        for r in G:
            for v in r: v[b.col] = (*lin('#6a3350'), 1)
        for x, y in zip(G, G[1:]):
            for i in range(31 if ouv else 32): b.bm.faces.new((x[i], x[(i + 1) % 32], y[(i + 1) % 32], y[i]))
    R = [[V((C(a) * r, S(a) * r * .91, z + .10 * S(a * 5 + r) * (r < 4))) for a in A] for r, z in ((4.02, 5.3), (4.24, 5.80), (3.98, 6.05), (3.40, 5.60), (2.3, 5.20), (1.1, 5.05))]; deo_peau(b, R, ['#94506a', FA_dPAB, FA_dPA, '#ffe08a', '#ffe9a8', '#fff0c0'])
    # le couloir : une coque d'argile prune, fermee au fond
    def arche(e, y, bombe=0): # contour de la porte : un rectangle aux coins ronds, un peu plus grand que le vide promis
        L, H, r = 1.84 + e, 4.0 + e, .55 + e; c = [(-(L - r) - C(k * .3927) * r, H - r + S(k * .3927) * r) for k in range(5)]; c = [(-L, -.35), (-L, 1.4), (-L, 2.7)] + c + [(-.6, H), (0, H)]; c += [(-x, z) for x, z in c[-2::-1]]; return [V((x, y, z + bombe * max(0, 1 - (x / L) ** 2) * (z > 3))) for x, z in c]
    deo_peau(b, [arche(0, 2.0), arche(0, -1.2), arche(0, -3.6), arche(.05, -3.98), arche(.32, -3.88), arche(.28, 2.3)], ['#4a2446', '#6a3558', '#8a4a66', '#a8603e', '#a8603e', '#6a3350'])
    # le cadre : une grosse tresse
    L = [V((p.x, -4.00 + .16 * (abs(p.x) / 2.1) ** 2 - .10 * (p.z < 1.5), p.z)) for p in arche(.30, 0, .20)]; L = L[:3] + [L[4], L[6]] + [L[9]] + [L[-7], L[-5]] + L[-3:]
    FA_dtresse(b, L, .20, .15, (FA_dPA, '#b05a78', '#ffe59a'), 6.5, pas=52, n=6)
    for x in (-1, 1): # deux gros noeuds au pied, deux lampions-oeufs peints
        b.boule((x * 2.24, -3.98, .10), (.50, .46, .40), '#b05a78', bas='#5c2850', sub=3, bruit=.04); FA_dbague(b, (x * 2.14, -3.94, .62), .35, .085, FA_dCD, n=14, m=6)
    # brindilles dorees, grosses branches prune
    FA_dbrindilles(b, f, q, 74, ('#fff0b4', FA_dPA, '#e8a848', FA_dPA, '#c9785a'), (.05, .085), (1.5, 3.0), sort=.34, u=(.03, .99), sauf=lambda p: trou(p, .30), pente=.10)
    FA_dbrindilles(b, f, q, 20, ('#a8506e', '#7a3560', '#c4688a'), (.10, .15), (2.4, 4.2), bas='#5c2850', sort=.46, u=(.10, .97), sauf=lambda p: trou(p, .40), n=5, pente=.13)
    for i in range(26): a = i * .2417 + q.uniform(-.1, .1); r = 3.88; d = q.uniform(.12, .5); p = V((C(a) * r, S(a) * r * .91, 5.80)); u = V((C(a + d * 2), S(a + d * 2), 0)); FA_dtige(b, [p - u * .6, p + V((0, 0, .12)), p + u * .75 + V((0, 0, q.uniform(.2, .62)))], [.05, .07, .03], ('#fff0b4', FA_dPA, '#a8506e', '#e8a848')[i % 4], n=4)
    # trois grandes plumes au sommet, au-dessus de la porte
    for x, h, lx, co, ch in ((-.95, 2.25, -.75, (FA_dCO, '#ffc4b4', FA_dCR), ((.50, -1), (.70, 1))), (0, 2.75, .10, ('#ffe9cf', '#ffffff', FA_dFR), ((.45, 1), (.62, -1))), (.95, 2.20, .85, (FA_dTU, '#c0f6ec', FA_dJA), ((.52, 1), (.72, -1)))): FA_dplume(b, [(x * .8, -3.62, 5.45), (x * 1.1 + lx * .25, -3.80, 5.6 + h * .66), (x * 1.25 + lx * 1.2, -3.50, 5.6 + h * 1.2)], .82, co, coches=ch, creux=.12)
    return [b]

# ---------------------------------------------------------------- le village
def FA_dmatbois(s, pts, rs, n=8, sub=2, col=FA_dBO, bas=FA_dBOB, pied=True): # poteau de bois rose, trois cailloux au pied
    s.tube(pts, rs, col, bas=bas, n=n, sub=sub, haut=(0, 1, 0))
    if pied:
        x, y, _ = pts[0]; r = rs[0]
        for i, (a, k) in enumerate(((-.9, 1.25), (-2.4, 1.05), (.5, 1.0), (1.9, 1.2), (3.3, .9))): s.boule((x + C(a) * r * 1.5, y + S(a) * r * 1.5, r * .3), (r * k, r * k * .9, r * k * .75), ('#e8607e', FA_dAB, FA_dCR)[i % 3], bas=FA_dFRB, sub=1 if r < .11 else 2)
def FA_dfanion(s, p, l, w, col, bas, d=(1, 0, 0)): # petit triangle d'etoffe qui pend, bombe
    p = V(p); d = V(d).normalized(); y = d.cross(V((0, 0, 1))); vs = [s.bm.verts.new(q) for q in (p - d * w, p + d * w, p + d * w * .45 - V((0, 0, l * .72)), p - V((0, 0, l)), p - d * w * .45 - V((0, 0, l * .72)), p - V((0, 0, l * .38)) + y * w * .28, p - V((0, 0, l * .38)) - y * w * .28)]
    for i in range(5): s.bm.faces.new((vs[i], vs[(i + 1) % 5], vs[5])); s.bm.faces.new((vs[(i + 1) % 5], vs[i], vs[6]))
    s.fin(vs, col, bas=bas)
def FA_denroule(s, axe, R, z0, z1, r, col, n=9, m=5, **k): # corde enroulee autour d'un poteau ; axe(z) -> (x, y), R(z) rayon
    t = (z1 - z0) / (r * 1.75); N = int(t * n); FA_dtige(s, [(axe(z)[0] + C(a) * R(z), axe(z)[1] + S(a) * R(z), z) for i in range(N + 1) for z, a in ((z0 + (z1 - z0) * i / N, i * 6.2832 / n),)], [r] * (N + 1), col, n=m, **k)
@modele
def echelleliane(): # echelle de lianes, 0.7 x 3, contre un mur en +Y
    b = P('echelle'); V1, V2 = '#5fc490', '#2f8f7c'; X = lambda s, z: s * (.29 + .025 * S(z * 2.6 + s)); Y = lambda z: -.02 + .03 * S(z * 1.9)
    for s in (-1, 1): FA_dtresse(b, [(X(s, z), Y(z), z) for z in (-.05, .5, 1.0, 1.5, 2.0, 2.5, 3.02)], .036, .032, (V1, '#8fdcae'), 5 * s, pas=26, n=5, brins=2)
    for i in range(8):
        z = .24 + i * .365; t = .025 * S(i * 2.3); FA_dtige(b, [(-.38, Y(z) - .02, z - t), (0, Y(z) - .035, z + .012), (.38, Y(z) - .02, z + t)], [.040, .046, .040], '#d98a72' if i % 2 else '#c9705e', bas='#8a4458', n=6)
        for s in (-1, 1): FA_dbague(b, (X(s, z), Y(z) - .01, z + t * s), .072, .022, FA_dCD, n=7, m=4, axe=(.25 * s, 0, 1))
    for i, (s, z, a) in enumerate(((-1, .45, -2.6), (1, .82, -.4), (-1, 1.32, -2.9), (1, 1.72, -.5), (-1, 2.12, -2.5), (1, 2.46, -.2), (-1, 2.86, -2.8), (1, 2.92, -.7))):
        p = V((X(s, z), Y(z), z)); u = V((C(a), S(a) * .7, 0)); FA_dplume(b, [p, p + u * .10 + V((0, 0, .05)), p + u * .22 + V((0, 0, -.02))], .070, (V2, FA_dME, V1), T=((0, .14), (.28, .75), (.62, 1.0), (.88, .5)), face=(0, -.7, .7), sub=3)
    for s, z in ((-1, 1.68), (1, 2.86), (1, .40)): # petites fleurs corail
        for k in range(5): a = k * 1.2566; b.boule((X(s, z) + C(a) * .040, Y(z) - .062, z + S(a) * .040), (.030, .018, .030), FA_dCO, sub=1)
        b.boule((X(s, z), Y(z) - .078, z), .022, FA_dJA, sub=1)
    return [b]
@modele
def chaussettevent(): # manche a air, gonflee vers -Y ; le jeu tourne la manche autour de (0, 0, 2.4)
    b = P('mat'); m = P('manche', 0, 0, 2.4); FA_dmatbois(b, [(0, .10, -.25), (.02, .10, .8), (-.02, .10, 1.7), (0, .10, 2.55)], [.105, .085, .075, .07], n=8, sub=3); b.boule((0, .10, 2.66), .115, FA_dCO, bas='#c23a5c', sub=2)
    FA_denroule(b, lambda z: (0, .10), lambda z: .088, 1.05, 1.28, .026, FA_dCD, n=8, m=4); b.tube([(0, .10, 2.40), (0, -.02, 2.40)], [.045, .045], FA_dBOB, n=6, sub=1)
    FA_dplume(b, [(0, .10, 1.24), (.16, .06, 1.12), (.26, .04, .90)], .065, (FA_dTU, '#c0f6ec', FA_dJA), T=FA_dT2); n = 14
    # la manche : une coque creuse, sept bandes, la bouche vers le mat
    R = lambda t: .255 * (1 - .50 * t) + .030 * S(t * 3.1416 * 1.1) ; D = lambda t: 2.4 - .10 * t * t; an = lambda t, k, y=None: [(C(a) * R(t) * k, -.04 - 1.56 * t if y is None else y, D(t) + S(a) * R(t) * k) for a in (i * 6.2832 / n for i in range(n))]
    G = [an(.80, .75), an(.25, .84), an(0, .86)]; K = ['#a83a4e', '#d9604e', '#ffb8a0']
    for i in range(7):
        for t in (.015, .5, .985): t = (i + t) / 7; k = 1 + .05 * S(((t * 7) % 1) * 3.1416); G.append(an(t, k)); K.append(mix(lin(('#ff7a66', '#fff1dc')[i % 2]), lin(('#d94a5e', '#f2c4a4')[i % 2]), .0 if .3 < (t * 7) % 1 < .7 else .35))
    G.append(an(.985, .80)); K.append('#8a3050'); deo_peau(m, G, K)
    FA_dboucle(m, [(C(a) * .262, -.045, 2.4 + S(a) * .262) for a in (i * 6.2832 / 16 for i in range(16))], .036, FA_dOC, 6, bas='#b4583c')
    for a in (.52, 2.62, 4.71): FA_dtige(m, [(C(a) * .25, -.04, 2.4 + S(a) * .25), (0, .06, 2.40)], [.014, .014], '#fff0c8', n=4)
    for i in range(5): a = i * 1.2566 + .3; FA_dplume(m, [(C(a) * .11, -1.54, 2.30 + S(a) * .11), (C(a) * .15, -1.68, 2.28 + S(a) * .15), (C(a) * .19, -1.86, 2.24 + S(a) * .19)], .045, ((FA_dJA, '#fff3b0', '#ffffff'), (FA_dTU, '#c0f6ec', '#ffffff'))[i % 2], T=((0, .3), (.5, 1), (.85, .7)), face=(C(a), 0, S(a)), sub=3)
    return [b, m]
@modele
def murpattes(): # les petits ont trempe leurs pattes dans la peinture : chaque trace monte plus haut que la precedente
    b = P('mur'); n = 34; L = [(.42, 1.0, '#e8607e', FA_dFRB), (.52, .985, FA_dCR, '#f0b49c'), (.20, .975, FA_dAB, '#ee9c88'), (.66, .985, '#fff2dc', '#f4c8ac'), (.20, .97, '#f59a98', '#d9607e'), (.62, .965, FA_dCR, '#f2bca2')]; R, K = [], []; z = -.12; sg = lambda x, p: math.copysign(abs(x) ** p, x)
    for i, (h, g, col, bas) in enumerate(L):
        for t, q, k in ((0, .985, .3), (.2, 1, .85), (.8, 1, 1), (1, .985, .8)):
            an = []
            for j in range(n): a = (j + .5) * 6.2832 / n; x = sg(C(a), .62) * 2.98 * g * (1 - (1 - q) * .4); an.append(V((x, sg(S(a), .40) * .30 * (1 - (1 - q) * 2.4), z + h * t + (.03 * S(x * 1.3 + (i + (t > .5)) * 1.9) if i + t > .5 else 0) + (.10 * C(x * .9 + .5) if i == 5 and t == 1 else 0))))
            R.append(an); K.append(mix(lin(bas), lin(col), k))
        z += h
    R.append([V((p.x * .97, p.y * .55, p.z + .13)) for p in R[-1]]); K.append(FA_dCR); deo_peau(b, R, K)
    for x, y, r, h in ((-2.5, .02, .34, .20), (-1.95, .06, .26, .24), (1.35, .02, .30, .17), (1.85, .05, .38, .22)): FA_dpompon(b, (x, y, z + h - .08), (r, .26, r * .62), FA_dME, FA_dVB)
    C3 = (FA_dOC, '#ff6a58', '#22b5ac'); D = ((-2.52, .42), (-2.02, .60), (-1.55, .80), (-1.02, .98), (-.56, 1.20), (-.05, 1.38), (.42, 1.60), (.95, 1.78), (1.42, 1.99), (1.95, 2.13), (2.38, 2.34))
    for i, (x, zz) in enumerate(D): r = .27 + .03 * (i % 3 == 1); m = Matrix.Translation((x, -.302, zz + .05)) @ Matrix.Rotation(1.5708, 4, 'X') @ Matrix.Rotation(-.42 + .30 * (i % 2) - .15, 4, 'Z'); FA_dpatte(b, m, r, C3[i % 3])
    for x, zz, i in ((-2.62, 1.55, 1), (-1.75, 1.72, 2), (1.10, .62, 0), (2.10, .90, 1), (.20, .50, 2), (-.75, 2.12, 0), (.55, 2.42, 2)): m = Matrix.Translation((x, -.300, zz)) @ Matrix.Rotation(1.5708, 4, 'X'); [FA_dtrait(b, m, (C(a) * .055, S(a) * .055), (C(a) * .085, S(a) * .085), (.018, .024), .022, C3[i], n=2) for a in (k * 1.2566 + 1.57 for k in range(5))] # petites fleurs du bout du doigt
    for x, r in ((-2.85, .24), (-2.35, .15), (2.75, .26), (2.25, .14), (.4, .13)): b.boule((x, -.36, r * .3), (r, r * .85, r * .72), ('#e8607e', FA_dAB)[int(r * 50) % 2], bas=FA_dFRB, sub=2)
    return [b]
@modele
def filetcorde(): # poteau d'amarrage : cordes enroulees, fanions, un bout de filet
    b = P('poteau'); ax = lambda z: (.05 * S(z * 2.1), .02 * C(z * 3)); R = lambda z: .150 - .022 * z
    b.tube([(*ax(z), z) for z in (-.25, .3, .8, 1.3, 1.75, 2.0)], [R(z) * (1.15 if i % 2 else 1.0) for i, z in enumerate((-.25, .3, .8, 1.3, 1.75, 2.0))], FA_dBO, bas=FA_dBOB, n=10, sub=3, haut=(0, 1, 0)); b.boule((*ax(2.0), 2.04), (.165, .165, .11), '#d98a72', bas=FA_dBO, sub=2)
    for x, z, r in ((-.12, .55, .075), (.13, 1.48, .065), (-.10, 1.62, .05)): b.boule((x + ax(z)[0], -.05, z), (r, r, r * 1.2), '#c9785a', bas=FA_dBOB, sub=2)
    for z0, z1, c, c2 in ((.72, 1.00, FA_dCD, '#d9662e'), (1.10, 1.30, '#fff0c8', '#e0b27a'), (1.70, 1.86, FA_dTU, '#1f8f92')): FA_denroule(b, ax, lambda z: R(z) * 1.08 + .028, z0, z1, .036, c, n=11, m=5)
    b.tube([(.16, -.12, .92), (.30, -.20, .78), (.32, -.20, .50), (.20, -.22, .36)], [.034] * 4, FA_dCD, n=6, sub=3); b.boule((.19, -.22, .33), .062, FA_dCD, bas='#d9662e', sub=2) # bout de corde qui pend
    for r, t in ((.23, 0), (.21, .09), (.235, .17)): FA_dboucle(b, [(-.27 + C(a) * r * .55, -.17 - t * .5, .72 + S(a) * r * 1.25 - r) for a in (i * 6.2832 / 14 for i in range(14))], .034, FA_dCD, 5, bas='#e07a34') # rouleau pendu a un taquet
    b.tube([(-.10, -.08, .72), (-.27, -.30, .78)], [.045, .04], FA_dBOB, n=6, sub=1)
    for s in (-1, 1): # deux guirlandes jusqu'a des piquets
        P2 = [V((ax(1.9)[0], 0, 1.90)), V((s * .42, -.02, 1.34)), V((s * .78, -.02, .74)), V((s * 1.02, 0, .22))]; FA_dtige(b, P2, [.020] * 4, '#fff0c8', n=4, sub=3); L = [p for p, _ in vop_courbe(P2, [0] * 4, 6)]
        for i in range(4): FA_dfanion(b, L[3 + i * 4], .24, .095, (FA_dCO, FA_dJA, FA_dTU, FA_dFR)[(i + (s > 0) * 2) % 4], (FA_dFR, FA_dCD, '#1f98a0', FA_dFRB)[(i + (s > 0) * 2) % 4])
        FA_dtige(b, [(s * .98, 0, -.12), (s * 1.06, 0, .34)], [.050, .042], FA_dBO, bas=FA_dBOB, n=6); FA_dbague(b, (s * 1.03, 0, .22), .056, .024, FA_dCD, n=7, m=4)
    for i, (a, c) in enumerate(((.35, (FA_dFR, '#ffa0b0', FA_dCR)), (1.15, (FA_dJA, '#fff3b0', '#ffffff')), (1.9, (FA_dTU, '#c0f6ec', FA_dCR)))): FA_dplume(b, [(C(a) * .05, .06, 2.02), (C(a) * .16, .06, 2.02 + .24 * S(a)), (C(a) * .40, .04, 2.04 + .42 * S(a))], .085, c, coches=((.55, 1),))
    FA_dmatbois(b, [(0, 0, -.2), (0, 0, 0)], [.13, .14], n=6, sub=1); return [b]
def FA_dbande(s, pts, hs, e, cols, face=(0, -1, 0), sub=3): # ruban d'etoffe : hs = demi-largeurs, cols = couleurs en long
    A = vop_courbe(pts, hs, sub); F = V(face); m = len(A) - 1; vs = []; prec = None
    for i, (p, w) in enumerate(A):
        t = (A[min(i + 1, m)][0] - A[max(i - 1, 0)][0]).normalized(); x = t.cross(F).normalized(); y = x.cross(t); an = [s.bm.verts.new(q) for q in (p - x * w, p + y * e, p + x * w, p - y * e)]; c = lin(cols[min(len(cols) - 1, int(i / (m + .01) * len(cols)))])
        for j, v in enumerate(an): v[s.col] = (*(z * (1 if j % 2 else .84) for z in c), 1)
        for q in range(4 if prec else 0): s.bm.faces.new((prec[q], prec[(q + 1) % 4], an[(q + 1) % 4], an[q]))
        if i in (0, m): s.bm.faces.new(an if i else an[::-1])
        prec = an
def FA_dchaussette(s, p, u, col, bande, sens=1): # chaussette rayee pendue par le haut en p
    x, y, z = p; h = (0, 1, 0); n0 = len(s.bm.verts); s.tube([(x, y, z), (x, y, z - .20 * u), (x + sens * .02 * u, y, z - .40 * u), (x + sens * .13 * u, y, z - .50 * u), (x + sens * .27 * u, y, z - .52 * u)], [(.095 * u, .06 * u), (.095 * u, .06 * u), (.105 * u, .065 * u), (.105 * u, .065 * u), (.085 * u, .06 * u)], col, n=9, sub=4, haut=h)
    for i, v in enumerate(VO_dneuf(s, n0)):
        k = i // 9
        if k < 3 or k in (6, 7, 10, 11) or k > 18: v[s.col] = (*lin(bande), 1)
@modele
def pontcorde(): # tout est attache, meme la soupe. Corde de 5 m
    b = P('corde'); z = lambda x: 2.16 - .30 * (1 - (x / 2.5) ** 2); O = '#fff0c8'
    for s in (-1, 1): FA_dmatbois(b, [(s * 2.46, 0, -.25), (s * 2.54, 0, .8), (s * 2.50, 0, 1.6), (s * 2.52, 0, 2.36)], [.135, .115, .10, .09], n=9, sub=2); b.boule((s * 2.52, 0, 2.42), (.14, .14, .11), '#d98a72', bas=FA_dBO, sub=2); FA_denroule(b, lambda q: (s * 2.51, 0), lambda q: .118, 2.06, 2.24, .032, FA_dCD, n=9, m=5)
    FA_dtresse(b, [(x, 0, z(x)) for x in (-2.5, -1.7, -.85, 0, .85, 1.7, 2.5)], .026, .024, (FA_dCD, '#ffb868'), 13, pas=52, n=4, brins=2)
    # la marmite de soupe
    x = -.10; zz = z(x); y0 = zz - 1.06; b.tour((x, 0, y0), lisse([(.10, 0), (.30, .06), (.385, .22), (.34, .38), (.38, .43), (.315, .44), (.30, .36), (.02, .36)], 2), '#e8607e', bas='#a8305c', n=20)
    b.tour((x, 0, y0 + .345), [(.31, 0), (.31, .03), (.02, .045)], '#ffb03a', n=18); FA_dbague(b, (x, 0, y0 + .20), .392, .026, FA_dCR, n=18, m=4)
    for i in range(3): a = i * 2.0944 - .5; FA_dtige(b, [(x + C(a) * .35, S(a) * .35, y0 + .42), (x + C(a) * .20, S(a) * .20, zz - .30), (x, 0, zz + .01)], [.020] * 3, O, n=4)
    for c, d, r in (((.10, -.10), FA_dCO, .055), ((-.13, -.05), FA_dME, .05), ((.02, .13), '#fff3dc', .06), ((-.05, -.17), FA_dCO, .04)): b.boule((x + c[0], c[1], y0 + .39), (r, r, r * .7), d, sub=1)
    FA_dtige(b, [(x + .10, .03, y0 + .30), (x + .30, .05, y0 + .60), (x + .40, .05, y0 + .74)], [.026, .024, .032], '#ffd9a0', n=5) # la cuillere
    for i, (dx, h, r) in enumerate(((.02, .56, .07), (-.06, .68, .055))): b.boule((x + dx, -.02, y0 + h), (r, r * .9, r), '#ffffff', bas=FA_dRO, sub=2)
    # chaussettes, pot, fanions
    for px, u, c, k, s in ((-1.62, 1.45, FA_dFR, FA_dCR, -1), (-1.12, 1.25, FA_dTU, FA_dJA, 1), (1.72, 1.35, FA_dJA, FA_dCO, 1)): FA_dchaussette(b, (px, 0, z(px) + .02), u, c, k, s); FA_dtige(b, [(px, -.075, z(px) - .08), (px, -.05, z(px) + .08)], [.026, .020], '#c9785a', n=4)
    x = .88; zz = z(x); FA_dtige(b, [(x, 0, zz), (x, 0, zz - .26)], [.020, .020], O, n=4); b.tour((x, 0, zz - .74), lisse([(.10, 0), (.19, .10), (.20, .22), (.12, .33), (.13, .38), (.155, .41), (.11, .41)], 2), FA_dVE, bas='#2f8f92', n=14); FA_dbague(b, (x, 0, zz - .57), .204, .022, FA_dCR, n=14, m=4)
    b.tour((x, 0, zz - .335), [(.15, 0), (.16, .03), (.10, .07), (.02, .09)], '#d98a72', bas='#a8506e', n=12); FA_dbague(b, (x, 0, zz - .40), .145, .024, FA_dCD, n=10, m=4)
    for i, px in enumerate((-2.18, -.66, .44, 1.32, 2.24)): FA_dfanion(b, (px, 0, z(px) - .02), .36, .14, (FA_dCO, FA_dJA, FA_dTU, FA_dFR, FA_dME)[i], (FA_dFR, FA_dCD, '#1f98a0', FA_dFRB, FA_dVB)[i])
    return [b]
@modele
def lampeplume(): # un oeuf qui luit dans un petit nid, au bout d'un baton ; centre de l'oeuf (0, 0, 2.26)
    b = P('socle'); f = P('flamme'); ax = lambda z: (.05 * S(z * 1.9), 0); FA_dmatbois(b, [(*ax(z), z) for z in (-.25, .3, .9, 1.5, 1.92)], [.115, .085, .075, .07, .08], n=8, sub=2); x0 = ax(1.95)[0]
    for i in range(5): a = i * 1.2566 + .3; FA_dtige(b, [(x0, 0, 1.72), (x0 + C(a) * .16, S(a) * .16, 1.84), (x0 + C(a) * .27, S(a) * .27, 2.04)], [.045, .042, .028], FA_dBO, bas=FA_dBOB, n=5) # la fourche
    g, _ = FA_dgalbe([(.13, 1.90), (.25, 1.98), (.30, 2.10)]); b.tour((x0, 0, 1.86), [(.10, 0), (.24, .08), (.27, .20), (.20, .20), (.02, .12)], '#c07f3a', n=12)
    h = lambda a, u: (g(a, u)[0] + V((x0, 0, 0)), *g(a, u)[1:])
    for i, u in enumerate((.15, .58, 1.0)): FA_drang(b, h, u, 10, i % 2, .012, .058, .05, (FA_dPA, '#ffe59a', '#f7c258')[i], '#b9743c', par=2)
    FA_dbrindilles(b, h, random.Random(3), 12, (FA_dPA, '#fff0b4', '#a8506e'), (.010, .015), (.25, .45), sort=.09, u=(.2, 1), pente=.3)
    FA_doeuf(f, (x0, 0, 2.27), .215, '#ffd44e', bas='#ff9a2a', sub=3, pois='#f0702c', rp=.19, L=FA_dDP)
    FA_denroule(b, ax, lambda z: .092, 1.40, 1.60, .026, FA_dCD, n=8, m=4)
    for i, (a, l, c) in enumerate(((-.5, .46, (FA_dCO, '#ffc4b4', FA_dCR)), (-2.6, .40, (FA_dTU, '#c0f6ec', FA_dJA)), (-1.5, .34, (FA_dJA, '#fff3b0', '#ffffff')))): u = V((C(a), S(a) * .6, 0)); p = V((ax(1.5)[0], 0, 1.46)); FA_dplume(b, [p + u * .08, p + u * .20 + V((0, 0, -l * .45)), p + u * .24 + V((0, 0, -l))], .075, c, face=(C(a) * .4, -1, .2), coches=((.55, 1),))
    return [b, f]
@modele
def tablevents(): # l'etabli de Ficelle, 2 m ; le cerf-volant attend son dernier morceau. Dessus a z = 0.80
    b = P('table'); Z = .80
    for i, (y, c) in enumerate(((-.31, '#d98a72'), (0, '#e59a80'), (.31, '#d08068'))): FA_dtige(b, [(-1.0 - .04 * (i % 2), y, Z - .055), (0, y, Z - .05), (1.0 + .03 * (i % 2), y, Z - .055)], [.165, .162, .165], c, bas='#9a4c5c', n=8, plat=.34) # trois planches rondes
    for x in (-1, 1):
        for s in (-1, 1): FA_dtige(b, [(x * .74, s * .40, -.06), (x * .72, -s * .02, .40), (x * .70, -s * .26, .74)], [.070, .062, .055], FA_dBO, bas=FA_dBOB, n=7, sub=2)
        FA_denroule(b, lambda z: (x * .72, 0), lambda z: .085, .34, .46, .024, FA_dCD, n=9, m=4)
    FA_dtige(b, [(-.72, 0, .22), (.72, 0, .22)], [.042, .042], FA_dBO, bas=FA_dBOB, n=6)
    # le cerf-volant : dresse contre un chevalet, trois pieces cousues sur quatre
    o = V((-.30, .10, Z + .55)); m = Matrix.Rotation(-.24, 3, 'X') @ Matrix.Rotation(.12, 3, 'Y'); at = lambda x, z, y=0: o + m @ V((x, y, z)); h, c, l, d = .50, .14, .46, -.60
    def piece(P3, col, bas): # une peau un peu bombee, cousue
        k = sum((V(p) for p in P3), V((0, 0))) / 3; F = [(p[0] * .97 + k.x * .03, p[1] * .97 + k.y * .03) for p in P3]; vs = [b.bm.verts.new(at(x, z, y)) for y in (-.030, .012) for x, z in F] + [b.bm.verts.new(at(k.x, k.y, -.060)), b.bm.verts.new(at(k.x, k.y, .02))]
        for i in range(3): j = (i + 1) % 3; b.bm.faces.new((vs[i], vs[j], vs[6])); b.bm.faces.new((vs[3 + j], vs[3 + i], vs[7])); b.bm.faces.new((vs[j], vs[i], vs[3 + i], vs[3 + j]))
        b.fin(vs, col, bas=bas)
    piece(((0, h), (-l, c), (0, c)), FA_dTU, '#22a0a4'); piece(((0, c), (-l, c), (0, d)), FA_dCO, '#d94a5e'); piece(((0, h), (0, c), (l, c)), FA_dOC, '#c9663a')
    for p, q in (((0, h + .05), (0, d - .04)), ((-l - .05, c), (l + .05, c))): FA_dtige(b, [at(*p, -.045), at(*q, -.045)], [.022, .022], '#fff0c8', n=5)
    for p, q in (((0, d), (l, c)), ((0, h), (l, c))): FA_dtige(b, [at(*p, -.02), at(*q, -.02)], [.012, .012], FA_dCD, n=4)
    FA_dbague(b, at(0, c, -.05), .036, .018, FA_dCD, n=7, m=4, axe=(0, 1, 0))
    for i in range(5): t = .18 + i * .16; x, z = -l * (1 - t), c + (h - c) * t; FA_dtige(b, [at(x - .03, z + .0, -.05), at(x + .03, z - .05, -.05)], [.009, .009], '#ffffff', n=3); x, z = -l * (1 - t), c + (d - c) * t; FA_dtige(b, [at(x - .01, z - .03, -.05), at(x + .05, z + .02, -.05)], [.009, .009], '#ffffff', n=3)
    for x in (-.52, -.08): FA_dtige(b, [(x, .16, Z), (x + .02, .28, Z + .52)], [.026, .022], FA_dBO, n=5)
    FA_dtige(b, [(-.30, .30, Z), (-.30, .16, Z + .60)], [.026, .022], FA_dBOB, n=5)
    # la quatrieme piece attend sur la table, avec l'aiguille d'os
    k0 = V((.33, -.22, Z + .015)); vs = [b.bm.verts.new(k0 + V(p)) for p in ((-.20, -.13, 0), (.24, -.10, 0), (.10, .20, 0), (-.20, -.13, .022), (.24, -.10, .022), (.10, .20, .022), (.05, -.01, .045))]
    for i in range(3): j = (i + 1) % 3; b.bm.faces.new((vs[3 + i], vs[3 + j], vs[6])); b.bm.faces.new((vs[i], vs[j], vs[3 + j], vs[3 + i]))
    b.bm.faces.new(vs[:3][::-1]); b.fin(vs, FA_dJA, bas=FA_dCD); FA_dtige(b, [(.22, -.30, Z + .065), (.36, -.22, Z + .068), (.50, -.13, Z + .065)], [.010, .016, .006], '#ffffff', n=5)
    # bobine, pot de plumes, rouleaux
    for z, r in ((0, .125), (.21, .125)): b.tour((.80, -.16, Z + z), [(r, 0), (r + .01, .02), (r, .045)], '#d98a72', bas='#a8506e', n=14)
    for i in range(4): FA_dbague(b, (.80, -.16, Z + .065 + i * .042), .078, .032, (FA_dCD, '#ffb868')[i % 2], n=11, m=5)
    b.tour((.68, .22, Z), lisse([(.085, 0), (.125, .08), (.115, .18), (.09, .23), (.11, .26), (.08, .25)], 2), FA_dCR, bas='#e59a80', n=13); FA_dbague(b, (.68, .22, Z + .10), .126, .016, FA_dFR, n=13, m=4)
    for a, l1, co in ((.4, .42, (FA_dFR, '#ffa0b0', FA_dCR)), (1.7, .52, (FA_dJA, '#fff3b0', '#ffffff')), (2.8, .40, (FA_dTU, '#c0f6ec', '#ffffff'))): FA_dplume(b, [(.68 + C(a) * .03, .22, Z + .12), (.68 + C(a) * .09, .23, Z + .12 + l1 * .6), (.68 + C(a) * .20, .23, Z + .12 + l1)], .062, co, T=FA_dT2)
    for i, (x, l1, co) in enumerate(((-.80, .50, (FA_dFR, '#ff8fa0')), (-.62, .36, (FA_dJA, '#fff3b0')), (.06, .44, (FA_dTU, '#a8f0e6')), (.56, .32, (FA_dCO, '#ffc4b4')))): # rubans qui debordent
        FA_dbande(b, [(x + .03, -.16, Z + .02), (x, -.40, Z + .035), (x, -.52, Z - .06), (x + .03, -.54, Z - .06 - l1 * .5), (x - .02, -.51, Z - .06 - l1)], [.048] * 5, .008, [co[j % 2] for j in range(7)], face=(0, -.7, .7))
    for x, y, r, co in ((-.82, .14, .085, FA_dFR), (-.86, .30, .075, FA_dTU)): FA_dtige(b, [(x - .0, y - .17, Z + r), (x, y + .12, Z + r)], [r, r], co, n=9); FA_dbague(b, (x, y - .17, Z + r), r * .62, .012, '#fff3dc', n=8, m=3, axe=(0, 1, 0))
    return [b]

# ---------------------------------------------------------------- le lointain et la mer de nuages
@modele
def colonnenue(): # falaise lointaine, posee dans la mer de nuages ; repetee tout autour du monde
    b = P('colonne'); n = 18; g = (1.18, 1.02, 1.08, .86, .94, .72, .82, .74, .90, .94, 1.12); H = (3.4, 1.5, 3.0, 1.2, 3.2, 1.4, 2.8, 1.2, 2.9, 1.5, 2.6); K = ((FA_dFR, FA_dFRB), (FA_dCR, '#ffd2b4'), ('#e8607e', '#a83a64'), (FA_dAB, '#f8a890'))
    cont = lambda a, i=0: 5.0 * (1 + .10 * S(2 * a + .6 + i * .15) + .07 * S(3 * a + 1.7) + .035 * S(7 * a + i))
    z = FA_dstrates(b, cont, [(h, w, *K[i % 4]) for i, (h, w) in enumerate(zip(H, g))], n, -14, onde=.16, anneaux=2)
    FA_dglace(b, lambda a: cont(a, 10) * 1.10, z + .12, n, FA_dME, FA_dVB, ep=.45, coule=3.3, k=4, ph=.4, haut=1.3); return [b]
@modele
def bossenue(): # grosse bosse de la mer de nuages, 7 x 2.2
    b = P('nue')
    for x, y, rx, ry, h, n, m in ((-.15, .15, 2.05, 1.65, 2.2, 18, 6), (2.0, -.25, 1.55, 1.30, 1.35, 14, 5), (-2.15, -.20, 1.40, 1.25, 1.60, 14, 5)):
        n0 = len(b.bm.verts); R = []
        for q in range(m): t = q * 1.36 / (m - 1); f = C(t) ** .80 * (.90 if q == 0 else 1); R.append([V((x + C(a) * f * rx * (1 + .05 * S(3 * a + x)), y + S(a) * f * ry * (1 + .05 * S(3 * a + x)), -.12 + (h + .12) * S(t + .02))) for a in (i * 6.2832 / n for i in range(n))])
        deo_peau(b, R, ['#ffffff'] * m)
        for v in VO_dneuf(b, n0): k = max(0, min(1, v.co.z / h)); c = mix(lin('#f39cbe'), lin(FA_dRO), k * 2.6) if k < .38 else mix(lin(FA_dRO), lin('#ffffff'), (k - .38) * 2.4); v[b.col] = (*c, 1)
    return [b]

# ---------------------------------------------------------------- la grotte
def FA_dcplume(s, p, d, l, w, tons, face): # plume de cristal : quatre facettes nettes, des dents sur les bords ; tons = (pied, milieu, bout)
    p, d = V(p), V(d).normalized(); x = d.cross(V(face)).normalized(); y = x.cross(d); T = ((0, .22, .5), (.16, .40, .9), (.30, .92, 1), (.38, .74, 1), (.54, 1.0, .9), (.61, .78, .85), (.76, .82, .65), (.82, .58, .55)); t = [lin(c) for c in tons]; B = p + d * l; e = w * .42
    for i, (sx, sy, k) in enumerate(((-1, 1, 1.12), (1, 1, .86), (1, -1, .72), (-1, -1, .92))):
        prec = None; vs = []
        for h, q, g in T:
            c = p + d * l * h + d * w * -.25 * (1 if q > .8 else 0); m = p + d * l * h; an = [s.bm.verts.new(c + x * sx * w * q), s.bm.verts.new(m + y * sy * e * g)]
            for j, v in enumerate(an): z = mix(t[0], t[1], h / .40) if h < .4 else mix(t[1], t[2], (h - .4) / .45); v[s.col] = (*(min(1, o * k * (1.12 if j else .96)) for o in z), 1)
            if prec: s.bm.faces.new((prec[0], prec[1], an[1], an[0]) if sx * sy < 0 else (prec[0], an[0], an[1], prec[1]))
            prec = an
        b = s.bm.verts.new(B); b[s.col] = (*(min(1, o * k * 1.1) for o in t[2]), 1); s.bm.faces.new((prec[0], prec[1], b) if sx * sy < 0 else (prec[1], prec[0], b))
@modele
def cristalplume(): # lampe de la grotte : un bouquet de plumes de cristal
    b = P('socle'); f = P('flamme'); RO, OR = ('#b01e66', '#e8508c', '#f896ba'), ('#d8541c', '#f09a1e', '#f8c848')
    for x, y, r, c in ((0, .06, .40, '#8a4a78'), (.36, -.08, .27, '#a85a84'), (-.37, -.06, .29, '#96527e'), (.08, -.32, .24, '#b86a8c'), (-.24, .32, .27, '#8a4a78'), (.30, .30, .23, '#96527e'), (-.20, -.36, .17, '#c47a94')): b.boule((x, y, .03), (r, r * .92, r * .66), c, bas='#4a2450', sub=3 if r > .3 else 2, bruit=.04, freq=3)
    for i, (x, y, dx, dy, l, w, t) in enumerate(((0, .06, .03, .10, 1.36, .23, RO), (.15, 0, .42, .02, 1.06, .19, OR), (-.16, .02, -.42, .04, 1.12, .20, OR), (.02, -.14, .16, -.52, .80, .16, RO), (-.12, -.12, -.38, -.62, .66, .14, RO), (.26, -.08, .85, -.30, .72, .14, RO), (-.28, .06, -.92, -.02, .70, .14, RO), (.05, .24, .25, .62, .88, .17, OR))): FA_dcplume(f, (x, y, .10), (dx, dy, 1), l, w, t, (dx * .2, -1, .12) if i < 6 else (0, -1, .2))
    for x, y, r in ((.46, -.26, .055), (-.44, -.28, .05), (.20, -.46, .045), (-.05, -.50, .035)): f.boule((x, y, .10), (r, r, r * 1.5), '#e8508c', sub=1)
    return [b, f]
@modele
def paillenid(): # paquet de paille de la grotte
    b = P('paille'); q = random.Random(17); b.boule((0, 0, .06), (.60, .50, .46), '#e8a848', bas='#a8603e', sub=2)
    for v in b.bm.verts: v.co.z = max(v.co.z, -.04)
    for i in range(30):
        a = i * 2.4; t = .02 + .95 * (i % 9) / 9; r = .64 * C(t * 1.3); z = .07 + .52 * S(t * 1.3); d = a + 1.57 + q.uniform(-.55, .55); u = V((C(d), S(d) * .85, 0)); p = V((C(a) * r, S(a) * r * .85, z)); N = V((C(a) * C(t), S(a) * C(t), S(t) + .2)).normalized(); l = q.uniform(.34, .52); w = q.uniform(.044, .062)
        FA_dtige(b, [p - u * l + N * q.uniform(-.10, .08), p + N * .05, p + u * l + N * q.uniform(-.08, .14)], [w * .7, w, w * .5], ('#fff0b4', '#ffe08a', '#e8a848', FA_dPA, '#a8506e', FA_dPA, '#ffe59a')[i % 7], n=4, bas='#c9853e' if i % 7 == 2 else None)
    for a, z, l, c in ((-1.0, .50, .50, (FA_dRO, '#ffffff', FA_dCO)),): FA_dplume(b, [(C(a) * .35, S(a) * .35, z), (C(a) * .52, S(a) * .52, z + l * .55), (C(a) * .72, S(a) * .72, z + l * .9)], .10, c, T=FA_dT2, face=(0, -1, .3), leger=True)
    return [b]
