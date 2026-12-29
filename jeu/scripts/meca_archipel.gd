class_name MecaArchipel extends MecaDesert
# Les choses de l'Archipel des Coquilles : courants, mur de corail, huitres a perle, oursins, colonnes de bulles, ancre, bernard-l'ermite, l'ile qui respire.
const COQUES := ["flot", "barriere", "huitre", "oursins", "bulles", "ancrage", "bernard", "ilebaleine", "poussoir"]
var flots: Array[MeshInstance3D] = []; var debit := 1.0; var ouvert := 0.0; var chose: Objet; var parle := 0; var depart := 0.0
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0)
	match g:
		"flot": _flot()
		"barriere": _barriere()
		"huitre": _huitre()
		"oursins": _oursins()
		"bulles": _bulles()
		"ancrage":
			corps = Modele.creer("trappe"); add_child(corps); _solide(cylindre(1.05, 0.30), 0.15); fini = Etat.fait(id); ouvert = 1.0 if fini else 0.0; corps.get_node("haut").rotation.x = -2.0 * ouvert
			chose = Objet.new(); chose.m = m; chose.id = "ancre"; chose.copie = false; m.add_child(chose); chose.global_position = global_position + (Vector3(2.6, 0.1, 1.0) if fini else Vector3.UP * 0.34); chose.rotation.y = rotation.y
		"poussoir": corps = Modele.creer("poussoir"); add_child(corps); Modele.param(corps.get_node("bouton"), "allume", 0.45); position.y = m.eau - 0.80; actif = d.get("tenue", false) == false and Etat.fait(id); ouvert = 1.0 if actif else 0.0; corps.get_node("bouton").position.y = 0.70 * ouvert
		"bernard": corps = Modele.creer("bernard"); add_child(corps); add_to_group("interactif"); portee = 1.9; fini = Etat.fait(id); if fini: _maison()
		"ilebaleine":
			corps = Modele.creer("baleine", 0.0, 0.05); add_child(corps); fini = Etat.fait("baleine"); position.y = m.eau - 3.3 if fini else m.hauteur(d.p.x, d.p.y) - 2.2; corps.get_node("yeux").visible = fini; corps.get_node("baisse").visible = not fini; for i in 3: corps.get_node("bouchon%d" % i).visible = not fini
			if fini: position.x = d.nage.x; position.z = d.nage.y; rotation.y = d.nage_a
			for n in corps.get_children(): Modele.param(n, "pale", 0.0 if fini else 0.7)
			var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 2.7; s.height = 12.0; c.shape = s; c.rotation.x = PI / 2.0; c.position = Vector3(0, 1.7, -0.8); var b := StaticBody3D.new(); b.collision_layer = 1 | 16; b.collision_mask = 0; b.add_child(c); add_child(b)
func _flot() -> void: # pts : le trajet, l : demi-largeur, v : vitesse, bas : au fond, sinon a la surface, si : le fait qui l'arrete
	position = Vector3.ZERO; rotation = Vector3.ZERO; add_to_group("flots"); debit = 0.0 if d.has("si") and Etat.fait(d.si) else 1.0
	var mt := ShaderMaterial.new(); mt.shader = preload("res://shaders/flot.gdshader"); mt.set_shader_parameter("vite", float(d.v) * 1.3); mt.set_shader_parameter("fond", 0.03 if d.get("bas", false) else 0.16)
	for y: float in ([0.35, 1.2, 2.2] if d.get("bas", false) else [0.0]):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var long := 0.0; var pts: Array = d.pts; var n := 0
		for i in pts.size():
			var a: Vector2 = pts[maxi(i - 1, 0)]; var b: Vector2 = pts[mini(i + 1, pts.size() - 1)]; if pts[0] == pts[-1] and i in [0, pts.size() - 1]: a = pts[-2]; b = pts[1]
			var u := (b - a).normalized(); var c := Vector2(-u.y, u.x); if i > 0: long += pts[i].distance_to(pts[i - 1])
			for k: float in [-1.0, 1.0]:
				var q: Vector2 = pts[i] + c * k * float(d.l); st.set_uv(Vector2(long + y * 5.0, k)); st.add_vertex(Vector3(q.x, (m.hauteur(pts[i].x, pts[i].y) if d.get("bas", false) else m.eau + 0.05) + y, q.y))
			if i > 0: for k in [n - 2, n - 1, n, n, n - 1, n + 1]: st.add_index(k)
			n += 2
		var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mt; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_instance_shader_parameter("force", debit); add_child(mi); flots.append(mi)
