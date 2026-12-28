# ---------------------------------------------------------------- terre 6 : le Desert des Os qui chantent, les objets (noms propres a ce fichier : deo_ et DEO_)
DE_OS, DE_OSB, DE_CREUX, DE_SABLE, DE_SABLEB, DE_ROCHE, DE_ROCHEB = '#fff3d6', '#e8c79a', '#b98a6a', '#ffc65a', '#f09a52', '#e0704a', '#8a3f56'
DE_CHANT, DE_VIOLET, DE_VIOLETB, DE_ROSE, DE_BLEU, DE_DORE, DE_ENCRE = '#3fe0d0', '#8f5fd0', '#5f3a9c', '#ff7ab8', '#4aa8ff', '#ffd166', '#2a1622'
DEO_TURQ, DEO_JOUE = ('#0fa5a5', '#25cfc4', '#7ff5e2'), '#ffa08e'   # bord, milieu et coeur d'une bande qui chante
def deo_face(f, x, z, y=-9.0): # le point de la surface f qu'on voit de devant en (x, z), et sa normale
    p = V((x, y, z)); m, q = 9e9, p
    for _ in range(80):
        d = f(p)
        if d < m: m, q = d, p.copy()
        if abs(d) < 1e-4 or p.y > y + 40: break
        p.y += d * .8
    return (q, vop_pente(f, q)) if m < 1e-3 else vop_colle(f, q, 6)   # a cote de la forme : son bord le plus proche
def deo_arc(s, f, x, z, w, h, r, col=DE_ENCRE, y=-9.0, n=6): # trait courbe sur un visage ; h > 0 : creux vers le bas (dodo, sourire), h < 0 : oeil rieur
    return s.tube([deo_face(f, x + u * w, z + h * (u * u - .5), y)[0] for u in (-1, -.55, 0, .55, 1)], [r * .6, r, r * 1.1, r, r * .6], col, n=n, sub=2)
def deo_joue(s, f, x, z, r, col=DEO_JOUE, y=-9.0, sub=2): p, n = deo_face(f, x, z, y); return s.boule(p, (r, r * .72, r * .22), col, rot=vop_vers(n), sub=sub)
def deo_oeil(s, f, x, z, r, y=-9.0, iris=None, reg=(0, 0), sub=3, pup=None): # gros oeil brillant ; reg : ou il regarde
    p, n = deo_face(f, x, z, y); a = math.atan2(n.x, -n.y); R = (0, 0, a); X = V((C(a), S(a), 0)); D = V((n.x, n.y, 0)).normalized(); Z = V((0, 0, 1)); s.boule(p, (r, r * .42, r * 1.12), '#fffaf0', rot=R, sub=sub); q = p + X * reg[0] * r + Z * reg[1] * r
    if iris: s.boule(q + D * r * .16, (r * .74, r * .34, r * .84), iris, rot=R, sub=sub)
    s.boule(q + D * r * .27, (r * .52, r * .27, r * .62), DE_ENCRE, rot=R, sub=pup or sub); s.boule(q + D * r * .47 + X * r * .17 + Z * r * .26, (r * .2, r * .1, r * .2), '#ffffff', rot=R, sub=2); s.boule(q + D * r * .47 - X * r * .18 - Z * r * .22, (r * .09, r * .06, r * .09), '#ffffff', rot=R, sub=1)
def deo_pose(s, n0, mat): # deplace tout ce qui a ete ajoute depuis n0
    for v in list(s.bm.verts)[n0:]: v.co = mat @ v.co
def deo_peau(s, R, cols, peint=None, **k): # peau tendue sur des anneaux de points, une couleur par anneau ; peint(anneau, rang) la change
    A = [[s.bm.verts.new(p) for p in r] for r in R]; n = len(R[0]); B = []
    for a, b in zip(A, A[1:]):
        for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
    for r, w, inv in ((R[0], A[0], 1), (R[-1], A[-1], 0)):
        c = s.bm.verts.new([sum(x[i] for x in r) / n for i in range(3)]); B.append(c)
        for q in range(n): t = (w[q], w[(q + 1) % n], c); s.bm.faces.new(t[::-1] if inv else t)
    s.fin([v for a in A for v in a] + B, '#ffffff', **k)
    for i, a in enumerate(A):
        for j, v in enumerate(a + ([B[0]] if i == 0 else []) + ([B[1]] if i == len(A) - 1 else [])): c = lin(peint(i, j) if peint else cols[i]); g = 1 + .07 * noise.noise(v.co * 3.1); v[s.col] = (*(x * g for x in c), 1)
    return s
def deo_osselet(s, a, b, r, w, col=DE_OS, d=(1, 0, 0), n=8, sub=2, bas=None): # petit os simple : une tige et deux coeurs ; d : le sens des coeurs
    a, b, d = V(a), V(b), V(d).normalized(); u = (b - a).normalized(); s.tube([a, (a + b) / 2, b], [r, r * .8, r], col, n=n, sub=2, bas=bas)
    for p, g in ((a, -1), (b, 1)):
        for x in (-1, 1): s.boule(p + d * x * w * .5 + u * g * w * .15, w * .62, col, sub=sub, bas=bas)
def deo_grains(s, L, r, cols, sub=1): # petites pastilles bombees posees sur une surface : L = (point, normale)
    for i, (p, n) in enumerate(L): s.boule(p, (r, r, r * .35), cols[i % len(cols)], rot=vop_vers(n), sub=sub)
def deo_coupe(f, z0, z1, k=.05): # aplatit le dessous a z0 et le dessus a z1
    g = vop_moins(f, lambda q: q.z - z0, k) if z0 is not None else f
    return vop_moins(g, lambda q: z1 - q.z, k) if z1 is not None else g

# ---- le grillon, l'os et la coquille
def deo_ressort(s, a, b, r, e, tours=4, n=5, col='#2f9e78'): # antenne en ressort
    a, b = V(a), V(b); m = tours * 9; u = (b - a).normalized(); x = u.cross(V((0, 1, 0))).normalized(); y = u.cross(x)
    s.tube([a.lerp(b, i / m) + (x * C(i * .6981) + y * S(i * .6981)) * r * min(1, i / 4, (m - i) / 4) for i in range(m + 1)], [e] * (m + 1), col, bas='#1f7a68', n=n, sub=1)
@modele
def grillon(): # il chante quand il se croit seul ; cache : la tete rentree, un seul oeil depasse
    VERT, VERTB, MENTHE, CAPE, CAPEB = '#b4ec78', '#5cc47c', '#c4ffe0', '#35c493', '#157a78'; PV = (0, -.12, .28)
    B = vop_union([vop_oeuf((0, .055, .19), (.185, .215, .165)), vop_oeuf((0, -.08, .17), (.15, .12, .13))], .08); c = P('corps'); vop_sculpte(c, B, (-.26, -.28, -.03), (.26, .34, .42), .042, VERT, bas=VERTB)
    G = vop_moins(vop_oeuf((0, .085, .225), (.222, .255, .195)), lambda q: (q.z - .20) + .42 * (q.y + .13) - .25 * abs(q.x), .03); vop_sculpte(c, G, (-.28, -.24, 0), (.28, .40, .48), .036, CAPE, bas=CAPEB, peint=lambda p, n: ('#a8f5cf', max(0, min(1, (.055 - ((p.z - .20) + .42 * (p.y + .13) - .25 * abs(p.x))) / .02))))
    E = vop_oeuf((0, .085, .225), (.222, .255, .195)); vop_trait(c, E, [(0, -.10, .42), (0, .06, .45), (0, .22, .40), (0, .33, .30)], [.006, .011, .011, .005], '#0f5f64')
    for x in (-1, 1):
        for a, b in ((-.02, .20), (.10, .29)): vop_trait(c, E, [(x * .03, a, .45), (x * .11, a + .08, .42), (x * .19, b + .02, .32)], [.004, .008, .003], '#8cebc4', n=5)
        c.tube([(x * .165, .00, .11), (x * .215, .10, .23), (x * .222, .19, .345)], [(.040, .055), (.036, .052), .024], VERT, bas=VERTB, n=10, sub=3); c.tube([(x * .222, .19, .345), (x * .222, .235, .19), (x * .215, .255, .03)], [.024, .018, .018], '#4fb878', n=7, sub=2); c.tube([(x * .215, .25, .024), (x * .218, .15, .022)], [.022, .026], '#ffcf5a', n=7, sub=1)
        c.tube([(x * .10, -.13, .12), (x * .145, -.185, .085), (x * .135, -.215, .03)], [.024, .021, .021], '#4fb878', n=7, sub=2); c.boule((x * .135, -.235, .024), (.034, .045, .024), '#ffcf5a', sub=2)
    t = P('tete', *PV); K = vop_union([vop_oeuf((0, -.135, .372), (.178, .140, .130))] + [vop_oeuf((x * .095, -.185, .325), (.085, .080, .066)) for x in (-1, 1)], .06); vop_sculpte(t, K, (-.24, -.33, .20), (.24, .06, .54), .034, VERT, bas='#8fdc80')
    for x in (-1, 1): deo_arc(t, K, x * .085, .392, .045, -.045, .0115); deo_joue(t, K, x * .140, .328, .036, '#ff9fb4')
    p, n = deo_face(K, 0, .312); t.boule(p, (.036, .020, .040), '#7c2230', sub=3); t.boule(p + V((0, -.010, -.018)), (.024, .014, .016), '#ff7f98', sub=2)
    h = P('cache', *PV); Q = vop_oeuf((0, -.075, .285), (.165, .130, .118)); vop_sculpte(h, Q, (-.21, -.25, .14), (.21, .09, .44), .042, '#2f8a72', bas='#14505a')   # l'ombre de la capuche
    deo_oeil(h, Q, .028, .292, .076, reg=(-.24, .18), sub=2); h.tube([(-.050, -.208, .400), (.015, -.215, .393), (.090, -.185, .358)], [.008, .013, .007], '#0f3f4a', n=6, sub=2)
    h.tube([(C(t) * .158, -.170 + .040 * C(t) ** 2 + .035 * S(t), .290 + S(t) * .122) for t in (i * .3927 for i in range(17))], [(.030, .026)] * 17, CAPE, bas='#a8f5cf', n=8, sub=1, haut=(0, 1, 0))   # le bord de la cape serre autour de l'oeil
    for x in (-1, 0, 1): h.boule((x * .075, -.205 + abs(x) * .015, .175), (.045, .024, .034), '#a8f5cf', sub=1)
    a = P('antennes', *PV)
    for x in (-1, 1): deo_ressort(a, (x * .05, -.12, .33), (x * .135, -.14, .80), .024, .0105); a.boule((x * .138, -.14, .816), .034, '#ffcf5a', sub=3)
    v = P('flammev'); vop_sculpte(v, vop_moins(vop_oeuf((0, -.02, .150), (.196, .222, .122)), lambda q: q.z - .035, .02), (-.24, -.29, 0), (.24, .26, .32), .044, '#4fe6d6', bas='#12a8a8'); return [c, t, h, a, v]
