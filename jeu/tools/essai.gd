extends Node
# Joue au vrai jeu et resout les enigmes avec les commandes du joueur : -- 1 2 3 ... (numeros des essais)
var j: Jeu; var h: Heros; var rates := 0; var total := 0
func _ready() -> void:
	Etat.fichier = "user://essai_%d.json" % OS.get_process_id(); j = load("res://jeu.tscn").instantiate(); add_child(j); await get_tree().physics_frame
	for a in OS.get_cmdline_user_args(): print("-- essai ", a); await call("e" + a)
	print("== %d sur %d %s" % [total - rates, total, "TOUT BON" if rates == 0 else "ECHECS"]); DirAccess.remove_absolute(ProjectSettings.globalize_path(Etat.fichier)); get_tree().quit(0 if rates == 0 else 1)
func verif(q: String, ok: bool) -> void:
	total += 1; if not ok: rates += 1
	print("   ", "ok    " if ok else "ECHEC ", q, "" if ok else "   ougo en %s, copies %d" % [h.global_position, h.copies.size()])
func partie(reg: String, p: Vector3, connus: Array, faits := []) -> void:
	Etat.neuf(); for f in faits: Etat.faire(f)
	for c in connus: Etat.apprendre(c)
	j.charger(reg, p); j.hud.ecran = ""; j.hud.lignes = []; j.joue = true; h = j.heros; h.bloque = false; h.corps.rotation.y = PI; await tic(20)
func tic(n: int) -> void: for i in n: await get_tree().physics_frame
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
	await aller(55.4, 10); await coup("agir", 20); verif("quatrieme pot d'ocre", Etat.ocre_max == 4)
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
	for n in ["vallee", "grotte"]:
		await partie(n, Monde.donnees(n).depart, []); var mal := []
		for x in j.monde.get_children():
			if x is Mecanisme and x.g in ["oeuf", "source", "pnj", "dalle", "brasero", "oeil", "panneau"]: if j.monde.cuit.pente(x.position.x, x.position.z) > 0.6: mal.append([x.g, x.id, snappedf(j.monde.cuit.pente(x.position.x, x.position.z), 0.1)])
		verif("%s : objets poses a plat %s" % [n, mal], mal.is_empty())
