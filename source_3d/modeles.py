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
def modele(f):
    if f.__name__ in M: raise SystemExit("MODELE EN DOUBLE : " + f.__name__)   # deux terres ne partagent jamais un nom, sinon l'une efface l'autre
    M[f.__name__] = f; return f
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

# ---------------------------------------------------------------- terre 2 : le Marais aux Champilampes
C, S = math.cos, math.sin
def couvre_chef(t, c, bas, pointu=.36, large=.66):
    t.tour((0, .1, 1.3), [(large - .06, -.09), (large, -.05), (large * .72, .1), (large * .3, pointu * .8), (.02, pointu)], c, rot=(-.16, 0, 0), n=26, bas=bas)
@modele
def goutte(): # l'ancienne du village
    L = humain('#c98a6b', '#eceafa', '#2f8fc0', '#154c78', barbe=False, os=False, main='#c98a6b', nez='#b56a52'); t = L[1]
    couvre_chef(t, '#4fd18a', '#1c7f6c', .3, .66); t.tube([(0, .14, 1.56), (.03, .17, 1.76), (.12, .15, 1.84)], [.05, .035, .02], '#1c7f6c', n=7, haut=(0, 1, 0))
    return L
@modele
def roselin(): # le pecheur au chapeau de roseau
    L = humain('#a9653f', '#d5dcea', '#d9b64a', '#8a6a1e', os=False, main='#a9653f', nez='#8d4a2c'); couvre_chef(L[1], '#f0c66a', '#b57a34', .5, .64)
    b = L[3]; b.tube([(-.44, -.1, .3), (-.5, -.5, 1.3), (-.52, -1.1, 1.95)], [.028, .02, .01], '#8a4a2c', n=7); b.tube([(-.52, -1.1, 1.95), (-.52, -1.14, 1.0)], [.006, .006], '#fff6dc', n=4, sub=1); b.boule((-.52, -1.14, .96), (.05, .05, .06), '#ff4f6b', sub=2)
    return L
@modele
def floc(): # l'enfant au bonnet de grenouille
    L = humain('#e0a074', '#4a2f7c', '#ff7fae', '#b03a72', barbe=False, os=False, main='#e0a074', nez='#d07f58'); t = L[1]
    t.boule((0, .12, 1.24), (.52, .46, .29), '#6fd94e', sub=4, bas='#38a86a')
    for x in (-1, 1): t.boule((x * .24, -.1, 1.52), .15, '#6fd94e', sub=3); t.boule((x * .24, -.21, 1.54), (.1, .06, .105), '#fffaf0', sub=2); t.boule((x * .24, -.265, 1.54), (.05, .02, .06), '#2a1622', sub=2)
    return L
@modele
def filant(): # nenuphar qui glisse sur l'eau
    b = P('filant'); b.tour((0, 0, -.06), [(1.02, 0), (1.3, .07), (1.44, .26), (1.38, .29), (1.24, .19), (.02, .17)], '#3fe0a0', n=44, bas='#0f7d86')
    for i in range(11): a = i * .571 + .3; b.tube([(C(a) * .16, S(a) * .16, .118), (C(a) * 1.18, S(a) * 1.18, .135)], [(.04, .018), (.016, .012)], '#c4ffd6', n=5, sub=2)
    b.tube([(0, .25, .12), (0, .9, .14), (0, 1.42, .26)], [(.02, .015), (.09, .02), (.2, .03)], '#0f7d86', n=8, sub=2)
    for i in range(8): a = i * .785; b.tube([(C(a) * .05, .0 + S(a) * .05 + 1.02, .2), (C(a) * .2, S(a) * .2 + 1.02, .32), (C(a) * .2, S(a) * .2 + 1.02, .52)], [(.1, .04), (.12, .03), (.012, .01)], '#ff7fbd' if i % 2 else '#ffb4dc', n=7, sub=2)
    b.boule((0, 1.02, .38), .1, '#ffe45e', sub=2)
    for x in (-1, 1): b.boule((x * .26, -1.32, .36), .15, '#3fe0a0', sub=3); b.boule((x * .26, -1.43, .38), (.1, .06, .11), '#fffaf0', sub=2); b.boule((x * .26, -1.485, .38), (.045, .02, .06), '#2a1622', sub=2)
    b.tube([(-.1, -1.45, .2), (0, -1.47, .17), (.1, -1.45, .2)], [.014] * 3, '#0b4a55', n=5); return [b]
def rainure(c, x, y, z, V1='#7ee04a'): # yeux de grenouille
    for k in (-1, 1): c.boule((k * x, y, z), (.17, .16, .17), V1, sub=3); c.boule((k * x * 1.03, y - .1, z + .03), (.125, .09, .13), '#fffaf0', sub=3); c.boule((k * x * 1.03, y - .185, z + .03), (.075, .025, .05), '#2a1622', sub=2); c.boule((k * x * 1.03 + .03, y - .205, z + .06), .02, '#ffffff', sub=1)
@modele
def grenouille(): # elle lance tres loin devant elle
    r = P('ressort'); r.tube([(C(q * .5) * .34, S(q * .5) * .34 + .04, .04 + q * .0092) for q in range(40)], [.045] * 40, '#ff8a2c', n=7, sub=2)
    c = P('corps', 0, 0, .3); c.boule((0, .05, .52), (.52, .54, .33), '#7ee04a', bas='#fff3b0', sub=4, taches='#2ea86a', tf=4, seuil=.24)
    c.tour((0, .12, .76), [(.34, 0), (.41, .03), (.36, .08), (.02, .05)], '#ff7fae', n=26); rainure(c, .26, -.34, .86)
    c.tube([(-.3, -.42, .56), (-.12, -.5, .48), (.12, -.5, .48), (.3, -.42, .56)], [.018] * 4, '#1c5f4a', n=5)
    for x in (-1, 1):
        c.boule((x * .5, .2, .42), (.17, .32, .22), '#7ee04a', rot=(.3, 0, 0), sub=3, taches='#2ea86a', tf=5, seuil=.2); c.tube([(x * .52, .36, .34), (x * .6, .12, .3), (x * .6, -.12, .3)], [.09, .07, .06], '#7ee04a', n=8, sub=2)
        c.tube([(x * .34, -.26, .4), (x * .42, -.4, .28)], [.075, .06], '#7ee04a', n=8, sub=2)
        for q in (-1, 0, 1): c.boule((x * .6 + q * .07, -.24, .28), .05, '#ff8a2c', sub=2); c.boule((x * .43 + q * .06, -.47, .26), .04, '#ff8a2c', sub=2)
    return [r, c]
@modele
def rainette(): # petite grenouille perdue
    c = P('corps'); c.boule((0, .02, .15), (.19, .2, .15), '#ff9ad8', bas='#fff3d0', sub=3, taches='#e0509a', tf=9, seuil=.2)
    for x in (-1, 1): c.boule((x * .1, -.1, .29), .075, '#ff9ad8', sub=2); c.boule((x * .1, -.15, .3), (.055, .035, .055), '#fffaf0', sub=2); c.boule((x * .1, -.18, .3), (.028, .012, .028), '#2a1622', sub=1); c.boule((x * .19, .08, .1), (.07, .11, .07), '#ff9ad8', sub=2); c.boule((x * .13, -.16, .03), (.05, .06, .025), '#ffcf4a', sub=1)
    return [c]
@modele
def chanteuse(): # choriste de pierre et de mousse ; sa gorge gonfle quand elle chante
    b = P('socle'); b.tour((0, 0, 0), [(.62, 0), (.66, .12), (.5, .3), (.5, .42), (.58, .5), (.02, .52)], '#8f7aa8', n=24, bruit=.04, bas='#5a4678')
    c = P('corps', 0, 0, .5); c.boule((0, .08, .84), (.44, .42, .38), '#ffffff', bas='#d9d0f0', sub=4, taches='#c9bfe8', tf=4, seuil=.24)
    for k in (-1, 1): c.boule((k * .23, -.2, 1.2), .16, '#ffffff', sub=3); c.boule((k * .24, -.3, 1.22), (.11, .08, .12), '#fffaf0', sub=2); c.tube([(k * .24 - .1, -.375, 1.21), (k * .24, -.385, 1.185), (k * .24 + .1, -.375, 1.21)], [.014] * 3, '#2a1622', n=5); c.boule((k * .42, .12, .66), (.15, .26, .18), '#ffffff', sub=3); c.tube([(k * .3, -.2, .75), (k * .34, -.34, .54)], [.07, .06], '#ffffff', n=8, sub=2)
    c.tube([(-.26, -.32, .95), (0, -.4, .9), (.26, -.32, .95)], [.016] * 3, '#3a2a5c', n=5)
    g = P('gorge', 0, -.2, .74); g.boule((0, -.26, .74), (.24, .2, .19), '#ffffff', sub=3); return [b, c, g]
@modele
def luciole():
    c = P('corps'); c.boule((0, -.06, .02), (.13, .16, .13), '#6b46b0', sub=3); c.boule((0, -.24, .06), (.14, .13, .13), '#8a5fd6', sub=3); c.yeux(-.345, .09, .065, .038, blanc=True)
    for x in (-1, 1): c.tube([(x * .05, -.26, .16), (x * .1, -.36, .28), (x * .15, -.42, .28)], [.014, .011, .014], '#3a2468', n=5, sub=2); c.boule((x * .15, -.42, .285), .025, '#ff7fae', sub=1); c.boule((x * .1, -.32, .01), (.03, .015, .02), '#ff9ab8', sub=1)
    f = P('flamme'); f.boule((0, .2, -.02), (.16, .23, .16), '#fff58a', bas='#ffcf3a', sub=3); L = [c, f]
    for n, x in (('G', 1), ('D', -1)): a = P('aile' + n, x * .05, 0, .1); a.tube([(x * .04, -.04, .12), (x * .24, .04, .24), (x * .42, .12, .24)], [(.05, .012), (.12, .012), (.07, .01)], '#d8fff6', n=7, sub=2); a.tube([(x * .04, .04, .11), (x * .18, .16, .18), (x * .28, .26, .17)], [(.04, .01), (.08, .01), (.04, .008)], '#d8fff6', n=7, sub=2); L.append(a)
    return L
@modele
def ammonite(): # on souffle dedans : l'eau du marais monte ou descend
    b = P('socle'); b.tour((0, 0, 0), [(.7, 0), (.74, .12), (.5, .3), (.46, .42), (.56, .52), (.3, .5), (.02, .46)], '#8f7aa8', n=22, bruit=.05, bas='#5a4678')
    for i in range(5): a = i * 1.257 + .3; b.boule((C(a) * .7, S(a) * .7, .1), (.14, .12, .1), '#4fd1b0', sub=2, bruit=.03)
    c = P('coquille', 0, 0, .5); Z = 1.26; n = 96; R = lambda t: .07 * math.exp(.135 * t); O = lambda t: V((C(t - .55) * R(t), 0, Z + S(t - .55) * R(t))); th = [q / n * 16.4 for q in range(n + 1)]
    c.tube([O(t) for t in th], [(R(t) * .47, R(t) * .43) for t in th], '#ff9a78', n=12, sub=1, haut=(0, 1, 0), bas='#ff5d8f')
    for q in range(17): # cotes de la coquille
        t = 5.2 + q * .64; o = O(t); u = V((C(t - .55), 0, S(t - .55))); k = R(t) * .455; c.tube([o + u * C(f) * k + V((0, -1, 0)) * S(f) * k for f in [z * .5236 for z in range(13)]], [.012 + R(t) * .055] * 13, '#fff0cf', n=5, sub=1)
    t = 16.4; o = O(t); d = V((-S(t - .55), 0, C(t - .55))); a = math.atan2(d.x, d.z); c.tour(o - d * .02, [(.24, 0), (.33, .16), (.46, .3), (.43, .31), (.28, .16), (.02, .06)], '#ffe0c8', rot=(0, a, 0), n=24, bas='#ff8aa0')
    c.boule((0, -.06, Z), (.07, .06, .07), '#ffd23f', sub=2); return [b, c]
@modele
def dormeur(): # champignon qui s'ouvre a la lumiere ; le dessus ouvert est a z = 0
    b = P('pied'); b.tube([(.1, 0, -4.2), (-.08, .05, -2.4), (.04, 0, -1.2), (0, 0, -.2)], [.3, .2, .17, .2], '#ffeed2', bas='#7a6aa8', n=12, haut=(0, 1, 0)); b.tour((0, 0, -.62), [(.2, 0), (.42, -.06), (.36, .06), (.18, .12)], '#ffd8e8', n=20)
    c = P('chapeau', 0, 0, -.2); c.tour((0, 0, 0), [(.2, -.3), (1.18, -.24), (1.4, -.12), (1.34, -.02), (.02, .0)], '#ff6fae', bas='#a03a9c', n=36)
    c.tube([(C(q * .5236) * 1.32, S(q * .5236) * 1.32, -.06) for q in range(13)], [.06] * 13, '#fff3d6', n=6, sub=2)
    for i in range(9): a = i * 2.4; r = .22 + i * .1; c.boule((C(a) * r, S(a) * r, -.005), (.13, .13, .025), '#ffe3f2', sub=2)
    for i in range(14): a = i * .449; c.tube([(C(a) * .25, S(a) * .25, -.27), (C(a) * 1.15, S(a) * 1.15, -.22)], [(.012, .05), (.012, .02)], '#ffc9e4', n=4, sub=1)
    f = P('ferme', 0, 0, -.5); f.tour((0, 0, -.62), [(.14, 0), (.4, .1), (.46, .34), (.34, .66), (.14, .88), (.02, .92)], '#8a5fb8', bas='#4f3a86', n=22)
    for x in (-1, 1): f.tube([(x * .16 - .08, -.4, -.24), (x * .16, -.44, -.28), (x * .16 + .08, -.4, -.24)], [.017] * 3, '#2a1622', n=5)
    for i in range(5): a = i * 2.1; f.boule((C(a) * .33, S(a) * .33, -.02 + .06 * i * .5), .06, '#c9a5ea', sub=2)
    return [b, c, f]