def deo_champ_os(y=1.52, w=.232): # la forme du grand os, dessus plat a 0.40
    return deo_coupe(vop_union([vop_boite((0, 0, .2), (.205, y + .05, .27), .19)] + [(vop_oeuf((x * w, g * y, .2), (.222, .285, .265)), .16) for x in (-1, 1) for g in (-1, 1)], .1), 0, .40, .05)
@modele
def os(): # le grand os-relais, couche dans le sens Y ; flammeb : le chant qui le parcourt
    F = deo_champ_os(); b = P('os'); vop_sculpte(b, F, (-.55, -1.95, -.12), (.55, 1.95, .52), .082, DE_OS, bas=DE_OSB)
    f = P('flammeb'); H = lambda pts, w: vop_ruban(f, F, pts, w, .011, DEO_TURQ, sub=2)
    H([(0, y, .5) for y in (-1.34, -.9, -.45, 0, .45, .9, 1.34)], [.06, .085, .10, .11, .10, .085, .06])
    for x in (-1, 1):
        H([(x * .5, y, .19 + .035 * S(y * 5.7)) for y in [-1.1 + i * .22 for i in range(11)]], [.012] + [.055] * 9 + [.012])
        for g in (-1, 1):
            H([(x * .232 - x * C(a) * q, g * 1.56 - g * S(a) * q, .5) for a, q in ((.9 - k * .5236, .150 - k * .0062) for k in range(19))], [.032] * 17 + [.026, .010])   # une crosse sur chaque boule
            H([(x * .02, g * 1.30, .5), (x * .10, g * 1.40, .5), (x * .145, g * 1.47, .5)], [.05, .04, .03])
            H([(x * .30, g * 1.32, .2), (x * .5, g * 1.50, .22), (x * .47, g * 1.72, .22), (x * .25, g * 1.9, .22), (0, g * 1.75, .2)], [.01, .045, .05, .045, .012])
        for y in (-1.0, -.6, -.2, .2, .6, 1.0): p, n = vop_colle(F, (x * .165, y, .41)); f.boule(p, (.034, .034, .014), '#7ff5e2', rot=vop_vers(n), sub=2)
    return [b, f]
def deo_spire(s, tours, q, R0, r0, D, a0, bouche, cols, n=20, m=20, mat=None, fond=1.3, creux=.82, ap=1.0): # coquille en spirale ; bouche : anneaux (centre, x, z, rx, rz) du bord vers l'ouverture
    R, K = [], []; T = int(tours * m)
    def an(u, f): k = q ** (u / 6.2832); a = a0 + u; e = V((C(a), S(a), 0)); c = e * R0 * k + V((0, 0, D * (1 - k))); return [c + e * C(t) * r0 * k * f + V((0, 0, 1)) * S(t) * r0 * k * f * ap for t in (j * 6.2832 / n for j in range(n))]
    for i in range(T, -1, -1): u = i / m * 6.2832; R.append(an(u, 1)); K.append(('d', u))
    for c, x, z, rx, rz in bouche: R.append([V(c) + V(x) * C(t) * rx + V(z) * S(t) * rz for t in (j * 6.2832 / n for j in range(n))]); K.append(('l', 0))
    for c, x, z, rx, rz in bouche[::-1]: R.append([V(c) + V(x) * C(t) * rx * creux + V(z) * S(t) * rz * creux for t in (j * 6.2832 / n for j in range(n))]); K.append(('i', 0))
    for i in range(1, 6): u = i / 5 * fond; R.append(an(u, creux * (1 - .05 * i))); K.append(('i', u / fond))
    return deo_peau(s, R, None, peint=lambda i, j: cols(K[i][0], K[i][1], (j % n) * 6.2832 / n), mat=mat)
DEO_NACRE = ('#ffb7c8', '#ffd9b8', '#e3c0f2', '#ffe9dc')
def deo_nacre(z, u, t): # nacre rose, peche et lilas ; la couture de la spirale est plus foncee
    if z == 'i': return mix(lin('#ffc2cf'), lin('#7c3f6a'), .25 + .75 * u)
    if z == 'l': return '#fff1e2'
    c = mix(lin(DEO_NACRE[0]), lin(DEO_NACRE[1]), .5 + .5 * S(u * 3)); c = mix(c, lin(DEO_NACRE[2]), max(0, -S(t)) * .8); c = mix(c, lin('#fff4e8'), max(0, S(t + .5)) ** 3 * .55); c = mix(c, lin('#e07aa8'), max(0, 1 - abs(t - 1.25) / .42) * .9); return mix(c, lin('#a05a9c'), max(0, min(1, (-C(t) - .15) / .4)) * (S(t) > -.3))   # un ruban rose suit la spirale, un creux lilas la separe
@modele
def coquille(): # la coquille-berceau : creuse, on s'y roule en boule ; rayon 0.65, 1.0 de haut
    M0 = Matrix.Translation((-.02, .10, .40)) @ Matrix.Rotation(-.42, 4, 'X') @ Matrix.Rotation(.30, 4, 'Y'); X, Z = (1, 0, 0), (0, 0, 1)
    b = P('coquille'); q, R0, r0 = .56, .235, .365
    deo_spire(b, 3.2, q, R0, r0, .80, 0, [((R0 - .015, -.12, 0), X, Z, .375, .37), ((R0 - .05, -.25, 0), X, Z, .40, .385), ((R0 - .06, -.32, 0), X, Z, .425, .405), ((R0 - .06, -.35, 0), X, Z, .40, .385)], deo_nacre, n=22, m=22, mat=M0)
    n = P('nez'); a = P('antennes'); O = V((.20, -.30, .36)); PEAU, POIL = '#f3a878', '#6b2f2a'   # Ougo en boule : le nez, deux yeux qui epient, ses orteils
    n.boule(O + V((0, .13, .02)), (.30, .14, .27), PEAU, sub=3); n.boule(O + V((0, .10, .21)), (.27, .14, .10), POIL, sub=3, bruit=.03, freq=7)
    for x in (-.16, -.05, .06, .17): n.tube([O + V((x, .02, .23)), O + V((x * 1.1 + .02, -.05, .17)), O + V((x * 1.15 + .03, -.055, .11))], [.055, .04, .01], POIL, n=6, sub=2)
    FN = vop_oeuf(O + V((0, .13, .02)), (.30, .14, .27))
    for x in (-1, 1): deo_oeil(n, FN, O.x + x * .115, O.z + .055, .066, reg=(.12, .10)); n.boule(O + V((x * .20, -.005, -.04)), (.05, .02, .035), '#ff8f7a', sub=2)
    n.boule(O + V((0, -.075, -.03)), (.095, .095, .082), '#e98a63', sub=3)
    for x in (-1, 1):
        n.boule(O + V((x * .13, -.03, -.225)), (.095, .11, .07), PEAU, sub=3)
        for q in (-1, 0, 1): n.boule(O + V((x * .13 + q * .055, -.125 + abs(q) * .015, -.215)), (.034, .034, .036), PEAU, sub=2)
    G = Matrix.Translation((-.01, -.145, 0)) @ Matrix.Diagonal((1.22, 1.22, .955, 1)); deo_pose(b, 0, G); deo_pose(n, 0, G)
    for x in (-1, 1): deo_ressort(a, (x * .06 + .09, -.02, .80), (x * .15 + .09, -.05, 1.30), .028, .012); a.boule((x * .152 + .09, -.05, 1.312), .038, '#ffcf5a', sub=3)
    return [b, n, a]

