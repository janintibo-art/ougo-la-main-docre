# ---------------------------------------------------------------- terre 7 : les Falaises des Pteroplumes, les objets (noms propres a ce fichier : fao_ et FAO_)
FAO_FRAMB, FAO_PRUNE, FAO_CREME, FAO_ABRI, FAO_CORAIL, FAO_JAUNE, FAO_MENTHE, FAO_EAU, FAO_TURQ = '#d9486e', '#7a2c5c', '#ffe9cf', '#ffc9a8', '#ff7a66', '#ffd93b', '#a8e6c0', '#7fd6c4', '#35c9c0'
FAO_PAILLE, FAO_PAILLEB, FAO_BOIS, FAO_CRAIE, FAO_CRAIEB, FAO_CORDE, FAO_ROSE, FAO_OCRE, FAO_ENCRE, FAO_BLANC = '#ffd76a', '#d9a24a', '#a8645a', '#f4f0f6', '#cfc6d8', '#ff9a3c', '#ffd0dc', '#e08a3c', '#2a1622', '#ffffff'
FAO_BOISB, FAO_BOISC, FAO_JOUE = '#74384a', '#d4917a', '#ff9fae'
def fao_doux(a, b, x): t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def fao_bandes(L, t, k=.03): # L = (jusqu'ou, couleur) ; passage doux de largeur k
    c = lin(L[0][1])
    for (a, _), (_, d) in zip(L, L[1:]): c = mix(c, lin(d), (t - a) / k + .5)
    return c
def fao_plume(s, p, u, n, L, W, cols, e=.02, m=9, creux=.12, courbe=0, biais=0, axe=None, pied=.14, large=.60, chevron=.09, cotes=6):
    """Grosse plume ronde : part de p vers u, face tournee vers n ; cols = bandes de couleur, axe = couleur de la tige."""
    p, u, n = V(p), V(u).normalized(), V(n); x = u.cross(n).normalized(); n = x.cross(u); R, K = [], []
    F = ((-1, 0), (-.55, .8), (0, 1.2), (.55, .8), (1, 0), (0, -1.0)) if cotes == 6 else ((-1, 0), (0, 1), (1, 0), (0, -1))
    for i in range(m + 1):
        t = math.sin(i / m * 1.5708) ** 1.25; w = pied + (1 - pied) * fao_doux(.08, large, t)
        if t > large: w *= math.sqrt(max(0, 1 - ((t - large) / (1 - large)) ** 2))
        w = max(w, .10) * W; c = p + u * L * t + n * courbe * L * t * t + x * biais * L * t * t; h = e * min(1, .45 + w / W)
        R.append([c + x * a * w + n * (b * h + creux * w * a * a) for a, b in F]); K.append([fao_bandes(cols, t - chevron * abs(a) * w / W) if not (axe and a == 0 and t < .86) else lin(axe) for a, b in F])
    return deo_peau(s, R, None, peint=lambda i, j: K[i][j if j < cotes else 2 if cotes == 6 else 1])
