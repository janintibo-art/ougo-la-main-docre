class_name MecaFalaises extends MecaDesert
# Les choses des Falaises : Eventines sauvages, Grands Vents, moulinets, cages de vent, filets colle-doigts, galet boudeur, herses, perchoirs, boites a lettres, chardons, oisillons, cerfs-volants.
const PLUMES := ["courant", "grandvent", "moulinet", "oisillon", "kite", "cagevent", "filet", "galet", "hersevent", "perchoir", "boitelettres", "chardon", "girouette", "nuagesauvage", "chaussette", "corde", "nuees", "foin", "virgule", "vieux", "butvent"]
const VERT := Color("#7dffb0"); const VENTS := {"fa_vent_m": Color("#ff6f61"), "fa_vent_d": Color("#ffd93b"), "fa_vent_s": Color("#35c9c0")}
var ruban: Ruban; var tourne := false; var obst: Object = null; var perles: MultiMeshInstance3D; var fil: PackedVector3Array; var allume := 0.0; var chose: Objet; var courbe: Curve3D; var plumes: MultiMeshInstance3D; var long := 0.0; var vol := 0.0; var base := Vector3.ZERO; var tours := 0.0; var nom_dit := 0.0; var pose_t := 0.0
static func vents_libres() -> int: return int(Etat.fait("fa_vent_m")) + int(Etat.fait("fa_vent_d")) + int(Etat.fait("fa_vent_s"))
static func oisillons() -> int: return range(1, 6).filter(func(i: int) -> bool: return Etat.fait("fa_oisillon_%d" % i)).size()
func _ready() -> void:
	g = d.g; id = d.get("id", ""); rotation.y = d.get("a", 0.0); base = position
	match g:
		"courant": _courant()
		"grandvent": _grand()
		"butvent": add_to_group("cibles_vent")   # rien a voir : le vent et la visee s'y accrochent
		"moulinet":
			corps = Modele.creer("moulinet", 0.0, 0.02); add_child(corps); corps.position.y = d.y; add_to_group("cibles_vent"); if d.get("couchee", false): corps.rotation.x = -PI / 2.0
			if d.has("pied"): var o := Modele.creer("potence" if d.y > 2.5 else "potencebasse", 0.0, 0.02); add_child(o); if d.y > 2.5: o.position.z = -1.8
			fini = Etat.fait(id) and not d.get("tenue", false); if d.has("perles"): _perles(global_position + Vector3.UP * float(d.y), d.perles)
		"oisillon": corps = Modele.creer("oisillon"); add_child(corps); corps.position.y = d.y; add_to_group("cibles_vent"); if d.y > 0.6: _perche(d.y); if Etat.fait(id): fini = true; vol = 1.0; global_position = _nid(); corps.position = Vector3.ZERO
		"kite":
			var b := Modele.creer("kitepiquet"); add_child(b); corps = Modele.creer("cerfvolant", 0.0, 0.02); add_child(corps); add_to_group("cibles_vent"); fini = Etat.fait(id); vol = 1.0 if fini else 0.0; _kite(0.0)
		"cagevent": _cage()
		"filet": _filet()
		"galet": _galet()
		"hersevent":
			corps = Node3D.new(); add_child(corps); var n := roundi(d.l); for i in n: for j in ceili(d.haut / 4.0): var o := Modele.creer("hersevent"); corps.add_child(o); o.position = Vector3((i - (n - 1) / 2.0) * d.l / n, j * 4.0, 0.0); o.scale.x = d.l / n
			_solide(boite(Vector3(d.l + 0.8, d.haut + 4.0, 0.7)), d.haut / 2.0, 1 | 16); fini = Etat.fait(id); if fini: ouvre = 1.0; coll.collision_layer = 0
		"perchoir": corps = Modele.creer("perchoir"); add_child(corps); vue = Modele.creer("pteroperche"); add_child(vue); vue.position.y = 1.45; vue.scale = Vector3.ONE * 0.75; add_to_group("interactif"); portee = 2.0
		"boitelettres":
			corps = Modele.creer("boitelettres" if d.t.y > 3.0 else "boitepetite", 0.0, 0.02); add_child(corps); corps.scale = Vector3(d.t.x / (3.0 if d.t.y > 3.0 else 2.8), 1.0, d.t.y / (4.0 if d.t.y > 3.0 else 2.8)); _solide(boite(Vector3(d.t.x, 0.3, d.t.y)), 0.15); add_to_group("cibles_vent"); fini = Etat.fait(id)
		"chardon": corps = Modele.creer("chardon", 0.0, 0.02); add_child(corps); corps.position.y = d.y
		"girouette": corps = Modele.creer("girouette", 0.0, 0.03); add_child(corps); _solide(cylindre(0.4, 3.0), 1.5); add_to_group("interactif"); portee = 2.4; for n in corps.get_children(): n.set_meta("p", n.position)
		"nuagesauvage": chose = ObjetFalaises.new(); chose.m = m; chose.id = "nuagedodu"; chose.copie = false; chose.retour = true; chose.position = position; m.add_child(chose); add_to_group("interactif"); portee = 3.0; _marque(1.8)
		"chaussette": corps = Modele.creer("chaussettevent", 0.0, 0.02); add_child(corps); corps.scale = Vector3.ONE * float(d.get("s", 1.0)); k = float(vents_libres()) / 3.0
		"corde": corps = Modele.creer(d.m, 0.0, 0.02); add_child(corps); if vents_libres() >= int(d.n): queue_free()
		"nuees": _nuees()
		"virgule": # sur son perchoir ; a la fin, ils sont deux
			var p := Modele.creer("perchoir"); add_child(p); corps = Modele.creer("pteroperche"); add_child(corps); corps.position.y = 1.45; add_to_group("interactif"); portee = 2.4; if Etat.fait("auvent"): vue = Modele.creer("pteroperche"); add_child(vue); vue.position = Vector3(0.75, 1.2, 0.1); vue.scale = Vector3.ONE * 0.85; corps.position.x = -0.2
		"vieux": corps = Modele.creer("auvent", 0.0, 0.035); add_child(corps); for n in ["dort", "coquille", "grandeG", "grandeD"]: corps.get_node(n).visible = false
		"foin": corps = Modele.creer("tasfoin", 0.0, 0.025); add_child(corps); _solide(cylindre(1.35, 0.9), 0.45)
