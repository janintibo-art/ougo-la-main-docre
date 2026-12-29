# ---------------------------------------------------------------- terre 9 : le Plateau des Geants (noms propres a ce fichier : pgo_ et PGO_)
PGO_GR, PGO_GRB, PGO_CL, PGO_MO, PGO_OR, PGO_VI, PGO_EN = '#a99bc8', '#6a568f', '#e6dcf2', '#7fcf8a', '#ffd34f', '#7f5fd0', '#2a1a40'
@modele
def marcheur(): # tout en hauteur, mal reveille, deux gros pieds
    b = P('corps'); b.tour((0, 0, .16), [(.50, 0), (.62, .10), (.64, .7), (.58, 1.5), (.46, 2.2), (.28, 2.58), (.04, 2.68)], PGO_GR, n=20, bas=PGO_GRB, bruit=.09, freq=1.6)
    b.tour((0, .02, 2.42), [(.44, 0), (.40, .14), (.22, .32), (.03, .38)], PGO_MO, n=16, bas='#4b9a72', bruit=.05)   # un bonnet de mousse
    for x in (-1, 1): b.boule((x * .30, -.10, .13), (.27, .36, .15), PGO_GRB, sub=3)
    for x in (-1, 1): b.boule((x * .20, -.55, 1.66), (.115, .06, .13), '#fffaf0', sub=2); b.boule((x * .19, -.605, 1.63), (.055, .03, .07), PGO_EN, sub=2); b.tube([(x * .33, -.52, 1.79), (x * .20, -.60, 1.81), (x * .08, -.58, 1.76)], [.045] * 3, PGO_GRB, n=6, sub=1)
    b.boule((0, -.62, 1.44), (.13, .12, .17), '#c3a8dc', bas=PGO_GR, sub=2); b.tube([(-.13, -.58, 1.18), (0, -.61, 1.15), (.13, -.58, 1.18)], [.024] * 3, PGO_EN, n=6, sub=1)
    b.tube([(-.10, -.63, .84), (.03, -.64, .72), (-.07, -.64, .66), (.08, -.63, .50)], [.045] * 4, PGO_CL, n=6, sub=1)
    return [b]
@modele
def orage(): # une geode ronde : la nuit dehors, l'orage dedans
    b = P('corps'); b.boule((0, 0, .46), (.50, .48, .46), '#5b4a9c', bas='#33265e', sub=3, bruit=.05); g = random.Random(5)
    for i in range(3):
        a = i * 2.094 + .3; r = .50; L = [(C(a + o) * r * k, S(a + o) * r * k * .97, z) for o, k, z in ((-.14, .82, .78), (.10, .99, .62), (-.12, 1.02, .46), (.12, .98, .30), (-.02, .80, .14))]; b.tube(L, [.05, .06, .065, .055, .03], PGO_OR, n=6, sub=1)
    for i in range(6): a = i * 1.047; b.tube([(C(a) * .12, S(a) * .12, .84), (C(a) * .20, S(a) * .20, 1.0 + g.uniform(0, .14))], [.07, .02], '#ffe99a', n=5, sub=1)
    return [b]
@modele
def miroir(): # un galet poli, debout de biais sur son socle ; une fleche montre ou l'eclair repart
    b = P('corps'); b.tour((0, 0, 0), [(.50, 0), (.52, .08), (.44, .22), (.22, .28)], PGO_GR, n=18, bas=PGO_GRB, bruit=.04)
    r = (0, 0, .7854); b.boule((0, 0, .98), (.62, .13, .74), PGO_VI, rot=r, bas='#4a348c', sub=3)
    for s in (-1, 1): k = .7071 * .085 * s; b.boule((k, -k, .98), (.50, .075, .61), '#d8fbff', rot=r, bas='#8fd8f0', sub=3); b.tube([(k * 2.05 - .16, -k * 2.05 - .16, 1.10), (k * 2.05 - .02, -k * 2.05 - .02, 1.28)], [.03, .045], '#ffffff', n=5, sub=1)
    return [b]
