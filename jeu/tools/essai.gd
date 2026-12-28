extends Node
# Joue au vrai jeu et resout les enigmes avec les commandes du joueur : -- 1 2 3 ... (numeros des essais)
var j: Jeu; var h: Heros; var rates := 0; var total := 0; var hz := 90.0; var reste_tic := 0.0
func _ready() -> void:
	if OS.has_environment("HZ"): hz = float(OS.get_environment("HZ")); Engine.physics_ticks_per_second = int(hz)
	Etat.fichier = "user://essai_%d.json" % OS.get_process_id(); j = load("res://jeu.tscn").instantiate(); add_child(j); await get_tree().physics_frame
	if OS.has_environment("TRACE"): var v := [0]; Etat.change.connect(func() -> void: if Etat.vie < v[0]: print("      aie : vie ", Etat.vie, " en ", j.heros.global_position); v[0] = Etat.vie)
	for a in OS.get_cmdline_user_args(): print("-- essai ", a); await call("e" + a)
	print("== %d sur %d %s" % [total - rates, total, "TOUT BON" if rates == 0 else "ECHECS"]); DirAccess.remove_absolute(ProjectSettings.globalize_path(Etat.fichier)); get_tree().quit(0 if rates == 0 else 1)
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
	for n in ["vallee", "grotte", "marais", "ventre"]:
		await partie(n, Monde.donnees(n).depart, []); var mal := []
		for x in j.monde.get_children():
			if x is Mecanisme and x.g in ["oeuf", "source", "pnj", "dalle", "brasero", "oeil", "panneau", "ammonite", "lampe", "rainette", "chorale"]: if j.monde.cuit.pente(x.position.x, x.position.z) > 0.6: mal.append([x.g, x.id, x.position, snappedf(j.monde.cuit.pente(x.position.x, x.position.z), 0.1)])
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