@modele
def grandlampe(): # Grand Champilampe endormi, 9 m de haut
    b = P('pied'); b.tube([(.1, 0, -1.6), (.35, .1, 1.4), (-.15, .05, 3.8), (0, 0, 6.0)], [1.25, .95, .85, .9], '#ffeed2', bas='#c9a5c8', n=22, bruit=.05, freq=1.2, haut=(0, 1, 0)); b.tour((0, 0, 4.7), [(.7, .25), (1.7, -.15), (1.55, .1), (.72, .5)], '#fff6e4', bas='#e8c9d8', n=28, bruit=.06)
    for x in (-1, 1): b.boule((x * .52 + .08, -.8, 2.45), (.15, .07, .11), '#ff9ab0', sub=2)
    for i in range(6): a = i * 1.047 + .4; h = .5 + .35 * (i % 3); b.tube([(C(a) * 1.45, S(a) * 1.45, -.4), (C(a) * 1.55, S(a) * 1.55, h)], [.13, .1], '#ffeed2', n=8, sub=2)
    c = P('chapeau', 0, 0, 5.6); c.tour((0, 0, 5.5), [(.7, .35), (3.2, -.5), (3.9, -.25), (3.95, .25), (3.4, 1.35), (2.1, 2.45), (.7, 2.95), (.05, 3.0)], '#ffffff', bas='#a89ad0', n=48, bruit=.07, freq=.9)
    for i in range(6): a = i * 1.047 + .4; h = .5 + .35 * (i % 3); c.tour((C(a) * 1.55, S(a) * 1.55, h), [(.1, -.02), (.42, -.06), (.44, .04), (.26, .22), (.02, .28)], '#ffffff', bas='#a89ad0', n=16)
    d = P('points', 0, 0, 5.6)
    for i in range(22):
        a = i * 2.4; r = .5 + i * .135; z = 8.5 - (r / 3.9) ** 2 * 2.5; d.boule((C(a) * r, S(a) * r, z), (.3 - i * .006, .3 - i * .006, .12), '#fffbd8', sub=2)
    for i in range(18): a = i * .349; d.tube([(C(a) * .95, S(a) * .95, 5.6), (C(a) * 3.0, S(a) * 3.0, 5.12)], [(.02, .09), (.02, .05)], '#fffbd8', n=4, sub=1)
    z, e = P('dort'), P('eveil')
    for x in (-1, 1): z.tube([(x * .3 + .08 - .15, -.9, 2.78), (x * .3 + .08, -.95, 2.7), (x * .3 + .08 + .15, -.9, 2.78)], [.045] * 3, '#3a1a3c', n=6)
    z.tube([(.0, -.92, 2.38), (.08, -.94, 2.36), (.16, -.92, 2.38)], [.035] * 3, '#3a1a3c', n=6)
    e.yeux(-.93, 2.8, .32, .15, blanc=True, x0=.08); e.boule((.08, -.92, 2.34), (.21, .06, .11), '#7c2230', sub=3); e.boule((.08, -.965, 2.29), (.12, .04, .055), '#ff7f9a', sub=2)
    return [b, c, d, z, e]
@modele
def saule(): # arbre pleureur du marais
    b = P('arbre'); b.tube([(.3, 0, -.6), (.1, .1, .8), (-.35, 0, 1.9), (.05, -.1, 3.1), (.2, 0, 3.7)], [.44, .3, .25, .2, .15], '#7a5296', bas='#3f2a62', n=11, bruit=.05, freq=3, haut=(0, 1, 0))
    for i in range(5): a = i * 1.257 + .2; b.tube([(C(a) * .2 + .2, S(a) * .2, .2), (C(a) * .9 + .2, S(a) * .9, -.4)], [.16, .06], '#5a3d7c', n=6, sub=2)
    r = random.Random(8)
    for x, y, z, s, c in ((.1, 0, 4.2, 1.35, '#2fb3a4'), (1.1, .2, 3.75, .85, '#4fd1a5'), (-1.0, .3, 3.8, .9, '#1f8f98'), (.1, -1.05, 3.7, .8, '#4fd1a5'), (.2, 1.1, 3.8, .85, '#1f8f98')): b.boule((x, y, z), (s, s, s * .62), c, bas='#135a78', sub=3, bruit=.14, freq=2.4)
    for i in range(20): # lianes qui pendent
        a = i * .314 + r.uniform(-.1, .1); d = r.uniform(1.25, 1.75); l = r.uniform(1.1, 2.3); b.tube([(C(a) * d, S(a) * d, 3.75), (C(a) * (d + .12), S(a) * (d + .12), 3.75 - l * .5), (C(a) * d, S(a) * d, 3.75 - l)], [(.09, .05), (.075, .04), (.015, .01)], r.choice(['#4fd1a5', '#2fb3a4', '#1f8f98']), n=5, sub=2)
        if i % 4 == 0: b.boule((C(a) * d, S(a) * d, 3.7 - l), .085, '#fff07a', sub=2)
    return [b]
@modele
def paletuvier(): # il marche sur ses racines
    b = P('arbre'); b.tube([(0, 0, 1.2), (.1, 0, 2.2), (-.05, .05, 3.2)], [.32, .24, .2], '#a5607a', bas='#5c2f5c', n=10, bruit=.04, haut=(0, 1, 0))
    for i in range(8): a = i * .785 + (i % 2) * .2; d = 1.35 + .3 * (i % 3); b.tube([(C(a) * .1, S(a) * .1, 1.55), (C(a) * d * .62, S(a) * d * .62, 1.05), (C(a) * d, S(a) * d, -.5), (C(a) * d * 1.03, S(a) * d * 1.03, -1.6)], [.15, .11, .085, .07], '#a5607a', bas='#5c2f5c', n=7, sub=3)
    for x, y, z, s, c in ((0, 0, 3.75, 1.3, '#ff8fb0'), (.95, -.2, 3.4, .8, '#ffb48a'), (-.95, .1, 3.35, .85, '#e0609a'), (0, .95, 3.4, .75, '#ffb48a'), (.05, -.95, 3.45, .75, '#e0609a')): b.boule((x, y, z), (s, s, s * .55), c, bas='#8a3f8c', sub=3, bruit=.13, freq=2.6)
    return [b]
@modele
def roseau():
    b = P('roseau'); r = random.Random(12)
    for i in range(9): a = i * .698; h = r.uniform(1.6, 2.5); d = r.uniform(.05, .3); b.tube([(C(a) * d, S(a) * d, -.1), (C(a) * (d + .06), S(a) * (d + .06), h * .6), (C(a) * (d + .34), S(a) * (d + .34), h)], [(.055, .02), (.045, .015), (.006, .005)], '#59d6a0', bas='#1a6a80', n=4, sub=2)
    for i in range(3): a = i * 2.1 + .5; h = 2.0 + .3 * i; b.tube([(C(a) * .14, S(a) * .14, 0), (C(a) * .2, S(a) * .2, h)], [.02, .018], '#59d6a0', bas='#1a6a80', n=5, sub=1); b.tube([(C(a) * .2, S(a) * .2, h), (C(a) * .21, S(a) * .21, h + .42)], [.075, .07], '#c96a3c', n=8, sub=1); b.tube([(C(a) * .21, S(a) * .21, h + .42), (C(a) * .22, S(a) * .22, h + .66)], [.014, .006], '#ffe0a0', n=4, sub=1)
    return [b]
@modele
def lotus():
    b = P('lotus'); b.tour((0, 0, 0), [(.55, 0), (.74, .05), (.66, .08), (.02, .05)], '#2fb3a4', n=20, bas='#135a78')
    for t, (l, h, c) in enumerate(((.42, .26, '#ff7fbd'), (.3, .42, '#ffb4dc'))):
        for i in range(8): a = i * .785 + t * .39; b.tube([(C(a) * .06, S(a) * .06, .08), (C(a) * l * .8, S(a) * l * .8, h * .55), (C(a) * l, S(a) * l, h)], [(.05, .025), (.11, .02), (.01, .01)], c, n=6, sub=2)
    b.boule((0, 0, .17), .09, '#ffe45e', sub=2); return [b]
@modele
def lueurs(): # bouquet de petits champignons qui brillent
    b = P('lueurs')
    for x, y, s, c in ((0, 0, 1, '#5ff0dc'), (.34, .12, .65, '#ff9ae0'), (-.28, .2, .75, '#5ff0dc'), (.1, -.3, .5, '#fff07a')): b.tube([(x * .8, y * .8, -.05), (x, y, .36 * s)], [.05 * s, .04 * s], '#fff3dc', n=6, sub=2); b.tour((x, y, .32 * s), [(.04 * s, .03 * s), (.2 * s, 0), (.23 * s, .05 * s), (.14 * s, .17 * s), (.02 * s, .22 * s)], c, n=12)
    return [b]
@modele
def pilotis(): # hutte sur pilotis, au toit de roseaux
    b = P('hutte')
    for i in range(7): a = i * .898 + .2; b.tube([(C(a) * 1.75, S(a) * 1.75, -2.6), (C(a) * 1.6, S(a) * 1.6, .5)], [.12, .11], '#8a4a5c', bas='#3f2a52', n=8, sub=1)
    b.tour((0, 0, .38), [(2.1, 0), (2.2, .08), (2.15, .2), (.02, .21)], '#c98a5a', n=26, bas='#8a4a3c'); b.tour((0, 0, .55), [(1.5, 0), (1.62, .5), (1.55, 1.3), (1.4, 1.7), (.05, 1.75)], '#f0c08a', n=28, taches='#c9764a', tf=2.2, seuil=.22, bas='#c98a5a')
    for z in (.85, 1.35, 1.8): b.tube([(C(q * .4488) * 1.63, S(q * .4488) * 1.63, z) for q in range(15)], [.045] * 15, '#2fb3a4', n=6, sub=1)
    b.tour((0, 0, 2.05), [(2.25, -.12), (2.35, -.02), (1.6, .75), (.8, 1.55), (.14, 2.3), (.02, 2.35)], '#e8a94c', n=30, bas='#9a5a34', bruit=.07, freq=3)
    for i in range(24): a = i * .2618; b.tube([(C(a) * 1.9, S(a) * 1.9, 2.4), (C(a) * 2.42, S(a) * 2.42, 1.78 + .1 * (i % 2))], [(.12, .05), (.03, .02)], ['#f0c66a', '#c98a3c'][i % 2], n=5, sub=1)
    b.boule((0, -1.52, 1.25), (.55, .22, .72), '#3b1c33', sub=3)
    b.tube([(-.6, -1.62, .6), (-.55, -1.6, 1.4), (0, -1.55, 2.0), (.55, -1.6, 1.4), (.6, -1.62, .6)], [.09] * 5, '#fff0cf', n=7)
    for x in (-1, 1): b.tube([(x * .35, -2.1, .52), (x * .35, -2.7, -.55)], [.06, .06], '#8a4a5c', n=6, sub=1)
    for i in range(3): b.tube([(-.42, -2.22 - i * .2, .3 - i * .36), (.42, -2.22 - i * .2, .3 - i * .36)], [.055, .055], '#c98a5a', n=6, sub=1)
    f = P('flamme'); f.boule((1.2, -1.75, 1.55), (.16, .16, .2), '#8ffbe8', sub=2); return [b, f]
@modele
def ponton(): # dessus a z = 0, long de 4 m
    b = P('ponton'); r = random.Random(3)
    for i in range(9): b.bloc((r.uniform(-.04, .04), -1.78 + i * .445, -.09), (1.8 + r.uniform(-.1, .1), .4, .15), ['#d9965a', '#c07f4c', '#e6aa6c'][i % 3], biseau=.05, bas='#8a4a3c', rot=(0, r.uniform(-.02, .02), r.uniform(-.04, .04)))
    for x in (-1, 1):
        b.tube([(x * .72, -2.0, -.24), (x * .72, 2.0, -.24)], [.08, .08], '#8a4a5c', n=6, sub=1)
        for y in (-1.7, 1.7): b.tube([(x * .92, y, -3.0), (x * .9, y, .55)], [.11, .1], '#8a4a5c', bas='#3f2a52', n=8, sub=1); b.boule((x * .9, y, .6), (.13, .13, .08), '#fff0cf', sub=2)
    return [b]
@modele
def lanterne():
    b = P('poteau'); b.tube([(0, 0, -.6), (.06, 0, 1.4), (-.02, 0, 2.4), (.35, 0, 2.75), (.62, 0, 2.6)], [.1, .075, .065, .05, .035], '#8a4a5c', bas='#4a2c5a', n=8, haut=(0, 1, 0)); b.tube([(.62, 0, 2.6), (.62, 0, 2.3)], [.014, .014], '#fff0cf', n=4, sub=1)
    f = P('flamme', .62, 0, 2.3); f.tour((.62, 0, 1.95), [(.05, .02), (.24, -.02), (.27, .05), (.18, .2), (.02, .28)], '#7ff5e4', n=18); f.boule((.62, 0, 1.92), .09, '#fffbd0', sub=2); return [b, f]
@modele
def souche():
    b = P('souche'); b.tour((0, 0, -.3), [(1.1, 0), (.9, .35), (.78, .8), (.86, 1.15), (.66, 1.12), (.5, .8), (.02, .75)], '#7a5296', n=22, bruit=.14, freq=2, bas='#3f2a62')
    for i in range(6): a = i * 1.047; b.tube([(C(a) * .7, S(a) * .7, .3), (C(a) * 1.25, S(a) * 1.25, .05), (C(a) * 1.75, S(a) * 1.75, -.3)], [.22, .14, .05], '#6a4688', n=7, sub=2)
    for i in range(4): a = i * 1.3 + .2; b.tour((C(a) * .84, S(a) * .84, .45 + .14 * i), [(.03, 0), (.24, .01), (.2, .08), (.02, .12)], '#5ff0dc', n=12)
    b.boule((.4, .3, .84), (.4, .35, .08), '#7ee04a', sub=2, bruit=.05); return [b]
@modele
def gueule(): # tete de salamandre en pierre : l'entree du ventre du marais
    b = P('pierre'); b.boule((0, 1.5, 4.9), (4.3, 3.0, 1.75), '#9a86b8', bas='#54407c', sub=5, bruit=.2, freq=1.2); b.boule((0, -.5, 5.1), (2.9, 1.6, 1.05), '#a894c4', bas='#6a5490', sub=4, bruit=.1, freq=1.5)
    for x in (-1, 1):
        b.boule((x * 2.3, .1, 6.1), (.85, .8, .8), '#a894c4', sub=4, bruit=.06); b.boule((x * 2.4, -.5, 6.2), (.5, .32, .5), '#ffcf4a', sub=3); b.boule((x * 2.4, -.78, 6.2), (.14, .1, .36), '#2a1622', sub=2); b.boule((x * .6, -1.95, 5.5), (.13, .1, .1), '#3a2555', sub=2)
        b.tube([(x * 3.1, .4, 4.3), (x * 3.5, -.2, 2.2), (x * 3.3, -.4, -.6)], [.75, .6, .75], '#9a86b8', bas='#54407c', n=12, bruit=.08, freq=1.5)
        for i in range(3): b.tube([(x * 3.6, 1.0 + i * .3, 5.2 + i * .5), (x * (5.0 + i * .2), 1.2 + i * .5, 5.6 + i * .85), (x * (5.7 - i * .3), 1.3 + i * .6, 6.6 + i * .8)], [.42, .3, .05], '#ff8ab0', bas='#b0508c', n=9)
        for i in range(3): b.tube([(x * (.5 + i * .75), -1.55 + i * .22, 4.25), (x * (.5 + i * .75), -1.6 + i * .22, 3.75)], [.16, .02], '#fff0cf', n=7, sub=1)
    for i in range(7): a = i * .9; b.boule((C(a) * 2.2, 1.6 + S(a) * 1.4, 6.35 - .1 * i), (.4, .36, .16), '#4fd1b0', sub=2, bruit=.08)
    return [b]
