# ---------------------------------------------------------------- terre 8 : l'Archipel des Coquilles, le decor (noms propres a ce fichier : ard_ et ARD_)
ARD_CO, ARD_COB, ARD_CR, ARD_AB, ARD_RO, ARD_TU, ARD_TUB, ARD_JA, ARD_VI = '#ff7f6e', '#c9406a', '#fff0d8', '#ffc4a0', '#ff9fc0', '#35c9c0', '#177f96', '#ffd34f', '#8f6fe0'
ARD_BO, ARD_BOB = '#c98a62', '#7d4a50'
def ard_branche(s, p, d, l, r, col, bas, g, prof=2, plat=1.0): # corail qui se ramifie, bouts clairs
    p, d = V(p), V(d).normalized(); q = p + d * l; m = (p + q) / 2 + V((g.uniform(-.08, .08), g.uniform(-.08, .08) * plat, 0)) * l
    s.tube([p, m, q], [r, r * .85, r * .72], col, bas=bas, n=6, sub=1)
    if prof == 0: s.boule(q, (r * .95,) * 3, ARD_CR, sub=1); return
    for k in range(2 if prof < 2 else 3):
        a = g.uniform(0, 6.283); e = V((C(a), S(a) * plat, g.uniform(.5, 1.1))); ard_branche(s, q, d * .7 + e * .8, l * g.uniform(.6, .8), r * .72, col, col, g, prof - 1, plat)
