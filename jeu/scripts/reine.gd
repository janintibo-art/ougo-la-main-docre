class_name Reine extends Node3D
# Sa Majeste Castagnette, la Reine Scorpion : elle cherche ses petits et accourt vers chaque petite voix. Le sable qui danse la prend jusqu'au ventre ; quand il durcit, Ougo pose sa main. A la fin, c'est Ougo, le petit.
var m; var d: Dictionary; var id := "reine"; var portee := 3.8
var corps: Node3D; var t := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var centre := Vector3.ZERO; var fini := false; var dit := false; var etoiles: Node3D; var ombre: MeshInstance3D; var anneau: MultiMeshInstance3D
var enfonce := 0.0; var pas := 0.0; var pose_h := Vector3.ZERO; var calme := 0.0; var salve := 0.0; var balai := 0.0; var onde := -1.0; var frappe := false; var degoute := 0.0; var calin := {}; var cible := Vector3.ZERO; var cachee := 0.0; var petit: ObjetDesert; var siege: StaticBody3D; var penche := 0.0; var petits: Array = []; var bruit := 0.0
const SALLE := 15.5; const PRISE := 10.0; const NUQUE := Vector3(0, 1.86, 0.1)
const TIRE := [["G0", "D0", "G1"], ["D1", "G2", "D2"], ["G3", "D3"]]   # les chaussettes qui tombent a chaque main
func _ready() -> void:
	centre = global_position; add_to_group("interactif"); corps = Modele.creer("reine", 0.0, 0.035); add_child(corps); for n in corps.get_children(): n.set_meta("p", n.position)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 3.2; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.4; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.4; etoiles.add_child(o)
	ombre = MeshInstance3D.new(); ombre.top_level = true; var to := TorusMesh.new(); to.inner_radius = 1.38; to.outer_radius = 1.6; ombre.mesh = to; ombre.material_override = BulleBlanche.uni(Color("#ff4f8b")); ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ombre.visible = false; add_child(ombre)
	anneau = _perles(72, 0.35, Color("#ffb347")); anneau.visible = false
	for r: float in [8.0, 9.5]: # deux rangs de cailloux : ou se tenir, ou poser
		var c := _perles(int(r * 5.0), 0.11, Color("#fff3d6")); for i in c.multimesh.instance_count: var a := i * TAU / c.multimesh.instance_count; c.multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(sin(a) * r, 0.02, cos(a) * r)))
	siege = StaticBody3D.new(); siege.collision_layer = 0; siege.collision_mask = 0; var s := CollisionShape3D.new(); s.shape = Mecanisme.cylindre(1.0, 1.4); s.position.y = NUQUE.y - 0.7; siege.add_child(s); add_child(siege)
	fini = Etat.fait("reine"); coups = 3 if fini else 0; _couleur(); if fini: _famille()
func _perles(n: int, r: float, c: Color) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var b := SphereMesh.new(); b.radius = r; b.height = r * 2.0; b.radial_segments = 10; b.rings = 5; mm.mesh = b; mm.instance_count = n
	var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = BulleBlanche.uni(c); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.top_level = true; x.custom_aabb = AABB(Vector3(-17, -1, -17), Vector3(34, 3, 34)); add_child(x); x.global_position = centre; return x
func _couleur() -> void: # pattes et queue, puis le corps, enfin la tete
	for n in corps.get_children():
		if not n is MeshInstance3D: continue
		var nom := str(n.name)
		if nom.begins_with("chaussette"):
			var reste := true; for i in coups: if nom.trim_prefix("chaussette") in TIRE[i]: reste = false
			n.visible = reste
		else: Modele.param(n, "pale", 0.0 if coups >= 3 or (coups >= 1 and (nom.begins_with("patte") or nom in ["queue", "pompon"])) or (coups >= 2 and (nom in ["corps", "dos"] or nom.begins_with("pince"))) else 0.78)
func conseil() -> String:
	if etat == "prise": return "Le sable la tient ! Cours poser ta main d'ocre"
	if etat == "nuque": return "Pose la main sur son front"
	return ["Attire la Reine sur une mare : elle court après chaque petite voix", "Elle balaie les grillons trop proches. Fais venir le chant de plus loin, par un os", "Elle cherche son petit. Un petit, ça se blottit dans une coquille"][mini(coups, 2)]