@modele
def salamandre(): # la Grande Salamandre
    A, B, T, Q = '#25b8a8', '#c9ffe0', '#ffd23f', '#ff5d8f'
    c = P('corps', 0, 0, .8); c.boule((0, .2, .85), (.95, 1.75, .72), A, bas=B, sub=5, taches=T, tf=1.5, seuil=.3)
    for i in range(7): c.boule((0, -1.0 + i * .42, 1.56 - abs(i - 2.5) * .06), (.09, .2, .2), Q, sub=2)
    t = P('tete', 0, -1.35, .95); t.boule((0, -2.1, 1.0), (.95, .85, .58), A, bas=B, sub=5, taches=T, tf=1.8, seuil=.24); t.yeux(-2.72, 1.25, .5, .15, blanc=True)
    t.tube([(-.6, -2.72, .92), (-.25, -2.95, .8), (.25, -2.95, .8), (.6, -2.72, .92)], [.03] * 4, '#0b4a55', n=6)
    for x in (-1, 1):
        t.boule((x * .55, -2.68, .98), (.15, .07, .1), '#ff9ab0', sub=2); t.boule((x * .13, -2.95, 1.05), .03, '#0b4a55', sub=1)
        for i in range(3): t.tube([(x * .8, -1.85 + i * .22, 1.1 + i * .14), (x * 1.4, -1.75 + i * .3, 1.3 + i * .32), (x * (1.75 - i * .15), -1.6 + i * .4, 1.75 + i * .4)], [.13, .1, .02], Q, n=8); [t.tube([(x * (1.05 + q * .2), -1.8 + i * .26, 1.2 + i * .2 + q * .14), (x * (1.15 + q * .2), -1.8 + i * .26, .98 + i * .2 + q * .14)], [.05, .01], '#ff9ac0', n=5, sub=1) for q in range(3)]
    q1 = P('queueA', 0, 1.6, .75); q1.tube([(0, 1.4, .8), (0, 2.3, .72), (0, 3.1, .66)], [(.62, .55), (.42, .46), (.28, .4)], A, bas=B, n=16, taches=T, tf=1.8, seuil=.24)
    q2 = P('queueB', 0, 3.0, .66); q2.tube([(0, 3.0, .66), (0, 3.9, .7), (0, 4.8, .8)], [(.28, .42), (.16, .4), (.03, .06)], A, bas=B, n=14, taches=T, tf=1.8, seuil=.24)
    for q, y0, y1, z in ((q1, 1.6, 3.0, 1.22), (q2, 3.1, 4.5, 1.12)): q.tube([(0, y0, z - .06), (0, (y0 + y1) / 2, z + .06), (0, y1, z - .04)], [(.05, .16), (.05, .22), (.04, .16)], Q, n=7)
    L = [c, t, q1, q2]
    for n, x, y in (('AG', .8, -.75), ('AD', -.8, -.75), ('RG', .8, 1.15), ('RD', -.8, 1.15)):
        j = P('jambe' + n, x * .9, y, .6); j.tube([(x * .85, y, .65), (x * 1.55, y - .05, .5), (x * 1.75, y - .3, .1)], [.26, .19, .15], A, n=10)
        for k in range(4): b = -.9 + k * .6; j.tube([(x * 1.75, y - .35, .09), (x * 1.75 + S(b) * .38, y - .35 - C(b) * .38, .07)], [.08, .085], T, n=7, sub=1)
        L.append(j)
    return L
@modele
def grimouche(): # moustique gribouille ; il a peur de la lumiere
    c = P('corps'); r = random.Random(6); c.boule((0, 0, 0), .17, '#241a38', sub=3, bruit=.07, freq=7)
    for i in range(7): a, b, d = r.uniform(0, 6.28), r.uniform(-1, 1), r.uniform(.19, .25); m = Euler((b, a, r.uniform(0, 3))).to_matrix(); c.tube([m @ V((C(q) * d, S(q) * d, r.uniform(-.03, .03))) for q in [z * .75 for z in range(8)]], [.018] * 8, r.choice(['#3b2a63', '#241a38', '#5a3f9c']), n=5, sub=2)
    c.tube([(0, .12, -.05), (.03, .36, -.16), (0, .58, -.34)], [.1, .07, .012], '#3b2a63', n=7); c.tube([(0, -.2, -.04), (0, -.44, -.14), (0, -.6, -.24)], [.035, .02, .006], '#ff2f6d', n=6)
    for x in (-1, 1): c.boule((x * .1, -.2, .09), (.09, .06, .1), '#fdfbff', sub=2); c.boule((x * .09, -.255, .08), (.035, .018, .045), '#ff2f6d', sub=1); c.tube([(x * .1, .0, -.14), (x * .24, -.05, -.24), (x * .22, -.1, -.46)], [.016, .013, .008], '#241a38', n=5, sub=2)
    L = [c]
    for n, x in (('G', 1), ('D', -1)): a = P('aile' + n, x * .1, 0, .1); a.tube([(x * .08, .04, .12), (x * .34, .02, .4), (x * .58, .16, .42)], [(.05, .012), (.13, .012), (.06, .01)], '#b9a5f0', n=7, sub=2); L.append(a)
    return L

# ---------------------------------------------------------------- terre 3 : la Foret des Arbres-Dragons
BOIS, BOISB, SEVE = '#e8955c', '#8f3f4a', '#ff4438'
def prisme(s, pts, z0, z1, col, **k): # polygone plat epais
    A = [s.bm.verts.new((x, y, z0)) for x, y in pts]; B = [s.bm.verts.new((x, y, z1)) for x, y in pts]; n = len(pts)
    s.bm.faces.new(B); s.bm.faces.new(A[::-1])
    for i in range(n): s.bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i]))
    return s.fin(A + B, col, **k)
def lisse(prof, k=3): # profil adouci : des anneaux entre les anneaux
    R = []
    for i in range(len(prof) - 1):
        for j in range(k): t = j / k; t2 = t * t * (3 - 2 * t); R.append((prof[i][0] + (prof[i + 1][0] - prof[i][0]) * t2, prof[i][1] + (prof[i + 1][1] - prof[i][1]) * t))
    return R + [prof[-1]]
def tronc(b, r, h, n=30, graine=2, tourne=0.0):
    q = random.Random(graine); b.tour((0, 0, -1.6), lisse([(r * 1.75, 0), (r * 1.4, 1.4), (r * 1.12, 3.0), (r, 5.2), (r * .96, h * .55), (r * .98, h * .8), (r * 1.1, h + 1.6)], 4), BOIS, bas=BOISB, n=n, bruit=r * .10, freq=.9 / r * 1.7)
    for i in range(8): # racines
        a = i * .7854 + q.uniform(-.16, .16) + tourne; l = r * q.uniform(1.9, 2.5); b.tube([(C(a) * r * .8, S(a) * r * .8, r * .95), (C(a) * r * 1.35, S(a) * r * 1.35, r * .32), (C(a + .15) * l, S(a + .15) * l, -.35)], [r * .30, r * .24, r * .10], BOIS, bas=BOISB, n=9)
    for i in range(int(h / 1.15)): # cicatrices des vieilles feuilles
        z = 2.6 + i * 1.15; a0 = q.uniform(0, 6.28); w = q.uniform(1.6, 3.6); b.tube([(C(a0 + w * t / 7) * r * 1.03, S(a0 + w * t / 7) * r * 1.03, z + .12 * S(t * 1.1)) for t in range(8)], [r * .02] + [r * .045] * 6 + [r * .02], '#ffc58a', n=5, sub=2)
    for i in range(5): # seve rouge
        a = i * 1.257 + q.uniform(-.3, .3); z = h * q.uniform(.45, .8); l = h * q.uniform(.12, .25); b.tube([(C(a) * r * 1.02, S(a) * r * 1.02, z), (C(a + .05) * r * 1.05, S(a + .05) * r * 1.05, z - l * .5), (C(a) * r * 1.05, S(a) * r * 1.05, z - l)], [r * .03, r * .05, r * .09], SEVE, n=7, sub=3)
def houppe(b, x, y, z, r, q, c='#3fc46a', bas='#0f7466', pointes='#b6ee56'): # touffe de feuilles en epee
    b.boule((x, y, z), (r, r, r * .46), c, bas=bas, sub=3, bruit=r * .09, freq=2.6 / r); m = 13
    for i in range(m): a = i * 6.283 / m + q.uniform(-.1, .1); k = q.uniform(1.12, 1.32); b.tube([(x + C(a) * r * .72, y + S(a) * r * .72, z + r * .12), (x + C(a) * r * 1.02, y + S(a) * r * 1.02, z + r * .22), (x + C(a) * r * k, y + S(a) * r * k, z + r * .12)], [(r * .13, r * .05), (r * .10, r * .035), (r * .01, r * .01)], pointes, n=5, sub=1)
    for i in range(7): a = i * .9 + q.uniform(0, .4); d = r * q.uniform(.2, .55); b.tube([(x + C(a) * d * .6, y + S(a) * d * .6, z + r * .38), (x + C(a) * d * 1.4, y + S(a) * d * 1.4, z + r * .68)], [(r * .11, r * .04), (r * .01, r * .01)], pointes, n=5, sub=1)
def ramure(b, h, R, q, r0, n=9, t=2.0):
    for i in range(n):
        a = i * 6.283 / n + q.uniform(-.12, .12); d = R * q.uniform(.86, 1.0); z = h + R * q.uniform(.42, .55); x, y = C(a), S(a)
        b.tube([(x * r0 * .5, y * r0 * .5, h - r0 * .6), (x * d * .42, y * d * .42, h + (z - h) * .5), (x * d * .9, y * d * .9, z)], [r0 * .42, r0 * .26, r0 * .15], BOIS, bas=BOISB, n=8, sub=3); houppe(b, x * d, y * d, z + t * .22, t * q.uniform(.92, 1.1), q)
        if i % 2 == 0: b.boule((x * d * .82, y * d * .82, z - t * .3), t * .17, '#ff6a3a', sub=2); b.boule((x * d * .82 + t * .22, y * d * .82, z - t * .36), t * .13, '#ffb52e', sub=2)
    for i in range(5): a = i * 1.257 + .4; d = R * .46; houppe(b, C(a) * d, S(a) * d, h + R * .62 + q.uniform(-.2, .3), t * 1.05, q, c='#57d66a')
    houppe(b, 0, 0, h + R * .74, t * 1.1, q, c='#7ee05a', pointes='#ffe45e')
@modele
def geant(): # arbre-dragon geant : tronc de 2 m de rayon, 15 m avant les branches
    t = P('tronc'); tronc(t, 2.0, 15.0); b = P('arbre'); q = random.Random(4); ramure(b, 15.0, 7.0, q, 2.2, 9, 2.7); return [t, b]
@modele
def arbremere(): # la plus vieille de la foret ; la porte est a ses pieds, son visage au-dessus
    t = P('tronc'); tronc(t, 6.0, 24.0, n=44, graine=5, tourne=.3927); b = P('arbre'); q = random.Random(9); ramure(b, 24.0, 15.0, q, 6.4, 11, 5.4)
    f = P('visage'); Y = -6.2
    f.boule((0, Y - .1, 8.3), (.85, .75, 1.05), '#ffb27a', bas='#d9775a', sub=4)
    for x in (-1, 1): f.tube([(x * 3.4, Y + 1.15, 11.1), (x * 2.2, Y + .1, 11.7), (x * .9, Y - .05, 11.1)], [.12, .36, .16], '#5fd06a', bas='#1c8a6a', n=9); f.boule((x * 3.1, Y + .65, 8.0), (.75, .35, .5), '#ff8f7a', sub=3)
    z, e = P('dort'), P('eveil')
    for x in (-1, 1):
        z.tube([(x * 2.1 - .85, Y + .10, 9.95), (x * 2.1, Y - .22, 9.45), (x * 2.1 + .85, Y + .10, 9.95)], [.13, .16, .13], '#4a1a34', n=8)
        e.boule((x * 2.1, Y + .25, 9.8), (.95, .5, 1.05), '#fff6dc', sub=4); e.boule((x * 2.0, Y - .18, 9.75), (.5, .2, .66), '#2fae7a', sub=3); e.boule((x * 2.0, Y - .32, 9.75), (.28, .12, .42), '#2a1622', sub=3); e.boule((x * 2.0 + .16, Y - .44, 10.0), .11, '#ffffff', sub=2)
    z.tube([(-.6, Y - .2, 6.75), (0, Y - .35, 6.6), (.6, Y - .2, 6.75)], [.09] * 3, '#4a1a34', n=7); e.tube([(-1.3, Y + .0, 7.1), (0, Y - .35, 6.5), (1.3, Y + .0, 7.1)], [.10, .15, .10], '#4a1a34', n=8)
    return [t, b, f, z, e]
@modele
def polypore(): # marche : champignon plat accroche au tronc ; le dessus est a z = 0
    b = P('marche'); b.tour((0, 0, 0), [(.2, -.62), (.75, -.4), (1.12, -.16), (1.16, -.04), (1.08, 0), (.02, .01)], '#ffe2b0', bas='#e0603a', n=26, bruit=.03)
    for r, c in ((.92, '#ff8a4a'), (.58, '#ffc46a')): b.tube([(C(q * .5236) * r, S(q * .5236) * r, .0) for q in range(13)], [(.09, .02)] * 13, c, n=5, sub=2)
    return [b]
@modele
def terrasse(): # plancher en demi-lune autour d'un geant ; centre = l'axe du tronc, ouvert vers -Y, dessus a z = 0
    b = P('sol'); q = random.Random(6); n = 27; A = 3.6; R0, R1 = 1.7, 5.6
    for i in range(n):
        a0 = -A / 2 + A * i / n - 1.5708 + .008; a1 = -A / 2 + A * (i + 1) / n - 1.5708 - .008; r = R1 + q.uniform(-.14, .14)
        prisme(b, [(C(a0) * R0, S(a0) * R0), (C(a0) * r, S(a0) * r), (C(a1) * r, S(a1) * r), (C(a1) * R0, S(a1) * R0)], -.22, q.uniform(-.015, .015), ['#e8a862', '#d18c4e', '#f0b974'][i % 3], bas='#8a4a3c')
    d = P('deco')
    for r in (3.0, 5.0): d.tube([(C(a) * r, S(a) * r, -.34) for a in [-A / 2 - 1.5708 + A * k / 14 for k in range(15)]], [.15] * 15, '#a5583a', n=7, sub=2)
    for i in range(7): a = -A / 2 - 1.5708 + A * (i + .5) / 7; d.tube([(C(a) * 1.7, S(a) * 1.7, -2.9), (C(a) * 3.4, S(a) * 3.4, -1.5), (C(a) * 5.0, S(a) * 5.0, -.4)], [.22, .17, .13], '#a5583a', bas='#6e2f3e', n=8, sub=2)
    for i in range(10): a = -A / 2 - 1.5708 + A * (i + .5) / 10; d.boule((C(a) * 5.68, S(a) * 5.68, -.12), (.17, .17, .17), ['#ff6a3a', '#ffd23f', '#3fc46a'][i % 3], sub=2); d.tube([(C(a) * 5.68, S(a) * 5.68, -.2), (C(a + .03) * 5.75, S(a + .03) * 5.75, -.9 - .5 * (i % 3))], [.06, .015], '#3fc46a', n=5, sub=1)
    return [b, d]
