# Terre 5, le Volcan Ronron : le gros chat, sa tete dans la falaise, les petites betes et les gens des bains (noms propres a ce fichier : vop_ et VOP_)
VOP_BAS1, VOP_BASM, VOP_BAS2 = '#7a6390', '#584468', '#3d2c4c'
VOP_LAVE, VOP_LAVEO, VOP_LAVEJ = '#ff6f8f', '#ff9a4a', '#ffd36a'
VOP_CREME, VOP_CREMEB, VOP_PAD, VOP_IVOIRE, VOP_ENCRE = '#fff0d8', '#f0b8a0', '#ff9fb8', '#fff0cf', '#2a1622'
VOP_COUL = ('#a82a5c', VOP_LAVE, VOP_LAVEJ)   # bord, milieu et coeur d'une coulee

# ---- pate a modeler : des formes qui fondent les unes dans les autres. Chaque forme rend la distance d'un point a sa surface
def vop_oeuf(p, r, rot=(0, 0, 0)):
    c = V(p); a, b, d = r if isinstance(r, tuple) else (r, r, r); m = Euler(rot).to_matrix().transposed(); g = min(a, b, d)
    def f(q):
        x, y, z = m @ (q - c); x /= a; y /= b; z /= d; k = math.sqrt(x * x + y * y + z * z)
        return k * (k - 1) / math.sqrt((x / a) ** 2 + (y / b) ** 2 + (z / d) ** 2) if k > 1e-4 else -g
    return f
def vop_tige(a, b, ra, rb):
    a, b = V(a), V(b); u = b - a; l = u.length_squared
    def f(q): t = max(0, min(1, (q - a).dot(u) / l)); return (q - a - u * t).length - ra - (rb - ra) * t
    return f
def vop_boite(p, t, r): # boite aux coins ronds ; t : demi-tailles
    c, T = V(p), V(t) - V((r, r, r))
    def f(q): d = q - c; e = V([max(abs(d[i]) - T[i], 0) for i in range(3)]); return e.length + min(max(abs(d[i]) - T[i] for i in range(3)), 0) - r
    return f
def vop_union(L, k): # k : largeur du fondu ; un couple (forme, k) a le sien
    L = [g if isinstance(g, tuple) else (g, k) for g in L]
    def f(q):
        d = L[0][0](q)
        for g, w in L[1:]:
            e = g(q); h = w - abs(d - e); d = min(d, e)
            if h > 0: d -= h * h / w * .25
        return d
    return f
def vop_moins(f, g, k):
    def r(q): d, e = f(q), -g(q); h = max(k - abs(d - e), 0); return max(d, e) + h * h / k * .25
    return r
def vop_pente(f, p, e=.004): return V([f(p + u) - f(p - u) for u in (V((e, 0, 0)), V((0, e, 0)), V((0, 0, e)))]).normalized()
def vop_colle(f, p, n=4): # pose un point sur la surface ; rend le point et la normale
    p = V(p); m = V((0, 0, 1))
    for _ in range(n): m = vop_pente(f, p); p = p - m * f(p)
    return p, m
def vop_sculpte(s, f, a, b, pas, col, peint=None, **k):
    """Peau d'une forme fondue, faite de petits carres de cote pas. peint(point, normale) rend (couleur, force) ou None."""
    N = [int(math.ceil((b[i] - a[i]) / pas)) + 1 for i in range(3)]; X, Y, Z = N
    D = [f(V((a[0] + i * pas, a[1] + j * pas, a[2] + l * pas))) for i in range(X) for j in range(Y) for l in range(Z)]
    def I(i, j, l): return (i * Y + j) * Z + l
    CO = [(i, j, l) for i in (0, 1) for j in (0, 1) for l in (0, 1)]; AR = [(p, q) for p in range(8) for q in range(p + 1, 8) if sum(CO[p][t] != CO[q][t] for t in range(3)) == 1]; W, vs = {}, []
    for i in range(X - 1):
        for j in range(Y - 1):
            for l in range(Z - 1):
                e = [D[I(i + x, j + y, l + z)] for x, y, z in CO]
                if min(e) >= 0 or max(e) < 0: continue
                c = V((0, 0, 0)); n = 0
                for p, q in AR:
                    if (e[p] < 0) != (e[q] < 0): t = e[p] / (e[p] - e[q]); c += V(CO[p]).lerp(V(CO[q]), t); n += 1
                c /= n; W[i, j, l] = v = s.bm.verts.new((a[0] + (i + c.x) * pas, a[1] + (j + c.y) * pas, a[2] + (l + c.z) * pas)); vs.append(v)
    for i in range(1, X - 1):
        for j in range(1, Y - 1):
            for l in range(1, Z - 1):
                d = D[I(i, j, l)] < 0
                for q, (x, y, z) in enumerate(((1, 0, 0), (0, 1, 0), (0, 0, 1))):
                    if d != (D[I(i + x, j + y, l + z)] < 0):
                        t = [(i, j - 1, l - 1), (i, j, l - 1), (i, j, l), (i, j - 1, l)] if q == 0 else ([(i - 1, j, l - 1), (i - 1, j, l), (i, j, l), (i, j, l - 1)] if q == 1 else [(i - 1, j - 1, l), (i, j - 1, l), (i, j, l), (i - 1, j, l)])
                        t = [W[w] for w in t]; s.bm.faces.new(t if d else t[::-1])
    for v in vs: v.co = vop_colle(f, v.co, 2)[0]
    s.fin(vs, col, **k)
    if peint:
        for v in vs:
            c = peint(v.co, v.normal)
            if c: v[s.col] = (*mix(v[s.col], lin(c[0]), c[1]), 1)
    return s
def vop_courbe(P, R, sub): # courbe douce passant par des points, avec une largeur
    P = [V(p) for p in P]; A = []
    for i in range(len(P) - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for j in range(sub): t = j / sub; A.append((.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3), R[i] + (R[i + 1] - R[i]) * t))
    return A + [(P[-1], R[-1])]
def vop_ruban(s, f, pts, ls, e, cols=VOP_COUL, sub=4):
    """Bande bombee qui epouse la surface f ; ls : demi-largeurs, e : relief, cols : bord, milieu, coeur."""
    A = [(*vop_colle(f, p), w) for p, w in vop_courbe(pts, ls, sub)]; rings = []; T = [lin(c) for c in cols]
    for i, (p, n, w) in enumerate(A):
        t = (A[min(i + 1, len(A) - 1)][0] - A[max(i - 1, 0)][0]).normalized(); x = n.cross(t).normalized(); ring = []
        for u, h, c in ((-1, -.35, 0), (-.66, .8, 1), (0, 1.1, 2), (.66, .8, 1), (1, -.35, 0), (0, -1.5, 0)):
            q, m = vop_colle(f, p + x * u * w, 2); v = s.bm.verts.new(q + m * h * e); g = 1 + .07 * noise.noise(q * 3.1); v[s.col] = (*(z * g for z in T[c]), 1); ring.append(v)
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for q in range(6): s.bm.faces.new((a[q], a[(q + 1) % 6], b[(q + 1) % 6], b[q]))
    s.bm.faces.new(rings[0][::-1]); s.bm.faces.new(rings[-1]); return s
