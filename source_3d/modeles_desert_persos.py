# Terre 6, le Desert des Os qui chantent : la Reine Scorpion, la tete de Grand-Pere Long-Cou, les petites betes et les gens du village (noms propres a ce fichier : dep_ ; la pate a modeler vop_ vient du volcan)
DE_OS, DE_OSB, DE_CREUX, DE_SABLE, DE_SABLEB, DE_ROCHE, DE_ROCHEB = '#fff3d6', '#e8c79a', '#b98a6a', '#ffc65a', '#f09a52', '#e0704a', '#8a3f56'
DE_TURQ, DE_VIO, DE_VIOB, DE_ROSE, DE_BLEU, DE_DORE, DE_ENCRE = '#3fe0d0', '#8f5fd0', '#5f3a9c', '#ff7ab8', '#4aa8ff', '#ffd166', '#2a1622'

def dep_repere(n): # repere couche sur une surface : rotation, droite, haut
    R = vop_vers(n); m = Euler(R).to_matrix(); return R, m @ V((1, 0, 0)), m @ V((0, 1, 0))
def dep_verre(s, p, r, col, R, n=24, k=5, **q): # demi-lentille bombee, bord bien rond ; r : largeur, hauteur, epaisseur
    vs = []; L = []
    for i in range(k): a = i * 1.45 / (k - 1); g = [s.bm.verts.new((C(b) * C(a), S(b) * C(a), S(a))) for b in (6.2832 * z / n for z in range(n))]; L.append(g); vs += g
    for a, b in zip(L, L[1:]):
        for z in range(n): s.bm.faces.new((a[z], a[(z + 1) % n], b[(z + 1) % n], b[z]))
    s.bm.faces.new(L[-1]); s.bm.faces.new(L[0][::-1]); return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(R), V(r)), **q)