func pousse_en(p: Vector3) -> Vector3: # ce que ce courant donne ici
	if debit < 0.5 or (p.y < m.eau - 1.6) != bool(d.get("bas", false)): return Vector3.ZERO
	var ici := Vector2(p.x, p.z); var mieux := Vector3.ZERO; var pres: float = d.l; var pts: Array = d.pts
	for i in pts.size() - 1:
		var e := ici.distance_to(Geometry2D.get_closest_point_to_segment(ici, pts[i], pts[i + 1])); if e < pres: pres = e; var u: Vector2 = (pts[i + 1] - pts[i]).normalized(); mieux = Vector3(u.x, 0, u.y) * float(d.v) * (1.0 - smoothstep(0.75, 1.0, e / float(d.l)))
	return mieux
func _barriere() -> void: # un mur de corail qui s'arrete sous l'eau : on ne passe que dessous
	var bas: float = m.hauteur(d.p.x, d.p.y); position.y = m.eau - 1.45 if not (d.has("cond") or d.has("sous")) else bas + float(d.get("sous", 0.0)); depart = position.y; var n := roundi(d.l / 3.0); actif = d.has("cond") and (Etat.fait(id) if d.get("garde", false) else _conditions()); ouvert = 1.0 if actif else 0.0; position.y = depart - 5.4 * ouvert
	for i in n: var o := Modele.creer("barrierecorail", 0.0, 0.02); add_child(o); Modele.effacable(o, 0.02); o.position.x = (i - (n - 1) / 2.0) * 3.0; o.rotation.y = PI * (i % 2)
	_solide(boite(Vector3(d.l, 14.0, 0.7)), 7.0, 1 | 16); if actif: coll.collision_layer = 0; corps_visible(false)
func corps_visible(v: bool) -> void: for o in get_children(): if o is Node3D and not o is StaticBody3D: o.visible = v
func _bulles() -> void: # une colonne de bulles : ici, il y a quelque chose
	corps = Node3D.new(); add_child(corps); var c := CPUParticles3D.new(); c.amount = 9 if Etat.finesse == 2 else 6; c.lifetime = 3.4; c.preprocess = 3.4; c.direction = Vector3.UP; c.spread = 6.0; c.initial_velocity_min = 1.0; c.initial_velocity_max = 1.5; c.gravity = Vector3.ZERO; c.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; c.emission_sphere_radius = 0.7; c.scale_amount_min = 0.5; c.scale_amount_max = 1.5
	var s := SphereMesh.new(); s.radius = 0.09; s.height = 0.18; s.radial_segments = 8; s.rings = 4; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("#e4fdff"); s.material = mt; c.mesh = s; c.position.y = 0.3; corps.add_child(c)
func _oursins() -> void: # t : demi-tailles ; trou : rayon laisse libre au milieu
	add_to_group("oursins"); var r := RandomNumberGenerator.new(); r.seed = int(d.p.x * 7.0 + d.p.y); var l: Array[Transform3D] = []; var t0: Vector2 = d.t; var pas := 1.0; var x := -t0.x + 0.5
	while x < t0.x:
		var z := -t0.y + 0.5
		while z < t0.y:
			var q := Vector2(x + r.randf_range(-0.3, 0.3), z + r.randf_range(-0.3, 0.3)); z += pas
			if q.length() < float(d.get("trou", 0.0)) + 0.3: continue
			var h: float = m.hauteur(global_position.x + q.x, global_position.z + q.y); if h > global_position.y + 0.8: continue
			l.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.9, 1.35)), Vector3(q.x, h - global_position.y, q.y)))
		x += pas
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("oursin"); mm.instance_count = l.size(); for i in l.size(): mm.set_instance_transform(i, l[i])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = Modele.mat(0.0, 0.0, 0.014); if Etat.finesse < 2: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
func pique(p: Vector3, marge := 0.0) -> bool: # les pieds dans les epines
	var v := p - global_position; return absf(v.x) < d.t.x + marge and absf(v.z) < d.t.y + marge and Vector2(v.x, v.z).length() > float(d.get("trou", 0.0)) - marge and p.y < m.hauteur(p.x, p.z) + 0.55 + marge
