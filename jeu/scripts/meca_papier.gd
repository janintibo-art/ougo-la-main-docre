class_name MecaPapier extends MecaPlateau
# Le Coeur du Blanc : ce qui est en pointille attend sa peinture, ce qui est plie attend qu'on le tire, et la gomme repasse.
const FEUILLES := ["pointille", "pli", "gomme", "seche", "tache", "crayon", "gribouillis", "mainblanche"]
const VIVANTS := ["tambour", "eventail", "feu", "champilampe"]   # ceux-la gardent leur pouvoir une fois peints
var flou: ShaderMaterial; var languette: Node3D; var charniere: Node3D; var h0 := 0.0; var tire := 0.0; var pts: Array = []; var sens := 1; var pp_rang := 0; var arret := 0.0; var pose_: PhysicsBody3D; var secoue := 0.0
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0); fini = Etat.fait(id)
	match g:
		"pointille":
			if fini: _vrai(); return
			corps = Modele.creer("taches" if d.get("flou", false) else d.e, 0.0, 0.0); add_child(corps); flou = ShaderMaterial.new(); flou.shader = preload("res://shaders/pointille.gdshader")
			for x in Modele.maillages(corps): x.material_override = flou; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_to_group("interactif"); portee = 2.6; _pret()
		"pli": # la charniere est au bord, la page se couche vers l'avant
			charniere = Node3D.new(); add_child(charniere); corps = Modele.creer("pagepliee"); charniere.add_child(corps); corps.scale = Vector3(d.get("l", 3.0) / 3.0, 1.0, d.get("n", 6.0) / 6.0)
			pose_ = AnimatableBody3D.new(); pose_.sync_to_physics = false; pose_.collision_layer = 1 | 16; pose_.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = boite(Vector3(d.get("l", 3.0), 0.24, d.get("n", 6.0))); c.position = Vector3(0, -0.12, d.get("n", 6.0) / 2.0); pose_.add_child(c); charniere.add_child(pose_)
			languette = Modele.creer("languette"); add_child(languette); languette.position = Vector3(0, 1.5, 0.35); Modele.param(languette, "vif", 1.0); languette.add_to_group("liable"); languette.add_to_group("loin"); if d.get("vent", false): languette.remove_from_group("liable"); languette.visible = false
			tire = 1.0 if fini else 0.0; _pencher(); if fini: languette.remove_from_group("liable"); languette.visible = false
		"gomme":
			corps = Modele.creer("gomme"); add_child(corps); Modele.param(corps, "vif", 1.0); pose_ = AnimatableBody3D.new(); pose_.sync_to_physics = false; pose_.collision_layer = 1; pose_.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = boite(Vector3(1.5, 1.3, 1.9)); c.position.y = 0.65; pose_.add_child(c); add_child(pose_)
			gourmande = d.get("gourmande", false); pts = d.pts; global_position = _au_sol(pts[0]); bord_y = global_position.y; sol_sur = global_position
		"tache":
			corps = Modele.creer("tache"); add_child(corps); Modele.param(corps.get_node("corps"), "couleur", Color(d.c)); Modele.param(corps, "vif", 1.0); add_to_group("interactif"); portee = 2.2; if fini: queue_free()
		"crayon":
			corps = Modele.creer("crayon"); add_child(corps); Modele.param(corps, "couleur", Color(d.c)); Modele.param(corps, "vif", 1.0); add_to_group("interactif"); portee = 1.8; if fini: queue_free()
		"gribouillis":
			corps = Modele.creer("gribouillis"); add_child(corps); Modele.param(corps, "vif", 1.0); _solide(boite(Vector3(4.6, 14, 0.8)), 7.0); add_to_group("gribouillis"); if fini: queue_free()
		"mainblanche":
			corps = Modele.creer("grandemain", 0.0, 0.0); corps.position.y = 0.06; corps.rotation.y = PI; add_child(corps); flou = ShaderMaterial.new(); flou.shader = preload("res://shaders/pointille.gdshader"); flou.set_shader_parameter("proche", 1.0); add_to_group("interactif"); portee = 3.0
			for x in Modele.maillages(corps): x.material_override = flou; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"seche": pass
func _pret() -> void: # certains dessins n'apparaissent qu'une fois les autres finis
	var ok: bool = not d.has("cond") or _conditions(); corps.visible = ok; if ok and not is_in_group("pointilles"): add_to_group("pointilles")