def vop_trait(s, f, pts, rs, col, haut=0, n=6, sub=3): # trait de pinceau pose sur la surface
    L = [vop_colle(f, p) for p in pts]; return s.tube([p + m * haut for p, m in L], rs, col, n=n, sub=sub)
def vop_chemin(pts, rs): return vop_union([vop_tige(pts[i], pts[i + 1], rs[i], rs[i + 1]) for i in range(len(pts) - 1)], .04) # boudin suivant des points
def vop_flamme(s, pts, r, pas, langue=None): # langue de feu en goutte : jaune au coeur, orange puis rose au bout ; langue : petite flammeche de cote
    A = vop_courbe(pts, [r * q for q in (.72, 1.0, .60, .06)], 3); L = [vop_chemin([p for p, w in A], [w for p, w in A])]; z0, z1 = A[0][0].z - r, A[-1][0].z
    if langue: L.append((vop_chemin(langue, [r * .5, r * .36, r * .04]), r * .5))
    F = vop_union(L, .01); T = [p for p, w in A] + [V(p) for p in langue or []]; a, b = ([g(p[i] for p in T) + d * (r * 1.1 + pas * 2) for i in range(3)] for g, d in ((min, -1), (max, 1)))
    def c(p, n): t = (p.z - z0) / (z1 - z0) + .08 * noise.noise(p * 2.0 / r); i = max(0, min(2.999, t * 3.6 - .35)); G = ('#ffe27a', '#ffb52e', '#ff7a3a', '#ff4f74'); return mix(lin(G[int(i)]), lin(G[int(i) + 1]), min(1, (i % 1) * 2.2)), 1
    vop_sculpte(s, F, a, b, pas, VOP_LAVE, peint=c)
def vop_vers(d): return tuple(V((0, 0, 1)).rotation_difference(V(d).normalized()).to_euler())
def vop_colonne(s, p, d, r, h, col=VOP_BAS1, bas=VOP_BASM, dessus='#b9a2c8'): # petite colonne de basalte a six pans qui pousse vers d ; bout clair
    n0 = len(s.bm.verts); s.tour(p, [(r * .9, 0), (r, h * .3), (r * .94, h - r * .28), (r * .66, h), (r * .1, h + r * .06)], col, rot=vop_vers(d), n=6, bas=bas); u = V(d).normalized(); p = V(p)
    for v in list(s.bm.verts)[n0:]:
        if (v.co - p).dot(u) > h - r * .1: v[s.col] = (*lin(dessus), 1)

# ---- le gardien
def vop_tete_ronron(): # la forme du crane et celle du museau, partagees par toutes les pieces de la tete
    k = vop_union([vop_oeuf((0, -1.62, 3.02), (1.34, 1.02, .98)), vop_oeuf((0, -1.95, 2.30), (.80, .66, .46)), vop_oeuf((0, -2.35, 2.80), (.55, .35, .5))] + [(vop_oeuf((x * 1.02, -1.98, 2.42), (.72, .72, .66), (0, x * .25, 0)), .24) for x in (-1, 1)] + [(vop_tige((0, -1.5, 3.7), (0, -1.5, 4.12), .56, .30), .16)], .32)

    m = vop_union([vop_oeuf((x * .33, -2.62, 2.42), (.45, .34, .32), (0, x * .34, 0)) for x in (-1, 1)] + [vop_oeuf((0, -2.52, 2.08), (.32, .28, .18))], .06); return k, m, vop_moins(k, vop_oeuf((0, -1.5, 4.46), (.27, .27, .34)), .05)   # la derniere a son cratere