@modele
def totemorage(): # une tete de nuage fachee sur un poteau : l'eclair sort de sa bouche
    b = P('corps'); b.tour((0, 0, 0), [(.42, 0), (.44, .1), (.28, .24), (.25, .62), (.34, .70)], PGO_GRB, n=16, bas='#443463', bruit=.04)
    for x, y, z, k in ((0, 0, 1.06, .44), (-.32, .05, 1.0, .30), (.32, .05, 1.0, .30), (-.18, .02, 1.36, .28), (.20, .02, 1.34, .27), (0, .22, 1.12, .34)): b.boule((x, y, z), (k, k * .92, k * .88), '#c9b8f0', bas='#8570c4', sub=3)
    b.boule((0, -.40, .98), (.17, .09, .15), PGO_EN, sub=2); b.tube([(C(i * .785) * .19, -.42, .98 + S(i * .785) * .165) for i in range(9)], [.04] * 9, PGO_OR, n=6, sub=1)
    for x in (-1, 1): b.boule((x * .21, -.40, 1.24), (.07, .04, .085), PGO_EN, sub=2); b.tube([(x * .33, -.38, 1.42), (x * .12, -.44, 1.33)], [.045, .03], '#5b4a9c', n=6, sub=1)
    return [b]
@modele
def oeilorage(): # l'oeil qui n'attend qu'un eclair : comme l'oeil de cristal, en plus trapu, avec deux cornes
    b = P('base'); b.tour((0, 0, 0), [(.60, 0), (.62, .14), (.40, .30), (.36, .46), (.46, .54)], PGO_GR, n=18, bas=PGO_GRB, bruit=.05)
    for x in (-1, 1): b.tube([(x * .42, .04, .62), (x * .68, .04, 1.05), (x * .56, .02, 1.62)], [.13, .11, .03], PGO_OR, bas='#d98a2f', n=8, sub=2)
    c = P('oeil', 0, 0, 1.02); c.boule((0, 0, 1.02), (.48, .40, .47), '#fff0cf', sub=3); c.boule((0, -.31, 1.02), (.25, .12, .28), PGO_VI, sub=3); c.tube([(-.03, -.43, 1.17), (.05, -.44, 1.05), (-.05, -.44, 1.01), (.03, -.43, .87)], [.032] * 4, PGO_OR, n=5, sub=1)
    f = P('paupiere', 0, 0, 1.02); f.boule((0, -.02, 1.02), (.525, .47, .515), '#8f7ac0', bas='#6a568f', sub=3); f.tube([(-.34, -.36, .97), (0, -.48, .88), (.34, -.36, .97)], [.035] * 3, PGO_EN, n=6); return [b, c, f]
# ---------- le decor et les gens de Grondeville
def pgo_epis(t, poil, n=11, l=.42): # les cheveux dresses par l'orage
    for i in range(n):
        a = i / n * 6.283 + .3; k = .16 + .13 * (i % 3) / 2; t.tube([(C(a) * k, .09 + S(a) * k, 1.30), (C(a) * k * 1.7, .09 + S(a) * k * 1.6, 1.30 + l * .55), (C(a) * k * 2.0, .09 + S(a) * k * 1.9, 1.30 + l * (1 + .25 * (i % 2)))], [.10, .06, .012], poil, n=7, sub=2)
@modele
def grondin(): # Papi Grondin : la moustache dressee, deux cailloux dans les oreilles
    L = humain('#c98a62', '#eee6fa', '#7a63b8', PGO_OR, barbe=False, os=False, main='#c98a62', nez='#b3704e'); t = L[1]; pgo_epis(t, '#eee6fa', 9, .34)
    for x in (-1, 1): t.tube([(x * .04, -.37, .845), (x * .22, -.40, .86), (x * .42, -.34, 1.00), (x * .50, -.28, 1.20)], [.055, .065, .045, .012], '#ffffff', n=8, sub=3); t.boule((x * .42, -.03, .98), (.09, .09, .09), PGO_GRB, sub=2)
    return L
@modele
def caillette(): # Caillette, qui adopte tous les cailloux : deux couettes droites comme des piquets
    L = humain('#8a5236', '#3a1f3c', '#ff8f5a', '#ffe08a', barbe=False, os=False, main='#8a5236', nez='#73402a'); c, t = L[0], L[1]
    for x in (-1, 1): t.boule((x * .30, .08, 1.36), (.11, .11, .09), PGO_OR, sub=2); t.tube([(x * .30, .08, 1.38), (x * .42, .08, 1.68), (x * .44, .10, 2.00)], [.12, .11, .015], '#3a1f3c', n=8, sub=3)
    c.boule((.22, -.30, .42), (.14, .10, .13), PGO_GR, sub=2); c.boule((.19, -.395, .45), (.02, .012, .026), PGO_EN, sub=1); c.boule((.26, -.39, .45), (.02, .012, .026), PGO_EN, sub=1); return L
