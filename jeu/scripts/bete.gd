class_name Bete extends CharacterBody3D
# Creature qui marche : amie peinte (raptounet, mammouton) ou Griffouille ennemie.
var m; var id := ""; var ami := true; var copie := true
var corps: Node3D; var t := 0.0; var pas := 0.0; var pv := 3; var mort := false; var gel := 0.0; var cible: Node3D; var elan := 0.0; var repos := 0.0; var maison := Vector3.ZERO; var but := Vector3.ZERO; var camp := ""; var garde := 12.0
var dirc := Vector3.FORWARD; var attaque := 0.0; var eveil := 0.0
func _ready() -> void:
	collision_layer = 8; collision_mask = 1 | 4; floor_max_angle = deg_to_rad(52); floor_snap_length = 0.4; t = randf() * 5.0; maison = global_position; but = maison
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.55 if id == "mammouton" else 0.32; s.height = 1.4 if id == "mammouton" else 1.0; c.shape = s; c.position.y = s.height / 2; add_child(c)
	corps = Modele.creer(id); add_child(corps); pv = {"griffouille": 2, "grimouche": 1, "grignote": 2, "roulaneige": 1, "boulepine": 2, "ebouriffe": 2}.get(id, 4); if id == "ebouriffe": Modele.param(corps, "couleur", Color("#b7aebb"))
	for n in corps.get_children(): n.set_meta("p", n.position)
	if ami: add_to_group("amis"); add_to_group("liable")
	else: add_to_group("ennemis")
	if id == "mammouton": add_to_group("poids"); elan = 1.15
	if copie: Modele.param(corps, "empreinte", 1.0)
	Modele.pop(corps); dirc = Vector3(sin(rotation.y), 0, cos(rotation.y)); corps.rotation.y = rotation.y; rotation.y = 0
func _physics_process(dt: float) -> void:
	if mort: return
	if id == "grimouche": _moustique(dt); return
	t += dt; gel = maxf(0, gel - dt); attaque = maxf(0, attaque - dt); repos = maxf(0, repos - dt)
	var v := Vector3.ZERO
	if gel <= 0.0: v = _amie(dt) if ami else _ennemie(dt)
	var h := Vector3(velocity.x, 0, velocity.z)
	if gel <= 0.0: h = h.move_toward(v, 30 * dt)
	else: h = h.move_toward(Vector3.ZERO, 14 * dt)
	velocity = Vector3(h.x, velocity.y - 22 * dt, h.z); move_and_slide()
	if v.length() > 0.3: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(v.x, v.z), 1 - exp(-10 * dt))
	pas += h.length() * dt * 3.2; var k := clampf(h.length() / 3.0, 0, 1)
	for n in corps.get_children():
		if n.name.begins_with("jambe"): n.rotation.x = sin(pas + (0.0 if n.name in ["jambeG", "jambeAG", "jambeRD"] else PI)) * 0.8 * k
		else: n.position = n.get_meta("p") + Vector3(0, absf(sin(pas)) * 0.08 * k + sin(t * 3) * 0.015, 0)
	if id == "boulepine": var n: Node3D = corps.get_node("corps"); n.rotation.x += h.length() * dt / 0.5
	if id == "roulaneige": var n: Node3D = corps.get_node("corps"); n.rotation.x = n.rotation.x + h.length() * dt / 0.5 if roule > 0.0 else lerp_angle(n.rotation.x, 0.0, minf(1.0, dt * 8.0)); n.rotation.z = sin(t * 40.0) * 0.10 * clampf(eveil, 0.0, 1.0) if roule <= 0.0 else 0.0
	if id == "grignote": for i in 4: var n: Node3D = corps.get_node("seg%d" % i); n.position = n.get_meta("p") + Vector3(sin(pas * 0.8 - i * 0.9) * 0.10 * k, absf(sin(pas * 0.8 - i * 0.9)) * 0.10 * k + sin(t * 3.0 - i) * 0.02, 0); n.rotation.x = -0.35 * sin(attaque * 9.0) if i == 0 and attaque > 0.0 else 0.0
	if id == "griffouille": corps.get_node("corps").rotation.z = sin(t * 7) * 0.08
	if global_position.y < m.eau - 1.0 and m.hauteur(global_position.x, global_position.z) < m.eau - 0.5:
		m.eclaboussure(global_position, m.goutte); if ami: effacer()
		elif id == "ebouriffe": _baigne()
		else: global_position = maison
