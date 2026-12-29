class_name MecaPapier extends MecaPlateau
# Le Coeur du Blanc : ce qui est en pointille attend sa peinture, ce qui est plie attend qu'on le tire, et la gomme repasse.
const FEUILLES := ["pointille", "pli", "gomme", "seche"]
const VIVANTS := ["tambour", "eventail", "geyser", "grenouille", "marcheur", "orage", "miroir", "feu", "champilampe"]   # ceux-la gardent leur pouvoir une fois peints
var flou: ShaderMaterial; var languette: Node3D; var charniere: Node3D; var h0 := 0.0; var tire := 0.0; var pts: Array = []; var sens := 1; var pp_rang := 0; var arret := 0.0; var pose_: PhysicsBody3D; var secoue := 0.0
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0); fini = Etat.fait(id)
	match g:
		"pointille":
			if fini: _vrai(); return
			corps = Modele.creer(d.e, 0.0, 0.0); add_child(corps); flou = ShaderMaterial.new(); flou.shader = preload("res://shaders/pointille.gdshader")
			for x in Modele.maillages(corps): x.material_override = flou; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_to_group("interactif"); add_to_group("pointilles"); portee = 2.6
		"pli": # la charniere est au bord, la page se couche vers l'avant
			charniere = Node3D.new(); add_child(charniere); corps = Modele.creer("pagepliee"); charniere.add_child(corps); corps.scale = Vector3(d.get("l", 3.0) / 3.0, 1.0, d.get("n", 6.0) / 6.0)
			pose_ = AnimatableBody3D.new(); pose_.sync_to_physics = false; pose_.collision_layer = 1 | 16; pose_.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = boite(Vector3(d.get("l", 3.0), 0.24, d.get("n", 6.0))); c.position = Vector3(0, -0.12, d.get("n", 6.0) / 2.0); pose_.add_child(c); charniere.add_child(pose_)
			languette = Modele.creer("languette"); add_child(languette); languette.position = Vector3(0, 1.5, 0.35); Modele.param(languette, "vif", 1.0); languette.add_to_group("liable"); languette.add_to_group("loin"); tire = 1.0 if fini else 0.0; _pencher(); if fini: languette.remove_from_group("liable"); languette.visible = false
		"gomme":
			corps = Modele.creer("gomme"); add_child(corps); Modele.param(corps, "vif", 1.0); pose_ = AnimatableBody3D.new(); pose_.sync_to_physics = false; pose_.collision_layer = 1; pose_.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = boite(Vector3(1.5, 1.3, 1.9)); c.position.y = 0.65; pose_.add_child(c); add_child(pose_)
			pts = d.pts; global_position = _au_sol(pts[0])
		"seche": pass
func _au_sol(p: Vector2) -> Vector3: return Vector3(p.x, m.hauteur(p.x, p.y), p.y)
func _pencher() -> void: charniere.rotation.x = lerpf(-PI / 2.0 + 0.06, 0.0, tire)   # debout, puis couchee sur l'autre rive
func _vrai() -> void: # peint pour de bon : rien ne l'efface plus
	remove_from_group("interactif"); remove_from_group("pointilles")
	if d.e in VIVANTS:
		var o: Node3D = m.creer_copie(d.e, position, rotation.y, false); Modele.param(o.corps, "vif", 1.0); o.remove_from_group("liable"); o.set_meta("fige", true); return
	corps = Modele.creer(d.e); add_child(corps); Modele.param(corps, "vif", 1.0); var i: Dictionary = Empreintes.TOUT[d.e]; _solide(boite(i.get("boite", Vector3.ONE)), i.get("h", 0.5), 1 | 16)