def fao_tour(s, prof, n=24, p=(0, 0, 0), rot=(0, 0, 0), onde=lambda a, z: 1, **k): # objet tourne ; prof = (rayon, z, couleur)
    return deo_peau(s, [[(C(a) * r * onde(a, z), S(a) * r * onde(a, z), z) for a in (6.2832 * q / n for q in range(n))] for r, z, c in prof], [c for r, z, c in prof], mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
def fao_meche(s, p, d, l, r, col, bout=None, vers=(0, 0, 0), n=5): # petite meche de duvet, pointue et courbee
    p, d = V(p), V(d).normalized(); x = d.cross(V((0, 0, 1)) if abs(d.z) < .9 else V((1, 0, 0))).normalized(); y = d.cross(x); w = V(vers); vs, A = [], []
    for t, g in ((0, 1), (.42, .92), (.80, .50)): A.append([s.bm.verts.new(p + d * l * t + w * l * t * t + (x * C(a) + y * S(a)) * r * g) for a in (6.2832 * q / n for q in range(n))]); vs += A[-1]
    b = s.bm.verts.new(p + d * l + w * l); vs.append(b)
    for f, g in zip(A, A[1:]):
        for q in range(n): s.bm.faces.new((f[q], f[(q + 1) % n], g[(q + 1) % n], g[q]))
    for q in range(n): s.bm.faces.new((A[-1][q], A[-1][(q + 1) % n], b))
    s.fin(vs, col)
    if bout:
        for v in A[-1]: v[s.col] = (*mix(lin(col), lin(bout), .6), 1)
        b[s.col] = (*lin(bout), 1)
    return s
def fao_visage(s, f, x0, z, e, r, joue=None, iris=None, reg=(0, 0), sub=2): # deux gros yeux et des joues
    for x in (-1, 1):
        deo_oeil(s, f, x0 + x * e, z, r, reg=(reg[0] - x * .10, reg[1]), iris=iris, sub=sub)
        if joue: deo_joue(s, f, x0 + x * e * joue[0], z - joue[1], joue[2], joue[3] if len(joue) > 3 else FAO_JOUE)
def fao_bouche(s, f, x, z, w, h, langue=True): # bouche ouverte et rieuse
    p, n = deo_face(f, x, z); R = (0, 0, math.atan2(n.x, -n.y)); n0 = len(s.bm.verts); s.boule(p, (w, w * .28, h), '#7c2230', rot=R, sub=3)
    for v in list(s.bm.verts)[n0:]:
        if v.co.z > p.z + h * .25: v.co.z = p.z + h * .25 + (v.co.z - p.z - h * .25) * .15
    if langue: s.boule(p + V(n) * w * .10 + V((0, 0, -h * .52)), (w * .58, w * .22, h * .36), '#ff8b98', rot=R, sub=2)
def fao_noeud(s, p, r, e, col, axe=(0, 0, 1), k=18, n=7): dep_anneau(s, p, axe, r, e, col, k=k, n=n)

# ---- le vent et ce qu'il porte
@modele
def eventail(): # l'Eventine : toute ronde, toute fiere, sa grande roue de plumes ouverte derriere elle
    B = vop_union([vop_oeuf((0, .01, .42), (.27, .21, .30)), vop_oeuf((0, -.02, .72), (.255, .195, .215))], .16); c = P('corps')
    def peau(p, n): return FAO_CREME, fao_doux(.05, -.02, max((p.x / .215) ** 2 + ((p.z - .735) / .165) ** 2 - 1, p.y + .02) if p.z > .60 else max((p.x / .20) ** 2 + ((p.z - .40) / .235) ** 2 - 1, p.y + .02))
    vop_sculpte(c, B, (-.36, -.34, .04), (.36, .34, 1.03), .050, FAO_FRAMB, bas='#b03468', peint=peau); fao_visage(c, B, 0, .815, .098, .068, reg=(0, .10))
    for x in (-1, 1): # sourcils hauts et fiers, ailerons poses sur les hanches
        deo_arc(c, B, x * .115, .915, .052, .034, .013, FAO_PRUNE)
        for i, (a, l) in enumerate(((-.55, .20), (-.15, .24), (.25, .20))): fao_plume(c, (x * .235, -.02, .50), (x * C(a) * .75, -.30, S(a) * .9 - .30), (x * .3, -1, .1), l, .062, [(.55, FAO_FRAMB), (2, FAO_CORAIL)], e=.016, m=5, cotes=4)
    for i in range(3): fao_plume(c, (0, -.05, .905), ((i - 1) * .55, -.18, 1), (0, -1, .1), .19 if i == 1 else .15, .045, [(.55, FAO_JAUNE), (2, FAO_CORAIL)], e=.016, m=6, cotes=4)
    for i, z in enumerate((.50, .42, .34)): # le jabot
        for x in range(-1 - (i == 1), 2): p, n = deo_face(B, (x + (.5 if i == 1 else 0)) * .085, z); c.boule(p, (.034, .010, .024), FAO_ABRI, sub=1, rot=(0, 0, math.atan2(n.x, -n.y)))
    w = P('roue', 0, .1, .6); O = V((0, .12, .56))
    for i in range(11): # grandes plumes ; puis le petit rang devant
        a = (i - 5) * .372; l = .74 - .175 * (abs(S(a)) ** 1.3) - .05 * (abs(i - 5) == 5); u = V((S(a), 0, C(a))); q = O + V((0, .045 + .012 * (i % 2), 0)); fao_plume(w, q, u + V((0, .10, 0)), (0, -1, 0), l, .155, [(.52, FAO_CREME), (.70, FAO_EAU), (.79, FAO_CREME), (2, FAO_CORAIL)], e=.022, m=9, axe=FAO_EAU, large=.70, creux=.10)
        p = q + (u + V((0, .10, 0))).normalized() * l * .895; w.boule(p + V((0, -.018, 0)), (.040, .016, .040), FAO_JAUNE, sub=2)
    for i in range(8): a = (i - 3.5) * .47; fao_plume(w, O + V((0, .0, 0)), (S(a), .05, C(a)), (0, -1, 0), .47 - .04 * abs(S(a)), .115, [(.74, '#fff3e0'), (2, FAO_EAU)], e=.02, m=7, large=.70, cotes=4)
    j = P('joues', 0, -.18, .72)
    for x in (-1, 1): j.boule((x * .140, -.180, .690), (.108, .085, .098), '#ff8f8a', sub=3); j.boule((x * .165, -.254, .725), (.026, .012, .018), '#ffd9cf', sub=1, rot=(0, 0, x * .5))
    j.tube([(0, -.17, .685), (0, -.255, .690)], [.052, .060], FAO_JAUNE, bas=FAO_OCRE, n=14, sub=2); j.boule((0, -.304, .691), (.038, .012, .042), '#7c2230', sub=2)
    L = [c, w, j]
    for n, x in (('G', .2), ('D', -.2)):
        f = P('pied' + n, x, 0, .12); f.tube([(x * .72, .01, .22), (x * .95, 0, .10)], [.052, .060], FAO_OCRE, n=9, sub=2); f.boule((x, -.05, .062), (.100, .125, .062), '#ffae45', bas=FAO_OCRE, sub=2)
        for k in (-1, 0, 1): f.tube([(x + k * .058, -.12, .062), (x + k * .080, -.205 + abs(k) * .02, .066), (x + k * .086, -.245 + abs(k) * .02, .022)], [.034, .038, .024], '#ffae45', bas=FAO_OCRE, n=7, sub=1); f.boule((x + k * .087, -.262 + abs(k) * .02, .024), (.020, .022, .020), FAO_CREME, sub=1)
        L.append(f)
    return L
def fao_nuage(): # neuf bosses autour d'un gros coussin
    L = [vop_oeuf((0, 0, .27), (.86, .86, .33))]
    for i in range(8): a = -1.5708 + i * .7854; q = (.40, .37, .35, .38, .36, .38, .36, .37)[i]; L.append(vop_oeuf((C(a) * (1.10 - q), S(a) * (1.10 - q), .235 + .02 * (i % 3)), (q, q, .28)))
    return deo_coupe(vop_union(L, .05), 0, .50, .07)
@modele
def nuagedodu(): # nuage-coussin ; visage : reveille ; paupieres : il ronfle
    F = fao_nuage(); c = P('coussin'); vop_sculpte(c, F, (-1.34, -1.34, -.20), (1.34, 1.34, .72), .134, '#ffffff', peint=lambda p, n: ('#ffb3c9', .95 * fao_doux(.30, .0, p.z) + .25 * fao_doux(.2, .75, 1 - n.z) * fao_doux(.5, .2, p.z)))
    v = P('visage'); d = P('paupieres')
    for x in (-1, 1):
        p, n = deo_face(F, x * .150, .285); a = (0, 0, math.atan2(n.x, -n.y)); v.boule(p, (.050, .026, .072), FAO_ENCRE, rot=a, sub=2); v.boule(p + V((.014, -.024, .028)), (.019, .010, .019), '#ffffff', sub=1)
        for q in (v, d): deo_joue(q, F, x * .275, .205, .066, '#ff94ac')
        deo_arc(d, F, x * .155, .265, .062, .046, .013, n=5)
    deo_arc(v, F, 0, .200, .052, .038, .012, '#7c2230', n=5); p, n = deo_face(F, .02, .175); d.boule(p, (.036, .016, .040), '#7c2230', sub=2)
    return [c, v, d]
@modele
def oeufballon(): # un bebe turquoise gonfle les joues, son oeuf s'envole
    E = vop_oeuf((0, 0, .40), (.35, .35, .43)); Z = .60; n = 26; c = P('coquille')
    def an(z, k, dz=0): return [(C(a) * k * r, S(a) * k * r, zz) for a, zz, r in ((6.2832 * j / n, zz, .35 * math.sqrt(max(0, 1 - ((zz - .40) / .43) ** 2)) * (1 - .10 * fao_doux(.40, .75, zz))) for j, zz in ((j, z + dz * (1 if j % 2 else -.6) * (1 + .35 * S(j * 2.1))) for j in range(n)))]
    T = [-.02, .0, .05, .12, .20, .29, .38, .46, .53]; R = [an(z, 1, 0) for z in T] + [an(Z, 1.0, .042), an(Z + .006, .955, .042), an(Z - .02, .90, .03), an(.50, .90)]; K = [FAO_ABRI] * 2 + [mix(lin(FAO_ABRI), lin('#fff2df'), i / 4) for i in range(1, 5)] + ['#fff2df'] * 3 + ['#fff8ec', '#fff8ec', '#e8b89a', '#a8645a']; deo_peau(c, R, K)
    for a, z, r in ((-1.95, .40, .078), (-1.10, .30, .062), (-1.42, .16, .055), (-.45, .44, .070), (-.35, .20, .055), (.45, .33, .075), (1.25, .45, .060), (1.35, .20, .066), (2.1, .33, .070), (2.75, .18, .058), (2.95, .44, .064), (3.75, .24, .072)): p, m = vop_colle(E, (C(a) * .36, S(a) * .36, z)); c.boule(p, (r, r * 1.08, r * .16), FAO_CORAIL, rot=vop_vers(m), sub=2)
    b = P('bebe', 0, 0, .62); H = vop_union([vop_oeuf((0, 0, .735), (.225, .205, .185)), vop_oeuf((0, .02, .56), (.23, .22, .16))], .10); vop_sculpte(b, H, (-.29, -.29, .40), (.29, .29, .96), .036, '#48d6cb', bas='#1fa3ad', peint=lambda p, n: ('#d9fff2', fao_doux(.10, -.10, max((p.x / .17) ** 2 + ((p.z - .70) / .13) ** 2 - 1, p.y * 4))))
    fao_visage(b, H, 0, .785, .092, .060, reg=(0, .15))
    Q = vop_oeuf((.015, .02, .795), (.205, .192, .200)); T = [(.862, 1), (.875, 1), (.91, 1), (.95, 1), (.98, 1), (.992, 1)]   # son chapeau de coquille
    deo_peau(b, [[(.015 + C(a) * r * .205, .02 + S(a) * r * .192, z + dz) for a, dz in ((6.2832 * q / 20, (.024 if q % 2 else -.016) * (i < 2)) for q in range(20))] for i, (z, r) in enumerate((z, math.sqrt(1 - ((z - .795) / .2) ** 2)) for z, _ in T)], ['#fff2df'] * 6)
    for a, z in ((-1.9, .935), (-.8, .945), (.6, .93), (2.6, .94)): p, n = vop_colle(Q, (.015 + C(a) * .15, .02 + S(a) * .15, z)); b.boule(p, (.034, .034, .008), FAO_CORAIL, rot=vop_vers(n), sub=2)
    for x in (-1, 1): b.boule((x * .165, -.215, .605), (.062, .050, .040), '#48d6cb', bas='#1fa3ad', sub=2)   # ses pattes tiennent le bord
    j = P('joues', 0, -.2, .72)
    for x in (-1, 1): j.boule((x * .110, -.172, .690), (.090, .070, .080), '#ff9aa0', sub=3); j.boule((x * .132, -.236, .718), (.020, .009, .014), '#ffe0da', sub=1, rot=(0, 0, x * .5))
    j.tube([(0, -.17, .690), (0, -.228, .694)], [.034, .042], FAO_JAUNE, bas=FAO_OCRE, n=12, sub=1); j.boule((0, -.262, .694), (.026, .009, .028), '#7c2230', sub=2)
    f = P('ficelle'); f.tube([(0, 0, .03), (.012, -.01, -.06), (-.014, .006, -.14), (.016, 0, -.21), (.004, 0, -.25)], [.013] * 5, '#ffc93b', bas=FAO_OCRE, n=6, sub=3); f.boule((0, -.01, -.022), (.036, .034, .030), '#ffc93b', sub=2)
    for x in (-1, 1): f.tube([(0, -.01, -.022), (x * .07, -.02, .018), (x * .125, -.02, -.004), (x * .085, -.015, -.048), (0, -.01, -.026)], [.012] * 5, '#ffc93b', bas=FAO_OCRE, n=6, sub=3)
    f.boule((.004, 0, -.25), .022, FAO_CORAIL, sub=2); return [c, b, j, f]
@modele
def moulinet(): # la roue de plumes, face vers -Y
    b = P('roue')
    for i in range(8):
        a = i * .7854; u = V((S(a), 0, C(a))); x = V((C(a), 0, -S(a))); J = i % 2 == 0
        fao_plume(b, u * .06, u, V((0, -1, 0)) + x * .32, .85, .262, [(.16, FAO_CREME), (.62, FAO_JAUNE if J else FAO_CORAIL), (.76, FAO_CREME), (2, FAO_CORAIL if J else FAO_JAUNE)], e=.030, m=12, axe=FAO_OCRE if J else FAO_FRAMB, biais=.10, creux=.20, large=.66, pied=.22)
    b.cyl((0, .10, 0), .15, .17, .17, FAO_BOISC, rot=(math.pi / 2, 0, 0), n=20, bas=FAO_BOIS); fao_noeud(b, (0, -.055, 0), .165, .030, FAO_BOIS, axe=(0, 1, 0), k=20)
    F = vop_oeuf((0, -.055, 0), (.155, .075, .155)); b.boule((0, -.055, 0), (.155, .075, .155), '#f0b48f', sub=3); b.boule((0, -.150, -.012), (.052, .056, .048), FAO_CORAIL, sub=3)
    for x in (-1, 1): p, n = deo_face(F, x * .062, .048); b.boule(p, (.018, .012, .026), FAO_ENCRE, sub=2); b.boule(p + V((.006, -.011, .010)), .007, '#ffffff', sub=1); deo_joue(b, F, x * .100, -.012, .024)
    deo_arc(b, F, 0, -.068, .040, .024, .008, '#7c2230', n=5); return [b]
def fao_poteau(b, pts, rs, n=11, noeuds=()): # bois noueux
    b.tube(pts, rs, FAO_BOISC, bas=FAO_BOISB, n=n, sub=3, bruit=.03, freq=2.2, haut=(0, 1, 0))
    for p, d, r in noeuds: q = V(p); u = V(d).normalized(); b.boule(q, (r, r, r * .30), '#e8ae8c', rot=vop_vers(u), sub=2); b.boule(q + u * r * .16, (r * .5, r * .5, r * .22), FAO_BOISB, rot=vop_vers(u), sub=1)
def fao_corde(b, p, axe, r, e, k, col=FAO_CORDE, pas=None): # quelques tours de corde serres
    u = V(axe).normalized()
    for i in range(k): dep_anneau(b, V(p) + u * (i - (k - 1) / 2) * (pas or e * 1.7), u + V((.06 * (-1) ** i, .05, 0)), r, e, col if i % 2 == 0 else mix(lin(col), lin(FAO_OCRE), .45), k=16, n=6)
def fao_pied(b, x, y, r, g): # touffe d'herbe menthe au pied d'un poteau
    q = random.Random(g)
    for i in range(11): a = i * .571 + q.uniform(-.2, .2); fao_meche(b, (x + C(a) * r * 1.1, y + S(a) * r * 1.1, -.05), (C(a) * .55, S(a) * .55, 1), q.uniform(.26, .46), .055, [FAO_EAU, FAO_MENTHE][i % 2], bout=FAO_JAUNE, vers=(C(a) * .10 + .05, S(a) * .10, -.05))
@modele
def potence(): # poteau de 4.6 m et son bras ; la roue s'accroche en (0, -1.8, 4.4)
    b = P('potence'); fao_poteau(b, [(0, 0, -.3), (.05, .03, 1.0), (-.05, .04, 2.3), (.04, .03, 3.5), (0, .02, 4.45)], [.21, .17, .155, .15, .15], noeuds=[((.14, -.10, 1.35), (.8, -.6, .1), .085), ((-.19, -.04, 2.6), (-1, -.3, 0), .070), ((.03, -.13, 3.25), (0, -1, 0), .075)])
    b.tube([(0, .32, 4.33), (0, -.2, 4.42), (0, -.95, 4.47), (0, -1.66, 4.40)], [.10, .115, .10, .085], FAO_BOISC, bas=FAO_BOIS, n=10, bruit=.02, freq=3); b.tube([(.01, -.08, 3.45), (0, -.50, 3.78), (0, -.98, 4.40)], [.085, .075, .070], FAO_BOISC, bas=FAO_BOIS, n=9)
    fao_corde(b, (0, -.02, 4.40), (0, 1, .15), .165, .036, 2, pas=.24); fao_corde(b, (0, .02, 4.18), (0, 0, 1), .175, .036, 3); fao_corde(b, (0, -.93, 4.43), (0, 1, 0), .125, .030, 3); fao_corde(b, (.01, -.10, 3.50), (0, .3, 1), .19, .034, 2)
    b.cyl((0, -1.62, 4.4), .20, .20, .09, FAO_JAUNE, rot=(math.pi / 2, 0, 0), n=18, bas=FAO_OCRE); b.cyl((0, -1.70, 4.4), .13, .11, .07, FAO_BOISC, rot=(math.pi / 2, 0, 0), n=14); b.tube([(0, -1.74, 4.4), (0, -1.80, 4.4)], [.05, .045], FAO_BOISB, n=8, sub=1)
    for i, (x, l) in enumerate(((-.30, .34), (0, .44))): fao_plume(b, (0, .30, 4.33), (x, 1, .15 + .35 * i), (1, 0, .2), l, .085, [(.6, [FAO_TURQ, FAO_JAUNE][i]), (2, FAO_CREME)], m=6, cotes=4)   # deux plumes au bout du bras
    fao_pied(b, 0, 0, .21, 1); return [b]
@modele
def potencebasse(): # petit pied derriere une roue basse ; moyeu a 1.3
    b = P('potence'); y = .35; b.tube([(.02, y, -.2), (-.02, y, .5), (0, y, 1.36)], [.095, .080, .078], FAO_BOISC, bas=FAO_BOISB, n=9, sub=3, bruit=.015, freq=4, haut=(0, 1, 0))
    for x in (-1, 1): # deux perches croisees, comme une tente
        b.tube([(x * .62, y + .02 + x * .06, -.12), (x * .30, y + x * .07, .62), (-x * .02, y + x * .08, 1.28), (-x * .20, y + x * .09, 1.62)], [.070, .062, .055, .045], [FAO_BOISC, '#c07f70'][x > 0], bas=FAO_BOISB, n=8, sub=2, haut=(0, 1, 0)); b.boule((-x * .205, y + x * .09, 1.63), .062, [FAO_JAUNE, FAO_CORAIL][x > 0], sub=2)
    b.tube([(-.46, y - .10, .40), (0, y - .115, .43), (.46, y - .10, .40)], [.050, .046, .050], FAO_BOISC, bas=FAO_BOIS, n=8, sub=2); fao_corde(b, (0, y - .02, .425), (1, .0, .5), .13, .024, 2)
    b.tube([(0, y + .14, 1.3), (0, .16, 1.3), (0, .06, 1.3)], [.070, .075, .062], FAO_BOISC, bas=FAO_BOIS, n=9); b.tube([(0, .10, 1.3), (0, .0, 1.3)], [.045, .042], FAO_BOISB, n=8, sub=1); fao_corde(b, (0, y, 1.20), (.1, 0, 1), .155, .028, 3); fao_corde(b, (0, y - .12, 1.3), (0, 1, 0), .095, .022, 2); fao_pied(b, 0, y, .10, 3); return [b]
def fao_toron(b, pts, r, tours, col, creux, sub=3, H=(0, 1, 0), n=5): # corde a trois brins tournes ; H : l'axe perpendiculaire a la courbe
    A = [p for p, w in vop_courbe(pts, [1] * len(pts), sub)]; m = len(A) - 1; H = V(H)
    for q in range(3):
        L = []
        for i, p in enumerate(A): t = (A[min(i + 1, m)] - A[max(i - 1, 0)]).normalized(); x = t.cross(H).normalized(); y = x.cross(t); a = q * 2.0944 + i / m * tours * 6.2832; L.append(p + (x * C(a) + y * S(a)) * r * .52)
        b.tube(L, [r * .56] * len(L), col if q else '#e9e2f1', bas=creux, n=n, sub=1, haut=tuple(H))
@modele
def cagevent(): # bouton de fleur en branches de craie ; le jeu ouvre les petales
    L = []; q = random.Random(5)
    for i in range(6):
        a = i * math.pi / 3; r, t = V((C(a), S(a), 0)), V((-S(a), C(a), 0)); b = P('petale%d' % i, 2.0 * C(a), 2.0 * S(a), 0); Z = V((0, 0, 1))
        def pt(d, z, o=0): return r * d + t * o + Z * z
        A = [(2.0, -.12), (2.15, .70), (2.20, 1.75), (2.00, 2.85), (1.46, 3.85), (.68, 4.62), (.13, 5.0)]; b.tube([pt(d, z) for d, z in A], [(.13, .26), (.13, .42), (.13, .58), (.125, .60), (.11, .46), (.09, .26), (.06, .10)], FAO_CRAIE, bas='#d9c6e0', n=10, haut=t, sub=2, bruit=.035, freq=1.5)
        b.tube([pt(d + .125, z) for d, z in ((2.10, .35), (2.20, 1.7), (2.01, 2.8), (1.49, 3.78), (.76, 4.54))], [.02, .040, .042, .034, .014], '#d3bfe0', n=5, sub=2)
        for k, (d, z, w, l) in enumerate(((2.12, .62, .34, .46), (2.18, 1.22, .46, .52), (2.20, 1.86, .53, .54), (2.12, 2.48, .55, .50), (1.94, 3.06, .52, .44), (1.66, 3.56, .43, .36))): # le bord est une frange de plumes de craie
            for o in (-1, 1):
                if (i, o) in ((4, 1), (5, -1)) and k in (1, 2): continue   # la place des noeuds
                fao_plume(b, pt(d - .02, z, o * w * .80), t * o * .95 + Z * .62 - r * (.02 + .09 * k), r, l + .12, .165, [(.60, FAO_CRAIE), (.72, FAO_ROSE), (2, '#ff9dbb')], e=.035, m=7, creux=-.15, courbe=.06, large=.62, pied=.5, cotes=4)
        for o, z in ((-1, 2.15), (1, .95)): # une brindille en crosse de chaque cote
            if (i, o) == (5, -1) or (i, o) == (4, 1): continue
            b.tube([pt(2.12, z, o * .40), pt(2.20, z + .22, o * .74), pt(2.16, z + .52, o * .84), pt(2.14, z + .58, o * .66), pt(2.15, z + .44, o * .66)], [.065, .050, .040, .034, .034], FAO_CRAIEB, n=6, sub=2)
        for o in (-1, 1): b.tube([pt(2.08, .45, o * .20), pt(2.10, .15, o * .36), pt(2.14, -.10, o * .56)], [.14, .12, .07], FAO_CRAIEB, bas='#c9b6d6', n=7, sub=2)
        fao_plume(b, pt(.16, 4.92), r * .9 + Z * .9, r * -.6 + Z * .6, .34, .10, [(.6, FAO_CRAIE), (2, '#d8cbe6')], m=5, cotes=4, courbe=.3); L.append(b)
    for n, x in (('A', .75), ('B', -.75)): # gros noeuds de corde boudeurs
        O = V((x, -2.1, 1.6)); b = P('noeud' + n, *O); W, G = '#ffffff', '#c9bada'
        for o in (-1, 1): # deux boucles et deux bouts, comme un lacet
            fao_toron(b, [O + V((o * .10, .05, .06)), O + V((o * .30, .03, .27)), O + V((o * .52, .02, .25)), O + V((o * .54, .03, .02)), O + V((o * .32, .04, -.06)), O + V((o * .10, .05, -.02))], .092, 3.2 * o, W, G, sub=3); fao_toron(b, [O + V((o * .10, .04, -.15)), O + V((o * .28, -.02, -.29)), O + V((o * .36, .0, -.45))], .082, 1.2 * o, W, G, sub=3)
            b.boule(O + V((o * .375, 0, -.47)), (.105, .105, .095), W, bas=G, sub=2)
        Q = vop_oeuf(O + V((0, -.03, .0)), (.30, .26, .27)); vop_sculpte(b, Q, O - V((.42, .42, .40)), O + V((.42, .36, .40)), .068, W, bas='#e3d8ee')
        for o in (-1, 1): fao_toron(b, [O + V((o * (.225 + .03 * S(t)), .03 + C(t) * .235, S(t) * .235)) for t in (q * .5236 for q in range(13))], .072, 5 * o, W, G, sub=1, H=(1, 0, 0))   # la corde le serre des deux cotes
        for o in (-1, 1):
            p, m = deo_face(Q, O.x + o * .095, O.z + .035); b.boule(p, (.036, .020, .044), FAO_ENCRE, sub=2); b.boule(p + V((.010, -.018, .016)), .012, '#ffffff', sub=1); deo_joue(b, Q, O.x + o * .175, O.z - .045, .042, '#ff9fae')
            b.tube([deo_face(Q, O.x + o * .040, O.z + .098)[0] + V((0, -.012, 0)), deo_face(Q, O.x + o * .160, O.z + .128)[0] + V((0, -.012, 0))], [.022, .016], '#7a5f96', n=6, sub=2)
        deo_arc(b, Q, O.x, O.z - .085, .060, -.045, .015, '#7c2230'); L.append(b)
    return L
@modele
def ventnoue(): # le Grand Vent plie comme un mouchoir ; blanc, le jeu le teinte
    m = P('mouchoir', 0, 0, .7); E = vop_oeuf((0, 0, .57), (.70, .67, .57)); n = 40; R, K = [], []; O2, ZZ = lin('#c9c2d6'), lin('#ffffff')
    for i in range(20):
        t = i / 19; z = 1.24 * (1 - C(t * math.pi * .93)) / (1 - C(math.pi * .93)); r = math.sqrt(max(0, 1 - ((z - .57) / .57) ** 2)) if z < .82 else 0; r0 = math.sqrt(1 - (.25 / .57) ** 2)
        if z >= .82: q = (z - .82) / .42; r = r0 + (.17 - r0) * (q * 1.55 - .55 * q * q if q < 1 else 1)
        a0 = .30 * fao_doux(.78, 1.10, z) + .015; ring, k = [], []
        for j in range(n): a = 6.2832 * j / n; f = C(a * 8 + 3.1416 + .5 * S(a * 2)); g = max(.02, r) * (1 + a0 * .55 * f) ; ring.append((C(a) * g * .70, S(a) * g * .67, z)); k.append(mix(ZZ, O2, a0 * 3.2 * max(0, -f) + .75 * fao_doux(.30, 0, z)))
        R.append(ring); K.append(k)
    deo_peau(m, R, None, peint=lambda i, j: K[i][j] if j < n else K[i][0])
    for x in (-1, 1): deo_arc(m, E, x * .215, .60, .105, .075, .019, FAO_ENCRE); deo_joue(m, E, x * .365, .475, .078, '#ffb9c4'); [m.tube([deo_face(E, x * (.215 + d), .565 + abs(d) * .15)[0], deo_face(E, x * (.225 + d * 1.35), .515 + abs(d) * .30)[0] + V((0, -.012, 0))], [.011, .006], FAO_ENCRE, n=5, sub=1) for d in (-.045, .035, .095)]
    deo_arc(m, E, 0, .445, .062, .040, .015, '#7c2230')
    b = P('bouts', 0, 0, 1.2); b.boule((0, 0, 1.225), (.205, .195, .135), '#ffffff', bas='#d9d2e4', sub=3, bruit=.02, freq=6)
    for x in (-1, 1): # deux grandes boucles et deux coins qui retombent
        b.tube([(x * .10, 0, 1.24), (x * .34, -.03, 1.46), (x * .60, -.04, 1.52), (x * .70, -.02, 1.34), (x * .52, 0, 1.18), (x * .12, 0, 1.19)], [(.050, .10), (.048, .17), (.046, .21), (.046, .21), (.048, .16), (.05, .09)], '#ffffff', bas='#ddd6e8', n=10, haut=(0, 1, 0), sub=4)
        fao_plume(b, (x * .06, -.10, 1.24), (x * .62, -.70, -.12 if x > 0 else .02), (0, -.35, 1), .50, .135, [(2, '#ffffff')], e=.035, m=8, courbe=-.55, large=.45, pied=.5, creux=.25); fao_plume(b, (x * .05, .08, 1.28), (x * .35, .45, 1), (0, -1, .4), .36, .12, [(2, '#f3eff8')], e=.035, m=8, courbe=.25, large=.45, pied=.5, creux=.25)
    return [m, b]
def fao_galet(): return deo_coupe(vop_union([vop_oeuf((0, 0, 1.22), (1.2, 1.17, 1.72)), vop_oeuf((0, 0, .85), (1.17, 1.14, .95))], .1), 0, 2.6, .34)
@modele
def galetboudeur(): # lourd parce qu'il boude ; ou l'inverse. Trois visages, le jeu en montre un
    F = fao_galet(); b = P('corps')
    def peau(p, n):
        z = p.z + .07 * S(p.x * 2.2 + 1) + .05 * S(p.y * 3); k = max(fao_doux(.16, .04, abs(z - 2.16)), fao_doux(.13, .03, abs(z - .42)))
        return ('#ffdcc8', k) if k > .02 else (FAO_MENTHE, fao_doux(-.05, .12, noise.noise(p * 2.2 + V((3, 1, 0))) - (2.60 - p.z) * .9)) if p.z > 2.3 else None
    vop_sculpte(b, F, (-1.48, -1.48, -.27), (1.48, 1.48, 2.90), .142, '#f0889f', bas='#c4577f', peint=peau)
    for x in (-1, 1):
        deo_joue(b, F, x * .66, 1.12, .205, FAO_CREME, sub=2); b.boule((x * .46, -.98, .13), (.30, .34, .16), '#e8738f', bas='#b04a74', sub=3)
        for q in (-1, 0, 1): b.boule((x * .46 + q * .165, -1.27 + abs(q) * .05, .115), (.095, .095, .10), '#ffc9b8', sub=2)
    for a, z, r in ((.2, 1.5, .10), (.55, .95, .13), (2.6, 1.3, .12), (3.0, 1.75, .09), (1.6, 1.1, .13)): p, n = vop_colle(F, (C(a) * 1.2, S(a) * 1.2, z)); b.boule(p, (r, r * 1.2, r * .25), '#d96a8c', rot=vop_vers(n), sub=2)
    M = [P(n) for n in ('boude', 'sourit', 'dort')]; B, H, D = M
    for x in (-1, 1):
        deo_oeil(B, F, x * .33, 1.42, .165, reg=(-x * .10 + .25, -.12), sub=2); p = [deo_face(F, x * u, z)[0] + V((0, -.075, 0)) for u, z in ((.12, 1.50), (.30, 1.62), (.55, 1.72))]; B.tube(p, [.055, .075, .045], FAO_PRUNE, n=8, sub=3)
        deo_oeil(H, F, x * .34, 1.44, .19, reg=(-x * .06, .12), sub=2); deo_arc(H, F, x * .36, 1.80, .14, .09, .034, FAO_PRUNE)
        deo_arc(D, F, x * .35, 1.42, .17, .12, .034)
        for d in (-.10, .0, .10): D.tube([deo_face(F, x * .35 + d, 1.365 + abs(d) * .5)[0], deo_face(F, x * .35 + d * 1.5, 1.275 + abs(d) * .6)[0] + V((0, -.02, 0))], [.017, .008], FAO_ENCRE, n=5, sub=1)
    p = [deo_face(F, u, z)[0] for u, z in ((-.24, .93), (-.12, 1.03), (.02, 1.055), (.16, 1.02), (.25, .90))]; B.tube(p, [.020, .036, .040, .036, .020], '#7c2230', n=7, sub=3); q, n = deo_face(F, .01, .945); B.boule(q, (.135, .055, .050), '#ffa79c', sub=2)
    fao_bouche(H, F, 0, 1.06, .22, .19); q, n = deo_face(F, .03, 1.03); D.boule(q, (.085, .040, .095), '#7c2230', sub=2); return [b] + M
@modele
def chapeauvent(): # le chapeau du Bouchon : mousse sur trois vieilles planches
    b = P('chapeau')
    for i, (y, l) in enumerate(((-.86, .86), (-.43, 1.18), (0, 1.28), (.43, 1.18), (.86, .86))): b.bloc((.03 * (-1) ** i, y, .10 + .012 * (i % 2)), (l * 2, .41, .17), [FAO_BOISC, '#bf7d6c', '#dba085'][i % 3], bas=FAO_BOISB, biseau=.07, bruit=.03, freq=2.5, rot=(0, 0, .02 * (-1) ** i))
    M = vop_union([vop_oeuf((0, 0, .20), (.92, .90, .20)), vop_oeuf((-.35, -.25, .30), (.45, .42, .18)), vop_oeuf((.38, .10, .27), (.46, .50, .20)), vop_oeuf((-.10, .45, .26), (.45, .36, .18)), vop_oeuf((.25, -.55, .22), (.36, .30, .15)), vop_oeuf((-.80, .20, .20), (.28, .26, .13))], .10)
    vop_sculpte(b, vop_moins(M, lambda p: p.z - .17, .02), (-1.3, -1.2, 0), (1.3, 1.2, .72), .105, '#b9efb8', bas='#4fae93', peint=lambda p, n: ('#e6f7a8', fao_doux(.1, .45, noise.noise(p * 3.2)) * .8))
    for x, y in ((-.62, -.62), (.70, -.30), (.62, .62), (-.45, .72)): p, n = vop_colle(M, (x, y, .3)); b.boule(p, (.12, .11, .09), '#9fe4b0', bas='#4fae93', sub=2)
    b.tube([(-.30, -.05, .44), (-.24, -.08, .54), (.02, -.10, .59), (.28, -.10, .54), (.34, -.08, .42)], [.045] * 5, FAO_CORDE, bas=FAO_OCRE, n=8, sub=3, haut=(0, 1, 0))   # sa poignee de corde
    for x, y, c in ((-.46, -.52, FAO_JAUNE), (.48, -.42, FAO_CORAIL), (.10, .46, FAO_BLANC)): # trois fleurettes
        p, n = vop_colle(M, (x, y, .5)); b.boule(p + n * .035, (.040, .040, .030), FAO_OCRE if c != FAO_JAUNE else FAO_CORAIL, sub=1)
        for k in range(5): a = k * 1.2566; b.boule(p + n * .02 + V((C(a) * .062, S(a) * .062, 0)), (.040, .040, .018), c, rot=vop_vers(n), sub=1)
    return [b]

# ---- petites betes
@modele
def oisillon(): # bebe pteroplume, un pompon a bec
    Y, YB, YC = '#ffe04a', '#ffb52e', '#fff3b0'; q = random.Random(4); c = P('corps'); O = V((0, .02, .165)); c.boule(O, (.150, .150, .130), Y, bas=YB, sub=3)
    for i, d in enumerate(dep_boules(46, 1, haut=.95, bas=-.75)): fao_meche(c, O + V((d.x * .132, d.y * .132, d.z * .112)), d + V((0, .1, -.35)), q.uniform(.045, .062), .034, YC if d.y < -.35 and d.z < .5 else Y, bout=YC, n=4)
    for i, x in enumerate((-.5, 0, .5)): fao_plume(c, (0, .13, .19), (x, 1, .55), (0, -.4, 1), .13, .035, [(.55, Y), (2, [FAO_CORAIL, FAO_TURQ, FAO_CORAIL][i])], e=.010, m=5, cotes=4)
    for x in (-1, 1):
        c.tube([(x * .06, .0, .06), (x * .065, -.01, .022)], [.017, .017], FAO_CORAIL, n=6, sub=1)
        for k in (-1, 0, 1): c.tube([(x * .065, -.005, .018), (x * .065 + k * .032, -.070 + abs(k) * .012, .015)], [.016, .015], FAO_CORAIL, n=5, sub=1)
    t = P('tete', 0, -.03, .3); O = V((0, -.045, .365)); H = vop_oeuf(O, (.130, .120, .112)); t.boule(O, (.130, .120, .112), Y, bas='#ffcf3a', sub=3)
    for d in dep_boules(40, 1, haut=.98, bas=-.6):
        if d.y > -.25: fao_meche(t, O + V((d.x * .115, d.y * .106, d.z * .098)), d + V((0, .25, 0)), q.uniform(.035, .052), .030, Y, bout=YC, n=4)
    for x in (-1, 1): deo_oeil(t, H, x * .058, .385, .036, reg=(-x * .1, .12), sub=2); deo_joue(t, H, x * .092, .335, .024, '#ff9a8a')
    t.tube([(0, -.150, .352), (0, -.195, .348), (0, -.232, .338)], [(.036, .022), (.026, .017), .006], FAO_CORAIL, n=8, sub=2); t.tube([(0, -.148, .334), (0, -.196, .330)], [(.026, .012), (.012, .008)], '#d9486e', n=7, sub=1)
    for i, (x, l) in enumerate(((-.45, .075), (0, .105), (.45, .075))): fao_plume(t, (x * .05, -.03, .462), (x, .30, 1), (0, -1, .3), l, .024, [(.5, FAO_JAUNE), (2, FAO_CORAIL)], e=.010, m=5, cotes=4)
    L = [c, t]
    for n, x in (('G', 1), ('D', -1)): # moignons d'ailes, comme deux petites mains
        a = P('aile' + n, x * .15, 0, .24)
        for i, (z, l) in enumerate(((.35, .115), (-.15, .120), (-.65, .100))): fao_plume(a, (x * .125, 0, .24), (x, -.12, z), (x * .2, -1, .2), l, .038, [(.5, Y), (.8, YC), (2, FAO_CORAIL)], e=.012, m=5)
        L.append(a)
    return L
@modele
def ebouriffe(): # boule de poussiere grognonne ; blanc, le jeu le grise
    O = V((0, 0, .45)); q = random.Random(8); c = P('corps', *O); c.boule(O, .30, '#d9d5e2', sub=3)
    for i, d in enumerate(dep_boules(96, 1)):
        f = d.y < -.55 and abs(d.x) < .62 and -.45 < d.z < .55; l = .075 if f else q.uniform(.13, .20); fao_meche(c, O + d * .265, d + V((q.uniform(-.3, .3), q.uniform(-.3, .3), q.uniform(-.2, .3))), l, .078 if not f else .070, ['#ffffff', '#f2eff7', '#e6e1ee'][i % 3], bout='#ffffff', vers=(q.uniform(-.05, .05), 0, .05))
    y = P('yeux', *O); F = vop_oeuf(O, (.345, .345, .335))
    for x in (-1, 1):
        deo_oeil(y, F, x * .115, .505, .092, reg=(-x * .22, -.05)); p = [deo_face(F, x * u, z)[0] + V((0, -.040, 0)) for u, z in ((.030, .555), (.115, .605), (.215, .650))]; y.tube(p, [.026, .034, .018], '#5a4a72', n=7, sub=3); deo_joue(y, F, x * .205, .395, .036, '#ffb0b8')
    y.tube([deo_face(F, u, z)[0] for u, z in ((-.075, .335), (-.035, .362), (0, .345), (.040, .366), (.080, .330))], [.009, .014, .015, .014, .009], '#7c2230', n=6, sub=3); L = [c, y]
    for n, x in (('G', .16), ('D', -.16)):
        j = P('jambe' + n, x, 0, .12); j.tube([(x * .85, 0, .20), (x, -.01, .05)], [.030, .032], FAO_CORAIL, n=7, sub=1)
        for k in (-1, 0, 1): j.tube([(x, 0, .034), (x + k * .062, -.105 + abs(k) * .02, .030)], [.032, .030], FAO_CORAIL, bas='#d9486e', n=6, sub=1)
        L.append(j)
    return L
@modele
def chardon(): # il chatouille les oeufs : « pop ! »
    b = P('boule'); O = V((0, 0, 0)); q = random.Random(2); F = vop_oeuf(O, (.40, .40, .39)); b.boule(O, (.40, .40, .39), FAO_MENTHE, bas='#62c9a6', sub=3)
    for i, d in enumerate(dep_boules(44, 1)): # crochets mous
        if d.y < -.45 and abs(d.x) < .68 and -.50 < d.z < .52: continue
        p = d * .385; t = d.cross(V((0, 0, 1))).normalized() if abs(d.z) < .95 else V((1, 0, 0)); b.tube([p, p + d * .085, p + d * .120 + t * .030, p + d * .095 + t * .062], [.036, .022, .019, .017], '#b78cf0', bas='#9a6fe0', n=5, sub=2); b.boule(p, (.050, .050, .022), '#7fd6b4', rot=vop_vers(d), sub=1)
    for i in range(9): a = i * .698; fao_plume(b, (C(a) * .08, S(a) * .08, .36), (C(a) * .55, S(a) * .55, 1), (-C(a), -S(a), .5), .15, .040, [(.4, FAO_MENTHE), (2, ['#c9a2ff', '#ff9fd0'][i % 2])], e=.012, m=5, cotes=4)
    for x in (-1, 1): deo_arc(b, F, x * .135, .075, .060, -.052, .015); deo_joue(b, F, x * .225, -.035, .050, '#ff9fb4')   # il rit, les yeux plisses
    fao_bouche(b, F, 0, -.055, .070, .075)
    r = P('branche'); r.tube([(0, .33, .10), (0, .60, .20), (.05, 1.0, .33), (-.02, 1.35, .42), (0, 1.62, .55)], [.050, .052, .058, .070, .085], '#6fbf8f', bas='#3f8f7a', n=9, sub=3)
    for y, z, x, k in ((.72, .24, 1, .30), (1.02, .34, -1, .34), (1.30, .40, 1, .28)): fao_plume(r, (0, y, z), (x, .25, .35), (0, -.4, 1), k, .085, [(.35, '#6fbf8f'), (2, FAO_MENTHE)], e=.02, m=7, courbe=-.25)
    r.boule((0, .37, .11), (.10, .06, .10), '#6fbf8f', sub=2); r.boule((.05, .98, .30), (.045, .05, .05), '#c9a2ff', sub=1); return [b, r]
@modele
def caillouballon(): # le petit caillou tout content de son voyage
    F = vop_union([vop_oeuf((0, 0, .175), (.225, .185, .175)), vop_oeuf((-.075, .02, .28), (.130, .125, .135)), vop_oeuf((.10, .02, .20), (.125, .13, .12))], .07); b = P('caillou')
    def peau(p, n): z = p.z + .22 * p.x + .02 * S(p.x * 14); return ('#e5809a', fao_doux(.036, .014, abs(z - .335))) if z > .28 else ('#e5809a', .8 * fao_doux(.030, .012, abs(z - .055)))
    vop_sculpte(b, F, (-.33, -.30, -.10), (.33, .30, .52), .040, '#ffe3cc', bas='#e8a98f', peint=peau)
    for x in (-1, 1): deo_oeil(b, F, -.01 + x * .074, .222, .044, reg=(-x * .05, .20)); deo_joue(b, F, -.01 + x * .140, .150, .030, '#ff8fa0')
    fao_bouche(b, F, -.01, .143, .046, .046)
    for x, y, q in ((-.10, .02, .07), (-.03, .05, .055), (-.12, .08, .05)): p, n = vop_colle(F, (x, y, .42)); b.boule(p, (q, q, q * .55), '#a8e6c0', bas='#6fcfa8', rot=vop_vers(n), sub=2)   # son bonnet de mousse
    return [b]

# ---- cerfs-volants, cordes et barreaux
@modele
def cerfvolant(): # peaux cousues et bison d'enfant ; l'attache est en bas
    b = P('voile'); H, M, W = 1.6, 1.0, .6; T = {(1, 1): FAO_OCRE, (-1, 1): FAO_TURQ, (1, 0): FAO_TURQ, (-1, 0): FAO_CORAIL}; ZF = lambda x, z: -.075 * (1 - min(1, abs(x) / W)) - .02; Z_ = lambda x, z: ZF(x, z) - .05 * S(min(1, abs(z - M) / max(.01, (H - M if z > M else M) * (1 - min(1, abs(x) / W)))) * 3.1416) * (1 - min(1, abs(x) / W))
    for (sx, h), col in T.items(): # quatre peaux un peu gonflees ; bord de lacet
        A, B_, D = V((0, 0, M)), V((sx * W, 0, M)), V((0, 0, H if h else 0)); R = []
        for k in range(7):
            u = k / 6; P0 = A.lerp(B_, u); P1 = D.lerp(B_, u); R.append([P0.lerp(P1, w) for w in (0, .25, .5, .75, 1)])
        V2 = [[[b.bm.verts.new((p.x, ZF(p.x, p.z) + e - .05 * S(min(1, w) * 3.1416) * (1 - k / 6), p.z)) for p, w in zip(r, (0, .25, .5, .75, 1))] for k, r in enumerate(R)] for e in (0, .028)]
        for g in V2:
            for a, c in zip(g, g[1:]):
                for q in range(4): b.bm.faces.new((a[q], a[q + 1], c[q + 1], c[q]))
        for (i0, j0), (i1, j1) in [((k, 4), (k + 1, 4)) for k in range(6)] + [((k, 0), (k + 1, 0)) for k in range(6)] + [((0, k), (0, k + 1)) for k in range(4)]: b.bm.faces.new((V2[0][i0][j0], V2[0][i1][j1], V2[1][i1][j1], V2[1][i0][j0]))
        b.fin([v for g in V2 for r in g for v in r], col, bruit=0)
    E_ = [(0, 0, 0), (W, 0, M), (0, 0, H), (-W, 0, M), (0, 0, 0)]
    for p, q in zip(E_, E_[1:]): b.tube([V(p) + V((0, ZF(p[0], 0), 0)), V(p).lerp(V(q), .5) + V((0, ZF(W / 2, 0), 0)), V(q) + V((0, ZF(q[0], 0), 0))], [.026] * 3, FAO_CREME, bas=FAO_ABRI, n=6, sub=2)
    b.tube([(0, .0, -.04), (0, .0, .8), (0, .0, H + .05)], [.024] * 3, FAO_BOISC, n=7, sub=1, haut=(0, 1, 0)); b.tube([(-W - .04, .02, M), (0, .01, M), (W + .04, .02, M)], [.022] * 3, FAO_BOISC, n=7, sub=1)
    for k in range(7): z = .14 + k * .22; b.tube([(-.040, Z_(0, z) - .006, z - .028), (.040, Z_(0, z) - .006, z + .028)], [.012, .012], FAO_CREME, n=5, sub=1)
    for k in range(-2, 3):
        if k: b.tube([(k * .19 - .02, ZF(k * .19, 0) - .016, M - .045), (k * .19 + .02, ZF(k * .19, 0) - .016, M + .045)], [.012, .012], FAO_CREME, n=5, sub=1)
    def g(x, z, rx, rz, rot=0, y=0): b.boule((x, min(Z_(x + u * rx * .8, z + w * rz * .8) for u in (-1, 0, 1) for w in (-1, 0, 1)) + y * .6, z), (rx, .016, rz), FAO_PRUNE, rot=(0, rot, 0), sub=2)
    g(.02, .93, .20, .105, y=-.012); g(-.09, .99, .125, .115, y=-.016); g(-.235, .915, .080, .075, y=-.014); g(-.25, .845, .035, .050, y=-.010)   # le bison : bosse, tete, barbichette
    for x in (-.15, -.06, .09, .17): b.tube([(x, Z_(x, .87) - .006, .87), (x - .01, Z_(x, .745) - .006, .745)], [.022, .018], FAO_PRUNE, n=6, sub=1)
    b.tube([(.20, Z_(.2, .95) - .010, .96), (.27, Z_(.27, 1.03) - .010, 1.03), (.29, Z_(.29, .95) - .010, .97)], [.012, .012, .022], FAO_PRUNE, n=5, sub=2)
    for x in (-1, 1): b.tube([(-.235 + x * .035, Z_(-.24, .95) - .022, .975), (-.235 + x * .085, Z_(-.28, .95) - .016, 1.00), (-.235 + x * .080, Z_(-.28, 1.05) - .012, 1.05)], [.014, .013, .007], FAO_CREME, n=5, sub=2)
    b.boule((-.245, Z_(-.24, .91) - .026, .925), (.015, .008, .015), '#ffffff', sub=1)
    q = P('queue'); L = [V((.10 * S(k * 1.25) * min(1, k / 2), .0, -k * .1)) for k in range(12)]; q.tube(L, [.013] * 12, FAO_CORDE, n=5, sub=2, haut=(0, 1, 0))
    for i, k in enumerate((2, 5, 8, 11)): # noeuds papillon en ruban
        c = [FAO_JAUNE, FAO_CORAIL, FAO_TURQ, FAO_FRAMB][i]; p = L[k]; w = .17 - .012 * i
        for x in (-1, 1): fao_plume(q, p, (x, 0, .22 * (-1) ** i), (0, -1, 0), w, .070, [(2, c)], e=.014, m=5, large=.78, pied=.25, cotes=4)
        q.boule(p, (.034, .030, .034), FAO_CREME, sub=1)
    return [b, q]
@modele
def kitepiquet(): # baton tordu ou s'attache le fil
    b = P('baton'); b.tube([(.02, 0, -.15), (-.05, .01, .25), (.05, -.01, .60), (-.02, .01, .88), (.05, 0, 1.08)], [.062, .055, .050, .046, .038], FAO_BOISC, bas=FAO_BOISB, n=9, sub=3, haut=(0, 1, 0)); b.tube([(-.02, .0, .86), (-.10, -.02, .98), (-.12, -.02, 1.09)], [.034, .028, .020], FAO_BOISC, n=7, sub=2, haut=(0, 1, 0))
    fao_corde(b, (.03, 0, .70), (-.2, 0, 1), .064, .020, 5); b.tube([(.06, -.05, .69), (.13, -.09, .60), (.15, -.08, .45), (.11, -.09, .36)], [.012] * 4, FAO_CORDE, n=5, sub=2, haut=(0, 1, 0)); b.boule((.048, 0, .40), (.040, .055, .040), '#e8ae8c', sub=1)
    for i, x in enumerate((-.5, .6)): fao_plume(b, (.045, -.02, 1.04), (x, 0, 1), (0, -1, 0), .20, .045, [(.55, FAO_CREME), (2, [FAO_TURQ, FAO_CORAIL][i])], e=.012, m=6, cotes=4)
    fao_pied(b, 0, 0, .07, 5); return [b]
@modele
def filetnoeud(): # un metre de filet, raccord sur les quatre bords (96 sommets)
    b = P('filet'); r = .027; vs = []; cs = []
    for d in (1, -1):
        for k in (-.5, 0, .5): # une corde droite d'un bord a l'autre, coupee pile sur le bord
            u0, u1 = max(0, -k), min(1, 1 - k); p, q = V((u0, 0, u0 + k)), V((u1, 0, u1 + k)); t = (q - p).normalized(); x = V((-t.z, 0, t.x)); E_ = []
            for w, s_ in ((p, 0), (q, 1)):
                an = []
                for h in range(4): # le bout glisse le long de la corde jusqu'au bord vertical ou horizontal
                    o = [x, V((0, -1, 0)), -x, V((0, 1, 0))][h] * r; c = w + o; v = k <= 0 if s_ == 0 else k >= 0; bord = (1 if s_ else 0)
                    if k == 0: j = 0
                    elif (s_ == 0) == (k > 0): j = (bord - c.x) / t.x
                    else: j = (bord - c.z) / t.z
                    c = c + t * j; an.append(b.bm.verts.new(((c.x - .5) * d, c.y + d * .012, c.z))); vs.append(an[-1])
                E_.append(an)
            for h in range(4): b.bm.faces.new((E_[0][h], E_[0][(h + 1) % 4], E_[1][(h + 1) % 4], E_[1][h]))
            b.bm.faces.new(E_[0][::-1]); b.bm.faces.new(E_[1])
    b.fin(vs, FAO_CORDE)
    for x, z in ((-.25, .25), (.25, .25), (0, .5), (-.25, .75), (.25, .75), (-.5, .5), (0, 0), (-.5, 0)): # noeuds ; ceux du bord droit et du haut viennent du morceau voisin
        e = [b.bm.verts.new((x + p[0] * .062, p[1] * .055, z + p[2] * .062)) for p in ((1, 0, 0), (0, 0, 1), (-1, 0, 0), (0, 0, -1), (0, -1, 0), (0, 1, 0))]; cs += e
        for i in range(4): b.bm.faces.new((e[i], e[(i + 1) % 4], e[4])); b.bm.faces.new((e[(i + 1) % 4], e[i], e[5]))
    b.fin(cs, '#ffc06a', bas='#ff9a3c'); return [b]
@modele
def hersevent(): # un metre de grille, quatre de haut ; se repete en largeur et en hauteur
    b = P('barreaux'); W = ['#f4f0f6', '#cfc6d8', '#e6deee', '#f7eef4']
    for i, x in enumerate((-.25, .25)):
        R, K = [], []; n = 7; m = 9
        for k in range(m):
            z = k / (m - 1) * 4; k0 = k % (m - 1); w = (.085, .078, .112, .080, .082, .118, .078, .086)[(k0 + i * 3) % 8]; dx = .045 * S(k0 * .7854 * 2 + i * 2); dy = .02 * C(k0 * .7854 + i)
            R.append([(x + dx + C(a) * w, dy + S(a) * w, z) for a in (6.2832 * j / n for j in range(n))]); K.append(W[(k0 + i) % 4] if w < .1 else '#b9a9cc')
        n0 = len(b.bm.verts); V_ = [[b.bm.verts.new(p) for p in r] for r in R]
        for a, c in zip(V_, V_[1:]):
            for j in range(n): b.bm.faces.new((a[j], a[(j + 1) % n], c[(j + 1) % n], c[j]))
        b.fin([v for r in V_ for v in r], FAO_CRAIE)
        for r, c in zip(V_, K):
            for v in r: v[b.col] = (*lin(c), 1)
    V_ = [[b.bm.verts.new((-.5 + k / 4, -.10 + .012 * (k % 2) + S(a) * (.075, .085, .075, .085, .075)[k], 2.0 + (.0, .02, -.01, .02, .0)[k] + C(a) * (.075, .085, .075, .085, .075)[k])) for a in (6.2832 * j / 6 for j in range(6))] for k in range(5)]
    for a, c in zip(V_, V_[1:]):
        for j in range(6): b.bm.faces.new((a[j], a[(j + 1) % 6], c[(j + 1) % 6], c[j]))
    b.fin([v for r in V_ for v in r], '#e6deee', bas='#b9a9cc')
    for x in (-.25, .25): b.boule((x + .02, -.115, 2.01), (.13, .115, .13), FAO_ROSE, bas='#e6a8c0', sub=1)   # la ficelle qui les tient
    return [b]

# ---- le pays
@modele
def perchoir(): # branche fourchue et son coussin de paille, a 1.45
    b = P('perchoir'); H = (0, 1, 0); q = random.Random(6)
    b.tube([(0, 0, -.2), (.04, .01, .30), (-.03, 0, .72), (0, 0, .98)], [.115, .085, .078, .085], FAO_BOISC, bas=FAO_BOISB, n=10, sub=3, haut=H, bruit=.015, freq=4)
    for x, e in ((-1, 1.60), (1, 1.52)): b.tube([(0, 0, .92), (x * .17, 0, 1.12), (x * .29, .01, 1.33), (x * .36, .02, e)], [.078, .066, .055, .040], FAO_BOISC, bas='#b8705f', n=9, sub=3, haut=H); b.boule((x * .363, .02, e + .02), .050, '#f0b48f', sub=2)
    b.tube([(.02, -.05, .48), (.13, -.15, .60), (.17, -.19, .72)], [.045, .035, .026], FAO_BOISC, n=7, sub=2, haut=H); fao_plume(b, (.17, -.19, .71), (.35, -.35, 1), (-.3, -1, 0), .16, .045, [(2, FAO_MENTHE)], e=.012, m=5, cotes=4)
    b.boule((0, 0, 1.345), (.285, .255, .115), FAO_PAILLE, bas=FAO_PAILLEB, sub=3, bruit=.03, freq=7)
    for i in range(3): dep_anneau(b, (0, 0, 1.31 + i * .045), (.10 * (-1) ** i, .08, 1), .262 - .022 * i, .036, [FAO_PAILLE, '#ffe79a', '#f0bd5a'][i], k=18, n=5)
    for i in range(20): a = i * 2.4; w = q.uniform(.20, .27); fao_meche(b, (C(a) * w, S(a) * w * .9, q.uniform(1.27, 1.38)), (C(a + .7), S(a + .7), q.uniform(-.3, .4)), q.uniform(.12, .19), .015, [FAO_PAILLE, '#ffe79a', FAO_PAILLEB][i % 3], n=3)
    fao_corde(b, (0, 0, .90), (0, 0, 1), .098, .024, 3); fao_pied(b, 0, 0, .10, 7); return [b]
def fao_dalle(b, lx, ly, z0, z1, r, col, bas, bord=.05, dessus=None, y0=0): # dalle aux coins ronds
    def an(d, z):
        A = []; h, g, q = lx / 2 - d, ly / 2 - d, max(.04, r - d)
        for sx, sy, a0 in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)):
            for k in range(6): a = (a0 + k / 5) * 1.5708; A.append((sx * (h - q) + C(a) * q, y0 + sy * (g - q) + S(a) * q, z))
        return A
    return deo_peau(b, [an(bord * .5, z0), an(0, z0 + bord * .6), an(0, z1 - bord), an(bord * .3, z1 - bord * .3), an(bord, z1), an(bord * 3, z1), an(min(lx, ly) * .3, z1)], [bas, bas, col, dessus or col, dessus or col, dessus or col, dessus or col])