VOP_QUEUE = [(0, 2.3, 1.75), (0, 2.85, 1.60), (0, 3.25, 2.05), (0, 3.30, 2.8), (0, 3.18, 3.55), (.22, 3.05, 4.10), (.70, 2.98, 4.32), (1.12, 2.95, 4.12)]
@modele
def ronron(): # le Volcan Ronron : gros matou boudeur de basalte raye de lave. 4.6 m aux oreilles, face vers -Y
    FC = vop_union([vop_oeuf((0, .75, 1.95), (1.38, 1.65, 1.14)), vop_oeuf((0, -.50, 1.95), (1.12, .85, 1.0)), vop_oeuf((0, 1.62, 1.78), (1.36, .98, 1.06)), vop_oeuf((0, .45, 1.35), (1.15, 1.45, .70))], .35); K, MU, KC = vop_tete_ronron()
    c = P('corps', 0, .6, 1.5); vop_sculpte(c, FC, (-1.6, -1.6, .4), (1.6, 2.9, 3.4), .13, VOP_BAS1, bas=VOP_BAS2)
    FV = vop_union([vop_oeuf((0, -1.08, 1.78), (.86, .52, .80)), vop_oeuf((0, .25, 1.08), (.95, 1.40, .53))], .3); w = P('ventre', 0, .6, 1.5); vop_sculpte(w, FV, (-1.1, -1.8, .4), (1.1, 1.8, 2.7), .15, VOP_CREME, bas=VOP_CREMEB)
    for x, z, l in ((-.24, 1.30, .22), (.24, 1.30, .22), (-.42, 1.62, .24), (.42, 1.62, .24), (0, 1.55, .30)): p, n = vop_colle(FV, (x, -1.7, z)); w.tube([p - n * .12 + V((0, 0, .20)), p + n * .02, p + n * .07 + V((x * .12, 0, -l))], [.25, .23, .08], VOP_CREME, bas='#ffdcc0', n=9, haut=(0, 1, 0), sub=3)   # meches du plastron
    r = P('rayures', 0, .6, 1.5)
    for y, l, w0 in ((-.30, 1.0, .13), (.28, 1.65, .17), (.86, 1.8, .20), (1.44, 1.7, .19), (1.98, 1.3, .16)): vop_ruban(r, FC, [(S(a * l) * 1.4, y + .34 * abs(a) ** 1.5, 1.9 + C(a * l) * 1.2) for a in (-1, -.6, -.2, .2, .6, 1)], [.02, w0 * .8, w0, w0, w0 * .8, .02], .05)
    t = P('tete', 0, -1.4, 2.6)
    def peau(p, n): # tour des yeux plus clair, joues roses
        x = abs(p.x); a = math.hypot((x - .58) / .52, (p.z - 3.0) / .50); b = math.hypot((x - 1.14) / .36, (p.z - 2.50) / .25)
        if p.z > 3.95 and math.hypot(p.x, p.y + 1.5) < .27: return VOP_LAVEO, 1
        if n.y < -.05: return ('#8f79a6', max(0, min(1, (1 - a) / .22))) if a < 1 else ((VOP_LAVE, .75 * max(0, min(1, (1 - b) / .5))) if b < 1 else None)
    vop_sculpte(t, KC, (-1.9, -2.9, 1.6), (1.9, -.4, 4.2), .095, VOP_BAS1, bas=VOP_BASM, peint=peau); vop_sculpte(t, MU, (-.95, -3.1, 1.75), (.95, -2.1, 2.95), .07, VOP_CREME, bas='#ffd9bc')
    t.boule((0, -2.93, 2.70), (.19, .11, .13), '#ff7f9c', bas='#e85a80', sub=3)
    for x in (-1, 1):
        vop_trait(t, MU, [(0, -2.95, 2.60), (x * .02, -2.95, 2.34), (x * .24, -2.95, 2.17), (x * .56, -2.85, 2.08)], [.03, .035, .035, .02], VOP_ENCRE)
        for i in range(3): vop_trait(t, MU, [(x * (.34 + .13 * (i % 2)), -2.95, 2.54 - i * .10)] * 2, [.022] * 2, '#c98a78', sub=1)   # racines des moustaches
        for z, d, h, q in ((2.86, (x, -.30, .30), .30, .17), (2.50, (x, -.25, -.05), .36, .20), (2.12, (x, -.30, -.50), .28, .17)): p, m = vop_colle(K, (x * 1.6, -1.62, z)); vop_colonne(t, p - V(d).normalized() * .15, d, q, h + .15)   # touffes des joues, en orgues de basalte
        for i in range(2): vop_ruban(t, K, [(x * 1.6, -2.0, 3.02 - i * .36), (x * 1.38, -2.4, 2.95 - i * .36), (x * 1.06, -2.6, 2.86 - i * .30)], [.03, .085, .01], .035)
        vop_ruban(t, K, [(x * .30, -.8, 3.75), (x * .42, -.5, 3.4), (x * .40, -.5, 2.9)], [.02, .10, .02], .04)
    t.boule((0, -1.5, 4.20), (.27, .27, .07), VOP_LAVEJ, sub=3); t.tube([(0, -1.48, 4.18), (-.12, -1.40, 4.38), (-.03, -1.46, 4.64), (.20, -1.60, 4.72), (.32, -1.68, 4.54), (.18, -1.62, 4.43)], [.12, .15, .17, .14, .10, .05], '#fff6ea', bas='#ffc9b8', n=9, haut=(.3, 1, 0))   # la fumee fait une meche
    for x, l, q in ((-.36, .30, .10), (0, .60, .13), (.36, .30, .10)): vop_ruban(t, K, [(x * .34, -1.72, 4.28), (x * .60, -1.95, 4.10), (x * .95, -2.2, 3.88), (x * 1.15, -2.45, 3.86 - l * .6), (x * 1.2, -2.6, 3.80 - l), (x * 1.2, -2.6, 3.72 - l)], [q * .6, q * .85, q * .85, q, q * 1.2, q * .4], .06, sub=3)   # la lave deborde et dessine un M sur le front
    d, e, lg, mo = (P(n, 0, -1.4, 2.6) for n in ('dort', 'eveil', 'langue', 'moustaches'))
    for x in (-1, 1):
        p, n = vop_colle(K, (x * .58, -2.6, 2.98)); R = (0, 0, x * .36); X = V((C(x * .36), S(x * .36), 0)); d.boule(p, (.33, .13, .31), '#a48db8', bas='#8a72a4', rot=R, sub=4); E = vop_oeuf(p, (.33, .13, .31), R)
        vop_trait(d, E, [p + X * .33 * u + V((0, -.2, z)) for u, z in ((-.95, -.02), (-.5, -.13), (0, -.17), (.5, -.13), (.95, -.02))], [.03, .045, .05, .045, .03], VOP_ENCRE); d.tube([p + X * x * .34 * u + V((0, -.13 - .02 * abs(u), z)) for u, z in ((-1.15, .10), (-.3, .24), (.6, .34), (1.35, .33))], [.075, .115, .10, .03], '#d9c6dc', n=9, haut=(0, 1, 0))
        e.boule(p, (.34, .14, .37), VOP_ENCRE, rot=R, sub=3); e.boule(p + n * .035, (.305, .135, .335), '#ffb52e', bas='#ffe45e', rot=R, sub=4); e.boule(p + n * .115, (.115, .07, .25), VOP_ENCRE, rot=R, sub=3); e.boule(p + n * .185 + X * .08 + V((0, 0, .13)), (.075, .03, .075), '#ffffff', rot=R, sub=2); e.boule(p + n * .175 - X * .07 + V((0, 0, -.13)), (.035, .02, .035), '#ffffff', rot=R, sub=1)
        e.tube([p + X * x * .34 * u + V((0, -.06, z)) for u, z in ((-.7, .46), (.1, .56), (.9, .48))], [.05, .08, .03], '#d9c6dc', n=8, haut=(0, 1, 0))
        for i in range(3): mo.tube([(x * .60, -2.80, 2.52 - i * .11), (x * 1.35, -3.08, 2.66 - i * .24), (x * 1.95, -2.98, 2.60 - i * .36), (x * 2.35, -2.75, 2.38 - i * .42)], [.03, .042, .03, .006], VOP_IVOIRE, n=7)
    lg.tube([(0, -2.70, 2.20), (0, -2.96, 2.12), (0, -3.06, 1.92), (0, -3.03, 1.62)], [(.16, .06), (.20, .055), (.21, .05), (.17, .05)], '#ff7f9c', n=12, haut=(0, -1, .6)); lg.tube([(0, -3.02, 2.10), (0, -3.11, 1.92), (0, -3.09, 1.74)], [.012, .018, .01], '#d9486e', n=5, haut=(1, 0, 0))
    L = [c, w, r, t, d, e, lg, mo]
    for n, x in (('G', 1), ('D', -1)): # oreilles rondes
        o = P('oreille' + n, x * .85, -1.5, 3.7); o.tube([(x * .78, -1.45, 3.45), (x * .90, -1.48, 3.85), (x * 1.02, -1.50, 4.24), (x * 1.08, -1.50, 4.50)], [(.52, .24), (.47, .20), (.34, .15), (.17, .10)], VOP_BAS1, bas=VOP_BASM, n=16, haut=(0, 1, 0)); o.tube([(x * .80, -1.66, 3.62), (x * .90, -1.67, 3.88), (x * .99, -1.65, 4.12), (x * 1.04, -1.62, 4.26)], [(.33, .08), (.30, .07), (.20, .06), (.08, .05)], VOP_PAD, bas='#ff7f9c', n=12, haut=(0, 1, 0)); L.append(o)
    for n, x, y in (('AG', .85, -.9), ('AD', -.85, -.9), ('RG', .9, 1.7), ('RD', -.9, 1.7)):
        A = y < 0; F = vop_union([vop_tige((x, y, 1.35), (x, y, .45), .48, .42), vop_oeuf((x, y - .14, .30), (.52, .60, .29))] + ([] if A else [vop_oeuf((x, y + .02, 1.10), (.60, .78, .74))]), .2)
        j = P('jambe' + n, x, y, 1.3); vop_sculpte(j, F, (x - .75, y - .95, -.1), (x + .75, y + 1.0, 2.1), .115, VOP_BAS1, bas=VOP_BASM, peint=lambda p, n: (VOP_CREME, max(0, min(1, (.56 + .07 * S(math.atan2(p.y - y, p.x - x) * 5) - p.z) / .06))))
        for q in (-1, 0, 1): j.boule((x + q * .30, y - .60 + abs(q) * .09, .23), (.19, .24, .21), '#fff6e4', bas='#ffe0c4', sub=3); j.boule((x + q * .28, y - .60 + abs(q) * .08, .05), (.10, .12, .05), VOP_PAD, sub=2)
        j.boule((x, y - .10, .06), (.27, .22, .06), VOP_PAD, sub=2); g = 1 if x > 0 else -1; vop_ruban(j, F, [(x + g * C(a) * .6, y + S(a) * .7, .92 - .05 * C(a * 2)) for a in (-1.5, -.8, 0, .8, 1.5)], [.01, .07, .085, .07, .01], .035); L.append(j)
        for a, b in ((0, 0), (.36, .05), (.17, .33)) if not A else ((0, 0), (.02, .37)): p, m = vop_colle(F, (x + g * .9, y - .05 + a, (1.27 if A else 1.18) + b)); vop_colonne(j, p - m * .10, m, .185, .15, dessus='#a992ba')   # dalles de basalte
    A = vop_courbe(VOP_QUEUE, [.36, .38, .36, .34, .33, .31, .28, .23], 2); FQ = vop_chemin([p for p, w in A], [w for p, w in A]); q = P('queue', 0, 2.5, 1.6); vop_sculpte(q, FQ, (-.5, 1.8, 1.1), (1.5, 3.8, 4.8), .115, VOP_BAS1, bas=VOP_BASM)
    for i in (4, 6, 8, 10, 12): # anneaux de lave
        p, w = A[i]; u = (A[i + 1][0] - A[i - 1][0]).normalized(); X = u.cross(V((0, 1, .3))).normalized(); Y = u.cross(X); vop_ruban(q, FQ, [p + (X * C(a) + Y * S(a)) * w for a in [k * .449 for k in range(15)]], [.085] * 15, .035, sub=1)
    g = P('flammeq', 0, 2.5, 1.6); vop_flamme(g, [(1.10, 2.95, 4.14), (1.36, 2.95, 4.24), (1.50, 2.95, 4.62), (1.36, 2.95, 5.05)], .30, .075, [(1.30, 2.95, 4.10), (1.66, 2.95, 4.28), (1.80, 2.95, 4.58)]); return L + [q, g]
