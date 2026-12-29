class_name Geants extends Node3D
# Les Trois Geants ne sont pas faches : ils portent un ciel devenu trop lourd, et ils n'en peuvent plus. On ne les combat pas, on les releve.
# Trois Porteurs, trois places. Le premier marche tout seul, les deux autres se rendorment : l'eclair leur donne trois pas.
const CIEL := 9.9; const PLACES := [Vector3(-6, 0, 3.5), Vector3(6, 0, 3.5), Vector3(0, 0, -7)]; const DEPARTS := [[Vector3(-10.5, 0, 0.5), PI / 2], [Vector3(0, 0, 0.5), PI / 2], [Vector3(10.5, 0, 0.5), -PI / 2]]
const GRANDS := [[Vector3(-6.4, 0, -4.6), -2.2, 1.04], [Vector3(6.4, 0, -4.6), 2.2, 0.97], [Vector3(0, 0, 5.6), 0.0, 1.0]]
var m; var d: Dictionary; var id := "geants"; var t := 0.0; var fini := false; var geants: Array = []; var ciel: Node3D; var porteurs: Array = [null, null, null]; var dalles: Array = []; var etat := "dort"; var immobile := [0, 0, 0]; var vus := [0, 0, 0]; var faits := [0, 0, 0]; var pose := [0.0, 0.0, 0.0]; var frisson := 3.0
func _ready() -> void:
	fini = Etat.fait("geants")
	for i in 3:
		var g := Modele.creer("geantciel", 0.0, 0.05); g.position = GRANDS[i][0]; g.rotation.y = GRANDS[i][1]; g.scale = Vector3.ONE * GRANDS[i][2]; add_child(g); geants.append(g); _solide(GRANDS[i][0], 2.4, 8.0); _visage(i)
		var q := Modele.creer("dalle"); q.position = PLACES[i]; q.scale = Vector3.ONE * 1.25; add_child(q); Modele.param(q, "vif", 1.0); dalles.append(q)
	ciel = Modele.creer("cielourd", 0.0, 0.05); ciel.position.y = CIEL; ciel.rotation.y = 0.4; add_child(ciel); _dorer()
	for i in 3: if fait_(i): _colonne(i, true)
	if Etat.fait("to_porteur_3"): for i in 3: if not fait_(i): _venir(i)
func fait_(i: int) -> bool: return Etat.fait("pg_releve_%d" % (i + 1))
func combien() -> int: return [0, 1, 2].filter(fait_).size()
func _solide(p: Vector3, r: float, h: float) -> StaticBody3D: var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = Mecanisme.cylindre(r, h); c.position.y = h / 2.0; b.add_child(c); b.position = p; add_child(b); return b
func _visage(i: int) -> void:
	var ok := fait_(i); var g: Node3D = geants[i]
	for n in [["leves", not ok], ["las", not ok], ["poses", ok], ["mieux", ok]]: g.get_node(n[0]).visible = n[1]
	g.position.y = -1.1 if ok else 0.0; Modele.param(g, "pale", 0.0 if ok else 0.7); Modele.param(g, "vif", 1.0 if ok else 0.0)
func _dorer() -> void: Modele.param(ciel, "couleur", Color("#fff0b8") if fini else Color.WHITE); Modele.param(ciel, "allume", 0.45 if fini else 0.0); Modele.param(ciel, "vif", 1.0 if fini else 0.0)
func _venir(i: int) -> void:
	var x := ObjetPlateau.new(); x.m = m; x.id = "porteur"; x.copie = false; x.eveil = -1 if i == 0 else 0; x.rotation.y = DEPARTS[i][1]; m.add_child.call_deferred(x); x.position = position + DEPARTS[i][0] + Vector3.UP * 0.15; x.set_meta("nom", "pg_porteur_%d" % (i + 1)); porteurs[i] = x; immobile[i] = 0; vus[i] = 0