func _huitre() -> void:
	corps = Modele.creer("huitre"); add_child(corps); _solide(cylindre(1.15, 1.2), 0.6); add_to_group("interactif"); portee = 2.6; fini = Etat.fait(id); actif = fini or _conditions(); ouvert = 1.0 if actif else 0.0; Modele.param(corps.get_node("perle"), "couleur", Color(d.c)); Modele.param(corps.get_node("perle"), "allume", 0.35); corps.get_node("perle").visible = not fini; _valve()
	for i in d.get("fils", []).size(): var x := MecaFalaises.new(); x.m = m; x.d = {"g": "fil", "id": d.cond[i]}; add_child(x); x._perles(d.fils[i], global_position + Vector3.UP * 1.1)
func _valve() -> void: corps.get_node("haut").rotation.x = -1.15 * ouvert
func _maison() -> void: vue = Modele.creer("coquille"); vue.get_node("nez").visible = false; add_child(vue); vue.scale = Vector3.ONE * 0.62; vue.position = Vector3(0, 0.16, -0.26)
func invite() -> String:
	match g:
		"huitre": return "" if fini else ("Prendre la perle" if actif else "Frapper à la coquille")
		"bernard": return "Dire bonjour" if fini else "Parler au petit bernard"
	return ""
func agir(h: Heros) -> void:
	match g:
		"huitre":
			if not actif: m.hud.parler("Ougo", ["Elle est fermée. Elle me regarde d'un drôle d'œil.", "Suivons ses colliers de perles : ils disent où aller."]); return
			fini = true; Etat.faire(id); h.geste = 1.2; Sons.jouer("gagne", h.global_position); m.eclaboussure(global_position + Vector3.UP, Color(d.c), 20); var p: Node3D = corps.get_node("perle"); var w := create_tween(); w.tween_property(p, "position:y", p.position.y + 1.6, 0.9).set_trans(Tween.TRANS_BACK); w.tween_property(p, "scale", Vector3.ONE * 0.02, 0.3); w.tween_callback(p.hide)
			var n := 0; for b in m.d.buts: n += int(Etat.fait(b[0]))
			m.hud.gain(d.nom + " !", "Il en reste %d à trouver." % (m.d.buts.size() - n) if n < m.d.buts.size() else m.d.buts_finis); m.jeu.garder()
		"bernard":
			parle += 1; m.hud.parler("Petit bernard", ["Entre ! Enfin, non. C'est tout petit. Mais entre !"] if fini else [["Ne regarde pas derrière !", "J'ai perdu ma maison. Il me faudrait une coquille. Ronde, si possible."], ["Une coquille-berceau, ce serait parfait.", "Pose-la juste à côté de moi. Et tourne-toi."]][mini(parle - 1, 1)])