def fao_boite(lx, ly): # une dalle qui sourit ; sa bouche avale le courrier
    s = P('socle'); fao_dalle(s, lx, ly, 0, .22, .34, FAO_BOIS, FAO_BOISB, bord=.06)
    for x in (-1, 1): # gros rivets de bois aux coins et cordes sur les cotes
        for y in (-1, 1): s.boule((x * (lx / 2 - .13), y * (ly / 2 - .13), .215), (.105, .105, .055), FAO_JAUNE, bas=FAO_OCRE, sub=2)
        for y in (-.35, 0, .35): s.boule((x * lx / 2, y * ly, .11), (.035, .17, .055), FAO_ABRI, sub=2)
    c = P('couvercle'); fao_dalle(c, lx - .34, ly - .34, .05, .30, .30, '#e59aa0', '#c06a78', bord=.055, dessus='#f0aaa8'); k = lx / 3; y0 = -ly * .5 + .92 * k
    A = [(u * .92 * k, y0 + .36 * k * (u * u - .35)) for u in (-1, -.72, -.38, 0, .38, .72, 1)]
    c.tube([(x, y, .288) for x, y in A], [(.10 * k, .05)] + [(.20 * k, .055), (.27 * k, .055), (.30 * k, .055), (.27 * k, .055), (.20 * k, .055)] + [(.10 * k, .05)], FAO_CREME, bas=FAO_ABRI, n=10, sub=3); c.tube([(x * .95, y + .02, .306) for x, y in A], [(.035 * k, .046)] + [(.11 * k, .046), (.17 * k, .046), (.19 * k, .046), (.17 * k, .046), (.11 * k, .046)] + [(.035 * k, .046)], '#5a1e3c', n=8, sub=3)
    for x in (-1, 1): # yeux ravis et joues, peints
        X, Y = x * .62 * k, y0 + .62 * k; c.boule((X, Y, .30), (.155 * k, .19 * k, .020), FAO_CREME, sub=2); c.boule((X - x * .02, Y - .01, .312), (.105 * k, .135 * k, .018), FAO_ENCRE, sub=2); c.boule((X + .03, Y + .05 * k, .326), (.036 * k, .040 * k, .010), '#ffffff', sub=1); c.boule((x * 1.02 * k, y0 + .30 * k, .30), (.15 * k, .11 * k, .016), '#ff7f8f', sub=2)
    Y = y0 + 1.02 * k; l = ly / 2 - .30 - Y; u = V((.62, 1, 0)); L = min(l * 1.15, 1.95); BR = '#a4502c'; fao_plume(c, (-.27 * L, Y + .01, .300), u, (0, 0, 1), L, .22 * L, [(.36, FAO_OCRE), (.41, BR), (.54, FAO_OCRE), (.59, BR), (.72, FAO_OCRE), (.77, BR), (2, FAO_OCRE)], e=.016, m=26, creux=.0, axe='#ffe0b0', pied=.10, large=.48, chevron=.16)   # la plume d'ocre, trois barbes foncees
    return [s, c]