# ------------------------------------------------------------ le vent du pays
func _courant() -> void:
	if d.has("colonne"): # un tres vieux vent, tout droit vers le haut
		ruban = Ruban.creer(m, self, Color(d.get("c", "#4fd8d0"))); ruban.colonne = true; ruban.vieux = true; ruban.toise = d.haut; ruban.pen_max = d.pen; ruban.large = d.colonne; ruban.recul = d.get("recul", 0.0); add_child(ruban)
	else:
		corps = Modele.creer("eventail"); add_child(corps); corps.scale = Vector3.ONE * 1.1; for n in corps.get_children(): n.set_meta("p", n.position)
		ruban = Ruban.creer(m, self, ObjetFalaises.PAYS); ruban.long_max = d.get("l", Ruban.LONG); ruban.droit = d.get("droit", false); add_child(ruban); _solide(boite(Vector3(0.9, 1.3, 0.5)), 0.65, 4)
	if d.has("apprend"): add_to_group("interactif"); portee = 2.6; _marque(2.1)
	ruban.vif = _conditions(); if corps: corps.visible = ruban.vif; coll.collision_layer = 4 if ruban.vif else 0
func _souffle(dt: float) -> void:
	var ok := _conditions(); if ok != ruban.vif: ruban.vif = ok; if ok: Sons.jouer("eventine", global_position); if corps: Modele.pop(corps)
	if corps:
		corps.visible = ok; coll.collision_layer = 4 if ok else 0; corps.get_node("roue").rotation.y = sin(t * 8.0) * 0.4; corps.get_node("joues").scale = Vector3.ONE * (1.1 + sin(t * 4.6) * 0.10)
	bruit -= dt; if ok and bruit <= 0.0 and m.heros.global_position.distance_to(global_position) < 16.0: bruit = 2.0; Sons.jouer("ruban", global_position, 0.35)
	if marque: marque.visible = not Etat.connus.has(d.apprend); marque.rotation.y = -rotation.y + sin(t * 1.5) * 0.4; marque.position.y = 2.1 + sin(t * 2.5) * 0.08
	if d.has("danse"): # une boule de duvet monte et retombe sans fin dans la colonne : toute la regle en une image
		if vue == null: vue = Modele.creer("plumegraine", 0.0, 0.012); vue.scale = Vector3.ONE * 1.3; m.add_child(vue); vol = 0.0
		var h := ruban.haut * absf(sin(vol)); vol += dt * 0.55; vue.global_position = ruban.pied + ruban.dir * (ruban.axe + sin(t * 1.3) * 0.3) + ruban.cote * cos(t * 1.7) * 0.4 + Vector3.UP * (0.6 + h * 0.9); vue.rotation = Vector3(sin(t) * 0.4, t, 0.0); vue.visible = ok and ruban.bute
