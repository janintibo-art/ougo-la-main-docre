# ---------------------------------------------------------------- terre 8 : les gens de Port-Coquille et la Baleine Pale (noms propres a ce fichier : arp_)
def arp_collier(c, cols, z=.66, r=.17, n=11):
    for i in range(n): a = i / n * 6.283; c.boule((C(a) * r * 1.25, S(a) * r * 1.1 - .02, z - .05 * max(0, -S(a))), (.05, .04, .05), cols[i % len(cols)], sub=1)
@modele
def bigorneau(): # Mamie Bigorneau : une coquille en chignon, un chale de filet
    L = humain('#8a5236', '#f4f0ff', ARD_CO, ARD_CR, barbe=False, os=False, main='#8a5236', nez='#73402a'); c, t = L[0], L[1]
    n = 26; Q = []
    for i in range(n + 1): k = i / n; a = k * 3.0 * 6.283 + .6; r = .40 * (1 - k) ** 1.05; Q.append(((C(a) * r, .12 + S(a) * r, 1.30 + k * .62), .20 * (1 - k) + .03))
    for i in range(0, n, 2): t.tube([p for p, _ in Q[i:i + 3]], [w for _, w in Q[i:i + 3]], (ARD_TU, ARD_CR)[i // 2 % 2], n=8, sub=2)
    c.tour((0, -.01, .56), [(.36, -.10), (.38, -.02), (.26, .12), (.14, .18)], ARD_TU, bas=ARD_TUB, n=24); arp_collier(c, ('#ffffff', ARD_RO, ARD_JA)); return L
@modele
def pilou(): # Pilou, petit mousse : un bonnet raye, les cheveux tres bien coiffes, une bouee
    L = humain('#d99a6c', '#5a2f2a', '#fff6e6', ARD_TU, barbe=False, os=False, main='#d99a6c', nez='#c47a54'); c, t = L[0], L[1]
    for z, r in ((1.22, .47), (1.31, .45), (1.40, .39), (1.48, .29)): t.tour((0, .10, z), [(r - .05, 0), (r, .035), (r - .03, .09), (.02, .10)], ARD_CO if z in (1.22, 1.40) else '#fff6e6', bas=ARD_COB if z in (1.22, 1.40) else ARD_AB, n=22, rot=(-.10, 0, 0))
    t.boule((0, .12, 1.62), .10, ARD_JA, sub=2); L[0].tube([(C(a) * .46, S(a) * .44, .36 + .02 * S(a * 2)) for a in (i / 12 * 6.283 for i in range(13))], [.115] * 13, ARD_JA, bas='#f08a3a', n=9, sub=2)
    for a in (.4, 1.7, 2.9, 4.2, 5.4): c.boule((C(a) * .50, S(a) * .48, .38), (.10, .10, .125), ARD_CO, sub=2)
    return L
@modele
def nacre(): # Tata Nacre, plongeuse : une bulle sur le front, une combinaison d'algues, un ormeau dans le dos
    L = humain('#6f3f2a', '#1f2a4f', ARD_TUB, '#4fd08a', barbe=False, os=False, main='#6f3f2a', nez='#5c3222'); c, t = L[0], L[1]
    t.tube([(-.40, -.02, 1.20), (-.24, -.30, 1.25), (0, -.38, 1.27), (.24, -.30, 1.25), (.40, -.02, 1.20)], [(.05, .03)] * 5, ARD_JA, n=7, sub=2)
    for x in (-1, 1): t.boule((x * .14, -.355, 1.29), (.115, .06, .10), '#bff4ff', bas='#5fc8e8', sub=3); t.boule((x * .14 - .04, -.41, 1.33), (.03, .012, .025), '#ffffff', sub=1)
    t.tube([(0, .30, 1.10), (.03, .44, .90), (0, .46, .62), (.04, .42, .36)], [.13, .11, .09, .03], '#1f2a4f', n=9, sub=3)
    arp_collier(c, ('#ffffff', '#e8f4ff', '#ffd9ec')); c.boule((0, .34, .46), (.24, .12, .28), ARD_RO, bas=ARD_VI, sub=3, bruit=.03, freq=8); return L
@modele
def baleine(): # la Baleine Pale : 13 m, ventre a z = 0, face vers -y, les joues gonflees. 'baisse' : paupieres closes
    B, BB, V1 = '#f1eefb', '#b9b6e0', '#ffffff'
    F = vop_union([vop_oeuf((0, -1.6, 2.3), (3.1, 4.2, 2.35)), vop_oeuf((0, 2.6, 1.9), (2.2, 3.6, 1.7)), (vop_tige((0, 4.6, 1.7), (0, 7.4, 2.7), 1.05, .38), 1.2)] + [(vop_oeuf((x * 1.95, -3.7, 1.75), (1.35, 1.45, 1.15)), .8) for x in (-1, 1)], 1.2)
    c = P('corps', 0, 0, 1.6); vop_sculpte(c, F, (-3.6, -6.2, -.3), (3.6, 8.2, 5.1), .34, B, bas=BB, peint=lambda p, n: ('#d6d3f0', .55 * max(0, min(1, (1.35 - p.z) * 1.5)) * (abs(C(p.x * 3.4)) > .35)))
    c.tube([deo_face(F, x, 1.72 - .28 * (1 - (x / 2.4) ** 2), -30)[0] for x in (-2.4, -1.4, -.5, .5, 1.4, 2.4)], [.05, .085, .10, .10, .085, .05], '#8f86b8', n=8, sub=2)   # la bouche, tres serree
    for x in (-1, 1): p, n = deo_face(F, x * 2.1, 2.0, -30); c.boule(p, (.55, .42, .14), '#ffc4d8', rot=vop_vers(n), sub=3)
    P0 = [deo_face(F, x * 1.62, 3.02, -30) for x in (-1, 1)]; o = P('yeux'); f = P('baisse')
    for x, (p, n) in zip((-1, 1), P0):
        a = math.atan2(n.x, -n.y); R = (0, 0, a); D = V((n.x, n.y, 0)).normalized(); X = V((C(a), S(a), 0))
        o.boule(p, (.42, .20, .46), '#fffaf0', rot=R, sub=3); o.boule(p + D * .12, (.29, .13, .34), '#4f6fd0', rot=R, sub=3); o.boule(p + D * .17, (.20, .11, .25), '#2a1622', rot=R, sub=2); o.boule(p + D * .24 + X * .08 + V((0, 0, .12)), (.08, .04, .09), '#ffffff', sub=1)
        f.boule(p + D * .02, (.47, .25, .50), '#dedaf4', bas='#c4c0e6', rot=R, sub=3); f.tube([p + D * .28 + X * u * .36 + V((0, 0, -.16 - .12 * (1 - u * u))) - D * .12 * u * u for u in (-1, -.5, 0, .5, 1)], [.03, .05, .06, .05, .03], '#6f669c', n=6, sub=2)
    L = [c, o, f]
    for i, (x, y) in enumerate(((-.75, -1.4), (0, -.9), (.75, -1.4))): # les events, et leurs bouchons de Blanc
        z = max(q / 40 for q in range(100, 230) if F(V((x, y, q / 40))) < 0); c.tour((x, y, z - .10), [(.42, 0), (.44, .14), (.34, .22), (.26, .16), (.24, .02), (.02, .02)], '#cfcaf0', bas=BB, n=16)
        q = P('bouchon%d' % i, x, y, z); q.tour((x, y, z - .02), [(.24, 0), (.36, .22), (.38, .42), (.20, .62), (.02, .66)], '#ffffff', bas='#dfe6ff', n=14); L.append(q)
    for n, x in (('G', 1), ('D', -1)):
        q = P('nageoire' + n, x * 2.6, -1.0, 1.3); q.tube([(x * 2.3, -1.2, 1.4), (x * 3.6, -.7, 1.0), (x * 4.7, .4, .75), (x * 5.1, 1.3, .8)], [(.75, .30), (.85, .22), (.60, .15), (.12, .06)], B, bas=BB, n=12, sub=4, haut=(0, 0, 1)); L.append(q)
    q = P('queue', 0, 7.0, 2.6)
    for x in (-1, 1): q.tube([(0, 7.0, 2.6), (x * 1.0, 7.9, 2.9), (x * 2.1, 8.4, 3.2), (x * 2.9, 8.3, 3.3)], [(.50, .28), (.75, .20), (.55, .13), (.08, .05)], B, bas=BB, n=10, sub=3)
    return L + [q]