func _moustique(dt: float) -> void: # vole vers Ougo ; toute lumiere proche le fait eclater
	t += dt; gel = maxf(0, gel - dt); attaque = maxf(0, attaque - dt); repos -= dt; var h: Heros = m.heros; var d := global_position.distance_to(h.global_position + Vector3.UP * 0.9); var v := Vector3.ZERO; var haut: float = maxf(m.eau, m.hauteur(global_position.x, global_position.z)) + 1.5
	for l in get_tree().get_nodes_in_group("lumiere"): if l is Objet and l.global_position.distance_to(global_position) < 3.0: toucher(1, l.global_position); return
	if maison.distance_to(h.global_position) < garde and d < 8.0 and not h.bloque:
		if eveil <= 0.0: eveil = 1.0; Sons.jouer("moustique", global_position)
		v = (h.global_position + Vector3.UP * 0.9 - global_position).normalized() * (3.0 if attaque <= 0.0 else -2.2)
		if d < 0.75 and attaque <= 0.0: attaque = 1.6; h.blesser(1, global_position)
	else:
		eveil = 0.0; if repos <= 0.0: repos = 2.5; but = maison + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 3.0
		v = (but - global_position).limit_length(1.4)
		v.y = (haut - global_position.y) * 2.0
	velocity = velocity.lerp(v, minf(1.0, dt * 4.0)); move_and_slide(); if Vector2(velocity.x, velocity.z).length() > 0.3: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(velocity.x, velocity.z), dt * 7.0)
	corps.position.y = sin(t * 5.0) * 0.12; corps.get_node("aileG").rotation.z = sin(t * 45.0) * 0.5; corps.get_node("aileD").rotation.z = -sin(t * 45.0) * 0.5
func _plus_pres(g: String, r: float) -> Node3D:
	var b: Node3D = null
	for o in get_tree().get_nodes_in_group(g):
		var d := global_position.distance_to(o.global_position)
		if d < r and absf(o.global_position.y - global_position.y) < 3.0: r = d; b = o
	return b
func _vers(p: Vector3, v: float) -> Vector3: var d := p - global_position; d.y = 0; return d.normalized() * v if d.length() > 0.1 else Vector3.ZERO
func _amie(dt: float) -> Vector3:
	var h: Heros = m.heros
	if h.lie == self and not h.inverse: return ((h.global_position + h.ecart - global_position) * Vector3(6, 0, 6)).limit_length(6.0)
	if id == "mammouton":
		var mur := _plus_pres("fissures", 11.0)
		if elan <= 0.0 and mur and repos <= 0.0: elan = 1.3; dirc = _vers(mur.global_position, 1.0)
		if elan > 0.0:
			elan -= dt
			for f in get_tree().get_nodes_in_group("fissures"): if f.global_position.distance_to(global_position) < 2.3: f.casser(); elan = 0.0; repos = 1.5; m.secousse(0.4)
			var g := _plus_pres("ennemis", 1.3)
			if g: g.toucher(2, global_position)
			if elan <= 0.0: repos = 2.0
			return dirc * 8.0
		return _suivre(h, 3.5, 3.0)
	cible = _plus_pres("ennemis", 13.0)
	if cible:
		if global_position.distance_to(cible.global_position) < 1.25 and attaque <= 0.0:
			attaque = 0.9; cible.toucher(1, global_position); Sons.jouer("croc", global_position); velocity.y = 4.0
		return _vers(cible.global_position, 5.2 if attaque <= 0.35 else 1.0)
	return _suivre(h, 2.6, 4.8)