# ---- l'echine, les bouts d'os et les portes
def deo_coussin_os(s, R, col): return deo_peau(s, R, col)
@modele
def vertebre(): # une vertebre de l'echine, a demi enfouie, repetee tous les 0.80 m dans le sens Y
    b = P('vertebre'); n = 14
    g = lambda y, w, h: [(C(a) * w, y, -.06 + max(S(a), -.35) * (h + .06)) for a in (j * 6.2832 / n for j in range(n))]
    Y = ((-.39, .19, .20), (-.36, .235, .25), (-.24, .25, .275), (-.10, .285, .325), (0, .30, .35), (.10, .285, .325), (.24, .25, .275), (.36, .235, .25), (.39, .19, .20)); deo_peau(b, [g(*q) for q in Y], [DE_CREUX, DE_OSB] + [DE_OS] * 5 + [DE_OSB, DE_CREUX])
    for x in (-1, 1): b.boule((x * .29, 0, .06), (.115, .17, .15), DE_OS, bas=DE_OSB, sub=2)
    f = P('flammev'); L = [(C(a) * .312, S(a) * .418 - .06) for a in (.10 + i * .2940 for i in range(11))]   # moelle : un anneau et le trait du dessus
    deo_peau(f, [[(x * k, y, (z + .06) * k - .06) for y, k in ((-.075, .92), (-.05, 1.0), (.05, 1.0), (.075, .92), (0, .85))] for x, z in L], [DE_CHANT] * 11)
    h = lambda y: next(p[2] + (q[2] - p[2]) * (y - p[0]) / (q[0] - p[0]) for p, q in zip(Y, Y[1:]) if y <= q[0]); T = (-.385, -.35, -.24, -.10, 0, .10, .24, .35, .385); deo_peau(f, [[(x, y, h(y) + e) for x, e in ((-.075, -.035), (-.045, .008), (0, .012), (.045, .008), (.075, -.035))] for y in T], ['#7ff5e2'] * 9); return [b, f]
@modele
def boutos(): # bout d'os blanc : un gros coeur poli, la pointe vers +Y ; la porte ou l'echine ecoute par la
    F = deo_coupe(vop_union([vop_tige((x * .225, -.13, .19), (0, .30, .10), .235, .13) for x in (-1, 1)] + [vop_oeuf((x * .215, -.13, .21), (.245, .225, .24)) for x in (-1, 1)], .05), -.05, None, .03); b = P('bout'); vop_sculpte(b, F, (-.58, -.46, -.12), (.58, .58, .55), .052, '#fffaf0', bas=DE_OSB)
    f = P('flammeb'); vop_ruban(f, F, [(x * .6, y - .06, .10) for x, y in [(C(a) * (1 - .15 * S(a)), S(a)) for a in (i * .3142 for i in range(21))]], [.045] * 21, .014, DEO_TURQ, sub=3)   # la couronne : un tour et des pointes perlees
    for x in (-1, 1): deo_arc(b, F, x * .215, .315, .062, .055, .015); deo_joue(b, F, x * .325, .225, .040)   # il dort, un oeil sur chaque boule
    deo_arc(b, F, 0, .255, .055, .045, .013)
    for i in range(10):
        a = i * .6283 + .314; x, y = C(a) * .6, S(a) * .75 - .06
        if S(a) < -.5: continue
        L = [vop_colle(F, (x * k, y * k, z)) for k, z in ((1, .12), (.95, .20), (.86, .29))]; f.tube([q + n * .004 for q, n in L], [(.050, .012), (.030, .012), (.012, .010)], '#25cfc4', bas='#0fa5a5', n=6, sub=1, haut=L[1][1]); q, n = vop_colle(F, (x * .76, y * .76, .37)); f.boule(q, (.026, .026, .014), '#7ff5e2', rot=vop_vers(n), sub=2)
    return [b, f]
def deo_cote(s, pts, rs, tete=None, n=10, sub=4, col=DE_OS, bas=DE_OSB, haut=(0, 1, 0)): # une cote : tuyau courbe, bout en boule
    s.tube(pts, rs, col, bas=bas, n=n, sub=sub, haut=haut)
    if tete: s.boule(pts[-1], tete, col, bas=bas, sub=2)
@modele
def portecotes(): # porte de cotes croisees, 4.2 x 5.2 m ; chaque battant tourne sur son montant ; le petit crane fait le noeud
    L = []
    for n, x in (('G', 1), ('D', -1)):
        b = P('cote' + n, x * 2.1, 0, 0); y = x * -.13
        b.tube([(x * 1.88, y, -.1), (x * 1.96, y, 1.0), (x * 1.98, y, 2.4), (x * 1.90, y, 3.8), (x * 1.70, y, 4.75)], [.23, .19, .18, .18, .17], DE_OS, bas=DE_OSB, n=12, sub=4, haut=(0, 1, 0)); b.boule((x * 1.60, y, 4.92), (.27, .20, .25), DE_OS, bas=DE_OSB, sub=3); b.boule((x * 1.88, y, .02), (.32, .28, .22), DE_OS, bas=DE_OSB, sub=3)
        for i, (z, l) in enumerate(((.55, .95), (1.45, 1.0), (2.35, .95), (3.25, .85), (4.10, .62))):
            b.boule((x * 1.93, y, z), (.27, .22, .25), DE_OS, bas=DE_OSB, sub=3)
            deo_cote(b, [(x * 1.90, y, z), (x * 1.25, y * 1.15, z - .10), (x * .45, y * 1.25, z + .10), (x * (-l * .55), y * 1.15, z + .46), (x * -l, y * .9, z + .92)], [.15, .165, .165, .14, .085], (.13, .13, .13), n=10)
            for q in (.70, .92): p = V((x * (1.9 - q * .95), y * 1.18, z - .10 + .05 * q)); b.tube([p + V((0, C(a) * .172, S(a) * .176)) for a in (k * .6283 for k in range(11))], [.022] * 11, DE_ROCHE, n=5, sub=1)   # deux anneaux d'ocre
        L.append(b)
    k = P('noeud', 0, 0, 2.6); F = vop_union([vop_oeuf((0, -.28, 2.72), (.40, .27, .34)), vop_oeuf((0, -.34, 2.45), (.25, .22, .19))] + [vop_oeuf((x * .27, -.32, 2.55), (.17, .17, .14)) for x in (-1, 1)], .12); vop_sculpte(k, F, (-.55, -.70, 2.15), (.55, .10, 3.2), .055, '#fffaf0', bas=DE_OSB)
    for x in (-1, 1): deo_arc(k, F, x * .17, 2.70, .085, .08, .021); deo_joue(k, F, x * .29, 2.555, .065); p, n = deo_face(F, x * .045, 2.60); k.boule(p, (.020, .014, .028), DE_CREUX, sub=2); k.boule((x * .19, -.24, 3.03), (.12, .11, .13), DE_OS, sub=2)
    deo_arc(k, F, 0, 2.43, .10, .07, .016); p, n = deo_face(F, .05, 2.385); k.bloc(p + V((0, -.004, .004)), (.055, .035, .055), '#ffffff', biseau=.015); return L + [k]
@modele
def cotebasse(): # barriere de cotes basses : le dessous est net et plat a z = 1.20, on y passe couche dans une coquille
    b = P('cotes'); F = deo_coupe(vop_union([vop_tige((-2.35, 0, 1.40), (2.35, 0, 1.40), .245, .245)] + [(vop_oeuf((x * 2.42, y * .10, 1.43), (.26, .22, .29)), .1) for x in (-1, 1) for y in (-1, 1)], .1), 1.20, None, .02); vop_sculpte(b, F, (-2.85, -.42, 1.02), (2.85, .42, 1.85), .11, DE_OS, bas=DE_OSB)
    for i in range(13): # dents d'ocre peintes : elles disent « baisse-toi »
        x = (i - 6) * .36; P0 = [(x - .13, 1.235), (x, 1.44), (x + .13, 1.235)]
        for y in (-9, 9): Q = [deo_face(F, u, z, y)[0] for u, z in P0] if y < 0 else [V((p.x, -p.y, p.z)) for p in (deo_face(F, u, z)[0] for u, z in P0)]; b.tube(Q, [.022, .034, .022], DE_ROCHE, n=6, sub=1, haut=(0, 1, 0))
    for i in range(7):
        x = (i - 3) * .76; h = 4.38 - abs(i - 3) * .22; g = 1 if i % 2 else -1; Z = lambda t: 1.55 + (h - 1.55) * t
        b.boule((x, 0, 1.60), (.27, .25, .19), DE_OS, bas=DE_OSB, sub=3); deo_cote(b, [(x, 0, 1.55), (x * 1.06, g * .09, Z(.3)), (x * 1.05, g * .09, Z(.62)), (x * .93, 0, Z(.88)), (x * .80, -.10, Z(1))], [.165, .15, .135, .11, .075], (.125, .125, .125), n=9)
    return [b]
