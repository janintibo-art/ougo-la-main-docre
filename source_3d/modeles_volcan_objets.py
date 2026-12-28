# ---------------------------------------------------------------- terre 5 : le Volcan Ronron, les objets
VOO_B0, VOO_B1, VOO_B2, VOO_ENCRE = '#9a83b4', '#6a5578', '#3d2c4c', '#2a1622'
VOO_ROSE, VOO_ORANGE, VOO_JAUNE, VOO_CREME, VOO_COUS, VOO_IVOIRE, VOO_ROUGE = '#ff6f8f', '#ff9a4a', '#ffd36a', '#fff0d8', '#ff9fb8', '#fff0cf', '#e8412f'
VOO_MUR = Matrix.Rotation(math.pi / 2, 4, 'X')   # dessin a plat (x, y) mis debout : y devient z, le dessus regarde -Y
def voo_peau(s, R, col, haut=None, f=None, **k): # peau tendue sur des anneaux de points ; haut = couleur du dernier anneau
    A = [[s.bm.verts.new(f(*p) if f else p) for p in r] for r in R]; n = len(R[0])
    for a, b in zip(A, A[1:]):
        for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
    for r, w, inv in ((R[0], A[0], 1), (R[-1], A[-1], 0)):
        p = [sum(x[i] for x in r) / n for i in range(3)]; c = s.bm.verts.new(f(*p) if f else p); w.append(c)
        for q in range(n): t = (w[q], w[(q + 1) % n], c); s.bm.faces.new(t[::-1] if inv else t)
    s.fin([v for a in A for v in a], col, **k)
    if haut:
        c = lin(haut)
        for v in A[-1]: v[s.col] = (*c, 1)
    return s
def voo_dalle(s, p, zs, col, **k): # colonne a pans : zs = (hauteur, retrait du bord)
    n = len(p); cx, cy = sum(q[0] for q in p) / n, sum(q[1] for q in p) / n; R = []
    for z, d in zs: R.append([(x + (cx - x) * min(d / max(math.hypot(cx - x, cy - y), 1e-5), .97), y + (cy - y) * min(d / max(math.hypot(cx - x, cy - y), 1e-5), .97), z) for x, y in p])
    return voo_peau(s, R, col, **k)
def voo_coupe(p, a, b, c): # garde le cote a x + b y < c d'un polygone
    R = []
    for i, u in enumerate(p):
        v = p[(i + 1) % len(p)]; d, e = a * u[0] + b * u[1] - c, a * v[0] + b * v[1] - c
        if d <= 0: R.append(u)
        if d * e < 0: t = d / (d - e); R.append((u[0] + (v[0] - u[0]) * t, u[1] + (v[1] - u[1]) * t))
    return R
def voo_adoucir(p, coin): # coins ronds
    p = [u for i, u in enumerate(p) if math.dist(u, p[i - 1]) > coin * .5]; R = []
    for i, b in enumerate(p):
        a, c = p[i - 1], p[(i + 1) % len(p)]; la, lc = math.dist(a, b), math.dist(b, c)
        if ((b[0] - a[0]) * (c[0] - b[0]) + (b[1] - a[1]) * (c[1] - b[1])) / (la * lc) > .9: R.append(b); continue
        for q, l in ((a, la), (c, lc)): t = min(coin, l * .32) / l; R.append((b[0] + (q[0] - b[0]) * t, b[1] + (q[1] - b[1]) * t))
    return R
def voo_pavage(G, bord, joint, coin=.07): # dalles serrees autour de graines (x, y, poids) ; joint = largeur des fentes
    L = []
    for g in G:
        p = list(bord)
        for h in G:
            if h is not g: dx, dy = h[0] - g[0], h[1] - g[1]; d = math.hypot(dx, dy); p = voo_coupe(p, dx / d, dy / d, (h[0] ** 2 + h[1] ** 2 - g[0] ** 2 - g[1] ** 2 + g[2] - h[2]) / 2 / d - joint / 2)
        L.append(voo_adoucir(p, coin) if coin else p)
    return L
def voo_rond(r, n, ry=None, x=0, y=0): return [(x + C(i * 6.2832 / n) * r, y + S(i * 6.2832 / n) * (ry or r)) for i in range(n)]
def voo_rayon(L, d): # distance du bord d'un groupe de boules (centre, rayon) dans la direction d
    t = .01
    for c, r in L: b = d.dot(V(c)); q = b * b - V(c).length_squared + r * r; t = max(t, b + math.sqrt(q)) if q > 0 else t
    return t
def voo_bosses(s, p, L, col, sub=3, ech=(1, 1, 1), **k): # une seule peau autour de plusieurs boules
    vs = bmesh.ops.create_icosphere(s.bm, subdivisions=sub, radius=1)['verts']
    for v in vs: d = v.co.normalized(); v.co = d * voo_rayon(L, d)
    return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), None, V(ech)), **k)
def voo_coussin(s, L, e, col, mat=None, n=28, m=4, pied=.4, **k): # coussin bombe : contour d'un groupe de ronds, epaisseur e
    B = [(C(a) * voo_rayon(L, V((C(a), S(a), 0))), S(a) * voo_rayon(L, V((C(a), S(a), 0)))) for a in (i * 6.2832 / n for i in range(n))]
    return voo_peau(s, [[(x, y, -e * pied) for x, y in B]] + [[(x * C(t), y * C(t), e * S(t)) for x, y in B] for t in (j * 1.5708 / m for j in range(m))], col, mat=mat, **k)