func _suivre(h: Heros, r: float, v: float) -> Vector3: return _vers(h.global_position, v) if global_position.distance_to(h.global_position) > r else Vector3.ZERO
var mord := 0.0; var roule := 0.0
func _rouler(dt: float) -> Vector3: # le Roulaneige tremble, puis fonce tout droit ; un bloc ou un mur le fait eclater
	var h: Heros = m.heros; var v := h.global_position - global_position; v.y = 0.0
	for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 1.7: toucher(9, f.global_position); return Vector3.ZERO
	if roule > 0.0:
		roule -= dt; if v.length() < 1.05 and absf(h.global_position.y - global_position.y) < 1.2 and attaque <= 0.0: attaque = 1.4; h.blesser(1, global_position)
		if is_on_wall() and Vector2(velocity.x, velocity.z).length() < 5.0 and roule < 2.2: toucher(9, global_position + dirc); return Vector3.ZERO
		if roule <= 0.0: repos = 1.5; eveil = 0.0
		return dirc * 8.2
	if repos <= 0.0 and v.length() < 11.0 and maison.distance_to(h.global_position) < garde and not h.bloque and absf(h.global_position.y - global_position.y) < 2.0:
		if eveil <= 0.0: Sons.jouer("griffouille", global_position, 0.9, 0.6)
		eveil += dt; corps.rotation.y = lerp_angle(corps.rotation.y, atan2(v.x, v.z), dt * 9.0)
		if eveil > 0.9: roule = 2.4; dirc = v.normalized(); Sons.jouer("glisse", global_position, 1.0, 0.7)
		return Vector3.ZERO
	eveil = 0.0; if global_position.distance_to(but) < 0.8 or repos <= -3.0: but = maison + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 3.0
	return _vers(but, 0.9)
var vu_h := Vector3.ZERO; var bouge := 0.0
func _piner(dt: float) -> Vector3: # la Boulepine roule tout droit vers ce qui bouge ; dans le sable qui danse, elle s'enlise et ressort en fleur
	var h: Heros = m.heros; var v := (h.global_position - global_position) * Vector3(1, 0, 1); bouge = 1.2 if h.global_position.distance_to(vu_h) > 0.02 else bouge - dt; vu_h = h.global_position
	if m.danse_en(global_position):
		mord += dt; corps.position.y = -0.7 * mord; if mord > 1.0: toucher(9, global_position + dirc)
		return Vector3.ZERO
	mord = 0.0; corps.position.y = 0.0
	for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 1.2: toucher(1, f.global_position)
	var a := _plus_pres("amis", 1.1); if a and attaque <= 0.0: attaque = 1.4; a.toucher(1, global_position)
	if maison.distance_to(h.global_position) < garde and v.length() < 11.0 and not h.bloque and absf(v.y) < 2.5 and bouge > 0.0 and not h.monture is ObjetDesert:
		if eveil <= 0.0: eveil = 1.0; Sons.jouer("pine", global_position)
		if v.length() < 0.95 and absf(h.global_position.y - global_position.y) < 1.2 and attaque <= 0.0: attaque = 1.3; h.blesser(1, global_position)
		var e := Vector3.ZERO; for b in get_tree().get_nodes_in_group("ennemis"): var x: Vector3 = (global_position - b.global_position) * Vector3(1, 0, 1); if b != self and x.length() < 1.2: e += (x.normalized() if x.length() > 0.05 else Vector3(sin(t * 9.0), 0, cos(t * 9.0))) * (1.2 - x.length()) * 2.5
		return v.normalized() * 3.3 + e
	eveil = 0.0; if global_position.distance_to(but) < 0.8 or repos <= 0.0: but = maison + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 3.0; repos = 4.0
	return _vers(but, 0.8)