@modele
def boitelettres(): return fao_boite(3.0, 4.0)
@modele
def boitepetite(): return fao_boite(2.8, 2.8)
@modele
def girouette(): # « Kriiic. Par la. » : ptero de bois sur son mat a etages
    m = P('mat'); R = lambda L, **k: fao_tour(m, L, n=18, **k)
    R([(.52, -.10, FAO_ABRI), (.56, .03, FAO_ABRI), (.55, .13, FAO_CREME), (.47, .21, FAO_CREME), (.44, .23, FAO_BOISC), (.45, .32, FAO_BOISC), (.40, .39, '#dba085'), (.29, .41, '#dba085')], onde=lambda a, z: 1 + .04 * C(a * 5 + z * 3)); fao_pied(m, 0, 0, .50, 9)
    R([(.27, .38, '#d9486e'), (.31, .44, '#d9486e'), (.31, .56, '#d9486e'), (.30, .60, FAO_CREME), (.29, .80, FAO_CREME), (.28, .84, '#d9486e'), (.27, 1.00, '#d9486e'), (.22, 1.06, '#d9486e')])
    R([(.12, 1.0, FAO_BOISC), (.14, 1.2, FAO_BOISC), (.12, 2.0, FAO_BOISC), (.115, 2.75, '#dba085'), (.10, 2.90, '#dba085')])
    for z, r, c in ((1.22, .52, FAO_PAILLE), (1.98, .40, FAO_PAILLE)): # deux petits nids-etages
        R([(.13, z - .10, FAO_PAILLEB), (r * .78, z - .06, FAO_PAILLEB), (r, z + .06, c), (r * .97, z + .15, '#ffe79a'), (r * .80, z + .15, '#ffe79a'), (r * .62, z + .04, FAO_PAILLEB), (.13, z + .03, FAO_PAILLEB)], onde=lambda a, z: 1 + .035 * C(a * 9 + z * 40))
        q = random.Random(int(r * 100))
        for i in range(12): a = i * .5236 + .2; fao_meche(m, (C(a) * r * .95, S(a) * r * .95, z + q.uniform(0, .10)), (C(a + 1.0), S(a + 1.0), q.uniform(-.3, .3)), .24, .018, [c, FAO_PAILLEB][i % 2], n=3)
    for a, z, r, c in ((-1.9, 1.40, .30, FAO_CREME), (-1.15, 1.38, .33, '#d9f5e4'), (.6, 1.40, .30, FAO_ABRI), (-1.5, 2.15, .22, FAO_CREME)): m.boule((C(a) * r, S(a) * r, z), (.105, .105, .13), c, sub=2)   # des oeufs qui regardent
    fao_corde(m, (0, 0, 1.70), (0, 0, 1), .150, .032, 4); fao_corde(m, (0, 0, 2.62), (0, 0, 1), .140, .028, 3); m.boule((0, 0, 2.86), (.13, .13, .07), FAO_JAUNE, bas=FAO_OCRE, sub=2)
    O = V((0, 0, 3.1)); p = P('ptero', *O); W1, W2 = '#efc0a0', '#c98570'
    B = vop_union([vop_oeuf((0, .18, 3.12), (.235, .52, .225)), vop_oeuf((0, -.38, 3.36), (.215, .245, .20)), vop_tige((0, -.05, 3.16), (0, -.32, 3.30), .17, .15)], .14)
    def grain(q, n): a = .5 + .5 * S(q.z * 38 + 3 * noise.noise(q * 2.5) + q.y * 4); g = fao_doux(-.02, .06, q.z - 3.13 - .22 * max(0, -q.y - .15) + .02 * S(q.y * 20)); return mix(lin('#35b8c9'), lin('#2196ad'), fao_doux(.6, .95, a)) if g > .5 else '#d79a80', max(g, .55 * fao_doux(.62, .95, a))
    vop_sculpte(p, B, (-.36, -.76, 2.78), (.36, .82, 3.68), .062, W1, bas=W2, peint=grain)
    p.tube([(0, -.55, 3.34), (0, -.80, 3.31), (0, -1.02, 3.25)], [(.095, .080), (.070, .055), .022], FAO_JAUNE, bas=FAO_OCRE, n=10, sub=3); p.tube([(0, -.20, 3.50), (0, .05, 3.66), (0, .30, 3.74)], [(.055, .11), (.045, .09), (.018, .03)], '#ff5d8f', n=8, sub=3)
    for x in (-1, 1):
        deo_oeil(p, B, x * .105, 3.40, .058, reg=(0, .1)); q, n = deo_face(B, x * .165, 3.30); p.boule(q, (.045, .035, .014), '#ff8f8a', rot=vop_vers(n), sub=2)
        for i, (y, l, a) in enumerate(((-.02, 1.02, .10), (.14, .88, .32), (.30, .68, .56))): # ailes en trois planches
            fao_plume(p, (x * .12, y, 3.18 - .025 * i), (x, a, .20), (0, -.18, 1), l, .175, [(.30, '#35b8c9'), (.40, FAO_CREME), (.66, '#35b8c9'), (.76, FAO_CREME), (2, '#ff5d8f')], e=.034, m=8, creux=0, pied=.55, large=.72, chevron=.02)
        p.boule((x * .17, .10, 3.20), (.05, .05, .05), FAO_JAUNE, sub=1)
    L = [m, p]
    for i, (a, c, c2) in enumerate(((-.62, FAO_CORAIL, '#d9486e'), (0, FAO_JAUNE, FAO_OCRE), (.62, FAO_TURQ, '#178f9c'))):
        f = P('plume%d' % (i + 1), *O); fao_plume(f, (S(a) * .10, .60, 3.16), (S(a), C(a), .62), (0, -.6, 1), 1.12 if i == 1 else 1.0, .235, [(.14, FAO_CREME), (.72, c), (.82, FAO_CREME), (2, c)], e=.036, m=12, axe=c2, large=.68, creux=.12, courbe=-.12); f.tube([(S(a) * .02, .52, 3.13), (S(a) * .14, .70, 3.21)], [.045, .040], FAO_CORDE, n=7, sub=1); L.append(f)
    return L
