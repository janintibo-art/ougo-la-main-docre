extends RefCounted
# Le Ventre du Marais : la marée, le noir, la pierre lancee, puis la Grande Salamandre.
static func donnees() -> Dictionary:
	var V := func(a: float, b: float) -> Vector2: return Vector2(a, b)
	return {
	"nom": "Le Ventre du Marais", "taille": 120.0, "pas": 0.5, "base": 6.5, "houle": 1.5, "eau": -0.45, "eau_basse": -2.0, "depart": Vector3(0, 0, 48), "musique": "ventre", "musique_fin": "marais", "bord": 999.0, "sombre": true, "palette": "ventre",
	"abri": ["salamandre", Vector2(40, 2), 17.5, "marais", Vector3(-8, -1.25, 11)], "reprises": [["porte_v", Vector3(34.8, 0.3, -14.0)]],
	"noirs": [[Vector2(18, -37), 11.0, "porte_v"]],
	"buts": [["lampe_n", "lampe", "#54e8d6"], ["lampe_s", "lampe", "#ff7fbf"], ["lampe_o", "lampe", "#ffd84a"]],
	"formes": [
		["fosse", V.call(0, 46), 7.5, 0.0], ["couloir", V.call(0, 46), V.call(0, 28), 1.9, 0.0],
		# 1. la salle du bassin : le tunnel du fond est noye
		["fosse", V.call(0, 22), 10.0, 0.0], ["lac", V.call(0, 19.5), 7.0, -1.25], ["couloir", V.call(0, 14), V.call(0, 1), 1.9, -1.25],
		# 2. la salle de l'ecluse : le quai du nord ne s'atteint qu'en eau haute
		["fosse", V.call(0, -6), 10.8, -1.25], ["lac", V.call(2.5, -9), 6.5, -3.4], ["lac", V.call(-4.4, -13), 5.8, -3.4], ["lac", V.call(5.0, -13), 5.8, -3.4], ["plateau", V.call(-8.5, -4), 3.9, 0.0], ["rampe", V.call(-3.0, 1.0), -1.25, V.call(-7.0, -1.6), 0.0, 1.7], ["couloir", V.call(0, -15), V.call(0, -34), 1.9, 0.55], ["couloir", V.call(0, -34), V.call(12, -36), 1.9, 0.55],
		# 3. la salle noire : une dalle sur un pilier
		["fosse", V.call(18, -37), 10.0, 0.55], ["lac", V.call(23.4, -40.8), 6.6, -3.4], ["fosse", V.call(23.2, -41), 2.0, 2.2], ["couloir", V.call(22, -30), V.call(33, -17), 1.9, 0.55], ["rampe", V.call(33, -17), 0.55, V.call(36, -12.5), 0.0, 1.9],
		# 4. l'arene
		["fosse", V.call(40, 2), 16.5, 0.0], ["lac", V.call(40, 2), 9.4, -1.25],
		["chemin", [V.call(0, 50), V.call(0, 26)], 1.4], ["chemin", [V.call(0, 14), V.call(0, 1), V.call(-3, 1), V.call(-8, -3)], 1.3], ["chemin", [V.call(0, -15), V.call(0, -34), V.call(12, -36)], 1.3], ["chemin", [V.call(22, -30), V.call(33, -17), V.call(36, -12)], 1.3],
	],
	"decor": {"stalagmite": 60, "lueurs": 150, "champignon": 16, "rocher": 8, "fougere": 24, "lotus": 6},
	"libre": [[V.call(0, 51.2), 3.0], [V.call(0, 47), 4.0], [V.call(0, 22), 8.5], [V.call(0, -6), 9.5], [V.call(18, -37), 8.5], [V.call(40, 2), 14.5], [V.call(35, -14), 3.0]],
	"objets": [
		{"g": "passage", "id": "sortie_v", "p": V.call(0, 51.5), "a": PI, "vers": "marais", "mains": 0, "entrer": "Ressortir par la gueule", "arrive": Vector3(-8, -1.25, 11), "cap": 0.0},
		{"g": "panneau", "p": V.call(3.4, 43.6), "a": -0.5, "txt": ["Le marais a un ventre, et ce ventre a une gardienne.", "« Elle nage quand l'eau est haute. Elle dort quand l'eau s'en va. »"]},
		{"g": "decor", "m": "tronccouche", "p": V.call(0, 9.5), "a": PI / 2, "h": 3.0, "s": 0.86, "b": Vector3(2.4, 2.8, 12.0), "r": 0.0},   # son ventre touche presque l'eau haute : a pied a maree basse, pas debout sur une feuille
		{"g": "ammonite", "id": "am_v1", "p": V.call(4.6, 28.6), "a": -0.5}, {"g": "ambre", "p": V.call(-7.5, 24)}, {"g": "ambre", "p": V.call(0, 8)},
		{"g": "ammonite", "id": "am_v2", "p": V.call(-10.4, -4.6), "a": 1.0}, {"g": "ambre", "p": V.call(7.4, -1.0)},
		{"g": "oeuf", "id": "oeuf_ventre", "don": "ambres", "p": V.call(5.0, 0.8), "a": -0.5},
		{"g": "oeil", "id": "ov", "fait": "porte_v", "p": V.call(14.4, -30.6), "a": 0.5}, {"g": "dalle", "id": "dv", "p": V.call(23.2, -41)}, {"g": "porte", "id": "porte_v", "cond": ["ov", "dv"], "p": V.call(27.2, -23.9), "a": 0.7},
		{"g": "panneau", "p": V.call(12.6, -43.2), "a": 0.6, "txt": ["Un œil qui veut voir, une dalle qui veut du poids.", "Souviens-toi : quand l'ocre manque, la plus vieille peinture s'efface la première."]}, {"g": "camp", "id": "grim_v", "m": "grimouche", "p": V.call(20, -34), "n": 2, "r": 8.0},
		{"g": "decor", "m": "champilampe", "p": V.call(-5.2, 49), "r": 0.3, "s": 1.6, "lum": "#ff9ad8"}, {"g": "decor", "m": "champilampe", "p": V.call(-8.6, 27.6), "r": 0.3, "s": 1.7, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(8.8, 17.4), "r": 0.3, "s": 1.4, "lum": "#ff9ad8"}, {"g": "decor", "m": "champilampe", "p": V.call(-10.8, -1.6), "r": 0.3, "s": 1.4, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(9.4, -11), "r": 0.0, "s": 2.4, "lum": "#ff9ad8"},
		{"g": "decor", "m": "champilampe", "p": V.call(26.2, 6.5), "r": 0.3, "s": 2.0, "lum": "#6ff5e0"}, {"g": "decor", "m": "champilampe", "p": V.call(53.8, 6.5), "r": 0.3, "s": 2.2, "lum": "#ff9ad8"}, {"g": "decor", "m": "champilampe", "p": V.call(29.5, 13.6), "r": 0.3, "s": 1.8, "lum": "#ff9ad8"}, {"g": "decor", "m": "champilampe", "p": V.call(50.5, 13.6), "r": 0.3, "s": 2.0, "lum": "#6ff5e0"},
		{"g": "fresque", "img": "fresque_soleil", "p": V.call(-9.4, 20), "h": 2.6, "a": 1.4, "l": 2.6},
		{"g": "ammonite", "id": "am_a1", "arene": 1, "p": V.call(40, 15.6), "a": PI, "sans": ["Trop noir… La coquille s'est endormie. Il lui faut une lumière toute proche."]}, {"g": "ammonite", "id": "am_a2", "arene": 2, "p": V.call(28.0, -4.6), "a": 1.1, "sans": ["Trop noir… La coquille s'est endormie. Il lui faut une lumière toute proche."]}, {"g": "ammonite", "id": "am_a3", "arene": 3, "p": V.call(52.0, -4.6), "a": -1.1, "sans": ["Trop noir… La coquille s'est endormie. Il lui faut une lumière toute proche."]},
		{"g": "boss", "id": "salamandre", "p": V.call(40, 2)},
	]}

static func objectif(m: Monde) -> String:
	var z: float = m.heros.global_position.z; var x: float = m.heros.global_position.x
	if Etat.fait("salamandre"): return "Ressors du Ventre du Marais"
	if x > 24 and z > -14: return "Fais baisser l'eau, puis rends ses couleurs à la Salamandre"
	if z > 0: return "Passe par le tunnel, au fond du bassin" if m.basse else "Fais baisser l'eau pour passer par le tunnel du fond"
	if z > -14: return "Fais remonter l'eau pour atteindre le quai" if m.basse else "Vogue jusqu'au quai du nord"
	return "Avance vers le bassin de la gardienne" if m.est_actif("porte_v") else "Éclaire l'œil et pèse sur la dalle"

static func gardien_soigne(m: Monde) -> void:
	m.hud.gain("La Salamandre a retrouvé ses couleurs !", "Au-dessus de ta tête, tout le marais se rallume.")
	m.plus_tard(5.0, func() -> void: m.hud.parler("Ougo", ["Oh ! Tu brilles dans le noir, toi. Trop forte.", "Les étoiles se reflètent encore dans le marais. Allons voir ça de là-haut !"], func() -> void: m.jeu.aller("marais", Vector3(-8, -1.25, 11), 0.0)))