@modele
def maille(): # 50 cm de pont : une planche, deux lianes, deux cordelettes ; dessus a z = 0
    b = P('maille'); b.bloc((0, 0, -.07), (1.5, .43, .13), '#f0b56c', biseau=.05, bas='#a5603c')
    for x in (-1, 1): b.tube([(x * .74, -.26, -.05), (x * .74, .26, -.05)], [.075, .075], '#3fae5a', n=7, sub=1); b.tube([(x * .84, -.26, .62), (x * .84, .26, .62)], [.055, .055], '#4fd06a', n=7, sub=1); b.tube([(x * .74, 0, -.05), (x * .86, 0, .3), (x * .84, 0, .62)], [.028, .024, .028], '#8ae06a', n=5, sub=1)
    b.tube([(-.86, 0, .6), (-1.02, .05, .46)], [(.09, .02), (.01, .01)], '#c9f06a', n=5, sub=1); return [b]
@modele
def lianepont(): # modele a toucher et icone : un petit pont enroule
    b = P('pont')
    for i in range(6):
        y = -1.25 + i * .5; z = .30 - .16 * (1 - (y / 1.25) ** 2); b.bloc((0, y, z), (1.3, .40, .12), ['#f0b56c', '#d99350'][i % 2], biseau=.05, bas='#a5603c')
    for x in (-1, 1):
        for y in (-1.5, 1.5): b.tube([(x * .72, y, -.25), (x * .76, y, 1.0)], [.11, .09], '#b5653f', bas='#7a3a3c', n=8, sub=1); b.boule((x * .76, y, 1.05), .13, '#ff6a3a', sub=2)
        b.tube([(x * .76, -1.5, .92), (x * .74, 0, .62), (x * .76, 1.5, .92)], [.055] * 3, '#4fd06a', n=7); b.tube([(x * .68, -1.5, .32), (x * .66, 0, .12), (x * .68, 1.5, .32)], [.07] * 3, '#3fae5a', n=7)
        for y in (-.9, -.3, .3, .9): b.tube([(x * .67, y, .2), (x * .74, y, .68)], [.025, .025], '#8ae06a', n=5, sub=1)
    for i in range(5): b.tube([(.74, -1.0 + i * .5, .66), (.95, -.95 + i * .5, .5)], [(.10, .02), (.01, .01)], '#c9f06a', n=5, sub=1)
    return [b]
@modele
def scarabee(): # il porte Ougo et grimpe aux ecorces ; dos a z = 0.86
    A, B, O = '#6a55e8', '#2f2a8f', '#ffc93c'
    c = P('corps', 0, 0, .45); c.boule((0, .16, .5), (.66, .82, .40), A, bas=B, sub=5); c.boule((0, -.58, .5), (.48, .34, .32), '#8a78ff', bas=B, sub=4)
    c.tube([(0, -.35, .83), (0, .2, .915), (0, .9, .62)], [.022] * 3, '#231a5c', n=6)
    for x in (-1, 1):
        for y, r in ((-.12, .13), (.24, .15), (.58, .11)): c.boule((x * .34, y, .80 - abs(y - .15) * .16), (r, r, .07), O, sub=2)
    c.tour((0, .14, .80), [(.02, -.02), (.46, .0), (.50, .05), (.44, .07), (.02, .07)], '#5fd06a', n=20)   # la selle
    t = P('tete', 0, -.8, .5); t.boule((0, -.98, .48), (.32, .27, .26), '#8a78ff', bas=B, sub=4); t.yeux(-1.17, .56, .16, .085, blanc=True); t.boule((0, -1.23, .42), (.07, .05, .05), '#ff8fa0', sub=2)
    t.tube([(0, -1.05, .66), (0, -1.32, .98), (0, -1.30, 1.38), (0, -1.06, 1.62)], [.13, .10, .075, .03], O, bas='#e8813a', n=10)
    for x in (-1, 1): t.tube([(0, -1.28, 1.3), (x * .2, -1.22, 1.52), (x * .3, -1.12, 1.58)], [.06, .045, .015], O, n=7); t.tube([(x * .2, -1.05, .66), (x * .42, -1.25, .86), (x * .55, -1.22, .98)], [.022, .018, .02], B, n=5); t.boule((x * .55, -1.22, 1.0), .05, '#ff6a8a', sub=2)
    L = [c, t]
    for i, y in enumerate((-.42, .14, .66)):
        for n, x in (('G', 1), ('D', -1)): j = P('jambe%s%d' % (n, i), x * .5, y, .42); j.tube([(x * .48, y, .42), (x * .86, y - .04 + .06 * (i - 1), .52), (x * 1.02, y - .06 + .12 * (i - 1), .04)], [.10, .085, .06], '#3a3298', n=8); j.boule((x * 1.03, y - .1 + .12 * (i - 1), .04), (.09, .12, .05), O, sub=2); L.append(j)
    return L
@modele
def graine(): # bouton qui pousse d'un coup quand on monte dessus. feuille : le plateau, son dessus a z = 0.36
    b = P('bulbe'); b.boule((0, 0, .16), (.52, .52, .30), '#ff9a4a', bas='#c94a4a', sub=4, bruit=.03)
    for x in (-1, 1): b.tube([(x * .17 - .07, -.475, .19), (x * .17, -.50, .165), (x * .17 + .07, -.475, .19)], [.016] * 3, '#4a1a34', n=5); b.boule((x * .32, -.42, .11), (.07, .03, .04), '#ff7a6a', sub=1)
    b.tube([(-.05, -.505, .10), (0, -.515, .085), (.05, -.505, .10)], [.013] * 3, '#4a1a34', n=5)
    for i in range(5): a = i * 1.257 + .5; b.tube([(C(a) * .35, S(a) * .35, .04), (C(a) * .8, S(a) * .8, -.12)], [.09, .02], '#c94a4a', n=6, sub=1)
    t = P('tige'); t.tour((0, 0, 0), [(.30, 0), (.20, .12), (.17, .5), (.20, .9), (.28, 1.0)], '#7ee05a', bas='#2fa86a', n=14)
    f = P('feuille', 0, 0, .36); f.tour((0, 0, 0), [(.15, .12), (.8, .22), (1.08, .30), (1.12, .345), (1.02, .36), (.02, .36)], '#a5ee5a', bas='#2fa86a', n=34)
    for i in range(9): a = i * .698; f.tube([(C(a) * .95, S(a) * .95, .30), (C(a) * 1.28, S(a) * 1.28, .36), (C(a) * 1.44, S(a) * 1.44, .50)], [(.26, .035), (.2, .03), (.02, .01)], ['#ffd23f', '#a5ee5a', '#ff8a5a'][i % 3], n=7, sub=2); f.tube([(C(a) * .12, S(a) * .12, .365), (C(a) * .92, S(a) * .92, .365)], [(.03, .01), (.012, .008)], '#e4ffb0', n=4, sub=1)
    L = [b, t, f]
    for i, a in enumerate((.6, 2.8, 4.6)): p = P('pousse%d' % i); p.tube([(C(a) * .12, S(a) * .12, 0), (C(a) * .55, S(a) * .55, .22), (C(a) * 1.0, S(a) * 1.0, .12)], [(.06, .04), (.24, .035), (.015, .01)], '#6fe05a', n=7, sub=3); L.append(p)
    return L
@modele
def terreau(): # terre noire et riche : la graine y devient geante
    b = P('terre'); b.tour((0, 0, -.12), [(1.75, 0), (1.55, .16), (1.2, .22), (.02, .2)], '#6a3a58', bas='#3a1c3c', n=34, bruit=.05, freq=2.5); q = random.Random(2)
    for i in range(12): a = i * .5236; b.boule((C(a) * 1.55, S(a) * 1.55, .05), (.2, .17, .13), ['#8a4a68', '#5a2c50'][i % 2], sub=2, bruit=.05)
    for i in range(3): r = .35 + i * .36; b.tube([(C(k * .5236) * r, S(k * .5236) * r, .10) for k in range(13)], [(.05, .025)] * 13, '#4a2446', n=5, sub=1)
    for i in range(8): a = i * .785 + .2; b.tube([(C(a) * 1.5, S(a) * 1.5, .1), (C(a) * 1.52, S(a) * 1.52, .36)], [.025, .02], '#8ae06a', n=5, sub=1); [b.tube([(C(a) * 1.52, S(a) * 1.52, .34), (C(a) * 1.52 + x * .16, S(a) * 1.52, .46)], [(.05, .02), (.01, .01)], '#c9f06a', n=5, sub=1) for x in (-1, 1)]
    f = P('flamme')
    for i in range(9): a = i * 2.4; r = .25 + .13 * i; f.boule((C(a) * r, S(a) * r, .115), .045, '#ffe45e', sub=1)
    return [b, f]
@modele
def grandefleur(): # Grande Fleur de seve, fermee tant qu'elle dort ; petales autour de z = 1.5
    b = P('pied'); b.tube([(.15, 0, -.6), (-.1, .05, .5), (0, 0, 1.45)], [.55, .34, .5], '#4fc46a', bas='#1c7f5a', n=16, haut=(0, 1, 0))
    for i in range(5): a = i * 1.257 + .3; b.tube([(C(a) * .3, S(a) * .3, .15), (C(a) * 1.3, S(a) * 1.3, .75), (C(a) * 2.3, S(a) * 2.3, .25)], [(.12, .06), (.5, .05), (.02, .02)], '#6fe05a', bas='#2fa86a', n=9, sub=4)
    for i in range(6): a = i * 1.047; b.tube([(C(a) * .3, S(a) * .3, 1.35), (C(a) * .85, S(a) * .85, 1.6)], [(.2, .05), (.02, .02)], '#2fa86a', n=6, sub=2)
    c = P('coeur', 0, 0, 1.5); c.boule((0, 0, 1.9), (.52, .52, .5), '#ffd23f', bas='#ff8a2c', sub=4, bruit=.05, freq=6)
    for i in range(12): a = i * .5236; c.tube([(C(a) * .3, S(a) * .3, 2.2), (C(a) * .62, S(a) * .62, 2.75)], [.03, .025], '#fff0a0', n=5, sub=1); c.boule((C(a) * .63, S(a) * .63, 2.8), .08, '#ff6a3a', sub=2)
    L = [b, c]
    for i in range(7): # petale leve ; le jeu l'ouvre
        a = i * .8976 - 1.5708; x, y = C(a), S(a); p = P('petale%d' % i, 0, 0, 1.5); p.tube([(x * .35, y * .35, 1.45), (x * .85, y * .85, 2.4), (x * .72, y * .72, 3.5), (x * .25, y * .25, 4.2)], [(.22, .06), (.62, .07), (.5, .06), (.03, .03)], '#ffffff', bas='#ffc9b0', n=11, haut=(x, y, 0), sub=5); L.append(p)
    return L
@modele
def grignote(): # chenille gribouillee : elle mange les peintures
    r = random.Random(7); L = []
    for k in range(4):
        y = -.55 + k * .46; s = P('seg%d' % k, 0, y, .34); R = [.40, .34, .30, .22][k]; s.boule((0, y, .36), R, ['#2b1f47', '#3a2a63'][k % 2], sub=3, bruit=.08, freq=6)
        for i in range(5): a, b, d = r.uniform(0, 6.28), r.uniform(-1, 1), R * r.uniform(1.02, 1.16); m = Euler((b, a, r.uniform(0, 3))).to_matrix(); s.tube([V((0, y, .36)) + m @ V((C(q) * d, S(q) * d, r.uniform(-.03, .03))) for q in [z * .75 for z in range(8)]], [.022] * 8, r.choice(['#5a3f9c', '#1c1230', '#7a4fc0']), n=5, sub=2)
        for x in (-1, 1): s.tube([(x * .2, y, .18), (x * .36, y, .02)], [.05, .035], '#1c1230', n=5, sub=1)
        if k == 0:
            for x in (-1, 1): s.boule((x * .17, y - .30, .52), (.13, .08, .15), '#fdfbff', sub=2); s.boule((x * .15, y - .37, .50), (.05, .025, .07), '#ff2f6d', sub=2); s.tube([(x * .12, y - .1, .7), (x * .2, y - .22, .95), (x * .32, y - .2, .98)], [.022, .016, .02], '#1c1230', n=5)
            s.boule((0, y - .33, .26), (.2, .09, .12), '#ff2f6d', sub=3)
            for x in (-.12, -.04, .04, .12): s.tube([(x, y - .40, .34), (x, y - .43, .24)], [.035, .005], '#fdfbff', n=5, sub=1)
        L.append(s)
    return L
def bois_de_cerf(t, x, q): # une ramure, comme un petit arbre
    B0, B1 = '#d98a5a', '#7a3a4a'; N = [(x * .22, -1.55, 3.35), (x * .75, -1.35, 4.1), (x * 1.35, -1.15, 4.75), (x * 1.75, -1.2, 5.6), (x * 1.6, -1.35, 6.4)]
    t.tube(N, [.17, .15, .13, .10, .05], B0, bas=B1, n=9, sub=4)
    for p, d, l in (((x * .75, -1.35, 4.1), (x * .1, -.9, .7), .95), ((x * 1.05, -1.25, 4.45), (x * -.35, .3, 1.1), 1.2), ((x * 1.35, -1.15, 4.75), (x * 1.0, -.2, .5), 1.1), ((x * 1.6, -1.18, 5.25), (x * -.6, -.4, .8), .95), ((x * 1.75, -1.2, 5.6), (x * .8, .35, .6), .95)):
        d = V(d).normalized(); p = V(p); m = p + d * l * .6 + V((0, 0, .06)); e = p + d * l + V((0, 0, .25)); t.tube([p, m, e], [.09, .07, .035], B0, bas=B1, n=7, sub=3)
        houppe(t, e.x, e.y, e.z + .06, q.uniform(.38, .5), q, c='#4fc46a', pointes='#c9f06a'); t.boule((e.x, e.y - .3, e.z + .16), .09, q.choice(['#ff6a3a', '#ffd23f', '#ff8ac0']), sub=2)
    houppe(t, N[-1][0], N[-1][1], N[-1][2] + .1, .5, q, c='#7ee05a', pointes='#ffe45e')