@modele
def vasquehaute(): # la flamme du nuage s'y pose, a 1.3
    b = P('vasque'); F1, K = FAO_FRAMB, FAO_CREME; O2 = lambda a, z: 1 + (.028 * C(a * 8) if .22 < z < .92 else .035 * C(a * 6 + 1) if z < .22 else 0)
    fao_tour(b, [(.36, -.06, '#b03468'), (.40, .03, F1), (.39, .13, F1), (.32, .185, F1), (.245, .20, K), (.225, .24, K), (.205, .36, K), (.203, .385, F1), (.195, .50, F1), (.195, .525, K), (.190, .66, K), (.192, .685, F1), (.20, .80, F1), (.21, .825, K), (.24, .92, K), (.31, .97, K), (.40, 1.05, K), (.445, 1.15, FAO_ABRI), (.45, 1.20, F1), (.452, 1.27, F1), (.425, 1.30, '#ef7d97'), (.375, 1.295, '#ef7d97'), (.345, 1.24, '#8a4a5c'), (.24, 1.17, '#6a3a4e'), (.02, 1.15, '#5a3046')], n=32, onde=O2)
    for i in range(8): a = i * .7854 + .39; b.boule((C(a) * .452, S(a) * .452, 1.235), (.030, .030, .034), FAO_JAUNE, sub=1)
    for a, r, l in ((.2, .15, 0), (1.5, .14, 0), (2.7, .16, 0), (3.9, .13, 0), (5.1, .15, 0)): b.boule((C(a) * r, S(a) * r, 1.19), (.085, .075, .050), ['#8a5a62', '#6e4454'][int(a) % 2], sub=2)   # braises eteintes
    return [b]
