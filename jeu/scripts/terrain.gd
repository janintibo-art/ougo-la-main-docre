class_name Terrain
# Relief d'une region, fabrique a partir d'une liste de formes simples (voir scripts/regions).
static var bruit: FastNoiseLite

static func touffe(p: Vector2) -> float: # ou poussent les roseaux
	if bruit == null: bruit = FastNoiseLite.new(); bruit.frequency = 0.13; bruit.seed = 5
	return bruit.get_noise_2d(p.x * 0.7 + 300, p.y * 0.7)
static func _dans(d: float, bord: float) -> float: return 1.0 - smoothstep(-bord, bord, d)
static func _seg(p: Vector2, a: Vector2, b: Vector2) -> Vector2: # distance, avancement
	var ab := b - a; var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0); return Vector2(p.distance_to(a + ab * t), t)

static func generer(r: Dictionary) -> TerrainCuit:
	bruit = FastNoiseLite.new(); bruit.frequency = 0.13; bruit.seed = 5
	var T: float = r.taille; var pas: float = r.pas; var n := int(T / pas) + 1
	var H := PackedFloat32Array(); H.resize(n * n); var C := PackedColorArray(); C.resize(n * n)
	var lh := []; lh.resize(n); var lc := []; lc.resize(n)   # une tache par ligne, sur tous les coeurs
	var g := WorkerThreadPool.add_group_task(func(j: int) -> void: _ligne(r, j, n, pas, T, lh, lc), n, 12); WorkerThreadPool.wait_for_group_task_completion(g)
	for j in n:
		for i in n: H[j * n + i] = lh[j][i]; C[j * n + i] = lc[j][i]
	var cuit := TerrainCuit.new(); cuit.n = n; cuit.pas = pas; cuit.taille = T; cuit.hauteurs = H; cuit.masque = C
	# maillage en carres pour n'afficher que ce qu'on voit
	var m := 40; var k := int((n - 1) / float(m))
	for cj in k:
		for ci in k:
			var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var ix := PackedInt32Array()
			for j in m + 1:
				for i in m + 1:
					var x := ci * m + i; var z := cj * m + j; var q := z * n + x
					vs.append(Vector3(x * pas - T / 2, H[q], z * pas - T / 2)); cs.append(C[q])
					var gx := H[z * n + mini(x + 1, n - 1)] - H[z * n + maxi(x - 1, 0)]; var gz := H[mini(z + 1, n - 1) * n + x] - H[maxi(z - 1, 0) * n + x]
					ns.append(Vector3(-gx, 2 * pas, -gz).normalized())
			for j in m:
				for i in m:
					var a := j * (m + 1) + i; var b := a + 1; var c := a + m + 1; var d: float = c + 1
					if absf(vs[a].y - vs[d].y) < absf(vs[b].y - vs[c].y): ix.append_array([a, b, d, a, d, c])
					else: ix.append_array([a, b, c, b, d, c])
			var t := []; t.resize(Mesh.ARRAY_MAX); t[Mesh.ARRAY_VERTEX] = vs; t[Mesh.ARRAY_NORMAL] = ns; t[Mesh.ARRAY_COLOR] = cs; t[Mesh.ARRAY_INDEX] = ix
			var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t); cuit.morceaux.append(am)
	return cuit