func invite() -> String: return "Poser la main d'ocre !" if etat == "prise" else ("Poser la main sur son front" if etat == "nuque" else ("Faire un câlin à la Reine" if fini else ""))
func agir(h: Heros) -> void:
	if fini: Sons.jouer("reine_contente", global_position); m.eclaboussure(global_position + Vector3.UP * 2.0, Color("#ff8fb0")); return
	if not etat in ["prise", "nuque"]: return
	dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position)
	for i in 5: m.eclaboussure(global_position + Vector3(randf_range(-1.4, 1.4), 0.8 + randf() * 1.4, randf_range(-1.4, 1.4)), [Color("#ff8fb0"), Color("#b48cff")][i % 2])
	for c in TIRE[coups]: _voler(corps.get_node("chaussette" + c))
	coups += 1; _couleur(); etoiles.visible = false
	if coups >= 3:
		fini = true; etat = "libre"; Etat.vie = Etat.vie_max; Etat.change.emit(); Etat.faire("reine"); m.jeu.garder(); Sons.jouer("gagne", global_position); Sons.jouer("reine_contente", global_position); _famille(); m.boss_fini()
	elif coups == 1: etat = "retour"; Sons.jouer("reine", global_position); m.hud.toast("« Tiens, ça chatouille ! » Elle s'installe au milieu : plus de grillon trop près d'elle.")
	else: etat = "retour"; Sons.jouer("reine_triste", global_position); m.hud.toast("Elle se roule en boule. Elle n'est pas fâchée, elle est triste : elle cherche son tout-petit.")
func _voler(n: Node3D) -> void: # la chaussette s'envole
	var o := MeshInstance3D.new(); o.mesh = n.mesh; o.material_override = n.material_override; m.add_child(o); o.global_transform = n.global_transform; var w := o.create_tween(); w.tween_property(o, "position", o.position + Vector3(randf_range(-2, 2), 4.0, randf_range(-2, 2)), 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); w.parallel().tween_property(o, "rotation", Vector3(5, 7, 3), 1.1); w.tween_property(o, "scale", Vector3.ONE * 0.02, 0.3); w.tween_callback(o.queue_free)
func _famille() -> void: # les petits retrouves grimpent sur son dos
	for i in maxi(1, MecaDesert.scorpions()): var o := Modele.creer("scorpion"); corps.add_child(o); o.set_meta("p", Vector3(sin(i * 2.4) * 0.45, 1.86, -0.1 - 0.28 * i)); o.position = o.get_meta("p"); petits.append(o); Modele.pop(o)

# ------------------------------------------------------------ ce qui l'attire
func _plat(p: Vector3) -> float: return Chant.plat(p - global_position).length()
func _du_centre(p: Vector3) -> float: return Chant.plat(p - centre).length()
func _mare_ici() -> MecaDesert:
	for x in get_tree().get_nodes_in_group("mares"): if x.dans(global_position) and _du_centre(x.global_position) < SALLE: return x
	return null
func _appel() -> Variant: # le chant le plus proche ; si une mare danse, son milieu
	var r := 18.0; var ou: Variant = null
	for x in get_tree().get_nodes_in_group("mares"): if x.danse and _du_centre(x.global_position) < SALLE and _plat(x.global_position) < r: r = _plat(x.global_position); ou = x.global_position
	if ou != null: return ou
	for g in _grillons(SALLE): if g.chante and not calin.has(g.get_instance_id()) and _plat(g.global_position) < r: r = _plat(g.global_position); ou = g.global_position
	return ou
func _grillons(r: float) -> Array: return m.heros.copies.filter(func(o: Variant) -> bool: return is_instance_valid(o) and o is ObjetDesert and o.id == "grillon" and not o.mort and _du_centre(o.global_position) < r)
func _marcher(p: Vector3, v: float, dt: float) -> float: # renvoie ce qui reste a faire
	var q := Chant.plat(p - global_position); var l := q.length(); if l < 0.05: return l
	var n := Chant.plat(global_position) + q / l * minf(l, v * dt); n = Chant.plat(centre) + (n - Chant.plat(centre)).limit_length(12.6); global_position = Vector3(n.x, m.hauteur(n.x, n.y), n.y); pas += v * dt * 3.0
	corps.rotation.y = rotate_toward(corps.rotation.y, atan2(q.x, q.y), 5.0 * dt); return l