@modele
def grilleos(): # grille de barreaux d'os, 2 m qui se repetent bord a bord
    b = P('grille')
    for i in range(4):
        x = -.75 + i * .5; h = 4.78 + .1 * (i % 2); b.tour((x, 0, -.3), [(.20, 0), (.15, .75), (.125, 2.2), (.13, 3.6), (.16, h - .05), (.10, h + .10)], DE_OS, bas=DE_OSB, n=8)
        for g in (-1, 1): b.boule((x + g * .085, 0, h - .08), (.115, .15, .17), '#fffaf0', sub=2)
    for z, y in ((.95, .22), (2.55, -.22), (4.15, .22)):
        for g in (-1, 1): deo_peau(b, [[(x, g * .22 + C(a) * .135 * k, z + S(a) * .135 * k + .02 * S(x * 6.2832)) for a in (j * 1.0472 for j in range(6))] for x, k in ((-1, 1), (-.75, .8), (-.5, 1), (-.25, .8), (0, 1), (.25, .8), (.5, 1), (.75, .8), (1, 1))], [DE_OSB, DE_CREUX, DE_OS, DE_CREUX, DE_OS, DE_CREUX, DE_OS, DE_CREUX, DE_OSB])
    return [b]

# ---- la Grande Voix
@modele
def grandevoix(): # conque-trompe de 3.2 m, le visage endormi au-dessus du pavillon ; pavillon : blanc, colore par le jeu
    q, R0, r0, D, Z0, Y0, T = .58, .36, .82, 2.62, .88, .26, 3.6; X, Z = (1, 0, 0), (0, 0, 1); M0 = Matrix.Translation((0, Y0, Z0))
    def helice(p): # distance a la spirale, pour y poser le visage
        a = math.atan2(p.y - Y0, p.x); rho = math.hypot(p.x, p.y - Y0); d = 9
        for t in range(4):
            u = a + t * 6.2832
            if -.2 < u < T * 6.2832: k = q ** (u / 6.2832); d = min(d, math.hypot(rho - R0 * k, p.z - Z0 - D * (1 - k)) - r0 * k)
        return d
    def c(z, u, t):
        if z == 'i': return mix(lin('#8a5a80'), lin('#3f2348'), u)
        if z == 'l': return '#fffaf0'
        k = mix(lin('#fff6e0'), lin(DE_OSB), max(0, -S(t)) * .7); k = mix(k, lin('#f2a56a'), max(0, S(u * 7 + S(t * 2) * .5) - .35) * 1.3 * max(0, min(1, (S(t) + .55) * 1.6)) * (0 if 3.3 < u < 5.9 else 1)); return mix(k, lin(DE_CREUX), max(0, min(1, (-C(t) - .40) / .4)) * (S(t) > -.3) * .8)
    B = [((.34, -.22, -.02), X, Z, .80, .78), ((.28, -.48, -.06), X, Z, .76, .72), ((.18, -.74, -.11), X, Z, .76, .66), ((.09, -.98, -.13), X, Z, .84, .66), ((.03, -1.18, -.13), X, Z, .98, .68), ((.0, -1.30, -.13), X, Z, 1.12, .715), ((.0, -1.37, -.13), X, Z, 1.18, .735), ((.0, -1.42, -.13), X, Z, 1.16, .72)]
    b = P('conque'); deo_spire(b, T, q, R0, r0, D, 0, B, c, n=28, m=28, mat=M0, creux=.90); k = q ** T; e = 6.2832 * T; b.tour((C(e) * R0 * k * .5, Y0 + S(e) * R0 * k * .5, Z0 + D * (1 - k)), lisse([(.13, 0), (.10, .10), (.055, .22), (.01, .28)], 2), '#fff6e0', n=12)
    for x, y, r in ((-.70, .05, .34), (.78, .40, .34), (-.10, .74, .36)): b.boule((x, y, .10), (r, r, r * .55), DE_OS, bas=DE_OSB, sub=2)   # trois petits pieds ronds
    v = P('pavillon'); n = 72; an = lambda P0, g, w: [M0 @ (V(P0[0]) + V(X) * C(t) * P0[3] * (g + w * C(t * 12)) + V(Z) * S(t) * P0[4] * (g + w * C(t * 12))) for t in (j * 6.2832 / n for j in range(n))]
    A = [[v.bm.verts.new(p) for p in g] for g in [an(p, .885, 0) for p in B[:-1]] + [an(p, g, w) for p, g, w in zip(B[::-1][1:], (.875, .85, .83, .81, .80, .79, .79), (.0, .020, .034, .036, .030, .022, .012))]]   # une doublure ouverte des deux bouts
    for g, h in zip(A, A[1:] + A[:1]):
        for i in range(n): v.bm.faces.new((g[i], g[(i + 1) % n], h[(i + 1) % n], h[i]))
    v.fin([w for g in A for w in g], '#ffffff')
    pts = [] # la cannelure perlee monte avec la spirale, au-dessus du visage
    for i in range(80):
        u = .5 + i * .2244; k = q ** (u / 6.2832)
        if u > T * 6.2832 - .2: break
        pts.append((V((0, Y0, Z0 + D * (1 - k))) + V((C(u), S(u), 0)) * (R0 + r0 * C(.80)) * k + V((0, 0, r0 * S(.80) * k)), k))
    m = len(pts); v.tube([p for p, k in pts], [(.085 * k ** .7 * min(1, .3 + i / 4, .3 + (m - 1 - i) / 4)) for i, (p, k) in enumerate(pts)], '#ffffff', n=8, sub=1)
    for i in range(1, 60): # une couronne de cornes rondes, comme sur les gros coquillages
        u = 1.0 + i * .5236; k = q ** (u / 6.2832)
        if u > 15: break
        if 4.3 < u < 5.2: continue
        w = V((C(u), S(u), 0)); o = V((0, Y0, Z0 + D * (1 - k))) + w * (R0 + r0 * C(.62)) * k + V((0, 0, r0 * S(.62) * k)); l = .30 * k ** .8; b.tube([o - w * l * .4, o + w * l * .45 + V((0, 0, l * .28)), o + w * l * .85 + V((0, 0, l * .85))], [l * .50, l * .40, l * .16], '#fffaf0', bas=DE_OSB, n=7, sub=1)
    d, e = P('dort'), P('eveil'); zf = 1.86
    for x in (-1, 1):
        deo_arc(d, helice, x * .30, zf, .15, .13, .036); deo_joue(d, helice, x * .50, zf - .19, .105, sub=3); deo_joue(e, helice, x * .50, zf - .19, .105, sub=3)
        deo_oeil(e, helice, x * .29, zf + .02, .165, iris='#1fa8a8', reg=(0, .08))
    deo_arc(d, helice, 0, zf - .21, .06, .045, .018); p, n = deo_face(helice, 0, zf - .22); e.boule(p, (.085, .04, .095), '#7c2230', sub=3); e.boule(p + V((0, -.022, -.04)), (.058, .022, .038), '#ff7f98', sub=2)
    return [b, v, d, e]
# ---- la cascade et la colonne de sablier
def deo_crepes(s, x, y, rx, ry, L, n=22, cols=(DE_ROCHE, DE_SABLEB, '#e98a56', '#c9553f'), graine=1): # rocher en crepes empilees ; L = (hauteur du haut, largeur)
    q = random.Random(graine); R, K = [], []; z0 = L[0][0]; pa = [(q.uniform(0, 6), q.uniform(.03, .07)) for _ in L]
    for i, (z, w) in enumerate(L[1:], 1):
        c = lin(cols[i % len(cols)]); h = z - z0
        for f, g, m in ((.06, .90, .55), (.25, 1.0, .1), (.70, 1.0, 0), (.94, .90, -.25)): R.append([(x + C(a) * rx * w * g * (1 + pa[i][1] * S(a * 3 + pa[i][0])), y + S(a) * ry * w * g * (1 + pa[i][1] * C(a * 2 + pa[i][0])), z0 + h * f) for a in (j * 6.2832 / n for j in range(n))]); K.append(mix(c, lin(DE_ROCHEB), m) if m > 0 else mix(c, lin(DE_SABLE), -m))
        z0 = z
    return deo_peau(s, R, K)
