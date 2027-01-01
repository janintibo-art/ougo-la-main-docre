extends Node
# Cherche partout ou la vue est mal placee : -- vallee marais ... (avec faux_casque : la maquette du casque). Regarde depuis les endroits etroits de chaque lieu, dans douze directions
var j: Jeu
func _ready() -> void:
	Etat.fichier = "user://regard_%d.json" % OS.get_process_id(); AudioServer.set_bus_mute(0, true); j = load("res://jeu.tscn").instantiate(); add_child(j); for i in 5: await get_tree().physics_frame
	for a in OS.get_cmdline_user_args(): await _un(a)
	get_tree().quit()
func _lieu(n: String) -> void:
	Etat.neuf(); j.charger(n); j.hud.ecran = ""; j.hud.lignes = []; j.joue = true; get_tree().paused = false; for i in 4: await get_tree().physics_frame
	var m := j.monde; var h := j.heros; var w := m.get_world_3d().direct_space_state; var T: float = m.d.get("taille", 160.0) / 2.0 - 3.0; var pts := []; var cap := CapsuleShape3D.new(); cap.radius = 0.45; cap.height = 1.5
	h.process_mode = PROCESS_MODE_DISABLED; var x := -T; var vu := {}; var file: Array[Vector2i] = []   # seulement ou Ougo peut aller : on s'etend depuis les portes et les choses a voir
	for o in m.d.objets: if o.get("p") is Vector2: file.append(Vector2i((o.p / 1.5).round()))
	while file:
		var c: Vector2i = file.pop_back(); if vu.has(c): continue
		vu[c] = true; var y0 := m.hauteur(c.x * 1.5, c.y * 1.5)
		for v: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: var e := c + v; if absi(e.x) * 1.5 < T and absi(e.y) * 1.5 < T and not vu.has(e) and absf(m.hauteur(e.x * 1.5, e.y * 1.5) - y0) < 1.6: file.append(e)
	while x < T:
		var z := -T
		while z < T:
			var p := Vector3(x, m.hauteur(x, z), z); z += 1.5
			if not vu.has(Vector2i(roundi(p.x / 1.5), roundi(p.z / 1.5))): continue
			if p.y < m.eau and not m.lagon or p.y > 14.0 or absf(m.hauteur(x + 0.5, p.z) - p.y) > 0.5 or absf(m.hauteur(x, p.z + 0.5) - p.y) > 0.5: continue
			var q := PhysicsShapeQueryParameters3D.new(); q.shape = cap; q.transform.origin = p + Vector3.UP * 1.0; q.collision_mask = 1; if not w.intersect_shape(q, 1).is_empty(): continue
			var murs := 0
			for i in 12: var v := Vector3(sin(i * TAU / 12), 0, cos(i * TAU / 12)); if not w.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.6, p + Vector3.UP * 1.6 + v * 4.0, 1)).is_empty(): murs += 1
			if murs >= 3: pts.append(p)
		x += 1.5
	var pas := maxi(1, pts.size() / 160); var vus := 0; var terre := []; var choses := {}; var haut := 0; var k := 0
	while k < pts.size():
		var p: Vector3 = pts[k]; k += pas; h.global_position = p
		for i in 12:
			var a := i * TAU / 12; var c: Vector3
			if j.vr: j.vr.cap = a; c = j.vr._voulu()
			else:
				j.pivot = p + Vector3.UP * 1.1; j.lacet = a; j.tangage = -0.62; j.hausse = 0.0; j.leve = 0.0; for r in 3: j._camera(5.0)
				c = j.cam.global_position
			vus += 1; if c.y - p.y > 7.5: haut += 1
			if m.hauteur(c.x, c.z) + 0.05 > c.y: terre.append([p.snapped(Vector3.ONE * 0.1), i])
			var t := w.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.3, c, 1))
			if not t.is_empty():
				var o: Object = t.collider; var nom := "terrain" if o == m.terre else "decor"
				var q: Node = o
				while q and q != m:
					if q is Mecanisme: nom = str(q.d.g); break
					q = q.get_parent()
				if nom == "decor": var g := _modele(t.position); nom = g
				if not choses.has(nom): choses[nom] = [0, p.snapped(Vector3.ONE * 0.1), i]
				choses[nom][0] += 1
	var l := choses.keys(); l.sort_custom(func(a: String, b: String) -> bool: return choses[a][0] > choses[b][0]); var s := ""
	for q in l.slice(0, 9): s += "  %s %d %s" % [q, choses[q][0], choses[q].slice(1)]
	print("REGARD %s : %d endroits etroits, %d vues ; dans le sol %d %s ; trop haut %d ; caché :%s" % [n, pts.size(), vus, terre.size(), terre.slice(0, 3), haut, s])
func _modele(p: Vector3) -> String: # le modele dont la boite contient ce point
	var mieux := "decor"; var v := 1e9
	for g: Node in j.monde.find_children("*", "GeometryInstance3D", true, false):
		var l := []
		if g is MultiMeshInstance3D and g.multimesh:
			for q in g.multimesh.instance_count: l.append((g.global_transform * g.multimesh.get_instance_transform(q)) * g.multimesh.mesh.get_aabb())
		elif g is MeshInstance3D and g.mesh: l.append(g.global_transform * g.get_aabb())
		for b: AABB in l: if b.grow(0.15).has_point(p) and b.get_volume() < v: v = b.get_volume(); mieux = ("*" if g.is_in_group("ouvrables") else "") + str(g.get_meta("modele", g.name if not g is MultiMeshInstance3D else g.multimesh.mesh.resource_name))
	return mieux
func _photo(a: PackedStringArray) -> void: # lieu:x:z:direction (0 a 11), avec une fenetre : captures/regard_<lieu>_<x>_<z>.jpg
	Etat.neuf(); j.charger(a[0]); j.hud.ecran = ""; j.hud.lignes = []; j.joue = true; get_tree().paused = false; var p := Vector3(float(a[1]), 0, float(a[2])); p.y = j.monde.hauteur(p.x, p.z) + 0.05; j.heros.global_position = p; j.heros.bloque = true; j.lacet = int(a[3]) * TAU / 12; j.tangage = -0.62; j.pivot = p + Vector3.UP
	for i in 70: j.hud.lignes = []; await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://../captures/regard_%s_%s_%s.jpg" % [a[0], a[1], a[2]], 0.85)
func _un(a: String) -> void:
	if a.contains(":"): await _photo(a.split(":"))
	elif a != "faux_casque": await _lieu(a)