@modele
def tempo(): # Tonton Tempo : il compte les coups, un tambour sur le ventre
    L = humain('#5f3524', '#241428', '#38a89a', '#d8fff0', barbe=True, os=False, main='#5f3524', nez='#4c281a'); c, t = L[0], L[1]; pgo_epis(t, '#241428', 13, .50)
    c.tour((0, -.42, .30), [(.19, 0), (.21, .03), (.21, .20), (.19, .23), (.02, .235)], '#b5452f', bas='#7a2438', n=18); c.tour((0, -.42, .51), [(.215, 0), (.215, .035), (.02, .045)], '#ffe2ad', n=18); return L
@modele
def huttedolmen(): # trois pierres debout, une table dessus, un rideau a la porte (vers -y)
    b = P('hutte')
    for x, y, r in ((-1.35, .1, .1), (1.35, .1, -.1), (0, 1.25, 0)): b.bloc((x, y, 1.0), (.75 if y < 1 else 2.6, 2.3 if y < 1 else .7, 2.3), PGO_GR, bas=PGO_GRB, rot=(0, r, 0), biseau=.25, bruit=.10, freq=1.4)
    b.bloc((0, .05, 2.42), (4.3, 3.6, .72), '#c3b4de', bas=PGO_GRB, rot=(.05, .04, .06), biseau=.30, bruit=.14, freq=1.2)
    for i in range(9): a = i * .7; b.boule((C(a) * 1.25, S(a) * 1.0, 2.80), (.55, .48, .12), PGO_MO, bas='#4b9a72', sub=2, bruit=.05)
    b.boule((0, .2, 1.0), (1.05, .9, 1.05), '#3a2352', sub=3)
    for i in range(7): x = -.78 + i * .26; b.tube([(x, -.95, 2.05), (x * 1.03, -1.0, 1.4), (x * 1.08, -.97, .72 + .16 * (i % 2))], [.115, .12, .09], ('#ff8f5a', PGO_OR)[i % 2], n=7, sub=2)
    return [b]
@modele
def haiepierre(): # une haie de ronces de pierre, 4,4 m : seul un menhir passe au travers ; 'debout' puis 'couche'
    g = random.Random(11); D = P('debout'); K = P('couche')
    for i in range(17):
        x = -2.1 + i * .262; y = g.uniform(-.18, .18); h = g.uniform(1.9, 2.5); q = g.uniform(-.35, .35); L = [(x, y, -.1), (x + q * .5, y - .16, h * .4), (x + q, y + .16, h * .75), (x + q * .7, y, h)]
        D.tube(L, [.13, .11, .09, .02], (PGO_VI, '#8d74d8', '#6a4fb8')[i % 3], bas='#3f2c74', n=7, sub=3)
        for z in (.7, 1.2, 1.7): s = g.choice((-1, 1)); D.tube([(x + q * z / h, y, z), (x + q * z / h + s * .24, y - .20, z + .16)], [.055, .008], PGO_CL, n=5, sub=1)
        s = -1 if x < 0 else 1; K.tube([(x, y, 0), (x + s * .3, y + g.uniform(-.7, .7), .09), (x + s * .6, y + g.uniform(-1.1, 1.1), .05)], [.10, .08, .02], ('#8d74d8', '#6a4fb8')[i % 2], bas='#3f2c74', n=6, sub=2)
    return [D, K]
@modele
def caillougeant(): # un caillou de Geant, dans une main de pierre qui le tient
    s = P('socle'); s.tour((0, 0, -.05), [(1.15, 0), (1.18, .15), (.95, .42), (.55, .5)], PGO_GR, bas=PGO_GRB, n=26, bruit=.05)
    c = P('caillou', 0, 0, .95); c.boule((0, 0, .95), (.52, .50, .46), '#f4ecff', bas='#c0aadc', sub=4, bruit=.05, freq=2)
    for x in (-1, 1): c.tube([(x * .24, -.455, 1.02), (x * .16, -.49, .98), (x * .08, -.485, 1.02)], [.022] * 3, PGO_EN, n=6, sub=1)
    c.tube([(-.07, -.50, .86), (0, -.505, .835), (.07, -.50, .86)], [.018] * 3, PGO_EN, n=6, sub=1)
    d = P('doigts')
    for i in range(5): a = -1.5708 + (i - 2) * 1.12; d.tube([(C(a) * .82, S(a) * .82, .25), (C(a) * .98, S(a) * .98, .85), (C(a) * .72, S(a) * .72, 1.42), (C(a) * .24, S(a) * .24, 1.62)], [.21, .20, .19, .15], PGO_GR, bas=PGO_GRB, n=9, sub=3)
    return [s, c, d]
