class_name Jeu extends Node3D
# Chef d'orchestre : region en cours, camera ou casque, commandes, menus.
var monde: Monde; var heros: Heros; var hud: Hud; var vr: Vr = null; var couche: CanvasLayer; var cam: Camera3D
var joue := false; var secousse := 0.0; var occupe := false; var manette := false; var auto := false
var premiere_personne := false:
	set(v): premiere_personne = v; RenderingServer.global_shader_parameter_set("arbres_pres", 0.0 if v else 4.5)   # dans la peau d'Ougo, les feuillages restent pleins
const CHAMP := 52.0; var suit := 0.0; var raide := 0.0; var lacet := 0.0; var tangage := -0.62; var recul := 9.0; var pivot := Vector3.ZERO; var recul_vu := 9.0; var hausse := 0.0; var leve := 0.0; var t := 0.0; var stick_nav := 0.0

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; auto = get_parent() != get_tree().root or OS.get_cmdline_user_args().has("controle") or OS.get_cmdline_user_args().has("faux_casque")
	_touches(); hud = Hud.new(); hud.jeu = self
	var x := XRServer.find_interface("OpenXR"); var casque := x != null and x.is_initialized()
	if casque or OS.get_cmdline_user_args().has("faux_casque"):
		vr = Vr.new(); vr.jeu = self; vr.reel = casque; vr.hud = hud; add_child(vr); hud.vr = true
		if casque: get_viewport().use_xr = true; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.physics_ticks_per_second = 90
	else:
		cam = Camera3D.new(); cam.fov = CHAMP; cam.far = 400; cam.near = 0.1; add_child(cam); cam.make_current(); couche = CanvasLayer.new(); add_child(couche); couche.add_child(hud)
	titre()
	if OS.has_feature("vr") and vr == null: hud.toast("Aucun casque trouvé : le jeu s'ouvre à l'écran.")
	if OS.get_cmdline_user_args().has("controle"): _controle()