func accepte(x: String) -> bool: return x == d.e or d.get("flou", false)
func _au_sol(p: Vector2) -> Vector3: return Vector3(p.x, m.hauteur(p.x, p.y), p.y)
func _pencher() -> void: charniere.rotation.x = lerpf(-PI / 2.0 + 0.06, 0.0, tire)   # debout, puis couchee sur l'autre rive
func _vrai() -> void: # peint pour de bon : rien ne l'efface plus
	remove_from_group("interactif"); remove_from_group("pointilles")
	if d.e in VIVANTS:
		var o: Node3D = m.creer_copie(d.e, position, rotation.y, false); Modele.param(o.corps, "vif", 1.0); o.remove_from_group("liable"); o.set_meta("fige", true); return
	var e: float = d.get("s", 1.0); corps = Modele.creer(d.e); var o2 := Node3D.new(); o2.scale = Vector3.ONE * e; add_child(o2); o2.add_child(corps); Modele.param(corps, "vif", 1.0); var i: Dictionary = Empreintes.TOUT[d.e]; _solide(boite(i.get("boite", Vector3.ONE) * e), i.get("h", 0.5) * e, 1 | 16)
func invite() -> String:
	if fini or not corps or not corps.visible: return ""
	return {"pointille": "Regarder le dessin", "tache": "Prendre la couleur", "crayon": "Ramasser le crayon", "mainblanche": "Prêter ta main au Blanc"}.get(g, "")
func agir(h: Heros) -> void:
	if g == "mainblanche": fini = true; m.boss.donner_main(h); queue_free(); return
	if g == "tache":
		fini = true; h.geste = 1.2; Etat.faire(id); Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", h.global_position); m.eclaboussure(global_position + Vector3.UP, Color(d.c), 40); m.secousse(0.2); m.hud.gain(d.nom, d.get("txt", "La page se souvient.")); m.jeu.garder(); queue_free(); return
	if g == "crayon":
		fini = true; Etat.faire(id); Sons.jouer("ambre", global_position); m.eclaboussure(global_position + Vector3.UP * 0.5, Color(d.c), 12); m.hud.toast("Un crayon perdu ! (%d sur 5)" % range(1, 6).filter(func(i: int) -> bool: return Etat.fait("co_crayon_%d" % i)).size()); m.jeu.garder(); queue_free(); return
	m.hud.parler("Ougo", d.get("txt", ["Quelqu'un a commencé un dessin ici, puis plus rien.", "On dirait la forme de quelque chose que je connais."]))
func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	match g:
		"pointille":
			if fini: return
			_pret(); if not corps.visible: return
			flou.set_shader_parameter("proche", move_toward(flou.get_shader_parameter("proche") if flou.get_shader_parameter("proche") else 0.0, 1.0 if Etat.courant() == d.e and h.global_position.distance_to(global_position) < 6.0 else 0.0, dt * 3.0))
			for c in h.copies:
				if is_instance_valid(c) and c.id == d.e and not c.mort and Vector2(c.global_position.x - global_position.x, c.global_position.z - global_position.z).length() < d.get("r", 1.5) and absf(c.global_position.y - global_position.y) < 1.8: _remplir(c, h); return
		"pli":
			if fini and tire >= 1.0: return
			if d.get("retombe", false) and tombe: _peser(dt, h); return
			if d.get("vent", false) and not fini: _venter(dt); return
			if fini:
				tire = minf(1.0, tire + dt * (0.35 + tire * 2.2)); _pencher()
				if tire >= 1.0: Sons.jouer("pli_pose", global_position); m.secousse(0.25); m.poussiere(charniere.global_transform * Vector3(0, 0, d.get("n", 6.0)))
			elif h.lie == languette: # reculer en tenant la liane
				var l := Vector2(h.global_position.x - languette.global_position.x, h.global_position.z - languette.global_position.z).length(); if h0 <= 0.0: h0 = l
				secoue = clampf((l - h0) / 1.6, 0.0, 1.0); charniere.rotation.x = -PI / 2.0 + 0.06 + secoue * 0.16 + sin(t * 30.0) * 0.01 * secoue; languette.position.z = 0.35 + secoue * 0.5
				if secoue >= 1.0 and d.get("retombe", false): h.lacher(); tombe = true; reste = 0.0; languette.remove_from_group("liable"); languette.visible = false; Sons.jouer("pli_tire", global_position); return
				if secoue >= 1.0: h.lacher(); fini = true; languette.remove_from_group("liable"); languette.visible = false; tire = 0.10; Etat.faire(id); Sons.jouer("pli_tire", global_position); m.jeu.garder()
			else: h0 = 0.0; secoue = move_toward(secoue, 0.0, dt * 2.0); charniere.rotation.x = -PI / 2.0 + 0.06 + secoue * 0.16; languette.position.z = 0.35 + secoue * 0.5 + sin(t * 2.0) * 0.03
		"gomme": _gommer(dt, h)
		"seche": # il faut que la peinture ait le temps de secher
			if fini: return
			reste = reste + dt if m.est_actif(d.dalle) else 0.0
			if reste >= d.get("t", 7.0): fini = true; Etat.faire(id); Sons.jouer("resolu", h.global_position); m.jeu.garder(); m.hud.toast("C'est sec !")