# ------------------------------------------------------------ les Grands Vents : une route dans le ciel, pour qui a des plumes
func _grand() -> void:
	add_to_group("grandsvents"); rotation = Vector3.ZERO; position = Vector3.ZERO; courbe = Curve3D.new(); courbe.bake_interval = 0.5; var p: Array = d.pts; var n := p.size(); var tour: bool = d.get("boucle", false)
	for i in n: var a: Vector3 = p[(i - 1 + n) % n] if tour or i > 0 else p[i]; var b: Vector3 = p[(i + 1) % n] if tour or i < n - 1 else p[i]; var e := (b - a) * 0.17; courbe.add_point(p[i], -e, e)
	if tour: var e: Vector3 = (p[1] - p[n - 1]) * 0.17; courbe.add_point(p[0], -e, e)
	long = courbe.get_baked_length(); actif = _conditions(); plumes = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("plumecraie"); mm.instance_count = mini(150, int(long * (1.3 if long < 200.0 else 0.5))); plumes.multimesh = mm
	plumes.material_override = Modele.mat(0.0, 0.25, 0.0); plumes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; plumes.custom_aabb = AABB(Vector3(-80, -10, -80), Vector3(160, 50, 160)); add_child(plumes); plumes.set_instance_shader_parameter("couleur", Color(d.c)); plumes.set_instance_shader_parameter("vif", 1.0); plumes.visible = actif
func emporte(h: Heros, dt: float) -> bool:
	if not actif: return false
	var p := h.global_position + Vector3.UP * 0.9; var o := courbe.get_closest_offset(p); var q := courbe.sample_baked(o); if p.distance_to(q) > 2.3 or (o > long - 0.6 and not d.get("boucle", false)): return false
	var u := (courbe.sample_baked(fposmod(o + 1.6, long) if d.get("boucle", false) else minf(o + 1.6, long)) - q).normalized(); var i := Vector3(h.e.dir.x, 0, h.e.dir.y).limit_length(1.0) if not h.bloque else Vector3.ZERO; i -= u * i.dot(u)
	h.velocity = h.velocity.move_toward(u * 8.0 + (q - p).limit_length(1.0) * 1.5 + i * 4.6, 90.0 * dt); h.porte = 0.2; if i.length() < 0.3: h.corps.rotation.y = lerp_angle(h.corps.rotation.y, atan2(u.x, u.z), minf(1.0, dt * 4.0))
	bruit -= dt; if bruit <= 0.0: bruit = 2.0; Sons.jouer("grand_vent", p, 0.6)
	return true
func _process(_dt: float) -> void:
	if g != "grandvent" or not actif: return
	var c := get_viewport().get_camera_3d(); if c == null: return
	var n := plumes.multimesh.instance_count
	for i in n:
		var o := fposmod(i * long / n + t * 6.5, long); var q := courbe.sample_baked(o); if c.global_position.distance_to(q) > 95.0: plumes.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), q)); continue
		var u := (courbe.sample_baked(minf(o + 0.8, long)) - q); if u.length() < 0.05: u = Vector3.FORWARD
		var b := Basis.looking_at(u.normalized() if absf(u.normalized().y) < 0.98 else Vector3(0.1, 1, 0).normalized()); var a := i * 2.4 + t * 0.5; q += b.x * cos(a) * 1.2 + b.y * (sin(a) * 0.7); var s := clampf(minf(o, long - o) * 0.5, 0.02, 1.0) if not d.get("boucle", false) else 1.0
		plumes.multimesh.set_instance_transform(i, Transform3D(b * Basis(Vector3.FORWARD, sin(a + t) * 0.6), q).scaled_local(Vector3.ONE * s * 1.1))
# ------------------------------------------------------------ les cibles du vent
func cible() -> Vector3: return global_position + Vector3.UP * (float(d.get("y", 0.0)) if g != "kite" else 0.8)
func rayon_c() -> float: return 0.9 if g == "moulinet" else (1.2 if g == "boitelettres" else 0.5)
func prise() -> bool: return fini or (g == "butvent" and Etat.fait(d.fait))
func _perles(de: Vector3, a: Vector3) -> void: # une guirlande : de ce qu'il faut reussir a ce que ca ouvre
	fil = PackedVector3Array(); var l := de.distance_to(a); var n := maxi(8, int(l / 0.7)); perles = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var s := SphereMesh.new(); s.radius = 0.09; s.height = 0.18; s.radial_segments = 6; s.rings = 3; mm.mesh = s; mm.instance_count = n
	for i in n: var q := i / float(n - 1); var p := de.lerp(a, q) + Vector3.DOWN * sin(q * PI) * minf(l * 0.05, 1.2); fil.append(p); mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, p))
	perles.multimesh = mm; perles.top_level = true; perles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; perles.material_override = BulleBlanche.uni(Color("#d9cfe6")).duplicate(); add_child(perles); perles.global_transform = Transform3D.IDENTITY; allume = 1.0 if _reussi() else 0.0; perles.material_override.albedo_color = Color("#3fe08a") if allume >= 1.0 else Color("#d9cfe6")