func _face(p: Vector3, v: float) -> void: var q := p - global_position; if Vector2(q.x, q.z).length() > 0.3: corps.rotation.y = rotate_toward(corps.rotation.y, atan2(q.x, q.z), v)
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; degoute = maxf(0.0, degoute - dt); var h: Heros = m.heros; var ph := h.global_position; var loin := _du_centre(ph); var cache: bool = h.monture is ObjetDesert
	calme = 0.0 if Chant.plat(ph - pose_h).length() > 0.05 else calme + dt; if calme == 0.0: pose_h = ph
	cachee = cachee + dt if cache else 0.0; var mare := _mare_ici(); if etat in ["guette", "pince", "signe", "calin"] and coups < 2: _sable(mare)
	match etat:
		"dort": if not fini and loin < SALLE - 1.5: etat = "guette"; chrono = 1.5; Sons.jouer("reine", global_position); Sons.musique("reine"); m.hud.toast("La Reine Scorpion ! Elle a perdu quelqu'un, et elle ne sent plus rien sous ses chaussettes.")
		"guette":
			if coups == 0: _chercher(dt, ph, cache)
			elif coups == 1: _gronder(dt, ph)
			else: _pleurer(dt, ph)
		"pince": # pinces levees, un rond par terre, puis elle pince le nez
			_face(cible, 3.0 * dt)
			if chrono <= 0.0: Sons.jouer("pompon", global_position); m.poussiere(cible); if ombre.visible and Chant.plat(ph - cible).length() < 1.6 and ph.y < cible.y + 1.6: h.blesser(1, global_position)
			if chrono <= 0.0: ombre.visible = false; etat = "guette"; chrono = 1.7
		"calin": if chrono <= 0.0: etat = "guette"; chrono = 1.0; Sons.jouer("reine_triste", global_position, 0.8)
		"signe": # pattes avant levees, puis l'anneau de sable
			_face(ph, 2.5 * dt); if chrono <= 0.0: etat = "guette"; chrono = 4.5; onde = 1.6; frappe = false; Sons.jouer("anneau", global_position); m.poussiere(global_position)
		"enlisee": # le sable danse encore : elle attend
			enfonce = minf(1.0, enfonce + dt)
			if mare == null or (chrono <= 0.0 and enfonce >= 1.0): degoute = 5.0; etat = "guette"; chrono = 1.0
			elif not mare.danse:
				if enfonce > 0.5: etat = "prise"; chrono = PRISE; etoiles.visible = true; ombre.visible = false; Sons.jouer("reine", global_position, 1.0, 1.2); m.hud.toast("Le sable a durci : elle est prise ! Cours poser ta main d'ocre !")
				else: etat = "guette"; chrono = 0.6
		"prise": enfonce = minf(1.0, enfonce + dt); etoiles.rotation.y = t * 3.0; if chrono <= 0.0: etoiles.visible = false; etat = "guette"; chrono = 1.6; degoute = 2.5
		"retour": onde = -1.0; if _marcher(centre, 4.0, dt) < 0.2: etat = "guette"; chrono = 2.0
		"vient": # elle a vu une toute petite coquille
			if not cache: _sursaut()
			elif _marcher(ph, 2.0, dt) < 2.1 or _du_centre(global_position) > 12.5: etat = "penche"; chrono = 1.0; petit = h.monture; Sons.jouer("reine_contente", global_position, 0.8)
		"penche":
			if not cache: _sursaut()
			elif chrono <= 0.0: etat = "porte"; chrono = 1.6; cible = petit.global_position; petit.set_physics_process(false)
		"porte": # elle le pose sur son dos, comme font les vraies mamans scorpions
			if not is_instance_valid(petit) or h.monture != petit: _sursaut()
			else:
				var k := smoothstep(0.0, 1.0, clampf(1.0 - chrono / 1.6, 0.0, 1.0)); petit.global_position = cible.lerp(_nuque(), k) + Vector3.UP * sin(k * PI) * 0.7
				if k >= 1.0: siege.collision_layer = 1; siege.rotation.y = corps.rotation.y; var p := petit; petit = null; h.sortir_coquille(); m.heros.copies.erase(p); p.effacer(); h.global_position = _nuque() + Vector3.UP * 0.08; h.velocity = Vector3.ZERO; etat = "nuque"; m.hud.toast("Elle voit bien que ce n'est pas son petit. Elle le serre quand même.")
		"nuque": if ph.y < global_position.y + 1.0 or _plat(ph) > 2.2: _sursaut()
	if not etat in ["enlisee", "prise"]: enfonce = move_toward(enfonce, 0.0, dt * 1.5)
	if etat != "nuque": siege.collision_layer = 0
	_anneler(dt, h); if etat in ["guette", "signe"] and coups == 1: _balayer(dt)
	var v := Chant.plat(ph - global_position); if not cache and not etat in ["nuque", "porte", "prise"] and v.length() < 1.5 and ph.y < global_position.y + 1.7 and not fini: v = v.normalized() if v.length() > 0.05 else Vector2(0, 1); h.move_and_collide(Vector3(v.x, 0, v.y) * dt * 5.0)
	if loin > 23.0 and not fini and etat != "dort":
		etat = "dort"; coups = 0; enfonce = 0.0; onde = -1.0; balai = 0.0; _couleur(); etoiles.visible = false; ombre.visible = false; global_position = centre; Sons.musique(m.d.musique); if dit: dit = false; m.hud.toast("La Reine remet ses chaussettes et reblanchit. Il faudra recommencer.")
	_posture(dt)
