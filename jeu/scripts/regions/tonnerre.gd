extends RefCounted
# La Gorge du Tonnerre : trois Porteurs dorment tout en bas, la ou le tonnerre n'arrive plus. Il faut leur en apporter.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "La Gorge du Tonnerre", "taille": 120.0, "pas": 0.5, "base": 10.0, "houle": 1.2, "eau": -6.0, "depart": Vector3(0, 0.2, 50), "musique": "tonnerre", "bord": 999.0, "sombre": true, "plafond": 11.0, "palette": "tonnerre", "buts": [["to_porteur_1", "porteur", "#ffb45a"], ["to_porteur_2", "porteur", "#6fd8f0"], ["to_porteur_3", "porteur", "#c79aff"]],
	"reprises": [["to_ombre", Vector3(0, 0.2, 14)], ["to_porteur_1", Vector3(-4, 0.2, -10)], ["to_porteur_2", Vector3(14, 0.2, -22)], ["to_porteur_3", Vector3(42.6, -1.8, 12)]],
	"formes": [
		["fosse", V.call(0, 50), 5.6, 0.0], ["couloir", V.call(0, 50), V.call(0, 36), 2.2, 0.0], ["aire", V.call(0, 30), V.call(8.5, 7), 0.0], ["couloir", V.call(0, 24), V.call(0, 12), 2.0, 0.0],
		["aire", V.call(0, 6), V.call(9.5, 7), 0.0], ["aire", V.call(6.5, -4.6), V.call(2.1, 5), 0.0], ["couloir", V.call(-4, 0), V.call(-4, -14), 2.0, 0.0],
		["aire", V.call(-4, -22), V.call(10.5, 9.5), 0.0], ["couloir", V.call(5, -22), V.call(16, -22), 2.0, 0.0], ["rampe", V.call(15, -22), 0.0, V.call(24, -22), -2.0, 2.0],
		["aire", V.call(32, -22), V.call(9, 9), -2.0], ["couloir", V.call(34, -14), V.call(34, -4), 2.1, -2.0], ["couloir", V.call(34, -4), V.call(46, -4), 2.1, -2.0], ["couloir", V.call(46, -4), V.call(46, 9), 2.1, -2.0], ["fosse", V.call(46, 14), 6.5, -2.0],
		["chemin", [V.call(0, 52), V.call(0, 6)], 1.2], ["chemin", [V.call(-4, 3), V.call(-4, -14)], 1.1], ["chemin", [V.call(4, -22), V.call(27, -22)], 1.1], ["chemin", [V.call(34, -18), V.call(34, -4), V.call(46, -4), V.call(46, 12)], 1.1],
	],
	"decor": {"stalagmite": 60, "rocher": 14, "champignon": 30, "fougere": 14, "lueurs": 60},
	"libre": [[V.call(0, 50), 3.0], [V.call(0, 28), 8.0], [V.call(0, 18), 4.0], [V.call(0, 7), 9.0], [V.call(6.5, -4), 6.0], [V.call(-4, -7), 5.0], [V.call(-4, -22), 13.0], [V.call(14, -22), 7.0], [V.call(32, -22), 11.0], [V.call(34, -8), 6.0], [V.call(40, -4), 6.0], [V.call(46, 3), 6.0], [V.call(46, 14), 5.0]],
	"objets": [
		{"g": "passage", "id": "to_sortie", "p": V.call(0, 54.2), "a": PI, "vers": "plateau", "mains": 0, "entrer": "Ressortir sur le plateau", "arrive": Vector3(3, 0.2, -65), "cap": 0.0}, {"g": "panneau", "p": V.call(3.2, 48.6), "a": -0.5, "txt": ["Ici dorment les Porteurs. Avant les Géants, c'étaient eux.", "Ils ont fait une petite sieste. Personne n'a osé les réveiller."]}, {"g": "ambre", "p": V.call(-3.6, 48)},
		# 1. l'ombre : l'eclair tient la porte fermee
		{"g": "totemorage", "id": "to_t1", "p": V.call(-7.4, 28.5), "a": PI / 2}, {"g": "oeilorage", "id": "to_oeil_1", "p": V.call(7.0, 28.5), "a": -PI / 2}, {"g": "silence", "id": "to_ombre", "p": V.call(0, 28.5), "oeil": "to_oeil_1"}, {"g": "barriere", "p": V.call(0, 19), "l": 6.0, "cond": ["to_ombre"]}, {"g": "panneau", "p": V.call(4.0, 34.6), "a": -0.5, "txt": ["Tant que l'œil regarde l'éclair, la porte regarde ailleurs.", "Fais-lui un peu d'ombre."]}, {"g": "ambre", "p": V.call(-6.6, 34.8)},
		# 2. le premier Porteur : une haie dans le chemin de l'eclair
		{"g": "totemorage", "id": "to_t2", "p": V.call(-8.2, 9), "a": PI / 2}, {"g": "haie", "id": "to_haie", "p": V.call(6.5, -2.6), "a": 0.0}, {"g": "porteur", "id": "to_porteur_1", "p": V.call(6.5, -7.6), "a": 0.0}, {"g": "barriere", "p": V.call(-4, -5), "l": 6.0, "cond": ["to_porteur_1"]}, {"g": "panneau", "p": V.call(1.6, 1.0), "a": 0.3, "txt": ["Celui-là dort derrière les ronces.", "Les ronces d'abord. Le tonnerre après. Le menhir, il faudra lui dire merci et au revoir."]}, {"g": "ambre", "p": V.call(-7.6, 2)},
		# 3. le deuxieme dort sur ses deux oreilles
		{"g": "totemorage", "id": "to_t3", "p": V.call(-12.5, -14.8), "a": PI}, {"g": "totemorage", "id": "to_t4", "p": V.call(-9.5, -17.5), "a": PI / 2}, {"g": "oeilorage", "id": "to_oreille_g", "p": V.call(-6.6, -28.8), "a": -PI / 2}, {"g": "oeilorage", "id": "to_oreille_d", "p": V.call(-1.4, -28.8), "a": PI / 2}, {"g": "porteur", "id": "to_porteur_2", "p": V.call(-4, -29.2), "a": 0.0, "cond": ["to_oreille_g", "to_oreille_d"]}, {"g": "barriere", "p": V.call(10.5, -22), "a": PI / 2, "l": 6.0, "cond": ["to_porteur_2"]}, {"g": "panneau", "p": V.call(-7.4, -21.4), "a": 0.4, "txt": ["Le deuxième dort sur ses deux oreilles.", "Une seule ne suffit pas. Il se retourne, et il ronfle de l'autre côté."]}, {"g": "ambre", "p": V.call(4.6, -14.6)},
		# 4. le troisieme : trop loin, trop de coins
		{"g": "totemorage", "id": "to_t5", "p": V.call(24.8, -28), "a": PI / 2}, {"g": "porteur", "id": "to_porteur_3", "p": V.call(46, 17), "a": PI}, {"g": "panneau", "p": V.call(37.6, -16), "a": -0.4, "txt": ["Le troisième a choisi la chambre du fond. Trois coins, aucun bruit.", "L'éclair ne fera pas tout le chemin. Il faudra lui prendre la main."]}, {"g": "ambre", "p": V.call(39, -29)}, {"g": "ambre", "p": V.call(47.4, -5.2)},
		{"g": "passage", "id": "to_remonter", "p": V.call(51.6, 14), "a": -PI / 2, "s": 0.9, "vers": "plateau", "mains": 0, "cond": ["to_porteur_3"], "entrer": "Remonter au pied des Géants", "arrive": Vector3(0, 0.2, 7), "cap": PI, "sans": ["De l'air frais. Ça doit monter quelque part au milieu du plateau.", "La porte attend que tout le monde soit réveillé."]},
		{"g": "decor", "m": "lampeorage", "p": V.call(-4.0, 51), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(7.2, 24.6), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2, "s": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(-7.4, 24.8), "r": 0.4, "lum": "#c9b0ff", "lum_y": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(-8.2, 12.2), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(8.8, 0.4), "r": 0.4, "lum": "#ffb45a", "lum_y": 1.2, "s": 1.2},
		{"g": "decor", "m": "lampeorage", "p": V.call(4.8, -30.4), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.2, "s": 1.3}, {"g": "decor", "m": "lampeorage", "p": V.call(-13.4, -30.6), "r": 0.4, "lum": "#a8f0ff", "lum_y": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(-6.6, -13.6), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2}, {"g": "decor", "m": "lampeorage", "p": V.call(25, -15), "r": 0.4, "lum": "#c9b0ff", "lum_y": 1.2, "s": 1.3}, {"g": "decor", "m": "lampeorage", "p": V.call(32.6, -4.6), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2, "s": 0.9}, {"g": "decor", "m": "lampeorage", "p": V.call(47.5, -5.6), "r": 0.4, "lum": "#ffe6a8", "lum_y": 1.2, "s": 0.8}, {"g": "decor", "m": "lampeorage", "p": V.call(41.4, 17), "r": 0.4, "lum": "#c79aff", "lum_y": 1.2, "s": 1.4},
	]}
static func objectif(_m: Monde) -> String:
	if not Etat.fait("to_ombre"): return "Fais de l'ombre à l'œil qui tient la porte"
	if not Etat.fait("to_porteur_1"): return "Réveille le premier Porteur, derrière la haie" if not Etat.fait("to_haie") else "La haie est couchée : envoie l'éclair au Porteur"
	if not Etat.fait("to_porteur_2"): return "Réveille le deuxième Porteur, par les deux oreilles"
	if not Etat.fait("to_porteur_3"): return "Apporte un peu d'éclair au troisième Porteur"
	return "Remonte voir les Géants"
static func gardien_soigne(_m: Monde) -> void: pass
static func parler(_m: Monde, _x: Mecanisme) -> Array: return []
