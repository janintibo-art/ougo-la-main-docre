class_name Ronron extends Node3D
# Le gros matou-volcan qui boude. Gourmand, il saute sur un piment ; joueur, il n'attrape que ce qui bouge ; perche, il faut lui servir a sa hauteur. Quand il a chaud, il s'assoit et laisse Ougo poser sa main.
var m; var d: Dictionary; var id := "ronron"; var portee := 4.4
var corps: Node3D; var t := 0.0; var etat := "dort"; var chrono := 0.0; var coups := 0; var centre := Vector3.ZERO; var fini := false; var etoiles: Node3D; var fumees: Array[Vapeur] = []; var ombre: MeshInstance3D
var de := Vector3.ZERO; var vers := Vector3.ZERO; var duree := 1.0; var suite := ""; var proie: ObjetVolcan; var avant_p := Vector3.ZERO; var bouge := 0.0; var salve := 0; var dit := false; var dit_trop := 0.0; var tourne := 0.0; var gueule: Node3D
const ILOT := 3.5; const ANNEAU := 13.2; const PERCHE := 4.2; const FLAIR := 17.0; const CHAUD := [9.0, 14.0, 16.0]
func _ready() -> void:
	centre = global_position; add_to_group("interactif")
	var arbre := Modele.creer("arbreachat", 0.0, 0.03); m.add_child.call_deferred(arbre); arbre.position = centre; var s := StaticBody3D.new(); s.collision_layer = 1; s.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = Mecanisme.cylindre(1.6, 4.2); c.position.y = 2.1; s.add_child(c); arbre.add_child(s); arbre.name = "arbre"
	corps = Modele.creer("ronron", 0.0, 0.035); corps.scale = Vector3.ONE * 0.85; add_child(corps); for n in corps.get_children(): n.set_meta("p", n.position)
	fini = Etat.fait("ronron"); coups = 3 if fini else 0; _couleur(); global_position = _chez_lui(); _face(centre + Vector3(-15, 0, 0), 99.0)
	etoiles = Node3D.new(); add_child(etoiles); etoiles.position.y = 4.9; etoiles.visible = false
	for i in 5: var o := Modele.creer("main", 0.0, 0.02); o.scale = Vector3.ONE * 0.4; Modele.param(o, "couleur", Color("#ffcf3a")); o.position = Vector3(cos(i * 1.257), 0, sin(i * 1.257)) * 1.5; etoiles.add_child(o)
	for x: float in [0.75, -0.75]: var v := Vapeur.creer(6, 0.18); v.gros = 0.7; corps.add_child(v); v.position = Vector3(x, 4.4, 1.3); fumees.append(v)
	ombre = MeshInstance3D.new(); ombre.top_level = true; var to := TorusMesh.new(); to.inner_radius = 2.12; to.outer_radius = 2.4; ombre.mesh = to; ombre.material_override = BulleBlanche.uni(Color("#ff4f8b")); ombre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ombre.visible = false; add_child(ombre)
	gueule = Modele.creer("piment"); gueule.visible = false; corps.add_child(gueule); gueule.position = Vector3(0, 2.2, 3.3); gueule.rotation.z = 1.3
func _chez_lui() -> Vector3: return centre + Vector3(0, 0, -ANNEAU) if not fini else centre + Vector3(0, 0, ILOT)
func _couleur() -> void: # le ventre d'abord, puis le dos, enfin la tete
	for n in corps.get_children(): if n is MeshInstance3D: Modele.param(n, "pale", 0.0 if (coups >= 1 and n.name in ["ventre", "jambeAG", "jambeAD"]) or (coups >= 2 and n.name in ["corps", "rayures", "queue", "flammeq", "jambeRG", "jambeRD"]) or coups >= 3 else 0.92)
func conseil() -> String:
	if etat == "chaud": return "Il a chaud ! Cours poser ta main d'ocre" if coups < 2 else "Il a chaud ! Monte lui poser la main sur le front"
	return ["Offre un piment à Ronron, puis écarte-toi", "Ronron veut jouer : fais courir le piment au bout de ta liane", "Ronron est perché : fais-lui monter un piment jusqu'aux moustaches"][mini(coups, 2)]
