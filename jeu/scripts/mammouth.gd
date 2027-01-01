class_name Mammouth extends CharacterBody3D
# Le Mammouth Endormi : il marche en dormant et souffle le froid. Un glacon lance dans ses pieds le fait glisser ; assis, il laisse Ougo poser sa main.
var m; var d: Dictionary; var id := "mammouth"; var portee := 4.4
var corps: Node3D; var t := 0.0; var pas := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var centre := Vector3.ZERO; var fini := false; var etoiles: Node3D; var bulle: MeshInstance3D; var flocons: CPUParticles3D; var dirc := Vector3.BACK; var dit := false; var ecrase := false; var tours := 0
const PORTEE_SOUFFLE := 17.0; const POUSSEE := 11.0
func _ready() -> void:
	collision_layer = 8; collision_mask = 1; centre = global_position; add_to_group("interactif"); add_to_group("vents"); floor_max_angle = deg_to_rad(50)
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 1.3; c.shape = s; c.position.y = 1.35; add_child(c)
	corps = Modele.creer("mammouth", 0.0, 0.035); corps.scale = Vector3.ONE * 0.80; add_child(corps); fini = Etat.fait("mammouth"); coups = 3 if fini else 0; _couleur()
	for n in corps.get_children(): n.set_meta("p", n.position)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 5.3; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.4; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.6; etoiles.add_child(o)
	bulle = MeshInstance3D.new(); var sb := SphereMesh.new(); sb.radius = 0.5; sb.height = 1.0; bulle.mesh = sb; bulle.material_override = MecaToundra.glace(); bulle.set_instance_shader_parameter("voile", 0.45); bulle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bulle)
	flocons = MecaToundra.poudrerie(); flocons.emission_box_extents = Vector3(0.7, 0.5, 0.4); flocons.spread = 20.0; flocons.lifetime = 0.8; add_child(flocons)
func _couleur() -> void: Modele.param(corps, "pale", 1.0 - coups / 3.0); corps.get_node("dort").visible = not fini; corps.get_node("eveil").visible = fini
func _devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
func invite() -> String: return "Poser la main d'ocre !" if etat == "assis" else ("Caresser le Mammouth" if fini else "")
func agir(h: Heros) -> void:
	if fini: Sons.jouer("mammouth", global_position, 0.6, 1.3); m.eclaboussure(global_position + Vector3.UP * 4.0, Color("#ff9d5c")); return
	if etat != "assis": return
	coups += 1; dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position); for i in 4: m.eclaboussure(global_position + Vector3(randf_range(-1.5, 1.5), 1.5 + randf() * 2.0, randf_range(-1.5, 1.5)))
	_couleur(); etoiles.visible = false
	if coups >= 3: fini = true; etat = "libre"; Etat.faire("mammouth"); _couleur(); _chasser(); m.jeu.garder(); Sons.jouer("gagne", global_position); m.boss_fini()
	else: etat = "leve"; chrono = 1.2; tours = 0; Sons.jouer("mammouth", global_position, 1.0, 1.1); m.hud.toast("Il a souri en dormant ! Attention, maintenant il éternue des Roulaneiges." if coups == 1 else "Encore une fois ! Il rêve qu'il fait de la luge : écarte-toi quand il se couche.")