@modele
def cascadesable(): # deux rochers et une machoire qui sourit ; ouverture de 6.4 x 8 m, vide
    b = P('cadre')
    for x in (-1, 1): deo_crepes(b, x * 4.86, .25, 1.50, 1.55, [(-.6, 1), (1.0, 1.02), (2.3, .94), (3.9, 1.0), (5.2, .92), (6.7, 1.0), (7.9, .95), (9.1, .90)], graine=5 + x); deo_crepes(b, x * 6.25, .9, 1.15, 1.25, [(-.6, 1), (.9, 1.05), (2.2, .95), (3.4, .98), (4.5, .75)][:5 if x > 0 else 4], n=16, graine=9 + x)
    F = vop_union([vop_tige((-2.6, -.15, 10.35), (2.6, -.15, 10.35), 1.15, 1.15), vop_oeuf((0, -.25, 10.75), (2.6, 1.35, 1.35))] + [(vop_oeuf((x * 4.0, -.15, 10.0), (1.45, 1.30, 1.30)), .8) for x in (-1, 1)], .7); vop_sculpte(b, deo_coupe(F, 8.95, None, .3), (-6, -2, 8.3), (6, 1.8, 12.7), .30, DE_OS, bas=DE_OSB)
    for i in range(9): x = (i - 4) * .74; h = .055 * (i - 4) ** 2 * .8; b.boule((x, -.45, 8.66 + h), (.37, .42, .60), '#fffdf6', bas='#ffe3b8', sub=3)   # les dents suivent le sourire
    b.tube([((i - 5) * .74, -1.02 + .010 * abs(i - 5) ** 2, 9.05 + .044 * (i - 5) ** 2) for i in range(11)], [.10] + [.20] * 9 + [.10], '#ff9f94', bas='#d9707c', n=8, sub=2)   # gencive
    for x in (-1, 1):
        deo_arc(b, F, x * 1.55, 10.75, .55, -.45, .105, n=7); deo_joue(b, F, x * 2.75, 10.15, .42, sub=3); p, n = deo_face(F, x * .32, 10.35); b.boule(p, (.13, .09, .17), DE_CREUX, sub=2); deo_arc(b, F, x * 4.25, 9.95, .10, .5, .07, DE_CREUX)
    for x, y, r in ((-5.6, -.9, .55), (5.7, -.8, .6), (-4.0, -1.3, .34), (4.1, -1.35, .30)): b.boule((x, y, r * .3), (r, r * .8, r * .6), DE_ROCHE, bas=DE_ROCHEB, sub=2, bruit=.08)
    return [b]
@modele
def colonnesable(): # colonne de sablier : dessus plat a z = 0, elle descend jusqu'a -8
    b = P('colonne'); q = random.Random(3); n = 28; R, K = [], []; z = -8.0; cols = ['#f7d28a', DE_SABLE, '#f7d28a', '#ff9f7a', '#f7d28a', '#7fdcd0', '#f7d28a', '#c9a0e8', '#f7d28a', '#ff9f7a', '#f7d28a', '#7fdcd0', '#f7d28a']; H = [.95, .42] * 5 + [.95, .42]; H[0] += 8.0 - sum(H)
    rg = lambda r, z: [(C(a) * r, S(a) * r, z) for a in (j * 6.2832 / n for j in range(n))]
    for i, h in enumerate(H): # une assise de pierre blonde, un lit de sable colore en creux
        c = lin(cols[i]); g = 1 if i % 2 == 0 else .93; bb = lin('#c98a54')
        for f, r, m in ((.04, .97, .7), (.18, 1.0, .12), (.82, 1.0, 0), (.96, .97, .25)) if g == 1 else ((.12, 1.0, .25), (.5, 1.02, 0), (.88, 1.0, .1)): R.append(rg(1.6 * g * r, z + h * f)); K.append(mix(c, bb, m))
        z += h
    R = R[:-3]; K = K[:-3]; R += [rg(1.56, -.30), rg(1.60, -.24), rg(1.60, -.06), rg(1.55, 0), rg(1.30, 0), rg(1.24, -.02), rg(1.12, -.02), rg(1.06, 0)]; K += [DE_CREUX, '#ffe6b0', '#ffe6b0', '#fff3d6', '#fff3d6', DE_SABLEB, DE_SABLEB, DE_SABLE]
    lit = {i for i in range(len(R)) if abs(R[i][0][0] - 1.6 * .93 * 1.02) < .01}   # dans les lits de sable, des grains de toutes les couleurs
    deo_peau(b, R, None, peint=lambda i, j: q.choice([K[i], K[i], '#fff3d6', DE_ROSE, DE_DORE, DE_CHANT]) if i in lit else K[i])
    return [b]

# ---- Tortillonne, le vieux serpent d'os
def deo_corps(s, pts, w, h, m, larg=None, n=18, creux=.04, plat=.35): # vertebres rondes a dos plat ; pts : ligne du DESSUS (x, z) ; m : nombre de vertebres ; rend de quoi poser des choses dessus
    P0 = [V((x, 0, z)) for x, z in pts]; L = [0]
    for a, b in zip(P0, P0[1:]): L.append(L[-1] + (b - a).length)
    def ligne(d):
        d = max(0, min(L[-1] - 1e-4, d)); i = next(i for i in range(len(L) - 1) if d <= L[i + 1]); t = (d - L[i]) / (L[i + 1] - L[i]); return P0[i].lerp(P0[i + 1], t)
    def cadre(d): e = L[-1] * .004 + .15; t = (ligne(d + e) - ligne(d - e)).normalized(); return ligne(d), t, V((-t.z, 0, t.x))
    def an(d, g, z):
        p, t, u = cadre(d); k = larg(d / L[-1]) if larg else 1; R = []
        for j in range(n):
            a = j * 6.2832 / n; c, q = C(a), S(a); y = (abs(c) ** (plat if q > 0 else .75)) * (1 if c > 0 else -1); v = (abs(q) ** (plat if q > 0 else .9)) * (1 if q > 0 else -1); R.append(p + V((0, y * w * g * k, 0)) + u * ((v - 1) * h * .5 * k - z))
        return R
    A, K = [], []; o, ob, cr = lin(DE_OS), lin(DE_OSB), lin(DE_CREUX); l = L[-1] / m
    for i in range(m):
        for f, g, z in ((0, .90, creux), (.13, .97, .01), (.5, 1.0, 0), (.87, .97, .01)): A.append(an((i + f) * l, g, z)); K.append(f == 0)
    A.append(an(L[-1], .90, creux)); K.append(True)
    def peint(i, j): v = S(min(j, n - 1) * 6.2832 / n); c = mix(ob, o, .5 + v * 1.2); return mix(c, cr, .75) if K[i] else c
    deo_peau(s, A, None, peint=peint); return ligne, cadre, l, L[-1]
def deo_rail(s, cadre, l, m, w, H=1.0, pas=1, sauf=lambda x: False): # petites cotes en rambarde
    for i in range(0, m, pas):
        p, t, u = cadre((i + .5) * l)
        if sauf(p.x): continue
        for y in (-1, 1): Y = V((0, y, 0)); s.tube([p + Y * (w - .12) - u * .32, p + Y * (w + .17) + u * .02 * H, p + Y * (w + .15) + V((0, 0, H * .62)) + t * .06, p + Y * (w - .02) + V((0, 0, H * .97)) + t * .14], [.15, .13, .11, .07], DE_OS, bas=DE_OSB, n=5, sub=1, haut=(t.x, t.y, t.z))
def deo_tete_serpent(s, mat, dodo=False, fiere=False): # grosse tete joviale, face vers -Y, 2 m de large ; la nuque est en (0, .8, .9)
    n0 = len(s.bm.verts); F = vop_union([vop_oeuf((0, -.55, .62), (.98, 1.0, .56)), vop_oeuf((0, .20, .98), (.90, .82, .74)), (vop_oeuf((0, -1.10, .72), (.66, .52, .40)), .3)] + [(vop_oeuf((x * .72, -.30, .62), (.42, .50, .40)), .25) for x in (-1, 1)], .35)
    vop_sculpte(s, F, (-1.4, -1.9, -.1), (1.4, 1.3, 2.0), .185, '#fff8e6', bas=DE_OSB)
    s.tube([deo_face(F, x, .40 + .20 * x * x)[0] for x in (-.92, -.7, -.45, -.2, 0, .2, .45, .7, .92)], [.03, .05, .055, .055, .055, .055, .055, .05, .03], DE_ENCRE, n=6, sub=2)   # grand sourire
    for x in (-1, 1):
        p, n = deo_face(F, x * .20, .86); s.boule(p, (.065, .05, .085), DE_CREUX, sub=2); deo_joue(s, F, x * .74, .66, .17, sub=2)
        if not dodo: p, n = deo_face(F, x * .28, .40 + .02); s.boule(p + V((0, .02, -.07)), (.085, .05, .11), '#ffffff', sub=2)
        if dodo: deo_arc(s, F, x * .44, 1.18, .24, .17, .05)
        else: deo_oeil(s, F, x * .40, 1.27, .29, iris='#ff9a3e', reg=(x * -.08, .14), sub=2, pup=3); s.tube([deo_face(F, x * a, b)[0] + V((0, -.10, .02)) for a, b in ((.14, 1.66), (.40, 1.74), (.66, 1.58))], [.05, .08, .04], DE_OSB, n=7, sub=2)
        for i in range(3): s.tube([(x * (.62 - .1 * i), .35 + i * .22, 1.32 + .06 * i), (x * (.95 - .12 * i), .62 + i * .25, 1.62 + .1 * i)], [.16, .05], [DE_VIOLET, DE_CHANT, DE_ROSE][i], n=7, sub=2)   # petite huppe d'epines molles
    if dodo: s.tube([(.10, -1.45, .40), (.16, -1.85, .28), (.18, -2.15, .13), (.30, -2.45, .12)], [(.17, .06), (.20, .05), (.21, .05), (.12, .04)], '#ff7f98', n=9, sub=3); s.tube([(.10, -1.60, .405), (.17, -1.95, .29), (.19, -2.2, .19)], [.02, .025, .01], '#d9486e', n=5, sub=2)
    deo_pose(s, n0, mat)
