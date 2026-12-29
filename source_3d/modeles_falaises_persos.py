# Terre 7, les Falaises des Pteroplumes : Auvent le vieux ptero, les petits pteroplumes et les gens de Nid-sur-Nid (noms propres a ce fichier : FAP_ ; la pate a modeler vop_ vient du volcan, dep_ du desert)
FAP_FRAM, FAP_FRAMB, FAP_CREME, FAP_ABRI, FAP_COR, FAP_CORB = '#d9486e', '#7a2c5c', '#ffe9cf', '#ffc9a8', '#ff7a66', '#d9486e'
FAP_JAUNE, FAP_MENTHE, FAP_VERTO, FAP_TURQ, FAP_PAILLE, FAP_PAILLEB = '#ffd93b', '#a8e6c0', '#7fd6c4', '#35c9c0', '#ffd76a', '#d9a24a'
FAP_BOIS, FAP_CORDE, FAP_NUAGE, FAP_OCRE, FAP_ENCRE, FAP_BEC = '#a8645a', '#ff9a3c', '#ffd0dc', '#e08a3c', '#2a1622', '#ffb545'

def FAP_plume(s, pts, rs, cols, haut=(0, 0, 1), n=8, sub=4, pointes=None, bandes=()): # plume plate et bombee ; cols : couleurs de la base au bout ; pointes : (couleur, part) bout d'une autre couleur, bord net
    n0 = len(s.bm.verts); s.tube(pts, rs, cols[0], n=n, sub=sub, haut=haut); vs = list(s.bm.verts)[n0:]; k = len(vs) // n; T = [lin(c) for c in cols]
    for i, v in enumerate(vs):
        t = (i // n) / (k - 1); u = t * (len(T) - 1); j = min(int(u), len(T) - 2) if len(T) > 1 else 0; c = mix(T[j], T[j + 1], u - j) if len(T) > 1 else T[0]
        if pointes and t > 1 - pointes[1]: c = lin(pointes[0])
        for co, t0, t1 in bandes: c = lin(co) if t0 < t < t1 else c
        g = 1 + .07 * noise.noise(v.co * 3.1); v[s.col] = (*(z * g for z in c), 1)
    return s
def FAP_meches(s, L, r, l, cols, bas, n=5): # touffes de duvet : L = (point, direction) ; r : epaisseur, l : longueur
    for i, (p, d) in enumerate(L):
        p, d = V(p), V(d).normalized(); g = V((0, 0, -1)); s.tube([p - d * r * .5, p + d * l * .30, p + d * l * .62 + g * l * .10, p + d * l * .82 + g * l * .28, p + d * l * .9 + g * l * .5], [r * .8, r, r * .9, r * .58, r * .10], cols[i % len(cols)], bas=bas, n=n, sub=1)
def FAP_dome(s, p, X, Y, N, r, bord, col, bas=None, nu=12, nv=5): # paupiere : la part d'une calotte au-dessus de bord(u) ; r : largeur, hauteur, epaisseur
    c1, c2 = lin(col), lin(bas or col); G = []
    for i in range(nu + 1):
        u = -.985 + 1.97 * i / nu; h = math.sqrt(1 - u * u); b = max(-h, min(h, bord(u))); g = []
        for j in range(nv + 1):
            t = j / nv; y = b + (h - b) * (1 - (1 - t) ** 1.5); v = s.bm.verts.new(p + X * u * r[0] + Y * y * r[1] + N * r[2] * math.sqrt(max(0, 1 - u * u - y * y))); v[s.col] = (*mix(c2, c1, t), 1); g.append(v)
        G.append(g)
    for a, b in zip(G, G[1:]):
        for j in range(nv): s.bm.faces.new((a[j], b[j], b[j + 1], a[j + 1]))
    return [V(g[0].co) for g in G]
def FAP_coquille(s, p, r, h, R, cols=(FAP_CREME, '#fffaf0'), pois=FAP_JAUNE, n=24): # demi-coquille ouverte vers le haut, bord en dents
    M = Euler(R).to_matrix(); p = V(p); G = []; q = random.Random(5); D = [(-.05, .02, .05)[i % 3] * (.5 + 1.0 * ((i // 3) * .37 % 1)) - .11 * max(0, C(6.2832 * i / n + 1.9)) ** 3 for i in range(n)]
    P0 = [(.02, 0), (.42, .05), (.76, .20), (.95, .38), (1.0, .62), (.90, 1.0), (.84, .98), (.88, .60), (.64, .24), (.02, .12)]
    for k, (a, z) in enumerate(P0):
        g = []
        for i in range(n):
            t = 6.2832 * i / n; zz = z * h + (D[i] * r * 1.9 if k in (5, 6) else (D[i] * r * .5 if k in (4, 7) else 0)); v = s.bm.verts.new(p + M @ V((C(t) * a * r, S(t) * a * r, zz))); c = lin(cols[0] if k < 6 else '#ffd3b0' if k > 6 else cols[1]); v[s.col] = (*c, 1); g.append(v)
        G.append(g)
    for a, b in zip(G, G[1:]):
        for i in range(n): s.bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    s.bm.faces.new(G[0][::-1]); s.bm.faces.new(G[-1])
    for i in range(14): # des pois en quinconce, sur trois rangs
        k = i % 3; t, z, w = (i // 3) * 1.2566 + k * .63 - 1.7, (.30, .52, .72)[k], (.13, .17, .11)[(i + i // 3) % 3]
        a = [q for q in zip(P0[:6], P0[1:6]) if q[0][1] <= z <= q[1][1]][0]; k = (z - a[0][1]) / (a[1][1] - a[0][1]); w0 = a[0][0] + (a[1][0] - a[0][0]) * k; m = V((C(t) * (a[1][1] - a[0][1]) * h, S(t) * (a[1][1] - a[0][1]) * h, -(a[1][0] - a[0][0]) * r)).normalized()
        dep_verre(s, p + M @ V((C(t) * w0 * r, S(t) * w0 * r, z * h)) - M @ m * .008, (r * w * 1.3, r * w * 1.3, r * .035), pois, vop_vers(M @ m), 9, 3)

# ---- le gardien
FAP_RAYES = (FAP_FRAM, FAP_CREME)
def FAP_tete_auvent():
    K = vop_union([vop_oeuf((0, -.50, 3.02), (.78, .68, .62)), vop_oeuf((0, -.30, 2.62), (.50, .46, .36))] + [(vop_oeuf((x * .42, -.78, 2.80), (.40, .36, .34)), .22) for x in (-1, 1)], .25)
    B0 = vop_union([vop_oeuf((0, -1.08, 2.82), (.42, .42, .25)), vop_tige((0, -1.22, 2.80), (0, -1.96, 2.62), .275, .175), vop_oeuf((0, -2.08, 2.53), (.165, .17, .17))], .12)
    B = vop_moins(vop_moins(B0, lambda q: q.z - (2.685 + .13 * (q.y + 1.2) - .22 * max(0, -1.90 - q.y)), .06), vop_oeuf((.27, -1.84, 2.60), (.17, .11, .22)), .04); return K, B0, B
@modele
def auvent(): # Auvent, le vieux ptero : ailes en auvent raye, bec ebreche, une coquille vide sur la tete. 3 m au garrot, face vers -Y
    c = P('corps', 0, 0, 1.4); q = random.Random(7)
    FC = vop_union([vop_oeuf((0, .08, 1.40), (1.00, .93, .84)), vop_oeuf((0, .04, 2.02), (.74, .66, .62)), vop_oeuf((0, -.20, 2.45), (.44, .44, .36))], .38)
    def plumage(p, n): # ventre creme borde de festons, bandes framboise sur le dos
        a = math.atan2(p.x, -p.y + .1); w = 1.02 - .30 * max(0, p.z - 1.5); T = lambda k: max(0, min(1, k)); k = abs(a) + .07 * abs(S(p.z * 9)); return (FAP_CREME, T((w - k) / .10)) if k < w else None
    vop_sculpte(c, FC, (-1.15, -1.0, .45), (1.15, 1.15, 2.9), .135, FAP_COR, bas=FAP_CORB, peint=plumage)
    for z, m, o in ((1.80, 5, 0), (1.52, 6, .5), (1.24, 5, 0)): # petites plumes du ventre, posees comme des tuiles
        for i in range(m): a = (i - (m - 1) / 2) * .30; p, n = vop_colle(FC, (S(a) * 1.1, -C(a) * 1.1, z)); vop_trait(c, FC, [p + V((C(a) * u * .085, S(a) * u * .085, h)) for u, h in ((-1, .045), (0, -.03), (1, .045))], [.010, .020, .010], FAP_ABRI, haut=.004, n=4, sub=2)
    for z, w in ((2.0, .085), (1.66, .10), (1.32, .10)): vop_ruban(c, FC, [(S(a) * 1.1, C(a) * 1.1, z - .10 * C(a * 2)) for a in (-.95, -.5, 0, .5, .95)], [.01, w, w, w, .01], .03, (FAP_FRAM,) * 3)
    for k, (z, r, l, m) in enumerate(((2.30, .50, .42, 14), (2.47, .43, .36, 12))): # la collerette de duvet
        FAP_meches(c, [((S(a) * r, -.14 - C(a) * r, z + .05 * C(a * 3)), (S(a), -C(a), .15)) for a in ((i + k * .5) * 6.2832 / m for i in range(m))], .135, l, ('#fff6e8', FAP_CREME), FAP_ABRI)
    L = [c]
    for n, x in (('G', 1), ('D', -1)): # pattes de grand-pere : culotte de duvet, genou rond, grands pieds
        j = P('jambe' + n, x * .45, 0, .9); FJ = vop_union([vop_oeuf((x * .46, .0, .80), (.40, .43, .36)), vop_oeuf((x * .48, -.03, .56), (.29, .31, .20))], .12); vop_sculpte(j, FJ, (x * .46 - .5, -.5, .3), (x * .46 + .5, .5, 1.25), .125, FAP_COR, bas=FAP_FRAM)
        FAP_meches(j, [((x * .48 + S(a) * .20, -.03 - C(a) * .21, .50), (S(a), -C(a), -.35)) for a in (i * .6981 for i in range(9))], .11, .24, (FAP_CREME, '#fff6e8'), FAP_ABRI, 6)
        j.tube([(x * .48, -.03, .50), (x * .49, -.06, .30), (x * .50, -.02, .12)], [.125, .115, .12], FAP_BEC, bas=FAP_OCRE, n=10, sub=3); dep_anneau(j, (x * .49, -.055, .30), (0, .1, 1), .115, .028, FAP_OCRE, k=12, n=5)
        FP = vop_union([vop_oeuf((x * .50, -.10, .10), (.20, .22, .12))] + [vop_chemin([(x * .50 + u * .08, -.16, .11), (x * .50 + u * .27, -.40 + abs(u) * .08, .11), (x * .50 + u * .33, -.56 + abs(u) * .12, .10)], [.10, .095, .11]) for u in (-1, 0, 1)] + [vop_tige((x * .50, .02, .10), (x * .53, .28, .08), .09, .07)], .035)
        vop_sculpte(j, vop_moins(FP, lambda p: p.z + .0, .04), (x * .5 - .48, -.75, -.08), (x * .5 + .48, .45, .32), .075, FAP_BEC, bas=FAP_OCRE)
        L.append(j)
    # ---- la tete
    K, B0, B = FAP_tete_auvent(); t = P('tete', 0, -.35, 2.5); T = lambda k: max(0, min(1, k))
    def peau(p, n): # masque creme en coeur, joues roses
        x = abs(p.x); a = math.hypot((x - .34) / .42, (p.z - 3.10) / .36); b = math.hypot((x - .56) / .19, (p.z - 2.78) / .13)
        if n.y > -.05: return None
        k = mix(lin(FAP_COR), lin('#fff0dc'), T((1.04 - a) / .10)); return mix(k, lin('#ff6f86'), .80 * T((1 - b) / .5)), 1 if a < 1.04 or b < 1 else 0
    vop_sculpte(t, K, (-1.0, -1.35, 2.2), (1.0, .35, 3.8), .095, FAP_COR, bas='#e85a68', peint=peau)
    vop_sculpte(t, B, (-.55, -2.4, 2.2), (.55, -.6, 3.25), .070, '#ffc45a', bas='#f0973c', peint=lambda p, n: ('#c9543e', .9) if p.z < 2.70 and n.z < -.6 else ('#ff7a66', .85 * max(T((.055 - abs(p.y + 1.50 - .25 * p.x * p.x)) / .02), T((.04 - abs(p.y + 1.68 - .25 * p.x * p.x)) / .02))))
    for x in (-1, 1):
        p, n = vop_colle(B0, (x * .15, -1.30, 3.2)); dep_verre(t, p, (.030, .060, .014), '#a5503a', vop_vers(n), 12, 3)   # narines
        for i in range(2): vop_trait(t, K, [(x * (.66 + i * .015), -1.1, 3.02 - i * .07), (x * (.76 + i * .01), -.95, 3.05 - i * .11)], [.012, .006], '#e8707a', haut=.002, n=5, sub=2)   # rides du rire
    vop_trait(t, B0, [(.27, -1.76, 2.66), (.20, -1.74, 2.76), (.24, -1.66, 2.82), (.17, -1.62, 2.92)], [.014, .012, .010, .004], '#a5503a', haut=.002, n=5, sub=1)   # la felure du bec
    for x in (-1, 1): # gros sourcils en touffe, qui tombent sur les cotes
        for i, (a, z, y, l, d) in enumerate(((.17, 3.50, -1.10, .20, -.02), (.29, 3.51, -1.08, .27, -.05), (.41, 3.47, -1.02, .33, -.10), (.53, 3.40, -.93, .36, -.15), (.63, 3.31, -.82, .34, -.20))):
            p, n = vop_colle(K, (x * a, y, z)); t.tube([p - n * .04 - V((x * .05, 0, 0)), p + n * .12 + V((x * .06, 0, .03)), p + n * .17 + V((x * l * .6, 0, d * .5)), p + n * .13 + V((x * l * .95, 0, d - l * .38))], [.075, .112, .095, .015], ('#fffaf0', '#fff0dc')[i % 2], bas='#ffd9b8', n=7, sub=2)
    for pts, w in (([(.02, -.12, 3.42), (.04, .16, 3.92), (.26, .52, 4.10), (.66, .72, 3.84), (.94, .74, 3.34), (1.02, .70, 2.90)], (.20, .25, .27, .26, .20, .06)), ([(-.12, .02, 3.36), (-.10, .34, 3.72), (.08, .72, 3.74), (.32, .94, 3.40), (.44, .98, 3.00)], (.16, .20, .21, .17, .05)), ([(-.22, .02, 3.30), (-.32, .34, 3.46), (-.36, .66, 3.36), (-.36, .82, 3.06), (-.34, .84, 2.80)], (.13, .16, .17, .13, .04))):
        FAP_plume(t, pts, [(r, r * .42) for r in w], (FAP_COR, FAP_COR, '#ff8a72'), haut=(-.2, .5, 1), n=8, sub=3, pointes=(FAP_CREME, .20), bandes=((FAP_FRAM, .32, .44), (FAP_FRAM, .58, .70)))   # la crete tombante, toute molle
    FAP_meches(t, [((.02 + S(a) * .25, -.42 - C(a) * .24, 3.56), (S(a), -C(a), .5)) for a in (i * .698 for i in range(9))], .095, .24, ('#fffaf0', '#fff0dc'), '#ffd9b8', 6)   # le nid de duvet ou tient la coquille
    m = P('bec', 0, -.6, 2.45); FM = vop_moins(vop_union([vop_oeuf((0, -.98, 2.55), (.33, .36, .20)), vop_tige((0, -1.10, 2.53), (0, -1.70, 2.44), .20, .13)], .12), lambda q: 2.673 + .13 * (q.y + 1.2) - q.z, .05)
    vop_sculpte(m, FM, (-.45, -2.0, 2.15), (.45, -.5, 2.85), .064, '#ffb545', bas='#e0803a', peint=lambda p, n: ('#ff8f9a', .9) if n.z > .75 else None)
    FAP_meches(m, [((x, y, z), (x * 1.2, -.45, -1)) for x, y, z in ((-.16, -1.10, 2.39), (.16, -1.10, 2.39), (0, -1.22, 2.37), (-.08, -1.02, 2.35), (.08, -1.02, 2.35))], .085, .36, ('#fffaf0', '#fff0dc'), '#ffd9b8', 7)   # la barbiche
    so, ev, co = P('dort', 0, -.35, 2.5), P('eveil', 0, -.35, 2.5), P('coquille', 0, -.35, 2.5)
    for x in (-1, 1):
        e = (x * .345, -1.4, 3.17)
        p, n, X, Y = dep_oeil(so, K, e, .220, .245, '#6b3d2a', '#c97a3a', regard=(-x * .04, -.16), pup=.58, ir=.88, n=18, face=.5); s = X * x
        E = FAP_dome(so, p - n * .005, X, Y, n, (.240, .268, .165), lambda u: .10 - .26 * u * x - .06 * u * u, '#ff9a80', '#e8636c', nu=10, nv=4); so.tube(E, [.012] + [.026] * (len(E) - 2) + [.012], '#c23f62', n=6, sub=1)
        so.tube([p + n * .02 - s * .19 - Y * .20, p + n * .05 - Y * .285, p + n * .02 + s * .20 - Y * .20], [.010, .026, .010], '#f0a898', n=6, sub=3)   # les cernes
        p, n, X, Y = dep_oeil(ev, K, e, .235, .275, '#5f3626', '#d98a40', regard=(-x * .05, .03), pup=.62, ir=.88, n=20, face=.5); s = X * x
        ev.tube([p + n * .03 + X * .240 * C(a) + Y * .280 * S(a) for a in (.10, .5, 1.0, 1.571, 2.14, 2.64, 3.04)], [.010, .024, .032, .036, .032, .024, .010], FAP_COR, bas='#e8636c', n=7, haut=n, sub=2)
        ev.tube([p + n * .05 - s * .13 - Y * .235, p + n * .065 - Y * .262, p + n * .05 + s * .14 - Y * .235], [.012, .026, .012], '#c8f4ff', n=7, sub=3)   # l'oeil humide
    FAP_coquille(co, (.0, -.44, 3.50), .42, .66, (.10, -.30, 0)); L += [t, m, so, ev, co]
    # ---- les ailes
    for n, x in (('G', 1), ('D', -1)):
        a = P('aile' + n, x * .75, .1, 2.1); O = V((0, .10, 0)); N = 7   # repliees : un auvent raye, du garrot jusqu'aux pieds
        def R(f, r, z): return O + V((x * C(f) * r, S(f) * r * .95, z))
        for i in range(N):
            f = math.radians(-42 + i * 20.5); g = f + math.radians(1.5); e = 1 if i % 2 else 0; zb = (.62, .42, .30, .26, .28, .36, .50)[i]; h = V((x * C(f), S(f), .25)); o = .035 * e; co = FAP_RAYES[e]
            FAP_plume(a, [R(f, .50, 2.36), R(f, .88 + o, 2.14), R(f, 1.13 + o, 1.60), R(g, 1.27 + o, 1.05), R(g, 1.44 + o, zb)], [(.12, .06), (.175, .07), (.225, .07), (.265, .065), (.265, .06)], (FAP_COR, FAP_COR, co, co, co, co), haut=h, n=8, sub=3)
        for k, (r0, r1, z0, z1, w, m, fo) in enumerate(((.95, 1.22, 2.02, 1.52, .185, 8, -42), (.70, 1.08, 2.34, 1.86, .185, 7, -40))): # duvet corail des epaules, en tuiles
            for i in range(m): f = math.radians(fo + i * 124 / (m - 1)); FAP_plume(a, [R(f, r0 - .08, z0), R(f, (r0 + r1) / 2 + .06, (z0 + z1) / 2 + .06), R(f, r1 + .02, z1)], [(w * .8, .05), (w, .06), (w * .75, .05)], (FAP_COR, FAP_COR, '#ff9a80'), haut=(x * C(f), S(f), .4), n=6, sub=2)
        a.tube([(x * .60, .02, 2.26), (x * 1.00, -.38, 2.06), (x * 1.14, -.76, 1.64), (x * .84, -1.03, 1.40), (x * .52, -1.10, 1.33)], [.20, .215, .19, .155, .15], FAP_COR, bas='#e85a68', n=12, sub=3)   # le bras, et la main posee sur le ventre
        a.boule((x * .46, -1.10, 1.32), (.17, .12, .155), FAP_COR, bas='#f0665f', sub=2)
        for u in (-1, 0, 1): a.tube([(x * .42, -1.12, 1.32 + u * .09), (x * .28, -1.16, 1.29 + u * .125), (x * .15, -1.13, 1.25 + u * .13)], [.075, .078, .070], '#ff8a72', bas=FAP_COR, n=8, sub=2)
        L.append(a)
        G = P('grande' + n, x * .75, .1, 2.1); N = 9   # deployees : 4 m, un creux doux au milieu
        def H(u, y): return .42 * (abs(u - .46) / .54) ** 1.7 - .26 + .10 * max(0, y) ** 2 + .24 * max(0, .25 - u) # hauteur au-dessus de l'epaule
        def Q(u, y): return V((x * (.75 + 4.0 * u), y, 2.1 + H(u, y)))
        for i in range(N):
            u = (i + .35) / N; e = i % 2; l = (1.62, 1.74, 1.80, 1.78, 1.68, 1.52, 1.30, 1.04, .78)[i]; d = .030 + .11 * u ** 3; w = .285; o = V((0, 0, .02 * e)); y0 = -.42 + .30 * u * u
            FAP_plume(G, [Q(u, y0) + o, Q(u + d * .3, y0 + l * .33) + o, Q(u + d * .7, y0 + l * .68) + o, Q(min(1.0, u + d), y0 + l) + o], [(w * .85, .07), (w, .065), (w * 1.02, .06), (w * .80, .05)], (FAP_RAYES[e],) * 2 if e else (FAP_FRAM, '#e8607c'), haut=(0, 0, 1), n=7, sub=3)
        for z in (1, -1):
            for i in range(9): u = i / 9.2; y0 = -.46 + .30 * u * u; l = .62 - .30 * u; FAP_plume(G, [Q(u, y0) + V((0, 0, z * .10)), Q(u + .008, y0 + l * .55) + V((0, 0, z * .10)), Q(u + .015, y0 + l) + V((0, 0, z * .055))], [(.24, .05), (.265, .05), (.18, .035)], (FAP_COR, '#ff9a80'), n=5, sub=2)
        A = vop_courbe([Q(-.10, -.10), Q(.06, -.42), Q(.25, -.52), Q(.46, -.60), Q(.72, -.42), Q(1.0, -.10)], [.30, .27, .21, .19, .12, .055], 3); G.tube([p for p, r in A], [r for p, r in A], FAP_COR, bas='#e85a68', n=10, sub=1)
        for k in (-1, 0, 1): p = Q(.46, -.66); G.tube([p, p + V((x * (.10 * k + .02), -.13, .02)), p + V((x * (.17 * k + .03), -.24, -.02))], [.085, .080, .070], FAP_COR, bas='#e85a68', n=8, sub=2)
        L.append(G)
    k = P('queue', 0, .6, 1.0)
    for i, (a, l, co) in enumerate(((-.42, .98, FAP_FRAM), (.42, .98, FAP_FRAM), (0, 1.18, FAP_COR))): FAP_plume(k, [(a * .25, .70, 1.12), (a * .7, 1.08, 1.02), (a * 1.25, .75 + l * .72, .72), (a * 1.6, .85 + l * .9, .50 - .06 * (i == 2))], [(.15, .10), (.20, .08), (.23, .07), (.16, .05)], (co, co), haut=(0, .3, 1), n=8, sub=3, pointes=(FAP_CREME, .28))
    FAP_meches(k, [((S(a) * .10, .84, 1.06 + C(a) * .10), (S(a), .9, C(a) * .8)) for a in (i * 1.2566 for i in range(5))], .12, .28, (FAP_COR, '#ff9a80'), FAP_FRAM, 6); return L + [k]

# ---- les petits pteroplumes
def FAP_meche(s, p, k=1.0): # trois petites plumes de travers, la marque de famille de Bout-de-Plume
    p = V(p)
    for (a, h, l, w), co, bo in (((.10, .10, .23, .034), FAP_COR, '#ff9a80'), ((.21, .055, .20, .032), FAP_JAUNE, '#ffe98a'), ((-.05, .11, .15, .028), FAP_COR, '#ff9a80')):
        FAP_plume(s, [p, p + V((a * .35, -.012, h * .75)) * k, p + V((a * .85, .0, h * 1.1)) * k, p + V((a * 1.35, .012, h * .75 - (l - .2) * .2)) * k], [(w * .5 * k, w * .45 * k), (w * k, w * .5 * k), (w * 1.05 * k, w * .45 * k), (w * .35 * k, w * .25 * k)], (co, bo), haut=(0, -1, .5), n=7, sub=3)
    s.boule(p, (.034 * k, .040 * k, .026 * k), FAP_COR, sub=1)
@modele
def meche(): b = P('meche'); FAP_meche(b, (0, -.11, .690)); return [b]   # se pose sur la crete de ptero (meme repere)
@modele
def pteroperche(): # petit pteroplume pose, ailes repliees ; les serres tiennent a z = 0
    BL, BB, RO, VE, CL = '#35b8c9', '#1f8aa8', '#ff5d8f', '#d9fff2', '#7fe0e2'; c = P('corps', 0, 0, .1); T = lambda k: max(0, min(1, k))
    F = vop_union([vop_oeuf((0, .02, .27), (.205, .195, .205)), vop_oeuf((0, -.01, .43), (.135, .130, .12))], .10)
    vop_sculpte(c, F, (-.26, -.24, .02), (.26, .28, .62), .032, BL, bas=BB, peint=lambda p, n: (VE, T((.155 - .10 * max(0, p.z - .30) + .012 * abs(S(p.z * 45)) - abs(p.x)) / .02)) if p.y < .02 else None)
    for z, m in ((.36, 2), (.29, 3), (.22, 2)):
        for i in range(m): x = (i - (m - 1) / 2) * .075; vop_trait(c, F, [(x - .022, -.3, z + .010), (x, -.3, z - .008), (x + .022, -.3, z + .010)], [.003, .005, .003], CL, haut=.001, n=4, sub=2)
    for x in (-1, 1):
        c.tube([(x * .085, -.03, .10), (x * .090, -.05, .035)], [.030, .028], '#ffb52e', n=7, sub=1)
        for u in (-1, 0, 1): c.tube([(x * .090, -.045, .030), (x * .090 + u * .036, -.115 + abs(u) * .012, .036), (x * .090 + u * .044, -.150 + abs(u) * .018, .008)], [.022, .025, .020], '#ffb52e', bas='#e8932e', n=6, sub=1)
    for a, co in ((-.10, RO), (.10, RO), (0, BL)): FAP_plume(c, [(a * .3, .14, .20), (a * .8, .27, .13), (a * 1.25, .37, .03)], [(.045, .03), (.058, .022), (.040, .014)], (co, co), haut=(0, .6, 1), n=7, sub=2, pointes=(FAP_JAUNE, .25))
    t = P('tete', 0, -.02, .48); K = vop_union([vop_oeuf((0, -.03, .605), (.185, .170, .160))] + [(vop_oeuf((x * .095, -.085, .555), (.095, .090, .075)), .05) for x in (-1, 1)], .06)
    def peau(p, n): x = abs(p.x); a = math.hypot((x - .080) / .088, (p.z - .615) / .085); return (VE, T((1 - a) / .15)) if n.y < -.05 and a < 1 else None
    vop_sculpte(t, K, (-.23, -.24, .42), (.23, .18, .80), .028, BL, bas='#2aa0b8', peint=peau)
    BE = vop_moins(vop_union([vop_oeuf((0, -.195, .572), (.068, .070, .045)), vop_tige((0, -.21, .570), (0, -.375, .532), .044, .020)], .02), lambda q: q.z - .548 - .14 * (q.y + .20), .008); vop_sculpte(t, BE, (-.10, -.44, .48), (.10, -.10, .65), .017, '#ffc04a', bas='#ff9a2e')
    t.tube([(0, -.15, .535), (0, -.24, .528), (0, -.315, .514)], [(.052, .018), (.036, .016), (.014, .010)], '#f08a2e', n=8, sub=2)
    FAP_plume(t, [(0, -.12, .735), (0, .02, .845), (0, .15, .860), (0, .26, .800)], [(.045, .055), (.040, .060), (.030, .045), (.012, .018)], (RO, RO, '#ff8fb0'), haut=(0, 0, 1), n=8, sub=3); FAP_meche(t, (.005, -.085, .790), 1.0)
    for x in (-1, 1):
        dep_oeil(t, K, (x * .085, -.3, .622), .046, .056, DE_ENCRE, None, pup=.4, ir=.88, regard=(-x * .05, 0), n=18, face=.4)
        p, n = vop_colle(K, (x * .128, -.2, .545)); dep_verre(t, p, (.034, .026, .006), RO, vop_vers(n), 12, 3)
        vop_trait(t, K, [(x * .060, -.3, .722), (x * .095, -.3, .722), (x * .128, -.3, .700)], [.003, .006, .003], BB, haut=.003, n=5, sub=2)
    L = [c, t]
    for n, x in (('G', 1), ('D', -1)):
        a = P('aile' + n, x * .13, .02, .43); R = lambda f, r, z: V((x * C(f) * r, .02 + S(f) * r, z))
        for i, (f, z, co) in enumerate(((-.42, .15, RO), (0, .09, BL), (.42, .07, RO), (.84, .09, BL))): FAP_plume(a, [R(f, .125, .45), R(f, .215, .33), R(f, .235, .22), R(f + .06, .240, z)], [(.035, .02), (.056, .020), (.060, .018), (.040, .014)], (BL, co, co), haut=(x * C(f), S(f), .2), n=7, sub=2, pointes=(FAP_JAUNE if i % 2 else '#ff8fb0', .14))
        for i in range(4): f = -.50 + i * .46; FAP_plume(a, [R(f, .120, .475), R(f, .222, .395), R(f, .248, .305)], [(.035, .02), (.060, .020), (.036, .014)], (BL, BL, CL), haut=(x * C(f), S(f), .5), n=6, sub=2)
        a.tube([R(-.2, .10, .47), R(-.55, .205, .42), R(-.72, .232, .32), R(-.80, .222, .235)], [.034, .036, .030, .022], BB, n=7, sub=2); L.append(a)
    return L

# ---- les gens de Nid-sur-Nid
def FAP_visage(L): # humain sans sourcils, sans yeux, sans nez, sans pommettes : le visage est refait
    c, t = vop_epure(L, True)[:2]; vop_trie(t, lambda p, n: p.y < -.24 and n == 42 and abs(p.z - .92) < .01); FAP_tasse(c); FAP_tasse(t); return c, t
def FAP_tasse(s): # apres vop_trie : remet les sommets dans l'ordre (bloc et FAP_plume en ont besoin)
    m = bpy.data.meshes.new('tasse'); s.bm.to_mesh(m); s.bm.free(); s.bm = bmesh.new(); s.bm.from_mesh(m); s.col = s.bm.verts.layers.float_color['Col']; return s
def FAP_joue(t, x, z, r, col): p, n = vop_colle(VOP_FACE, (x, -.4, z)); dep_verre(t, p, (r, r * .75, .014), col, vop_vers(n), 14, 3)
def FAP_corde(s, pts, r, n=6, sub=4, col=FAP_CORDE): s.tube(pts, [r] * len(pts), col, bas='#e0702e', n=n, sub=sub)
@modele
def vertige(): # Tonton Vertige : tout rond, un peu vert, encorde de partout
    PE, B1, B2, OR = '#a56c46', FAP_MENTHE, '#5fbfa6', FAP_CORDE; L = humain(PE, '#4a2a2c', FAP_FRAM, FAP_CREME, barbe=False, os=False, main=PE, nez='#8a5236'); c, t = FAP_visage(L)
    BE = vop_oeuf((0, -.03, .47), (.425, .405, .30)); c.boule((0, -.03, .47), (.425, .405, .30), FAP_FRAM, bas='#a8325e', sub=4); F = vop_union([BE] + VOP_CORPS, .08)
    vop_pois(c, BE, [(S(a) * .42, -C(a) * .42, z) for a, z in ((-.75, .60), (0, .64), (.75, .60), (1.6, .62), (-1.6, .62), (2.5, .62), (-2.5, .62))], .042, FAP_CREME)
    for z, u in ((.375, .02), (.435, -.02), (.495, .015)): dep_anneau(c, (0, -.03, z), (u, u * .6, 1), (.425 - abs(z - .47) * .2, .408 - abs(z - .47) * .2), .034, OR, bas='#e0702e', k=20, n=6)   # trois tours de corde, on ne sait jamais
    c.boule((0, -.455, .435), (.075, .055, .070), OR, bas='#e0702e', sub=2)
    for x in (-1, 1): c.tube([(x * .02, -.47, .45), (x * .13, -.50, .53), (x * .17, -.49, .43), (x * .03, -.47, .42)], [.022, .026, .026, .022], OR, bas='#e0702e', n=6, sub=3); c.tube([(x * .02, -.48, .41), (x * .06, -.50, .30), (x * .09, -.48, .22)], [.024, .023, .028], OR, bas='#e0702e', n=6, sub=2)
    D = vop_union([vop_oeuf((0, .06, 1.14), (.455, .410, .37)), (vop_tige((0, .08, 1.42), (0, .10, 1.52), .16, .10), .12)], .08); dep_coiffe(t, D, lambda q: q.z - 1.150 - .10 * max(0, -q.y), B1, B2, (-.55, -.45, .95), (.55, .56, 1.75), .060)   # le bonnet
    dep_anneau(t, (0, .055, 1.185), (0, .10, 1), (.445, .415), .062, '#d8fff0', bas=B1, k=22, n=7); dep_pompon(t, (0, .10, 1.67), .115, ('#fffaf0', FAP_CREME), 30, 1)
    for i in range(12): a = i * .5236 + .26; vop_ruban(t, D, [(C(a) * .46, .06 + S(a) * .42, 1.27), (C(a) * .32, .06 + S(a) * .29, 1.45), (C(a) * .16, .07 + S(a) * .14, 1.56)], [.010, .011, .005], .010, (B2,) * 3, sub=2)
    for x in (-1, 1): # les oreillettes tirees jusqu'au menton
        t.tube([(x * .405, .01, 1.17), (x * .425, -.01, 1.00), (x * .385, -.05, .84), (x * .325, -.09, .755)], [(.10, .06), (.125, .06), (.095, .05), (.03, .03)], B1, bas=B2, n=10, haut=(1, 0, 0), sub=3)
        t.tube([(x * .33, -.10, .76), (x * .20, -.24, .690), (x * .02, -.31, .675)], [.016, .017, .018], '#d8fff0', n=6, sub=3); t.tube([(x * .02, -.32, .675), (x * .10, -.37, .72), (x * .12, -.36, .655), (x * .03, -.33, .665)], [.014, .016, .016, .014], '#d8fff0', n=5, sub=2)
        p, n, X, Y = dep_oeil(t, VOP_FACE, (x * .128, -.4, 1.035), .092, .108, '#6b3d2a', '#a5653a', regard=(-x * .16, -.06), pup=.52, ir=.50, n=20); s = X * x   # yeux ronds, minuscules pupilles
        vop_trait(t, VOP_FACE, [(x * .050, -.4, 1.185), (x * .125, -.4, 1.170), (x * .225, -.4, 1.120)], [.022, .030, .012], '#4a2a2c', haut=.030, n=7)
        FAP_joue(t, x * .235, .905, .062, '#9ec46a')
    t.boule((0, -.350, .945), (.088, .080, .074), '#c07a52', sub=3); vop_trait(t, VOP_FACE, [(-.105, -.4, .800), (-.055, -.4, .826), (0, -.4, .800), (.055, -.4, .826), (.105, -.4, .800)], [.008, .014, .014, .014, .008], '#5a1f2c', haut=.006, n=6)   # bouche qui tremble
    for x, z, k in ((.27, 1.075, 1.0), (-.285, 1.02, .8)): p, n = vop_colle(VOP_FACE, (x, -.4, z)); t.tube([p + n * .012 + V((0, 0, .055 * k)), p + n * .018, p + n * .020 - V((0, 0, .020 * k))], [.004, .020 * k, .024 * k], '#c8f4ff', bas='#8fd8ff', n=7, sub=2)   # sueurs froides
    for v in t.bm.verts: # un peu vert de peur : le bas du visage
        if abs(VOP_FACE(v.co)) < .003 and v.co.y < .1: v[t.col] = (*mix(v[t.col], lin('#9ab85e'), .55 * max(0, min(1, (1.03 - v.co.z) / .22))), 1)
    w = P('cordes'); q = random.Random(3)
    for i, a in enumerate((-.62, math.pi + .62, 1.5708)):
        u = V((C(a), S(a), 0)); b = V((0, -.03, .435)) + V((u.x * .43, u.y * .41, 0)); e = u * 1.2; FAP_corde(w, [b - u * .03, b + (e - b) * .35 - V((0, 0, .045)), b + (e - b) * .72 - V((0, 0, .085)), e + V((0, 0, .215))], .026)
        w.tube([e - u * .05 + V((0, 0, -.12)), e + V((0, 0, .15)), e + u * .06 + V((0, 0, .35))], [.040, .050, .054], FAP_BOIS, bas='#6b3a44', n=8, sub=1); w.boule(e + u * .062 + V((0, 0, .368)), (.050, .050, .020), '#e0b08a', rot=vop_vers(u * .06 + V((0, 0, .3))), sub=1)
        for z in (.185, .225): dep_anneau(w, e + u * .012 + V((0, 0, z)), u * .2 + V((0, 0, 1)), .058, .022, OR, k=9, n=5)
        w.boule(e, (.13, .12, .045), '#a8d8a0', bas='#5fa88a', sub=2)
    return L + [w]
FAP_RUBANS = ('#ff7a66', FAP_JAUNE, FAP_TURQ, '#d9486e', FAP_MENTHE, FAP_CORDE, '#a48cf0')
@modele
def ficelle(): # Ficelle, faiseuse de cerfs-volants : mince, vive, la robe tout en rubans, la bobine sur la hanche
    PE, H1, H2 = '#eab06c', '#a8443c', '#5f2440'; L = humain(PE, H1, FAP_CREME, FAP_ABRI, barbe=False, os=False, main=PE, nez='#d98a52'); c, t = FAP_visage(L); vop_trie(c, lambda p, n: n == 42); FAP_tasse(c)
    for v in c.bm.verts: v.co.x *= .80; v.co.y *= .80
    for i in range(16): # les rubans, qui s'ouvrent en corolle
        a = i * .3927 + .1; k = .03 if i % 2 else 0; l = (.20, .15, .23, .17)[i % 4]; d = V((C(a), S(a), 0)); FAP_plume(c, [d * .165 + V((0, 0, .72)), d * (.245 + k * .5) + V((0, 0, .56)), d * (.300 + k) + V((0, 0, .38)), d * (.390 + k) + V((-S(a) * .04, C(a) * .04, l))], [(.040, .016), (.056, .017), (.072, .017), (.066, .013)], (FAP_RUBANS[i % 7],) * 2, haut=(d.x, d.y, .3), n=6, sub=3)
    for i in range(14): a = i * .4488; c.boule((C(a) * .165, S(a) * .150 - .005, .715), (.040, .040, .030), FAP_RUBANS[i % 7], sub=1)
    dep_anneau(c, (0, 0, .52), (0, 0, 1), (.305, .300), .024, '#fff0cf', k=20, n=6)
    b = V((.345, -.10, .50)); u = V((.90, -.44, .10)).normalized(); Rb = vop_vers(u); _, X, Y = dep_repere(u)   # la grosse bobine
    for z in (-.105, .085): c.cyl(b + u * z, .135, .135, .034, '#d9a06a', rot=Rb, n=18, biseau=.010, bas=FAP_BOIS)
    c.tour(b - u * .08, [(.085, 0), (.108, .035), (.112, .085), (.108, .13), (.085, .17)], FAP_TURQ, rot=Rb, n=16, bas='#1fa0a8')
    for z in (-.045, -.005, .035): dep_anneau(c, b + u * z, u + X * .06, .108, .011, '#8ff0e4', k=14, n=4)
    c.boule(b + u * .118, (.034, .034, .014), FAP_BOIS, rot=Rb, sub=1); c.tube([b + Y * .11, b + Y * .06 - X * .16 + u * .03, V((.40, -.16, .345))], [.008] * 3, '#8ff0e4', n=4, sub=3)
    D = vop_oeuf((0, .07, 1.06), (.415, .375, .385)); dep_coiffe(t, D, lambda q: q.y + .06 + (q.z - 1.0) * .80, H1, H2, pas=.050)
    for x, w in ((-1, 1.0), (1, 1.0)): t.tube([(x * .04, -.215, 1.350), (x * .19, -.292, 1.245), (x * .33, -.215, 1.110), (x * .385, -.07, .93), (x * .365, -.06, .80)], [.045, .078, .072, .050, .012], H1, bas=H2, n=9, sub=3)
    t.tube([(.02, -.25, 1.345), (-.08, -.335, 1.29), (-.17, -.335, 1.205)], [.045, .050, .010], '#c2584a', n=7, sub=3)   # la meche rebelle
    q = [(0, .22, 1.36), (.03, .40, 1.52), (.09, .56, 1.42), (.12, .60, 1.14), (.05, .56, .88)]; t.tube(q, [.10, .15, .165, .13, .03], H1, bas=H2, n=10, sub=3)   # la queue de cheval
    for dx, l in ((.08, .30), (-.07, .24)): t.tube([(.09 + dx * .3, .54, 1.40), (.10 + dx, .56, 1.16), (.09 + dx * 1.6, .50, 1.18 - l)], [.07, .075, .015], '#c2584a', bas=H2, n=6, sub=2)
    dep_anneau(t, (.01, .29, 1.435), (.10, .75, .65), .115, .034, FAP_JAUNE, k=12, n=6)
    for (x, y, z), co in (((-.30, .40, 1.62), FAP_TURQ), ((.30, .30, 1.72), '#ff7a66'), ((-.36, .46, 1.46), FAP_JAUNE)): FAP_plume(t, [(.0, .27, 1.50), (x * .5, y - .05, z + .05), (x, y, z), (x * 1.25, y + .06, z - .10)], [(.02, .012), (.045, .014), (.040, .012), (.028, .010)], (co, co), haut=(0, .6, 1), n=6, sub=3)
    t.tube([(-.375, -.21, 1.005), (-.415, .0, 1.115), (-.44, .15, 1.195)], [.024, .027, .027], '#fff0cf', bas='#e8c79a', n=7, sub=1); t.tour((-.375, -.21, 1.005), [(.024, 0), (.014, .045), (.003, .070)], FAP_FRAM, rot=vop_vers((.18, -.95, -.50)), n=7)   # le crayon d'os
    for x in (-1, 1): t.boule((x * .345, -.05, .955), (.055, .050, .085), PE, sub=2)
    for x in (-1, 1):
        p, n, X, Y = dep_oeil(t, VOP_FACE, (x * .132, -.4, 1.045), .082, .100, '#1a7a80', '#5fd8c8', pup=.62, ir=.80, regard=(-x * .04, .02), n=20); s = X * x
        t.tube([p + n * .020 - s * .066 + Y * .068, p + n * .030 + Y * .100, p + n * .022 + s * .080 + Y * .060, p + n * .020 + s * .114 + Y * .074], [.005, .010, .010, .004], H2, n=6, sub=3)
        vop_trait(t, VOP_FACE, [(x * .075, -.4, 1.212), (x * .145, -.4, 1.222), (x * .215, -.4, 1.180)], [.008, .013, .006], H2, haut=.010, n=6); FAP_joue(t, x * .225, .920, .054, '#ff8a6a')
        for a, z in ((.185, .955), (.215, .975), (.245, .955)): p, n = vop_colle(VOP_FACE, (x * a, -.4, z)); t.boule(p + n * .012, (.008, .008, .004), '#b8683a', rot=vop_vers(n), sub=1)
    t.boule((0, -.335, .955), (.058, .058, .050), '#d98a52', sub=3); p, n = vop_colle(VOP_FACE, (0, -.4, .840)); dep_verre(t, p, (.078, .044, .010), '#8a3038', vop_vers(n), 18, 3); dep_verre(t, p + n * .007 + V((0, 0, .019)), (.058, .015, .008), '#fffaf0', vop_vers(n), 14, 3); dep_verre(t, p + n * .007 - V((0, 0, .021)), (.040, .015, .008), '#ff7f8f', vop_vers(n), 12, 3); vop_trait(t, VOP_FACE, [(-.110, -.4, .884), (-.075, -.4, .866)], [.004, .007], '#8a3038', haut=.002, n=5, sub=1); vop_trait(t, VOP_FACE, [(.110, -.4, .884), (.075, -.4, .866)], [.004, .007], '#8a3038', haut=.002, n=5, sub=1)
    for i, x in ((2, 1), (4, -1)): # bras minces, bracelets de fil
        for v in L[i].bm.verts: k = max(0, min(1, (v.co.z - .30) / .15)); m = x * (.27 + (.64 - v.co.z) * .55); v.co.x = v.co.x + (m - v.co.x) * .28 * k; v.co.y *= 1 - .28 * k
        for z, co in ((.385, FAP_TURQ), (.425, FAP_JAUNE)): dep_anneau(L[i], (x * .422, -.045, z), (x * .2, -.2, 1), .068, .014, co, k=11, n=5)
    for i in (3, 5):
        for v in L[i].bm.verts: v.co.x *= .86; v.co.y = v.co.y * .90
    for z in L: dep_bouge(z, lambda p: V((p.x * .92, p.y * .95, p.z * 1.06)))
    return L
def FAP_feuille(s, P0, w, col, bas, haut): # grande feuille a dents rondes, nervure claire
    A = [V(p) for p in P0]; h = V(haut).normalized(); s.tube(A, [(w * .25, .012), (w, .015), (w * .95, .014), (w * .10, .008)], col, bas=bas, n=8, sub=4, haut=haut)
    for z in (1, -1): s.tube([p + h * .014 * z for p in A], [.013, .012, .010, .004], '#d5f58a', n=4, sub=3)
    C2 = vop_courbe(A, [w * .25, w, w * .95, w * .10], 4)
    for i in (3, 5, 7, 9):
        p, r = C2[i]; d = (C2[i + 1][0] - C2[i - 1][0]).normalized(); X = d.cross(h).normalized()
        for x in (-1, 1): s.boule(p + X * x * r * .80 + d * .01, (r * .42, r * .42, .012), col, bas=bas, rot=vop_vers(h), sub=1); s.tube([p + h * .012 - d * .02, p + X * x * r * .70 + d * .035 + h * .012], [.007, .003], '#d5f58a', n=4, sub=1)
@modele
def ploum(): # Ploum, six ans, 1.0 m : deux feuilles pour ailes, une dent en moins
    PE, H1, H2 = '#9a6240', '#3a2030', '#22121e'; L = humain(PE, H1, FAP_JAUNE, '#ff9a5a', barbe=False, os=False, main=PE, nez='#84502f'); c, t = FAP_visage(L)
    F = vop_union(VOP_CORPS, .08)
    for q in ([(0, .345), (0, .43), (0, .52)], [(0, .40), (-.06, .45), (-.10, .50)], [(0, .40), (.06, .45), (.10, .50)]): vop_trait(c, F, [(x, -.5, z) for x, z in q], [.020, .024, .014], FAP_TURQ, haut=.004, n=6)   # une patte d'oiseau peinte sur sa peau de bete
    D = vop_oeuf((0, .07, 1.07), (.425, .385, .40)); dep_coiffe(t, D, lambda q: q.y + .03 + (q.z - 1.0) * .85, H1, H2, pas=.055); r = random.Random(6)
    for i, d in enumerate(dep_boules(30, 1, haut=1.0, bas=-.25)): # tignasse en boucles
        p = V((0, .07, 1.07)) + V((d.x * .40, d.y * .36, d.z * .375))
        if p.y < -.03 - (p.z - 1.0) * .85: continue
        t.boule(p, r.uniform(.100, .130), H1, bas=H2, sub=2, bruit=.02, freq=8)
    for x, y, z, q in ((-.24, -.20, 1.27, .085), (-.10, -.27, 1.31, .085), (.05, -.27, 1.32, .080), (.19, -.22, 1.28, .085), (-.36, -.09, 1.12, .080), (.36, -.09, 1.12, .080)): t.boule((x, y, z), q, H1, bas=H2, sub=2)
    dep_anneau(t, (0, .045, 1.225), (0, -.12, 1), (.440, .400), .030, FAP_CREME, bas=FAP_ABRI, k=20, n=6)
    FAP_plume(t, [(.24, .20, 1.28), (.30, .27, 1.52), (.40, .32, 1.74), (.54, .34, 1.88)], [(.020, .014), (.075, .018), (.080, .016), (.020, .010)], ('#ffffff', FAP_CREME, FAP_COR), haut=(0, -1, .1), n=7, sub=3, pointes=('#ff7a66', .34)); t.tube([(.24, .195, 1.26), (.30, .252, 1.52), (.40, .302, 1.74)], [.012, .010, .005], '#fffaf0', n=4, sub=2)
    for x in (-1, 1):
        t.boule((x * .20, -.17, .87), (.150, .140, .115), PE, sub=2)
        dep_oeil(t, VOP_FACE, (x * .135, -.4, 1.045), .088, .110, '#4a2620', '#8a4a30', pup=.66, ir=.90, regard=(-x * .04, .05), n=20)
        vop_trait(t, VOP_FACE, [(x * .075, -.4, 1.195), (x * .145, -.4, 1.222), (x * .215, -.4, 1.190)], [.010, .018, .008], H2, haut=.008, n=6); t.boule((x * .252, -.292, .900), (.055, .026, .040), '#ff7f6a', rot=(0, 0, x * .55), sub=2)
        t.boule((x * .355, -.03, .965), (.060, .055, .085), PE, sub=2)
    t.boule((0, -.335, .960), (.062, .056, .052), '#84502f', sub=2)
    p, n = vop_colle(VOP_FACE, (0, -.4, .835)); n = V((0, -1, -.15)).normalized(); R = vop_vers(n); p = p - n * .004; dep_verre(t, p, (.115, .068, .034), '#6b1a2c', R, 20, 4); dep_verre(t, p + n * .026 - V((0, 0, .036)), (.060, .022, .014), '#ff7f8f', R, 12, 3)
    for u in (-.058, .058, -.0): # la dent du milieu, a droite, est tombee
        if u: t.bloc(p + n * .026 + V((u - (.018 if u > 0 else -.0), 0, .036)), (.044, .022, .038), '#fffdf4', biseau=.010)
    vop_trait(t, VOP_FACE, [(-.150, -.4, .890), (-.10, -.4, .888), (0, -.4, .900), (.10, -.4, .888), (.150, -.4, .890)], [.005, .009, .009, .009, .005], '#6b1a2c', haut=.014, n=5, sub=2)
    for i, x in ((2, 1), (4, -1)): # les bras ouverts, pret a decoller, une feuille nouee a chacun
        b = L[i]; b.bm.clear(); b.col = b.bm.verts.layers.float_color.get('Col') or b.bm.verts.layers.float_color.new('Col')
        A = [V((x * .20, 0, .640)), V((x * .37, -.02, .620)), V((x * .53, -.05, .690))]; b.tube(A, [.078, .070, .070], PE, n=10); b.boule((x * .60, -.065, .725), (.105, .095, .100), PE, sub=3)
        for k in (-1, 0, 1): b.boule((x * (.665 + .012 * (k == 0)), -.085 + k * .055, .765 - abs(k) * .012), .044, PE, sub=2)
        FAP_feuille(b, [(x * .26, .06, .690), (x * .50, .14, .640), (x * .86, .22, .560), (x * 1.18, .27, .400)], .185, '#5fd36a', '#2f9a5a', (x * .25, -.55, 1.0))
        for q, a in ((.33, (1, 0, -.05)), (.49, (1, -.2, .4))): dep_anneau(b, (x * q, -.018 if q < .4 else -.045, .625 if q < .4 else .670), (x * a[0], a[1], a[2]), .080, .018, FAP_CORDE, k=11, n=5)
        b.tube([(x * .33, -.09, .66), (x * .30, -.17, .70), (x * .36, -.17, .72), (x * .33, -.09, .66), (x * .37, -.15, .60)], [.012] * 5, FAP_CORDE, n=5, sub=2)
    K = .665
    for z in L: dep_bouge(z, lambda q: q * K)
    return L
