# ---------------------------------------------------------------- terre 8 : l'Archipel des Coquilles, les objets (noms propres a ce fichier : aro_)
@modele
def bulle(): # la peau est transparente dans le jeu (bulle.gdshader) ; les reflets, le petit poisson qui souffle dedans
    p = P('peau'); p.boule((0, 0, .85), (.98, .98, .98), '#bff4ff', sub=4)
    r = P('reflets')
    r.tube([(-.62, -.60, 1.30), (-.50, -.62, 1.44), (-.33, -.62, 1.54)], [(.05, .02), (.075, .03), (.03, .02)], '#ffffff', n=7, sub=2); r.boule((-.69, -.58, 1.13), (.05, .03, .06), '#ffffff', sub=1)
    f = P('poisson', 0, 0, .12)
    f.boule((0, 0, .12), (.17, .15, .14), '#ff9a5c', bas='#ffe9c8', sub=3); f.yeux(-.115, .16, .08, .028, blanc=True); f.tube([(-.03, -.155, .09), (0, -.17, .085), (.03, -.155, .09)], [.014, .020, .014], '#d9483a', n=6, sub=1)
    f.tube([(0, .12, .13), (0, .20, .17), (0, .27, .22)], [(.02, .03), (.03, .07), (.01, .02)], '#ff6f4a', n=6, sub=2)
    for x in (-1, 1): f.tube([(x * .14, 0, .11), (x * .21, .03, .14)], [(.02, .04), (.01, .02)], '#ff6f4a', n=6, sub=2)
    return [p, r, f]