func _chasser() -> void: for b in get_tree().get_nodes_in_group("ennemis"): b.effacer()
func rafale() -> float: return clampf(minf((2.6 - chrono) * 4.0, chrono * 4.0), 0.0, 1.0) if etat == "souffle" else 0.0
func souffle(p: Vector3) -> Vector3: # le vent qui sort de sa trompe
	var f := rafale(); if f <= 0.0: return Vector3.ZERO
	var v := p - global_position; v.y = 0.0; var l := v.length(); if l > PORTEE_SOUFFLE or l < 0.5 or v.normalized().dot(_devant()) < 0.80: return Vector3.ZERO
	return Vector3.ZERO if MecaToundra.abrite(m, p, v / l) else v / l * POUSSEE * f * (1.0 - 0.35 * l / PORTEE_SOUFFLE)
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; var h: Heros = m.heros; var v := Vector3.ZERO; var vers := h.global_position - global_position; vers.y = 0.0; var loin := Vector2(h.global_position.x - centre.x, h.global_position.z - centre.z).length(); var plat := Vector3(global_position.x - centre.x, 0, global_position.z - centre.z)
	var tourne := 0.0
	match etat:
		"dort": if not fini and loin < 14.5: etat = "marche"; chrono = 3.6; Sons.jouer("mammouth", global_position); Sons.musique("mammouth"); m.hud.toast("Le Mammouth Endormi marche en dormant ! Ses gros pieds sont sur la glace…")
		"marche": # il vient vers Ougo, les yeux fermes
			tourne = 1.1; v = _devant() * (1.7 + 0.35 * coups) if plat.dot(_devant()) < 0.0 or plat.length() < 11.5 else Vector3.ZERO
			if fmod(t, 1.0) < dt: Sons.jouer("dalle", global_position, 0.7, 0.6); m.secousse(0.06)
			if chrono <= 0.0: etat = "couche" if coups >= 2 and tours % 2 == 1 else "inspire"; chrono = 1.3; tours += 1; Sons.jouer("ronfle", global_position)
		"inspire": tourne = 1.6; if chrono <= 0.0: etat = "souffle"; chrono = 2.6; Sons.jouer("vent", global_position)
		"souffle":
			tourne = 0.35
			if chrono <= 0.0: etat = "marche"; chrono = 3.8 - 0.5 * coups; if coups >= 1: _eternuer()
		"couche": tourne = 2.2 * clampf(chrono, 0.0, 1.0); if chrono <= 0.0: etat = "luge"; chrono = 2.4; dirc = _devant(); Sons.jouer("traineau", global_position, 1.0, 0.6)
		"luge": # il glisse sur le ventre, tout droit
			v = dirc * 10.5; if vers.length() < 2.6: h.blesser(1, global_position)
			if chrono <= 0.0 or is_on_wall() or (plat.length() > 13.5 and plat.dot(dirc) > 0.0): etat = "leve"; chrono = 1.3; Sons.jouer("coup", global_position, 1.0, 0.7); m.secousse(0.4)
		"assis":
			etoiles.rotation.y = t * 3.0
			if chrono <= 0.0: etat = "leve"; chrono = 1.0; etoiles.visible = false; Sons.jouer("ronfle", global_position)
		"leve": if chrono <= 0.0: etat = "marche"; chrono = 3.0
	if etat in ["marche", "inspire", "souffle", "luge"]: _pieds(h)
	if etat in ["marche", "luge"] and vers.length() < 2.0 and absf(h.global_position.y - global_position.y) < 2.5: h.blesser(1, global_position)
	if tourne > 0.0 and vers.length() > 0.5: var but := atan2(vers.x, vers.z); corps.rotation.y = rotate_toward(corps.rotation.y, but, tourne * dt)
	if loin > 32.0 and not fini and etat != "dort":
		etat = "dort"; coups = 0; tours = 0; _couleur(); etoiles.visible = false; _chasser(); global_position = centre; Sons.musique(m.d.musique); if dit: dit = false; m.hud.toast("Le Mammouth reblanchit. Il faudra recommencer.")
	velocity = Vector3(v.x, velocity.y - 22.0 * dt, v.z); move_and_slide(); _posture(dt, v)
func _pieds(h: Heros) -> void: # ce qu'il rencontre sur la glace
	for o in h.copies.duplicate():
		if not is_instance_valid(o) or o.mort: continue
		var e: Vector3 = o.global_position - global_position; e.y = 0.0
		if o is ObjetToundra and o.id == "glacon" and not o.plaque and o.vit > 3.0 and e.length() < 2.2: h.copies.erase(o); o.effacer(); _glisser(); return
		if not (o is Objet and o.id in ["luciole", "ptero", "chouette"]) and not (o is Objet and is_instance_valid(o.porteur) and o.porteur) and (e - _devant() * 0.6).length() < 1.9 and etat in ["marche", "luge"]: h.copies.erase(o); o.effacer(); Sons.jouer("casse", global_position, 0.6); if o is ObjetToundra and o.id == "glacon" and not ecrase: ecrase = true; m.hud.toast("Il a écrasé le glaçon sans même glisser. Pousse-le de loin : il doit filer !")