@modele
def frontchat(): # la meme tete dans la falaise, 13 m de large ; la porte est sa bouche (5.2 x 4.7 m, vide), ses deux pattes la gardent
    TR = vop_boite((0, 0, 1.0), (2.70, 6, 4.08), .4)
    F0 = vop_union([vop_oeuf((0, .60, 7.7), (5.45, 1.85, 4.0)), (vop_tige((0, .6, 10.4), (0, .5, 11.75), 1.9, 1.15), .7)] + [(vop_oeuf((x * 3.85, .50, 5.35), (2.45, 1.95, 2.45), (0, x * .2, 0)), .9) for x in (-1, 1)] + [(vop_oeuf((x * 4.2, .60, 1.3), (1.62, 1.55, 3.0)), .7) for x in (-1, 1)], 1.0)
    F = vop_moins(vop_moins(vop_moins(F0, TR, .3), vop_oeuf((0, .5, 13.2), (1.05, 1.05, 1.6)), .2), lambda q: q.z + .45, .1); MU = vop_union([vop_oeuf((x * 1.34, -.15, 6.14), (1.75, 1.30, 1.22), (0, x * .18, 0)) for x in (-1, 1)], .35)
    b = P('front')
    def peau(p, n): # l'interieur de la bouche, le cratere, le tour des yeux et les joues
        x = abs(p.x); a = math.hypot((x - 2.35) / 2.1, (p.z - 8.45) / 1.95); g = math.hypot((x - 4.5) / 1.4, (p.z - 6.3) / 1.0)
        if x < 3.15 and p.z < 5.5: return ('#c23a62' if n.y < -.7 else '#8e2850'), max(0, min(1, (3.15 - x) / .1, (5.5 - p.z) / .1))
        if p.z > 11.3 and math.hypot(p.x, p.y - .5) < 1.02: return VOP_LAVEO, 1
        if n.y < -.05: return ('#8f79a6', max(0, min(1, (1 - a) / .22))) if a < 1 else ((VOP_LAVE, .75 * max(0, min(1, (1 - g) / .5))) if g < 1 else None)
    vop_sculpte(b, F, (-7, -2, -.9), (7, 3.0, 13.2), .36, VOP_BAS1, bas=VOP_BAS2, bruit=.05, freq=.8, peint=peau); vop_sculpte(b, MU, (-3.6, -1.9, 4.5), (3.6, 1.6, 7.8), .28, VOP_CREME, bas='#ffd9bc'); b.boule((0, -1.18, 7.15), (.78, .40, .54), '#ff7f9c', bas='#e85a80', sub=3); b.boule((0, .5, 11.95), (1.02, 1.02, .28), VOP_LAVEJ, sub=3)
    b.tube([(0, .5, 11.9), (-.5, .5, 12.7), (-.15, .4, 13.75), (.85, .2, 14.1), (1.35, .1, 13.35), (.75, .2, 12.95)], [.5, .62, .70, .58, .42, .2], '#fff6ea', bas='#ffc9b8', n=11, haut=(.2, 1, 0))
    for x in (-1, 1):
        vop_trait(b, MU, [(0, -1.6, 6.8), (x * .06, -1.6, 5.9), (x * .7, -1.6, 5.25), (x * 1.9, -1.4, 4.98)], [.10, .13, .13, .06], VOP_ENCRE); b.tube([(x * 1.55, -.95, 5.17), (x * 1.60, -.98, 4.80)], [.26, .07], VOP_IVOIRE, n=9, sub=2)   # les babines et deux petits crocs
        for z, d, h, q in ((7.4, (x, -.6, .35), .75, .72), (5.95, (x, -.55, -.05), .62, .85), (4.45, (x, -.6, -.45), .55, .72)): p, m = vop_colle(F, (x * 6.2, -.1, z)); vop_colonne(b, p - V(d).normalized() * .7, d, q, h + .3)
        for y, z in ((.3, 3.05), (.95, 2.35), (-.25, 2.1)): p, m = vop_colle(F, (x * 6.3, y, z)); vop_colonne(b, p - m * .4, m, .62, .52, dessus='#a992ba')
        PA = vop_union([vop_oeuf((x * 4.42, .1, .45), (1.68, 1.35, 1.25)), vop_oeuf((x * 4.4, .5, 1.4), (1.5, 1.2, .5))], .4); vop_sculpte(b, vop_moins(PA, lambda q: q.z + .4, .1), (x * 4.4 - 2.2, -1.9, -.9), (x * 4.4 + 2.2, 2.2, 2.4), .36, VOP_CREME, bas=VOP_CREMEB)
        for q in (-1, 0, 1): b.boule((x * 4.42 + q * 1.08, -.80 + abs(q) * .28, .52 - abs(q) * .06), (.64, .74, .80 - abs(q) * .1), '#fff6e4', bas='#ffd2b8', sub=3)
    d, e, mo, r = (P(n) for n in ('dort', 'eveil', 'moustaches', 'rayures'))
    for x in (-1, 1):
        p, n = vop_colle(F, (x * 2.35, -1.5, 8.4)); R = (0, 0, x * .16); X = V((C(x * .16), S(x * .16), 0)); d.boule(p, (1.32, .42, 1.22), '#a48db8', bas='#8a72a4', rot=R, sub=4); E = vop_oeuf(p, (1.32, .42, 1.22), R)
        vop_trait(d, E, [p + X * 1.32 * u + V((0, -.6, z)) for u, z in ((-.95, -.1), (-.5, -.52), (0, -.68), (.5, -.52), (.95, -.1))], [.13, .19, .21, .19, .13], VOP_ENCRE, sub=4); d.tube([p + X * x * 1.36 * u + V((0, -.38 - .05 * abs(u), z)) for u, z in ((-1.15, .35), (-.3, .95), (.6, 1.35), (1.35, 1.3))], [.32, .48, .42, .12], '#d9c6dc', n=10, haut=(0, 1, 0))
        e.boule(p, (1.40, .46, 1.46), VOP_ENCRE, rot=R, sub=4); e.boule(p + n * .12, (1.25, .45, 1.31), '#ffb52e', bas='#ffe45e', rot=R, sub=4); e.boule(p + n * .40, (.46, .24, 1.0), VOP_ENCRE, rot=R, sub=3); e.boule(p + n * .62 + X * .32 + V((0, 0, .5)), (.30, .1, .30), '#ffffff', rot=R, sub=2); e.boule(p + n * .60 - X * .30 + V((0, 0, -.5)), (.14, .07, .14), '#ffffff', rot=R, sub=1)
        e.tube([p + X * x * 1.36 * u + V((0, -.12, z)) for u, z in ((-.35, 1.85), (.35, 2.12), (1.1, 1.75))], [.22, .34, .12], '#d9c6dc', n=9, haut=(0, 1, 0))
        for i in range(3): mo.tube([(x * 2.3, -1.15, 6.45 - i * .42), (x * 4.6, -2.0, 6.95 - i * .85), (x * 6.8, -1.9, 6.7 - i * 1.25), (x * 8.4, -1.5, 5.8 - i * 1.45)], [.17, .24, .18, .04], VOP_IVOIRE, bas='#f0cf9a', n=8)
        for i in range(2): vop_ruban(r, F0, [(x * 6.2, -.4, 8.0 - i * 1.25), (x * 5.3, -1.3, 7.75 - i * 1.25), (x * 4.1, -1.5, 7.4 - i * 1.0)], [.1, .33, .04], .14)

    for x, l, q in ((-1.35, .75, .40), (0, 2.4, .50), (1.35, .75, .40)): vop_ruban(r, F0, [(x * .30, -.45, 12.15), (x * .55, -.9, 11.5), (x * .95, -1.3, 11.0), (x * 1.15, -1.5, 10.9 - l * .6), (x * 1.2, -1.5, 10.7 - l), (x * 1.2, -1.5, 10.35 - l)], [q * .6, q * .85, q * .85, q, q * 1.2, q * .4], .20, sub=3)
    L = [b]
    for n, x in (('G', 1), ('D', -1)): o = P('oreille' + n, x * 4.0, .5, 10.5); o.tube([(x * 3.75, .6, 9.4), (x * 4.1, .55, 11.4), (x * 4.55, .5, 13.6), (x * 4.85, .5, 15.1)], [(2.15, .95), (2.0, .85), (1.48, .62), (.78, .42)], VOP_BAS1, bas=VOP_BASM, n=18, haut=(0, 1, 0)); o.tube([(x * 3.8, -.22, 10.4), (x * 4.1, -.26, 11.6), (x * 4.45, -.14, 13.1), (x * 4.68, .05, 14.2)], [(1.35, .30), (1.25, .28), (.80, .25), (.28, .2)], VOP_PAD, bas='#ff7f9c', n=13, haut=(0, 1, 0)); L.append(o)
    return L + [d, e, mo, r]