@modele
def tasfoin(): # on tombe dedans et on rebondit
    b = P('tas', 0, 0, 0); q = random.Random(12); F = deo_coupe(vop_union([vop_oeuf((0, 0, .12), (1.38, 1.36, .62)), vop_oeuf((.10, .05, .48), (.88, .86, .52)), vop_oeuf((-.68, -.42, .22), (.66, .62, .44)), vop_oeuf((.75, -.40, .18), (.60, .58, .40)), vop_oeuf((.1, .78, .2), (.72, .62, .44))], .16), 0, None, .06)
    vop_sculpte(b, F, (-1.8, -1.75, -.2), (1.8, 1.8, 1.25), .17, FAO_PAILLE, bas='#dd9f4a', peint=lambda p, n: ('#fff0a8', .6 * fao_doux(.45, .9, S(p.x * 6 + p.z * 11 + 4 * noise.noise(p * 1.7)))))
    C_ = [FAO_PAILLE, '#ffe99c', '#f5c456', '#fff3bd', FAO_PAILLEB]
    for i in range(104): # grosses meches molles, couchees en tourbillon
        a, z = i * 2.39996, ((i + .5) / 104) ** .9; w = 1.6 * (1 - z * .85); p, n = vop_colle(F, (C(a) * w, S(a) * w, max(.10, z * 1.02)), 6); t = V((-S(a), C(a), 0)); d = t * (1 if i % 4 else -.6) + n * q.uniform(.22, .42) + V((0, 0, q.uniform(-.30, .12)))
        fao_meche(b, p - n * .05, d, q.uniform(.30, .50), q.uniform(.055, .080), C_[i % 5], bout='#fff3bd', vers=n * -.14, n=4)
    for i in range(9): a = i * .698 + .3; b.tube([(C(a) * 1.30, S(a) * 1.30, .05), (C(a + .16) * 1.50, S(a + .16) * 1.50, .09), (C(a + .34) * 1.52, S(a + .34) * 1.52, .03)], [.05, .06, .03], C_[i % 5], n=5, sub=2)
    for a, w, c in ((-1.9, 1.0, FAO_CORAIL), (-.8, .95, FAO_FRAMB), (1.6, .9, FAO_TURQ)): p, n = vop_colle(F, (C(a) * w, S(a) * w, .7), 6); fao_plume(b, p, n + V((.3, 0, .8)), (0, -1, .2), .42, .10, [(.35, FAO_CREME), (2, c)], e=.016, m=6, cotes=4, courbe=.25)   # des plumes perdues
    return [b]