@modele
def cerf(): # le Cerf aux Mille Bois
    A, B, K = '#f0a65a', '#ffe8c0', '#7a3a3c'; q = random.Random(3)
    c = P('corps', 0, 0, 1.6); c.boule((0, .55, 2.05), (.82, 1.45, .84), A, bas=B, sub=5, taches='#fff3d6', tf=2.6, seuil=.17); c.boule((0, -.55, 2.25), (.72, .7, .82), A, bas=B, sub=4); c.boule((0, 2.0, 2.35), (.2, .2, .28), '#fff3d6', sub=3)
    c.tube([(0, -.75, 2.6), (0, -1.05, 3.05)], [(.42, .46), (.32, .34)], A, bas=B, n=14, sub=3)
    for i in range(12): a = i * .5236; c.tube([(C(a) * .42, -.82 + S(a) * .36, 2.75), (C(a) * .66, -.95 + S(a) * .52, 2.42), (C(a) * .6, -1.0 + S(a) * .5, 2.05)], [(.2, .05), (.17, .045), (.02, .02)], ['#4fc46a', '#8ae06a', '#2fa86a'][i % 3], n=6, sub=2)   # collier de feuilles
    t = P('tete', 0, -.95, 2.95); t.boule((0, -1.3, 3.2), (.42, .5, .42), A, sub=4); t.tube([(0, -1.5, 3.1), (0, -1.95, 2.92), (0, -2.12, 2.88)], [(.32, .3), (.24, .22), (.2, .18)], B, n=12, sub=3); t.boule((0, -2.28, 2.95), (.14, .1, .1), '#5a1830', sub=3); t.tube([(-.14, -2.22, 2.78), (0, -2.28, 2.74), (.14, -2.22, 2.78)], [.018] * 3, '#5a1830', n=5)
    t.yeux(-1.66, 3.32, .27, .11, blanc=True)
    for x in (-1, 1): t.tube([(x * .36, -1.2, 3.42), (x * .8, -1.12, 3.52), (x * 1.08, -1.1, 3.38)], [(.1, .06), (.2, .06), (.02, .02)], A, n=8, sub=3); t.boule((x * .3, -1.72, 3.08), (.11, .05, .07), '#ff8f7a', sub=2); bois_de_cerf(t, x, q)
    t.tube([(C(k * .6) * (.02 + k * .012), -1.72 - .004 * k, 3.56 + S(k * .6) * (.02 + k * .012)) for k in range(12)], [.02] * 12, SEVE, n=5, sub=2)
    L = [c, t]
    for n, x, y in (('AG', .42, -.55), ('AD', -.42, -.55), ('RG', .42, 1.35), ('RD', -.42, 1.35)): j = P('jambe' + n, x, y, 1.6); j.tube([(x, y, 1.85), (x, y + .06, 1.0), (x, y, .3)], [.27, .14, .12], A, bas=B, n=11); j.cyl((x, y, 0), .19, .14, .3, K, biseau=.04); L.append(j)
    return L
@modele
def seve(): # la doyenne, une couronne de feuilles sur la tete
    L = humain('#b5714a', '#5fc46a', '#ff5d4a', '#a02a3c', barbe=False, chignon=True, os=False, main='#b5714a', nez='#9c5638'); t = L[1]
    for i in range(9): a = i * .698; t.tube([(C(a) * .3, .06 + S(a) * .26, 1.32), (C(a) * .46, .08 + S(a) * .4, 1.52), (C(a) * .5, .08 + S(a) * .44, 1.68)], [(.09, .03), (.11, .025), (.01, .01)], ['#a5ee5a', '#ffd23f'][i % 2], n=6, sub=2)
    return L
@modele
def bourdon(): # l'ami des scarabees, casque a corne
    L = humain('#e0a074', '#3a2468', '#5a8fe8', '#24408f', barbe=True, os=False, main='#e0a074', nez='#d07f58'); t = L[1]
    t.boule((0, .1, 1.24), (.50, .46, .30), '#6a55e8', bas='#2f2a8f', sub=4); t.tube([(0, -.22, 1.42), (0, -.42, 1.72), (0, -.30, 2.0)], [.08, .06, .02], '#ffc93c', n=8)
    for x in (-1, 1): t.boule((x * .3, -.02, 1.45), (.1, .1, .06), '#ffc93c', sub=2)
    return L
@modele
def pepin(): # l'enfant a la feuille
    L = humain('#8f5638', '#241a38', '#ffd23f', '#c9831e', barbe=False, os=False, main='#8f5638', nez='#7a452b'); t = L[1]
    t.tour((0, .1, 1.34), [(.02, .16), (.30, .10), (.60, -.04), (.64, -.09), (.58, -.07), (.02, .02)], '#6fe05a', rot=(-.12, 0, 0), n=22); t.tube([(0, .1, 1.48), (.05, .12, 1.7), (.16, .1, 1.8)], [.035, .028, .02], '#2fa86a', n=6, haut=(0, 1, 0)); return L
@modele
def moussu(): # petit esprit de mousse qui joue a cache-cache
    c = P('corps'); c.boule((0, 0, .26), (.30, .28, .27), '#8ae06a', bas='#2fa86a', sub=4, bruit=.05, freq=8); c.yeux(-.25, .32, .105, .05, blanc=True); c.boule((0, -.275, .22), (.04, .02, .025), '#7c2230', sub=1)
    for x in (-1, 1): c.boule((x * .17, -.24, .22), (.05, .02, .03), '#ff8f7a', sub=1); c.tube([(x * .1, 0, .5), (x * .17, .0, .66), (x * .27, -.02, .72)], [.022, .018, .014], '#a5603c', n=5); c.boule((x * .28, -.02, .74), .05, ['#ff6a3a', '#ffd23f'][x > 0], sub=1); c.boule((x * .13, -.1, .02), (.09, .12, .05), '#a5603c', sub=2)
    return [c]
@modele
def ecorce(): # panneau d'ecorce de 1 m de haut, face vers -Y : le scarabee y grimpe
    b = P('ecorce'); q = random.Random(8)
    for i in range(7): x = -1.05 + i * .35; b.tube([(x + q.uniform(-.04, .04), .02, -.08), (x, -.06, .5), (x + q.uniform(-.04, .04), .02, 1.08)], [(.19, .13), (.21, .17), (.19, .13)], ['#d9824e', '#c06a45', '#e8955c'][i % 3], bas='#9a4a42', n=8, sub=2)
    f = P('flamme')
    for x in (-.62, .62): f.tube([(x, -.19, 0), (x + .05, -.2, .33), (x - .05, -.2, .66), (x, -.19, 1.0)], [.05] * 4, '#ff6a4a', n=6, sub=2)
    for z in (.2, .7): f.boule((0, -.21, z), (.13, .05, .10), '#ffd23f', sub=2); [f.boule((x * .17, -.21, z + .16), (.045, .03, .05), '#ffd23f', sub=1) for x in (-1, 0, 1)]   # traces de pattes
    return [b, f]
@modele
def tronccouche(): # arbre tombe en travers du ravin, 17 m selon Y, dessus plat a z = 0
    b = P('sol'); b.tube([(0, -8.6, -1.35), (.25, -4, -1.3), (-.2, 0, -1.4), (.15, 4, -1.3), (0, 8.6, -1.35)], [1.75, 1.6, 1.55, 1.6, 1.9], BOIS, bas=BOISB, n=24, sub=6, bruit=.12, freq=.8)
    for v in b.bm.verts:
        if v.co.z > -.02: v.co.z = -.02 + (v.co.z + .02) * .08
    d = P('deco'); q = random.Random(5)
    for i in range(16): x = q.choice((-1, 1)) * q.uniform(.9, 1.35); d.boule((x, q.uniform(-7.5, 7.5), -.12), (q.uniform(.3, .55), q.uniform(.4, .8), .16), q.choice(['#6fe05a', '#3fae5a', '#8ae06a']), sub=2, bruit=.05)
    for y, x in ((-5.2, 1), (2.6, -1), (5.8, 1)): d.tube([(x * 1.2, y, -1.1), (x * 2.2, y + .3, -.5), (x * 2.7, y + .4, .3)], [.42, .3, .16], BOIS, bas=BOISB, n=9); houppe(d, x * 2.8, y + .4, .45, .6, q)
    for i in range(5): y = -6.6 + i * 3.1; d.tour((1.42 if i % 2 else -1.42, y, -.55), [(.03, 0), (.42, .02), (.36, .1), (.02, .14)], '#ffb27a', bas='#e0603a', n=14)
    return [b, d]
@modele
def arche(): # racine en arche, 7 m de large
    b = P('racine'); b.tube([(-3.8, 0, -.8), (-3.5, .1, 1.6), (-2.2, 0, 3.9), (0, -.1, 4.8), (2.2, .1, 4.1), (3.4, 0, 1.8), (3.9, -.1, -.8)], [.85, .62, .5, .46, .52, .64, .9], BOIS, bas=BOISB, n=14, sub=5, bruit=.09, freq=1.4, haut=(0, 1, 0)); q = random.Random(4)
    for i in range(9): a = .5 + i * .27; x, z = -C(a) * 3.0, S(a) * 4.7; b.tube([(x, -.1, z), (x + .1, -.14, z - .7), (x, -.1, z - 1.1 - .7 * (i % 3))], [(.08, .05), (.07, .04), (.01, .01)], ['#6fe05a', '#3fae5a'][i % 2], n=5, sub=2)
    for i in range(6): a = .8 + i * .33; b.boule((-C(a) * 2.8, 0, S(a) * 4.7 + .4), (.55, .5, .24), '#6fe05a', sub=2, bruit=.07)
    b.tube([(-3.5, -.55, 1.5), (-3.9, -1.3, .2), (-4.2, -1.9, -.4)], [.3, .22, .08], BOIS, bas=BOISB, n=8); b.tube([(3.4, .5, 1.5), (4.0, 1.2, .2), (4.3, 1.9, -.4)], [.3, .2, .08], BOIS, bas=BOISB, n=8); return [b]
@modele
def crosse(): # jeune fougere geante enroulee
    b = P('crosse')
    for x, y, h, s, a in ((0, 0, 2.5, 1, 0), (.5, .3, 1.7, .72, 2.2), (-.45, .35, 1.2, .55, 4.0)):
        P0 = [(x, y, -.2), (x + .04, y, h * .5)] + [(x + C(a) * s * (.42 - .42 * C(k * .62)) * (1 - k * .055) * 1.0, y + S(a) * s * (.42 - .42 * C(k * .62)) * (1 - k * .055), h * .82 + S(k * .62) * s * .42 * (1 - k * .06)) for k in range(13)]
        b.tube(P0, [.13 * s, .12 * s] + [(.11 - .006 * k) * s for k in range(13)], '#8ae06a', bas='#1c8a6a', n=8, sub=3, haut=(S(a), -C(a), 0))
    for i in range(7): a = i * .9; b.tube([(C(a) * .1, S(a) * .1, 0), (C(a) * .5, S(a) * .5, .45), (C(a) * .85, S(a) * .85, .2)], [(.08, .03), (.12, .025), (.01, .01)], ['#4fc46a', '#ffd23f'][i % 3 == 0], n=5, sub=2)
    return [b]
@modele
def arbre_fougere(): # fougere arborescente
    b = P('arbre'); b.tube([(0, 0, -.2), (.12, 0, 1.4), (-.05, .05, 2.8), (.05, 0, 3.8)], [.34, .22, .2, .24], '#c9704a', bas='#6e2f3e', n=10, bruit=.05, freq=5)
    for i in range(6): b.tour((.05 * S(i), 0, .5 + i * .55), [(.24, 0), (.31, .08), (.23, .2)], '#e8955c', n=12)
    for t, (m, l, z, c) in enumerate(((9, 2.5, .15, '#2fae6a'), (7, 1.8, .75, '#7ee05a'))):
        for i in range(m):
            a = i * 6.283 / m + t * .3; x, y = C(a), S(a); L0 = [(x * .1, y * .1, 3.8), (x * l * .45, y * l * .45, 4.35 + z), (x * l * .85, y * l * .85, 4.0 + z), (x * l * 1.05, y * l * 1.05, 3.4 + z)]; b.tube(L0, [(.10, .05), (.34, .04), (.26, .035), (.02, .02)], c, bas='#0f7466' if t == 0 else '#2fae6a', n=7, sub=4)
    for i in range(3): a = i * 2.1; b.tube([(C(a) * .1, S(a) * .1, 3.9), (C(a) * .15, S(a) * .15, 4.8), (C(a) * .4, S(a) * .4, 5.2), (C(a) * .55, S(a) * .55, 4.95)], [.07, .06, .05, .05], '#c9f06a', n=6, sub=3)
    return [b]
@modele
def clochette(): # grandes fleurs en cloche
    b = P('fleur')
    for x, y, h, s, c, a in ((0, 0, 1.9, 1, '#ff6a4a', 0), (.4, .25, 1.35, .75, '#ffd23f', 2.0), (-.35, .3, 1.0, .6, '#ff8ac0', 3.9)):
        e = (x + C(a) * .55 * s, y + S(a) * .55 * s, h * .84); b.tube([(x, y, -.1), (x, y, h * .7), (x + C(a) * .3 * s, y + S(a) * .3 * s, h), e], [.05 * s, .045 * s, .04 * s, .035 * s], '#4fc46a', bas='#1c8a6a', n=6, sub=3, haut=(S(a), -C(a), 0))
        b.tour((e[0], e[1], e[2] - .5 * s), [(.30 * s, 0), (.36 * s, .02), (.24 * s, .2 * s), (.2 * s, .38 * s), (.04 * s, .52 * s)], c, n=14); b.boule((e[0], e[1], e[2] - .5 * s), (.07 * s, .07 * s, .12 * s), '#fff3a0', sub=2)
    for i in range(4): a = i * 1.6; b.tube([(C(a) * .06, S(a) * .06, 0), (C(a) * .35, S(a) * .35, .5), (C(a) * .55, S(a) * .55, .55)], [(.08, .03), (.13, .025), (.01, .01)], '#4fc46a', n=5, sub=2)
    return [b]