func _reussi() -> bool: return fini or (id != "" and Etat.fait(id))
func _courir(dt: float) -> void: # les perles vertes courent jusqu'a ce que ca ouvre
	if perles == null or allume >= 1.0 or not _reussi(): return
	allume = minf(1.0, allume + dt / 1.2); var n := fil.size(); for i in n: var e := 1.0 + 1.6 * maxf(0.0, 1.0 - absf(i / float(n) - allume) * 9.0); perles.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * e), fil[i]))
	perles.material_override.albedo_color = Color("#d9cfe6").lerp(Color("#3fe08a"), allume)
func _touche_vent(dt: float, faut: float) -> bool: # vrai quand le vent a tenu assez longtemps, avec le meme obstacle
	var r := Vent.souffle_sur(m, cible(), rayon_c()); var etait := tourne; tourne = r != null
	if r: var q: Object = r.quoi if r.quoi and is_instance_valid(r.quoi) else r.source; if q != obst: obst = q; pose_t = 0.0
	if tourne and not etait: Sons.jouer("ting_vent", cible(), 0.8); m.eclaboussure(cible(), VERT, 8)
	pose_t = pose_t + dt if tourne else 0.0; return pose_t >= faut
func _gagner(quoi := "resolu") -> void: fini = true; Etat.faire(id); Sons.jouer(quoi, cible()); m.eclaboussure(cible(), VERT, 18); m.jeu.garder()
func _moulin(dt: float) -> void:
	if not fini:
		var ok := _touche_vent(dt, d.get("temps", 1.0))
		if d.get("tenue", false): m.etats[id] = tourne
		elif ok and d.has("avec"):
			for x in get_tree().get_nodes_in_group("cibles_vent"): if x.id == d.avec and x.tourne and x.pose_t >= 1.0: _gagner(); x._gagner(); break
		elif ok: _gagner()
	tours = move_toward(tours, 6.0 if tourne else (1.4 if fini else 0.0), dt * 7.0); var r: Node3D = corps.get_node("roue"); r.rotation.z += tours * dt; Modele.param(corps, "allume", 0.22 if tourne or fini else 0.0)
	bruit -= dt; if tourne and bruit <= 0.0: bruit = 1.0; Sons.jouer("moulinet", cible(), 0.5)
# ------------------------------------------------------------ oisillons et cerfs-volants
func _perche(y: float) -> void: var o := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.07; c.bottom_radius = 0.12; c.height = y; c.radial_segments = 7; o.mesh = c; o.position.y = y / 2.0; o.material_override = Modele.mat(); o.set_instance_shader_parameter("couleur", Color("#a8645a")); add_child(o); chose = null; vue = o
func _nid() -> Vector3: var n: Vector2 = m.d.nichoir; var i := int(id.right(1)); var a := i * 0.55 - 1.65; var p := Vector3(n.x + sin(a) * 1.5, 0.0, n.y + cos(a) * 1.5); p.y = m.hauteur(p.x, p.z); return p
func _oisillon(dt: float) -> void:
	corps.get_node("aileG").rotation.z = sin(t * (22.0 if vol > 0.0 and vol < 1.0 else 3.0)) * (0.8 if vol > 0.0 and vol < 1.0 else 0.15); corps.get_node("aileD").rotation.z = -corps.get_node("aileG").rotation.z; corps.get_node("tete").rotation.z = sin(t * 1.9) * 0.2
	if not fini:
		if _touche_vent(dt, 0.5):
			fini = true; Etat.faire(id); Sons.jouer("oisillon", cible()); m.eclaboussure(cible(), Color("#ffd93b"), 14); m.hud.toast("Un oisillon a osé ! Il plane jusqu'au village. (%d sur 5)" % oisillons()); base = cible(); if vue: vue.top_level = true
		elif m.heros.global_position.distance_to(global_position) < 2.2 and nom_dit <= 0.0: nom_dit = 12.0; Sons.jouer("oisillon", cible(), 0.6); m.hud.toast("Il a peur de sauter. Il lui faudrait un peu de vent sous le ventre.")
	elif vol < 1.0: var f := _nid(); var l := base.distance_to(f); vol = minf(1.0, vol + dt * 7.0 / l); global_position = base.lerp(f, vol) + Vector3.UP * sin(vol * PI) * minf(7.0, l * 0.25); corps.position = Vector3.ZERO; rotation.y = atan2(f.x - base.x, f.z - base.z)
	else: corps.position.y = absf(sin(t * 3.0 + id.length() + int(id.right(1)))) * 0.08