func _devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
func _face(p: Vector3, v: float) -> void: var q := p - global_position; if Vector2(q.x, q.z).length() > 0.3: corps.rotation.y = rotate_toward(corps.rotation.y, atan2(q.x, q.z), v)
func invite() -> String: return "Poser la main d'ocre !" if etat == "chaud" and (coups < 2 or m.heros.global_position.y > global_position.y - 1.0) else ("Caresser Ronron" if fini else "")
func agir(h: Heros) -> void:
	if fini: Sons.jouer("ronron", global_position, 1.0, 0.7); m.eclaboussure(global_position + Vector3.UP * 3.5, Color("#ff8fb0")); return
	if etat != "chaud": return
	coups += 1; dit = true; h.geste = 0.8; Sons.jouer("memoriser", global_position); for i in 5: m.eclaboussure(global_position + Vector3(randf_range(-1.5, 1.5), 1.2 + randf() * 2.2, randf_range(-1.5, 1.5)), [Color("#ff8fb0"), Color("#ffb04a")][i % 2])
	_couleur(); _refroidir(); salve = 0
	if coups >= 3: fini = true; _bondir(_chez_lui(), 1.1, "libre"); Etat.vie = Etat.vie_max; Etat.change.emit(); Etat.faire("ronron"); _couleur(); _chasser(); m.jeu.garder(); Sons.jouer("gagne", global_position); Sons.jouer("miaou_doux", global_position); m.boss_fini()
	elif coups == 1: _bondir(centre + (global_position - centre).normalized() * ILOT, 1.1, "ilot"); Sons.jouer("miaou", global_position); m.hud.toast("Son ventre est tout chaud ! Mais un piment qui ne bouge pas, maintenant, ça l'ennuie.")
	else: _bondir(centre + Vector3.UP * PERCHE, 0.9, "perche"); Sons.jouer("miaou", global_position); m.hud.toast("Il grimpe sur son arbre à chat ! Personne ne le fera descendre. Alors il faut monter.")
func _chasser() -> void: for x in get_tree().get_nodes_in_group("pelotes"): x.eclater()
func _refroidir() -> void: etoiles.visible = false; for f in fumees: f.haut = 0.0
func _bondir(a: Vector3, s: float, apres: String) -> void: etat = "bond"; de = global_position; vers = a; duree = s; chrono = s; suite = apres; ombre.visible = apres == "attrape"
func _a_chaud() -> void:
	etat = "chaud"; chrono = CHAUD[coups]; etoiles.visible = true; Sons.jouer("chauffe", global_position, 1.0, 0.7); Sons.jouer("feule", global_position); m.eclaboussure(global_position + Vector3.UP * 3.6, Color("#ffb04a"), 20); for f in fumees: f.haut = 2.2
	if coups == 0: m.hud.toast("Gloup ! Il a chaud, il tire la langue. Cours poser ta main d'ocre !")

# ------------------------------------------------------------ ce qu'il convoite
func _convoite(dt: float) -> ObjetVolcan:
	var h: Heros = m.heros; var mieux: ObjetVolcan = null; var r := FLAIR if coups > 0 else 30.0; var tenu: ObjetVolcan = h.lie if is_instance_valid(h.lie) and h.lie is ObjetVolcan and h.lie.id == "piment" else null
	if tenu: var v := (tenu.global_position - avant_p) / dt; v.y = 0.0; bouge = lerpf(bouge, minf(v.length(), 6.0), 1.0 - exp(-3.5 * dt)); avant_p = tenu.global_position
	else: bouge = 0.0
	for o in get_tree().get_nodes_in_group("piments"):
		if not o.copie or not o.sent_bon(): continue
		var v: Vector3 = o.global_position - global_position; var l := Vector2(v.x, v.z).length()
		match coups:
			0: if l < r and v.y < 1.6 and not m.brulant(o.global_position): r = l; mieux = o
			1:
				if o == tenu and bouge > 1.0 and l < r: r = l; mieux = o
				elif o != tenu and l < 13.0 and dit_trop <= 0.0: dit_trop = 14.0; Sons.jouer("miaou", global_position, 0.6, 1.2); m.hud.toast("« Trop facile. » Il ne regarde que ce qui bouge, au bout d'un fil.")
			2: if v.y > -0.5 and l < 6.0: mieux = o   # partout sur son ilot, a sa hauteur
	return mieux