# ---- les petites betes
@modele
def chaton(): # chaton de braise assis : charbon noir, ventre orange, yeux enormes
    N1, N2, BR = '#574463', '#2c2036', ('#8e2850', '#ff7a3a', VOP_LAVEJ); c = P('corps')
    B = vop_union([vop_oeuf((0, .045, .125), (.135, .145, .13)), vop_oeuf((0, -.02, .20), (.095, .09, .12))] + [vop_oeuf((x * .10, .01, .07), (.065, .10, .07)) for x in (-1, 1)], .05); vop_sculpte(c, B, (-.20, -.18, -.04), (.20, .24, .37), .024, N1, bas=N2)
    vop_sculpte(c, vop_oeuf((0, -.070, .165), (.078, .085, .120)), (-.13, -.20, .01), (.13, .06, .33), .024, '#ffb04a', bas='#ff6a3a')
    for x in (-1, 1): c.tube([(x * .062, -.07, .17), (x * .066, -.105, .03)], [.034, .032], N1, bas=N2, n=8, sub=2); c.boule((x * .067, -.13, .028), (.043, .05, .030), '#ff9a4a', sub=2); c.boule((x * .135, -.075, .028), (.042, .055, .030), '#ff9a4a', sub=2)
    for y, z in ((.13, .27), (.19, .20)): vop_ruban(c, B, [(-.12, y, z - .05), (0, y, z), (.12, y, z - .05)], [.002, .013, .002], .006, BR)
    t = P('tete', 0, -.04, .30); K = vop_union([vop_oeuf((0, -.05, .385), (.178, .140, .128))] + [vop_oeuf((x * .10, -.085, .345), (.085, .085, .072)) for x in (-1, 1)], .05); vop_sculpte(t, K, (-.24, -.24, .20), (.24, .13, .55), .024, N1, bas=N2)
    for x in (-1, 1):
        t.tube([(x * .105, -.04, .455), (x * .135, -.042, .505), (x * .155, -.044, .55)], [(.062, .032), (.045, .024), (.014, .012)], N1, n=11, haut=(0, 1, 0), sub=3); t.tube([(x * .11, -.068, .47), (x * .135, -.066, .505), (x * .150, -.058, .535)], [(.036, .010), (.027, .009), (.008, .006)], '#ff8a4a', n=8, haut=(0, 1, 0), sub=2)
        p, n = vop_colle(K, (x * .082, -.3, .385)); R = (0, 0, x * .34); t.boule(p, (.074, .030, .080), VOP_ENCRE, rot=R, sub=3); t.boule(p + n * .007, (.067, .030, .073), '#ffb52e', bas='#ffe860', rot=R, sub=3); t.boule(p + n * .021, (.042, .018, .056), VOP_ENCRE, rot=R, sub=3); t.boule(p + n * .035 + V((.017, 0, .026)), (.018, .008, .018), '#ffffff', rot=R, sub=2); t.boule(p + n * .034 + V((-.014, 0, -.026)), (.009, .005, .009), '#ffffff', rot=R, sub=1)
        t.boule((x * .026, -.186, .325), (.034, .024, .025), '#ffd9a8', sub=2)
        for i in range(2): t.tube([(x * .05, -.195, .325 - i * .012), (x * .15, -.21, .335 - i * .030), (x * .23, -.17, .325 - i * .045)], [.0045, .0055, .002], VOP_IVOIRE, n=5, sub=2)
    t.boule((0, -.207, .345), (.018, .012, .013), '#ff6f8f', sub=2)
    for x, l in ((-.045, .045), (0, .07), (.045, .045)): vop_ruban(t, K, [(x * .8, -.06, .52), (x, -.12, .50), (x * 1.1, -.2, .50 - l)], [.002, .010, .002], .005, BR, sub=3)
    A = [(0, .13, .07), (.02, .235, .055), (.06, .29, .12), (.05, .285, .20), (.02, .26, .27)]; q = P('queue', 0, .14, .10); FQ = vop_chemin([p for p, w in vop_courbe(A, [.036] * 5, 2)], [.038] * 6 + [.034, .032, .028]); vop_sculpte(q, FQ, (-.06, .06, 0), (.13, .36, .33), .02, N1, bas=N2)
    g = P('flammeq', 0, .14, .10); vop_flamme(g, [(.02, .26, .27), (.015, .26, .33), (.03, .265, .385), (.015, .27, .455)], .046, .014, [(.03, .26, .30), (.075, .27, .335), (.085, .27, .38)]); return [c, t, q, g]