@modele
def cabane(): # hutte ronde des arbres, au toit de feuilles
    b = P('hutte'); b.tour((0, 0, 0), [(1.3, 0), (1.42, .5), (1.38, 1.4), (1.2, 1.85), (.05, 1.9)], '#ffcf9a', n=28, taches='#e08a55', tf=2.4, seuil=.2, bas='#c9764a')
    for z in (.3, 1.6): b.tube([(C(q * .4488) * 1.43, S(q * .4488) * 1.43, z) for q in range(15)], [.05] * 15, '#3fae5a', n=6, sub=1)
    b.tour((0, 0, 1.95), [(1.9, -.2), (1.98, -.08), (1.3, .55), (.6, 1.15), (.05, 1.5)], '#4fc46a', n=28, bas='#1c8a6a', bruit=.06, freq=3)
    for t, (m, r, z, c) in enumerate(((16, 1.95, 1.8, '#3fae5a'), (12, 1.4, 2.45, '#7ee05a'), (8, .8, 3.0, '#ffd23f'))):
        for i in range(m): a = (i + t * .5) * 6.283 / m; b.tube([(C(a) * r * .55, S(a) * r * .55, z + .45), (C(a) * r, S(a) * r, z + .1), (C(a) * r * 1.16, S(a) * r * 1.16, z - .22)], [(.2, .04), (.26, .04), (.02, .02)], c, n=6, sub=2)
    b.boule((0, -1.3, .75), (.48, .2, .75), '#4a1a34', sub=3); b.tube([(-.52, -1.38, .05), (-.5, -1.4, .9), (0, -1.38, 1.6), (.5, -1.4, .9), (.52, -1.38, .05)], [.08] * 5, '#fff0cf', n=7)
    f = P('flamme'); f.boule((.95, -1.12, 1.2), (.17, .1, .19), '#ffe06a', sub=2); b.tube([(C(a) * .24 + .95, -1.16, 1.2 + S(a) * .26) for a in [k * .785 for k in range(9)]], [.04] * 9, '#a5603c', n=5, sub=1); return [b, f]
@modele
def totemt(): # tete de bois qui tourne sur son socle ; elle regarde vers -Y
    b = P('socle'); b.tour((0, 0, 0), [(.75, 0), (.8, .15), (.6, .35), (.55, .5), (.62, .6), (.02, .6)], '#a5603c', bas='#6e2f3e', n=24, bruit=.04)
    for i in range(4): a = i * 1.5708; b.boule((C(a) * .7, S(a) * .7, .3), (.1, .1, .1), '#ffd23f', sub=2)
    t = P('tete', 0, 0, .6); t.bloc((0, 0, 1.25), (1.0, .95, 1.25), '#ffffff', bas='#d9c0c8', biseau=.28, bruit=.03); t.yeux(-.47, 1.42, .24, .10, blanc=True); t.tube([(0, -.45, 1.2), (0, -.85, 1.1), (0, -1.05, .95)], [.17, .12, .03], '#ffb52e', bas='#e8713a', n=9); t.tube([(-.24, -.47, .87), (0, -.5, .8), (.24, -.47, .87)], [.03] * 3, '#4a1a34', n=6)
    for i in range(7): a = i * .4488 + .22; t.tube([(C(a) * .35, .1, 1.7 + S(a) * .15), (C(a) * .8, .22, 1.85 + S(a) * .6)], [(.13, .05), (.03, .02)], ['#5fd06a', '#ffd23f'][i % 2], n=6, sub=1)
    return [b, t]
@modele
def pierrevoyage(): # pierre de voyage : la main brille quand Ougo l'a touchee
    b = P('pierre'); b.bloc((0, 0, 1.2), (1.35, .62, 2.7), '#c9b3d9', bas='#7a5f9c', biseau=.32, bruit=.08, freq=1.6); b.tour((0, 0, -.1), [(1.25, 0), (1.3, .15), (1.0, .32), (.02, .3)], '#a58fc0', bas='#5a4678', n=24, bruit=.06)
    for i in range(10): a = i * .628; b.boule((C(a) * 1.12, S(a) * 1.12, .16), (.13, .13, .09), ['#ffcf4a', '#ff7a59', '#38c6c0'][i % 3], sub=2)
    b.tube([(C(q * .4488) * .52, -.335, 1.55 + S(q * .4488) * .62) for q in range(15)], [.045] * 15, '#fff0cf', n=6, sub=1)
    m = P('main'); m.boule((0, -.33, 1.38), (.21, .06, .23), '#ffffff', sub=3)
    for a, l in ((.15, .33), (.95, .47), (1.4, .53), (1.85, .48), (2.4, .40)): m.tube([(C(a) * .12, -.33, 1.38 + S(a) * .12), (C(a) * l, -.33, 1.38 + S(a) * l)], [.066, .058], '#ffffff', n=8, sub=2)
    return [b, m]
@modele
def fanion(): # depart de la course
    b = P('mat'); b.tube([(0, 0, -.3), (0, 0, 2.9)], [.09, .06], '#b5653f', bas='#7a3a3c', n=8, sub=2); b.boule((0, 0, 2.95), .13, '#ffd23f', sub=2); b.tour((0, 0, 0), [(.5, -.1), (.5, .08), (.3, .2), (.02, .2)], '#a58fc0', n=18, bruit=.04)
    f = P('toile', 0, 0, 2.3); f.tube([(.05, 0, 2.45), (.5, .06, 2.42), (.95, -.05, 2.36), (1.35, 0, 2.3)], [(.03, .32), (.03, .28), (.03, .2), (.01, .02)], '#ff5a3a', n=8, sub=3, haut=(0, 0, 1)); f.boule((.42, -.04, 2.42), (.13, .05, .13), '#fff0cf', sub=2); return [b, f]
@modele
def nid():
    b = P('nid'); r = random.Random(11)
    for i in range(46): a = r.uniform(0, 6.28); d = r.uniform(1.25, 1.7); z = r.uniform(.05, .55); b.tube([(C(a) * d, S(a) * d, z), (C(a + .45) * d * 1.08, S(a + .45) * d * 1.08, z + r.uniform(-.1, .15)), (C(a + .9) * d, S(a + .9) * d, z + r.uniform(-.1, .1))], [.06, .075, .03], r.choice(['#d99a4e', '#a9683a', '#f0c070', '#8a4a3c']), n=5, sub=2)
    b.tour((0, 0, 0), [(1.4, .0), (1.2, .14), (.02, .1)], '#f0d08a', n=22, bruit=.05)
    for i in range(6): a = i * 1.1; b.tube([(C(a) * 1.4, S(a) * 1.4, .4), (C(a + .2) * 1.8, S(a + .2) * 1.8, .95)], [(.1, .02), (.03, .01)], ['#ff8ab0', '#fff0cf', '#ffd23f'][i % 3], n=6, sub=2)
    return [b]
@modele
def perleseve(): # goutte de seve : les veines qui vont a l'Arbre-Mere
    b = P('perle'); b.boule((0, 0, .02), (.30, .30, .12), '#ffffff', sub=2); b.boule((.1, -.1, .1), (.08, .08, .05), '#ffffff', sub=1); return [b]