func invite() -> String: return "Regarder le dessin" if g == "pointille" and not fini else ""
func agir(_h: Heros) -> void: m.hud.parler("Ougo", d.get("txt", ["Quelqu'un a commencé un dessin ici, puis plus rien.", "On dirait la forme de quelque chose que je connais."]))
func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	match g:
		"pointille":
			if fini: return
			flou.set_shader_parameter("proche", move_toward(flou.get_shader_parameter("proche") if flou.get_shader_parameter("proche") else 0.0, 1.0 if Etat.courant() == d.e and h.global_position.distance_to(global_position) < 6.0 else 0.0, dt * 3.0))
			for c in h.copies:
				if is_instance_valid(c) and c.id == d.e and not c.mort and Vector2(c.global_position.x - global_position.x, c.global_position.z - global_position.z).length() < d.get("r", 1.5) and absf(c.global_position.y - global_position.y) < 1.8: _remplir(c, h); return
		"pli":
			if fini and tire >= 1.0: return
			if fini:
				tire = minf(1.0, tire + dt * (0.35 + tire * 2.2)); _pencher()
				if tire >= 1.0: Sons.jouer("pli_pose", global_position); m.secousse(0.25); m.poussiere(charniere.global_transform * Vector3(0, 0, d.get("n", 6.0)))
			elif h.lie == languette: # reculer en tenant la liane
				var l := Vector2(h.global_position.x - languette.global_position.x, h.global_position.z - languette.global_position.z).length(); if h0 <= 0.0: h0 = l
				secoue = clampf((l - h0) / 1.6, 0.0, 1.0); charniere.rotation.x = -PI / 2.0 + 0.06 + secoue * 0.16 + sin(t * 30.0) * 0.01 * secoue; languette.position.z = 0.35 + secoue * 0.5
				if secoue >= 1.0: h.lacher(); fini = true; languette.remove_from_group("liable"); languette.visible = false; tire = 0.10; Etat.faire(id); Sons.jouer("pli_tire", global_position); m.jeu.garder()
			else: h0 = 0.0; secoue = move_toward(secoue, 0.0, dt * 2.0); charniere.rotation.x = -PI / 2.0 + 0.06 + secoue * 0.16; languette.position.z = 0.35 + secoue * 0.5 + sin(t * 2.0) * 0.03
		"gomme": _gommer(dt, h)
		"seche": # il faut que la peinture ait le temps de secher
			if fini: return
			reste = reste + dt if m.est_actif(d.dalle) else 0.0
			if reste >= d.get("t", 7.0): fini = true; Etat.faire(id); Sons.jouer("resolu", h.global_position); m.jeu.garder(); m.hud.toast("C'est sec !")
func _remplir(c: Node3D, h: Heros) -> void:
	fini = true
	if c: h.copies.erase(c); if h.lie == c: h.lacher()
	if c: c.effacer()
	corps.queue_free(); corps = null; Etat.faire(id); Sons.jouer("pointille", global_position); m.eclaboussure(global_position + Vector3.UP * 0.6, Color("#ff6a20"), 24); _vrai(); if corps: Modele.pop(corps)
	m.jeu.garder()
func _gommer(dt: float, h: Heros) -> void:
	var but := _au_sol(pts[pp_rang]); var v := but - global_position; v.y = 0.0; arret = maxf(0.0, arret - dt)
	if v.length() < 0.12: pp_rang += sens; arret = 0.35; if pp_rang >= pts.size() or pp_rang < 0: sens = -sens; pp_rang = clampi(pp_rang + 2 * sens, 0, pts.size() - 1)
	if arret <= 0.0 and v.length() >= 0.12:
		var u := v.normalized(); var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.6, global_position + Vector3.UP * 0.6 + u * 1.25, 1, [pose_.get_rid()]); var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r: sens = -sens; pp_rang = clampi(pp_rang + sens, 0, pts.size() - 1); arret = 0.6; Sons.jouer("dalle", global_position, 0.6); m.astuce("gomme", "Boing ! Ce qui est vraiment fini, la gomme ne peut plus l'effacer.")
		else:
			var p := global_position + u * minf(v.length(), float(d.get("v", 3.0)) * dt); global_position = Vector3(p.x, m.hauteur(p.x, p.z), p.z); corps.rotation.y = lerp_angle(corps.rotation.y, atan2(u.x, u.z), dt * 6.0); pose_.rotation.y = corps.rotation.y; corps.rotation.z = sin(t * 9.0) * 0.05; corps.position.y = absf(sin(t * 9.0)) * 0.05
			var e := h.global_position - global_position; if Vector2(e.x, e.z).length() < 1.35 and absf(e.y) < 1.2 and e.dot(u) > 0.0: h.velocity += (u + Vector3(e.x, 0, e.z).normalized()) * 6.0 * dt * 10.0   # elle pousse, elle ne blesse pas
	for c in h.copies.duplicate():
		if is_instance_valid(c) and not c.mort and c.id != "luciole" and Vector2(c.global_position.x - global_position.x, c.global_position.z - global_position.z).length() < 1.7 and absf(c.global_position.y - global_position.y) < 1.6:
			h.copies.erase(c); if h.lie == c: h.lacher()
			c.effacer(); Sons.jouer("gomme", global_position); m.eclaboussure(c.global_position + Vector3.UP * 0.4, Color("#ffd0dc"), 12); m.astuce("gomme2", "Frout frout. La gomme efface tout ce qui n'est pas fini.")