func _controle() -> void: # verifie un .exe tout juste fabrique : -- controle dossier (sans fenetre, il ne fait pas de photo)
	var ou: String = OS.get_cmdline_user_args()[-1]; Etat.fichier = "user://controle.json"; var im := func(n: int) -> void: for i in n: await get_tree().process_frame
	await im.call(60); await _photo(ou + "/exe_titre.jpg")
	nouvelle(); var texte := not hud.lignes.is_empty(); hud.lignes = []; heros.bloque = false; for id in Empreintes.TOUT: Etat.apprendre(id)
	Etat.choisi = 0; await im.call(30); heros.e.coup("peindre"); await im.call(60); var bon := heros.copies.size() == 1; var pose: bool = heros.au_sol
	charger("grotte"); await im.call(60); var grotte: bool = monde.cuit != null and monde.boss != null; charger("ventre"); await im.call(30); grotte = grotte and monde.cuit != null and monde.boss != null; charger("marais", Vector3(22, 0, 12.5)); await im.call(60); var marais: bool = monde.cuit != null and heros.au_sol and Sons.flux("m_marais") != null; lacet = 0.35; tangage = -0.35; await im.call(60); await _photo(ou + "/exe_marais.jpg"); charger("arbre"); await im.call(30); var foret: bool = monde.cuit != null and monde.boss != null; charger("foret", Vector3(-13, 0, 14.5)); await im.call(60); foret = foret and monde.cuit != null and heros.au_sol and Sons.flux("m_foret") != null; lacet = 0.5; tangage = -0.25; await im.call(60); await _photo(ou + "/exe_foret.jpg"); charger("glacier"); await im.call(30); var toundra: bool = monde.cuit != null and monde.boss != null; charger("toundra", Vector3(1.5, 0, 26)); await im.call(60); toundra = toundra and monde.cuit != null and heros.au_sol and Sons.flux("m_toundra") != null; lacet = 0.3; tangage = -0.2; await im.call(60); await _photo(ou + "/exe_toundra.jpg"); charger("panier"); await im.call(30); var volcan: bool = monde.cuit != null and monde.boss != null; charger("volcan", Vector3(1.0, 0, -8)); await im.call(60); volcan = volcan and monde.cuit != null and heros.au_sol and Sons.flux("m_volcan") != null; lacet = 0.3; tangage = -0.2; await im.call(60); await _photo(ou + "/exe_volcan.jpg"); charger("crane"); await im.call(30); var desert: bool = monde.cuit != null and monde.boss != null; charger("desert", Vector3(1.0, 0, 9)); await im.call(60); desert = desert and monde.cuit != null and heros.au_sol and Sons.flux("m_desert") != null; lacet = 0.2; tangage = -0.2; await im.call(60); await _photo(ou + "/exe_desert.jpg"); charger("nid"); await im.call(30); var falaises: bool = monde.cuit != null and monde.boss != null; charger("falaises", Vector3(12, 0, 30)); await im.call(60); falaises = falaises and monde.cuit != null and heros.au_sol and Sons.flux("m_falaises") != null; lacet = 0.35; tangage = -0.25; await im.call(60); await _photo(ou + "/exe_falaises.jpg"); charger("nacre"); await im.call(30); var archipel: bool = monde.cuit != null and monde.boss != null; charger("archipel", Vector3(-6, 0, -25)); await im.call(60); archipel = archipel and monde.cuit != null and heros.au_sol and Sons.flux("m_archipel") != null; lacet = 0.35; tangage = -0.25; await im.call(60); await _photo(ou + "/exe_archipel.jpg"); charger("tonnerre"); await im.call(30); var plateau: bool = monde.cuit != null and Sons.flux("m_tonnerre") != null; charger("plateau", Vector3(3, 0, 22)); await im.call(60); plateau = plateau and monde.cuit != null and monde.boss != null and heros.au_sol and Sons.flux("m_plateau") != null; lacet = 0.1; tangage = -0.1; await im.call(60); await _photo(ou + "/exe_plateau.jpg"); charger("blanche"); await im.call(30); var coeur: bool = monde.cuit != null and monde.boss != null and Sons.flux("m_blanc") != null; charger("coeur", Vector3(1.5, 0, 10)); await im.call(60); coeur = coeur and monde.cuit != null and heros.au_sol and Sons.flux("m_coeur") != null; lacet = 0.3; tangage = -0.3; await im.call(60); await _photo(ou + "/exe_coeur.jpg"); charger("vallee", Vector3(1.5, 0, 21)); heros.bloque = false; lacet = 0.3; tangage = -0.45; await im.call(90); await _photo(ou + "/exe_village.jpg")
	pose = pose and heros.au_sol and monde.cuit != null; var son := Sons.flux("m_vallee") != null
	var vrai_vr := OS.has_feature("vr"); var openxr := bool(ProjectSettings.get_setting_with_override("xr/openxr/enabled")); var v := str(ProjectSettings.get_setting("application/config/version")); var tout := bon and pose and son and texte and grotte and marais and foret and toundra and volcan and desert and falaises and archipel and plateau and coeur and openxr == vrai_vr
	print("CONTROLE %s version=%s vr=%s openxr=%s peindre=%s sol=%s son=%s texte=%s grotte=%s marais=%s foret=%s toundra=%s volcan=%s desert=%s falaises=%s archipel=%s plateau=%s coeur=%s images/s=%d vr_actif=%s" % ["TOUT BON" if tout else "ECHEC", v, vrai_vr, openxr, bon, pose, son, texte, grotte, marais, foret, toundra, volcan, desert, falaises, archipel, plateau, coeur, Engine.get_frames_per_second(), get_viewport().use_xr]); get_tree().quit(0 if tout else 1)
func _photo(f: String) -> void:
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(f, 0.9)
func oreille() -> Vector3: return get_viewport().get_camera_3d().global_position if get_viewport().get_camera_3d() else Vector3.ZERO

# ------------------------------------------------------------ parties et regions
func charger(n: String, ou: Variant = null) -> void:
	if monde: remove_child(monde); monde.free()
	hud.chrono = 0.0; hud.compte = ""; hud.degage = false; hud.lignes = []; hud.apres = Callable(); monde = Monde.new(); monde.process_mode = PROCESS_MODE_PAUSABLE; monde.jeu = self; monde.hud = hud; add_child(monde)
	heros = Heros.new(); heros.m = monde; monde.heros = heros; monde.construire(n)
	var p: Vector3 = ou if ou != null else monde.d.depart
	for o in monde.d.objets: if o.g == "passage" and not o.has("s") and Vector2(p.x, p.z).distance_to(o.p) < 3.0: p = Vector3(o.p.x + sin(o.get("a", 0.0)) * 3.0, p.y, o.p.y + cos(o.get("a", 0.0)) * 3.0)   # une vieille partie sauvee la ou se dresse maintenant une porte
	for v in get_tree().get_nodes_in_group("virage"): p = _hors_du_mur(p, v.position)
	if monde.d.has("eau_basse") and monde.hauteur(p.x, p.z) < monde.d.eau - 0.3 and p.y < monde.d.eau: monde.maree_vite(true)   # on arrive au fond : l'eau est basse
	p.y = maxf(p.y, monde.hauteur(p.x, p.z) + 0.05); heros.position = p; heros.sur = p; heros.sur_haut = p if not monde.basse and monde.hauteur(p.x, p.z) > monde.eau else Vector3.ZERO; monde.add_child(heros); heros.corps.rotation.y = PI
	if monde.lagon and monde.hauteur(p.x, p.z) < monde.eau - 1.0 and p.y < monde.eau - 1.0: # on arrive au fond : deja dans une bulle, et le dernier endroit sec est connu
		var s: Vector3 = monde.d.get("sec", monde.d.depart); s.y = monde.hauteur(s.x, s.z) + 0.05; heros.sur = s; heros.sur_haut = s; var b: ObjetArchipel = monde.creer_copie("bulle", p, 0.0); heros.copies.append(b); b.tenir(heros); heros.sous = true; heros.sur_fond = p
	pivot = p + Vector3.UP; lacet = 0.0; Etat.region = n; Sons.musique(monde.d.musique)
	if vr: vr.recentrer()