# ---------------------------------------------------------------- terre 4 : la Toundra des Mammoutons
GLACE, GLACEB, NEIGE, NEIGEB, IVOIRE = '#a8f0ff', '#4f7fe0', '#f4f8ff', '#a3b4f2', '#fff0cf'
def gemme(s, p, r, h, col, bas, rot=(0, 0, 0), n=6, pointe=.32, **k): # cristal taille : colonne a facettes et pointe
    a = .3; vs = []; rings = []
    for q, z in ((.72, 0), (1.0, h * .16), (.88, h * (1 - pointe)), (.42, h * (1 - pointe * .28))):
        ring = [s.bm.verts.new((C(a + i * 6.283 / n) * r * q, S(a + i * 6.283 / n) * r * q, z)) for i in range(n)]; rings.append(ring); vs += ring
    for A, B in zip(rings, rings[1:]):
        for i in range(n): s.bm.faces.new((A[i], A[(i + 1) % n], B[(i + 1) % n], B[i]))
    t = s.bm.verts.new((0, 0, h)); b = s.bm.verts.new((0, 0, 0)); vs += [t, b]
    for i in range(n): s.bm.faces.new((rings[-1][i], rings[-1][(i + 1) % n], t)); s.bm.faces.new((rings[0][(i + 1) % n], rings[0][i], b))
    return s.fin(vs, col, bas=bas, mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
def reflets(s, y, l, c='#ffffff'): # coups de pinceau clairs sur la glace
    for x, z, q in l: s.tube([(x - q * .5, y, z - q * .5), (x + q * .5, y, z + q * .5)], [(.05, .02), (.03, .02)], c, n=6, sub=1)
@modele
def glacon(): # cube de glace, une fougere prise dedans ; plaque : la rondelle qu'il devient sur l'eau (dessus a z = 0.30)
    b = P('cube'); b.bloc((0, 0, .6), (1.18, 1.18, 1.2), GLACE, bas=GLACEB, biseau=.16, bruit=.03, freq=2)
    for y in (-.6, .6): reflets(b, y, [(-.28, .86, .34), (-.12, .74, .22)]); b.tube([(.22, y, .22), (.30, y, .5), (.22, y, .74)], [.03, .03, .015], '#2f8fc0', n=6, sub=2)
    for i in range(4):
        for x in (-1, 1): b.tube([(.27, -.6, .34 + i * .1), (.27 + x * (.17 - i * .03), -.605, .42 + i * .1)], [.028, .01], '#2f8fc0', n=5, sub=1)
    p = P('plaque'); p.tour((0, 0, 0), [(1.2, 0), (1.46, .10), (1.52, .22), (1.44, .30), (.02, .30)], '#e4fbff', bas='#5fa8ec', n=26, bruit=.05, freq=1.5)
    for i in range(3): a = i * 2.1 + .4; p.tube([(C(a) * .2, S(a) * .2, .30), (C(a + .25) * .75, S(a + .25) * .75, .30), (C(a) * 1.3, S(a) * 1.3, .29)], [(.02, .012)] * 3, '#7fc4f0', n=5, sub=2)
    return [b, p]
@modele
def traineau(): # l'avant vers -Y, assise a z = 0.42
    b = P('traineau')
    for x in (-1, 1):
        b.tube([(x * .42, .98, .10), (x * .42, .3, .05), (x * .42, -.7, .05), (x * .42, -1.12, .22), (x * .42, -1.24, .56), (x * .42, -1.02, .74)], [.055, .06, .06, .06, .05, .03], IVOIRE, bas='#e0b070', n=9)
        for y in (-.6, .1, .75): b.tube([(x * .42, y, .06), (x * .40, y, .34)], [.045, .045], '#8a4a3c', n=7, sub=1)
    for i in range(6): b.bloc((0, -.72 + i * .32, .36), (1.02, .26, .10), ['#e08a4a', '#f0a65a'][i % 2], bas='#a5553a', biseau=.04)
    b.tube([(-.42, -1.05, .72), (0, -1.12, .70), (.42, -1.05, .72)], [.035] * 3, '#8a4a3c', n=7, sub=2)
    b.boule((0, .42, .44), (.40, .40, .07), '#a5548f', sub=3, bruit=.05, freq=7); b.tube([(0, .78, .42), (-.46, .9, .42), (-.44, .9, .72), (0, .92, .84), (.44, .9, .72), (.46, .9, .42), (0, .78, .42)], [.035] * 7, '#8a4a3c', n=7, sub=3)
    for x in (-1, 1): b.boule((x * .42, -1.0, .76), .075, '#ff5a3a', sub=2)
    return [b]
@modele
def chouette(): # chouette des neiges ; les serres sont vers z = -0.42
    c = P('corps', 0, 0, .1); c.boule((0, .05, .12), (.42, .40, .46), NEIGE, bas='#b9b0f5', sub=4, taches='#7a6fd8', tf=5.5, seuil=.12)
    c.boule((0, -.20, .08), (.27, .22, .32), '#ffffff', bas='#ffd9e6', sub=3)
    c.tube([(0, .34, .02), (0, .62, -.12), (0, .80, -.14)], [(.18, .07), (.24, .05), (.10, .02)], NEIGE, bas='#8f86e0', n=8, sub=3)
    for x in (-1, 1):
        c.tube([(x * .15, -.02, -.24), (x * .16, -.05, -.38)], [.06, .05], '#ffb52e', n=7, sub=1)
        for q in (-1, 0, 1): c.tube([(x * .16 + q * .05, -.08, -.40), (x * .16 + q * .06, -.18, -.46)], [.035, .015], '#ffb52e', n=5, sub=1)
    t = P('tete', 0, -.02, .45); t.boule((0, -.04, .66), (.42, .37, .34), NEIGE, bas='#d9d0ff', sub=4)
    for x in (-1, 1):
        t.tour((x * .165, -.30, .68), [(.02, .02), (.19, .0), (.20, .05), (.02, .07)], '#ffffff', rot=(1.45, 0, x * .22), n=20)
        t.boule((x * .165, -.375, .68), (.115, .05, .125), '#ffc92e', sub=3); t.boule((x * .16, -.418, .68), (.06, .03, .07), '#2a1622', sub=2); t.boule((x * .16 + .025, -.44, .71), .02, '#ffffff', sub=1)
        t.tube([(x * .20, -.08, .92), (x * .32, -.02, 1.10)], [.075, .015], '#7a6fd8', n=6, sub=2)
    t.tube([(0, -.38, .62), (0, -.47, .55), (0, -.45, .48)], [.05, .04, .012], '#ff8a2e', n=7, sub=2)
    L = [c, t]
    for n, x in (('G', 1), ('D', -1)):
        a = P('aile' + n, x * .34, .02, .28); a.tube([(x * .30, .02, .28), (x * .75, .02, .36), (x * 1.18, .10, .30), (x * 1.45, .22, .20)], [(.22, .05), (.30, .04), (.24, .03), (.04, .015)], NEIGE, bas='#a79cf0', n=10, taches='#7a6fd8', tf=4.5, seuil=.14)
        for i in range(4): a.tube([(x * (.72 + i * .20), .18, .31 - i * .02), (x * (.80 + i * .23), .50 - i * .04, .24 - i * .03)], [(.09, .02), (.03, .01)], '#8f86e0', n=6, sub=1)
        L.append(a)
    return L
@modele
def igloo(): # maison de neige, porte en defenses de mammouth
    b = P('igloo'); b.tour((0, 0, -.1), lisse([(2.15, 0), (2.2, .5), (2.0, 1.25), (1.45, 1.95), (.7, 2.35), (.02, 2.45)], 3), NEIGE, bas=NEIGEB, n=34, bruit=.04, freq=2)
    for z, r in ((.52, 2.21), (1.10, 2.08), (1.62, 1.78), (2.04, 1.33)): b.tube([(C(q * .2618) * r, S(q * .2618) * r, z) for q in range(25)], [(.028, .03)] * 25, '#7f95e6', n=5, sub=1)
    for i in range(30): a = i * 2.399; z = .25 + (i % 4) * .53; r = [2.2, 2.17, 1.95, 1.58][i % 4]; b.tube([(C(a) * r, S(a) * r, z - .2), (C(a) * (r - .06), S(a) * (r - .06), z + .22)], [.022, .022], '#7f95e6', n=5, sub=1)
    b.tube([(0, -1.4, .55), (0, -1.9, .53), (0, -2.2, .5)], [(1.0, .95), (.96, .91), (.90, .86)], NEIGE, bas=NEIGEB, n=20, sub=3); b.boule((0, -2.86, .52), (.62, .22, .72), '#3b1c4a', sub=3)
    for x in (-1, 1): b.tube([(x * .95, -3.0, -.1), (x * 1.08, -3.05, .8), (x * .72, -3.02, 1.55), (x * .10, -3.0, 1.86)], [.16, .15, .12, .05], IVOIRE, bas='#e0b070', n=9, haut=(0, 1, 0))
    b.boule((0, -3.02, 1.92), .14, '#ff5a3a', sub=2)
    for i in range(9): a = i * .698 + .3; b.tube([(C(a) * .9, S(a) * .9, 2.24), (C(a) * 1.35, S(a) * 1.35, 1.98), (C(a) * 1.5, S(a) * 1.5, 1.74)], [(.26, .05), (.24, .05), (.02, .02)], ['#b765a0', '#8b3f80'][i % 2], n=7, sub=2)
    b.tube([(.3, .2, 2.35), (.32, .2, 2.95)], [.14, .11], '#8a4a3c', n=8, sub=1)
    f = P('flamme')
    for x in (-1, 1): f.boule((x * 1.52, -1.40, 1.15), (.20, .12, .24), '#ffe06a', rot=(0, 0, x * -.8), sub=2)
    f.boule((0, -2.98, .36), (.34, .10, .36), '#ff9a3e', sub=2); return [b, f]
@modele
def cristal(): # Grand Cristal d'aurore, endormi ; 5 m de haut, le visage vers -Y
    b = P('base'); b.tour((0, 0, -.2), lisse([(1.9, 0), (1.75, .35), (1.3, .7), (.4, .85), (.02, .85)], 2), '#8f7ac8', bas='#5a4a94', n=26, bruit=.14, freq=1.4)
    for i in range(9): a = i * .698; b.boule((C(a) * 1.5, S(a) * 1.5, .34), (.42, .36, .20), NEIGE, bas=NEIGEB, sub=3, bruit=.05)
    c = P('cristal', 0, 0, .3); c1, c2 = '#ffffff', '#8f9ad8'; gemme(c, (0, 0, .3), 1.05, 4.9, c1, c2, n=6)
    for x, y, r, h, rx, ry in ((.95, .1, .52, 3.0, .05, .38), (-.98, .15, .56, 3.3, .08, -.34), (.45, .75, .5, 2.6, -.42, .16), (-.5, .8, .42, 2.2, -.45, -.2), (1.25, -.35, .32, 1.5, .25, .62), (-1.3, -.3, .30, 1.4, .22, -.66)): gemme(c, (x, y, .25), r, h, c1, c2, rot=(rx, ry, 0), n=6)
    d = P('dort'); e = P('eveil')
    for x in (-1, 1):
        d.tube([(x * .30 - .15, -.90, 2.28), (x * .30, -.95, 2.19), (x * .30 + .15, -.90, 2.28)], [.035] * 3, '#3a2555', n=6); e.boule((x * .30, -.90, 2.28), (.12, .08, .17), '#2a1622', sub=2); e.boule((x * .30 + .04, -.97, 2.35), .04, '#ffffff', sub=1)
        for q in (d, e): q.boule((x * .52, -.80, 2.03), (.11, .05, .07), '#ff9fc4', sub=2)
    d.boule((0, -.93, 2.0), (.05, .03, .04), '#3a2555', sub=1); e.tube([(-.13, -.92, 2.05), (0, -.95, 1.98), (.13, -.92, 2.05)], [.03] * 3, '#3a2555', n=6)
    return [b, c, d, e]
@modele
def cloche(): # cloche de glace pendue a deux os ; son coeur est a z = 1.1
    b = P('pied')
    for x in (-1, 1): b.tube([(x * .78, 0, -.1), (x * .80, 0, 1.2), (x * .52, 0, 1.95), (0, 0, 2.12)], [.10, .09, .08, .08], IVOIRE, bas='#e0b070', n=9, haut=(0, 1, 0)); b.boule((x * .78, 0, 0), (.24, .24, .16), NEIGE, bas=NEIGEB, sub=2)
    b.boule((0, 0, 2.16), .13, '#ff5a3a', sub=2)
    c = P('cloche', 0, 0, 2.05); c.tube([(0, 0, 2.05), (0, 0, 1.75)], [.03, .03], '#8a4a3c', n=6, sub=1); c.tour((0, 0, .62), lisse([(.58, 0), (.60, .08), (.46, .35), (.38, .78), (.22, 1.08), (.02, 1.16)], 2), GLACE, bas=GLACEB, n=24); c.tube([(C(q * .4488) * .52, S(q * .4488) * .52, .86) for q in range(15)], [.03] * 15, '#ffcf4a', n=5, sub=1)
    c.boule((0, 0, .60), (.13, .13, .15), '#ffcf4a', sub=2); reflets(c, -.47, [(-.12, 1.15, .24)]); return [b, c]
@modele
def pilier(): # colonne de glace de 2.40 m, pour porter la cloche haute
    b = P('pilier'); b.tour((0, 0, -.3), lisse([(1.0, 0), (.72, .5), (.58, 1.4), (.66, 2.3), (.92, 2.6), (.9, 2.7), (.02, 2.7)], 2), GLACE, bas=GLACEB, n=14, bruit=.07, freq=1.6)
    for i in range(7): a = i * .898; b.boule((C(a) * .8, S(a) * .8, .05), (.42, .38, .20), NEIGE, bas=NEIGEB, sub=2)
    return [b]
@modele
def murglace(): # un feu le fait fondre. 4.6 m de large, 5 m de haut
    b = P('mur'); q = random.Random(5); b.bloc((0, .25, 2.2), (4.9, .9, 5.2), '#7fd4f4', bas=GLACEB, biseau=.3, bruit=.12, freq=.9)
    for i, (x, r, h) in enumerate(((-2.0, .55, 4.2), (-1.15, .62, 5.3), (-.25, .66, 4.7), (.65, .62, 5.6), (1.45, .58, 4.5), (2.15, .5, 5.0))): gemme(b, (x, -.12 - .10 * (i % 2), -.3), r, h, GLACE, GLACEB, rot=(q.uniform(-.03, .03), q.uniform(-.05, .05), 0), n=6, pointe=.2)
    for x, z in ((-1.2, 1.7), (.62, 2.6), (1.5, 1.4)): reflets(b, -.78, [(x, z, .5), (x + .16, z - .12, .3)])
    b.boule((0, -.68, 2.0), (.34, .10, .40), '#ff8a3e', sub=3); b.tube([(-.10, -.74, 1.85), (.02, -.78, 2.1), (.08, -.74, 2.45)], [.10, .09, .02], '#ffd23f', n=7)   # dessin d'une flamme
    return [b]
@modele
def congere(): # mur de neige tassee : seul un traineau lance le traverse
    b = P('neige'); b.bloc((0, .1, 1.3), (6.6, 1.5, 3.4), NEIGE, bas=NEIGEB, biseau=.7, bruit=.22, freq=.9, )
    for x, z, r in ((-2.6, .5, .9), (-1.2, .3, .8), (.4, .35, .9), (1.8, .3, .85), (2.9, .5, .8), (-1.9, 2.6, .8), (.2, 2.9, .9), (1.9, 2.6, .8)): b.boule((x, -.25, z), (r, .75, r * .7), NEIGE, bas=NEIGEB, sub=3, bruit=.08)
    for x in (-1, 1): b.tube([(x * .30, -.98, 1.0), (x * .30, -1.04, 1.7), (x * .30, -.98, 2.35)], [.07, .08, .07], '#ff6a3c', n=7, sub=2)
    for z in (1.25, 1.65, 2.05): b.tube([(-.42, -1.05, z), (.42, -1.05, z)], [.06, .06], '#ff6a3c', n=7, sub=1)
    return [b]
@modele
def cubeglace(): # prison de glace d'un petit mammouton (rendu transparent)
    b = P('cube'); b.bloc((0, 0, .95), (2.0, 2.3, 2.1), '#ffffff', biseau=.3, bruit=.06, freq=1.3); return [b]
def flocage(b, x, y, z, r, e=.4): b.boule((x, y, z), (r, r, r * e), NEIGE, bas='#c3cdfa', sub=3, bruit=.05, freq=3)
@modele
def sapin(): # sapin en moufles
    b = P('arbre'); b.tube([(0, 0, -.3), (.03, 0, .9), (0, 0, 1.6)], [.30, .20, .15], '#8a4a5c', bas='#5c2b46', n=9)
    for i, (z, r) in enumerate(((1.0, 1.35), (1.95, 1.10), (2.85, .82), (3.65, .52))):
        for q in range(7 - i):
            a = q * 6.283 / (7 - i) + i * .5; b.tube([(C(a) * r * .15, S(a) * r * .15, z + .55), (C(a) * r * .68, S(a) * r * .68, z + .28), (C(a) * r, S(a) * r, z - .12)], [(.34 * r, .20), (.40 * r, .20), (.17 * r, .10)], ['#2f8aa8', '#3fa3b0'][q % 2], bas='#1f4f86', n=8, sub=3)
            b.tube([(C(a) * r * .22, S(a) * r * .22, z + .70), (C(a) * r * .66, S(a) * r * .66, z + .43), (C(a) * r * .90, S(a) * r * .90, z + .10)], [(.25 * r, .10), (.31 * r, .10), (.10 * r, .05)], NEIGE, bas='#c3cdfa', n=7, sub=2)
    b.tour((0, 0, 3.75), [(.26, 0), (.24, .3), (.10, .7), (.01, .95)], NEIGE, bas='#3fa3b0', n=10)
    for i in range(6): a = i * 1.9; b.boule((C(a) * (1.25 - i * .13), S(a) * (1.25 - i * .13), 1.0 + i * .42), .085, ['#ff5a5a', '#ffb52e'][i % 2], sub=1)
    return [b]
@modele
def buisson(): # baies rouges sous la neige
    b = P('buisson'); q = random.Random(8)
    for i in range(12): a = i * .5236; r = q.uniform(.45, .75); b.tube([(0, 0, 0), (C(a) * r * .6, S(a) * r * .6, .42), (C(a) * r, S(a) * r, .66)], [.05, .035, .015], '#b5523f', bas='#6e2f4e', n=5, sub=2); b.boule((C(a) * r, S(a) * r, .68), .085, ['#ff3f4f', '#ff6a3a'][i % 2], sub=1); b.boule((C(a + .3) * r * .7, S(a + .3) * r * .7, .54), .07, '#ff3f4f', sub=1)
    flocage(b, 0, 0, .16, .45, .5); return [b]
@modele
def rocneige():
    b = P('rocher'); b.boule((0, 0, .45), (1.05, .85, .80), '#8f86cc', bas='#564a8c', sub=4, bruit=.35, freq=1.3); b.boule((.85, .35, .2), (.5, .45, .4), '#a08fd0', bas='#564a8c', sub=3, bruit=.2, freq=2)
    b.boule((-.05, .05, 1.06), (.82, .66, .24), NEIGE, bas='#c3cdfa', sub=4, bruit=.10, freq=3); b.boule((.88, .35, .52), (.40, .36, .14), NEIGE, bas='#c3cdfa', sub=3, bruit=.05); return [b]
@modele
def pic(): # gerbe de cristaux de glace
    b = P('pic')
    for x, y, r, h, rx, ry in ((0, 0, .42, 2.5, .05, .04), (.42, .1, .28, 1.6, .06, .42), (-.44, .06, .30, 1.8, .1, -.38), (.1, .42, .26, 1.3, -.5, .1), (-.1, -.36, .22, 1.0, .5, -.1)): gemme(b, (x, y, -.15), r, h, GLACE, GLACEB, rot=(rx, ry, 0), n=5)
    for i in range(5): a = i * 1.257; flocage(b, C(a) * .55, S(a) * .55, .04, .34, .42)
    return [b]
@modele
def brindille(): # herbe seche et doree qui perce la neige
    b = P('herbe'); q = random.Random(6)
    for i in range(9): a = i * .698; l = q.uniform(.28, .52); d = q.uniform(.08, .24); b.tube([(C(a) * .04, S(a) * .04, -.05), (C(a) * d * .6, S(a) * d * .6, l * .6), (C(a) * d, S(a) * d, l)], [(.028, .012), (.022, .01), (.004, .004)], ['#ffb84a', '#ff8f4a', '#ffd97a'][i % 3], bas='#c9704a', n=4, sub=2)
    return [b]
@modele
def perceneige(): # fleurs des neiges, roses et jaunes
    b = P('fleur'); q = random.Random(9)
    for i in range(5):
        a = i * 1.257; x, y = C(a) * q.uniform(.08, .26), S(a) * q.uniform(.08, .26); h = q.uniform(.22, .40); b.tube([(x * .5, y * .5, -.05), (x, y, h * .7), (x * 1.2, y * 1.2, h)], [.018, .015, .012], '#2fa8a0', n=5, sub=1); c = ['#ff5fa8', '#ffd23f', '#ff8fd0'][i % 3]
        for k in range(5): t = k * 1.257; b.boule((x * 1.2 + C(t) * .055, y * 1.2 + S(t) * .055, h), (.045, .045, .03), c, sub=1)
        b.boule((x * 1.2, y * 1.2, h + .02), .028, '#fff6c0', sub=1)
    return [b]
@modele
def abri(): # muret de pierres contre le vent ; son fanion montre d'ou il souffle. Le vent vient de +Y
    b = P('pierres'); q = random.Random(12)
    for z, n in ((.35, 5), (1.0, 4), (1.6, 3)):
        for i in range(n): x = (i - (n - 1) / 2) * .62; b.bloc((x + q.uniform(-.05, .05), q.uniform(-.08, .08), z), (.72, .85 - z * .12, .70), q.choice(['#8f86cc', '#a08fd0', '#7a72b8']), bas='#4f4386', biseau=.2, bruit=.05, rot=(0, q.uniform(-.1, .1), q.uniform(-.1, .1)))
    b.boule((0, .1, 2.0), (1.0, .46, .20), NEIGE, bas='#c3cdfa', sub=3, bruit=.07); b.boule((0, .58, .25), (1.75, .5, .36), NEIGE, bas=NEIGEB, sub=3, bruit=.08); b.tube([(.95, 0, .5), (.98, 0, 2.9)], [.06, .045], '#8a4a3c', n=7, sub=1)
    f = P('toile', .98, 0, 2.7); f.tube([(.98, 0, 2.72), (1.0, -.45, 2.70), (.98, -.85, 2.64)], [(.03, .20), (.03, .15), (.01, .02)], '#ff5a3a', n=7, sub=3); return [b, f]
@modele
def barriere(): # cloture de l'enclos, 2 m
    b = P('barriere')
    for x in (-.95, .95): b.tube([(x, 0, -.3), (x, 0, 1.0)], [.10, .08], '#8a4a3c', bas='#5c2b46', n=8, sub=1); flocage(b, x, 0, 1.03, .14, .6)
    for z in (.38, .74): b.tube([(-1.05, -.02, z), (0, .02, z + .03), (1.05, -.02, z)], [.06, .055, .06], IVOIRE, bas='#e0b070', n=7, sub=2)
    return [b]
@modele
def defenses(): # arche en defenses de mammouth, 6 m de large
    b = P('arche')
    for x in (-1, 1): b.tube([(x * 2.7, 0, -.3), (x * 3.15, 0, 1.6), (x * 2.7, 0, 3.4), (x * 1.5, 0, 4.7), (x * .25, 0, 5.0)], [.34, .33, .28, .20, .07], IVOIRE, bas='#d99a5a', n=11, haut=(0, 1, 0)); b.tour((x * 2.7, 0, -.2), [(.9, 0), (.85, .3), (.45, .55), (.02, .55)], NEIGE, bas=NEIGEB, n=16, bruit=.06)
    b.tube([(-1.9, 0, 4.25), (0, 0, 3.9), (1.9, 0, 4.25)], [.04] * 3, '#8a4a3c', n=6)
    for i in range(5): x = (i - 2) * .72; b.tube([(x, 0, 3.98 + abs(x) * .10), (x, -.02, 3.5 + abs(x) * .10)], [(.17, .03), (.02, .02)], ['#ff5a3a', '#ffcf4a', '#38c6c0', '#ff8fd0', '#b765a0'][i], n=6, sub=1)
    return [b]
@modele
def sechoir(): # poissons qui sechent
    b = P('sechoir')
    for x in (-1.0, 1.0):
        for y in (-.35, .35): b.tube([(x, y, -.1), (x, y * .1, 1.75)], [.055, .045], '#8a4a3c', bas='#5c2b46', n=6, sub=1)
    b.tube([(-1.2, 0, 1.68), (1.2, 0, 1.68)], [.045, .045], '#8a4a3c', n=6, sub=1)
    for i in range(5): x = -.8 + i * .4; c = ['#ff8f6a', '#6fc4e8', '#ffcf4a'][i % 3]; b.tube([(x, 0, 1.6), (x, -.02, 1.25), (x, 0, .98)], [(.03, .03), (.12, .05), (.02, .02)], c, n=7, sub=3); b.tube([(x - .09, 0, .88), (x, 0, 1.0), (x + .09, 0, .88)], [.02, .03, .02], c, n=5, sub=1); b.boule((x + .05, -.05, 1.42), .022, '#2a1622', sub=1)
    return [b]
def capuche(t, poil, bord, pompon=None): # capuche de fourrure
    t.boule((0, .20, 1.10), (.52, .38, .52), poil, sub=4, bruit=.05, freq=6)
    for i in range(17): a = i * .3696; t.boule((C(a) * .40, -.17 + .05 * abs(C(a)), 1.04 + S(a) * .40), (.12, .10, .12), bord, sub=2, bruit=.03, freq=9)
    if pompon: t.boule((0, .20, 1.66), .15, pompon, sub=3, bruit=.05, freq=9)
def moufles(L, c):
    for i, x in ((2, 1), (3, -1)): L[i].boule((x * .44, -.07, .27), (.15, .14, .16), c, sub=3, bruit=.03, freq=8); L[i].tube([(x * .34, -.05, .38), (x * .52, -.05, .40)], [.07, .07], IVOIRE, n=8, sub=1)
@modele
def givre(): # la doyenne de Moufleville
    L = humain('#d99a78', '#f4f0ff', '#7a6fd8', '#ffcf4a', barbe=False, os=False, main='#d99a78', nez='#c87f66'); capuche(L[1], '#7a6fd8', '#f4f0ff', '#ff8fd0'); moufles(L, '#ff6f9f'); return L
@modele
def moufle(): # le fabricant de traineaux
    L = humain('#c47a4e', '#ff8a3a', '#c9443f', '#ffe0a8', os=False, main='#c47a4e', nez='#ad5c38'); capuche(L[1], '#c9443f', '#ffe9c8'); moufles(L, '#2fb7a3'); return L
@modele
def flocon(): # l'enfant qui garde les mammoutons
    L = humain('#8f5638', '#241a38', '#38c6c0', '#fff6dc', barbe=False, os=False, main='#8f5638', nez='#7a452b'); capuche(L[1], '#38c6c0', '#fff6dc', '#ffcf4a'); moufles(L, '#ffcf4a'); return L
@modele
def roulaneige(): # boule de Blanc gribouillee qui roule sur Ougo
    c = P('corps', 0, 0, .5); c.boule((0, 0, .5), (.50, .50, .50), '#e6e4ff', bas='#a7a2e8', sub=4, bruit=.05, freq=4)
    r = random.Random(4)
    for i in range(7):
        a = r.uniform(0, 6.28); b = r.uniform(-1.1, 1.1); n = V((C(a) * C(b), S(a) * C(b), S(b))); u = n.cross(V((0, 0, 1))).normalized(); w = n.cross(u); c.tube([V((0, 0, .5)) + (n + (u * C(k * .9) + w * S(k * .9)) * (.05 + k * .03)).normalized() * .51 for k in range(9)], [.022] * 9, '#5a3f9c', n=5, sub=2)
    for x in (-1, 1): c.boule((x * .17, -.44, .60), (.10, .06, .12), '#fffaf0', sub=2); c.boule((x * .16, -.49, .59), (.045, .03, .06), '#2a1622', sub=1); c.tube([(x * .30, -.44, .80), (x * .08, -.50, .70)], [.035, .03], '#2a1622', n=6, sub=1)
    c.tube([(-.16, -.47, .36), (-.05, -.51, .42), (.05, -.51, .36), (.16, -.47, .42)], [.025] * 4, '#2a1622', n=5, sub=2)
    for i in range(6): a = i * 1.047 + .5; c.tube([(C(a) * .12, .1 + S(a) * .12, .96), (C(a) * .25, .1 + S(a) * .25, 1.16)], [(.07, .02), (.01, .01)], '#5a3f9c', n=5, sub=1)
    return [c]
@modele
def mammouth(): # le Mammouth Endormi : il marche en dormant, bonnet de nuit sur la tete. 5 m au garrot du bonnet, face vers -Y
    A, B, K, R = '#b765a0', '#6c2f6e', '#8b3f80', '#ff9d5c'; q = random.Random(7)
    c = P('corps', 0, 0, 2.2); c.boule((0, .55, 2.75), (1.55, 1.95, 1.50), A, bas=B, sub=5, bruit=.22, freq=1.8); c.boule((0, -.35, 3.55), (1.05, 1.0, .85), R, bas=A, sub=4, bruit=.16, freq=2.6)
    for i in range(38): a = i * .1653; c.tube([(C(a) * 1.42, .55 + S(a) * 1.78, 2.35), (C(a) * 1.62, .55 + S(a) * 2.02, 1.65), (C(a) * 1.55, .55 + S(a) * 1.96, q.uniform(.75, 1.05))], [.34, .26, .03], [K, A][i % 2], bas=B, n=7, sub=3)
    c.tube([(0, 2.35, 3.0), (0, 2.75, 2.5), (0, 2.8, 2.0)], [.12, .10, .20], B, n=8, sub=3)
    t = P('tete', 0, -1.15, 3.1); t.boule((0, -1.85, 3.45), (1.08, .98, 1.08), A, bas='#a05590', sub=5, bruit=.08, freq=2.4)
    for i in range(9): x = (i - 4) * .20; t.tube([(x, -1.95, 4.35), (x * 1.35, -2.65, 4.15), (x * 1.5, -2.86, 3.86)], [.20, .15, .02], R, n=7, sub=3)
    for x in (-1, 1):
        t.boule((x * 1.42, -1.45, 3.35), (.66, .20, .82), A, bas=K, rot=(0, x * .28, x * -.42), sub=4, bruit=.05); t.boule((x * 1.46, -1.58, 3.32), (.45, .12, .60), '#ffb3b8', rot=(0, x * .28, x * -.42), sub=3)
        t.tube([(x * .55, -2.55, 2.95), (x * 1.0, -3.15, 2.35), (x * 1.18, -3.85, 2.25), (x * .92, -4.40, 2.85), (x * .52, -4.45, 3.35)], [.22, .21, .18, .13, .04], IVOIRE, bas='#e0b070', n=11)
        t.tube([(x * .62, -2.72, 2.86), (x * .86, -3.0, 2.52)], [.26, .235], '#ffcf4a', n=11, sub=1); t.boule((x * .74, -2.62, 3.28), (.18, .08, .13), '#ff8fa0', sub=2)
    t.tour((0, -1.75, 4.28), lisse([(.92, 0), (.96, .14), (.80, .55), (.50, 1.05), (.24, 1.35)], 2), '#5a6fe8', bas='#3a3fae', rot=(.12, 0, 0), n=26, taches='#ffe45e', tf=1.9, seuil=.13); t.tube([(C(k * .4488) * .96, -1.76 + S(k * .4488) * .96, 4.34) for k in range(15)], [.15] * 15, NEIGE, n=8, sub=2)
    t.tube([(0, -1.62, 5.45), (.35, -1.55, 5.78), (.85, -1.6, 5.62), (1.10, -1.7, 5.12)], [.27, .20, .14, .06], '#5a6fe8', n=10); t.boule((1.12, -1.7, 4.96), .23, NEIGE, sub=3, bruit=.05, freq=7)
    d = P('dort'); e = P('eveil')
    for x in (-1, 1):
        d.tube([(x * .44 - .20, -2.70, 3.62), (x * .44, -2.80, 3.50), (x * .44 + .20, -2.70, 3.62)], [.05] * 3, '#2a1622', n=6); e.boule((x * .44, -2.68, 3.60), (.17, .10, .23), '#fffaf0', sub=3); e.boule((x * .42, -2.76, 3.60), (.10, .06, .15), '#2a1622', sub=2); e.boule((x * .42 + .05, -2.81, 3.68), .045, '#ffffff', sub=1)
    m = P('trompe', 0, -2.65, 3.2); m.tube([(0, -2.60, 3.2), (0, -3.10, 2.65), (0, -3.18, 1.85), (0, -3.10, 1.15), (0, -3.42, .72)], [.42, .36, .29, .24, .21], A, bas=K, n=14); m.boule((0, -3.50, .70), (.15, .06, .13), '#5a1830', rot=(.6, 0, 0), sub=2)
    for i in range(5): m.tube([(-.30 + i * .02, -3.38 - (.05 if i == 1 else 0), 2.45 - i * .30), (0, -3.50, 2.40 - i * .30), (.30 - i * .02, -3.38, 2.45 - i * .30)], [.03] * 3, K, n=5, sub=2)
    L = [c, t, d, e, m]
    for n, x, y in (('AG', .85, -.55), ('AD', -.85, -.55), ('RG', .85, 1.55), ('RD', -.85, 1.55)):
        j = P('jambe' + n, x, y, 1.7); j.tour((x, y, 0), lisse([(.52, 0), (.56, .12), (.46, .7), (.52, 1.9)], 2), K, bas=B, n=18, bruit=.05)
        for k in (-1, 0, 1): j.boule((x + k * .25, y - .46, .18), (.15, .12, .17), '#ffe3b8', sub=2)
        L.append(j)
    return L
@modele
def frontglace(): # tete de mammouth sculptee dans le glacier, au-dessus de la porte ; 10 m de large
    b = P('front'); b.boule((0, 1.2, 6.6), (3.6, 1.9, 2.5), GLACE, bas=GLACEB, sub=5, bruit=.22, freq=.9); b.boule((0, 1.0, 9.0), (2.3, 1.5, 1.1), NEIGE, bas='#c3cdfa', sub=4, bruit=.14)
    for x in (-1, 1):
        b.boule((x * 4.1, 1.3, 6.2), (1.7, .7, 2.1), '#7fd4f4', bas=GLACEB, rot=(0, x * .2, x * -.3), sub=4, bruit=.12); b.tube([(x * 2.3, -.2, 5.4), (x * 3.4, -.8, 3.4), (x * 3.6, -1.6, 1.6), (x * 3.1, -2.6, .3), (x * 2.7, -3.3, .9)], [.55, .50, .42, .32, .08], IVOIRE, bas='#d99a5a', n=12)
        b.tube([(x * 1.35 - .5, -.62, 7.0), (x * 1.35, -.78, 6.7), (x * 1.35 + .5, -.62, 7.0)], [.11] * 3, '#2f4fa0', n=7); b.boule((x * 2.5, -.2, 5.9), (.5, .2, .35), '#ff9fc4', sub=2)
    for i in range(5): z = 5.6 - i * .16; b.tube([(-.9 + i * .1, -.62 - i * .05, z), (0, -.82 - i * .05, z - .1), (.9 - i * .1, -.62 - i * .05, z)], [.10] * 3, '#5fa8ec', n=6, sub=2)
    return [b]

@modele
def virage(): # mur de glace courbe : le glacon entre par +Z (vers -Y ici) et ressort par +X, ou l'inverse
    b = P('mur'); n = 9
    for i in range(n):
        a = math.pi + (i + .5) / n * math.pi / 2; x, z = 1.2 + 2.9 * C(a), 1.2 + 2.9 * S(a); b.bloc((x, -z, .5), (.42, .56, 1.15 + .12 * (i % 2)), GLACE, bas=GLACEB, biseau=.10, bruit=.04, rot=(0, 0, -a))
        if i % 2: b.boule((x, -z, 1.10), (.26, .26, .10), NEIGE, bas='#c3cdfa', sub=2)
    p = P('socle'); p.tour((0, 0, -.12), [(1.9, 0), (1.85, .14), (1.7, .17), (.02, .17)], '#c9e4ff', bas='#5fa8ec', n=30)
    f = P('fleche'); pts = [(C(math.pi + k / 8 * math.pi / 2) * 1.25 + 1.25, -(S(math.pi + k / 8 * math.pi / 2) * 1.25 + 1.25), .06) for k in range(9)]; f.tube(pts, [(.13, .03)] * 9, '#ff6a3c', n=6, sub=2)
    for (x, y), (dx, dy) in ((pts[0][:2], (0, -1)), (pts[-1][:2], (1, 0))): f.tube([(x + dx * .05 + dy * .28, y + dy * .05 + dx * .28, .06), (x + dx * .38, y + dy * .38, .06), (x + dx * .05 - dy * .28, y + dy * .05 - dx * .28, .06)], [(.10, .03)] * 3, '#ff6a3c', n=6, sub=1)
    return [b, p, f]

import glob, os   # les terres suivantes ont chacune leur fichier : modeles_<terre>_<sujet>.py
for f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'modeles_*.py'))): exec(compile(open(f, encoding='utf8').read(), f, 'exec'))
for nom, f in M.items():
    if not SEULS or nom in SEULS: ecrire(nom, f())
