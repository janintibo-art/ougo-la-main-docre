extends RefCounted
# Region 10 : le Coeur du Blanc. Un livre que personne n'a dessine. « Ce qui est en pointille attend sa peinture. Ce qui est plie attend qu'on le tire. Et la gomme repasse. »
const TACHES := ["co_page", "co_cahier", "co_gomme"]
static func taches() -> int: return TACHES.filter(func(f: String) -> bool: return Etat.fait(f)).size()
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Cœur du Blanc", "taille": 160.0, "pas": 0.5, "base": -11.0, "houle": 0.2, "eau": -8.0, "nues": true, "depart": Vector3(0, 0, 60), "musique": "coeur_fin" if Etat.fait("blanc") else "coeur", "bord": 73.0, "palette": "coeur",
	"sans_pont": "La liane glisse sur le papier. Ici, il faut trouver le bon pli.", "poils_dit": "C'est du papier glacé : la peinture glisse. Seuls les pointillés la retiennent.",
	"sans_pose": [[V.call(47, 4), 19.0, -50.0], [V.call(47, -15), 13.0, -50.0], [V.call(47, 23), 13.0, -50.0]],
	"blancs": [[V.call(-44, 8), 50.0, "co_page"], [V.call(44, 8), 50.0, "co_cahier"], [V.call(0, -46), 46.0, "co_gomme"]],
	"buts": [["co_page", "tache", "#ff6f61"], ["co_cahier", "tache", "#35b8e0"], ["co_gomme", "tache", "#ffd34f"]], "buts_finis": "Trois taches de couleur. La Page Blanche attend, au village.",
	"carte": {"mots": [[V.call(0, 68), "Vallée"], [V.call(0, 14), "La Marge"], [V.call(-46, 30), "La Page Pliée"], [V.call(46, 30), "Les Pointillés"], [V.call(0, -65), "La Grande Gomme"]],
		"buts": [["co_page", V.call(-59, 4), "#ff6f61"], ["co_cahier", V.call(58, 4), "#35b8e0"], ["co_gomme", V.call(11, -51), "#ffd34f"]]},
	"formes": [
		["aire", V.call(0, 57), V.call(12, 9), 0.0], ["boite", V.call(0, 75), V.call(9, 6.5), 6.5], ["couloir", V.call(0, 62), V.call(0, 68.4), 2.6, 0.0], ["aire", V.call(0, 40.7), V.call(5, 4), 0.0], ["aire", V.call(0, 26), V.call(9.5, 5), 0.0], ["couloir", V.call(0, 22), V.call(0, 14), 1.7, 0.0],
		["aire", V.call(0, 4), V.call(18, 11), 0.0], ["aire", V.call(-46, 4), V.call(16, 22), 0.0], ["aire", V.call(46, 4), V.call(16, 22), 0.0], ["aire", V.call(0, -44), V.call(20, 18), 0.0],
		["aire", V.call(-24, 4), V.call(2.4, 3), 0.0], ["aire", V.call(24, 4), V.call(2.4, 3), 0.0], ["couloir", V.call(0, -6), V.call(0, -27), 2.6, 0.0],
		# la Page Pliee : deux longs plis vides
		["aire", V.call(-39, 4), V.call(2.9, 23), -11.0], ["aire", V.call(-53, 4), V.call(2.9, 23), -11.0],
		# le Cahier : un pli vide, puis la page du haut
		["aire", V.call(41.8, 4), V.call(1.1, 23), -11.0], ["aire", V.call(57.5, 4), V.call(5, 22), 3.6],
		# la Grande Gomme : deux murs, deux passages, une fente
		["aire", V.call(0, -40), V.call(20.6, 1.6), 8.0], ["aire", V.call(0, -52), V.call(1.4, 11), 8.0], ["aire", V.call(-10, -40), V.call(2.1, 2.4), 0.0], ["aire", V.call(0, -56), V.call(2.4, 2.1), 0.0], ["aire", V.call(-10.6, -49), V.call(9.6, 2.4), -11.0],
		["place", V.call(0, 5), 7.0], ["chemin", [V.call(0, 67), V.call(0, 49)], 1.3], ["chemin", [V.call(0, 21), V.call(0, 5)], 1.2], ["chemin", [V.call(-34, 4), V.call(-34, 14)], 1.1], ["chemin", [V.call(32, 4), V.call(39, 4)], 1.1], ["chemin", [V.call(0, -4), V.call(0, -30), V.call(-10, -36)], 1.2],
	],
	"decor": {"herbe": 2600, "fleur": 220, "champignon": 30},
	"libre": [],
	"objets": [
		{"g": "passage", "id": "co_retour", "p": V.call(0, 69.6), "a": PI, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(24, 0, -66.5), "cap": 0.0},
		{"g": "panneau", "p": V.call(3.6, 61), "a": -0.4, "txt": ["Page un.", "(Le reste de la page est vide.)"]}, {"g": "ambre", "p": V.call(-8, 62)}, {"g": "ambre", "p": V.call(9, 51)}, {"g": "decor", "m": "trousse", "p": V.call(-8, 53), "a": 0.5, "r": 0.9},
		# le pointille : un rondin que personne n'a fini
		{"g": "pointille", "id": "co_pt_1", "e": "rondin", "p": V.call(0, 46.35), "h": -0.78, "r": 2.6}, {"g": "panneau", "p": V.call(3.4, 51), "a": -0.4, "txt": ["Ici, quelqu'un a commencé un pont. Il est parti goûter.", "Ce qui est en pointillé attend sa peinture. La bonne."]},
		# le pli : la page debout, de l'autre cote du vide
		{"g": "pli", "id": "co_pli_1", "p": V.call(0, 30.6), "h": 0.02, "n": 6.8, "l": 3.0}, {"g": "panneau", "p": V.call(3.4, 39.4), "a": -0.4, "txt": ["Les pages debout s'ennuient. Elles préfèrent se coucher.", "Attrape la languette avec ta liane, et recule."]},
		# la gomme : elle efface la pierre avant qu'elle ne seche
		{"g": "gomme", "id": "co_g_1", "p": V.call(-1.5, 25), "pts": [V.call(-7, 25), V.call(7.4, 25)], "v": 3.6}, {"g": "dalle", "id": "co_d_1", "p": V.call(6.4, 25)}, {"g": "pointille", "id": "co_pt_2", "e": "bloc", "p": V.call(2.4, 25), "r": 1.1}, {"g": "seche", "id": "co_sec_1", "p": V.call(6.4, 25), "dalle": "co_d_1", "t": 7.0}, {"g": "barriere", "p": V.call(0, 18.6), "l": 6.0, "cond": ["co_sec_1"]}, {"g": "panneau", "p": V.call(-4.4, 29.6), "a": 0.3, "txt": ["Frout frout. Elle efface tout ce qui n'est pas fini.", "La peinture met sept secondes à sécher. Elle, elle repasse avant."]},
		# la Marge, village des Brouillons
		{"g": "voyage", "id": "co_marge", "p": V.call(4.6, 11.4), "a": 2.6}, {"g": "source", "id": "feu", "p": V.call(0, 5)},
		{"g": "pnj", "m": "croquis", "nom": "Maître Croquis", "p": V.call(-3.6, 8.6), "a": 1.2, "id": "co_croquis"}, {"g": "pnj", "m": "rature", "nom": "Tante Rature", "p": V.call(8.6, 2.0), "a": -1.2, "id": "co_rature"}, {"g": "pnj", "m": "gribouillon", "nom": "Gribouillon", "p": V.call(-7.4, -0.6), "a": 0.9, "id": "co_gribouillon", "s": 0.8},
		{"g": "decor", "m": "huttepapier", "p": V.call(-10.4, 10.4), "a": 2.4, "r": 1.7, "lum": "#ffd98a", "lum_y": 1.2}, {"g": "decor", "m": "huttepapier", "p": V.call(12.4, 9.6), "a": -2.4, "r": 1.7, "lum": "#ffd98a", "lum_y": 1.2}, {"g": "decor", "m": "huttepapier", "p": V.call(12.6, -2.6), "a": -1.1, "r": 1.7}, {"g": "decor", "m": "trousse", "p": V.call(-14.4, -0.6), "a": 1.9, "r": 0.9}, {"g": "ambre", "p": V.call(16.4, 6)}, {"g": "ambre", "p": V.call(-16.2, 12)},
		{"g": "passage", "id": "co_page_blanche", "p": V.call(-9, -5.4), "a": 0.0, "s": 0.9, "vers": "blanche", "mains": 0, "cond": TACHES, "entrer": "Entrer dans la Page Blanche", "arrive": Vector3(0, 0.2, 47.6), "cap": PI, "sans": ["Une porte dessinée. Il lui manque trois couleurs pour être une vraie porte."]},
		{"g": "crayon", "id": "co_crayon_1", "c": "#ff6f61", "p": V.call(15.8, -5.4)}, {"g": "crayon", "id": "co_crayon_2", "c": "#ffd34f", "p": V.call(-47, 23.6)}, {"g": "crayon", "id": "co_crayon_3", "c": "#5fd08a", "p": V.call(47.6, 23.8)}, {"g": "crayon", "id": "co_crayon_4", "c": "#5fb4e8", "p": V.call(-17.6, -59.4)}, {"g": "crayon", "id": "co_crayon_5", "c": "#b07ae0", "p": V.call(59.4, -15.6)},
		# l'ouest : deux petits plis, puis la Page Pliee
		{"g": "pli", "id": "co_pli_2", "p": V.call(-22.2, 4), "h": 0.02, "a": PI / 2, "n": 5.2}, {"g": "pli", "id": "co_pli_3", "p": V.call(-30.6, 4), "h": 0.02, "a": PI / 2, "n": 5.2},
		{"g": "panneau", "p": V.call(-33.4, 18), "a": 1.4, "txt": ["Cette page-là ne tient pas en place. On la couche, hop, elle se relève.", "Il lui faudrait quelque chose de lourd sur les pieds. Ougo ne compte pas, il est tout léger."]}, {"g": "pli", "id": "co_pli_4", "p": V.call(-42.3, 13), "h": 0.02, "a": PI / 2, "n": 6.8, "retombe": true, "t": 1.6}, {"g": "ambre", "p": V.call(-33, -14)},
		{"g": "panneau", "p": V.call(-47.0, -1.6), "a": 2.2, "txt": ["Celle-ci n'a pas de languette. On l'a oubliée.", "Mais elle prend froid pour un rien. Un courant d'air dans le dos, et elle se couche."]}, {"g": "pli", "id": "co_pli_5", "p": V.call(-49.7, -7), "h": 0.02, "a": -PI / 2, "n": 7.0, "vent": true}, {"g": "source", "id": "eventail", "p": V.call(-44.6, -14.6), "a": 0.4}, {"g": "ambre", "p": V.call(-45, 8)},
		{"g": "tache", "id": "co_page", "c": "#ff6f61", "nom": "La Tache Rouge", "txt": "La Page Pliée se souvient du chaud.", "p": V.call(-59.4, 4), "a": PI / 2}, {"g": "oeuf", "id": "co_oeuf_1", "don": "ocre", "p": V.call(-59.4, 21), "a": PI / 2},
		# l'est : deux ponts en pointille, puis les devinettes
		{"g": "pointille", "id": "co_pt_3", "e": "rondin", "p": V.call(19.8, 4), "h": -0.78, "a": PI / 2, "r": 2.6}, {"g": "pointille", "id": "co_pt_4", "e": "os", "p": V.call(28.2, 4), "h": -0.38, "a": PI / 2, "r": 2.6}, {"g": "source", "id": "os", "p": V.call(24, 6.0), "a": PI},
		{"g": "panneau", "p": V.call(37.6, 7.4), "a": -1.2, "txt": ["Le dessin s'est effacé. Il ne reste que la légende :", "« Je nage où tout brûle. Je dors tout le temps. Sauf si ça sent le piment. »"]}, {"g": "pointille", "id": "co_pt_5", "e": "tortue", "flou": true, "s": 1.3, "p": V.call(41.8, 4), "h": -0.76, "a": PI / 2, "r": 2.4, "txt": ["Une forme toute floue. La légende est sur la pierre, à côté."]},
		{"g": "panneau", "p": V.call(45.6, -8.0), "a": 0.6, "txt": ["« Je chante quand je me crois seul. Tu restes ? Alors je me tais. »"]}, {"g": "pointille", "id": "co_pt_6", "e": "grillon", "flou": true, "p": V.call(48.6, -10), "r": 1.6, "txt": ["Une forme toute floue. La légende est sur la pierre, à côté."]},
		{"g": "panneau", "p": V.call(45.6, 1.0), "a": 0.6, "txt": ["« Un coup de tonnerre, un pas. Je suis toujours à l'heure, et jamais pressé. »"]}, {"g": "pointille", "id": "co_pt_7", "e": "marcheur", "flou": true, "p": V.call(48.6, -1.0), "r": 1.6, "txt": ["Une forme toute floue. La légende est sur la pierre, à côté."]},
		{"g": "panneau", "p": V.call(45.6, 18.6), "a": 2.4, "txt": ["« Sur la glace, je file. Sur l'eau, je flotte. Au soleil, je ne dis plus rien. »"]}, {"g": "pointille", "id": "co_pt_8", "e": "glacon", "flou": true, "p": V.call(48.6, 17), "r": 1.6, "txt": ["Une forme toute floue. La légende est sur la pierre, à côté."]},
		{"g": "pointille", "id": "co_pt_9", "e": "tambour", "p": V.call(50.6, 8), "a": PI / 2, "r": 1.6, "cond": ["co_pt_6", "co_pt_7", "co_pt_8"]}, {"g": "tache", "id": "co_cahier", "c": "#35b8e0", "nom": "La Tache Bleue", "txt": "Le Cahier se souvient du ciel.", "p": V.call(58, 4), "a": -PI / 2}, {"g": "ambre", "p": V.call(34, -14)}, {"g": "ambre", "p": V.call(58, 18)},
		# le nord : la gomme gourmande et les gribouillis
		{"g": "panneau", "p": V.call(4.0, -29.6), "a": -0.4, "txt": ["La Grande Gomme mange tout ce qui vient d'être peint. C'est plus fort qu'elle.", "Personne ne peut effacer ces gribouillis. Personne, sauf elle."]}, {"g": "gomme", "id": "co_g_2", "p": V.call(8, -32), "pts": [V.call(8, -32), V.call(15, -32)], "v": 3.2, "gourmande": true, "flair": 14.0},
		{"g": "gribouillis", "id": "co_grib_1", "p": V.call(-10, -39.6), "h": 0.0}, {"g": "gribouillis", "id": "co_grib_2", "p": V.call(-1.2, -56), "h": 0.0, "a": PI / 2}, {"g": "pli", "id": "co_pli_6", "p": V.call(-10, -52.3), "h": 0.02, "n": 6.9, "l": 3.6}, {"g": "panneau", "p": V.call(-5.0, -43.8), "a": -0.4, "txt": ["Elle a peur du vide. Mais une page bien couchée, ça va.", "Donne-lui de quoi manger, un peu plus loin à chaque fois."]},
		{"g": "tache", "id": "co_gomme", "c": "#ffd34f", "nom": "La Tache Jaune", "txt": "La Grande Page se souvient du soleil.", "p": V.call(11, -51), "a": -PI / 2}, {"g": "ambre", "p": V.call(-16, -30)}, {"g": "ambre", "p": V.call(17, -46)}, {"g": "oeuf", "id": "co_oeuf_2", "don": "flamme", "p": V.call(17, -59), "a": -0.8},
	]}