func _hors_du_mur(p: Vector3, c: Vector3) -> Vector3: # sauve dans le creux d'un mur courbe, dont le tour n'est pas garde : on reprend juste a cote, sur du solide
	var q := Vector2(p.x - c.x, p.z - c.z); if q.length() > 2.3: return p
	q = q.normalized() if q.length() > 0.1 else Vector2.DOWN
	for i in 8:
		var r := q.rotated(PI / 4.0 * [0, 1, -1, 2, -2, 3, -3, 4][i]) * 2.5; var ici := Vector3(c.x + r.x, 0.0, c.z + r.y); ici.y = monde.hauteur(ici.x, ici.z)
		if absf(ici.y - c.y) < 0.6 and not get_tree().get_nodes_in_group("fine").any(func(f: MecaToundra) -> bool: return f.dans(ici, 0.5)): return ici
	return p
func aller(n: String, ou: Variant = null, cap := PI) -> void:
	if occupe: return
	occupe = true; heros.bloque = true; var w := create_tween(); w.tween_property(hud, "voile", 1.0, 0.5); await w.finished
	charger(n, ou); heros.corps.rotation.y = cap; lacet = wrapf(cap + PI, -PI, PI); hud.toast(monde.d.nom); Etat.faire("vu_" + n); garder()
	if monde.d.get("sombre", false): monde.plus_tard(7.0, func() -> void: monde.astuce("entree", "Coincé dans une grotte ? La pause peut te ramener à l'entrée."))
	if vr: vr.cap = lacet; vr.recentrer()
	w = create_tween(); w.tween_property(hud, "voile", 0.0, 0.7); occupe = false
func garder() -> bool:
	if heros == null or auto: return true
	Etat.region = monde.nom; Etat.pos = heros.sur; _abri(monde.d); var bon := Etat.sauver(); if not bon: hud.toast("La partie n'a pas pu être sauvée. Le disque est peut-être plein.")
	Etat.region = monde.nom; return bon
func sortir() -> void: # on ne quitte jamais une partie sans dire qu'elle n'est pas sauvee
	if garder(): titre(); return
	hud.ouvrir_menu("Ta partie n'a pas pu être sauvée", [["Réessayer", sortir], ["Continuer à jouer", fermer], ["Quitter sans sauver", titre]])
func _abri(d: Dictionary) -> void: # chez un gardien deja soigne, on reprendra dehors
	var a: Array = d.get("abri", [])
	if not a.is_empty() and Etat.fait(a[0]) and Vector2(Etat.pos.x, Etat.pos.z).distance_to(a[1]) < a[2]: Etat.region = a[3]; Etat.pos = a[4]
func titre() -> void:
	hud.lignes = []; hud.apres = Callable(); hud.chrono = 0.0; hud.voile = 0.0; joue = false; get_tree().paused = false; charger("vallee", Vector3(-0.6, 0, 20.5)); heros.corps.rotation.y = 0.1; heros.bloque = true; heros.visible = true; var l := [["Nouvelle partie", recommencer]]
	if not Etat.prises().is_empty(): l.push_front(["Continuer", continuer]); l.append(["Mes parties", parties])
	l.append(["Commandes", commandes]); if vr == null: l.append(["Plein écran", plein])
	if vr and Etat.finesse == 0: l.append(_image())
	l.append(["Quitter", quitter]); hud.ouvrir_menu("", l, "titre"); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
func recommencer() -> void: # une place libre : on commence tout de suite, les autres parties ne bougent pas
	if Etat.libre() > 0: nouvelle(Etat.libre()); return
	var l := []
	for p: int in Etat.prises(): l.append([_resume(p), _sur.bind("Cette partie sera effacée. Tu es sûr ?", "Oui, commencer une nouvelle partie", nouvelle.bind(p), recommencer)])
	l.append(["Retour", titre]); hud.ouvrir_menu("Les quatre places sont prises. Laquelle remplacer ?", l); hud.sel = l.size() - 1
