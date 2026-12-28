class_name Chant
# Le chant du desert : une seule passe par pas de physique, avant tous les objets. Chanteurs, puis os et echines de proche en proche, puis tout ce qui ecoute.
const VOIX := 3.0; const CONTACT := 1.4; const PERDU := 1.8   # portee d'une voix ; un os en touche un autre ; il le lache
static func plat(v: Vector3) -> Vector2: return Vector2(v.x, v.z)
static func sur_ligne(p: Vector2, l: Array) -> Vector2: # le point de la ligne le plus proche de p
	var mieux := plat(l[0]); var r := 1e9
	for i in l.size() - 1:
		var q := Geometry2D.get_closest_point_to_segment(p, plat(l[i]), plat(l[i + 1])); var e := q.distance_to(p); if e < r: r = e; mieux = q
	return mieux
static func ecart_lignes(a: Array, b: Array) -> float:
	var r := 1e9
	for i in a.size() - 1: for j in b.size() - 1: var q := Geometry2D.get_closest_points_between_segments(plat(a[i]), plat(a[i + 1]), plat(b[j]), plat(b[j + 1])); r = minf(r, q[0].distance_to(q[1]))
	return r
static func _lien(a: Node3D, b: Node3D, d: float, haut: float) -> bool: # contact a 1,4 m, perdu a 1,8 m
	var i := b.get_instance_id(); var ok := haut <= 1.2 and d <= (PERDU if a.liens.has(i) else CONTACT)
	if ok: a.liens[i] = true
	else: a.liens.erase(i)
	return ok
static func passe(m: Node3D, dt: float) -> void:
	var arbre := m.get_tree(); var chanteurs := arbre.get_nodes_in_group("chanteurs"); var os := arbre.get_nodes_in_group("conducteurs"); var ecoutent := arbre.get_nodes_in_group("ecoutent")
	if chanteurs.is_empty() and os.is_empty() and ecoutent.is_empty(): return
	for c in chanteurs: c.sentir(dt)
	var voix := chanteurs.filter(func(c: Node3D) -> bool: return c.chante); var file: Array = []; var tenus: Array = []
	for o in os:
		var l: Array = o.ligne(); var ok := false; var r := VOIX
		for v in voix:
			var p := plat(v.global_position); var q := sur_ligne(p, l); var e := q.distance_to(p)
			if e <= r and absf(v.global_position.y - o.global_position.y) <= 3.0: r = e; ok = true; o.source = Vector3(q.x, o.global_position.y, q.y)
		if ok: file.append(o); tenus.append(o)
	while not file.is_empty():
		var a: Node3D = file.pop_front(); var la: Array = a.ligne()
		for o in os:
			if o in tenus or o == a: continue
			var lo: Array = o.ligne(); if not _lien(a, o, ecart_lignes(la, lo), absf(a.global_position.y - o.global_position.y)): continue
			var q := sur_ligne(sur_ligne(plat(o.global_position), la), lo); o.source = Vector3(q.x, o.global_position.y, q.y); tenus.append(o); file.append(o)
	for o in os: var c: bool = o in tenus; if c != o.chante: o.chante = c; o.sonner()
	var ou: Array[Vector2] = []; for v in voix: ou.append(plat(v.global_position))
	for x in ecoutent:
		var ok := false; var r := VOIX; var de := Vector3.ZERO; var ici := plat(x.global_position)
		var loin: float = VOIX + (x.d.r if x.d.has("r") else (Vector2(x.d.t.x, x.d.t.y).length() / 2.0 if x.d.has("t") else 6.0)); loin *= loin   # trop loin de toute facon : on ne mesure pas
		for k in voix.size():
			if ou[k].distance_squared_to(ici) > loin: continue
			var v: Node3D = voix[k]; var e: float = x.loin_de(plat(v.global_position)); if e <= r and absf(v.global_position.y - x.global_position.y) <= 3.0: r = e; ok = true; de = v.global_position
		for o in tenus:
			if sur_ligne(ici, o.ligne()).distance_squared_to(ici) > loin: o.liens.erase(x.get_instance_id()); continue
			var q: Vector2 = x.pres_de(o.ligne()); var e: float = x.loin_de(q); if _lien(o, x, e, absf(o.global_position.y - x.global_position.y)) and not ok: ok = true; de = Vector3(q.x, x.global_position.y, q.y)
		x.entendre(ok, de, dt)