@modele
def cloquette(): # bulle de lave grognonne sur deux petits pieds
    c = P('corps', 0, 0, .5); F = vop_union([vop_oeuf((0, 0, .47), (.335, .310, .31))] + [(vop_tige((x * .16, .02, .66), (x * .25, .02, .785), .06, .035), .035) for x in (-1, 1)] + [vop_oeuf((x * .18, -.17, .37), (.11, .11, .09)) for x in (-1, 1)], .08)
    vop_sculpte(c, F, (-.42, -.42, .1), (.42, .42, .88), .04, VOP_LAVE, bas='#ffb03a', peint=lambda p, n: ('#ffd36a', max(0, min(1, (.27 + .035 * S(math.atan2(p.y, p.x) * 7) - p.z) / .03))))
    for x in (-1, 1):
        c.boule((x * .25, .02, .795), .060, '#ffb0c0', bas=VOP_LAVE, sub=3); p, n = vop_colle(F, (x * .125, -.4, .53)); R = (0, 0, x * .36); c.boule(p, (.092, .045, .098), '#fffaf0', rot=R, sub=3); c.boule(p + n * .034 + V((-x * .016, 0, -.012)), (.044, .022, .054), VOP_ENCRE, rot=R, sub=2); c.boule(p + n * .054 + V((-x * .016 + .016, 0, .012)), (.015, .008, .015), '#ffffff', sub=1)
        vop_trait(c, F, [(x * .025, -.4, .575), (x * .12, -.4, .630), (x * .235, -.3, .690)], [.026, .036, .016], '#8e2850', haut=.040, n=8, sub=4); p, n = vop_colle(F, (x * .24, -.4, .415)); c.boule(p, (.050, .036, .016), '#ff4f74', rot=vop_vers(n), sub=2)
    vop_trait(c, F, [(-.11, -.4, .335), (-.05, -.4, .385), (.05, -.4, .385), (.11, -.4, .335)], [.014, .022, .022, .014], '#8e2850', haut=.004); c.boule((.055, -.315, .358), (.018, .012, .024), '#fffaf0', sub=2)   # la moue et sa quenotte
    for p, r in (((.30, .12, .60), .055), ((-.26, .18, .62), .07), ((-.33, .05, .50), .04), ((.05, .30, .55), .075), ((.18, .28, .40), .045), ((-.14, .30, .38), .055), ((0, .05, .80), .05)): q, n = vop_colle(F, p); c.boule(q, r, '#ff9db0', bas=VOP_LAVE, sub=2)   # bulles
    vop_trait(c, F, [(-.10, -.18, .80), (-.19, -.18, .72), (-.25, -.2, .62)], [.012, .022, .010], '#ffe3ea', haut=-.004); L = [c]
    for n, x in (('G', .17), ('D', -.17)): j = P('jambe' + n, x, 0, .22); j.tube([(x, 0, .26), (x, -.01, .07)], [.075, .065], '#d9486e', bas='#a8325a', n=9, sub=2); j.boule((x * 1.05, -.055, .058), (.105, .15, .06), '#d9486e', bas='#a8325a', sub=3); L.append(j)
    return L
@modele
def pelote(): # pelote de laine blanche gribouillee de fils violets
    b = P('pelote'); b.boule((0, 0, 0), .50, '#d9d2f2', bas='#b3a9de', sub=4); r = random.Random(5)
    for i, (x, y) in enumerate(((.2, .1), (1.5, .3), (1.2, 2.2), (.7, 4.0), (2.3, 5.2), (1.9, 1.2))): # echeveaux
        m = Euler((x, 0, y)).to_matrix(); a0 = r.uniform(0, 6.28)
        for k in range(4): h = (k - 1.5) * .088; b.tube([m @ V((C(a0 + q * .5) * w, S(a0 + q * .5) * w, h)) for q in range(9) for w in [math.sqrt((.525 - .055 * abs(q - 4) ** 3 / 64) ** 2 - h * h)]], [.044] * 9, ['#ffffff', '#f1ecff'][k % 2], bas='#cfc6ee', n=5, sub=2)
    for i in range(6): # gribouillis
        m = Euler((r.uniform(.3, 2.8), 0, i * 1.05)).to_matrix(); h = r.uniform(-.2, .2); a0 = r.uniform(0, 6.28); b.tube([m @ V((C(a0 + q * .5) * w, S(a0 + q * .5) * w, z)) for q in range(9) for z in [h + .06 * S(q * 1.9)] for w in [math.sqrt((.565 - .05 * abs(q - 4) ** 3 / 64) ** 2 - z * z)]], [.024] * 9, ['#5a3f9c', '#8a5bd0'][i % 2], n=5, sub=2)
    b.tube([(.25, -.30, -.36), (.50, -.44, -.48), (.70, -.34, -.50), (.84, -.46, -.50), (.98, -.40, -.47)], [.026, .026, .026, .026, .018], '#5a3f9c', n=6); return [b]