func _sur(question: String, oui: String, faire: Callable, non: Callable) -> void: hud.ouvrir_menu(question, [["Non, je garde ma partie", non], [oui, faire]])
func _resume(p: int) -> String:
	var d := Etat.apercu(p); if d.is_empty(): return "Partie %d : abîmée" % p
	var n := int(d.joue) if d.get("joue") is float else 0
	return "Partie %d : " % p + str(Monde.donnees(d.region).nom) + ", %d h %02d" % [n / 3600, n / 60 % 60] + ", %d ambres" % int(d.ambres)
func parties() -> void:
	var l := []
	for p: int in Etat.prises(): l.append([_resume(p), _partie.bind(p)])
	if l.is_empty(): titre(); return
	l.append(["Retour", titre]); hud.ouvrir_menu("Mes parties", l); hud.sel = maxi(Etat.prises().find(Etat.derniere()), 0)
func _partie(p: int) -> void: hud.ouvrir_menu(_resume(p), [["Jouer", reprendre.bind(p)], ["Effacer cette partie", _sur.bind("Effacer cette partie pour toujours ?", "Oui, l'effacer", _effacer.bind(p), parties)], ["Retour", parties]])
func _effacer(p: int) -> void: Etat.sur(p, Etat.oublier); parties()
func nouvelle(p := 1) -> void:
	Etat.place = p; Etat.neuf(); charger("vallee"); fermer(); joue = true
	hud.parler("Ougo", ["Aïe, ma tête… J'ai dormi au fond de mon trou, moi ?", "Tiens, ma main droite est toute rouge. De l'ocre ? Et elle brille !", "Ce bloc de pierre a une main dessinée dessus. Et si je le touchais ?"])
func continuer() -> void: reprendre(Etat.derniere())
func reprendre(p: int) -> void:
	Etat.place = p
	if Etat.charger():
		_abri(Monde.donnees(Etat.region)); charger(Etat.region, Etat.pos); fermer(); joue = true
		if Etat.secouru != "": hud.toast({"secours": "Ta dernière sauvegarde était abîmée. J'ai repris celle d'avant.", "repare": "Ta sauvegarde était abîmée. J'ai repris ce qui restait."}[Etat.secouru])
	else: hud.ouvrir_menu("Ta partie est illisible. Rien n'a été effacé.", [["Revenir au titre", titre], ["Commencer une nouvelle partie", recommencer], ["Mes parties", parties]])
func fermer() -> void:
	hud.ecran = ""; get_tree().paused = false; heros.bloque = not hud.lignes.is_empty(); heros.e.coups.clear(); if vr == null and not auto: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func pause() -> void:
	var cadence := roundi(Engine.get_frames_per_second())
	get_tree().paused = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pc := func(n: String) -> Callable: return func() -> String: return {"son": "Bruitages", "musique": "Musique"}[n] + " : %d %%" % roundi(Etat.reglages[n] * 100)
	var l := [["Reprendre", fermer], ["Carte", func() -> void: hud.ecran = "carte"], [pc.call("musique"), _regle.bind("musique")], [pc.call("son"), _regle.bind("son")]]
	if vr: l.append([func() -> String: return "Vue : " + ("dans la peau d'Ougo" if premiere_personne else "maquette"), vr.changer_vue]); l.append([func() -> String: return "Taille dans sa peau : " + ["petite, comme Ougo", "moyenne", "grande"][roundi(Etat.reglages.vr_taille * 2.0)], vr.changer_taille]); l.append([func() -> String: return "Caméra : " + ("douce" if Etat.reglages.vr_doux else "par sauts (confort)"), func() -> void: Etat.reglages.vr_doux = not Etat.reglages.vr_doux; Etat.garder_reglages()]); l.append([func() -> String: return "Tourner : " + ("en continu" if Etat.reglages.vr_tourne else "par crans (confort)"), func() -> void: Etat.reglages.vr_tourne = not Etat.reglages.vr_tourne; Etat.garder_reglages()]); l.append([func() -> String: return "Halo noir anti-nausée : " + ("oui" if Etat.reglages.vr_halo else "non"), func() -> void: Etat.reglages.vr_halo = not Etat.reglages.vr_halo; Etat.garder_reglages()]); l.append(["Recentrer", vr.recentrer])
	else: l.append(["Plein écran", plein])
	if vr and Etat.finesse == 0: l.append(_image())
	if not pierres().is_empty() and not monde.d.get("sombre", false): l.insert(2, ["Voyager", voyager])
	if bloque_ici(): l.insert(2, ["Retourner à l'entrée", entree])   # on a pu filouter, et se retrouver la ou rien ne permet de revenir
	l.append(["Commandes", commandes]); l.append(["Sauver et revenir au titre", sortir]); hud.ouvrir_menu("Pause" if Etat.finesse == 2 else "Pause (%d images/s)" % cadence, l)
