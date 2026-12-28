class_name Cerf extends CharacterBody3D
# Le Cerf aux Mille Bois : il charge en renversant tout. Une graine sur son chemin le souleve ; perche, il ne peut plus fuir la main d'Ougo.
var m; var d: Dictionary; var id := "cerf"; var portee := 3.4
var corps: Node3D; var t := 0.0; var pas := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var dirc := Vector3.BACK; var centre := Vector3.ZERO; var fini := false; var etoiles: Node3D; var plante: Objet; var angle := 0.0; var frappes := 0; var dit := false
const TOUR := 11.5; const HAUT := 2.94   # le plateau de la plante arrive a 3,30 m
func _ready() -> void:
	collision_layer = 8; collision_mask = 1; centre = global_position; add_to_group("interactif"); floor_max_angle = deg_to_rad(40)
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 1.0; c.shape = s; c.position.y = 1.05; add_child(c)
	corps = Modele.creer("cerf", 0.0, 0.03); corps.scale = Vector3.ONE * 0.82; add_child(corps); fini = Etat.fait("cerf"); coups = 3 if fini else 0; _couleur()
	for n in corps.get_children(): n.set_meta("p", n.position)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 3.9; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.35; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.3; etoiles.add_child(o)
func _couleur() -> void: Modele.param(corps, "pale", 1.0 - coups / 3.0)
func _a_portee() -> bool: var h: Heros = m.heros; var y := h.global_position.y - centre.y; return y > (1.05 if h.au_sol else 1.65)
func invite() -> String: return ("Poser la main d'ocre !" if _a_portee() else "") if etat == "perche" else ("Caresser le Cerf" if fini else "")
func agir(h: Heros) -> void:
	if fini: Sons.jouer("cerf", global_position, 0.6, 1.2); m.eclaboussure(global_position + Vector3.UP * 3, Color("#ff7aa0")); return
	if etat != "perche" or not _a_portee(): return
	coups += 1; dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position); for i in 4: m.eclaboussure(global_position + Vector3(randf_range(-1, 1), 1.5 + randf(), randf_range(-1, 1)))
	_couleur(); _lacher_plante()
	if coups >= 3: fini = true; etat = "libre"; Etat.faire("cerf"); _chasser(); m.jeu.garder(); Sons.jouer("gagne", global_position); m.boss_fini()
	else: etat = "bond"; chrono = 1.0; Sons.jouer("cerf", global_position, 1.0, 1.15); m.hud.toast("Une partie de ses couleurs revient ! Attention, il frappe le sol : saute par-dessus l'onde." if coups == 1 else "Encore une fois ! Des Grignotes viennent manger tes peintures.")
func _lacher_plante() -> void:
	etoiles.visible = false; if is_instance_valid(plante) and not plante.mort: m.heros.copies.erase(plante); plante.effacer()
	plante = null