@modele
def plumecraie(): # grande plume de craie, a plat ; 60 sommets au plus
    b = P('plume'); fao_plume(b, (0, .40, .02), (0, -1, 0), (0, 0, 1), .80, .125, [(.30, FAO_CRAIEB), (.62, FAO_CRAIE), (.72, FAO_CRAIEB), (2, '#ffffff')], e=.020, m=8, creux=.25, courbe=.10, axe='#b9a9cc', biais=.10, pied=.12); return [b]
@modele
def plumegraine(): # graine de pissenlit, blanc et or
    b = P('graine'); fao_tour(b, [(.012, .0, FAO_OCRE), (.052, .055, FAO_OCRE), (.060, .110, FAO_JAUNE), (.026, .175, '#ffe79a'), (.011, .20, '#ffe79a'), (.010, .36, '#fff6dc'), (.030, .385, FAO_JAUNE), (.030, .41, FAO_JAUNE)], n=7)
    for i in range(14):
        a = i * 6.2832 / 14; k = i % 2; fao_plume(b, (C(a) * .015, S(a) * .015, .39), (C(a), S(a), .30 + .60 * k), (-C(a) * .5, -S(a) * .5, 1), .275, .036, [(.45, '#fff6dc'), (2, '#ffffff')], e=.012, m=6, cotes=4, courbe=.16, large=.72, pied=.12)
    return [b]
