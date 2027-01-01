class_name Boss extends CharacterBody3D
# L'Auroch Blanc : il charge, se cogne contre une peinture solide, et Ougo lui rend ses couleurs avec la main.
var m; var d: Dictionary; var id := "auroch"; var portee := 3.4
var corps: Node3D; var t := 0.0; var pas := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var dirc := Vector3.BACK; var centre := Vector3.ZERO; var fini := false; var etoiles: Node3D
func _ready() -> void:
	collision_layer = 8; collision_mask = 1; centre = global_position; add_to_group("interactif"); floor_max_angle = deg_to_rad(40)
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 1.0; c.shape = s; c.position.y = 1.05; add_child(c)
	corps = Modele.creer("auroch", 0.0, 0.03); corps.scale = Vector3.ONE * 0.9; add_child(corps); fini = Etat.fait("auroch"); coups = 3 if fini else 0; _couleur()
	for n in corps.get_children(): n.set_meta("p", n.position)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 3.6; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.35; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.1; etoiles.add_child(o)
func _couleur() -> void: Modele.param(corps, "pale", 1.0 - coups / 3.0)
func invite() -> String: return "Poser la main d'ocre !" if etat == "sonne" else ("Caresser l'Auroch" if fini else "")
func agir(h: Heros) -> void:
	if fini: Sons.jouer("boss", global_position, 0.5); m.eclaboussure(global_position + Vector3.UP * 3, Color("#ff7aa0")); return
	if etat != "sonne": return
	coups += 1; h.geste = 0.8; Sons.jouer("memoriser", global_position); for i in 4: m.eclaboussure(global_position + Vector3(randf_range(-1, 1), 1.5 + randf(), randf_range(-1, 1)))
	_couleur(); etoiles.visible = false
	if coups >= 3:
		fini = true; etat = "libre"; Etat.faire("auroch"); m.jeu.garder(); Sons.jouer("gagne", global_position); m.boss_fini()
	else: etat = "recule"; chrono = 1.2; h.velocity = (h.global_position - global_position).normalized() * 9.0 + Vector3.UP * 5.0
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; var h: Heros = m.heros; var v := Vector3.ZERO; var vers := h.global_position - global_position; vers.y = 0
	match etat:
		"dort": 
			if not fini and vers.length() < 12.5 and h.global_position.z < centre.z + 14.0: etat = "vise"; chrono = 2.0; Sons.jouer("boss", global_position); Sons.musique("gardien"); m.hud.toast("L'Auroch Blanc a perdu ses couleurs. Fais-le charger dans une peinture solide !")
		"vise": 
			corps.rotation.y = lerp_angle(corps.rotation.y, atan2(vers.x, vers.z), dt * 5.0); corps.get_node("jambeAG").rotation.x = sin(t * 16.0) * 0.5; corps.get_node("tete").rotation.x = 0.3
			if chrono <= 0.0: etat = "charge"; chrono = 2.4; dirc = Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y)); Sons.jouer("charge", global_position)
		"charge":
			v = dirc * (10.5 + coups * 1.5)
			for o in get_tree().get_nodes_in_group("liable"):
				if o is Objet and o.copie and not o.mort and o.id in ["bloc", "tambour", "rondin"] and (o.global_position - global_position - dirc * 1.0).length() < 1.9:
					o.effacer(); etat = "sonne"; chrono = 6.5; etoiles.visible = true; Sons.jouer("casse", global_position); m.secousse(0.5); break
			if etat == "charge" and vers.length() < 1.7: h.blesser(1, global_position)
			if etat == "charge" and (is_on_wall() or chrono <= 0.0): etat = "repos"; chrono = 1.3; Sons.jouer("coup", global_position); m.secousse(0.3)
		"sonne": etoiles.rotation.y = t * 3.0; corps.get_node("tete").rotation.x = 0.55; if chrono <= 0.0: etat = "vise"; chrono = 1.3; etoiles.visible = false
		"repos": v = _vers(centre) * 2.5; if chrono <= 0.0: etat = "vise"; chrono = 1.2
		"recule": v = _vers(centre) * 6.0; if chrono <= 0.0: etat = "vise"; chrono = 1.1
	if Vector2(h.global_position.x - centre.x, h.global_position.z - centre.z).length() > 24.0 and not fini and etat != "dort": etat = "dort"; coups = 0; _couleur(); global_position = centre; Sons.musique("grotte")
	velocity = Vector3(v.x, velocity.y - 22.0 * dt, v.z); move_and_slide()
	if v.length() > 0.5: corps.rotation.y = lerp_angle(corps.rotation.y, atan2(v.x, v.z), dt * 8.0)
	pas += v.length() * dt * 1.5; var q := clampf(v.length() / 4.0, 0, 1)
	for n in corps.get_children():
		if n.name.begins_with("jambe") and etat != "vise": n.rotation.x = sin(pas + (0.0 if n.name in ["jambeAG", "jambeRD"] else PI)) * 0.7 * q
		elif n.name == "corps": n.position = n.get_meta("p") + Vector3(0, absf(sin(pas)) * 0.14 * q + sin(t * 1.8) * 0.03, 0)
		elif n.name == "tete" and etat not in ["vise", "sonne"]: n.rotation.x = lerpf(n.rotation.x, 0.45 if etat == "charge" else 0.0, dt * 6.0)
func _vers(p: Vector3) -> Vector3: var x := p - global_position; x.y = 0; return x.normalized() if x.length() > 0.4 else Vector3.ZERO