func _chasser() -> void: for b in get_tree().get_nodes_in_group("ennemis"): b.effacer()
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; var h: Heros = m.heros; var v := Vector3.ZERO; var vers := h.global_position - global_position; vers.y = 0; var loin := Vector2(h.global_position.x - centre.x, h.global_position.z - centre.z).length(); var plat := Vector3(global_position.x - centre.x, 0, global_position.z - centre.z)
	match etat:
		"dort":
			if not fini and loin < 14.0: etat = "tourne"; chrono = 3.2; angle = atan2(plat.x, plat.z); Sons.jouer("cerf", global_position); Sons.musique("boss"); m.hud.toast("Le Cerf aux Mille Bois est tout blanc ! Trop haut, trop rapide… Et si on le soulevait ?")
		"tourne": # il trotte autour de la clairiere
			angle += dt * 0.62; var but := centre + Vector3(sin(angle), 0, cos(angle)) * TOUR; v = (but - global_position) * Vector3(1, 0, 1) * 2.0; v = v.limit_length(7.0)
			if chrono <= 0.0: frappes = coups; etat = "vise" if frappes == 0 else "frappe"; chrono = 1.25 if frappes == 0 else 0.9
		"frappe": # il se cabre, puis l'onde court sur le sol
			corps.rotation.y = lerp_angle(corps.rotation.y, atan2(vers.x, vers.z), dt * 5.0); corps.rotation.x = -0.42 * sin(clampf(1.0 - chrono / 0.9, 0.0, 1.0) * PI)
			if chrono <= 0.0: corps.rotation.x = 0.0; _onde(); frappes -= 1; etat = "vise" if frappes <= 0 else "frappe"; chrono = 1.3 if frappes <= 0 else 1.1
		"vise":
			corps.rotation.y = lerp_angle(corps.rotation.y, atan2(vers.x, vers.z), dt * 6.0); corps.get_node("jambeAG").rotation.x = sin(t * 15.0) * 0.5; corps.get_node("tete").rotation.x = lerpf(corps.get_node("tete").rotation.x, 0.5, dt * 6.0)
			if chrono <= 0.0: etat = "charge"; chrono = 2.6; dirc = Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y)); Sons.jouer("charge", global_position)
		"charge":
			v = dirc * (11.0 + coups)
			for o in h.copies.duplicate():
				if not is_instance_valid(o) or o.mort: continue
				var e: Vector3 = o.global_position - global_position; e.y = 0
				if o is Objet and o.id == "graine" and o.pousse == 0.0 and e.length() < 1.55: _soulever(o); break
				if not (o is Objet and o.id in ["graine", "luciole", "ptero"]) and not o is Pont and (e - dirc * 0.8).length() < 1.5: h.copies.erase(o); o.effacer(); Sons.jouer("casse", global_position, 0.6)   # le reste vole en eclats
			if etat == "charge" and vers.length() < 1.6 and absf(h.global_position.y - global_position.y) < 1.8: h.blesser(1, global_position)
			if etat == "charge" and (is_on_wall() or chrono <= 0.0 or plat.length() > 15.6 and plat.dot(dirc) > 0.0): etat = "repos"; chrono = 1.4; Sons.jouer("coup", global_position); m.secousse(0.3)
		"perche":
			if not is_instance_valid(plante) or plante.mort: etat = "repos"; chrono = 0.8; etoiles.visible = false; plante = null; m.hud.toast("Sa graine s'est effacée, il est retombé ! Pour monter, un bloc suffit.")
			else:
				var y: float = plante.global_position.y + 0.36 + plante.haut; global_position = Vector3(lerpf(global_position.x, plante.global_position.x, dt * 8.0), y, lerpf(global_position.z, plante.global_position.z, dt * 8.0)); etoiles.rotation.y = t * 3.0; corps.rotation.z = sin(t * 5.0) * 0.07
				if chrono <= 0.0: _lacher_plante(); etat = "bond"; chrono = 0.9
		"bond": if chrono <= 0.0: etat = "tourne"; chrono = 3.0 - coups * 0.4; angle = atan2(plat.x, plat.z); if coups >= 2: _grignotes()
		"repos": if chrono <= 0.0: etat = "tourne"; chrono = 2.6 - coups * 0.4; angle = atan2(plat.x, plat.z)
	if etat != "perche": corps.rotation.z = lerpf(corps.rotation.z, 0.0, dt * 6.0)
	if etat not in ["frappe"]: corps.rotation.x = lerpf(corps.rotation.x, 0.0, dt * 8.0)
	if loin > 22.0 and not fini and etat != "dort":
		etat = "dort"; coups = 0; _couleur(); _lacher_plante(); _chasser(); global_position = centre; Sons.musique(m.d.musique); if dit: dit = false; m.hud.toast("Le Cerf reblanchit. Il faudra recommencer.")
	if etat != "perche": velocity = Vector3(v.x, velocity.y - 22.0 * dt, v.z); move_and_slide()
	else: velocity = Vector3.ZERO
	if v.length() > 0.5: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(v.x, v.z), dt * 8.0)
	pas += (v.length() * 1.3 + (9.0 if etat == "perche" else 0.0)) * dt; var q := clampf(v.length() / 4.0, 0, 1) if etat != "perche" else 0.8
	for n in corps.get_children():
		if n.name.begins_with("jambe") and etat != "vise": n.rotation.x = sin(pas + (0.0 if n.name in ["jambeAG", "jambeRD"] else PI)) * 0.7 * q
		elif n.name == "corps": n.position = n.get_meta("p") + Vector3(0, absf(sin(pas)) * 0.12 * q + sin(t * 1.8) * 0.03, 0)
		elif n.name == "tete" and etat not in ["vise"]: n.rotation.x = lerpf(n.rotation.x, 0.5 if etat == "charge" else 0.0, dt * 6.0)
func _soulever(o: Objet) -> void:
	plante = o; o.germer(HAUT); etat = "perche"; chrono = 11.0; velocity = Vector3.ZERO; etoiles.visible = true; Sons.jouer("cerf", global_position, 1.0, 1.4); m.secousse(0.4); if coups == 0: m.hud.toast("Il est perché ! Peins un bloc à ses pieds, monte dessus et pose ta main.")
func _onde() -> void: var o := Onde.new(); o.m = m; m.add_child(o); o.global_position = Vector3(global_position.x, centre.y + 0.12, global_position.z); m.secousse(0.4); Sons.jouer("onde", global_position)
func _grignotes() -> void:
	if get_tree().get_nodes_in_group("ennemis").size() >= 2: return
	for i in 2: var b := Bete.new(); b.m = m; b.id = "grignote"; b.ami = false; b.copie = false; b.garde = 20.0; b.position = centre + Vector3(sin(t + i * PI), 0, cos(t + i * PI)) * 12.5 + Vector3.UP * 0.3; m.add_child(b); m.eclaboussure(b.global_position + Vector3.UP * 0.4, Color("#5a3f9c"))
class Onde extends Node3D: # cercle de Blanc qui court au ras du sol : on saute par-dessus
	var m; var r := 1.0; var anneau: MeshInstance3D; var to := TorusMesh.new()
	func _ready() -> void: anneau = MeshInstance3D.new(); to.rings = 48; to.ring_segments = 6; anneau.mesh = to; anneau.material_override = BulleBlanche.uni(Color("#fbf6ff")); anneau.scale.y = 0.8; add_child(anneau); _taille()
	func _taille() -> void: to.inner_radius = maxf(0.1, r - 0.24); to.outer_radius = r + 0.24
	func _physics_process(dt: float) -> void:
		r += dt * 8.0; _taille(); var h: Heros = m.heros; var e := Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z).length()
		if absf(e - r) < 0.32 and h.global_position.y - global_position.y < 0.32: h.blesser(1, global_position)
		if r > 16.0: queue_free()