def deo_queue(s, x, y, a=0): # bout de queue a grelots qui sort du sable
    d = V((C(a), S(a), 0)); P0 = V((x, y, 0))
    for i, (u, z, r) in enumerate(((0, -.05, .46), (-.42, .22, .40), (-.75, .60, .33), (-.92, 1.02, .27), (-.90, 1.42, .21))): s.boule(P0 + d * u + V((0, 0, z)), (r, r, r * .82), DE_OS, bas=DE_OSB, rot=(0, -.5 * i * C(a), 0), sub=2)
    s.boule(P0 + d * -.80 + V((0, 0, 1.78)), (.24, .24, .27), DE_ROCHE, bas=DE_ROCHEB, sub=2)
@modele
def serpent_couche(): # elle dort, couchee dans le sable, le dos a 0.25
    b = P('serpent'); m = 20; _, cadre, l, _ = deo_corps(b, [(-13, -.25), (-11.5, .10), (-9.5, .24), (12.8, .24), (13.6, .10)], 1.6, 1.1, m, larg=lambda t: min(1, .45 + t * 4)); deo_rail(b, cadre, l, m, 1.55, .30, sauf=lambda x: x < -9.5 or x > 12.2)
    deo_tete_serpent(b, Matrix.Translation((13.75, 0, -.22)) @ Matrix.Rotation(1.5708 - .12, 4, 'Z') @ Matrix.Scale(1.0, 4), dodo=True); deo_queue(b, -12.4, 0); return [b]
@modele
def serpent_bosses(): # trois bosses rondes de 2 m
    b = P('serpent')
    for k, c in enumerate((-9, 1, 11)): _, cadre, l, _ = deo_corps(b, [(c + 3 * u, 2.0 - 2.0 * abs(u) ** 2.4) for u in (i / 7 for i in range(-8, 9))], 1.6, 1.5, 6); deo_rail(b, cadre, l, 6, 1.55, .55, sauf=lambda x: abs(x - c) > 2.7)
    b.tube([(13.5, .45, -.6), (14.0, .45, .1), (14.6, .45, .65), (15.0, .45, .9)], [.62, .58, .54, .52], DE_OS, bas=DE_OSB, n=12, sub=3, haut=(0, 1, 0)); deo_tete_serpent(b, Matrix.Translation((14.95, .45, .45)) @ Matrix.Rotation(1.05, 4, 'Z') @ Matrix.Scale(.85, 4)); deo_queue(b, -12.6, .4); return [b]
@modele
def serpent_dos(): # LE GRAND DOS : rampe droite, palier a 6.75, puis 13.5 en x = 16 ; flammed : ses vertebres dorees
    b = P('serpent'); f = P('flammed'); m = 25; ligne, cadre, l, lt = deo_corps(b, [(-13.5, -.25), (-13, 0), (.5, 6.75), (2.5, 6.75), (16, 13.5)], 1.62, 1.15, m)
    deo_rail(b, cadre, l, m, 1.58, .95)
    for i in range(1, m): # un petit os dore en travers de chaque vertebre
        p, t, u = cadre((i + .5) * l); p = ligne((i + .5) * l); g = lambda r, h: [p + t * x * r + V((0, y, 0)) + u * (h - .011 * abs(y)) for x, y in ((.15, 0), (.17, .55), (.33, .78), (.27, 1.02), (0, .90), (-.27, 1.02), (-.33, .78), (-.17, .55), (-.15, 0), (-.17, -.55), (-.33, -.78), (-.27, -1.02), (0, -.90), (.27, -1.02), (.33, -.78), (.17, -.55))]
        if abs(p.x - .5) < .45 or abs(p.x - 2.5) < .45: continue
        deo_peau(f, [g(1.0, -.05), g(1.0, .013)], ['#e8761a', '#ffa22a'])
    for x, y in ((-7.2, 1.55), (-3.4, 1.7), (.4, 1.85), (4.4, 1.95), (8.2, 2.05), (12.0, 2.15)): # cotes-piliers, comme une grande cage
        d = next(q * .1 for q in range(400) if ligne(q * .1).x >= x); p, t, u = cadre(d); q = p - u * .75; h = q.z
        for g in (-1, 1): b.tube([q + V((0, g * .8, .1)), (x + h * .07, g * (y + .10 + h * .03), h * .84), (x + h * .13, g * (y + .20 + h * .10), h * .52), (x + h * .07, g * (y + .05 + h * .07), h * .18), (x - h * .06, g * (y - .35), -.4)], [.30, .27, .24, .22, .30], DE_OS, bas=DE_OSB, n=7, sub=3, haut=(1, 0, 0)); b.boule((x - h * .045, g * (y - .28), 0), (.46, .42, .22), DE_OS, bas=DE_OSB, sub=2)
    N = [(11.2, 1.0, 10.55), (12.4, 2.2, 10.9), (13.6, 2.95, 11.9), (14.3, 3.05, 13.2), (14.35, 2.95, 14.3)]   # le cou part sur le cote et se dresse
    A = vop_courbe(N, [.62, .62, .58, .55, .55], 6); b.tube([p for p, w in A], [w * (.80 if i % 3 == 0 else 1) for i, (p, w) in enumerate(A)], DE_OS, bas=DE_OSB, n=12, sub=1)
    deo_tete_serpent(b, Matrix.Translation((13.9, 2.86, 14.0)) @ Matrix.Rotation(-1.5708 + .30, 4, 'Z') @ Matrix.Rotation(.10, 4, 'X') @ Matrix.Scale(.98, 4), fiere=True); deo_queue(b, -12.0, 2.5, .3); return [b, f]

# ---- les petites choses du pays
@modele
def drapeau(): # petit drapeau de peau rouge a tete d'os
    b = P('drapeau'); b.tube([(0, 0, -.12), (.01, 0, .6), (0, 0, 1.12)], [.034, .030, .028], '#a5643c', bas='#6e3a34', n=8, sub=2, haut=(0, 1, 0))
    for x in (-1, 1): b.boule((x * .042, 0, 1.16), .055, DE_OS, sub=2)
    n = 9; f = lambda i, h: V((.02 + i * .066, .035 * S(i * .9), .93 - .014 * i + (h - .5) * -.46 * (1 - .05 * i)))
    deo_peau(b, [[f(i, 0) + V((0, -.012, 0)), f(i, .5) + V((0, -.018, 0)), f(i, 1) + V((0, -.012, .03 * S(i * 2.2))), f(i, 1) + V((0, .012, .03 * S(i * 2.2))), f(i, .5) + V((0, .018, 0)), f(i, 0) + V((0, .012, 0))] for i in range(n)], ['#ff5a44', '#ff5a44', '#f04a3c', '#ff5a44', '#ff6a4c', '#ff5a44', '#f04a3c', '#e2433c', '#d93a3a'])
    for g in (-1, 1): # la tete d'os peinte des deux cotes
        def o(x, z, e=.012): i = (x - .02) / .066; return (x, .035 * S(i * .9) + g * (.018 + e), .93 - .014 * i + z)
        for x, z, r, h in ((.29, .025, .115, .095), (.29, -.075, .070, .050)): deo_peau(b, [[o(x + C(a) * r * k, z + S(a) * h * k, e) for a in (j * .3927 for j in range(16))] for k, e in ((1, -.02), (1, .004), (.8, .010))], ['#fffaf0'] * 3)
        for x in (-1, 1):
            b.tube([o(.29 + x * .048 + u * .030, .030 - .030 * u * u, .012) for u in (-1, 0, 1)], [.008, .011, .008], DE_ENCRE, n=5, sub=2); b.boule(o(.29 + x * .082, -.028, .011), (.020, .005, .015), DEO_JOUE, sub=2)
            for z in (-.13, .13): b.boule(o(.29 + x * .17, z, .008), (.017, .006, .017), DE_DORE, sub=2)
        b.tube([o(.258, -.068, .012), o(.29, -.082, .012), o(.322, -.068, .012)], [.007] * 3, DE_ENCRE, n=5, sub=1)
    for z in (1.02, .74): b.tube([(C(a) * .034, S(a) * .034, z) for a in (k * .8976 for k in range(8))], [.014] * 8, DE_OS, n=5, sub=1)
    return [b]