func _process(_dt: float) -> void: pass
func _physics_process(dt: float) -> void:
	t += dt; var h: Heros = m.heros
	match g:
		"flot":
			if d.has("si"):
				var but := 0.0 if Etat.fait(d.si) else 1.0; if debit != but: debit = move_toward(debit, but, dt); for f in flots: f.set_instance_shader_parameter("force", debit)
		"barriere":
			if d.has("cond") and not actif and _conditions(): actif = true; coll.collision_layer = 0; Sons.jouer("porte", global_position); m.hud.toast("Le corail se replie dans le sable !"); if d.get("garde", false): Etat.faire(id); Sons.jouer("resolu", h.global_position); m.jeu.garder()
			if actif and ouvert < 1.0: ouvert = minf(1.0, ouvert + dt * 0.7); position.y = depart - 5.4 * smoothstep(0.0, 1.0, ouvert); if ouvert == 1.0: corps_visible(false)
		"poussoir": # une pierre que sa bulle fait monter pousse le bouton
			var pousse := false; for o in h.copies: if is_instance_valid(o) and o is Objet and not o is ObjetArchipel and is_instance_valid(o.bulle) and o.bulle and Vector2(o.global_position.x - global_position.x, o.global_position.z - global_position.z).length() < 1.5 and o.global_position.y + float(o.info.boite.y if o.info.has("boite") else 0.8) > m.eau - 0.15: pousse = true
			if d.get("tenue", false):
				if pousse != actif: actif = pousse; m.etats[id] = pousse; Sons.jouer("dalle", global_position, 1.0 if pousse else 0.6)
			elif pousse and not actif: actif = true; Etat.faire(id); Sons.jouer("dalle", global_position); Sons.jouer("resolu", h.global_position); m.jeu.garder()
			ouvert = move_toward(ouvert, 1.0 if actif else 0.0, dt * 3.0); corps.get_node("bouton").position.y = 0.70 * ouvert
		"oursins":
			for b in get_tree().get_nodes_in_group("bulles"):
				if not b.mort and is_instance_valid(b.hote) and b.hote and pique(b.hote.global_position):
					m.astuce("oursin", "Pop ! Les épines crèvent les bulles. Il faut marcher plus haut qu'elles."); b.crever(true)
		"huitre":
			if not actif and _conditions(): actif = true; Sons.jouer("resolu", global_position); m.hud.toast("Une huître s'ouvre, quelque part…" if h.global_position.distance_to(global_position) > 14.0 else "L'huître s'ouvre !"); m.jeu.garder()
			if actif and ouvert < 1.0: ouvert = minf(1.0, ouvert + dt * 0.8); _valve()
			elif not actif: corps.get_node("haut").rotation.x = -0.05 * maxf(0.0, sin(t * 1.3))
			if not fini: corps.get_node("perle").rotation.y = t
		"ancrage":
			if not fini and chose.global_position.y > global_position.y + 1.8: fini = true; Etat.faire(id); Sons.jouer("resolu", global_position); m.jeu.garder()
			if fini and ouvert < 1.0: ouvert = minf(1.0, ouvert + dt); corps.get_node("haut").rotation.x = -2.0 * ouvert; if ouvert == 1.0: coll.collision_layer = 0
		"bernard":
			corps.position.y = 0.02 * sin(t * 9.0) if not fini else 0.0; var v := h.global_position - global_position; if v.length() < 6.0: rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), dt * 4.0)
			if not fini: for o in h.copies: if is_instance_valid(o) and o is ObjetDesert and o.id == "coquille" and not o.mort and h.monture != o and o.global_position.distance_to(global_position) < 1.9:
				fini = true; h.copies.erase(o); o.effacer(); _maison(); Modele.pop(vue); Etat.faire(id); Sons.jouer("resolu", global_position); var c := range(1, 6).filter(func(i: int) -> bool: return Etat.fait("ar_bernard_%d" % i)).size(); m.hud.toast("Une maison toute neuve ! (%d sur 5)" % c); m.jeu.garder(); break
		"ilebaleine": # elle retient son souffle : elle tremble, puis se reprend
			if fini: # elle flotte, elle chante, et elle souffle
				corps.position.y = sin(t * 0.8) * 0.16; corps.rotation.z = sin(t * 0.5) * 0.03; corps.get_node("queue").rotation.x = sin(t * 0.8) * 0.2; corps.get_node("nageoireG").rotation.z = sin(t * 0.8) * 0.18; corps.get_node("nageoireD").rotation.z = -sin(t * 0.8) * 0.18; if fmod(t, 11.0) < dt: Sons.jouer("baleine_chant", global_position, 0.7)
				if fmod(t, 11.0) < 1.4 and fmod(t, 0.1) < dt: m.eclaboussure(global_position + global_basis * Vector3(0, 5.0 + fmod(t, 11.0) * 1.6, 0.9), Color("#e4fdff"), 7)
				return
			var e := maxf(0.0, sin(t * 0.7)); corps.scale = Vector3(1.0 + 0.012 * e + 0.004 * sin(t * 23.0) * e, 1.0 + 0.02 * e, 1.0); corps.get_node("nageoireG").rotation.z = -0.06 * e; corps.get_node("nageoireD").rotation.z = 0.06 * e