static func objectif(m: Monde) -> String:
	var n := taches(); var z: float = m.heros.global_position.z
	if z > 17.0 and n == 0:
		if not Etat.fait("co_pt_1"): return "Finis le dessin du pont"
		if not Etat.fait("co_pli_1"): return "Tire la languette avec ta liane, et recule"
		if not Etat.fait("co_sec_1"): return "Arrête la gomme avec un dessin fini"
	if not Etat.fait("co_vu_croquis"): return "Parle à Maître Croquis, dans la Marge"
	if Etat.fait("blanc"): return "Le monde est fini. Enfin, commencé."
	if n >= 3: return "Entre dans la Page Blanche, au village"
	return "Ramène les trois taches de couleur (%d sur 3)" % n
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []; var n := taches()
	match x.id:
		"co_croquis":
			if Etat.ambres >= 20 and not Etat.fait("co_troc") and Etat.fait("co_vu_croquis"): Etat.ambres -= 20; Etat.ocre_max += 1; Etat.faire("co_troc"); Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Vingt perles ! Je vais enfin colorier mon côté gauche.", "Tiens, un pot d'ocre. Un vrai, avec de la couleur dedans."]
			elif not Etat.fait("co_vu_croquis"): Etat.faire("co_vu_croquis"); l = ["Oh ! Un dessin fini ! Avec des bords et tout !", "Nous, on est les Brouillons. On nous a commencés, puis on a tourné la page. Alors on vit dans la marge.", "Le Blanc n'est pas venu manger le monde, tu sais. C'est nous, la première page. Et personne n'a jamais rien dessiné dessus.", "Trois taches de couleur se cachent autour. À l'ouest, à l'est et au nord. Rapporte-les, et la Page Blanche s'ouvrira."]
			elif Etat.fait("blanc"): l = ["Il a posé sa main ! La première page a enfin un dessin !", "Et nous, on n'est plus des brouillons. On est des débuts."]
			elif n >= 3: l = ["Trois taches ! Regarde mes mains ! J'ai des MAINS !", "La Page Blanche est juste là, au nord du village. Il est dedans. Ne crie pas. Il a peur du bruit que fait un crayon qui s'en va."]
			else:
				l = ["Il te manque encore des taches (%d sur 3)." % n]
				if not Etat.fait("co_page"): l.append("À l'ouest, la Page Pliée. " + ("La page sans languette craint les courants d'air." if Etat.fait("co_pli_4") else "Une page qui se relève, ça se cale avec du lourd."))
				elif not Etat.fait("co_cahier"): l.append("À l'est, le Cahier. Le papier est glacé, rien ne tient, sauf dans les pointillés. Lis bien les légendes.")
				else: l.append("Au nord, la Grande Gomme. Elle court après tout ce que tu peins. Ça peut servir.")
			if not Etat.fait("co_troc") and Etat.ambres < 20: l.append("Et pour vingt perles d'ambre, j'échange un pot d'ocre.")
		"co_rature":
			l = [["On m'a barrée d'une grande croix. Au début, j'étais vexée.", "Et puis j'ai vu que j'étais la seule à avoir du rouge."], ["Une erreur, c'est un dessin qui a pris un autre chemin.", "Moi, j'ai pris le chemin de la soupe. Elle est au papier."], ["La gomme ? Elle n'est pas méchante. Elle croit qu'elle range."]][int(x.t) % 3]
		"co_gribouillon":
			var c := range(1, 6).filter(func(i: int) -> bool: return Etat.fait("co_crayon_%d" % i)).size()
			if c >= 5 and not Etat.fait("co_merci"): Etat.faire("co_merci"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["CINQ crayons ! Je vais me dessiner un chien. Et un deuxième chien pour le chien.", "Tiens, je t'ai dessiné une flamme. Elle est vraie !"]
			elif Etat.fait("co_merci"): l = ["J'ai fini mon chien. Il a huit pattes. Il court très vite."]
			else: l = ["On m'a dessiné en dix secondes ! C'est un record !", "J'ai perdu mes cinq crayons. Si tu les trouves, je me finis tout seul. (%d sur 5)" % c]
	return l