# ---- les gens des bains
def vop_trie(s, test): # enleve les morceaux dont le centre et le nombre de sommets repondent au test (ensuite, ne plus se servir de bloc : l'ordre des sommets a change)
    vu = set(); mort = []
    for v0 in list(s.bm.verts):
        if v0 in vu: continue
        ile, pile = [], [v0]; vu.add(v0)
        while pile:
            v = pile.pop(); ile.append(v)
            for e in v.link_edges:
                w = e.other_vert(v)
                if w not in vu: vu.add(w); pile.append(w)
        if test(sum((v.co for v in ile), V((0, 0, 0))) / len(ile), len(ile)): mort += ile
    bmesh.ops.delete(s.bm, geom=mort, context='VERTS')
def vop_epure(L, visage=False, epis=True): # part d'un humain() : sans laniere ni sourcils, au besoin sans cheveux en epis, sans yeux ni nez
    vop_trie(L[0], lambda c, n: n == 104)
    vop_trie(L[1], lambda c, n: (epis and c.z > .955 and c.y > -.27 and n != 642) or (epis and n == 642 and c.y > .05) or (c.y < -.29 and c.z > (.9 if visage else 1.12)) or (c.y < -.3 and .77 < c.z < .83)); return L
def vop_pois(s, f, L, r, col, e=.012): # pastilles rondes couchees sur une surface
    for q in L: p, n = vop_colle(f, q); s.boule(p, (r, r, e), col, rot=vop_vers(n), sub=2)
def vop_coussinet(s, f, p, r, col): # petite patte de chat peinte sur une surface, vue de face
    x, y, z = p; vop_pois(s, f, [(x, y, z - r * .32)], r * .58, col)
    for a in (-1.15, -.4, .4, 1.15): vop_pois(s, f, [(x + S(a) * r, y, z - r * .22 + C(a) * r)], r * .25, col)
VOP_CORPS = [vop_oeuf((0, 0, .42), (.35, .35, .30)), vop_oeuf((0, 0, .62), (.24, .24, .17))] + [(vop_oeuf((x * .25, 0, .64), .10), .05) for x in (-1, 1)]; VOP_FACE = vop_oeuf((0, 0, .98), (.34, .31, .33))
@modele
def bassine(): # Parrain Bassine, maitre des bains : bonnet de peau a pois, serviette en feuille, belle moustache
    PE = '#eba67e'; L = humain(PE, '#f8f3ec', '#4f74e0', '#fff0d8', barbe=False, os=False, main=PE, nez='#e8745c'); c, t = vop_epure(L)[:2]
    for v in c.bm.verts:   # le dos est nu
        if v.co.z > .36: v[c.col] = (*lin(PE), 1)
    VE = vop_oeuf((0, -.06, .50), (.40, .37, .28)); F = vop_union(VOP_CORPS + [(VE, .06)], .10); c.boule((0, -.06, .50), (.40, .37, .28), PE, bas='#e0906c', sub=4); c.boule((0, -.425, .46), (.022, .02, .03), '#a8533c', sub=1)   # le ventre et son nombril
    c.tube([(C(k * .449) * .375, -.03 + S(k * .449) * .365, .335) for k in range(15)], [.05] * 15, '#fff0d8', n=7, sub=2)
    vop_ruban(c, F, [(.20, .5, .40), (.21, .4, .58), (.22, .06, .8), (.21, -.3, .68), (.21, -.5, .48), (.20, -.5, .24)], [.05, .15, .15, .17, .16, .02], .035, ('#1f7a4a', '#4fc46a', '#d5f58a'), sub=5)
    t.boule((0, .05, 1.02), (.40, .34, .36), PE, sub=4); D0 = vop_oeuf((0, .07, 1.10), (.455, .405, .39)); PL = lambda q: q.z - 1.235 + (q.y + .33) * .42
    vop_sculpte(t, vop_moins(D0, PL, .03), (-.5, -.4, .75), (.5, .54, 1.55), .045, '#d9804a', bas='#b0563c')
    t.tube([vop_colle(D0, (C(k * .3927) * .45, .07 + S(k * .3927) * .40, 1.235 - (.40 + S(k * .3927) * .40) * .42))[0] for k in range(17)], [.052] * 17, '#fff0cf', bas='#f0cf9a', n=8, sub=2)
    vop_pois(t, D0, [(S(a) * C(b), -C(a) * C(b), 1.1 + S(b)) for a, b in ((-.5, .62), (.5, .62), (0, 1.0), (1.25, .45), (-1.25, .45), (1.1, .95), (-1.1, .95), (2.0, .35), (-2.0, .35), (2.6, .75), (-2.6, .75), (3.14, .3))], .062, '#fff0cf')
    for x in (-1, 1):
        t.tube([(x * .22, .05, 1.38), (x * .27, .04, 1.52), (x * .30, .03, 1.60)], [(.12, .06), (.11, .05), (.065, .035)], '#d9804a', n=11, haut=(0, 1, 0), sub=3); t.tube([(x * .23, -.02, 1.42), (x * .27, -.02, 1.50), (x * .29, -.01, 1.56)], [(.065, .02), (.055, .02), (.02, .015)], VOP_PAD, n=7, haut=(0, 1, 0), sub=2)
        t.tube([(x * .03, -.36, .855), (x * .17, -.42, .80), (x * .34, -.38, .77), (x * .48, -.31, .85), (x * .50, -.29, .96)], [.07, .095, .075, .045, .012], '#ffffff', bas='#ddd3ea', n=10, sub=4); t.tube([(x * .05, -.345, 1.165), (x * .15, -.355, 1.190), (x * .27, -.29, 1.13)], [.03, .048, .02], '#ffffff', n=8)
        for y, z, r in ((.10, .97, .09), (.20, .90, .08), (.02, .90, .06)): t.boule((x * .385, y, z), r, '#f8f3ec', sub=2, bruit=.02, freq=9)
    return L