def dep_oeil(s, f, q, rx, rz, iris, bas, blanc='#fffaf0', regard=(0, 0), pup=.52, ir=.80, n=24, face=0): # gros oeil humide pose sur la surface f ; rend point, normale, droite, haut
    p, m = vop_colle(f, q); m = (m + V((0, -face, 0))).normalized(); R, X, Y = dep_repere(m); g = X * regard[0] * rx + Y * regard[1] * rz; k = max(10, n * 2 // 3)
    dep_verre(s, p, (rx, rz, rx * .42), blanc, R, n); dep_verre(s, p + m * rx * .28 + g, (rx * ir, rz * ir, rx * .24), iris, R, n, bas=bas); dep_verre(s, p + m * rx * .455 + g * 1.1, (rx * pup, rz * pup, rx * .10), DE_ENCRE, R, k, 4)
    dep_verre(s, p + m * rx * .52 + g + X * rx * .20 + Y * rz * .27, (rx * .20, rz * .20, rx * .09), '#ffffff', R, k, 3); dep_verre(s, p + m * rx * .52 + g - X * rx * .20 - Y * rz * .26, (rx * .10, rz * .10, rx * .06), '#ffffff', R, 8, 3); return p, m, X, Y
def dep_perle(s, p, u, r, w, col, n=18, **q): # anneau dodu enfile sur l'axe u
    s.tour(p, [(max(.02, C(a)) ** .6 * r, S(a) * w) for a in (-1.5, -1.15, -.7, -.25, .25, .7, 1.15, 1.5)], col, rot=vop_vers(u), n=n, **q)
def dep_tricot(s, pts, rs, col='#ffffff', creux='#cfc6e6', cotes=11, relief=.07, sub=4): # tuyau tricote : des cotes en long, deux sommets par cote
    A = vop_courbe(pts, rs, sub); n = cotes * 2; L, vs = [], []; c1, c2 = lin(col), lin(creux)
    d = (A[-1][0] - A[-2][0]).normalized(); r = A[-1][1]; A += [(A[-1][0] + d * r * .55, r * .86), (A[-1][0] + d * r * .90, r * .50)]; h = V((0, 0, 1))
    for i, (p, r) in enumerate(A):
        t = (A[min(i + 1, len(A) - 1)][0] - A[max(i - 1, 0)][0]).normalized(); x = V((0, 1, 0)) if not L else x0; x = (x - t * x.dot(t)).normalized(); x0 = x; y = t.cross(x); g = []
        for q in range(n): a = math.pi * q / cotes; k = r * (1 + (relief if q % 2 else -relief)); v = s.bm.verts.new(p + x * C(a) * k + y * S(a) * k); v[s.col] = (*(c1 if q % 2 else c2), 1); g.append(v)
        L.append(g)
    for a, b in zip(L, L[1:]):
        for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
    s.bm.faces.new(L[0][::-1]); s.bm.faces.new(L[-1]); return s
def dep_anneau(s, p, axe, r, e, col, k=16, **q): # boudin rond autour d un axe
    R, X, Y = dep_repere(axe); p = V(p); r = r if isinstance(r, tuple) else (r, r); return s.tube([p + X * C(i * 6.2832 / k) * r[0] + Y * S(i * 6.2832 / k) * r[1] for i in range(k + 1)], [e] * (k + 1), col, haut=axe, sub=1, **q)
def dep_boules(k, r, p=(0, 0, 0), haut=1.0, bas=-1.0): # k directions bien reparties sur une boule
    L = []
    for i in range(k): z = haut + (bas - haut) * (i + .5) / k; a = i * 2.39996; w = math.sqrt(max(0, 1 - z * z)); L.append(V((C(a) * w, S(a) * w, z)))
    return L
def dep_pompon(s, p, r, cols, k=110, sub=2): # boule de laine en grosses meches
    p = V(p); s.boule(p, r * .80, cols[0], sub=2); q = random.Random(3)
    for i, d in enumerate(dep_boules(k, r)): w = 3.6 / math.sqrt(k); s.boule(p + d * r * .74, (r * w * .46, r * w * .46, r * q.uniform(.24, .33)), cols[i % len(cols)], rot=vop_vers(d + V((q.uniform(-.25, .25), q.uniform(-.25, .25), q.uniform(-.25, .25)))), sub=sub)
def dep_osselet(s, a, b, r, col=DE_OS, bas=DE_OSB): # petit os a deux tetes en coeur
    a, b = V(a), V(b); u = (b - a).normalized(); w = u.cross(V((0, 1, 0))).normalized(); s.tube([a, (a + b) / 2, b], [r, r * .8, r], col, bas=bas, n=8, sub=2)
    for p in (a, b):
        for x in (-1, 1): s.boule(p + w * r * .95 * x, r * 1.35, col, bas=bas, sub=2)

# ---- la gardienne
def dep_tete_reine(): return vop_union([vop_oeuf((0, -1.36, 1.44), (.96, .62, .66))] + [vop_oeuf((x * .58, -1.50, 1.12), (.46, .43, .36)) for x in (-1, 1)], .28)
@modele
def reine(): # Sa Majeste Castagnette, la Reine Scorpion : ronde, tres maman, un peu myope. Face vers -Y
    V1, V2, LI, RO = DE_VIO, DE_VIOB, '#c9a2f7', DE_ROSE
    F0 = vop_union([vop_oeuf((0, .38, 1.06), (1.00, 1.00, .82)), vop_oeuf((0, -.42, 1.08), (.88, .74, .78)), vop_oeuf((0, 1.22, 1.05), (.52, .46, .46))], .25); F = vop_moins(F0, vop_oeuf((0, -.35, 2.18), (.50, .46, .44)), .08)
    c = P('corps', 0, .3, .9); vop_sculpte(c, F, (-1.2, -1.35, .1), (1.2, 1.9, 2.1), .115, V1, bas=V2, peint=lambda p, n: ('#ff9fce', max(0, min(1, (.62 - p.z + .05 * S(p.y * 9)) / .07))))
    d = P('dos', 0, .3, .9)
    for y, l, w in ((.42, 1.25, .17), (.84, 1.15, .15), (1.20, .95, .11)): vop_ruban(d, F, [(S(a * l) * 1.2, y + .10 * a * a, 1.0 + C(a * l) * 1.0) for a in (-1, -.6, -.2, .2, .6, 1)], [.03, w * .85, w, w, w * .85, .03], .06, ('#a878ea', LI, '#e2c8ff'), sub=3)
    for y, r in ((.42, .115), (.84, .10), (1.20, .075)):
        for x in (-1, 0, 1): p, n = vop_colle(F, (x * r * 4.2, y + .05 * abs(x), 2.2)); dep_verre(d, p + n * .055, (r, r, .035), RO if x == 0 else '#ffa9d2', vop_vers(n), 16, 3)
    d.boule((0, -.35, 1.765), (.40, .37, .055), '#ffb3d8', bas=RO, sub=3)   # le coussin de la nuque
    for i in range(16): a = i * .3927; p, n = vop_colle(F, (C(a) * .47, -.35 + S(a) * .43, 1.92)); d.boule(p, (.105, .105, .085), ['#ffe3f0', '#ffc9e2'][i % 2], sub=2)
    K = dep_tete_reine(); t = P('tete', 0, -1.1, 1.1); T = lambda k: max(0, min(1, k))
    def peau(p, n): # masque clair en coeur, joues roses
        x = abs(p.x); a = math.hypot((x - .34) / .56, (p.z - 1.42) / .60); b = math.hypot((x - .74) / .25, (p.z - 1.10) / .17); a = min(a, math.hypot(x / .62, (p.z - 1.08) / .32))
        if n.y < .1: k = mix(lin(V1), lin('#d9bcff'), T((1 - a) / .10)); return mix(k, lin(RO), .85 * T((1 - b) / .45)), T(-n.y * 3) if a < 1 or b < 1 else 0
    vop_sculpte(t, K, (-1.15, -2.1, .6), (1.15, -.6, 2.25), .075, V1, bas='#7a4cc0', peint=peau)
    t.boule((0, -1.975, 1.255), (.062, .05, .046), '#ff5fa6', sub=2)
    for x in (-1, 1): t.tube([(x * .13, -1.74, .80), (x * .15, -1.89, .74), (x * .10, -1.92, .66)], [.085, .08, .05], LI, bas=V1, n=9, sub=2)   # les deux petites mains de la bouche
    so, ev = P('dort', 0, -1.1, 1.1), P('eveil', 0, -1.1, 1.1)
    for x in (-1, 1):
        q = (x * .385, -2.0, 1.47)
        p, n, X, Y = dep_oeil(so, K, q, .31, .345, '#8a2f8f', '#ff9fd0', regard=(-x * .06, -.08), n=30, face=.25); s = X * x
        so.tube([p + n * .06 - s * .335 + Y * .24, p + n * .145 + s * .02 + Y * .275, p + n * .07 + s * .345 + Y * .03], [(.05, .06), (.085, .11), (.04, .05)], '#b48af0', bas=V1, n=10, haut=n, sub=4)   # paupiere lourde
        so.tube([p + n * .07 - s * .23 - Y * .27, p + n * .125 - Y * .325, p + n * .07 + s * .23 - Y * .27], [.03, .06, .03], '#b8f2ff', n=8)   # les larmes montent
        so.tube([p + n * .07 + s * .20 - Y * .33, p + n * .08 + s * .23 - Y * .45, p + n * .12 + s * .24 - Y * .55], [.012, .05, .075], '#b8f2ff', bas='#6fcfff', n=9); so.boule(p + n * .185 + s * .265 - Y * .53, (.018, .018, .024), '#ffffff', sub=1)
        so.tube([p + n * .03 - s * .25 + Y * .54, p + n * .03 + s * .02 + Y * .475, p + n * .0 + s * .30 + Y * .32], [.035, .055, .025], V2, n=9)
        p, n, X, Y = dep_oeil(ev, K, q, .33, .385, '#8a2f8f', '#ff9fd0', regard=(-x * .05, .03), pup=.60, n=30, face=.25); s = X * x
        for u, z, l in ((.60, .82, .09), (.86, .56, .11), (1.0, .25, .09)): ev.tube([p + n * .02 + s * .33 * u + Y * .385 * z, p + n * .05 + s * (.33 * u + l) + Y * (.385 * z + l * .7)], [.030, .008], DE_ENCRE, n=6, sub=2)
        ev.tube([p + n * .02 - s * .20 + Y * .47, p + n * .03 + s * .04 + Y * .52, p + n * .0 + s * .27 + Y * .46], [.028, .048, .02], V2, n=9)
    vop_trait(so, K, [(-.17, -2, 1.00), (-.09, -2, 1.065), (0, -2, 1.04), (.09, -2, 1.065), (.17, -2, 1.00)], [.014, .024, .024, .024, .014], DE_ENCRE, haut=.008)
    p, n = vop_colle(K, (0, -2, .99)); R = vop_vers(n); dep_verre(ev, p - n * .01, (.19, .125, .05), '#7c1f4e', R, 24); dep_verre(ev, p + n * .015 - V((0, 0, .055)), (.115, .06, .04), '#ff7f9c', R, 14, 4)
    vop_trait(ev, K, [(-.25, -2, 1.12), (-.16, -2, 1.075), (0, -2, 1.055), (.16, -2, 1.075), (.25, -2, 1.12)], [.012, .024, .026, .024, .012], DE_ENCRE, haut=.022)
    o = P('couronne', 0, -1.1, 1.1); q = V((0, -1.28, 2.03)); u = V((0, -.10, 1)); dep_anneau(o, q, u, (.46, .36), .065, DE_DORE, bas='#f0a03a', n=8, k=20)
    for i in range(7): # une couronne de vertebres
        a = i * .8976 - 1.5708; g = 1.35 if i == 0 else 1.05; p = q + V((C(a) * .46, S(a) * .36, .03 + S(a) * .04)); w = V((C(a) * .30, S(a) * .30, 1)).normalized(); r = V((-S(a), C(a), 0))
        o.tube([p + w * .02, p + w * .10 * g, p + w * .26 * g], [.115 * g, .075 * g, .050 * g], DE_OS, bas=DE_OSB, n=9, sub=2); o.boule(p + w * .30 * g, .080 * g, DE_OS, bas='#ffe3b0', sub=2)
        for k in (-1, 1): o.boule(p + w * .12 * g + r * .11 * g * k, .058 * g, DE_OS, bas=DE_OSB, sub=2)
    dep_verre(o, q + V((0, -.475, .13)), (.06, .075, .05), RO, vop_vers((0, -1, .3)), 14, 4, bas='#e04a90')
    L = [c, d, t, so, ev, o]
    for n, x in (('G', 1), ('D', -1)): # grosses pinces en moufles
        h = P('pince' + n, x, -1.1, .9); h.tube([(x * .82, -1.0, .92), (x * 1.18, -1.32, 1.02), (x * 1.24, -1.72, .98)], [.20, .20, .19], V1, bas=V2, n=12, sub=4)
        G = vop_union([vop_oeuf((x * 1.24, -2.14, .96), (.42, .44, .36)), vop_tige((x * 1.45, -2.35, .96), (x * 1.41, -2.84, 1.02), .27, .16), vop_tige((x * 1.03, -2.32, .96), (x * .98, -2.70, 1.02), .21, .13)], .06)
        vop_sculpte(h, G, (min(x * .7, x * 1.8), -3.1, .5), (max(x * .7, x * 1.8), -1.6, 1.45), .075, V1, bas=V2, peint=lambda p, n, x=x: ('#ffa9d2', max(0, min(1, (-2.52 - p.y) / .10))))
        for i in range(13): a = i * .4833; h.boule((x * 1.24 + C(a) * .23, -1.76, .97 + S(a) * .23), (.095, .10, .095), ['#ffe3f0', '#ffc9e2'][i % 2], sub=2)
        p, m = vop_colle(G, (x * 1.26, -2.1, 1.5)); h.boule(p, (.13, .13, .025), LI, rot=vop_vers(m), sub=2); p, m = vop_colle(G, (x * 1.52, -2.28, 1.4)); h.boule(p, (.07, .07, .02), LI, rot=vop_vers(m), sub=2); L.append(h)
    q = P('queue', 0, 1.5, 1.0); A = vop_courbe([(0, 1.45, 1.10), (0, 2.05, 1.35), (0, 2.38, 2.00), (0, 2.20, 2.72), (0, 1.62, 3.14), (0, 1.02, 3.20), (0, .62, 3.10)], [.38, .37, .34, .31, .27, .23, .18], 4)
    for i in range(0, 25, 3): p, w = A[i]; u = (A[min(i + 1, 24)][0] - A[max(i - 1, 0)][0]).normalized(); dep_perle(q, p, u, w, w * .74, V1, n=20, bas='#7a4cc0')
    for i in range(1, 24, 3): p, w = A[i]; p = (p + A[i + 1][0]) / 2; u = (A[i + 1][0] - A[i][0]).normalized(); dep_anneau(q, p, u, w * .80, w * .16, '#ffa9d2', k=14, n=6)
    L.append(q); m = P('pompon', 0, .4, 3.0); dep_pompon(m, (0, .4, 3.0), .45, (RO, '#ffa3d0', '#ffd0e6'), 74); L.append(m)
    for n, x in (('G', 1), ('D', -1)):
        for i in range(4):
            y = -.8 + .6 * i; y1 = y + (-.10, -.04, .06, .16)[i]; e = V((x * .85, (-.55, -.45, -.30, -.15)[i], 0)).normalized(); a = V((x * 1.03, y1, 0)); H = lambda z, k=0: tuple(a + V((0, 0, z)) + e * k)
            j = P(f'patte{n}{i}', x * .9, y, .9); j.tube([(x * .70, y, .88), (x * 1.04, y1, .86), H(.45), H(.14)], [.15, .165, .105, .10], V1, bas=V2, n=11); j.boule((x * 1.05, y1, .86), (.18, .18, .165), LI, bas=V1, sub=2); j.boule(H(.09, .10), (.15, .13, .09), LI, bas=V1, rot=(0, 0, math.atan2(e.y, e.x)), sub=2); L.append(j)
            g = P(f'chaussette{n}{i}', x * .9, y, .9); dep_tricot(g, [H(.64), H(.40), H(.19, .03), H(.13, .22)], [.165, .160, .165, .135]); dep_tricot(g, [H(.72), H(.66), H(.60)], [.165, .195, .165], relief=.05, sub=2); L.append(g)
    return L

# ---- la tete geante
@modele
def tetelongcou(): # Grand-Pere Long-Cou : 12 m de large ; la porte est sa bouche (5.2 x 4.7 m, vide de part en part)
    TR = vop_boite((0, 0, 1.0), (2.76, 9, 3.88), .36)
    MU = vop_union([vop_oeuf((x * 3.45, .45, 3.1), (2.50, 1.80, 3.75), (0, x * .06, 0)) for x in (-1, 1)] + [vop_oeuf((0, .30, 5.55), (3.6, 1.70, 1.45))], 1.2)   # le large museau
    F0 = vop_union([(MU, .1), (vop_oeuf((0, 1.05, 8.15), (3.75, 1.42, 2.45)), .7), (vop_tige((0, -.35, 6.9), (0, .55, 9.95), .72, .80), .6)] + [(vop_oeuf((x * 1.95, .15, 9.75), (1.35, .72, .42), (0, x * .20, 0)), .5) for x in (-1, 1)] + [(vop_oeuf((x * 1.12, -1.02, 6.42), (.88, .50, .66), (0, x * -.3, 0)), .5) for x in (-1, 1)], .8)
    L0 = [TR] + [vop_oeuf((x * 1.14, -1.62, 6.48), (.50, .56, .33), (0, x * -.5, 0)) for x in (-1, 1)] + [vop_oeuf((x * 4.62, -1.32, 5.05), (.30, .50, .34)) for x in (-1, 1)]; F1 = F0
    for i, g in enumerate(L0): F1 = vop_moins(F1, g, .3 if i == 0 else .2)
    F = vop_moins(F1, lambda q: q.z + .45, .1)
    def peau(p, n): # bouche rosee, narines, orbites et fossettes ombrees, joues
        x = abs(p.x); T = lambda k: max(0, min(1, k))
        if x < 3.1 and p.z < 5.3 and n.y > -.75: return '#d98a78', T((3.1 - x) / .25) * T((5.3 - p.z) / .25)
        if n.y > .2: return None
        a = math.hypot((x - 1.14) / .58, (p.z - 6.48) / .42); b = math.hypot((x - 1.90) / 1.40, (p.z - 8.35) / 1.36); g = math.hypot((x - 4.75) / 1.05, (p.z - 4.35) / .80)
        if a < 1.1: return DE_CREUX, T((1.1 - a) / .25)
        if b < 1 and p.z > 6.8: return '#f0b98a', T((1 - b) / .25) * .85
        if g < 1: return '#ff9f94', .8 * T((1 - g) / .6)
    b = P('crane'); vop_sculpte(b, F, (-6.4, -2.1, -.9), (6.4, 2.9, 11.0), .275, DE_OS, bas='#eec493', bruit=.03, freq=.8, peint=peau)
    q = random.Random(4)
    for x in (-1, 1):
        vop_trait(b, F0, [(x * 3.05, -2, 4.10), (x * 3.7, -2, 4.18), (x * 4.3, -2, 4.55), (x * 4.62, -2, 5.02)], [.07, .13, .13, .06], '#8a5a4a', haut=.02, sub=4)   # le sourire
        for L in ([(5.5, 2.9), (5.0, 2.55), (5.25, 2.1), (4.85, 1.75)], [(4.0, 6.2), (4.4, 6.35), (4.6, 6.15)]): vop_trait(b, F0, [(x * u, -1.6, z) for u, z in L], [.02] + [.05] * (len(L) - 2) + [.02], DE_CREUX)
        p, n = vop_colle(F, (x * 1.14, -1.4, 6.48)); dep_verre(b, p + V((0, -.16, .03)), (.52, .31, .05), '#8a5548', (1.35, 0, x * .12), 20, 3); p, n = vop_colle(F, (x * 4.62, -1.3, 5.05)); dep_verre(b, p + n * .10, (.20, .24, .04), '#d98a60', vop_vers(n), 14, 3)
        for u, z, r in ((3.6, 1.5, .16), (4.05, 1.85, .11), (3.75, 2.2, .09)): p, n = vop_colle(F0, (x * u, -2, z)); dep_verre(b, p, (r, r, .03), '#e3b47e', vop_vers(n), 12, 3)
        b.boule((x * 4.55, -.55, -.32), (1.80, .95, .60), DE_SABLE, bas=DE_SABLEB, sub=3)
    LV = [vop_colle(F0, (x, -2, z))[0] + V((0, .12, 0)) for x, z in ((-3.04, .1), (-3.06, 1.8), (-3.06, 3.6), (-2.78, 4.86), (-1.4, 5.14), (0, 5.17), (1.4, 5.14), (2.78, 4.86), (3.06, 3.6), (3.06, 1.8), (3.04, .1))]; b.tube(LV, [.30, .30, .32, .34, .33, .32, .33, .34, .32, .30, .30], '#ffd9b0', bas='#f0b080', n=9, haut=(0, 1, 0), sub=3)   # la levre
    def touffe(x, y, k, c, m=6):
        for i in range(m): a = i * 6.283 / m + q.uniform(-.3, .3); l = k * q.uniform(.7, 1.1); p, n = vop_colle(F0, (x, y, 10.4)); b.tube([p - V((0, 0, .1)), p + V((C(a) * l * .22, S(a) * l * .15, l * .6)), p + V((C(a) * l * .55, S(a) * l * .3, l * .95))], [(.10, .05), (.09, .04), (.01, .01)], c[i % len(c)], bas='#2a8f8a', n=5, sub=2)
    touffe(-1.5, .6, 1.0, ('#3fc9a8', '#8fe8b0')); touffe(-2.3, .8, .8, ('#8fe8b0', DE_SABLE)); touffe(2.5, .8, .9, ('#3fc9a8', DE_SABLE)); touffe(-.6, .5, .75, ('#8fe8b0', '#3fc9a8'), 5)
    p, n = vop_colle(F0, (.95, .75, 10.9)); dep_anneau(b, p + V((0, 0, .08)), (0, 0, 1), (.72, .60), .20, '#d99a4a', bas='#9a5a3a', n=7); dep_anneau(b, p + V((0, 0, .30)), (0, 0, 1), (.80, .66), .15, '#f0c06a', bas='#c9843a', n=7); b.boule(p + V((0, 0, .1)), (.7, .55, .12), '#a5653a', sub=2)
    b.boule(p + V((-.05, 0, .52)), (.42, .38, .36), '#ff8fb8', bas='#ffd0dc', sub=3); b.tube([p + V((-.1, -.36, .56)), p + V((-.12, -.55, .50))], [.08, .02], '#ffb52e', n=6, sub=1); b.boule(p + V((.45, -.05, .36)), (.18, .17, .22), '#d8fff4', sub=2)   # l'oiseau couve
    for x in (-1, 1): b.tube([p + V((-.10 + x * .17 - .07, -.33, .64)), p + V((-.10 + x * .17, -.36, .60)), p + V((-.10 + x * .17 + .07, -.33, .64))], [.025] * 3, DE_ENCRE, n=5, sub=1)
    d, e, m = P('dort'), P('eveil'), P('machoire', 0, 0, 4.7)
    for x in (-1, 1):
        q = (x * 1.90, -.55, 8.32); p, n = vop_colle(F0, q); n = (n + V((0, -.5, 0))).normalized(); R, X, Y = dep_repere(n); s = X * x; r = (1.12, 1.05, .42); E = vop_oeuf(p, r, R)
        d.boule(p, r, '#ffeccb', bas='#f0c59a', rot=R, sub=4); vop_trait(d, E, [p + n + X * u * 1.10 + Y * z for u, z in ((-.97, .02), (-.55, -.42), (0, -.58), (.55, -.42), (.97, .02))], [.10, .16, .19, .16, .10], DE_ENCRE, sub=4)
        for u, z in ((.45, -.50), (.80, -.26), (1.02, .02)): a, k = vop_colle(E, p + n + s * u * 1.04 + Y * z); d.tube([a, a + s * .22 - Y * .20 + n * .10, a + s * .48 - Y * .26 + n * .10], [.09, .07, .01], DE_ENCRE, n=6, sub=2)
        dep_oeil(e, F0, q, 1.14, 1.24, '#25b8b8', '#8ffaf0', regard=(-x * .05, -.02), pup=.62, ir=.88, n=32, face=.5); e.tube([p + n * .16 + X * 1.19 * C(a) + Y * 1.30 * S(a) for a in (.15, .6, 1.1, 1.571, 2.04, 2.54, 2.99)], [.05, .13, .19, .21, .19, .13, .05], '#ffdcb0', bas='#f0c08e', n=8, haut=n, sub=3)
    m.bloc((0, .80, 3.55), (5.28, 1.10, 2.30), DE_OS, bas='#f0c59a', biseau=.45)
    for i, (u, w, h) in enumerate(((-1.95, 1.26, 1.95), (-.66, 1.36, 2.20), (.70, 1.36, 2.20), (1.98, 1.22, 1.55))): m.bloc((u, .66, 2.62 - h / 2), (w, 1.05, h), '#fffdf4', bas='#ffe6bd', biseau=.52); m.tube([(u - w * .44, .32, 2.42), (u, .14, 2.72), (u + w * .44, .32, 2.42)], [(.26, .24), (.34, .28), (.26, .24)], '#ffaaa0', bas='#ea7f86', n=9, haut=(0, 1, 0))   # quatre dents rondes, dont une usee
    return [b, d, e, m]

# ---- les petites betes
@modele
def scorpion(): # petit scorpion : grosse tete, mini pompon, chaussettes depareillees
    V1, V2, LI = '#b48af0', '#8258cc', '#dcc4ff'; c = P('corps'); K = vop_union([vop_oeuf((0, -.085, .180), (.128, .098, .100))] + [vop_oeuf((x * .070, -.110, .140), (.066, .070, .054)) for x in (-1, 1)], .04); F = vop_union([K, (vop_oeuf((0, .06, .125), (.092, .115, .080)), .05)], .05)
    vop_sculpte(c, F, (-.17, -.22, .02), (.17, .20, .31), .020, V1, bas=V2, peint=lambda p, n: (LI, max(0, min(1, (1 - math.hypot((abs(p.x) - .05) / .066, (p.z - .182) / .070)) / .2))) if n.y < 0 and p.y < -.05 else None)
    for x in (-1, 1):
        dep_oeil(c, K, (x * .056, -.3, .186), .046, .055, '#7b2f7f', '#ff8fc0', regard=(-x * .05, 0), pup=.60, n=18); p, n = vop_colle(K, (x * .108, -.2, .132)); c.boule(p, (.020, .014, .006), DE_ROSE, rot=vop_vers(n), sub=2)
        c.tube([(x * .085, -.06, .10), (x * .135, -.10, .085), (x * .125, -.16, .075)], [.024, .023, .024], V1, bas=V2, n=8, sub=2); c.boule((x * .122, -.195, .080), (.046, .050, .040), V1, bas=V2, sub=3)
        for q, l in ((.018, .034), (-.022, .026)): c.tube([(x * .122 + x * q, -.215, .080), (x * .122 + x * q * 1.1, -.215 - l, .084)], [.026, .018], '#ffa9d2', n=8, sub=1)
        for i in range(3): y = -.01 + i * .062; co = (('#ffffff', DE_ROSE), (DE_TURQ, DE_DORE), ('#ff8a5a', '#ffffff'))[i][x > 0]; c.tube([(x * .06, y, .10), (x * .125, y, .110), (x * .135, y, .055)], [.018, .019, .017], V1, bas=V2, n=7, sub=2); c.tube([(x * .134, y, .070), (x * .137, y, .026), (x * .160, y - .012, .020)], [.024, .023, .019], co, n=9, sub=2); dep_anneau(c, (x * .133, y, .070), (0, 0, 1), .021, .008, '#fffaf0', k=9, n=5)
    vop_trait(c, K, [(-.034, -.3, .137), (-.016, -.3, .126), (0, -.3, .123), (.016, -.3, .126), (.034, -.3, .137)], [.003, .005, .0055, .005, .003], DE_ENCRE, haut=.004); c.boule((0, -.184, .152), (.010, .008, .008), '#ff5fa6', sub=2)
    for x in (-.03, 0, .03): p, n = vop_colle(F, (x, .07 + abs(x), .3)); c.boule(p, (.014, .014, .005), LI, rot=vop_vers(n), sub=2)
    q = P('queue', 0, .12, .15); A = vop_courbe([(0, .15, .145), (0, .215, .19), (0, .235, .265), (0, .195, .335), (0, .125, .365)], [.046, .042, .036, .030, .024], 2)
    for i, (p, w) in enumerate(A[:-1]): u = (A[i + 1][0] - A[max(i - 1, 0)][0]).normalized(); q.boule(p, (w, w, w * .85), V1 if i % 2 == 0 else LI, bas=V2 if i % 2 == 0 else V1, rot=vop_vers(u), sub=3 if i % 2 == 0 else 2)
    dep_pompon(q, (0, .085, .375), .072, (DE_ROSE, '#ffa3d0', '#ffd0e6'), 34, 2); return [c, q]
def dep_cactus(s, z, r, assise=False): # la boule a cotes et ses epines molles ; rend sa surface
    g = vop_oeuf((0, 0, z), (r, r, r * .96)); li = lambda q: 1 if q.y > 0 else max(0, min(1, (math.hypot(q.x / .30, (q.z - z - .02) / .27) - .85) / .35)); f = lambda q: g(q) - .034 * li(q) * C(math.atan2(q.y, q.x) * 10) * min(1, math.hypot(q.x, q.y) / (r * .55))   # le visage reste lisse
    vop_sculpte(s, f, (-r - .1, -r - .1, z - r - .1), (r + .1, r + .1, z + r + .1), .042, '#6fdc82', bas='#1f8f80', peint=lambda p, n: ('#23907c', .75 * li(p) * max(0, min(1, (-.35 - C(math.atan2(p.y, p.x) * 10)) / .5)) * min(1, math.hypot(p.x, p.y) / (r * .6))))
    for i in range(10):
        a = i * .6283
        for b in (-.55, -.12, .32, .76, 1.15):
            d = V((C(a) * C(b), S(a) * C(b), S(b)))
            if (d.y < -.55 and abs(d.x) < .74 and -.6 < d.z < .75) or (b > (.7 if assise else 1) and (i % 2 or assise)) or (assise and d.z < -.5): continue
            p, n = vop_colle(f, V((0, 0, z)) + d * r); n = (n + V((0, 0, .15))).normalized(); s.tube([p - n * .02, p + n * .055, p + n * .10 + V((0, 0, -.012))], [.026, .019, .017], DE_OS, n=6, sub=1); s.boule(p + n * .112 + V((0, 0, -.014)), .027, DE_ROSE, sub=2)
    return f
@modele
def boulepine(): # boule de cactus grognonne
    c = P('corps', 0, 0, .5); F = dep_cactus(c, .52, .40)
    for x in (-1, 1):
        dep_oeil(c, F, (x * .135, -.5, .58), .098, .105, DE_ENCRE, None, regard=(-x * .16, -.10), pup=.4, ir=.52, n=18); p, n = vop_colle(F, (x * .27, -.4, .45)); c.boule(p, (.055, .040, .016), '#ff7a7a', rot=vop_vers(n), sub=2)
        vop_trait(c, F, [(x * .025, -.5, .625), (x * .13, -.5, .690), (x * .26, -.4, .760)], [.030, .045, .020], '#14605e', haut=.050, n=8, sub=4)
    vop_trait(c, F, [(-.10, -.5, .375), (-.05, -.5, .420), (.05, -.5, .420), (.10, -.5, .375)], [.012, .020, .020, .012], '#14403e', haut=.006)
    c.boule((0, 0, .925), (.075, .075, .06), '#2f9f80', sub=2); c.tour((0, 0, .93), [(.06, 0), (.075, .05), (.05, .11), (.01, .15)], '#ff5fa6', bas='#ffa3d0', n=10); L = [c]   # un bouton de fleur encore ferme
    for n, x in (('G', .17), ('D', -.17)): j = P('jambe' + n, x, 0, .18); j.tube([(x, 0, .22), (x, -.01, .07)], [.075, .065], '#2f9f80', bas='#1a6f68', n=9, sub=2); j.boule((x * 1.05, -.05, .055), (.10, .14, .058), '#2f9f80', bas='#1a6f68', sub=3); L.append(j)
    return L
def dep_fleur(s, p, r, n, cols, coeur=DE_DORE, k=7): # grande fleur ouverte vers n
    R, X, Y = dep_repere(n); p = V(p); n = V(n).normalized()
    for w, h, c, o in ((1.0, .10, cols[0], 0), (.68, .26, cols[1], .45)):
        for i in range(k): a = i * 6.283 / k + o; u = X * C(a) + Y * S(a); s.tube([p + n * r * .02, p + u * r * w * .55 + n * r * h, p + u * r * w * .95 + n * r * h * 1.5], [(r * .14, r * .06), (r * .27 * w ** .5, r * .06), (r * .13, r * .04)], c, n=8, haut=n, sub=3)
    s.boule(p + n * r * .18, (r * .24, r * .24, r * .17), coeur, bas='#ff9a3e', rot=R, sub=3)
@modele
def boulefleur(): # la meme, ravie, assise, une grosse fleur sur la tete
    c = P('corps'); F = dep_cactus(c, .39, .40, True)
    for x in (-1, 1):
        vop_trait(c, F, [(x * .135 - .075, -.5, .425), (x * .135, -.5, .500), (x * .135 + .075, -.5, .425)], [.016, .026, .016], DE_ENCRE, haut=.008, sub=5); p, n = vop_colle(F, (x * .265, -.4, .345)); c.boule(p, (.065, .048, .018), DE_ROSE, rot=vop_vers(n), sub=2)
        c.tube([(x * .16, -.24, .12), (x * .19, -.43, .085)], [.08, .07], '#2f9f80', bas='#1a6f68', n=9, sub=2); c.boule((x * .20, -.49, .125), (.082, .055, .115), '#2f9f80', bas='#1a6f68', sub=3); c.boule((x * .20, -.538, .135), (.050, .016, .068), '#a8f0b0', sub=2)
    p, n = vop_colle(F, (0, -.5, .315)); c.boule(p, (.095, .030, .075), '#8e2850', sub=3); c.boule(p + V((0, -.018, -.028)), (.060, .022, .036), '#ff7f9c', sub=2); vop_trait(c, F, [(-.14, -.5, .405), (-.08, -.5, .388), (0, -.5, .382), (.08, -.5, .388), (.14, -.5, .405)], [.008, .014, .014, .014, .008], '#14403e', haut=.016)
    dep_fleur(c, (0, -.02, .77), .40, (0, -.32, 1), ('#ff5fa6', '#ffa3d0')); return [c]
@modele
def cigale(): # grosse cigale myope et ravie sur son caillou
    a = P('caillou'); G = vop_union([vop_oeuf((-.03, .03, .20), (.45, .40, .32)), vop_oeuf((.02, -.02, .35), (.46, .44, .27)), vop_oeuf((.26, -.12, .12), (.24, .26, .20))], .07); vop_sculpte(a, vop_moins(vop_moins(G, lambda q: q.z + .03, .03), lambda q: .59 - q.z + .06 * q.x, .05), (-.6, -.55, -.1), (.65, .6, .75), .055, '#f0a868', bas=DE_ROCHEB, bruit=.035, freq=4, peint=lambda p, n: ('#ffd9a0', max(0, min(1, (n.z - .55) / .3))))
    for L in ([(-.30, -.5, .40), (-.24, -.5, .30), (-.30, -.5, .21)], [(-.30, -.5, .40), (-.20, -.5, .44)], [(.12, -.5, .33), (.18, -.5, .24)]): vop_trait(a, G, L, [.006] + [.012] * (len(L) - 2) + [.006], DE_ROCHEB, haut=.012, n=5)
    T1, T2, OR = '#35b8b8', '#1f6f9a', DE_DORE; c = P('corps', 0, 0, .6); F = vop_union([vop_oeuf((0, .03, .80), (.215, .190, .225)), vop_oeuf((0, .01, .94), (.17, .15, .12))], .08); K = vop_union([vop_oeuf((0, -.03, 1.09), (.235, .175, .155))] + [vop_oeuf((x * .10, -.08, 1.03), (.11, .11, .085)) for x in (-1, 1)], .06)
    vop_sculpte(c, F, (-.3, -.25, .5), (.3, .3, 1.15), .036, T1, bas=T2); vop_sculpte(c, K, (-.32, -.28, .85), (.32, .22, 1.32), .030, '#4fcdbf', bas=T1)
    for x in (-1, 1):
        c.boule((x * .222, -.055, 1.13), (.085, .080, .095), '#fffaf0', sub=3); c.boule((x * .235, -.090, 1.125), (.055, .055, .062), DE_ENCRE, sub=2); c.boule((x * .245, -.138, 1.150), (.014, .010, .016), '#ffffff', sub=1)
        p, n = vop_colle(K, (x * .155, -.3, 1.02)); c.boule(p, (.042, .030, .010), DE_ROSE, rot=vop_vers(n), sub=2)
        c.tube([(x * .09, -.02, 1.22), (x * .15, -.04, 1.33), (x * .24, -.06, 1.36)], [.014, .011, .009], T2, n=6); c.boule((x * .25, -.06, 1.36), .026, DE_ROSE, sub=2)
        c.tube([(x * .16, -.06, .92), (x * .27, -.13, .86), (x * .19, -.215, .84)], [.034, .030, .030], T2, n=8, sub=3); c.boule((x * .175, -.225, .845), .042, T2, sub=2); c.tube([(x * .15, -.08, .68), (x * .21, -.22, .72), (x * .20, -.31, .64)], [.050, .046, .038], T2, n=8, sub=3); c.boule((x * .205, -.335, .635), (.052, .070, .036), T2, sub=2)
        c.tube([(x * .0, -.02, 1.255), (x * .10, -.17, 1.245), (x * .19, -.235, 1.14), (x * .23, -.225, 1.055)], [.05, .075, .060, .010], OR, bas='#f0953a', n=9, sub=4)
    for x, z, l in ((-.06, 1.03, .05), (.02, .995, .0), (.09, 1.02, .03)): c.tube([(x * .5, .02, 1.255), (x, -.18, 1.225), (x * 1.3, -.245, 1.12), (x * 1.5 + .02, -.230, z + .04)], [.055, .070, .055, .008], OR, bas='#f0953a', n=9, sub=4)
    for x, y, h in ((-.05, .03, .08), (.03, .0, .11), (.09, .04, .07)): c.tube([(x * .4, .03, 1.23), (x, y, 1.27 + h * .5), (x * 1.8, y + .05, 1.26 + h)], [.05, .04, .008], OR, n=7)
    vop_trait(c, K, [(-.095, -.3, .995), (-.05, -.3, .972), (0, -.3, .966), (.05, -.3, .972), (.095, -.3, .995)], [.007, .012, .013, .012, .007], '#5a1f4a', haut=.003); p, n = vop_colle(K, (0, -.3, .955)); c.boule(p, (.045, .018, .026), '#8e2850', sub=2)
    w = P('ailes', 0, .1, 1.0)
    for x in (-1, 1):
        for l, r, z, co, h in ((x * .20, .155, .60, '#c4fbf0', 0), (x * .11, .12, .70, '#9fe8f4', .035)):
            w.tube([(x * .07, .17 + h, 1.0), (l * 1.1, .235 + h, .88), (l * 1.35, .270 + h, .74), (l * 1.25, .285 + h, z)], [(.05, .016), (r * .85, .016), (r, .016), (r * .55, .012)], co, bas='#7fd0ee', n=10, haut=(0, 1, 0), sub=3)
        for l in (.12, .20, .27): w.tube([(x * .08, .19, .99), (x * l, .262, .86), (x * l * 1.25, .295, .70)], [.007, .008, .004], '#2f8fb8', n=4, sub=2)
    v = P('flammev', 0, 0, 0); g = vop_oeuf((0, -.045, .785), (.150, .150, .165)); vop_sculpte(v, g, (-.2, -.25, .58), (.2, .15, .99), .032, DE_TURQ, bas='#a8fff0')
    for z in (.72, .79, .86): vop_trait(v, g, [(-.11, -.2, z), (0, -.25, z - .012), (.11, -.2, z)], [.004, .009, .004], '#1fa8b0', haut=.002, n=5)
    return [a, c, w, v]
@modele
def lezardrond(): # lezard a lunettes de feuilles qui ronfle dans une petite coquille
    b = P('lezard'); L1, L2, CR = '#ff8f5e', '#d9486e', '#ffe6bd'; n0 = len(b.bm.verts); N = 40; A = [] # la coquille : une spirale qui grossit, l'ouverture vers -Y
    for i in range(N): a = (N - 1 - i) * .36; d = .152 * math.exp(-.165 * a); A.append(((.012 * a, .09 + S(a) * d, .236 - C(a) * d), d * .56 + .002))
    b.tube([p for p, w in A], [w for p, w in A], '#ffffff', n=14, sub=1)
    for i, v in enumerate(list(b.bm.verts)[n0:]): r = max(0, i // 14 - 2); c = mix(lin(['#b79cf2', '#fff0e2', '#ffb0cc'][(r // 2) % 3]), lin('#8f6fd0'), .5 * max(0, 1 - v.co.z / .16)); v[b.col] = (*c, 1)
    dep_anneau(b, (0, .055, .085), (0, 1, .06), .092, .022, '#fff0e2', bas='#f0b8c0', k=20, n=8); b.boule((0, .06, .085), (.085, .03, .080), '#8a4a7a', sub=3)
    b.tube([(0, .10, .08), (0, -.02, .075), (0, -.12, .075)], [.066, .070, .055], L1, bas=L2, n=12, sub=3)
    K = vop_union([vop_oeuf((0, -.185, .100), (.108, .098, .068))] + [vop_oeuf((x * .062, -.215, .080), (.058, .062, .044)) for x in (-1, 1)] + [vop_oeuf((x * .055, -.150, .150), (.044, .044, .040)) for x in (-1, 1)], .035)
    vop_sculpte(b, K, (-.15, -.31, .01), (.15, -.06, .22), .017, L1, bas='#ff7a5e', peint=lambda p, n: (CR, max(0, min(1, (.066 - p.z) / .012))))
    for x in (-1, 1):
        p = V((x * .050, -.262, .137)); n = V((x * .22, -1, .42)); R, X, Y = dep_repere(n); s = X * x
        b.tube([p - s * .043 - Y * .006, p + Y * .002, p + s * .048 + Y * .016, p + s * .076 + Y * .038], [(.022, .010), (.040, .013), (.030, .010), (.003, .003)], '#1f8a5a', bas='#0f5a4e', n=10, haut=n, sub=3)   # verre en feuille
        b.tube([p - s * .040 + n.normalized() * .013, p + n.normalized() * .016, p + s * .066 + Y * .032 + n.normalized() * .010], [.003, .004, .002], '#a8f0a0', n=5, sub=2); b.tube([p + n.normalized() * .013 - s * .016 + Y * .020, p + n.normalized() * .013 - s * .002 + Y * .024], [.005, .004], '#ffffff', n=5, sub=1)
        b.boule((x * .020, -.283, .108), (.006, .005, .005), '#8a2a4e', sub=1); q, m = vop_colle(K, (x * .098, -.25, .084)); b.boule(q, (.020, .014, .005), DE_ROSE, rot=vop_vers(m), sub=2)
        b.tube([(x * .06, -.04, .055), (x * .135, -.09, .040), (x * .125, -.215, .026)], [.028, .026, .022], L1, bas=L2, n=9, sub=3)
        for q in (-1, 0, 1): b.tube([(x * .122, -.215, .022), (x * .122 + q * .026, -.262 + abs(q) * .008, .018)], [.015, .014], L1, bas=L2, n=6, sub=1)
    b.tube([(-.020, -.262, .140), (.020, -.262, .140)], [.006, .006], '#0f5a4e', n=6, sub=1)
    vop_trait(b, K, [(-.075, -.3, .082), (-.035, -.3, .072), (0, -.3, .074), (.035, -.3, .072), (.075, -.3, .082)], [.003, .005, .005, .005, .003], '#8a2a4e', haut=.001); b.tube([(.030, -.272, .070), (.034, -.292, .056), (.034, -.292, .036)], [(.014, .006), (.017, .006), (.013, .005)], '#ff6f9f', n=8, haut=(0, -1, .3), sub=2)
    b.boule((-.088, -.300, .118), .036, '#bff4ff', bas='#7fd4ff', sub=3); b.boule((-.098, -.329, .132), .008, '#ffffff', sub=1); b.tube([(-.022, -.288, .110), (-.056, -.300, .114)], [.005, .009], '#bff4ff', n=6, sub=1)   # la bulle du ronfleur
    for i in range(4): p, n = vop_colle(K, (0, -.215 + i * .036, .2)); b.boule(p, (.010, .016, .016), '#ffd166', sub=2)
    b.tube([(.05, .02, .04), (.17, .02, .032), (.245, .12, .030), (.215, .235, .026), (.12, .275, .022), (.09, .235, .020)], [.040, .036, .030, .024, .016, .006], L1, bas=L2, n=9)
    for p, w in vop_courbe([(.17, .02, .062), (.245, .12, .056), (.215, .235, .048)], [.013, .011, .008], 3): b.boule(p, (w, w, w), '#ffd166', sub=1)
    return [b]

# ---- les gens du village
def dep_bouge(s, f, pivot=None): # deplace toute une piece ; f : point -> point
    for v in s.bm.verts: v.co = f(v.co)
    s.pivot = V(pivot) if pivot else V(f(s.pivot))
def dep_coiffe(t, D, PL, col, bas, a=(-.55, -.45, .7), b=(.55, .60, 1.62), pas=.045): vop_sculpte(t, vop_moins(D, PL, .04), a, b, pas, col, bas=bas) # bonnet ou cheveux : la part d'un oeuf d'un cote d'un plan
@modele
def rotule(): # Mamie Rotule, la doyenne : toute petite et voutee, chignon tenu par un osselet, colliers de galets, gros genoux
    PE, B1, B2 = '#c98a62', '#fbf5ef', '#c9b6dc'; L = humain(PE, B1, '#e0563f', '#ffd166', barbe=False, os=False, main=PE, nez='#d9705a'); c, t = vop_epure(L)[:2]
    c.boule((0, .15, .60), (.27, .22, .20), '#e0563f', sub=3)
    dep_coiffe(t, vop_oeuf((0, .07, 1.05), (.425, .38, .39)), lambda q: q.y + .04 + (q.z - 1.0) * .72, B1, B2)
    for x in (-1, 1): t.tube([(x * .02, -.22, 1.35), (x * .20, -.285, 1.235), (x * .35, -.19, 1.11), (x * .40, -.04, .95)], [.045, .075, .07, .03], B1, bas=B2, n=9); t.tube([(x * .06, -.335, 1.165), (x * .15, -.350, 1.185), (x * .25, -.30, 1.13)], [.026, .042, .015], B1, n=8); t.boule((x * .385, -.03, .86), (.045, .04, .055), '#3fb8c0', sub=2)
    for x in (-1, 1):
        for i in range(2): vop_trait(t, VOP_FACE, [(x * .215, -.4, 1.045 - i * .035), (x * .275, -.4, 1.050 - i * .055)], [.008, .004], '#8a4a3c', haut=.001, n=5, sub=2)   # rides du rire
    t.boule((0, .13, 1.545), (.225, .215, .195), B1, bas=B2, sub=4); BU = vop_oeuf((0, .13, 1.545), (.225, .215, .195)); vop_ruban(t, BU, [(C(k * .75) * (.23 - k * .012), .13 + S(k * .75) * (.23 - k * .012), 1.46 + k * .017) for k in range(13)], [.006] + [.013] * 11 + [.004], .012, (B2, B2, B2), sub=2); dep_osselet(t, (-.36, .08, 1.50), (.36, .08, 1.64), .036)
    t.tube([(-.13, -.300, .840), (0, -.335, .790), (.13, -.300, .840)], [.008, .018, .008], '#7c2230', n=6); t.bloc((.035, -.338, .788), (.045, .03, .04), '#fffaf0', biseau=.012)
    for z, r, k, w in ((.70, .20, 9, .050), (.585, .285, 11, .058)): # colliers de galets
        for i in range(k): a = i * 6.283 / k; c.boule((C(a) * r, -.03 + S(a) * r * .95, z - .06 * max(0, -S(a))), (w, w * .8, w * .9), ['#3fb8c0', '#fff3d6', '#8f5fd0', '#ffb04a'][i % 4], sub=2)
    for j, x in ((L[3], 1), (L[5], -1)): vop_trie(j, lambda p, n: p.z > .15); j.tube([(x * .15, 0, .40), (x * .17, -.05, .26), (x * .15, 0, .10)], [.075, .075, .075], PE, n=10, sub=2); j.boule((x * .175, -.085, .245), (.118, .112, .112), PE, bas='#b8724e', sub=3); j.boule((x * .175, -.180, .262), (.055, .022, .045), '#e59a78', sub=2)
    can = L[4]; can.tube([(-.45, -.17, -.10), (-.46, -.17, .22), (-.45, -.17, .50), (-.44, -.24, .60), (-.44, -.33, .56)], [.030, .028, .030, .032, .030], '#a5653a', bas='#7a4526', n=8)
    K = .86; F = lambda q: V((q.x, q.y - .30 * max(0, q.z - .45), q.z + .11))
    dep_bouge(c, F); dep_bouge(t, lambda q: V((q.x, q.y - .19, q.z + .02))); [dep_bouge(L[i], lambda q: V((q.x, q.y - .07, q.z + .10))) for i in (2, 4)]
    for s in L: dep_bouge(s, lambda q: q * K)
    return L
@modele
def rondine(): # Rondine, la musicienne sourde : ronde, foulard turquoise noue, cercles peints, tambour a la ceinture
    PE, N1, N2, FO, FB = '#94583a', '#4a2a3c', '#2a1626', '#2fd0c8', '#1a8fa8'; L = humain(PE, N1, '#ffb52e', '#e8563f', barbe=False, os=False, main=PE, nez='#7d4429'); c, t = vop_epure(L, True)[:2]
    c.boule((0, -.02, .45), (.405, .39, .26), '#ffb52e', bas='#f08a2e', sub=4); F = vop_union([vop_oeuf((0, -.02, .45), (.405, .39, .26))] + VOP_CORPS, .08)
    vop_trie(t, lambda p, n: p.y < -.24 and n == 42 and abs(p.z - .92) < .01)
    D = vop_oeuf((0, .07, 1.08), (.445, .395, .40)); PL = lambda q: q.y + .02 + (q.z - 1.0) * .95 if q.y < .3 else .9 - q.z; dep_coiffe(t, D, PL, FO, FB, pas=.064)
    for x, y, z, r in [(x * a, b, g, h) for x in (-1, 1) for a, b, g, h in ((.36, -.10, 1.06, .085), (.39, .02, .97, .095), (.38, .13, .88, .10), (.26, .30, .82, .12), (.09, .36, .80, .12))] + [(-.17, -.255, 1.21, .06), (.17, -.255, 1.21, .06), (.06, -.285, 1.235, .055), (-.06, -.285, 1.235, .055)]: t.boule((x, y, z), r, N1, bas=N2, sub=3 if r > .11 else 2, bruit=.02, freq=9)   # boucles
    t.tube([(-.36, -.09, 1.17), (-.20, -.27, 1.30), (0, -.32, 1.35), (.20, -.27, 1.30), (.36, -.09, 1.17)], [(.05, .06), (.065, .07), (.065, .07), (.065, .07), (.05, .06)], FO, bas=FB, n=9)
    for x in (-1, 1): t.tube([(x * .02, -.30, 1.41), (x * .15, -.30, 1.53), (x * .27, -.27, 1.55), (x * .33, -.24, 1.47)], [(.05, .035), (.10, .045), (.095, .04), (.02, .02)], FO, bas=FB, n=9, haut=(0, 1, 0))
    t.boule((0, -.325, 1.415), (.075, .06, .07), '#7ff0e4', sub=3); vop_pois(t, D, [(S(a) * C(b), -C(a) * C(b), 1.08 + S(b)) for a, b in ((1.9, .5), (-1.9, .5), (2.7, .3), (-2.7, .3), (3.14, .8), (2.1, 1.0), (-2.1, 1.0))], .05, '#ffe8a0')
    t.boule((0, -.345, .935), (.085, .070, .070), '#7d4429', sub=3)
    for x in (-1, 1):
        p, n, X, Y = dep_oeil(t, VOP_FACE, (x * .135, -.4, 1.055), .076, .092, DE_ENCRE, None, pup=.4, ir=.74, regard=(0, .02), n=18); s = X * x
        for u, z in ((.78, .72), (1.0, .35)): t.tube([p + n * .012 + s * .076 * u + Y * .092 * z, p + n * .022 + s * (.076 * u + .030) + Y * (.092 * z + .026)], [.010, .003], DE_ENCRE, n=5, sub=1)
        t.tube([(x * .075, -.325, 1.185), (x * .15, -.315, 1.215), (x * .225, -.275, 1.175)], [.012, .021, .008], N2, n=7)
        p, n = vop_colle(VOP_FACE, (x * .235, -.4, .915)); R = vop_vers(n); t.boule(p, (.066, .066, .010), '#fff3d6', rot=R, sub=2); t.boule(p + n * .004, (.044, .044, .010), '#ff6a4a', rot=R, sub=2); t.boule(p + n * .008, (.018, .018, .009), '#fff3d6', rot=R, sub=2); dep_anneau(t, (x * .40, -.05, .84), (0, 1, 0), .05, .012, DE_DORE, k=12, n=6)
    p, n = vop_colle(VOP_FACE, (0, -.4, .825)); t.boule(p, (.080, .022, .045), '#7c2230', sub=3); t.boule(p + V((0, -.010, .022)), (.062, .018, .014), '#fffaf0', sub=2); t.boule(p + V((0, -.012, -.024)), (.045, .016, .014), '#ff7f8f', sub=2)
    dep_anneau(c, (0, -.02, .37), (0, 0, 1), (.415, .400), .035, FO, bas=FB, k=24, n=7)
    for i, r in ((2, 1), (4, -1)): # cercles peints sur les bras
        for a, (x, y, z), q in ((0, (.385, -.02, .535), .050), (1, (.440, -.04, .405), .042)): p = V((r * x, y, z)); n = V((r * .75, -.65, .18)).normalized(); R = vop_vers(n); p = p + n * .062; L[i].boule(p, (q, q, .012), '#fff3d6', rot=R, sub=2); L[i].boule(p + n * .005, (q * .6, q * .6, .011), ['#ff6a4a', FO][a], rot=R, sub=2)
    p, n = V((.13, -.335, .33)), V((.22, -.72, .66)).normalized(); R = vop_vers(n); c.tour(p, [(.10, 0), (.145, .03), (.155, .09), (.165, .16), (.165, .175)], '#e0563f', rot=R, n=20, bas='#a8323a'); c.tour(p + n * .165, [(.175, 0), (.180, .012), (.165, .026), (.02, .030)], '#fff3d6', rot=R, n=20); _, X, Y = dep_repere(n)
    for i in range(8): a = i * .7854; u = X * C(a) + Y * S(a); w = X * C(a + .39) + Y * S(a + .39); c.tube([p + u * .172 + n * .160, p + w * .155 + n * .03], [.010, .010], DE_DORE, n=5, sub=1); c.boule(p + u * .178 + n * .165, .018, DE_DORE, sub=1)
    c.boule(p + n * .195, (.06, .06, .006), '#ff8a5a', rot=R, sub=2); return L
@modele
def grain(): # Grain : petit joufflu au bonnet trop large ; une petite pince violette depasse de sa poche
    PE, BO, BB, CR = '#c9825a', '#e8873a', '#b0522e', '#fff0cf'; L = humain(PE, '#3a2030', '#3f9fe8', '#bfeaff', barbe=False, os=False, main=PE, nez='#b0664a'); c, t = vop_epure(L, True)[:2]; vop_trie(t, lambda p, n: p.y < -.24 and n == 42 and abs(p.z - .92) < .01)
    D = vop_union([vop_oeuf((0, .06, 1.16), (.50, .455, .37)), (vop_tige((.05, .06, 1.45), (.30, .05, 1.62), .20, .13), .15), (vop_tige((.30, .05, 1.62), (.50, .0, 1.50), .13, .075), .06)], .1); PL = lambda q: q.z - 1.105 - .10 * max(0, -q.y)
    dep_coiffe(t, D, PL, BO, BB, (-.6, -.5, .95), (.68, .62, 1.85), .050); dep_anneau(t, (0, .055, 1.14), (0, .10, 1), (.485, .455), .065, CR, bas='#e0b98a', k=22, n=8); dep_pompon(t, (.545, -.01, 1.43), .085, (CR, '#ffe0b0'), 26, 1)
    vop_ruban(t, D, [(.0, -.5, 1.24), (.02, -.4, 1.42), (.06, -.2, 1.62), (.12, .1, 1.72)], [.006, .010, .010, .006], .012, (BB,) * 3)
    for i in range(4): p, n = vop_colle(D, (.01 + i * .012, -.45, 1.27 + i * .075)); X = V((.045, 0, 0)); t.tube([p - X + n * .006, p + X + n * .006], [.010, .010], CR, n=5, sub=1)   # grosse couture
    p, n = vop_colle(D, (-.27, -.4, 1.33)); R, X, Y = dep_repere(n); t.boule(p, (.10, .095, .018), '#ffd166', rot=R, sub=2)
    for a in range(5): u = X * C(a * 1.257) + Y * S(a * 1.257); t.tube([p + u * .075 + n * .012, p + u * .125 + n * .002], [.008, .008], CR, n=5, sub=1)
    t.boule((0, -.330, .945), (.070, .060, .058), '#b0664a', sub=3)
    for x in (-1, 1):
        t.boule((x * .20, -.17, .86), (.155, .145, .125), PE, sub=3); t.boule((x * .245, -.285, .875), (.062, .030, .046), '#ff7f6a', rot=(0, 0, x * .5), sub=2); t.tube([(x * .40, .02, 1.13), (x * .43, .02, .98), (x * .41, .0, .82)], [(.05, .10), (.055, .13), (.03, .07)], BO, bas=BB, n=10, haut=(0, 1, 0), sub=3); t.tube([(x * .41, 0, .82), (x * .41, -.01, .66)], [.014, .014], CR, n=6, sub=1); t.boule((x * .41, -.01, .65), .032, CR, sub=2)
        dep_oeil(t, VOP_FACE, (x * .125, -.4, 1.035), .064, .078, DE_ENCRE, None, blanc=DE_ENCRE, pup=.4, ir=.7, n=18)
    t.tube([(-.055, -.318, .848), (0, -.335, .832), (.055, -.318, .848)], [.006, .013, .006], '#7c2230', n=6); t.boule((0, -.300, .795), (.08, .05, .045), PE, sub=2)
    c.boule((0, -.215, .415), (.265, .215, .185), '#ffd166', bas='#f09a3e', sub=4); G = vop_oeuf((0, -.215, .415), (.265, .215, .185)); vop_trait(c, G, [(-.24, -.3, .47), (-.13, -.4, .535), (0, -.42, .55), (.13, -.4, .535), (.24, -.3, .47)], [.018, .026, .026, .026, .018], CR, haut=.004, n=7)
    for x in (-1, 1): vop_trait(c, G, [(x * .20, -.5, .42), (x * .13, -.5, .31), (x * .02, -.5, .27)], [.006, .007, .006], '#c96a2e', haut=0, n=5)
    c.tube([(.03, -.34, .50), (.05, -.385, .60), (.05, -.41, .655)], [.036, .034, .036], DE_VIO, bas=DE_VIOB, n=9, sub=3); c.boule((.05, -.415, .69), (.066, .055, .060), DE_VIO, bas=DE_VIOB, sub=3)   # la pince
    for q, l in ((.040, .075), (-.034, .060)): c.tube([(.05 + q, -.418, .705), (.05 + q * 1.15, -.425, .705 + l)], [.036, .024], '#c9a2f7', bas=DE_VIO, n=8, sub=2)
    dep_pompon(c, (-.12, -.33, .60), .055, (DE_ROSE, '#ffa3d0', '#ffd0e6'), 24, 1); return L