static func _ligne(r: Dictionary, j: int, n: int, pas: float, T: float, lh: Array, lc: Array) -> void:
	var hs := PackedFloat32Array(); hs.resize(n); var cs := PackedColorArray(); cs.resize(n)
	for i in n:
		var p := Vector2(i * pas - T / 2, j * pas - T / 2)
		var w := bruit.get_noise_2dv(p); var w2 := bruit.get_noise_2d(p.x * 2.5 + 50, p.y * 2.5); var o := (w + w2 * 0.4) * 1.5
		var h: float = r.get("base", 0.0) + bruit.get_noise_2d(p.x * 0.35, p.y * 0.35 + 90) * float(r.get("houle", 0.35)); var chemin := 0.0; var sable := 0.0; var glace := 0.0
		for f in r.formes:
			match f[0]:
				"plateau": # centre, rayon, hauteur
					var d: float = p.distance_to(f[1]) - f[2] + o
					if d < 2.0: h = lerpf(h, f[3] + w2 * 0.12, _dans(d, 0.45))
				"fosse":   # comme un plateau, mais au contour regulier
					var d: float = p.distance_to(f[1]) - f[2] + o * 0.25
					if d < 2.0: h = lerpf(h, f[3] + w2 * 0.06, _dans(d, 0.45))
				"boite":   # centre, demi-tailles, hauteur
					var q: Vector2 = (p - f[1]).abs() - f[2]; var d: float = Vector2(maxf(q.x, 0), maxf(q.y, 0)).length() + minf(maxf(q.x, q.y), 0) + o
					if d < 2.0: h = lerpf(h, f[3] + w * 0.5, _dans(d, 0.45))
				"anneau":  # centre, rayon, demi-epaisseur, hauteur, angle de la breche, demi-ouverture : un recif rond, la breche affleure sous l'eau
					var v: Vector2 = p - f[1]; var d: float = absf(v.length() - f[2]) - f[3] + o * 0.18
					if d < 2.0: var e := absf(angle_difference(v.angle(), f[5])); h = lerpf(h, lerpf(-1.3, f[4] + w * 0.5, smoothstep(f[6] - 0.03, f[6] + 0.05, e)), _dans(d, 0.4))
				"couloir": # de, a, demi-largeur, hauteur
					var d: float = _seg(p, f[1], f[2]).x - f[3] + o * 0.08
					if d < 2.0: h = lerpf(h, f[4], _dans(d, 0.35))
				"aire":    # centre, demi-tailles, hauteur : un sol parfaitement plat, aux bords nets
					var q: Vector2 = (p - f[1]).abs() - f[2]; var d: float = Vector2(maxf(q.x, 0), maxf(q.y, 0)).length() + minf(maxf(q.x, q.y), 0)
					if d < 1.0: h = lerpf(h, f[3], _dans(d, 0.35))
				"dune":    # de, a, demi-largeur, hauteur : une grosse bosse douce
					var s := _seg(p, f[1], f[2]); h += f[4] * pow(maxf(0.0, 1.0 - smoothstep(0.0, f[3] + 1.5, s.x + o * 0.5)), 1.3)
				"rampe":   # de, hauteur, a, hauteur, demi-largeur
					var s := _seg(p, f[1], f[3])
					if s.x < f[5] + 2.0: h = lerpf(h, lerpf(f[2], f[4], s.y), _dans(s.x - f[5] + o * 0.2, 0.6))
				"piste":   # points (x, hauteur, z), demi-largeur : une pente en plusieurs morceaux, sans marche entre eux
					var d: float = 1e9; var hp := 0.0
					for k in f[1].size() - 1:
						var a: Vector3 = f[1][k]; var b: Vector3 = f[1][k + 1]; var s := _seg(p, Vector2(a.x, a.z), Vector2(b.x, b.z)); if s.x < d: d = s.x; hp = lerpf(a.y, b.y, s.y)
					d += -f[2] + o * 0.2
					if d < 2.0: h = lerpf(h, hp, _dans(d, 0.5))
				"riviere": # points, demi-largeur, fond
					var d: float = 1e9
					for k in f[1].size() - 1: d = minf(d, _seg(p, f[1][k], f[1][k + 1]).x)
					d += -f[2] + o * 0.6
					if d < 4.0: h = lerpf(h, f[3], 1.0 - smoothstep(-1.5, 0.7, d)); sable = maxf(sable, 1.0 - smoothstep(0.6, 3.0, d))
				"ravin":   # points, demi-largeur, fond : comme une riviere, mais aux bords abrupts et sans sable
					var d: float = 1e9
					for k in f[1].size() - 1: d = minf(d, _seg(p, f[1][k], f[1][k + 1]).x)
					d += -f[2] + o * 0.3
					if d < 2.0: h = lerpf(h, f[3], _dans(d, 0.5))
				"lac":
					var d: float = p.distance_to(f[1]) - f[2] + o
					if d < 4.0: h = lerpf(h, f[3], 1.0 - smoothstep(-1.8, 0.7, d)); sable = maxf(sable, 1.0 - smoothstep(0.6, 3.0, d))
				"glace":   # centre, rayon, hauteur : un lac gele, bien plat
					var d: float = p.distance_to(f[1]) - f[2] + o * 0.12
					if d < 2.0: h = lerpf(h, f[3], _dans(d, 0.7)); glace = maxf(glace, 1.0 - smoothstep(-0.7, -0.3, d))
				"gel":     # points, demi-largeur : la pente gele, sans changer sa hauteur
					for k in f[1].size() - 1: glace = maxf(glace, 1.0 - smoothstep(-0.25, 0.25, _seg(p, f[1][k], f[1][k + 1]).x - f[2] + o * 0.12))
				"chemin":
					for k in f[1].size() - 1: chemin = maxf(chemin, 1.0 - smoothstep(f[2] - 0.8, f[2] + 0.8, _seg(p, f[1][k], f[1][k + 1]).x + o * 0.4))
				"place": chemin = maxf(chemin, 1.0 - smoothstep(f[2] - 0.8, f[2] + 0.8, p.distance_to(f[1]) + o * 0.5))
		hs[i] = h; cs[i] = Color(chemin, sable if h < 0.6 else 0.0, clampf((h - 1.0) * 0.12, 0, 1), 1.0 - glace)
	lh[j] = hs; lc[j] = cs