@modele
def feudenuage(): # sculpture : un feu de camp assis sur un nuage
    b = P('pierre'); K, KB = '#fff8ee', '#e3b7b4'; L = [vop_oeuf((0, 0, .15), (.24, .155, .15))] + [vop_oeuf(p, (q, q * .85, q)) for p, q in (((-.265, 0, .115), .115), ((.27, 0, .12), .12), ((-.155, -.03, .215), .095), ((.16, -.03, .215), .10), ((0, -.045, .20), .10), ((-.13, -.05, .08), .10), ((.13, -.05, .08), .10))]
    N = vop_moins(vop_union(L, .018), lambda p: p.z, .015); vop_sculpte(b, N, (-.48, -.28, -.10), (.48, .28, .40), .040, K, bas=KB)
    for a in (-1, 1): # deux buches croisees, qui depassent bien
        b.tube([(-a * .27, -.05 + .05 * a, .300), (a * .27, -.03 - .04 * a, .400)], [.042, .038], '#c98a74', bas='#a8645a', n=8, sub=2)
        for g in (-1, 1): b.boule((g * a * .285, (-.03 - .04 * a) if g > 0 else (-.05 + .05 * a), .403 if g > 0 else .297), (.014, .032, .032), '#ffdcb8', sub=1)
    F = vop_union([vop_oeuf((0, 0, .50), (.135, .085, .115)), vop_chemin([(0, 0, .52), (.035, 0, .63), (-.005, 0, .72), (.025, 0, .81)], [.10, .070, .036, .004]), vop_chemin([(-.10, 0, .48), (-.155, 0, .56), (-.135, 0, .645)], [.060, .040, .004]), vop_chemin([(.10, 0, .48), (.160, 0, .54), (.150, 0, .615)], [.058, .036, .004])], .03)
    vop_sculpte(b, F, (-.26, -.15, .33), (.26, .15, .88), .030, '#ffb27a', bas='#f08a5c', peint=lambda p, n: ('#ffe9b8', fao_doux(.02, -.03, max((p.x / .075) ** 2 + ((p.z - .50) / .10) ** 2 - 1, p.y * 3 + .05) * .3)))
    for x in (-1, 1): deo_arc(b, N, x * .075, .165, .032, .024, .009, '#a8645a', n=5); deo_joue(b, N, x * .145, .120, .028, '#f5a7a0')
    deo_arc(b, N, 0, .118, .026, .018, .008, '#a8645a', n=5); return [b]
