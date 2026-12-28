# Fabrique tous les modeles du jeu. blender -b --factory-startup -P modeles.py -- <dossier de sortie> [noms...]
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix, Euler, noise
args = sys.argv[sys.argv.index('--') + 1:]
SORTIE = args[0]; SEULS = args[1:]
V = Vector

def lin(h):
    if isinstance(h, tuple): return h
    h = h.lstrip('#'); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c)

def mix(a, b, t):
    t = max(0, min(1, t)); return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))

class Piece:
    """Un objet fait de formes simples, colorees sommet par sommet."""
    def __init__(s, nom, pivot=(0, 0, 0)):
        s.nom, s.pivot, s.bm = nom, V(pivot), bmesh.new()
        s.col = s.bm.verts.layers.float_color.new('Col')
    def fin(s, vs, col, bas=None, bruit=0, freq=2.0, taches=None, mat=None, tf=3.0, seuil=.33):
        if mat is not None: bmesh.ops.transform(s.bm, matrix=mat, verts=vs)
        s.bm.normal_update()
        if bruit:
            for v, d in [(v, v.normal * noise.noise(v.co * freq + V((7, 3, 1))) * bruit) for v in vs]: v.co += d
        c1, c2 = lin(col), lin(bas) if bas else None
        zs = [v.co.z for v in vs]; z0, z1 = min(zs), max(zs)
        for v in vs:
            c = c1
            if c2: c = mix(c2, c1, (v.co.z - z0) / max(z1 - z0, 1e-5))
            if taches:
                d = noise.voronoi(v.co * tf)[0][0]
                c = mix(lin(taches), c, (d - seuil) / .06)
            k = 1 + .07 * noise.noise(v.co * 3.1)
            v[s.col] = (c[0] * k, c[1] * k, c[2] * k, 1)
        return s
    def boule(s, p, r, col, rot=(0, 0, 0), sub=3, **k):
        if not isinstance(r, tuple): r = (r, r, r)
        vs = bmesh.ops.create_icosphere(s.bm, subdivisions=sub, radius=1)['verts']
        return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(rot), V(r)), **k)
    def tube(s, pts, rs, col, n=10, haut=(0, 0, 1), sub=4, **k):
        """Tuyau a bouts ronds suivant des points ; rayon = nombre ou (largeur, epaisseur)."""
        P = [V(p) for p in pts]; R = [r if isinstance(r, tuple) else (r, r) for r in rs]
        A, B = [], []
        for i in range(len(P) - 1):
            p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
            for j in range(sub):
                t = j / sub
                A.append(.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
                B.append(tuple(R[i][q] + (R[i + 1][q] - R[i][q]) * t for q in (0, 1)))
        A.append(P[-1]); B.append(R[-1])
        # bouts arrondis
        for bout in (0, -1):
            d = (A[0] - A[1]).normalized() if bout == 0 else (A[-1] - A[-2]).normalized()
            r = B[bout]; m = min(r)
            for f, g in ((.5, .85), (.85, .5)):
                p, q = A[0] if bout == 0 else A[-1], None
                x = (P[0] if bout == 0 else P[-1]) + d * m * f; y = (r[0] * g, r[1] * g)
                if bout == 0: A.insert(0, x); B.insert(0, y)
                else: A.append(x); B.append(y)
        rings, vs = [], []; h = V(haut)
        for i, p in enumerate(A):
            t = (A[min(i + 1, len(A) - 1)] - A[max(i - 1, 0)]).normalized()
            x = t.cross(h)
            if x.length < .01: x = t.cross(V((1, 0, 0)))
            x.normalize(); y = x.cross(t)
            ring = [s.bm.verts.new(p + x * math.cos(a) * B[i][0] + y * math.sin(a) * B[i][1]) for a in (2 * math.pi * q / n for q in range(n))]
            rings.append(ring); vs += ring
        for a, b in zip(rings, rings[1:]):
            for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
        s.bm.faces.new(rings[0][::-1]); s.bm.faces.new(rings[-1])
        return s.fin(vs, col, **k)
    def cyl(s, p, r1, r2, h, col, rot=(0, 0, 0), n=20, biseau=.04, **k):
        prof = [(max(r1 - biseau, .001), 0), (r1, biseau), ((r1 + r2) / 2, h / 2), (r2, h - biseau), (max(r2 - biseau, .001), h)]
        return s.tour(p, prof, col, rot, n, **k)
    def tour(s, p, prof, col, rot=(0, 0, 0), n=20, **k):
        rings, vs = [], []
        for r, z in prof:
            ring = [s.bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in (2 * math.pi * q / n for q in range(n))]
            rings.append(ring); vs += ring
        for a, b in zip(rings, rings[1:]):
            for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
        for rg, z, inv in ((rings[0], prof[0][1], True), (rings[-1], prof[-1][1], False)):
            c = s.bm.verts.new((0, 0, z)); vs.append(c)
            for q in range(n):
                f = (rg[q], rg[(q + 1) % n], c); s.bm.faces.new(f[::-1] if inv else f)
        return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
    def bloc(s, p, t, col, rot=(0, 0, 0), biseau=.12, **k):
        """Cube arrondi : sphere poussee vers un cube."""
        n0 = len(s.bm.verts); vs = bmesh.ops.create_cube(s.bm, size=2)['verts']
        es = list({e for v in vs for e in v.link_edges})
        bmesh.ops.subdivide_edges(s.bm, edges=es, cuts=5, use_grid_fill=True); vs = list(s.bm.verts)[n0:]
        T = V(t) / 2; b = min(biseau, min(T) * .98)
        for v in vs:
            q = V([v.co[i] * T[i] for i in range(3)]); n = V([max(-(T[i] - b), min(T[i] - b, q[i])) for i in range(3)])
            d = q - n
            v.co = n + d.normalized() * b if d.length > 1e-6 else q
        return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
    def yeux(s, y, z, e, r=.06, blanc=False, haut=1.35, x0=0):
        for c in (-1, 1):
            if blanc: s.boule((x0 + c * e, y + r * .5, z), (r * 1.7, r, r * 1.9), '#fffaf0', sub=2)
            s.boule((x0 + c * e, y, z), (r, r * .6, r * haut), '#2a1622', sub=2)
            s.boule((x0 + c * e + r * .32, y - r * .52, z + r * .5), r * .3, '#ffffff', sub=1)
        return s

def ecrire(nom, pieces):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mat = bpy.data.materials.new('peinture')
    for p in pieces:
        bmesh.ops.recalc_face_normals(p.bm, faces=p.bm.faces)
        bmesh.ops.translate(p.bm, vec=-p.pivot, verts=p.bm.verts)
        for f in p.bm.faces: f.smooth = True
        me = bpy.data.meshes.new(p.nom); p.bm.to_mesh(me); p.bm.free()
        me.materials.append(mat); me.color_attributes.active_color = me.color_attributes['Col']; me.color_attributes.render_color_index = 0
        o = bpy.data.objects.new(p.nom, me); o.location = p.pivot; bpy.context.scene.collection.objects.link(o)
    bpy.ops.export_scene.gltf(filepath=f'{SORTIE}/{nom}.glb', export_format='GLB', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_texcoords=False, export_animations=False, export_yup=True)
    print('MODELE', nom, sum(len(o.data.vertices) for o in bpy.context.scene.objects))

M = {}
def modele(f): M[f.__name__] = f; return f
def P(nom, *piv): return Piece(nom, piv or (0, 0, 0))

# ---------------------------------------------------------------- personnages (face vers -Y)
def humain(peau, poil, habit, tache, barbe=True, chignon=False, os=True, nez='#e98a63', main='#d8431f'):
    c = P('corps', 0, 0, .3)
    c.tour((0, 0, .22), [(.2, 0), (.33, .04), (.35, .15), (.3, .34), (.2, .5), (.1, .55)], habit, taches=tache, tf=6, n=32)
    for i in range(9):
        a = i / 9 * 6.283; c.boule((math.cos(a) * .3, math.sin(a) * .3, .24), (.09, .09, .08), habit, sub=2)
    c.tube([(-.2, -.12, .66), (0, -.27, .52), (.24, -.1, .4)], [.035] * 3, '#7a4526', n=8)
    t = P('tete', 0, 0, .72)
    t.boule((0, 0, .98), (.34, .31, .33), peau, sub=4)
    t.boule((0, .09, 1.06), (.42, .34, .37), poil, sub=4, bruit=.09, freq=5)
    r = random.Random(4)
    for i in range(16):
        a = i / 16 * 6.283 + .2; z = r.uniform(.98, 1.35)
        t.tube([(math.cos(a) * .25, math.sin(a) * .22 + .1, z), (math.cos(a) * .47, math.sin(a) * .36 + .13, z + r.uniform(-.05, .13))], [.1, .015], poil, n=7, sub=2)
    for x in (-.17, 0, .17): t.tube([(x, .0, 1.33), (x * 1.3, -.2, 1.31), (x * 1.7, -.3, 1.2)], [.1, .08, .02], poil, n=8)
    t.boule((0, -.36, .93), (.125, .12, .105), nez, sub=3)
    t.yeux(-.315, 1.05, .135, .052)
    t.tube([(-.22, -.29, 1.155), (0, -.35, 1.13), (.22, -.29, 1.155)], [.035, .045, .035], poil, n=8)
    for x in (-1, 1): t.boule((x * .34, -.02, .97), (.07, .06, .1), peau, sub=2); t.boule((x * .22, -.27, .92), (.06, .03, .045), '#ff8f7a', sub=2)
    if barbe:
        t.boule((0, -.12, .76), (.31, .22, .2), poil, sub=4, bruit=.07, freq=6)
        for x in (-.2, -.1, 0, .1, .2): t.tube([(x, -.2, .75), (x * 1.1, -.27, .55 + abs(x) * .5)], [.09, .012], poil, n=7, sub=2)
        t.boule((0, -.335, .81), (.1, .03, .035), '#7c2230', sub=2); t.bloc((.02, -.355, .825), (.05, .03, .04), '#fff6dc', biseau=.012)
    else: t.tube([(-.08, -.31, .82), (0, -.33, .79), (.08, -.31, .82)], [.014] * 3, '#7c2230', n=6)
    if chignon: t.boule((0, .1, 1.5), (.19, .19, .17), poil, sub=3, bruit=.05, freq=6)
    if os:
        z = 1.42; t.tube([(-.3, .02, z), (.3, .02, z + .03)], [.035, .035], '#fff0cf', n=8)
        for x, zz in ((-.32, z), (.32, z + .03)): t.boule((x, .02, zz + .035), .05, '#fff0cf', sub=2); t.boule((x, .02, zz - .035), .05, '#fff0cf', sub=2)
    L = [c, t]
    for cote, x in (('G', 1), ('D', -1)):
        b = P('bras' + cote, x * .27, 0, .64)
        b.tube([(x * .25, 0, .64), (x * .4, -.02, .5), (x * .43, -.05, .34)], [.075, .07, .075], peau, n=10)
        m = main if cote == 'D' else peau
        b.boule((x * .44, -.06, .28), (.115, .1, .115), m, sub=3)
        for q in (-1, 0, 1): b.boule((x * .44 + q * .06, -.13, .23), .048, m, sub=2)
        L.append(b)
        j = P('jambe' + cote, x * .14, 0, .26)
        j.tube([(x * .14, 0, .28), (x * .14, 0, .1)], [.085, .09], peau, n=10)
        j.boule((x * .15, -.06, .07), (.115, .17, .075), peau, sub=3)
        for q in (-1, 0, 1): j.boule((x * .15 + q * .06, -.21, .055), .042, peau, sub=2)
        L.append(j)
    return L
@modele
def ougo(): return humain('#f3a878', '#6b2f2a', '#ff9c2e', '#7a2d1c')
@modele
def meme(): return humain('#d98d63', '#f1e8e4', '#8a5bd0', '#4b2a8c', barbe=False, chignon=True, main='#d98d63', nez='#c8704f')
@modele
def pip(): return humain('#c47a4e', '#e0632b', '#2fb7a3', '#12685f', barbe=False, os=False, main='#c47a4e', nez='#ad5c38')
@modele
def chasseur(): return humain('#a9653f', '#262036', '#f0d9a8', '#a9653f', main='#a9653f', nez='#8d4a2c')

@modele
def raptounet():
    c = P('corps', 0, 0, .42)
    c.boule((0, .08, .5), (.26, .36, .27), '#ff6f61', bas='#ffd9a0', sub=4, taches='#c9304f', tf=5)
    c.tube([(0, .3, .5), (0, .62, .56), (0, .92, .74)], [.19, .11, .02], '#ff6f61', n=12)
    for i in range(6): c.tube([(0, .1 + i * .14, .74 - i * .012), (0, .15 + i * .14, .9 - i * .02)], [(.03, .07), (.01, .015)], '#ffd23f', n=7, sub=2)
    for x in (-1, 1): c.tube([(x * .2, -.16, .48), (x * .24, -.32, .42)], [.045, .03], '#ff6f61', n=8, sub=2)
    t = P('tete', 0, -.15, .68)
    t.boule((0, -.24, .92), (.27, .29, .25), '#ff6f61', sub=4, taches='#c9304f', tf=5, seuil=.2)
    t.boule((0, -.46, .85), (.19, .19, .13), '#ffb08a', sub=3)
    t.yeux(-.42, .99, .16, .06, blanc=True)
    for x in (-1, 1): t.boule((x * .07, -.645, .9), .018, '#5a1830', sub=1); t.tube([(x * .1, -.58, .76), (x * .1, -.59, .7)], [.03, .008], '#ffffff', n=6, sub=1)
    for i in (-1, 0, 1): t.tube([(i * .05, -.08, 1.1), (i * .13, .06, 1.34 - abs(i) * .06)], [(.05, .03), (.012, .01)], ['#ffd23f', '#38c6c0', '#ffd23f'][i + 1], n=7, sub=2)
    L = [c, t]
    for n, x in (('G', 1), ('D', -1)):
        j = P('jambe' + n, x * .17, .08, .42)
        j.boule((x * .19, .08, .38), (.11, .16, .17), '#ff6f61', sub=3); j.tube([(x * .19, .12, .28), (x * .19, .04, .06)], [.06, .05], '#ffb08a', n=8, sub=2)
        for q in (-1, 0, 1): j.boule((x * .19 + q * .06, -.07, .045), (.04, .09, .04), '#ffd23f', sub=2)
        L.append(j)
    return L
@modele
def mammouton():
    c = P('corps', 0, 0, .5)
    c.boule((0, .2, .72), (.52, .62, .5), '#a5548f', sub=4, bruit=.12, freq=4.5, bas='#6c2f6e')
    r = random.Random(2)
    for i in range(30):
        a = i / 30 * 6.283; c.tube([(math.cos(a) * .47, math.sin(a) * .55 + .2, .55), (math.cos(a) * .55, math.sin(a) * .64 + .2, r.uniform(.24, .32))], [.12, .02], '#8b3f80', n=6, sub=2)
    c.tube([(0, .8, .8), (0, .95, .66)], [.04, .07], '#6c2f6e', n=7, sub=2)
    t = P('tete', 0, -.3, .85)
    t.boule((0, -.45, .95), (.4, .36, .38), '#b765a0', sub=4, bruit=.05, freq=5)
    t.boule((0, -.36, 1.27), (.26, .24, .2), '#ff9d5c', sub=3, bruit=.12, freq=6)
    for q in range(7): t.tube([((q - 3) * .06, -.5, 1.3), ((q - 3) * .09, -.72, 1.17)], [.07, .012], '#ff9d5c', n=6, sub=2)
    for x in (-1, 1):
        t.boule((x * .46, -.32, .95), (.2, .07, .25), '#b765a0', rot=(0, x * .3, x * -.4), sub=3); t.boule((x * .48, -.36, .94), (.13, .05, .17), '#ffb3b8', rot=(0, x * .3, x * -.4), sub=3)
        t.tube([(x * .2, -.7, .8), (x * .3, -.95, .66), (x * .28, -1.13, .84)], [.07, .06, .015], '#fff3d6', n=9)
        t.boule((x * .25, -.755, .92), (.06, .03, .045), '#ff8fa0', sub=2)
    t.yeux(-.785, 1.04, .15, .058)
    t.tube([(0, -.76, .9), (0, -.98, .68), (0, -.97, .4), (0, -1.12, .3)], [.13, .11, .085, .07], '#b765a0', n=12)
    L = [c, t]
    for n, x, y in (('AG', .27, -.12), ('AD', -.27, -.12), ('RG', .27, .5), ('RD', -.27, .5)):
        j = P('jambe' + n, x, y, .4); j.cyl((x, y, 0), .16, .15, .45, '#8b3f80', biseau=.05)
        for q in (-1, 0, 1): j.boule((x + q * .08, y - .13, .06), .045, '#ffe3b8', sub=2)
        L.append(j)
    return L
@modele
def ptero():
    c = P('corps', 0, 0, .3)
    c.boule((0, .05, .34), (.2, .32, .19), '#35b8c9', bas='#d9fff2', sub=4)
    c.boule((0, -.3, .5), (.17, .2, .16), '#35b8c9', sub=3); c.tube([(0, -.42, .48), (0, -.72, .44)], [.085, .02], '#ffb52e', n=9, sub=3)
    c.tube([(0, -.24, .6), (0, .0, .74), (0, .16, .78)], [(.05, .08), (.035, .06), (.01, .02)], '#ff5d8f', n=8); c.yeux(-.43, .56, .1, .04)
    for x in (-1, 1): c.tube([(x * .08, .2, .2), (x * .09, .32, .08)], [.03, .03], '#ffb52e', n=6, sub=1)
    c.tube([(0, .3, .35), (0, .52, .38)], [(.08, .04), (.12, .015)], '#ff5d8f', n=8, sub=2)
    L = [c]
    for n, x in (('G', 1), ('D', -1)):
        a = P('aile' + n, x * .14, 0, .4)
        a.tube([(x * .1, .06, .4), (x * .6, .03, .5), (x * 1.0, .12, .46), (x * 1.3, .3, .42)], [(.24, .03), (.27, .025), (.2, .02), (.03, .012)], '#35b8c9', n=10, taches='#ff5d8f', tf=2.6, seuil=.2)
        a.tube([(x * .1, -.12, .42), (x * .62, -.2, .53), (x * 1.3, .28, .44)], [.045, .04, .015], '#1f8aa8', n=7); L.append(a)
    return L
@modele
def griffouille():
    c = P('corps', 0, 0, .4); r = random.Random(9)
    c.boule((0, 0, .45), .3, '#241a38', sub=3, bruit=.1, freq=5)
    for i in range(12): # pelote de traits
        a, b, d = r.uniform(0, 6.28), r.uniform(-1, 1), r.uniform(.33, .43); m = Euler((b, a, r.uniform(0, 3))).to_matrix()
        c.tube([V((0, 0, .45)) + m @ V((math.cos(q) * d, math.sin(q) * d, r.uniform(-.05, .05))) for q in [z * .75 for z in range(8)]], [.03] * 8, r.choice(['#3b2a63', '#241a38', '#5a3f9c']), n=5, sub=3)
    for i in range(8): a = i * .785; c.tube([(math.cos(a) * .3, math.sin(a) * .3, .65), (math.cos(a) * .5, math.sin(a) * .5, r.uniform(.8, 1.02))], [.05, .008], '#3b2a63', n=5, sub=2)
    for x in (-1, 1): c.boule((x * .14, -.36, .52), (.11, .07, .13), '#fdfbff', sub=3); c.boule((x * .12, -.43, .5), (.04, .02, .055), '#ff2f6d', sub=2)
    c.tube([(-.15, -.4, .32), (-.07, -.42, .27), (0, -.42, .33), (.07, -.42, .27), (.15, -.4, .32)], [.02] * 5, '#fdfbff', n=5)
    L = [c]
    for n, x in (('G', .16), ('D', -.16)): j = P('jambe' + n, x, 0, .2); j.tube([(x, 0, .22), (x, -.02, .03), (x, -.12, .03)], [.04, .04, .05], '#241a38', n=6); L.append(j)
    return L
@modele
def auroch():
    A, B = '#c8532c', '#8a2f22'
    c = P('corps', 0, 0, 1.1)
    c.boule((0, .5, 1.5), (.95, 1.35, .95), A, bas=B, sub=5, bruit=.12, freq=2); c.boule((0, -.3, 1.95), (.8, .75, .7), B, sub=4, bruit=.2, freq=4)
    c.tube([(0, 1.75, 1.7), (0, 2.1, 1.3), (0, 2.15, .8)], [.09, .07, .06], B, n=8); c.boule((0, 2.16, .7), (.14, .14, .22), '#3c1520', sub=3, bruit=.1, freq=6)
    for x in (-1, 1): # spirales peintes sur les flancs
        c.tube([(x * (.93 - .05 * abs(q - 9) * .1), .55 + math.cos(q * .7) * q * .035, 1.55 + math.sin(q * .7) * q * .035) for q in range(18)], [.04] * 18, '#ffd58a', n=6, sub=2)
    t = P('tete', 0, -.8, 1.6)
    t.boule((0, -1.15, 1.6), (.56, .62, .52), A, sub=4); t.boule((0, -1.62, 1.38), (.42, .34, .32), '#ffcf9e', sub=4)
    for x in (-1, 1):
        t.tube([(x * .4, -1.0, 1.95), (x * 1.05, -1.1, 2.05), (x * 1.3, -1.4, 2.5), (x * 1.1, -1.55, 2.85)], [.19, .16, .1, .02], '#fff0cf', bas='#f0b765', n=12)
        t.boule((x * .16, -1.93, 1.45), (.06, .04, .07), '#5a1830', sub=2); t.boule((x * .62, -.95, 1.62), (.28, .1, .14), B, rot=(0, x * .4, 0), sub=3)
    t.yeux(-1.63, 1.78, .27, .1, blanc=True); t.boule((0, -1.05, 2.1), (.38, .35, .25), '#3c1520', sub=3, bruit=.15, freq=5)
    L = [c, t]
    for n, x, y in (('AG', .5, -.25), ('AD', -.5, -.25), ('RG', .5, 1.25), ('RD', -.5, 1.25)):
        j = P('jambe' + n, x, y, .95); j.tube([(x, y, 1.05), (x, y + .03, .5), (x, y, .22)], [.3, .2, .19], B, n=12); j.cyl((x, y, 0), .24, .2, .24, '#3c1520', biseau=.05); L.append(j)
    return L
@modele
def libellule():
    c = P('corps', 0, 0, 0)
    c.tube([(0, -.5, 0), (0, .1, .05), (0, .9, .02), (0, 2.0, -.1)], [.24, .26, .13, .07], '#7c4dff', n=12, taches='#3ce0c8', tf=3)
    c.boule((0, -.75, .05), (.3, .27, .26), '#7c4dff', sub=3)
    for x in (-1, 1): c.boule((x * .22, -.85, .12), (.2, .19, .21), '#ff5d8f', sub=3); c.boule((x * .26, -1.0, .2), .05, '#ffffff', sub=2)
    L = [c]
    for n, x in (('G', 1), ('D', -1)):
        a = P('aile' + n, x * .1, 0, .15)
        for y, d in ((-.2, -.3), (.2, .4)): a.tube([(x * .1, y, .2), (x * 1.0, y + d * .6, .3), (x * 1.9, y + d, .3)], [(.1, .02), (.26, .02), (.12, .015)], '#c5fff4', n=8)
        L.append(a)
    return L

# ---------------------------------------------------------------- objets a copier
@modele
def bloc():
    b = P('bloc'); b.bloc((0, 0, .6), (1.18, 1.18, 1.18), '#f0a05a', bas='#c9663f', biseau=.17, bruit=.05, freq=2.5)
    for r in range(4): # une main sur chaque face
        m = Matrix.Rotation(r * math.pi / 2, 3, 'Z')
        def q(x, z, y=-.6, m=m): return tuple(m @ V((x, y, z)))
        b.tube([q(-.05, .5), q(.05, .5)], [.12, .12], '#fff0cf', n=8, sub=1)
        for i in range(5):
            a = .55 + i * .5; b.tube([q(math.cos(a) * .12, .5 + math.sin(a) * .12), q(math.cos(a) * .32, .5 + math.sin(a) * .32)], [.045, .04], '#fff0cf', n=6, sub=1)
    return [b]
@modele
def tambour():
    b = P('tambour'); b.tour((0, 0, 0), [(.5, 0), (.62, .06), (.7, .3), (.68, .5), (.62, .56)], '#b5452f', n=28, bas='#7a2438')
    b.tour((0, 0, .5), [(.7, 0), (.74, .05), (.7, .11), (.3, .13), (.02, .135)], '#ffe2ad', n=28)
    for i in range(12):
        a, c = i / 12 * 6.283, (i + .5) / 12 * 6.283
        b.tube([(math.cos(a) * .72, math.sin(a) * .72, .5), (math.cos(c) * .68, math.sin(c) * .68, .1)], [.025, .025], '#fff0cf', n=5, sub=1); b.boule((math.cos(a) * .73, math.sin(a) * .73, .53), .05, '#2fb7a3', sub=2)
    for r in (.2, .42): b.tube([(math.cos(q * .5236) * r, math.sin(q * .5236) * r, .635) for q in range(13)], [(.03, .012)] * 13, '#e2452e', n=5, sub=2)
    return [b]
@modele
def rondin():
    b = P('rondin'); b.tour((0, 1.9, .42), [(.36, 0), (.44, .06), (.41, 1.0), (.44, 2.0), (.4, 3.0), (.44, 3.74), (.36, 3.8)], '#9b5a34', rot=(math.pi / 2, 0, 0), n=18, bruit=.05, freq=3)
    for y, s in ((1.9, 1), (-1.9, -1)):
        for r, c in ((.35, '#ffd592'), (.24, '#e39a52'), (.13, '#ffd592')): b.tour((0, y + s * (.012 + (.35 - r) * .05), .42), [(r, -.01), (r, .01)], c, rot=(math.pi / 2, 0, 0), n=18)
    b.tube([(.3, .7, .6), (.6, .85, .85)], [.1, .07], '#9b5a34', n=8, sub=2); b.boule((.66, .9, .95), (.17, .15, .11), '#7cc64c', sub=2)
    b.boule((-.1, -.8, .82), (.25, .5, .08), '#7cc64c', sub=3, bruit=.05, freq=5); return [b]
@modele
def feu():
    b = P('base'); 
    for i in range(8): a = i * .785; b.boule((math.cos(a) * .42, math.sin(a) * .42, .1), (.15, .14, .12), ['#9d8ba8', '#7f6d92'][i % 2], sub=2, bruit=.03)
    for i in range(4): a = i * 1.57 + .4; b.tube([(math.cos(a) * .34, math.sin(a) * .34, .08), (0, 0, .4)], [.07, .06], '#7a3f28', n=7, sub=1)
    f = P('flamme', 0, 0, .15)
    f.tour((0, 0, .12), [(.12, 0), (.28, .14), (.26, .32), (.14, .6), (.03, .9)], '#ff4d1f', n=14, bruit=.06, freq=4)
    f.tour((0, -.06, .13), [(.1, 0), (.24, .12), (.18, .3), (.07, .5), (.02, .62)], '#ffb01f', n=12); f.tour((0, -.13, .14), [(.07, 0), (.17, .1), (.1, .24), (.02, .38)], '#fff3a0', n=10); return [b, f]
@modele
def champilampe():
    b = P('pied'); b.tube([(0, 0, 0), (.04, 0, .35), (0, 0, .75)], [.15, .1, .1], '#ffeed2', n=10); b.boule((.22, -.05, .1), (.07, .07, .1), '#ffeed2', sub=2)
    c = P('chapeau', 0, 0, .7); c.tour((0, 0, .66), [(.1, .04), (.44, -.02), (.5, .06), (.44, .22), (.27, .38), (.03, .44)], '#3ce0c8', n=24, bas='#1a8fd0')
    for i in range(9): a = i * 2.4; r = .1 + i * .035; c.boule((math.cos(a) * r, math.sin(a) * r, 1.095 - r * r * 1.15), (.055, .055, .03), '#fffbd0', sub=2)
    c.tour((.22, -.05, .18), [(.03, 0), (.13, .01), (.1, .09), (.01, .13)], '#3ce0c8', n=12); return [b, c]

# ---------------------------------------------------------------- mecanismes
@modele
def dalle():
    a = P('cadre'); a.tour((0, 0, -.1), [(.95, 0), (1.0, .1), (.96, .17), (.82, .18), (.8, .1)], '#8f7aa8', n=28)
    b = P('plateau'); b.tour((0, 0, -.02), [(.76, 0), (.76, .16), (.7, .22), (.02, .23)], '#ffcf4a', n=28); b.boule((0, -.02, .2), (.2, .2, .04), '#c9304f', sub=3)
    for i in range(5): t = .45 + i * .56; b.tube([(math.cos(t) * .15, math.sin(t) * .15, .215), (math.cos(t) * .47, math.sin(t) * .47, .215)], [(.07, .025)] * 2, '#c9304f', n=6, sub=1)
    return [a, b]
@modele
def porte():
    a = P('cadre')
    for x in (-1, 1): a.tube([(x * 1.75, 0, 0), (x * 1.95, 0, 1.6), (x * 1.3, 0, 3.1), (x * .15, 0, 3.7)], [.32, .3, .22, .07], '#fff0cf', bas='#e8b06a', n=12)
    b = P('panneau')
    for i in range(7): x = -1.5 + i * .5; b.tube([(x, 0, .05), (x, 0, 2.45 + .4 * math.cos(x * .9))], [.24, .22], ['#a5583a', '#c06f41'][i % 2], n=9, sub=3, bruit=.03)
    for z in (.7, 1.9): b.tube([(-1.7, -.22, z), (0, -.27, z - .06), (1.7, -.22, z)], [.06] * 3, '#ffd23f', n=6)
    b.boule((0, -.3, 1.35), (.42, .08, .42), '#38c6c0', sub=3); b.boule((0, -.37, 1.35), (.2, .06, .2), '#fff0cf', sub=3); return [a, b]
@modele
def ronces():
    b = P('ronces'); r = random.Random(5)
    for i in range(11):
        x = -1.7 + i * .34; pts = [(x, r.uniform(-.3, .3), 0), (x + r.uniform(-.7, .7), r.uniform(-.45, .45), .9), (x + r.uniform(-.7, .7), r.uniform(-.45, .45), 1.8), (x + r.uniform(-.8, .8), r.uniform(-.4, .4), 2.7)]
        b.tube(pts, [.15, .13, .11, .03], r.choice(['#7d3cae', '#5b2b8c', '#a04bc0']), n=8)
        for p in pts[1:]:
            for q in range(3): d = V((r.uniform(-1, 1), r.uniform(-1, 1), r.uniform(-.3, 1))).normalized(); b.tube([V(p), V(p) + d * .32], [.06, .006], '#ffd6f2', n=5, sub=1)
        if i % 2: b.boule(pts[2], .19, '#ff4f8b', sub=2, bruit=.06, freq=8)
    return [b]
@modele
def fissure():
    b = P('mur')
    for x, z, s in ((-1.1, .7, 1.35), (.25, .65, 1.4), (1.3, .75, 1.2), (-.65, 1.95, 1.4), (.75, 1.95, 1.5), (-1.4, 2.9, .9), (0, 3.0, 1.1), (1.3, 3.0, .9)): b.bloc((x, 0, z), (s, 1.0, s * 1.02), '#d88a5a', biseau=.28, bruit=.1, freq=2, rot=(0, x * .07, 0), bas='#b05a4a')
    b.tube([(-.5, -.57, 3.0), (-.1, -.62, 2.3), (-.45, -.64, 1.7), (.15, -.62, 1.1), (-.15, -.6, .4)], [.02, .07, .06, .08, .03], '#43202f', n=6, sub=2)
    b.tube([(-.45, -.64, 1.7), (-1.0, -.62, 1.4)], [.06, .015], '#43202f', n=6); b.tube([(.15, -.62, 1.1), (.8, -.62, 1.4)], [.06, .015], '#43202f', n=6); return [b]
@modele
def boulet():
    b = P('boulet'); b.boule((0, 0, 0), 1.12, '#b08fc7', bas='#7d5fa3', sub=4, bruit=.16, freq=1.7)
    b.tube([(math.cos(q * .6) * (.1 + q * .045), -1.03 + (.1 + q * .045) ** 2 * .45, math.sin(q * .6) * (.1 + q * .045)) for q in range(14)], [.06] * 14, '#fff0cf', n=6, sub=2); return [b]
@modele
def brasero():
    b = P('base'); b.tour((0, 0, 0), [(.42, 0), (.46, .1), (.2, .3), (.18, .7), (.4, .85), (.6, 1.1), (.55, 1.14), (.4, 1.0), (.02, .95)], '#9276b8', n=22, bruit=.03, bas='#5d4685')
    for i in range(6): a = i * 1.047; b.boule((math.cos(a) * .55, math.sin(a) * .55, 1.02), .07, '#ffcf4a', sub=2)
    f = P('flamme', 0, 0, 1.0); f.tour((0, 0, .95), [(.15, 0), (.4, .2), (.36, .45), (.18, .85), (.03, 1.25)], '#ff4d1f', n=14, bruit=.08, freq=3); f.tour((0, -.1, 1.0), [(.1, 0), (.28, .17), (.2, .42), (.03, .8)], '#ffc02e', n=12); return [b, f]
@modele
def oeilcristal():
    b = P('base'); b.tour((0, 0, 0), [(.5, 0), (.52, .15), (.3, .35), (.26, .9), (.36, 1.0)], '#7f6d92', n=18, bruit=.05)
    c = P('oeil', 0, 0, 1.35); c.boule((0, 0, 1.38), (.44, .3, .42), '#fff0cf', sub=3); c.boule((0, -.22, 1.38), (.23, .12, .26), '#38c6c0', sub=3); c.boule((0, -.32, 1.38), (.1, .05, .15), '#1a1030', sub=2)
    f = P('paupiere', 0, 0, 1.38); f.boule((0, -.02, 1.38), (.48, .345, .46), '#9276b8', sub=3); f.tube([(-.32, -.27, 1.34), (0, -.36, 1.26), (.32, -.27, 1.34)], [.03] * 3, '#3a2555', n=6); return [b, c, f]
@modele
def oeuf():
    n = P('nid'); r = random.Random(3)
    for i in range(26): a = r.uniform(0, 6.28); n.tube([(math.cos(a) * .6, math.sin(a) * .6, r.uniform(.06, .22)), (math.cos(a + .8) * .72, math.sin(a + .8) * .72, r.uniform(.1, .3)), (math.cos(a + 1.5) * .6, math.sin(a + 1.5) * .6, r.uniform(.06, .22))], [.05, .06, .03], r.choice(['#d99a4e', '#a9683a', '#f0c070']), n=5, sub=2)
    b = P('bas'); b.tour((0, 0, .08), [(.2, 0), (.42, .15), (.5, .42), (.47, .58), (.4, .55), (.05, .5)], '#fff3dc', n=26, taches='#ff7a59', tf=5)
    h = P('haut', 0, .4, .65); h.tour((0, 0, .6), [(.05, .03), (.4, .02), (.47, .06), (.4, .35), (.25, .58), (.03, .7)], '#fff3dc', n=26, taches='#38c6c0', tf=5); return [n, b, h]
@modele
def ambre():
    b = P('ambre'); b.boule((0, 0, .3), (.2, .16, .28), '#ffa51f', bas='#ff6a1f', sub=3); b.boule((-.05, -.13, .38), (.05, .03, .08), '#fff3a0', sub=2); return [b]
@modele
def main():
    b = P('main'); b.boule((0, 0, .5), (.28, .09, .3), '#ffffff', sub=3)
    for i, (a, l) in enumerate(((.15, .42), (.95, .6), (1.4, .68), (1.85, .62), (2.35, .52))): b.tube([(math.cos(a) * .16, 0, .5 + math.sin(a) * .16), (math.cos(a) * l, 0, .5 + math.sin(a) * l)], [.085, .075], '#ffffff', n=9, sub=2)
    return [b]
@modele
def totem():
    b = P('totem'); b.cyl((0, 0, 0), .75, .6, .5, '#7f6d92', bruit=.08, biseau=.1)
    for z, s, c in ((.95, 1.0, '#ff7a59'), (1.85, .9, '#38c6c0'), (2.65, .75, '#ffcf4a')):
        b.bloc((0, 0, z), (s, s * .9, .9), c, biseau=.25, bruit=.04); b.yeux(-s * .45, z + .12, s * .22, .08, blanc=True); b.tube([(-.2, -s * .46, z - .2), (0, -s * .48, z - .26), (.2, -s * .46, z - .2)], [.03] * 3, '#43202f', n=6)
    for x in (-1, 1): b.tube([(x * .3, 0, 2.85), (x * .8, 0, 3.0), (x * .95, 0, 3.6)], [.13, .11, .02], '#fff0cf', n=9)
    return [b]

# ---------------------------------------------------------------- decor
@modele
def arbre_boule():
    b = P('arbre'); b.tube([(0, 0, -.2), (.1, 0, 1.0), (-.1, .05, 2.1), (.05, 0, 2.9)], [.36, .22, .2, .16], '#8a4a5c', bas='#5c2b46', n=10)
    for i in range(5): a = i * 1.257; b.tube([(math.cos(a) * .15, math.sin(a) * .15, .25), (math.cos(a) * .62, math.sin(a) * .62, -.08)], [.13, .05], '#6e3850', n=6, sub=2)
    for x, y, z, s, c in ((0, 0, 3.6, 1.25, '#ff7f8e'), (.95, .2, 3.1, .8, '#ff9a76'), (-.9, -.25, 3.05, .85, '#f2607f'), (.15, -.85, 2.95, .75, '#ff9a76'), (-.1, .9, 3.1, .8, '#f2607f'), (.3, .1, 4.5, .75, '#ffb58a')): b.boule((x, y, z), (s, s, s * .85), c, bas='#c93d72', sub=3, bruit=.16, freq=2.2)
    for i in range(7): a = i * 2.4; b.boule((math.cos(a) * 1.15, math.sin(a) * 1.15, 3.0 + i * .2), .11, '#ffe45e', sub=2)
    return [b]
@modele
def arbre_dragon():
    b = P('arbre'); b.tube([(0, 0, -.2), (0, 0, 1.3), (.1, 0, 2.2)], [.42, .27, .26], '#d9a066', bas='#a05a3c', n=10, bruit=.06, freq=4)
    for i in range(6):
        a = i * 1.047; x, y = math.cos(a), math.sin(a); b.tube([(.08, 0, 2.0), (x * .55, y * .55, 2.8), (x * 1.0, y * 1.0, 3.3)], [.18, .13, .1], '#d9a066', n=7)
        b.boule((x * 1.1, y * 1.1, 3.55), (.72, .72, .36), '#1fae8f', bas='#0d6f78', sub=3, bruit=.12, freq=3)
        for q in range(7): t = q * .9; b.tube([(x * 1.1 + math.cos(t) * .5, y * 1.1 + math.sin(t) * .5, 3.6), (x * 1.1 + math.cos(t) * .95, y * 1.1 + math.sin(t) * .95, 3.72)], [(.1, .04), (.01, .01)], '#46d6a0', n=5, sub=1)
    b.boule((.05, 0, 3.75), (.8, .8, .42), '#2cc79b', bas='#0d6f78', sub=3, bruit=.12, freq=3); return [b]
@modele
def fougere():
    b = P('fougere')
    for i in range(9):
        a = i * .698 + (i % 2) * .2; l = .95 + .25 * (i % 3); x, y = math.cos(a), math.sin(a); n = 9
        pts = [(x * l * t, y * l * t, .1 + 1.15 * t * l - 1.05 * t * t * l) for t in [q / n for q in range(n + 1)]]
        b.tube(pts, [((.03 if q % 2 else .15) * (1.15 - q / n), .018) for q in range(n + 1)], '#25b59a' if i % 2 else '#3fd39c', bas='#0f7d86', n=6, sub=1)
    for i in range(3): a = i * 2.1 + .3; b.tube([(0, 0, .1), (math.cos(a) * .12, math.sin(a) * .12, .7), (math.cos(a) * .3, math.sin(a) * .3, .85), (math.cos(a) * .36, math.sin(a) * .36, .7), (math.cos(a) * .26, math.sin(a) * .26, .66)], [.035, .03, .035, .04, .05], '#ff8ab0', n=6, sub=2)
    return [b]
@modele
def herbe():
    b = P('herbe')
    for i in range(6): a = i * 1.047; h = .32 + .13 * (i % 3); b.tube([(math.cos(a) * .05, math.sin(a) * .05, -.05), (math.cos(a) * .12, math.sin(a) * .12, h * .6), (math.cos(a) * .27, math.sin(a) * .27, h)], [(.05, .02), (.04, .015), (.006, .005)], '#ffd166', bas='#e98a3c', n=4, sub=1)
    return [b]
@modele
def fleur():
    b = P('fleur')
    for x, y, h, c in ((0, 0, .5, '#ff4f8b'), (.22, .1, .36, '#7c4dff'), (-.15, .18, .42, '#38c6c0')):
        b.tube([(x * .5, y * .5, -.03), (x, y, h)], [.022, .018], '#0f7d86', n=5, sub=2)
        for i in range(5): a = i * 1.257; b.boule((x + math.cos(a) * .08, y + math.sin(a) * .08, h + .02), (.075, .055, .03), c, rot=(0, 0, a), sub=1)
        b.boule((x, y, h + .04), .05, '#ffe45e', sub=1)
    return [b]
@modele
def champignon():
    b = P('champignon')
    for x, y, s, c in ((0, 0, 1, '#e2452e'), (.55, .2, .55, '#ff8a3c'), (-.4, .3, .4, '#e2452e')):
        b.tube([(x, y, -.05), (x, y, .75 * s)], [.17 * s, .12 * s], '#ffeed2', n=9, sub=2); b.tour((x, y, .62 * s), [(.1 * s, .04 * s), (.52 * s, 0), (.58 * s, .08 * s), (.45 * s, .32 * s), (.2 * s, .47 * s), (.02 * s, .5 * s)], c, n=20)
        for i in range(7): a = i * 2.4; r = (.12 + i * .045) * s; b.boule((x + math.cos(a) * r, y + math.sin(a) * r, (.62 + .47 - (.12 + i * .045) ** 2 * 1.15) * s), (.065 * s, .065 * s, .04 * s), '#fff6dc', sub=2)
    return [b]
@modele
def rocher():
    b = P('rocher'); b.boule((0, 0, .45), (1.0, .8, .75), '#c98ba0', bas='#8a5a90', sub=4, bruit=.35, freq=1.3); b.boule((.85, .3, .2), (.5, .45, .4), '#dba0a0', bas='#8a5a90', sub=3, bruit=.2, freq=2); b.boule((-.2, .1, 1.05), (.45, .4, .12), '#ffc861', sub=3, bruit=.08, freq=4); return [b]
@modele
def hutte():
    b = P('hutte'); b.tour((0, 0, -.1), [(1.9, 0), (1.95, .4), (1.7, 1.3), (1.1, 2.3), (.3, 2.95), (.1, 3.0)], '#e98a4a', n=30, taches='#8c3a2a', tf=1.5, seuil=.3, bruit=.12, freq=1.5)
    for i in range(7): a = i * .898 + .45; b.tube([(math.cos(a) * 2.1, math.sin(a) * 2.1, -.1), (math.cos(a) * 1.85, math.sin(a) * 1.85, 1.3), (math.cos(a) * 1.0, math.sin(a) * 1.0, 2.6), (math.cos(a + 3.0) * .3, math.sin(a + 3.0) * .3, 3.5)], [.13, .12, .1, .04], '#fff0cf', n=8)
    b.boule((0, -1.75, .75), (.68, .32, .95), '#3b1c33', sub=3); b.tube([(-.75, -1.9, 0), (-.62, -1.85, 1.2), (0, -1.65, 1.8), (.62, -1.85, 1.2), (.75, -1.9, 0)], [.12, .11, .1, .11, .12], '#fff0cf', n=8)
    for x in (-.35, 0, .35): b.boule((x, -1.72 + abs(x) * .3, 1.95 - abs(x) * .5), .1, '#38c6c0', sub=2)
    return [b]
@modele
def cotes():
    b = P('cotes')
    for i in range(5):
        y = -2.2 + i * 1.1; s = [.75, 1, 1.05, .95, .7][i]
        for x in (-1, 1): b.tube([(x * .1, y, 2.7 * s), (x * 1.2 * s, y, 2.35 * s), (x * 1.55 * s, y + .1, 1.1 * s), (x * 1.15 * s, y + .15, -.2)], [.14, .15, .13, .07], '#fff0cf', bas='#ecc08a', n=9)
    b.tube([(0, y, 2.7 - abs(y) * .22) for y in (-2.9, -1.4, 0, 1.4, 2.9)], [.16, .2, .22, .2, .12], '#fff0cf', n=9); return [b]
@modele
def menhir():
    b = P('menhir'); b.bloc((0, 0, 1.3), (1.1, .8, 3.0), '#b58ac0', bas='#6f4f93', biseau=.38, bruit=.12, freq=1.5, rot=(0, .06, 0))
    b.tube([(math.cos(q * .6) * (.06 + q * .022), -.45, 1.6 + math.sin(q * .6) * (.06 + q * .022)) for q in range(14)], [.045] * 14, '#ffe2ad', n=6, sub=2); return [b]
@modele
def nenuphar():
    b = P('nenuphar'); b.tour((0, 0, 0), [(.5, 0), (.62, .05), (.55, .07), (.02, .05)], '#2cc79b', n=18)
    for i in range(6): a = i * 1.047; b.tube([(math.cos(a) * .05, math.sin(a) * .05, .06), (math.cos(a) * .2, math.sin(a) * .2, .22)], [(.07, .03), (.02, .01)], '#ffd0ea', n=6, sub=1)
    b.boule((0, 0, .14), .07, '#ffe45e', sub=2); return [b]
@modele
def stalagmite():
    b = P('stalagmite')
    for x, y, s in ((0, 0, 1), (.5, .2, .55), (-.4, .3, .7)): b.tour((x, y, -.1), [(.45 * s, 0), (.36 * s, .3 * s), (.2 * s, 1.1 * s), (.08 * s, 1.9 * s), (.01, 2.1 * s)], '#a58be0', bas='#4a3580', n=12, bruit=.08, freq=3)
    return [b]

for nom, f in M.items():
    if not SEULS or nom in SEULS: ecrire(nom, f())