@modele
def cailloutin(): # un petit caillou qui a perdu son Geant
    c = P('corps'); c.boule((0, 0, .24), (.30, .27, .25), '#c9bce6', bas='#8a75b8', sub=3, bruit=.04)
    for x in (-1, 1): c.boule((x * .11, -.245, .30), (.055, .03, .065), '#fffaf0', sub=2); c.boule((x * .11, -.27, .29), (.026, .015, .034), PGO_EN, sub=1)
    c.tube([(-.05, -.265, .17), (0, -.27, .185), (.05, -.265, .17)], [.014] * 3, PGO_EN, n=5, sub=1); c.boule((.02, .02, .50), (.15, .14, .06), PGO_MO, sub=2); return [c]
@modele
def geantciel(): # un Geant de dix metres : 'leves' puis 'poses' pour les bras, 'las' puis 'mieux' pour le visage
    b = P('corps'); b.tour((0, 0, 1.6), [(1.7, 0), (2.15, .8), (2.05, 2.4), (1.75, 3.6), (1.0, 4.2)], PGO_GR, bas=PGO_GRB, n=26, bruit=.22, freq=.8)
    u = P('leves'); d = P('poses')
    for x in (-1, 1):
        b.tube([(x * .95, 0, 2.2), (x * 1.15, -.1, 1.1), (x * 1.15, -.15, .2)], [.85, .75, .80], '#9484ba', bas=PGO_GRB, n=12, sub=3); b.boule((x * 1.15, -.5, .28), (.85, 1.15, .42), PGO_GRB, sub=3)
        u.tube([(x * 1.75, 0, 5.0), (x * 2.75, -.2, 5.9), (x * 2.75, -.1, 7.6), (x * 2.35, 0, 9.3)], [.72, .66, .60, .56], '#9484ba', bas=PGO_GRB, n=12, sub=4); u.boule((x * 2.3, 0, 9.65), (.85, .80, .42), PGO_GR, sub=3)
        for q in (-1, 0, 1): u.tube([(x * 2.3 + q * .42, -.35, 9.7), (x * 2.3 + q * .50, -.95, 9.82)], [.22, .16], PGO_GR, n=8, sub=2)
        d.tube([(x * 1.75, 0, 5.0), (x * 2.65, -.2, 4.3), (x * 2.45, -1.0, 3.1), (x * 1.35, -2.0, 2.75)], [.72, .66, .60, .56], '#9484ba', bas=PGO_GRB, n=12, sub=4); d.boule((x * 1.15, -2.15, 2.72), (.72, .62, .50), PGO_GR, sub=3)
    b.boule((0, -.25, 6.6), (1.45, 1.25, 1.35), PGO_GR, bas='#8b7bb2', sub=4, bruit=.14, freq=1.0); b.boule((0, .15, 7.55), (1.35, 1.2, .55), PGO_MO, bas='#4b9a72', sub=3, bruit=.16, freq=1.6)
    b.boule((0, -1.55, 6.35), (.42, .42, .46), '#c3a8dc', sub=3); l = P('las'); w = P('mieux')
    l.tube([(-.45, -1.42, 5.80), (-.2, -1.50, 5.90), (0, -1.50, 5.80), (.2, -1.50, 5.90), (.45, -1.42, 5.80)], [.07] * 5, PGO_EN, n=7, sub=2); w.tube([(-.55, -1.38, 5.98), (-.28, -1.48, 5.80), (0, -1.50, 5.74), (.28, -1.48, 5.80), (.55, -1.38, 5.98)], [.075] * 5, PGO_EN, n=7, sub=2)
    for x in (-1, 1):
        l.tube([(x * .85, -1.18, 6.80), (x * .55, -1.38, 6.72), (x * .28, -1.45, 6.86)], [.075] * 3, PGO_EN, n=7, sub=2); l.tube([(x * .95, -1.10, 7.02), (x * .55, -1.38, 7.16), (x * .20, -1.42, 7.30)], [.16, .18, .13], PGO_GRB, n=8, sub=2)
        w.tube([(x * .85, -1.18, 6.70), (x * .56, -1.40, 6.92), (x * .28, -1.45, 6.70)], [.085] * 3, PGO_EN, n=7, sub=2); w.tube([(x * .95, -1.08, 7.18), (x * .55, -1.34, 7.36), (x * .20, -1.40, 7.26)], [.15, .17, .13], PGO_GRB, n=8, sub=2); w.boule((x * 1.02, -.98, 6.30), (.36, .24, .24), '#ff9fb8', sub=2)
        b.boule((x * 1.02, -.92, 6.32), (.32, .26, .22), '#d3a8d0', sub=2)
    for i in range(3): l.boule((1.35 + .1 * i, -.95, 7.4 - i * .5), (.09, .09, .14), '#9fe4ff', sub=2)
    return [b, u, d, l, w]