func _kite(dt: float) -> void:
	vol = move_toward(vol, 1.0 if fini else 0.0, dt * 0.7); var e := smoothstep(0.0, 1.0, vol); corps.position = Vector3(sin(t * 0.9) * 0.5 * e, 1.0 + 3.0 * e + sin(t * 1.4) * 0.2 * e, -1.2 * e + 0.12); corps.rotation = Vector3(lerpf(2.7, -0.35, e), 0.0, sin(t * 1.2) * 0.15 * e); corps.get_node("queue").rotation.z = sin(t * 3.0) * 0.25
	if not fini and dt > 0.0 and _touche_vent(dt, 0.4): _gagner("ambre"); Etat.ambres += 1; Etat.change.emit(); var n := 0; for i in range(1, 5): n += int(Etat.fait("fa_kite_%d" % i)); m.hud.toast("Un cerf-volant de Ficelle s'envole ! Une perle d'ambre tombe de sa queue. (%d sur 4)" % n)
# ------------------------------------------------------------ la cage du Blanc, et le vent plie dedans
func _cage() -> void:
	corps = Modele.creer("cagevent", 0.0, 0.03); add_child(corps); _solide(cylindre(2.2, 6.0), 3.0, 1 | 16); vue = Modele.creer("ventnoue", 0.0, 0.02); add_child(vue); vue.position.y = 0.6; Modele.param(vue, "couleur", VENTS[id]); Modele.param(vue, "vif", 1.0); add_to_group("interactif"); portee = 3.4; fini = Etat.fait(id); actif = fini or _conditions(); ouvre = 1.0 if actif else 0.0; vue.visible = not fini; _petales()
	for i in 2: corps.get_node(["noeudA", "noeudB"][i]).visible = not m.est_actif(d.cond[i]); _lien_perles(i)
func _lien_perles(i: int) -> void: # une corde de perles, du noeud a ce qu'il faut reussir
	var x := MecaFalaises.new(); x.m = m; x.d = {"g": "fil", "id": d.cond[i]}; add_child(x); var o := global_position + Vector3.UP * 1.7 + global_basis * Vector3(0.75 if i == 0 else -0.75, 0, 2.1); x._perles(d.fils[i], o)
func _petales() -> void:
	for i in 6: var a := i * PI / 3.0; var o := Vector3(cos(a), 0, -sin(a)); corps.get_node("petale%d" % i).basis = Basis(Vector3.UP.cross(o).normalized(), 1.75 * ouvre)
	if ouvre > 0.0 and not fini: vue.scale = Vector3.ONE * (1.0 + 0.08 * sin(t * 4.0))
func _garder_cage(dt: float) -> void:
	for i in 2: var n: Node3D = corps.get_node(["noeudA", "noeudB"][i]); if n.visible and m.est_actif(d.cond[i]) and t > 1.0: n.visible = false; m.eclaboussure(n.global_position, Color("#f4f0f6"), 16); Sons.jouer("cage_noeud", n.global_position); m.hud.toast("Un nœud se défait !" if not _conditions() else "Le deuxième nœud lâche : la cage s'ouvre !")
	if not actif and _conditions(): actif = true; Sons.jouer("resolu", global_position); m.jeu.garder()
	if actif and ouvre < 1.0:
		ouvre = minf(1.0, ouvre + dt * 0.9); _petales(); if ouvre > 0.3: coll.collision_layer = 0
	elif actif: coll.collision_layer = 0; if not fini: _petales()
	if vue.visible and not fini: vue.rotation.y = sin(t * 0.8) * 0.3; vue.position.y = 0.6 + sin(t * 1.6) * 0.06
	elif vue.visible: vol += dt; vue.position.y += dt * (1.0 + vol * 9.0); vue.rotation.y += dt * 9.0; vue.scale = Vector3.ONE * maxf(0.02, 1.0 - vol * 0.5); vue.visible = vol < 1.8
# ------------------------------------------------------------ filets colle-doigts
func _filet() -> void:
	var haut: float = d.haut; var y0: float = d.get("bas", 0.0); if d.has("r"): _solide(cylindre(d.r, haut), y0 + haut / 2.0, 16)
	else: _solide(boite(Vector3(d.t.x, haut, d.t.y)), y0 + haut / 2.0, 16)
	var l: Array[Transform3D] = []; var vis: float = d.get("vis", minf(haut, 6.0)); var pas := 1.5
	var pan := func(a: Vector3, b: Vector3) -> void:
		var n := maxi(1, roundi(a.distance_to(b) / pas)); var j := maxi(1, roundi(vis / pas)); var u := (b - a) / n; var ba := Basis(u.normalized() * u.length(), Vector3.UP * vis / j, u.normalized().cross(Vector3.UP)); for i in n: for q in j: l.append(Transform3D(ba, a + u * (i + 0.5) + Vector3.UP * (y0 + q * vis / j)))
	if d.has("r"):
		for i in 12: var a := i * TAU / 12.0; var b := (i + 1) * TAU / 12.0; pan.call(Vector3(sin(a), 0, cos(a)) * d.r, Vector3(sin(b), 0, cos(b)) * d.r)
	else:
		var x: float = d.t.x / 2.0; var z: float = d.t.y / 2.0; var co := [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(x, 0, z), Vector3(-x, 0, z)]; for i in d.get("faces", [0, 1, 2, 3]): pan.call(co[i], co[(i + 1) % 4])
	var s := _semer("filetnoeud", l, 0.05, 0.0); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vue = s; fini = d.has("cond") and _conditions(); if fini: coll.collision_layer = 0; s.visible = false