func _image() -> Array: return [func() -> String: return "Image : " + ("nette partout" if Etat.reglages.net else "bords allégés (rapide)"), func() -> void: Etat.reglages.net = not Etat.reglages.net; Etat.garder_reglages(); vr.nettete()]
func _regle(n: String) -> void: Etat.reglages[n] = fposmod(Etat.reglages[n] + 0.2, 1.2) if Etat.reglages[n] < 0.99 else 0.0; Etat.reglages[n] = snappedf(Etat.reglages[n], 0.2); Sons.regler(); Etat.garder_reglages()
func plein() -> void: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
func quitter() -> void: get_tree().quit()
func _notification(q: int) -> void: # la croix de la fenetre, ou Alt+F4
	if q in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and joue: garder()   # la seconde : casque retire, ou retour a son menu
func commandes() -> void:
	var l: Array
	if vr: l = ["Stick gauche : marcher     Stick droit : tourner, changer d'empreinte", "Clic du stick gauche : courir     A : sauter     B : agir, toucher, parler", "Gâchette droite : peindre à l'endroit visé     Prise droite : lancer ou lâcher la liane", "Gâchette gauche : tout effacer     Prise gauche : se laisser emmener par la liane", "X : empreintes     Y : maquette ou dans la peau d'Ougo     Menu : pause"]
	elif manette: l = ["Stick gauche : marcher     Stick droit : tourner la caméra", "Clic du stick gauche : courir     A : sauter     X : agir, toucher, parler", "Y : peindre     LB et RB : changer d'empreinte     Croix haut : toutes", "RT : lancer ou lâcher la liane     LT : se laisser emmener     B : tout effacer", "Back : carte     Start : pause"]
	else: l = ["ZQSD ou flèches : marcher     Maj : courir     Souris : tourner la caméra", "Espace : sauter     E : agir, toucher, parler", "Clic gauche : peindre     Molette : changer d'empreinte     Tab : toutes", "Clic droit : lancer ou lâcher la liane     F : se laisser emmener     R : tout effacer", "M : carte     Échap : pause     La manette marche aussi"]
	var r: Array = []
	for s in l: r.append([s, func() -> void: pass])
	r.append(["Fait avec Godot Engine : godotengine.org/license", func() -> void: pass])
	r.append(["Retour", _retour]); hud.ouvrir_menu("Commandes", r); hud.sel = r.size() - 1
func _retour() -> void:
	if joue: pause()
	else: titre()
# ------------------------------------------------------------ pierres de voyage
const PIERRES := {"vallee_village": ["Village de la Vallée", "vallee", Vector3(-8.2, 0, 18.6), 1.2], "vallee_nord": ["Grotte des Premières Mains", "vallee", Vector3(14.4, 0, -57.8), 0.0],
	"marais_village": ["Roseaubourg", "marais", Vector3(20.0, 0, 14.6), 0.6], "marais_ouest": ["Bassins de l'ammonite", "marais", Vector3(-33.2, 0, 6.2), 0.0],
	"foret_village": ["Perchebourg", "foret", Vector3(-7.4, 0, 17.4), 0.4], "foret_mere": ["L'Arbre-Mère", "foret", Vector3(27.2, 0, -32.0), 0.6],
	"toundra_village": ["Moufleville", "toundra", Vector3(-7.4, 0, 17.4), 1.0], "toundra_nord": ["Le Grand Sommeil", "toundra", Vector3(7.6, 0, -48.6), 0.7],
	"volcan_village": ["Bouillotte-les-Bains", "volcan", Vector3(-9.0, 0, -16), 1.6], "volcan_sud": ["Le Panier", "volcan", Vector3(6.4, 0, 54.6), 0.0],
	"desert_village": ["Côtelette-les-Dunes", "desert", Vector3(-7.2, 0, 4.4), 1.6], "desert_est": ["La Tête de Grand-Père", "desert", Vector3(51.2, 0, 4.2), 1.6],
	"fa_village": ["Nid-sur-Nid", "falaises", Vector3(5.0, 0, 21.0), 1.6], "fa_sommet": ["Le Grand Perchoir", "falaises", Vector3(48.6, 0, -30.4), PI],
	"pg_village": ["Grondeville", "plateau", Vector3(0.4, 0, 35.6), 1.2], "pg_nord": ["La Gorge du Tonnerre", "plateau", Vector3(1.6, 0, -60.4), PI],
	"co_marge": ["La Marge", "coeur", Vector3(3.2, 0, 10.2), PI],
	"ar_village": ["Port-Coquille", "archipel", Vector3(-12.0, 0, -30), 1.6], "ar_porte": ["L'Île Blanche, au fond", "archipel", Vector3(3.6, -9, 23.4), PI]}
