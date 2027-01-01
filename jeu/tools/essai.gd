extends Node
# Joue au vrai jeu et resout les enigmes avec les commandes du joueur : -- 1 2 3 ... (numeros des essais)
var j: Jeu; var h: Heros; var rates := 0; var total := 0; var hz := 90.0; var reste_tic := 0.0
func _ready() -> void:
	if OS.has_environment("HZ"): hz = float(OS.get_environment("HZ")); Engine.physics_ticks_per_second = int(hz)
	Etat.fichier = "user://essai_%d.json" % OS.get_process_id(); j = load("res://jeu.tscn").instantiate(); add_child(j); await get_tree().physics_frame
	if OS.has_environment("TRACE"): var v := [0]; Etat.change.connect(func() -> void: if Etat.vie < v[0]: print("      aie : vie ", Etat.vie, " en ", j.heros.global_position); v[0] = Etat.vie)
	for a in OS.get_cmdline_user_args(): print("-- essai ", a); await call("e" + a)
	print("== %d sur %d %s" % [total - rates, total, "TOUT BON" if rates == 0 else "ECHECS"]); Etat.oublier(); get_tree().quit(0 if rates == 0 else 1)
func verif(q: String, ok: bool) -> void:
	total += 1; if not ok: rates += 1
	print("   ", "ok    " if ok else "ECHEC ", q, "" if ok else "   ougo en %s, copies %d" % [h.global_position, h.copies.size()])
func partie(reg: String, p: Vector3, connus: Array, faits := []) -> void:
	Etat.neuf(); for f in faits: Etat.faire(f)
	for c in connus: Etat.apprendre(c)
	j.charger(reg, p); j.hud.ecran = ""; j.hud.lignes = []; j.joue = true; h = j.heros; h.bloque = false; h.corps.rotation.y = PI; await tic(20)
func tic(n: int) -> void: # n quatre-vingt-dixiemes de seconde ; HZ=72 ou 120 essaie la cadence d'un autre casque
	reste_tic += n * hz / 90.0
	while reste_tic >= 1.0: reste_tic -= 1.0; await get_tree().physics_frame
func choisir(id: String) -> void: Etat.choisi = Etat.connus.find(id)
func coup(n: String, att := 6) -> void: h.e.coup(n); await tic(att)
func aller(x: float, z: float, tol := 0.35, max_s := 12.0) -> bool:
	var t := 0.0
	while t < max_s:
		var d := Vector2(x - h.global_position.x, z - h.global_position.z)
		if d.length() < tol: h.e.dir = Vector2.ZERO; await tic(6); return true
		h.e.dir = d.normalized() * clampf(d.length() * 1.2, 0.35, 1.0); await tic(1); t += 1.0 / 90
	h.e.dir = Vector2.ZERO; return false
func tourner(x: float, z: float) -> void: h.corps.rotation.y = atan2(x - h.global_position.x, z - h.global_position.z); await tic(3)
func sauter_vers(x: float, z: float) -> void: h.e.tenir_saut = true; h.e.dir = Vector2(x - h.global_position.x, z - h.global_position.z).normalized(); h.e.coup("saut"); await tic(3); await attendre(func() -> bool: return h.au_sol, 3.0); h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; await tic(4)
func attendre(f: Callable, s: float) -> bool:
	for i in int(s * 90):
		if f.call(): return true
		await tic(1)
	return false
func traverser(x: float, fin: float) -> int: # vers le nord : rondin sur l'eau, marche, saut sur la rive
	var n := 0
	for i in 40:
		if not is_instance_valid(h): h = j.heros; verif("Ougo ne se noie pas", false); break
		if OS.has_environment("TRACE"): print("   . ", h.global_position, " vie ", Etat.vie, " pose ", h.pose_pos, " sol ", j.monde.hauteur(h.global_position.x, h.global_position.z), " copies ", h.copies.map(func(c): return c.global_position), " mur ", h.is_on_wall(), " sol ", h.au_sol)
		if h.global_position.z < fin: break
		var z := h.global_position.z; await tourner(x, z - 20)
		if j.monde.hauteur(x, z - 0.7) > j.monde.eau + 0.2 and j.monde.hauteur(x, z) > j.monde.eau: await aller(x, z - 0.5, 0.2, 1.0)
		elif j.monde.hauteur(x, z - 2.4) < j.monde.eau - 0.3: n += 1; await coup("peindre", 25); await aller(x, z - 2.6, 0.3, 2.0)
		else: await sauter_vers(x, z - 5)
	return n
func meca(id: String) -> Node:
	for x in j.monde.get_children(): if x is Mecanisme and x.id == id and x.g != "source": return x
	return null

func e1() -> void: # memoriser le bloc, sortir du nid
	await partie("vallee", Vector3(0, 0, 63), []); await aller(1.9, 61.9); await tourner(2.8, 60.2); verif("bloc propose", h.proche != null); await coup("agir", 10); verif("bloc memorise", Etat.connus == ["bloc"])
	await aller(-1.5, 58.4); await tourner(-1.5, 50); var y0 := h.global_position.y; h.e.dir = Vector2(0, -1); h.e.tenir_saut = true
	for i in 3: h.e.coup("saut"); await tic(70)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("impossible de sortir sans bloc", h.global_position.y < y0 + 1.0); await aller(-1.5, 58.4); await tourner(-1.5, 50)
	await coup("peindre", 30); verif("bloc peint, 1 pot utilise", h.copies.size() == 1 and h.cout_total() == 1)
	var b: Node3D = h.copies[0]; await sauter_vers(b.global_position.x, b.global_position.z); await aller(b.global_position.x, b.global_position.z, 0.3, 2.0); verif("Ougo sur le bloc", h.global_position.y > y0 + 1.0)
	await sauter_vers(-1.5, 50); await aller(-1.5, 52, 0.5, 3.0); verif("sorti du nid", h.global_position.y > 1.6 and h.global_position.z < 55.5)
	await coup("effacer", 30); verif("empreintes effacees", h.copies.is_empty() and h.cout_total() == 0)
	await aller(2, 46); await aller(2, 34); verif("descendu par la rampe", h.global_position.y < 0.8 and h.global_position.z < 36)
func e2() -> void: # traverser la riviere avec des rondins
	await partie("vallee", Vector3(-2, 0, -2), ["rondin"]); await aller(-2, -4.0); await tourner(-2, -20); var n := await traverser(-2, -14.0)
	verif("riviere traversee en %d rondins, sans tomber" % n, h.global_position.z < -12.5 and Etat.vie == Etat.vie_max and h.global_position.y > -0.5)
	await partie("vallee", Vector3(-2, 0, -2), []); h.e.dir = Vector2(0, -1); await tic(200); h.e.dir = Vector2.ZERO; verif("sans rondin, l'eau ramene a la rive", Etat.vie < Etat.vie_max and h.global_position.z > -7)
	await partie("vallee", Vector3(-4.4, 0, 18), []); await tourner(-4.4, 15.4); await aller(-4.4, 17.2); await coup("agir"); verif("tambour memorise", Etat.connus.has("tambour"))
func e3() -> void: # deux dalles
	await partie("vallee", Vector3(37, 0, 23.6), ["bloc"]); await tourner(37, 26); await aller(37, 24.5); await tourner(37, 26); await coup("peindre", 40); verif("dalle 1 enfoncee par le bloc", j.monde.est_actif("d1")); verif("porte encore fermee", not Etat.fait("p1"))
	await aller(35, 28); await aller(37, 34); await tic(20); verif("porte ouverte", Etat.fait("p1")); await tic(90); await aller(40, 30); await aller(55.4, 30); await coup("agir", 20); verif("Main rouge trouvee", Etat.fait("main_rouge"))
func e4() -> void: # ronces
	await partie("vallee", Vector3(41, 0, 10), ["feu"]); await tourner(50, 10); h.e.dir = Vector2(1, 0); await tic(150); h.e.dir = Vector2.ZERO; verif("ronces infranchissables", h.global_position.x < 46.4); await aller(43.5, 10); await tourner(50, 10); await coup("peindre", 200); verif("ronces brulees", Etat.fait("r1")); await coup("effacer", 30)
	await aller(55.7, 10); if OS.has_environment("TRACE"): print("      proche ", h.proche, " ", h.global_position, " lignes ", j.hud.lignes, " bloque ", h.bloque)
	await coup("agir", 20); verif("quatrieme pot d'ocre", Etat.ocre_max == 4)
func e5() -> void: # boulet et liane
	await partie("vallee", Vector3(-40, 0, 32), []); await tourner(-46, 32); h.e.dir = Vector2(-1, 0); await tic(120); h.e.dir = Vector2.ZERO; verif("boulet infranchissable", h.global_position.x > -44.6); await aller(-41.5, 32); await tourner(-46, 32); await coup("liane"); verif("liane accrochee", h.lie != null)
	await aller(-35, 32); await aller(-34, 36); await coup("liane"); await aller(-37, 30.2); await aller(-44, 32); await aller(-55.4, 32); await coup("agir", 20); verif("cinquieme flamme de vie", Etat.vie_max == 5)
func e6() -> void: # mur fissure
	await partie("vallee", Vector3(-40, 0, 13), ["mammouton"]); await tourner(-46, 13); await coup("peindre", 200); verif("mur brise par le Mammouton", Etat.fait("f1")); await coup("effacer", 40); await aller(-55.4, 13); await coup("agir", 20); verif("Main bleue trouvee", Etat.fait("main_bleue"))
func e7() -> void: # tambour, pteroplume, ile
	await partie("vallee", Vector3(-30, 0, -27), ["tambour"]); await aller(-31.5, -27.5); await tourner(-40, -31); await coup("peindre", 30); var b: Node3D = h.copies[0]; h.e.tenir_saut = true; h.e.dir = Vector2(b.global_position.x - h.global_position.x, b.global_position.z - h.global_position.z).normalized(); h.e.coup("saut"); await tic(45); h.e.dir = Vector2(-1, -0.45).normalized(); await tic(150); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(30); verif("haut plateau atteint en rebondissant (%.1f m)" % h.global_position.y, h.global_position.y > 3.4)
	await aller(-50, -37); await aller(-51, -41); await aller(-42, -39.6); await aller(-39.5, -38.8); verif("en haut de l'aiguille", h.global_position.y > 7.4); await coup("agir", 10); verif("Pteroplume memorise", Etat.connus.has("ptero")); choisir("ptero"); await coup("peindre", 10); verif("Pteroplume en main", h.plane != null)
	await aller(-34.4, -40.2); h.e.dir = Vector2(-13 - h.global_position.x, -50 - h.global_position.z).normalized(); h.e.tenir_saut = true; h.e.coup("saut"); await tic(20)
	var ok := await attendre(func() -> bool: h.e.dir = (Vector2(-13, -50) - Vector2(h.global_position.x, h.global_position.z)).limit_length(1.0); return h.au_sol and h.global_position.distance_to(Vector3(-13, 4.6, -50)) < 3.5, 6.0); h.e.dir = Vector2.ZERO; verif("ile atteinte en planant", ok); await aller(-12.2, -48.9, 0.4, 3.0); await coup("agir", 20); verif("Main jaune trouvee", Etat.fait("main_jaune"))
func e8() -> void: # Griffouilles
	await partie("vallee", Vector3(29, 0, -27), ["raptounet"]); await tourner(38, -30); await coup("peindre", 10); verif("Raptounet peint", h.copies.size() == 1); var t := 0
	while not Etat.fait("camp") and t < 5:
		t += 1; await attendre(func() -> bool: return Etat.fait("camp") or h.copies.is_empty(), 12.0)
		if h.copies.is_empty(): await coup("peindre", 10)
		elif not Etat.fait("camp"): await aller(33, -29, 0.5, 4)
	verif("camp des Griffouilles vaincu (vie %d)" % Etat.vie, Etat.fait("camp")); await aller(40.5, -31); await tic(5); await coup("agir", 10); verif("Mammouton memorise, Boulette sauvee", Etat.connus.has("mammouton") and Etat.fait("boulette"))
func e9() -> void: # libellule
	await partie("vallee", Vector3(45.5, 0, -47), []); var ok := await attendre(func() -> bool: return h.cible_liane != null and h.cible_liane.g == "libellule" and h.cible_liane.reste > 1.5, 30.0); verif("libellule a portee", ok); await coup("liane", 6); await coup("inverse", 6); verif("liane inversee", h.inverse)
	ok = await attendre(func() -> bool: return h.global_position.distance_to(Vector3(60, 9.5, -55)) < 3.2, 20.0); await coup("liane", 60); verif("depose sur la colonne (%.1f m)" % h.global_position.y, h.global_position.y > 8.0); await aller(60.6, -56.4, 0.4, 4); await coup("agir", 20); verif("pot d'ocre de la colonne", Etat.ocre_max == 4)
func e10() -> void: # quatre vasques
	await partie("vallee", Vector3(26, 0, -45), ["feu"])
	for v in [[21.4, -46.2, 22.5, -48.5], [30.6, -46.2, 29.5, -48.5], [30.6, -53.2, 29.5, -55.5], [21.4, -53.2, 22.5, -55.5]]: await aller(v[0], v[1]); await tourner(v[2], v[3]); await coup("peindre", 12)
	verif("les quatre vasques brulent", Etat.fait("cercle")); await tic(40); await aller(26, -49.8); await aller(26, -50.5, 0.4, 3); await coup("agir", 20); verif("flamme de vie du cercle", Etat.vie_max == 5)
func e11() -> void: # porte de la grotte, yeux, lac
	await partie("vallee", Vector3(10, 0, -66), ["bloc", "rondin"], ["main_rouge", "main_jaune"]); await aller(10, -70); await coup("agir", 10); verif("deux mains ne suffisent pas", j.monde.nom == "vallee" and not j.hud.lignes.is_empty()); while not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
	Etat.faire("main_bleue"); await tic(200); await coup("agir", 120); verif("entree dans la grotte", j.monde.nom == "grotte"); h = j.heros; await tic(60)
	await aller(-2.2, 45); await tourner(-3.5, 44); await coup("agir", 10); verif("Champilampe memorise", Etat.connus.has("champilampe")); choisir("champilampe"); await aller(0, 40); await aller(0, 30); verif("il fait noir (%.2f)" % j.monde.noir, j.monde.noir > 0.6); await aller(-4, 24.5); await tourner(-6.4, 23); await coup("peindre", 20); await aller(3.6, 21.6); await tourner(6, 20.5); await coup("peindre", 60); verif("les deux yeux s'ouvrent", Etat.fait("pg1"))
	await coup("effacer", 60); await aller(0, 14.6); await aller(0, 3.2); choisir("rondin"); await traverser(0, -9.4)
	verif("lac souterrain traverse", h.global_position.z < -8.5 and h.global_position.y > -0.5)
func e12() -> void: # dalle a peser, porte qui se referme
	await partie("grotte", Vector3(3, 0, -10), ["bloc"], ["campg"]); await aller(3.8, -10.4); await tourner(5.4, -10.4); await coup("peindre", 50); verif("dalle pesee, porte ouverte", meca("pg2").actif); await aller(0.2, -12.5); await aller(0, -22); verif("porte franchie", h.global_position.z < -20)
	await coup("effacer", 60); verif("la porte se referme sans le bloc", not meca("pg2").actif)
func e13() -> void: # l'Auroch Blanc
	await partie("grotte", Vector3(0, 0, -36), ["bloc"]); Etat.vie_max = 12; Etat.vie = 12; var b: Boss = j.monde.boss; await tic(30); verif("l'Auroch se reveille", b.etat != "dort"); var tours := 0
	while b.coups < 3 and tours < 12:
		tours += 1; if not await attendre(func() -> bool: return b.etat == "vise", 8.0): break
		await tourner(b.global_position.x, b.global_position.z); if b.global_position.distance_to(h.global_position) > 4.0: await coup("peindre", 4)
		await attendre(func() -> bool: return b.etat in ["sonne", "repos"], 6.0)
		if b.etat == "sonne": await aller(b.global_position.x + 1.9, b.global_position.z + 1.0, 0.8, 4.0); await coup("agir", 10); print("      couleurs rendues : ", b.coups, " vie ", Etat.vie)
		if b.coups < 3: await coup("effacer", 2); await aller(0, -36, 1.0, 3.0)
	verif("l'Auroch a retrouve ses couleurs en %d charges" % tours, Etat.fait("auroch")); await attendre(func() -> bool: return not j.hud.lignes.is_empty(), 8.0); while not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
	await tic(150); verif("retour dans la vallee", j.monde.nom == "vallee"); await tic(500); verif("le Blanc a recule", j.monde.blanc_r[0] <= 0.0)
func e14() -> void: # sauvegarde, dialogues, menus, empilage, evanouissement
	await partie("vallee", Vector3(1.6, 0, 20.4), ["bloc", "rondin"]); await tourner(2.6, 18.6); await coup("agir"); verif("Meme Silex parle", j.hud.qui == "Mémé Silex" and h.bloque); while not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
	verif("on peut repartir", not h.bloque); Etat.ambres = 9; await coup("agir"); verif("troc contre 8 ambres", Etat.ocre_max == 4 and Etat.ambres == 1); while not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
	h.sur = h.global_position; j.auto = false; j.garder(); j.auto = true; var p := h.global_position; Etat.neuf(); verif("partie relue", Etat.charger() and Etat.connus.size() == 2 and Etat.ocre_max == 4 and Etat.fait("troc") and Etat.pos.distance_to(p) < 0.5)
	j.pause(); await tic(3); verif("pause", get_tree().paused); j.hud.sel = 0; await get_tree().process_frame; await get_tree().process_frame; j.hud.valider(); verif("reprise", not get_tree().paused); j.commandes(); verif("page des commandes", j.hud.menu.l.size() > 4); j.hud.valider(); j.fermer()
	await partie("vallee", Vector3(0, 0, 21), ["bloc"]); await tourner(0, 30); await coup("peindre", 30); await coup("peindre", 40); verif("deux blocs empiles", h.copies.size() == 2 and h.copies[1].global_position.y > h.copies[0].global_position.y + 1.0); await tourner(0, 5); for i in 3: await coup("peindre", 25); await tourner(sin(i) * 9, 9)
	verif("jamais plus de %d pots" % Etat.ocre_max, h.cout_total() <= Etat.ocre_max); h.blesser(99); await tic(200); h = j.heros; verif("Ougo se reveille", Etat.vie == Etat.vie_max and not h.bloque)
func e15() -> void: # tout le decor est atteignable et pose au bon endroit
	for n in ["vallee", "grotte", "marais", "ventre", "foret", "arbre", "toundra", "glacier", "volcan", "panier"]:
		await partie(n, Monde.donnees(n).depart, []); var mal := []
		for x in j.monde.get_children():
			if x is Mecanisme and x.g in ["oeuf", "source", "pnj", "dalle", "brasero", "oeil", "panneau", "ammonite", "lampe", "rainette", "chorale", "fleur", "moussu", "totems", "course", "voyage", "terreau", "cristal", "patte", "chaton", "couvercle", "pimentier"] and not (x.g == "source" and x.id == "tortue"): if j.monde.cuit.pente(x.position.x, x.position.z) > 0.6: mal.append([x.g, x.id, x.position, snappedf(j.monde.cuit.pente(x.position.x, x.position.z), 0.1)])
		verif("%s : objets poses a plat %s" % [n, mal], mal.is_empty())
func bondir(x: float, z: float) -> void: # saut dose, pour retomber pile sur la cible
	h.e.tenir_saut = true; h.e.coup("saut"); await tic(3)
	await attendre(func() -> bool: h.e.dir = (Vector2(x - h.global_position.x, z - h.global_position.z) * 1.5).limit_length(1.0); return h.au_sol or h.lance != Vector3.ZERO, 3.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false
func filer(x: float, z: float, fin: Callable, s := 20.0) -> bool: # peint un nenuphar vers (x, z), monte dessus et se laisse porter
	choisir("filant"); await tourner(x, z); var a := h.devant(); await tic(6); if not h.pose_ok: h.e.dir = Vector2(a.x, a.z) * 0.4; await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO; await tic(6); await tourner(x, z)
	await coup("peindre", 12); if h.copies.is_empty(): return false
	var f: Objet = h.copies.back(); if f.id != "filant": return false
	if OS.has_environment("TRACE"): print("      feuille ", f.global_position, " cap ", f.avant(), " ougo ", h.global_position)
	await bondir(f.global_position.x, f.global_position.z); if OS.has_environment("TRACE"): await tic(50); print("      monte : ougo ", h.global_position, " feuille ", f.global_position, " vit ", f.vit, " attente ", f.attente, " sol ", h.au_sol, " libre ", f._eau_libre(f.avant(), 1.35))
	var ok := await attendre(fin, s); return ok
func ressort(x: float, z: float) -> void: # peint une grenouille vers (x, z), recule, saute dessus
	choisir("grenouille"); await tourner(x, z); await tic(6); await coup("peindre", 25); var g: Objet = h.copies.back(); await bondir(g.global_position.x, g.global_position.z); await attendre(func() -> bool: return h.lance != Vector3.ZERO, 1.0); await attendre(func() -> bool: return h.au_sol, 3.0); await tic(5)
func pres(x: float, z: float, r: float) -> bool: return Vector2(h.global_position.x - x, h.global_position.z - z).length() < r
func lire() -> void: while not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
func e16() -> void: # le marais : porte, nenuphar filant, village
	await partie("vallee", Vector3(-66, 0, -21), ["bloc"]); await aller(-68.6, -21, 0.3, 4.0); await coup("agir", 20); verif("porte de l'ouest fermee avant l'Auroch", j.monde.nom == "vallee"); await lire()
	await partie("vallee", Vector3(-58, 0, -19), ["bloc"], ["auroch"]); await aller(-68.6, -21, 0.4, 6.0); await coup("agir", 160); h = j.heros; verif("entree dans le marais", j.monde.nom == "marais" and Etat.fait("vu_marais")); await tic(40)
	await aller(49, 7.5); await aller(48.0, 6.2, 0.4, 3.0); await tourner(46.6, 5.2); await coup("agir", 10); verif("nenuphar filant memorise", Etat.connus.has("filant")); await aller(48.4, 8, 0.4, 3.0)
	var ok := await filer(20, 8, func() -> bool: return h.global_position.x < 39.6 or (not h.copies.is_empty() and h.copies[0].vit == 0.0 and h.global_position.x < 40.0)); verif("riviere traversee sur le nenuphar (vie %d sur %d)" % [Etat.vie, Etat.vie_max], ok and Etat.vie == Etat.vie_max); await tic(60); await sauter_vers(22, 8); await aller(30, 8.6, 0.5, 5.0); verif("arrive a Roseaubourg", h.global_position.y > -0.3 and pres(30, 8.6, 1.0))
	await aller(24.6, 9.6, 0.4, 5.0); await tourner(23.8, 11); await coup("agir", 10); verif("Tata Goutte parle", j.hud.qui == "Tata Goutte"); await lire(); verif("elle a ete vue", Etat.fait("vu_goutte"))
	await aller(30.4, 8.6, 0.4, 5.0); await tourner(31.4, 9.6); Etat.ambres = 12; await coup("agir", 10); verif("Papi Roselin echange une flamme", Etat.vie_max == 5 and Etat.ambres == 2); await lire()
	await partie("marais", Vector3(66, 0, 8), ["filant"]); await aller(69.4, 8, 0.4, 4.0); await coup("agir", 160); h = j.heros; verif("retour dans la vallee, pres de la porte", j.monde.nom == "vallee" and pres(-66.5, -21, 2.5) and h.global_position.y > -0.3)
func e17() -> void: # nord : luciole, dormeurs, Grimouches, Grand Champilampe
	await partie("marais", Vector3(24, 0, -29.5), ["bloc"]); await aller(25, -31, 0.4, 3.0); await tourner(25.5, -32.5); await coup("agir", 10); verif("luciole memorisee", Etat.connus.has("luciole")); await aller(20.8, -34.4, 0.4, 4.0)
	var d: Array = j.monde.get_children().filter(func(x): return x is Mecanisme and x.g == "dormeur"); verif("sans lumiere, les dormeurs sont fermes", d.all(func(x): return x.coll.collision_layer == 0)); choisir("luciole"); await coup("peindre", 60); verif("la luciole suit Ougo", h.copies.size() == 1 and h.copies[0].global_position.distance_to(h.global_position) < 3.0)
	await coup("peindre", 20); verif("une seule luciole", h.copies.size() == 1)
	for p in [[18.6, -36.6], [15.4, -39.0], [12.0, -41.2], [9.6, -44.2], [7.6, -47.6], [5.8, -51.0], [4.6, -53.4]]: await bondir(p[0], p[1]); await aller(p[0], p[1], 0.3, 2.0); verif("dormeur %s (h %.1f)" % [p, h.global_position.y], pres(p[0], p[1], 1.0) and h.global_position.y > -0.1); if rates > 1: return
	await sauter_vers(3.6, -57); await aller(3.4, -59.8, 0.5, 4.0); verif("sur l'ile de la lampe", h.global_position.y > 2.0); await tourner(2.6, -62.5); await coup("agir", 60); verif("Grand Champilampe du nord reveille", Etat.fait("lampe_n")); await lire(); verif("Grimouches chassees par la lumiere (%s, vie %d)" % [Etat.fait("grim_n"), Etat.vie], Etat.vie >= 2)
	await tic(400); verif("le Blanc du nord a recule", j.monde.blanc_r[0] <= 0.0)
func e18() -> void: # ouest : maree, dalle au fond, quai
	await partie("marais", Vector3(-37, 0, 6), ["bloc", "filant"]); await aller(-37.5, 3.9, 0.4, 3.0); await tourner(-37.5, 2.2); await coup("agir", 30); verif("la maree descend", j.monde.basse); await tic(260); verif("eau basse (%.2f)" % j.monde.eau, absf(j.monde.eau + 2.0) < 0.05)
	await aller(-41, -3, 0.5, 5.0); await aller(-42.3, -9, 0.5, 4.0); verif("Ougo marche au fond", h.global_position.y < -0.9); await aller(-40.95, -13.5, 0.2, 4.0); await tourner(-40.5, -15); choisir("bloc"); await coup("peindre", 50); verif("dalle du fond enfoncee", j.monde.est_actif("dalle_fond")); verif("porte du quai ouverte", Etat.fait("porte_quai"))
	await aller(-42.3, -9, 0.5, 4.0); await aller(-41, -2.4, 0.5, 4.0); await aller(-38.6, 1.2, 0.3, 5.0); await tourner(-37.5, 2.2); await coup("agir", 300); verif("eau haute", absf(j.monde.eau + 0.45) < 0.05 and Etat.vie == Etat.vie_max); await coup("effacer", 20); await aller(-41.2, -3.5, 0.4, 5.0)
	var ok := await filer(-53.6, -16, func() -> bool: return pres(-53.6, -16, 2.8)); verif("arrive au quai sur le nenuphar", ok); await tic(40); await sauter_vers(-56, -16); await aller(-57, -16, 0.5, 3.0); await aller(-63.8, -16, 0.5, 5.0); verif("porte franchie", h.global_position.x < -62); await tourner(-67, -16); await coup("agir", 60); verif("Grand Champilampe de l'ouest reveille", Etat.fait("lampe_o"))
func e19() -> void: # sud : grenouilles
	await partie("marais", Vector3(-1, 0, 36), ["bloc"]); await aller(-3.0, 35.6, 0.4, 3.0); await tourner(-4.4, 34.6); await coup("agir", 10); verif("grenouille memorisee", Etat.connus.has("grenouille")); await aller(-6.4, 38.4, 0.4, 3.0); await ressort(-17.5, 42); verif("bond jusqu'a la premiere butte", h.global_position.y > 1.9 and pres(-17.5, 42, 5.0)); await coup("effacer", 10)
	await aller(-19.0, 42.6, 0.4, 3.0); await ressort(-31, 47.5); verif("bond jusqu'a la deuxieme butte", h.global_position.y > 1.9 and pres(-31, 47.5, 5.6)); await coup("effacer", 10); await aller(-31, 50.4, 0.4, 4.0)
	await tourner(-31, 61.4); choisir("grenouille"); await coup("peindre", 25); choisir("bloc"); await tourner(-31, 61.4); await coup("peindre", 200); verif("la pierre est lancee sur la dalle", j.monde.est_actif("dalle_pilier")); verif("porte du sud ouverte", meca("porte_sud").actif)
	await aller(-32.6, 47.7, 0.3, 4.0); await ressort(-45.5, 49); verif("bond jusqu'a la corniche", h.global_position.y > 1.9 and pres(-45.5, 49, 3.8)); verif("la pierre pese toujours", meca("porte_sud").actif); await aller(-48, 49.1, 0.5, 3.0); await aller(-59.4, 49.9, 0.4, 6.0); await tourner(-61.5, 50); await coup("agir", 60); verif("Grand Champilampe du sud reveille", Etat.fait("lampe_s"))
func e20() -> void: # la chorale
	await partie("marais", Vector3(-44, 0, -52), ["bloc"]); var c: Mecanisme = meca("chorale"); verif("quatre chanteuses", c.choeur.size() == 4)
	var chanter := func(i: int) -> void: var q: Vector3 = c.choeur[i].global_position; var v: Vector3 = (c.global_position - q).normalized(); await aller(q.x + v.x * 1.25, q.z + v.z * 1.25, 0.25, 4.0); await tourner(q.x, q.z); await coup("agir", 20)
	await chanter.call(1); await attendre(func() -> bool: return not c.ecoute, 10.0); await tic(30); await chanter.call(1); await tic(60); verif("mauvais air refuse", not Etat.fait("chorale")); await attendre(func() -> bool: return not c.ecoute, 10.0); await tic(60)
	await chanter.call(0); await attendre(func() -> bool: return c.air.is_empty(), 10.0); await tic(60)
	for i in Mecanisme.MELODIE: await chanter.call(i)
	await tic(60); verif("la chorale est contente", Etat.fait("chorale")); await aller(-44, -52.2, 0.4, 4.0); await tourner(-44, -53.4); await coup("agir", 20); verif("flamme de vie de la chorale", Etat.vie_max == 5)
func e21() -> void: # la gueule de pierre
	await partie("marais", Vector3(14.6, 0, 9.9), ["bloc"]); await aller(14.7, 10.6, 0.3, 2.0); await tourner(14.4, 12.2); await coup("agir", 20); verif("ammonite du village endormie", not j.monde.basse); await lire(); Etat.faire("lampe_n"); Etat.faire("lampe_s"); Etat.faire("lampe_o"); await tic(200); await coup("agir", 300); verif("eau basse", j.monde.basse)
	await aller(12.5, 10.4, 0.4, 3.0); await aller(11.8, 12.6, 0.4, 3.0); await aller(5, 14, 0.5, 5.0); await aller(-7.4, 13, 0.5, 6.0); await aller(-8, 1.6, 0.4, 6.0); verif("devant la gueule (%.1f)" % h.global_position.y, pres(-8, 1.6, 0.8)); await coup("agir", 160); h = j.heros; verif("entree dans le Ventre du Marais", j.monde.nom == "ventre"); await tic(40)
	await aller(0, 51.0, 0.4, 4.0); await coup("agir", 160); h = j.heros; verif("ressorti au fond du marais, eau basse", j.monde.nom == "marais" and j.monde.basse and pres(-8, 11, 2.0) and h.global_position.y < -1.0)
func e22() -> void: # le Ventre : basse mer pour le tunnel, haute mer pour le quai
	await partie("ventre", Vector3(0, 0, 48), ["bloc", "filant"]); await aller(0, 30, 0.5, 6.0); await aller(3.6, 27.6, 0.4, 4.0); await tourner(4.6, 28.6); await coup("agir", 300); verif("bassin vide", j.monde.basse and j.monde.eau < -1.9); await aller(0.5, 24.8, 0.6, 4.0); await aller(0, 14, 0.5, 5.0); await aller(0, 1.5, 0.5, 5.0); verif("tunnel franchi", h.global_position.z < 3)
	await aller(-3, 1, 0.5, 3.0); await aller(-7.6, -2.2, 0.5, 4.0); await aller(-9.0, -3.8, 0.4, 3.0); verif("sur la rive haute", h.global_position.y > -0.3); await tourner(-10.4, -4.6); await coup("agir", 300); verif("bassin plein", not j.monde.basse and j.monde.eau > -0.5 and Etat.vie == Etat.vie_max); await aller(-6.0, -5.6, 0.4, 3.0)
	var ok := await filer(-0.6, -15.4, func() -> bool: return h.global_position.z < -12.0); verif("nenuphar jusqu'au quai du nord", ok); await tic(40); await sauter_vers(0, -20); await aller(0, -22, 0.5, 5.0); verif("sur le quai", h.global_position.y > 0.3 and h.global_position.z < -20)
func e23() -> void: # la salle noire
	await partie("ventre", Vector3(9, 0.6, -36), ["bloc", "grenouille", "luciole"], ["grim_v"]); await tic(120); verif("il fait noir (%.2f)" % j.monde.noir, j.monde.noir > 0.5); await aller(14.2, -37.1, 0.3, 5.0); await tourner(23.2, -41); choisir("grenouille"); await coup("peindre", 25); choisir("bloc"); await tourner(23.2, -41); await coup("peindre", 200); verif("pierre sur la dalle du pilier", j.monde.est_actif("dv")); verif("la dalle seule ne suffit pas", not meca("porte_v").actif); await aller(13.2, -32.6, 0.4, 5.0); choisir("luciole"); await coup("peindre", 90); verif("l'oeil voit la luciole, la pierre est restee", j.monde.est_actif("ov") and j.monde.est_actif("dv")); verif("porte ouverte", meca("porte_v").actif)
	await aller(22, -30.4, 0.5, 5.0); await aller(28.8, -22, 0.5, 5.0); await aller(33, -17, 0.5, 5.0); await aller(36, -12.4, 0.5, 5.0); verif("arrivee dans l'arene", h.global_position.z > -14 and h.global_position.y < 0.4)
func e24() -> void: # la Grande Salamandre
	await partie("ventre", Vector3(37, 0, -11), ["bloc", "champilampe"], ["porte_v"]); Etat.vie_max = 14; Etat.vie = 14; var b: Salamandre = j.monde.boss; var am := [meca("am_a1"), meca("am_a2"), meca("am_a3")]; await aller(38, -10.6, 0.5, 3.0); await tic(30); verif("la Salamandre se reveille", b.etat != "dort"); var tours := 0
	h.blesser(99); await tic(250); h = j.heros; b = j.monde.boss; am = [meca("am_a1"), meca("am_a2"), meca("am_a3")]; verif("apres une chute, on reprend devant l'arene", h.global_position.distance_to(b.centre) < 19.0 and not h.bloque); Etat.vie = 14; await aller(37, -10.8, 0.5, 4.0); await tic(30)
	while b.coups < 3 and tours < 9:
		tours += 1; var a: Mecanisme = null
		for x: Mecanisme in am: if not x.fini and (a == null or x.global_position.distance_to(h.global_position) < a.global_position.distance_to(h.global_position)): a = x
		if a == null: break
		var v: Vector3 = (b.centre - a.global_position) * Vector3(1, 0, 1); v = v.normalized(); await contourner(b.centre, a.global_position + v * 1.7); if b.coups > 0: choisir("champilampe"); await tourner(a.global_position.x + v.z * 2.0, a.global_position.z - v.x * 2.0); await coup("peindre", 25)
		await tourner(a.global_position.x, a.global_position.z); await coup("agir", 8); if not await attendre(func() -> bool: return b.etat == "echouee", 5.0): print("      rate : ", b.etat, " ", j.hud.lignes); await lire(); continue
		await attendre(func() -> bool: return false, 0.2); var q := b.global_position; await aller(q.x, q.z, 2.6, 5.0); await coup("agir", 12); print("      couleurs rendues : ", b.coups, " vie ", Etat.vie); await tic(200)
	verif("la Salamandre a retrouve ses couleurs en %d tours" % tours, Etat.fait("salamandre")); verif("sans trop de degats (vie %d sur 14)" % Etat.vie, Etat.vie >= 6); await attendre(func() -> bool: return not j.hud.lignes.is_empty(), 9.0); await lire(); await tic(200); h = j.heros; verif("retour dans le marais, au sec", j.monde.nom == "marais" and h.global_position.y < -0.9 and j.monde.basse)
func contourner(c: Vector3, q: Vector3) -> void: # marche sur l'anneau autour du bassin
	for i in 40:
		if h.global_position.distance_to(q) < 1.0: break
		var a := atan2(h.global_position.x - c.x, h.global_position.z - c.z); var da := wrapf(atan2(q.x - c.x, q.z - c.z) - a, -PI, PI); a += clampf(da, -0.3, 0.3); var r := 11.6 if absf(da) > 0.3 else Vector2(q.x - c.x, q.z - c.z).length(); await aller(c.x + sin(a) * r, c.z + cos(a) * r, 0.5, 2.0)
	await aller(q.x, q.z, 0.3, 2.0)
func e25() -> void: # la tour des dormeurs, puis le long vol
	await partie("marais", Vector3(63, 0, -41), ["luciole", "ptero"]); choisir("luciole"); await coup("peindre", 60); await aller(64.6, -44.2, 0.4, 4.0)
	for i in 7: var a := 0.45 - i * 0.50; var p := Vector2(62, -54) + Vector2(sin(a), cos(a)) * 7.2; await bondir(p.x, p.y); await aller(p.x, p.y, 0.3, 2.0); verif("marche %d (%.1f m)" % [i + 1, h.global_position.y], h.global_position.y > 0.6 + i * 0.95); if rates > 0: return
	await sauter_vers(62, -54); await aller(62, -54, 0.4, 4.0); verif("en haut de la tour", h.global_position.y > 6.4); await tourner(62, -55.5); await coup("agir", 20); verif("pot d'ocre de la tour", Etat.ocre_max == 4); await lire(); choisir("ptero"); await aller(58.6, -55, 0.4, 3.0); await coup("peindre", 10)
	h.e.dir = Vector2(33 - h.global_position.x, -62 - h.global_position.z).normalized(); h.e.tenir_saut = true; h.e.coup("saut"); await tic(20); var ok := await attendre(func() -> bool: h.e.dir = (Vector2(33, -62) - Vector2(h.global_position.x, h.global_position.z)).limit_length(1.0); return h.au_sol and pres(33, -62, 4.6), 12.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("vol jusqu'a l'ile du nord", ok)
func e26() -> void: # les trois yeux et les tresors du fond
	await partie("marais", Vector3(22, 0, 52), ["champilampe"])
	for v in [[16.8, 50.0, 15.5, 49], [27.2, 50.0, 28.5, 49], [22, 57.2, 22, 59]]: await aller(v[0], v[1], 0.4, 4.0); await tourner(v[2], v[3]); await coup("peindre", 30)
	await tic(60); if OS.has_environment("TRACE"): print("      yeux ", ["oy1", "oy2", "oy3"].map(func(q): return [meca(q).actif, meca(q).global_position]), h.copies.map(func(q): return q.global_position))
	verif("les trois yeux sont ouverts", meca("oy1").actif and meca("oy2").actif and meca("oy3").actif); await aller(22, 53.4, 0.4, 3.0); await tourner(22, 52); await coup("agir", 20); verif("pot d'ocre des trois yeux", Etat.ocre_max == 4)
	await partie("marais", Vector3(-31, 0, 7), ["bloc"]); j.monde.maree_vite(true); await tic(20); await aller(-24.6, 12, 0.5, 5.0); await aller(-30, 16.6, 0.6, 5.0); await aller(-37, 17, 0.6, 5.0); await aller(-37, 10.9, 0.4, 5.0); await tourner(-37, 9.4); await coup("agir", 20); verif("pot d'ocre cache sous la vase", Etat.ocre_max == 4)
	h.blesser(99); await tic(250); h = j.heros; verif("Ougo se reveille au sec dans le marais", Etat.vie == Etat.vie_max and not h.bloque and h.global_position.y > j.monde.eau - 0.3)
	await partie("marais", Vector3(24, 0, -29.5), ["luciole"]); choisir("luciole"); await coup("peindre", 40)
	for i in 60: h.global_position = Vector3(8.6, 1.2, -39.6); h.velocity = Vector3.ZERO; await tic(1)   # le temps que la luciole ouvre le dormeur
	await tic(20); for p in [[4.9, -39.0], [1.2, -39.2], [-3.4, -38.8]]: await sauter_vers(p[0], p[1]); await aller(p[0], p[1], 0.35, 2.0)
	verif("ilot secret (%.1f)" % h.global_position.y, pres(-3.4, -38.8, 1.2)); await aller(-4.6, -38.6, 0.4, 2.0); await tourner(-6, -38.5); await coup("agir", 20); verif("flamme de vie de l'ilot", Etat.vie_max == 5)
func e27() -> void: # les cinq rainettes de Floc, les Grimouches, la maree qui surprend
	await partie("marais", Vector3(1.8, 0, 37.4), ["bloc", "filant", "luciole"]); for i in 4: Etat.faire("rainette_%d" % (i + 1))
	await tourner(3.2, 38.5); await coup("agir", 10); verif("Floc attend encore", not j.hud.lignes.is_empty() and Etat.ocre_max == 3); await lire(); await partie("marais", Vector3(62.4, 0.3, 54.8), ["bloc"], ["camp_m", "rainette_1", "rainette_2", "rainette_3", "rainette_4"]); await tourner(63.5, 56); await coup("agir", 20); verif("derniere rainette", Etat.fait("rainette_5"))
	j.charger("marais", Vector3(1.8, 0, 37.4)); j.hud.lignes = []; h = j.heros; h.bloque = false; await tic(20); await tourner(3.2, 38.5); await coup("agir", 10); verif("Floc offre un pot d'ocre", Etat.ocre_max == 4); await lire()
	await partie("marais", Vector3(-33, 0, 6), ["filant"]); j.monde.maree_vite(true); await aller(-30.4, 7.8, 0.4, 3.0); await aller(-24, 12.4, 0.5, 5.0); await aller(-26, 22, 0.5, 5.0); verif("Ougo au fond (%.1f)" % h.global_position.y, h.global_position.y < -1.0); j.monde.maree(false); await tic(300); verif("la maree qui monte ramene Ougo au sec (%.2f)" % h.global_position.y, h.global_position.y > j.monde.eau - 0.1 and Etat.vie >= Etat.vie_max - 1)
	await partie("marais", Vector3(20, 0, -34), ["luciole"]); choisir("luciole"); await coup("peindre", 30); var g: Array = j.monde.get_children().filter(func(x): return x is Bete and x.id == "grimouche"); verif("trois Grimouches", g.size() == 3); if g.size(): g[0].global_position = h.global_position + Vector3(2, 1, 0); await tic(150); verif("la luciole les fait eclater", not is_instance_valid(g[0]) or g[0].mort)
func e28() -> void: # les raccourcis fermes : portes, dalle, dormeurs, plafond des grottes
	await partie("marais", Vector3(-55.6, 0.6, -16), ["tambour"]); await tourner(-60, -16); await coup("peindre", 30); await bondir(h.copies[0].global_position.x, h.copies[0].global_position.z); h.e.tenir_saut = true; h.e.dir = Vector2(-1, 0); await tic(200); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("un tambour ne passe pas par-dessus la porte du quai", h.global_position.x > -58.9)
	await partie("marais", Vector3(-41, 0, -2.5), ["rondin"]); j.monde.creer_copie("rondin", Vector3(-40.5, j.monde.eau, -15), 0.0); await tic(120); verif("un rondin qui flotte ne pese pas sur la dalle du fond", not j.monde.est_actif("dalle_fond") and not Etat.fait("porte_quai"))
	await partie("marais", Vector3(24, 0, -29.5), ["bloc"]); h.global_position = Vector3(18.6, 0.8, -36.6); await tic(70); verif("un dormeur ferme ne porte pas Ougo", Etat.vie == Etat.vie_max - 1)
	await partie("ventre", Vector3(5.0, 0, 43), ["bloc", "tambour"]); var g: Node3D = j.monde.creer_copie("bloc", Vector3(4.6, 0.1, 41.6), 0.0); await tic(30); j.monde.creer_copie("tambour", g.global_position + Vector3.UP * 1.25, 0.0); await tic(30); h.global_position = g.global_position + Vector3.UP * 2.6; h.e.tenir_saut = true; var haut := 0.0
	for i in 420:
		if i == 170: h.e.dir = Vector2(1, 0.1)
		await tic(1); haut = maxf(haut, h.global_position.y)
	h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; verif("impossible de monter sur le toit de la grotte (%.1f m)" % haut, haut > 3.0 and haut < 4.6 and h.global_position.y < 3.0)
	j.monde.maree_vite(true); var tenir := {}; var file: Array[Vector2i] = [Vector2i(-16, -8)]; var vus := {file[0]: true}   # ou peut-on aller a pied et en sautant, eau basse ?
	for x in range(-24, 25): for z in range(-36, 5):
		var y: float = j.monde.hauteur(x * 0.5, z * 0.5); var pente := maxf(absf(j.monde.hauteur(x * 0.5 + 0.3, z * 0.5) - j.monde.hauteur(x * 0.5 - 0.3, z * 0.5)), absf(j.monde.hauteur(x * 0.5, z * 0.5 + 0.3) - j.monde.hauteur(x * 0.5, z * 0.5 - 0.3))) / 0.6
		if y > -2.4 and y < 1.5 and pente < 1.28: tenir[Vector2i(x, z)] = y
	while not file.is_empty():
		var c: Vector2i = file.pop_back()
		for i in range(-9, 10): for k in range(-9, 10):
			var n := c + Vector2i(i, k)
			if i * i + k * k <= 81 and tenir.has(n) and not vus.has(n) and tenir[n] - tenir[c] < 2.4: vus[n] = true; file.append(n)
	verif("a eau basse, on n'atteint pas le quai du Ventre en sautant, meme depuis un bloc (%d points)" % vus.size(), vus.size() > 100 and vus.keys().all(func(q: Vector2i) -> bool: return q.y > -26 or tenir[q] < 0.4))
func e29() -> void: # ce que portent les empreintes du marais
	await partie("marais", Vector3(34, 0, 9), ["filant"]); var f: Objet = j.monde.creer_copie("filant", Vector3(39, j.monde.eau, 14), PI / 2 + 0.0); await tic(5); var b: Node3D = j.monde.creer_copie("bloc", Vector3(39, j.monde.eau + 0.3, 14), 0.0); await tic(12); var x0 := f.global_position.x; await tic(110)
	verif("la pierre voyage bien au milieu de la feuille (%.1f m, ecart %.2f)" % [f.global_position.x - x0, Vector2(b.global_position.x - f.global_position.x, b.global_position.z - f.global_position.z).length()], f.global_position.x - x0 > 2.5 and Vector2(b.global_position.x - f.global_position.x, b.global_position.z - f.global_position.z).length() < 0.35)
	await partie("marais", Vector3(-41, 0, -2.5), ["bloc"]); var r: Objet = j.monde.creer_copie("rondin", Vector3(-40.5, j.monde.eau + 1.2, -7.5), 0.0); r.lance = Vector3(0, 0, -9); r.velocity = Vector3(0, 3, 0); await tic(120); var z0 := r.global_position.z; await tic(60); verif("un rondin lance s'arrete sur l'eau", absf(r.global_position.z - z0) < 0.2 and r.lance == Vector3.ZERO)
	await partie("marais", Vector3(34, 0, 9), ["filant"]); f = j.monde.creer_copie("filant", Vector3(43, j.monde.eau, 14), 0.0); h.global_position = Vector3(43, j.monde.eau + 0.3, 14); await tic(10); verif("la liane ne prend pas la feuille ou l'on se tient", h._cherche_liane() != f)
	await partie("marais", Vector3(34, 0, 9), ["filant"], ["lampe_n", "lampe_s", "lampe_o"]); j.monde.creer_copie("filant", Vector3(-8, j.monde.eau, 2), PI); h.global_position = Vector3(-8, j.monde.eau + 0.3, 2); await tic(200); await coup("agir", 10); verif("la gueule noyee ne s'ouvre pas a maree haute", j.monde.nom == "marais" and not j.hud.lignes.is_empty()); await lire()
func e30() -> void: # quitter et reprendre pres de la gardienne
	await partie("ventre", Vector3(40, -1.2, 8), ["bloc"], ["porte_v"]); await tic(260); var b: Salamandre = j.monde.boss; var l := Vector2(h.global_position.x - b.centre.x, h.global_position.z - b.centre.z).length(); verif("Ougo est ramene sur la rive (%.1f m du centre, vie %d)" % [l, Etat.vie], l > 10.0 and l < 15.5 and Etat.vie >= Etat.vie_max - 1 and h.global_position.y > -0.3)
	Etat.faire("salamandre"); h.sur = Vector3(40, -1.2, 5); j.auto = false; j.garder(); j.auto = true; Etat.neuf(); verif("apres la victoire, on reprend dehors", Etat.charger() and Etat.region == "marais" and Etat.fait("salamandre")); j.charger(Etat.region, Etat.pos); h = j.heros; await tic(60); verif("devant la gueule, a maree basse", j.monde.basse and pres(-8, 11, 1.0))
	await partie("ventre", Vector3(40, 0, 13.6), ["bloc"], ["salamandre", "porte_v"]); await tourner(40, 15.6); await coup("agir", 10); verif("la gardienne soignee se repose", not j.hud.lignes.is_empty() and not j.monde.basse); await lire()
	await partie("grotte", Vector3(0, 0, -21), ["bloc"], ["auroch", "pg1"]); await tic(60); await aller(0, -13, 0.6, 5.0); verif("l'Auroch soigne, la porte de son antre reste ouverte", h.global_position.z > -14.5)
	h.sur = Vector3(0, 0, -21); j.auto = false; j.garder(); j.auto = true; Etat.neuf(); verif("sauve chez l'Auroch soigne, on reprend dehors", Etat.charger() and Etat.region == "vallee")
	Etat.region = "grotte"; Etat.pos = Vector3(0, 0, -30); Etat.sauver(); j.continuer(); h = j.heros; await tic(20); verif("une vieille partie sauvee la aussi", j.monde.nom == "vallee" and pres(10, -66, 1.5))
# ------------------------------------------------------------ terre 3 : la Foret des Arbres-Dragons
func rive(x: float, z: float, id := "lianepont") -> bool: # peint un pont vers (x, z) et le traverse
	choisir(id); await tourner(x, z); var a := h.devant(); if not h.pose_ok: h.e.dir = Vector2(a.x, a.z) * 0.4; await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO; await tic(4); await tourner(x, z)
	await coup("peindre", 25); if h.copies.is_empty() or not h.copies.back() is Pont: return false
	var p: Pont = h.copies.back(); if OS.has_environment("TRACE"): print("      pont ", p.a, " ", p.b)
	var y0 := p.b.y; await aller(p.a.x, p.a.z, 0.3, 3.0); await aller(p.b.x + a.x * 0.4, p.b.z + a.z * 0.4, 0.4, 6.0); return absf(h.global_position.y - y0) < 0.7 and Vector2(h.global_position.x - p.b.x, h.global_position.z - p.b.z).length() < 1.5
func grandir(x: float, z: float) -> bool: # peint une graine en (x, z), monte dessus et la laisse pousser
	choisir("graine"); var v := (Vector2(h.global_position.x, h.global_position.z) - Vector2(x, z)).normalized() * 1.9; await aller(x + v.x, z + v.y, 0.12, 3.0); await tourner(x, z); await coup("peindre", 30); if h.copies.is_empty(): return false
	var g: Objet = h.copies.back(); if g.id != "graine": return false
	var y0 := g.global_position.y; await bondir(g.global_position.x, g.global_position.z); await attendre(func() -> bool: return g.pousse > 0.0 and g.haut >= g.pousse, 6.0); await tic(10); if OS.has_environment("TRACE"): print("      graine ", g.global_position, " haut ", g.haut, " ougo ", h.global_position)
	return h.global_position.y > y0 + g.haut + 0.2
func grimper(x: float, z: float, y: float) -> bool: # peint un scarabee vers (x, z), monte dessus et se laisse porter jusqu'a la hauteur y
	choisir("scarabee"); await tourner(x, z); await tic(4); await coup("peindre", 30); if h.copies.is_empty(): return false
	var s: Objet = h.copies.back(); if s.id != "scarabee": return false
	await bondir(s.global_position.x, s.global_position.z); if OS.has_environment("TRACE"): await tic(30); print("      scarabee ", s.global_position, " ougo ", h.global_position, " vit ", s.vit)
	return await attendre(func() -> bool: return h.global_position.y > y - 0.1 and h.monture == null, 14.0)
func e31() -> void: # la porte de l'est, puis la liane-pont
	await partie("vallee", Vector3(66, 0, -24), ["bloc"], ["auroch"]); await aller(68.6, -24, 0.3, 4.0); await coup("agir", 20); verif("porte de l'est fermee avant la Salamandre", j.monde.nom == "vallee" and not j.hud.lignes.is_empty()); await lire()
	await partie("vallee", Vector3(58, 0, -24), ["bloc"], ["auroch", "salamandre"]); await tic(300); await aller(68.6, -24, 0.4, 6.0); await coup("agir", 160); h = j.heros; verif("entree dans la foret", j.monde.nom == "foret" and Etat.fait("vu_foret")); await tic(40); verif("Ougo arrive au sol", h.au_sol and absf(h.global_position.y) < 0.6)
	await aller(-53.4, 13.0, 0.3, 6.0); await tourner(-52.6, 11.4); await coup("agir", 10); verif("liane-pont memorisee", Etat.connus.has("lianepont")); await aller(-51, 14.2, 0.4, 4.0); choisir("lianepont"); await tourner(-30, 14); verif("pas de pont sans vide", not h.pose_ok); await coup("peindre", 10); verif("rien n'est peint", h.copies.is_empty())
	verif("premier ravin traverse", await rive(-36, 14)); verif("sans tomber (vie %d)" % Etat.vie, Etat.vie == Etat.vie_max and h.global_position.x > -42)
	await coup("effacer", 10); await aller(-41, 14, 0.4, 3.0); h.e.dir = Vector2(-1, 0); h.e.tenir_saut = true; await tic(20); h.e.coup("saut"); await attendre(func() -> bool: return Etat.vie < Etat.vie_max, 4.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("sans pont, le saut est trop court (vie %d)" % Etat.vie, Etat.vie == Etat.vie_max - 1); await tic(60); verif("Ougo est ramene au bord", h.global_position.y > -0.8)
	await partie("foret", Vector3(-66, 0, 14), []); await aller(-68.8, 14, 0.4, 4.0); await coup("agir", 160); h = j.heros; verif("retour dans la vallee, pres de la porte", j.monde.nom == "vallee" and pres(66.5, -24, 2.5) and h.global_position.y > -0.3)
func escalier() -> void:
	for i in 23: var a := -6.15 + 5.6 * i / 22.0; await aller(-22 + sin(a) * 3.1, 8 + cos(a) * 3.1, 0.45, 2.5)
func e32() -> void: # Perchebourg : l'escalier, le pont, Nonna Seve, Bourdon
	await partie("foret", Vector3(-26, 0, 13), ["bloc", "lianepont"]); await aller(-23.4, 11.6, 0.3, 3.0); await escalier(); verif("en haut de l'escalier (%.2f)" % h.global_position.y, h.global_position.y > 7.2)
	await aller(-21, 12, 0.5, 3.0); await aller(-17.6, 9.6, 0.4, 3.0); await aller(-16.4, 7.4, 0.3, 3.0); await aller(-9.0, 6.6, 0.4, 5.0); verif("pont du village franchi (%.2f)" % h.global_position.y, h.global_position.y > 7.2 and h.global_position.x > -9.6)
	await aller(-6.8, 9.4, 0.4, 4.0); await tourner(-5.6, 10.2); await coup("agir", 10); verif("Nonna Seve parle", j.hud.qui == "Nonna Sève"); await lire(); verif("elle a ete vue", Etat.fait("vu_seve"))
	await aller(-9.0, 6.6, 0.4, 4.0); await aller(-16.4, 7.4, 0.4, 5.0); await aller(-18.4, 11.6, 0.4, 4.0); verif("pont vers Bourdon", await rive(-15.6, 17.4)); await tourner(-17.6, 20.4); if h.proche == null: await aller(-16.4, 19.0, 0.4, 2.0); await tourner(-17.6, 20.4)
	Etat.ambres = 10; await coup("agir", 10); verif("Bourdon echange un pot d'ocre (%s)" % j.hud.qui, Etat.ocre_max == 4 and Etat.ambres == 0); await lire(); await aller(-14.2, 18.0, 0.4, 3.0); await tourner(-12.6, 18.7); await coup("agir", 10); verif("scarabee memorise", Etat.connus.has("scarabee"))
	await partie("foret", Vector3(-10.9, 0, 11.0), []); await tourner(-9.6, 10.6); await coup("agir", 10); verif("Pepin parle (%s)" % j.hud.qui, j.hud.qui == "Pépin"); await lire()
func e33() -> void: # le nord : tronc couche, graine, deux jardins, la fleur, le long vol
	await partie("foret", Vector3(4, 0, 0), ["bloc", "lianepont"]); await aller(4, -4, 0.4, 3.0); await aller(4, -19.5, 0.5, 6.0); verif("ravin passe sur le tronc (vie %d)" % Etat.vie, h.global_position.z < -18 and Etat.vie == Etat.vie_max); await aller(-0.2, -20.2, 0.4, 3.0); await tourner(-1.6, -21.4); await coup("agir", 10); verif("graine memorisee", Etat.connus.has("graine"))
	await aller(-8, -23, 0.5, 4.0); var ok := await grandir(-8, -27); verif("sur un sol ordinaire elle monte de 2,60 m", ok and h.copies.back().haut < 2.4); await coup("effacer", 60)
	await aller(-25, -21.6, 0.5, 6.0); verif("la graine grandit sur la terre noire", await grandir(-26, -25.0)); await sauter_vers(-26, -31); await aller(-26, -32, 0.5, 3.0); verif("premier jardin (%.1f)" % h.global_position.y, h.global_position.y > 7.6); await coup("effacer", 20)
	await aller(-26.8, -34.4, 0.4, 3.0); verif("deuxieme graine", await grandir(-27, -37.6)); verif("pont vers l'aiguille", await rive(-28, -50)); await aller(-28, -49.4, 0.5, 3.0); verif("sur l'aiguille (%.1f)" % h.global_position.y, h.global_position.y > 16.0); await tourner(-28, -51.6); await coup("agir", 200); verif("Grande Fleur du nord", Etat.fait("fleur_n")); await lire()
	await tic(300); verif("le Blanc du nord a recule", j.monde.blanc_r[0] <= 0.0); Etat.apprendre("ptero"); choisir("ptero"); await aller(-25.6, -51, 0.4, 3.0); await coup("peindre", 10); h.e.tenir_saut = true; h.e.dir = Vector2(14 - h.global_position.x, -60 - h.global_position.z).normalized(); h.e.coup("saut"); await tic(20)
	ok = await attendre(func() -> bool: h.e.dir = (Vector2(14, -60) - Vector2(h.global_position.x, h.global_position.z)).limit_length(1.0); return h.au_sol, 12.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("vol jusqu'au nid (%.1f)" % h.global_position.y, ok and h.global_position.y > 9.5); await poser(); await aller(12.8, -59.6, 0.5, 2.0); await tourner(14, -60); await coup("agir", 20); verif("flamme de vie du nid", Etat.vie_max == 5)
func poser() -> void: h.poser_ptero(); await tic(10)
func e34() -> void: # le sud : pont, scarabee, souche geante
	await partie("foret", Vector3(6, 0, 42), ["bloc", "lianepont", "scarabee"]); await aller(6, 44, 0.3, 3.0); choisir("lianepont"); await tourner(6, 58); if not h.pose_ok: h.e.dir = Vector2(0, 0.4); await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO; await tic(4)
	await coup("peindre", 30); verif("la liane s'accroche a l'ecorce", h.copies.size() == 1); await aller(6, 46.6, 0.3, 3.0); verif("le scarabee grimpe a l'ecorce", await grimper(6, 58, 9.0)); await tic(20); verif("sur la souche (%.1f), %d pots" % [h.global_position.y, h.cout_total()], h.au_sol and h.global_position.y > 8.6 and h.cout_total() <= 3)
	await aller(6, 57.4, 0.4, 3.0); await tourner(6, 59.6); await coup("agir", 60); verif("Grande Fleur du sud", Etat.fait("fleur_s")); await lire()
	await partie("foret", Vector3(6, 0, 42), ["lianepont", "scarabee"]); await aller(6, 44, 0.3, 3.0); choisir("lianepont"); await tourner(6, 58); if not h.pose_ok: h.e.dir = Vector2(0, 0.4); await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO
	await coup("peindre", 30); await aller(6, 46.6, 0.3, 3.0); choisir("scarabee"); await tourner(6, 58); await coup("peindre", 30); var s: Objet = h.copies.back(); await bondir(s.global_position.x, s.global_position.z); await attendre(func() -> bool: return h.monture != null and h.global_position.y > 4.0, 10.0); await coup("saut", 20); verif("un saut lache la corne", h.monture == null and h.global_position.y < 7.0); await tic(200); verif("Ougo n'est pas perdu", h.global_position.y > -1.0 and Etat.vie >= Etat.vie_max - 1)
func e35() -> void: # l'est : la lumiere monte avec la graine
	await partie("foret", Vector3(38, 0, 11.6), ["bloc", "graine", "champilampe"]); await aller(40.2, 9.8, 0.3, 3.0); choisir("graine"); await tourner(42, 9.0); await coup("peindre", 30); choisir("champilampe"); await tourner(42, 9.0); await coup("peindre", 420); verif("le champilampe est monte (%.1f)" % h.copies.back().global_position.y, h.copies.back().global_position.y > 7.0); verif("l'oeil est ouvert", meca("of").actif); verif("la porte attend encore la dalle", not meca("porte_f").actif)
	await aller(44.6, 11.4, 0.5, 3.0); await aller(47.6, 5.0, 0.4, 5.0); await tic(30); verif("porte ouverte", meca("porte_f").actif); await aller(48.4, 8, 0.4, 4.0); await aller(59.4, 8, 0.5, 6.0); await tourner(62, 8); await coup("agir", 60); verif("Grande Fleur de l'est", Etat.fait("fleur_e")); await lire()
	await partie("foret", Vector3(38, 0, 11.6), ["champilampe", "luciole", "tambour"]); choisir("luciole"); await coup("peindre", 20); await aller(42, 8.6, 0.5, 3.0); await tic(60); verif("du sol, aucune lumiere n'atteint l'oeil", not meca("of").actif)
func e36() -> void: # totems, course, Moussus, Grignotes
	await partie("foret", Vector3(30, 0, 34), ["bloc", "raptounet"]); var c: MecaForet = meca("totems_f"); var pousser := func(i: int) -> void: var q: Vector3 = c.tetes[i].global_position; var v := (q - c.global_position) * Vector3(1, 0, 1); v = v.normalized(); await aller(q.x + v.x * 2.4, q.z + v.z * 2.4, 0.5, 6.0); await aller(q.x + v.x * 1.3, q.z + v.z * 1.3, 0.3, 2.0); await tourner(q.x, q.z); await coup("agir", 20)
	verif("quatre totems", c.tetes.size() == 4 and not c.fini); await pousser.call(0); await aller(35, 33, 0.6, 4.0); await pousser.call(1); await pousser.call(1); await tic(60); verif("tous regardent le coeur", Etat.fait("totems_f")); await aller(32.4, 30.2, 0.4, 5.0); await aller(30.8, 28.8, 0.4, 3.0); await tourner(30, 28); await coup("agir", 20); verif("pot d'ocre des totems", Etat.ocre_max == 4)
	await partie("foret", Vector3(-11.4, 0, 37), ["bloc"]); await tourner(-10, 38); await coup("agir", 4); var f: MecaForet = meca("course_f"); verif("la course part", f.rang == 0)
	for i in f.d.pts.size(): await aller(f.d.pts[i].x, f.d.pts[i].z, 0.8, 5.0)
	verif("course gagnee, reste %.1f s" % f.temps, Etat.fait("course_f") and j.hud.chrono == 0.0 and f.temps > 2.0 and f.temps < 12.0); await tic(30); verif("l'oeuf est apparu", meca("oeuf_course").visible)
	await aller(-9.4, 39, 0.5, 4.0); await tourner(-10, 38); await coup("agir", 4); await tic(23 * 90); verif("trop tard, on peut recommencer", f.rang == -1 and f.invite() != "")
	await partie("foret", Vector3(-64.0, 0, 23.8), ["bloc"], ["moussu_2", "moussu_3", "moussu_4", "moussu_5"]); await tourner(-65, 24.6); await coup("agir", 10); verif("dernier Moussu trouve", Etat.fait("moussu_1")); j.charger("foret", Vector3(-10.6, 0, 11.8)); j.hud.lignes = []; h = j.heros; h.bloque = false; await tic(20); await tourner(-9.6, 10.6); await coup("agir", 10); verif("Pepin offre une flamme", Etat.vie_max == 5); await lire()
	await partie("foret", Vector3(31, 0, 44), ["bloc", "raptounet"]); choisir("bloc"); await tourner(38, 50); await coup("peindre", 10); verif("une Grignote mange la peinture", await attendre(func() -> bool: return h.copies.is_empty(), 12.0)); Etat.vie_max = 12; Etat.vie = 12
	for i in 8:
		if Etat.fait("camp_f"): break
		choisir("raptounet"); await coup("peindre", 420)
	verif("les Raptounets chassent les Grignotes (vie %d sur 12)" % Etat.vie, Etat.fait("camp_f"))
func e37() -> void: # l'Arbre-Mere : porte, puits de seve, lac rouge, glissade
	await partie("foret", Vector3(34, 0, -31), ["bloc"]); await aller(34, -33.0, 0.4, 3.0); await coup("agir", 20); verif("la porte dort", j.monde.nom == "foret" and not j.hud.lignes.is_empty()); await lire()
	await partie("foret", Vector3(34, 0, -29), ["bloc", "graine", "lianepont", "scarabee"], ["fleur_n", "fleur_s", "fleur_e"]); await tic(300); await aller(34, -33.0, 0.4, 3.0); await coup("agir", 160); h = j.heros; verif("entree dans l'Arbre-Mere", j.monde.nom == "arbre"); await tic(40)
	await aller(0, 30, 0.5, 6.0); await aller(0, 21, 0.5, 4.0); verif("la graine monte dans le puits", await grandir(0, 17.0)); await sauter_vers(0, 11); await aller(0, 9.6, 0.4, 3.0); verif("sur la corniche (%.1f)" % h.global_position.y, h.global_position.y > 7.3); await aller(-0.2, 1.4, 0.4, 4.0); verif("pont jusqu'au pilier", await rive(0, -10)); await aller(0, -11.8, 0.3, 3.0)
	choisir("lianepont"); await tourner(0, -30); if not h.pose_ok: h.e.dir = Vector2(0, -0.4); await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO; await tic(4)
	await coup("peindre", 30); await aller(0, -14.4, 0.3, 3.0); verif("le scarabee grimpe la grande ecorce", await grimper(0, -30, 15.0)); verif("couloir du haut (%.1f)" % h.global_position.y, h.global_position.y > 14.6 and Etat.vie == Etat.vie_max); await tic(20); await aller(0, -29.6, 0.5, 5.0); await aller(24, -35.8, 0.8, 12.0); verif("glissade jusqu'a la salle (%.1f)" % h.global_position.y, h.global_position.y < 1.0 and h.global_position.x > 22)
	await partie("arbre", Vector3(0, 0, 50), []); await aller(0, 51.0, 0.4, 4.0); await coup("agir", 160); h = j.heros; verif("ressorti devant l'Arbre-Mere", j.monde.nom == "foret" and pres(34, -31, 2.0))
func e38() -> void: # la salle des Grignotes
	await partie("arbre", Vector3(27, 0, -36), ["bloc", "raptounet", "graine", "champilampe"]); Etat.vie_max = 12; Etat.vie = 12
	for i in 8:
		if Etat.fait("camp_a"): break
		choisir("raptounet"); await coup("peindre", 420)
	verif("Grignotes chassees (vie %d sur 12)" % Etat.vie, Etat.fait("camp_a")); await coup("effacer", 10); await aller(32.4, -41.2, 0.3, 6.0); choisir("graine"); await tourner(34, -42.4); await coup("peindre", 30); choisir("champilampe"); await tourner(34, -42.4); await coup("peindre", 420); verif("l'oeil du haut est ouvert", meca("oa").actif)
	await aller(40.4, -34, 0.4, 5.0); await tic(30); verif("porte de la clairiere ouverte", meca("porte_a").actif); await aller(34.6, -30, 0.6, 5.0); await aller(34, -15, 0.6, 6.0); verif("arrive chez le Cerf", h.global_position.z > -16)
func e39() -> void: # le Cerf aux Mille Bois
	await partie("arbre", Vector3(34, 0, -12), ["bloc", "graine"], ["porte_a", "fleur_n", "fleur_s", "fleur_e", "camp_a"]); Etat.vie_max = 14; Etat.vie = 14; var b: Cerf = j.monde.boss; await aller(34, -8, 0.5, 3.0); await tic(30); verif("le Cerf se reveille", b.etat != "dort"); var tours := 0
	h.blesser(99); await tic(250); h = j.heros; b = j.monde.boss; verif("apres une chute, on reprend devant la clairiere", h.global_position.distance_to(Vector3(34, 0, -17.5)) < 1.5 and not h.bloque); Etat.vie = 14; await aller(34, -9, 0.5, 5.0); await tic(30)
	while b.coups < 3 and tours < 14:
		tours += 1; await coup("effacer", 2)
		if not await guetter(b, ["vise"], 12.0): print("      attend : ", b.etat); break
		h.e.tenir_saut = false; h.e.coups.clear(); choisir("graine"); await tourner(b.global_position.x, b.global_position.z); await coup("peindre", 3); if OS.has_environment("TRACE"): print("      vise : ougo ", h.global_position, " cerf ", b.global_position, " copies ", h.copies.map(func(q): return [q.id, q.global_position]), " chrono ", b.chrono, " pose ", h.pose_ok)
		await guetter(b, ["perche", "repos", "tourne"], 6.0); if OS.has_environment("TRACE"): print("      puis ", b.etat, " cerf ", b.global_position, " cap ", b.dirc, " copies ", h.copies.size())
		if b.etat != "perche": continue
		await tic(25); var q := b.global_position; var v := (h.global_position - q) * Vector3(1, 0, 1); v = v.normalized(); await aller(q.x + v.x * 4.0, q.z + v.z * 4.0, 0.2, 3.0); choisir("bloc"); await tourner(q.x, q.z); await coup("peindre", 25); var c: Node3D = h.copies.back(); if OS.has_environment("TRACE"): print("      bloc ", c.id, " ", c.global_position, " ougo ", h.global_position, " cerf ", b.global_position, " chrono ", b.chrono)
		await bondir(c.global_position.x, c.global_position.z); await tic(5); await tourner(q.x, q.z); await coup("agir", 12); print("      couleurs rendues : ", b.coups, " vie ", Etat.vie, " hauteur ", snappedf(h.global_position.y, 0.1), " etat ", b.etat)
	verif("le Cerf a retrouve ses couleurs en %d tours" % tours, Etat.fait("cerf")); verif("sans trop de degats (vie %d sur 14)" % Etat.vie, Etat.vie >= 6); await attendre(func() -> bool: return not j.hud.lignes.is_empty(), 9.0); await lire(); await tic(200); h = j.heros; verif("retour dans la foret", j.monde.nom == "foret" and pres(34, -31, 2.0)); await tic(200); verif("l'Arbre-Mere a ouvert les yeux", meca("mere").k <= 0.0 and meca("mere").corps.get_node("eveil").visible)
func guetter(b: Cerf, etats: Array, s: float) -> bool: # attend un etat du Cerf en sautant par-dessus ses ondes
	for i in int(s * 90):
		if b.etat in etats: h.e.tenir_saut = false; return true
		if esquive(): h.e.tenir_saut = true; h.e.coup("saut")
		await tic(1)
	h.e.tenir_saut = false; return false
func esquive() -> bool: # une onde arrive : il faut sauter
	for o in j.monde.get_children(): if o is Cerf.Onde: var e := Vector2(h.global_position.x - o.global_position.x, h.global_position.z - o.global_position.z).length(); if e - o.r > 0.0 and e - o.r < 2.6: return h.au_sol
	return false
func e40() -> void: # pierres de voyage, crique, ronces
	await partie("vallee", Vector3(-8.6, 0, 18.6), ["bloc"]); await tourner(-10.2, 18.6); await coup("agir", 20); verif("pierre du village", Etat.fait("voyage_vallee_village")); await coup("agir", 5); verif("menu des pierres", j.hud.ecran == "menu" and get_tree().paused); j.hud.menu.l[-1][1].call(); verif("on peut rester", not get_tree().paused)
	for k in Jeu.PIERRES: Etat.faire("voyage_" + k)
	for k in Jeu.PIERRES:
		j.voyager(); var i: int = j.pierres().find(k); j.hud.menu.l[i][1].call(); await tic(180); h = j.heros; var p: Vector3 = Jeu.PIERRES[k][2]; await tic(20); verif("voyage : %s (%.1f)" % [Jeu.PIERRES[k][0], h.global_position.y], j.monde.nom == Jeu.PIERRES[k][1] and pres(p.x, p.z, 0.6) and h.au_sol and not h.bloque); verif("   la pierre est tout pres", h.global_position.distance_to(meca(k).global_position) < 3.6)
	j.pause(); verif("la pause propose le voyage", j.hud.menu.l.any(func(q: Array) -> bool: return q[0] is String and q[0] == "Voyager")); j.fermer(); await partie("arbre", Vector3(0, 0, 48), [], ["voyage_foret_mere"]); j.pause(); verif("mais pas sous terre", not j.hud.menu.l.any(func(q: Array) -> bool: return q[0] is String and q[0] == "Voyager")); j.fermer()
	await partie("foret", Vector3(-58, 0, 30), ["bloc", "filant"]); await aller(-48.6, 30, 0.4, 5.0); verif("sur la plage (%.1f)" % h.global_position.y, h.global_position.y < -2.4 and h.global_position.y > -3.2); var but := [Vector2(-44.6, 14), Vector2(-45.6, -2), Vector2(-47, -20), Vector2(-46.4, -36), Vector2(-46.2, -50)]; var i := 0; var essais := 0
	while i < but.size() and essais < 14: essais += 1; var q: Vector2 = but[i]; await filer(q.x, q.y, func() -> bool: return pres(q.x, q.y, 2.2) or (h.copies.size() > 0 and h.copies.back().vit == 0.0 and h.copies.back().attente > 0.5), 12.0); if pres(q.x, q.y, 4.0): i += 1
	verif("descente du ravin en %d nenuphars (vie %d)" % [essais, Etat.vie], i == but.size() and Etat.vie == Etat.vie_max); await tourner(-51.6, -52); await sauter_vers(-51.6, -52); await aller(-51.0, -51.8, 0.5, 3.0); verif("dans la crique (%.1f)" % h.global_position.y, pres(-51.0, -51.8, 1.0) and h.global_position.y > -3.2); await tourner(-52.4, -52); await coup("agir", 20); verif("flamme de vie de la crique", Etat.vie_max == 5)
	await partie("foret", Vector3(50, 0, -54), ["feu"]); await aller(52.4, -54, 0.4, 3.0); await tourner(54.6, -54); await coup("peindre", 200); verif("ronces brulees", Etat.fait("r_f")); await coup("effacer", 5); await aller(61.6, -54, 0.2, 5.0); await tourner(63, -54); await coup("agir", 20); verif("pot d'ocre de la niche", Etat.ocre_max == 4)
func e41() -> void: # ce que font les empreintes de la foret, et ce qu'elles ne permettent pas
	await partie("foret", Vector3(-14, 0, 12), ["lianepont", "graine", "bloc"]); await aller(-12, 13.6, 0.4, 3.0)
	for a in 8: h.corps.rotation.y = a * PI / 4; await tic(6); choisir("lianepont"); await tic(2); verif("pas de pont a plat (%d)" % a, not h.pose_ok); if rates > 0: break
	await partie("foret", Vector3(12, 0, -20), ["graine", "bloc", "tambour"]); var g: Objet = j.monde.creer_copie("graine", Vector3(14, 0, -22), 0.0); await tic(20); var c: Node3D = j.monde.creer_copie("bloc", Vector3(14, 0.6, -22), 0.0); await tic(300); verif("la graine souleve une pierre (%.2f)" % c.global_position.y, g.haut > 2.1 and absf(c.global_position.y - g.global_position.y - 0.36 - g.haut) < 0.15)
	await partie("arbre", Vector3(0, 7.65, 6), ["graine"]); h.global_position = Vector3(0, 15.1, -26); await tic(20); g = j.monde.creer_copie("graine", Vector3(0, 15.05, -27.8), 0.0); await tic(10); await bondir(0, -27.8); await tic(300); verif("la voute arrete la graine sans ecraser Ougo (%.2f)" % h.global_position.y, h.global_position.y < 16.8 and h.global_position.y > 15.2)
	await partie("foret", Vector3(-49.5, 0, 14), ["lianepont", "scarabee", "raptounet"]); verif("pont", await rive(-36, 14)); var s: Objet = j.monde.creer_copie("scarabee", Vector3(-41, 0.1, 14), -PI / 2); await tic(20); await bondir(-41, 14); var ok := await attendre(func() -> bool: return h.global_position.x < -48.5, 8.0); verif("le scarabee porte Ougo sur le pont (vie %d)" % Etat.vie, ok and Etat.vie == Etat.vie_max and h.global_position.y > 0.5)
	await partie("foret", Vector3(-41, 0, 6), ["scarabee"]); s = j.monde.creer_copie("scarabee", Vector3(-39, 0.1, 8), -PI / 2); await tic(20); await bondir(-39, 8); await tic(300); verif("le scarabee s'arrete au bord du ravin (%.1f)" % s.global_position.x, s.global_position.y > -0.6 and s.vit == 0.0 and Etat.vie == Etat.vie_max)
	await partie("foret", Vector3(-49.5, 0, 14), ["lianepont"]); await rive(-36, 14); await aller(-44, 14, 0.4, 3.0); await coup("effacer", 90); verif("effacer le pont sous ses pieds coute une flamme, sans blocage", Etat.vie == Etat.vie_max - 1 and h.global_position.y > -0.8 and not h.bloque)
func e42() -> void: # les raccourcis fermes : falaises, portes, et le fond du ravin
	for v in [[Vector3(14, 0, -52), Vector2(14, -60), 10.0, 6.6]]:
		await partie("foret", v[0], ["bloc", "tambour"]); var haut := 0.0; await tourner(v[1].x, v[1].y); var n: Vector2 = Vector2(v[0].x, v[0].z) - v[1]; var p: Vector2 = v[1] + n.normalized() * 5.6
		var b1: Node3D = j.monde.creer_copie("bloc", Vector3(p.x, 0.05, p.y), 0.0); await tic(20); var b2: Node3D = j.monde.creer_copie("bloc", b1.global_position + Vector3.UP * 1.25, 0.0); await tic(20); j.monde.creer_copie("tambour", b2.global_position + Vector3.UP * 1.25, 0.0); await tic(20); h.global_position = b2.global_position + Vector3.UP * 2.3; h.e.tenir_saut = true
		for i in 300: h.e.dir = Vector2.ZERO if h.global_position.y < haut else -n.normalized() * (1.0 if haut > 6.0 else 0.0); await tic(1); haut = maxf(haut, h.global_position.y)
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("trois pots ne montent pas sur la falaise de %.0f m (%.1f)" % [v[2], haut], haut > 5.0 and haut < v[2] - 0.3 and h.global_position.y < v[2] - 0.5)
	await partie("foret", Vector3(49.6, 0, 8), ["tambour"]); await tourner(54, 8); await coup("peindre", 30); await bondir(h.copies[0].global_position.x, h.copies[0].global_position.z); h.e.tenir_saut = true; h.e.dir = Vector2(1, 0); await tic(200); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("un tambour ne passe pas par-dessus la porte de l'est", h.global_position.x < 52.6)
	h.sur = Vector3(34, 0, 5); await partie("arbre", Vector3(34, 0, 0), ["bloc"], ["porte_a", "cerf", "fleur_n", "fleur_s", "fleur_e"]); await tic(20); h.sur = Vector3(34, 0, 5); j.auto = false; j.garder(); j.auto = true; Etat.neuf(); verif("apres la victoire, on reprend dehors", Etat.charger() and Etat.region == "foret"); j.charger(Etat.region, Etat.pos); h = j.heros; await tic(40); verif("devant l'Arbre-Mere", pres(34, -31, 1.0) and h.au_sol)
	await partie("foret", Vector3(-60, 0, 20), []); var mal := []
	for x in j.monde.get_children(): if x is MecaForet and x.g == "fleur": for q in x.d.veine: if j.monde.d.objets.any(func(o: Dictionary) -> bool: return o.g == "geant" and o.p.distance_to(q) < 2.4): mal.append(q)
	verif("les veines de seve evitent les troncs %s" % [mal], mal.is_empty())
func debout(q: String) -> void: verif(q, h.au_sol and h.global_position.y > j.monde.hauteur(h.global_position.x, h.global_position.z) - 0.3)
func e43() -> void: # redescendre par l'ecorce ne coince pas Ougo contre la falaise
	for r in [["foret", Vector3(6, 0, 42), Vector3(6, 9.1, 54.5), -1.0], ["arbre", Vector3(0, 7.65, 6), Vector3(0, 15.1, -22.4), 1.0]]:
		for x in [-1.3, -0.9, -0.25, 0.0, 0.4, 1.3]:
			await partie(r[0], r[1], ["bloc"]); h.global_position = r[2] + Vector3(x, 0, 0); await tic(15); h.e.dir = Vector2(0, r[3] * (0.6 if x < 0.0 else 1.0))
			await attendre(func() -> bool: return h.global_position.y < r[2].y - 0.6, 5.0); h.e.dir = Vector2.ZERO; await tic(150); h = j.heros; debout("%s : tombe du bord a %.2f du milieu, debout ensuite (%.1f)" % [r[0], x, h.global_position.y])
	for g in [0.5, 0.95]:
		await partie("foret", Vector3(6, 0, 44), ["scarabee"]); var s: Objet = j.monde.creer_copie("scarabee", Vector3(6, 0.2, 50.6), 0.0); await tic(3); s._agripper(get_tree().get_nodes_in_group("ecorce")[0], 0.0); await attendre(func() -> bool: return s.grimpe >= g, 12.0); await coup("saut", 200); h = j.heros; debout("saut au bord de l'ecorce (%.2f)" % g)
func e44() -> void: # pas de tapis volant : on ne tire pas a la liane la chose qui nous porte
	for id in ["bloc", "scarabee", "rondin", "tambour"]:
		for vif in [false, true]: # la liane bien avant le saut, ou presque en meme temps
			await partie("foret", Vector3(-56, 0, 14), [id]); await tourner(-50, 14); choisir(id); await coup("peindre", 30); var o: Objet = h.copies.back(); await bondir(o.global_position.x, o.global_position.z); await tic(20); var y0 := o.global_position.y; var haut := y0
			for i in 8:
				h.e.tenir_saut = true; if vif: h.e.coup("saut"); await tic(2); h.e.coup("liane"); await tic(43)
				else: h.e.coup("liane"); await tic(6); h.e.coup("saut"); await tic(39)
				if is_instance_valid(o): haut = maxf(haut, o.global_position.y)
			verif("%s : il ne decolle pas (%.2f m)" % [id, haut - y0], haut - y0 < 0.5)
	await partie("foret", Vector3(-56, 0, 14), ["bloc"]); choisir("bloc"); await tourner(-50, 14); await coup("peindre", 30); var b: Objet = h.copies.back(); await aller(-58, 14, 0.4, 3.0); await tourner(-50, 14); await coup("liane", 10); verif("a cote, la liane tire toujours", h.lie == b); var x0 := b.global_position.x; await aller(-62, 14, 0.4, 4.0); verif("et le bloc suit (%.1f m)" % (x0 - b.global_position.x), b.global_position.x < x0 - 2.5)
func e45() -> void: # l'est, la crique, la porte de l'Arbre-Mere : pas de raccourci, pas de piege
	await partie("foret", Vector3(38, 0, 11.6), ["lianepont", "graine", "bloc", "tambour"]); await aller(40.2, 9.8, 0.3, 3.0); verif("en haut de la plante", await grandir(42, 9.0)); choisir("lianepont"); var n := 0
	for x in [41.2, 42.0, 42.8]:
		await aller(x, 9.0, 0.15, 1.0)
		for z in 23: await tourner(56, -3.0 + z); await tic(2); n += int(h.pose_ok and h.travee[1].x > 49.0)
	verif("aucun pont ne part de la plante vers le massif de l'est (%d)" % n, n == 0)
	await partie("foret", Vector3(6, 0, 42), ["lianepont", "bloc", "graine"]); await aller(6, 44, 0.3, 3.0); choisir("lianepont"); await tourner(6, 58); if not h.pose_ok: h.e.dir = Vector2(0, 0.4); await attendre(func() -> bool: return h.pose_ok, 2.0); h.e.dir = Vector2.ZERO; await tic(6)
	await coup("peindre", 30); verif("du sol, la liane tient au mur", h.copies.size() == 1); await aller(6, 49.0, 0.3, 4.0); choisir("bloc"); await tourner(6, 40); await tic(4); await coup("peindre", 30); await bondir(h.copies.back().global_position.x, h.copies.back().global_position.z); await tic(10); choisir("lianepont"); await tourner(6, 58); await tic(6); verif("d'un bloc pose sur le pont, elle n'y tient plus (%.1f)" % h.global_position.y, h.global_position.y > 1.0 and (not h.pose_ok or h.travee[1].y < h.global_position.y - 0.5))
	await partie("foret", Vector3(60, 0, 8), ["bloc"]); await aller(59.4, 8, 0.4, 3.0); await tourner(62, 8); await coup("agir", 60); await lire(); await tic(60); verif("la fleur de l'est rouvre sa porte de l'interieur", Etat.fait("fleur_e") and meca("porte_f").actif); await aller(48.4, 8, 0.5, 6.0); verif("et on ressort", h.global_position.x < 49.5)
	for z in [-40.0, -48.0, -52.0, -60.0, -66.0]:
		await partie("foret", Vector3(-65, 0, z), ["bloc"]); var t := 0
		while t < 700 and h == j.heros:
			h.e.dir = Vector2(-52.4 - h.global_position.x, -52 - h.global_position.z).limit_length(1.0).rotated(sin(t * 0.02) * 0.9); t += 1
			if t % 60 == 0: h.e.coup("saut")
			await tic(1)
		h = j.heros; h.e.dir = Vector2.ZERO; verif("la crique ne s'atteint pas a pied (z %.0f)" % z, not pres(-51.6, -52, 3.0))
	for x in [36.2, 35.0, 33.8]:
		await partie("foret", Vector3(40.4, 0, -33.2), ["bloc"]); await aller(38.4, -35.8, 0.4, 3.0); h.e.dir = Vector2(-1, -0.1); h.e.tenir_saut = true; h.e.coup("saut"); await attendre(func() -> bool: return h.global_position.x < x, 2.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(90); verif("pas de creux derriere la porte de l'Arbre-Mere (%.1f)" % h.global_position.y, h.au_sol and not (h.global_position.y < 1.6 and h.global_position.x > 33.2 and h.global_position.x < 36.0 and h.global_position.z < -35.2))
	await partie("foret", Vector3(-60, 0, 14), ["lianepont"], ["fleur_n", "fleur_s", "fleur_e"]); verif("trois fleurs sans avoir vu Nonna Seve : %s" % j.objectif(), j.objectif().contains("Arbre-Mère")); verif("et elle le sait", str(j.monde.region.parler(j.monde, meca("seve"))[0]).begins_with("Les trois"))
func e46() -> void: # une chose qui tombe sur Ougo ne l'enfonce pas dans le sol
	for id in ["scarabee", "bloc"]:
		var mal := 0
		for i in 12:
			await partie("foret", Vector3(-58 + i * 0.4, 0, 12 + i * 0.3), []); h.e.dir = Vector2(0.4 * (i % 3), 0); j.monde.creer_copie(id, h.global_position + Vector3(0.15 * (i % 4), 1.6 + i * 0.45, 0.1 * (i % 2)), 0.3 * i); await tic(120); h.e.dir = Vector2.ZERO; if h != j.heros or Etat.vie < Etat.vie_max or h.global_position.y < j.monde.hauteur(h.global_position.x, h.global_position.z) - 0.3: mal += 1; h = j.heros
		verif("%s : jamais enfonce (%d sur 12)" % [id, mal], mal == 0)
func e47() -> void: # vieilles parties, dialogues interrompus, affichage plein
	var mal := []; await partie("grotte", Vector3(0, 0, 45), ["bloc"], ["auroch", "salamandre"])
	for x in [70.5, 71.1, 71.7, 72.4]:
		for z in [-26.6, -25.0, -24.0, -22.0]:
			Etat.vie = 4; j.charger("vallee", Vector3(x, 0.05, z)); h = j.heros; h.bloque = false; await tic(40); var p0 := h.global_position; var loin := 0.0
			for a in 4:
				if h != j.heros: break
				h.e.dir = Vector2.from_angle(a * PI / 2); await tic(40)
				if h == j.heros: loin = maxf(loin, h.global_position.distance_to(p0))
			j.heros.e.dir = Vector2.ZERO; if h != j.heros or Etat.vie < 4 or loin < 1.2: mal.append([x, z, p0])
	verif("une vieille partie sauvee sous la porte de l'est repart libre %s" % [mal], mal.is_empty())
	await partie("vallee", Vector3(68, 0, -31), ["bloc"], ["auroch"]); h.global_position = Vector3(73.0, j.monde.hauteur(73.0, -28.0) + 0.3, -28.0); await tic(30); await aller(71.9, -24, 0.3, 3.0); h.e.dir = Vector2(-0.5, 0); await tic(200); h.e.dir = Vector2.ZERO; await tic(40); h = j.heros; debout("du haut du massif, on ne tombe plus derriere la porte (%s)" % h.global_position)
	await partie("vallee", Vector3(2.6, 0, 17.0), ["bloc"], ["voyage_foret_village"]); await tourner(2.6, 18.6); await coup("agir", 10); verif("un dialogue s'ouvre", not j.hud.lignes.is_empty() and h.bloque); j.pause(); j.fermer(); verif("apres la pause, Ougo ecoute encore", h.bloque and not j.hud.lignes.is_empty()); await lire(); await tic(5); verif("puis il est libre", not h.bloque)
	await tourner(2.6, 18.6); await coup("agir", 10); j.pause(); j.voyager(); j.hud.menu.l[0][1].call(); await tic(180); h = j.heros; verif("voyager ferme le dialogue", j.monde.nom == "foret" and j.hud.lignes.is_empty() and not h.bloque)
	var v := SubViewport.new(); v.size = Vector2i(1600, 900); add_child(v); j.hud.reparent(v)
	for nb in [4, 8, 9, 13, 17, 24, 32]:
		Etat.connus = Array(Empreintes.TOUT.keys().slice(0, nb), TYPE_STRING, "", null) if Etat.connus.is_typed() else Empreintes.TOUT.keys().slice(0, nb); j.hud.ecran = "roue"; j.hud.queue_redraw(); await tic(6); var r0: Rect2 = j.hud.zones[0]; var r1: Rect2 = j.hud.zones[-1]; verif("roue a %d empreintes : dans l'ecran (%.0f a %.0f)" % [nb, r0.position.y, r1.end.y], r0.position.y > 88.0 and r1.end.y < 760.0)
	for id in Empreintes.TOUT: var l: float = j.hud.police.get_string_size(Empreintes.TOUT[id].aide, 0, -1, 23).x; verif("aide de %s : %.0f" % [id, l], l < 1150.0) if l >= 1150.0 else null
	j.hud.ecran = ""; j.hud.reparent(j.couche)

# ------------------------------------------------------------ la Toundra
func stop() -> void: # Ougo s'arrete vraiment, meme sur la glace
	h.e.dir = Vector2.ZERO; h.velocity = Vector3.ZERO; await tic(4)
func pousser(dx: float, dz: float) -> void: # peint un glacon devant et le lance dans cette direction
	choisir("glacon"); h.corps.rotation.y = atan2(dx, dz); await tic(3); await coup("peindre", 25); var g: ObjetToundra = h.copies[-1] if not h.copies.is_empty() else null
	h.e.dir = Vector2(dx, dz).normalized(); await attendre(func() -> bool: return not is_instance_valid(g) or g.vit > 5.0, 1.5); await stop()
func radeaux(x: float, fin: float) -> int: # vers le nord, de glacon en glacon
	var n := 0; choisir("glacon")
	for i in 30:
		if not is_instance_valid(h): h = j.heros
		if h.global_position.z < fin: break
		if OS.has_environment("TRACE"): print("   . ", i, " ", h.global_position.snappedf(0.01), " vie ", Etat.vie, " sol ", snappedf(j.monde.hauteur(h.global_position.x, h.global_position.z), 0.01), " au_sol ", h.au_sol, " plaques ", h.copies.map(func(o): return o.global_position.snappedf(0.1)))
		var z := h.global_position.z; await tourner(x, z - 20)
		if j.monde.hauteur(x, z - 0.7) > j.monde.eau + 0.2 and j.monde.hauteur(x, z) > j.monde.eau: await aller(x, z - 0.5, 0.2, 1.0)
		elif j.monde.hauteur(x, z - 1.6) < j.monde.eau - 0.5 and j.monde.hauteur(x, z - 3.3) < j.monde.eau: n += 1; await coup("peindre", 25); var g: Node3D = h.copies[-1]; await aller(g.global_position.x, g.global_position.z, 0.25, 2.0)
		else: await sauter_vers(x, z - 5)
	return n
func devaler(fin_: Callable, s: float, cap_x: float) -> bool: # Ougo est assis : il garde le milieu de la piste
	for i in int(s * 90):
		if fin_.call(): h.e.dir = Vector2.ZERO; return true
		if h.monture and i % 15 == 0 and OS.has_environment("TRACE"): print("   . luge ", h.monture.global_position.snappedf(0.01), " vit ", snappedf(h.monture.vit, 0.1), " cap ", snappedf(h.monture.cap, 0.01), " sol ", h.monture.is_on_floor(), " mur ", h.monture.is_on_wall(), " n ", h.monture.haut_n.snappedf(0.01))
		if h.monture: h.e.dir = Vector2(clampf((cap_x - h.global_position.x) * 0.5, -0.5, 0.5), sens_piste).normalized()
		await tic(1)
	h.e.dir = Vector2.ZERO; return false
var sens_piste := 1.0
func embarquer() -> bool: # peint le traineau et marche dessus
	await coup("peindre", 12); if h.copies.is_empty(): return false
	var s: Node3D = h.copies[-1]; h.e.dir = Vector2(s.global_position.x - h.global_position.x, s.global_position.z - h.global_position.z).normalized(); await attendre(func() -> bool: return h.monture != null or Vector2(s.global_position.x - h.global_position.x, s.global_position.z - h.global_position.z).length() < 0.35, 2.0); h.e.dir = Vector2.ZERO
	return await attendre(func() -> bool: return h.monture != null, 2.0)
func e48() -> void: # la porte de la toundra, la riviere, Moufleville
	await partie("vallee", Vector3(-27, 0, -31), ["bloc"], ["auroch", "salamandre", "vu_marais", "vu_foret"]); verif("fermee avant le Cerf", meca("porte_toundra").invite() == "Regarder la porte")
	Etat.faire("cerf"); await tic(5); verif("l'objectif parle de la toundra : %s" % j.objectif(), "toundra" in j.objectif()); await aller(-29.6, -46); await aller(-35, -60); verif("on arrive a pied devant la porte", await aller(-36, -68.6)); await coup("agir", 160); h = j.heros; verif("on arrive dans la Toundra", j.monde.nom == "toundra" and h.global_position.z > 60 and h.au_sol)
	h.bloque = false; await aller(2.6, 53.4); await tourner(4.2, 53.4); await coup("agir", 200); await lire(); verif("glacon appris", Etat.connus.has("glacon")); j.hud.ecran = ""; h.bloque = false; await aller(0, 51); var v0 := Etat.vie; var n := await radeaux(0, 38.0); verif("la riviere se passe en %d glacons (vie %d)" % [n, Etat.vie], h.global_position.z < 38.5 and Etat.vie == v0 and n <= 5)
	await aller(0, 24); await aller(1.6, 20.0); await tourner(2.8, 18.8); await coup("agir", 10); await lire(); verif("Mama Givre a parle", Etat.fait("vu_givre")); await aller(0.4, 20.6); verif("feu du village a memoriser", Etat.connus.has("feu") or meca_src("feu") != null)
	for q in [[-3.2, 15.0, -4.0, 13.4], [-6.0, 22.8, -7.0, 24.0]]: await aller(q[0], q[1], 0.3, 5.0); await tourner(q[2], q[3]); await coup("agir", 10); verif("il repond", not j.hud.lignes.is_empty()); await lire()
func meca_src(id: String) -> Node:
	for x in j.monde.get_children(): if x is Mecanisme and x.id == id and x.g == "source": return x
	return null
func e49() -> void: # le lac Miroir : deux cloches, le Cristal vert
	await partie("toundra", Vector3(-24, 0, 14), ["bloc", "glacon"], ["vu_givre"]); verif("on marche jusqu'au lac", await aller(-42, 13.0, 0.6)); await stop(); verif("Ougo est sur la glace", j.monde.sur_glace(h.global_position))
	h.e.dir = Vector2(1, 0); await tic(60); h.e.dir = Vector2.ZERO; var v1 := h.velocity.length(); await tic(45); verif("la glace glisse (%.1f puis %.1f)" % [v1, h.velocity.length()], v1 > 3.0 and h.velocity.length() > 1.5); await stop(); await aller(-42, 12.0, 0.25); await stop()
	await pousser(0, -1); verif("la premiere cloche sonne", await attendre(func() -> bool: return Etat.fait("cloche_a"), 5.0)); await tic(30); verif("la porte attend l'autre", not meca("porte_lac").actif)
	h.global_position = Vector3(-54, 0.1, 9.0); h.velocity = Vector3.ZERO; await tic(20); verif("la glace fine tient un instant", h.global_position.y > -0.2); await tic(60); verif("puis elle casse sous Ougo", h.global_position.y < -0.2 or Etat.vie < 4 or h.sur.distance_to(h.global_position) < 0.6); await tic(60); Etat.vie = 4
	h.global_position = Vector3(-51.6, 0.1, 15.3); h.velocity = Vector3.ZERO; await tic(20); await tourner(-54, 13.3); var vi: MecaToundra = null
	for x in get_tree().get_nodes_in_group("virage"): if Vector2(x.global_position.x + 54, x.global_position.z - 13.3).length() < 1: vi = x
	verif("le mur courbe se tourne", h.proche == vi); verif("il part de travers", vi.sortie(Vector3(-1, 0, 0)) != Vector3(0, 0, -1)); await coup("agir", 40); await coup("agir", 40); verif("tourne deux fois, il renvoie vers le canal %s" % vi.sortie(Vector3(-1, 0, 0)), vi.sortie(Vector3(-1, 0, 0)).z < -0.9)
	h.global_position = Vector3(-46, 0.1, 13.6); h.velocity = Vector3.ZERO; await tic(20); await pousser(-1, 0); verif("la cloche du canal sonne", await attendre(func() -> bool: return Etat.fait("cloche_b"), 9.0)); await tic(90); verif("la porte de glace s'ouvre", meca("porte_lac").actif)
	await aller(-50, 16.6, 0.5); await aller(-58, 16.6, 0.5); await aller(-60.5, 14, 0.4); verif("on entre", await aller(-67.6, 14, 0.4)); await tourner(-70, 14); await coup("agir", 150); await lire(); verif("le Cristal vert est reveille", Etat.fait("cristal_v")); await tic(200); verif("un ruban dans le ciel", j.monde.aurore.x > 0.9)
func e50() -> void: # le col des Grands Souffles, la chouette, le Cristal rose
	await partie("toundra", Vector3(-5, 0, -5), ["bloc", "feu"], ["vu_givre"]); var w: MecaToundra = null
	for x in get_tree().get_nodes_in_group("vents"): w = x
	h.global_position = Vector3(-15.2, 0.1, -19.6); await tic(10); await attendre(func() -> bool: return w.force() > 0.9, 6.0); var p0 := h.global_position; await tic(60); verif("la rafale pousse Ougo (%.1f m)" % p0.distance_to(h.global_position), p0.distance_to(h.global_position) > 2.0)
	h.global_position = Vector3(-10.9, 0.1, -16.2); await attendre(func() -> bool: return w.force() < 0.05, 6.0); h.velocity = Vector3.ZERO; await attendre(func() -> bool: return w.force() > 0.9, 6.0); p0 = h.global_position; await tic(100); verif("derriere l'abri, rien (%.2f m)" % p0.distance_to(h.global_position), p0.distance_to(h.global_position) < 0.4)
	h.global_position = Vector3(-6, 0.1, -7.6); await tic(10); var t0 := Time.get_ticks_msec(); var fini := await gravir(w, [[-10.9, -16.2], [-13.4, -15.6, -14.6, -18.4, -17.5, -22.8], [-20.0, -21.6, -21.4, -25.0, -23.6, -31.8]]); verif("on remonte le col jusqu'au mur de glace, un bloc pour s'abriter", fini)
	# le feu nu s'eteint, le feu abrite fait fondre
	await aller(-24.6, -34.0, 0.4, 3.0); choisir("feu"); await tourner(-21.2, -36.4); await coup("peindre", 20); var f: Node3D = h.copies[-1]; verif("le vent eteint un feu sans abri", await attendre(func() -> bool: return not is_instance_valid(f) or f.mort, 8.0)); verif("le mur est encore la", not Etat.fait("mur_col"))
	h.tout_effacer(); await tic(10); var fx := Vector3(-22.6, 0, -34.9); var bl: Node3D = j.monde.creer_copie("bloc", fx - w.global_basis.z * 1.7, 0.56); h.copies.append(bl); var fe: Node3D = j.monde.creer_copie("feu", fx, 0.0); h.copies.append(fe); verif("abrite par un bloc, le feu fait fondre le mur", await attendre(func() -> bool: return Etat.fait("mur_col"), 12.0)); h.tout_effacer(); await tic(30)
	h.global_position = Vector3(-17.6, 0.1, -38.2); await tic(20); await aller(-16.0, -39.0, 0.3, 3.0); await tourner(-14.6, -40.0); await coup("agir", 200); await lire(); verif("chouette apprise", Etat.connus.has("chouette")); j.hud.ecran = ""; h.bloque = false
	h.global_position = Vector3(-30.2, 0.1, -39.8); verif("on finit le col", await gravir(w, [[-28.4, -41.4, -29.6, -43.6, -34.4, -48.6]])); await aller(-36, -54, 0.4); verif("on marche jusqu'a la rive", await aller(-40.2, -57.6, 0.4)); verif("l'objectif suit", "Cristaux" in j.objectif())
	verif("la chouette porte Ougo sur le rocher", await voler(-53, -58.6)); verif("il est sur le rocher %s" % h.global_position, h.global_position.y > 3.4); await aller(-53.0, -58.4, 0.3, 3.0); await tourner(-54.6, -60.2); await coup("agir", 150); await lire(); verif("le Cristal rose est reveille", Etat.fait("cristal_r")); await tic(20); await aller(-51.8, -56.8, 0.4, 3.0); await tourner(-51, -56); await coup("agir", 120); await lire(); verif("l'oeuf du rocher", Etat.fait("oeuf_col"))
	verif("on repart du rocher sans rester coince", await voler(-40, -56) or h.global_position.y > -0.5)
func gravir(w: MecaToundra, l: Array) -> bool: # d'abri en abri : on avance au calme, on peint un bloc si la rafale arrive avant l'abri
	for q in l:
		var et := 0
		for essai in 8:
			if pres(q[-2], q[-1], 0.7): break
			await attendre(func() -> bool: return w.force() <= 0.0 and fmod(w.t, 4.9) < 0.4, 8.0); h.tout_effacer(); var fin_ := false
			for i in 195:
				var d := Vector2(q[et] - h.global_position.x, q[et + 1] - h.global_position.z)
				if d.length() < 0.45:
					et += 2; if et >= q.size(): fin_ = true; break
					continue
				h.e.dir = d.normalized(); await tic(1)
			h.e.dir = Vector2.ZERO; if fin_: break
			choisir("bloc"); var a := -w.global_basis.z; h.corps.rotation.y = atan2(a.x, a.z); await coup("peindre", 10)
		if not pres(q[-2], q[-1], 0.9): return false
	return true
func voler(x: float, z: float) -> bool: # peint la chouette, s'y pend, se laisse porter
	choisir("chouette"); h.tout_effacer(); await tic(4); await tourner(x, z); await coup("peindre", 12); await coup("liane", 6); if h.lie == null: return false
	await coup("inverse", 6); return await attendre(func() -> bool: return h.lie == null and h.au_sol, 9.0)
func e51() -> void: # la Grande Glissade, le saut, le mur de neige, le Cristal bleu
	await partie("toundra", Vector3(20, 0, -14), ["bloc"], ["vu_givre"]); await aller(28, -24.5, 0.5); verif("le sentier se grimpe a pied", await aller(43, -57, 0.6, 24.0)); await aller(51.2, -59.4, 0.3); await tourner(52.6, -60.6); await coup("agir", 200); await lire(); verif("traineau appris", Etat.connus.has("traineau")); j.hud.ecran = ""; h.bloque = false
	await aller(56, -57.6, 0.3); await tourner(56, -40); choisir("traineau"); await embarquer(); verif("il s'assoit", h.monture != null); sens_piste = 1.0; var vmax := [0.0]; var arrive := func() -> bool:
		if h.monture: vmax[0] = maxf(vmax[0], h.monture.vit)
		return Etat.fait("mur_neige") or h.monture == null
	var bout := await devaler(arrive, 20.0, 56.0); verif("du sommet au mur de neige, d'une traite (%.1f m/s, %s)" % [vmax[0], h.global_position], bout and Etat.fait("mur_neige")); await attendre(func() -> bool: return h.monture == null, 8.0); await tic(20)
	verif("dans le creux", h.global_position.z > 27 and absf(h.global_position.y - 4.2) < 0.7); h.tout_effacer(); await aller(56.4, 38.0, 0.4); await tourner(57.6, 41); await coup("agir", 150); await lire(); verif("le Cristal bleu est reveille", Etat.fait("cristal_b")); await aller(52, 38, 0.4); verif("on ressort par le balcon", await aller(37.5, 38, 0.6)); await tic(40); verif("en bas, sans mal", h.au_sol and h.global_position.y < 0.8 and Etat.vie == 4)
	# arrive sans elan : on repart du haut du palier
	Etat.neuf(); await partie("toundra", Vector3(56, 7.6, 8.4), ["bloc", "traineau"], ["vu_givre"]); choisir("traineau"); await tourner(56, 20); await embarquer(); await devaler(func() -> bool: return Etat.fait("mur_neige") or h.monture == null, 12.0, 56.0); verif("depuis le palier, l'elan suffit", Etat.fait("mur_neige"))
	# course
	await partie("toundra", Vector3(58.7, 17.6, -60.3), ["bloc", "traineau"], ["vu_givre"]); await tourner(59.6, -61.6); await coup("agir", 6); verif("la course part", meca("course_t").rang == 0); await aller(56, -57.6, 0.3, 2.0); choisir("traineau"); await tourner(56, -40); await embarquer(); var ct: Node = meca("course_t")
	for i in 900:
		if ct.rang < 0: break
		if h.monture: var c: Vector3 = ct.d.pts[ct.rang]; h.e.dir = Vector2(c.x - h.global_position.x, c.z - h.global_position.z).normalized()
		await tic(1)
	verif("la course se gagne", Etat.fait("course_t")); h.e.dir = Vector2.ZERO
func e52() -> void: # carillon, etang, Roulaneiges, mammoutons
	await partie("toundra", Vector3(12, 0, -24), ["bloc", "glacon", "feu"], ["vu_givre"]); await aller(9.4, -32.6, 0.4); await stop(); await tourner(12, -34); await coup("agir", 40); h.global_position = Vector3(22, 0.1, -31.6); h.velocity = Vector3.ZERO; await tic(15); await tourner(22, -34)
	for i in 3: await coup("agir", 40)
	h.global_position = Vector3(12, 0.1, -26.5); h.velocity = Vector3.ZERO; await tic(15); await pousser(0, -1); verif("le carillon sonne en une poussee", await attendre(func() -> bool: return Etat.fait("cloche_c"), 9.0)); h.tout_effacer(); await aller(5.6, -30, 0.5); await stop(); await aller(5.6, -36.6, 0.4); await tourner(4.6, -37.6); await coup("agir", 120); await lire(); verif("l'oeuf du carillon", Etat.fait("oeuf_carillon"))
	h.global_position = Vector3(-46, 0.3, 73.0 - 0.6); await tic(20); h.global_position.z = 72.2; await tic(10); await radeaux(-46, 64.0); verif("l'ile de l'etang s'atteint en glacons %s" % h.global_position, pres(-46, 62, 2.6)); h.tout_effacer(); await aller(-45.2, 63.4, 0.3, 3.0); await tourner(-46, 62); await coup("agir", 120); await lire(); verif("l'oeuf de l'etang", Etat.fait("oeuf_etang"))
	h.global_position = Vector3(30, 0.2, 22); h.tout_effacer(); Etat.vie = 4; await tic(20); choisir("bloc"); var t := 0
	while not Etat.fait("camp_t") and t < 40:
		t += 1; var b: Node3D = null; var s := 99.0
		for x in get_tree().get_nodes_in_group("ennemis"): if x.global_position.distance_to(h.global_position) < s: s = x.global_position.distance_to(h.global_position); b = x
		if b == null: break
		await tourner(b.global_position.x, b.global_position.z); await coup("peindre", 60); if s > 9.0: h.e.dir = Vector2(b.global_position.x - h.global_position.x, b.global_position.z - h.global_position.z).normalized(); await tic(30); h.e.dir = Vector2.ZERO
	verif("les Roulaneiges eclatent contre un bloc (vie %d, %d blocs)" % [Etat.vie, t], Etat.fait("camp_t") and Etat.vie > 0)
	for g in [["gele_1", 25.6, 63.6], ["gele_2", -62, 34], ["gele_3", 36, -5], ["gele_4", -39.0, -50.6], ["gele_5", 64, 62.6]]:
		var x: Node3D = meca(g[0]); h.tout_effacer(); h.global_position = Vector3(g[1], j.monde.hauteur(g[1], g[2]) + 0.1, g[2]); await tic(15); choisir("feu"); await tourner(x.global_position.x, x.global_position.z); await coup("peindre", 20); verif("%s fond" % g[0], await attendre(func() -> bool: return Etat.fait(g[0]), 6.0))
	h.tout_effacer(); h.global_position = Vector3(-6, 0.1, 22.8); await tic(20); var vm := Etat.vie_max; await tourner(-7, 24); await coup("agir", 10); await lire(); verif("Flocon donne une flamme", Etat.vie_max == vm + 1); await tic(60); verif("ils sont tous dans l'enclos", get_tree().get_nodes_in_group("interactif").size() > 0 and meca_g("enclos").petits.size() == 6)
func meca_g(g: String) -> Node:
	for x in j.monde.get_children(): if x is Mecanisme and x.g == g: return x
	return null
func e53() -> void: # le Grand Sommeil
	await partie("toundra", Vector3(14, 0, -60), ["bloc", "glacon", "traineau", "chouette", "feu"], ["vu_givre", "cristal_v", "cristal_r"]); await aller(14, -62.8, 0.4, 3.0); verif("le glacier attend le troisieme cristal", meca("porte_glacier").invite() == "Regarder la porte"); Etat.faire("cristal_b"); await tic(10); await coup("agir", 160); h = j.heros; verif("on entre dans le glacier", j.monde.nom == "glacier"); h.bloque = false
	await aller(0, 29, 0.4); await stop(); await aller(2.4, 21.6, 0.5); await stop(); await tourner(-0.5, 20); for i in 3: await coup("agir", 40)
	await aller(3.4, 25, 0.5); await aller(-0.5, 27.0, 0.3); await stop(); await pousser(0, -1)
	for i in 12: await tic(20); if OS.has_environment("TRACE") and not h.copies.is_empty(): print("   . glacon ", h.copies[0].global_position, " ", h.copies[0].vit, " ", h.copies[0].sens)
	verif("la cloche du glacier sonne", await attendre(func() -> bool: return Etat.fait("cloche_g"), 8.0)); await tic(90); h.tout_effacer()
	await aller(3.6, 24, 0.5); await aller(8, 20, 0.4); verif("la porte est ouverte", await aller(15, 20, 0.4)); verif("on monte la pente", await aller(35, 33, 0.6)); await aller(36, 31.8, 0.3); choisir("traineau"); await tourner(36, 10); await embarquer(); sens_piste = -1.0
	await devaler(func() -> bool: return Etat.fait("mur_neige_g") or h.monture == null, 14.0, 36.0); verif("la piste, le saut, le mur de neige %s" % h.global_position, Etat.fait("mur_neige_g")); await attendre(func() -> bool: return h.monture == null, 8.0); await tic(20); h.tout_effacer()
	await aller(36, -32.6, 0.3); await tourner(36, -45); choisir("bloc"); await coup("peindre", 25); choisir("chouette"); await tic(4); await coup("peindre", 10); verif("la chouette est au-dessus du bloc", h.copies.size() == 2 and h.copies[-1].global_position.y > 1.5)
	verif("la chouette pose le bloc sur la dalle", await attendre(func() -> bool: return Etat.fait("porte_g3") or meca("dg").actif, 10.0)); await tic(90); await aller(30, -34, 0.5); verif("on marche vers le lac", await aller(12, -34, 0.5))
func e54() -> void: # le Mammouth Endormi
	await partie("glacier", Vector3(10.5, 0, -34), ["bloc", "glacon"], ["cristal_v", "cristal_r", "cristal_b", "cloche_g", "porte_g1", "mur_neige_g", "porte_g3"]); var b: Mammouth = j.monde.boss; Etat.vie = 12; Etat.vie_max = 12; await aller(4.5, -34, 0.5); await stop(); verif("il se met a marcher", await attendre(func() -> bool: return b.etat == "marche", 3.0))
	choisir("bloc"); await tourner(b.global_position.x, b.global_position.z); await coup("peindre", 10); await attendre(func() -> bool: return b.etat == "souffle" and b.rafale() > 0.9, 8.0); var p0 := h.global_position; await tic(100); verif("derriere un bloc, le souffle passe (%.2f m)" % p0.distance_to(h.global_position), p0.distance_to(h.global_position) < 0.8); h.tout_effacer()
	for c in 3:
		var ok := false; var blesse := Etat.vie
		for essai in 50:
			if b.etat == "assis": ok = true; break
			var v := b.global_position - h.global_position; v.y = 0.0
			if OS.has_environment("TRACE"): print("   . ", essai, " ", b.etat, " a ", snappedf(v.length(), 0.1), " m, ougo ", h.global_position.snappedf(0.1), " vie ", Etat.vie, " glacons ", h.copies.map(func(o): return [o.global_position.snappedf(0.1), snappedf(o.vit, 0.1)]), " ennemis ", get_tree().get_nodes_in_group("ennemis").size())
			if b.etat == "marche" and v.length() < 10.0 and v.length() > 4.2: h.tout_effacer(); await pousser(v.x, v.z); await tic(50)
			elif b.etat in ["inspire", "souffle"] and v.length() > 3.4: # un bloc coupe le souffle
				h.tout_effacer(); choisir("bloc"); await tourner(b.global_position.x, b.global_position.z); await coup("peindre", 10); await attendre(func() -> bool: return not b.etat in ["inspire", "souffle"], 4.5)
			elif v.length() < 4.5: # il s'ecarte, et le long du mur il contourne
				var fuite := Vector2(-v.x, -v.z).normalized().rotated(0.5); var dedans := Vector2(b.centre.x - h.global_position.x, b.centre.z - h.global_position.z)
				if dedans.length() > 11.0: fuite = Vector2(v.z, -v.x).normalized(); fuite *= signf(fuite.dot(dedans))
				h.e.dir = (fuite + dedans * 0.02).normalized(); await tic(40); h.e.dir = Vector2.ZERO
			elif v.length() >= 10.0: h.e.dir = Vector2(v.x, v.z).normalized(); await tic(30); h.e.dir = Vector2.ZERO
			else: await tic(20)
			if h != j.heros or not is_instance_valid(h): break
		verif("coup %d : un glacon le fait tomber (vie %d puis %d)" % [c + 1, blesse, Etat.vie], ok); if not ok: return
		await aller(b.global_position.x, b.global_position.z, 2.6, 7.0); await tourner(b.global_position.x, b.global_position.z); await coup("agir", 30); verif("main posee", b.coups == c + 1)
	await tic(520); await lire(); await tic(200); h = j.heros; verif("retour dehors, au nord", j.monde.nom == "toundra" and Etat.fait("mammouth")); verif("objectif de fin : la porte suivante", "sud-est" in j.objectif())
func e55() -> void: # ce que permettent les empreintes de la toundra, et leurs limites
	await partie("toundra", Vector3(-42, 0, 14), ["bloc", "glacon", "feu", "traineau", "chouette", "tambour"], ["vu_givre"]); await pousser(1, 0); var g: ObjetToundra = h.copies[0]; await attendre(func() -> bool: return g.vit == 0.0, 6.0); verif("sorti du lac, il s'arrete bientot (%.1f m)" % (g.global_position.x + 23), g.global_position.x > -24.5 and g.global_position.x < -19.0)
	h.tout_effacer(); await stop(); choisir("glacon"); await tourner(-42, 20); await coup("peindre", 25); g = h.copies[0]; var f: Node3D = j.monde.creer_copie("feu", g.global_position + Vector3(1.2, 0, 0), 0.0); h.copies.append(f); verif("pres d'un feu, le glacon fond", await attendre(func() -> bool: return not is_instance_valid(g) or g.mort, 6.0)); h.tout_effacer()
	await partie("toundra", Vector3(0, 0, 50.4), ["bloc", "glacon", "traineau", "chouette"], ["vu_givre"]); choisir("traineau"); await tourner(0, 40); await embarquer(); h.e.dir = Vector2(0, -1); await attendre(func() -> bool: return h.monture == null, 6.0); h.e.dir = Vector2.ZERO; await tic(60); h = j.heros; verif("le traineau coule, Ougo revient sur la rive (vie %d)" % Etat.vie, h.au_sol and await aller(0, 51, 0.6, 5.0))
	await partie("toundra", Vector3(0, 0, 36), ["bloc", "traineau", "chouette", "glacon"], ["vu_givre"]); choisir("traineau"); await tourner(0, 30); await embarquer(); await tic(40); var y0 := h.global_position.y; await coup("saut", 8); verif("on saute du traineau", h.monture == null and h.global_position.y > y0); await attendre(func() -> bool: return h.au_sol, 3.0); await tic(30); h.tout_effacer(); await tic(20); debout("et on retombe debout")
	var s0 := h.global_position; choisir("chouette"); await tourner(0, 10); await coup("peindre", 12); verif("sans rien sous elle, la chouette attend", h.copies.size() == 1 and h.copies[0].etat == "guette"); h.tout_effacer(); choisir("bloc"); await coup("peindre", 25); choisir("chouette"); await tic(4); await coup("peindre", 10); var bl: Node3D = h.copies[0]; await tic(60); h.tout_effacer(); await tic(10); verif("tout effacer en plein vol", h.copies.is_empty() and s0.distance_to(h.global_position) < 0.5)
	for i in 12: h.e.coup(["liane", "peindre", "inverse", "saut", "peindre", "effacer"][i % 6]); await tic(7)
	await tic(120); debout("n'importe quel ordre de boutons, Ougo reste debout")
func manette(b: int) -> void: # un vrai appui sur la manette
	for p in [true, false]: var ev := InputEventJoypadButton.new(); ev.button_index = b; ev.pressed = p; j._input(ev)
	await tic(3)
func e56() -> void: # fermer la fenetre, recommencer, manette dans les menus
	await partie("arbre", Vector3(0, 0, 40), ["bloc", "feu"], ["auroch", "salamandre", "camp_a"]); Etat.ambres = 7; j.auto = false; get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST); Etat.neuf(); verif("fermer la fenetre sauve la partie", Etat.charger() and Etat.ambres == 7 and Etat.fait("camp_a") and Etat.region == "arbre")
	j.titre(); h = j.heros; await tic(5); var noms: Array = j.hud.menu.l.map(func(q: Array) -> Variant: return q[0]); verif("titre : Continuer d'abord %s" % [noms], noms[0] == "Continuer" and noms[1] == "Nouvelle partie")
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST); Etat.neuf(); verif("fermer au titre ne touche pas a la partie", Etat.charger() and Etat.ambres == 7); j.hud.menu.l[1][1].call(); h = j.heros; await tic(3); verif("Nouvelle partie prend une place libre", j.joue and Etat.place == 2 and Etat.ambres == 0); j.titre(); h = j.heros; await tic(3); Etat.place = 1; verif("la premiere partie est intacte", Etat.charger() and Etat.ambres == 7)
	j.hud.menu.l[0][1].call(); h = j.heros; await tic(10); verif("on continue", j.joue and j.monde.nom == "arbre"); j.pause(); await tic(3); var s0: int = j.hud.sel; await manette(JOY_BUTTON_DPAD_DOWN); verif("la croix descend dans le menu", j.hud.sel == s0 + 1); await manette(JOY_BUTTON_DPAD_UP); verif("la croix remonte, sans fermer", j.hud.sel == s0 and j.hud.ecran == "menu"); j.commandes(); await tic(3); verif("la page donne les boutons de la manette", "RT" in str(j.hud.menu.l)); j._retour(); await manette(JOY_BUTTON_B); verif("B ferme la pause", j.hud.ecran == "" and not get_tree().paused); await manette(JOY_BUTTON_DPAD_UP); verif("en jeu, la croix ouvre les empreintes", j.hud.ecran == "roue"); j.fermer(); j.manette = false; j.auto = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for q in [[["auroch"], "vu_marais"], [["auroch", "vu_marais"], "marais"], [["auroch", "vu_marais", "salamandre"], "forêt"], [["auroch", "vu_marais", "salamandre", "vu_foret"], "forêt"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf"], "toundra"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra"], "toundra"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth"], "volcan"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan"], "volcan"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron"], "désert"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert"], "désert"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine"], "falaises"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises"], "falaises"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent"], "archipel"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel"], "mer"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine"], "nord-est"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine", "vu_plateau"], "Géants"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine", "vu_plateau", "geants"], "nord"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine", "vu_plateau", "geants", "vu_coeur"], "Blanc"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine", "vu_plateau", "geants", "vu_coeur", "blanc"], "œufs"], [["auroch", "vu_marais", "salamandre", "vu_foret", "cerf", "vu_toundra", "mammouth", "vu_volcan", "ronron", "vu_desert", "reine", "vu_falaises", "auvent", "vu_archipel", "baleine", "vu_plateau", "geants"], "nord"]]:
		await partie("vallee", Vector3(0, 0, 20), ["bloc"], q[0]); verif("vallee, apres %d etapes : %s" % [q[0].size(), j.objectif()], q[1] in j.objectif() or q[1] == "vu_marais" and "ouest" in j.objectif())
	for q in [[[], "Il te manque 3 Mains", ""], [["main_rouge", "main_bleue"], "Plus qu'une Main", "Ptéroplume"], [["main_rouge", "main_bleue", "main_jaune"], "File", ""]]:
		await partie("vallee", Vector3(0, 0, 20), ["bloc"], q[0] + ["vu_meme"]); var l: Array = j.monde.region.parler(j.monde, meca("meme")); verif("Meme Silex : %s" % [l], l[0].contains(q[1]) and (q[2] == "" or l[1].contains(q[2])) and l.size() == (1 if q[0].size() == 3 else 2))
func stick(ap: int, ax: int, v: float) -> void: # un vrai mouvement de joystick, sur la manette numero ap
	var ev := InputEventJoypadMotion.new(); ev.device = ap; ev.axis = ax; ev.axis_value = v; Input.parse_input_event(ev); await tic(2)
func e57() -> void: # le joystick droit bouge la camera, quelle que soit la manette
	await partie("vallee", Vector3(0, 0, 20), ["bloc"], ["vu_meme"]); j.auto = false; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for ap in [0, 1, 3]:
		var l0 := j.lacet; var p0 := h.global_position; await stick(ap, JOY_AXIS_RIGHT_X, 1.0); await tic(60); await stick(ap, JOY_AXIS_RIGHT_X, 0.0); var l1 := j.lacet; await tic(30); verif("manette %d : a droite, la camera tourne (%.2f)" % [ap, l1 - l0], l1 - l0 < -0.8 and absf(j.lacet - l1) < 0.02 and h.global_position.distance_to(p0) < 0.1)
		var t0 := j.tangage; await stick(ap, JOY_AXIS_RIGHT_Y, 1.0); await tic(40); await stick(ap, JOY_AXIS_RIGHT_Y, 0.0); var t1 := j.tangage; await stick(ap, JOY_AXIS_RIGHT_Y, -1.0); await tic(80); await stick(ap, JOY_AXIS_RIGHT_Y, 0.0); verif("manette %d : elle monte et descend (%.2f, %.2f, %.2f)" % [ap, t0, t1, j.tangage], absf(t1 - t0) > 0.3 and (j.tangage - t1) * (t1 - t0) < 0.0); j.tangage = -0.62
	j.auto = true

func evade() -> bool: # Ougo peut-il quitter un cercle de 1,6 m ?
	var p0 := h.global_position; h.e.tenir_saut = true; var ok := false
	for k in 10:
		var a := k * PI / 5.0 + 0.1
		for i in 12:
			h.e.dir = Vector2(sin(a), cos(a)); if i % 2 == 0: h.e.coup("saut")
			await tic(12); if h != j.heros or not is_instance_valid(h): h = j.heros; return true
			if Vector2(h.global_position.x - p0.x, h.global_position.z - p0.z).length() > 1.6 or h.global_position.distance_to(p0) > 3.0: ok = true; break
		if ok: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; return ok
func e58() -> void: # tomber derriere une grande porte n'enferme pas Ougo
	for basse in [true, false]:
		for x in [-9.2, -8.4, -7.4, -6.6]:
			await partie("marais", Vector3(-8, 3.0, -5), ["tambour", "bloc"]); j.monde.maree_vite(basse); h.global_position = Vector3(x, 3.3, -5); await tic(30); h.e.dir = Vector2(0, 1); await tic(120); h.e.dir = Vector2.ZERO; await tic(50); var p := h.global_position; verif("gueule, maree %s, x %.1f : libre (%s)" % ["basse" if basse else "haute", x, p.snappedf(0.1)], await evade())
	for c in [["foret", "porte_mere"], ["toundra", "porte_glacier"], ["vallee", "grotte"], ["vallee", "porte_marais"], ["vallee", "porte_foret"], ["vallee", "porte_toundra"], ["marais", "retour_vallee"], ["foret", "retour_vallee_f"], ["toundra", "retour_vallee_t"]]:
		await porte_sure(c[0], c[1])
func porte_sure(reg: String, id: String) -> void: # tomber derriere une porte ne coince personne
	await partie(reg, Monde.donnees(reg).depart, []); var q: Mecanisme = meca(id); var pris := []
	for x in [-2.6, -1.4, 0.0, 1.4, 2.6]:
		for z in [-0.8, -1.5, -2.3, -3.2]:
			var p := q.to_global(Vector3(x, 0, z)); p.y = maxf(q.global_position.y + 7.4, j.monde.hauteur(p.x, p.z) + 0.3); Etat.vie = 4; h.global_position = p; h.velocity = Vector3.ZERO; await tic(75)
			if not is_instance_valid(h): h = j.heros; continue
			if h.global_position.y > q.global_position.y + 5.0: continue
			var o := h.global_position; if not await evade(): pris.append([x, z, o.snappedf(0.1)])
	verif("%s, porte %s : personne de coince %s" % [reg, id, pris], pris.is_empty())
func e59() -> void: # le tambour et la liane ne remplacent pas les enigmes
	for c in [["fissure", Vector3(-42, 0, 13), 13.0], ["ronces", Vector3(42, 0, 10), 10.0]]:
		var s := signf(c[1].x); await partie("vallee", c[1], ["tambour"]); await aller(s * 43.4, c[2], 0.2, 3.0); await tourner(s * 50, c[2]); await coup("peindre", 30); var b: Node3D = h.copies[0]; await aller(b.global_position.x - s * 1.6, c[2], 0.2, 2.0); await bondir(b.global_position.x, b.global_position.z); h.e.tenir_saut = true; var haut := 0.0
		for i in 200: h.e.dir = Vector2(s, 0); await tic(1); haut = maxf(haut, h.global_position.y)
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("%s : le tambour rebondit (%.1f m) mais ne passe pas par-dessus" % [c[0], haut], haut > 4.0 and absf(h.global_position.x) < 46.0)
	for c in [Vector3(-41, 0, 20), Vector3(41, 0, 20)]:
		await partie("vallee", c, ["bloc", "tambour"]); var s := signf(c.x); choisir("bloc"); await aller(s * 42.0, 20, 0.2, 3.0); await tourner(s * 60, 20); await coup("peindre", 30); choisir("tambour"); await tourner(s * 60, 20); await coup("peindre", 30); var tb: Node3D = h.copies.back()
		await aller(s * 41.2, 21.6, 0.3, 2.0); choisir("bloc"); await tourner(s * 43.4, 21.6); await coup("peindre", 30); var ma: Node3D = h.copies.back(); await bondir(ma.global_position.x, ma.global_position.z); await tic(10); await bondir(tb.global_position.x, tb.global_position.z); h.e.tenir_saut = true; var haut := 0.0
		for i in 200: haut = maxf(haut, h.global_position.y); h.e.dir = Vector2(s, 0) if h.global_position.y > 5.0 or h.au_sol else Vector2((tb.global_position.x - h.global_position.x) * 2.0, (tb.global_position.z - h.global_position.z) * 2.0).limit_length(1.0); await tic(1); if h.au_sol and h.global_position.y > 4.5: break
		h.e.dir = Vector2(s, 0)
		for i in 12: h.e.coup("saut"); await tic(20); haut = maxf(haut, h.global_position.y)
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("tour de 3 pots : %.1f m, le massif reste trop haut" % haut, haut > 4.5 and absf(h.global_position.x) < 46.0)
	await partie("vallee", Vector3(-13, 0, -34), ["rondin", "tambour"]); choisir("rondin"); await aller(-13, -35.0, 0.3, 3.0)
	for i in 14:
		var z := h.global_position.z; if z < -43.4: break
		await tourner(-13, -80); if j.monde.hauteur(-13, z - 2.4) < j.monde.eau - 0.3: await coup("peindre", 25); await aller(-13, z - 2.6, 0.3, 2.0)
		else: await sauter_vers(-13, z - 5)
	await aller(-13, -42.3, 0.15, 3.0); choisir("tambour"); await tourner(-13, -80); await tic(5); await coup("peindre", 30); var tb: Node3D = h.copies.back(); verif("un tambour pose sur un rondin", tb.id == "tambour" and tb.sur_flotteur()); await bondir(tb.global_position.x, tb.global_position.z); h.e.tenir_saut = true; var haut := 0.0
	for i in 200: haut = maxf(haut, h.global_position.y); h.e.dir = Vector2(0, -1) if h.global_position.y > 4.3 else ((Vector2(tb.global_position.x, tb.global_position.z) - Vector2(h.global_position.x, h.global_position.z)) * 2.0).limit_length(1.0) if is_instance_valid(tb) else Vector2.ZERO; await tic(1)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("sur l'eau, il rebondit mou (%.1f m)" % haut, haut > 0.8 and haut < 3.6)
	await partie("foret", Vector3(-51.6, 0, 14), ["bloc"]); await tourner(-40, 14); await coup("peindre", 40); var b: Node3D = h.copies[0]; await aller(b.global_position.x + 0.5, b.global_position.z + 1.25, 0.2, 4.0); h.e.tenir_saut = true; h.e.dir = Vector2(1, -0.1); h.e.coup("saut"); await tic(28); h.e.dir = Vector2.ZERO; var bas := 9.0
	for i in 5:
		await tourner(b.global_position.x, b.global_position.z); h.e.coup("liane"); await tic(9); h.e.coup("inverse"); await tic(50); if h != j.heros or not is_instance_valid(h): h = j.heros; bas = -9.0; break
		bas = minf(bas, h.global_position.y); h.e.dir = Vector2(1, 0); h.e.coup("saut"); await tic(30); h.e.dir = Vector2.ZERO
	h.e.tenir_saut = false; await tic(60); verif("la liane inversee sur un bloc ne fait pas voler Ougo (%.1f)" % bas, bas < -0.5 or h.global_position.x < -48.0)
func e60() -> void: # le tunnel noye du Ventre : a pied a maree basse, pas sur une feuille a maree haute
	await partie("ventre", Vector3(0, 0, 48), ["filant", "bloc"]); await aller(0, 27.6, 0.5, 6.0); await aller(0, 26.8, 0.3, 2.0)
	await filer(0, 2, func() -> bool: return h.global_position.z < 3.0 or (h.copies.size() > 0 and h.copies.back().vit == 0.0 and h.copies.back().attente > 1.0), 14.0); await tic(60); h = j.heros; verif("la feuille ne fait pas passer Ougo (z %.1f)" % h.global_position.z, h.global_position.z > 8.0)
	await partie("ventre", Vector3(0, 0, 13), ["filant", "bloc"]); j.monde.maree_vite(true); h.global_position = Vector3(0, -1.0, 14); await tic(20); verif("a maree basse, on passe a pied", await aller(0, 3, 0.5, 6.0))

func e61() -> void: # le mur du col demande vraiment un abri ; le vent attend la fin de la lecture ; le petit troupeau se promene
	await partie("toundra", Vector3(-18, 0, -28), ["bloc", "feu"], ["vu_givre", "vu_toundra"]); Etat.vie = 12; Etat.vie_max = 12; h.global_position = Vector3(-24.6, j.monde.hauteur(-24.6, -34.0) + 0.1, -34.0); await tic(5); var w := meca("mur_col"); var haut := 0.0
	for i in 40:
		var f: Node3D = j.monde.creer_copie("feu", Vector3(-22.6, 0, -34.9), 0.0); f.global_position.y = j.monde.hauteur(-22.6, -34.9) + 0.05; h.copies.append(f)
		for n in 540:
			await tic(1); h.global_position = Vector3(-24.6, j.monde.hauteur(-24.6, -34.0) + 0.05, -34.0); if not is_instance_valid(w) or not is_instance_valid(f) or f.mort: break
			haut = maxf(haut, w.k); if OS.has_environment("TRACE") and n % 9 == 0: print("   . feu ", i, " t ", n, " k ", snappedf(w.k, 0.01), " y ", snappedf(f.global_position.y, 0.01), " force ", snappedf(j.monde.rafale(f.global_position), 0.01), " chauds ", get_tree().get_nodes_in_group("chaud").map(func(o): return [snappedf(o.global_position.distance_to(w.global_position), 0.1), o.get("mort")]))
	verif("quarante feux sans abri : le mur tient (%.2f sur 3.4)" % haut, not Etat.fait("mur_col") and haut > 0.3 and haut < 2.9)
	h.tout_effacer(); h.global_position = Vector3(-27.0, j.monde.hauteur(-27.0, -32.0) + 0.1, -32.0); await tic(20); j.hud.parler("Pierre", ["Un texte qu'on lit tranquillement."]); await tic(2); var p0 := h.global_position; await tic(800); verif("pendant la lecture, le vent ne l'emporte pas (%.1f m)" % p0.distance_to(h.global_position), p0.distance_to(h.global_position) < 0.5); await lire()
	var en: Node3D = null
	for q in j.monde.find_children("*", "MecaToundra", true, false): if q.d.get("g", "") == "enclos": en = q
	verif("un enclos dans la toundra", en != null); h.global_position = en.global_position + Vector3(0, 0.3, 6); await tic(80); var a0: Array = en.petits.map(func(o: Node3D) -> Vector3: return o.position); var bouge := 0.0
	for i in 36: # il part au hasard, parfois tard
		await tic(90); for q in a0.size(): bouge = maxf(bouge, a0[q].distance_to(en.petits[q].position))
		if bouge > 0.6: break
	verif("le petit Mammouton se promene (%.1f m)" % bouge, bouge > 0.6)

func paroi(rng: RandomNumberGenerator) -> Array: # un endroit au hasard au pied d'une paroi : [point, cap vers la paroi]
	for i in 6000:
		var x := rng.randf_range(-68, 68); var z := rng.randf_range(-68, 68); var a := rng.randf() * TAU; var y: float = j.monde.hauteur(x, z); if y < -0.15 or y > 1.0: continue
		var plat := true
		for q in [[0.0, 0.7], [PI / 2, 0.7], [PI, 0.7], [-PI / 2, 0.7]]: if absf(j.monde.hauteur(x + sin(a + q[0]) * q[1], z + cos(a + q[0]) * q[1]) - y) > 0.35: plat = false
		for q in [1.5, 3.0, 4.5]: for k in [-0.8, 0.0, 0.8]: if j.monde.hauteur(x + sin(a + k) * q, z + cos(a + k) * q) < j.monde.eau + 0.1: plat = false   # pas au bord de l'eau
		for k in 8: if j.monde.hauteur(x + sin(k * PI / 4) * 1.4, z + cos(k * PI / 4) * 1.4) < y - 0.5: plat = false   # ni au bord d'un trou, ou une chose qui glisse de sa tete le ferait tomber
		if plat and j.monde.hauteur(x + sin(a) * 2.7, z + cos(a) * 2.7) > y + 2.5: return [Vector3(x, y, z), a]
	return []
func e62() -> void: # au pied des parois, rien ne disparait sous le sol, et enjamber le traineau ne fait pas mal
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	for r in ["vallee", "marais", "foret", "toundra", "volcan"]:
		await partie(r, Monde.donnees(r).depart, ["traineau", "graine"], ["vu_givre"]); var n := 0; var perdus := 0; var flammes := 0; var ou := []
		for i in 60:
			if n >= 14: break
			var p := paroi(rng); if p.is_empty(): break
			h = j.heros; h.bloque = false; h.tout_effacer(); await tic(16); h = j.heros; h.global_position = p[0] + Vector3.UP * 0.1; h.velocity = Vector3.ZERO; h.sur = h.global_position; Etat.vie = 4; await tic(14); if not h.au_sol or h.global_position.distance_to(p[0]) > 0.6: continue
			choisir("traineau" if n % 3 else "graine"); h.corps.rotation.y = p[1] + rng.randf_range(-0.8, 0.8); await tic(3); await coup("peindre", 45); if h != j.heros: n += 1; flammes += 4; ou.append(["evanoui", p[0].snappedf(0.1), snappedf(p[1], 0.1)]); continue
			if h.copies.is_empty() or not is_instance_valid(h.copies[-1]): continue
			n += 1; var o: Node3D = h.copies[-1]; if o.global_position.y < j.monde.hauteur(o.global_position.x, o.global_position.z) - 0.35: await tic(60)   # coince dans un pli : le jeu l'efface et rend l'ocre
			if h != j.heros or not is_instance_valid(o): continue
			var q := o.global_position; if q.y < j.monde.hauteur(q.x, q.z) - 0.35: perdus += 1; ou.append([o.id, p[0].snappedf(0.01), snappedf(h.corps.rotation.y, 0.01), "sous le sol de", snappedf(j.monde.hauteur(q.x, q.z) - q.y, 0.01), q.snappedf(0.01), o.is_on_floor()])
			h.e.dir = Vector2(q.x - h.global_position.x, q.z - h.global_position.z).normalized(); await tic(120); if h != j.heros: flammes += 4; ou.append(["evanoui", p[0].snappedf(0.1), snappedf(p[1], 0.1)]); continue
			h.e.dir = Vector2.ZERO; await tic(5); if Etat.vie < 4: flammes += 4 - Etat.vie; ou.append(["vie", Etat.vie, o.id if is_instance_valid(o) else "", p[0].snappedf(0.01), snappedf(p[1], 0.01), q.snappedf(0.01), h.global_position.snappedf(0.01)])
		verif("%s : %d poses contre une paroi, %d perdues, %d flammes perdues %s" % [r, n, perdus, flammes, ou.slice(0, 6)], n >= 8 and perdus == 0 and flammes == 0)
	await partie("marais", Vector3(1.8, 0, 37.4), ["glacon"]); j.monde.maree_vite(false); await tic(5); var gl := []
	for p in [Vector2(-37, 14), Vector2(5, 14), Vector2(47, 12)]: gl.append(j.monde.creer_copie("glacon", Vector3(p.x, j.monde.eau - 0.1, p.y), 0.0))
	await tic(60); j.monde.maree_vite(true); await tic(120); var bas := gl.map(func(o: Node3D) -> float: return snappedf(o.global_position.y - j.monde.hauteur(o.global_position.x, o.global_position.z), 0.01)); verif("a maree basse, les radeaux de glace se posent sur la vase %s" % [bas], gl.all(func(o: Node3D) -> bool: return o.plaque) and bas.min() > -0.15)
	j.monde.maree_vite(false); await tic(120); verif("puis ils flottent de nouveau", gl.all(func(o: Node3D) -> bool: return absf(o.global_position.y - j.monde.eau) < 0.3))

func e63() -> void: # une partie sauvee dans le creux d'un mur courbe reprend a cote, libre
	for r in [["glacier", 0.0, 20.0], ["toundra", -54.0, 14.0]]:
		await partie(r[0], Monde.donnees(r[0]).depart, ["bloc"], ["vu_givre"]); var v: Node3D = null; var mal := []
		for x in get_tree().get_nodes_in_group("virage"): if Vector2(x.global_position.x - r[1], x.global_position.z - r[2]).length() < 2.0: v = x
		var c := v.global_position
		for e in [Vector3(-1.29, 0, -0.54), Vector3(-0.96, 0, -1.02), Vector3(1.0, 0, 1.0), Vector3(-1.2, 0, 1.2), Vector3(1.2, 0, -1.2), Vector3(0, 0, 0)]:
			Etat.vie = 4; j.charger(r[0], c + e + Vector3.UP * 0.05); h = j.heros; h.bloque = false; await tic(40); var p0 := h.global_position; var loin := 0.0
			for a in 4:
				h.e.dir = Vector2.from_angle(a * PI / 2); await tic(45)
				loin = maxf(loin, h.global_position.distance_to(p0)); h.e.dir = Vector2.ZERO; await tic(20); if h != j.heros: break
			h = j.heros; if loin < 1.2 or Etat.vie < 4: mal.append([e, p0.snappedf(0.01), snappedf(loin, 0.1), Etat.vie])
		verif("%s : on repart libre du mur courbe %s" % [r[0], mal], mal.is_empty())

func rebond_vers(x: float, z: float, cx: float, cz: float) -> float: # un tambour peint vers (cx, cz), un bond dessus, puis tout droit : la hauteur atteinte
	h.tout_effacer(); await tic(16); h.global_position = Vector3(x, j.monde.hauteur(x, z) + 0.1, z); h.velocity = Vector3.ZERO; await tic(14); choisir("tambour"); await tourner(cx, cz); await coup("peindre", 30); if h.copies.is_empty(): return -1.0
	var tb: Node3D = h.copies[-1]; var a := Vector2(cx - x, cz - z).normalized(); var haut := 0.0; await bondir(tb.global_position.x, tb.global_position.z); h.e.tenir_saut = true
	for i in 160:
		haut = maxf(haut, h.global_position.y); h.e.dir = a if h.global_position.y > 2.0 else ((Vector2(tb.global_position.x, tb.global_position.z) - Vector2(h.global_position.x, h.global_position.z)) * 2.0).limit_length(1.0); await tic(1)
		if h.au_sol and h.global_position.y > 3.0: break
	for i in 60: h.e.dir = a; await tic(1)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; return haut
func e64() -> void: # les enigmes de la Toundra ne se sautent pas avec un tambour, ni avec une poussee tout droit
	await partie("toundra", Vector3(34, 0, 38), ["tambour", "bloc", "glacon"], ["vu_givre"]); var pire := 0.0; var vus := []
	for x in [34.4, 35.4, 36.2, 36.8, 37.4]: var y := await rebond_vers(x, 38.0, 60.0, 38.0); vus.append(snappedf(y, 0.1)); if h.global_position.y > 3.0 and h.global_position.y < 8.0 and h.global_position.x > 41.5: pire = maxf(pire, h.global_position.x)
	verif("le balcon du Cristal bleu ne s'atteint pas au tambour (%s, x %.1f)" % [vus, pire], pire == 0.0 and vus.max() > 4.0)
	for z in [12.6, 12.3, 12.15, 12.0, 11.85]:
		h.tout_effacer(); await tic(10); h.global_position = Vector3(-54, 0.1, z); h.velocity = Vector3.ZERO; await tic(3); await pousser(0, -1); h.e.dir = Vector2(0, 1); await tic(50); h.e.dir = Vector2.ZERO; await tic(440); h = j.heros; h.bloque = false; Etat.vie = 4
	verif("la cloche du canal demande le mur courbe", not Etat.fait("cloche_b"))
	await partie("glacier", Vector3(0, 0, 27), ["tambour", "bloc", "glacon", "chouette"], ["cristal_v", "cristal_r", "cristal_b"])
	for x in [-1.8, -1.95, -2.1, -2.35, -2.8]:
		h.tout_effacer(); await tic(10); h.global_position = Vector3(x, 0.1, 20); h.velocity = Vector3.ZERO; await tic(3); await pousser(-1, 0); h.e.dir = Vector2(1, 0); await tic(50); h.e.dir = Vector2.ZERO; await tic(240); h = j.heros; h.bloque = false; Etat.vie = 4
	verif("la cloche du glacier aussi", not Etat.fait("cloche_g"))
	vus = []
	for z in [-37.0, -37.6, -37.9]: vus.append(snappedf(await rebond_vers(36.0, z + 1.4, 36.0, -60.0), 0.1)); if meca("dg").actif: vus.append("dalle")
	verif("la dalle du balcon demande une pierre, pas un bond %s" % [vus], not Etat.fait("porte_g3") and not "dalle" in vus)
	h.tout_effacer(); h.global_position = Vector3(36, 0.1, -34.4); await tic(20); var ici := await voler(36, -60); await tic(30); h = j.heros; debout("la chouette ne coince pas Ougo contre le rideau de vent (%s)" % h.global_position.snappedf(0.1)); verif("et la porte attend", not Etat.fait("porte_g3") and ici)
	# mal vise, le glacon bute sur le mur courbe au lieu de le traverser
	var v: Node3D = null; for q in get_tree().get_nodes_in_group("virage"): v = q
	h.global_position = v.global_position + Vector3(6, 0.1, 5); var passe := []
	for d in [1.1, 1.3, 1.5, -1.1, -1.4]: var g: ObjetToundra = j.monde.creer_copie("glacon", v.global_position + Vector3(d, 0.02, 5.5), 0.0); await tic(8); g.sens = Vector3(0, 0, -1); g.vit = 6.5; await tic(160); if is_instance_valid(g): if g.global_position.z < v.global_position.z - 1.0: passe.append(d); g.effacer()
	verif("un glacon mal vise bute contre la glace %s" % [passe], passe.is_empty())

func e65() -> void: # colle au mur courbe, un glacon ne part que vers lui ; un traineau peint dans une porte n'emporte pas Ougo sous la terre
	for r in [["toundra", Vector2(-54, 13.3), Vector2(0, -1), "cloche_b"], ["glacier", Vector2(-0.5, 20), Vector2(-1, 0), "cloche_g"]]:
		await partie(r[0], Monde.donnees(r[0]).depart, ["glacon"], ["vu_givre"]); var v: Node3D = null; for x in get_tree().get_nodes_in_group("virage"): if Vector2(x.global_position.x, x.global_position.z).distance_to(r[1]) < 0.6: v = x
		var sonne := []
		for tour in 4:
			for l in [0.0, 0.6, 1.2]:
				v.tour = tour; await tic(30); h = j.heros; h.bloque = false; h.tout_effacer(); await tic(16); Etat.vie = 4; h.global_position = v.global_position + Vector3(r[2].x, 0, r[2].y) * l + Vector3.UP * 0.1; h.velocity = Vector3.ZERO; await tic(4); await pousser(r[2].x, r[2].y); h.e.dir = -r[2]; await tic(20); h.e.dir = Vector2.ZERO; await tic(270)
				if Etat.fait(r[3]): sonne.append([tour, l]); Etat.faits.erase(r[3]); meca(r[3]).actif = false
		verif("%s : depuis le creux du mur, la cloche ne sonne pas %s" % [r[0], sonne], sonne.is_empty())
	await partie("vallee", Vector3(10.93, 0, -70.95), ["traineau"], ["grotte_ouverte"]); Etat.vie = 4; h.corps.rotation.y = 3.09; await tic(4); await coup("peindre", 45); var y0 := 0.0
	h.e.dir = Vector2(0, -1); for i in 90: await tic(4); y0 = minf(y0, h.global_position.y)
	h.e.dir = Vector2.ZERO; await tic(60); debout("un traineau peint dans la porte n'emporte pas Ougo sous la terre (au plus bas %.1f)" % y0); verif("ni flamme perdue, ni pots pris", Etat.vie == 4 and y0 > -6.0)

# ------------------------------------------------------------ le Volcan Ronron
func cible(x: float, z: float) -> void: h.e.vise = Vector3(x, h.global_position.y, z); await tic(3)   # vise un endroit precis, comme au casque
func peint(id: String, x: float, z: float, att := 6) -> Node3D: # peint id en visant (x, z)
	choisir(id); await cible(x, z); var n := h.copies.size(); var avant: Array = h.copies.duplicate(); await coup("peindre", att); h.e.vise = null
	for c in h.copies: if is_instance_valid(c) and c not in avant: return c
	return null
func e66() -> void: # chaque empreinte peinte sur la lave fait ce qu'il faut, et aucune ne porte Ougo, sauf la tortue
	var dur := []; var restes := []
	for id in Empreintes.TOUT:
		if id in ["ptero", "luciole", "tortue"]: continue
		await partie("volcan", Vector3(-10, 0, -53.4), [id]); Etat.vie = 4; var x := -10.0; await tourner(x, -40); var o := await peint(id, x, -50.4 if id != "lianepont" else -40.0, 4); if id == "geyser": verif("le geyser ne se peint pas sur la lave", o == null); continue
		h.e.dir = Vector2(0, 1); await tic(100); h.e.dir = Vector2.ZERO; if h.global_position.z > -48.0 or Etat.vie == 4: dur.append([id, h.global_position.snappedf(0.1), Etat.vie])
		await tic(170); if is_instance_valid(o) and not o.is_queued_for_deletion() and j.monde.brulant(o.global_position): restes.append(id)
	verif("rien ne porte Ougo sur la lave %s" % [dur], dur.is_empty()); verif("tout fond, brule ou coule %s" % [restes], restes.is_empty())
	await partie("volcan", Vector3(0, 0, -53.4), ["tortue"]); var t := await peint("tortue", 0, -50.6, 60); verif("la tortue flotte a fleur de rive", t != null and absf(t.global_position.y + 0.6) < 0.06 and j.monde.brulant(t.global_position))

func e67() -> void: # 1. le gue de la Queue : la tortue, un saut, sans une flamme de moins
	await partie("volcan", Vector3(0, 0, -64), []); await aller(3.4, -54); await aller(3.8, -52.9); await tourner(4, -50.5); await coup("agir", 10); verif("tortue memorisee", Etat.connus == ["tortue"])
	await aller(0, -53.0); var t := await peint("tortue", 0, -50.4, 20); await bondir(t.global_position.x, t.global_position.z); debout("sur la tortue endormie"); verif("elle dort", t.etat == "dort")
	await aller(t.global_position.x, t.global_position.z + 0.7, 0.2, 2.0); await sauter_vers(0, -40); await aller(0, -43); verif("la Queue est passee sans perdre de flamme (%d)" % Etat.vie, h.global_position.z > -44.5 and Etat.vie == Etat.vie_max and h.global_position.y > -0.3)
	await aller(0, -45.3, 0.1, 3.0); await tourner(0, -50); t = await peint("tortue", 0, -47.7, 20); await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x, t.global_position.z - 0.7, 0.2, 2.0); await sauter_vers(0, -60); await aller(0, -54); verif("et dans l'autre sens", h.global_position.z < -52.5 and Etat.vie == Etat.vie_max)
	await partie("volcan", Vector3(0, 0, -52.6), []); h.e.dir = Vector2(0, 1); h.e.coup("saut"); h.e.tenir_saut = true; await tic(90); h.e.dir = Vector2.ZERO; await tic(20); verif("un saut seul ne suffit pas", h.global_position.z < -51.0 and Etat.vie < Etat.vie_max)

func e68() -> void: # 2. le nez au vent : la tortue emmene Ougo au buisson, toute seule
	await partie("volcan", Vector3(-24.4, 0, -20), ["bloc", "tortue"]); await aller(-25.2, -20); var t := await peint("tortue", -28.0, -20, 8); await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x, t.global_position.z, 0.2, 1.0)
	verif("elle porte Ougo", h.tortue == t); await tic(90 * 9); verif("elle a nage jusqu'a l'Anse (%s)" % t.global_position.snappedf(0.1), t.global_position.x < -43.0); verif("Ougo est encore dessus", t.dessus(h.global_position) and Etat.vie == Etat.vie_max); verif("elle a mange, elle a chaud", t.chaude > 0.0 or t.repue > 0.0)
	await aller(-48.0, -17.8, 0.4, 5.0); await coup("agir", 10); verif("piment memorise", Etat.connus.has("piment"))
	# les raccourcis
	await partie("volcan", Vector3(-25, 0, -20), ["tortue", "grenouille", "ptero", "tambour", "chouette", "graine", "bloc"]); var loin := 0.0
	for essai in ["grenouille", "tambour"]:
		h.tout_effacer(); await tic(10); h.global_position = Vector3(-23.2, 0.1, -20); await tic(10); var o := await peint(essai, -25.4, -20, 20); if o == null: verif(essai + " peinte", false); continue
		h.fantome.rotation.y = -PI / 2; o.rotation.y = -PI / 2; choisir("ptero"); await tourner(-40, -20); h.e.tenir_saut = true; h.e.dir = Vector2(-1, 0); h.e.coup("saut"); var peinte := false
		for i in 420:
			await tic(1); if h != j.heros: break
			if not peinte and h.velocity.y < 0.0 and h.global_position.x < -26.0: peinte = true; h.e.coup("peindre")
			loin = minf(loin, h.global_position.x) if Etat.vie == 4 else loin
			if Etat.vie < 4: break
		h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(60); h = j.heros; h.bloque = false; Etat.vie = 4; Etat.vie_max = 4
	verif("grenouille, tambour et plumes ne passent pas le lac (au plus loin x %.1f)" % loin, loin > -42.0 and h.global_position.x > -30.0)

func e69() -> void: # 3. le premier boum
	await partie("volcan", Vector3(-48.6, 0, -23), ["tortue", "piment"]); await aller(-49.4, -24.2); var p := await peint("piment", -48.8, -25.5, 10); verif("piment pose pres de la flamme", p != null); await aller(-49.4, -21.0); await attendre(func() -> bool: return Etat.fait("bouchon_1"), 5.0); verif("le bouchon a saute", Etat.fait("bouchon_1")); verif("Ougo n'a rien (%d)" % Etat.vie, Etat.vie == Etat.vie_max); await tic(60)
	await aller(-48.6, -24); await aller(-48.6, -31.5); await aller(-40, -32.8); await aller(-30, -33); await aller(-24, -32); verif("le couloir ramene au village", h.global_position.x > -26.0 and h.global_position.y < 1.0)
	await partie("volcan", Vector3(-48.6, 0, -23), ["piment", "bloc", "tambour"]); p = await peint("piment", -48.6, -23.0, 260); verif("loin de la flamme, il ne chauffe pas", is_instance_valid(p) and not p.mort)
	h.global_position = Vector3(-48.8, 0.1, -25.2); var v0 := Etat.vie; await tic(4); p = await peint("piment", -48.6, -26.3, 260); verif("trop pres, une flamme en moins, pas plus (%d)" % Etat.vie, Etat.vie == v0 - 1 and Etat.fait("bouchon_1"))

func e70() -> void: # 4. la Cuvette : boum, geyser, une pierre et Ougo dessus
	await partie("volcan", Vector3(29, 0, -24), ["bloc", "feu", "piment", "tambour", "chouette", "graine", "liane"].filter(func(x: String) -> bool: return Empreintes.TOUT.has(x))); await aller(31.8, -24); await peint("feu", 33.2, -23.4, 10); await peint("piment", 33.0, -24.6, 6); await aller(29, -24, 0.4, 2.0); await attendre(func() -> bool: return Etat.fait("bouchon_2"), 5.0); verif("feu et piment ouvrent le bouchon", Etat.fait("bouchon_2") and Etat.vie == Etat.vie_max); await tic(70); await coup("effacer", 20)
	await aller(35, -24); await aller(40.6, -22.2); await tourner(41.4, -20.8); await coup("agir", 10); verif("geyser memorise", Etat.connus.has("geyser"))
	var gs: Node3D = null; for x in get_tree().get_nodes_in_group("geysers"): gs = x
	var c := meca("chaton_1"); var haut := 0.0; for i in 60: await tic(9); haut = maxf(haut, c.global_position.y)
	verif("le geyser sauvage fait danser la pierre et le chaton (%.1f)" % haut, haut > 4.2); await aller(43.7, -26.3, 0.3, 4.0); await attendre(func() -> bool: return h.proche == c, 8.0); await coup("agir", 30); verif("chaton attrape quand il redescend", Etat.fait("chaton_1"))
	await aller(45.2, -23.4); var g := await peint("geyser", 47.0, -23.6, 6); verif("geyser au pied de la corniche", g != null); await attendre(func() -> bool: return g.leve <= 0.0, 6.0); var b := await peint("bloc", g.global_position.x, g.global_position.z, 10); verif("une pierre dessus (3 pots)", b != null and h.cout_total() == 3)
	var top := [0.0]; for i in 3: await attendre(func() -> bool: return b.global_position.y < 0.35 and g.leve <= 0.0, 7.0); await bondir(b.global_position.x, b.global_position.z); if h.global_position.y > 1.0: break
	await attendre(func() -> bool: top[0] = maxf(top[0], h.global_position.y); return h.global_position.y > 4.6, 8.0); verif("la vapeur le porte a 4,8 m (%.2f)" % top[0], top[0] > 4.6 and top[0] < 5.1); await tic(10); await sauter_vers(52.4, -23.6); verif("sur la corniche", h.global_position.y > 5.0); await aller(53, -20); await aller(51.4, -12); await aller(50.5, -4); verif("descendu au Champ des Soupirs", h.global_position.y < 0.6 and h.global_position.z > -6.0)
	# ce qui ne suffit pas
	await partie("volcan", Vector3(45, 0, -24), ["tambour", "chouette", "graine", "bloc"], ["bouchon_2"]); var hauts := {}
	await peint("tambour", 47.2, -24, 20); await bondir(47.2, -24); var y0 := 0.0; h.e.dir = Vector2(1, 0); for i in 120: await tic(1); y0 = maxf(y0, h.global_position.y)
	h.e.dir = Vector2.ZERO; hauts["tambour"] = snappedf(y0, 0.1); verif("un tambour seul ne monte pas sur la corniche %s" % hauts, h.global_position.x < 48.6 and y0 < 5.5)

func e71() -> void: # 5. les deux fuites : une pierre, et la tortue qui se gare sous le piment
	await partie("volcan", Vector3(56, 0, 3), ["bloc", "tortue", "piment"], ["bouchon_2"]); var c := meca("couvercle_e"); var tops := []; var f := func(s: float) -> float:
		var m := [0.0]; for i in int(s * 30): await tic(3); m[0] = maxf(m[0], c.leve)
		return snappedf(m[0], 0.01)
	tops.append(await f.call(9.0)); await aller(63.6, 1.4); var b := await peint("bloc", 65.9, 2.4, 40); verif("premiere fuite bouchee", b != null and j.monde.est_actif("fuite_1")); tops.append(await f.call(11.0))
	await aller(55, -1); await aller(49.8, -6.6); await aller(51.4, -11.8, 0.3, 5.0); await aller(53.6, -11.3, 0.3, 4.0); verif("monte sur l'arche par la rampe (%s)" % h.global_position.snappedf(0.1), h.global_position.y > 2.6); await aller(59.4, -9.6, 0.3, 6.0); verif("au milieu de l'arche (%s)" % h.global_position.snappedf(0.1), h.global_position.y > 2.6); var p := await peint("piment", 61.5, -9.0, 20); verif("piment sur la spirale (%s)" % [p.global_position.snappedf(0.1) if p else null], p != null and p.global_position.y > 2.6)
	await aller(54.0, -11.2, 0.4, 6.0); await aller(51.2, -11.6, 0.4, 4.0); await aller(50.0, -6, 0.5, 6.0); await aller(54.8, -4.8, 0.4, 4.0); var t := await peint("tortue", 57.4, -6.6, 20); verif("tortue dans la mare", t != null and j.monde.brulant(t.global_position)); await attendre(func() -> bool: return j.monde.est_actif("fuite_2"), 14.0); verif("elle se gare sur la fuite (%s)" % t.global_position.snappedf(0.1), j.monde.est_actif("fuite_2")); await tic(180); verif("elle attend, le nez en l'air", j.monde.est_actif("fuite_2") and is_instance_valid(p) and not p.mort); tops.append(await f.call(12.0)); verif("chaque fuite bouchee double le souffle %s" % [tops], absf(tops[0] - 2.5) < 0.1 and absf(tops[1] - 5.0) < 0.1 and absf(tops[2] - 10.5) < 0.1)
	await aller(56.6, 0, 0.5, 6.0); await aller(57.0, 4.4, 0.4, 5.0); await attendre(func() -> bool: return c.phase == 0 and c.reste > 1.6, 14.0); await bondir(59, 5.9); await aller(59, 5.9, 0.4, 1.0); await attendre(func() -> bool: return h.global_position.y > 10.5, 9.0); verif("le couvercle le porte tout en haut (%.1f)" % h.global_position.y, h.global_position.y > 10.4); await sauter_vers(59, 12); await aller(59, 13.4, 0.4, 3.0); await tourner(59, 16); await coup("agir", 60); verif("la Patte de l'est est chaude", Etat.fait("patte_e"))
	await aller(61.4, 14.4, 0.5, 4.0); await coup("agir", 20); verif("chaton de la poche", Etat.fait("chaton_3")); await aller(59, 9.0, 0.4, 4.0); await sauter_vers(59, 3); await tic(60); verif("redescendu sans mal", h.global_position.y < 0.6 and Etat.vie == Etat.vie_max)

func canner(pts: Array, tol := 1.2) -> bool: # pilote la tortue avec la canne a piment
	for q in pts:
		var s := 0.0
		while true:
			if not is_instance_valid(h) or h.tortue == null and h.global_position.y < -0.3 or not h.canne: h.e.dir = Vector2.ZERO; return false
			var v: Vector2 = q - Vector2(h.tortue.global_position.x, h.tortue.global_position.z); if v.length() < tol: break
			h.e.dir = v.normalized(); await tic(2); s += 2.0 / 90; if s > 25.0: h.e.dir = Vector2.ZERO; return false
	h.e.dir = Vector2.ZERO; return true
func enselle(x: float, z: float, nez: Vector2) -> Node3D: # peint une tortue en (x, z), saute dessus, y pose un piment et le prend a la liane
	var t := await peint("tortue", x, z, 10); if t == null: return null
	await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x - nez.x * 0.2, t.global_position.z - nez.y * 0.2, 0.15, 1.0); await tourner(h.global_position.x + nez.x * 5, h.global_position.z + nez.y * 5); await peint("piment", h.global_position.x + nez.x * 0.7, h.global_position.z + nez.y * 0.7, 6); await coup("liane", 4); return t
func e72() -> void: # 6. la carotte : quarante-deux metres de canal, quatre flammes
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue", "piment", "ptero", "grenouille"]); await aller(-29.4, 7.4); var t := await enselle(-32.2, 7.0, Vector2(-1, 0)); verif("en selle, la canne tendue", t != null and h.canne)
	var ok := await canner([Vector2(-41, 6.6), Vector2(-46, 7.0), Vector2(-48.0, 10), Vector2(-47.9, 14)]); verif("premier virage (%s)" % h.global_position.snappedf(0.1), ok); ok = await canner([Vector2(-49.6, 18.6), Vector2(-52.0, 21.8), Vector2(-56, 23.2), Vector2(-60.6, 22.6)]); verif("deuxieme virage (%s)" % h.global_position.snappedf(0.1), ok); verif("sans une flamme de moins (%d)" % Etat.vie, Etat.vie == Etat.vie_max)
	await coup("liane", 6); await sauter_vers(-66, 22); verif("dans le creux de la Patte", h.global_position.x < -61.5 and h.global_position.y > -0.3); await aller(-66, 22, 0.4, 4.0); await coup("agir", 60); verif("la Patte de l'ouest est chaude", Etat.fait("patte_o")); await tic(120); await aller(-66, 26, 0.5, 4.0); await aller(-66, 36, 0.6, 6.0); verif("sortie par la porte", h.global_position.z > 34.0); await aller(-69, 39.4, 0.5, 5.0); await coup("agir", 20); verif("chaton du sud-ouest", Etat.fait("chaton_4"))
	# le meme trajet contre les flammes allume la carotte
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue", "piment"]); await aller(-29.4, 8.6); t = await enselle(-32.2, 8.8, Vector2(-1, 0)); ok = await canner([Vector2(-37.6, 9.6), Vector2(-41, 11.4)], 0.8); verif("tout contre les flammes, la carotte s'allume", not ok or not h.canne)

func pimenter(o: Node3D, att := 4) -> Node3D: # un piment lache juste au-dessus de o, comme on le fait depuis tout pres ou au casque
	var c: Node3D = j.monde.creer_copie("piment", o.global_position + Vector3.UP * 0.75, 0.0); await tic(att); return c
func e73() -> void: # 7. la meche : une grenouille lance le piment, la liane-pont porte le feu
	await partie("volcan", Vector3(29, 0, 49), ["bloc", "grenouille", "piment", "lianepont", "tortue"]); await aller(30.0, 49.0, 0.15, 3.0); await tourner(50, 49); choisir("grenouille"); await tic(3); await coup("peindre", 30); var g: Node3D = h.copies[-1]; var anneau: Vector3 = ObjetToundra.depose(j.monde, g.global_position, Vector3(1, 0, 0)); verif("grenouille au bord des Douves (%s)" % [g.global_position.snappedf(0.1)], g.id == "grenouille")
	await aller(g.global_position.x - 1.5, 49, 0.12, 2.0); await tourner(50, 49); var p := await peint("piment", g.global_position.x, 49, 10); verif("piment sur le dos de la grenouille", p != null); await tic(150); verif("il passe le rideau de vapeur et tombe sur le replat (%s)" % [p.global_position.snappedf(0.1) if is_instance_valid(p) else null], is_instance_valid(p) and p.global_position.x > 40.3 and p.global_position.y > -0.3)
	await aller(33.2, 49, 0.2, 3.0); await tourner(50, 49); choisir("lianepont"); await tic(4); verif("la liane-pont se tend au-dessus de la lave", h.pose_ok); await coup("peindre", 10); await attendre(func() -> bool: return Etat.fait("bouchon_3"), 8.0); verif("la flamme court jusqu'au piment : boum", Etat.fait("bouchon_3") and Etat.vie == Etat.vie_max); await tic(70)
	await coup("effacer", 20); await aller(33.3, 49, 0.12, 3.0); await tourner(50, 49); choisir("tortue"); await tic(3); await coup("peindre", 20); var t: Node3D = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x + 0.7, 49, 0.12, 2.0); await sauter_vers(50, 49); await aller(48, 49); await aller(56.6, 49); verif("le rideau est tombe, on passe (%d)" % Etat.vie, h.global_position.x > 56 and Etat.vie == Etat.vie_max); await tourner(60, 49); await coup("agir", 60); verif("la Patte du sud est chaude", Etat.fait("patte_s"))
	# sans meche : ni a pied, ni en volant
	await partie("volcan", Vector3(33.2, 0, 49), ["tortue", "tambour", "ptero"]); choisir("tortue"); await tourner(50, 49); await tic(3); await coup("peindre", 20); t = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x + 0.7, 49, 0.12, 2.0); await sauter_vers(50, 49); h.e.dir = Vector2(1, 0); await tic(160); h.e.dir = Vector2.ZERO; verif("le rideau de vapeur repousse Ougo (%s)" % h.global_position.snappedf(0.1), h.global_position.x < 41.2)

func e74() -> void: # 8. le bouquet : le geyser fait une fusee
	var haut := {}
	for att in [["pendant le repos", true], ["en pleine poussee", false]]:
		await partie("volcan", Vector3(46, 0, 34), ["geyser", "piment", "bloc"]); await aller(46.4, 33.2, 0.2, 3.0); var g := await peint("geyser", 46, 31, 4); verif("geyser au pied de la Cheminee", g != null); if g == null: return
		await attendre(func() -> bool: return g.leve > 0.5, 8.0); if att[1]: await attendre(func() -> bool: return g.leve <= 0.0, 8.0); await tic(120)
		var p := await peint("piment", 46, 31, 4); verif("piment dessus, %s" % att[0], p != null); await aller(48.6, 35.6, 0.4, 3.0); var m := [0.0]; await attendre(func() -> bool: m[0] = maxf(m[0], p.global_position.y) if is_instance_valid(p) else m[0]; return not is_instance_valid(p) or p.mort, 6.0); await tic(20); haut[att[0]] = [snappedf(m[0], 0.1), Etat.fait("bouchon_c")]
		if att[1]: verif("la fusee fait sauter le bouchon %s" % haut, Etat.fait("bouchon_c")); await tic(60); await aller(48.4, 31.8, 0.4, 5.0); await tourner(49.4, 31.6); await coup("agir", 30); verif("le pot d'ocre", Etat.fait("oeuf_cheminee"))
		else: verif("trop tot, il eclate en bas, on recommence %s" % haut, not Etat.fait("bouchon_c"))
	for n in [0, 1, 2]: # une pile de pierres ne remplace pas la vapeur
		await partie("volcan", Vector3(46, 0, 36), ["piment", "bloc"]); for i in n: j.monde.creer_copie("bloc", Vector3(46, i * 1.21 + 0.05, 31), 0.0); await tic(30)
		await tic(40); var q: Node3D = j.monde.creer_copie("piment", Vector3(46, n * 1.21 + 0.1, 31), 0.0); q.allumer(1.0); await tic(120); verif("sur %d pierres, trop bas" % n, not Etat.fait("bouchon_c"))

func e75() -> void: # 9. la bombe a six pattes
	await partie("volcan", Vector3(-35, 0, 54), ["scarabee", "piment", "bloc"]); await aller(-37.2, 54, 0.12, 3.0); await tourner(-60, 54); choisir("scarabee"); await tic(3); await coup("peindre", 10); var s: Node3D = h.copies[-1]; verif("scarabee devant le rideau", s.id == "scarabee"); await aller(s.global_position.x + 1.5, 54, 0.12, 2.0); await tourner(-60, 54)
	var p := await peint("piment", s.global_position.x, 54, 10); verif("piment sur son dos", p != null); await attendre(func() -> bool: return Etat.fait("bouchon_4"), 14.0); verif("il marche dix-huit metres, s'allume a la flamme, boum (%s)" % [p.global_position.snappedf(0.1) if is_instance_valid(p) else null], Etat.fait("bouchon_4")); await tic(80); await coup("effacer", 20)
	await aller(-48, 54); await aller(-58, 54); await aller(-63.6, 54, 0.2, 5.0); await tourner(-65, 54); await coup("agir", 30); verif("une flamme de vie de plus", Etat.fait("oeuf_bombe"))
	for id in ["grenouille", "tambour"]: # ce qui lance ne va pas assez loin
		await partie("volcan", Vector3(-37.2, 0, 54), [id, "piment"]); await tourner(-60, 54); choisir(id); await tic(3); await coup("peindre", 20); s = h.copies[-1]; p = await pimenter(s); await tic(500); verif("%s : le piment n'atteint pas la flamme" % id, not Etat.fait("bouchon_4"))

func e76() -> void: # 10. la tortue lanterne
	await partie("volcan", Vector3(-3, 0, 38), ["bloc", "tortue", "piment", "feu"], ["patte_o", "patte_e"]); await aller(-3.2, 36.6, 0.2, 3.0); verif("trois pots d'ocre", Etat.ocre_max >= 3); var t := await peint("tortue", -5.9, 36.2, 10); await bondir(t.global_position.x, t.global_position.z); await tourner(-20, 36.2); await peint("piment", t.global_position.x - 0.7, t.global_position.z, 6); await coup("liane", 4); verif("la canne au bout de la liane", h.canne); choisir("feu"); await tic(3); await coup("peindre", 6); var f: Node3D = h.copies[-1]; verif("et un feu sur la carapace, comme une lanterne", f.id == "feu" and h.canne and t.dessus(f.global_position + Vector3.UP * 0.1))
	var ok := await canner([Vector2(-10.4, 34.2), Vector2(-14.0, 34.2), Vector2(-17.6, 37.0), Vector2(-17.6, 39.4), Vector2(-14.0, 40.2), Vector2(-9.2, 39.4)], 0.7); verif("le tour de l'etang (%s, %s)" % [h.global_position.snappedf(0.1), ["mar1", "mar2", "mar3"].map(func(q: String) -> bool: return j.monde.est_actif(q))], ok or Etat.fait("marmites")); await tic(40); verif("les trois marmites brulent ensemble", Etat.fait("marmites")); verif("sans une flamme de moins (%d)" % Etat.vie, Etat.vie == Etat.vie_max)
	await partie("volcan", Vector3(-14, 0, 26.6), ["feu", "chouette", "bloc"]); await aller(-14, 27.6, 0.2, 2.0); await peint("feu", -14, 31, 60); await tic(200); verif("un feu depuis la rive n'allume rien", not j.monde.est_actif("mar1"))

func e77() -> void: # la course la plus lente du monde, et les Cloquettes gourmandes
	await partie("volcan", Vector3(14, 0, -40), ["tortue", "piment", "bloc"]); await aller(14, -41.6, 0.3, 3.0); var c := meca("course_v"); await coup("agir", 10); if not h.canne: await aller(17.4, -43.6, 0.3, 3.0)
	verif("la course est lancee", c.rang == 0 and c.temps > 30.0); var t := await enselle(18.6, -45.9, Vector2(1, 0)); verif("en selle", t != null and h.canne); var ok := await canner([Vector2(21, -46.6), Vector2(29, -47.7), Vector2(37, -45.6), Vector2(45, -47.4), Vector2(53, -46.4), Vector2(61, -48.6)], 0.9); await tic(30); verif("six anneaux avant la fin du temps (%s, reste %.1f)" % [ok, c.temps], Etat.fait("course_v"))
	await partie("volcan", Vector3(18, 0, 17), ["piment", "bloc", "tortue"]); var b: Array = get_tree().get_nodes_in_group("ennemis"); verif("trois Cloquettes au camp (%d)" % b.size(), b.size() == 3); h.global_position = Vector3(27, 0.2, 17); await tic(5); for k in 3: if not Etat.fait("camp_v"): j.monde.creer_copie("piment", Vector3(18, 0.1, 8), 0.0); await attendre(func() -> bool: return Etat.fait("camp_v"), 6.0)
	verif("un piment ou deux les rassemble et les disperse", Etat.fait("camp_v"))

func e78() -> void: # les chatons, les Pattes et le grand Chat qui ouvre les yeux
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue", "piment"]); await aller(-29.4, 7.4); var t := await enselle(-32.2, 7.4, Vector2(-1, 0)); var ok := await canner([Vector2(-40, 7.0), Vector2(-46.4, 9.6), Vector2(-47.4, 14.6)], 1.0); await tic(30); await coup("liane", 6); await bondir(-45.0, 15); verif("l'ilot du chaton (%s)" % h.global_position.snappedf(0.1), h.global_position.x > -46.4 and Etat.vie == Etat.vie_max); await tourner(-44.6, 15); await coup("agir", 20); verif("chaton de l'ilot", Etat.fait("chaton_2"))
	await partie("volcan", Vector3(62, 0, -58), ["bloc"]); await aller(65, -58, 0.3, 4.0); await coup("agir", 20); verif("chaton du bout de la Queue", Etat.fait("chaton_5"))
	await partie("volcan", Vector3(0, 0, 58), ["bloc"], ["patte_o", "patte_e"]); await aller(0, 63.4, 0.2, 4.0); await coup("agir", 20); verif("deux Pattes : le Chat dort encore", j.monde.nom == "volcan" and not j.hud.lignes.is_empty()); await lire()
	await partie("volcan", Vector3(0, 0, 58), ["bloc"], ["patte_o", "patte_e", "patte_s"]); await tic(120); await aller(0, 63.4, 0.2, 4.0); await coup("agir", 200); verif("trois Pattes : on entre dans le Panier (%s)" % j.monde.nom, j.monde.nom == "panier")
	for f in ["chaton_1", "chaton_2", "chaton_3", "chaton_4", "chaton_5"]: Etat.faire(f)
	h = j.heros; await partie("volcan", Vector3(-8, 0, -11), ["bloc"], ["chaton_1", "chaton_2", "chaton_3", "chaton_4", "chaton_5"]); await tic(60); await aller(-8.4, -10.6, 0.3, 3.0); await tourner(-7.2, -10.4); await coup("agir", 10); var dit := " ".join(j.hud.lignes.map(func(x: Variant) -> String: return str(x))); await lire(); verif("Suie remercie pour les cinq chatons (%s)" % dit.left(80), dit.length() > 10)

func e79() -> void: # le Panier, salle 1 : la livreuse
	await partie("panier", Vector3(0, 0, 40), ["bloc", "tortue", "piment"], ["patte_o", "patte_e", "patte_s"]); await aller(0, 27, 0.3, 6.0); await aller(0, 24.9, 0.12, 3.0); await tourner(0, 10); choisir("tortue"); await tic(3); await coup("peindre", 10); var t: Node3D = h.copies[-1]; verif("tortue au bord du lac", t.id == "tortue" and j.monde.brulant(t.global_position))
	var p := await peint("piment", t.global_position.x, t.global_position.z, 6); verif("piment sur son dos (%s)" % [p.global_position.snappedf(0.1) if p else null], p != null and p.global_position.y > -0.2); await attendre(func() -> bool: return Etat.fait("bouchon_v1"), 22.0); verif("elle traverse, mange, chauffe : boum (%s)" % t.global_position.snappedf(0.1), Etat.fait("bouchon_v1")); verif("Ougo n'a pas bouge d'une flamme", Etat.vie == Etat.vie_max); await tic(70)
	await coup("effacer", 20); await aller(0, 25.0, 0.2, 3.0); t = await peint("tortue", 0, 22.6, 10); await bondir(t.global_position.x, t.global_position.z); await tic(90 * 11); verif("elle sert de bac (%s)" % t.global_position.snappedf(0.1), t.global_position.z < 10.0 and Etat.vie == Etat.vie_max); await sauter_vers(0, 2); await aller(-0.6, 5.2, 0.4, 3.0); await aller(0, 0, 0.5, 5.0); await aller(0, -10, 0.5, 6.0); verif("la rotonde", h.global_position.z < -9.0 and Etat.vie == Etat.vie_max)
	await partie("panier", Vector3(0, 0, 26), ["grenouille", "piment", "tambour"]); choisir("grenouille"); await aller(0, 26.6, 0.1, 2.0); await tourner(0, 0); await tic(3); await coup("peindre", 25); var g: Node3D = h.copies[-1]; p = await pimenter(g); await tic(300); verif("une grenouille ne lance pas le piment jusqu'au bout", not Etat.fait("bouchon_v1"))

func e80() -> void: # salle 2 : la tortue volante
	await partie("panier", Vector3(0, 0, -8), ["bloc", "tortue", "piment", "geyser"], ["bouchon_v1"]); await aller(1.6, -14, 0.2, 5.0); await tourner(10, -14); choisir("tortue"); await tic(3); await coup("peindre", 10); var t: Node3D = h.copies[-1]; verif("tortue au sol", t.id == "tortue" and t.global_position.y < 0.2); await tic(90 * 5); verif("elle bute au pied de la corniche (%s)" % t.global_position.snappedf(0.1), t.global_position.x > 5.4 and t.global_position.y < 0.3)
	await aller(4.4, -11.4, 0.3, 3.0); var g := await peint("geyser", t.global_position.x, t.global_position.z, 6); verif("un geyser juste dessous (%s)" % [g.global_position.snappedf(0.1) if g else null], g != null); var haut := [0.0]; await attendre(func() -> bool: haut[0] = maxf(haut[0], t.global_position.y); return j.monde.est_actif("dv"), 26.0); verif("elle s'envole, passe la chatiere et s'endort sur la dalle (%s, %.1f)" % [t.global_position.snappedf(0.1), haut[0]], j.monde.est_actif("dv")); await tic(60); verif("la porte s'ouvre", Etat.fait("porte_v2")); await aller(-6, -14.5, 0.5, 6.0); await aller(-16, -14.5, 0.5, 6.0); verif("on passe", h.global_position.x < -15)
	# le geyser d'abord, la tortue ensuite
	await partie("panier", Vector3(0, 0, -8), ["bloc", "tortue", "piment", "geyser"], ["bouchon_v1"]); await aller(4.0, -14, 0.2, 5.0); g = await peint("geyser", 6.2, -14, 6); verif("geyser au pied de la corniche", g != null); await aller(1.4, -14, 0.2, 5.0); await tourner(10, -14); choisir("tortue"); await tic(3); await coup("peindre", 10); await attendre(func() -> bool: return j.monde.est_actif("dv"), 30.0); verif("dans l'autre ordre aussi", j.monde.est_actif("dv"))
	# Ougo ne passe pas la chatiere
	await partie("panier", Vector3(0, 0, -8), ["bloc", "tambour", "geyser"], ["bouchon_v1"]); h.global_position = Vector3(8.2, 3.8, -14); await tic(20); h.e.dir = Vector2(1, 0); await tic(120); h.e.dir = Vector2.ZERO; verif("Ougo est trop grand pour la chatiere (%.1f)" % h.global_position.x, h.global_position.x < 9.4)

func e81() -> void: # salle 3 : le retardateur
	var suite := [Vector2(-43.6, -10.6), Vector2(-45.0, -16.0), Vector2(-43.6, -21.6), Vector2(-39.6, -26.2), Vector2(-34.6, -27.4)]
	for glace in [false, true]:
		await partie("panier", Vector3(-22, 0, -14.5), ["bloc", "tortue", "piment", "glacon"], ["bouchon_v1", "porte_v2"]); await aller(-23.4, -8.8, 0.5, 5.0); await aller(-31, -5.4, 0.5, 5.0); await aller(-35.6, -6.4, 0.2, 5.0); await aller(-37.8, -7.0, 0.2, 4.0)
		if glace: await peint("glacon", -38.25, -4.85, 20)
		await tourner(-38.25, -4.85); var p := await peint("piment", -38.1, -5.9 if not glace else -4.85, 3); verif("piment entre la flamme et la croute (%s)" % [p.global_position.snappedf(0.1) if p else null], p != null); var c := meca("couvercle_v"); var haut := [0.0]
		for q in suite: await aller(q.x, q.y, 0.7, 6.0)
		if h.global_position.y < 0.6 and c.phase == 0: await bondir(-33, -27.2); await aller(-33, -27.2, 0.4, 1.0)
		await attendre(func() -> bool: haut[0] = maxf(haut[0], h.global_position.y); return h.global_position.y > 6.6, 6.0)
		if not glace: verif("sans glace, le couvercle est deja parti (%.1f, vie %d)" % [haut[0], Etat.vie], haut[0] < 3.0)
		else: verif("la glace fait patienter le piment : le couvercle emporte Ougo (%.1f)" % haut[0], haut[0] > 6.6); verif("sans une flamme de moins", Etat.vie == Etat.vie_max)
	await sauter_vers(-33, -33); await aller(-33, -33.4, 0.3, 4.0); await tic(60); verif("la porte d'en haut s'ouvre", Etat.fait("porte_v3")); await aller(-33, -41.0, 0.5, 6.0); await aller(-24, -41.5, 0.5, 6.0); await aller(-13.0, -41.5, 0.4, 8.0); verif("on descend chez Ronron", h.global_position.x > -14.0 and h.global_position.y < 0.6)

func tourne_autour(a: float, r: float) -> void: await aller(3 + sin(a) * r, -41.5 + cos(a) * r, 0.5, 3.0)   # une position sur l'anneau de Ronron
func e82() -> void: # le gardien : gourmand, joueur, perche
	await partie("panier", Vector3(-10.4, 0, -41.5), ["bloc", "tortue", "piment", "geyser"], ["bouchon_v1", "porte_v2", "porte_v3", "patte_o", "patte_e", "patte_s"]); var r: Ronron = j.monde.boss; await tic(30); verif("Ronron boude", r.etat == "guette" and r.coups == 0)
	var pris := [false]; for essai in 4: # un piment par terre, trois pas de recul
		var v := (h.global_position - r.centre) * Vector3(1, 0, 1); var cote := Vector3(-v.z, 0, v.x).normalized(); await peint("piment", h.global_position.x + cote.x * 1.6, h.global_position.z + cote.z * 1.6, 6); var a := atan2(v.x, v.z); for i in 4: await tourne_autour(a + (i + 1) * 0.13, 13.2)
		if await attendre(func() -> bool: return r.etat == "chaud", 5.0): pris[0] = true; break
	verif("il bondit sur le piment et l'avale", pris[0]); var vie := Etat.vie; for i in 40:
		if h.proche == r: break
		await aller(h.global_position.x + (r.global_position.x - h.global_position.x) * 0.3, h.global_position.z + (r.global_position.z - h.global_position.z) * 0.3, 0.3, 0.5)
	await coup("agir", 10); verif("premiere main : le ventre (vie %d)" % vie, r.coups == 1); await tic(130); verif("il retourne sur son ilot", r._loin_ilot() == false)
	pris[0] = false; for essai in 4: # le piment au bout de la liane, en marchant autour de lui
		if h != j.heros: break
		var v := (h.global_position - r.centre) * Vector3(1, 0, 1); var a := atan2(v.x, v.z); await coup("effacer", 12); await tourner(h.global_position.x + cos(a) * 3, h.global_position.z - sin(a) * 3); await peint("piment", h.global_position.x + cos(a) * 1.6, h.global_position.z - sin(a) * 1.6, 6); await coup("liane", 6)
		for i in 26:
			if h != j.heros or r.etat == "chaud" or r.suite == "rapporte": break
			await tourne_autour(a + (i + 1) * 0.16, 13.4)
		if await attendre(func() -> bool: return r.etat == "chaud", 3.0): pris[0] = true; break
	verif("il attrape le piment qui court (vie %d)" % Etat.vie, pris[0]); await _rejoindre(r); await coup("agir", 10); verif("deuxieme main : le dos (reste %.1f s, vie %d)" % [r.chrono, Etat.vie], r.coups == 2); await tic(120); verif("il se perche", r.global_position.y > 4.0)
	var w := (h.global_position - r.centre) * Vector3(1, 0, 1); var ici := r.centre + w.normalized() * 4.4; await coup("effacer", 12); await aller(ici.x, ici.z, 0.4, 3.0); Etat.vie = 4; w = w.normalized(); var g: Node3D = null; var haut := [0.0]; pris[0] = false
	for essai in 4:
		h.tout_effacer(); await tic(10); g = await peint("geyser", h.global_position.x + w.z * 1.6 - w.x * 0.6, h.global_position.z - w.x * 1.6 - w.z * 0.6, 6); if g == null: w = -w; continue
		await peint("piment", g.global_position.x, g.global_position.z, 6); if await attendre(func() -> bool: return r.etat == "chaud", 8.0): pris[0] = true; break
	verif("la vapeur lui sert un piment sous le nez", pris[0]); var b := await peint("bloc", g.global_position.x, g.global_position.z, 6); await attendre(func() -> bool: return g.leve <= 0.0 and b.global_position.y < 0.4, 6.0); await bondir(b.global_position.x, b.global_position.z); await attendre(func() -> bool: haut[0] = maxf(haut[0], h.global_position.y); return h.proche == r, 8.0); verif("la vapeur porte Ougo jusqu'a son front (%.1f, reste %.1f s)" % [haut[0], r.chrono], h.proche == r); await coup("agir", 30); verif("troisieme main : la tete. Ronron est gueri", Etat.fait("ronron") and r.fini)
	await tic(90 * 7); await lire(); await tic(90 * 4); verif("retour au volcan (%s)" % j.monde.nom, j.monde.nom == "volcan")
func _rejoindre(r: Ronron) -> void: # passer l'anneau de lave sur la tortue, vers l'ilot
	var v := ((h.global_position - r.centre) * Vector3(1, 0, 1)).normalized(); await coup("effacer", 8); var q := r.centre + v * 11.4; await aller(q.x, q.z, 0.15, 3.0); await tourner(r.centre.x, r.centre.z); choisir("tortue"); await tic(3); await coup("peindre", 12); if h.copies.is_empty(): return
	var t: Node3D = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); q = t.global_position - v * 0.7; await aller(q.x, q.z, 0.15, 1.5); await sauter_vers(r.centre.x, r.centre.z); q = r.centre + v * 4.6; await aller(q.x, q.z, 0.4, 2.0)

func e83() -> void: # les portes du volcan, et la sortie de chaque grotte : on la touche de face, et on ne se coince ni dessus ni a cote
	for c in [["vallee", "porte_volcan"], ["volcan", "retour_vallee_v"], ["volcan", "porte_panier"]]: await porte_sure(c[0], c[1])
	for c in [["grotte", "sortie"], ["ventre", "sortie_v"], ["arbre", "sortie_a"], ["glacier", "sortie_g"], ["panier", "sortie_p"]]:
		await partie(c[0], Vector3(0, 0, 47), []); var pris := []
		for x in [-5.0, -4.2, -3.5, 3.5, 4.2, 5.0]:
			h = j.heros; Etat.vie = 4; h.global_position = Vector3(x * 0.8, 0.2, 48.5); await tic(10); h.e.dir = Vector2(x * 0.06, 1.0); await tic(80); h.e.dir = Vector2.ZERO; var o := h.global_position; if not await evade(): pris.append([x, o.snappedf(0.1)])
		h = j.heros; h.global_position = Vector3(0, 0.2, 46); await tic(10); await aller(0, 49.6, 0.3, 3.0); await tourner(0, 52); await tic(10); verif("%s : on ressort de face, sans se coincer a cote %s" % [c[0], pris], pris.is_empty() and h.proche != null and h.proche.get("g") == "passage"); await coup("agir", 60); h = j.heros; verif("   dehors, debout (%s)" % j.monde.nom, j.monde.nom != c[0] and h.au_sol)

func e84() -> void: # le Panier ne se contourne pas : poils de chat, course au couvercle, front du chat
	for d in [14, 26]: # une tortue peinte en plein saut, au pied de la corniche
		await partie("panier", Vector3(0, 0, -8), ["bloc", "tortue", "piment"], ["bouchon_v1"]); await aller(6.2, -14, 0.2, 5.0); h.e.dir = Vector2(1, 0); await tic(40); h.e.dir = Vector2.ZERO; await tourner(20, -14); choisir("tortue"); await tic(3); h.e.tenir_saut = true; h.e.coup("saut"); await tic(d); h.e.coup("peindre"); await tic(3); h.e.tenir_saut = false; await tic(20); var haut := h.copies.filter(func(c: Node3D) -> bool: return c.global_position.y > 2.0); verif("pas de tortue peinte sur la corniche en sautant (%d)" % d, haut.is_empty())
	await partie("panier", Vector3(0, 0, -8), ["bloc", "tortue", "rondin", "grenouille"], ["bouchon_v1"]); h.global_position = Vector3(8.2, 3.8, -14); await tic(20); h.e.dir = Vector2(1, 0); await tic(30); h.e.dir = Vector2.ZERO; await tourner(20, -14); for id in ["tortue", "rondin", "grenouille", "bloc"]: choisir(id); await tic(3); await coup("peindre", 5)
	verif("sur la corniche, rien ne tient sur les poils", h.copies.is_empty() and j.hud.avis.contains("poils"))
	await partie("panier", Vector3(-22, 0, -14.5), ["graine", "tambour", "bloc"], ["bouchon_v1", "porte_v2"]); h.global_position = Vector3(-33.0, 0.2, -29.6); await tic(20); await tourner(-33, -40); for id in ["graine", "tambour", "bloc"]: choisir(id); await tic(3); await coup("peindre", 5)
	verif("au pied du balcon non plus", h.copies.is_empty())
	# sans glace, meme en partant du meilleur endroit, le couvercle part avant Ougo
	for q in [[-38.02, -6.44, -38.94, -7.36, false], [-38.02, -6.44, -40.96, -9.38, true]]:
		await partie("panier", Vector3(-22, 0, -14.5), ["piment"], ["bouchon_v1", "porte_v2"]); h.global_position = Vector3(q[2], 0.2, q[3]); await tic(20); var r := await course_couvercle(q[0], q[1], 9.95); verif("sans glace, il part sans Ougo (%.2f s d'avance, vie %d)" % [-r[0], Etat.vie], r[0] < -0.2 and not r[1])
	# avec la glace, meme un coureur peu precis a le temps
	for ray: float in [10.0, 11.2, 11.6]:
		await partie("panier", Vector3(-22, 0, -14.5), ["bloc", "piment", "glacon"], ["bouchon_v1", "porte_v2"]); h.global_position = Vector3(-37.8, 0.2, -7.0); await tic(20); await peint("glacon", -38.25, -4.85, 20); var r := await course_couvercle(-38.25, -4.85, ray); verif("avec la glace, rayon %.1f : Ougo y est %.2f s avant" % [ray, r[0]], r[0] > 0.6)
	# etage du chat : deux blocs ne suffisent pas ; et la victoire remet toutes les flammes
	await partie("panier", Vector3(3, 0, -37.0), ["bloc", "piment"], ["bouchon_v1", "porte_v2", "porte_v3"]); var c: Ronron = j.monde.boss; c.coups = 2; c.etat = "guette"; c.chrono = 9.0; c.global_position = c.centre + Vector3.UP * Ronron.PERCHE; c._couleur(); await peint("bloc", 4.6, -37.0, 30); await peint("bloc", 4.6, -37.0, 30); await peint("piment", 4.6, -37.0, 90); verif("un piment sur deux blocs est trop bas pour le chat perche", c.etat != "chaud")
	h.tout_effacer(); c.etat = "chaud"; c.chrono = 9.0; Etat.vie = 1; h.global_position = Vector3(3, 0.1, -36.6); await tic(5); verif("du sol, on ne touche pas son front", c.invite() == ""); h.global_position = Vector3(3, 3.7, -37); await tic(2); await coup("agir", 5); verif("gueri : toutes les flammes reviennent", c.fini and Etat.vie == Etat.vie_max); await tic(150); verif("il descend poser son menton par terre (%s)" % c.global_position.snappedf(0.1), c.global_position.y < 0.3)
	# en retard sous le couvercle : on ressort a cote, sans mal
	await partie("panier", Vector3(-22, 0, -14.5), ["piment"], ["bouchon_v1", "porte_v2"]); var k := meca("couvercle_v"); j.monde.etats["bulle_v3"] = true; await tic(3); j.monde.etats["bulle_v3"] = false; await attendre(func() -> bool: return k.leve > 5.0, 4.0); h.global_position = Vector3(-33, 0.1, -27.2); h.velocity = Vector3.ZERO; var bas := 0.0
	for i in 400: await tic(1); bas = minf(bas, h.global_position.y)
	verif("sous le couvercle qui retombe : on ressort a cote (au plus bas %.1f, vie %d)" % [bas, Etat.vie], bas > -2.0 and Etat.vie == Etat.vie_max and h.au_sol)
func course_couvercle(px: float, pz: float, r0: float) -> Array: # peint le piment, court au plus court ; rend [avance d'Ougo sur le couvercle en secondes, emporte ?]
	await cible(px, pz); choisir("piment"); await tic(3); h.e.coup("peindre"); await tic(1); h.e.vise = null; var ce := Vector2(-33, -16); var but := Vector2(-33, -27.2); var c := meca("couvercle_v"); var s := 0.0; var ps := 1.0 / Engine.physics_ticks_per_second; var saut := 99.0; var part := 99.0
	while s < 10.0 and h.global_position.y < 6.6:
		var ici := Vector2(h.global_position.x, h.global_position.z); var d := but - ici; var pr := Geometry2D.get_closest_point_to_segment(ce, ici, but)
		if pr.distance_to(ce) < r0 - 0.05: var a := atan2(ici.x - ce.x, ici.y - ce.y); var da := acos(clampf(r0 / ici.distance_to(ce), 0.0, 1.0)) + 0.06; d = ce + Vector2(sin(a - da), cos(a - da)) * (r0 / cos(0.06)) - ici
		h.e.dir = d.normalized() if d.length() > 0.2 else Vector2.ZERO
		if (but - ici).length() < 2.1 and saut > 98.0: saut = s; h.e.tenir_saut = true; h.e.coup("saut")
		if c.phase == 1 and part > 98.0: part = s
		await tic(1); s += ps
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; return [part - saut, h.global_position.y > 6.6]
func e85() -> void: # le volcan ne se contourne pas : tortues en plein saut, traineau, course a pied, tortue qui se tire elle-meme
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue"]); await aller(-29.6, 7.8); choisir("tortue"); await tourner(-49, 7.8); await tic(3); await coup("peindre", 10); var t: Node3D = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); h.e.tenir_saut = true; h.e.dir = Vector2(-1, 0); h.e.coup("saut"); await tic(14); h.e.coup("peindre"); await tic(3); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("pas de tortue peinte en plein saut", h.copies.size() == 1 and h.copies[0] == t)
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue"]); await aller(-29.6, 7.8); await tourner(-49, 7.8); choisir("tortue"); await tic(3); await coup("peindre", 10); t = h.copies[-1]; var b := await peint("bloc", t.global_position.x, t.global_position.z, 20); await bondir(b.global_position.x, b.global_position.z); await tic(5); choisir("tortue"); await tourner(-59, 7.8); await tic(5); await coup("peindre", 5); verif("ni depuis un bloc pose sur la tortue", h.copies.size() == 2)
	await partie("volcan", Vector3(-36, 0, 54), ["traineau", "piment", "bloc"]); await aller(-37.6, 54, 0.15, 3.0); await tourner(-60, 54); choisir("traineau"); await tic(3); await coup("peindre", 20); t = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); await tic(50); await attendre(func() -> bool: return h.monture == null, 5.0); await tic(20); verif("le traineau s'arrete au voile (%.1f)" % h.global_position.x, h.global_position.x > -41.6)
	await partie("volcan", Vector3(14, 0, -40), ["bloc"]); await aller(14, -41.6, 0.3, 3.0); var c := meca("course_v"); await coup("agir", 10); var a: Vector3 = c.d.pts[0]; h.global_position = a + Vector3.UP * 0.6; h.velocity = Vector3.ZERO; await tic(6); verif("la course ne compte pas les anneaux sans tortue", c.rang == 0)
	await partie("volcan", Vector3(-28, 0, 8), ["bloc", "tortue", "piment"]); await aller(-29.4, 7.8); await tourner(-49, 7.8); t = await peint("tortue", -32.0, 7.8, 10); b = await peint("bloc", -32.4, 7.8, 20); var p := await peint("piment", -32.4, 7.8, 20); verif("piment sur le bloc, bloc sur la tortue (%s)" % [p.global_position.snappedf(0.1) if p else null], p != null and p.global_position.y > 0.9); await tic(270); verif("elle ne court pas apres ce qu'elle porte (%.1f)" % t.global_position.x, t.global_position.x > -33.0)
	await partie("volcan", Vector3(0, 0, -30), ["bloc", "grenouille"], ["vu_bassine"]); verif("sans la tortue, on sait ou aller la chercher (%s)" % j.objectif(), j.objectif().contains("caillou"))
func e86() -> void: # l'est et le sud ne se contournent pas : massifs, vapeur, fuites, couvercle
	await partie("volcan", Vector3(29, 0, 49), ["bloc", "feu", "piment", "tortue"]); await aller(33.3, 49, 0.12, 5.0); await tourner(50, 49); choisir("tortue"); await tic(3); await coup("peindre", 20); var t: Node3D = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); await aller(t.global_position.x + 0.7, 49, 0.12, 2.0); await sauter_vers(50, 49); h.e.dir = Vector2(1, 0); await tic(40); h.e.dir = Vector2.ZERO; await tourner(50, 49); var n := h.copies.size(); verif("contre le rideau (%s)" % h.global_position.snappedf(0.1), h.global_position.x > 39.2)
	for id in ["feu", "piment"]: choisir(id); await tic(3); await coup("peindre", 5)
	verif("on ne peint pas a travers la vapeur (%d)" % (h.copies.size() - n), h.copies.size() == n and j.hud.avis.contains("vapeur"))
	await partie("volcan", Vector3(29, 0, 49), ["bloc", "feu", "piment", "grenouille", "tortue"]); Etat.ocre_max = 4; await aller(30.0, 49.0, 0.15, 3.0); await tourner(50, 49); choisir("grenouille"); await tic(3); await coup("peindre", 30); var gx: float = h.copies[-1].global_position.x; await aller(gx - 1.4, 49.0, 0.12, 3.0); await aller(gx - 1.0, 51.8, 0.2, 3.0); await peint("feu", gx + 0.0, 50.2, 10); await aller(gx - 2.0, 50.2, 0.2, 3.0); await aller(gx - 1.45, 49, 0.12, 2.0); var p := await peint("piment", gx, 49, 2); await tic(300); verif("un piment allume s'eteint en passant la vapeur (%s)" % [p.global_position.snappedf(0.1) if is_instance_valid(p) else null], not Etat.fait("bouchon_3"))
	var hauts := []; for q in [[54, -30], [54, 18], [46, -6], [72, -6], [54, 40], [66, 49], [-57, 47], [-70, 47]]: hauts.append(snappedf(j.monde.hauteur(q[0], q[1]), 0.1))
	verif("les massifs sont hors de portee %s" % [hauts], hauts.all(func(y: float) -> bool: return y > 11.0))
	await partie("volcan", Vector3(58, 0, 0), ["bloc", "tortue"], ["bouchon_2"]); var v := meca("voile_e"); await tic(20); verif("la vapeur ferme la poche tant que ca fuit", v.coll.collision_layer == 16); j.monde.etats["fuite_1"] = true; j.monde.etats["fuite_2"] = true; await tic(1); Etat.faire("patte_e"); await tic(5); verif("une fois la Patte chaude, la vapeur est partie", v.coll.collision_layer == 0)
	await partie("volcan", Vector3(58, 0, 0), ["bloc"], ["bouchon_2"]); var c := meca("couvercle_e"); await attendre(func() -> bool: return c.leve > 1.9, 12.0); h.global_position = Vector3(59, 0.1, 5.9); h.velocity = Vector3.ZERO; var bas := 0.0
	for i in 700: await tic(1); bas = minf(bas, h.global_position.y)
	verif("sous le couvercle : il attend au-dessus de la tete (%.2f, vie %d, %.1f)" % [bas, Etat.vie, c.leve], bas > -0.6 and Etat.vie == Etat.vie_max); await aller(55, 3.6, 0.4, 4.0); await tic(120); verif("puis il se repose", c.leve < 3.0)
func e87() -> void: # viser sa carapace au casque y pose le feu, et les textes disent le bon geste
	await partie("volcan", Vector3(0, 0, -54), ["bloc", "tortue", "feu", "piment"], ["vu_bassine"]); await aller(0, -52.6, 0.15, 3.0); await tourner(0, -40); choisir("tortue"); await tic(3); await coup("peindre", 20); var t: Node3D = h.copies[-1]; await bondir(t.global_position.x, t.global_position.z); await tic(10)
	for q in [Vector2(0.5, 0.0), Vector2(0.0, 0.6)]: var f := await peint("feu", h.global_position.x + q.x, h.global_position.z + q.y, 20); verif("feu vise au casque a %s : sur la carapace" % q, f != null and is_instance_valid(f) and Vector2(f.global_position.x - t.global_position.x, f.global_position.z - t.global_position.z).length() < 1.3 and f.global_position.y > -0.3)
	await partie("toundra", Vector3(1.5, 0, 25), [], ["cristal_v", "cristal_r", "cristal_b", "mammouth"]); verif("la toundra annonce le volcan (%s)" % j.objectif(), "sud-est" in j.objectif())
func clavier(id: String, de: Vector2, vers: Vector2, att := 6) -> Node3D: # comme au clavier : aller a de, se tourner vers, peindre droit devant, sans aucune visee precise
	choisir(id); await aller(de.x, de.y, 0.15, 4.0); await tourner(vers.x, vers.y); await tic(4); var n: Array = h.copies.duplicate(); await coup("peindre", att)
	for c in h.copies: if is_instance_valid(c) and c not in n: return c
	return null
func e88() -> void: # au clavier, sans viser : les enigmes du volcan laissent une vraie marge
	for x in [-24.2, -25.0]: await partie("volcan", Vector3(-23.4, 0, -20), ["bloc", "tortue"]); var t := await clavier("tortue", Vector2(x, -20), Vector2(-40, -20)); await tic(180); verif("lac Moustache : peinte depuis x %.1f, la tortue se reveille" % x, t != null and t.global_position.x < -27.6)
	for x in [30.0, 31.2, 32.2]:
		await partie("volcan", Vector3(28, 0, 49), ["bloc", "grenouille", "piment", "lianepont", "tortue"]); var g := await clavier("grenouille", Vector2(x, 49), Vector2(50, 49), 30); if g == null: verif("grenouille depuis %.1f" % x, false); continue
		await clavier("piment", Vector2(g.global_position.x - 1.4, 49), Vector2(50, 49), 6); await tic(170); await aller(29.6, 46.8, 0.3, 3.0); await aller(33.0, 47.0, 0.3, 3.0); await clavier("lianepont", Vector2(33.2, 49), Vector2(50, 49), 10); await attendre(func() -> bool: return Etat.fait("bouchon_3"), 7.0); verif("Douves : grenouille peinte depuis x %.1f, la meche atteint le piment" % x, Etat.fait("bouchon_3"))
	await partie("panier", Vector3(0, 0, -8), ["bloc", "tortue", "piment", "geyser"], ["bouchon_v1"]); await clavier("tortue", Vector2(1.6, -14), Vector2(10, -14), 10); await tic(360); await clavier("geyser", Vector2(4.6, -13.6), Vector2(12, -13.6)); await tic(200); var tv: Node3D = h.copies[0]; await clavier("geyser", Vector2(5.6, -12.9), Vector2(tv.global_position.x, tv.global_position.z)); verif("un second geyser remplace le premier, la tortue reste (%s)" % [h.copies.map(func(c: Node3D) -> String: return c.id)], h.copies.size() == 2 and is_instance_valid(tv) and tv.id == "tortue")
	await partie("volcan", Vector3(18, 0, 11), ["feu", "piment", "bloc"], ["camp_v"]); await peint("feu", 18.8, 7.6, 10); var p := await peint("piment", 18.0, 7.6, 4); h.global_position = Vector3(18, 0.2, 14); await attendre(func() -> bool: return not is_instance_valid(p) or p.mort, 5.0); verif("loin des voiles, la vapeur n'eteint rien", (not is_instance_valid(p) or p.mort) and not "Pschitt" in j.hud.avis)
	for f in get_tree().get_nodes_in_group("chaud"): if f is Node3D and f.global_position.y < 1.0 and f.global_position.x < -40.0 and f.global_position.z > 9.0 and f.global_position.z < 21.0: verif("flamme du canal hors de la paroi %s" % f.global_position.snappedf(0.1), j.monde.hauteur(f.global_position.x, f.global_position.z) < 0.4)
# ------------------------------------------------------------ terre 6 : le Desert des Os qui chantent
func ouvert(id: String) -> bool: return meca(id).coll.collision_layer == 0
func e89() -> void: # chaque chose du Desert et de la grotte existe ; la porte de la Vallee y mene ; 1. Chut !
	await partie("vallee", Vector3(66, 0, 57), ["bloc"]); verif("la porte de l'est est au bout du couloir (%.1f)" % h.global_position.y, h.global_position.y < 0.6); Etat.faire("ronron"); await tic(5); await aller(69.6, 57, 0.3, 5.0); await coup("agir", 160); h = j.heros; verif("elle mene au desert", j.monde.nom == "desert"); h.bloque = false
	await partie("desert", Vector3(-65, 0, 0), ["bloc"]); await tic(120); var c: MecaDesert = null; for x in get_tree().get_nodes_in_group("chanteurs"): if x is MecaDesert and x.d.get("apprend", "") == "grillon": c = x
	verif("de loin, il chante et le sable danse", c.chante and j.monde.danse_en(Vector3(-56, 0, 0))); verif("on marche jusqu'a lui a pied sec", await aller(-55.6, 0.0, 0.3, 6.0)); verif("il s'est tu, le sable est dur", not c.chante and not j.monde.danse_en(h.global_position))
	await tourner(-54, 0); await coup("agir", 10); verif("grillon appris", Etat.connus.has("grillon")); j.hud.ecran = ""; h.bloque = false; await tic(5); await coup("agir", 4); j.hud.fermer_carte() if j.hud.has_method("fermer_carte") else null; await tic(60); await aller(-47, 0, 0.5, 6.0); verif("de l'autre cote (%s)" % h.global_position.snappedf(0.1), h.global_position.x > -49)
	await partie("desert", Vector3(-60, 0, 7.6), ["bloc"]); await tic(60); h.e.dir = Vector2(1, 0); await tic(360); h.e.dir = Vector2.ZERO; await tic(40); verif("loin de lui, le sable recrache Ougo (%s)" % h.global_position.snappedf(0.1), h.global_position.x < -50 and Etat.vie == Etat.vie_max)
func e90() -> void: # 2. la pierre qui plonge
	for q in [["bloc", -20.0, -15.0, -20.0, -12.4], ["bloc", -18.0, -15.0, -17.4, -12.6], ["bloc", -21.5, -16.5, -22.0, -12.0]]:
		await partie("desert", Vector3(-18, 0, -10), [q[0], "grillon"]); var b := await clavier(q[0], Vector2(q[1], q[2]), Vector2(-20, -30), 20); var g := await clavier("grillon", Vector2(q[3], q[4]), Vector2(-20, -30), 10); verif("bloc et grillon poses", b != null and g != null)
		await aller(-16, -6.5, 0.4, 4.0); verif("le grillon chante", await attendre(func() -> bool: return is_instance_valid(g) and g.chante, 3.0)); verif("la pierre plonge, la porte s'ouvre", await attendre(func() -> bool: return Etat.fait("bac1"), 4.0))
	await tic(200); verif("Ougo passe la porte", await aller(-20, -24, 0.8, 8.0) and await aller(-20, -34, 0.6, 5.0))
	await partie("desert", Vector3(-18, 0, -10), ["bloc", "grillon", "rondin", "raptounet"]); await clavier("rondin", Vector2(-20, -15), Vector2(-20, -30), 20); await clavier("grillon", Vector2(-20, -12.4), Vector2(-20, -30), 10); await aller(-16, -6.5, 0.4, 4.0); await tic(300); verif("un rondin ne coule pas", not Etat.fait("bac1"))
func e91() -> void: # 3. la vertebre manquante, et l'os memorise
	await partie("desert", Vector3(-20, 0, -36.6), ["bloc", "grillon"], ["bac1", "porte_b"]); await aller(-20, -38.0, 0.2, 3.0); await tourner(-20, -39.6); verif("l'os se propose (%s)" % [h.proche.invite() if h.proche else ""], h.proche != null); await coup("agir", 10); verif("os appris", Etat.connus.has("os"))
	for q in [[-24.6, -44.0, 0.0], [-24.2, -43.6, 0.15], [-25.0, -44.4, -0.15]]:
		await partie("desert", Vector3(-22, 0, -46), ["bloc", "grillon", "os"], ["bac1", "porte_b"]); await tic(60); verif("la porte est fermee", not ouvert("cotes_1")); await clavier("os", Vector2(q[0], q[1]), Vector2(q[0] - 5.0, q[1] + q[2] * 5.0), 40); verif("os pose, la porte s'ouvre", ouvert("cotes_1"))
	await aller(-27, -42.6, 0.4, 5.0); await aller(-29.0, -43.4, 0.4, 5.0); await aller(-33, -44, 0.5, 5.0); verif("passe, pour toujours (%s)" % h.global_position.snappedf(0.1), Etat.fait("cotes_1") and h.global_position.x < -31)
func e92() -> void: # 4. au bout du fil, puis la Voix grave
	await partie("desert", Vector3(-46, 0, -44), ["bloc", "grillon", "os"], ["bac1", "porte_b", "cotes_1"]); var g := await clavier("grillon", Vector2(-47.6, -44), Vector2(-60, -44)); await aller(-41, -44, 0.4, 4.0); await tic(80); verif("grillon seul : ouverte de loin", ouvert("cotes_2")); await aller(-47.8, -42.0, 0.4, 5.0); await aller(-50.6, -44, 0.3, 2.0); await tic(20); verif("et fermee au nez d'Ougo", not ouvert("cotes_2") and not Etat.fait("cotes_2"))
	for q in [[-46.6, -44.0, -44.1, 0.0], [-46.2, -43.6, -44.5, 0.1], [-47.0, -44.4, -43.8, -0.1]]:
		await partie("desert", Vector3(-45, 0, -44), ["bloc", "grillon", "os"], ["bac1", "porte_b", "cotes_1"]); await clavier("os", Vector2(q[0], q[1]), Vector2(q[0] - 5, q[1] + q[3] * 5), 20); g = await clavier("grillon", Vector2(q[2], -44), Vector2(-60, -44), 20)
		await aller(-46.5, -41.6, 0.4, 4.0); await aller(-51.2, -43.6, 0.15, 4.0); verif("os puis grillon : elle s'ouvre devant Ougo (grillon %s)" % [g.global_position.snappedf(0.1) if is_instance_valid(g) else null], await attendre(func() -> bool: return ouvert("cotes_2"), 3.0))
	await aller(-51.0, -43.4, 0.3, 3.0); await aller(-55, -44, 0.5, 4.0); verif("passe", Etat.fait("cotes_2")); await aller(-60.6, -44, 0.4, 5.0); await tic(5); verif("la Voix grave se propose", h.proche != null and h.proche.id == "voix_o"); await coup("agir", 160); verif("la Voix grave chante", Etat.fait("voix_o"))
func e93() -> void: # la Plage, la coquille ; 5. sous la coquille
	await partie("desert", Vector3(20, 0, -5.4), ["bloc", "grillon"]); await aller(20, -7.0, 0.3, 3.0); await tourner(20, -9); verif("la coquille se propose", h.proche != null and h.proche.invite() != ""); verif("elle chante a cote d'Ougo", h.proche.chante); await coup("agir", 10); verif("coquille apprise", Etat.connus.has("coquille"))
	for q in [[29.9, -33.0, 0.0], [29.7, -32.7, -0.1], [30.1, -33.3, 0.1]]:
		await partie("desert", Vector3(26, 0, -33), ["bloc", "grillon", "coquille"]); var g := await clavier("grillon", Vector2(q[0], q[1]), Vector2(q[0] + 5, q[1] + q[2] * 5), 12); verif("grillon sur l'argile (%s)" % j.hud.avis, g != null); choisir("coquille"); await coup("peindre", 60); verif("la coquille le couvre, il chante, la porte s'ouvre", h.copies.size() == 2 and is_instance_valid(g) and g.hote != null and g.chante and ouvert("cotes_3"))
	await aller(30.6, -34.2, 0.3, 3.0); await aller(32.6, -34.2, 0.3, 3.0); await aller(36.5, -33, 0.5, 4.0); verif("passe (%s)" % h.global_position.snappedf(0.1), Etat.fait("cotes_3"))
	await partie("desert", Vector3(24, 0, -33), ["bloc", "grillon"]); var n := h.copies.size(); await clavier("bloc", Vector2(24, -33), Vector2(30, -33), 10); verif("rien ne tient sur le sel (%s)" % j.hud.avis, h.copies.size() == n)
func e94() -> void: # 6. la barque qui se croit vide, puis la Voix douce
	for q in [[45.0, 0.0], [44.6, 0.3], [45.3, -0.3]]:
		await partie("desert", Vector3(44, 0, -34), ["bloc", "grillon", "coquille"], ["cotes_3"]); var g := await clavier("grillon", Vector2(q[0], -33 + q[1]), Vector2(30, -33 + q[1]), 10); var c := await clavier("coquille", Vector2(q[0], -33 + q[1]), Vector2(60, -33 + q[1]), 20); verif("grillon et coquille", g != null and c != null); if c == null: continue
		await aller(c.global_position.x - 1.2, c.global_position.z, 0.3, 2.0); await tic(4); await coup("agir", 10); verif("Ougo est blotti", h.monture == c); await attendre(func() -> bool: return c.global_position.x > 59.0, 14.0); verif("la barque traverse (%.1f)" % c.global_position.x, c.global_position.x > 58.5 and h.monture == c)
	await coup("saut", 20); verif("Ougo ressort (%s)" % h.global_position.snappedf(0.1), h.monture == null); await aller(64.4, -33, 0.5, 6.0); await tic(5); await coup("agir", 160); verif("la Voix douce chante", Etat.fait("voix_n"))
	await partie("desert", Vector3(44, 0, -33), ["bloc", "grillon", "coquille"], ["cotes_3"]); await aller(60, -33, 0.5, 6.0); verif("debout, on ne passe pas (%.1f)" % h.global_position.x, h.global_position.x < 49.0)
func e95() -> void: # 7. un, deux, trois... dodo !
	for q in [[22.0, 30.0, 0.0], [22.4, 29.7, 0.1], [21.6, 30.3, -0.1]]:
		await partie("desert", Vector3(20, 0, 28), ["bloc", "grillon", "os"]); var s: MecaDesert = meca_g("danseur"); await clavier("os", Vector2(q[0], q[1]), Vector2(q[0] + q[2] * 9, q[1] + 9), 60); verif("la mer danse", meca("mer").danse)
		verif("il fait le grand dos", await attendre(func() -> bool: return s.phase == 4 and s.temps > 0.6, 20.0)); await tic(90); await coup("effacer", 30); verif("fige en grand dos", s.fige == 2)
	await aller(20, 36, 0.5, 4.0); await aller(7, 44, 0.6, 6.0); verif("au bout de la queue", await aller(7.6, 50, 0.3, 6.0)); verif("Ougo monte le grand dos", await aller(42, 50, 0.6, 14.0)); verif("sur la mesa (%s)" % h.global_position.snappedf(0.1), h.global_position.y > 13.0); await aller(57.2, 50, 0.5, 8.0); await tic(5); await coup("agir", 160); verif("la Voix vive chante", Etat.fait("voix_s")); await tic(20); verif("le dos reste pour toujours", meca_g("danseur").fini)
func e96() -> void: # la Dent cachee, les Jumeaux, les mares a surprises
	await partie("desert", Vector3(-24, 0, 50), ["bloc", "grenouille", "grillon"]); await clavier("grenouille", Vector2(-27, 50), Vector2(-50, 50), 4); choisir("grillon"); await tic(20); await coup("peindre", 10)
	if h.copies.size() < 2: await aller(h.copies[0].global_position.x + 1.4, 50, 0.15, 2.0); await tourner(-60, 50); await coup("peindre", 10)
	verif("le grillon vole a travers la cascade, la dent remonte %s" % [h.copies.map(func(o: Node3D) -> Vector3: return o.global_position.snappedf(0.1))], await attendre(func() -> bool: return Etat.fait("dent_geante"), 14.0)); await tic(160); verif("la cascade s'arrete, on passe", await aller(-44, 53, 0.8, 9.0) and await aller(-53.6, 50, 0.7, 6.0))
	await partie("desert", Vector3(-30, 0, 18), ["bloc", "glacon", "grillon"]); var r := await clavier("glacon", Vector2(-30, 19.2), Vector2(-30, 30), 20); verif("un radeau de glace %s" % [r.global_position.snappedf(0.1) if r else null], r != null); choisir("grillon"); await coup("peindre", 10); await aller(-30, 12, 0.5, 5.0); verif("les Jumeaux chantent ensemble %s" % [h.copies.map(func(o: Node3D) -> Vector3: return o.global_position.snappedf(0.1))], await attendre(func() -> bool: return Etat.fait("jumeaux"), 6.0))
	for q in [["sandale_g", 8.0, 20.0], ["sandale_d", -38.0, 10.0], ["dent_lait", 44.0, 20.0], ["poisson_f", 48.0, -11.0]]: await partie("desert", Vector3(q[1], 0, q[2] + 3.5), ["bloc", "grillon"]); await clavier("grillon", Vector2(q[1], q[2] + 3.4), Vector2(q[1], q[2])); await aller(q[1] + 1.0, q[2] + 9.0, 0.6, 5.0); verif("%s remonte" % q[0], await attendre(func() -> bool: return Etat.fait(q[0]), 7.0))
func e97() -> void: # la grotte, salle 1 : la nageuse des sables
	await partie("crane", Vector3(0, 0, 48), ["bloc", "grillon", "tortue"]); await tic(20); await aller(0, 30, 0.5, 9.0); var t := await clavier("tortue", Vector2(0, 28.5), Vector2(0, 10), 10); await tic(240); verif("elle cogne aux barreaux (%s)" % t.global_position.snappedf(0.1), t.global_position.z < 23.5 and t.global_position.z > 19.8)
	await clavier("grillon", Vector2(0, 27.5), Vector2(0, 10), 10); await aller(0, 33.4, 0.4, 4.0); verif("elle nage sous la grille et se gare sur la dalle", await attendre(func() -> bool: return Etat.fait("grille_1"), 20.0)); print("   . ", t.global_position, " ", t.enfoui); await tic(60); verif("Ougo passe", await aller(0, 27, 0.5, 5.0) and await aller(2.5, 14, 0.6, 6.0) and await aller(1.2, 8, 0.6, 6.0))
func e98() -> void: # salle 2 : un pont pour le chant
	await partie("crane", Vector3(0, 0, -8), ["bloc", "grillon", "os", "lianepont"], ["grille_1"]); await clavier("lianepont", Vector2(-8.8, -12), Vector2(-20, -12), 50); verif("le pont est tendu %d" % h.copies.size(), h.copies.size() == 1); await clavier("os", Vector2(-9.6, -12), Vector2(-20, -12), 60); verif("le chant traverse %s" % [h.copies.map(func(o: Node3D) -> Vector3: return o.global_position.snappedf(0.1))], ouvert("cotes_c")); await aller(-9.6, h.copies[0].global_position.z, 0.15, 3.0); await aller(-14.6, h.copies[1].global_position.z, 0.3, 4.0); await aller(-17.5, -12, 0.5, 6.0); verif("passe (%s)" % h.global_position.snappedf(0.1), Etat.fait("cotes_c"))
func e99() -> void: # salle 3 : le sablier du berceau
	await partie("crane", Vector3(-32, 0, -13), ["bloc", "grillon", "os", "coquille"], ["grille_1", "cotes_c"]); var s: MecaDesert = meca_g("sablier"); var o := await clavier("os", Vector2(-33.5, -14.8), Vector2(-33.5, -25), 12); verif("l'os sur la trace (%s)" % j.hud.avis, o != null); var g := await clavier("grillon", Vector2(-32.0, -20.3), Vector2(-45, -20.3), 12); verif("le grillon sur l'argile (%s)" % j.hud.avis, g != null); var c := await clavier("coquille", Vector2(-36, -18.0), Vector2(-36, -30), 20); verif("la coquille sur la colonne %s (%s)" % [c.global_position.snappedf(0.1) if c else null, j.hud.avis], c != null); if c == null: return
	await aller(c.global_position.x, c.global_position.z + 1.1, 0.25, 3.0); await tic(4); await coup("agir", 10); verif("blotti", h.monture == c); await attendre(func() -> bool: return s.haut_b >= 7.9, 14.0); verif("la colonne monte Ougo (%.1f, %.1f)" % [s.haut_b, h.global_position.y], h.global_position.y > 7.5); await coup("saut", 30); verif("debout la-haut (%s)" % h.global_position.snappedf(0.1), h.global_position.y > 7.5); await aller(-36, -25.5, 0.5, 5.0); verif("le volet est passe", Etat.fait("volet_b")); await aller(-36, -31, 0.5, 5.0); await aller(-24, -36, 0.7, 6.0); verif("on descend vers la Reine", await aller(-9, -40, 0.8, 8.0))
func e100() -> void: # la Reine Scorpion, en trois gestes
	await partie("crane", Vector3(-9, 0, -40), ["bloc", "grillon", "os", "coquille"], ["grille_1", "cotes_c", "volet_b"]); var r: Reine = j.monde.boss; await aller(-2.5, -40, 0.4, 4.0); verif("elle se reveille", r.etat != "dort"); await clavier("grillon", Vector2(-1.4, -36.5), Vector2(3.3, -31.8), 6); await aller(-5.8, -41, 0.5, 4.0); verif("elle accourt et s'enlise (%s %s)" % [r.etat, r.global_position.snappedf(0.1)], await attendre(func() -> bool: return r.etat == "enlisee" and r.enfonce > 0.8, 14.0))
	await aller(-2.0, -32.6, 0.6, 5.0); await aller(r.global_position.x - 2.4, r.global_position.z, 0.5, 5.0); verif("le sable la tient", r.etat == "prise"); await tic(4); await coup("agir", 30); verif("premiere main (%d)" % r.coups, r.coups == 1)
	await aller(-4.5, -40, 0.5, 5.0); await attendre(func() -> bool: return r.etat == "guette", 5.0); await tic(20); await clavier("os", Vector2(0, -40), Vector2(8, -40), 8); await clavier("grillon", Vector2(-2.7, -40), Vector2(8, -40), 6); await aller(-5.4, -41.6, 0.5, 4.0); Etat.vie = 4; verif("l'os porte la voix : elle s'enfonce (%s)" % r.etat, await attendre(func() -> bool: return r.etat == "enlisee" and r.enfonce > 0.8, 14.0)); await coup("effacer", 20); await aller(5.4, -38.6, 0.6, 6.0); await tic(4); await coup("agir", 30); verif("deuxieme main (%d, %s)" % [r.coups, r.etat], r.coups == 2)
	await aller(-2.5, -40, 0.5, 6.0); await attendre(func() -> bool: return r.etat == "guette", 5.0); var c := await clavier("coquille", Vector2(-2.5, -40), Vector2(-9, -40), 20); await aller(c.global_position.x + 1.1, c.global_position.z, 0.3, 3.0); await tic(4); await coup("agir", 10); verif("blotti", h.monture == c); verif("elle le pose sur son dos (%s)" % r.etat, await attendre(func() -> bool: return r.etat == "nuque", 20.0)); await tic(40); verif("Ougo tient sur la nuque (%s, %s)" % [h.global_position.snappedf(0.1), r.etat], r.etat == "nuque"); await coup("agir", 30); verif("guerie", Etat.fait("reine") and r.fini)
	await tic(500); verif("aucune fausse note : vie %d" % Etat.vie, Etat.vie > 0)
func e101() -> void: # la course, les Boulepines, les petits scorpions
	await partie("desert", Vector3(-19, 0, 66), ["bloc"]); await tic(60); await coup("agir", 4); var c := meca("course_d"); for p in c.d.pts: await aller(p.x, p.z, 1.0, 5.0)
	await tic(10); verif("la Ruelle des Chut (%s, rang %d)" % [h.global_position.snappedf(0.1), c.rang], Etat.fait("course_d"))
	await partie("desert", Vector3(-4, 0, 24), ["bloc", "grillon"]); await clavier("grillon", Vector2(-4, 23.8), Vector2(-4, 30), 4); await aller(-10.2, 30, 0.5, 5.0); for i in 24: Etat.vie = 4; var q: Vector2 = [Vector2(-10.6, 30), Vector2(-4, 36.4), Vector2(2.6, 30), Vector2(-4, 36.4)][i % 4]; await aller(q.x, q.y, 0.8, 3.0); await tic(40 * (1 - i % 2)); if Etat.fait("camp_d"): break
	verif("les Boulepines s'enlisent en fleurs (%d restent)" % get_tree().get_nodes_in_group("ennemis").size(), Etat.fait("camp_d"))
	await partie("desert", Vector3(-66, 0, 3), ["bloc", "coquille"]); var k := await clavier("coquille", Vector2(-65.5, 3), Vector2(-65.8, 9), 20); await aller(k.global_position.x, k.global_position.z - 1.1, 0.3, 2.0); await tic(4); await coup("agir", 10); verif("blotti pres du trou", h.monture == k); await tic(260); verif("un petit scorpion grimpe", Etat.fait("scorpion_1"))
func e102() -> void: # les cotes basses ne se passent que blotti dans la coquille qui danse
	await partie("desert", Vector3(44, 0, -33), ["bloc", "coquille"], ["cotes_3"]); var c := await clavier("coquille", Vector2(47.2, -33), Vector2(70, -33), 20); await aller(c.global_position.x - 1.2, -33, 0.3, 2.0); await tic(4); await coup("agir", 10); await coup("saut", 20); await aller(52, -33, 0.3, 3.0); verif("coquille sans chant : Ougo reste devant (%.1f)" % h.global_position.x, h.global_position.x < 48.9)
	await partie("desert", Vector3(44, 0, -33), ["bloc", "traineau"], ["cotes_3"]); await clavier("traineau", Vector2(47.8, -33), Vector2(70, -33), 20); h.e.dir = Vector2(1, 0); await tic(120); h.e.dir = Vector2.ZERO; await tic(10); verif("traineau : devant (%.1f)" % h.global_position.x, h.global_position.x < 48.9)
	await partie("desert", Vector3(44, 0, -33), ["bloc", "grenouille"], ["cotes_3"]); await clavier("grenouille", Vector2(47.7, -33), Vector2(70, -33), 20); h.e.tenir_saut = true
	for k in 4: h.e.dir = Vector2(1, 0); h.e.coup("saut"); await tic(60)
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; verif("grenouille : devant (%.1f)" % h.global_position.x, h.global_position.x < 48.9)
	await partie("desert", Vector3(56, 14.2, -20), ["bloc", "coquille"]); await aller(56, -33, 0.6, 8.0); verif("on marche sur le toit de cotes, sans tomber dans un puits (%.1f)" % h.global_position.y, h.global_position.y > 13.0); verif("et on repart", await aller(56, -45, 0.8, 8.0))
	await pos(Vector3(69.5, 15.5, 0)); await tic(60); verif("la tete n'a pas de puits (%.1f)" % h.global_position.y, h.global_position.y > 13.0)
func pos(p: Vector3) -> void: h.global_position = p; h.velocity = Vector3.ZERO; await tic(6)
func e103() -> void: # une coquille ne fait passer aucune porte fermee
	for q in [["desert", "porte_b", []], ["vallee", "p1", ["vu_meme"]], ["volcan", "porte_o", []]]:
		await partie(q[0], Vector3(0, 0, 20), ["bloc", "coquille"], q[2]); var p := meca(q[1]); var n: Vector3 = p.global_basis.z; var de: Vector3 = p.global_position + n * 0.9; de.y = j.monde.hauteur(de.x, de.z); await pos(de); await tic(10); var c := await clavier("coquille", Vector2(de.x, de.z), Vector2(de.x - n.x * 6.0, de.z - n.z * 6.0), 20); await coup("agir", 10)
		verif("%s, %s : la coquille derriere le battant n'invite pas (%s)" % [q[0], q[1], c != null], h.monture == null)
	await partie("toundra", Vector3(0, 0, 26), ["bloc"], ["porte_v", "salamandre", "cerf"]); verif("la porte du lac Miroir ne s'ouvre pas avec celle du Ventre", meca("porte_lac").coll.collision_layer != 0)
	await partie("volcan", Vector3(0, 0, -20), ["bloc"], ["oeuf_crique"]); verif("l'oeuf du volcan n'est pas celui de la foret", not meca("oeuf_crique_v").fini)
func e104() -> void: # salle 3 : remonter apres coup, et les poses qui trichaient
	await partie("crane", Vector3(-36, 8, -28), ["bloc", "grillon", "os", "coquille"], ["grille_1", "cotes_c", "volet_b"]); var s: MecaDesert = meca_g("sablier"); await aller(-36, -20.3, 0.4, 5.0); await aller(-36, -17, 0.5, 4.0); await tic(900); verif("en bas, la colonne redescend (%.1f)" % s.haut_b, s.haut_b < 0.3); await aller(-36, -20.3, 0.4, 5.0); await tic(700); verif("dessus, elle remonte Ougo (%.1f)" % h.global_position.y, h.global_position.y > 7.5); verif("et la niche s'atteint", await aller(-36, -28, 0.5, 5.0))
	await partie("crane", Vector3(-30, 0, -13), ["bloc", "grillon", "os", "coquille"], ["grille_1", "cotes_c"]); var g := await clavier("grillon", Vector2(-23.9, -10.9), Vector2(-40, -10.9), 8); verif("pas de grillon au bout du couloir (%s)" % j.hud.avis, g == null)
	await aller(-31.8, -18.0, 0.3, 5.0); g = await clavier("grillon", Vector2(-32.75, -18.75), Vector2(-32.75, -45), 12); verif("ni au bord est de l'argile", g == null)
func e105() -> void: # la Reine : tricher a la liane, et une coquille contre le mur
	var r := await _reine(Vector3(-4.5, 0, -40), 1); var g := await clavier("grillon", Vector2(-2.6, -40), Vector2(8, -40), 6); verif("grillon", g != null); await aller(-6.3, -40, 0.2, 4.0); await tic(60); await tourner(8, -40); await coup("liane", 6); Etat.vie = 9; await aller(-3.3, -40, 0.3, 3.0); await attendre(func() -> bool: return r.etat == "enlisee", 2.0); await tic(100); await coup("effacer", 20); verif("deuxieme fois : sans l'os, elle n'est pas prise (%s)" % r.etat, r.etat != "prise")
	for x in [-5.0, -5.4]:
		r = await _reine(Vector3(x, 0, -40), 2); await clavier("coquille", Vector2(x, -40), Vector2(-20, -40), 20); await coup("agir", 10); if h.monture == null: verif("blotti depuis %.1f" % x, false); continue
		verif("coquille au bord de la salle (%.1f) : elle vient quand meme (%s)" % [h.global_position.x, r.etat], await attendre(func() -> bool: return r.etat == "nuque", 20.0))
	r = await _reine(Vector3(-5.0, 0, -40), 0); await clavier("grillon", Vector2(-5.2, -40), Vector2(-20, -40), 6); await aller(2, -30, 0.5, 6.0); verif("un grillon au mur : elle finit par l'etreindre (%s)" % r.etat, await attendre(func() -> bool: return r.etat == "calin", 16.0))
func _reine(p: Vector3, coups: int) -> Reine:
	await partie("crane", p, ["bloc", "grillon", "os", "coquille", "grenouille"], ["grille_1", "cotes_c", "volet_b"]); var r: Reine = j.monde.boss; r.coups = coups; r._couleur(); r.etat = "guette"; r.global_position = r.centre; await tic(10); return r
func e106() -> void: # les Jumeaux : une vraie marge avec le radeau, rien sans lui
	for q in [[0.0, 0.0], [0.3, 0.0], [-0.3, 0.0], [0.0, 0.17], [0.0, -0.17]]:
		await partie("desert", Vector3(-30, 0, 16), ["bloc", "grillon", "glacon"]); await clavier("glacon", Vector2(-30 + q[0], 19.4), Vector2(-30 + q[0] + 10 * q[1], 29.4), 60); await clavier("grillon", Vector2(-30 + q[0], 19.4), Vector2(-30 + q[0] + 10 * q[1], 29.4), 30); await aller(-30, 13.6, 0.5, 4.0); verif("radeau, ecart %.1f, angle %.2f : ils chantent" % q, await attendre(func() -> bool: return Etat.fait("jumeaux"), 5.0))
	for z in [18.5, 18.8, 19.1, 19.4]: await partie("desert", Vector3(-30, 0, 16), ["bloc", "grillon"]); await clavier("grillon", Vector2(-30, z), Vector2(-30, 30), 60); await aller(-30, 13.6, 0.5, 4.0); await tic(200); verif("sans radeau, depuis %.1f : non" % z, not Etat.fait("jumeaux"))
	await partie("desert", Vector3(1, 0, 9), ["bloc"]); Etat.ambres = 20; verif("Mamie Rotule se presente avant le troc", not "Seize" in str(j.monde.region.parler(j.monde, meca("rotule"))))
	await partie("desert", Vector3(24, 0, -12), ["bloc"], []); for i in 3: Etat.faire("scorpion_%d" % (i + 1))
	verif("Grain sait compter", "encore 2" in str(j.monde.region.parler(j.monde, meca("grain"))))
func e107() -> void: # le grillon sur le dos de la tortue, la trace de la Nef, et un grillon au mur de la Reine
	await partie("crane", Vector3(0, 0, 30), ["bloc", "grillon", "tortue"]); await clavier("tortue", Vector2(0, 28.3), Vector2(0, 12), 10); await clavier("grillon", Vector2(0, 28.3), Vector2(0, 12), 10); await aller(0, 33.8, 0.4, 5.0); verif("la tortue nage sous la grille avec son passager (%s)" % [h.copies.map(func(o: Node3D) -> Vector3: return o.global_position.snappedf(0.1))], await attendre(func() -> bool: return Etat.fait("grille_1"), 22.0))
	var r := await _reine(Vector3(-5.2, 0, -40), 0); await clavier("grillon", Vector2(-5.2, -40), Vector2(-20, -40), 6); await aller(2, -30, 0.5, 6.0); await attendre(func() -> bool: return r.etat == "calin", 16.0); await tic(150); verif("un seul calin, puis elle repart (%s)" % r.etat, r.etat != "calin" and r.calin.size() > 0)
func e108() -> void: # la libellule attend Ougo, reste dans la vue, et passe avant les copies ; loin d'elle, elle vole
	for p: Vector3 in [Vector3(45.5, 0, -47), Vector3(46, 0, -42.5), Vector3(49, 0, -40)]:
		await partie("vallee", p, ["bloc"]); j.auto = false; j.recul = 9.0
		var l := get_tree().get_first_node_in_group("libellules") as Node3D; var n := 0
		for i in 8: j.lacet = i * TAU / 8; j.tangage = -0.62; await tic(150); if j.cam.is_position_in_frustum(l.global_position): n += 1
		verif("libellule dans la vue, %d angles sur 8 depuis %s" % [n, p], n >= 6); verif("elle attend, et la liane la choisit", l.reste > 0.0 and h.cible_liane == l and h.repere.visible)
	await partie("vallee", Vector3(20, 0, -20), ["bloc"]); var q: Node3D = get_tree().get_first_node_in_group("libellules"); verif("sans Ougo, elle fait son tour", await attendre(func() -> bool: return q.global_position.y > 7.0, 12.0)); verif("aucun repere sans cible", not h.repere.visible)
func e109() -> void: # Meme Silex presente la liane, une carte l'explique, un exercice au village
	await partie("vallee", Vector3(2.0, 0, 20.4), ["bloc"]); verif("pas encore de carte", not Etat.fait("su_liane")); await tourner(2.6, 18.6); await coup("agir", 10); verif("elle parle de la liane", j.hud.lignes.any(func(s: String) -> bool: return "liane" in s))
	verif("la carte attend la fin de ses mots", not Etat.fait("su_liane")); for i in 24: if not j.hud.lignes.is_empty(): j.hud.suite(); await tic(2)
	await tic(5); verif("carte de la liane", Etat.fait("su_liane") and j.hud.g_id == "liane" and j.hud.g_t > 7.0); verif("exercice propose (%s)" % j.objectif(), "Essaie ta liane" in j.objectif())
	await aller(0, 23); await tourner(0, 30); await coup("peindre", 30); await coup("liane", 5); verif("bloc accroche, exercice reussi", h.lie != null and "liane" not in j.objectif() and "Accroch" in j.hud.avis)
	await partie("vallee", Vector3(46, 0, -42.5), ["bloc"]); await attendre(func() -> bool: return Etat.fait("su_liane"), 10.0); verif("sans avoir vu Meme, la libellule fait venir la carte", j.hud.g_id == "liane")
func e110() -> void: # la boussole : nord, est, buts qui restent
	await partie("vallee", Vector3(0, 0, 22), ["bloc"]); j.auto = true
	for q in [[0.0, 0.0], [PI / 2, PI / 2], [PI, PI], [-PI / 2, -PI / 2]]: j.lacet = q[0]; await tic(30); verif("vue tournee de %.1f : le nord est a %.1f" % [q[0], j.hud.cap_vers(Vector2(0, -1))], absf(angle_difference(j.hud.cap_vers(Vector2(0, -1)), q[1])) < 0.05)
	j.lacet = 0.0; await tic(30); verif("l'est est a droite", absf(j.hud.cap_vers(Vector2(1, 0)) - PI / 2) < 0.05); verif("trois buts", j.hud.buts_restants().size() == 3); Etat.faire("main_rouge"); verif("plus que deux", j.hud.buts_restants().size() == 2)
	await partie("grotte", Vector3(0, 0, 47), ["bloc"]); await tic(10); verif("sous terre, le nord sans but", j.hud.buts_restants().is_empty())
# ------------------------------------------------------------ les Falaises des Pteroplumes
func peins(id: String, de: Vector2, vers: Vector2, att := 20) -> Node3D: # d'ici, regarder par la, peindre
	choisir(id); await aller(de.x, de.y, 0.15, 5.0); await tourner(vers.x, vers.y); await tic(8); var n := h.copies.size(); await coup("peindre", att); return h.copies.back() if h.copies.size() > n else null
func plane_vers(x: float, z: float, s := 14.0) -> bool: # ailes ouvertes, tout droit
	return await attendre(func() -> bool: h.e.dir = Vector2(x - h.global_position.x, z - h.global_position.z).limit_length(1.0); return Vector2(x - h.global_position.x, z - h.global_position.z).length() < 0.8 and h.au_sol, s)
func e111() -> void: # la porte de la Vallee, aller et retour
	await partie("vallee", Vector3(-62, 0, 57), ["bloc"]); j.auto = true; await aller(-69, 57, 0.4); await coup("agir", 30); verif("fermee avant la Reine", j.monde.nom == "vallee")
	await partie("vallee", Vector3(-46, 0, 54), ["bloc"], ["reine"]); j.auto = true; await aller(-62, 57, 0.5); await aller(-69, 57, 0.4); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "falaises", 5.0); h = j.heros; await tic(60); verif("arrive aux Falaises", j.monde.nom == "falaises" and h.au_sol and h.global_position.x > 60.0); await tic(90)
	await aller(69, 48, 0.5); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "vallee", 5.0); h = j.heros; await tic(60); verif("retour a la Vallee", j.monde.nom == "vallee" and h.au_sol)
func e112() -> void: # la mer de nuages rend toujours ce qui tombe, sans prendre de flamme
	for q in [["falaises", Vector3(12, 0, -8), Vector2(12, -30)], ["falaises", Vector3(-22, 0, 24), Vector2(-22, 50)], ["falaises", Vector3(-55, 10, 28), Vector2(-90, 28)], ["falaises", Vector3(54, 13.5, -40), Vector2(90, -40)], ["nid", Vector3(0, 0, -8), Vector2(0, -30)], ["nid", Vector3(-22, 0, -27), Vector2(-40, -27)]]:
		await partie(q[0], q[1], ["bloc"]); j.auto = true
		for i in 3: await attendre(func() -> bool: h.e.dir = Vector2(q[2].x - h.global_position.x, q[2].y - h.global_position.z).normalized(); return h.global_position.y < -5.0, 9.0); h.e.dir = Vector2.ZERO; var bas := h.global_position.y; await tic(120); if bas > -5.0 or not h.au_sol or h.global_position.y < q[1].y - 1.5: verif("%s %s : tombe (%.1f) puis rendu, fois %d" % [q[0], q[1], bas, i + 1], false)
		verif("%s %s : trois chutes, aucune flamme perdue" % [q[0], q[1]], Etat.vie == Etat.vie_max and h.au_sol)
	await partie("falaises", Vector3(12, 0, -30), ["rondin", "glacon", "filant"]); j.auto = true
	for x in ["rondin", "glacon"]: var o := j.monde.creer_copie(x, Vector3(26, -7, -30), 0.0); await tic(200); verif("%s ne flotte pas" % x, not is_instance_valid(o) or o.mort or o.global_position.y < -9.0)
func e113() -> void: # le ruban tout seul : droit, ou dresse devant le lourd
	await partie("falaises", Vector3(12, 0, 26), ["bloc", "eventail"]); j.auto = true; var o := j.monde.creer_copie("eventail", Vector3(64, 0.1, 50.6), -PI / 2); await tic(60); var r: Ruban = o.ruban; verif("vif, droit", r.vif and not r.bute)
	for q in [["bloc", true], ["tambour", true], ["rondin", true], ["feu", false], ["champilampe", false], ["os", false]]:
		if not Empreintes.TOUT.has(q[0]): continue
		var b := j.monde.creer_copie(q[0], Vector3(58.5, 0.1, 50.6), 0.0); await tic(60); verif("devant %s : %s (axe %.1f)" % [q[0], r.bute, r.axe], r.bute == q[1]); b.effacer(); await tic(30)
	verif("de nouveau droit", not r.bute); o.effacer(); o = j.monde.creer_copie("eventail", Vector3(-26, 0.1, 27), -PI / 2); await tic(30); verif("dresse devant la paroi, haut %.1f" % o.ruban.haut, o.ruban.bute and absf(o.ruban.haut - 6.0) < 0.6)
func e114() -> void: # a pied rien, avec des plumes tout ; premier envol
	await partie("falaises", Vector3(29.5, 0, 48.8), ["bloc"]); j.auto = true; await tic(120); verif("a pied il ne bouge pas", Vector2(h.global_position.x - 29.5, h.global_position.z - 48.8).length() < 0.05)
	await aller(32, 47, 0.4); await aller(35.0, 50.6, 0.4); await coup("agir", 20); verif("plumes pretees, 0 pot", h.prete and h.cout_total() == 0); await aller(30.4, 49.4, 0.5); await sauter_vers(24, 44); await attendre(func() -> bool: h.e.dir = Vector2.ZERO; return h.au_sol, 12.0); verif("pose pres du foin", h.global_position.distance_to(Vector3(13.4, 0, 37.6)) < 4.0); await tic(90); verif("les plumes sont rendues", h.plane == null)
	await partie("falaises", Vector3(-22.4, 0, 22.6), ["bloc"]); j.auto = true; await aller(-22.6, 23.2, 0.3); await coup("agir", 20); verif("plumes de la marche", h.prete); await aller(-24.4, 22.2, 0.3); await aller(-25, 21, 0.4); h.e.coup("saut"); h.e.tenir_saut = true; var haut := 0.0
	for i in 500: h.e.dir = Vector2(-1, (21 - h.global_position.z) * 0.3); await tic(1); haut = maxf(haut, h.global_position.y); if h.au_sol and h.global_position.x < -31.0: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(20); verif("en haut de la premiere marche (max %.1f)" % haut, h.global_position.y > 4.6 and haut < 7.0)
func e115() -> void: # 1. le petit vent oublie
	await partie("falaises", Vector3(66, 0, 48), ["bloc"]); j.auto = true; await aller(63, 45.4); await tourner(62, 43); await aller(62.4, 44.4, 0.3, 3.0); await coup("agir", 20); verif("eventail appris", Etat.connus.has("eventail"))
	var e := await peins("eventail", Vector2(57, 51.4), Vector2(50, 51.6), 160); verif("peint", e != null); verif("la roue tourne, porte ouverte", Etat.fait("fa_moulin_1") and Etat.fait("fa_porte_1")); await tic(150); await aller(50, 48); await aller(35, 48); verif("passe le Portail", h.global_position.x < 36.0)
func e116() -> void: # 3. un caillou dans le vent
	for q in [["bloc", true], ["tambour", true], ["tortue", true], ["feu", false], ["coquille", false]]:
		await partie("falaises", Vector3(-22, 0, 27), [q[0]]); j.auto = true; await tic(120); verif("roue immobile avant", not Etat.fait("fa_moulin_2")); await peins(q[0], Vector2(-23.6, 28.4), Vector2(-24, 34), 200); verif("%s : %s" % [q[0], Etat.fait("fa_moulin_2")], Etat.fait("fa_moulin_2") == q[1])
func e117() -> void: # 4. la marche trop haute, la cage, le Vent du Matin
	await partie("falaises", Vector3(-38, 5, 27), ["bloc", "eventail"], ["fa_moulin_2"]); j.auto = true; await peins("eventail", Vector2(-39, 26), Vector2(-46, 26), 170); verif("la roue de la marche tourne", Etat.fait("fa_moulin_3")); var c := meca("fa_vent_m"); await tic(90); verif("cage ouverte", c.actif)
	await aller(-38, 28.4, 0.3); await coup("agir", 20); verif("plumes", h.prete); await aller(-42.6, 26, 0.3); h.e.coup("saut"); h.e.tenir_saut = true
	for i in 600: h.e.dir = Vector2(-1, (26 - h.global_position.z) * 0.3); await tic(1); if h.au_sol and h.global_position.x < -47.0: break
	h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(20); verif("en haut", h.global_position.y > 9.5); await aller(-54, 22, 0.5); await coup("agir", 60); verif("Vent du Matin libre", Etat.fait("fa_vent_m")); await tic(60)
	h.e.dir = Vector2.ZERO; if h.plane: await coup("agir", 10)
	await aller(-49, 19.0, 0.4); await coup("agir", 20); verif("plumes du haut", h.plane != null); await aller(-49, 22, 0.5); h.e.dir = Vector2(1, 0); h.e.coup("saut"); await tic(25); h.e.dir = Vector2.ZERO; var y := 99.0
	for i in 1600: await tic(1); y = minf(y, h.global_position.y); if h.au_sol and h.global_position.x > -4.0: break
	verif("le Grand Vent ramene au village (plus bas %.1f)" % y, h.global_position.x > -6.0 and h.au_sol and y > -2.0)
func e118() -> void: # 5. le nuage qui s'ennuyait
	await partie("falaises", Vector3(8, 0, -9), ["bloc", "eventail", "ptero"]); j.auto = true; await aller(8.9, -12.4, 0.3); h.e.dir = Vector2(-0.3, -1); await tic(20); h.e.dir = Vector2.ZERO; if h.global_position.z > -14.4: await aller(8, -15.2, 0.5, 3.0)
	await coup("agir", 20); verif("nuage appris", Etat.connus.has("nuagedodu")); verif("sur le nuage", h.sur_nuage > 0.0); await attendre(func() -> bool: return h.global_position.z < -22.6, 12.0); h.e.dir = Vector2(0, -1); await tic(80); h.e.dir = Vector2.ZERO; verif("de l'autre cote", h.global_position.z < -23.5 and h.global_position.y > -0.3)
	await partie("falaises", Vector3(12, 0, -32), ["bloc", "eventail", "nuagedodu"]); j.auto = true; await peins("eventail", Vector2(12, -34), Vector2(12, -44), 200); verif("la roue couchee tourne", Etat.fait("fa_moulin_4")); await aller(13.2, -35.8, 0.3); await aller(12.4, -37.6, 0.25); await tourner(12, -44); var n := await peins("nuagedodu", Vector2(12.2, -37.7), Vector2(12, -44), 10); verif("nuage peint", n != null and n.id == "nuagedodu")
	if n: await aller(n.global_position.x, n.global_position.z, 0.35, 3.0); verif("monte dessus", h.sur_nuage > 0.0); await attendre(func() -> bool: return h.global_position.y > 5.0 and h.global_position.z < -45.8, 20.0); h.e.dir = Vector2(0, -1); await tic(60); h.e.dir = Vector2.ZERO; await tic(20); verif("sur la Tour", h.global_position.y > 4.6 and h.au_sol and h.global_position.z < -46.0)
func e119() -> void: # 6. le feu qui voyage
	for ordre in [["e", "n", "f"], ["n", "f", "e"], ["n", "e", "f"]]:
		await partie("falaises", Vector3(8, 5, -53), ["feu", "eventail", "nuagedodu"]); j.auto = true
		for q in ordre:
			match q:
				"e": await peins("eventail", Vector2(6.6, -53), Vector2(-8, -53), 15)
				"n": await aller(6.0, -51.6, 0.3); await peins("nuagedodu", Vector2(3.8, -52.6), Vector2(-8, -53.3), 15)
				"f": await aller(6.0, -51.6, 0.3); await peins("feu", Vector2(3.8, -52.6), Vector2(-8, -53.3), 15)
		await attendre(func() -> bool: return Etat.fait("fa_vasque"), 10.0); verif("%s : vasque allumee" % [ordre], Etat.fait("fa_vasque"))
	await partie("falaises", Vector3(-3.6, 4, -53), ["feu"]); j.auto = true; await tourner(-8, -53); await coup("peindre", 60); verif("un feu contre le filet n'allume rien", not Etat.fait("fa_vasque"))
func e120() -> void: # 7. le Boudeur
	await partie("falaises", Vector3(-12, 0, 50.4), ["bloc"]); j.auto = true; await aller(-12, 49.0, 0.3); await coup("agir", 20); verif("oeuf appris", Etat.connus.has("oeufballon")); await tic(60); verif("roue immobile", not Etat.fait("fa_moulin_5"))
	await peins("oeufballon", Vector2(-17.6, 55), Vector2(-21, 55), 60); await attendre(func() -> bool: return Etat.fait("fa_moulin_5"), 12.0); verif("la roue du fond tourne", Etat.fait("fa_moulin_5"))
func e121() -> void: # 8. le ballon facteur
	for q in [["bloc", ["b", "o", "e"]], ["bloc", ["e", "b", "o"]], ["tambour", ["b", "o", "e"]]]:
		await partie("falaises", Vector3(-41, -5, 67), [q[0], "oeufballon", "eventail"]); j.auto = true
		for x in q[1]:
			match x:
				"b": await aller(-45.5, 65.4, 0.4); await peins(q[0], Vector2(-45.5, 67), Vector2(-52, 67), 30)
				"o": await aller(-45.5, 65.4, 0.4); await peins("oeufballon", Vector2(-45.9, 66.9), Vector2(-52, 67), 30)
				"e": await aller(-42, 65.4, 0.4); await peins("eventail", Vector2(-42, 67), Vector2(-52, 67), 30)
		await attendre(func() -> bool: return Etat.fait("fa_boite_s"), 12.0); verif("%s %s : la boite a mange" % q, Etat.fait("fa_boite_s"))
func e122() -> void: # 9. la pierre qui danse ; 10. le Balancier
	await partie("falaises", Vector3(62, 0, 51.6), ["bloc"]); j.auto = true; await tic(200); verif("elle danse", not Etat.fait("fa_boite_p")); await peins("bloc", Vector2(62.4, 52.2), Vector2(62.4, 58), 60); await attendre(func() -> bool: return Etat.fait("fa_boite_p"), 14.0); verif("dans la boite", Etat.fait("fa_boite_p"))
	await partie("falaises", Vector3(43, 0, 13), ["bloc", "eventail"]); j.auto = true; await aller(34.4, 11.0, 0.3); await peins("bloc", Vector2(34.0, 13), Vector2(30, 13), 30); await aller(35, 10.6, 0.4); await aller(43, 11, 0.4); await peins("eventail", Vector2(44.6, 13), Vector2(30, 13), 200); verif("les deux roues ensemble", Etat.fait("fa_bal_a") and Etat.fait("fa_bal_b"))
func e123() -> void: # oisillons, cerfs-volants, troc, camp, course
	await partie("falaises", Vector3(54, 0, 43.6), ["bloc", "eventail"]); j.auto = true
	for q in [["fa_oisillon_1", Vector3(54, 0, 42)], ["fa_oisillon_2", Vector3(-36.6, 5, 30)], ["fa_oisillon_5", Vector3(60, 13.5, -30)], ["fa_oisillon_4", Vector3(-45, -5, 70.6)], ["fa_kite_1", Vector3(17.6, 0, 33)], ["fa_kite_2", Vector3(-19.4, 0, 19.6)], ["fa_kite_3", Vector3(15, 0, -2)], ["fa_kite_4", Vector3(-11.6, 0, 51.6)]]:
		var x := meca(q[0]); h.global_position = q[1] + Vector3.UP * 0.1; await tic(20); await peins("eventail", Vector2(q[1].x, q[1].z), Vector2(x.global_position.x, x.global_position.z), 100); verif(q[0], Etat.fait(q[0])); await coup("effacer", 20)
	await partie("falaises", Vector3(8, 0, -31), ["bloc", "eventail"]); j.auto = true; var o := meca("fa_oisillon_3"); await aller(6.4, -34, 0.3); await peins("bloc", Vector2(8, -35.8), Vector2(8, -42), 30); await aller(9.8, -33, 0.3); await peins("eventail", Vector2(8, -30.6), Vector2(8, -40), 160); verif("oisillon du mat", Etat.fait("fa_oisillon_3"))
	Etat.ambres = 25; Etat.faire("fa_vu_vertige"); var om := Etat.ocre_max; h.global_position = Vector3(9.6, 0.1, 23.6); await tic(10); await tourner(8.4, 22.6); await coup("agir", 20); verif("troc", Etat.ocre_max == om + 1)
	await partie("falaises", Vector3(-22, -5, 68), ["bloc", "eventail"]); j.auto = true; var n := j.monde.get_children().filter(func(q: Node) -> bool: return q is Bete and q.id == "ebouriffe").size(); verif("%d ebouriffes" % n, n == 3)
func e124() -> void: # la tresse, la Grande Vis, le Grand Perchoir, l'entree du nid
	await partie("falaises", Vector3(42, 0, -12), ["bloc", "ptero"], ["fa_vent_m", "fa_vent_d", "fa_vent_s"]); j.auto = true; await aller(44.6, -14.0, 0.3); await coup("agir", 20); verif("plumes", h.prete); await aller(42, -16, 0.4); h.e.dir = Vector2(0, -1); h.e.coup("saut"); h.e.tenir_saut = true
	for i in 1500: h.e.dir = Vector2(0, -1); await tic(1); if h.au_sol and h.global_position.y > 12.0: break
	h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; await tic(20); verif("en haut du Grand Perchoir", h.global_position.y > 13.0 and h.au_sol); if h.plane: await coup("agir", 10)
	await aller(50, -30, 0.6); await aller(54, -44, 0.6); await aller(54, -47.6, 0.5); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "nid", 5.0); h = j.heros; await tic(60); verif("dans le nid", j.monde.nom == "nid" and h.au_sol)
	await partie("falaises", Vector3(12, 0, 22), ["bloc", "ptero"], ["fa_vent_m", "fa_vent_d", "fa_vent_s"]); j.auto = true; choisir("ptero"); await tourner(24, 18); await coup("peindre", 15); await aller(16, 22, 0.6); h.e.coup("saut"); h.e.tenir_saut = true; h.e.dir = Vector2(1, -0.4); await tic(20); h.e.dir = Vector2.ZERO; await attendre(func() -> bool: return h.global_position.distance_to(Vector3(42, 0, -12)) < 6.0, 20.0); verif("la tresse mene au Rond", h.global_position.distance_to(Vector3(42, 0, -12)) < 6.0)
func e125() -> void: # le nid : les trois salles
	await partie("nid", Vector3(3.6, 0, 26), ["bloc", "eventail", "nuagedodu", "oeufballon"]); j.auto = true; var o := await peins("oeufballon", Vector2(4.6, 26.6), Vector2(4.6, 29), 40); var g: Objet = null; for x in j.monde.get_children(): if x is ObjetFalaises and x.id == "galetboudeur" and x.global_position.z > 10.0: g = x
	verif("le boudeur est leger", g.leger()); await coup("liane", 10); verif("a la liane", h.lie == g); await aller(4.6, 22, 0.4, 6.0); await aller(4.9, 14.6, 0.3, 8.0)
	await attendre(func() -> bool: h.e.dir = Vector2(0, -0.4); return g.global_position.z < 18.7, 4.0); h.e.dir = Vector2.ZERO; await coup("effacer", 20); print("      galet ", g.global_position, " lourd ", Vent.lourd(g)); await attendre(func() -> bool: return Etat.fait("fa_porte_g1"), 8.0); verif("porte 1 ouverte", Etat.fait("fa_porte_g1"))
	await partie("nid", Vector3(0, 0, -4), ["bloc", "eventail", "nuagedodu"], ["fa_porte_g1"]); j.auto = true; await peins("eventail", Vector2(-1.6, -6), Vector2(-8, -6), 60); verif("la herse se leve", meca("fa_herse_g2").coll.collision_layer == 0); await peins("eventail", Vector2(0, -9.4), Vector2(0, -20), 30); await aller(1.8, -10.4, 0.3); await aller(0.6, -12.2, 0.25)
	var n := await peins("nuagedodu", Vector2(0.4, -12.3), Vector2(0, -20), 15); verif("nuage", n != null); await aller(n.global_position.x, n.global_position.z, 0.3, 4.0); await attendre(func() -> bool: return h.global_position.z < -22.4, 14.0); h.e.dir = Vector2(0, -1); await tic(60); h.e.dir = Vector2.ZERO; await tic(20); verif("de l'autre cote, herse gagnee", h.global_position.z < -23.0 and h.au_sol and Etat.fait("fa_herse_g2"))
	await partie("nid", Vector3(-20, 0, -27), ["bloc", "eventail", "nuagedodu", "oeufballon"], ["fa_porte_g1", "fa_herse_g2"]); j.auto = true; await peins("eventail", Vector2(-20.8, -27), Vector2(-31, -27), 30); await aller(-22.4, -25.4, 0.3); await aller(-24.0, -26.6, 0.25); await peins("oeufballon", Vector2(-24.0, -26.9), Vector2(-31, -27), 20); await attendre(func() -> bool: return Etat.fait("fa_bouchon"), 10.0); verif("le bouchon s'envole", Etat.fait("fa_bouchon"))
	n = await peins("nuagedodu", Vector2(-24.0, -26.9), Vector2(-31, -27), 15); verif("nuage 3", n != null); if n: await aller(n.global_position.x, n.global_position.z, 0.3, 4.0); await attendre(func() -> bool: return h.global_position.y > 11.0 and h.global_position.x < -38.4, 24.0); h.e.dir = Vector2(-1, 0); await tic(70); h.e.dir = Vector2.ZERO; await tic(20); verif("sur la corniche", h.global_position.y > 10.6 and h.au_sol and h.global_position.x < -38.6)
	await aller(-42, -30, 0.5); await aller(-42, -37, 0.6); await aller(-22, -49, 0.8, 16.0); await aller(4, -45, 0.8, 16.0); verif("jusqu'a l'arene", h.global_position.x > 3.0 and h.global_position.y > 4.0)
func e126() -> void: # Auvent
	await partie("nid", Vector3(10, 5, -43.6), ["bloc", "eventail", "ptero", "oeufballon"], ["fa_porte_g1", "fa_herse_g2", "fa_bouchon"]); j.auto = true; var b: Auvent = j.monde.boss; await aller(14.6, -42, 0.4); verif("il se reveille", b.etat != "dort"); await attendre(func() -> bool: return b.etat == "guette", 6.0); await tic(30)
	await peins("bloc", Vector2(16.0, -42), Vector2(22, -42), 10); await aller(15.0, -42, 0.3, 2.0); await attendre(func() -> bool: return b.etat == "retourne", 14.0); verif("ailes retournees", b.etat == "retourne"); verif("aucune flamme derriere le bloc", Etat.vie == Etat.vie_max)
	await aller(17.0, -40, 0.4); await aller(18.9, -41.4, 0.4, 3.0); await coup("agir", 20); verif("premiere main", b.coups == 1); await attendre(func() -> bool: return b.etat == "boude", 6.0); verif("il boude dans son nid", b.etat == "boude" and b.global_position.y > 10.0); await tic(40); await coup("effacer", 20)
	await aller(20, -46.0, 0.4); await peins("eventail", Vector2(21.4, -45.6), Vector2(14, -51), 30); await aller(18.8, -45.6, 0.4); await peins("oeufballon", Vector2(20.4, -44.8), Vector2(18.6, -47.6), 20); await attendre(func() -> bool: return b.etat == "pose", 24.0); print("      etat ", b.etat, " oeufs ", h.copies.map(func(q): return [q.id, q.global_position])); verif("pose tout doux", b.etat == "pose")
	await aller(b.global_position.x + 1.8, b.global_position.z + 1.4, 0.4, 5.0); await coup("agir", 20); verif("deuxieme main", b.coups == 2); await attendre(func() -> bool: return b.etat == "bord", 6.0); await tic(60)
	await aller(22, -42, 0.5); await aller(28.5, -42, 0.5); verif("sur le Rocher, il laisse passer", h.global_position.x > 27.5 and b.etat == "bord"); h.e.dir = Vector2(1, 0); var vie0 := Etat.vie; await attendre(func() -> bool: return b.etat == "aile", 6.0); h.e.dir = Vector2.ZERO; await tic(30); verif("rattrape, sans perdre de flamme", b.etat == "aile" and h.au_sol and Etat.vie == vie0); await coup("agir", 60); verif("Auvent soigne", Etat.fait("auvent"))
	await attendre(func() -> bool: return j.hud.lignes.size() > 0, 12.0); for i in 8: j.hud.suite(); await tic(20)
	await attendre(func() -> bool: return j.monde.nom == "falaises", 10.0); h = j.heros; await tic(90); verif("dehors, avec Auvent", j.monde.nom == "falaises" and h.au_sol and h.global_position.y > 13.0)
func e127() -> void: # les tricheries des falaises qui ne doivent plus passer, et l'oeuf qui rate
	await partie("falaises", Vector3(-12, 0, 55), ["bloc", "eventail"]); j.auto = true; Etat.ocre_max = 3; await peins("bloc", Vector2(-15.4, 57.3), Vector2(-20, 57.3), 20); await peins("eventail", Vector2(-15.2, 57.4), Vector2(-28.4, 55), 260); verif("le boudeur bouche vraiment la Gorge", not Etat.fait("fa_moulin_5"))
	await partie("falaises", Vector3(-12, 0, 55), ["eventail", "chouette"]); j.auto = true; await aller(-13.4, 56.4, 0.3); await peins("eventail", Vector2(-13.4, 55), Vector2(-28, 55), 30); await peins("chouette", Vector2(-13.3, 55), Vector2(-28, 55), 700); verif("la chouette ne passe pas l'eventail derriere le filet", not Etat.fait("fa_moulin_5"))
	await partie("falaises", Vector3(12, 0, 26), ["bloc", "feu", "oeufballon"]); j.auto = true; Etat.ocre_max = 3; await aller(12, 25, 0.2)
	var b := await peins("bloc", Vector2(12, 25), Vector2(12, 20), 30); await aller(14, 27, 0.3); await peins("feu", Vector2(14, 27), Vector2(18, 27), 20); await peins("feu", Vector2(14, 29), Vector2(18, 29), 20); await aller(12, 25.2, 0.2); await tourner(12, 20); choisir("oeufballon"); await tic(10); await coup("peindre", 90); verif("pots pleins : le bloc vise reste, et devient leger", is_instance_valid(b) and b.leger())
	await partie("vallee", Vector3(-2, 0, -2), ["rondin", "oeufballon"]); j.auto = true; await aller(-2, -4.0); await tourner(-2, -20); choisir("rondin"); await tic(5); await coup("peindre", 25); await aller(-2, -7.4, 0.2, 3.0); choisir("oeufballon"); await tourner(-2, 0); await tic(6); var vie := Etat.vie; verif("l'oeuf vise le radeau", is_instance_valid(h.a_nouer)); await coup("peindre", 200); verif("un radeau leger flotte encore", Etat.vie == vie and h.copies.size() == 2)
	await partie("falaises", Vector3(-4.1, 4, -53), ["bloc"]); j.auto = true
	for i in 3: h.global_position = Vector3(-2.0, 1.0, -46.0); await attendre(func() -> bool: return h.bloque, 8.0); await attendre(func() -> bool: return not h.bloque and h.au_sol, 8.0); await tic(20)
	verif("trois poufs apres une reprise : rendu sur un grand rocher (%s)" % h.global_position, h.global_position.x > 2.0)
func e128() -> void: # la Grande Ronde, et le feu un peu de travers
	await partie("falaises", Vector3(54, 13.5, -34), ["bloc", "ptero"], ["fa_vent_m", "fa_vent_d", "fa_vent_s", "auvent"]); j.auto = true; var v: MecaFalaises = null; for x in j.monde.get_children(): if x is MecaFalaises and x.g == "grandvent": v = x
	var q: Vector3 = v.courbe.sample_baked(0.0); h.preter(); h.global_position = q - Vector3.UP * 0.4; h.velocity = (v.courbe.sample_baked(1.6) - q).normalized() * 8.0; var fait := 0.0; var o0 := 0.0; var mur := 0; var pose := false
	for i in 90 * 80: await tic(1); var o := v.courbe.get_closest_offset(h.global_position + Vector3.UP * 0.9); var de := o - o0; o0 = o; if absf(de) < 5.0: fait += de; if h.is_on_wall(): mur += 1; if h.au_sol or h.bloque: pose = true; break
	verif("la Grande Ronde se vole en entier, mains libres (%d m sur %d, murs %d)" % [fait, v.courbe.get_baked_length(), mur], not pose and mur == 0 and fait > v.courbe.get_baked_length())
	for ecart in [-10.0, 10.0]:
		await partie("falaises", Vector3(7, 5, -53), ["eventail", "nuagedodu", "feu"]); j.auto = true; await aller(6.8, -53, 0.2); var a := deg_to_rad(ecart); await tourner(6.8 - cos(a) * 10, -53 + sin(a) * 10); choisir("eventail"); await tic(8); var vert: bool = h.apercu != null; await coup("peindre", 10); var e: Objet = h.copies[0]; var r: Ruban = e.ruban; verif("ecart %d : l'eventail se tourne vers la vasque (%.1f)" % [ecart, rad_to_deg(angle_difference(atan2(r.dir.x, r.dir.z), -PI / 2))], vert and absf(angle_difference(atan2(r.dir.x, r.dir.z), atan2(-6.5 - e.global_position.x, -53 - e.global_position.z))) < 0.03)
func e129() -> void: # Auvent, quand on s'y prend mal
	await partie("nid", Vector3(10, 5, -43.6), ["bloc", "eventail", "ptero", "oeufballon", "coquille"], ["fa_porte_g1", "fa_herse_g2", "fa_bouchon"]); j.auto = true; var b: Auvent = j.monde.boss; await aller(18.0, -42.2, 0.3, 4.0); await peins("coquille", Vector2(18.6, -42), Vector2(22, -42), 10); await coup("agir", 300); var n := b.prises; await tic(400); verif("cache dans une coquille pres de lui : une seule prise, commandes rendues (%d, %d)" % [n, b.prises], b.prises == n and h.monture == null and not h.bloque)
	b.coups = 1; b._couleur(); b.etat = "boude"; b.global_position = b.PILIER + Vector3.UP * 0.35; await aller(14.5, -47.0, 0.4); await tic(20); verif("on peut ecouter le vieux depuis le sol", h.proche == b)
	for d in [Vector2(1, 0), Vector2(1, 0.5), Vector2(1, -0.5)]:
		await partie("nid", Vector3(27, 5, -42), ["bloc", "ptero"], ["fa_porte_g1", "fa_herse_g2", "fa_bouchon"]); j.auto = true; b = j.monde.boss; b.coups = 2; b._couleur(); b.global_position = Vector3(25.5, 5, -37.2); b.etat = "bord"; await aller(28.5, -42, 0.5); h.e.dir = d; await attendre(func() -> bool: return b.etat == "aile", 6.0); await tic(90); h.e.dir = Vector2.ZERO; await attendre(func() -> bool: return b.etat == "aile" and h.au_sol and h.global_position.y < 0.0, 6.0); await tic(60); verif("il glisse de l'aile %s : rattrape encore" % d, b.etat == "aile" and h.au_sol and h.proche == b)
	await coup("agir", 60); verif("Auvent soigne", Etat.fait("auvent"))
func e130() -> void: # derniere relecture : le feu lance a la liane, le boudeur pousse, la main sur le bec, le radeau leger a terre
	await partie("falaises", Vector3(9, 5, -50), ["bloc", "feu", "ptero"]); j.auto = true; Etat.ocre_max = 3; await aller(11, -50, 0.2); await tourner(-8, -50); choisir("feu"); await tic(6); await coup("peindre", 20); await coup("liane", 10); await aller(13.0, -50.6, 0.3); await coup("agir", 15); verif("le feu au bout de la liane, les plumes en main", h.lie != null and h.prete)
	await aller(13.0, -53, 0.3, 4.0); h.e.dir = Vector2(-1, 0); await attendre(func() -> bool: return h.global_position.x < 4.2, 5.0); h.e.coup("saut"); h.e.tenir_saut = true; await attendre(func() -> bool: return h.bloque or Etat.fait("fa_vasque"), 6.0); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(60); verif("le filet arrete aussi l'elan du feu", not Etat.fait("fa_vasque"))
	await partie("falaises", Vector3(-13, 0, 55), ["glacon", "eventail"]); j.auto = true; Etat.ocre_max = 3; var g: Objet = null; for x in j.monde.get_children(): if x is ObjetFalaises and x.id == "galetboudeur": g = x
	for i in 6: await coup("effacer", 20); await peins("glacon", Vector2(minf(-18.0, g.global_position.x + 2.75), 55), Vector2(-28, 55), 25); await peins("eventail", Vector2(minf(-18.0, g.global_position.x + 2.75), 55), Vector2(-28.4, 55), 130)
	verif("pousse au fond, le boudeur bouche encore (%.1f)" % g.global_position.x, not Etat.fait("fa_moulin_5"))
	await partie("vallee", Vector3(-2, 0, -2), ["rondin", "oeufballon"]); j.auto = true; await aller(-2, -4.0); await tourner(-2, -20); choisir("rondin"); await tic(5); await coup("peindre", 60); var r: Objet = h.copies[0]; choisir("oeufballon"); await tic(8); await coup("peindre", 30); verif("radeau leger", r.leger()); await coup("liane", 6); await aller(-2, 6, 0.3, 6.0); await tic(60); await coup("liane", 6); await tic(300); verif("il ne passe pas sous la rive (y %.2f)" % r.global_position.y, r.global_position.y > -1.2)
	for mode in ["marche", "traineau"]:
		await partie("nid", Vector3(27, 5, -42), ["bloc", "traineau"], ["fa_porte_g1", "fa_herse_g2", "fa_bouchon"]); j.auto = true; var b: Auvent = j.monde.boss; b.coups = 2; b._couleur(); b.global_position = Vector3(25.5, 5, -37.2); b.etat = "bord"; await aller(27.0, -42, 0.4); await tourner(40, -42)
		if mode == "traineau": choisir("traineau"); await tic(8); await coup("peindre", 30); await aller(28.2, -42, 0.5, 2.0); await coup("agir", 10)
		h.e.dir = Vector2(1, 0); await attendre(func() -> bool: return b.etat == "aile", 9.0); h.e.dir = Vector2.ZERO; await tic(30); verif("%s : rattrape sur l'aile" % mode, b.etat == "aile" and h.global_position.y < 0.0 and h.au_sol and not h.bloque)
		if mode == "marche": await coup("agir", 5); h.e.dir = Vector2(1, 0); await attendre(func() -> bool: return j.hud.lignes.size() > 0, 12.0); verif("il reste sur l'aile jusqu'a la derniere scene", h.global_position.y > -4.0 and h.global_position.y < 0.0 and j.hud.lignes.size() > 0); for i in 8: j.hud.suite(); await tic(20)
		if mode == "marche": await attendre(func() -> bool: return j.monde.nom == "falaises", 10.0); h = j.heros; h.e.dir = Vector2.ZERO; await tic(90); verif("dehors, commandes rendues", j.monde.nom == "falaises" and not h.bloque)
func e131() -> void: # des parties abimees expres : rien ne se perd
	await partie("marais", Vector3(22, 0, 12.5), ["bloc", "feu"], ["auroch", "vu_marais"]); Etat.region = "marais"; Etat.pos = Vector3(22, 0, 12.5); var secours := Etat._a_cote("secours"); var lire := func(f: String) -> String: return FileAccess.get_file_as_string(f)
	var ecrire := func(f: String, t: String) -> void: var o := FileAccess.open(f, FileAccess.WRITE); o.store_string(t); o.close()
	Etat.oublier(); verif("rien au depart", not Etat.existe()); Etat.ambres = 8; verif("premiere sauvegarde", Etat.sauver() and not FileAccess.file_exists(secours)); Etat.ambres = 9; verif("deuxieme : la premiere passe en secours", Etat.sauver() and "\"ambres\":8" in lire.call(secours)); var bon: String = lire.call(Etat.fichier); var avant: String = lire.call(secours)
	for q in [["intacte", bon, 9, ""], ["coupee au milieu", bon.left(bon.length() / 2), 8, "secours"], ["vide", "", 8, "secours"], ["une liste", "[1, 2]", 8, "secours"], ["terre inconnue", bon.replace("\"marais\"", "\"lune\""), 8, "secours"], ["champ manquant", bon.replace("\"ambres\":9,", ""), 8, "secours"], ["place fausse", bon.replace("[22", "[\"x\""), 8, "secours"]]:
		ecrire.call(Etat.fichier, q[1]); ecrire.call(secours, avant); Etat.neuf(); j.titre(); await tic(3); j.continuer(); await tic(5); h = j.heros; verif("%s : %d perles, %s" % [q[0], Etat.ambres, Etat.secouru], Etat.ambres == q[2] and Etat.secouru == q[3] and j.monde.nom == "marais" and Etat.connus == ["bloc", "feu"] and Etat.fait("auroch") and j.joue)
	DirAccess.remove_absolute(Etat.fichier); Etat.neuf(); verif("coupure entre deux ecritures : le secours suffit", Etat.existe() and Etat.charger() and Etat.ambres == 8)
	DirAccess.remove_absolute(secours); ecrire.call(Etat.fichier, bon.replace("\"marais\"", "\"lune\"").replace("\"ambres\":9,", "")); Etat.neuf(); verif("sans secours : on garde ce qui reste", Etat.charger() and Etat.secouru == "repare" and Etat.region == "vallee" and Etat.fait("auroch") and Etat.connus.size() == 2)
	ecrire.call(Etat.fichier, "{\"connus\":["); Etat.neuf(); j.titre(); await tic(3); j.continuer(); await tic(3); h = j.heros; verif("tout illisible : on le dit, sans recommencer", not j.joue and "illisible" in j.hud.menu.titre and lire.call(Etat._a_cote("abimee")) == "{\"connus\":["); j.hud.menu.l[1][1].call(); await tic(3); h = j.heros; verif("nouvelle partie a cote, le fichier illisible reste", j.joue and Etat.place == 2 and lire.call(Etat.fichier) == "{\"connus\":["); Etat.place = 1; j.titre(); h = j.heros; await tic(2)
	Etat.oublier(); ecrire.call(Etat.fichier, "{\"v\":1,\"connus\":[\"bloc\"],\"choisi\":0,\"ocre_max\":5,\"vie_max\":5,\"vie\":1,\"ambres\":3,\"faits\":{\"auroch\":true},\"region\":\"vallee\",\"pos\":[0,0,20]}"); verif("une vieille partie se relit", Etat.charger() and Etat.secouru == "" and Etat.ocre_max == 5 and Etat.vie == 2 and Etat.ambres == 3)
	Etat.pos = Vector3(NAN, 0, 0); verif("une place impossible n'est jamais ecrite", not Etat.sauver() and "\"ocre_max\":5" in lire.call(Etat.fichier)); Etat.pos = Vector3.ZERO
func e132() -> void: # les yeux vivent : tout le monde cligne, et rit quand il faut
	await partie("vallee", Vector3(1, 0, 20.5), ["bloc"]); var v: Visage = h.visage; verif("Ougo a des paupieres", v != null and not v.rieur.visible); var vus := 0; var t := 0
	while t < 700: await tic(1); t += 1; if v.baisse.visible: vus += 1
	verif("il cligne, sans dormir : %d sur 700" % vus, vus > 0 and vus < 140); j.hud.gain("Essai", "Bravo"); await tic(3); verif("une trouvaille le fait rire", v.rieur.visible and not v.baisse.visible)
	var n := 0; for o in get_tree().get_nodes_in_group("interactif"): if o is Mecanisme and o.g == "pnj": n += 1; verif("%s a des paupieres" % o.d.nom, o.visage != null)
	verif("des habitants au village : %d" % n, n > 1)
	for r in ["vallee", "marais", "foret", "toundra", "volcan", "desert", "falaises"]: for q in Monde.donnees(r).objets: if q.g == "pnj": verif("%s, %s : yeux connus" % [r, q.m], Visage.PEAUX.has(q.m) or Visage.AUTRES.has(q.m))
func bulle_ici() -> void: choisir("bulle"); await tic(4); await coup("peindre", 20)   # une bulle autour d'Ougo
func bulle_sur(b: Node3D, att := 20) -> void: choisir("bulle"); await tourner(b.global_position.x, b.global_position.z); await tic(6); await coup("peindre", att)
func au_fond(x: float, z: float, connus: Array, faits := []) -> void: # commence deja dans une bulle, sur le sable
	await partie("archipel", Vector3(0, 0, -66), connus, faits); j.auto = true; await bulle_ici(); h.global_position = Vector3(x, j.monde.hauteur(x, z) + 0.1, z); h.velocity = Vector3.ZERO; await tic(20)
func bond(x: float, z: float, s := 5.0) -> void: h.e.tenir_saut = true; h.e.dir = Vector2(x - h.global_position.x, z - h.global_position.z).normalized(); h.e.coup("saut"); await tic(12); await attendre(func() -> bool: var d := Vector2(x - h.global_position.x, z - h.global_position.z); h.e.dir = (d * 0.9).limit_length(1.0); return h.au_sol, s); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(6)
func e133() -> void: # la bulle : marcher au fond, passer sous le corail, faire monter une pierre
	await partie("archipel", Vector3(0, 0, -64), ["bloc", "bulle"]); j.auto = true; var vie := Etat.vie; await aller(0, -51, 0.5, 6.0); await tic(90); verif("sans bulle, on revient au bord sans mal : %s" % h.global_position, h.global_position.y > j.monde.eau - 0.6 and Etat.vie == vie)
	await aller(0, -64, 0.5, 6.0); await bulle_ici(); verif("Ougo est dans une bulle", h.bulle != null); verif("il passe sous le mur de corail", await aller(0, -45, 0.5, 14.0)); await tic(60); verif("il marche au fond : %.1f" % h.global_position.y, h.sous and h.global_position.y < -3.5 and h.au_sol)
	var y := h.global_position.y; h.e.tenir_saut = true; await coup("saut", 40); verif("grand saut mou : %.1f" % (h.global_position.y - y), h.global_position.y - y > 1.2); h.e.tenir_saut = false; await attendre(func() -> bool: return h.au_sol, 5.0)
	var b := await peins("bloc", Vector2(4, -45), Vector2(8, -45), 60); verif("un bloc pose au fond", b != null and b.global_position.y < -3.5); await bulle_sur(b); verif("la bulle tient le bloc", b.bulle != null)
	await attendre(func() -> bool: return b.global_position.y > -1.6, 8.0); await tic(60); verif("la pierre est montee : %.2f" % b.global_position.y, b.global_position.y + 1.2 > j.monde.eau + 0.1); await aller(2, -45, 0.4); verif("de loin, on peut la crever", h.a_crever() == b.bulle); await coup("agir", 200); verif("bulle crevee, elle redescend : %.2f" % b.global_position.y, is_instance_valid(b) and b.global_position.y < -3.5)
	h.tout_effacer(); await tic(30); verif("tout effacer au fond laisse son air a Ougo", h.sous and h.bulle != null and h.copies.size() == 1); h.bulle.crever(); await tic(90); verif("bulle d'Ougo crevee : il remonte au sec, vie intacte", h.global_position.y > j.monde.eau and Etat.vie == vie)
func e134() -> void: # le crabe et les courants
	await au_fond(10, -20, ["bloc", "bulle", "crabe", "champilampe"]); var c := await peins("crabe", Vector2(10, -20), Vector2(10, -24), 40); verif("un crabe au fond", c != null); var x0 := c.global_position.x; await tic(60); verif("vide, il attend", absf(c.global_position.x - x0) < 0.05)
	h.global_position = c.global_position + Vector3.UP * 1.0; await tic(150); verif("charge, il part a droite du regard : %.1f" % (c.global_position.x - x0), c.global_position.x - x0 > 1.2 and h.global_position.distance_to(c.global_position + Vector3.UP * 0.7) < 0.5)
	h.global_position = Vector3(48, -4.5, 12); await tic(60); verif("le courant emporte Ougo : %.1f" % h.global_position.x, h.global_position.x < 45.5)
	var ch: Objet = j.monde.creer_copie("champilampe", Vector3(56, -4.5, 12), 0.0); var bl: Objet = j.monde.creer_copie("bloc", Vector3(50, -4.5, 13), 0.0); await tic(60); verif("le champignon file : %.1f" % ch.global_position.x, ch.global_position.x < 54.0); verif("la pierre reste : %.1f" % bl.global_position.x, absf(bl.global_position.x - 50) < 0.1)
	var fe: Objet = j.monde.creer_copie("feu", Vector3(20, -4.5, -20), 0.0); await tic(20); verif("sous l'eau, le feu s'eteint", not is_instance_valid(fe) or fe.mort)
func e135() -> void: # le nautile et l'Anneau des Courants : la Perle de Lune
	await partie("archipel", Vector3(-24, 0.6, 30), ["bloc", "nautile"]); j.auto = true; var vie := Etat.vie; choisir("nautile"); verif("les nautiles attendent au bord", meca_src("nautile") != null and h.global_position.distance_to(meca_src("nautile").global_position) < 8.0); await aller(-20, 32.4, 0.3); await tourner(-14, 36); await tic(8); await coup("peindre", 40); var n: Objet = h.copies.back() if not h.copies.is_empty() else null; verif("le nautile est a l'eau", n != null)
	if n == null: return
	h.e.dir = Vector2(n.global_position.x - h.global_position.x, n.global_position.z - h.global_position.z).normalized(); await attendre(func() -> bool: return h.monture == n, 4.0); verif("Ougo est a bord", h.monture == n)
	await aller(-13.5, 33.0, 1.0, 10.0); await aller(-8.6, 40.2, 1.2, 8.0); var c := Vector2(0, 52); var r := func() -> float: return (Vector2(h.global_position.x, h.global_position.z) - c).length()
	verif("la premiere breche : rayon %.1f" % r.call(), r.call() < 16.6); h.e.dir = Vector2.ZERO; var p0 := h.global_position; await tic(120); verif("le courant l'emporte", h.global_position.distance_to(p0) > 5.0)
	verif("la seconde breche s'ouvre en tournant", await attendre(func() -> bool: var v := c - Vector2(h.global_position.x, h.global_position.z); h.e.dir = v.normalized(); return h.monture == null, 40.0)); await tic(60); h.e.dir = Vector2.ZERO; await tic(40); verif("descendu sur l'ilot, vie intacte : %s" % h.global_position, h.au_sol and r.call() < 4.6 and Etat.vie == vie)
	await attendre(func() -> bool: h.e.dir = (c - Vector2(h.global_position.x, h.global_position.z)).normalized(); return h.proche != null, 4.0); h.e.dir = Vector2.ZERO; await tic(10); await coup("agir", 30); verif("la Perle de Lune", Etat.fait("ar_perle_l"))
func e136() -> void: # la marche qui flotte : la pierre, la bulle, le quai
	await au_fond(-6, -46, ["bloc", "bulle"]); h.tout_effacer(); await tic(10); var b: Objet = null; for x in j.monde.get_children(): if x is Objet and x.id == "bloc" and not x.copie: b = x
	verif("la vieille pierre est au pied du quai", b != null and b.global_position.y < -3.0); await aller(-6, -44.6, 0.2); var pots := h.cout_total(); await bulle_sur(b, 4); verif("bulle sur la pierre", b.bulle != null and h.cout_total() == pots + 1); await bond(-6, -42.2, 4.0); verif("Ougo est dessus, tout de suite : %s, pierre %s" % [h.global_position, b.global_position], h.global_position.distance_to(b.global_position) < 1.6)
	await attendre(func() -> bool: return b.global_position.y > -1.5, 6.0); await tic(60); verif("il est monte au sec : %.2f" % h.global_position.y, h.global_position.y > j.monde.eau - 0.1); h.e.tenir_saut = true; h.e.dir = Vector2(0, 1); await coup("saut", 70); h.e.dir = Vector2.ZERO; h.e.tenir_saut = false; await tic(30); verif("le voila sur le quai : %s" % h.global_position, h.global_position.y > 0.8 and h.global_position.z > -41.5)
	verif("la grille est fermee", not meca("ar_grille").actif); await aller(-6, -36.4, 0.3); await tic(30); verif("la dalle ouvre la grille", Etat.fait("ar_port")); await aller(-6, -33.6, 0.4); await aller(-3, -31, 0.4); await aller(-6, -26, 0.4); await tic(120); verif("on descend de l'autre cote", await aller(-6, -17, 0.5, 8.0))
func e137() -> void: # le jardin aux oursins : passer de pierre en pierre
	await au_fond(-34, 4, ["bloc", "bulle"]); await aller(-40, 4, 0.4, 4.0); await tic(120); verif("les oursins crevent la bulle, le poisson le ramene : %s" % h.global_position, h.sous and h.bulle != null and h.global_position.x > -37.5)
	await aller(-36.2, 4, 0.25); var x := -36.2
	for i in 9:
		if h.global_position.x < -53.4: break
		var b := await peins_la("bloc", Vector2(x - 6, 4), 30); if b == null: verif("un bloc de plus (%d)" % i, false); return
		await bond(b.global_position.x, 4); x = b.global_position.x; if x < -46.5: await bond(-55.0, 4); break
	verif("de l'autre cote : %s" % h.global_position, h.global_position.x < -53.4 and h.sous); await aller(-58.4, 4, 0.3); await tic(40); verif("la dalle du jardin", Etat.fait("ar_jardin"))
func peins_la(id: String, vers: Vector2, att := 20) -> Node3D: choisir(id); await tourner(vers.x, vers.y); await tic(8); var n := h.copies.duplicate(); await coup("peindre", att); return h.copies.back() if not h.copies.is_empty() and h.copies.back() not in n else null
func e138() -> void: # la pierre qui tombe juste
	await au_fond(-37, -42, ["bloc", "bulle"], ["ar_jardin"]); var b := await peins("bloc", Vector2(-37.6, -42), Vector2(-42, -42), 40); verif("un bloc avant les oursins", b != null); await bulle_sur(b); await attendre(func() -> bool: return b.global_position.y > -1.6, 8.0); verif("le courant l'emmene", await attendre(func() -> bool: return b.global_position.x < -49.5, 16.0)); verif("on voit encore sa bulle", h.a_crever() != null); await coup("agir", 150)
	verif("la pierre tombe sur la dalle : %s" % b.global_position, Etat.fait("ar_balance")); await tic(30); verif("l'huitre s'ouvre", meca("ar_perle_n").actif); h.global_position = Vector3(-49.6, 1.2, -14.0); await tic(20); await aller(-50.2, -14, 0.3); await tourner(-52, -14); await tic(10); await coup("agir", 30); verif("la Perle de Nacre", Etat.fait("ar_perle_n"))
func e139() -> void: # de travers : la faille aux oursins, a dos de crabe
	await au_fond(36, -42, ["bloc", "bulle", "crabe"]); var c := await peins("crabe", Vector2(32.2, -40.4), Vector2(32.2, -46), 30)
	verif("un crabe devant la faille : %s" % [c.global_position if c else null], c != null and absf(c.global_position.z + 42) < 1.0); await bond(c.global_position.x, c.global_position.z); verif("Ougo est dessus", h.global_position.y > c.global_position.y + 0.5); await attendre(func() -> bool: return h.global_position.x > 60.4, 20.0); verif("il traverse les epines : %s" % h.global_position, h.sous and h.global_position.x > 60.0); await aller(63.6, -42, 0.3, 4.0); await tic(40); verif("la dalle de la faille", Etat.fait("ar_travers"))
func e140() -> void: # le courant tetu : le crabe porte la lumiere
	await au_fond(33, 12, ["champilampe", "bulle", "crabe"]); await aller(46, 12, 1.0, 5.0); verif("a pied, le courant gagne : %.1f" % h.global_position.x, h.global_position.x < 39.0); await aller(32.6, 12, 0.3); var c := await peins("crabe", Vector2(33, 13.2), Vector2(33, 6), 30); verif("un crabe", c != null); var l := await peins_la("champilampe", Vector2(c.global_position.x, c.global_position.z), 20); verif("la lampe sur son dos : %s" % [l.global_position if l else null], l != null and l.global_position.y > c.global_position.y + 0.5)
	verif("l'oeil voit la lumiere", await attendre(func() -> bool: return Etat.fait("ar_oeil"), 20.0)); await tic(60); Etat.faire("ar_travers"); await tic(30); verif("l'huitre de Pinces-Plates s'ouvre", meca("ar_perle_c").actif)
func e141() -> void: # l'ancre de l'epave
	await au_fond(-43.8, 47, ["bloc", "bulle"]); var a: Objet = meca("ar_ancre").chose; verif("l'ancre est assise sur la trappe", a.global_position.y < -4.0); await aller(-45.2, 47, 0.2); await bulle_sur(a); verif("bulle sur l'ancre", a.bulle != null); verif("elle s'envole, la trappe s'ouvre", await attendre(func() -> bool: return Etat.fait("ar_ancre"), 8.0)); await tic(120); await aller(-45.4, 49.0, 0.5); await attendre(func() -> bool: h.e.dir = Vector2(-47 - h.global_position.x, 50.6 - h.global_position.z).normalized(); return h.proche != null, 5.0); h.e.dir = Vector2.ZERO; var o := Etat.ocre_max; await coup("agir", 60); verif("un pot d'ocre dans l'oeuf", Etat.ocre_max == o + 1)
func e142() -> void: # les gens de Port-Coquille et les petits bernard-l'ermite
	await partie("archipel", Vector3(-8, 1.1, -30), ["coquille", "bulle"], ["ar_port"]); j.auto = true; for id in ["ar_bigorneau", "ar_pilou", "ar_nacre"]: verif(id + " parle", j.monde.region.parler(j.monde, meca(id)).size() > 1)
	for i in range(1, 6):
		var b := meca("ar_bernard_%d" % i); var p: Vector3 = b.global_position; var c: Objet = j.monde.creer_copie("coquille", p + Vector3(1.3, 0.4, 0), 0.0); h.copies.append(c); verif("bernard %d a une maison (%.1f)" % [i, p.y], await attendre(func() -> bool: return Etat.fait("ar_bernard_%d" % i), 3.0))
	var v := Etat.vie_max; j.monde.region.parler(j.monde, meca("ar_pilou")); verif("Pilou donne une flamme", Etat.vie_max == v + 1); Etat.ambres = 25; var o := Etat.ocre_max; j.monde.region.parler(j.monde, meca("ar_bigorneau")); verif("Mamie Bigorneau troque", Etat.ocre_max == o + 1 and Etat.ambres == 5)
func e143() -> void: # la course du Phare
	await partie("archipel", Vector3(52, 1.1, 43), ["nautile", "bulle"]); j.auto = true; choisir("nautile"); await aller(48.6, 43.2, 0.4, 5.0); await aller(46.4, 42.6, 0.3, 5.0); await tourner(43, 37); await tic(8); await coup("peindre", 40); var n: Objet = h.copies.back() if not h.copies.is_empty() else null; verif("un nautile au pied du Phare", n != null); if n == null: return
	var f := meca("ar_course"); await aller(50.8, 43.4, 0.3, 5.0); await tourner(52.0, 42.4); await tic(8); await coup("agir", 10); verif("la course est lancee", f.rang == 0); await aller(46.4, 42.6, 0.4, 5.0); await attendre(func() -> bool: h.e.dir = Vector2(n.global_position.x - h.global_position.x, n.global_position.z - h.global_position.z).normalized(); return h.monture == n, 5.0); verif("a bord", h.monture == n)
	await attendre(func() -> bool: var p: Vector3 = f.d.pts[maxi(f.rang, 0)]; h.e.dir = Vector2(p.x - h.global_position.x, p.z - h.global_position.z).normalized(); return f.rang < 0, 40.0); verif("la course est gagnee, il restait %.0f s" % f.temps, Etat.fait("ar_course"))
func au_palais(p: Vector3, connus: Array, faits := []) -> void: # dans le palais, deja dans une bulle
	await partie("nacre", Vector3(0, 0.5, 49), connus, ["ar_port", "ar_perle_n", "ar_perle_c", "ar_perle_l"] + faits); j.auto = true; await bulle_ici(); h.global_position = p; h.velocity = Vector3.ZERO; await tic(20)
func e144() -> void: # la porte de nacre, aller et retour, puis le bouton du plafond
	await au_fond(0, 21.5, ["bloc", "bulle"], ["ar_perle_n", "ar_perle_c", "ar_perle_l"]); await attendre(func() -> bool: h.e.dir = Vector2(0, -1); return h.proche != null, 4.0); h.e.dir = Vector2.ZERO; await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "nacre", 5.0); h = j.heros; await tic(60); verif("dans le palais, au sec : %s" % h.global_position, j.monde.nom == "nacre" and h.global_position.y > 0.2)
	await attendre(func() -> bool: h.e.dir = Vector2(0, 1); return h.proche != null and h.proche is Mecanisme and h.proche.g == "passage", 4.0); h.e.dir = Vector2.ZERO; await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "archipel", 5.0); h = j.heros; await tic(60); verif("retour au lagon, deja dans une bulle : %s" % h.global_position, j.monde.nom == "archipel" and h.sous and h.bulle != null and h.global_position.y < -3.5); h.bulle.crever(); await tic(120); verif("bulle crevee : il revient au port, au sec : %s" % h.global_position, h.global_position.y > 0.5)
	await au_palais(Vector3(0, -4.5, 33), ["bloc", "bulle"]); await aller(0, 17, 0.5, 6.0); verif("le corail barre la route", h.global_position.z > 19.3); await aller(0, 32, 0.4, 5.0); var b := await peins("bloc", Vector2(0, 29.6), Vector2(0, 20), 40); await bulle_sur(b); verif("la pierre pousse le bouton : %s" % b.global_position, await attendre(func() -> bool: return Etat.fait("na_haut"), 8.0)); await tic(150); await aller(3, 26, 0.6); verif("le corail s'est replie", await aller(0, 16.5, 0.6)); verif("on remonte au sec", await aller(0, 4, 0.6)); await tic(20); verif("au sec : %.1f" % h.global_position.y, h.global_position.y > 0.3)
func e145() -> void: # le crabe, son bloc, et la dalle dans le courant
	await au_palais(Vector3(0, -4.5, -9), ["bloc", "bulle", "crabe"], ["na_haut"]); await aller(0, -17, 0.5, 5.0); verif("a pied, le courant gagne : %.1f" % h.global_position.z, h.global_position.z > -14.5); var c := await peins("crabe", Vector2(1.4, -10.6), Vector2(-6, -10.6), 30); verif("un crabe dans l'axe : %s" % [c.global_position if c else null], c != null and absf(c.global_position.x) < 1.3)
	var b := await peins_la("bloc", Vector2(c.global_position.x, c.global_position.z), 20); verif("un bloc sur son dos : %s" % [b.global_position if b else null], b != null and b.global_position.y > c.global_position.y + 0.5); verif("la dalle cede, le courant s'arrete", await attendre(func() -> bool: return Etat.fait("na_crabe"), 16.0)); await tic(120); h.copies.filter(func(x: Node3D) -> bool: return x == c or x == b).map(func(x: Node3D) -> void: x.effacer()); verif("Ougo passe sous le corail", await aller(0, -32, 0.6, 9.0)); await aller(14, -33, 0.6, 9.0); verif("au sec : %.1f" % h.global_position.y, h.global_position.y > 0.3)
func e146() -> void: # une pierre en haut, Ougo en bas
	await au_palais(Vector3(27, -4.5, -33), ["bloc", "bulle"], ["na_haut", "na_crabe"]); var b := await peins("bloc", Vector2(27, -36), Vector2(27, -44), 40); await bulle_sur(b); await tic(60); await aller(35.6, -30, 0.3, 8.0); verif("pas encore : la pierre est a %s" % b.global_position, not Etat.fait("na_deux")); verif("en meme temps", await attendre(func() -> bool: return Etat.fait("na_deux"), 14.0)); await tic(150); await aller(32, -28, 0.5); verif("la voie est libre", await aller(32, -7, 0.6, 10.0)); verif("au sec : %.1f" % h.global_position.y, h.global_position.y > 0.3)
func e147() -> void: # la Baleine Pale
	await au_palais(Vector3(33, 0.55, 6), ["bloc", "bulle", "crabe"], ["na_haut", "na_crabe", "na_deux"]); var vie := Etat.vie; await aller(34, 13.6, 0.4); var w: Baleine = j.monde.boss; await tic(20); verif("elle est la : %s" % w.etat, w.etat == "guette"); await bond(34, 20.6); await tic(20); verif("sur son dos, sous l'eau : %s" % h.global_position, h.sous and h.global_position.y > -3.4 and h.au_sol)
	await bulle_sur(w.bouchon, 10); verif("bulle sur le bouchon : %s" % w.bouchon.global_position, w.bouchon.bulle != null); verif("le premier bouchon s'envole", await attendre(func() -> bool: return w.coups == 1, 6.0)); h.global_position = Vector3(34, -1.7, 25); await tic(330); verif("ses nageoires balaient Ougo : %s" % h.global_position, absf(h.global_position.x - 34) > 1.5 or h.global_position.y < -3.0)
	h.global_position = Vector3(34, -1.6, 21.0); h.velocity = Vector3.ZERO; await attendre(func() -> bool: h.global_position = Vector3(34, -1.6, 21.8); return w.bat == 0.0, 8.0); choisir("crabe"); h.corps.rotation.y = PI / 2; await tic(4); await coup("peindre", 4); var c: Objet = h.copies.back(); await bond(c.global_position.x, c.global_position.z, 3.0); await tic(10); verif("a dos de crabe : %s %s" % [h.global_position, c.global_position], h.global_position.y > c.global_position.y + 0.4); verif("le crabe pince le deuxieme", await attendre(func() -> bool: return w.coups == 2, 14.0))
	await tic(60); h.global_position = Vector3(34, -1.5, 23.6); await tic(40); for i in 3: await attendre(func() -> bool: return w.etat == "calme" and h.proche == w, 6.0); await coup("agir", 60); verif("respire %d : %s" % [i + 1, w.etat], w.etat == "respire"); await attendre(func() -> bool: return w.etat != "respire", 6.0)
	verif("elle souffle", Etat.fait("baleine") and Etat.vie >= vie); await attendre(func() -> bool: return not j.hud.lignes.is_empty(), 10.0); for i in 8: j.hud.suite(); await tic(6)
	await attendre(func() -> bool: return j.monde.nom == "archipel", 14.0); h = j.heros; await tic(90); verif("sur l'Ile Blanche : %s" % h.global_position, j.monde.nom == "archipel" and h.au_sol and h.global_position.y > 0.3); verif("elle nage", j.monde.region.objectif(j.monde).begins_with("Le lagon respire"))
func e148() -> void: # la porte de la vallee : fermee avant le Vieux Ptero, puis aller et retour a pied
	await partie("vallee", Vector3(-36, 1, 60), ["bloc"], ["auroch"]); await tic(30); await aller(-36, 72, 0.8, 5.0); verif("fermee : %s" % h.global_position, h.global_position.z < 71.0 and j.monde.nom == "vallee")
	await partie("vallee", Vector3(-30, 1, 40), ["bloc"], ["auroch", "auvent"]); j.auto = true; await tic(30); verif("a pied depuis le village", await aller(-35, 54, 1.0, 10.0) and await aller(-36, 64, 1.0, 6.0)); await aller(-36, 71, 0.6, 3.0)
	if j.monde.nom == "vallee": await coup("agir", 10)
	verif("dans l'archipel", await attendre(func() -> bool: return j.monde.nom == "archipel", 8.0)); h = j.heros; await tic(60); verif("les pieds au sec : %s" % h.global_position, h.au_sol and not h.sous)
	await aller(0, -73, 0.6, 5.0); if j.monde.nom == "archipel": await coup("agir", 10)
	verif("retour dans la vallee", await attendre(func() -> bool: return j.monde.nom == "vallee", 8.0)); h = j.heros; await tic(60); verif("devant la porte : %s" % h.global_position, h.au_sol and absf(h.global_position.x + 36.0) < 2.0)
func e149() -> void: # chaque empreinte peinte sous l'eau : rien ne casse, rien ne blesse, Ougo marche encore apres
	var mal := []; var rien := []
	for id in Empreintes.TOUT:
		if id == "bulle": continue
		await au_fond(6, -45, [id, "bulle"]); Etat.vie = 4; Etat.ocre_max = 9; choisir(id); await tourner(20, -45); await tic(8); var n := h.copies.size(); await coup("peindre", 120)
		if h.copies.size() <= n: rien.append(id)
		var p0 := h.global_position; h.e.dir = Vector2(-1, 0); await tic(120); h.e.dir = Vector2.ZERO; await tic(20)
		if Etat.vie < 4 or h.global_position.distance_to(p0) < 1.5 or not is_finite(h.global_position.x) or not h.sous: mal.append([id, Etat.vie, p0.snappedf(0.1), h.global_position.snappedf(0.1), h.sous, h.plane != null])
		await coup("effacer", 30); if h.bulle == null and h.sous: mal.append([id, "bulle perdue"])
	print("   . ne se peint pas : ", rien); verif("sous l'eau, tout va bien %s" % [mal], mal.is_empty())
func e150() -> void: # la Baleine quittee au milieu : elle reprend son souffle, le bouchon revient, et tout peut se refaire
	await au_palais(Vector3(34, 0.6, 12), ["bloc", "bulle", "crabe"], ["na_haut", "na_crabe", "na_deux"]); await tic(60); var w: Baleine = j.monde.boss; w._pop(0); await tic(20); w._pop(1); await tic(20); verif("elle attend qu'on respire", w.etat == "calme")
	h.global_position = Vector3(33, 0.7, -5); h.velocity = Vector3.ZERO; await tic(150); verif("Ougo parti, elle oublie", w.coups == 0 and w.etat == "dort"); h.global_position = Vector3(34, 0.6, 11); h.velocity = Vector3.ZERO; await tic(60); verif("le bouchon est revenu", is_instance_valid(w.bouchon) and w.bouchon.global_position.distance_to(w.global_position) < 4.0 and w.etat == "guette")
	j.charger("nacre", h.sur); h = j.heros; await tic(60); w = j.monde.boss; verif("partie reprise : au sec, la Baleine attend (%s)" % h.global_position, h.au_sol and not h.sous and w.coups == 0 and is_instance_valid(w.bouchon))
	w._pop(0); w._pop(1); h.global_position = w.global_position + Vector3(0, 0.6, -1.0); for i in 3: await tic(40); w.agir(h); await tic(20 if i == 2 else 420)
	j.charger("nacre", h.sur); h = j.heros; await tic(60); w = j.monde.boss; verif("quitter pendant le dernier souffle ne bloque rien", not h.bloque and w.coups == 0 and not Etat.fait("baleine"))
	Etat.faire("baleine"); j.charger("nacre", Vector3(34, 0.6, 11)); h = j.heros; await tic(90); verif("apres : la salle est vide et calme", h.au_sol and not j.monde.boss.corps.visible); j.charger("archipel", Vector3(3.4, 0.6, 12.6)); h = j.heros; await tic(60); verif("dehors, Ougo est au sec : %s" % h.global_position, h.au_sol and not h.sous)
func menhir_(nom: String) -> ObjetPlateau: # un menhir qui etait la avant Ougo
	for x in get_tree().get_nodes_in_group("menhirs"): if x.m == j.monde and x.get_meta("nom", "") == nom: return x
	return null
func a_cote(x: float, z: float, y := 0.15) -> void: h.global_position = Vector3(x, j.monde.hauteur(x, z) + y, z); h.velocity = Vector3.ZERO; await tic(12)
func tape(x: ObjetPlateau, n := 1) -> void: # attendre qu'il ait fini son pas, venir a cote, taper
	await attendre(func() -> bool: return x.marche <= 0.0 and x.vire <= 0.0 and Tonnerre.de(j.monde).t < 2.2, 8.0); var p := x.global_position - x.global_basis.z * 1.5; h.global_position = Vector3(p.x, j.monde.sommet(p, p.y + 2.0, p.y - 2.0) + 0.1, p.z); h.velocity = Vector3.ZERO; await tic(6); await tourner(x.global_position.x, x.global_position.z); await tic(4); verif("on peut lui taper l'epaule", h.proche == x); for i in n: await coup("agir", 4)
	h.global_position = Vector3(-38, 0.2, 10) if x.global_position.x < 0.0 else Vector3(44, 0.2, -36); h.velocity = Vector3.ZERO   # puis on se pousse : devant lui, il attendrait poliment
	await tic(20 + 32 * n)
func bute(x: ObjetPlateau) -> bool: # il marche jusqu'a ce que deux coups de suite ne le bougent plus
	var c: int = Tonnerre.de(j.monde).coups; var f: int = x.fait_; var vus := 0
	for i in 24:
		await attendre(func() -> bool: return Tonnerre.de(j.monde).coups > c, 5.0); c = Tonnerre.de(j.monde).coups; await tic(70); vus = vus + 1 if x.fait_ == f else 0; f = x.fait_
		if vus >= 2: return true
	return false
func e151() -> void: # le premier pas : la haie, puis la dalle dure
	await partie("plateau", Vector3(-52, 0.2, 17), ["marcheur", "bloc"]); await tic(20); j.auto = true; await aller(-58.5, 17, 0.3, 4.0); verif("la haie arrete Ougo : %s" % h.global_position, h.global_position.x > -57.0)
	await a_cote(-52, 17); var x := await peins_la("marcheur", Vector2(-60, 17), 20); verif("un menhir devant la haie", x != null); verif("il couche la haie", await attendre(func() -> bool: return Etat.fait("pg_haie"), 12.0)); var c0: int = Tonnerre.de(j.monde).coups; var x0: float = x.global_position.x
	verif("il ecrase la dalle", await attendre(func() -> bool: return Etat.fait("pg_pas"), 40.0)); var n: int = Tonnerre.de(j.monde).coups - c0; verif("un pas par coup (%.2f m en %d coups)" % [x0 - x.global_position.x, n], absf((x0 - x.global_position.x) - n * 1.5) < 1.7 and absf(x.global_position.z - 17) < 0.15)
	await coup("effacer", 20); await a_cote(-61, 17); var b := await peins_la("bloc", Vector2(-70, 17), 30); verif("on passe derriere lui", b != null); await a_cote(-65.6, 17); await tic(20); verif("Ougo seul ne pese pas assez", not j.monde.etats.get("pg_pas", false))
func e152() -> void: # un coin, puis deux coins
	await partie("plateau", Vector3(46, 0.2, 9), ["miroir", "orage"]); await tic(330); verif("sans miroir, rien", not Etat.fait("pg_oeil_1"))
	await a_cote(47.5, 6); var x := await peins_la("miroir", Vector2(60, 6), 10); await a_cote(45, 1.5); verif("un miroir en %s" % (x.global_position if x else null), x != null); verif("le premier oeil s'ouvre", await attendre(func() -> bool: return Etat.fait("pg_oeil_1"), 5.0)); await coup("effacer", 10)
	await a_cote(52.5, 32.6); var a := await peins_la("miroir", Vector2(70, 32.6), 10); await a_cote(55.6, 23.6); var b := await peins_la("miroir", Vector2(40, 23.6), 10); await a_cote(50, 27); await tic(300); verif("de face et a droite, l'eclair part au sud : l'oeil attend", a != null and b != null and not Etat.fait("pg_oeil_2")); await coup("effacer", 10)
	await a_cote(54, 34.1); a = await peins_la("miroir", Vector2(54, 20), 10); await a_cote(55.5, 23.6); b = await peins_la("miroir", Vector2(40, 23.6), 10); await a_cote(50, 27); verif("deux miroirs font le tour : %s %s" % [a.global_position, b.global_position], await attendre(func() -> bool: return Etat.fait("pg_oeil_2"), 5.0))
	verif("la main se detend", await attendre(func() -> bool: return meca("pg_caillou_2").ouvert >= 1.0, 4.0)); await a_cote(55, 14); await tourner(57, 14); await tic(6); await coup("agir", 30); verif("le deuxieme caillou", Etat.fait("pg_caillou_2"))
	await a_cote(43, 6); var vie := Etat.vie; await tic(320); verif("l'eclair ne blesse pas Ougo : %s" % h.global_position, Etat.vie == vie and h.global_position.x > 43.3)
func e153() -> void: # la pierre d'orage : de proche en proche, jusque dans le dos du totem
	await partie("plateau", Vector3(-43.6, -1.4, -36), ["orage"]); await tic(10); var a := await peins_la("orage", Vector2(-60, -36), 10); await a_cote(-45, -33.6); verif("l'eclair la remplit", a != null and await attendre(func() -> bool: return a.pleine(), 5.0)); verif("l'oeil dort encore", not Etat.fait("pg_oeil_3"))
	for q: Vector2 in [Vector2(-46.4, -34.3), Vector2(-48.3, -34.7), Vector2(-50.2, -35.6), Vector2(-52.2, -36.0), Vector2(-54.0, -36.0)]:
		if Etat.fait("pg_oeil_3"): break
		await a_cote(q.x + 1.45, q.y); var b := await peins_la("orage", Vector2(-70, q.y), 14); verif("de proche en proche %s" % q, b != null and b.pleine())
	verif("il s'ouvre dans le dos du totem", await attendre(func() -> bool: return Etat.fait("pg_oeil_3"), 2.0)); await tic(1500); verif("puis elles palissent toutes", h.copies.all(func(c: Node) -> bool: return not c.pleine()))
func e154() -> void: # deux yeux d'un coup
	await partie("plateau", Vector3(-39.5, -1.4, -34.5), ["orage", "miroir"], ["pg_oeil_3"]); await tic(10); await a_cote(-38.6, -35.6); var a := await peins_la("orage", Vector2(-20, -35.6), 10); await a_cote(-38.6, -33.9); var b := await peins_la("orage", Vector2(-20, -33.9), 10); await a_cote(-40, -33)
	verif("les deux pierres brillent, l'oeil proche s'ouvre", a != null and b != null and await attendre(func() -> bool: return a.pleine() and b.pleine() and j.monde.est_actif("pg_oeil_5"), 5.0)); verif("l'autre pas encore", not Etat.fait("pg_accord"))
	await a_cote(-43, -34.5); var x := await peins_la("miroir", Vector2(-43, -50), 10); verif("le miroir", x != null and h.copies.size() == 3); await a_cote(-40, -40); verif("les deux ensemble", await attendre(func() -> bool: return Etat.fait("pg_accord"), 5.0)); await tic(150); await a_cote(-37.1, -45); await tourner(-35, -45); await tic(6); await coup("agir", 30); verif("le troisieme caillou", Etat.fait("pg_caillou_3"))
func e155() -> void: # le sillon : le vieux menhir, et trois tapes
	await partie("plateau", Vector3(-38, 0.2, 9), ["bloc"]); var x := menhir_("pg_vieux"); verif("il va au bout tout seul", await bute(x)); verif("premier coude : %s" % x.global_position, absf(x.global_position.x + 42) < 0.2 and absf(x.global_position.z - 6) < 0.2)
	await tape(x); verif("il remonte", await bute(x)); verif("deuxieme coude : %s" % x.global_position, absf(x.global_position.x + 42) < 0.2 and absf(x.global_position.z + 1.5) < 0.25); await tape(x, 3)
	verif("il trouve sa dalle : %s" % x.global_position, await attendre(func() -> bool: return Etat.fait("pg_tour"), 30.0)); verif("la main attend l'autre dalle", not meca("pg_caillou_1").actif); Etat.faire("pg_pas"); await tic(200); await a_cote(-45, 22); await tourner(-47, 22); await tic(6); await coup("agir", 30); verif("le premier caillou", Etat.fait("pg_caillou_1"))
func e156() -> void: # le Rang d'Oignons
	await partie("plateau", Vector3(44, 0.2, -36), ["bloc"]); var a := menhir_("pg_oignon_1"); var b := menhir_("pg_oignon_2"); var c := menhir_("pg_oignon_3")
	await bute(c); await tape(c, 3); await bute(c); verif("le premier garde le mur : %s" % c.global_position, c.global_position.distance_to(Vector3(49.25, c.global_position.y, -49.25)) < 0.2)
	await bute(a); await tape(a); await bute(a); await tape(a); await bute(a); verif("le deuxieme se serre derriere : %s" % a.global_position, a.global_position.distance_to(Vector3(47.75, a.global_position.y, -49.25)) < 0.2 and not Etat.fait("pg_rang"))
	await tape(b, 2); await bute(b); await tape(b); await bute(b); verif("le troisieme aussi : %s" % b.global_position, b.global_position.distance_to(Vector3(46.25, b.global_position.y, -49.25)) < 0.2); verif("en rang d'oignons", Etat.fait("pg_rang")); await tic(60); verif("l'oeuf est la", meca("pg_oeuf_rang").visible)
func e157() -> void: # les gens, les cailloux perdus, le troc
	await partie("plateau", Vector3(6, 0.2, 31), ["bloc"]); for id in ["pg_grondin", "pg_caillette", "pg_tempo"]: verif(id + " parle", j.monde.region.parler(j.monde, meca(id)).size() > 1)
	for i in range(1, 6):
		var x := meca("pg_petit_%d" % i); await a_cote(x.global_position.x + 1.2, x.global_position.z); verif("petit caillou %d accessible : %s" % [i, h.global_position], h.au_sol and absf(h.global_position.y - x.global_position.y) < 0.8); await tourner(x.global_position.x, x.global_position.z); await tic(6); await coup("agir", 12); verif("ramasse", Etat.fait("pg_petit_%d" % i))
	var v := Etat.vie_max; j.monde.region.parler(j.monde, meca("pg_caillette")); verif("une flamme", Etat.vie_max == v + 1); Etat.ambres = 21; var o := Etat.ocre_max; j.monde.region.parler(j.monde, meca("pg_grondin")); verif("un pot", Etat.ocre_max == o + 1 and Etat.ambres == 1)
	for f in ["pg_haie", "pg_pas", "pg_tour"]: Etat.faire(f)
	j.charger("plateau", Vector3(-55, 0.2, 17)); h = j.heros; j.auto = true; await tic(20); verif("la haie reste couchee", await aller(-62, 17, 0.5, 5.0))
func e158() -> void: # Ougo se met en travers d'un menhir : personne n'est coince, et le menhir garde sa ligne
	await partie("plateau", Vector3(-50, 0.2, 14), ["marcheur"]); await a_cote(-50, 10); var x := await peins_la("marcheur", Vector2(-50, 30), 20); var z0: float = x.global_position.z; var x0: float = x.global_position.x
	for i in 8:
		await attendre(func() -> bool: return x.marche > 0.4, 4.0); h.global_position = x.global_position + Vector3([0.5, -0.4, 0.0, 0.9][i % 4], 0.1, 1.15); h.velocity = Vector3.ZERO; await tic(110)
	var pas: float = (x.global_position.z - z0) / 1.5; verif("toujours sur sa ligne : %s" % x.global_position, absf(x.global_position.x - x0) < 0.12); verif("un nombre rond de pas (%.2f)" % pas, absf(pas - roundf(pas)) < 0.1); verif("Ougo va bien : %s" % h.global_position, h.au_sol and h.global_position.y > -0.5 and h.global_position.y < 3.5)
func e159() -> void: # la gorge : l'ombre, puis le premier Porteur derriere sa haie
	await partie("tonnerre", Vector3(0, 0.2, 33), ["bloc", "miroir", "marcheur", "orage"]); await tic(60); verif("l'oeil regarde l'eclair, la porte reste fermee", not Etat.fait("to_ombre")); await tic(700); verif("elle ne s'ouvre pas toute seule", not Etat.fait("to_ombre") and j.monde.est_actif("to_oeil_1"))
	await a_cote(0, 30.4); var b := await peins_la("bloc", Vector2(0, 20), 20); verif("un bloc dans l'eclair : %s" % (b.global_position if b else null), b != null and absf(b.global_position.z - 28.5) < 0.6); verif("l'oeil s'endort", await attendre(func() -> bool: return Etat.fait("to_ombre"), 14.0)); await coup("effacer", 10); await a_cote(0, 22); j.auto = true; verif("la porte est ouverte", await aller(0, 14, 0.4, 5.0)); j.auto = false
	await a_cote(6.5, 7.6); var x := await peins_la("marcheur", Vector2(6.5, 0), 20); verif("un menhir vers la haie", x != null); verif("il couche la haie", await attendre(func() -> bool: return Etat.fait("to_haie"), 22.0)); await coup("effacer", 10)
	await a_cote(6.5, 10.6); var a := await peins_la("miroir", Vector2(6.5, 0), 10); await a_cote(2, 5); verif("un miroir : %s" % (a.global_position if a else null), a != null); verif("le premier Porteur se reveille", await attendre(func() -> bool: return Etat.fait("to_porteur_1"), 6.0)); await tic(120); j.hud.g_t = 0.0; j.hud.lignes = []; await a_cote(-4, -1); j.auto = true; verif("on passe", await aller(-4, -11, 0.4, 5.0))
func e160() -> void: # les deux oreilles
	await partie("tonnerre", Vector3(-4, 0.2, -15), ["bloc", "miroir", "marcheur", "orage"], ["to_ombre", "to_haie", "to_porteur_1"]); await a_cote(-12.5, -27.2); var a := await peins_la("miroir", Vector2(-12.5, -40), 10); await a_cote(-8, -25); verif("une oreille", a != null and await attendre(func() -> bool: return j.monde.est_actif("to_oreille_g"), 5.0)); await tic(200); verif("une seule ne suffit pas", not Etat.fait("to_porteur_2"))
	await a_cote(4, -15.9); var b := await peins_la("miroir", Vector2(4, -30), 10); await a_cote(5.6, -28.8); var c := await peins_la("miroir", Vector2(-10, -28.8), 10); await a_cote(0, -22); verif("trois miroirs : %s %s %s" % [a.global_position, b.global_position if b else null, c.global_position if c else null], h.copies.size() == 3); verif("le deuxieme Porteur se reveille", await attendre(func() -> bool: return Etat.fait("to_porteur_2"), 6.0)); await tic(60); await a_cote(6, -22); j.auto = true; verif("la porte de l'est", await aller(28, -22, 0.5, 9.0))
func e161() -> void: # le troisieme : un miroir, puis on porte la pierre a la liane jusqu'au fond
	await partie("tonnerre", Vector3(34, -1.8, -15), ["bloc", "miroir", "marcheur", "orage"], ["to_ombre", "to_haie", "to_porteur_1", "to_porteur_2"]); await a_cote(32.4, -28); var a := await peins_la("miroir", Vector2(60, -28), 10); await a_cote(35.4, -6.2); await tourner(34, -4.6); var o := await peins_la("orage", Vector2(34, -4.6), 10)
	verif("une pierre dans le coude : %s" % (o.global_position if o else null), a != null and o != null); await a_cote(35.7, -4.2); verif("elle se remplit", await attendre(func() -> bool: return o.charge_ > 13.0, 6.0)); await tourner(o.global_position.x, o.global_position.z); await tic(10); await coup("liane", 10); verif("la liane l'attrape", h.lie == o)
	j.auto = true; await aller(45.6, -4.0, 0.7, 8.0); await aller(46, 13.5, 0.6, 8.0); verif("au fond, il reste %.1f s : %s" % [o.charge_, o.global_position], o.charge_ > 0.5); await aller(47.6, 16.2, 0.5, 2.0); verif("le troisieme Porteur se reveille", await attendre(func() -> bool: return Etat.fait("to_porteur_3"), 3.0)); await coup("effacer", 10); await tic(80); j.hud.g_t = 0.0; j.hud.lignes = []
	await a_cote(49.6, 14); await tourner(52, 14); await tic(6); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "plateau", 5.0); h = j.heros; await tic(40); verif("dehors, face aux Geants : %s" % h.global_position, j.monde.nom == "plateau" and h.au_sol and j.monde.boss is Geants)
func e162() -> void: # la releve des Trois Geants
	await partie("plateau", Vector3(-2, 1.4, -9), ["bloc", "miroir", "marcheur", "orage"], ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3", "to_porteur_1", "to_porteur_2", "to_porteur_3"]); await tic(20); var g: Geants = j.monde.boss; var p: Array = g.porteurs.duplicate(); verif("trois Porteurs sont la", p.all(func(x: Variant) -> bool: return x != null))
	var ligne := func(x: ObjetPlateau, but: float) -> bool: return absf(x.global_position.x - but) < 0.3 and x.marche <= 0.0
	await a_cote(-9, -9, 0.2); verif("le premier arrive devant sa dalle", await attendre(func() -> bool: return ligne.call(p[0], -6.0), 14.0)); p[0].agir(h); verif("il prend sa place", await attendre(func() -> bool: return g.fait_(0), 12.0)); await tic(200); verif("un Geant baisse les bras", g.geants[0].get_node("poses").visible)
	verif("le deuxieme dort au bout de trois pas : %s" % p[1].global_position, await attendre(func() -> bool: return p[1].eveil == 0 and ligne.call(p[1], 4.5), 16.0)); await tic(700); verif("il dort toujours", ligne.call(p[1], 4.5) and not g.fait_(1))
	await a_cote(-1.6, -13.5); var a := await peins_la("miroir", Vector2(10, -13.5), 10); verif("un miroir derriere lui : %s" % (a.global_position if a else null), a != null)
	if a: verif("l'eclair part vers l'est", a.renvoi(Vector3(0, 0, 1)).x > 0.9)
	await a_cote(3, -16.4); verif("il repart", await attendre(func() -> bool: return ligne.call(p[1], 6.0), 9.0)); p[1].agir(h); verif("il prend sa place aussi", await attendre(func() -> bool: return g.fait_(1), 12.0)); await tic(200)
	verif("le troisieme marche vers le miroir : %s" % p[2].global_position, await attendre(func() -> bool: return p[2].global_position.x < 3.2, 26.0)); await coup("effacer", 10); verif("il arrive au milieu", await attendre(func() -> bool: return ligne.call(p[2], 0.0), 14.0)); p[2].agir(h); verif("la derniere place", await attendre(func() -> bool: return g.fait_(2), 26.0)); await tic(200); verif("les Geants sont releves", Etat.fait("geants"))
	await tic(700); verif("ils parlent", not j.hud.lignes.is_empty()); j.hud.lignes = []; j.charger("plateau", Vector3(0, 0.2, 6)); h = j.heros; await tic(40); verif("au retour, tout tient", j.monde.boss.fini and j.monde.boss.porteurs == [null, null, null] and h.au_sol)
func e163() -> void: # personne ne se perd : mauvais tournant, dans le vide, partie quittee au milieu
	await partie("plateau", Vector3(-4, 1.4, -8), ["bloc", "miroir"], ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3", "to_porteur_1", "to_porteur_2", "to_porteur_3"]); var g: Geants = j.monde.boss; var x: ObjetPlateau = g.porteurs[0]; await a_cote(-4, -7); await tic(40); x.agir(h); x.agir(h); verif("il part dans le vide, il revient", await attendre(func() -> bool: return x.global_position.x < -13.0 or x.global_position.y < 0.6, 16.0) and await attendre(func() -> bool: return Vector2(x.global_position.x + 10.5, x.global_position.z + 13.5).length() < 1.7, 9.0))
	verif("il repart dans le bon sens", await attendre(func() -> bool: return x.global_position.x > -8.0, 14.0)); await a_cote(-7.5, -9); x.a_virer = 0; x.rappeler(Vector3(0, 1.3, -11.7), PI / 2 * 0.0); verif("bloque au mauvais endroit, il rentre", await attendre(func() -> bool: return x.global_position.x < -7.0, 26.0))
	Etat.faire("pg_releve_3"); j.charger("plateau", Vector3(-4, 1.4, -8)); h = j.heros; await tic(30); g = j.monde.boss; verif("reprise : un Geant assis, deux Porteurs", g.combien() == 1 and g.porteurs[2] == null and g.porteurs[0] != null); verif("l'eclair passe sous le Porteur en place", await attendre(func() -> bool: return g.porteurs[1].eveil > 0, 6.0))
func e164() -> void: # la porte de la vallee, l'aller et le retour, puis le bas de la gorge
	await partie("vallee", Vector3(40, 0.2, -62), ["bloc"], ["auroch"]); await tic(20); j.auto = true; await aller(40, -68.6, 0.4, 5.0); await tic(10); verif("fermee avant la Baleine : %s" % h.proche, h.proche != null and h.proche.invite() == "Regarder la porte"); Etat.faire("baleine"); await tic(10); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "plateau", 5.0); h = j.heros; await tic(60); verif("on arrive sur le plateau : %s" % h.global_position, j.monde.nom == "plateau" and h.au_sol)
	await a_cote(0, 68.4); await tourner(0, 72); await tic(8); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "vallee", 5.0); h = j.heros; await tic(60); verif("et on revient : %s" % h.global_position, j.monde.nom == "vallee" and h.au_sol and h.global_position.distance_to(Vector3(40, 0, -66)) < 3.0)
	verif("Meme Silex parle du nord-est", "nord-est" in str(j.monde.region.parler(j.monde, meca("meme")))); j.charger("plateau", Vector3(3, 0.2, -62)); h = j.heros; j.auto = true; await tic(20); await aller(3, -69.2, 0.4, 4.0); await tic(8); verif("la gorge attend trois cailloux", h.proche != null and h.proche.invite() == "Regarder la porte"); for f in ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3"]: Etat.faire(f)
	await tic(8); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "tonnerre", 5.0); h = j.heros; await tic(60); verif("dans la gorge : %s" % h.global_position, j.monde.nom == "tonnerre" and h.au_sol); await a_cote(0, 52); await tourner(0, 56); await tic(8); await coup("agir", 10); await attendre(func() -> bool: return j.monde.nom == "plateau", 5.0); h = j.heros; await tic(60); verif("et dehors : %s" % h.global_position, h.au_sol and h.global_position.distance_to(Vector3(3, 0, -65)) < 3.0)
func e165() -> void: await toutes_ici([["plateau", Vector3(-3, 1.4, -9)], ["plateau", Vector3(0, 0.2, 60)]])
func e166() -> void: await toutes_ici([["tonnerre", Vector3(0, 0.2, 31)], ["tonnerre", Vector3(46, -1.8, 12)]])
func toutes_ici(lieux: Array) -> void: # toutes les empreintes au milieu des Geants et dans la gorge : rien ne casse, personne n'est coince
	for lieu in lieux:
		var mal := []; var rien := []; await partie(lieu[0], lieu[1], Empreintes.TOUT.keys(), ["pg_caillou_1", "pg_caillou_2", "pg_caillou_3", "to_ombre", "to_porteur_1", "to_porteur_2"] + (["to_porteur_3"] if lieu[0] == "plateau" else []))
		for id in Empreintes.TOUT:
			h.global_position = lieu[1]; h.velocity = Vector3.ZERO; h.bloque = false; await tic(8); var x := await peins_la(id, Vector2(lieu[1].x, lieu[1].z - 6.0), 60)
			if x == null and h.plane == null: rien.append(id)
			await tic(60); await coup("effacer", 12); if h.global_position.y < lieu[1].y - 4.0 or not is_finite(h.global_position.x): mal.append(id)
		h.global_position = lieu[1]; h.velocity = Vector3.ZERO; j.auto = true; await tic(30); var p0 := h.global_position; await aller(p0.x, p0.z + 2.0, 0.4, 4.0); verif("%s %s : rien de casse %s, pas peint %s" % [lieu[0], lieu[1], mal, rien], mal.is_empty() and rien.size() < 4 and h.global_position.distance_to(p0) > 1.0)
func e167() -> void: # le pointille : la mauvaise peinture ne prend pas, la bonne reste pour toujours
	await partie("coeur", Vector3(0, 0.2, 52), ["bloc", "rondin"]); await tic(20); var b := await peins_la("bloc", Vector2(0, 46), 60); verif("un bloc ne finit pas un rondin", not Etat.fait("co_pt_1")); await coup("effacer", 10); await a_cote(0, 49.2); await peins_la("rondin", Vector2(0, 40), 40); verif("le rondin est fini", Etat.fait("co_pt_1") and h.copies.is_empty())
	j.auto = true; verif("on traverse", await aller(0, 41, 0.4, 6.0) and h.au_sol and h.global_position.y > -0.5); await coup("effacer", 10); j.charger("coeur", Vector3(0, 0.2, 49.5)); h = j.heros; j.auto = true; await tic(20); verif("au retour, le pont est toujours la : %s" % h.global_position, await aller(0, 41, 0.4, 6.0) and h.global_position.y > -0.5)
func e168() -> void: # le pli : tirer la page debout, elle fait un pont
	await partie("coeur", Vector3(0, 0.2, 38.2), ["bloc", "rondin"], ["co_pt_1"]); await tic(20); await tourner(0, 30); await tic(10); await coup("liane", 10); verif("la liane tient la languette", h.lie == meca("co_pli_1").languette); h.e.dir = Vector2(0, 1); await attendre(func() -> bool: return Etat.fait("co_pli_1"), 4.0); h.e.dir = Vector2.ZERO
	verif("la page se couche", Etat.fait("co_pli_1") and h.lie == null and await attendre(func() -> bool: return meca("co_pli_1").tire >= 1.0, 4.0)); j.auto = true; verif("on marche dessus : %s" % h.global_position, await aller(0, 28, 0.5, 7.0) and h.au_sol and h.global_position.y > -0.5)
	j.charger("coeur", Vector3(0, 0.2, 38.5)); h = j.heros; j.auto = true; await tic(20); verif("elle reste couchee", await aller(0, 28, 0.5, 7.0))
func e169() -> void: # la gomme : elle efface la copie, pas le dessin fini
	await partie("coeur", Vector3(6.4, 0.2, 28.6), ["bloc", "rondin"], ["co_pt_1", "co_pli_1"]); await tic(20); await a_cote(6.4, 26.6); await peins_la("bloc", Vector2(6.4, 20), 10); verif("la dalle descend", await attendre(func() -> bool: return j.monde.est_actif("co_d_1"), 3.0)); await a_cote(6.4, 29); verif("la gomme passe avant que ce soit sec", await attendre(func() -> bool: return h.copies.is_empty(), 9.0) and not Etat.fait("co_sec_1"))
	await a_cote(2.4, 26.5); var g := meca("co_g_1"); await attendre(func() -> bool: return g.global_position.x < -4.0, 9.0); await peins_la("bloc", Vector2(2.4, 20), 20); verif("le dessin est fini", Etat.fait("co_pt_2")); await a_cote(4.4, 29); await tic(900); verif("la gomme reste de son cote (%.1f)" % g.global_position.x, g.global_position.x < 1.6)
	await a_cote(6.4, 26.6); await peins_la("bloc", Vector2(6.4, 20), 10); await a_cote(4, 29); verif("la peinture seche", await attendre(func() -> bool: return Etat.fait("co_sec_1"), 10.0)); verif("Ougo n'a pas perdu de flamme", Etat.vie == Etat.vie_max); await a_cote(0, 21.6); j.auto = true; verif("on passe a la Marge", await aller(0, 12, 0.5, 6.0))
func e170() -> void: # l'ouest : deux plis, la page qui se releve, la page au vent
	await partie("coeur", Vector3(-15.6, 0.2, 4), ["bloc", "eventail"]); await tic(20)
	for q in [["co_pli_2", -15.6, -24.0], ["co_pli_3", -24.6, -32.5]]:
		await a_cote(q[1], 4); await tourner(-40, 4); await tic(5); await coup("liane", 8); h.e.dir = Vector2(1, 0); await attendre(func() -> bool: return Etat.fait(q[0]), 3.0); h.e.dir = Vector2.ZERO; await attendre(func() -> bool: return meca(q[0]).tire >= 1.0, 4.0); j.auto = true; verif("%s passe : %s" % [q[0], h.global_position], await aller(q[2], 4, 0.5, 6.0) and h.global_position.y > -0.5)
	var p := meca("co_pli_4"); await a_cote(-35.3, 13); await tourner(-50, 13); await tic(5); await coup("liane", 8); verif("la languette au loin", h.lie == p.languette); h.e.dir = Vector2(1, 0); await attendre(func() -> bool: return p.tombe, 3.0); h.e.dir = Vector2.ZERO; await attendre(func() -> bool: return p.tire >= 1.0, 4.0); await tic(400); verif("sans poids, elle se releve", p.tire < 0.1 and not Etat.fait("co_pli_4"))
	await a_cote(-35.3, 13); await tourner(-50, 13); await tic(5); await coup("liane", 8); h.e.dir = Vector2(1, 0); await attendre(func() -> bool: return p.tombe, 3.0); h.e.dir = Vector2.ZERO; await a_cote(-34.8, 13); await attendre(func() -> bool: return p.tire >= 1.0, 4.0); await peins_la("bloc", Vector2(-40, 13), 20); verif("un bloc la retient", Etat.fait("co_pli_4")); await coup("effacer", 10); await a_cote(-34, 13); j.auto = true; verif("on traverse", await aller(-45, 13, 0.5, 7.0) and h.global_position.y > -0.5)
	var v := meca("co_pli_5"); await a_cote(-45.6, -7); await peins_la("eventail", Vector2(-60, -7), 20); verif("le vent la couche", await attendre(func() -> bool: return v.tire >= 1.0, 6.0) and Etat.fait("co_pli_5")); await coup("effacer", 10); j.auto = true; verif("vers la tache", await aller(-58, -7, 0.5, 8.0) and h.global_position.y > -0.5); await aller(-58, 3.6, 0.5, 6.0); await coup("agir", 10); verif("la tache rouge", Etat.fait("co_page"))
func e171() -> void: # l'est : le papier glace, les devinettes, le tambour
	await partie("coeur", Vector3(16.6, 0.2, 4), ["rondin", "os", "tortue", "grillon", "marcheur", "glacon", "tambour", "bloc"]); await tic(20); await peins_la("rondin", Vector2(30, 4), 10); verif("rondin", Etat.fait("co_pt_3")); await a_cote(25, 4); await peins_la("os", Vector2(40, 4), 10); verif("os", Etat.fait("co_pt_4")); await a_cote(16.6, 4); j.auto = true; verif("les deux ponts : %s" % h.global_position, await aller(33, 4, 0.5, 9.0) and h.global_position.y > -0.5)
	await peins_la("bloc", Vector2(33, 20), 10); verif("le papier glace refuse", h.copies.is_empty()); await a_cote(38.6, 4); await peins_la("bloc", Vector2(60, 4), 10); verif("mauvaise reponse", not Etat.fait("co_pt_5") and h.copies.is_empty()); await peins_la("tortue", Vector2(60, 4), 10); verif("la tortue", Etat.fait("co_pt_5")); j.auto = true; verif("on passe sur son dos : %s" % h.global_position, await aller(44.8, 4, 0.5, 6.0) and h.global_position.y > -0.5)
	verif("pas encore de tambour", not meca("co_pt_9").is_in_group("pointilles")); for q in [["grillon", -10], ["marcheur", -1], ["glacon", 17]]: await a_cote(47, q[1]); await peins_la(q[0], Vector2(60, q[1]), 10)
	verif("les trois devinettes", Etat.fait("co_pt_6") and Etat.fait("co_pt_7") and Etat.fait("co_pt_8")); await tic(5); await a_cote(49, 8); await peins_la("tambour", Vector2(60, 8), 10); verif("le tambour", Etat.fait("co_pt_9")); await a_cote(48.4, 8); h.e.tenir_saut = true; h.e.dir = Vector2(1, 0); await coup("saut", 3); await attendre(func() -> bool: return h.global_position.y > 4.0, 3.0); await attendre(func() -> bool: return h.au_sol, 3.0); h.e.tenir_saut = false; h.e.dir = Vector2.ZERO; verif("en haut : %s" % h.global_position, h.global_position.y > 3.2 and h.global_position.x > 52.0); j.auto = true; await aller(57, 4, 0.6, 6.0); await coup("agir", 10); verif("la tache bleue", Etat.fait("co_cahier"))
func e172() -> void: # le nord : nourrir la gomme pour qu'elle ouvre les murs
	await partie("coeur", Vector3(2, 0.2, -31), ["bloc"]); await tic(20); var g := meca("co_g_2")
	for q in [[-2.0, -33.0, -10], [-9.6, -36.8, -39]]: await a_cote(q[0], q[1]); await tourner(-10, q[2]); await peins_la("bloc", Vector2(-10, -42) if q[0] < -5 else Vector2(-20, -33), 10); await a_cote(q[0] + 3.0, q[1] + 3.0); verif("elle mange", await attendre(func() -> bool: return h.copies.is_empty(), 9.0)); await tic(20)
	verif("le premier gribouillis : %s" % g.global_position, Etat.fait("co_grib_1")); j.auto = true; await a_cote(-10, -44.6); await tourner(-10, -52); await coup("liane", 8); h.e.dir = Vector2(0, 1); await attendre(func() -> bool: return Etat.fait("co_pli_6"), 3.0); h.e.dir = Vector2.ZERO; verif("la page se couche", await attendre(func() -> bool: return meca("co_pli_6").tire >= 1.0, 4.0))
	for q in [Vector2(-10, -44.4), Vector2(-10, -53.6), Vector2(-2.6, -56)]: await a_cote(q.x - 1.2, q.y - (1.6 if q.x < -5 else 0.0)); await peins_la("bloc", q + Vector2(1.0, 0.0), 5); await a_cote(-14, -57); verif("elle suit %s : %s" % [q, g.global_position], await attendre(func() -> bool: return h.copies.is_empty(), 9.0)); await tic(10)
	verif("le deuxieme gribouillis", Etat.fait("co_grib_2")); await a_cote(-3, -58.6); j.auto = true; await aller(-2.6, -56, 0.5, 4.0); await aller(5, -56, 0.6, 6.0); await aller(10, -51, 0.6, 6.0); await coup("agir", 10); verif("la tache jaune : %s" % h.global_position, Etat.fait("co_gomme"))
func e173() -> void: # la Page Blanche : la page a endormir, puis le courant d'air
	await partie("blanche", Vector3(0, 0.2, 25.6), ["bloc", "eventail", "tambour"]); await tic(20); var p := meca("bl_pli_1"); var g := meca("bl_g_1")
	await a_cote(9, 37); await tourner(12, 40); await a_cote(0, 23.5); await tourner(0, 15); await coup("liane", 8); verif("la languette", h.lie == p.languette); h.e.dir = Vector2(0, 1); await attendre(func() -> bool: return p.tombe, 3.0); h.e.dir = Vector2.ZERO; await attendre(func() -> bool: return p.tire >= 1.0, 4.0); await a_cote(0, 24.8); await peins_la("bloc", Vector2(0, 15), 10); verif("la gomme le mange avant", await attendre(func() -> bool: return h.copies.is_empty(), 6.0) and not Etat.fait("bl_pli_1"))
	await attendre(func() -> bool: return p.tire <= 0.0, 6.0); await a_cote(9, 36); await peins_la("bloc", Vector2(12, 38), 10); await tic(90); await attendre(func() -> bool: return g.global_position.z > 33.0, 8.0); await tic(60); 
	await a_cote(0, 23.5); await tourner(0, 15); await coup("liane", 8); h.e.dir = Vector2(0, 1); await attendre(func() -> bool: return p.tombe, 3.0); h.e.dir = Vector2.ZERO; await a_cote(0, 24.8); await attendre(func() -> bool: return p.tire >= 1.0, 4.0); await peins_la("bloc", Vector2(0, 15), 10); verif("elle s'endort : gomme %s" % g.global_position, await attendre(func() -> bool: return Etat.fait("bl_pli_1"), 7.0))
	await coup("effacer", 10); await a_cote(0, 25); j.auto = true; verif("on traverse : %s" % h.global_position, await aller(0, 12, 0.5, 9.0) and h.global_position.y > -0.5)
	await a_cote(0, 0.6); await peins_la("tambour", Vector2(0, -6), 10); verif("pas un tambour", not Etat.fait("bl_pt_1")); await peins_la("eventail", Vector2(0, -6), 10); verif("l'eventail", Etat.fait("bl_pt_1")); verif("le vent couche la page", await attendre(func() -> bool: return meca("bl_pli_2").tire >= 1.0, 8.0)); await a_cote(1.2, -4.2); j.auto = true; await aller(0.6, -13.9, 0.3, 4.0); await tic(40); await lire(); verif("vers le Blanc : %s" % h.global_position, await aller(0.6, -16.5, 0.5, 9.0) and h.global_position.y > -0.5)
func e174() -> void: # le Blanc : six souvenirs, puis une main
	await partie("blanche", Vector3(0, 0.2, -17.5), ["bloc", "champilampe", "coquille", "graine", "nuagedodu", "grenouille"], ["bl_pli_1", "bl_pli_2"]); await tic(30); var b: Blanc = j.monde.boss; await lire(); verif("il ecoute", await attendre(func() -> bool: return b.etat == "ecoute", 3.0))
	await a_cote(3, -31); await peins_la("bloc", Vector2(3, -40), 10); verif("son soupir efface", h.copies.size() == 1 and await attendre(func() -> bool: return h.copies.is_empty(), 14.0))
	for i in 6:
		var q: Array = Blanc.DESSINS[i]; var p: Vector3 = b.global_position + q[1]; await lire(); await attendre(func() -> bool: return b.etat == "ecoute", 4.0)
		if q[1].y > 1.0: await a_cote(p.x, p.z + 3.4); await peins_la("bloc", Vector2(p.x, p.z), 12); h.global_position += Vector3(0, 1.4, -1.3); h.velocity = Vector3.ZERO; await tic(14); verif("debout sur le bloc : %s" % h.global_position, h.global_position.y > 1.0)
		else: await a_cote(p.x, p.z + 1.7)
		await peins_la(q[0], Vector2(p.x, p.z), 12); verif("%s est revenu" % q[0], b.fait_(i)); if i in [0, 2, 5]: await tic(80)
	await lire(); await tic(20); verif("il tend la main", b.etat == "main"); await a_cote(0, -35); await tourner(0, -42); await tic(10); verif("on peut la prendre", h.proche != null and h.proche.g == "mainblanche"); await coup("agir", 20); verif("le Blanc sourit", Etat.fait("blanc") and b.fini)
	await attendre(func() -> bool: return not j.hud.lignes.is_empty(), 9.0); await lire(); verif("la derniere page s'ouvre", j.hud.ecran == "fin"); j.hud.valider(); verif("elle se ferme", j.hud.ecran == ""); await tic(20); verif("tout est en couleur", await attendre(func() -> bool: return j.monde.blanc_r[0] <= 0.0, 9.0)); j.charger("blanche", Vector3(0, 0.2, -20)); h = j.heros; await tic(30); verif("au retour, il sourit encore", j.monde.boss.fini and j.monde.boss.main_ != null)
func e175() -> void: # la porte du Blanc, l'aller et le retour
	await partie("vallee", Vector3(24, 0.2, -66), ["bloc"], ["auroch"]); await aller(24, -70.6, 0.4, 4.0); await coup("agir", 10); await lire(); verif("fermee avant les Geants", j.monde.nom == "vallee"); await partie("vallee", Vector3(24, 0.2, -64), ["bloc"], ["auroch", "geants"]); await aller(24, -70.6, 0.4, 5.0); await coup("agir", 10); verif("dans le livre", await attendre(func() -> bool: return j.monde.nom == "coeur", 5.0)); h = j.heros; await tic(60); verif("debout : %s" % h.global_position, h.au_sol and h.global_position.y > -0.5)
	j.auto = true; await aller(0, 68.4, 0.4, 5.0); await coup("agir", 10); verif("retour", await attendre(func() -> bool: return j.monde.nom == "vallee", 5.0)); h = j.heros; await tic(60); verif("devant la porte : %s" % h.global_position, h.au_sol and h.global_position.distance_to(Vector3(24, 0, -66.5)) < 2.0)
	await partie("coeur", Vector3(-9, 0.2, -1.5), ["bloc"], ["geants", "co_vu_croquis"]); await aller(-9, -4.0, 0.4, 4.0); await coup("agir", 10); await lire(); verif("la Page Blanche attend trois taches", j.monde.nom == "coeur"); for f in ["co_page", "co_cahier", "co_gomme"]: Etat.faire(f)
	await tic(30); await coup("agir", 10); verif("elle s'ouvre", await attendre(func() -> bool: return j.monde.nom == "blanche", 5.0)); h = j.heros; await tic(60); verif("debout sur la page zero", h.au_sol and h.global_position.y > -0.5); await tourner(0, 60); j.auto = true; await aller(0, 49.6, 0.4, 5.0); await coup("agir", 10); verif("et on ressort", await attendre(func() -> bool: return j.monde.nom == "coeur", 5.0))
func e176() -> void: # les gens de la Marge
	await partie("coeur", Vector3(-3.0, 0.2, 7.2), ["bloc"]); await tourner(-3.6, 8.6); await tic(5); await coup("agir", 6); verif("Maitre Croquis", j.hud.qui == "Maître Croquis"); await lire(); verif("on sait quoi faire : %s" % j.objectif(), Etat.fait("co_vu_croquis") and "taches" in j.objectif()); Etat.ambres = 21; var o := Etat.ocre_max; await tic(20); await coup("agir", 6); await lire(); verif("le troc", Etat.ocre_max == o + 1 and Etat.ambres == 1)
	for i in 5: var x := meca("co_crayon_%d" % (i + 1)); await a_cote(x.global_position.x + 0.8, x.global_position.z + 0.8); await tourner(x.global_position.x, x.global_position.z); await tic(6); await coup("agir", 8); verif("crayon %d" % (i + 1), Etat.fait("co_crayon_%d" % (i + 1)))
	var v := Etat.vie_max; await a_cote(-6.6, 0.8); await tourner(-7.4, -0.6); await tic(6); await coup("agir", 6); await lire(); verif("Gribouillon remercie", Etat.fait("co_merci") and Etat.vie_max == v + 1); await a_cote(7.4, 2.6); await tourner(8.6, 2.0); await tic(6); await coup("agir", 6); verif("Tante Rature", j.hud.qui == "Tante Rature")
	await lire(); await a_cote(4.0, 10.0); await tic(30); verif("la pierre de voyage", Etat.fait("voyage_co_marge") or j.heros.proche != null)
func e177() -> void: # audit de la 1.0.0 : un refus ne coute rien, une sauvegarde ratee ne se perd pas en silence, des reglages faux ne cassent rien
	await partie("volcan", Vector3(1, 0, -8), ["bloc", "tortue", "mammouton", "geyser"], ["auroch"]); await tic(10); var bas: Node3D = j.monde.creer_copie("bloc", h.global_position + Vector3.DOWN * 0.05, 0.0); h.copies.append(bas); h.global_position.y = bas.global_position.y + 1.25; await tic(30); var loin: Node3D = j.monde.creer_copie("bloc", h.global_position + Vector3(4, 0, 4), 0.0); h.copies.append(loin); await tic(5)
	verif("Ougo est debout sur sa copie", bas in h._dessous()); choisir("mammouton"); await tic(6); h.pose_ok = true; h.refus = ""; h.peindre(); await tic(3); verif("refus : aucune copie n'est perdue (%d sur 2)" % h.copies.filter(func(c: Variant) -> bool: return is_instance_valid(c)).size(), h.copies.size() == 2 and is_instance_valid(loin) and not loin.is_queued_for_deletion())
	Etat.oublier(); Etat.pos = Vector3.ZERO; var vrai: String = Etat.fichier; Etat.fichier = "user://dossier_absent/partie.json"; j.auto = false; j.pause(); await tic(2); var l: Array = j.hud.menu.l; l[-1][1].call(); await tic(3); verif("sauvegarde impossible : on reste dans la partie (%s)" % j.hud.menu.titre, j.joue and "sauv" in j.hud.menu.titre); Etat.fichier = vrai; j.auto = true; j.fermer()
	Etat.oublier(); Etat.region = "vallee"; Etat.ambres = 6; Etat.sauver(); Etat.ambres = 7; Etat.sauver(); DirAccess.rename_absolute(Etat.fichier, Etat._a_cote("neuve")); Etat.neuf(); verif("coupure juste avant la fin : la plus recente revient (%d)" % Etat.ambres, Etat.existe() and Etat.charger() and Etat.ambres == 7 and Etat.secouru == "")
	var r: Dictionary = Etat.reglages.duplicate(); Etat.regler({"son": "fort", "musique": -4, "vr_doux": 3, "vr_tourne": true, "inconnu": 1}); verif("reglages faux : %s" % Etat.reglages, Etat.reglages.son == r.son and Etat.reglages.musique == 0.0 and Etat.reglages.vr_doux == r.vr_doux and Etat.reglages.vr_tourne and not Etat.reglages.has("inconnu")); Etat.reglages = r
	for q in ["vallee", "falaises", "archipel", "coeur"]: Etat.region = q; Etat.pos = Vector3(700, 0, 700); Etat.sauver(); j.continuer(); h = j.heros; await tic(60); verif("place hors de la carte, %s : %s" % [q, h.global_position], absf(h.global_position.x) < 85.0 and absf(h.global_position.z) < 85.0)
func e178() -> void: # le numero d'une perle d'ambre est dans les parties sauvees : l'ordre des perles ne doit jamais changer, on en ajoute seulement a la fin
	var f := "res://tools/perles.json"; var sues: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(f)) if FileAccess.file_exists(f) else {}; var la := {}
	for n in DirAccess.get_files_at("res://scripts/regions"): if n.ends_with(".gd"): var l := []; for o in Monde.donnees(n.get_basename()).objets: if o.g == "ambre": l.append([snappedf(o.p.x, 0.01), snappedf(o.p.y, 0.01)]);  if not l.is_empty(): la[n.get_basename()] = l
	if OS.has_environment("PERLES"): var o := FileAccess.open(f, FileAccess.WRITE); o.store_string(JSON.stringify(la)); o.close(); sues = la
	verif("toutes les terres sont suivies : %d" % la.size(), la.size() == sues.size() and la.size() > 15)
	for n in sues: verif("%s : %d perles, dans le meme ordre" % [n, la[n].size()], str(JSON.parse_string(JSON.stringify(la[n]))).left(str(sues[n]).length() - 1) == str(sues[n]).left(-1))
func e179() -> void: # les empreintes par familles, et les favorites
	var vues := []; for f in Empreintes.FAMILLES: vues.append_array(f[1])
	verif("chaque empreinte a une seule famille : %d" % vues.size(), vues.size() == Empreintes.TOUT.size() and Empreintes.TOUT.keys().all(func(q: String) -> bool: return vues.count(q) == 1))
	await partie("vallee", Vector3(0, 0, 20), Empreintes.TOUT.keys()); choisir("feu"); j.commun(false, false, true, false, false); await tic(4); var hu: Hud = j.hud; var l := hu.ordre(); verif("la page s'ouvre sur l'empreinte en main", hu.ecran == "roue" and l.size() == 32 and l[hu.sel] == "feu" and hu.zones.size() == 32)
	var atteints := {}; hu.sel = 0; for i in 40: atteints[l[hu.sel]] = true; hu.nav(1, 0)
	verif("a droite, on passe par toutes : %d" % atteints.size(), atteints.size() == 32); hu.sel = 0; for i in 4: hu.nav(0, 1)
	verif("en bas, quatre familles plus loin : %s" % l[hu.sel], l[hu.sel] == "raptounet"); hu.nav(0, 1); verif("la derniere ligne arrete", l[hu.sel] == "raptounet"); hu.sel = l.find("nautile"); hu.nav(0, 1); hu.nav(0, 1); verif("une ligne plus courte prend le bout : %s" % l[hu.sel], l[hu.sel] == "miroir"); hu.nav(0, -1); hu.nav(0, -1); hu.nav(0, -1); hu.nav(0, -1); verif("en haut : %s" % l[hu.sel], l[hu.sel] == "marcheur")
	for q in ["bloc", "tortue", "ptero"]: hu.sel = l.find(q); hu.favori()
	verif("trois favorites", Etat.favoris == ["bloc", "tortue", "ptero"]); hu.sel = l.find("tortue"); hu.valider(); await tic(3); verif("choisir ferme la page", hu.ecran == "" and Etat.courant() == "tortue"); var suite := []; for i in 3: Etat.tourner(1); suite.append(Etat.courant())
	verif("la molette ne passe que par elles : %s" % [suite], suite == ["ptero", "bloc", "tortue"]); choisir("miroir"); verif("depuis une autre, on revient aux favorites", Etat.voisine(1) == "bloc" and Etat.voisine(-1) == "ptero"); Etat.tourner(-1); verif("en arriere", Etat.courant() == "ptero")
	Etat.sauver(); Etat.neuf(); verif("partie neuve sans favorite", Etat.favoris.is_empty()); verif("les favorites sont dans la partie", Etat.charger() and Etat.favoris == ["bloc", "tortue", "ptero"]); for q in ["bloc", "tortue", "ptero"]: Etat.favori(q)
	choisir("bloc"); Etat.tourner(1); verif("sans favorite, toutes, comme avant : %s" % Etat.courant(), Etat.favoris.is_empty() and Etat.courant() == "rondin"); Etat.tourner(-1); Etat.tourner(-1); verif("et en arriere : %s" % Etat.courant(), Etat.courant() == Etat.connus[-1])
	j.auto = false; Etat.choisi = 0; j.commun(false, false, true, false, false); await tic(4); await manette(JOY_BUTTON_X); verif("X a la manette met la favorite", Etat.favoris == ["bloc"] and hu.ecran == "roue"); var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_RIGHT; c.pressed = true; c.position = hu.zones[1].get_center(); j._input(c); await tic(3); verif("clic droit aussi : %s" % [Etat.favoris], Etat.favoris == ["bloc", l[1]]); j.fermer(); j.auto = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func e180() -> void: # la musique d'un lieu se promene, celle d'un gardien reste
	var S := Sons; S.morceau = ""; S.entendu = {}; S.musique("vallee"); verif("le theme d'abord, la nature derriere", S.joue == "m_vallee" and S.suite.size() == 5 and S.nature.playing and S.reste > 30.0)
	var vus := {}; var double := 0; var silences := 0; var avant := S.joue
	for i in 30:
		S._process(S.reste - 1.5); silences += int(not S.mus.playing or not S.autre.playing or S.mus == S.autre); double += int(S.joue == avant); avant = S.joue; vus[S.joue] = true
	verif("cinq morceaux, jamais deux fois de suite, chacun sur la queue de l'autre : %s, %d, %d" % [vus.keys(), double, silences], vus.size() == 5 and double == 0 and silences == 0)
	S.musique("gardien"); var r := S.reste; S._process(500.0); verif("le gardien : en boucle, sans ambiance", S.joue == "m_gardien" and (S.mus.stream as AudioStreamOggVorbis).loop and S.suite.is_empty() and S.reste == r and S.nature.stream == null)
	avant = S.entendu.vallee; S.musique("vallee"); verif("on revient dans la vallee : ni le theme, ni le dernier entendu (%s, %s)" % [avant, S.joue], S.joue != avant and S.joue != "m_vallee" and S.joue in S.suite)
	S.mus.stop(); S._process(0.01); verif("coupee, elle repart", S.mus.playing)
	for n: String in ["foret", "marais", "desert"]: S.musique(n); await tic(40)   # trois lieux coup sur coup
	await tic(900); verif("apres trois changements rapides, un seul morceau, a pleine force : %s, %.1f dB" % [S.joue, S.mus.volume_db], S.joue == "m_desert" and S.mus.playing and absf(S.mus.volume_db) < 0.1 and not S.autre.playing)
	S.entendu = {}; S.musique("falaises_fin"); verif("apres le gardien, le theme heureux et les balades de la terre", S.joue == "m_falaises_fin" and "m_falaises_b" in S.suite and not "m_falaises" in S.suite)
	var manque := []
	for n in DirAccess.get_files_at("res://scripts/regions"):
		if not n.ends_with(".gd"): continue
		var d := Monde.donnees(n.get_basename()); S.entendu = {}; S.musique(d.musique); if S.suite.size() < (5 if FileAccess.file_exists("res://sons/m_%s_e.ogg.import" % S.lieu(d.musique)) else 4) or (S.mus.stream is AudioStreamOggVorbis and S.mus.stream.loop) or S.nature.stream == null or not (S.nature.stream as AudioStreamOggVorbis).loop: manque.append(n)
	verif("chaque lieu a ses morceaux et sa nature : %s" % [manque], manque.is_empty())

func e181() -> void: # quatre parties cote a cote
	var choix := func(n: int) -> void: j.hud.menu.l[n][1].call(); h = j.heros; await tic(3)
	for p in range(1, 5): Etat.sur(p, Etat.oublier)
	Etat.place = 1; j.titre(); h = j.heros; await tic(2); var noms := func() -> Array: return j.hud.menu.l.map(func(q: Array) -> Variant: return q[0])
	verif("sans partie : %s" % [noms.call()], noms.call()[0] == "Nouvelle partie" and not "Mes parties" in noms.call())
	for p in range(1, 5): # quatre nouvelles parties, chacune chez elle
		if p > 1: await choix.call(1)
		else: await choix.call(0)
		verif("nouvelle partie %d" % p, j.joue and Etat.place == p and Etat.ambres == 0); Etat.ambres = p * 10; Etat.joue = 3600.0 * p + 300.0; Etat.sauver(); await tic(8); j.titre(); h = j.heros; await tic(2)
	var ok := true
	for p in range(1, 5): ok = ok and int(Etat.apercu(p).get("ambres", 0)) == p * 10
	verif("aucune n'a ecrase une autre", ok and Etat.prises() == [1, 2, 3, 4] and Etat.libre() == 0)
	await choix.call(2); verif("la liste : %s" % [noms.call()], noms.call().size() == 5 and "Partie 2 : Vallée des Fougères, 2 h 05, 20 ambres" == noms.call()[1] and j.hud.sel == 3)
	await choix.call(1); await choix.call(0); verif("jouer la deuxieme", j.joue and Etat.place == 2 and Etat.ambres == 20); Etat.ambres = 21; Etat.sauver(); j.titre(); h = j.heros; await tic(2)
	Etat.place = 4; Etat.neuf(); await choix.call(0); verif("Continuer reprend la derniere jouee : %d" % Etat.place, Etat.place == 2 and Etat.ambres == 21); j.titre(); h = j.heros; await tic(2)
	await choix.call(1); verif("plus de place : on choisit laquelle remplacer", not j.joue and "remplacer" in j.hud.menu.titre and j.hud.sel == 4); await choix.call(2); verif("et on confirme", "sera effacée" in j.hud.menu.titre); await choix.call(0); verif("non : rien ne change", "remplacer" in j.hud.menu.titre and int(Etat.apercu(3).ambres) == 30)
	await choix.call(2); await choix.call(1); verif("oui : la troisieme recommence", j.joue and Etat.place == 3 and Etat.ambres == 0); Etat.sauver(); j.titre(); h = j.heros; await tic(2); verif("les autres restent", int(Etat.apercu(1).ambres) == 10 and int(Etat.apercu(2).ambres) == 21 and int(Etat.apercu(3).ambres) == 0 and int(Etat.apercu(4).ambres) == 40)
	j.parties(); await choix.call(3); await choix.call(1); verif("effacer demande d'abord", "toujours" in j.hud.menu.titre and Etat.prises().size() == 4); await choix.call(1); verif("effacee, la place est libre", Etat.prises() == [1, 2, 3] and Etat.libre() == 4 and j.hud.menu.l.size() == 4)
	var f := FileAccess.open(Etat.sur(2, Etat.ici), FileAccess.WRITE); f.store_string("{"); f.close(); DirAccess.remove_absolute(Etat.sur(2, func() -> String: return Etat._a_cote("secours"))); j.parties(); verif("une partie abimee est dans la liste", noms.call()[1] == "Partie 2 : abîmée")
	for p in range(1, 5): Etat.sur(p, Etat.oublier)
	Etat.place = 1
func e182() -> void: # PC : dos a la falaise ou a une porte, la camera n'entre pas dans la roche, ne passe pas derriere la porte, et Ougo reste dans l'image
	var n := 0; var dedans := []; var derriere := []; var dehors := []
	for reg: String in ["foret", "arbre", "glacier", "crane", "panier", "tonnerre", "vallee", "marais"]:
		await partie(reg, Vector3.ZERO, []); h.process_mode = PROCESS_MODE_DISABLED
		for o in j.monde.d.objets:
			if not o.g in ["passage", "porte"]: continue
			var a: float = o.get("a", 0.0)
			for k: float in [1.3, 2.6]:
				var p := Vector3(o.p.x + sin(a) * k, 0, o.p.y + cos(a) * k); p.y = j.monde.hauteur(p.x, p.z); h.global_position = p; await get_tree().physics_frame
				for i in 12:
					j.pivot = p + Vector3.UP * 1.1; j.lacet = i * TAU / 12; j.tangage = -0.62; for r in 3: j._camera(5.0)
					var c: Vector3 = j.cam.global_position; n += 1; var ou := [reg, o.get("id", "?"), k, i]
					if j.monde.mur(c.x, c.z) + 0.05 > c.y: dedans.append(ou)
					if j.monde.barre(p, c - (c - p - Vector3.UP * 1.3).normalized() * 0.35): derriere.append(ou + [(c - p).snapped(Vector3.ONE * 0.1)])
					if not j.cam.is_position_in_frustum(p + Vector3.UP * 1.3): dehors.append(ou)
		h.process_mode = PROCESS_MODE_INHERIT
	verif("%d vues, %d dans la roche %s" % [n, dedans.size(), dedans.slice(0, 4)], n > 400 and dedans.is_empty())
	verif("%d derriere une porte fermee %s" % [derriere.size(), derriere.slice(0, 4)], derriere.size() <= 2)
	verif("%d fois ou la tete d'Ougo sort de l'image %s" % [dehors.size(), dehors.slice(0, 4)], dehors.is_empty())
func _elan(cours: bool, saute: bool) -> Array: # vite, puis la longueur du saut
	h.velocity = Vector3.ZERO; h.global_position = Vector3(-5, j.monde.hauteur(-5, 20) + 0.05, 20); await tic(20); h.e.tenir_course = cours; h.e.dir = Vector2(1, 0); await tic(40); var v := Vector2(h.velocity.x, h.velocity.z).length(); var x := h.global_position.x; var y := h.global_position.y
	if saute: h.e.tenir_saut = true; h.e.coup("saut"); await tic(3); await attendre(func() -> bool: return h.au_sol, 3.0); h.e.tenir_saut = false
	var r := [v, h.global_position.x - x, h.global_position.y - y]; h.e.dir = Vector2.ZERO; h.e.tenir_course = false; await tic(40); return r
func e183() -> void: # courir : plus vite au sol, mais jamais plus loin en sautant, ni sur la glace, ni contre le vent
	await partie("vallee", Vector3(-5, 0, 20), []); h.collision_mask = 1
	var m: Array = await _elan(false, true); var c: Array = await _elan(true, true)
	verif("il marche a %.1f, il court a %.1f" % [m[0], c[0]], absf(m[0] - 5.6) < 0.15 and absf(c[0] - 8.0) < 0.15)
	verif("le saut garde sa longueur : %.2f et %.2f (sol %.2f, %.2f)" % [m[1], c[1], m[2], c[2]], m[1] > 2.5 and absf(m[1] - c[1]) < 0.3)
	j.auto = false; h.e.dir = Vector2.ZERO; await manette(JOY_BUTTON_LEFT_STICK); verif("clic du stick : il court", h.e.courir); await manette(JOY_BUTTON_LEFT_STICK); verif("encore un clic : il marche", not h.e.courir); j.auto = true
	h.e.dir = Vector2(1, 0); h.e.courir = true; await tic(20); verif("il court tant qu'il avance", h.court and h.e.courir); h.e.dir = Vector2.ZERO; await tic(40); verif("il s'arrete : il repartira en marchant", not h.court and not h.e.courir)
	for essai in [["toundra", Vector2(-42, 8.6), Vector2(-42, -6)]]: # la glace fine casse toujours sous lui
		for vite: bool in [false, true]:
			await partie(essai[0], Vector3(essai[1].x, 0, essai[1].y), []); var casse := false; var cours := false; h.e.tenir_course = vite; h.e.dir = (essai[2] - essai[1]).normalized()
			for i in 130:
				await tic(1); cours = cours or h.court
				for f in get_tree().get_nodes_in_group("fine"): casse = casse or f.reste > 0.0
			verif("%s : %s, la glace fine casse sous lui, en %s" % [essai[0], "il court" if vite else "il marche", h.global_position.snapped(Vector3.ONE * 0.1)], casse and (vite or not cours)); h.e.dir = Vector2.ZERO; h.e.tenir_course = false
var cliches: Array = []   # CLICHES=80,270 : ou prendre une photo de la descente (avec une fenetre)
func _piloter(vise: bool, loin := 9999.0) -> Dictionary: # descend toute la piste ; vise : il cherche les anneaux, sinon il reste au milieu
	var c: MecaGlisse = get_tree().get_first_node_in_group("glisse"); var r: GDScript = j.monde.region; var d := {"s": 0.0, "air": 0, "vmax": 0.0, "pris": 0, "duree": 0.0, "haut": 0.0, "rates": [], "s_avant": 0.0}; var vol := false; var rang := -1; var pris := 0; var vmin := 99.0
	for i in 90 * 130:
		if h.monture == null or (rang >= 0 and c.rang < 0) or c.s > loin: break
		if c.rang > rang and rang >= 0 and c.pris == pris: d.rates.append([rang, snappedf(r.anneaux[rang][0], 1.0), r.anneaux[rang][2]])
		rang = c.rang; pris = c.pris; var p := h.global_position; var but: Vector3 = r.point(minf(c.s + 9.0, r.bout))
		if vise and rang >= 0 and rang < c.total() and r.anneaux[rang][0] - c.s < 16.0: but = r.anneaux[rang][1]
		h.e.dir = Vector2(but.x - p.x, but.z - p.z).normalized(); var en_l_air: bool = h.monture.air > 0.3; if en_l_air and not vol and vise: print("   . tremplin a %d m, %.1f m/s" % [c.s, h.monture.vit])
		d.air += int(en_l_air and not vol); vol = en_l_air; d.vmax = maxf(d.vmax, h.monture.vit); d.s = c.s; d.pris = maxi(d.pris, c.pris); d.duree = maxf(d.duree, c.duree)
		for a in r.anneaux: if vise and a[2] and c.s >= a[0] and d.s_avant < a[0]: print("   . en l'air a %d m : Ougo passe %.1f m plus haut que l'anneau, tremplin pris a %.1f" % [a[0], p.y + 0.7 - a[1].y, h.monture.vit])
		d.s_avant = c.s
		if c.s > 60.0: vmin = minf(vmin, h.monture.vit)
		if cliches and c.s > cliches[0]: get_viewport().get_texture().get_image().save_jpg("res://../captures/h_s%d.jpg" % cliches[0], 0.9); cliches.pop_front()
		if OS.has_environment("TRACE") and i % 20 == 0: print("   . s %d p %s vit %.1f air %.1f rang %d pris %d" % [c.s, p.snappedf(0.1), h.monture.vit, h.monture.air, rang, c.pris])
		await tic(1)
	d["vmin"] = vmin; h.e.dir = Vector2.ZERO; return d
func e184() -> void: # la Tres Grande Glissade : on y va du sommet, on vise les anneaux, on remonte
	await partie("toundra", Vector3(56, 17.6, -61.0), ["bloc", "traineau"], ["vu_givre"]); verif("la porte est au sommet : %s" % meca("porte_glisse").invite(), await aller(56, -63.0, 0.4)); await coup("agir", 160); h = j.heros; verif("on y est : %s" % j.monde.nom, j.monde.nom == "glissade" and h.au_sol)
	var r: GDScript = j.monde.region; verif("%d m de piste, %d sauts, %d anneaux dont %d en l'air" % [r.bout, r.SAUTS.size(), r.anneaux.size(), r.anneaux.filter(func(a: Array) -> bool: return a[2]).size()], r.bout > 800.0 and r.anneaux.size() >= 25)
	for q in OS.get_environment("CLICHES").split(",", false): cliches.append(float(q))
	h.bloque = false; var d0: Vector3 = r.point(2.0); await aller(d0.x - 4.0, d0.z, 0.3); choisir("traineau"); await tourner(d0.x + 9.0, d0.z); verif("il embarque", await embarquer()); var a := await _piloter(true)
	print("   . ", a); verif("il arrive en bas en visant", a.s >= r.arrivee - 2.0); verif("tous les sauts decollent : %d" % a.air, a.air >= r.SAUTS.size()); verif("presque tous les anneaux : %d" % a.pris, a.pris >= r.anneaux.size() * 9 / 10); verif("la medaille d'ambre", Etat.fait("glisse_ambre") and Etat.fait("glisse_bois")); verif("une vraie course : %.0f s, %.1f m/s au plus" % [a.duree, a.vmax], a.duree > 45.0 and a.duree < 110.0 and a.vmax > 21.0 and a.vmax <= 27.01)
	await attendre(func() -> bool: return h.monture == null, 9.0); verif("il s'arrete a l'arrivee", h.monture == null and h.global_position.distance_to(r.point(r.bout)) < 24.0 and Etat.vie == 4); await tic(30); var f: Vector3 = r.point(r.bout); h.tout_effacer()
	for o in [["oeuf_h1", -16.4, -1.6], ["oeuf_h2", -16.8, 1.2], ["oeuf_h3", -16.2, 4.0]]: await aller(f.x - 9.0, f.z + o[2], 0.5); await aller(f.x + o[1] + 1.5, f.z + o[2], 0.3, 4.0); await tourner(f.x + o[1], f.z + o[2]); await coup("agir", 40); verif("oeuf %s" % o[0], Etat.fait(o[0]))
	await aller(f.x - 9.0, f.z, 0.5); await aller(f.x - 9.0, f.z - 7.0, 0.5); await coup("agir", 170); h = j.heros; verif("on remonte en haut", j.monde.nom == "glissade" and h.global_position.y > r.haut(0.0) - 1.0)
func e185() -> void: # la meme, sans viser, puis en repartant d'un peu partout : on arrive toujours
	await partie("glissade", Vector3(-82, 178.2, -92), ["bloc", "traineau"]); var r: GDScript = j.monde.region; var d0: Vector3 = r.point(2.0); await aller(d0.x - 4.0, d0.z, 0.3); choisir("traineau"); await tourner(d0.x + 9.0, d0.z); await embarquer(); var b := await _piloter(false); print("   . ", b); verif("sans viser, il arrive aussi", b.s >= r.arrivee - 2.0)
	for s: float in [138.0, 340.0, 735.0, 925.0]: # lance a fond, droit dans le talus d'un virage : il rebondit et repart
		await partie("glissade", r.point(s - 3.0) + Vector3.UP * 0.1, ["bloc", "traineau"]); var u: Vector2 = r.plat(s + 1.0) - r.plat(s - 1.0); var tl: Objet = j.monde.creer_copie("traineau", r.point(s) + Vector3.UP * 0.1, atan2(u.x, u.y)); h.copies.append(tl); await tic(4); if not is_instance_valid(tl): verif("traineau garde a %d m" % s, false); continue
		h.global_position = tl.global_position + Vector3.UP * 0.5; await attendre(func() -> bool: return h.monture == tl, 3.0); var w: Vector2 = -r.cote(s); tl.cap = atan2(w.x, w.y); tl.vit = 26.0; h.e.dir = Vector2.ZERO; await tic(60); var tient: bool = h.monture == tl; var c := await _piloter(false, s + 60.0); verif("droit dans le talus a %d m : il repart et va a %d m" % [s, c.s], tient and c.s >= s + 59.0)
	for s: float in [120.0, 300.0, 428.0, 655.0, 830.0, 1052.0]: # arrete au milieu : on repeint le traineau et on repart
		if s > r.arrivee - 20.0: continue
		await partie("glissade", r.point(s) + Vector3.UP * 0.1, ["bloc", "traineau"]); choisir("traineau"); var q: Vector3 = r.point(s + 9.0); await tourner(q.x, q.z); await embarquer(); var c := await _piloter(false, minf(s + 110.0, r.arrivee - 3.0)); verif("reparti de %d m : il va a %d m" % [s, c.s], c.s >= minf(s + 109.0, r.arrivee - 4.0))
func e186() -> void: # arrive au fond du Grand Sommeil sans la chouette : une porte ramene au debut. Et dans toute grotte, la pause ramene a l'entree
	await partie("glacier", Vector3(36, 0, -29), ["bloc", "glacon", "traineau"], ["cristal_v", "cristal_r", "cristal_b", "cloche_g", "porte_g1", "mur_neige_g"]); Etat.vie_max = 10; Etat.vie = 10
	await tourner(32.5, -40); await tic(30); verif("aucune chouette ici : %s" % j.objectif(), j.objectif().begins_with("Il te manque"))
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("res://../captures/g_retour.jpg")
	await aller(33.0, -37.0, 0.5); verif("la porte : %s" % meca("retour_g").invite(), h.proche == meca("retour_g")); await coup("agir", 200); h = j.heros
	verif("il est revenu au debut, a %s" % h.global_position, j.monde.nom == "glacier" and h.global_position.distance_to(Vector3(0, 0, 48)) < 1.5 and Etat.fait("mur_neige_g")); h.bloque = false
	await aller(0, 49.6, 0.4); verif("et il peut ressortir : %s" % meca("sortie_g").invite(), h.proche == meca("sortie_g"))
	for n in ["grotte", "ventre", "arbre", "glacier", "panier", "crane", "nid", "tonnerre", "nacre"]:
		await partie(n, j_depart(n), ["bloc"]); Etat.faire("voyage_vallee_village"); h.global_position += Vector3(0, 0, -3); j.pause(); var l: Array = j.hud.menu.l.filter(func(q: Array) -> bool: return q[0] is String and q[0] == "Retourner à l'entrée"); verif("%s : la pause le propose" % n, l.size() == 1)
		if l.is_empty(): j.fermer(); continue
		l[0][1].call(); j.hud.menu.l[0][1].call(); await tic(220); h = j.heros; var o: Vector3 = j_depart(n); verif("%s : a l'entree, %s" % [n, h.global_position], j.monde.nom == n and not h.bloque and Vector2(h.global_position.x - o.x, h.global_position.z - o.z).length() < 1.5)
	await partie("toundra", Vector3(0, 0, 20), ["bloc"]); verif("dehors, sans pierre de voyage, aussi", j.bloque_ici()); Etat.faire("voyage_toundra_village"); verif("avec une pierre, Voyager suffit", not j.bloque_ici())
func j_depart(n: String) -> Vector3: return Monde.donnees(n).depart