var tombe := false; var bord_y := 0.0; var sol_sur := Vector3.ZERO; var tenu := 0.0; var gourmande := false; var dodo := 0.0
func _sur_page(p: Vector3) -> bool: var l := charniere.global_transform.affine_inverse() * p; return absf(l.x) < float(d.get("l", 3.0)) / 2.0 and l.z > 0.5 and l.z < float(d.get("n", 6.0)) + 0.4 and l.y > -0.3 and l.y < 1.2
func _peser(dt: float, h: Heros) -> void: # elle se couche, attend un peu, et se releve si rien de lourd ne la retient
	reste += dt; var avant_ := tire
	if reste < 60.0: # elle descend ou attend
		tire = minf(1.0, tire + dt * (0.35 + tire * 2.2)); if tire >= 1.0 and avant_ < 1.0: reste = 0.0; Sons.jouer("pli_pose", global_position); m.secousse(0.25)
		if tire >= 1.0:
			for o in get_tree().get_nodes_in_group("poids"):
				if _sur_page(o.global_position): tenu += dt; reste = 0.0; if tenu < float(d.get("tient", 0.0)): _pencher(); return
				if _sur_page(o.global_position): fini = true; tombe = false; Etat.faire(id); Sons.jouer("resolu", h.global_position); m.jeu.garder(); m.hud.toast("La page est bien tenue. Elle s'endort."); return
			tenu = 0.0
			if reste > float(d.get("t", 1.6)): reste = 100.0; Sons.jouer("pli_tire", global_position, 1.3); m.astuce("retombe", "Hop, elle se relève ! Il faudrait quelque chose de lourd dessus, vite.")
	else:
		if _sur_page(h.global_position) and tire > 0.4: var u := global_transform.basis.z; h.velocity = u * 7.0 + Vector3.UP * 5.0; h.lance = u * 7.0
		tire = maxf(0.0, tire - dt * 1.6); if tire <= 0.0: tombe = false; h0 = 0.0; languette.visible = true; languette.add_to_group("liable")
	_pencher()
func _venter(dt: float) -> void: # sans languette : c'est un souffle, dans son dos, qui la couche
	var pousse := false; var u := global_transform.basis.z
	for c in m.get_children():
		if c is Objet and c.id == "eventail" and not c.mort:
			var l := to_local(c.global_position); if l.z < -0.4 and l.z > -6.5 and absf(l.x) < 1.6 and Vector3(sin(c.rotation.y), 0, cos(c.rotation.y)).dot(u) > 0.8: pousse = true
	reste = minf(1.2, reste + dt) if pousse else maxf(0.0, reste - dt); charniere.rotation.x = -PI / 2.0 + 0.06 + reste * 0.18 + sin(t * (22.0 if pousse else 1.6)) * 0.012
	if reste >= 1.2: fini = true; tire = 0.12; Etat.faire(id); Sons.jouer("pli_tire", global_position); m.jeu.garder()
func _remplir(c: Node3D, h: Heros) -> void:
	fini = true
	if c: h.copies.erase(c); if h.lie == c: h.lacher()
	if c: c.effacer()
	corps.queue_free(); corps = null; Etat.faire(id); Sons.jouer("pointille", global_position); m.eclaboussure(global_position + Vector3.UP * 0.6, Color("#ff6a20"), 24); _vrai(); if corps: Modele.pop(corps)
	m.jeu.garder()
func _dessous(p: Vector3) -> float: # le sol, ou une page couchee
	var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.7, p + Vector3.DOWN * 0.9, 1, [pose_.get_rid()])); var y: float = r.position.y if r else -99.0; var s: float = m.hauteur(p.x, p.z); return maxf(y, s) if s > p.y - 0.9 and s < p.y + 0.7 else y