func pierres() -> Array: return PIERRES.keys().filter(func(k: String) -> bool: return Etat.fait("voyage_" + k))
func bloque_ici() -> bool: return monde.d.get("sombre", false) or pierres().is_empty()   # la ou aucune pierre de voyage n'aide
func entree() -> void:
	hud.ouvrir_menu("Retourner à l'entrée ? Ce que tu as trouvé ou ouvert le reste.", [["Oui, y retourner", func() -> void: fermer(); aller(monde.nom)], ["Rester ici", fermer]])
func voyager() -> void:
	get_tree().paused = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; var l: Array = []
	for k in pierres(): l.append([PIERRES[k][0], func() -> void: fermer(); aller(PIERRES[k][1], PIERRES[k][2], PIERRES[k][3])])
	l.append(["Rester ici", fermer]); hud.ouvrir_menu("Où veux-tu aller ?", l)
func evanoui() -> void:
	if occupe: return
	occupe = true; heros.bloque = true; var w := create_tween(); w.tween_property(hud, "voile", 1.0, 0.8); await w.finished
	var ou: Variant = heros.sur if monde.d.bord < 500.0 else null
	for r in monde.d.get("reprises", []): if Etat.fait(r[0]): ou = r[1]   # dans une grotte, on reprend pres de la derniere porte ouverte
	Etat.vie = Etat.vie_max; charger(monde.nom, ou); hud.toast("Ougo se réveille, un peu sonné."); w = create_tween(); w.tween_property(hud, "voile", 0.0, 0.8); occupe = false
func objectif() -> String: return monde.region.objectif(monde)

# ------------------------------------------------------------ commandes
const NOMS := {"agir": ["E", "X", "B"], "saut": ["Espace", "A", "A"], "peindre": ["Clic", "Y", "Gâchette"], "liane": ["Clic droit", "RT", "Prise droite"], "inverse": ["F", "LT", "Prise gauche"], "favori": ["Clic droit", "X", "Prise droite"], "changer": ["Molette", "LB et RB", "Stick droit"]}
func touche(n: String) -> String: return "[" + NOMS[n][2 if vr else (1 if manette else 0)] + "]"
func _touches() -> void:
	var c := {"haut": [KEY_W, KEY_UP], "bas": [KEY_S, KEY_DOWN], "gauche": [KEY_A, KEY_LEFT], "droite": [KEY_D, KEY_RIGHT], "saut": [KEY_SPACE], "agir": [KEY_E], "effacer": [KEY_R], "inverse": [KEY_F], "roue": [KEY_TAB], "carte": [KEY_M], "pause": [KEY_ESCAPE], "valider": [KEY_ENTER], "suivant": [KEY_C], "precedent": [KEY_X], "peindre": [], "liane": [], "courir": []}
	var j := {"saut": JOY_BUTTON_A, "agir": JOY_BUTTON_X, "peindre": JOY_BUTTON_Y, "effacer": JOY_BUTTON_B, "suivant": JOY_BUTTON_RIGHT_SHOULDER, "precedent": JOY_BUTTON_LEFT_SHOULDER, "roue": JOY_BUTTON_DPAD_UP, "carte": JOY_BUTTON_BACK, "pause": JOY_BUTTON_START, "courir": JOY_BUTTON_LEFT_STICK}
	var s := {"peindre": MOUSE_BUTTON_LEFT, "liane": MOUSE_BUTTON_RIGHT, "suivant": MOUSE_BUTTON_WHEEL_DOWN, "precedent": MOUSE_BUTTON_WHEEL_UP}
	var x := {"gauche": [JOY_AXIS_LEFT_X, -1.0], "droite": [JOY_AXIS_LEFT_X, 1.0], "haut": [JOY_AXIS_LEFT_Y, -1.0], "bas": [JOY_AXIS_LEFT_Y, 1.0], "liane": [JOY_AXIS_TRIGGER_RIGHT, 1.0], "inverse": [JOY_AXIS_TRIGGER_LEFT, 1.0]}
	for a in c:
		if InputMap.has_action(a): continue
		InputMap.add_action(a, 0.3)
		for k in c[a]: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
		if j.has(a): var e := InputEventJoypadButton.new(); e.button_index = j[a]; e.device = -1; InputMap.action_add_event(a, e)
		if s.has(a): var e := InputEventMouseButton.new(); e.button_index = s[a]; e.device = -1; InputMap.action_add_event(a, e)
		if x.has(a): var e := InputEventJoypadMotion.new(); e.axis = x[a][0]; e.axis_value = x[a][1]; e.device = -1; InputMap.action_add_event(a, e)
	for a in [["vue_gauche", JOY_AXIS_RIGHT_X, -1.0], ["vue_droite", JOY_AXIS_RIGHT_X, 1.0], ["vue_haut", JOY_AXIS_RIGHT_Y, -1.0], ["vue_bas", JOY_AXIS_RIGHT_Y, 1.0]]:
		if InputMap.has_action(a[0]): continue
		var e := InputEventJoypadMotion.new(); e.axis = a[1]; e.axis_value = a[2]; e.device = -1; InputMap.add_action(a[0], 0.0); InputMap.action_add_event(a[0], e)