func _nuque() -> Vector3: return global_position + corps.global_basis.orthonormalized() * NUQUE
func _sursaut() -> void:
	if is_instance_valid(petit): petit.set_physics_process(true)
	petit = null; etat = "retour"; siege.collision_layer = 0; Sons.jouer("reine", global_position, 0.9, 1.3); m.hud.toast("Oh ! Elle sursaute et retourne au milieu.")
func _sable(mare: MecaDesert) -> void:
	if mare and mare.danse and degoute <= 0.0 and (_grillons(8.0).is_empty() if coups == 1 else _plat(mare.global_position) < 2.2): etat = "enlisee"; chrono = 8.0; ombre.visible = false; Sons.jouer("sable", global_position); m.astuce("reine_sable", "Elle s'enfonce ! Mais tant que ça chante, le sable reste mou.")
func _chercher(dt: float, ph: Vector3, cache: bool) -> void: # 1 : « un petit ? »
	var ou: Variant = _appel() if degoute <= 0.0 else null
	if ou != null:
		if _marcher(ou, 4.0, dt) < (0.3 if m.danse_en(ou) else 1.3) or (_du_centre(global_position) > 12.5 and _plat(ou) < 3.2):
			for g in _grillons(SALLE): if _plat(g.global_position) < (3.2 if _du_centre(global_position) > 12.5 else 1.8): calin[g.get_instance_id()] = true
			etat = "calin"; chrono = 1.6; Sons.jouer("reine", global_position, 0.8, 1.1)
		return
	if cache or calme > 1.0 or _du_centre(ph) > SALLE: _face(centre + Vector3(sin(t * 0.5), 0, cos(t * 0.5)) * 9.0, 0.8 * dt); return   # elle l'a perdu
	if _plat(ph) > 3.0: _marcher(ph, 2.6, dt)
	else: _face(ph, 3.0 * dt)
	if _plat(ph) < 3.6 and chrono <= 0.0: etat = "pince"; chrono = 0.9; cible = Vector3(ph.x, m.hauteur(ph.x, ph.z), ph.z); ombre.visible = true; ombre.global_position = cible + Vector3.UP * 0.08; Sons.jouer("reine", global_position, 0.7, 1.4)
func _gronder(dt: float, ph: Vector3) -> void: # 2 : au milieu, elle tape des pattes
	if Chant.plat(centre - global_position).length() > 0.1: _marcher(centre, 4.0, dt); return
	_face(ph, 2.0 * dt); if chrono <= 0.0 and _du_centre(ph) < SALLE: etat = "signe"; chrono = 1.2; Sons.jouer("reine", global_position, 0.8, 0.8)
func _balayer(dt: float) -> void:
	var l := _grillons(8.0)
	if balai > 0.0:
		balai -= dt; if balai <= 0.0: Sons.jouer("pompon", global_position); if not l.is_empty(): m.astuce("reine_balai", "Pof ! Pas de grillon entre elle et les cailloux. Mais un os porte la voix plus loin.")
		if balai <= 0.0: for g in l: m.eclaboussure(g.global_position, Color("#ff8fb0"), 10); m.heros.copies.erase(g); g.effacer()
	elif not l.is_empty(): balai = 0.8