@modele
def calebasse(): # calebasse qui flotte, penchee
    b = P('calebasse'); M0 = Matrix.Translation((-.06, 0, .165)) @ Matrix.Rotation(.18, 4, 'X') @ Matrix.Rotation(.62, 4, 'Y'); F = vop_union([vop_oeuf((0, 0, 0), (.180, .180, .165)), vop_oeuf((0, 0, .215), (.092, .092, .085))], .09); vop_sculpte(b, F, (-.24, -.24, -.24), (.24, .24, .36), .036, '#ffb43e', bas='#e8783a')
    rond = lambda z, n=16: [(C(a) * .3, S(a) * .3, z) for a in (i * 6.2832 / n for i in range(n + 1))]; vop_ruban(b, F, rond(.03), [.030] * 17, .007, ('#8a2f4a', '#c9443f', '#e8604a'), sub=2); vop_ruban(b, F, rond(.215), [.014] * 17, .006, ('#8a2f4a', '#c9443f', '#e8604a'), sub=2)
    for i in range(9): a = i * .6981; p, n = vop_colle(F, (C(a) * .3, S(a) * .3, .105)); b.boule(p, (.020, .020, .008), DE_OS, rot=vop_vers(n), sub=2)
    b.tube([(0, 0, .285), (.005, .0, .335)], [.040, .034], '#b0703a', n=9, sub=1); b.tube([(0, 0, .33), (.012, 0, .37), (.045, -.01, .395)], [.020, .017, .012], '#6fae4a', n=7, sub=2)
    b.tube([(C(a) * .062, S(a) * .062, .130 + .004 * S(a * 3)) for a in (i * .5236 for i in range(13))], [.016] * 13, DE_OS, n=6, sub=1); b.tube([(.06, -.03, .13), (.15, -.09, .09), (.185, -.08, -.01), (.175, -.06, -.07)], [.012, .012, .012, .016], DE_OS, n=6, sub=3)
    deo_pose(b, 0, M0); return [b]
@modele
def sandale(): # vieille sandale de fibres, 2.4 m ; la pointe vers -Y
    b = P('sandale'); c = lambda t: (.42 + .15 * S(t * 3.1416) ** .8 + .10 * (1 - t)) * (min(1, t / .16, (1 - t) / .13) ** .5); X = lambda t: .07 * S(t * 3.6 - .6)   # t : 0 a la pointe, 1 au talon
    def semelle(z0, z1, k, cols, m=17): deo_peau(b, [[(X(t) + u * c(t) * k, -1.2 + 2.4 * t, z + .10 * max(0, 1 - t * 4) ** 2) for u, z in ((-1, z0 + .03), (-.9, z0), (0, z0 - .0), (.9, z0), (1, z0 + .03), (1, z1 - .03), (.9, z1), (0, z1 - .02), (-.9, z1), (-1, z1 - .03))] for t in (.004 + .992 * i / (m - 1) for i in range(m))], cols)
    semelle(0, .12, 1, ['#a5643c', '#8a4a3c'] * 9); semelle(.12, .22, .94, ['#e8b064', '#c98a4a'] * 9)
    b.tube([(X(t) + C(a) * 0 + g * c(t) * .97, -1.2 + 2.4 * t, .17 + .10 * max(0, 1 - t * 4) ** 2) for t, g in [(i / 14 * .98 + .01, -1) for i in range(15)] + [(.99 - i / 14 * .98, 1) for i in range(15)] for a in (0,)], [.055] * 30, '#ffd98a', bas='#c98a4a', n=6, sub=1)   # tresse du bord
    b.tube([(-.60, -.10, .16), (-.52, -.32, .50), (0, -.52, .72), (.52, -.32, .50), (.62, -.10, .16)], [(.10, .05), (.15, .05), (.17, .055), (.15, .05), (.10, .05)], DE_ROCHE, bas=DE_ROCHEB, n=10, haut=(0, 1, .3)); b.tube([(0, -.82, .20), (.01, -.76, .48), (0, -.55, .72)], [.05, .06, .07], DE_ROCHE, bas=DE_ROCHEB, n=8)
    b.tube([(-.48, .55, .16), (-.50, .72, .52), (-.25, 1.02, .68), (.25, 1.05, .68), (.46, .74, .50), (.44, .55, .16)], [(.07, .045)] * 6, DE_ROCHE, bas=DE_ROCHEB, n=8, haut=(0, 0, 1)); deo_osselet(b, (-.17, -.58, .81), (.17, -.58, .81), .05, .11, d=(0, .3, 1))
    b.bloc((.05, .30, .245), (.44, .44, .06), DE_CHANT, bas='#22a0a0', rot=(0, 0, .3), biseau=.028)   # une piece cousue
    for u, w in ((-.21, 0), (.21, 0), (0, -.21), (0, .21)): p = Matrix.Rotation(.3, 3, 'Z') @ V((u, w, 0)); d = Matrix.Rotation(.3, 3, 'Z') @ V((.06 * (u != 0), .06 * (u == 0), 0)); b.tube([V((.05, .30, .276)) + p - d, V((.05, .30, .276)) + p + d], [.022, .022], DE_OS, n=5, sub=1)
    for i in range(7): t = .12 + i * .12; b.tube([(X(t) - c(t) * .80, -1.2 + 2.4 * t, .205 + .1 * max(0, 1 - t * 4) ** 2), (X(t), -1.2 + 2.4 * t + .05, .205 + .1 * max(0, 1 - t * 4) ** 2), (X(t) + c(t) * .80, -1.2 + 2.4 * t, .205 + .1 * max(0, 1 - t * 4) ** 2)], [(.035, .02)] * 3, '#a5643c', n=5, sub=2)
    return [b]
@modele
def dentlait(): # la dent de lait, grosse comme une hutte, avec un petit sourire
    F = vop_union([vop_oeuf((0, 0, 1.50), (.90, .78, .66))] + [vop_oeuf((x * .42, y * .20, 1.86), (.46, .50, .42)) for x in (-1, 1) for y in (-1, 1)] + [vop_tige((x * .42, 0, 1.2), (x * .60, 0, .05), .42, .20) for x in (-1, 1)], .25); b = P('dent'); vop_sculpte(b, F, (-1.15, -1.0, -.3), (1.15, 1.0, 2.55), .11, '#fffdf8', bas='#ffdcb0')
    for x in (-1, 1): deo_oeil(b, F, x * .32, 1.66, .175, iris='#7a4a9c', reg=(-x * .06, .04)); deo_joue(b, F, x * .56, 1.34, .13, sub=3)
    deo_arc(b, F, 0, 1.40, .17, .12, .032); return [b]
@modele
def dentgeante(): # la grosse molaire du geant, 4.4 x 4 m
    F = vop_union([vop_oeuf((0, 0, 2.45), (2.12, 1.55, 1.15))] + [vop_oeuf((x * 1.12, y * .70, 3.08), (.98, .85, .85)) for x in (-1, 1) for y in (-1, 1)] + [vop_tige((x * 1.2, y * .5, 2.0), (x * 1.55, y * .75, .0), .80, .42) for x in (-1, 1) for y in (-1, 1)], .45); b = P('dent')
    vop_sculpte(b, F, (-2.6, -2, -.6), (2.6, 2, 4.4), .24, '#fff8e8', bas='#e8bd8a', peint=lambda p, n: ('#d99a78', max(0, min(1, (.55 - math.hypot(p.x / 1.3, p.y / .8)) / .3))) if p.z > 2.9 else (('#ffb46a', max(0, min(1, (1.1 - p.z) / .5)) * .5) if p.z < 1.1 else None))
    for x in (-1, 1): deo_arc(b, F, x * .72, 2.72, .32, .24, .075); deo_joue(b, F, x * 1.25, 2.25, .27, sub=3)
    deo_arc(b, F, .0, 2.12, .30, .22, .06); vop_trait(b, F, [(1.55, -1.3, 3.6), (1.42, -1.4, 3.25), (1.62, -1.4, 3.0), (1.50, -1.4, 2.75)], [.05, .045, .04, .012], DE_CREUX)
    q = random.Random(4)
    for i in range(9): a = i * .7; p, n = vop_colle(F, (-1.25 + C(a) * q.uniform(.1, .5), -.2 + S(a) * q.uniform(.1, .5), 4.2)); b.tube([p, p + V((C(a) * .12, S(a) * .12, .28)), p + V((C(a) * .30, S(a) * .30, .42))], [.06, .05, .01], ['#7fdc8a', '#3fb89a', DE_CHANT][i % 3], n=5, sub=2)   # une touffe d'herbe sur la tete
    return [b]