func _colonne(i: int, vite := false) -> void: # il s'etire jusqu'au ciel
	var c := Modele.creer("porteur", 0.0, 0.03); c.position = PLACES[i]; c.rotation.y = atan2(PLACES[i].x, PLACES[i].z); add_child(c); Modele.param(c, "vif", 1.0); c.get_node("dort").visible = false; _solide(PLACES[i], 0.85, 8.0).set_meta("laisse", true); var but := Vector3(0.96, CIEL / 3.1, 0.96)
	if vite: c.scale = but; return
	var w := create_tween(); w.tween_interval(0.25); w.tween_property(c, "scale", but, 1.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _rentrer(i: int, pourquoi: String) -> void: # personne n'est perdu : il retourne a sa place de depart
	var x: ObjetPlateau = porteurs[i]; var but: Vector3 = position + DEPARTS[i][0] + Vector3.UP * 0.15
	for o in get_tree().get_nodes_in_group("menhirs"): if o != x and o.m == m and o.global_position.distance_to(but) < 1.9: return
	if m.heros.global_position.distance_to(but) < 1.6: return
	m.poussiere(x.global_position); x.rappeler(but, DEPARTS[i][1]); immobile[i] = 0; m.poussiere(but); Sons.jouer("porteur_baille", but, 0.7); m.hud.toast(pourquoi)
func conseil() -> String:
	if fini: return "Les Géants se reposent enfin"
	if not Etat.fait("to_porteur_3"): return "Trouve de l'aide pour les Géants, dans la gorge du nord"
	if not fait_(0): return "Une tape à droite, et le premier Porteur trouve sa dalle"
	if not fait_(1): return "Le deuxième dort : un éclair, trois pas"
	if not fait_(2): return "Le troisième : un éclair, puis une tape vers le nord"
	return "Écoute les Géants"
func _physics_process(dt: float) -> void:
	t += dt; _posture(dt); if fini: return
	var h: Heros = m.heros; var plat := Vector2(h.global_position.x - position.x, h.global_position.z - position.z).length()
	if etat == "dort" and plat < 13.5 and combien() < 3:
		etat = "releve"; m.astuce("geants", "Ils tremblent. Ils ne sont pas fâchés du tout : ils portent le ciel !")
		if Etat.fait("to_porteur_3"): Sons.musique("geants")
	elif etat == "releve" and plat > 21.0: etat = "dort"; Sons.musique(m.d.musique)
	if plat < 24.0:
		frisson -= dt; if frisson <= 0.0: frisson = 6.5; Sons.jouer("geant_tremble", global_position + Vector3.UP * 4.0, 0.6)
	if Engine.get_physics_frames() % 30 == 0:
		for x in get_tree().get_nodes_in_group("menhirs"):
			if x.m == m and x.id == "marcheur" and PLACES.any(func(q: Vector3) -> bool: return x.global_position.distance_to(position + q) < 0.9): m.astuce("petit", "Trop petit pour porter le ciel. Il faut un vrai Porteur.")
	var temps := Tonnerre.de(m)
	for i in 3:
		var x: ObjetPlateau = porteurs[i]; if not is_instance_valid(x) or x.mort or not x.is_inside_tree(): continue
		var r := x.global_position - position
		if x.marche <= 0.0 and x.recul <= 0.0 and Vector2(r.x - PLACES[i].x, r.z - PLACES[i].z).length() < 0.6: _placer(i); continue
		if Vector2(r.x, r.z).length() > 14.5 or r.y < -0.7: _rentrer(i, "Il est parti se promener. Le voilà revenu à sa place."); continue
		if temps.coups != vus[i]: vus[i] = temps.coups; immobile[i] = immobile[i] + 1 if x.fait_ == faits[i] else 0; faits[i] = x.fait_
		if immobile[i] >= 5 and absf(r.z - 0.5) > 0.4 and x.a_virer == 0: _rentrer(i, "Il s'est arrêté au mauvais endroit. Il repart du début.")
func _placer(i: int) -> void:
	var x: ObjetPlateau = porteurs[i]; porteurs[i] = null; x.mort = true; x.remove_from_group("menhirs"); x.remove_from_group("interactif"); x.queue_free(); _colonne(i); Etat.faire("pg_releve_%d" % (i + 1)); Sons.jouer("porteur_baille", global_position + PLACES[i]); m.secousse(0.3); m.jeu.garder()
	m.plus_tard(1.6, func() -> void: _soulager(i))
func _soulager(i: int) -> void:
	_visage(i); geants[i].position.y = 0.0; var w := create_tween(); w.tween_property(geants[i], "position:y", -1.1, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); pose[i] = 1.0
	Sons.jouer("geant_soupir", geants[i].global_position + Vector3.UP * 5.0); m.secousse(0.5); for k in 4: m.poussiere(geants[i].global_position + Vector3(cos(k * 1.57), 0.1, sin(k * 1.57)) * 2.6)
	if combien() < 3: Sons.jouer("resolu", m.heros.global_position); m.hud.toast(["Le premier Géant baisse les bras. Sa crampe le remercie.", "Le deuxième Géant se gratte le nez. Enfin. Trois cents ans.", "Le troisième Géant s'assoit. Il dort déjà."][i]); return
	fini = true; Etat.vie = Etat.vie_max; Etat.faire("geants"); Etat.change.emit(); m.jeu.garder(); Sons.jouer("gagne", m.heros.global_position); _dorer(); m.eclaboussure(global_position + Vector3.UP * 8.0, Color("#ffd98a"), 60)
	m.hud.gain("Les Géants peuvent s'asseoir !", "Et le ciel tient tout seul. Enfin, presque."); m.plus_tard(2.8, func() -> void: m.boss_fini())
func _posture(_dt: float) -> void:
	for i in 3:
		var g: Node3D = geants[i]; var ok := fait_(i)
		if ok: g.rotation.z = 0.0; g.rotation.x = sin(t * 0.7 + i) * 0.012 + (0.05 if i == 2 else 0.0)
		else: g.rotation.z = sin(t * (19.0 + i * 3.0)) * 0.006 * (1.0 if fmod(t + i * 1.7, 4.0) < 1.6 else 0.2)
	ciel.position.y = CIEL + (sin(t * 0.8) * 0.05 if fini else sin(t * 21.0) * 0.012)