VOO_TREFLE = [((0, .15, 0), .38), ((-.39, -.21, 0), .245), ((.39, -.21, 0), .245), ((0, -.30, 0), .25)]
VOO_DOIGTS = ((-.66, .34, .45), (-.25, .72, .12), (.25, .72, -.12), (.66, .34, -.45))   # x, y, penche
def voo_patte(s, e, col, mat, r=1.0, n=22, **k): # empreinte de patte de chat a plat, rayon 1 environ
    voo_coussin(s, [((x * r, y * r - .16 * r, 0), q * r) for (x, y, z), q in VOO_TREFLE], e, col, mat @ Matrix.Translation((0, -.16 * r, 0)), n=n, **k)
    for x, y, a in VOO_DOIGTS: voo_coussin(s, [((0, .07 * r, 0), .15 * r), ((0, -.07 * r, 0), .16 * r)], e, col, mat @ Matrix.Translation((x * r, y * r, 0)) @ Matrix.Rotation(a, 4, 'Z'), n=n // 2 + 1, **k)
def voo_anneau(s, p, R, r, col, n=24, m=8, f=lambda a: 1, ry=None, **k): # boudin ferme ; r = (large, haut), f = grosseur selon l'angle
    A = [[s.bm.verts.new((p[0] + C(a) * (R + C(t) * r[0] * f(a)), p[1] + S(a) * ((ry or R) + C(t) * r[0] * f(a)), p[2] + S(t) * r[1] * f(a))) for t in (j * 6.2832 / m for j in range(m))] for a in (i * 6.2832 / n for i in range(n))]
    for i in range(n):
        for j in range(m): s.bm.faces.new((A[i][j], A[(i + 1) % n][j], A[(i + 1) % n][(j + 1) % m], A[i][(j + 1) % m]))
    return s.fin([v for a in A for v in a], col, **k)
def voo_volute(R, tours, n=13, r0=.10, a0=0): # points d'une spirale a plat
    m = int(tours * n); return [(C(a0 + i * 6.2832 / n) * (r0 + (R - r0) * i / m), S(a0 + i * 6.2832 / n) * (r0 + (R - r0) * i / m)) for i in range(m + 1)]

VOO_CAR = ((.12, .90), (.20, .99), (.33, 1.05), (.47, 1.02), (.60, .945))   # galbe de la carapace : z, rayon
def voo_galbe(z):
    for (a, r), (b, q) in zip(VOO_CAR, VOO_CAR[1:]):
        if z <= b: return r + (q - r) * max(0, (z - a) / (b - a))
    return VOO_CAR[-1][1]
@modele
def tortue(): # tortue de basalte : on marche sur son dos, plat a z = 0.60
    PEAU, PEAUB = '#5fd0b4', '#2b8790'
    q = random.Random(5); G = [(0, 0, 0)] + [(C(i * 1.0472 + .52) * .42, S(i * 1.0472 + .52) * .42, 0) for i in range(6)] + [(C(i * .5236 + .26) * .83 + q.uniform(-.02, .02), S(i * .5236 + .26) * .83 + q.uniform(-.02, .02), 0) for i in range(12)]
    rond = voo_rond(1, 48); f = lambda x, y, z: (x * voo_galbe(z), y * voo_galbe(z), z)
    c = P('carapace'); c.tour((0, 0, 0), [(.78, .10), (.93, .20), (.985, .33), (.95, .47), (.90, .55), (.02, .565)], VOO_B2, n=36)
    for i, p in enumerate(voo_pavage(G, rond, .055, .06)): voo_dalle(c, p, [(.50, 0), (.572, 0), (.60, .032)] if i < 7 else [(.12, .02), (.20, 0), (.33, 0), (.47, 0), (.565, 0), (.60, .032)], [VOO_B1, '#75608a', '#604c6e'][(i * 5 + i // 7) % 3], bas='#4a375c', f=f, haut=['#a893c2', '#9681b0', '#b5a0cc'][(i * 5 + i // 7) % 3])
    b = P('braise'); vus = set()
    for p in voo_pavage(G, rond, 0, 0):
        for i, v in enumerate(p):
            u = p[i - 1]; k = tuple(sorted((round(w[0], 2), round(w[1], 2)) for w in (u, v))); ru, rv = math.hypot(*u), math.hypot(*v)
            if k in vus or math.dist(u, v) < .03 or (ru > .985 and rv > .985): continue
            vus.add(k); w = voo_galbe(.6); b.tube([(u[0] * w, u[1] * w, .594), (v[0] * w, v[1] * w, .594)], [(.034, .016)] * 2, VOO_JAUNE, n=5, sub=1, bruit=.006, freq=9)
            for x, y in ([u] if ru > .985 else []) + ([v] if rv > .985 else []): b.tube([(x * voo_galbe(z) * 1.002, y * voo_galbe(z) * 1.002, z) for z in (.585, .47, .33, .17)], [(.034, .02), (.042, .02), (.036, .02), (.012, .012)], VOO_ORANGE, bas=VOO_ROSE, n=5, sub=2, haut=(x, y, .2))
    t = P('tete', 0, -.95, .32); t.tube([(0, -.78, .30), (0, -1.10, .36)], [.22, .21], PEAU, bas=PEAUB, n=12, sub=2); t.boule((0, -1.185, .46), (.405, .335, .355), PEAU, bas=PEAUB, sub=4); t.boule((0, -1.36, .315), (.285, .190, .130), '#a4efcf', bas=PEAU, sub=3)
    voo_dalle(t, voo_rond(.19, 6), [(0, 0), (.05, 0), (.08, .04)], VOO_B1, haut='#a893c2', mat=Matrix.LocRotScale(V((0, -1.15, .775)), Euler((.10, 0, .1)), None))
    for x, y in ((.30, -1.12), (-.29, -1.14), (.23, -.96), (-.24, -.98)): voo_dalle(t, voo_rond(.085, 6), [(0, 0), (.025, 0), (.04, .025)], VOO_B1, haut='#a893c2', mat=Matrix.LocRotScale(V((x, y, .685)), Euler((0, x * 2.6, .4)), None))
    for x in (-1, 1): t.boule((x * .315, -1.375, .405), (.075, .045, .052), VOO_COUS, rot=(0, 0, x * .6), sub=2); t.boule((x * .045, -1.535, .375), .013, '#1c5560', sub=1)
    d, e = P('dort', 0, -.95, .32), P('eveil', 0, -.95, .32)
    for x in (-1, 1):
        d.boule((x * .175, -1.435, .545), (.115, .070, .095), '#49b9a6', bas=PEAUB, sub=3); d.tube([(x * .175 - .105, -1.462, .525), (x * .175 - .04, -1.512, .488), (x * .175 + .04, -1.512, .488), (x * .175 + .105, -1.462, .525)], [.018] * 4, VOO_ENCRE, n=6, sub=3)
        e.boule((x * .178, -1.425, .565), (.135, .090, .150), '#fffaf0', sub=3); e.boule((x * .165, -1.497, .560), (.082, .036, .098), VOO_ENCRE, sub=3); e.boule((x * .165 + .030, -1.527, .605), .028, '#ffffff', sub=1); e.boule((x * .165 - .028, -1.527, .525), .014, '#ffffff', sub=1); e.tube([(x * .10, -1.41, .765), (x * .24, -1.365, .738)], [.022, .013], '#1c5560', n=6, sub=1)
    d.tube([(-.16, -1.490, .325), (-.07, -1.545, .275), (.07, -1.545, .275), (.16, -1.490, .325)], [.015] * 4, VOO_ENCRE, n=6, sub=3)
    e.boule((0, -1.505, .278), (.150, .050, .078), '#7c2230', sub=3); e.boule((.02, -1.540, .242), (.090, .034, .042), '#ff7f98', sub=2)
    for g in (t, d, e): bmesh.ops.translate(g.bm, vec=(0, 0, -.05), verts=g.bm.verts)
    L = [c, b, t, d, e]
    for n, x, y in (('AG', .72, -.62), ('AD', -.72, -.62), ('RG', .72, .62), ('RD', -.72, .62)):
        j = P('patte' + n, x, y, .2); k = 1 if x > 0 else -1; av = y < 0; dx, dy = (k * .27, -.27) if av else (k * .24, .17); g = 1 if av else .85
        j.tube([(x * .93, y * .93, .22), (x + dx * .6, y + dy * .6, .15), (x + dx, y + dy, .095)], [(.13 * g, .11 * g), (.17 * g, .11 * g), (.165 * g, .09)], PEAU, bas=PEAUB, n=11, sub=3)
        u = V((dx, dy, 0)).normalized(); w = V((-u.y, u.x, 0))
        for i in (-1, 0, 1): m = V((x + dx, y + dy, .06)) + u * (.14 - .03 * abs(i)) * g + w * i * .10 * g; j.boule(m, (.052, .052, .055), VOO_IVOIRE, sub=2)
        L.append(j)
    u = P('queue', 0, .95, .2); u.tube([(0, .88, .22), (0, 1.12, .16), (.02, 1.30, .20), (.05, 1.38, .32)], [.10, .085, .055, .022], PEAU, bas=PEAUB, n=9, sub=3); return L + [u]
@modele
def piment(): # il dort debout ; reveille, il gonfle les joues et explose
    c = P('corps'); c.tube([(-.035, 0, .375), (-.025, 0, .30), (-.01, 0, .195), (.045, 0, .085), (.135, 0, .048), (.205, 0, .125)], [.150, .188, .160, .098, .052, .012], '#ff4a34', bas='#c4162f', n=20, sub=5, haut=(0, 1, 0))
    c.tube([(-.150, -.115, .385), (-.172, -.105, .30), (-.150, -.098, .21)], [(.010, .010), (.020, .012), (.007, .008)], '#ffd9c8', n=6, sub=3, haut=(-.8, -.8, 0))
    X = -.03; t = P('tige'); t.boule((X, 0, .488), (.120, .120, .040), '#46b04c', bas='#23804a', sub=3)
    for i in range(6): a = i * 1.0472 + .52; t.tube([(X + C(a) * .05, S(a) * .05, .505), (X + C(a) * .145, S(a) * .145, .468), (X + C(a) * .196, S(a) * .196, .375)], [(.050, .022), (.064, .020), (.008, .008)], '#6fd85a', bas='#23804a', n=7, sub=3)
    t.tube([(X, 0, .49), (X, 0, .525), (X + .045, 0, .548), (X + .055, .03, .558), (X + .01, .055, .568), (X - .045, .03, .578), (X - .045, -.03, .586), (X + .01, -.05, .594), (X + .045, -.02, .600), (X + .03, .012, .606)], [.030, .026, .024, .022, .022, .021, .020, .018, .015, .007], '#9be86c', bas='#3f9f4a', n=7, sub=3)
    d, e = P('dort'), P('eveil')
    for x in (-1, 1):
        for g in (d, e): g.boule((X + x * .118, -.146, .232), (.030, .016, .020), '#ff9a8a', sub=2)
        d.boule((X + x * .066, -.170, .306), (.040, .026, .040), '#fffaf0', sub=3); d.boule((X + x * .062, -.190, .296), (.020, .012, .020), VOO_ENCRE, sub=2); d.tour((X + x * .066, -.170, .306), [(.0455, 0), (.043, .017), (.030, .036), (.002, .046)], '#d92a2c', rot=(.42, 0, 0), n=14); d.tube([(X + x * .066 - .046, -.182, .300), (X + x * .066, -.207, .298), (X + x * .066 + .046, -.182, .300)], [.0065] * 3, VOO_ENCRE, n=5, sub=3)
        e.boule((X + x * .072, -.168, .322), (.058, .036, .064), '#fffaf0', sub=3); e.boule((X + x * .066, -.200, .320), (.020, .010, .024), VOO_ENCRE, sub=2); e.boule((X + x * .066 + .008, -.209, .330), .007, '#ffffff', sub=1)
        e.boule((X + x * .128, -.112, .222), (.078, .082, .070), '#ff6d4c', bas='#ff4a34', sub=3); e.boule((X + x * .148, -.180, .226), (.032, .016, .026), '#ffb8a2', sub=2); e.tube([(X + x * .025, -.186, .392), (X + x * .115, -.150, .412)], [.011, .008], VOO_ENCRE, n=5, sub=1)
    d.tube([(X - .030, -.176, .214), (X, -.184, .202), (X + .030, -.176, .214)], [.0075] * 3, VOO_ENCRE, n=5, sub=3); e.boule((X, -.176, .214), (.020, .016, .016), '#7c2230', sub=2); return [c, t, d, e]
@modele
def geyser(): # cone de terre cuite en colombins, comme un pot
    b = P('cone'); q = random.Random(3)
    for (R, z, r, h, c, d) in ((.525, .045, .120, .070, '#e07a4a', '#9c3f3c'), (.392, .118, .078, .058, '#f0955c', '#b04c3e'), (.300, .176, .056, .046, '#ffc08a', '#d9744a')):
        p = q.uniform(0, 6); voo_anneau(b, (0, 0, z), R, (r, h), c, bas=d, n=32, m=9, f=lambda a: 1 + .06 * S(a * 5 + p) + .04 * S(a * 8 + p * 2))
    b.tour((0, 0, 0), [(.40, .02), (.32, .12), (.26, .15), (.20, .09), (.02, .07)], '#6b2a33', n=22); b.tour((0, 0, .075), [(.215, 0), (.20, .012), (.02, .012)], '#2a0f1e', n=18)
    for i in range(15): a = i * .41888; b.boule((C(a) * .575, S(a) * .575, .105), (.030, .026, .016), '#fff0d8', sub=1)   # collier de points peints
    j = P('jet'); j.tube([(0, 0, .10), (.02, 0, .32), (0, 0, .55)], [.13, .10, .13], '#fff6ea', bas='#f3c6d0', n=10, sub=2, haut=(0, 1, 0))
    for x, y, z, r in ((.13, -.03, .44, .17), (-.13, .02, .62, .21), (.15, .0, .80, .23), (-.12, -.04, .97, .22), (.05, 0, 1.12, .18)): voo_bosses(j, (x, y, z), [((C(k * 1.2566) * r * .5, S(k * 1.2566) * r * .5, S(k * 2.1) * r * .22), r * .58) for k in range(5)] + [((0, 0, r * .4), r * .6)], '#fff6ea', bas='#f3c6d0', sub=3)
    return [b, j]
@modele
def nuage(): # une bouffee de vapeur, en pop-corn
    b = P('nuage'); D = [(0, 0, 1)] + [(C(i * 1.2566 + k) * .894, S(i * 1.2566 + k) * .894, z) for k, z in ((0, .447), (.6283, -.447)) for i in range(5)] + [(0, 0, -1)]
    voo_bosses(b, (0, 0, 0), [((x * .30, y * .30, z * (.30 if z > 0 else .24)), .190 + .018 * S(i * 2.3)) for i, (x, y, z) in enumerate(D)], '#fff6ea', bas='#f3c6d0', ech=(1.07, 1.07, 1.05)); return [b]
@modele
def pattechat(): # la patte du volcan, levee pour taper dans la main ; 3.2 m
    b = P('patte'); q = random.Random(6); Z = ((-.3, .95, .80), (.1, .84, .72), (.6, .74, .62), (1.0, .76, .60), (1.35, .92, .62), (1.7, 1.06, .62), (2.05, 1.08, .60), (2.4, .90, .52), (2.62, .55, .36), (2.70, .20, .14))   # une seule peau : z, largeur, epaisseur
    def tour(z):
        for u, v in zip(Z, Z[1:]):
            if z <= v[0]: t = (z - u[0]) / (v[0] - u[0]); t = t * t * (3 - 2 * t); return u[1] + (v[1] - u[1]) * t, u[2] + (v[2] - u[2]) * t
        return Z[-1][1:]
    def pose(x, z, h, k=-1): A, B = tour(z); u = min(abs(x) / A, .97); return (x, k * (B * math.sqrt(1 - u * u) + h), z)   # point colle a la peau, devant ou derriere
    voo_peau(b, [[(x, y, z) for x, y in voo_rond(tour(z)[0], 30, tour(z)[1])] for z in (-.3 + i * .1875 for i in range(17))], '#8a739f', bas='#54415f', bruit=.03, freq=1.8)
    for x, z, a, r in ((-.83, 2.32, -.42, .345), (-.30, 2.66, -.12, .37), (.30, 2.66, .12, .37), (.83, 2.32, .42, .345)): b.boule((x, -.04, z), (r, r * 1.18, r * 1.20), '#937ca9', bas='#735d84', rot=(0, a, 0), sub=4)
    for z, l in ((.72, .62), (1.08, .70), (1.46, .84), (1.84, .70)): # rayures de chat tigre, sur le dos de la patte
        for k in (-1, 1): b.tube([pose(k * l * t, z + .16 * t * t + .04, .005, 1) for t in (.10, .4, .72, 1.0)] + [pose(k * min(l * 1.12, tour(z + .2)[0] * .985), z + .26, .0, -1 if z < 1.4 else 1)], [(.05, .03), (.095, .035), (.10, .04), (.07, .035), (.015, .02)], VOO_B2, n=6, sub=3, haut=(0, 0, 1))
    for i in range(15): # la roche d'ou elle sort
        a = i * .4189 + q.uniform(-.1, .1); dv = S(a) < -.3; R = q.uniform(.88, 1.12); h = q.uniform(.10, .34) if dv else q.uniform(.25, .95) * (1.25 - .25 * i % 2); r = q.uniform(.20, .36); t = q.uniform(.02, .10)
        voo_dalle(b, voo_adoucir(voo_rond(r, 6), .07), [(-.35, 0), (h - .05, 0), (h, .05)], [VOO_B1, '#5b4768', '#75608a'][i % 3], bas=VOO_B2, haut=[VOO_B0, '#a893c2'][i % 2], mat=Matrix.LocRotScale(V((C(a) * R, S(a) * R * .90, 0)), Euler((-S(a) * t, C(a) * t, a * 3)), None))
    c = P('coussinets'); voo_coussin(c, [((x * 1.34, y * 1.22, 0), r * 1.26) for (x, y, z), r in VOO_TREFLE], .17, '#ffffff', None, n=44, m=6, pied=.6, f=lambda x, y, h: pose(x, 1.66 + y, h))
    for x, z, a in ((-.86, 2.32, -.42), (-.31, 2.68, -.12), (.31, 2.68, .12), (.86, 2.32, .42)): voo_coussin(c, [((0, .07, 0), .185), ((0, -.08, 0), .20)], .13, '#ffffff', Matrix.Translation((x, -.375, z - .02)) @ Matrix.Rotation(a, 4, 'Y') @ VOO_MUR, n=22, m=5, pied=.9)
    g = P('griffes')
    for x, z, a in ((-.98, 2.67, -.50), (-.345, 3.03, -.13), (.345, 3.03, .13), (.98, 2.67, .50)): g.tube([(x, -.16, z - .05), (x + a * .10, -.25, z + .07), (x + a * .16, -.31, z + .12)], [.105, .085, .038], VOO_IVOIRE, bas='#e8c48a', n=9, sub=3)
    return [b, c, g]
def voo_arche(l, z0, zc, r, n=16): return [(-l, z0), (l, z0)] + [(C(i * math.pi / n) * l, zc + S(i * math.pi / n) * r) for i in range(n + 1)]
@modele
def bouchon(): # bouchon de basalte craquele, spirale peinte sur les deux faces
    b = P('roche'); q = random.Random(8); Z = 2.28; bord = voo_arche(2.1, -.3, 2.45, 2.12)
    voo_dalle(b, voo_arche(1.98, -.28, 2.42, 2.02), [(-.44, 0), (.44, 0)], VOO_B2, mat=VOO_MUR)
    G = [(0, Z, 2.0)] + [(C(a) * 2.02, Z + S(a) * 2.02, 0) for a in (i * .5712 + .28 + q.uniform(-.07, .07) for i in range(11))] + [(-2.0, -.1, 0), (2.0, -.15, 0), (-.1, -.2, -.6)]
    for i, p in enumerate(voo_pavage(G, bord, .07, .13)):
        e = .60 if i == 0 else q.uniform(.50, .58); c = '#a994c0' if i == 0 else [VOO_B1, '#7a658e', '#5d4a6c'][i % 3]; voo_dalle(b, p, [(-e, .12), (-e + .09, .015), (e - .09, .015), (e, .12)], c, bas=c if i == 0 else VOO_B2, mat=VOO_MUR)
    for k in (-1, 1): # fentes, du bord des dalles vers le milieu
        for a, r, l, w in ((2.45, 1.52, -.40, .06), (-.55, 1.52, -.34, -.05), (.95, 1.50, .55, .07), (3.55, 1.50, .52, -.06), (5.05, 1.50, .50, .06)): b.tube([((C(a) * (r + l * t) - S(a) * w * g) * -k, k * (.605 if l < 0 else .575), Z + S(a) * (r + l * t) + C(a) * w * g) for t, g in ((-.08, 0), (.3, 1), (.62, -1), (1, .6))], [(.045, .02), (.040, .02), (.028, .02), (.008, .015)], VOO_ENCRE, n=5, sub=1, haut=(0, 1, 0))
    s = P('spirale'); v = voo_volute(1.10, 2.25, n=14, r0=.06, a0=.6)
    for k in (-1, 1): s.tube([(x * -k, k * .605, Z + y) for x, y in v], [(.10, .045)] + [(.135, .045)] * (len(v) - 4) + [(.12, .045), (.09, .04), (.035, .03)], VOO_ROUGE, n=8, sub=2, haut=(0, 1, 0))
    return [b, s]
@modele
def languefeu(): # flamme naturelle ; la suie montre jusqu'ou elle allume
    b = P('socle'); q = random.Random(4)
    for i in range(9): a = i * .6981 + q.uniform(-.08, .08); r = q.uniform(.075, .105); h = q.uniform(.09, .17); voo_dalle(b, voo_adoucir(voo_rond(r, 6, x=C(a) * .25, y=S(a) * .25), .03), [(-.1, 0), (h - .03, 0), (h, .03)], [VOO_B1, '#7a658e', '#5b4768'][i % 3], bas=VOO_B2, haut=VOO_B0)
    b.tour((0, 0, 0), [(.25, 0), (.20, .09), (.02, .10)], '#7c2230', n=14)
    f = P('flamme', 0, 0, .1); f.tube([(0, 0, .10), (0, 0, .27), (.055, 0, .50), (-.04, 0, .73), (.075, 0, .945)], [.13, .235, .185, .095, .012], '#ff4d4a', bas='#ff8236', n=14, sub=5, haut=(0, 1, 0))
    for k in (-1, 1): f.tube([(k * .10, .02 * k, .12), (k * .20, .02 * k, .27), (k * .215, .02 * k, .40), (k * .30, .02 * k, .54)], [.08, .10, .06, .008], '#ff5e45', bas='#ff8236', n=9, sub=3, haut=(0, 1, 0))
    for i in range(4): a = i * 1.5708 - 1.5708; l = 1 if i % 2 == 0 else .8; f.tube([(C(a) * .10, S(a) * .10, .11), (C(a) * .17, S(a) * .17, .24), (C(a) * .145 + .03, S(a) * .145, .24 + .19 * l), (C(a) * .10 - .015, S(a) * .10, .24 + .40 * l)], [.07, .115, .075, .010], VOO_JAUNE, bas='#fff6c0', n=9, sub=4, haut=(0, 1, 0))
    s = P('suie')
    for i in range(26): a = i * 6.2832 / 26 + q.uniform(-.03, .03); R = 1.9 + q.uniform(-.05, .05); s.boule((C(a) * R, S(a) * R, .03), (q.uniform(.13, .19), q.uniform(.10, .13), .03), ['#2f2030', '#453248'][i % 2], rot=(0, 0, a + 1.57 + q.uniform(-.4, .4)), sub=2)
    return [b, f, s]
@modele
def couvercle(): # couvercle de marmite a oreilles de chat, plat a z = 0.30
    b = P('plateau'); b.tour((0, 0, 0), [(1.16, 0), (1.27, .05), (1.30, .15), (1.28, .25), (1.22, .30), (1.08, .30), (1.05, .272), (1.01, .272), (.98, .30), (.50, .30), (.02, .30)], '#a994c0', bas=VOO_B2, n=44)
    for x in (-1, 1): # les oreilles et les anses se posent sur la margelle
        for r, z0, z1, c, h in ((1.0, .185, .275, VOO_B1, '#8a739f'), (.60, .22, .292, VOO_COUS, VOO_COUS)): voo_dalle(b, voo_adoucir([(x * (.80 - .30 * r), 1.18 - .20 * r), (x * (.80 + .32 * r), 1.18 - .42 * r), (x * (.80 + .20 * r), 1.18 + .44 * r)][::x], .16 * r), [(z0, .03), (z0 + .03, 0), (z1 - .035, 0), (z1, .04)], c, haut=h)
        b.tube([(x * 1.20, -.24, .23), (x * 1.44, -.19, .235), (x * 1.44, .02, .235), (x * 1.20, .07, .23)], [.055] * 4, VOO_B1, n=8, sub=3)
    s = P('spirale'); voo_patte(s, .012, VOO_ROUGE, Matrix.Translation((0, -.04, .299)), r=.62, n=26, m=2); return [b, s]
@modele
def fuite(): # petites levres en cul-de-poule qui sifflent
    b = P('bouche'); n = 44
    b.tour((0, 0, 0), lisse([(.36, 0), (.38, .025), (.33, .060), (.20, .075), (.02, .075)], 2), '#8a739f', bas=VOO_B2, n=26, bruit=.012, freq=7)
    R = [[(C(a) * r * (1 + w * C(a * 9)), S(a) * r * (1 + w * C(a * 9)), z + w * .16 * C(a * 9)) for a in (i * 6.2832 / n for i in range(n))] for r, z, w in ((.22, .045, .02), (.245, .075, .05), (.225, .112, .07), (.170, .134, .09), (.115, .130, .10), (.080, .100, .08), (.070, .070, 0))]
    voo_peau(b, R, '#ff7f98', bas='#d2456a', haut='#2a0f1e')
    b.tour((0, 0, .06), [(.095, 0), (.085, .034), (.02, .034)], '#2a0f1e', n=16)
    for k in (-1, 1): # fossettes
        for i in (-1, 0, 1): a = (0 if k > 0 else math.pi) + i * .34; b.tube([(C(a) * .265, S(a) * .265, .080), (C(a) * .335, S(a) * .335, .060)], [(.012, .008), (.008, .008)], VOO_B2, n=5, sub=1)
    return [b]
@modele
def bouchonrond(): # la boule qui bouche la cheminee, centree sur l'origine
    b = P('roche'); q = random.Random(9); X, Y, Z = 1.15, .88, 1.045
    def f(k): return lambda x, y, h: ((1 + h) * X * x, (1 + h) * -k * Y * math.sqrt(max(1 - x * x - y * y, 0)), (1 + h) * Z * y)
    b.boule((0, 0, 0), (X * .95, Y * .95, Z * .95), VOO_B2, sub=3)
    for k, n, w in ((1, 10, .36), (-1, 9, -.1)):
        G = [(0, 0, w)] + [(C(a) * .95, S(a) * .95, 0) for a in (i * 6.2832 / n + .2 + q.uniform(-.08, .08) for i in range(n))]
        for i, p in enumerate(voo_pavage(G, voo_rond(.985, 44), .05, .07)):
            e = i == 0 and k > 0; voo_dalle(b, p, [(-.08, .01), (-.03, 0), (0, .045)] + [(.004, r) for r in ((.18, .34, .50) if i == 0 else (.13,))], '#a994c0' if e else [VOO_B1, '#7a658e', '#5d4a6c'][i % 3], bas='#a994c0' if e else VOO_B2, f=f(k))
    s = P('spirale'); v = voo_volute(.50, 2.0, n=13, r0=.03, a0=.6); s.tube([f(1)(-x, y, .008) for x, y in v], [(.05, .035)] + [(.070, .035)] * (len(v) - 4) + [(.062, .035), (.045, .03), (.018, .02)], VOO_ROUGE, n=7, sub=2, haut=(0, 1, 0))
    return [b, s]
@modele
def pimentier(): # buisson a piments
    b = P('buisson'); q = random.Random(5); b.tube([(0, 0, -.1), (.03, 0, .3), (0, 0, .7)], [.085, .06, .05], '#8a5a3c', bas='#4f2f3a', n=7, sub=1, haut=(0, 1, 0)); b.boule((0, 0, .66), (.38, .38, .50), '#1f7a4e', bas='#124a45', sub=3, bruit=.05, freq=4)
    for z, r, n, h, c in ((.17, .60, 9, .22, '#1f7a4e'), (.52, .60, 8, .24, '#2a9155'), (.86, .47, 7, .24, '#36a65a'), (1.05, .27, 5, .23, '#52bd5c')):
        for i in range(n): a = i * 6.2832 / n + z * 4 + q.uniform(-.08, .08); R = r * q.uniform(.92, 1.0); b.tube([(C(a) * R * .22, S(a) * R * .22, z + h * .55), (C(a) * R * .66, S(a) * R * .66, z + h), (C(a) * R, S(a) * R, z - .05)], [(.05, .025), (r * .24, .035), (.012, .010)], c, bas='#17604a', n=6, sub=4, haut=(0, 0, 1))
    p = P('piments')
    for i, (a, R, z) in enumerate(((-1.95, .53, .72), (-1.10, .57, .50), (-.25, .50, .84), (.60, .57, .52), (1.45, .52, .76), (2.30, .57, .50), (3.05, .52, .78), (-1.52, .36, 1.05))):
        x, y = C(a) * R, S(a) * R; k = 1 if i % 2 else -1; w = V((-S(a), C(a), 0)) * k; c, d = (('#ff3f30', '#c4162f'), ('#ff9a2e', '#f0522a'))[i % 3 == 1]
        p.tube([V((x, y, z)), V((x, y, z - .10)), V((x, y, z - .20)) + w * .015, V((x, y, z - .28)) + w * .06], [.050, .068, .046, .008], c, bas=d, n=9, sub=3, haut=(C(a), S(a), 0)); p.boule((x, y, z + .035), (.055, .055, .032), '#8fe066', sub=1); p.tube([(x, y, z + .05), (x * .8, y * .8, z + .16)], [.014, .012], '#8fe066', n=5, sub=1)
    return [b, p]
@modele
def bouche(): # bouche de vapeur ; le couvercle entre dans la margelle
    b = P('bouche'); q = random.Random(7); n = 13; A = [i * 6.2832 / n + q.uniform(-.07, .07) for i in range(n)]
    for r, z, c in ((1.46, .020, '#5a3a62'), (1.22, .032, '#3a1f42'), (.94, .044, '#1f0c20')): b.tour((0, 0, 0), [(r, 0), (r - .02, z), (.02, z)], c, n=30)
    for i in range(n):
        a, c = A[i] + .022, (A[i + 1] if i < n - 1 else A[0] + 6.2832) - .022; R = 1.75 + q.uniform(-.03, .02); r = 1.35 + q.uniform(-.0, .03); h = q.uniform(.185, .22); k = i % 3
        voo_dalle(b, voo_adoucir([(C(a) * R, S(a) * R), (C((a + c) / 2) * R * 1.01, S((a + c) / 2) * R * 1.01), (C(c) * R, S(c) * R), (C(c) * r, S(c) * r), (C((a + c) / 2) * r, S((a + c) / 2) * r), (C(a) * r, S(a) * r)], .09), [(-.12, 0), (h - .06, 0), (h, .055)], [VOO_B1, '#7a658e', '#604c6e'][k], bas=VOO_B2, haut=['#a893c2', '#b5a0cc', '#9681b0'][k])
    for i in range(9): a = i * .7 + q.uniform(-.2, .2); R = q.uniform(1.84, 1.96); b.boule((C(a) * R, S(a) * R, .02), (q.uniform(.07, .13), q.uniform(.06, .10), .06), VOO_B1, bas=VOO_B2, sub=2)
    return [b]
@modele
def spirale(): # spirale peinte au sol sur un rond de craie
    b = P('spirale'); n = 34; g = lambda a: .535 + .010 * S(a * 5) + .008 * S(a * 11 + 1); voo_peau(b, [[(C(a) * g(a) * k, S(a) * g(a) * k, z) for a in (i * 6.2832 / n for i in range(n))] for k, z in ((1, 0), (.99, .010), (.95, .013))], VOO_CREME)
    v = voo_volute(.425, 2.3, n=14, r0=.03, a0=2.2); b.tube([(-x, y, .015) for x, y in v], [(.040, .015)] + [(.056, .015)] * (len(v) - 4) + [(.050, .015), (.036, .013), (.014, .010)], VOO_ROUGE, n=6, sub=2); return [b]
@modele
def arcade(): # arche naturelle de 20 m : on marche dessus, plat a z = 0
    b = P('tablier'); R = []
    for i in range(33):
        y = -10 + i * .625; d = (.7 + 1.9 * (abs(y) / 10) ** 2.1) * (.90 if i % 2 else 1.0) * (1 + .05 * S(i * 2.7)); w = .83 + .035 * S(i * 1.9)
        R.append([(-.78, y, -.10), (0, y, -.09), (.78, y, -.10), (w, y, -.20), (w * .99, y, -d * .55), (w * .80, y, -d * .90), (w * .30, y, -d), (-w * .30, y, -d), (-w * .80, y, -d * .90), (-w * .99, y, -d * .55), (-w, y, -.20)])
    voo_peau(b, R, '#6f5a86', bas='#33233f'); q = random.Random(11); G = [(k * .43 + q.uniform(-.13, .13), -9.7 + i * 1.22 + (.61 if k > 0 else 0) + q.uniform(-.16, .16), 0) for i in range(17) for k in (-1, 1)]
    for i, p in enumerate(voo_pavage(G, [(-.86, -10), (.86, -10), (.86, 10), (-.86, 10)], .06, .09)): k = (i * 5 + i // 4) % 3; voo_dalle(b, p, [(-.15, 0), (-.035, 0), (0, .04)], [VOO_B1, '#75608a', '#604c6e'][k], haut=['#a893c2', '#9681b0', '#b5a0cc'][k])
    return [b]
@modele
def chatiere(): # grand mur ; on passe sous le menton du chat, entre ses pattes
    b = P('mur'); q = random.Random(13)
    for (x0, x1, z0, z1) in ((-2.64, 2.64, .99, 9.9), (-2.64, -1.54, -.3, 1.0), (1.54, 2.64, -.3, 1.0)): voo_dalle(b, [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], [(-.38, 0), (.38, 0)], VOO_B2, mat=VOO_MUR)
    G = [((i - 1.5) * 1.42 + (.36 if j % 2 else -.36) + q.uniform(-.26, .26), 1.3 + j * 1.13 + q.uniform(-.24, .24), q.uniform(-.25, .25)) for j in range(8) for i in range(4)]
    for i, p in enumerate(voo_pavage(G, [(-2.7, .95), (2.7, .95), (2.7, 10), (-2.7, 10)], .075, .15)):
        if len(p) > 2: e = q.uniform(.40, .465); k = q.randrange(4); voo_dalle(b, p, [(-e, .10), (-e + .08, .01), (e - .08, .01), (e, .10)], [VOO_B1, '#7a658e', '#5d4a6c', '#86699a'][k], bas=['#4a375c', '#54415f', VOO_B2, '#5c466e'][k], mat=VOO_MUR)
    D = [(1.5, .95), (1.92, .98), (2.24, 1.28), (2.24, 1.66), (2.06, 1.98), (1.92, 2.72), (1.62, 2.74), (.92, 2.24), (0, 2.30)]; D = D + [(-x, z) for x, z in D[-2::-1]]
    for _ in range(2): D = [p for i, u in enumerate(D) for v in (D[(i + 1) % len(D)],) for p in (((u[0] * .75 + v[0] * .25, u[1] * .75 + v[1] * .25), (u[0] * .25 + v[0] * .75, u[1] * .25 + v[1] * .75)) if not (u == (-1.5, .95) and v == (1.5, .95)) else (u, v))]
    voo_dalle(b, D, [(-.50, .22), (-.50, .08), (-.43, 0), (.43, 0), (.50, .08), (.50, .22)], '#a994c0', bas='#8a739f', mat=VOO_MUR)
    for x in (-1, 1): # les pattes, de chaque cote du passage
        voo_dalle(b, voo_adoucir([(x * 1.5, -.3), (x * 2.5, -.3), (x * 2.5, .42), (x * 2.32, 1.02), (x * 1.5, 1.02)][::x], .16), [(-.50, .09), (-.43, 0), (.43, 0), (.50, .09)], '#a994c0', bas='#6a5578', mat=VOO_MUR)
        for k in (-1, 1):
            for i in range(3): b.boule((x * (1.70 + i * .29), k * .46, .11), (.165, .115, .21), '#b5a0cc', bas='#8a739f', sub=2)
            voo_dalle(b, voo_adoucir([(x * 1.18, 2.24), (x * 1.86, 2.06), (x * 1.76, 2.54)][::x], .10), [(0, 0), (.03, 0), (.045, .03)], VOO_COUS, mat=(Matrix.Identity(4) if k < 0 else Matrix.Rotation(math.pi, 4, 'Z')) @ Matrix.Translation((0, -.485, 0)) @ VOO_MUR)
            b.tube([(x * .52, k * .50, 1.70), (x * .68, k * .515, 1.58), (x * .92, k * .515, 1.58), (x * 1.08, k * .50, 1.70)], [(.045, .03)] * 4, VOO_ENCRE, n=6, sub=3, haut=(0, 1, 0))
            for i in (-1, 0, 1): b.tube([(x * 1.02, k * .50, 1.34 + i * .10), (x * 1.75, k * .53, 1.36 + i * .19), (x * 2.46, k * .50, 1.33 + i * .30)], [(.035, .03), (.045, .035), (.012, .02)], VOO_IVOIRE, n=6, sub=3, haut=(0, 1, 0))
            b.tube([(0, k * .505, 1.20), (x * .10, k * .51, 1.06), (x * .26, k * .505, 1.05), (x * .36, k * .50, 1.14)], [(.030, .025)] * 4, VOO_ENCRE, n=6, sub=3, haut=(0, 1, 0))
    for k in (-1, 1):
        for x in (-1, 0, 1): b.tube([(x * .26, k * .50, 2.17), (x * .22, k * .515, 2.06 - .03 * (x == 0)), (x * .17, k * .50, 1.93 - .06 * (x == 0))], [(.05, .025), (.055, .03), (.015, .02)], '#5a4570', n=6, sub=2, haut=(0, 1, 0))
        voo_coussin(b, [((-.10, .03, 0), .105), ((.10, .03, 0), .105), ((0, -.05, 0), .10)], .10, '#ff7f9f', (Matrix.Identity(4) if k < 0 else Matrix.Rotation(math.pi, 4, 'Z')) @ Matrix.Translation((0, -.485, 1.30)) @ VOO_MUR, n=20)
    return [b]
@modele
def arbreachat(): # perchoir du gardien : pierre et grosse corde a griffer, plat a z = 4.20
    b = P('colonne'); q = random.Random(4); b.tour((0, 0, -.2), lisse([(1.60, 0), (1.60, .42), (1.48, .62), (1.30, .70), (1.28, 3.7), (1.42, 3.92), (1.60, 4.0), (1.60, 4.28), (1.54, 4.40), (1.38, 4.40), (1.34, 4.33), (.02, 4.33)], 1), '#8a739f', bas=VOO_B2, n=34)
    b.tour((0, 0, 4.1), [(1.34, .06), (1.32, .10), (1.24, .10), (.8, .10), (.02, .10)], '#ff7f9f', n=34)   # tapis au ras du bord
    for i in range(14): a = i * .4488; b.boule((C(a) * 1.55, S(a) * 1.55, .16), (.24, .24, .22), [VOO_B1, '#7a658e'][i % 2], bas=VOO_B2, sub=2)
    n = 24; m = 246; b.tube([(C(i * 6.2832 / n) * 1.36, S(i * 6.2832 / n) * 1.36, .57 + i * .0124) for i in range(m)], [(.150, .172) if i % 2 else (.130, .152) for i in range(m)], '#f0bf7c', bas='#c98352', n=7, sub=1)
    for a, z, h in ((-1.95, 2.75, .8), (-.95, 1.9, .9), (.5, 2.6, .8), (2.4, 2.2, .9)): # coups de griffes
        for i in range(3): t = a + i * .13; b.tube([(C(t) * 1.505, S(t) * 1.505, z), (C(t + .03) * 1.515, S(t + .03) * 1.515, z - h * .5), (C(t + .09) * 1.505, S(t + .09) * 1.505, z - h * (.9 + .1 * (i % 2)))], [(.018, .02), (.040, .025), (.010, .02)], '#7a3f3a', n=5, sub=2, haut=(C(t), S(t), 0))
    b.tube([(1.45, 0, 4.0), (1.66, 0, 4.03), (1.72, 0, 3.93)], [.07, .06, .055], VOO_IVOIRE, bas='#e8c48a', n=8, sub=2, haut=(0, 1, 0))
    p = P('pompon', 1.7, 0, 3.9); p.tube([(1.7, 0, 3.94), (1.71, 0, 3.4), (1.7, 0, 2.95)], [.026, .024, .026], '#fff0d8', n=6, sub=1, haut=(0, 1, 0)); p.boule((1.7, 0, 2.99), (.07, .07, .05), VOO_JAUNE, sub=2)
    q = random.Random(2); voo_bosses(p, (1.7, 0, 2.70), [((d.x * .20, d.y * .20, d.z * .20), .125 + q.uniform(-.012, .012)) for d in (V((C(i * 2.39996) * math.sqrt(1 - z * z), S(i * 2.39996) * math.sqrt(1 - z * z), z)) for i in range(16) for z in (1 - (i + .5) / 8,))], '#ff86aa', bas='#e0457c', sub=4)
    return [b, p]
@modele
def lampelave(): # lampadaire : une queue de chat en pierre porte un bol de lave
    b = P('socle'); q = random.Random(3)
    for i in range(7): a = i * .8976; r = q.uniform(.13, .18); h = q.uniform(.12, .34); voo_dalle(b, voo_adoucir(voo_rond(r, 6, x=C(a) * .25, y=S(a) * .25), .04), [(-.2, 0), (h - .035, 0), (h, .035)], [VOO_B1, '#5b4768'][i % 2], bas=VOO_B2, haut=VOO_B0)
    b.tube([(0, 0, 0), (.02, 0, .55), (-.02, 0, 1.15), (0, 0, 1.78)], [.17, .115, .105, .13], '#7a658e', bas='#54415f', n=11, sub=3, haut=(0, 1, 0))
    b.tube([(C(i * .62 - 1.9) * (.165 - i * .0012), S(i * .62 - 1.9) * (.165 - i * .0012), .30 + i * .062) for i in range(21)], [.066] * 17 + [.062, .056, .046, .030], '#b5a0cc', bas='#8a739f', n=7, sub=2)
    b.tour((0, 0, 1.70), lisse([(.12, 0), (.24, .06), (.40, .22), (.435, .36), (.39, .385), (.34, .33), (.02, .30)], 2), '#8a739f', bas=VOO_B2, n=24)
    for x in (-1, 1): voo_dalle(b, voo_adoucir([(-.13, 0), (.13, 0), (x * .05, .25)], .05), [(-.045, .02), (-.02, 0), (.02, 0), (.045, .02)], '#8a739f', bas=VOO_B1, mat=Matrix.LocRotScale(V((x * .31, -.20, 2.02)), Euler((0, x * .22, x * .55)), None) @ VOO_MUR); voo_dalle(b, voo_adoucir([(-.07, .05), (.07, .05), (x * .03, .19)], .03), [(0, 0), (.058, .012)], VOO_COUS, mat=Matrix.LocRotScale(V((x * .31, -.20, 2.02)), Euler((0, x * .22, x * .55)), None) @ VOO_MUR)
    f = P('flamme', 0, 0, 2.05); f.tour((0, 0, 2.02), [(.36, 0), (.36, .03), (.24, .09), (.02, .11)], VOO_ORANGE, bas=VOO_ROSE, n=18)
    f.tube([(0, 0, 2.08), (0, 0, 2.17), (.03, 0, 2.28), (.0, 0, 2.40)], [.12, .14, .075, .010], '#ff6a4a', bas=VOO_ORANGE, n=10, sub=3, haut=(0, 1, 0)); f.tube([(0, -.07, 2.09), (.01, -.10, 2.17), (.02, -.06, 2.27)], [.07, .075, .010], VOO_JAUNE, n=8, sub=3, haut=(0, 1, 0))
    for x, y, r in ((.21, -.12, .07), (-.20, -.08, .055), (-.10, .20, .075), (.15, .16, .05)): f.boule((x, y, 2.10), (r, r, r * .8), VOO_JAUNE, sub=2)
    return [b, f]
@modele
def cheminee(): # colonne de basalte creuse ; son trou est a z 5.4 - 7.4, cote -Y
    b = P('cheminee'); q = random.Random(10); n = 13; H = 6.4; prof = ((-.3, 1.08), (1.2, 1.0), (5.0, .955), (7.4, .96), (8.2, 1.04), (9.0, 1.17))
    def g(z):
        for (a, r), (c, s) in zip(prof, prof[1:]):
            if z <= c: t = max(0, (z - a) / (c - a)); return r + (s - r) * t * t * (3 - 2 * t)
        return prof[-1][1]
    f = lambda x, y, z: (x * g(z), y * g(z), z); trou = lambda x: math.sqrt(max(1 - abs(x / 1.19) ** 3, 0)) * 1.04
    b.tour((0, 0, 0), [(1.16, 0), (1.10, 5.0), (1.10, 8.0), (1.22, 8.45), (.02, 8.40)], '#2f1a34', n=24)
    G = [(0, 0, .95)] + [(C(a) * 1.42, S(a) * 1.42, 0) for a in (i * 6.2832 / n - 1.5708 + q.uniform(-.05, .05) for i in range(n))]
    for i, p in enumerate(voo_pavage(G, voo_rond(1.6, 60), .045, .07)[1:]):
        k = (i * 5 + 1) % 3; h = 9.0 - [0, .28, .12, .40][i % 4]; col = dict(col=[VOO_B1, '#75608a', '#604c6e'][k], haut=['#a893c2', '#9681b0', '#b5a0cc'][k])
        J = [q.uniform(.9, 2.2), q.uniform(3.0, 4.4)]; Z = [(-.3, 0)] + [(z + d, r) for z in J for d, r in ((-.05, 0), (0, .035), (.05, 0))]; Z2 = [(7.75, 0), (8.2, 0), (8.6, 0), (h - .07, 0), (h, .06)]
        dv = S(math.atan2(sum(y for x, y in p), sum(x for x, y in p))) < -.55
        if dv: # colonnes du devant : coupees autour du trou
            voo_dalle(b, p, Z + [(H, 0)], col['col'], bas=VOO_B2, haut=VOO_B2, f=lambda x, y, z: f(x, y, H - trou(x * .96) if abs(z - H) < 1e-4 else z)); voo_dalle(b, p, [(H, 0)] + Z2, col['col'], bas='#54415f', haut=col['haut'], f=lambda x, y, z: f(x, y, H + trou(x * .96) if abs(z - H) < 1e-4 else z))
        else: voo_dalle(b, p, Z + [(5.9 + (i % 3) * .5 + d, r) for d, r in ((-.05, 0), (0, .035), (.05, 0))] + Z2, bas=VOO_B2, f=f, **col)
    def oeil(u, w, y): return [(C(a) * u, y if y else -math.sqrt(1.56 ** 2 - (C(a) * u) ** 2) - .02, H + S(a) * w) for a in (i * 6.2832 / 30 for i in range(30))]
    voo_peau(b, [oeil(1.05, .95, -.90), oeil(1.25, 1.10, None), oeil(1.16, 1.01, None), oeil(1.08, .94, -1.20), oeil(.95, .84, -1.02)], '#54345a', haut='#24102a')   # le creux
    m = 15
    for i in range(m): # margelle du trou
        A = [(i + t) * 6.2832 / m for t in (.10, .5, .90)]; b.tube([(C(a) * 1.20, -math.sqrt(1.56 ** 2 - (C(a) * 1.20) ** 2) - .03, H + S(a) * 1.05) for a in A], [(.13, .15)] * 3, ['#a994c0', '#b5a0cc', '#9681b0'][i % 3], n=7, sub=1, haut=(0, 1, 0))
    for x in (-1, 1): voo_dalle(b, voo_adoucir([(x * .40, 7.46), (x * 1.06, 7.12), (x * .98, 8.02)][::x], .12), [(-.12, 0), (.10, 0), (.15, .06)], '#a994c0', mat=Matrix.Translation((0, -1.74, 0)) @ Matrix.Rotation(x * .55, 4, 'Z') @ Matrix.Translation((x * .1, 0, 0)) @ VOO_MUR)
    for a, l in ((-1.95, 1.0), (-1.1, .6), (.2, 1.2), (1.5, .8), (2.8, 1.1)): b.tube([(C(a) * 1.6 * g(z) * k, S(a) * 1.6 * g(z) * k, z) for z, k in ((8.55, .80), (9.02, .90), (8.98, 1.0), (8.7, 1.02), (9.0 - l * .8, 1.02), (9.0 - l * 1.2, 1.01))], [(.17, .05), (.17, .06), (.16, .06), (.12, .05), (.09, .05), (.11, .06)], VOO_ORANGE, bas=VOO_ROSE, n=7, sub=3, haut=(C(a), S(a), .3))   # coulees de lave
    for i in range(9): a = i * .72 + .3; r = q.uniform(.22, .32); h = q.uniform(.2, .8); voo_dalle(b, voo_adoucir(voo_rond(r, 6, x=C(a) * 1.72, y=S(a) * 1.72), .06), [(-.3, 0), (h - .05, 0), (h, .05)], [VOO_B1, '#5b4768'][i % 2], bas=VOO_B2, haut=VOO_B0)
    return [b]
