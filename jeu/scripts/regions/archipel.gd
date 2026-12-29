extends RefCounted
# Region 8 : l'Archipel des Coquilles. Un lagon que l'on parcourt deux fois : dessus, et a pied sur le fond, dans une bulle. « L'air remonte. Le lourd descend. Le courant emporte ce qui flotte. »
const PERLES := ["ar_perle_n", "ar_perle_c", "ar_perle_l"]
static func perles() -> int: return PERLES.filter(func(f: String) -> bool: return Etat.fait(f)).size()
static func rond(c: Vector2, r: float, sens: float) -> Array: # trajet ferme d'un courant qui tourne
	var l: Array = []; for i in 25: var a := sens * i * TAU / 24.0; l.append(c + Vector2(cos(a), sin(a)) * r)
	l[24] = l[0]; return l
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	var A := Vector2(0, 52)
	return {
	"nom": "Archipel des Coquilles", "taille": 160.0, "pas": 0.5, "base": -4.6, "houle": 0.9, "eau": -0.45, "lagon": true, "depart": Vector3(0, 0, -66), "sec": Vector3(-6, 1.0, -25), "musique": "archipel", "bord": 73.0, "palette": "archipel",
	"blancs": [[V.call(0, 6), 13.0, "baleine"], [V.call(-50, -16), 13.0, "ar_perle_n"], [V.call(52, -14), 14.0, "ar_perle_c"], [A, 12.0, "ar_perle_l"]],
	"buts": [["ar_perle_n", "perle", "#ff9fc0"], ["ar_perle_c", "perle", "#ff7f6e"], ["ar_perle_l", "perle", "#ffd34f"]], "buts_finis": "Sous l'île blanche, une porte de nacre s'est ouverte. Elle est tout au fond !",
	"carte": {"mots": [[V.call(0, -69), "Le Premier Bain"], [V.call(-6, -31), "Port-Coquille"], [V.call(-50, -20), "Jardin de Corail"], [V.call(52, -18), "Pinces-Plates"], [V.call(0, 64), "L'Anneau"], [V.call(0, 6), "L'Île Blanche"], [V.call(-52, 52), "L'Épave"], [V.call(56, 51), "Le Phare"], [V.call(-24, 27), "Les Nautiles"]],
		"buts": [["ar_perle_n", V.call(-52, -14), "#ff9fc0"], ["ar_perle_c", V.call(55, -13), "#ff7f6e"], ["ar_perle_l", A, "#ffd34f"]]},
	"formes": [
		# la Plage du Premier Bain : une anse fermee par deux bras de roche et un mur de corail
		["boite", V.call(0, -80), V.call(34, 5), 7.0], ["plateau", V.call(0, -67), 9.5, 0.5], ["boite", V.call(-17.5, -61), V.call(5, 13), 6.0], ["boite", V.call(17.5, -61), V.call(5, 13), 6.0], ["rampe", V.call(0, -62), 0.5, V.call(0, -52), -4.6, 4.5], ["couloir", V.call(0, -64), V.call(0, -74), 2.6, 0.5],
		# Port-Coquille : un quai trop haut au nord, une descente au sud derriere une grille
		["fosse", V.call(-6, -31), 10.0, 1.0], ["rampe", V.call(-6, -21), 1.0, V.call(-6, -8), -4.6, 2.2], ["aire", V.call(-11.4, -20.4), V.call(2.8, 1.2), 4.2], ["aire", V.call(-0.6, -20.4), V.call(2.8, 1.2), 4.2],
		# le Jardin de Corail, son allee d'oursins et la clairiere de la dalle
		["plateau", V.call(-50, -16), 9.0, 0.8], ["rampe", V.call(-43, -18), 0.8, V.call(-29, -20), -4.6, 2.6], ["boite", V.call(-48, 4), V.call(16, 7.5), 2.4], ["couloir", V.call(-28, 4), V.call(-58, 4), 4.0, -4.6], ["aire", V.call(-50, -42), V.call(9, 9), -4.6],
		# Pinces-Plates, la faille aux oursins et la faille du courant
		["plateau", V.call(52, -14), 10.0, 1.2], ["rampe", V.call(44, -15), 1.2, V.call(28, -17), -4.6, 2.6], ["boite", V.call(52, -42), V.call(17.5, 6), 2.4], ["couloir", V.call(30, -42), V.call(64, -42), 1.7, -4.6], ["boite", V.call(52, 12), V.call(17.5, 6.5), 2.4], ["couloir", V.call(30, 12), V.call(64, 12), 2.3, -4.6],
		# l'Ile Blanche, et la porte au pied de sa falaise
		["fosse", V.call(0, 6), 10.0, 0.6], ["aire", V.call(0, 22), V.call(6, 5), -4.6],
		# l'Anneau des Courants : deux murs de recif, une breche dans chacun
		["anneau", A, 18.0, 1.3, 3.0, -2.2, 0.19], ["anneau", A, 10.4, 1.0, 3.0, 0.9, 0.32], ["fosse", A, 3.8, 0.7],
		# le Banc des Nautiles, l'Epave, le Phare
		["plateau", V.call(-24, 30), 5.0, 0.5], ["rampe", V.call(-21, 27), 0.5, V.call(-11, 19), -4.6, 2.2], ["fosse", V.call(-52, 46), 13.0, -5.6], ["plateau", V.call(56, 46), 8.0, 1.0], ["rampe", V.call(50, 45), 1.0, V.call(36, 40), -4.6, 2.6],
		["chemin", [V.call(0, -72), V.call(0, -44), V.call(-5, -43)], 1.4], ["place", V.call(-6, -31), 6.5], ["chemin", [V.call(-6, -28), V.call(-6, -6)], 1.3], ["chemin", [V.call(-6, -12), V.call(-26, -20), V.call(-46, -18)], 1.2], ["chemin", [V.call(-6, -12), V.call(14, -16), V.call(30, -17), V.call(50, -14)], 1.2], ["chemin", [V.call(-14, -12), V.call(-14, 18), V.call(-23, 28)], 1.2], ["chemin", [V.call(14, -14), V.call(16, 20), V.call(36, 40), V.call(54, 46)], 1.2],
	],
	"decor": {"cocotier": 26, "corailbranche": 80, "corailplume": 60, "corailboule": 70, "algue": 300, "etoilemer": 60, "fleur": 90, "herbe": 900},
	"libre": [[V.call(0, -67), 6.0], [V.call(0, -54), 5.0], [V.call(0, -44), 4.0], [V.call(-6, -31), 10.0], [V.call(-6, -42), 3.0], [V.call(-6, -14), 4.0], [V.call(-50, -42), 9.0], [V.call(-32, -42), 3.5], [V.call(-34, 4), 4.0], [V.call(-42, 4), 5.0], [V.call(-50, 4), 5.0], [V.call(-58, 4), 5.0], [V.call(-52, -14), 4.5], [V.call(-40, -18), 3.0],
		[V.call(36, -42), 4.0], [V.call(45, -42), 6.0], [V.call(55, -42), 6.0], [V.call(63, -42), 4.0], [V.call(36, 12), 4.0], [V.call(45, 12), 6.0], [V.call(55, 12), 6.0], [V.call(63, 12), 4.0], [V.call(55, -13), 4.5], [V.call(36, -16), 3.0], [V.call(43, -12), 3.0], [V.call(0, 6), 10.5], [V.call(0, 20), 6.0], [A, 19.5], [V.call(-24, 30), 3.5], [V.call(-24, 37), 3.0], [V.call(-52, 46), 8.0], [V.call(58, 48), 4.0], [V.call(50, 42), 3.0]],
	"objets": [
		# 1. le premier bain
		{"g": "passage", "id": "ar_retour", "p": V.call(0, -73), "a": 0.0, "s": 1.1, "fond": 3.0, "vers": "vallee", "mains": 0, "entrer": "Retourner dans la Vallée des Fougères", "arrive": Vector3(-36, 0, 66.5), "cap": PI},
		{"g": "source", "id": "bulle", "p": V.call(3.4, -64.6), "a": -0.5}, {"g": "panneau", "p": V.call(-3.6, -64.4), "a": 0.5, "txt": ["L'air remonte. Le lourd descend.", "La suite est gravée plus bas. Beaucoup plus bas."]},
		{"g": "barriere", "p": V.call(0, -48.4), "l": 27.0}, {"g": "ambre", "p": V.call(-2.4, -46)}, {"g": "ambre", "p": V.call(6.5, -71.5)},
		# 2. la marche qui flotte
		{"g": "pierre", "p": V.call(-6, -42.2)}, {"g": "bulles", "p": V.call(-6, -42.2)}, {"g": "panneau", "p": V.call(-2.6, -44.0), "a": 0.4, "txt": ["Le quai est trop haut, la pierre est trop basse.", "Colle-lui un peu d'air. Et reste dessus."]}, {"g": "dalle", "id": "ar_port", "fait": "ar_port", "p": V.call(-6, -36.4)}, {"g": "porte", "id": "ar_grille", "p": V.call(-6, -21.2), "a": 0.0, "cond": ["ar_port"]},
		# Port-Coquille
		{"g": "voyage", "id": "ar_village", "p": V.call(-13.4, -30), "a": PI / 2}, {"g": "pnj", "m": "bigorneau", "nom": "Mamie Bigorneau", "p": V.call(-9.6, -27.6), "a": PI, "id": "ar_bigorneau"}, {"g": "pnj", "m": "pilou", "nom": "Pilou", "p": V.call(0.6, -35.6), "a": 2.4, "id": "ar_pilou", "s": 0.80}, {"g": "pnj", "m": "nacre", "nom": "Tata Nacre", "p": V.call(-1.4, -26.4), "a": -0.6, "id": "ar_nacre"},
		{"g": "decor", "m": "huttecoquille", "p": V.call(-12.2, -36), "a": 0.9, "r": 1.9, "lum": "#ffd98a", "lum_y": 1.6}, {"g": "decor", "m": "huttecoquille", "p": V.call(1.2, -30.6), "a": -1.4, "r": 1.8, "s": 0.9, "lum": "#ffd98a", "lum_y": 1.6}, {"g": "decor", "m": "huttecoquille", "p": V.call(-12.6, -24.6), "a": 2.2, "r": 1.8, "s": 0.9},
		{"g": "source", "id": "feu", "p": V.call(-5.4, -31)}, {"g": "decor", "m": "fanioncoquille", "p": V.call(-8.6, -39.2), "a": 0.3, "r": 0.1}, {"g": "decor", "m": "fanioncoquille", "p": V.call(-3.4, -39.2), "a": 1.3, "r": 0.1}, {"g": "decor", "m": "fanioncoquille", "p": V.call(-9.0, -23.6), "a": 2.3, "r": 0.1}, {"g": "decor", "m": "quaiponton", "p": V.call(3.6, -31), "a": PI / 2, "r": 0.0, "h": 0.95, "b": Vector3(1.9, 0.2, 8.4)}, {"g": "decor", "m": "quaipieux", "p": V.call(-9.6, -40.9), "h": 0.1, "a": PI, "r": 0.0}, {"g": "decor", "m": "quaipieux", "p": V.call(-2.4, -40.9), "h": 0.1, "a": PI, "r": 0.0}, {"g": "ambre", "p": V.call(7.2, -31), "h": 0.95}, {"g": "ambre", "p": V.call(-14.4, -33)},
		# 3. le jardin aux oursins
		{"g": "oursins", "p": V.call(-45.5, 4), "t": V.call(8.0, 3.4)}, {"g": "dalle", "id": "ar_jardin", "fait": "ar_jardin", "p": V.call(-58.4, 4)}, {"g": "bulles", "p": V.call(-58.4, 4)}, {"g": "panneau", "p": V.call(-31.4, 7.2), "a": -1.2, "txt": ["Ici, tout pique. Surtout les fleurs.", "Une pierre n'a pas peur des fleurs."]}, {"g": "ambre", "p": V.call(-60.2, 6)},
		# 4. la pierre qui tombe juste
		{"g": "oursins", "p": V.call(-50, -42), "t": V.call(6.6, 6.6), "trou": 1.5}, {"g": "dalle", "id": "ar_balance", "fait": "ar_balance", "p": V.call(-50, -42)}, {"g": "bulles", "p": V.call(-50, -42), "haut": true}, {"g": "flot", "pts": [V.call(-31, -42), V.call(-69, -42)], "l": 2.4, "v": 2.0}, {"g": "panneau", "p": V.call(-35, -46.4), "a": 0.6, "txt": ["Le courant du dessus emporte ce qui flotte.", "Une bulle, ça s'attache. Une bulle, ça se crève aussi."]}, {"g": "ambre", "p": V.call(-40, -50.5)},
		{"g": "huitre", "id": "ar_perle_n", "p": V.call(-52, -14), "a": 0.9, "c": "#ff9fc0", "nom": "La Perle de Nacre", "cond": ["ar_jardin", "ar_balance"], "fils": [Vector3(-52, 2.6, 0), Vector3(-50, 0.4, -34)]}, {"g": "decor", "m": "fanioncoquille", "p": V.call(-46.4, -11), "a": 0.3, "r": 0.1}, {"g": "ambre", "p": V.call(-56, -21)},
		# 5. de travers
		{"g": "source", "id": "crabe", "p": V.call(43, -11.6), "a": -1.2}, {"g": "panneau", "p": V.call(42.4, -18.6), "a": -0.9, "txt": ["Regarde le mur, il longera le mur.", "Le crabe n'a jamais vu où il allait. Il s'en porte très bien."]}, {"g": "oursins", "p": V.call(49.5, -42), "t": V.call(10.0, 1.5)}, {"g": "dalle", "id": "ar_travers", "fait": "ar_travers", "p": V.call(63.6, -42)}, {"g": "bulles", "p": V.call(63.6, -42)}, {"g": "ambre", "p": V.call(34, -46.6)},
		# 6. le courant tetu
		{"g": "flot", "pts": [V.call(60.5, 12), V.call(35, 12)], "l": 2.6, "v": 7.4, "bas": true}, {"g": "oeil", "id": "ar_oeil", "fait": "ar_oeil", "garde": true, "p": V.call(64.4, 12), "a": -PI / 2, "lum": 4.6}, {"g": "panneau", "p": V.call(32.6, 8.0), "a": -1.2, "txt": ["Il pousse tout le monde. Sauf celui qui a huit pattes par terre.", "Au bout, il fait noir, et quelqu'un attend de la lumière."]}, {"g": "source", "id": "champilampe", "p": V.call(31.6, 16.4), "a": 0.4},
		{"g": "huitre", "id": "ar_perle_c", "p": V.call(55, -13), "a": -1.2, "c": "#ff7f6e", "nom": "La Perle de Corail", "cond": ["ar_travers", "ar_oeil"], "fils": [Vector3(52, 2.8, -36), Vector3(52, 2.8, 6)]}, {"g": "ambre", "p": V.call(58, -20)},
		# 7. l'Anneau des Courants
		{"g": "source", "id": "nautile", "p": V.call(-24, 36.6), "a": 0.4}, {"g": "panneau", "p": V.call(-27.2, 32.4), "a": 0.4, "txt": ["Le nautile va où tu regardes.", "Le courant, lui, va où il veut. Mets-toi d'accord avec les deux."]}, {"g": "flot", "pts": rond(A, 14.2, 1.0), "l": 2.6, "v": 5.6}, {"g": "flot", "pts": rond(A, 14.2, 1.0), "l": 2.6, "v": 6.4, "bas": true}, {"g": "flot", "pts": rond(A, 6.8, -1.0), "l": 2.3, "v": 4.4}, {"g": "flot", "pts": rond(A, 6.8, -1.0), "l": 2.3, "v": 6.4, "bas": true},
		{"g": "huitre", "id": "ar_perle_l", "p": A, "a": PI, "c": "#ffd34f", "nom": "La Perle de Lune", "cond": []},
		# 8. l'epave du Peigne
		{"g": "decor", "m": "epave", "p": V.call(-55, 46), "a": 0.5, "r": 0.0}, {"g": "ancrage", "id": "ar_ancre", "p": V.call(-47, 47), "a": 0.4}, {"g": "oeuf", "id": "ar_oeuf_epave", "don": "ocre", "p": V.call(-47, 50.6), "a": 0.2, "cond": ["ar_ancre"]}, {"g": "panneau", "p": V.call(-43.4, 41.6), "a": 0.4, "txt": ["Le Peigne, grande barque. Coulée un jour de beau temps.", "Son ancre est restée assise sur le trésor."]}, {"g": "ambre", "p": V.call(-58, 40)}, {"g": "ambre", "p": V.call(-55.4, 46)},
		# 9. la course du Phare
		{"g": "decor", "m": "phare", "p": V.call(59, 48), "a": -0.8, "r": 1.4, "lum": "#ffb45a", "lum_y": 7.0}, {"g": "course", "id": "ar_course", "p": V.call(52.0, 42.4), "a": -0.6, "temps": 28.0, "pts": [Vector3(44, 0.1, 32), Vector3(34, 0.1, 27), Vector3(24, 0.1, 30), Vector3(23, 0.1, 40), Vector3(24, 0.1, 52), Vector3(30, 0.1, 62), Vector3(40, 0.1, 62), Vector3(44, 0.1, 54)]}, {"g": "oeuf", "id": "ar_oeuf_course", "don": "ambres", "p": V.call(54.4, 41.4), "a": 0.2, "cond": ["ar_course"]}, {"g": "panneau", "p": V.call(47.4, 45.6), "a": -0.9, "txt": ["La course du Phare ! Huit anneaux.", "Pars avec ton nautile déjà peint, sinon tu cours à pied. Dans l'eau."]},
		# 10. cinq petits sans maison
		{"g": "bernard", "id": "ar_bernard_1", "p": V.call(6.0, -65.4), "a": -0.8}, {"g": "bernard", "id": "ar_bernard_2", "p": V.call(-16, -3), "a": 0.8}, {"g": "bernard", "id": "ar_bernard_3", "p": V.call(-55.6, -10.4), "a": 0.4}, {"g": "bernard", "id": "ar_bernard_4", "p": V.call(24, -30), "a": -0.6}, {"g": "bernard", "id": "ar_bernard_5", "p": V.call(60, 41), "a": 0.2},
		# l'Ile Blanche
		{"g": "ilebaleine", "p": V.call(0, 5), "a": PI, "nage": V.call(-19, 13), "nage_a": 2.2}, {"g": "passage", "id": "ar_palais", "p": V.call(0, 17.3), "a": 0.0, "s": 0.78, "fond": 2.0, "vers": "nacre", "mains": 0, "cond": PERLES, "entrer": "Entrer dans le Palais de Nacre", "sans": ["Trois creux ronds dans la nacre. Il manque trois perles.", "Et derrière, un cœur bat. Très lentement."]}, {"g": "decor", "m": "corailplume", "p": V.call(-3.6, 19), "a": 0.3, "r": 0.0, "s": 1.6}, {"g": "decor", "m": "corailplume", "p": V.call(3.6, 19), "a": -0.3, "r": 0.0, "s": 1.6}, {"g": "voyage", "id": "ar_porte", "p": V.call(5.6, 22.4), "a": -0.8}, {"g": "ambre", "p": V.call(-5, 24)},
	]}