func _input(ev: InputEvent) -> void:
	if vr or auto or occupe: return
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5): manette = true
	elif ev is InputEventKey or ev is InputEventMouseButton: manette = false
	if ev is InputEventMouseMotion:
		if hud.ecran == "" and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: lacet -= ev.relative.x * 0.0032 * Etat.reglages.souris; tangage = clampf(tangage - ev.relative.y * 0.0026 * Etat.reglages.souris, -1.35, 0.1)
		elif hud.ecran != "": hud.survol(ev.position)
		return
	if hud.ecran != "":
		if ev is InputEventMouseButton:
			if ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and (hud.survol(ev.position) or hud.ecran in ["carte", "fin"]): hud.valider()
			elif ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT and hud.survol(ev.position): hud.favori()
			return
		if ev is InputEventJoypadButton and ev.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
			if ev.pressed: hud.nav(int(ev.button_index == JOY_BUTTON_DPAD_RIGHT) - int(ev.button_index == JOY_BUTTON_DPAD_LEFT), int(ev.button_index == JOY_BUTTON_DPAD_DOWN) - int(ev.button_index == JOY_BUTTON_DPAD_UP))
			return
		var dx := int(ev.is_action_pressed("droite")) - int(ev.is_action_pressed("gauche")); var dy := int(ev.is_action_pressed("bas")) - int(ev.is_action_pressed("haut"))
		if ev is InputEventJoypadMotion: # un pas par inclinaison
			if t < stick_nav: return
			if dx != 0 or dy != 0: stick_nav = t + 0.22
		if dx != 0 or dy != 0: hud.nav(dx, dy)
		elif ev.is_action_pressed("valider") or ev.is_action_pressed("saut"): hud.valider()
		elif ev.is_action_pressed("agir") and hud.ecran == "roue": hud.favori()
		elif ev.is_action_pressed("pause") or ev.is_action_pressed("roue") or ev.is_action_pressed("carte") or (ev is InputEventJoypadButton and ev.is_action_pressed("effacer")):
			if joue: fermer()
		return
	if not joue: return
	if not hud.lignes.is_empty():
		for a in ["saut", "agir", "valider", "peindre"]: if ev.is_action_pressed(a): hud.suite(); return
	for a in ["saut", "agir", "peindre", "effacer", "liane", "inverse"]: if ev.is_action_pressed(a): heros.e.coup(a)
	if ev.is_action_pressed("courir"): heros.basculer()
	commun(ev.is_action_pressed("suivant"), ev.is_action_pressed("precedent"), ev.is_action_pressed("roue"), ev.is_action_pressed("carte"), ev.is_action_pressed("pause"))