func _coller(dt: float) -> void:
	nom_dit = maxf(0.0, nom_dit - dt); if not fini and d.has("cond") and _conditions(): fini = true; coll.collision_layer = 0; vue.visible = false; Sons.jouer("resolu", global_position)
	if fini or nom_dit > 0.0: return
	var r := _local(m.heros.global_position); var haut: bool = r.y > float(d.get("bas", 0.0)) - 1.0 and r.y < float(d.get("bas", 0.0)) + float(d.haut); var pres: bool = Vector2(r.x, r.z).length() < d.r + 0.55 if d.has("r") else absf(r.x) < d.t.x / 2.0 + 0.55 and absf(r.z) < d.t.y / 2.0 + 0.55
	if haut and pres: nom_dit = 14.0; m.hud.toast("Colle-doigts ! La main d'Ougo reste accrochée.")
# ------------------------------------------------------------ le galet boudeur, ou une grosse pierre qui danse sous son oeuf
func _galet() -> void:
	if Etat.fait(d.get("bouchon", "")) or Etat.fait(d.get("sauf", "")): return
	var quoi: String = d.get("m", "galetboudeur"); chose = ObjetFalaises.new() if quoi == "galetboudeur" else Objet.new(); chose.m = m; chose.id = quoi; chose.copie = false; chose.position = position + Vector3.UP * (0.05 + float(d.get("leve", 0.0))); chose.rotation.y = d.get("a", 0.0); m.add_child(chose)
	if quoi != "galetboudeur": chose.remove_from_group("liable"); chose.add_to_group("sauvage")
	if d.has("bouchon"): chose.bouchon = d.bouchon; vue = Modele.creer("chapeauvent", 0.0, 0.02); chose.corps.add_child(vue); vue.position.y = 2.55
	if d.get("oeuf", false): var b := ObjetFalaises.new(); b.m = m; b.id = "oeufballon"; b.copie = false; b.position = chose.position; m.add_child(b); b.nouer(chose)
# ------------------------------------------------------------ herse, perchoir, boite aux lettres, chardon, girouette
func _lever(dt: float) -> void:
	var h: Heros = m.heros; var r := _local(h.global_position); var ok := fini or _conditions()
	if not fini and ok and not d.get("tenue", false): fini = true; Etat.faire(id); Sons.jouer("resolu", global_position); m.jeu.garder()
	if not fini and d.get("tenue", false) and r.z < -1.0 and r.z > -12.0 and absf(r.x) < d.l / 2.0 + 1.0 and h.au_sol: fini = true; Etat.faire(id); Sons.jouer("resolu", global_position); m.hud.toast("De l'autre côté ! La herse restera ouverte."); m.jeu.garder()
	var dedans: bool = absf(r.z) < 0.8 and absf(r.x) < d.l / 2.0 + 0.4 and coll.collision_layer == 0; var oui: bool = ok or fini or dedans
	if oui != (coll.collision_layer == 0): coll.collision_layer = 0 if oui else 1 | 16; Sons.jouer("porte", global_position, 0.8, 1.2 if oui else 0.9)
	ouvre = move_toward(ouvre, float(oui), dt * 1.8); corps.position.y = (d.haut + 1.0) * smoothstep(0.0, 1.0, ouvre); corps.visible = ouvre < 0.99
func _dalle_poste(dt: float) -> void:
	nom_dit = maxf(0.0, nom_dit - dt); var o: Objet = null; if not fini: for x in get_tree().get_nodes_in_group("poids"):
		if x is Objet and Vent.lourd(x) and not (is_instance_valid(x.lie) and x.lie): var v := _local(x.global_position); if absf(v.x) < d.t.x / 2.0 and absf(v.z) < d.t.y / 2.0 and v.y > -0.1 and v.y < 0.9 and absf(x.velocity.y) < 1.0: o = x; break
	if o and not o.timbre: if nom_dit <= 0.0: nom_dit = 9.0; Sons.jouer("non", global_position); m.hud.toast("Il manque le timbre ! Elle ne veut que ce qui a voyagé, léger, avec le vent.")
	pose_t = pose_t + dt if o and o.timbre else 0.0; corps.get_node("couvercle").position.y = lerpf(corps.get_node("couvercle").position.y, -0.13 if o or fini else 0.0, dt * 12.0)
	if pose_t > 0.5: fini = true; Etat.faire(id); Sons.jouer("miam_boite", global_position); get_tree().create_timer(0.6).timeout.connect(func() -> void: Sons.jouer("resolu", global_position)); m.eclaboussure(global_position + Vector3.UP * 0.6, VERT, 18); m.heros.copies.erase(o); m.jeu.garder(); if o.copie: o.effacer()
	if fini and o and is_instance_valid(o) and not o.copie and not o.mort: o.effacer()