func _gourmande(dt: float) -> Variant: # la Grignote va d'abord manger la peinture la plus proche
	var c: Node3D = null; var ou := Vector3.ZERO; var r := 9.0
	for o in m.heros.copies:
		if not is_instance_valid(o) or o.mort or (o is Objet and o.id in ["luciole", "ptero"]) or o is Bete: continue
		var p: Vector3 = o.plus_pres(global_position) if o is Pont else o.global_position; var d := global_position.distance_to(p); if d < r and absf(p.y - global_position.y) < 2.2: r = d; c = o; ou = p
	if c == null: mord = 0.0; return null
	if eveil <= 0.0: eveil = 1.0; Sons.jouer("griffouille", global_position, 0.8, 0.7)
	var e := ou - global_position; e.y = 0
	if e.length() > 1.15: mord = 0.0; return _vers(ou, 2.9)
	mord += dt; attaque = 0.3; if fmod(mord, 0.3) < dt: Sons.jouer("croc", global_position, 0.8, 0.8); m.eclaboussure(ou + Vector3.UP * 0.4, Color("#ff7a30"), 4)
	if mord > 0.9 and c is ObjetVolcan and c.id == "piment": m.heros.copies.erase(c); c.effacer(); m.hud.toast("Atchoum ! Ça pique : la Grignote file en éternuant."); m.eclaboussure(global_position + Vector3.UP * 0.5, Color("#ff9a4a"), 20); toucher(9, ou); return Vector3.ZERO
	if mord > 0.9: mord = 0.0; m.heros.copies.erase(c); c.effacer(); m.hud.toast("Une Grignote a mangé ta peinture !")
	return Vector3.ZERO
func _bulle(dt: float) -> Vector3: # la Cloquette sautille ; elle ne resiste pas a un piment, l'avale, gonfle, et fait pop avec ses voisines
	var h: Heros = m.heros
	if mord > 0.0:
		mord -= dt; var k := 1.0 - mord / 1.3; corps.scale = Vector3.ONE * (1.0 + 0.7 * k + sin(t * 34.0) * 0.06 * k)
		if mord <= 0.0:
			Boum.image(m, global_position + Vector3.UP * 0.4, 0.55); var l: Array = get_tree().get_nodes_in_group("ennemis").filter(func(b: Node3D) -> bool: return b is Bete and b != self and b.id == "cloquette" and b.global_position.distance_to(global_position) < 2.6)
			gel = 0.0; toucher(9, global_position + dirc); for b in l: b.gel = 0.0; b.toucher(9, global_position)
		return Vector3.ZERO
	for o in h.copies: if is_instance_valid(o) and o is Objet and o.id == "glacon" and not o.mort and o.global_position.distance_to(global_position) < 1.6: gel = 1.0; m.eclaboussure(global_position + Vector3.UP * 0.4, Color("#bfe9ff"), 5); return Vector3.ZERO   # le froid la fige
	var miam: ObjetVolcan = null; var r := 10.0; for o in get_tree().get_nodes_in_group("piments"): var e: float = o.global_position.distance_to(global_position); if o.copie and o.sent_bon() and not o.is_queued_for_deletion() and e < r and absf(o.global_position.y - global_position.y) < 2.0: r = e; miam = o
	var envie: Node3D = miam; if miam == null: for b in get_tree().get_nodes_in_group("ennemis"): if b is Bete and b != self and b.id == "cloquette" and b.mord > 0.0 and b.global_position.distance_to(global_position) < 6.0 and b.global_position.distance_to(global_position) > 1.4: envie = b   # jalouse : elle accourt voir celle qui a mange
	if miam and r < 1.0: miam.manger(); mord = 1.3; Sons.jouer("miam", global_position, 0.8, 1.4); return Vector3.ZERO
	var d := global_position.distance_to(h.global_position); var vu: bool = maison.distance_to(h.global_position) < garde and d < 9.0 and not h.bloque and absf(h.global_position.y - global_position.y) < 2.5
	if miam == null and vu and d < 0.95 and attaque <= 0.0: attaque = 1.3; h.blesser(1, global_position)
	if is_on_floor():
		corps.scale = Vector3(1.0 + 0.10 * maxf(0.0, 0.4 - repos), 1.0 - 0.35 * maxf(0.0, 0.4 - repos), 1.0 + 0.10 * maxf(0.0, 0.4 - repos)); if repos > 0.0: return Vector3.ZERO
		if global_position.distance_to(but) < 1.0 or (envie == null and not vu and randf() < 0.3): but = maison + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 3.5
		var ou: Vector3 = envie.global_position if envie else (h.global_position if vu else but); var v := (ou - global_position) * Vector3(1, 0, 1); repos = 1.15 if envie == null else 0.5; dirc = v.normalized() * minf(4.2, v.length() / 0.5); velocity.y = 5.6; corps.scale = Vector3(0.9, 1.2, 0.9); if vu or miam: Sons.jouer("bulles", global_position, 0.35, 1.7)
	return dirc