func _physics_process(dt: float) -> void:
	t += dt; chrono -= dt; dit_trop -= dt; portee = 6.0 if coups == 2 else 4.4; var h: Heros = m.heros; var loin := Vector2(h.global_position.x - centre.x, h.global_position.z - centre.z).length(); var envie := _convoite(dt) if etat in ["guette", "patte", "tousse"] else null
	match etat:
		"dort": if not fini and loin < 15.2: etat = "guette"; chrono = 3.0; Sons.jouer("miaou", global_position); Sons.musique("chat"); m.hud.toast("Ronron boude ! Il est tout blanc, tout froid… et il a l'air d'avoir faim.")
		"guette", "patte", "tousse":
			if coups == 1: _tourner_ilot(h, dt)
			_face(h.global_position if envie == null else envie.global_position, 2.6 * dt)
			if envie and coups == 2: envie.manger(); Sons.jouer("miam", global_position); _a_chaud()
			elif envie: etat = "fretille"; chrono = 1.5; proie = envie; ombre.visible = true; Sons.jouer("ronron", global_position, 0.9, 1.5)
			elif chrono <= 0.0:
				if etat == "guette":
					etat = "patte" if coups < 2 else "tousse"; chrono = 1.1; if coups == 2: Sons.jouer("feule", global_position, 0.8)
				else: _lancer(h); etat = "guette"; chrono = [3.0, 4.0, 4.2][coups]
		"fretille": # le derriere remue, les pupilles s'agrandissent
			if not is_instance_valid(proie) or not proie.sent_bon(): etat = "guette"; chrono = 1.5; ombre.visible = false
			else: _face(proie.global_position, 6.0 * dt); _ombre(proie.global_position); if chrono <= 0.0: Sons.jouer("miaou", global_position, 0.9, 1.25); _bondir(_sol(proie.global_position), clampf(global_position.distance_to(proie.global_position) / 15.0, 0.9, 1.6), "attrape")
		"bond":
			if suite == "attrape" and is_instance_valid(proie) and proie.sent_bon() and chrono > 0.12: vers = vers.move_toward(_sol(proie.global_position), 7.0 * dt); _ombre(vers)
			var k := clampf(1.0 - chrono / duree, 0.0, 1.0); global_position = de.lerp(vers, k) + Vector3.UP * sin(k * PI) * (3.2 if suite != "perche" else 2.4); _face(vers if suite != "ilot" else h.global_position, 5.0 * dt)
			if k >= 1.0: global_position = vers; _atterrir(h)
		"rate":
			if chrono <= 0.0 and coups == 1 and _loin_ilot(): _bondir(centre + (global_position - centre).normalized() * ILOT, 1.0, "ilot")
			elif chrono <= 0.0: etat = "guette"; chrono = 1.2
		"chaud": etoiles.rotation.y = t * 3.0; if chrono <= 0.0: _refroidir(); etat = "guette"; chrono = 1.6; Sons.jouer("feule", global_position)
	if loin > 23.0 and not fini and etat != "dort":
		etat = "dort"; coups = 0; salve = 0; _couleur(); _refroidir(); _chasser(); ombre.visible = false; gueule.visible = false; global_position = _chez_lui(); Sons.musique(m.d.musique); if dit: dit = false; m.hud.toast("Ronron reblanchit et se remet à bouder. Il faudra recommencer.")
	_posture(dt, envie)
func _loin_ilot() -> bool: return Vector2(global_position.x - centre.x, global_position.z - centre.z).length() > 5.0
func _sol(p: Vector3) -> Vector3: return Vector3(p.x, maxf(m.hauteur(p.x, p.z), m.eau), p.z)
func _ombre(p: Vector3) -> void: ombre.global_position = _sol(p) + Vector3.UP * 0.08; ombre.scale = Vector3.ONE * (1.0 + 0.04 * sin(t * 9.0))
func _tourner_ilot(h: Heros, dt: float) -> void: # il tourne autour de sa colonne pour rester en face d'Ougo
	var v := global_position - centre; var a := atan2(v.x, v.z); var w := h.global_position - centre; var b := rotate_toward(a, atan2(w.x, w.z), 1.3 * dt); global_position = centre + Vector3(sin(b), 0, cos(b)) * ILOT
func _atterrir(h: Heros) -> void:
	Sons.jouer("dalle", global_position, 0.8, 0.7); m.poussiere(global_position); ombre.visible = false
	match suite:
		"attrape":
			var v := h.global_position - global_position; v.y = 0.0
			if v.length() < 1.6 and h.global_position.y < global_position.y + 2.0: h.blesser(1, global_position)
			elif v.length() < 2.4 and h.au_sol: h.velocity = v.normalized() * 5.0 + Vector3.UP * 3.0   # un gros coup de ventre, sans mal
			if is_instance_valid(proie) and proie.sent_bon() and Vector2(proie.global_position.x - global_position.x, proie.global_position.z - global_position.z).length() < 1.9:
				proie.manger(); Sons.jouer("miam", global_position)
				if coups == 1: gueule.visible = true; m.hud.toast("Il l'a attrapé ! Il le rapporte sur son îlot. Rejoins-le, vite !"); _bondir(centre + (global_position - centre).normalized() * ILOT, 1.0, "rapporte")
				else: _a_chaud()
			else: etat = "rate"; chrono = 1.0; Sons.jouer("feule", global_position, 0.6)
		"rapporte": gueule.visible = false; _a_chaud()
		"ilot", "perche": etat = "guette"; chrono = 2.4
		"libre": etat = "libre"