@modele
def poissonfossile(): # poisson fossile qui saute en arc et semble cracher
    b = P('poisson'); A = vop_courbe([(0, -.52, 1.08), (0, -.10, 1.30), (0, .40, 1.18), (0, .76, .84), (0, .93, .46)], [1, 1, 1, 1, 1], 4); m = len(A)
    b.tube([p for p, w in A], [.075] * m, DE_OS, bas=DE_OSB, n=8, sub=1)
    for i, (p, w) in enumerate(A[2:-2]):
        t = (A[i + 3][0] - A[i + 1][0]).normalized(); u = V((0, -t.z, t.y)); u = u if u.z > 0 else -u; l = .40 * S((i + 2.2) / (m - .2) * 3.1416) ** .7; b.boule(p, (.115, .115, .085), '#fffaf0', rot=vop_vers(t), sub=2)
        if i % 2 == 0: b.tube([p, p + u * l * .6 + t * .06, p + u * l + t * .20], [.045, .042, .022], DE_OS, n=6, sub=2)
        if i % 2 == 0 and i < 11:
            for x in (-1, 1): b.tube([p, p + V((x * l * .62, 0, 0)) - u * l * .35 + t * .04, p + V((x * l * .42, 0, 0)) - u * l * 1.05 + t * .16], [.045, .042, .022], DE_OS, n=6, sub=2)
    F = vop_moins(vop_union([vop_oeuf((0, -.72, .98), (.30, .38, .33)), vop_oeuf((0, -.98, 1.02), (.17, .20, .17))], .15), vop_oeuf((0, -1.24, 1.05), (.135, .22, .135)), .04); vop_sculpte(b, F, (-.4, -1.3, .5), (.4, -.2, 1.45), .055, '#fffaf0', bas=DE_OSB)
    b.tube([(C(a) * .145, -1.125, 1.05 + S(a) * .145) for a in (i * .5236 for i in range(13))], [.030] * 13, '#ffc4b0', n=7, sub=1); b.boule((0, -1.03, 1.05), (.125, .03, .125), '#7c2230', sub=2)
    for x in (-1, 1): # yeux ronds de cote, joues gonflees
        p, n = vop_colle(F, (x * .4, -.78, 1.10)); r = vop_vers(n); b.boule(p, (.115, .115, .05), '#fffdf6', rot=r, sub=3); b.boule(p + n * .04, (.058, .058, .02), DE_ENCRE, rot=r, sub=2); b.boule(p + n * .058 + V((0, -.02, .025)), .018, '#ffffff', sub=1); p, n = vop_colle(F, (x * .4, -.86, .90)); b.boule(p, (.06, .06, .02), DEO_JOUE, rot=vop_vers(n), sub=2)
        
        for i in range(3): b.tube([(x * .24, -.50, .90), (x * .42, -.36 + i * .06, .80 - i * .06), (x * (.62 - i * .06), -.24 + i * .13, .80 - i * .16)], [.035, .035, .022], DE_OSB, n=6, sub=2)
    for i in range(3): b.tube([(0, -.72 + i * .15, 1.27 - i * .01), (0, -.62 + i * .17, 1.44), (0, -.48 + i * .18, 1.56 - i * .04)], [.045, .04, .02], [DE_CHANT, '#7ff5e2', DE_CHANT][i], n=6, sub=2)   # sa crete
    p = A[-1][0]
    for x, y, z in ((-.52, .12, -.02), (-.34, .16, -.30), (0, .18, -.42), (.34, .16, -.30), (.52, .12, -.02)): b.tube([p, p + V((x * .55, y * .6, z * .55)), p + V((x, y, z))], [(.055, .045), (.095, .04), (.065, .03)], DE_OS, bas=DE_OSB, n=7, sub=2, haut=(0, 1, 0))
    b.boule((0, 1.02, -.02), (.62, .30, .07), DE_SABLE, bas=DE_SABLEB, sub=3, bruit=.03); return [b]
@modele
def jumeau(): # petit squelette de bebe dinosaure assis, un tambourin d'os dans les mains
    c = P('corps'); F = vop_union([vop_oeuf((0, .08, .20), (.27, .25, .20)), vop_tige((0, .08, .2), (0, .02, .88), .13, .075)], .15); vop_sculpte(c, F, (-.36, -.26, -.05), (.36, .42, 1.02), .055, DE_OS, bas=DE_OSB)
    c.tube([(0, .28, .14), (0, .55, .10), (.08, .75, .14), (.16, .84, .30)], [.12, .09, .06, .025], DE_OS, bas=DE_OSB, n=9)
    for x in (-1, 1):
        c.tube([(x * .20, -.02, .16), (x * .30, -.24, .15), (x * .28, -.40, .12)], [.10, .085, .075], DE_OS, bas=DE_OSB, n=9, sub=3); c.boule((x * .28, -.45, .16), (.115, .075, .15), DE_OS, bas=DE_OSB, sub=3)
        for q in (-1, 0, 1): c.boule((x * .28 + q * .065, -.49, .27 - abs(q) * .02), .042, '#fffaf0', sub=2)
        c.tube([(x * .10, .0, .72), (x * .36, -.10, .56), (x * .29, -.33, .42)], [.055, .05, .05], DE_OS, bas=DE_OSB, n=8); c.boule((x * .25, -.37, .40), .075, '#fffaf0', sub=2)
    c.tour((0, -.42, .37), [(.20, -.055), (.235, -.05), (.24, 0), (.235, .05), (.20, .055)], '#ffe0a8', rot=(.95, 0, 0), n=20, bas=DE_SABLEB)   # tambourin
    for i in range(8): a = i * .7854; c.boule(V((0, -.42, .37)) + Euler((.95, 0, 0)).to_matrix() @ V((C(a) * .245, S(a) * .245, 0)), .038, [DE_ROCHE, DE_CHANT][i % 2], sub=2)
    f = P('flammec')
    for i in range(3):
        z = .50 + i * .115; w = .235 - i * .030
        for x in (-1, 1): f.tube([(x * .05, .12, z + .05), (x * w, .06, z + .03), (x * w * .9, -.10, z - .02), (x * .05, -.15, z - .03)], [.030, .036, .034, .024], DE_CHANT, n=7, sub=3)
    t = P('tete', 0, -.05, .85); K = vop_union([vop_oeuf((0, -.02, 1.06), (.29, .26, .245)), vop_oeuf((0, -.24, .98), (.20, .15, .12))] + [vop_oeuf((x * .17, -.14, .97), (.12, .12, .10)) for x in (-1, 1)], .09); vop_sculpte(t, K, (-.38, -.46, .74), (.38, .32, 1.40), .05, '#fffaf0', bas='#f2d9b0')
    for x in (-1, 1): deo_oeil(t, K, x * .135, 1.10, .078, reg=(0, .06)); deo_joue(t, K, x * .215, .985, .045); p, n = deo_face(K, x * .055, 1.035); t.boule(p, (.014, .01, .018), DE_CREUX, sub=1)
    deo_arc(t, K, 0, .945, .085, .055, .014)
    for i in range(3): t.boule((0, -.02 + i * .13, 1.30 - i * i * .035), (.035, .055, .065 - i * .008), DE_CHANT, bas='#22a0a0', sub=2)
    return [c, t, f]
def deo_disque(s, col, bord): s.tour((0, 0, 0), [(1.0, -.02), (1.0, .008), (.95, .018), (.6, .020), (.3, .020)], col, n=40, taches=bord, tf=1.7, seuil=.10); return s
@modele
def roche_argile(): # rond d'argile rouge, craquele
    b = P('rond'); deo_disque(b, '#d9553c', '#c2432f'); q = random.Random(6)
    for i in range(7):
        a = i * .8976 + q.uniform(-.2, .2); p = [(C(a + d) * r, S(a + d) * r, .020) for r, d in ((.16, 0), (.42, q.uniform(-.2, .2)), (.68, q.uniform(-.1, .1)), (.93, q.uniform(-.1, .1)))]; b.tube(p, [(.012, .004), (.020, .005), (.016, .005), (.006, .003)], '#8a2c30', n=5, sub=2)
        x, y, _ = p[1]; b.tube([(x, y, .020), (C(a + .45) * .62, S(a + .45) * .62, .020)], [(.014, .004), (.005, .003)], '#8a2c30', n=5, sub=1)
    return [b]
@modele
def trace_os(): # rond clair ou un os est dessine en ocre : la, seul l'os se peint
    b = P('rond'); deo_disque(b, '#fff0d0', '#ffe2b0')
    for k, z, c in ((1.0, .0215, DE_ROCHE), (.72, .0235, '#ffcf9a')): # le trait, puis le dedans plus clair
        b.tube([(0, -.60, z), (0, 0, z), (0, .60, z)], [(.135 * k ** 1.6, .006)] * 3, c, n=8, sub=2)
        for x in (-1, 1):
            for g in (-1, 1): b.boule((x * .14, g * .62, z), (.175 * k, .185 * k, .0062), c, sub=3)
    for i in range(16): a = i * .3927; b.tube([(C(a) * .90, S(a) * .90, .019), (C(a + .19) * .90, S(a + .19) * .90, .019)], [(.024, .006)] * 2, DE_ROCHE, n=6, sub=1)
    return [b]
@modele
def nidpaille(): # petit nid de paille pour le grillon
    b = P('nid'); q = random.Random(8); b.tour((0, 0, 0), [(.30, 0), (.36, .02), (.30, .045), (.02, .03)], '#d99a4a', n=20)
    for i in range(34):
        a = q.uniform(0, 6.28); r = q.uniform(.30, .40); z = q.uniform(.02, .11); l = q.uniform(.5, .9); b.tube([(C(a + k * l / 3) * (r + .03 * S(k * 2 + i)), S(a + k * l / 3) * (r + .03 * S(k * 2 + i)), z + .015 * S(k * 1.7 + i)) for k in range(4)], [.010, .020, .020, .007], ['#ffd97a', '#ffc65a', '#f0a84a', '#fff0b8'][i % 4], n=5, sub=2)
    for i in range(12): a = i * .5236 + .2; b.tube([(C(a) * .33, S(a) * .33, .07), (C(a + .2) * .44, S(a + .2) * .44, q.uniform(.08, .14))], [.013, .005], ['#ffe9a0', '#f0a84a'][i % 2], n=5, sub=1)
    return [b]