@modele
def porteur(): # un menhir de metier : epaules larges, tete plate, une ceinture d'or. 'dort' puis 'veille'
    b = P('corps'); b.tour((0, 0, .18), [(.62, 0), (.74, .12), (.76, .8), (.70, 1.6), (.82, 2.15), (.86, 2.55), (.74, 2.90), (.70, 3.0), (.02, 3.02)], '#b7a6d6', n=24, bas=PGO_GRB, bruit=.07, freq=1.4)
    b.tour((0, 0, .98), [(.79, 0), (.83, .06), (.83, .20), (.79, .26)], PGO_OR, n=24, bas='#d98a2f', bruit=.02)
    for i in range(9): a = i * .698; b.boule((C(a) * .72, S(a) * .72, 3.10), (.20, .20, .13), PGO_MO, bas='#4b9a72', sub=2)
    for x in (-1, 1): b.boule((x * .36, -.14, .15), (.33, .44, .17), PGO_GRB, sub=3); b.boule((x * .40, -.62, 1.92), (.13, .10, .09), '#d3a8d0', sub=2)
    b.boule((0, -.80, 2.02), (.17, .16, .21), '#c3a8dc', bas=PGO_GR, sub=2)
    for x in (-.34, 0, .34): b.tube([(x + C(q * .9) * .09 * (1 - q * .12), -.82 + abs(x) * .16, 1.11 + S(q * .9) * .075 * (1 - q * .12)) for q in range(7)], [.022] * 7, '#8a5a1f', n=5, sub=1)
    d = P('dort'); v = P('veille')
    for x in (-1, 1):
        d.tube([(x * .40, -.68, 2.24), (x * .27, -.75, 2.18), (x * .13, -.77, 2.25)], [.034] * 3, PGO_EN, n=6, sub=1)
        v.boule((x * .27, -.73, 2.25), (.145, .07, .155), '#fffaf0', sub=2); v.boule((x * .26, -.795, 2.24), (.07, .03, .085), PGO_EN, sub=2); v.tube([(x * .44, -.68, 2.46), (x * .27, -.77, 2.50), (x * .11, -.76, 2.44)], [.055] * 3, PGO_GRB, n=6, sub=1)
    d.boule((0, -.76, 1.66), (.09, .04, .07), PGO_EN, sub=2); v.tube([(-.20, -.72, 1.70), (0, -.77, 1.64), (.20, -.72, 1.70)], [.03] * 3, PGO_EN, n=6, sub=1)
    return [b, d, v]
@modele
def lampeorage(): # une lampe de la gorge : trois cristaux qui ont garde un peu d'eclair
    b = P('corps'); b.tour((0, 0, 0), [(.46, 0), (.50, .10), (.36, .28), (.30, .40)], PGO_GR, n=16, bas=PGO_GRB, bruit=.05)
    for x, y, h, k, c in ((0, 0, 1.45, .20, '#ffe99a'), (.24, .08, 1.0, .14, '#c9b0ff'), (-.20, -.10, .88, .13, '#ffd34f')): b.tour((x, y, .30), [(k * .8, 0), (k, h * .55), (k * .7, h * .75), (.01, h)], c, n=6, bas='#a07ae0', bruit=0)
    return [b]
@modele
def cielourd(): # le morceau de ciel trop lourd, tout blanc, 26 m de large, dessous a z = 0
    b = P('ciel'); g = random.Random(8)
    for i in range(26): a = i * 2.4; r = 10.5 * (i / 26) ** .55; k = g.uniform(3.0, 4.4) * (1 - r / 26); b.boule((C(a) * r, S(a) * r * .85, k * .42), (k, k * .95, k * .46), '#f3eefc', bas='#b8a8dc', sub=3)
    return [b]