# ------------------------------------------------------------ pelotes et boules de poil
func _lancer(h: Heros) -> void:
	if coups == 2: # il tousse : trois boules de poil, avec leur rond au sol
		Sons.jouer("eternue", global_position, 1.0, 0.7); var p := h.global_position
		for i in 3: var a := salve * 1.1 + i * TAU / 3.0; var b := BulleBlanche.new(); b.m = m; m.add_child(b); b.tirer(global_position + Vector3.UP * 2.6 + _devant() * 1.8, p + Vector3(sin(a), 0, cos(a)) * (0.0 if i == 0 else 2.4), 1.35 + i * 0.15)
	else:
		Sons.jouer("pelote", global_position); var v := h.global_position - global_position; var a := atan2(v.x, v.z)
		for i in (1 if coups == 0 else 3): var x := Pelote.new(); x.m = m; x.a = a + (0.0 if coups == 0 else (i - 1) * 0.436); m.add_child(x); x.global_position = global_position + Vector3(sin(x.a), 0, cos(x.a)) * 2.6 + Vector3.UP * 0.6
	salve += 1

func _posture(dt: float, envie: Node3D) -> void:
	var q := 1.0 - exp(-8.0 * dt); var assis := etat == "chaud" or fini; var ram := etat == "fretille"; var vole := etat == "bond"; var respire := sin(t * 1.6)
	corps.rotation.x = lerpf(corps.rotation.x, -0.42 if assis and not fini else (-0.25 if vole and chrono > duree * 0.5 else (0.25 if vole else (0.10 if ram else 0.0))), q); corps.position.y = lerpf(corps.position.y, 0.30 if etat == "chaud" else (-0.75 if fini or etat == "dort" else (-0.45 if ram else 0.0)), q)
	corps.rotation.z = sin(t * 15.0) * 0.05 if ram else lerpf(corps.rotation.z, 0.0, q)
	tourne = lerpf(tourne, clampf(wrapf(atan2(envie.global_position.x - global_position.x, envie.global_position.z - global_position.z) - corps.rotation.y, -PI, PI), -0.9, 0.9) if envie else sin(t * 0.7) * 0.12, q)
	for n in corps.get_children():
		var nom := str(n.name); if not n.has_meta("p"): continue
		var p: Vector3 = n.get_meta("p")
		if nom.begins_with("jambe"):
			var av := nom.begins_with("jambeA"); var b := 0.0
			if fini or etat == "dort": b = -1.35 if av else 1.2
			elif vole: b = -1.0 if av else 1.0
			elif etat == "patte" and nom == "jambeAD": b = -1.7 * clampf((1.1 - chrono) * 2.4, 0.0, 1.0)
			elif etat == "chaud": b = 0.35 if av else -0.9
			n.rotation.x = lerpf(n.rotation.x, b, q)
		elif nom in ["corps", "ventre", "rayures"]: n.position = p + Vector3(0, respire * 0.03, 0); n.scale = Vector3.ONE * (1.0 + 0.015 * respire)
		elif nom in ["tete", "dort", "eveil", "langue", "moustaches"]: n.position = p + Vector3(0, respire * 0.05, 0); n.rotation.y = tourne; n.rotation.x = lerpf(n.rotation.x, 0.28 if fini or etat == "dort" else (-0.12 if etat == "chaud" else 0.0), q)
		elif nom.begins_with("oreille"): n.position = p + Vector3(0, respire * 0.05, 0); n.rotation.z = lerpf(n.rotation.z, (0.55 if nom == "oreilleG" else -0.55) * (-1.0 if etat in ["guette", "patte", "tousse"] and envie == null and not fini else 0.0), q)
		elif nom in ["queue", "flammeq"]: n.rotation.y = sin(t * (9.0 if ram else 1.5)) * (0.35 if ram else 0.22)
	corps.get_node("langue").visible = etat == "chaud"; corps.get_node("eveil").visible = etat != "dort" and not fini; corps.get_node("dort").visible = etat == "dort" or fini
	if fini and chrono < -2.4: chrono = 0.0; if m.heros.global_position.distance_to(global_position) < 26.0: Sons.jouer("ronron", global_position, 0.9, 0.7)
