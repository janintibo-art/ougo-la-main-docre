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