def ard_spirale(s, p, R, r, tours, cols, haut, n=10, pas=9, aplat=.8): # coquille en escargot, a plat dans le plan perpendiculaire a haut
    p, h = V(p), V(haut).normalized(); x = h.cross(V((0, 0, 1)) if abs(h.z) < .9 else V((0, 1, 0))).normalized(); y = h.cross(x); m = int(tours * pas); L = []
    for i in range(m + 1): t = i / m; a = t * tours * 6.283; q = R * (1 - t) ** .85; L.append((p + (x * C(a) + y * S(a)) * q + h * t * r * .6, r * (1 - t) + r * .16))
    for i in range(0, m - 1, 2): s.tube([a for a, _ in L[i:i + 3]], [(w, w * aplat) for _, w in L[i:i + 3]], cols[i // 2 % len(cols)], n=n, sub=1, haut=tuple(h))
@modele
def barrierecorail(): # un pan de 3 m, haut de 5 : posee sous la surface, on ne passe que dessous
    b = P('barriere'); g = random.Random(4)
    for z, r in ((.12, .20), (2.0, .15), (4.2, .13)): b.tube([(-1.55, 0, z), (-.5, .10, z + .12), (.5, -.08, z - .08), (1.55, 0, z)], [r] * 4, ARD_CO, bas=ARD_COB, n=8, sub=2)
    for i, x in enumerate((-1.25, -.62, 0, .62, 1.25)):
        c, d = ((ARD_CO, ARD_COB), ('#ffa04f', '#d9603a'), (ARD_RO, '#c9407a'))[i % 3]; h = 4.5 + g.uniform(-.3, .5)
        b.tube([(x, 0, .05), (x + g.uniform(-.14, .14), g.uniform(-.1, .1), h * .35), (x + g.uniform(-.14, .14), g.uniform(-.1, .1), h * .7), (x, 0, h)], [.16, .14, .12, .10], c, bas=d, n=7, sub=2); b.boule((x, 0, h), .12, ARD_CR, sub=1)
        for z in (.9, 1.7, 2.8, 3.6): a = g.choice((-1, 1)); b.tube([(x, 0, z), (x + a * .18, -.06, z + .16), (x + a * .24, -.10, z + .36)], [.075, .06, .045], c, n=6, sub=1); b.boule((x + a * .24, -.10, z + .38), .055, ARD_CR, sub=1)
    return [b]
@modele
def huitre(): # la gardienne de perle ; 'haut' s'ouvre autour de sa charniere, derriere
    def valve(s, k, col, bas, dedans):
        R = []
        for i, (r, z) in enumerate(((.03, .62), (.45, .56), (.85, .42), (1.10, .20), (1.18, 0), (1.06, .02), (.80, .22), (.40, .34), (.03, .38))):
            q = []
            for j in range(40): a = j / 40 * 6.283; o = 1 + (.075 * C(a * 11) * min(1, r)) * (1 if S(a) < .75 else .2); q.append((C(a) * r * o * 1.15, S(a) * r * o * (1 if S(a) < 0 else .86), z * k + (.10 * C(a * 11) * (r > 1) * k)))
            R.append(q)
        deo_peau(s, R, None, peint=lambda i, j: lin(dedans) if i > 4 else mix(lin(col), lin(bas), .5 + .5 * C(j / 40 * 6.283 * 11)) if i > 0 else lin(col))
    b = P('corps', 0, 0, 0); valve(b, -1, ARD_TU, ARD_TUB, '#ffd9ec')
    for v in b.bm.verts: v.co.z += .62
    b.boule((0, .05, .50), (.62, .52, .16), '#ff8fb4', bas='#d9568a', sub=3)
    h = P('haut', 0, .98, .64); valve(h, 1, '#5fe0cf', ARD_TUB, '#ffd9ec')
    for v in h.bm.verts: v.co.z += .66
    for x in (-1, 1): h.boule((x * .34, -.92, 1.02), (.14, .10, .16), '#fffaf0', rot=(-.4, 0, 0), sub=2); h.boule((x * .33, -1.00, 1.03), (.075, .035, .09), '#2a1622', rot=(-.4, 0, 0), sub=2); h.boule((x * .355, -1.03, 1.07), (.026, .014, .028), '#ffffff', sub=1)
    p = P('perle', 0, 0, .86); p.boule((0, 0, .86), .30, '#ffffff', sub=3); p.boule((-.10, -.24, .98), (.06, .03, .05), '#ffffff', sub=1)
    return [b, h, p]
@modele
def oursin(): # tres repete : peu de facettes
    b = P('oursin'); b.boule((0, 0, .20), (.26, .26, .22), '#5b3a9c', bas='#2f1c5c', sub=2); g = random.Random(2)
    for i in range(22):
        z = 1 - i / 22 * 1.05; a = i * 2.4; r = math.sqrt(max(0, 1 - z * z)); d = V((C(a) * r, S(a) * r, z)); q = V((0, 0, .20)) + V((d.x * .24, d.y * .24, d.z * .20)); w = b.bm.verts; x = d.cross(V((0, 0, 1)) if abs(d.z) < .9 else V((1, 0, 0))).normalized(); y = d.cross(x)
        A = [w.new(q + (x * C(k * 2.094) + y * S(k * 2.094)) * .035) for k in range(3)]; t = w.new(q + d * g.uniform(.24, .34))
        for v in A: v[b.col] = (*lin('#7a54c8'), 1)
        t[b.col] = (*lin('#ffb4e0'), 1)
        for k in range(3): b.bm.faces.new((A[k], A[(k + 1) % 3], t))
    for x in (-1, 1): b.boule((x * .09, -.235, .27), (.06, .035, .07), '#fffaf0', sub=1); b.boule((x * .085, -.265, .27), (.03, .018, .04), '#2a1622', sub=1)
    return [b]
@modele
def corailbranche(): b = P('corail'); g = random.Random(5); [ard_branche(b, (0, 0, -.05), (C(a) * .5, S(a) * .5, 1), .52, .13, ARD_CO, ARD_COB, g, 2) for a in (.3, 2.5, 4.4)]; return [b]
@modele
def corailplume(): # eventail plat, qui se balance
    b = P('corail'); g = random.Random(8); [ard_branche(b, (x * .08, 0, 0), (x * .7, 0, 1), .55, .085, ARD_VI, '#4f3aa8', g, 2, .15) for x in (-1, 0, 1)]; return [b]
@modele
def corailboule():
    b = P('corail')
    for i, (x, y, r) in enumerate(((0, 0, .55), (.55, .2, .34), (-.42, .35, .30))): b.boule((x, y, r * .45), (r, r, r * .85), (ARD_JA, ARD_RO, ARD_JA)[i], bas=('#e0813a', '#c9407a', '#e0813a')[i], sub=3, bruit=.07, freq=6)
    return [b]
@modele
def algue():
    b = P('algue'); g = random.Random(3)
    for i in range(5):
        a = i * 1.3; h = g.uniform(1.1, 2.1); x, y = C(a) * .16, S(a) * .16
        b.tube([(x, y, 0), (x + .12 * C(a * 2), y + .05, h * .35), (x - .10 * C(a), y - .06, h * .7), (x + .10, y, h)], [(.05, .02), (.13, .025), (.11, .02), (.02, .01)], '#4fd08a', bas='#1f7f7a', n=6, sub=2)
    return [b]
@modele
def etoilemer():
    b = P('etoile'); b.boule((0, 0, .05), (.15, .15, .07), '#ffb03f', bas='#e06a3a', sub=2)
    for i in range(5): a = i * 1.2566; b.tube([(0, 0, .05), (C(a) * .20, S(a) * .20, .055), (C(a) * .38, S(a) * .38, .035)], [(.11, .05), (.09, .045), (.035, .025)], '#ffb03f', bas='#e06a3a', n=6, sub=1)
    return [b]
@modele
def cocotier(): # tronc penche, palmes en parasol, trois noix ; repete
    b = P('arbre'); T = [(0, 0, -.2), (.22, 0, 1.1), (.62, 0, 2.3), (1.20, 0, 3.3)]; b.tube(T, [.24, .18, .15, .13], ARD_BO, bas=ARD_BOB, n=8, sub=3); g = random.Random(6)
    for i in range(9):
        a = i / 9 * 6.283 + g.uniform(-.15, .15); l = g.uniform(1.5, 1.9); o = V((1.20, 0, 3.35)); u = V((C(a), S(a), 0)); c = '#5fd06a' if i % 2 else '#8fe06a'
        b.tube([o, o + u * l * .4 + V((0, 0, .42)), o + u * l * .8 + V((0, 0, .15)), o + u * l * 1.08 - V((0, 0, .55))], [(.08, .05), (.26, .04), (.24, .035), (.02, .01)], c, bas='#1f8f7a', n=6, sub=2)
    for a in (.4, 2.5, 4.6): b.boule((1.20 + C(a) * .20, S(a) * .20, 3.16), .16, '#a8605a', bas='#6b3450', sub=2)
    return [b]
@modele
def huttecoquille(): # une maison dans une grande conque ; porte vers -y
    b = P('hutte'); b.tour((0, 0, -.1), [(1.95, 0), (2.02, .25), (1.80, 1.3), (1.32, 1.95), (.9, 2.1)], ARD_CR, bas=ARD_AB, n=30)
    for i in range(15): a = i / 15 * 6.283; b.tube([(C(a) * 2.0, S(a) * 2.0, .10), (C(a) * 1.86, S(a) * 1.86, 1.2), (C(a) * 1.30, S(a) * 1.30, 1.95)], [(.13, .06), (.12, .06), (.07, .05)], ARD_CO if i % 2 else ARD_RO, n=6, sub=2)
    n = 34; L = [] # le toit : une spirale qui monte en pointe
    for i in range(n + 1): t = i / n; a = t * 3.6 * 6.283 - 1.2; r = 1.42 * (1 - t) ** 1.1; L.append(((C(a) * r, S(a) * r, 1.95 + t * 2.0), .50 * (1 - t) + .07))
    for i in range(0, n, 2): b.tube([p for p, _ in L[i:i + 3]], [w for _, w in L[i:i + 3]], (ARD_CO, ARD_CR, ARD_RO, ARD_CR)[i // 2 % 4], n=9, sub=2)
    b.boule((0, -1.86, .78), (.62, .22, .88), '#5a2a4a', sub=3); b.tube([(-.66, -1.98, 0), (-.68, -1.96, .9), (0, -1.86, 1.72), (.68, -1.96, .9), (.66, -1.98, 0)], [.10, .10, .11, .10, .10], ARD_JA, bas='#e0813a', n=8, sub=3)
    for x in (-1, 1): b.boule((x * 1.32, -1.36, 1.05), (.24, .20, .24), ARD_JA, sub=2); b.boule((x * 1.32, -1.36, 1.05), (.28, .16, .28), ARD_BO, sub=2)
    return [b]
@modele
def quaiponton(): # planches de 4 m vers -y, pieds longs dans l'eau ; dessus a z = 0
    b = P('ponton'); g = random.Random(1)
    for i in range(7): y = -.3 - i * .58; b.bloc((g.uniform(-.05, .05), y, -.07), (1.9 + g.uniform(-.12, .12), .50, .14), (ARD_BO, '#dba277', '#b87a58')[i % 3], bas=ARD_BOB, biseau=.05, rot=(0, 0, g.uniform(-.03, .03)))
    for x in (-1, 1):
        for y in (-.5, -2.0, -3.7): b.tube([(x * .82, y, -5.2), (x * .82, y, .34)], [.12, .11], ARD_BO, bas='#3f3a68', n=7, sub=1); b.boule((x * .82, y, .36), (.15, .15, .10), ARD_CR, sub=1)
    return [b]
@modele
def quaipieux(): # bouquet de pieux et de moules, contre le quai
    b = P('pilotis')
    for x, y, h in ((-.5, 0, 1.0), (.1, -.12, 1.4), (.62, .05, .8)): b.tube([(x, y, -4.8), (x + .03, y, h)], [.17, .15], ARD_BO, bas='#3f3a68', n=8, sub=1); b.boule((x + .03, y, h), (.19, .19, .08), '#f0c8a0', sub=1)
    b.tube([(-.72, -.18, .45), (0, -.36, .38), (.8, -.16, .45)], [.05] * 3, ARD_JA, n=6, sub=3); return [b]
@modele
def fanioncoquille(): # mat de fete : des coquillages qui pendent
    b = P('fanion'); b.tube([(0, 0, 0), (.04, 0, 1.4), (0, 0, 2.8)], [.09, .07, .05], ARD_BO, bas=ARD_BOB, n=7, sub=2); ard_spirale(b, (0, 0, 2.95), .16, .13, 1.6, (ARD_CO, ARD_CR), (0, 1, 0), n=7, pas=8)
    for i, a in enumerate((.5, 2.6, 4.7)):
        for k in range(4): b.boule((C(a) * (.2 + k * .16), S(a) * (.2 + k * .16), 2.55 - k * .20 - (k == 3) * .06), (.085, .05, .10), (ARD_RO, ARD_TU, ARD_JA, ARD_CR)[(i + k) % 4], sub=1)
    return [b]
@modele
def ancre(): # une ancre de pierre et de bois, tres lourde ; posee debout, 1.5 m
    b = P('ancre'); b.bloc((0, 0, .32), (1.10, .62, .60), '#8f86b8', bas='#4f4378', biseau=.20, bruit=.03); b.tube([(0, 0, .5), (0, 0, 1.55)], [.13, .11], ARD_BO, bas=ARD_BOB, n=8, sub=2); b.tube([(-.42, 0, 1.28), (.42, 0, 1.28)], [.09, .09], ARD_BO, n=7, sub=1)
    for x in (-1, 1): b.tube([(x * .45, 0, .35), (x * .72, 0, .52), (x * .78, 0, .86)], [.13, .11, .03], '#fff3d6', bas='#c9a07a', n=8, sub=2)
    b.tube([(-.2, -.32, .55), (0, -.36, .40), (.2, -.32, .55)], [.045] * 3, ARD_JA, n=6, sub=2); return [b]
@modele
def epave(): # la grande barque du Peigne, couchee sur le sable : 9 m, eventree sur le cote ; peu de volume
    b = P('epave'); g = random.Random(9)
    for i in range(11): # membrures
        t = i / 10; y = -4.2 + t * 8.4; w = 1.75 * math.sin(.35 + t * 2.45) ** .8; h = 1.9 + 1.0 * abs(t - .5) * 2
        for x in (-1, 1):
            if i in (4, 5, 6) and x > 0: continue
            b.tube([(0, y, .05), (x * w * .8, y, .35), (x * w * 1.1, y, h * .75), (x * w, y, h)], [.13, .12, .10, .06], '#fff3d6', bas='#c9987a', n=6, sub=2)
    b.tube([(0, -5.0, 2.6), (0, -4.3, .5), (0, -2, .06), (0, 2, .06), (0, 4.3, .5), (0, 5.0, 2.9)], [.16, .22, .24, .24, .22, .12], ARD_BO, bas=ARD_BOB, n=8, sub=3)
    for k, z in enumerate((.45, .95, 1.45)): # bordages
        for x in (-1, 1):
            if x > 0 and k > 0: continue
            b.tube([(x * .25, -4.3, z + .5), (x * (1.45 + k * .12), -2, z), (x * (1.62 + k * .12), 0, z - .05), (x * (1.45 + k * .12), 2, z), (x * .25, 4.3, z + .5)], [(.05, .24)] * 5, ('#c98a62', '#dba277', '#b87a58')[k], bas=ARD_BOB, n=7, sub=3)
    for i in range(5): x = (i - 2) * .3; b.tube([(x, -5.0, 2.7), (x * 1.5, -5.25, 3.5 - abs(i - 2) * .1)], [.08, .03], '#fff3d6', n=6, sub=1)   # le peigne de proue
    b.tube([(-.32 * 2.2, -4.98, 2.7), (.32 * 2.2, -4.98, 2.7)], [.10, .10], '#fff3d6', n=7, sub=1); return [b]
@modele
def trappe(): # l'ecoutille : deux battants de bois et une poignee d'os
    b = P('cadre'); b.tour((0, 0, 0), [(1.05, 0), (1.12, .10), (1.0, .22), (.86, .22), (.84, .06), (.02, .06)], ARD_BO, bas=ARD_BOB, n=24); h = P('haut', 0, .86, .20); h.tour((0, 0, .16), [(.90, 0), (.92, .06), (.86, .14), (.02, .16)], '#dba277', bas='#b87a58', n=24)
    h.tube([(-.24, -.35, .30), (-.18, -.36, .42), (.18, -.36, .42), (.24, -.35, .30)], [.05] * 4, '#fff3d6', n=7, sub=2); return [b, h]
@modele
def phare(): # tour de coquillages empiles, 7 m, un feu en haut
    b = P('phare'); z = -.2
    for i in range(6): r = 1.45 - i * .17; h = 1.05; b.tour((0, 0, z), [(r * .86, 0), (r, h * .35), (r * .97, h * .7), (r * .80, h)], (ARD_CR, ARD_CO)[i % 2], bas=(ARD_AB, ARD_COB)[i % 2], n=22); z += h * .94
    b.tour((0, 0, z), [(.6, 0), (1.0, .12), (1.02, .24), (.02, .26)], ARD_BO, bas=ARD_BOB, n=20)
    for a in (.8, 2.35, 3.9, 5.5): b.tube([(C(a) * .72, S(a) * .72, z + .2), (C(a) * .72, S(a) * .72, z + 1.35)], [.06, .06], ARD_CR, n=6, sub=1)
    b.tour((0, 0, z + 1.3), [(1.0, 0), (.95, .10), (.45, .55), (.02, .95)], ARD_CO, bas=ARD_COB, n=20); ard_spirale(b, (0, 0, z + 2.3), .2, .17, 1.6, (ARD_JA, ARD_CR), (0, 1, 0), n=7, pas=8); b.boule((0, -1.30, .55), (.42, .14, .70), '#5a2a4a', sub=2)
    f = P('flammeb', 0, 0, z + .3); f.tube([(0, 0, z + .3), (.05, 0, z + .62), (0, 0, z + 1.1)], [.24, .22, .03], '#ffb03f', bas='#ff6a3c', n=8, sub=3); return [b, f]
@modele
def bernard(): # bernard-l'ermite sans maison : tout nu derriere, tres gene
    b = P('corps', 0, 0, .2); b.boule((0, 0, .28), (.26, .28, .20), '#ff8a5c', bas='#d9503f', sub=3); b.tube([(0, .20, .26), (.05, .42, .25), (.16, .54, .20), (.22, .48, .14)], [.16, .13, .09, .04], '#ffc9b0', bas='#f09a88', n=9, sub=3)
    for x in (-1, 1):
        b.tube([(x * .09, -.20, .40), (x * .10, -.25, .56)], [.03, .028], '#ff8a5c', n=6, sub=1); b.boule((x * .10, -.27, .62), (.075, .065, .085), '#fffaf0', sub=2); b.boule((x * .09, -.325, .61), (.038, .02, .048), '#2a1622', sub=1); b.boule((x * .19, -.22, .28), (.045, .03, .03), '#ff9fae', sub=1)
        b.tube([(x * .20, -.16, .24), (x * .32, -.32, .22), (x * .24, -.44, .25)], [.06, .055, .05], '#ff8a5c', n=6, sub=2); b.boule((x * .22, -.48, .26), (.10 if x > 0 else .075, .11, .075), '#ff8a5c', bas='#d9503f', sub=2)
        for i in range(3): b.tube([(x * .18, -.02 + i * .11, .22), (x * .36, -.02 + i * .14, .26), (x * .44, -.02 + i * .16, .01)], [.035, .03, .014], '#d9503f', n=5, sub=1)
    b.tube([(-.06, -.285, .27), (0, -.295, .29), (.06, -.285, .27)], [.010, .015, .010], '#7c2230', n=5, sub=1); return [b]
@modele
def poussoir(): # bouton de nacre au bout d'une tige de corail qui descend du plafond ; 'bouton' remonte quand une pierre le pousse. Origine : sous le bouton
    b = P('tige'); b.tube([(0, 0, .35), (.10, 0, 2.0), (-.08, .05, 4.2), (0, 0, 7.5)], [.16, .15, .18, .26], ARD_CO, bas=ARD_COB, n=8, sub=3)
    for z, a in ((1.4, .4), (2.6, 2.4), (3.6, 4.6)): b.tube([(0, 0, z), (C(a) * .4, S(a) * .4, z + .3), (C(a) * .55, S(a) * .55, z + .8)], [.09, .07, .05], ARD_CO, n=6, sub=1); b.boule((C(a) * .55, S(a) * .55, z + .85), .07, ARD_CR, sub=1)
    p = P('bouton', 0, 0, 0); p.tour((0, 0, 0), [(.02, .0), (.62, .02), (.92, .14), (.80, .30), (.25, .42)], '#fff0fa', bas='#f0a8d0', n=26)
    for i in range(10): a = i * .628; p.boule((C(a) * .70, S(a) * .70, .05), (.10, .10, .05), ARD_JA, sub=1)
    return [b, p]
@modele
def perlelampe(): # grosse perle qui luit, dans une main de corail
    b = P('pied'); g = random.Random(4)
    for i in range(5): a = i * 1.2566; b.tube([(0, 0, 0), (C(a) * .22, S(a) * .22, .45), (C(a) * .34, S(a) * .34, .85), (C(a) * .20, S(a) * .20, 1.18)], [.12, .09, .07, .04], (ARD_CO, ARD_RO)[i % 2], bas=ARD_COB, n=6, sub=2)
    l = P('lueur', 0, 0, .95); l.boule((0, 0, .95), .27, '#fff6d8', sub=3); return [b, l]
@modele
def arcadenacre(): # arche de nacre, 5 m : le palais
    b = P('arc'); L = [(C(a) * 2.5, 0, S(a) * 3.0 + 1.6) for a in (math.pi * i / 12 for i in range(13))]
    b.tube([(2.5, 0, -.2)] + L + [(-2.5, 0, -.2)], [.42] + [.36 - .10 * math.sin(math.pi * i / 12) for i in range(13)] + [.42], '#f4dcf2', bas='#a48cd8', n=10, sub=2)
    for i in range(1, 12, 2): x, _, z = L[i]; b.boule((x * 1.02, -.30, z), (.16, .10, .16), (ARD_RO, ARD_TU, ARD_JA)[i // 2 % 3], sub=2)
    return [b]
@modele
def bouchonblanc(): # un caillou de Blanc coince dans un event
    b = P('bouchon'); b.tour((0, 0, 0), [(.26, 0), (.40, .20), (.42, .42), (.24, .64), (.02, .70)], '#ffffff', bas='#dfe6ff', n=16)
    for x in (-1, 1): b.tube([(x * .20, -.36, .40), (x * .13, -.40, .37), (x * .06, -.40, .40)], [.012, .02, .012], '#8f86b8', n=5, sub=1)
    return [b]