func _piquer() -> void:
	corps.rotation.z = sin(t * 1.4) * 0.05; if gonfle > 0.0: gonfle -= get_physics_process_delta_time(); corps.get_node("boule").scale = Vector3.ONE * (1.0 + 0.25 * maxf(0.0, gonfle))
	var c := global_position + Vector3.UP * float(d.y)
	for o in get_tree().get_nodes_in_group("oeufs"):
		if o.mort: continue
		var p: Vector3 = o.hote.global_position + Vector3.UP * 0.6 if is_instance_valid(o.hote) and o.hote else o.global_position; if Vector2(p.x - c.x, p.z - c.z).length() < 1.3 and (not d.get("bas", false) or absf(p.y - c.y) < 1.3): gonfle = 1.0; m.eclaboussure(o.global_position, Color("#ff8a78"), 16); o.eclater(); break
func _perchoir_t() -> void:
	var h: Heros = m.heros; vue.visible = not (h.prete and h.plane != null and h.perche == self); vue.get_node("tete").rotation.y = sin(t * 0.8) * 0.5
	if h.prete and h.plane and h.perche == self:
		pose_t = pose_t + get_physics_process_delta_time() if h.au_sol and h.global_position.distance_to(global_position) > 8.0 else 0.0; if pose_t > 0.7: h.poser_ptero()
	else: pose_t = 0.0
func _tourner_bec(dt: float) -> void:
	var n := vents_libres(); for i in 3: corps.get_node("plume%d" % (i + 1)).visible = Etat.fait(["fa_vent_m", "fa_vent_d", "fa_vent_s"][i])
	var a: float = k + sin(t * 0.7) * 0.05 * (1 + n); if vol > 0.0: vol = maxf(0.0, vol - dt / 1.6); a = k + TAU * vol * vol
	for x in ["ptero", "plume1", "plume2", "plume3"]: corps.get_node(x).rotation.y = a - rotation.y
func _nuees() -> void: # les bosses de la mer de nuages, et les colonnes au loin
	rotation = Vector3.ZERO; position = Vector3.ZERO; var r := RandomNumberGenerator.new(); r.seed = 11; var l: Array[Transform3D] = []; var c: Array[Transform3D] = []; var essai := 0; var lim: float = d.get("lim", 90.0)
	while l.size() < int(d.n) and essai < 900: essai += 1; var p := Vector2(r.randf_range(-lim, lim), r.randf_range(-lim, lim)); if maxf(absf(p.x), absf(p.y)) < 76.0 and [Vector2.ZERO, Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)].any(func(q: Vector2) -> bool: return m.hauteur(p.x + q.x, p.y + q.y) > m.eau - 1.0): continue
	else: l.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(1.0, 0.7, 1.0) * r.randf_range(0.8, 1.7)), Vector3(p.x, m.eau - 0.55, p.y)))
	var x := _semer("bossenue", l, 0.12, 0.0); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in int(d.get("colonnes", 0)): var a := i * TAU / float(d.colonnes) + r.randf_range(-0.12, 0.12); var e := r.randf_range(105.0, 165.0); c.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(1.0, r.randf_range(0.7, 1.3), 1.0) * r.randf_range(0.9, 1.7)), Vector3(sin(a) * e, m.eau + 4.0, cos(a) * e)))
	if not c.is_empty(): _semer("colonnenue", c, 0.0, 0.05).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
# ------------------------------------------------------------ ce qu'Ougo peut faire
func invite() -> String:
	match g:
		"courant", "nuagesauvage": var q: String = d.get("apprend", ""); return "Poser la main : " + Empreintes.TOUT[q].nom if q != "" and not Etat.connus.has(q) and (g != "courant" or ruban.vif) else ""
		"cagevent": return "" if fini else ("Dénouer le vent" if actif else "Regarder la cage")
		"perchoir": return "" if m.heros.plane else "Prendre des plumes"
		"girouette": return "Pousser la girouette"
		"virgule": return "Parler à Virgule"
		"vieux": return "Parler à Auvent" if fini else ""
	return ""