func _anneler(dt: float, h: Heros) -> void:
	anneau.visible = onde > 0.0; if onde <= 0.0: return
	onde += 5.0 * dt; var n := anneau.multimesh.instance_count; var gros := 1.0 - smoothstep(SALLE - 1.5, SALLE, onde)
	for i in n: var a := i * TAU / n; anneau.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled_local(Vector3(maxf(0.6, onde * TAU / n / 0.6), gros, 0.8)), Vector3(sin(a) * onde, 0.0, cos(a) * onde)))
	if not frappe and absf(_du_centre(h.global_position) - onde) < 0.32 and h.global_position.y < centre.y + 0.35: frappe = true; h.blesser(1, centre)
	if onde > SALLE: onde = -1.0
func _pleurer(dt: float, ph: Vector3) -> void: # 3 : elle attend son tout-petit
	if Chant.plat(centre - global_position).length() > 0.1: _marcher(centre, 3.0, dt); return
	bruit -= dt; if bruit <= 0.0: bruit = 5.0; Sons.jouer("reine_triste", global_position, 0.8); m.eclaboussure(global_position + corps.basis.z * 1.8 + Vector3.UP, Color("#8fd8ff"), 6)
	if cachee > 1.5 and _du_centre(ph) < 17.0: etat = "vient"; Sons.jouer("reine", global_position, 1.0, 1.2); m.hud.toast("« Hmm ? Une toute petite coquille ? » Elle dresse la tête. Ne bouge pas !")
	elif cachee <= 0.0 and _plat(ph) < 5.0: _face(global_position * 2.0 - ph, 2.0 * dt)

func _posture(dt: float) -> void:
	var q := 1.0 - exp(-8.0 * dt); var boule := etat == "dort" or (coups == 2 and etat == "guette"); penche = lerpf(penche, 0.35 if etat == "penche" else 0.0, q)
	corps.position.y = lerpf(corps.position.y, -0.95 * enfonce - (0.45 if boule or fini or etat == "nuque" else 0.0), q) + sin(t * 1.6) * 0.004; corps.rotation.x = lerpf(corps.rotation.x, penche - (0.16 if etat == "signe" else 0.0), q); corps.rotation.z = sin(t * 14.0) * 0.03 * float(etat == "enlisee")
	corps.get_node("eveil").visible = fini or etat in ["nuque", "porte", "penche"]; corps.get_node("dort").visible = not corps.get_node("eveil").visible; var marche := float(etat in ["guette", "retour", "vient"]); var rouge := etat == "pince" or etat == "signe" or balai > 0.0; Modele.param(corps.get_node("pompon"), "couleur", Color("#ff5a5a") if rouge else Color.WHITE)
	for n in corps.get_children():
		if not n.has_meta("p"): continue
		var nom := str(n.name); var p: Vector3 = n.get_meta("p")
		if nom.begins_with("patte") or nom.begins_with("chaussette"):
			var i := int(nom.right(1)); var g := "G" in nom; var lever := sin(pas * 2.0 + i * PI + (PI if g else 0.0)) * marche; n.rotation.x = lerpf(n.rotation.x, 0.25 * lever - (0.9 if etat == "signe" and i == 0 else 0.0), q); n.position = p + Vector3(0, 0.08 * maxf(0.0, lever), 0); n.rotation.z = lerpf(n.rotation.z, (0.7 if g else -0.7) if boule or fini or etat == "nuque" else 0.0, q)
		elif nom.begins_with("pince"): n.rotation.x = lerpf(n.rotation.x, -0.9 if etat == "pince" else (0.3 if boule else (-0.5 if etat == "porte" else sin(t * 2.0) * 0.06)), q); n.rotation.y = lerpf(n.rotation.y, (-0.7 if nom == "pinceG" else 0.7) * float(boule or etat in ["calin", "porte", "nuque"]), q)
		elif nom in ["tete", "dort", "eveil", "couronne"]: n.position = p + Vector3(0, sin(t * 1.6) * 0.03, 0); n.rotation.x = lerpf(n.rotation.x, 0.3 if boule else 0.0, q)
		elif nom == "queue": n.rotation.z = sin(t * 1.4) * 0.12
		elif nom == "pompon": n.position = p + Vector3(-sin(t * 1.4) * 0.25, 0, 0); n.scale = Vector3.ONE * (1.0 + 0.25 * float(rouge) * absf(sin(t * 12.0)))
		elif n in petits: n.position = p + Vector3.UP * absf(sin(t * 4.0 + p.z * 9.0)) * 0.1