static func objectif(m: Monde) -> String:
	var n := perles(); var h: Heros = m.heros
	if not Etat.connus.has("bulle"): return "Touche la bulle du petit poisson, sur la plage"
	if not Etat.fait("ar_port"):
		if h.global_position.z < -49.0: return "Entre dans ta bulle, et passe sous le mur de corail"
		return "Fais monter la pierre jusqu'au quai de Port-Coquille"
	if Etat.fait("baleine"): return "Le lagon respire. Il reste des trésors à trouver !"
	if n >= 3: return "Descends au pied de l'Île Blanche, côté sud"
	if not Etat.fait("ar_vu_nacre"): return "Parle à Tata Nacre, à Port-Coquille"
	return "Trouve les trois perles du lagon (%d sur 3)" % n
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, x: Mecanisme) -> Array:
	var l: Array = []; var n := perles()
	if Etat.fait("baleine"):
		match x.id:
			"ar_bigorneau": if Etat.fait("ar_vu_bigorneau") and (Etat.fait("ar_troc") or Etat.ambres < 20): return [["Je l'ai regardée. Je n'ai pas pu m'arrêter.", "Elle a soufflé, et j'ai soufflé aussi. Je ne savais pas que je me retenais."], ["Elle a chanté toute la nuit. Faux, au début.", "Moi aussi."]][int(x.t) % 2] + ([] if Etat.fait("ar_troc") else ["Et mon troc tient toujours : vingt perles d'ambre, un pot d'ocre."])
			"ar_nacre": if Etat.fait("ar_vu_nacre"): return [["On dit que je connaissais la porte depuis longtemps.", "C'est vrai. Je n'osais pas frapper toute seule."], ["Huit terres sur dix. Il t'en reste deux.", "Reviens quand tu veux. L'eau est bonne, et elle fait la conversation, maintenant."]][int(x.t) % 2]
			"ar_pilou": if Etat.fait("ar_vu_pilou") and Etat.fait("ar_merci_pilou"): return ["J'ai plongé !", "Enfin. Elle a soufflé, et je suis tombé. Mais avant, j'avais mis un orteil."]
	match x.id:
		"ar_bigorneau":
			if Etat.ambres >= 20 and not Etat.fait("ar_troc") and Etat.fait("ar_vu_bigorneau"): Etat.ambres -= 20; Etat.ocre_max += 1; Etat.faire("ar_troc"); Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Vingt perles d'ambre ! Ça ne vaut pas une vraie perle. Mais c'est joli.", "Tiens, un pot d'ocre."]
			elif not Etat.fait("ar_vu_bigorneau"): Etat.faire("ar_vu_bigorneau"); l = ["Port-Coquille te salue. Moi aussi, mais sans me retourner.", "Derrière moi, il y a une île toute blanche. C'est elle qui a mangé nos couleurs. On n'en parle pas.", "Avant, elle chantait. On n'en parle pas non plus."]
			else: l = [["Je ne la regarde jamais. Il paraît qu'elle maigrit.", "Qui t'a dit que je demandais de ses nouvelles ?"], ["Les gens de la mer gardent leur souffle.", "On le garde, on le garde… et un jour on ne sait plus à quoi il servait."]][int(x.t) % 2]
			if not Etat.fait("ar_troc") and Etat.ambres < 20: l.append("Rapporte-moi vingt perles d'ambre, et tu auras un pot d'ocre.")
		"ar_pilou":
			var c := range(1, 6).filter(func(i: int) -> bool: return Etat.fait("ar_bernard_%d" % i)).size()
			if c >= 5 and not Etat.fait("ar_merci_pilou"): Etat.faire("ar_merci_pilou"); Etat.vie_max += 1; Etat.vie = Etat.vie_max; Etat.change.emit(); Sons.jouer("gagne", x.global_position); l = ["Ils ont tous une maison ! Ils ont même des voisins !", "Tiens. C'est une flamme. Moi, dans l'eau, je n'en ferais rien."]
			elif not Etat.fait("ar_vu_pilou"): Etat.faire("ar_vu_pilou"); l = ["Je suis plongeur. Le meilleur. Je n'ai juste jamais plongé.", "C'est à cause de mes cheveux. Ils sont secs. Je tiens beaucoup à ce qu'ils soient secs."]
			else: l = [["Demain, je mets un pied.", "Un orteil, disons."], ["La bulle, c'est de la triche. J'adore."]][int(x.t) % 2]
			if c < 5: l.append("Dans le lagon, cinq bernard-l'ermite ont perdu leur maison. Une coquille-berceau leur irait bien. (%d sur 5)" % c)
		"ar_nacre":
			if not Etat.fait("ar_vu_nacre"): Etat.faire("ar_vu_nacre"); l = ["Tu es venu par en dessous ! Enfin quelqu'un de poli.", "J'ai collé mon oreille au pied de l'Île Blanche. Ça bat. Lentement. Ce n'est pas une île, petit.", "Il y a une porte, au fond, avec trois creux ronds. Trois perles. Le Blanc a refermé les huîtres dessus."]
			elif n >= 3: l = ["Trois perles ! Descends au sud de l'Île Blanche, tout au pied.", "Et si elle ouvre un œil, dis-lui bonjour. Les gens oublient."]
			else: l = ["Le lagon, c'est simple. L'air remonte. Le lourd descend. Le courant emporte ce qui flotte."]
			if not Etat.fait("ar_perle_n"): l.append("À l'ouest, le Jardin de Corail. " + ("Au milieu des oursins, une dalle. Fais flotter une pierre au-dessus, puis crève sa bulle." if Etat.fait("ar_jardin") else "Les oursins crèvent les bulles. Pas les pierres."))
			elif not Etat.fait("ar_perle_c"): l.append("À l'est, Pinces-Plates. " + ("Un crabe chargé ne craint aucun courant. Mets-lui une lumière sur le dos." if Etat.fait("ar_travers") else "Les crabes vont de travers. Tourne-toi de travers, et tout ira droit."))
			elif not Etat.fait("ar_perle_l"): l.append("Au sud, l'Anneau. " + ("Laisse-toi tourner. La brèche finit toujours par passer devant toi." if Etat.connus.has("nautile") else "À pied, le courant te jettera dehors. Va voir les nautiles, au sud-ouest."))
	return l