func _baigne() -> void: # tout propre, il remonte et fait coussin sur la mer de nuages
	m.plouf(global_position, 0.7); var f := Modele.creer("ebouriffe"); m.add_child(f); f.global_position = Vector3(global_position.x, m.eau - 0.1, global_position.z); Modele.pop(f); m.astuce("bain", "Plouf ! Il remonte tout propre, tout blanc, et ravi."); effacer()
func _ennemie(_dt: float) -> Vector3:
	if id == "ebouriffe": var r := Vent.trouve(m, global_position + Vector3.UP * 0.5); if r: corps.get_node("corps").rotation.x += _dt * 9.0; if attaque <= 0.0: attaque = 1.5; Sons.jouer("ebouriffe_atchoum", global_position, 0.7)
	if id == "ebouriffe": var r := Vent.trouve(m, global_position + Vector3.UP * 0.5); if r: return r.dir * 5.2
	if id == "cloquette": return _bulle(_dt)
	if id == "roulaneige": return _rouler(_dt)
	if id == "boulepine": return _piner(_dt)
	if id == "grignote": var g: Variant = _gourmande(_dt); if g != null: return g
	var h: Heros = m.heros; var d := global_position.distance_to(h.global_position); var a := _plus_pres("amis", 4.0)
	if a and attaque <= 0.0 and global_position.distance_to(a.global_position) < 1.1: attaque = 1.4; a.toucher(1, global_position)
	for f in get_tree().get_nodes_in_group("chaud"): if f.global_position.distance_to(global_position) < 1.2: toucher(1, f.global_position)
	if maison.distance_to(h.global_position) < garde and d < 9.0 and not h.bloque and absf(h.global_position.y - global_position.y) < 2.5:
		if eveil <= 0.0: eveil = 1.0; velocity.y = 5.0; Sons.jouer("griffouille", global_position)
		if d < 0.95 and attaque <= 0.0: attaque = 1.3; h.blesser(1, global_position)
		return _vers(a.global_position if a else h.global_position, 3.3)
	eveil = 0.0
	if global_position.distance_to(but) < 0.8 or repos <= 0.0: but = maison + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * minf(4.0, garde * 0.3); repos = 4.0
	return _vers(but, 1.4)
func toucher(n: int, de: Vector3) -> void:
	if mort or gel > 0.25: return
	pv -= n; gel = 0.5; var v := global_position - de; v.y = 0; velocity = v.normalized() * 6 + Vector3.UP * 4; Modele.param(corps, "eclat", 1.0); Sons.jouer("coup", global_position)
	create_tween().tween_callback(Modele.param.bind(corps, "eclat", 0.0)).set_delay(0.1)
	if pv <= 0: effacer()
func effacer() -> void:
	if mort: return
	mort = true; collision_layer = 0; for g in get_groups(): remove_from_group(g)
	if id == "boulepine": var f := Modele.creer("boulefleur"); m.add_child(f); f.global_position = Vector3(global_position.x, m.hauteur(global_position.x, global_position.z), global_position.z); Modele.pop(f)
	if not ami: m.vaincue(self); Sons.jouer("pouf", global_position)
	m.eclaboussure(global_position + Vector3.UP * 0.5, Color("#ff7a30") if ami else Color("#5a3f9c")); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.02, 0.2); w.tween_callback(queue_free)