func commun(suiv: bool, prec: bool, roue: bool, carte: bool, pau: bool) -> void:
	if suiv: Etat.tourner(1)
	if prec: Etat.tourner(-1)
	if roue and not Etat.connus.is_empty(): get_tree().paused = true; hud.ouvrir_roue(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif carte: get_tree().paused = true; hud.ecran = "carte"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif pau: pause()

func _process(dt: float) -> void:
	t += dt; secousse = maxf(0.0, secousse - dt)
	if joue and not get_tree().paused: Etat.joue += dt
	if heros: var o := heros.global_position; RenderingServer.global_shader_parameter_set("ougo", Vector4(o.x, o.y + 0.9, o.z, 1.5 if joue and not premiere_personne else 0.0))   # un trou s'ouvre dans l'arbre qui cache Ougo
	if vr == null: _camera(dt)
	if vr or auto or not joue: return
	var d := Input.get_vector("gauche", "droite", "haut", "bas"); d = d.rotated(-lacet); heros.e.dir = d; heros.e.tenir_saut = Input.is_action_pressed("saut"); heros.e.tenir_course = Input.is_physical_key_pressed(KEY_SHIFT)
	var r := Input.get_vector("vue_gauche", "vue_droite", "vue_haut", "vue_bas", 0.18)   # le stick droit de n'importe quelle manette
	if r != Vector2.ZERO and hud.ecran == "": lacet -= r.x * dt * 2.8; tangage = clampf(tangage - r.y * dt * 1.8, -1.35, 0.1)
func _camera(dt: float) -> void:
	if heros == null: return
	var titre_ := hud.ecran == "titre" or (not joue and not auto)
	if titre_: lacet = 0.14 + sin(t * 0.25) * 0.07; tangage = -0.16; recul = 6.4
	elif not auto: recul = 9.0
	hausse = move_toward(hausse, 1.0 if (monde.boss is Cerf and monde.boss.etat == "perche") or (monde.boss is Ronron and monde.boss.coups == 2) else 0.0, dt * 1.6)   # le Cerf et le chat perches doivent rester dans la vue
	var lib := get_tree().get_first_node_in_group("libellules") as Node3D; var pres := 0.0   # la grande libellule vole au-dessus de l'ecran : la camera recule et se releve pour la montrer
	if lib and not titre_ and not heros.inverse: var e := lib.global_position - heros.global_position; if e.y > 1.0 and e.y < 9.0 and Vector2(e.x, e.z).length() < 12.0: pres = 1.0
	leve = move_toward(leve, pres, dt * 0.9); var ls := smoothstep(0.0, 1.0, leve); var penche := lerpf(tangage, maxf(tangage, -0.3), ls)
	var vp := monde.vers_piste() if not titre_ else INF; suit = move_toward(suit, 1.0 if vp < INF else 0.0, dt * 1.2)
	if vp < INF: lacet = lerp_angle(lacet, vp, 1.0 - exp(-3.2 * dt))
	if vp < INF: raide = lerpf(raide, (get_tree().get_first_node_in_group("glisse") as MecaGlisse).raideur_ici(), 1.0 - exp(-4.0 * dt)); cam.fov = lerpf(cam.fov, CHAMP + clampf(heros.monture.vit - 15.0, 0.0, 12.0) * 1.3, 1.0 - exp(-3.0 * dt))   # plus c'est raide, plus la vue plonge ; plus il va vite, plus elle s'ouvre
	elif suit > 0.0: cam.fov = lerpf(CHAMP, cam.fov, suit)
	penche = lerpf(penche, -0.36 - 0.8 * maxf(0.0, raide), smoothstep(0.0, 1.0, suit))
	var but := heros.global_position + Vector3.UP * 1.1; pivot = Vector3(lerpf(pivot.x, but.x, 1 - exp(-14 * dt)), lerpf(pivot.y, but.y, 1 - exp(-6 * dt)), lerpf(pivot.z, but.z, 1 - exp(-14 * dt)))
	var dir := Vector3(sin(lacet) * cos(penche), -sin(penche), cos(lacet) * cos(penche)); var loin := recul + 4.0 * maxf(hausse, ls); var l := loin
	# ni dans la falaise, ni derriere elle : on se rapproche
	for i in range(1, 19):
		var q := pivot + dir * (loin * i / 18.0)
		if monde.mur(q.x, q.z) > q.y - 0.35 or (monde.boss is Ronron and q.distance_to(monde.boss.global_position + Vector3.UP * 1.8) < 2.7 and not (monde.boss.global_position + Vector3.UP * 1.8).distance_to(pivot) < 2.0): l = maxf(loin * (i - 1) / 18.0, 0.3); break
	if monde.barre(heros.global_position, pivot + dir * l): for i in 20: l = maxf(l - loin / 20.0, 0.3); if not monde.barre(heros.global_position, pivot + dir * l): break
	recul_vu = lerpf(recul_vu, l, 1 - exp(-(18.0 if l < recul_vu else 3.0) * dt)); var serre := 0.0 if titre_ else clampf((4.6 - recul_vu) / 3.0, 0.0, 1.0)   # dos au mur : la camera passe au-dessus de sa tete et regarde plus loin devant
	if heros.sous: var yv := pivot.y + dir.y * recul_vu; if yv > monde.eau - 0.5: recul_vu = clampf((monde.eau - 0.5 - pivot.y) / maxf(dir.y, 0.05), 2.6, recul_vu); dir.y = minf(dir.y, (monde.eau - 0.5 - pivot.y) / recul_vu)   # la vue reste sous la surface
	cam.global_position = pivot + dir * recul_vu + Vector3.UP * (0.95 * serre + 0.5 * clampf((1.6 - recul_vu) / 1.3, 0.0, 1.0)) + Vector3(sin(t * 61), cos(t * 53), 0) * secousse * 0.25
	cam.look_at(pivot + Vector3.UP * (0.3 + 1.8 * maxf(hausse, ls)) - Vector3(dir.x, 0, dir.z) * 2.0 * serre * clampf((recul_vu - 0.2) / 2.0, 0.25, 1.0))
	cam.h_offset = lerpf(cam.h_offset, -2.1 if titre_ else 0.0, 1.0 if titre_ else dt * 4.0)