@modele
def braisette(): # Marraine Braisette, la cuisiniere : une louche en os plantee dans le chignon
    R0, R1, PE = '#e8432f', '#a8203a', '#f0aa80'; L = humain(PE, R0, '#2f9a8f', '#2f9a8f', barbe=False, os=False, main=PE, nez='#ee7a62'); c, t = vop_epure(L)[:2]; F = vop_union(VOP_CORPS, .08)
    K = vop_oeuf((0, .07, 1.05), (.435, .385, .40)); PL = lambda q: q.y + .05 + (q.z - 1.0) * .75; vop_sculpte(t, vop_moins(K, PL, .04), (-.5, -.4, .6), (.5, .5, 1.5), .045, R0, bas=R1)
    for x in (-1, 1):
        t.tube([(x * .02, -.24, 1.345), (x * .20, -.30, 1.23), (x * .36, -.20, 1.10), (x * .41, -.05, .95)], [.05, .085, .075, .03], R0, bas=R1, n=9)   # la raie au milieu
        for y in (.12, .30): vop_ruban(t, K, [(x * .5, y - .06, .92), (x * .42, y + .02, 1.2), (x * .16, .10 + y * .3, 1.5)], [.008, .016, .008], .012, (R1, R1, R1))
        t.tube([(x * .08, -.325, 1.185), (x * .15, -.32, 1.205), (x * .22, -.28, 1.18)], [.012, .02, .008], R1, n=7); t.boule((x * .225, -.285, .925), (.088, .035, .066), '#ff5146', sub=2); t.boule((x * .385, -.03, .87), .038, VOP_LAVEJ, sub=2)
        for z in (0, .035): t.tube([(x * .17, -.30, 1.075 + z), (x * .225, -.285, 1.095 + z * 1.6)], [.012, .005], VOP_ENCRE, n=5, sub=1)
    B = vop_oeuf((0, .10, 1.55), (.23, .23, .20)); t.boule((0, .10, 1.55), (.23, .23, .20), R0, bas=R1, sub=4); vop_ruban(t, B, [(C(k * .75) * (.23 - k * .012), .10 + S(k * .75) * (.23 - k * .012), 1.46 + k * .017) for k in range(13)], [.006] + [.013] * 11 + [.004], .012, (R1, R1, R1), sub=2); t.tube([(C(k * .5236) * .17, .09 + S(k * .5236) * .17, 1.405) for k in range(13)], [.035] * 13, VOP_LAVEJ, n=7, sub=1)
    t.tube([(-.38, .02, 1.40), (.02, .02, 1.60), (.36, 0, 1.77)], [.030, .032, .034], VOP_IVOIRE, n=8, sub=3); t.boule((-.40, .02, 1.36), .045, VOP_IVOIRE, sub=2); t.boule((-.43, .02, 1.42), .045, VOP_IVOIRE, sub=2)   # la louche
    t.tour((.47, -.03, 1.83), [(.02, -.10), (.10, -.075), (.145, 0), (.15, .03), (.125, .03), (.09, -.03), (.02, -.05)], VOP_IVOIRE, rot=(1.0, .25, 0), n=16, bas='#e0b98a'); t.boule((.476, -.042, 1.836), (.122, .122, .03), VOP_LAVEO, rot=(1.0, .25, 0), sub=2)
    t.tube([(-.13, -.30, .835), (0, -.34, .775), (.13, -.30, .835)], [.012, .022, .012], '#7c2230', n=6)
    AP = ('#e8b8a0', '#fff6e4', '#fff6e4'); vop_ruban(c, F, [(0, -.4, .74), (0, -.4, .57), (0, -.5, .40), (0, -.5, .26)], [.12, .17, .245, .26], .028, AP, sub=4); vop_coussinet(c, lambda q: F(q) - .03, (0, -.5, .40), .115, '#e8412f')
    c.tube([(C(k * .449) * .30, S(k * .449) * .30, .57) for k in range(15)], [(.03, .022)] * 15, '#fff6e4', n=6, sub=2)
    for x in (-1, 1): c.tube([(0, .29, .57), (x * .10, .37, .62), (x * .17, .35, .55), (x * .02, .30, .56)], [(.02, .04)] * 4, '#fff6e4', n=6); c.tube([(x * .02, .31, .55), (x * .09, .38, .36)], [(.02, .03), (.02, .045)], '#fff6e4', n=6, sub=2)   # le noeud du tablier
    return L
@modele
def suie(): # la petite Suie : deux couettes en oreilles de chat, moustaches dessinees et joues noircies
    PE = '#e0a074'; L = humain(PE, '#46304e', '#ff8a2e', '#ffc65a', barbe=False, os=False, main=PE, nez='#c9805e'); c, t = vop_epure(L, True, False)[:2]; F = vop_union(VOP_CORPS, .08); vop_trie(t, lambda c, n: c.y < -.24 and n == 42 and abs(c.z - .92) < .01); t.yeux(-.315, 1.05, .135, .064); t.boule((0, -.335, .955), (.075, .065, .062), '#c9805e', sub=3); t.boule((.02, -.385, .98), (.04, .022, .03), '#6b4650', sub=2)
    t.tube([(-.12, -.305, .850), (0, -.335, .805), (.12, -.305, .850)], [.006, .016, .006], '#7c2230', n=6); t.boule((.03, -.342, .800), (.020, .012, .020), '#fff6dc', sub=1)   # petit nez, sourire a une dent
    for x in (-1, 1):
        t.tube([(x * .25, .04, 1.36), (x * .34, .03, 1.48), (x * .41, .02, 1.60), (x * .44, .02, 1.68)], [(.11, .08), (.17, .11), (.13, .09), (.06, .05)], '#5a3f66', bas='#3a2646', n=12, haut=(0, 1, 0), sub=3); t.tube([(x * .33, -.075, 1.45), (x * .39, -.075, 1.54), (x * .425, -.05, 1.62)], [(.08, .02), (.075, .02), (.035, .02)], VOP_PAD, n=9, haut=(0, 1, 0), sub=2)
        t.tube([(x * .265 + C(k * .5236) * .115, .04 + S(k * .5236) * .09, 1.375 - x * C(k * .5236) * .06) for k in range(13)], [.034] * 13, VOP_LAVEJ, n=7, sub=1); t.tube([(x * .08, -.33, 1.195), (x * .14, -.32, 1.200), (x * .21, -.29, 1.165)], [.012, .02, .010], '#46304e', n=6, sub=2)
        for i in range(3): vop_trait(t, VOP_FACE, [(x * .155, -.4, .945 - i * .042), (x * .23, -.4, .960 - i * .062), (x * .32, -.35, .965 - i * .085)], [.008, .012, .005], VOP_ENCRE, haut=.002, n=5, sub=3)   # moustaches
    for v in t.bm.verts: # la suie, essuyee du revers de la main
        if abs(VOP_FACE(v.co)) < .003:
            for x, z, l, h in ((.23, .85, .13, .060), (-.24, .80, .12, .050), (-.30, .99, .07, .085), (.06, 1.20, .10, .045)): k = math.hypot((v.co.x - x) / l, (v.co.z - z) / h) + .5 * noise.noise(v.co * 14); v[t.col] = (*mix(v[t.col], lin('#6b4a58'), .80 * max(0, min(1, (1.15 - k) / .45)) if v.co.y < 0 else 0), 1)
    for i in range(9): a = i / 9 * 6.283; c.boule((C(a) * .37, S(a) * .37, .235), .035, VOP_LAVEJ, sub=1)
    vop_coussinet(c, F, (0, -.5, .46), .12, '#fff0d8'); return L