func _proie() -> Node3D: # la plus proche copie qu'elle voit
	var b: Node3D = null; var r := float(d.get("flair", 10.0))
	for c in m.heros.copies: if is_instance_valid(c) and not c.mort and c.id != "luciole" and not c.get("tenu"): var l: float = c.global_position.distance_to(global_position); if l < r: r = l; b = c
	return b
func _gommer(dt: float, h: Heros) -> void:
	if gourmande: var o := _proie(); if o: pts = [Vector2(o.global_position.x, o.global_position.z)]; pp_rang = 0; dodo = 1.0
	if gourmande: for x in get_tree().get_nodes_in_group("gribouillis"): if x.global_position.distance_to(global_position) < 3.0: Etat.faire(x.id); Sons.jouer("gomme", global_position); Sons.jouer("resolu", h.global_position); m.eclaboussure(x.global_position + Vector3.UP * 1.4, Color("#5a3fa0"), 40); m.jeu.garder(); x.remove_from_group("gribouillis"); x.queue_free()
	var ici: float = m.hauteur(global_position.x, global_position.z); if ici > bord_y - 0.06: sol_sur = global_position
	elif _dessous(global_position) < bord_y - 0.1: var w := sol_sur - global_position; w.y = 0.0; global_position = Vector3(global_position.x, bord_y, global_position.z) + w.limit_length(2.5 * dt); return   # la page s'est relevee sous elle : elle recule sur la terre ferme
	var but := _au_sol(pts[pp_rang]); var v := but - global_position; v.y = 0.0; arret = maxf(0.0, arret - dt)
	if v.length() < 0.12 and pts.size() > 1: pp_rang += sens; arret = 0.35; if pp_rang >= pts.size() or pp_rang < 0: sens = -sens; pp_rang = clampi(pp_rang + 2 * sens, 0, pts.size() - 1)
	if arret <= 0.0 and v.length() >= 0.12:
		var u := v.normalized(); var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.6, global_position + Vector3.UP * 0.6 + u * 1.25, 1, [pose_.get_rid()]); var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r and gourmande: # elle longe le mur
			var n: Vector3 = r.normal; n.y = 0.0; u = u - n.normalized() * u.dot(n.normalized()); if u.length() < 0.15: return
			u = u.normalized(); q.to = q.from + u * 1.0; r = get_world_3d().direct_space_state.intersect_ray(q)
		if r:
			arret = 0.6
			if pts.size() < 2: return
			sens = -sens; pp_rang = clampi(pp_rang + sens, 0, pts.size() - 1); Sons.jouer("dalle", global_position, 0.6); m.astuce("gomme", "Boing ! Ce qui est vraiment fini, la gomme ne peut plus l'effacer.")
		else:
			var p := global_position + u * minf(v.length(), float(d.get("v", 3.0)) * dt); var y := _dessous(p + u * 0.7); if y < bord_y - 0.3: corps.rotation.z = sin(t * 30.0) * 0.05; return   # elle a peur du vide
			y = _dessous(p); if y > -50.0 and y < bord_y - 0.12 and y < _dessous(global_position) - 0.005: return   # le bord penche deja
			global_position = Vector3(p.x, y if y > -50.0 else global_position.y, p.z); corps.rotation.y = lerp_angle(corps.rotation.y, atan2(u.x, u.z), dt * 6.0); pose_.rotation.y = corps.rotation.y; corps.rotation.z = sin(t * 9.0) * 0.05; corps.position.y = absf(sin(t * 9.0)) * 0.05
			var e := h.global_position - global_position; if Vector2(e.x, e.z).length() < 1.35 and absf(e.y) < 1.2 and e.dot(u) > 0.0: h.velocity += (u + Vector3(e.x, 0, e.z).normalized()) * 6.0 * dt * 10.0   # elle pousse, elle ne blesse pas
	for c in h.copies.duplicate():
		if is_instance_valid(c) and not c.mort and c.id != "luciole" and Vector2(c.global_position.x - global_position.x, c.global_position.z - global_position.z).length() < 1.7 and absf(c.global_position.y - global_position.y) < 1.6:
			h.copies.erase(c); if h.lie == c: h.lacher()
			c.effacer(); Sons.jouer("gomme", global_position); m.eclaboussure(c.global_position + Vector3.UP * 0.4, Color("#ffd0dc"), 12); m.astuce("gomme2", "Frout frout. La gomme efface tout ce qui n'est pas fini.")