func _glisser() -> void: etat = "assis"; chrono = 9.0; etoiles.visible = true; flocons.emitting = false; Sons.jouer("mammouth", global_position, 1.0, 1.4); Sons.jouer("casse", global_position, 0.7, 1.4); m.secousse(0.6); m.eclaboussure(global_position + Vector3.UP * 0.4, Color("#dff8ff"), 24); if coups == 0: m.hud.toast("Patatras ! Il est assis. Cours poser ta main d'ocre !")
func _eternuer() -> void: # deux boules de neige grognonnes
	Sons.jouer("eternue", global_position)
	if get_tree().get_nodes_in_group("ennemis").size() >= 3: return
	for i in 2: var b := Bete.new(); b.m = m; b.id = "roulaneige"; b.ami = false; b.copie = false; b.garde = 24.0; var a: float = corps.rotation.y + (0.7 if i == 0 else -0.7); b.position = global_position + Vector3(sin(a), 0, cos(a)) * 3.2 + Vector3.UP * 0.5; m.add_child(b); m.eclaboussure(b.global_position, Color("#eef4ff"))
func _posture(dt: float, v: Vector3) -> void:
	var assis := etat == "assis"; var couche := etat in ["couche", "luge"]; var q := 1.0 - exp(-7.0 * dt)
	corps.rotation.x = lerpf(corps.rotation.x, -0.55 if assis else 0.0, q); corps.position.y = lerpf(corps.position.y, 0.35 if assis else (-1.15 if couche else 0.0), q); corps.position.z = 0.0
	pas += v.length() * dt * 1.4; var k := clampf(v.length() / 1.5, 0.0, 1.0) if etat == "marche" else 0.0
	for n in corps.get_children():
		if n.name.begins_with("jambe"): n.rotation.x = sin(pas + (0.0 if n.name in ["jambeAG", "jambeRD"] else PI)) * 0.5 * k if not (assis or couche) else lerpf(n.rotation.x, -1.25 if n.name in ["jambeAG", "jambeAD"] else (-1.0 if assis else 1.25), q)
		elif n.name == "corps": n.position = n.get_meta("p") + Vector3(0, sin(t * 1.7) * 0.05 + absf(sin(pas)) * 0.08 * k, 0); var g := 1.0 + (0.10 * clampf(1.3 - chrono, 0.0, 1.0) if etat == "inspire" else 0.0); n.scale = n.scale.lerp(Vector3.ONE * g, q)
		elif n.name in ["tete", "dort", "eveil"]: n.position = n.get_meta("p") + Vector3(0, sin(t * 1.7 + 0.4) * 0.06, 0)
	var tr: Node3D = corps.get_node("trompe"); tr.position = tr.get_meta("p") + Vector3(0, sin(t * 1.7 + 0.4) * 0.06, 0); tr.rotation.x = lerpf(tr.rotation.x, {"inspire": -0.7, "souffle": -1.15, "assis": 0.35, "luge": -1.3}.get(etat, sin(t * 0.9) * 0.10), q); tr.rotation.z = sin(t * 1.1) * 0.10 if etat != "souffle" else 0.0
	var a := _devant(); bulle.visible = not fini and etat in ["dort", "marche"]; if bulle.visible: bulle.position = a * 3.3 + Vector3.UP * 1.0; bulle.scale = Vector3.ONE * (0.55 + 0.45 * sin(t * 1.7))
	flocons.emitting = etat == "souffle" and chrono > 0.5; flocons.position = a * 3.3 + Vector3.UP * 1.5; flocons.rotation.y = corps.rotation.y