func agir(h: Heros) -> void:
	match g:
		"courant", "nuagesauvage":
			var q: String = d.apprend; if Etat.apprendre(q): h.geste = 0.8; Sons.jouer("memoriser", global_position); m.eclaboussure(global_position + Vector3.UP); m.hud.carte_empreinte(q); m.jeu.garder()
		"cagevent":
			if not actif: m.hud.parler("Ougo", ["Le Blanc a enfermé un Grand Vent là-dedans.", "Deux nœuds. Suis les cordes." if not m.est_actif(d.cond[0]) and not m.est_actif(d.cond[1]) else "Plus qu'un nœud. Suis la corde encore grise."]); return
			fini = true; vol = 0.0; Etat.faire(id); h.geste = 1.0; Sons.jouer("vent_libre", global_position); m.secousse(0.3); for i in 5: m.eclaboussure(global_position + Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), VENTS[id])
			var n := vents_libres(); m.hud.gain({"fa_vent_m": "Le Vent du Matin est libre !", "fa_vent_d": "Le Vent de Midi est libre !", "fa_vent_s": "Le Vent du Soir est libre !"}[id], "Il en reste %d à dénouer. Prends des plumes : il ramène au village." % (3 - n) if n < 3 else m.d.buts_finis); m.jeu.garder()
		"perchoir": h.perche = self; h.preter(); m.astuce("plumes_p", "Des plumes prêtées ! Saute dans le vent avec " + m.jeu.touche("saut") + ". Pour les rendre : " + m.jeu.touche("agir") + ".")
		"virgule", "vieux":
			if g == "vieux": Sons.jouer("auvent_content", global_position)
			else: Sons.jouer("oisillon", global_position)
			m.parler(self)
		"girouette": var b: Vector2 = m.region.prochain(m); k = atan2(b.x - global_position.x, b.y - global_position.z); vol = 1.0; Sons.jouer("girouette_kric", global_position); m.hud.toast("Kriiic. Par là.")
func _physics_process(dt: float) -> void:
	t += dt
	match g:
		"courant": _souffle(dt)
		"grandvent": if not actif and _conditions(): actif = true; plumes.visible = true
		"moulinet": _moulin(dt); _courir(dt)
		"oisillon": nom_dit = maxf(0.0, nom_dit - dt); _oisillon(dt)
		"kite": _kite(dt)
		"cagevent": _garder_cage(dt)
		"fil": _courir(dt)
		"filet": _coller(dt)
		"galet": if vue and chose and is_instance_valid(chose): vue.position.y = 2.55 + absf(sin(t * 13.0)) * 0.07; vue.rotation.z = sin(t * 11.0) * 0.05
		"hersevent": _lever(dt)
		"perchoir": _perchoir_t()
		"boitelettres": _dalle_poste(dt)
		"chardon": _piquer()
		"virgule":
			var v: Vector3 = m.heros.global_position - global_position; corps.get_node("tete").rotation.y = clampf(angle_difference(rotation.y, atan2(v.x, v.z)), -1.1, 1.1) if v.length() < 7.0 else sin(t * 0.8) * 0.6; corps.get_node("tete").rotation.z = sin(t * 1.7) * 0.15; if vue: vue.get_node("tete").rotation.z = sin(t * 2.3) * 0.25; vue.position.y = 1.2 + absf(sin(t * 3.0)) * 0.05
			if not Etat.fait("fa_vu_meche") and v.length() < 8.0 and m.heros.plane and not m.heros.prete: Etat.faire("fa_vu_meche"); Sons.jouer("oisillon", global_position); m.hud.toast("Virgule regarde ta peinture bizarrement. Elle dit qu'elle a la mèche de quelqu'un.")
		"vieux":
			if not fini:
				fini = _conditions(); visible = fini; if fini: add_to_group("interactif"); portee = 3.6; _solide(cylindre(1.1, 3.0), 1.5)
			else: corps.get_node("tete").rotation.z = sin(t * 0.7) * 0.06; corps.get_node("corps").scale = Vector3.ONE * (1.0 + 0.015 * sin(t * 1.6)); corps.get_node("queue").rotation.y = sin(t * 0.9) * 0.15
		"girouette": _tourner_bec(dt)
		"nuagesauvage": if is_instance_valid(chose): global_position = chose.global_position; marque.visible = not Etat.connus.has(d.get("apprend", "nuagedodu")); marque.position.y = 1.8 + sin(t * 2.5) * 0.08; marque.rotation.y = t
		"chaussette": k = move_toward(k, vents_libres() / 3.0, dt * 0.3); corps.get_node("manche").rotation.x = lerpf(1.45, 0.05, k) + sin(t * 3.0) * 0.08 * (0.3 + k); corps.get_node("manche").rotation.y = sin(t * 1.1) * 0.25 * k
		"corde": corps.rotation.z = sin(t * 1.3) * 0.01; if vents_libres() >= int(d.n) and not fini: fini = true; Sons.jouer("sel", global_position, 0.6); var w := create_tween(); w.tween_property(corps, "position:y", -3.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); w.tween_callback(queue_free)
