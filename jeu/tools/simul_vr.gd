extends Node
# Joue avec un faux casque et de fausses manettes : res://tools/simul_vr.tscn -- faux_casque
var j: Jeu; var v: Vr; var tr := {}; var rates := 0; var tete := Vector3(0.2, 1.62, 0.3); var regard := 0.5; var incl := -0.45; var photos := false
func _ready() -> void:
	Etat.fichier = "user://essai_vr.json"; photos = DisplayServer.get_name() != "headless"; AudioServer.set_bus_mute(0, true)
	for n in [["head", XRServer.TRACKER_HEAD], ["left_hand", XRServer.TRACKER_CONTROLLER], ["right_hand", XRServer.TRACKER_CONTROLLER]]:
		var t: XRPositionalTracker = XRPositionalTracker.new() if n[0] == "head" else XRControllerTracker.new(); t.name = n[0]; t.type = n[1]; XRServer.add_tracker(t); tr[n[0]] = t
	_tete(); _mains(Vector3(0, -0.3, -1)); j = load("res://jeu.tscn").instantiate(); add_child(j); v = j.vr; await images(30)
	verif("casque pris en compte, menu titre", v != null and j.hud.ecran == "titre"); await photo("vr_titre")
	if "courir" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _courir(); _fin(); return
	if "glissade" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _glissade(); _fin(); return
	if "taille" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _taille(); _fin(); return
	if "etroit" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _etroit(); _fin(); return
	if "coeur" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _coeur(); _fin(); return
	if "plateau" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _plateau(); _fin(); return
	if "archipel" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _archipel(); _fin(); return
	if "falaises" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _falaises(); _fin(); return
	if "desert" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _desert(); _fin(); return
	if "volcan" in OS.get_cmdline_user_args(): await cliquer(0); await images(20); await _volcan(); _fin(); return   # seulement la derniere terre
	await cliquer(0); await images(20); verif("Nouvelle partie au laser", j.joue and j.hud.ecran == "")
	while not j.hud.lignes.is_empty(): await bouton("right_hand", "ax_button"); await images(2)
	var h := j.heros; await images(40); var d := v.cam.global_position - h.global_position; verif("tete au-dessus de la maquette (%.1f m derriere, %.1f m plus haut)" % [Vector2(d.x, d.z).length(), d.y], absf(Vector2(d.x, d.z).length() - 5.6) < 0.8 and d.y > 3.8)
	var cote := (h.global_position - v.cam.global_position); verif("Ougo est bien en face", (-v.cam.global_basis.z * Vector3(1, 0, 1)).angle_to(cote * Vector3(1, 0, 1)) < 0.15)
	await photo("vr_maquette")
	# marcher vers le bloc : le stick suit le regard
	for i in 240:
		var w := Vector2(1.9, 61.9) - Vector2(h.global_position.x, h.global_position.z)
		if w.length() < 0.35: break
		var b: float = v.cam.global_basis.get_euler().y; var s := w.normalized().rotated(b); entree("left_hand", "primary", Vector2(s.x, -s.y) * 0.8); await images(1)
	entree("left_hand", "primary", Vector2.ZERO); await images(10); h.corps.rotation.y = atan2(2.8 - h.global_position.x, 60.2 - h.global_position.z); await images(5)
	await bouton("right_hand", "by_button"); await images(6); verif("bloc memorise au bouton B", Etat.connus.has("bloc"))
	var but := h.global_position + Vector3(-2.4, 0, -1.4); but.y = 0; viser(but); await images(12); verif("laser au sol, a %.2f m de la cible" % (h.e.vise.distance_to(but) if h.e.vise else 99.0), h.e.vise != null and h.e.vise.distance_to(but) < 0.4)
	entree("right_hand", "trigger", 1.0); await images(4); entree("right_hand", "trigger", 0.0); await images(20); verif("bloc peint a l'endroit vise", h.copies.size() == 1 and Vector2(h.copies[0].global_position.x - but.x, h.copies[0].global_position.z - but.z).length() < 0.5); await photo("vr_peindre")
	var c0 := v.cap; entree("right_hand", "primary", Vector2(1, 0)); await images(8); entree("right_hand", "primary", Vector2.ZERO); await images(8); verif("rotation par cran de 30 degres", absf(absf(v.cap - c0) - PI / 6) < 0.01)
	c0 = v.cap
	for x: float in [1.0, 1.0, 1.0, -1.0]: entree("right_hand", "primary", Vector2(x, 0)); await images(8); entree("right_hand", "primary", Vector2.ZERO); await images(8)
	verif("trois crans a droite, un a gauche : %.2f rad" % (c0 - v.cap), absf(absf(v.cap - c0) - PI / 3) < 0.02)
	Etat.reglages.vr_tourne = true; c0 = v.cap; var pas := 0.0; entree("right_hand", "primary", Vector2(0.9, 0.1))
	for i in 60: var k := v.cap; await images(1); pas = maxf(pas, absf(v.cap - k))
	var tu := v.tunnel; entree("right_hand", "primary", Vector2.ZERO); await images(20); var pose := v.cam.global_position - h.global_position
	verif("rotation en continu : %.2f rad en 60 images, %.3f au plus par image, %.1f m derriere, bords %.1f" % [c0 - v.cap, pas, Vector2(pose.x, pose.z).length(), tu], c0 - v.cap > 0.6 and pas < 0.05 and absf(Vector2(pose.x, pose.z).length() - 5.6) < 0.8 and tu > 0.4 and v.tunnel < 0.2)
	Etat.reglages.vr_halo = false; entree("right_hand", "primary", Vector2(0.9, 0.1)); await images(30); verif("halo coupe : bords %.2f" % v.tunnel, v.tunnel == 0.0 and not v.voile.visible); Etat.reglages.vr_halo = true; await images(30); verif("halo remis : bords %.2f" % v.tunnel, v.tunnel > 0.4); entree("right_hand", "primary", Vector2.ZERO); await images(20); Etat.reglages.vr_tourne = false
	await bouton("left_hand", "ax_button"); await images(4); verif("choix des empreintes", j.hud.ecran == "roue" and get_tree().paused); await bouton("left_hand", "ax_button"); await images(4); verif("choix referme", j.hud.ecran == "" and not get_tree().paused)
	await bouton("left_hand", "menu_button"); await images(20); verif("pause", j.hud.ecran == "menu"); await photo("vr_pause"); if Etat.finesse < 2: var net: bool = Etat.reglages.net; (j._image()[1] as Callable).call(); verif("l'image se regle : nette ou rapide", Etat.reglages.net != net); (j._image()[1] as Callable).call()
	await bouton("right_hand", "by_button"); await images(5); verif("reprise", not get_tree().paused)
	Etat.apprendre("feu"); Etat.apprendre("tambour"); Etat.choisi = 0; var vus: Array = []
	for y: float in [-1.0, -1.0, 1.0]: entree("right_hand", "primary", Vector2(0, y)); await images(5); entree("right_hand", "primary", Vector2.ZERO); await images(5); vus.append(Etat.choisi)
	verif("stick droit en haut ou en bas : une empreinte a chaque coup %s" % [vus], vus[0] != 0 and vus[1] != vus[0] and vus[2] == vus[0]); Etat.choisi = 0
	j.charger("vallee", Vector3(1.0, 0, 21.5)); h = j.heros; h.bloque = false; v.cap = 0.25; v.recentrer(); await images(60); viser(h.global_position + Vector3(1.5, 0, -2.5)); await images(20); await photo("vr_village")
	j.charger("vallee", Vector3(46.0, 0, -42.0)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(80); verif("la libellule est montree (perles et anneau)", h.appel() and h.repere.visible); await photo("vr_libellule"); j.charger("vallee", Vector3(1.0, 0, 21.5)); h = j.heros; h.bloque = false; v.cap = 0.25; v.recentrer(); await images(60)
	await bouton("left_hand", "by_button"); incl = -0.12; _tete(); await images(60); verif("dans la peau d'Ougo : yeux a %.2f m" % (v.cam.global_position.y - h.global_position.y), j.premiere_personne and absf(v.cam.global_position.y - h.global_position.y - v.oeil()) < 0.1 and Vector2(v.cam.global_position.x - h.global_position.x, v.cam.global_position.z - h.global_position.z).length() < 0.2); verif("Ougo cache pour ne pas gener", not h.corps.visible); viser(h.global_position + Vector3(0, 0, -4)); await images(20); await photo("vr_premiere")
	await bouton("left_hand", "by_button"); await images(20); Etat.reglages.vr_doux = false; var a0 := v.ancre; h.global_position += Vector3(-2, 0, 0); await images(10); verif("camera par sauts : immobile sur un petit trajet", v.ancre.distance_to(a0) < 0.3); h.global_position += Vector3(-3, 0, 0); await images(3); verif("puis elle rejoint Ougo d'un coup", v.ancre.distance_to(a0) > 4.0); Etat.reglages.vr_doux = true
	# le marais : Ougo porte par le nenuphar, puis lance par la grenouille, vus de l'interieur
	Etat.reglages.vr_doux = true; if not j.premiere_personne: await bouton("left_hand", "by_button")
	j.charger("marais", Vector3(43.5, -0.4, 7.7)); h = j.heros; h.bloque = false; v.cap = PI / 2; j.monde.creer_copie("filant", Vector3(43.5, j.monde.eau, 7.7), -PI / 2); v.recentrer(); await images(150)
	verif("nenuphar : la vue suit Ougo (%.1f m parcourus)" % (43.5 - h.global_position.x), h.global_position.x < 42.5 and (v.cam.global_position - h.global_position - Vector3.UP * v.oeil()).length() < 0.35); await photo("vr_nenuphar")
	j.charger("marais", Vector3(-6.6, 0, 38.4)); h = j.heros; h.bloque = false; v.recentrer(); await images(20); Etat.apprendre("grenouille"); Etat.choisi = Etat.connus.find("grenouille"); viser(Vector3(-8.0, 0.02, 38.9)); await images(12); verif("rond d'arrivee de la grenouille", h.anneau.visible and h.anneau.global_position.distance_to(h.pose_pos) > 5.0)
	var o := j.monde.creer_copie("grenouille", h.global_position, atan2(-10.9, 3.6)); h.global_position += Vector3.UP * 1.3; await images(40); var ecart := (v.cam.global_position - h.global_position - Vector3.UP * v.oeil()).length(); verif("grenouille : la vue suit le bond (%.2f m d'ecart)" % ecart, h.global_position.x < -8.5 and ecart < 1.2 and o != null); await photo("vr_grenouille")
	await images(120); await bouton("left_hand", "by_button"); j.charger("marais", Vector3(22, 0, 13.5)); h = j.heros; h.bloque = false; v.cap = 0.3; v.recentrer(); await images(60); verif("maquette du marais", not j.premiere_personne and h.corps.visible); await photo("vr_marais")
	# la foret : le pont au laser, la graine qui monte, le scarabee vu de l'interieur
	Etat.neuf(); Etat.apprendre("lianepont"); Etat.apprendre("graine"); Etat.apprendre("scarabee"); Etat.choisi = 0; j.charger("foret", Vector3(-48.4, 0, 14)); h = j.heros; h.bloque = false; h.corps.rotation.y = 0.0; v.cap = PI / 2 + 0.3; v.recentrer(); await images(60)
	viser(Vector3(-39, 0, 14)); await images(12); verif("pont propose sous le laser", h.pose_ok and h.travee.size() == 2 and h.fantome.visible); entree("right_hand", "trigger", 1.0); await images(4); entree("right_hand", "trigger", 0.0); await images(30); verif("pont peint vers la rive visee", h.copies.size() == 1 and h.copies[0] is Pont and absf(h.copies[0].b.z - 14.0) < 0.8 and h.copies[0].b.x > -41.0); await photo("vr_pont")
	j.charger("foret", Vector3(-12, 0, 15)); h = j.heros; h.bloque = false; v.cap = 0.5; v.recentrer(); await images(60); await photo("vr_foret")
	await bouton("left_hand", "by_button"); j.charger("foret", Vector3(-10, 0, -22)); h = j.heros; h.bloque = false; v.cap = 0.6; v.recentrer(); await images(30); var gr: Objet = j.monde.creer_copie("graine", h.global_position, 0.0); h.copies.append(gr); h.global_position += Vector3.UP * 0.6; await images(260); ecart = (v.cam.global_position - h.global_position - Vector3.UP * v.oeil()).length(); verif("graine : la vue monte avec Ougo (%.1f m, %.2f m d'ecart)" % [h.global_position.y, ecart], h.global_position.y > 2.6 and ecart < 0.3)
	j.charger("foret", Vector3(6, 0, 44)); h = j.heros; h.bloque = false; v.cap = PI + 0.5; v.recentrer(); await images(30); h.copies.append(j.monde.creer_pont(Vector3(6, 0, 44.8), Vector3(6, 0, 51.2))); await images(10); var sc: Objet = j.monde.creer_copie("scarabee", Vector3(6, 0.2, 48.2), 0.0); h.copies.append(sc); await images(20); h.global_position = sc.global_position + Vector3.UP; await images(30); suivre()
	for i in 500: if h.monture == null or h.global_position.y < 2.4: await images(1)
	ecart = (v.cam.global_position - v._voulu()).length(); verif("scarabee : la vue suit l'escalade (%.1f m, %.2f m d'ecart, tunnel %.1f)" % [h.global_position.y, ecart, v.tunnel], h.global_position.y > 2.0 and ecart < 0.45 and v.tunnel > 0.9); await photo("vr_scarabee")
	entree("right_hand", "ax_button", true); await images(60); entree("right_hand", "ax_button", false); verif("lacher la corne : la vue ne saute que les yeux fermes (%.2f m au plus, yeux ouverts)" % bond, h.monture == null and bond < 0.35); suivi = false
	# le tronc troue laisse passer le laser
	await bouton("left_hand", "by_button"); Etat.apprendre("bloc"); Etat.choisi = Etat.connus.find("bloc")
	for a in [0.0, 2.0, 4.0]:
		var dir := Vector2(sin(a), cos(a)); j.charger("foret", Vector3(-4 - dir.x * 4.0, 0, 6 - dir.y * 4.0)); h = j.heros; h.bloque = false; v.cap = a; v.recentrer(); await images(30); var vers := h.global_position + Vector3(-dir.x, 0, -dir.y) * 1.7; vers.y = j.monde.hauteur(vers.x, vers.z); viser(vers); await images(8); verif("derriere un geant, le laser atteint le sol (%.2f m)" % (h.e.vise.distance_to(vers) if h.e.vise else 99.0), h.e.vise != null and h.e.vise.distance_to(vers) < 0.6)
	j.charger("foret", Vector3(-4, 0, 10.4)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(30); viser(Vector3(-4, 1.2, 7.0)); await images(8); verif("un tronc derriere Ougo reste visable (z %.1f)" % (h.e.vise.z if h.e.vise else 99.0), h.e.vise != null and h.e.vise.z > 6.5)
	# la toundra : la piste en traineau et le vol sous la chouette, vus de l'interieur
	Etat.neuf(); Etat.apprendre("bloc"); Etat.apprendre("chouette"); j.charger("toundra", Vector3(1.5, 0, 25)); h = j.heros; h.bloque = false; v.cap = 0.3; v.recentrer(); await images(60); await photo("vr_toundra")
	await bouton("left_hand", "by_button"); j.charger("toundra", Vector3(56, 17.6, -58)); h = j.heros; h.bloque = false; v.cap = PI; v.recentrer(); await images(30); var tl: Objet = j.monde.creer_copie("traineau", Vector3(56, 17.6, -56.4), 0.0); h.copies.append(tl); await images(20); h.global_position = tl.global_position + Vector3.UP * 0.5; await images(60); suivre(); await images(150); ecart = (v.cam.global_position - v._voulu()).length()
	verif("traineau : la vue suit la descente (%.1f m/s, %.2f m d'ecart, tunnel %.1f)" % [tl.vit, ecart, v.tunnel], h.monture == tl and tl.vit > 9.0 and ecart < 0.45 and v.tunnel > 0.9); await photo("vr_traineau"); await images(400); verif("au bout, la vue est toujours avec Ougo (%.2f m)" % (v.cam.global_position - v._voulu()).length(), (v.cam.global_position - v._voulu()).length() < 0.5); suivi = false
	await bouton("left_hand", "by_button"); Etat.reglages.vr_doux = false
	for q in [["vers le bas", PI], ["de cote", PI / 2], ["vers le haut", 0.0]]:
		j.charger("toundra", Vector3(56, 17.6, -58)); h = j.heros; h.bloque = false; v.cap = q[1]; v.recentrer(); await images(30); tl = j.monde.creer_copie("traineau", Vector3(56, 17.6, -56.4), 0.0); h.copies.append(tl); await images(20); h.global_position = tl.global_position + Vector3.UP * 0.8; var eclipses := 0; var sombre := false; var assis := 0; var perdu := 0
		for i in 400:
			await images(1); if h.monture != tl: continue
			assis += 1; if v.noir > 0.9 and not sombre: eclipses += 1
			sombre = v.noir > 0.5; var og: Vector3 = v.cam.global_basis.inverse() * (h.global_position - v.cam.global_position); if og.z > -0.8 or absf(atan2(og.x, -og.z)) > PI / 4: perdu += 1
		verif("maquette par sauts, regard %s : la vue ne clignote pas (%d eclipses), Ougo reste devant (hors de vue %d images sur %d)" % [q[0], eclipses, perdu, assis], assis > 200 and eclipses <= 7 and perdu < assis / 20)
	Etat.reglages.vr_doux = true; await bouton("left_hand", "by_button")
	j.charger("toundra", Vector3(-4, 0, 30)); h = j.heros; h.bloque = false; v.cap = 0.0; regard = 0.0; _tete(); v.recentrer(); await images(40); Etat.choisi = Etat.connus.find("chouette"); viser(Vector3(-4, 0.0, 28.4)); await images(12); verif("rond d'arrivee de la chouette", h.anneau.visible and h.anneau.global_position.distance_to(h.pose_pos) > 6.0)
	entree("right_hand", "trigger", 1.0); await images(4); entree("right_hand", "trigger", 0.0); await images(20); entree("right_hand", "grip", 1.0); await images(4); entree("right_hand", "grip", 0.0); await images(6); entree("left_hand", "grip", 1.0); await images(4); entree("left_hand", "grip", 0.0); var y0 := h.global_position.y; await images(170); ecart = (v.cam.global_position - v._voulu()).length()
	verif("chouette : la vue vole avec Ougo (%.1f m plus haut, %.2f m d'ecart)" % [h.global_position.y - y0, ecart], h.global_position.y - y0 > 2.0 and ecart < 0.6); await photo("vr_chouette"); await images(260); verif("puis il se pose %s lie %s sol %s" % [h.global_position, h.lie, h.au_sol], h.au_sol and h.lie == null)
	await _volcan(); await _desert(); await _falaises(); await _archipel(); await _plateau(); await _coeur(); await _etroit(); await _courir(); await _taille(); await _glissade(); _fin()
func _fin() -> void:
	print("== VR %s" % ("TOUT BON" if rates == 0 else "%d ECHECS" % rates)); get_tree().quit(0 if rates == 0 else 1)
func _volcan() -> void:
	var h: Heros; var ecart := 0.0
	# le volcan : la canne a piment et la montee sur un geyser, vues de l'interieur ; puis le chat perche, vu en maquette
	Etat.neuf(); for q in ["bloc", "tortue", "piment", "geyser"]: Etat.apprendre(q)
	Etat.reglages.vr_doux = true; j.charger("volcan", Vector3(1.0, 0, -9.0)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = 0.4; v.recentrer(); await images(60); await photo("vr_volcan"); await bouton("left_hand", "by_button")
	j.charger("volcan", Vector3(-36, 0.1, 8)); h = j.heros; h.bloque = false; var tv: Node3D = j.monde.creer_copie("tortue", Vector3(-37, -0.6, 8), -PI / 2); h.copies.append(tv); await images(4); h.global_position = tv.global_position + Vector3.UP * 0.7; v.cap = PI / 2; v.recentrer(); await images(30); var pv: Node3D = j.monde.creer_copie("piment", tv.global_position + Vector3(-0.8, 0.7, 0), 0.0); h.copies.append(pv); await images(10); entree("right_hand", "grip", 1.0); await images(4); entree("right_hand", "grip", 0.0); await images(20); suivre(); var x0 := tv.global_position.x; await images(240); ecart = (v.cam.global_position - v._voulu()).length()
	verif("canne a piment : la vue avance avec la tortue (%.1f m, %.2f m d'ecart, pas de %.2f m)" % [x0 - tv.global_position.x, ecart, bond], h.canne and x0 - tv.global_position.x > 3.0 and ecart < 0.5 and bond < 0.35); await photo("vr_canne"); suivi = false
	j.charger("volcan", Vector3(48, 0, -24)); h = j.heros; h.bloque = false; await images(20); var gy: Node3D = j.monde.creer_copie("geyser", Vector3(48, j.monde.hauteur(48, -26.4), -26.4), 0.0); h.copies.append(gy); await images(6); var bv: Node3D = j.monde.creer_copie("bloc", gy.global_position + Vector3.UP * 0.3, 0.0); h.copies.append(bv); await images(20); h.global_position = bv.global_position + Vector3.UP * 1.35; v.recentrer(); await images(10); suivre(); var yv := h.global_position.y; var hautv := 0.0; var pire := 0.0
	for i in 560: await images(1); hautv = maxf(hautv, h.global_position.y - yv); pire = maxf(pire, (v.cam.global_position - v._voulu()).length())
	verif("geyser : la vue monte avec Ougo (%.1f m, %.2f m d'ecart au pire)" % [hautv, pire], hautv > 3.0 and pire < 0.6); suivi = false; await bouton("left_hand", "by_button")
	j.charger("panier", Vector3(0.4, 0, -37.9)); h = j.heros; h.bloque = false; j.monde.boss.coups = 2; j.monde.boss._couleur(); j.monde.boss.etat = "guette"; j.monde.boss.chrono = 99.0; j.monde.boss.global_position = j.monde.boss.centre + Vector3.UP * 4.2; v.cap = -0.9; incl = -0.12; _tete(); v.recentrer(); await images(60); var ov: Vector3 = v.cam.global_basis.inverse() * (j.monde.boss.global_position + Vector3.UP * 3.0 - v.cam.global_position); verif("le chat perche est dans la vue (%.0f degres vers le haut)" % rad_to_deg(atan2(ov.y, -ov.z)), ov.z < 0.0 and absf(atan2(ov.y, -ov.z)) < 0.7); await photo("vr_ronron")
func _desert() -> void: # la barque sous les cotes, vue de l'interieur ; puis la Reine en maquette, et la montee sur son dos
	var h: Heros; Etat.neuf(); for q in ["bloc", "grillon", "os", "coquille"]: Etat.apprendre(q)
	Etat.reglages.vr_doux = true; j.charger("desert", Vector3(1.0, 0, 9.0)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = 0.2; v.recentrer(); await images(60); await photo("vr_desert"); await bouton("left_hand", "by_button")
	j.charger("desert", Vector3(45, 0, -33)); h = j.heros; h.bloque = false; await images(10); for q in [["grillon", 43.4], ["coquille", 47.0]]: h.copies.append(j.monde.creer_copie(q[0], Vector3(q[1], 0.05, -33), 0.0))
	await images(40); h.copies[1].agir(h); v.cap = -PI / 2; v.recentrer(); await images(20); suivre(); var x0 := h.global_position.x; await images(420); var ecart := (v.cam.global_position - v._voulu()).length()
	verif("la barque : la vue avance avec Ougo (%.1f m, %.2f m d'ecart, pas de %.2f m)" % [h.global_position.x - x0, ecart, bond], h.global_position.x - x0 > 6.0 and ecart < 0.5 and bond < 0.35); await photo("vr_barque"); suivi = false; await bouton("left_hand", "by_button")
	j.charger("crane", Vector3(-3, 0, -40)); h = j.heros; h.bloque = false; v.cap = -PI / 2; v.recentrer(); await images(60); await photo("vr_reine"); var r: Reine = j.monde.boss; r.coups = 2; r._couleur(); r.etat = "guette"; h.copies.append(j.monde.creer_copie("coquille", Vector3(-1.5, 0.05, -40), 0.0)); await images(30); h.copies[0].agir(h); suivre(); for i in 1500: await images(1); if r.etat == "nuque": break
	await images(30); verif("la Reine pose Ougo sur son dos (%s, pas de %.2f m)" % [r.etat, bond], r.etat == "nuque" and bond < 0.35); suivi = false; await photo("vr_reine2")
func _falaises() -> void: # le village, le premier envol, le nuage qui traverse, le grand saut
	var h: Heros; Etat.neuf(); for q in ["bloc", "ptero", "eventail", "nuagedodu", "oeufballon"]: Etat.apprendre(q)
	Etat.reglages.vr_doux = true; j.charger("falaises", Vector3(12, 0, 31)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = 0.2; v.recentrer(); await images(60); await photo("vr_falaises"); await bouton("left_hand", "by_button")
	j.charger("falaises", Vector3(-24.6, 0, 21)); h = j.heros; h.bloque = false; v.cap = PI / 2; v.recentrer(); await images(20); h.preter(); suivre(); h.e.tenir_saut = true; h.e.coup("saut"); await images(3); for i in 700: h.e.dir = Vector2(-0.6, 0); await images(1); if h.au_sol and h.global_position.y > 4.5: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await images(20); verif("le vent monte Ougo sur la marche (y %.1f, pas de %.2f m)" % [h.global_position.y, bond], h.global_position.y > 4.5 and bond < 0.35); suivi = false; await photo("vr_marche"); h.poser_ptero()
	j.charger("falaises", Vector3(8, 0.1, -15.2)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(6); suivre(); await images(400); verif("le nuage traverse (z %.1f, pas de %.2f m)" % [h.global_position.z, bond], h.global_position.z < -21.0 and bond < 0.35); suivi = false; await photo("vr_nuage"); await bouton("left_hand", "by_button")
	j.charger("nid", Vector3(29.5, 5, -42)); h = j.heros; h.bloque = false; v.cap = -PI / 2; v.recentrer(); var b: Auvent = j.monde.boss; b.coups = 2; b._couleur(); b.global_position = Vector3(25.5, 5, -37.2); b.etat = "bord"; await images(40); await photo("vr_rocher"); suivre(); for i in 400: h.e.dir = Vector2(1, 0); await images(1); if b.etat == "aile": break
	h.e.dir = Vector2.ZERO; await images(40); verif("Auvent rattrape Ougo (%s, pas de %.2f m)" % [b.etat, bond], b.etat == "aile" and h.au_sol and bond < 0.35); suivi = false; await photo("vr_aile")
func _archipel() -> void: # la bulle au fond, des yeux d'Ougo puis en maquette ; le nautile ; la Baleine
	var h: Heros; Etat.neuf(); for q in ["bloc", "bulle", "crabe", "nautile"]: Etat.apprendre(q)
	Etat.reglages.vr_doux = true; j.charger("archipel", Vector3(-6, 1.1, -34)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = PI; v.recentrer(); await images(60); await photo("vr_archipel")
	j.charger("archipel", Vector3(0, -9, -45)); h = j.heros; h.bloque = false; v.cap = PI; v.recentrer(); await images(60); verif("maquette au fond : Ougo est dans sa bulle", h.sous and h.bulle != null); await photo("vr_fond_maquette")
	await bouton("left_hand", "by_button"); v.recentrer(); await images(30); await photo("vr_fond"); suivre(); var p0 := h.global_position; for i in 300: h.e.dir = Vector2(0.7, 0.7); await images(1)
	h.e.dir = Vector2.ZERO; var ecart := (v.cam.global_position - v._voulu()).length(); verif("marcher au fond (%.1f m, pas de %.2f m, %.2f m d'ecart)" % [h.global_position.distance_to(p0), bond, ecart], h.global_position.distance_to(p0) > 6.0 and bond < 0.35 and ecart < 0.5)
	bond = 0.0; h.e.tenir_saut = true; h.e.coup("saut"); await images(200); h.e.tenir_saut = false; verif("grand saut mou (pas de %.2f m)" % bond, bond < 0.35); suivi = false
	j.charger("archipel", Vector3(-6, 1.1, -34)); h = j.heros; h.bloque = false; await images(10); var na: Node3D = j.monde.creer_copie("nautile", Vector3(0, j.monde.eau, 34), PI / 2); h.copies.append(na); await images(4); na.pilote = true; h.monter(na); v.cap = -PI / 2; v.recentrer(); await images(30); suivre(); p0 = h.global_position; for i in 240: h.e.dir = Vector2(1, 0); await images(1)
	h.e.dir = Vector2.ZERO; ecart = (v.cam.global_position - v._voulu()).length(); verif("le nautile : la vue avance avec Ougo (%.1f m, %.2f m d'ecart, pas de %.2f m)" % [h.global_position.distance_to(p0), ecart, bond], h.global_position.distance_to(p0) > 5.0 and ecart < 0.5 and bond < 0.35); await photo("vr_nautile"); suivi = false
	j.charger("nacre", Vector3(34, 0.6, 10)); h = j.heros; h.bloque = false; v.cap = PI; incl = -0.3; _tete(); v.recentrer(); await images(60); await photo("vr_baleine"); incl = 0.0; _tete(); await bouton("left_hand", "by_button")
func _plateau() -> void: # peindre un menhir a la gachette et lui taper l'epaule, puis les Geants en maquette et des yeux d'Ougo
	var h: Heros; Etat.neuf(); for q in ["marcheur", "miroir", "orage", "bloc"]: Etat.apprendre(q)
	for f in ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3", "to_porteur_1", "to_porteur_2", "to_porteur_3"]: Etat.faire(f)
	Etat.reglages.vr_doux = true; j.charger("plateau", Vector3(-50, 0.2, 16)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = 0.0; v.recentrer(); await images(40); Etat.choisi = 0; viser(Vector3(-50, 0.0, 13.6)); await images(12); entree("right_hand", "trigger", 1.0); await images(4); entree("right_hand", "trigger", 0.0); await images(30); verif("un menhir peint a la gachette", h.copies.size() == 1); await photo("vr_menhir")
	if h.copies.size() == 1:
		var x: ObjetPlateau = h.copies[0]; for i in 400: await images(1); if x.marche <= 0.0 and x.fait_ > 0: break
		var a0: float = x.rotation.y; h.global_position = x.global_position - x.global_basis.z * 1.5; h.corps.rotation.y = x.rotation.y; await images(8); await bouton("right_hand", "by_button"); await images(60); verif("une tape le tourne a droite (%.0f degres)" % rad_to_deg(wrapf(x.rotation.y - a0, -PI, PI)), absf(wrapf(x.rotation.y - a0, -PI, PI) + PI / 2.0) < 0.1)
	j.charger("plateau", Vector3(-3, 1.4, -2)); h = j.heros; h.bloque = false; v.cap = 0.0; incl = -0.1; _tete(); v.recentrer(); await images(120); verif("les Geants sont la", j.monde.boss is Geants); await photo("vr_geants"); await bouton("left_hand", "by_button"); incl = 0.25; _tete(); v.recentrer(); await images(60); await photo("vr_geants2"); incl = 0.0; _tete(); await bouton("left_hand", "by_button")
	j.charger("tonnerre", Vector3(0, 0.2, 34)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(60); await photo("vr_gorge")
func _coeur() -> void: # finir un pointille a la gachette, tirer une page, puis le Blanc et la derniere page
	var h: Heros; Etat.neuf(); for q in ["rondin", "bloc"]: Etat.apprendre(q)
	Etat.reglages.vr_doux = true; j.charger("coeur", Vector3(0, 0.2, 49.4)); h = j.heros; h.bloque = false; if j.premiere_personne: await bouton("left_hand", "by_button")
	v.cap = 0.0; v.recentrer(); await images(40); Etat.choisi = 0; viser(Vector3(0, 0.0, 46.6)); await images(12); entree("right_hand", "trigger", 1.0); await images(4); entree("right_hand", "trigger", 0.0); await images(30); verif("un pointille fini a la gachette", Etat.fait("co_pt_1")); await photo("vr_pointille")
	for q in Empreintes.TOUT: Etat.apprendre(q)
	Etat.choisi = 0; await bouton("left_hand", "ax_button"); await images(20); verif("X ouvre les familles d'empreintes", j.hud.ecran == "roue" and j.hud.zones.size() == 32); var vue_id: String = j.hud.ordre()[j.hud.sel]; await photo("vr_familles"); entree("right_hand", "grip", 1.0); await images(4); entree("right_hand", "grip", 0.0); await images(6); verif("la prise droite met une favorite, sans lancer la liane : %s" % [Etat.favoris], Etat.favoris == [vue_id] and j.hud.ecran == "roue" and h.lie == null); await bouton("left_hand", "ax_button"); await images(6); verif("X referme", j.hud.ecran == "")
	j.charger("coeur", Vector3(1, 0.2, 9)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(60); await photo("vr_marge")
	for f in ["bl_pli_1", "bl_pli_2", "bl_des_1", "bl_des_2", "bl_des_3", "bl_des_4", "bl_des_5", "bl_des_6"]: Etat.faire(f)
	j.charger("blanche", Vector3(0, 0.2, -34.2)); h = j.heros; h.bloque = false; v.cap = 0.0; v.recentrer(); await images(80); verif("le Blanc est la", j.monde.boss is Blanc); await photo("vr_blanc"); await bouton("left_hand", "by_button"); incl = 0.2; _tete(); v.recentrer(); await images(60); await photo("vr_blanc2"); incl = 0.0; _tete(); await bouton("left_hand", "by_button")
	h.corps.rotation.y = PI; await images(20); await bouton("right_hand", "by_button"); await images(20); verif("la main du Blanc, au bouton", Etat.fait("blanc")); j.hud.lignes = []; j.hud.ouvrir_fin(); j.hud.t_fin = 9.0; await images(30); await photo("vr_fin"); await bouton("right_hand", "ax_button"); await images(10); verif("la derniere page se ferme", j.hud.ecran == "")
var suivi := false; var bond := 0.0; var cam0 := Vector3.ZERO   # plus grand pas de la vue d'une image a l'autre, les yeux ouverts
func suivre() -> void: suivi = true; bond = 0.0; cam0 = v.cam.global_position
func verif(q: String, ok: bool) -> void:
	if not ok: rates += 1
	print("   ", "ok    " if ok else "ECHEC ", q)
func images(n: int) -> void: for i in n: await get_tree().process_frame; await get_tree().physics_frame
func photo(n: String) -> void:
	if photos: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://../captures/%s.jpg" % n, 0.9)
var poses := {}   # comme un vrai casque : les positions sont redonnees a chaque image
func _process(_dt: float) -> void:
	if suivi: var c := v.cam.global_position; var pas := Vector2(c.x - cam0.x, c.z - cam0.z).length(); cam0 = c; if maxf(v.noir, j.hud.voile) < 0.5 and pas > bond: bond = pas; if pas > 0.2: print("      vue ", snappedf(pas, 0.01), " noir ", snappedf(v.noir, 0.01), " ougo ", j.heros.global_position, " lance ", j.heros.lance, " monture ", j.heros.monture)
	for n in poses: tr[n].set_pose(poses[n][0], poses[n][1], Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)
func _poser(n: String, p: String, t: Transform3D) -> void: poses[n] = [p, t]; tr[n].set_pose(p, t, Vector3.ZERO, Vector3.ZERO, XRPose.XR_TRACKING_CONFIDENCE_HIGH)
func _tete() -> void: _poser("head", "default", Transform3D(Basis(Vector3.UP, regard) * Basis(Vector3.RIGHT, incl), tete))
func _mains(dir: Vector3) -> void:
	for n in [["left_hand", -0.22], ["right_hand", 0.22]]: var p := tete + Basis(Vector3.UP, regard) * Vector3(n[1], -0.42, -0.35); _poser(n[0], "aim", Transform3D(Basis.looking_at(Basis(Vector3.UP, regard) * dir), p))
func viser(p: Vector3) -> void: # tourne la manette droite vers un point du monde
	var l: Vector3 = v.global_transform.affine_inverse() * p / v.world_scale; var o := tete + Basis(Vector3.UP, regard) * Vector3(0.22, -0.42, -0.35); _poser("right_hand", "aim", Transform3D(Basis.looking_at(l - o), o))
func entree(n: String, a: String, x: Variant) -> void: tr[n].set_input(a, x)
func bouton(n: String, a: String) -> void: entree(n, a, true); await images(3); entree(n, a, false); await images(3)
func cliquer(i: int) -> void:
	for k in 40: var r: Rect2 = j.hud.zones[i]; var c := r.get_center(); viser(v.ecran.global_transform * Vector3((c.x / 1600 - 0.5) * 1.6, (0.5 - c.y / 900) * 0.9, 0)); await images(1)
	verif("laser sur le bouton", j.hud.sel == i); entree("right_hand", "trigger", 1.0); await images(3); entree("right_hand", "trigger", 0.0); await images(3)
func _taille() -> void: # dans sa peau : trois hauteurs d'yeux, jamais dans un plafond
	j.hud.ecran = ""; get_tree().paused = false; j.charger("vallee", Vector3(1.0, 0, 21.5)); j.hud.lignes = []; j.hud.apres = Callable(); var h := j.heros; h.bloque = false; if j.premiere_personne: j.premiere_personne = false; v._echelle()
	await images(30); j.pause(); v.changer_vue(); verif("change de vue en pause : Ougo cache tout de suite", not h.corps.visible); j.fermer(); Etat.reglages.vr_taille = 1.0; v.changer_taille(); v.changer_taille(); incl = -0.12; _tete()
	for i in 3: # moyenne, grande, petite
		await images(60); var y := v.cam.global_position.y - h.global_position.y; var attendu: float = [1.5, 1.85, 1.15][i]; verif("taille %d : yeux a %.2f m, sol ressenti a %.2f m" % [i, y, y / v.world_scale], absf(y - attendu) < 0.1); v.cap = 0.25; await images(30); await photo("vr_taille%d" % i); v.changer_taille()
	var n := 0; var bas := 0; var dedans := []; var bille := SphereShape3D.new(); bille.radius = 0.1
	for f in DirAccess.get_files_at("res://scripts/regions"):
		if not f.ends_with(".gd"): continue
		var reg := f.get_basename(); j.charger(reg); j.hud.lignes = []; j.hud.apres = Callable(); h = j.heros; h.process_mode = Node.PROCESS_MODE_DISABLED; await images(3)
		for o in j.monde.d.objets:
			if not o.g in ["passage", "porte", "pnj", "ambre", "panneau"]: continue
			var a: float = o.get("a", 0.0); var q := Vector3(o.p.x + sin(a) * 1.3, 0, o.p.y + cos(a) * 1.3); q.y = j.monde.hauteur(q.x, q.z); h.global_position = q; h.force_update_transform()
			var libre := PhysicsShapeQueryParameters3D.new(); libre.shape = bille; libre.collision_mask = 1; libre.exclude = [h.get_rid()]; var e_ := j.get_world_3d().direct_space_state
			libre.transform.origin = q + Vector3.UP * 1.15; if not e_.intersect_shape(libre, 1).is_empty(): continue   # Ougo lui-meme n'y tient pas
			for k: float in [0.5, 1.0]:
				Etat.reglages.vr_taille = k; var y := v.oeil(); n += 1; bas += int(y < 1.14 + 0.7 * k); libre.transform.origin = q + Vector3.UP * y; if not e_.intersect_shape(libre, 1).is_empty() or j.monde.mur(q.x, q.z) > q.y + y: dedans.append([reg, o.g, k, snappedf(y, 0.01)])
	Etat.reglages.vr_taille = 0.5; verif("%d endroits : %d plafonds bas, %d fois les yeux dans le decor %s" % [n, bas, dedans.size(), dedans.slice(0, 5)], n > 300 and dedans.is_empty())
	if j.premiere_personne: j.premiere_personne = false; v._echelle()
func _glissade() -> void: # la grande descente, conduite au stick : la vue tourne avec la piste, dans les quatre facons de jouer
	j.hud.ecran = ""; get_tree().paused = false; Etat.apprendre("traineau")
	for q in [["maquette, par crans", false, false, 2000.0], ["maquette, en continu", false, true, 330.0], ["dans sa peau, par crans", true, false, 330.0], ["dans sa peau, en continu", true, true, 330.0]]:
		if j.premiere_personne != q[1]: await bouton("left_hand", "by_button")
		Etat.reglages.vr_tourne = q[2]; j.charger("glissade"); j.hud.lignes = []; j.hud.apres = Callable(); var h := j.heros; h.bloque = false; var r: GDScript = j.monde.region; var d: Vector3 = r.point(0.0); v.cap = -PI / 2; regard = 0.0; incl = -0.1; _tete(); v.recentrer(); await images(30)
		var tl: Objet = j.monde.creer_copie("traineau", d, PI / 2); h.copies.append(tl); await images(20); h.global_position = tl.global_position + Vector3.UP * 0.5; await images(50); var c: MecaGlisse = get_tree().get_first_node_in_group("glisse"); var n := 0; var perdu := 0; var travers := 0; var eclipses := 0; var sombre := false; var clic := [20.0, 126.0, 312.0]
		while n < 9000 and h.monture == tl and c.s < minf(q[3], r.arrivee - 1.0):
			var but: Vector3 = r.point(minf(c.s + 9.0, r.bout)); if c.rang >= 0 and c.rang < c.total() and r.anneaux[c.rang][0] - c.s < 16.0: but = r.anneaux[c.rang][1]
			var w := Vector2(but.x - h.global_position.x, but.z - h.global_position.z).normalized().rotated(v.cam.global_basis.get_euler().y); entree("left_hand", "primary", Vector2(w.x, -w.y)); await images(1); n += 1
			if v.noir > 0.5 and not sombre: eclipses += 1
			sombre = v.noir > 0.5; var og: Vector3 = v.cam.global_basis.inverse() * (h.global_position - v.cam.global_position); if not q[1] and (og.z > -0.8 or absf(atan2(og.x, -og.z)) > PI / 4): perdu += 1
			travers += int(absf(wrapf(c.vers() - v.cam.global_basis.get_euler().y, -PI, PI)) > PI / 4)
			if clic and c.s > clic[0]: await photo("vr_glisse%d%d_%d" % [int(q[1]), int(q[2]), clic.pop_front()])
		if h.monture != tl: print("   . descendu en %s, piste %s, au talus %.1f, traineau %s" % [h.global_position, r.point(c.s), r.talus(c.s) + 2.8, is_instance_valid(tl)])
		entree("left_hand", "primary", Vector2.ZERO); verif("glissade, %s : %d m, %d anneaux, %d eclipses, Ougo hors de vue %d images et de travers %d sur %d" % [q[0], c.s, c.pris, eclipses, perdu, travers, n], c.s >= minf(q[3], r.arrivee - 1.0) and c.pris >= (36 if q[3] > 999.0 else 9) and perdu < n / 20 and travers < n / 20)
	Etat.reglages.vr_tourne = false; await images(200); if j.premiere_personne: await bouton("left_hand", "by_button")
func _courir() -> void: # clic du stick gauche
	j.hud.ecran = ""; get_tree().paused = false; j.charger("vallee", Vector3(-5, 0, 20)); j.hud.lignes = []; j.hud.apres = Callable(); var h := j.heros; h.bloque = false; await images(30)
	entree("left_hand", "primary", Vector2(0, 1)); await images(20); verif("stick : il marche (%.1f)" % Vector2(h.velocity.x, h.velocity.z).length(), not h.court and Vector2(h.velocity.x, h.velocity.z).length() > 3.0)
	await bouton("left_hand", "primary_click"); await images(8); verif("clic du stick : il court (%.1f)" % Vector2(h.velocity.x, h.velocity.z).length(), h.court and Vector2(h.velocity.x, h.velocity.z).length() > 7.0)
	entree("left_hand", "primary", Vector2.ZERO); await images(60); verif("il s'arrete, et remarchera", not h.court and not h.e.courir)
func _etroit() -> void: # devant chaque porte, le dos a la falaise : la vue ne grimpe pas sur le mur, et Ougo reste visible
	if j.premiere_personne: await bouton("left_hand", "by_button")
	j.hud.ecran = ""; get_tree().paused = false; var n := 0; var rate := []; var pire := 0.0; var pres := 99.0
	for f in DirAccess.get_files_at("res://scripts/regions"):
		if not f.ends_with(".gd"): continue
		var reg := f.get_basename(); j.charger(reg); j.hud.lignes = []; j.hud.apres = Callable()
		for o in j.monde.d.objets:
			if o.g != "passage": continue
			var a: float = o.get("a", 0.0)
			for k in [[1.5, 0.0], [3.0, 1.2], [3.0, -1.2]]:
				var q := Vector3(o.p.x + sin(a) * k[0] + cos(a) * k[1], 0, o.p.y + cos(a) * k[0] - sin(a) * k[1]); q.y = j.monde.hauteur(q.x, q.z); j.heros.global_position = q
				for i in 24:
					v.cap = i * TAU / 24; var c := v._voulu(); n += 1; pire = maxf(pire, c.y - q.y); pres = minf(pres, Vector2(c.x - q.x, c.z - q.z).length())
					if j.monde.mur(c.x, c.z) + 0.2 > c.y or v._cache(c, q): rate.append([reg, o.id, i, k, (c - q).snapped(Vector3.ONE * 0.1), j.monde.mur(c.x, c.z) + 0.2 > c.y, j.monde.barre(q, c, 0.1)])
	verif("devant les portes, dans tous les sens : %d vues, au plus %.1f m au-dessus d'Ougo, au plus pres %.1f m, %d cachees %s" % [n, pire, pres, rate.size(), rate.slice(0, 6)], n > 1000 and pire < 6.0 and rate.size() <= 6)
	var po: Dictionary = {}; j.charger("foret"); for o in j.monde.d.objets: if o.g == "passage" and o.id == "porte_mere": po = o
	for mode in [["continu", true], ["par sauts", false]]: # le tour complet, au stick, devant la porte de l'Arbre-Mere
		j.charger("foret", Vector3(po.p.x + 0.6, 0, po.p.y + 1.6)); j.hud.lignes = []; var h := j.heros; h.bloque = false; Etat.reglages.vr_doux = mode[1]; Etat.reglages.vr_tourne = mode[1]; v.cap = 0.0; v.recentrer(); await images(60); var haut_ := 0.0; var cachees := 0; var suite := 0; var long := 0
		for i in 420:
			if mode[1]: entree("right_hand", "primary", Vector2(0.9, 0))
			else: entree("right_hand", "primary", Vector2(1.0 if i % 30 < 8 else 0.0, 0))
			await images(1); var c := v.ancre; haut_ = maxf(haut_, c.y - h.global_position.y); var k: bool = v._cache(c, h.global_position) or j.monde.mur(c.x, c.z) + 0.1 > c.y; cachees += int(k); suite = suite + 1 if k else 0; long = maxi(long, suite)
			if i in [90, 200, 310] and mode[1]: incl = -0.5; _tete(); await images(2); await photo("vr_etroit%d" % i); incl = 0.0; _tete()
		entree("right_hand", "primary", Vector2.ZERO); await images(20); verif("tour %s devant la porte : au plus %.1f m de haut, cache %d images sur 420, %d de suite" % [mode[0], haut_, cachees, long], haut_ < 6.0 and long <= 20)
	Etat.reglages.vr_doux = true; Etat.reglages.vr_tourne = false
